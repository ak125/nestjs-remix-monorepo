-- =============================================================================
-- Migration : Commande de ventilation, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1385, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_commande_de_ventilation_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_commande_de_ventilation_lecture_entiere$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_commande_de_ventilation_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_commande_de_ventilation_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('597', 'S4_REPOSE', 'a382b8ec0213bea3eddcb6d6f5f1d321', '0bd27417499e0dd7c91a578ad9b18c3c', 1,
     $sec_txt$branchez-le temporairement en direct sur la batterie pour vérifier qu'il tourne à toutes les vitesses.$sec_txt$,
     $sec_txt$faites-le tester par un professionnel. Ne le branchez pas en direct sur la batterie : un court-circuit peut provoquer un feu et la turbine peut blesser les doigts.$sec_txt$),
    ('conseil-1385-S5-1771439205189', 'S5', '0e53f901223e60e4c2b6538ebc5bf387', '140fcc5b5cd02032452113a59e41b19d', 1,
     $sec_txt$Alimenter le pulseur directement sur la batterie (test hors circuit) pour confirmer qu'il tourne à toutes les vitesses avant diagnostic commande$sec_txt$,
     $sec_txt$Faire tester le pulseur par un professionnel avant de conclure à une panne de la commande$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_commande_de_ventilation_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1385' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_commande_de_ventilation_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_commande_de_ventilation_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_commande_de_ventilation_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1385' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_commande_de_ventilation_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_commande_de_ventilation_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1385';
  END LOOP;
END
$sec_commande_de_ventilation_lecture_entiere$;
