/**
 * ShippingCalculatorService — Calcul des frais de port
 *
 * France métropolitaine (zone `france`) : forfait et seuil de gratuité de la
 * politique de port (`../config/shipping-policy.config.ts`, source unique), quel
 * que soit le poids — décision de Marwane du 17 novembre 2026 (mandat BJ).
 *
 * Corse et DOM-TOM : grilles tarifaires Colissimo 2026 au poids, stockées en DB,
 * sans aucun seuil de gratuité (amendement de Marwane du 22 décembre 2026,
 * mandat KP) : le port y est payant quel que soit le montant du panier.
 * Depuis le 24 décembre 2026, l'outre-mer n'est plus livré (`deliveryRefusal`) :
 * ses grilles ne servent qu'à l'administration des commandes passées.
 *   - ___xtr_delivery_ape_france (France métro + Monaco + Andorre) — ne fixe plus
 *     le port de la métropole ; reste chargée parce qu'elle sert de repli aux
 *     autres zones tant que leur propre grille n'est pas en mémoire
 *   - ___xtr_delivery_ape_corse (Corse — mêmes tarifs France métro)
 *   - ___xtr_delivery_ape_domtom1 (DOM-TOM zone OM1)
 *   - ___xtr_delivery_ape_domtom2 (DOM-TOM zone OM2)
 *
 * Poids réel des produits via PiecePriceDataService (autorité unique de la ligne
 * tarifaire et de la conversion GRM/KGM) — ce service ne requête plus pieces_price
 * Seuil de gratuité (métropole) et replis : politique de port, aucune valeur ici.
 */
import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { SupabaseBaseService } from '@database/services/supabase-base.service';
import { PiecePriceDataService } from '@database/services/piece-price-data.service';
import {
  DELIVERY_REFUSED_MESSAGE,
  INVALID_POSTAL_CODE_MESSAGE,
  SHIPPING_POLICY,
  UNSERVED_ZONES,
  metropolitanShippingFeeTTC,
  type ShippingZone,
  type WeightGridShippingRule,
} from '../config/shipping-policy.config';
import {
  estimateDelivery,
  TRANSIT_BUSINESS_DAYS,
  type BusinessDays,
  type DeliveryEstimate,
} from '../config/delivery-delay.config';

interface ShippingTier {
  minWeightG: number;
  maxWeightG: number;
  feeTTC: number;
  feeHT: number;
}

export interface CartItemWeight {
  productId: string;
  quantity: number;
}

export type { ShippingZone };

/** Taux de TVA du port, pour le montant HT du palier de repli (15,90 → 13,25). */
const SHIPPING_VAT_RATE = 0.2;

/** Palier unique appliqué à une zone dont la grille ne peut pas être lue. */
function gridUnavailableTier(rule: WeightGridShippingRule): ShippingTier[] {
  return [
    {
      minWeightG: 0,
      maxWeightG: 999999,
      feeTTC: rule.gridUnavailableFeeTTC,
      feeHT:
        Math.round(
          (rule.gridUnavailableFeeTTC / (1 + SHIPPING_VAT_RATE)) * 100,
        ) / 100,
    },
  ];
}

/**
 * Règle « grille au poids » appliquée à une zone. La métropole est au forfait et
 * ne passe par la grille que comme repli des autres zones : son palier de repli
 * reprend alors la valeur commune aux zones à grille.
 */
function weightGridRule(zone: ShippingZone): WeightGridShippingRule {
  const rule = SHIPPING_POLICY[zone];
  return rule.mode === 'weight_grid' ? rule : SHIPPING_POLICY.corse;
}

const MONACO_LABELS: ReadonlySet<string> = new Set(['MC', 'MONACO']);

/**
 * Pays servis : la France sous toutes les écritures des adresses enregistrées (le
 * tunnel écrit `France`, l'inscription `FR`), et Monaco, dont le code postal suit
 * la numérotation française. Comparaison sans casse ni accent.
 */
const SERVED_COUNTRY_LABELS: ReadonlySet<string> = new Set([
  ...['FR', 'FRANCE', 'LA FRANCE', 'REPUBLIQUE FRANCAISE'],
  ...['FRANCE METROPOLITAINE', 'CORSE', ...MONACO_LABELS],
]);

/**
 * Territoires d'outre-mer déclarés comme pays (nom ou code ISO, sur des fiches
 * anciennes). Numérotation postale française, mais aucune livraison : le pays
 * déclaré suffit au refus, quel que soit le code postal.
 */
const OVERSEAS_COUNTRY_LABELS: ReadonlySet<string> = new Set([
  ...['ILE DE LA REUNION', 'TAHITI'],
  ...['GP', 'GUADELOUPE', 'MQ', 'MARTINIQUE', 'GF', 'GUYANE'],
  ...['GUYANE FRANCAISE', 'RE', 'REUNION', 'LA REUNION', 'YT', 'MAYOTTE'],
  ...['PM', 'SAINT PIERRE ET MIQUELON', 'WF', 'WALLIS ET FUTUNA'],
  ...['PF', 'POLYNESIE FRANCAISE', 'NC', 'NOUVELLE CALEDONIE'],
  ...['BL', 'SAINT BARTHELEMY', 'MF', 'SAINT MARTIN'],
]);

function countryLabel(country?: string | null): string {
  return String(country ?? '')
    .normalize('NFD')
    .replace(/\p{M}/gu, '')
    .replace(/[\s-]+/g, ' ')
    .trim()
    .toUpperCase();
}

/**
 * Pays absent = France, valeur par défaut du tunnel. Une valeur sans aucune lettre
 * (« 1 » sur des fiches anciennes) n'est pas un pays : le code postal décide.
 */
function isServedCountry(country?: string | null): boolean {
  const label = countryLabel(country);
  return !/\p{L}/u.test(label) || SERVED_COUNTRY_LABELS.has(label);
}

/** Le code postal de l'adresse se lit dans la table des territoires. */
function hasFrenchPostalCode(country?: string | null): boolean {
  return (
    isServedCountry(country) ||
    OVERSEAS_COUNTRY_LABELS.has(countryLabel(country))
  );
}

/** Code postal sans espaces ; un appel direct peut l'envoyer en nombre. */
function compactPostalCode(postalCode?: string | null): string {
  return String(postalCode ?? '').replace(/\s/g, '');
}

interface Territory {
  zone: ShippingZone;
  /** Suite de « Livraison … », préposition comprise. */
  destination: string;
  /** Jours ouvrés de transport ; absent : aucun délai donné, aucune date. */
  transit?: BusinessDays;
}

/**
 * Zone tarifaire et destination par préfixe de code postal. Une seule table : le
 * port calculé et la destination affichée ne peuvent pas se contredire. Le
 * préfixe le plus long l'emporte.
 *
 * Saint-Barthélemy et Saint-Martin : 97133 et 97150 à la poste, parfois saisis
 * avec leur code de collectivité, 977 et 978.
 */
const TERRITORIES: Readonly<Record<string, Territory>> = {
  '20': {
    zone: 'corse',
    destination: 'en Corse',
    transit: TRANSIT_BUSINESS_DAYS.corse,
  },
  '971': { zone: 'domtom1', destination: 'en Guadeloupe' },
  '97133': { zone: 'domtom1', destination: 'à Saint-Barthélemy' },
  '97150': { zone: 'domtom1', destination: 'à Saint-Martin' },
  '972': { zone: 'domtom1', destination: 'en Martinique' },
  '973': { zone: 'domtom1', destination: 'en Guyane' },
  '974': { zone: 'domtom1', destination: 'à La Réunion' },
  '975': { zone: 'domtom1', destination: 'à Saint-Pierre-et-Miquelon' },
  '976': { zone: 'domtom1', destination: 'à Mayotte' },
  '977': { zone: 'domtom1', destination: 'à Saint-Barthélemy' },
  '978': { zone: 'domtom1', destination: 'à Saint-Martin' },
  // Monaco paie comme la métropole (question 73).
  '980': { zone: 'france', destination: 'à Monaco' },
  '986': { zone: 'domtom2', destination: 'à Wallis-et-Futuna' },
  '987': { zone: 'domtom2', destination: 'en Polynésie française' },
  '988': { zone: 'domtom2', destination: 'en Nouvelle-Calédonie' },
};

const METROPOLE: Territory = {
  zone: 'france',
  destination: 'en France métropolitaine',
  transit: TRANSIT_BUSINESS_DAYS.metropole,
};

function findTerritory(
  postalCode?: string | null,
  country?: string | null,
): Territory | null {
  const code = compactPostalCode(postalCode);
  if (!hasFrenchPostalCode(country) || !/^\d{5}$/.test(code)) return null;

  const listed = [5, 3, 2]
    .map((length) => TERRITORIES[code.slice(0, length)])
    .find((territory) => territory !== undefined);
  if (listed) return listed;

  // Départements 01 à 95. Le reste (armées, Terres australes) n'a pas de
  // destination connue.
  const department = Number(code.slice(0, 2));
  return department >= 1 && department <= 95 ? METROPOLE : null;
}

const ZONE_TABLES: Record<ShippingZone, string> = {
  france: '___xtr_delivery_ape_france',
  corse: '___xtr_delivery_ape_corse',
  domtom1: '___xtr_delivery_ape_domtom1',
  domtom2: '___xtr_delivery_ape_domtom2',
};

@Injectable()
export class ShippingCalculatorService
  extends SupabaseBaseService
  implements OnModuleInit
{
  protected readonly logger = new Logger(ShippingCalculatorService.name);

  private zoneTiers = new Map<ShippingZone, ShippingTier[]>();
  private readonly DEFAULT_ITEM_WEIGHT_G = 1000; // 1kg par défaut si poids inconnu
  private readonly MAX_SINGLE_PACKAGE_G = 30000; // Colissimo max 30kg

  constructor(private readonly piecePriceData: PiecePriceDataService) {
    super();
  }

  /**
   * Préchargement non-bloquant des paliers tarifaires.
   *
   * `loadAllZoneTiers()` fait 4 RPCs Supabase séquentielles (1 par zone).
   * Awaiter ici bloquerait `app.listen()` (NestJS exécute tous les
   * `onModuleInit` sérialement durant la phase init). Sur runner CI à
   * froid → `/health` muet → exit 124 sur `perf-gates.yml`.
   *
   * Fire-and-forget : le serveur écoute immédiatement, le cache se peuple
   * en parallèle. Les premiers calculs avant que le cache soit prêt
   * passent par `fallbackTier` (déjà géré ligne 62 — même fallback que
   * pour table vide / erreur RPC).
   *
   * Voir `.claude/rules/backend.md` § "Non-blocking onModuleInit".
   */
  onModuleInit(): void {
    this.logger.log(
      '🚀 Initialisation ShippingCalculatorService — chargement paliers en arrière-plan',
    );
    void this.loadAllZoneTiers();
  }

  /**
   * Charger les paliers de TOUTES les zones depuis la DB (cache mémoire)
   *
   * ADR-028 Option D — dual-fallback distinct (Principe 3) :
   * - `[READ_ONLY]` early-exit : décision environnementale attendue (preprod
   *   anon-only, tables `___xtr_delivery_*` revoked from anon par ADR-021)
   * - `[RLS BLOCKED]` try/catch : erreur DB inattendue, signale un drift
   *
   * Préfixes log distincts → Loki LogQL queries séparées, alerting differential.
   */
  private async loadAllZoneTiers(): Promise<void> {
    const fallbackTier = (zone: string): ShippingTier[] =>
      gridUnavailableTier(weightGridRule(zone as ShippingZone));

    // Fallback environnemental — décision READ_ONLY explicite, pas un drift
    if (this.isReadOnlyMode) {
      this.logger.warn(
        {
          metric: 'readonly.skipped',
          operation: 'loadAllZoneTiers',
        },
        '[READ_ONLY] Shipping tiers forced to hardcoded fallback — DB tables RLS service_role-only (ADR-021 + ADR-028 Option D)',
      );
      for (const zone of Object.keys(ZONE_TABLES)) {
        this.zoneTiers.set(zone as ShippingZone, fallbackTier(zone));
      }
      return;
    }

    // Fallback technique — erreur DB inattendue, signale un drift
    for (const [zone, table] of Object.entries(ZONE_TABLES)) {
      try {
        const { data, error } = await this.supabase
          .from(table)
          .select('tpg_min, tpg_max, tpg_frais_port, tpg_frais_port_ht')
          .order('tpg_min', { ascending: true });

        if (error || !data || data.length === 0) {
          this.logger.warn(
            `[RLS BLOCKED] Zone ${zone}: impossible de charger (${error?.message || 'table vide'}). Fallback.`,
          );
          this.zoneTiers.set(zone as ShippingZone, fallbackTier(zone));
          continue;
        }

        const tiers = data.map((row) => ({
          minWeightG: parseFloat(row.tpg_min) || 0,
          maxWeightG: parseFloat(row.tpg_max) || 999999,
          feeTTC: parseFloat(row.tpg_frais_port) || 0,
          feeHT: parseFloat(row.tpg_frais_port_ht) || 0,
        }));

        this.zoneTiers.set(zone as ShippingZone, tiers);
      } catch (err) {
        this.logger.error(
          `Zone ${zone}: erreur chargement: ${err instanceof Error ? err.message : String(err)}`,
        );
        this.zoneTiers.set(zone as ShippingZone, fallbackTier(zone));
      }
    }

    const totalTiers = Array.from(this.zoneTiers.values()).reduce(
      (sum, t) => sum + t.length,
      0,
    );
    this.logger.log(
      `${this.zoneTiers.size} zones chargées, ${totalTiers} paliers total (Colissimo 2026)`,
    );
  }

  /**
   * Déterminer la zone de livraison depuis le code postal et le pays de l'adresse.
   *
   * Un code postal français a cinq chiffres : « 2000 » (Anvers) n'est pas la Corse.
   * Adresse sans zone connue (armées, étranger, code illisible) → france ; la
   * commande n'est acceptée que si `deliveryRefusal` ne la refuse pas.
   */
  determineZone(
    postalCode?: string | null,
    country?: string | null,
  ): ShippingZone {
    return findTerritory(postalCode, country)?.zone ?? 'france';
  }

  /**
   * Destination à écrire à côté du port, lue sur la même ligne que la zone.
   * `null` : destination inconnue (armées, étranger, code illisible), rien n'est
   * annoncé.
   */
  describeDestination(
    postalCode?: string | null,
    country?: string | null,
  ): string | null {
    return findTerritory(postalCode, country)?.destination ?? null;
  }

  /**
   * Dates de livraison à annoncer, ou `null` : adresse refusée, ou destination
   * sans délai donné (Monaco, armées). Monaco se reconnaît au code postal ou au
   * pays déclaré.
   */
  estimateDelivery(
    postalCode?: string | null,
    country?: string | null,
    now?: Date,
  ): DeliveryEstimate | null {
    if (this.deliveryRefusal(postalCode, country)) return null;
    if (MONACO_LABELS.has(countryLabel(country))) return null;
    const transit = findTerritory(postalCode, country)?.transit;
    return transit ? estimateDelivery(transit, now) : null;
  }

  /**
   * Motif de refus d'une adresse, ou `null` si elle est servie. Seule règle du
   * site : le panier l'affiche, la création de commande l'oppose.
   *
   * L'étranger se reconnaît au pays déclaré : 10115 est Berlin en Allemagne et une
   * commune de l'Aube en France. L'outre-mer se reconnaît au pays déclaré ou à la
   * zone du code postal (`UNSERVED_ZONES`). Les secteurs postaux aux armées (00) restent
   * acceptés au tarif de la métropole.
   */
  deliveryRefusal(
    postalCode?: string | null,
    country?: string | null,
  ): string | null {
    if (!isServedCountry(country)) return DELIVERY_REFUSED_MESSAGE;

    const code = compactPostalCode(postalCode);
    if (!/^\d{5}$/.test(code)) return INVALID_POSTAL_CODE_MESSAGE;

    if (code.startsWith('00')) return null;

    const territory = findTerritory(code, country);
    return territory && !UNSERVED_ZONES.has(territory.zone)
      ? null
      : DELIVERY_REFUSED_MESSAGE;
  }

  /**
   * Calculer les frais de port selon le poids total, le subtotal et la zone.
   *
   * Zone `france` : forfait sous le seuil, 0 à partir du seuil ; le poids ne
   * change pas le montant (ni palier, ni multi-colis, ni repli de grille).
   * Autres zones (Corse, DOM-TOM) : grille au poids, jamais de gratuité ; le
   * sous-total ne sert qu'à reconnaître le panier vide.
   */
  calculateByWeight(
    totalWeightG: number,
    subtotal: number,
    zone: ShippingZone = 'france',
  ): number {
    const rule = SHIPPING_POLICY[zone];

    if (rule.mode === 'flat') {
      // Panier vide : ni article (poids nul) ni montant. Un panier dont le poids
      // total vaut 0 mais qui a un montant paie le forfait.
      if (totalWeightG <= 0 && subtotal <= 0) {
        return 0;
      }
      return metropolitanShippingFeeTTC(subtotal);
    }

    // Panier vide : ni article (poids nul) ni montant. Aucun seuil de gratuité
    // dans ces zones : un panier qui a un montant paie toujours la grille, le
    // premier palier si son poids n'est pas transmis.
    if (totalWeightG <= 0 && subtotal <= 0) {
      return 0;
    }

    // Multi-colis si > 30kg
    if (totalWeightG > this.MAX_SINGLE_PACKAGE_G) {
      const nbPackages = Math.ceil(totalWeightG / this.MAX_SINGLE_PACKAGE_G);
      const weightPerPackage = totalWeightG / nbPackages;
      const feePerPackage = this.lookupTierFee(weightPerPackage, zone);
      const totalFee = feePerPackage * nbPackages;
      this.logger.log(
        `Multi-colis ${zone}: ${nbPackages} × ${feePerPackage}€ = ${totalFee}€ (${totalWeightG}g)`,
      );
      return Math.round(totalFee * 100) / 100;
    }

    return this.lookupTierFee(totalWeightG, zone);
  }

  /**
   * Lookup du tarif dans la grille pour un poids et une zone donnés
   */
  private lookupTierFee(
    weightG: number,
    zone: ShippingZone = 'france',
  ): number {
    const tiers = this.zoneTiers.get(zone) || this.zoneTiers.get('france');

    if (!tiers || tiers.length === 0) {
      // Aucune grille en mémoire (chargement pas encore terminé).
      return weightGridRule(zone).gridUnavailableFeeTTC;
    }

    for (const tier of tiers) {
      if (weightG >= tier.minWeightG && weightG < tier.maxWeightG) {
        return tier.feeTTC;
      }
    }

    // Si poids dépasse tous les paliers, prendre le dernier
    return tiers[tiers.length - 1].feeTTC;
  }

  /**
   * Poids total du panier, en grammes, via l'autorité unique du tarif.
   * Lecture groupée (aucun N+1) ; repli au forfait par article si le poids manque.
   */
  async getCartItemsWeight(items: CartItemWeight[]): Promise<number> {
    if (!items || items.length === 0) return 0;

    try {
      // Le poids vient de l'autorité unique : même ligne tarifaire retenue et
      // même conversion GRM/KGM que l'affichage du panier. Ce service avait sa
      // propre requête et sa propre copie de l'heuristique, si bien qu'un même
      // panier pouvait peser deux poids — donc coûter deux frais de port —
      // selon qu'on passait par /cart ou par /cart/shipping.
      //
      // La disponibilité n'entre PAS en compte : une pièce pèse le même poids
      // que son tarif soit à la vente ou non.
      const poidsParPiece = await this.piecePriceData.findWeightsInGrams(
        items.map((item) => Number(item.productId)),
      );

      let totalWeightG = 0;
      let fallbackCount = 0;

      for (const item of items) {
        const poids = poidsParPiece.get(Number(item.productId));
        if (poids === undefined) fallbackCount++;
        totalWeightG += (poids ?? this.DEFAULT_ITEM_WEIGHT_G) * item.quantity;
      }

      if (fallbackCount > 0) {
        this.logger.debug(
          `${fallbackCount}/${items.length} articles sans poids → fallback ${this.DEFAULT_ITEM_WEIGHT_G}g`,
        );
      }

      this.logger.debug(
        `Poids total panier: ${totalWeightG}g (${(totalWeightG / 1000).toFixed(2)}kg)`,
      );
      return totalWeightG;
    } catch (err) {
      // Repli assumé et journalisé : sans poids, aucun palier Colissimo ne peut
      // être choisi. Mieux vaut un port au forfait qu'un panier bloqué.
      this.logger.error(
        `Erreur getCartItemsWeight: ${err instanceof Error ? err.message : String(err)}`,
      );
      return items.reduce(
        (sum, item) => sum + this.DEFAULT_ITEM_WEIGHT_G * item.quantity,
        0,
      );
    }
  }
}
