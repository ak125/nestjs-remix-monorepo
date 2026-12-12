/**
 * Vocabulaire validé du diagnostic, tel que servi par l'API en DEV le
 * 12 déc. 2026 à 22:42 UTC (lecture seule) :
 *   GET /api/diagnostic-engine/systems
 *   GET /api/diagnostic-engine/symptoms?system=<slug> (12 systèmes)
 *   GET /api/diagnostic-engine/vocab-clusters (catégories WIKI)
 * Relevé daté pour les tests : la source reste l'API, pas ce fichier.
 */
export const SYSTEMS = [
  {
    slug: "freinage",
    label: "Système de freinage",
    description:
      "Circuit de freinage hydraulique : plaquettes, disques, étriers, flexibles, liquide",
  },
  {
    slug: "demarrage_charge",
    label: "Démarrage et circuit de charge",
    description:
      "Batterie, démarreur, alternateur, circuit de charge, préchauffage diesel",
  },
  {
    slug: "refroidissement",
    label: "Système de refroidissement",
    description:
      "Circuit de refroidissement moteur : radiateur, thermostat, pompe à eau, ventilateur, durites, liquide",
  },
  {
    slug: "distribution",
    label: "Système de distribution",
    description:
      "Courroie/chaîne de distribution, galets tendeurs, pompe à eau entraînée",
  },
  {
    slug: "embrayage",
    label: "Système d'embrayage",
    description:
      "Disque, mécanisme, butée, volant moteur, commande hydraulique",
  },
  {
    slug: "suspension",
    label: "Suspension et amortisseurs",
    description: "Amortisseurs, ressorts, rotules, silentblocs, coupelles",
  },
  {
    slug: "direction",
    label: "Direction",
    description: "Crémaillère, pompe DA, rotules et biellettes de direction",
  },
  {
    slug: "echappement",
    label: "Échappement et catalyseur",
    description:
      "Catalyseur, FAP, sonde lambda, silencieux, collecteur, flexible",
  },
  {
    slug: "filtration",
    label: "Filtration",
    description: "Filtres à huile, air, carburant, habitacle",
  },
  {
    slug: "injection",
    label: "Injection et alimentation",
    description: "Injecteurs, pompe HP, rampe commune, régulateur pression",
  },
  {
    slug: "transmission",
    label: "Transmission et boîte de vitesses",
    description: "Boîte manuelle/auto, cardans, soufflets, différentiel",
  },
  {
    slug: "eclairage",
    label: "Éclairage et signalisation",
    description: "Phares, feux, ampoules, optiques, signalisation",
  },
];

export const SYMPTOMS_BY_SYSTEM: Record<
  string,
  { slug: string; label: string; urgency: string; description: string }[]
> = {
  freinage: [
    {
      slug: "brake_noise_grinding",
      label: "Bruit sourd / grondement au freinage",
      urgency: "haute",
      description:
        "Grondement au freinage appuyé, vibration ressentie dans la pédale",
    },
    {
      slug: "brake_noise_metallic",
      label: "Grincement aigu au freinage",
      urgency: "haute",
      description:
        "Son métallique aigu au moment du freinage léger ou modéré, type crissement",
    },
    {
      slug: "brake_pulling_side",
      label: "Véhicule tire d'un côté au freinage",
      urgency: "haute",
      description: "Déviation latérale du véhicule lors du freinage",
    },
    {
      slug: "brake_soft_pedal",
      label: "Pédale de frein molle",
      urgency: "haute",
      description:
        "Pédale de frein qui s'enfonce anormalement, manque de résistance",
    },
    {
      slug: "brake_vibration_pedal",
      label: "Vibration dans la pédale de frein",
      urgency: "moyenne",
      description: "Vibration ressentie dans la pédale lors du freinage",
    },
  ],
  demarrage_charge: [
    {
      slug: "battery_drains_overnight",
      label: "Batterie se décharge en une nuit",
      urgency: "moyenne",
      description: "Véhicule ne démarre plus après une nuit de stationnement",
    },
    {
      slug: "battery_warning_light",
      label: "Voyant batterie allumé moteur tournant",
      urgency: "haute",
      description: "Le voyant batterie reste allumé ou s'allume en roulant",
    },
    {
      slug: "start_click_no_crank",
      label: "Claquement sans rotation du moteur",
      urgency: "haute",
      description:
        "Un ou plusieurs clacs au démarrage mais le démarreur ne tourne pas",
    },
    {
      slug: "start_cold_only",
      label: "Difficulté de démarrage à froid uniquement",
      urgency: "moyenne",
      description:
        "Le véhicule peine à démarrer par temps froid mais démarre normalement à chaud",
    },
    {
      slug: "start_cranks_no_fire",
      label: "Le démarreur tourne mais le moteur ne part pas",
      urgency: "haute",
      description: "Le moteur est entraîné normalement mais refuse de démarrer",
    },
    {
      slug: "start_nothing_happens",
      label: "Rien ne se passe au démarrage",
      urgency: "haute",
      description:
        "Aucun bruit, aucune réaction en tournant la clé ou en appuyant sur le bouton start",
    },
    {
      slug: "start_slow_crank",
      label: "Démarrage lent / laborieux",
      urgency: "moyenne",
      description: "Le démarreur tourne lentement, le moteur peine à se lancer",
    },
  ],
  refroidissement: [
    {
      slug: "coolant_leak_visible",
      label: "Fuite de liquide de refroidissement",
      urgency: "moyenne",
      description: "Flaque verte, orange ou rose sous le véhicule à l'arrêt",
    },
    {
      slug: "engine_slow_warmup",
      label: "Moteur long à chauffer",
      urgency: "basse",
      description:
        "Température ne monte pas après 10 km, surtout par temps froid",
    },
    {
      slug: "heater_weak",
      label: "Chauffage habitacle faible",
      urgency: "basse",
      description: "Air tiède au lieu de chaud malgré le moteur à température",
    },
    {
      slug: "temp_gauge_unstable",
      label: "Température instable",
      urgency: "moyenne",
      description:
        "L'aiguille de température oscille de façon anormale en roulant",
    },
    {
      slug: "temp_rises_fast",
      label: "Température monte rapidement",
      urgency: "haute",
      description: "L'aiguille passe dans le rouge en moins de 10 minutes",
    },
    {
      slug: "temp_warning_light",
      label: "Voyant température allumé",
      urgency: "haute",
      description:
        "Le voyant rouge de température s'allume en roulant ou à l'arrêt",
    },
  ],
  distribution: [
    {
      slug: "bruit_claquement_moteur",
      label: "Bruit de claquement moteur",
      urgency: "haute",
      description:
        "Claquement rythmique lié au régime, au ralenti ou à l'accélération",
    },
    {
      slug: "perte_puissance_distribution",
      label: "Perte de puissance",
      urgency: "moyenne",
      description: "Moteur qui tire moins en accélération",
    },
    {
      slug: "sifflement_demarrage",
      label: "Sifflement au démarrage",
      urgency: "moyenne",
      description:
        "Son aigu type courroie patinante, à froid, disparaît à chaud",
    },
    {
      slug: "temoin_moteur_distribution",
      label: "Témoin moteur allumé",
      urgency: "moyenne",
      description: "Voyant moteur orange fixe, aléatoire",
    },
  ],
  embrayage: [
    {
      slug: "bruit_debrayage",
      label: "Bruit au débrayage",
      urgency: "moyenne",
      description: "Grincement, sifflement ou claquement à l'appui pédale",
    },
    {
      slug: "difficulte_passage_vitesses",
      label: "Difficulté passage vitesses",
      urgency: "moyenne",
      description: "Craquements ou résistance au passage, à froid ou constant",
    },
    {
      slug: "patinage_embrayage",
      label: "Patinage embrayage",
      urgency: "haute",
      description:
        "Régime monte sans accélération proportionnelle, en côte ou forte accélération",
    },
    {
      slug: "pedale_embrayage_dure",
      label: "Pédale d'embrayage dure",
      urgency: "moyenne",
      description:
        "Résistance excessive à chaque actionnement, fatigue musculaire",
    },
    {
      slug: "pedale_molle_spongieuse",
      label: "Pédale molle ou spongieuse",
      urgency: "moyenne",
      description: "Course excessive, point de patinage haut",
    },
  ],
  suspension: [
    {
      slug: "bruits_suspension",
      label: "Bruits de suspension",
      urgency: "moyenne",
      description: "Claquements, cognements sur routes dégradées",
    },
    {
      slug: "claquements_sourds",
      label: "Claquements sourds",
      urgency: "moyenne",
      description: "Bruit sourd côté roue au départ, freinage ou dos d'âne",
    },
    {
      slug: "rebonds_excessifs",
      label: "Rebonds excessifs",
      urgency: "haute",
      description:
        "Véhicule continue de rebondir après dos d'âne, plus de 2 rebonds",
    },
    {
      slug: "tenue_route_degradee",
      label: "Tenue de route dégradée",
      urgency: "haute",
      description: "Véhicule flottant, instable en virage ou freinage",
    },
    {
      slug: "usure_pneus_anormale",
      label: "Usure pneus anormale",
      urgency: "moyenne",
      description: "Usure en vagues ou facettes, visible au contrôle",
    },
    {
      slug: "vehicule_affaisse",
      label: "Véhicule affaissé",
      urgency: "haute",
      description: "Un côté plus bas que l'autre à l'arrêt",
    },
  ],
  direction: [
    {
      slug: "bruit_direction",
      label: "Bruits en braquant",
      urgency: "moyenne",
      description: "Craquement, grincement ou sifflement en tournant le volant",
    },
    {
      slug: "direction_lourde",
      label: "Direction lourde",
      urgency: "haute",
      description: "Volant dur, résistance excessive, surtout à basse vitesse",
    },
    {
      slug: "fuite_liquide_da",
      label: "Fuite de liquide DA",
      urgency: "haute",
      description: "Fuite visible sur crémaillère, raccords ou bocal DA",
    },
    {
      slug: "jeu_volant",
      label: "Jeu dans le volant",
      urgency: "haute",
      description: "Volant tourne sans que les roues bougent, direction floue",
    },
  ],
  echappement: [
    {
      slug: "bruit_echappement_fort",
      label: "Bruit d'échappement fort",
      urgency: "moyenne",
      description: "Bruit métallique, souffle ou grondement sous la voiture",
    },
    {
      slug: "fumee_anormale",
      label: "Fumée anormale échappement",
      urgency: "haute",
      description: "Fumée noire, blanche épaisse ou bleue persistante",
    },
    {
      slug: "odeur_gaz_habitacle",
      label: "Odeur de gaz dans l'habitacle",
      urgency: "haute",
      description: "Odeur d'échappement perceptible dans l'habitacle",
    },
    {
      slug: "perte_puissance_echappement",
      label: "Perte de puissance + voyant",
      urgency: "haute",
      description: "Moteur qui étouffe à l'accélération, voyant moteur allumé",
    },
  ],
  filtration: [
    {
      slug: "odeur_habitacle",
      label: "Odeur désagréable habitacle",
      urgency: "basse",
      description: "Odeur de moisi ou d'huile brûlée à la ventilation",
    },
    {
      slug: "perte_puissance_filtration",
      label: "Perte de puissance moteur",
      urgency: "moyenne",
      description: "Moteur manque de souffle, accélération molle",
    },
    {
      slug: "surconsommation_carburant",
      label: "Surconsommation carburant",
      urgency: "basse",
      description: "Consommation anormalement élevée sans changement d'usage",
    },
    {
      slug: "voyant_huile",
      label: "Voyant huile allumé",
      urgency: "critique",
      description: "Voyant pression huile rouge au ralenti ou en virage",
    },
  ],
  injection: [
    {
      slug: "demarrage_difficile_injection",
      label: "Démarrage difficile",
      urgency: "haute",
      description: "Plusieurs tentatives nécessaires, surtout à froid",
    },
    {
      slug: "fumee_noire_injection",
      label: "Fumée noire diesel",
      urgency: "moyenne",
      description: "Fumée noire épaisse à l'accélération franche",
    },
    {
      slug: "moteur_broute",
      label: "Moteur qui broute",
      urgency: "moyenne",
      description: "À-coups et ratés en accélération ou montée en régime",
    },
    {
      slug: "perte_puissance_injection",
      label: "Perte de puissance brutale",
      urgency: "haute",
      description: "Mode dégradé, voyant moteur, puissance limitée",
    },
    {
      slug: "ralenti_instable",
      label: "Ralenti instable",
      urgency: "moyenne",
      description: "Variations RPM au ralenti, vibrations",
    },
  ],
  transmission: [
    {
      slug: "claquement_virage_transmission",
      label: "Claquement en virage",
      urgency: "haute",
      description:
        "Claquement sec en accélération/décélération dans les virages, soufflet cardan suspect",
    },
    {
      slug: "craquement_passage_vitesse",
      label: "Craquement au passage de vitesse",
      urgency: "moyenne",
      description:
        "Craquement sur un rapport, pire à froid, synchroniseurs suspects",
    },
    {
      slug: "fuite_huile_boite",
      label: "Fuite d'huile de boîte",
      urgency: "haute",
      description:
        "Traces d'huile sous la voiture au niveau de la boîte de vitesses",
    },
    {
      slug: "vibration_acceleration",
      label: "Vibration à l'accélération",
      urgency: "moyenne",
      description: "Vibration proportionnelle à la vitesse, dans l'habitacle",
    },
  ],
  eclairage: [
    {
      slug: "ampoule_grille_frequemment",
      label: "Ampoules grillent fréquemment",
      urgency: "moyenne",
      description: "Remplacement fréquent, surtension ou mauvais support",
    },
    {
      slug: "feu_hs",
      label: "Feu ne fonctionne pas",
      urgency: "haute",
      description: "Un ou plusieurs feux inactifs, fusible ou ampoule",
    },
    {
      slug: "phare_faible",
      label: "Phares faibles",
      urgency: "moyenne",
      description:
        "Luminosité réduite, ampoules vieillissantes ou optiques ternies",
    },
    {
      slug: "reglage_phare_incorrect",
      label: "Réglage phares incorrect",
      urgency: "moyenne",
      description:
        "Éblouissement véhicules en face ou éclairage trop bas, après chargement ou remplacement",
    },
  ],
};

export const CATEGORIES = [
  {
    slug: "embrayage",
    label: "Embrayage",
    description: "Patinage, bruits, vibrations pédale",
  },
  {
    slug: "freinage",
    label: "Freinage",
    description: "Sifflements, vibrations, efficacité réduite",
  },
  {
    slug: "moteur",
    label: "Moteur",
    description: "Claquements, fumées, perte de puissance",
  },
  {
    slug: "suspension",
    label: "Suspension",
    description: "Cognements, tenue de route dégradée",
  },
  {
    slug: "electricite",
    label: "Électricité",
    description: "Voyants allumés, démarrage difficile",
  },
  {
    slug: "refroidissement",
    label: "Refroidissement",
    description: "Surchauffe, fuites liquide, ventilateur",
  },
];

/**
 * Body of the three vocabulary endpoints as DEV served them; `undefined` for
 * any other URL.
 */
export function vocabularyResponse(url: string): unknown {
  if (url === "/api/diagnostic-engine/systems")
    return { success: true, systems: SYSTEMS };
  if (url === "/api/diagnostic-engine/vocab-clusters")
    return {
      entity_data: {
        clusters: CATEGORIES.map(({ slug, ...rest }) => ({
          id: slug,
          ...rest,
        })),
      },
    };
  const system = new URL(url, "http://x").searchParams.get("system");
  if (url.startsWith("/api/diagnostic-engine/symptoms?") && system)
    return { success: true, symptoms: SYMPTOMS_BY_SYSTEM[system] };
  return undefined;
}
