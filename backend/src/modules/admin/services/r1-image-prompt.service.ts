/**
 * B4 — Consultation et curation manuelle des images R1 existantes.
 * Les colonnes historiques restent lisibles. Aucune génération depuis le RAG.
 */
import {
  ConflictException,
  Injectable,
  Logger,
  NotFoundException,
} from '@nestjs/common';
import {
  checkApproval,
  imageChange,
  parseImageCredits,
  stillSeen,
} from '@common/utils/image-credit.util';
import { SupabaseBaseService } from '@database/services/supabase-base.service';

const CHANGED = 'Photo changée entre-temps : rechargez la page';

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

  /** Une ligne déjà approuvée garde sa date, qui départage les photos d'un emplacement. */
  async approvePrompt(id: number) {
    const seen = await this.readImage(id);
    if (!checkApproval(seen)) return { success: true };
    const { data, error } = await this.supabase
      .from('__seo_r1_image_prompts')
      .update({
        rip_status: 'approved',
        rip_updated_at: new Date().toISOString(),
      })
      .eq('rip_id', id)
      .filter('rip_status', ...stillSeen(seen.rip_status))
      .filter('rip_image_url', ...stillSeen(seen.rip_image_url))
      .filter('rip_credit', ...stillSeen(seen.rip_credit))
      .select('rip_id')
      .maybeSingle();
    if (error) throw error;
    if (!data) throw new ConflictException(CHANGED);
    return { success: true };
  }

  /**
   * Pose une photo avec son crédit : une seule écriture, refusée si la photo a changé
   * ou si le crédit n'est pas connu. Une autre ligne déjà choisie pour l'emplacement :
   * l'index uq_r1_selected_per_page_slot refuse, sans rien changer.
   */
  async setImageUrl(id: number, imageUrl: string, credit?: unknown) {
    const seen = await this.readImage(id);
    return this.writeImage(id, seen, imageChange(seen, imageUrl, credit));
  }

  /** Active la photo que l'écran montre, sans réécrire son adresse ni son crédit. */
  async selectImage(id: number, expectedUrl: string) {
    const seen = await this.readImage(id);
    if (seen.rip_image_url !== expectedUrl)
      throw new ConflictException(CHANGED);
    return this.writeImage(id, seen, imageChange(seen, expectedUrl));
  }

  private async readImage(id: number) {
    const { data, error } = await this.supabase
      .from('__seo_r1_image_prompts')
      .select(
        'rip_pg_alias, rip_slot_id, rip_status, rip_image_url, rip_credit',
      )
      .eq('rip_id', id)
      .maybeSingle();
    if (error) throw error;
    if (!data) throw new NotFoundException(`Photo R1 introuvable: ${id}`);
    return data;
  }

  private async writeImage(
    id: number,
    seen: { rip_image_url: string | null; rip_credit: unknown },
    change: ReturnType<typeof imageChange>,
  ) {
    const { data, error } = await this.supabase
      .from('__seo_r1_image_prompts')
      .update({
        ...change,
        rip_status: 'approved',
        rip_selected: true,
        rip_updated_at: new Date().toISOString(),
      })
      .eq('rip_id', id)
      .filter('rip_image_url', ...stillSeen(seen.rip_image_url))
      .filter('rip_credit', ...stillSeen(seen.rip_credit))
      .select('rip_id')
      .maybeSingle();

    if (error?.code === '23505') {
      throw new ConflictException(
        'Une autre photo est déjà choisie pour cet emplacement',
      );
    }
    if (error) throw error;
    if (!data) throw new ConflictException(CHANGED);
    return { success: true, selected: true };
  }

  /**
   * Envoie un fichier, puis le pose à la place de la photo vue avant l'envoi. Sans
   * crédit, rien n'est envoyé.
   */
  async uploadAndSetImage(
    ripId: number,
    file: Express.Multer.File,
    credit: unknown,
  ) {
    const rip_credit = parseImageCredits(credit);
    const prompt = await this.readImage(ripId);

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

    const bucket = this.supabase.storage.from('uploads');
    const { error: uploadError } = await bucket.upload(path, file.buffer, {
      contentType: file.mimetype,
      upsert: false,
    });
    if (uploadError) throw uploadError;

    const imageUrl = bucket.getPublicUrl(path).data.publicUrl;
    try {
      const result = await this.writeImage(ripId, prompt, {
        rip_image_url: imageUrl,
        rip_credit,
        rip_ai_mention: null,
      });
      return { ...result, imageUrl };
    } catch (error) {
      this.logger.warn(
        `[R1-IMG] rip_id=${ripId}: fichier envoyé mais non rattaché, ${path}`,
      );
      throw error;
    }
  }
}
