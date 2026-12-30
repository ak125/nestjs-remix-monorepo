-- =============================================================================
-- Migration : kit de chaîne de distribution (gamme 1389), texte servi de la page gamme R1 corrigé (mandat PQ)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 1389, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 1389, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : kilométrages et délais sans deux sources, « au meilleur prix », « premium »,
--    réponses coupées, noms de code affichés, mots sans accents, liens sans numéro, symptômes de la page conseils.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat PQ.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_kit_de_chaine_de_distribution_texte_corrige_mandat_pq.down.sql, à la main.
-- =============================================================================

DO $pq_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['8b02ecb870fb520f00f955563d78d7f6'];
  c_apres   constant text := 'db6310928da93cc9c661483d54372b96';
  c_guide_avant constant text := 'ac4004a94b2e73f9aee983ef8bd8fd68';
  c_guide_apres constant text := '7c50dbcbb8d4b8e4e875c87768b4b589';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '106' AND g.sg_pg_id = '1389' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1389' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PQ kit_chaine_distribution R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pq_txt$<h2>Rôle</h2>
<p>Le kit de chaîne de distribution rassemble les pièces à changer ensemble sur un moteur à chaîne : la chaîne, son tendeur et ses guides. Il évite de les chercher une par une. Vous le trouverez aussi sous le nom de jeu de distribution à chaîne.</p>
<p>Son contenu change d'un moteur à l'autre. Partez donc de votre voiture, puis de sa motorisation exacte.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux voitures du même modèle peuvent demander un kit différent si leur moteur n'est pas le même.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les kits prévus pour ce véhicule s'affichent.</li>
<li><strong>Le code moteur</strong> : il départage deux moteurs proches. Comparez-le avec celui de la fiche du produit quand il y est indiqué.</li>
<li><strong>La chaîne ou la courroie</strong> : ce kit concerne les moteurs à chaîne. Si le vôtre a une courroie, cherchez un <a href="/pieces/kit-de-distribution-307.html">kit de distribution</a>.</li>
<li><strong>Le contenu</strong> : vérifiez la présence du tendeur, des guides, des pignons, des joints et des vis.</li>
<li><strong>La chaîne</strong> : comparez sa largeur et son nombre de maillons avec l'ancienne quand la fiche les donne.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de kits de chaîne de distribution</h2>
<ul>
<li><strong>Kit chaîne, tendeur et guides</strong> : il remplace la chaîne et les pièces qui la tendent et la guident.</li>
<li><strong>Kit avec pignons</strong> : il ajoute les roues dentées qui portent la chaîne. Choisissez-le si vos pignons sont usés.</li>
<li><strong>Kit complet avec joints et vis</strong> : certains kits fournissent aussi les joints et la visserie neuve que la notice peut demander.</li>
<li><strong>Moteur à plusieurs chaînes</strong> : certains moteurs ont plus d'une chaîne. Vérifiez dans la fiche du produit lesquelles sont dans le kit.</li>
</ul>
<p>Vous pouvez aussi choisir une <a href="/pieces/chaine-de-distribution-1123.html">chaîne de distribution</a> seule. Pour en savoir plus, lisez la <a href="/reference-auto/kit-de-chaine-de-distribution">définition du kit de chaîne de distribution</a>.</p>

<h2>Quel est le prix d'un kit de chaîne de distribution ?</h2>
<p>Le prix dépend du véhicule, de la marque et du contenu : nombre de chaînes et de guides, avec ou sans pignons, joints et vis. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>En garage, la main-d'œuvre s'ajoute : elle varie selon l'accès à la chaîne. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de kits de chaîne de distribution en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des kits Blue Print, Dayco, Febi, Hutchinson, NPS ou SNR. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Tendeur et guides</strong> : montez ceux du kit. Usés, les anciens ne tiendraient pas bien la chaîne neuve.</li>
<li><strong>Outils de calage</strong> : le montage demande les outils de blocage prévus pour votre moteur et sa notice. Une erreur de calage peut abîmer le moteur.</li>
<li><strong>Contrôle à la réception</strong> : comparez la chaîne, le tendeur, les guides et les pignons avec les anciennes pièces avant le montage.</li>
<li><strong>Huile et filtre</strong> : prévoyez l'huile demandée par le constructeur et un <a href="/pieces/filtre-a-huile-7.html">filtre à huile</a> neuf. Portez l'huile usagée en déchetterie.</li>
<li><strong>Pression d'huile</strong> : faites-la contrôler si la chaîne a manqué d'huile. Un kit neuf ne corrige pas une pression trop basse.</li>
<li><strong>Joints</strong> : prévoyez un joint neuf ou la pâte à joint demandée pour refermer le <a href="/pieces/joint-carter-de-distribution-568.html">carter de distribution</a>, si le kit ne les contient pas.</li>
<li><strong>Après une rupture</strong> : ne redémarrez pas le moteur. Faites chercher les dégâts avant de commander un kit.</li>
<li><strong>Montage</strong> : il se fait moteur froid, contact coupé, clé retirée et batterie débranchée comme le demande la notice. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel.</li>
</ul>
<p>Les étapes du montage et les contrôles sont dans nos <a href="/blog-pieces-auto/conseils/kit-de-chaine-de-distribution">conseils sur le kit de chaîne de distribution</a>.</p>

<h2>Commander votre kit de chaîne de distribution</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la page <a href="/legal/shipping">Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le kit de chaîne de distribution</h2>
<h3>Que contient un kit de chaîne de distribution ?</h3>
<p>La chaîne, son tendeur et ses guides forment la base du kit. Selon l'offre, il ajoute les pignons, les joints et les vis. La liste exacte est dans la fiche du produit.</p>
<h3>Comment savoir si ma voiture a une chaîne ou une courroie ?</h3>
<p>Le carnet d'entretien et la motorisation exacte donnent la réponse. Une échéance pour changer la courroie de distribution veut dire que le moteur a une courroie. Sans cette échéance, c'est souvent une chaîne : vérifiez avec le code moteur.</p>
<h3>Un kit de chaîne de distribution convient-il à un moteur à courroie ?</h3>
<p>Non. Il est prévu pour un moteur à chaîne. Un moteur à courroie demande un kit de distribution, avec une courroie dentée et des galets.</p>
<h3>Peut-on acheter la chaîne de distribution seule ?</h3>
<p>Oui, elle se vend aussi seule. Le kit est préférable pour un changement complet : il apporte aussi un tendeur et des guides neufs.</p>
<h3>Qu'est-ce qui fait varier le prix d'un kit de chaîne de distribution ?</h3>
<p>Le véhicule, la marque et le contenu du kit font varier le prix, surtout la présence des pignons. En garage, la main-d'œuvre s'ajoute.</p>$pq_txt$,
    sg_title = 'Kit de chaîne de distribution : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Kit de chaîne de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Kit chaîne de distribution : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Kit chaîne de distribution. Febi. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '106' AND g.sg_pg_id = '1389';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les kits de chaîne de distribution prévus pour lui.',
    r1s_safe_table_rows = $pq_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Code moteur", "howToCheck": "Comparez-le avec celui de la fiche du produit quand il y est indiqué."}, {"element": "Chaîne ou courroie", "howToCheck": "Ce kit concerne les moteurs à chaîne de distribution."}, {"element": "Contenu", "howToCheck": "Vérifiez la présence du tendeur, des guides, des pignons, des joints et des vis dans la fiche du produit."}, {"element": "Chaîne", "howToCheck": "Comparez sa largeur et son nombre de maillons avec l'ancienne quand la fiche les donne."}]$pq_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pq_txt$[{"a": "La chaîne, son tendeur et ses guides forment la base du kit. Selon l'offre, il ajoute les pignons, les joints et les vis. La liste exacte est dans la fiche du produit.", "q": "Que contient un kit de chaîne de distribution ?"}, {"a": "Le carnet d'entretien et la motorisation exacte donnent la réponse. Une échéance pour changer la courroie de distribution veut dire que le moteur a une courroie. Sans cette échéance, c'est souvent une chaîne : vérifiez avec le code moteur.", "q": "Comment savoir si ma voiture a une chaîne ou une courroie ?"}, {"a": "Non. Il est prévu pour un moteur à chaîne. Un moteur à courroie demande un kit de distribution, avec une courroie dentée et des galets.", "q": "Un kit de chaîne de distribution convient-il à un moteur à courroie ?"}, {"a": "Oui, elle se vend aussi seule. Le kit est préférable pour un changement complet : il apporte aussi un tendeur et des guides neufs.", "q": "Peut-on acheter la chaîne de distribution seule ?"}, {"a": "Le véhicule, la marque et le contenu du kit font varier le prix, surtout la présence des pignons. En garage, la main-d'œuvre s'ajoute.", "q": "Qu'est-ce qui fait varier le prix d'un kit de chaîne de distribution ?"}]$pq_txt$::jsonb,
    r1s_micro_seo_block = $pq_txt$<p>Le kit de chaîne de distribution se choisit d'après le véhicule et sa motorisation exacte. Vérifiez ensuite s'il contient le tendeur, les guides et les pignons.</p>
<p>Avant le montage, comparez les pièces reçues avec les anciennes.</p>$pq_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les kits de chaîne de distribution prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Blue Print, Dayco, Febi, Hutchinson, NPS ou SNR, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Avec ou sans pignons',
    r1s_arg4_content = 'Le contenu change d''un kit à l''autre : lisez la fiche du produit.'
   WHERE s.r1s_pg_id = '1389';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '106' AND g.sg_pg_id = '1389' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1389' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '106' AND g.sg_pg_id = '1389')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1389') THEN
    RAISE EXCEPTION 'mandat PQ kit_chaine_distribution R1 (aller) : une autre colonne a changé';
  END IF;
END
$pq_r1_aller$;
