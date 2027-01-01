-- =============================================================================
-- Migration : témoin d'usure, texte servi de la page gamme R1 corrigé (mandat OE)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme, gamme 407, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 407, 1 ligne : r1s_hero_subtitle, r1s_safe_table_rows.
--               Aucun DDL, aucun DELETE. Titres et descriptions Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : texte de 734 caractères avec un prix en euros, un seul type de témoin, un lien sans numéro,
--    un guide qui promet « au meilleur prix » et classe des marques.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; la fiche WIKI temoin-d-usure
--    et ses captures les portent. Sources : rapport du mandat OE.
-- ORDRE : après 20261226_seo_gamme_promesses_livraison_vocabulaire_mandat_nu.sql, qui a laissé
--    le texte de départ.
-- GARDE : md5 des cinq textes et des trois champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261226_seo_r1_temoin_d_usure_texte_corrige_mandat_oe.down.sql, à la main.
-- =============================================================================

DO $oe_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 25 décembre 2026.
  c_avant   constant text[] := ARRAY['27e7d158ad75860e37ab83b7799bb734'];
  c_apres   constant text := '94836fc2d573020717d88290a3658c86';
  c_guide_avant constant text := '967af4870014f3f4d8163a600a496a33';
  c_guide_apres constant text := 'b19a68b692cd0c8bb2afec61a73902b6';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '53' AND g.sg_pg_id = '407' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_micro_seo_block', public.restore_french_accents(s.r1s_micro_seo_block),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line),
           'r1s_arg1_content', public.restore_french_accents(s.r1s_arg1_content),
           'r1s_arg2_content', public.restore_french_accents(s.r1s_arg2_content),
           'r1s_arg3_content', public.restore_french_accents(s.r1s_arg3_content),
           'r1s_arg4_content', public.restore_french_accents(s.r1s_arg4_content)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '407' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OE temoin_d_usure R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $oe_txt$<h2>Rôle</h2>
<p>Le témoin d'usure vous prévient quand les plaquettes de frein sont usées. Selon le modèle, il fait un bruit strident au freinage ou il allume un voyant au tableau de bord.</p>
<p>Dans les deux cas, faites contrôler les freins sans attendre. Avec des plaquettes usées, la voiture met plus de distance à s'arrêter.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le témoin change selon la voiture. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les témoins prévus pour ce véhicule s'affichent.</li>
<li><strong>L'essieu</strong> : avant ou arrière, comme le témoin à changer.</li>
<li><strong>Le câble et la prise</strong> : pour un témoin électrique, comparez la longueur du câble et la forme de la prise avec celles de l'ancien.</li>
<li><strong>Le nombre</strong> : il change selon la voiture, et toutes les plaquettes n'ont pas de témoin. Comptez ceux qui sont montés sur la vôtre.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de témoin : à languette ou électrique</h2>
<ul>
<li><strong>Témoin à languette</strong>, dit aussi témoin sonore : une petite languette en métal est fixée à la plaquette. Quand la garniture est usée, elle touche le disque et fait un bruit strident.</li>
<li><strong>Témoin électrique</strong> : un petit capteur est placé sur la plaquette et relié à la voiture par un câble. Quand la garniture est usée, il allume un voyant au tableau de bord.</li>
<li><strong>Témoin avec estimation</strong> : sur certaines voitures, le système indique aussi ce qu'il reste de garniture.</li>
</ul>
<p>Le type est imposé par votre voiture : reprenez le même. Certains témoins font partie de la plaquette, d'autres se vendent seuls. Pour en savoir plus, lisez la <a href="/reference-auto/temoin-d-usure">définition du témoin d'usure</a>.</p>

<h2>Quel est le prix d'un témoin de plaquette ?</h2>
<p>Le prix dépend du véhicule, du type de témoin et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Avant de comparer, regardez si vos plaquettes neuves sont livrées avec leur témoin. Si c'est le cas, vous n'avez pas à l'acheter à part.</p>
<p>Pour un remplacement en garage, la main-d'œuvre s'ajoute au prix des pièces. Demandez un devis qui sépare le témoin, les plaquettes et la main-d'œuvre.</p>

<h2>Les marques de freinage en vente pour le témoin</h2>
<p>Selon votre véhicule, vous trouverez notamment des témoins ATE, Blue Print, Bosch, Brembo, Delphi, Febi, Ferodo, MGA, Mintex, NK, Sasic, Textar ou TRW. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Plaquettes</strong> : un témoin neuf ne suffit pas si les <a href="/pieces/plaquette-de-frein-402.html">plaquettes de frein</a> sont usées. Faites-les mesurer. Si elles sont usées, changez-les aussi, sur les deux roues de l'essieu.</li>
<li><strong>Témoin neuf</strong> : avec des plaquettes neuves, prévoyez aussi un témoin électrique neuf. Un témoin abîmé se remplace toujours.</li>
<li><strong>Disques</strong> : des plaquettes trop usées peuvent abîmer le <a href="/pieces/disque-de-frein-82.html">disque de frein</a>. Faites-le contrôler avant de commander.</li>
<li><strong>Frein de stationnement électrique</strong> : pour travailler sur les freins arrière, un outil de diagnostic peut être nécessaire.</li>
<li><strong>Voyant</strong> : si la notice du véhicule demande de remettre l'alerte à zéro après le remplacement, suivez sa méthode.</li>
<li><strong>Travail sur les freins</strong> : au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour reconnaître l'alerte et suivre les étapes du remplacement, lisez nos <a href="/blog-pieces-auto/conseils/temoin-d-usure">conseils sur le témoin d'usure</a>.</p>

<h2>Commander votre témoin de plaquette</h2>
<p>Sélectionnez votre véhicule, choisissez l'essieu et le type de témoin, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le témoin d'usure</h2>
<h3>Les plaquettes de frein sont-elles vendues avec leur témoin ?</h3>
<p>Cela dépend du modèle. Certaines plaquettes sont livrées avec leur témoin, d'autres non. Lisez la fiche du produit avant de commander.</p>
<h3>Faut-il un témoin neuf avec des plaquettes neuves ?</h3>
<p>C'est conseillé pour un témoin électrique. Pour un témoin à languette, regardez s'il est déjà fixé aux plaquettes neuves. Un témoin abîmé se remplace toujours.</p>
<h3>Qu'est-ce qui fait varier le prix d'un témoin de plaquette ?</h3>
<p>Le véhicule, le type de témoin et la marque. Comparez toujours des témoins prévus pour le même véhicule et le même essieu.</p>$oe_txt$,
    sg_title = 'Témoin d''usure : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Témoin d''usure : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Témoin d''usure plaquette : prix | AutoMecanik',
    sg_descrip_draft = 'Témoin d''usure. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '53' AND g.sg_pg_id = '407';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les témoins de plaquettes de frein prévus pour lui.',
    r1s_safe_table_rows = $oe_txt$[{"element": "Type", "howToCheck": "À languette ou électrique : reprenez le même que sur votre voiture."}, {"element": "Essieu", "howToCheck": "Avant ou arrière : celui où vous changez les plaquettes."}, {"element": "Câble et prise", "howToCheck": "Pour un témoin électrique, comparez la longueur du câble et la forme de la prise avec celles de l'ancien."}, {"element": "Nombre", "howToCheck": "Comptez les témoins montés sur votre voiture : leur nombre change selon le modèle."}, {"element": "Plaquettes neuves", "howToCheck": "Regardez si elles sont livrées avec leur témoin avant de l'acheter à part."}]$oe_txt$::jsonb,
    r1s_family_cross_sell_intro = ''
   WHERE s.r1s_pg_id = '407';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '53' AND g.sg_pg_id = '407' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '407' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '53' AND g.sg_pg_id = '407')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '407') THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure R1 (aller) : une autre colonne a changé';
  END IF;
END
$oe_r1_aller$;
