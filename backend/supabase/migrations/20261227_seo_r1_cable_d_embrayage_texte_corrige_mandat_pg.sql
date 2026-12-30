-- =============================================================================
-- Migration : câble d'embrayage (gamme 478), texte servi de la page gamme R1 corrigé (mandat PG)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 478, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 478, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : guide qui promet « au meilleur prix », prix en euros et « en stock » dans le texte,
--    classement de marques, marques absentes de la vente, réponses coupées, mots sans accents, noms de code affichés.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat PG.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_cable_d_embrayage_texte_corrige_mandat_pg.down.sql, à la main.
-- =============================================================================

DO $pg_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['d3dc8262f06373fcc919b0719b7c681e'];
  c_apres   constant text := '0e316884473a9c0906744ad73bc20fba';
  c_guide_avant constant text := '349437daf038945ca6d7cef5ef93c58f';
  c_guide_apres constant text := 'c909a685f0aa0c99a45d99749302441e';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '69' AND g.sg_pg_id = '478' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '478' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PG cable_embrayage R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pg_txt$<h2>Rôle</h2>
<p>Quand vous appuyez sur la pédale d'embrayage, le câble d'embrayage tire la commande placée sur la boîte de vitesses. Il coulisse dans une gaine souple, de l'habitacle jusqu'au compartiment moteur.</p>
<p>Toutes les voitures n'en ont pas : beaucoup de modèles récents ont une commande hydraulique, qui fonctionne avec du liquide. Vérifiez ce point avant de commander.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Un câble d'embrayage est prévu pour un véhicule précis : sa longueur et ses embouts changent d'un modèle à l'autre. La seule apparence de la pièce ne suffit pas.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les câbles d'embrayage prévus pour ce véhicule s'affichent.</li>
<li><strong>La longueur</strong> : le câble et sa gaine doivent avoir la même longueur que les anciens.</li>
<li><strong>Les embouts</strong> : comparez les deux extrémités, côté pédale et côté boîte de vitesses.</li>
<li><strong>Le réglage</strong> : reprenez le même type que sur votre voiture, manuel ou automatique.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de câbles d'embrayage</h2>
<ul>
<li><strong>À réglage manuel</strong> : un écrou permet de régler la course à vide de la pédale, appelée la garde.</li>
<li><strong>À rattrapage automatique</strong> : un mécanisme reprend le jeu tout seul, sans écrou à tourner.</li>
</ul>
<p>Reprenez le même type que sur votre voiture. Pour en savoir plus, lisez la <a href="/reference-auto/cable-d-embrayage">définition du câble d'embrayage</a>.</p>

<h2>Quel est le prix d'un câble d'embrayage ?</h2>
<p>Le prix dépend du véhicule, du type de réglage et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>En garage, la main-d'œuvre s'ajoute : elle varie selon l'accès au câble. Demandez un devis qui sépare la pièce et la main-d'œuvre.</p>

<h2>Les marques de câbles d'embrayage en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des câbles d'embrayage ATE, Blue Print, Febi, MGA, NPS, Seim ou TRW. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Câble cassé</strong> : ne roulez pas, même pour aller au garage. Arrêtez-vous dans un endroit sûr et faites remorquer la voiture.</li>
<li><strong>Câble effiloché</strong> : changez-le sans attendre, car il peut casser sans prévenir.</li>
<li><strong>Gaine</strong> : regardez dans la fiche du produit si elle est fournie. Si l'ancienne est pliée, écrasée ou rouillée, prenez un câble avec sa gaine neuve.</li>
<li><strong>Autres pièces</strong> : si l'embrayage lui-même est en cause, un câble neuf ne suffira pas. Regardez alors les <a href="/pieces/kit-d-embrayage-479.html">kits d'embrayage</a>.</li>
<li><strong>Montage</strong> : il se fait contact coupé, roues calées, moteur et échappement froids, avec des gants et des lunettes. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Réglage</strong> : après le montage, la garde se règle selon la notice de la voiture, sauf avec un rattrapage automatique.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel.</li>
</ul>
<p>Pour reconnaître un câble abîmé et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/cable-d-embrayage">conseils sur le câble d'embrayage</a>.</p>

<h2>Commander votre câble d'embrayage</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le câble d'embrayage</h2>
<h3>Ma voiture a-t-elle un câble d'embrayage ou une commande hydraulique ?</h3>
<p>Choisissez votre véhicule : si aucun câble d'embrayage ne s'affiche, votre voiture a peut-être une commande hydraulique. La notice ou un garagiste peut vous le confirmer.</p>
<h3>Peut-on monter un câble à réglage manuel à la place d'un câble automatique ?</h3>
<p>Non, reprenez le même type que sur votre voiture : le câble doit être celui prévu pour elle.</p>
<h3>Qu'est-ce qui fait varier le prix d'un câble d'embrayage ?</h3>
<p>Le véhicule, le type de réglage et la marque font varier le prix. La main-d'œuvre d'un garage s'y ajoute.</p>
$pg_txt$,
    sg_title = 'Câble d''embrayage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Câble d''embrayage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Câble d''embrayage : prix, compatibilité | AutoMecanik',
    sg_descrip_draft = 'Câble d''embrayage. Sélectionnez votre véhicule pour la référence compatible. Expédié sous 24-48h.'
   WHERE g.sg_id = '69' AND g.sg_pg_id = '478';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les câbles d''embrayage prévus pour lui.',
    r1s_safe_table_rows = $pg_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Commande", "howToCheck": "Vérifiez que votre voiture a bien un câble, et pas une commande hydraulique."}, {"element": "Longueur", "howToCheck": "Le câble et sa gaine doivent avoir la même longueur que les anciens."}, {"element": "Embouts", "howToCheck": "Comparez les deux extrémités, côté pédale et côté boîte de vitesses."}, {"element": "Réglage", "howToCheck": "Reprenez le même type : manuel ou à rattrapage automatique."}, {"element": "Gaine", "howToCheck": "Regardez dans la fiche du produit si elle est fournie avec le câble."}]$pg_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pg_txt$[{"a": "Choisissez votre véhicule : si aucun câble d'embrayage ne s'affiche, votre voiture a peut-être une commande hydraulique. La notice ou un garagiste peut vous le confirmer.", "q": "Ma voiture a-t-elle un câble d'embrayage ou une commande hydraulique ?"}, {"a": "Non, reprenez le même type que sur votre voiture : le câble doit être celui prévu pour elle.", "q": "Peut-on monter un câble à réglage manuel à la place d'un câble automatique ?"}, {"a": "Le véhicule, le type de réglage et la marque font varier le prix. La main-d'œuvre d'un garage s'y ajoute.", "q": "Qu'est-ce qui fait varier le prix d'un câble d'embrayage ?"}]$pg_txt$::jsonb,
    r1s_micro_seo_block = $pg_txt$<p>Le câble d'embrayage se choisit d'après le véhicule et sa motorisation exacte. Comparez ensuite la longueur, les embouts et le type de réglage avec ceux de l'ancienne pièce.</p>
<p>Ne le confondez pas avec l'émetteur et le récepteur d'embrayage, qui équipent les voitures à commande hydraulique.</p>$pg_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les câbles d''embrayage prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'ATE, Blue Print, Febi, MGA, NPS, Seim ou TRW, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Pensez au réglage',
    r1s_arg4_content = 'Réglage manuel ou rattrapage automatique : reprenez le même type que sur votre voiture.'
   WHERE s.r1s_pg_id = '478';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '69' AND g.sg_pg_id = '478' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '478' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '69' AND g.sg_pg_id = '478')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '478') THEN
    RAISE EXCEPTION 'mandat PG cable_embrayage R1 (aller) : une autre colonne a changé';
  END IF;
END
$pg_r1_aller$;
