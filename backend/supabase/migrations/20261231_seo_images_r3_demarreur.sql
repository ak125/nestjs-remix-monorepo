-- =============================================================================
-- Démarreur : photos créditées de la page conseils
-- Date      : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée    : public.__seo_r3_image_prompts, gamme 2, 8 lignes ajoutées.
--             Aucun DDL, aucun DELETE.
-- =============================================================================
-- GARDE  : fichiers déposés avec la bonne taille ; état exact de chaque ligne.
--          Déjà fait : rien à écrire. Tout autre état : erreur, rien n'est écrit.
-- ORDRE  : après le dépôt des 8 fichiers (fichiers-a-deposer.md). RETOUR : 20261231_seo_images_r3_demarreur.down.sql, à la main.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $img_r3_2$
DECLARE
  v_lignes constant jsonb := $lignes$
[
 {
  "slot": "HERO_IMAGE",
  "section": "HERO",
  "sujet": "hero_piece",
  "largeur": 800,
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-ouverture-20261231.jpg",
   "rip_alt_text": "Démarreur neuf complet, avec son solénoïde et ses bornes électriques",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "retire": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-ouverture-20261231.jpg",
   "rip_alt_text": "Démarreur neuf complet, avec son solénoïde et ses bornes électriques",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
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
  "slot": "S1_PHOTO_1",
  "section": "S1",
  "sujet": "photo",
  "largeur": 800,
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-en-place-20261231.jpg",
   "rip_alt_text": "Démarreur ancien fixé sur la boîte de vitesses, bornes découvertes",
   "rip_caption": "Le démarreur est vissé sur la boîte de vitesses. L'accès change selon la voiture.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "retire": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-en-place-20261231.jpg",
   "rip_alt_text": "Démarreur ancien fixé sur la boîte de vitesses, bornes découvertes",
   "rip_caption": "Le démarreur est vissé sur la boîte de vitesses. L'accès change selon la voiture.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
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
  "slot": "S2_PHOTO_1",
  "section": "S2",
  "sujet": "photo",
  "largeur": 800,
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-pignon-20261231.jpg",
   "rip_alt_text": "Pignon denté du démarreur, visible dans son logement",
   "rip_caption": "Au démarrage, le pignon entraîne le moteur.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "retire": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-pignon-20261231.jpg",
   "rip_alt_text": "Pignon denté du démarreur, visible dans son logement",
   "rip_caption": "Au démarrage, le pignon entraîne le moteur.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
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
  "slot": "S3_PHOTO_1",
  "section": "S3",
  "sujet": "photo",
  "largeur": 800,
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-fixations-20261231.jpg",
   "rip_alt_text": "Face de fixation d'un démarreur, trous de vis et guide de centrage",
   "rip_caption": "Trous de fixation et forme de la tête doivent être ceux du démarreur d'origine.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "retire": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-fixations-20261231.jpg",
   "rip_alt_text": "Face de fixation d'un démarreur, trous de vis et guide de centrage",
   "rip_caption": "Trous de fixation et forme de la tête doivent être ceux du démarreur d'origine.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "F.Fredsympa",
     "source": "https://www.youtube.com/watch?v=WAXrP-9ICHY",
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
  "slot": "S4_DEPOSE_PHOTO_1",
  "section": "S4_DEPOSE",
  "sujet": "photo",
  "largeur": 800,
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-couronne-20261231.jpg",
   "rip_alt_text": "Dents de la couronne visibles par l'ouverture de la boîte de vitesses",
   "rip_caption": "Étape 10 : démarreur retiré, les dents de la couronne se contrôlent par l'ouverture.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "retire": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-couronne-20261231.jpg",
   "rip_alt_text": "Dents de la couronne visibles par l'ouverture de la boîte de vitesses",
   "rip_caption": "Étape 10 : démarreur retiré, les dents de la couronne se contrôlent par l'ouverture.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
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
  "slot": "S4_REPOSE_PHOTO_1",
  "section": "S4_REPOSE",
  "sujet": "photo",
  "largeur": 800,
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-comparer-20261231.jpg",
   "rip_alt_text": "Démarreur neuf et démarreur usé posés côte à côte",
   "rip_caption": "Étape 1 : à gauche le neuf, à droite l'ancien. Forme et fixations doivent correspondre.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "retire": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-comparer-20261231.jpg",
   "rip_alt_text": "Démarreur neuf et démarreur usé posés côte à côte",
   "rip_caption": "Étape 1 : à gauche le neuf, à droite l'ancien. Forme et fixations doivent correspondre.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [
    {
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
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
  "slot": "S4_REPOSE_PHOTO_2",
  "section": "S4_REPOSE",
  "sujet": "photo",
  "largeur": 800,
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-serrer-20261231.jpg",
   "rip_alt_text": "Vis de fixation du démarreur contre la boîte de vitesses",
   "rip_caption": "Étape 4 : les vis de fixation se serrent au couple du constructeur.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": [
    {
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "retire": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-serrer-20261231.jpg",
   "rip_alt_text": "Vis de fixation du démarreur contre la boîte de vitesses",
   "rip_caption": "Étape 4 : les vis de fixation se serrent au couple du constructeur.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": [
    {
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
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
  "slot": "S4_REPOSE_PHOTO_3",
  "section": "S4_REPOSE",
  "sujet": "photo",
  "largeur": 800,
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-fils-20261231.jpg",
   "rip_alt_text": "Démarreur neuf en place, fil de commande rebranché",
   "rip_caption": "Étape 5 : chaque fil retrouve sa place, loin des pièces mobiles ou chaudes.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 3,
   "rip_credit": [
    {
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
     "licence": "CC BY",
     "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
     "retouchee": true
    }
   ],
   "rip_status": "approved",
   "rip_selected": true
  },
  "retire": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/demarreur-fils-20261231.jpg",
   "rip_alt_text": "Démarreur neuf en place, fil de commande rebranché",
   "rip_caption": "Étape 5 : chaque fil retrouve sa place, loin des pièces mobiles ou chaudes.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 3,
   "rip_credit": [
    {
     "auteur": "JimsGarageToys",
     "source": "https://www.youtube.com/watch?v=faMvJJHbi4E",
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
  v_fichiers constant jsonb := $fichiers$
{
 "articles/gammes-produits/r3/demarreur-ouverture-20261231.jpg": 111135,
 "articles/gammes-produits/r3/demarreur-en-place-20261231.jpg": 129261,
 "articles/gammes-produits/r3/demarreur-pignon-20261231.jpg": 94589,
 "articles/gammes-produits/r3/demarreur-fixations-20261231.jpg": 112543,
 "articles/gammes-produits/r3/demarreur-couronne-20261231.jpg": 87849,
 "articles/gammes-produits/r3/demarreur-comparer-20261231.jpg": 117221,
 "articles/gammes-produits/r3/demarreur-serrer-20261231.jpg": 101562,
 "articles/gammes-produits/r3/demarreur-fils-20261231.jpg": 116373
}
$fichiers$::jsonb;
  v_l       jsonb;
  v_c       jsonb;
  v_lu      jsonb;
  v_section text;
  v_n       integer;
  v_faits   integer := 0;
BEGIN
  SELECT count(*) INTO v_n FROM storage.objects o
    JOIN jsonb_each_text(v_fichiers) f ON f.key = o.name AND f.value = o.metadata->>'size'
   WHERE o.bucket_id = 'uploads';
  IF v_n <> 8 THEN
    RAISE EXCEPTION 'img_r3_2 : % fichier(s) conforme(s) sur 8 ; rien n''est écrit', v_n;
  END IF;

  -- Une photo déjà affichée hors de ce lot changerait l'ordre et la photo du haut.
  SELECT count(*) INTO v_n FROM public.__seo_r3_image_prompts t
   WHERE t.rip_pg_id = 2
     AND NOT EXISTS (SELECT 1 FROM jsonb_array_elements(v_lignes) l WHERE l->>'slot' = t.rip_slot_id);
  IF v_n <> 0 THEN
    RAISE EXCEPTION 'img_r3_2 : % ligne(s) hors du lot pour cette gamme ; rien n''est écrit', v_n;
  END IF;

  FOR v_l IN SELECT * FROM jsonb_array_elements(v_lignes) LOOP
    v_c := v_l->'apres';
    SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected), t.rip_section_id
      INTO v_lu, v_section FROM public.__seo_r3_image_prompts t
     WHERE t.rip_pg_id = 2 AND t.rip_slot_id = v_l->>'slot' FOR UPDATE;
    IF NOT FOUND THEN
      INSERT INTO public.__seo_r3_image_prompts
        (rip_pg_id, rip_pg_alias, rip_gamme_name, rip_slot_id, rip_section_id, rip_topic, rip_min_width, rip_prompt_text, rip_image_url, rip_alt_text, rip_caption, rip_aspect_ratio, rip_priority_rank, rip_credit, rip_status, rip_selected)
      VALUES (2, 'demarreur', 'Démarreur', v_l->>'slot', v_l->>'section', v_l->>'sujet', (v_l->>'largeur')::int,
              'Photo réelle, aucune consigne de génération.', v_c->>'rip_image_url', v_c->>'rip_alt_text', v_c->>'rip_caption', v_c->>'rip_aspect_ratio',
              (v_c->>'rip_priority_rank')::int, v_c->'rip_credit', v_c->>'rip_status', (v_c->>'rip_selected')::boolean);
      CONTINUE;
    END IF;
    -- La page place la photo d'après sa partie.
    IF v_section IS DISTINCT FROM v_l->>'section' THEN
      RAISE EXCEPTION 'img_r3_2 : emplacement %, partie différente de l''attendu ; rien n''est écrit', v_l->>'slot';
    END IF;
    IF v_lu = v_c THEN
      v_faits := v_faits + 1;
      CONTINUE;
    END IF;
    IF v_lu IS DISTINCT FROM v_l->'retire' THEN
      RAISE EXCEPTION 'img_r3_2 : emplacement % différent de l''attendu ; rien n''est écrit', v_l->>'slot';
    END IF;
    UPDATE public.__seo_r3_image_prompts
       SET rip_status = v_c->>'rip_status', rip_selected = (v_c->>'rip_selected')::boolean
     WHERE rip_pg_id = 2 AND rip_slot_id = v_l->>'slot';
  END LOOP;

  -- Relecture : les 8 lignes sont dans l'état voulu.
  SELECT count(*) INTO v_n FROM jsonb_array_elements(v_lignes) l
    JOIN public.__seo_r3_image_prompts t
      ON t.rip_pg_id = 2 AND t.rip_slot_id = l->>'slot' AND t.rip_section_id = l->>'section'
   WHERE l->'apres' = jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected);
  IF v_n <> 8 THEN
    RAISE EXCEPTION 'img_r3_2 : % ligne(s) sur 8 relues conformes ; rien n''est écrit', v_n;
  END IF;
  IF v_faits = 8 THEN
    RAISE NOTICE 'img_r3_2 : déjà fait, rien à écrire';
  END IF;
END
$img_r3_2$;
