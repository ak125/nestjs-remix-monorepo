/**
 * Refus d'écriture des anciens importeurs de mots-clés (P53).
 *
 * Une mesure n'entre dans `__seo_keywords` que par `scripts/seo/import_seo_keywords_raw.py`,
 * depuis un export déposé dans RAW (fichier, commit et empreinte connus). Un fichier local
 * n'a aucun de ces trois repères : ces scripts ne gardent que leur `--dry-run`.
 *
 * À appeler avant de créer le client Supabase : rien ne part sur le réseau en cas de refus.
 */
export const CODE_REFUS = 2;

export function refuserEcritureHorsRaw(script: string, args: string[]): void {
  // Sans argument utile, le script affiche son mode d'emploi et s'arrête : rien à refuser.
  if (args.length < 2 || args.includes('--dry-run')) return;
  process.stderr.write(
    `REFUS ${script} : écriture fermée (P53). Un fichier local n'a pas de provenance RAW.\n` +
      'Point d\'entrée : python3 scripts/seo/import_seo_keywords_raw.py --help\n' +
      'Mode d\'emploi : docs/seo/import-mesures-seo-raw.md\n' +
      'Seul --dry-run reste disponible ici.\n',
  );
  process.exit(CODE_REFUS);
}
