-- =============================================================================
-- Migration : Faisceau d'allumage, page conseils R3, passages dangereux seulement
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 685, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Passages de même nature que ceux relevés par Codex le 1er janvier 2027 dans les nouveaux textes.
-- RETOUR : 20270101_seo_r3_faisceau_allumage_danger_en_ligne.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_faisceau_allumage_danger_en_ligne$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_faisceau_allumage_danger_en_ligne (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_faisceau_allumage_danger_en_ligne (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-685-S8-1771439247971', 'S8', 'cc78511e71770334205513432bd3fe80', 'ac2721dc10240b7af43c66892671b82b', 1,
     $sec_txt$consommation excessive, arc électrique visible dans le noir moteur tournant.$sec_txt$,
     $sec_txt$consommation excessive. Ne cherchez pas d'arc électrique vous-même et ne touchez pas aux fils moteur tournant.$sec_txt$),
    ('conseil-685-S8-1771439247971', 'S8', 'cc78511e71770334205513432bd3fe80', 'ac2721dc10240b7af43c66892671b82b', 2,
     $sec_txt$Oui, opération simple. Débrancher un par un pour ne pas mélanger l'ordre.$sec_txt$,
     $sec_txt$Seulement si la notice du véhicule le permet. Avant de toucher aux fils, immobilisez la voiture, arrêtez le moteur, coupez le contact et empêchez tout redémarrage selon la notice. Retirez la clé s'il y en a une. Laissez refroidir le moteur et respectez les consignes du constructeur pour isoler la batterie. Remplacez un seul fil à la fois pour conserver l'ordre de branchement.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_faisceau_allumage_danger_en_ligne) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '685' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_faisceau_allumage_danger_en_ligne : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_faisceau_allumage_danger_en_ligne : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_faisceau_allumage_danger_en_ligne LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '685' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_faisceau_allumage_danger_en_ligne WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_faisceau_allumage_danger_en_ligne : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '685' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_faisceau_allumage_danger_en_ligne : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_faisceau_allumage_danger_en_ligne$;
