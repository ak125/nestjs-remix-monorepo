#!/usr/bin/env bash
# =============================================================================
# Banc de 20261228_search_cheapest_pieces.sql : aller, second passage, retour,
# nouvel aller et règles de la fonction, sur une base JETABLE sans réseau.
#
#   bash scripts/db/test-search-cheapest-pieces.sh           # essais
#   MESURE=1 bash scripts/db/test-search-cheapest-pieces.sh  # essais + plans
#   MIGRATION_UNDER_TEST=<fichier> …                         # épreuve de mutation
# Requis : docker (image déjà présente).
# =============================================================================
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
M="$ROOT/backend/supabase/migrations/20261228_search_cheapest_pieces"
UP="${MIGRATION_UNDER_TEST:-$M.sql}"; DOWN="$M.down.sql"
IMAGE="${PGIMAGE:-supabase/postgres:17.6.1.164}"
for f in "$UP" "$DOWN"; do [[ -f "$f" ]] || { echo "FATAL: absent: $f"; exit 2; }; done

CT=""
trap '[[ -n "$CT" ]] && docker rm -fv "$CT" >/dev/null 2>&1' EXIT
CT="$(docker run -d --pull never --network none --memory=2g -e POSTGRES_PASSWORD=jetable "$IMAGE")" || exit 2
for _ in $(seq 1 60); do docker exec "$CT" pg_isready -h localhost -U postgres >/dev/null 2>&1 && break; sleep 1; done
P() { docker exec -i -e PGPASSWORD=jetable -e PGOPTIONS='--client-min-messages=warning' "$CT" psql -X -h localhost -U "${U:-postgres}" -d postgres -v ON_ERROR_STOP=1 -q -tA "$@"; }
q() { P -c "$1"; }
fail() { echo "  FAIL  $*"; exit 1; }
eq() { [[ "$1" == "$2" ]] || fail "$3 : obtenu « $1 », attendu « $2 »"; echo "  ok  $3"; }
aller() { P -1 -f - < "$UP" || fail "$1"; echo "  ok  $1"; }
retour() { P -1 -f - < "$DOWN" || fail "$1"; echo "  ok  $1"; }
# f <expression sur les lignes, numérotées par n> <arguments de la fonction>
f() { q "SELECT $1 FROM (SELECT s.*, row_number() OVER () n FROM get_search_cheapest_pieces($2) s) s"; }
IDS="coalesce(string_agg(piece_id::text, ',' ORDER BY n), '')"
PARTS="(SELECT string_agg(g||':'||c, ',' ORDER BY g) FROM (SELECT piece_pg_id g, count(*) c FROM get_search_cheapest_pieces(%s) GROUP BY 1) t)"
parts() { q "SELECT $(printf "$PARTS" "$1")"; }

U=supabase_admin P -f - >/dev/null <<<"SELECT 1;" || { echo "FATAL: postgres non prêt"; exit 2; }
echo "PostgreSQL $(q 'SHOW server_version')"
P -f - <<'SQL' || { echo "FATAL: données"; exit 2; }
-- Types relevés sur la base réelle le 25/12/2026. Index : mêmes noms, colonnes utiles.
CREATE TABLE pieces (piece_id integer PRIMARY KEY, piece_ref text NOT NULL, piece_pg_id integer NOT NULL,
  piece_pm_id smallint NOT NULL, piece_qty_sale smallint NOT NULL DEFAULT 1, piece_display boolean NOT NULL DEFAULT true);
CREATE TABLE pieces_price (pri_piece_id text NOT NULL, pri_type text NOT NULL, pri_piece_id_i integer, pri_pm_id text,
  pri_dispo text, pri_vente_ttc_n numeric, pri_consigne_ttc_n numeric,
  pricing_state text NOT NULL DEFAULT 'ACTIVE', PRIMARY KEY (pri_piece_id, pri_type));
CREATE INDEX idx_pieces_pg_status_active ON pieces (piece_pg_id) WHERE piece_display;
CREATE INDEX idx_pieces_price_piece_id_i ON pieces_price (pri_piece_id_i);
ALTER TABLE pieces ENABLE ROW LEVEL SECURITY; ALTER TABLE pieces_price ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON pieces, pieces_price FROM anon, authenticated;
GRANT SELECT ON pieces, pieces_price TO service_role;

-- 10 : énorme, la moins chère en dernier. 11 : 31 pièces chères. 12 : vide. 21 à 26 : 50 pièces. 31 à 33 : une pièce.
INSERT INTO pieces SELECT 10000+i, 'E'||i, 10, 1 FROM generate_series(1,600) i;
INSERT INTO pieces SELECT 11000+i, 'P'||i, 11, 1 FROM generate_series(1,31) i;
INSERT INTO pieces SELECT g*1000+i, 'G'||g||'-'||i, g, 1 FROM generate_series(21,26) g, generate_series(1,50) i;
INSERT INTO pieces SELECT g*1000+1, 'G'||g, g, 1 FROM generate_series(31,33) g;
INSERT INTO pieces_price SELECT piece_id::text, '0', piece_id, '1', '1',
  CASE piece_pg_id WHEN 10 THEN 10700 WHEN 11 THEN 12000 ELSE piece_pg_id*1000+100 END - piece_id, 0 FROM pieces;
-- 13 : une règle par pièce.
INSERT INTO pieces SELECT i, 'R'||i, 13, 7, 2, i <> 3007 FROM unnest(ARRAY[3013,3001,3002,3003,3004,3005,3006,3007,3008,3009,3010,3011,3012,3014,3015,3016,3017,3018]) i;
INSERT INTO pieces_price (pri_piece_id, pri_type, pri_piece_id_i, pri_pm_id, pri_dispo, pri_vente_ttc_n, pri_consigne_ttc_n)
SELECT i::text, t, i, pm, d, v, c FROM (VALUES
  (3001,'0','7','1',5,2.5), (3002,'0','7','1',0,0), (3004,'0','8','1',1,0), (3005,'0','7','2',1,0), (3006,'0','7','0',1,0),
  (3007,'0','7','1',1,0), (3008,'0','7','1',3,0), (3008,'1','7','1',9,0), (3009,'0','7','1',8,0), (3009,'1','7','2',2,0),
  (3010,'0','7','1',7,0), (3010,'1','7','1',0,0), (3011,'0','7','1',NULL,0), (3013,'0','7','1',6,0), (3012,'0','7','1',6,NULL),
  (3014,'0','7','1',10,0), (3014,'1','8','1',1,0), (3015,'0','7',NULL,1,0), (3016,'9','7','1',4,0), (3016,'10','7','1',11,0),
  (3017,'0','7','1',8,0), (3017,'1','7','1',9,0), (3018,'0','7','1',8,0), (3018,' 1 ','7','1',9,0)
) v(i,t,pm,d,v,c);
UPDATE pieces_price SET pricing_state = 'FROZEN' WHERE pri_piece_id = '3017' AND pri_type = '1';
SQL

echo "1. Aller, second passage, retour, nouvel aller"
aller "aller"; aller "second passage"
retour "retour"
eq "$(q "SELECT to_regprocedure('get_search_cheapest_pieces(integer[],integer)') IS NULL")" t "fonction retirée"
retour "second retour"; aller "nouvel aller"

echo "2. Droits"
eq "$(q "SELECT provolatile::text||'/'||prosecdef||'/'||proconfig::text FROM pg_proc WHERE oid='get_search_cheapest_pieces(integer[],integer)'::regprocedure")" 's/false/{"search_path=\"\""}' "STABLE, INVOKER, search_path vide"
eq "$(q "SELECT string_agg(r||'='||has_function_privilege(r,'get_search_cheapest_pieces(integer[],integer)','EXECUTE'), ' ' ORDER BY r) FROM unnest(ARRAY['anon','authenticated','service_role']) r")" "anon=false authenticated=false service_role=true" "seul service_role exécute"
eq "$(q "SET ROLE service_role; SELECT count(*) FROM get_search_cheapest_pieces(ARRAY[10],5)")" 5 "service_role lit"

echo "3. Pièces vendables et ligne de prix"
eq "$(f "$IDS" "ARRAY[13]")" "3001,3012,3013,3010,3017,3008,3018,3016" "prix nul ou absent, pièce masquée, tarif du panier hors dispo 1 ou d'une autre marque écartés ; égalité par piece_id"
eq "$(f "string_agg(pri_vente_ttc_n::text, ',' ORDER BY n)" "ARRAY[13]")" "5,6,6,7,8,9,9,11" "plusieurs lignes : le tarif du panier, pri_type le plus élevé en nombre, jamais un tarif gelé"
eq "$(f "string_agg(concat_ws('/', piece_id, piece_ref, piece_pg_id, piece_pm_id, piece_qty_sale, pri_vente_ttc_n, pri_consigne_ttc_n), ',')" "ARRAY[13],1")" "3001/R3001/13/7/2/5/2.5" "champs rendus"

echo "4. Répartition des places"
DIX="ARRAY[11,10,12,13,21,22,23,24,25,26]"
eq "$(parts "$DIX")" "10:24,11:24,13:8,21:24,22:24,23:24,24:24,25:24,26:24" "dix gammes : places de la vide et de la petite rendues aux autres"
eq "$(parts "ARRAY[10,11,12]")" "10:169,11:31" "31 pièces et vide : le reste à la grosse"
eq "$(f "string_agg(piece_pg_id::text, ',' ORDER BY n) FILTER (WHERE n <= 18)" "$DIX")" "11,10,13,21,22,23,24,25,26,11,10,13,21,22,23,24,25,26" "rang de prix, puis ordre reçu des gammes"
eq "$(f "string_agg(piece_id::text, ',' ORDER BY n) FILTER (WHERE n <= 3)" "ARRAY[10]")" "10600,10599,10598" "la moins chère, écrite en dernier, sort en premier"
eq "$(f "count(*)||'/'||count(DISTINCT piece_id)||'/'||max(pri_vente_ttc_n)" "ARRAY[10]")" "200/200/299" "une gamme : les 200 moins chères, sans doublon"
eq "$(f "count(DISTINCT piece_id)||'/'||count(*)" "$DIX")" "200/200" "dix gammes : 200 pièces sans doublon"

echo "5. Entrées bornées"
eq "$(q "SELECT concat_ws(',', $(for l in NULL 1000 201 5 0 -5; do printf "(SELECT count(*) FROM get_search_cheapest_pieces(ARRAY[10,21,22,23,24], %s))," "$l"; done | sed 's/,$//'))")" "200,200,200,5,0,0" "places : 200 au plus, jamais négatif"
eq "$(f "$IDS" "ARRAY[11,11,10,11],4")" "11031,10600,11030,10599" "gamme en double comptée une fois"
eq "$(f "$IDS" "ARRAY[999999,NULL,11],2")" "11031,11030" "gamme inconnue ou NULL ignorée"
eq "$(f "count(*)" "ARRAY[]::integer[]")|$(f "count(*)" "NULL")" "0|0" "liste vide ou NULL"
eq "$(parts "ARRAY[901,902,903,904,905,906,907,908,909,11,10]")" "11:31" "dix gammes lues au plus"
GAMMES_LUES="(SELECT string_agg(DISTINCT piece_pg_id::text, ',') FROM get_search_cheapest_pieces(%s))"
lues() { q "SELECT $(printf "$GAMMES_LUES" "$1")"; }
eq "$(lues "ARRAY[[10,11,13,21,22,23],[24,25,26,31,32,33]]")" "10,11,13,21,22,23,24,25,26,31" "tableau 2 x 6 : les dix premières gammes"
eq "$(lues "'[0:10]={10,11,13,21,22,23,24,25,26,31,32}'::integer[]")" "10,11,13,21,22,23,24,25,26,31" "tableau indexé de 0 à 10 : les dix premières gammes"

if [[ -n "${MESURE:-}" ]]; then
  echo "6. Volume : pièces vendables du relevé massdoc du 25/12/2026, 476 000 pièces au total"
  P -f - <<'SQL' || fail "volume"
SELECT setseed(0.42);
CREATE TEMP TABLE v(g int, n int, mini numeric);
INSERT INTO v VALUES (73,208,22.30),(70,6922,3.62),(78,15176,24.02),(82,20476,9.94),(83,11018,5.86),(123,1982,17.56),(124,7869,7.68),(258,3859,20.75),(387,31,107.26),(402,19832,5.82),(7,4066,3.10);
-- Un quart de pièces affichées en plus sans prix disponible, et le reste du catalogue sur 3 000 gammes.
CREATE TEMP TABLE lot AS SELECT row_number() OVER (ORDER BY random()) + 100000 AS id, g, k, n, mini FROM (
  SELECT g, k, n, mini FROM v, generate_series(1, n + n/4) k
  UNION ALL SELECT 5000 + (k % 3000), 2, 1, 5 FROM generate_series(1, 362000) k) x;
INSERT INTO pieces SELECT id, 'REF'||id, g, 1 + id % 60, 1, true FROM lot ORDER BY id;
INSERT INTO pieces_price SELECT id::text, '0', id, (1 + id % 60)::text, CASE WHEN k <= n THEN '1' ELSE '0' END,
  CASE WHEN k = 1 THEN mini ELSE round((mini + 0.01 + random()*150)::numeric, 2) END, 0 FROM lot ORDER BY random();
SQL
  q "ANALYZE pieces" ; q "ANALYZE pieces_price"
  FREIN="ARRAY[70,73,78,82,83,123,124,258,387,402]"
  echo "  pièces $(q "SELECT count(*) FROM pieces"), vendables sur les dix gammes $(q "SELECT count(*) FROM pieces p JOIN pieces_price ON pri_piece_id_i=piece_id AND pri_dispo='1' WHERE piece_pg_id = ANY($FREIN)")"
  eq "$(parts "$FREIN")" "70:20,73:20,78:20,82:20,83:20,123:20,124:20,258:20,387:20,402:20" "frein : vingt places par gamme"
  eq "$(f "string_agg(piece_pg_id||'='||pri_vente_ttc_n, ' ' ORDER BY n) FILTER (WHERE n <= 10)" "$FREIN")" "70=3.62 73=22.30 78=24.02 82=9.94 83=5.86 123=17.56 124=7.68 258=20.75 387=107.26 402=5.82" "frein : la moins chère de chaque gamme en tête"
  for cas in "dix gammes|$FREIN" "plaquette de frein|ARRAY[402]" "filtre à huile|ARRAY[7]"; do
    echo "--- ${cas%%|*} : durée de 7 appels (ms), puis plan"
    U=supabase_admin P -f - 2>&1 <<SQL
\timing on
\o /dev/null
$(for _ in 1 2 3 4 5 6 7; do echo "SELECT * FROM get_search_cheapest_pieces(${cas##*|});"; done)
\timing off
LOAD 'auto_explain';
SET auto_explain.log_min_duration = 0; SET auto_explain.log_analyze = on; SET auto_explain.log_buffers = on;
SET auto_explain.log_nested_statements = on; SET auto_explain.log_level = 'notice'; SET client_min_messages = notice;
SELECT * FROM get_search_cheapest_pieces(${cas##*|});
SQL
  done
  [[ -n "${EXPORT:-}" ]] && q "SELECT json_agg(s) FROM get_search_cheapest_pieces($FREIN) s" > "$EXPORT"
fi
echo "Tous les essais passent."
