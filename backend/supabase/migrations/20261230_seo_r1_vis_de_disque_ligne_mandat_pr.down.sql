-- =============================================================================
-- Retour arrière : 20261230_seo_r1_vis_de_disque_ligne_mandat_pr.sql
--             À la main, jamais automatique. Retire la seule ligne ajoutée (sg_id 107, gamme 54),
--             et seulement si tous ses champs sont encore les nôtres. Sinon : erreur, rien n'est retiré.
-- =============================================================================

DO $pr_54_retour$
DECLARE
  c_avant constant text := '7854c9512193ff662b4074082a12c0d4';
  v_texte text;
  v_rows  integer;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_id, chr(2)) || chr(1) || coalesce(g.sg_pg_id, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_keywords, chr(2)) || chr(1) || coalesce(g.sg_h1, chr(2)) || chr(1) || coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2)) || chr(1) || coalesce(g.sg_content_draft, chr(2)) || chr(1) || coalesce(g.sg_draft_source, chr(2)) || chr(1) || coalesce(g.sg_draft_llm_model, chr(2)) || chr(1) || coalesce(g.sg_draft_updated_at::text, chr(2))) INTO v_texte
    FROM public.__seo_gamme g WHERE g.sg_id = '107' AND g.sg_pg_id = '54' FOR UPDATE;

  IF NOT FOUND THEN
    RAISE NOTICE 'mandat PR vis_de_disque R1 (retour) : ligne absente, rien à retirer';
    RETURN;
  END IF;
  IF v_texte <> c_avant THEN
    RAISE EXCEPTION 'mandat PR vis_de_disque R1 (retour) : la ligne a changé depuis (%) ; rien n''est retiré', v_texte;
  END IF;

  DELETE FROM public.__seo_gamme g WHERE g.sg_id = '107' AND g.sg_pg_id = '54';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PR vis_de_disque R1 (retour) : % ligne(s) retirée(s) au lieu de 1', v_rows;
  END IF;
END
$pr_54_retour$;
