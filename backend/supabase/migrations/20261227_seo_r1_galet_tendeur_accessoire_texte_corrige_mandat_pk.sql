-- =============================================================================
-- Migration : galet tendeur de courroie d'accessoire (gamme 310), texte servi de la page gamme R1 corrigé (mandat PK)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 310, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 310, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix en euros, « au meilleur prix », marques classées ou absentes de la vente, réponses coupées,
--    nom de code affiché, mots sans accents, liens sans numéro.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat PK.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_galet_tendeur_accessoire_texte_corrige_mandat_pk.down.sql, à la main.
-- =============================================================================

DO $pk_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['b2b5fd946c2d351bcdc71abd28763740'];
  c_apres   constant text := 'd641afbcc00736d7781cfe617b246e98';
  c_guide_avant constant text := '7575ed64c1c2f2ca1999dc5754e3d04a';
  c_guide_apres constant text := '439dad78d049b560b39c27beebf4fe3f';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '43' AND g.sg_pg_id = '310' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '310' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PK galet_tendeur R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pk_txt$<h2>Rôle</h2>
<p>Le galet tendeur plaque la courroie d'accessoire contre ses poulies. Cette courroie, souvent appelée courroie d'alternateur, fait tourner l'alternateur et, selon la voiture, la climatisation ou la direction assistée.</p>
<p>Un galet prévu pour un autre moteur peut mal tendre la courroie ou ne pas se fixer. Partez donc de votre voiture, puis de sa motorisation exacte.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux voitures du même modèle peuvent avoir un galet tendeur différent si leur moteur ou leurs équipements ne sont pas les mêmes. La seule apparence de la pièce ne suffit pas.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les galets tendeurs prévus pour ce véhicule s'affichent.</li>
<li><strong>Le moteur</strong> : sa cylindrée seule ne suffit pas. Le modèle et l'année comptent aussi.</li>
<li><strong>La climatisation</strong> : avec ou sans, la courroie et ses galets peuvent être différents.</li>
<li><strong>Le galet</strong> : comparez son diamètre, sa largeur et ses points de fixation avec ceux de l'ancien.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de galets tendeurs</h2>
<ul>
<li><strong>Tendeur automatique à ressort</strong> : le ressort garde la courroie tendue sans réglage.</li>
<li><strong>Tendeur automatique à vérin</strong> : un petit vérin rempli d'huile fait le même travail.</li>
<li><strong>Tendeur manuel</strong> : la tension se règle avec une ou plusieurs vis.</li>
<li><strong>Galet seul</strong> : c'est la roulette du tendeur, avec son roulement, quand elle est vendue séparément.</li>
<li><strong>Ensemble complet</strong> : il réunit le galet et son bras ou son support.</li>
<li><strong>Kit</strong> : il réunit la courroie et un ou plusieurs galets. Son contenu est dans la fiche du produit.</li>
</ul>
<p>Reprenez le même type que sur votre voiture. Le <a href="/pieces/galet-enrouleur-de-courroie-d-accessoire-312.html">galet enrouleur de courroie d'accessoire</a> est une autre pièce : il guide la courroie sans la tendre. Pour en savoir plus, lisez la <a href="/reference-auto/galet-tendeur-de-courroie-d-accessoire">définition du galet tendeur de courroie d'accessoire</a>.</p>
<p>Cette page concerne la courroie d'accessoire. Pour l'autre circuit, voyez le <a href="/pieces/galet-tendeur-de-courroie-de-distribution-308.html">galet tendeur de courroie de distribution</a>.</p>

<h2>Quel est le prix d'un galet tendeur de courroie d'accessoire ?</h2>
<p>Le prix dépend du véhicule, du type de tendeur et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Un galet seul, un ensemble complet et un kit n'ont pas le même contenu : comparez les fiches avant de comparer les prix. En garage, demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de galets tendeurs en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des galets tendeurs Blue Print, Dayco, Febi, Gates, Hutchinson, MGA, NPS, Sasic ou SNR. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Courroie neuve</strong> : prévoyez une <a href="/pieces/courroie-d-accessoire-10.html">courroie d'accessoire</a> avec le galet. Une courroie déjà utilisée ne se remonte pas.</li>
<li><strong>Galet enrouleur</strong> : si votre moteur en a un, changez-le en même temps que le galet tendeur.</li>
<li><strong>Poulie d'alternateur</strong> : faites contrôler la <a href="/pieces/poulie-d-alternateur-1108.html">poulie d'alternateur</a>. Bloquée, elle peut abîmer le tendeur neuf.</li>
<li><strong>Courroie cassée ou sortie de ses poulies</strong> : ne roulez pas. La batterie ne se recharge plus et la direction peut devenir dure.</li>
<li><strong>Montage</strong> : il se fait contact coupé, clé retirée et moteur froid. Le ressort du tendeur est puissant : relâchez-le lentement, avec l'outil prévu. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel, surtout si vous n'avez pas la notice de votre voiture.</li>
</ul>
<p>Pour savoir où se trouve la pièce, reconnaître un galet abîmé et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/galet-tendeur-de-courroie-d-accessoire">conseils sur le galet tendeur de courroie d'accessoire</a>.</p>

<h2>Commander votre galet tendeur</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le galet tendeur</h2>
<h3>Faut-il commander le galet seul ou l'ensemble complet ?</h3>
<p>Cela dépend de votre tendeur. Si le galet ne se sépare pas du bras, commandez l'ensemble. La fiche du produit indique ce que contient la boîte.</p>
<h3>Galet tendeur ou galet enrouleur : lequel commander ?</h3>
<p>Commandez le galet tendeur pour la pièce qui règle la tension : elle est montée sur un bras ou se règle avec une vis. Le galet enrouleur, aussi appelé galet de renvoi, reste fixe et guide seulement la courroie.</p>
<h3>Qu'est-ce qui fait varier le prix d'un galet tendeur ?</h3>
<p>Le véhicule, le type de tendeur, la marque et le contenu de la boîte font varier le prix. En garage, la main-d'œuvre s'y ajoute.</p>$pk_txt$,
    sg_title = 'Galet tendeur de courroie d''accessoire : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Galet tendeur de courroie d''accessoire : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Galet tendeur courroie accessoire : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Galet tendeur courroie d''accessoire. Gates. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '43' AND g.sg_pg_id = '310';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les galets tendeurs prévus pour lui.',
    r1s_safe_table_rows = $pk_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Type de tendeur", "howToCheck": "Automatique à ressort, automatique à vérin ou manuel à vis : reprenez celui de votre moteur."}, {"element": "Climatisation", "howToCheck": "Avec ou sans, la courroie et ses galets peuvent être différents."}, {"element": "Dimensions et fixation", "howToCheck": "Le diamètre, la largeur et les points de fixation doivent être les mêmes que sur l'ancien galet."}, {"element": "Contenu", "howToCheck": "Regardez si l'offre comprend le galet seul, l'ensemble complet ou un kit avec la courroie."}, {"element": "Galet tendeur ou enrouleur", "howToCheck": "Le galet tendeur règle la tension, le galet enrouleur guide la courroie : vérifiez le nom du produit."}]$pk_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pk_txt$[{"a": "Cela dépend de votre tendeur. Si le galet ne se sépare pas du bras, commandez l'ensemble. La fiche du produit indique ce que contient la boîte.", "q": "Faut-il commander le galet seul ou l'ensemble complet ?"}, {"a": "Commandez le galet tendeur pour la pièce qui règle la tension : elle est montée sur un bras ou se règle avec une vis. Le galet enrouleur, aussi appelé galet de renvoi, reste fixe et guide seulement la courroie.", "q": "Galet tendeur ou galet enrouleur : lequel commander ?"}, {"a": "Le véhicule, le type de tendeur, la marque et le contenu de la boîte font varier le prix. En garage, la main-d'œuvre s'y ajoute.", "q": "Qu'est-ce qui fait varier le prix d'un galet tendeur ?"}]$pk_txt$::jsonb,
    r1s_micro_seo_block = $pk_txt$<p>Le galet tendeur de courroie d'accessoire se choisit d'après le véhicule et sa motorisation exacte. Comparez ensuite le type de tendeur, le diamètre du galet et ses points de fixation avec ceux de l'ancienne pièce.</p>
<p>Ne le confondez pas avec le galet enrouleur ni avec le galet tendeur de la courroie de distribution.</p>$pk_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les galets tendeurs prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Blue Print, Dayco, Febi, Gates, Hutchinson, MGA, NPS, Sasic ou SNR, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Pensez à la courroie',
    r1s_arg4_content = 'Le galet tendeur se remonte avec une courroie neuve, et avec un galet enrouleur neuf s''il y en a un.'
   WHERE s.r1s_pg_id = '310';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '43' AND g.sg_pg_id = '310' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '310' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '43' AND g.sg_pg_id = '310')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '310') THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur R1 (aller) : une autre colonne a changé';
  END IF;
END
$pk_r1_aller$;
