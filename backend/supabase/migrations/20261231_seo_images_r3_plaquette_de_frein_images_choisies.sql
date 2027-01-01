-- =============================================================================
-- Plaquettes de frein (402) : images choisies de la page conseils
-- Date    : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée  : public.__seo_r3_image_prompts, gamme 402, 16 lignes contrôlées. Dix modifiées, deux ajoutées, quatre inchangées.
--           Aucun DDL, aucun DELETE.
-- =============================================================================
-- GARDE   : fichiers déposés avec la bonne taille, colonnes présentes, état exact de toutes les lignes.
--           Déjà fait : rien à écrire. Tout autre état, même sur une ligne : erreur, rien n'est écrit.
-- ORDRE   : crédits (credits_plaquette_de_frein), colonne rip_ai_mention, code qui affiche la mention,
--           dépôt des 5 fichiers, puis ce SQL, puis vidage des copies de la page. RETOUR : 20261231_seo_images_r3_plaquette_de_frein_images_choisies.down.sql, à la main.

-- Anciennes consignes techniques, citées seulement pour reconnaître les lignes à remplacer :
-- @texte-remplace: Automotive technical photography, white/light grey gradient studio background, professional product shot, sharp focus, 8K resolution. Single Plaquette de frein automotive part, brand new condition, isolated on clean white background, lit from above-left with soft shadows. Context: La plaquette de frein est la garniture de friction pressee contre le disque par . automotive freinage component, showing key features and surface detail clearly. --ar 16:9
-- @texte-remplace: Close-up automotive repair photography, macro lens detail, realistic wear damage, natural workshop lighting, shallow depth of field. Worn and damaged Plaquette de frein showing \"Temoin d'usure qui touche le disque (grincement metallique)\" and \"Epaisseur de garniture inferieure a 3 mm\", realistic condition on workbench. Critical symptom: Grincement metallique au freinage. Neutral workshop background, no human hands visible, part clearly identifiable. --ar 16:9
-- @texte-remplace: cartoon, illustration, low quality, watermark, blurry, text overlay, generic auto parts, dirty workshop floor, human hands, logo, brand name, stock photo watermark

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $img_r3_402$
DECLARE
  v_lignes constant jsonb := $lignes$
[
 {
  "slot": "HERO_IMAGE",
  "avant": {
   "rip_section_id": "HERO",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-ouverture-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein neuves",
   "rip_caption": null,
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Automotive technical photography, white/light grey gradient studio background, professional product shot, sharp focus, 8K resolution. Single Plaquette de frein automotive part, brand new condition, isolated on clean white background, lit from above-left with soft shadows. Context: La plaquette de frein est la garniture de friction pressee contre le disque par . automotive freinage component, showing key features and surface detail clearly. --ar 16:9",
   "rip_neg_prompt": "cartoon, illustration, low quality, watermark, blurry, text overlay, generic auto parts, dirty workshop floor, human hands, logo, brand name, stock photo watermark"
  },
  "retour": {
   "rip_section_id": "HERO",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-ouverture-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein neuves",
   "rip_caption": null,
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Automotive technical photography, white/light grey gradient studio background, professional product shot, sharp focus, 8K resolution. Single Plaquette de frein automotive part, brand new condition, isolated on clean white background, lit from above-left with soft shadows. Context: La plaquette de frein est la garniture de friction pressee contre le disque par . automotive freinage component, showing key features and surface detail clearly. --ar 16:9",
   "rip_neg_prompt": "cartoon, illustration, low quality, watermark, blurry, text overlay, generic auto parts, dirty workshop floor, human hands, logo, brand name, stock photo watermark"
  },
  "apres": {
   "rip_section_id": "HERO",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-deux-faces-20261231.webp",
   "rip_alt_text": "Deux plaquettes de frein neuves, côté garniture et côté support",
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
  }
 },
 {
  "slot": "S2_SYMPTOM_IMAGE",
  "avant": {
   "rip_section_id": "S2",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-ancienne-plaquette-20261231.jpg",
   "rip_alt_text": "Main gantée qui tient une ancienne plaquette de frein près du disque",
   "rip_caption": "Ancienne plaquette sortie de son support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Close-up automotive repair photography, macro lens detail, realistic wear damage, natural workshop lighting, shallow depth of field. Worn and damaged Plaquette de frein showing \"Temoin d'usure qui touche le disque (grincement metallique)\" and \"Epaisseur de garniture inferieure a 3 mm\", realistic condition on workbench. Critical symptom: Grincement metallique au freinage. Neutral workshop background, no human hands visible, part clearly identifiable. --ar 16:9",
   "rip_neg_prompt": "cartoon, illustration, low quality, watermark, blurry, text overlay, generic auto parts, dirty workshop floor, human hands, logo, brand name, stock photo watermark"
  },
  "retour": {
   "rip_section_id": "S2",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-ancienne-plaquette-20261231.jpg",
   "rip_alt_text": "Main gantée qui tient une ancienne plaquette de frein près du disque",
   "rip_caption": "Ancienne plaquette sortie de son support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Close-up automotive repair photography, macro lens detail, realistic wear damage, natural workshop lighting, shallow depth of field. Worn and damaged Plaquette de frein showing \"Temoin d'usure qui touche le disque (grincement metallique)\" and \"Epaisseur de garniture inferieure a 3 mm\", realistic condition on workbench. Critical symptom: Grincement metallique au freinage. Neutral workshop background, no human hands visible, part clearly identifiable. --ar 16:9",
   "rip_neg_prompt": "cartoon, illustration, low quality, watermark, blurry, text overlay, generic auto parts, dirty workshop floor, human hands, logo, brand name, stock photo watermark"
  },
  "apres": {
   "rip_section_id": "S2",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-ancienne-plaquette-20261231.jpg",
   "rip_alt_text": "Main gantée qui tient une ancienne plaquette de frein près du disque",
   "rip_caption": "Ancienne plaquette sortie de son support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "pending",
   "rip_selected": false,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S3_SCHEMA_IMAGE",
  "avant": {
   "rip_section_id": "S3",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-comparer-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein comparées avant le montage",
   "rip_caption": "Comparez les plaquettes avant de les monter",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Technical illustration, clean white background, precise labeled diagram, automotive engineering drawing style, professional, no photorealism. Side-by-side comparison schema of \"Plaquette de frein\" vs \"disque de frein\" . Labeled arrows showing key differences: Essieu, Materiau, Dimensions et reference OE (sp. Cross-section or cutaway view if applicable, clean linework, annotation labels in French. --ar 4:3",
   "rip_neg_prompt": "cartoon, illustration, low quality, watermark, blurry, text overlay, generic auto parts, dirty workshop floor, human hands, logo, brand name, stock photo watermark"
  },
  "retour": {
   "rip_section_id": "S3",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-comparer-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein comparées avant le montage",
   "rip_caption": "Comparez les plaquettes avant de les monter",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Technical illustration, clean white background, precise labeled diagram, automotive engineering drawing style, professional, no photorealism. Side-by-side comparison schema of \"Plaquette de frein\" vs \"disque de frein\" . Labeled arrows showing key differences: Essieu, Materiau, Dimensions et reference OE (sp. Cross-section or cutaway view if applicable, clean linework, annotation labels in French. --ar 4:3",
   "rip_neg_prompt": "cartoon, illustration, low quality, watermark, blurry, text overlay, generic auto parts, dirty workshop floor, human hands, logo, brand name, stock photo watermark"
  },
  "apres": {
   "rip_section_id": "S3",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-contenu-du-jeu-20261231.webp",
   "rip_alt_text": "Quatre plaquettes de frein, quatre clips et deux ressorts",
   "rip_caption": "Selon le jeu : plaquettes, clips et ressorts. Lisez la fiche du produit",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "OG_IMAGE",
  "avant": {
   "rip_section_id": "META",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-partage-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein neuves",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "retour": {
   "rip_section_id": "META",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-partage-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein neuves",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-partage-20261231.jpg",
   "rip_alt_text": "Deux plaquettes de frein neuves",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
     "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-avant-20261231.jpg",
   "rip_alt_text": "Plaquettes de frein avant",
   "rip_caption": "Plaquettes avant",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "titre": "2014 Mazda CX 5 Front Brakes",
     "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "retour": {
   "rip_section_id": "S1",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-avant-20261231.jpg",
   "rip_alt_text": "Plaquettes de frein avant",
   "rip_caption": "Plaquettes avant",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "titre": "2014 Mazda CX 5 Front Brakes",
     "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-role-20261231.webp",
   "rip_alt_text": "Piston, étrier, disque et deux plaquettes de frein",
   "rip_caption": "Le piston et l'étrier serrent les deux plaquettes contre le disque",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S1_PHOTO_2",
  "avant": {
   "rip_section_id": "S1",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-arriere-20261231.jpg",
   "rip_alt_text": "Plaquette de frein arrière en place",
   "rip_caption": "Plaquette arrière",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "retour": {
   "rip_section_id": "S1",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-arriere-20261231.jpg",
   "rip_alt_text": "Plaquette de frein arrière en place",
   "rip_caption": "Plaquette arrière",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-arriere-20261231.jpg",
   "rip_alt_text": "Plaquette de frein arrière en place",
   "rip_caption": "Plaquette arrière",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "pending",
   "rip_selected": false,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S1_PHOTO_3",
  "avant": {
   "rip_section_id": "S1",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-temoin-electrique-20261231.jpg",
   "rip_alt_text": "Plaquette de frein avec témoin d'usure électrique",
   "rip_caption": "Avec témoin d'usure électrique",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 3,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "JFK KARZ",
     "titre": "BMW E46 3 Series FRONT & REAR BRAKE PAD WEAR SENSORS FITTING",
     "source": "https://www.youtube.com/watch?v=G5yPmIyfuJQ",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "retour": {
   "rip_section_id": "S1",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-temoin-electrique-20261231.jpg",
   "rip_alt_text": "Plaquette de frein avec témoin d'usure électrique",
   "rip_caption": "Avec témoin d'usure électrique",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 3,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "JFK KARZ",
     "titre": "BMW E46 3 Series FRONT & REAR BRAKE PAD WEAR SENSORS FITTING",
     "source": "https://www.youtube.com/watch?v=G5yPmIyfuJQ",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-temoin-electrique-20261231.jpg",
   "rip_alt_text": "Plaquette de frein avec témoin d'usure électrique",
   "rip_caption": "Plaquette avec témoin d'usure électrique",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 3,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "JFK KARZ",
     "titre": "BMW E46 3 Series FRONT & REAR BRAKE PAD WEAR SENSORS FITTING",
     "source": "https://www.youtube.com/watch?v=G5yPmIyfuJQ",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
  "slot": "S2_DIAG_PHOTO_1",
  "avant": {
   "rip_section_id": "S2_DIAG",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-usure-au-metal-20261231.jpg",
   "rip_alt_text": "Plaquette de frein sans garniture, usée jusqu'au métal",
   "rip_caption": "Il n'y a plus de garniture : le métal a frotté sur le disque",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Shop Foreman Garage",
     "titre": "2025 Mazda CX-50 Front Brake Noise? Mazda TSB Fixes Premature Brake Pad Wear!",
     "source": "https://www.youtube.com/watch?v=CGya9hP1tBs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "retour": {
   "rip_section_id": "S2_DIAG",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-usure-au-metal-20261231.jpg",
   "rip_alt_text": "Plaquette de frein sans garniture, usée jusqu'au métal",
   "rip_caption": "Il n'y a plus de garniture : le métal a frotté sur le disque",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Shop Foreman Garage",
     "titre": "2025 Mazda CX-50 Front Brake Noise? Mazda TSB Fixes Premature Brake Pad Wear!",
     "source": "https://www.youtube.com/watch?v=CGya9hP1tBs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S2_DIAG",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-usure-au-metal-20261231.jpg",
   "rip_alt_text": "Plaquette de frein sans garniture, usée jusqu'au métal",
   "rip_caption": "Il n'y a plus de garniture : le métal a frotté sur le disque",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Shop Foreman Garage",
     "titre": "2025 Mazda CX-50 Front Brake Noise? Mazda TSB Fixes Premature Brake Pad Wear!",
     "source": "https://www.youtube.com/watch?v=CGya9hP1tBs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-etrier-suspendu-20261231.jpg",
   "rip_alt_text": "Étrier de frein suspendu par un crochet",
   "rip_caption": "L'étrier est suspendu par un crochet",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "titre": "2014 Mazda CX 5 Front Brakes",
     "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "retour": {
   "rip_section_id": "S4_DEPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-etrier-suspendu-20261231.jpg",
   "rip_alt_text": "Étrier de frein suspendu par un crochet",
   "rip_caption": "L'étrier est suspendu par un crochet",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "titre": "2014 Mazda CX 5 Front Brakes",
     "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-etrier-suspendu-20261231.jpg",
   "rip_alt_text": "Étrier de frein suspendu par un crochet",
   "rip_caption": "L'étrier est suspendu par un crochet",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "The Mechanic OC",
     "titre": "2014 Mazda CX 5 Front Brakes",
     "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "pending",
   "rip_selected": false,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S4_DEPOSE_PHOTO_2",
  "avant": {
   "rip_section_id": "S4_DEPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-deposer-plaquette-20261231.jpg",
   "rip_alt_text": "Main gantée qui retire une plaquette de frein",
   "rip_caption": "La plaquette sort de son support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "retour": {
   "rip_section_id": "S4_DEPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-deposer-plaquette-20261231.jpg",
   "rip_alt_text": "Main gantée qui retire une plaquette de frein",
   "rip_caption": "La plaquette sort de son support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-deposer-plaquette-20261231.jpg",
   "rip_alt_text": "Main gantée qui retire une plaquette de frein",
   "rip_caption": "La plaquette sort de son support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "pending",
   "rip_selected": false,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  }
 },
 {
  "slot": "S4_REPOSE_PHOTO_1",
  "avant": {
   "rip_section_id": "S4_REPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-repousser-piston-20261231.jpg",
   "rip_alt_text": "Outil qui repousse le piston de l'étrier",
   "rip_caption": "Le piston recule avec l'outil prévu",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "retour": {
   "rip_section_id": "S4_REPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-repousser-piston-20261231.jpg",
   "rip_alt_text": "Outil qui repousse le piston de l'étrier",
   "rip_caption": "Le piston recule avec l'outil prévu",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-repousser-piston-20261231.jpg",
   "rip_alt_text": "Outil qui repousse le piston de l'étrier",
   "rip_caption": "Exemple de repousse-piston. Selon l'étrier, le mouvement et l'outil diffèrent. Suivez la procédure du constructeur et ne forcez pas.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": 6,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-plaquette-neuve-en-place-20261231.jpg",
   "rip_alt_text": "Plaquette de frein neuve en place dans son support",
   "rip_caption": "Plaquette neuve en place",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "retour": {
   "rip_section_id": "S4_REPOSE",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-plaquette-neuve-en-place-20261231.jpg",
   "rip_alt_text": "Plaquette de frein neuve en place dans son support",
   "rip_caption": "Plaquette neuve en place",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-plaquette-neuve-en-place-20261231.jpg",
   "rip_alt_text": "Plaquette de frein neuve en place dans son support",
   "rip_caption": "Plaquette neuve en place",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
  "slot": "S6_PHOTO_1",
  "avant": {
   "rip_section_id": "S6",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-serrage-20261231.jpg",
   "rip_alt_text": "Serrage des vis de l'étrier avec une clé",
   "rip_caption": "Serrez avec une clé dynamométrique au couple prescrit pour cette fixation",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "retour": {
   "rip_section_id": "S6",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-serrage-20261231.jpg",
   "rip_alt_text": "Serrage des vis de l'étrier avec une clé",
   "rip_caption": "Serrez avec une clé dynamométrique au couple prescrit pour cette fixation",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S6",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-serrage-20261231.jpg",
   "rip_alt_text": "Serrage des vis de l'étrier avec une clé",
   "rip_caption": "La clé plate maintient la colonnette sur ce montage. Pour le serrage final, utilisez une clé dynamométrique au couple prescrit par le constructeur pour cette fixation.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
  "slot": "S7_PHOTO_1",
  "avant": {
   "rip_section_id": "S7",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-clips-neufs-20261231.jpg",
   "rip_alt_text": "Clips neufs posés sur le support de plaquettes",
   "rip_caption": "Clips neufs sur leur support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "retour": {
   "rip_section_id": "S7",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-clips-neufs-20261231.jpg",
   "rip_alt_text": "Clips neufs posés sur le support de plaquettes",
   "rip_caption": "Clips neufs sur leur support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S7",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-clips-neufs-20261231.jpg",
   "rip_alt_text": "Clips neufs posés sur le support de plaquettes",
   "rip_caption": "Clips neufs sur leur support",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Bradleys Garage",
     "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
     "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
     "licence": "CC BY — version non précisée sur la vidéo",
     "lien_licence": "https://www.youtube.com/t/creative_commons",
     "retouchee": true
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
  "slot": "S2_DIAG_PHOTO_2",
  "avant": null,
  "retour": {
   "rip_section_id": "S2_DIAG",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-disque-creuse-20261231.webp",
   "rip_alt_text": "Disque de frein creusé de sillons",
   "rip_caption": "Disque creusé de sillons : faites contrôler les freins sans attendre",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Pete",
     "titre": "Project 365 #237: 250825 Ease Down Ripley",
     "source": "https://www.flickr.com/photos/comedynose/54744963619/",
     "licence": "CC BY 4.0",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/deed.fr",
     "retouchee": true
    }
   ],
   "rip_ai_mention": null,
   "rip_status": "pending",
   "rip_selected": false,
   "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S2_DIAG",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-disque-creuse-20261231.webp",
   "rip_alt_text": "Disque de frein creusé de sillons",
   "rip_caption": "Disque creusé de sillons : faites contrôler les freins sans attendre",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [
    {
     "auteur": "Pete",
     "titre": "Project 365 #237: 250825 Ease Down Ripley",
     "source": "https://www.flickr.com/photos/comedynose/54744963619/",
     "licence": "CC BY 4.0",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/deed.fr",
     "retouchee": true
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
  "slot": "S7_PHOTO_2",
  "avant": null,
  "retour": {
   "rip_section_id": "S7",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-pieces-a-controler-20261231.webp",
   "rip_alt_text": "Disque, étrier et flexible de frein",
   "rip_caption": "Disque, étrier et flexible : à contrôler aussi",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_status": "pending",
   "rip_selected": false,
   "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
   "rip_neg_prompt": null
  },
  "apres": {
   "rip_section_id": "S7",
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-pieces-a-controler-20261231.webp",
   "rip_alt_text": "Disque, étrier et flexible de frein",
   "rip_caption": "Disque, étrier et flexible : à contrôler aussi",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_step": null,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_status": "approved",
   "rip_selected": true,
   "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
   "rip_neg_prompt": null
  }
 }
]
$lignes$::jsonb;
  v_fichiers constant jsonb := $fichiers$
{
 "articles/gammes-produits/r3/plaquette-de-frein-deux-faces-20261231.webp": 71206,
 "articles/gammes-produits/r3/plaquette-de-frein-role-20261231.webp": 76778,
 "articles/gammes-produits/r3/plaquette-de-frein-disque-creuse-20261231.webp": 73008,
 "articles/gammes-produits/r3/plaquette-de-frein-contenu-du-jeu-20261231.webp": 61186,
 "articles/gammes-produits/r3/plaquette-de-frein-pieces-a-controler-20261231.webp": 55858
}
$fichiers$::jsonb;
  v_l      jsonb;
  v_c      jsonb;
  v_n      integer;
  v_avant  integer := 0;
  v_faits  integer := 0;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns
                  WHERE table_schema = 'public' AND table_name = '__seo_r3_image_prompts' AND column_name = 'rip_ai_mention') THEN
    RAISE EXCEPTION 'img_r3_402 : colonne rip_ai_mention absente ; rien n''est écrit';
  END IF;
  SELECT count(*) INTO v_n FROM storage.objects o
    JOIN jsonb_each_text(v_fichiers) f ON f.key = o.name AND f.value = o.metadata->>'size'
   WHERE o.bucket_id = 'uploads';
  IF v_n <> 5 THEN
    RAISE EXCEPTION 'img_r3_402 : % fichier(s) conforme(s) sur 5 ; rien n''est écrit', v_n;
  END IF;

  -- Aucune autre écriture sur la table jusqu'à la fin : ni ligne changée, ni emplacement pris entre-temps. La lecture reste possible.
  LOCK TABLE public.__seo_r3_image_prompts IN SHARE ROW EXCLUSIVE MODE;
  SELECT count(*) INTO v_n FROM public.__seo_r3_image_prompts t
   WHERE t.rip_pg_id = 402
     AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(v_lignes) l WHERE l->>'slot' = t.rip_slot_id);
  IF v_n <> 0 THEN
    RAISE EXCEPTION 'img_r3_402 : % ligne(s) hors du lot pour cette gamme ; rien n''est écrit', v_n;
  END IF;

  FOR v_l IN SELECT * FROM jsonb_array_elements(v_lignes) LOOP
    v_c := NULL;
    SELECT jsonb_build_object('rip_section_id', t.rip_section_id, 'rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_step', t.rip_step, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt)
      INTO v_c FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 402 AND t.rip_slot_id = v_l->>'slot';
    IF v_c = v_l->'apres' THEN v_faits := v_faits + 1; END IF;
    IF (v_c IS NULL AND jsonb_typeof(v_l->'avant') = 'null') OR v_c = v_l->'avant' OR v_c = v_l->'retour' THEN v_avant := v_avant + 1; END IF;
  END LOOP;
  IF v_faits = 16 THEN
    RAISE NOTICE 'img_r3_402 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> 16 THEN
    RAISE EXCEPTION 'img_r3_402 : % ligne(s) sur 16 dans l''état attendu ; rien n''est écrit', v_avant;
  END IF;

  FOR v_l IN SELECT * FROM jsonb_array_elements(v_lignes) LOOP
    CONTINUE WHEN v_l->'avant' = v_l->'apres';
    v_c := NULL;
    SELECT jsonb_build_object('rip_section_id', t.rip_section_id, 'rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_step', t.rip_step, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt)
      INTO v_c FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 402 AND t.rip_slot_id = v_l->>'slot' FOR UPDATE;
    IF v_c IS NULL THEN
      -- Emplacement absent : insertion stricte, un conflit arrête tout.
      IF jsonb_typeof(v_l->'avant') <> 'null' THEN
        RAISE EXCEPTION 'img_r3_402 : emplacement % absent ; rien n''est écrit', v_l->>'slot';
      END IF;
      INSERT INTO public.__seo_r3_image_prompts
        (rip_pg_id, rip_pg_alias, rip_gamme_name, rip_slot_id, rip_topic, rip_min_width, rip_section_id, rip_image_url, rip_alt_text, rip_caption, rip_aspect_ratio, rip_priority_rank, rip_step, rip_credit, rip_ai_mention, rip_status, rip_selected, rip_prompt_text, rip_neg_prompt)
      SELECT 402, 'plaquette-de-frein', 'Plaquette de frein', v_l->>'slot', 'photo', 800, r.rip_section_id, r.rip_image_url, r.rip_alt_text, r.rip_caption, r.rip_aspect_ratio, r.rip_priority_rank, r.rip_step, nullif(r.rip_credit, 'null'::jsonb), r.rip_ai_mention, r.rip_status, r.rip_selected, r.rip_prompt_text, r.rip_neg_prompt
        FROM jsonb_populate_record(NULL::public.__seo_r3_image_prompts, v_l->'apres') r;
    ELSE
      -- Ligne présente : exactement l'état attendu, sinon rien.
      IF NOT (v_c = v_l->'avant' OR v_c = v_l->'retour') THEN
        RAISE EXCEPTION 'img_r3_402 : emplacement %, état inattendu ; rien n''est écrit', v_l->>'slot';
      END IF;
      UPDATE public.__seo_r3_image_prompts t
         SET rip_section_id = r.rip_section_id, rip_image_url = r.rip_image_url, rip_alt_text = r.rip_alt_text, rip_caption = r.rip_caption, rip_aspect_ratio = r.rip_aspect_ratio, rip_priority_rank = r.rip_priority_rank, rip_step = r.rip_step, rip_credit = nullif(r.rip_credit, 'null'::jsonb), rip_ai_mention = r.rip_ai_mention, rip_status = r.rip_status, rip_selected = r.rip_selected, rip_prompt_text = r.rip_prompt_text, rip_neg_prompt = r.rip_neg_prompt
        FROM jsonb_populate_record(NULL::public.__seo_r3_image_prompts, v_l->'apres') r
       WHERE t.rip_pg_id = 402 AND t.rip_slot_id = v_l->>'slot';
      GET DIAGNOSTICS v_n = ROW_COUNT;
      IF v_n <> 1 THEN
        RAISE EXCEPTION 'img_r3_402 : emplacement %, % ligne(s) touchée(s) ; rien n''est écrit', v_l->>'slot', v_n;
      END IF;
    END IF;
    SELECT jsonb_build_object('rip_section_id', t.rip_section_id, 'rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_step', t.rip_step, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt)
      INTO STRICT v_c FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 402 AND t.rip_slot_id = v_l->>'slot';
    IF v_c IS DISTINCT FROM v_l->'apres' THEN
      RAISE EXCEPTION 'img_r3_402 : emplacement % relu différent ; rien n''est écrit', v_l->>'slot';
    END IF;
  END LOOP;
END
$img_r3_402$;
