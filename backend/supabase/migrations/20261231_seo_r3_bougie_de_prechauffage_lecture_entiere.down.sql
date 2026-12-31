-- =============================================================================
-- Retour de 20261231_seo_r3_bougie_de_prechauffage_lecture_entiere.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 243, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bougie_de_prechauffage_lecture_entiere_r$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bougie_de_prechauffage_lecture_entiere_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bougie_de_prechauffage_lecture_entiere_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('173', 'S4_DEPOSE', '6b267a57c159c3e01a461f7db9ca8a9d', '338c69b3fef073e04c40de85e2479eee', 1,
     $sec_txt$<strong>Respecter la température prévue</strong> — Suivre la notice du moteur. Si elle demande un moteur tiède, confier le démontage à un atelier : le moteur et l'échappement brûlent, et le dégrippant peut prendre feu. Ne jamais$sec_txt$,
     $sec_txt$<strong>Intervenir moteur chaud si possible</strong> — Sur un moteur chaud (mais pas brûlant), la dilatation thermique du métal de culasse facilite le dévissage. Ne jamais$sec_txt$),
    ('173', 'S4_DEPOSE', '6b267a57c159c3e01a461f7db9ca8a9d', '338c69b3fef073e04c40de85e2479eee', 2,
     $sec_txt$Moteur arrêté et froid, pulvériser du dégrippant à la base du filetage de chaque bougie. Le dégrippant est très inflammable : ne l'utilisez jamais sur une pièce chaude, ni près d'une flamme ou d'une étincelle.$sec_txt$,
     $sec_txt$Pulvériser du dégrippant à la base du filetage de chaque bougie.$sec_txt$),
    ('173', 'S4_DEPOSE', '6b267a57c159c3e01a461f7db9ca8a9d', '338c69b3fef073e04c40de85e2479eee', 3,
     $sec_txt$suivre la température de démontage indiquée par la notice et utiliser un dégrippant en avance, moteur froid.$sec_txt$,
     $sec_txt$intervenir moteur chaud (métal dilaté = bougies moins grippées) et utiliser un dégrippant en avance.$sec_txt$),
    ('conseil-243-S8-1771439236514', 'S8', '40b783d2d76d92c88856c67b0cb480a9', '6685bd8822adbf2c2906b308a52cbcd6', 1,
     $sec_txt$Travailler moteur froid, sauf consigne contraire de la notice, utiliser un dégrippant loin de toute pièce chaude, ne pas forcer.$sec_txt$,
     $sec_txt$Démonter moteur chaud, utiliser un dégrippant, ne pas forcer.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bougie_de_prechauffage_lecture_entiere_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '243' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bougie_de_prechauffage_lecture_entiere_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bougie_de_prechauffage_lecture_entiere_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bougie_de_prechauffage_lecture_entiere_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '243' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bougie_de_prechauffage_lecture_entiere_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bougie_de_prechauffage_lecture_entiere_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '243';
  END LOOP;
END
$sec_bougie_de_prechauffage_lecture_entiere_r$;
