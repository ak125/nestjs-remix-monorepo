-- =============================================================================
-- Retour de 20261231_seo_r3_fap_lecture_entiere.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1256, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_fap_lecture_entiere_r$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_fap_lecture_entiere_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_fap_lecture_entiere_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('561', 'S4_DEPOSE', '4b80c8ceff1bb73a7d4534a1ff62f1dd', '2b80a35bd2854f60a102f937102ab45e', 1,
     $sec_txt$- Levez la voiture aux points de levage prévus, sur un sol plat et stable, et posez-la tout de suite sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.<br>$sec_txt$,
     $sec_txt$- Levez et calez le véhicule. <br>$sec_txt$),
    ('561', 'S4_DEPOSE', '4b80c8ceff1bb73a7d4534a1ff62f1dd', '2b80a35bd2854f60a102f937102ab45e', 2,
     $sec_txt$- Coupez le moteur et laissez refroidir complètement toute la ligne d'échappement. Le filtre peut rester brûlant longtemps après un trajet ou une régénération.<br>- Débranchez la <b>batterie</b>$sec_txt$,
     $sec_txt$- Débranchez la <b>batterie</b>$sec_txt$),
    ('conseil-1256-S5-1771439212256', 'S5', '47413fd2d4641afbe82c4cb383e5f832', '6efb9792981b43f709e82afdec564a16', 1,
     $sec_txt$Si les conditions le permettent, continuer à rouler selon la notice du véhicule. Ne pas laisser le moteur tourner à l'arrêt pour finir la régénération : l'échappement est brûlant et ses gaz peuvent tuer. Ne jamais s'arrêter au-dessus d'herbes sèches ou d'autres matières qui brûlent$sec_txt$,
     $sec_txt$Laisser tourner le moteur jusqu'à extinction du voyant FAP (5 à 20 minutes). Ne pas s'arrêter dès que le voyant s'allume$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_fap_lecture_entiere_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1256' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_fap_lecture_entiere_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_fap_lecture_entiere_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_fap_lecture_entiere_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1256' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_fap_lecture_entiere_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_fap_lecture_entiere_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1256';
  END LOOP;
END
$sec_fap_lecture_entiere_r$;
