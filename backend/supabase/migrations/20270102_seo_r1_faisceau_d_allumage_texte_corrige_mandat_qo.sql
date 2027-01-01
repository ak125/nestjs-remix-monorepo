-- =============================================================================
-- Migration : faisceau d'allumage (gamme 685), texte servi de la page gamme R1 corrigé (mandat QO)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme, gamme 685, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 685, 1 ligne : sous-titre, critères, questions, bloc court
--               et quatre arguments du guide (r1s_family_cross_sell_intro est relu, inchangé).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : « au meilleur prix », marques citées, prix en euros,
--    « 100 % compatible », tension et durée sans source, réponses coupées, liens sans numéro, noms de code, mots sans accents.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Rapport du mandat QO.
-- ORDRE : seule, avant ou après la R3, les textes Google et le grand titre.
-- GARDE : md5 des trois textes et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r1_faisceau_d_allumage_texte_corrige_mandat_qo.down.sql, à la main.
-- =============================================================================

DO $qo_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 1er janvier 2027.
  c_avant   constant text[] := ARRAY['aac79e4ad67e75e5f560b46b2ebd76ba'];
  c_apres   constant text := '333904b30bf81ad2049f60d0611216af';
  c_guide_avant constant text := 'b0058d8089725a348b9f41596496196b';
  c_guide_apres constant text := '53ef5dad92ae8bd197a26e9dafba48d5';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '80' AND g.sg_pg_id = '685' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '685' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QO faisceau_allumage R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QO faisceau_allumage R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $qo_txt$<h2>Rôle</h2>
<p>Le faisceau de bougie, appelé faisceau d'allumage dans les catalogues, regroupe les fils haute tension d'un moteur à essence. Il relie les bougies à la bobine ou à l'allumeur.</p>
<p><strong>Votre moteur en a-t-il un ?</strong> Beaucoup de voitures récentes ont une bobine sur chaque bougie, sans câble haute tension séparé entre la bobine et la bougie : il faut alors chercher une <a href="/pieces/bobine-d-allumage-689.html">bobine d'allumage</a>. Les moteurs diesel n'ont pas de faisceau de bougie.</p>

<h2>Trouver le faisceau de bougie compatible</h2>
<p>Deux jeux de câbles d'allumage peuvent se ressembler et ne pas aller sur le même moteur. Regardez celui de votre voiture contact coupé et moteur froid, sans toucher aux fils. Vérifiez ces points avant l'achat :</p>
<ul>
<li><strong>Le véhicule</strong> : sélectionnez la marque, le modèle, l'année et la motorisation exacte. Comparez ensuite la référence et les caractéristiques du jeu, sur la fiche du produit, avec le montage d'origine.</li>
<li><strong>Le nombre de fils</strong> : comptez ceux de votre voiture, puis vérifiez les fils inclus dans le jeu.</li>
<li><strong>La longueur</strong> : chaque fil va à un endroit précis et sa longueur dépend de cette place.</li>
<li><strong>Les embouts</strong> : leur forme doit être celle des embouts d'origine, aux deux bouts du fil.</li>
<li><strong>La résistance</strong> : elle suit la valeur du constructeur. Comparez-la quand le produit l'indique.</li>
<li><strong>En cas de doute</strong> : prenez votre carte grise. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de faisceaux d'allumage</h2>
<ul>
<li><strong>Faisceau pour moteur à bobine séparée</strong> : les fils vont directement du bloc bobine aux bougies.</li>
<li><strong>Faisceau pour moteur à allumeur</strong> : les fils partent de l'allumeur. Un fil de plus relie souvent la bobine à l'allumeur ; vérifiez s'il est compris dans le jeu.</li>
<li><strong>Jeu complet ou câble seul</strong> : le câble seul ne remplace qu'un fil. Pour un jeu, vérifiez les fils inclus, notamment celui de l'allumeur.</li>
</ul>
<p>Gardez le type prévu pour votre moteur. Pour aller plus loin, lisez la <a href="/reference-auto/faisceau-d-allumage">définition du faisceau d'allumage</a>.</p>

<h2>Quel est le prix d'un faisceau d'allumage ?</h2>
<p>Le prix dépend du moteur, du nombre de fils et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Comparez des offres de même contenu : un câble de bougie vendu seul ne remplace qu'un fil. Pour un jeu, regardez quels fils sont inclus. Si un garage fait le travail, demandez-lui le prix du jeu et celui du travail, séparément.</p>

<h2>Les marques de faisceaux d'allumage</h2>
<p>Les marques proposées s'affichent après le choix de votre véhicule. Elles varient selon le moteur. Assurez-vous d'abord que le jeu convient, puis comparez les marques et les prix.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Haute tension</strong> : ne touchez jamais les fils contact mis ou moteur tournant. Le choc électrique peut être grave.</li>
<li><strong>Moteur qui a des ratés</strong> : arrêtez-vous en sécurité, coupez le moteur et ne repartez pas. Faites contrôler la voiture avant d'acheter : une bougie ou une bobine peut aussi être en cause.</li>
<li><strong>Âge des fils</strong> : si les fils ont vieilli ensemble, envisagez le jeu complet. Vérifiez les fils inclus, notamment celui de l'allumeur.</li>
<li><strong>Bougies</strong> : faites contrôler les <a href="/pieces/bougie-d-allumage-686.html">bougies d'allumage</a> avant de commander. Si leur échéance est proche, prévoyez-les en même temps.</li>
<li><strong>Ancien faisceau</strong> : gardez-le jusqu'à la fin du travail, pour comparer chaque fil avec le neuf.</li>
</ul>
<p>Avant de toucher aux fils, immobilisez la voiture, coupez le contact, retirez la clé, empêchez le redémarrage et laissez refroidir le moteur. Isolez la batterie selon la notice. Les étapes du changement et leurs précautions sont dans nos <a href="/blog-pieces-auto/conseils/faisceau-d-allumage">conseils sur le faisceau d'allumage</a>.</p>

<h2>Commander votre faisceau d'allumage</h2>
<p>Sélectionnez votre véhicule, comparez la fiche du jeu avec le montage d'origine, puis ajoutez-le au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous pouvez retourner une pièce sous 14 jours, selon nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le faisceau de bougie</h2>
<h3>Fil de bougie, câble de bougie, faisceau : quelle différence ?</h3>
<p>Le fil de bougie et le câble de bougie sont la même pièce. Le faisceau est le jeu de ces fils.</p>
<h3>Toutes les voitures ont-elles un faisceau de bougie ?</h3>
<p>Non. Un moteur diesel n'en a pas, et beaucoup de moteurs à essence récents ont une bobine sur chaque bougie, sans câble haute tension séparé entre les deux.</p>
<h3>Combien de fils contient un faisceau d'allumage ?</h3>
<p>Souvent un fil par cylindre, et parfois un autre entre la bobine et l'allumeur. Vérifiez les fils inclus sur la fiche du produit.</p>
<h3>Qu'est-ce qui fait varier le prix d'un faisceau de bougie ?</h3>
<p>Le nombre de fils, le moteur et la marque. Le prix exact s'affiche après le choix de votre véhicule.</p>
<h3>Peut-on acheter un seul câble d'allumage ?</h3>
<p>Seulement si la référence existe pour votre voiture. Si les fils ont vieilli ensemble, envisagez le jeu complet.</p>$qo_txt$,
    sg_title = 'Faisceau d''allumage : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Faisceau d''allumage : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.'
   WHERE g.sg_id = '80' AND g.sg_pg_id = '685';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QO faisceau_allumage R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Faisceau d''allumage, fils et câbles de bougie : sélectionnez votre véhicule, puis comparez le jeu avec le montage d''origine.',
    r1s_safe_table_rows = $qo_txt$[{"element": "Présence de fils", "howToCheck": "Contact coupé et moteur froid, regardez sans toucher. Avec une bobine sur chaque bougie, il n'y a pas de câble haute tension séparé entre la bobine et la bougie."}, {"element": "Motorisation", "howToCheck": "Sélectionnez la motorisation exacte : le faisceau change d'un moteur à l'autre."}, {"element": "Nombre de fils", "howToCheck": "Contact coupé et moteur froid, comptez les fils en place sans les toucher, y compris celui qui relie la bobine à l'allumeur s'il existe."}, {"element": "Longueur", "howToCheck": "Chaque fil neuf doit avoir la longueur de celui qu'il remplace."}, {"element": "Embouts", "howToCheck": "Comparez leur forme côté bougie et côté bobine."}, {"element": "Pièces voisines", "howToCheck": "Faites contrôler les bougies et la bobine avant de changer les fils."}]$qo_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $qo_txt$[{"a": "Sélectionnez la marque, le modèle, l'année et la motorisation exacte. Vérifiez ensuite sur la fiche du produit la référence, les fils inclus, leur longueur et leurs embouts.", "q": "Comment trouver le bon faisceau de bougie ?"}, {"a": "Pas toujours. Avec une bobine posée sur chaque bougie, il n'y a pas de câble haute tension séparé entre la bobine et la bougie. Un moteur diesel n'a pas de faisceau non plus.", "q": "Mon moteur a-t-il un faisceau d'allumage ?"}, {"a": "Si les fils ont vieilli ensemble, envisagez le jeu complet. Vérifiez les fils inclus, notamment celui de l'allumeur.", "q": "Faut-il acheter un jeu complet ?"}, {"a": "Il dépend du moteur, du nombre de fils et de la marque. Il s'affiche après le choix du véhicule.", "q": "Quel est le prix d'un faisceau d'allumage ?"}, {"a": "Seulement si la notice de la voiture le permet. Avant de toucher aux fils, immobilisez la voiture, coupez le contact, retirez la clé, empêchez le redémarrage et laissez refroidir le moteur. Isolez la batterie selon la notice. Remplacez ensuite un seul fil à la fois, en tenant l'embout, jamais le fil.", "q": "Peut-on changer les fils de bougie soi-même ?"}]$qo_txt$::jsonb,
    r1s_micro_seo_block = $qo_txt$<p>Le faisceau de bougie réunit les fils haute tension d'un moteur à essence. Sélectionnez votre véhicule, puis comparez la référence et les caractéristiques du jeu avec le montage d'origine.</p>
<p>Vérifiez aussi les fils inclus, leur longueur et leurs embouts. Si chaque bougie porte sa propre bobine, il n'y a pas de câble haute tension séparé entre la bobine et la bougie.</p>$qo_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Sélectionnez votre véhicule, puis vérifiez la référence et les caractéristiques du jeu sur la fiche du produit.',
    r1s_arg2_title = 'Panne à vérifier d''abord',
    r1s_arg2_content = 'Faites contrôler les bougies et la bobine : elles peuvent donner les mêmes ratés que les fils.',
    r1s_arg3_title = 'Prix affiché par produit',
    r1s_arg3_content = 'Regardez si le prix est celui d''un câble seul ou du jeu complet.',
    r1s_arg4_title = 'Jeu complet ou câble seul',
    r1s_arg4_content = 'Vérifiez les fils inclus, notamment celui de l''allumeur. Si les fils ont vieilli ensemble, envisagez le jeu complet.'
   WHERE s.r1s_pg_id = '685';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QO faisceau_allumage R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '80' AND g.sg_pg_id = '685' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '685' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QO faisceau_allumage R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' FROM public.__seo_gamme g WHERE g.sg_id = '80' AND g.sg_pg_id = '685')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '685') THEN
    RAISE EXCEPTION 'mandat QO faisceau_allumage R1 (aller) : une autre colonne a changé';
  END IF;
END
$qo_r1_aller$;
