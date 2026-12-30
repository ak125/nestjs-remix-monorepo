-- =============================================================================
-- Migration : joint de collecteur (gamme 40), texte servi de la page gamme R1 corrigé (mandat PF)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 40, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 40, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : guide qui promet « au meilleur prix », « 40 % moins cher », prix en euros,
--    classement de marques, marques absentes de la vente, réponses coupées, nom de code affiché, liens sans numéro.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat PF.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_joint_de_collecteur_texte_corrige_mandat_pf.down.sql, à la main.
-- =============================================================================

DO $pf_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['8480be3b438742ca3f2c165a2c541fbb'];
  c_apres   constant text := 'a7b0c30bacd09a17982eacdfdb1cbbfb';
  c_guide_avant constant text := '15289c8518e69982c15fc0553d6fa94b';
  c_guide_apres constant text := '9c706fec4bd54762c8c391f9b7298d43';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '11' AND g.sg_pg_id = '40' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '40' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PF joint_collecteur R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pf_txt$<h2>Rôle</h2>
<p>Le joint de collecteur rend étanche la fixation d'un collecteur sur la culasse. Cette page réunit deux pièces : le joint de collecteur d'échappement et le joint de collecteur d'admission.</p>
<p>Ils ne se remplacent pas l'un par l'autre. Repérez donc d'abord le côté du moteur concerné, puis partez de votre voiture et de sa motorisation exacte.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux voitures du même modèle peuvent avoir un joint de collecteur différent si leur moteur n'est pas le même. La seule apparence de la pièce ne suffit pas.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les joints de collecteur prévus pour ce véhicule s'affichent.</li>
<li><strong>Le côté</strong> : vérifiez dans la fiche du produit s'il s'agit de l'admission ou de l'échappement.</li>
<li><strong>La forme</strong> : comparez le contour, le nombre d'ouvertures et la place des trous avec ceux de l'ancien joint.</li>
<li><strong>Le nombre de pièces</strong> : certains moteurs ont un seul joint, d'autres en ont plusieurs. Regardez combien la fiche en annonce.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de joints de collecteur</h2>
<ul>
<li><strong>Joint de collecteur d'échappement</strong> : souvent en métal ou en graphite, il est prévu pour des gaz très chauds.</li>
<li><strong>Joint de collecteur d'admission</strong> : il est prévu pour l'air qui entre dans le moteur et, sur certains moteurs, pour le liquide de refroidissement.</li>
<li><strong>En une ou plusieurs parties</strong> : c'est le moteur qui décide.</li>
<li><strong>Joint de sortie ou de turbo</strong> : il se place après le collecteur d'échappement, vers le tube ou le turbo. C'est une autre référence.</li>
</ul>
<p>Reprenez la matière et l'épaisseur prévues pour votre moteur. Pour en savoir plus, lisez la <a href="/reference-auto/joint-de-collecteur">définition du joint de collecteur</a>.</p>

<h2>Quel est le prix d'un joint de collecteur ?</h2>
<p>Le prix dépend du véhicule, du côté (admission ou échappement) et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Comptez aussi les écrous et, s'ils sont abîmés, les goujons. En garage, la main-d'œuvre s'ajoute : elle varie selon l'accès au collecteur. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de joints de collecteur en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des joints de collecteur Corteco, Elring, Febi, Payen ou Sasic. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Joint neuf</strong> : ne remontez jamais l'ancien. Prévoyez aussi des écrous neufs, et des goujons si les vôtres sont rouillés ou abîmés.</li>
<li><strong>Collecteur</strong> : s'il est fissuré ou déformé, un joint neuf ne suffit pas. Regardez alors les <a href="/pieces/collecteur-d-echappement-1543.html">collecteurs d'échappement</a> prévus pour votre voiture.</li>
<li><strong>Gaz d'échappement dans l'habitacle</strong> : ne roulez pas. Ils contiennent du monoxyde de carbone, qui peut tuer. Faites remorquer la voiture.</li>
<li><strong>Montage</strong> : il se fait contact coupé, moteur et échappement froids, avec des gants et des lunettes. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Serrage</strong> : il demande une clé dynamométrique, avec l'ordre et le couple de la notice.</li>
<li><strong>Voiture ancienne</strong> : selon le ministère de l'Agriculture, les joints de collecteur des véhicules mis en vente avant 1997 peuvent contenir de l'amiante. Confiez leur démontage à un professionnel équipé.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel, surtout si les écrous sont très rouillés.</li>
</ul>
<p>Pour savoir où se trouve la pièce, reconnaître une fuite et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/joint-de-collecteur">conseils sur le joint de collecteur</a>.</p>

<h2>Commander votre joint de collecteur</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le joint de collecteur</h2>
<h3>Joint de collecteur d'admission ou d'échappement : lequel commander ?</h3>
<p>Commandez celui du collecteur que vous démontez. L'admission amène l'air au moteur, l'échappement évacue les gaz brûlés. Regardez le côté dans la fiche du produit et comparez la forme avec l'ancien joint : l'un ne remplace pas l'autre.</p>
<h3>Combien de joints de collecteur faut-il commander ?</h3>
<p>Cela dépend du moteur : un seul joint, ou plusieurs parties. Comptez les joints de votre moteur, puis regardez dans la fiche du produit combien de pièces sont fournies.</p>
<h3>Qu'est-ce qui fait varier le prix d'un joint de collecteur ?</h3>
<p>Le véhicule, le côté (admission ou échappement) et la marque font varier le prix. Les écrous, les goujons et la main-d'œuvre d'un garage s'y ajoutent.</p>$pf_txt$,
    sg_title = 'Joint de collecteur : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Joint de collecteur : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Joint de collecteur : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Joint de collecteur. Elring. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '11' AND g.sg_pg_id = '40';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les joints de collecteur prévus pour lui.',
    r1s_safe_table_rows = $pf_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Admission ou échappement", "howToCheck": "Vérifiez le côté dans la fiche du produit : les deux joints sont différents."}, {"element": "Forme et trous", "howToCheck": "Le contour, les ouvertures et les trous doivent être les mêmes que sur l'ancien joint."}, {"element": "Nombre de pièces", "howToCheck": "Comptez les joints de votre moteur et comparez avec la fiche du produit."}, {"element": "Matière et épaisseur", "howToCheck": "Reprenez celles qui sont prévues pour votre moteur."}, {"element": "Écrous et goujons", "howToCheck": "Prévoyez des écrous neufs, et des goujons si les vôtres sont abîmés."}]$pf_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pf_txt$[{"a": "Commandez celui du collecteur que vous démontez. L'admission amène l'air au moteur, l'échappement évacue les gaz brûlés. Regardez le côté dans la fiche du produit et comparez la forme avec l'ancien joint : l'un ne remplace pas l'autre.", "q": "Joint de collecteur d'admission ou d'échappement : lequel commander ?"}, {"a": "Cela dépend du moteur : un seul joint, ou plusieurs parties. Comptez les joints de votre moteur, puis regardez dans la fiche du produit combien de pièces sont fournies.", "q": "Combien de joints de collecteur faut-il commander ?"}, {"a": "Le véhicule, le côté (admission ou échappement) et la marque font varier le prix. Les écrous, les goujons et la main-d'œuvre d'un garage s'y ajoutent.", "q": "Qu'est-ce qui fait varier le prix d'un joint de collecteur ?"}]$pf_txt$::jsonb,
    r1s_micro_seo_block = $pf_txt$<p>Le joint de collecteur se choisit d'après le véhicule et sa motorisation exacte. Vérifiez ensuite le côté, admission ou échappement, puis comparez la forme et les trous avec ceux de l'ancien joint.</p>
<p>Ne le confondez pas avec le joint de culasse ni avec le joint placé entre le collecteur et le turbo.</p>$pf_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les joints de collecteur prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Corteco, Elring, Febi, Payen ou Sasic, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Admission ou échappement',
    r1s_arg4_content = 'Ce sont deux joints différents : vérifiez le côté dans la fiche du produit avant de commander.'
   WHERE s.r1s_pg_id = '40';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '11' AND g.sg_pg_id = '40' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '40' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '11' AND g.sg_pg_id = '40')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '40') THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur R1 (aller) : une autre colonne a changé';
  END IF;
END
$pf_r1_aller$;
