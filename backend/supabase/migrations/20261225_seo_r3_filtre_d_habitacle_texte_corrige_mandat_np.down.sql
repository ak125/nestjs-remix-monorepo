-- =============================================================================
-- Retour de 20261225_seo_r3_filtre_d_habitacle_texte_corrige_mandat_np.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $np_g424_retour$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE np_g424_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO np_g424_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('315', '424', 'S1', '649e7f2008196b0b1abf138b97cb7000', 'f6b1274e1cdba7996a8de3d7901a7f36',
     'Rôle d''un filtre d''habitacle :',
     $np_txt$Le rôle du <b>filtre d'habitacle </b>est de filtrer l'air extérieur en retenant les impuretés (poussières, pollen, gaz…). Il va garantir une bonne qualité d'air dans l'habitacle pour le confort des passagers. Dans certains véhicules on peut avoir deux <b>filtres d'habitacle</b>.<br>Il existe 3 types de <b>filtre d'habitacle</b>&nbsp;:<br>- <b>Filtre d'habitacle</b>&nbsp;simple&nbsp;: va filtrer&nbsp;le pollen.<br>- <b>Filtre d'habitacle</b>&nbsp;au charbon actif&nbsp;: ce type de filtre est efficace contre la pollution et les mauvaises odeurs.<br>- <b>Filtre d'habitacle</b>&nbsp;au polyphénol&nbsp;: ce type de filtre bloque l'ensemble des allergènes.<br><br><a href="/reference-auto/filtre-d-habitacle">En savoir plus : filtre d'habitacle — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-filtre-d-habitacle">Bruit Filtre d'habitacle : causes et diagnostic</a></p>$np_txt$),
    ('317', '424', 'S2', '08b26d32f741a846c65d5bddb5c273c2', 'c72e8ced4735f32645b6ab0b4cdcb94e',
     'Quand changer le filtre d''habitacle — symptômes et causes',
     $np_txt$<table>
<thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action recommandée</th></tr></thead>
<tbody>
<tr><td>Mauvaises odeurs à la mise en route de la ventilation</td><td>Filtre saturé ou moisissures sur le media filtrant</td><td>Remplacer le filtre. Si odeur persiste après remplacement : traitement désodorisant de l'évaporateur nécessaire</td></tr>
<tr><td>Débit d'air faible même en vitesse maximale du pulseur</td><td>Filtre colmaté réduisant le passage d'air de 40 à 60 %</td><td>Remplacer le filtre. Si débit encore faible après remplacement : vérifier le pulseur d'air d'habitacle</td></tr>
<tr><td>Buée persistante sur le pare-brise difficile à éliminer</td><td>Filtre saturé ne permettant plus d'éliminer l'humidité de l'habitacle</td><td>Remplacer le filtre. Vérifier la position de remplacement (sens du flux indiqué par une flèche sur le filtre)</td></tr>
<tr><td>Bruit de sifflement ou vibration à la ventilation</td><td>Filtre mal calé dans son logement ou boîtier non refermé correctement</td><td>Retirer et remettre en place le filtre. Vérifier l'emboîtement dans le logement et la fermeture du boîtier</td></tr>
<tr><td>Climatisation moins efficace qu'avant</td><td>Débit d'air réduit par le filtre colmaté, surcharge du pulseur</td><td>Remplacer le filtre. Vérifier également l'état de l'évaporateur (dépôts visibles sur les ailettes)</td></tr>
<tr><td>Plus de 15 000 km ou 1 an depuis le dernier changement</td><td>Usure normale du media filtrant selon l'intervalle constructeur</td><td>Remplacement préventif. En zone urbaine ou en période pollinique (mars-juin) : remplacement annuel conseillé</td></tr>
<tr><td>Allergies ou irritations des voies respiratoires en voiture</td><td>Filtre saturé ne retenant plus les pollens et particules PM2.5</td><td>Remplacer le filtre, de préférence par un filtre à charbon actif pour les personnes sensibles aux allergènes</td></tr>
</tbody>
</table>$np_txt$),
    ('conseil-424-S3-1771439215994', '424', 'S3', '50e7a97e3340fb20a57bc73de68767d9', '0df6acaeaa75537fefa8f8beea0d53d3',
     'Comment bien choisir — Filtre d''habitacle',
     $np_txt$<p>Le filtre d'habitacle (filtre de l'air de l'habitacle, filtre antipolluant ou filtre pollen) traite l'air pénétrant dans l'habitacle via le ventilateur de chauffage et climatisation. Un filtre saturé réduit le débit d'air de 40 à 60 %, aggrave l'encrassement du pulseur, favorise le développement de moisissures sur l'évaporateur et laisse passer les pollens allergènes et les particules fines PM2.5. Voici les paramètres à contrôler pour choisir la bonne pièce.</p>
<ul>
<li><strong>Référence spécifique au véhicule : marque, modèle, type moteur et année</strong> — Le filtre d'habitacle est logé dans un boîtier aux dimensions strictement définies par le constructeur, généralement derrière la boîte à gants, sous le pare-brise côté passager ou dans le bloc de ventilation. Les dimensions (longueur x largeur x épaisseur en mm) doivent correspondre exactement : un filtre de 5 mm trop épais ne s'insère pas, un filtre trop mince laisse de l'air non filtré contourner le media.</li>
<li><strong>Technologie du media filtrant : particules seules ou combiné charbon actif</strong> — Il existe deux grandes familles. Le filtre à particules standard retient les poussières, pollens et particules jusqu'à 10 µm. Le filtre combiné (ou filtre antipolluant) intègre une couche de charbon actif qui adsorbe les gaz et odeurs (hydrocarbures, oxydes d'azote, ozone) en plus des particules. Si le conducteur ou un passager est allergique ou si le véhicule circule principalement en zone urbaine polluée, le filtre combiné est à privilégier.</li>
<li><strong>Efficacité de filtration : taux de rétention à différentes granulométries</strong> — Un filtre certifié ISO 11155 retient 95 % des particules de 2 µm et plus. Les filtres de qualité supérieure atteignent 99 % à 1 µm (niveau HEPA H13 pour les modèles premium). Vérifiez les données techniques du fabricant, pas uniquement les mentions marketing.</li>
<li><strong>Sens de montage et marquage directionnel</strong> — La plupart des filtres d'habitacle ont un sens de passage de l'air imposé, indiqué par une flèche ou la mention "AIR FLOW" sur le cadre. Un montage à l'envers accélère l'encrassement du côté non traité du media et peut décoller la couche de charbon actif sur les filtres combinés.</li>
<li><strong>Intervalle de remplacement : 15 000 km ou 1 an</strong> — L'intervalle constructeur se situe généralement entre 15 000 et 20 000 km ou 1 an. En zone urbaine à fort trafic ou en période pollinique intense (mars-juin en France), un remplacement annuel est à envisager même avant l'atteinte du kilométrage. Signal d'alerte : débit d'air réduit même pulseur en vitesse maximale, odeurs persistantes à la mise en route de la ventilation.</li>
<li><strong>Compatibilité avec la climatisation et le pulseur d'air</strong> — Un filtre saturé contraint le moteur du pulseur à travailler en surcharge, réduisant sa durée de vie. Lors d'un remplacement, vérifiez également l'état du pulseur (bruit de roulement, vibrations) et de l'évaporateur (dépôts visibles sur les ailettes).</li>
<li><strong>Éviter les termes "lavable" et "universel"</strong> — Les filtres d'habitacle ne se lavent pas : le media cellulosique se dégrade à l'eau et perd sa capacité de filtration. Aucune pièce "universelle" ne peut garantir les dimensions exactes du cadre ni le taux de filtration certifié pour votre véhicule.</li>
</ul><p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-d-habitacle">guide d'achat filtre d'habitacle</a> — comparatif marques, critères de choix et prix.</p>$np_txt$),
    ('319', '424', 'S4_DEPOSE', '809782497e5b088db893a514a6881f39', 'cddfb09d4f78d543c93cff258b3cd18f',
     'Démontage d''un filtre d''habitacle (côté habitacle) :',
     $np_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/filtre-d-habitacle">fiche technique Filtre d'habitacle</a> pour connaître les spécifications.</p>
- Localisez l'emplacement de votre <b>filtre d'habitacle</b>. La meilleure solution et la plus simple est de consulter le manuel d'utilisation ou la revue technique du véhicule.<br>- Démontez la boîte à gants si nécessaire.<br>- Dans certains véhicules il faut démontez seulement le cache en dessous de la boîte à gants ou le cache latérale de la console centrale coté pédale d'accélérateur.<br>- Démontez le couvercle du boîtier filtre <b>d'habitacle</b>.<br>- Retirez le <b>filtre d'habitacle</b>.$np_txt$),
    ('320', '424', 'S4_REPOSE', '817615eb5eb33032f21224649d4d706e', '8a91007d2c5d05111ab0819091492ea9',
     'Remontage d''un filtre d''habitacle :',
     $np_txt$-Vérifiez que le <b>filtre d'habitacle</b> neuf est identique à celui démonté.<br>- Avant de remontez le <b>filtre d'habitacle</b> utiliser un antibactérien pour asperger le circuit et le filtre.<br>- Mettre en place le <b>filtre d'habitacle</b> en respectant le sens du montage qu'est mentionné par des flèches.<br>- Remontez le couvercle du boîtier du <b>filtre d'habitacle</b>.<br>- Mettre en place les couvercles démontés ou la boîte à gants ou le cache du caisson d'eau, suivant l'emplacement de votre <b>filtre d'habitacle</b>.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/filtre-d-habitacle">fiche technique Filtre d'habitacle</a>.</p>$np_txt$),
    ('conseil-424-S5-1771439216040', '424', 'S5', 'b5b3e7088584b2ce4056d862930f6c38', 'acdb77a665824376574abeff748501a5',
     'Erreurs fréquentes — Filtre d''habitacle',
     $np_txt$<p>Ces erreurs compromettent la qualité de filtration, endommagent le pulseur et annulent les bénéfices d'un filtre neuf.</p>
<table>
  <thead>
    <tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr>
  </thead>
  <tbody>
    <tr>
      <td>Dépasser l'intervalle de remplacement (au-delà de 20 000 km ou 1 an)</td>
      <td>Un filtre saturé réduit le débit d'air de 40 à 60%, fait travailler le moteur du pulseur en surcharge et laisse passer les pollens, les PM2.5 et les polluants gazeux dans l'habitacle</td>
      <td>Respecter l'intervalle de 15 000 à 20 000 km ou 1 fois par an. Anticiper au printemps en zone urbaine polluée ou en période pollinique (mars-juin)</td>
    </tr>
    <tr>
      <td>Installer le filtre dans le mauvais sens</td>
      <td>Le sens du flux d'air est imposé par la conception du media filtrant. Un montage inversé accélère l'encrassement du côté non traité et peut décoller la couche de charbon actif sur les filtres combinés, la relâchant dans le circuit de ventilation</td>
      <td>Vérifier la flèche directionnelle ou la mention "AIR FLOW" imprimée sur le cadre du filtre. La flèche doit pointer vers le pulseur (de l'extérieur vers l'intérieur du véhicule)</td>
    </tr>
    <tr>
      <td>Choisir un filtre standard en usage urbain intensif</td>
      <td>Le filtre à particules standard ne retient pas les gaz nocifs (oxydes d'azote, ozone, hydrocarbures volatils). En ville, un conducteur sans filtre charbon actif inhale directement les polluants des véhicules qui le précèdent</td>
      <td>Opter pour un filtre combiné charbon actif si le véhicule circule principalement en zone urbaine ou si un passager souffre d'allergies ou d'asthme. Prix différentiel : 3 à 8€ supplémentaires</td>
    </tr>
    <tr>
      <td>Tenter de nettoyer ou souffler le filtre à l'air comprimé</td>
      <td>Le media cellulosique est conçu pour une filtration unidirectionnelle. Souffler en sens inverse désoriente les fibres filtrantes et réduit définitivement l'efficacité de filtration. Le filtre n'est pas régénérable</td>
      <td>Le filtre d'habitacle est un consommable à remplacer, pas à nettoyer. Aucune nettoyage n'est techniquement équivalent à une pièce neuve</td>
    </tr>
    <tr>
      <td>Ne pas nettoyer le logement du filtre lors du remplacement</td>
      <td>Les débris végétaux, la poussière et les insectes accumulés dans le boîtier contaminent le filtre neuf dès la première utilisation. Les moisissures sur les parois du boîtier produisent des odeurs persistantes malgré le filtre neuf</td>
      <td>Aspirer le logement avec un petit aspirateur ou essuyer avec un chiffon légèrement humide avant d'insérer le filtre neuf. Traiter avec un spray antibactérien si odeurs persistantes</td>
    </tr>
    <tr>
      <td>Monter un filtre de dimensions légèrement incorrectes</td>
      <td>Un filtre trop mince (même 3 mm d'écart) laisse de l'air non filtré contourner le media sur les côtés. Le filtre ne se fixe pas correctement et peut créer un sifflement à haute vitesse de ventilation</td>
      <td>Vérifier les dimensions exactes (longueur x largeur x épaisseur en mm) sur l'emballage ou la fiche technique avant achat. Ne pas se fier uniquement à la compatibilité véhicule indiquée par le site</td>
    </tr>
    <tr>
      <td>Rouler sans filtre d'habitacle après retrait</td>
      <td>Sans filtre, les insectes, feuilles et grosses particules pénètrent dans le boîtier de ventilation et peuvent bloquer les ailettes du pulseur ou s'accumuler sur l'évaporateur de climatisation, créant des moisissures</td>
      <td>Ne jamais laisser le logement vide. En cas d'indisponibilité temporaire du bon filtre, remplacer par un filtre universel de dimensions compatibles plutôt que de rouler sans protection</td>
    </tr>
  </tbody>
</table>$np_txt$),
    ('conseil-424-S6-20260301', '424', 'S6', 'cf4b7c0d18f45ef8d2552b53df65b886', '8ddb703280d65c487c8b2bb8943c93a6',
     'Vérifications après remplacement : filtre d''habitacle',
     $np_txt$<p>Le remplacement du filtre d'habitacle est simple mais exige plusieurs points de contrôle pour confirmer que le filtre est correctement positionné, que le débit d'air est restauré et que la ventilation fonctionne normalement.</p>

<ul>
  <li><b>Sens d'insertion obligatoire :</b> vérifier que le filtre est inséré dans le bon sens. Une flèche indique le sens du flux d'air sur le filtre (toujours de l'extérieur vers l'habitacle). Un filtre monté à l'envers laisse passer les impuretés dès le premier démarrage et se colmate rapidement.</li>
  <li><b>Emboîtement dans le logement :</b> appuyer fermement sur le filtre pour qu'il s'enclenche complètement dans son logement. Un filtre mal calé crée des fuites d'air sur les côtés et réduit l'efficacité de filtration. Sur certains véhicules, un déclic confirme le verrouillage.</li>
  <li><b>Refermeture du boîtier :</b> replacer le couvercle ou remonter la boîte à gants selon l'accès. Vérifier que les clips ou vis de maintien sont correctement engagés. Un boîtier mal fermé génère des sifflements à la ventilation.</li>
  <li><b>Test du débit d'air à toutes les vitesses :</b> mettre la ventilation en position 4 (vitesse maximale) et vérifier le débit en sortie de bouches. Un débit faible persistant après remplacement indique un filtre mal calé, un boîtier non fermé, ou un problème de <b>pulseur d'air d'habitacle</b> à diagnostiquer séparément.</li>
  <li><b>Test des odeurs :</b> lancer le climatiseur après remplacement. Si une odeur subsiste, elle peut provenir du circuit d'évaporation (moisissures sur l'évaporateur) et non du filtre lui-même. Dans ce cas, un traitement désodorisant de l'évaporateur est à prévoir.</li>
  <li><b>Contrôle de la buée sur pare-brise :</b> si le remplacement était motivé par de la buée persistante, vérifier après 24 heures que le désembuage est efficace en position chauffage + ventilation. La disparition de la buée confirme que le filtre saturé en était la cause.</li>
  <li><b>Fréquence de prochain remplacement :</b> noter le kilométrage ou la date du remplacement. L'intervalle recommandé est de <b>15 000 à 20 000 km</b> ou une fois par an, avec une révision anticipée au printemps en zone urbaine (charge en pollens).</li>
</ul>$np_txt$),
    ('conseil-424-S7-1771439216086', '424', 'S7', 'ad5e5a897ccf75d3023f3789a306b85f', '034818546b211cb9894e0285c77cc3ab',
     'Pièces à contrôler et à remplacer avec les filtres d''habitacle :',
     $np_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un filtre d'habitacle ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le filtre d'habitacle compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon filtre d'habitacle est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un filtre d'habitacle défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/filtre-a-air">filtre à air</a></b><br>- <b><a href="/pieces/filtre-a-carburant">filtre à carburant</a></b><br>- <b><a href="/pieces/filtre-a-huile">filtre à huile</a></b><br>- <b><a href="/pieces/pulseur-d-air-d-habitacle">pulseur d'air d'habitacle</a></b>$np_txt$),
    ('conseil-424-S8-1771439216125', '424', 'S8', '2301f7cf4b75c69a74958f1db88e6f20', 'b06ad503cffa3e53530f5a4750e63e54',
     'Questions fréquentes sur les filtres d''habitacle :',
     $np_txt$<details><summary><b>Comment choisir Filtre d'habitacle compatible avec mon véhicule ?</b></summary><p>Renseignez marque, modèle, type moteur et année, puis vérifiez la référence</p></details>
<details><summary><b>Quand remplacer Filtre d'habitacle ?</b></summary><p>En cas de buée persistante sur le pare-brise ou de dégradation mesurable,</p></details>
<details><summary><b>Puis-je monter Filtre d'habitacle sans vérification atelier ?</b></summary><p>Le montage peut exiger contrôles de couple, alignement et références.</p></details>$np_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM np_g424_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM np_g424_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NP g424_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NP g424_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g424_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM np_g424_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NP g424_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM np_g424_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NP g424_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g424_retour)) THEN
    RAISE EXCEPTION 'mandat NP g424_retour : une autre colonne a changé';
  END IF;
END
$np_g424_retour$;
