-- =============================================================================
-- Retour arrière : 20261227_seo_r1_thermostat_texte_corrige_mandat_pd.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat PD ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $pd_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['8c1bd9877f66941450b77fd5c730ded7'];
  c_apres   constant text := '5ff84009bc75d267b5fb1808557696c3';
  c_guide_avant constant text := '15e380972ad62d58c5ba1965c6218670';
  c_guide_apres constant text := 'e417a6ece5eed0d85a921cf9f821562a';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '46' AND g.sg_pg_id = '316' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '316' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PD thermostat R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PD thermostat R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pd_txt$<h2>Thermostat : le régulateur de température du moteur</h2>
<p>Le thermostat régule la température du liquide de refroidissement en contrôlant son passage vers le radiateur. Fermé à froid, il permet au moteur de monter en température rapidement. Ouvert à chaud (85-95°C), il envoie le liquide vers le radiateur pour éviter la surchauffe. C'est une <strong>vanne thermostatique</strong> mécanique (à capsule de cire) ou électronique (pilotée par le calculateur moteur).</p>
<p>Un thermostat bloqué fermé provoque une <strong>surchauffe moteur</strong>. Bloqué ouvert, le moteur reste froid, consomme plus et chauffe mal l'habitacle. Dans les deux cas, le remplacement est nécessaire.</p>

<h2>Thermostat : trouvez la référence compatible</h2>
<ul>
<li><strong>Sélecteur véhicule</strong> : le thermostat est spécifique au moteur (température d'ouverture, diamètre, raccordement)</li>
<li><strong>Température d'ouverture</strong> : 82°C, 87°C ou 92°C selon le moteur — respecter la valeur d'origine</li>
<li><strong>Avec ou sans boîtier</strong> : certains thermostats sont vendus avec le boîtier (calorstat), d'autres seuls</li>
</ul>

<h2>Marques de thermostat : Gates, NRF, Febi</h2>
<ul>
<li><strong>Marques en vente</strong> : Gates, NRF et Febi.</li>
</ul>

<h2>Thermostat : avec ou sans boîtier</h2>
<ul>
<li><strong>Thermostat simple (capsule)</strong> — vendu seul</li>
<li><strong>Thermostat avec boîtier (calorstat)</strong> — ensemble complet, remplacement plus simple</li>
</ul>
<p>Pensez à <strong>vidanger et purger</strong> le circuit de refroidissement après le remplacement.</p>

<h2>Quand remplacer le thermostat ?</h2>
<ul>
<li>Aiguille de température qui monte trop haut (thermostat bloqué fermé) → surchauffe</li>
<li>Moteur qui ne monte jamais en température (thermostat bloqué ouvert) → surconsommation, chauffage faible</li>
<li>Lors du remplacement de la pompe à eau ou du radiateur</li>
<li>Pas d'intervalle fixe — durée de vie 100 000 à 200 000 km en moyenne</li>
</ul>

<h2>Commander votre thermostat</h2>
<p>Sélectionnez votre véhicule pour les thermostats compatibles. <strong>Expédié sous 24-48h</strong>.</p>
<ul>
<li><a href="/pieces/pompe-a-eau">Pompe à eau</a> — souvent remplacée en même temps</li>
<li><a href="/pieces/durite-de-refroidissement">Durite de refroidissement</a> — vérifier les raccords</li>
<li><a href="/pieces/radiateur-de-refroidissement">Radiateur</a> — à contrôler si surchauffe récurrente</li>
<li><a href="/reference-auto/thermostat">Fiche technique thermostat</a></li>
</ul>

<h2>Questions fréquentes sur le thermostat</h2>
<details><summary>Comment savoir si le thermostat est bloqué ?</summary>
<p>Moteur chaud après 10 min de conduite : touchez la durite supérieure du radiateur. Si elle est froide → thermostat bloqué fermé (le liquide ne circule pas vers le radiateur). Si le moteur ne monte jamais à 90°C et que le chauffage est tiède → thermostat bloqué ouvert.</p>
</details>
<details><summary>Thermostat mécanique ou électronique ?</summary>
<p>Les véhicules récents (après 2010) utilisent souvent un thermostat piloté par le calculateur moteur pour optimiser la température selon les conditions. Ne pas remplacer un thermostat électronique par un mécanique et inversement. Vérifiez le type d'origine.</p>
</details>$pd_txt$,
    sg_title = 'Thermostat : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Thermostat : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Thermostat : prix, marques et compatibilité | AutoMecanik',
    sg_descrip_draft = 'Thermostat. Gates. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '46' AND g.sg_pg_id = '316';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PD thermostat R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Thermostat au meilleur prix',
    r1s_safe_table_rows = $pd_txt$[{"element": "Compatibilité Thermostat avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Wahler et Behr (Mahle) en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : radiateur-de-refroidissement et pompe-a-eau (usure souvent simultanée)"}]$pd_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pd_txt$[{"a": "Les thermostats OES (Wahler, Behr, Gates) garantissent une température d'ouverture précise. Les adaptables peuvent", "q": "Thermostat OE ou adaptable ?"}, {"a": "Surchauffe rapide (bloqué fermé), moteur qui ne chauffe pas (bloqué ouvert), chauffage froid, surconsommation", "q": "Comment savoir si mon thermostat est HS ?"}, {"a": "Remplacement préventif conseillé à 100 000 km. Changez-le systématiquement lors d'une intervention sur le circuit", "q": "Tous les combien changer le thermostat ?"}, {"a": "Oui, opération accessible sur la plupart des véhicules. Vidange partielle, dépose du boîtier, remplacement du", "q": "Peut-on changer le thermostat soi-même ?"}, {"a": "Ne pas oublier le joint de boîtier. Respecter le sens de montage (pointeau vers le moteur). Bien purger le circuit", "q": "Quelle erreur éviter avec le thermostat ?"}]$pd_txt$::jsonb,
    r1s_micro_seo_block = $pd_txt$<p>Le Thermostat reguler le flux de liquide de refroidissement selon la temperature moteur. Pièce essentielle du système, son fonctionnement implique : reguler, ouvrir, fermer.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Wahler, Behr (Mahle), Gates.</p>
<p>Cas d'usage typiques justifiant un remplacement : Aiguille de temperature dans le rouge rapidement ; Moteur qui ne chauffe jamais aiguille basse ; Sifflement ou vapeur s echappant du capot. Identifiez le Thermostat adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$pd_txt$,
    r1s_arg1_title = 'Compatibilite verifiee',
    r1s_arg1_content = 'Selection guidee par vehicule et références techniques.',
    r1s_arg2_title = 'Priorite securite',
    r1s_arg2_content = 'Un remplacement à temps limite les risques de panne secondaire.',
    r1s_arg3_title = 'Decision rapide',
    r1s_arg3_content = 'Le guide structure les controles avant commande.',
    r1s_arg4_title = 'Montage maitrise',
    r1s_arg4_content = 'La verification des pieces associees reduit les retours atelier.'
   WHERE s.r1s_pg_id = '316';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PD thermostat R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '46' AND g.sg_pg_id = '316' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '316' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PD thermostat R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '46' AND g.sg_pg_id = '316')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '316') THEN
    RAISE EXCEPTION 'mandat PD thermostat R1 (retour) : une autre colonne a changé';
  END IF;
END
$pd_r1_retour$;
