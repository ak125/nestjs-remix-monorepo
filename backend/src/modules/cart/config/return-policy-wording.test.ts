/**
 * Textes publics tirés de la politique de retour : FAQ du support et e-mail de
 * bienvenue lisent la source unique ; aucun ne présente le retour comme gratuit.
 * Phrase finale : mandat ND, décision de Marwane du 24/12/2026.
 */
import { existsSync, readFileSync } from 'node:fs';
import { resolve } from 'node:path';

import { RETURN_POLICY, returnFaqAnswer } from '..';

const PHRASE_FINALE =
  "Vous disposez de 14 jours calendaires après réception pour changer d'avis, sans donner de motif. " +
  'Vérifiez la pièce avant de la monter : vous pouvez ouvrir la boîte. ' +
  'Si la pièce revient montée, abîmée ou incomplète, nous la contrôlons et nous déduisons du remboursement ' +
  "la valeur qu'elle a perdue, jusqu'au prix entier si elle n'a plus aucune valeur. " +
  "Cette déduction ne s'applique pas à une pièce défectueuse ni à une erreur de notre part. " +
  'Frais de renvoi à votre charge, sauf pièce défectueuse ou erreur de notre part. ' +
  'Renvoyez la pièce dans les 14 jours après nous avoir prévenus. ' +
  'Nous vous remboursons dans les 14 jours après votre demande, livraison standard comprise. ' +
  "Nous pouvons attendre d'avoir reçu la pièce ou la preuve de son envoi. " +
  'Le remboursement est effectué par le moyen de paiement utilisé lors de la commande.';

/** Migration des pages CGV et « Garantie et retours » (mandat ND, branche ND-2). */
const MIGRATION_PAGES_LEGALES = resolve(
  __dirname,
  '../../../../supabase/migrations/20261224_legal_pages_cheque_livraison_capital_retours_mandat_nd.sql',
);

describe('Politique de retour — textes publics', () => {
  it('la réponse de FAQ est la phrase finale, mot pour mot comme le frontend', () => {
    expect(returnFaqAnswer()).toBe(PHRASE_FINALE);
    expect(returnFaqAnswer()).toContain(
      `${RETURN_POLICY.returnWindowDays} jours calendaires`,
    );
  });

  it('aucune ancienne condition, aucun retour gratuit', () => {
    expect(returnFaqAnswer()).not.toMatch(
      /gratuit|emballage|non montée|aucun remboursement|jours ouvrés/i,
    );
  });

  // Les pages légales arrivent par leur propre branche : la comparaison tourne
  // dès que leur migration est dans l'arbre.
  (existsSync(MIGRATION_PAGES_LEGALES) ? it : it.skip)(
    'les CGV et la page « Garantie et retours » portent la même phrase',
    () => {
      const texte = readFileSync(MIGRATION_PAGES_LEGALES, 'utf-8')
        .replace(/<\/p>\\r\\n<p>/g, ' ')
        .replace(/''/g, "'");
      expect(texte.split(returnFaqAnswer())).toHaveLength(3);
    },
  );
});
