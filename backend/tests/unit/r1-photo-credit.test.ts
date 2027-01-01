import {
  BadRequestException,
  ConflictException,
  NotFoundException,
} from '@nestjs/common';
import { AdminR1ImagePromptsController } from '../../src/modules/admin/controllers/admin-r1-image-prompts.controller';
import { R1ImagePromptService } from '../../src/modules/admin/services/r1-image-prompt.service';

const OLD = 'https://exemple.test/ancienne.webp';
const NEW = 'https://exemple.test/nouvelle.webp';
// Fichier du site : un paramètre n'y change pas la photo.
const STORED =
  'https://base.test/storage/v1/object/public/uploads/articles/ia.webp';
const credit = (auteur: string) => [
  {
    auteur,
    source: 'https://exemple.test/video',
    licence: 'CC BY',
    lien_licence: 'https://exemple.test/licence',
    retouchee: true,
  },
];
const CREDIT = credit('Auteur ancien');
const NEW_CREDIT = credit('Auteur nouveau');

/** Une photo en mémoire ; `update` n'écrit que les clés envoyées en JSON. */
function setup(
  url: string | null,
  rip_credit: object[] | null = CREDIT,
  selected = true,
  status = 'approved',
) {
  const row = {
    rip_id: 1,
    rip_pg_id: 13,
    rip_pg_alias: 'cardan',
    rip_slot_id: 'HERO',
    rip_image_url: url,
    rip_credit,
    rip_ai_mention: 'generee' as string | null,
    rip_selected: selected,
    rip_status: status as string | null,
  };
  const uploads: { path: string; upsert: boolean }[] = [];
  const hooks: {
    beforeWrite?: () => void;
    duringUpload?: () => void;
    writeError?: object;
    uploadError?: object;
  } = {};
  const writes: object[] = [];
  const from = () => {
    const filters: [string, unknown][] = [];
    let patch: object | undefined;
    // jsonb : comparé par son contenu.
    const match = () =>
      filters.every(([k, v]) => {
        const now = row[k as keyof typeof row];
        return k === 'rip_credit' && now
          ? JSON.stringify(now) === v
          : now === v;
      });
    const query = {
      select: () => query,
      update: (value: object) => {
        patch = JSON.parse(JSON.stringify(value));
        writes.push(value);
        return query;
      },
      eq: (key: string, value: unknown) => (filters.push([key, value]), query),
      filter: (key: string, op: string, value: unknown) => {
        expect(op).toBe(value === null ? 'is' : 'eq');
        filters.push([key, value]);
        return query;
      },
      maybeSingle: async () => {
        if (!patch) return { data: match() ? { ...row } : null, error: null };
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
      hooks.duringUpload?.();
      return { error: hooks.uploadError ?? null };
    },
    getPublicUrl: (path: string) => ({
      data: { publicUrl: `https://exemple.test/uploads/${path}` },
    }),
  };
  const service: R1ImagePromptService = Object.create(
    R1ImagePromptService.prototype,
  );
  const warn = jest.fn();
  Object.assign(service, {
    logger: { warn },
    supabase: { from, storage: { from: () => bucket } },
  });
  return { service, row, uploads, hooks, writes, warn };
}

const file = { buffer: Buffer.from(''), mimetype: 'image/webp' } as never;

describe('Photo R1 remplacée', () => {
  it.each([
    ['avec son auteur', OLD, NEW_CREDIT],
    ['personne à citer', OLD, []],
    ['première photo', null, NEW_CREDIT],
  ])('%s : adresse et crédit dans la même écriture', async (_, url, given) => {
    const { service, row, writes } = setup(url);
    await service.setImageUrl(1, NEW, given);
    expect(row).toMatchObject({ rip_image_url: NEW, rip_credit: given });
    expect(writes).toHaveLength(1);
  });

  it.each([
    ['absent', undefined],
    ['null', null],
    ['incomplet', [{ auteur: 'Auteur' }]],
  ])(
    'crédit %s : refus avant toute écriture et tout envoi, la photo en place reste',
    async (_, given) => {
      for (const existing of [CREDIT, null]) {
        const { service, row, writes, uploads } = setup(OLD, existing);
        const before = { ...row };
        await expect(service.setImageUrl(1, NEW, given)).rejects.toThrow(
          BadRequestException,
        );
        await expect(service.uploadAndSetImage(1, file, given)).rejects.toThrow(
          BadRequestException,
        );
        expect(row).toEqual(before);
        expect(writes).toHaveLength(0);
        expect(uploads).toHaveLength(0);
      }
    },
  );

  it('photo changée entre la lecture et l’écriture : conflit, rien d’écrasé', async () => {
    const { service, row, hooks } = setup(OLD);
    hooks.beforeWrite = () =>
      Object.assign(row, { rip_image_url: 'autre', rip_credit: [] });
    await expect(service.setImageUrl(1, NEW, NEW_CREDIT)).rejects.toThrow(
      ConflictException,
    );
    expect(row).toMatchObject({ rip_image_url: 'autre', rip_credit: [] });
  });

  it('photo changée pendant l’envoi du fichier : conflit, fichier signalé', async () => {
    const { service, row, uploads, hooks, writes, warn } = setup(OLD);
    hooks.duringUpload = () =>
      Object.assign(row, { rip_image_url: 'autre', rip_credit: [] });
    await expect(
      service.uploadAndSetImage(1, file, NEW_CREDIT),
    ).rejects.toThrow(ConflictException);
    expect(row).toMatchObject({ rip_image_url: 'autre', rip_credit: [] });
    expect(writes).toHaveLength(1);
    expect(warn).toHaveBeenCalledWith(expect.stringContaining(uploads[0].path));
  });

  it('envoi d’un fichier : adresse neuve et crédit fourni, jamais l’ancien fichier', async () => {
    const { service, row, uploads } = setup(OLD);
    const now = jest.spyOn(Date, 'now');
    now.mockReturnValue(1);
    await service.uploadAndSetImage(1, file, CREDIT);
    now.mockReturnValue(2);
    await service.uploadAndSetImage(1, file, NEW_CREDIT);
    now.mockRestore();
    expect(uploads).toEqual([
      { path: 'articles/gammes-produits/r1/cardan-1.webp', upsert: false },
      { path: 'articles/gammes-produits/r1/cardan-2.webp', upsert: false },
    ]);
    expect(row.rip_image_url).toContain('cardan-2.webp');
    expect(row.rip_credit).toEqual(NEW_CREDIT);
  });

  it.each(['uploadError', 'writeError'] as const)(
    '%s : l’erreur remonte, l’ancienne photo garde son auteur',
    async (panne) => {
      const { service, row, hooks } = setup(OLD);
      hooks[panne] = { message: 'panne' };
      await expect(
        service.uploadAndSetImage(1, file, NEW_CREDIT),
      ).rejects.toMatchObject({ message: 'panne' });
      expect(row).toMatchObject({ rip_image_url: OLD, rip_credit: CREDIT });
    },
  );
});

describe('Mention d’une image créée ou modifiée par IA', () => {
  const PROXY = `/imgproxy/rs:fit:800/plain/${STORED}@webp`;
  it.each([
    ['generee', `${STORED}?v=2`],
    ['modifiee', `${STORED}?v=2`],
    ['generee', `${PROXY}?v=2`],
    ['modifiee', `${PROXY}#x`],
  ])(
    '%s : gardée quand le même fichier revient par %s',
    async (mention, url) => {
      const { service, row, writes } = setup(STORED);
      row.rip_ai_mention = mention;
      await service.setImageUrl(1, url, NEW_CREDIT);
      expect(row).toMatchObject({
        rip_image_url: url,
        rip_ai_mention: mention,
      });
      expect(writes[0]).not.toHaveProperty('rip_ai_mention');
    },
  );

  it('retirée avec une vraie autre photo, dans la même écriture', async () => {
    const { service, row, writes } = setup(OLD);
    await service.setImageUrl(1, NEW, NEW_CREDIT);
    expect(row.rip_ai_mention).toBeNull();
    expect(writes).toHaveLength(1);
  });

  // L’envoi crée toujours un fichier neuf : la mention de l’ancien ne le suit pas.
  it('retirée par l’envoi d’un fichier, dans la même écriture', async () => {
    const { service, row, writes } = setup(OLD);
    await service.uploadAndSetImage(1, file, NEW_CREDIT);
    expect(row.rip_ai_mention).toBeNull();
    expect(writes).toHaveLength(1);
  });
});

describe('Bouton « Activer »', () => {
  it('la photo affichée : choisie, sans réécrire adresse ni crédit', async () => {
    const { service, row, writes } = setup(OLD, CREDIT, false);
    await service.selectImage(1, OLD);
    expect(row).toMatchObject({
      rip_image_url: OLD,
      rip_credit: CREDIT,
      rip_selected: true,
    });
    expect(writes[0]).not.toHaveProperty('rip_image_url');
    expect(writes[0]).not.toHaveProperty('rip_credit');
  });

  it('adresse périmée à l’écran : conflit, la nouvelle photo garde tout', async () => {
    const { service, row, writes } = setup(NEW, NEW_CREDIT, false);
    const before = { ...row };
    await expect(service.selectImage(1, OLD)).rejects.toThrow(
      ConflictException,
    );
    expect(row).toEqual(before);
    expect(writes).toHaveLength(0);
  });

  it('photo changée juste avant l’écriture : conflit, rien d’écrasé', async () => {
    const { service, row, hooks } = setup(OLD, CREDIT, false);
    hooks.beforeWrite = () => Object.assign(row, { rip_image_url: NEW });
    await expect(service.selectImage(1, OLD)).rejects.toThrow(
      ConflictException,
    );
    expect(row).toMatchObject({ rip_image_url: NEW, rip_selected: false });
  });

  it('crédit inconnu : refus, rien d’écrit', async () => {
    const { service, writes } = setup(OLD, null, false);
    await expect(service.selectImage(1, OLD)).rejects.toThrow(
      BadRequestException,
    );
    expect(writes).toHaveLength(0);
  });

  it('une autre photo déjà choisie : conflit, une seule écriture tentée', async () => {
    const { service, row, hooks, writes } = setup(OLD, CREDIT, false);
    const before = { ...row };
    hooks.writeError = {
      code: '23505',
      message: 'uq_r1_selected_per_page_slot',
    };
    await expect(service.selectImage(1, OLD)).rejects.toThrow(
      ConflictException,
    );
    expect(row).toEqual(before);
    expect(writes).toHaveLength(1);
  });

  it('crédit que la page rejetterait : refus, rien d’écrit', async () => {
    const bad = [{ ...CREDIT[0], source: 'https://exemple.test/a b' }];
    const { service, writes } = setup(OLD, bad, false);
    await expect(service.selectImage(1, OLD)).rejects.toThrow(
      BadRequestException,
    );
    expect(writes).toHaveLength(0);
  });

  it('personne à citer : acceptée', async () => {
    const { service, row } = setup(OLD, [], false);
    await service.selectImage(1, OLD);
    expect(row.rip_selected).toBe(true);
  });

  it('crédit retiré juste avant l’écriture : conflit', async () => {
    const { service, row, hooks } = setup(OLD, CREDIT, false);
    hooks.beforeWrite = () => Object.assign(row, { rip_credit: null });
    await expect(service.selectImage(1, OLD)).rejects.toThrow(
      ConflictException,
    );
    expect(row.rip_selected).toBe(false);
  });

  it('photo introuvable', async () => {
    const { service } = setup(OLD);
    await expect(service.selectImage(9, OLD)).rejects.toThrow(
      NotFoundException,
    );
  });
});

describe('Approbation R1', () => {
  it.each([
    ['inconnu', null],
    ['rejeté par la page', [{ auteur: 'Auteur' }]],
  ])('photo en attente, crédit %s : refus, rien d’écrit', async (_, given) => {
    const { service, writes } = setup(OLD, given, false, 'pending');
    await expect(service.approvePrompt(1)).rejects.toThrow(BadRequestException);
    expect(writes).toHaveLength(0);
  });

  // La page gamme ne lit que « approved » : « exported » n'y est pas en ligne.
  it.each<[string, object[] | null]>([
    ['inconnu', null],
    ['rejeté par la page', [{ auteur: 'Auteur' }]],
  ])(
    'photo « exported », crédit %s : refus, rien d’écrit',
    async (_, given) => {
      const { service, row, writes } = setup(OLD, given, false, 'exported');
      await expect(service.approvePrompt(1)).rejects.toThrow(
        BadRequestException,
      );
      expect(writes).toHaveLength(0);
      expect(row.rip_status).toBe('exported');
    },
  );

  it.each<[string, object[]]>([
    ['son auteur', CREDIT],
    ['personne à citer', []],
  ])('photo « exported », crédit connu (%s) : approuvée', async (_, given) => {
    const { service, row } = setup(OLD, given, false, 'exported');
    await service.approvePrompt(1);
    expect(row.rip_status).toBe('approved');
  });

  it.each([
    ['photo avec son auteur', OLD, CREDIT],
    ['photo sans personne à citer', OLD, []],
    ['consigne sans photo', null, null],
  ])('%s : approuvée', async (_, url, given) => {
    const { service, row } = setup(url, given, false, 'pending');
    await service.approvePrompt(1);
    expect(row).toMatchObject({ rip_status: 'approved', rip_credit: given });
  });

  it('photo déjà approuvée sans crédit : rien d’écrit, sa date ne change pas', async () => {
    const { service, writes } = setup(OLD, null, false);
    await expect(service.approvePrompt(1)).resolves.toEqual({ success: true });
    expect(writes).toHaveLength(0);
  });

  it.each([
    ['photo ajoutée', null, null, { rip_image_url: NEW }],
    ['photo changée', OLD, CREDIT, { rip_image_url: NEW }],
    ['crédit retiré', OLD, CREDIT, { rip_credit: null }],
  ])('%s pendant l’approbation : conflit', async (_, url, given, moved) => {
    const { service, row, hooks } = setup(url, given, false, 'pending');
    hooks.beforeWrite = () => Object.assign(row, moved);
    await expect(service.approvePrompt(1)).rejects.toThrow(ConflictException);
    expect(row.rip_status).toBe('pending');
  });
});

describe('Envoi depuis l’administration', () => {
  it('lit le crédit du formulaire, refuse un JSON illisible', async () => {
    const { service, row } = setup(OLD);
    const controller = new AdminR1ImagePromptsController(service);
    await expect(
      controller.uploadImage('1', file, { credit: '{' }),
    ).rejects.toThrow(BadRequestException);
    await expect(controller.uploadImage('1', file, {})).rejects.toThrow(
      BadRequestException,
    );
    expect(row.rip_image_url).toBe(OLD);
    await controller.uploadImage('1', file, {
      credit: JSON.stringify(NEW_CREDIT),
    });
    expect(row.rip_credit).toEqual(NEW_CREDIT);
  });
});
