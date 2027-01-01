-- =============================================================================
-- Migration : Pompe de direction assistée, page conseils R3, passages dangereux seulement
-- Date      : 2027-01-01
-- Scope     : public.__seo_gamme_conseil, gamme 12, 8 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Passages jugés dangereux par Codex le 1er janvier 2027 (avis QW, QX et groupe 49), avec ses phrases de remplacement.
-- RETOUR : 20270101_seo_r3_pompe_direction_danger_49_v2.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_direction_danger_49_v2$
DECLARE
  v_total constant integer := 8;
  v_avant integer;
  v_apres integer;
  v_texte text;
  v_ecrit text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_direction_danger_49_v2 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_direction_danger_49_v2 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('41', 'S2', '5be541fa7dcf9c62b45460a376ae04d1', '4873c130a2566ccfa1ff596456b41e00', 1,
     $sec_txt$<strong>Grognement ou gémissement en tournant le volant</strong> — Bruit sourd ou sifflement dès que l'on braque, surtout en manœuvre. Cause : pompe en fin de vie dont les palettes internes sont usées, ou niveau de liquide insuffisant qui génère de la cavitation. Action : vérifier le niveau de liquide dans le bocal (moteur chaud), compléter si nécessaire et réévaluer ; si le bruit persiste à niveau correct, la pompe est à remplacer.$sec_txt$,
     $sec_txt$<strong>Grognement ou gémissement en tournant le volant</strong> — Bruit sourd ou sifflement dès que l'on braque, surtout en manœuvre. Cause : pompe en fin de vie dont les palettes internes sont usées, ou niveau de liquide insuffisant qui génère de la cavitation. Action : Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.$sec_txt$),
    ('41', 'S2', '5be541fa7dcf9c62b45460a376ae04d1', '4873c130a2566ccfa1ff596456b41e00', 2,
     $sec_txt$<strong>Direction dure à basse vitesse ou lors des manœuvres</strong> — La pression hydraulique fournie par la pompe devient insuffisante pour assister efficacement la crémaillère. Cause : usure avancée des organes internes de la pompe, ou courroie d'accessoire détendue qui réduit la vitesse de rotation de la pompe. Action : tester en stationnaire, roues braquées à fond ; si l'effort est très important, c'est un signe de défaillance franche.$sec_txt$,
     $sec_txt$<strong>Direction dure à basse vitesse ou lors des manœuvres</strong> — La pression hydraulique fournie par la pompe devient insuffisante pour assister efficacement la crémaillère. Cause : usure avancée des organes internes de la pompe, ou courroie d'accessoire détendue qui réduit la vitesse de rotation de la pompe. Action : Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.$sec_txt$),
    ('41', 'S2', '5be541fa7dcf9c62b45460a376ae04d1', '4873c130a2566ccfa1ff596456b41e00', 3,
     $sec_txt$<strong>Sifflement aigu au démarrage qui s'atténue en quelques secondes</strong> — La pompe siffle à froid quand le liquide est visqueux et que la cavitation est maximale. Ce bruit qui disparaît en roulant peut indiquer un niveau de liquide bas ou un début d'usure des joints internes. Action : contrôler le niveau à froid et à chaud ; un sifflement persistant même à chaud indique une pompe à remplacer.$sec_txt$,
     $sec_txt$<strong>Sifflement aigu au démarrage qui s'atténue en quelques secondes</strong> — La pompe siffle à froid quand le liquide est visqueux et que la cavitation est maximale. Ce bruit qui disparaît en roulant peut indiquer un niveau de liquide bas ou un début d'usure des joints internes. Action : Faites contrôler le niveau et la pompe par un atelier. Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.$sec_txt$),
    ('41', 'S2', '5be541fa7dcf9c62b45460a376ae04d1', '4873c130a2566ccfa1ff596456b41e00', 4,
     $sec_txt$<strong>Mousse ou bulles visibles dans le bocal de liquide</strong> — La présence de bulles signale une entrée d'air dans le circuit (joint d'aspiration défaillant ou durite poreuse). La mousse réduit les performances de la pompe et accélère l'usure. Action : ne pas rouler dans cet état sans diagnostic ; purger le circuit après remplacement des joints ou de la pompe.$sec_txt$,
     $sec_txt$<strong>Mousse ou bulles visibles dans le bocal de liquide</strong> — La présence de bulles signale une entrée d'air dans le circuit (joint d'aspiration défaillant ou durite poreuse). La mousse réduit les performances de la pompe et accélère l'usure. Action : Ne roulez pas dans cet état. Faites trouver l'entrée d'air par un atelier. Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.$sec_txt$),
    ('41', 'S2', '5be541fa7dcf9c62b45460a376ae04d1', '4873c130a2566ccfa1ff596456b41e00', 5,
     $sec_txt$<strong>Fuite de liquide de direction autour de la pompe</strong> — Traces d'huile hydraulique sur le bloc moteur ou sous le véhicule au niveau de la pompe. Cause : joints d'étanchéité de la pompe usés ou raccords de durites desserrés. Action : localiser précisément la source (pompe elle-même ou raccord) ; une fuite même lente finit par vider le circuit et provoquer une panne sèche.$sec_txt$,
     $sec_txt$<strong>Fuite de liquide de direction autour de la pompe</strong> — Traces d'huile hydraulique sur le bloc moteur ou sous le véhicule au niveau de la pompe. Cause : joints d'étanchéité de la pompe usés ou raccords de durites desserrés. Action : Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.$sec_txt$),
    ('41', 'S2', '5be541fa7dcf9c62b45460a376ae04d1', '4873c130a2566ccfa1ff596456b41e00', 6,
     $sec_txt$<strong>Niveau de liquide qui baisse régulièrement sans fuite visible</strong> — Consommation lente de liquide de direction signalant une fuite interne ou sur un raccord non visible. Action : surveiller le niveau à intervalles rapprochés, inspecter les soufflets de crémaillère (qui peuvent masquer une fuite en aval) ; un diagnostic professionnel est recommandé si la source n'est pas identifiable visuellement.$sec_txt$,
     $sec_txt$<strong>Niveau de liquide qui baisse régulièrement sans fuite visible</strong> — Consommation lente de liquide de direction signalant une fuite interne ou sur un raccord non visible. Action : Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.$sec_txt$),
    ('77c3464a-fff8-4799-97b9-e99ee12a37c4', 'S3', 'a7c6df413075eace2c0d350d95f9b1e5', 'fab9695ea4dad61ade30c09322c917d7', 1,
     $sec_txt$- Vérifier : bruit grognement gémissement tournant volant<br>- Vérifier : direction dure en manœuvre à basse vitesse<br>- Vérifier : sifflement aigu au démarrage qui s'atténue<br>- Vérifier : mousse ou bulles dans le bocal de liquide<br>- Vérifier : fuite de liquide au niveau de la pompe<br>- Vérifier : niveau de liquide qui baisse régulièrement<br>- Vérifier : Direction dure en manœuvre à basse vitesse$sec_txt$,
     $sec_txt$Symptômes déjà constatés. Ne provoquez pas ces symptômes et ne cherchez pas de fuite. Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture.<br>- bruit grognement gémissement tournant volant<br>- direction dure en manœuvre à basse vitesse<br>- sifflement aigu au démarrage qui s'atténue<br>- mousse ou bulles dans le bocal de liquide<br>- fuite de liquide au niveau de la pompe<br>- niveau de liquide qui baisse régulièrement<br>- Direction dure en manœuvre à basse vitesse$sec_txt$),
    ('43', 'S4_DEPOSE', '54f783a9836e00c66427888a4f513f5d', '2202215ce95cdee8661c0e68698a6128', 1,
     $sec_txt$<b>1.</b> Couper le moteur et laisser refroidir : le liquide de direction peut être brûlant. Ne jamais ouvrir un raccord moteur tournant, car le circuit est alors sous forte pression. Débrancher ensuite la batterie.<br><b>2.</b> Placer un bac de récupération sous la pompe — le liquide hydraulique coule à la déconnexion des durites.<br><b>3.</b> Détendre la courroie d'accessoire via le galet tendeur et la retirer de la poulie de la pompe.<br><b>4.</b> Faites mettre le circuit en sécurité et vérifier l'absence de pression selon la procédure du constructeur avant d'ouvrir un raccord. Si cette vérification est impossible, n'ouvrez pas le circuit. Déconnecter ensuite les durites haute pression et retour (clé à fourche, ne pas utiliser de pince) — obturer immédiatement les raccords pour éviter l'entrée d'air.<br><b>5.</b> Dévisser les vis de fixation de la pompe sur le support moteur (2 à 3 vis selon véhicule).<br><b>6.</b> Déposer la pompe en dégageant la poulie du passage de courroie.<br><b>7.</b> Si la poulie est réutilisée : la démonter avec un extracteur adapte (ne jamais frapper au marteau).$sec_txt$,
     $sec_txt$<p><strong>Confiez cette intervention à un atelier dès le départ. Ne la réalisez pas vous-même.</strong> Les étapes suivantes décrivent le travail de l'atelier.</p><b>1.</b> Avant de toucher à l'entraînement ou aux raccords, le professionnel laisse refroidir le circuit, immobilise l'entraînement et empêche toute remise en marche. Il vérifie l'absence de pression selon la procédure du véhicule. Au moindre doute, il n'ouvre aucun raccord. Un raccord ne s'ouvre jamais moteur tournant, car le circuit est alors sous forte pression.<br><b>2.</b> L'atelier débranche la batterie, contact coupé, selon la procédure du véhicule.<br><b>3.</b> L'atelier place un bac de récupération sous la pompe : le liquide hydraulique coule quand les durites sont débranchées.<br><b>4.</b> L'atelier détend la courroie d'accessoire par le galet tendeur et la retire de la poulie de la pompe.<br><b>5.</b> Une fois l'absence de pression vérifiée, l'atelier débranche les durites haute pression et retour avec l'outil adapté, puis bouche aussitôt les raccords.<br><b>6.</b> L'atelier soutient la pompe, retire ses vis de fixation, puis la sort sans forcer.<br><b>7.</b> Si la poulie est réutilisée, l'atelier la démonte avec un extracteur adapté, jamais au marteau.$sec_txt$),
    ('44', 'S4_REPOSE', '54518381741e88555280192deec09550', 'bf1a0d4c12bd73c06b7cbf9817b1f458', 1,
     $sec_txt$<p>Le remontage de la pompe$sec_txt$,
     $sec_txt$<p><strong>Confiez cette intervention à un atelier dès le départ. Ne la réalisez pas vous-même.</strong> Les étapes suivantes décrivent le travail de l'atelier.</p><p>Le remontage de la pompe$sec_txt$),
    ('44', 'S4_REPOSE', '54518381741e88555280192deec09550', 'bf1a0d4c12bd73c06b7cbf9817b1f458', 2,
     $sec_txt$Ne jamais démarrer le moteur sans s'assurer que le bocal de liquide de direction est au niveau maximum.$sec_txt$,
     $sec_txt$L'atelier remplit le circuit avec le liquide prescrit avant toute alimentation de la pompe.$sec_txt$),
    ('44', 'S4_REPOSE', '54518381741e88555280192deec09550', 'bf1a0d4c12bd73c06b7cbf9817b1f458', 3,
     $sec_txt$<li><strong>Contrôler la conformité de la pompe neuve</strong> — Comparer la <b>pompe de direction assistée neuve</b> avec celle déposée : nombre de gorges de la poulie, type et diamètre des raccords hydrauliques (haute pression et retour basse pression), sens de rotation. Une pompe d'échange standard doit correspondre exactement en termes de raccords et de poulie.</li>
<li><strong>Inspecter les rotules de direction et la crémaillère</strong> — Contrôler l'absence de jeu dans les <b>rotules de direction</b> et vérifier l'état de la <b>crémaillère de direction</b> : fuites de soufflet, jeu dans le boîtier. Profiter de l'accès au circuit de direction pour signaler ou traiter ces défaillances.</li>
<li><strong>Contrôler l'état de la courroie d'accessoires</strong> — Inspecter la <b>courroie d'accessoires</b> sur toute sa longueur : craquelures, usure des flancs, effilochage. Si la courroie approche de son kilométrage de remplacement (généralement 120 000 à 150 000 km), la remplacer maintenant pendant que l'accès est dégagé.</li>
<li><strong>Monter la pompe et graisser les fixations</strong> — Positionner la <b>pompe de direction assistée</b> sur son support. Appliquer un filet de frein-filet ou graisser les fixations pour éviter le grippage. Serrer les boulons de fixation progressivement sans serrage définitif pour permettre le positionnement de la courroie.</li>
<li><strong>Reconnecter les canalisations hydrauliques</strong> — Brancher la <b>canalisation haute pression</b> et la <b>canalisation de retour basse pression</b> sur leurs raccords respectifs de la pompe. Serrer les raccords banjo ou unions à la clé dynamométrique. Un raccord insuffisamment serré fuit sous la pression du circuit direction (jusqu'à 100 bars en plein braquage).</li>
<li><strong>Remonter et tendre la courroie d'accessoires</strong> — Engager la <b>courroie d'accessoires</b> sur toutes les poulies dans l'ordre correct. Régler la tension : la courroie doit présenter un léger fléchissement (environ 10 mm sous pression du pouce) sur le brin le plus long. Serrer définitivement les fixations de la pompe une fois la tension correcte obtenue.</li>
<li><strong>Remonter le cache de protection</strong> — Remettre en place le <b>cache de protection de la pompe</b> si le véhicule en est équipé. Vérifier que les fixations sont bien serrées.</li>
<li><strong>Remplir le bocal de liquide de direction</strong> — Verser du <b>liquide de direction assistée</b> neuf (spécification constructeur — ne pas utiliser du liquide ATF universel sans vérification) jusqu'au repère MAX du bocal. Le bocal doit être plein avant tout démarrage.</li>
$sec_txt$,
     $sec_txt$<li><strong>Comparer la pompe neuve</strong> — L'atelier compare la <b>pompe de direction assistée neuve</b> avec celle déposée : nombre de gorges de la poulie, type et diamètre des raccords hydrauliques (haute pression et retour basse pression), sens de rotation. Une pompe d'échange standard doit correspondre exactement en termes de raccords et de poulie.</li>
<li><strong>Contrôler les rotules de direction et la crémaillère</strong> — L'atelier contrôle le jeu des <b>rotules de direction</b> et l'état de la <b>crémaillère de direction</b>. En cas de jeu ou de fuite, la voiture ne roule pas avant la réparation.</li>
<li><strong>Mettre le circuit et l'entraînement en sécurité</strong> — Avant de toucher à l'entraînement ou aux raccords, le professionnel laisse refroidir le circuit, immobilise l'entraînement et empêche toute remise en marche. Il vérifie l'absence de pression selon la procédure du véhicule. Au moindre doute, il n'ouvre aucun raccord.</li>
<li><strong>Contrôler la courroie d'accessoires</strong> — L'atelier contrôle la <b>courroie d'accessoires</b> sur toute sa longueur et la remplace si elle est craquelée, usée ou effilochée.</li>
<li><strong>Monter la pompe</strong> — L'atelier soutient la <b>pompe de direction assistée</b> et la pose sur son support. Il applique les prescriptions du véhicule pour les raccords, les joints, les fixations et la tension de courroie.</li>
<li><strong>Raccorder les canalisations hydrauliques</strong> — Circuit sans pression et remise en marche empêchée, l'atelier branche la <b>canalisation haute pression</b> et la <b>canalisation de retour basse pression</b>. Un raccord mal serré fuit sous la pression du circuit.</li>
<li><strong>Remonter la courroie et le cache</strong> — Entraînement immobilisé et remise en marche empêchée, l'atelier place la <b>courroie d'accessoires</b> sur toutes les poulies, règle sa tension selon la procédure du véhicule, puis remet le <b>cache de protection de la pompe</b> si la voiture en a un.</li>
<li><strong>Remplir le circuit</strong> — L'atelier remplit le circuit avec le <b>liquide de direction assistée</b> prescrit avant toute alimentation de la pompe.</li>
$sec_txt$),
    ('44', 'S4_REPOSE', '54518381741e88555280192deec09550', 'bf1a0d4c12bd73c06b7cbf9817b1f458', 4,
     $sec_txt$<strong>Purger le circuit et rebrancher la batterie</strong> — Rebrancher la <b>batterie</b>. Démarrer le moteur. Sans rouler, braquer les roues à fond de gauche à droite plusieurs fois lentement pour chasser les bulles d'air du circuit. Contrôler le niveau dans le bocal entre chaque rotation et compléter si nécessaire. Recommencer jusqu'à ce que le niveau soit stable et que le braquage soit silencieux.$sec_txt$,
     $sec_txt$<strong>Faire purger le circuit</strong> — Ne démarrez pas pour rechercher une fuite. L'atelier purge et contrôle le circuit sur place avant de rouler. Au moindre doute, faites transporter la voiture. Avant toute remise sous tension et pendant la purge, l'atelier s'assure que personne ne se trouve sous la voiture ni près des roues, de la courroie ou des pièces mobiles. Il rebranche la <b>batterie</b>, contact coupé, au moment prévu par le constructeur.$sec_txt$),
    ('44', 'S4_REPOSE', '54518381741e88555280192deec09550', 'bf1a0d4c12bd73c06b7cbf9817b1f458', 5,
     $sec_txt$<strong>Essai routier et contrôle final</strong> — Effectuer un essai routier incluant des manœuvres lentes pour confirmer l'absence de grincement ou de dureté anormale au braquage. Vérifier après l'essai l'absence de fuite autour des raccords et le niveau de liquide dans le bocal.$sec_txt$,
     $sec_txt$<strong>Contrôle final</strong> — L'atelier contrôle le niveau, les raccords et l'assistance avant de rouler. Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.$sec_txt$),
    ('85b82880-7b02-44ef-b60f-917212db6629', 'S5', '12526e41d8b117690fb306714001f4a7', '921dca2bb011a4d9ab0ad217aca4838f', 1,
     $sec_txt$Ne pas inspecter les durites haute pression et le boîtier de direction — une fuite en aval de la pompe provoque les mêmes symptômes qu'une pompe défaillante$sec_txt$,
     $sec_txt$Négliger de faire contrôler les durites haute pression et le boîtier de direction par l'atelier. Ne recherchez pas une fuite vous-même. N'approchez ni le visage, ni les mains, ni un chiffon des raccords.$sec_txt$),
    ('56cc6f78-b578-472f-b3ee-e2d174664800', 'S6', '1880a9d910b94014a081841f1c89d4b8', '89f4bcdcdef849fadd90d7fb04939596', 1,
     $sec_txt$Vérifier le niveau de liquide dans le réservoir après purge (entre MIN et MAX, moteur chaud)$sec_txt$,
     $sec_txt$L'atelier vérifie le niveau après purge dans les conditions prévues par le constructeur.$sec_txt$),
    ('56cc6f78-b578-472f-b3ee-e2d174664800', 'S6', '1880a9d910b94014a081841f1c89d4b8', '89f4bcdcdef849fadd90d7fb04939596', 2,
     $sec_txt$Observez seulement un éventuel patinage. Faites contrôler la tension moteur arrêté et entraînement sécurisé.$sec_txt$,
     $sec_txt$L'atelier contrôle la courroie moteur arrêté, entraînement immobilisé et remise en marche empêchée.$sec_txt$),
    ('56cc6f78-b578-472f-b3ee-e2d174664800', 'S6', '1880a9d910b94014a081841f1c89d4b8', '89f4bcdcdef849fadd90d7fb04939596', 3,
     $sec_txt$<h4>Contrôles statiques (moteur tournant)</h4><ul>$sec_txt$,
     $sec_txt$<h4>Contrôles sur place, faits par l'atelier</h4><ul><li>Ne démarrez pas pour rechercher une fuite. L'atelier purge et contrôle le circuit sur place avant de rouler. Au moindre doute, faites transporter la voiture.</li>$sec_txt$),
    ('56cc6f78-b578-472f-b3ee-e2d174664800', 'S6', '1880a9d910b94014a081841f1c89d4b8', '89f4bcdcdef849fadd90d7fb04939596', 4,
     $sec_txt$<h4>Test routier progressif</h4><ul><li>Manœuvrer à l'arrêt : la direction doit être légère et homogène de butée à butée</li><li>Rouler à 50 km/h : pas de durcissement de la direction ni de vibration dans le volant</li><li>Effectuer des créneaux : assistance constante, sans à-coup ni bruit anormal</li><li>Après 100 km, recontrôler le niveau de liquide et l'absence de fuites</li></ul>$sec_txt$,
     $sec_txt$<h4>Avant de reprendre la route</h4><ul><li>Ne roulez pas pour essayer la direction. L'atelier la contrôle sur place avant de rendre la voiture.</li><li>Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.</li></ul>$sec_txt$),
    ('01841bc8-2754-4171-8052-ca93381f326f', 'S7', '9bfcd2a719005a6d23989116f43396f3', '2c4d5506739101e28481185f296e6997', 1,
     $sec_txt$Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.$sec_txt$,
     $sec_txt$Non. Si la direction durcit, si le niveau baisse ou si vous soupçonnez une fuite, arrêtez-vous en sécurité, ne repartez pas et faites remorquer la voiture. N'approchez ni le visage, ni la main, ni un chiffon des raccords.$sec_txt$),
    ('3f380c45-3f93-4da6-82fe-238276e5a8da', 'S8', '0c23f176ac828c135746bcb32aa87cce', 'b7dae223ba0279bac5cc7a90b0a94a91', 1,
     $sec_txt$Oui, opération accessible. Détendre la courroie, débrancher les durites, déposer la pompe. Purge obligatoire après.$sec_txt$,
     $sec_txt$Non. Selon HELLA, seul un professionnel formé doit changer cette pompe. N'ouvrez aucun raccord vous-même. Même moteur arrêté, le circuit peut rester sous pression.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_direction_danger_49_v2) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '12' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_direction_danger_49_v2 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_direction_danger_49_v2 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_direction_danger_49_v2 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '12' AND c.sgc_section_type::text = r.section AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_direction_danger_49_v2 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_direction_danger_49_v2 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte
      WHERE sgc_id::text = r.id AND sgc_pg_id::text = '12' AND sgc_section_type::text = r.section AND md5(sgc_content) = r.md5_avant
      RETURNING md5(sgc_content) INTO STRICT v_ecrit;
    IF v_ecrit IS DISTINCT FROM r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_direction_danger_49_v2 : texte relu après écriture différent du texte prévu pour la ligne % ; rien n''est écrit', r.id;
    END IF;
  END LOOP;
END
$sec_pompe_direction_danger_49_v2$;
