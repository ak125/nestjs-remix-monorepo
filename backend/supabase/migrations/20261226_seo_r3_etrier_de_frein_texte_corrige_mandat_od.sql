-- =============================================================================
-- Migration : étrier de frein, texte servi de la page conseils R3 corrigé (mandat OD)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil, gamme 78, 11 lignes sur 12 : titre et texte ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_title et meta_description.
--               La ligne S7 (pièces à contrôler) n'est ni lue ni écrite : elle est portée par le mandat OB.
--               Aucun DDL, aucun DELETE, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : gestes dangereux (toucher les jantes, desserrer le flexible après un freinage), chandelles,
--    cales et frein de stationnement électrique absents, couples et prix sans source, mots de code,
--    titres au mauvais accord, titre et description Google sans accents.
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« Selon Brembo »). La purge après un étrier changé conditionne la reprise de la route.
-- GARDE : md5 du titre et du texte de chaque ligne, et des deux textes Google. Déjà corrigés :
--    rien à faire. Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20261226_seo_r3_etrier_de_frein_texte_corrige_mandat_od.down.sql, à la main.

DO $od_etrier_de_frein_r3$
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
  CREATE TEMP TABLE od_etrier_de_frein_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO od_etrier_de_frein_r3 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('100', '78', 'S1', 'd57188f1019117dc6e4af3554e11de56', 'a1902d921b1a357c7a193eb74ad5c2d0',
     'Fonction de l''étrier de frein :',
     $od_txt$<p>Quand vous appuyez sur la pédale, le liquide de frein pousse les pistons de l'étrier. Ils serrent les <a href="/pieces/plaquette-de-frein-402.html">plaquettes</a> contre le <a href="/pieces/disque-de-frein-82.html">disque</a>, et la roue ralentit. Quand vous relâchez la pédale, les pistons reculent un peu.</p>
<p>L'étrier le plus répandu est flottant : ses pistons sont d'un seul côté et son corps glisse sur des guides, appelés aussi colonnettes ou coulisseaux. À l'arrière, l'étrier contient parfois le frein de stationnement, électrique sur certaines voitures.</p>
<p>Pour en savoir plus, lisez la <a href="/reference-auto/etrier-de-frein">définition de l'étrier de frein</a>.</p>$od_txt$),
    ('101', '78', 'S2', 'bba5901716c72456013cd796b903dbee', '5b3c2bc027c039e2b3816cdeb7283ecc',
     'Quand changer l''étrier de frein :',
     $od_txt$<p>Faites contrôler l'étrier à chaque changement de plaquettes : le piston, son soufflet et les guides, qui doivent bouger facilement.</p>
<p>L'étrier se répare ou se change quand le piston ou les guides sont grippés, c'est-à-dire bloqués, quand il laisse couler du liquide ou quand une de ses pièces est abîmée.</p>
<p>Ne roulez pas avec un étrier grippé. Il peut faire surchauffer le disque et user les plaquettes trop vite. Selon ATE, la voiture peut devenir difficile à maîtriser dans un freinage d'urgence.</p>$od_txt$),
    ('conseil-78-S2_DIAG-1774724209543', '78', 'S2_DIAG', '6f8d9eeec962134b7e4d171effcc0a16', '35ecbd5798c542c486ca55c3ac7fe8e2',
     'Diagnostic rapide de l''étrier de frein :',
     $od_txt$<table><thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action</th></tr></thead><tbody><tr><td>Voiture qui tire d'un côté au freinage</td><td>Étrier grippé, ou usure différente entre les deux roues</td><td>Faire contrôler les deux étriers de l'essieu avant de reprendre la route</td></tr><tr><td>Roue qui chauffe anormalement</td><td>Piston ou guides bloqués : les plaquettes restent serrées</td><td>Ne pas rouler et faire contrôler l'étrier. Selon Toyota, ne pas toucher la roue ni les freins juste après avoir roulé</td></tr><tr><td>Frein qui coince ou qui frotte, même sans appuyer sur la pédale</td><td>Piston ou guides bloqués</td><td>Ne pas rouler et faire réparer l'étrier</td></tr><tr><td>Plaquettes usées trop vite ou de façon inégale</td><td>Étrier qui glisse mal sur ses guides, ou piston bloqué</td><td>Contrôler les guides, le piston et son soufflet</td></tr><tr><td>Trace de liquide près d'une roue</td><td>Fuite à l'étrier, au flexible ou à un raccord</td><td>Ne pas rouler et faire chercher la fuite</td></tr><tr><td>Pédale molle</td><td>Fuite de liquide ou air dans le circuit</td><td>Ne pas rouler et faire contrôler les freins</td></tr></tbody></table>$od_txt$),
    ('99', '78', 'S3', '2c09aa5026c81ba4bfede81cd879c687', '42cadaabce91482ce6f2db8fb5cb022d',
     'Comment choisir votre étrier de frein :',
     $od_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Véhicule</b> : l'étrier doit être prévu pour la marque et le modèle de votre voiture.</li>
<li><b>Place</b> : avant ou arrière, gauche ou droite.</li>
<li><b>Pistons</b> : leur nombre doit être celui demandé pour votre voiture.</li>
<li><b>Frein de stationnement</b> : certains étriers arrière le contiennent, parfois avec un moteur électrique.</li>
<li><b>Neuf ou reconditionné</b> : un étrier reconditionné est un ancien étrier remis en état. Neuf ou reconditionné, il doit convenir à votre voiture.</li>
</ul>
<p>Pour voir les références prévues pour votre voiture, choisissez-la sur la page <a href="/pieces/etrier-de-frein-78.html">étrier de frein</a>.</p>$od_txt$),
    ('102', '78', 'S4_DEPOSE', 'a209fec7b9406fa593ffafc40a5477a1', '387c0c98918ded77edbeaba6634b18d3',
     'Démontage de l''étrier de frein :',
     $od_txt$<p>Selon Brembo, un étrier mal monté peut provoquer un accident. Au moindre doute, confiez le travail à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>À réunir :</b> un cric, des chandelles, des cales, des gants, un masque, un outil pour repousser le piston, une clé dynamométrique, un récipient, du papier absorbant, de l'eau, le matériel de purge et du liquide de frein neuf du type demandé par le constructeur. Il faut aussi les couples de serrage et l'ordre de purge du constructeur.</p>
<p><b>Pendant tout le travail :</b> selon Brembo, n'appuyez pas sur la pédale de frein et ne serrez pas le frein de stationnement. La pédale servira seulement à la fin, pour la purge et les contrôles. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.</p>
<ol>
  <li>Si le frein de stationnement est électrique, mettez d'abord les étriers arrière en mode entretien avec l'outil de diagnostic. Sans cet outil, ne démontez pas l'étrier arrière.</li>
  <li>Garez la voiture sur un sol plat et stable, et calez les roues qui restent au sol.</li>
  <li>Desserrez un peu les vis de roue, puis levez la voiture aux points de levage prévus.</li>
  <li>Posez tout de suite la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
  <li>Mettez les gants et le masque, puis démontez la roue.</li>
  <li>Notez la place des plaquettes et des ressorts. Débranchez le témoin d'usure et le câble du frein de stationnement, s'il y en a.</li>
  <li>Tenez le ressort de maintien pendant que vous le retirez : il est tendu et peut blesser.</li>
  <li>Si vous devez repousser un piston, faites-le lentement. Ouvrez d'abord le bocal de liquide de frein et surveillez le niveau : il monte et peut déborder. À l'arrière, certains pistons se poussent et d'autres se vissent.</li>
  <li>Fermez le circuit avec la méthode du constructeur, pour que le liquide ne s'écoule pas. Selon Delphi, ne mettez jamais de pince sur le flexible : écrasé, il peut se boucher ou fuir.</li>
  <li>Desserrez le raccord du flexible avant de retirer les vis de l'étrier, puis suivez l'ordre donné par le constructeur.</li>
  <li>Tenez l'étrier et ne le laissez jamais pendre au flexible, qui peut s'abîmer. Selon Brembo, gardez le flexible en hauteur pour limiter l'écoulement.</li>
  <li>Essuyez aussitôt le liquide qui coule, puis lavez à l'eau : il abîme la peinture. Évitez tout contact avec la peau et les yeux. Selon Kia, en cas de projection dans les yeux, rincez tout de suite à grande eau et voyez un médecin.</li>
</ol>$od_txt$),
    ('103', '78', 'S4_REPOSE', '007cd53556a6a44793982c68752befab', '26bdc88615ff2cca5d6b701e924ec3eb',
     'Remontage de l''étrier de frein : procédure complète',
     $od_txt$<p>Vérifiez d'abord que l'étrier neuf ou reconditionné est bien celui de votre voiture, de la bonne place et du bon côté. Ne montez jamais un étrier gauche à droite, ni l'inverse. Son soufflet et ses caoutchoucs ne doivent pas être abîmés.</p>
<ol>
  <li>Contrôlez le flexible. Remplacez-le s'il est craquelé, gonflé ou abîmé.</li>
  <li>Nettoyez le support de l'étrier. Nettoyez et graissez les guides seulement avec les produits demandés par la notice de la pièce, puis vérifiez qu'ils bougent librement.</li>
  <li>Ne mettez jamais d'huile ni de graisse minérale sur les caoutchoucs : elles les font gonfler.</li>
  <li>Remettez les ressorts à la place notée, puis les plaquettes, ou des plaquettes neuves si les anciennes sont usées ou abîmées. Ne mettez pas de graisse sur la garniture ni sur le disque : la voiture peut mal freiner.</li>
  <li>Montez l'étrier sur son support, puis serrez les vis au couple donné par le constructeur, avec une clé dynamométrique.</li>
  <li>Rebranchez le flexible et serrez son raccord au couple du constructeur. Il ne doit pas être tordu. Selon HELLA, il ne doit être ni tendu ni en contact avec une autre pièce.</li>
  <li>Rebranchez le témoin d'usure, s'il y en a un. Si l'étrier arrière a un <a href="/pieces/cable-de-frein-a-main-124.html">câble de frein de stationnement</a>, rebranchez-le. Selon HELLA, le frein de stationnement est à régler de nouveau après le changement d'un tel étrier : suivez la méthode du constructeur.</li>
  <li>Rouvrez le circuit comme le demande le constructeur.</li>
  <li><b>Purgez le circuit : c'est obligatoire.</b> Suivez l'ordre des roues donné par le constructeur. Avec l'ABS ou l'ESP, un outil de diagnostic peut être nécessaire. Si l'étrier est livré déjà rempli de liquide, suivez aussi la notice de son fabricant.</li>
  <li>Branchez un tuyau sur la vis de purge et mettez l'autre bout dans un récipient. Ouvrez la vis, puis appuyez plusieurs fois sur la pédale : le liquide sort. Gardez toujours du liquide neuf dans le bocal pendant la purge.</li>
  <li>Gardez la pédale enfoncée, fermez la vis, puis relâchez la pédale. Recommencez jusqu'à ce que le liquide sorte sans bulle d'air. Selon ATE, évitez la purge par dépression : de l'air peut entrer dans le circuit.</li>
  <li>Complétez le liquide jusqu'au repère MAX, puis fermez le bocal avec son bouchon.</li>
  <li>Si le frein de stationnement est électrique, remettez-le en service avec l'outil de diagnostic.</li>
  <li>Remontez la roue, reposez la voiture au sol, puis serrez les vis de roue au couple donné par le constructeur, en croix comme le conseille ATE. Selon Kia, la roue doit être bien plaquée et ses vis sans huile ni graisse, sinon elle peut se détacher.</li>
  <li>Voiture à l'arrêt, appuyez plusieurs fois sur la pédale. Si elle reste molle ou si du liquide coule, ne roulez pas et appelez un professionnel.</li>
</ol>$od_txt$),
    ('995e3dc4-5d70-47a3-9bf8-a6644561dc7c', '78', 'S5', '2ac56ee74b09c40469384591660cf9b5', '6c3b661fcc5b89b8a19e758ae2eaca77',
     'Erreurs à éviter avec l''étrier de frein :',
     $od_txt$<ol>
  <li><strong>Oublier la purge</strong> — l'air resté dans le circuit ramollit la pédale et allonge le freinage → purger le circuit avant de reprendre la route</li>
  <li><strong>Laisser pendre l'étrier au flexible</strong> — le flexible peut s'abîmer → tenir l'étrier pendant tout le démontage</li>
  <li><strong>Prendre n'importe quel liquide de frein</strong> — il peut ne pas convenir au circuit → mettre du liquide neuf du type demandé par le constructeur, sans mélanger deux types</li>
  <li><strong>Graisser avec un produit non prévu</strong> — les caoutchoucs peuvent gonfler → prendre celui demandé par la notice de la pièce</li>
  <li><strong>Démonter un étrier arrière électrique sans l'outil</strong> — le frein de stationnement doit d'abord passer en mode entretien → utiliser l'outil de diagnostic ou confier le travail à un professionnel</li>
  <li><strong>Oublier les guides</strong> — encrassés, ils peuvent bloquer l'étrier et user les plaquettes de façon inégale → les nettoyer et vérifier qu'ils bougent librement</li>
  <li><strong>Serrer au hasard</strong> — un mauvais couple peut abîmer les freins → suivre le couple du constructeur, avec une clé dynamométrique</li>
  <li><strong>Commander pour la mauvaise place</strong> — l'étrier ne convient pas → choisir avant ou arrière, gauche ou droite, avant de commander</li>
</ol>$od_txt$),
    ('conseil-78-S_GARAGE-1772759598522', '78', 'S_GARAGE', '0f06b789ebfdc879fa6f20f8c268d18d', 'fdc61c7a34b71418c8d67bc552eae5fa',
     'Quand confier le remplacement de l''étrier de frein à un professionnel :',
     $od_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- le frein de stationnement est électrique et vous n'avez pas l'outil de diagnostic<br>- la voiture a l'ABS ou l'ESP et vous n'avez pas le matériel demandé pour la purge<br>- vous voulez faire réparer l'étrier avec un kit de réparation<br>- la pédale reste molle après la purge<br>- du liquide coule après le remontage<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$od_txt$),
    ('1ba190f8-f197-424f-bbc1-cb9197c17a4f', '78', 'S6', 'd5ede1da7d7b46a45747401daae088a0', 'b4c04e9796dd89b6fd2f8bf475d76c1c',
     'Vérifications après remplacement de l''étrier de frein',
     $od_txt$<p>Faites les premiers contrôles à l'arrêt. Ne reprenez pas la route si la purge n'est pas terminée.</p><ul><li><b>Pédale</b> : elle doit rester ferme. Si elle est molle, ne roulez pas : il peut rester de l'air dans le circuit, ou il y a une fuite.</li><li><b>Liquide de frein</b> : le niveau doit être entre MIN et MAX, et le bouchon du bocal fermé. Selon Brembo, un mauvais niveau peut faire fuir le liquide et affaiblir le freinage.</li><li><b>Fuites</b> : regardez l'étrier, la vis de purge et le raccord du flexible. Selon Brembo, regardez aussi moteur en marche. S'il y a une trace humide, ne roulez pas.</li><li><b>Vis et flexible</b> : les vis de l'étrier sont serrées au couple du constructeur. Le flexible n'est pas tordu et ne touche ni le disque ni la roue.</li><li><b>Feux stop</b> : selon Brembo, vérifiez qu'ils s'allument quand vous appuyez sur la pédale. S'ils restent éteints, ne roulez pas.</li><li><b>Premier essai</b> : si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. Arrêtez-vous et faites contrôler les freins si la voiture tire d'un côté, si un frein coince, si une roue chauffe ou si vous sentez une odeur de brûlé.</li><li><b>Plaquettes neuves</b> : évitez les freinages brusques pendant les premiers trajets et gardez plus de distance.</li></ul>$od_txt$),
    ('727c2108-f3dd-4996-8dc8-db954c52d31f', '78', 'S8', '071c996ec0abd4f223a1e45e57f517f6', 'c3233c69e2d05d88a86a531050be4be5',
     'Questions fréquentes sur l''étrier de frein :',
     $od_txt$<details><summary><b>Comment savoir si un étrier de frein est grippé ?</b></summary><p>La voiture tire d'un côté au freinage, une roue chauffe anormalement, le frein coince ou les plaquettes s'usent trop vite ou de façon inégale. Un même signe peut avoir plusieurs causes : seul un contrôle des freins le confirme.</p></details>

<details><summary><b>Peut-on rouler avec un étrier de frein grippé ?</b></summary><p>Non, c'est dangereux. Le disque peut surchauffer et les plaquettes s'usent trop vite. Faites réparer l'étrier avant de reprendre la route.</p></details>

<details><summary><b>Pourquoi un étrier de frein se grippe-t-il ?</b></summary><p>Un soufflet ou un caoutchouc abîmé peut laisser entrer l'eau et la saleté. La rouille finit alors par bloquer le piston ou les guides.</p></details>

<details><summary><b>Que se passe-t-il si un coulisseau est grippé ?</b></summary><p>Le coulisseau est le guide sur lequel l'étrier glisse. S'il se bloque, les plaquettes s'usent de façon inégale et le frein peut chauffer. Il doit bouger librement ; s'il est abîmé, il se remplace.</p></details>

<details><summary><b>Faut-il dégripper ou remplacer l'étrier ?</b></summary><p>Cela dépend de son état. Des kits de réparation existent pour les guides, les pistons et les joints, mais leur montage est à confier à un professionnel. Toute pièce abîmée doit être remplacée.</p></details>

<details><summary><b>Faut-il purger les freins après avoir changé un étrier ?</b></summary><p>Oui, toujours, avant de reprendre la route. Le circuit a été ouvert et l'air qui reste ramollit la pédale. Si l'étrier est livré déjà rempli de liquide, suivez aussi la notice de la pièce.</p></details>

<details><summary><b>Pourquoi la pédale est-elle molle après le remontage ?</b></summary><p>Il reste peut-être de l'air dans le circuit, ou il y a une fuite. Ne roulez pas et faites contrôler les freins par un professionnel.</p></details>$od_txt$),
    ('48eebcdd-afe0-4d78-9f19-33221f7fad40', '78', 'META', '7c72c46959d99cf59b49c8f7c9165ffd', 'eab3e372aea5e12a3a09013f1d5e6484',
     'Consulter aussi nos conseils sur les freins :',
     $od_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/plaquette-de-frein">Changer les plaquettes de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/disque-de-frein">Changer le disque de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/flexible-de-frein">Changer le flexible de frein</a></b>.$od_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM od_etrier_de_frein_r3) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 76 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM od_etrier_de_frein_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 76 AND p.skp_pg_id = 78;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '132eeafe16a8af3151819ec39171925b' THEN
    RAISE NOTICE 'mandat OD etrier_de_frein_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM 'e5580707848b224bbcc52d19c5d2b594' THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein_r3 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM 'e5580707848b224bbcc52d19c5d2b594' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM od_etrier_de_frein_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM od_etrier_de_frein_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM od_etrier_de_frein_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM od_etrier_de_frein_r3)) THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein_r3 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 76 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein_r3 : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Étrier de frein grippé : signes, causes et remplacement'::text,
           'meta_description', 'Voiture qui tire d''un côté, roue qui chauffe, frein qui coince : reconnaître un étrier de frein grippé, le démonter, le remonter et purger le circuit.'::text)
   WHERE p.skp_id = 76 AND p.skp_pg_id = 78
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = 'e5580707848b224bbcc52d19c5d2b594';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 76)
     OR '132eeafe16a8af3151819ec39171925b' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 76) THEN
    RAISE EXCEPTION 'mandat OD etrier_de_frein_r3 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$od_etrier_de_frein_r3$;
