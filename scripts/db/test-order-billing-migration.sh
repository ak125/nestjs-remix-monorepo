#!/usr/bin/env bash
# =============================================================================
# Essai de la migration 20261117_order_billing_capture_invoice.sql
#
# Joue RÉELLEMENT le fichier comme le moteur d'application (une transaction pour
# le fichier entier), deux fois, puis vérifie le COMPORTEMENT en service_role :
#   - facture : conditions, numéro continu, une seule par commande, total exact ;
#   - émissions simultanées : ni doublon ni trou ;
#   - erreur au milieu : aucun numéro perdu, aucune ligne orpheline ;
#   - document émis : UPDATE, DELETE, TRUNCATE et ajout de ligne refusés ;
#   - avoir : même suite, cumul et quantités bornés, solde exact, idempotence,
#     avoirs simultanés ;
#   - droits : rien pour anon ni authenticated, pas d'écriture directe ;
#   - .down.sql : refusé après émission, propre sur une base sans facture.
#
# Environnement : conteneur PostgreSQL jetable, sans réseau. Ne touche JAMAIS une
# base réelle : aucune variable de connexion n'est lue, l'hôte est un conteneur
# créé et détruit ici.
#
# Usage   : bash scripts/db/test-order-billing-migration.sh
# Mutation: MIGRATION_UNDER_TEST=<variante.sql> bash scripts/db/test-order-billing-migration.sh
# Sortie  : 0 si toutes les assertions passent, 1 si une échoue, 2 si fatal.
# =============================================================================
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
MIGS="$ROOT/backend/supabase/migrations"
FIXTURE="$ROOT/scripts/db/order-billing-fixture.sql"
MIGRATION="${MIGRATION_UNDER_TEST:-$MIGS/20261117_order_billing_capture_invoice.sql}"
DOWN="$MIGS/20261117_order_billing_capture_invoice.down.sql"
IMAGE="${PGIMAGE:-postgres:17-alpine}"
CT="order-billing-test-$$"

command -v docker >/dev/null || { echo "FATAL: docker requis"; exit 2; }
for f in "$FIXTURE" "$MIGRATION" "$DOWN"; do
  [[ -f "$f" ]] || { echo "FATAL: fichier absent: $f"; exit 2; }
done

TMP="$(mktemp -d)"
CT_ID=""
cleanup() { if [[ -n "$CT_ID" ]]; then docker rm -fv "$CT_ID" >/dev/null 2>&1 || true; fi; rm -rf "$TMP"; }
trap cleanup EXIT
CT_ID="$(docker run -d --network none --memory 512m --memory-swap 512m --cpus 1 --pids-limit 128 --name "$CT" -e POSTGRES_PASSWORD=test "$IMAGE")" || exit 2
# Prêt = le serveur définitif répond sur TCP (celui de l'initialisation n'écoute
# que la socket Unix).
ready() { docker exec "$CT" pg_isready -h 127.0.0.1 -U postgres -d postgres >/dev/null 2>&1; }
for _ in $(seq 1 60); do ready && break; sleep 1; done
ready || { echo "FATAL: postgres non prêt"; exit 2; }

DB=essai
sql() { docker exec -i "$CT" psql -U postgres -d "$DB" -v ON_ERROR_STOP=1 -v VERBOSITY=verbose -qtA -c "$1" 2>&1; }
# Comme le backend : rôle service_role.
svc() { sql "SET ROLE service_role; $1"; }
migrate() { docker exec -i "$CT" psql -U postgres -d "$DB" -v ON_ERROR_STOP=1 -q -1 -f - < "$1" 2>&1; }

pass=0; fail=0
assert() {
  if [[ "$2" == "$3" ]]; then echo "  PASS  $1 → $3"; pass=$((pass+1))
  else echo "  FAIL  $1 → obtenu '$3', attendu '$2'"; fail=$((fail+1)); fi
}
# refuse <libellé> <SQLSTATE attendu> <requête en service_role>
refuse() {
  local out; out="$(svc "$3")"
  if [[ $? -ne 0 && "$out" == *"ERROR:  $2:"* ]]; then echo "  PASS  $1 → refusé ($2)"; pass=$((pass+1))
  else echo "  FAIL  $1 → attendu $2, sortie '${out:0:200}'"; fail=$((fail+1)); fi
}
# Numéros émis : nombre, plus grand, compteur. Égaux = ni doublon ni trou.
suite() { sql "SELECT count(*) || '/' || count(DISTINCT ind_inv_id) || '/' || max(right(ind_inv_id, 6)::int) || '/' || (SELECT inc_last_number FROM __invoice_number_counter) FROM __invoice_document"; }

echo "── Application, deux fois"
docker exec "$CT" createdb -U postgres "$DB" || exit 2
docker exec -i "$CT" psql -U postgres -d "$DB" -v ON_ERROR_STOP=1 -q -f - < "$FIXTURE" >/dev/null || { echo "FATAL: fixture"; exit 2; }
out="$(migrate "$MIGRATION")"; assert "première application" 0 $?; [[ -n "$out" ]] && echo "$out" | head -5
migrate "$MIGRATION" >/dev/null; assert "rejeu" 0 $?
assert "ligne de remplissage intacte" 1 "$(sql "SELECT count(*) FROM ___xtr_invoice WHERE inv_id = '0'")"
assert "aucune facture créée par la migration" 0 "$(sql "SELECT count(*) FROM __invoice_document")"
svc "INSERT INTO __order_capture_state (ocs_ord_id, ocs_state, ocs_captured_amount_cents, ocs_source)
     SELECT ord_id, 'captured', 14580, 'manual' FROM ___xtr_order WHERE ord_id <> 'EXEMPLE-NON-ENCAISSEE'" >/dev/null
Y="$(sql "SELECT to_char(now() AT TIME ZONE 'Europe/Paris', 'YYYY')")"
F1="F$Y-000001"

echo "── Facture"
refuse "commande impayée" P0001 "SELECT essai.facture('EXEMPLE-IMPAYEE')"
refuse "commande non expédiée" P0001 "SELECT essai.facture('EXEMPLE-NON-EXPEDIEE')"
refuse "encaissement non confirmé" P0001 "SELECT essai.facture('EXEMPLE-NON-ENCAISSEE')"
refuse "avoir sans facture" P0001 "SELECT essai.avoir('$F1', 'cle-sans-facture', 0, 1, 1, -48, -40, -8)"
assert "première facture" "$F1" "$(svc "SELECT essai.facture('EXEMPLE-1001')")"
assert "trois lignes" 3 "$(sql "SELECT count(*) FROM ___xtr_invoice_line WHERE invl_inv_id = '$F1'")"
assert "client repris de la commande" CLIENT-1001 "$(sql "SELECT ind_cst_id FROM __invoice_document WHERE ind_inv_id = '$F1'")"
refuse "seconde facture de la commande" 23505 "SELECT essai.facture('EXEMPLE-1001')"
refuse "total différent des lignes" 22023 "SELECT essai.facture('EXEMPLE-1002', jsonb_build_array(essai.ligne('DF-0001', 1, 48.00, 48.00)))"

echo "── Erreur au milieu : aucun numéro perdu"
# La troisième ligne échoue : le compteur et l'en-tête sont déjà écrits.
sql "ALTER TABLE ___xtr_invoice_line ADD CONSTRAINT panne CHECK (invl_art_ref <> 'PANNE')" >/dev/null
refuse "ligne en erreur" 23514 "SELECT essai.facture('EXEMPLE-1002', jsonb_build_array(essai.ligne('DF-0001', 2, 48.00, 96.00), essai.ligne('PF-0002', 1, 39.90, 39.90), essai.ligne('PANNE', 1, 9.90, 9.90)))"
sql "ALTER TABLE ___xtr_invoice_line DROP CONSTRAINT panne" >/dev/null
assert "rien d'écrit pour la commande en erreur" 0 "$(sql "SELECT count(*) FROM ___xtr_invoice WHERE inv_ord_id = 'EXEMPLE-1002'")"
assert "numéro suivant sans trou" "F$Y-000002" "$(svc "SELECT essai.facture('EXEMPLE-1002')")"

echo "── Émissions simultanées"
# La première garde sa transaction ouverte 2 s : la seconde attend le compteur.
svc "BEGIN; SELECT essai.facture('EXEMPLE-1003'); SELECT pg_sleep(2); COMMIT" > "$TMP/a" & A=$!
sleep 0.7
t0=$(date +%s%N); svc "SELECT essai.facture('EXEMPLE-1004')" > "$TMP/b"; t1=$(date +%s%N); wait "$A"
assert "première des deux" "F$Y-000003" "$(grep -o 'F[0-9-]*' "$TMP/a")"
assert "seconde des deux" "F$Y-000004" "$(cat "$TMP/b")"
assert "la seconde a attendu la première" oui "$([[ $(( (t1 - t0) / 1000000 )) -gt 700 ]] && echo oui || echo non)"
# Première annulée après avoir pris son numéro : la seconde le reprend.
svc "BEGIN; SELECT essai.facture('EXEMPLE-1005'); SELECT pg_sleep(2); ROLLBACK" > "$TMP/a" & A=$!
sleep 0.7; svc "SELECT essai.facture('EXEMPLE-1006')" > "$TMP/b"; wait "$A"
assert "numéro rendu par une transaction annulée" "F$Y-000005" "$(cat "$TMP/b")"
# Même commande deux fois en même temps, puis vingt commandes à la fois.
svc "BEGIN; SELECT essai.facture('EXEMPLE-1007'); SELECT pg_sleep(1); COMMIT" > "$TMP/a" & A=$!
sleep 0.4; svc "SELECT essai.facture('EXEMPLE-1007')" > "$TMP/b"; wait "$A"
assert "même commande : une seule facture" 1 "$(sql "SELECT count(*) FROM __invoice_document WHERE ind_ord_id = 'EXEMPLE-1007'")"
assert "même commande : la seconde est refusée" 1 "$(grep -c '23505' "$TMP/b")"
# La 1010 ouvre sa transaction la première et prend son numéro la dernière.
svc "BEGIN; SELECT now(); SELECT pg_sleep(3); SELECT essai.facture('EXEMPLE-1010'); COMMIT" >/dev/null & pids=($!)
sleep 0.4; for n in $(seq 1011 1029); do svc "SELECT essai.facture('EXEMPLE-$n')" >/dev/null & pids+=($!); done
wait "${pids[@]}"
assert "vingt de plus : ni doublon ni trou" "26/26/26/26" "$(suite)"
assert "transaction ouverte la première, numéro pris le dernier" "F$Y-000026" "$(sql "SELECT ind_inv_id FROM __invoice_document WHERE ind_ord_id = 'EXEMPLE-1010'")"
assert "dates dans l'ordre des numéros" 0 "$(sql "SELECT count(*) FROM (SELECT ind_created_at AS d, lag(ind_created_at) OVER (ORDER BY ind_inv_id) AS avant FROM __invoice_document) t WHERE d < avant")"

echo "── Document émis : intangible"
refuse "facture modifiée" 23001 "UPDATE ___xtr_invoice SET inv_total_ttc = '1.00' WHERE inv_id = '$F1'"
refuse "facture effacée" 23001 "DELETE FROM ___xtr_invoice WHERE inv_id = '$F1'"
refuse "facture renumérotée" 23001 "UPDATE ___xtr_invoice SET inv_id = 'x' WHERE inv_id = '$F1'"
refuse "ligne modifiée" 23001 "UPDATE ___xtr_invoice_line SET invl_art_quantity = '9' WHERE invl_inv_id = '$F1'"
refuse "ligne effacée" 23001 "DELETE FROM ___xtr_invoice_line WHERE invl_inv_id = '$F1'"
refuse "ligne ajoutée" 23001 "INSERT INTO ___xtr_invoice_line (invl_id, invl_inv_id) VALUES ('x', '$F1')"
refuse "ligne ajoutée à la dernière facture" 23001 "INSERT INTO ___xtr_invoice_line (invl_id, invl_inv_id) VALUES ('x', 'F$Y-000026')"
refuse "ligne déplacée vers une facture" 23001 "WITH l AS (INSERT INTO ___xtr_invoice_line (invl_id, invl_inv_id) VALUES ('hors', 'BROUILLON') RETURNING 1) SELECT 1 FROM l; UPDATE ___xtr_invoice_line SET invl_inv_id = '$F1' WHERE invl_id = 'hors'"
refuse "facture écrite à la main" 23001 "INSERT INTO ___xtr_invoice (inv_id) VALUES ('F$Y-000099')"
refuse "ligne de remplissage renommée en facture" 23001 "UPDATE ___xtr_invoice SET inv_id = 'F$Y-000099' WHERE inv_id = '0'"
refuse "vidage des factures" 23001 "TRUNCATE ___xtr_invoice"
refuse "vidage des lignes" 23001 "TRUNCATE ___xtr_invoice_line"
for op in "UPDATE __invoice_document SET ind_snapshot = '{}'" "DELETE FROM __invoice_document" "TRUNCATE __invoice_document" "UPDATE __invoice_number_counter SET inc_last_number = 1" "DELETE FROM __invoice_number_counter"; do
  refuse "service_role : ${op%% SET*}" 42501 "$op"
  case "$op" in *counter*) ;; *)
    out="$(sql "$op")"; assert "propriétaire : ${op%% SET*} refusé" 1 "$(grep -c '23001' <<<"$out")" ;;
  esac
done
assert "la ligne de remplissage reste modifiable" 0 "$(svc "UPDATE ___xtr_invoice SET inv_info = 'x' WHERE inv_id = '0'" >/dev/null; echo $?)"

echo "── Avoir"
refuse "cumul supérieur à la facture" P0001 "SELECT essai.avoir('$F1', 'cle-trop-0001', 0, 1, 2, -200, -166.67, -33.33)"
refuse "quantité supérieure" P0001 "SELECT essai.avoir('$F1', 'cle-trop-0002', 0, 2, 2, -39.90, -33.25, -6.65)"
refuse "ligne inconnue" P0001 "SELECT essai.avoir('$F1', 'cle-trop-0003', 0, 9, 1, -39.90, -33.25, -6.65)"
refuse "montant positif" 23514 "SELECT essai.avoir('$F1', 'cle-positif-1', 0, 2, 1, 0.00, 0.00, 0.00)"
refuse "clé d'idempotence absente" 23514 "SELECT essai.avoir('$F1', NULL, 0, 2, 1, -39.90, -33.25, -6.65)"
assert "refus sans numéro perdu" "26/26/26/26" "$(suite)"
AV="$(svc "SELECT essai.avoir('$F1', 'cle-avoir-0001', 0, 2, 1, -39.90, -33.25, -6.65)")"
assert "avoir dans la suite des factures" "F$Y-000027" "$AV"
assert "montants négatifs" "-3990/-3325/-665/$F1" "$(sql "SELECT ind_total_ttc_cents || '/' || ind_total_ht_cents || '/' || ind_tva_cents || '/' || ind_origin_inv_id FROM __invoice_document WHERE ind_inv_id = '$AV'")"
assert "même demande : même avoir" "$AV" "$(svc "SELECT essai.avoir('$F1', 'cle-avoir-0001', 0, 2, 1, -39.90, -33.25, -6.65)")"
refuse "même clé, autre motif" 23505 "SELECT essai.avoir('$F1', 'cle-avoir-0001', 0, 2, 1, -39.90, -33.25, -6.65, 'autre')"
refuse "ligne déjà créditée" P0001 "SELECT essai.avoir('$F1', 'cle-avoir-0002', 1, 2, 1, -39.90, -33.25, -6.65)"
refuse "avoir calculé sur un état périmé" NB409 "SELECT essai.avoir('$F1', 'cle-avoir-0003', 0, 1, 1, -48, -40, -8)"
refuse "avoir sur un avoir" P0001 "SELECT essai.avoir('$AV', 'cle-avoir-0004', 0, 1, 1, -1, -0.83, -0.17)"
refuse "avoir modifié" 23001 "UPDATE ___xtr_invoice SET inv_total_ttc = '0' WHERE inv_id = '$AV'"
# Deux avoirs simultanés, calculés sur le même état : un seul passe.
svc "BEGIN; SELECT essai.avoir('$F1', 'cle-avoir-0005', 1, 1, 1, -48, -40, -8); SELECT pg_sleep(1.5); COMMIT" > "$TMP/a" & A=$!
sleep 0.5; svc "SELECT essai.avoir('$F1', 'cle-avoir-0006', 1, 1, 1, -48, -40, -8)" > "$TMP/b"; wait "$A"
assert "avoirs simultanés : le second est à recalculer" 1 "$(grep -c 'NB409' "$TMP/b")"
assert "avoirs simultanés : suite intacte" "28/28/28/28" "$(suite)"
svc "SELECT essai.avoir('$F1', 'cle-avoir-0007', 2, 1, 1, -48, -40, -8)" >/dev/null
refuse "dernier avoir qui ne solde pas le HT" P0001 "SELECT essai.avoir('$F1', 'cle-avoir-0008', 3, 3, 1, -9.90, -8.24, -1.66)"
svc "SELECT essai.avoir('$F1', 'cle-avoir-0009', 3, 3, 1, -9.90, -8.25, -1.65)" >/dev/null
assert "facture soldée au centime" "0/0/0" "$(sql "SELECT sum(ind_total_ttc_cents) || '/' || sum(ind_total_ht_cents) || '/' || sum(ind_tva_cents) FROM __invoice_document WHERE '$F1' IN (ind_inv_id, ind_origin_inv_id)")"
assert "facture d'origine inchangée" "145.80/121.50/24.30" "$(sql "SELECT inv_total_ttc || '/' || inv_total_ht || '/' || inv_tva FROM ___xtr_invoice WHERE inv_id = '$F1'")"

echo "── Droits"
for r in anon authenticated; do
  assert "$r : fonctions exécutables" 0 "$(sql "SELECT count(*) FROM pg_proc p WHERE pronamespace = 'public'::regnamespace AND has_function_privilege('$r', p.oid, 'EXECUTE')")"
  assert "$r : tables lisibles ou modifiables" 0 "$(sql "SELECT count(*) FROM pg_class c WHERE relname IN ('__invoice_document', '__invoice_number_counter', '__order_capture_state', '__order_payment_adjustment') AND has_table_privilege('$r', c.oid, 'SELECT, INSERT, UPDATE, DELETE, TRUNCATE')")"
done
refuse "service_role : écriture interne" 42501 "SELECT write_billing_document('invoice', NULL, 'x', 'x', '{}', '[]', '{}')"
assert "RLS active sur les 4 tables" 4 "$(sql "SELECT count(*) FROM pg_class WHERE relrowsecurity AND relname IN ('__invoice_document', '__invoice_number_counter', '__order_capture_state', '__order_payment_adjustment')")"

echo "── Retour arrière"
out="$(migrate "$DOWN")"; assert "refusé après émission" "3" "$?"
assert "documents toujours là" "30/30/30/30" "$(suite)"
DB=vierge
docker exec "$CT" createdb -U postgres "$DB" || exit 2
# Les rôles existent déjà dans ce serveur : seule leur création est sautée.
grep -v '^CREATE ROLE' "$FIXTURE" | docker exec -i "$CT" psql -U postgres -d "$DB" -v ON_ERROR_STOP=1 -q -f - >/dev/null || { echo "FATAL: fixture ($DB)"; exit 2; }
objets() { sql "SELECT string_agg(o, ',' ORDER BY o) FROM (SELECT relname::text AS o FROM pg_class WHERE relnamespace = 'public'::regnamespace UNION ALL SELECT proname::text FROM pg_proc WHERE pronamespace = 'public'::regnamespace UNION ALL SELECT tgname::text FROM pg_trigger) t"; }
avant="$(objets)"
migrate "$MIGRATION" >/dev/null; migrate "$DOWN" >/dev/null; assert "sur une base sans facture" 0 $?
assert "schéma rendu à l'identique" "$avant" "$(objets)"

echo
echo "RESULTAT : $pass PASS, $fail FAIL"
[[ "$fail" -eq 0 ]]
