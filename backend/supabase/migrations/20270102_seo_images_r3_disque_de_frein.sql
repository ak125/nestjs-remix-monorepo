-- =============================================================================
-- Disque de frein (82) : image de la page conseils (R3)
-- Date    : 2027-01-02. PRÉPARÉE, NON LANCÉE.
-- Portée  : public.__seo_r3_image_prompts, gamme 82, emplacement S3_PHOTO_1, une ligne. Aucun DDL, aucun DELETE.
-- Gammes écrites : 82
-- =============================================================================
-- GARDE   : fichier déposé avec la bonne taille ; état exact de la ligne. Déjà fait : rien à écrire. Autre état : erreur, rien n'est écrit.
-- ORDRE   : dépôt du fichier, ce SQL, vidage des copies de la page. RETOUR : 20270102_seo_images_r3_disque_de_frein.down.sql, à la main.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $img_r3_82$
DECLARE
  v_de   constant jsonb := $l${
 "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/disque-de-frein-dimensions-20270102.webp",
 "rip_alt_text": "Deux disques de frein ventilés à cinq trous, celui de droite plus grand, plus épais et plus haut",
 "rip_caption": "Le diamètre, la hauteur et l'épaisseur changent d'un disque à l'autre. Prenez les dimensions demandées pour votre voiture.",
 "rip_aspect_ratio": "3:2",
 "rip_priority_rank": 1,
 "rip_credit": [],
 "rip_ai_mention": "generee",
 "rip_status": "pending",
 "rip_selected": false,
 "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
 "rip_neg_prompt": null
}$l$::jsonb;
  v_vers constant jsonb := $l${
 "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/disque-de-frein-dimensions-20270102.webp",
 "rip_alt_text": "Deux disques de frein ventilés à cinq trous, celui de droite plus grand, plus épais et plus haut",
 "rip_caption": "Le diamètre, la hauteur et l'épaisseur changent d'un disque à l'autre. Prenez les dimensions demandées pour votre voiture.",
 "rip_aspect_ratio": "3:2",
 "rip_priority_rank": 1,
 "rip_credit": [],
 "rip_ai_mention": "generee",
 "rip_status": "approved",
 "rip_selected": true,
 "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
 "rip_neg_prompt": null
}$l$::jsonb;
  v_lu   jsonb;
  v_sec  text;
BEGIN
  LOCK TABLE public.__seo_r3_image_prompts IN SHARE ROW EXCLUSIVE MODE;
  IF NOT EXISTS (SELECT 1 FROM storage.objects o
                  WHERE o.bucket_id = 'uploads' AND o.name = 'articles/gammes-produits/r3/disque-de-frein-dimensions-20270102.webp' AND o.metadata->>'size' = '136918') THEN
    RAISE EXCEPTION 'img_r3_82 : fichier absent ou de mauvaise taille ; rien n''est écrit';
  END IF;
  -- Une autre image déjà affichée sur cette page changerait l'ordre ; la photo actuelle du grand titre est attendue.
  IF EXISTS (SELECT 1 FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 82 AND t.rip_slot_id <> 'S3_PHOTO_1' AND t.rip_image_url IS NOT NULL AND NOT (t.rip_slot_id = 'HERO_IMAGE' AND t.rip_image_url = 'https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/generated/d444250580ab051a.png')) THEN
    RAISE EXCEPTION 'img_r3_82 : une autre image existe pour cette gamme ; rien n''est écrit';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 82 AND t.rip_slot_id = 'HERO_IMAGE' AND t.rip_image_url = 'https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/generated/d444250580ab051a.png') THEN
    RAISE EXCEPTION 'img_r3_82 : photo du grand titre absente ou différente ; rien n''est écrit';
  END IF;
  SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt), t.rip_section_id INTO v_lu, v_sec
    FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 82 AND t.rip_slot_id = 'S3_PHOTO_1' AND t.rip_step IS NULL FOR UPDATE;
  IF NOT FOUND THEN
    INSERT INTO public.__seo_r3_image_prompts (rip_pg_id, rip_pg_alias, rip_gamme_name, rip_slot_id, rip_section_id, rip_topic, rip_min_width, rip_image_url, rip_alt_text, rip_caption, rip_aspect_ratio, rip_priority_rank, rip_credit, rip_ai_mention, rip_status, rip_selected, rip_prompt_text, rip_neg_prompt)
    SELECT 82, 'disque-de-frein', 'Disque de frein', 'S3_PHOTO_1', 'S3', 'photo', 800, r.rip_image_url, r.rip_alt_text, r.rip_caption, r.rip_aspect_ratio, r.rip_priority_rank, NULLIF(v_vers->'rip_credit', 'null'::jsonb), r.rip_ai_mention, r.rip_status, r.rip_selected, r.rip_prompt_text, r.rip_neg_prompt
      FROM jsonb_populate_record(NULL::public.__seo_r3_image_prompts, v_vers) r;
  ELSIF v_sec IS DISTINCT FROM 'S3' THEN
    RAISE EXCEPTION 'img_r3_82 : partie différente de l''attendu ; rien n''est écrit';
  ELSIF v_lu = v_vers THEN
    RAISE NOTICE 'img_r3_82 : déjà fait, rien à écrire';
    RETURN;
  ELSIF v_lu IS DISTINCT FROM v_de THEN
    RAISE EXCEPTION 'img_r3_82 : état inattendu ; rien n''est écrit';
  ELSE
    UPDATE public.__seo_r3_image_prompts t SET rip_image_url = r.rip_image_url, rip_alt_text = r.rip_alt_text, rip_caption = r.rip_caption, rip_aspect_ratio = r.rip_aspect_ratio, rip_priority_rank = r.rip_priority_rank, rip_credit = NULLIF(v_vers->'rip_credit', 'null'::jsonb), rip_ai_mention = r.rip_ai_mention, rip_status = r.rip_status, rip_selected = r.rip_selected, rip_prompt_text = r.rip_prompt_text, rip_neg_prompt = r.rip_neg_prompt
      FROM jsonb_populate_record(NULL::public.__seo_r3_image_prompts, v_vers) r
     WHERE t.rip_pg_id = 82 AND t.rip_slot_id = 'S3_PHOTO_1';
  END IF;
  SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt) INTO STRICT v_lu FROM public.__seo_r3_image_prompts t
   WHERE t.rip_pg_id = 82 AND t.rip_slot_id = 'S3_PHOTO_1' AND t.rip_section_id = 'S3' AND t.rip_step IS NULL;
  IF v_lu IS DISTINCT FROM v_vers THEN
    RAISE EXCEPTION 'img_r3_82 : ligne relue différente ; rien n''est écrit';
  END IF;
END
$img_r3_82$;
