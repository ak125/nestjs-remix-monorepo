-- =============================================================================
-- Migration : kit de distribution (gamme 307), texte servi de la page gamme R1 corrigé (mandat PM)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 307, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 307, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : kilométrages et délais sans deux sources, « au meilleur prix », « premium »,
--    réponses coupées, noms de code affichés, mots sans accents, liens sans numéro, symptômes de la page conseils.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat PM.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_kit_de_distribution_texte_corrige_mandat_pm.down.sql, à la main.
-- =============================================================================

DO $pm_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['5227d6575c66489d4077823c3bd20c1e'];
  c_apres   constant text := 'd9438471e35e4022b7ca6e9267dbd6ca';
  c_guide_avant constant text := 'be770f29e700c802149026f86c00e674';
  c_guide_apres constant text := 'dd4194c089a7037d69ac8b0256c03d2f';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '41' AND g.sg_pg_id = '307' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '307' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PM kit_distribution R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PM kit_distribution R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pm_txt$<h2>Rôle</h2>
<p>Le kit de distribution rassemble les pièces à changer ensemble sur un moteur à courroie de distribution : la courroie dentée, son galet tendeur et ses galets enrouleurs. Il évite de les chercher une par une.</p>
<p>Son contenu change d'un moteur à l'autre. Partez donc de votre voiture, puis de sa motorisation exacte.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux voitures du même modèle peuvent demander un kit différent si leur moteur n'est pas le même.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les kits prévus pour ce véhicule s'affichent.</li>
<li><strong>Le code moteur</strong> : il départage deux moteurs proches. Comparez-le avec celui de la fiche du produit quand il y est indiqué.</li>
<li><strong>La courroie ou la chaîne</strong> : ce kit concerne les moteurs à courroie. Si le vôtre a une chaîne, cherchez un <a href="/pieces/kit-de-chaine-de-distribution-1389.html">kit de chaîne de distribution</a>.</li>
<li><strong>Le contenu</strong> : vérifiez le nombre de galets et la présence de la pompe à eau, des vis et des joints.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de kits de distribution</h2>
<ul>
<li><strong>Kit sans pompe à eau</strong> : il contient la courroie et les galets. Il convient si la pompe n'est pas entraînée par cette courroie.</li>
<li><strong>Kit avec pompe à eau</strong> : il ajoute la pompe et, selon l'offre, son joint. Il est conseillé quand la courroie de distribution fait tourner la pompe.</li>
<li><strong>Kit avec vis et écrous</strong> : certains kits fournissent aussi la visserie neuve que la notice peut demander.</li>
</ul>
<p>Vous pouvez aussi choisir une <a href="/pieces/courroie-de-distribution-306.html">courroie de distribution</a> seule ou une <a href="/pieces/pompe-a-eau-1260.html">pompe à eau</a> seule. Pour en savoir plus, lisez la <a href="/reference-auto/kit-de-distribution">définition du kit de distribution</a>.</p>

<h2>Quel est le prix d'un kit de distribution ?</h2>
<p>Le prix dépend du véhicule, de la marque et du contenu : nombre de galets, visserie, avec ou sans pompe à eau. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>En garage, la main-d'œuvre s'ajoute : elle varie selon l'accès à la distribution. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de kits de distribution en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des kits ContiTech, Dayco, Febi, Gates, Hutchinson ou SNR. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Galets</strong> : montez ceux du kit. Un ancien galet peut se bloquer et abîmer la courroie neuve.</li>
<li><strong>Outils de calage</strong> : le montage demande les outils de blocage prévus pour votre moteur et sa notice. Une erreur de calage peut abîmer le moteur.</li>
<li><strong>Contrôle à la réception</strong> : comparez la courroie, les galets et la pompe avec les anciennes pièces avant le montage.</li>
<li><strong>Courroie neuve</strong> : gardez-la dans son emballage. Ne la pliez pas et ne la tordez pas.</li>
<li><strong>Liquide de refroidissement</strong> : prévoyez celui que demande le constructeur si la pompe à eau est changée. N'ouvrez jamais le circuit moteur chaud.</li>
<li><strong>Après une rupture</strong> : ne redémarrez pas le moteur. Faites chercher les dégâts avant de commander un kit.</li>
<li><strong>Montage</strong> : il se fait moteur froid, contact coupé, clé retirée et batterie débranchée comme le demande la notice. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel.</li>
</ul>
<p>Les étapes du montage et les contrôles sont dans nos <a href="/blog-pieces-auto/conseils/kit-de-distribution">conseils sur le kit de distribution</a>.</p>

<h2>Commander votre kit de distribution</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la page <a href="/legal/shipping">Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le kit de distribution</h2>
<h3>Faut-il choisir un kit avec ou sans pompe à eau ?</h3>
<p>Prenez un kit avec pompe si la courroie de distribution entraîne la pompe à eau de votre moteur : les deux demandent le même démontage. Sinon, un kit sans pompe suffit. Le contenu exact est dans la fiche du produit.</p>
<h3>Un kit de distribution convient-il à un moteur à chaîne ?</h3>
<p>Non. Il est prévu pour un moteur à courroie de distribution. Un moteur à chaîne demande un kit de chaîne de distribution, qui contient d'autres pièces.</p>
<h3>Peut-on acheter la courroie de distribution seule ?</h3>
<p>Oui, elle se vend aussi seule. Le kit est préférable pour un changement complet : il apporte aussi des galets neufs, qui s'usent en même temps que la courroie.</p>
<h3>Qu'est-ce qui fait varier le prix d'un kit de distribution ?</h3>
<p>Le véhicule, la marque et le contenu du kit font varier le prix, surtout la présence d'une pompe à eau. En garage, la main-d'œuvre s'ajoute.</p>$pm_txt$,
    sg_title = 'Kit de distribution : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Kit de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Kit de distribution : prix, marques et compatibilité | AutoMecanik',
    sg_descrip_draft = 'Kit de distribution. Gates, Dayco. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '41' AND g.sg_pg_id = '307';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PM kit_distribution R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les kits de distribution prévus pour lui.',
    r1s_safe_table_rows = $pm_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Code moteur", "howToCheck": "Comparez-le avec celui de la fiche du produit quand il y est indiqué."}, {"element": "Courroie ou chaîne", "howToCheck": "Ce kit concerne les moteurs à courroie de distribution."}, {"element": "Pompe à eau", "howToCheck": "Regardez si le kit la contient et si la courroie de distribution la fait tourner."}, {"element": "Contenu", "howToCheck": "Vérifiez le nombre de galets, la visserie et les joints dans la fiche du produit."}]$pm_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pm_txt$[{"a": "Prenez un kit avec pompe si la courroie de distribution entraîne la pompe à eau de votre moteur : les deux demandent le même démontage. Sinon, un kit sans pompe suffit. Le contenu exact est dans la fiche du produit.", "q": "Faut-il choisir un kit avec ou sans pompe à eau ?"}, {"a": "Non. Il est prévu pour un moteur à courroie de distribution. Un moteur à chaîne demande un kit de chaîne de distribution, qui contient d'autres pièces.", "q": "Un kit de distribution convient-il à un moteur à chaîne ?"}, {"a": "Oui, elle se vend aussi seule. Le kit est préférable pour un changement complet : il apporte aussi des galets neufs, qui s'usent en même temps que la courroie.", "q": "Peut-on acheter la courroie de distribution seule ?"}, {"a": "Le véhicule, la marque et le contenu du kit font varier le prix, surtout la présence d'une pompe à eau. En garage, la main-d'œuvre s'ajoute.", "q": "Qu'est-ce qui fait varier le prix d'un kit de distribution ?"}]$pm_txt$::jsonb,
    r1s_micro_seo_block = $pm_txt$<p>Le kit de distribution se choisit d'après le véhicule et sa motorisation exacte. Vérifiez ensuite s'il contient la pompe à eau, les galets et la visserie.</p>
<p>Avant le montage, comparez les pièces reçues avec les anciennes.</p>$pm_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les kits de distribution prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'ContiTech, Dayco, Febi, Gates, Hutchinson ou SNR, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Avec ou sans pompe à eau',
    r1s_arg4_content = 'Le contenu change d''un kit à l''autre : lisez la fiche du produit.'
   WHERE s.r1s_pg_id = '307';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PM kit_distribution R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '41' AND g.sg_pg_id = '307' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '307' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PM kit_distribution R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '41' AND g.sg_pg_id = '307')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '307') THEN
    RAISE EXCEPTION 'mandat PM kit_distribution R1 (aller) : une autre colonne a changé';
  END IF;
END
$pm_r1_aller$;
