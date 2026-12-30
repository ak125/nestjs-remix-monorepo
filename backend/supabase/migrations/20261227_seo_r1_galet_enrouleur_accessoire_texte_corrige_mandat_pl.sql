-- =============================================================================
-- Migration : galet enrouleur de courroie d'accessoire (gamme 312), texte servi de la page gamme R1 corrigé (mandat PL)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 312, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 312, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix en euros, « au meilleur prix », marques classées ou absentes de la vente, réponses coupées,
--    nom de code affiché, mots sans accents, liens sans numéro.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat PL.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_galet_enrouleur_accessoire_texte_corrige_mandat_pl.down.sql, à la main.
-- =============================================================================

DO $pl_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['2803281aece18c315febfea7cd60071c'];
  c_apres   constant text := '01728f38c59da90057bc7e5881fbe4e9';
  c_guide_avant constant text := 'cd2ad2e5ddff753e0755b490f33405e9';
  c_guide_apres constant text := 'b9c8d6fa1d125637885bab74cd4ca083';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '44' AND g.sg_pg_id = '312' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '312' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PL galet_enrouleur R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pl_txt$<h2>Rôle</h2>
<p>Le galet enrouleur garde la courroie d'accessoire dans le bon axe, sans régler sa tension. Cette courroie, souvent appelée courroie d'alternateur, fait tourner l'alternateur et, selon la voiture, la climatisation ou la direction assistée.</p>
<p>Un galet prévu pour un autre moteur peut mal placer la courroie ou ne pas se fixer. Partez donc de votre voiture, puis de sa motorisation exacte.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux voitures du même modèle peuvent avoir un galet enrouleur différent si leur moteur ou leurs équipements ne sont pas les mêmes. La seule apparence de la pièce ne suffit pas.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les galets enrouleurs prévus pour ce véhicule s'affichent.</li>
<li><strong>La climatisation</strong> : avec ou sans, la courroie et ses galets peuvent être différents.</li>
<li><strong>Le galet</strong> : comparez son diamètre, sa largeur et sa surface, lisse ou à gorges, avec ceux de l'ancien.</li>
<li><strong>La fixation</strong> : regardez la vis, les rondelles et l'entretoise, la petite bague qui place le galet à la bonne distance.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de galets enrouleurs</h2>
<ul>
<li><strong>Galet lisse</strong> : il appuie sur le dos de la courroie, son côté plat.</li>
<li><strong>Galet à gorges</strong> : il reçoit le côté nervuré de la courroie. Le nombre de gorges doit être le même que sur l'ancien.</li>
<li><strong>Galet seul</strong> : c'est la roue avec son roulement. Le capuchon et la vis ne sont pas toujours fournis.</li>
<li><strong>Kit</strong> : il réunit la courroie et un ou plusieurs galets. Son contenu est dans la fiche du produit.</li>
</ul>
<p>Reprenez le même type que sur votre voiture. Le <a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">galet tendeur de courroie d'accessoire</a> est une autre pièce : il règle la tension de la courroie. Pour en savoir plus, lisez la <a href="/reference-auto/galet-enrouleur-de-courroie-d-accessoire">définition du galet enrouleur de courroie d'accessoire</a>.</p>
<p>Cette page concerne la courroie d'accessoire. Pour l'autre circuit, voyez le <a href="/pieces/galet-enrouleur-de-courroie-de-distribution-313.html">galet enrouleur de courroie de distribution</a>.</p>

<h2>Quel est le prix d'un galet enrouleur de courroie d'accessoire ?</h2>
<p>Le prix dépend du véhicule, de la marque et du contenu : galet seul ou kit. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Un galet seul et un kit n'ont pas le même contenu : comparez les fiches avant de comparer les prix. En garage, demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de galets enrouleurs en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des galets enrouleurs Blue Print, Dayco, Febi, Gates, Hutchinson, MGA, Sasic ou SNR. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Courroie neuve</strong> : prévoyez une <a href="/pieces/courroie-d-accessoire-10.html">courroie d'accessoire</a> avec le galet. Un galet abîmé use la courroie, et il faut la retirer pour le changer.</li>
<li><strong>Galet tendeur</strong> : changez-le en même temps que le galet enrouleur.</li>
<li><strong>Deux galets enrouleurs</strong> : si votre moteur en a deux, repérez celui que vous changez avant de commander.</li>
<li><strong>Courroie cassée ou sortie de ses poulies</strong> : ne roulez pas. La batterie ne se recharge plus, la direction peut devenir dure et le moteur peut surchauffer.</li>
<li><strong>Montage</strong> : il se fait contact coupé, clé retirée et moteur froid. Le ressort du tendeur est puissant : relâchez-le lentement, avec l'outil prévu. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel, surtout si vous n'avez pas la notice de votre voiture.</li>
</ul>
<p>Pour savoir où se trouve la pièce, reconnaître un galet abîmé et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/galet-enrouleur-de-courroie-d-accessoire">conseils sur le galet enrouleur de courroie d'accessoire</a>.</p>

<h2>Commander votre galet enrouleur</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le galet enrouleur</h2>
<h3>Galet enrouleur ou galet tendeur : lequel commander ?</h3>
<p>Commandez le galet enrouleur, aussi appelé galet de renvoi, si la pièce garde toujours la même place et guide seulement la courroie. Si elle est montée sur un bras mobile ou se règle avec une vis, c'est un galet tendeur.</p>
<h3>Faut-il acheter le galet seul ou un kit ?</h3>
<p>Le kit est utile si la courroie et le galet tendeur sont aussi à changer, ce que les fabricants conseillent. Lisez son contenu dans la fiche du produit : tous les kits n'ont pas les mêmes galets.</p>
<h3>Qu'est-ce qui fait varier le prix d'un galet enrouleur ?</h3>
<p>Le véhicule, la marque et le contenu de la boîte font varier le prix. En garage, la main-d'œuvre s'y ajoute.</p>$pl_txt$,
    sg_title = 'Galet enrouleur de courroie d''accessoire : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Galet enrouleur de courroie d''accessoire : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Galet enrouleur courroie accessoire : prix | AutoMecanik',
    sg_descrip_draft = 'Galet enrouleur courroie d''accessoire. Gates. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '44' AND g.sg_pg_id = '312';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les galets enrouleurs prévus pour lui.',
    r1s_safe_table_rows = $pl_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Galet enrouleur ou tendeur", "howToCheck": "Le galet enrouleur guide la courroie, le galet tendeur règle la tension : vérifiez le nom du produit."}, {"element": "Climatisation", "howToCheck": "Avec ou sans, la courroie et ses galets peuvent être différents."}, {"element": "Dimensions et surface", "howToCheck": "Le diamètre, la largeur et la surface, lisse ou à gorges, doivent être les mêmes que sur l'ancien galet."}, {"element": "Fixation", "howToCheck": "Comparez la vis, les rondelles et l'entretoise avec celles de l'ancien galet."}, {"element": "Contenu", "howToCheck": "Regardez si l'offre comprend le galet seul ou un kit avec la courroie."}]$pl_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pl_txt$[{"a": "Commandez le galet enrouleur, aussi appelé galet de renvoi, si la pièce garde toujours la même place et guide seulement la courroie. Si elle est montée sur un bras mobile ou se règle avec une vis, c'est un galet tendeur.", "q": "Galet enrouleur ou galet tendeur : lequel commander ?"}, {"a": "Le kit est utile si la courroie et le galet tendeur sont aussi à changer, ce que les fabricants conseillent. Lisez son contenu dans la fiche du produit : tous les kits n'ont pas les mêmes galets.", "q": "Faut-il acheter le galet seul ou un kit ?"}, {"a": "Le véhicule, la marque et le contenu de la boîte font varier le prix. En garage, la main-d'œuvre s'y ajoute.", "q": "Qu'est-ce qui fait varier le prix d'un galet enrouleur ?"}]$pl_txt$::jsonb,
    r1s_micro_seo_block = $pl_txt$<p>Le galet enrouleur de courroie d'accessoire se choisit d'après le véhicule et sa motorisation exacte. Comparez ensuite son diamètre, sa largeur, sa surface et sa fixation avec ceux de l'ancienne pièce.</p>
<p>Ne le confondez pas avec le galet tendeur ni avec le galet enrouleur de la courroie de distribution.</p>$pl_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les galets enrouleurs prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Blue Print, Dayco, Febi, Gates, Hutchinson, MGA, Sasic ou SNR, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Pensez à la courroie',
    r1s_arg4_content = 'Le galet enrouleur se monte avec une courroie neuve et un galet tendeur neuf.'
   WHERE s.r1s_pg_id = '312';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '44' AND g.sg_pg_id = '312' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '312' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '44' AND g.sg_pg_id = '312')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '312') THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur R1 (aller) : une autre colonne a changé';
  END IF;
END
$pl_r1_aller$;
