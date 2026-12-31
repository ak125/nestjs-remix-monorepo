-- =============================================================================
-- Migration : support moteur, texte servi de la page gamme R1 corrigé (mandat OV)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 247, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 247, 1 ligne : accroche, tableau, questions,
--               bloc d’introduction, quatre arguments (treize champs r1s_).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : kilométrage sans source, symptômes sur la page d’achat, « OE » ; guide qui promet
--    « au meilleur prix », « 100 % compatible », « 40 % moins cher », et cite des marques absentes de la vente.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; les adresses
--    et les phrases lues sont au dossier. Rapport du mandat OV.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_support_moteur_texte_corrige_mandat_ov.down.sql, à la main.
-- =============================================================================

DO $ov_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['af49eadbd4e1d631cd2caee16918e546'];
  c_apres   constant text := 'e965233111253140f764a6bffc5313ba';
  c_guide_avant constant text := '6630b3a89024029e0a13faaf771ddc6a';
  c_guide_apres constant text := '9fbe8370d4002607049ce9c570fdf4fd';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '30' AND g.sg_pg_id = '247' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '247' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat OV support_moteur R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat OV support_moteur R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ov_txt$<h2>Rôle</h2>
<p>Le support moteur, ou silent bloc moteur, tient le moteur en place dans la voiture. Une voiture en a plusieurs, et chacun a sa place et sa forme.</p>
<p>Deux supports du même moteur ne sont donc pas interchangeables. Partez de votre voiture, puis de la position de la pièce à changer.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Pour trouver un support moteur compatible, il faut connaître le véhicule exact, la position de la pièce et son type. La seule ressemblance ne suffit pas.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les supports prévus pour ce véhicule s'affichent.</li>
<li><strong>La position</strong> : support moteur droit ou gauche, avant ou arrière, supérieur ou inférieur. Lisez-la dans la fiche du produit et comparez-la avec la place de l'ancienne pièce.</li>
<li><strong>Le type</strong> : reprenez le même que sur votre voiture, en caoutchouc, hydraulique, piloté ou en forme de biellette.</li>
<li><strong>Les fixations</strong> : comparez la forme, le nombre de trous et leur emplacement avec ceux de l'ancien support.</li>
<li><strong>La souplesse</strong> : choisissez un support équivalent à celui d'origine. Un modèle plus dur tient mieux le moteur, mais il laisse passer davantage de vibrations.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de supports moteur</h2>
<ul>
<li><strong>Support en caoutchouc et métal</strong> : le métal se fixe sur le moteur et sur la voiture, le caoutchouc placé entre les deux filtre les secousses.</li>
<li><strong>Support moteur hydraulique</strong> : il contient en plus un liquide qui aide à amortir les vibrations. S'il perd ce liquide, il se change en entier.</li>
<li><strong>Support piloté, ou actif</strong> : sur certaines voitures, sa souplesse change pendant la conduite. Vérifiez que le branchement est le même que sur l'ancienne pièce.</li>
<li><strong>La biellette de support moteur</strong> : aussi appelée biellette anti-couple ou « os de chien », elle retient le moteur quand il veut basculer à l'accélération. On la trouve parfois sous le nom de support moteur inférieur.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/support-moteur">définition du support moteur</a>.</p>

<h2>Quel est le prix d'un support moteur ?</h2>
<p>Le prix dépend du véhicule, du type de support et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Un support hydraulique ou piloté est plus complexe qu'un support en caoutchouc : comparez toujours deux pièces du même type et de la même position.</p>
<p>Pour un changement en garage, la main-d'œuvre s'ajoute au prix de la pièce. Elle varie selon le garage et l'accès au support. Demandez un devis qui sépare la pièce et la main-d'œuvre.</p>

<h2>Les marques de supports moteur en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des supports moteur Corteco, Febi, Hutchinson, MGA ou Sasic. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Bonne position</strong> : repérez le support à changer sur la voiture avant de valider. Le même moteur en a plusieurs, et ils se ressemblent parfois.</li>
<li><strong>Support de boîte de vitesses</strong> : c'est une autre pièce, placée du côté de la boîte. Les deux ne sont pas interchangeables. Si c'est elle qu'il vous faut, voyez les <a href="/pieces/support-de-boite-vitesse-249.html">supports de boîte de vitesses</a>.</li>
<li><strong>Autres supports et biellette</strong> : faites-les contrôler avant de commander. Un support abîmé fait travailler davantage les autres.</li>
<li><strong>Fuite d'huile</strong> : faites-la réparer avant de poser un support neuf, car l'huile abîme le caoutchouc.</li>
<li><strong>Support fendu ou cassé</strong> : ne continuez pas à rouler ainsi. Le moteur bouge davantage et peut abîmer les durites, l'échappement ou la transmission.</li>
<li><strong>Montage</strong> : le moteur doit rester soutenu du début à la fin. Ne travaillez jamais sous une voiture ou un moteur tenus par un cric seul.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel.</li>
</ul>
<p>Pour reconnaître une panne et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/support-moteur">conseils sur le support moteur</a>.</p>

<h2>Commander votre support moteur</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le support moteur</h2>
<h3>Support moteur droit, gauche ou inférieur : lequel commander ?</h3>
<p>Commandez celui qui occupe la même place que la pièce à changer. Les supports droit, gauche et inférieur d'un même moteur n'ont en général ni la même forme ni les mêmes fixations.</p>
<h3>Support moteur ou silent bloc moteur : est-ce la même pièce ?</h3>
<p>Oui, les deux noms désignent la même pièce. La biellette anti-couple fait aussi partie des supports du moteur, mais elle se commande à part.</p>
<h3>Quelle marque de support moteur choisir ?</h3>
<p>Choisissez d'abord une référence prévue pour votre voiture, à la bonne position et du même type. Comparez ensuite les marques proposées et leur prix.</p>
<h3>Faut-il commander tous les supports moteur en même temps ?</h3>
<p>Pas forcément, mais faites-les tous contrôler. Commandez ensemble ceux qui sont abîmés : le moteur n'est alors à soutenir qu'une fois.</p>
<h3>Qu'est-ce qui fait varier le prix d'un support moteur ?</h3>
<p>Le véhicule, la position, le type de support et la marque font varier le prix. En garage, le temps passé et l'accès à la pièce comptent aussi.</p>$ov_txt$,
    sg_title = 'Support moteur : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Support moteur : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Support moteur : prix, marques et compatibilité | AutoMecanik',
    sg_descrip_draft = 'Support moteur. Febi. Sélectionnez votre véhicule pour voir les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '30' AND g.sg_pg_id = '247';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OV support_moteur R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les supports moteur prévus pour lui.',
    r1s_safe_table_rows = $ov_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Position", "howToCheck": "Droite, gauche, avant, arrière, supérieure ou inférieure : reprenez celle de l'ancienne pièce."}, {"element": "Type", "howToCheck": "Caoutchouc, hydraulique, piloté ou biellette : gardez le même type."}, {"element": "Fixations", "howToCheck": "La forme et l'emplacement des trous doivent être les mêmes que sur l'ancien support."}, {"element": "Souplesse", "howToCheck": "Choisissez un support équivalent à celui d'origine."}, {"element": "Support de boîte de vitesses", "howToCheck": "C'est une autre pièce : ne la confondez pas avec le support moteur."}]$ov_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $ov_txt$[{"a": "Commandez celui qui occupe la même place que la pièce à changer. Les supports droit, gauche et inférieur d'un même moteur n'ont en général ni la même forme ni les mêmes fixations.", "q": "Support moteur droit, gauche ou inférieur : lequel commander ?"}, {"a": "Oui, les deux noms désignent la même pièce. La biellette anti-couple fait aussi partie des supports du moteur, mais elle se commande à part.", "q": "Support moteur ou silent bloc moteur : est-ce la même pièce ?"}, {"a": "Choisissez d'abord une référence prévue pour votre voiture, à la bonne position et du même type. Comparez ensuite les marques proposées et leur prix.", "q": "Quelle marque de support moteur choisir ?"}, {"a": "Pas forcément, mais faites-les tous contrôler. Commandez ensemble ceux qui sont abîmés : le moteur n'est alors à soutenir qu'une fois.", "q": "Faut-il commander tous les supports moteur en même temps ?"}, {"a": "Le véhicule, la position, le type de support et la marque font varier le prix. En garage, le temps passé et l'accès à la pièce comptent aussi.", "q": "Qu'est-ce qui fait varier le prix d'un support moteur ?"}]$ov_txt$::jsonb,
    r1s_micro_seo_block = $ov_txt$<p>Le support moteur se choisit d'après le véhicule, puis d'après sa position et son type. Comparez ensuite les fixations avec celles de l'ancienne pièce.</p>
<p>Ne le confondez pas avec le support de boîte de vitesses.</p>$ov_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les supports moteur prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Corteco, Febi, Hutchinson, MGA ou Sasic, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Comparez la position',
    r1s_arg4_content = 'Un même moteur a plusieurs supports : reprenez la même position et le même type que l''ancienne pièce.'
   WHERE s.r1s_pg_id = '247';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat OV support_moteur R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '30' AND g.sg_pg_id = '247' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '247' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat OV support_moteur R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '30' AND g.sg_pg_id = '247')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '247') THEN
    RAISE EXCEPTION 'mandat OV support_moteur R1 (aller) : une autre colonne a changé';
  END IF;
END
$ov_r1_aller$;
