-- =============================================================================
-- Migration : Chaîne de distribution, page conseils R3, méthode complète, travail à confier à un atelier
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1123, 5 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Demande de Fafa du 31 déc. 2026 : expliquer la méthode, confirmer « professionnel, en atelier ».
-- Les consignes de sécurité déjà en base gardent chaque condition et chaque interdiction.
-- RETOUR : 20261231_seo_r3_chaine_de_distribution_methode_atelier.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_chaine_de_distribution_methode_atelier$
DECLARE
  v_total constant integer := 5;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_chaine_de_distribution_methode_atelier (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_chaine_de_distribution_methode_atelier (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('537', 'S4_DEPOSE', '2c64cddc648a125993811128113f19dd', 'fe0b0259d77d3cc90e8b63ab339012bd', 1,
     $sec_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/chaine-de-distribution">fiche technique Chaîne de distribution</a> pour connaître les spécifications.</p>
Note&nbsp;: la méthode de&nbsp;<b>démontage remontage d'un kit chaîne de distribution</b>&nbsp;change d'un moteur à un autre dans ce cas il faut se référer à la revue technique de votre véhicule.<br>-&nbsp;<b>Débranchez la batterie</b>.<br>- Moteur complètement froid, vidanger l'huile moteur et le liquide de refroidissement.<br>- Démontez toutes les pièces nécessaires pour faciliter l'accès à la chaîne de distribution (<b><a href="/pieces/filtre-a-air-8.html">filtre à air #LinkGamme_8#</a></b>,&nbsp;<b><a href="/pieces/turbo-2234.html">turbo</a></b>?).<br>- Levez le véhicule et posez-le sur des chandelles, aux points prévus par le constructeur.<br>- Démontez la roue.<br>- Démontez le pare-boue.<br>-&nbsp;<b><a href="/pieces/courroie-d-accessoire-10.html">Démontez la courroie d'accessoires</a></b>.<br>-&nbsp;<b><a href="/pieces/poulie-tendeur-de-courroie-d-accessoire-310.html">Démontez le galet tendeur de la courroie d'accessoires</a></b>.<br>-&nbsp;<b><a href="/pieces/pompe-a-eau-1260.html">Démontez la pompe à eau #LinkGamme_1260#</a></b>.<br>- Repérez la vis de la <b><a href="/pieces/poulie-vilebrequin-3213.html">poulie de vilebrequin</a></b>. Sur certains moteurs, desserrer cette vis peut décaler la distribution. Avant tout desserrage, suivez l'ordre de calage et d'immobilisation prescrit pour votre moteur. Utilisez l'outil de maintien prévu pour reprendre l'effort de desserrage. N'utilisez pas les piges de calage à sa place. Si le maintien du pignon n'est pas garanti, ne desserrez pas la vis et ne faites pas tourner le moteur. Confiez l'intervention à un professionnel. Suivez l'ordre de la notice, même s'il est différent de cette liste. Retirez la poulie seulement au moment qu'elle prévoit.<br>- Roue déposée, maintenez le véhicule sur des appuis sûrs aux points prescrits. Ne le reposez pas au sol sans sa roue. Si la hauteur doit changer, confiez cette opération à un atelier équipé.<br>- Immobilisez l'arbre à cames à l'aide d'une pige de blocage appropriée.<br>- Immobilisez le vilebrequin à l'aide d'une pige de blocage appropriée.<br>- Desserrez les fixations du carter de&nbsp;<b>kit chaîne de distribution</b>.<br>- Démontez le carter de&nbsp;<b>kit chaîne de distribution</b>.<br>- Poussez et verrouillez le&nbsp;<b>tendeur de chaîne de distribution</b>.<br>-&nbsp;<b>Démontez le tendeur de chaîne de distribution</b>.<br>-&nbsp;<b><a href="/pieces/poulie-d-arbre-a-came-1067.html">Immobilisez la poulie d'arbre à cames</a></b>&nbsp;avec un outil approprié.<br>- Desserrez la&nbsp;<b><a href="/pieces/poulie-d-arbre-a-came-1067.html">fixation de la poulie d'arbre à cames</a></b>.<br>- Démontez l'<b><a href="/pieces/poulie-d-arbre-a-came-1067.html">outil de blocage de la poulie d'arbre à cames</a></b>.<br>- Desserrez la fixation de la&nbsp;<b>roue dentée de vilebrequin</b> au moment prévu par la notice, en retenant la roue avec l'outil de maintien prévu. La pige de calage sert au positionnement. Pour desserrer ou serrer, utilisez l'outil de maintien prévu par le constructeur. Sans cet outil, confiez l'intervention à un professionnel.<br>-&nbsp;<b><a href="/pieces/chaine-de-distribution-1123.html">Démontez la chaîne de distribution</a></b>&nbsp;avec la&nbsp;<b>poulie d'arbre à cames</b>&nbsp;et la&nbsp;<b>roue dentée de vilebrequin</b>.$sec_txt$,
     $sec_txt$<p><strong>À faire par un professionnel, en atelier.</strong> La méthode change d'un moteur à un autre. Suivre l'ordre de la notice, même s'il est différent de cette liste. Sans cette notice ni les outils de calage, ne pas commencer.</p>
<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/chaine-de-distribution">fiche technique Chaîne de distribution</a> pour connaître les spécifications.</p>
<ol>
<li><b>Immobiliser la voiture</b> sur un sol plat et stable, contact coupé. <b>Débrancher la batterie</b>, borne négative d'abord.</li>
<li><b>Lever la voiture.</b> Caler les roues qui restent au sol, lever le véhicule et le poser sur des chandelles, aux points prévus par le constructeur. Ne jamais travailler dessous s'il tient avec le cric seul.</li>
<li><b>Démonter la roue et le pare-boue.</b> Roue déposée, maintenir le véhicule sur des appuis sûrs aux points prescrits. Ne pas le reposer au sol sans sa roue. Si la hauteur doit changer, confier cette opération à un atelier équipé.</li>
<li><b>Vidanger</b> l'huile moteur et le liquide de refroidissement, moteur complètement froid.</li>
<li><b>Dégager l'accès</b> selon le moteur : <b><a href="/pieces/filtre-a-air-8.html">filtre à air</a></b>, <b><a href="/pieces/turbo-2234.html">turbo</a></b>, <b><a href="/pieces/courroie-d-accessoire-10.html">courroie d'accessoires</a></b>, son <b><a href="/pieces/poulie-tendeur-de-courroie-d-accessoire-310.html">galet tendeur</a></b> et la <b><a href="/pieces/pompe-a-eau-1260.html">pompe à eau</a></b>.</li>
<li><b>Caler le moteur</b> au moment prévu par la notice. Immobiliser l'arbre à cames et le vilebrequin, chacun avec la pige de blocage prévue. La pige de calage sert au positionnement, jamais à retenir l'effort d'une vis.</li>
<li><b>Retirer la <a href="/pieces/poulie-vilebrequin-3213.html">poulie de vilebrequin</a></b> seulement au moment prévu par la notice. Sur certains moteurs, desserrer sa vis peut décaler la distribution. Avant tout desserrage, suivre l'ordre de calage et d'immobilisation prescrit pour ce moteur. Utiliser l'outil de maintien prévu pour reprendre l'effort de desserrage. Ne pas utiliser les piges de calage à sa place. Si le maintien du pignon n'est pas garanti, ne pas desserrer la vis et ne pas faire tourner le moteur. Confier le véhicule à un atelier équipé pour cette opération.</li>
<li><b>Ouvrir le carter de distribution.</b> Desserrer ses fixations en notant leur place, puis le retirer.</li>
<li><b>Bloquer le tendeur de chaîne.</b> Le pousser, le verrouiller, puis le démonter.</li>
<li><b>Desserrer la <a href="/pieces/poulie-d-arbre-a-came-1067.html">poulie d'arbre à cames</a></b> en l'immobilisant avec l'outil approprié, puis retirer cet outil.</li>
<li><b>Desserrer la roue dentée de vilebrequin</b> au moment prévu par la notice, en retenant la roue avec l'outil de maintien prévu. Sans cet outil, confier le véhicule à un atelier équipé pour cette opération.</li>
<li><b>Retirer la <a href="/pieces/chaine-de-distribution-1123.html">chaîne de distribution</a></b> avec la poulie d'arbre à cames et la roue dentée de vilebrequin. Ensuite, ne plus tourner ni le vilebrequin ni l'arbre à cames : les soupapes pourraient toucher les pistons.</li>
</ol>$sec_txt$),
    ('538', 'S4_REPOSE', '5d3a2e21e53f02c44db0ee90a3a9852c', '52db2c7ad17ca682d9ab0d5f3f4467f9', 1,
     $sec_txt$<p>Le remontage d'une chaîne de distribution est une opération de haute précision qui conditionne le calage moteur. Une erreur de repère d'un seul maillon provoque un décalage d'allumage et d'injection qui peut, sur les moteurs à pistons interférents, entraîner une collision soupapes-pistons dès le premier démarrage. Travaillez avec le schéma de calage du constructeur sous les yeux.</p>
<ol>
  <li>Vérifiez que la <b>chaîne de distribution neuve</b> est identique à celle démontée : nombre de maillons, pas de chaîne, largeur. Une chaîne avec un pas différent refuse de s'engrener correctement sur les pignons.</li>
  <li>Contrôlez le bon fonctionnement des <b>glissières de chaîne</b> et remplacez-les si elles présentent une usure visible (rainures profondes, craquelures). Des glissières usées détruisent une chaîne neuve en moins de 20 000 km.</li>
  <li>Contrôlez le bon fonctionnement du <b>pulvérisateur d'huile</b> (gicleur de lubrification de chaîne). Dégorgez le gicleur à l'air comprimé si nécessaire. Sans lubrification, la chaîne s'allonge prématurément.</li>
  <li>Remontez la <b>chaîne de distribution</b> avec la <b>poulie d'arbre à cames</b> et la <b>roue dentée de vilebrequin</b> en respectant scrupuleusement les <b>repères de calage constructeur</b>. Ne serrez pas encore les fixations des pignons.</li>
  <li>Remontez le <b>tendeur de chaîne</b> et serrez ses fixations au couple prescrit. Vérifiez que la goupille de blocage est encore en place pour maintenir le tendeur comprimé pendant le montage.</li>
  <li>Immobilisez la <b>poulie d'arbre à cames</b> avec l'outil de blocage approprié. Serrez la fixation de la poulie au couple prescrit, puis démontez l'outil de blocage. Serrez ensuite la fixation de la <b>roue dentée de vilebrequin</b> en retenant la roue avec l'outil de maintien prévu, jamais avec une pige de calage.</li>
  <li>Retirez la <b>goupille d'immobilisation du tendeur de chaîne</b> pour libérer la tension automatique. Le tendeur doit prendre appui progressivement sur la chaîne — un claquement sec indique un tendeur défaillant à remplacer immédiatement.</li>
  <li>Changez le <b>joint d'étanchéité du carter de distribution</b>. Nettoyez les faces de joint à la pierre plate. Appliquez de la pâte à joint si prescrit par le constructeur, en cordon continu sans interruption.</li>
  <li>Remontez le <b>carter de distribution</b>, puis la <b>poulie de vilebrequin</b>, la <b>pompe à eau</b>, le <b>galet tendeur de courroie d'accessoires</b> et la <b>courroie d'accessoires</b> dans l'ordre inverse de la dépose. Serrez chaque fixation au couple prescrit.</li>
  <li>Remontez la roue et toutes les pièces déposées pour accéder à la distribution. <b>Rebranchez la batterie</b>. Remplissez l'huile moteur avec le grade et la norme prescrits, puis remplissez et purgez le liquide de refroidissement. Contrôlez le calage selon la procédure du constructeur avant de démarrer. Démarrez le moteur à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Vérifiez l'absence de bruit de cliquetis et de voyant calage (codes P0016, P0017).</li>
</ol>$sec_txt$,
     $sec_txt$<p><strong>À faire par un professionnel, en atelier.</strong> Un décalage d'un seul maillon peut faire toucher les soupapes et les pistons dès le démarrage. Garder le schéma de calage du constructeur sous les yeux.</p>
<ol>
<li><b>Comparer la chaîne neuve avec l'ancienne</b> : nombre de maillons, pas et largeur. Si elle diffère, ne pas la monter.</li>
<li><b>Contrôler les glissières de chaîne et le tendeur.</b> Remplacer ceux qui sont usés, et toutes les pièces fournies dans le kit.</li>
<li><b>Contrôler le pulvérisateur d'huile</b> de la chaîne. S'il est bouché, le nettoyer selon la méthode du constructeur ou le remplacer.</li>
<li><b>Poser la chaîne</b> avec la poulie d'arbre à cames et la roue dentée de vilebrequin, en face des <b>repères de calage</b> du constructeur. Ne pas encore serrer les fixations des pignons.</li>
<li><b>Monter le tendeur</b>, goupille de blocage en place, et serrer ses fixations au couple prescrit. Retirer ensuite la goupille au moment prévu par la notice : le tendeur vient appuyer sur la chaîne.</li>
<li><b>Serrer les pignons.</b> Immobiliser la poulie d'arbre à cames avec l'outil approprié, serrer sa fixation au couple prescrit, puis retirer l'outil. Serrer ensuite la fixation de la roue dentée de vilebrequin en retenant la roue avec l'outil de maintien prévu, jamais avec une pige de calage. Monter des vis neuves si la notice le demande.</li>
<li><b>Contrôler le calage avant de refermer.</b> Retirer les piges au moment prévu par la notice. Ne faire tourner le moteur à la main que lorsque la procédure du constructeur le prévoit et que le pignon est maintenu comme prescrit. En cas de résistance anormale, arrêter sans forcer. Les piges doivent se remettre sans forcer, puis être retirées.</li>
<li><b>Refermer le carter de distribution.</b> Nettoyer les faces de joint sans les rayer, puis monter un joint neuf ou la pâte à joint prescrite.</li>
<li><b>Remonter les autres pièces</b> dans l'ordre de la notice : poulie de vilebrequin, pompe à eau, galet tendeur et courroie d'accessoires, pare-boue et roue. Serrer chaque fixation au couple prescrit.</li>
<li><b>Refaire les niveaux.</b> Remplir d'huile moteur du grade et de la norme prescrits, avec un filtre neuf. Remplir et purger le circuit de refroidissement.</li>
<li><b>Démarrer et contrôler.</b> Vérifier que tous les outils sont retirés, rebrancher la batterie, puis démarrer le moteur à l'extérieur, loin des portes et des fenêtres. Ne jamais le faire dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Un bruit bref peut s'entendre, le temps que l'huile arrive au tendeur. S'il continue, ou si un voyant reste allumé, couper le moteur et reprendre le contrôle.</li>
</ol>$sec_txt$),
    ('conseil-1123-S5-1771509096304', 'S5', 'bd27aad0076d92c70520a7a55d7c4dc4', 'fca5f2875d7fc81b8fc3a551fefdfa5b', 1,
     $sec_txt$<td>Procurer les broches de calage et verrous PMH adaptés au moteur avant toute intervention</td>$sec_txt$,
     $sec_txt$<td>Confier le travail à un atelier équipé des outils de calage prévus pour ce moteur</td>$sec_txt$),
    ('conseil-1123-S5-1771509096304', 'S5', 'bd27aad0076d92c70520a7a55d7c4dc4', 'fca5f2875d7fc81b8fc3a551fefdfa5b', 2,
     $sec_txt$<td>Dégorger le gicleur à l'air comprimé et vérifier son débit avant de refermer le carter</td>$sec_txt$,
     $sec_txt$<td>Contrôler le gicleur avant de refermer le carter. S'il est bouché, le nettoyer selon la méthode du constructeur ou le remplacer</td>$sec_txt$),
    ('conseil-1123-S8-1771509096399', 'S8', 'cfa39f6e00cb8be72c6c572603cac869', '29839aec328ea85d4c6d5214471fdcfb', 1,
     $sec_txt$<p>Le montage peut exiger contrôles de couple, alignement et références.</p>$sec_txt$,
     $sec_txt$<p>Non, ce travail est à faire par un professionnel, en atelier. Il faut la notice du moteur, ses outils de calage et une clé dynamométrique. Un mauvais calage peut abîmer le moteur dès le démarrage. La méthode est expliquée étape par étape sur cette page.</p>$sec_txt$),
    ('conseil-1123-S6-20260301', 'S6', 'b909b19a054378bf81dd4d2a3cdae051', '99429ac4d993aa67b1b14c63276a17a8', 1,
     $sec_txt$<p>Après le remplacement de votre chaîne de distribution, effectuez ces vérifications dans l'ordre.</p>

<ul>
  <li>Avant toute rotation du moteur, contrôlez le niveau d'huile et retirez les piges de calage au moment prévu par la notice.</li>
  <li>Avant de refermer les carters, contrôlez le calage de la distribution et l'alignement des repères sur les pignons d'arbre à cames et de vilebrequin. Ne faites tourner le moteur à la main que lorsque la procédure du constructeur le prévoit et que le pignon est maintenu comme prescrit. Suivez cette procédure pour contrôler le calage. En cas de résistance anormale, arrêtez sans forcer.</li>
  <li>Avant de démarrer, contrôlez le niveau d'huile et vérifiez que les carters sont remontés et les outils retirés. Ne faites pas tourner le moteur carter ouvert pour observer la chaîne. Confiez le contrôle du tendeur à un atelier.</li>
  <li>Vérifiez le niveau d'huile moteur avant démarrage : le tendeur hydraulique de chaîne fonctionne à la pression d'huile, un niveau trop bas perturbe son fonctionnement.</li>
  <li>Démarrez le moteur à l'extérieur, loin des portes et des fenêtres. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. Écoutez pendant 10 secondes à froid : aucun cliquetis métallique côté distribution ne doit persister au-delà des 3 premières secondes.</li>
  <li>Effacez les codes défaut OBD liés au calage (codes arbre à cames et vilebrequin) et vérifiez qu'ils ne reviennent pas après 5 minutes de fonctionnement.</li>
  <li>Contrôlez l'absence de fuite d'huile autour du carter de distribution et des joints de culasse latéraux après 15 minutes de chauffe, une fois le moteur arrêté.</li>
  <li>Effectuez un trajet de 30 minutes incluant des phases à régime moteur varié : le moteur doit répondre sans à-coup ni manque de puissance.</li>
</ul>

<p>Consultez également la page <a href="/reference-auto/chaine-de-distribution">références chaîne de distribution</a> pour identifier la pièce compatible avec votre véhicule.</p>$sec_txt$,
     $sec_txt$<p>Après le remplacement de la chaîne de distribution, l'atelier fait ces vérifications. La notice du moteur fixe leur ordre exact.</p>

<ul>
  <li><b>Calage, avant de refermer les carters</b> : contrôler l'alignement des repères sur les pignons d'arbre à cames et de vilebrequin. Pour contrôler le calage à la main, respecter les conditions de maintien et de rotation du constructeur. En cas de résistance anormale, arrêter sans forcer. Retirer les piges de calage au moment prévu par la notice.</li>
  <li><b>Tendeur</b> : le contrôler selon la procédure du constructeur. Ne pas faire tourner le moteur carter ouvert pour observer la chaîne.</li>
  <li><b>Avant le démarrage</b> : vérifier les niveaux, la fermeture des carters et le retrait des outils. Le tendeur hydraulique travaille avec la pression d'huile : un niveau trop bas le perturbe.</li>
  <li><b>Démarrage</b> : suivre la dernière étape du remontage. Démarrer le moteur à l'extérieur, loin des portes et des fenêtres. Ne jamais le faire dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.</li>
  <li><b>Anomalie</b> : en cas de bruit anormal persistant, de fuite ou de voyant d'alerte qui reste allumé, couper immédiatement le moteur. Ne pas redémarrer ni rouler avant diagnostic et correction.</li>
  <li><b>Fuites</b> : une fois le moteur arrêté, contrôler le pourtour du carter de distribution et les joints voisins.</li>
  <li><b>Défauts enregistrés</b> : relever et analyser les défauts avant tout effacement.</li>
  <li><b>Essai sur route</b> : l'atelier ne fait un essai routier qu'après validation des contrôles.</li>
</ul>

<p>Consultez également la page <a href="/reference-auto/chaine-de-distribution">références chaîne de distribution</a> pour identifier la pièce compatible avec votre véhicule.</p>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_chaine_de_distribution_methode_atelier) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1123' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_chaine_de_distribution_methode_atelier : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_chaine_de_distribution_methode_atelier : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_chaine_de_distribution_methode_atelier LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1123' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_chaine_de_distribution_methode_atelier WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_chaine_de_distribution_methode_atelier : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1123';
  END LOOP;
END
$sec_chaine_de_distribution_methode_atelier$;
