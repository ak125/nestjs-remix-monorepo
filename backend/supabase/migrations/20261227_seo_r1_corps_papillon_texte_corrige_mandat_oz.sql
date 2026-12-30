-- =============================================================================
-- Migration : corps papillon (gamme 158), texte servi de la page gamme R1 corrigé (mandat OZ)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 158, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 158, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : guide qui promet « au meilleur prix », « 40 % moins cher », prix en euros,
--    classement de marques, marques absentes de la vente, réponses coupées, nom de code affiché, liens morts.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat OZ.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_corps_papillon_texte_corrige_mandat_oz.down.sql, à la main.
-- =============================================================================

DO $oz_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['9da0d15d00b3ad48d4ec59fb2c362ac3'];
  c_apres   constant text := '0c0003ae535bf300fb0b60c30d1a9759';
  c_guide_avant constant text := '2cedbc4f4ec7fb5c4e9ea1189d61ae0b';
  c_guide_apres constant text := '1eed78e7518d6f26ea2f8ad481f8ab37';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '23' AND g.sg_pg_id = '158' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '158' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OZ corps_papillon R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $oz_txt$<h2>Rôle</h2>
<p>Le boîtier papillon dose l'air envoyé au moteur. On l'appelle aussi corps papillon, corps de papillon ou corps d'accélérateur : c'est la même pièce.</p>
<p>Chaque boîtier est prévu pour un moteur précis. Une pièce qui se ressemble peut ne pas se fixer, ne pas se brancher ou mal fonctionner. Partez donc de votre voiture, puis de sa motorisation exacte.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux voitures du même modèle peuvent avoir un boîtier papillon différent si leur moteur n'est pas le même. La seule apparence de la pièce ne suffit pas.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les boîtiers papillon prévus pour ce véhicule s'affichent.</li>
<li><strong>La commande</strong> : regardez si un câble arrive sur la pièce ou si elle est seulement électrique.</li>
<li><strong>Le diamètre et les fixations</strong> : le diamètre du conduit et la place des trous de vis doivent être les mêmes que sur l'ancienne pièce.</li>
<li><strong>Le connecteur</strong> : comparez sa forme et son nombre de broches.</li>
<li><strong>Les raccords</strong> : certains boîtiers reçoivent de petits tuyaux d'air ou de liquide de refroidissement. Leur nombre et leur place doivent correspondre.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de boîtiers papillon</h2>
<ul>
<li><strong>À câble</strong> : un câble relie la pédale d'accélérateur au papillon. On le trouve surtout sur les voitures anciennes.</li>
<li><strong>Électrique, ou motorisé</strong> : un petit moteur ouvre le papillon, sur ordre du calculateur du moteur.</li>
<li><strong>À câble avec moteur de ralenti</strong> : le câble sert à accélérer et un petit moteur électrique règle le ralenti.</li>
<li><strong>Pour moteur diesel</strong> : il aide surtout à recycler les gaz d'échappement et à arrêter le moteur sans secousse. Il ne remplace pas celui d'un moteur essence.</li>
</ul>
<p>Reprenez le même type que sur votre voiture. Pour en savoir plus, lisez la <a href="/reference-auto/corps-papillon">définition du boîtier papillon</a>.</p>

<h2>Quel est le prix d'un boîtier papillon ?</h2>
<p>Le prix dépend du véhicule, du type de commande et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Comptez aussi le joint, s'il n'est pas fourni. En garage, la main-d'œuvre et le réglage avec un outil de diagnostic s'ajoutent. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de boîtiers papillon en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des boîtiers papillon Bosch, Facet, Febi, Magneti Marelli ou VDO. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Panne à confirmer</strong> : faites lire les codes défaut avant d'acheter. Un simple encrassement, une fuite d'air, un <a href="/pieces/debitmetre-d-air-3927.html">débitmètre d'air</a> ou une <a href="/pieces/vanne-egr-1145.html">vanne EGR</a> en panne peuvent donner les mêmes signes.</li>
<li><strong>Joint neuf</strong> : ne remontez jamais l'ancien. Regardez dans la fiche du produit si le joint est fourni.</li>
<li><strong>Apprentissage</strong> : après le montage, le calculateur doit souvent apprendre les positions du nouveau papillon. Selon la voiture, il faut un outil de diagnostic : vérifiez-le avant de commencer.</li>
<li><strong>Papillon motorisé</strong> : ne le forcez pas et ne l'ouvrez pas à la main. Ne mettez jamais les doigts dans le conduit quand le contact est mis : le volet peut bouger d'un coup et vous blesser.</li>
<li><strong>Montage</strong> : il se fait contact coupé, batterie débranchée et moteur froid, avec des gants et des lunettes.</li>
<li><strong>Nettoyant</strong> : prenez un produit prévu pour les boîtiers papillon. Il s'enflamme facilement : utilisez-le moteur froid, loin de toute flamme et des enfants, dans un endroit aéré.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel, surtout si vous n'avez pas l'outil de diagnostic demandé.</li>
</ul>
<p>Pour reconnaître une panne, nettoyer la pièce et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/corps-papillon">conseils sur le corps papillon</a>.</p>

<h2>Commander votre boîtier papillon</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le boîtier papillon</h2>
<h3>Boîtier papillon ou corps papillon : est-ce la même pièce ?</h3>
<p>Oui, ces deux noms désignent la même pièce. Les catalogues écrivent aussi corps de papillon ou corps d'accélérateur.</p>
<h3>Le capteur de position est-il compris avec le boîtier papillon ?</h3>
<p>Souvent, mais pas toujours : regardez la fiche du produit. Ce capteur indique au calculateur l'ouverture du papillon. Sur beaucoup de voitures, il fait partie du boîtier.</p>
<h3>Essence ou diesel : le boîtier papillon est-il le même ?</h3>
<p>Non, les deux n'ont pas le même rôle et ne s'échangent pas. Choisissez toujours celui qui est prévu pour votre motorisation exacte.</p>
<h3>Qu'est-ce qui fait varier le prix d'un boîtier papillon ?</h3>
<p>Le véhicule, le type de commande et la marque font varier le prix. Le joint, la main-d'œuvre d'un garage et le réglage avec un outil de diagnostic peuvent s'y ajouter.</p>$oz_txt$,
    sg_title = 'Boîtier papillon : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Boîtier papillon : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Boîtier papillon : prix, marques et compatibilité | AutoMecanik',
    sg_descrip_draft = 'Boîtier papillon. Bosch, VDO. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '23' AND g.sg_pg_id = '158';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les boîtiers papillon prévus pour lui.',
    r1s_safe_table_rows = $oz_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Commande", "howToCheck": "À câble ou électrique : reprenez le même type que sur votre voiture."}, {"element": "Diamètre et fixations", "howToCheck": "Le diamètre du conduit et les trous de vis doivent être les mêmes que sur l'ancienne pièce."}, {"element": "Connecteur", "howToCheck": "Comparez sa forme et son nombre de broches."}, {"element": "Raccords", "howToCheck": "Comparez le nombre et la place des tuyaux d'air ou de liquide de refroidissement."}, {"element": "Joint", "howToCheck": "Regardez s'il est fourni. L'ancien ne se remonte pas."}]$oz_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $oz_txt$[{"a": "Oui, ces deux noms désignent la même pièce. Les catalogues écrivent aussi corps de papillon ou corps d'accélérateur.", "q": "Boîtier papillon ou corps papillon : est-ce la même pièce ?"}, {"a": "Souvent, mais pas toujours : regardez la fiche du produit. Ce capteur indique au calculateur l'ouverture du papillon. Sur beaucoup de voitures, il fait partie du boîtier.", "q": "Le capteur de position est-il compris avec le boîtier papillon ?"}, {"a": "Non, les deux n'ont pas le même rôle et ne s'échangent pas. Choisissez toujours celui qui est prévu pour votre motorisation exacte.", "q": "Essence ou diesel : le boîtier papillon est-il le même ?"}, {"a": "Le véhicule, le type de commande et la marque font varier le prix. Le joint, la main-d'œuvre d'un garage et le réglage avec un outil de diagnostic peuvent s'y ajouter.", "q": "Qu'est-ce qui fait varier le prix d'un boîtier papillon ?"}]$oz_txt$::jsonb,
    r1s_micro_seo_block = $oz_txt$<p>Le boîtier papillon se choisit d'après le véhicule et sa motorisation exacte. Comparez ensuite la commande, le diamètre, le connecteur et les raccords avec ceux de l'ancienne pièce.</p>
<p>Ne le confondez pas avec le capteur de position du papillon, plus petit, qui se fixe parfois sur le côté du boîtier.</p>$oz_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les boîtiers papillon prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Bosch, Facet, Febi, Magneti Marelli ou VDO, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Pensez à l''apprentissage',
    r1s_arg4_content = 'Après le montage, le calculateur doit souvent apprendre les positions du nouveau papillon. Il faut parfois un outil de diagnostic.'
   WHERE s.r1s_pg_id = '158';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '23' AND g.sg_pg_id = '158' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '158' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '23' AND g.sg_pg_id = '158')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '158') THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon R1 (aller) : une autre colonne a changé';
  END IF;
END
$oz_r1_aller$;
