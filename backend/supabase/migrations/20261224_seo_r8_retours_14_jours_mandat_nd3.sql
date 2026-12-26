-- =============================================================================
-- Migration : délai de retour des pages véhicule, 30 jours -> 14 jours (mandat ND)
-- Date      : 2026-12-24
-- Scope     : public.__seo_r8_pages, 32 lignes : content_main (32), et meta_title,
--             meta_description ou rendered_json (31 de ces lignes).
--             Aucun DDL, aucun DELETE, aucune autre table, aucune autre ligne.
-- =============================================================================
-- POURQUOI
-- Décision de Marwane du 24/12/2026 (question 167) : retours sous 14 jours
-- calendaires après réception, au lieu de 30. Le site sert meta_title,
-- meta_description et les blocs de rendered_json ; content_main doit dire la
-- même chose. « Retours gratuits » était faux : le renvoi est à la charge du
-- client, sauf pièce défectueuse ou erreur de notre part.
--   retours acceptés 30 jours       -> retours sous 14 jours   (29 lignes)
--   Retours gratuits sous 30 jours  -> Retours sous 14 jours   (2 lignes)
--   Retour 30 jours |               -> Retours 14 jours |      (1 ligne)
-- GARDE : 29, 2 et 1 lignes exactement ; la même phrase, une seule fois par
-- colonne ; 31 lignes où les colonnes servies la portent ; aucun autre délai de
-- retour de 30 jours dans la table ; aucune mention « avant 15h » dans ces 32
-- lignes (son texte n'est pas connu : la phrase se corrige à la main). Tout
-- écart : erreur, rien n'est écrit. Déjà corrigé partout : rien à faire.
-- EMPREINTES : recalculées comme le fait l'enricher R8, seulement si elles
-- correspondaient au texte d'avant.
-- ORDRE : le code d'abord. L'ancien enricher R8 réécrirait « 30 jours ».
-- Le retour arrière est dans le fichier .down.sql voisin.

SET lock_timeout = '5s';
SET statement_timeout = '60s';

DO $mandat_nd3$
DECLARE
  -- Espace ordinaire, insécable (160) ou fine insécable (8239).
  c_esp    constant text := '[\s' || chr(160) || chr(8239) || ']*';
  v_avant  integer[];
  v_apres  integer[];
  v_servi  integer;
  v_ecarts text;
  v_rows   integer;
BEGIN
  CREATE TEMP TABLE nd3_phrases (n integer PRIMARY KEY, avant text, apres text) ON COMMIT DROP;
  INSERT INTO nd3_phrases VALUES
    (1, 'retours acceptés 30 jours', 'retours sous 14 jours'),
    (2, 'Retours gratuits sous 30 jours', 'Retours sous 14 jours'),
    (3, 'Retour 30 jours |', 'Retours 14 jours |');

  LOCK TABLE public.__seo_r8_pages IN SHARE ROW EXCLUSIVE MODE;

  SELECT array_agg((SELECT count(*) FROM public.__seo_r8_pages p WHERE strpos(p.content_main, t.avant) > 0) ORDER BY t.n),
         array_agg((SELECT count(*) FROM public.__seo_r8_pages p WHERE strpos(p.content_main, t.apres) > 0) ORDER BY t.n)
    INTO v_avant, v_apres
    FROM nd3_phrases t;

  IF v_avant = '{0,0,0}' AND v_apres = '{29,2,1}' THEN
    RAISE NOTICE 'mandat ND-3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> '{29,2,1}' OR v_apres <> '{0,0,0}' THEN
    RAISE EXCEPTION 'mandat ND-3 : lignes attendues {29,2,1} à traiter et {0,0,0} traitées, trouvé % et %', v_avant, v_apres;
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
    RAISE EXCEPTION 'mandat ND-3 : phrase répétée ou deux phrases sur une ligne : %', v_ecarts;
  END IF;
  IF v_servi <> 31 THEN
    RAISE EXCEPTION 'mandat ND-3 : 31 lignes attendues avec la phrase dans une colonne servie, trouvé %', v_servi;
  END IF;

  SELECT string_agg(p.id::text, ', ') INTO v_ecarts
    FROM public.__seo_r8_pages p
    JOIN nd3_lignes l USING (id)
   WHERE concat_ws(' ', p.content_main, p.meta_title, p.meta_description, p.rendered_json::text) ~* ('avant' || c_esp || '15' || c_esp || 'h');
  IF v_ecarts IS NOT NULL THEN
    RAISE EXCEPTION 'mandat ND-3 : mention « avant 15h » à corriger d''abord : %', v_ecarts;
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
  IF v_rows <> 32 THEN RAISE EXCEPTION 'mandat ND-3 : % lignes écrites au lieu de 32', v_rows; END IF;

  -- Rien ne doit rester, dans aucune ligne ni colonne de texte de la table.
  SELECT string_agg(p.id::text, ', ') INTO v_ecarts
    FROM public.__seo_r8_pages p
   WHERE concat_ws(' ', p.content_main, p.meta_title, p.meta_description, p.rendered_json::text)
         ~* ('(retour|rétract)[^.|"]{0,60}\m30' || c_esp || 'j|\m30' || c_esp || 'j[^.|"]{0,60}(retour|rétract)');
  IF v_ecarts IS NOT NULL THEN
    RAISE EXCEPTION 'mandat ND-3 : un autre délai de retour reste sur : %', v_ecarts;
  END IF;
END
$mandat_nd3$;
