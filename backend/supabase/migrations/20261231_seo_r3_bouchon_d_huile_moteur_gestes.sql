-- =============================================================================
-- Migration : Bouchon d'huile moteur, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 597, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_bouchon_d_huile_moteur_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bouchon_d_huile_moteur_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bouchon_d_huile_moteur_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bouchon_d_huile_moteur_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('431', 'S4_DEPOSE', '7f2a8a89cd157df3b2dda94514e60863', 'a7cfd95dfcb04f02b3bbb36e29c10d2e', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le bouchon d'huile moteur est une pièce d'étanchéité vissée sur le carter d'huile ou la culasse selon la conception du moteur. Son remplacement intervient généralement à chaque vidange ou lors d'un constat de fuite (joint torique détérioré, filetage endommagé). Voici la procédure complète de dépose et de remplacement.</p>
$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le bouchon d'huile moteur est une pièce d'étanchéité vissée sur le carter d'huile ou la culasse selon la conception du moteur. Son remplacement intervient généralement à chaque vidange ou lors d'un constat de fuite (joint torique détérioré, filetage endommagé). Ces étapes concernent le bouchon de vidange, sous le moteur, et non le bouchon de remplissage.</p>
$sec_txt$),
    ('431', 'S4_DEPOSE', '7f2a8a89cd157df3b2dda94514e60863', 'a7cfd95dfcb04f02b3bbb36e29c10d2e', 2,
     $sec_txt$<li><strong>Attendre que le moteur soit froid ou tiède</strong> — Ne jamais effectuer cette opération moteur chaud. L'huile à température de fonctionnement atteint 100-120°C et provoque des brûlures graves. Attendre au minimum 30 minutes après l'arrêt moteur, ou effectuer l'opération à froid avant le démarrage.</li>$sec_txt$,
     $sec_txt$<li><strong>Attendre que le moteur soit froid ou tiède</strong> — Ne jamais effectuer cette opération moteur chaud. L'huile à température de fonctionnement atteint 100-120°C et provoque des brûlures graves.</li>$sec_txt$),
    ('431', 'S4_DEPOSE', '7f2a8a89cd157df3b2dda94514e60863', 'a7cfd95dfcb04f02b3bbb36e29c10d2e', 3,
     $sec_txt$<li><strong>Placer le bac de récupération</strong> — Positionner le bac de récupération directement sous le bouchon. Le jet d'huile part vers l'avant au moment de l'ouverture complète : prévoir une zone de récupération large.</li>$sec_txt$,
     $sec_txt$<li><strong>Placer le bac de récupération</strong> — Moteur coupé, attendez que l'huile et le carter aient suffisamment refroidi. Un délai seul ne le garantit pas. Prévoyez un bac assez large, portez des gants adaptés et des lunettes. Gardez les mains et le visage hors du jet. Positionner ensuite le bac de récupération directement sous le bouchon.</li>$sec_txt$),
    ('431', 'S4_DEPOSE', '7f2a8a89cd157df3b2dda94514e60863', 'a7cfd95dfcb04f02b3bbb36e29c10d2e', 4,
     $sec_txt$<li><strong>Dévisser le bouchon</strong> — Utiliser la clé adaptée (clé plate, clé à pipe ou clé spéciale vidange selon le modèle). Dévisser dans le sens antihoraire. Les derniers tours à la main — tenir le bouchon pour le récupérer avant qu'il tombe dans le bac. L'huile s'écoule librement.</li>$sec_txt$,
     $sec_txt$<li><strong>Dévisser le bouchon</strong> — Utiliser la clé adaptée (clé plate, clé à pipe ou clé spéciale vidange selon le modèle). Dévisser dans le sens antihoraire. Laissez tomber le bouchon dans le bac si nécessaire.</li>$sec_txt$),
    ('431', 'S4_DEPOSE', '7f2a8a89cd157df3b2dda94514e60863', 'a7cfd95dfcb04f02b3bbb36e29c10d2e', 5,
     $sec_txt$<li><strong>Remettre de l'huile et vérifier le niveau</strong> — Remplir le moteur avec la quantité et la qualité d'huile prescrite par le constructeur. Contrôler le niveau à la jauge. Démarrer le moteur 30 secondes et vérifier qu'aucune fuite n'est visible sous le bouchon avant de repartir.</li>$sec_txt$,
     $sec_txt$<li><strong>Remettre de l'huile et vérifier le niveau</strong> — Remplir le moteur avec la quantité et la qualité d'huile prescrite par le constructeur. Contrôler le niveau à la jauge. Remettre la voiture au sol, puis démarrer le moteur 30 secondes. Coupez le moteur et immobilisez la voiture. Regardez le sol depuis le côté, sans vous glisser dessous. Si de l'huile a coulé, ne redémarrez pas.</li>$sec_txt$),
    ('conseil-597-S6', 'S6', 'b82cbe013e6be45535f1f4d69b2b1c3a', '32fa11a5f35249ac590dd4c84bdc55b3', 1,
     $sec_txt$<li><strong>Premier démarrage : observation sur 2 à 3 minutes :</strong> laisser tourner le moteur au ralenti et observer la zone autour du bouchon. Toute trace d'huile fraîche qui apparaît pendant le démarrage indique un défaut d'étanchéité immédiat.</li>$sec_txt$,
     $sec_txt$<li><strong>Premier démarrage : observation sur 2 à 3 minutes :</strong> laisser tourner le moteur au ralenti et observer à distance, avec une lampe, sans approcher le visage ni les mains, la zone autour du bouchon de remplissage. Toute trace d'huile fraîche qui apparaît pendant le démarrage indique un défaut d'étanchéité immédiat.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bouchon_d_huile_moteur_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '597' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bouchon_d_huile_moteur_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bouchon_d_huile_moteur_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bouchon_d_huile_moteur_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '597' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bouchon_d_huile_moteur_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bouchon_d_huile_moteur_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '597';
  END LOOP;
END
$sec_bouchon_d_huile_moteur_gestes$;
