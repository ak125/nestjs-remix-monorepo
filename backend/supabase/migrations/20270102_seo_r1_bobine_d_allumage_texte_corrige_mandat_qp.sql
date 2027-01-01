-- =============================================================================
-- Migration : bobine d'allumage (gamme 689), texte servi de la page gamme R1 corrigé (mandat QP)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme, gamme 689, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 689, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : « au meilleur prix », marques citées, tension et durée sans deux sources,
--    mots anglais, liens sans numéro, réponses coupées, noms de code, mots sans accents.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat QP.
-- ORDRE : APRÈS le lot de sécurité, groupe 48, suite R1 (sg_content = 4a98d583). Avant lui, la garde arrête tout.
--    Indépendante de la R3, des textes Google et du grand titre.
-- GARDE : md5 des trois textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r1_bobine_d_allumage_texte_corrige_mandat_qp.down.sql, à la main.
-- =============================================================================

DO $qp_r1_aller$
DECLARE
  -- Un seul état de départ admis : celui du lot de sécurité, groupe 48, suite R1.
  c_avant   constant text[] := ARRAY['4d8a3eca0f1e7e3ab775375663f6988b'];
  c_apres   constant text := '607630ac276b94a9bc6787e2de02933f';
  c_guide_avant constant text := 'bff4c0e4e945203b7a69d3881e575f6c';
  c_guide_apres constant text := 'f7a64aba669a9fbabfb1d858c6994940';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '82' AND g.sg_pg_id = '689' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '689' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QP bobine_allumage R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qp_txt$<h2>Rôle</h2>
<p>La bobine d'allumage fournit aux bougies le courant à haute tension qui produit l'étincelle. Elle équipe les moteurs à essence. Certains l'appellent simplement « bobine moteur ».</p>
<p>Un moteur diesel n'en a pas besoin : le gazole s'y enflamme sans étincelle. Vérifiez donc le carburant de votre voiture avant de commander.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>La bonne bobine dépend du moteur. Deux bobines qui se ressemblent peuvent avoir un connecteur, une longueur ou une fixation différents.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Vérifiez ensuite la référence et le connecteur sur la fiche du produit.</li>
<li><strong>La date de fabrication</strong> : un même modèle change parfois de moteur au fil des ans. Votre voiture doit avoir été construite pendant la période indiquée sur le produit.</li>
<li><strong>Le type</strong> : bobine crayon, rampe ou bobine séparée. Gardez celui qui est monté sur votre moteur.</li>
<li><strong>Le connecteur</strong> : même forme et même nombre de broches que sur la bobine d'origine.</li>
<li><strong>La forme et la taille</strong> : le corps de la bobine, son embout et ses points de fixation doivent correspondre à l'ancienne pièce.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de bobines d'allumage</h2>
<p>Il existe trois grandes familles de bobines d'allumage. Moteur froid, contact coupé et clé retirée, ouvrez le capot et comparez avec ce que vous voyez, sans rien toucher.</p>
<ul>
<li><strong>La bobine crayon</strong> : longue et fine, elle se pose directement sur la bougie. Il y en a en général une par cylindre.</li>
<li><strong>La rampe de bobines</strong> : plusieurs bobines réunies dans un seul bloc, placé au-dessus des bougies. Elle se change d'une seule pièce.</li>
<li><strong>La bobine séparée, avec des fils de bougie</strong> : fixée dans le compartiment moteur, elle est reliée aux bougies par des fils. Les plus anciennes sont uniques et passent par un distributeur. D'autres alimentent les bougies deux par deux.</li>
</ul>

<h2>Combien de bobines d'allumage commander ?</h2>
<p>Comptez en général une bobine par cylindre avec des bobines crayon, et une seule pièce avec une rampe. Regardez aussi combien de bobines contient la boîte : la quantité est propre à chaque produit.</p>

<h2>Quel est le prix d'une bobine d'allumage ?</h2>
<p>Le prix d'une bobine d'allumage dépend du modèle de voiture, du type de bobine et de la marque. Une rampe réunit plusieurs bobines : ne comparez pas son prix avec celui d'une seule bobine crayon.</p>
<p>Choisissez votre véhicule pour voir les prix. Si vous en changez plusieurs, tenez compte de la quantité vendue dans chaque boîte.</p>

<h2>Les marques de bobines d'allumage</h2>
<p>Les marques proposées pour votre voiture s'affichent après le choix du véhicule. Comparez d'abord le type, le connecteur et la forme : une bobine d'une marque connue ne convient que si elle est prévue pour votre moteur.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>La panne</strong> : faites-la confirmer avant de commander. Une bougie, un fil ou un injecteur peut donner les mêmes ratés qu'une bobine. Avec des ratés, ne roulez pas : faites dépanner la voiture. Notre page <a href="/blog-pieces-auto/conseils/bobine-d-allumage">comment tester une bobine d'allumage</a> explique les contrôles.</li>
<li><strong>La haute tension</strong> : avant tout contrôle, arrêtez le moteur, coupez le contact, retirez la clé et débranchez la batterie selon la notice. Ne touchez ni à la bobine ni aux fils quand le moteur tourne ou que le contact est mis.</li>
<li><strong>Le moteur</strong> : attendez qu'il soit froid avant de toucher au cache. Les bobines sont souvent sous un cache, tout près de pièces brûlantes.</li>
<li><strong>La pièce reçue</strong> : posez-la à côté de l'ancienne avant le montage. Si le connecteur, la longueur ou la fixation diffère, ne la montez pas.</li>
</ul>

<h2>Commander vos bobines d'allumage</h2>
<p>Choisissez votre véhicule, puis comparez la référence, le type, le connecteur et la quantité. <strong>Expédié sous 24-48h</strong>. Le délai de livraison dépend ensuite du transporteur : voyez nos <a href="/legal/shipping">conditions de livraison</a>. Vous avez 14 jours pour nous retourner une pièce : les conditions sont dans nos <a href="/legal/cgv">conditions de vente</a>.</p>
<p>Ces pièces travaillent avec la bobine :</p>
<ul>
<li><a href="/pieces/bougie-d-allumage-686.html">Bougie d'allumage</a> : elle reçoit le courant de la bobine et produit l'étincelle.</li>
<li><a href="/pieces/faisceau-d-allumage-685.html">Faisceau d'allumage</a> : ce sont les fils qui relient la bobine aux bougies, quand le moteur en a.</li>
<li><a href="/pieces/joint-de-cache-culbuteurs-321.html">Joint de cache-culbuteurs</a> : s'il fuit, l'huile peut couler dans le puits de bougie et abîmer la bobine. En cas de fuite, ne redémarrez pas et faites dépanner la voiture.</li>
</ul>

<h2>Questions fréquentes sur les bobines d'allumage</h2>
<h3>Bobine crayon ou bobine d'allumage : quelle différence ?</h3>
<p>Aucune différence de fonction : la bobine crayon est une bobine d'allumage de forme allongée. Elle est posée directement sur la bougie, sans fil entre les deux.</p>
<h3>Faut-il acheter toutes les bobines d'un coup ?</h3>
<p>Non, sauf avec une rampe, qui réunit plusieurs bobines dans un seul bloc. Les bobines crayon peuvent s'acheter une par une. Prendre le jeu complet se discute quand elles ont toutes déjà beaucoup roulé.</p>
<h3>Une bobine d'allumage peut-elle aller sur plusieurs moteurs ?</h3>
<p>Oui, une même référence peut convenir à plusieurs moteurs, mais pas à tous. Fiez-vous à la liste des véhicules indiquée sur le produit, pas à la ressemblance.</p>
$qp_txt$,
    sg_title = 'Bobine d''allumage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Bobine d''allumage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '82' AND g.sg_pg_id = '689';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Sélectionnez votre véhicule, puis vérifiez la référence et le connecteur avant de commander.',
    r1s_safe_table_rows = $qp_txt$[{"element": "Carburant", "howToCheck": "Vérifiez que votre voiture roule à l'essence. Un moteur diesel n'a pas de bobine d'allumage."}, {"element": "Date de fabrication", "howToCheck": "Votre voiture doit avoir été construite pendant la période indiquée sur le produit."}, {"element": "Type de bobine", "howToCheck": "Crayon, rampe ou bobine séparée : gardez le type monté sur votre moteur."}, {"element": "Connecteur et forme", "howToCheck": "Même forme de connecteur, même nombre de broches, même longueur et même fixation que l'ancienne bobine."}, {"element": "Quantité", "howToCheck": "En général, une par cylindre avec des bobines crayon, et une seule pièce avec une rampe."}, {"element": "Pièce voisine", "howToCheck": "Faites contrôler les bougies, et les fils s'il y en a, avant de commander une bobine. Avec des ratés, ne roulez pas : faites dépanner la voiture."}]$qp_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $qp_txt$[{"a": "Pas toujours. Une vieille bougie fatigue la bobine : faites contrôler les deux. Avec des ratés, ne roulez pas : faites dépanner la voiture. Si elles sont à changer, prenez les deux pièces ensemble.", "q": "Faut-il commander des bougies avec la bobine ?"}, {"a": "Partez du véhicule : marque, modèle, année et motorisation exacte. Comparez ensuite le type, le connecteur, la longueur et la fixation avec la bobine d'origine.", "q": "Comment trouver la bonne bobine d'allumage ?"}, {"a": "Faites contrôler la bobine, la bougie et le fil en atelier avant de commander. Un code de raté est un indice : il ne prouve pas que la bobine est en panne. Avec des ratés, ne roulez pas : faites dépanner la voiture.", "q": "Comment être sûr que la bobine est la pièce à changer ?"}, {"a": "Seulement si vous êtes qualifié pour intervenir sur l'allumage électronique, si la bobine est accessible et si vous disposez de la procédure du constructeur. Sinon, confiez ce travail à un atelier. Travaillez moteur froid, contact coupé, clé retirée et batterie débranchée selon la notice. Si la bobine est cachée, confiez la voiture à un atelier. Si elle résiste ou casse, arrêtez-vous, ne démarrez pas et faites dépanner la voiture. Après le montage, ne démarrez que dehors, jamais dans un garage.", "q": "Peut-on changer une bobine d'allumage soi-même ?"}, {"a": "Non. Le gazole s'enflamme sans étincelle. Une voiture diesel utilise des bougies de préchauffage, qui sont une autre pièce.", "q": "Une voiture diesel a-t-elle une bobine d'allumage ?"}]$qp_txt$::jsonb,
    r1s_micro_seo_block = $qp_txt$<p>La bobine d'allumage envoie aux bougies d'un moteur à essence le courant à haute tension de l'étincelle. Choisissez la marque, le modèle, l'année et la motorisation de votre voiture.</p>
<p>Comparez ensuite la référence, le type, le connecteur et la fixation avec la bobine d'origine. Une bobine crayon, une rampe et une bobine séparée ne s'échangent pas entre elles.</p>$qp_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Indiquez la marque, le modèle, l''année et la motorisation, puis vérifiez la référence sur la fiche du produit.',
    r1s_arg2_title = 'Panne à confirmer',
    r1s_arg2_content = 'Un code de raté ne prouve pas que la bobine est en panne : ne roulez pas avec des ratés, faites contrôler la bougie, le fil et la bobine.',
    r1s_arg3_title = 'Bonne quantité',
    r1s_arg3_content = 'En général une bobine crayon par cylindre, ou une rampe d''un seul bloc.',
    r1s_arg4_title = 'Pièce à comparer',
    r1s_arg4_content = 'Même type, même connecteur et même fixation que l''ancienne bobine.'
   WHERE s.r1s_pg_id = '689';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '82' AND g.sg_pg_id = '689' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '689' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '82' AND g.sg_pg_id = '689')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '689') THEN
    RAISE EXCEPTION 'mandat QP bobine_allumage R1 (aller) : une autre colonne a changé';
  END IF;
END
$qp_r1_aller$;
