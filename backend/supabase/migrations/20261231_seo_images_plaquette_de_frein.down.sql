-- =============================================================================
-- Retour de 20261231_seo_images_plaquette_de_frein.sql : retire les photos de l'affichage
-- Date      : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée    : dix-sept lignes de public.__seo_r1_image_prompts et public.__seo_r3_image_prompts, gamme 402.
--             Les lignes ajoutées restent en base, retirées de l'affichage.
--             Aucun DDL, aucun DELETE.
-- =============================================================================
-- GARDE  : état exact de chaque ligne.
--          Déjà fait : rien à écrire. Tout autre état : erreur, rien n'est écrit.
-- À lancer à la main seulement.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $img_402_r$
DECLARE
  v_lignes constant jsonb := $lignes$
[
 {
  "table": "r1",
  "slot": "HERO",
  "section": "R1_S1_HERO",
  "sujet": "hero",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-ouverture-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein neuves",
   "rip_caption": null,
   "rip_aspect_ratio": "1:1",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-ouverture-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein neuves",
   "rip_caption": null,
   "rip_aspect_ratio": "1:1",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r1",
  "slot": "TYPES",
  "section": "R1_S4_MICRO_SEO",
  "sujet": "types",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-types-20261231.jpg",
   "rip_alt_text": "Plaquettes de frein avant, plaquette arrière en place et plaquette avec témoin d'usure électrique",
   "rip_caption": "En haut, deux plaquettes avant. En bas, une plaquette arrière en place et une plaquette avec son témoin d'usure électrique.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    },
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    },
    {
     "auteur": "JFK KARZ",
     "source": "https://www.youtube.com/watch?v=G5yPmIyfuJQ",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-types-20261231.jpg",
   "rip_alt_text": "Plaquettes de frein avant, plaquette arrière en place et plaquette avec témoin d'usure électrique",
   "rip_caption": "En haut, deux plaquettes avant. En bas, une plaquette arrière en place et une plaquette avec son témoin d'usure électrique.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    },
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    },
    {
     "auteur": "JFK KARZ",
     "source": "https://www.youtube.com/watch?v=G5yPmIyfuJQ",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r1",
  "slot": "OG",
  "section": "META",
  "sujet": "og",
  "largeur": 1200,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-partage-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein neuves",
   "rip_caption": null,
   "rip_aspect_ratio": "1200:630",
   "rip_priority_rank": 5,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-partage-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein neuves",
   "rip_caption": null,
   "rip_aspect_ratio": "1200:630",
   "rip_priority_rank": 5,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r3",
  "slot": "HERO_IMAGE",
  "section": "HERO",
  "sujet": "hero_piece",
  "largeur": 800,
  "id": 9,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-ouverture-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein neuves",
   "rip_caption": null,
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": null,
   "rip_alt_text": "Plaquette de frein : guide complet",
   "rip_caption": "Plaquette de frein neuf — vue studio",
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": null,
   "rip_credit": null,
   "rip_status": "pending",
   "rip_selected": true
  }
 },
 {
  "table": "r3",
  "slot": "OG_IMAGE",
  "section": "META",
  "sujet": "og",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-partage-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein neuves",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-partage-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein neuves",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r3",
  "slot": "S1_PHOTO_1",
  "section": "S1",
  "sujet": "photo",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-avant-20261231.jpg",
   "rip_alt_text": "Plaquettes de frein avant",
   "rip_caption": "Plaquettes avant",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-avant-20261231.jpg",
   "rip_alt_text": "Plaquettes de frein avant",
   "rip_caption": "Plaquettes avant",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r3",
  "slot": "S1_PHOTO_2",
  "section": "S1",
  "sujet": "photo",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-arriere-20261231.jpg",
   "rip_alt_text": "Plaquette de frein arrière en place",
   "rip_caption": "Plaquette arrière",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-arriere-20261231.jpg",
   "rip_alt_text": "Plaquette de frein arrière en place",
   "rip_caption": "Plaquette arrière",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r3",
  "slot": "S1_PHOTO_3",
  "section": "S1",
  "sujet": "photo",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-temoin-electrique-20261231.jpg",
   "rip_alt_text": "Plaquette de frein avec témoin d'usure électrique",
   "rip_caption": "Avec témoin d'usure électrique",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 3,
   "rip_credit": [
    {
     "auteur": "JFK KARZ",
     "source": "https://www.youtube.com/watch?v=G5yPmIyfuJQ",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-temoin-electrique-20261231.jpg",
   "rip_alt_text": "Plaquette de frein avec témoin d'usure électrique",
   "rip_caption": "Avec témoin d'usure électrique",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 3,
   "rip_credit": [
    {
     "auteur": "JFK KARZ",
     "source": "https://www.youtube.com/watch?v=G5yPmIyfuJQ",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r3",
  "slot": "S2_SYMPTOM_IMAGE",
  "section": "S2",
  "sujet": "symptom_visual",
  "largeur": 800,
  "id": 10,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-ancienne-plaquette-20261231.jpg",
   "rip_alt_text": "Main gantée qui tient une ancienne plaquette de frein près du disque",
   "rip_caption": "Ancienne plaquette sortie de son support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": null,
   "rip_alt_text": "Symptomes usure Plaquette de frein : Temoin d'usure qui touche le disque (gri",
   "rip_caption": "Plaquette de frein use — Temoin d'usure qui touche le disque (grincement metallique)",
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_credit": null,
   "rip_status": "pending",
   "rip_selected": true
  }
 },
 {
  "table": "r3",
  "slot": "S2_DIAG_PHOTO_1",
  "section": "S2_DIAG",
  "sujet": "photo",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-usure-au-metal-20261231.jpg",
   "rip_alt_text": "Plaquette de frein sans garniture, usée jusqu'au métal",
   "rip_caption": "Il n'y a plus de garniture : le métal a frotté sur le disque",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "Shop Foreman Garage",
     "source": "https://www.youtube.com/watch?v=CGya9hP1tBs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-usure-au-metal-20261231.jpg",
   "rip_alt_text": "Plaquette de frein sans garniture, usée jusqu'au métal",
   "rip_caption": "Il n'y a plus de garniture : le métal a frotté sur le disque",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "Shop Foreman Garage",
     "source": "https://www.youtube.com/watch?v=CGya9hP1tBs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r3",
  "slot": "S3_SCHEMA_IMAGE",
  "section": "S3",
  "sujet": "comparison_schema",
  "largeur": 800,
  "id": 11,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-comparer-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein comparées avant le montage",
   "rip_caption": "Comparez les plaquettes avant de les monter",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": null,
   "rip_alt_text": "Schema comparatif Plaquette de frein",
   "rip_caption": "Plaquette de frein vs disque de frein — schema comparatif",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": null,
   "rip_status": "pending",
   "rip_selected": true
  }
 },
 {
  "table": "r3",
  "slot": "S4_DEPOSE_PHOTO_1",
  "section": "S4_DEPOSE",
  "sujet": "photo",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-etrier-suspendu-20261231.jpg",
   "rip_alt_text": "Étrier de frein suspendu par un crochet",
   "rip_caption": "L'étrier est suspendu par un crochet",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-etrier-suspendu-20261231.jpg",
   "rip_alt_text": "Étrier de frein suspendu par un crochet",
   "rip_caption": "L'étrier est suspendu par un crochet",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r3",
  "slot": "S4_DEPOSE_PHOTO_2",
  "section": "S4_DEPOSE",
  "sujet": "photo",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-deposer-plaquette-20261231.jpg",
   "rip_alt_text": "Main gantée qui retire une plaquette de frein",
   "rip_caption": "La plaquette sort de son support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-deposer-plaquette-20261231.jpg",
   "rip_alt_text": "Main gantée qui retire une plaquette de frein",
   "rip_caption": "La plaquette sort de son support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r3",
  "slot": "S4_REPOSE_PHOTO_1",
  "section": "S4_REPOSE",
  "sujet": "photo",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-repousser-piston-20261231.jpg",
   "rip_alt_text": "Outil qui repousse le piston de l'étrier",
   "rip_caption": "Le piston recule avec l'outil prévu",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-repousser-piston-20261231.jpg",
   "rip_alt_text": "Outil qui repousse le piston de l'étrier",
   "rip_caption": "Le piston recule avec l'outil prévu",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r3",
  "slot": "S4_REPOSE_PHOTO_2",
  "section": "S4_REPOSE",
  "sujet": "photo",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-plaquette-neuve-en-place-20261231.jpg",
   "rip_alt_text": "Plaquette de frein neuve en place dans son support",
   "rip_caption": "Plaquette neuve en place",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-plaquette-neuve-en-place-20261231.jpg",
   "rip_alt_text": "Plaquette de frein neuve en place dans son support",
   "rip_caption": "Plaquette neuve en place",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r3",
  "slot": "S6_PHOTO_1",
  "section": "S6",
  "sujet": "photo",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-serrage-20261231.jpg",
   "rip_alt_text": "Serrage des vis de l'étrier avec une clé",
   "rip_caption": "Serrez avec une clé dynamométrique au couple prescrit pour cette fixation",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-serrage-20261231.jpg",
   "rip_alt_text": "Serrage des vis de l'étrier avec une clé",
   "rip_caption": "Serrez avec une clé dynamométrique au couple prescrit pour cette fixation",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 },
 {
  "table": "r3",
  "slot": "S7_PHOTO_1",
  "section": "S7",
  "sujet": "photo",
  "largeur": 800,
  "id": null,
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-clips-neufs-20261231.jpg",
   "rip_alt_text": "Clips neufs posés sur le support de plaquettes",
   "rip_caption": "Clips neufs sur leur support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-clips-neufs-20261231.jpg",
   "rip_alt_text": "Clips neufs posés sur le support de plaquettes",
   "rip_caption": "Clips neufs sur leur support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "pending",
   "rip_selected": false
  }
 }
]
$lignes$::jsonb;
  v_l     jsonb;
  v_c     jsonb;
  v_lu    jsonb;
  v_id    integer;
  v_section text;
  v_n     integer;
  v_faits integer := 0;
BEGIN
  FOR v_l IN SELECT * FROM jsonb_array_elements(v_lignes) LOOP
    v_c := v_l->'apres';
    v_lu := NULL;
    IF v_l->>'table' = 'r1' THEN
      SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected), t.rip_id, t.rip_section_id
        INTO v_lu, v_id, v_section FROM public.__seo_r1_image_prompts t
       WHERE t.rip_pg_id = 402 AND t.rip_slot_id = v_l->>'slot' FOR UPDATE;
      -- La page place la photo d'après sa partie ; les lignes 9, 10 et 11 doivent garder leur identité.
      IF v_lu IS NOT NULL AND (v_section IS DISTINCT FROM v_l->>'section'
         OR (v_l->>'id' IS NOT NULL AND v_id IS DISTINCT FROM (v_l->>'id')::int)) THEN
        RAISE EXCEPTION 'img_402_r : emplacement % (r1), partie ou identité différente de l''attendu ; rien n''est écrit', v_l->>'slot';
      END IF;
      IF v_lu = v_c THEN
        v_faits := v_faits + 1;
        CONTINUE;
      END IF;
      IF v_lu IS DISTINCT FROM v_l->'avant' THEN
        RAISE EXCEPTION 'img_402_r : emplacement % (r1) absent ou différent de l''attendu ; rien n''est écrit', v_l->>'slot';
      END IF;
      UPDATE public.__seo_r1_image_prompts SET
             rip_image_url = v_c->>'rip_image_url',
             rip_alt_text = v_c->>'rip_alt_text',
             rip_caption = v_c->>'rip_caption',
             rip_aspect_ratio = v_c->>'rip_aspect_ratio',
             rip_priority_rank = (v_c->>'rip_priority_rank')::int,
             rip_credit = NULLIF(v_c->'rip_credit', 'null'::jsonb),
             rip_status = v_c->>'rip_status',
             rip_selected = (v_c->>'rip_selected')::boolean
       WHERE rip_pg_id = 402 AND rip_slot_id = v_l->>'slot';
    ELSE
      SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected), t.rip_id, t.rip_section_id
        INTO v_lu, v_id, v_section FROM public.__seo_r3_image_prompts t
       WHERE t.rip_pg_id = 402 AND t.rip_slot_id = v_l->>'slot' FOR UPDATE;
      -- La page place la photo d'après sa partie ; les lignes 9, 10 et 11 doivent garder leur identité.
      IF v_lu IS NOT NULL AND (v_section IS DISTINCT FROM v_l->>'section'
         OR (v_l->>'id' IS NOT NULL AND v_id IS DISTINCT FROM (v_l->>'id')::int)) THEN
        RAISE EXCEPTION 'img_402_r : emplacement % (r3), partie ou identité différente de l''attendu ; rien n''est écrit', v_l->>'slot';
      END IF;
      IF v_lu = v_c THEN
        v_faits := v_faits + 1;
        CONTINUE;
      END IF;
      IF v_lu IS DISTINCT FROM v_l->'avant' THEN
        RAISE EXCEPTION 'img_402_r : emplacement % (r3) absent ou différent de l''attendu ; rien n''est écrit', v_l->>'slot';
      END IF;
      UPDATE public.__seo_r3_image_prompts SET
             rip_image_url = v_c->>'rip_image_url',
             rip_alt_text = v_c->>'rip_alt_text',
             rip_caption = v_c->>'rip_caption',
             rip_aspect_ratio = v_c->>'rip_aspect_ratio',
             rip_priority_rank = (v_c->>'rip_priority_rank')::int,
             rip_credit = NULLIF(v_c->'rip_credit', 'null'::jsonb),
             rip_status = v_c->>'rip_status',
             rip_selected = (v_c->>'rip_selected')::boolean
       WHERE rip_pg_id = 402 AND rip_slot_id = v_l->>'slot';
    END IF;
  END LOOP;

  -- Relecture : les dix-sept lignes sont dans l'état voulu.
  SELECT count(*) INTO v_n FROM jsonb_array_elements(v_lignes) l
   WHERE l->'apres' = CASE WHEN l->>'table' = 'r1'
     THEN (SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected) FROM public.__seo_r1_image_prompts t WHERE t.rip_pg_id = 402 AND t.rip_slot_id = l->>'slot' AND t.rip_section_id = l->>'section' AND (l->>'id' IS NULL OR t.rip_id = (l->>'id')::int))
     ELSE (SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected) FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 402 AND t.rip_slot_id = l->>'slot' AND t.rip_section_id = l->>'section' AND (l->>'id' IS NULL OR t.rip_id = (l->>'id')::int)) END;
  IF v_n <> 17 THEN
    RAISE EXCEPTION 'img_402_r : % ligne(s) sur 17 relues conformes ; rien n''est écrit', v_n;
  END IF;
  IF v_faits = 17 THEN
    RAISE NOTICE 'img_402_r : déjà fait, rien à écrire';
  END IF;
END
$img_402_r$;
