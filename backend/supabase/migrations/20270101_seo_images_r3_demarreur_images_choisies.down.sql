-- =============================================================================
-- Retour de 20270101_seo_images_r3_demarreur_images_choisies.sql : photos, légendes et crédits précédents
-- Date    : 2027-01-01. PRÉPARÉE, NON LANCÉE.
-- Portée  : public.__seo_r3_image_prompts, gamme 2, 10 lignes contrôlées. Deux lignes ajoutées (pignon neuf, partage) : masquées, gardées en base.
--           Aucun DDL, aucun DELETE.
-- Gammes écrites : 2
-- =============================================================================
-- GARDE   : état exact de toutes les lignes.
--           Déjà fait : rien à écrire. Tout autre état, même sur une ligne : erreur, rien n'est écrit.
-- À lancer à la main seulement, avant de retirer le code ou la colonne de la mention.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $img_r3_2_r$
DECLARE
  v_lignes constant jsonb := $lignes$
[
 {
  "slot": "HERO_IMAGE",
  "avant": {
   "rip_section_id": "HERO",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-entier-20270101.webp",
   "rip_alt_text": "Démarreur neuf complet, avec son solénoïde, ses bornes et son pignon",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "HERO",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-ouverture-20261231.jpg",
   "rip_alt_text": "Démarreur neuf complet, avec son solénoïde et ses bornes électriques",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "Remplacement démarreur Dacia Sandero 2008",
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S1_PHOTO_1",
  "avant": {
   "rip_section_id": "S1",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-en-place-20261231.jpg",
   "rip_alt_text": "Démarreur ancien fixé sur la boîte de vitesses, bornes découvertes",
   "rip_caption": "Le démarreur est vissé sur la boîte de vitesses. L'accès change selon la voiture.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "How To Replace A Toyota Corolla Starter",
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S1",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-en-place-20261231.jpg",
   "rip_alt_text": "Démarreur ancien fixé sur la boîte de vitesses, bornes découvertes",
   "rip_caption": "Le démarreur est vissé sur la boîte de vitesses. L'accès change selon la voiture.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "How To Replace A Toyota Corolla Starter",
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S2_PHOTO_1",
  "avant": {
   "rip_section_id": "S2",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-pignon-20261231.jpg",
   "rip_alt_text": "Pignon denté du démarreur, visible dans son logement",
   "rip_caption": "Au démarrage, le pignon entraîne le moteur.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "Remplacement démarreur Dacia Sandero 2008",
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "pending",
   "rip_selected": false,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S2",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-pignon-20261231.jpg",
   "rip_alt_text": "Pignon denté du démarreur, visible dans son logement",
   "rip_caption": "Au démarrage, le pignon entraîne le moteur.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "Remplacement démarreur Dacia Sandero 2008",
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S3_PHOTO_1",
  "avant": {
   "rip_section_id": "S3",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-fixations-20261231.jpg",
   "rip_alt_text": "Face de fixation d'un démarreur, trous de vis et guide de centrage",
   "rip_caption": "Trous de fixation et forme de la tête doivent être ceux du démarreur d'origine.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "Remplacement démarreur Dacia Sandero 2008",
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S3",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-fixations-20261231.jpg",
   "rip_alt_text": "Face de fixation d'un démarreur, trous de vis et guide de centrage",
   "rip_caption": "Trous de fixation et forme de la tête doivent être ceux du démarreur d'origine.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "Remplacement démarreur Dacia Sandero 2008",
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S4_DEPOSE_PHOTO_1",
  "avant": {
   "rip_section_id": "S4_DEPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-couronne-20261231.jpg",
   "rip_alt_text": "Dents de la couronne visibles par l'ouverture de la boîte de vitesses",
   "rip_caption": "Étape 10 : démarreur retiré, les dents de la couronne se contrôlent par l'ouverture.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "How To Replace A Toyota Corolla Starter",
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S4_DEPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-couronne-20261231.jpg",
   "rip_alt_text": "Dents de la couronne visibles par l'ouverture de la boîte de vitesses",
   "rip_caption": "Étape 10 : démarreur retiré, les dents de la couronne se contrôlent par l'ouverture.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "How To Replace A Toyota Corolla Starter",
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S4_REPOSE_PHOTO_1",
  "avant": {
   "rip_section_id": "S4_REPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-comparer-20261231.jpg",
   "rip_alt_text": "Démarreur neuf et démarreur usé posés côte à côte",
   "rip_caption": "Étape 1 : à gauche le neuf, à droite l'ancien. Forme et fixations doivent correspondre.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "How To Replace A Toyota Corolla Starter",
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S4_REPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-comparer-20261231.jpg",
   "rip_alt_text": "Démarreur neuf et démarreur usé posés côte à côte",
   "rip_caption": "Étape 1 : à gauche le neuf, à droite l'ancien. Forme et fixations doivent correspondre.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "How To Replace A Toyota Corolla Starter",
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S4_REPOSE_PHOTO_2",
  "avant": {
   "rip_section_id": "S4_REPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-serrer-20261231.jpg",
   "rip_alt_text": "Vis de fixation du démarreur contre la boîte de vitesses",
   "rip_caption": "Étape 4 : les vis de fixation se serrent au couple du constructeur.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "How To Replace A Toyota Corolla Starter",
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "pending",
   "rip_selected": false,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S4_REPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-serrer-20261231.jpg",
   "rip_alt_text": "Vis de fixation du démarreur contre la boîte de vitesses",
   "rip_caption": "Étape 4 : les vis de fixation se serrent au couple du constructeur.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "How To Replace A Toyota Corolla Starter",
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S4_REPOSE_PHOTO_3",
  "avant": {
   "rip_section_id": "S4_REPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-fils-20261231.jpg",
   "rip_alt_text": "Démarreur neuf en place, fil de commande rebranché",
   "rip_caption": "Étape 5 : chaque fil retrouve sa place, loin des pièces mobiles ou chaudes.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 3,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "How To Replace A Toyota Corolla Starter",
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S4_REPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-fils-20261231.jpg",
   "rip_alt_text": "Démarreur neuf en place, fil de commande rebranché",
   "rip_caption": "Étape 5 : chaque fil retrouve sa place, loin des pièces mobiles ou chaudes.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 3,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "How To Replace A Toyota Corolla Starter",
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S3_PHOTO_2",
  "avant": {
   "rip_section_id": "S3",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-pignon-neuf-20270101.webp",
   "rip_alt_text": "Pignon denté d'un démarreur neuf",
   "rip_caption": "Au démarrage, ce pignon entraîne le moteur. Vérifiez que la référence du démarreur convient à votre véhicule.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S3",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-pignon-neuf-20270101.webp",
   "rip_alt_text": "Pignon denté d'un démarreur neuf",
   "rip_caption": "Au démarrage, ce pignon entraîne le moteur. Vérifiez que la référence du démarreur convient à votre véhicule.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_status": "pending",
   "rip_selected": false,
   "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "OG_IMAGE",
  "avant": {
   "rip_section_id": "META",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-ouverture-20261231.jpg",
   "rip_alt_text": "Démarreur neuf complet, avec son solénoïde et ses bornes électriques",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "Remplacement démarreur Dacia Sandero 2008",
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "META",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-ouverture-20261231.jpg",
   "rip_alt_text": "Démarreur neuf complet, avec son solénoïde et ses bornes électriques",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "titre": "Remplacement démarreur Dacia Sandero 2008",
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
     "licence": "CC BY — version non précisée sur la vidéo",
     "retouchee": true,
     "lien_licence": "https://www.youtube.com/t/creative_commons"
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "pending",
   "rip_selected": false,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 }
]
$lignes$::jsonb;
  v_l      jsonb;
  v_c      jsonb;
  v_n      integer;
  v_avant  integer := 0;
  v_faits  integer := 0;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns
                  WHERE table_schema = 'public' AND table_name = '__seo_r3_image_prompts' AND column_name = 'rip_ai_mention') THEN
    RAISE EXCEPTION 'img_r3_2_r : colonne rip_ai_mention absente ; rien n''est écrit';
  END IF;

  -- Aucune autre écriture sur la table jusqu'à la fin : ni ligne changée, ni emplacement pris entre-temps. La lecture reste possible.
  LOCK TABLE public.__seo_r3_image_prompts IN SHARE ROW EXCLUSIVE MODE;
  SELECT count(*) INTO v_n FROM public.__seo_r3_image_prompts t
   WHERE t.rip_pg_id = 2
     AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(v_lignes) l WHERE l->>'slot' = t.rip_slot_id);
  IF v_n <> 0 THEN
    RAISE EXCEPTION 'img_r3_2_r : % ligne(s) hors du lot pour cette gamme ; rien n''est écrit', v_n;
  END IF;

  FOR v_l IN SELECT * FROM jsonb_array_elements(v_lignes) LOOP
    v_c := NULL;
    SELECT jsonb_build_object('rip_section_id', t.rip_section_id, 'rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_step', t.rip_step, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt)
      INTO v_c FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 2 AND t.rip_slot_id = v_l->>'slot';
    IF v_c = v_l->'apres' THEN v_faits := v_faits + 1; END IF;
    IF v_c = v_l->'avant' THEN v_avant := v_avant + 1; END IF;
  END LOOP;
  IF v_faits = 10 THEN
    RAISE NOTICE 'img_r3_2_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> 10 THEN
    RAISE EXCEPTION 'img_r3_2_r : % ligne(s) sur 10 dans l''état attendu ; rien n''est écrit', v_avant;
  END IF;

  FOR v_l IN SELECT * FROM jsonb_array_elements(v_lignes) LOOP
    CONTINUE WHEN v_l->'avant' = v_l->'apres';
    v_c := NULL;
    SELECT jsonb_build_object('rip_section_id', t.rip_section_id, 'rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_step', t.rip_step, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt)
      INTO v_c FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 2 AND t.rip_slot_id = v_l->>'slot' FOR UPDATE;
    -- Ligne présente : exactement l'état attendu, sinon rien.
    IF v_c IS DISTINCT FROM v_l->'avant' THEN
      RAISE EXCEPTION 'img_r3_2_r : emplacement %, état inattendu ; rien n''est écrit', v_l->>'slot';
    END IF;
    UPDATE public.__seo_r3_image_prompts t
       SET rip_section_id = r.rip_section_id, rip_image_url = r.rip_image_url, rip_alt_text = r.rip_alt_text, rip_caption = r.rip_caption, rip_aspect_ratio = r.rip_aspect_ratio, rip_priority_rank = r.rip_priority_rank, rip_step = r.rip_step, rip_credit = nullif(r.rip_credit, 'null'::jsonb), rip_ai_mention = r.rip_ai_mention, rip_status = r.rip_status, rip_selected = r.rip_selected, rip_prompt_text = r.rip_prompt_text, rip_neg_prompt = r.rip_neg_prompt
      FROM jsonb_populate_record(NULL::public.__seo_r3_image_prompts, v_l->'apres') r
     WHERE t.rip_pg_id = 2 AND t.rip_slot_id = v_l->>'slot';
    GET DIAGNOSTICS v_n = ROW_COUNT;
    IF v_n <> 1 THEN
      RAISE EXCEPTION 'img_r3_2_r : emplacement %, % ligne(s) touchée(s) ; rien n''est écrit', v_l->>'slot', v_n;
    END IF;
    SELECT jsonb_build_object('rip_section_id', t.rip_section_id, 'rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_step', t.rip_step, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt)
      INTO STRICT v_c FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 2 AND t.rip_slot_id = v_l->>'slot';
    IF v_c IS DISTINCT FROM v_l->'apres' THEN
      RAISE EXCEPTION 'img_r3_2_r : emplacement % relu différent ; rien n''est écrit', v_l->>'slot';
    END IF;
  END LOOP;
END
$img_r3_2_r$;
