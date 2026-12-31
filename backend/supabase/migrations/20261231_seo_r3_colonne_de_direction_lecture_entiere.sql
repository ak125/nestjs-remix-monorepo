-- =============================================================================
-- Migration : Colonne de direction, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1211, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_colonne_de_direction_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_colonne_de_direction_lecture_entiere$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_colonne_de_direction_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_colonne_de_direction_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('552', 'S4_DEPOSE', 'dc4776198efca5ba5764ec3752a0666d', '1d30126c7f5d579ff92b986a387b0715', 1,
     $sec_txt$- Démontez l'airbag conducteur si équipé.<br>$sec_txt$,
     $sec_txt$- Si la voiture a un airbag conducteur, faites-le déposer par un professionnel formé : il peut se déclencher et blesser gravement. Le délai d'attente après le débranchement de la batterie est donné par le constructeur et change d'un modèle à l'autre. Ne continuez pas tant que l'airbag n'a pas été déposé.<br>$sec_txt$),
    ('552', 'S4_DEPOSE', 'dc4776198efca5ba5764ec3752a0666d', '1d30126c7f5d579ff92b986a387b0715', 2,
     $sec_txt$- Débranchez les connecteurs électriques au niveau du <b>volant de direction</b>.<br>$sec_txt$,
     $sec_txt$- Débranchez les connecteurs électriques au niveau du <b>volant de direction</b>, sauf ceux de l'airbag. Ne manipulez pas les connecteurs d'airbag.<br>$sec_txt$),
    ('553', 'S4_REPOSE', 'aa6837a9e9e0674cb776338806405e35', 'b47dc056146a758d1137ffacc8263772', 1,
     $sec_txt$- Remontez l'airbag conducteur.<br>- <b>Rebranchez la batterie</b>.<br>$sec_txt$,
     $sec_txt$- Faites remonter l'airbag et rebrancher la batterie par un professionnel formé, selon la procédure du constructeur.<br>- Ne roulez pas si le voyant d'airbag ou de direction reste allumé.<br>$sec_txt$),
    ('553', 'S4_REPOSE', 'aa6837a9e9e0674cb776338806405e35', 'b47dc056146a758d1137ffacc8263772', 2,
     $sec_txt$- Rebranchez tous les connecteurs débranchez.<br>$sec_txt$,
     $sec_txt$- Rebranchez les connecteurs que vous avez débranchés, sauf ceux de l'airbag. Ne manipulez pas les connecteurs d'airbag. Faites contrôler leur branchement et leur verrouillage par le professionnel formé, système mis en sécurité selon la procédure du constructeur, avant toute remise sous tension.<br>$sec_txt$),
    ('conseil-1211-S6-20260301', 'S6', '0c62b605b2c3d4f77fea27bd55defd80', 'dcbb8b869c43c05c17a381629b4ad93c', 1,
     $sec_txt$ajustez si nécessaire en déposant le volant et repositionnant l'airbag.$sec_txt$,
     $sec_txt$s'ils ne le sont pas, ne démontez ni le volant ni l'airbag. Faites corriger le centrage par un professionnel formé avant de rouler.$sec_txt$),
    ('conseil-1211-S6-20260301', 'S6', '0c62b605b2c3d4f77fea27bd55defd80', 'dcbb8b869c43c05c17a381629b4ad93c', 2,
     $sec_txt$Vérifiez le branchement du connecteur de l'ensemble commodo-contacteur tournant (airbag) : verrouillage en place, aucun code airbag au tableau de bord.$sec_txt$,
     $sec_txt$Regardez les témoins au tableau de bord. Si un témoin d'airbag ou de direction reste allumé, ne roulez pas et faites contrôler la voiture.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_colonne_de_direction_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1211' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_colonne_de_direction_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_colonne_de_direction_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_colonne_de_direction_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1211' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_colonne_de_direction_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_colonne_de_direction_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1211';
  END LOOP;
END
$sec_colonne_de_direction_lecture_entiere$;
