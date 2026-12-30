-- =============================================================================
-- Retour arrière : 20261227_seo_r1_courroie_d_accessoire_texte_corrige_mandat_pj.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat PJ ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $pj_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['455a3e20eed2d025bc3f6c2a6563cae3'];
  c_apres   constant text := 'd573f5d88480e54f516c7f31868f3ca8';
  c_guide_avant constant text := 'b88e6511b989b12d08f8e077fb68c050';
  c_guide_apres constant text := '61317118fd600e4096aedb7da2121d03';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '7' AND g.sg_pg_id = '10' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '10' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PJ courroie_accessoire R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pj_txt$<h2>Courroie d'accessoire : le lien vital entre moteur et équipements</h2>
<p>La courroie d'accessoire (aussi appelée courroie poly-V ou courroie serpentine) entraîne les accessoires essentiels du moteur : alternateur, pompe de direction assistée, compresseur de climatisation et pompe à eau (sur certains modèles). Cette courroie en caoutchouc nervuré transmet la rotation du vilebrequin à chaque accessoire via un circuit de galets tendeurs et enrouleurs.</p>
<p>Une courroie d'accessoire en mauvais état peut lâcher sans prévenir, entraînant la <strong>perte immédiate</strong> de la direction assistée, de la charge batterie et de la climatisation. Sur les véhicules où elle entraîne aussi la pompe à eau, sa rupture provoque une surchauffe moteur en quelques minutes.</p>

<h2>Courroie d'accessoire : trouvez la référence compatible</h2>
<p>La courroie d'accessoire varie selon la motorisation, le nombre d'accessoires entraînés et la présence ou non de climatisation. Un même modèle de véhicule peut utiliser des courroies de longueurs et de nombre de nervures différents.</p>
<ul>
<li><strong>Sélecteur véhicule</strong> : entrez marque → modèle → motorisation pour afficher les références compatibles</li>
<li><strong>Nombre de nervures</strong> : 4PK, 5PK, 6PK ou 7PK — compter les nervures sur la courroie d'origine</li>
<li><strong>Longueur</strong> : indiquée en mm après le code PK (ex: 6PK1570 = 6 nervures, 1570 mm)</li>
<li><strong>Avec ou sans climatisation</strong> : le circuit change selon l'équipement du véhicule</li>
</ul>

<h2>Marques de courroie d'accessoire : Gates, Dayco, Contitech</h2>
<ul>
<li><strong>Marques en vente</strong> : Gates, Dayco et Contitech.</li>
</ul>
<p>Privilégiez les courroies en <strong>EPDM</strong> (élastomère moderne) plutôt qu'en CR (néoprène ancien) : l'EPDM résiste mieux aux hautes températures et dure plus longtemps sans craquelure visible avant rupture.</p>

<h2>Courroie d'accessoire : ce qui fait varier le prix</h2>
<p>Le prix varie principalement selon la longueur, le nombre de nervures et la marque :</p>
<ul>
<li><strong>Courroie seule standard</strong> — courroie poly-V simple</li>
<li><strong>Courroie longue multi-accessoires</strong> — circuit complet avec climatisation</li>
<li><strong>Kit courroie + galets</strong> — remplacement complet recommandé (courroie + galet tendeur + galet enrouleur)</li>
</ul>
<p>Le remplacement du <strong>kit complet</strong> (courroie + galets) est fortement recommandé : un galet tendeur usé détruit une courroie neuve en quelques milliers de kilomètres.</p>

<h2>Quand remplacer la courroie d'accessoire ?</h2>
<p>La courroie d'accessoire a une durée de vie de <strong>60 000 à 120 000 km</strong> selon le constructeur et les conditions d'utilisation. Les courroies modernes en EPDM ne montrent souvent aucun signe visuel d'usure avant de lâcher — d'où l'importance du remplacement préventif.</p>
<ul>
<li>Contrôle visuel à chaque révision : craquelures, effilochage, traces de brillance</li>
<li>Sifflement au démarrage ou par temps humide → courroie qui patine (usée ou mal tendue)</li>
<li>Perte de direction assistée intermittente → la courroie glisse sur la poulie</li>
<li>En cas de doute, remplacer la courroie</li>
</ul>

<h2>Commander votre courroie d'accessoire</h2>
<p>Sélectionnez votre véhicule pour accéder aux courroies d'accessoire compatibles. <strong>Expédié sous 24-48h</strong>.</p>
<p>Pensez à vérifier les pièces liées lors de votre intervention :</p>
<ul>
<li><a href="/pieces/galet-tendeur-de-courroie-d-accessoire">Galet tendeur de courroie d'accessoire</a> — à remplacer avec la courroie</li>
<li><a href="/pieces/galet-enrouleur-de-courroie-d-accessoire">Galet enrouleur</a> — vérifier l'état au remplacement</li>
<li><a href="/reference-auto/courroie-d-accessoire">Fiche technique courroie d'accessoire</a></li>
</ul>

<h2>Questions fréquentes sur la courroie d'accessoire</h2>
<details><summary>Courroie d'accessoire et courroie de distribution : quelle différence ?</summary>
<p>La courroie d'accessoire entraîne les accessoires (alternateur, clim, direction). La courroie de distribution synchronise les soupapes avec les pistons. Elles sont distinctes, avec des circuits et des intervalles de remplacement différents. La rupture de la courroie de distribution casse le moteur ; celle de l'accessoire immobilise les équipements.</p>
</details>
<details><summary>Peut-on rouler sans courroie d'accessoire ?</summary>
<p>Techniquement oui sur quelques kilomètres, mais sans direction assistée, sans recharge batterie et sans climatisation. Si la courroie entraîne aussi la pompe à eau, le moteur surchauffe en 5-10 minutes. En pratique : à éviter absolument.</p>
</details>
<details><summary>Faut-il remplacer les galets avec la courroie ?</summary>
<p>Oui, fortement recommandé. Un galet tendeur fatigué provoque un patinage ou une sur-tension qui détruit la courroie neuve prématurément.</p>
</details>
<details><summary>Courroie d'accessoire qui siffle : que faire ?</summary>
<p>Un sifflement au démarrage ou par temps humide indique un patinage. Causes possibles : courroie usée, galet tendeur défaillant, poulie d'accessoire désalignée. Faire vérifier rapidement : le sifflement précède souvent la rupture.</p>
</details>$pj_txt$,
    sg_title = 'Courroie d''accessoire : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Courroie d''accessoire : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Courroie d''accessoire : prix, marques et compatibilité | AutoMecanik',
    sg_descrip_draft = 'Courroie d''accessoire. Gates, Dayco. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '7' AND g.sg_pg_id = '10';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Courroie d''accessoire au meilleur prix',
    r1s_safe_table_rows = $pj_txt$[{"element": "Compatibilité Courroie d'accessoire avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Gates et Continental/Contitech en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : courroie-de-distribution et kit-de-distribution (usure souvent simultanée)"}]$pj_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pj_txt$[{"a": "Quelques kilomètres seulement. Sans alternateur, la batterie se vide. Sans pompe de direction, le volant devient", "q": "Peut-on rouler sans courroie d'accessoire ?"}, {"a": "Visuellement : craquelures, effilochage, brillance (glaçage). Au son : sifflement au démarrage ou quand vous", "q": "Comment savoir si elle est usée ?"}, {"a": "Recommandé si plus de 100 000 km ou si bruit de roulement. Le galet coûte peu et peut bloquer la courroie s'il", "q": "Faut-il changer le galet tendeur ?"}, {"a": "Mettre du produit \"anti-sifflement\" au lieu de changer la courroie. Trop ou pas assez tendre. Oublier de vérifier", "q": "Quelles sont les erreurs fréquentes à éviter ?"}, {"a": "Sifflement → courroie usée ou mal tendue. Témoin batterie → courroie cassée ou alternateur. Direction dure soudaine", "q": "Comment faire un diagnostic rapide ?"}]$pj_txt$::jsonb,
    r1s_micro_seo_block = $pj_txt$<p>Le Courroie d'accessoire entraîne les accessoires moteur. Pièce essentielle du système, son fonctionnement implique : entrainer, transmettre.</p>
<p>Critères de sélection : Marque de votre véhicule ; Modele de votre véhicule ; Annee de votre véhicule.</p>
<p>À distinguer de : piece-voisine-meme-système (Verifier la référence exacte et la position de montage. Les pieces du meme système se ressemblent mais ne sont pas interchangeables.).</p>
<p>Équipementiers reconnus pour cette gamme : Gates, Continental/Contitech.</p>
<p>Cas d'usage typiques justifiant un remplacement : Sifflement au demarrage ou a l'accélération ; Courroie fissuree ou effilochee visible ; Voyant batterie allume alternateur non entraine. Identifiez le Courroie d'accessoire adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$pj_txt$,
    r1s_arg1_title = 'Compatibilite verifiee',
    r1s_arg1_content = 'Selection guidee par vehicule et références techniques.',
    r1s_arg2_title = 'Priorite securite',
    r1s_arg2_content = 'Un remplacement à temps limite les risques de panne secondaire.',
    r1s_arg3_title = 'Decision rapide',
    r1s_arg3_content = 'Le guide structure les controles avant commande.',
    r1s_arg4_title = 'Montage maitrise',
    r1s_arg4_content = 'La verification des pieces associees reduit les retours atelier.'
   WHERE s.r1s_pg_id = '10';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '7' AND g.sg_pg_id = '10' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '10' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '7' AND g.sg_pg_id = '10')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '10') THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire R1 (retour) : une autre colonne a changé';
  END IF;
END
$pj_r1_retour$;
