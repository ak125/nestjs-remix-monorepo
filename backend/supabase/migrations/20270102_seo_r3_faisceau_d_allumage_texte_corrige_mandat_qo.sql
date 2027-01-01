-- =============================================================================
-- Migration : faisceau d'allumage (gamme 685), texte servi de la page conseils R3 corrigé (mandat QO)
-- Date      : 2027-01-02
-- Scope     : public.__seo_gamme_conseil, gamme 685, 10 lignes (S7 comprise) : titre et texte.
--               La ligne META et les textes Google ont leur migration à part. S2_DIAG, vide, le reste.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
-- =============================================================================
-- POURQUOI : tension, kilométrages et durée de travail sans deux sources, recherche d'un arc moteur tournant,
--    titres fautifs, phrase interne (« 3 identifiées »), marques, liens creux, réponses coupées.
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« Selon HELLA »).
-- ORDRE : après 20270101_seo_r3_faisceau_allumage_danger_en_ligne, qui change la ligne S8. Sans elle, arrêt.
--    Avant ou après la R1 et le grand titre ; avant les textes Google de la page conseils.
-- GARDE : md5 du titre et du texte de chaque ligne. Déjà corrigés : rien à faire.
--    Tout autre état : erreur, rien n'est écrit.
-- RETOUR : 20270102_seo_r3_faisceau_d_allumage_texte_corrige_mandat_qo.down.sql, à la main.

DO $qo_r3_faisceau_allumage$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE qo_r3_faisceau_allumage (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qo_r3_faisceau_allumage (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('450', '685', 'S1', 'a124da82d3cdd5ee857d539b2a74b1b9', 'f93be40f4252319b2c1a52945e00b653',
     'À quoi sert un faisceau de bougie ?',
     $qo_txt$<p>Le faisceau de bougie, ou faisceau d'allumage, est le jeu de fils qui conduit la haute tension jusqu'aux bougies d'un moteur à essence. Avec ce courant, chaque bougie produit l'étincelle qui enflamme l'essence.</p>
<p><strong>Certains moteurs n'ont pas de faisceau.</strong> Sur beaucoup de voitures récentes, une bobine est posée directement sur chaque bougie : il n'y a alors pas de câble haute tension séparé entre la bobine et la bougie. Un moteur diesel n'a pas de faisceau non plus.</p>
<p><strong>Où se trouve-t-il ?</strong> Sur le moteur. Chaque fil part de la <a href="/blog-pieces-auto/conseils/bobine-d-allumage">bobine d'allumage</a>, ou de l'allumeur sur les modèles plus anciens. Il se termine par un embout enfoncé sur une <a href="/blog-pieces-auto/conseils/bougie-d-allumage">bougie d'allumage</a>.</p>
<p><strong>Fil de bougie, fil d'allumage, câble de bougie, câble d'allumage :</strong> ces noms désignent la même pièce. Le faisceau est le jeu de ces fils.</p>$qo_txt$),
    ('453', '685', 'S2', '54dd9863931930348a1670af90a95143', '64d1c2d0a04f258206aaffbd674d035e',
     'Quand changer un faisceau d''allumage : symptômes et durée de vie',
     $qo_txt$<p>Changez le faisceau d'allumage dès qu'un fil est fissuré, brûlé ou oxydé. Faites-le contrôler si le moteur a des ratés.</p>
<p><strong>Quand s'arrêter :</strong> ratés, perte de puissance, voyant moteur qui clignote ou odeur d'essence. Arrêtez-vous en sécurité, coupez le moteur et ne repartez pas. Faites contrôler la voiture en atelier.</p>
<p><strong>Les symptômes d'un faisceau d'allumage défectueux :</strong></p>
<ul>
<li><b>Ratés du moteur</b> : il donne des à-coups, surtout à l'accélération. L'étincelle est trop faible, ou absente, sur un cylindre.</li>
<li><b>Démarrage difficile par temps humide</b> : l'humidité laisse fuir le courant à travers un isolant abîmé.</li>
<li><b>Perte de puissance</b> : la voiture accélère moins bien.</li>
<li><b>Ralenti irrégulier</b> : le moteur tremble à l'arrêt, au feu rouge par exemple.</li>
<li><b>Voyant moteur allumé</b> : le code P0300 indique des ratés aléatoires ou sur plusieurs cylindres. Les codes P0301 à P0304 désignent, dans l'ordre, les cylindres 1 à 4. Ces codes ne disent pas quelle pièce est en panne.</li>
<li><b>Consommation en hausse</b> : une partie de l'essence ne brûle pas.</li>
<li><b>Étincelles ou crépitements sur un fil</b> : le courant traverse l'isolant. Ne cherchez pas ce signe vous-même, moteur tournant.</li>
<li><b>Odeur d'essence</b> : des ratés peuvent en laisser une à l'échappement. Une fuite est aussi possible : coupez le moteur, ne repartez pas et faites contrôler la voiture.</li>
</ul>
<p>Aucun de ces signes ne prouve à lui seul que le faisceau est en cause. Une bougie usée ou une bobine en panne peut donner les mêmes.</p>
<p><strong>Haute tension :</strong> ne touchez ni n'humidifiez les câbles d'allumage. En cas d'arc ou de défaut d'isolation suspecté, coupez le contact et faites contrôler le faisceau en atelier. La haute tension peut provoquer un choc grave.</p>
<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<p><strong>Quelle est la durée de vie d'un faisceau d'allumage ?</strong> Aucun kilométrage ne vaut pour toutes les voitures. Suivez votre carnet d'entretien et faites contrôler les fils à chaque changement de bougies. La chaleur, l'huile, l'humidité et les vibrations les abîment plus vite.</p>$qo_txt$),
    ('conseil-685-S3-1771439247880', '685', 'S3', '93d19a4ef7433921034bafe7bc998daf', 'cd9c1fda563cc0d6c79187a3f3ce4128',
     'Comment choisir un faisceau de bougie ?',
     $qo_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Moteur</b> : partez de la marque, du modèle, de l'année et de la motorisation exacte. Puis, contact coupé et moteur froid, regardez sans rien toucher si votre moteur a des fils de bougie.</li>
<li><b>Nombre de fils</b> : comptez ceux de l'ancien faisceau, toujours sans les toucher. Sur un moteur à allumeur, un fil de plus relie souvent la bobine à l'allumeur.</li>
<li><b>Longueur</b> : chaque fil a la sienne. Trop court, il tire sur l'embout ; trop long, il peut toucher une pièce chaude.</li>
<li><b>Embouts</b> : ils doivent avoir la même forme que les anciens, côté bougie et côté bobine.</li>
<li><b>Résistance</b> : gardez celle prévue par le constructeur.</li>
<li><b>Contenu du jeu</b> : vérifiez les fils inclus, notamment celui de l'allumeur. Si les fils ont vieilli ensemble, envisagez le jeu complet.</li>
<li><b>Jeu prêt à poser</b> : pour un montage sans découpe ni sertissage, choisissez un jeu avec les longueurs, les embouts et la résistance prévus pour le moteur.</li>
</ul>
<p>Sur la page <a href="/pieces/faisceau-d-allumage-685.html">faisceau d'allumage</a>, sélectionnez votre véhicule, puis comparez la fiche du produit avec le montage d'origine.</p>$qo_txt$),
    ('454', '685', 'S4_DEPOSE', 'd65bde714a91afbd15251df3e15ba573', '70d63417a214c581c57d3e9597aa1c5b',
     'Démontage d''un faisceau d''allumage',
     $qo_txt$<p>Le changement d'un faisceau d'allumage se fait un seul fil à la fois, sur une voiture immobilisée, contact coupé, moteur froid et batterie isolée. Retirez un fil, posez le neuf à sa place, puis passez au suivant : vous ne risquez pas de les inverser.</p>
<p><strong>Haute tension :</strong> ne touchez jamais les fils contact mis ou moteur tournant. Selon HELLA, le choc électrique peut être mortel.</p>
<p><strong>Si la notice ne décrit pas ce travail</strong>, ou si les fils passent sous des pièces que vous ne savez pas retirer, confiez-le dès le départ à un atelier.</p>
<ol>
<li><strong>Mettre la voiture en sécurité</strong> : immobilisez-la, coupez le contact et retirez la clé s'il y en a une. Empêchez tout redémarrage, en suivant la notice.</li>
<li><strong>Attendre un moteur froid</strong> : laissez-le refroidir complètement.</li>
<li><strong>Isoler la batterie</strong> : faites-le avant de toucher aux fils, en suivant la notice. Elle reste isolée jusqu'au dernier fil.</li>
<li><strong>Dégager l'accès</strong> : retirez le cache du moteur ou le boîtier du filtre à air s'ils gênent.</li>
<li><strong>Photographier les fils</strong> : notez le trajet de chacun, ses attaches, ses protections contre la chaleur et les deux endroits où il se branche.</li>
<li><strong>Décoller l'embout de la bougie</strong> : commencez par le fil le plus long. Tenez l'embout et tournez-le légèrement.</li>
<li><strong>Retirer l'embout</strong> : tirez sur l'embout, jamais sur le fil : vous risqueriez de l'arracher.</li>
<li><strong>Ne pas forcer</strong> : si l'embout résiste, il existe une pince faite pour lui. S'il reste bloqué ou se déchire, arrêtez-vous et confiez la voiture à un atelier.</li>
<li><strong>Débrancher l'autre bout</strong> : retirez-le de la bobine ou de l'allumeur de la même façon.</li>
<li><strong>Regarder le puits de bougie</strong> : il doit être propre et sec. De l'huile peut venir du <a href="/blog-pieces-auto/conseils/joint-de-cache-culbuteurs">joint de cache-culbuteurs</a>, à faire contrôler.</li>
</ol>$qo_txt$),
    ('455', '685', 'S4_REPOSE', '8c4c8e20cf756cf49d30b223e831790c', '28b4d2e0ac893ffb8882767a433ba2ce',
     'Remontage d''un faisceau d''allumage',
     $qo_txt$<p>Posez chaque fil neuf juste après avoir retiré l'ancien. La voiture reste immobilisée, contact coupé, moteur froid et batterie isolée.</p>
<p>Avant la pose, faites contrôler les <a href="/blog-pieces-auto/conseils/bougie-d-allumage">bougies d'allumage</a> et la <a href="/blog-pieces-auto/conseils/bobine-d-allumage">bobine</a>, et faites-les changer si elles sont usées ou fissurées.</p>
<ol>
<li><strong>Comparer les fils</strong> : le neuf doit avoir la même longueur et les mêmes embouts que l'ancien.</li>
<li><strong>Garder les embouts propres</strong> : travaillez avec des mains sans huile ni graisse.</li>
<li><strong>Enfoncer l'embout sur la bougie</strong> : poussez-le bien droit, sans le forcer, jusqu'au déclic.</li>
<li><strong>Brancher l'autre bout</strong> : utilisez la même sortie de la bobine ou de l'allumeur que l'ancien fil.</li>
<li><strong>Reprendre le trajet d'origine</strong> : remettez les attaches et les protections thermiques prévues à l'origine. Le fil ne doit être ni tendu, ni pincé, ni proche d'une pièce chaude ou en mouvement.</li>
<li><strong>Passer au fil suivant</strong> : reprenez les mêmes gestes, un fil après l'autre, batterie toujours isolée.</li>
<li><strong>Contrôler avant de rebrancher</strong> : vérifiez les embouts, l'ordre des fils, leur trajet et leurs attaches.</li>
<li><strong>Remettre les pièces retirées</strong> : refixez le cache du moteur et le boîtier du filtre à air si vous les avez enlevés.</li>
<li><strong>Rebrancher la batterie</strong> : rebranchez-la complètement, en suivant la notice.</li>
<li><strong>Démarrer dehors</strong> : démarrez seulement dehors, jamais dans un garage, et ne touchez plus à l'allumage.</li>
</ol>$qo_txt$),
    ('conseil-685-S5-1771439211724', '685', 'S5', '6cd39bfc2fba2b48bf2dcbc115e6bf53', 'ba704aa174f6b9ea8763c644d16269da',
     'Erreurs à éviter avec un faisceau d''allumage',
     $qo_txt$<p>Ces erreurs peuvent vous blesser, abîmer un faisceau neuf ou laisser des ratés :</p>
<ol>
<li><strong>Toucher un fil sans préparer la voiture</strong> : la haute tension peut provoquer un choc grave. Avant tout geste, coupez le contact, retirez la clé, laissez refroidir le moteur et isolez la batterie selon la notice.</li>
<li><strong>Débrancher un fil moteur tournant</strong> : ne le faites jamais, même pour un essai.</li>
<li><strong>Tirer sur le fil</strong> : il peut s'arracher de son embout. Tenez et tirez toujours l'embout.</li>
<li><strong>Débrancher tous les fils d'un coup</strong> : deux fils inversés donnent des ratés dès le démarrage. Changez-les un par un.</li>
<li><strong>Laisser un embout à moitié enfoncé</strong> : le contact est mauvais. Poussez jusqu'au déclic avant de rebrancher la batterie.</li>
<li><strong>Laisser un fil contre le collecteur d'échappement</strong> : la chaleur brûle l'isolant. Moteur froid, remettez les attaches et les protections d'origine.</li>
<li><strong>Changer un seul fil sans regarder les autres</strong> : si les fils ont vieilli ensemble, envisagez le jeu complet.</li>
<li><strong>Monter un faisceau qui ressemble seulement au bon</strong> : une longueur, un embout ou une résistance différents peuvent donner des ratés.</li>
</ol>$qo_txt$),
    ('conseil-685-S6-20260301', '685', 'S6', 'f0c2ece5f7c3d1cf134281b654e37633', 'b66432697302efee1139a4b049a88337',
     'Vérifications après le changement du faisceau d''allumage',
     $qo_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>
<p><strong>Avant de démarrer</strong>, moteur froid, contact coupé et redémarrage empêché, faites vérifier la fixation et le cheminement des câbles. Ne touchez jamais le faisceau contact mis ou moteur tournant. Les câbles ne doivent toucher ni le collecteur d'échappement, ni les courroies, ni les arêtes métalliques vives.</p>
<ul>
<li><b>Embouts, avant de rebrancher la batterie</b> : chacun est enfoncé jusqu'au déclic, côté bougie et côté bobine.</li>
<li><b>Ordre des fils, avant de rebrancher la batterie</b> : chaque fil relie la même sortie au même cylindre qu'avant. Comparez avec votre photo.</li>
<li><b>Attaches, avant de rebrancher la batterie</b> : toutes celles d'origine sont en place, avec les protections contre la chaleur.</li>
<li><b>Ralenti, une fois le moteur lancé dehors</b> : écoutez sans rien toucher. Le moteur tourne rond, sans à-coups. Sinon, coupez-le et ne prenez pas la route pour essayer.</li>
<li><b>Voyant moteur</b> : il ne doit pas rester allumé. S'il clignote, coupez le moteur, ne roulez pas et faites contrôler la voiture.</li>
<li><b>Odeur d'essence</b> : il ne doit pas y en avoir. Si vous en sentez une, coupez le moteur, ne le relancez pas et faites chercher la cause.</li>
</ul>
<p><strong>Isolation :</strong> ne touchez ni n'humidifiez les câbles d'allumage. En cas d'arc ou de défaut d'isolation suspecté, coupez le contact et faites contrôler le faisceau en atelier.</p>$qo_txt$),
    ('conseil-685-S_GARAGE-1775229679049', '685', 'S_GARAGE', '6df880ec7efc7f0564c97e76bc93aa37', '4095c07d6a6aa6245522b7f87a7f52bb',
     'Quand confier le faisceau d''allumage à un professionnel ?',
     $qo_txt$<div class="garage-callout"><p>Au moindre doute sur la haute tension, confiez la voiture à un atelier.</p><p><strong>Faites-le aussi, sans reprendre la route, si :</strong></p><br>- le voyant moteur clignote<br>- les ratés continuent avec un faisceau neuf<br>- des étincelles sont visibles ou un fil a brûlé<br>- un embout reste bloqué ou se déchire<br>- la notice ne décrit pas ce travail<br>- les fils passent sous des pièces que vous ne savez pas retirer</div>$qo_txt$),
    ('456', '685', 'S7', '270ab6638e4eed869148c3f33c71ef1a', 'deb5a0359e6bea37416b119d93bd14d9',
     'Pièces à contrôler avec le faisceau d''allumage',
     $qo_txt$<p>Des ratés ne viennent pas toujours du faisceau. Faites contrôler aussi ces pièces :</p>
<ul>
<li><strong><a href="/pieces/bougie-d-allumage-686.html">Bougies d'allumage</a></strong> : usées, elles donnent aussi des ratés. Faites-les changer avec le faisceau si leur échéance est proche.</li>
<li><strong><a href="/pieces/bobine-d-allumage-689.html">Bobine d'allumage</a></strong> : elle produit la haute tension qui passe dans les fils. Si elle est en panne, un faisceau neuf ne change rien.</li>
<li><strong>Allumeur</strong> : si votre moteur en a un, faites contrôler sa tête. Fissurée ou oxydée, elle distribue mal le courant aux fils.</li>
<li><strong>Module d'allumage</strong> : sur certains moteurs, un module en panne peut aussi abîmer la bobine. Faites-le contrôler si les ratés continuent.</li>
<li><strong><a href="/blog-pieces-auto/conseils/joint-de-cache-culbuteurs">Joint de cache-culbuteurs</a></strong> : s'il fuit, l'huile peut couler dans les puits de bougie et abîmer les embouts.</li>
<li><strong><a href="/pieces/injecteur-3902.html">Injecteur</a></strong> : s'il n'envoie plus assez d'essence, le moteur a aussi des ratés. Faites-le contrôler si l'allumage n'est pas en cause.</li>
</ul>$qo_txt$),
    ('conseil-685-S8-1771439247971', '685', 'S8', 'a8ccc6736ccc754901fd1bcb7aaee3a2', '204c2f1d43712845d16540a651103a6a',
     'Questions fréquentes sur le faisceau d''allumage',
     $qo_txt$<details><summary><b>Peut-on rouler avec un faisceau d'allumage défectueux ?</b></summary><p>Non. Si le moteur a des ratés, perd de la puissance ou si le voyant moteur clignote, arrêtez-vous dès que possible, sans danger. Coupez le moteur, ne repartez pas et faites contrôler la voiture. L'essence non brûlée peut surchauffer et abîmer le <a href="/blog-pieces-auto/conseils/catalyseur">catalyseur</a>.</p></details>
<details><summary><b>Comment tester un fil de bougie ?</b></summary><p>Regardez-le d'abord moteur froid et contact coupé, sans le débrancher. Une gaine fissurée, brûlée ou frottée suffit pour le faire changer. Un atelier peut aussi mesurer sa résistance à l'ohmmètre et la comparer à la valeur du constructeur ; il contrôle aussi la gaine. Ne cherchez pas d'arc électrique vous-même. Moteur tournant, ne touchez pas aux fils et n'en débranchez aucun.</p></details>
<details><summary><b>Faut-il changer tous les fils de bougie en même temps ?</b></summary><p>Si les fils ont vieilli ensemble, envisagez le jeu complet. Vérifiez les fils inclus, notamment celui de l'allumeur. Faites aussi contrôler les bougies.</p></details>
<details><summary><b>Peut-on changer un faisceau d'allumage soi-même ?</b></summary><p>Seulement si la notice du véhicule le permet. Avant de toucher aux fils, immobilisez la voiture, arrêtez le moteur, coupez le contact et retirez la clé s'il y en a une. Empêchez tout redémarrage et laissez refroidir le moteur. Isolez la batterie en suivant la notice. Remplacez ensuite un seul fil à la fois, pour garder l'ordre de branchement. Si un embout reste bloqué, arrêtez-vous et confiez la voiture à un atelier.</p></details>
<details><summary><b>Que se passe-t-il si on inverse deux fils de bougie ?</b></summary><p>Le moteur a des ratés, car l'étincelle arrive au mauvais moment. Coupez le moteur et ne roulez pas. Avant de toucher aux fils, coupez le contact, retirez la clé, empêchez le redémarrage, laissez refroidir et isolez la batterie selon la notice. Remettez ensuite chaque fil à sa place d'après votre photo ou la notice.</p></details>
<details><summary><b>Faisceau, bobine ou bougie : comment trouver la pièce en panne ?</b></summary><p>Faites lire et noter les codes défaut, puis contrôler les trois pièces en atelier. Elles donnent les mêmes ratés, et un code ne dit pas laquelle est en panne. Lisez nos conseils sur la <a href="/blog-pieces-auto/conseils/bobine-d-allumage">bobine d'allumage</a> et la <a href="/blog-pieces-auto/conseils/bougie-d-allumage">bougie d'allumage</a>.</p></details>$qo_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qo_r3_faisceau_allumage) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qo_r3_faisceau_allumage t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QO r3_faisceau_allumage : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QO r3_faisceau_allumage : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qo_r3_faisceau_allumage);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qo_r3_faisceau_allumage t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QO r3_faisceau_allumage : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qo_r3_faisceau_allumage t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QO r3_faisceau_allumage : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qo_r3_faisceau_allumage)) THEN
    RAISE EXCEPTION 'mandat QO r3_faisceau_allumage : une autre colonne a changé';
  END IF;
END
$qo_r3_faisceau_allumage$;
