-- =============================================================================
-- Migration : thermostat (gamme 316), texte servi de la page gamme R1 corrigé (mandat PD)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 316, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 316, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : guide qui promet « au meilleur prix », températures, kilométrages et dates sans deux sources,
--    classement de marques, marques absentes de la vente, réponses coupées, nom de code affiché, liens sans numéro.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat PD.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_thermostat_texte_corrige_mandat_pd.down.sql, à la main.
-- =============================================================================

DO $pd_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['5ff84009bc75d267b5fb1808557696c3'];
  c_apres   constant text := '8c1bd9877f66941450b77fd5c730ded7';
  c_guide_avant constant text := 'e417a6ece5eed0d85a921cf9f821562a';
  c_guide_apres constant text := '15e380972ad62d58c5ba1965c6218670';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '46' AND g.sg_pg_id = '316' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '316' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PD thermostat R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PD thermostat R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pd_txt$<h2>Rôle</h2>
<p>Le thermostat de voiture, ou calorstat, règle la température du moteur. Il laisse passer plus ou moins de liquide de refroidissement vers le radiateur. On l'appelle aussi thermostat d'eau.</p>
<p>Il ne s'agit ni du thermostat de chauffage d'une maison, ni de la commande de chauffage de l'habitacle. Chaque moteur demande un thermostat précis : partez donc de votre voiture, puis de sa motorisation exacte.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux voitures du même modèle peuvent avoir un thermostat différent si leur moteur n'est pas le même. La seule apparence de la pièce ne suffit pas.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte, essence ou diesel, dans le sélecteur. Seuls les thermostats prévus pour ce véhicule s'affichent.</li>
<li><strong>La température d'ouverture</strong> : elle est souvent gravée sur le thermostat. Reprenez celle prévue par le constructeur.</li>
<li><strong>La forme et le diamètre</strong> : le thermostat doit entrer dans son logement sans jeu et sans forcer.</li>
<li><strong>Le boîtier</strong> : s'il est vendu avec le thermostat, comparez les raccords des durites, les trous de fixation et les prises électriques.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de thermostats</h2>
<ul>
<li><strong>Thermostat seul</strong> : il se place dans le boîtier déjà monté sur le moteur.</li>
<li><strong>Thermostat avec boîtier</strong> : les deux forment un seul bloc, à remplacer en entier.</li>
<li><strong>Thermostat mécanique</strong> : une cire sensible à la chaleur l'ouvre et le ferme, sans prise électrique.</li>
<li><strong>Thermostat piloté</strong> : le calculateur du moteur commande aussi son ouverture, par une prise électrique.</li>
</ul>
<p>Reprenez le type monté sur votre voiture. Un thermostat mécanique et un thermostat piloté ne se choisissent pas l'un pour l'autre.</p>

<h2>Quel est le prix d'un thermostat de voiture ?</h2>
<p>Le prix d'un thermostat dépend du véhicule, du type de thermostat et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Comptez aussi le joint, s'il n'est pas fourni, et le liquide de refroidissement. En garage, la main-d'œuvre s'ajoute et varie selon l'accès à la pièce.</p>

<h2>Les marques de thermostats en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment Blue Print, Calorstat by Vernet, Elring, Facet, Febi, Gates, NPS, NRF ou Sasic. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Moteur froid</strong> : n'ouvrez jamais le circuit de refroidissement moteur chaud. Le liquide sous pression peut jaillir et vous brûler.</li>
<li><strong>Moteur qui surchauffe</strong> : ne roulez pas en attendant la pièce. Faites contrôler ou remorquer la voiture.</li>
<li><strong>Joint</strong> : prévoyez un joint neuf à chaque démontage.</li>
<li><strong>Liquide de refroidissement</strong> : il est toxique. Récupérez-le, gardez-le loin des enfants et des animaux, puis portez-le en déchetterie.</li>
<li><strong>Purge</strong> : l'air doit sortir du circuit après la pose, sinon le moteur peut surchauffer. Suivez la notice de votre voiture.</li>
<li><strong>Doute sur la pose</strong> : confiez-la à un professionnel.</li>
</ul>
<p>Les étapes sont détaillées dans nos <a href="/blog-pieces-auto/conseils/thermostat">conseils pour changer le thermostat</a>. Selon l'état du circuit, regardez aussi la <a href="/pieces/pompe-a-eau-1260.html">pompe à eau</a>, le <a href="/pieces/radiateur-de-refroidissement-470.html">radiateur de refroidissement</a> et les <a href="/pieces/durite-de-refroidissement-475.html">durites</a>.</p>

<h2>Commander votre thermostat</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le thermostat</h2>
<h3>Comment trouver la référence de mon thermostat ?</h3>
<p>Choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur : seuls les thermostats prévus pour ce véhicule s'affichent. Comparez ensuite la température d'ouverture, le diamètre et la forme avec ceux de l'ancien.</p>
<h3>Le joint est-il fourni avec le thermostat ?</h3>
<p>Pas toujours : regardez la fiche du produit avant de commander. S'il n'est pas fourni, ajoutez à votre panier le joint prévu pour votre voiture, car l'ancien ne se remonte pas.</p>
<h3>Faut-il commander le thermostat seul ou avec son boîtier ?</h3>
<p>Commandez la même forme que celle montée sur votre voiture. Sur certains moteurs, le thermostat est vendu seul ; sur d'autres, il forme un seul bloc avec son boîtier.</p>
<h3>Qu'est-ce qui fait varier le prix d'un thermostat de voiture ?</h3>
<p>Le véhicule, le type de thermostat et la marque font varier le prix. Un boîtier complet ou un thermostat piloté compte plus de pièces qu'un thermostat seul. Le joint, le liquide de refroidissement et la main-d'œuvre d'un garage s'y ajoutent.</p>$pd_txt$,
    sg_title = 'Thermostat : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Thermostat : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Thermostat : prix, marques et compatibilité | AutoMecanik',
    sg_descrip_draft = 'Thermostat. Gates. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '46' AND g.sg_pg_id = '316';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PD thermostat R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les thermostats prévus pour lui.',
    r1s_safe_table_rows = $pd_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Température d'ouverture", "howToCheck": "Elle est souvent gravée sur le thermostat. Reprenez celle prévue par le constructeur."}, {"element": "Forme et diamètre", "howToCheck": "Le thermostat neuf doit entrer dans le même logement que l'ancien."}, {"element": "Boîtier", "howToCheck": "Regardez si votre voiture demande le thermostat seul ou le bloc complet."}, {"element": "Prise électrique", "howToCheck": "Si l'ancien thermostat ou son boîtier en a une, le nouveau doit avoir la même."}, {"element": "Joint", "howToCheck": "Regardez s'il est fourni, sinon commandez celui prévu pour votre voiture."}]$pd_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pd_txt$[{"a": "Choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur : seuls les thermostats prévus pour ce véhicule s'affichent. Comparez ensuite la température d'ouverture, le diamètre et la forme avec ceux de l'ancien.", "q": "Comment trouver la référence de mon thermostat ?"}, {"a": "Pas toujours : regardez la fiche du produit avant de commander. S'il n'est pas fourni, ajoutez à votre panier le joint prévu pour votre voiture, car l'ancien ne se remonte pas.", "q": "Le joint est-il fourni avec le thermostat ?"}, {"a": "Commandez la même forme que celle montée sur votre voiture. Sur certains moteurs, le thermostat est vendu seul ; sur d'autres, il forme un seul bloc avec son boîtier.", "q": "Faut-il commander le thermostat seul ou avec son boîtier ?"}, {"a": "Le véhicule, le type de thermostat et la marque font varier le prix. Un boîtier complet ou un thermostat piloté compte plus de pièces qu'un thermostat seul. Le joint, le liquide de refroidissement et la main-d'œuvre d'un garage s'y ajoutent.", "q": "Qu'est-ce qui fait varier le prix d'un thermostat de voiture ?"}]$pd_txt$::jsonb,
    r1s_micro_seo_block = $pd_txt$<p>Le thermostat du moteur se choisit d'après le véhicule et sa motorisation exacte. Comparez ensuite la température d'ouverture, la forme et la prise électrique avec celles de l'ancienne pièce.</p>
<p>Le calorstat est la même pièce : seul le nom change. Le thermostat de chauffage d'une maison n'a rien à voir.</p>$pd_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les thermostats prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Calorstat by Vernet, Facet, Febi ou Gates, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Pensez au joint',
    r1s_arg4_content = 'Le thermostat se remonte avec un joint neuf, et le circuit se purge après la pose.'
   WHERE s.r1s_pg_id = '316';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PD thermostat R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '46' AND g.sg_pg_id = '316' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '316' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PD thermostat R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '46' AND g.sg_pg_id = '316')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '316') THEN
    RAISE EXCEPTION 'mandat PD thermostat R1 (aller) : une autre colonne a changé';
  END IF;
END
$pd_r1_aller$;
