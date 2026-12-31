/**
 * B4 — Consultation et curation manuelle des images R1 existantes.
 * Les colonnes historiques restent lisibles. Aucune génération depuis le RAG.
 */
import { Injectable, Logger } from '@nestjs/common';
import { SupabaseBaseService } from '@database/services/supabase-base.service';

@Injectable()
export class R1ImagePromptService extends SupabaseBaseService {
  protected readonly logger = new Logger(R1ImagePromptService.name);

  async getPromptsForGamme(pgAlias: string) {
    const { data } = await this.supabase
      .from('__seo_r1_image_prompts')
      .select('*')
      .eq('rip_pg_alias', pgAlias)
      .order('rip_priority_rank', { ascending: true });
    return data ?? [];
  }

  async approvePrompt(id: number) {
    const { error } = await this.supabase
      .from('__seo_r1_image_prompts')
      .update({
        rip_status: 'approved',
        rip_updated_at: new Date().toISOString(),
      })
      .eq('rip_id', id);
    return { success: !error, error: error?.message };
  }

  /**
   * Pose une photo : approuvée et affichée, dans une seule écriture.
   * Une ligne par gamme et emplacement : rien d'autre à désélectionner. Si une autre
   * ligne était déjà choisie, l'index uq_r1_selected_per_page_slot refuserait
   * l'écriture, sans rien changer.
   */
  async setImageUrl(id: number, imageUrl: string) {
    const { data: prompt } = await this.supabase
      .from('__seo_r1_image_prompts')
      .select('rip_image_url')
      .eq('rip_id', id)
      .single();

    if (!prompt) return { success: false, error: 'Prompt not found' };
    return this.replaceImage(id, prompt.rip_image_url, imageUrl);
  }

  /**
   * Remplace `seenUrl`, l'adresse que l'appelant a vue ; si elle a changé depuis, rien
   * n'est écrit. Autre photo : crédit vidé dans la même écriture (NULL = à renseigner,
   * photo non servie d'ici là) ; la même adresse le garde.
   */
  private async replaceImage(
    id: number,
    seenUrl: string | null,
    imageUrl: string,
  ) {
    const { data, error } = await this.supabase
      .from('__seo_r1_image_prompts')
      .update({
        rip_image_url: imageUrl,
        rip_credit: seenUrl === imageUrl ? undefined : null,
        rip_status: 'approved',
        rip_selected: true,
        rip_updated_at: new Date().toISOString(),
      })
      .eq('rip_id', id)
      .filter('rip_image_url', seenUrl === null ? 'is' : 'eq', seenUrl)
      .select('rip_id')
      .maybeSingle();

    if (error) return { success: false, error: error.message };
    if (!data) return { success: false, error: 'Photo changée entre-temps' };
    return { success: true, selected: true };
  }

  /**
   * Envoie un fichier, puis le pose à la place de la photo vue avant l'envoi : une photo
   * posée par quelqu'un d'autre pendant l'envoi n'est pas écrasée.
   */
  async uploadAndSetImage(ripId: number, file: Express.Multer.File) {
    const { data: prompt } = await this.supabase
      .from('__seo_r1_image_prompts')
      .select('rip_pg_alias, rip_slot_id, rip_image_url')
      .eq('rip_id', ripId)
      .single();

    if (!prompt) return { success: false, error: 'Prompt not found' };

    // Storage path: {alias}-{date}.webp for HERO, {alias}-{n}-{date}.webp for others.
    // Une adresse neuve à chaque envoi : l'ancienne photo garde son fichier et son
    // auteur jusqu'à l'écriture en base.
    const slotSuffix: Record<string, string> = {
      HERO: '',
      TYPES: '-2',
      PRICE: '-3',
      LOCATION: '-4',
      OG: '-og',
    };
    const suffix =
      slotSuffix[prompt.rip_slot_id] ?? `-${prompt.rip_slot_id.toLowerCase()}`;
    const path = `articles/gammes-produits/r1/${prompt.rip_pg_alias}${suffix}-${Date.now()}.webp`;

    // Upload to Supabase Storage
    const { error: uploadError } = await this.supabase.storage
      .from('uploads')
      .upload(path, file.buffer, {
        contentType: file.mimetype,
        upsert: false,
      });

    if (uploadError) return { success: false, error: uploadError.message };

    // Get public URL
    const { data: urlData } = this.supabase.storage
      .from('uploads')
      .getPublicUrl(path);

    const imageUrl = urlData.publicUrl;

    const result = await this.replaceImage(
      ripId,
      prompt.rip_image_url,
      imageUrl,
    );
    if (!result.success) {
      this.logger.warn(
        `[R1-IMG] rip_id=${ripId}: fichier envoyé mais non rattaché, ${path} (${result.error})`,
      );
    }
    return { ...result, imageUrl };
  }
}
