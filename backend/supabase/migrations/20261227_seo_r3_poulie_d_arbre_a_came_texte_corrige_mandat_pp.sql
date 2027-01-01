-- =============================================================================
-- Migration : poulie d'arbre à cames (gamme 1067), texte servi de la page conseils R3 corrigé (mandat PP)
-- Date      : 2026-12-30
-- Scope     : public.__seo_gamme_conseil, gamme 1067, 10 lignes (S7 comprise) : titre et texte.
--             Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée. Ordre des lignes inchangé.
--             Les lignes META et S2_DIAG (vide) ne sont pas touchées ; le titre et la description Google non plus.
-- =============================================================================
-- POURQUOI : couples, angles, régimes et kilométrages sans deux sources, « 3 identifiées »,
--    balises de lien affichées en clair, S7 sans raisons, classement de marques,
--    fautes d'accord, moteur mis en marche sans consigne de sécurité.
-- TEXTE : un fait tient par deux éditeurs indépendants ; aucune précaution retirée.
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire. Tout autre état :
--    erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_poulie_d_arbre_a_came_texte_corrige_mandat_pp.down.sql, à la main.

DO $oo_poulie_arbre_a_came_r3$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_poulie_arbre_a_came_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_poulie_arbre_a_came_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('521', '1067', 'S1', 'c3813db5918bd0bb86ac3047957298eb', '939bf12b8d695bc417753d7afd90f982',
     'Rôle et emplacement de la poulie d''arbre à cames :',
     $pp_txt$<p>La <b>poulie d'arbre à cames</b> est une roue dentée fixée au bout de l'arbre à cames. La <a href="/blog-pieces-auto/conseils/courroie-de-distribution">courroie de distribution</a> la fait tourner, et elle entraîne ainsi l'<a href="/blog-pieces-auto/conseils/arbre-a-came">arbre à cames</a>, qui ouvre les soupapes au bon moment.</p>
<p>On écrit aussi « poulie d'arbre à came » ou « poulie AAC » : c'est la même pièce.</p>
<p><b>Où se trouve la poulie d'arbre à cames ?</b> Elle se trouve le plus souvent en haut du moteur, du côté de la courroie, derrière le carter de distribution. Il faut retirer ce carter pour la voir.</p>
<p><b>Combien de poulies d'arbre à cames y a-t-il dans un moteur ?</b> Cela dépend du moteur. Avec un seul arbre à cames, il y en a une. Avec deux arbres, le nombre change d'un moteur à l'autre.</p>
<p><b>Poulie simple, déphaseur ou pignon : quelle différence ?</b></p>
<ul>
<li><b>Poulie simple</b> : elle entraîne l'arbre à cames sans changer son réglage.</li>
<li><b>Déphaseur, ou poulie déphaseur</b> : monté à la même place sur certains moteurs, il décale un peu l'arbre à cames pendant la marche. C'est l'huile du moteur, sous pression, qui le commande.</li>
<li><b>Pignon</b> : sur un moteur à chaîne de distribution, un pignon remplace la poulie.</li>
</ul>
<p>La poulie doit garder une position exacte par rapport au vilebrequin : c'est le calage. S'il est faux, les pistons peuvent heurter les soupapes sur beaucoup de moteurs. Pour en savoir plus, lisez la <a href="/reference-auto/poulie-d-arbre-a-came">définition de la poulie d'arbre à cames</a>.</p>$pp_txt$),
    ('523', '1067', 'S2', '76d174da95c138db70f4df9fece83c48', '3b2c3016740d876be44cb2bcd6c7651a',
     'Quand changer la poulie d''arbre à cames :',
     $pp_txt$<p>Changez la poulie d'arbre à cames si ses dents sont usées ou abîmées, ou si un contrôle montre que son déphaseur est en panne. Les signes ci-dessous doivent vous alerter. Aucun ne suffit seul, car une autre pièce peut en être la cause :</p>
<ul>
<li><b>Claquement ou cliquetis du côté de la distribution</b> : au démarrage, il peut venir d'un déphaseur qui ne se bloque plus. Une courroie mal tendue, un galet ou un manque d'huile font aussi du bruit.</li>
<li><b>Perte de puissance ou à-coups</b> : les soupapes ne s'ouvrent plus au bon moment.</li>
<li><b>Ralenti irrégulier ou moteur qui cale</b> : la distribution est peut-être décalée.</li>
<li><b>Voyant moteur allumé</b> : le calculateur a peut-être vu un écart de position de l'arbre à cames. Faites lire les codes de défaut avant de changer une pièce.</li>
<li><b>Courroie de distribution aux dents usées</b> : une poulie abîmée peut en être la cause.</li>
</ul>
<p><b>Comment savoir si la poulie d'arbre à cames est usée ?</b> Il faut retirer le carter de distribution et regarder les dents de la poulie, moteur froid et arrêté, clé retirée. Si elles sont arrondies, ébréchées ou marquées, la poulie est à changer. L'état d'un déphaseur ne se voit pas : il faut un contrôle en atelier.</p>
<p><b>Comment enlever le bruit ?</b> Cherchez d'abord d'où il vient. Contrôlez le niveau d'huile à la jauge, moteur arrêté et voiture à plat, puis faites écouter le moteur par un professionnel. Changer la poulie au hasard peut laisser le bruit intact.</p>
<p><b>Peut-on rouler avec une poulie d'arbre à cames abîmée ?</b> Non, faites contrôler la voiture sans attendre. Si le moteur claque fort, cale ou perd sa puissance d'un coup, arrêtez-vous dès que vous pouvez le faire en sécurité, coupez-le et faites remorquer la voiture.</p>
<p><b>Que se passe-t-il si on attend ?</b> La poulie peut abîmer la courroie, et la courroie peut sauter des dents. Les pistons risquent alors de heurter les soupapes. Si la courroie a cassé ou sauté, ne redémarrez pas, même pour un essai.</p>
<p><b>Combien de temps dure une poulie d'arbre à cames ?</b> Aucun kilométrage ne vaut pour tous les moteurs. Faites-la contrôler à chaque changement de la courroie de distribution, à la date donnée par le carnet d'entretien.</p>$pp_txt$),
    ('conseil-1067-S3-1771509162517', '1067', 'S3', '444a52409f180a4e22c756d328f784be', 'f1bb29a60a14bd8d77b6af28775c7331',
     'Comment choisir votre poulie d''arbre à cames :',
     $pp_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule et motorisation exacte</b> : choisissez la marque, le modèle, l'année et le moteur. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
<li><b>Code moteur</b> : deux moteurs de même cylindrée peuvent avoir des poulies différentes. Comparez votre code avec celui de la fiche du produit quand il y est indiqué.</li>
<li><b>Poulie simple ou déphaseur</b> : reprenez le même type que sur votre voiture. L'un ne remplace pas l'autre.</li>
<li><b>Admission ou échappement</b> : si votre moteur a deux arbres à cames, vérifiez lequel est concerné.</li>
<li><b>Dents</b> : leur nombre, leur forme et leur largeur doivent être les mêmes que sur l'ancienne poulie. Sinon, la courroie ne s'emboîte pas bien et la distribution se décale.</li>
<li><b>Fixation</b> : le trou central, les trous de vis, l'ergot de position et les repères de calage doivent être à la même place.</li>
<li><b>Courroie ou chaîne</b> : vérifiez que votre moteur a bien une courroie de distribution.</li>
<li><b>Vis de fixation</b> : regardez si elle est fournie. Sur certains moteurs, elle ne sert qu'une fois.</li>
</ul>
<p><b>Peut-on changer la poulie d'arbre à cames seule ?</b> Non, prévoyez aussi une courroie neuve : il faut la retirer pour atteindre la poulie, et une courroie qui a servi ne se remonte pas. Le plus sûr est de prendre un <a href="/blog-pieces-auto/conseils/kit-de-distribution">kit de distribution</a>, qui contient aussi les galets.</p>$pp_txt$),
    ('524', '1067', 'S4_DEPOSE', 'e2928989d970e034a1dbd23138b80c36', 'fbe2266ddfb407174ebd8b7b92a88635',
     'Démontage de la poulie d''arbre à cames :',
     $pp_txt$<p>Pour enlever une poulie d'arbre à cames, on bloque le moteur sur ses repères de calage, on retire la courroie de distribution, puis on dévisse la poulie en la retenant avec un outil prévu pour elle. C'est un travail de professionnel : une erreur de calage peut casser le moteur.</p>
<p>Il faut les outils de calage de votre moteur, une clé dynamométrique et la notice de la voiture, qui passe avant les étapes ci-dessous. Sans eux, ne commencez pas.</p>
<ol>
<li>Garez la voiture sur un sol plat, serrez le frein de stationnement, calez les roues, coupez le contact et retirez la clé. Ainsi, ni le moteur ni son ventilateur ne peuvent démarrer pendant le travail.</li>
<li>Laissez refroidir le moteur complètement. Débranchez la batterie, en commençant par la borne négative. Mettez des gants et des lunettes de protection.</li>
<li>S'il faut lever la voiture, faites-le aux points prévus par la notice, puis posez-la sur des chandelles. Ne vous glissez jamais sous une voiture tenue par un cric seul.</li>
<li>Retirez le cache moteur. Photographiez le trajet de la <a href="/blog-pieces-auto/conseils/courroie-d-accessoire">courroie d'accessoire</a>, puis détendez-la avec l'outil prévu et retirez-la.</li>
<li>S'il faut démonter un <a href="/blog-pieces-auto/conseils/support-moteur">support moteur</a>, soutenez d'abord le moteur. Il ne doit pas pouvoir bouger.</li>
<li>Retirez les carters de distribution. Notez la place de chaque vis : leur longueur peut changer. Cherchez une trace d'huile près de la poulie.</li>
<li>Tournez le moteur lentement, à la main et dans son sens de rotation, par la vis du vilebrequin. Amenez-le au point de calage de la notice, puis vérifiez que les repères sont alignés.</li>
<li>Mettez en place les outils de blocage prévus pour ce moteur. Des traits de peinture ne les remplacent pas.</li>
<li>Relâchez le galet tendeur lentement, avec l'outil prévu : s'il est à ressort, il peut revenir d'un coup et blesser la main. Retirez la courroie de distribution.</li>
<li>À partir de là, ne tournez plus ni le vilebrequin ni l'arbre à cames, sauf si la notice le demande : les soupapes pourraient toucher les pistons.</li>
<li>Retenez la poulie avec son outil de maintien, puis desserrez sa vis. Ne prenez jamais appui sur les outils de calage : ils peuvent casser. Vérifiez dans la notice le sens de desserrage, car certaines vis ont un filetage inversé.</li>
<li>Retirez la poulie. Si elle reste collée sur l'arbre, utilisez l'extracteur prévu pour votre moteur.</li>
<li>Regardez l'ergot ou la clavette, la petite pièce qui place la poulie sur l'arbre. Si cette pièce est usée ou déformée, changez-la.</li>
</ol>
<p>Si la pompe à eau est à changer en même temps, videz le circuit de refroidissement moteur froid, dans un bac. Le liquide est toxique : gardez-le loin des enfants et des animaux.</p>$pp_txt$),
    ('525', '1067', 'S4_REPOSE', '918a4def3aaa2ff2f1731c80be4cb86a', '4b39942b8fd2ea21ca44bdddb77fa528',
     'Remontage de la poulie d''arbre à cames :',
     $pp_txt$<p>Montez la poulie d'arbre à cames neuve dans la position donnée par la notice, serrez sa vis au couple indiqué, puis contrôlez le calage avant de démarrer.</p>
<ol>
<li>Comparez la poulie neuve avec l'ancienne : dents, diamètre, trous, ergot et repères. Si un point diffère, ne la montez pas.</li>
<li>Changez la <a href="/blog-pieces-auto/conseils/bagues-d-etancheite-moteur">bague d'étanchéité de l'arbre à cames</a> si elle fuit ou si la notice le demande : l'huile abîmerait la courroie neuve.</li>
<li>Essuyez le bout de l'arbre et la poulie avec un chiffon propre.</li>
<li>Placez la poulie dans le bon sens, l'ergot bien en face de son trou. Elle doit s'appuyer à plat sur l'arbre.</li>
<li>Montez une vis neuve si la notice le demande. Retenez la poulie avec son outil de maintien, jamais avec les outils de calage, et serrez au couple de la notice. Sur certains moteurs, ce serrage se fait après la mise en tension de la courroie : suivez l'ordre indiqué.</li>
<li>Vérifiez que les outils de blocage sont en place et que les repères sont alignés. Posez la courroie de distribution neuve, sans la plier ni la forcer, puis réglez sa tension avec la méthode de la notice.</li>
<li>Retirez tous les outils de blocage.</li>
<li>Tournez le moteur à la main de deux tours complets, dans son sens de rotation, par la vis du vilebrequin. Si vous sentez une résistance anormale, arrêtez et cherchez la cause.</li>
<li>Contrôlez de nouveau le calage et la tension. Les outils de blocage doivent se remettre sans forcer. Sinon, reprenez le montage de la courroie.</li>
<li>Retirez encore une fois les outils de blocage. Remontez les carters, le support moteur et la courroie d'accessoire.</li>
<li>Si une roue a été retirée, remontez-la, reposez la voiture au sol, puis serrez ses vis au couple indiqué.</li>
<li>Si le circuit de refroidissement a été vidé, remplissez-le avec le liquide prévu par le constructeur, puis purgez l'air comme l'indique la notice.</li>
<li>Rebranchez la batterie, borne positive d'abord.</li>
</ol>$pp_txt$),
    ('conseil-1067-S5-1771439223128', '1067', 'S5', '321cae76b9502c6a8ea003c169006597', '10b26a07c3b032fd7594886bec1c158d',
     'Erreurs à éviter avec la poulie d''arbre à cames :',
     $pp_txt$<p>Une erreur sur cette pièce peut décaler la distribution et casser le moteur :</p>
<ol>
<li><b>Garder l'ancienne courroie</b> : usée, elle peut sauter des dents ou casser → changez-la en même temps que la poulie.</li>
<li><b>Remonter une poulie aux dents usées</b> : elle abîme la courroie neuve → montez une poulie aux dents intactes, prévue pour votre moteur.</li>
<li><b>Mal placer la poulie sur l'arbre</b> : une seule dent d'écart décale la distribution → placez l'ergot en face de son trou et utilisez les outils de calage.</li>
<li><b>Prendre appui sur les outils de calage pour dévisser ou serrer</b> : ils peuvent casser → retenez la poulie avec son outil de maintien.</li>
<li><b>Serrer la vis au jugé</b> : mal serrée, elle peut se desserrer et le calage se dérègle → prenez une clé dynamométrique et le couple de la notice.</li>
<li><b>Remettre une vis à usage unique</b> : elle s'est déformée au premier serrage et peut ne plus tenir → montez une vis neuve quand la notice le demande.</li>
<li><b>Tourner le moteur une fois la courroie retirée</b> : un piston peut tordre une soupape → laissez-le bloqué, sauf consigne de la notice.</li>
<li><b>Démarrer sans contrôler le calage</b> : le moteur peut être abîmé dès le démarrage → faites d'abord deux tours complets à la main, puis vérifiez les repères.</li>
<li><b>Démarrer sans les carters</b> : la courroie ou la poulie peut happer une main, des cheveux ou un vêtement → remontez tous les carters avant de démarrer.</li>
<li><b>Changer le déphaseur sans chercher la cause</b> : la panne peut venir de l'huile, d'un capteur ou de l'électrovanne qui le commande → faites d'abord lire les codes de défaut.</li>
</ol>$pp_txt$),
    ('conseil-1067-S6', '1067', 'S6', '71fd35d8a48d034c686535d35fb4e076', 'a2ffeaac8931375e6339b46ed20ef293',
     'Vérifications après le changement de la poulie d''arbre à cames',
     $pp_txt$<p>Contrôlez le calage, le bruit et le voyant moteur avant de reprendre la route, dans cet ordre :</p>
<ol>
<li><b>Moteur arrêté</b> : le calage a été contrôlé après deux tours à la main, la vis de la poulie est serrée au couple, les carters sont remontés et aucun outil ne reste dans le compartiment moteur.</li>
<li><b>Démarrage</b> : dans un endroit aéré, boîte au point mort ou sur P et frein serré, démarrez le moteur. Gardez les mains, les cheveux et les vêtements loin des courroies, des poulies et du ventilateur.</li>
<li><b>Bruit</b> : le moteur tourne sans claquement ni sifflement. Sinon, coupez-le tout de suite et reprenez le contrôle du calage.</li>
<li><b>Ralenti</b> : il reste régulier et le moteur ne cale pas. Sinon, coupez-le : le calage est peut-être faux.</li>
<li><b>Voyant moteur</b> : il s'éteint après le démarrage. S'il reste allumé, faites lire les codes de défaut : ils peuvent signaler un écart de calage ou un capteur d'arbre à cames mal remonté.</li>
<li><b>Déphaseur, si votre moteur en a un</b> : faites contrôler son fonctionnement avec un outil de diagnostic. Si la notice demande une remise à zéro dans le calculateur, faites-la faire.</li>
<li><b>Fuites</b> : moteur arrêté, regardez autour de la distribution et sous la voiture. Une trace d'huile ou de liquide doit être réparée avant de rouler.</li>
</ol>
<p>Terminez par un court essai sur route. Au moindre bruit anormal, arrêtez-vous dans un endroit sûr et coupez le moteur.</p>$pp_txt$),
    ('conseil-1067-S7-1771439223174', '1067', 'S7', '137a21489d6c490a23398b0e230e8c9c', '108dc0f2b7f673cd55a3b424ee035c2d',
     'Pièces à contrôler et à remplacer avec la poulie d''arbre à cames',
     $pp_txt$<p>Changer cette poulie oblige à ouvrir la distribution. Contrôlez ces pièces en même temps, moteur arrêté et clé retirée :</p>
<ul>
<li><b><a href="/pieces/courroie-de-distribution-306.html">Courroie de distribution</a></b> : elle est retirée pour atteindre la poulie. Montez-en une neuve, car une courroie qui a servi ne se remonte pas.</li>
<li><b><a href="/pieces/kit-de-distribution-307.html">Kit de distribution</a></b> : il réunit la courroie et ses galets. Un ancien galet peut se bloquer et faire casser une courroie neuve.</li>
<li><b><a href="/pieces/bagues-d-etancheite-moteur-3874.html">Bague d'étanchéité d'arbre à cames</a></b> : elle se trouve juste derrière la poulie. Si elle fuit, l'huile abîme la courroie.</li>
<li><b><a href="/pieces/arbre-a-came-566.html">Arbre à cames</a></b> : regardez le bout qui reçoit la poulie. Si l'ergot ou son logement est abîmé, la poulie ne se place plus correctement.</li>
<li><b><a href="/pieces/capteur-d-arbre-a-cames-3946.html">Capteur d'arbre à cames</a></b> : en panne, il peut allumer le même voyant qu'un déphaseur. Faites-le contrôler avant de commander.</li>
<li><b>Vis de la poulie</b> : elle se change quand la notice le demande, car elle peut s'être déformée au serrage.</li>
</ul>
<p>Votre moteur a une chaîne ? La pièce à contrôler est le pignon, avec le <a href="/pieces/kit-de-chaine-de-distribution-1389.html">kit de chaîne de distribution</a> : une chaîne neuve ne s'emboîte pas bien sur des pignons usés.</p>$pp_txt$),
    ('conseil-1067-S8-1771509162567', '1067', 'S8', 'f18e3e881ef9b2e3cd71682490b414e6', 'e840a8941ac89a9358bebeef8a2c835b',
     'Questions fréquentes sur la poulie d''arbre à cames :',
     $pp_txt$<details><summary><b>Peut-on changer une poulie d'arbre à cames soi-même ?</b></summary><p>Non, sauf si vous avez déjà ouvert une distribution et si vous avez la notice, les outils de calage du moteur et une clé dynamométrique. Un mauvais calage peut casser le moteur au premier démarrage. Confiez ce travail à un professionnel.</p></details>
<details><summary><b>Faut-il changer la courroie et les galets en même temps ?</b></summary><p>Oui, la courroie et les galets se changent ensemble, car ils s'usent en même temps. La poulie d'arbre à cames, elle, se change si ses dents sont abîmées.</p></details>
<details><summary><b>Poulie déphaseur ou capteur d'arbre à cames : lequel est en panne ?</b></summary><p>Le voyant seul ne le dit pas : il s'allume dans les deux cas. Un professionnel lit les codes de défaut, puis contrôle le capteur, l'huile et l'électrovanne avant de démonter le déphaseur.</p></details>
<details><summary><b>Quelle poulie d'arbre à cames pour un 1.5 dCi ?</b></summary><p>Celle qui correspond à votre voiture et à votre code moteur : le nom « 1.5 dCi » ne suffit pas. Choisissez votre véhicule, puis comparez les dents, la fixation et les repères avec ceux de l'ancienne poulie.</p></details>
<details><summary><b>Mon moteur a une chaîne : a-t-il une poulie d'arbre à cames ?</b></summary><p>Non, il a un pignon. Il a la même fonction, mais ses dents sont faites pour une chaîne. Une poulie prévue pour une courroie ne le remplace pas.</p></details>
<details><summary><b>Quel est le prix d'un changement de poulie d'arbre à cames ?</b></summary><p>Le prix dépend du véhicule et du type de pièce : une poulie simple n'est pas un déphaseur. La main-d'œuvre compte beaucoup, car il faut ouvrir la distribution. Demandez un devis qui sépare la poulie, la courroie, les galets et la main-d'œuvre.</p></details>$pp_txt$),
    ('conseil-1067-S_GARAGE-1775230111042', '1067', 'S_GARAGE', '5dcfa809824cd021f76870972086f750', 'fa9d3ffc3a15da196a37ecb36e73687f',
     'Quand confier le remplacement de la poulie d''arbre à cames à un professionnel :',
     $pp_txt$<div class="garage-callout"><p>Confiez cette intervention à un professionnel si vous n'avez pas l'habitude de la distribution : une erreur de calage peut casser le moteur.</p><p><strong>Faites-le aussi si :</strong></p><br>- vous n'avez pas la notice de votre moteur, ses outils de calage ou une clé dynamométrique<br>- votre moteur a un déphaseur ou plusieurs arbres à cames<br>- la courroie a cassé ou sauté des dents : il faut chercher les dégâts avant de remonter une poulie<br>- la vis de la poulie ne se desserre pas, ou la poulie reste collée sur l'arbre<br>- les repères ne sont plus alignés après deux tours à la main<br>- un bruit ou un voyant moteur persiste après le changement</div>$pp_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_poulie_arbre_a_came_r3) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_poulie_arbre_a_came_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PP poulie_arbre_a_came_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came_r3 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_poulie_arbre_a_came_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_poulie_arbre_a_came_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_poulie_arbre_a_came_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_poulie_arbre_a_came_r3)) THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came_r3 : une autre colonne a changé';
  END IF;
END
$oo_poulie_arbre_a_came_r3$;
