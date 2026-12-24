/**
 * 📦 CONTRÔLEUR ORDERS UNIFIÉ
 *
 * Contrôleur principal consolidé pour toutes les opérations liées aux commandes.
 * Remplace 6 contrôleurs obsolètes pour une architecture claire et maintenable.
 *
 * Architecture organisée en 2 sections :
 * 1. Routes CLIENT  : Authentification utilisateur (AuthenticatedGuard)
 * 2. Routes ADMIN   : Authentification + privilèges admin (IsAdminGuard)
 *
 * Routes :
 * - Client  : /api/orders/* (AuthenticatedGuard)
 * - Admin   : /api/orders/admin/* (AuthenticatedGuard + IsAdminGuard)
 *
 * Classification exhaustive des accès : backend/tests/unit/orders-routes-authz.test.ts
 */

import {
  Controller,
  Get,
  Post,
  Patch,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
  Logger,
  HttpStatus,
  HttpCode,
  ParseIntPipe,
  Req,
  BadRequestException,
  NotFoundException,
  ConflictException,
  ForbiddenException,
} from '@nestjs/common';
import { DomainConflictException, ErrorCodes } from '@common/exceptions';
import { Request as ExpressRequest } from 'express';
import * as crypto from 'crypto';
import {
  ApiTags,
  ApiOperation,
  ApiParam,
  ApiQuery,
  ApiResponse,
  ApiBearerAuth,
} from '@nestjs/swagger';
import { AuthenticatedGuard } from '@auth/authenticated.guard';
import { IsAdminGuard } from '@auth/is-admin.guard';
import { isValidEmail } from '@common/utils/email-validation.util';
import { OptionalAuthGuard } from '../../../auth/guards/optional-auth.guard';
import { AuthService } from '../../../auth/auth.service';
import { MailService } from '../../../services/mail.service';
import { CacheService } from '@cache/cache.service';
import {
  OrdersService,
  CreateOrderData,
  OrderFilters,
  computeOrderFingerprint,
  getCustomerCancelRefusal,
} from '../services/orders.service';
import { OrderBillingService } from '../services/order-billing.service';
import { orderFulfilment, type OrderStatusCode } from '@repo/domain-commerce';

/** Query parameters for order listing */
interface OrderListQuery {
  page?: string;
  limit?: string;
  status?: string;
  year?: string;
  startDate?: string;
  endDate?: string;
  customerId?: string;
}

/** Express session with Passport data */
interface PassportSession {
  passport?: { user?: { id: string } };
}

/** Authenticated request with user and session data */
type AuthenticatedRequest = ExpressRequest & {
  user?: {
    id?: string;
    id_utilisateur?: string;
    email?: string;
    [key: string]: unknown;
  };
};

/** Helper to extract userId from Passport-augmented request */
function getUserId(req: AuthenticatedRequest): string | undefined {
  const session = req.session as unknown as PassportSession | undefined;
  return req.user?.id || session?.passport?.user?.id;
}

/** Colonnes d'une commande rendues à son client : celles que ses écrans lisent. */
const CUSTOMER_ORDER_FIELDS = [
  'ord_id',
  'ord_ords_id',
  'ord_is_pay',
  'ord_date',
  'ord_amount_ht',
  'ord_amount_ttc',
  'ord_tva',
  'ord_shipping_fee_ttc',
  'ord_total_ttc',
  'ord_tracking',
  'ord_tracking_url',
] as const;

/** Colonnes d'une ligne de commande rendues au client. */
const CUSTOMER_LINE_FIELDS = [
  'orl_id',
  'orl_pg_id',
  'orl_pg_name',
  'orl_art_ref',
  'orl_art_quantity',
  'orl_art_price_sell_unit_ttc',
  'orl_art_price_sell_ttc',
  'orl_orls_id',
] as const;

/**
 * Colonnes ajoutées par `GET /api/orders/:id?view=invoice` : la facture les
 * affiche. Aucune autre route du client ne les rend.
 */
const CUSTOMER_INVOICE_FIELDS = [
  'ord_parent',
  'ord_date_pay',
  'ord_deposit_ttc',
] as const;

function pickFields(
  source: unknown,
  fields: readonly string[],
): Record<string, unknown> {
  const row = (source ?? {}) as Record<string, unknown>;
  const picked: Record<string, unknown> = {};
  for (const field of fields) {
    if (field in row) picked[field] = row[field];
  }
  return picked;
}

/**
 * Vue d'une commande pour son client.
 *
 * `OrdersService.getOrderById` et `listOrders` lisent toutes les colonnes :
 * c'est la lecture de l'administration. Les routes du client rendent cette
 * liste fermée (une colonne ajoutée en base n'y entre pas d'elle-même) :
 * champs lus par `frontend/app/services/orders.server.ts` et, pour le
 * paiement, par `frontend/app/services/order.server.ts` (`ord_id`,
 * `ord_total_ttc`, `ord_is_pay`, `customer.cst_mail`).
 */
function toCustomerOrderView(order: unknown): Record<string, unknown> {
  const source = (order ?? {}) as Record<string, unknown>;
  const view = pickFields(source, CUSTOMER_ORDER_FIELDS);
  if (Array.isArray(source.lines)) {
    view.lines = source.lines.map((line) =>
      pickFields(line, CUSTOMER_LINE_FIELDS),
    );
  }
  const mail = (source.customer as Record<string, unknown> | null | undefined)
    ?.cst_mail;
  if (mail) view.customer = { cst_mail: mail };
  if (Array.isArray(source.statusHistory)) {
    view.statusHistory = source.statusHistory;
  }
  return view;
}

@ApiTags('orders')
@Controller('api/orders')
export class OrdersController {
  private readonly logger = new Logger(OrdersController.name);

  constructor(
    private readonly ordersService: OrdersService,
    private readonly authService: AuthService,
    private readonly mailService: MailService,
    private readonly cacheService: CacheService,
    private readonly billing: OrderBillingService,
  ) {}

  /**
   * Vérifie l'idempotency key : insert + gestion conflit PK.
   * Retourne { existing: orderId } si la clé existe déjà avec même fingerprint.
   * Lève ConflictException si processing ou fingerprint différent.
   * Retourne null si la clé est nouvelle et prête.
   */
  private async checkIdempotency(
    idempotencyKey: string,
    fingerprint: string,
  ): Promise<{ existing: string } | null> {
    const supabase = this.ordersService.getSupabaseClient();

    // Tenter l'insert — la contrainte PK protège contre la concurrence
    const { error: insertError } = await supabase
      .from('order_idempotency')
      .insert({
        idempotency_key: idempotencyKey,
        order_id: null,
        fingerprint,
        status: 'processing',
      });

    if (insertError?.code === '23505') {
      // Conflit PK = clé déjà utilisée → lire l'existant
      const { data: existing } = await supabase
        .from('order_idempotency')
        .select('order_id, status, fingerprint')
        .eq('idempotency_key', idempotencyKey)
        .single();

      // Vérifier que le fingerprint correspond (v4 CRITIQUE)
      if (existing && existing.fingerprint !== fingerprint) {
        this.logger.warn('Idempotency key reused with different payload', {
          key: idempotencyKey.slice(0, 8),
          existingFp: existing.fingerprint.slice(0, 8),
          newFp: fingerprint.slice(0, 8),
        });
        throw new ConflictException(
          'Idempotency key already used with different order payload',
        );
      }

      if (existing?.status === 'completed' && existing.order_id) {
        this.logger.log('idempotency', {
          key: idempotencyKey.slice(0, 8),
          status: 'conflict_same',
          orderId: existing.order_id,
        });
        return { existing: existing.order_id };
      }
      if (existing?.status === 'processing') {
        throw new ConflictException(
          'Commande en cours de traitement, réessayez dans quelques secondes',
        );
      }
      // status === 'failed' → supprimer et recréer
      await supabase
        .from('order_idempotency')
        .delete()
        .eq('idempotency_key', idempotencyKey)
        .eq('status', 'failed');
      await supabase.from('order_idempotency').insert({
        idempotency_key: idempotencyKey,
        order_id: null,
        fingerprint,
        status: 'processing',
      });
    } else if (insertError) {
      throw insertError;
    }

    this.logger.log('idempotency', {
      key: idempotencyKey.slice(0, 8),
      fingerprint: fingerprint.slice(0, 8),
      status: 'insert',
    });
    return null;
  }

  /**
   * Marque la clé d'idempotence comme completed ou failed.
   */
  private async finalizeIdempotency(
    idempotencyKey: string,
    orderId: string | null,
    status: 'completed' | 'failed',
  ): Promise<void> {
    const supabase = this.ordersService.getSupabaseClient();
    await supabase
      .from('order_idempotency')
      .update({
        order_id: orderId,
        status,
        updated_at: new Date().toISOString(),
      })
      .eq('idempotency_key', idempotencyKey);
  }

  /**
   * Génère un token de reprise paiement stocké en DB.
   */
  private async generateResumeToken(orderId: string): Promise<string> {
    const supabase = this.ordersService.getSupabaseClient();
    const token = crypto.randomBytes(24).toString('hex');
    await supabase.from('order_resume_tokens').insert({
      order_id: orderId,
      token,
      expires_at: new Date(Date.now() + 2 * 60 * 60 * 1000).toISOString(),
    });
    return token;
  }

  // ═══════════════════════════════════════════════════════════════════════
  // 🔵 SECTION 1: ROUTES CLIENT (Authentification requise)
  // ═══════════════════════════════════════════════════════════════════════

  /**
   * 📋 Lister les commandes de l'utilisateur connecté
   * GET /api/orders
   */
  @Get()
  @UseGuards(AuthenticatedGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: "Lister les commandes de l'utilisateur" })
  @ApiQuery({ name: 'page', required: false, example: 1 })
  @ApiQuery({ name: 'limit', required: false, example: 10 })
  @ApiQuery({ name: 'status', required: false, example: '6' })
  @ApiQuery({ name: 'year', required: false, example: '2025' })
  @ApiResponse({ status: 200, description: 'Liste des commandes' })
  async listMyOrders(
    @Query() query: OrderListQuery,
    @Req() req: AuthenticatedRequest,
  ) {
    try {
      const userId = getUserId(req);

      if (!userId) {
        throw new BadRequestException('Utilisateur non authentifié');
      }

      this.logger.log(`Listing orders for user ${userId}`);

      const filters: OrderFilters = {
        customerId: userId,
        status: query.status ? parseInt(query.status) : undefined,
        startDate: query.year
          ? new Date(`${query.year}-01-01`)
          : query.startDate
            ? new Date(query.startDate)
            : undefined,
        endDate: query.year
          ? new Date(`${query.year}-12-31`)
          : query.endDate
            ? new Date(query.endDate)
            : undefined,
        page: query.page ? parseInt(query.page) : 1,
        limit: query.limit ? parseInt(query.limit) : 10,
      };

      const { data, pagination } = await this.ordersService.listOrders(filters);
      if (!this.billing.isEnabled())
        return { data: data.map(toCustomerOrderView), pagination };
      return {
        data: data.map((o) => ({
          ...toCustomerOrderView(o),
          // Mandat BM : « Expédiée » / « Livrée » lus par ORDER_FULFILMENT_STATUS.
          fulfilment: orderFulfilment(
            o as Parameters<typeof orderFulfilment>[0],
          ),
        })),
        pagination,
        // La page du compte filtre et compte alors sur les statuts 7 et 8.
        fulfilmentStatuses: true,
      };
    } catch (error) {
      this.logger.error('Error listing user orders:', error);
      throw error;
    }
  }

  /**
   * 📖 Récupérer une commande spécifique
   * GET /api/orders/:id
   */
  @Get(':id')
  @UseGuards(OptionalAuthGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Récupérer une commande par ID' })
  @ApiParam({ name: 'id', description: 'ID de la commande (string)' })
  @ApiQuery({
    name: 'view',
    required: false,
    description: "'invoice' : ajoute les champs affichés par la facture",
  })
  @ApiResponse({ status: 200, description: 'Détails de la commande' })
  @ApiResponse({ status: 404, description: 'Commande non trouvée' })
  async getOrderById(
    @Param('id') orderId: string,
    @Req() req: AuthenticatedRequest,
    @Query('view') view?: string,
  ) {
    try {
      const userId = getUserId(req);
      this.logger.log(
        `Getting order ${orderId} for user ${userId || 'guest-session'}`,
      );

      const order = await this.ordersService.getOrderById(orderId);

      if (!order) {
        throw new NotFoundException('Commande non trouvée');
      }

      // Ownership check: user must own the order
      if (userId) {
        const orderCustomerId = String(order.ord_cst_id);
        const requestUserId = String(userId);
        if (orderCustomerId !== requestUserId) {
          this.logger.warn(
            `Access denied: user ${requestUserId} tried to access order ${orderId} owned by ${orderCustomerId}`,
          );
          throw new NotFoundException('Commande non trouvée');
        }
      } else {
        this.logger.warn(`Unauthenticated access attempt for order ${orderId}`);
        throw new NotFoundException('Commande non trouvée');
      }

      const data: Record<string, unknown> = {
        ...toCustomerOrderView(order),
        customer_can_cancel: getCustomerCancelRefusal(order) === null,
        // Mandat BM : « Expédiée » / « Livrée » lus par ORDER_FULFILMENT_STATUS.
        ...(this.billing.isEnabled()
          ? { fulfilment: orderFulfilment(order) }
          : {}),
      };
      if (view === 'invoice') {
        Object.assign(
          data,
          pickFields(order, CUSTOMER_INVOICE_FIELDS),
          await this.ordersService.getInvoiceAddresses(order),
        );
      }
      return {
        success: true,
        data,
        timestamp: new Date().toISOString(),
      };
    } catch (error) {
      this.logger.error(`Error getting order ${orderId}:`, error);
      throw error;
    }
  }

  /**
   * 🆕 Créer une nouvelle commande
   * POST /api/orders
   */
  @Post()
  @UseGuards(AuthenticatedGuard)
  @ApiBearerAuth()
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({ summary: 'Créer une nouvelle commande' })
  @ApiResponse({ status: 201, description: 'Commande créée avec succès' })
  @ApiResponse({ status: 400, description: 'Données invalides' })
  async createOrder(
    @Body() orderData: CreateOrderData,
    @Req() req: AuthenticatedRequest,
  ) {
    const { idempotencyKey, gaClientId } = orderData;
    // Avant le `try` : une adresse refusée n'écrit rien, idempotence comprise.
    this.ordersService.assertDeliverable(orderData.shippingAddress);
    try {
      const userId = getUserId(req);
      if (!userId) {
        throw new BadRequestException('Utilisateur non authentifié');
      }

      this.logger.log(`Creating order for user ${userId}`);

      const dataWithUserId = { ...orderData, customerId: userId };

      // Idempotence : vérifier si la clé existe déjà
      if (idempotencyKey) {
        const fp = computeOrderFingerprint(dataWithUserId);
        const existing = await this.checkIdempotency(idempotencyKey, fp);
        if (existing) {
          const resumeToken = await this.generateResumeToken(existing.existing);
          // Même shape que le happy path : le checkout construit le redirect
          // Paybox depuis CETTE réponse (total + customer.cst_mail), sans
          // re-GET /api/orders/:id — le cookie de l'action peut être invalide
          // après régénération de session (INC tunnel paiement 2026-05→07).
          const existingOrder = await this.ordersService.getOrderById(
            existing.existing,
          );
          return { ...toCustomerOrderView(existingOrder), resumeToken };
        }
      }

      const order = await this.ordersService.createOrder(dataWithUserId);
      const orderId =
        (order as Record<string, unknown>)?.ord_id ||
        ((order as Record<string, unknown>)?.data as Record<string, unknown>)
          ?.ord_id;

      // Finaliser idempotence + ga_client_id + resume token
      if (idempotencyKey && orderId) {
        await this.finalizeIdempotency(
          idempotencyKey,
          orderId as string,
          'completed',
        );
      }
      // Persist GA4 client id + first-party landing attribution (Étape 0).
      const landing = req.session?.landing;
      if ((gaClientId || landing) && orderId) {
        const sb = this.ordersService.getSupabaseClient();
        const patch: Record<string, unknown> = {};
        if (gaClientId) patch.ga_client_id = gaClientId;
        if (landing) {
          patch.landing_source = landing.source;
          patch.landing_path = landing.path;
          patch.landing_first_seen_at = landing.firstSeenAt;
        }
        await sb.from('___xtr_order').update(patch).eq('ord_id', orderId);
      }
      // Observabilité seule (aucun changement de flux). `attribution_capture_missing`
      // = présence/absence d'attribution sur une commande AUTHENTIFIÉE. Le ratio
      // absent/(present+absent) sur ces commandes est un indicateur de perte
      // GLOBALE de capture d'attribution — PAS une mesure causale « no-JS » : une
      // absence peut venir d'un beacon non livré, d'un cookie bloqué, d'une
      // session expirée, d'une nav avant capture, d'une erreur réseau, etc.
      if (orderId) {
        this.logger.log(
          `[attribution_capture] scope=auth_order landing=${landing ? 'present' : 'absent'}`,
        );
      }
      let resumeToken: string | undefined;
      if (orderId) {
        resumeToken = await this.generateResumeToken(orderId as string);
      }

      return { ...toCustomerOrderView(order), resumeToken };
    } catch (error) {
      this.logger.error('Error creating order:', error);
      if (idempotencyKey) {
        await this.finalizeIdempotency(idempotencyKey, null, 'failed').catch(
          () => {},
        );
      }
      throw error;
    }
  }

  /**
   * 🆕 Guest checkout - Créer commande sans compte
   * POST /api/orders/guest
   */
  @Post('guest')
  @UseGuards(OptionalAuthGuard)
  @HttpCode(HttpStatus.CREATED)
  @ApiOperation({
    summary: "Créer une commande en tant qu'invité (guest checkout)",
  })
  @ApiResponse({ status: 201, description: 'Commande créée avec succès' })
  @ApiResponse({ status: 400, description: 'Email invalide' })
  @ApiResponse({
    status: 409,
    description:
      'Un compte existe déjà avec cet email (code USER.DUPLICATE_EMAIL) : connexion requise',
  })
  async createGuestOrder(
    @Body() body: CreateOrderData & { guestEmail?: string },
    @Req() req: AuthenticatedRequest,
  ) {
    const { idempotencyKey, gaClientId } = body;
    // Avant le `try` : une adresse refusée ne crée ni compte ni idempotence.
    this.ordersService.assertDeliverable(body.shippingAddress);
    try {
      // Si déjà authentifié, déléguer au flow normal
      const existingUserId = getUserId(req);
      if (existingUserId) {
        this.logger.log(
          `Guest checkout: user already authenticated (${existingUserId}), delegating to normal flow`,
        );
        return this.createOrder(body, req);
      }

      const { guestEmail: rawGuestEmail, ...orderData } = body;
      // Même normalisation que les RPC d'authentification (lower(trim(email))) :
      // la vérification d'existence, le compte créé et l'email d'activation
      // portent tous la même adresse canonique.
      const guestEmail =
        typeof rawGuestEmail === 'string'
          ? rawGuestEmail.trim().toLowerCase()
          : '';

      if (!isValidEmail(guestEmail)) {
        throw new BadRequestException('Adresse email invalide');
      }

      // Idempotence guest : vérifier AVANT création de compte
      if (idempotencyKey) {
        const fp = computeOrderFingerprint({
          ...orderData,
          customerId: guestEmail,
          guestEmail,
        } as CreateOrderData);
        const existing = await this.checkIdempotency(idempotencyKey, fp);
        if (existing) {
          const resumeToken = await this.generateResumeToken(existing.existing);
          // Même shape que le happy path : le checkout construit le redirect
          // Paybox depuis CETTE réponse (total + customer.cst_mail), sans
          // re-GET /api/orders/:id — un invité n'a pas de session authentifiée.
          const existingOrder = await this.ordersService.getOrderById(
            existing.existing,
          );
          return { ...toCustomerOrderView(existingOrder), resumeToken };
        }
      }

      // Un email déjà associé à un compte ne passe jamais par le parcours
      // invité : saisir une adresse ne prouve pas qu'on la possède. Le client
      // se connecte (le checkout affiche le formulaire de connexion sur ce
      // code) et commande depuis son compte. Vérification fail-closed : une
      // erreur technique remonte, elle n'est jamais lue comme « email libre ».
      if (await this.authService.isEmailRegistered(guestEmail)) {
        this.logger.log('guest_checkout outcome=email_conflict');
        throw new DomainConflictException({
          code: ErrorCodes.USER.DUPLICATE_EMAIL,
          message:
            'Un compte existe déjà avec cet email. Connectez-vous pour finaliser votre commande.',
        });
      }

      // Lignes vérifiées AVANT la création du compte : une commande refusée
      // (article, quantité, tarif) ne doit pas laisser un compte sans commande,
      // qui renverrait ensuite ce client vers la connexion.
      await this.ordersService.lignesAuTarifEnVigueur(orderData.orderLines);

      // Nouveau client : compte créé avec un mot de passe aléatoire, activé
      // par le lien envoyé à l'adresse saisie. Aucune session n'est ouverte
      // ici : la possession de l'email n'est prouvée qu'à l'activation.
      const guestFirstName =
        orderData.billingAddress?.firstName ||
        orderData.shippingAddress?.firstName ||
        'Client';
      const guestLastName =
        orderData.billingAddress?.lastName ||
        orderData.shippingAddress?.lastName ||
        '';
      const newUser = await this.authService.register({
        email: guestEmail,
        password: crypto.randomBytes(32).toString('hex'),
        firstName: guestFirstName,
        lastName: guestLastName,
      });
      this.logger.log(
        `guest_checkout outcome=account_created user=${newUser.id}`,
      );

      // Créer la commande avec le nouveau userId
      const dataWithUserId = {
        ...orderData,
        customerId: newUser.id,
      };

      const order = await this.ordersService.createOrder(dataWithUserId);

      // Envoyer email d'activation compte guest (non bloquant)
      try {
        const activationToken = crypto.randomBytes(32).toString('hex');
        const hashedToken = crypto
          .createHash('sha256')
          .update(activationToken)
          .digest('hex');

        // Stocker le token dans Redis (7 jours TTL)
        await this.cacheService.set(
          `guest_activation:${hashedToken}`,
          JSON.stringify({ userId: newUser.id, email: guestEmail }),
          7 * 24 * 60 * 60, // 7 jours
        );

        const orderRecord = order as Record<string, unknown>;
        const orderData = orderRecord?.data as
          | Record<string, unknown>
          | undefined;
        const orderId = (orderData?.ord_id || orderRecord?.ord_id) as
          | string
          | undefined;
        await this.mailService.sendGuestAccountActivation(
          guestEmail,
          activationToken,
          orderId,
        );
        this.logger.log(`📧 Email activation envoyé (user ${newUser.id})`);
      } catch (emailError: unknown) {
        const errMsg =
          emailError instanceof Error ? emailError.message : String(emailError);
        this.logger.error(
          `Erreur envoi email activation (non bloquant): ${errMsg}`,
        );
      }

      // Extraire orderId du résultat
      const orderRec = order as Record<string, unknown>;
      const orderPayload = orderRec?.data as
        | Record<string, unknown>
        | undefined;
      const finalOrderId = (orderPayload?.ord_id || orderRec?.ord_id) as
        | string
        | null;

      // Finaliser idempotence
      if (idempotencyKey && finalOrderId) {
        await this.finalizeIdempotency(
          idempotencyKey,
          finalOrderId,
          'completed',
        );
      }
      // Stocker ga_client_id + first-party landing attribution (Étape 0)
      const landing = req.session?.landing;
      if ((gaClientId || landing) && finalOrderId) {
        const sb = this.ordersService.getSupabaseClient();
        const patch: Record<string, unknown> = {};
        if (gaClientId) patch.ga_client_id = gaClientId;
        if (landing) {
          patch.landing_source = landing.source;
          patch.landing_path = landing.path;
          patch.landing_first_seen_at = landing.firstSeenAt;
        }
        await sb.from('___xtr_order').update(patch).eq('ord_id', finalOrderId);
      }
      // Observabilité seule (aucun changement de flux). La session de
      // l'invité n'est plus régénérée : `landing` survit jusqu'ici comme sur
      // le parcours authentifié, même format de log que `scope=auth_order`.
      if (finalOrderId) {
        this.logger.log(
          `[attribution_capture] scope=guest_order landing=${landing ? 'present' : 'absent'}`,
        );
      }
      // Générer resume token
      let resumeToken: string | undefined;
      if (finalOrderId) {
        resumeToken = await this.generateResumeToken(finalOrderId);
      }

      // L'invité n'a pas de session authentifiée : cette réponse doit contenir
      // tout le nécessaire au redirect Paybox (ord_total_ttc + customer.cst_mail,
      // déjà présents via getOrderById) — aucun GET /api/orders/:id authentifié
      // ne peut suivre (INC tunnel paiement 2026-05→07).
      return { ...toCustomerOrderView(order), resumeToken };
    } catch (error) {
      this.logger.error('Error in guest checkout:', error);
      if (idempotencyKey) {
        await this.finalizeIdempotency(idempotencyKey, null, 'failed').catch(
          () => {},
        );
      }
      throw error;
    }
  }

  /**
   * 🔄 Mettre à jour une commande (status, etc.)
   * PATCH /api/orders/:id
   */
  @Patch(':id')
  @UseGuards(AuthenticatedGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Mettre à jour une commande' })
  @ApiParam({ name: 'id', description: 'ID de la commande' })
  @ApiResponse({ status: 200, description: 'Commande mise à jour' })
  @ApiResponse({ status: 404, description: 'Commande non trouvée' })
  async updateOrder(
    @Param('id', ParseIntPipe) orderId: number,
    @Body() updateData: { comment?: string },
    @Req() req: AuthenticatedRequest,
  ) {
    try {
      const userId = getUserId(req);
      if (!userId) {
        this.logger.warn(`Update denied: no user for order ${orderId}`);
        throw new NotFoundException('Commande non trouvée');
      }
      this.logger.log(`Updating order ${orderId} by user ${userId}`);

      // Propriétaire seulement — même réponse que GET et DELETE /api/orders/:id.
      const order = await this.ordersService.getOrderById(String(orderId));
      if (!order.ord_cst_id || String(order.ord_cst_id) !== String(userId)) {
        this.logger.warn(
          `Update denied: user ${userId} tried to update order ${orderId} owned by ${order.ord_cst_id}`,
        );
        throw new NotFoundException('Commande non trouvée');
      }

      // Un client ne change pas le statut de sa commande ici : l'annulation
      // passe par DELETE /api/orders/:id (règle `getCustomerCancelRefusal`),
      // les autres statuts sont posés par le paiement ou par l'administration
      // (PATCH /api/orders/admin/:id/status).
      const body = (updateData ?? {}) as Record<string, unknown>;
      if ('status' in body) {
        throw new ForbiddenException(
          "Le statut d'une commande ne se modifie pas depuis l'espace client.",
        );
      }
      if (body.comment !== undefined && typeof body.comment !== 'string') {
        throw new BadRequestException('Commentaire invalide');
      }

      const updated = await this.ordersService.updateOrder(String(orderId), {
        customerNote: body.comment as string | undefined,
        userId: Number(userId),
      });
      return toCustomerOrderView(updated);
    } catch (error) {
      this.logger.error(`Error updating order ${orderId}:`, error);
      throw error;
    }
  }

  /**
   * ❌ Annuler une commande
   * DELETE /api/orders/:id
   */
  @Delete(':id')
  @UseGuards(AuthenticatedGuard)
  @ApiBearerAuth()
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ summary: 'Annuler une commande' })
  @ApiParam({ name: 'id', description: 'ID de la commande (string)' })
  @ApiResponse({ status: 204, description: 'Commande annulée' })
  @ApiResponse({ status: 404, description: 'Commande non trouvée' })
  @ApiResponse({
    status: 409,
    description: 'Commande payée ou plus annulable',
  })
  async cancelOrder(
    @Param('id') orderId: string,
    @Req() req: AuthenticatedRequest,
  ) {
    try {
      const userId = getUserId(req);
      this.logger.log(`Cancelling order ${orderId} by user ${userId}`);

      if (!userId) {
        this.logger.warn(`Unauthenticated cancel attempt for order ${orderId}`);
        throw new NotFoundException('Commande non trouvée');
      }

      const order = await this.ordersService.getOrderById(orderId);

      // Ownership check (même règle que GET :id) — une commande sans client
      // rattaché n'appartient à personne.
      if (!order.ord_cst_id || String(order.ord_cst_id) !== String(userId)) {
        this.logger.warn(
          `Cancel denied: user ${userId} tried to cancel order ${orderId} owned by ${order.ord_cst_id}`,
        );
        throw new NotFoundException('Commande non trouvée');
      }

      const refusal = getCustomerCancelRefusal(order);
      if (refusal) {
        this.logger.warn(
          `Cancel refused for order ${orderId} (status=${order.ord_ords_id}, is_pay=${order.ord_is_pay})`,
        );
        throw new ConflictException(refusal);
      }

      // p_user_id reste null : les identifiants client invités ne sont pas
      // numériques (bigint côté RPC). L'acteur est le propriétaire vérifié
      // ci-dessus, tracé dans le motif.
      await this.ordersService.cancelOrder(
        orderId,
        'Annulée par le client depuis son espace',
        undefined,
        crypto.randomUUID(),
      );
    } catch (error) {
      this.logger.error(`Error cancelling order ${orderId}:`, error);
      throw error;
    }
  }

  /**
   * 📊 Statistiques utilisateur
   * GET /api/orders/stats
   */
  @Get('customer/stats')
  @UseGuards(AuthenticatedGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: "Statistiques des commandes de l'utilisateur" })
  @ApiResponse({ status: 200, description: 'Statistiques récupérées' })
  async getMyStats(@Req() req: AuthenticatedRequest) {
    try {
      const userId = getUserId(req);

      if (!userId) {
        throw new BadRequestException('Utilisateur non authentifié');
      }

      this.logger.log(`Getting stats for user ${userId}`);

      const allOrders = await this.ordersService.listOrders({
        customerId: userId,
        limit: 1000,
      });

      const recentOrders = await this.ordersService.listOrders({
        customerId: userId,
        startDate: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000),
        limit: 1000,
      });

      return {
        totalOrders: allOrders.pagination.total,
        recentOrders: recentOrders.data.length,
        lastWeekOrders: recentOrders.pagination.total,
        timestamp: new Date().toISOString(),
      };
    } catch (error) {
      this.logger.error('Error getting user stats:', error);
      throw error;
    }
  }

  /**
   * Valider un resume token et retourner les infos de la commande.
   * Route publique (pas d'auth) — le token fait office de preuve.
   * GET /api/orders/resume-token/:token
   */
  @Get('resume-token/:token')
  @ApiOperation({ summary: 'Valider un resume token de reprise paiement' })
  @ApiParam({ name: 'token', description: 'Token de reprise' })
  @ApiResponse({ status: 200, description: 'Token valide' })
  @ApiResponse({ status: 404, description: 'Token invalide' })
  @ApiResponse({ status: 410, description: 'Token expiré ou déjà utilisé' })
  async validateResumeToken(@Param('token') token: string) {
    const supabase = this.ordersService.getSupabaseClient();

    const { data: tokenData, error } = await supabase
      .from('order_resume_tokens')
      .select('order_id, expires_at, used_at')
      .eq('token', token)
      .single();

    if (error || !tokenData) {
      throw new NotFoundException('Token invalide');
    }

    if (tokenData.used_at) {
      return { statusCode: 410, message: 'Token déjà utilisé' };
    }

    if (new Date(tokenData.expires_at) < new Date()) {
      return { statusCode: 410, message: 'Token expiré' };
    }

    // Récupérer les infos de la commande
    const { data: order } = await supabase
      .from('___xtr_order')
      .select('ord_id, ord_total_ttc, ord_is_pay, ord_ords_id, ord_cst_id')
      .eq('ord_id', tokenData.order_id)
      .single();

    if (!order) {
      throw new NotFoundException('Commande introuvable');
    }

    // Récupérer l'email du client
    const { data: customer, error: customerError } = await supabase
      .from('___xtr_customer')
      .select('cst_mail')
      .eq('cst_id', order.ord_cst_id)
      .single();
    if (customerError || !customer?.cst_mail) {
      // Email vide ⇒ /api/paybox/redirect répondra 400 — échec observable ici
      this.logger.warn(
        `Resume token: cst_mail introuvable pour ${order.ord_cst_id} (order ${order.ord_id})`,
      );
    }

    // Marquer used_at seulement quand on redirige (pas sur check)
    // Le frontend gère la distinction via ?check=1

    return {
      orderId: order.ord_id,
      totalTTC: parseFloat(order.ord_total_ttc || '0'),
      isPaid: order.ord_is_pay,
      orderStatus: order.ord_ords_id,
      customerEmail: customer?.cst_mail || '',
    };
  }

  // ═══════════════════════════════════════════════════════════════════════
  // 🔴 SECTION 2: ROUTES ADMIN (Authentification + IsAdmin requis)
  // ═══════════════════════════════════════════════════════════════════════

  /**
   * 📋 Lister TOUTES les commandes (Admin)
   * GET /api/orders/admin/all
   */
  @Get('admin/all')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Lister toutes les commandes (Admin)' })
  @ApiQuery({ name: 'page', required: false, example: 1 })
  @ApiQuery({ name: 'limit', required: false, example: 20 })
  @ApiQuery({ name: 'status', required: false, example: '1' })
  @ApiQuery({ name: 'customerId', required: false })
  @ApiResponse({ status: 200, description: 'Liste complète des commandes' })
  async getAllOrders(@Query() query: OrderListQuery) {
    try {
      this.logger.log('Admin listing all orders with filters:', query);

      const filters: OrderFilters = {
        customerId: query.customerId || undefined,
        status: query.status ? parseInt(query.status) : undefined,
        startDate: query.startDate ? new Date(query.startDate) : undefined,
        endDate: query.endDate ? new Date(query.endDate) : undefined,
        page: query.page ? parseInt(query.page) : 1,
        limit: query.limit ? parseInt(query.limit) : 20,
      };

      return await this.ordersService.listOrders(filters);
    } catch (error) {
      this.logger.error('Error listing all orders (admin):', error);
      throw error;
    }
  }

  /**
   * 📖 Récupérer une commande (Admin - sans restriction)
   * GET /api/orders/admin/:id
   */
  @Get('admin/:id')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Récupérer une commande (Admin)' })
  @ApiParam({ name: 'id', description: 'ID de la commande' })
  @ApiResponse({ status: 200, description: 'Détails de la commande' })
  @ApiResponse({ status: 404, description: 'Commande non trouvée' })
  async getOrderByIdAdmin(@Param('id', ParseIntPipe) orderId: number) {
    try {
      this.logger.log(`Admin getting order ${orderId}`);
      const order = await this.ordersService.getOrderById(String(orderId));

      if (!order) {
        throw new NotFoundException('Commande non trouvée');
      }

      return {
        success: true,
        data: order,
        timestamp: new Date().toISOString(),
      };
    } catch (error) {
      this.logger.error(`Error getting order ${orderId} (admin):`, error);
      throw error;
    }
  }

  /**
   * 🔄 Changer le statut d'une commande (Admin)
   * PATCH /api/orders/admin/:id/status
   */
  @Patch('admin/:id/status')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: "Changer le statut d'une commande (Admin)" })
  @ApiParam({ name: 'id', description: 'ID de la commande' })
  @ApiResponse({ status: 200, description: 'Statut mis à jour' })
  async updateOrderStatusAdmin(
    @Param('id', ParseIntPipe) orderId: number,
    @Body() updateData: { status: number; comment?: string },
  ) {
    try {
      this.logger.log(
        `Admin updating order ${orderId} status to ${updateData.status}`,
      );
      return await this.ordersService.updateOrder(String(orderId), {
        status: String(updateData.status) as OrderStatusCode,
      });
    } catch (error) {
      this.logger.error(
        `Error updating order ${orderId} status (admin):`,
        error,
      );
      throw error;
    }
  }

  /**
   * 📊 Statistiques globales (Admin)
   * GET /api/orders/admin/stats
   */
  @Get('admin/stats/global')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: 'Statistiques globales des commandes (Admin)' })
  @ApiResponse({ status: 200, description: 'Statistiques globales' })
  async getGlobalStats() {
    try {
      this.logger.log('Admin getting global stats');

      const allOrders = await this.ordersService.listOrders({ limit: 10000 });
      const recentOrders = await this.ordersService.listOrders({
        startDate: new Date(Date.now() - 30 * 24 * 60 * 60 * 1000), // 30 derniers jours
        limit: 10000,
      });

      return {
        totalOrders: allOrders.pagination.total,
        last30DaysOrders: recentOrders.pagination.total,
        timestamp: new Date().toISOString(),
      };
    } catch (error) {
      this.logger.error('Error getting global stats:', error);
      throw error;
    }
  }

  /**
   * 📋 Commandes d'un client spécifique (Admin)
   * GET /api/orders/admin/customer/:customerId
   */
  @Get('admin/customer/:customerId')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  @ApiBearerAuth()
  @ApiOperation({ summary: "Commandes d'un client (Admin)" })
  @ApiParam({ name: 'customerId', description: 'ID du client' })
  @ApiQuery({ name: 'page', required: false, example: 1 })
  @ApiQuery({ name: 'limit', required: false, example: 20 })
  @ApiResponse({ status: 200, description: 'Commandes du client' })
  async getCustomerOrders(
    @Param('customerId') customerId: string,
    @Query() query: OrderListQuery,
  ) {
    try {
      this.logger.log(`Admin getting orders for customer ${customerId}`);

      const filters: OrderFilters = {
        customerId,
        page: query.page ? parseInt(query.page) : 1,
        limit: query.limit ? parseInt(query.limit) : 20,
      };

      return await this.ordersService.listOrders(filters);
    } catch (error) {
      this.logger.error(
        `Error getting orders for customer ${customerId}:`,
        error,
      );
      throw error;
    }
  }
}
