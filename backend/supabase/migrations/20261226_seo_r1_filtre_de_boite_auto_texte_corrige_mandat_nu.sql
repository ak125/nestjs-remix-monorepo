-- =============================================================================
-- Migration : filtre de boîte auto, texte servi de la page gamme R1 corrigé (mandat NU)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme, gamme 416, 1 ligne : sg_content.
--               Aucun DDL, aucun DELETE. Titre H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix écrits à la main, intervalles en km, durée de main-d'œuvre, classement des marques.
-- TEXTE : rôle, compatibilité, types, prix, marques, précautions, commande, questions fréquentes.
--    Prix : ce qui le fait varier, aucun montant figé. Marques : affichées sur la page et en vente au 25 déc. 2026,
--    par ordre alphabétique. Livraison et retours : renvoi aux pages qui font foi.
--    Sources : rapports des mandats NU et NV.
-- GARDE : la ligne est tenue par ses clés et le md5 de ses cinq textes. État d'origine : écrite ;
--    déjà corrigée : rien à faire ; tout autre état : arrêt, rien n'est écrit.
-- RETOUR : 20261226_seo_r1_filtre_de_boite_auto_texte_corrige_mandat_nu.down.sql, à la main.

DO $nu_filtre_de_boite_auto_aller$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_filtre_de_boite_auto_aller (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_filtre_de_boite_auto_aller (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('seo_416', '416', '433d8d21130de6ea1517532f847136bb', '10ece3c1a84a0548393075a3ff9df27b',
     $nu_txt$<h2>Filtre de boîte auto : son rôle</h2>
<p>Le <strong>filtre de boîte automatique</strong> retient les impuretés de l'huile de la boîte de vitesses. On l'appelle aussi filtre à huile de boîte auto. Il se change en même temps que l'huile de la boîte.</p>

<h2>Trouver la référence compatible avec votre boîte</h2>
<p>Un filtre est prévu pour un type de boîte précis.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur.</li>
<li><strong>La boîte</strong> : vérifiez le type de boîte sur la fiche du produit. En cas de doute, demandez à votre garage.</li>
<li><strong>L'huile</strong> : prenez celle indiquée dans le document d'entretien du véhicule.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, permet à notre équipe de vérifier la référence avant l'achat.</li>
</ul>

<h2>Types de filtre de boîte auto : seul ou en kit</h2>
<ul>
<li><strong>Filtre seul</strong> : les joints et l'huile sont à prévoir à part.</li>
<li><strong>Kit de vidange</strong> : le filtre est vendu avec des joints et, selon le kit, l'huile. Lisez la composition sur la fiche du produit.</li>
</ul>
<p>Pour en savoir plus, consultez la <a href="/reference-auto/filtre-de-boite-auto">définition du filtre de boîte auto</a>.</p>

<h2>Quel est le prix d'un filtre de boîte auto ?</h2>
<p>Le prix dépend du type de boîte, de la marque et du contenu : filtre seul ou kit. Il s'affiche sur chaque produit une fois votre véhicule sélectionné.</p>
<p>Pour un remplacement en garage, l'huile de boîte, les joints et la main-d'œuvre s'ajoutent au prix du filtre. Demandez un devis qui sépare ces montants.</p>

<h2>Marques de filtre de boîte auto en vente</h2>
<p>Selon votre véhicule, vous trouverez notamment des filtres Blue Print, Mann-Filter ou WIX Filters. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Confiez ce remplacement à un professionnel.</strong></li>
<li><strong>Véhicule hybride</strong> : selon ZF, seul un spécialiste formé à la haute tension peut intervenir.</li>
<li><strong>Ne vous glissez jamais sous un véhicule tenu par un cric.</strong></li>
<li><strong>Avant le démarrage du moteur</strong>, la boîte doit être remplie d'huile neuve.</li>
</ul>
<p>Pour l'entretien, les signes d'usure et les étapes du remplacement, lisez nos <a href="/blog-pieces-auto/conseils/filtre-de-boite-auto">conseils sur le filtre de boîte auto</a>.</p>

<h2>Commander votre filtre de boîte auto</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>
<p>Le <a href="/pieces/filtre-a-huile-7.html">filtre à huile</a> du moteur est une pièce différente.</p>

<h2>Questions fréquentes sur le filtre de boîte auto</h2>
<h3>Quel est le meilleur filtre de boîte auto ?</h3>
<p>C'est celui qui est prévu pour votre type de boîte. Entre deux produits prévus pour la même boîte, comparez la marque, le contenu (filtre seul ou kit) et le prix.</p>
<h3>Le filtre à huile du moteur convient-il à la boîte automatique ?</h3>
<p>Non. Ce sont deux pièces différentes : la boîte automatique a sa propre huile et son propre filtre.</p>
<h3>Combien coûte le remplacement d'un filtre de boîte auto ?</h3>
<p>Le total comprend le filtre, les joints, l'huile de boîte et la main-d'œuvre. Il change selon la boîte et le garage : demandez un devis détaillé.</p>$nu_txt$,
     'Filtre de boîte auto : sélectionnez votre véhicule | AutoMecanik',
     'Filtre de boîte auto : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Filtre de boîte auto : prix | AutoMecanik',
     'Filtre de boîte automatique. Sélectionnez votre véhicule. Expédié sous 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_filtre_de_boite_auto_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_filtre_de_boite_auto_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU filtre_de_boite_auto (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_de_boite_auto (aller) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_filtre_de_boite_auto_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_filtre_de_boite_auto_aller t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_de_boite_auto (aller) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_filtre_de_boite_auto_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_de_boite_auto (aller) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_filtre_de_boite_auto_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU filtre_de_boite_auto (aller) : une autre colonne a changé';
  END IF;
END
$nu_filtre_de_boite_auto_aller$;
