-- Plaquettes de frein (402) : image de partage et de bas de page de la page conseils
-- Date : 2027-01-01. PRÉPARÉE, NON LANCÉE. Une ligne de public.__seo_r3_image_prompts, emplacement OG_IMAGE. Aucun DDL, aucun DELETE.
-- Gammes écrites : 402
-- Déjà fait : rien à écrire. Tout autre état que celui attendu : erreur, rien n'est écrit.
SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $img_og_402$
DECLARE
  v_avant constant jsonb := $j${"rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-partage-20261231.jpg", "rip_alt_text": "Deux plaquettes de frein neuves", "rip_credit": [{"titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage", "auteur": "The Mechanic OC", "source": "https://www.youtube.com/watch?v=s19xUVROOt4", "licence": "CC BY — version non précisée sur la vidéo", "retouchee": true, "lien_licence": "https://www.youtube.com/t/creative_commons"}], "rip_section_id": "META", "rip_caption": null, "rip_ai_mention": null, "rip_step": null, "rip_status": "approved", "rip_selected": true}$j$::jsonb;
  v_apres constant jsonb := $j${"rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r3/plaquette-de-frein-partage-20270101.webp", "rip_alt_text": "Deux plaquettes de frein neuves", "rip_credit": [], "rip_section_id": "META", "rip_caption": null, "rip_ai_mention": null, "rip_step": null, "rip_status": "approved", "rip_selected": true}$j$::jsonb;
  v_c jsonb;
  v_n integer;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM storage.objects o WHERE o.bucket_id = 'uploads'
                  AND o.name = 'articles/gammes-produits/r3/plaquette-de-frein-partage-20270101.webp' AND o.metadata->>'size' = '10290') THEN
    RAISE EXCEPTION 'img_og_402 : image d''origine absente ou différente ; rien n''est écrit';
  END IF;
  SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_credit', t.rip_credit, 'rip_section_id', t.rip_section_id, 'rip_caption', t.rip_caption, 'rip_ai_mention', t.rip_ai_mention, 'rip_step', t.rip_step, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected)
    INTO v_c FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 402 AND t.rip_slot_id = 'OG_IMAGE' FOR UPDATE;
  IF v_c = v_apres THEN
    RAISE NOTICE 'img_og_402 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_c IS DISTINCT FROM v_avant THEN
    RAISE EXCEPTION 'img_og_402 : état inattendu ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_image_prompts t
     SET rip_image_url = v_apres->>'rip_image_url', rip_alt_text = v_apres->>'rip_alt_text', rip_credit = v_apres->'rip_credit'
   WHERE t.rip_pg_id = 402 AND t.rip_slot_id = 'OG_IMAGE';
  GET DIAGNOSTICS v_n = ROW_COUNT;
  SELECT jsonb_build_object('rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_credit', t.rip_credit, 'rip_section_id', t.rip_section_id, 'rip_caption', t.rip_caption, 'rip_ai_mention', t.rip_ai_mention, 'rip_step', t.rip_step, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected)
    INTO STRICT v_c FROM public.__seo_r3_image_prompts t WHERE t.rip_pg_id = 402 AND t.rip_slot_id = 'OG_IMAGE';
  IF v_n <> 1 OR v_c IS DISTINCT FROM v_apres THEN
    RAISE EXCEPTION 'img_og_402 : relecture différente ; rien n''est écrit';
  END IF;
END
$img_og_402$;
