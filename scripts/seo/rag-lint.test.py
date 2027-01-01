#!/usr/bin/env python3
"""Essais du mode --francais de rag-lint.py. Lancer : python3 scripts/seo/rag-lint.test.py"""
import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

ICI = Path(__file__).parent
spec = importlib.util.spec_from_file_location('rag_lint', ICI / 'rag-lint.py')
lint = importlib.util.module_from_spec(spec)
spec.loader.exec_module(lint)


def refus(texte):
    return [m['match'] for m in lint.check_french(texte) if m['severity'] == 'critical']


def fichier(nom, contenu):
    d = tempfile.mkdtemp()
    p = Path(d) / nom
    p.write_text(contenu, encoding='utf-8')
    return lint.run_french([str(p)])


class Texte(unittest.TestCase):
    def test_phrases_etrangeres_refusees(self):
        for t in (
            'Oil is leaking out, which could starve the engine of lubrication and cause damage.',
            'Der Ölfilter ist bei jedem Ölwechsel mit der Dichtung zu wechseln und nicht wiederzuverwenden.',
            'El filtro de aceite se debe cambiar con el motor frío y sin prisa cuando está sucio.',
            "Il filtro è da sostituire con il motore freddo, come nella procedura della casa.",
            'Het filter moet worden vervangen door een nieuwe en niet met de oude olie.',
            'Le capteur (Throttle Position Sensor) transmet la position du papillon.',
        ):
            with self.subTest(t):
                self.assertTrue(refus(t))

    def test_mots_a_remplacer(self):
        for t in ('Une pièce aftermarket fiable.', 'Ampoules LED plug-and-play.', 'Le voyant check engine reste allumé.',
                  'Allumez les warnings.', 'Filtre vissant spin-on.'):
            with self.subTest(t):
                self.assertTrue(refus(t))

    def test_francais_et_exceptions_acceptes(self):
        for t in (
            "Débranchez la batterie avant de toucher à l'airbag ; attendez deux minutes.",
            "Le calculateur d'ABS et la fonction start-stop dépendent de l'état de la batterie.",
            'Le kit comprend les silentblocs et la visserie. En stock, expédié sous 24-48h.',
            "Injection common rail : l'intercooler et la wastegate sont contrôlés au scanner OBD.",
            "Filtres Mann Filter, WIX Filters et TRW Engine Component.",
            "Pour la Land Rover Discovery, le Range Rover Sport et la Smart Fortwo.",
            "Huile longlife VW 504.00. Tournez d'un quart de tour, or le joint est neuf.",
        ):
            with self.subTest(t):
                self.assertEqual(refus(t), [])

    def test_tout_mot_accepte_passe(self):
        for groupe in lint.LANGUE['acceptes']:
            for mot in groupe['mots']:
                with self.subTest(mot):
                    self.assertEqual(refus(f'Le garage contrôle : {mot}, puis la fixation.'), [])


class Fichiers(unittest.TestCase):
    def test_migration(self):
        sql = "-- the old text was replaced with this\nUPDATE public.__seo_gamme_conseil SET sgc_content = '{}' WHERE sgc_id = '34';\n"
        self.assertEqual(fichier('a.sql', sql.format("Dévissez le filtre à l''aide d''une clé.")), 0)
        self.assertEqual(fichier('a.sql', sql.format('The filter must be replaced with a new one.')), 1)
        self.assertEqual(fichier('a.down.sql', sql.format('The filter must be replaced with a new one.')), 0)

    def test_migration_corps_dollar(self):
        corps = 'DO $m$ BEGIN UPDATE __seo_gamme SET sg_title = $t${}$t$; RAISE NOTICE \'this is not for the client\'; END $m$;'
        self.assertEqual(fichier('a.sql', corps.format("Filtre à huile : quand le changer")), 0)
        self.assertEqual(fichier('a.sql', corps.format("When to replace the oil filter of your car")), 1)

    def test_texte_remplace_declare(self):
        sql = ("INSERT INTO __blog_advice (avant, apres) VALUES ('Une pièce aftermarket fiable', 'Une pièce adaptable fiable');")
        self.assertEqual(fichier('a.sql', sql), 1)
        self.assertEqual(fichier('a.sql', '-- @texte-remplace: Une pièce aftermarket fiable\n' + sql), 0)

    def test_titre_de_video_cite(self):
        # Titre d'une vidéo créditée, cité tel quel : lui seul passe, en entier.
        sql = "UPDATE __seo_gamme_conseil SET rip_credit = '[{{\"titre\": \"{}\"}}]' WHERE id = 1;"
        titre = 'How To Replace A Toyota Corolla Starter'
        self.assertEqual(fichier('a.sql', sql.format(titre)), 0)
        self.assertEqual(fichier('a.sql', sql.format('How To Replace A Starter')), 1)
        self.assertEqual(fichier('a.sql', sql.format(titre + '. The filter must be replaced with the oil.')), 1)

    def test_migration_technique_ignoree(self):
        self.assertEqual(fichier('a.sql', "COMMENT ON TABLE x IS 'Used by the control plane and not for the client';"), 0)

    def test_fiche_et_export(self):
        fiche = '---\ntitle: Filtre à huile\nentity_data:\n  editorial:\n    faq:\n      answer_md: "{}"\n      evidence: "The filter must be replaced with the oil"\n---\nNotes: the body is not displayed on the site.\n'
        self.assertEqual(fichier('f.md', fiche.format('Changez le filtre à chaque vidange.')), 0)
        self.assertEqual(fichier('f.md', fiche.format('The filter must be replaced with the oil.')), 1)
        self.assertEqual(fichier('f.json', json.dumps({'blocks': [{'content_md': 'The filter must be replaced with the oil.'}]})), 1)


if __name__ == '__main__':
    unittest.main()
