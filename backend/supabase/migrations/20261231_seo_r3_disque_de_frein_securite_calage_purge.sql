-- =============================================================================
-- Migration : Disque de frein, page conseils R3, calage ou purge
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 82, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : sur 82 et 402, le frein électrique passait en position de montage avant le calage des roues.
--    Sur 48, la purge faisait pomper la pédale vis ouverte, avant la remise en place de la boîte.
-- RETOUR : 20261231_seo_r3_disque_de_frein_securite_calage_purge.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_disque_de_frein_securite_calage_purge$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_disque_de_frein_securite_calage_purge (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_disque_de_frein_securite_calage_purge (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('108', 'S4_DEPOSE', '215ad6e033d2ad575229d8d6d50aa3dd', '2c20634730ca71f59df477f1363a0509', 1,
     $sec_txt$<li>Si le frein de stationnement est électrique, mettez d'abord les étriers arrière en position de montage avec l'outil de diagnostic. Selon ATE, l'étrier peut être abîmé sans cela. Sans cet outil, ne touchez pas à l'étrier arrière.</li>$sec_txt$,
     $sec_txt$<li>Garez la voiture sur un sol plat et stable, et calez les roues qui restent au sol, selon la notice. Faites-le avant toute commande qui peut desserrer le frein de stationnement.</li>$sec_txt$),
    ('108', 'S4_DEPOSE', '215ad6e033d2ad575229d8d6d50aa3dd', '2c20634730ca71f59df477f1363a0509', 2,
     $sec_txt$<li>Garez la voiture sur un sol plat et calez les roues qui restent au sol.</li>$sec_txt$,
     $sec_txt$<li>Si le frein de stationnement est électrique, mettez ensuite les étriers arrière en position de montage avec l'outil de diagnostic, selon la procédure prévue pour ce montage. Selon ATE, l'étrier peut être abîmé sans cela. Sans cet outil, ne touchez pas à l'étrier arrière.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_disque_de_frein_securite_calage_purge) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '82' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_disque_de_frein_securite_calage_purge : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_disque_de_frein_securite_calage_purge : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_disque_de_frein_securite_calage_purge LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '82' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_disque_de_frein_securite_calage_purge WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_disque_de_frein_securite_calage_purge : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '82';
  END LOOP;
END
$sec_disque_de_frein_securite_calage_purge$;
