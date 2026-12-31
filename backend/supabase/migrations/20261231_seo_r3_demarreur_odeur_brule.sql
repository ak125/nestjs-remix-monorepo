-- =============================================================================
-- Migration : Démarreur, page conseils R3, conduite à tenir en cas de fumée ou d'odeur de brûlé
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 2, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La page cite l'odeur de brûlé sans dire quoi faire. Signalé par Codex, VERDICT-CODEX-groupe-19-v4.md.
-- RETOUR : 20261231_seo_r3_demarreur_odeur_brule.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_demarreur_odeur_brule$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_demarreur_odeur_brule (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_demarreur_odeur_brule (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('8', 'S2', '94cdeb45c5b5ed7f2cf2d4abcec9aee6', '05c2a6c58588b983b1ce9f3fcdc96840', 1,
     $sec_txt$Ne pas attendre la panne complète pour intervenir.$sec_txt$,
     $sec_txt$<p>En cas de fumée ou d'odeur de brûlé au démarrage, ne prenez pas la route. Si vous roulez déjà, arrêtez-vous dès que vous pouvez le faire en sécurité. Coupez le contact si vous pouvez le faire sans danger. Faites sortir immédiatement tous les occupants et éloignez-vous ensemble du véhicule et de la circulation. N'ouvrez pas le capot et ne retournez pas au véhicule. Depuis un lieu sûr, appelez les secours (en France, le 18 ou le 112). Ne redémarrez pas. Faites contrôler le véhicule avant toute remise en route.</p>
Ne pas attendre la panne complète pour intervenir.$sec_txt$),
    ('8', 'S2', '94cdeb45c5b5ed7f2cf2d4abcec9aee6', '05c2a6c58588b983b1ce9f3fcdc96840', 2,
     $sec_txt$<br>- Grincement ou bruit anormal au démarrage<br>- Odeur de brûlé électrique au démarrage<br>- Plus$sec_txt$,
     $sec_txt$<br>- Grincement ou bruit anormal au démarrage<br>- Plus$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_demarreur_odeur_brule) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '2' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_demarreur_odeur_brule : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_demarreur_odeur_brule : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_demarreur_odeur_brule LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '2' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_demarreur_odeur_brule WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_demarreur_odeur_brule : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '2' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_demarreur_odeur_brule : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_demarreur_odeur_brule$;
