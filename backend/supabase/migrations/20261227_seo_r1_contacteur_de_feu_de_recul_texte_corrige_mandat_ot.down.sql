-- =============================================================================
-- Retour arrière : 20261227_seo_r1_contacteur_de_feu_de_recul_texte_corrige_mandat_ot.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OT ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $ot_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['7179be86b773338c91a5241c28c58b3d'];
  c_apres   constant text := 'e6d7ede9582b3dcf986cd81ab2f5f896';
  c_guide_avant constant text := 'e79e597f7479cd771575a9ae6d989f31';
  c_guide_apres constant text := '7518e90c5337167a82877c01b0e3c89b';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '85' AND g.sg_pg_id = '807' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '807' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OT contacteur_de_feux_stop R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OT contacteur_de_feux_stop R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ot_txt$<h2>Contacteur feu de recul : variantes et montages</h2>
<p>Selon votre véhicule, le montage se décline en plusieurs versions : dimensions, position et spécifications varient d'un véhicule à l'autre — <a href="/reference-auto/contacteur-de-feu-de-recul">en savoir plus sur contacteur feu de recul</a>.</p>

<h2>Pourquoi sélectionner votre véhicule ?</h2>
<ul>
<li>Un même modèle peut avoir plusieurs montages selon la motorisation et la finition</li>
<li>Une pièce incompatible ne pourra pas être montée ou ne fonctionnera pas correctement</li>
<li>Le sélecteur affiche uniquement les références compatibles</li>
</ul>

<h2>Trouvez votre véhicule rapidement</h2>
<p>Sélectionnez marque → modèle → motorisation. En cas de doute, le <strong>numéro VIN</strong> (case E) ou le <strong>CNIT</strong> (case D.2.1) de la carte grise permet d'identifier la motorisation.</p>
<p class="mt-3 text-sm"><a href="/blog-pieces-auto/guide-achat/contacteur-de-feu-de-recul">Guide d'achat contacteur feu de recul : comment choisir la bonne référence</a></p>
<p>🚨 <a href="/diagnostic-auto/bruit-contacteur-de-feu-de-recul">Bruit Contacteur feu de recul : causes et diagnostic</a></p>$ot_txt$,
    sg_title = 'Contacteur feu de recul : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Contacteur feu de recul : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = NULL,
    sg_descrip_draft = NULL
   WHERE g.sg_id = '85' AND g.sg_pg_id = '807';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OT contacteur_de_feux_stop R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Contacteur feu de recul au meilleur prix',
    r1s_safe_table_rows = $ot_txt$[{"element": "Compatibilité Contacteur feu de recul avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Osram et Philips en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : ampoule-feu-avant et ampoule-feu-arriere (usure souvent simultanée)"}]$ot_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $ot_txt$[{"a": "Les contacteurs OES (Hella, FAE) ou adaptables de qualité conviennent. Vérifiez le type de filetage et le connecteur.", "q": "Contacteur de feu de recul OE ou adaptable ?"}, {"a": "Feux de recul qui ne s'allument jamais, feux qui restent allumés en permanence, feux intermittents. Tester avec", "q": "Comment savoir si mon contacteur de recul est HS ?"}, {"a": "Pas de périodicité fixe. Durée de vie très variable. À remplacer si les feux de recul ne fonctionnent plus après", "q": "Tous les combien changer le contacteur de recul ?"}, {"a": "Oui, opération simple. Localiser le contacteur sur la boîte (fil électrique), débrancher, dévisser (attention", "q": "Peut-on changer le contacteur de recul soi-même ?"}, {"a": "Prévoir un joint neuf si fourni. Avoir un récipient pour l'huile qui peut couler. Serrer au couple pour éviter", "q": "Quelle erreur éviter avec le contacteur de recul ?"}]$ot_txt$::jsonb,
    r1s_micro_seo_block = $ot_txt$<p>Le Contacteur feu de recul active les feux de recul en marche arrière. Pièce essentielle du système, son fonctionnement implique : activer, signaler, commander.</p>
<p>Critères de sélection : Renseignez marque, modèle, type puis comparez références et dimensions. Validez ensuite les contraintes de compatibilite ; Verifier le type d ampoule (H1, H4, H7, LED, xenon) compatible avec le vehicule ; Respecter la puissance et le culot exact de l ampoule d origine ; Choisir des ampoules homologuees pour la circulation routiere.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Osram, Philips.</p>
<p>Cas d'usage typiques justifiant un remplacement : Feux recul allument plus marche ; Feux de recul toujours allumes moteur demarre ; Fuite huile visible niveau contacteur. Identifiez le Contacteur feu de recul adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$ot_txt$,
    r1s_arg1_title = 'Test au multimètre',
    r1s_arg1_content = 'Avant de changer le contacteur, testez-le au multimètre : vérifiez la continuité avec la marche arrière engagée. Si pas de continuité, le contacteur est HS.',
    r1s_arg2_title = 'Attention fuite d''huile',
    r1s_arg2_content = 'Le contacteur est vissé sur la boîte de vitesses. Au démontage, de l''huile peut couler. Prévoyez un récipient et vérifiez le niveau d''huile de boîte après l''opération.',
    r1s_arg3_title = 'Lien avec caméra de recul',
    r1s_arg3_content = 'Sur les véhicules équipés, la caméra de recul est souvent activée par le signal du contacteur. Un contacteur HS peut donc aussi désactiver la caméra.',
    r1s_arg4_title = 'Pièce simple mais essentielle',
    r1s_arg4_content = $ot_txt$Le contacteur de recul est souvent la cause des feux de recul inopérants. Avant de le remplacer, vérifiez l'ampoule et le fusible. Si OK, le contacteur est probablement en cause (usure des contacts internes).$ot_txt$
   WHERE s.r1s_pg_id = '807';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OT contacteur_de_feux_stop R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '85' AND g.sg_pg_id = '807' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '807' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OT contacteur_de_feux_stop R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '85' AND g.sg_pg_id = '807')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '807') THEN
    RAISE EXCEPTION 'mandat OT contacteur_de_feux_stop R1 (retour) : une autre colonne a changé';
  END IF;
END
$ot_r1_retour$;
