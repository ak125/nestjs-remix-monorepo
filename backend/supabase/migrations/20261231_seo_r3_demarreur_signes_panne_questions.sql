-- =============================================================================
-- Migration : Démarreur, page conseils R3, signes de panne, batterie ou démarreur
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 2, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Les signes de panne en ligne sont des mots sans phrase, et l'un dit le contraire de ce qu'il faut (« Démarreur tourne mais moteur lance »).
-- Deux questions posées sur google.fr manquaient.
-- RETOUR : 20261231_seo_r3_demarreur_signes_panne_questions.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_demarreur_signes_panne_questions$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_demarreur_signes_panne_questions (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_demarreur_signes_panne_questions (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('8', 'S2', '05c2a6c58588b983b1ce9f3fcdc96840', 'bc7a6372b53306f7c24c3f1c45862a7e', 1,
     $sec_txt$<p>En cas de fumée ou d'odeur de brûlé au démarrage, ne prenez pas la route. Si vous roulez déjà, arrêtez-vous dès que vous pouvez le faire en sécurité. Coupez le contact si vous pouvez le faire sans danger. Faites sortir immédiatement tous les occupants et éloignez-vous ensemble du véhicule et de la circulation. N'ouvrez pas le capot et ne retournez pas au véhicule. Depuis un lieu sûr, appelez les secours (en France, le 18 ou le 112). Ne redémarrez pas. Faites contrôler le véhicule avant toute remise en route.</p>
Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Claquement contact démarrage solénoïde<br>- Démarreur tourne mais moteur lance<br>- Aucune réaction au contact moteur électrique hs<br>- Grincement ou bruit anormal au démarrage<br>- Plus démarrages difficiles récurrents$sec_txt$,
     $sec_txt$Un démarreur en panne se remarque au bruit, ou au silence, quand on essaie de démarrer.<br><b>Signes de panne :</b><br>- Un clic ou un claquement, et le moteur ne tourne pas<br>- Le démarreur tourne dans le vide, sans entraîner le moteur<br>- Aucune réaction au démarrage, alors que les phares fonctionnent<br>- Un bruit métallique inhabituel<br>- Des démarrages de plus en plus difficiles
<p>En cas de fumée ou d'odeur de brûlé au démarrage, ne prenez pas la route. Si vous roulez déjà, arrêtez-vous dès que vous pouvez le faire en sécurité. Coupez le contact si vous pouvez le faire sans danger. Faites sortir immédiatement tous les occupants et éloignez-vous ensemble du véhicule et de la circulation. N'ouvrez pas le capot et ne retournez pas au véhicule. Depuis un lieu sûr, appelez les secours (en France, le 18 ou le 112). Ne redémarrez pas. Faites contrôler le véhicule avant toute remise en route.</p>
<p>Un clic ou une absence de réaction ne suffit pas à identifier la panne. L'atelier vérifie la batterie, ses connexions et le circuit de démarrage avant de conclure.</p>$sec_txt$),
    ('795', 'S8', 'eee5519df441759479e0200dadc75f84', '1a4f993be24de7f168e737ce456eebd3', 1,
     $sec_txt$Claquement sans démarrage (solénoïde), démarreur qui tourne dans le vide (lanceur usé), pas de réaction au contact (moteur électrique grillé).</p></details>$sec_txt$,
     $sec_txt$Le moteur ne tourne pas et on entend un clic, le démarreur tourne dans le vide, ou rien ne se passe au démarrage. Un clic ou une absence de réaction ne suffit pas à identifier la panne. L'atelier vérifie la batterie, ses connexions et le circuit de démarrage avant de conclure.</p></details>
<details><summary><b>Est-ce la batterie ou le démarreur ?</b></summary><p>Si les phares et les autres équipements électriques fonctionnent normalement, le démarreur ou son circuit devient la première piste. L'atelier vérifie quand même la batterie, ses connexions et le circuit de démarrage avant de conclure.</p></details>
<details><summary><b>Peut-on rouler avec un démarreur fatigué ?</b></summary><p>En cas de fumée ou d'odeur de brûlé au démarrage, ne prenez pas la route. Si vous roulez déjà, arrêtez-vous dès que vous pouvez le faire en sécurité. Coupez le contact si vous pouvez le faire sans danger. Faites sortir immédiatement tous les occupants et éloignez-vous ensemble du véhicule et de la circulation. N'ouvrez pas le capot et ne retournez pas au véhicule. Depuis un lieu sûr, appelez les secours (en France, le 18 ou le 112). Ne redémarrez pas. Faites contrôler le véhicule avant toute remise en route.</p><p>Si le démarreur continue de tourner une fois le moteur lancé, coupez immédiatement le moteur à l'arrêt et demandez une assistance. Même si le démarrage semble ensuite normal, la voiture risque de ne plus repartir au prochain arrêt. Faites contrôler le système de démarrage dès les premiers signes.</p></details>$sec_txt$),
    ('795', 'S8', 'eee5519df441759479e0200dadc75f84', '1a4f993be24de7f168e737ce456eebd3', 2,
     $sec_txt$Pas de périodicité fixe. Durée de vie 150 000 à 250 000 km selon utilisation. Les démarrages fréquents (ville) usent plus vite.$sec_txt$,
     $sec_txt$Il n'y a pas d'intervalle fixe : le démarreur n'est pas une pièce d'entretien courant. On le remplace quand le contrôle confirme sa panne. Parfois, l'atelier peut changer seulement une pièce, comme le solénoïde ou les balais.$sec_txt$),
    ('conseil-2-S_GARAGE-1774724327110', 'S_GARAGE', '3da3ee2237e048495e8a8fe433b458f3', '6d3bd8bf24e0e553e86b6fe59f1b7fc9', 1,
     $sec_txt$ défaillance (4 identifiées) nécessitent$sec_txt$,
     $sec_txt$ défaillance nécessitent$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_demarreur_signes_panne_questions) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '2' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_demarreur_signes_panne_questions : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_demarreur_signes_panne_questions : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_demarreur_signes_panne_questions LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '2' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_demarreur_signes_panne_questions WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_demarreur_signes_panne_questions : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '2' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_demarreur_signes_panne_questions : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_demarreur_signes_panne_questions$;
