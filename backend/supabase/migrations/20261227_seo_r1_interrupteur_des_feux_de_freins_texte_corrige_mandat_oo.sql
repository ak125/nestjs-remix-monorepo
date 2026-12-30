-- =============================================================================
-- Migration : contacteur de feux stop (gamme 806), texte servi de la page gamme R1 corrigé (mandat OO)
-- Date      : 2026-12-26
-- Scope     : public.__seo_gamme, gamme 806, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 806, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix en euros, durée sans source, réponses coupées, « OE », marques absentes de la vente,
--    guide qui promet « au meilleur prix » et une « compatibilité garantie », nom de code affiché.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; une précaution à une seule source
--    est attribuée (« selon HELLA »). Rapport du mandat OO.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_interrupteur_des_feux_de_freins_texte_corrige_mandat_oo.down.sql, à la main.
-- =============================================================================

DO $oo_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['46b22954ee7b6ceeb227d3e38bc32fc3'];
  c_apres   constant text := '2223160f716b2f75560e3c75553c4db8';
  c_guide_avant constant text := '8cae5f68456cb6fa8b2d97d886cb02e1';
  c_guide_apres constant text := '957c474c82f565c3bcd7e5437b2afae2';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '84' AND g.sg_pg_id = '806' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '806' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OO contacteur_de_feux_stop R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OO contacteur_de_feux_stop R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $oo_txt$<h2>Rôle</h2>
<p>Le contacteur de feux stop, vendu ici sous le nom d'interrupteur des feux de freins, relie la pédale de frein aux feux stop : il les commande à chaque freinage. Selon la voiture, il renseigne aussi le régulateur de vitesse et l'ABS.</p>
<p>Une pièce mal choisie ou mal réglée peut laisser les feux stop éteints ou allumés en permanence. Prenez donc la référence prévue pour votre voiture, et contrôlez les feux avant de rouler.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le contacteur de feux stop change selon la voiture. Partez donc toujours du véhicule, jamais de la seule apparence de la pièce.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les contacteurs prévus pour ce véhicule s'affichent.</li>
<li><strong>Le connecteur</strong> : la prise et le nombre de broches doivent être les mêmes que sur votre voiture.</li>
<li><strong>La forme et la fixation</strong> : le contacteur doit avoir les mêmes dimensions que l'ancien et se fixer de la même façon.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de contacteurs de feux stop</h2>
<ul>
<li><strong>Mécanique</strong> : il est placé près de la pédale de frein et suit son mouvement.</li>
<li><strong>Hydraulique</strong> : il est monté sur le circuit de frein et réagit à la pression du liquide.</li>
<li><strong>À réglage automatique ou manuel</strong> : certains contacteurs mécaniques se règlent seuls au montage, d'autres se règlent à la main selon la notice de la voiture.</li>
</ul>
<p>Reprenez le même type que sur votre voiture. Pour en savoir plus, lisez la <a href="/reference-auto/interrupteur-des-feux-de-freins">définition de l'interrupteur des feux de freins</a>.</p>

<h2>Quel est le prix d'un contacteur de feux stop ?</h2>
<p>Le prix dépend du véhicule, du type de contacteur et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Pour un changement en garage, la main-d'œuvre s'ajoute au prix de la pièce. Elle varie selon le garage et l'accès au contacteur. Demandez un devis qui sépare la pièce et la main-d'œuvre.</p>

<h2>Les marques de contacteurs de feux stop en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des contacteurs de feux stop ATE, Blue Print, Bosch, Calorstat by Vernet, Facet, Febi, NPS ou Seim. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Ampoules et fusible</strong> : faites-les contrôler avant d'acheter un contacteur. Si une seule <a href="/pieces/ampoule-feu-stop-111.html">ampoule de feu stop</a> est grillée, le contacteur n'est pas en cause.</li>
<li><strong>Contacteur d'embrayage</strong> : ne le confondez pas avec le contacteur de frein, il va sur une autre pédale. Vérifiez le nom de la pièce avant de valider.</li>
<li><strong>Feux stop en panne</strong> : ne roulez pas avant la réparation. Les conducteurs qui vous suivent ne savent plus quand vous freinez.</li>
<li><strong>Pièce neuve</strong> : selon HELLA, un contacteur à réglage automatique ne doit pas être actionné avant le montage. N'appuyez pas sur son poussoir pour l'essayer.</li>
<li><strong>Montage</strong> : il se fait contact coupé, pédale de frein au repos, sauf si la notice de la voiture demande autre chose.</li>
<li><strong>Après le montage</strong> : contrôlez les feux stop avec une deuxième personne avant de prendre la route.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel, surtout pour un contacteur hydraulique, monté sur le circuit de frein.</li>
</ul>
<p>Pour reconnaître une panne et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/interrupteur-des-feux-de-freins">conseils sur le contacteur de feux stop</a>.</p>

<h2>Commander votre contacteur de feux stop</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le contacteur de feux stop</h2>
<h3>Contacteur de feu stop et contacteur de frein : est-ce la même pièce ?</h3>
<p>Oui, les deux noms désignent la même pièce. Vous pouvez aussi la trouver sous les noms d'interrupteur de feux stop ou d'interrupteur de frein.</p>
<h3>Contacteur de feux stop ou ampoule : que faut-il commander ?</h3>
<p>Commandez le contacteur seulement si le contrôle des ampoules et du fusible ne montre rien. Ce sont deux pièces différentes : l'ampoule éclaire, le contacteur commande.</p>
<h3>Qu'est-ce qui fait varier le prix d'un contacteur de feux stop ?</h3>
<p>Le véhicule, le type de contacteur et la marque font varier le prix. En garage, le temps passé et l'accès à la pièce comptent aussi.</p>
$oo_txt$,
    sg_title = 'Interrupteur des feux de freins : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Interrupteur des feux de freins : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Interrupteur feux de freins : prix | AutoMecanik',
    sg_descrip_draft = 'Interrupteur feux de freins. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '84' AND g.sg_pg_id = '806';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OO contacteur_de_feux_stop R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les contacteurs de feux stop prévus pour lui.',
    r1s_safe_table_rows = $oo_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Connecteur", "howToCheck": "La prise et le nombre de broches doivent être les mêmes que sur votre voiture."}, {"element": "Forme et fixation", "howToCheck": "Le contacteur doit avoir les mêmes dimensions que l'ancien et la même fixation."}, {"element": "Type de contacteur", "howToCheck": "Mécanique ou hydraulique : reprenez le même que sur votre voiture."}, {"element": "Réglage", "howToCheck": "Regardez dans la notice de la voiture si le contacteur se règle seul ou à la main."}, {"element": "Ampoules et fusible", "howToCheck": "Contrôlez-les avant de commander : la panne peut venir de là."}]$oo_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $oo_txt$[{"a": "Oui, les deux noms désignent la même pièce. Vous pouvez aussi la trouver sous les noms d'interrupteur de feux stop ou d'interrupteur de frein.", "q": "Contacteur de feu stop et contacteur de frein : est-ce la même pièce ?"}, {"a": "Commandez le contacteur seulement si le contrôle des ampoules et du fusible ne montre rien. Ce sont deux pièces différentes : l'ampoule éclaire, le contacteur commande.", "q": "Contacteur de feux stop ou ampoule : que faut-il commander ?"}, {"a": "Le véhicule, le type de contacteur et la marque font varier le prix. En garage, le temps passé et l'accès à la pièce comptent aussi.", "q": "Qu'est-ce qui fait varier le prix d'un contacteur de feux stop ?"}]$oo_txt$::jsonb,
    r1s_micro_seo_block = $oo_txt$<p>Le contacteur de feux stop se choisit d'après le véhicule. Comparez ensuite le connecteur, la forme et la fixation avec ceux de votre voiture.</p>
<p>Ne le confondez pas avec l'ampoule de feu stop ni avec le contacteur d'embrayage.</p>$oo_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les contacteurs de feux stop prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'ATE, Blue Print, Bosch, Calorstat by Vernet, Facet, Febi, NPS ou Seim, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Vérifiez le réglage',
    r1s_arg4_content = 'Certains contacteurs se règlent seuls au montage, d''autres se règlent à la main selon la notice de la voiture.'
   WHERE s.r1s_pg_id = '806';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OO contacteur_de_feux_stop R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '84' AND g.sg_pg_id = '806' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '806' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OO contacteur_de_feux_stop R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '84' AND g.sg_pg_id = '806')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '806') THEN
    RAISE EXCEPTION 'mandat OO contacteur_de_feux_stop R1 (aller) : une autre colonne a changé';
  END IF;
END
$oo_r1_aller$;
