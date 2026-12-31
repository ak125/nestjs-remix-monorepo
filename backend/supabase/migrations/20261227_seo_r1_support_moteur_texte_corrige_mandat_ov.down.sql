-- =============================================================================
-- Retour arrière : 20261227_seo_r1_support_moteur_texte_corrige_mandat_ov.sql
--              À la main, jamais automatique.
-- =============================================================================
-- Remet le texte et le guide servis avant ce mandat.
-- GARDE : seulement si le texte et le guide sont ceux du mandat OV ; sinon erreur, rien n'est écrit.
-- =============================================================================

DO $ov_r1_retour$
DECLARE
  c_avant   constant text[] := ARRAY['e965233111253140f764a6bffc5313ba'];
  c_apres   constant text := 'af49eadbd4e1d631cd2caee16918e546';
  c_guide_avant constant text := '9fbe8370d4002607049ce9c570fdf4fd';
  c_guide_apres constant text := '6630b3a89024029e0a13faaf771ddc6a';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '30' AND g.sg_pg_id = '247' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '247' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OV support_moteur R1 (retour) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OV support_moteur R1 (retour) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ov_txt$<h2>Support moteur : le rôle clé d'une pièce invisible</h2>
<p>Le support moteur fixe et isole le bloc moteur du châssis de votre véhicule. Composé d'un ensemble métal-caoutchouc (ou métal-hydraulique sur les motorisations puissantes), il absorbe les vibrations générées par le moteur en fonctionnement et empêche leur transmission à l'habitacle. Sans support moteur en bon état, les vibrations se propagent au volant, au tableau de bord et aux pédales, dégradant le confort de conduite et accélérant l'usure des composants voisins.</p>
<p>Un véhicule comporte généralement <strong>3 à 4 supports moteur</strong> : avant droit, avant gauche, arrière (ou inférieur) et parfois une biellette de reprise de couple. Chaque support a une référence spécifique — il est impératif d'identifier la <strong>position exacte</strong> avant de commander.</p>

<h2>Support moteur : trouvez la référence compatible avec votre véhicule</h2>
<p>La compatibilité est le critère numéro un pour un support moteur. Un même modèle de voiture peut utiliser des supports différents selon la motorisation (essence, diesel, hybride), la puissance et la boîte de vitesses. Un support incompatible ne pourra pas être monté ou provoquera des vibrations anormales.</p>
<ul>
<li><strong>Sélecteur véhicule</strong> : entrez marque → modèle → motorisation pour afficher uniquement les références compatibles</li>
<li><strong>Référence OE</strong> : vérifiez la référence d'origine sur la pièce démontée ou dans le catalogue constructeur</li>
<li><strong>Position</strong> : avant droit, avant gauche, arrière ou biellette — chaque position a sa propre référence</li>
<li><strong>Dureté</strong> : choisissez un support de dureté équivalente à l'OE (trop souple = vibrations résiduelles, trop dur = bruits de caisse)</li>
</ul>
<p>Notre sélecteur affiche uniquement les supports moteur qui correspondent à votre véhicule exact.</p>

<h2>Marques de support moteur : Corteco, Febi, Hutchinson</h2>
<ul>
<li><strong>Marques en vente</strong> : Corteco, Febi et Hutchinson.</li>
</ul>
<p>Les supports hydrauliques, courants sur les moteurs diesel et turbo, demandent une calibration précise.</p>

<h2>Support moteur : ce qui fait varier le prix</h2>
<p>Le prix d'un support moteur varie selon le type de technologie, la marque et le véhicule.</p>
<ul>
<li><strong>Support caoutchouc classique</strong> — standard sur petits moteurs essence, remplacement facile</li>
<li><strong>Support hydraulique</strong> — monté sur moteurs diesel et puissants, meilleure absorption des vibrations</li>
<li><strong>Biellette de reprise de couple</strong> — souvent oubliée au diagnostic, limite le basculement du moteur en accélération</li>
</ul>
<p>Le remplacement par paire (même côté moteur/boîte) est recommandé pour un résultat optimal.</p>

<h2>Types de support moteur : hydraulique, caoutchouc et biellette</h2>
<p>Trois types principaux de supports moteur coexistent sur le parc automobile actuel :</p>
<ul>
<li><strong>Support caoutchouc (silent-bloc)</strong> : bloc de caoutchouc vulcanisé entre deux pièces métalliques. Monté d'origine sur les petits moteurs essence. Se reconnaît visuellement par le caoutchouc apparent.</li>
<li><strong>Support hydraulique (hydrolager)</strong> : contient un liquide hydraulique qui amortit les vibrations basse fréquence. Plus lourd, corps métallique fermé. Monté sur les moteurs diesel et les blocs de forte cylindrée. Ne se répare pas : remplacement complet obligatoire en cas de fuite.</li>
<li><strong>Biellette de reprise de couple</strong> : barre avec silent-blocs aux deux extrémités, fixée entre le moteur et le berceau. Limite le basculement du groupe motopropulseur en accélération et décélération. Souvent oubliée lors du diagnostic vibratoire.</li>
</ul>
<p><strong>Attention à ne pas confondre</strong> : le support moteur fixe le moteur au châssis, tandis que le <a href="/pieces/support-de-boite-vitesse-249.html">support de boîte de vitesses</a> fixe la boîte. Les deux pièces ont des positions et des références différentes. De même, le silent-bloc est le composant interne du support — pas l'ensemble complet.</p>

<h2>Commander votre support moteur</h2>
<p>Sélectionnez votre véhicule pour accéder aux supports moteur compatibles, <strong>expédiés sous 24-48h</strong>. Vous pouvez comparer les marques et les prix avant de valider votre commande.</p>
<p>Pour les professionnels, des conditions spécifiques s'appliquent sur les volumes : <strong>contactez notre service pro</strong> pour un devis personnalisé.</p>
<p>Pensez également à vérifier les pièces associées lors de votre intervention :</p>
<ul>
<li><a href="/pieces/support-de-boite-vitesse-249.html">Support de boîte de vitesses</a> — dans la même famille, à contrôler en même temps</li>
<li><a href="/reference-auto/support-moteur">Fiche technique support moteur</a> — référence encyclopédique</li>
</ul>

<h2>Questions fréquentes sur le support moteur</h2>
<details><summary>Support moteur OE, OES ou adaptable : lequel choisir ?</summary>
<p>Corteco, Febi et Hutchinson sont en vente dans cette gamme. Pour les supports hydrauliques (diesel, turbo), la calibration est critique : vérifiez la référence d'origine avant de commander.</p>
</details>
<details><summary>Comment savoir si mon support moteur est usé ?</summary>
<p>Vibrations excessives au ralenti, bruits sourds en accélération, à-coups au passage des vitesses, moteur qui bouge visiblement à l'ouverture du capot. Vérifiez aussi visuellement : caoutchouc fissuré, affaissé ou taché d'huile (fuite hydraulique).</p>
</details>
<details><summary>Faut-il remplacer tous les supports moteur en même temps ?</summary>
<p>Pas obligatoirement, mais recommandé de remplacer par paire (moteur + boîte du même côté). Si un support est usé à 120 000 km, les autres sont probablement dans le même état. La biellette de reprise de couple est souvent oubliée : vérifiez-la systématiquement.</p>
</details>
<details><summary>Peut-on rouler avec un support moteur cassé ?</summary>
<p>Un support fissuré ou affaissé n'immobilise pas le véhicule, mais provoque des vibrations, des bruits et une usure accélérée des pièces voisines (arbre de transmission, durites, faisceau électrique). À remplacer dans les meilleurs délais pour éviter des dégâts secondaires.</p>
</details>$ov_txt$,
    sg_title = 'Support moteur : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Support moteur : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Support moteur : prix, marques et compatibilité | AutoMecanik',
    sg_descrip_draft = 'Support moteur. Febi. Sélectionnez votre véhicule pour voir les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '30' AND g.sg_pg_id = '247';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OV support_moteur R1 (retour) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Trouvez votre Support moteur au meilleur prix',
    r1s_safe_table_rows = $ov_txt$[{"element": "Compatibilité Support moteur avec votre véhicule", "howToCheck": "Sélectionner marque, modèle et motorisation pour obtenir la référence constructeur"}, {"element": "Équipementiers", "howToCheck": "Lemforder et Hutchinson en premium"}, {"element": "Pièces associées recommandées", "howToCheck": "Vérifier également : support-de-boite-vitesse et silent-bloc (usure souvent simultanée)"}, {"element": "Distinction avec support de boîte vitesse", "howToCheck": "Support moteur = fixe le moteur au châssis. Support de boîte = fixe la boîte de vitesses. Positions différentes, références non interchangeables."}]$ov_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $ov_txt$[{"a": "Les supports OES (Lemförder, Corteco, Hutchinson) sont de qualité équivalente à l'OE. adaptables (Febi, Meyle)", "q": "Support moteur OE, OES ou adaptable ?"}, {"a": "Vibrations excessives au ralenti, à-coups au démarrage ou passage de vitesses, bruit sourd en accélération, moteur", "q": "Comment savoir si mon support moteur est HS ?"}, {"a": "Pas de périodicité fixe. Durée de vie 100 000 à 200 000 km selon utilisation. À vérifier si vibrations anormales", "q": "Tous les combien changer les supports moteur ?"}, {"a": "Possible mais nécessite de soutenir le moteur avec un cric. Attention à ne pas endommager le carter. Prévoir 1", "q": "Peut-on changer un support moteur soi-même ?"}, {"a": "Ne pas serrer les vis moteur en charge. Serrer au couple moteur soulevé puis reposer. Vérifier l'alignement des", "q": "Quelle erreur éviter avec les supports moteur ?"}]$ov_txt$::jsonb,
    r1s_micro_seo_block = $ov_txt$<p>Le Support moteur fixe et isole le moteur du châssis. Pièce essentielle du système, son fonctionnement implique : supporter, isoler, fixer.</p>
<p>Critères de sélection : Identifier la position exacte du support (avant droit, avant gauche, arrière, inferieur) ; Verifier la référence OE sur la piece d'origine ou dans le catalogue constructeur ; Choisir un support de durete equivalente a l OE (trop souple = vibrations, trop dur = bruit).</p>
<p>À distinguer de : support-de-boite-vitesse (Support moteur = fixe le moteur au chassis. Support de boite = fixe la boite de vitesses. Positions differentes, références non interchangeables.), et de silent-bloc (Le silent-bloc est le composant caoutchouc/métal a l'interieur du support. Le support moteur est l'ensemble complet (silent-bloc + fixation).).</p>
<p>Équipementiers reconnus pour cette gamme : Lemforder, Hutchinson, Corteco.</p>
<p>Cas d'usage typiques justifiant un remplacement : Vibrations excessives ressenties volant habitacle ; Caoutchouc support visiblement fissure affaisse ; Bruit sourd ou claquement lors des accelerations. Identifiez le Support moteur adapté en filtrant par marque, modèle et motorisation pour garantir la compatibilité avec votre véhicule.</p>$ov_txt$,
    r1s_arg1_title = 'Compatibilité garantie',
    r1s_arg1_content = 'Sur notre site, vous sélectionnez votre véhicule (marque, modèle, motorisation). La pièce est 100 % compatible, sans erreur possible.',
    r1s_arg2_title = 'Qualité équivalente à l''origine',
    r1s_arg2_content = 'Nous proposons des marques reconnues, des pièces conformes aux normes constructeur, la même qualité que chez un concessionnaire.',
    r1s_arg3_title = 'Prix plus juste',
    r1s_arg3_content = 'Jusqu''à 40 % moins cher qu''en garage ou concession, sans compromis sur la fiabilité.',
    r1s_arg4_title = 'Changer les 3 ou 4 ensemble',
    r1s_arg4_content = 'Un véhicule possède généralement 3 à 4 supports moteur. Si l''un est usé, les autres le sont souvent aussi. Les remplacer ensemble évite de solliciter excessivement les supports neufs.'
   WHERE s.r1s_pg_id = '247';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OV support_moteur R1 (retour) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '30' AND g.sg_pg_id = '247' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '247' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OV support_moteur R1 (retour) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '30' AND g.sg_pg_id = '247')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '247') THEN
    RAISE EXCEPTION 'mandat OV support_moteur R1 (retour) : une autre colonne a changé';
  END IF;
END
$ov_r1_retour$;
