-- =============================================================================
-- Migration : Rotule de suspension, page conseils R3, consignes dangereuses signalées par la lecture à l'aveugle
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 2462, 6 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture mal soutenue, bras sous tension, voiture qui roule seule, essai du régulateur sur route, essai rapide des balais.
-- RETOUR : 20261231_seo_r3_rotule_de_suspension_lecture_aveugle.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_rotule_de_suspension_lecture_aveugle$
DECLARE
  v_total constant integer := 6;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_rotule_de_suspension_lecture_aveugle (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_rotule_de_suspension_lecture_aveugle (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-2462-S2', 'S2', '6981f11ed1de25f6322bead371597523', 'f796e74971d38ebc84a24164bf785157', 1,
     $sec_txt$<li>Jeu visible en soulevant la roue à la main — test classique : levier sous la roue, mouvement vertical anormal</li>$sec_txt$,
     $sec_txt$<li>Jeu dans la suspension : faites contrôler le jeu en atelier selon la méthode prévue pour ce train roulant.</li>$sec_txt$),
    ('conseil-2462-S4_DEPOSE', 'S4_DEPOSE', '7d04806125558b3b369c80e0d27c9069', '6734e001e46a56c8c5772b748f4540ec', 1,
     $sec_txt$<b>1.</b> Lever le véhicule, déposer la roue, sécuriser sur chandelles.<br>$sec_txt$,
     $sec_txt$<b>1.</b> Sur un sol dur et horizontal, immobilisez la voiture et calez les roues qui restent au sol. Après levage, posez la voiture sur les chandelles aux points prescrits et vérifiez sa stabilité avant de retirer la roue. Ne secouez jamais une voiture tenue par un cric.<br><b>Avant de séparer une pièce :</b> Selon le montage, le bras peut encore être sous tension, même roue levée. Avant de desserrer une fixation, faites identifier et maîtriser ces efforts avec la méthode et l'outillage du constructeur. Sans cette garantie, ne désaccouplez rien et confiez le véhicule à un atelier.<br>$sec_txt$),
    ('659', 'S4_REPOSE', '8cc2cd6e6f43a2b7a3c5ff3920d2229c', '40bab90847a44a6bf07c5d791cb41651', 1,
     $sec_txt$- Vérifier que la <b>rotule$sec_txt$,
     $sec_txt$- Avant le montage, identifiez la fixation et les prescriptions de votre véhicule. Respectez les remplacements de vis et d'écrous, le verrouillage, les couples et les angles prescrits pour la rotule, le bras et la roue. Si une donnée manque, arrêtez le montage.<br>- Vérifier que la <b>rotule$sec_txt$),
    ('659', 'S4_REPOSE', '8cc2cd6e6f43a2b7a3c5ff3920d2229c', '40bab90847a44a6bf07c5d791cb41651', 2,
     $sec_txt$- Resserrez la roue.$sec_txt$,
     $sec_txt$- Serrez la roue au couple prescrit.<br>- Faites vérifier les fixations et la géométrie avant de reprendre la route. N'utilisez pas une chaussée dégradée pour tester la réparation.$sec_txt$),
    ('659', 'S4_REPOSE', '8cc2cd6e6f43a2b7a3c5ff3920d2229c', '40bab90847a44a6bf07c5d791cb41651', 3,
     $sec_txt$✅ Après remontage, vérifiez les spécifications$sec_txt$,
     $sec_txt$✅ Avant le montage, vérifiez les spécifications$sec_txt$),
    ('conseil-2462-S6', 'S6', '24b9b5345bc264049dd46ab6ca8ba5a7', 'c0cbf042144207a4c1bc665aa9b1a070', 1,
     $sec_txt$<li><b>Couple de serrage :</b> écrou de rotule sur fusée = 60-100 Nm selon constructeur (toujours vérifier la valeur exacte). Utiliser un écrou neuf autobloquant si spécifié</li><li><b>Géométrie obligatoire :</b> parallélisme + carrossage dans les 50 km — une rotule neuve sans géométrie use les pneus en quelques centaines de km</li><li><b>Test de roulage :</b> à basse vitesse sur route dégradée, aucun claquement ne doit être audible. En ligne droite, le véhicule ne doit pas tirer</li><li><b>Vérifier le soufflet$sec_txt$,
     $sec_txt$<li><b>Serrages :</b> Avant le montage, identifiez la fixation et les prescriptions de votre véhicule. Respectez les remplacements de vis et d'écrous, le verrouillage, les couples et les angles prescrits pour la rotule, le bras et la roue. Si une donnée manque, arrêtez le montage.</li><li><b>Avant de rouler :</b> Faites vérifier les fixations et la géométrie avant de reprendre la route. N'utilisez pas une chaussée dégradée pour tester la réparation.</li><li><b>Vérifier le soufflet$sec_txt$),
    ('7035953e-9ad5-43a4-8a06-e71b894f02e4', 'S7', '0bf3aa84d5c4b6897192d0f1412835ad', 'ce09f913d80ef63a326555f90e81cd54', 1,
     $sec_txt$Vérifiez son jeu : il est souvent confondu avec celui d'une rotule.$sec_txt$,
     $sec_txt$Son jeu est souvent confondu avec celui d'une rotule. Faites contrôler le jeu en atelier selon la méthode prévue pour ce train roulant.$sec_txt$),
    ('7035953e-9ad5-43a4-8a06-e71b894f02e4', 'S7', '0bf3aa84d5c4b6897192d0f1412835ad', 'ce09f913d80ef63a326555f90e81cd54', 2,
     $sec_txt$Roue levée et voiture bien calée, secouez la roue de gauche à droite. S'il y a du jeu, faites contrôler la rotule.$sec_txt$,
     $sec_txt$Faites contrôler le jeu en atelier selon la méthode prévue pour ce train roulant. Ne secouez jamais une voiture tenue par un cric.$sec_txt$),
    ('b646d7dd-f21c-42ee-9a6b-6caa0964be39', 'S8', '2655de5f0bdf660a3c8e6361bb55764a', '2aeec86122282d4650d20ab837af7028', 1,
     $sec_txt$Soulevez le véhicule et saisissez la roue à 12h et 6h (haut et bas). Secouez fermement : tout jeu perceptible indique une rotule de suspension usée. Un claquement sourd en roulant sur des irrégularités confirme le diagnostic. Attention à ne pas confondre avec le jeu de roulement (vérifiable en latéral).$sec_txt$,
     $sec_txt$Faites contrôler le jeu en atelier selon la méthode prévue pour ce train roulant. Ne secouez jamais une voiture tenue par un cric. Un claquement sourd sur les irrégularités peut venir de la rotule, du roulement, de la direction ou d'une autre pièce de suspension.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_rotule_de_suspension_lecture_aveugle) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '2462' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_rotule_de_suspension_lecture_aveugle : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_rotule_de_suspension_lecture_aveugle : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_rotule_de_suspension_lecture_aveugle LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '2462' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_rotule_de_suspension_lecture_aveugle WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_rotule_de_suspension_lecture_aveugle : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '2462';
  END LOOP;
END
$sec_rotule_de_suspension_lecture_aveugle$;
