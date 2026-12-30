-- =============================================================================
-- Retour de 20261227_seo_r3_joint_de_collecteur_texte_corrige_mandat_pf.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $pf_joint_collecteur_r3_retour$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE pf_joint_collecteur_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO pf_joint_collecteur_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('59', '40', 'S1', '1fce7c6a9cb894c1f44540a05c0c287e', '93984346c3f3292b539d098800146978',
     'Rôle d''un joint de collecteur :',
     $pf_txt$<b>Le rôle du&nbsp;joint de collecteur </b>est d'établir l'étanchéité entre le moteur et <b>le collecteur d'admission ou d'échappement</b>.<br>- <b>Joint de collecteur d'admission</b>&nbsp;: il empêche la pénétration ou la fuite de l'air dans le moteur lors de la combustion. Une prise d'air altère la qualité de combustion.<br>- <b>Joint de collecteur d'échappement</b>&nbsp;: il empêche la fuite des gaz d'échappement qui vont être recueillis dans le collecteur et canaliser ensuite vers la <b>ligne d'échappement</b>.<br><b>Le joint de collecteur</b> doit posséder 3 qualités&nbsp;:<br>- Le joint doit bien tenir la température&nbsp;dans ce cas il est constitué de matériaux qui résistent à la température des gaz d'échappement.<br>- Le joint doit bien tenir la pression&nbsp;parce qu'à la sortie des chambres de combustion la pression des gaz est entre 2et 3 bars, associée à la température et à la vitesse de sortie des gaz cela est très agressive pour le joint.<br>- Le joint doit être bien étanche pour assurer l'étanchéité du collecteur d'admission et du collecteur d'échappement #LinkGamme_1543#.<br>Il existe 2 types de <b>joint de collecteur</b> :<br>- Joint&nbsp; mono-pièce&nbsp;: un seul joint commun, inséré entre la culasse et le collecteur.<br>- Jeu de joints&nbsp;: chaque cylindre est équipé d'un joint indépendant.<br><br><a href="/reference-auto/joint-de-collecteur">En savoir plus : joint de collecteur — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-joint-de-collecteur">Bruit Joint de collecteur : causes et diagnostic</a></p>$pf_txt$),
    ('61', '40', 'S2', 'fe803f4ffe93302eced0a49aa6e90d8b', '5d8c0fa7817d09cd9cc18ec4d8b8cc3e',
     'Symptômes et pannes d''un joint de collecteur :',
     $pf_txt$<b>Un joint de collecteur défaillant </b>présente plusieurs symptômes&nbsp;:<br>- Odeur des gaz d'échappement dans l'habitacle.<br>- Surconsommation du carburant.<br>- Trace de suie côté collecteur d'échappement #LinkGamme_1543#.<br>- Bruit d'échappement lors de l'accélération.<br><b>Un joint de collecteur défectueux</b> et qu'il n'est pas remplacé à temps ne va plus assurer l'étanchéité entre la culasse et le collecteur ce qui peut causer plusieurs problèmes&nbsp;:<br>- Usure de la culasse.<br>- Usure des pistons.<br><br><a href="/diagnostic-auto/bruit-joint-de-collecteur">Diagnostic complet : identifier une panne de joint de collecteur</a>$pf_txt$),
    ('conseil-40-S3-1771439218850', '40', 'S3', 'a88cb13f8b7572e27780a1aad15c91fd', '13e65d9ecc77c73063f6e61bf6b7baea',
     'Comment bien choisir — Joint de collecteur',
     $pf_txt$<p>Le joint de collecteur assure l'étanchéité entre le collecteur d'admission ou d'échappement et la culasse du moteur. Une défaillance de ce joint génère des fuites de gaz brûlés pouvant perturber le mélange air-carburant, altérer les mesures de la sonde lambda et provoquer une surconsommation significative. Sur le collecteur d'échappement, les gaz chauds qui s'échappent peuvent endommagent les câbles et durites environnants. Le choix du joint adapté est critique pour l'étanchéité durable et la performance moteur.</p>
<ul>
<li><strong>Collecteur d'admission vs collecteur d'échappement</strong> — Ces deux types de joints n'ont pas les mêmes contraintes thermiques. Un joint de collecteur d'admission opère entre 40 et 80 °C, souvent en matériau composite papier-métal. Un joint de collecteur d'échappement supporte des températures de 600 à 900 °C et doit être en acier inoxydable multicouche (MLS) ou graphite expansé.</li>
<li><strong>Nombre de cylindres et configuration</strong> — Un moteur 4 cylindres en ligne utilise un joint de collecteur unitaire couvrant les 4 ports. Un V6 ou V8 dispose de deux collecteurs latéraux avec leurs joints propres. Identifier précisément la configuration avant de commander.</li>
<li><strong>Matériau : graphite, acier MLS ou composite</strong> — Le graphite expansé offre une excellente résistance aux chocs thermiques et se déforme pour compenser les irrégularités de surface. L'acier MLS (Multi-Layer Steel) est plus rigide et adapté aux moteurs turbocompressés où les pressions de gaz sont élevées.</li>
<li><strong>Épaisseur et portée du joint</strong> — L'épaisseur du joint conditionne la hauteur de serrage entre collecteur et culasse. Un joint trop fin sous-comprimé laisse passer les gaz ; un joint trop épais crée des contraintes mécaniques sur les goujons de fixation. Vérifier l'épaisseur nominale dans la documentation constructeur.</li>
<li><strong>Compatibilité avec les goujons existants</strong> — Les goujons de fixation du collecteur doivent être en bon état (filetage propre, pas de corrosion). Si les goujons sont cassés ou détériorés, les remplacer avant de monter le nouveau joint, sinon le serrage sera inégal et le joint percera rapidement.</li>
<li><strong>Version turbo ou atmosphérique</strong> — Sur les moteurs turbocompressés, le collecteur d'échappement est souvent intégré à la culasse de turbo. Le joint correspondant doit être conçu pour supporter la pression des gaz en amont du turbo (jusqu'à 2 bar en pic). Ne pas monter un joint atmosphérique sur une application turbo.</li>
<li><strong>Marque, modèle, année et code moteur</strong> — Le code moteur (visible sur le bloc moteur, une étiquette ou une plaque) est déterminant pour sélectionner le bon joint : un même véhicule peut avoir reçu plusieurs versions de culasse au fil des années de production.</li>
</ul>$pf_txt$),
    ('62', '40', 'S4_DEPOSE', '57e3f0eef734e946f50dadb1297fd767', '9f055ea4e1c38b348d24b9d32b3cbe4f',
     'Démontage d''un joint collecteur :',
     $pf_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/joint-de-collecteur">fiche technique Joint de collecteur</a> pour connaître les spécifications.</p>
- Arrêtez le moteur et le laissé refroidir.<br>- <b>Débranchez la batterie</b>.<br>- Localisez le collecteur que vous allez lui démonté son joint.<br><br>Note : pour cette opération il faut se référé à la revue technique de votre voiture pour savoir les démarches des opérations. Parce qu'il y'aura plusieurs composants qu'il faut démontez : <b><a href="https://www.automecanik.com/pieces/filtre-a-air-8.html">filtre à air #LinkGamme_8#</a></b>, <b><a href="https://www.automecanik.com/pieces/debitmetre-d-air-3927.html">débitmètre d'air #LinkGamme_3927#</a></b>...&nbsp;<br><br>- Desserrez les fixations du collecteur à démonter.<br>- Démontez le <b>collecteur d'admission</b> ou le <b>collecteur d'échappement #LinkGamme_1543#</b>.<br>- <b>Retirez le joint du collecteur</b>.$pf_txt$),
    ('63', '40', 'S4_REPOSE', 'de7ecf0ab2550e79b3f3c6219dfaee49', '9e4edabdc7fec4a9e7756f65dd89449c',
     'Repose et remontage : joint de collecteur',
     $pf_txt$<p>La repose du joint de collecteur d'admission ou d'échappement requiert un nettoyage minutieux des plans de joint et le respect strict des couples de serrage. Sur un collecteur d'échappement, les goujons grippés sont le piège numéro un : ils doivent être traités avant toute tentative de serrage pour éviter leur casse dans la culasse.</p>
<ol>
<li>Vérifiez que le <b>joint de collecteur neuf</b> correspond exactement à la position (admission ou échappement), au nombre de cylindres et à la disposition des orifices du joint d'origine. Un joint d'admission ne s'utilise jamais sur l'échappement — les matériaux ne résistent pas aux températures.</li>
<li>Nettoyez soigneusement le <b>plan de joint côté culasse</b> avec un grattoir plastique et un chiffon imbibé de décapant joints. Éliminez toute trace de calamine, de résidu de l'ancien joint et d'huile. Terminez par un passage à l'air comprimé pour ne pas laisser de débris dans les conduits.</li>
<li>Nettoyez de même le <b>plan de joint du collecteur</b> lui-même. Contrôlez la planéité avec une règle rectifiée : une déformation supérieure à 0,3 mm impose le surfaçage du collecteur pour garantir l'étanchéité.</li>
<li>Sur collecteur d'échappement, appliquez un <b>dégrippant pénétrant</b> sur les filets des goujons et laissez agir 15 à 30 minutes. Si un goujon présente de la corrosion profonde, chauffez-le légèrement à la lampe à souder avant de visser l'écrou — la dilatation facilite le dévissage et évite la casse.</li>
<li>Positionnez le <b>joint de collecteur</b> côté culasse en alignant tous les orifices sur leurs guides. Sur les joints multi-couches, respectez impérativement le sens indiqué par la flèche gravée ou le marquage "TOP" ou "HAUT".</li>
<li>Présentez le <b>collecteur</b> en engageant simultanément tous les goujons dans leurs écrous pour ne pas déplacer le joint. Ne serrez aucun écrou avant que tous soient engagés à la main.</li>
<li>Serrez les <b>écrous ou vis du collecteur</b> en commençant par les points centraux puis en progressant vers les extrémités, en deux passes : une première passe à la moitié du couple final, puis une deuxième au couple prescrit par la revue technique (généralement 20-25 N·m à l'admission, 25-35 N·m à l'échappement).</li>
<li>Remontez les <b>pièces périphériques</b> déposées lors de l'accès : durites d'admission, brides de raccordement turbo ou catalyseur, support moteur, protections thermiques. Vérifiez que les durites sont bien orientées et que les colliers sont positionnés à 15 mm minimum du bord des embouts.</li>
<li>Rebranchez la <b>batterie</b>, démarrez le moteur à froid et laissez-le monter progressivement en température. Écoutez attentivement les sifflements ou bruits de souffle qui trahiraient une fuite de gaz autour du nouveau joint.</li>
<li>Contrôlez le <b>serrage après le premier cycle thermique</b> (moteur refroidi après fonctionnement) : un joint d'échappement se tasse légèrement à la première chauffe et peut nécessiter un appoint de serrage de 2 à 3 N·m pour maintenir l'étanchéité durable. Vérifiez également l'absence de voyant moteur (code P0420 ou déséquilibre de mélange).</li>
</ol>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/joint-de-collecteur">fiche technique Joint de collecteur</a>.</p>$pf_txt$),
    ('conseil-40-S5-1771439218903', '40', 'S5', '8ef92f8a1921bc20bb83b80859048fda', '4c31289b76da0283a1274c2776bbd45f',
     'Erreurs à éviter avec les joint de collecteur :',
     $pf_txt$<b>Erreurs fréquentes avec le joint de collecteur :</b><br><br>- ❌ <b>Réutiliser l'ancien joint</b> — un joint de collecteur est à usage unique. Même s'il semble intact, la compression a déformé la matière. Toujours monter un joint neuf.<br>- ❌ <b>Ne pas surfacer le plan de joint</b> — des résidus d'ancien joint ou des rayures sur la culasse empêchent l'étanchéité. Gratter au racloir plastique (jamais métallique sur l'alu).<br>- ❌ <b>Serrer trop fort</b> — le joint de collecteur se serre en étoile, au couple constructeur (généralement 20-25 Nm). Un serrage excessif déforme le collecteur.<br>- ❌ <b>Confondre collecteur admission et échappement</b> — les joints sont différents (matière, épaisseur, forme). Vérifier le côté du moteur.<br>- ❌ <b>Ignorer les goujons grippés</b> — sur les collecteurs d'échappement, les goujons rouillent et cassent. Appliquer du dégrippant 24h avant et chauffer si nécessaire.<br>- ❌ <b>Oublier de vérifier le collecteur lui-même</b> — un collecteur voilé ou fissuré fuira même avec un joint neuf. Contrôler la planéité à la règle.$pf_txt$),
    ('conseil-40-S6', '40', 'S6', '58dfb17e0826f8d9e05d5bcaf871896f', 'd82cc86f4d49be0742fdd34cd6a5e53c',
     'Vérifications après remplacement — Joint de collecteur',
     $pf_txt$<p>Le joint de collecteur (admission ou échappement) assure l'étanchéité entre le collecteur et la culasse. Un joint mal posé provoque des fuites de gaz d'échappement chauds, altère la mesure du mélange air/carburant par la sonde lambda et peut déclencher un voyant moteur. Les contrôles suivants doivent être effectués dès la remise en route.</p>
<ul>
<li><strong>Contrôle du couple de serrage des écrous du collecteur :</strong> serrer les écrous du collecteur d'échappement en croix, progressivement, au couple constructeur (généralement 15 à 25 N·m selon le diamètre des goujons). Les goujons d'échappement travaillent à haute température et nécessitent un serrage rigoureux pour éviter tout relâchement thermique.</li>
<li><strong>Vérification de l'état des goujons et des écrous :</strong> à l'issue du montage, s'assurer qu'aucun goujon n'est filetté, allongé ou cassé. Un goujon endommagé ne peut pas exercer la force de serrage nécessaire — le remplacer avant de valider le montage.</li>
<li><strong>Premier démarrage à froid — écoute des fuites de gaz :</strong> démarrer le moteur froid et approcher l'oreille (prudemment, sans contact) de la zone collecteur. Tout sifflement ou souffle rythmé au régime moteur indique une fuite de gaz entre collecteur et culasse. Arrêter et resserrer.</li>
<li><strong>Contrôle du bruit de claquement à froid :</strong> écouter spécifiquement le bruit de claquement qui apparaît à froid et disparaît à chaud, caractéristique d'un joint de collecteur qui fuit. Si ce bruit a disparu après remplacement, le joint est correctement posé.</li>
<li><strong>Resserrage après la première montée en température :</strong> après 15 minutes de fonctionnement et refroidissement complet, resserrer les écrous du collecteur au couple constructeur. La dilatation thermique lors du premier chauffage peut légèrement détendre certains écrous.</li>
<li><strong>Contrôle de l'absence de suie :</strong> après 30 minutes de fonctionnement, inspecter visuellement les bords du joint et la face du collecteur. L'absence totale de trace de suie noire confirme l'étanchéité. Des traces noires fraîches localisées indiquent un point de fuite résiduel.</li>
<li><strong>Contrôle du voyant moteur :</strong> après 50 km de conduite incluant des phases à régime variable, vérifier l'absence de voyant moteur. Une fuite de gaz d'échappement perturbe la sonde lambda et génère un code défaut P0420 ou P0171/P0174 (mélange pauvre) — brancher un OBD2 si le voyant s'allume.</li>
</ul>$pf_txt$),
    ('conseil-40-S7-1771439218967', '40', 'S7', '0907c451ed6ae70786854a72e6e2f372', '16119598534c938843ab8cef47f6fd34',
     'Pièces à contrôler et à remplacer avec les joint de collecteur :',
     $pf_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un joint de collecteur ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le joint de collecteur compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon joint de collecteur est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un joint de collecteur défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/bagues-d-etancheite-moteur">bagues d'étanchéité moteur</a></b><br>- <b><a href="/pieces/joint-de-cache-culbuteurs">joint de cache culbuteurs #LinkGamme_321#</a></b><br>- <b><a href="/pieces/joint-de-culasse">joint de culasse #LinkGamme_318#</a></b><br>- <b><a href="/pieces/soupape-d-admission">soupape d'admission</a></b><br>- <b><a href="/pieces/soupape-d-echappement">soupape d'échappement</a></b><br>- <b><a href="/pieces/vis-de-culasse">vis de culasse</a></b>$pf_txt$),
    ('conseil-40-S8-1771439219009', '40', 'S8', '2c3bb0ae6115d12f20aa084a8c7b34d7', 'febb61ec9b4f583fe2026647f4045842',
     'Questions fréquentes sur les joint de collecteur :',
     $pf_txt$<details><summary><b>Joint de collecteur admission ou échappement — quelle différence ?</b></summary><p>Le joint d'admission est en papier, caoutchouc ou composite (résistant aux hydrocarbures). Le joint d'échappement est en métal ou amiante-métal (résistant aux hautes températures, 600°C+). Ils ne sont pas interchangeables.</p></details>
<details><summary><b>Comment savoir si mon joint de collecteur fuit ?</b></summary><p>Échappement : sifflement ou souffle audible près du moteur, suie noire autour du joint, bruit de claquement à froid qui disparaît à chaud. Admission : ralenti instable, voyant moteur allumé (prise d'air), surconsommation.</p></details>
<details><summary><b>Peut-on changer un joint de collecteur soi-même ?</b></summary><p>Oui pour le collecteur d'admission (accès facile, boulons). Le collecteur d'échappement est plus difficile : goujons grippés, espace réduit, risque de casse. Prévoir du dégrippant et un extracteur de goujon.</p></details>
<details><summary><b>Quel est le prix d'un joint de collecteur ?</b></summary><p>Le joint seul coûte 5 à 40 €. La main-d'œuvre varie : 1h pour l'admission, 2-4h pour l'échappement (goujons, accessibilité). Budget total : 80-400 € selon la complexité.</p></details>
<details><summary><b>Faut-il changer les goujons en même temps que le joint ?</b></summary><p>Si les goujons sont rouillés, corrodés ou déformés : oui. Les goujons d'échappement sont les plus exposés. Prévoir un jeu de goujons neufs + écrous cuivrés pour éviter le grippage futur.</p></details>$pf_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM pf_joint_collecteur_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM pf_joint_collecteur_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PF joint_collecteur_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM pf_joint_collecteur_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM pf_joint_collecteur_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM pf_joint_collecteur_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM pf_joint_collecteur_r3_retour)) THEN
    RAISE EXCEPTION 'mandat PF joint_collecteur_r3_retour : une autre colonne a changé';
  END IF;
END
$pf_joint_collecteur_r3_retour$;
