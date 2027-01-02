-- =============================================================================
-- Retour de 20270102_seo_images_r3_cable_d_embrayage.sql
-- Date    : 2027-01-02. PRÉPARÉE, NON LANCÉE.
-- Portée  : public.__seo_r3_image_prompts, gamme 478, emplacement S3_PHOTO_1, une ligne. Aucun DDL, aucun DELETE.
-- Gammes écrites : 478
-- =============================================================================
-- GARDE   : état exact de la ligne. Déjà fait : rien à écrire. Autre état : erreur, rien n'est écrit.
-- À lancer à la main seulement. La ligne reste en base, l'image n'est plus affichée.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $img_r3_478_r$
DECLARE
  v_de   constant jsonb := $l${
 "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/cable-d-embrayage-embouts-20270102.webp",
 "rip_alt_text": "Un câble d'embrayage dans sa gaine noire, avec un petit embout serti à gauche et une tige filetée avec son écrou à droite",
 "rip_caption": "Exemple sans échelle. Les deux embouts sont différents : comparez leur forme, et la longueur du câble, avec l'ancien.",
 "rip_aspect_ratio": "3:2",
 "rip_priority_rank": 1,
 "rip_credit": [],
 "rip_ai_mention": "generee",
 "rip_status": "approved",
 "rip_selected": true,
 "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
 "rip_neg_prompt": null
}$l$::jsonb;
  v_vers constant jsonb := $l${
 "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/cable-d-embrayage-embouts-20270102.webp",
 "rip_alt_text": "Un câble d'embrayage dans sa gaine noire, avec un petit embout serti à gauche et une tige filetée avec son écrou à droite",
 "rip_caption": "Exemple sans échelle. Les deux embouts sont différents : comparez leur forme, et la longueur du câble, avec l'ancien.",
 "rip_aspect_ratio": "3:2",
 "rip_priority_rank": 1,
 "rip_credit": [],
 "rip_ai_mention": "generee",
 "rip_status": "pending",
 "rip_selected": false,
 "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
 "rip_neg_prompt": null
}$l$::jsonb;
  v_lu   jsonb;
  v_sec  text;
BEGIN
  LOCK TABLE public.__seo_r3_image_prompts IN SHARE ROW EXCLUSIVE MODE;
  SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt), t.rip_section_id INTO v_lu, v_sec
    FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 478 AND t.rip_slot_id = 'S3_PHOTO_1' AND t.rip_step IS NULL FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'img_r3_478_r : ligne absente ; rien n''est écrit';
  ELSIF v_sec IS DISTINCT FROM 'S3' THEN
    RAISE EXCEPTION 'img_r3_478_r : partie différente de l''attendu ; rien n''est écrit';
  ELSIF v_lu = v_vers THEN
    RAISE NOTICE 'img_r3_478_r : déjà fait, rien à écrire';
    RETURN;
  ELSIF v_lu IS DISTINCT FROM v_de THEN
    RAISE EXCEPTION 'img_r3_478_r : état inattendu ; rien n''est écrit';
  ELSE
    UPDATE public.__seo_r3_image_prompts t SET rip_image_url = r.rip_image_url, rip_alt_text = r.rip_alt_text, rip_caption = r.rip_caption, rip_aspect_ratio = r.rip_aspect_ratio, rip_priority_rank = r.rip_priority_rank, rip_credit = NULLIF(v_vers->'rip_credit', 'null'::jsonb), rip_ai_mention = r.rip_ai_mention, rip_status = r.rip_status, rip_selected = r.rip_selected, rip_prompt_text = r.rip_prompt_text, rip_neg_prompt = r.rip_neg_prompt
      FROM jsonb_populate_record(NULL::public.__seo_r3_image_prompts, v_vers) r
     WHERE t.rip_pg_id = 478 AND t.rip_slot_id = 'S3_PHOTO_1';
  END IF;
  SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt) INTO STRICT v_lu FROM public.__seo_r3_image_prompts t
   WHERE t.rip_pg_id = 478 AND t.rip_slot_id = 'S3_PHOTO_1' AND t.rip_section_id = 'S3' AND t.rip_step IS NULL;
  IF v_lu IS DISTINCT FROM v_vers THEN
    RAISE EXCEPTION 'img_r3_478_r : ligne relue différente ; rien n''est écrit';
  END IF;
END
$img_r3_478_r$;
