-- =============================================================================
-- Retour de 20261231_seo_images_credits_plaquette_de_frein.sql : remet les anciens crédits
-- Date      : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée    : public.__seo_r3_image_prompts (14), public.__seo_r1_image_prompts (3), colonne rip_credit seule.
--             Aucun DDL, aucun INSERT, aucun DELETE.
-- =============================================================================
-- GARDE  : adresse de la photo et crédit exacts, par emplacement. Déjà fait : rien à écrire.
--          Tout autre état : erreur, rien n'est écrit.
-- À lancer à la main seulement : les anciens crédits affirment la version 4.0 sans preuve.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $credits_402_r$
DECLARE
  v_l     jsonb;
  v_url   text;
  v_c     jsonb;
  v_faits integer := 0;
BEGIN
  -- __seo_r3_image_prompts
  FOR v_l IN SELECT * FROM jsonb_array_elements($lignes$
[
 {
  "slot": "HERO_IMAGE",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-ouverture-20261231.jpg",
  "avant": [
   {
    "auteur": "The Mechanic OC",
    "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
    "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "The Mechanic OC",
    "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "OG_IMAGE",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-partage-20261231.jpg",
  "avant": [
   {
    "auteur": "The Mechanic OC",
    "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
    "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "The Mechanic OC",
    "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S1_PHOTO_1",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-avant-20261231.jpg",
  "avant": [
   {
    "auteur": "The Mechanic OC",
    "titre": "2014 Mazda CX 5 Front Brakes",
    "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "The Mechanic OC",
    "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S1_PHOTO_2",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-arriere-20261231.jpg",
  "avant": [
   {
    "auteur": "Bradleys Garage",
    "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "Bradleys Garage",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S1_PHOTO_3",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-piece-temoin-electrique-20261231.jpg",
  "avant": [
   {
    "auteur": "JFK KARZ",
    "titre": "BMW E46 3 Series FRONT & REAR BRAKE PAD WEAR SENSORS FITTING",
    "source": "https://www.youtube.com/watch?v=G5yPmIyfuJQ",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "JFK KARZ",
    "source": "https://www.youtube.com/watch?v=G5yPmIyfuJQ",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S2_DIAG_PHOTO_1",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-usure-au-metal-20261231.jpg",
  "avant": [
   {
    "auteur": "Shop Foreman Garage",
    "titre": "2025 Mazda CX-50 Front Brake Noise? Mazda TSB Fixes Premature Brake Pad Wear!",
    "source": "https://www.youtube.com/watch?v=CGya9hP1tBs",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "Shop Foreman Garage",
    "source": "https://www.youtube.com/watch?v=CGya9hP1tBs",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S2_SYMPTOM_IMAGE",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-ancienne-plaquette-20261231.jpg",
  "avant": [
   {
    "auteur": "Bradleys Garage",
    "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "Bradleys Garage",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S3_SCHEMA_IMAGE",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-comparer-20261231.jpg",
  "avant": [
   {
    "auteur": "The Mechanic OC",
    "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
    "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "The Mechanic OC",
    "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S4_DEPOSE_PHOTO_1",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-etrier-suspendu-20261231.jpg",
  "avant": [
   {
    "auteur": "The Mechanic OC",
    "titre": "2014 Mazda CX 5 Front Brakes",
    "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "The Mechanic OC",
    "source": "https://www.youtube.com/watch?v=Ty_xYrsZQ6I",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S4_DEPOSE_PHOTO_2",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-deposer-plaquette-20261231.jpg",
  "avant": [
   {
    "auteur": "Bradleys Garage",
    "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "Bradleys Garage",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S4_REPOSE_PHOTO_1",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-repousser-piston-20261231.jpg",
  "avant": [
   {
    "auteur": "Bradleys Garage",
    "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "Bradleys Garage",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S4_REPOSE_PHOTO_2",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-plaquette-neuve-en-place-20261231.jpg",
  "avant": [
   {
    "auteur": "Bradleys Garage",
    "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "Bradleys Garage",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S6_PHOTO_1",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-serrage-20261231.jpg",
  "avant": [
   {
    "auteur": "Bradleys Garage",
    "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "Bradleys Garage",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S7_PHOTO_1",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-clips-neufs-20261231.jpg",
  "avant": [
   {
    "auteur": "Bradleys Garage",
    "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "Bradleys Garage",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 }
]
$lignes$::jsonb) LOOP
    SELECT t.rip_image_url, t.rip_credit INTO v_url, v_c
      FROM public.__seo_r3_image_prompts t
     WHERE t.rip_pg_id = 402 AND t.rip_slot_id = v_l->>'slot' FOR UPDATE;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'credits_402_r : emplacement % absent ; rien n''est écrit', v_l->>'slot';
    END IF;
    IF v_url IS DISTINCT FROM v_l->>'url' THEN
      RAISE EXCEPTION 'credits_402_r : emplacement %, autre photo que prévu ; rien n''est écrit', v_l->>'slot';
    END IF;
    IF v_c = v_l->'apres' THEN
      v_faits := v_faits + 1;
      CONTINUE;
    END IF;
    IF v_c IS DISTINCT FROM v_l->'avant' THEN
      RAISE EXCEPTION 'credits_402_r : emplacement %, crédit différent de l''attendu ; rien n''est écrit', v_l->>'slot';
    END IF;
    UPDATE public.__seo_r3_image_prompts t SET rip_credit = v_l->'apres'
     WHERE t.rip_pg_id = 402 AND t.rip_slot_id = v_l->>'slot'
       AND t.rip_image_url = v_l->>'url' AND t.rip_credit = v_l->'avant'
    RETURNING t.rip_credit INTO STRICT v_c;
    IF v_c IS DISTINCT FROM v_l->'apres' THEN
      RAISE EXCEPTION 'credits_402_r : emplacement % relu différent ; rien n''est écrit', v_l->>'slot';
    END IF;
  END LOOP;

  -- __seo_r1_image_prompts
  FOR v_l IN SELECT * FROM jsonb_array_elements($lignes$
[
 {
  "slot": "HERO",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-ouverture-20261231.jpg",
  "avant": [
   {
    "auteur": "The Mechanic OC",
    "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
    "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "The Mechanic OC",
    "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "OG",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-partage-20261231.jpg",
  "avant": [
   {
    "auteur": "The Mechanic OC",
    "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
    "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "The Mechanic OC",
    "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "TYPES",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-types-20261231.jpg",
  "avant": [
   {
    "auteur": "The Mechanic OC",
    "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
    "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   },
   {
    "auteur": "Bradleys Garage",
    "titre": "2012-2019 VW Passat B7 Rear Brake Pads / Rotor Replacement DIY (SAVE $$$)",
    "source": "https://www.youtube.com/watch?v=1iyHADaoeKs",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   },
   {
    "auteur": "JFK KARZ",
    "titre": "BMW E46 3 Series FRONT & REAR BRAKE PAD WEAR SENSORS FITTING",
    "source": "https://www.youtube.com/watch?v=G5yPmIyfuJQ",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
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
  ]
 }
]
$lignes$::jsonb) LOOP
    SELECT t.rip_image_url, t.rip_credit INTO v_url, v_c
      FROM public.__seo_r1_image_prompts t
     WHERE t.rip_pg_id = 402 AND t.rip_slot_id = v_l->>'slot' FOR UPDATE;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'credits_402_r : emplacement % absent ; rien n''est écrit', v_l->>'slot';
    END IF;
    IF v_url IS DISTINCT FROM v_l->>'url' THEN
      RAISE EXCEPTION 'credits_402_r : emplacement %, autre photo que prévu ; rien n''est écrit', v_l->>'slot';
    END IF;
    IF v_c = v_l->'apres' THEN
      v_faits := v_faits + 1;
      CONTINUE;
    END IF;
    IF v_c IS DISTINCT FROM v_l->'avant' THEN
      RAISE EXCEPTION 'credits_402_r : emplacement %, crédit différent de l''attendu ; rien n''est écrit', v_l->>'slot';
    END IF;
    UPDATE public.__seo_r1_image_prompts t SET rip_credit = v_l->'apres'
     WHERE t.rip_pg_id = 402 AND t.rip_slot_id = v_l->>'slot'
       AND t.rip_image_url = v_l->>'url' AND t.rip_credit = v_l->'avant'
    RETURNING t.rip_credit INTO STRICT v_c;
    IF v_c IS DISTINCT FROM v_l->'apres' THEN
      RAISE EXCEPTION 'credits_402_r : emplacement % relu différent ; rien n''est écrit', v_l->>'slot';
    END IF;
  END LOOP;

  IF v_faits = 17 THEN
    RAISE NOTICE 'credits_402_r : déjà fait, rien à écrire';
  END IF;
END
$credits_402_r$;
