-- =============================================================================
-- Retour de 20270102_seo_r3_pompe_de_direction_assistee_texte_corrige_mandat_qw.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- Il rend les textes corrigés par le lot de sécurité du groupe 49, pas les anciens conseils dangereux.
-- Deux parties n'étaient pas dans ce lot (S1, S_GARAGE) : elles reviennent à leur texte d'origine.
-- Ces textes gardent des kilométrages sans deux sources et des phrases internes : ne les remettre en ligne
-- qu'en cas de besoin. L'identité de toute la ligne n'est pas garantie : le déclencheur de la base peut
-- remettre un accent dans un autre champ.

DO $qw_pompe_direction_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE qw_pompe_direction_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qw_pompe_direction_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('40', '12', 'S1', '3bc8de35d65aa60d5bdfd6bb790ca08a', '0e5ed4435f60baabcf1bc30d2c1b6666',
     'Fonction des pompe de direction assistée :',
     $qw_txt$La pompe de direction assistée fournit la pression hydraulique nécessaire au boîtier de direction pour réduire l'effort de braquage du volant. Elle est entraînée par la courroie d'accessoire à partir de la poulie de vilebrequin.<br><br><b>Types de pompes :</b><br><ul><li><b>Pompe hydraulique à palettes :</b> la plus répandue, entraînée mécaniquement par la courroie</li><li><b>Pompe électro-hydraulique :</b> moteur électrique intégré, indépendante du régime moteur</li><li><b>Direction assistée électrique (EPAS) :</b> pas de pompe hydraulique, un moteur électrique assiste directement la crémaillère</li></ul><br>Pièces liées : <b>crémaillère de direction</b>, <b>courroie d'accessoire</b>, <b>durite haute pression de direction</b>, <b>réservoir de liquide de direction</b>.$qw_txt$),
    ('41', '12', 'S2', '98dd506508aaf0f7a1906b2a869df614', 'd942619688150d19ee53a89407112e63',
     'Quand changer les pompe de direction assistée :',
     $qw_txt$<p>La pompe de direction assistée hydraulique maintient la pression dans le circuit de direction pour réduire l'effort au volant. Quand elle se dégrade, les symptômes progressent généralement du simple bruit jusqu'à la perte totale d'assistance. Intervenir tôt permet d'éviter la casse des composants en aval (crémaillère, durites haute pression). Voici les signaux à surveiller.</p>
<ul>
  <li><strong>Grognement ou gémissement en tournant le volant</strong> — Bruit sourd ou sifflement dès que l'on braque, surtout en manœuvre. Cause : pompe en fin de vie dont les palettes internes sont usées, ou niveau de liquide insuffisant qui génère de la cavitation. Action : Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.</li>
  <li><strong>Direction dure à basse vitesse ou lors des manœuvres</strong> — La pression hydraulique fournie par la pompe devient insuffisante pour assister efficacement la crémaillère. Cause : usure avancée des organes internes de la pompe, ou courroie d'accessoire détendue qui réduit la vitesse de rotation de la pompe. Action : Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.</li>
  <li><strong>Sifflement aigu au démarrage qui s'atténue en quelques secondes</strong> — La pompe siffle à froid quand le liquide est visqueux et que la cavitation est maximale. Ce bruit qui disparaît en roulant peut indiquer un niveau de liquide bas ou un début d'usure des joints internes. Action : Faites contrôler le niveau et la pompe par un atelier. Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.</li>
  <li><strong>Mousse ou bulles visibles dans le bocal de liquide</strong> — La présence de bulles signale une entrée d'air dans le circuit (joint d'aspiration défaillant ou durite poreuse). La mousse réduit les performances de la pompe et accélère l'usure. Action : Ne roulez pas dans cet état. Faites trouver l'entrée d'air par un atelier. Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.</li>
  <li><strong>Fuite de liquide de direction autour de la pompe</strong> — Traces d'huile hydraulique sur le bloc moteur ou sous le véhicule au niveau de la pompe. Cause : joints d'étanchéité de la pompe usés ou raccords de durites desserrés. Action : Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.</li>
  <li><strong>Niveau de liquide qui baisse régulièrement sans fuite visible</strong> — Consommation lente de liquide de direction signalant une fuite interne ou sur un raccord non visible. Action : Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.</li>
</ul>$qw_txt$),
    ('77c3464a-fff8-4799-97b9-e99ee12a37c4', '12', 'S3', '189e31e7feccdd08975ec0c942eb199c', 'acdf9566da9e4be4363d591aced0c7fb',
     'Comment choisir vos pompe de direction assistée :',
     $qw_txt$Pour choisir les bons pompe de direction assistée pour votre véhicule :<br>- Marque de votre véhicule<br>- Modèle de votre véhicule<br>- Année de votre véhicule<br>Symptômes déjà constatés. Ne provoquez pas ces symptômes et ne cherchez pas de fuite. Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.<br>- bruit grognement gémissement tournant volant<br>- direction dure en manœuvre à basse vitesse<br>- sifflement aigu au démarrage qui s'atténue<br>- mousse ou bulles dans le bocal de liquide<br>- fuite de liquide au niveau de la pompe<br>- niveau de liquide qui baisse régulièrement<br>- Direction dure en manœuvre à basse vitesse$qw_txt$),
    ('43', '12', 'S4_DEPOSE', '17570f8df0d167c59454791522f204c4', 'c195b288d954f4f61f41a3ad623e6115',
     'Diagnostic des pompe de direction assistée :',
     $qw_txt$<p><strong>Confiez cette intervention à un atelier dès le départ. Ne la réalisez pas vous-même.</strong> Les étapes suivantes décrivent le travail de l'atelier.</p><b>1.</b> Avant de toucher à l'entraînement ou aux raccords, le professionnel laisse refroidir le circuit, immobilise l'entraînement et empêche toute remise en marche. Il vérifie l'absence de pression selon la procédure du véhicule. Au moindre doute, il n'ouvre aucun raccord. Un raccord ne s'ouvre jamais moteur tournant, car le circuit est alors sous forte pression.<br><b>2.</b> L'atelier débranche la batterie, contact coupé, selon la procédure du véhicule.<br><b>3.</b> L'atelier place un bac de récupération sous la pompe : le liquide hydraulique coule quand les durites sont débranchées.<br><b>4.</b> L'atelier détend la courroie d'accessoire par le galet tendeur et la retire de la poulie de la pompe.<br><b>5.</b> Une fois l'absence de pression vérifiée, l'atelier débranche les durites haute pression et retour avec l'outil adapté, puis bouche aussitôt les raccords.<br><b>6.</b> L'atelier soutient la pompe, retire ses vis de fixation, puis la sort sans forcer.<br><b>7.</b> Si la poulie est réutilisée, l'atelier la démonte avec un extracteur adapté, jamais au marteau.$qw_txt$),
    ('44', '12', 'S4_REPOSE', '92dabaceba3b1fd5655311048fa4e5b2', 'd7b57c458e7853d6278ede6cd2d97a6d',
     'Remontage de la pompe de direction assistée : procédure complète',
     $qw_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p><strong>Confiez cette intervention à un atelier dès le départ. Ne la réalisez pas vous-même.</strong> Les étapes suivantes décrivent le travail de l'atelier.</p><p>Le remontage de la pompe de direction assistée implique obligatoirement une purge complète du circuit hydraulique après repose. Sans purge, les bulles d'air dans le circuit provoquent un grincement caractéristique au braquage et accélèrent l'usure de la pompe neuve. L'atelier remplit le circuit avec le liquide prescrit avant toute alimentation de la pompe.</p>
<ol>
<li><strong>Comparer la pompe neuve</strong> — L'atelier compare la <b>pompe de direction assistée neuve</b> avec celle déposée : nombre de gorges de la poulie, type et diamètre des raccords hydrauliques (haute pression et retour basse pression), sens de rotation. Une pompe d'échange standard doit correspondre exactement en termes de raccords et de poulie.</li>
<li><strong>Contrôler les rotules de direction et la crémaillère</strong> — L'atelier contrôle le jeu des <b>rotules de direction</b> et l'état de la <b>crémaillère de direction</b>. En cas de jeu ou de fuite, la voiture ne roule pas avant la réparation.</li>
<li><strong>Mettre le circuit et l'entraînement en sécurité</strong> — Avant de toucher à l'entraînement ou aux raccords, le professionnel laisse refroidir le circuit, immobilise l'entraînement et empêche toute remise en marche. Il vérifie l'absence de pression selon la procédure du véhicule. Au moindre doute, il n'ouvre aucun raccord.</li>
<li><strong>Contrôler la courroie d'accessoires</strong> — L'atelier contrôle la <b>courroie d'accessoires</b> sur toute sa longueur et la remplace si elle est craquelée, usée ou effilochée.</li>
<li><strong>Monter la pompe</strong> — L'atelier soutient la <b>pompe de direction assistée</b> et la pose sur son support. Il applique les prescriptions du véhicule pour les raccords, les joints, les fixations et la tension de courroie.</li>
<li><strong>Raccorder les canalisations hydrauliques</strong> — Circuit sans pression et remise en marche empêchée, l'atelier branche la <b>canalisation haute pression</b> et la <b>canalisation de retour basse pression</b>. Un raccord mal serré fuit sous la pression du circuit.</li>
<li><strong>Remonter la courroie et le cache</strong> — Entraînement immobilisé et remise en marche empêchée, l'atelier place la <b>courroie d'accessoires</b> sur toutes les poulies, règle sa tension selon la procédure du véhicule, puis remet le <b>cache de protection de la pompe</b> si la voiture en a un.</li>
<li><strong>Remplir le circuit</strong> — L'atelier remplit le circuit avec le <b>liquide de direction assistée</b> prescrit avant toute alimentation de la pompe.</li>
<li><strong>Faire purger le circuit</strong> — Ne démarrez pas pour rechercher une fuite. L'atelier purge et contrôle le circuit sur place avant de rouler. Au moindre doute, faites transporter la voiture. Avant toute remise sous tension et pendant la purge, l'atelier s'assure que personne ne se trouve sous la voiture ni près des roues, de la courroie ou des pièces mobiles. Il rebranche la <b>batterie</b>, contact coupé, au moment prévu par le constructeur.</li>
<li><strong>Contrôle final</strong> — L'atelier contrôle le niveau, les raccords et l'assistance avant de rouler. Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.</li>
</ol>$qw_txt$),
    ('85b82880-7b02-44ef-b60f-917212db6629', '12', 'S5', '19b76712fc88f2ed6785f4382967ef8a', '2eadbf2b03a80cb5c20cf2b5b09d33d6',
     'Erreurs à éviter avec les pompe de direction assistée :',
     $qw_txt$Erreurs fréquentes avec la pompe de direction assistée :<br><ul><li>Rouler avec un niveau d'huile de direction bas — la pompe aspiré de l'air, cavite et s'use prématurément. Vérifier le niveau régulièrement</li><li>Utiliser une huile hydraulique non conforme — chaque constructeur préconisé un type d'huile spécifique (ATF, CHF, LHM), les mélanger dégradé les joints internes</li><li>Ignorer un sifflement ou un gémissement en braquant — signe de pompe en fin de vie ou de niveau d'huile bas</li><li>Ne pas vérifier l'état de la courroie d'accessoire — une courroie détendue fait patiner la poulie de la pompe et réduit la pression hydraulique</li><li>Oublier de purger le circuit hydraulique après remplacement — l'air dans le circuit provoque un fonctionnement saccade et bruyant de la direction</li><li>Négliger de faire contrôler les durites haute pression et le boîtier de direction par l'atelier. Ne recherchez pas une fuite vous-même. N'approchez ni le visage, ni les mains, ni un chiffon des raccords.</li></ul>$qw_txt$),
    ('conseil-12-S_GARAGE-1772494597837', '12', 'S_GARAGE', 'd04b83c1469e6ae32b329a4863438c9b', 'ef933bebba599e28526f37d28435f06b',
     'Quand confier le remplacement des pompe de direction assistée à un professionnel :',
     $qw_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$qw_txt$),
    ('56cc6f78-b578-472f-b3ee-e2d174664800', '12', 'S6', '4719a00e16c7f9464eda993c5ac9b7a2', '872679b976d3e1063b7ee646ec7af58c',
     'Vérification après remplacement',
     $qw_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><h4>Contrôles sur place, faits par l'atelier</h4><ul><li>Ne démarrez pas pour rechercher une fuite. L'atelier purge et contrôle le circuit sur place avant de rouler. Au moindre doute, faites transporter la voiture.</li><li>L'atelier vérifie le niveau après purge dans les conditions prévues par le constructeur.</li><li>Regarder tous les raccords à distance, avec une lampe, sans approcher le visage ni les mains : aucune fuite de liquide ne doit apparaître. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression, et ne resserrez rien. Faites contrôler le circuit en atelier.</li><li>Écouter le bruit de la pompe : un ronronnement sourd est normal, un gémissement aigu indique de l'air dans le circuit</li><li>L'atelier contrôle la courroie moteur arrêté, entraînement immobilisé et remise en marche empêchée.</li></ul><h4>Avant de reprendre la route</h4><ul><li>Ne roulez pas pour essayer la direction. L'atelier la contrôle sur place avant de rendre la voiture.</li><li>Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.</li></ul><div class="warning-box"><strong>⚠️ Important :</strong> Un gémissement persistant après purge complète peut indiquer une prise d'air sur un raccord ou une durite d'aspiration poreuse. Ne pas ignorer ce bruit — la pompe s'usera prématurément.</div>$qw_txt$),
    ('01841bc8-2754-4171-8052-ca93381f326f', '12', 'S7', '222af6f204d44e08e665f921ee905489', '5f167ba8a6729af7bfa0f8422afc865e',
     'Pièces à contrôler et à remplacer avec les pompe de direction assistée :',
     $qw_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un pompe de direction assistée ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le pompe de direction assistée compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon pompe de direction assistée est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un pompe de direction assistée défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Non. Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.</p></div></div></div><hr>- <b><a href="/pieces/colonne-de-direction">colonne de direction</a></b><br>- <b><a href="/pieces/courroie-d-accessoire">courroie d'accessoire</a></b><br>- <b><a href="/pieces/cremailliere-de-direction">crémaillère de direction</a></b><br>- <b><a href="/pieces/poulie-vilebrequin">poulie vilebrequin #LinkGamme_3213#</a></b><br>- <b><a href="/pieces/rotule-de-direction">rotule de direction #LinkGamme_2066#</a></b><br>- <b><a href="/pieces/rotule-de-suspension">rotule de suspension #LinkGamme_2462#</a></b>$qw_txt$),
    ('3f380c45-3f93-4da6-82fe-238276e5a8da', '12', 'S8', 'bfacd715243ed2e26ea2739763e8df29', '415a2dffd56f2a43c1ad81523cf5cdee',
     'Questions fréquentes sur les pompe de direction assistée :',
     $qw_txt$<details><summary><b>Pompe de direction assistée OE ou échange standard ?</b></summary><p>L'échange standard est économique et fiable. Vérifiez la compatibilité exacte (nombre de gorges poulie, type de raccords).</p></details>
<details><summary><b>Comment savoir si ma pompe de direction assistée est HS ?</b></summary><p>Bruit de grognement ou sifflement au volant, direction dure surtout en manœuvre, mousse dans le bocal de liquide.</p></details>
<details><summary><b>Tous les combien changer la pompe de direction assistée ?</b></summary><p>Entre 150 000 et 250 000 km. Changer le liquide tous les 100 000 km prolonge sa durée de vie.</p></details>
<details><summary><b>Peut-on changer la pompe de direction assistée soi-même ?</b></summary><p>Non. Selon HELLA, seul un professionnel formé doit changer cette pompe. N'ouvrez aucun raccord vous-même. Même moteur arrêté, le circuit peut rester sous pression.</p></details>
<details><summary><b>Quelle erreur éviter avec la pompe de direction assistée ?</b></summary><p>Ne pas rouler sans liquide (détruit la pompe en quelques minutes). Bien purger le circuit après remplacement.</p></details>$qw_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qw_pompe_direction_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qw_pompe_direction_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QW pompe_direction_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qw_pompe_direction_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qw_pompe_direction_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qw_pompe_direction_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qw_pompe_direction_r3_retour)) THEN
    RAISE EXCEPTION 'mandat QW pompe_direction_r3_retour : une autre colonne a changé';
  END IF;
END
$qw_pompe_direction_r3_retour$;
