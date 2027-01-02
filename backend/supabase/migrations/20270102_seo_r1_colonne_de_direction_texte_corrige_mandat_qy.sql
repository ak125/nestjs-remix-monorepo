-- =============================================================================
-- Migration : colonne de direction (gamme 1211), texte servi de la page gamme R1 corrigé (mandat QY)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme, gamme 1211, 1 ligne : sg_content ;
--               sg_descrip (description de secours, qui promettait une compatibilité) ; sg_title réécrit à l’identique ;
--               public.__seo_r1_gamme_slots, gamme 1211, 1 ligne : sous-titre, ligne des marques, critères, questions,
--               bloc court, phrase des pièces voisines et quatre arguments du guide.
--               Aucun DDL, aucun DELETE. Titre Google (sg_title_draft), H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : durée de vie sans deux sources, promesses de prix et de compatibilité, marques citées, noms de code,
--    mots sans accents, liens sans numéro, symptômes de la page conseils.
-- TEXTE : sources de chaque consigne, une par une, dans le dossier du mandat QY.
-- ORDRE : seule, avant ou après la R3, les textes Google et le grand titre.
-- GARDE : md5 des trois textes et des quatorze champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r1_colonne_de_direction_texte_corrige_mandat_qy.down.sql, à la main.
-- =============================================================================

DO $qy_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 1er janvier 2027.
  c_avant   constant text[] := ARRAY['dad0057db37532fa63ed7cdfc2fec0ee'];
  c_apres   constant text := '5cdd8e57bc9814090f5c0d1aea85a13e';
  c_guide_avant constant text := '84db1cc6fa46a2d3e9ab974f6946be73';
  c_guide_apres constant text := '7be27b89372a564ce5d8fac9c22d4668';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '95' AND g.sg_pg_id = '1211' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_equipementiers_line, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_equipementiers_line' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1211' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QY colonne_direction R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qy_txt$<h2>Rôle</h2>
<p>Entre le volant et la <a href="/pieces/cremailliere-de-direction-286.html">crémaillère de direction</a>, il faut une liaison solide : c'est la colonne. Elle porte aussi le volant, son réglage et souvent l'antivol.</p>
<p>C'est une pièce de sécurité, propre à chaque modèle de voiture. Elle se choisit donc avec la référence, jamais d'après une photo.</p>

<h2>Trouver la bonne référence de colonne de direction</h2>
<p>Deux colonnes qui se ressemblent peuvent avoir des connecteurs ou une assistance différents. Vérifiez ces points :</p>
<ul>
<li><strong>Votre véhicule</strong> : sélectionnez la marque, le modèle, l'année et la motorisation exacte. Vérifiez ensuite la référence et l'assistance sur la fiche du produit.</li>
<li><strong>La référence d'origine</strong> : demandez-la à un atelier. Ne démontez ni le volant ni les habillages pour la lire : le coussin gonflable est juste à côté.</li>
<li><strong>L'assistance</strong> : avec ou sans moteur électrique sur la colonne, gardez le type d'origine.</li>
<li><strong>Le réglage du volant</strong> : fixe, en hauteur, ou en hauteur et en profondeur : il doit être le même.</li>
<li><strong>Les fixations et les connecteurs</strong> : comparez la fiche du produit avec les renseignements donnés par l'atelier.</li>
<li><strong>La carte grise</strong> : elle sert en cas de doute. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de colonnes de direction</h2>
<p>Le type dépend de ce qui est monté d'origine sur votre voiture :</p>
<ul>
<li><strong>Sans moteur électrique</strong> : la colonne transmet seulement le mouvement du volant. Si la voiture a une assistance, celle-ci se trouve ailleurs, par exemple sur la crémaillère.</li>
<li><strong>À assistance électrique</strong> : un moteur et des capteurs sont fixés sur la colonne. L'atelier peut devoir la programmer ou l'étalonner.</li>
<li><strong>Réglable</strong> : le volant se règle en hauteur, parfois aussi en profondeur.</li>
<li><strong>Avec ou sans arbre intermédiaire</strong> : l'arbre du bas et son cardan sont fournis avec certaines références, pas avec d'autres.</li>
</ul>
<p>Le vocabulaire est expliqué dans la <a href="/reference-auto/colonne-de-direction">définition de la colonne de direction</a>.</p>

<h2>Quel est le prix d'une colonne de direction ?</h2>
<p>Le prix d'une colonne de direction dépend de votre voiture, de l'assistance, de la marque et des pièces livrées avec elle. Choisissez votre véhicule pour voir le prix sur chaque fiche.</p>
<p>Ajoutez la main-d'œuvre de l'atelier et, selon la voiture, les vis neuves, la programmation et l'étalonnage. Demandez un devis qui détaille chaque poste.</p>

<h2>Les marques de colonnes de direction</h2>
<p>Les marques proposées s'affichent une fois votre véhicule choisi. Elles changent d'une voiture à l'autre. Comparez d'abord la référence et l'assistance, le prix ensuite.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Coussin gonflable</strong> : il peut se déclencher pendant le travail et tuer. N'y touchez pas : seul un professionnel formé peut le retirer.</li>
<li><strong>Atelier</strong> : prévoyez-le dès le départ, pour tout le travail. Ne montez pas la colonne vous-même.</li>
<li><strong>Programmation</strong> : demandez à l'atelier s'il a l'outil de diagnostic adapté à votre voiture, surtout pour une colonne à assistance électrique.</li>
<li><strong>Antivol</strong> : demandez à l'atelier s'il est fourni, repris de l'ancienne colonne ou à coder avec la voiture.</li>
<li><strong>Vis et écrous</strong> : demandez à l'atelier lesquels doivent être neufs.</li>
<li><strong>À la livraison</strong> : faites comparer la colonne reçue avec la référence d'origine avant tout démontage.</li>
<li><strong>Sécurité</strong> : si la direction durcit, a du jeu, même léger, ou craque, arrêtez-vous en lieu sûr. Ne repartez pas et ne roulez pas en attendant la pièce. Faites remorquer la voiture jusqu'à un atelier.</li>
</ul>

<h2>Commander votre colonne de direction</h2>
<p>Choisissez le véhicule, contrôlez la référence, l'assistance et le contenu, puis ajoutez la colonne au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours pour retourner une pièce, selon nos <a href="/legal/cgv">conditions générales de vente</a>.</p>
<p>Pièces voisines : <a href="/pieces/neiman-1367.html">neiman</a>, <a href="/pieces/rotule-de-direction-2066.html">rotule de direction</a> et <a href="/pieces/barre-de-direction-285.html">barre de direction</a>.</p>

<h2>Questions fréquentes sur la colonne de direction</h2>
<h3>Où lire la référence de la colonne de direction ?</h3>
<p>Un atelier peut la relever sur la pièce d'origine ou la rechercher à partir du VIN. Ne démontez rien autour du volant pour la trouver : le coussin gonflable peut se déclencher.</p>
<h3>Le cardan est-il fourni avec la colonne de direction ?</h3>
<p>Cela dépend de la référence. Cherchez le contenu sur la fiche du produit et, s'il n'y figure pas, demandez avant de commander.</p>
<h3>Peut-on monter une colonne avec une autre assistance ?</h3>
<p>Non. Les fixations, les connecteurs et l'électronique peuvent être différents. Commandez le type monté d'origine.</p>
<h3>Faut-il programmer une colonne de direction neuve ?</h3>
<p>Cela dépend de la voiture. Certaines demandent d'étalonner le capteur d'angle du volant ou de programmer la pièce. Demandez à l'atelier, avant de commander, s'il a l'outil adapté.</p>$qy_txt$,
    sg_title = 'Colonne de direction : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Colonne de direction : sélectionnez votre véhicule, puis vérifiez la référence et l''assistance sur la fiche. Expédié sous 24-48h.'
   WHERE g.sg_id = '95' AND g.sg_pg_id = '1211';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Sélectionnez votre véhicule, puis vérifiez la référence et l''assistance sur la fiche du produit.',
    r1s_equipementiers_line = 'Les marques proposées s''affichent après le choix du véhicule.',
    r1s_safe_table_rows = $qy_txt$[{"icon": null, "element": "Référence", "howToCheck": "Comparez la référence d'origine, donnée par l'atelier, avec celle de la fiche du produit."}, {"icon": null, "element": "Assistance", "howToCheck": "Avec ou sans moteur électrique sur la colonne : gardez le type d'origine."}, {"icon": null, "element": "Réglage du volant", "howToCheck": "Fixe, en hauteur, ou en hauteur et en profondeur : il doit être le même."}, {"icon": null, "element": "Connecteurs et fixations", "howToCheck": "Comparez la fiche avec les renseignements de l'atelier. Ne démontez rien autour du coussin gonflable."}, {"icon": null, "element": "Arbre et cardan", "howToCheck": "Cherchez sur la fiche du produit s'ils sont fournis. Sinon, demandez avant de commander."}, {"icon": null, "element": "Programmation", "howToCheck": "Demandez à l'atelier si votre voiture l'exige et s'il peut la faire."}]$qy_txt$::jsonb,
    r1s_family_cross_sell_intro = 'Ces pièces travaillent avec la colonne. Vérifiez chaque référence pour votre véhicule.',
    r1s_faq = $qy_txt$[{"a": "Choisissez votre véhicule et sa motorisation exacte, puis vérifiez la référence et l'assistance sur la fiche. L'atelier peut confirmer la référence d'origine. Ne démontez rien autour du volant.", "q": "Comment trouver la bonne colonne de direction ?"}, {"a": "Celle du type monté d'origine. L'une ne remplace pas l'autre.", "q": "Avec ou sans assistance électrique : laquelle commander ?"}, {"a": "Pas toujours. Cherchez le contenu sur la fiche du produit et, s'il manque, demandez avant de commander.", "q": "La colonne est-elle livrée avec son cardan ?"}, {"a": "Un atelier, avec un professionnel formé au coussin gonflable. Ce coussin peut se déclencher et tuer : ne faites pas ce travail vous-même.", "q": "Qui peut monter une colonne de direction ?"}, {"a": "Ne la faites pas monter. Vous avez 14 jours pour la retourner, selon nos conditions générales de vente.", "q": "Et si je reçois la mauvaise référence ?"}]$qy_txt$::jsonb,
    r1s_micro_seo_block = $qy_txt$<p>Une colonne de direction se choisit d'après le véhicule, puis d'après l'assistance, le réglage du volant et les connecteurs.</p>
<p>Regardez aussi si l'arbre intermédiaire, le cardan et l'antivol sont compris, ou si l'atelier doit reprendre ceux d'origine.</p>$qy_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Sélectionnez votre véhicule, puis vérifiez la référence sur la fiche.',
    r1s_arg2_title = 'Assistance à vérifier',
    r1s_arg2_content = 'Avec ou sans moteur électrique : gardez le type monté d''origine.',
    r1s_arg3_title = 'Contenu de la boîte',
    r1s_arg3_content = 'Regardez sur la fiche si l''arbre, le cardan et l''antivol sont fournis.',
    r1s_arg4_title = 'Pose en atelier',
    r1s_arg4_content = 'Le coussin gonflable peut se déclencher et tuer. Seul un professionnel formé peut y toucher.'
   WHERE s.r1s_pg_id = '1211';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '95' AND g.sg_pg_id = '1211' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1211' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_equipementiers_line, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '95' AND g.sg_pg_id = '1211')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_equipementiers_line' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1211') THEN
    RAISE EXCEPTION 'mandat QY colonne_direction R1 (aller) : une autre colonne a changé';
  END IF;
END
$qy_r1_aller$;
