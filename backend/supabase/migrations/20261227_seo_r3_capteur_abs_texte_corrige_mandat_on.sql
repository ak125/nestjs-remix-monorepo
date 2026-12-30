-- =============================================================================
-- Migration : capteur ABS, texte servi de la page conseils R3 corrigé (mandat ON)
-- Date      : 2026-12-26
-- Scope     : public.__seo_gamme_conseil, gamme 412, 11 lignes (S7 comprise) : titre et texte ;
--               public.__seo_r3_keyword_plan, 1 ligne : meta_title et meta_description.
--               Aucun DDL, aucun DELETE, aucune ligne ajoutée, aucune adresse de page modifiée.
--               La ligne S2_DIAG, vide, n'est pas touchée.
-- =============================================================================
-- POURQUOI : symptômes sans accents, codes, couples, distances et résistances sans deux sources, prix en
--    euros, liste de pièces sans raison, essai sur sol glissant, cales et chandelles absentes.
-- TEXTE : un fait tient par deux éditeurs indépendants ; une précaution à une seule source est
--    attribuée (« Selon Toyota », « Selon Kia »).
-- ORDRE : seule, avant ou après la R1 et le grand titre.
-- GARDE : md5 du titre et du texte de chaque ligne, et des deux textes Google. Déjà corrigés :
--    rien à faire. Tout autre état : erreur, rien n'est écrit.
--    La ligne S2 est acceptée avec ou sans les accents que le déclencheur lui ajoute.
-- RETOUR : 20261227_seo_r3_capteur_abs_texte_corrige_mandat_on.down.sql, à la main.

DO $on_capteur_abs_r3$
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
  CREATE TEMP TABLE on_capteur_abs_r3 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_avant_bis text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO on_capteur_abs_r3 (id, pg_id, section, md5_avant, md5_avant_bis, md5_apres, titre, texte) VALUES
    ('304', '412', 'S1', 'fa640651e10e641adecc65fcf76614bf', NULL, 'dda0b8c12c7435a7c4b2fbaf48eee7e8',
     'Capteur ABS et capteur ESP : rôle et emplacement',
     $on_txt$<p>Le capteur ABS est un capteur de vitesse de roue : il indique au calculateur à quelle vitesse la roue tourne. Si une roue va se bloquer au freinage, l'ABS relâche la pression de son frein pour que vous gardiez la direction. L'ESP et l'antipatinage (ASR) utilisent aussi ce signal.</p>
<h3>Où se trouve le capteur ABS ?</h3>
<p>Près de la roue, sur le moyeu ou son support, juste en face d'une cible qui tourne avec elle. Cette cible est une roue dentée, ou un anneau magnétique intégré au <a href="/blog-pieces-auto/conseils/roulement-de-roue">roulement de roue</a>.</p>
<h3>Combien de capteurs ABS sur une voiture ?</h3>
<p>Quatre le plus souvent : un par roue. Certaines voitures anciennes en ont moins. Le code défaut indique la roue dont le signal pose problème.</p>
<h3>Capteur ABS et capteur ESP : est-ce la même pièce ?</h3>
<p>En partie. L'ESP utilise les capteurs ABS des roues, mais il lui faut aussi un capteur d'angle de volant et un capteur de lacet, qui sont d'autres pièces. Il compare ainsi la direction voulue par le conducteur avec le mouvement réel de la voiture.</p>
<h3>Où se trouve le capteur ESP ?</h3>
<p>À plusieurs endroits de la voiture, car l'ESP a plusieurs capteurs. Leur place exacte change selon le modèle :</p>
<ul>
<li><b>Aux quatre roues</b> : les capteurs ABS, qui servent aussi à l'ESP.</li>
<li><b>Dans la colonne de direction</b> : le capteur d'angle de volant.</li>
<li><b>Près du centre de la voiture</b> : le capteur de lacet, qui sent la voiture tourner sur elle-même.</li>
</ul>
<h3>ABS, ESP et ASR sur une voiture : quelle différence ?</h3>
<ul>
<li><b>ABS</b> : il évite que les roues se bloquent quand vous freinez fort.</li>
<li><b>ESP</b>, ou ESC : il aide la voiture à garder sa trajectoire. Pour cela, il freine une ou plusieurs roues et réduit la puissance du moteur.</li>
<li><b>ASR</b>, ou antipatinage : il évite que les roues motrices patinent quand vous accélérez.</li>
</ul>
<p>Ne confondez pas avec EPS : ce sigle désigne la direction assistée électrique.</p>
<h3>Capteur ABS actif ou passif</h3>
<p>Un capteur actif a besoin d'une alimentation électrique et mesure même les vitesses très basses. Un capteur passif produit son signal sans alimentation.</p>$on_txt$),
    ('306', '412', 'S2', '0a1930d2e3f00ccc6dcb87466c4defcd', 'd0fb188fe2330d91dbecef6e4ed44a89', '37b51ab09ee3ba91552d095e3facdf25',
     'Quand changer le capteur ABS : voyant allumé et symptômes',
     $on_txt$<p>Changez le capteur ABS quand le diagnostic montre qu'il est en panne. Un voyant ABS allumé ne suffit pas : le câble, le connecteur, la cible ou le calculateur peuvent aussi être en cause.</p>
<h3>Quels sont les symptômes d'un capteur ABS défectueux ?</h3>
<ul>
<li><b>Voyant ABS allumé</b> : il reste allumé après le démarrage ou s'allume en roulant. S'il s'allume quelques secondes au démarrage puis s'éteint, c'est normal.</li>
<li><b>Voyants ABS et ESP allumés ensemble</b> : les deux systèmes utilisent les mêmes capteurs de roue.</li>
<li><b>ABS qui se déclenche sans raison</b> : la pédale vibre ou donne des à-coups, même sans freinage fort.</li>
<li><b>Compteur de vitesse</b> : la vitesse affichée est fausse ou varie sans raison.</li>
<li><b>Pièce abîmée</b> : câble coupé ou dénudé, connecteur oxydé, capteur couvert de saleté.</li>
</ul>
<p>Si la voiture tire d'un côté ou freine moins bien, faites contrôler tous les freins sans attendre.</p>
<h3>Voyant ABS allumé : peut-on rouler ?</h3>
<p>Oui, mais prudemment et à vitesse modérée, jusqu'à un atelier, si le voyant ABS est allumé seul. Le freinage normal reste, mais sans antiblocage : en freinage fort, les roues peuvent se bloquer et la voiture ne répond plus au volant.</p>
<p><b>Si le voyant de frein rouge s'allume aussi, arrêtez-vous dès que possible en lieu sûr et ne repartez pas.</b> Le freinage lui-même peut être touché. Appelez un professionnel.</p>
<h3>Que se passe-t-il si on attend ?</h3>
<p>Vous roulez sans antiblocage, et souvent sans ESP ni antipatinage. Le risque de perdre le contrôle augmente, surtout sur route mouillée ou glissante. Au contrôle technique, un voyant ABS allumé entraîne une contre-visite.</p>$on_txt$),
    ('0572d53d-f608-43d8-ade6-ea7df345c0a2', '412', 'S3', '9c6da2f1a84357ce574299ab73bc9e59', NULL, 'acd30f39cc63fc524996b92c0de6e26a',
     'Comment choisir votre capteur ABS :',
     $on_txt$<p>Voici ce qu'il faut vérifier avant de commander :</p>
<ul>
<li><b>Le véhicule</b> : marque, modèle, année et motorisation. Le numéro d'identification du véhicule (VIN), en case E de la carte grise, aide à trouver la bonne référence.</li>
<li><b>La roue</b> : avant ou arrière, gauche ou droite. Prenez le capteur de la roue désignée par le diagnostic.</li>
<li><b>Le type</b> : actif ou passif, comme celui d'origine.</li>
<li><b>Le connecteur</b> : mêmes broches et même forme.</li>
<li><b>Le câble</b> : même longueur et mêmes points d'attache. Trop court, il n'atteint pas son branchement.</li>
<li><b>La tête du capteur</b> : même forme et même fixation.</li>
<li><b>Le roulement</b> : sur certaines voitures, le capteur est intégré au <a href="/pieces/roulement-de-roue-655.html">roulement de roue</a>. Les deux se remplacent alors ensemble.</li>
</ul>$on_txt$),
    ('307', '412', 'S4_DEPOSE', '0d62285d9789873455fb2feb60750fa2', NULL, 'ecf3f25aa9bda93e2da1b49a70e1f305',
     'Diagnostic du capteur ABS : trouver la panne avant de changer la pièce',
     $on_txt$<p>Le diagnostic ABS commence par la lecture des codes défaut. Ils indiquent la roue concernée, mais pas toujours la pièce en panne. Contrôlez donc aussi ce qui entoure le capteur.</p>
<ol>
<li><b>Codes défaut</b> : lisez-les avec un outil de diagnostic qui prend en charge l'ABS. Notez chaque code et la roue indiquée.</li>
<li><b>Alimentation</b> : contrôlez la batterie et le fusible de l'ABS.</li>
<li><b>Accès à la roue</b> : laissez refroidir les freins et calez la voiture sur un sol plat. Levez-la, puis posez-la sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
<li><b>Câble</b> : cherchez une coupure, un fil dénudé ou une trace de frottement.</li>
<li><b>Connecteur</b> : cherchez de l'humidité, de l'oxydation ou une broche tordue.</li>
<li><b>Capteur</b> : regardez s'il est cassé ou couvert de saleté. Un nettoyage suffit parfois.</li>
<li><b>Cible</b> : la roue dentée doit être propre, sans dent cassée. L'anneau magnétique doit être intact.</li>
<li><b>Distance entre le capteur et la cible</b> : sur un capteur passif, un écart trop grand affaiblit le signal. Comparez-le avec la valeur donnée par le constructeur.</li>
<li><b>Roulement</b> : la roue ne doit pas avoir de jeu. Un roulement abîmé peut fausser le signal.</li>
<li><b>Signal</b> : comparez, sur l'outil de diagnostic, la vitesse donnée par chaque roue. Un capteur en panne donne une vitesse nulle ou différente des autres.</li>
</ol>
<p>Si tout est bon et que le défaut revient, le calculateur ou le bloc hydraulique peut être en cause. Confiez la voiture à un atelier.</p>$on_txt$),
    ('308', '412', 'S4_REPOSE', 'd9063c7fb64024da854b436bbc284c18', NULL, '01c2c4c56b6f795d9df8f73eed9ee040',
     'Démontage et remontage du capteur ABS : procédure complète',
     $on_txt$<p>Les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Au moindre doute, confiez-le à un professionnel. La notice du constructeur passe avant ces consignes.</p>
<p><b>À réunir :</b> un cric, des chandelles, des cales, des gants, un masque, une clé dynamométrique, une brosse, un chiffon propre et un outil de diagnostic pour l'ABS.</p>
<p><b>Pendant tout le travail :</b> ne soufflez pas les freins à l'air comprimé, car leur poussière est nocive. Le circuit de freinage reste fermé : il n'y a rien à purger.</p>
<h3>Démontage</h3>
<ol>
<li>Laissez refroidir les freins. Selon Toyota, les roues et la zone des freins sont très chaudes juste après un trajet : n'y touchez pas.</li>
<li>Garez la voiture sur un sol plat et stable, coupez le contact et serrez le frein à main. Calez les roues qui restent au sol. Si la notice le demande, débranchez la batterie.</li>
<li>Desserrez un peu les vis de roue, puis levez la voiture aux points de levage prévus.</li>
<li>Posez tout de suite la voiture sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul.</li>
<li>Mettez les gants et le masque, puis démontez la roue.</li>
<li>Repérez le passage du câble. Détachez-le de ses clips et ouvrez le connecteur.</li>
<li>Dévissez la fixation du capteur, puis sortez-le tout droit. Ne tirez pas sur le câble.</li>
<li>Si le capteur est grippé, ne forcez pas : il peut casser dans son logement et la cible peut s'abîmer. Confiez-le à un atelier.</li>
</ol>
<h3>Remontage</h3>
<ol>
<li>Comparez le capteur neuf avec l'ancien : tête, broches du connecteur, longueur du câble et fixation.</li>
<li>Nettoyez le logement du capteur : retirez la rouille et la saleté. Contrôlez aussi la cible.</li>
<li>Placez le capteur à fond dans son logement, à la main et sans forcer. Ne le frappez jamais. S'il ne rentre pas, nettoyez encore le logement.</li>
<li>Serrez sa vis au couple donné par le constructeur.</li>
<li>Remettez le câble dans son passage d'origine, avec tous ses clips. Il ne doit toucher ni la roue ni une pièce qui bouge.</li>
<li>Branchez le connecteur jusqu'au verrouillage.</li>
<li>Remontez la roue, reposez la voiture au sol, puis serrez les vis de roue en croix, au couple donné par le constructeur. Selon Kia, la roue doit être bien plaquée et ses vis sans huile ni graisse, sinon elle peut se détacher.</li>
<li>Rebranchez la batterie si vous l'aviez débranchée, puis effacez les codes défaut avec l'outil de diagnostic.</li>
</ol>$on_txt$),
    ('a80620dd-5d01-435c-b2dc-2db1b6220fbe', '412', 'S5', '0ea04417dde2bdd5cf2f7d5f9ece2d5f', NULL, 'bd54f321efbbd2344f5625c65840c9d6',
     'Erreurs à éviter avec le capteur ABS :',
     $on_txt$<ul>
<li><b>Changer le capteur sans diagnostic</b> : la panne vient parfois du câble, du connecteur ou de la cible.</li>
<li><b>Commander sans comparer</b> : la roue, le connecteur et la longueur du câble doivent correspondre.</li>
<li><b>Forcer sur un capteur grippé, ou tirer sur son câble</b> : il peut casser dans son logement.</li>
<li><b>Oublier de nettoyer le logement et de contrôler la cible</b> : un capteur mal placé ou une cible sale donne un mauvais signal.</li>
<li><b>Laisser le câble libre</b> : la roue ou une pièce qui bouge peut le couper.</li>
<li><b>Oublier d'effacer les codes défaut</b> : le voyant ABS peut rester allumé avec un capteur neuf.</li>
<li><b>Travailler sous une voiture tenue par un cric seul</b> : posez-la toujours sur des chandelles.</li>
</ul>$on_txt$),
    ('conseil-412-S_GARAGE-1773584580374', '412', 'S_GARAGE', 'c195c7058ffeb5e8b0284fecfc8585dc', NULL, '5de702615934014372b48e690a9b240b',
     'Quand confier le remplacement du capteur ABS à un professionnel :',
     $on_txt$<div class="garage-callout"><p>Au moindre doute, confiez cette intervention à un professionnel.</p><p><strong>Faites-le aussi si :</strong></p><br>- le capteur est grippé ou cassé dans son logement<br>- le capteur ou sa cible est intégré au roulement de roue<br>- le défaut revient après le montage du capteur neuf<br>- le code désigne le calculateur ou le bloc hydraulique de l'ABS<br>- le voyant de frein rouge est allumé aussi : ne roulez pas<br>- vous n'avez pas d'outil de diagnostic pour l'ABS<br>- vous n'avez pas de quoi lever et caler la voiture en sécurité</div>$on_txt$),
    ('2c62401e-5f82-4868-9f6b-3e79da71e69d', '412', 'S6', '642070b7830dd27c09bc53e1c75b2613', NULL, '48eb83cc61e6e31511771caca20138be',
     'Vérifications après remplacement du capteur ABS',
     $on_txt$<p>Faites les premiers contrôles à l'arrêt. Ne reprenez pas la route si l'un d'eux n'est pas bon.</p>
<ul>
<li><b>Câble</b> : il est tenu par tous ses clips et ne touche ni la roue ni une pièce qui bouge.</li>
<li><b>Connecteur</b> : il est bien verrouillé.</li>
<li><b>Voyants</b> : au démarrage, les voyants ABS et ESP s'allument, puis s'éteignent après quelques secondes.</li>
<li><b>Pédale de frein</b> : elle doit être ferme avant de rouler.</li>
<li><b>Premier essai</b> : roulez à basse vitesse sur une route dégagée et freinez doucement. La voiture doit freiner droit et les voyants rester éteints.</li>
<li><b>Codes défaut</b> : relisez-les après l'essai. Aucun ne doit être revenu.</li>
</ul>
<p>Si le voyant ABS se rallume, faites contrôler la voiture par un atelier. Si le voyant de frein rouge s'allume aussi, arrêtez-vous dès que possible en lieu sûr et ne repartez pas.</p>$on_txt$),
    ('309', '412', 'S7', '8b1586643da8b15b97504f45db2623b8', NULL, '171bbb545ab1de679b35f09db1d01129',
     'Pièces à contrôler et à remplacer avec le capteur ABS',
     $on_txt$<p>Un capteur ABS se change le plus souvent seul. Contrôlez aussi les pièces qui peuvent fausser son signal :</p>
<ul>
<li><strong><a href="/pieces/roulement-de-roue-655.html">Roulement de roue</a></strong> : il porte parfois la cible du capteur, et parfois le capteur lui-même. Changez-le s'il a du jeu ou si sa cible est abîmée.</li>
<li><strong><a href="/pieces/disque-de-frein-82.html">Disque de frein</a></strong> : sur certaines voitures, le disque porte la cible. Vérifiez qu'elle est propre et intacte avant de monter un disque neuf.</li>
<li><strong><a href="/pieces/agregat-de-freinage-415.html">Agrégat de freinage</a></strong> : c'est le bloc hydraulique de l'ABS. Il ne se change que si le diagnostic le désigne, par un atelier.</li>
</ul>
<p>Avec un capteur ABS en panne, vous freinez encore, mais sans antiblocage : les roues peuvent se bloquer en freinage d'urgence. Faites réparer sans attendre.</p>$on_txt$),
    ('81af049e-2b04-4db4-bb31-1df47b3ef0a1', '412', 'S8', 'cf9d33feb2db28e2cffcb639ab77a060', NULL, '30a8e4c685f0a332be62075d8d35cb02',
     'Questions fréquentes sur le capteur ABS :',
     $on_txt$<details><summary><b>Comment savoir si un capteur ABS est HS ?</b></summary><p>Lisez les codes défaut avec un outil de diagnostic : ils indiquent la roue concernée. Contrôlez ensuite le câble, le connecteur, la cible et la vitesse donnée par ce capteur.</p></details>
<details><summary><b>Pourquoi les voyants ABS et ESP sont-ils allumés en même temps ?</b></summary><p>Parce que les deux systèmes utilisent les mêmes capteurs de roue. Si l'un d'eux tombe en panne, l'ABS et l'ESP peuvent s'arrêter ensemble. Lisez les codes défaut pour savoir lequel.</p></details>
<details><summary><b>Que veut dire le voyant ESP ?</b></summary><p>S'il clignote en roulant, l'ESP corrige une perte d'adhérence : ralentissez. S'il reste allumé, l'ESP est coupé ou en panne : roulez prudemment et faites contrôler la voiture.</p></details>
<details><summary><b>Capteur ABS changé, voyant toujours allumé : pourquoi ?</b></summary><p>Les codes défaut n'ont peut-être pas été effacés, ou la panne est ailleurs. Relisez les codes, puis contrôlez le câble, le connecteur, la cible et le montage du capteur neuf.</p></details>
<details><summary><b>Système ABS défaillant : que faire ?</b></summary><p>Roulez prudemment jusqu'à un atelier et faites lire les codes défaut. Si le voyant de frein rouge est allumé aussi, arrêtez-vous dès que possible en lieu sûr et ne repartez pas.</p></details>
<details><summary><b>Peut-on nettoyer un capteur ABS au lieu de le changer ?</b></summary><p>Oui, s'il est seulement sale : un nettoyage suffit parfois. Effacez ensuite les codes défaut. Un nettoyage ne répare ni un câble coupé ni un capteur en panne : si le voyant revient, reprenez le diagnostic.</p></details>
<details><summary><b>Faut-il changer les capteurs ABS des deux côtés ?</b></summary><p>Non. On change le capteur désigné par le diagnostic. L'autre reste en place s'il fonctionne.</p></details>
<details><summary><b>Faut-il purger les freins après avoir changé un capteur ABS ?</b></summary><p>Non, si seul le capteur est changé : le circuit de liquide de frein n'est pas ouvert. Il faut en revanche effacer les codes défaut.</p></details>
<details><summary><b>Peut-on changer un capteur ABS soi-même ?</b></summary><p>Les fabricants réservent ce travail à un atelier ou à une personne qualifiée. Il faut aussi un outil de diagnostic, et le capteur peut être grippé dans son logement.</p></details>
<details><summary><b>Le capteur ABS et l'indicateur d'usure des plaquettes, est-ce la même chose ?</b></summary><p>Non. Le capteur ABS mesure la vitesse de la roue. L'indicateur d'usure prévient que les <a href="/blog-pieces-auto/conseils/plaquette-de-frein">plaquettes de frein</a> sont à changer.</p></details>$on_txt$),
    ('eb007ec3-4abb-48e7-bcd9-82b6853b2ca8', '412', 'META', '2c664bdb1f1f17ec35a4774c98c724df', NULL, '17029f88e2571b18f093c8b5840e5ccb',
     'Consulter aussi nos conseils sur les pièces voisines :',
     $on_txt$-&nbsp;<b><a href="/blog-pieces-auto/conseils/roulement-de-roue">Changer le roulement de roue</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/disque-de-frein">Changer le disque de frein</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/agregat-de-freinage">Agrégat de freinage : le bloc de l'ABS</a></b>.<br>-&nbsp;<b><a href="/blog-pieces-auto/conseils/temoin-d-usure">Témoin d'usure des plaquettes</a></b>.$on_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM on_capteur_abs_r3) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 16 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) IN (t.md5_avant, t.md5_avant_bis)),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM on_capteur_abs_r3 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 16 AND p.skp_pg_id = 412;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '16ef1507143d0936f6dfe1f706e94ea1' THEN
    RAISE NOTICE 'mandat ON capteur_abs_r3 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '405348674af0be1b56bb92646b58898d' THEN
    RAISE EXCEPTION 'mandat ON capteur_abs_r3 : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '405348674af0be1b56bb92646b58898d' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM on_capteur_abs_r3);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM on_capteur_abs_r3 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) IN (t.md5_avant, t.md5_avant_bis);
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat ON capteur_abs_r3 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM on_capteur_abs_r3 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat ON capteur_abs_r3 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM on_capteur_abs_r3)) THEN
    RAISE EXCEPTION 'mandat ON capteur_abs_r3 : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 16 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat ON capteur_abs_r3 : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Capteur ABS / ESP : voyant allumé, emplacement, diagnostic'::text,
           'meta_description', 'Où se trouvent les capteurs ABS et ESP, que faire si le voyant ABS s''allume, comment trouver la panne et changer le capteur étape par étape.'::text)
   WHERE p.skp_id = 16 AND p.skp_pg_id = 412
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '405348674af0be1b56bb92646b58898d';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 16)
     OR '16ef1507143d0936f6dfe1f706e94ea1' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 16) THEN
    RAISE EXCEPTION 'mandat ON capteur_abs_r3 : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$on_capteur_abs_r3$;
