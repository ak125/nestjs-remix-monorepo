/**
 * Base en mémoire pour les tests : le sous-ensemble du client Supabase dont se
 * servent les services de messages et de redirections. Aucun réseau.
 */
export type Row = Record<string, unknown>;

/** `LIKE` limité aux motifs `%texte%`, les seuls employés ici. */
const contains = (value: unknown, pattern: string) =>
  typeof value === 'string' && value.includes(pattern.replace(/^%|%$/g, ''));

/** Les colonnes de la table sont du texte : un nombre y est relu en texte. */
const stored = (row: Row): Row =>
  Object.fromEntries(
    Object.entries(row).map(([key, value]) => {
      if (value === null || value === undefined) return [key, null];
      return [
        key,
        typeof value === 'object' ? JSON.stringify(value) : String(value),
      ];
    }),
  );

export function memoryDatabase(tables: Record<string, Row[]> = {}) {
  let sequence = 0;
  const from = (table: string) => {
    const all = (tables[table] ??= []);
    const filters: Array<(row: Row) => boolean> = [];
    let inserted: Row[] | undefined;
    let patch: Row | undefined;
    const where = (test: (row: Row) => boolean) => {
      filters.push(test);
      return builder;
    };
    const run = () => {
      const rows =
        inserted ?? all.filter((row) => filters.every((test) => test(row)));
      if (patch) rows.forEach((row) => Object.assign(row, patch));
      return { data: rows, error: null, count: rows.length };
    };
    const one = async () => {
      const [row] = run().data;
      return row
        ? { data: row, error: null }
        : { data: null, error: { code: 'PGRST116', message: 'aucune ligne' } };
    };
    const builder = {
      select: () => builder,
      order: () => builder,
      eq: (column: string, value: unknown) =>
        where((row) => row[column] === value),
      is: (column: string, value: null) =>
        where((row) => (row[column] ?? null) === value),
      like: (column: string, pattern: string) =>
        where((row) => contains(row[column], pattern)),
      insert: (row: Row) => {
        sequence += 1;
        inserted = [stored({ msg_id: `essai-${sequence}`, ...row })];
        all.push(...inserted);
        return builder;
      },
      update: (row: Row) => {
        patch = stored(row);
        return builder;
      },
      single: one,
      then: (resolve: (value: unknown) => unknown) => resolve(run()),
    };
    return builder;
  };
  return { tables, client: { from } };
}
