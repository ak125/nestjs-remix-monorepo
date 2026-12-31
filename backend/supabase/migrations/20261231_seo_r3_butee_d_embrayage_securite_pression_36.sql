-- =============================================================================
-- Migration : Butée d'embrayage, page conseils R3, circuit hydraulique sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 48, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Dangers confirmés par Codex dans VERDICT-CODEX-groupe-35b.md (31 décembre 2026).
-- RETOUR : 20261231_seo_r3_butee_d_embrayage_securite_pression_36.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_butee_d_embrayage_securite_pression_36$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_butee_d_embrayage_securite_pression_36 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_butee_d_embrayage_securite_pression_36 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('68', 'S4_DEPOSE', '813b1a7bd013087cc9a60dc87bdabbba', '4e0d7c9a5b619fac7b41787a394a2dfb', 1,
     $sec_txt$<ol>
<li>Déconnecter la batterie et lever$sec_txt$,
     $sec_txt$<p>Si la commande d'embrayage est pilotée, ou si vous ne savez pas de quel montage il s'agit, ne suivez pas cette procédure. Confiez l'intervention à un professionnel formé. Sur certains montages, le circuit peut rester sous pression. Le professionnel doit le mettre en sécurité et, si nécessaire, hors pression selon la procédure du constructeur avant toute déconnexion.</p>
<ol>
<li>Déconnecter la batterie et lever$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_butee_d_embrayage_securite_pression_36) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '48' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_butee_d_embrayage_securite_pression_36 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_butee_d_embrayage_securite_pression_36 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_butee_d_embrayage_securite_pression_36 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '48' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_butee_d_embrayage_securite_pression_36 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_butee_d_embrayage_securite_pression_36 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '48' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_butee_d_embrayage_securite_pression_36 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_butee_d_embrayage_securite_pression_36$;
