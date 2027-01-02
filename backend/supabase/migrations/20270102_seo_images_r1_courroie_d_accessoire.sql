-- =============================================================================
-- Courroie d'accessoire (10) : image de la page gamme (R1)
-- Date    : 2027-01-02. PRÉPARÉE, NON LANCÉE.
-- Portée  : public.__seo_r1_image_prompts, gamme 10, emplacement TYPES, une ligne. Aucun DDL, aucun DELETE.
-- Gammes écrites : 10
-- =============================================================================
-- GARDE   : fichier déposé avec la bonne taille ; état exact de la ligne. Déjà fait : rien à écrire. Autre état : erreur, rien n'est écrit.
-- ORDRE   : dépôt du fichier, ce SQL, vidage des copies de la page. RETOUR : 20270102_seo_images_r1_courroie_d_accessoire.down.sql, à la main.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $img_r1_10$
DECLARE
  v_de   constant jsonb := $l${
 "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/courroie-d-accessoire-types-20270102.webp",
 "rip_alt_text": "Deux morceaux de courroie coupés : à gauche une bande large à six stries, à droite une bande étroite à section en trapèze",
 "rip_caption": "Profils simplifiés. À gauche, une courroie à six nervures longitudinales. À droite, une courroie plus étroite de section trapézoïdale. L'armature interne n'est pas représentée.",
 "rip_aspect_ratio": "4:3",
 "rip_priority_rank": 2,
 "rip_credit": [],
 "rip_ai_mention": "generee",
 "rip_status": "pending",
 "rip_selected": false,
 "rip_prompt_text": "Image créée par Codex d'après une description écrite, sans photo de départ.",
 "rip_neg_prompt": null
}$l$::jsonb;
  v_vers constant jsonb := $l${
 "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/courroie-d-accessoire-types-20270102.webp",
 "rip_alt_text": "Deux morceaux de courroie coupés : à gauche une bande large à six stries, à droite une bande étroite à section en trapèze",
 "rip_caption": "Profils simplifiés. À gauche, une courroie à six nervures longitudinales. À droite, une courroie plus étroite de section trapézoïdale. L'armature interne n'est pas représentée.",
 "rip_aspect_ratio": "4:3",
 "rip_priority_rank": 2,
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
  LOCK TABLE public.__seo_r1_image_prompts IN SHARE ROW EXCLUSIVE MODE;
  IF NOT EXISTS (SELECT 1 FROM storage.objects o
                  WHERE o.bucket_id = 'uploads' AND o.name = 'articles/gammes-produits/r1/courroie-d-accessoire-types-20270102.webp' AND o.metadata->>'size' = '156912') THEN
    RAISE EXCEPTION 'img_r1_10 : fichier absent ou de mauvaise taille ; rien n''est écrit';
  END IF;
  -- Une autre image déjà affichée sur cette page changerait l'ordre.
  IF EXISTS (SELECT 1 FROM public.__seo_r1_image_prompts t WHERE t.rip_pg_id = 10 AND t.rip_slot_id <> 'TYPES' AND t.rip_image_url IS NOT NULL) THEN
    RAISE EXCEPTION 'img_r1_10 : une autre image existe pour cette gamme ; rien n''est écrit';
  END IF;
  SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt), t.rip_section_id INTO v_lu, v_sec
    FROM public.__seo_r1_image_prompts t WHERE t.rip_pg_id = 10 AND t.rip_slot_id = 'TYPES' FOR UPDATE;
  IF NOT FOUND THEN
    INSERT INTO public.__seo_r1_image_prompts (rip_pg_id, rip_pg_alias, rip_gamme_name, rip_slot_id, rip_section_id, rip_topic, rip_min_width, rip_image_url, rip_alt_text, rip_caption, rip_aspect_ratio, rip_priority_rank, rip_credit, rip_ai_mention, rip_status, rip_selected, rip_prompt_text, rip_neg_prompt)
    SELECT 10, 'courroie-d-accessoire', 'Courroie d''accessoire', 'TYPES', 'R1_S4_MICRO_SEO', 'types', 800, r.rip_image_url, r.rip_alt_text, r.rip_caption, r.rip_aspect_ratio, r.rip_priority_rank, NULLIF(v_vers->'rip_credit', 'null'::jsonb), r.rip_ai_mention, r.rip_status, r.rip_selected, r.rip_prompt_text, r.rip_neg_prompt
      FROM jsonb_populate_record(NULL::public.__seo_r1_image_prompts, v_vers) r;
  ELSIF v_sec IS DISTINCT FROM 'R1_S4_MICRO_SEO' THEN
    RAISE EXCEPTION 'img_r1_10 : partie différente de l''attendu ; rien n''est écrit';
  ELSIF v_lu = v_vers THEN
    RAISE NOTICE 'img_r1_10 : déjà fait, rien à écrire';
    RETURN;
  ELSIF v_lu IS DISTINCT FROM v_de THEN
    RAISE EXCEPTION 'img_r1_10 : état inattendu ; rien n''est écrit';
  ELSE
    UPDATE public.__seo_r1_image_prompts t SET rip_image_url = r.rip_image_url, rip_alt_text = r.rip_alt_text, rip_caption = r.rip_caption, rip_aspect_ratio = r.rip_aspect_ratio, rip_priority_rank = r.rip_priority_rank, rip_credit = NULLIF(v_vers->'rip_credit', 'null'::jsonb), rip_ai_mention = r.rip_ai_mention, rip_status = r.rip_status, rip_selected = r.rip_selected, rip_prompt_text = r.rip_prompt_text, rip_neg_prompt = r.rip_neg_prompt
      FROM jsonb_populate_record(NULL::public.__seo_r1_image_prompts, v_vers) r
     WHERE t.rip_pg_id = 10 AND t.rip_slot_id = 'TYPES';
  END IF;
  SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_priority_rank', t.rip_priority_rank, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt) INTO STRICT v_lu FROM public.__seo_r1_image_prompts t
   WHERE t.rip_pg_id = 10 AND t.rip_slot_id = 'TYPES' AND t.rip_section_id = 'R1_S4_MICRO_SEO';
  IF v_lu IS DISTINCT FROM v_vers THEN
    RAISE EXCEPTION 'img_r1_10 : ligne relue différente ; rien n''est écrit';
  END IF;
END
$img_r1_10$;
