-- =============================================================================
-- Migration : Joint carter de distribution, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 568, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_joint_carter_de_distribution_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_joint_carter_de_distribution_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_joint_carter_de_distribution_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_joint_carter_de_distribution_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-568-S6', 'S6', 'bd23b8b3d6ec1197630c772f6025e7c8', 'd2cfb1910144121b6597895b4f069fc9', 1,
     $sec_txt$<li><strong>Premier démarrage et inspection immédiate</strong> : démarrer le moteur et laisser tourner 2-3 minutes à l'arrêt. Inspecter immédiatement autour du carter pour détecter toute fuite ou suintement. Arrêter le moteur si une fuite est constatée.</li>$sec_txt$,
     $sec_txt$<li><strong>Premier démarrage et inspection immédiate</strong> : démarrer le moteur et laisser tourner 2-3 minutes à l'arrêt. Regarder à distance, sans approcher les mains, si une fuite apparaît autour du carter. Arrêter le moteur si une fuite est constatée.</li>$sec_txt$),
    ('conseil-568-S6', 'S6', 'bd23b8b3d6ec1197630c772f6025e7c8', 'd2cfb1910144121b6597895b4f069fc9', 2,
     $sec_txt$<li><strong>Contrôle après 5 minutes de fonctionnement</strong> : couper le moteur après 5 minutes, inspecter sous le véhicule et autour du carter. Vérifier le niveau d'huile — une perte rapide indiquerait une fuite importante non détectée.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle après 5 minutes de fonctionnement</strong> : coupez le moteur, empêchez tout redémarrage, immobilisez la voiture et laissez refroidir. Regardez depuis le côté sans vous glisser dessous. Si l'accès par-dessous est nécessaire, confiez le contrôle à un atelier équipé de moyens de levage et de maintien adaptés. Vérifier le niveau d'huile — une perte rapide indiquerait une fuite importante non détectée.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_carter_de_distribution_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '568' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_joint_carter_de_distribution_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_joint_carter_de_distribution_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_joint_carter_de_distribution_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '568' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_joint_carter_de_distribution_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_joint_carter_de_distribution_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '568';
  END LOOP;
END
$sec_joint_carter_de_distribution_gestes$;
