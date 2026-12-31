-- =============================================================================
-- Migration : Poulie d'arbre à cames, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1067, 5 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : frein électrique, purge, voyant de frein rouge, moteur tourné à la main, moteur mal soutenu, contact coupé en roulant, airbag, liquide de frein.
-- RETOUR : 20261231_seo_r3_poulie_d_arbre_a_cames_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_poulie_d_arbre_a_cames_lecture_aveugle$
DECLARE
  v_total constant integer := 5;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_poulie_d_arbre_a_cames_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_poulie_d_arbre_a_cames_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1067-S_GARAGE-1775230111042', 'S_GARAGE', 'a0171447784bcd3a874367764c544e95', 'f24a6147c9021fc7dbd8d772c488d3de', 1,
     $sec_txt$les repères ne sont plus alignés après deux tours à la main$sec_txt$,
     $sec_txt$les repères ne sont plus alignés lors du contrôle prévu par la notice$sec_txt$),
    ('524', 'S4_DEPOSE', '9e60485a0bf5c936580bc45e0120e3ad', 'a89c094f1eeb5825ecc946c9efc5b394', 1,
     $sec_txt$, soutenez d'abord le moteur. Il ne doit pas pouvoir bouger.$sec_txt$,
     $sec_txt$, le moteur ne doit pas pouvoir bouger. Avant toute dépose d'un support, faites maintenir le moteur avec le matériel et aux points prescrits. Sans garantie de stabilité, ne desserrez rien et confiez le travail à un atelier.$sec_txt$),
    ('524', 'S4_DEPOSE', '9e60485a0bf5c936580bc45e0120e3ad', 'a89c094f1eeb5825ecc946c9efc5b394', 2,
     $sec_txt$Tournez le moteur lentement, à la main et dans son sens de rotation, par la vis du vilebrequin. Amenez-le au point$sec_txt$,
     $sec_txt$Immobilisez le véhicule et empêchez tout démarrage selon la notice. Ne faites tourner le moteur à la main que si la procédure du moteur le prévoit, avec le point d'entraînement, l'outil, le sens et le nombre de tours prescrits. Gardez les doigts hors des zones de pincement. En cas de résistance anormale, arrêtez sans forcer. Amenez ainsi le moteur, lentement, au point$sec_txt$),
    ('525', 'S4_REPOSE', '56f2621e11957e06d137ea3edea77607', '8dd7da78a3ea75a6fced8e1f8e793078', 1,
     $sec_txt$Tournez le moteur à la main de deux tours complets, dans son sens de rotation, par la vis du vilebrequin. Si vous sentez une résistance anormale, arrêtez et cherchez la cause.$sec_txt$,
     $sec_txt$Avant toute rotation, vérifiez les repères et le maintien prescrit du pignon. Immobilisez le véhicule et empêchez tout démarrage selon la notice. Ne faites tourner le moteur à la main que si la procédure du moteur le prévoit, avec le point d'entraînement, l'outil, le sens et le nombre de tours prescrits. Gardez les doigts hors des zones de pincement. En cas de résistance anormale, arrêtez sans forcer. Cherchez alors la cause.$sec_txt$),
    ('525', 'S4_REPOSE', '56f2621e11957e06d137ea3edea77607', '8dd7da78a3ea75a6fced8e1f8e793078', 2,
     $sec_txt$<li>Rebranchez la batterie, borne positive d'abord.</li>$sec_txt$,
     $sec_txt$<li>Rebranchez la batterie, borne positive d'abord.</li>
<li>Avant tout démarrage, retirez les outils, remontez les protections et vérifiez la position de boîte et le frein de stationnement selon la notice.</li>$sec_txt$),
    ('conseil-1067-S5-1771439223128', 'S5', '1f8e019b368acc546d93c81277abbb03', '62db15dcc4f5be61416e36f58203752f', 1,
     $sec_txt$faites d'abord deux tours complets à la main, puis vérifiez les repères$sec_txt$,
     $sec_txt$contrôlez d'abord le calage et les repères selon la procédure du moteur. Ne tournez le moteur à la main que si elle le prévoit$sec_txt$),
    ('conseil-1067-S6', 'S6', '58d5ae5df747f3289d4f5930808db6bf', 'a69ac011b9a9c2c3d336d89346512a72', 1,
     $sec_txt$le calage a été contrôlé après deux tours à la main$sec_txt$,
     $sec_txt$le calage a été contrôlé selon la procédure du moteur$sec_txt$),
    ('conseil-1067-S6', 'S6', '58d5ae5df747f3289d4f5930808db6bf', 'a69ac011b9a9c2c3d336d89346512a72', 2,
     $sec_txt$moteur arrêté, regardez autour de la distribution et sous la voiture.$sec_txt$,
     $sec_txt$moteur arrêté, regardez autour de la distribution, puis observez le sol depuis le côté, sans vous glisser sous la voiture.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_poulie_d_arbre_a_cames_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1067' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_poulie_d_arbre_a_cames_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_poulie_d_arbre_a_cames_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_poulie_d_arbre_a_cames_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1067' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_poulie_d_arbre_a_cames_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_poulie_d_arbre_a_cames_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1067';
  END LOOP;
END
$sec_poulie_d_arbre_a_cames_lecture_aveugle$;
