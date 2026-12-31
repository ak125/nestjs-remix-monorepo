-- =============================================================================
-- Migration : Accessoires de plaquette, page conseils R3, consignes dangereuses relevées par Codex dans le groupe 8
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1164, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gaz d'échappement, fuite sous pression, chute au levage, poussière de frein, remise en marche, essai de freins sur route.
-- RETOUR : 20261231_seo_r3_accessoires_de_plaquette_reprise_groupe_8.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_accessoires_de_plaquette_reprise_groupe_8$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_accessoires_de_plaquette_reprise_groupe_8 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_accessoires_de_plaquette_reprise_groupe_8 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1164-S4_DEPOSE-1772410400', 'S4_DEPOSE', 'bef89047019d0f408616eceb1e00ebb7', 'be40234f501896c364ea58ddfc7aedbe', 1,
     $sec_txt$<p>La pose des accessoires s'effectue lors$sec_txt$,
     $sec_txt$<p><strong>Avant toute dépose :</strong> En cas de doute sur la présence d'amiante, ne démontez et ne nettoyez rien vous-même. Confiez le travail à un professionnel équipé. Ne brossez pas à sec les pièces couvertes de poussière de frein.</p>
<p>Garez la voiture sur un sol plat et stable. Calez les roues qui restent au sol avant toute commande pouvant desserrer le frein de stationnement. Si celui-ci est électrique, suivez la procédure du constructeur pour la mise en sécurité, la remise en service et le contrôle à l'arrêt. Si la procédure ou l'outil requis manque, confiez l'intervention à un atelier.</p>
<p>Levez-la aux points de levage prévus et posez-la tout de suite sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.</p>
<p>La pose des accessoires se fait lors$sec_txt$),
    ('conseil-1164-S4_DEPOSE-1772410400', 'S4_DEPOSE', 'bef89047019d0f408616eceb1e00ebb7', 'be40234f501896c364ea58ddfc7aedbe', 2,
     $sec_txt$<li><strong>Installer les nouvelles plaquettes</strong> : insérer$sec_txt$,
     $sec_txt$<li><strong>Rentrer les pistons, puis installer les nouvelles plaquettes</strong> : Faites rentrer les pistons avec l'outil et la méthode prescrits pour cet étrier. N'utilisez pas de pince-étau. Surveiller le niveau de liquide de frein dans le réservoir — il peut déborder lors de la rentrée des pistons. Ensuite, insérer$sec_txt$),
    ('conseil-1164-S4_DEPOSE-1772410400', 'S4_DEPOSE', 'bef89047019d0f408616eceb1e00ebb7', 'be40234f501896c364ea58ddfc7aedbe', 3,
     $sec_txt$<li><strong>Repousser les pistons d'étrier et remonter l'étrier</strong> : utiliser un repousse-piston ou une pince-étau. Surveiller le niveau de liquide de frein dans le réservoir — il peut déborder lors de la rentrée des pistons. Serrer les boulons d'étrier au couple prescrit (30 à 45 N.m selon le modèle).$sec_txt$,
     $sec_txt$<li><strong>Remonter l'étrier</strong> : serrer les vis de l'étrier et celles de son support au couple donné par le constructeur pour chacune.$sec_txt$),
    ('conseil-1164-S4_DEPOSE-1772410400', 'S4_DEPOSE', 'bef89047019d0f408616eceb1e00ebb7', 'be40234f501896c364ea58ddfc7aedbe', 4,
     $sec_txt$<li><strong>Effectuer le rodage des plaquettes</strong> : réaliser 5 à 10 freinages progressifs depuis 50 km/h en évitant l'arrêt complet.$sec_txt$,
     $sec_txt$<li><strong>Vérifier la pédale, puis roder les plaquettes</strong> : Avant de rouler, appuyez plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme. Si elle est molle ou descend, ne roulez pas. Roues remontées et serrées au couple prescrit, voiture au sol, faites contrôler le freinage avant de rouler. Si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. Pendant les premiers trajets, gardez plus de distance. Évitez les freinages brusques inutiles. En urgence, freinez sans hésiter aussi fort que nécessaire.$sec_txt$),
    ('conseil-1164-S4_DEPOSE-1772410400', 'S4_DEPOSE', 'bef89047019d0f408616eceb1e00ebb7', 'be40234f501896c364ea58ddfc7aedbe', 5,
     $sec_txt$Nettoyer les axes à la brosse métallique fine pour éliminer la rouille.$sec_txt$,
     $sec_txt$Ne brossez pas les axes, même avec une brosse humide. Faites-les nettoyer sans disperser de poussière, selon la méthode du constructeur. Faites remplacer tout axe endommagé.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_accessoires_de_plaquette_reprise_groupe_8) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1164' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_accessoires_de_plaquette_reprise_groupe_8 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_accessoires_de_plaquette_reprise_groupe_8 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_accessoires_de_plaquette_reprise_groupe_8 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1164' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_accessoires_de_plaquette_reprise_groupe_8 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_accessoires_de_plaquette_reprise_groupe_8 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1164';
  END LOOP;
END
$sec_accessoires_de_plaquette_reprise_groupe_8$;
