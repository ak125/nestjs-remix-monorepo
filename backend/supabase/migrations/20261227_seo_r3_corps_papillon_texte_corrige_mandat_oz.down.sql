-- =============================================================================
-- Retour de 20261227_seo_r3_corps_papillon_texte_corrige_mandat_oz.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_corps_papillon_r3_retour$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_corps_papillon_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_corps_papillon_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('133', '158', 'S1', '71b6f949fc2506294246320ace6c9acc', '4c4e9bc94bd58e0b633f6f9dc7e0351f',
     'Avant de commencer',
     $oz_txt$Le <b>corps papillon</b> est installé entre le&nbsp;<b><a href="/pieces/filtre-a-air-8.html">filtre à air #LinkGamme_8#</a></b>&nbsp;et le <b>collecteur d'admission du moteur</b>, son objectif est de réguler le flux d'air qui va rentrer dans le moteur à travers un clapet d'air mobile pour obtenir un rapport air-carburant optimal pour la combustion du carburant. Le principe de fonctionnement est celui d'un volet pivotant qui s'ouvre (plus ou moins) pour laisser passer l'air. Selon l'équipement du moteur un <b>corps papillon</b> peut être relié mécaniquement à la pédale d'accélérateur via un simple câble ou piloté par un mécanisme électrique qu'est contrôlé par le <b>calculateur d'injection</b>, il utilise des capteurs de position de la pédale d'accélérateur pour faire fonctionner le <b>boîtier papillon</b>.<br><br><a href="/reference-auto/corps-papillon">En savoir plus : boîtier papillon — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-corps-papillon">Bruit Boîtier papillon : causes et diagnostic</a></p>$oz_txt$),
    ('135', '158', 'S2', '0698745dc3d763a0bb9daf592d89233f', '2de54c69c3aac13fe29a3a00b501ade6',
     'Symptômes et pannes d''un corps papillon :',
     $oz_txt$Un <b>corps papillon défectueux</b> présente plusieurs symptômes&nbsp;:<br>- Surconsommation du carburant.<br>- Allumage du témoin de gestion moteur sur le tableau de bord.<br>- Des secousses ressenties lors de l'accélération.<br>- Perte de puissance lors de l'accélération.<br>- Calage du moteur.<br>Un <b>corps papillon HS</b> et qu'il n'est pas changé à temps peut endommager plusieurs autres pièces&nbsp;:<br>- <b><a href="/pieces/injecteur #LinkGamme_3902#-3902.html">Usure des injecteurs</a></b>.<br>- <b><a href="/pieces/vanne-egr-1145.html">Usure de la vanne EGR #LinkGamme_1145#</a></b>.<br>- <b><a href="/pieces/fap-1256.html">Usure du FAP</a></b>.<br>- <b><a href="/pieces/catalyseur-429.html">Usure du catalyseur</a></b>.&nbsp;<br><br><a href="/diagnostic-auto/bruit-corps-papillon">Diagnostic complet : identifier une panne de boîtier papillon</a>

<br><br><b>Symptômes détaillés et vérifications</b><br>
Un <b>boîtier papillon encrassé ou défaillant</b> (parfois appelé <em>corps papillon HS</em>) peut se manifester de plusieurs façons. Voici les signaux à surveiller, du plus discret au plus bloquant&nbsp;:<br>
<ul>
<li><b>Ralenti instable ou irrégulier&nbsp;:</b> le régime moteur oscille au point mort, peut indiquer un volet de dosage encrassé ou une valve de ralenti défectueuse.</li>
<li><b>Accélérations saccadées&nbsp;:</b> des à-coups répétés à l'accélération sont souvent liés à un capteur de position papillon (TPS) hors tolérance ou à une prise d'air parasite sur le conduit d'admission.</li>
<li><b>Calage moteur au démarrage ou au ralenti&nbsp;:</b> symptôme plus sévère indiquant un défaut de dosage air/carburant — à traiter en priorité.</li>
<li><b>Sifflement au niveau de l'admission&nbsp;:</b> peut indiquer une fuite d'air en amont ou en aval du boîtier papillon, souvent lié à un joint d'étanchéité usé.</li>
<li><b>Odeur d'essence prononcée&nbsp;:</b> un mélange trop riche consécutif à une information erronée du capteur TPS peut générer ce symptôme.</li>
<li><b>Kilométrage élevé sans nettoyage&nbsp;:</b> au-delà de 100&nbsp;000 km, un encrassement progressif du volet est probable même sans symptôme apparent.</li>
</ul>
<br><b>Hypothèses à explorer</b><br>
Ces symptômes peuvent indiquer&nbsp;: un encrassement du volet papillon, une usure du capteur TPS, un défaut de la valve de ralenti, ou une prise d'air sur le circuit d'admission. Un diagnostic électronique permet de confirmer l'origine exacte.<br>
<br><b>Vérifications non-invasives (à faire soi-même)</b><br>
<ul>
<li>Observer le compte-tours au ralenti&nbsp;: une oscillation régulière entre 600 et 1&nbsp;000 tr/min est un indicateur fiable d'un problème de corps papillon.</li>
<li>Vérifier la présence d'un voyant moteur (codes P0120–P0124 typiquement associés au capteur TPS).</li>
<li>Écouter le conduit d'admission moteur tournant&nbsp;: un sifflement ou un chuintement trahit une fuite d'air.</li>
<li>Observer la couleur des fumées d'échappement&nbsp;: une fumée noire soutenue peut confirmer un mélange trop riche.</li>
<li>Inspecter visuellement le boîtier papillon après dépose du conduit d'air&nbsp;: un dépôt noir épais sur les parois est le signe d'un encrassement à traiter.</li>
</ul>
<br>Pour un diagnostic personnalisé adapté à votre véhicule, utilisez notre <a href="/diagnostic-auto">outil de diagnostic gratuit</a>.$oz_txt$),
    ('conseil-158-S3-1771439207334', '158', 'S3', 'dc2eafad185f92a6c484a114d3195001', 'cda6a5adae6f440d03e879d00e69ca1a',
     'Comment bien choisir — Boîtier papillon',
     $oz_txt$<p>Le boîtier papillon (ou corps papillon) régule la quantité d'air admise dans le moteur en modulant l'ouverture d'un volet en fonction de la position de la pédale d'accélérateur. Sur les moteurs modernes, ce volet est commandé électroniquement par un motoréducteur intégré au corps papillon, piloté par le calculateur moteur (contrôle-moteur). Un boîtier inadapté — mauvais diamètre d'alésage, motoréducteur incompatible, ou capteur de position (TPS) non conforme — génère des codes défaut et des à-coups non corrigeables par recalibration. Voici les critères déterminants avant toute commande.</p>
<ul>
<li><strong>Diamètre d'alésage du volet papillon</strong> — Ce diamètre (exprimé en mm, courant entre 50 et 82 mm selon la cylindrée moteur) conditionne le débit d'air maximal admissible. Un boîtier avec un alésage de 5 mm de trop génère un mélange trop riche à bas régime et perturbe le ralenti. Vérifier ce diamètre dans la documentation technique ou le mesurer sur la pièce d'origine.</li>
<li><strong>Compatibilité du capteur de position papillon (TPS)</strong> — Le capteur de position transmet l'angle d'ouverture du volet au calculateur. Certains véhicules utilisent un capteur potentiométrique (signal analogique 0–5 V), d'autres un capteur Hall (signal numérique). Un boîtier avec un TPS de technologie différente sera refusé par le calculateur et génèrera un code P0120 ou similaire.</li>
<li><strong>Référence du motoréducteur intégré</strong> — Le motoréducteur électrique commande le volet. Sa tension nominale (12 V) et son rapport de réduction doivent correspondre aux paramètres attendus par le calculateur (temps de réponse, couple, angle max). Un motoréducteur trop lent provoque des à-coups à l'accélération ; trop rapide, il dépasse les butées mécaniques et déclenche le mode dégradé.</li>
<li><strong>Configuration des raccords air (entrée, sortie, by-pass)</strong> — Comparer le nombre et le positionnement des raccords de vide sur le boîtier (recyclage vapeurs d'huile, servos de ralenti, by-pass de ralenti). Un raccord obturé ou mal connecté introduit une fuite d'air non mesurée par le débitmètre, ce qui dérègle le mélange air-carburant.</li>
<li><strong>Procédure de recalibration obligatoire après montage</strong> — Tout boîtier papillon électronique neuf nécessite une procédure d'initialisation à l'outil de diagnostic (apprentissage position neutre, butées ouvert/fermé). Sans cette étape, le calculateur conserve les valeurs de l'ancien boîtier et le ralenti reste instable. Vérifier que votre atelier ou outillage permet cette procédure.</li>
<li><strong>Nettoyage ou remplacement : savoir distinguer</strong> — Sur certains moteurs, le corps papillon encrassé de dépôts de carbone peut être nettoyé avec un produit dégraissant spécifique (sans démonter le capteur TPS pour éviter le déréglage). Le remplacement complet s'impose en cas de volet grippé, de TPS hors-plage, ou de motoréducteur défaillant détecté à l'oscilloscope.</li>
</ul>$oz_txt$),
    ('136', '158', 'S4_DEPOSE', '39b8acb5dbfbb4362f061a65dc46f819', 'b498800b223572df734fb67e56354fed',
     'Démontage d''un corps papillon :',
     $oz_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/corps-papillon">fiche technique Corps papillon</a> pour connaître les spécifications.</p>
- <b>>Débranchez la batterie</b>.<br>- <b><a href="/pieces/filtre-a-air-8.html">Démontez le filtre à air #LinkGamme_8#</a></b> si nécessaire pour faciliter l'accès au corps papillon.<br>- Localisez l'emplacement du <b>corps papillon</b>.<br>- Desserrez les vis de fixations du <b>corps papillon</b>.<br>- Débranchez le connecteur du <b>corps papillon</b>.<br>- Démontez le <b>corps papillon</b>.$oz_txt$),
    ('137', '158', 'S4_REPOSE', '85cfa9ee387e63b585bb03b604a7eb94', '26386a53f4c5e3845dc407e3e0cdba78',
     'Repose et remontage : corps papillon (boîtier papillon)',
     $oz_txt$<p>Le remontage du boîtier papillon requiert une attention particulière sur les modèles à commande électronique (drive-by-wire) : toute modification de la position de repos du volet papillon nécessite une procédure de réadaptation par valise de diagnostic. Sans cette procédure, le calculateur applique une cartographie incorrecte qui provoque un ralenti instable ou des à-coups à l'accélération.</p>
<ol>
  <li>Vérifiez que le <b>corps papillon neuf</b> est identique à celui démonté : diamètre d'alésage, position du capteur de position (TPS intégré ou séparé), type de connecteur. Sur les boîtiers motorisés, la résistance électrique du moteur doit correspondre aux valeurs d'origine.</li>
  <li>Remplacez le <b>filtre à air</b> si son état le justifie. Un filtre encrassé augmente la dépression dans le conduit et accélère l'encrassement du volet papillon neuf, en particulier sur les trajets urbains courts.</li>
  <li>Contrôlez l'état des <b>injecteurs</b> (encrassement des bouts) si le moteur présentait un ralenti instable prononcé avant la dépose. Un injecteur qui goutte contamine le nouveau boîtier par les retours de carburant vapeur.</li>
  <li>Nettoyez soigneusement la face de joint du collecteur d'admission où vient s'appuyer le boîtier papillon. Éliminez les résidus de l'ancien joint avec un grattoir plastique sans rayer l'aluminium.</li>
  <li>Posez un <b>joint de corps papillon neuf</b> (fourni avec la pièce ou commandé séparément). N'utilisez pas de pâte à joint silicone en remplacement : elle s'infiltre dans le conduit d'air et obstrue le capteur MAF.</li>
  <li>Remontez le <b>corps papillon neuf</b> sur le collecteur. Engagez les vis à la main sans forcer. Serrez les vis de fixation au couple prescrit (généralement 8 à 12 N·m) en croix pour un appui uniforme sur le joint.</li>
  <li>Reconnectez le connecteur du <b>corps papillon</b>. Le clip de verrouillage doit s'enclencher distinctement. Reconnectez également le tuyau de recirculation de vapeurs d'essence (reniflard) s'il était débranché.</li>
  <li>Remontez le <b>boîtier de filtre à air</b> et les conduits d'admission dans l'ordre inverse de la dépose. Vérifiez l'étanchéité de tous les raccords et colliers — tout faux air fausse la mesure du débitmètre.</li>
  <li><b>Rebranchez la batterie</b>. Démarrez le moteur sans accélérer et laissez-le tourner 5 minutes au ralenti. Vérifiez la stabilité du ralenti (doit être stable entre 700 et 850 tr/min selon moteur). Si le ralenti est instable, effectuez la procédure de réadaptation du papillon avec une valise de diagnostic (apprentissage position zéro, plage d'ouverture, inactivité électrique 15 minutes puis démarrage progressif selon constructeur).</li>
</ol>$oz_txt$),
    ('conseil-158-S5-1771439207388', '158', 'S5', '5422defda5a6c4384c84f6d05c02476e', '29922e3fa8305c8b6a10fc4132f54418',
     'Erreurs fréquentes — Corps papillon',
     $oz_txt$<table>
<thead><tr><th>Erreur fréquente</th><th>Risque engendré</th><th>Correctif</th></tr></thead>
<tbody>
<tr>
  <td>Forcer manuellement le volet papillon sur un boîtier motorisé (volet électronique)</td>
  <td>Le motoréducteur interne est fragile. Forcer le volet à la main casse les engrenages internes et génère un code P0120 ou P0121 (capteur TPS hors plage). La pièce est détruite avant même d'être posée</td>
  <td>Ne jamais manipuler le volet papillon à la main sur les boîtiers électroniques. Pour nettoyer, vaporiser le spray nettoyant et laisser agir. Le volet s'ouvre uniquement via le calculateur sous tension</td>
</tr>
<tr>
  <td>Remplacer le boîtier papillon sans réaliser la procédure de recalibration (apprentissage)</td>
  <td>Le calculateur conserve les valeurs de l'ancien boîtier. Le ralenti reste instable, les accélérations sont saccadées. Sur certains véhicules, le mode dégradé s'active et limite la puissance à 1 500 tr/min</td>
  <td>Après chaque remplacement ou nettoyage du boîtier papillon électronique, effectuer la procédure d'initialisation à l'outil de diagnostic : apprentissage position neutre et butées ouvert/fermé. Cette étape est obligatoire chez Renault, Peugeot, BMW et Volkswagen notamment</td>
</tr>
<tr>
  <td>Commander un boîtier sans vérifier le diamètre d'alésage exact du véhicule</td>
  <td>Un alésage de 5 mm en trop génère un mélange trop riche à bas régime et perturbe le ralenti. Un alésage trop petit réduit le débit d'air et coupe la puissance à haut régime. Les codes défaut apparaissent mais la pièce est apparemment installée correctement</td>
  <td>Relever le diamètre d'alésage sur l'ancien boîtier (mesuré en mm, généralement gravé sur le corps) avant commande. Vérifier la référence OE pour le moteur exact (code moteur, pas seulement le modèle de véhicule)</td>
</tr>
<tr>
  <td>Utiliser un produit nettoyant incompatible (carburant, acétone, WD-40)</td>
  <td>Ces produits attaquent les joints d'étanchéité et les revêtements internes du volet. Ils contaminent le capteur TPS et provoquent une dérive de signal irréversible. Le boîtier doit alors être remplacé</td>
  <td>Utiliser uniquement un spray nettoyant carburateur/papillon spécifique (Carb Cleaner). Ne pas vaporiser directement sur le capteur TPS ni sur le connecteur électronique</td>
</tr>
<tr>
  <td>Remplacer le boîtier papillon sans vérifier l'état du joint d'admission en amont</td>
  <td>Un joint d'admission fissuré ou mal positionné introduit une fuite d'air non mesurée par le débitmètre (MAF). Le calculateur ne peut pas corriger ce déséquilibre : le ralenti reste instable même avec un boîtier neuf</td>
  <td>Inspecter systématiquement le joint entre le boîtier papillon et le collecteur d'admission. Le remplacer si trace de fissure ou de déformation. Coût : quelques euros, gain : éviter une réintervention</td>
</tr>
<tr>
  <td>Négliger les codes défaut OBD P0120–P0124 associés au capteur TPS avant de commander</td>
  <td>Ces codes peuvent indiquer un capteur TPS défaillant (composant interne du boîtier) mais aussi un problème de câblage ou de calculateur. Remplacer le boîtier entier pour un simple fil débranché représente une dépense inutile de 150 à 400 €</td>
  <td>Avant de commander, vérifier le câblage du connecteur (résistance de contact, oxydation des broches) et tester l'alimentation du capteur (5 V sur la broche de référence). Si le câblage est sain, la pièce est bien défaillante</td>
</tr>
</tbody>
</table>$oz_txt$),
    ('conseil-158-S6-20260301', '158', 'S6', '83cdc860204cde76f576ba03aee73e8a', 'bc27a26ca98f5dcfbcccf1b820bf9dfa',
     'Vérifications après remplacement — Boîtier papillon',
     $oz_txt$<p>Le boîtier papillon électronique nécessite une procédure de réinitialisation après son remplacement. Sans cette étape, le calculateur moteur conserve les valeurs d'apprentissage de l'ancien boîtier et le ralenti reste instable ou le moteur peut caler. Voici les contrôles à effectuer dans l'ordre.</p>
<ul>
<li><strong>Réinitialiser les valeurs d'adaptation du calculateur</strong> : avec un outil de diagnostic OBD, effacer les codes défaut mémorisés et lancer la procédure de réinitialisation du papillon (throttle body reset). Sur certains véhicules, couper le contact 30 secondes suffit ; sur d'autres, une procédure spécifique par outil est requise.</li>
<li><strong>Effectuer la procédure d'apprentissage du ralenti</strong> : démarrer le moteur à froid et le laisser monter en température au ralenti sans actionner l'accélérateur pendant au moins 3 minutes. Le calculateur apprend la position zéro du papillon et calibre le ralenti cible (généralement 750 à 900 tr/min selon le moteur).</li>
<li><strong>Vérifier la stabilité du ralenti à chaud</strong> : le ralenti ne doit pas osciller de plus de ±50 tr/min une fois le moteur à température. Des oscillations continues indiquent que l'apprentissage est incomplet ou que le joint d'entrée d'air du boîtier fuit.</li>
<li><strong>Contrôler l'absence de sifflement d'air</strong> : inspecter les colliers de serrage et le joint torique du boîtier papillon. Toute fuite d'air entre le boîtier et la tubulure d'admission fausse la mesure du débitmètre et génère un mélange air/carburant incorrect.</li>
<li><strong>Tester les accélérations progressives</strong> : augmenter progressivement le régime moteur de 800 à 3 000 tr/min. La réponse doit être linéaire et sans à-coups. Des saccades persistent signalent soit un mauvais apprentissage, soit un capteur de position papillon (TPS) défectueux sur la pièce neuve.</li>
<li><strong>Vérifier l'absence de code défaut résiduel</strong> : après 15 minutes de conduite incluant plusieurs accélérations franches, brancher l'outil OBD et confirmer qu'aucun code P0120 à P0124 (capteur position papillon) ni P0506/P0507 (ralenti hors plage) n'est présent.</li>
<li><strong>Contrôler la consommation de carburant</strong> : un boîtier papillon neuf mal calibré produit un mélange trop riche (odeur d'essence) ou trop pauvre (claquements). Comparer la consommation sur les 100 premiers km avec les valeurs habituelles du véhicule.</li>
</ul>$oz_txt$),
    ('conseil-158-S7-1771439207438', '158', 'S7', '8dc71b49c410546b74be0a7aa7f957e0', '8f17f7cc000c688680277672f7c22cb7',
     'Pièces à contrôler et à remplacer avec les corps papillon :',
     $oz_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un boîtier papillon ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le boîtier papillon compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon boîtier papillon est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un boîtier papillon défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/capteur-position-papillon">capteur position papillon</a></b><br>- <b><a href="/pieces/capteur-de-cognement">capteur de cognement</a></b><br>- <b><a href="/pieces/capteur-temperature-d-air-admission">capteur température d'air admission</a></b><br>- <b><a href="/pieces/corps-papillon">corps papillon</a></b><br>- <b><a href="/pieces/injecteur #LinkGamme_3902#">injecteur</a></b><br>- <b><a href="/pieces/valve-de-reglage-du-ralenti">valve de réglage du ralenti</a></b>$oz_txt$),
    ('conseil-158-S8-1771439207485', '158', 'S8', 'e9620e5d9b4e9d7f4464fdd1d071fd5f', 'b4f961d4e20f66d8efac283f35af90a6',
     'Questions fréquentes sur les corps papillon :',
     $oz_txt$<details><summary><b>Comment choisir Boîtier papillon compatible avec mon véhicule ?</b></summary><p>Renseignez marque, modèle, type moteur et année, puis vérifiez la référence</p></details>
<details><summary><b>Quand remplacer Boîtier papillon ?</b></summary><p>En cas de ralenti instable ou irrégulier ou de dégradation mesurable,</p></details>
<details><summary><b>Puis-je monter Boîtier papillon sans vérification atelier ?</b></summary><p>Le montage peut exiger contrôles de couple, alignement et références.</p></details>$oz_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_corps_papillon_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_corps_papillon_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OZ corps_papillon_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_corps_papillon_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_corps_papillon_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_corps_papillon_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_corps_papillon_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OZ corps_papillon_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_corps_papillon_r3_retour$;
