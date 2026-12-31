-- =============================================================================
-- Migration : Alternateur, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 4, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_alternateur_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_alternateur_lecture_entiere$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_alternateur_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_alternateur_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('16', 'S4_DEPOSE', '166eaca541c172db8de491ea2c5f6bbb', '95991ef9d6bd3e253344ce3ad525c7fd', 1,
     $sec_txt$<strong>Débrancher la batterie</strong> — Commencer$sec_txt$,
     $sec_txt$<strong>Débrancher la batterie</strong> — Couper le moteur, retirer la clé et laisser refroidir. Commencer$sec_txt$),
    ('16', 'S4_DEPOSE', '166eaca541c172db8de491ea2c5f6bbb', '95991ef9d6bd3e253344ce3ad525c7fd', 2,
     $sec_txt$il peut être nécessaire de déposer un support moteur ou un conduit d'admission pour dégager l'accès.$sec_txt$,
     $sec_txt$il peut être nécessaire de déposer un support moteur ou un conduit d'admission pour dégager l'accès. S'il faut retirer un support moteur, faites d'abord soutenir le moteur avec les outils et aux points prévus par le constructeur. Sans procédure adaptée, confiez l'intervention à un atelier.$sec_txt$),
    ('conseil-4-S6-1771583661643', 'S6', 'c78ac0246f47a70c44fc737f2a787df3', 'beb6b1e915f30deddd77806bf54d0c0f', 1,
     $sec_txt$</strong> — Vérifier la tension et l'alignement de la courroie neuve.$sec_txt$,
     $sec_txt$</strong> — Moteur arrêté et clé retirée, vérifier la tension et l'alignement de la courroie neuve.$sec_txt$),
    ('conseil-4-S6-1771583661643', 'S6', 'c78ac0246f47a70c44fc737f2a787df3', 'beb6b1e915f30deddd77806bf54d0c0f', 2,
     $sec_txt$Après le premier trajet, inspecter la borne B+$sec_txt$,
     $sec_txt$Après le premier trajet, moteur arrêté et refroidi, regarder sans toucher la borne B+, qui reste sous tension,$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_alternateur_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '4' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_alternateur_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_alternateur_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_alternateur_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '4' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_alternateur_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_alternateur_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '4';
  END LOOP;
END
$sec_alternateur_lecture_entiere$;
