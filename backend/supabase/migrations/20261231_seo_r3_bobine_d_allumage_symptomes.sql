-- =============================================================================
-- Migration : Bobine d'allumage, page conseils R3, liste des symptômes lisible
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 689, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- La liste affiche « id: S1 » à « id: S6 » à la place des symptômes, vu en ligne le 31 déc. 2026.
-- Quatre signes, chacun chez deux éditeurs : Delphi et HELLA (captures RAW du 23 déc. 2026).
-- RETOUR : 20261231_seo_r3_bobine_d_allumage_symptomes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bobine_d_allumage_symptomes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bobine_d_allumage_symptomes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bobine_d_allumage_symptomes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('465', 'S2', '9816b8c5c0fe2657c6e0482e31352121', 'c0fc90adb15700c5dc22644fa68dbfec', 1,
     $sec_txt$- id: S1<br>- id: S2<br>- id: S3<br>- id: S4<br>- id: S5<br>- id: S6$sec_txt$,
     $sec_txt$- Ratés du moteur, surtout à l'accélération : un cylindre travaille mal<br>- Perte de puissance : l'étincelle est trop faible, ou le moteur passe en mode dégradé<br>- Démarrage difficile ou impossible : la bougie ne reçoit plus assez de tension<br>- Voyant moteur allumé : un défaut est enregistré, à lire avec un outil de diagnostic$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bobine_d_allumage_symptomes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '689' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bobine_d_allumage_symptomes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bobine_d_allumage_symptomes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bobine_d_allumage_symptomes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '689' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bobine_d_allumage_symptomes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bobine_d_allumage_symptomes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '689' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_bobine_d_allumage_symptomes : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_bobine_d_allumage_symptomes$;
