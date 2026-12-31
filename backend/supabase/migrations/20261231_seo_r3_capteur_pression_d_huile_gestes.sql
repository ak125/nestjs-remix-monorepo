-- =============================================================================
-- Migration : Capteur pression d'huile, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 162, 1 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_capteur_pression_d_huile_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_capteur_pression_d_huile_gestes$
DECLARE
  v_total constant integer := 1;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_capteur_pression_d_huile_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_capteur_pression_d_huile_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-162-S6-1772409969', 'S6', 'f6f4d0bbcaf495429f1898a1add45f32', '16a66d55481d47b5ef51b6a5f378a71c', 1,
     $sec_txt$<li><strong>Observer le voyant de pression d'huile au démarrage</strong> : démarrer le moteur et chronomètrer le temps d'extinction du voyant. Sur un moteur en bon état, le voyant s'éteint en 3 à 8 secondes (temps de montée en pression hydraulique du circuit). Un voyant qui reste allumé plus de 15 secondes indique une pression réelle insuffisante ou un capteur défaillant — couper le moteur immédiatement et investiguer.</li>$sec_txt$,
     $sec_txt$<li><strong>Observer le voyant de pression d'huile au démarrage</strong> : si le voyant de pression d'huile reste allumé après le démarrage ou se rallume, coupez immédiatement le moteur en sécurité. Ne le redémarrez pas avant contrôle.</li>$sec_txt$),
    ('conseil-162-S6-1772409969', 'S6', 'f6f4d0bbcaf495429f1898a1add45f32', '16a66d55481d47b5ef51b6a5f378a71c', 2,
     $sec_txt$<li><strong>Contrôle visuel d'étanchéité après 5 minutes de ralenti moteur chaud</strong> : inspecter le pourtour du capteur avec une lampe torche. Aucune trace d'huile, même en film mince, ne doit être visible. Une micro-goutte à froid qui sèche sans couler peut devenir un filet à chaud sous pression. Resserrer de 1 à 2 N.m supplémentaires si une fuite de joint est constatée.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle visuel d'étanchéité après 5 minutes de ralenti moteur chaud</strong> : regarder le pourtour du capteur à distance, avec une lampe, sans approcher le visage ni les mains. Aucune trace d'huile, même en film mince, ne doit être visible. Une micro-goutte à froid qui sèche sans couler peut devenir un filet à chaud sous pression. En cas de fuite, couper le moteur, le laisser refroidir complètement, puis reprendre le montage au couple du constructeur, avec un joint neuf.</li>$sec_txt$),
    ('conseil-162-S6-1772409969', 'S6', 'f6f4d0bbcaf495429f1898a1add45f32', '16a66d55481d47b5ef51b6a5f378a71c', 3,
     $sec_txt$<li><strong>Test sous charge après montée en température</strong> : effectuer un trajet de 15 à 20 minutes incluant des phases d'accélération modérée. Le voyant ne doit jamais s'allumer en cours de roulage. Sur les véhicules avec affichage de pression d'huile, la pression au ralenti à chaud doit se situer entre 1 et 3 bar selon le moteur — valeurs consultables dans la documentation constructeur.</li>$sec_txt$,
     $sec_txt$<li><strong>Test sous charge après montée en température</strong> : effectuer un trajet de 15 à 20 minutes incluant des phases d'accélération modérée. Le voyant ne doit jamais s'allumer en cours de roulage : s'il s'allume, arrêtez-vous et coupez le moteur en sécurité. Sur les véhicules avec affichage de pression d'huile, la pression au ralenti à chaud doit se situer entre 1 et 3 bar selon le moteur — valeurs consultables dans la documentation constructeur.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_pression_d_huile_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '162' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_capteur_pression_d_huile_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_capteur_pression_d_huile_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_capteur_pression_d_huile_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '162' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_capteur_pression_d_huile_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_capteur_pression_d_huile_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '162';
  END LOOP;
END
$sec_capteur_pression_d_huile_gestes$;
