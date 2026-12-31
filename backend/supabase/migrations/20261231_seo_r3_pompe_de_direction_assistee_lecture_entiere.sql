-- =============================================================================
-- Migration : Pompe de direction assistée, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 12, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_pompe_de_direction_assistee_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_de_direction_assistee_lecture_entiere$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_de_direction_assistee_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_de_direction_assistee_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('43', 'S4_DEPOSE', '46a826d9347b3f420a3166d77d25ac1e', '54f783a9836e00c66427888a4f513f5d', 1,
     $sec_txt$<b>1.</b> Débrancher la batterie.<br>$sec_txt$,
     $sec_txt$<b>1.</b> Couper le moteur et laisser refroidir : le liquide de direction peut être brûlant. Ne jamais ouvrir un raccord moteur tournant, car le circuit est alors sous forte pression. Débrancher ensuite la batterie.<br>$sec_txt$),
    ('43', 'S4_DEPOSE', '46a826d9347b3f420a3166d77d25ac1e', '54f783a9836e00c66427888a4f513f5d', 2,
     $sec_txt$<b>4.</b> Déconnecter les durites$sec_txt$,
     $sec_txt$<b>4.</b> Faites mettre le circuit en sécurité et vérifier l'absence de pression selon la procédure du constructeur avant d'ouvrir un raccord. Si cette vérification est impossible, n'ouvrez pas le circuit. Déconnecter ensuite les durites$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_de_direction_assistee_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '12' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_de_direction_assistee_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_de_direction_assistee_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_de_direction_assistee_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '12' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_de_direction_assistee_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_de_direction_assistee_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '12';
  END LOOP;
END
$sec_pompe_de_direction_assistee_lecture_entiere$;
