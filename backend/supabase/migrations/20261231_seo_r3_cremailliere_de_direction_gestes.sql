-- =============================================================================
-- Migration : Crémaillière de direction, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 286, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_cremailliere_de_direction_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_cremailliere_de_direction_gestes$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_cremailliere_de_direction_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_cremailliere_de_direction_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('220', 'S4_DEPOSE', '1e79d5f838ae0d3255c91d5ef49de87a', '4eab9df72e6acfd6ff0c9ac09cffd106', 1,
     $sec_txt$<b>3.</b> Déconnexion hydraulique (uniquement direction hydraulique) : Démonter les raccords hydrauliques (tuyaux aller et retour de la pompe). Récupérer l'intégralité du liquide de direction dans un bac propre. Boucher immédiatement les raccords. Vérifier le liquide récupéré sur un chiffon blanc — si des particules métalliques sont visibles, la pompe d'assistance doit être remplacée<br>$sec_txt$,
     $sec_txt$<b>3.</b> Déconnexion hydraulique (uniquement direction hydraulique) : Faites mettre le circuit en sécurité et vérifier l'absence de pression selon la procédure du constructeur avant d'ouvrir un raccord. Le temps écoulé ou l'arrêt du moteur ne suffisent pas. Démonter ensuite les raccords hydrauliques (tuyaux aller et retour de la pompe). Récupérer l'intégralité du liquide de direction dans un bac propre. Boucher immédiatement les raccords. Vérifier le liquide récupéré sur un chiffon blanc — si des particules métalliques sont visibles, la pompe d'assistance doit être remplacée<br>$sec_txt$),
    ('220', 'S4_DEPOSE', '1e79d5f838ae0d3255c91d5ef49de87a', '4eab9df72e6acfd6ff0c9ac09cffd106', 2,
     $sec_txt$<b>7.</b> Purge du circuit hydraulique (direction hydraulique) : Remplir le réservoir de liquide de direction. Démarrer le moteur. Braquer de butée gauche à butée droite lentement et à plusieurs reprises (environ 5 à 10 allers-retours). Recompléter le niveau.<br>$sec_txt$,
     $sec_txt$<b>7.</b> Purge du circuit hydraulique (direction hydraulique) : Faites réaliser la purge de la direction selon la procédure du véhicule, avec les appuis prévus. Personne ne doit se trouver sous la voiture ni près des roues pendant qu'on braque.<br>$sec_txt$),
    ('221', 'S4_REPOSE', '9127de0ef6f4502f1e0612b574298f03', 'b5721826c3ec3e63bd2302a86f637075', 1,
     $sec_txt$  <li>Faites le niveau d'<b>huile de direction assistée hydraulique</b> : remplissez le réservoir, braquez à fond plusieurs fois de gauche à droite pour purger l'air, contrôlez le niveau à froid et répétez jusqu'à stabilisation.</li>$sec_txt$,
     $sec_txt$  <li>Faites le niveau d'<b>huile de direction assistée hydraulique</b> : remplissez le réservoir, puis faites réaliser la purge selon la procédure du véhicule, avec les appuis prévus. Contrôlez ensuite le niveau comme la notice le demande.</li>$sec_txt$),
    ('221', 'S4_REPOSE', '9127de0ef6f4502f1e0612b574298f03', 'b5721826c3ec3e63bd2302a86f637075', 2,
     $sec_txt$  <li>Vérifiez l'absence de fuite autour des raccords de la crémaillière et sur les soufflets à la mise en marche du moteur.</li>$sec_txt$,
     $sec_txt$  <li>Regardez l'absence de fuite autour des raccords de la crémaillière et sur les soufflets, moteur arrêté. Si la crémaillère n'est pas visible depuis une position sûre, confiez la recherche de fuite à un atelier.</li>$sec_txt$),
    ('777', 'S5', 'ecf86d582a2efc770c0dd4c7fe0d744e', 'a6f3b2831fa006ac03a36c7bb702d555', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>- Oublier la purge du circuit hydraulique après remplacement : toute poche d'air résiduelle génère des bruits (gémissements), une assistance irrégulière et une usure prématurée de la pompe. Purger en braquant de butée en butée moteur tournant.<br>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>- Oublier la purge du circuit hydraulique après remplacement : toute poche d'air résiduelle génère des bruits (gémissements), une assistance irrégulière et une usure prématurée de la pompe. Faites réaliser la purge selon la procédure du véhicule, avec les appuis prévus et sans personne sous la voiture.<br>$sec_txt$),
    ('778', 'S6', '93272a17ece87c4b209f419b284e75e7', '8f560ee30c377e15dcc1035c4fa95a19', 1,
     $sec_txt$  <li><strong>Purge complète du circuit hydraulique</strong> — Braquer de butée en butée 5 à 10 fois, moteur tournant au ralenti, en maintenant le réservoir rempli en permanence. Une pompe tournant à sec s'abîme immédiatement : surveiller le niveau à chaque série d'allers-retours.</li>$sec_txt$,
     $sec_txt$  <li><strong>Purge complète du circuit hydraulique</strong> — Faites réaliser la purge selon la procédure du véhicule, avec les appuis prévus et sans personne sous la voiture. Le réservoir doit rester rempli en permanence. Une pompe tournant à sec s'abîme immédiatement : surveiller le niveau pendant toute la purge.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cremailliere_de_direction_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '286' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_cremailliere_de_direction_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_cremailliere_de_direction_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cremailliere_de_direction_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '286' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_cremailliere_de_direction_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_cremailliere_de_direction_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '286';
  END LOOP;
END
$sec_cremailliere_de_direction_gestes$;
