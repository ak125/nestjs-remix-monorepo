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
   * Set image URL on a prompt.
   * - Auto-approve always
   * - Auto-select only if no other approved+selected image with URL exists on same slot
   * - forceSelect=true → atomic swap (deselect old, select new)
   * - Autre photo : crédit vidé dans la même écriture (NULL = à renseigner), sinon
   *   elle s'afficherait avec l'auteur de l'ancienne ; la même adresse le garde.
   *   Rien n'est écrit si l'adresse a changé depuis la lecture.
   */
  async setImageUrl(
    id: number,
    imageUrl: string,
    options?: { forceSelect?: boolean },
  ) {
    const { data: prompt } = await this.supabase
      .from('__seo_r1_image_prompts')
      .select('rip_pg_id, rip_slot_id, rip_image_url')
      .eq('rip_id', id)
      .single();

    if (!prompt) return { success: false, error: 'Prompt not found' };

    // Check if another image is already active on this slot
    const { data: activeOnSlot } = await this.supabase
      .from('__seo_r1_image_prompts')
      .select('rip_id')
      .eq('rip_pg_id', prompt.rip_pg_id)
      .eq('rip_slot_id', prompt.rip_slot_id)
      .eq('rip_selected', true)
      .eq('rip_status', 'approved')
      .not('rip_image_url', 'is', null)
      .neq('rip_id', id)
      .limit(1);

    const slotOccupied = (activeOnSlot?.length ?? 0) > 0;
    const shouldSelect = !slotOccupied || options?.forceSelect;

    if (shouldSelect && slotOccupied) {
      // Atomic swap: deselect the existing active image first
      await this.supabase
        .from('__seo_r1_image_prompts')
        .update({
          rip_selected: false,
          rip_updated_at: new Date().toISOString(),
        })
        .eq('rip_pg_id', prompt.rip_pg_id)
        .eq('rip_slot_id', prompt.rip_slot_id)
        .neq('rip_id', id);
    }

    const url: string | null = prompt.rip_image_url;
    const { data, error } = await this.supabase
      .from('__seo_r1_image_prompts')
      .update({
        rip_image_url: imageUrl,
        rip_credit: url === imageUrl ? undefined : null,
        rip_status: 'approved',
        rip_selected: shouldSelect,
        rip_updated_at: new Date().toISOString(),
      })
      .eq('rip_id', id)
      .filter('rip_image_url', url === null ? 'is' : 'eq', url)
      .select('rip_id')
      .maybeSingle();

    if (!error && !data) {
      return { success: false, error: 'Photo changée entre-temps' };
    }
    return { success: !error, error: error?.message, selected: shouldSelect };
  }

  /**
   * Upload image file + set URL.
   * - Slot vide → approved + selected=true (visible immédiatement)
   * - Slot occupé → approved + selected=false (pas d'écrasement silencieux)
   * - forceSelect=true → swap atomique
   */
  async uploadAndSetImage(
    ripId: number,
    file: Express.Multer.File,
    options?: { forceSelect?: boolean },
  ) {
    const { data: prompt } = await this.supabase
      .from('__seo_r1_image_prompts')
      .select('rip_pg_alias, rip_slot_id, rip_pg_id')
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

    // Delegate to setImageUrl (handles slot occupancy + forceSelect)
    const result = await this.setImageUrl(ripId, imageUrl, options);
    return { ...result, imageUrl };
  }
}
