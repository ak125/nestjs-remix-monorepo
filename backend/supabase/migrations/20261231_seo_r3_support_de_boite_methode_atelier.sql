-- =============================================================================
-- Migration : Support de boîte de vitesses, page conseils R3, méthode complète, travail à confier à un atelier
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 249, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Demande de Fafa du 31 déc. 2026 : expliquer la méthode, confirmer « professionnel, en atelier ».
-- Les consignes de sécurité déjà en base gardent chaque condition et chaque interdiction.
-- RETOUR : 20261231_seo_r3_support_de_boite_methode_atelier.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_support_de_boite_methode_atelier$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_support_de_boite_methode_atelier (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_support_de_boite_methode_atelier (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-249-S4_DEPOSE', 'S4_DEPOSE', '96e934b5fd2397757fb8d1d3931ec848', 'cc6282de933505f5ea8a1950ff05d7a4', 1,
     $sec_txt$<p>Le remplacement du support de boîte vitesse est une intervention généralement plus accessible que le remplacement des supports moteur, car la boîte de vitesses est souvent moins encombrée. Prévoir environ 1 heure de travail avec un équipement de levage adapté. Voici la procédure générale :</p>
<ol>
<li><strong>Lever le véhicule</strong> et le placer sur chandelles rigides aux points de levage constructeur. Ne jamais travailler sous un véhicule soutenu uniquement par un cric hydraulique.</li>
<li><strong>Repérer le support de boîte</strong> sur le berceau ou le châssis. Il est situé sous la boîte de vitesses, souvent visible en regardant sous le véhicule depuis l'avant ou le côté.</li>
<li><strong>Faire soutenir la boîte de vitesses</strong> avec les outils et aux points prévus par le constructeur, avant de démonter le support. N'appuyez jamais un cric au hasard sous le carter, même avec une planche : il peut casser et la boîte peut basculer. Ne le placez pas non plus sous un point de drainage ou une prise d'huile. Sans procédure adaptée, confiez l'intervention à un atelier.</li>
<li><strong>Dévisser les vis de fixation</strong> du support sur le berceau/châssis d'une part, et les vis de fixation sur la boîte de vitesses d'autre part. Utiliser les douilles adaptées et noter le couple de serrage constructeur.</li>
<li><strong>Abaisser légèrement la boîte</strong> avec l'outil de soutien pour dégager le support, puis extraire le support usé.</li>
<li><strong>Inspecter les filetages</strong> du berceau et de la boîte — si les filetages sont endommagés, les retravailler avec un taraud avant montage.</li>
<li><strong>Positionner le nouveau support</strong> en alignant les trous de fixation, puis engager toutes les vis à la main, sans les serrer.</li>
<li><strong>Remonter l'outil de soutien, repositionner la boîte</strong> à sa hauteur initiale, puis serrer les fixations au couple et dans l'ordre prévus par le constructeur. Garder la boîte soutenue tant qu'elles ne sont pas serrées.</li>
<li><strong>Effectuer un test de roulage</strong> en réalisant des passages de vitesses et des accélérations pour confirmer la disparition des bruits et vibrations.</li>
</ol>$sec_txt$,
     $sec_txt$<p><strong>À faire par un professionnel, en atelier.</strong> Voici les principales étapes. L'ordre exact, les outils et les couples de serrage sont ceux de la procédure du constructeur pour le véhicule.</p>
<ol>
<li><strong>Immobiliser et lever la voiture.</strong> Sur un sol plat et stable, caler les roues qui restent au sol, lever la voiture aux points prévus par le constructeur et la poser sur des chandelles rigides, ou utiliser un pont. Ne jamais travailler sous un véhicule soutenu uniquement par un cric hydraulique.</li>
<li><strong>Dégager l'accès.</strong> Retirer la protection sous le moteur et les pièces qui gênent, si la procédure le demande.</li>
<li><strong>Repérer le support de boîte</strong> sur le berceau ou le châssis. Il se trouve sous la boîte de vitesses ou à côté d'elle, selon le véhicule.</li>
<li><strong>Faire soutenir la boîte de vitesses</strong> avec les outils et aux points prévus par le constructeur, avant de démonter le support. Ne jamais appuyer un cric au hasard sous le carter, même avec une planche : il peut casser et la boîte peut basculer. Ne pas le placer non plus sous un point de drainage ou une prise d'huile. Sans procédure adaptée, confier le véhicule à un atelier équipé pour cette opération.</li>
<li><strong>Retirer les vis de fixation.</strong> Vérifier que la boîte est bien soutenue, puis retirer les vis du support côté berceau ou châssis et côté boîte. Noter leur place, ainsi que celle du câble de masse s'il y est fixé.</li>
<li><strong>Dégager le support usé.</strong> Si la procédure le prévoit, abaisser légèrement la boîte avec l'outil de soutien, sans tirer sur les durites ni sur les câbles.</li>
<li><strong>Inspecter les filetages</strong> du berceau et de la boîte. S'ils sont abîmés, les faire réparer selon la méthode du constructeur avant la repose.</li>
</ol>$sec_txt$),
    ('conseil-249-S4_REPOSE-20260302', 'S4_REPOSE', '1cc4e2ca139d9f0d7acb83b5cedc948f', '78015d0a5e9c914bf5a33610e3b1d731', 1,
     $sec_txt$<p>La repose du support de boîte vitesse est l'étape décisive pour retrouver un fonctionnement silencieux et des passages de vitesses fluides. Une fixation insuffisante ou un support mal aligné transmettra des vibrations résiduelles malgré la pièce neuve.</p>
<ol>
<li><strong>Préparer le support neuf :</strong> comparer visuellement le support neuf avec l'ancien avant montage — vérifier que les points de fixation et la géométrie de l'inserts caoutchouc correspondent exactement. Un support légèrement différent peut provoquer des contraintes sur la boîte.</li>
<li><strong>Positionner le support sous la boîte :</strong> avec la boîte toujours soutenue, glisser le support neuf sur les goujons ou les trous de fixation du berceau. Ne pas forcer si l'alignement n'est pas naturel.</li>
<li><strong>Visser les fixations côté berceau/châssis en premier :</strong> engager toutes les vis à la main sans les serrer. Vérifier que toutes les vis sont bien engagées dans leurs filetages avant de commencer le serrage.</li>
<li><strong>Garder la boîte soutenue</strong> tant que les fixations ne sont pas serrées. Si la notice demande un serrage final sous charge, suivez son ordre.</li>
<li><strong>Serrer toutes les fixations au couple constructeur</strong> avec la clé dynamométrique (généralement 40 à 80 Nm selon le véhicule). Commencer par les vis côté boîte, puis les vis côté berceau. Ne jamais estimer le couple au ressenti sur des fixations antivibratoires. Relâcher ensuite le soutien progressivement.</li>
<li><strong>Contrôler le jeu de la biellette de réaction</strong> si votre véhicule en est équipé : la biellette (aussi appelée bras de reprise de couple) limite les mouvements de la boîte sous accélération. Vérifier ses silentblocs et l'état de ses fixations.</li>
<li><strong>Remonter les caches et protections</strong> déposés lors de l'accès et retirer les chandelles avec précaution.</li>
<li><strong>Effectuer un test de roulage complet :</strong> réaliser des accélérations progressives, des passages de vitesses et des décélérations pour confirmer la disparition des claquements, vibrations sur le levier et à-coups à l'embrayage. Un léger bruit de rodage peut être présent pendant les 50 premiers kilomètres.</li>
</ol>$sec_txt$,
     $sec_txt$<p><strong>À faire par un professionnel, en atelier.</strong> La boîte reste soutenue jusqu'au serrage des fixations. Un support mal aligné ou mal serré transmet encore des vibrations, même neuf.</p>
<ol>
<li><strong>Comparer le support neuf avec l'ancien</strong> : points de fixation, forme et bloc de caoutchouc doivent correspondre. S'il diffère, ne pas le monter.</li>
<li><strong>Présenter le support</strong>, boîte toujours soutenue. Aligner les trous de fixation sans forcer.</li>
<li><strong>Engager toutes les vis à la main</strong>, côté berceau ou châssis et côté boîte, sans les serrer. Monter des vis neuves ou du frein-filet si le constructeur le demande.</li>
<li><strong>Remettre la boîte à sa hauteur</strong> avec l'outil de soutien.</li>
<li><strong>Serrer les fixations</strong> à la clé dynamométrique, au couple et dans l'ordre prévus par le constructeur. Ne jamais estimer le couple au ressenti. Garder la boîte soutenue tant qu'elles ne sont pas serrées. Si la notice demande un serrage final sous charge, suivre son ordre.</li>
<li><strong>Relâcher le soutien progressivement.</strong> Le support doit rester centré et la boîte ne doit pas bouger.</li>
<li><strong>Contrôler la biellette de réaction</strong>, si le véhicule en a une. Elle limite les mouvements de la boîte à l'accélération : vérifier ses silentblocs et ses fixations.</li>
<li><strong>Remonter les pièces retirées</strong>, câble de masse, caches et protections compris, puis redescendre la voiture.</li>
<li><strong>Faire un essai sur route</strong>, sur une voie dégagée et à vitesse modérée, avec des passages de vitesses et des accélérations progressives. Si un claquement, une vibration ou un à-coup reste, faire reprendre le contrôle.</li>
</ol>$sec_txt$),
    ('conseil-249-S8', 'S8', '2ae3819888bea05500eeccfc03104f70', '6c4a5450e8d7dedb3e87fa71f2ec4cfc', 1,
     $sec_txt$<p>Oui, à condition de disposer d'un pont de levage ou d'un jeu de chandelles rigides, d'un cric hydraulique de plancher et de l'outil de soutien de la boîte prévu par le constructeur. L'opération reste accessible à un mécanicien amateur expérimenté car la boîte de vitesses est souvent moins encombrée que le moteur. Compter environ 1 heure sur une voiture de milieu de gamme. Le point critique est de soutenir la boîte correctement avant de démonter les vis.</p>$sec_txt$,
     $sec_txt$<p>Non, ce travail est à faire par un professionnel, en atelier. La boîte de vitesses doit être soutenue avec l'outil prévu avant de retirer la moindre vis, sinon elle peut basculer. L'atelier remplace ensuite le support et serre ses fixations au couple du constructeur. La méthode est expliquée étape par étape sur cette page.</p>$sec_txt$),
    ('conseil-249-S_GARAGE-1775230159134', 'S_GARAGE', '686b74f6bd93cb566e0a345ceb2a8922', '217ea07b521b6a28127b958b27d1b061', 1,
     $sec_txt$<strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong>$sec_txt$,
     $sec_txt$<strong>Le remplacement du support de boîte est à faire par un professionnel, en atelier :</strong>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_support_de_boite_methode_atelier) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '249' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_support_de_boite_methode_atelier : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_support_de_boite_methode_atelier : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_support_de_boite_methode_atelier LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '249' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_support_de_boite_methode_atelier WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_support_de_boite_methode_atelier : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '249';
  END LOOP;
END
$sec_support_de_boite_methode_atelier$;
