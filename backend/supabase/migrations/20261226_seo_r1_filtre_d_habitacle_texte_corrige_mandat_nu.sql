-- =============================================================================
-- Migration : filtre d'habitacle, texte servi de la page gamme R1 corrigé (mandat NU)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme, gamme 424, 1 ligne : sg_content.
--               Aucun DDL, aucun DELETE. Titre H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix écrits à la main, « 30 000 références », « interchangeables », « 5-10 min sans outil », intervalles en km, classement des marques.
-- TEXTE : rôle, compatibilité, types, prix, marques, précautions, commande, questions fréquentes.
--    Prix : ce qui le fait varier, aucun montant figé. Marques : celles en vente au 25 déc. 2026,
--    par ordre alphabétique. Livraison et retours : renvoi aux pages qui font foi.
--    Sources : rapport du mandat NU.
-- GARDE : la ligne est tenue par ses clés et le md5 de ses cinq textes. État d'origine : écrite ;
--    déjà corrigée : rien à faire ; tout autre état : arrêt, rien n'est écrit.
-- RETOUR : 20261226_seo_r1_filtre_d_habitacle_texte_corrige_mandat_nu.down.sql, à la main.

DO $nu_filtre_d_habitacle_aller$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_filtre_d_habitacle_aller (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_filtre_d_habitacle_aller (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('56', '424', 'c1f53250c7fd5fcb7c92266a590906f5', 'e44afafd6bc38236d7e1366c49808ab9',
     $nu_txt$<h2>Filtre d'habitacle : son rôle</h2>
<p>Le <strong>filtre d'habitacle</strong>, aussi appelé filtre à pollen, retient les pollens et les poussières de l'air envoyé dans la voiture par la ventilation. Il se trouve souvent derrière la boîte à gants ou sous le tableau de bord, parfois sous le capot, au pied du pare-brise.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le filtre doit avoir la forme et les dimensions de son logement.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les filtres prévus pour ce véhicule s'affichent.</li>
<li><strong>L'ancien filtre</strong> : comparez sa forme, ses dimensions et sa référence avec celles de la fiche du produit.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, permet à notre équipe de vérifier la référence avant l'achat.</li>
</ul>

<h2>Types de filtre d'habitacle : classique ou à charbon actif</h2>
<ul>
<li><strong>Filtre classique</strong> : il retient les pollens et les poussières.</li>
<li><strong>Filtre à charbon actif</strong> : il retient aussi une partie des odeurs et des gaz de la circulation.</li>
</ul>
<p>Pour en savoir plus, consultez la <a href="/reference-auto/filtre-d-habitacle">définition du filtre d'habitacle</a>.</p>

<h2>Quel est le prix d'un filtre d'habitacle ?</h2>
<p>Le prix dépend du véhicule, du type de filtre (classique ou à charbon actif) et de la marque. Il s'affiche sur chaque filtre une fois votre véhicule sélectionné.</p>
<p>Pour un remplacement en garage, la main-d'œuvre s'ajoute au prix du filtre. Elle dépend de l'accès au filtre : demandez un devis.</p>

<h2>Marques de filtre d'habitacle en vente</h2>
<p>Selon votre véhicule, vous trouverez des filtres Blue Print, Bosch, Champion, Coopers Fiaam, Corteco, Delphi, Febi, Mann-Filter, Mecafilter, MGA, Misfat, NPS, Purflux ou WIX Filters. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Sens du filtre</strong> : les flèches imprimées dessus indiquent le sens de montage.</li>
<li><strong>Position</strong> : le filtre doit être bien calé dans son logement.</li>
<li><strong>Ne roulez pas sans filtre</strong> : les poussières et les pollens entreraient dans la voiture.</li>
</ul>
<p>Pour l'entretien, les signes d'usure et les étapes du remplacement, lisez nos <a href="/blog-pieces-auto/conseils/filtre-d-habitacle">conseils sur le filtre d'habitacle</a>.</p>

<h2>Commander votre filtre d'habitacle</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>
<p>Le <a href="/pieces/filtre-a-air-8.html">filtre à air</a> est une pièce différente : il protège le moteur.</p>

<h2>Questions fréquentes sur le filtre d'habitacle</h2>
<h3>Le filtre à pollen et le filtre d'habitacle sont-ils la même pièce ?</h3>
<p>Oui, ce sont deux noms de la même pièce. Le filtre à air est une autre pièce : il protège le moteur.</p>
<h3>Quel est le meilleur filtre d'habitacle ?</h3>
<p>Cela dépend de votre besoin. Un filtre classique suffit contre les pollens et les poussières. Un filtre à charbon actif agit aussi sur les odeurs et une partie des gaz, ce qui est utile en ville.</p>
<h3>Le filtre d'habitacle est-il le même en diesel et en essence ?</h3>
<p>Il filtre l'air de la ventilation, pas celui du moteur. Choisissez tout de même la motorisation exacte dans le sélecteur : c'est elle qui donne les références prévues pour votre voiture.</p>$nu_txt$,
     'Filtre d''habitacle : sélectionnez votre véhicule | AutoMecanik',
     'Filtre d''habitacle : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Filtre d''habitacle : prix, marques | AutoMecanik',
     'Filtre d''habitacle. Mann Filter, Bosch, Purflux. Sélectionnez votre véhicule. Expédié sous 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_filtre_d_habitacle_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_filtre_d_habitacle_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU filtre_d_habitacle (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_d_habitacle (aller) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_filtre_d_habitacle_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_filtre_d_habitacle_aller t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_d_habitacle (aller) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_filtre_d_habitacle_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_d_habitacle (aller) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_filtre_d_habitacle_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU filtre_d_habitacle (aller) : une autre colonne a changé';
  END IF;
END
$nu_filtre_d_habitacle_aller$;
