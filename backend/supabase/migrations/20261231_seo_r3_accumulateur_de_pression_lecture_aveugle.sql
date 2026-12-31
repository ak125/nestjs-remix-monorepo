-- =============================================================================
-- Migration : Accumulateur de pression, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1064, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : frein électrique, purge, voyant de frein rouge, moteur tourné à la main, moteur mal soutenu, contact coupé en roulant, airbag, liquide de frein.
-- RETOUR : 20261231_seo_r3_accumulateur_de_pression_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_accumulateur_de_pression_lecture_aveugle$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_accumulateur_de_pression_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_accumulateur_de_pression_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('520', 'S2', 'e10e20c985434930dc7359b1f456f6bc', 'd28f40553fca3e3d58c3e057d8b0ddbc', 1,
     $sec_txt$<p><strong>Test rapide sans outil :</strong> couper le contact (moteur froid ou chaud). Appuyer sur la pédale de frein à fond et compter le nombre d'appuis avant que la pédale devienne dure et résistante. Un accumulateur sain tient <strong>10 à 20 appuis</strong>. Entre 5 et 10 appuis, la pièce est en fin de vie. Moins de 5 appuis : remplacement immédiat.</p>$sec_txt$,
     $sec_txt$<p><strong>Contrôle :</strong> un nombre d'appuis sur la pédale ne permet pas de juger l'accumulateur ni la pompe : faites contrôler la pression en atelier. En cas de pédale anormale, de fuite ou de voyant, ne roulez pas.</p>$sec_txt$),
    ('520', 'S2', 'e10e20c985434930dc7359b1f456f6bc', 'd28f40553fca3e3d58c3e057d8b0ddbc', 2,
     $sec_txt$Tester avec le compte d'appuis pédale (moins de 5 = remplacement immédiat)$sec_txt$,
     $sec_txt$Ne pas rouler ; faire contrôler la pression en atelier$sec_txt$),
    ('520', 'S2', 'e10e20c985434930dc7359b1f456f6bc', 'd28f40553fca3e3d58c3e057d8b0ddbc', 3,
     $sec_txt$l'assistance disparaît après 3 à 5 freinages$sec_txt$,
     $sec_txt$l'assistance disparaît au fil des freinages$sec_txt$),
    ('520', 'S2', 'e10e20c985434930dc7359b1f456f6bc', 'd28f40553fca3e3d58c3e057d8b0ddbc', 4,
     $sec_txt$vérifier à chaque révision ou tous les 15 000 km si la pédale devient dure après 3 à 4 freinages moteur éteint.$sec_txt$,
     $sec_txt$faire contrôler la pression du circuit en atelier lors des révisions.$sec_txt$),
    ('520', 'S2', 'e10e20c985434930dc7359b1f456f6bc', 'd28f40553fca3e3d58c3e057d8b0ddbc', 5,
     $sec_txt$Remplacer l'accumulateur ; vérifier aussi la pompe hydraulique$sec_txt$,
     $sec_txt$Ne roulez pas. Faites contrôler le circuit en atelier avant de décider d'un remplacement.$sec_txt$),
    ('520', 'S2', 'e10e20c985434930dc7359b1f456f6bc', 'd28f40553fca3e3d58c3e057d8b0ddbc', 6,
     $sec_txt$Le remplacement s'impose dès l'apparition de symptômes ou lors d'un contrôle préventif.$sec_txt$,
     $sec_txt$Faites contrôler le circuit dès les premiers symptômes.$sec_txt$),
    ('conseil-1064-S8-1772409919', 'S8', 'b7318fe36ad1201a65132c9c9422deb3', '24bd21587fe44d6d31041cdeceba3da0', 1,
     $sec_txt$Tester en coupant le moteur et en appuyant sur la pédale : moins de 5 appuis avant durcissement confirme l'accumulateur à plat. Un accumulateur neuf résout ce problème dans 80 % des cas ; si la pompe continue de tourner avec une pièce neuve, la pompe elle-même est défaillante.$sec_txt$,
     $sec_txt$La pompe ou une fuite peuvent aussi être en cause. Un nombre d'appuis sur la pédale ne permet pas de juger l'accumulateur ni la pompe : faites contrôler la pression en atelier.$sec_txt$),
    ('conseil-1064-S8-1772409919', 'S8', 'b7318fe36ad1201a65132c9c9422deb3', '24bd21587fe44d6d31041cdeceba3da0', 2,
     $sec_txt$Le test de base ne nécessite aucun outil spécial. Couper le contact (moteur froid ou chaud peu importe). Appuyer sur la pédale de frein à fond et compter le nombre d'appuis avant que la pédale devienne dure. Un accumulateur sain produit 10 à 20 appuis. Entre 5 et 10 appuis : accumulateur en fin de vie mais encore fonctionnel. Moins de 5 appuis : accumulateur épuisé à remplacer immédiatement.$sec_txt$,
     $sec_txt$Un nombre d'appuis sur la pédale ne permet pas de juger l'accumulateur ni la pompe : faites contrôler la pression en atelier. En cas de pédale anormale, de fuite ou de voyant, ne roulez pas.$sec_txt$),
    ('conseil-1064-S8-1772409919', 'S8', 'b7318fe36ad1201a65132c9c9422deb3', '24bd21587fe44d6d31041cdeceba3da0', 3,
     $sec_txt$Le type de liquide dépend strictement du système. Les circuits Citroën/Peugeot à technologie hydraulique LHM/LDS utilisent un liquide hydraulique minéral (LHM, vert, ou LDS selon les générations). Les circuits de freinage ABS/ESP classiques (Volkswagen, Renault, Toyota, Ford, BMW, etc.) utilisent du liquide de frein synthétique DOT 4 ou DOT 5.1. Ces deux familles sont totalement incompatibles : une contamination croisée détruit les joints en caoutchouc en quelques heures et nécessite un rinçage complet du circuit avec remplacement de tous les composants à joints. Lire l'étiquette sur le réservoir hydraulique avant de compléter.$sec_txt$,
     $sec_txt$Faites identifier le circuit et la spécification du liquide prescrite par le constructeur pour votre véhicule. Ne choisissez pas le liquide d'après la marque, la couleur ou le type de suspension. Ne mélangez pas les liquides. En cas de doute ou d'erreur de remplissage, ne roulez pas et faites contrôler le circuit en atelier.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_accumulateur_de_pression_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1064' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_accumulateur_de_pression_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_accumulateur_de_pression_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_accumulateur_de_pression_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1064' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_accumulateur_de_pression_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_accumulateur_de_pression_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1064';
  END LOOP;
END
$sec_accumulateur_de_pression_lecture_aveugle$;
