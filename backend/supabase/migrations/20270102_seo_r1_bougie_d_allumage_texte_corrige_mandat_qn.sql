-- =============================================================================
-- Migration : bougie d'allumage (gamme 686), texte servi de la page gamme R1 corrigé (mandat QN)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme, gamme 686, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 686, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : kilométrages, prix et durées sans deux sources, « au meilleur prix », marques citées,
--    réponses coupées, noms de code affichés, mots sans accents, liens sans numéro, symptômes de la page conseils.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat QN.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des trois textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r1_bougie_d_allumage_texte_corrige_mandat_qn.down.sql, à la main.
-- =============================================================================

DO $qn_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 1er janvier 2027.
  c_avant   constant text[] := ARRAY['e5c8726eef87b65d3775029f8e689f65'];
  c_apres   constant text := '4e29c77f6e854980515629d5c009e570';
  c_guide_avant constant text := '7eda8d59d1bde53f581660608e099fb8';
  c_guide_apres constant text := '3441174d6e995a922a93dbde2d3b4919';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '81' AND g.sg_pg_id = '686' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '686' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QN bougie_allumage R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qn_txt$<h2>Rôle</h2>
<p>Dans un moteur à essence, la bougie d'allumage produit l'étincelle qui enflamme le mélange d'air et d'essence. Certains moteurs à gaz en utilisent aussi. Un diesel reçoit une autre pièce, la <a href="/pieces/bougie-de-prechauffage-243.html">bougie de préchauffage</a>.</p>
<p>Comptez en général une bougie par cylindre, donc quatre pour un moteur à quatre cylindres. Certains moteurs en ont deux par cylindre : vérifiez le nombre avant de commander.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Chaque moteur demande un type précis de bougie. Deux bougies qui se ressemblent peuvent avoir un filetage ou un indice thermique différent.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Vérifiez ensuite, sur la fiche du produit, la référence prescrite pour votre moteur.</li>
<li><strong>La référence d'origine</strong> : c'est celle que le constructeur prévoit pour votre moteur. Cherchez-la dans la notice, puis comparez-la avec la fiche du produit.</li>
<li><strong>Le filetage</strong> : son diamètre et sa longueur doivent être ceux prévus pour la culasse.</li>
<li><strong>L'indice thermique</strong> : il dit comment la bougie évacue la chaleur. Chaque fabricant a sa propre échelle : ne comparez pas les chiffres de deux marques entre eux.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de bougies d'allumage</h2>
<p>La différence se trouve surtout au bout de la bougie, là où se forme l'étincelle :</p>
<ul>
<li><strong>Nickel</strong> : c'est la bougie standard.</li>
<li><strong>Platine</strong> : le bout s'use moins vite, la bougie est donc prévue pour durer plus longtemps.</li>
<li><strong>Iridium</strong> : cette bougie dure elle aussi plus longtemps qu'une bougie au nickel.</li>
</ul>
<p>Le bon type est celui prévu pour votre moteur, pas forcément le plus cher. Pour le vocabulaire de la pièce, lisez la <a href="/reference-auto/bougie-d-allumage">définition de la bougie d'allumage</a>.</p>

<h2>Quel est le prix d'une bougie d'allumage ?</h2>
<p>Le prix d'une bougie d'allumage dépend du véhicule, du métal des électrodes et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Un prix peut porter sur une seule bougie ou sur un jeu. Vérifiez le nombre de bougies par boîte, puis comparez le coût des boîtes nécessaires pour votre moteur.</p>
<p>En garage, la main-d'œuvre s'ajoute. Elle varie selon l'accès aux bougies. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de bougies d'allumage</h2>
<p>Les marques proposées s'affichent après le choix de votre véhicule, et elles varient d'un moteur à l'autre. Choisissez d'abord la bonne référence. Comparez ensuite les marques et les prix.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Jeu complet</strong> : commandez toutes les bougies du moteur, pour les changer en même temps.</li>
<li><strong>Longueur du filetage</strong> : une bougie trop longue peut toucher le piston ou les soupapes et abîmer le moteur.</li>
<li><strong>Chaleur</strong> : une bougie trop chaude pour le moteur peut percer un piston. Gardez l'indice thermique prévu par le constructeur.</li>
<li><strong>Écartement des électrodes</strong> : il est propre à chaque moteur. Vérifiez la valeur prescrite dans la notice. Ne modifiez pas l'écartement d'une bougie à électrode fine. Pour les autres, ne le réglez que si le fabricant l'autorise.</li>
<li><strong>Bobine et fils</strong> : une bougie neuve ne répare pas une <a href="/pieces/bobine-d-allumage-689.html">bobine d'allumage</a> ou un <a href="/pieces/faisceau-d-allumage-685.html">faisceau d'allumage</a> abîmé. Faites-les contrôler aussi.</li>
<li><strong>À la réception</strong> : comparez la bougie neuve avec celle prévue pour votre moteur : référence, longueur, filetage et surface d'appui.</li>
<li><strong>Montage</strong> : avant tout geste, coupez le contact, retirez la clé, laissez le moteur refroidir complètement et suivez la notice pour la batterie. Le serrage se fait à la clé dynamométrique. Une bougie qui résiste ne se force pas : arrêtez-vous. Au moindre doute, confiez ce travail à un professionnel.</li>
</ul>
<p>Les contrôles et les étapes du changement sont dans nos <a href="/blog-pieces-auto/conseils/bougie-d-allumage">conseils sur la bougie d'allumage</a>.</p>

<h2>Commander vos bougies d'allumage</h2>
<p>Sélectionnez votre voiture, vérifiez la référence et le nombre de bougies, puis ajoutez-les au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours pour retourner une pièce, selon nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur la bougie d'allumage</h2>
<h3>Où acheter des bougies d'allumage en ligne sans se tromper ?</h3>
<p>Sur cette page : sélectionnez votre véhicule, puis vérifiez sur la fiche du produit la référence prescrite pour votre moteur. Contrôlez aussi le filetage et l'indice thermique.</p>
<h3>Combien de bougies d'allumage faut-il commander ?</h3>
<p>Une par cylindre dans la plupart des moteurs à essence, deux sur certains. Regardez aussi combien de bougies contient la boîte.</p>
<h3>Nickel, platine ou iridium : laquelle choisir ?</h3>
<p>Celle que le constructeur prévoit pour votre moteur. Le platine et l'iridium durent plus longtemps que le nickel, mais le filetage et l'indice thermique passent avant le métal.</p>
<h3>Peut-on monter une bougie d'allumage sur un moteur diesel ?</h3>
<p>Non. Un moteur diesel n'a pas besoin d'étincelle : il utilise des bougies de préchauffage.</p>$qn_txt$,
    sg_title = 'Bougie d''allumage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Bougie d''allumage : sélectionnez votre véhicule, puis vérifiez la référence prescrite pour votre moteur. Expédié sous 24-48h.'
   WHERE g.sg_id = '81' AND g.sg_pg_id = '686';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Sélectionnez votre véhicule, puis vérifiez la référence prescrite pour votre moteur.',
    r1s_safe_table_rows = $qn_txt$[{"element": "Moteur essence", "howToCheck": "La bougie d'allumage ne se monte pas sur un diesel. Vérifiez le carburant sur la carte grise."}, {"element": "Référence", "howToCheck": "Cherchez dans la notice celle prescrite pour votre moteur, puis lisez la fiche du produit."}, {"element": "Filetage", "howToCheck": "Même diamètre et même longueur que la bougie prévue par le constructeur."}, {"element": "Indice thermique", "howToCheck": "Gardez celui prévu pour votre moteur. L'échelle change d'un fabricant à l'autre."}, {"element": "Électrode", "howToCheck": "Nickel, platine ou iridium : prenez le type prévu pour votre moteur."}, {"element": "Quantité", "howToCheck": "Une bougie par cylindre en général, deux sur certains moteurs."}]$qn_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $qn_txt$[{"a": "Sélectionnez d'abord votre véhicule et sa motorisation exacte. Vérifiez ensuite la référence prescrite, le filetage et l'indice thermique.", "q": "Comment trouver la bonne bougie d'allumage ?"}, {"a": "Une par cylindre dans la plupart des moteurs à essence, deux sur certains. Regardez aussi combien de bougies contient la boîte.", "q": "Combien de bougies d'allumage faut-il commander ?"}, {"a": "Oui, mieux vaut commander le jeu complet. Les bougies montées ensemble ont servi autant les unes que les autres.", "q": "Faut-il changer toutes les bougies d'allumage en même temps ?"}, {"a": "Seulement si le constructeur prévoit cette bougie pour votre moteur. L'iridium dure plus longtemps que le nickel.", "q": "Peut-on choisir une bougie iridium à la place d'une standard ?"}, {"a": "Le véhicule, le métal des électrodes et la marque. Regardez aussi le nombre de bougies par boîte avant de comparer.", "q": "Qu'est-ce qui fait varier le prix d'une bougie d'allumage ?"}]$qn_txt$::jsonb,
    r1s_micro_seo_block = '<p>La bougie d''allumage se choisit d''après la voiture et sa motorisation exacte. Vérifiez ensuite la référence, le filetage et l''indice thermique.</p>',
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Sélectionnez votre véhicule, puis vérifiez la fiche du produit.',
    r1s_arg2_title = 'Bonne référence',
    r1s_arg2_content = 'Comparez la référence, le filetage et l''indice thermique avec ceux d''origine.',
    r1s_arg3_title = 'Bonne quantité',
    r1s_arg3_content = 'Comptez vos cylindres, puis regardez combien de bougies contient la boîte.',
    r1s_arg4_title = 'Prix sur chaque produit',
    r1s_arg4_content = 'Le prix s''affiche une fois votre véhicule sélectionné.'
   WHERE s.r1s_pg_id = '686';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '81' AND g.sg_pg_id = '686' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '686' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '81' AND g.sg_pg_id = '686')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '686') THEN
    RAISE EXCEPTION 'mandat QN bougie_allumage R1 (aller) : une autre colonne a changé';
  END IF;
END
$qn_r1_aller$;
