-- =============================================================================
-- Migration : poulie d'arbre à cames (gamme 1067), texte servi de la page gamme R1 corrigé (mandat PP)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 1067, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 1067, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : guide qui promet « au meilleur prix », « 100 % compatible », « 40 % moins cher »,
--    kilométrage sans deux sources, classement de marques, marques absentes de la vente, noms de code affichés, liens retirés du site.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat PP.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_poulie_d_arbre_a_came_texte_corrige_mandat_pp.down.sql, à la main.
-- =============================================================================

DO $pp_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['b301f1345a3d03460b47ba0bc39eea3c'];
  c_apres   constant text := '9f4e35cdcf3a95880e6806c778406170';
  c_guide_avant constant text := '5a2ca0c259dc2973bb2dad6c3bdd46f6';
  c_guide_apres constant text := '4e10682158ef636937b61bc36a5d27ca';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '91' AND g.sg_pg_id = '1067' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1067' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PP poulie_arbre_a_came R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pp_txt$<h2>Rôle</h2>
<p>La poulie d'arbre à cames est la roue dentée par laquelle la courroie de distribution entraîne l'arbre à cames. Sur certains moteurs, un déphaseur est monté à sa place.</p>
<p>Son nombre de dents, sa fixation et ses repères changent d'un moteur à l'autre. Une référence prévue pour un autre moteur peut ne pas se monter ou décaler la distribution. Partez donc de votre voiture, puis de sa motorisation exacte.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux voitures du même modèle peuvent avoir une poulie d'arbre à cames différente si leur moteur n'est pas le même. Le diamètre seul ne suffit pas.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seules les poulies prévues pour ce véhicule s'affichent.</li>
<li><strong>Le type</strong> : regardez si votre moteur a une poulie simple ou un déphaseur, et reprenez le même.</li>
<li><strong>Le côté</strong> : sur un moteur à deux arbres à cames, vérifiez s'il vous faut la poulie d'admission ou celle d'échappement.</li>
<li><strong>Les dents</strong> : comparez leur nombre, leur forme et leur largeur avec ceux de l'ancienne poulie.</li>
<li><strong>La fixation</strong> : le trou central, les trous de vis, l'ergot de position et les repères doivent être à la même place.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de poulies d'arbre à cames : laquelle choisir ?</h2>
<ul>
<li><strong>Poulie simple</strong> : elle entraîne l'arbre à cames sans changer son réglage.</li>
<li><strong>Poulie déphaseur</strong>, ou déphaseur d'arbre à cames : elle avance ou retarde l'arbre à cames pendant que le moteur tourne, grâce à la pression d'huile.</li>
<li><strong>Poulie d'admission ou d'échappement</strong> : sur un moteur à deux arbres à cames, chaque arbre peut avoir la sienne.</li>
</ul>
<p>Reprenez le même type que sur votre voiture : c'est le moteur qui décide. Si votre moteur a une chaîne de distribution, il lui faut un pignon, pas une poulie pour courroie. Pour en savoir plus, lisez la <a href="/reference-auto/poulie-d-arbre-a-came">définition de la poulie d'arbre à cames</a>.</p>

<h2>Quel est le prix d'une poulie d'arbre à cames ?</h2>
<p>Le prix dépend du véhicule, du type de poulie et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Comptez aussi la courroie de distribution, ses galets et, si la notice le demande, une vis neuve. En garage, la main-d'œuvre s'ajoute, et elle compte beaucoup, car il faut ouvrir la distribution. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de poulies d'arbre à cames en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des poulies d'arbre à cames Febi.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Courroie et galets</strong> : la courroie de distribution est retirée pendant le travail, et une courroie qui a servi ne se remonte pas. Prévoyez une <a href="/pieces/courroie-de-distribution-306.html">courroie de distribution</a> neuve ou, mieux, un <a href="/pieces/kit-de-distribution-307.html">kit de distribution</a>.</li>
<li><strong>Vis de fixation</strong> : sur certains moteurs, elle ne sert qu'une fois. Regardez dans la fiche du produit si elle est fournie.</li>
<li><strong>Bague d'étanchéité</strong> : elle est derrière la poulie. Prévoyez une <a href="/pieces/bagues-d-etancheite-moteur-3874.html">bague d'étanchéité</a> neuve si l'ancienne fuit, car l'huile abîme la courroie.</li>
<li><strong>Déphaseur</strong> : faites lire les codes de défaut avant de commander. La panne peut venir de l'huile, d'un <a href="/pieces/capteur-d-arbre-a-cames-3946.html">capteur d'arbre à cames</a> ou de l'électrovanne.</li>
<li><strong>Après une rupture ou un saut de courroie</strong> : ne roulez pas et ne redémarrez pas le moteur. Faites chercher les dégâts avant de commander.</li>
<li><strong>Montage</strong> : confiez-le à un professionnel. Il faut les outils de calage du moteur, et une erreur de calage peut casser le moteur.</li>
<li><strong>Sécurité</strong> : le travail se fait contact coupé, clé retirée, batterie débranchée, roues calées, moteur froid, avec des gants et des lunettes. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour savoir où se trouve la pièce, reconnaître une panne et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/poulie-d-arbre-a-came">conseils sur la poulie d'arbre à cames</a>.</p>

<h2>Commander votre poulie d'arbre à cames</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur la poulie d'arbre à cames</h2>
<h3>Mon moteur a deux arbres à cames : faut-il commander deux poulies ?</h3>
<p>Pas toujours : commandez seulement celle qui est à changer. Avant de commander, vérifiez le côté, admission ou échappement, et le type, poulie simple ou déphaseur.</p>
<h3>« Poulie d'arbre à came » ou « poulie d'arbre à cames » : est-ce la même pièce ?</h3>
<p>Oui, c'est la même pièce. On écrit plutôt « arbre à cames », avec un « s », car l'arbre porte plusieurs cames.</p>
<h3>Poulie d'arbre à cames ou poulie de vilebrequin : que faut-il commander ?</h3>
<p>Commandez la poulie d'arbre à cames pour la roue dentée placée au bout de l'arbre à cames. La <a href="/pieces/poulie-vilebrequin-3213.html">poulie de vilebrequin</a> est une autre pièce : elle est au bout du vilebrequin, en bas du moteur, et entraîne la courroie d'accessoire.</p>$pp_txt$,
    sg_title = 'Poulie d''arbre à came : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Poulie d''arbre à cames : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = NULL,
    sg_descrip_draft = NULL
   WHERE g.sg_id = '91' AND g.sg_pg_id = '1067';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les poulies d''arbre à cames prévues pour lui.',
    r1s_safe_table_rows = $pp_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Poulie simple ou déphaseur", "howToCheck": "Reprenez le même type que sur votre voiture."}, {"element": "Admission ou échappement", "howToCheck": "Si votre moteur a deux arbres à cames, vérifiez lequel est concerné."}, {"element": "Dents", "howToCheck": "Leur nombre, leur forme et leur largeur doivent être les mêmes que sur l'ancienne poulie."}, {"element": "Fixation", "howToCheck": "Le trou central, les trous de vis, l'ergot et les repères doivent être à la même place."}, {"element": "Courroie de distribution", "howToCheck": "Prévoyez une courroie neuve : l'ancienne ne se remonte pas."}]$pp_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pp_txt$[{"a": "Pas toujours : regardez la fiche du produit avant de commander. Si la notice de votre voiture demande une vis neuve et qu'elle n'est pas fournie, commandez-la à part.", "q": "La vis de fixation est-elle fournie avec la poulie d'arbre à cames ?"}, {"a": "Reprenez le type monté sur votre moteur. La poulie simple entraîne seulement l'arbre à cames. Le déphaseur peut aussi le décaler, grâce à la pression d'huile. L'un ne remplace pas l'autre.", "q": "Poulie simple ou déphaseur : comment choisir ?"}, {"a": "Le véhicule, le type de poulie et la marque font varier le prix. La courroie, les galets et la main-d'œuvre d'un garage s'y ajoutent.", "q": "Qu'est-ce qui fait varier le prix d'une poulie d'arbre à cames ?"}]$pp_txt$::jsonb,
    r1s_micro_seo_block = $pp_txt$<p>La poulie d'arbre à cames se choisit d'après le véhicule et sa motorisation exacte. Comparez ensuite les dents, la fixation et les repères avec ceux de l'ancienne pièce.</p>
<p>Ne la confondez pas avec la poulie de vilebrequin, ni avec les galets de la courroie de distribution, qui sont vendus à part.</p>$pp_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seules les poulies d''arbre à cames prévues pour lui s''affichent.',
    r1s_arg2_title = 'Marque en vente',
    r1s_arg2_content = 'Febi, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Pensez à la courroie',
    r1s_arg4_content = 'La courroie de distribution est retirée pendant le travail : prévoyez-en une neuve, avec ses galets.'
   WHERE s.r1s_pg_id = '1067';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '91' AND g.sg_pg_id = '1067' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1067' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '91' AND g.sg_pg_id = '1067')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1067') THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came R1 (aller) : une autre colonne a changé';
  END IF;
END
$pp_r1_aller$;
