import {
  BadRequestException,
  ConflictException,
  NotFoundException,
} from '@nestjs/common';
import { R3ImagePromptService } from '../../src/modules/admin/services/r3-image-prompt.service';
import { RagImageManagementService } from '../../src/modules/rag-proxy/services/rag-image-management.service';

type Row = {
  rip_id: number;
  rip_pg_alias: string;
  rip_slot_id: string;
  rip_image_url: string | null;
  rip_status: string;
  rip_step: number | null;
  rip_credit: object[] | null;
  rip_ai_mention?: string | null;
};

/** Table en mémoire : applique les filtres et n'écrit que les clés envoyées en JSON. */
function table(rows: Row[]) {
  const sent: object[] = [];
  const hooks: { beforeWrite?: () => void; writeError?: object } = {};
  const from = () => {
    const filters: [string, unknown][] = [];
    let patch: object | undefined;
    const query = {
      select: () => query,
      update: (value: object) => {
        patch = JSON.parse(JSON.stringify(value));
        return query;
      },
      eq: (key: string, value: unknown) => (filters.push([key, value]), query),
      filter: (key: string, op: string, value: unknown) => {
        // PostgREST : `is` pour null, `eq` pour une adresse.
        expect(op).toBe(value === null ? 'is' : 'eq');
        filters.push([key, value]);
        return query;
      },
      maybeSingle: async () => {
        if (patch) {
          sent.push(patch);
          hooks.beforeWrite?.();
          if (hooks.writeError) return { data: null, error: hooks.writeError };
        }
        const row = rows.find((r) =>
          filters.every(([k, v]) => {
            const now = r[k as keyof Row];
            // jsonb : comparé par son contenu.
            return k === 'rip_credit' && now
              ? JSON.stringify(now) === v
              : now === v;
          }),
        );
        if (row && patch) Object.assign(row, patch);
        return { data: row ? { ...row } : null, error: null };
      },
    };
    return query;
  };
  return { client: { from }, sent, hooks };
}

const OLD = 'https://exemple.test/ancienne.webp';
const NEW = 'https://exemple.test/nouvelle.webp';
// Fichier du site : un paramètre n'y change pas la photo.
const STORED =
  'https://base.test/storage/v1/object/public/uploads/articles/ia.webp';
const CREDIT = [
  {
    auteur: 'Auteur ancien',
    source: 'https://exemple.test/video',
    licence: 'CC BY',
    lien_licence: 'https://exemple.test/licence',
    retouchee: true,
  },
];
const NEW_CREDIT = [{ ...CREDIT[0], auteur: 'Auteur nouveau' }];
const SLOT = 'S4D_SCHEMA_IMAGE';
const rowsWith = (url: string | null, step: number | null): Row[] =>
  [1, 2].map((id) => ({
    rip_id: id,
    rip_pg_alias: id === 1 ? 'cardan' : 'demarreur',
    rip_slot_id: SLOT,
    rip_image_url: url,
    rip_status: 'pending',
    rip_step: step,
    rip_credit: CREDIT,
  }));

const ways = [
  {
    name: 'setImageUrl',
    status: 'pending',
    run: (client: object, url: string, credit?: unknown, found = true) => {
      const service = Object.create(R3ImagePromptService.prototype);
      Object.assign(service, { supabase: client });
      return service.setImageUrl(found ? 1 : 9, url, credit);
    },
  },
  {
    name: 'assignToR3Slot',
    status: 'approved',
    run: (client: object, url: string, credit?: unknown, found = true) => {
      const service = Object.create(RagImageManagementService.prototype);
      Object.assign(service, { supabase: client, logger: { log: jest.fn() } });
      return service.assignToR3Slot(
        url,
        found ? 'cardan' : 'absent',
        SLOT,
        credit,
      );
    },
  },
];

describe.each(ways)(
  '$name : adresse, numéro d’étape et crédit',
  ({ run, status }) => {
    it.each([
      ['photo remplacée', OLD, 7],
      ['photo remplacée, sans numéro', OLD, null],
      ['première photo', null, 7],
    ])('%s', async (_, before, step) => {
      const rows = rowsWith(before, step);
      const other = { ...rows[1] };
      const { client, sent } = table(rows);
      await run(client, NEW, NEW_CREDIT);
      expect(rows[0]).toMatchObject({
        rip_image_url: NEW,
        rip_step: null,
        rip_credit: NEW_CREDIT,
        rip_status: status,
      });
      expect(rows[1]).toEqual(other);
      expect(sent).toHaveLength(1); // adresse, numéro et crédit dans la même écriture
    });

    it('même photo : adresse, crédit et numéro gardés', async () => {
      const rows = rowsWith(OLD, 7);
      const { client } = table(rows);
      await run(client, OLD);
      expect(rows[0]).toMatchObject({
        rip_image_url: OLD,
        rip_step: 7,
        rip_credit: CREDIT,
      });
    });

    const PROXY = `/imgproxy/rs:fit:800/plain/${STORED}@webp`;
    it.each([
      ['generee', `${STORED}?v=2`],
      ['modifiee', `${STORED}?v=2`],
      ['generee', `${PROXY}?v=2`],
      ['modifiee', `${PROXY}#x`],
    ])(
      'mention %s : gardée pour le même fichier (%s), retirée avec une autre photo',
      async (mention, url) => {
        const rows = rowsWith(STORED, 7);
        rows[0].rip_ai_mention = mention;
        const { client, sent } = table(rows);
        await run(client, url, NEW_CREDIT);
        expect(rows[0]).toMatchObject({
          rip_image_url: url,
          rip_ai_mention: mention,
        });
        expect(sent[0]).not.toHaveProperty('rip_ai_mention');
        await run(client, NEW, NEW_CREDIT);
        expect(rows[0].rip_ai_mention).toBeNull();
      },
    );

    it.each([undefined, null, [{ auteur: 'Auteur' }]])(
      'sans crédit complet (%j) : refus, la photo en place reste telle quelle',
      async (credit) => {
        const rows = rowsWith(OLD, 7);
        rows[0].rip_credit = null; // photo en ligne, auteur jamais renseigné
        const before = { ...rows[0] };
        const { client, sent } = table(rows);
        await expect(run(client, NEW, credit)).rejects.toThrow(
          BadRequestException,
        );
        expect(rows[0]).toEqual(before);
        expect(sent).toHaveLength(0);
      },
    );

    it('photo changée entre la lecture et l’écriture : conflit, rien d’écrasé', async () => {
      const rows = rowsWith(OLD, 7);
      const { client, sent, hooks } = table(rows);
      hooks.beforeWrite = () =>
        Object.assign(rows[0], {
          rip_image_url: 'autre',
          rip_step: 3,
          rip_credit: [],
        });
      await expect(run(client, NEW, NEW_CREDIT)).rejects.toThrow(
        ConflictException,
      );
      expect(rows[0]).toMatchObject({
        rip_image_url: 'autre',
        rip_step: 3,
        rip_credit: [],
      });
      expect(sent).toHaveLength(1);
    });

    it('colonne absente : l’erreur remonte, l’adresse seule n’est jamais écrite', async () => {
      const rows = rowsWith(OLD, 7);
      const { client, sent, hooks } = table(rows);
      const error = {
        code: 'PGRST204',
        message: "'rip_step' column not found",
      };
      hooks.writeError = error;
      await expect(run(client, NEW, NEW_CREDIT)).rejects.toBe(error);
      expect(rows[0]).toMatchObject({ rip_image_url: OLD, rip_credit: CREDIT });
      expect(sent).toEqual([
        expect.objectContaining({ rip_step: null, rip_credit: NEW_CREDIT }),
      ]);
    });

    it('photo introuvable', async () => {
      const { client, sent } = table(rowsWith(OLD, 7));
      await expect(run(client, NEW, NEW_CREDIT, false)).rejects.toThrow(
        NotFoundException,
      );
      expect(sent).toHaveLength(0);
    });
  },
);

it.each([{ rip_pg_alias: 'demarreur' }, { rip_slot_id: 'HERO_IMAGE' }])(
  'assignToR3Slot, ligne déplacée entre la lecture et l’écriture (%o) : conflit, rien d’écrit',
  async (moved) => {
    const rows = rowsWith(OLD, 7);
    const { client, sent, hooks } = table(rows);
    hooks.beforeWrite = () => Object.assign(rows[0], moved);
    const expected = [{ ...rows[0], ...moved }, { ...rows[1] }];
    await expect(ways[1].run(client, NEW, NEW_CREDIT)).rejects.toThrow(
      ConflictException,
    );
    expect(rows).toEqual(expected);
    expect(sent).toHaveLength(1);
  },
);

describe('Approbation R3', () => {
  const approve = (more: Partial<Row>) => {
    const rows = [{ ...rowsWith(OLD, null)[0], ...more }];
    const { client, sent, hooks } = table(rows);
    const service: R3ImagePromptService = Object.create(
      R3ImagePromptService.prototype,
    );
    Object.assign(service, { supabase: client });
    return { row: rows[0], sent, hooks, run: () => service.approvePrompt(1) };
  };

  it.each<Partial<Row>>([
    { rip_credit: null },
    { rip_credit: [{ auteur: 'Auteur' }] },
  ])(
    'photo en attente sans crédit valable (%j) : refus, rien d’écrit',
    async (more) => {
      const { sent, run } = approve(more);
      await expect(run()).rejects.toThrow(BadRequestException);
      expect(sent).toHaveLength(0);
    },
  );

  it.each<Partial<Row>>([
    {},
    { rip_credit: [] },
    { rip_image_url: null, rip_credit: null },
    // Déjà en ligne : le changement de statut ne la fait pas apparaître.
    { rip_status: 'exported', rip_credit: null },
  ])('approuvée : %j', async (more) => {
    const { row, run } = approve(more);
    await run();
    expect(row.rip_status).toBe('approved');
  });

  it('déjà approuvée sans crédit : rien d’écrit', async () => {
    const { sent, run } = approve({ rip_status: 'approved', rip_credit: null });
    await run();
    expect(sent).toHaveLength(0);
  });

  it.each([{ rip_image_url: NEW }, { rip_credit: null }])(
    'ligne changée pendant l’approbation (%j) : conflit',
    async (moved) => {
      const { row, hooks, run } = approve({});
      hooks.beforeWrite = () => Object.assign(row, moved);
      await expect(run()).rejects.toThrow(ConflictException);
      expect(row.rip_status).toBe('pending');
    },
  );
});

it('emplacement inconnu refusé avant toute écriture', async () => {
  const service = Object.create(RagImageManagementService.prototype);
  await expect(service.assignToR3Slot(NEW, 'cardan', 'X')).rejects.toThrow(
    BadRequestException,
  );
});

it('deux fichiers pour la même sélection : deux adresses, le premier reste intact', async () => {
  const stored = new Map<string, string>();
  const bucket = {
    upload: async (path: string, buffer: Buffer) => {
      stored.set(path, buffer.toString());
      return { data: { path }, error: null };
    },
    getPublicUrl: (path: string) => ({
      data: { publicUrl: `https://exemple.test/${path}` },
    }),
  };
  const rows = rowsWith(null, null);
  const { client } = table(rows);
  const service = Object.create(RagImageManagementService.prototype);
  Object.assign(service, {
    supabase: { ...client, storage: { from: () => bucket } },
    logger: { log: jest.fn(), error: jest.fn() },
  });
  const send = async (content: string, credit?: unknown) => {
    const file = { buffer: Buffer.from(content), mimetype: 'image/webp' };
    const { url } = await service.uploadGeneratedImage(
      '0123456789abcdef',
      file,
    );
    await service.assignToR3Slot(url, 'cardan', SLOT, credit);
    return url;
  };

  const first = await send('A', CREDIT);
  rows[0].rip_step = 3;
  expect(await send('A')).toBe(first); // même fichier : crédit et étape gardés
  expect(rows[0]).toMatchObject({ rip_credit: CREDIT, rip_step: 3 });

  const second = await send('B', NEW_CREDIT);
  expect(second).not.toBe(first);
  expect([...stored.values()]).toEqual(['A', 'B']);
  expect(rows[0]).toMatchObject({
    rip_image_url: second,
    rip_credit: NEW_CREDIT,
    rip_step: null,
  });
});
