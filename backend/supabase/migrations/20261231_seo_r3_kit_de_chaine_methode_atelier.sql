-- =============================================================================
-- Migration : Kit de chaîne de distribution, page conseils R3, méthode complète, travail à confier à un atelier
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1389, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Demande de Fafa du 31 déc. 2026 : expliquer la méthode, confirmer « professionnel, en atelier ».
-- Les consignes de sécurité déjà en base gardent chaque condition et chaque interdiction.
-- RETOUR : 20261231_seo_r3_kit_de_chaine_methode_atelier.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_kit_de_chaine_methode_atelier$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_kit_de_chaine_methode_atelier (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_kit_de_chaine_methode_atelier (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('601', 'S4_DEPOSE', '1cfac9f4db84357259029ed65427cd82', 'acde6a6d37f3a6ef0a424b7335b705a5', 1,
     $sec_txt$<p>Pour changer une chaîne de distribution, on ouvre le carter, on cale le moteur avec ses outils de blocage, on bloque le tendeur, puis on retire la chaîne et ses guides. La notice de votre moteur passe avant les étapes ci-dessous. Sans cette notice ni les outils de calage, ne commencez pas.</p>
<p>Confiez ce travail à un professionnel si la chaîne est du côté de la boîte de vitesses, si elle a sauté ou cassé, ou si vous n'avez pas de quoi lever la voiture et soutenir le moteur en sécurité.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement, coupez le contact et retirez la clé. Le moteur ou son ventilateur ne doit pas pouvoir démarrer.</li>
<li>Laissez refroidir le moteur complètement. Débranchez la batterie comme le demande la notice, en commençant par la borne négative. Mettez des gants et des lunettes de protection.</li>
<li>Calez les roues, desserrez un peu les vis de la roue à retirer, puis levez la voiture aux points prévus par la notice. Posez-la sur des chandelles. Ne vous glissez jamais sous une voiture tenue par un cric seul.</li>
<li>Retirez la roue, le pare-boue et la protection sous le moteur, si la notice le demande.</li>
<li>Placez un bac sous le bouchon de vidange et videz l'huile du moteur.</li>
<li>Si la pompe à eau doit être retirée, videz aussi le circuit de refroidissement, moteur froid. Récupérez le liquide dans un autre bac. Il est toxique : gardez-le loin des enfants et des animaux.</li>
<li>Photographiez le trajet de la <a href="/blog-pieces-auto/conseils/courroie-d-accessoire">courroie d'accessoire</a>. Relâchez son tendeur lentement, avec l'outil prévu, puis retirez-la avec les pièces qui gênent l'accès.</li>
<li>S'il faut démonter un <a href="/blog-pieces-auto/conseils/support-moteur">support moteur</a>, faites d'abord soutenir le moteur avec les outils et aux points prévus par le constructeur. Il ne doit pas pouvoir bouger. Sans procédure adaptée, confiez l'intervention à un atelier.</li>
<li>Repérez la vis de la <a href="/blog-pieces-auto/conseils/poulie-vilebrequin">poulie de vilebrequin</a>. Sur certains moteurs, desserrer cette vis peut décaler la distribution. Avant tout desserrage, suivez l'ordre de calage et d'immobilisation prescrit pour votre moteur. Utilisez l'outil de maintien prévu pour reprendre l'effort de desserrage. N'utilisez pas les piges de calage à sa place. Si le maintien du pignon n'est pas garanti, ne desserrez pas la vis et ne faites pas tourner le moteur. Confiez l'intervention à un professionnel. Retirez la poulie seulement au moment prévu par la notice.</li>
<li>Retirez les vis du carter de distribution en notant leur place, puis décollez-le sans rayer les surfaces de joint.</li>
<li>Placez le moteur au point de calage au moment et de la façon prévus par la notice, pignon de vilebrequin maintenu comme prescrit. Ensuite, photographiez les repères de la chaîne et des pignons.</li>
<li>Mettez en place les outils de blocage prévus pour ce moteur. Des traits de peinture ne les remplacent pas.</li>
<li>Repoussez le piston du tendeur comme l'indique la notice et bloquez-le avec sa goupille. Allez-y doucement : son ressort peut se détendre d'un coup. Retirez ensuite le tendeur.</li>
<li>Desserrez les vis des pignons à changer avec l'outil de maintien prévu. Retirez enfin la chaîne, ces pignons et les guides.</li>
</ol>
<p>Une fois la chaîne retirée, ne tournez plus ni le vilebrequin ni l'arbre à cames : les soupapes pourraient toucher les pistons.</p>
<p><b>Un guide est cassé ?</b> Cherchez tous ses morceaux dans le <a href="/blog-pieces-auto/conseils/carter-d-huile">carter d'huile</a>, la crépine de la pompe à huile et le filtre. Ils pourraient empêcher l'huile de passer.</p>
<p>Versez l'huile usagée dans un bidon fermé, puis portez-la en déchetterie avec l'ancien filtre. Ne la jetez jamais dans la nature ni à l'égout.</p>$sec_txt$,
     $sec_txt$<p><strong>À faire par un professionnel, en atelier.</strong> Pour changer une chaîne de distribution, l'atelier ouvre le carter, cale le moteur avec ses outils de blocage, bloque le tendeur, puis retire la chaîne et ses guides. La notice du moteur passe avant les étapes ci-dessous. Sans cette notice ni les outils de calage, ne pas commencer.</p>
<p>Si la chaîne se trouve côté boîte, suivre la procédure d'accès du constructeur pour ce moteur. Si elle exige la dépose de la boîte ou du moteur, immobiliser le véhicule et soutenir les ensembles concernés avec l'outillage et aux points prévus avant de desserrer leurs supports. Sans cette procédure et ces moyens, ne pas commencer. Si la chaîne a sauté ou cassé, faire contrôler les soupapes et les pistons avant de remonter.</p>
<ol>
<li>Garer la voiture sur un sol plat, serrer le frein de stationnement, couper le contact et retirer la clé. Le moteur ou son ventilateur ne doit pas pouvoir démarrer.</li>
<li>Laisser refroidir le moteur complètement. Débrancher la batterie comme le demande la notice, en commençant par la borne négative. Mettre des gants et des lunettes de protection.</li>
<li>Caler les roues, desserrer un peu les vis de la roue à retirer, puis lever la voiture aux points prévus par la notice. La poser sur des chandelles. Ne jamais se glisser sous une voiture tenue par un cric seul.</li>
<li>Retirer la roue, le pare-boue et la protection sous le moteur, si la notice le demande.</li>
<li>Placer un bac sous le bouchon de vidange et vider l'huile du moteur.</li>
<li>Si la pompe à eau doit être retirée, vider aussi le circuit de refroidissement, moteur froid. Récupérer le liquide dans un autre bac. Il est toxique : le garder loin des enfants et des animaux.</li>
<li>Photographier le trajet de la <a href="/blog-pieces-auto/conseils/courroie-d-accessoire">courroie d'accessoire</a>. Relâcher son tendeur lentement, avec l'outil prévu, puis la retirer avec les pièces qui gênent l'accès.</li>
<li>S'il faut démonter un <a href="/blog-pieces-auto/conseils/support-moteur">support moteur</a>, faire d'abord soutenir le moteur avec les outils et aux points prévus par le constructeur. Il ne doit pas pouvoir bouger. Sans procédure adaptée, confier le véhicule à un atelier équipé pour cette opération.</li>
<li>Repérer la vis de la <a href="/blog-pieces-auto/conseils/poulie-vilebrequin">poulie de vilebrequin</a>. Sur certains moteurs, desserrer cette vis peut décaler la distribution. Avant tout desserrage, suivre l'ordre de calage et d'immobilisation prescrit pour ce moteur. Utiliser l'outil de maintien prévu pour reprendre l'effort de desserrage. Ne pas utiliser les piges de calage à sa place. Si le maintien du pignon n'est pas garanti, ne pas desserrer la vis et ne pas faire tourner le moteur. Confier le véhicule à un atelier équipé pour cette opération. Retirer la poulie seulement au moment prévu par la notice.</li>
<li>Retirer les vis du carter de distribution en notant leur place, puis le décoller sans rayer les surfaces de joint.</li>
<li>Placer le moteur au point de calage au moment et de la façon prévus par la notice, pignon de vilebrequin maintenu comme prescrit. Ensuite, photographier les repères de la chaîne et des pignons.</li>
<li>Mettre en place les outils de blocage prévus pour ce moteur. Des traits de peinture ne les remplacent pas.</li>
<li>Repousser le piston du tendeur comme l'indique la notice et le bloquer avec sa goupille. Procéder doucement : son ressort peut se détendre d'un coup. Retirer ensuite le tendeur.</li>
<li>Desserrer les vis des pignons à changer avec l'outil de maintien prévu. Retirer enfin la chaîne, ces pignons et les guides.</li>
</ol>
<p>Une fois la chaîne retirée, ne plus tourner ni le vilebrequin ni l'arbre à cames : les soupapes pourraient toucher les pistons.</p>
<p><b>Un guide est cassé ?</b> Chercher tous ses morceaux dans le <a href="/blog-pieces-auto/conseils/carter-d-huile">carter d'huile</a>, la crépine de la pompe à huile et le filtre. Ils pourraient empêcher l'huile de passer.</p>
<p>Verser l'huile usagée dans un bidon fermé, puis la porter en déchetterie avec l'ancien filtre. Ne jamais la jeter dans la nature ni à l'égout.</p>$sec_txt$),
    ('602', 'S4_REPOSE', 'b110f014541264335a71e698fa4f5696', '8771902685118882906928d4a8eff8f3', 1,
     $sec_txt$<p>Remontez toutes les pièces du kit dans l'ordre de la notice, puis contrôlez le calage avant de refermer le carter. Serrez chaque vis au couple indiqué pour votre moteur, avec une clé dynamométrique.</p>
<ol>
<li>Comparez les pièces neuves avec les anciennes : largeur et nombre de maillons de la chaîne, forme des guides, du tendeur et des pignons. Si une pièce diffère, ne la montez pas.</li>
<li>Nettoyez le carter d'huile et la crépine. Vérifiez que les passages d'huile de la chaîne et du tendeur ne sont pas bouchés. Aucun morceau d'ancien guide ne doit rester dans le moteur.</li>
<li>Montez les guides neufs. Ne réutilisez ni les anciens guides ni l'ancien tendeur.</li>
<li>Huilez légèrement la chaîne, les pignons et les guides avec le produit indiqué par la notice.</li>
<li>Vérifiez que les outils de blocage sont en place et que rien n'a bougé.</li>
<li>Posez la chaîne avec les pignons. Placez les maillons repères, souvent colorés, en face des repères des pignons.</li>
<li>Montez le tendeur neuf avec sa goupille, puis serrez ses vis. Retirez ensuite la goupille : le tendeur vient appuyer sur la chaîne.</li>
<li>Serrez les vis des pignons en les tenant avec l'outil de maintien prévu, jamais avec les outils de calage. Montez des vis neuves si la notice le demande.</li>
<li>Retirez tous les outils de blocage au moment prévu par la notice.</li>
<li>Ne faites tourner le moteur à la main que lorsque la procédure du constructeur le prévoit et que le pignon est maintenu comme prescrit. Suivez cette procédure pour contrôler le calage. En cas de résistance anormale, arrêtez sans forcer.</li>
<li>Contrôlez de nouveau le calage comme l'indique la notice. Les outils de blocage doivent se remettre sans forcer. Sinon, reprenez la pose de la chaîne.</li>
<li>Retirez encore une fois les outils de blocage. Nettoyez les surfaces de joint, puis remontez le carter de distribution avec un joint neuf ou la pâte à joint demandée. Serrez ses vis peu à peu, dans l'ordre de la notice.</li>
<li>Remontez la poulie de vilebrequin dans l'ordre de la notice et changez sa vis si la notice le demande. Si la <a href="/blog-pieces-auto/conseils/pompe-a-eau">pompe à eau</a> a été retirée, remontez-la avec un joint neuf.</li>
<li>Remontez le support moteur, la courroie d'accessoire et les protections. Remontez la roue, reposez la voiture au sol, puis serrez les vis de roue au couple indiqué.</li>
<li>Montez un <a href="/blog-pieces-auto/conseils/filtre-a-huile">filtre à huile</a> neuf et un joint de bouchon de vidange neuf. Versez l'huile demandée par le constructeur, puis contrôlez le niveau.</li>
<li>Si le circuit de refroidissement a été vidé, remplissez-le avec le liquide prévu par le constructeur, puis purgez l'air comme l'indique la notice.</li>
<li>Rebranchez la batterie, borne positive d'abord.</li>
</ol>$sec_txt$,
     $sec_txt$<p><strong>À faire par un professionnel, en atelier.</strong> Remonter toutes les pièces du kit dans l'ordre de la notice, puis contrôler le calage avant de refermer le carter. Serrer chaque vis au couple indiqué pour ce moteur, avec une clé dynamométrique.</p>
<ol>
<li>Comparer les pièces neuves avec les anciennes : largeur et nombre de maillons de la chaîne, forme des guides, du tendeur et des pignons. Si une pièce diffère, ne pas la monter.</li>
<li>Nettoyer le carter d'huile et la crépine. Vérifier que les passages d'huile de la chaîne et du tendeur ne sont pas bouchés. Aucun morceau d'ancien guide ne doit rester dans le moteur.</li>
<li>Monter les guides neufs. Ne réutiliser ni les anciens guides ni l'ancien tendeur.</li>
<li>Huiler légèrement la chaîne, les pignons et les guides avec le produit indiqué par la notice.</li>
<li>Vérifier que les outils de blocage sont en place et que rien n'a bougé.</li>
<li>Poser la chaîne avec les pignons. Placer les maillons repères, souvent colorés, en face des repères des pignons.</li>
<li>Monter le tendeur neuf avec sa goupille, puis serrer ses vis. Retirer ensuite la goupille : le tendeur vient appuyer sur la chaîne.</li>
<li>Serrer les vis des pignons en les tenant avec l'outil de maintien prévu, jamais avec les outils de calage. Monter des vis neuves si la notice le demande.</li>
<li>Retirer tous les outils de blocage au moment prévu par la notice.</li>
<li>Ne faire tourner le moteur à la main que lorsque la procédure du constructeur le prévoit et que le pignon est maintenu comme prescrit. Suivre cette procédure pour contrôler le calage. En cas de résistance anormale, arrêter sans forcer.</li>
<li>Contrôler de nouveau le calage comme l'indique la notice. Les outils de blocage doivent se remettre sans forcer. Sinon, reprendre la pose de la chaîne.</li>
<li>Retirer encore une fois les outils de blocage. Nettoyer les surfaces de joint, puis remonter le carter de distribution avec un joint neuf ou la pâte à joint demandée. Serrer ses vis peu à peu, dans l'ordre de la notice.</li>
<li>Remonter la poulie de vilebrequin dans l'ordre de la notice et changer sa vis si la notice le demande. Si la <a href="/blog-pieces-auto/conseils/pompe-a-eau">pompe à eau</a> a été retirée, la remonter avec un joint neuf.</li>
<li>Remonter le support moteur, la courroie d'accessoire et les protections. Remonter la roue, reposer la voiture au sol, puis serrer les vis de roue au couple indiqué.</li>
<li>Monter un <a href="/blog-pieces-auto/conseils/filtre-a-huile">filtre à huile</a> neuf et un joint de bouchon de vidange neuf. Verser l'huile demandée par le constructeur, puis contrôler le niveau.</li>
<li>Si le circuit de refroidissement a été vidé, le remplir avec le liquide prévu par le constructeur, puis purger l'air comme l'indique la notice.</li>
<li>Rebrancher la batterie, borne positive d'abord.</li>
</ol>$sec_txt$),
    ('conseil-1389-S8-1771439220251', 'S8', '6e130b790c9c72fdbfbc4e6b679534d4', 'a223eca5ba04644e92c88675d457503a', 1,
     $sec_txt$<p>Seulement avec de l'expérience, la notice du moteur, ses outils de calage et une clé dynamométrique. Sinon, confiez-le à un professionnel : un mauvais calage peut abîmer le moteur dès le démarrage.</p>$sec_txt$,
     $sec_txt$<p>Non, ce travail est à faire par un professionnel, en atelier. Il faut la notice du moteur, ses outils de calage et une clé dynamométrique. Un mauvais calage peut abîmer le moteur dès le démarrage. La méthode est expliquée étape par étape sur cette page.</p>$sec_txt$),
    ('conseil-1389-S6', 'S6', '1ff6481859e9fb83854a0f9d136b44ff', '5f7c181142f39036251be8836074e508', 1,
     $sec_txt$<p>Contrôlez le calage et les niveaux avant de démarrer, puis le bruit et les fuites, dans cet ordre :</p>
<ol>
<li><b>Moteur arrêté</b> : le calage a été contrôlé selon la procédure du constructeur, les carters sont remontés et aucun outil ne reste dans le compartiment moteur.</li>
<li><b>Niveaux</b> : l'huile est entre les repères MIN et MAX, et le liquide de refroidissement est au bon niveau.</li>
<li><b>Circuit d'huile</b> : si la notice demande une méthode pour remettre l'huile sous pression avant le démarrage, suivez-la.</li>
<li><b>Démarrage</b> : à l'extérieur, loin des portes et des fenêtres, boîte au point mort et frein serré, démarrez le moteur. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Gardez les mains, les cheveux et les vêtements loin des courroies et du ventilateur.</li>
<li><b>Voyant de pression d'huile</b> : il doit s'éteindre rapidement. S'il reste allumé, coupez aussitôt le moteur.</li>
<li><b>Bruit</b> : un cognement bref peut s'entendre au premier démarrage, le temps que l'huile remplisse le tendeur. S'il continue, coupez le moteur et reprenez le contrôle de la chaîne et du tendeur.</li>
<li><b>Voyant moteur</b> : il s'éteint après le démarrage. S'il reste allumé, coupez le moteur et faites lire les codes de panne.</li>
<li><b>Fuites</b> : si vous voyez de l'huile ou du liquide couler, coupez aussitôt le moteur, sans attendre qu'il chauffe. Pour rechercher une fuite, immobilisez la voiture et coupez le moteur. Depuis le côté, regardez le sol sous la voiture sans vous glisser dessous. Contrôlez visuellement le pourtour du carter de distribution sans toucher aux pièces chaudes ni vous approcher du ventilateur. En cas de fuite, ne redémarrez pas et faites contrôler le moteur. Ne vous glissez jamais sous une voiture dont le moteur tourne.</li>
<li><b>Moteur refroidi</b> : contrôlez de nouveau les niveaux et complétez si besoin. N'ouvrez jamais le bouchon du circuit de refroidissement à chaud.</li>
<li><b>Roue</b> : vérifiez que ses vis sont serrées au couple indiqué.</li>
<li><b>Carnet d'entretien</b> : notez la date, le kilométrage et les pièces changées.</li>
</ol>
<p>Terminez par un court essai sur route. Au moindre bruit anormal, arrêtez-vous à l'abri, coupez le moteur et faites contrôler la distribution.</p>$sec_txt$,
     $sec_txt$<p>L'atelier contrôle le calage et les niveaux avant de démarrer, puis le bruit et les fuites, dans cet ordre :</p>
<ol>
<li><b>Moteur arrêté</b> : le calage a été contrôlé selon la procédure du constructeur, les carters sont remontés et aucun outil ne reste dans le compartiment moteur.</li>
<li><b>Niveaux</b> : l'huile est entre les repères MIN et MAX, et le liquide de refroidissement est au bon niveau.</li>
<li><b>Circuit d'huile</b> : si la notice demande une méthode pour remettre l'huile sous pression avant le démarrage, la suivre.</li>
<li><b>Démarrage</b> : à l'extérieur, loin des portes et des fenêtres, boîte au point mort et frein serré, démarrer le moteur. Ne jamais le faire dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Garder les mains, les cheveux et les vêtements loin des courroies et du ventilateur.</li>
<li><b>Voyant de pression d'huile</b> : il doit s'éteindre rapidement. S'il reste allumé, couper aussitôt le moteur.</li>
<li><b>Bruit</b> : un cognement bref peut s'entendre au premier démarrage, le temps que l'huile remplisse le tendeur. S'il continue, couper le moteur et reprendre le contrôle de la chaîne et du tendeur.</li>
<li><b>Voyant moteur</b> : il s'éteint après le démarrage. S'il reste allumé, couper le moteur et faire lire les codes de panne.</li>
<li><b>Fuites</b> : si de l'huile ou du liquide coule, couper aussitôt le moteur, sans attendre qu'il chauffe. Pour rechercher une fuite, immobiliser la voiture et couper le moteur. Depuis le côté, regarder le sol sous la voiture sans se glisser dessous. Contrôler visuellement le pourtour du carter de distribution sans toucher aux pièces chaudes ni s'approcher du ventilateur. En cas de fuite, ne pas redémarrer et faire contrôler le moteur. Ne jamais se glisser sous une voiture dont le moteur tourne.</li>
<li><b>Moteur refroidi</b> : contrôler de nouveau les niveaux et compléter si besoin. Ne jamais ouvrir le bouchon du circuit de refroidissement à chaud.</li>
<li><b>Roue</b> : vérifier que ses vis sont serrées au couple indiqué.</li>
<li><b>Carnet d'entretien</b> : noter la date, le kilométrage et les pièces changées.</li>
</ol>
<p>L'atelier ne fait un court essai sur route que si tous les contrôles sont conformes et qu'aucune anomalie ne subsiste. Au moindre bruit anormal, s'arrêter à l'abri, couper le moteur et faire contrôler la distribution.</p>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_de_chaine_methode_atelier) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1389' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_kit_de_chaine_methode_atelier : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_kit_de_chaine_methode_atelier : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_de_chaine_methode_atelier LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1389' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_kit_de_chaine_methode_atelier WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_kit_de_chaine_methode_atelier : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1389';
  END LOOP;
END
$sec_kit_de_chaine_methode_atelier$;
