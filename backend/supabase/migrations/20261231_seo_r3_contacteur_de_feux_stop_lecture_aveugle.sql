-- =============================================================================
-- Migration : Contacteur de feux stop, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 806, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture mal soutenue, bras sous tension, voiture qui roule seule, essai du régulateur sur route, essai rapide des balais.
-- RETOUR : 20261231_seo_r3_contacteur_de_feux_stop_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_contacteur_de_feux_stop_lecture_aveugle$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_contacteur_de_feux_stop_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_contacteur_de_feux_stop_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('475', 'S2', '6f075c7b7f4ffd549a27c40ac18fe729', '7b08a563e41848fd6d68fb125465bb57', 1,
     $sec_txt$<p><b>Ne roulez pas avec des feux stop en panne.</b>$sec_txt$,
     $sec_txt$<p>Si le régulateur, le verrouillage de boîte ou les feux réagissent mal, ne roulez pas et faites contrôler le véhicule en atelier. Ne testez pas le régulateur sur route.</p>
<p><b>Ne roulez pas avec des feux stop en panne.</b>$sec_txt$),
    ('477', 'S4_REPOSE', '4fb193a0ebe817d68e8a3d24e8423f78', 'c4db0d3ef79a159e9393dba7d0e7d6db', 1,
     $sec_txt$Mettez le contact et appuyez plusieurs fois sur la pédale pendant qu'une deuxième personne regarde les feux stop.$sec_txt$,
     $sec_txt$Contrôlez les feux voiture immobilisée, moteur arrêté, sans changer de rapport et sans personne dans la trajectoire. Mettez le contact sans démarrer et appuyez plusieurs fois sur la pédale. Une deuxième personne regarde les feux stop de côté, à distance de la voiture.$sec_txt$),
    ('conseil-806-S6', 'S6', '038dc433f2914c240dd0c6ee6b0560c0', 'ab46d0d741d58245ccb0987eeddbfe9c', 1,
     $sec_txt$<p>Contrôlez tous les feux stop avant de rouler, avec l'aide d'une deuxième personne placée derrière la voiture :</p>$sec_txt$,
     $sec_txt$<p>Contrôlez les feux voiture immobilisée, moteur arrêté, sans changer de rapport et sans personne dans la trajectoire. Éloignez l'observateur avant tout autre contrôle. Une deuxième personne regarde les feux de côté, à distance de la voiture :</p>$sec_txt$),
    ('conseil-806-S6', 'S6', '038dc433f2914c240dd0c6ee6b0560c0', 'ab46d0d741d58245ccb0987eeddbfe9c', 2,
     $sec_txt$<li><b>Boîte automatique</b> : le levier ne sort de P que si vous appuyez sur le frein.</li>$sec_txt$,
     $sec_txt$<li><b>Boîte automatique</b> : ne changez pas de rapport pendant ce contrôle. Faites vérifier le verrouillage du levier en atelier.</li>$sec_txt$),
    ('conseil-806-S6', 'S6', '038dc433f2914c240dd0c6ee6b0560c0', 'ab46d0d741d58245ccb0987eeddbfe9c', 3,
     $sec_txt$<li><b>Régulateur de vitesse</b> : une fois les feux contrôlés, essayez-le sur une route dégagée. Il doit se couper dès que vous touchez la pédale de frein. Sinon, ne l'utilisez plus et faites contrôler le contacteur.</li>$sec_txt$,
     $sec_txt$<li><b>Régulateur de vitesse</b> : ne testez pas le régulateur sur route.</li>$sec_txt$),
    ('conseil-806-S6', 'S6', '038dc433f2914c240dd0c6ee6b0560c0', 'ab46d0d741d58245ccb0987eeddbfe9c', 4,
     $sec_txt$<p>Si un feu manque ou reste allumé, ne prenez pas la route.</p>$sec_txt$,
     $sec_txt$<p>Si un feu manque ou reste allumé, ne prenez pas la route. Si le régulateur, le verrouillage de boîte ou les feux réagissent mal, ne roulez pas et faites contrôler le véhicule en atelier.</p>$sec_txt$),
    ('conseil-806-S8-1771509130323', 'S8', '14298f0541b9fde0ba0476fa79b1edde', 'fdc3c0dc00e328b8d4d910be9df15fff', 1,
     $sec_txt$contrôlez les feux stop de l'extérieur, avec l'aide d'une deuxième personne.$sec_txt$,
     $sec_txt$contrôlez les feux voiture immobilisée, moteur arrêté, sans changer de rapport et sans personne dans la trajectoire. Une deuxième personne peut les regarder de côté, à distance.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_contacteur_de_feux_stop_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '806' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_contacteur_de_feux_stop_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_contacteur_de_feux_stop_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_contacteur_de_feux_stop_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '806' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_contacteur_de_feux_stop_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_contacteur_de_feux_stop_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '806';
  END LOOP;
END
$sec_contacteur_de_feux_stop_lecture_aveugle$;
