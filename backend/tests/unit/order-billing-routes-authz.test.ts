/**
 * Mandat BM — frontière d'accès des routes de facturation.
 *
 * Admin `api/admin/orders/:orderId/billing/*` : AuthenticatedGuard +
 * PermissionsGuard, permission par route. Client `api/orders/:orderId/
 * invoice.pdf` : AuthenticatedGuard, propriétaire seul (contrôle dans le
 * service), 404 tant que le drapeau est éteint.
 *
 * La carte route → permission est EXHAUSTIVE : une route ajoutée sans
 * classement fait échouer le test.
 */
import 'reflect-metadata';
import {
  BadRequestException,
  NotFoundException,
  RequestMethod,
  ServiceUnavailableException,
  UnauthorizedException,
  type Type,
} from '@nestjs/common';
import { PATH_METADATA, METHOD_METADATA } from '@nestjs/common/constants';
import { AuthenticatedGuard } from '@auth/authenticated.guard';
import { PermissionsGuard } from '@auth/guards/permissions.guard';
import { REQUIRE_PERMISSION_KEY } from '../../src/auth/decorators/require-permission.decorator';
import {
  OrderBillingAdminController,
  OrderInvoiceCustomerController,
} from '../../src/modules/orders/controllers/order-billing.controller';

const GUARDS_METADATA = '__guards__';

function routes(controller: Type<unknown>) {
  const proto = controller.prototype as Record<string, unknown>;
  return Object.getOwnPropertyNames(proto)
    .filter(
      (n) =>
        n !== 'constructor' &&
        Reflect.getMetadata(METHOD_METADATA, proto[n] as object) !== undefined,
    )
    .map((n) => ({
      name: n,
      method: Reflect.getMetadata(METHOD_METADATA, proto[n] as object),
      path: Reflect.getMetadata(PATH_METADATA, proto[n] as object),
      permission: Reflect.getMetadata(
        REQUIRE_PERMISSION_KEY,
        proto[n] as object,
      ),
      guards: Reflect.getMetadata(GUARDS_METADATA, proto[n] as object),
    }));
}

describe('routes de facturation (mandat BM)', () => {
  it('admin : gardes de classe et permission par route (carte exhaustive)', () => {
    expect(
      Reflect.getMetadata(PATH_METADATA, OrderBillingAdminController),
    ).toBe('api/admin/orders');
    expect(
      Reflect.getMetadata(GUARDS_METADATA, OrderBillingAdminController),
    ).toEqual([AuthenticatedGuard, PermissionsGuard]);
    const table = routes(OrderBillingAdminController).map(
      ({ method, path, permission, guards }) => [
        method,
        path,
        permission,
        guards,
      ],
    );
    expect(table).toEqual([
      // Complément BM n° 2 : marques « paiement annulé / remboursé ».
      [RequestMethod.GET, 'billing/payment-voids', 'canValidate', undefined],
      [
        RequestMethod.GET,
        ':orderId/billing/payment-void',
        'canValidate',
        undefined,
      ],
      [RequestMethod.GET, ':orderId/billing', 'canMarkPaid', undefined],
      [
        RequestMethod.POST,
        ':orderId/billing/reduction',
        'canMarkPaid',
        undefined,
      ],
      [
        RequestMethod.POST,
        ':orderId/billing/supplement',
        'canCreateOrders',
        undefined,
      ],
      [
        RequestMethod.POST,
        ':orderId/billing/capture-state',
        'canMarkPaid',
        undefined,
      ],
      [
        RequestMethod.POST,
        ':orderId/billing/issue-invoice',
        'canShip',
        undefined,
      ],
      [
        RequestMethod.GET,
        ':orderId/billing/invoice.pdf',
        'canMarkPaid',
        undefined,
      ],
      // Mandat NB : avoirs.
      [
        RequestMethod.POST,
        ':orderId/billing/credit-notes',
        'canRefund',
        undefined,
      ],
      [
        RequestMethod.GET,
        ':orderId/billing/credit-notes/:file',
        'canMarkPaid',
        undefined,
      ],
    ]);
  });

  it('client : connecté obligatoire, trois routes en lecture', () => {
    expect(
      Reflect.getMetadata(PATH_METADATA, OrderInvoiceCustomerController),
    ).toBe('api/orders');
    expect(
      Reflect.getMetadata(GUARDS_METADATA, OrderInvoiceCustomerController),
    ).toEqual([AuthenticatedGuard]);
    expect(
      routes(OrderInvoiceCustomerController).map((r) => [r.method, r.path]),
    ).toEqual([
      [RequestMethod.GET, ':orderId/invoice'],
      [RequestMethod.GET, ':orderId/invoice.pdf'],
      [RequestMethod.GET, ':orderId/credit-notes/:file'],
    ]);
  });

  describe('client : comportement', () => {
    const res = () => {
      const headers: Record<string, string> = {};
      return {
        headers,
        setHeader: (k: string, v: string) => (headers[k] = v),
        send: jest.fn(),
      };
    };

    it('sans utilisateur : 401', async () => {
      const ctrl = new OrderInvoiceCustomerController({
        isEnabled: () => true,
        renderPdf: jest.fn(),
      } as never);
      await expect(
        ctrl.invoicePdf('ORD-1', {} as never, res() as never),
      ).rejects.toBeInstanceOf(UnauthorizedException);
      await expect(
        ctrl.creditNotePdf(
          'ORD-1',
          'F2026-000002.pdf',
          {} as never,
          res() as never,
        ),
      ).rejects.toBeInstanceOf(UnauthorizedException);
    });

    it('drapeau éteint : 404, aucun rendu', async () => {
      const renderPdf = jest.fn();
      const ctrl = new OrderInvoiceCustomerController({
        isEnabled: () => false,
        renderPdf,
      } as never);
      await expect(
        ctrl.invoicePdf(
          'ORD-1',
          { user: { id: 81500 } } as never,
          res() as never,
        ),
      ).rejects.toBeInstanceOf(NotFoundException);
      expect(renderPdf).not.toHaveBeenCalled();
    });

    it('documents : 401 sans utilisateur, sinon délégué avec ce client', async () => {
      const answer = { seller: {}, invoice: null, documents: [] };
      const findCustomerDocuments = jest.fn().mockResolvedValue(answer);
      const ctrl = new OrderInvoiceCustomerController({
        findCustomerDocuments,
      } as never);
      await expect(ctrl.invoice('ORD-1', {} as never)).rejects.toBeInstanceOf(
        UnauthorizedException,
      );
      await expect(
        ctrl.invoice('ORD-1', { user: { id: 81500 } } as never),
      ).resolves.toEqual(answer);
      expect(findCustomerDocuments).toHaveBeenCalledTimes(1);
      expect(findCustomerDocuments).toHaveBeenCalledWith('ORD-1', '81500');
    });

    it('avoir : le client connecté et le numéro sont passés au service', async () => {
      const renderPdf = jest.fn().mockResolvedValue({
        filename: 'avoir-F2026-000002.pdf',
        content: Buffer.from('%PDF-1.4'),
      });
      const ctrl = new OrderInvoiceCustomerController({
        isEnabled: () => true,
        renderPdf,
      } as never);
      const user = { user: { id: 81500 } } as never;
      await ctrl.creditNotePdf(
        'ORD-1',
        'F2026-000002.pdf',
        user,
        res() as never,
      );
      expect(renderPdf).toHaveBeenCalledWith('ORD-1', {
        ownerCustomerId: '81500',
        creditNumber: 'F2026-000002',
      });
      for (const file of ['F2026-000002', '../x.pdf', 'F1.pdf']) {
        await expect(
          ctrl.creditNotePdf('ORD-1', file, user, res() as never),
        ).rejects.toBeInstanceOf(NotFoundException);
      }
      expect(renderPdf).toHaveBeenCalledTimes(1);
    });

    it('panne de lecture : phrase simple, jamais le texte de la base', async () => {
      const panne = jest
        .fn()
        .mockRejectedValue(new Error('relation "__invoice_document" inconnue'));
      const ctrl = new OrderInvoiceCustomerController({
        isEnabled: () => true,
        findCustomerDocuments: panne,
        renderPdf: panne,
      } as never);
      const user = { user: { id: 81500 } } as never;
      for (const call of [
        () => ctrl.invoice('ORD-1', user),
        () => ctrl.invoicePdf('ORD-1', user, res() as never),
        () =>
          ctrl.creditNotePdf('ORD-1', 'F2026-000002.pdf', user, res() as never),
      ]) {
        const error = await call().catch((e) => e);
        expect(error).toBeInstanceOf(ServiceUnavailableException);
        expect(error.message).toMatch(/^Documents momentanément/);
        expect(JSON.stringify(error.getResponse())).not.toContain('relation');
      }
    });

    it('rend le PDF du client connecté (contrôle propriétaire délégué)', async () => {
      const renderPdf = jest.fn().mockResolvedValue({
        filename: 'facture-F2026-000001.pdf',
        content: Buffer.from('%PDF-1.4'),
      });
      const ctrl = new OrderInvoiceCustomerController({
        isEnabled: () => true,
        renderPdf,
      } as never);
      const r = res();
      await ctrl.invoicePdf(
        'ORD-1',
        { user: { id: 81500 } } as never,
        r as never,
      );
      expect(renderPdf).toHaveBeenCalledWith('ORD-1', {
        ownerCustomerId: '81500',
        creditNumber: undefined,
      });
      expect(r.headers['Content-Type']).toBe('application/pdf');
      expect(r.headers['Content-Disposition']).toBe(
        'attachment; filename="facture-F2026-000001.pdf"',
      );
      expect(r.headers['Cache-Control']).toBe('private, no-store');
    });
  });

  describe('admin : validation des saisies', () => {
    const billing = {
      recordReduction: jest.fn().mockResolvedValue({}),
      requestSupplement: jest.fn().mockResolvedValue({}),
      recordCaptureState: jest.fn().mockResolvedValue({}),
      issueCreditNote: jest.fn().mockResolvedValue({}),
    };
    const ctrl = new OrderBillingAdminController(billing as never);
    const req = { user: { id: 7 } } as never;

    beforeEach(() => jest.clearAllMocks());

    it('montant en euros (virgule ou point) → centimes, motif rogné', async () => {
      await ctrl.recordReduction(
        'ORD-1',
        { amountTtc: '12,5', reason: '  Moins cher  ' },
        req,
      );
      expect(billing.recordReduction).toHaveBeenCalledWith(
        'ORD-1',
        { amountTtcCents: 1250, reason: 'Moins cher' },
        '7',
      );
      await ctrl.requestSupplement(
        'ORD-1',
        { amountTtc: 9.99, reason: 'Plus cher' },
        req,
      );
      expect(billing.requestSupplement).toHaveBeenCalledWith(
        'ORD-1',
        { amountTtcCents: 999, reason: 'Plus cher' },
        '7',
      );
    });

    it.each([
      [{ amountTtc: '0', reason: 'abc' }],
      [{ amountTtc: '-5', reason: 'abc' }],
      [{ amountTtc: '1.234', reason: 'abc' }],
      [{ amountTtc: '12', reason: 'ab' }],
      [{ amountTtc: '12' }],
      [{ amountTtc: '12', reason: 'abc', extra: 1 }],
    ])('refuse %j (400 avant tout appel)', (body) => {
      expect(() => ctrl.recordReduction('ORD-1', body, req)).toThrow(
        BadRequestException,
      );
      expect(billing.recordReduction).not.toHaveBeenCalled();
    });

    it('état « captured » exige le montant encaissé', async () => {
      expect(() =>
        ctrl.recordCaptureState('ORD-1', { state: 'captured' }, req),
      ).toThrow(BadRequestException);
      expect(() =>
        ctrl.recordCaptureState('ORD-1', { state: 'paid' }, req),
      ).toThrow(BadRequestException);
      await ctrl.recordCaptureState(
        'ORD-1',
        {
          state: 'captured',
          capturedAmountTtc: '109,90',
          paymentMeans: 'paypal',
        },
        req,
      );
      expect(billing.recordCaptureState).toHaveBeenCalledWith(
        'ORD-1',
        {
          state: 'captured',
          capturedAmountCents: 10990,
          paymentMeans: 'paypal',
        },
        '7',
      );
    });

    const credit = {
      idempotencyKey: '00000000-0000-4000-8000-0000000000aa',
      lines: [{ lineId: 'F2026-000001-L002', quantity: 1 }],
      reason: ' pièce retournée ',
      refundedOn: '2026-12-30',
      refundMeans: 'card',
    };

    it('avoir : saisie transmise, « all » = tout ce qui reste', async () => {
      await ctrl.issueCreditNote('ORD-1', credit, req);
      expect(billing.issueCreditNote).toHaveBeenLastCalledWith(
        'ORD-1',
        { ...credit, reason: 'pièce retournée' },
        '7',
      );
      await ctrl.issueCreditNote('ORD-1', { ...credit, lines: 'all' }, req);
      expect(billing.issueCreditNote).toHaveBeenLastCalledWith(
        'ORD-1',
        { ...credit, reason: 'pièce retournée', lines: null },
        '7',
      );
    });

    it.each([
      [{ idempotencyKey: 'x' }],
      [{ idempotencyKey: undefined }],
      [{ lines: [] }],
      [{ lines: undefined }],
      [{ lines: [{ lineId: 'L1', quantity: 1 }] }],
      [{ lines: [{ lineId: 'F2026-000001-L002', quantity: 0 }] }],
      [{ lines: [{ lineId: 'F2026-000001-L002', quantity: 1.5 }] }],
      [{ reason: '  ' }],
      [{ refundedOn: '30/12/2026' }],
      [{ refundMeans: 'espèces' }],
      [{ amountTtc: '10' }],
    ])('avoir refusé (400 avant tout appel) : %j', (patch) => {
      expect(() =>
        ctrl.issueCreditNote('ORD-1', { ...credit, ...patch }, req),
      ).toThrow(BadRequestException);
      expect(billing.issueCreditNote).not.toHaveBeenCalled();
    });
  });
});
