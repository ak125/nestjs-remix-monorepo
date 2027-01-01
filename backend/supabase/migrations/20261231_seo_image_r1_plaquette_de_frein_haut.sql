-- =============================================================================
-- Plaquettes de frein (402) : image du haut de la page gamme, avec sa mention
-- Date    : 2026-12-31. PRÉPARÉE, NON LANCÉE.
-- Portée  : public.__seo_r1_image_prompts, gamme 402, emplacement HERO, une ligne. Aucun DDL, aucun DELETE.
-- =============================================================================
-- GARDE   : fichier déposé avec la bonne taille, colonne rip_ai_mention présente, état exact de la ligne.
--           Déjà fait : rien à écrire. Tout autre état : erreur, rien n'est écrit.
-- ORDRE   : crédits (credits_plaquette_de_frein), colonne rip_ai_mention, code qui affiche la mention EN LIGNE,
--           dépôt du fichier, puis ce SQL, puis vidage des copies de la page. RETOUR : 20261231_seo_image_r1_plaquette_de_frein_haut.down.sql, à la main.
-- Ce SQL ne peut pas vérifier que le code de la mention est en ligne : à contrôler avant.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $haut_r1_402$
DECLARE
  v_avant constant jsonb := $l${
 "rip_section_id": "R1_S1_HERO",
 "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-ouverture-20261231.jpg",
 "rip_alt_text": "Deux plaquettes de frein neuves",
 "rip_caption": null,
 "rip_aspect_ratio": "1:1",
 "rip_credit": [
  {
   "auteur": "The Mechanic OC",
   "titre": "DIY How to Replace Front Brake Pads & Rotors 2017 Kia Sportage",
   "source": "https://www.youtube.com/watch?v=s19xUVROOt4",
   "licence": "CC BY — version non précisée sur la vidéo",
   "lien_licence": "https://www.youtube.com/t/creative_commons",
   "retouchee": true
  }
 ],
 "rip_ai_mention": null,
 "rip_status": "pending",
 "rip_selected": false,
 "rip_prompt_text": "Photo réelle, aucune consigne de génération.",
 "rip_neg_prompt": null
}$l$::jsonb;
  v_apres constant jsonb := $l${
 "rip_section_id": "R1_S1_HERO",
 "rip_image_url": "https://cxpojprgwgubzjyqzmoq.supabase.co/storage/v1/object/public/uploads/articles/gammes-produits/r1/plaquette-de-frein-haut-20261231.webp",
 "rip_alt_text": "Plaquettes de frein",
 "rip_caption": null,
 "rip_aspect_ratio": "4:3",
 "rip_credit": [],
 "rip_ai_mention": "generee",
 "rip_status": "approved",
 "rip_selected": true,
 "rip_prompt_text": "Image refaite par Codex d'après la photo d'origine de la gamme.",
 "rip_neg_prompt": null
}$l$::jsonb;
  v_c jsonb;
  v_n integer;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.columns
                  WHERE table_schema = 'public' AND table_name = '__seo_r1_image_prompts' AND column_name = 'rip_ai_mention') THEN
    RAISE EXCEPTION 'haut_r1_402 : colonne rip_ai_mention absente ; rien n''est écrit';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM storage.objects o
                  WHERE o.bucket_id = 'uploads' AND o.name = 'articles/gammes-produits/r1/plaquette-de-frein-haut-20261231.webp' AND o.metadata->>'size' = '69368') THEN
    RAISE EXCEPTION 'haut_r1_402 : fichier absent ou de mauvaise taille ; rien n''est écrit';
  END IF;

  SELECT jsonb_build_object('rip_section_id', t.rip_section_id, 'rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt)
    INTO v_c FROM public.__seo_r1_image_prompts t WHERE t.rip_pg_id = 402 AND t.rip_slot_id = 'HERO' FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'haut_r1_402 : ligne absente ; rien n''est écrit';
  END IF;
  IF v_c = v_apres THEN
    RAISE NOTICE 'haut_r1_402 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_c IS DISTINCT FROM v_avant THEN
    RAISE EXCEPTION 'haut_r1_402 : état inattendu ; rien n''est écrit';
  END IF;

  UPDATE public.__seo_r1_image_prompts t
     SET rip_section_id = r.rip_section_id, rip_image_url = r.rip_image_url, rip_alt_text = r.rip_alt_text, rip_caption = r.rip_caption, rip_aspect_ratio = r.rip_aspect_ratio, rip_credit = r.rip_credit, rip_ai_mention = r.rip_ai_mention, rip_status = r.rip_status, rip_selected = r.rip_selected, rip_prompt_text = r.rip_prompt_text, rip_neg_prompt = r.rip_neg_prompt
    FROM jsonb_populate_record(NULL::public.__seo_r1_image_prompts, v_apres) r
   WHERE t.rip_pg_id = 402 AND t.rip_slot_id = 'HERO';
  GET DIAGNOSTICS v_n = ROW_COUNT;
  IF v_n <> 1 THEN
    RAISE EXCEPTION 'haut_r1_402 : % ligne(s) touchée(s) ; rien n''est écrit', v_n;
  END IF;
  SELECT jsonb_build_object('rip_section_id', t.rip_section_id, 'rip_image_url', t.rip_image_url, 'rip_alt_text', t.rip_alt_text, 'rip_caption', t.rip_caption, 'rip_aspect_ratio', t.rip_aspect_ratio, 'rip_credit', t.rip_credit, 'rip_ai_mention', t.rip_ai_mention, 'rip_status', t.rip_status, 'rip_selected', t.rip_selected, 'rip_prompt_text', t.rip_prompt_text, 'rip_neg_prompt', t.rip_neg_prompt)
    INTO STRICT v_c FROM public.__seo_r1_image_prompts t WHERE t.rip_pg_id = 402 AND t.rip_slot_id = 'HERO';
  IF v_c IS DISTINCT FROM v_apres THEN
    RAISE EXCEPTION 'haut_r1_402 : ligne relue différente ; rien n''est écrit';
  END IF;
END
$haut_r1_402$;
