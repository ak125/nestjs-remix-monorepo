import {
  Controller,
  Get,
  Post,
  Put,
  Body,
  Param,
  Query,
  Req,
  UseGuards,
  HttpCode,
  HttpStatus,
  Logger,
} from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { AuthenticatedGuard } from '@auth/authenticated.guard';
import { IsAdminGuard } from '@auth/is-admin.guard';
import { PermissionsGuard } from '@auth/guards/permissions.guard';
import { RequirePermission } from '@auth/decorators/require-permission.decorator';
import {
  ContactService,
  ContactFormData,
  ContactTicket,
} from '../services/contact.service';

/** Session posée sur la requête par l'authentification ; absente pour un visiteur. */
interface RequestWithSessionUser {
  user?: {
    id?: string | number | null;
    authSource?: 'admin' | 'customer';
  };
}

/**
 * Client à rattacher à une demande : celui de la session, et seulement pour
 * une session client. Ni le corps de la requête ni l'adresse saisie ne
 * désignent un client.
 */
function sessionCustomerId(req: RequestWithSessionUser): string | null {
  const user = req?.user;
  if (!user || user.authSource !== 'customer') return null;
  const id = user.id;
  if (id === undefined || id === null || String(id) === '') return null;
  return String(id);
}

/**
 * Accès : dépôt du formulaire public ; lecture des demandes réservée à
 * l'équipe (`canSeeCustomerDetails`) ; changement de statut réservé à
 * l'administration.
 */
@Controller('api/support/contact')
export class ContactController {
  private readonly logger = new Logger(ContactController.name);

  constructor(private readonly contactService: ContactService) {}

  // Limite propre au dépôt du formulaire, par visiteur : valeurs posées sur
  // les tiers déclarés dans src/config/throttler-tiers.config.ts
  // (`medium` : par minute, `long` : par heure).
  @Throttle({
    medium: { limit: 3, ttl: 60_000 },
    long: { limit: 10, ttl: 3_600_000 },
  })
  @Post()
  @HttpCode(HttpStatus.CREATED)
  async submitContactForm(
    @Body() contactData: ContactFormData,
    @Req() req: RequestWithSessionUser,
  ): Promise<ContactTicket> {
    this.logger.log('Submitting contact form');
    return this.contactService.submitContactForm(
      contactData,
      sessionCustomerId(req),
    );
  }

  @Get('tickets')
  @UseGuards(AuthenticatedGuard, PermissionsGuard)
  @RequirePermission('canSeeCustomerDetails')
  async getAllTickets(
    @Query('page') page?: string,
    @Query('limit') limit?: string,
    // TODO: Implement filters: status, category, assignedTo, priority, startDate, endDate
  ) {
    const pageNum = parseInt(page || '1', 10);
    const limitNum = parseInt(limit || '10', 10);

    const tickets = await this.contactService.getAllTickets();

    // Pagination simple
    const total = tickets.length;
    const startIndex = (pageNum - 1) * limitNum;
    const endIndex = startIndex + limitNum;
    const paginatedTickets = tickets.slice(startIndex, endIndex);

    return {
      tickets: paginatedTickets,
      total,
      page: pageNum,
      limit: limitNum,
    };
  }

  @Get('stats')
  @UseGuards(AuthenticatedGuard, PermissionsGuard)
  @RequirePermission('canSeeCustomerDetails')
  async getStats() {
    return this.contactService.getStats();
  }

  @Get('ticket/:ticketId')
  @UseGuards(AuthenticatedGuard, PermissionsGuard)
  @RequirePermission('canSeeCustomerDetails')
  async getTicket(@Param('ticketId') ticketId: string): Promise<ContactTicket> {
    return this.contactService.getTicket(ticketId);
  }

  @Get('search')
  @UseGuards(AuthenticatedGuard, PermissionsGuard)
  @RequirePermission('canSeeCustomerDetails')
  async searchTickets(
    @Query('keyword') keyword?: string,
    @Query('customer_id') customerId?: string,
    @Query('priority') priority?: string,
    @Query('category') category?: string,
    @Query('date_from') dateFrom?: string,
    @Query('date_to') dateTo?: string,
    @Query('page') page?: string,
    @Query('limit') limit?: string,
  ) {
    const pageNum = parseInt(page || '1', 10);
    const limitNum = parseInt(limit || '10', 10);

    // Pour l'instant, retournons juste la liste filtrée par les critères basiques
    // TODO: Implement filters { status, dateFrom, dateTo }

    let tickets = await this.contactService.getAllTickets();

    // Filtrage simple par mot-clé
    if (keyword) {
      tickets = tickets.filter(
        (ticket) =>
          ticket.msg_subject.toLowerCase().includes(keyword.toLowerCase()) ||
          ticket.msg_content.toLowerCase().includes(keyword.toLowerCase()),
      );
    }

    // Filtrage par customer_id
    if (customerId) {
      tickets = tickets.filter((ticket) => ticket.msg_cst_id === customerId);
    }

    // Pagination
    const total = tickets.length;
    const startIndex = (pageNum - 1) * limitNum;
    const endIndex = startIndex + limitNum;
    const paginatedTickets = tickets.slice(startIndex, endIndex);

    return {
      tickets: paginatedTickets,
      total,
      page: pageNum,
      limit: limitNum,
    };
  }

  @Put('ticket/:ticketId/status')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async updateTicketStatus(
    @Param('ticketId') ticketId: string,
    @Body() body: { status: string },
  ): Promise<ContactTicket> {
    return this.contactService.updateTicketStatus(ticketId, body.status);
  }
}
