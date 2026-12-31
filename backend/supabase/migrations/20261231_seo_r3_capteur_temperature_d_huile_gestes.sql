-- =============================================================================
-- Migration : Capteur température d'huile, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 829, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_capteur_temperature_d_huile_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_capteur_temperature_d_huile_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_capteur_temperature_d_huile_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_capteur_temperature_d_huile_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-829-S4_DEPOSE-1772409650', 'S4_DEPOSE', '808ce9fe9195ee12c718286e4f23f988', 'eada1eaec00fa00e8dcdcb8c56fc1584', 1,
     $sec_txt$<li><strong>Couper le contact et attendre le refroidissement complet</strong> : ne jamais intervenir moteur chaud. Attendre au minimum 2 heures après l'arrêt du véhicule. L'huile à 90–110°C sous pression résiduelle peut projeter du lubrifiant bouillant lors de la dépose du capteur, provoquant des brûlures graves. Confirmer le refroidissement en posant la main sur le carter — il doit être tiède, pas chaud.</li>$sec_txt$,
     $sec_txt$<li><strong>Couper le contact et attendre le refroidissement complet</strong> : ne jamais intervenir moteur chaud. Attendre au minimum 2 heures après l'arrêt du véhicule. L'huile à 90–110°C sous pression résiduelle peut projeter du lubrifiant bouillant lors de la dépose du capteur, provoquant des brûlures graves. Ne touchez pas le carter pour vérifier s'il est encore chaud.</li>$sec_txt$),
    ('conseil-829-S6-1772409650', 'S6', 'a3c98c17a08036fe4df6efea6647bb56', '919c7af0462e3149e4ca8943850896c9', 1,
     $sec_txt$<li><strong>Contrôle d'étanchéité au démarrage</strong> : après avoir rebranché la batterie, démarrer le moteur et laisser tourner au ralenti pendant 5 minutes. Inspecter immédiatement la base du capteur avec une lampe torche et un chiffon propre. Toute trace d'huile, même en film mince, autour du filetage indique un joint insuffisamment comprimé ou un couple de serrage insuffisant. Couper le moteur, laisser refroidir 30 minutes, puis re-serrer de 2 à 3 N.m supplémentaires. Si la fuite persiste, déposer et remplacer le joint.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle d'étanchéité au démarrage</strong> : après avoir rebranché la batterie, démarrer le moteur et laisser tourner au ralenti pendant 5 minutes. Regarder la base du capteur à distance, avec une lampe, sans approcher le visage ni les mains. Toute trace d'huile, même en film mince, autour du filetage indique un joint insuffisamment comprimé ou un couple de serrage insuffisant. Couper le moteur, laisser refroidir complètement, puis remplacer le joint et remonter le capteur au couple du constructeur.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_temperature_d_huile_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '829' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_capteur_temperature_d_huile_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_capteur_temperature_d_huile_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_temperature_d_huile_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '829' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_capteur_temperature_d_huile_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_capteur_temperature_d_huile_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '829';
  END LOOP;
END
$sec_capteur_temperature_d_huile_gestes$;
