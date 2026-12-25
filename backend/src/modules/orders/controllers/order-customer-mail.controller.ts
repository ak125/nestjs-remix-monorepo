/**
 * Mandat CG — routes du bloc « Écrire au client » de la fiche commande.
 *
 * Mêmes gardes que les actions back-office (`AuthenticatedGuard`,
 * `PermissionsGuard`), droit `canSendEmails` (commercial et admin, comme
 * « Annuler »). Corps validés par zod ; toute la logique est dans
 * `OrderCustomerMailService`. L'envoi exige le jeton rendu par l'aperçu.
 */
import {
  Body,
  Controller,
  Get,
  Param,
  Post,
  Req,
  UnauthorizedException,
  UseGuards,
} from '@nestjs/common';
import type { Request } from 'express';
import { z } from 'zod';
import { AuthenticatedGuard } from '@auth/authenticated.guard';
import { PermissionsGuard } from '@auth/guards/permissions.guard';
import { RequirePermission } from '@auth/decorators/require-permission.decorator';
import { OrderCustomerMailService } from '../services/order-customer-mail.service';
import { CUSTOMER_MAIL_TEMPLATES } from '../services/customer-mail-templates';
import { identifiant, valider } from './order-actions.controller';

const MailTextSchema = z
  .object({
    template: z.enum(CUSTOMER_MAIL_TEMPLATES),
    // Vérifié tel que reçu, avant trim().
    subject: z
      .string()
      .regex(/^\P{Cc}*$/u, "L'objet tient sur une ligne")
      .trim()
      .min(3)
      .max(200),
    body: z.string().trim().min(10).max(10000),
  })
  .strict();

const SendSchema = MailTextSchema.extend({
  previewToken: z.string().min(1).max(200),
}).strict();

type SessionRequest = Request & {
  user?: { id?: string | number };
  session?: { passport?: { user?: { id?: string } } };
};

/** L'aperçu et l'envoi sont liés à leur auteur : sans auteur, refus. */
function actorOf(req: SessionRequest): string {
  const id = req.user?.id ?? req.session?.passport?.user?.id;
  if (id === undefined || id === null || String(id) === '') {
    throw new UnauthorizedException('Auteur de la demande inconnu');
  }
  return String(id);
}

@Controller('api/admin/orders')
@UseGuards(AuthenticatedGuard, PermissionsGuard)
export class OrderCustomerMailController {
  constructor(private readonly customerMail: OrderCustomerMailService) {}

  /** Modèles préremplis avec la commande, destinataire et historique. */
  @Get(':orderId/customer-mail')
  @RequirePermission('canSendEmails')
  getComposer(@Param('orderId') orderId: string) {
    return this.customerMail.getComposer(identifiant(orderId, 'orderId'));
  }

  /** Aperçu du mail final ; rien n'est envoyé ni écrit. */
  @Post(':orderId/customer-mail/preview')
  @RequirePermission('canSendEmails')
  preview(
    @Param('orderId') orderId: string,
    @Body() body: unknown,
    @Req() req: SessionRequest,
  ) {
    return this.customerMail.preview(
      identifiant(orderId, 'orderId'),
      valider(MailTextSchema, body),
      actorOf(req),
    );
  }

  /** Envoi du texte aperçu, et de lui seul ; un double clic reste sans effet. */
  @Post(':orderId/customer-mail')
  @RequirePermission('canSendEmails')
  send(
    @Param('orderId') orderId: string,
    @Body() body: unknown,
    @Req() req: SessionRequest,
  ) {
    return this.customerMail.send(
      identifiant(orderId, 'orderId'),
      valider(SendSchema, body),
      actorOf(req),
    );
  }
}
