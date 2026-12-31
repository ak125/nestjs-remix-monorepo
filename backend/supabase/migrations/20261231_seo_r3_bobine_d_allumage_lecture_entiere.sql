-- =============================================================================
-- Migration : Bobine d'allumage, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 689, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_bobine_d_allumage_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bobine_d_allumage_lecture_entiere$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bobine_d_allumage_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bobine_d_allumage_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('466', 'S4_DEPOSE', '379278bba1197eb032b561e4524d2a20', '92ac2d44a69dae3a4c75be727b873c00', 1,
     $sec_txt$<b>1.</b> Débranchez la batterie (borne négative).$sec_txt$,
     $sec_txt$<b>1.</b> Coupez le moteur, retirez la clé et laissez refroidir : l'allumage travaille sous haute tension et le moteur brûle. Débranchez ensuite la batterie (borne négative).$sec_txt$),
    ('conseil-689-S6-20260301', 'S6', '93f8b9972244347d2b70b6b58e6bb863', '6a09ab1e1cf22e7de8c479742a4d41e1', 1,
     $sec_txt$- Contrôler l'absence d'arc électrique autour du connecteur de la bobine<br>$sec_txt$,
     $sec_txt$- Ne toucher ni la bobine ni ses câbles moteur tournant : la haute tension peut provoquer un choc grave. Si un arc électrique est visible, couper le contact et faire contrôler l'allumage<br>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bobine_d_allumage_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '689' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bobine_d_allumage_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bobine_d_allumage_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bobine_d_allumage_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '689' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bobine_d_allumage_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bobine_d_allumage_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '689';
  END LOOP;
END
$sec_bobine_d_allumage_lecture_entiere$;
