-- =============================================================================
-- Migration : courroie d'accessoire (gamme 10), texte servi de la page conseils R3 corrigé (mandat PJ)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 10, 10 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne vide S2_DIAG et la ligne META ne sont pas touchées ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : kilométrages, flèche de tension, tensions électriques et délais sans deux sources,
--    classement de marques, marques absentes de la vente, liens internes affichés en clair,
--    phrase interne (« 3 identifiées »), réglage à la main d'un tendeur automatique, fautes d'accord.
-- TEXTE : un fait tient par deux éditeurs indépendants ; aucune précaution retirée.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_courroie_d_accessoire_texte_corrige_mandat_pj.down.sql, à la main.

DO $oo_courroie_accessoire_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_courroie_accessoire_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_courroie_accessoire_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('35', '10', 'S1', '361102d959dfe2fdf4a95ba875b8f138', '0692e1faa8177df0f250f896b8976115',
     'Rôle et emplacement de la courroie d''accessoire :',
     $pj_txt$<p>La <b>courroie d'accessoire</b> est une courroie en caoutchouc placée à l'extérieur du moteur. Elle fait tourner l'alternateur et d'autres équipements avec la force du moteur.</p>
<p>Selon la voiture, elle entraîne :</p>
<ul>
<li><b><a href="/blog-pieces-auto/conseils/alternateur">L'alternateur</a></b> : il fournit le courant et recharge la batterie.</li>
<li><b><a href="/blog-pieces-auto/conseils/pompe-de-direction-assistee">La pompe de direction assistée</a></b> : elle aide à tourner le volant, quand la direction est hydraulique.</li>
<li><b><a href="/blog-pieces-auto/conseils/compresseur-de-climatisation">Le compresseur de climatisation</a></b> : il permet de produire le froid.</li>
<li><b><a href="/blog-pieces-auto/conseils/pompe-a-eau">La pompe à eau</a></b> : sur certains moteurs, c'est cette courroie qui la fait tourner.</li>
</ul>
<p><b>Où se trouve la courroie d'accessoire ?</b> Elle se trouve sur un côté du moteur, autour de la poulie de vilebrequin et des poulies des équipements. Sur certaines voitures, on la voit en ouvrant le capot. Sur d'autres, il faut passer par-dessous.</p>
<p><b>Courroie d'alternateur, courroie de direction assistée : est-ce la même pièce ?</b> Oui, sur beaucoup de voitures : une seule courroie entraîne l'alternateur, la pompe de direction assistée et la climatisation. D'autres voitures en ont plusieurs. On l'appelle aussi courroie d'entraînement des accessoires ou courroie poly-V.</p>
<p>Un <a href="/blog-pieces-auto/conseils/galet-tendeur-de-courroie-d-accessoire">galet tendeur</a> garde la courroie tendue et un <a href="/blog-pieces-auto/conseils/galet-enrouleur-de-courroie-d-accessoire">galet enrouleur</a> la guide. Certains moteurs n'ont pas de tendeur : la tension se règle à la main, ou la courroie est élastique.</p>
<p>Ne la confondez pas avec la <a href="/blog-pieces-auto/conseils/courroie-de-distribution">courroie de distribution</a>, qui est dentée et commande l'arbre à cames. Pour en savoir plus, lisez la <a href="/reference-auto/courroie-d-accessoire">définition de la courroie d'accessoire</a>.</p>$pj_txt$),
    ('37', '10', 'S2', 'a12a4f6fbfb8bae2ac67ea0c4addb6d3', 'fd87545cbe020eaf6b1e4a3c212dc177',
     'Quand changer la courroie d''accessoire :',
     $pj_txt$<p>Changez la courroie d'accessoire dès qu'elle est coupée, fissurée, effilochée ou détachée par morceaux, et au plus tard à la date prévue par le carnet d'entretien. Pour la regarder, coupez le moteur et retirez la clé. Ces signes doivent vous alerter :</p>
<ul>
<li><b>Sifflement</b> : il s'entend au démarrage, en tournant le volant ou quand la climatisation se met en marche. La courroie patine : elle peut être usée, détendue ou mal alignée.</li>
<li><b>Fissures, bords effilochés, zones brillantes</b> : regardez la face striée et les bords. Une courroie récente peut aussi s'user sans se fissurer : ses stries s'arrondissent. Un professionnel sait le mesurer.</li>
<li><b>Voyant de batterie allumé en roulant</b> : l'alternateur ne recharge peut-être plus la batterie. Arrêtez-vous dans un endroit sûr et coupez le moteur, puis regardez si la courroie est en place.</li>
<li><b>Volant soudain très dur</b> : la courroie n'entraîne peut-être plus la pompe de direction assistée. Tenez bien le volant, ralentissez et arrêtez-vous dans un endroit sûr. Ne repartez pas.</li>
<li><b>Température du moteur qui monte</b> : la pompe à eau ne tourne peut-être plus. Arrêtez-vous et coupez le moteur tout de suite, sinon il peut s'abîmer gravement.</li>
<li><b>Odeur de caoutchouc chaud</b> : la courroie patine ou frotte contre un galet bloqué. Coupez le moteur et cherchez la cause avant de rouler.</li>
<li><b>Ronflement continu</b> : le bruit vient plutôt du roulement d'un galet.</li>
<li><b>Huile ou liquide sur la courroie</b> : faites d'abord réparer la fuite, puis changez la courroie. Une courroie grasse glisse et s'abîme.</li>
</ul>
<p><b>Que se passe-t-il si on attend ?</b> La courroie peut casser en roulant. La batterie ne se recharge plus, la direction hydraulique devient dure et la climatisation s'arrête. Si la courroie entraîne la pompe à eau, le moteur surchauffe. Sur certains moteurs, des morceaux de courroie peuvent aussi abîmer la distribution.</p>
<p><b>Combien de temps dure une courroie d'accessoire ?</b> Cela dépend de la voiture : suivez le carnet d'entretien. Les durées annoncées varient beaucoup d'un professionnel à l'autre, et aucun kilométrage ne vaut pour toutes les voitures.</p>$pj_txt$),
    ('conseil-10-S3-1771439244162', '10', 'S3', 'd786201a70780644b282d08af2da77c0', '458e5380f700de9e0d38a5287d8a45f4',
     'Comment choisir votre courroie d''accessoire :',
     $pj_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et moteur</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Équipements</b> : la courroie peut changer selon que la voiture a ou non la climatisation, car son trajet n'est pas le même.</li>
<li><b>Nombre de stries</b> : comptez-les sur l'ancienne courroie. La neuve doit en avoir autant.</li>
<li><b>Taille</b> : elle se lit sur la courroie. Par exemple, 6PK1570 veut dire 6 stries, profil PK et 1 570 mm de longueur.</li>
<li><b>Tension</b> : regardez si votre moteur a un tendeur automatique, un réglage à la main ou une courroie élastique. Chaque montage demande sa propre courroie.</li>
<li><b>Courroie seule ou kit</b> : un kit réunit la courroie et des galets. Lisez le contenu exact dans la fiche du produit.</li>
<li><b>Alterno-démarreur</b> : certaines voitures hybrides légères utilisent cette courroie pour démarrer le moteur. Prenez la courroie prévue pour ce montage.</li>
</ul>
<p>Ne commandez pas une courroie de distribution à la place : ce sont deux pièces différentes. Pour voir les références prévues pour votre voiture, ouvrez la page <a href="/pieces/courroie-d-accessoire-10.html">courroies d'accessoire</a>.</p>
<p>Selon votre véhicule, vous trouverez notamment des courroies ContiTech, Dayco, Gates, Hutchinson, MGA ou SNR. Cette liste est alphabétique : ce n'est pas un classement.</p>$pj_txt$),
    ('38', '10', 'S4_DEPOSE', 'c419fb9a3a3fc7bb351e46036f5b6e13', '6cad72f0be385b542013b11c21e02d63',
     'Démontage de la courroie d''accessoire :',
     $pj_txt$<p>Pour changer une courroie d'accessoire, on note son trajet, on relâche le tendeur, on retire l'ancienne courroie, on contrôle les galets, puis on monte la neuve. La notice de votre voiture passe avant les étapes ci-dessous.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement, coupez le contact et retirez la clé. Le moteur ou son ventilateur ne doit pas pouvoir démarrer.</li>
<li>Laissez refroidir le moteur, puis débranchez la batterie, en commençant par la borne négative. Mettez des gants et des lunettes de protection.</li>
<li>S'il faut passer par le côté ou par-dessous, calez les roues, desserrez un peu les vis de la roue à retirer, puis levez la voiture aux points prévus par la notice. Posez-la sur des chandelles. Ne vous glissez jamais sous une voiture tenue par un cric seul.</li>
<li>Retirez la roue, le pare-boue et la protection sous le moteur, si la notice le demande.</li>
<li>Photographiez ou dessinez le trajet de la courroie autour de chaque poulie. Une étiquette sous le capot le montre parfois : vérifiez qu'elle correspond à votre moteur.</li>
<li>Cherchez comment la courroie est tendue : par un tendeur automatique à ressort, par un réglage à la main, parfois sur l'alternateur, ou sans tendeur si elle est élastique.</li>
<li>Avec un tendeur automatique, faites-le pivoter avec l'outil prévu et une clé bien en main. S'il peut être bloqué en position ouverte, bloquez-le comme l'indique la notice.</li>
<li>Avec un réglage à la main, desserrez la vis de réglage comme l'indique la notice.</li>
<li>Faites glisser la courroie hors d'une poulie lisse, puis retirez-la. Ramenez ensuite le tendeur lentement : ne le laissez jamais claquer.</li>
<li>Faites tourner à la main les galets et les poulies des équipements. Remplacez une pièce qui a du jeu, un point dur ou un bruit de roulement.</li>
<li>Cherchez une fuite d'huile ou de liquide au-dessus de la courroie. Faites-la réparer avant de monter la neuve.</li>
</ol>
<p>Une courroie élastique demande un outil de pose spécial. Sans cet outil, confiez le travail à un professionnel.</p>$pj_txt$),
    ('39', '10', 'S4_REPOSE', '941f103f5871acf2d190de238f253835', 'feb9844a6f4388f09c9da476ca59a632',
     'Remontage de la courroie d''accessoire :',
     $pj_txt$<p>Remontez la courroie neuve en suivant exactement le trajet noté, batterie toujours débranchée.</p>
<ol>
<li>Comparez les deux courroies côte à côte : même nombre de stries et même longueur. Une petite différence de longueur se vérifie avec la référence prévue pour votre voiture.</li>
<li>Nettoyez les gorges des poulies et retirez les restes de l'ancienne courroie. Gardez les mains propres : l'huile fait glisser la courroie neuve.</li>
<li>Montez le tendeur et les galets neufs, si vous les changez. Vissez d'abord à la main, puis serrez au couple de la notice.</li>
<li>Placez la courroie sur toutes les poulies sauf une, dans l'ordre de votre photo ou du schéma.</li>
<li>Faites pivoter le tendeur avec l'outil prévu, passez la courroie sur la dernière poulie, puis ramenez lentement le tendeur contre elle.</li>
<li>Avec un réglage à la main, tendez la courroie à la valeur de la notice. Trop lâche, elle patine. Trop tendue, elle use les roulements.</li>
<li>Avec un tendeur automatique, ne réglez rien à la main. Si le tendeur a des repères, vérifiez qu'ils sont dans la zone prévue.</li>
<li>Vérifiez chaque poulie, une par une : toutes les stries doivent être dans les gorges, sans décalage sur le côté.</li>
<li>Retirez les outils et les chiffons. Remettez la protection sous le moteur, le pare-boue et la roue.</li>
<li>Remettez la voiture au sol, puis serrez les vis de roue au couple de la notice.</li>
<li>Rebranchez la batterie, en commençant par la borne positive.</li>
</ol>$pj_txt$),
    ('conseil-10-S5-1771439207984', '10', 'S5', 'df00f92131220f2d46cdd97219dcf459', 'fe4c63e2673223710886d0fcf4526ca3',
     'Erreurs à éviter avec la courroie d''accessoire :',
     $pj_txt$<p>Ces erreurs peuvent abîmer la courroie neuve ou vous blesser :</p>
<ol>
<li><b>Travailler moteur en marche</b> : les mains, les cheveux ou les vêtements peuvent être happés → coupez le contact, retirez la clé et débranchez la batterie.</li>
<li><b>Garder un galet fatigué</b> : il fait du bruit et use la courroie neuve → contrôlez le tendeur et les galets, et changez ceux qui sont abîmés.</li>
<li><b>Monter une courroie qui n'a pas la bonne taille</b> : elle patine, siffle ou sort des poulies → comparez le nombre de stries, la longueur et la référence.</li>
<li><b>Forcer la courroie sans relâcher le tendeur</b> : vous risquez d'abîmer la courroie et les poulies → relâchez la tension avec l'outil prévu.</li>
<li><b>Lâcher le tendeur d'un coup</b> : son ressort est puissant et ses pièces peuvent s'abîmer → ramenez-le lentement, la clé bien en main.</li>
<li><b>Se tromper de trajet</b> : il n'y a qu'une seule bonne façon de placer la courroie → suivez la photo prise avant le démontage ou le schéma de la notice.</li>
<li><b>Laisser une strie hors de sa gorge</b> : la courroie s'effiloche et peut sortir de la poulie → regardez chaque poulie avant de démarrer.</li>
<li><b>Pulvériser un produit contre le bruit</b> : il masque le sifflement et salit la courroie → cherchez la cause, puis réparez-la.</li>
<li><b>Oublier la fuite d'huile</b> : elle abîme aussi la courroie neuve → réparez la fuite d'abord.</li>
</ol>$pj_txt$),
    ('conseil-10-S6-20260301', '10', 'S6', '644e22cfa3419f80f954fa514dfdc31f', 'd9a975d7e0f3d9da8ff48ac47832144f',
     'Vérifications après le changement de la courroie d''accessoire',
     $pj_txt$<p>Faites ces contrôles avant de reprendre la route, dans cet ordre :</p>
<ol>
<li><b>Moteur arrêté</b> : la courroie suit le bon trajet et reste au centre de chaque poulie. Aucun outil ne reste dans le compartiment moteur.</li>
<li><b>Démarrage</b> : dans un endroit aéré, boîte au point mort et frein serré, démarrez le moteur. Gardez les mains, les cheveux et les vêtements loin de la courroie et du ventilateur. Portez des lunettes pour regarder la courroie tourner.</li>
<li><b>Bruit et vibrations</b> : la courroie tourne droit, sans siffler ni trembler. Sinon, coupez le moteur et vérifiez le trajet, l'alignement et la tension.</li>
<li><b>Voyant de batterie</b> : il s'éteint après le démarrage. S'il reste allumé, coupez le moteur et cherchez la cause.</li>
<li><b>Direction assistée hydraulique</b> : à l'arrêt, tournez le volant d'un côté, puis de l'autre. Il doit rester léger, sans bruit.</li>
<li><b>Climatisation</b> : mettez-la en marche. La courroie ne doit pas siffler.</li>
<li><b>Température</b> : si la courroie entraîne la pompe à eau, surveillez la température du moteur pendant le premier trajet.</li>
<li><b>Dernier contrôle</b> : coupez le moteur, retirez la clé, laissez refroidir, puis regardez encore une fois la courroie sur chaque poulie.</li>
</ol>
<p>Faites ensuite contrôler la courroie à chaque entretien. Au moindre doute sur le montage, ne roulez pas : appelez un professionnel.</p>$pj_txt$),
    ('conseil-10-S7-1771439208049', '10', 'S7', '63f94a9893c610a75369006eedc7bd5f', '7ea665b51a5a1bb8e0d050488e7de95b',
     'Pièces à contrôler et à remplacer avec la courroie d''accessoire',
     $pj_txt$<p>Contrôlez ces pièces pendant que la courroie est démontée, moteur arrêté et clé retirée.</p>
<ul>
<li><b><a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">Galet tendeur de courroie d'accessoire</a></b> : il garde la courroie tendue. S'il a du jeu, s'il est bruyant ou s'il tourne mal, changez-le avec la courroie.</li>
<li><b><a href="/pieces/galet-enrouleur-de-courroie-d-accessoire-312.html">Galet enrouleur de courroie d'accessoire</a></b> : il guide la courroie. Faites-le tourner à la main : s'il a du jeu ou un point dur, changez-le.</li>
<li><b><a href="/pieces/poulie-d-alternateur-1108.html">Poulie d'alternateur</a></b> : sur certaines voitures, elle est à roue libre. Elle amortit les à-coups du moteur et protège la courroie. Abîmée, elle fait vibrer la courroie.</li>
<li><b><a href="/pieces/alternateur-4.html">Alternateur</a></b> : faites tourner sa poulie à la main. Un point dur ou un bruit peut venir de ses roulements.</li>
<li><b><a href="/pieces/pompe-de-direction-assistee-12.html">Pompe de direction assistée</a></b> : sur une direction hydraulique, vérifiez qu'elle ne fuit pas. Le liquide abîme la courroie.</li>
<li><b><a href="/pieces/compresseur-de-climatisation-447.html">Compresseur de climatisation</a></b> : si sa poulie est dure ou bruyante, la courroie peut patiner ou casser.</li>
<li><b><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></b> : sur certains moteurs, cette courroie l'entraîne. Vérifiez alors qu'elle ne fuit pas et qu'elle tourne librement.</li>
</ul>$pj_txt$),
    ('conseil-10-S8-1771439244204', '10', 'S8', '119a8aeed2ac914dc945ba7bbb6ab89f', '17fb54fe69b6eb03086cbca07106a83a',
     'Questions fréquentes sur la courroie d''accessoire :',
     $pj_txt$<details><summary><b>Peut-on rouler avec une courroie d'accessoire cassée ou usée ?</b></summary><p>Non, pas si elle est cassée : la batterie ne se recharge plus, la direction peut devenir très dure et le moteur peut surchauffer. Arrêtez-vous dans un endroit sûr, coupez le moteur et appelez un dépanneur. Si elle est seulement usée, faites-la changer sans attendre : elle peut casser à tout moment.</p></details>
<details><summary><b>Comment savoir si la courroie d'accessoire est usée ?</b></summary><p>Elle est usée si elle a des fissures, des bords effilochés, des zones brillantes ou des morceaux manquants. Un sifflement au démarrage ou un voyant de batterie allumé doit aussi alerter. Regardez-la toujours moteur arrêté, clé retirée.</p></details>
<details><summary><b>Quand faut-il changer la courroie de direction assistée ?</b></summary><p>Dès qu'elle montre un signe d'usure, et au plus tard à la date prévue par le carnet d'entretien. Sur beaucoup de voitures, c'est la même courroie que celle de l'alternateur. Si la direction est à assistance électrique, cette courroie ne l'entraîne pas.</p></details>
<details><summary><b>Faut-il changer les galets en même temps que la courroie ?</b></summary><p>Contrôlez-les à chaque changement et remplacez ceux qui sont usés ou bruyants. Le démontage est presque le même : beaucoup de professionnels conseillent donc de changer la courroie, le tendeur et les galets ensemble.</p></details>
<details><summary><b>Peut-on changer une courroie d'accessoire soi-même ?</b></summary><p>Oui, si l'accès est simple, si vous avez l'outil pour relâcher le tendeur et la notice de votre voiture. Le trajet et la tension changent selon le moteur. Au moindre doute, ou si la courroie est élastique, confiez le travail à un professionnel.</p></details>
<details><summary><b>Quel est le prix du changement d'une courroie d'accessoire ?</b></summary><p>Il dépend de la voiture, de l'accès à la courroie et des pièces changées : la courroie seule, ou un kit avec les galets. Demandez un devis qui sépare les pièces et la main-d'œuvre.</p></details>
<details><summary><b>Comment vérifier la tension de la courroie ?</b></summary><p>Avec un tendeur automatique, il n'y a rien à régler : c'est l'état du tendeur qu'il faut contrôler. Avec un réglage à la main, la bonne valeur est dans la notice de la voiture. Un professionnel la mesure avec un appareil.</p></details>
<details><summary><b>Quelles sont les courroies d'une voiture ?</b></summary><p>Il y en a surtout deux sortes. La courroie d'accessoire entraîne l'alternateur et d'autres équipements, à l'extérieur du moteur. La courroie de distribution commande l'arbre à cames ; certains moteurs ont une chaîne à la place.</p></details>$pj_txt$),
    ('conseil-10-S_GARAGE-1774724203771', '10', 'S_GARAGE', '03c2d62b36d68ec447a16b0a7faf2723', '9a4702b15034425e357c98284c0879b9',
     'Quand confier le remplacement de la courroie d''accessoire à un professionnel :',
     $pj_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- vous n'avez pas la notice ou le trajet exact de la courroie pour votre moteur<br>- la courroie est élastique ou la tension se règle avec un appareil de mesure<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité<br>- la courroie sert aussi à démarrer le moteur, sur une voiture hybride légère<br>- la courroie a cassé en roulant : il faut chercher la cause et les autres dégâts<br>- le bruit continue ou le voyant de batterie reste allumé après le changement</div>$pj_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_courroie_accessoire_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_courroie_accessoire_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PJ courroie_accessoire_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_courroie_accessoire_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_courroie_accessoire_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_courroie_accessoire_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_courroie_accessoire_r3)) THEN
    RAISE EXCEPTION 'mandat PJ courroie_accessoire_r3 : une autre colonne a changé';
  END IF;
END
$oo_courroie_accessoire_r3$;
