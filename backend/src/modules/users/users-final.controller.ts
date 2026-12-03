/**
 * 🎯 CONTRÔLEUR USERS FINAL - Version Consolidée et Robuste
 * Regroupe toutes les fonctionnalités en une seule API cohérente
 * Route unique: /api/users
 */

import {
  Controller,
  Get,
  Post,
  Put,
  Delete,
  Body,
  Param,
  Query,
  UseGuards,
  Logger,
  Req,
} from '@nestjs/common';
import { Request } from 'express';
import { UsersFinalService } from './users-final.service';
import { AuthenticatedGuard } from '@auth/authenticated.guard';
import { IsAdminGuard } from '@auth/is-admin.guard';
import {
  AuthenticationException,
  OperationFailedException,
  DomainValidationException,
  DomainNotFoundException,
} from '@common/exceptions';
import {
  CreateUserDto,
  UpdateUserDto,
  UserFilters,
  CreateUserSchema,
  UpdateUserSchema,
  UpdateOwnProfileSchema,
  UpdateMarketingConsentSchema,
  UpdateCartReminderSchema,
  UserFiltersSchema,
} from './dto/user.dto';

type RequestWithUser = Request & {
  user?: Record<string, unknown>;
};

@Controller('api/users')
export class UsersFinalController {
  private readonly logger = new Logger(UsersFinalController.name);

  constructor(private readonly usersService: UsersFinalService) {}

  // ============================================================================
  // ENDPOINTS PUBLICS (pas d'authentification)
  // ============================================================================

  /**
   * GET /api/users/test - Endpoint de test
   */
  @Get('test')
  async test() {
    this.logger.log('GET /api/users/test');
    return {
      success: true,
      message: 'API Users opérationnelle',
      version: '1.0.0',
      timestamp: new Date().toISOString(),
    };
  }

  // ============================================================================
  // ENDPOINTS UTILISATEUR (authentification requise)
  // ============================================================================

  /**
   * GET /api/users/profile - Profil de l'utilisateur connecté
   */
  @Get('profile')
  @UseGuards(AuthenticatedGuard)
  async getProfile(@Req() req: RequestWithUser) {
    const user = req.user;
    this.logger.log(
      `GET /api/users/profile - User: ${user?.email as string | undefined}`,
    );

    if (!user?.id) {
      throw new AuthenticationException({
        message: 'Non authentifié',
      });
    }

    try {
      const profile = await this.usersService.getUserById(user.id as string);
      return {
        success: true,
        data: profile,
      };
    } catch (error: unknown) {
      this.logger.error('Erreur getProfile:', error);
      throw new OperationFailedException({
        message:
          error instanceof Error
            ? error.message
            : 'Erreur lors de la récupération du profil',
      });
    }
  }

  /**
   * PUT /api/users/profile - Mettre à jour son propre profil
   * Champs modifiables : prénom, nom, téléphone (`UpdateOwnProfileSchema`).
   * Tout autre champ est refusé (400).
   */
  @Put('profile')
  @UseGuards(AuthenticatedGuard)
  async updateProfile(@Req() req: RequestWithUser, @Body() updates: unknown) {
    const user = req.user;
    this.logger.log(
      `PUT /api/users/profile - User: ${user?.email as string | undefined}`,
    );

    if (!user?.id) {
      throw new AuthenticationException({
        message: 'Non authentifié',
      });
    }

    try {
      // Validation Zod
      const validatedData = UpdateOwnProfileSchema.parse(updates);

      const updatedUser = await this.usersService.updateUser(
        user.id as string,
        validatedData,
      );

      return {
        success: true,
        message: 'Profil mis à jour avec succès',
        data: updatedUser,
      };
    } catch (error: unknown) {
      this.logger.error('Erreur updateProfile:', error);
      throw new DomainValidationException({
        message:
          error instanceof Error
            ? error.message
            : 'Erreur lors de la mise à jour du profil',
      });
    }
  }

  /**
   * GET /api/users/profile/marketing-consent - Consentement marketing
   * (ADR-036) du client connecté. Une lecture impossible répond 500, jamais
   * « pas de consentement ».
   */
  @Get('profile/marketing-consent')
  @UseGuards(AuthenticatedGuard)
  async getMarketingConsent(@Req() req: RequestWithUser) {
    const user = req.user;
    if (!user?.id) {
      throw new AuthenticationException({ message: 'Non authentifié' });
    }

    try {
      const consent = await this.usersService.getMarketingConsent(
        user.id as string,
      );
      return { success: true, data: consent };
    } catch (error: unknown) {
      this.logger.error('Erreur getMarketingConsent:', error);
      throw new OperationFailedException({
        message: 'Lecture du consentement impossible',
      });
    }
  }

  /**
   * PUT /api/users/profile/marketing-consent - Donner ou retirer son
   * consentement marketing depuis les paramètres du compte. Corps :
   * `{ granted: boolean }` ; la source enregistrée est `account_settings`.
   */
  @Put('profile/marketing-consent')
  @UseGuards(AuthenticatedGuard)
  async updateMarketingConsent(
    @Req() req: RequestWithUser,
    @Body() body: unknown,
  ) {
    const user = req.user;
    if (!user?.id) {
      throw new AuthenticationException({ message: 'Non authentifié' });
    }

    const parsed = UpdateMarketingConsentSchema.safeParse(body);
    if (!parsed.success) {
      throw new DomainValidationException({
        message: 'Corps attendu : { "granted": true | false }',
      });
    }

    try {
      const consent = await this.usersService.setMarketingConsent(
        user.id as string,
        parsed.data.granted,
        'account_settings',
      );
      return { success: true, data: consent };
    } catch (error: unknown) {
      this.logger.error('Erreur updateMarketingConsent:', error);
      throw new OperationFailedException({
        message: 'Enregistrement du consentement impossible',
      });
    }
  }

  /**
   * GET /api/users/profile/cart-reminder - Choix du client connecté pour les
   * rappels de panier abandonné. Une lecture impossible répond 500, jamais
   * « rappels acceptés ».
   */
  @Get('profile/cart-reminder')
  @UseGuards(AuthenticatedGuard)
  async getCartReminder(@Req() req: RequestWithUser) {
    const user = req.user;
    if (!user?.id) {
      throw new AuthenticationException({ message: 'Non authentifié' });
    }

    try {
      const choice = await this.usersService.getCartReminder(user.id as string);
      return { success: true, data: choice };
    } catch (error: unknown) {
      this.logger.error('Erreur getCartReminder:', error);
      throw new OperationFailedException({
        message: 'Lecture du choix des rappels de panier impossible',
      });
    }
  }

  /**
   * PUT /api/users/profile/cart-reminder - Accepter ou refuser les rappels de
   * panier depuis les paramètres du compte. Corps : `{ enabled: boolean }`.
   * Le consentement marketing n'est pas modifié.
   */
  @Put('profile/cart-reminder')
  @UseGuards(AuthenticatedGuard)
  async updateCartReminder(@Req() req: RequestWithUser, @Body() body: unknown) {
    const user = req.user;
    if (!user?.id) {
      throw new AuthenticationException({ message: 'Non authentifié' });
    }

    const parsed = UpdateCartReminderSchema.safeParse(body);
    if (!parsed.success) {
      throw new DomainValidationException({
        message: 'Corps attendu : { "enabled": true | false }',
      });
    }

    try {
      const choice = await this.usersService.setCartReminder(
        user.id as string,
        parsed.data.enabled,
      );
      return { success: true, data: choice };
    } catch (error: unknown) {
      this.logger.error('Erreur updateCartReminder:', error);
      throw new OperationFailedException({
        message: 'Enregistrement du choix des rappels de panier impossible',
      });
    }
  }

  /**
   * GET /api/users/dashboard - Données du dashboard utilisateur
   */
  @Get('dashboard')
  @UseGuards(AuthenticatedGuard)
  async getDashboard(@Req() req: RequestWithUser) {
    const user = req.user;
    this.logger.log(
      `GET /api/users/dashboard - User: ${user?.email as string | undefined}`,
    );

    if (!user?.id) {
      throw new AuthenticationException({
        message: 'Non authentifié',
      });
    }

    try {
      const dashboard = await this.usersService.getDashboardData(
        user.id as string,
      );
      return {
        success: true,
        data: dashboard,
      };
    } catch (error: unknown) {
      this.logger.error('Erreur getDashboard:', error);
      throw new OperationFailedException({
        message:
          error instanceof Error
            ? error.message
            : 'Erreur lors de la récupération du dashboard',
      });
    }
  }

  // ============================================================================
  // ENDPOINTS ADMIN (authentification + admin requis)
  // ============================================================================

  /**
   * GET /api/users - Liste des utilisateurs (admin)
   */
  @Get()
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async getUsers(@Query() query: Record<string, string | undefined>) {
    this.logger.log(`GET /api/users - Filters: ${JSON.stringify(query)}`);

    try {
      // Validation des filtres avec Zod
      const filters = UserFiltersSchema.parse({
        search: query.search,
        status: query.status,
        userType: query.userType,
        level: query.level ? parseInt(query.level) : undefined,
        city: query.city,
        country: query.country,
        sortBy: query.sortBy || 'email',
        sortOrder: query.sortOrder || 'asc',
        page: query.page ? parseInt(query.page) : 1,
        limit: query.limit ? parseInt(query.limit) : 20,
      });

      const result = await this.usersService.getAllUsers(filters);

      return {
        success: true,
        ...result,
      };
    } catch (error: unknown) {
      this.logger.error('Erreur getUsers:', error);
      throw new OperationFailedException({
        message:
          error instanceof Error
            ? error.message
            : 'Erreur lors de la récupération des utilisateurs',
      });
    }
  }

  /**
   * GET /api/users/stats - Statistiques utilisateurs (admin)
   */
  @Get('stats')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async getStats() {
    this.logger.log('GET /api/users/stats');

    try {
      const stats = await this.usersService.getGlobalStats();
      return {
        success: true,
        data: stats,
      };
    } catch (error: unknown) {
      this.logger.error('Erreur getStats:', error);
      throw new OperationFailedException({
        message:
          error instanceof Error
            ? error.message
            : 'Erreur lors de la récupération des statistiques',
      });
    }
  }

  /**
   * GET /api/users/search - Recherche d'utilisateurs (admin)
   */
  @Get('search')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async searchUsers(
    @Query('q') searchTerm: string,
    @Query('limit') limit?: string,
  ) {
    this.logger.log(`GET /api/users/search?q=${searchTerm}`);

    if (!searchTerm || searchTerm.length < 3) {
      throw new DomainValidationException({
        message: 'Le terme de recherche doit contenir au moins 3 caractères',
      });
    }

    try {
      const users = await this.usersService.searchUsers(
        searchTerm,
        limit ? parseInt(limit) : 20,
      );

      return {
        success: true,
        data: users,
        total: users.length,
        searchTerm,
      };
    } catch (error: unknown) {
      this.logger.error('Erreur searchUsers:', error);
      throw new OperationFailedException({
        message:
          error instanceof Error
            ? error.message
            : 'Erreur lors de la recherche',
      });
    }
  }

  /**
   * GET /api/users/:id - Détails d'un utilisateur (admin)
   */
  @Get(':id')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async getUser(@Param('id') id: string) {
    this.logger.log(`GET /api/users/${id}`);

    try {
      const user = await this.usersService.getUserById(id);
      return {
        success: true,
        data: user,
      };
    } catch (error: unknown) {
      this.logger.error(`Erreur getUser ${id}:`, error);
      throw new DomainNotFoundException({
        message:
          error instanceof Error ? error.message : 'Utilisateur non trouvé',
      });
    }
  }

  /**
   * GET /api/users/:id/stats - Statistiques d'un utilisateur (admin)
   */
  @Get(':id/stats')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async getUserStats(@Param('id') id: string) {
    this.logger.log(`GET /api/users/${id}/stats`);

    try {
      const stats = await this.usersService.getUserStats(id);
      return {
        success: true,
        data: stats,
      };
    } catch (error: unknown) {
      this.logger.error(`Erreur getUserStats ${id}:`, error);
      throw new OperationFailedException({
        message:
          error instanceof Error
            ? error.message
            : 'Erreur lors de la récupération des statistiques',
      });
    }
  }

  /**
   * POST /api/users - Créer un utilisateur (admin)
   */
  @Post()
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async createUser(@Body() userData: CreateUserDto) {
    this.logger.log(`POST /api/users - Email: ${userData.email}`);

    try {
      // Validation Zod
      const validatedData = CreateUserSchema.parse(userData);

      const user = await this.usersService.createUser(validatedData);

      return {
        success: true,
        message: 'Utilisateur créé avec succès',
        data: user,
      };
    } catch (error: unknown) {
      this.logger.error('Erreur createUser:', error);
      throw new DomainValidationException({
        message:
          error instanceof Error ? error.message : 'Erreur lors de la création',
      });
    }
  }

  /**
   * PUT /api/users/:id - Mettre à jour un utilisateur (admin)
   */
  @Put(':id')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async updateUser(@Param('id') id: string, @Body() updates: UpdateUserDto) {
    this.logger.log(`PUT /api/users/${id}`);

    try {
      // Validation Zod
      const validatedData = UpdateUserSchema.parse(updates);

      const user = await this.usersService.updateUser(id, validatedData);

      return {
        success: true,
        message: 'Utilisateur mis à jour avec succès',
        data: user,
      };
    } catch (error: unknown) {
      this.logger.error(`Erreur updateUser ${id}:`, error);
      throw new DomainValidationException({
        message:
          error instanceof Error
            ? error.message
            : 'Erreur lors de la mise à jour',
      });
    }
  }

  /**
   * DELETE /api/users/:id - Désactiver un utilisateur (admin)
   */
  @Delete(':id')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async deleteUser(@Param('id') id: string) {
    this.logger.log(`DELETE /api/users/${id}`);

    try {
      await this.usersService.deleteUser(id);

      return {
        success: true,
        message: 'Utilisateur désactivé avec succès',
      };
    } catch (error: unknown) {
      this.logger.error(`Erreur deleteUser ${id}:`, error);
      throw new DomainValidationException({
        message:
          error instanceof Error
            ? error.message
            : 'Erreur lors de la suppression',
      });
    }
  }

  /**
   * POST /api/users/:id/reactivate - Réactiver un utilisateur (admin)
   */
  @Post(':id/reactivate')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async reactivateUser(@Param('id') id: string) {
    this.logger.log(`POST /api/users/${id}/reactivate`);

    try {
      const user = await this.usersService.reactivateUser(id);

      return {
        success: true,
        message: 'Utilisateur réactivé avec succès',
        data: user,
      };
    } catch (error: unknown) {
      this.logger.error(`Erreur reactivateUser ${id}:`, error);
      throw new DomainValidationException({
        message:
          error instanceof Error
            ? error.message
            : 'Erreur lors de la réactivation',
      });
    }
  }

  /**
   * PUT /api/users/:id/password - Changer le mot de passe (admin)
   */
  @Put(':id/password')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async updatePassword(
    @Param('id') id: string,
    @Body() body: { newPassword: string },
  ) {
    this.logger.log(`PUT /api/users/${id}/password`);

    if (!body.newPassword || body.newPassword.length < 8) {
      throw new DomainValidationException({
        message: 'Le mot de passe doit contenir au moins 8 caractères',
      });
    }

    try {
      await this.usersService.updatePassword(id, body.newPassword);

      return {
        success: true,
        message: 'Mot de passe mis à jour avec succès',
      };
    } catch (error: unknown) {
      this.logger.error(`Erreur updatePassword ${id}:`, error);
      throw new DomainValidationException({
        message:
          error instanceof Error
            ? error.message
            : 'Erreur lors du changement de mot de passe',
      });
    }
  }

  /**
   * POST /api/users/export - Exporter les utilisateurs en CSV (admin)
   */
  @Post('export')
  @UseGuards(AuthenticatedGuard, IsAdminGuard)
  async exportUsers(@Body() filters: UserFilters) {
    this.logger.log('POST /api/users/export');

    try {
      const csv = await this.usersService.exportToCSV(filters);

      return {
        success: true,
        data: csv,
        filename: `users-${new Date().toISOString().split('T')[0]}.csv`,
      };
    } catch (error: unknown) {
      this.logger.error('Erreur exportUsers:', error);
      throw new OperationFailedException({
        message:
          error instanceof Error ? error.message : "Erreur lors de l'export",
      });
    }
  }
}
