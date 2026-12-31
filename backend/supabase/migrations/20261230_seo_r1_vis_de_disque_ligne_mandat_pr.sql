-- =============================================================================
-- Migration : vis de disque, ligne de texte de la page gamme R1 (mandat PR)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme, gamme 54 : une ligne ajoutée, sg_id 107. Aucun DDL, aucun UPDATE, aucun DELETE.
--               Titre et description Google, grand titre servi et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : la gamme 54 n'a aucune ligne dans cette table, sa page s'affiche donc sans texte.
-- NUMÉRO : sg_id 107, le premier libre au 30 décembre 2026. Le sg_id 54 est celui de la gamme 412, à ne pas confondre.
-- TITRE GOOGLE : sg_title_draft et sg_descrip_draft restent vides. Remplis, ils passeraient devant la formule du code.
-- TEXTE : un fait technique tient par deux éditeurs indépendants ; une précaution à une seule source
--    est attribuée. Rapport du mandat PR.
-- GARDE : arrêt sans rien écrire si la gamme 54 a déjà une autre ligne ou si le sg_id 107 est pris.
--    Notre ligne déjà en place : rien à faire.
-- RETOUR : 20261230_seo_r1_vis_de_disque_ligne_mandat_pr.down.sql, à la main.
-- =============================================================================

DO $pr_54_aller$
DECLARE
  c_apres  constant text := '7854c9512193ff662b4074082a12c0d4';
  v_lignes integer;
  v_texte  text;
  v_rows   integer;
BEGIN
  -- La clé primaire est (sg_id, sg_pg_id) : elle n'empêche pas seule deux lignes pour une même gamme.
  LOCK TABLE public.__seo_gamme IN SHARE ROW EXCLUSIVE MODE;

  -- Empreinte : md5 des champs, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  SELECT count(*), min(md5(coalesce(g.sg_id, chr(2)) || chr(1) || coalesce(g.sg_pg_id, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_keywords, chr(2)) || chr(1) || coalesce(g.sg_h1, chr(2)) || chr(1) || coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2)) || chr(1) || coalesce(g.sg_content_draft, chr(2)) || chr(1) || coalesce(g.sg_draft_source, chr(2)) || chr(1) || coalesce(g.sg_draft_llm_model, chr(2)) || chr(1) || coalesce(g.sg_draft_updated_at::text, chr(2)))) INTO v_lignes, v_texte
    FROM public.__seo_gamme g WHERE g.sg_pg_id = '54';

  IF v_lignes = 1 AND v_texte = c_apres THEN
    RAISE NOTICE 'mandat PR vis_de_disque R1 (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_lignes <> 0 THEN
    RAISE EXCEPTION 'mandat PR vis_de_disque R1 (aller) : la gamme 54 a déjà % ligne(s) ; rien n''est écrit', v_lignes;
  END IF;
  IF EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '107') THEN
    RAISE EXCEPTION 'mandat PR vis_de_disque R1 (aller) : le sg_id 107 est pris ; rien n''est écrit';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.pieces_gamme p WHERE p.pg_id = 54 AND p.pg_alias = 'vis-de-disque') THEN
    RAISE EXCEPTION 'mandat PR vis_de_disque R1 (aller) : la gamme 54 n''est pas la vis de disque ; rien n''est écrit';
  END IF;

  INSERT INTO public.__seo_gamme
    (sg_id, sg_pg_id, sg_title, sg_descrip, sg_keywords, sg_h1, sg_title_draft, sg_descrip_draft, sg_content)
  VALUES (
    '107',
    '54',
    'Vis de disque : sélectionnez votre véhicule | AutoMecanik',
    'Vis de disque : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
    'Vis de disque',
    'Vis de disque — trouvez la référence compatible avec votre véhicule',
    NULL,
    NULL,
    $pr_txt$<h2>Rôle</h2>
<p>La vis de disque, aussi appelée vis de fixation de disque de frein, place le <a href="/pieces/disque-de-frein-82.html">disque de frein</a> sur le moyeu, la pièce qui porte la roue. Elle empêche le disque de bouger pendant le montage.</p>
<p>Elle ne remplace jamais les vis ou les écrous de roue. Sans eux, la roue n'est pas fixée.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>La vis de disque n'existe pas sur toutes les voitures, et sa taille change d'un modèle à l'autre. Partez donc toujours du véhicule.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seules les vis de disque prévues pour ce véhicule s'affichent.</li>
<li><strong>La date de fabrication</strong> : comparez la date de votre voiture avec la période indiquée sur le produit.</li>
<li><strong>La vis d'origine</strong> : si vous l'avez encore, posez-la à côté des photos du produit. La longueur, le filetage et l'empreinte de la tête doivent être les mêmes.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>

<h2>Types de vis de disque</h2>
<ul>
<li><strong>Selon le filetage</strong> : il s'écrit avec la lettre M et un chiffre, par exemple M6 ou M8. Ce chiffre est le diamètre en millimètres. Deux vis du même diamètre peuvent avoir des longueurs différentes.</li>
<li><strong>À l'unité ou par lot</strong> : certaines boîtes contiennent une seule vis, d'autres plusieurs. Comptez celles qu'il vous faut pour les deux côtés de la voiture.</li>
<li><strong>Livrée avec le disque</strong> : certains fabricants mettent les vis dans la boîte de leurs disques. Lisez la fiche du disque avant de commander des vis en plus.</li>
</ul>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/vis-de-disque">définition de la vis de disque</a>.</p>

<h2>Quel est le prix d'une vis de disque ?</h2>
<p>Choisissez votre véhicule : chaque vis s'affiche avec son prix. Il change avec la marque, la taille et le nombre de vis dans la boîte.</p>
<p>Pour bien comparer, ramenez le prix d'un lot à celui d'une seule vis.</p>

<h2>Les marques de vis de disque en vente</h2>
<p>Selon votre véhicule, vous trouverez des vis de disque ATE, Delphi, Febi ou MGA. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Vis abîmée ou manquante</strong> : ne remontez pas une vis rouillée, à la tête arrondie ou au filetage usé. Prenez-en une neuve. S'il en manque une, remplacez-la aussi.</li>
<li><strong>Vis à usage unique</strong> : certaines vis ne doivent pas être remontées, par exemple celles qui sont déjà enduites de frein-filet. La notice du constructeur le dit.</li>
<li><strong>Vis qui résiste</strong> : ne forcez pas, la tête peut s'abîmer. Laissez un professionnel la retirer.</li>
<li><strong>Serrage</strong> : respectez la valeur donnée par le constructeur. Selon Brembo, il ne faut pas utiliser de visseuse à chocs pour monter un disque de frein.</li>
<li><strong>Graisse et frein-filet</strong> : le frein-filet est une colle contre le desserrage. Ne mettez l'un ou l'autre que si la notice du constructeur le demande. Les plaquettes et la surface de freinage du disque doivent rester sans graisse.</li>
<li><strong>Travail sur les freins</strong> : les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
</ul>

<h2>Commander vos vis de disque</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Vous avez 14 jours après réception pour changer d'avis : les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>$pr_txt$
  );
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN
    RAISE EXCEPTION 'mandat PR vis_de_disque R1 (aller) : % ligne(s) écrite(s) au lieu de 1', v_rows;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  IF NOT EXISTS (SELECT 1 FROM public.__seo_gamme g WHERE g.sg_id = '107' AND g.sg_pg_id = '54'
                  AND md5(coalesce(g.sg_id, chr(2)) || chr(1) || coalesce(g.sg_pg_id, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_keywords, chr(2)) || chr(1) || coalesce(g.sg_h1, chr(2)) || chr(1) || coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2)) || chr(1) || coalesce(g.sg_content_draft, chr(2)) || chr(1) || coalesce(g.sg_draft_source, chr(2)) || chr(1) || coalesce(g.sg_draft_llm_model, chr(2)) || chr(1) || coalesce(g.sg_draft_updated_at::text, chr(2))) = c_apres) THEN
    RAISE EXCEPTION 'mandat PR vis_de_disque R1 (aller) : texte relu différent du texte écrit';
  END IF;
END
$pr_54_aller$;
