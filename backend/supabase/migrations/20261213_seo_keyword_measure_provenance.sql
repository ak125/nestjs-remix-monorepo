-- =============================================================================
-- Migration : mesures SEO importées de RAW, avec provenance par ligne
-- Date      : 2026-12-13
-- Severity  : LOW (additif : 2 tables neuves, 1 fonction de garde, 1 vue ; aucune
--             table existante n'est modifiée, aucune ligne existante n'est écrite)
-- Scope     : public.__seo_keyword_measure_exports, public.__seo_keyword_observations,
--             public.__seo_keyword_measures_guard(), public.v_seo_keyword_measures_latest
-- Refs      : principe P53 (.claude/governance/journal-des-principes.md) ; contrat
--             RAW docs/seo-keywords-convention.md (ak125/automecanik-raw) ;
--             importeur scripts/seo/import_seo_keywords_raw.py
-- =============================================================================
--
-- Tables couvertes
--
--   - public.__seo_keyword_measure_exports  un export RAW importé (une fiche, un fichier)
--   - public.__seo_keyword_observations     une ligne de mesure acceptée de cet export
--
-- Risk before this migration
-- --------------------------
-- __seo_keywords porte une seule ligne par (keyword, gamme) : un nouvel export y
-- écraserait le volume précédent, sans fichier, ni période, ni ligne d'origine. Ses
-- triggers recalculent aussi les agrégats de gamme à chaque écriture. Aucune mesure
-- ne peut donc y être tracée jusqu'aux octets RAW ni y cohabiter avec une autre période.
--
-- Backend impact
-- --------------
-- Aucun lecteur dans le backend au moment de la migration. Seul écrivain prévu :
-- l'importeur gouverné cité en Refs. __seo_keywords n'est pas modifiée : la clé
-- étrangère keyword_id y prend un verrou SHARE ROW EXCLUSIVE bref (table neuve, vide).
--
-- Strategy
-- --------
-- Additive et idempotente. Une observation ne se réécrit pas : le trigger de garde
-- refuse UPDATE, DELETE et TRUNCATE, à une exception près, keyword_id, qui relie
-- l'observation à sa ligne __seo_keywords (et que ON DELETE SET NULL doit pouvoir vider).
-- Une seconde lecture de la même période ou une autre période est un autre export,
-- jamais une mise à jour. La vue choisit la mesure la plus récente par outil ; elle
-- n'additionne jamais deux exports.
-- =============================================================================

SET LOCAL lock_timeout = '5s';
SET LOCAL statement_timeout = '30s';

-- ── 1. Exports ──────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.__seo_keyword_measure_exports (
  id                 bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  manifest_id        text        NOT NULL,
  raw_path           text        NOT NULL,
  raw_commit         text        NOT NULL,
  source_sha256      text        NOT NULL,
  derived_path       text        NOT NULL,
  derived_sha256     text        NOT NULL,
  batch_raw_commit   text        NOT NULL,
  batch_raw_merged   boolean     NOT NULL,
  contract_version   bigint      NOT NULL,
  rules_version      bigint      NOT NULL,
  plan_sha256        text        NOT NULL,
  tool               text        NOT NULL,
  period_start       date        NOT NULL,
  period_end         date        NOT NULL,
  exported_at        timestamptz NOT NULL,
  export_timezone    text        NOT NULL,
  country            text,
  language           text,
  seed_keywords      jsonb,
  unknown_reasons    jsonb       NOT NULL DEFAULT '{}'::jsonb,
  currency           text,
  target_type        text        NOT NULL,
  target_pg_id       bigint,
  target_type_ids    bigint[],
  source_lines       bigint      NOT NULL,
  accepted_lines     bigint      NOT NULL,
  manifest           jsonb       NOT NULL,
  imported_at        timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT __seo_keyword_measure_exports_manifest_id_key UNIQUE (manifest_id),
  CONSTRAINT __seo_keyword_measure_exports_raw_path_key UNIQUE (raw_path),
  CONSTRAINT __seo_keyword_measure_exports_hashes CHECK (
    source_sha256 ~ '^[0-9a-f]{64}$' AND derived_sha256 ~ '^[0-9a-f]{64}$'
    AND plan_sha256 ~ '^[0-9a-f]{64}$'
    AND raw_commit ~ '^[0-9a-f]{40}$' AND batch_raw_commit ~ '^[0-9a-f]{40}$'
  ),
  CONSTRAINT __seo_keyword_measure_exports_path CHECK (raw_path LIKE 'sources/seo-keywords/%'),
  CONSTRAINT __seo_keyword_measure_exports_period CHECK (period_start <= period_end),
  CONSTRAINT __seo_keyword_measure_exports_target CHECK (
    (target_type = 'gamme' AND target_pg_id IS NOT NULL)
    OR (target_type = 'vehicule' AND cardinality(target_type_ids) > 0)
  ),
  -- Une métadonnée absente porte son motif : un inconnu ne devient jamais FR ou fr.
  CONSTRAINT __seo_keyword_measure_exports_unknowns CHECK (
    (country IS NOT NULL OR unknown_reasons ? 'pays')
    AND (language IS NOT NULL OR unknown_reasons ? 'langue')
    AND (seed_keywords IS NOT NULL OR unknown_reasons ? 'mots_cles_depart')
  ),
  CONSTRAINT __seo_keyword_measure_exports_counts CHECK (
    accepted_lines >= 0 AND source_lines >= accepted_lines
  )
);

-- ── 2. Observations ─────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS public.__seo_keyword_observations (
  id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  export_id           bigint NOT NULL
                      REFERENCES public.__seo_keyword_measure_exports (id) ON DELETE RESTRICT,
  source_line         bigint NOT NULL,
  keyword             text   NOT NULL,
  keyword_normalized  text   NOT NULL,
  variant_of_line     bigint,
  volume              bigint,
  volume_status       text   NOT NULL,
  measures            jsonb  NOT NULL DEFAULT '{}'::jsonb,
  pg_id               bigint,
  relevance_status    text   NOT NULL,
  relevance_reason    text,
  vehicle_status      text   NOT NULL,
  vehicle_reason      text,
  vehicle_criteria    jsonb  NOT NULL DEFAULT '{}'::jsonb,
  candidate_modele_ids bigint[] NOT NULL DEFAULT '{}',
  candidate_type_ids   bigint[] NOT NULL DEFAULT '{}',
  keyword_id          bigint REFERENCES public.__seo_keywords (id) ON DELETE SET NULL,
  CONSTRAINT __seo_keyword_observations_line_key UNIQUE (export_id, source_line),
  CONSTRAINT __seo_keyword_observations_line CHECK (source_line > 0),
  CONSTRAINT __seo_keyword_observations_volume CHECK (
    (volume_status = 'mesure' AND volume > 0)
    OR (volume_status = 'zero' AND volume = 0)
    OR (volume_status IN ('vide', 'non_disponible') AND volume IS NULL)
  ),
  CONSTRAINT __seo_keyword_observations_relevance CHECK (
    relevance_status IN ('pertinent', 'a_qualifier', 'hors_perimetre')
    AND (relevance_status = 'pertinent' OR relevance_reason IS NOT NULL)
  ),
  CONSTRAINT __seo_keyword_observations_vehicle CHECK (
    vehicle_status IN ('generique', 'marque_seule', 'modele_seul', 'motorisation_seule',
                       'candidats', 'unique', 'incompatible', 'non_resolu')
  ),
  -- Un véhicule n'est dit unique que s'il n'en reste exactement qu'un.
  CONSTRAINT __seo_keyword_observations_unique_type CHECK (
    vehicle_status <> 'unique' OR cardinality(candidate_type_ids) = 1
  )
);

CREATE INDEX IF NOT EXISTS idx_seo_keyword_observations_pg_kw
  ON public.__seo_keyword_observations (pg_id, keyword_normalized);
CREATE INDEX IF NOT EXISTS idx_seo_keyword_observations_keyword_id
  ON public.__seo_keyword_observations (keyword_id) WHERE keyword_id IS NOT NULL;

-- ── 3. Garde : une observation ne se réécrit pas ────────────────────────────

CREATE OR REPLACE FUNCTION public.__seo_keyword_measures_guard()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
  IF TG_OP = 'UPDATE' AND TG_TABLE_NAME = '__seo_keyword_observations' THEN
    IF (to_jsonb(NEW) - 'keyword_id') = (to_jsonb(OLD) - 'keyword_id') THEN
      RETURN NEW;
    END IF;
  END IF;
  RAISE EXCEPTION '% refusé sur % : une mesure importée ne se réécrit pas', TG_OP, TG_TABLE_NAME
    USING ERRCODE = 'restrict_violation';
END;
$$;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'trg_seo_keyword_exports_guard'
                 AND tgrelid = 'public.__seo_keyword_measure_exports'::regclass) THEN
    CREATE TRIGGER trg_seo_keyword_exports_guard
      BEFORE UPDATE OR DELETE ON public.__seo_keyword_measure_exports
      FOR EACH ROW EXECUTE FUNCTION public.__seo_keyword_measures_guard();
    CREATE TRIGGER trg_seo_keyword_exports_guard_truncate
      BEFORE TRUNCATE ON public.__seo_keyword_measure_exports
      FOR EACH STATEMENT EXECUTE FUNCTION public.__seo_keyword_measures_guard();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'trg_seo_keyword_observations_guard'
                 AND tgrelid = 'public.__seo_keyword_observations'::regclass) THEN
    CREATE TRIGGER trg_seo_keyword_observations_guard
      BEFORE UPDATE OR DELETE ON public.__seo_keyword_observations
      FOR EACH ROW EXECUTE FUNCTION public.__seo_keyword_measures_guard();
    CREATE TRIGGER trg_seo_keyword_observations_guard_truncate
      BEFORE TRUNCATE ON public.__seo_keyword_observations
      FOR EACH STATEMENT EXECUTE FUNCTION public.__seo_keyword_measures_guard();
  END IF;
  -- Périmètre d'écriture des agents : même garde que les autres tables __seo_*.
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'trg_write_scope___seo_keyword_measure_exports'
                 AND tgrelid = 'public.__seo_keyword_measure_exports'::regclass) THEN
    CREATE TRIGGER trg_write_scope___seo_keyword_measure_exports
      BEFORE INSERT OR UPDATE ON public.__seo_keyword_measure_exports
      FOR EACH ROW EXECUTE FUNCTION public.enforce_agent_write_scope();
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_trigger WHERE tgname = 'trg_write_scope___seo_keyword_observations'
                 AND tgrelid = 'public.__seo_keyword_observations'::regclass) THEN
    CREATE TRIGGER trg_write_scope___seo_keyword_observations
      BEFORE INSERT OR UPDATE ON public.__seo_keyword_observations
      FOR EACH ROW EXECUTE FUNCTION public.enforce_agent_write_scope();
  END IF;
END
$$;

-- ── 4. RLS et droits ────────────────────────────────────────────────────────

ALTER TABLE public.__seo_keyword_measure_exports ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.__seo_keyword_observations ENABLE ROW LEVEL SECURITY;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public'
                 AND tablename = '__seo_keyword_measure_exports'
                 AND policyname = '__seo_keyword_measure_exports_service_role') THEN
    CREATE POLICY __seo_keyword_measure_exports_service_role
      ON public.__seo_keyword_measure_exports FOR ALL TO service_role
      USING (true) WITH CHECK (true);
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public'
                 AND tablename = '__seo_keyword_observations'
                 AND policyname = '__seo_keyword_observations_service_role') THEN
    CREATE POLICY __seo_keyword_observations_service_role
      ON public.__seo_keyword_observations FOR ALL TO service_role
      USING (true) WITH CHECK (true);
  END IF;
END
$$;

-- Les privilèges par défaut Supabase ouvrent tables, vues et séquences à anon et
-- authenticated : tout est retiré, puis le strict nécessaire est rendu.
REVOKE ALL ON public.__seo_keyword_measure_exports, public.__seo_keyword_observations
  FROM PUBLIC, anon, authenticated, service_role;
REVOKE ALL ON SEQUENCE public.__seo_keyword_measure_exports_id_seq,
  public.__seo_keyword_observations_id_seq FROM PUBLIC, anon, authenticated, service_role;
GRANT SELECT, INSERT ON public.__seo_keyword_measure_exports TO service_role;
GRANT SELECT, INSERT, UPDATE (keyword_id) ON public.__seo_keyword_observations TO service_role;
REVOKE ALL ON FUNCTION public.__seo_keyword_measures_guard() FROM PUBLIC, anon, authenticated;

-- ── 5. Règle de sélection entre exports ─────────────────────────────────────

CREATE OR REPLACE VIEW public.v_seo_keyword_measures_latest
WITH (security_invoker = true) AS
SELECT DISTINCT ON (o.pg_id, o.keyword_normalized, e.tool)
  o.id AS observation_id, o.pg_id, o.keyword, o.keyword_normalized, o.volume, o.volume_status,
  o.measures, o.relevance_status, o.relevance_reason, o.vehicle_status,
  o.candidate_modele_ids, o.candidate_type_ids, o.keyword_id,
  e.tool, e.period_start, e.period_end, e.country, e.language,
  e.manifest_id, e.raw_path, e.raw_commit, e.source_sha256, o.source_line
FROM public.__seo_keyword_observations AS o
JOIN public.__seo_keyword_measure_exports AS e ON e.id = o.export_id
ORDER BY o.pg_id, o.keyword_normalized, e.tool,
  e.period_end DESC, e.exported_at DESC, (o.variant_of_line IS NOT NULL), o.source_line, o.id;

REVOKE ALL ON public.v_seo_keyword_measures_latest FROM PUBLIC, anon, authenticated, service_role;
GRANT SELECT ON public.v_seo_keyword_measures_latest TO service_role;

-- ── 6. Commentaires ─────────────────────────────────────────────────────────

COMMENT ON TABLE public.__seo_keyword_measure_exports IS
  'P53 : un export de mesures SEO versionné dans RAW et importé. raw_commit = dernier commit RAW '
  'ayant écrit le fichier source ; batch_raw_commit = commit RAW du lot lu. Ne se réécrit pas.';
COMMENT ON TABLE public.__seo_keyword_observations IS
  'P53 : une ligne de mesure, reliée à sa ligne source RAW. Une mesure n''est ni un fait ni un '
  'terme de contenu. Seul keyword_id (lien vers __seo_keywords) peut changer.';
COMMENT ON VIEW public.v_seo_keyword_measures_latest IS
  'Mesure retenue par (pg_id, mot-clé normalisé, outil) : période la plus récente, puis export le '
  'plus récent, puis forme sans variante. Deux exports ne s''additionnent jamais.';
