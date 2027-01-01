-- Retour arrière de 20261116_soft_404_alternatives_sargable_modele.sql
--
-- Rétablit les deux prédicats d'origine de get_soft_404_alternatives :
--   t.type_modele_id::int = m.modele_id      (related_models_pre)
--   t.type_modele_id::int = rmp.modele_id    (rep_types)
-- ATTENTION : cela rétablit aussi la lecture de tous les types affichables de
-- toutes les marques dans related_models_pre (jusqu'à 41,9 s mesurés), donc
-- les 503 de /api/rm/alternatives au-delà du délai de 15 s du client Supabase.
-- À ne lancer que si la forme texte provoque elle-même une régression.
--
-- Corps = définition servie en base le 2026-11-15 (pg_get_functiondef).
-- L'engine est forward-only : ce fichier se lance à la main (psql -v ON_ERROR_STOP=1 -f).
-- GARDE : une seule transition admise, du corps corrigé (md5 e83647bc…) au corps
-- d'origine (md5 5baf9c8e…), à attributs et droits identiques. Fonction absente ou
-- modifiée depuis : arrêt sans rien écrire ni recréer.
-- REGISTRE : infra.schema_migrations garde l'aller à l'état « applied » (append-only).
-- Le moteur ne le rejouera donc pas : consigner le retour (date, auteur, motif) et,
-- pour remettre la correction, passer par une NOUVELLE migration.
BEGIN;
SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';

DO $garde$
DECLARE
  c_source   constant text := 'e83647bcfd1ae8e361cc6609d4c3abaa';
  c_cible    constant text := '5baf9c8ef3a4f61c9091709b01842fb7';
  -- propriétaire | langage | volatilité | parallèle | strict | SECURITY DEFINER | réglages | retour | arguments | droits triés
  c_attributs constant text := 'postgres|plpgsql|v|u|false|true|search_path=public|jsonb|p_type_id bigint, p_pg_id bigint, p_limit integer DEFAULT 12|anon=X/postgres,authenticated=X/postgres,postgres=X/postgres,service_role=X/postgres';
  v_lecture  constant text := $lecture$
    SELECT md5(p.prosrc),
           concat_ws('|', pg_get_userbyid(p.proowner), l.lanname, p.provolatile::text, p.proparallel::text,
             p.proisstrict::text, p.prosecdef::text, coalesce(array_to_string(p.proconfig, ','), ''),
             pg_get_function_result(p.oid), pg_get_function_arguments(p.oid),
             (SELECT string_agg(a::text, ',' ORDER BY a::text COLLATE "C") FROM unnest(p.proacl) a))
      FROM pg_proc p JOIN pg_language l ON l.oid = p.prolang
     WHERE p.oid = to_regprocedure('public.get_soft_404_alternatives(bigint,bigint,integer)')
  $lecture$;
  v_md5       text;
  v_attributs text;
BEGIN
  -- Même verrou que scripts/ci/apply-supabase-migration.py : un seul geste à la fois.
  IF NOT pg_try_advisory_xact_lock(88442211) THEN
    RAISE EXCEPTION 'soft-404 retour : une migration est en cours, rien n''est écrit';
  END IF;

  EXECUTE v_lecture INTO v_md5, v_attributs;
  IF v_md5 IS NULL THEN
    RAISE EXCEPTION 'soft-404 retour : get_soft_404_alternatives(bigint,bigint,integer) absente, elle n''est pas recréée';
  END IF;
  IF v_attributs IS DISTINCT FROM c_attributs THEN
    RAISE EXCEPTION 'soft-404 retour : attributs ou droits inattendus (%), rien n''est écrit', v_attributs;
  END IF;
  IF v_md5 NOT IN (c_source, c_cible) THEN
    RAISE EXCEPTION 'soft-404 retour : corps inconnu (md5 %), rien n''est écrit', v_md5;
  END IF;
  IF v_md5 = c_cible THEN
    RAISE NOTICE 'soft-404 retour : déjà en place, rien à écrire';
    RETURN;
  END IF;

  EXECUTE $ddl$
CREATE OR REPLACE FUNCTION public.get_soft_404_alternatives(p_type_id bigint, p_pg_id bigint, p_limit integer DEFAULT 12)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
DECLARE
  v_target_modele_id   int;
  v_target_marque_id   int;
  v_target_modele_parent int;
  v_target_power_ps    int;
  v_payload            jsonb;
BEGIN
  SELECT
    t.type_modele_id::int,
    t.type_marque_id::int,
    m.modele_parent::int,
    COALESCE(NULLIF(t.type_power_ps, '')::int, 0)
  INTO
    v_target_modele_id, v_target_marque_id, v_target_modele_parent, v_target_power_ps
  FROM auto_type t
  JOIN auto_modele m ON m.modele_id = t.type_modele_id::int
  WHERE t.type_id_i = p_type_id::int;

  IF NOT FOUND THEN
    RETURN jsonb_build_object(
      'alternativeVehicles', '[]'::jsonb,
      'alternativeGammes',   '[]'::jsonb,
      'relatedModels',       '[]'::jsonb
    );
  END IF;

  WITH
  tier_weights AS (
    SELECT 1 AS tier, 1.0::numeric AS weight
    UNION ALL SELECT 2, 0.8
    UNION ALL SELECT 3, 0.5
  ),
  -- Tier 1/2/3 véhicules : même marque, ayant cette gamme, sauf le type courant
  vehicle_candidates AS (
    SELECT
      t.type_id::text                                       AS type_id,
      COALESCE(t.type_name, '')                             AS type_name,
      t.type_alias                                          AS type_alias,
      COALESCE(t.type_fuel, '')                             AS type_fuel,
      COALESCE(t.type_power_ps, '')                         AS type_power_ps,
      COALESCE(t.type_year_from, '')                        AS type_year_from,
      COALESCE(t.type_year_to, '')                          AS type_year_to,
      m.modele_id,
      m.modele_name,
      m.modele_alias,
      m.modele_parent::int                                  AS modele_parent,
      ma.marque_id,
      ma.marque_name,
      ma.marque_alias,
      COALESCE(NULLIF(t.type_power_ps, '')::int, 0)         AS power_ps_num,
      CASE
        WHEN m.modele_id = v_target_modele_id THEN 1
        WHEN v_target_modele_parent IS NOT NULL
             AND m.modele_parent::int = v_target_modele_parent THEN 2
        ELSE 3
      END                                                   AS tier
    FROM auto_type t
    JOIN auto_modele m ON m.modele_id = t.type_modele_id::int
    JOIN auto_marque ma ON ma.marque_id = m.modele_marque_id
    WHERE t.type_marque_id::int = v_target_marque_id
      AND t.type_id_i <> p_type_id::int
      AND t.type_display = '1'
      AND t.type_relfollow = '1'
      AND EXISTS (
        SELECT 1 FROM pieces_relation_type r
        WHERE r.rtp_type_id = t.type_id_i AND r.rtp_pg_id = p_pg_id::int
      )
  ),
  vehicle_scored AS (
    SELECT vc.*,
      tw.weight * GREATEST(
        0.1::numeric,
        1::numeric - LEAST(1::numeric, ABS(vc.power_ps_num - v_target_power_ps)::numeric / 500)
      ) AS score
    FROM vehicle_candidates vc
    JOIN tier_weights tw ON tw.tier = vc.tier
  ),
  vehicle_ranked AS (
    SELECT *,
      ROW_NUMBER() OVER (PARTITION BY modele_id ORDER BY score DESC, type_id) AS rn_modele
    FROM vehicle_scored
  ),
  vehicle_top AS (
    SELECT *
    FROM vehicle_ranked
    WHERE rn_modele = 1
    ORDER BY score DESC, type_id
    LIMIT LEAST(6, p_limit)
  ),
  -- Gammes compatibles avec ce type, exclu pg_id courant
  gamme_counts AS (
    SELECT r.rtp_pg_id AS pg_id, COUNT(*) AS piece_count
    FROM pieces_relation_type r
    WHERE r.rtp_type_id = p_type_id::int
      AND r.rtp_pg_id <> p_pg_id::int
    GROUP BY r.rtp_pg_id
  ),
  -- Cluster V1 : freinage-arriere = [3859]. Cluster vide → tier 3 (fallback popularité).
  gamme_candidates AS (
    SELECT
      pg.pg_id,
      pg.pg_name,
      pg.pg_alias,
      pg.pg_pic,
      pg.pg_top,
      gc.piece_count,
      3 AS tier  -- V1 : tous tier 3 (cluster squelette, mémoire feedback_v1_first_dont_build_ultimate_engine_too_early)
    FROM gamme_counts gc
    JOIN pieces_gamme pg ON pg.pg_id = gc.pg_id
    WHERE pg.pg_display = '1'
  ),
  gamme_scored AS (
    SELECT gc.*,
      tw.weight * LN(1 + gc.piece_count) *
        CASE WHEN gc.pg_top = '1' THEN 1.2 ELSE 1.0 END AS score
    FROM gamme_candidates gc
    JOIN tier_weights tw ON tw.tier = gc.tier
  ),
  gamme_top AS (
    SELECT * FROM gamme_scored
    ORDER BY score DESC, pg_id
    LIMIT LEAST(8, p_limit)
  ),
  -- Modèles frères (même marque) ayant cette gamme, sauf modele courant
  related_models_pre AS (
    SELECT DISTINCT m.modele_id, m.modele_name, m.modele_alias
    FROM auto_modele m
    WHERE m.modele_marque_id = v_target_marque_id
      AND m.modele_id <> v_target_modele_id
      AND m.modele_display = 1
      AND EXISTS (
        SELECT 1
        FROM auto_type t
        JOIN pieces_relation_type r ON r.rtp_type_id = t.type_id_i
        WHERE t.type_modele_id::int = m.modele_id
          AND t.type_display = '1'
          AND t.type_relfollow = '1'
          AND r.rtp_pg_id = p_pg_id::int
      )
    ORDER BY m.modele_id
    LIMIT 4
  ),
  rep_types AS (
    SELECT
      rmp.modele_id,
      rmp.modele_name,
      rmp.modele_alias,
      (
        SELECT jsonb_build_object('type_id', t.type_id::text, 'type_alias', COALESCE(t.type_alias, ''))
        FROM auto_type t
        WHERE t.type_modele_id::int = rmp.modele_id
          AND t.type_display = '1'
          AND t.type_relfollow = '1'
          AND EXISTS (
            SELECT 1 FROM pieces_relation_type r
            WHERE r.rtp_type_id = t.type_id_i AND r.rtp_pg_id = p_pg_id::int
          )
        ORDER BY
          (SELECT COUNT(*) FROM pieces_relation_type r2
             WHERE r2.rtp_type_id = t.type_id_i AND r2.rtp_pg_id = p_pg_id::int) DESC,
          t.type_id_i ASC
        LIMIT 1
      ) AS rep
    FROM related_models_pre rmp
  ),
  related_marque AS (
    SELECT marque_id, marque_name, marque_alias
    FROM auto_marque
    WHERE marque_id = v_target_marque_id
  )
  SELECT jsonb_build_object(
    'alternativeVehicles',
      COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
          'type_id',        type_id,
          'type_name',      type_name,
          'type_alias',     type_alias,
          'type_fuel',      type_fuel,
          'type_power_ps',  type_power_ps,
          'type_year_from', type_year_from,
          'type_year_to',   type_year_to,
          'modele_id',      modele_id,
          'modele_name',    modele_name,
          'modele_alias',   modele_alias,
          'marque_id',      marque_id,
          'marque_name',    marque_name,
          'marque_alias',   marque_alias,
          'tier',           tier
        ) ORDER BY score DESC, type_id)
        FROM vehicle_top
      ), '[]'::jsonb),
    'alternativeGammes',
      COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
          'pg_id',       pg_id,
          'pg_name',     pg_name,
          'pg_alias',    pg_alias,
          'pg_pic',      pg_pic,
          'piece_count', piece_count,
          'tier',        tier
        ) ORDER BY score DESC, pg_id)
        FROM gamme_top
      ), '[]'::jsonb),
    'relatedModels',
      COALESCE((
        SELECT jsonb_agg(jsonb_build_object(
          'modele_id',                 rt.modele_id,
          'modele_name',               rt.modele_name,
          'modele_alias',              rt.modele_alias,
          'marque_id',                 rm.marque_id,
          'marque_name',               rm.marque_name,
          'marque_alias',              rm.marque_alias,
          'representative_type_id',    (rt.rep->>'type_id'),
          'representative_type_alias', COALESCE(rt.rep->>'type_alias', '')
        ) ORDER BY rt.modele_id)
        FROM rep_types rt
        CROSS JOIN related_marque rm
        WHERE rt.rep IS NOT NULL
      ), '[]'::jsonb)
  ) INTO v_payload;

  RETURN v_payload;
END $function$
$ddl$;

  EXECUTE v_lecture INTO v_md5, v_attributs;
  IF v_md5 IS DISTINCT FROM c_cible OR v_attributs IS DISTINCT FROM c_attributs THEN
    RAISE EXCEPTION 'soft-404 retour : état final inattendu (md5 %, %), tout est annulé', v_md5, v_attributs;
  END IF;
END
$garde$;

COMMIT;
