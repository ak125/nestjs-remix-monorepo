#!/usr/bin/env bash
# =============================================================================
# Test de rejeu de 20261129_customer_cart_reminder_optout.sql (+ son .down.sql),
# mandat GC, complément 3 (refus des rappels de panier dans les Paramètres).
#
# Prouve, sur la VRAIE migration du dépôt :
#   1. Additif : cst_cart_reminder_optout_at existe, timestamptz, nullable,
#      sans DEFAULT ; les colonnes historiques et le consentement marketing
#      sont intacts (empreinte md5 avant/après).
#   2. Reprise : chaque client désinscrit par le lien du mail reçoit la plus
#      ancienne date de désinscription ; une désinscription sans date reçoit
#      une date ; un client sans refus reste NULL ; aucune ligne de
#      __abandoned_cart_emails n'est modifiée ni supprimée.
#   3. Rejeu idempotent : second passage sans effet (dates inchangées).
#   4. Pré-condition : refuse une colonne déjà présente sous un autre type et
#      l'absence de la table des relances.
#   5. Down : retire la colonne, rend la table à sa forme d'avant (forme et
#      empreinte des lignes), puis la migration se rejoue.
#
# Fixture : tables réduites aux colonnes lues par la migration (forme des
# migrations 20260325_abandoned_cart_emails et 20261019_customer_marketing_consent,
# types de packages/database-types), données synthétiques.
#
# Environnement : conteneur PostgreSQL jetable, sans réseau ni écoute TCP,
# données sur tmpfs (--rm). Ne lit aucune variable de connexion Supabase, ne
# touche aucune base.
#
# Usage : bash scripts/db/test-customer-cart-reminder-optout.sh
# Sortie : 0 si toutes les assertions passent ; 1 assertion fausse ; 2 environnement.
#
# Test de mutation (le test doit ÉCHOUER sur une migration affaiblie) :
#   sed 's/min(unsubscribed_at)/max(unsubscribed_at)/' \
#     backend/supabase/migrations/20261129_customer_cart_reminder_optout.sql > /tmp/mut.sql
#   MIGRATION_UNDER_TEST=/tmp/mut.sql bash scripts/db/test-customer-cart-reminder-optout.sh
# =============================================================================
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
MIG="backend/supabase/migrations"
DOWN="$MIG/20261129_customer_cart_reminder_optout.down.sql"
MIGRATION="${MIGRATION_UNDER_TEST:-$ROOT/$MIG/20261129_customer_cart_reminder_optout.sql}"
IMAGE="${PGIMAGE:-postgres:17-alpine}"

command -v docker >/dev/null || { echo "FATAL: docker requis"; exit 2; }
for f in "$ROOT/$DOWN" "$MIGRATION"; do
  [[ -f "$f" ]] || { echo "FATAL: fichier absent: $f"; exit 2; }
done
MIGRATION="$(cd "$(dirname "$MIGRATION")" && pwd)/$(basename "$MIGRATION")"

echo "Image : $IMAGE"
echo "Migration : $MIGRATION"
exec timeout 300 docker run --rm -i --network none --user postgres \
  --tmpfs /tmp:rw,size=256m \
  -v "$ROOT":/repo:ro -v "$MIGRATION":/t/migration.sql:ro \
  -e DOWN="/repo/$DOWN" \
  "$IMAGE" bash -s <<'INNER'
set -uo pipefail
fail() { echo "  FAIL  $*"; exit 1; }
export PGDATA=/tmp/pgdata
initdb -D "$PGDATA" -U postgres --auth=trust --no-locale -E UTF8 >/tmp/initdb.log 2>&1 \
  || { cat /tmp/initdb.log; echo "FATAL: initdb"; exit 2; }
pg_ctl -D "$PGDATA" -w -o "-c listen_addresses=''" -l /tmp/pg.log start >/dev/null \
  || { echo "FATAL: postgres non démarré"; exit 2; }
export PGOPTIONS='--client-min-messages=warning'
P() { psql -X -q -tA -o /dev/null -U postgres -d postgres -v ON_ERROR_STOP=1 "$@"; }
q() { psql -X -q -U postgres -d postgres -v ON_ERROR_STOP=1 -tA -c "$1"; }
apply() { # apply <fichier> <libelle> — transaction unique, comme le runner
  P -1 -f "$1" || fail "$2 en échec"
  echo "  ok  $2"
}
eq() { [[ "$1" == "$2" ]] || fail "$3 : obtenu « $1 », attendu « $2 »"; echo "  ok  $3"; }
refused() { # refused <fichier> <motif attendu> <libelle>
  local out
  if out=$(psql -X -q -U postgres -d postgres -v ON_ERROR_STOP=1 -1 -f "$1" 2>&1); then fail "accepté à tort : $3"; fi
  [[ "$out" == *"$2"* ]] || fail "$3 : erreur inattendue : $out"
  echo "  ok  refusé : $3"
}

FIXTURE="
CREATE TABLE public.___xtr_customer (
  cst_id text PRIMARY KEY,
  cst_mail text,
  cst_fname text,
  cst_marketing_consent_at timestamptz NULL,
  cst_marketing_consent_source text NULL
);
CREATE TABLE public.__abandoned_cart_emails (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  cst_id integer NOT NULL,
  status text NOT NULL DEFAULT 'detected',
  unsubscribed_at timestamptz,
  updated_at timestamptz DEFAULT now()
);
INSERT INTO public.___xtr_customer (cst_id, cst_mail, cst_fname, cst_marketing_consent_at, cst_marketing_consent_source) VALUES
  ('101', 'a@example.invalid', 'A', NULL, NULL),
  ('102', 'b@example.invalid', 'B', '2026-10-20T10:00:00Z', 'register'),
  ('103', 'c@example.invalid', 'C', NULL, NULL),
  ('104', 'd@example.invalid', 'D', NULL, NULL),
  ('usr_1_x', 'e@example.invalid', 'E', NULL, NULL);
INSERT INTO public.__abandoned_cart_emails (cst_id, status, unsubscribed_at) VALUES
  (101, 'unsubscribed', '2026-11-02T08:00:00Z'),
  (101, 'unsubscribed', '2026-11-01T08:00:00Z'),
  (101, 'detected',     NULL),
  (102, 'unsubscribed', '2026-11-05T09:30:00Z'),
  (103, 'emailing',     NULL),
  (104, 'unsubscribed', NULL),
  (999, 'unsubscribed', '2026-11-03T00:00:00Z');
"
SHAPE="SELECT md5(string_agg(column_name||':'||data_type||':'||is_nullable||':'||coalesce(column_default,''), ',' ORDER BY ordinal_position)) FROM information_schema.columns WHERE table_schema='public' AND table_name='___xtr_customer'"
FP_CST="SELECT md5(string_agg(concat_ws('|',cst_id,cst_mail,cst_fname,cst_marketing_consent_at,cst_marketing_consent_source), ';' ORDER BY cst_id)) FROM ___xtr_customer"
FP_ACE="SELECT md5(string_agg(concat_ws('|',id,cst_id,status,unsubscribed_at,updated_at), ';' ORDER BY id)) FROM __abandoned_cart_emails"
OPT() { q "SELECT coalesce(to_char(cst_cart_reminder_optout_at AT TIME ZONE 'UTC', 'YYYY-MM-DD\"T\"HH24:MI:SS'), 'NULL') FROM ___xtr_customer WHERE cst_id = '$1'"; }

echo "PostgreSQL : $(q 'SHOW server_version')"
echo
q "$FIXTURE" >/dev/null || { echo "FATAL: fixture"; exit 2; }
shape0=$(q "$SHAPE"); fp_cst0=$(q "$FP_CST"); fp_ace0=$(q "$FP_ACE")

echo "Application"
apply /t/migration.sql "1er passage"
opt104=$(OPT 104)
apply /t/migration.sql "2e passage (idempotence)"

echo
echo "1. Additif"
eq "$(q "SELECT data_type||':'||is_nullable||':'||coalesce(column_default,'-') FROM information_schema.columns WHERE table_name='___xtr_customer' AND column_name='cst_cart_reminder_optout_at'")" "timestamp with time zone:YES:-" "colonne timestamptz, nullable, sans défaut"
eq "$(q "$FP_CST")" "$fp_cst0" "colonnes historiques et consentement marketing intacts"
eq "$(q "$FP_ACE")" "$fp_ace0" "__abandoned_cart_emails intacte (rien modifié ni supprimé)"
eq "$(q "SELECT count(*) FROM __abandoned_cart_emails")" "7" "aucune ligne de relance supprimée"
eq "$(q "SELECT count(*) FROM pg_description d JOIN pg_attribute a ON a.attrelid=d.objoid AND a.attnum=d.objsubid WHERE a.attname='cst_cart_reminder_optout_at' AND d.description LIKE '%NULL = le client reçoit les rappels%'")" "1" "commentaire de colonne posé"

echo
echo "2. Reprise des refus donnés par le lien"
eq "$(OPT 101)" "2026-11-01T08:00:00" "plusieurs désinscriptions : la plus ancienne"
eq "$(OPT 102)" "2026-11-05T09:30:00" "client consentant désinscrit : refus repris, consentement inchangé"
eq "$(q "SELECT cst_marketing_consent_source FROM ___xtr_customer WHERE cst_id='102'")" "register" "consentement du client 102 intact"
eq "$(OPT 103)" "NULL" "relance en cours sans refus : NULL"
[[ "$opt104" != "NULL" ]] || fail "désinscription sans date : refus perdu"
echo "  ok  désinscription sans date : refus repris avec une date"
eq "$(OPT 'usr_1_x')" "NULL" "client sans relance : NULL"
eq "$(q "SELECT count(*) FROM ___xtr_customer WHERE cst_cart_reminder_optout_at IS NOT NULL")" "3" "3 refus repris, pas plus (le cst_id 999 sans fiche est ignoré)"

echo
echo "3. Rejeu"
eq "$(OPT 104)" "$opt104" "2e passage : la date reprise n'est pas réécrite"
q "UPDATE ___xtr_customer SET cst_cart_reminder_optout_at = '2026-11-29T20:00:00Z' WHERE cst_id='103'" >/dev/null
q "UPDATE ___xtr_customer SET cst_cart_reminder_optout_at = NULL WHERE cst_id='101'" >/dev/null
apply /t/migration.sql "3e passage après un refus et un retour posés par l'application"
eq "$(OPT 103)" "2026-11-29T20:00:00" "refus donné dans les Paramètres conservé"
eq "$(OPT 101)" "2026-11-01T08:00:00" "rejeu : un refus du lien est repris de nouveau (rejeu manuel seulement, le runner ne rejoue pas)"

echo
echo "4. Pré-condition"
P -c "ALTER TABLE ___xtr_customer DROP COLUMN cst_cart_reminder_optout_at; ALTER TABLE ___xtr_customer ADD COLUMN cst_cart_reminder_optout_at text" || fail "préparation type"
refused /t/migration.sql "autre type" "colonne déjà présente en text"
P -c "ALTER TABLE ___xtr_customer DROP COLUMN cst_cart_reminder_optout_at; ALTER TABLE __abandoned_cart_emails RENAME TO __ace_hidden" || fail "préparation table"
refused /t/migration.sql "__abandoned_cart_emails absente" "table des relances absente"
eq "$(q "SELECT count(*) FROM information_schema.columns WHERE table_name='___xtr_customer' AND column_name='cst_cart_reminder_optout_at'")" "0" "refus : rien n'est ajouté"
P -c "ALTER TABLE __ace_hidden RENAME TO __abandoned_cart_emails" || fail "remise en place"

echo
echo "5. Down puis rejeu"
apply /t/migration.sql "migration rejouée avant le down"
P -1 -f "$DOWN" || fail "down en échec"
echo "  ok  down"
eq "$(q "$SHAPE")" "$shape0" "forme de ___xtr_customer identique à l'avant-migration"
eq "$(q "$FP_CST")" "$fp_cst0" "lignes de ___xtr_customer intactes après down"
eq "$(q "$FP_ACE")" "$fp_ace0" "__abandoned_cart_emails intacte après down"
P -1 -f "$DOWN" || fail "2e down en échec"
echo "  ok  down rejoué sans erreur (IF EXISTS)"
apply /t/migration.sql "migration rejouée après down"
eq "$(OPT 101)" "2026-11-01T08:00:00" "reprise refaite après down"

echo
echo "OK — toutes les assertions passent."
INNER
