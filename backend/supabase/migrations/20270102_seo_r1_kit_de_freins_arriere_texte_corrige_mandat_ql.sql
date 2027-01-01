-- =============================================================================
-- Migration : kit de freins arrière (gamme 3859), texte servi de la page gamme R1 corrigé (mandat QL)
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme, gamme 3859, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 3859, 1 ligne : sous-titre, critères, questions, bloc court
--               (les autres champs du guide sont relus, inchangés).
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : page de quatre paragraphes, avec prix en euros, « au meilleur prix », « 15-20% moins cher »,
--    compatibilité garantie, classement de marques, dimensions et kilométrages sans deux sources,
--    disque et plaquette cités comme pièces associées, noms de code affichés, réponses coupées.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Aucune marque citée. Rapport du mandat QL.
-- ORDRE : seule, avant ou après la R3, les textes Google et le grand titre.
-- GARDE : md5 du texte et des treize champs du guide. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r1_kit_de_freins_arriere_texte_corrige_mandat_ql.down.sql, à la main.
-- =============================================================================

DO $ql_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 1er janvier 2027.
  c_avant   constant text[] := ARRAY['24f6cabb0954d65e21b0b6f8d59f5711'];
  c_apres   constant text := '060e15c3446459372bcabbbd0aa70072';
  c_guide_avant constant text := '6d1ebea6399baf08a591294d0c83f82c';
  c_guide_apres constant text := 'be6afaf88b0d79c3c77195e0e98c5a74';
  v_texte   text;
  v_guide   text;
  v_rows    integer;
  v_reste   jsonb;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2))), to_jsonb(g) - 'sg_content' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '3859' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat QL kit_freins_arriere R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS NULL OR v_guide IS NULL OR NOT (v_texte = ANY (c_avant)) OR v_guide <> c_guide_avant THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $ql_txt$<h2>Rôle</h2>
<p>Le kit de freins arrière, ou kit de frein arrière, réunit dans une seule boîte les pièces qui s'usent à l'intérieur des freins à tambour. On y trouve surtout les <a href="/pieces/machoires-de-frein-70.html">mâchoires de frein</a>, et souvent les <a href="/pieces/cylindre-de-roue-277.html">cylindres de roue</a>, les ressorts et de petits accessoires.</p>
<p>Ce kit ne va que sur des freins arrière à tambour. Si votre voiture a des disques à l'arrière, il ne convient pas.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le kit change selon la voiture et son système de frein. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : sélectionnez la marque, le modèle, l'année et la motorisation exacte. Vérifiez ensuite le montage, les dimensions et le contenu du kit sur la fiche du produit.</li>
<li><strong>Le type de frein</strong> : vérifiez que votre voiture a bien des freins à tambour à l'arrière. Le kit ne remplace pas un <a href="/pieces/disque-de-frein-82.html">disque de frein</a>.</li>
<li><strong>La date de fabrication</strong> : un même modèle peut avoir reçu plusieurs systèmes de frein. Comparez la date de votre voiture avec la période indiquée sur le produit.</li>
<li><strong>Les dimensions</strong> : comparez le diamètre du tambour et la largeur des mâchoires avec ceux de la fiche, quand le produit les indique.</li>
<li><strong>La liste des pièces</strong> : lisez ce que contient la boîte avant de commander. Deux kits pour la même voiture peuvent être différents.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de kits de freins arrière</h2>
<ul>
<li><strong>Kit prémonté</strong> : les mâchoires et les ressorts sont déjà assemblés, parfois avec les cylindres de roue. Le montage demande moins de gestes, et le risque de se tromper baisse.</li>
<li><strong>Kit à assembler</strong> : les pièces sont livrées séparées. Chaque ressort est à remettre à sa place, avec des lunettes de protection et l'outil prévu, car il est tendu.</li>
<li><strong>Avec ou sans cylindres de roue</strong> : regardez s'ils sont dans la boîte. Même s'ils n'y sont pas, faites contrôler ceux des deux roues : ils se commandent à part.</li>
<li><strong>Accessoires</strong> : ressorts, axes de maintien ou système de rattrapage du jeu, selon le kit.</li>
<li><strong>Tambours</strong> : ne comptez pas sur leur présence dans la boîte. Le <a href="/pieces/tambour-de-frein-123.html">tambour de frein</a> est une pièce à part.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/kit-de-freins-arriere">définition du kit de freins arrière</a>.</p>

<h2>Quel est le prix d'un kit de freins arrière ?</h2>
<p>Le prix dépend du véhicule, du contenu du kit et de la marque. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Avant de comparer deux prix, comparez les deux boîtes : cylindres de roue compris ou non, kit prémonté ou à assembler, pièces pour une roue ou pour les deux. Comptez aussi les tambours s'ils sont à changer, et le liquide de frein neuf si le circuit est ouvert.</p>
<p>Pour un changement en garage, la main-d'œuvre s'ajoute au prix des pièces. Demandez un devis qui sépare les deux.</p>

<h2>Les marques de freinage pour le kit de freins arrière</h2>
<p>Les marques proposées s'affichent après le choix de votre véhicule. Elles ne sont pas les mêmes pour toutes les voitures.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Les deux roues</strong> : les freins se changent des deux côtés du même essieu, gauche et droit. Sinon, la voiture peut tirer d'un côté au freinage. Vérifiez que le kit contient les pièces des deux roues.</li>
<li><strong>Fuite</strong> : si un cylindre de roue fuit, si ses pistons sont bloqués ou si vous avez un doute, ne roulez pas et faites réparer le freinage. Un kit sans cylindres ne répare pas cette panne. Ne cherchez jamais une fuite avec les doigts.</li>
<li><strong>Tambours</strong> : faites-les contrôler. Un tambour abîmé, ou qui dépasse le diamètre maximal marqué dessus, se remplace aussi.</li>
<li><strong>Frein à main</strong> : faites contrôler son <a href="/pieces/cable-de-frein-a-main-124.html">câble</a>. Après le montage, ce frein se règle selon la méthode du constructeur.</li>
<li><strong>Purge du circuit</strong> : elle est obligatoire si le circuit a été ouvert, par exemple pour changer les cylindres de roue, ou si de l'air a pu y entrer. Faites-la faire selon la procédure du constructeur, y compris pour l'ABS ou l'ESP. Prévoyez du liquide de frein neuf, du type demandé par le constructeur.</li>
<li><strong>Liquide de frein</strong> : évitez tout contact avec la peau et les yeux. Il abîme aussi la peinture : essuyez-le et rincez à l'eau tout de suite.</li>
<li><strong>Travail sur les freins</strong> : les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul. Avant de rouler, la pédale doit être ferme : sinon, ne roulez pas.</li>
</ul>
<p>Pour savoir si vos freins arrière sont à changer et suivre les étapes, lisez nos <a href="/blog-pieces-auto/conseils/kit-de-freins-arriere">conseils sur le kit de freins arrière</a>.</p>

<h2>Commander votre kit de freins arrière</h2>
<p>Sélectionnez votre véhicule, vérifiez le montage, les dimensions et le contenu du kit sur la fiche du produit, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur le kit de freins arrière</h2>
<h3>Que contient un kit de frein arrière ?</h3>
<p>Il contient au moins les mâchoires de frein. Beaucoup de kits ajoutent les cylindres de roue, les ressorts et des accessoires. La liste exacte est sur la fiche du produit.</p>
<h3>Les tambours sont-ils fournis avec le kit ?</h3>
<p>Ne comptez pas dessus : le tambour de frein est une pièce à part. Lisez la liste des pièces du kit avant de commander.</p>
<h3>Kit complet ou pièces séparées : que choisir ?</h3>
<p>Le kit est pratique quand plusieurs pièces du frein sont à changer en même temps. Vous pouvez aussi acheter les mâchoires séparément du kit. Dans ce cas, remplacez le jeu complet des deux roues du même essieu.</p>
<h3>Ce kit va-t-il sur des freins arrière à disque ?</h3>
<p>Non, il est fait pour les freins à tambour. Des freins à disque utilisent des plaquettes et des disques, qui se commandent à part.</p>
<h3>Qu'est-ce qui fait varier le prix d'un kit de freins arrière ?</h3>
<p>Le véhicule, la marque et surtout le contenu de la boîte. Un kit avec cylindres de roue et un kit sans cylindres ne se comparent pas.</p>
$ql_txt$
   WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Sélectionnez votre véhicule, puis vérifiez le montage, les dimensions et le contenu du kit sur la fiche du produit.',
    r1s_safe_table_rows = $ql_txt$[{"element": "Système de frein", "howToCheck": "Vérifiez que votre voiture a bien des freins à tambour à l'arrière."}, {"element": "Date de fabrication", "howToCheck": "Comparez la date de votre voiture avec la période indiquée sur le produit."}, {"element": "Contenu du kit", "howToCheck": "Lisez la liste des pièces. Faites contrôler les cylindres de roue, même si le kit n'en contient pas."}, {"element": "Montage", "howToCheck": "Kit prémonté ou à assembler : regardez la fiche du produit."}, {"element": "Quantité", "howToCheck": "Il faut les pièces des deux roues, gauche et droite."}, {"element": "Pièces voisines", "howToCheck": "Regardez aussi les tambours et le câble de frein à main avant de commander."}]$ql_txt$::jsonb,
    r1s_family_cross_sell_intro = '',
    r1s_faq = $ql_txt$[{"a": "Il contient au moins les mâchoires de frein. Beaucoup de kits ajoutent les cylindres de roue, les ressorts et des accessoires. La liste exacte est sur la fiche du produit.", "q": "Que contient un kit de frein arrière ?"}, {"a": "Ne comptez pas dessus : le tambour de frein est une pièce à part. Lisez la liste des pièces du kit avant de commander.", "q": "Les tambours sont-ils fournis avec le kit ?"}, {"a": "Le kit est pratique quand plusieurs pièces du frein sont à changer en même temps. Vous pouvez aussi acheter les mâchoires séparément du kit. Dans ce cas, remplacez le jeu complet des deux roues du même essieu.", "q": "Kit complet ou pièces séparées : que choisir ?"}]$ql_txt$::jsonb,
    r1s_micro_seo_block = $ql_txt$<p>Le kit de freins arrière se choisit d'après le véhicule et son système de frein : il ne va que sur des freins à tambour. Comparez ensuite la liste des pièces d'un kit à l'autre.</p>
<p>Ne le confondez pas avec les plaquettes ou les disques, qui équipent les freins à disque.</p>$ql_txt$,
    r1s_arg1_title = NULL,
    r1s_arg1_content = NULL,
    r1s_arg2_title = NULL,
    r1s_arg2_content = NULL,
    r1s_arg3_title = NULL,
    r1s_arg3_content = NULL,
    r1s_arg4_title = NULL,
    r1s_arg4_content = NULL
   WHERE s.r1s_pg_id = '3859';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859' AND md5(coalesce(g.sg_content, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '3859' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_family_cross_sell_intro, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' FROM public.__seo_gamme g WHERE g.sg_id = 'seo-gamme-3859' AND g.sg_pg_id = '3859')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_family_cross_sell_intro' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '3859') THEN
    RAISE EXCEPTION 'mandat QL kit_freins_arriere R1 (aller) : une autre colonne a changé';
  END IF;
END
$ql_r1_aller$;
