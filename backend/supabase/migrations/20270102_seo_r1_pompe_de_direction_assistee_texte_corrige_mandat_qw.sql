-- =============================================================================
-- Migration : pompe de direction assistée (gamme 12), texte servi de la page gamme R1 corrigé (mandat QW)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme, gamme 12, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 12, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : kilométrages sans deux sources, « au meilleur prix », marques citées,
--    réponses coupées, noms de code affichés, mots sans accents, liens sans numéro, symptômes de la page conseils.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat QW.
-- ORDRE : après les corrections des groupes 49 et 51 (20270101, page gamme 12). Le texte du groupe 51 est le départ.
--    Avant ou après la R3 et le grand titre.
-- GARDE : md5 des trois textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r1_pompe_de_direction_assistee_texte_corrige_mandat_qw.down.sql, à la main.
-- =============================================================================

DO $qw_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 1er janvier 2027.
  c_avant   constant text[] := ARRAY['e3ab1491c0e704d43c2108a8409bebdc'];
  c_apres   constant text := '0745f2ef8c4cd01597f916c535481bf3';
  c_guide_avant constant text := '4773d578f1b7155c4a50088812cba2da';
  c_guide_apres constant text := '5a8f71aa1f2214d41b2ec4e7a8d3eba3';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '8' AND g.sg_pg_id = '12' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '12' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QW pompe_direction R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qw_txt$<h2>Rôle</h2>
<p>La pompe de direction assistée envoie du liquide sous pression à la <a href="/pieces/cremailliere-de-direction-286.html">crémaillère de direction</a>. Le conducteur tourne alors le volant avec moins d'effort.</p>
<p><strong>Avant d'acheter, vérifiez que votre voiture en a une.</strong> Certaines voitures ont une direction entièrement électrique, sans pompe hydraulique ni liquide de direction. Dans ce cas, il n'y a rien à acheter sur cette page. Une direction électrohydraulique, elle, possède une pompe.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Deux pompes qui se ressemblent peuvent avoir une poulie ou des raccords différents. Vérifiez ces points dans l'ordre :</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Vérifiez ensuite la référence et le type de pompe sur la fiche du produit.</li>
<li><strong>La référence d'origine</strong> : relevez celle que le constructeur indique pour votre voiture, puis comparez-la avec la fiche du produit.</li>
<li><strong>L'entraînement</strong> : par courroie ou par moteur électrique, comme la pompe d'origine.</li>
<li><strong>La poulie</strong> : regardez si elle est fournie. Comparez son diamètre, son nombre de gorges et sa position.</li>
<li><strong>Les raccords et les prises</strong> : leur nombre, leur place et leur taille doivent être ceux d'origine.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de pompes de direction assistée</h2>
<p>Le type dépend de la voiture. Comparez la pompe d'origine avec la fiche du produit :</p>
<ul>
<li><strong>Pompe à courroie</strong> : elle porte une poulie, entraînée par la <a href="/pieces/courroie-d-accessoire-10.html">courroie d'accessoire</a>.</li>
<li><strong>Pompe électrohydraulique</strong> : elle a son propre moteur électrique et des prises, sans courroie. Certaines doivent être programmées par un atelier après la pose.</li>
<li><strong>Pompe neuve ou échange standard</strong> : une pompe d'échange standard est une pompe remise en état. Si la fiche du produit indique une consigne, lisez les conditions de retour de l'ancienne pièce.</li>
</ul>
<p>Pour le vocabulaire de la pièce, lisez la <a href="/reference-auto/pompe-de-direction-assistee">définition de la pompe de direction assistée</a>.</p>

<h2>Quel est le prix d'une pompe de direction assistée ?</h2>
<p>Le prix d'une pompe de direction assistée dépend du véhicule, du type de pompe, du contenu de la boîte et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Comparez des contenus égaux : un prix peut porter sur la pompe seule, ou sur la pompe avec sa poulie ou son réservoir. Regardez aussi si une consigne s'ajoute.</p>
<p>La pose en atelier se paie en plus. Demandez un devis qui sépare la pièce, la main-d'œuvre, le liquide neuf, le rinçage et la purge du circuit.</p>

<h2>Les marques de pompes de direction assistée</h2>
<p>Les marques proposées s'affichent après le choix de votre véhicule, et elles varient d'une voiture à l'autre. Une fois la bonne référence trouvée, comparez les marques et leurs prix.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Contenu de la boîte</strong> : la poulie, le réservoir et les joints ne sont pas toujours fournis. Lisez la fiche du produit.</li>
<li><strong>Liquide</strong> : prévoyez un liquide neuf, celui qu'indique la notice de la voiture. Ne mélangez pas des liquides différents.</li>
<li><strong>Joints</strong> : prévoyez des joints neufs pour les raccords.</li>
<li><strong>Circuit sale</strong> : des particules de l'ancienne pompe peuvent abîmer la neuve. Demandez à l'atelier de rincer le circuit avant la pose.</li>
<li><strong>À la réception</strong> : posez la pompe neuve à côté de l'ancienne si elle est déjà démontée, ou comparez les références. La poulie, les raccords et les fixations doivent être les mêmes.</li>
<li><strong>Pose</strong> : confiez-la à un atelier. N'ouvrez aucun raccord vous-même, même moteur arrêté : un jet de liquide sous pression peut traverser la peau, et le liquide peut être brûlant. Si un jet de liquide sous pression a pu pénétrer sous la peau, même par une marque minuscule, appelez immédiatement les secours et signalez une injection de liquide sous pression.</li>
<li><strong>Volant dur ou fuite de liquide</strong> : arrêtez-vous en sécurité et ne repartez pas. Faites remorquer la voiture jusqu'à un atelier, sans attendre la livraison de la pièce.</li>
</ul>

<h2>Commander votre pompe de direction assistée</h2>
<p>Sélectionnez votre voiture, vérifiez la référence, la poulie et le contenu, puis ajoutez la pièce au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours pour retourner une pièce, selon nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur la pompe de direction assistée</h2>
<h3>Ma voiture a-t-elle une pompe de direction assistée ?</h3>
<p>Pas forcément. Une direction entièrement électrique n'a ni pompe hydraulique ni liquide de direction. Une direction électrohydraulique, elle, possède une pompe. La notice de la voiture indique le liquide de direction si elle en utilise un.</p>
<h3>Où acheter une pompe de direction assistée en ligne sans se tromper ?</h3>
<p>Sur cette page : sélectionnez votre véhicule, puis vérifiez la référence, la poulie et les raccords sur la fiche du produit.</p>
<h3>La poulie est-elle livrée avec la pompe ?</h3>
<p>Pas toujours. Certaines références la contiennent, d'autres non. L'atelier peut reprendre l'ancienne poulie si elle est en bon état et si la procédure le permet.</p>
<h3>Quel liquide commander avec la pompe ?</h3>
<p>Celui qu'indique la notice de votre voiture. Il en existe plusieurs sortes, qui ne se mélangent pas. Après remplacement, l'atelier purge et contrôle le circuit sur place avant de rouler.</p>$qw_txt$,
    sg_title = 'Pompe de direction assistée : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Pompe de direction assistée : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '8' AND g.sg_pg_id = '12';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Sélectionnez votre véhicule, puis vérifiez la référence, la poulie et les raccords.',
    r1s_safe_table_rows = $qw_txt$[{"element": "Type de direction", "howToCheck": "Une direction entièrement électrique n'a pas de pompe hydraulique. Une direction électrohydraulique en a une."}, {"element": "Référence", "howToCheck": "Comparez la référence d'origine avec celle de la fiche du produit."}, {"element": "Entraînement", "howToCheck": "Par courroie ou par moteur électrique, comme la pompe d'origine."}, {"element": "Poulie", "howToCheck": "Même diamètre, même nombre de gorges. Regardez si elle est fournie."}, {"element": "Raccords et prises", "howToCheck": "Même nombre, même place et même taille que sur la pompe d'origine."}, {"element": "Joints et liquide", "howToCheck": "Ils ne sont pas toujours fournis. Prenez le liquide indiqué par la notice."}]$qw_txt$::jsonb,
    r1s_family_cross_sell_intro = 'Découvrez notre gamme de pièces pour votre véhicule',
    r1s_faq = $qw_txt$[{"a": "Choisissez d'abord votre véhicule et sa motorisation exacte. Vérifiez ensuite la référence, l'entraînement, la poulie et les raccords.", "q": "Comment trouver la bonne pompe de direction assistée ?"}, {"a": "Si la direction est entièrement électrique, n'achetez pas de pompe hydraulique. Une direction électrohydraulique, elle, en possède une. Si le volant durcit, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.", "q": "Ma voiture a une direction électrique : que commander ?"}, {"a": "Les deux conviennent si la référence, la poulie et les raccords correspondent. Lisez les conditions de la consigne sur la fiche du produit.", "q": "Pompe neuve ou échange standard ?"}, {"a": "Un liquide neuf, celui de la notice, et des joints neufs pour les raccords. Confiez la pose, le rinçage et la purge à un atelier.", "q": "Que prévoir avec la pompe ?"}, {"a": "Vous avez 14 jours pour retourner une pièce, selon nos conditions générales de vente.", "q": "Que faire en cas de mauvaise référence ?"}]$qw_txt$::jsonb,
    r1s_micro_seo_block = $qw_txt$<p>La pompe de direction assistée se choisit d'après la voiture et sa motorisation exacte. Vérifiez ensuite l'entraînement, la poulie et les raccords.</p>
<p>Une voiture à direction entièrement électrique n'a pas de pompe hydraulique : il n'y a alors rien à acheter ici.</p>$qw_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Sélectionnez votre véhicule, puis vérifiez la référence sur la fiche du produit.',
    r1s_arg2_title = 'Bonne référence',
    r1s_arg2_content = 'Comparez la référence, la poulie et les raccords avec ceux d''origine.',
    r1s_arg3_title = 'Contenu de la boîte',
    r1s_arg3_content = 'Poulie, réservoir et joints : lisez la fiche du produit.',
    r1s_arg4_title = 'Organe de sécurité',
    r1s_arg4_content = 'Pose, rinçage et purge confiés à un atelier.'
   WHERE s.r1s_pg_id = '12';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '8' AND g.sg_pg_id = '12' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '12' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '8' AND g.sg_pg_id = '12')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '12') THEN
    RAISE EXCEPTION 'mandat QW pompe_direction R1 (aller) : une autre colonne a changé';
  END IF;
END
$qw_r1_aller$;
