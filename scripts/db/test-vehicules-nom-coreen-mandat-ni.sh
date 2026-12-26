#!/usr/bin/env bash
# =============================================================================
# Banc de 20261224_vehicules_nom_coreen_masques_mandat_ni.sql et .down.sql
#
# PostgreSQL 17 jetable, sans réseau ni port ; conteneur supprimé à la sortie.
# Données synthétiques. Les fonctions du cache (build, rebuild, trigger) sont
# celles du dépôt, chargées depuis leurs migrations, pas des doubles.
# Aucune connexion à une base réelle.
#
# Usage : bash scripts/db/test-vehicules-nom-coreen-mandat-ni.sh      Sortie : 0 si tout passe.
# =============================================================================
set -uo pipefail

ROOT="$(cd "$(dirname "$BASH_SOURCE")/../.." && pwd)"
MIG="$ROOT/backend/supabase/migrations"
UP="$MIG/20261224_vehicules_nom_coreen_masques_mandat_ni.sql"
DOWN="$MIG/20261224_vehicules_nom_coreen_masques_mandat_ni.down.sql"
IMAGE="postgres:17-alpine"

command -v docker >/dev/null || { echo "FATAL: docker requis"; exit 2; }

CT=""
cleanup() { if [[ -n "$CT" ]]; then docker rm -fv "$CT" >/dev/null 2>&1 || true; fi; }
trap cleanup EXIT
CT="$(docker run -d --network none -e POSTGRES_PASSWORD=test -e POSTGRES_DB=test \
  "$IMAGE" -c listen_addresses='')" || exit 2
for _ in $(seq 1 90); do
  docker logs "$CT" 2>&1 | grep -q "PostgreSQL init process complete" \
    && docker exec "$CT" pg_isready -U postgres -d test >/dev/null 2>&1 && break
  sleep 1
done

psql_ct() { docker exec -i "$CT" psql -X -U postgres -d test -v ON_ERROR_STOP=1 -q "$@"; }
q() { psql_ct -tA -c "$1" 2>&1; }
# Une transaction par fichier, comme scripts/ci/apply-supabase-migration.py.
run() { OUT="$(psql_ct -1 -f - < "$1" 2>&1)"; }

pass=0; fail=0
ok() { echo "  PASS  $1"; pass=$((pass+1)); }
ko() { echo "  FAIL  $1 : $2"; fail=$((fail+1)); }
egal() { if [[ "$2" == "$3" ]]; then ok "$1"; else ko "$1" "attendu '$2', obtenu '$3'"; fi; }
passe() { if run "$2" && [[ "$OUT" == *"$3"* ]]; then ok "$1"; else ko "$1" "$OUT"; fi; }
# refus <libellé> <fichier> <motif> : erreur attendue, et aucune ligne changée.
refus() {
  local avant; avant="$(empreinte)"
  if run "$2"; then ko "$1" "accepté"; return; fi
  if [[ "$OUT" != *"$3"* ]]; then ko "$1" "$OUT"; return; fi
  egal "$1, rien d'écrit" "$avant" "$(empreinte)"
}

echo "PostgreSQL $(q 'SHOW server_version')"
psql_ct >/dev/null <<'SQL' || exit 2
CREATE ROLE anon; CREATE ROLE authenticated; CREATE ROLE service_role;
CREATE TABLE auto_marque (marque_id smallint PRIMARY KEY, marque_name text, marque_name_meta text,
  marque_name_meta_title text, marque_alias text, marque_logo text, marque_relfollow smallint, marque_top smallint);
CREATE TABLE auto_modele (modele_id integer PRIMARY KEY, modele_marque_id smallint, modele_name text, modele_name_meta text,
  modele_alias text, modele_pic text, modele_ful_name text, modele_body text, modele_relfollow smallint,
  modele_year_from integer, modele_year_to integer, modele_display smallint);
CREATE TABLE auto_type (type_id text PRIMARY KEY, type_modele_id text, type_name text, type_name_meta text, type_alias text,
  type_power_ps text, type_power_kw text, type_fuel text, type_body text, type_engine text, type_liter text,
  type_month_from text, type_year_from text, type_month_to text, type_year_to text, type_relfollow text, type_display text);
CREATE TABLE auto_type_motor_code (tmc_type_id text, tmc_code text);
CREATE TABLE auto_type_number_code (tnc_type_id text, tnc_code text, tnc_cnit text);
CREATE TABLE ___meta_tags_ariane (mta_alias text, mta_title text, mta_descrip text, mta_keywords text, mta_h1 text,
  mta_content text, mta_relfollow text);
CREATE TABLE __blog_seo_marque (bsm_id text, bsm_marque_id text, bsm_h1 text, bsm_content text, bsm_descrip text);
CREATE TABLE pieces (piece_id integer, piece_display boolean);
CREATE TABLE pieces_relation_type (rtp_type_id integer, rtp_pg_id integer, rtp_piece_id integer);
CREATE TABLE pieces_gamme (pg_id integer, pg_alias text, pg_name text, pg_name_meta text, pg_img text, pg_display text, pg_level text);
CREATE TABLE catalog_gamme (mc_mf_id text, mc_pg_id text, mc_sort text);
CREATE TABLE catalog_family (mf_id text, mf_name text, mf_name_system text, mf_description text, mf_pic text, mf_sort text, mf_display text);
CREATE TABLE __cross_gamme_car_new (cgc_pg_id text, cgc_type_id text, cgc_level text);
SQL
for f in 20260420_vehicle_page_cache_schema 20260425_seo_event_log 20260420_vehicle_page_cache_build_fn \
  20260425_optimize_build_vehicle_page_payload_catalog 20260425_trigger_auto_type_rebuild_vehicle_cache \
  20260924_vehicle_cache_trigger_rebuild_failure_observable; do
  run "$MIG/$f.sql" || { echo "FATAL: $f : $OUT"; exit 2; }
done
# search_path épinglé de ces fonctions, tel que posé par la vague 5.
grep -E '^ALTER FUNCTION public\.(re)?build_vehicle_page_(payload|cache)\(' \
  "$MIG/20260616_vague5_pin_function_search_path.sql" | psql_ct || exit 2

# Jeu de départ : les 2 modèles et 4 motorisations, une motorisation déjà masquée
# du même modèle (62699) et un modèle voisin affiché (62700).
semer() {
  psql_ct >/dev/null <<'SQL'
TRUNCATE auto_marque, auto_modele, auto_type, __vehicle_page_cache, __seo_event_log;
INSERT INTO auto_marque (marque_id, marque_name, marque_relfollow) VALUES (33, 'BMW', 1), (108, 'MERCEDES', 1);
INSERT INTO auto_modele (modele_id, modele_marque_id, modele_name, modele_relfollow, modele_display) VALUES
  (39641, 33, '2 액티브 투어러 밴 (F45)', 1, 1),
  (43641, 108, 'G클래스 Camion plate-forme/Châssis (W461)', 1, 1),
  (39642, 33, '2 Active Tourer (F45)', 1, 1);
INSERT INTO auto_type (type_id, type_modele_id, type_name, type_relfollow, type_display) VALUES
  ('62604', '39641', '218 d', '1', '1'), ('62605', '39641', '218 i', '1', '1'), ('62606', '39641', '220 d', '1', '1'),
  ('62699', '39641', '216 d', '1', '0'), ('72584', '43641', 'G 300 CDi 4-matic', '1', '1'),
  ('62700', '39642', '218 d', '1', '1');
SQL
}
# Tout le contenu, hors horodatage du cache.
empreinte() {
  q "SELECT md5(concat_ws('|',
    (SELECT string_agg(m::text, ',' ORDER BY modele_id) FROM auto_modele m),
    (SELECT string_agg(t::text, ',' ORDER BY type_id) FROM auto_type t),
    (SELECT string_agg(type_id || payload::text || source_hash || stale, ',' ORDER BY type_id) FROM __vehicle_page_cache),
    (SELECT count(*) FROM __seo_event_log)))"
}
CIBLES="'62604','62605','62606','72584'"
# Tout sauf les 6 lignes visées et leur cache ; et, pour ces 6 lignes, tout sauf l'affichage.
autres() {
  q "SELECT md5(concat_ws('|',
    (SELECT string_agg((to_jsonb(m) - CASE WHEN modele_id IN (39641, 43641) THEN 'modele_display' ELSE '' END)::text, ',' ORDER BY modele_id) FROM auto_modele m),
    (SELECT string_agg((to_jsonb(t) - CASE WHEN type_id IN ($CIBLES) THEN 'type_display' ELSE '' END)::text, ',' ORDER BY type_id) FROM auto_type t),
    (SELECT string_agg(c::text, ',' ORDER BY type_id) FROM __vehicle_page_cache c WHERE type_id::text NOT IN ($CIBLES)),
    (SELECT count(*) FROM __seo_event_log)))"
}
affiches() {
  q "SELECT (SELECT count(*) FROM auto_modele WHERE modele_id IN (39641, 43641) AND modele_display = 1) || '/' ||
    (SELECT count(*) FROM auto_type WHERE type_id IN ($CIBLES) AND type_display = '1') || '/' ||
    (SELECT count(*) FROM __vehicle_page_cache WHERE type_id::text IN ($CIBLES))"
}

echo "=== Aller, relance, retour, relance (modèles/motorisations/cache) ==="
semer
depart="$(empreinte)"; voisins="$(autres)"
egal "départ" "2/4/4" "$(affiches)"
passe "aller" "$UP" "2 modèles et 4 motorisations masqués"
egal "après l'aller" "0/0/0" "$(affiches)"
egal "aucune autre ligne changée" "$voisins" "$(autres)"
egal "page véhicule : introuvable" "false" "$(q "SELECT get_vehicle_page_data_cached(62604)->>'success'")"
egal "nom coréen absent du cache" "0" "$(q "SELECT count(*) FROM __vehicle_page_cache WHERE payload::text ~ '[가-힣]'")"
masque="$(empreinte)"
passe "relance de l'aller" "$UP" "déjà appliquée"
egal "relance sans effet" "$masque" "$(empreinte)"
passe "retour" "$DOWN" "2 modèles et 4 motorisations réaffichés"
egal "retour à l'identique, cache compris" "$depart" "$(empreinte)"
egal "voisins intacts" "$voisins" "$(autres)"
passe "relance du retour" "$DOWN" "déjà revenue"
egal "relance du retour sans effet" "$depart" "$(empreinte)"

echo "=== Refus de l'aller ==="
cas_aller() { semer; q "$2" >/dev/null; refus "$1" "$UP" "$3"; }
cas_aller "nom BMW différent" "UPDATE auto_modele SET modele_name = modele_name || ' ' WHERE modele_id = 39641" "1 modèle(s) reconnu(s)"
cas_aller "nom Mercedes différent" "UPDATE auto_modele SET modele_name = 'G' WHERE modele_id = 43641" "1 modèle(s) reconnu(s)"
cas_aller "marque différente" "UPDATE auto_modele SET modele_marque_id = 108 WHERE modele_id = 39641" "1 modèle(s) reconnu(s)"
cas_aller "modèle absent" "DELETE FROM auto_modele WHERE modele_id = 43641" "1 modèle(s) reconnu(s)"
cas_aller "motorisation affichée en plus" "UPDATE auto_type SET type_display = '1' WHERE type_id = '62699'" "1 motorisation(s) affichée(s) hors de la liste"
cas_aller "motorisation absente" "DELETE FROM auto_type WHERE type_id = '62606'" "3 motorisation(s) reconnue(s)"
cas_aller "motorisation d'un autre modèle" "UPDATE auto_type SET type_modele_id = '39642' WHERE type_id = '62605'" "3 motorisation(s) reconnue(s)"
cas_aller "une motorisation déjà masquée" "UPDATE auto_type SET type_display = '0' WHERE type_id = '62604'" "3 motorisation(s) sur 4 affichés"
cas_aller "un modèle déjà masqué" "UPDATE auto_modele SET modele_display = 0 WHERE modele_id = 43641" "1 modèle(s) sur 2"

echo "=== Le contrôle du cache est nécessaire ==="
semer
sans="$(mktemp)"; sed '/PERFORM public.rebuild_vehicle_page_cache/s/PERFORM.*/NULL;/' "$UP" > "$sans"
refus "aller sans reconstruction (le trigger ne retire rien)" "$sans" "4 ligne(s) de cache encore présente(s)"
rm -f "$sans"

echo "=== Refus du retour ==="
cas_retour() { semer; run "$UP" || ko "aller préalable" "$OUT"; q "$2" >/dev/null; refus "$1" "$DOWN" "$3"; }
cas_retour "nom différent" "UPDATE auto_modele SET modele_name = '2 Active Tourer Van (F45)' WHERE modele_id = 39641" "1 modèle(s) reconnu(s)"
cas_retour "marque différente" "UPDATE auto_modele SET modele_marque_id = 33 WHERE modele_id = 43641" "1 modèle(s) reconnu(s)"
cas_retour "motorisation affichée en plus" "UPDATE auto_type SET type_display = '1' WHERE type_id = '62699'" "1 motorisation(s) affichée(s) hors de la liste"
cas_retour "un modèle déjà réaffiché" "UPDATE auto_modele SET modele_display = 1 WHERE modele_id = 39641" "1 modèle(s) sur 2"
cas_retour "cache non reconstruit" "DELETE FROM auto_marque WHERE marque_id = 108" "3 ligne(s) de cache reconstruite(s)"

echo
echo "Résultat : $pass PASS, $fail FAIL"
[[ "$fail" -eq 0 ]]
