-- =============================================================================
-- Retour arrière : 20261227_seo_r1_pulseur_d_air_d_habitacle_texte_corrige_mandat_pe.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte servi avant ce mandat, mêmes gardes que l'aller.
-- =============================================================================

DO $pe_r1_retour$
DECLARE
  c_avant constant text := '76426464d28ac68aca305fba9bedc4d4';
  c_apres constant text := '507764089ba6a40b0b1d7031e3c1bb1c';
  v_texte text;
  v_rows  integer;
  v_reste jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669' FOR UPDATE;

  IF v_texte = c_apres THEN
    RAISE NOTICE 'mandat PE pulseur_air R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant THEN
    RAISE EXCEPTION 'mandat PE pulseur_air R1 (retour) : texte (%) inattendu ; rien n''est écrit', v_texte;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pe_txt$<h2>Pulseur d'air : ventilateur de chauffage et climatisation habitacle</h2>
<p>Le pulseur d'air (ventilateur d'habitacle) souffle l'air à travers le radiateur de chauffage ou l'évaporateur de climatisation. Il NE refroidit PAS le moteur. Généralement accessible derrière la boîte à gants côté passager.</p>
<h2>Comment choisir</h2>
<p>Vérifiez : avec ou sans cage d'écureuil (turbine), tension 12V, sens de rotation. Marques OES : <strong>Valeo, Behr/Mahle, Denso</strong>. Standard : NRF, Nissens. Budget : 50 à 200 EUR. <strong>Tester la résistance de pulseur (5-15 EUR) avant de remplacer le moteur complet.</strong></p>
<h2>Quand le remplacer</h2>
<p>Signes : aucune ventilation (moteur HS), certaines vitesses manquantes (= résistance, pas pulseur), bruit de grincement, fusible qui grille, odeur de brûlé.</p>
<h2>Erreurs à éviter</h2>
<p>Tester fusible + résistance avant tout. Remplacer le filtre d'habitacle en même temps. Ne pas forcer la turbine à l'extraction. Nettoyer le boîtier (feuilles/débris).</p>$pe_txt$,
    sg_title = 'Pulseur d''air habitacle : Valeo, Behr, Denso | AutoMecanik',
    sg_descrip = NULL,
    sg_title_draft = NULL,
    sg_descrip_draft = NULL
   WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PE pulseur_air R1 (retour) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres) THEN
    RAISE EXCEPTION 'mandat PE pulseur_air R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-2669' AND g.sg_pg_id = '2669') THEN
    RAISE EXCEPTION 'mandat PE pulseur_air R1 (retour) : une autre colonne a changé';
  END IF;
END
$pe_r1_retour$;
