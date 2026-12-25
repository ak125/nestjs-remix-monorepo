-- =============================================================================
-- Migration : filtre à huile, texte servi de la page gamme R1 corrigé (mandat NU)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme, gamme 7, 1 ligne : sg_content, sg_descrip, sg_title_draft, sg_descrip_draft.
--               Aucun DDL, aucun DELETE. Titre H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix écrits à la main (« dès 5€ », fourchettes, main-d'œuvre), pourcentages et intervalles sans source, promesses de livraison, classement des marques, véhicules cités, liens cassés.
-- TEXTE : rôle, compatibilité, types, prix, marques, précautions, commande, questions fréquentes.
--    Prix : ce qui le fait varier, aucun montant figé. Marques : affichées sur la page et en vente au 25 déc. 2026,
--    par ordre alphabétique. Livraison et retours : renvoi aux pages qui font foi.
--    Sources : rapports des mandats NU et NV.
-- GARDE : la ligne est tenue par ses clés et le md5 de ses cinq textes. État d'origine : écrite ;
--    déjà corrigée : rien à faire ; tout autre état : arrêt, rien n'est écrit.
-- RETOUR : 20261226_seo_r1_filtre_a_huile_texte_corrige_mandat_nu.down.sql, à la main.

DO $nu_filtre_a_huile_aller$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_filtre_a_huile_aller (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_filtre_a_huile_aller (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('4', '7', '6316be6efe3df4d6109ccdba18155e55', '498b088e22eb7bbeec25ddc9416bc324',
     $nu_txt$<h2>Filtre à huile voiture : son rôle</h2>
<p>Le <strong>filtre à huile</strong> retient les impuretés présentes dans l'huile du moteur. L'huile qui circule reste ainsi plus propre. Le filtre se remplace lors de la vidange, aux échéances fixées par le constructeur.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Partez toujours du véhicule, jamais de l'apparence du filtre. Deux filtres qui se ressemblent à l'extérieur peuvent être différents à l'intérieur.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les filtres prévus pour ce véhicule s'affichent.</li>
<li><strong>L'ancien filtre</strong> : comparez la référence inscrite dessus avec celles de la fiche du produit.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, permet à notre équipe de vérifier la référence avant l'achat.</li>
</ul>

<h2>Types de filtre à huile : à visser ou à cartouche</h2>
<ul>
<li><strong>Filtre à visser</strong> : l'élément filtrant est enfermé dans un boîtier en métal. Il se change en entier.</li>
<li><strong>Filtre à cartouche</strong> : seul l'élément filtrant se change. Le boîtier reste sur le moteur.</li>
</ul>
<p>Le type est imposé par le moteur : il ne se choisit pas. Pour comparer les filtres, consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-a-huile">guide d'achat du filtre à huile</a> et la <a href="/reference-auto/filtre-a-huile">définition du filtre à huile</a>.</p>

<h2>Quel est le prix d'un filtre à huile ?</h2>
<p>Le prix dépend du véhicule, du type de filtre et de la marque. Il s'affiche sur chaque filtre une fois votre véhicule sélectionné.</p>
<p>Pour un remplacement en garage, la main-d'œuvre et l'huile neuve s'ajoutent au prix du filtre. Demandez un devis qui sépare ces trois montants.</p>

<h2>Marques de filtre à huile en vente</h2>
<p>Selon votre véhicule, vous trouverez des filtres Blue Print, Bosch, Champion, Coopers Fiaam, Febi, Mann-Filter, Mecafilter, MGA, Misfat, NPS, Purflux ou WIX Filters. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Voyant de pression d'huile allumé en roulant</strong> : arrêtez-vous dès que la circulation le permet, coupez le moteur et ne le redémarrez pas. Ce voyant ne désigne pas à lui seul le filtre.</li>
<li><strong>Huile chaude</strong> : elle peut brûler. Laissez le moteur refroidir avant toute intervention.</li>
<li><strong>Filtre et huile usagés</strong> : ce sont des déchets dangereux. Apportez-les en déchetterie.</li>
</ul>
<p>Pour l'entretien, les signes d'usure et les étapes du remplacement, lisez nos <a href="/blog-pieces-auto/conseils/filtre-a-huile">conseils sur le filtre à huile</a>.</p>

<h2>Commander votre filtre à huile</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>
<p>À voir aussi pour la même vidange : le <a href="/pieces/bouchon-de-vidange-593.html">bouchon de vidange</a>. Les autres filtres sont des pièces différentes : <a href="/pieces/filtre-a-air-8.html">filtre à air</a>, <a href="/pieces/filtre-a-carburant-9.html">filtre à carburant</a> et <a href="/pieces/filtre-de-boite-auto-416.html">filtre de boîte auto</a>.</p>

<h2>Questions fréquentes sur le filtre à huile</h2>
<h3>Quel est le meilleur filtre à huile ?</h3>
<p>C'est d'abord celui qui est prévu pour votre moteur. Entre deux filtres prévus pour le même véhicule, comparez la marque, le contenu de l'emballage (joint fourni ou non) et le prix.</p>
<h3>Le filtre à huile est-il le même en diesel et en essence ?</h3>
<p>Ne vous fiez pas au modèle seul : une même voiture peut avoir un filtre différent selon son moteur. Choisissez la motorisation exacte dans le sélecteur.</p>
<h3>Combien coûte le remplacement d'un filtre à huile ?</h3>
<p>Le total comprend le filtre, l'huile neuve et la main-d'œuvre. Il change selon le véhicule et le garage : demandez un devis détaillé.</p>$nu_txt$,
     'Filtre à huile | BOSCH, MANN FILTER, PURFLUX | AutoMecanik',
     'Filtre à huile à visser ou à cartouche : sélectionnez votre véhicule pour voir les références compatibles. Expédié sous 24-48h.',
     'Filtre à huile compatible avec votre véhicule | AutoMecanik',
     'Filtre à huile à visser ou à cartouche : sélectionnez votre véhicule pour voir les références compatibles. Expédié sous 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_filtre_a_huile_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_filtre_a_huile_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU filtre_a_huile (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_huile (aller) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_filtre_a_huile_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_filtre_a_huile_aller t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_huile (aller) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_filtre_a_huile_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_huile (aller) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_filtre_a_huile_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU filtre_a_huile (aller) : une autre colonne a changé';
  END IF;
END
$nu_filtre_a_huile_aller$;
