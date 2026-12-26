-- =============================================================================
-- Migration : erreurs des pages constructeur et véhicule (mandat MG)
-- Date      : 2026-12-23
-- Scope     : public.__seo_marque (sm_descrip), 1 ligne : Renault ;
--             public.__seo_r7_pages, 36 lignes ;
--             public.__seo_r8_pages, 154 lignes.
--             Aucun DDL, aucun DELETE. Tables de versions non touchées.
-- =============================================================================
-- POURQUOI
-- A. La description Renault montrait un reste de gabarit (« Variables: »).
-- B. La cylindrée et la puissance étaient attribuées au champ D.2 de la carte
--    grise. Directive 1999/37/CE : P.1 cylindrée, P.2 puissance en kW.
-- C. Le même tableau de kilométrages, sans source, servait aux 36 marques.
--    Alfa Romeo (marque_id 13) portait en plus deux intervalles sans source : ses
--    poids et ses scores sont ramenés à ceux d'un bloc sans intervalle propre.
-- D. Le VIN était attribué au champ D.2 ; il est au champ E. Texte non servi au
--    2026-12-23 : seules les lignes INDEX le sont, et aucune des 154 ne l'est.
-- GARDE : nombre de lignes exact (1, 36, 154), texte d'origine présent une seule
-- fois, content_main égal à l'assemblage des blocs avant et après. Tout écart :
-- erreur, rien n'est écrit. Déjà corrigé partout : rien à faire.
-- EMPREINTES : content_fingerprint et normalized_text_fingerprint sont recalculées
-- comme le font les deux enrichers (sha256 du texte, sha256 du texte normalisé).
-- Le retour arrière est dans le fichier .down.sql voisin.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $mandat_mg$
DECLARE
  v_a integer; v_b integer; v_d integer;
  v_a2 integer; v_b2 integer; v_d2 integer;
  v_rows integer;
BEGIN
  -- Textes R7 avant et après, page par page.
  CREATE TEMP TABLE mg_r7 ON COMMIT DROP AS
  SELECT id, marque_id,
         '(information sur votre carte grise, champ D.2)'::text AS b_avant,
         '(sur votre carte grise : champ P.1 pour la cylindrée, champ P.2 pour la puissance en kW)'::text AS b_apres,
         E'| Pièce | Intervalle recommandé |\n|---|---|\n| Plaquettes de frein | 30 000 - 50 000 km |\n| Disques de frein | 60 000 - 80 000 km |\n| Kit de distribution | 80 000 - 120 000 km |\n| Filtre à huile | 15 000 - 20 000 km |\n| Filtre à air | 20 000 - 40 000 km |\n| Amortisseurs | 80 000 - 100 000 km |'
        || CASE WHEN marque_id = 13 THEN
             E'\n\n**Spécificités ALFA ROMEO :**\n- **Courroie de distribution Multiair** : 120\u202F000 km / 5 ans — Incluant galets tendeurs et pompe à eau\n- **Huile moteur TBi** : 15\u202F000 km / 1 ans — Huile 5W-30 ACEA C3 préconisée'
           ELSE '' END AS c_avant,
         E'| Pièce | Intervalle recommandé |\n|---|---|\n| Toutes les pièces d''entretien | Consultez le programme d''entretien de votre version '
        || marque_name || ' : il tient compte du moteur et des conditions d''utilisation. Un kilométrage commun à toute la marque ne serait pas fiable. |' AS c_apres
    FROM public.__seo_r7_pages;

  SELECT count(*) FILTER (WHERE sm_descrip = 'Catalogue complet pièces détachées #VMarque# avec livraison express. Variables: #PrixPasCher#'),
         count(*) FILTER (WHERE sm_descrip = 'Trouvez vos pièces Renault par référence, par famille ou par modèle : Clio, Mégane, Captur, Kangoo. Vérifiez la version de votre véhicule avant de commander.')
    INTO v_a, v_a2
    FROM public.__seo_marque WHERE sm_id = '25' AND sm_marque_id = '140';

  SELECT count(*) FILTER (WHERE strpos(p.content_main, t.b_avant) > 0 AND strpos(p.content_main, t.c_avant) > 0),
         count(*) FILTER (WHERE strpos(p.content_main, t.b_apres) > 0 AND strpos(p.content_main, t.c_apres) > 0)
    INTO v_b, v_b2
    FROM public.__seo_r7_pages p JOIN mg_r7 t USING (id);

  SELECT count(*) FILTER (WHERE strpos(content_main, 'numéro VIN (case D.2 de la carte grise)') > 0),
         count(*) FILTER (WHERE strpos(content_main, 'numéro VIN (champ E de la carte grise)') > 0)
    INTO v_d, v_d2
    FROM public.__seo_r8_pages;

  IF (v_a, v_b, v_d) = (0, 0, 0) AND (v_a2, v_b2, v_d2) = (1, 36, 154) THEN
    RAISE NOTICE 'mandat MG : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF (v_a, v_b, v_d) <> (1, 36, 154) OR (v_a2, v_b2, v_d2) <> (0, 0, 0) THEN
    RAISE EXCEPTION 'mandat MG : lignes attendues 1/36/154 à traiter et 0/0/0 traitées, trouvé %/%/% et %/%/%',
      v_a, v_b, v_d, v_a2, v_b2, v_d2;
  END IF;

  -- A. Description Renault.
  UPDATE public.__seo_marque
     SET sm_descrip = 'Trouvez vos pièces Renault par référence, par famille ou par modèle : Clio, Mégane, Captur, Kangoo. Vérifiez la version de votre véhicule avant de commander.'
   WHERE sm_id = '25' AND sm_marque_id = '140'
     AND sm_descrip = 'Catalogue complet pièces détachées #VMarque# avec livraison express. Variables: #PrixPasCher#';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN RAISE EXCEPTION 'mandat MG : A, % ligne au lieu de 1', v_rows; END IF;

  -- B et C. Pages constructeur : texte, puis blocs.
  UPDATE public.__seo_r7_pages p
     SET content_main = replace(replace(p.content_main, t.b_avant, t.b_apres), t.c_avant, t.c_apres),
         rendered_json = jsonb_set(p.rendered_json, '{blocks}', (
           SELECT jsonb_agg(CASE e->>'id'
                    WHEN 'R7_S7_COMPATIBILITY' THEN
                      jsonb_set(e, '{renderedText}', to_jsonb(replace(e->>'renderedText', t.b_avant, t.b_apres)))
                    WHEN 'R7_S8_SAFE_TABLE' THEN
                      jsonb_set(e, '{renderedText}', to_jsonb(replace(e->>'renderedText', t.c_avant, t.c_apres)))
                    ELSE e END ORDER BY o)
             FROM jsonb_array_elements(p.rendered_json->'blocks') WITH ORDINALITY x(e, o)))
    FROM mg_r7 t
   WHERE t.id = p.id
     AND length(p.content_main) - length(replace(p.content_main, t.b_avant, '')) = length(t.b_avant)
     AND length(p.content_main) - length(replace(p.content_main, t.c_avant, '')) = length(t.c_avant);
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 36 THEN RAISE EXCEPTION 'mandat MG : B et C, % lignes au lieu de 36', v_rows; END IF;

  -- C, Alfa Romeo : poids du bloc et scores qui en découlent.
  UPDATE public.__seo_r7_pages p
     SET rendered_json = jsonb_set(p.rendered_json, '{blocks}', (
           SELECT jsonb_agg(CASE WHEN e->>'id' = 'R7_S8_SAFE_TABLE'
                    THEN e || '{"specificityWeight": 0.5, "boilerplateRisk": 0.4}'::jsonb ELSE e END ORDER BY o)
             FROM jsonb_array_elements(p.rendered_json->'blocks') WITH ORDINALITY x(e, o))),
         block_plan = (
           SELECT jsonb_agg(CASE WHEN e->>'id' = 'R7_S8_SAFE_TABLE'
                    THEN e || '{"specificityWeight": 0.5, "boilerplateRisk": 0.4}'::jsonb ELSE e END ORDER BY o)
             FROM jsonb_array_elements(p.block_plan) WITH ORDINALITY x(e, o)),
         section_scores = jsonb_set(p.section_scores, '{R7_S8_SAFE_TABLE}', '50'),
         specific_content_ratio = 0.5454545454545454,
         diversity_score = 83.13636363636363
   WHERE p.marque_id = 13
     AND p.section_scores->>'R7_S8_SAFE_TABLE' = '70'
     AND p.specific_content_ratio = 0.6363636363636364
     AND p.diversity_score = 85.4090909090909;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 THEN RAISE EXCEPTION 'mandat MG : C, scores Alfa Romeo, % ligne au lieu de 1', v_rows; END IF;

  UPDATE public.__seo_r7_pages
     SET content_fingerprint = encode(sha256(convert_to(content_main, 'UTF8')), 'hex'),
         normalized_text_fingerprint = encode(sha256(convert_to(trim(regexp_replace(lower(content_main), '\s+', ' ', 'g')), 'UTF8')), 'hex');

  -- D. Pages véhicule : texte, blocs, empreintes.
  UPDATE public.__seo_r8_pages p
     SET content_main = n.txt,
         rendered_json = jsonb_set(p.rendered_json, '{blocks}', (
           SELECT jsonb_agg(CASE WHEN e->>'id' = 'S_COMPAT_SCOPE'
                    THEN jsonb_set(e, '{renderedText}', to_jsonb(replace(e->>'renderedText',
                           'numéro VIN (case D.2 de la carte grise)', 'numéro VIN (champ E de la carte grise)')))
                    ELSE e END ORDER BY o)
             FROM jsonb_array_elements(p.rendered_json->'blocks') WITH ORDINALITY x(e, o))),
         content_fingerprint = encode(sha256(convert_to(n.txt, 'UTF8')), 'hex'),
         normalized_text_fingerprint = encode(sha256(convert_to(trim(regexp_replace(lower(n.txt), '\s+', ' ', 'g')), 'UTF8')), 'hex')
    FROM (SELECT id, replace(content_main, 'numéro VIN (case D.2 de la carte grise)', 'numéro VIN (champ E de la carte grise)') AS txt
            FROM public.__seo_r8_pages
           WHERE length(content_main) - length(replace(content_main, 'numéro VIN (case D.2 de la carte grise)', ''))
                 = length('numéro VIN (case D.2 de la carte grise)')) n
   WHERE n.id = p.id;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 154 THEN RAISE EXCEPTION 'mandat MG : D, % lignes au lieu de 154', v_rows; END IF;

  -- Relecture : le texte de chaque page égale l'assemblage de ses blocs.
  SELECT count(*) INTO v_rows
    FROM (SELECT content_main, rendered_json FROM public.__seo_r7_pages
          UNION ALL
          SELECT content_main, rendered_json FROM public.__seo_r8_pages
           WHERE strpos(content_main, 'numéro VIN (champ E de la carte grise)') > 0) p
   WHERE p.content_main = (
     SELECT string_agg('## ' || (e->>'title') || E'\n\n' || (e->>'renderedText'), E'\n\n---\n\n' ORDER BY o)
       FROM jsonb_array_elements(p.rendered_json->'blocks') WITH ORDINALITY x(e, o));
  IF v_rows <> 190 THEN RAISE EXCEPTION 'mandat MG : relecture, % pages cohérentes au lieu de 190', v_rows; END IF;

  RAISE NOTICE 'mandat MG : 1 description, 36 pages constructeur, 154 pages véhicule corrigées';
END
$mandat_mg$;
