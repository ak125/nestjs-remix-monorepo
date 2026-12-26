/**
 * 🔗 TYPES & CONSTANTS - HUBS CRAWL V10
 *
 * Types, interfaces, constants et utilitaires partagés
 * entre les services de génération de hubs.
 */

// ═══════════════════════════════════════════════════════════════════════════
// TYPES & INTERFACES
// ═══════════════════════════════════════════════════════════════════════════

export type HubType =
  | 'money'
  | 'new-pages'
  | 'stabilize'
  | 'gammes'
  | 'vehicules'
  | 'clusters';

export interface HubConfig {
  title: string;
  description: string;
  bucket?: 'hot' | 'new' | 'stable' | 'cold';
  pageTypes?: string[];
  maxUrls: number;
}

export interface SubCategory {
  name: string;
  /** pieces_gamme.pg_id. Jamais pg_name : renommer une gamme la sortirait de la liste. */
  gamme_ids: number[];
}

export interface FamilyClusterConfig {
  title: string;
  description: string;
  subcategories: SubCategory[];
}

export interface UrlWithPriority {
  url: string;
  subcategory: string;
  hasItem: number;
}

export interface HubGenerationResult {
  success: boolean;
  hubType: HubType;
  urlCount: number;
  filePath: string;
  error?: string;
}

// Legacy: Garder pour compatibilité (sera supprimé)
export interface ClusterConfig {
  title: string;
  description: string;
}

// ═══════════════════════════════════════════════════════════════════════════
// CONSTANTES PAGINATION
// ═══════════════════════════════════════════════════════════════════════════

export const MAX_URLS_PER_PART = 5000; // Max URLs par fichier part (idéal pour crawl)

// ═══════════════════════════════════════════════════════════════════════════
// CONFIGURATION DES HUBS
// ═══════════════════════════════════════════════════════════════════════════

export const HUB_CONFIGS: Record<HubType, HubConfig> = {
  money: {
    title: 'Pages prioritaires - Automecanik',
    description: 'Pages produits à fort trafic et conversion',
    bucket: 'hot',
    maxUrls: 5000,
  },
  'new-pages': {
    title: 'Nouvelles pages - Automecanik',
    description: 'Pages récemment publiées ou mises à jour',
    bucket: 'new',
    maxUrls: 1000,
  },
  stabilize: {
    title: 'Pages à stabiliser (J7) - Automecanik',
    description: 'Pages indexées depuis 7 jours nécessitant stabilisation',
    maxUrls: 2000,
  },
  gammes: {
    title: 'Catégories pièces auto - Automecanik',
    description: 'Toutes les catégories de pièces automobiles',
    pageTypes: ['category', 'canonical'],
    maxUrls: 500,
  },
  vehicules: {
    title: 'Véhicules compatibles - Automecanik',
    description: 'Toutes les marques et modèles de véhicules',
    pageTypes: ['listing', 'hub'],
    maxUrls: 2000,
  },
  clusters: {
    title: 'Groupes thématiques - Automecanik',
    description: 'Pages regroupées par thème',
    bucket: 'stable',
    maxUrls: 3000,
  },
};

// ═══════════════════════════════════════════════════════════════════════════
// 19 CLUSTERS FAMILLES - Structure optimisée SEO
// ═══════════════════════════════════════════════════════════════════════════

/**
 * 🔧 19 CLUSTERS FAMILLES - Structure optimisée SEO
 *
 * Stratégie: 1 fichier HTML par famille avec sections H2 par sous-catégorie
 * Avantages:
 * - Link juice concentré (19 fichiers vs 73)
 * - Crawl budget optimal
 * - Autorité thématique forte
 *
 * Source: catalog_family → pieces_gamme, clé pg_id (relevé du 2026-12-24).
 * « Sans gamme en base » : libellé qui ne correspondait déjà à aucun pg_name.
 */
export const FAMILY_CLUSTERS: Record<string, FamilyClusterConfig> = {
  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 1: FILTRES
  // ═══════════════════════════════════════════════════════════════════
  filtres: {
    title: 'Filtres - Automecanik',
    description:
      'Tous les filtres automobile: huile, air, habitacle, carburant',
    subcategories: [
      { name: 'Filtre à huile', gamme_ids: [7] },
      { name: 'Filtre à air', gamme_ids: [8] },
      { name: 'Filtre à carburant', gamme_ids: [9] },
      { name: "Filtre d'habitacle", gamme_ids: [424] },
      { name: 'Filtre de boîte auto', gamme_ids: [416] },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 2: FREINAGE
  // ═══════════════════════════════════════════════════════════════════
  freinage: {
    title: 'Freinage - Automecanik',
    description:
      'Système de freinage complet: plaquettes, disques, étriers, flexibles',
    subcategories: [
      { name: 'Plaquettes de frein', gamme_ids: [402] },
      { name: 'Disques de frein', gamme_ids: [82] },
      { name: 'Étriers de frein', gamme_ids: [78] },
      {
        name: 'Mâchoires et kits arrière',
        // Mâchoires de frein, Kit de freins arrière
        gamme_ids: [70, 3859],
      },
      { name: 'Capteurs ABS', gamme_ids: [412] },
      {
        name: 'Flexibles et câbles',
        // Flexible de frein, Câble de frein à main
        gamme_ids: [83, 124],
      },
      {
        name: 'Maître cylindre et servo',
        // Maître cylindre de frein, Servo frein, Cylindre de roue
        gamme_ids: [258, 74, 277],
      },
      {
        name: 'Tambours et témoins',
        // Tambour de frein, Témoin d'usure
        gamme_ids: [123, 407],
      },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 3: DISTRIBUTION
  // ═══════════════════════════════════════════════════════════════════
  distribution: {
    title: 'Distribution - Automecanik',
    description: 'Kits distribution, courroies, chaînes et pompes à eau',
    subcategories: [
      { name: 'Kit de distribution', gamme_ids: [307] },
      { name: 'Courroie de distribution', gamme_ids: [306] },
      {
        name: 'Chaîne de distribution',
        // Chaîne de distribution, Kit de chaîne de distribution
        gamme_ids: [1123, 1389],
      },
      { name: "Courroie d'accessoire", gamme_ids: [10] },
      {
        name: 'Galet tendeur',
        // Sans gamme en base : Galet tendeur
        gamme_ids: [],
      },
      { name: 'Pompe à eau', gamme_ids: [1260] },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 4: ALLUMAGE ET PRÉCHAUFFAGE
  // ═══════════════════════════════════════════════════════════════════
  allumage: {
    title: 'Allumage et Préchauffage - Automecanik',
    description: 'Bougies, bobines, faisceaux et préchauffage diesel',
    subcategories: [
      { name: "Bougies d'allumage", gamme_ids: [686] },
      {
        name: 'Bougies de préchauffage',
        // Bougie de préchauffage, Boîtier de préchauffage
        gamme_ids: [243, 1750],
      },
      { name: "Bobines d'allumage", gamme_ids: [689] },
      { name: "Faisceaux d'allumage", gamme_ids: [685] },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 5: DIRECTION ET LIAISON AU SOL
  // ═══════════════════════════════════════════════════════════════════
  direction: {
    title: 'Direction et Liaison au sol - Automecanik',
    description: 'Rotules, bras, biellettes, roulements et crémaillères',
    subcategories: [
      {
        name: 'Rotules',
        // Rotule de direction, Rotule de suspension
        gamme_ids: [2066, 2462],
      },
      { name: 'Bras de suspension', gamme_ids: [273] },
      {
        name: 'Biellettes stabilisatrices',
        // Biellette de barre stabilisatrice, Barre stabilisatrice
        gamme_ids: [3230, 274],
      },
      {
        name: 'Roulements de roue',
        // Roulement de roue, Moyeu de roue
        gamme_ids: [655, 653],
      },
      { name: 'Crémaillère de direction', gamme_ids: [286] },
      { name: 'Barres de direction', gamme_ids: [285] },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 6: SUSPENSION
  // ═══════════════════════════════════════════════════════════════════
  suspension: {
    title: 'Amortisseurs et Suspension - Automecanik',
    description: 'Amortisseurs, butées et ressorts de suspension',
    subcategories: [
      { name: 'Amortisseurs', gamme_ids: [854] },
      { name: 'Ressorts de suspension', gamme_ids: [188] },
      {
        name: 'Butées de suspension',
        // Kit de butée de suspension, Butée élastique d'amortisseur
        gamme_ids: [1632, 1182],
      },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 7: SUPPORT MOTEUR
  // ═══════════════════════════════════════════════════════════════════
  'support-moteur': {
    title: 'Support moteur - Automecanik',
    description: 'Supports moteur et boîte de vitesses',
    subcategories: [
      { name: 'Supports moteur', gamme_ids: [247] },
      { name: 'Supports boîte de vitesse', gamme_ids: [249] },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 8: EMBRAYAGE
  // ═══════════════════════════════════════════════════════════════════
  embrayage: {
    title: 'Embrayage - Automecanik',
    description: 'Kits embrayage, butées, volants moteur et commandes',
    subcategories: [
      { name: "Kit d'embrayage", gamme_ids: [479] },
      { name: 'Volant moteur', gamme_ids: [577] },
      { name: "Butée d'embrayage", gamme_ids: [48] },
      {
        name: 'Commande embrayage',
        // Emetteur d'embrayage, Récepteur d'embrayage, Câble d'embrayage
        gamme_ids: [234, 620, 478],
      },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 9: TRANSMISSION
  // ═══════════════════════════════════════════════════════════════════
  transmission: {
    title: 'Transmission - Automecanik',
    description: 'Cardans, soufflets et transmissions',
    subcategories: [
      { name: 'Cardans', gamme_ids: [13] },
      {
        name: 'Soufflets de cardan',
        // Soufflet de Cardan, Bague d'étanchéité cardan
        gamme_ids: [193, 624],
      },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 10: SYSTÈME ÉLECTRIQUE
  // ═══════════════════════════════════════════════════════════════════
  electrique: {
    title: 'Système électrique - Automecanik',
    description: 'Alternateurs, démarreurs et neimans',
    subcategories: [
      { name: 'Alternateurs', gamme_ids: [4] },
      { name: 'Démarreurs', gamme_ids: [2] },
      { name: 'Neimans', gamme_ids: [1367] },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 11: CAPTEURS
  // ═══════════════════════════════════════════════════════════════════
  capteurs: {
    title: 'Capteurs - Automecanik',
    description: 'Tous les capteurs: ABS, vitesse, température, pression',
    subcategories: [
      {
        name: 'Capteurs vilebrequin',
        // Sans gamme en base : Capteur de vilebrequin
        gamme_ids: [],
      },
      { name: 'Capteurs arbre à cames', gamme_ids: [3946] },
      { name: 'Capteurs ABS', gamme_ids: [412] },
      {
        name: 'Capteurs température',
        // Capteur température d'air admission
        // Sans gamme en base : Capteur température d'eau, Capteur température huile
        gamme_ids: [3939],
      },
      {
        name: 'Capteurs pression',
        // Capteur de pression Common Rail, Capteur pression du tuyau d'admission
        // Sans gamme en base : Capteur de pression de suralimentation
        gamme_ids: [3996, 3947],
      },
      {
        name: 'Autres capteurs',
        // Capteur de cognement, Capteur de pédale d'accélérateur, Capteur position papillon
        // Sans gamme en base : Capteur de vitesse
        gamme_ids: [3921, 3908, 3940],
      },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 12: ALIMENTATION
  // ═══════════════════════════════════════════════════════════════════
  alimentation: {
    title: "Système d'alimentation - Automecanik",
    description: 'Débitmètres, vannes EGR, pompes et injecteurs',
    subcategories: [
      { name: 'Injecteurs', gamme_ids: [3902] },
      { name: 'Vannes EGR', gamme_ids: [1145] },
      {
        name: 'Pompes à carburant',
        // Pompe à carburant, Pompe à injection
        gamme_ids: [458, 3904],
      },
      { name: "Débitmètres d'air", gamme_ids: [3927] },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 13: MOTEUR
  // ═══════════════════════════════════════════════════════════════════
  moteur: {
    title: 'Moteur - Automecanik',
    description: 'Joints, culasses, carters et pièces moteur',
    subcategories: [
      { name: 'Joints de culasse', gamme_ids: [318] },
      { name: "Carters d'huile", gamme_ids: [592] },
      {
        name: 'Joints et couvercles',
        // Joint de cache culbuteurs
        // Sans gamme en base : Couvre culasse, Joint cache culbuteur
        gamme_ids: [321],
      },
      {
        name: 'Pièces moteur',
        // Arbre à came, Chemise de cylindre
        // Sans gamme en base : Culasse, Poussoir
        gamme_ids: [566, 589],
      },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 14: REFROIDISSEMENT
  // ═══════════════════════════════════════════════════════════════════
  refroidissement: {
    title: 'Refroidissement - Automecanik',
    description: 'Pompes à eau, radiateurs, thermostats et durits',
    subcategories: [
      { name: 'Pompes à eau', gamme_ids: [1260] },
      { name: 'Radiateurs', gamme_ids: [470] },
      { name: 'Thermostats', gamme_ids: [316] },
      {
        name: 'Durits et vases',
        // Durite de refroidissement, Vase d'expansion, Bouchon de radiateur
        gamme_ids: [475, 397, 548],
      },
      {
        name: 'Motoventilateurs',
        // Sans gamme en base : Motoventilateur
        gamme_ids: [],
      },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 15: CLIMATISATION
  // ═══════════════════════════════════════════════════════════════════
  climatisation: {
    title: 'Climatisation - Automecanik',
    description: 'Compresseurs, condenseurs, évaporateurs et détendeurs',
    subcategories: [
      { name: 'Compresseurs de clim', gamme_ids: [447] },
      { name: 'Condenseurs', gamme_ids: [448] },
      { name: 'Évaporateurs', gamme_ids: [471] },
      {
        name: 'Détendeurs et bouteilles',
        // Détendeur de climatisation, Bouteille déshydratante
        gamme_ids: [183, 851],
      },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 16: ÉCHAPPEMENT
  // ═══════════════════════════════════════════════════════════════════
  echappement: {
    title: 'Échappement - Automecanik',
    description: 'Silencieux, catalyseurs, FAP et sondes lambda',
    subcategories: [
      { name: 'Catalyseurs', gamme_ids: [429] },
      { name: 'FAP', gamme_ids: [1256] },
      { name: 'Sondes lambda', gamme_ids: [3922] },
      {
        name: 'Silencieux et tubes',
        // Silencieux, Tube d'échappement
        gamme_ids: [26, 17],
      },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 17: ÉCLAIRAGE
  // ═══════════════════════════════════════════════════════════════════
  eclairage: {
    title: 'Éclairage - Automecanik',
    description: 'Feux avant, arrière, clignotants et commandes',
    subcategories: [
      { name: 'Phares et feux avant', gamme_ids: [259] },
      { name: 'Feux arrière', gamme_ids: [290] },
      { name: 'Clignotants', gamme_ids: [62] },
      { name: "Commandes d'éclairage", gamme_ids: [809] },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 18: ACCESSOIRES
  // ═══════════════════════════════════════════════════════════════════
  accessoires: {
    title: 'Accessoires - Automecanik',
    description: 'Balais essuie-glace, rétroviseurs, lève-vitres et attelages',
    subcategories: [
      { name: 'Essuie-glaces', gamme_ids: [298] },
      {
        name: 'Rétroviseurs',
        // Sans gamme en base : Rétroviseur extérieur (pg_id 50 porte un double espace dans pg_name)
        gamme_ids: [],
      },
      { name: 'Lève-vitres', gamme_ids: [1561] },
      { name: 'Attelages', gamme_ids: [39] },
    ],
  },

  // ═══════════════════════════════════════════════════════════════════
  // FAMILLE 19: TURBO
  // ═══════════════════════════════════════════════════════════════════
  turbo: {
    title: 'Turbo - Automecanik',
    description: 'Turbos et intercoolers',
    subcategories: [
      { name: 'Turbos', gamme_ids: [2234] },
      { name: 'Intercoolers', gamme_ids: [468] },
    ],
  },
};

// Convertir FAMILY_CLUSTERS en ancien format pour compatibilité temporaire
export const CLUSTER_CONFIGS: Record<string, ClusterConfig> =
  Object.fromEntries(
    Object.entries(FAMILY_CLUSTERS).map(([slug, config]) => [
      slug,
      {
        title: config.title,
        description: config.description,
      },
    ]),
  );

// ═══════════════════════════════════════════════════════════════════════════
// PURE UTILITY FUNCTIONS
// ═══════════════════════════════════════════════════════════════════════════

export function slugify(str: string): string {
  return str
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '') // Supprime les accents
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

export function htmlEscape(str: string): string {
  return str
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

export function generateSignature(
  urlCount: number,
  pipeline: string = 'v10-robust',
): string {
  return `
<!-- ═══════════════════════════════════════════════════════════ -->
<!-- Hub generated by SitemapV10HubsService -->
<!-- Pipeline: ${pipeline} -->
<!-- Generated: ${new Date().toISOString()} -->
<!-- URLs: ${urlCount} -->
<!-- ═══════════════════════════════════════════════════════════ -->`;
}

export function chunkArray<T>(array: T[], size: number): T[][] {
  const chunks: T[][] = [];
  for (let i = 0; i < array.length; i += size) {
    chunks.push(array.slice(i, i + size));
  }
  return chunks;
}

export function sortUrlsByPriority(urls: UrlWithPriority[]): UrlWithPriority[] {
  return [...urls].sort((a, b) => b.hasItem - a.hasItem);
}
