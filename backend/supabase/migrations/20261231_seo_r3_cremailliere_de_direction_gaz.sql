-- =============================================================================
-- Migration : Crémaillière de direction, page conseils R3, gaz d'échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 286, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces parties font tourner le moteur sans mise en garde sur les gaz d'échappement.
-- RETOUR : 20261231_seo_r3_cremailliere_de_direction_gaz.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_cremailliere_de_direction_gaz$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_cremailliere_de_direction_gaz (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_cremailliere_de_direction_gaz (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('220', 'S4_DEPOSE', '1ab2233e185b57a65efd91c10920492a', '1e79d5f838ae0d3255c91d5ef49de87a', 1,
     $sec_txt$<b>1.</b> Mise en sécurité et préparation : Garer sur surface plane et stable. Serrer le frein de parking. Placer le véhicule sur cric hydraulique puis poser les chandelles aux longerons. Ne jamais travailler sous un véhicule tenu seulement par un cric.<br>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><b>1.</b> Mise en sécurité et préparation : Garer sur surface plane et stable. Serrer le frein de parking. Placer le véhicule sur cric hydraulique puis poser les chandelles aux longerons. Ne jamais travailler sous un véhicule tenu seulement par un cric.<br>$sec_txt$),
    ('221', 'S4_REPOSE', 'd4186bbf5929b657ffa59bef7f8e1054', '9127de0ef6f4502f1e0612b574298f03', 1,
     $sec_txt$<p>Avant de remonter la crémaillière de direction, vérifiez que la pièce neuve correspond exactement à celle déposée : longueur hors-tout, type de direction (assistée hydraulique ou électrique), position des fixations sur le berceau. Un écart de quelques millimètres sur la longueur des biellettes compromet le parallélisme des roues.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Avant de remonter la crémaillière de direction, vérifiez que la pièce neuve correspond exactement à celle déposée : longueur hors-tout, type de direction (assistée hydraulique ou électrique), position des fixations sur le berceau. Un écart de quelques millimètres sur la longueur des biellettes compromet le parallélisme des roues.</p>
$sec_txt$),
    ('777', 'S5', '6514e70e30be2535835da6ef378a2a0d', 'ecf86d582a2efc770c0dd4c7fe0d744e', 1,
     $sec_txt$- Oublier la purge du circuit hydraulique après remplacement : toute poche d'air résiduelle génère des bruits (gémissements), une assistance irrégulière et une usure prématurée de la pompe. Purger en braquant de butée en butée moteur tournant.<br>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>- Oublier la purge du circuit hydraulique après remplacement : toute poche d'air résiduelle génère des bruits (gémissements), une assistance irrégulière et une usure prématurée de la pompe. Purger en braquant de butée en butée moteur tournant.<br>$sec_txt$),
    ('777', 'S5', '6514e70e30be2535835da6ef378a2a0d', 'ecf86d582a2efc770c0dd4c7fe0d744e', 2,
     $sec_txt$- Forcer sur les rotules avec un marteau : utiliser un marteau pour déposer les rotules endommage le filetage et le cône. Toujours utiliser un extracteur de rotule (chasse-rotule) adapté.<br>$sec_txt$,
     $sec_txt$- Forcer sur les rotules avec un marteau : utiliser un marteau pour déposer les rotules abîme le filetage et le cône. Toujours utiliser un extracteur de rotule (chasse-rotule) adapté.<br>$sec_txt$),
    ('777', 'S5', '6514e70e30be2535835da6ef378a2a0d', 'ecf86d582a2efc770c0dd4c7fe0d744e', 3,
     $sec_txt$- Laisser tourner la pompe à sec lors de la purge : maintenir le niveau de liquide dans le réservoir en permanence pendant toute la procédure. Une pompe tournant à sec s'endommage immédiatement<br>$sec_txt$,
     $sec_txt$- Laisser tourner la pompe à sec lors de la purge : maintenir le niveau de liquide dans le réservoir en permanence pendant toute la procédure. Une pompe tournant à sec s'abîme immédiatement<br>$sec_txt$),
    ('777', 'S5', '6514e70e30be2535835da6ef378a2a0d', 'ecf86d582a2efc770c0dd4c7fe0d744e', 4,
     $sec_txt$<li>ne pas verifier les flexibles de servo-direction avant montage : la deterioration interne libere des particules de caoutchouc dans la cremaillere et le bloc de soupapes — cause n1 de panne des cremail</li>$sec_txt$,
     $sec_txt$<li>ne pas vérifier les flexibles de servo-direction avant montage : la deterioration interne libere des particules de caoutchouc dans la cremaillere et le bloc de soupapes — cause n1 de panne des cremail</li>$sec_txt$),
    ('777', 'S5', '6514e70e30be2535835da6ef378a2a0d', 'ecf86d582a2efc770c0dd4c7fe0d744e', 5,
     $sec_txt$<li>laisser tourner la pompe a sec lors de la purge l endommage immediatement — maintenir le niveau de liquide en permanence (BT-110 Da Silva)</li>$sec_txt$,
     $sec_txt$<li>laisser tourner la pompe a sec lors de la purge l'abîme immédiatement — maintenir le niveau de liquide en permanence (BT-110 Da Silva)</li>$sec_txt$),
    ('777', 'S5', '6514e70e30be2535835da6ef378a2a0d', 'ecf86d582a2efc770c0dd4c7fe0d744e', 6,
     $sec_txt$<li>ne pas remplacer la paire de flexibles : si un flexible est rigide, dur ou spongieux, l autre est certainement deteriore — toujours remplacer les deux (BT-110 Da Silva)</li>$sec_txt$,
     $sec_txt$<li>ne pas remplacer la paire de flexibles : si un flexible est rigide, dur ou spongieux, l autre est certainement détérioré — toujours remplacer les deux (BT-110 Da Silva)</li>$sec_txt$),
    ('778', 'S6', 'babe5a3cce6b11b4dd43a15bcb6073ac', '93272a17ece87c4b209f419b284e75e7', 1,
     $sec_txt$<ul>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><ul>
$sec_txt$),
    ('778', 'S6', 'babe5a3cce6b11b4dd43a15bcb6073ac', '93272a17ece87c4b209f419b284e75e7', 2,
     $sec_txt$  <li><strong>Purge complète du circuit hydraulique</strong> — Braquer de butée en butée 5 à 10 fois, moteur tournant au ralenti, en maintenant le réservoir rempli en permanence. Une pompe tournant à sec s'endommage immédiatement : surveiller le niveau à chaque série d'allers-retours.</li>$sec_txt$,
     $sec_txt$  <li><strong>Purge complète du circuit hydraulique</strong> — Braquer de butée en butée 5 à 10 fois, moteur tournant au ralenti, en maintenant le réservoir rempli en permanence. Une pompe tournant à sec s'abîme immédiatement : surveiller le niveau à chaque série d'allers-retours.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cremailliere_de_direction_gaz) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '286' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_cremailliere_de_direction_gaz : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_cremailliere_de_direction_gaz : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cremailliere_de_direction_gaz LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '286' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_cremailliere_de_direction_gaz WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_cremailliere_de_direction_gaz : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '286';
  END LOOP;
END
$sec_cremailliere_de_direction_gaz$;
