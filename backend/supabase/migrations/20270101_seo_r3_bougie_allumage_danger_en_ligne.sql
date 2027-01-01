-- =============================================================================
-- Migration : Bougie d'allumage, page conseils R3, passages dangereux seulement
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 686, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Passages de même nature que ceux relevés par Codex le 1er janvier 2027 dans les nouveaux textes.
-- RETOUR : 20270101_seo_r3_bougie_allumage_danger_en_ligne.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bougie_allumage_danger_en_ligne$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bougie_allumage_danger_en_ligne (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bougie_allumage_danger_en_ligne (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-686-S6-20260301', 'S6', '094ae075390c99b2001e754abac6a598', 'f068d3a9c633624c949676126a3d7414', 1,
     $sec_txt$Effacer tout code de raté d'allumage stocké (type P0301 à P0308) et réaliser un essai de 15 km incluant des accélérations franches$sec_txt$,
     $sec_txt$Faites relever les codes avant tout effacement. Ne prenez pas la route pour reproduire un raté. En cas de ratés, de voyant moteur clignotant ou d'odeur d'essence, arrêtez-vous en sécurité, coupez le moteur et interrompez les vérifications. Ne redémarrez pas et faites dépanner la voiture.$sec_txt$),
    ('conseil-686-S6-20260301', 'S6', '094ae075390c99b2001e754abac6a598', 'f068d3a9c633624c949676126a3d7414', 2,
     $sec_txt$Contrôler le démarrage à froid : le moteur doit démarrer en moins de 2 secondes sans rates les premières secondes</li>
  <li>Vérifier l'absence d'odeur d'essence non brûlée à l'échappement moteur chaud</li>$sec_txt$,
     $sec_txt$Ne vous penchez pas sur la sortie d'échappement pour sentir les gaz. Ne faites jamais tourner le moteur dans un garage, même porte ouverte.</li>
  <li>Contrôler le démarrage à froid : le moteur doit démarrer en moins de 2 secondes sans rates les premières secondes</li>$sec_txt$),
    ('459', 'S2', 'fe6c9517851a5cb2c467df5f7cc2ab7a', '99ef24dcb8b02c1e8c4d0192d3611264', 1,
     $sec_txt$risque de dommages au catalyseur → ne pas différer le remplacement$sec_txt$,
     $sec_txt$risque de dommages au catalyseur → arrêtez-vous en sécurité, coupez le moteur et faites contrôler la voiture$sec_txt$),
    ('459', 'S2', 'fe6c9517851a5cb2c467df5f7cc2ab7a', '99ef24dcb8b02c1e8c4d0192d3611264', 2,
     $sec_txt$Odeur d'essence non brûlée à l'échappement</strong> — cylindre qui ne s'allume pas correctement → contrôler aussi la bobine d'allumage du cylindre concerné$sec_txt$,
     $sec_txt$Odeur d'essence non brûlée à l'échappement</strong> → Arrêtez-vous en sécurité et coupez le moteur. Si l'odeur persiste ou si vous suspectez une fuite, ne redémarrez pas. Faites sortir les occupants en sécurité, éloignez-vous du véhicule et de la circulation, puis appelez l'assistance depuis un lieu sûr. Faites contrôler la voiture avant de repartir.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bougie_allumage_danger_en_ligne) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '686' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bougie_allumage_danger_en_ligne : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bougie_allumage_danger_en_ligne : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bougie_allumage_danger_en_ligne LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '686' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bougie_allumage_danger_en_ligne WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bougie_allumage_danger_en_ligne : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '686' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_bougie_allumage_danger_en_ligne : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_bougie_allumage_danger_en_ligne$;
