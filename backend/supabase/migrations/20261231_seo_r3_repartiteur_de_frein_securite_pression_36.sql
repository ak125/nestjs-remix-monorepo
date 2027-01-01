-- =============================================================================
-- Migration : Répartiteur de frein, page conseils R3, circuit hydraulique sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 73, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Dangers confirmés par Codex dans VERDICT-CODEX-groupe-35b.md (31 décembre 2026).
-- RETOUR : 20261231_seo_r3_repartiteur_de_frein_securite_pression_36.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_repartiteur_de_frein_securite_pression_36$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_repartiteur_de_frein_securite_pression_36 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_repartiteur_de_frein_securite_pression_36 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('54e7e197-2d82-4d7a-b607-9437a31da16d', 'S7', '424288f3f154c14dde1777cb38fdf544', '514a0ff43e08f8c57eb7cc2e1230b82d', 1,
     $sec_txt$Palper les flexibles lors du remplacement du répartiteur et les remplacer s'ils sont durs, gonflés ou présentent des craquelures superficielles.$sec_txt$,
     $sec_txt$Ne palpez jamais un flexible sous pression et ne cherchez pas une fuite avec la main. Faites contrôler les flexibles en atelier et faites remplacer ceux qui sont durs, gonflés ou présentent des craquelures superficielles.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_repartiteur_de_frein_securite_pression_36) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '73' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_repartiteur_de_frein_securite_pression_36 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_repartiteur_de_frein_securite_pression_36 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_repartiteur_de_frein_securite_pression_36 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '73' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_repartiteur_de_frein_securite_pression_36 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_repartiteur_de_frein_securite_pression_36 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '73' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_repartiteur_de_frein_securite_pression_36 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_repartiteur_de_frein_securite_pression_36$;
