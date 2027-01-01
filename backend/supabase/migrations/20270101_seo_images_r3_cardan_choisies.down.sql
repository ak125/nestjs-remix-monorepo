-- =============================================================================
-- Retour de 20270101_seo_images_r3_cardan_choisies.sql : retire les photos de l'affichage
-- Date      : 2027-01-01. PRÉPARÉE, NON LANCÉE.
-- Portée    : public.__seo_r3_image_prompts, gamme 13, 3 lignes retirées de l'affichage, gardées en base.
--             Aucun DDL, aucun DELETE.
-- Gammes écrites : 13
-- =============================================================================
-- GARDE  : état exact de chaque ligne.
--          Déjà fait : rien à écrire. Tout autre état : erreur, rien n'est écrit.
-- À lancer à la main seulement.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $img_r3_13_r$
DECLARE
  v_lignes constant jsonb := $lignes$
[
 {
  "slot": "HERO_IMAGE",
  "section": "HERO",
  "sujet": "hero_piece",
  "largeur": 800,
  "consigne": "Image créée par Codex d'après une description écrite, sans photo de départ.",
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/cardan-entier-20270101.webp",
   "rip_alt_text": "Cardan neuf complet, avec un joint et un soufflet à chaque bout",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_step": null,
   "rip_status": "pending",
   "rip_selected": false
  },
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/cardan-entier-20270101.webp",
   "rip_alt_text": "Cardan neuf complet, avec un joint et un soufflet à chaque bout",
   "rip_caption": null,
   "rip_aspect_ratio": "16:9",
   "rip_priority_rank": 1,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_step": null,
   "rip_status": "approved",
   "rip_selected": true
  }
 },
 {
  "slot": "S3_PHOTO_1",
  "section": "S3",
  "sujet": "photo",
  "largeur": 800,
  "consigne": "Image créée par Codex d'après une description écrite, sans photo de départ.",
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/cardan-cannelures-roue-20270101.webp",
   "rip_alt_text": "Bout côté roue d'un cardan neuf, avec couronne ABS, cannelures et filetage",
   "rip_caption": "Sur cet exemple, le côté roue porte une couronne ABS. Comparez les cannelures, le filetage et, selon le montage, la couronne ABS avec les caractéristiques prévues pour votre véhicule.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_step": null,
   "rip_status": "pending",
   "rip_selected": false
  },
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/cardan-cannelures-roue-20270101.webp",
   "rip_alt_text": "Bout côté roue d'un cardan neuf, avec couronne ABS, cannelures et filetage",
   "rip_caption": "Sur cet exemple, le côté roue porte une couronne ABS. Comparez les cannelures, le filetage et, selon le montage, la couronne ABS avec les caractéristiques prévues pour votre véhicule.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 1,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_step": null,
   "rip_status": "approved",
   "rip_selected": true
  }
 },
 {
  "slot": "S3_PHOTO_2",
  "section": "S3",
  "sujet": "photo",
  "largeur": 800,
  "consigne": "Image créée par Codex d'après une description écrite, sans photo de départ.",
  "apres": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/cardan-cannelures-boite-20270101.webp",
   "rip_alt_text": "Bout côté boîte d'un cardan neuf, avec un anneau d'arrêt autour des cannelures",
   "rip_caption": "Sur cet exemple, un anneau d’arrêt entoure les cannelures côté boîte. Vérifiez leur propreté et leur correspondance avec le montage prévu.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_step": null,
   "rip_status": "pending",
   "rip_selected": false
  },
  "avant": {
   "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/cardan-cannelures-boite-20270101.webp",
   "rip_alt_text": "Bout côté boîte d'un cardan neuf, avec un anneau d'arrêt autour des cannelures",
   "rip_caption": "Sur cet exemple, un anneau d’arrêt entoure les cannelures côté boîte. Vérifiez leur propreté et leur correspondance avec le montage prévu.",
   "rip_aspect_ratio": "4:3",
   "rip_priority_rank": 2,
   "rip_credit": [],
   "rip_ai_mention": "generee",
   "rip_step": null,
   "rip_status": "approved",
   "rip_selected": true
  }
 }
]
$lignes$::jsonb;
  v_l       jsonb;
  v_c       jsonb;
  v_lu      jsonb;
  v_section text;
  v_n       integer;
  v_faits   integer := 0;
BEGIN
  -- Aucune autre écriture sur la table pendant le contrôle et l'écriture. Les lectures passent.
  LOCK TABLE public.__seo_r3_image_prompts IN SHARE ROW EXCLUSIVE MODE;

  FOR v_l IN SELECT * FROM jsonb_array_elements(v_lignes) LOOP
    v_c := v_l->'apres';
    SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_step', t.rip_step, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected), t.rip_section_id
      INTO v_lu, v_section FROM public.__seo_r3_image_prompts t
     WHERE t.rip_pg_id = 13 AND t.rip_slot_id = v_l->>'slot' FOR UPDATE;
    IF NOT FOUND THEN
      RAISE EXCEPTION 'img_r3_13_r : emplacement % absent ; rien n''est écrit', v_l->>'slot';
    END IF;
    -- La page place la photo d'après sa partie.
    IF v_section IS DISTINCT FROM v_l->>'section' THEN
      RAISE EXCEPTION 'img_r3_13_r : emplacement %, partie différente de l''attendu ; rien n''est écrit', v_l->>'slot';
    END IF;
    IF v_lu = v_c THEN
      v_faits := v_faits + 1;
      CONTINUE;
    END IF;
    IF v_lu IS DISTINCT FROM v_l->'avant' THEN
      RAISE EXCEPTION 'img_r3_13_r : emplacement % différent de l''attendu ; rien n''est écrit', v_l->>'slot';
    END IF;
    UPDATE public.__seo_r3_image_prompts
       SET rip_status = v_c->>'rip_status', rip_selected = (v_c->>'rip_selected')::boolean
     WHERE rip_pg_id = 13 AND rip_slot_id = v_l->>'slot';
  END LOOP;

  -- Relecture : les 3 lignes sont dans l'état voulu.
  SELECT count(*) INTO v_n FROM jsonb_array_elements(v_lignes) l
    JOIN public.__seo_r3_image_prompts t
      ON t.rip_pg_id = 13 AND t.rip_slot_id = l->>'slot' AND t.rip_section_id = l->>'section'
   WHERE l->'apres' = jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_step', t.rip_step, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected);
  IF v_n <> 3 THEN
    RAISE EXCEPTION 'img_r3_13_r : % ligne(s) sur 3 relues conformes ; rien n''est écrit', v_n;
  END IF;
  IF v_faits = 3 THEN
    RAISE NOTICE 'img_r3_13_r : déjà fait, rien à écrire';
  END IF;
END
$img_r3_13_r$;
