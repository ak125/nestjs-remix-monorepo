-- Mandat JD (2026-12-13) — GA4 2027 : chaîne vide à la place de « (not set) ».
-- PROPOSÉE SEULEMENT : jamais appliquée par le mandat. Application = décision de
-- l'owner, après la revue indépendante, par le workflow « Apply Supabase
-- migrations (manual) » (only_ids = 20261213_seo_ga4_daily_channel_no_default).
--
-- Changement, et rien d'autre : la colonne `channel` de `__seo_ga4_daily` perd
-- son défaut 'organic' (posé par 20260425_seo_observability_timeseries.sql),
-- sur la table mère et sur chaque partition. Une ligne écrite sans canal ne
-- doit pas devenir du trafic organique en silence : sans défaut, la contrainte
-- NOT NULL refuse l'écriture. La colonne reste TEXT NOT NULL ; la clé primaire
-- (date, page, channel), les données, les index et la RLS ne sont pas touchés.
--
-- Pourquoi sans risque pour l'existant : l'unique écrivain
-- (ga4-daily-fetcher.service.ts, upsert onConflict date,page,channel) fournit
-- toujours `channel` ; aucun INSERT du dépôt ne s'appuie sur le défaut ; aucune
-- ligne stockée n'a le canal 'organic' (relevé du 2026-12-13,
-- /home/deploy/mandats/JD/sql/). Non indispensable au candidat : décision owner.
--
-- Partitions : sans ONLY, ALTER COLUMN … DROP DEFAULT descend sur toutes les
-- partitions existantes (12 au relevé, 2026_04 → 2027_03) ; les suivantes sont
-- créées par PARTITION OF (20260522_seo_observability_partition_rotation.sql)
-- et héritent de la mère, donc sans défaut. Le bloc de contrôle arrête la
-- transaction si un défaut subsiste quelque part.
-- Verrou : ACCESS EXCLUSIVE bref (catalogue seul, aucune réécriture) sur la
-- mère et ses partitions ; lock_timeout 5 s, à rejouer si le collecteur écrit.
-- Rejeu : sans effet (DROP DEFAULT sur une colonne sans défaut).
-- Retour : 20261213_seo_ga4_daily_channel_no_default.down.sql (manuel).
-- Transaction : le runner encadre le fichier de BEGIN/COMMIT ; pas de
-- BEGIN/COMMIT ici.

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';

ALTER TABLE public.__seo_ga4_daily ALTER COLUMN channel DROP DEFAULT;

DO $controle_defaut$
DECLARE
  v_restant text;
BEGIN
  SELECT string_agg(c.relname, ', ' ORDER BY c.relname) INTO v_restant
    FROM pg_attribute a
    JOIN pg_class c ON c.oid = a.attrelid
   WHERE a.attname = 'channel'
     AND a.atthasdef
     AND NOT a.attisdropped
     AND (c.oid = 'public.__seo_ga4_daily'::regclass
          OR c.oid IN (SELECT inhrelid FROM pg_inherits WHERE inhparent = 'public.__seo_ga4_daily'::regclass));
  IF v_restant IS NOT NULL THEN
    RAISE EXCEPTION 'mandat JD : un défaut subsiste sur channel (%) ; rien n''est écrit', v_restant;
  END IF;
END
$controle_defaut$;
