-- Base jetable pour scripts/db/test-seo-keywords-import.sh (jamais appliquée ailleurs).
--
-- Schéma de public.__seo_keywords, de ses index, triggers et fonctions : relevé par SELECT
-- sur la base partagée le 2026-12-13 (pg_get_functiondef, pg_get_triggerdef, pg_indexes).
-- Écarts volontaires :
--   * gamme_aggregates, auto_*, pieces_* : seulement les colonnes lues ou écrites ici ;
--   * check_agent_write_allowed : réduite au cas sans en-tête d'agent (écriture admise) ;
--   * __seo_keyword_type_mapping : sans index secondaire.
-- Le petit référentiel en fin de fichier reprend des lignes réelles de la base partagée (65 gammes,
-- 25 modèles, 274 motorisations, 36 mots-clés) : il suffit aux cas du banc, pas à un import réel.
-- À charger avec psql (COPY ... FROM stdin).

CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE ROLE service_role NOLOGIN BYPASSRLS;
-- Mêmes privilèges par défaut que Supabase : la migration doit les retirer elle-même.
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON FUNCTIONS TO anon, authenticated, service_role;

-- ── Référentiel ─────────────────────────────────────────────────────────────
CREATE TABLE public.pieces_gamme (pg_id integer PRIMARY KEY, pg_alias text, pg_name text, pg_level text,
  pg_display text, pg_top text, pg_parent text, pg_sitemap text);
CREATE TABLE public.auto_marque (marque_id integer PRIMARY KEY, marque_alias text, marque_name text, marque_display integer);
CREATE TABLE public.auto_modele (modele_id integer PRIMARY KEY, modele_parent integer, modele_marque_id smallint,
  modele_alias text, modele_name text, modele_ful_name text, modele_year_from text, modele_year_to text, modele_display smallint);
CREATE TABLE public.auto_type (type_id text PRIMARY KEY, type_alias text, type_modele_id text, type_marque_id text,
  type_name text, type_engine text, type_fuel text, type_power_ps text, type_liter text, type_year_from text,
  type_year_to text, type_display text);
CREATE TABLE public.pieces_marque (pm_id integer PRIMARY KEY, pm_alias text, pm_name text, pm_display text);
CREATE TABLE public.pieces_relation_type (rtp_pg_id integer, rtp_type_id integer);
CREATE INDEX ON public.pieces_relation_type (rtp_type_id, rtp_pg_id);
CREATE INDEX ON public.auto_type (type_modele_id) WHERE type_display = '1';
CREATE TABLE public.gamme_aggregates (ga_id serial PRIMARY KEY, ga_pg_id integer NOT NULL UNIQUE, vlevel_counts jsonb DEFAULT '{"V1": 0, "V2": 0, "V3": 0, "V4": 0, "V5": 0}'::jsonb,
  computed_at timestamptz DEFAULT now(), pg_level text DEFAULT '0', index_policy varchar DEFAULT 'NOINDEX',
  v2_count integer DEFAULT 0, v3_count integer DEFAULT 0, v4_count integer DEFAULT 0, v5_count integer DEFAULT 0,
  keyword_total integer DEFAULT 0);

-- ── __seo_keywords ──────────────────────────────────────────────────────────
CREATE SEQUENCE public.__seo_keywords_id_seq;
CREATE TABLE public.__seo_keywords (
  id bigint NOT NULL DEFAULT nextval('__seo_keywords_id_seq'::regclass),
  keyword text NOT NULL, keyword_normalized text NOT NULL, gamme text NOT NULL, type text NOT NULL,
  v_level text DEFAULT 'V4'::text, model text, generation text, variant text, energy text, famille_moteur text,
  displacement numeric, power integer, finition text, best_rank integer, v2_repetitions integer DEFAULT 0,
  content_type text, source text DEFAULT 'keyword-engine'::text, collected_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(), volume integer DEFAULT 0, pg_id integer, volume_global integer,
  type_id bigint, score_seo integer, competition text, competition_idx integer,
  CONSTRAINT __seo_keywords_pkey PRIMARY KEY (id),
  CONSTRAINT __seo_keywords_keyword_gamme_key UNIQUE (keyword, gamme),
  CONSTRAINT __seo_keywords_type_check CHECK (type = ANY (ARRAY['vehicle'::text, 'content'::text, 'generic'::text])),
  CONSTRAINT __seo_keywords_v_level_check CHECK (v_level = ANY (ARRAY['V1'::text, 'V2'::text, 'V3'::text, 'V4'::text, 'V5'::text])),
  CONSTRAINT check_v_level_valid CHECK (v_level IS NULL OR v_level = ANY (ARRAY['V1'::text, 'V2'::text, 'V3'::text, 'V4'::text, 'V5'::text, 'V6'::text]))
);
ALTER SEQUENCE public.__seo_keywords_id_seq OWNED BY public.__seo_keywords.id;
CREATE INDEX idx_seo_keywords_energy ON public.__seo_keywords USING btree (energy) WHERE (energy IS NOT NULL);
CREATE INDEX idx_seo_keywords_gamme ON public.__seo_keywords USING btree (gamme);
CREATE INDEX idx_seo_keywords_keyword_fts ON public.__seo_keywords USING gin (to_tsvector('french'::regconfig, keyword));
CREATE INDEX idx_seo_keywords_model ON public.__seo_keywords USING btree (model) WHERE (model IS NOT NULL);
CREATE INDEX idx_seo_keywords_pg_id ON public.__seo_keywords USING btree (pg_id) WHERE (pg_id IS NOT NULL);
CREATE INDEX idx_seo_keywords_pg_id_vlevel ON public.__seo_keywords USING btree (pg_id, v_level) WHERE (v_level IS NOT NULL);
CREATE INDEX idx_seo_keywords_score_seo ON public.__seo_keywords USING btree (gamme, score_seo DESC NULLS LAST) WHERE (v_level = ANY (ARRAY['V2'::text, 'V3'::text]));
CREATE INDEX idx_seo_keywords_type ON public.__seo_keywords USING btree (type);
CREATE INDEX idx_seo_keywords_type_id ON public.__seo_keywords USING btree (type_id) WHERE (type_id IS NOT NULL);
CREATE INDEX idx_seo_keywords_v_level ON public.__seo_keywords USING btree (v_level) WHERE (v_level IS NOT NULL);
CREATE INDEX idx_seo_keywords_vehicle_lookup ON public.__seo_keywords USING btree (gamme, model, energy) WHERE (type = 'vehicle'::text);
CREATE INDEX idx_seo_keywords_vlevel_type ON public.__seo_keywords USING btree (gamme, v_level, type_id) WHERE ((type = 'vehicle'::text) AND (v_level IS NOT NULL));
CREATE INDEX idx_seo_keywords_volume ON public.__seo_keywords USING btree (volume DESC) WHERE (volume > 0);
CREATE INDEX idx_seo_keywords_volume_global ON public.__seo_keywords USING btree (volume_global) WHERE (volume_global IS NOT NULL);
CREATE UNIQUE INDEX ux__seo_keywords_v2_unique_by_pg_model_energy ON public.__seo_keywords USING btree (pg_id, COALESCE(model, '__NULL__'::text), COALESCE(lower(energy), 'unknown'::text)) WHERE ((v_level = 'V2'::text) AND (type = 'vehicle'::text) AND (pg_id IS NOT NULL));
CREATE TABLE public.__seo_keyword_type_mapping (id serial PRIMARY KEY, pg_id integer,
  keyword_id bigint REFERENCES public.__seo_keywords (id) ON DELETE CASCADE, type_id text, confidence numeric,
  match_method text, created_at timestamptz DEFAULT now());

-- ── Fonctions relevées ──────────────────────────────────────────────────────
CREATE FUNCTION public.check_agent_write_allowed(p_table text, p_operation text) RETURNS boolean
LANGUAGE sql STABLE SET search_path TO 'public' AS 'SELECT true';

CREATE OR REPLACE FUNCTION public.enforce_agent_write_scope()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
BEGIN
  IF NOT check_agent_write_allowed(TG_TABLE_NAME, TG_OP) THEN
    RAISE EXCEPTION 'write_scope_violation: agent not authorized to % on %',
      TG_OP, TG_TABLE_NAME
      USING ERRCODE = '42501';
  END IF;
  RETURN NEW;
END;
$function$;

CREATE OR REPLACE FUNCTION public.update_seo_keywords_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$function$;

CREATE OR REPLACE FUNCTION public.sync_keywords_to_gamme_aggregates()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
DECLARE
  v_gamme TEXT;
  v_pg_id INTEGER;
  v_v2 INTEGER;
  v_v3 INTEGER;
  v_v4 INTEGER;
  v_v5 INTEGER;
  v_total INTEGER;
BEGIN
  IF TG_OP = 'DELETE' THEN
    v_gamme := OLD.gamme;
  ELSE
    v_gamme := NEW.gamme;
  END IF;

  IF v_gamme IS NULL THEN
    RETURN COALESCE(NEW, OLD);
  END IF;

  -- Matching case-insensitive avec gestion tirets/espaces
  SELECT pg_id INTO v_pg_id
  FROM pieces_gamme
  WHERE LOWER(pg_name) = LOWER(v_gamme)
     OR LOWER(pg_alias) = REPLACE(LOWER(v_gamme), ' ', '-')
  LIMIT 1;

  IF v_pg_id IS NULL THEN
    RETURN COALESCE(NEW, OLD);
  END IF;

  SELECT
    COUNT(*) FILTER (WHERE v_level = 'V2'),
    COUNT(*) FILTER (WHERE v_level = 'V3'),
    COUNT(*) FILTER (WHERE v_level = 'V4'),
    COUNT(*) FILTER (WHERE v_level = 'V5'),
    COUNT(*)
  INTO v_v2, v_v3, v_v4, v_v5, v_total
  FROM __seo_keywords
  WHERE gamme = v_gamme;

  UPDATE gamme_aggregates
  SET
    v2_count = COALESCE(v_v2, 0),
    v3_count = COALESCE(v_v3, 0),
    v4_count = COALESCE(v_v4, 0),
    v5_count = COALESCE(v_v5, 0),
    keyword_total = COALESCE(v_total, 0),
    computed_at = NOW()
  WHERE ga_pg_id = v_pg_id;

  RETURN COALESCE(NEW, OLD);
END;
$function$;

CREATE OR REPLACE FUNCTION public.update_v2_repetitions_on_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
DECLARE
  v_count INTEGER;
BEGIN
  SELECT COUNT(DISTINCT pg_id) INTO v_count
  FROM __seo_keywords
  WHERE model = NEW.model
    AND variant = NEW.variant
    AND energy = NEW.energy
    AND v_level = 'V2'
    AND type = 'vehicle';

  UPDATE __seo_keywords
  SET v2_repetitions = v_count
  WHERE model = NEW.model
    AND variant = NEW.variant
    AND energy = NEW.energy
    AND type = 'vehicle';

  RETURN NEW;
END;
$function$;

CREATE OR REPLACE FUNCTION public.update_v2_repetitions_on_delete()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
DECLARE
  v_count INTEGER;
BEGIN
  SELECT COUNT(DISTINCT pg_id) INTO v_count
  FROM __seo_keywords
  WHERE model = OLD.model
    AND variant = OLD.variant
    AND energy = OLD.energy
    AND v_level = 'V2'
    AND type = 'vehicle';

  UPDATE __seo_keywords
  SET v2_repetitions = v_count
  WHERE model = OLD.model
    AND variant = OLD.variant
    AND energy = OLD.energy
    AND type = 'vehicle';

  RETURN OLD;
END;
$function$;

CREATE OR REPLACE FUNCTION public.validate_vlevel_integrity()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
DECLARE
  v_existing_level TEXT;
  v_existing_pg_id INT;
  v_priority_new INT;
  v_priority_existing INT;
BEGIN
  -- Ignorer si pas de type_id ou pas de v_level
  IF NEW.type_id IS NULL OR NEW.v_level IS NULL THEN
    RETURN NEW;
  END IF;

  v_priority_new := CASE NEW.v_level
    WHEN 'V1' THEN 1
    WHEN 'V2' THEN 2
    WHEN 'V3' THEN 3
    WHEN 'V4' THEN 4
    WHEN 'V5' THEN 5
    ELSE 99
  END;

  -- RÈGLE 1: Vérifier si ce type_id est déjà V1 (bloque TOUT sauf V1)
  SELECT v_level, pg_id INTO v_existing_level, v_existing_pg_id
  FROM __seo_keywords
  WHERE type_id = NEW.type_id
    AND v_level = 'V1'
    AND id != COALESCE(NEW.id, -1)
  LIMIT 1;

  IF v_existing_level = 'V1' AND NEW.v_level != 'V1' THEN
    RAISE EXCEPTION 'V-Level integrity violation: type_id % is V1 (inter-gammes) - cannot add to % in any gamme',
      NEW.type_id, NEW.v_level;
  END IF;

  -- RÈGLE 2: Si on veut créer un V1, vérifier qu'il n'existe pas en V3/V4/V5
  -- (V2 est OK car c'est la source de promotion)
  IF NEW.v_level = 'V1' THEN
    SELECT v_level, pg_id INTO v_existing_level, v_existing_pg_id
    FROM __seo_keywords
    WHERE type_id = NEW.type_id
      AND v_level NOT IN ('V1', 'V2')  -- V2 est permis (source de promotion)
      AND id != COALESCE(NEW.id, -1)
    LIMIT 1;

    IF v_existing_level IS NOT NULL THEN
      RAISE EXCEPTION 'V-Level integrity violation: type_id % already exists as % in pg_id=% - cannot promote to V1',
        NEW.type_id, v_existing_level, v_existing_pg_id;
    END IF;
    RETURN NEW;
  END IF;

  -- RÈGLE 3: Pour V2/V3/V4/V5, vérifier dans la MÊME gamme uniquement
  SELECT v_level INTO v_existing_level
  FROM __seo_keywords
  WHERE type_id = NEW.type_id
    AND v_level IS NOT NULL
    AND id != COALESCE(NEW.id, -1)
    AND pg_id = NEW.pg_id
  ORDER BY
    CASE v_level
      WHEN 'V1' THEN 1
      WHEN 'V2' THEN 2
      WHEN 'V3' THEN 3
      WHEN 'V4' THEN 4
      WHEN 'V5' THEN 5
    END
  LIMIT 1;

  IF v_existing_level IS NOT NULL THEN
    v_priority_existing := CASE v_existing_level
      WHEN 'V1' THEN 1
      WHEN 'V2' THEN 2
      WHEN 'V3' THEN 3
      WHEN 'V4' THEN 4
      WHEN 'V5' THEN 5
      ELSE 99
    END;

    IF v_priority_new > v_priority_existing THEN
      RAISE EXCEPTION 'V-Level integrity violation: type_id % already exists in % (cannot add to %) for pg_id=%',
        NEW.type_id, v_existing_level, NEW.v_level, NEW.pg_id;
    END IF;
  END IF;

  RETURN NEW;
END;
$function$;

CREATE OR REPLACE FUNCTION public.match_keyword_text_to_vehicle(p_text text)
 RETURNS TABLE(matched_model text, matched_energy text)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public'
AS $function$
DECLARE
  v_norm text;
BEGIN
  v_norm := lower(p_text);
  v_norm := translate(v_norm,
    'àâäéèêëîïôöùûüç''-_',
    'aaaeeeeiioouuuc   '
  );
  v_norm := regexp_replace(v_norm, '\s+', ' ', 'g');
  v_norm := trim(v_norm);

  RETURN QUERY
  WITH
  base_modeles AS (
    SELECT DISTINCT lower(m.modele_name) AS original_name
    FROM auto_modele m
    WHERE EXISTS (
      SELECT 1 FROM auto_type t
      WHERE t.type_modele_id::text = m.modele_id::text AND t.type_display='1'
    )
    AND length(m.modele_name) >= 2
  ),
  -- 3 formes par modele :
  --   1. original (forme canonique) : "clio iii", "2 cv", "c15"
  --   2. arabic alias (si romain) : "clio 3", etc.
  --   3. digit-letter collapsed : "2cv" pour "2 cv"
  active_modeles AS (
    -- Form 1 : original
    SELECT original_name AS canonical, original_name AS match_form, length(original_name) AS len
    FROM base_modeles
    UNION
    -- Form 2 : arabic from roman
    SELECT b.original_name,
      regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(
        b.original_name,
        '\yx\y', '10', 'g'), '\yix\y', '9', 'g'), '\yviii\y', '8', 'g'),
        '\yvii\y', '7', 'g'), '\yvi\y', '6', 'g'), '\yiv\y', '4', 'g'),
        '\yv\y', '5', 'g'), '\yiii\y', '3', 'g'), '\yii\y', '2', 'g'),
        '\yi\y', '1', 'g'),
      length(b.original_name)
    FROM base_modeles b
    WHERE b.original_name ~ '\y(i{1,3}|iv|v|vi{0,3}|ix|x)\y'
      AND b.original_name <> regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(regexp_replace(
          b.original_name,
          '\yx\y', '10', 'g'), '\yix\y', '9', 'g'), '\yviii\y', '8', 'g'),
          '\yvii\y', '7', 'g'), '\yvi\y', '6', 'g'), '\yiv\y', '4', 'g'),
          '\yv\y', '5', 'g'), '\yiii\y', '3', 'g'), '\yii\y', '2', 'g'),
          '\yi\y', '1', 'g')
    UNION
    -- Form 3 : digit-letter collapsed (2 cv → 2cv, 4 l → 4l)
    SELECT b.original_name,
      regexp_replace(b.original_name, '(\d)\s+([a-z])', '\1\2', 'g'),
      length(b.original_name)
    FROM base_modeles b
    WHERE b.original_name ~ '\d\s+[a-z]'
  ),
  candidates AS (
    SELECT am.canonical AS name_lower, am.match_form, am.len
    FROM active_modeles am
    WHERE v_norm LIKE '%' || am.match_form || '%'
  ),
  picked AS (
    SELECT c.name_lower AS model_matched
    FROM candidates c
    WHERE v_norm ~ ('\y' || c.match_form || '\y')
    ORDER BY c.len DESC
    LIMIT 1
  )
  SELECT
    (SELECT model_matched FROM picked),
    CASE
      WHEN v_norm ~ '\y(hdi|tdi|multijet|jtd|cdi|dci|diesel)\y' THEN 'diesel'
      WHEN v_norm ~ '\y(tce|thp|gti|essence|vti)\y' THEN 'essence'
      WHEN v_norm ~ '\y(phev|hybrid|hybride)\y' THEN 'hybride'
      WHEN v_norm ~ '\y(electrique|electric|bev|ev)\y' THEN 'electrique'
      WHEN v_norm ~ '\y(gpl|lpg|bifuel)\y' THEN 'gpl'
      ELSE NULL
    END;
END;
$function$;

CREATE OR REPLACE FUNCTION public.match_keyword_text_to_vehicle_batch(p_texts text[])
 RETURNS TABLE(input text, matched_model text, matched_energy text)
 LANGUAGE plpgsql
 STABLE
 SET search_path TO 'public'
AS $function$
BEGIN
  RETURN QUERY
  SELECT t.input, mk.matched_model, mk.matched_energy
  FROM unnest(p_texts) AS t(input),
       LATERAL public.match_keyword_text_to_vehicle(t.input) mk;
END;
$function$;

CREATE TRIGGER trg_seo_keywords_updated_at BEFORE UPDATE ON public.__seo_keywords FOR EACH ROW EXECUTE FUNCTION update_seo_keywords_updated_at();
CREATE TRIGGER trg_sync_keywords_aggregates AFTER INSERT OR DELETE OR UPDATE ON public.__seo_keywords FOR EACH ROW EXECUTE FUNCTION sync_keywords_to_gamme_aggregates();
CREATE TRIGGER trg_update_v2_repetitions_delete AFTER DELETE ON public.__seo_keywords FOR EACH ROW WHEN ((old.type = 'vehicle'::text)) EXECUTE FUNCTION update_v2_repetitions_on_delete();
CREATE TRIGGER trg_update_v2_repetitions_insert AFTER INSERT OR UPDATE OF v_level ON public.__seo_keywords FOR EACH ROW WHEN ((new.type = 'vehicle'::text)) EXECUTE FUNCTION update_v2_repetitions_on_change();
CREATE TRIGGER trg_vlevel_integrity BEFORE INSERT OR UPDATE ON public.__seo_keywords FOR EACH ROW EXECUTE FUNCTION validate_vlevel_integrity();
ALTER TABLE public.__seo_keywords DISABLE TRIGGER trg_vlevel_integrity;
CREATE TRIGGER trg_write_scope___seo_keywords BEFORE INSERT OR UPDATE ON public.__seo_keywords FOR EACH ROW EXECUTE FUNCTION enforce_agent_write_scope();
ALTER TABLE public.__seo_keywords ENABLE ROW LEVEL SECURITY;
CREATE POLICY seo_keywords_service_role ON public.__seo_keywords FOR ALL TO service_role USING (true) WITH CHECK (true);

-- ── Petit référentiel : lignes réelles relevées par SELECT le 2026-12-13 ───
COPY public.pieces_gamme (pg_id, pg_alias, pg_name, pg_level, pg_display, pg_top, pg_parent, pg_sitemap) FROM stdin;
1489	bobine-1baff7	Bobine	0	1	0	1489	0
571	tendeur-de-chaine-de-distribution	Tendeur de chaîne de distribution	5	0	0	1389	0
5477	chane-08f36f	Chaîne	0	1	0	5477	0
5482	courroie-de distribution moto)-f4f691	Courroie de distribution (moto)	0	1	0	5482	0
82	disque-de-frein	Disque de frein	1	1	1	82	1
306	courroie-de-distribution	Courroie de distribution	1	1	1	306	1
170	transmetteur-de-pression	Transmetteur de pression	2	1	0	170	0
243	bougie-de-prechauffage	Bougie de préchauffage	1	1	1	243	1
307	kit-de-distribution	Kit de distribution	1	1	1	307	1
308	galet-tendeur-de-courroie-de-distribution	Galet tendeur de courroie de distribution	2	1	0	308	0
313	galet-enrouleur-de-courroie-de-distribution	Galet enrouleur de courroie de distribution	2	1	0	313	0
402	plaquette-de-frein	Plaquette de frein	1	1	1	402	1
412	capteur-abs	Capteur ABS	1	1	0	412	1
566	arbre-a-came	Arbre à came	1	1	0	566	1
1108	poulie-d-alternateur	Poulie d'alternateur	1	1	0	1108	1
1123	chaine-de-distribution	Chaîne de distribution	1	1	0	1123	1
1218	module-d-allumage	Module d'allumage	2	1	0	1218	0
1389	kit-de-chaine-de-distribution	Kit de chaîne de distribution	1	1	0	1389	1
1750	boitier-de-prechauffage	Boîtier de préchauffage	1	1	0	1750	1
3213	poulie-vilebrequin	Poulie vilebrequin	1	1	0	3213	1
3859	kit-de-freins-arriere	Kit de freins arrière	1	1	0	3859	1
3902	injecteur	Injecteur	1	1	1	3902	1
685	faisceau-d-allumage	Faisceau d'allumage	1	1	0	685	1
686	bougie-d-allumage	Bougie d'allumage	1	1	1	686	1
689	bobine-d-allumage	Bobine d'allumage	1	1	0	689	1
1067	poulie-d-arbre-a-came	Poulie d'arbre à came	1	1	0	1067	1
544	tendeur-courroie-distribution	Tendeur courroie distribution	5	0	0	308	0
696	fiche-bougie-d-allumage	Fiche bougie d'allumage	4	0	0	696	0
698	fiche-bobine-d-allumage	Fiche bobine d'allumage	4	0	0	698	0
762	relais-abs	Relais ABS	4	0	0	762	0
\.

-- 35 gammes complémentaires relues le 2026-12-26 pour le lot RAW complet.
COPY public.pieces_gamme (pg_id, pg_alias, pg_name, pg_level, pg_display) FROM stdin;
2	demarreur	Démarreur	1	1
4	alternateur	Alternateur	1	1
12	pompe-de-direction-assistee	Pompe de direction assistée	1	1
13	cardan	Cardan	1	1
48	butee-d-embrayage	Butée d'embrayage	1	1
130	amortisseur-de-direction	Amortisseur de direction	2	1
158	corps-papillon	Boîtier papillon	1	1
188	ressort-de-suspension	Ressort de suspension	1	1
191	soufflet-de-direction	Soufflet de direction	1	1
193	soufflet-de-cardan	Soufflet de Cardan	1	1
234	emetteur-d-embrayage	Emetteur d'embrayage	1	1
247	support-moteur	Support moteur	1	1
249	support-de-boite-vitesse	Support de boîte vitesse	1	1
273	bras-de-suspension	Bras de suspension	1	1
274	barre-stabilisatrice	Barre stabilisatrice	1	1
285	barre-de-direction	Barre de direction	1	1
286	cremailliere-de-direction	Crémaillière de direction	1	1
458	pompe-a-carburant	Pompe à carburant	1	1
478	cable-d-embrayage	Câble d'embrayage	1	1
479	kit-d-embrayage	Kit d'embrayage	1	1
577	volant-moteur	Volant moteur	1	1
620	recepteur-d-embrayage	Récepteur d'embrayage	1	1
624	bague-d-etancheite-cardan	Bague d'étanchéité cardan	1	1
653	moyeu-de-roue	Moyeu de roue	1	1
655	roulement-de-roue	Roulement de roue	1	1
682	contacteur-demarreur	Contacteur démarreur	2	1
805	pressostat-d-huile	Pressostat d'huile	1	1
817	capteur-pression-de-carburant	Capteur pression de carburant	1	1
830	sonde-de-refroidissement	Sonde de refroidissement	1	1
854	amortisseur	Amortisseur	1	1
1145	vanne-egr	Vanne EGR	1	1
1211	colonne-de-direction	Colonne de direction	1	1
1289	capteur-niveau-d-huile-moteur	Capteur niveau d'huile moteur	1	1
1298	valve-de-reglage-du-ralenti	Valve de réglage du ralenti	1	1
1367	neiman	Neiman	1	1
\.

COPY public.auto_marque (marque_id, marque_alias, marque_name, marque_display) FROM stdin;
10	ac	AC	3
13	alfa-romeo	ALFA ROMEO	1
21	aston-martin	ASTON MARTIN	2
22	audi	AUDI	1
23	austin	AUSTIN	2
24	austin-healey	AUSTIN-HEALEY	3
30	bentley	BENTLEY	2
33	bmw	BMW	1
37	bugatti	BUGATTI	2
39	cadillac	CADILLAC	2
44	chevrolet	CHEVROLET	1
45	chrysler	CHRYSLER	1
46	citroen	CITROËN	1
47	dacia	DACIA	1
48	daewoo	DAEWOO	1
50	daihatsu	DAIHATSU	2
55	dodge	DODGE	3
57	ferrari	FERRARI	2
58	fiat	FIAT	1
60	ford	FORD	1
74	honda	HONDA	1
75	hummer	HUMMER	2
76	hyundai	HYUNDAI	1
78	infiniti	INFINITI	2
83	isuzu	ISUZU	2
84	iveco	IVECO	1
85	jaguar	JAGUAR	2
86	jeep	JEEP	1
88	kia	KIA	1
90	lada	LADA	1
91	lamborghini	LAMBORGHINI	2
92	lancia	LANCIA	1
93	land-rover	LAND ROVER	1
96	lexus	LEXUS	2
99	lotus	LOTUS	3
103	maserati	MASERATI	2
104	maybach	MAYBACH	2
105	mazda	MAZDA	1
108	mercedes-benz	MERCEDES	1
110	mg	MG	2
113	mini	MINI	1
114	mitsubishi	MITSUBISHI	1
119	nissan	NISSAN	1
123	opel	OPEL	1
128	peugeot	PEUGEOT	1
133	porsche	PORSCHE	1
135	proton	PROTON	3
140	renault	RENAULT	1
143	rolls-royce	ROLLS-ROYCE	2
144	rover	ROVER	2
145	saab	SAAB	1
147	seat	SEAT	1
150	skoda	SKODA	1
151	smart	SMART	1
154	ssangyong	SSANGYONG	2
157	subaru	SUBARU	2
158	suzuki	SUZUKI	1
160	tata	TATA	3
164	toyota	TOYOTA	1
170	vauxhall	VAUXHALL	2
172	volvo	VOLVO	1
173	volkswagen	VOLKSWAGEN	1
410	chery	CHERY	3
434	dfsk	DFSK	3
441	ds	DS	1
\.

COPY public.auto_modele (modele_id, modele_parent, modele_marque_id, modele_alias, modele_name, modele_display) FROM stdin;
58020	58021	58	doblo-cargo	DOBLO Cargo I	1
58021	0	58	doblo-i	DOBLO I	1
58022	58023	58	doblo-cargo-ii	DOBLO Cargo II	1
58023	0	58	doblo-ii	DOBLO II	1
60007	0	60	c-max-i	C-MAX I	1
60083	0	60	fusion	FUSION	1
105054	0	105	mazda-2-i	2 I	1
128005	0	128	107	107	1
128014	0	128	206	206	1
128015	0	128	206-cc	206 CC	1
128016	0	128	206-sw	206 SW	1
128021	0	128	208	208 I	1
128131	128014	128	206-ii	206 Berline	1
140004	0	140	clio-iii	CLIO III	1
140011	0	140	espace-iii	ESPACE III	1
140053	0	140	modus	MODUS	1
140088	0	140	scenic-ii	SCÉNIC II	1
39520	0	128	208-ii	208 II (UB_, UP_, UW_, UJ_)	1
173046	0	173	golf-vi	GOLF VI	1
173048	173046	173	golf-vi-decapotable	GOLF VI Décapotable	1
128135	0	128	208-ii	208 II	1
58218	0	58	doblo-ii-platforme-chassis-263	DOBLO II Platforme-Châssis (263)	1
43543	0	58	doblo-monospace	DOBLO Monospace (510_, 511_, 360_, 361_)	1
43544	0	58	doblo-camionnette-monospace	DOBLO Camionnette/Monospace (510_, 511_)	1
14228	0	158	en	EN	1
\.

COPY public.auto_type (type_id, type_modele_id, type_marque_id, type_name, type_fuel, type_power_ps, type_liter, type_display) FROM stdin;
65959	58022	58	1.3 D Multijet	Diesel	75	130	1
65965	58023	58	1.6 D Multijet	Diesel	95	160	1
65966	58023	58	1.6 D Multijet	Diesel	120	160	1
66625	60007	60	1.6 16V	Essence	116	160	1
1046	58022	58	1.6 D Multijet	Diesel	105	160	1
1051	58023	58	1.6 D Multijet	Diesel	90	160	1
82332	173048	173	1.4 TSI	Essence	125	140	1
82333	173048	173	1.4 TSI	Essence	150	140	1
82334	173048	173	2.0 TDI	Diesel	110	200	1
76387	128021	128	1.6 HDI (Phase 2)	Diesel	116	160	1
65964	58023	58	1.3 D Multijet	Diesel	95	130	1
65961	58022	58	1.3 D Multijet	Diesel	80	130	1
76379	128021	128	1.6 16V	Essence	121	160	1
76386	128021	128	1.6 HDI	Diesel	94	160	1
76375	128021	128	1.2 PureTech	Essence	82	120	1
5260	58020	58	1.3 JTD Multijet 16V	Diesel	84	130	1
5263	58020	58	1.9 D Multijet	Diesel	120	190	1
5265	140053	140	1.5 dCi	Diesel	75	150	1
5267	140053	140	1.5 dCi	Diesel	88	150	1
5420	173046	173	2.0 R 4Motion	Essence	256	200	1
65963	58022	58	1.6 D Multijet	Diesel	120	160	1
65967	58023	58	1.6 D Multijet	Diesel	100	160	1
21142	128021	128	1.6 Griffe Allure GT TURBO Sport Flex	Essence-Éthanol	122	160	1
7213	58022	58	1.6 D Multijet	Diesel	90	160	1
7828	140011	140	2.0	Essence	114	200	1
7829	140011	140	3.0	Essence	167	300	1
7830	140011	140	2.2 TD	Diesel	113	220	1
8207	173048	173	1.2 TSI	Essence	105	120	1
8208	173048	173	1.4 TSI	Essence	122	140	1
8209	173048	173	1.4 TSI	Essence	160	140	1
8210	173048	173	2.0 GTI	Essence	211	200	1
8211	173048	173	1.6 TDI	Diesel	105	160	1
8212	173048	173	2.0 TDI	Diesel	140	200	1
8683	128021	128	1.6 16V	Essence	156	160	1
8684	128021	128	1.4 HDI	Diesel	68	140	1
8685	128021	128	1.6 HDI	Diesel	92	160	1
8686	128021	128	1.6 HDI (Phase 1)	Diesel	114	160	1
9465	128014	128	1.1	Essence	60	110	1
9466	128014	128	1.4	Essence	75	140	1
9467	128014	128	1.6	Essence	89	160	1
9468	128014	128	1.9 D	Diesel	69	190	1
9621	173046	173	1.2 TSI	Essence	86	120	1
9623	173046	173	2.0 R 4Motion	Essence	265	200	1
9631	58021	58	1.8 Adventure ELX	Essence	103	180	1
9632	58020	58	1.8	Essence	103	180	1
9633	58021	58	1.2 EX 16V	Essence	80	120	1
9634	58020	58	1.2 Fire 16V	Essence	80	120	1
10288	60007	60	1.8 16V	Essence	122	180	1
16674	128016	128	1.1	Essence	60	110	1
10360	140011	140	3.0 V6 24V	Essence	190	300	1
10361	140011	140	2.0 16V	Essence	140	200	1
10362	140011	140	1.9 dTi	Diesel	98	190	1
10431	173046	173	2.0 GTI	Essence	200	200	1
9302	58218	58	1.4	Essence	95	140	1
10524	173046	173	2.0 GTI	Essence	235	200	1
10955	140053	140	1.2 16V (Phase 2)	Essence	103	120	1
11056	140004	140	1.2 16V (Phase 2)	Essence	103	120	1
11894	60007	60	2.0 TDCI	Diesel	133	200	1
11895	60007	60	1.6 TDCI	Diesel	101	160	1
11973	173048	173	1.2 TSI 16V	Essence	105	120	1
12102	128014	128	2.0 S16	Essence	135	200	1
14160	128014	128	2.0 HDI	Diesel	90	200	1
14399	128015	128	2.0 S16	Essence	136	200	1
15054	140011	140	2.2 dCi	Diesel	130	220	1
15625	58021	58	1.2	Essence	65	120	1
15626	58021	58	1.9 D	Diesel	63	190	1
15627	58020	58	1.2	Essence	65	120	1
15628	58020	58	1.9 D	Diesel	63	190	1
15704	128015	128	1.6 16V	Essence	109	160	1
15705	128014	128	1.6 16V	Essence	109	160	1
16270	128014	128	1.4 HDI Eco	Diesel	68	140	1
16457	58021	58	1.9 JTD	Diesel	100	190	1
16513	58021	58	1.6 16V	Essence	103	160	1
16624	60083	60	1.4 16V	Essence	80	140	1
16625	60083	60	1.6 16V	Essence	100	160	1
16626	60083	60	1.4 TDCI	Diesel	68	140	1
16660	58020	58	1.6 16V	Essence	103	160	1
16661	58020	58	1.9 JTD	Diesel	100	190	1
16675	128016	128	1.4	Essence	75	140	1
16676	128016	128	1.6 16V	Essence	109	160	1
16677	128016	128	2.0 16V	Essence	136	200	1
16678	128016	128	1.4 HDI	Diesel	68	140	1
16836	128016	128	2.0 HDI	Diesel	90	200	1
17104	105054	105	1.4	Essence	80	140	1
17105	105054	105	1.6	Essence	100	160	1
17295	128014	128	2.0 RC	Essence	177	200	1
17317	105054	105	1.25	Essence	75	125	1
17318	105054	105	1.4 CD	Diesel	68	140	1
17441	140088	140	1.9 dCi	Diesel	120	190	1
17442	140088	140	2.0 16V	Essence	135	200	1
17443	140088	140	1.5 dCi	Diesel	82	150	1
17444	140088	140	1.6 16V	Essence	113	160	1
17445	140088	140	1.4 16V	Essence	98	140	1
17746	128016	128	1.4 16V	Essence	88	140	1
17834	128014	128	1.4 16V	Essence	88	140	1
17978	58021	58	1.9 JTD	Diesel	105	190	1
17979	58020	58	1.9 JTD	Diesel	105	190	1
18003	140088	140	1.5 dCi	Diesel	101	150	1
18106	128014	128	1.6 HDI	Diesel	109	160	1
18107	128016	128	1.6 HDI	Diesel	109	160	1
18206	58020	58	1.3 JTD 16V	Diesel	70	130	1
18311	140053	140	1.2 16V	Essence	75	120	1
18312	140053	140	1.6 16V	Essence	88	160	1
18313	140053	140	1.6 16V	Essence	112	160	1
18314	140053	140	1.5 dCi	Diesel	68	150	1
18315	140053	140	1.5 dCi	Diesel	86	150	1
18330	60083	60	1.6 TDCI	Diesel	90	160	1
18436	140088	140	2.0 16V TURBO	Essence	163	200	1
18477	128015	128	1.6 HDI	Diesel	109	160	1
18555	140053	140	1.4 16V	Essence	98	140	1
18586	128005	128	1.0	Essence	68	100	1
18587	128005	128	1.4 HDI	Diesel	54	140	1
18642	140053	140	1.5 dCi (Phase 1)	Diesel	106	150	1
18680	140053	140	1.2 16V	Essence	65	120	1
18692	60083	60	1.2 16V	Essence	75	125	1
18779	140088	140	1.5 dCi	Diesel	86	150	1
18780	140088	140	1.5 dCi	Diesel	106	150	1
18781	140088	140	1.9 dCi	Diesel	131	190	1
19036	140088	140	1.9 dCi	Diesel	110	190	1
19045	140004	140	1.2 16V	Essence	75	120	1
19047	140004	140	1.2 16V	Essence	65	120	1
19048	140004	140	1.6 16V	Essence	88	160	1
19049	140004	140	1.6 16V	Essence	112	160	1
19050	140004	140	1.4 16V	Essence	98	140	1
19051	140004	140	1.5 dCi	Diesel	68	150	1
19052	140004	140	1.5 dCi	Diesel	86	150	1
19053	140004	140	1.5 dCi	Diesel	106	150	1
9298	58218	58	1.3 D Multijet	Diesel	90	130	1
9300	58218	58	1.6 D Multijet (263YXD1B, 263XYR1B, 263YXX1B, 263HXD1B,...	Diesel	105	160	1
9301	58218	58	2.0 D Multijet	Diesel	135	200	1
19324	58021	58	1.3 D Multijet	Diesel	84	130	1
19325	58021	58	1.9 D Multijet	Diesel	120	190	1
19326	58021	58	1.4	Essence	77	140	1
19328	58020	58	1.4	Essence	77	140	1
19330	58020	58	1.3 D Multijet	Diesel	75	130	1
19355	140004	140	2.0 16V Sport (Phase 1)	Essence	197	200	1
19401	140088	140	2.0 dCi	Diesel	150	200	1
10543	58218	58	1.6 D Multijet (263HXE1B, 263HXS1B, 263HXY1B, 263YXE1B,...	Diesel	101	160	1
19879	128131	128	1.4	Essence	75	140	1
19881	128131	128	1.6 16V	Essence	109	160	1
12206	58218	58	1.6 D Multijet	Diesel	90	160	1
20866	105054	105	1.3 L	Essence	91	130	1
20867	105054	105	1.5	Essence	111	150	1
58650	128021	128	1.6 GTI	Essence	200	160	1
21501	128014	128	1.1	Essence	54	110	1
21507	105054	105	1.2	Essence	75	120	1
76698	128135	128	1.2 VTi 82	Essence	82	120	1
22524	60007	60	1.6 16V	Essence	100	160	1
22525	60007	60	1.8 16V	Essence	125	180	1
22527	60007	60	2.0 16V	Essence	145	200	1
22528	60007	60	1.6 TDCI	Diesel	90	160	1
22529	60007	60	1.6 TDCI	Diesel	109	160	1
22530	60007	60	2.0 TDCI	Diesel	136	200	1
22674	140004	140	2.0 16V	Essence	139	200	1
23045	140004	140	1.2 16V (Phase 1)	Essence	101	120	1
23046	140053	140	1.2 16V (Phase 1)	Essence	101	120	1
23047	140053	140	1.5 dCi (Phase 2)	Diesel	103	150	1
23072	140088	140	1.6 16V	Essence	112	160	1
23647	58022	58	1.4 16V	Essence	120	140	1
23703	58023	58	1.4 16V	Essence	120	140	1
24942	173048	173	2.0 TDI	Diesel	150	200	1
24944	128014	128	1.6 16V Quicksilver 	Essence	107	160	1
65934	43544	58	BlueHDi 130 4x4	Diesel	131	150	1
65937	43544	58	E-Doblo 4x4	Electrique	136	\N	1
26570	60007	60	2.0 TDCI	Diesel	110	200	1
26627	140004	140	1.5 dCi	Diesel	64	150	1
26628	140053	140	1.2 16V	Essence	78	120	1
26629	140053	140	1.5 dCi	Diesel	65	150	1
27316	60083	60	1.3	Essence	60	130	1
27329	140004	140	1.2 16V	Essence	58	120	1
27823	140011	140	2.2 D	Diesel	114	220	1
76282	39520	128	1.0 Flex (UBFC2E)	Essence	75	100	1
76286	39520	128	1.2 Hybrid 136 (UPHPYK)	Essence-Electrique	136	120	1
76284	39520	128	1.0 T200 Flex (UBFC5R)	Essence	131	100	1
76377	128021	128	1.4 GPL	Essence-Gaz GPL	95	140	1
76702	128135	128	1.6 HDI 90 (UB9HPA)	Diesel	92	160	1
76703	128135	128	1.6 VTi 115 (UWNFPW, UWNFJW)	Essence	116	160	1
76288	39520	128	e-208	Electrique	156	\N	1
76287	39520	128	1.6 Flex	Essence	120	160	1
76285	39520	128	1.2 Hybrid 100	Essence-Electrique	101	120	1
76283	39520	128	1.0 T200	Essence	120	100	1
76289	39520	128	Hybrid 110	Diesel-Electrique	110	120	1
2747	58022	58	1.4 Natural Power	Essence-Gaz GNC	120	140	1
76374	128021	128	1.2 GPL	Essence-Gaz GPL	82	120	1
65928	43543	58	E-Doblo	Electrique	136	\N	1
65926	43543	58	BlueHDi 100	Diesel	102	150	1
65927	43543	58	BlueHDi 130	Diesel	131	150	1
65931	43543	58	PureTech 110	Essence	110	120	1
65935	43544	58	E-Doblo	Electrique	136	\N	1
65939	43544	58	PureTech 110	Essence	110	120	1
65932	43544	58	BlueHDi 100	Diesel	102	150	1
65933	43544	58	BlueHDi 130	Diesel	131	150	1
65938	43544	58	HDi 92	Diesel	92	160	1
65930	43543	58	HDi 92	Diesel	92	160	1
65929	43543	58	E-Doblo	Electrique	136	\N	1
65936	43544	58	E-Doblo	Electrique	136	\N	1
76384	128021	128	1.6 GT TURBO Flex	Essence-Éthanol	173	160	1
78962	14228	158	EN-150 Thunder	Essence	13	15	1
76695	128135	128	1.2 PureTech 100	Essence	101	120	1
76696	128135	128	1.2 PureTech 130	Essence	131	120	1
76699	128135	128	1.5 BlueHDI 100	Diesel	102	150	1
76704	128135	128	e-208	Électrique	136	\N	1
76697	128135	128	1.2 PureTech 75	Essence	75	120	1
82329	173046	173	2.0 GTI	Essence	203	200	1
76383	128021	128	1.6 Flex	Essence-Éthanol	118	160	1
76382	128021	128	1.6 e-HDi	Diesel	112	160	1
76700	128135	128	1.5 BlueHDI 130	Diesel	131	150	1
66318	58218	58	1.4	Essence	120	140	1
66319	58218	58	1.4 Natural Power	Essence-Gaz GNC	120	140	1
76701	128135	128	1.6 208 FlexFuel	Essence-Éthanol	118	160	1
66320	58218	58	1.6 D Multijet (263HXN1B, 263YXN1B, 263HXV1B, 263YXV1B)	Diesel	120	160	1
66317	58218	58	1.3 D Multijet (263HXU1A, 263YXU1A, 263HYB1A, 263YYB1A)	Diesel	95	130	1
66316	58218	58	1.3 D Multijet (263HXT1A, 263YXT1A, 263YYA1A, 263HYA1A)	Diesel	80	130	1
28361	58021	58	1.6 16V	Essence	92	160	1
28380	140088	140	1.6 16V	Essence	105	160	1
28480	173048	173	2.0 TSI	Essence	220	200	1
28536	58021	58	1.3 JTD	Diesel	75	130	1
28834	140088	140	1.9 D	Diesel	116	190	1
29990	173046	173	1.4	Essence	80	140	1
29991	173046	173	1.6	Essence	102	160	1
29992	173046	173	1.4 TSI	Essence	122	140	1
29993	173046	173	1.4 TSI	Essence	160	140	1
29994	173046	173	2.0 TDI	Diesel	140	200	1
29995	173046	173	2.0 TDI	Diesel	110	200	1
30091	128014	128	1.4 HDI	Diesel	69	140	1
30403	60007	60	1.8 TDCI	Diesel	115	180	1
30945	140011	140	2.2 dCi	Diesel	115	220	1
30969	173046	173	2.0 TDI	Diesel	170	200	1
30971	173046	173	2.0 GTI	Essence	210	200	1
31207	140004	140	1.6 16V GT	Essence	128	160	1
31340	173046	173	1.6 TDI	Diesel	105	160	1
31527	140004	140	2.0 16V Sport (Phase 2)	Essence	200	200	1
31992	173046	173	2.0 TDI 4Motion	Diesel	140	200	1
32063	173046	173	2.0 TDI	Diesel	136	200	1
32625	173046	173	1.2 TSI	Essence	105	120	1
32626	173046	173	2.0 R 4Motion	Essence	270	200	1
32682	140088	140	1.9 dCi	Diesel	125	190	1
32971	128131	128	1.4 HDI Eco	Diesel	68	140	1
33030	173046	173	1.6 TDI	Diesel	90	160	1
33195	140053	140	1.5 dCi	Diesel	82	150	1
33397	58023	58	1.3 D Multijet	Diesel	90	130	1
33398	58023	58	1.4 16V	Essence	95	140	1
33399	58023	58	1.6 D Multijet	Diesel	105	160	1
33400	58023	58	2.0 D Multijet	Diesel	135	200	1
33401	58022	58	1.4 16V	Essence	95	140	1
33402	58022	58	1.3 D Multijet	Diesel	90	130	1
33403	58022	58	1.6 D Multijet	Diesel	100	160	1
33404	58022	58	2.0 D Multijet	Diesel	135	200	1
33804	128021	128	1.0	Essence	68	100	1
33807	128021	128	1.2	Essence	82	120	1
33823	128021	128	1.4 VTI	Essence	95	140	1
33929	128021	128	1.6 16V	Essence	120	160	1
34744	140004	140	1.5 dCi	Diesel	75	150	1
34746	140004	140	1.5 dCi	Diesel	88	150	1
34879	173046	173	1.8 TSI	Essence	160	180	1
53623	173046	173	2.0	Essence	117	200	1
53988	173046	173	2.0 4Motion	Essence	260	200	1
57730	140088	140	1.9 dCi	Diesel	98	190	1
66315	58218	58	1.3 D Multijet	Diesel	75	130	1
58524	173046	173	2.5	Essence	170	250	1
58735	58021	58	1.3 JTD	Diesel	70	130	1
59290	173048	173	2.0 R	Essence	265	200	1
76376	128021	128	1.2 THP	Essence	110	120	1
76388	128021	128	1.6 HDI-BlueHDI	Diesel	75	160	1
65960	58022	58	1.3 D Multijet	Diesel	95	130	1
76380	128021	128	1.6 BlueHDI	Diesel	120	160	1
76363	128014	128	1.6 8V	Essence	90	160	1
76381	128021	128	1.6 BlueHDI	Diesel	100	160	1
1634	58023	58	1.4 Natural Power	Essence-Gaz GNC	120	140	1
10663	58021	58	1.8 Adventure MPI Flex	Essence-Éthanol	132	180	1
54831	58020	58	1.8 Flexfuel	Essence-Éthanol	132	180	1
56585	60083	60	1.4 LPG	Essence-Gaz GPL	80	140	1
76372	128021	128	1.2	Essence	68	120	1
76378	128021	128	1.5 BlueHDI	Diesel	102	150	1
\.

COPY public.pieces_marque (pm_id, pm_alias, pm_name, pm_display) FROM stdin;
150	airtex	AIRTEX	1
190	al-ko	AL-KO	1
360	asso	ASSO	1
380	ate	ATE	1
510	ava-quality-cooling	AVA QUALITY COOLING	1
620	beru	BERU	1
640	bilstein	BILSTEIN	1
670	blue-print	BLUE PRINT	1
700	borg-beck	BORG & BECK	1
720	bosal	BOSAL	1
730	bosch	BOSCH	1
760	bougicord	BOUGICORD	1
810	brembo	BREMBO	1
890	budweg-caliper	BUDWEG CALIPER	1
900	bugatti	BUGATTI	1
920	cabor	CABOR	1
950	calorstat-by-vernet	CALORSTAT BY VERNET	1
1020	casco	CASCO	1
1080	cevam	CEVAM	1
1090	champion	CHAMPION	1
1170	contitech	CONTITECH	1
1180	coopers-fiaam-filters	COOPERS FIAAM	1
1190	corteco	CORTECO	1
1230	da-silva	DA SILVA	1
1990	fte	FTE	1
1240	dayco	DAYCO	1
1260	delco-remy	DELCO REMY	1
1270	delphi	DELPHI	1
1290	denso	DENSO	1
1380	dolz	DOLZ	1
1410	dri	DRI	1
1560	elring	ELRING	1
1570	elstock	ELSTOCK	1
1700	exide	EXIDE	1
1730	facet	FACET	1
1740	fae	FAE	1
1750	fag	FAG	1
1780	febi	FEBI	1
1810	ferodo	FERODO	1
1910	fram	FRAM	1
1980	frigair	FRIGAIR	1
2040	gates	GATES	1
2170	graf	GRAF	1
2280	herth-buss-jakoparts	HERTH+BUSS JAKOPARTS	1
2290	hidria	HIDRIA	1
2340	hutchinson	HUTCHINSON	1
2370	ina	INA	1
2630	knecht	KNECHT	1
2700	kyb	KYB	1
2720	lemforder	LEMFORDER	1
2740	lesjofors	LESJOFORS	1
2790	lizarte	LIZARTE	1
2850	lucas	LUCAS	1
2860	luk	LUK	1
2910	magneti-marelli	MAGNETI MARELLI	1
2950	mann-filter	MANN FILTER	1
2990	maurice-lecoy	MAURICE LECOY	1
3030	meat-doria	MEAT & DORIA	1
3040	mecafilter	MECAFILTER	1
3080	metalcaucho	METALCAUCHO	1
3130	mga	MGA	1
3140	mintex	MINTEX	1
3160	misfat	MISFAT	1
3180	mobiletron	MOBILETRON	1
3200	monroe	MONROE	1
3220	moog	MOOG	1
3290	mts	MTS	1
3330	national	NATIONAL	1
3370	ngk	NGK	1
3400	nissens	NISSENS	1
3410	nk	NK	1
3420	nps	NPS	1
3430	nrf	NRF	1
3530	osram	OSRAM	1
3610	payen	PAYEN	1
3660	philips	PHILIPS	1
3680	pierburg	PIERBURG	1
3780	prestolite-electric	PRESTOLITE ELECTRIC	1
3820	purflux	PURFLUX	1
3900	rca	RCA	1
3910	record	RECORD	1
4030	ruville	RUVILLE	1
4050	sachs	SACHS	1
4080	saleri	SALERI	1
4120	sasic	SASIC	1
4200	seim	SEIM	1
4290	skf	SKF	1
4300	snr	SNR	1
4310	snra	SNRA	1
4380	spilu	SPILU	1
4440	stc	STC	1
4480	swag	SWAG	1
4540	textar	TEXTAR	1
4670	trw	TRW	1
4700	turbo-s-hoet	TURBO' S HOET	1
4730	ufi	UFI	1
4820	valeo	VALEO	1
4860	vdo	VDO	1
4900	veneporte	VENEPORTE	1
4960	wahler	WAHLER	1
4970	waiglobal	WAI	1
4980	walker	WALKER	1
5040	wix-filters	WIX FILTERS	1
5130	zimmermann	ZIMMERMANN	1
5150	ac-rolcar	AC ROLCAR	1
5630	hc-cargo	HC CARGO	1
5720	kale	KALE	1
5980	rymec	RYMEC	1
6870	intfradis	INTFRADIS	1
7190	quick-steer	QUICK STEER	1
7600	ferron	FERRON	1
10330	vdobr	VDO	1
10411	test-premium-parts	TEST Premium Parts	1
10412	test-standard-parts	TEST Standard Parts	1
10413	test-economy-parts	TEST Economy Parts	1
\.

-- Compatibilités de ces motorisations avec les huit gammes.
INSERT INTO public.pieces_relation_type SELECT 402, unnest('{1046,1051,1634,2747,5260,5263,5265,5267,5420,7213,7828,7829,7830,8207,8208,8209,8210,8211,8212,8683,8684,8685,8686,9298,9300,9301,9302,9465,9466,9467,9468,9621,9623,9631,9632,9633,9634,10288,10360,10361,10362,10431,10524,10543,10663,10955,11056,11894,11895,11973,12102,12206,14160,14399,15054,15625,15626,15627,15628,15704,15705,16270,16457,16513,16624,16625,16626,16660,16661,16674,16675,16676,16677,16678,16836,17104,17105,17295,17317,17318,17441,17442,17443,17444,17445,17746,17834,17978,17979,18003,18106,18107,18206,18311,18312,18313,18314,18315,18330,18436,18477,18555,18586,18587,18642,18680,18692,18779,18780,18781,19036,19045,19047,19048,19049,19050,19051,19052,19053,19324,19325,19326,19328,19330,19355,19401,19879,19881,20866,20867,21142,21501,22524,22525,22527,22528,22529,22530,22674,23045,23046,23047,23072,23647,23703,24942,24944,26570,26627,26628,26629,27316,27329,27823,28361,28380,28480,28536,28834,29990,29991,29992,29993,29994,29995,30091,30403,30945,30969,30971,31207,31340,31527,31992,32063,32625,32626,32682,32971,33030,33195,33397,33398,33399,33400,33401,33402,33403,33404,33804,33807,33823,33929,34744,34746,34879,53623,53988,54831,56585,57730,58524,58650,58735,59290,65926,65927,65928,65929,65931,65932,65933,65935,65936,65939,65959,65960,65961,65963,65964,65965,65966,65967,66315,66316,66317,66318,66319,66320,66625,76283,76284,76285,76286,76287,76288,76363,76372,76374,76375,76376,76377,76378,76380,76381,76382,76383,76384,76387,76388,76695,76696,76697,76698,76699,76700,76701,76702,76703,76704,82329,82332,82333,82334}'::int[]);
INSERT INTO public.pieces_relation_type SELECT 412, unnest('{1046,1051,1634,2747,5260,5263,5265,5267,5420,7213,7828,7829,7830,8207,8208,8209,8210,8211,8212,8683,8684,8685,8686,9298,9300,9301,9302,9465,9466,9467,9468,9621,9623,9631,9632,9633,9634,10288,10360,10361,10362,10431,10524,10543,10663,10955,11056,11894,11895,11973,12102,12206,14160,14399,15054,15625,15626,15627,15628,15704,15705,16270,16457,16513,16624,16625,16626,16660,16661,16674,16675,16676,16677,16678,16836,17104,17105,17295,17317,17318,17441,17442,17443,17444,17445,17746,17834,17978,17979,18003,18106,18107,18206,18311,18312,18313,18314,18315,18330,18436,18477,18555,18586,18587,18642,18680,18692,18779,18780,18781,19036,19045,19047,19048,19049,19050,19051,19052,19053,19324,19325,19326,19328,19330,19355,19401,19879,19881,20866,20867,21142,21501,22524,22525,22527,22528,22529,22530,22674,23045,23046,23047,23072,23647,23703,24942,24944,26570,26627,26628,26629,27316,27329,27823,28361,28380,28480,28536,28834,29990,29991,29992,29993,29994,29995,30091,30403,30945,30969,30971,31207,31340,31527,31992,32063,32625,32626,32682,32971,33030,33195,33397,33398,33399,33400,33401,33402,33403,33404,33804,33807,33823,33929,34744,34746,34879,53623,53988,54831,56585,57730,58524,58650,58735,59290,65926,65927,65928,65929,65930,65931,65932,65933,65935,65936,65938,65939,65959,65960,65961,65963,65964,65965,65966,65967,66315,66316,66317,66318,66319,66320,66625,76285,76286,76288,76363,76372,76374,76375,76376,76377,76378,76380,76381,76382,76383,76384,76387,76388,76695,76696,76697,76698,76699,76700,76702,76703,76704,82329,82332,82333,82334}'::int[]);
INSERT INTO public.pieces_relation_type SELECT 1123, unnest('{5260,5265,5267,5420,7829,8207,8208,8209,8210,8683,9298,9465,9466,9467,9468,9621,9623,10288,10361,10431,10524,11894,11895,14160,15704,15705,16674,16675,16676,16836,17443,17444,17445,17746,17834,18003,18106,18107,18206,18312,18313,18314,18315,18330,18477,18555,18586,18642,18779,18780,19048,19049,19050,19051,19052,19053,19324,19330,19401,19879,19881,21142,21501,22525,22527,22528,22529,22530,22674,23047,23072,24944,26570,26627,26629,27316,28380,28480,28536,29990,29991,29992,29993,29994,29995,30971,31207,32625,32626,33195,33397,33402,33804,33807,33823,33929,34744,34746,34879,53988,58524,58650,58735,59290,65926,65927,65931,65932,65933,65939,65959,65960,65961,65964,66315,66316,66317,76285,76286,76372,76374,76375,76376,76377,76378,76384,76695,76696,76697,76698,76699,76700,82329,82332,82333}'::int[]);
INSERT INTO public.pieces_relation_type SELECT 1067, unnest('{5260,5263,5265,5267,5420,8207,8208,8209,8210,8683,9298,9468,9621,9623,10288,10361,10362,10431,10524,11973,14160,15625,15626,15627,15628,15704,15705,16270,16457,16661,16676,16678,16836,17441,17442,17443,17444,17445,17746,17834,17978,17979,18003,18206,18311,18312,18313,18314,18315,18436,18555,18586,18642,18680,18779,18780,18781,19036,19045,19047,19048,19049,19050,19051,19052,19053,19324,19325,19326,19328,19330,19355,19401,19881,21142,22525,22527,22674,23045,23046,23047,23072,24942,24944,26627,26628,26629,27316,28380,28536,28834,29990,29991,29992,29993,29994,29995,30091,30969,30971,31207,31340,31527,31992,32063,32625,32626,32971,33030,33195,33397,33402,33823,33929,34744,34746,34879,53988,58524,58650,58735,59290,65959,65960,65961,65964,66315,66316,66317,76377,76383,76384,76701,76703,82332,82333,82334}'::int[]);
INSERT INTO public.pieces_relation_type SELECT 243, unnest('{1046,1051,5260,5263,5265,5267,7213,7828,7830,8211,8212,8683,8684,8685,8686,9298,9300,9301,9468,10288,10362,10543,11894,11895,12206,14160,15054,15626,15628,16270,16457,16626,16661,16678,16836,17318,17441,17443,17978,17979,18003,18106,18107,18206,18314,18315,18330,18477,18587,18642,18779,18780,18781,19036,19051,19052,19053,19324,19325,19330,19401,22524,22525,22527,22528,22529,22530,23047,24942,26570,26627,26629,27823,28536,28834,29994,29995,30091,30403,30945,30969,31340,31992,32063,32682,32971,33030,33195,33397,33399,33400,33402,33403,33404,33929,34744,34746,57730,58735,65959,65960,65961,65963,65964,65965,65966,65967,66315,66316,66317,66320,66625,76378,76380,76381,76382,76387,76388,76699,76700,76702,82334}'::int[]);
INSERT INTO public.pieces_relation_type SELECT 686, unnest('{1046,1634,2747,5420,7828,7829,8207,8208,8209,8210,8683,9302,9465,9466,9467,9621,9623,9631,9632,9633,9634,10288,10360,10361,10431,10524,10663,10955,11056,11973,12102,14399,15625,15627,15704,15705,16513,16624,16625,16660,16674,16675,16676,16677,17104,17105,17295,17317,17442,17444,17445,17746,17834,18311,18312,18313,18436,18555,18586,18680,18692,19045,19047,19048,19049,19050,19326,19328,19355,19879,19881,20866,20867,21142,21501,22524,22525,22527,22674,23045,23046,23072,23647,23703,24944,26628,27316,27329,28361,28380,28480,29990,29991,29992,29993,30971,31207,31527,32625,32626,33398,33401,33804,33807,33823,33929,34879,53988,54831,56585,58524,58650,59290,65931,65939,66318,66319,66625,76285,76286,76363,76372,76374,76375,76376,76377,76383,76695,76696,76697,76698,76701,76703,82332,82333}'::int[]);
INSERT INTO public.pieces_relation_type SELECT 685, unnest('{7828,7829,8207,8208,8209,8210,8211,8212,9465,9621,9631,9632,9633,9634,10360,10663,10955,11056,15625,15627,16457,16513,16624,16625,16660,16674,17104,17105,17317,17978,18311,18680,18692,19045,19047,19326,19328,20866,21501,22524,23045,23046,26628,27316,27329,28361,29991,32625,54831,56585,59290,66625}'::int[]);
INSERT INTO public.pieces_relation_type SELECT 689, unnest('{1634,2747,5420,7828,7829,8207,8208,8209,8210,8683,9302,9465,9466,9467,9621,9623,9631,9632,9633,9634,10288,10360,10361,10431,10524,10663,10955,11056,11973,12102,14399,15625,15627,15704,15705,16513,16624,16625,16626,16660,16674,16675,16676,16677,17104,17105,17295,17317,17442,17444,17445,17746,17834,18311,18312,18313,18436,18555,18586,18680,18692,19045,19047,19048,19049,19050,19326,19328,19355,19879,19881,20866,20867,21142,21501,22524,22525,22527,22674,23045,23046,23072,23647,23703,24944,26628,27316,27329,28361,28380,28480,29990,29991,29992,29993,30971,31207,31527,32625,32626,33398,33401,33804,33807,33823,33929,34879,53988,54831,56585,58524,58650,59290,65931,65939,66318,66319,66625,76285,76286,76363,76372,76374,76375,76376,76377,76383,76695,76696,76697,76698,76703,82329,82332,82333}'::int[]);

-- Mots-clés déjà en base et leurs niveaux : ce que le banc doit retrouver intact.
SET session_replication_role = replica;
COPY public.__seo_keywords (id, keyword, keyword_normalized, gamme, type, v_level, model, variant, energy, source, collected_at, updated_at, volume, pg_id, type_id) FROM stdin;
28790	disque et plaquette de frein peugeot 2008	disque et plaquette de frein peugeot 2008	plaquette de frein	vehicle	V2	2008	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 16:54:38.968158+00	50	402	58874
28784	prix disque et plaquette de frein peugeot 308	prix disque et plaquette de frein peugeot 308	plaquette de frein	vehicle	V2	308	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 16:59:23.957953+00	500	402	23383
28844	disque et plaquette de frein clio 4	disque et plaquette de frein clio 4	plaquette de frein	vehicle	V2	clio iv	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 16:54:38.968158+00	500	402	57281
28845	disque plaquette 207	disque plaquette 207	plaquette de frein	vehicle	V2	207	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 16:59:23.957953+00	50	402	19353
29009	disque plaquette c3	disque plaquette c3	plaquette de frein	vehicle	V2	c3	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 16:54:38.968158+00	50	402	5890
29010	disque plaquette c4 picasso	disque plaquette c4 picasso	plaquette de frein	vehicle	V2	c4 picasso	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 16:54:38.968158+00	50	402	6440
28984	disque et plaquette de frein c4 prix	disque et plaquette de frein c4 prix	plaquette de frein	vehicle	V3	c4	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 17:13:55.356438+00	50	402	18337
28983	disque et plaquette de frein audi a3 prix	disque et plaquette de frein audi a3 prix	plaquette de frein	vehicle	V3	a3	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 17:13:55.356438+00	50	402	19966
29873	plaquette de frein 1.0 sce	plaquette de frein 1.0 sce	plaquette de frein	vehicle	V3	twingo iii	Essence	essence	keyword-engine	2026-02-10 11:23:52.37604+00	2026-06-07 16:54:38.968158+00	0	402	108062
28860	plaquette clio 2	plaquette clio 2	plaquette de frein	vehicle	V3	clio ii	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 16:59:23.957953+00	50	402	16108
28866	prix disque et plaquette de frein polo	prix disque et plaquette de frein polo	plaquette de frein	vehicle	V3	polo	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 16:54:38.968158+00	50	402	5280
28869	disque et plaquette de frein twingo 1	disque et plaquette de frein twingo 1	plaquette de frein	vehicle	V3	twingo i	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 16:54:38.968158+00	50	402	2132
28987	disque et plaquette de frein twingo 2	disque et plaquette de frein twingo 2	plaquette de frein	vehicle	V4	twingo ii	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-02-10 19:45:05.770843+00	50	402	5283
40293	plaquette de frein 208 i 1.4 hdi	plaquette de frein 208 i 1.4 hdi	plaquette de frein	vehicle	V4	208 i	Diesel	diesel	keyword-engine	2026-02-10 18:23:22.58626+00	2026-06-07 16:54:38.968158+00	0	402	8684
28978	disque et plaquette clio 2	disque et plaquette clio 2	plaquette de frein	vehicle	V4	clio ii	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 16:59:23.957953+00	50	402	16108
28988	disque et plaquette de frein twingo 2 prix	disque et plaquette de frein twingo 2 prix	plaquette de frein	vehicle	V4	twingo ii	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-02-10 19:45:05.857651+00	50	402	5283
28980	disque et plaquette de frein 207 prix	disque et plaquette de frein 207 prix	plaquette de frein	vehicle	V4	207	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 16:59:23.957953+00	50	402	19353
28981	disque et plaquette de frein 208 prix	disque et plaquette de frein 208 prix	plaquette de frein	vehicle	V4	208	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-06-07 16:59:23.957953+00	50	402	76381
40457	plaquette de frein a3 ii sportback 1.6	plaquette de frein a3 ii sportback 1.6	plaquette de frein	vehicle	V5	a3 ii sportback	Essence	essence	keyword-engine	2026-02-10 18:24:11.945415+00	2026-02-10 22:48:17.512248+00	0	402	18066
40459	plaquette de frein a3 ii sportback 1.6 fsi	plaquette de frein a3 ii sportback 1.6 fsi	plaquette de frein	vehicle	V5	a3 ii sportback	Essence	essence	keyword-engine	2026-02-10 18:24:11.945415+00	2026-02-10 22:48:17.512248+00	0	402	18068
41057	plaquette de frein megane ii berline 1.5 dci	plaquette de frein megane ii berline 1.5 dci	plaquette de frein	vehicle	V5	megane ii berline	Diesel	diesel	keyword-engine	2026-02-10 18:25:27.072612+00	2026-02-10 22:47:28.112992+00	0	402	17728
41058	plaquette de frein megane ii berline 1.9 dci	plaquette de frein megane ii berline 1.9 dci	plaquette de frein	vehicle	V5	megane ii berline	Diesel	diesel	keyword-engine	2026-02-10 18:25:27.072612+00	2026-02-10 22:47:28.112992+00	0	402	17729
41121	plaquette de frein megane ii berline 2.0 dci	plaquette de frein megane ii berline 2.0 dci	plaquette de frein	vehicle	V5	megane ii berline	Diesel	diesel	keyword-engine	2026-02-10 18:25:27.072612+00	2026-02-10 22:47:28.112992+00	0	402	20890
40612	plaquette de frein a3 ii sportback s3 2.0 quattro	plaquette de frein a3 ii sportback s3 2.0 quattro	plaquette de frein	vehicle	V5	a3 ii sportback	Essence	essence	keyword-engine	2026-02-10 18:24:46.458513+00	2026-02-10 22:48:17.512248+00	0	402	27562
29064	disque frein ate	disque frein ate	plaquette de frein	generic	\N	\N	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-02-10 19:44:34.29217+00	50	402	\N
29065	bosch frein	bosch frein	plaquette de frein	generic	\N	\N	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-02-10 19:44:34.38251+00	500	402	\N
29066	disque de frein ap racing	disque de frein ap racing	plaquette de frein	generic	\N	\N	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-02-10 19:44:34.470774+00	50	402	\N
29074	disque de frein delphi prix	disque de frein delphi prix	plaquette de frein	generic	\N	\N	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-02-10 19:44:35.143502+00	50	402	\N
29082	disque de frein trw ou brembo	disque de frein trw ou brembo	plaquette de frein	generic	\N	\N	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-02-10 19:44:35.8411+00	50	402	\N
29090	freinage ate	freinage ate	plaquette de frein	generic	\N	\N	\N	unknown	keyword-engine	2026-02-10 11:23:12.059312+00	2026-02-10 19:44:36.474828+00	500	402	\N
72528	1.3 multijet chaine distribution	1.3 multijet chaine distribution	Chaîne de distribution	generic	V4	\N	\N	\N	google-ads-kp	2026-06-18 17:22:16.338647+00	2026-06-18 17:22:16.338647+00	50	1123	\N
72529	208 chaine de distribution	208 chaine de distribution	Chaîne de distribution	generic	V4	\N	\N	\N	google-ads-kp	2026-06-18 17:22:16.338647+00	2026-06-18 17:22:16.338647+00	50	1123	\N
72530	4x4 a chaine de distribution	4x4 a chaine de distribution	Chaîne de distribution	generic	V4	\N	\N	\N	google-ads-kp	2026-06-18 17:22:16.338647+00	2026-06-18 17:22:16.338647+00	50	1123	\N
72531	4x4 avec chaine de distribution	4x4 avec chaine de distribution	Chaîne de distribution	generic	V4	\N	\N	\N	google-ads-kp	2026-06-18 17:22:16.338647+00	2026-06-18 17:22:16.338647+00	50	1123	\N
72532	4x4 chaine distribution	4x4 chaine distribution	Chaîne de distribution	generic	V4	\N	\N	\N	google-ads-kp	2026-06-18 17:22:16.338647+00	2026-06-18 17:22:16.338647+00	50	1123	\N
72533	audi a1 chaine de distribution	audi a1 chaine de distribution	Chaîne de distribution	generic	V4	\N	\N	\N	google-ads-kp	2026-06-18 17:22:16.338647+00	2026-06-18 17:22:16.338647+00	50	1123	\N
\.
COPY public.gamme_aggregates (ga_id, ga_pg_id, computed_at, pg_level, index_policy, v2_count, v3_count, v4_count, v5_count, keyword_total) FROM stdin;
4251	243	2026-12-13 07:00:00.025081+00	1	INDEX	0	0	0	0	0
4280	402	2026-12-13 07:00:00.025081+00	1	INDEX	10	65	92	716	1384
4282	412	2026-12-13 07:00:00.025081+00	1	INDEX	0	0	0	0	0
4321	685	2026-12-13 07:00:00.025081+00	1	INDEX	0	0	0	0	0
4322	686	2026-12-13 07:00:00.025081+00	1	INDEX	0	0	0	0	0
4323	689	2026-12-13 07:00:00.025081+00	1	INDEX	0	0	0	0	0
4341	1067	2026-12-13 07:00:00.025081+00	1	INDEX	0	0	0	0	0
4343	1123	2026-12-13 07:00:00.025081+00	1	INDEX	0	0	601	0	601
\.
SET session_replication_role = origin;
SELECT setval('public.__seo_keywords_id_seq', (SELECT max(id) FROM public.__seo_keywords));
-- Agrégats recalculés sur les lignes ci-dessus : une écriture sans effet doit les laisser égaux.
UPDATE public.gamme_aggregates a SET v2_count = n.v2, v3_count = n.v3, v4_count = n.v4, v5_count = n.v5, keyword_total = n.total
FROM (SELECT g.ga_pg_id, count(k.id) FILTER (WHERE k.v_level = 'V2') AS v2, count(k.id) FILTER (WHERE k.v_level = 'V3') AS v3,
        count(k.id) FILTER (WHERE k.v_level = 'V4') AS v4, count(k.id) FILTER (WHERE k.v_level = 'V5') AS v5, count(k.id) AS total
      FROM public.gamme_aggregates g LEFT JOIN public.__seo_keywords k ON k.pg_id = g.ga_pg_id GROUP BY 1) AS n
WHERE a.ga_pg_id = n.ga_pg_id;
