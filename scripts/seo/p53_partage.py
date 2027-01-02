"""Pilote P53. Par défaut, contrôle RAW sans accès PostgreSQL. Voir docs/seo/p53."""
from __future__ import annotations

import argparse
import json
import os
import re
import stat
import sys
import time
from contextlib import closing
from datetime import date, datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import import_seo_keywords_raw as imp  # noqa: E402

ROLE = "seo_measure_importer"
HOTE = "db.cxpojprgwgubzjyqzmoq.supabase.co"
CONFIG = Path("/etc/automecanik/p53")
EXPORTS = "__seo_keyword_measure_exports"
LIGNES = "__seo_keyword_observations"
LECTURES = ("pieces_gamme", "auto_marque", "auto_modele", "auto_type", "pieces_marque",
            "pieces_relation_type", "__seo_keywords")


def exiger(condition, raison):
    if not condition:
        raise imp.Refus(raison)


def protege(nom):
    fichier = CONFIG / nom
    for p in (fichier, *fichier.parents):
        st = p.lstat()
        exiger(st.st_uid == 0 and not st.st_mode & 0o022 and not stat.S_ISLNK(st.st_mode),
               "configuration_modifiable")
    exiger(fichier.is_file(), "configuration_absente")
    return fichier


def connecter():
    import psycopg2

    exiger(not any(k.startswith("PG") or k == imp.VARIABLE_DSN for k in os.environ),
           "surcharge_postgres")
    secret = protege("mot-de-passe")
    exiger(not secret.stat().st_mode & 0o007, "secret_expose")
    mdp = secret.read_text().strip()
    exiger(mdp, "secret_vide")
    return psycopg2.connect(host=HOTE, port=5432, dbname="postgres", user=ROLE,
                            password=mdp, sslmode="verify-full",
                            sslrootcert=str(protege("ca.pem")), gssencmode="disable",
                            application_name="p53", connect_timeout=10,
                            options="-c search_path=pg_catalog,public,pg_temp -c row_security=on"
                                    " -c statement_timeout=300000 -c lock_timeout=5000"
                                    " -c idle_in_transaction_session_timeout=180000")


def verifier_droits(conn):
    def sql(q, *args):
        return imp._lignes(conn, q, args)

    exiger(sql("""SELECT 1 FROM pg_roles r WHERE rolname=current_user AND current_user=%s
        AND rolcanlogin AND rolconnlimit=1 AND session_user=current_user AND current_database()='postgres'
        AND NOT (rolsuper OR rolcreatedb OR rolcreaterole OR rolreplication OR rolbypassrls OR rolinherit)
        AND NOT EXISTS (SELECT FROM pg_auth_members WHERE member=r.oid)
        AND NOT has_schema_privilege('public','CREATE')
        AND current_setting('row_security')='on'
        AND current_setting('session_replication_role')='origin'
        AND to_regclass('public.v_seo_keyword_measures_latest') IS NOT NULL""", ROLE),
        "identite_ou_schema")
    exiger(not sql("""SELECT 1 FROM pg_class c WHERE relnamespace='public'::regnamespace
        AND relkind IN ('r','p','v','f') AND relname NOT IN (%s,%s)
        AND (has_any_column_privilege(c.oid,'INSERT,UPDATE')
             OR has_table_privilege(c.oid,'DELETE,TRUNCATE,TRIGGER')) LIMIT 1""", EXPORTS, LIGNES),
           "ecriture_hors_perimetre")
    exiger(not sql("""SELECT 1 FROM pg_proc p
        WHERE has_schema_privilege(p.pronamespace,'USAGE')
        AND p.prorettype NOT IN ('trigger'::regtype,'event_trigger'::regtype)
        AND p.prosecdef AND has_function_privilege(p.oid,'EXECUTE') LIMIT 1"""),
           "execution_privilegiee")
    for table in (*LECTURES, EXPORTS, LIGNES):
        cible = table in (EXPORTS, LIGNES)
        exiger(sql("""SELECT 1 FROM pg_class c WHERE oid=%s::regclass AND row_security_active(c.oid)
            AND has_any_column_privilege(c.oid,'SELECT')
            AND NOT has_any_column_privilege(c.oid,'UPDATE,REFERENCES')
            AND NOT has_table_privilege(c.oid,'DELETE,TRUNCATE,TRIGGER')
            AND has_any_column_privilege(c.oid,'INSERT')=%s
            AND EXISTS (SELECT FROM pg_policy WHERE polrelid=c.oid AND polname='p53_lecture'
                AND polcmd='r' AND current_user::regrole=ANY(polroles))""", "public."+table, cible),
            "droits_"+table)
        if cible:
            prefix = "trg_seo_keyword_" + ("exports" if table == EXPORTS else "observations") + "_guard"
            exiger(sql("""SELECT 1 FROM pg_class c WHERE oid=%s::regclass
                AND has_table_privilege(c.oid,'INSERT') AND has_table_privilege(c.oid,'SELECT')
                AND EXISTS (SELECT FROM pg_policy WHERE polrelid=c.oid AND polname='p53_ajout'
                  AND polcmd='a' AND polwithcheck IS NOT NULL AND current_user::regrole=ANY(polroles))
                AND NOT EXISTS (SELECT FROM pg_policy WHERE polrelid=c.oid AND polpermissive
                    AND polcmd IN ('a','*') AND 0=ANY(polroles))
                AND 3=(SELECT count(*) FROM pg_trigger WHERE tgrelid=c.oid AND tgenabled IN ('O','A')
                    AND ((tgname IN (%s,%s) AND tgfoid='public.__seo_keyword_measures_guard()'::regprocedure)
                      OR (tgname=%s AND tgfoid='public.enforce_agent_write_scope()'::regprocedure)))""",
                       "public."+table, prefix, prefix+"_truncate", "trg_write_scope_"+table),
                   "gardes_"+table)


def meme_valeur(a, b):
    """Comparer les résultats SQL, y compris les types des valeurs JSON imbriquées."""
    if type(a) is not type(b):
        return False
    if isinstance(a, dict):
        return a.keys() == b.keys() and all(meme_valeur(a[k], b[k]) for k in a)
    if isinstance(a, (list, tuple)):
        return len(a) == len(b) and all(meme_valeur(x, y) for x, y in zip(a, b, strict=True))
    return a == b


def verifier_provenance(conn, export, cle, *, lot=None, plan=None):
    fiche = export.fiche
    lignes = imp._lignes(conn, """SELECT batch_raw_commit, batch_raw_merged, plan_sha256,
        manifest_id, raw_path, raw_commit, source_sha256, derived_path, derived_sha256,
        contract_version, rules_version, tool, period_start, period_end, exported_at, export_timezone,
        country, language, seed_keywords, unknown_reasons, currency, target_type, target_pg_id,
        target_type_ids, source_lines, accepted_lines, manifest
        FROM public.__seo_keyword_measure_exports WHERE id=%s""", (cle,))
    exiger(len(lignes) == 1, "export_introuvable")
    commit, fusion, preuve, *valeurs = lignes[0]
    exiger(fusion is True and (lot is None or (commit, preuve) == (lot.commit, plan)), "lot_different")
    attendu = [
        export.manifest_id, export.chemin, export.commit, export.source_sha256, export.derive,
        export.derive_sha256, imp.VERSION_CONTRAT, imp.regles.REGLES_VERSION, fiche["outil"],
        date.fromisoformat(fiche["periode"]["debut"]), date.fromisoformat(fiche["periode"]["fin"]),
        datetime.fromisoformat(fiche["exporte_le_utc"].replace("Z", "+00:00")), fiche["export_local"]["fuseau"],
        *(imp._connu(fiche[k]) for k in ("pays", "langue", "mots_cles_depart")),
        fiche.get("motif_inconnu") or {}, fiche.get("devise"), "gamme", export.pg_id, None,
        len(export.lignes), len(export.acceptees), fiche]
    exiger(meme_valeur(valeurs, attendu), "provenance_differente")


def rapprocher(conn, export, cle, liens=None):
    actuel = imp._lignes(conn, """SELECT source_line, keyword, keyword_normalized, variant_of_line,
        volume, volume_status, measures, pg_id, relevance_status, relevance_reason, vehicle_status,
        vehicle_reason, vehicle_criteria, candidate_modele_ids, candidate_type_ids, keyword_id
        FROM public.__seo_keyword_observations WHERE export_id=%s ORDER BY source_line""", (cle,))
    prevu = [(l["ligne"], l["keyword"], l["keyword_normalise"], l.get("variante_de_ligne"),
              l["volume"], l["volume_statut"], {k: l[k] for k in imp.CHAMPS_MESURE if k in l},
              export.pg_id, *imp._interpretation(i))
             for l, i in zip(export.acceptees, export.interpretations, strict=True)]
    exiger(meme_valeur([r[:-1] for r in actuel], prevu), "mesures_differentes")
    if liens is not None:
        exiger(all(meme_valeur(r[-1], liens.get(r[0])) for r in actuel), "liens_differents")


def preparer(conn, lot):
    verifier_droits(conn)
    exiger(lot.fusionne and lot.reference == lot.commit and not lot.en_attente and lot.exports,
           "source_invalide")
    presents = {r[0]: r[1:] for r in imp._lignes(conn, """SELECT raw_path, id, batch_raw_commit, plan_sha256
        FROM public.__seo_keyword_measure_exports""")}
    exiger(presents.keys() <= {e.chemin for e in lot.exports}, "retrait_export")
    eligibles = {r[0] for r in imp._lignes(conn, """SELECT pg_id::int FROM pieces_gamme
        WHERE pg_display::text='1' AND pg_level::text IN ('1','2')""")}
    exiger(all(e.pg_id in eligibles for e in lot.exports), "gamme_ineligible")
    imp.interpreter_lot(conn, lot)
    ajouts = []
    for e in lot.exports:
        etat = imp.lire_etat(conn, e)
        exiger(not etat.avertissements and not etat.conflits, "conflit_ou_derive")
        if e.chemin in presents:
            cle, _, _ = presents[e.chemin]
            exiger(etat.statut == "deja_present", "export_incoherent")
            verifier_provenance(conn, e, cle)
            rapprocher(conn, e, cle)
        else:
            exiger(etat.statut == "a_importer", "ajout_incoherent")
            ajouts.append((e, etat.liens))
    donnees = [HOTE, ROLE, imp.empreinte_plan(lot, False),
               [[e.manifest_id, liens] for e, liens in ajouts]]
    plan = imp._empreinte(json.dumps(donnees, sort_keys=True).encode())
    return plan, ajouts, presents


def valider_accord(accord):
    exiger(set(accord) == {"hote", "initial", "plan", "expiration", "suivre"}
           and accord["hote"] == HOTE and type(accord["expiration"]) is int
           and time.time() < accord["expiration"] and type(accord["suivre"]) is bool
           and re.fullmatch("[0-9a-f]{64}", accord["plan"]) and accord["initial"] == imp.ANCRE_RAW,
           "accord_invalide")


def autoriser(accord, lot, plan, ajouts, presents):
    valider_accord(accord)
    if not presents:
        exiger(not accord["suivre"] and lot.commit == accord["initial"] and plan == accord["plan"]
               and len(ajouts) == 43 and sum(len(e.acceptees) for e, _ in ajouts) == 30312,
               "lot_initial_non_approuve")
    else:
        exiger(sum(r[1:] == (accord["initial"], accord["plan"]) for r in presents.values()) == 43,
               "socle_non_approuve")
        if ajouts:
            exiger(accord["suivre"] and lot.commit != accord["initial"], "suivi_non_autorise")


def traiter(conn, lot, *, ecrire=False, simulation=None, verifier=None):
    conn.set_session(readonly=not ecrire, isolation_level="REPEATABLE READ")
    with conn:
        if ecrire:
            exiger(imp._lignes(conn, "SELECT pg_try_advisory_xact_lock(hashtextextended(%s,0))",
                               (imp.VERROU,)) == [(True,)], "import_concurrent")
        plan, ajouts, presents = preparer(conn, lot)
        if ecrire:
            exiger(plan == simulation, "simulation_perimee")
            verifier(lot, plan, ajouts, presents)
            for e, liens in ajouts:
                etat = imp.ecrire_export(conn, lot, e, plan, False, transaction_externe=True)
                exiger(etat.statut == "importe" and etat.liens == liens, "ecriture_incoherente")
                cle, = imp._lignes(conn, "SELECT id FROM __seo_keyword_measure_exports WHERE raw_path=%s",
                                   (e.chemin,))[0]
                verifier_provenance(conn, e, cle, lot=lot, plan=plan)
                rapprocher(conn, e, cle, liens)
            verifier(lot, plan, ajouts, presents)
        elif verifier is not None:
            verifier(lot, plan, ajouts, presents)
        return {"commit": lot.commit, "plan": plan, "presents": len(presents),
                "a_ajouter": len(ajouts), "ajoutes": len(ajouts) if ecrire else 0,
                "mesures_nouvelles": sum(len(e.acceptees) for e, _ in ajouts)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("miroir", type=Path)
    parser.add_argument("--mode", choices=("controle", "simulation", "automatique"), default="controle")
    args = parser.parse_args()
    # Le reçu ne remplace jamais l'autorisation. Seul un succès validé reporte un contrôle.
    recu = Path("/var/lib/automecanik-p53/dernier-succes")
    if args.mode == "automatique":
        valider_accord(json.loads(protege("accord.json").read_text()))
    if args.mode == "automatique" and recu.exists() and 0 <= time.time()-recu.stat().st_mtime < 86400:
        if recu.read_text().strip() == imp.tete_distante(args.miroir):
            valider_accord(json.loads(protege("accord.json").read_text()))
            print(json.dumps({"etat": "main_inchange"}))
            return
    lot = imp.preparer_main(args.miroir)
    print(json.dumps({"commit": lot.commit, "exports": len(lot.exports),
                      "mesures": sum(len(e.acceptees) for e in lot.exports)}), flush=True)
    if args.mode == "controle":
        return

    def verifier(lot, *reste):
        exiger(imp.tete_distante(args.miroir) == lot.commit, "main_a_change")
        autoriser(json.loads(protege("accord.json").read_text()), lot, *reste)

    with closing(connecter()) as conn:
        simulation = traiter(conn, lot, verifier=verifier if args.mode == "automatique" else None)
        print(json.dumps(simulation), flush=True)
        if args.mode == "automatique" and simulation["a_ajouter"]:
            resultat = traiter(conn, lot, ecrire=True, simulation=simulation["plan"], verifier=verifier)
            print(json.dumps(resultat))
        if args.mode == "automatique":
            tmp = recu.with_suffix(".tmp")
            tmp.write_text(lot.commit + "\n")
            tmp.replace(recu)


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:
        # Aucun détail de connexion, mot-clé ni chemin privé dans le journal du service.
        code = str(exc) if isinstance(exc, imp.Refus) else type(exc).__name__
        print(json.dumps({"refus": code if re.fullmatch("[a-zA-Z_0-9]+", code) else "controle_RAW"}),
              file=sys.stderr)
        sys.exit(2)
