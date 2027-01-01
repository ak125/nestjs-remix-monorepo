-- =============================================================================
-- Migration : Bouchon de vidange, page conseils R3, méthode complète, travail à confier à un atelier
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 593, 5 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Demande de Fafa du 31 déc. 2026 : expliquer la méthode, confirmer « professionnel, en atelier ».
-- Les consignes de sécurité déjà en base gardent chaque condition et chaque interdiction.
-- RETOUR : 20261231_seo_r3_bouchon_de_vidange_methode_atelier.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bouchon_de_vidange_methode_atelier$
DECLARE
  v_total constant integer := 5;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bouchon_de_vidange_methode_atelier (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bouchon_de_vidange_methode_atelier (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-593-S1', 'S1', '79b7f9adf37b89282d669ab19836fc55', '46a6fa2e06d01e4a08b290532151b146', 1,
     $sec_txt$Le couple de serrage prescrit par le constructeur (généralement 25 à 40 Nm) est critique$sec_txt$,
     $sec_txt$Le couple de serrage prescrit par le constructeur est critique$sec_txt$),
    ('conseil-593-S1', 'S1', '79b7f9adf37b89282d669ab19836fc55', '46a6fa2e06d01e4a08b290532151b146', 2,
     $sec_txt$Cette pièce en apparence anodine est la seule barrière physique entre le circuit d'huile sous pression et l'extérieur du moteur. Son intégrité conditionne directement la pression d'huile moteur et la lubrification de l'ensemble des organes mécaniques.$sec_txt$,
     $sec_txt$Une fuite peut faire baisser le niveau d'huile et compromettre la lubrification.$sec_txt$),
    ('conseil-593-S1', 'S1', '79b7f9adf37b89282d669ab19836fc55', '46a6fa2e06d01e4a08b290532151b146', 3,
     $sec_txt$remplit trois fonctions simultanées$sec_txt$,
     $sec_txt$remplit deux fonctions$sec_txt$),
    ('conseil-593-S1', 'S1', '79b7f9adf37b89282d669ab19836fc55', '46a6fa2e06d01e4a08b290532151b146', 4,
     $sec_txt$s'écoule sans résidu. Troisièmement, il <strong>maintient la pression dans le circuit d'huile</strong> : lors du fonctionnement moteur, la pompe à huile génère une pression de 3 à 5 bar en régime normal ; tout jeu ou défaillance du bouchon provoque une fuite progressive sous cette pression.$sec_txt$,
     $sec_txt$s'écoule sans résidu.$sec_txt$),
    ('conseil-593-S4_DEPOSE', 'S4_DEPOSE', '86a0de659a311cfa2ee201bfbfdc4fb6', '5834dccd97ebd2372653566d528d3130', 1,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement ou la réintégration du bouchon de vidange se fait lors de chaque vidange d'huile moteur. C'est l'opération la plus fréquente de la mécanique automobile, mais elle concentre plusieurs points critiques à respecter.</p>
<ol>
<li><strong>Chauffe préalable du moteur</strong> : faire tourner le moteur 5 minutes avant la vidange permet à l'huile de se fluidifier et d'évacuer plus complètement. L'huile chaude peut brûler gravement. Moteur coupé, laissez refroidir l'huile et le carter avant d'intervenir. Un délai fixe ne garantit pas l'absence de brûlure. Portez les protections adaptées et gardez les mains hors du jet.</li>
<li><strong>Lever le véhicule et préparer le matériel</strong> : avant de regarder sous la voiture, immobilisez-la et faites-la soutenir aux points prescrits sur un pont ou des chandelles adaptés. Ne passez jamais dessous sur un simple cric. Positionner un bac de récupération d'huile d'une capacité supérieure à la contenance moteur (généralement 4 à 7 litres) directement sous le bouchon de vidange.</li>
<li><strong>Desserrer le bouchon de vidange</strong> : utiliser la clé plate ou la douille au format exact du bouchon (généralement 17, 19 ou 24 mm selon les véhicules). Desserrer dans le sens antihoraire. Gardez les mains et le visage hors du jet : l'huile peut couler rapidement dès que le bouchon se dégage.</li>
<li><strong>Drainage complet de l'huile usée</strong> : laisser s'écouler l'huile jusqu'à réduction à des gouttes lentes. Le drainage complet peut prendre 10 à 20 minutes. En profiter pour inspecter l'huile extraite : une couleur laiteuse indique une infiltration d'eau (possible joint de culasse), une couleur très noire indique un retard dans les vidanges.</li>
<li><strong>Inspection du filetage du carter et du bouchon</strong> : examiner les spires du filetage sur le bouchon déposé et dans le carter. Des spires aplaties, arrachées ou irrégulières indiquent un endommagement qui nécessite une réparation (insert Helicoil ou bouchon réparation à expansion) avant de poursuivre.</li>
<li><strong>Mise en place du joint neuf</strong> : toujours monter un joint neuf à chaque vidange, même si le bouchon est conservé. Le joint usé ne garantit plus l'étanchéité sous la pression d'huile.</li>
<li><strong>Serrage du bouchon au couple prescrit</strong> : visser le bouchon à la main jusqu'au contact, puis serrer à la clé dynamométrique au couple constructeur (généralement 25 à 40 Nm). Ne jamais serrer au choc ou à l'estimation : un sur-serrage détériore le filetage du carter, une réparation coûteuse.</li>
</ol>$sec_txt$,
     $sec_txt$<p><strong>À faire par un professionnel, en atelier.</strong> Voici les principales étapes. L'ordre exact, les outils et les couples de serrage sont ceux de la procédure du constructeur pour le véhicule.</p>
<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<ol>
<li><strong>Préparer le moteur.</strong> Le faire tourner à l'extérieur comme le prévoit la procédure : l'huile tiède s'écoule mieux. L'huile chaude peut brûler gravement. Moteur coupé, laisser refroidir l'huile et le carter avant d'intervenir. Un délai fixe ne garantit pas l'absence de brûlure. Porter les protections adaptées et garder les mains hors du jet.</li>
<li><strong>Lever le véhicule.</strong> Avant de regarder sous la voiture, l'immobiliser et la faire soutenir aux points prescrits sur un pont ou des chandelles adaptés. Ne jamais passer dessous sur un simple cric.</li>
<li><strong>Dégager l'accès et préparer le bac.</strong> Retirer la protection sous le moteur s'il y en a une. Ouvrir le bouchon de remplissage : l'huile coule mieux. Placer sous le bouchon de vidange un bac plus grand que la quantité d'huile du moteur.</li>
<li><strong>Desserrer le bouchon de vidange</strong> avec la clé ou l'embout qui correspond exactement, dans le sens antihoraire. Garder les mains et le visage hors du jet : l'huile peut couler rapidement dès que le bouchon se dégage.</li>
<li><strong>Laisser couler l'huile usée</strong> jusqu'à des gouttes lentes. Si elle est laiteuse, faire rechercher une entrée d'eau avant de remettre le moteur en service.</li>
<li><strong>Inspecter le filetage du carter et du bouchon.</strong> Des filets aplatis, arrachés ou irréguliers doivent être réparés avant de poursuivre, selon la procédure du constructeur. Si le bouchon est abîmé, le remplacer.</li>
<li><strong>Recueillir l'huile usée</strong> dans un récipient fermé et la remettre à un point de collecte, jamais à l'égout ni dans la nature.</li>
</ol>$sec_txt$),
    ('conseil-593-S4_REPOSE', 'S4_REPOSE', 'e189464464c01c5351d75b1e6fac128f', 'b60e6871c788a43bba434154a237a8aa', 1,
     $sec_txt$<p>La repose du bouchon de vidange conclut la vidange d'huile moteur. Cette étape concentre les deux erreurs les plus fréquentes en mécanique amateur : l'oubli du joint neuf et le sur-serrage qui arrache le filetage du carter. Respecter la procédure suivante garantit une étanchéité durable jusqu'à la prochaine vidange.</p>
<ol>
  <li><strong>Attendre la fin complète du drainage :</strong> ne replacez le bouchon qu'une fois que l'écoulement d'huile est réduit à des gouttes lentes et espacées (15 à 25 minutes après le début du drainage). Un bouchon posé trop tôt emprisonne de l'huile usée qui se mélange à l'huile neuve.</li>
  <li><strong>Monter un joint neuf obligatoirement :</strong> même si le bouchon de vidange est conservé, le joint d'étanchéité (rondelle de cuivre, aluminium ou fibre selon le véhicule) doit être neuf à chaque vidange. L'ancien joint, comprimé lors du serrage précédent, ne garantit plus l'étanchéité sous la pression d'huile moteur.</li>
  <li><strong>Nettoyer le filetage du carter :</strong> essuyez l'ouverture du carter avec un chiffon propre pour éliminer les résidus d'huile et les particules métalliques qui pourraient s'accumuler dans le filetage. Un filetage propre permet un engagement correct du bouchon dès le premier tour.</li>
  <li><strong>Visser le bouchon à la main jusqu'au contact :</strong> engagez le bouchon à la main (sans outil) en veillant à ce que les premiers pas de vis s'engagent bien et droits. Si vous ressentez une résistance inhabituelle dès le premier tour, retirez le bouchon et vérifiez l'alignement — ne jamais forcer avec la clé si le bouchon n'entre pas librement à la main.</li>
  <li><strong>Serrage à la clé dynamométrique au couple prescrit :</strong> serrez le bouchon à la clé dynamométrique au couple constructeur (généralement 25 à 40 Nm selon le véhicule). Ne substituez pas une estimation au couple dynamométrique — un bouchon sur-serré détériore les filets du carter en aluminium, une réparation coûteuse (insert Helicoil ou remplacement du carter).</li>
  <li><strong>Remplissage en huile neuve par le bouchon de remplissage supérieur :</strong> ouvrez le bouchon de remplissage d'huile sur le dessus du moteur et versez la quantité prescrite d'huile neuve (la contenance moteur est indiquée dans le manuel ou sur l'étiquette sous le capot — généralement 4 à 7 litres). Vérifiez le niveau avec la jauge avant de démarrer.</li>
  <li><strong>Test de démarrage et vérification d'étanchéité :</strong> démarrez le moteur à l'extérieur, loin des portes et des fenêtres, et laissez tourner 2 minutes. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. En cas de fuite ou de voyant de pression persistant, coupez immédiatement le moteur. Pour contrôler l'étanchéité, coupez le moteur, immobilisez la voiture et regardez le sol depuis le côté, sans vous glisser dessous. En cas de fuite, ne redémarrez pas. Attendez 5 minutes après l'arrêt, puis vérifiez à nouveau le niveau sur la jauge — il doit se situer entre MIN et MAX.</li>
</ol>$sec_txt$,
     $sec_txt$<p><strong>À faire par un professionnel, en atelier.</strong> Un joint neuf et un serrage au bon couple évitent les deux erreurs les plus courantes : la fuite et le filetage arraché.</p>
<ol>
<li><strong>Attendre la fin de l'écoulement</strong> : l'huile ne tombe plus que goutte à goutte.</li>
<li><strong>Monter un joint neuf</strong>, du modèle prévu, même si le bouchon est conservé. Vérifier que l'ancien joint n'est pas resté collé au carter. Si le constructeur prévoit un bouchon à usage unique, le remplacer aussi.</li>
<li><strong>Nettoyer le filetage et la surface d'appui du carter</strong> avec un chiffon propre.</li>
<li><strong>Visser le bouchon à la main</strong>, bien droit. En cas de résistance dès le premier tour, le retirer et vérifier son alignement. Ne jamais forcer avec la clé.</li>
<li><strong>Serrer à la clé dynamométrique</strong> au couple du constructeur. Ne pas l'estimer et ne pas utiliser de clé à chocs : trop serré, le bouchon arrache le filetage du carter.</li>
<li><strong>Remplacer le filtre à huile</strong> si l'entretien le prévoit, selon la notice de la pièce.</li>
<li><strong>Remplir d'huile neuve.</strong> Retirer les outils et le bac, redescendre la voiture sur un sol plat, puis verser l'huile prévue par le constructeur, dans la quantité indiquée. Vérifier le niveau à la jauge et refermer le bouchon de remplissage avant de démarrer.</li>
<li><strong>Démarrer et contrôler l'étanchéité.</strong> Démarrer le moteur à l'extérieur, loin des portes et des fenêtres, et laisser tourner quelques minutes. Ne jamais le faire dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. En cas de fuite ou de voyant de pression persistant, couper immédiatement le moteur. Pour contrôler l'étanchéité, couper le moteur, immobiliser la voiture et regarder le sol depuis le côté, sans se glisser dessous. En cas de fuite, ne pas redémarrer.</li>
<li><strong>Vérifier de nouveau le niveau</strong>, moteur arrêté depuis le temps prévu par le constructeur : il doit se situer entre MIN et MAX. Remonter ensuite la protection sous le moteur, voiture soutenue comme à la dépose.</li>
</ol>$sec_txt$),
    ('conseil-593-S8', 'S8', '4e3d94c7832b3147981ce35ce3248505', 'db595d1357bff0914aa19e70acb46880', 1,
     $sec_txt$Les valeurs courantes se situent entre 25 Nm et 40 Nm pour des bouchons en acier sur carter aluminium. Ne jamais estimer$sec_txt$,
     $sec_txt$Aucune valeur ne convient à tous les moteurs. Ne jamais estimer$sec_txt$),
    ('conseil-593-S8', 'S8', '4e3d94c7832b3147981ce35ce3248505', 'db595d1357bff0914aa19e70acb46880', 2,
     $sec_txt$<h3>À quoi sert un bouchon de vidange magnétique$sec_txt$,
     $sec_txt$<h3>Peut-on changer le bouchon de vidange soi-même ?</h3>
<p>Non, ce travail est à faire par un professionnel, en atelier. Il faut lever la voiture en sécurité, se protéger de l'huile chaude, monter un joint neuf et serrer le bouchon au couple du constructeur. L'atelier refait ensuite le niveau et contrôle l'étanchéité. La méthode est expliquée étape par étape sur cette page.</p>
<h3>À quoi sert un bouchon de vidange magnétique$sec_txt$),
    ('conseil-593-S8', 'S8', '4e3d94c7832b3147981ce35ce3248505', 'db595d1357bff0914aa19e70acb46880', 3,
     $sec_txt$un filetage abîmé dans le carter se répare avec un insert fileté de type Helicoil, une opération récupérable si elle est réalisée avant que trop de spires soient détruites.$sec_txt$,
     $sec_txt$un filetage abîmé dans le carter se répare selon la procédure du constructeur, avant de remettre le moteur en service.$sec_txt$),
    ('conseil-593-S6', 'S6', 'bf92085cd15039ced4c06874df6d79bc', 'f6dcf68968f4da94726d94ccafd77517', 1,
     $sec_txt$<p>Après la repose du bouchon de vidange et le remplissage d'huile, effectuer les vérifications suivantes avant de remettre le véhicule en circulation.</p>
<ul>
<li><strong>Vérification visuelle de l'absence de fuite à froid</strong> : avant de démarrer le moteur, contrôler visuellement le bouchon, moteur arrêté. Avant de regarder sous la voiture, immobilisez-la et faites-la soutenir aux points prescrits sur un pont ou des chandelles adaptés. Ne passez jamais dessous sur un simple cric. Aucun suintement d'huile ne doit être visible autour du bouchon ou le long du carter.</li>
<li><strong>Contrôle du niveau d'huile à la jauge</strong> : vérifier que le niveau d'huile est entre les repères MIN et MAX sur la jauge, sur un véhicule à plat et moteur froid. Compléter si nécessaire avec l'huile prescrite par le constructeur (viscosité et norme API/ACEA).</li>
<li><strong>Premier démarrage et contrôle du voyant de pression</strong> : démarrer le moteur à l'extérieur, loin des portes et des fenêtres, jamais dans un garage, même porte ouverte, et s'assurer que le voyant de pression d'huile (voyant rouge en forme de lampe à huile) s'éteint dans les 3 à 5 secondes après le démarrage. Un voyant persistant indique un niveau insuffisant ou un problème de pression nécessitant un arrêt immédiat du moteur.</li>
<li><strong>Contrôle du sol, moteur arrêté</strong> : après 2 minutes au ralenti, arrêter le moteur et regarder le sol sous le carter. Aucune goutte d'huile ne doit être tombée. Une fuite active nécessite un arrêt immédiat. Si une goutte est tombée, ne redémarrez pas et faites reprendre le montage. Ne vous glissez jamais sous une voiture dont le moteur tourne, même sur chandelles. Ne faites jamais tourner le moteur dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.</li>
<li><strong>Contrôle du niveau après le premier trajet</strong> : après 10 à 20 km de conduite, revérifier le niveau d'huile à froid pour s'assurer que la consommation reste nulle et que le nouveau bouchon maintient parfaitement l'étanchéité.</li>
</ul>$sec_txt$,
     $sec_txt$<p>Après la repose du bouchon de vidange et le remplissage d'huile, l'atelier fait les vérifications suivantes avant de remettre le véhicule en circulation.</p>
<ul>
<li><strong>Absence de fuite, moteur arrêté</strong> : avant de démarrer, contrôler visuellement le bouchon. Avant de regarder sous la voiture, l'immobiliser et la faire soutenir aux points prescrits sur un pont ou des chandelles adaptés. Ne jamais passer dessous sur un simple cric. Aucun suintement d'huile ne doit être visible autour du bouchon ou le long du carter.</li>
<li><strong>Niveau d'huile</strong> : le contrôler selon la méthode prévue pour le véhicule. À la jauge, il doit se situer entre les repères MIN et MAX. Compléter si nécessaire avec l'huile prescrite par le constructeur (viscosité et norme).</li>
<li><strong>Premier démarrage</strong> : démarrer le moteur à l'extérieur, loin des portes et des fenêtres, jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Si le voyant de pression d'huile reste allumé ou si une fuite apparaît, couper immédiatement le moteur et ne pas redémarrer avant contrôle et correction.</li>
<li><strong>Contrôle du sol, moteur arrêté</strong> : arrêter le moteur, puis regarder le sol sous le carter. Si une goutte est tombée, ne pas redémarrer et faire reprendre le montage. Ne jamais se glisser sous une voiture dont le moteur tourne, même sur chandelles.</li>
<li><strong>Nouveau contrôle du niveau</strong> : le refaire après le premier essai, selon la méthode du constructeur, et vérifier encore l'absence de fuite.</li>
</ul>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bouchon_de_vidange_methode_atelier) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '593' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bouchon_de_vidange_methode_atelier : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bouchon_de_vidange_methode_atelier : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bouchon_de_vidange_methode_atelier LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '593' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bouchon_de_vidange_methode_atelier WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bouchon_de_vidange_methode_atelier : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '593';
  END LOOP;
END
$sec_bouchon_de_vidange_methode_atelier$;
