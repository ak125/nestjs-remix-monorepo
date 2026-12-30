-- =============================================================================
-- Migration : flexible de frein, texte servi de la page conseils R3 corrigé (mandat OJ)
-- Date      : 2026-12-26
-- Scope     : public.__seo_gamme_conseil, gamme 83, 11 lignes (S7 comprise) : titre et texte ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_title et meta_description.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : extrait du menu d'un autre site, signes de panne à la place des critères de choix,
--    démontage titré « Diagnostic », chiffres et couples sans deux sources, pièces sans raison,
--    titre et description Google sans accents.
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« Selon ATE »).
-- ORDRE : seule, avant ou après la R1 et le grand titre. La migration 20261226 du mandat OC
--    (guide d'achat sans lien) est déjà dans le texte de départ de la ligne S3.
-- GARDE : md5 du titre et du texte de chaque ligne, et des deux textes Google. Déjà corrigés :
--    rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261227_seo_r3_flexible_de_frein_texte_corrige_mandat_oj.down.sql, à la main.

DO $oj_flexible_r3$
DECLARE
  v_total  constant integer := 11;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oj_flexible_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oj_flexible_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('112', '83', 'S1', '49a3cc46dc6296fbb50081dd04972736', 'd7ab70d44140f556ba6493c57e207ee9',
     'Rôle et fonctionnement du flexible de frein :',
     $oj_txt$<p>Le flexible de frein d'une automobile est un tuyau souple qui amène le liquide de frein de la conduite rigide jusqu'à l'<a href="/pieces/etrier-de-frein-78.html">étrier</a> ou au <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a>. Il suit les mouvements de la roue quand vous tournez ou que la suspension bouge.</p>
<p>Quand vous appuyez sur la pédale, le liquide y passe sous forte pression. Des tresses renforcent donc son caoutchouc.</p>
<p>Avec le temps, ce caoutchouc vieillit. Il peut se fendre, gonfler ou fuir, et le freinage devient moins sûr.</p>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/flexible-de-frein">définition du flexible de frein</a>.</p>$oj_txt$),
    ('114', '83', 'S2', '1152693ad8e818937501965086406cd8', 'e73778ba98c66e9f5e8776d2713ffb11',
     'Quand changer le flexible de frein :',
     $oj_txt$<p>Un flexible de frein craquelé, gonflé, frotté ou qui fuit se change tout de suite. Agissez avant la panne : s'il éclate, le freinage peut disparaître.</p>
<p>Ces signes doivent vous alerter :</p>
<ul>
<li>des craquelures ou des fentes dans le caoutchouc</li>
<li>une bosse, ou un flexible qui gonfle quand on appuie sur la pédale</li>
<li>une trace de frottement ou une coupure</li>
<li>une trace humide sur le flexible ou ses raccords, ou une odeur de liquide de frein près de la roue</li>
<li>une pédale molle, ou un niveau de liquide de frein qui baisse</li>
<li>une voiture qui tire d'un côté au freinage</li>
<li>une roue qui reste freinée quand vous relâchez la pédale : le flexible est peut-être bouché à l'intérieur</li>
</ul>
<p>Regardez surtout les deux bouts du flexible, près des raccords : les défauts s'y trouvent souvent. Faites-le contrôler à chaque entretien de la voiture.</p>
<p>Selon ATE, un flexible fissuré peut céder sans prévenir : ne roulez pas avec. Ne roulez pas non plus avec une fuite, une pédale molle ou un niveau sous le repère MIN. Selon ATE, si le voyant rouge de frein s'allume en roulant, arrêtez-vous et ne reprenez pas la route.</p>$oj_txt$),
    ('abd5435d-1123-4015-962e-1cfb2519fd5e', '83', 'S3', '69faf0ac20724b2ded7759558f0d5706', 'a2bec8446caa42b7f8dc8c0f9bd91c28',
     'Comment choisir un flexible de frein adapté à son véhicule :',
     $oj_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : le flexible doit être prévu pour la marque, le modèle et la motorisation de votre voiture.</li>
<li><b>Date</b> : la période indiquée sur le produit doit comprendre la date de votre voiture.</li>
<li><b>Position</b> : avant ou arrière, gauche ou droite.</li>
<li><b>Longueur</b> : elle doit laisser bouger la roue sans tirer sur le flexible. Selon ATE, les dimensions doivent être celles prévues par le constructeur.</li>
<li><b>Raccords</b> : le type et le filetage doivent être les mêmes que sur votre voiture, aux deux bouts.</li>
<li><b>Joints</b> : si le raccord est un raccord banjo, prévoyez des joints neufs.</li>
<li><b>Matière</b> : le caoutchouc renforcé et la tresse métallique existent. Prenez un modèle prévu pour votre véhicule.</li>
<li><b>Les deux côtés</b> : selon ATE, les pièces d'un même essieu se changent en général par paire.</li>
<li><b>En cas de doute</b> : gardez votre carte grise à portée de main. Le numéro d'identification du véhicule (VIN), en case E, aide à trouver la bonne référence.</li>
</ul>$oj_txt$),
    ('115', '83', 'S4_DEPOSE', '924cd3368da587f7a198adab7d5a680f', '87964495a09caa6cdd6e7400497133f1',
     'Démontage du flexible de frein :',
     $oj_txt$<p>Changer un flexible de frein demande d'ouvrir le circuit de freinage. Plusieurs fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>À réunir :</b> un cric, des chandelles, des cales, des gants, une clé à tuyauter, une seconde clé pour tenir le raccord, une clé dynamométrique, un bouchon propre pour la conduite, un récipient, du papier absorbant, de l'eau, le matériel de purge et du liquide de frein neuf du type demandé par le constructeur. Ajoutez des joints neufs si le raccord est un raccord banjo.</p>
<p><b>Pendant tout le travail :</b> selon Brembo, n'appuyez pas sur la pédale de frein tant que le circuit est ouvert. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive. Évitez tout contact du liquide de frein avec la peau et les yeux.</p>
<ol>
  <li>Laissez refroidir les freins. Selon Toyota, les roues et la zone des freins sont très chaudes juste après un trajet : n'y touchez pas.</li>
  <li>Garez la voiture sur un sol plat et stable, puis calez les roues qui restent au sol.</li>
  <li>Desserrez un peu les vis de roue, puis levez la voiture aux points de levage prévus.</li>
  <li>Posez tout de suite la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li>Mettez les gants, puis démontez la roue.</li>
  <li>Notez le chemin du flexible, ses supports et ses agrafes : le neuf doit suivre le même.</li>
  <li>Placez un récipient et du papier absorbant sous les raccords.</li>
  <li>Regardez dans la notice du constructeur quel bout se démonte en premier.</li>
  <li>Dévissez le raccord de la conduite rigide avec la clé à tuyauter. Tenez le raccord du flexible avec la seconde clé, pour ne pas tordre la conduite.</li>
  <li>Fermez aussitôt la conduite rigide avec un bouchon propre, pour que le bocal de liquide ne se vide pas. Selon Delphi, ne mettez jamais de pince sur un flexible : écrasé, il peut se boucher ou fuir.</li>
  <li>Retirez l'agrafe qui tient le flexible à son support.</li>
  <li>Dévissez l'autre bout, sur l'étrier ou sur le cylindre de roue. Si c'est un raccord banjo, retirez aussi les anciens joints.</li>
  <li>S'il faut démonter l'étrier, tenez-le : il ne doit jamais pendre au flexible. Nos <a href="/blog-pieces-auto/conseils/etrier-de-frein">conseils sur l'étrier de frein</a> détaillent ce travail.</li>
  <li>Essuyez tout de suite le liquide qui coule, puis rincez à l'eau : il abîme la peinture. Selon Kia, en cas de projection dans les yeux, rincez aussitôt à grande eau et voyez un médecin.</li>
  <li>Contrôlez la conduite rigide, ses raccords et l'<a href="/pieces/etrier-de-frein-78.html">étrier</a> ou le <a href="/pieces/cylindre-de-roue-277.html">cylindre de roue</a>. Si une pièce est rouillée, abîmée ou fuit, remplacez-la avant de continuer.</li>
</ol>$oj_txt$),
    ('116', '83', 'S4_REPOSE', '122037d60952195ef3e2bee0fac8bde7', 'e7bc6daabd3d06d11bfdcf1752fffa8a',
     'Remontage du flexible de frein : procédure complète',
     $oj_txt$<p>Le flexible neuf ne doit être ni tordu, ni tendu, ni toucher une autre pièce. Selon HELLA, un mauvais montage met des vies en danger.</p>
<ol>
  <li>Comparez le flexible neuf avec l'ancien : longueur, raccords et fixations. S'il est différent, ne le montez pas.</li>
  <li>Ne mettez jamais d'huile ni de graisse minérale sur le flexible : elles abîment son caoutchouc.</li>
  <li>Si le raccord est un raccord banjo, posez un joint neuf de chaque côté.</li>
  <li>Vissez d'abord les raccords à la main, sans forcer. Suivez l'ordre donné par le constructeur.</li>
  <li>Faites passer le flexible au même endroit que l'ancien, puis remettez-le dans ses supports et ses agrafes.</li>
  <li>Vérifiez qu'il n'est pas tordu. S'il porte une ligne sur toute sa longueur, elle doit rester droite.</li>
  <li>Serrez les raccords au couple donné par le constructeur. Tenez le raccord du flexible avec la seconde clé, pour qu'il ne se torde pas.</li>
  <li>Tournez le volant à fond d'un côté, puis de l'autre. Le flexible ne doit ni se tendre, ni se plier, ni toucher la roue, la suspension ou la carrosserie. Selon HELLA, il doit rester loin de l'échappement.</li>
  <li>Faites les mêmes gestes de l'autre côté de l'essieu si vous changez les deux flexibles. Tous les raccords doivent être serrés avant la purge.</li>
  <li><b>Purgez le circuit : c'est obligatoire.</b> Commencez en général par la roue la plus éloignée du maître-cylindre, mais suivez d'abord l'ordre du constructeur. Avec l'ABS ou l'ESP, un outil de diagnostic peut être nécessaire.</li>
  <li>Branchez un tuyau sur la vis de purge et mettez l'autre bout dans un récipient. Ouvrez la vis, puis appuyez plusieurs fois sur la pédale : le liquide sort. Gardez toujours du liquide neuf dans le bocal pendant la purge.</li>
  <li>Gardez la pédale enfoncée, fermez la vis, puis relâchez la pédale. Recommencez jusqu'à ce que le liquide sorte sans bulle d'air. Selon ATE, évitez la purge par dépression : de l'air peut entrer dans le circuit.</li>
  <li>Complétez le liquide jusqu'au repère MAX, puis fermez le bocal. Ne mélangez pas deux types de liquide et ne jetez pas le liquide usagé dans la nature.</li>
  <li>Appuyez plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme. Si elle reste molle, refaites la purge et ne roulez pas.</li>
  <li>Remontez les roues, reposez la voiture au sol, puis serrez les vis de roue en croix, au couple donné par le constructeur. Selon Kia, la roue doit être bien plaquée et ses vis sans huile ni graisse, sinon elle peut se détacher.</li>
  <li>Une fois la voiture au sol, vérifiez encore que le flexible ne touche rien, volant tourné à fond des deux côtés.</li>
</ol>$oj_txt$),
    ('25697626-2c04-4fa1-8594-f7e300b2a9dd', '83', 'S5', '589f72e5fa14c8c34169d1e331b1714d', '8b44b197e0a705870128ec0d5a1351f6',
     'Erreurs à éviter avec le flexible de frein :',
     $oj_txt$<ol>
  <li><strong>Tordre le flexible au montage</strong> — il s'abîme et peut fuir → suivre la ligne marquée sur le flexible et le tenir avec une seconde clé</li>
  <li><strong>Le laisser frotter ou se tendre</strong> — le caoutchouc s'use ou se déchire → vérifier son passage, volant tourné à fond des deux côtés</li>
  <li><strong>Pincer le flexible pour arrêter le liquide</strong> — selon Delphi, écrasé, il peut se boucher ou fuir → fermer la conduite rigide avec un bouchon propre</li>
  <li><strong>Prendre un flexible de la mauvaise longueur</strong> — trop court, il se tend ; trop long, il peut toucher une autre pièce → le comparer avec l'ancien avant le montage</li>
  <li><strong>Remettre les anciens joints du raccord banjo</strong> — le raccord peut fuir → monter des joints neufs</li>
  <li><strong>Serrer trop fort ou au hasard</strong> — le raccord peut s'abîmer et fuir → visser à la main, puis serrer au couple du constructeur</li>
  <li><strong>Appuyer sur la pédale trop tôt</strong> — selon Brembo, il ne faut pas l'enfoncer pendant le travail → attendre que tous les raccords soient serrés</li>
  <li><strong>Oublier la purge</strong> — l'air entré dans le circuit rend la pédale molle et le freinage dangereux → purger le circuit après chaque ouverture</li>
  <li><strong>Laisser le bocal se vider pendant la purge</strong> — de l'air rentre dans le circuit → surveiller le niveau et rajouter du liquide neuf</li>
  <li><strong>Garder un flexible craquelé</strong> — selon ATE, il peut céder sans prévenir → le changer avant de reprendre la route</li>
  <li><strong>Changer un seul côté</strong> — le freinage peut devenir inégal → selon ATE, changer en général les pièces du même essieu par paire</li>
  <li><strong>Prendre un liquide déjà ouvert ou d'un autre type</strong> — le freinage peut devenir moins sûr → utiliser du liquide neuf, du type demandé par le constructeur</li>
</ol>$oj_txt$),
    ('conseil-83-S_GARAGE-1772761122266', '83', 'S_GARAGE', '0660508783c8421bf04dd74a2f05016c', 'cb448e6f556dc2021b5245b06b2bf8dd',
     'Quand confier le remplacement du flexible de frein à un professionnel :',
     $oj_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- un raccord est rouillé, abîmé ou ne se dévisse pas<br>- la conduite rigide est rouillée ou s'est tordue<br>- vous ne trouvez pas d'où vient la fuite<br>- vous n'avez pas le matériel pour purger le circuit<br>- votre voiture demande un outil de diagnostic pour la purge<br>- la pédale reste molle après la purge<br>- vous n'avez pas de clé dynamométrique ou les couples du constructeur<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$oj_txt$),
    ('8ea364d5-9950-4b85-a16b-0ff9ea3bb241', '83', 'S6', '9fc706695cee2dcbd027812ab066d52a', 'c3396e6813b41308c7d775fad2a30df9',
     'Vérifications après remplacement du flexible de frein',
     $oj_txt$<p>Faites les premiers contrôles à l'arrêt. Ne reprenez pas la route si l'un d'eux n'est pas bon.</p>
<ul>
<li><b>Pédale</b> : elle doit être ferme et le rester. Si elle est molle ou s'enfonce, ne roulez pas : il peut y avoir une fuite ou de l'air dans le circuit.</li>
<li><b>Fuites</b> : moteur en marche et frein à main serré, appuyez fort sur la pédale, puis regardez les raccords aux deux bouts du flexible. S'il y a une trace humide, ne roulez pas.</li>
<li><b>Passage du flexible</b> : volant tourné à fond des deux côtés, il ne doit toucher ni la roue, ni la suspension, ni la carrosserie.</li>
<li><b>Liquide de frein</b> : le niveau doit être entre MIN et MAX. S'il baisse, faites chercher la fuite avant de rouler.</li>
<li><b>Premier essai</b> : si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. La voiture doit freiner droit.</li>
<li><b>Virages</b> : tournez à gauche et à droite à basse vitesse. Aucun bruit de frottement ne doit venir de la roue.</li>
<li><b>Après l'essai</b> : arrêtez-vous et cherchez de nouveau une fuite aux deux raccords.</li>
<li><b>Quand s'arrêter</b> : arrêtez-vous et faites contrôler les freins si la pédale devient molle, si du liquide coule, si la voiture tire d'un côté, si une roue chauffe ou si le flexible gonfle ou frotte.</li>
</ul>$oj_txt$),
    ('117', '83', 'S7', '23b260fe91188b13bf7ecad5652a97d6', '1f6c3083715e555f99e3b343b6a945e0',
     'Pièces à contrôler et à remplacer avec le flexible de frein',
     $oj_txt$<p>Le flexible est démonté et le circuit est ouvert : profitez-en pour contrôler ces pièces.</p>
<ul>
<li><strong><a href="/pieces/etrier-de-frein-78.html">Étrier de frein</a></strong> : Le flexible y amène le liquide. Remplacez l'étrier s'il fuit ou si son piston reste bloqué.</li>
<li><strong><a href="/pieces/cylindre-de-roue-277.html">Cylindre de roue</a></strong> : Sur un frein à tambour, le flexible peut l'alimenter. Remplacez-le s'il fuit ou si ses pistons sont bloqués.</li>
<li><strong><a href="/pieces/plaquette-de-frein-402.html">Plaquettes de frein</a></strong> : Si du liquide a coulé dessus, remplacez-les sur les deux roues : une garniture salie freine mal.</li>
<li><strong><a href="/pieces/machoires-de-frein-70.html">Mâchoires de frein</a></strong> : Sur un frein à tambour, remplacez-les aussi si du liquide les a salies.</li>
<li><strong><a href="/pieces/maitre-cylindre-de-frein-258.html">Maître-cylindre de frein</a></strong> : Si la pédale reste molle ou descend trop loin après la purge, ne roulez pas et faites-le contrôler.</li>
</ul>$oj_txt$),
    ('647997d4-370d-4297-b504-a05d592746bb', '83', 'S8', '6ebaca477b237dbcf18c8dc8b4ef1725', '2058ca9c230e6bb8edd45cc46893c5e4',
     'Questions fréquentes sur le flexible de frein :',
     $oj_txt$<details><summary><b>Où se trouve le flexible de frein ?</b></summary><p>Près de la roue, entre la conduite rigide fixée à la voiture et le frein. Il arrive sur l'étrier d'un frein à disque ou sur le cylindre de roue d'un frein à tambour.</p></details>

<details><summary><b>Comment savoir si un flexible de frein est usé ou endommagé ?</b></summary><p>Son caoutchouc est fendu, gonflé, frotté ou humide. En roulant, la pédale devient molle, la voiture tire d'un côté au freinage ou une roue reste freinée. Regardez surtout près des deux raccords.</p></details>

<details><summary><b>Quels sont les symptômes d'un flexible de frein bouché ?</b></summary><p>La roue reste freinée quand vous relâchez la pédale, ou la voiture tire d'un côté au freinage. Le caoutchouc s'est défait à l'intérieur et gêne le passage du liquide. Un étrier bloqué donne des signes proches : lisez nos <a href="/blog-pieces-auto/conseils/etrier-de-frein">conseils sur l'étrier de frein</a> et faites contrôler les deux pièces avant de rouler.</p></details>

<details><summary><b>Peut-on rouler avec un flexible de frein craquelé ou qui fuit ?</b></summary><p>Non. Selon ATE, un flexible fissuré peut céder sans prévenir. En cas de fuite du flexible de frein, le freinage faiblit et peut disparaître : selon ATE, il faut faire remorquer la voiture.</p></details>

<details><summary><b>Que se passe-t-il si on attend pour le changer ?</b></summary><p>Le flexible s'abîme encore, puis il peut fuir, se boucher ou éclater. Vous risquez alors de ne plus pouvoir freiner normalement.</p></details>

<details><summary><b>Faut-il changer les flexibles de frein des deux côtés ?</b></summary><p>Oui, de préférence. Selon ATE, les pièces d'un même essieu se changent en général par paire, pour garder un freinage équilibré à gauche et à droite.</p></details>

<details><summary><b>Faut-il changer autre chose en même temps ?</b></summary><p>Oui, les joints si le raccord est un raccord banjo, et du liquide neuf pour la purge. Changez aussi les plaquettes ou les mâchoires salies par du liquide de frein : voyez nos conseils sur les <a href="/blog-pieces-auto/conseils/plaquette-de-frein">plaquettes de frein</a> et les <a href="/blog-pieces-auto/conseils/machoires-de-frein">mâchoires de frein</a>.</p></details>

<details><summary><b>Peut-on changer un flexible de frein sans purger le circuit ?</b></summary><p>Non. De l'air entre dans le circuit dès qu'il est ouvert, et la pédale devient molle. Fermer la conduite avec un bouchon limite l'écoulement, mais ne remplace pas la purge.</p></details>

<details><summary><b>Peut-on remplacer un flexible de frein soi-même ?</b></summary><p>Seulement avec de l'expérience, le bon matériel pour lever la voiture et de quoi purger le circuit. Plusieurs fabricants réservent ce travail à une personne qualifiée. Au moindre doute, passez par un professionnel.</p></details>

<details><summary><b>Tous les combien changer les flexibles de frein ?</b></summary><p>Aucun âge ni kilométrage ne vaut pour toutes les voitures : les fabricants donnent des repères différents. Faites-les contrôler à chaque entretien et changez-les dès qu'ils sont abîmés.</p></details>

<details><summary><b>Quel est le prix du changement d'un flexible de frein ?</b></summary><p>Il réunit le prix de la pièce, le liquide neuf, la main-d'œuvre et la purge. Le prix de chaque <a href="/pieces/flexible-de-frein-83.html">flexible de frein</a> s'affiche une fois votre véhicule sélectionné. Demandez au garage un devis qui sépare les pièces et la main-d'œuvre.</p></details>$oj_txt$),
    ('53d7eb61-b43d-40d6-b5b9-20cec7600b82', '83', 'META', '61d68b5b2962c91c946be885b94c7877', 'b4720a2b9391cba7f6b92aaa3d6c0e07',
     'Consulter aussi nos conseils sur le flexible de frein :',
     $oj_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/etrier-de-frein">Changer l'étrier de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/cylindre-de-roue">Changer le cylindre de roue</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/plaquette-de-frein">Changer les plaquettes de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/machoires-de-frein">Changer les mâchoires de frein</a></b>.$oj_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oj_flexible_r3) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 65 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oj_flexible_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 65 AND p.skp_pg_id = 83;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'e97d713b2f7061d1d3c5e684e3052a0a' THEN
    RAISE NOTICE 'mandat OJ flexible_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '360bfb9e41a44e7795fd99818be95d7f' THEN
    RAISE EXCEPTION 'mandat OJ flexible_r3 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '360bfb9e41a44e7795fd99818be95d7f' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oj_flexible_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oj_flexible_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OJ flexible_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oj_flexible_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OJ flexible_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oj_flexible_r3)) THEN
    RAISE EXCEPTION 'mandat OJ flexible_r3 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 65 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OJ flexible_r3 : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Flexible de frein bouché ou craquelé : quand le changer'::text,
           'meta_description', 'Flexible de frein craquelé, bouché ou qui fuit : les signes, comment choisir le bon modèle, les étapes du changement et la purge du circuit.'::text)
   WHERE p.skp_id = 65 AND p.skp_pg_id = 83
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '360bfb9e41a44e7795fd99818be95d7f';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 65)
     OR 'e97d713b2f7061d1d3c5e684e3052a0a' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 65) THEN
    RAISE EXCEPTION 'mandat OJ flexible_r3 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$oj_flexible_r3$;
