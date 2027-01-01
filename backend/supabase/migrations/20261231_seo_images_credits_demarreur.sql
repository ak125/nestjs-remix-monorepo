-- =============================================================================
-- Crédits des photos en base, démarreur (2)
-- Date      : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée    : public.__seo_r3_image_prompts (8), colonne rip_credit seule.
--             Aucun DDL, aucun INSERT, aucun DELETE.
-- =============================================================================
-- GARDE  : adresse de la photo et crédit exacts, par emplacement. Déjà fait : rien à écrire.
--          Tout autre état : erreur, rien n'est écrit.
-- ORDRE  : après la mise en ligne du code qui affiche le titre. RETOUR : 20261231_seo_images_credits_demarreur.down.sql, à la main.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $credits_2$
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
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-ouverture-20261231.jpg",
  "avant": [
   {
    "auteur": "F.Fredsympa",
    "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "F.Fredsympa",
    "titre": "Remplacement démarreur Dacia Sandero 2008",
    "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S1_PHOTO_1",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-en-place-20261231.jpg",
  "avant": [
   {
    "auteur": "JimsGarageToys",
    "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "JimsGarageToys",
    "titre": "How To Replace A Toyota Corolla Starter",
    "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S2_PHOTO_1",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-pignon-20261231.jpg",
  "avant": [
   {
    "auteur": "F.Fredsympa",
    "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "F.Fredsympa",
    "titre": "Remplacement démarreur Dacia Sandero 2008",
    "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S3_PHOTO_1",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-fixations-20261231.jpg",
  "avant": [
   {
    "auteur": "F.Fredsympa",
    "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "F.Fredsympa",
    "titre": "Remplacement démarreur Dacia Sandero 2008",
    "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S4_DEPOSE_PHOTO_1",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-couronne-20261231.jpg",
  "avant": [
   {
    "auteur": "JimsGarageToys",
    "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "JimsGarageToys",
    "titre": "How To Replace A Toyota Corolla Starter",
    "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S4_REPOSE_PHOTO_1",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-comparer-20261231.jpg",
  "avant": [
   {
    "auteur": "JimsGarageToys",
    "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "JimsGarageToys",
    "titre": "How To Replace A Toyota Corolla Starter",
    "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S4_REPOSE_PHOTO_2",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-serrer-20261231.jpg",
  "avant": [
   {
    "auteur": "JimsGarageToys",
    "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "JimsGarageToys",
    "titre": "How To Replace A Toyota Corolla Starter",
    "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ]
 },
 {
  "slot": "S4_REPOSE_PHOTO_3",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-fils-20261231.jpg",
  "avant": [
   {
    "auteur": "JimsGarageToys",
    "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
    "licence": "CC BY",
    "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "JimsGarageToys",
    "titre": "How To Replace A Toyota Corolla Starter",
    "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ]
 }
]
$lignes$::jsonb) LOOP
    SELECT t.rip_image_url, t.rip_credit INTO v_url, v_c
      FROM public.__seo_r3_image_prompts t
     WHERE t.rip_pg_id = 2 AND t.rip_slot_id = v_l->>'slot' FOR UPDATE;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'credits_2 : emplacement % absent ; rien n''est écrit', v_l->>'slot';
    END IF;
    IF v_url IS DISTINCT FROM v_l->>'url' THEN
      RAISE EXCEPTION 'credits_2 : emplacement %, autre photo que prévu ; rien n''est écrit', v_l->>'slot';
    END IF;
    IF v_c = v_l->'apres' THEN
      v_faits := v_faits + 1;
      CONTINUE;
    END IF;
    IF v_c IS DISTINCT FROM v_l->'avant' THEN
      RAISE EXCEPTION 'credits_2 : emplacement %, crédit différent de l''attendu ; rien n''est écrit', v_l->>'slot';
    END IF;
    UPDATE public.__seo_r3_image_prompts t SET rip_credit = v_l->'apres'
     WHERE t.rip_pg_id = 2 AND t.rip_slot_id = v_l->>'slot'
       AND t.rip_image_url = v_l->>'url' AND t.rip_credit = v_l->'avant'
    RETURNING t.rip_credit INTO STRICT v_c;
    IF v_c IS DISTINCT FROM v_l->'apres' THEN
      RAISE EXCEPTION 'credits_2 : emplacement % relu différent ; rien n''est écrit', v_l->>'slot';
    END IF;
  END LOOP;

  -- Aucune photo de vidéo de cette gamme ne doit garder l'ancien crédit.
  IF EXISTS (SELECT 1 FROM public.__seo_r3_image_prompts t, jsonb_array_elements(t.rip_credit) c
              WHERE t.rip_pg_id = 2 AND c->>'source' LIKE 'https://www.youtube.com/%'
                AND (coalesce(c->>'titre', '') = '' OR c->>'licence' = 'CC BY')) THEN
    RAISE EXCEPTION 'credits_2 : une autre photo de __seo_r3_image_prompts garde un ancien crédit ; rien n''est écrit';
  END IF;
  -- Aucune photo de vidéo de cette gamme ne doit garder l'ancien crédit.
  IF EXISTS (SELECT 1 FROM public.__seo_r1_image_prompts t, jsonb_array_elements(t.rip_credit) c
              WHERE t.rip_pg_id = 2 AND c->>'source' LIKE 'https://www.youtube.com/%'
                AND (coalesce(c->>'titre', '') = '' OR c->>'licence' = 'CC BY')) THEN
    RAISE EXCEPTION 'credits_2 : une autre photo de __seo_r1_image_prompts garde un ancien crédit ; rien n''est écrit';
  END IF;
  IF v_faits = 8 THEN
    RAISE NOTICE 'credits_2 : déjà fait, rien à écrire';
  END IF;
END
$credits_2$;
