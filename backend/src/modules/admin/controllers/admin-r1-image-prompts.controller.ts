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
   * Set image URL after upload
   */
  @Patch(':id/set-image-url')
  async setImageUrl(
    @Param('id') id: string,
    @Body() body: { imageUrl: string; forceSelect?: boolean },
  ) {
    return this.imagePromptService.setImageUrl(Number(id), body.imageUrl, {
      forceSelect: body.forceSelect,
    });
  }

  /**
   * POST /api/admin/r1-image-prompts/:id/upload
   * Upload image file → Supabase Storage → set URL on prompt
   * - Slot vide → visible immédiatement
   * - Slot occupé → approved mais pas selected (sauf forceSelect=true)
   */
  @Post(':id/upload')
  @UseInterceptors(FileInterceptor('file'))
  async uploadImage(
    @Param('id') id: string,
    @UploadedFile() file: Express.Multer.File,
    @Body() body: { forceSelect?: string },
  ) {
    if (!file) throw new BadRequestException('No file provided');

    const ripId = Number(id);
    const forceSelect =
      body?.forceSelect === 'true' || body?.forceSelect === '1';
    const result = await this.imagePromptService.uploadAndSetImage(
      ripId,
      file,
      { forceSelect },
    );
    if (!result.success) {
      throw new BadRequestException(result.error);
    }
    return result;
  }
}
