-- =============================================================================
-- Migration : courroie de distribution (gamme 306), texte servi de la page gamme R1 corrigé (mandat PN)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 306, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 306, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : guide qui promet « au meilleur prix », prix en euros, durées et kilométrages sans deux sources,
--    mots sans accents, réponses coupées, noms de code affichés, liens sans numéro.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat PN.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_courroie_distribution_texte_corrige_mandat_pn.down.sql, à la main.
-- =============================================================================

DO $pn_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['1b2b5bfd093db50114ca33e70789ac52'];
  c_apres   constant text := '5607a39638c5f85155d3a5881da24df6';
  c_guide_avant constant text := 'db6e70051ca257539d4f422059b81780';
  c_guide_apres constant text := 'bdd1f724578788b5d13e8b44eaf0721d';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '40' AND g.sg_pg_id = '306' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '306' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PN courroie_distribution R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pn_txt$<h2>Rôle</h2>
<p>La courroie de distribution relie deux pièces qui doivent tourner ensemble : le vilebrequin et l'arbre à cames. Ses dents empêchent tout décalage entre les deux.</p>
<p>Elle change d'un moteur à l'autre. Avec une autre longueur, une autre largeur ou d'autres dents, le moteur peut se dérégler et casser. Partez donc de votre voiture, puis de sa motorisation exacte.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux voitures du même modèle peuvent avoir une courroie de distribution différente si leur moteur n'est pas le même. La seule apparence de la pièce ne suffit pas.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seules les courroies de distribution prévues pour ce véhicule s'affichent.</li>
<li><strong>Les dents</strong> : leur nombre et leur forme doivent être les mêmes que sur l'ancienne courroie.</li>
<li><strong>La largeur</strong> : elle doit aussi être la même.</li>
<li><strong>Le contenu</strong> : regardez dans la fiche du produit si la courroie est vendue seule ou avec des galets.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de courroies de distribution</h2>
<ul>
<li><strong>Courroie seule</strong> : elle convient si les galets sont commandés à part.</li>
<li><strong>Courroie en kit</strong> : le <a href="/pieces/kit-de-distribution-307.html">kit de distribution</a> réunit la courroie et les galets, parfois la pompe à eau.</li>
<li><strong>Courroie sèche</strong> : c'est le type le plus courant. L'huile l'abîme.</li>
<li><strong>Courroie dans l'huile</strong> : elle est faite pour tourner dans l'huile du moteur. Seuls certains moteurs en ont une.</li>
<li><strong>Pour moteur essence ou diesel</strong> : c'est la motorisation qui décide, pas le carburant seul.</li>
</ul>
<p>Reprenez le type prévu pour votre moteur. Certains moteurs ont une chaîne à la place de la courroie : c'est une autre pièce. Pour en savoir plus, lisez la <a href="/reference-auto/courroie-de-distribution">définition de la courroie de distribution</a>.</p>

<h2>Quel est le prix d'une courroie de distribution ?</h2>
<p>Le prix dépend du véhicule, de la marque et du contenu : courroie seule ou kit avec les galets. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Comptez aussi les galets et, si la courroie l'entraîne, la pompe à eau. En garage, la main-d'œuvre s'ajoute : elle varie selon l'accès à la distribution. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de courroies de distribution en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des courroies de distribution Blue Print, ContiTech, Dayco, Febi, Gates, Hutchinson, MGA ou NPS. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Courroie neuve</strong> : ne remontez jamais une courroie qui a déjà servi, même pour un essai.</li>
<li><strong>Pièces voisines</strong> : changez le <a href="/pieces/galet-tendeur-de-courroie-de-distribution-308.html">galet tendeur</a> et le <a href="/pieces/galet-enrouleur-de-courroie-de-distribution-313.html">galet enrouleur</a> en même temps. Si la courroie entraîne la <a href="/pieces/pompe-a-eau-1260.html">pompe à eau</a>, changez-la aussi.</li>
<li><strong>Échéance</strong> : elle est inscrite dans le carnet d'entretien, en kilomètres et en années. Ne la dépassez pas.</li>
<li><strong>À la réception</strong> : ne pliez pas la courroie, ne la retournez pas et ne la tordez pas. Gardez une courroie sèche à l'abri de l'huile et de la graisse.</li>
<li><strong>Courroie cassée</strong> : ne redémarrez pas le moteur, même pour un essai. Faites remorquer la voiture et contrôler le moteur avant de commander.</li>
<li><strong>Montage</strong> : confiez-le à un garage si vous n'avez pas les outils de calage de votre moteur. Une seule dent de décalage peut casser le moteur.</li>
<li><strong>Sécurité</strong> : le travail se fait contact coupé, clé retirée, batterie débranchée, roues calées, moteur froid, avec des gants et des lunettes. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour savoir quand changer la courroie, à quoi ressemble une courroie abîmée et quelles étapes suivre, lisez nos <a href="/blog-pieces-auto/conseils/courroie-de-distribution">conseils sur la courroie de distribution</a>.</p>

<h2>Commander votre courroie de distribution</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur la courroie de distribution</h2>
<h3>Courroie seule ou kit de distribution : que faut-il commander ?</h3>
<p>Prenez plutôt le kit si les galets n'ont pas été changés : ils s'usent avec la courroie. La courroie seule convient si vous commandez les galets à part. Regardez dans la fiche du kit si la pompe à eau est comprise.</p>
<h3>La courroie de distribution est-elle la même en essence et en diesel ?</h3>
<p>Pas toujours : la courroie change avec le moteur, même sur deux voitures du même modèle. Choisissez la motorisation exacte dans le sélecteur, avec le bon carburant.</p>
<h3>Courroie de distribution ou courroie d'accessoire : comment ne pas se tromper ?</h3>
<p>Regardez les dents : la courroie de distribution est crantée, la courroie d'accessoire a des rainures dans le sens de la longueur. « Courroie moteur » ou « courroie de voiture » peut désigner les deux.</p>
<h3>Qu'est-ce qui fait varier le prix d'une courroie de distribution ?</h3>
<p>Le véhicule, la marque et le contenu font varier le prix : courroie seule ou kit avec les galets. La main-d'œuvre d'un garage s'y ajoute.</p>$pn_txt$,
    sg_title = 'Courroie de distribution : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Courroie de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Courroie de distribution : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Courroie de distribution. Gates. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '40' AND g.sg_pg_id = '306';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les courroies de distribution prévues pour lui.',
    r1s_safe_table_rows = $pn_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Courroie ou chaîne", "howToCheck": "Le carnet d'entretien donne une échéance pour la courroie, si votre moteur en a une."}, {"element": "Dents et largeur", "howToCheck": "Le nombre de dents, leur forme et la largeur doivent être les mêmes que sur l'ancienne courroie."}, {"element": "Courroie sèche ou dans l'huile", "howToCheck": "Prenez le type prévu pour votre moteur : l'un ne remplace pas l'autre."}, {"element": "Courroie seule ou kit", "howToCheck": "Regardez dans la fiche du produit si les galets et la pompe à eau sont compris."}]$pn_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pn_txt$[{"a": "Prenez plutôt le kit si les galets n'ont pas été changés : ils s'usent avec la courroie. La courroie seule convient si vous commandez les galets à part. Regardez dans la fiche du kit si la pompe à eau est comprise.", "q": "Courroie seule ou kit de distribution : que faut-il commander ?"}, {"a": "Pas toujours : la courroie change avec le moteur, même sur deux voitures du même modèle. Choisissez la motorisation exacte dans le sélecteur, avec le bon carburant.", "q": "La courroie de distribution est-elle la même en essence et en diesel ?"}, {"a": "Regardez les dents : la courroie de distribution est crantée, la courroie d'accessoire a des rainures dans le sens de la longueur. « Courroie moteur » ou « courroie de voiture » peut désigner les deux.", "q": "Courroie de distribution ou courroie d'accessoire : comment ne pas se tromper ?"}, {"a": "Le véhicule, la marque et le contenu font varier le prix : courroie seule ou kit avec les galets. La main-d'œuvre d'un garage s'y ajoute.", "q": "Qu'est-ce qui fait varier le prix d'une courroie de distribution ?"}]$pn_txt$::jsonb,
    r1s_micro_seo_block = $pn_txt$<p>La courroie de distribution se choisit d'après le véhicule et sa motorisation exacte. Comparez ensuite le nombre de dents, leur forme et la largeur avec ceux de l'ancienne courroie.</p>
<p>Ne la confondez pas avec la courroie d'accessoire, qui entraîne l'alternateur ou la climatisation, ni avec la chaîne de distribution, qui est en métal.</p>$pn_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seules les courroies de distribution prévues pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Blue Print, ContiTech, Dayco, Febi, Gates, Hutchinson, MGA ou NPS, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Pensez aux galets',
    r1s_arg4_content = 'Les galets s''usent avec la courroie : changez-les en même temps.'
   WHERE s.r1s_pg_id = '306';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '40' AND g.sg_pg_id = '306' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '306' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '40' AND g.sg_pg_id = '306')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '306') THEN
    RAISE EXCEPTION 'mandat PN courroie_distribution R1 (aller) : une autre colonne a changé';
  END IF;
END
$pn_r1_aller$;
