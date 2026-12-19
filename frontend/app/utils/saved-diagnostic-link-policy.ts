/**
 * Paragraphe de la politique de confidentialité sur les résultats de
 * diagnostic enregistrés : ce qui est gardé, qui peut le relire, et pendant
 * combien de temps le lien l'ouvre.
 *
 * Le texte principal de la politique vient de la base ; ce paragraphe décrit
 * un comportement du code, il vit donc avec lui.
 *
 * La durée est fixée côté serveur par DIAGNOSTIC_SESSION_READ_MAX_AGE_DAYS
 * (`backend/src/modules/diagnostic-engine/constants/session-read.constants.ts`).
 * La valeur ci-dessous l'annonce au visiteur ; le test
 * `tests/unit/saved-diagnostic-link-policy.test.tsx` échoue si elles diffèrent.
 */
export const SAVED_DIAGNOSTIC_LINK_READ_DAYS = 90;

export const SAVED_DIAGNOSTIC_LINK_POLICY_HTML = [
  "<h3>Résultats du diagnostic en ligne</h3>",
  "<p>Quand vous lancez un diagnostic à partir d'un symptôme, nous enregistrons les symptômes choisis, vos réponses aux questions, le véhicule indiqué (marque, modèle, motorisation, année, kilométrage) et le résultat obtenu. Aucun compte n'est demandé.</p>",
  "<p>Ce résultat se rouvre par un lien qui contient son identifiant. <strong>Ce lien sert de clé</strong> : toute personne qui l'a peut lire le résultat, sans se connecter. Ne le transmettez qu'aux personnes à qui vous voulez montrer votre diagnostic.</p>",
  `<p>Le lien ouvre le résultat pendant ${SAVED_DIAGNOSTIC_LINK_READ_DAYS} jours après le diagnostic. Passé ce délai, il n'ouvre plus le résultat : la page affiche un message d'erreur.</p>`,
  "<p>Le bilan d'entretien n'est pas enregistré : il ne peut pas être rouvert par un lien.</p>",
].join("");
