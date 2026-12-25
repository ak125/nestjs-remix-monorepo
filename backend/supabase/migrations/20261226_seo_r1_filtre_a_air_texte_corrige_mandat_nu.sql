-- =============================================================================
-- Migration : filtre à air, texte servi de la page gamme R1 corrigé (mandat NU)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme, gamme 8, 1 ligne : sg_content, sg_descrip, sg_descrip_draft.
--               Aucun DDL, aucun DELETE. Titre H1 et adresse de page inchangés.
-- =============================================================================
-- POURQUOI : prix écrits à la main (« dès 8€ »), chiffres de consommation et de filtration sans source, « 100% compatibles », classement des marques, véhicules cités.
-- TEXTE : rôle, compatibilité, types, prix, marques, précautions, commande, questions fréquentes.
--    Prix : ce qui le fait varier, aucun montant figé. Marques : celles en vente au 25 déc. 2026,
--    par ordre alphabétique. Livraison et retours : renvoi aux pages qui font foi.
--    Sources : rapport du mandat NU.
-- GARDE : la ligne est tenue par ses clés et le md5 de ses cinq textes. État d'origine : écrite ;
--    déjà corrigée : rien à faire ; tout autre état : arrêt, rien n'est écrit.
-- RETOUR : 20261226_seo_r1_filtre_a_air_texte_corrige_mandat_nu.down.sql, à la main.

DO $nu_filtre_a_air_aller$
DECLARE
  v_total  constant integer := 1;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 des cinq textes, séparés par chr(1) ; un champ vide (NULL) vaut chr(2).
  CREATE TEMP TABLE nu_filtre_a_air_aller (sg_id text, sg_pg_id text, md5_avant text, md5_apres text, sg_content text, sg_title text, sg_descrip text, sg_title_draft text, sg_descrip_draft text, PRIMARY KEY (sg_id, sg_pg_id)) ON COMMIT DROP;
  INSERT INTO nu_filtre_a_air_aller (sg_id, sg_pg_id, md5_avant, md5_apres, sg_content, sg_title, sg_descrip, sg_title_draft, sg_descrip_draft) VALUES
    ('5', '8', 'a5ea7e18deeac4096eec9791850c4244', 'e6a83f277f1565d40ed228888dc96100',
     $nu_txt$<h2>Filtre à air voiture : son rôle</h2>
<p>Le <strong>filtre à air</strong> retient les poussières de l'air avant son entrée dans le moteur. Il est logé dans un boîtier fermé.</p>

<h2>Trouver la référence compatible avec votre voiture</h2>
<p>Le filtre doit avoir exactement la forme et les dimensions du boîtier.</p>
<ul>
<li><strong>Le véhicule</strong> : choisissez la marque, le modèle, l'année et la motorisation exacte dans le sélecteur. Seuls les filtres prévus pour ce véhicule s'affichent.</li>
<li><strong>L'ancien filtre</strong> : comparez sa forme, ses dimensions et sa référence avec celles de la fiche du produit.</li>
<li><strong>En cas de doute</strong> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, permet à notre équipe de vérifier la référence avant l'achat.</li>
</ul>

<h2>Types de filtre à air : plat ou rond</h2>
<ul>
<li><strong>Filtre plat</strong>, aussi appelé panneau : un cadre rectangulaire.</li>
<li><strong>Filtre rond</strong> : un anneau ou un cylindre.</li>
</ul>
<p>La forme est imposée par le boîtier : elle ne se choisit pas. Pour comparer les filtres, consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-a-air">guide d'achat du filtre à air</a> et la <a href="/reference-auto/filtre-a-air">définition du filtre à air</a>.</p>

<h2>Quel est le prix d'un filtre à air ?</h2>
<p>Le prix dépend du véhicule, de la forme et de la taille du filtre, et de la marque. Il s'affiche sur chaque filtre une fois votre véhicule sélectionné.</p>
<p>Pour un remplacement en garage, la main-d'œuvre s'ajoute au prix du filtre. Elle dépend de l'accès au boîtier : demandez un devis.</p>

<h2>Marques de filtre à air en vente</h2>
<p>Selon votre véhicule, vous trouverez des filtres Blue Print, Bosch, Champion, Coopers Fiaam, Corteco, Febi, Mann-Filter, Mecafilter, MGA, Misfat, NPS, Purflux ou WIX Filters. Cette liste est alphabétique : ce n'est pas un classement.</p>

<h2>Avant de commander : les précautions</h2>
<ul>
<li><strong>Ne roulez jamais sans filtre à air</strong> : selon Nissan, un retour de flamme du moteur peut alors vous brûler.</li>
<li><strong>Diesel ou essence</strong> : ne montez jamais un filtre prévu pour un moteur diesel sur un moteur essence, ni l'inverse.</li>
<li><strong>Un filtre en papier ne se nettoie pas, il se remplace</strong> : l'air comprimé peut le percer.</li>
</ul>
<p>Pour l'entretien, les signes d'usure et les étapes du remplacement, lisez nos <a href="/blog-pieces-auto/conseils/filtre-a-air">conseils sur le filtre à air</a>.</p>

<h2>Commander votre filtre à air</h2>
<p>Sélectionnez votre véhicule, comparez les références proposées, puis ajoutez votre choix au panier. Expédié sous 24-48h.</p>
<p>Les délais et les frais de livraison sont sur la <a href="/legal/shipping">page Livraison</a>. Les conditions de retour sont dans nos <a href="/legal/cgv">conditions générales de vente</a>.</p>
<p>Les autres filtres sont des pièces différentes : <a href="/pieces/filtre-d-habitacle-424.html">filtre d'habitacle</a>, <a href="/pieces/filtre-a-huile-7.html">filtre à huile</a> et <a href="/pieces/filtre-a-carburant-9.html">filtre à carburant</a>.</p>

<h2>Questions fréquentes sur le filtre à air</h2>
<h3>Quel est le meilleur filtre à air ?</h3>
<p>C'est d'abord celui qui a la forme et les dimensions prévues pour votre boîtier. Entre deux filtres prévus pour le même véhicule, comparez la marque et le prix.</p>
<h3>Le filtre à air est-il le même en diesel et en essence ?</h3>
<p>Ne vous fiez pas au modèle seul : une même voiture peut avoir un filtre différent selon son moteur. Choisissez la motorisation exacte dans le sélecteur.</p>
<h3>Le filtre à air et le filtre d'habitacle sont-ils la même pièce ?</h3>
<p>Non. Le filtre à air protège le moteur. Le filtre d'habitacle, ou filtre à pollen, filtre l'air que vous respirez dans la voiture.</p>$nu_txt$,
     'Filtre à air : sélectionnez votre véhicule | AutoMecanik',
     'Filtre à air moteur : sélectionnez votre véhicule pour voir les références compatibles et comparer les marques. Expédié sous 24-48h.',
     'Filtre à air voiture | Prix, références compatibles | AutoMecanik',
     'Filtre à air moteur : sélectionnez votre véhicule pour voir les références compatibles et comparer les marques. Expédié sous 24-48h.');

  PERFORM 1 FROM public.__seo_gamme g JOIN nu_filtre_a_air_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id FOR UPDATE OF g;

  SELECT count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM nu_filtre_a_air_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NU filtre_a_air (aller) : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_air (aller) : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') INTO v_reste
    FROM public.__seo_gamme g JOIN nu_filtre_a_air_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id;

  UPDATE public.__seo_gamme g
     SET sg_content = t.sg_content, sg_title = t.sg_title, sg_descrip = t.sg_descrip, sg_title_draft = t.sg_title_draft, sg_descrip_draft = t.sg_descrip_draft
    FROM nu_filtre_a_air_aller t
   WHERE g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id AND md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_air (aller) : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : un déclencheur réécrit les accents.
  SELECT count(*) INTO v_apres FROM nu_filtre_a_air_aller t JOIN public.__seo_gamme g ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id WHERE md5(coalesce(g.sg_content, chr(2)) || chr(1) || coalesce(g.sg_title, chr(2)) || chr(1) || coalesce(g.sg_descrip, chr(2)) || chr(1) || coalesce(g.sg_title_draft, chr(2)) || chr(1) || coalesce(g.sg_descrip_draft, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NU filtre_a_air (aller) : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(g.sg_id, to_jsonb(g) - 'sg_content' - 'sg_title' - 'sg_descrip' - 'sg_title_draft' - 'sg_descrip_draft') FROM public.__seo_gamme g JOIN nu_filtre_a_air_aller t ON g.sg_id = t.sg_id AND g.sg_pg_id = t.sg_pg_id) THEN
    RAISE EXCEPTION 'mandat NU filtre_a_air (aller) : une autre colonne a changé';
  END IF;
END
$nu_filtre_a_air_aller$;
