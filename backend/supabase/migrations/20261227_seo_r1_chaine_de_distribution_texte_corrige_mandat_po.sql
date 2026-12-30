-- =============================================================================
-- Migration : Chaîne de distribution, texte servi de la page gamme R1 corrigé (mandat PO)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 1123, 1 ligne : sg_content ;
--               public.__seo_r1_gamme_slots, gamme 1123, 1 ligne : sous-titre, points à vérifier, questions,
--               texte court, quatre arguments.
--               Aucun DDL, aucun DELETE. Titre et description Google, H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix et kilométrages sans source, « au meilleur prix », marques absentes de la vente, kit sans numéro ;
--    la page ne répondait pas à « chaîne ou courroie de distribution », sa première recherche Google.
-- TEXTE : un fait technique tient par deux éditeurs indépendants. Sources et précautions : rapport du mandat PO.
-- ORDRE : seule, avant ou après la migration du grand titre.
-- GARDE : md5 des champs écrits. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r1_chaine_de_distribution_texte_corrige_mandat_po.down.sql, à la main.
-- =============================================================================

DO $po_r1_aller$
DECLARE
  -- Un seul état de départ admis : le texte servi relevé le 26 décembre 2026.
  c_avant   constant text := '158d52417ccc0020f29b2c1326003ba6';
  c_apres   constant text := '9b0eeb9a3584d9f8104cf1d4b4db35b0';
  c_guide_avant constant text := '68d50b2ff389d85e2bc07ad4dea9fbb2';
  c_guide_apres constant text := '818f8554828ec9f00a04b943f779d302';
  v_texte   text;
  v_reste   jsonb;
  v_guide   text;
  v_rows    integer;
  v_reste_guide jsonb;
BEGIN
  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))), to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' INTO v_texte, v_reste
    FROM public.__seo_gamme g WHERE g.sg_id = '93' AND g.sg_pg_id = '1123' FOR UPDATE;
  -- Autres colonnes du guide : inchangées, sauf les accents que le déclencheur de la table remet.
  SELECT md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))), to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' || jsonb_build_object(
           'r1s_h1_override', public.restore_french_accents(s.r1s_h1_override),
           'r1s_compatibilities_intro', public.restore_french_accents(s.r1s_compatibilities_intro),
           'r1s_equipementiers_line', public.restore_french_accents(s.r1s_equipementiers_line),
           'r1s_family_cross_sell_intro', public.restore_french_accents(s.r1s_family_cross_sell_intro)) INTO v_guide, v_reste_guide
    FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1123' FOR UPDATE;

  IF v_texte = c_apres AND v_guide = c_guide_apres THEN
    RAISE NOTICE 'mandat PO chaine_de_distribution R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_texte IS DISTINCT FROM c_avant OR v_guide IS DISTINCT FROM c_guide_avant THEN
    RAISE EXCEPTION 'mandat PO chaine_de_distribution R1 (aller) : texte (%) ou guide (%) inattendu ; rien n''est écrit', v_texte, v_guide;
  END IF;

  UPDATE public.__seo_gamme g SET
    sg_content = $po_txt$<h2>Rôle</h2>
<p>La chaîne de distribution transmet la rotation du vilebrequin à l'arbre à cames, qui ouvre et ferme les soupapes. Grâce à elle, tout bouge au bon moment.</p>
<p>Elle travaille à l'intérieur du moteur, dans l'huile, avec un tendeur, des guides et des pignons.</p>

<h2>Chaîne ou courroie de distribution : quelle différence ?</h2>
<p>La chaîne et la courroie de distribution font le même travail : la chaîne est en métal, la courroie en caoutchouc. Leur suivi n'est pas le même.</p>
<ul>
<li><strong>Moteur à courroie</strong> : la <a href="/pieces/courroie-de-distribution-306.html">courroie de distribution</a> se change à l'échéance fixée par le constructeur.</li>
<li><strong>Moteur à chaîne</strong> : la chaîne demande en général moins d'entretien. Ses maillons prennent pourtant du jeu, et elle peut s'allonger : elle se contrôle.</li>
<li><strong>Pour votre voiture</strong> : le modèle ne suffit pas, car il peut exister avec une chaîne ou avec une courroie. Le carnet d'entretien et la motorisation exacte donnent la réponse.</li>
</ul>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>La chaîne dépend du moteur exact. Vérifiez d'abord que le vôtre a bien une chaîne.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seules les chaînes prévues pour ce véhicule s'affichent.</li>
<li><strong>Le code moteur</strong> : il départage deux moteurs proches. Comparez-le avec celui de la fiche du produit quand il y est indiqué.</li>
<li><strong>Le contenu</strong> : lisez la liste des pièces : chaîne seule, ou kit avec tendeur et pignons.</li>
<li><strong>Les maillons</strong> : comparez leur nombre et la largeur de la chaîne avec l'ancienne quand la fiche les donne.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de chaînes de distribution</h2>
<ul>
<li><strong>Chaîne à rouleaux</strong> : de petits rouleaux tournent autour de ses axes et portent sur les pignons.</li>
<li><strong>Chaîne à douilles</strong> : elle n'a pas de rouleaux : ses douilles portent directement sur les pignons.</li>
<li><strong>Chaîne à dents, ou silencieuse</strong> : ses maillons sont taillés en forme de dents.</li>
</ul>
<p>Gardez le type prévu pour votre moteur. La chaîne se vend seule ou dans un <a href="/pieces/kit-de-chaine-de-distribution-1389.html">kit de chaîne de distribution</a>, aussi appelé jeu de distribution à chaîne. Pour en savoir plus, lisez la <a href="/reference-auto/chaine-de-distribution">définition de la chaîne de distribution</a>.</p>

<h2>Quel est le prix d'une chaîne de distribution ?</h2>
<p>Le prix dépend du véhicule, de la marque et du contenu : chaîne seule, ou kit avec tendeur et pignons. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>En garage, la main-d'œuvre s'ajoute. Demandez un devis qui sépare les pièces et le travail.</p>

<h2>Les marques de chaînes de distribution en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des chaînes Blue Print, Dayco, Febi ou Sasic. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Tendeur, guides et pignons</strong> : faites-les contrôler avec la chaîne, et changez ceux qui sont usés.</li>
<li><strong>Outils de calage</strong> : le montage demande les outils et les repères du constructeur. Une chaîne mal calée peut détruire le moteur dès le démarrage.</li>
<li><strong>Joints et huile</strong> : prévoyez les joints que demande la notice, l'huile adaptée au moteur et un <a href="/pieces/filtre-a-huile-7.html">filtre à huile</a>.</li>
<li><strong>Contrôle à la réception</strong> : comparez la chaîne et les pièces du kit avec les anciennes avant le montage.</li>
<li><strong>Chaîne cassée ou décalée</strong> : ne relancez pas le moteur. Faites chercher les dégâts avant de commander.</li>
<li><strong>Montage</strong> : il se fait moteur froid, contact coupé, clé retirée et batterie débranchée comme le demande la notice. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li><strong>Au moindre doute</strong> : confiez le montage à un professionnel.</li>
</ul>

<h2>Commander votre chaîne de distribution</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la page <a href="/legal/shipping">Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>

<h2>Questions fréquentes sur la chaîne de distribution</h2>
<h3>Comment savoir si ma voiture a une chaîne ou une courroie de distribution ?</h3>
<p>Regardez le carnet d'entretien ou le manuel du constructeur : si le moteur a une courroie, son échéance de changement y figure. Une recherche avec l'immatriculation ou le code moteur aide aussi. En cas de doute, demandez à un garage.</p>
<h3>Faut-il changer une chaîne de distribution ?</h3>
<p>Elle n'a en général pas d'échéance fixe, mais elle n'est pas éternelle. Faites-la contrôler quand le carnet d'entretien le demande. Aucun kilométrage ne vaut pour tous les moteurs à chaîne.</p>
<h3>Chaîne seule ou kit de chaîne de distribution : que choisir ?</h3>
<p>Prenez plutôt le kit : il réunit la chaîne et les pièces qui travaillent avec elle, comme le tendeur et les pignons. Avec une chaîne seule, faites d'abord contrôler ces pièces, car un tendeur, un guide ou un pignon usé se change aussi.</p>
<h3>Qu'est-ce qui fait varier le prix d'une chaîne de distribution ?</h3>
<p>Le véhicule, la marque et le contenu de l'offre font varier le prix : chaîne seule, ou kit avec tendeur et pignons. En garage, la main-d'œuvre compte aussi, car il faut ouvrir le moteur.</p>$po_txt$,
    sg_title = 'Chaîne de distribution : sélectionnez votre véhicule | AutoMecanik',
    sg_descrip = 'Chaîne de distribution : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    sg_title_draft = 'Chaîne de distribution : prix | AutoMecanik',
    sg_descrip_draft = 'Chaîne de distribution. Febi. Sélectionnez votre véhicule. Expédié sous 24-48h.'
   WHERE g.sg_id = '93' AND g.sg_pg_id = '1123';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO chaine_de_distribution R1 (aller) : % ligne(s) de texte écrite(s) au lieu de 1', v_rows;
  END IF;

  UPDATE public.__seo_r1_gamme_slots s SET
    r1s_hero_subtitle = 'Choisissez votre véhicule pour voir les chaînes de distribution prévues pour lui.',
    r1s_safe_table_rows = $po_txt$[{"element": "Véhicule", "howToCheck": "Choisissez la marque, le modèle, l'année et la motorisation exacte."}, {"element": "Chaîne ou courroie", "howToCheck": "Vérifiez dans le carnet d'entretien que votre moteur a bien une chaîne."}, {"element": "Code moteur", "howToCheck": "Comparez-le avec celui de la fiche du produit quand il y est indiqué."}, {"element": "Contenu", "howToCheck": "Chaîne seule, ou kit avec tendeur et pignons : lisez la liste des pièces."}, {"element": "Maillons", "howToCheck": "Comparez leur nombre et la largeur de la chaîne avec l'ancienne."}]$po_txt$::jsonb,
    r1s_faq = $po_txt$[{"a": "Regardez le carnet d'entretien ou le manuel du constructeur : si le moteur a une courroie, son échéance de changement y figure. Une recherche avec l'immatriculation ou le code moteur aide aussi. En cas de doute, demandez à un garage.", "q": "Comment savoir si ma voiture a une chaîne ou une courroie de distribution ?"}, {"a": "Elle n'a en général pas d'échéance fixe, mais elle n'est pas éternelle. Faites-la contrôler quand le carnet d'entretien le demande. Aucun kilométrage ne vaut pour tous les moteurs à chaîne.", "q": "Faut-il changer une chaîne de distribution ?"}, {"a": "Prenez plutôt le kit : il réunit la chaîne et les pièces qui travaillent avec elle, comme le tendeur et les pignons. Avec une chaîne seule, faites d'abord contrôler ces pièces, car un tendeur, un guide ou un pignon usé se change aussi.", "q": "Chaîne seule ou kit de chaîne de distribution : que choisir ?"}, {"a": "Le véhicule, la marque et le contenu de l'offre font varier le prix : chaîne seule, ou kit avec tendeur et pignons. En garage, la main-d'œuvre compte aussi, car il faut ouvrir le moteur.", "q": "Qu'est-ce qui fait varier le prix d'une chaîne de distribution ?"}]$po_txt$::jsonb,
    r1s_micro_seo_block = $po_txt$<p>La chaîne de distribution se choisit d'après le véhicule et sa motorisation exacte. Vérifiez d'abord que votre moteur a une chaîne, et non une courroie.</p>
<p>Avant le montage, comparez les pièces reçues avec les anciennes.</p>$po_txt$,
    r1s_arg1_title = 'Choix par véhicule',
    r1s_arg1_content = 'Choisissez votre véhicule : seules les chaînes de distribution prévues pour lui s''affichent.',
    r1s_arg2_title = 'Marques en vente',
    r1s_arg2_content = 'Blue Print, Dayco, Febi ou Sasic, selon votre véhicule.',
    r1s_arg3_title = 'Prix sur chaque produit',
    r1s_arg3_content = 'Le prix s''affiche sur chaque produit une fois votre véhicule sélectionné.',
    r1s_arg4_title = 'Chaîne ou courroie',
    r1s_arg4_content = 'Le carnet d''entretien et la motorisation exacte disent ce que votre moteur utilise.'
   WHERE s.r1s_pg_id = '1123';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PO chaine_de_distribution R1 (aller) : % ligne(s) de guide écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '93' AND g.sg_pg_id = '1123' AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = c_apres)
     OR NOT EXISTS (SELECT 1 FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1123' AND md5(coalesce(s.r1s_hero_subtitle, chr(2)) || chr(1) || coalesce(s.r1s_safe_table_rows::text, chr(2)) || chr(1) || coalesce(s.r1s_faq::text, chr(2)) || chr(1) || coalesce(s.r1s_micro_seo_block, chr(2)) || chr(1) || coalesce(s.r1s_arg1_title, chr(2)) || chr(1) || coalesce(s.r1s_arg1_content, chr(2)) || chr(1) || coalesce(s.r1s_arg2_title, chr(2)) || chr(1) || coalesce(s.r1s_arg2_content, chr(2)) || chr(1) || coalesce(s.r1s_arg3_title, chr(2)) || chr(1) || coalesce(s.r1s_arg3_content, chr(2)) || chr(1) || coalesce(s.r1s_arg4_title, chr(2)) || chr(1) || coalesce(s.r1s_arg4_content, chr(2))) = c_guide_apres) THEN
    RAISE EXCEPTION 'mandat PO chaine_de_distribution R1 (aller) : texte relu différent du texte écrit';
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft' FROM public.__seo_gamme g WHERE g.sg_id = '93' AND g.sg_pg_id = '1123')
     OR v_reste_guide IS DISTINCT FROM (SELECT to_jsonb(s) - 'r1s_hero_subtitle' - 'r1s_safe_table_rows' - 'r1s_faq' - 'r1s_micro_seo_block' - 'r1s_arg1_title' - 'r1s_arg1_content' - 'r1s_arg2_title' - 'r1s_arg2_content' - 'r1s_arg3_title' - 'r1s_arg3_content' - 'r1s_arg4_title' - 'r1s_arg4_content' - 'r1s_updated_at' FROM public.__seo_r1_gamme_slots s WHERE s.r1s_pg_id = '1123') THEN
    RAISE EXCEPTION 'mandat PO chaine_de_distribution R1 (aller) : une autre colonne a changé';
  END IF;
END
$po_r1_aller$;
