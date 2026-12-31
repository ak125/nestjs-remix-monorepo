-- =============================================================================
-- Migration : Bras de suspension, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 273, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture mal soutenue, bras sous tension, voiture qui roule seule, essai du régulateur sur route, essai rapide des balais.
-- RETOUR : 20261231_seo_r3_bras_de_suspension_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bras_de_suspension_lecture_aveugle$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bras_de_suspension_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bras_de_suspension_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('196', 'S4_DEPOSE', '177489c4ac4448235a89ded68a80de56', 'bedf08fe9643db6f0f1b88013fe412e1', 1,
     $sec_txt$<strong>Levez et calez le véhicule</strong> sur chandelles robustes aux points de levage prévus.$sec_txt$,
     $sec_txt$<strong>Levez et calez le véhicule</strong>. Sur un sol dur et horizontal, immobilisez la voiture et calez les roues qui restent au sol. Après levage, posez la voiture sur les chandelles aux points prescrits et vérifiez sa stabilité avant de retirer la roue. Ne secouez jamais une voiture tenue par un cric.$sec_txt$),
    ('196', 'S4_DEPOSE', '177489c4ac4448235a89ded68a80de56', 'bedf08fe9643db6f0f1b88013fe412e1', 2,
     $sec_txt$<li><strong>Déposez la biellette$sec_txt$,
     $sec_txt$<li><strong>Avant de séparer une pièce</strong> : Selon le montage, le bras peut encore être sous tension, même roue levée. Avant de desserrer une fixation, faites identifier et maîtriser ces efforts avec la méthode et l'outillage du constructeur. Sans cette garantie, ne désaccouplez rien et confiez le véhicule à un atelier.</li>
<li><strong>Déposez la biellette$sec_txt$),
    ('196', 'S4_DEPOSE', '177489c4ac4448235a89ded68a80de56', 'bedf08fe9643db6f0f1b88013fe412e1', 3,
     $sec_txt$appliquer du pénétrant, utiliser un long bras de levier ou une clé à chocs. Ne pas forcer à froid sur un bras aluminium.$sec_txt$,
     $sec_txt$appliquer du pénétrant. Si la fixation résiste, arrêtez-vous. N'utilisez ni flamme ni chauffe improvisée.$sec_txt$),
    ('196', 'S4_DEPOSE', '177489c4ac4448235a89ded68a80de56', 'bedf08fe9643db6f0f1b88013fe412e1', 4,
     $sec_txt$<li><strong>Dégagez le bras</strong> en le faisant pivoter vers le bas. Si le bras résiste, vérifier qu'aucun flexible de frein ou câble de capteur ABS n'est encore accroché.</li>$sec_txt$,
     $sec_txt$<li><strong>Dégagez le bras</strong> : vérifiez d'abord qu'aucun flexible de frein ou câble de capteur ABS n'y est encore attaché, puis faites pivoter le bras vers le bas.</li>$sec_txt$),
    ('197', 'S4_REPOSE', 'c08a0a9da045be423d92101915c9d226', 'b5d45fe08f7c5096558a9be42c997dec', 1,
     $sec_txt$- Vérifiez que le <b>bras de suspension</b> neuf$sec_txt$,
     $sec_txt$- Consultez les prescriptions avant le montage. Respectez les remplacements de vis et d'écrous, le verrouillage, les couples et les angles prescrits. Si une donnée manque, arrêtez le montage.<br>- Vérifiez que le <b>bras de suspension</b> neuf$sec_txt$),
    ('197', 'S4_REPOSE', 'c08a0a9da045be423d92101915c9d226', 'b5d45fe08f7c5096558a9be42c997dec', 2,
     $sec_txt$- Graissez les fixations du <b>bras&nbsp;de suspension</b>.<br>$sec_txt$,
     $sec_txt$- Ne lubrifiez une fixation que si le constructeur le demande.<br>$sec_txt$),
    ('197', 'S4_REPOSE', 'c08a0a9da045be423d92101915c9d226', 'b5d45fe08f7c5096558a9be42c997dec', 3,
     $sec_txt$- Serrez les fixations du <b>bras de suspension</b> au châssis.<br>$sec_txt$,
     $sec_txt$- Posez les fixations du <b>bras de suspension</b> au châssis, sans faire le serrage final des silentblocs.<br>$sec_txt$),
    ('197', 'S4_REPOSE', 'c08a0a9da045be423d92101915c9d226', 'b5d45fe08f7c5096558a9be42c997dec', 4,
     $sec_txt$- Redescendre le véhicule.<br>$sec_txt$,
     $sec_txt$- Redescendre le véhicule.<br>- Pour les silentblocs concernés, faites le serrage final à la hauteur de fonctionnement prescrite, véhicule maintenu en sécurité. Respectez les couples et angles prévus.<br>$sec_txt$),
    ('197', 'S4_REPOSE', 'c08a0a9da045be423d92101915c9d226', 'b5d45fe08f7c5096558a9be42c997dec', 5,
     $sec_txt$- Contrôlez les valeurs de réglage de géométrie du véhicule et les réglées si nécessaire.<br>- Faire un essai routier pour contrôler l'état du <b>système de suspension</b>.&nbsp;$sec_txt$,
     $sec_txt$- Faites contrôler à l'arrêt les fixations, la liberté de mouvement, les flexibles et la géométrie avant toute circulation. En cas de jeu, de bruit ou de doute, ne roulez pas. Confiez l'essai à un professionnel dans un espace adapté.$sec_txt$),
    ('197', 'S4_REPOSE', 'c08a0a9da045be423d92101915c9d226', 'b5d45fe08f7c5096558a9be42c997dec', 6,
     $sec_txt$✅ Après remontage, vérifiez les spécifications$sec_txt$,
     $sec_txt$✅ Avant le montage, vérifiez les spécifications$sec_txt$),
    ('6f89f0be-1856-492a-8e2f-98a4267be8b3', 'S6', 'a92655ce49422a7aab8198836227ec4d', '40484bf3ad5f5939bc938c237b891e9e', 1,
     $sec_txt$<h4>Test routier progressif</h4><ul><li>Rouler à 30 km/h sur route plane : direction stable, pas de tirage latéral</li><li>Passer sur un ralentisseur : absence de cognement métallique provenant du train roulant</li><li>Accélérer à 80 km/h : pas de vibration dans le volant ni de shimmy (oscillation des roues)</li><li>Freiner fermement : le véhicule doit rester en ligne sans déport</li></ul>$sec_txt$,
     $sec_txt$<h4>Avant de rouler</h4><p>Faites contrôler à l'arrêt les fixations, la liberté de mouvement, les flexibles et la géométrie avant toute circulation. En cas de jeu, de bruit ou de doute, ne roulez pas. Confiez l'essai à un professionnel dans un espace adapté.</p>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bras_de_suspension_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '273' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bras_de_suspension_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bras_de_suspension_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bras_de_suspension_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '273' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bras_de_suspension_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bras_de_suspension_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '273';
  END LOOP;
END
$sec_bras_de_suspension_lecture_aveugle$;
