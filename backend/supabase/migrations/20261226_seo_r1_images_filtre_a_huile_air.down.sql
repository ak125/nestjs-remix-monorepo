-- Retour arrière : remet les images d'origine des lignes 31, 32, 35 et 235. À passer à la main seulement.
-- S'arrête sans rien écrire si une ligne a changé depuis.

DO $images_r1_retour$
DECLARE
  v_lignes constant jsonb := $lignes$
[
  {
    "rip_id": 31,
    "rip_pg_id": 7,
    "rip_slot_id": "HERO",
    "avant": {
      "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/filtre-a-huile-ouverture-20261224-v2.webp",
      "rip_alt_text": "Filtre à huile vissé et filtre à huile à cartouche",
      "rip_caption": null,
      "rip_credit": [
        {
          "auteur": "Elwood",
          "source": "https://commons.wikimedia.org/wiki/File:Filtro_olio_avvitabile.JPG",
          "licence": "domaine public",
          "lien_licence": "https://commons.wikimedia.org/wiki/File:Filtro_olio_avvitabile.JPG",
          "retouchee": true
        },
        {
          "auteur": "Valeo Group",
          "source": "https://www.youtube.com/watch?v=AvrMDPv8kbE",
          "licence": "CC BY",
          "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
          "retouchee": true
        }
      ]
    },
    "apres": {
      "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/filtre-a-huile.webp",
      "rip_alt_text": "Filtre à huile — pièce automobile neuve",
      "rip_caption": "Filtre à huile — vue détaillée",
      "rip_credit": null
    }
  },
  {
    "rip_id": 32,
    "rip_pg_id": 7,
    "rip_slot_id": "TYPES",
    "avant": {
      "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/filtre-a-huile-types-20261224-v2.webp",
      "rip_alt_text": "Filtre à huile à visser, noir, à côté d'un filtre à huile à cartouche en papier plissé",
      "rip_caption": "À gauche, un filtre à visser ; à droite, un filtre à cartouche.",
      "rip_credit": [
        {
          "auteur": "Elwood",
          "source": "https://commons.wikimedia.org/wiki/File:Filtro_olio_avvitabile.JPG",
          "licence": "domaine public",
          "lien_licence": "https://commons.wikimedia.org/wiki/File:Filtro_olio_avvitabile.JPG",
          "retouchee": true
        },
        {
          "auteur": "Valeo Group",
          "source": "https://www.youtube.com/watch?v=AvrMDPv8kbE",
          "licence": "CC BY",
          "lien_licence": "https://creativecommons.org/licenses/by/4.0/",
          "retouchee": true
        }
      ]
    },
    "apres": {
      "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/filtre-a-huile-2.webp",
      "rip_alt_text": "Types de filtre à huile — comparatif visuel",
      "rip_caption": "Comment distinguer les types de filtre à huile",
      "rip_credit": null
    }
  },
  {
    "rip_id": 35,
    "rip_pg_id": 7,
    "rip_slot_id": "OG",
    "avant": {
      "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/filtre-a-huile-og-20261223-b.webp",
      "rip_alt_text": "Filtre à huile — AutoMecanik",
      "rip_caption": null,
      "rip_credit": []
    },
    "apres": {
      "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/filtre-a-huile-og.webp",
      "rip_alt_text": "Filtre à huile — AutoMecanik",
      "rip_caption": null,
      "rip_credit": null
    }
  },
  {
    "rip_id": 235,
    "rip_pg_id": 8,
    "rip_slot_id": "OG",
    "avant": {
      "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/filtre-a-air-og-20261223-b.webp",
      "rip_alt_text": "Filtre à air — AutoMecanik",
      "rip_caption": null,
      "rip_credit": []
    },
    "apres": {
      "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/filtre-a-air-og.webp",
      "rip_alt_text": "Filtre à air — AutoMecanik",
      "rip_caption": null,
      "rip_credit": null
    }
  }
]
$lignes$::jsonb;
  v_l     jsonb;
  v_lu    jsonb;
  v_reste jsonb;
  v_n     integer;
  v_faits integer := 0;
BEGIN
  FOR v_l IN SELECT * FROM jsonb_array_elements(v_lignes) LOOP
    v_lu := NULL;
    SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text,
                              'rip_caption', t.rip_caption, 'rip_credit', t.rip_credit),
           to_jsonb(t) - '{rip_image_url,rip_alt_text,rip_caption,rip_credit}'::text[]
      INTO v_lu, v_reste
      FROM public.__seo_r1_image_prompts t
     WHERE t.rip_id = (v_l->>'rip_id')::int AND t.rip_pg_id = (v_l->>'rip_pg_id')::int
       AND t.rip_slot_id = v_l->>'rip_slot_id' AND t.rip_status = 'approved' AND t.rip_selected
       FOR UPDATE;

    IF v_lu = v_l->'apres' THEN
      v_faits := v_faits + 1;
      CONTINUE;
    END IF;
    IF v_lu IS DISTINCT FROM v_l->'avant' THEN
      RAISE EXCEPTION 'images r1 (retour) : ligne % absente ou différente du départ attendu ; rien n''est écrit', v_l->>'rip_id';
    END IF;

    UPDATE public.__seo_r1_image_prompts t
       SET rip_image_url = v_l->'apres'->>'rip_image_url',
           rip_alt_text  = v_l->'apres'->>'rip_alt_text',
           rip_caption   = v_l->'apres'->>'rip_caption',
           rip_credit    = NULLIF(v_l->'apres'->'rip_credit', 'null'::jsonb)
     WHERE t.rip_id = (v_l->>'rip_id')::int;

    PERFORM 1 FROM public.__seo_r1_image_prompts t
     WHERE t.rip_id = (v_l->>'rip_id')::int
       AND jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text,
                              'rip_caption', t.rip_caption, 'rip_credit', t.rip_credit) = v_l->'apres'
       AND to_jsonb(t) - '{rip_image_url,rip_alt_text,rip_caption,rip_credit}'::text[] = v_reste;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'images r1 (retour) : ligne % relue non conforme', v_l->>'rip_id';
    END IF;
  END LOOP;

  IF v_faits = 4 THEN
    RAISE NOTICE 'images r1 (retour) : déjà fait, rien à écrire';
  END IF;
END
$images_r1_retour$;
