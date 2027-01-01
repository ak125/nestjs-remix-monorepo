-- =============================================================================
-- Migration : Galet tendeur de courroie de distribution, texte servi de la page gamme R1 corrigé (mandat PO)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 308, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 308, 1 ligne : sous-titre, points à vérifier, questions,
--               texte court, quatre arguments.
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix en euros, « au meilleur prix », « 100 % compatible », « 40 % moins cher », réponses coupées,
--    lien de kit sans numéro ; ni compatibilité, ni types, ni marques en vente, ni précautions de montage.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Sources et précautions : rapport du mandat PO.
-- ORDRE : seule, avant ou après la migration du grand titre.
-- GARDE : md5 des champs écrits. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_galet_tendeur_distribution_texte_corrige_mandat_po.down.sql, à la main.
-- =============================================================================

DO $po_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text := 'c4b084ac18d61afc2bb50bd4bc0e9f67';
  c_apres   constant text := '42bf781231293658ac4549504d3c5c81';
  c_guide_avant constant text := '80fbf7d45490f18102c4c96fdb927b50';
  c_guide_apres constant text := 'a53075aec46967226918181994a20177';
  v_texte   text;
  v_reste   jsonb;
  v_guide   text;
  v_rows    integer;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '42' AND g.sg_pg_id = '308' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line),
           'r1s_family_cross_sell_intro', public.restore_french_accents(s.r1s_family_cross_sell_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '308' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PO galet_tendeur_distribution R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant OR v_guide IS DISTINCT FROM c_guide_avant THEN
    RAISE EXCEPTION 'mandat PO galet_tendeur_distribution R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $po_txt$<h2>Rôle</h2>
<p>Le galet tendeur appuie sur la courroie de distribution pour la garder à la bonne tension. Une courroie trop détendue peut sauter des dents, et le moteur perd alors son calage.</p>
<p>Ne le confondez pas avec le <a href="/pieces/galet-enrouleur-de-courroie-de-distribution-313.html">galet enrouleur de distribution</a>, qui guide la courroie, ni avec le <a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">galet tendeur de courroie d'accessoire</a>, qui tend une autre courroie.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le bon galet dépend du moteur, pas seulement du modèle de la voiture.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les galets prévus pour ce véhicule s'affichent.</li>
<li><strong>Le code moteur</strong> : il départage deux moteurs proches. Comparez-le avec celui de la fiche du produit quand il y est indiqué.</li>
<li><strong>Le type de tendeur</strong> : automatique ou manuel, il doit être celui que prévoit la fiche pour votre moteur.</li>
<li><strong>La courroie concernée</strong> : lisez bien « distribution » sur la fiche. La courroie d'accessoire a son propre galet tendeur.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de galets tendeurs de distribution</h2>
<ul>
<li><strong>Tendeur automatique</strong> : il règle la tension sans intervention. Il équipe surtout les voitures récentes.</li>
<li><strong>Tendeur manuel</strong> : la tension se règle au montage, avec la méthode du constructeur. On le trouve surtout sur des moteurs plus anciens.</li>
<li><strong>Tendeur hydraulique</strong> : certains moteurs ont un tendeur à vérin hydraulique.</li>
<li><strong>Galet seul ou kit</strong> : le galet se vend seul ou dans un <a href="/pieces/kit-de-distribution-307.html">kit de distribution</a>, avec la courroie et les autres galets.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/galet-tendeur-de-courroie-de-distribution">définition du galet tendeur de distribution</a>.</p>

<h2>Quel est le prix d'un galet tendeur de courroie de distribution ?</h2>
<p>Le prix dépend du véhicule, de la marque et du type de tendeur. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Comparez-le avec celui d'un kit complet : la courroie et les autres galets se changent en même temps. En garage, la main-d'œuvre s'ajoute.</p>

<h2>Les marques de galets tendeurs en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des galets Blue Print, Dayco, Febi, Gates, Hutchinson, NPS ou SNR. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Courroie et galets</strong> : changez-les ensemble. Un ancien galet peut se bloquer et abîmer la <a href="/pieces/courroie-de-distribution-306.html">courroie de distribution</a> neuve.</li>
<li><strong>Pompe à eau</strong> : si la courroie de distribution l'entraîne, prévoyez aussi une <a href="/pieces/pompe-a-eau-1260.html">pompe à eau</a> : le démontage est le même.</li>
<li><strong>Outils de calage</strong> : le montage demande les outils de blocage prévus pour votre moteur et sa notice. Une erreur de calage peut abîmer le moteur.</li>
<li><strong>Tension</strong> : suivez la méthode du constructeur. Une courroie trop tendue ou trop lâche s'abîme.</li>
<li><strong>Tendeur à ressort</strong> : relâchez-le lentement, avec l'outil prévu.</li>
<li><strong>Vis</strong> : montez des vis neuves si la notice le demande.</li>
<li><strong>Contrôle à la réception</strong> : comparez le galet neuf avec l'ancien avant le montage.</li>
<li><strong>Après une rupture de courroie</strong> : ne redémarrez pas le moteur. Faites chercher les dégâts avant de commander.</li>
<li><strong>Montage</strong> : il se fait moteur froid, contact coupé, clé retirée et batterie débranchée comme le demande la notice. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel.</li>
</ul>
<p>Les étapes du montage sont dans nos <a href="/blog-pieces-auto/conseils/kit-de-distribution">conseils sur le kit de distribution</a>.</p>

<h2>Commander votre galet tendeur</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la page <a href="/legal/shipping">Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le galet tendeur de distribution</h2>
<h3>Quelle est la différence entre un galet tendeur et un galet enrouleur ?</h3>
<p>Le galet tendeur règle la tension de la courroie, alors que le galet enrouleur la guide sur son trajet. Les deux ne sont pas interchangeables : vérifiez le nom de la pièce sur la fiche du produit.</p>
<h3>Peut-on changer le galet tendeur seul ?</h3>
<p>C'est déconseillé. La courroie et les galets vieillissent ensemble et demandent le même démontage : changez-les en même temps, le plus souvent avec un kit.</p>
<h3>Peut-on monter un galet tendeur de distribution soi-même ?</h3>
<p>Oui, si vous avez les outils de calage, la notice du moteur et l'habitude de ce travail. Sinon, confiez-le à un professionnel : une erreur de calage ou de tension peut abîmer le moteur.</p>
<h3>Qu'est-ce qui fait varier le prix d'un galet tendeur ?</h3>
<p>Le véhicule, la marque et le type de tendeur font varier le prix. Si vous comparez avec un kit, tenez compte de la courroie et des autres galets qu'il contient.</p>$po_txt$,
    sg_title = 'Galet tendeur de courroie de distribution : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Galet tendeur de courroie de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Galet tendeur courroie distribution : prix | AutoMecanik',
    sg_descrip_draft = 'Galet tendeur distribution. Gates. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '42' AND g.sg_pg_id = '308';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO galet_tendeur_distribution R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les galets tendeurs de distribution prévus pour lui.',
    r1s_safe_table_rows = $po_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Code moteur", "howToCheck": "Comparez-le avec celui de la fiche du produit quand il y est indiqué."}, {"element": "Type de tendeur", "howToCheck": "Automatique ou manuel, comme le prévoit la fiche pour votre moteur."}, {"element": "Courroie concernée", "howToCheck": "La fiche doit porter la mention « distribution », pas « accessoire »."}, {"element": "Galet seul ou kit", "howToCheck": "Regardez si l'offre contient aussi la courroie et les autres galets."}]$po_txt$::jsonb,
    r1s_faq = $po_txt$[{"a": "Le galet tendeur règle la tension de la courroie, alors que le galet enrouleur la guide sur son trajet. Les deux ne sont pas interchangeables : vérifiez le nom de la pièce sur la fiche du produit.", "q": "Quelle est la différence entre un galet tendeur et un galet enrouleur ?"}, {"a": "C'est déconseillé. La courroie et les galets vieillissent ensemble et demandent le même démontage : changez-les en même temps, le plus souvent avec un kit.", "q": "Peut-on changer le galet tendeur seul ?"}, {"a": "Oui, si vous avez les outils de calage, la notice du moteur et l'habitude de ce travail. Sinon, confiez-le à un professionnel : une erreur de calage ou de tension peut abîmer le moteur.", "q": "Peut-on monter un galet tendeur de distribution soi-même ?"}, {"a": "Le véhicule, la marque et le type de tendeur font varier le prix. Si vous comparez avec un kit, tenez compte de la courroie et des autres galets qu'il contient.", "q": "Qu'est-ce qui fait varier le prix d'un galet tendeur ?"}]$po_txt$::jsonb,
    r1s_micro_seo_block = $po_txt$<p>Le galet tendeur de distribution se choisit d'après le véhicule et sa motorisation exacte. Vérifiez ensuite le type de tendeur et le contenu de l'offre.</p>
<p>Avant le montage, comparez le galet neuf avec l'ancien.</p>$po_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seuls les galets tendeurs prévus pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Blue Print, Dayco, Febi, Gates, Hutchinson, NPS ou SNR, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'À changer avec la courroie',
    r1s_arg4_content = 'La courroie et les galets demandent le même démontage : changez-les ensemble.'
   WHERE s.r1s_pg_id = '308';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO galet_tendeur_distribution R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '42' AND g.sg_pg_id = '308' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '308' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PO galet_tendeur_distribution R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '42' AND g.sg_pg_id = '308')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '308') THEN
    RAISE EXCEPTION 'mandat PO galet_tendeur_distribution R1 (aller) : une autre colonne a changé';
  END IF;
END
$po_r1_aller$;
