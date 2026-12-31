// @vitest-environment node
/**
 * Étape téléphone de la sonde du parcours d'achat. Aucun réseau, aucun navigateur :
 * une page factice à trois écrans, dont chaque appui sur la barre du bas est compté.
 */
import { describe, expect, it, vi } from 'vitest';
import { runPhoneCheckout } from '../purchase-probe/purchase-path.probe';

vi.hoisted(() => {
  process.env.PURCHASE_PROBE_BYPASS_TOKEN = 'factice-'.repeat(5);
});
vi.mock('@playwright/test', () => {
  const must = (ok: boolean, message: string) => {
    if (!ok) throw new Error(message);
  };
  type Target = { shown: () => boolean; enabled?: () => boolean };
  return {
    test: { describe: () => undefined },
    expect: (target: Target, label: string) => ({
      toBeVisible: async () => must(target.shown(), label),
      toBeHidden: async () => must(!target.shown(), label),
      toBeAttached: async () => must(target.shown(), label),
      toBeEnabled: async () => must(target.enabled!(), label),
    }),
  };
});

interface Screen {
  button: string;
  address?: boolean;
  payment?: boolean;
  method?: boolean;
  disabled?: boolean;
}
const EMAIL: Screen = { button: 'Continuer la commande' };
const ADDRESS: Screen = { ...EMAIL, address: true };
const PAYMENT: Screen = { button: 'Payer 64,28 €', payment: true, method: true };

/** Page factice : chaque appui sur la barre affiche l'écran suivant, s'il existe. */
function phone(...screens: Screen[]) {
  const taps: string[] = [];
  const now = () => screens[Math.min(taps.length, screens.length - 1)];
  const field = (shown: () => boolean) => ({ shown, first: () => field(shown), fill: async () => undefined });
  const button = (name?: string | RegExp) => ({
    shown: () =>
      name === undefined || (typeof name === 'string' ? now().button === name : name.test(now().button)),
    enabled: () => !now().disabled,
    innerText: async () => now().button,
    click: async () => {
      taps.push(now().button);
    },
  });
  const page = {
    setViewportSize: async () => undefined,
    goto: async () => null,
    getByLabel: () => field(() => true),
    locator: (selector: string) => {
      if (selector.includes('firstName')) return field(() => !!now().address);
      if (selector.includes('paymentMethod')) return field(() => !!now().method);
      return field(() => !!now().address);
    },
    getByRole: (role: string) =>
      role === 'heading'
        ? field(() => !!now().payment)
        : { getByRole: (_: string, options?: { name: string | RegExp }) => button(options?.name) },
  };
  return { taps, run: () => runPhoneCheckout(page as unknown as Parameters<typeof runPhoneCheckout>[0]) };
}

describe('étape téléphone', () => {
  it('e-mail → adresse → paiement : deux appuis, jamais « Payer »', async () => {
    const { taps, run } = phone(EMAIL, ADDRESS, PAYMENT);
    await run();
    expect(taps).toEqual(['Continuer la commande', 'Continuer la commande']);
  });

  it.each<[string, Screen[], number, RegExp]>([
    [
      'tout affiché dès le départ, action inconnue',
      [{ button: 'Action inconnue', address: true, payment: true, method: true }],
      0,
      /adresse masquée/,
    ],
    ['action inconnue', [{ button: 'Action inconnue' }], 0, /« Action inconnue », attendu/],
    ['libellé approchant', [{ button: 'Continuer la commande maintenant' }], 0, /attendu/],
    ['« Payer » dès le départ', [{ button: 'Payer 64,28 €' }], 0, /« Payer 64,28 € », attendu/],
    ['« Payer » avant la section paiement', [EMAIL, { ...ADDRESS, button: 'Payer 64,28 €' }], 1, /adresse complète/],
    ['appui sans effet', [EMAIL], 1, /adresse ouverte/],
    ['adresse ouverte, paiement jamais ouvert', [EMAIL, ADDRESS, ADDRESS], 2, /paiement ouvert/],
    ['paiement affiché avant le second appui', [EMAIL, { ...ADDRESS, payment: true }], 1, /paiement masqué/],
    [
      'paiement sans action finale',
      [EMAIL, ADDRESS, { ...PAYMENT, button: 'Payer indisponible', disabled: true }],
      2,
      /son montant/,
    ],
    ['paiement sans choix', [EMAIL, ADDRESS, { ...PAYMENT, method: false }], 2, /choix du paiement/],
  ])('%s → échec', async (_, screens, taps, message) => {
    const checkout = phone(...screens);
    await expect(checkout.run()).rejects.toThrow(message);
    expect(checkout.taps).toHaveLength(taps);
    expect(checkout.taps.every((label) => label === 'Continuer la commande')).toBe(true);
  });
});
