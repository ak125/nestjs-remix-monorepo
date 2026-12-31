-- =============================================================================
-- Retour de 20261231_seo_r3_support_de_boite_securite_gestes.sql
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 249, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Remet l'ancien texte, consigne dangereuse comprise. À lancer à la main seulement.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_support_de_boite_securite_gestes_r$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_support_de_boite_securite_gestes_r (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_support_de_boite_securite_gestes_r (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-249-S4_DEPOSE', 'S4_DEPOSE', '96e934b5fd2397757fb8d1d3931ec848', '1c0800a869dde81007c1ffc2391d272d', 1,
     $sec_txt$ à sa hauteur initiale, puis serrer les fixations au couple et dans l'ordre prévus par le constructeur. Garder la boîte soutenue tant qu'elles ne sont pas serrées.$sec_txt$,
     $sec_txt$ à sa hauteur initiale et vérifier que toutes les fixations sont serrées uniformément.$sec_txt$),
    ('conseil-249-S4_DEPOSE', 'S4_DEPOSE', '96e934b5fd2397757fb8d1d3931ec848', '1c0800a869dde81007c1ffc2391d272d', 2,
     $sec_txt$puis engager toutes les vis à la main, sans les serrer.$sec_txt$,
     $sec_txt$puis serrer les vis au couple constructeur (généralement 40 à 80 Nm selon le véhicule).$sec_txt$),
    ('conseil-249-S4_DEPOSE', 'S4_DEPOSE', '96e934b5fd2397757fb8d1d3931ec848', '1c0800a869dde81007c1ffc2391d272d', 3,
     $sec_txt$<strong>Remonter l'outil de soutien, repositionner la boîte</strong>$sec_txt$,
     $sec_txt$<strong>Remonter le cric, repositionner la boîte</strong>$sec_txt$),
    ('conseil-249-S4_DEPOSE', 'S4_DEPOSE', '96e934b5fd2397757fb8d1d3931ec848', '1c0800a869dde81007c1ffc2391d272d', 4,
     $sec_txt$<strong>Abaisser légèrement la boîte</strong> avec l'outil de soutien pour dégager le support$sec_txt$,
     $sec_txt$<strong>Abaisser légèrement la boîte</strong> avec le cric pour dégager le support$sec_txt$),
    ('conseil-249-S4_DEPOSE', 'S4_DEPOSE', '96e934b5fd2397757fb8d1d3931ec848', '1c0800a869dde81007c1ffc2391d272d', 5,
     $sec_txt$<strong>Faire soutenir la boîte de vitesses</strong> avec les outils et aux points prévus par le constructeur, avant de démonter le support. N'appuyez jamais un cric au hasard sous le carter, même avec une planche : il peut casser et la boîte peut basculer. Ne le placez pas non plus sous un point de drainage ou une prise d'huile. Sans procédure adaptée, confiez l'intervention à un atelier.$sec_txt$,
     $sec_txt$<strong>Positionner un cric avec une planche de bois</strong> sous le carter de la boîte de vitesses pour soutenir son poids avant de démonter le support. Ne pas placer le cric sous un point de drainage ou une prise d'huile.$sec_txt$),
    ('conseil-249-S4_REPOSE-20260302', 'S4_REPOSE', '1cc4e2ca139d9f0d7acb83b5cedc948f', 'a2474e5c173eb023346adad2dd34bb74', 1,
     $sec_txt$Ne jamais estimer le couple au ressenti sur des fixations antivibratoires. Relâcher ensuite le soutien progressivement.$sec_txt$,
     $sec_txt$Ne jamais estimer le couple au ressenti sur des fixations antivibratoires.$sec_txt$),
    ('conseil-249-S4_REPOSE-20260302', 'S4_REPOSE', '1cc4e2ca139d9f0d7acb83b5cedc948f', 'a2474e5c173eb023346adad2dd34bb74', 2,
     $sec_txt$ tant que les fixations ne sont pas serrées. Si la notice demande un serrage final sous charge, suivez son ordre.$sec_txt$,
     $sec_txt$ pour que la boîte de vitesses repose naturellement sur le support. Le poids de la boîte aide à centrer le support sur ses points d'appui.$sec_txt$),
    ('conseil-249-S4_REPOSE-20260302', 'S4_REPOSE', '1cc4e2ca139d9f0d7acb83b5cedc948f', 'a2474e5c173eb023346adad2dd34bb74', 3,
     $sec_txt$<strong>Garder la boîte soutenue</strong>$sec_txt$,
     $sec_txt$<strong>Descendre le cric progressivement</strong>$sec_txt$),
    ('conseil-249-S4_REPOSE-20260302', 'S4_REPOSE', '1cc4e2ca139d9f0d7acb83b5cedc948f', 'a2474e5c173eb023346adad2dd34bb74', 4,
     $sec_txt$avec la boîte toujours soutenue$sec_txt$,
     $sec_txt$avec le cric maintenant la boîte en position$sec_txt$),
    ('conseil-249-S6', 'S6', '4b8347e779e952824f86fc77878a6cfd', '9e54fb51535948d3f1450a23c79f1e78', 1,
     $sec_txt$voiture au sol, à l'extérieur, loin des portes et des fenêtres, frein de stationnement serré et pied sur la pédale de frein, passer à l'arrêt les seuls rapports admis par la notice, puis$sec_txt$,
     $sec_txt$passer tous les rapports successivement à l'arrêt, puis$sec_txt$),
    ('conseil-249-S6', 'S6', '4b8347e779e952824f86fc77878a6cfd', '9e54fb51535948d3f1450a23c79f1e78', 2,
     $sec_txt$<strong>Contrôle visuel, moteur arrêté :</strong> avant de redescendre le véhicule, vérifiez que le support est bien en place et que toutes ses fixations sont posées. Ne vous glissez jamais sous une voiture dont le moteur tourne, même sur chandelles.$sec_txt$,
     $sec_txt$<strong>Test moteur à l'arrêt :</strong> démarrer le moteur et observer la boîte de vitesses depuis le dessous du véhicule (avec le véhicule en sécurité sur chandelles) — aucun mouvement anormal ne doit être visible.$sec_txt$),
    ('conseil-249-S8', 'S8', '2ae3819888bea05500eeccfc03104f70', '13e0d8f662a1a59bcfdb1d8a49c7d9a9', 1,
     $sec_txt$, d'un cric hydraulique de plancher et de l'outil de soutien de la boîte prévu par le constructeur.$sec_txt$,
     $sec_txt$ et d'un cric hydraulique de plancher.$sec_txt$),
    ('conseil-249-S8', 'S8', '2ae3819888bea05500eeccfc03104f70', '13e0d8f662a1a59bcfdb1d8a49c7d9a9', 2,
     $sec_txt$Moteur arrêté, regardez si le caoutchouc d'un support est fendu ou décollé. Ne vous glissez jamais sous une voiture dont le moteur tourne, même sur chandelles. Si le doute reste, faites contrôler les supports par un atelier.$sec_txt$,
     $sec_txt$L'inspection visuelle sous le véhicule, moteur tournant, reste le moyen le plus fiable : faire tractionner légèrement le véhicule (roues calées, embrayage relâché progressivement) et observer quel support se déforme.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_support_de_boite_securite_gestes_r) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '249' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_support_de_boite_securite_gestes_r : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_support_de_boite_securite_gestes_r : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_support_de_boite_securite_gestes_r LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '249' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_support_de_boite_securite_gestes_r WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_support_de_boite_securite_gestes_r : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '249';
  END LOOP;
END
$sec_support_de_boite_securite_gestes_r$;
