-- =============================================================================
-- Migration : Bague d'étanchéité cardan, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 624, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_bague_d_etancheite_cardan_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bague_d_etancheite_cardan_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bague_d_etancheite_cardan_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bague_d_etancheite_cardan_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-624-S4_REPOSE', 'S4_REPOSE', 'b9bcc7263ce962767b154305dbeb1369', '020f106d6b759e4f02d862876988beac', 1,
     $sec_txt$  <li><strong>Test de non-fuite :</strong> démarrez et laissez tourner 10 minutes. Effectuez plusieurs cycles de braquage complet gauche-droite pour solliciter le joint dans ses conditions d'usage. Inspectez ensuite la zone de la bague — aucune trace d'huile fraîche ne doit être visible.</li>$sec_txt$,
     $sec_txt$  <li><strong>Test de non-fuite :</strong> démarrez et laissez tourner 10 minutes. Effectuez plusieurs cycles de braquage complet gauche-droite pour solliciter le joint dans ses conditions d'usage. Coupez le moteur, empêchez tout redémarrage, immobilisez la voiture et laissez refroidir. Regardez depuis le côté sans vous glisser dessous. Si l'accès par-dessous est nécessaire, confiez le contrôle à un atelier équipé de moyens de levage et de maintien adaptés. Aucune trace d'huile fraîche ne doit être visible.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bague_d_etancheite_cardan_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '624' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bague_d_etancheite_cardan_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bague_d_etancheite_cardan_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bague_d_etancheite_cardan_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '624' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bague_d_etancheite_cardan_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bague_d_etancheite_cardan_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '624';
  END LOOP;
END
$sec_bague_d_etancheite_cardan_gestes$;
