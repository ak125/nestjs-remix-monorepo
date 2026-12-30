-- =============================================================================
-- Migration : arbre à cames (gamme 566), texte servi de la page gamme R1 corrigé (mandat PI)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 566, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 566, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : guide qui promet « au meilleur prix », « 40 % moins cher », « 100 % compatible » ; prix en euros,
--    kilométrage sans source, marques absentes de la vente, questions sans accents, réponses coupées, lien sans numéro.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat PI.
-- ORDRE : seule, avant ou après la R3 et le grand titre.
-- GARDE : md5 des cinq textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_arbre_a_came_texte_corrige_mandat_pi.down.sql, à la main.
-- =============================================================================

DO $pi_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text[] := ARRAY['ab16a44121e3abfd51d690ffe42afff0'];
  c_apres   constant text := 'a6c2d46504f2de64d3d1fd61d83992da';
  c_guide_avant constant text := '03765e7e01dcc3bf29b3bbdedb920f8c';
  c_guide_apres constant text := '3ca3c88d35a5984a68ccd3a58940eb37';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '73' AND g.sg_pg_id = '566' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '566' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PI arbre_a_came R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $pi_txt$<h2>Rôle</h2>
<p>L'arbre à cames commande les soupapes du moteur : il les ouvre l'une après l'autre, au rythme donné par la distribution. Un moteur peut en avoir un seul ou plusieurs.</p>
<p>Le nombre de cames, leur forme et leur place changent d'un moteur à l'autre. Une référence prévue pour un autre moteur peut ne pas entrer dans la culasse ou ouvrir les soupapes au mauvais moment. Partez donc de votre voiture, puis de sa motorisation exacte.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux voitures du même modèle peuvent avoir un arbre à cames différent si leur moteur n'est pas le même. La seule longueur de la pièce ne suffit pas.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les arbres à cames prévus pour ce véhicule s'affichent.</li>
<li><strong>Le côté</strong> : sur un moteur à deux arbres à cames, vérifiez s'il vous faut celui d'admission ou celui d'échappement.</li>
<li><strong>Les cames et les paliers</strong> : comparez leur nombre, leur forme et leur place avec ceux de l'ancien arbre.</li>
<li><strong>Le bout de l'arbre</strong> : il doit recevoir la même poulie ou le même pignon.</li>
<li><strong>Le repère du capteur</strong> : si votre arbre porte une cible pour le capteur, le nouveau doit avoir la même.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types d'arbres à cames : lequel choisir ?</h2>
<ul>
<li><strong>Arbre à cames d'admission</strong> : il commande les soupapes qui laissent entrer l'air.</li>
<li><strong>Arbre à cames d'échappement</strong> : il commande celles qui laissent sortir les gaz brûlés.</li>
<li><strong>Arbre à cames unique</strong> : il commande toutes les soupapes, sur les moteurs qui n'en ont qu'un.</li>
<li><strong>Pour courroie ou pour chaîne</strong> : l'arbre reçoit une poulie ou un pignon, selon la distribution du moteur.</li>
<li><strong>Pour calage variable</strong> : sur certains moteurs, l'arbre se monte avec un déphaseur.</li>
</ul>
<p>Reprenez le même type que sur votre voiture : c'est le moteur qui décide. Pour en savoir plus, lisez la <a href="/reference-auto/arbre-a-came">définition de l'arbre à cames</a>.</p>
<p>Ne confondez pas l'arbre à cames avec le vilebrequin. Le vilebrequin est l'arbre que les pistons font tourner, en bas du moteur : c'est lui qui entraîne l'arbre à cames.</p>

<h2>Quel est le prix d'un arbre à cames ?</h2>
<p>Le prix dépend du véhicule, du type d'arbre à cames et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Comptez aussi les poussoirs, les joints, l'huile moteur et le filtre à huile. En garage, la main-d'œuvre s'ajoute, et elle compte beaucoup, car il faut ouvrir la distribution. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de pièces en vente pour l'arbre à cames</h2>
<p>Selon votre véhicule, vous trouverez notamment des arbres à cames Blue Print, Febi, NPS ou VDO. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Poussoirs</strong> : un arbre neuf se monte avec des <a href="/pieces/poussoir-de-soupape-1216.html">poussoirs de soupape</a> neufs. Regardez dans la fiche du produit s'ils sont fournis.</li>
<li><strong>Joints</strong> : prévoyez un <a href="/pieces/joint-de-cache-culbuteurs-321.html">joint de cache culbuteurs</a> et une <a href="/pieces/bagues-d-etancheite-moteur-3874.html">bague d'étanchéité</a> neufs.</li>
<li><strong>Distribution</strong> : la <a href="/pieces/courroie-de-distribution-306.html">courroie de distribution</a> ou la chaîne est démontée pendant le travail. Vérifiez si elle doit être changée en même temps.</li>
<li><strong>Huile et filtre</strong> : prévoyez de l'huile neuve du type demandé par la notice et un <a href="/pieces/filtre-a-huile-7.html">filtre à huile</a>.</li>
<li><strong>Origine de la panne</strong> : faites contrôler le circuit d'huile avant le montage. Un manque d'huile abîmerait aussi l'arbre neuf.</li>
<li><strong>Montage</strong> : confiez-le à un professionnel. Il faut les outils de calage du moteur, et une erreur de calage peut casser le moteur.</li>
<li><strong>Sécurité</strong> : le travail se fait contact coupé, batterie débranchée, roues calées, moteur froid, avec des gants et des lunettes. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>
<p>Pour savoir où se trouve la pièce, reconnaître une panne et suivre les étapes du changement, lisez nos <a href="/blog-pieces-auto/conseils/arbre-a-came">conseils sur l'arbre à cames</a>.</p>

<h2>Commander votre arbre à cames</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur l'arbre à cames</h2>
<h3>Arbre à cames et pièces à prévoir : que faut-il commander ?</h3>
<p>Commandez l'arbre à cames, ses poussoirs, le joint de cache culbuteurs, la bague d'étanchéité, l'huile et le filtre à huile. La courroie ou la chaîne de distribution s'ajoute si elle doit être changée.</p>
<h3>Mon moteur a deux arbres à cames : faut-il en commander deux ?</h3>
<p>Pas toujours : faites contrôler les deux, puis commandez seulement celui qui est à changer. Avant de commander, vérifiez le côté, admission ou échappement.</p>
<h3>« Arbre à came » ou « arbre à cames » : est-ce la même pièce ?</h3>
<p>Oui, c'est la même pièce. « Arbre à cames » est l'écriture correcte, car l'arbre porte plusieurs cames.</p>$pi_txt$,
    sg_title = 'Arbre à came : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Arbre à cames : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Arbre à cames : prix, marques | AutoMecanik',
    sg_descrip_draft = 'Arbre à cames. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '73' AND g.sg_pg_id = '566';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les arbres à cames prévus pour lui.',
    r1s_safe_table_rows = $pi_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Admission ou échappement", "howToCheck": "Si votre moteur a deux arbres à cames, vérifiez lequel il vous faut."}, {"element": "Cames et paliers", "howToCheck": "Leur nombre, leur forme et leur place doivent être les mêmes que sur l'ancien arbre."}, {"element": "Bout de l'arbre", "howToCheck": "Il doit recevoir la même poulie ou le même pignon."}, {"element": "Repère du capteur", "howToCheck": "Si votre arbre en porte un, le nouveau doit avoir le même."}, {"element": "Poussoirs", "howToCheck": "Regardez s'ils sont fournis, sinon commandez-les avec l'arbre."}]$pi_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $pi_txt$[{"a": "Pas toujours : regardez la fiche du produit avant de commander. S'ils ne sont pas fournis, ajoutez à votre panier les poussoirs prévus pour votre moteur.", "q": "Les poussoirs sont-ils fournis avec l'arbre à cames ?"}, {"a": "Reprenez le côté de l'arbre à changer. L'arbre d'admission est du côté où l'air entre dans le moteur, l'arbre d'échappement du côté où sortent les gaz brûlés.", "q": "Arbre à cames d'admission ou d'échappement : comment choisir ?"}, {"a": "Le véhicule, le type d'arbre et la marque font varier le prix. Les poussoirs, les joints, l'huile, le filtre et la main-d'œuvre d'un garage s'y ajoutent.", "q": "Qu'est-ce qui fait varier le prix d'un arbre à cames ?"}]$pi_txt$::jsonb,
    r1s_micro_seo_block = $pi_txt$<p>L'arbre à cames se choisit d'après le véhicule et sa motorisation exacte. Comparez ensuite les cames, les paliers et le bout de l'arbre avec ceux de l'ancienne pièce.</p>
<p>Ne le confondez pas avec le vilebrequin, ni avec la poulie ou le capteur d'arbre à cames, qui sont vendus à part.</p>$pi_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les arbres à cames prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Blue Print, Febi, NPS ou VDO, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Pensez aux poussoirs',
    r1s_arg4_content = 'Un arbre à cames neuf se monte avec des poussoirs neufs et des joints neufs.'
   WHERE s.r1s_pg_id = '566';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '73' AND g.sg_pg_id = '566' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '566' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '73' AND g.sg_pg_id = '566')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '566') THEN
    RAISE EXCEPTION 'mandat PI arbre_a_came R1 (aller) : une autre colonne a changé';
  END IF;
END
$pi_r1_aller$;
