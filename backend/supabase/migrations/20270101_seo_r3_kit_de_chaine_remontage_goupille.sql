-- =============================================================================
-- Migration : Kit de chaîne de distribution, page conseils R3, goupille du tendeur
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 1389, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La photo de la goupille est écartée : sa consigne rejoint le texte. Phrase de Codex, images-r3-cardan-kit-v1/rendu/rendu.md, section 2.
-- RETOUR : 20270101_seo_r3_kit_de_chaine_remontage_goupille.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_kit_de_chaine_remontage_goupille$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_kit_de_chaine_remontage_goupille (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_kit_de_chaine_remontage_goupille (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('602', 'S4_REPOSE', '8771902685118882906928d4a8eff8f3', 'fe05293452b5d7054f58a929043159ab', 1,
     $sec_txt$Monter le tendeur neuf avec sa goupille, puis serrer ses vis. Retirer ensuite la goupille : le tendeur vient appuyer sur la chaîne.$sec_txt$,
     $sec_txt$Monter le tendeur neuf avec sa goupille, puis serrer ses vis. Retirer ensuite la goupille : le tendeur vient appuyer sur la chaîne. L'atelier suit la notice du moteur pour le serrage et le retrait de la goupille.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_de_chaine_remontage_goupille) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1389' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_kit_de_chaine_remontage_goupille : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_kit_de_chaine_remontage_goupille : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_de_chaine_remontage_goupille LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1389' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_kit_de_chaine_remontage_goupille WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_kit_de_chaine_remontage_goupille : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1389' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_kit_de_chaine_remontage_goupille : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_kit_de_chaine_remontage_goupille$;
