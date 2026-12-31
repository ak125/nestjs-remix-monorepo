-- =============================================================================
-- Migration : témoin d'usure, texte servi de la page conseils R3 corrigé (mandat OE)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil, gamme 407, 11 lignes : titre et texte ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_title et meta_description.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : le démontage portait un diagnostic ; chandelles et cales absentes, piston repoussé après
--    le montage, distances et kilométrages sans source, mauvais accords, phrases internes, liens sans numéro.
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« Selon Brembo »).
-- ORDRE : la ligne S3 est acceptée telle qu'elle est avant ou après la migration
--    20261226 du mandat OC (guide d'achat sans lien). Aucun autre état.
-- GARDE : md5 du titre et du texte de chaque ligne, et des deux textes Google. Déjà corrigés :
--    rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261226_seo_r3_temoin_d_usure_texte_corrige_mandat_oe.down.sql, à la main.

DO $oe_temoin_d_usure_r3$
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
  CREATE TEMP TABLE oe_temoin_d_usure_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_avant_bis text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oe_temoin_d_usure_r3 (id, pg_id, section, md5_avant, md5_avant_bis, md5_apres, titre, texte) VALUES
    ('299', '407', 'S1', '6e0516f525f79d405ffda370313206d4', NULL, '49df6cd02d4ff3798e1ccdb1c07ac286',
     'Rôle du témoin d''usure :',
     $oe_txt$<p>Le témoin d'usure prévient que les <a href="/pieces/plaquette-de-frein-402.html">plaquettes de frein</a> sont usées. Il se trouve sur la plaquette ou dans sa garniture, la matière qui frotte sur le <a href="/pieces/disque-de-frein-82.html">disque</a>.</p>
<p>Le témoin à languette est une petite pièce en métal. Quand la garniture est usée, elle touche le disque et fait un bruit strident.</p>
<p>Le témoin électrique est un petit capteur relié à la voiture par un câble. Quand la garniture est usée, il allume un voyant au tableau de bord. Sur certaines voitures, le système indique aussi ce qu'il reste de garniture.</p>
<p>Le témoin prévient, mais il ne protège pas les freins : après une alerte, ce sont les plaquettes et les disques qu'il faut contrôler.</p>
<p>Pour en savoir plus, lisez la définition du <a href="/reference-auto/temoin-d-usure">témoin d'usure</a>.</p>$oe_txt$),
    ('300', '407', 'S2', '06c7af8289e348a394bb91ec64d53d93', NULL, '75b7c632d33eacfe7c424b3b35a9fec5',
     'Quand changer le témoin d''usure :',
     $oe_txt$<p>Prévoyez un témoin électrique neuf quand vous changez les plaquettes : c'est conseillé. Un témoin abîmé se remplace toujours.</p>
<p>Deux signes doivent vous alerter :</p>
<ul>
<li><b>Un voyant d'usure des plaquettes au tableau de bord</b> : c'est l'alerte du témoin électrique.</li>
<li><b>Un bruit strident au freinage</b> : c'est l'alerte du témoin à languette, dont le métal touche le disque.</li>
</ul>
<p>Dans les deux cas, faites mesurer les plaquettes sans attendre. Changez-les quand il reste moins de 3 mm de garniture. Si le constructeur donne une autre limite, elle passe avant. Avec des plaquettes usées, la voiture met plus de distance à s'arrêter et les disques peuvent s'abîmer.</p>
<p>Un voyant de frein n'annonce pas toujours des plaquettes usées : cherchez son dessin dans la notice du véhicule et regardez aussi le niveau du liquide de frein.</p>
<p>Faites aussi contrôler les freins sans attendre une alerte : toutes les plaquettes n'ont pas de témoin. Si la voiture freine moins bien, faites-les contrôler même si aucun voyant n'est allumé.</p>$oe_txt$),
    ('conseil-407-S3-1771439265841', '407', 'S3', '483952c02e0543259c954e1be087f0a9', '5daac8bc94d92bf69fadf722edae6222', 'a24e3d305754d27c326f668204a595a5',
     'Comment choisir votre témoin d''usure :',
     $oe_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : le témoin doit être prévu pour la marque, le modèle et la motorisation de votre voiture.</li>
<li><b>Type</b> : à languette ou électrique. L'un ne remplace pas l'autre : reprenez le type d'origine.</li>
<li><b>Essieu</b> : avant ou arrière.</li>
<li><b>Câble et prise</b> : pour un témoin électrique, la longueur du câble et la forme de la prise doivent être les mêmes.</li>
<li><b>Nombre</b> : il change selon la voiture. Comptez les témoins montés avant de commander.</li>
<li><b>Plaquettes neuves</b> : certaines sont livrées avec leur témoin. Vérifiez-le avant de l'acheter à part.</li>
<li><b>Prix</b> : il dépend du véhicule, du type de témoin et de la marque. Il s'affiche sur chaque produit.</li>
</ul>
<p>Pour voir les références prévues pour votre voiture, choisissez-la sur la page <a href="/pieces/temoin-d-usure-407.html">témoin d'usure</a>.</p>$oe_txt$),
    ('301', '407', 'S4_DEPOSE', '1ec6711f55230e3d3814451fa6009ad5', NULL, '89fb05716a150d794d4c5e7ded4713fa',
     'Démontage du témoin d''usure :',
     $oe_txt$<p>La notice du constructeur passe avant les consignes de cette page. Ce travail touche aux freins. Au moindre doute, confiez-le à un professionnel.</p>
<p>Ces étapes concernent le témoin électrique. Un témoin à languette fixé à la plaquette se change avec elle : suivez alors nos <a href="/blog-pieces-auto/conseils/plaquette-de-frein">conseils sur les plaquettes de frein</a>.</p>
<p><b>À réunir :</b> un cric, des chandelles, des cales, des gants, un masque, un crochet pour tenir l'étrier, une clé dynamométrique et le bon nombre de témoins neufs. Il faut aussi les couples de serrage du constructeur. Un outil de diagnostic est nécessaire si le frein de stationnement est électrique ou si la notice le demande pour remettre l'alerte à zéro.</p>
<p><b>Pendant tout le travail :</b> selon Brembo, n'appuyez pas sur la pédale de frein et ne serrez pas le frein de stationnement. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.</p>
<ol>
  <li>Laissez refroidir les freins. Selon Toyota, les roues et la zone des freins sont très chaudes juste après un trajet : n'y touchez pas.</li>
  <li>Garez la voiture sur un sol plat et stable, et calez les roues qui restent au sol.</li>
  <li>Si le frein de stationnement est électrique, mettez les étriers arrière en mode entretien avec l'outil de diagnostic. Sans cet outil, ne touchez pas aux plaquettes arrière.</li>
  <li>Desserrez un peu les vis de roue, puis levez la voiture aux points de levage prévus.</li>
  <li>Posez tout de suite la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li>Mettez les gants et le masque, puis démontez la roue.</li>
  <li>Notez le passage du câble du témoin. Débranchez sa prise, puis sortez le câble de ses attaches.</li>
  <li>Démontez l'étrier comme le demande la notice. Accrochez-le : il ne doit jamais pendre au flexible.</li>
  <li>Notez la place du témoin, puis retirez-le de la plaquette.</li>
  <li>Mesurez la garniture des plaquettes. S'il reste moins de 3 mm, ou moins que la limite du constructeur, changez les plaquettes des deux roues de l'essieu.</li>
</ol>$oe_txt$),
    ('302', '407', 'S4_REPOSE', '0d410e606396e2ffcc55f965380ac77d', NULL, '6a987cea64494f9fd1373c0b8eb6ef52',
     'Remontage du témoin d''usure : procédure complète',
     $oe_txt$<p>Vérifiez d'abord que le témoin neuf est bien celui de votre voiture : même type, même essieu, même prise et même longueur de câble que l'ancien.</p>
<ol>
  <li>Contrôlez les disques. Remplacez les deux disques de l'essieu si l'un d'eux est fissuré, profondément rayé ou plus mince que le minimum gravé dessus.</li>
  <li>Si vous montez des plaquettes neuves, suivez aussi nos <a href="/blog-pieces-auto/conseils/plaquette-de-frein">conseils sur les plaquettes de frein</a> : ils expliquent comment repousser le piston sans l'abîmer.</li>
  <li>Fixez le témoin neuf sur la plaquette, à la place notée, avant de remettre la plaquette. Il doit bien tenir.</li>
  <li>Remettez les ressorts et les clips à leur place, puis les plaquettes, garniture contre le disque.</li>
  <li>Remontez l'étrier sans tordre le flexible. Serrez ses vis au couple donné par le constructeur, avec une clé dynamométrique.</li>
  <li>Remettez le câble dans ses attaches, par le même passage. Il ne doit toucher ni le disque ni la roue.</li>
  <li>Branchez la prise jusqu'au bout, puis vérifiez qu'elle tient.</li>
  <li>Refaites le travail sur chaque roue qui a un témoin à changer. Si vous changez les plaquettes, faites toujours les deux roues de l'essieu.</li>
  <li>Remontez la roue, reposez la voiture au sol, puis serrez les vis de roue au couple donné par le constructeur. Selon Kia, la roue doit être bien plaquée et ses vis sans huile ni graisse, sinon elle peut se détacher.</li>
  <li>Si le frein de stationnement est électrique, remettez-le en service avec l'outil de diagnostic.</li>
  <li>Avant de démarrer le moteur, appuyez plusieurs fois sur la pédale jusqu'à ce qu'elle devienne ferme. Selon ATE, sans cela, le premier freinage ne marche pas. Si elle reste molle, ne roulez pas.</li>
  <li>Si la notice du véhicule le demande, remettez l'alerte d'usure à zéro avec la méthode du constructeur.</li>
</ol>$oe_txt$),
    ('conseil-407-S5-1771439230480', '407', 'S5', '40115b3245955a1b723ecd07fcf48bfb', NULL, '56ab6129537546b0b1c8e008d3d2c6ed',
     'Erreurs à éviter avec le témoin d''usure :',
     $oe_txt$<ol>
  <li><strong>Changer le témoin sans mesurer les plaquettes</strong> — vous risquez de rouler avec des plaquettes usées → mesurer la garniture à chaque alerte</li>
  <li><strong>Attendre avec le voyant allumé</strong> — la voiture met plus de distance à s'arrêter et les disques peuvent s'abîmer → faire contrôler les freins sans attendre</li>
  <li><strong>Remettre un ancien témoin électrique avec des plaquettes neuves</strong> — vous risquez de ne plus être prévenu de l'usure → monter un témoin neuf</li>
  <li><strong>Confondre témoin électrique et témoin à languette</strong> — l'un ne remplace pas l'autre et vous risquez de ne plus être prévenu → reprendre le type d'origine</li>
  <li><strong>Mal brancher la prise</strong> — l'alerte peut ne plus marcher ou rester allumée → enfoncer la prise jusqu'au bout</li>
  <li><strong>Laisser le câble toucher le disque ou la roue</strong> — il peut s'abîmer → le remettre dans ses attaches</li>
  <li><strong>Couper le câble du témoin ou relier ses fils entre eux</strong> — vous ne serez plus prévenu de l'usure → garder un témoin qui fonctionne, bien branché</li>
</ol>$oe_txt$),
    ('conseil-407-S6', '407', 'S6', '2567154130afdfd8cd110776df302423', NULL, '48bb09c9e762c38bcbfa586b30aa697e',
     'Vérifications après remplacement du témoin d''usure',
     $oe_txt$<p>Faites les premiers contrôles à l'arrêt.</p><ul><li><b>Pédale</b> : elle doit être ferme. Si elle est molle ou descend trop loin, ne roulez pas et faites contrôler les freins.</li><li><b>Liquide de frein</b> : le niveau doit être entre MIN et MAX. Selon Brembo, un mauvais niveau peut faire fuir le liquide et affaiblir le freinage.</li><li><b>Voyant</b> : mettez le contact et vérifiez que l'alerte d'usure s'éteint. Si elle reste allumée, contrôlez la prise, puis la remise à zéro si la notice en demande une. Si rien ne change, voyez un professionnel.</li><li><b>Câble</b> : il est dans ses attaches et ne touche ni le disque ni la roue, y compris quand vous tournez le volant. Regardez-le à nouveau après le premier trajet.</li><li><b>Premier essai</b> : si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. Arrêtez-vous et faites contrôler les freins si vous entendez un bruit de frottement ou si vous sentez une odeur de brûlé.</li><li><b>Plaquettes neuves</b> : évitez les freinages brusques pendant les premiers trajets et gardez plus de distance.</li></ul>$oe_txt$),
    ('conseil-407-S_GARAGE-1772763623064', '407', 'S_GARAGE', 'f5a8b1dc47e8c7c7e915808d67c4b55a', NULL, 'd24b1c7d4e247ff8a7a0b6010de89447',
     'Quand confier le remplacement du témoin d''usure à un professionnel :',
     $oe_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- le frein de stationnement est électrique et vous n'avez pas l'outil de diagnostic<br>- la notice demande un appareil de diagnostic pour remettre l'alerte à zéro<br>- le voyant reste allumé après le remplacement<br>- la pédale est molle ou descend trop loin<br>- les disques sont rayés, fissurés ou trop minces<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$oe_txt$),
    ('303', '407', 'S7', '89fdcca96ef468395108016621ffc731', NULL, '64985cdf7a4f45e59af4508e95776cf0',
     'Pièces à contrôler et à remplacer avec le témoin d''usure :',
     $oe_txt$<p>Le témoin signale l'usure des plaquettes. Contrôlez donc aussi les pièces qui travaillent avec elles.</p>
<ul>
<li><strong><a href="/pieces/plaquette-de-frein-402.html">Plaquettes de frein</a></strong> : Mesurez la garniture. Changez-les quand il reste moins de 3 mm, ou avant si le constructeur donne une autre limite. Remplacez toujours les plaquettes des deux roues de l'essieu.</li>
<li><strong><a href="/pieces/disque-de-frein-82.html">Disque de frein</a></strong> : Des plaquettes trop usées peuvent l'abîmer. S'il est fissuré, profondément rayé ou plus mince que le minimum gravé dessus, remplacez les deux disques de l'essieu.</li>
<li><strong><a href="/pieces/etrier-de-frein-78.html">Étrier de frein</a></strong> : Il doit glisser librement sur ses guides. S'il est bloqué, il use les plaquettes trop vite ou de façon inégale : faites-le contrôler.</li>
<li><strong><a href="/pieces/flexible-de-frein-83.html">Flexible de frein</a></strong> : Vous l'avez sous les yeux quand la roue est démontée. S'il est craquelé, gonflé ou abîmé, remplacez-le.</li>
</ul>$oe_txt$),
    ('conseil-407-S8-1771439265888', '407', 'S8', 'c19018ec2e7475eb9ae2786a8fead0bc', NULL, 'ca80148378f81df31c545f7c0d9014d2',
     'Questions fréquentes sur le témoin d''usure :',
     $oe_txt$<details><summary><b>Comment savoir si mes plaquettes ont un témoin d'usure ?</b></summary><p>Regardez la plaquette. Une petite languette en métal fixée dessus est un témoin sonore. Un câble qui part de la plaquette et rejoint une prise est un témoin électrique. Toutes les plaquettes n'en ont pas.</p></details>

<details><summary><b>Où se trouve le témoin d'usure ?</b></summary><p>Sur la plaquette de frein ou dans sa garniture, derrière la roue. Le nombre de témoins change selon la voiture : la notice du constructeur le précise.</p></details>

<details><summary><b>Quel voyant s'allume quand les plaquettes sont usées ?</b></summary><p>Avec un témoin électrique, un voyant d'usure des plaquettes s'allume au tableau de bord. Son dessin est dans la notice du véhicule. Un témoin à languette n'allume rien : il fait un bruit strident au freinage.</p></details>

<details><summary><b>Peut-on rouler avec le voyant d'usure allumé ?</b></summary><p>Selon ATE, un voyant de frein rouge impose de s'arrêter tout de suite. Avec un voyant d'usure orange, il faut changer les plaquettes sans délai. Faites contrôler les freins sans attendre et ne comptez pas sur un nombre de kilomètres. Avec des plaquettes usées, la voiture met plus de distance à s'arrêter et les disques peuvent s'abîmer.</p></details>

<details><summary><b>Faut-il changer le témoin avec les plaquettes ?</b></summary><p>Oui, c'est conseillé pour un témoin électrique quand vous montez des plaquettes neuves. Un témoin à languette fixé à la plaquette se change avec elle.</p></details>

<details><summary><b>Pourquoi le voyant reste-t-il allumé après le changement des plaquettes ?</b></summary><p>La prise du témoin est peut-être mal branchée, ou la notice demande une remise à zéro qui n'a pas été faite. Si le voyant reste allumé après ces deux contrôles, voyez un professionnel.</p></details>

<details><summary><b>Comment éteindre le voyant d'usure des plaquettes ?</b></summary><p>Il faut d'abord supprimer la cause : remplacez les plaquettes usées et le témoin. Si la notice du véhicule demande ensuite une remise à zéro, suivez sa méthode.</p></details>

<details><summary><b>Comment savoir si le témoin d'usure est en panne ?</b></summary><p>Mesurez d'abord la garniture des plaquettes. Si elle est encore épaisse alors que le voyant est allumé, ou si elle est usée sans aucune alerte, faites contrôler le témoin et son câble.</p></details>

<details><summary><b>Quel est le prix d'un témoin d'usure ?</b></summary><p>Il dépend du véhicule, du type de témoin et de la marque. Le prix s'affiche sur chaque produit une fois votre véhicule sélectionné.</p></details>$oe_txt$),
    ('conseil-407-META-1771601000004', '407', 'META', '11bc3695b35bcd5491d3f053f2a5ca7c', NULL, 'dcb0953283bc6a4df7d0925055c00571',
     'Consulter aussi nos conseils sur les freins :',
     $oe_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/plaquette-de-frein">Changer les plaquettes de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/disque-de-frein">Changer le disque de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/etrier-de-frein">Changer l'étrier de frein</a></b>.$oe_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oe_temoin_d_usure_r3) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 144 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) IN (t.md5_avant, t.md5_avant_bis)),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oe_temoin_d_usure_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 144 AND p.skp_pg_id = 407;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM 'c4e0ab4de6f5fe3dc54a9e70864b393e' THEN
    RAISE NOTICE 'mandat OE temoin_d_usure_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM 'e9a5f093fc4af219603e5461ae538f0b' THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure_r3 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM 'e9a5f093fc4af219603e5461ae538f0b' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oe_temoin_d_usure_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oe_temoin_d_usure_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) IN (t.md5_avant, t.md5_avant_bis);
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oe_temoin_d_usure_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oe_temoin_d_usure_r3)) THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure_r3 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 144 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure_r3 : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Témoin d''usure de frein : voyant, bruit et remplacement'::text,
           'meta_description', 'Voyant d''usure allumé ou bruit strident au freinage : reconnaître l''alerte du témoin d''usure, le remplacer pas à pas et éviter les erreurs.'::text)
   WHERE p.skp_id = 144 AND p.skp_pg_id = 407
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = 'e9a5f093fc4af219603e5461ae538f0b';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 144)
     OR 'c4e0ab4de6f5fe3dc54a9e70864b393e' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 144) THEN
    RAISE EXCEPTION 'mandat OE temoin_d_usure_r3 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$oe_temoin_d_usure_r3$;
