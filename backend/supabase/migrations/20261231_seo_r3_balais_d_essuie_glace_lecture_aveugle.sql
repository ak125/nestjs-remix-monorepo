-- =============================================================================
-- Migration : Balais d'essuie-glace, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 298, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture mal soutenue, bras sous tension, voiture qui roule seule, essai du régulateur sur route, essai rapide des balais.
-- RETOUR : 20261231_seo_r3_balais_d_essuie_glace_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_balais_d_essuie_glace_lecture_aveugle$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_balais_d_essuie_glace_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_balais_d_essuie_glace_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('231', 'S2', '4e03a6f3065a83d6c7e04de4eb064af7', '7dd6e68817979937a4d1de93366cca8b', 1,
     $sec_txt$Voici les signaux qui indiquent un remplacement nécessaire.</p>$sec_txt$,
     $sec_txt$Voici les signaux qui indiquent un remplacement nécessaire.</p>
<p><strong>Sécurité :</strong> Si vous ne voyez plus suffisamment la route, ralentissez et arrêtez-vous en sécurité. Avant de toucher les balais, immobilisez la voiture, désactivez le balayage automatique et suivez la notice pour la position d'entretien et la mise à l'arrêt. Retenez le bras et inspectez la lame visuellement.</p>$sec_txt$),
    ('231', 'S2', '4e03a6f3065a83d6c7e04de4eb064af7', '7dd6e68817979937a4d1de93366cca8b', 2,
     $sec_txt$passer le doigt sur le bord de la raclette sur toute sa longueur ; la moindre$sec_txt$,
     $sec_txt$inspecter visuellement le bord de la raclette sur toute sa longueur, à l'arrêt ; la moindre$sec_txt$),
    ('231', 'S2', '4e03a6f3065a83d6c7e04de4eb064af7', '7dd6e68817979937a4d1de93366cca8b', 3,
     $sec_txt$lever le bras et observer si le balai reprend sa forme ; un balai$sec_txt$,
     $sec_txt$à l'arrêt, retenir le bras et inspecter la lame visuellement ; un balai$sec_txt$),
    ('231', 'S2', '4e03a6f3065a83d6c7e04de4eb064af7', '7dd6e68817979937a4d1de93366cca8b', 4,
     $sec_txt$Action : en cas de doute, opter$sec_txt$,
     $sec_txt$Action : si vous ne voyez plus suffisamment la route, ralentissez et arrêtez-vous en sécurité. Au remplacement, opter$sec_txt$),
    ('conseil-298-S2_DIAG-20260301', 'S2_DIAG', '27e0346e40986204944d817c23c57272', '1709f891c5e471525126b05bde02478c', 1,
     $sec_txt$Usure du caoutchouc par UV et gel (70%) — la raclette se fissure et perd son élasticité</td><td>Passer le doigt sur le caoutchouc : fissures, durcissement, décollement ?</td></tr><tr><td>Zones$sec_txt$,
     $sec_txt$Usure du caoutchouc par UV et gel (70%) — la raclette se fissure et perd son élasticité</td><td>Avant de toucher les balais, immobilisez la voiture, désactivez le balayage automatique et suivez la notice pour la position d'entretien et la mise à l'arrêt. Retenez le bras et inspectez la lame visuellement. Fissures, durcissement, décollement ?</td></tr><tr><td>Zones$sec_txt$),
    ('conseil-298-S2_DIAG-20260301', 'S2_DIAG', '27e0346e40986204944d817c23c57272', '1709f891c5e471525126b05bde02478c', 2,
     $sec_txt$Essuyage sur pare-brise mouillé : traces$sec_txt$,
     $sec_txt$Mains et outils écartés, testez uniquement à l'arrêt sur pare-brise mouillé : traces$sec_txt$),
    ('conseil-298-S2_DIAG-20260301', 'S2_DIAG', '27e0346e40986204944d817c23c57272', '1709f891c5e471525126b05bde02478c', 3,
     $sec_txt$Lever le balai et le relâcher : revient-il bien en position contre le pare-brise ?$sec_txt$,
     $sec_txt$À l'arrêt, retenez le bras et raccompagnez-le sur le verre, sans le relâcher : le balai touche-t-il le pare-brise sur toute sa longueur ?$sec_txt$),
    ('conseil-298-S2_DIAG-20260301', 'S2_DIAG', '27e0346e40986204944d817c23c57272', '1709f891c5e471525126b05bde02478c', 4,
     $sec_txt$Vérifier visuellement l'état$sec_txt$,
     $sec_txt$À l'arrêt, inspecter visuellement l'état$sec_txt$),
    ('conseil-298-S2_DIAG-20260301', 'S2_DIAG', '27e0346e40986204944d817c23c57272', '1709f891c5e471525126b05bde02478c', 5,
     $sec_txt$Passer le doigt sur le caoutchouc : fissures, durcissement, décollement ?</td></tr></tbody>$sec_txt$,
     $sec_txt$À l'arrêt, inspecter la lame visuellement : fissures, durcissement, décollement ?</td></tr></tbody>$sec_txt$),
    ('233', 'S4_REPOSE', '4dbe8f0d7f7fbdebb49a607694b20b21', '51f75627a7177a842780e7773c133f1c', 1,
     $sec_txt$- Vérifiez que les <b>balais d'essuie-glace neufs</b>$sec_txt$,
     $sec_txt$- Avant de toucher les balais, immobilisez la voiture, désactivez le balayage automatique et suivez la notice pour la position d'entretien et la mise à l'arrêt. Retenez le bras et inspectez la lame visuellement.<br>- Vérifiez que les <b>balais d'essuie-glace neufs</b>$sec_txt$),
    ('233', 'S4_REPOSE', '4dbe8f0d7f7fbdebb49a607694b20b21', '51f75627a7177a842780e7773c133f1c', 2,
     $sec_txt$- Contrôlez le bon <b>fonctionnement du <a href="/pieces/moteur-d-essuie-glace">moteur d'essuie-glace #LinkGamme_295#</a></b> et le remplacer si nécessaire.<br>- Mettre en place$sec_txt$,
     $sec_txt$- Mettre en place$sec_txt$),
    ('233', 'S4_REPOSE', '4dbe8f0d7f7fbdebb49a607694b20b21', '51f75627a7177a842780e7773c133f1c', 3,
     $sec_txt$- Rabattre le <b>bras de l'essuie-glace</b> sur le pare-brise.<br>- Vérifiez le bon fonctionnement des <b>balais d'essuie-glace</b>.
$sec_txt$,
     $sec_txt$- Vérifiez le verrouillage de chaque balai avant de raccompagner les bras sur le verre.<br>- Mains et outils écartés, testez uniquement à l'arrêt sur pare-brise mouillé. Si la visibilité reste insuffisante, ne repartez pas.<br>- Si les balais ne bougent pas normalement, faites contrôler le <b><a href="/pieces/moteur-d-essuie-glace">moteur d'essuie-glace #LinkGamme_295#</a></b>.
$sec_txt$),
    ('conseil-298-S6-v4', 'S6', '647b23c55d933ce5da991d50a608b64e', '63ac33b8fe976510c9da6ca872e566cf', 1,
     $sec_txt$les balais s'évaluent en fonctionnement réel sur le pare-brise humide — pas à l'œil.</p>

<ul>
$sec_txt$,
     $sec_txt$les balais s'évaluent en fonctionnement, à l'arrêt, sur le pare-brise mouillé.</p>

<ul>
<li><strong>Avant tout essai</strong> : Avant de toucher les balais, immobilisez la voiture, désactivez le balayage automatique et suivez la notice pour la position d'entretien et la mise à l'arrêt. Vérifiez le verrouillage de chaque balai avant de raccompagner les bras sur le verre.</li>
$sec_txt$),
    ('conseil-298-S6-v4', 'S6', '647b23c55d933ce5da991d50a608b64e', '63ac33b8fe976510c9da6ca872e566cf', 2,
     $sec_txt$Mouiller le pare-brise avec le lave-glace et activer les essuie-glaces en vitesse normale.$sec_txt$,
     $sec_txt$Mains et outils écartés, testez uniquement à l'arrêt sur pare-brise mouillé. Si la visibilité reste insuffisante, ne repartez pas. Mouillez le pare-brise avec le lave-glace et activez les essuie-glaces en vitesse normale.$sec_txt$),
    ('conseil-298-S6-v4', 'S6', '647b23c55d933ce5da991d50a608b64e', '63ac33b8fe976510c9da6ca872e566cf', 3,
     $sec_txt$Vérifier manuellement que chaque balai est correctement clipsé$sec_txt$,
     $sec_txt$À l'arrêt, essuie-glaces coupés, vérifier que chaque balai est correctement clipsé$sec_txt$),
    ('conseil-298-S6-v4', 'S6', '647b23c55d933ce5da991d50a608b64e', '63ac33b8fe976510c9da6ca872e566cf', 4,
     $sec_txt$<li><strong>Test à haute vitesse (si possible)</strong> : À 80-100 km/h, les balais doivent rester plaqués contre le pare-brise sans se soulever. Un balai qui se décolle$sec_txt$,
     $sec_txt$<li><strong>Balais qui se soulèvent en roulant</strong> : Si vous ne voyez plus suffisamment la route, ralentissez et arrêtez-vous en sécurité. N'accélérez pas pour essayer les balais. Un balai qui se décolle$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_balais_d_essuie_glace_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '298' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_balais_d_essuie_glace_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_balais_d_essuie_glace_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_balais_d_essuie_glace_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '298' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_balais_d_essuie_glace_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_balais_d_essuie_glace_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '298';
  END LOOP;
END
$sec_balais_d_essuie_glace_lecture_aveugle$;
