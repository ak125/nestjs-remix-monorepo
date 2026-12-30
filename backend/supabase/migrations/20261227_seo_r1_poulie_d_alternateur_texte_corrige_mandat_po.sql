-- =============================================================================
-- Migration : Poulie d'alternateur, texte servi de la page gamme R1 corrigé (mandat PO)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 1108, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 1108, 1 ligne : sous-titre, points à vérifier, questions,
--               texte court, quatre arguments, ligne des marques, phrase des pièces voisines.
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix en euros, « au meilleur prix », kilométrage sans source, « équipementiers réputés »,
--    arguments sans accents ; les trois types de poulies et l'outil à empreinte manquaient.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Sources et précautions : rapport du mandat PO.
-- ORDRE : seule, avant ou après la migration du grand titre.
-- GARDE : md5 des champs écrits. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_poulie_d_alternateur_texte_corrige_mandat_po.down.sql, à la main.
-- =============================================================================

DO $po_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text := '42b735e4a0562ef402a4f4fdd8a11037';
  c_apres   constant text := '0120f69397bcbe45bee2911743b2f28f';
  c_guide_avant constant text := '240c2757bed20c3d215e75c32936b36c';
  c_guide_apres constant text := 'ee369e9a96ddfe577727f057a86b3ee8';
  v_texte   text;
  v_reste   jsonb;
  v_guide   text;
  v_rows    integer;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '92' AND g.sg_pg_id = '1108' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2)) || chr(1) || coalesce(s.r1s_equipementiers_line, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_equipementiers_line' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1108' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PO poulie_d_alternateur R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant OR v_guide IS DISTINCT FROM c_guide_avant THEN
    RAISE EXCEPTION 'mandat PO poulie_d_alternateur R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $po_txt$<h2>Rôle</h2>
<p>La poulie d'alternateur transmet le mouvement de la <a href="/pieces/courroie-d-accessoire-10.html">courroie d'accessoire</a> à l'<a href="/pieces/alternateur-4.html">alternateur</a>, qui recharge alors la batterie.</p>
<p>Elle peut être fixe, à roue libre ou à découplage. C'est le premier point à vérifier avant l'achat.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>La bonne poulie dépend de l'alternateur monté sur la voiture, pas seulement du modèle.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seules les poulies prévues pour ce véhicule s'affichent.</li>
<li><strong>Le type</strong> : fixe, à roue libre ou à découplage : reprenez celui d'origine.</li>
<li><strong>La courroie</strong> : la forme de la poulie doit correspondre à celle de la courroie. Comparez le nombre de gorges avec l'ancienne poulie.</li>
<li><strong>Le filetage</strong> : il est à droite ou à gauche selon le sens de rotation de l'alternateur. Regardez la fiche du produit.</li>
<li><strong>L'offre</strong> : la poulie se vend seule ou déjà montée sur un alternateur.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de poulies d'alternateur</h2>
<ul>
<li><strong>Poulie fixe, ou rigide</strong> : elle tourne toujours en même temps que l'alternateur.</li>
<li><strong>Poulie à roue libre, ou débrayable</strong> : elle entraîne l'alternateur dans un sens et le laisse tourner librement dans l'autre. La courroie subit moins d'à-coups. Son sigle est OAP.</li>
<li><strong>Poulie à découplage, ou découpleur</strong> : elle ajoute un ressort à la roue libre pour amortir les à-coups du moteur. Son sigle est OAD.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/poulie-d-alternateur">définition de la poulie d'alternateur</a>.</p>

<h2>Quel est le prix d'une poulie d'alternateur ?</h2>
<p>Le prix dépend du véhicule, de la marque et du type : fixe, à roue libre ou à découplage. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>En garage, la main-d'œuvre s'ajoute. Elle varie selon l'accès à l'alternateur.</p>

<h2>Les marques de poulies d'alternateur en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des poulies Blue Print, Bosch, ContiTech, Dayco, Febi, Gates, Hutchinson, NPS, Sasic ou SNR. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Outil à empreinte</strong> : une poulie à roue libre ou à découplage demande un outil prévu pour elle, qui bloque l'arbre de l'alternateur. Vérifiez que vous l'avez.</li>
<li><strong>Serrage</strong> : il se fait à la clé dynamométrique, au couple du constructeur. Une clé à chocs peut casser l'arbre de l'alternateur.</li>
<li><strong>Capuchon</strong> : s'il y en a un sur la poulie, il se remet après le montage. Regardez s'il est fourni avec la pièce.</li>
<li><strong>Courroie, tendeur et galets</strong> : faites-les contrôler en même temps. Une <a href="/pieces/courroie-d-accessoire-10.html">courroie d'accessoire</a> abîmée se change avec la poulie.</li>
<li><strong>Alternateur neuf</strong> : ne remontez pas dessus une poulie abîmée. Regardez aussi si l'alternateur est livré avec la sienne.</li>
<li><strong>Contrôle à la réception</strong> : comparez le type, le nombre de gorges et le diamètre avec l'ancienne poulie.</li>
<li><strong>Montage</strong> : il se fait moteur froid, contact coupé, clé retirée et batterie débranchée comme le demande la notice. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Moteur en marche</strong> : gardez les mains, les cheveux et les vêtements loin des courroies et des poulies.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel.</li>
</ul>

<h2>Commander votre poulie d'alternateur</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la page <a href="/legal/shipping">Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur la poulie d'alternateur</h2>
<h3>Comment savoir si une poulie d'alternateur est fixe ou à roue libre ?</h3>
<p>Un atelier peut le vérifier, courroie retirée : une poulie à roue libre laisse l'alternateur tourner librement dans un seul sens. Avec une poulie fixe, la poulie et l'alternateur tournent toujours ensemble.</p>
<h3>Peut-on monter une poulie fixe à la place d'une poulie à roue libre ?</h3>
<p>Non, gardez le type prévu à l'origine. Une poulie fixe, une poulie à roue libre et un découpleur ne travaillent pas de la même façon et ne sont pas interchangeables.</p>
<h3>Faut-il un outil spécial pour une poulie d'alternateur ?</h3>
<p>Oui, pour une poulie à roue libre ou à découplage : il faut un outil à empreinte prévu pour elle, et une clé dynamométrique. Sans eux, confiez le travail à un atelier.</p>
<h3>Qu'est-ce qui fait varier le prix d'une poulie d'alternateur ?</h3>
<p>Le véhicule, la marque et le type font varier le prix : une poulie fixe, une roue libre et un découpleur n'ont pas le même mécanisme. En garage, la main-d'œuvre s'ajoute.</p>$po_txt$,
    sg_title = 'Poulie d''alternateur : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Poulie d''alternateur : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Poulie d''alternateur : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Poulie d''alternateur. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '92' AND g.sg_pg_id = '1108';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO poulie_d_alternateur R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les poulies d''alternateur prévues pour lui.',
    r1s_safe_table_rows = $po_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Type de poulie", "howToCheck": "Fixe, à roue libre ou à découplage : reprenez celui d'origine."}, {"element": "Courroie", "howToCheck": "Comparez le nombre de gorges avec l'ancienne poulie."}, {"element": "Filetage", "howToCheck": "À droite ou à gauche : regardez la fiche du produit."}, {"element": "Outil à empreinte", "howToCheck": "Une poulie à roue libre ou à découplage demande un outil prévu pour elle."}]$po_txt$::jsonb,
    r1s_faq = $po_txt$[{"a": "Un atelier peut le vérifier, courroie retirée : une poulie à roue libre laisse l'alternateur tourner librement dans un seul sens. Avec une poulie fixe, la poulie et l'alternateur tournent toujours ensemble.", "q": "Comment savoir si une poulie d'alternateur est fixe ou à roue libre ?"}, {"a": "Non, gardez le type prévu à l'origine. Une poulie fixe, une poulie à roue libre et un découpleur ne travaillent pas de la même façon et ne sont pas interchangeables.", "q": "Peut-on monter une poulie fixe à la place d'une poulie à roue libre ?"}, {"a": "Oui, pour une poulie à roue libre ou à découplage : il faut un outil à empreinte prévu pour elle, et une clé dynamométrique. Sans eux, confiez le travail à un atelier.", "q": "Faut-il un outil spécial pour une poulie d'alternateur ?"}, {"a": "Le véhicule, la marque et le type font varier le prix : une poulie fixe, une roue libre et un découpleur n'ont pas le même mécanisme. En garage, la main-d'œuvre s'ajoute.", "q": "Qu'est-ce qui fait varier le prix d'une poulie d'alternateur ?"}]$po_txt$::jsonb,
    r1s_micro_seo_block = $po_txt$<p>La poulie d'alternateur se choisit d'après le véhicule et l'alternateur monté dessus. Reprenez le type d'origine : fixe, à roue libre ou à découplage.</p>
<p>Avant le montage, comparez la poulie neuve avec l'ancienne.</p>$po_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seules les poulies d''alternateur prévues pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Blue Print, Bosch, ContiTech, Dayco, Febi, Gates, Hutchinson, NPS, Sasic ou SNR, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Le même type qu''à l''origine',
    r1s_arg4_content = 'Fixe, à roue libre ou à découplage : ces poulies ne sont pas interchangeables.',
    r1s_equipementiers_line = 'Selon votre véhicule : Blue Print, Bosch, ContiTech, Dayco, Febi, Gates, Hutchinson, NPS, Sasic ou SNR.',
    r1s_family_cross_sell_intro = 'Voyez aussi la courroie d''accessoire, son tendeur et ses galets, à contrôler en même temps.'
   WHERE s.r1s_pg_id = '1108';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO poulie_d_alternateur R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '92' AND g.sg_pg_id = '1108' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1108' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2)) || chr(1) || coalesce(s.r1s_equipementiers_line, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PO poulie_d_alternateur R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '92' AND g.sg_pg_id = '1108')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_equipementiers_line' - 'r1s_family_cross_sell_intro' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1108') THEN
    RAISE EXCEPTION 'mandat PO poulie_d_alternateur R1 (aller) : une autre colonne a changé';
  END IF;
END
$po_r1_aller$;
