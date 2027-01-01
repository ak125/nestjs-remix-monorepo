-- =============================================================================
-- Migration : Butée d'embrayage, page conseils R3, calage ou purge
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 48, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : sur 82 et 402, le frein électrique passait en position de montage avant le calage des roues.
--    Sur 48, la purge faisait pomper la pédale vis ouverte, avant la remise en place de la boîte.
-- RETOUR : 20261231_seo_r3_butee_d_embrayage_securite_calage_purge.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_butee_d_embrayage_securite_calage_purge$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_butee_d_embrayage_securite_calage_purge (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_butee_d_embrayage_securite_calage_purge (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('69', 'S4_REPOSE', '694f98871099ca41ae9a63253b843118', '50f8342045ddea48cea595468ef57612', 1,
     $sec_txt$reconnectez la <b>canalisation hydraulique</b> et purgez le circuit : appuyez et relâchez lentement la pédale d'embrayage plusieurs fois avec le bouchon de purge ouvert jusqu'à absence de bulles d'air.</li>$sec_txt$,
     $sec_txt$reconnectez la <b>canalisation hydraulique</b>, mais n'appuyez pas sur la pédale d'embrayage. Une fois la boîte de vitesses remontée, faites effectuer la purge selon la procédure et avec le matériel prescrits pour votre véhicule.</li>$sec_txt$),
    ('conseil-48-S5-1771439201602', 'S5', '9b49071fdb903b895da1ff69a7b09e39', 'b3e843c2b4fce7838e62fba311d73ae4', 1,
     $sec_txt$Purger le circuit hydraulique en appuyant et relâchant lentement la pédale plusieurs fois, bouchon de purge ouvert, jusqu'à absence de bulles d'air$sec_txt$,
     $sec_txt$Faire effectuer la purge selon la procédure et avec le matériel prescrits pour le véhicule, une fois la boîte de vitesses remontée$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_butee_d_embrayage_securite_calage_purge) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '48' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_butee_d_embrayage_securite_calage_purge : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_butee_d_embrayage_securite_calage_purge : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_butee_d_embrayage_securite_calage_purge LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '48' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_butee_d_embrayage_securite_calage_purge WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_butee_d_embrayage_securite_calage_purge : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '48';
  END LOOP;
END
$sec_butee_d_embrayage_securite_calage_purge$;
