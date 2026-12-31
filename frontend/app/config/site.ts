/**
 * 🔧 Configuration centralisée du site
 *
 * Permet de gérer facilement les informations de contact,
 * promotions et autres configurations sans toucher au code
 */

export const SITE_CONFIG = {
  name: "Automecanik",
  tagline: "Pièces auto à prix pas cher",

  /**
   * Logo de l'entreprise dans les données structurées (592 × 140). Google demande au
   * moins 112 × 112 px : logo-navbar-v2.webp (296 × 70) est trop petit.
   */
  logo: {
    path: "/logo-navbar-v2@2x.webp",
    url: "https://www.automecanik.com/logo-navbar-v2@2x.webp",
  },

  contact: {
    phone: {
      display: "01 48 47 96 27",
      raw: "+33148479627",
      hours: "Lun-Ven 9h-18h, Sam 9h-13h",
    },
    email: "contact@automecanik.com", // Vérifier si domaine actif
  },

  social: {
    facebook: "https://www.facebook.com/Automecanik63",
    instagram: "https://www.instagram.com/automecanik.co",
    youtube: "https://www.youtube.com/@automecanik8508",
  },

  catalog: {
    // Pièces distinctes vendables au sens de
    // backend/src/database/services/vendable.ts.
    partsForSale: "Plus de 300\u{a0}000 pièces en vente",
  },

  features: {
    blog: {
      enabled: true,
      launchDate: new Date("2025-11-01"), // Date de lancement du blog
      showNewBadge: true, // Affiche "Nouveau" pendant 30 jours
    },
  },
};

// Helper pour vérifier si une feature est nouvelle
export const isFeatureNew = (launchDate: Date, daysThreshold = 30): boolean => {
  const now = Date.now();
  const launch = launchDate.getTime();
  const daysSinceLaunch = (now - launch) / (24 * 60 * 60 * 1000);
  return daysSinceLaunch < daysThreshold && daysSinceLaunch >= 0;
};
