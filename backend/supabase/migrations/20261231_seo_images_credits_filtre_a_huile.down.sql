-- =============================================================================
-- Retour de 20261231_seo_images_credits_filtre_a_huile.sql : remet les anciens crédits
-- Date      : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée    : public.__seo_r1_image_prompts (2), colonne rip_credit seule.
--             Aucun DDL, aucun INSERT, aucun DELETE.
-- =============================================================================
-- GARDE  : adresse de la photo et crédit exacts, par emplacement. Déjà fait : rien à écrire.
--          Tout autre état : erreur, rien n'est écrit.
-- À lancer à la main seulement : les anciens crédits affirment la version 4.0 sans preuve.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $credits_7_r$
DECLARE
  v_l     jsonb;
  v_url   text;
  v_c     jsonb;
  v_faits integer := 0;
BEGIN
  -- __seo_r1_image_prompts
  FOR v_l IN SELECT * FROM jsonb_array_elements($lignes$
[
 {
  "slot": "HERO",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/filtre-a-huile-ouverture-20261224-v2.webp",
  "avant": [
   {
    "auteur": "Elwood",
    "source": "https://commons.wikimedia.org/wiki/File:Filtro_olio_avvitabile.JPG",
    "licence": "domaine public",
    "retouchee": true,
    "lien_licence": "https://commons.wikimedia.org/wiki/File:Filtro_olio_avvitabile.JPG"
   },
   {
    "auteur": "Valeo Group",
    "titre": "[Driving Assistance] Valeo Ölfilter - Montage eines Ölfiltereinsatzes",
    "source": "https://www.youtube.com/watch?v=AvrMDPv8kbE",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "Elwood",
    "source": "https://commons.wikimedia.org/wiki/File:Filtro_olio_avvitabile.JPG",
    "licence": "domaine public",
    "retouchee": true,
    "lien_licence": "https://commons.wikimedia.org/wiki/File:Filtro_olio_avvitabile.JPG"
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
 {
  "slot": "TYPES",
  "url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/filtre-a-huile-types-20261224-v2.webp",
  "avant": [
   {
    "auteur": "Elwood",
    "source": "https://commons.wikimedia.org/wiki/File:Filtro_olio_avvitabile.JPG",
    "licence": "domaine public",
    "retouchee": true,
    "lien_licence": "https://commons.wikimedia.org/wiki/File:Filtro_olio_avvitabile.JPG"
   },
   {
    "auteur": "Valeo Group",
    "titre": "[Driving Assistance] Valeo Ölfilter - Montage eines Ölfiltereinsatzes",
    "source": "https://www.youtube.com/watch?v=AvrMDPv8kbE",
    "licence": "CC BY — version non précisée sur la vidéo",
    "lien_licence": "https://www.youtube.com/t/creative_commons",
    "retouchee": true
   }
  ],
  "apres": [
   {
    "auteur": "Elwood",
    "source": "https://commons.wikimedia.org/wiki/File:Filtro_olio_avvitabile.JPG",
    "licence": "domaine public",
    "retouchee": true,
    "lien_licence": "https://commons.wikimedia.org/wiki/File:Filtro_olio_avvitabile.JPG"
   },
   {
    "auteur": "Valeo Group",
    "source": "https://www.youtube.com/watch?v=AvrMDPv8kbE",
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
     WHERE t.rip_pg_id = 7 AND t.rip_slot_id = v_l->>'slot' FOR UPDATE;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'credits_7_r : emplacement % absent ; rien n''est écrit', v_l->>'slot';
    END IF;
    IF v_url IS DISTINCT FROM v_l->>'url' THEN
      RAISE EXCEPTION 'credits_7_r : emplacement %, autre photo que prévu ; rien n''est écrit', v_l->>'slot';
    END IF;
    IF v_c = v_l->'apres' THEN
      v_faits := v_faits + 1;
      CONTINUE;
    END IF;
    IF v_c IS DISTINCT FROM v_l->'avant' THEN
      RAISE EXCEPTION 'credits_7_r : emplacement %, crédit différent de l''attendu ; rien n''est écrit', v_l->>'slot';
    END IF;
    UPDATE public.__seo_r1_image_prompts t SET rip_credit = v_l->'apres'
     WHERE t.rip_pg_id = 7 AND t.rip_slot_id = v_l->>'slot'
       AND t.rip_image_url = v_l->>'url' AND t.rip_credit = v_l->'avant'
    RETURNING t.rip_credit INTO STRICT v_c;
    IF v_c IS DISTINCT FROM v_l->'apres' THEN
      RAISE EXCEPTION 'credits_7_r : emplacement % relu différent ; rien n''est écrit', v_l->>'slot';
    END IF;
  END LOOP;

  IF v_faits = 2 THEN
    RAISE NOTICE 'credits_7_r : déjà fait, rien à écrire';
  END IF;
END
$credits_7_r$;
