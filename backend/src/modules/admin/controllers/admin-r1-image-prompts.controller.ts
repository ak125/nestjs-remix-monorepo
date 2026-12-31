import {
  Controller,
  Get,
  Post,
  Patch,
  Param,
  Body,
  UseGuards,
  UseInterceptors,
  UploadedFile,
  BadRequestException,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { AuthenticatedGuard } from '@auth/authenticated.guard';
import { IsAdminGuard } from '@auth/is-admin.guard';
import { R1ImagePromptService } from '../services/r1-image-prompt.service';

@Controller('api/admin/r1-image-prompts')
@UseGuards(AuthenticatedGuard, IsAdminGuard)
export class AdminR1ImagePromptsController {
  constructor(private readonly imagePromptService: R1ImagePromptService) {}

  /**
   * GET /api/admin/r1-image-prompts/:pgAlias
   * Get all prompts for a gamme
   */
  @Get(':pgAlias')
  async getForGamme(@Param('pgAlias') pgAlias: string) {
    return this.imagePromptService.getPromptsForGamme(pgAlias);
  }

  /**
   * PATCH /api/admin/r1-image-prompts/:id/approve
   * Approve a prompt
   */
  @Patch(':id/approve')
  async approve(@Param('id') id: string) {
    return this.imagePromptService.approvePrompt(Number(id));
  }

  /**
   * PATCH /api/admin/r1-image-prompts/:id/set-image-url
   * Set image URL after upload, with its credit (liste d'auteurs, vide = personne à citer)
   */
  @Patch(':id/set-image-url')
  async setImageUrl(
    @Param('id') id: string,
    @Body() body: { imageUrl: string; credit?: unknown },
  ) {
    return this.imagePromptService.setImageUrl(
      Number(id),
      body.imageUrl,
      body.credit,
    );
  }

  /**
   * PATCH /api/admin/r1-image-prompts/:id/select
   * Active la photo affichée à l'écran ; 409 si elle a changé depuis
   */
  @Patch(':id/select')
  async selectImage(
    @Param('id') id: string,
    @Body() body: { expectedImageUrl: string },
  ) {
    return this.imagePromptService.selectImage(
      Number(id),
      body.expectedImageUrl,
    );
  }

  /**
   * POST /api/admin/r1-image-prompts/:id/upload
   * Upload image file → Supabase Storage → set URL on prompt
   * `credit` : liste d'auteurs en JSON ; sans elle, refus avant tout envoi
   */
  @Post(':id/upload')
  @UseInterceptors(FileInterceptor('file'))
  async uploadImage(
    @Param('id') id: string,
    @UploadedFile() file: Express.Multer.File,
    @Body() body: { credit?: string },
  ) {
    if (!file) throw new BadRequestException('No file provided');

    let credit: unknown;
    try {
      credit = JSON.parse(body?.credit ?? 'null');
    } catch {
      throw new BadRequestException('credit : JSON illisible');
    }
    return this.imagePromptService.uploadAndSetImage(Number(id), file, credit);
  }
}
