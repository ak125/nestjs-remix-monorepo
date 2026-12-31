-- =============================================================================
-- Migration : Tube d'échappement, page conseils R3, circuits sous pression, marche arrière et échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 17, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou chiffon près d'un circuit sous pression, personne derrière la voiture, contrôle d'échappement à la main.
-- RETOUR : 20261231_seo_r3_tube_d_echappement_securite_urgente.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_tube_d_echappement_securite_urgente$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_tube_d_echappement_securite_urgente (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_tube_d_echappement_securite_urgente (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('56', 'S4_REPOSE', '0748bef58d7b323d7ae6f3d7854638af', '82e86c6abcf91682545d80743e2a4c91', 1,
     $sec_txt$<p>Avant de remettre en place le tube d'échappement neuf, assurez-vous que la ligne est entièrement refroidie et que toutes les surfaces de contact sont propres et dégraissées. Les joints d'échappement doivent systématiquement être remplacés : un joint usé ou réutilisé est la première cause de fuite après intervention.</p>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Avant de remettre en place le tube d'échappement neuf, assurez-vous que la ligne est entièrement refroidie et que toutes les surfaces de contact sont propres et dégraissées. Les joints d'échappement doivent systématiquement être remplacés : un joint usé ou réutilisé est la première cause de fuite après intervention.</p>$sec_txt$),
    ('56', 'S4_REPOSE', '0748bef58d7b323d7ae6f3d7854638af', '82e86c6abcf91682545d80743e2a4c91', 2,
     $sec_txt$  <li>Remontez le <b>collier de serrage</b> et serrez l'écrou de fixation au couple préconisé par la revue technique (généralement 30 à 50 Nm selon le diamètre). Ne serrez pas à froid à couple final si les liaisons sont coniques : terminez le serrage après un premier démarrage.</li>$sec_txt$,
     $sec_txt$  <li>Remontez le <b>collier de serrage</b> et serrez l'écrou de fixation au couple préconisé par la revue technique (généralement 30 à 50 Nm selon le diamètre). Ne serrez pas à froid à couple final si les liaisons sont coniques : terminez le serrage après un premier démarrage, moteur coupé et ligne complètement refroidie, si la notice le demande.</li>$sec_txt$),
    ('56', 'S4_REPOSE', '0748bef58d7b323d7ae6f3d7854638af', '82e86c6abcf91682545d80743e2a4c91', 3,
     $sec_txt$  <li>Abaissez le véhicule, démarrez le moteur et laissez-le monter en température. Inspectez visuellement et auditivement toutes les jonctions pour détecter une fuite (panache de fumée blanche, bruit soufflant).</li>$sec_txt$,
     $sec_txt$  <li>Abaissez le véhicule, démarrez le moteur et laissez-le monter en température. Écoutez et regardez depuis le côté de la voiture, sans vous glisser dessous. Un bruit soufflant ou de la fumée près d'une jonction fait suspecter une fuite. Ne cherchez pas la fuite à la main. Coupez le moteur, laissez refroidir complètement et faites contrôler l'étanchéité avec l'équipement adapté.</li>$sec_txt$),
    ('conseil-17-S6', 'S6', '9b872e5c6b2058c8f7ba315b3f5e1932', '402e56ee52a23d0f840179265abb9007', 1,
     $sec_txt$<p>Après le montage du nouveau tube d'échappement, plusieurs contrôles permettent de valider l'étanchéité, le silence acoustique et la tenue mécanique avant reprise du véhicule en conditions normales.</p>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Après le montage du nouveau tube d'échappement, plusieurs contrôles permettent de valider l'étanchéité, le silence acoustique et la tenue mécanique avant reprise du véhicule en conditions normales.</p>$sec_txt$),
    ('conseil-17-S6', 'S6', '9b872e5c6b2058c8f7ba315b3f5e1932', '402e56ee52a23d0f840179265abb9007', 2,
     $sec_txt$  <li><strong>Premier démarrage : écoute acoustique à froid :</strong> démarrez le moteur à froid et écoutez pendant 2 minutes. Aucun claquement métallique, aucun sifflement ni odeur de gaz brûlé ne doit provenir de la zone d'intervention. Un léger dégagement de fumée blanche sur le tube neuf (vaporisation des graisses de fabrication) est normal et disparaît en moins d'un kilomètre.</li>$sec_txt$,
     $sec_txt$  <li><strong>Premier démarrage : écoute acoustique à froid :</strong> démarrez le moteur à froid et écoutez pendant 2 minutes. Aucun claquement métallique, aucun sifflement ni odeur de gaz brûlé ne doit provenir de la zone d'intervention. En cas de fumée inexpliquée, de bruit de fuite ou d'odeur de gaz, coupez le moteur dès que vous êtes en sécurité. Ne le redémarrez pas pour chercher la fuite ou faire un essai. Faites contrôler l'étanchéité en atelier.</li>$sec_txt$),
    ('conseil-17-S6', 'S6', '9b872e5c6b2058c8f7ba315b3f5e1932', '402e56ee52a23d0f840179265abb9007', 3,
     $sec_txt$  <li><strong>Test d'étanchéité à chaud :</strong> après 10 minutes de roulage, revenez au garage et passez la main (avec protection gant thermique à distance) le long des raccords et soudures. Aucun souffle de gaz chaud ne doit être perceptible. Tout sifflement localisé indique une fuite au niveau d'un collier ou d'un joint à resserrer à chaud (35–45 Nm).</li>$sec_txt$,
     $sec_txt$  <li><strong>Étanchéité après l'essai :</strong> un sifflement ou un bruit de souffle fait suspecter une fuite. Ne cherchez pas la fuite à la main. Coupez le moteur, laissez refroidir complètement et faites contrôler l'étanchéité avec l'équipement adapté.</li>$sec_txt$),
    ('conseil-17-S6', 'S6', '9b872e5c6b2058c8f7ba315b3f5e1932', '402e56ee52a23d0f840179265abb9007', 4,
     $sec_txt$  <li><strong>Vérification de la garde au sol et des dégagements :</strong> sous le véhicule, contrôlez que le tube ne frotte pas sur le plancher, les câbles de frein, la boîte de vitesses ou tout autre organe. La garde minimale avec les organes fixes est de 15 mm à froid ; à chaud, la dilatation peut réduire cet espace de 3 à 5 mm.</li>$sec_txt$,
     $sec_txt$  <li><strong>Vérification de la garde au sol et des dégagements :</strong> moteur coupé et ligne refroidie, voiture soutenue sur un pont ou des chandelles, contrôlez que le tube ne frotte pas sur le plancher, les câbles de frein, la boîte de vitesses ou tout autre organe. La garde minimale avec les organes fixes est de 15 mm à froid ; à chaud, la dilatation peut réduire cet espace de 3 à 5 mm.</li>$sec_txt$),
    ('conseil-17-S6', 'S6', '9b872e5c6b2058c8f7ba315b3f5e1932', '402e56ee52a23d0f840179265abb9007', 5,
     $sec_txt$  <li><strong>Second contrôle après 200 km :</strong> après la première dilatation thermique complète du montage, vérifiez le couple de serrage des colliers. La dilatation initiale peut légèrement détendre les colliers acier sur manchon acier — un rattrapage de 5 à 10 Nm peut être nécessaire pour garantir l'étanchéité à long terme.</li>$sec_txt$,
     $sec_txt$  <li><strong>Second contrôle après 200 km :</strong> moteur coupé et ligne complètement refroidie, voiture soutenue sur un pont ou des chandelles, vérifiez le couple de serrage des colliers. La dilatation initiale peut légèrement détendre les colliers acier sur manchon acier — un rattrapage de 5 à 10 Nm peut être nécessaire pour garantir l'étanchéité à long terme.</li>$sec_txt$),
    ('conseil-17-S8', 'S8', '82ff37815bb7617c2851491135f70dda', '58ebe45de9f581113c5debd03583ec51', 1,
     $sec_txt$<p>Le moyen le plus fiable est le contrôle acoustique à moteur tournant. Placez-vous à distance de sécurité sous le véhicule (moteur chaud) et écoutez en progressant depuis le collecteur vers l'arrière. Les fuites produisent un sifflement ou un claquement rythmé avec le régime moteur. Un chiffon humide approché (sans contact) près des raccords permet de détecter les souffles de gaz chaud par la vapeur qu'ils génèrent. La fumée blanche visible sous le plancher lors du démarrage à froid localise souvent une fuite active sur un collier ou une soudure fissurée.</p>$sec_txt$,
     $sec_txt$<p>Une fuite produit un sifflement ou un claquement rythmé avec le régime du moteur. En cas de fumée inexpliquée, de bruit de fuite ou d'odeur de gaz, coupez le moteur dès que vous êtes en sécurité. Ne le redémarrez pas pour chercher la fuite ou faire un essai. Faites contrôler l'étanchéité en atelier. Ne cherchez pas la fuite à la main.</p>$sec_txt$),
    ('conseil-17-S8', 'S8', '82ff37815bb7617c2851491135f70dda', '58ebe45de9f581113c5debd03583ec51', 2,
     $sec_txt$<p>Non, sauf pour rejoindre un atelier sur un trajet court et en aérant l'habitacle. Une fuite de gaz d'échappement sous le plancher, même minime, expose les occupants aux monoxyde de carbone (CO), gaz incolore et inodore. Le CO est toxique à partir de 200 ppm (concentration atteignable en quelques minutes habitacle fermé). Par ailleurs, un tube percé augmente significativement le bruit d'échappement au passage et peut exposer à une sanction lors du contrôle technique (niveau sonore hors norme ou fuite visible de gaz).</p>$sec_txt$,
     $sec_txt$<p>Non. Même une petite fuite peut laisser entrer du monoxyde de carbone, invisible et inodore, dans l'habitacle. Ouvrir les fenêtres ne garantit pas votre sécurité. Si vous soupçonnez une fuite en roulant, arrêtez-vous dès que vous pouvez le faire en sécurité. Coupez le moteur et faites sortir tout le monde à l'air libre, à l'écart de la circulation. Ne redémarrez pas. Faites remorquer la voiture. Si vous soupçonnez une intoxication, appelez immédiatement les secours depuis un endroit sûr, en France le 15, le 18 ou le 112.</p>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tube_d_echappement_securite_urgente) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '17' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_tube_d_echappement_securite_urgente : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_tube_d_echappement_securite_urgente : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_tube_d_echappement_securite_urgente LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '17' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_tube_d_echappement_securite_urgente WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_tube_d_echappement_securite_urgente : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '17';
  END LOOP;
END
$sec_tube_d_echappement_securite_urgente$;
