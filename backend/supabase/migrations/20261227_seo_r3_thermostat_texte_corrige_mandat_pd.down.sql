-- =============================================================================
-- Retour de 20261227_seo_r3_thermostat_texte_corrige_mandat_pd.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $pd_thermostat_r3_retour$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE pd_thermostat_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO pd_thermostat_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('265', '316', 'S1', 'd2dc5353bd1b04ccedabde17a38504e3', '7f0f4da42c1fa556572099f10e6ceeec',
     'Rôle du thermostat moteur',
     $pd_txt$<p>Le <strong>thermostat</strong> est une vanne thermostatique mécanique ou électronique placée dans le circuit de refroidissement du moteur. Sa mission est de réguler le débit de liquide de refroidissement entre le bloc moteur et le <strong>radiateur de refroidissement</strong> selon la température moteur, afin de maintenir le moteur dans sa plage de fonctionnement optimale.</p>
<p>Quand le moteur est froid, le thermostat reste fermé : le liquide de refroidissement circule uniquement dans le petit circuit (bloc moteur et échangeur de chauffage habitacle), permettant au moteur d'atteindre rapidement sa température de fonctionnement. Lorsque la température du liquide dépasse le seuil d'ouverture du thermostat (gravé sur la cloche, typiquement 82 °C, 87 °C ou 92 °C selon le moteur), la capsule de cire interne se dilate, pousse le pointeau et ouvre le grand circuit — le liquide chaud est alors envoyé vers le radiateur pour y être refroidi par le flux d'air.</p>
<p>Ce cycle d'ouverture et de fermeture répété maintient le moteur dans sa plage thermique idéale, ce qui réduit la consommation de carburant, limite l'usure des segments et maintient l'efficacité de la <strong>pompe à eau</strong>. Sur les motorisations post-2010 (notamment BMW, Volkswagen, PSA), le thermostat est à commande électronique (e-thermostat) piloté par le calculateur moteur pour des performances thermiques plus fines.</p>
<p>Pièces directement liées : <strong>radiateur de refroidissement</strong>, <strong>pompe à eau</strong>, <strong>durites de refroidissement</strong>, <strong>vase d'expansion</strong> et <strong>ventilateur de refroidissement</strong>.</p>$pd_txt$),
    ('267', '316', 'S2', 'd502a2160bbf416f35947169fe754505', '266259045bc186efdd2ea35d0b23874d',
     'Quand changer le thermostat — symptômes',
     $pd_txt$<p>Le thermostat n'a pas d'intervalle de remplacement kilométrique strict, mais un remplacement préventif est conseillé à 100 000 km ou lors de toute intervention sur le circuit de refroidissement. Un thermostat défaillant prend deux formes : bloqué fermé (surchauffe rapide) ou bloqué ouvert (moteur trop froid en permanence).</p>
<table>
<thead><tr><th>Symptôme observé</th><th>Cause probable</th><th>Action recommandée</th></tr></thead>
<tbody>
<tr><td>Aiguille de température dans le rouge rapidement (moins de 10 min)</td><td>Thermostat bloqué en position fermée — le liquide ne circule pas vers le radiateur</td><td>Arrêter le moteur immédiatement. Vérifier la durite radiateur haute : si elle reste froide moteur chaud, le thermostat est bloqué fermé.</td></tr>
<tr><td>Moteur qui ne monte jamais en température, aiguille sous 60 °C</td><td>Thermostat bloqué en position ouverte — le circuit grand froid ne se ferme jamais</td><td>Surconsommation de carburant, chauffage habitacle froid : remplacer le thermostat.</td></tr>
<tr><td>Chauffage habitacle froid ou très lent à chauffer</td><td>Thermostat bloqué ouvert ou niveau liquide bas</td><td>Vérifier le niveau du liquide de refroidissement à froid en premier, puis tester le thermostat.</td></tr>
<tr><td>Sifflement ou vapeur s'échappant du capot</td><td>Surchauffe avancée — pression excessive dans le circuit</td><td>Arrêter le moteur immédiatement. Ne pas ouvrir le bouchon du vase d'expansion moteur chaud.</td></tr>
<tr><td>Odeur de liquide de refroidissement chaud (sucré)</td><td>Fuite sous pression liée à la surchauffe ou joint de boîtier thermostat usé</td><td>Inspecter le boîtier thermostat et les durites pour détecter la fuite.</td></tr>
<tr><td>Plus de 100 000 km sans remplacement</td><td>Vieillissement de la capsule de cire — plage d'ouverture moins précise</td><td>Remplacement préventif lors de la prochaine intervention sur le circuit de refroidissement.</td></tr>
</tbody>
</table>$pd_txt$),
    ('conseil-316-S3-1771509185510', '316', 'S3', '70f09eab658439f1e09f0bb0040cee9f', '0133a8ab0d7530b3945444bec30566c1',
     'Comment bien choisir — Thermostat',
     $pd_txt$<p>Le thermostat régule le flux de liquide de refroidissement en maintenant le moteur dans sa plage de température optimale, généralement entre 85 °C et 105 °C selon la conception constructeur. Un thermostat bloqué en position fermée provoque la surchauffe en quelques kilomètres ; bloqué en position ouverte, il fait tourner le moteur trop froid, augmentant la consommation et l'usure des segments. La sélection doit être précise sur trois paramètres clés.</p>
<ul>
<li><strong>Température d'ouverture gravée sur la cloche</strong> — Chaque thermostat porte une valeur en °C (ex. 82 °C, 87 °C, 92 °C). Cette valeur doit correspondre exactement à la préconisation constructeur ; un thermostat à 82 °C sur un moteur préconisant 92 °C maintient le moteur trop froid en permanence.</li>
<li><strong>Référence moteur et code motorisation</strong> — Renseignez le code moteur complet (ex. N47D20, K9K, DV6) et non seulement la cylindrée : deux moteurs de 1,6 L de la même marque peuvent utiliser des thermostats de diamètres différents.</li>
<li><strong>Diamètre de la cloche et type de joint</strong> — Le logement du thermostat dans la culasse ou le boîtier de sortie d'eau a un diamètre précis (57 mm, 61 mm, 68 mm sont les plus répandus). Vérifiez si le joint torique est fourni avec la pièce ou s'il doit être commandé séparément.</li>
<li><strong>Version avec ou sans sonde de température intégrée</strong> — Certains thermostats modernes intègrent une sonde NTC directement dans la cloche. Remplacer cette version par un thermostat sans sonde laisse un emplacement vide dans le circuit électronique et déclenche un code défaut P0118 ou P0128.</li>
<li><strong>Thermostat à commande électrique (e-thermostat)</strong> — Sur les motorisations récentes (post-2010, particulièrement BMW, Volkswagen, PSA), le thermostat est commandé par le calculateur moteur. Ces versions ne sont pas interchangeables avec les thermostats mécaniques traditionnels.</li>
<li><strong>Matériau du boîtier et résistance chimique</strong> — Les boîtiers en aluminium sont plus durables mais plus chers ; les versions plastique (polyamide) suffisent pour la plupart des applications. Vérifiez la compatibilité avec le liquide de refroidissement utilisé (G11, G12, G13) car certains antigels attaquent les joints d'origine.</li>
</ul>$pd_txt$),
    ('268', '316', 'S4_DEPOSE', 'cb5ef4b14ea3ed9a73f21a7e5430d6c4', '42fa3d5899e4b97207159728a0a6b67f',
     'Dépose du thermostat — étapes',
     $pd_txt$<p><strong>Outillage nécessaire :</strong> tournevis, pince de serrage, bac de récupération, clé à douille. Moteur froid obligatoire.</p>
<ol>
<li>Arrêter le moteur et attendre le refroidissement complet (minimum 2 heures après utilisation).</li>
<li>Débrancher la batterie (borne négative en premier) pour éviter tout démarrage accidentel.</li>
<li>Ouvrir le bouchon du vase d'expansion lentement pour dépressuriser le circuit.</li>
<li>Positionner le bac de récupération sous le véhicule côté radiateur. Déconnecter la durite inférieure du radiateur et vidanger le liquide de refroidissement dans le bac.</li>
<li>Reconnecter la durite inférieure après vidange pour limiter les projections lors de la dépose du thermostat.</li>
<li>Localiser le boîtier thermostat sur le moteur (généralement sur la culasse ou en sortie de pompe à eau — consulter la documentation constructeur selon le moteur).</li>
<li>Déconnecter le ou les connecteurs électriques présents sur le boîtier (capteur de température, e-thermostat).</li>
<li>Déconnecter les durites raccordées au boîtier thermostat en desserrant les colliers.</li>
<li>Dévisser les vis ou boulons de fixation du boîtier thermostat (généralement 2 à 3 vis).</li>
<li>Extraire le boîtier thermostat. Récupérer le thermostat et son joint. Inspecter l'état du logement dans la culasse.</li>
</ol>$pd_txt$),
    ('269', '316', 'S4_REPOSE', '83fbdd98df866c1b0352b3c3897d619b', '80a83696376e8e039196ed913c0872d0',
     'Repose et remontage : thermostat',
     $pd_txt$<p>Le remontage du thermostat impose le respect de deux contraintes techniques absolues : le sens d'orientation du pointeau (vers le moteur, jamais vers le radiateur) et l'utilisation d'un joint de boîtier neuf. Un thermostat monté à l'envers reste bloqué en position ouverte et produit exactement les mêmes symptômes qu'un thermostat défaillant. La purge complète du circuit clôt systématiquement l'intervention.</p>
<ol>
  <li>Vérifiez que le <b>thermostat</b> neuf est identique à celui démonté : température d'ouverture (gravée sur le pointeau, typiquement 82 °C, 87 °C ou 92 °C selon le moteur), diamètre du boîtier, présence d'un by-pass.</li>
  <li>Remplacez le <b>joint de boîtier</b> systématiquement — ne jamais réutiliser l'ancien joint même en apparence intact : un joint thermostat coûte moins d'un euro et une fuite sous pression peut noyer le compartiment moteur.</li>
  <li>Nettoyez les surfaces d'appui du boîtier et du bloc moteur à la lame de rasoir ou au papier abrasif fin pour éliminer tout résidu du joint ancien, puis essuyez avec un chiffon propre et sec.</li>
  <li>Positionnez le nouveau <b>thermostat</b> avec le pointeau thermosensible orienté vers le moteur (côté chaud) — vérifiez la direction indiquée sur le boîtier ou dans la documentation constructeur si le sens n'est pas évident.</li>
  <li>Posez le joint neuf sur le boîtier thermostat ou dans la gorge du bloc, en vérifiant qu'il est bien centré sans être tordu ni plié.</li>
  <li>Remontez le boîtier thermostat et serrez les vis de fixation progressivement en croix au couple prescrit (typiquement 8 à 12 N·m) pour ne pas déformer le boîtier plastique ou aluminium.</li>
  <li>Reconnectez le connecteur électrique du capteur de température ou de l'éventuel thermostat électronique, jusqu'au déclic de verrouillage.</li>
  <li>Remplissez le circuit de refroidissement avec un mélange <b>liquide de refroidissement</b> et eau déminéralisée conforme aux préconisations constructeur, par le vase d'expansion.</li>
  <li>Purgez le circuit en faisant tourner le moteur à froid avec le bouchon du vase d'expansion entrebâillé — attendez l'ouverture du thermostat (aiguille au milieu de cadran, environ 5 à 8 minutes de chauffe) et maintenez le niveau jusqu'à stabilisation sans bulles.</li>
  <li>Effectuez un contrôle de fonctionnement sur route courte : l'aiguille de température doit se stabiliser en position médiane en moins de 5 minutes, le chauffage doit délivrer de l'air chaud, et aucune fuite ne doit apparaître au boîtier thermostat après refroidissement complet.</li>
</ol>$pd_txt$),
    ('conseil-316-S5-1771438093429', '316', 'S5', '977e997813d46fac0155ad3bd4ddd7a7', 'cd4d8c494a1612e2285655a04f7276ad',
     'Erreurs fréquentes avec le thermostat',
     $pd_txt$<table>
<thead><tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr></thead>
<tbody>
<tr>
  <td>Confondre un thermostat <strong>bloqué ouvert</strong> et un thermostat <strong>bloqué fermé</strong></td>
  <td>Bloqué fermé : surchauffe rapide, destruction du joint de culasse en quelques minutes. Bloqué ouvert : le moteur tourne trop froid, surconsommation et usure des segments accélérée</td>
  <td>Bloqué ouvert : moteur long à chauffer, chauffage habitacle faible, aiguille sous 60 °C après 10 km. Bloqué fermé : aiguille dans le rouge, vapeur sous capot — arrêter immédiatement.</td>
</tr>
<tr>
  <td>Ne pas remplacer le joint de boîtier lors du remplacement du thermostat</td>
  <td>Fuite de liquide de refroidissement sous pression dès la première mise en chauffe</td>
  <td>Le joint de boîtier thermostat est à usage unique. Le remplacer systématiquement — son coût est inférieur à 1 € et évite une deuxième dépose.</td>
</tr>
<tr>
  <td>Oublier de purger le circuit de refroidissement après l'intervention</td>
  <td>Poche d'air bloquant la circulation du liquide, surchauffe moteur malgré le thermostat neuf</td>
  <td>Faire tourner le moteur avec le vase d'expansion ouvert jusqu'à disparition des bulles d'air. Vérifier le niveau après le premier cycle thermique complet.</td>
</tr>
<tr>
  <td>Monter un thermostat avec une température d'ouverture différente de la préconisation constructeur</td>
  <td>Un thermostat à 82 °C sur un moteur prévu pour 92 °C maintient le moteur trop froid en permanence, générant surconsommation et code défaut P0128</td>
  <td>Lire la température d'ouverture gravée sur la cloche du thermostat d'origine et choisir une valeur identique. Les thermostats OES (Wahler, Behr, Gates) indiquent cette valeur clairement.</td>
</tr>
<tr>
  <td>Monter le thermostat à l'envers (pointeau orienté côté radiateur au lieu du côté moteur)</td>
  <td>Le thermostat reste en position ouverte en permanence, le moteur ne monte jamais en température — symptômes identiques à un thermostat bloqué ouvert</td>
  <td>Positionner le pointeau thermosensible orienté vers le moteur (côté chaud). Vérifier dans la documentation constructeur si le sens n'est pas gravé sur le boîtier.</td>
</tr>
<tr>
  <td>Ne pas vérifier si le thermostat intègre une sonde NTC avant de commander un modèle sans sonde</td>
  <td>Remplacement par un thermostat sans sonde laisse un emplacement vide dans le circuit électronique, déclenchement d'un code défaut P0118 ou P0128</td>
  <td>Contrôler le type exact : thermostat avec sonde intégrée ou sans. Sur les motorisations post-2010 (BMW, VW, PSA), le thermostat électronique (e-thermostat) n'est pas interchangeable avec un thermostat mécanique.</td>
</tr>
<tr>
  <td>Choisir un thermostat adaptable sans vérifier le diamètre de la cloche</td>
  <td>Jeu entre le thermostat et son logement, fuite de liquide et fonctionnement thermique non garanti</td>
  <td>Vérifier le diamètre du logement (57, 61 ou 68 mm selon le moteur). Un thermostat légèrement sous-dimensionné fuit immédiatement en pression.</td>
</tr>
</tbody>
</table>$pd_txt$),
    ('conseil-316-S6', '316', 'S6', '5008deccb799dbb56976363059e89fbe', 'd2862f4b4047c47879e40f50dfd8b968',
     'Vérifications après remplacement — Thermostat',
     $pd_txt$<p>Le remplacement du thermostat implique une ouverture du circuit de refroidissement. Les vérifications post-montage sont donc doubles : s'assurer de l'étanchéité du circuit et confirmer que le thermostat neuf s'ouvre et se ferme correctement aux bonnes températures.</p>
<ul>
<li><strong>Purge complète du circuit de refroidissement</strong> : après le remontage, ouvrir le ou les vis de purge présents sur le circuit (généralement sur le radiateur ou la durite haute) et faire tourner le moteur jusqu'à ce que le liquide s'écoule sans bulles d'air. Une poche d'air résiduelle provoque une surchauffe localisée même avec un thermostat neuf.</li>
<li><strong>Vérification du niveau de liquide de refroidissement</strong> : contrôler que le niveau dans le vase d'expansion se situe entre les repères MIN et MAX à froid, puis vérifier à nouveau après la première montée en température. Le volume peut baisser légèrement lors du premier cycle thermique.</li>
<li><strong>Surveillance de l'aiguille de température</strong> : au premier démarrage après remplacement, observer la montée en température du moteur. L'aiguille doit atteindre la zone normale (entre 80°C et 95°C selon le moteur) en 5 à 10 minutes de ralenti, puis se stabiliser. Une aiguille qui reste en dessous de 60°C indique un thermostat bloqué ouvert.</li>
<li><strong>Test d'ouverture du thermostat</strong> : lorsque l'aiguille atteint la température d'ouverture du thermostat (généralement 87°C à 92°C), vérifier que la durite radiateur haute commence à chauffer rapidement au toucher — signe que le liquide circule dans le radiateur principal.</li>
<li><strong>Contrôle de l'absence de fuite</strong> : moteur chaud et circuit en pression, inspecter visuellement le boîtier du thermostat, les colliers de serrage des durites raccordées et le joint de boîtier pour détecter toute trace de liquide de refroidissement suintant.</li>
<li><strong>Vérification de la chauffe habitacle</strong> : mettre le chauffage au maximum — l'air chaud doit arriver dans l'habitacle dans un délai normal (2 à 4 minutes), confirmant que la circulation dans l'échangeur de chauffage est rétablie.</li>
<li><strong>Test sous charge modérée</strong> : effectuer un trajet de 15 à 20 km incluant de la route et de la ville. L'aiguille de température ne doit pas dépasser la zone rouge ni présenter d'oscillations, ce qui signalerait une purge incomplète ou un thermostat défectueux.</li>
</ul>$pd_txt$),
    ('conseil-316-S7-1771438093479', '316', 'S7', 'f068878065aad025c1ae5b4380fb0124', '4692db25b40c680b53ec742573b2f1e2',
     'Pièces à contrôler avec le thermostat',
     $pd_txt$<p>Un thermostat neuf ne suffit pas si le reste du circuit est abîmé. Contrôlez aussi ces pièces.</p>
<ul>
<li><strong><a href="/pieces/pompe-a-eau-1260.html">Pompe à eau</a></strong> : Si son axe a du jeu ou si elle fuit, remplacez-la en même temps que le thermostat.</li>
<li><strong><a href="/pieces/radiateur-de-refroidissement-470.html">Radiateur de refroidissement</a></strong> : Bouché ou fissuré, il refroidit mal, même avec un thermostat neuf.</li>
<li><strong><a href="/pieces/durite-de-refroidissement-475.html">Durites de refroidissement</a></strong> : Remplacez une durite dure ou craquelée : elle peut fuir après le remontage.</li>
<li><strong><a href="/pieces/vase-d-expansion-397.html">Vase d'expansion</a></strong> : Vérifiez qu'il n'est pas fissuré et que son bouchon est bien celui prévu par le constructeur.</li>
<li><strong><a href="/pieces/ventilateur-de-refroidissement-508.html">Ventilateur de refroidissement</a></strong> : Il refroidit le radiateur à l'arrêt et dans les embouteillages. S'il ne démarre pas quand le moteur chauffe, la surchauffe revient.</li>
</ul>
<p><strong>À prévoir aussi :</strong></p>
<ul>
<li>Joint de boîtier de thermostat neuf : ne réutilisez jamais l'ancien</li>
<li>Liquide de refroidissement neuf, du type indiqué par la notice du constructeur</li>
<li>Eau déminéralisée pour le mélange antigel</li>
</ul>$pd_txt$),
    ('conseil-316-S8-1771509185553', '316', 'S8', '652d3f1a73e1623b10c606554ff671d7', '9c02eab113a55da10a2056d71c5d6841',
     'FAQ — Thermostat moteur',
     $pd_txt$<details><summary>Comment savoir si mon thermostat est HS ?</summary><p>Deux modes de défaillance distincts : si le thermostat est bloqué fermé, le moteur surchauffe rapidement (aiguille dans le rouge en moins de 10 min) et la durite radiateur haute reste froide alors que le moteur est chaud — le liquide ne passe pas par le radiateur. Si le thermostat est bloqué ouvert, le moteur ne monte jamais à sa température normale (aiguille sous 60-70 °C), le chauffage habitacle reste froid ou tiède, et la consommation de carburant augmente sensiblement.</p></details>
<details><summary>Thermostat OE, OES ou adaptable : lequel choisir ?</summary><p>Les thermostats OES (Wahler, Behr/Mahle, Gates, Calorstat/Vernet) garantissent une température d'ouverture précise et une plage de tolérance étroite — privilégier ces marques. Les adaptables moins connus peuvent avoir une plage d'ouverture moins fiable. Vérifier que la température d'ouverture gravée correspond exactement à la préconisation constructeur pour le code moteur du véhicule.</p></details>
<details><summary>À quelle fréquence changer le thermostat ?</summary><p>Pas de périodicité kilométrique obligatoire, mais un remplacement préventif est conseillé à 100 000 km ou lors de toute intervention sur le circuit de refroidissement (remplacement de pompe à eau, vidange du liquide). Le coût d'un thermostat est faible par rapport au risque d'une surchauffe moteur provoquée par un thermostat vieillissant.</p></details>
<details><summary>Peut-on changer le thermostat soi-même ?</summary><p>Oui, sur la plupart des véhicules l'opération est accessible : vidange partielle du circuit, dépose du boîtier, remplacement du joint, remontage et purge. Compter 30 minutes à 2 heures selon l'accessibilité du boîtier sur le moteur. La purge du circuit est obligatoire après le remplacement pour éliminer les bulles d'air — négliger cette étape peut provoquer une surchauffe malgré un thermostat neuf.</p></details>
<details><summary>Quelle erreur éviter avec le thermostat ?</summary><p>Les trois erreurs les plus fréquentes : 1) Ne pas remplacer le joint de boîtier — un joint réutilisé fuit systématiquement sous pression. 2) Monter le thermostat à l'envers (pointeau orienté vers le radiateur) — le thermostat reste en position ouverte et les symptômes reproduisent ceux d'un thermostat bloqué ouvert. 3) Ne pas purger le circuit après remontage — une bulle d'air résiduelle bloque la circulation et le moteur surchauffe malgré le thermostat neuf.</p></details>
<details><summary>Le thermostat électronique (e-thermostat) se remplace-t-il comme un thermostat classique ?</summary><p>Non. Les e-thermostats (présents notamment sur BMW, VW/Audi, certains PSA post-2010) sont commandés par le calculateur moteur. Leur remplacement exige un effacement des codes défaut après la pose (P0118, P0128) et parfois une procédure d'initialisation. La procédure de dépose est similaire mais la reconnexion du connecteur électrique est critique — un connecteur mal clipsé provoque des intermittences à chaud. Consulter la documentation constructeur.</p></details>$pd_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM pd_thermostat_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM pd_thermostat_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PD thermostat_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PD thermostat_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM pd_thermostat_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM pd_thermostat_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PD thermostat_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM pd_thermostat_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PD thermostat_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM pd_thermostat_r3_retour)) THEN
    RAISE EXCEPTION 'mandat PD thermostat_r3_retour : une autre colonne a changé';
  END IF;
END
$pd_thermostat_r3_retour$;
