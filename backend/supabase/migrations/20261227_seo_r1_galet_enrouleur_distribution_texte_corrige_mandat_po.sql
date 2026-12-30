-- =============================================================================
-- Migration : Galet enrouleur de courroie de distribution, texte servi de la page gamme R1 corrigé (mandat PO)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 313, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 313, 1 ligne : sous-titre, points à vérifier, questions,
--               texte court, quatre arguments.
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix en euros, « au meilleur prix », marques absentes de la vente, lien de kit sans numéro,
--    réponses coupées ; ni compatibilité, ni types, ni précautions de montage.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Sources et précautions : rapport du mandat PO.
-- ORDRE : seule, avant ou après la migration du grand titre.
-- GARDE : md5 des champs écrits. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_galet_enrouleur_distribution_texte_corrige_mandat_po.down.sql, à la main.
-- =============================================================================

DO $po_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text := 'db49cdca638c4fc9eb49e158c7cc7a76';
  c_apres   constant text := 'b63434c7448fe1420f710c3bd848509b';
  c_guide_avant constant text := '084f231efe7f49ce747fb981c3142437';
  c_guide_apres constant text := '7d9f9096a2ed3cdf1b2f0ccb1f8ab42f';
  v_texte   text;
  v_reste   jsonb;
  v_guide   text;
  v_rows    integer;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '45' AND g.sg_pg_id = '313' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line),
           'r1s_family_cross_sell_intro', public.restore_french_accents(s.r1s_family_cross_sell_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '313' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PO galet_enrouleur_distribution R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant OR v_guide IS DISTINCT FROM c_guide_avant THEN
    RAISE EXCEPTION 'mandat PO galet_enrouleur_distribution R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $po_txt$<h2>Rôle</h2>
<p>Le galet enrouleur, aussi appelé galet de renvoi, guide la courroie de distribution entre les poulies du moteur. Il la maintient sur son trajet, sans régler sa tension.</p>
<p>La tension revient au <a href="/pieces/galet-tendeur-de-courroie-de-distribution-308.html">galet tendeur de distribution</a>. Pour la courroie de l'alternateur, il existe un <a href="/pieces/galet-enrouleur-de-courroie-d-accessoire-312.html">galet enrouleur de courroie d'accessoire</a>.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Un même moteur peut avoir plusieurs galets enrouleurs. Il faut donc trouver le bon moteur, puis la bonne place.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les galets prévus pour ce véhicule s'affichent.</li>
<li><strong>Le code moteur</strong> : comparez-le avec celui de la fiche du produit quand il y est indiqué.</li>
<li><strong>La place du galet</strong> : repérez où se trouve celui que vous changez. Deux galets du même moteur peuvent être différents.</li>
<li><strong>Les dimensions</strong> : comparez le diamètre et la largeur avec ceux de l'ancien galet quand la fiche les donne.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de galets enrouleurs de distribution</h2>
<ul>
<li><strong>Galet lisse</strong> : sa piste n'a pas de dents. Il roule sur le dos de la courroie.</li>
<li><strong>Galet cranté</strong> : ses dents s'engagent dans celles de la courroie.</li>
<li><strong>Galet seul ou kit</strong> : le galet se vend seul ou dans un <a href="/pieces/kit-de-distribution-307.html">kit de distribution</a>, qui réunit la courroie et ses galets.</li>
</ul>
<p>Gardez le type prévu pour votre moteur. Pour en savoir plus, lisez la <a href="/reference-auto/galet-enrouleur-de-courroie-de-distribution">définition du galet enrouleur de distribution</a>.</p>

<h2>Quel est le prix d'un galet enrouleur de courroie de distribution ?</h2>
<p>Le prix dépend du véhicule, de la marque et du galet lui-même. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>S'il faut aussi la courroie et le galet tendeur, comparez avec le prix d'un kit. En garage, demandez un devis qui sépare les pièces et la main-d'œuvre.</p>

<h2>Les marques de galets enrouleurs en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des galets Blue Print, Dayco, Febi, Gates, Hutchinson, NPS ou SNR. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Tous les galets</strong> : changez le galet enrouleur, le galet tendeur et la <a href="/pieces/courroie-de-distribution-306.html">courroie de distribution</a> en même temps. Un galet bloqué peut faire casser la courroie.</li>
<li><strong>Contrôle à la réception</strong> : posez le galet neuf à côté de l'ancien et comparez-les avant le montage.</li>
<li><strong>Outils de calage</strong> : le moteur doit être bloqué dans la position prévue par sa notice, avec les outils faits pour lui. Une erreur de calage peut l'abîmer.</li>
<li><strong>Vis et serrage</strong> : suivez le couple de la notice. Montez des vis neuves si elle le demande.</li>
<li><strong>Courroie neuve</strong> : ne la pliez pas et ne la tordez pas pour la passer sur les galets.</li>
<li><strong>Après une rupture de courroie</strong> : ne redémarrez pas le moteur. Faites chercher les dégâts avant de commander.</li>
<li><strong>Montage</strong> : il se fait moteur froid, contact coupé, clé retirée et batterie débranchée comme le demande la notice. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel.</li>
</ul>
<p>Le déroulé du travail est dans nos <a href="/blog-pieces-auto/conseils/kit-de-distribution">conseils sur le kit de distribution</a>.</p>

<h2>Commander votre galet enrouleur</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la page <a href="/legal/shipping">Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le galet enrouleur de distribution</h2>
<h3>Galet enrouleur ou galet tendeur : quelle différence ?</h3>
<p>Le galet enrouleur guide la courroie, tandis que le galet tendeur la garde tendue. Votre moteur peut avoir besoin des deux : cherchez chaque pièce sous son nom.</p>
<h3>Peut-on garder l'ancien galet enrouleur avec une courroie neuve ?</h3>
<p>Non, c'est à éviter. Même s'il tourne encore, son roulement a vieilli avec l'ancienne courroie. Montez des galets neufs avec une courroie neuve.</p>
<h3>Combien y a-t-il de galets enrouleurs sur une distribution ?</h3>
<p>Cela dépend du moteur : il peut y en avoir un ou plusieurs, à des places différentes. La fiche du produit et la notice du moteur indiquent lequel commander.</p>
<h3>Qu'est-ce qui fait varier le prix d'un galet enrouleur ?</h3>
<p>Le véhicule, la marque et le modèle de galet font varier le prix. Avec plusieurs galets à changer, comparez le total avec le prix d'un kit.</p>$po_txt$,
    sg_title = 'Galet enrouleur de courroie de distribution : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Galet enrouleur de courroie de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Galet enrouleur distribution : prix | AutoMecanik',
    sg_descrip_draft = 'Galet enrouleur distribution. Gates. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '45' AND g.sg_pg_id = '313';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO galet_enrouleur_distribution R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les galets enrouleurs de distribution prévus pour lui.',
    r1s_safe_table_rows = $po_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Code moteur", "howToCheck": "Comparez-le avec celui de la fiche du produit quand il y est indiqué."}, {"element": "Place du galet", "howToCheck": "Repérez celui que vous changez : un moteur peut en avoir plusieurs."}, {"element": "Type", "howToCheck": "Lisse ou cranté, comme le galet prévu pour votre moteur."}, {"element": "Dimensions", "howToCheck": "Comparez le diamètre et la largeur avec ceux de l'ancien galet."}]$po_txt$::jsonb,
    r1s_faq = $po_txt$[{"a": "Le galet enrouleur guide la courroie, tandis que le galet tendeur la garde tendue. Votre moteur peut avoir besoin des deux : cherchez chaque pièce sous son nom.", "q": "Galet enrouleur ou galet tendeur : quelle différence ?"}, {"a": "Non, c'est à éviter. Même s'il tourne encore, son roulement a vieilli avec l'ancienne courroie. Montez des galets neufs avec une courroie neuve.", "q": "Peut-on garder l'ancien galet enrouleur avec une courroie neuve ?"}, {"a": "Cela dépend du moteur : il peut y en avoir un ou plusieurs, à des places différentes. La fiche du produit et la notice du moteur indiquent lequel commander.", "q": "Combien y a-t-il de galets enrouleurs sur une distribution ?"}, {"a": "Le véhicule, la marque et le modèle de galet font varier le prix. Avec plusieurs galets à changer, comparez le total avec le prix d'un kit.", "q": "Qu'est-ce qui fait varier le prix d'un galet enrouleur ?"}]$po_txt$::jsonb,
    r1s_micro_seo_block = $po_txt$<p>Le galet enrouleur de distribution se choisit d'après le véhicule, sa motorisation exacte et la place du galet sur le moteur.</p>
<p>Avant le montage, comparez le galet neuf avec l'ancien.</p>$po_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les galets enrouleurs prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Blue Print, Dayco, Febi, Gates, Hutchinson, NPS ou SNR, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Seul ou en kit',
    r1s_arg4_content = 'Le galet se vend seul ou avec la courroie et les autres galets.'
   WHERE s.r1s_pg_id = '313';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO galet_enrouleur_distribution R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '45' AND g.sg_pg_id = '313' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '313' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PO galet_enrouleur_distribution R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '45' AND g.sg_pg_id = '313')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '313') THEN
    RAISE EXCEPTION 'mandat PO galet_enrouleur_distribution R1 (aller) : une autre colonne a changé';
  END IF;
END
$po_r1_aller$;
