-- =============================================================================
-- Retour de 20261231_seo_r3_cremailliere_de_direction_gaz.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 286, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_cremailliere_de_direction_gaz_r$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_cremailliere_de_direction_gaz_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_cremailliere_de_direction_gaz_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('220', 'S4_DEPOSE', '1e79d5f838ae0d3255c91d5ef49de87a', '1ab2233e185b57a65efd91c10920492a', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><b>1.</b> Mise en sécurité et préparation : Garer sur surface plane et stable. Serrer le frein de parking. Placer le véhicule sur cric hydraulique puis poser les chandelles aux longerons. Ne jamais travailler sous un véhicule tenu seulement par un cric.<br>$sec_txt$,
     $sec_txt$<b>1.</b> Mise en sécurité et préparation : Garer sur surface plane et stable. Serrer le frein de parking. Placer le véhicule sur cric hydraulique puis poser les chandelles aux longerons. Ne jamais travailler sous un véhicule tenu seulement par un cric.<br>$sec_txt$),
    ('221', 'S4_REPOSE', '9127de0ef6f4502f1e0612b574298f03', 'd4186bbf5929b657ffa59bef7f8e1054', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Avant de remonter la crémaillière de direction, vérifiez que la pièce neuve correspond exactement à celle déposée : longueur hors-tout, type de direction (assistée hydraulique ou électrique), position des fixations sur le berceau. Un écart de quelques millimètres sur la longueur des biellettes compromet le parallélisme des roues.</p>
$sec_txt$,
     $sec_txt$<p>Avant de remonter la crémaillière de direction, vérifiez que la pièce neuve correspond exactement à celle déposée : longueur hors-tout, type de direction (assistée hydraulique ou électrique), position des fixations sur le berceau. Un écart de quelques millimètres sur la longueur des biellettes compromet le parallélisme des roues.</p>
$sec_txt$),
    ('777', 'S5', 'ecf86d582a2efc770c0dd4c7fe0d744e', '3282f8ad38bb582e6a5d6ff25d5c9ef3', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>- Oublier la purge du circuit hydraulique après remplacement : toute poche d'air résiduelle génère des bruits (gémissements), une assistance irrégulière et une usure prématurée de la pompe. Purger en braquant de butée en butée moteur tournant.<br>$sec_txt$,
     $sec_txt$- Oublier la purge du circuit hydraulique après remplacement : toute poche d'air résiduelle génère des bruits (gémissements), une assistance irrégulière et une usure prématurée de la pompe. Purger en braquant de butée en butée moteur tournant.<br>$sec_txt$),
    ('778', 'S6', '93272a17ece87c4b209f419b284e75e7', 'bd5537d80423eec2a0497e36245b6d6a', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><ul>
$sec_txt$,
     $sec_txt$<ul>
$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cremailliere_de_direction_gaz_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '286' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_cremailliere_de_direction_gaz_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_cremailliere_de_direction_gaz_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_cremailliere_de_direction_gaz_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '286' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_cremailliere_de_direction_gaz_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_cremailliere_de_direction_gaz_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '286';
  END LOOP;
END
$sec_cremailliere_de_direction_gaz_r$;
