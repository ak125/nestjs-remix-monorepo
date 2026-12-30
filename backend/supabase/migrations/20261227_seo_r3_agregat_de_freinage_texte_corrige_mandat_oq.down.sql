-- =============================================================================
-- Retour de 20261227_seo_r3_agregat_de_freinage_texte_corrige_mandat_oq.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- La ligne S6 retrouve son titre vide (NULL).

DO $on_agregat_de_freinage_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE on_agregat_de_freinage_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO on_agregat_de_freinage_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('310', '415', 'S1', '3b7c9dfea4b78cf1ec506ea63ee92c45', '2103e803872a6f66523cf17bf9221b11',
     'Rôle et fonctionnement d''un agrégat de freinage :',
     $oq_txt$L'<b>agrégat de freinage</b>&nbsp;est le <b>bloc hydraulique</b> du système antiblocage des roues, plus connu sous l'abréviation <b>ABS</b> est un système d'assistance au freinage utilisé sur les véhicules roulants pour réguler les pressions de freinage pour éviter le blocage des roues et conserver le pouvoir directionnel. D'autres termes sont également utilisés ou recommandés comme antiblocage de sécurité,&nbsp;système de freinage antiblocage,&nbsp;freins antiblocage, système d'antiblocage de roues. L'<b>agrégat de freinage</b>&nbsp;est un composant principal du circuit de freinage puisque c'est lui qui commande la partie hydraulique du <b>système ABS</b>.L'<b>ABS</b> empêche les roues de se bloquer pendant le freinage, afin de maintenir la maniabilité et la stabilité du véhicule et de garantir la distance de freinage la plus courte possible.<br>La pompe hydraulique exécute les ordres du calculateur et régule la pression dans les freins par le biais des électrovannes. Le groupe hydraulique constitue la connexion hydraulique entre le <b><a href="/pieces/maitre-cylindre-de-frein-258.html">maître-cylindre&nbsp;de la voiture</a></b>&nbsp;et les pistons de freins. Il est logé dans le compartiment moteur. Le calculateur prend en charge les tâches électriques et électroniques, ainsi que toutes les fonctions de commande du système.<br><br><a href="/reference-auto/agregat-de-freinage">En savoir plus : agrégat de freinage — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-agregat-de-freinage">Bruit Agrégat de freinage : causes et diagnostic</a></p>$oq_txt$),
    ('312', '415', 'S2', 'c3c94b14a7a5d69607a8757088496634', '70a8124bb0999f903c0401e493469abc',
     'Quand changer les agrégat de freinage :',
     $oq_txt$<p>L'agrégat de freinage (module ABS/ESP hydraulique) doit être inspecté dès l'apparition de signes de défaillance. Contrairement aux plaquettes ou disques, il ne suit pas un intervalle kilométrique fixe : c'est le comportement du véhicule qui signale sa dégradation.</p>
<ul>
  <li><strong>Voyant ABS ou ESP allumé en continu</strong> — défaillance du module de régulation hydraulique ou d'un capteur associé → faire lire les codes défaut avec un outil OBD avant toute intervention</li>
  <li><strong>Pédale de frein qui pulse anormalement même sur route sèche</strong> — le module active l'ABS de façon intempestive, signe d'une soupape interne défectueuse → contrôler les capteurs de roue et le module</li>
  <li><strong>Freinage asymétrique ou tirage d'un côté</strong> — une voie hydraulique du module est bloquée ou fuit en interne → vérifier la pression de chaque circuit avec un manomètre de frein</li>
  <li><strong>Fuite de liquide de frein autour du bloc hydraulique</strong> — joint torique ou raccord défaillant sur le module → remplacer l'agrégat ou faire reconditionner par un spécialiste</li>
  <li><strong>Bruit de pompe hydraulique continu au démarrage</strong> — moteur électrique du groupe hydraulique usé ou alimenté en permanence → vérifier le relais et le calculateur ESP</li>
</ul>$oq_txt$),
    ('conseil-415-S3-1771439197359', '415', 'S3', '2a4147240724d17777f6eddcae368070', '88fe98a8d6ff6944bd01c4a08e4a5ffe',
     'Comment bien choisir — Agrégat de freinage',
     $oq_txt$<p>L'agrégat de freinage est un module hydraulique de précision intégrant pompe ABS, électrovannes de régulation et calculateur ESP. Contrairement à une pièce d'usure classique, un agrégat mal référencé ne peut pas être compensé par un réglage : la compatibilité exacte avec le véhicule est la seule voie fiable.</p>
<ul>
<li><strong>Référence constructeur ou équivalent homologué</strong> — L'agrégat intègre le calculateur ABS/ESP spécifique au véhicule. Une référence approximative entraîne une non-communication avec le bus CAN et un voyant ABS permanent. Vérifier la référence OEM ou un équivalent validé par le fournisseur.</li>
<li><strong>Compatibilité marque, modèle, année et motorisation</strong> — Les constructeurs font évoluer les versions d'agrégat au fil des millésimes, parfois à VIN identique. Saisir marque, modèle exact, année de mise en circulation et type de motorisation pour filtrer les versions correctes.</li>
<li><strong>Type de circuit de freinage : ABS seul ou ABS+ESP/ASR</strong> — Un véhicule équipé ESP nécessite un agrégat gérant aussi la régulation de stabilité (électrovannes supplémentaires). Substituer un agrégat ABS simple sur un véhicule ESP est impossible mécaniquement.</li>
<li><strong>Nombre de voies hydrauliques (4 ou 8 électrovannes)</strong> — Les agrégats 4 canaux (une vanne par roue) équipent la majorité des véhicules modernes. Certaines configurations 4x4 ou véhicules anciens utilisent des configurations différentes. Vérifier le nombre de prises hydrauliques sur l'original avant commande.</li>
<li><strong>Pression de service et diamètre des raccords hydrauliques</strong> — Les durites de frein se vissent sur l'agrégat selon des standards métriques (M10x1 ou M12x1 selon le constructeur). Un pas de vis différent impose des adaptateurs qui fragilisent le circuit haute pression.</li>
<li><strong>Type de connecteur électrique et nombre de broches</strong> — Le connecteur alimente le calculateur et les électrovannes. Un modèle réconditionné ou adaptable doit présenter un connecteur identique (10, 12 ou 18 broches selon version) pour éviter toute erreur de câblage.</li>
<li><strong>Neuf, rénové ou reconditionné — choisir selon le contexte</strong> — Un agrégat reconditionné par un spécialiste (test sur banc à 200 bar, garantie 12 mois) est une alternative crédible au neuf sur les véhicules de plus de 8 ans. Éviter les reconditionnements sans traçabilité de test hydraulique.</li>
</ul>$oq_txt$),
    ('313', '415', 'S4_DEPOSE', '95571c6b77bceaa6e8baaa214076b343', '8d26e3045088e098f85bb083ec7f9350',
     'Démontage d''un agrégat de freinage :',
     $oq_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/agregat-de-freinage">fiche technique Agrégat de freinage</a> pour connaître les spécifications.</p>
- Débranchez la <b>batterie</b>.<br>- Localisez l'emplacement de votre <b>agrégat de freinage</b>.<br>- Débranchez le connecteur de l'<b>agrégat de freinage</b>.<br>- Desserrez les fixations de l'<b>agrégat de freinage</b>.<br>- Désaccouplez les canalisations hydrauliques de l'<b>agrégat de freinage</b>.<br>- Démontez l'<b>agrégat de freinage</b>.$oq_txt$),
    ('314', '415', 'S4_REPOSE', 'c271c00d7defb504a5f84266841d1a7f', 'bb5e52288e5a522ea979d7cd4c49f0cd',
     'Repose et remontage : agrégat de freinage',
     $oq_txt$<p>Avant d'installer le nouvel agrégat de freinage, vérifiez que sa référence correspond exactement à celle du modèle déposé — connecteur, nombre de canalisations et type de fixations doivent être identiques. Toute erreur de montage sur ce composant hydraulique et électronique entraîne une perte partielle ou totale du freinage assisté.</p>
<ol>
<li>Comparez l'<b>agrégat de freinage neuf</b> avec celui déposé : forme du bloc, position des vis de fixation, nombre de raccords hydrauliques et référence du connecteur électrique.</li>
<li>Nettoyez les surfaces de contact et les filetages des canalisations hydrauliques. Remplacez les joints de raccord de canalisation s'ils sont déformés.</li>
<li>Positionnez l'<b>agrégat de freinage</b> dans son logement. Alignez les trous de fixation sans forcer — un décalage indique un montage incorrect.</li>
<li>Accouplez les <b>canalisations hydrauliques</b> à la main d'abord pour éviter de foirer les filetages, puis serrez au couple constructeur (en général 14 à 18 Nm selon modèle). Vérifiez qu'aucun raccord ne présente de jeu résiduel.</li>
<li>Serrez les <b>vis de fixation du support</b> de l'agrégat au couple préconisé (consulter la fiche technique ou la revue technique du véhicule).</li>
<li>Rebranchez le <b>connecteur électrique</b> de l'agrégat jusqu'au clic de verrouillage. Vérifiez l'absence de tension mécanique sur le câblage.</li>
<li>Rebranchez la <b>batterie</b>. N'allumez pas encore le contact.</li>
<li>Purgez le circuit de freinage ABS à l'aide d'un outil de diagnostic compatible (purge ABS séquentielle obligatoire pour ouvrir les électrovannes et évacuer l'air dans les canaux internes).</li>
<li>Démarrez le moteur et actionnez la <b>pédale de frein</b> plusieurs fois pour établir la pression dans le circuit.</li>
<li>Vérifiez l'absence de fuite hydraulique sur chaque raccord, effacez les codes défaut ABS/ESP avec la valise de diagnostic, puis testez le déclenchement de l'ABS en freinant progressivement sur une zone sécurisée.</li>
</ol>$oq_txt$),
    ('conseil-415-S5-1771439197406', '415', 'S5', '11172eb7a2f76bac69a349ebd657ef5b', '1a0d40f86f7aa0314c099e473505323d',
     'Erreurs à éviter lors du remplacement de l''agrégat de freinage',
     $oq_txt$<p>Ces erreurs sont fréquentes lors du remplacement de l'agrégat de freinage (bloc hydraulique ABS/ESP). Certaines mettent directement en cause la sécurité du freinage.</p>
<table>
  <thead>
    <tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr>
  </thead>
  <tbody>
    <tr>
      <td>Débrancher le connecteur électrique moteur tournant ou calculateur sous tension</td>
      <td>Court-circuit dans le module ABS/ESP, calculateur grillé, perte totale du freinage assisté</td>
      <td>Couper le contact et débrancher la borne négative de la batterie avant toute manipulation électrique sur le bloc</td>
    </tr>
    <tr>
      <td>Ne pas purger le circuit de frein après remplacement</td>
      <td>Air résiduel dans le circuit hydraulique : pédale molle, freinage insuffisant, ABS inopérant</td>
      <td>Effectuer une purge complète sur les 4 roues après montage — certains véhicules nécessitent une purge ABS par valise de diagnostic</td>
    </tr>
    <tr>
      <td>Confondre un défaut de capteur ABS avec une panne d'agrégat</td>
      <td>Remplacement inutile d'une pièce coûteuse (200 à 600 €) alors que le capteur de roue est en cause</td>
      <td>Lire les codes défaut ABS (C/P) avant toute décision : un code C0035 à C0050 pointe les capteurs de roue, pas le bloc hydraulique</td>
    </tr>
    <tr>
      <td>Commander un agrégat sans vérifier la référence exacte (codage VIN)</td>
      <td>Module incompatible avec le calculateur ESP du véhicule — ne communique pas sur le bus CAN</td>
      <td>Utiliser la référence OE du véhicule (VIN ou numéro gravé sur l'ancien bloc) pour garantir la compatibilité calculateur</td>
    </tr>
    <tr>
      <td>Ignorer un voyant ABS allumé en permanence après remplacement</td>
      <td>Le mode dégradé ABS reste actif — freinage d'urgence sans assistance, risque de blocage de roue</td>
      <td>Effacer les codes défaut avec une valise de diagnostic après montage et vérifier l'extinction du voyant sur au moins 2 cycles de démarrage</td>
    </tr>
    <tr>
      <td>Utiliser un agrégat reconditionné sans vérifier la garantie de requalification</td>
      <td>Soudures froides sur la carte électronique interne — panne récurrente dans les 6 à 12 mois</td>
      <td>Exiger un certificat de requalification ou opter pour une pièce OE/OES neuve sur les véhicules de moins de 10 ans</td>
    </tr>
  </tbody>
</table>$oq_txt$),
    ('conseil-415-S6-20260301', '415', 'S6', 'f49c854e8c483ca55432dc6868a1e99a', 'e4674bf1919bb55868f3f9468419d9f8',
     NULL::text,
     $oq_txt$<p>Après le remplacement de votre agrégat de freinage, effectuez ces vérifications dans l'ordre.</p>
<ul>
  <li>Effacer les codes défaut ABS/ESP avec un outil de diagnostic OBD, puis vérifier qu'aucun code P ou C ne se régénère après 5 km de roulage</li>
  <li>Contrôler visuellement l'absence de fuite sur les raccords hydrauliques du bloc ABS</li>
  <li>Vérifier que le voyant ABS au tableau de bord s'éteint dès le démarrage et ne se rallume pas</li>
  <li>Tester le déclenchement ABS à basse vitesse (20 km/h) sur revêtement glissant : la pédale doit pulser normalement sous le pied</li>
  <li>Contrôler que le voyant ESP/contrôle de stabilité est également éteint en roulage</li>
  <li>Purger le circuit de frein si la pompe ABS a été déposée, puis vérifier la fermeté de la pédale</li>
</ul>
<p>Retrouvez les spécifications techniques sur <a href="/reference-auto/agregat-de-freinage">la fiche référence agrégat de freinage</a>.</p>$oq_txt$),
    ('conseil-415-S7-1771439197456', '415', 'S7', '7470617b7355f49a28aca2e0a804b3be', '8373bf0928e351b66c57b04868bdc9ea',
     'Pièces à contrôler et à remplacer avec les agrégat de freinage :',
     $oq_txt$- <b><a href="/pieces/agregat-de-freinage">agrégat de freinage</a></b><br>- <b><a href="/pieces/capteur-abs">capteur abs</a></b><br>- <b><a href="/pieces/cylindre-de-roue">cylindre de roue</a></b><br>- <b><a href="/pieces/disque-de-frein">disque de frein</a></b><br>- <b><a href="/pieces/etrier-de-frein">étrier de frein</a></b><br>- <b><a href="/pieces/flexible-de-frein">flexible de frein</a></b><br>- <b><a href="/pieces/interrupteur-des-feux-de-freins">interrupteur des feux de freins</a></b><br>- <b><a href="/pieces/kit-de-freins-arriere">kit de freins arrière</a></b>$oq_txt$),
    ('conseil-415-S8-1771439197511', '415', 'S8', '7b7f43951f460fe74468aad922a79f5c', 'be55a6b9cbbf1aab688c508cbbf10c07',
     'Questions fréquentes sur les agrégat de freinage :',
     $oq_txt$<details><summary><b>Bloc ABS neuf ou reconditionné ?</b></summary><p>Le reconditionné est 50-70% moins cher. Choisissez un spécialiste reconnu avec garantie. Le neuf est parfois indisponible</p></details>
<details><summary><b>Comment savoir si mon bloc ABS est défaillant ?</b></summary><p>Voyant ABS allumé en permanence, ABS qui ne se déclenche plus au freinage d'urgence, codes défaut P ou C stockés,</p></details>
<details><summary><b>Tous les combien changer le bloc ABS ?</b></summary><p>Pas de périodicité. C'est une pièce électronique durable. Les pannes sont souvent liées à des soudures ou composants</p></details>
<details><summary><b>Peut-on rouler avec le voyant ABS allumé ?</b></summary><p>Oui, le freinage classique fonctionne. Mais l'ABS est désactivé : risque de blocage des roues sur sol glissant.</p></details>
<details><summary><b>Quelle erreur éviter avec le bloc ABS ?</b></summary><p>Ne pas débrancher le bloc moteur tournant. Éviter les courts-circuits lors du diagnostic. Faire une purge ABS</p></details>$oq_txt$),
    ('conseil-415-META-20260321', '415', 'META', '73f80f1410eb8966f14937d31a32a9f5', '0157b02da5889a07d15b3c04a4c53ea4',
     'Meta SEO',
     $oq_txt${"meta_title":"Bloc ABS : voyant allumé, quand remplacer | AutoMecanik","meta_description":"Voyant ABS allumé en permanence, pédale qui pulse, ESP désactivé ? Ce guide explique comment diagnostiquer l'agrégat de freinage, lire les codes défaut ABS et choisir le bon remplacement.","robots":"index,follow","og_type":"article","schema_type":"HowTo"}$oq_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM on_agregat_de_freinage_r3_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 150 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM on_agregat_de_freinage_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 150 AND p.skp_pg_id = 415;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '6abfcf8a1a5a8075387b85c7e124ea84' THEN
    RAISE NOTICE 'mandat OQ agregat_de_freinage_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '0e20d1273d68d419a8c5818b27ea6e01' THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage_r3_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '0e20d1273d68d419a8c5818b27ea6e01' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM on_agregat_de_freinage_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM on_agregat_de_freinage_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM on_agregat_de_freinage_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM on_agregat_de_freinage_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage_r3_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 150 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage_r3_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Agrégat freinage : voyant ABS allumé, remplacement et purge'::text,
           'meta_description', 'Voyant ABS permanent ou pédale qui pulse ? Diagnostic agrégat de freinage, différence neuf/reconditionné et procédure remplacement par véhicule.'::text)
   WHERE p.skp_id = 150 AND p.skp_pg_id = 415
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '0e20d1273d68d419a8c5818b27ea6e01';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 150)
     OR '6abfcf8a1a5a8075387b85c7e124ea84' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 150) THEN
    RAISE EXCEPTION 'mandat OQ agregat_de_freinage_r3_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$on_agregat_de_freinage_r3_retour$;
