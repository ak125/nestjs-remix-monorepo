#!/usr/bin/env bash
# =============================================================================
# Banc de 20261227_gamme_offered_brands_prepared.sql : aller, second passage,
# retour, nouvel aller, sur une base JETABLE sans réseau. Compare aussi la règle
# SQL « en vente » avec backend/src/database/services/vendable.ts (vrai fichier).
#
#   bash scripts/db/test-gamme-offered-brands.sh           # essais
#   MESURE=1 bash scripts/db/test-gamme-offered-brands.sh  # essais + temps
#   MIGRATION_UNDER_TEST=<fichier> …                       # épreuve de mutation
# Requis : docker (image déjà présente), node >= 22.18.
# =============================================================================
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
M="$ROOT/backend/supabase/migrations/20261227_gamme_offered_brands_prepared"
UP="${MIGRATION_UNDER_TEST:-$M.sql}"; DOWN="$M.down.sql"
FIXTURE="$ROOT/scripts/db/gamme-offered-brands-fixture.sql"
IMAGE="${PGIMAGE:-supabase/postgres:17.6.1.164}"
for f in "$UP" "$DOWN" "$FIXTURE"; do [[ -f "$f" ]] || { echo "FATAL: absent: $f"; exit 2; }; done

CT=""; WORK="$(mktemp -d)"
trap '[[ -n "$CT" ]] && docker rm -fv "$CT" >/dev/null 2>&1; rm -rf "$WORK"' EXIT
CT="$(docker run -d --pull never --network none --memory=1g -e POSTGRES_PASSWORD=jetable "$IMAGE")" || exit 2
for _ in $(seq 1 60); do docker exec "$CT" pg_isready -h localhost -U postgres >/dev/null 2>&1 && break; sleep 1; done
P() { docker exec -i -e PGPASSWORD=jetable -e PGOPTIONS='--client-min-messages=warning' "$CT" psql -X -h localhost -U "${U:-postgres}" -d postgres -v ON_ERROR_STOP=1 -q -tA "$@"; }
q() { P -c "$1"; }
fail() { echo "  FAIL  $*"; exit 1; }
eq() { [[ "$1" == "$2" ]] || fail "$3 : obtenu « $1 », attendu « $2 »"; echo "  ok  $3"; }
aller() { P -1 -f - < "$UP" || fail "$1"; echo "  ok  $1"; }
retour() { P -f - < "$DOWN" || fail "$1"; echo "  ok  $1"; }
noms() { q "SELECT coalesce(string_agg(b->>'pm_name' || coalesce('/'||(b->>'pm_logo'),''), ',' ORDER BY o), '[]') FROM gamme_aggregates, jsonb_array_elements(offered_brands) WITH ORDINALITY t(b,o) WHERE ga_pg_id=$1"; }
page() { q "SELECT coalesce((get_gamme_page_data_cached($1)::jsonb)->'offered_brands' #>> '{}', 'absente')"; }
corps() { q "SELECT md5(prosrc)||proacl::text||coalesce(proconfig::text,'') FROM pg_proc WHERE oid='get_gamme_page_data_cached(integer)'::regprocedure"; }

U=supabase_admin P -f - >/dev/null <<<"SELECT 1;" || { echo "FATAL: postgres non prêt"; exit 2; }
echo "PostgreSQL $(q 'SHOW server_version'), collation $(q "SELECT datcollate FROM pg_database WHERE datname='postgres'")"
P -f - < "$FIXTURE" >/dev/null || { echo "FATAL: fixture"; exit 2; }
# Corps d'origine : celui que le fichier de retour rétablit (empreinte de la base réelle).
sed -n '/^CREATE OR REPLACE FUNCTION public.get_gamme_page_data_cached/,/^\$function\$;/p' "$DOWN" | P -f - || exit 2
q "GRANT EXECUTE ON FUNCTION get_gamme_page_data_cached(integer) TO anon, authenticated, service_role"
eq "$(q "SELECT md5(prosrc) FROM pg_proc WHERE oid='get_gamme_page_data_cached(integer)'::regprocedure")" d576e9b9fd198d4d832661b2371aa57d "corps de départ = corps de la base"
AVANT="$(corps)"

temps() { # temps <gamme> <libelle> : 2000 lectures, en ms par lecture
  P -f - <<SQL
DO \$\$ DECLARE t timestamptz; BEGIN
  FOR i IN 1..200 LOOP PERFORM get_gamme_page_data_cached($1)::text; END LOOP;
  t := clock_timestamp();
  FOR i IN 1..2000 LOOP PERFORM get_gamme_page_data_cached($1)::text; END LOOP;
  CREATE TEMP TABLE r AS SELECT round((extract(epoch FROM clock_timestamp()-t)*1000/2000)::numeric, 3) ms;
END \$\$; SELECT '  $2 : '||ms||' ms par lecture' FROM r;
SQL
}
if [[ -n "${MESURE:-}" ]]; then
  # Grosse gamme : 20 860 tarifs, 60 marques, page d'environ 15 ko.
  q "INSERT INTO pieces_marque SELECT 100+i,'MARQUE '||i,'m'||i||'.webp','1' FROM generate_series(1,60) i;
     INSERT INTO pieces SELECT 100000+i,101+i%60,402,'Plaquette de frein',true FROM generate_series(1,20860) i;
     INSERT INTO pieces_price SELECT (100000+i)::text,'0',100000+i,'1',10,'ACTIVE' FROM generate_series(1,20860) i;
     INSERT INTO gamme_aggregates (ga_pg_id) VALUES (402);
     INSERT INTO __gamme_page_cache SELECT 402, jsonb_build_object('page_info','{}'::jsonb,'t',string_agg(md5(i::text),'')), false FROM generate_series(1,470) i;"
  q "ANALYZE"
  temps 402 "avant la migration"
fi

echo "1. Aller et second passage"
aller "aller"
eq "$(page 7)" absente "avant le premier calcul : clé absente"
aller "second passage sans calcul"
eq "$(q "SELECT count(*)||':'||min(schedule) FROM cron.job WHERE jobname='refresh-gamme-offered-brands' AND active")" "1:7-59/15 * * * *" "un seul job"
q "SELECT refresh_gamme_offered_brands()" >/dev/null
[[ -n "${MESURE:-}" ]] && temps 402 "après la migration" && eq "$(q "SELECT jsonb_array_length(offered_brands) FROM gamme_aggregates WHERE ga_pg_id=402")" 60 "60 marques sur la grosse gamme"

echo "2. Règle"
eq "$(noms 7)" "BOSCH/bosch.webp" "huile : le vendeur de boîtiers est absent"
eq "$(noms 20)" "BOSCH/bosch.webp" "égalité : premier nom dans l'ordre des codes"
eq "$(noms 30)" "ATE,VDO/vdo.webp" "VDO une fois avec logo, marque masquée absente"
eq "$(noms 60)" "BOSCH/bosch.webp" "une pièce à plusieurs tarifs compte une fois"
eq "$(q "SELECT offered_brands FROM gamme_aggregates WHERE ga_pg_id=40")" "[]" "rien en vente : liste vide"
eq "$(page 40)" "[]" "liste vide fournie telle quelle"
eq "$(page 50)" absente "gamme sans ligne d'agrégats : clé absente"
eq "$(page 900001)" absente "gamme hors catalogue : toujours NULL"
eq "$(q "SELECT get_gamme_page_data_cached(12345)::jsonb->>'rebuilt'")" true "cache absent : page reconstruite"

echo "3. SQL et vendable.ts"
q "SELECT json_agg(json_build_object('dispo',g.dispo,'etatTarif',g.etat,'venteTtc',g.prix,'pieceAffichee',g.affichee,'sql',a.offered_brands<>'[]') ORDER BY g.pg) FROM t_grille g JOIN gamme_aggregates a ON a.ga_pg_id=g.pg" > "$WORK/grille.json"
cat > "$WORK/compare.mjs" <<'JS'
import { readFileSync } from 'node:fs';
const { estVendable } = await import(process.argv[2]);
const g = JSON.parse(readFileSync(process.argv[3], 'utf8'));
const ko = g.filter(({ sql, ...e }) => estVendable(e) !== sql);
if (ko.length) console.error(JSON.stringify(ko.slice(0, 5)));
console.log(`${g.length}/${g.filter((x) => x.sql).length}/${ko.length}`);
JS
eq "$(node --no-warnings --experimental-strip-types "$WORK/compare.mjs" "$ROOT/backend/src/database/services/vendable.ts" "$WORK/grille.json")" "480/18/0" "480 combinaisons, 18 en vente, 0 écart"

echo "4. Écritures et fraîcheur"
X="SELECT md5(string_agg(ga_pg_id||':'||xmin, ',' ORDER BY ga_pg_id)) FROM gamme_aggregates"
x0="$(q "$X")"; h0="$(q "SELECT computed_at FROM gamme_offered_brands_run")"
eq "$(q "SELECT refresh_gamme_offered_brands()")" 0 "rien n'a changé : 0 ligne écrite"
eq "$(q "$X")" "$x0" "aucune ligne réécrite"
[[ "$(q "SELECT computed_at FROM gamme_offered_brands_run")" != "$h0" ]] || fail "heure du calcul non mise à jour"
q "UPDATE pieces_price SET pri_dispo='0' WHERE pri_piece_id_i IN (1,2,3)"
eq "$(q "SELECT refresh_gamme_offered_brands()")" 1 "stock épuisé : 1 seule ligne écrite"
eq "$(noms 7)" "NRF/nrf.webp" "liste recalculée"
h1="$(q "SELECT computed_at FROM gamme_offered_brands_run")"
q "ALTER TABLE pieces_marque RENAME TO pieces_marque_x"
q "SELECT refresh_gamme_offered_brands()" >/dev/null 2>&1 && fail "calcul en panne accepté"
q "ALTER TABLE pieces_marque_x RENAME TO pieces_marque"
eq "$(noms 7)|$(q "SELECT computed_at FROM gamme_offered_brands_run")" "NRF/nrf.webp|$h1" "calcul en échec : ancienne liste et ancienne heure"
q "UPDATE gamme_offered_brands_run SET computed_at=now()-interval '119 minutes'"
[[ "$(page 7)" != absente ]] || fail "liste de 119 minutes refusée"; echo "  ok  119 minutes : fournie"
q "UPDATE gamme_offered_brands_run SET computed_at=now()-interval '121 minutes'"
eq "$(page 7)" absente "121 minutes : clé absente"
eq "$(q "SELECT get_gamme_page_data_cached(7)::jsonb")" '{"page_info": {"pg_id": 7}}' "le reste de la page est inchangé"

echo "5. Droits"
for r in anon authenticated; do
  q "SET ROLE $r; SELECT refresh_gamme_offered_brands()" >/dev/null 2>&1 && fail "$r peut lancer le calcul"
  q "SET ROLE $r; SELECT * FROM gamme_offered_brands_run" >/dev/null 2>&1 && fail "$r lit l'heure du calcul"
  q "SET ROLE $r; SELECT get_gamme_page_data_cached(7)" >/dev/null || fail "$r ne lit plus la page"
done; echo "  ok  anon et authenticated : page lisible, calcul fermé"

echo "6. Retour et nouvel aller"
aller "passage après calcul"
eq "$(q "SELECT count(*) FROM gamme_aggregates WHERE offered_brands IS NULL")" 0 "listes gardées"
retour "retour"
eq "$(corps)" "$AVANT" "corps, droits et réglages d'origine"
eq "$(q "SELECT (SELECT count(*) FROM cron.job WHERE jobname='refresh-gamme-offered-brands')||'/'||(to_regclass('gamme_offered_brands_run') IS NULL)||'/'||(to_regproc('refresh_gamme_offered_brands') IS NULL)||'/'||(SELECT count(*) FROM information_schema.columns WHERE table_name='gamme_aggregates' AND column_name='offered_brands')")" "0/true/true/0" "job, table, fonction et colonne retirés"
aller "nouvel aller"
q "SELECT cron.unschedule('refresh-gamme-offered-brands'); SELECT cron.schedule('refresh-gamme-offered-brands','0 0 * * *','SELECT 1')" >/dev/null
P -1 -f - < "$UP" >/dev/null 2>&1 && fail "job homonyme écrasé"; echo "  ok  job homonyme différent : refus"
echo "TOUT EST VERT"
