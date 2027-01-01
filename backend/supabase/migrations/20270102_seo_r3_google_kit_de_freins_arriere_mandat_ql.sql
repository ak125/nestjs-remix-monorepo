-- =============================================================================
-- Migration : kit de freins arrière (gamme 3859), titre et description Google de la page conseils R3 (mandat QL)
-- Date      : 2027-01-01
-- Scope     : public.__seo_r3_keyword_plan, skp_id 73 : deux clés de skp_seo_brief.
--               Aucun DDL, aucun DELETE. Texte, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : mot des clients en tête, et une description qui dit seulement ce que la page contient.
-- ORDRE : seule, avant ou après les autres migrations du mandat. Retirable seule.
-- GARDE : valeurs de départ exactes. Déjà corrigées : rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_google_kit_de_freins_arriere_mandat_ql.down.sql, à la main.

DO $ql_google_r3_aller$
DECLARE
  v_brief jsonb;
  v_reste jsonb;
  v_rows  integer;
BEGIN
  SELECT p.skp_seo_brief, to_jsonb(p) - 'skp_seo_brief' INTO v_brief, v_reste
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 73 AND p.skp_pg_id = 3859 FOR UPDATE;
  IF v_brief IS NULL OR jsonb_typeof(v_brief) <> 'object' THEN
    RAISE EXCEPTION 'mandat QL Google R3 kit_freins_arriere (aller) : ligne absente ou champ inattendu ; rien n''est écrit';
  END IF;
  IF v_brief->>'meta_title' IS NOT DISTINCT FROM 'Kit de frein arrière : quand et comment le changer'
     AND v_brief->>'meta_description' IS NOT DISTINCT FROM 'Kit de frein arrière à tambour : où il se trouve, signes d''usure, contenu de la boîte, étapes du changement, purge et contrôles avant de rouler.' THEN
    RAISE NOTICE 'mandat QL Google R3 kit_freins_arriere (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF NOT (v_brief->>'meta_title' IS NOT DISTINCT FROM 'Kit de freins arrière : symptômes et remplacement'
     AND v_brief->>'meta_description' IS NOT DISTINCT FROM 'Frein à main qui lâche, freinage bruyant, fuite à l''arrière ? Comment remplacer votre kit de freins arrière : étapes, pièces et erreurs à éviter.') THEN
    RAISE EXCEPTION 'mandat QL Google R3 kit_freins_arriere (aller) : textes de départ inattendus ; rien n''est écrit';
  END IF;

  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Kit de frein arrière : quand et comment le changer'::text,
           'meta_description', 'Kit de frein arrière à tambour : où il se trouve, signes d''usure, contenu de la boîte, étapes du changement, purge et contrôles avant de rouler.'::text)
   WHERE p.skp_id = 73 AND p.skp_pg_id = 3859;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QL Google R3 kit_freins_arriere (aller) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 73 AND p.skp_pg_id = 3859
     AND p.skp_seo_brief->>'meta_title' IS NOT DISTINCT FROM 'Kit de frein arrière : quand et comment le changer'
     AND p.skp_seo_brief->>'meta_description' IS NOT DISTINCT FROM 'Kit de frein arrière à tambour : où il se trouve, signes d''usure, contenu de la boîte, étapes du changement, purge et contrôles avant de rouler.'
     AND p.skp_seo_brief - 'meta_title' - 'meta_description' = v_brief - 'meta_title' - 'meta_description'
     AND to_jsonb(p) - 'skp_seo_brief' = v_reste) THEN
    RAISE EXCEPTION 'mandat QL Google R3 kit_freins_arriere (aller) : texte relu différent, ou autre valeur changée';
  END IF;
END
$ql_google_r3_aller$;
