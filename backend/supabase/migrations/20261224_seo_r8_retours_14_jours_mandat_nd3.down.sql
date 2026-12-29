-- =============================================================================
-- Retour arrière : délai de retour des pages véhicule, 14 jours -> 30 jours
-- (mandat ND, 2026-12-24). Rend les 32 lignes de public.__seo_r8_pages écrites
-- par le fichier .sql voisin, par les phrases inverses ; seul updated_at change.
-- =============================================================================
-- GARDE : mêmes contrôles que l'aller. Si l'enricher R8 a réécrit des pages
-- depuis, avec le délai de 14 jours, le nombre de lignes ne correspond plus :
-- erreur, rien n'est écrit.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $mandat_nd3$
DECLARE
  v_avant  integer[];
  v_apres  integer[];
  v_servi  integer;
  v_ecarts text;
  v_rows   integer;
BEGIN
  CREATE TEMP TABLE nd3_phrases (n integer PRIMARY KEY, avant text, apres text) ON COMMIT DROP;
  INSERT INTO nd3_phrases VALUES
    (1, 'retours sous 14 jours', 'retours acceptés 30 jours'),
    (2, 'Retours sous 14 jours', 'Retours gratuits sous 30 jours'),
    (3, 'Retours 14 jours |', 'Retour 30 jours |');

  LOCK TABLE public.__seo_r8_pages IN SHARE ROW EXCLUSIVE MODE;

  SELECT array_agg((SELECT count(*) FROM public.__seo_r8_pages p WHERE strpos(p.content_main, t.avant) > 0) ORDER BY t.n),
         array_agg((SELECT count(*) FROM public.__seo_r8_pages p WHERE strpos(p.content_main, t.apres) > 0) ORDER BY t.n)
    INTO v_avant, v_apres
    FROM nd3_phrases t;

  IF v_avant = '{0,0,0}' AND v_apres = '{29,2,1}' THEN
    RAISE NOTICE 'mandat ND-3, retour arrière : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> '{29,2,1}' OR v_apres <> '{0,0,0}' THEN
    RAISE EXCEPTION 'mandat ND-3, retour arrière : lignes attendues {29,2,1} à traiter et {0,0,0} traitées, trouvé % et %', v_avant, v_apres;
  END IF;

  -- Une ligne, une phrase : la même dans toutes ses colonnes, une fois au plus.
  CREATE TEMP TABLE nd3_lignes ON COMMIT DROP AS
  SELECT p.id, t.avant, t.apres,
         (length(p.content_main) - length(replace(p.content_main, t.avant, ''))) / length(t.avant) AS dans_texte,
         (length(p.meta_title) - length(replace(p.meta_title, t.avant, ''))) / length(t.avant) AS dans_titre,
         (length(p.meta_description) - length(replace(p.meta_description, t.avant, ''))) / length(t.avant) AS dans_description,
         (length(p.rendered_json::text) - length(replace(p.rendered_json::text, t.avant, ''))) / length(t.avant) AS dans_blocs
    FROM public.__seo_r8_pages p
    JOIN nd3_phrases t ON strpos(p.content_main, t.avant) > 0;

  SELECT count(*) FILTER (WHERE dans_titre + dans_description + dans_blocs > 0),
         string_agg(id::text, ', ') FILTER (WHERE dans_texte <> 1 OR dans_titre > 1 OR dans_description > 1 OR dans_blocs > 1)
    INTO v_servi, v_ecarts
    FROM nd3_lignes;
  IF v_ecarts IS NOT NULL OR (SELECT count(DISTINCT id) FROM nd3_lignes) <> 32 THEN
    RAISE EXCEPTION 'mandat ND-3, retour arrière : phrase répétée ou deux phrases sur une ligne : %', v_ecarts;
  END IF;
  IF v_servi <> 31 THEN
    RAISE EXCEPTION 'mandat ND-3, retour arrière : 31 lignes attendues avec la phrase dans une colonne servie, trouvé %', v_servi;
  END IF;

  UPDATE public.__seo_r8_pages p
     SET content_main = n.txt,
         meta_title = replace(p.meta_title, n.avant, n.apres),
         meta_description = replace(p.meta_description, n.avant, n.apres),
         rendered_json = replace(p.rendered_json::text, n.avant, n.apres)::jsonb,
         content_fingerprint = CASE
           WHEN p.content_fingerprint = encode(sha256(convert_to(p.content_main, 'UTF8')), 'hex')
           THEN encode(sha256(convert_to(n.txt, 'UTF8')), 'hex')
           ELSE p.content_fingerprint END,
         normalized_text_fingerprint = CASE
           WHEN p.normalized_text_fingerprint = encode(sha256(convert_to(trim(regexp_replace(lower(p.content_main), '\s+', ' ', 'g')), 'UTF8')), 'hex')
           THEN encode(sha256(convert_to(trim(regexp_replace(lower(n.txt), '\s+', ' ', 'g')), 'UTF8')), 'hex')
           ELSE p.normalized_text_fingerprint END
    FROM (SELECT l.id, l.avant, l.apres, replace(q.content_main, l.avant, l.apres) AS txt
            FROM nd3_lignes l JOIN public.__seo_r8_pages q USING (id)) n
   WHERE n.id = p.id;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 32 THEN RAISE EXCEPTION 'mandat ND-3, retour arrière : % lignes écrites au lieu de 32', v_rows; END IF;

  -- Rien ne doit rester, dans aucune ligne ni colonne de texte de la table.
  SELECT string_agg(p.id::text, ', ') INTO v_ecarts
    FROM public.__seo_r8_pages p
   WHERE EXISTS (SELECT 1 FROM nd3_phrases t
                  WHERE strpos(concat_ws(' ', p.content_main, p.meta_title, p.meta_description, p.rendered_json::text), t.avant) > 0);
  IF v_ecarts IS NOT NULL THEN
    RAISE EXCEPTION 'mandat ND-3, retour arrière : un autre délai de retour reste sur : %', v_ecarts;
  END IF;
END
$mandat_nd3$;
