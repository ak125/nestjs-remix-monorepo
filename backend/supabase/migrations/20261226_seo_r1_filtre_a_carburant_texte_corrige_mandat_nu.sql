-- =============================================================================
-- Migration : filtre à carburant, texte servi de la page gamme R1 corrigé (mandat NU)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme, gamme 9, 1 ligne : sg_content.
--               Aucun DDL, aucun DELETE. Titre H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix écrits à la main, « 2000 bars », intervalles en km, classement des marques, symptômes sans source, liens cassés.
-- TEXTE : rôle, compatibilité, types, prix, marques, précautions, commande, questions fréquentes.
--    Prix : ce qui le fait varier, aucun montant figé. Marques : celles en vente au 25 déc. 2026,
--    par ordre alphabétique. Livraison et retours : renvoi aux pages qui font foi.
--    Sources : rapport du mandat NU.
-- GARDE : la ligne est tenue par ses clés et le md5 de ses cinq textes. État d'origine : écrite ;
--    déjà corrigée : rien à faire ; tout autre état : arrêt, rien n'est écrit.
-- RETOUR : 20261226_seo_r1_filtre_a_carburant_texte_corrige_mandat_nu.down.sql, à la main.

DO $nu_filtre_a_carburant_aller$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_filtre_a_carburant_aller (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_filtre_a_carburant_aller (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('6', '9', '59aa5df4d5b9a2161f1fa1ede21b90c3', '6920f7a54066c26fb0ee925971d8453f',
     $nu_txt$<h2>Filtre à carburant : son rôle</h2>
<p>Le <strong>filtre à carburant</strong> retient les impuretés du carburant avant qu'elles n'atteignent la pompe et les injecteurs. En diesel, il aide aussi à séparer l'eau du carburant. On l'appelle aussi filtre à gazole ou filtre à essence.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Partez toujours du véhicule, jamais de l'apparence du filtre.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les filtres prévus pour ce véhicule s'affichent.</li>
<li><strong>L'ancien filtre</strong> : comparez la référence inscrite dessus avec celles de la fiche du produit.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, permet à notre équipe de vérifier la référence avant l'achat.</li>
</ul>

<h2>Types de filtre à carburant : diesel ou essence</h2>
<ul>
<li><strong>Filtre diesel</strong> : il retient les impuretés et, sur beaucoup de modèles, sépare l'eau du gazole.</li>
<li><strong>Filtre essence</strong> : il retient les impuretés de l'essence.</li>
<li><strong>Filtre complet ou élément seul</strong> : selon le véhicule, le filtre se change avec son boîtier, ou seul l'élément filtrant se change.</li>
</ul>
<p>Vérifiez le carburant indiqué sur la fiche du produit. Pour en savoir plus, consultez la <a href="/reference-auto/filtre-a-carburant">définition du filtre à carburant</a>.</p>

<h2>Quel est le prix d'un filtre à carburant ?</h2>
<p>Le prix dépend du véhicule, du carburant, de la marque et du type de filtre : complet ou élément seul. Il s'affiche sur chaque filtre une fois votre véhicule sélectionné.</p>
<p>Pour un remplacement en garage, la main-d'œuvre s'ajoute au prix du filtre. Elle dépend de l'accès au filtre : demandez un devis.</p>

<h2>Marques de filtre à carburant en vente</h2>
<p>Selon votre véhicule, vous trouverez des filtres Blue Print, Bosch, Champion, Coopers Fiaam, Delphi, Febi, Mann-Filter, Mecafilter, MGA, Misfat, NPS, Purflux ou WIX Filters. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Le carburant est inflammable</strong> : pas de flamme, d'étincelle ni de cigarette à proximité, et un endroit bien aéré.</li>
<li><strong>Le circuit de carburant est sous pression</strong> : une fuite peut blesser. Confiez l'intervention à un professionnel si vous n'avez pas l'habitude.</li>
<li><strong>Eau du filtre diesel</strong> : selon Kia, elle contient du carburant et peut prendre feu. Essuyez-la aussitôt.</li>
<li><strong>Remplacement</strong> : respectez les échéances du constructeur, sans attendre que le filtre soit bouché.</li>
</ul>
<p>Pour l'entretien, les signes d'usure et les étapes du remplacement, lisez nos <a href="/blog-pieces-auto/conseils/filtre-a-carburant">conseils sur le filtre à carburant</a>.</p>

<h2>Commander votre filtre à carburant</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>
<p>Les autres filtres sont des pièces différentes : <a href="/pieces/filtre-a-air-8.html">filtre à air</a> et <a href="/pieces/filtre-a-huile-7.html">filtre à huile</a>.</p>

<h2>Questions fréquentes sur le filtre à carburant</h2>
<h3>Quel est le meilleur filtre à carburant ?</h3>
<p>C'est d'abord celui qui est prévu pour votre moteur et son carburant. Entre deux filtres prévus pour le même véhicule, comparez la marque, le contenu de l'emballage (joints fournis ou non) et le prix.</p>
<h3>Le filtre à gazole et le filtre à carburant sont-ils la même pièce ?</h3>
<p>Oui. « Filtre à carburant » est le nom général. On dit filtre à gazole pour un moteur diesel et filtre à essence pour un moteur essence.</p>
<h3>Combien coûte le remplacement d'un filtre à carburant ?</h3>
<p>Le total comprend le filtre et la main-d'œuvre. Il change selon le véhicule et le garage : demandez un devis détaillé.</p>$nu_txt$,
     'Filtre à carburant : sélectionnez votre véhicule | AutoMecanik',
     'Filtre à carburant : sélectionnez votre véhicule pour voir uniquement les références compatibles. Expédié sous 24-48h.',
     'Filtre à carburant : prix, marques et compatibilité | AutoMecanik',
     'Filtre à carburant. Mann Filter, Bosch, Purflux. Sélectionnez votre véhicule pour les références compatibles. Expédié sous 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_filtre_a_carburant_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_filtre_a_carburant_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU filtre_a_carburant (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_carburant (aller) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_filtre_a_carburant_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_filtre_a_carburant_aller t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_carburant (aller) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_filtre_a_carburant_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_carburant (aller) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_filtre_a_carburant_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU filtre_a_carburant (aller) : une autre colonne a changé';
  END IF;
END
$nu_filtre_a_carburant_aller$;
