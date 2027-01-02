-- =============================================================================
-- Migration : crémaillère de direction (gamme 286), texte servi de la page gamme R1 corrigé (mandat QX)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme, gamme 286, 1 ligne : sg_content ;
--               sg_title et sg_descrip (titre et description de secours : nom de la pièce bien écrit) ;
--               public.__seo_r1_gamme_slots, gamme 286, 1 ligne : sous-titre, ligne des marques, critères, questions,
--               bloc court, phrase des pièces voisines et quatre arguments du guide.
--               Aucun DDL, aucun DELETE. Titre Google (sg_title_draft), H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : nom de la pièce mal écrit, durées et kilométrages sans deux sources, « au meilleur prix », marques citées,
--    réponses coupées, liens sans numéro, symptômes de la page conseils.
-- TEXTE : sources de chaque consigne, une par une, dans le dossier du mandat QX.
-- ORDRE : APRÈS le lot de sécurité 20270101_seo_r1_cremaillere_direction_danger_49. Sans lui, celle-ci s'arrête.
--    Ensuite, avant ou après la R3 et le grand titre.
-- GARDE : md5 des trois textes et des quatorze champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r1_cremailliere_de_direction_texte_corrige_mandat_qx.down.sql, à la main.
-- =============================================================================

DO $qx_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 1er janvier 2027.
  c_avant   constant text[] := ARRAY['39ec6106fc1af1a832581b1fdf9c513b'];
  c_apres   constant text := 'd6d2e715844a26367cef6c0d064f6cfe';
  c_guide_avant constant text := '4bdc3747d731221d81a214e5998dae1c';
  c_guide_apres constant text := '0bf12e28d26c49b549f3e4ffeebb1734';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '37' AND g.sg_pg_id = '286' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_equipementiers_line, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_equipementiers_line' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '286' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QX cremailliere_direction R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qx_txt$<h2>Rôle</h2>
<p>Quand vous tournez le volant, la crémaillère de direction pousse les roues avant d'un côté ou de l'autre. La <a href="/pieces/colonne-de-direction-1211.html">colonne de direction</a> lui transmet votre geste. Une <a href="/pieces/barre-de-direction-285.html">barre de direction</a> prolonge ensuite chacune de ses extrémités jusqu'à la roue.</p>
<p>C'est une pièce de sécurité, montée en travers à l'avant de la voiture. Sur beaucoup de modèles, une assistance hydraulique ou électrique allège le volant.</p>

<h2>Trouver la bonne référence de crémaillère de direction</h2>
<p>Deux crémaillères qui se ressemblent peuvent avoir des branchements différents. Vérifiez ces points :</p>
<ul>
<li><strong>Votre véhicule</strong> : sélectionnez la marque, le modèle, l'année et la motorisation exacte, puis vérifiez la référence et le type d'assistance sur la fiche du produit.</li>
<li><strong>La référence d'origine</strong> : elle figure en général sur l'ancienne pièce. Ne passez pas sous la voiture pour la lire : demandez-la à un atelier.</li>
<li><strong>L'assistance</strong> : hydraulique, électrique ou absente, elle doit être la même que sur la pièce d'origine.</li>
<li><strong>Les fixations et la longueur</strong> : comparez-les avec la fiche du produit.</li>
<li><strong>Les raccords</strong> : comparez la fiche du produit avec les renseignements fournis par l'atelier, sans passer sous la voiture ni ouvrir de raccord.</li>
<li><strong>La carte grise</strong> : en cas de doute, elle sert. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de crémaillères de direction</h2>
<p>Le type dépend du système monté d'origine sur votre voiture :</p>
<ul>
<li><strong>Hydraulique</strong> : elle a des raccords pour le liquide envoyé par la <a href="/pieces/pompe-de-direction-assistee-12.html">pompe de direction assistée</a>.</li>
<li><strong>Électrique</strong> : elle fonctionne sans liquide. Le moteur d'aide peut être sur la crémaillère ou sur la colonne.</li>
<li><strong>Sans assistance</strong> : elle n'a ni raccord de liquide ni moteur.</li>
<li><strong>Avec ou sans barres de direction</strong> : certaines références sont livrées avec les barres et les soufflets, d'autres sans.</li>
</ul>
<p>Le vocabulaire est expliqué dans la <a href="/reference-auto/cremailliere-de-direction">définition de la crémaillère de direction</a>.</p>

<h2>Quel est le prix d'une crémaillère de direction ?</h2>
<p>Le prix d'une crémaillère de direction dépend de votre voiture, du type d'assistance, de la marque et des pièces livrées avec elle. Choisissez votre véhicule pour voir le prix sur chaque fiche.</p>
<p>Ajoutez la main-d'œuvre de l'atelier et le contrôle de la géométrie. Selon la voiture, comptez aussi le liquide ou la programmation. Demandez un devis qui détaille chaque poste.</p>

<h2>Les marques de crémaillères de direction</h2>
<p>Les marques proposées s'affichent une fois votre véhicule choisi. Elles changent d'une voiture à l'autre. Comparez d'abord la référence et l'assistance, ensuite seulement le prix.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Atelier</strong> : prévoyez un professionnel dès le départ. Le travail touche au coussin gonflable, au circuit sous pression ou à l'électronique de la direction.</li>
<li><strong>Programmation</strong> : pour une crémaillère électrique, demandez à l'atelier s'il peut la programmer sur votre voiture.</li>
<li><strong>Tuyaux et liquide</strong> : sur une direction hydraulique, faites contrôler les tuyaux et la pompe. Prenez seulement le liquide prescrit par le constructeur.</li>
<li><strong>Petites pièces</strong> : prévoyez des joints de raccord neufs, et les vis ou écrous à usage unique que demande la procédure.</li>
<li><strong>À la livraison</strong> : comparez la pièce reçue avec l'ancienne référence avant tout démontage.</li>
<li><strong>Géométrie</strong> : faites-la contrôler avant de rouler. Si l'atelier n'a pas le banc, faites transporter la voiture.</li>
<li><strong>Sécurité</strong> : si la direction durcit, a du jeu, même léger, claque ou fuit, arrêtez-vous en sécurité. Ne repartez pas. Faites remorquer la voiture jusqu'à un atelier.</li>
</ul>

<h2>Commander votre crémaillère de direction</h2>
<p>Choisissez le véhicule, contrôlez la référence, l'assistance et le contenu, puis ajoutez la crémaillère au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours pour retourner une pièce, selon nos <a href="/legal/cgv">conditions générales de vente</a>.</p>
<p>Pièces voisines : <a href="/pieces/rotule-de-direction-2066.html">rotule de direction</a> et <a href="/pieces/soufflet-de-direction-191.html">soufflet de direction</a>.</p>

<h2>Questions fréquentes sur la crémaillère de direction</h2>
<h3>Où lire la référence de la crémaillère de direction ?</h3>
<p>Elle est en général marquée sur la pièce d'origine. Un atelier peut relever la référence ou la rechercher à partir du VIN. Si la référence n'est pas accessible, faites-la vérifier par l'atelier.</p>
<h3>Comment savoir si ma direction est hydraulique ou électrique ?</h3>
<p>La notice de la voiture l'indique. Une direction hydraulique a un réservoir de liquide ; une direction tout électrique n'en a pas. N'ouvrez rien pour vérifier : en cas de doute, demandez à un atelier.</p>
<h3>Peut-on remplacer une crémaillère hydraulique par une électrique ?</h3>
<p>Non. Les raccords, les commandes et l'électronique ne sont pas les mêmes. Commandez le type monté d'origine.</p>
<h3>Les barres de direction sont-elles fournies avec la crémaillère ?</h3>
<p>Cela dépend de la référence. Cherchez le contenu sur la fiche du produit et, s'il n'y figure pas, demandez avant de commander.</p>$qx_txt$,
    sg_title = 'Crémaillère de direction : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Crémaillère de direction : sélectionnez votre véhicule, puis vérifiez la référence et le type d''assistance. Expédié sous 24-48h.'
   WHERE g.sg_id = '37' AND g.sg_pg_id = '286';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Sélectionnez votre véhicule, puis vérifiez la référence et le type d''assistance sur la fiche du produit.',
    r1s_equipementiers_line = 'Les marques proposées s''affichent après le choix du véhicule.',
    r1s_safe_table_rows = $qx_txt$[{"icon": null, "element": "Référence", "howToCheck": "Comparez la référence d'origine avec celle de la fiche du produit."}, {"icon": null, "element": "Assistance", "howToCheck": "Hydraulique, électrique ou absente : gardez le type d'origine."}, {"icon": null, "element": "Longueur et fixations", "howToCheck": "Comparez-les avec la fiche, sans passer sous la voiture."}, {"icon": null, "element": "Raccords", "howToCheck": "Comparez la fiche du produit avec les renseignements fournis par l'atelier, sans passer sous la voiture ni ouvrir de raccord."}, {"icon": null, "element": "Barres et soufflets", "howToCheck": "Cherchez sur la fiche du produit s'ils sont fournis. Sinon, demandez avant de commander."}, {"icon": null, "element": "Programmation", "howToCheck": "Pour une direction électrique, demandez à l'atelier s'il peut la faire."}]$qx_txt$::jsonb,
    r1s_family_cross_sell_intro = 'Ces pièces travaillent avec la crémaillère. Vérifiez chaque référence pour votre véhicule.',
    r1s_faq = $qx_txt$[{"a": "Choisissez votre véhicule et sa motorisation exacte. Vérifiez la référence et l'assistance. Comparez la fiche du produit avec les renseignements fournis par l'atelier, sans passer sous la voiture ni ouvrir de raccord.", "q": "Comment trouver la bonne crémaillère de direction ?"}, {"a": "Celle du type monté d'origine. L'une ne remplace pas l'autre.", "q": "Hydraulique ou électrique : laquelle commander ?"}, {"a": "Pas toujours. Cherchez le contenu sur la fiche du produit et, s'il manque, demandez avant de commander.", "q": "La crémaillère est-elle livrée avec les barres de direction ?"}, {"a": "Un atelier équipé. Il protège le coussin gonflable et contrôle la géométrie avant que la voiture ne roule.", "q": "Qui peut monter une crémaillère de direction ?"}, {"a": "Ne la faites pas monter. Vous avez 14 jours pour la retourner, selon nos conditions générales de vente.", "q": "Et si je reçois la mauvaise référence ?"}]$qx_txt$::jsonb,
    r1s_micro_seo_block = $qx_txt$<p>Une crémaillère de direction se choisit d'après le véhicule, puis d'après l'assistance, les fixations et les raccords.</p>
<p>Regardez aussi si les barres et les soufflets sont compris, ou s'il faut les ajouter à la commande.</p>$qx_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Sélectionnez votre véhicule, puis vérifiez la référence sur la fiche.',
    r1s_arg2_title = 'Assistance à vérifier',
    r1s_arg2_content = 'Hydraulique, électrique ou absente : gardez le type monté d''origine.',
    r1s_arg3_title = 'Contenu de la boîte',
    r1s_arg3_content = 'Regardez sur la fiche si les barres et les soufflets sont fournis.',
    r1s_arg4_title = 'Géométrie à contrôler',
    r1s_arg4_content = 'Elle se contrôle sur place avant de rouler. Sinon, faites transporter la voiture.'
   WHERE s.r1s_pg_id = '286';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '37' AND g.sg_pg_id = '286' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '286' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_equipementiers_line, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '37' AND g.sg_pg_id = '286')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_equipementiers_line' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '286') THEN
    RAISE EXCEPTION 'mandat QX cremailliere_direction R1 (aller) : une autre colonne a changé';
  END IF;
END
$qx_r1_aller$;
