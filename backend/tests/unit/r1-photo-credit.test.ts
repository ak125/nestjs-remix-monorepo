import { R1ImagePromptService } from '../../src/modules/admin/services/r1-image-prompt.service';

const OLD = 'https://exemple.test/ancienne.webp';
const NEW = 'https://exemple.test/nouvelle.webp';
const CREDIT = [{ auteur: 'Auteur ancien' }];

/** Une photo en mémoire ; `update` n'écrit que les clés envoyées en JSON. */
function setup(url: string | null) {
  const row = {
    rip_id: 1,
    rip_pg_id: 13,
    rip_pg_alias: 'cardan',
    rip_slot_id: 'HERO',
    rip_image_url: url,
    rip_credit: CREDIT as object[] | null,
  };
  const uploads: { path: string; upsert: boolean }[] = [];
  const hooks: {
    beforeWrite?: () => void;
    writeError?: object;
    uploadError?: object;
  } = {};
  const from = () => {
    const filters: [string, unknown][] = [];
    let patch: object | undefined;
    const match = () =>
      filters.every(([k, v]) => row[k as keyof typeof row] === v);
    const query = {
      select: () => query,
      update: (value: object) => {
        patch = JSON.parse(JSON.stringify(value));
        return query;
      },
      eq: (key: string, value: unknown) => (filters.push([key, value]), query),
      filter: (key: string, op: string, value: unknown) => {
        expect(op).toBe(value === null ? 'is' : 'eq');
        filters.push([key, value]);
        return query;
      },
      not: () => query,
      neq: () => query,
      limit: async () => ({ data: [], error: null }), // une ligne par emplacement
      single: async () => ({ data: match() ? { ...row } : null, error: null }),
      maybeSingle: async () => {
        hooks.beforeWrite?.();
        if (hooks.writeError) return { data: null, error: hooks.writeError };
        const found = match();
        if (found) Object.assign(row, patch);
        return { data: found ? { rip_id: row.rip_id } : null, error: null };
      },
    };
    return query;
  };
  const bucket = {
    upload: async (path: string, _file: unknown, o: { upsert: boolean }) => {
      uploads.push({ path, upsert: o.upsert });
      return { error: hooks.uploadError ?? null };
    },
    getPublicUrl: (path: string) => ({
      data: { publicUrl: `https://exemple.test/uploads/${path}` },
    }),
  };
  const service: R1ImagePromptService = Object.create(
    R1ImagePromptService.prototype,
  );
  Object.assign(service, {
    supabase: { from, storage: { from: () => bucket } },
  });
  return { service, row, uploads, hooks };
}

const file = { buffer: Buffer.from(''), mimetype: 'image/webp' } as never;

describe('Photo R1 remplacée : crédit', () => {
  it.each([
    ['photo remplacée : crédit vidé', OLD, NEW, null],
    ['première photo : crédit vidé', null, NEW, null],
    ['même photo : crédit gardé', OLD, OLD, CREDIT],
  ])('%s', async (_, before, url, credit) => {
    const { service, row } = setup(before);
    await expect(service.setImageUrl(1, url)).resolves.toMatchObject({
      success: true,
    });
    expect(row).toMatchObject({ rip_image_url: url, rip_credit: credit });
  });

  it('photo changée entre la lecture et l’écriture : refus, rien d’écrasé', async () => {
    const { service, row, hooks } = setup(OLD);
    hooks.beforeWrite = () =>
      Object.assign(row, { rip_image_url: 'autre', rip_credit: [] });
    await expect(service.setImageUrl(1, NEW)).resolves.toMatchObject({
      success: false,
      error: 'Photo changée entre-temps',
    });
    expect(row).toMatchObject({ rip_image_url: 'autre', rip_credit: [] });
  });

  it('envoi d’un fichier : adresse neuve, jamais celle de la photo en place', async () => {
    const { service, row, uploads } = setup(OLD);
    const now = jest.spyOn(Date, 'now');
    now.mockReturnValue(1);
    const first = await service.uploadAndSetImage(1, file);
    row.rip_credit = CREDIT; // auteur de cette photo, renseigné ensuite
    now.mockReturnValue(2);
    const second = await service.uploadAndSetImage(1, file);
    now.mockRestore();
    expect(first).toMatchObject({ success: true });
    expect(second).toMatchObject({ success: true });
    expect(uploads.map((u) => u.path)).toEqual([
      'articles/gammes-produits/r1/cardan-1.webp',
      'articles/gammes-produits/r1/cardan-2.webp',
    ]);
    expect(uploads.every((u) => u.upsert === false)).toBe(true);
    expect(row.rip_image_url).toContain('cardan-2.webp');
    expect(row.rip_credit).toBeNull();
  });

  it.each(['uploadError', 'writeError'] as const)(
    '%s : l’ancienne photo garde son auteur',
    async (panne) => {
      const { service, row, hooks } = setup(OLD);
      hooks[panne] = { message: 'panne' };
      await expect(service.uploadAndSetImage(1, file)).resolves.toMatchObject({
        success: false,
        error: 'panne',
      });
      expect(row).toMatchObject({ rip_image_url: OLD, rip_credit: CREDIT });
    },
  );
});
