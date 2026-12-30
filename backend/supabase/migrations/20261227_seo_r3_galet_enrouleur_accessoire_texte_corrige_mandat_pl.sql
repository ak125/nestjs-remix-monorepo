-- =============================================================================
-- Migration : galet enrouleur de courroie d'accessoire (gamme 312), texte servi de la page conseils R3 corrigé (mandat PL)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 312, 9 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             La ligne META n'est pas touchée ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : flèches, jeux, couples, vitesses et kilométrages chiffrés sans deux sources, « rupture du vilebrequin »
--    sans fondement, choix d'après des classes de roulement et des codes moteur, marques classées ou absentes de la
--    vente, balises de lien affichées, questions du prix rangées dans S7, S7 sans raisons, « dépose » et « repose ».
-- TEXTE : un fait tient par deux éditeurs indépendants ; précautions suivies une à une dans precautions.md (mandat PL).
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_galet_enrouleur_accessoire_texte_corrige_mandat_pl.down.sql, à la main.

DO $oo_galet_enrouleur_r3$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_galet_enrouleur_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_galet_enrouleur_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('256', '312', 'S2', 'c100a204d8bd2297adab1bace43bf42a', 'ed6c500cf84fac82e2e4a3ca3060cff1',
     'Symptômes et pannes d''un galet enrouleur de courroie d''accessoire :',
     $pl_txt$<p>Un galet enrouleur abîmé fait du bruit, prend du jeu ou tourne mal. Ces signes doivent vous alerter :</p>
<ul>
<li><b>Ronflement ou grognement côté courroie</b> : le roulement du galet est peut-être abîmé.</li>
<li><b>Sifflement ou couinement</b> : le galet commence peut-être à se bloquer, ou la courroie patine.</li>
<li><b>Galet qui tremble en tournant</b> : son roulement a pris du jeu.</li>
<li><b>Courroie décalée ou bords effilochés</b> : le galet ou une poulie n'est peut-être plus aligné.</li>
<li><b>Surface du galet rouillée ou abîmée</b> : elle frotte contre la courroie et l'abîme à son tour.</li>
<li><b>Voyant de batterie allumé ou direction plus dure</b> : la courroie n'entraîne peut-être plus l'alternateur ou la direction assistée.</li>
</ul>
<p><b>Comment savoir si le galet enrouleur est à changer ?</b> Il est à changer s'il accroche, s'il fait du bruit ou s'il bouge quand on le tourne à la main. Contrôlez-le moteur arrêté et froid, clé retirée et courroie démontée. Un galet sain tourne sans point dur, puis s'arrête vite. S'il tourne longtemps tout seul, son roulement n'a plus assez de graisse. Essayez aussi de le faire bouger d'un côté à l'autre : il ne doit pas avoir de jeu.</p>
<p>Un même bruit peut venir du galet tendeur, de l'alternateur ou de la pompe à eau. Faites contrôler l'ensemble avant de changer une seule pièce.</p>
<p><b>Peut-on rouler avec un galet enrouleur abîmé ?</b> Non, c'est risqué : s'il se bloque ou casse, la courroie peut sauter ou se rompre. L'alternateur ne recharge alors plus la batterie et la direction peut devenir dure. Si la courroie entraîne aussi la pompe à eau, le moteur peut surchauffer. Si le voyant de batterie s'allume ou si la courroie a sauté, arrêtez-vous dans un endroit sûr, coupez le moteur et faites appel à un professionnel.</p>
<p><b>Que se passe-t-il si on attend ?</b> Le bruit augmente et la courroie s'abîme plus vite. Le galet peut ensuite se bloquer, et la courroie casser.</p>
<p><b>Combien de temps dure un galet enrouleur ?</b> Aucun kilométrage ne vaut pour toutes les voitures : suivez le carnet d'entretien. Faites contrôler le galet aux révisions et à chaque changement de courroie.</p>$pl_txt$),
    ('conseil-312-S3-1771439253378', '312', 'S3', 'a1105e9f3c2bffe2d3bcb21e09312b87', 'ecfdb7f1bcfca52f8c4587f4870f4447',
     'Comment choisir votre galet enrouleur de courroie d''accessoire :',
     $pl_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et moteur</b> : choisissez la marque, le modèle, l'année et la motorisation exacte. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Équipements</b> : avec ou sans climatisation, la courroie et ses galets peuvent être différents.</li>
<li><b>Nom de la pièce</b> : galet enrouleur ou galet tendeur, courroie d'accessoire ou courroie de distribution. Lisez bien le nom du produit.</li>
<li><b>Place sur le moteur</b> : si votre moteur a deux galets enrouleurs, repérez celui que vous changez.</li>
<li><b>Dimensions</b> : le diamètre et la largeur doivent être les mêmes que sur l'ancien galet.</li>
<li><b>Surface</b> : lisse ou à gorges, comme sur l'ancien. Comptez aussi les gorges.</li>
<li><b>Fixation</b> : comparez la vis, les rondelles et l'entretoise, la petite bague qui place le galet à la bonne distance.</li>
<li><b>Contenu de la boîte</b> : regardez si le capuchon et la vis sont fournis.</li>
</ul>
<p>Un kit peut réunir la courroie, le galet tendeur et le galet enrouleur. Les références prévues pour votre voiture sont sur la page <a href="/pieces/galet-enrouleur-de-courroie-d-accessoire-312.html">galet enrouleur de courroie d'accessoire</a>.</p>$pl_txt$),
    ('258', '312', 'S4_REPOSE', '2c4ffd5a683f76d384d8b8996b16410d', '230cde42acf7045d7c7f1ebc382ddc69',
     'Remontage du galet enrouleur de courroie d''accessoire :',
     $pl_txt$<p>Montez le galet neuf bien aligné avec les autres poulies, puis une courroie neuve, dans cet ordre :</p>
<ol>
<li>Comparez le galet neuf et l'ancien : diamètre, largeur, surface et fixation. Tournez le neuf à la main : il ne doit avoir ni point dur ni jeu.</li>
<li>Nettoyez la surface d'appui sur le moteur : elle doit être propre et sans rouille.</li>
<li>Remettez les rondelles et l'entretoise à leur place : elles gardent le galet aligné.</li>
<li>Vissez d'abord à la main, puis serrez à la clé dynamométrique, au couple de la notice. Changez la vis si la notice dit de ne pas la réutiliser.</li>
<li>Remettez le capuchon. Sans lui, l'eau et la poussière entrent dans le roulement.</li>
<li>Passez la courroie neuve sur les poulies en suivant le trajet repéré. Chaque nervure doit être dans sa gorge. Ne la forcez jamais avec un tournevis.</li>
<li>Tendez la courroie. Sur un tendeur automatique, ramenez lentement le bras contre elle, avec l'outil. Sur un tendeur manuel, réglez la tension à la valeur de la notice, puis serrez les vis.</li>
<li>Contact toujours coupé, faites faire deux tours au moteur à la main, avec une clé, dans son sens de rotation. La courroie doit rester au milieu du galet et des poulies.</li>
<li>Retirez tous les outils, puis remontez les protections et la roue. Reposez la voiture au sol et serrez la roue au couple de la notice.</li>
<li>Rebranchez la batterie si vous l'avez débranchée, en commençant par la borne positive.</li>
</ol>
<p>Ne démarrez pas le moteur tant qu'une protection manque ou qu'un outil reste près de la courroie.</p>$pl_txt$),
    ('conseil-312-S8-1771439253429', '312', 'S8', '73d6718794803cf49897f944875b9860', 'bfa1dd761eb1d4eb92c7f945a35071c2',
     'Questions fréquentes sur le galet enrouleur de courroie d''accessoire :',
     $pl_txt$<details><summary><b>Quelle est la différence entre un galet tendeur et un galet enrouleur ?</b></summary><p>Le galet tendeur règle la tension de la courroie, le galet enrouleur la guide seulement. Pour les reconnaître, regardez leur fixation : le tendeur est monté sur un bras mobile ou se règle avec une vis, l'enrouleur garde toujours la même place. Un moteur peut avoir les deux, et l'un ne remplace pas l'autre.</p></details>
<details><summary><b>Faut-il changer le galet enrouleur en même temps que la courroie ?</b></summary><p>Oui, c'est ce que conseillent les fabricants : la courroie, le galet tendeur et le galet enrouleur se changent ensemble. Ils travaillent sur le même circuit, et la courroie est déjà démontée.</p></details>
<details><summary><b>Peut-on changer un galet enrouleur soi-même ?</b></summary><p>C'est possible si l'accès est simple et si vous avez la notice, l'outil du tendeur et une clé dynamométrique. Sinon, confiez le travail à un professionnel : le ressort du tendeur est puissant et la méthode change d'un moteur à l'autre.</p></details>
<details><summary><b>Peut-on graisser ou réparer un galet enrouleur ?</b></summary><p>Non, son roulement est fermé et graissé en usine. Un galet qui fait du bruit, qui accroche ou qui a du jeu se change.</p></details>
<details><summary><b>Quelle vis tient le galet enrouleur ?</b></summary><p>Le plus souvent, une seule vis passe au centre du galet, parfois sous un capuchon. Sa taille et son couple de serrage changent d'un moteur à l'autre : suivez la notice.</p></details>
<details><summary><b>Quel est le prix d'un galet enrouleur de courroie d'accessoire ?</b></summary><p>Le prix dépend du véhicule, de la marque et du contenu : galet seul ou kit avec la courroie. Il s'affiche sur chaque produit de la page <a href="/pieces/galet-enrouleur-de-courroie-d-accessoire-312.html">galet enrouleur de courroie d'accessoire</a>, une fois votre véhicule sélectionné. En garage, la main-d'œuvre s'ajoute.</p></details>$pl_txt$),
    ('259', '312', 'S7', '965d5aacfbea87ae2ededdeec8a122f2', '030762afa0fef37b843a902f035526ec',
     'Pièces à contrôler et à remplacer avec le galet enrouleur de courroie d''accessoire',
     $pl_txt$<p>Le galet enrouleur travaille avec toutes les pièces que touche la courroie. Contrôlez-les pendant qu'elle est démontée.</p>
<ul>
<li><strong><a href="/pieces/courroie-d-accessoire-10.html">Courroie d'accessoire</a></strong> : un galet abîmé l'use. Il faut la retirer pour changer le galet, montez-en donc une neuve.</li>
<li><strong><a href="/pieces/galet-tendeur-de-courroie-d-accessoire-310.html">Galet tendeur de courroie d'accessoire</a></strong> : les secousses d'un galet enrouleur abîmé peuvent l'endommager. Changez-le en même temps.</li>
<li><strong><a href="/pieces/poulie-d-alternateur-1108.html">Poulie d'alternateur</a></strong> : une poulie à roue libre bloquée secoue la courroie et ses galets.</li>
<li><strong><a href="/pieces/poulie-vilebrequin-3213.html">Poulie de vilebrequin</a></strong> : c'est elle qui entraîne la courroie. Contrôlez son état et son alignement.</li>
<li><strong><a href="/pieces/alternateur-4.html">Alternateur</a></strong> : le bruit de son roulement ressemble à celui d'un galet. Sa poulie doit tourner sans bruit ni point dur.</li>
<li><strong><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></strong> : si la courroie l'entraîne, son roulement peut faire le même bruit. Cherchez aussi une fuite.</li>
<li><strong><a href="/pieces/compresseur-de-climatisation-447.html">Compresseur de climatisation</a></strong> : si la courroie l'entraîne, sa poulie doit être alignée et tourner sans bruit.</li>
<li><strong><a href="/pieces/pompe-de-direction-assistee-12.html">Pompe de direction assistée</a></strong> : si la courroie l'entraîne, contrôlez aussi sa poulie. Une courroie qui patine peut durcir la direction.</li>
</ul>$pl_txt$),
    ('254', '312', 'S1', '45c600381b2b3d57b0a6304465e4b268', '0d1494f6f19c13849eaf54a353aa0057',
     'Rôle et emplacement du galet enrouleur de courroie d''accessoire :',
     $pl_txt$<p>Le <b>galet enrouleur de courroie d'accessoire</b> est une petite roue qui guide la <a href="/blog-pieces-auto/conseils/courroie-d-accessoire">courroie d'accessoire</a> entre les poulies du moteur. Il la garde alignée et l'aide à bien s'enrouler autour des autres poulies. Il tourne librement sur un roulement et n'entraîne lui-même aucun équipement.</p>
<p>Il ne règle pas la tension de la courroie : c'est le travail du <a href="/blog-pieces-auto/conseils/galet-tendeur-de-courroie-d-accessoire">galet tendeur de courroie d'accessoire</a>.</p>
<p><b>Où se trouve le galet enrouleur ?</b> Il se trouve sur le côté du moteur où passe la courroie, entre la poulie de l'<a href="/blog-pieces-auto/conseils/alternateur">alternateur</a> et celles des autres équipements. Sa place change d'un moteur à l'autre. Certains moteurs en ont un ou deux, d'autres n'en ont pas.</p>
<p><b>Galet lisse ou galet à gorges ?</b> Un galet lisse appuie sur le dos de la courroie. Un galet à gorges guide son côté nervuré. Les deux ne s'échangent pas.</p>
<p>On l'appelle aussi poulie enrouleur, enrouleur de courroie ou galet de renvoi. Ne le confondez pas avec le galet enrouleur de la courroie de distribution, qui appartient à un autre circuit. Pour en savoir plus, lisez la <a href="/reference-auto/galet-enrouleur-de-courroie-d-accessoire">définition du galet enrouleur</a>.</p>$pl_txt$),
    ('conseil-312-S5-1771439217400', '312', 'S5', '47b7163d7f96a417f35d9260b3f43567', '1afcb3050514d601f86657bda7919e43',
     'Erreurs à éviter avec le galet enrouleur de courroie d''accessoire :',
     $pl_txt$<ol>
<li><strong>Garder une courroie déjà usée</strong> — elle peut casser et le travail est à refaire → montez une courroie neuve en même temps.</li>
<li><strong>Confondre galet enrouleur et galet tendeur</strong> — le premier guide la courroie, le second la tend → comparez la pièce neuve avec l'ancienne avant le montage.</li>
<li><strong>Oublier une rondelle ou une entretoise</strong> — le galet n'est plus aligné et abîme la courroie → remontez chaque pièce à sa place.</li>
<li><strong>Oublier le capuchon</strong> — l'eau et la poussière entrent dans le roulement → remettez-le après le serrage.</li>
<li><strong>Serrer la vis sans clé dynamométrique</strong> — trop serrée, elle peut abîmer le roulement ou le filetage ; pas assez serrée, elle peut se desserrer → serrez au couple de la notice.</li>
<li><strong>Lâcher d'un coup le bras du tendeur</strong> — son ressort est puissant et peut blesser → ramenez-le lentement, avec l'outil prévu.</li>
<li><strong>Graisser un galet qui fait du bruit</strong> — son roulement est fermé, la graisse n'y entre pas → changez le galet.</li>
<li><strong>Attendre malgré le bruit</strong> — le galet peut se bloquer et faire sauter la courroie → faites-le contrôler sans tarder.</li>
<li><strong>Ne pas regarder les autres poulies</strong> — une poulie bloquée ou mal alignée peut abîmer la courroie neuve → contrôlez-les toutes avant le remontage.</li>
</ol>$pl_txt$),
    ('conseil-312-S6-20260301', '312', 'S6', '759ff82bbca556c8188da88c90b3ea83', '11f5ce29057ccf22280d3837f11894e8',
     'Vérifications après le changement du galet enrouleur de courroie d''accessoire',
     $pl_txt$<p>Contrôlez le galet et la courroie moteur arrêté, puis moteur en marche, dans cet ordre :</p>
<ol>
<li><b>Avant de démarrer</b> : la vis est serrée au couple de la notice, le capuchon est en place, les outils sont retirés et les protections remontées.</li>
<li><b>Alignement</b> : le galet est droit, en face des autres poulies. La courroie est bien posée sur chacune, nervures dans les gorges.</li>
<li><b>Tension</b> : contrôlez-la avec la méthode de la notice.</li>
<li><b>Démarrage</b> : dans un endroit aéré, faites tourner le moteur au ralenti. Gardez les mains, les cheveux et les vêtements loin des courroies, des poulies et du ventilateur. Portez des lunettes de protection pour regarder la courroie tourner.</li>
<li><b>Bruit</b> : vous ne devez entendre ni sifflement ni ronflement, et la courroie ne doit pas se décaler. Sinon, coupez le moteur et contrôlez l'alignement.</li>
<li><b>Voyant de batterie</b> : il doit s'éteindre après le démarrage. S'il reste allumé, coupez le moteur et faites contrôler la charge de l'alternateur.</li>
<li><b>Direction et climatisation</b> : la direction reste souple et la climatisation fonctionne.</li>
<li><b>Second contrôle</b> : coupez le contact, retirez la clé et laissez refroidir le moteur. Vérifiez que la courroie n'a pas bougé et que sa tension est toujours bonne.</li>
</ol>
<p>Si un doute reste, ou en cas d'odeur de caoutchouc chaud, ne prenez pas la route : faites contrôler le montage par un atelier.</p>$pl_txt$),
    ('257', '312', 'S4_DEPOSE', '706743655079a2773853237d8eb4161f', '88601178d8801b6a86c0e1db9fd6d3ec',
     'Comment changer le galet enrouleur de courroie d''accessoire : démontage',
     $pl_txt$<p>Pour changer un galet enrouleur, on relâche la tension de la courroie, on la retire, puis on dévisse le galet. Gardez la notice de votre voiture sous la main : elle donne le trajet de la courroie, l'outil à utiliser et le couple de serrage.</p>
<ol>
<li>Garez la voiture sur un sol plat et dur, serrez le frein de stationnement, coupez le contact et retirez la clé. Le ventilateur du moteur peut se mettre en marche tout seul.</li>
<li>Laissez refroidir le moteur : il peut brûler. Mettez des gants et des lunettes de protection.</li>
<li>Débranchez la batterie si la notice le demande, en commençant par la borne négative.</li>
<li>Si l'accès se fait par le dessous ou par le passage de roue, calez les roues qui restent au sol. Levez la voiture aux points prévus et posez-la sur des chandelles, puis retirez la roue et la protection qui gênent. Ne travaillez jamais sous une voiture tenue par un cric seul.</li>
<li>Repérez le trajet de la courroie : prenez une photo ou faites un dessin.</li>
<li>Relâchez la tension. Sur un tendeur automatique, placez l'outil prévu et tournez le bras sans forcer, dans le sens indiqué par la notice. Sur un tendeur manuel, desserrez les vis dans l'ordre de la notice. Gardez les doigts loin du bras : son ressort est puissant.</li>
<li>Retirez la courroie, puis ramenez lentement le bras du tendeur, sans le lâcher. Un retour brusque peut blesser.</li>
<li>Retirez le capuchon du galet s'il y en a un, puis dévissez la vis qui le tient au centre.</li>
<li>Sortez le galet. Notez la place de chaque rondelle et de l'entretoise.</li>
<li>Regardez le filetage qui reçoit la vis. S'il est abîmé, confiez la réparation à un professionnel avant tout remontage.</li>
<li>Tournez à la main le galet tendeur et la poulie de chaque équipement. Un bruit, un point dur ou du jeu demande un contrôle.</li>
</ol>$pl_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_galet_enrouleur_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_galet_enrouleur_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PL galet_enrouleur_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_galet_enrouleur_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_galet_enrouleur_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_galet_enrouleur_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_galet_enrouleur_r3)) THEN
    RAISE EXCEPTION 'mandat PL galet_enrouleur_r3 : une autre colonne a changé';
  END IF;
END
$oo_galet_enrouleur_r3$;
