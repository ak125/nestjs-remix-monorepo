-- =============================================================================
-- Retour de 20270102_seo_images_r1_interrupteur_des_feux_de_freins.sql
-- Date    : 2027-01-02. PRÉPARÉE, NON LANCÉE.
-- Portée  : public.__seo_r1_image_prompts, gamme 806, emplacement TYPES, une ligne. Aucun DDL, aucun DELETE.
-- Gammes écrites : 806
-- =============================================================================
-- GARDE   : état exact de la ligne. Déjà fait : rien à écrire. Autre état : erreur, rien n'est écrit.
-- À lancer à la main seulement. La ligne reste en base, l'image n'est plus affichée.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $img_r1_806_r$
DECLARE
  v_de   constant jsonb := $l${
 "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/interrupteur-des-feux-de-freins-types-20270102.webp",
 "rip_alt_text": "Un contacteur mécanique à poussoir blanc à gauche, un contacteur hydraulique à bout fileté à droite",
 "rip_caption": "À gauche, un contacteur mécanique, avec son poussoir. À droite, un contacteur hydraulique, avec son bout fileté.",
 "rip_aspect_ratio": "4:3",
 "rip_priority_rank": 2,
 "rip_credit": [],
 "rip_ai_mention": "generee",
 "rip_status": "approved",
 "rip_selected": true,
 "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
 "rip_neg_prompt": null
}$l$::jsonb;
  v_vers constant jsonb := $l${
 "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/interrupteur-des-feux-de-freins-types-20270102.webp",
 "rip_alt_text": "Un contacteur mécanique à poussoir blanc à gauche, un contacteur hydraulique à bout fileté à droite",
 "rip_caption": "À gauche, un contacteur mécanique, avec son poussoir. À droite, un contacteur hydraulique, avec son bout fileté.",
 "rip_aspect_ratio": "4:3",
 "rip_priority_rank": 2,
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
  LOCK TABLE public.__seo_r1_image_prompts IN SHARE ROW EXCLUSIVE MODE;
  SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt), t.rip_section_id INTO v_lu, v_sec
    FROM public.__seo_r1_image_prompts t WHERE t.rip_pg_id = 806 AND t.rip_slot_id = 'TYPES' FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'img_r1_806_r : ligne absente ; rien n''est écrit';
  ELSIF v_sec IS DISTINCT FROM 'R1_S4_MICRO_SEO' THEN
    RAISE EXCEPTION 'img_r1_806_r : partie différente de l''attendu ; rien n''est écrit';
  ELSIF v_lu = v_vers THEN
    RAISE NOTICE 'img_r1_806_r : déjà fait, rien à écrire';
    RETURN;
  ELSIF v_lu IS DISTINCT FROM v_de THEN
    RAISE EXCEPTION 'img_r1_806_r : état inattendu ; rien n''est écrit';
  ELSE
    UPDATE public.__seo_r1_image_prompts t SET rip_image_url = r.rip_image_url, rip_alt_text = r.rip_alt_text, rip_caption = r.rip_caption, rip_aspect_ratio = r.rip_aspect_ratio, rip_priority_rank = r.rip_priority_rank, rip_credit = NULLIF(v_vers->'rip_credit', 'null'::jsonb), rip_ai_mention = r.rip_ai_mention, rip_status = r.rip_status, rip_selected = r.rip_selected, rip_prompt_text = r.rip_prompt_text, rip_neg_prompt = r.rip_neg_prompt
      FROM jsonb_populate_record(NULL::public.__seo_r1_image_prompts, v_vers) r
     WHERE t.rip_pg_id = 806 AND t.rip_slot_id = 'TYPES';
  END IF;
  SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt) INTO STRICT v_lu FROM public.__seo_r1_image_prompts t
   WHERE t.rip_pg_id = 806 AND t.rip_slot_id = 'TYPES' AND t.rip_section_id = 'R1_S4_MICRO_SEO';
  IF v_lu IS DISTINCT FROM v_vers THEN
    RAISE EXCEPTION 'img_r1_806_r : ligne relue différente ; rien n''est écrit';
  END IF;
END
$img_r1_806_r$;
