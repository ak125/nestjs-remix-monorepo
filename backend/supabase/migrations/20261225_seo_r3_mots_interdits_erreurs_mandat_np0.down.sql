-- =============================================================================
-- Retour de 20261225_seo_r3_mots_interdits_erreurs_mandat_np0.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $np_s5_retour$
DECLARE
  v_total  constant integer := 8;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE np_s5_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO np_s5_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-1211-S5-1771439204117', '1211', 'S5', 'bcbe45a28d0d179ca7d860489bb50b21', '324fee525056e256fdbcbd6b54d2cb33',
     'Erreurs à éviter avec les colonne de direction :',
     $np_txt$- ❌ "homologué CT"<br>- ❌ "sécurité garantie"<br>- ❌ "zéro panne"<br>- ❌ "garanti à vie"<br>- ❌ "sécurité garantie"
<ul>
<li>Erreur n1 : oublier de débrancher la batterie — risque de déclenchement airbag pendant l'intervention.</li>
<li>Ne jamais forcer le volant au levier : vous risquez de casser le mécanisme de réglage en hauteur.</li>
<li>Oublier le recalibrage de l'angle volant après repose provoque un ESP défaillant et un voyant permanent.</li>
</ul>$np_txt$),
    ('39b51805-341f-4494-9be7-014f28addba5', '13', 'S5', '7ea1b71bd9f350cf76ae27d5d4fed502', 'fb8c89dfc8142dc84ceccd3934149c45',
     'Erreurs à éviter avec les cardan :',
     $np_txt$- ❌ "homologué CT"<br>- ❌ "sécurité garantie"<br>- ❌ "zéro panne"<br>- ❌ "garanti à vie"<br>- ❌ "plus de puissance"
<ul>
<li>Changer le soufflet seul si le joint n'est pas encore détruit — le cardan complet coûte 3 à 5 fois plus cher</li>
<li>Ne pas forcer le cardan pour le désengager de la boîte au risque d'abîmer le différentiel</li>
</ul>$np_txt$),
    ('conseil-415-S5-1771439197406', '415', 'S5', '1a0d40f86f7aa0314c099e473505323d', '296222f2de6cf67a88a890d145aa6809',
     'Erreurs à éviter lors du remplacement de l''agrégat de freinage',
     $np_txt$<p>Ces erreurs sont fréquentes lors du remplacement de l'agrégat de freinage (bloc hydraulique ABS/ESP). Certaines mettent directement en cause la sécurité du freinage.</p>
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
</table>
<div class="callout-warning">
  <strong>Attention :</strong> Méfiez-vous des descriptions commerciales utilisant "homologué CT", "meilleur freinage" ou "sécurité garantie" — ces formules ne signifient rien techniquement. La compatibilité se vérifie par la référence OE, pas par des slogans.
</div>$np_txt$),
    ('conseil-467-S5-1771439226892', '467', 'S5', 'ab83659fbf19818761c5c239405325d8', 'd3aac4ac06efbf11a2b86d72623a191f',
     'Erreurs fréquentes avec le radiateur de chauffage',
     $np_txt$<table>
<thead><tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr></thead>
<tbody>
<tr><td>Croire que le radiateur de chauffage refroidit le moteur</td><td>Confusion de rôle : le radiateur de chauffage transfère la chaleur vers l'habitacle — il ne participe pas au refroidissement moteur</td><td>Distinguer les deux circuits : moteur (radiateur principal) et habitacle (radiateur de chauffage derrière la planche de bord)</td></tr>
<tr><td>Négliger une petite fuite ou une légère odeur sucrée dans l'habitacle</td><td>La micro-fuite s'aggrave progressivement : moquette imbibée de liquide de refroidissement, taches irréversibles sur les revêtements intérieurs</td><td>Intervenir dès les premiers signes — odeur sucrée, buée grasse sur le pare-brise ou moquette légèrement humide côté passager</td></tr>
<tr><td>Ne pas vérifier l'état du liquide de refroidissement avant de monter le radiateur neuf</td><td>Un liquide non entretenu (acide, chargé en dépôts) corrode l'aluminium du radiateur neuf de l'intérieur en quelques mois</td><td>Rincer le circuit et remplacer le liquide si la dernière vidange dépasse 5 ans ou si le liquide est coloré marron</td></tr>
<tr><td>Oublier de purger le circuit de refroidissement après remplacement</td><td>Une bulle d'air bloque la circulation dans le radiateur de chauffage : le chauffage ne fonctionne plus malgré la pièce neuve</td><td>Purger le circuit en ouvrant les vis de purge (boîtier thermostat ou durite haute) jusqu'à écoulement de liquide sans bulles</td></tr>
<tr><td>Sous-estimer le temps d'intervention</td><td>Démontage incomplet en urgence : risque de casse de clips de planche de bord ou de connecteurs</td><td>Prévoir 3 à 6 heures : le radiateur est logé dans le boîtier de chauffage, derrière la planche de bord, souvent démontée en totalité</td></tr>
<tr><td>Confondre une panne de vanne de chauffage avec un radiateur défaillant</td><td>Remplacement inutile du radiateur si la commande de température (câble ou vanne électrique) est simplement défaillante</td><td>Tester d'abord les deux durites d'entrée/sortie du radiateur — si elles sont toutes deux froides moteur chaud, le radiateur est bouché ou la vanne fermée</td></tr>
<tr><td>Ne pas protéger la moquette et le tableau de bord lors du démontage</td><td>Le liquide de refroidissement (glycol) tache définitivement les moquettes et corrode certains plastiques</td><td>Poser des bâches de protection avant toute ouverture des durites — un récipient sous les raccords à déconnecter</td></tr>
</tbody>
</table>
<div class="callout-warning"><strong>Attention aux fausses promesses :</strong> "homologué CT", "zéro panne", "garanti à vie", "refroidit le moteur" — ce dernier terme est particulièrement trompeur car le radiateur de chauffage n'a aucun rôle dans le refroidissement du moteur.</div>$np_txt$),
    ('conseil-470-S5-1771439227758', '470', 'S5', '92e7a42cde0bd970530bb7d1a4345c02', '97e3c038baeb5d9e6957a896be9623b6',
     'Erreurs fréquentes avec le radiateur de refroidissement',
     $np_txt$<table>
<thead><tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr></thead>
<tbody>
<tr><td>Confondre radiateur de refroidissement moteur et radiateur de chauffage habitacle</td><td>Commande de la mauvaise pièce — ces deux radiateurs sont distincts, positionnés différemment, avec des raccords incompatibles</td><td>Radiateur de refroidissement = à l'avant du véhicule, dissipe la chaleur vers l'air extérieur. Radiateur de chauffage = derrière la planche de bord, chauffe l'habitacle</td></tr>
<tr><td>Ne pas vérifier l'état du thermostat lors du remplacement du radiateur</td><td>Un thermostat bloqué fermé provoque une nouvelle surchauffe même avec un radiateur neuf, en quelques kilomètres</td><td>Remplacer le thermostat simultanément si non fait depuis plus de 100 000 km ou si la surchauffe a été prolongée</td></tr>
<tr><td>Oublier de remplacer les durites craquelées lors du démontage</td><td>Une durite durcie fuit sous pression quelques jours après le remontage — intervention à refaire entièrement</td><td>Inspecter toutes les durites accessibles lors du démontage du radiateur et remplacer celles qui présentent des fissures ou durcissement</td></tr>
<tr><td>Ne pas purger correctement le circuit après remplacement</td><td>Une bulle d'air crée un point chaud local et provoque une surchauffe intermittente, même sans fuite visible</td><td>Purger en ouvrant les vis de purge, remplir jusqu'au MAX du vase d'expansion, faire tourner le moteur jusqu'à ouverture du thermostat</td></tr>
<tr><td>Ignorer une légère tache de liquide coloré sous le véhicule</td><td>Une micro-fuite s'aggrave avec la température et la pression : surchauffe imminente</td><td>Toute flaque verte ou rose sous l'avant du véhicule doit déclencher une inspection immédiate des raccords, durites et du radiateur</td></tr>
<tr><td>Ne pas vérifier les fixations et silent-blocs du radiateur au remontage</td><td>Un radiateur mal fixé vibre, les raccords fatiguent et les durites finissent par se désolidariser en roulage</td><td>Contrôler que tous les silent-blocs de support sont en place et non écrasés, et que les vis de fixation sont serrées correctement</td></tr>
</tbody>
</table>
<div class="callout-warning"><strong>Termes vendeurs à éviter :</strong> "homologué CT", "évite la casse moteur", "zéro panne", "garanti à vie" — ces formulations ne correspondent à aucune garantie légale sur une pièce de rechange.</div>$np_txt$),
    ('conseil-471-S5-1771439211112', '471', 'S5', 'fcc706dcb551276ee9ddd066de14efb4', '13f681e5aa3fd50a4e1dbcbd0cf33f14',
     'Erreurs à éviter avec l''évaporateur de climatisation',
     $np_txt$<table>
<thead><tr><th>Erreur fréquente</th><th>Risque associé</th><th>Correctif</th></tr></thead>
<tbody>
<tr>
  <td>Ne pas mettre le circuit sous vide avant recharge (au moins 30 min avec pompe 2 étages)</td>
  <td>Air et humidité résiduels dégradent les alliages aluminium de l'évaporateur et provoquent des surpressions</td>
  <td>Confier la mise sous vide et la recharge à un technicien habilité avec station de récupération</td>
</tr>
<tr>
  <td>Oublier de remplacer le détendeur et la bouteille déshydratante lors du remplacement</td>
  <td>Un détendeur encrassé ou une bouteille saturée réduisent l'efficacité du nouvel évaporateur dès les premières semaines</td>
  <td>Remplacer systématiquement ces pièces lors de toute ouverture du circuit frigorigène</td>
</tr>
<tr>
  <td>Ne pas nettoyer le boîtier de ventilation lors du remplacement</td>
  <td>Les moisissures et débris accumulés contaminent l'évaporateur neuf et reproduisent les mauvaises odeurs rapidement</td>
  <td>Nettoyer soigneusement le boîtier et appliquer un traitement antibactérien avant remontage</td>
</tr>
<tr>
  <td>Ignorer une odeur de moisi persistante à la mise en route de la ventilation</td>
  <td>Signe d'évaporateur colonisé par des bactéries — sans traitement, l'infection du boîtier empire chaque année</td>
  <td>Appliquer un nettoyant mousse antibactérien via les conduits avant de conclure au remplacement</td>
</tr>
<tr>
  <td>Monter un évaporateur R134a sur un circuit R1234yf (ou inversement)</td>
  <td>Corrosion galvanique accélérée sur les raccords aluminium, fuite de gaz frigorigène en quelques mois</td>
  <td>Vérifier le type de fluide du véhicule (plaque constructeur, revue technique) avant toute commande</td>
</tr>
<tr>
  <td>Ne pas vérifier l'étanchéité des raccords après remontage</td>
  <td>Une micro-fuite sur les raccords frigorigènes vide le circuit en quelques semaines — recharge coûteuse à refaire</td>
  <td>Contrôler les raccords au détecteur de fuite électronique ou au traceur UV après chaque intervention</td>
</tr>
<tr>
  <td>Croire les mentions "refroidit le moteur", "zéro panne" ou "homologué CT"</td>
  <td>L'évaporateur est exclusivement dans le circuit habitacle et n'a aucun rôle sur le refroidissement moteur</td>
  <td>Ignorer ces arguments marketing — choisir selon la référence véhicule et le fabricant (Denso, Valeo, Nissens)</td>
</tr>
</tbody>
</table>$np_txt$),
    ('conseil-686-S5-1771439200925', '686', 'S5', 'bf0cfca27bf587319fab0c77d71813ea', 'ab79a4ecaf1ce5d66fb5e6d7e107f9d2',
     'Erreurs fréquentes avec les bougies d''allumage',
     $np_txt$<p>Le remplacement des bougies d'allumage semble simple mais concentre plusieurs pièges techniques. Ces erreurs figurent parmi les plus courantes en atelier amateur.</p>
<table>
  <thead>
    <tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr>
  </thead>
  <tbody>
    <tr>
      <td>Ne pas respecter l'écartement des électrodes avant montage</td>
      <td>Écartement incorrect : ratés au démarrage, surconsommation, voyant moteur allumé (P0300-P0306)</td>
      <td>Vérifier l'écartement avec une jauge (valeur selon la préconisation constructeur, typiquement 0,7 à 1,1 mm) et l'ajuster si nécessaire avant vissage</td>
    </tr>
    <tr>
      <td>Trop serrer la bougie au montage sur culasse aluminium</td>
      <td>Déformation du filetage aluminium de la culasse — réparation par insert Helicoil coûteuse et délicate</td>
      <td>Respecter le couple de serrage constructeur (généralement 20 à 30 Nm selon référence). Utiliser une clé dynamométrique, pas une clé à chocs</td>
    </tr>
    <tr>
      <td>Visser la bougie en biais (filetage croisé) dans le puits de culasse</td>
      <td>Destruction du filetage aluminium dès le premier serrage — intervention coûteuse pour pose d'insert fileté</td>
      <td>Toujours démarrer le vissage à la main jusqu'à engagement complet, sans forcer, avant de finaliser au couple avec la clé à bougie</td>
    </tr>
    <tr>
      <td>Ne pas remplacer les bougies par jeu complet</td>
      <td>Bougies d'âge différent : combustion déséquilibrée entre cylindres, vibrations, usure prématurée du catalyseur</td>
      <td>Remplacer systématiquement toutes les bougies en même temps — le coût marginal d'une bougie supplémentaire est bien inférieur à celui d'un remplacement partiel</td>
    </tr>
    <tr>
      <td>Confondre bougies standard (nickel/cuivre) et bougies longue durée (iridium/platine)</td>
      <td>Remplacement prématuré de bougies iridium encore valides, ou remplacement tardif de bougies standard dépassées</td>
      <td>Consulter la préconisation constructeur : les bougies iridium/platine ont une périodicité plus longue — vérifier le type monté avant de décider du remplacement</td>
    </tr>
    <tr>
      <td>Appliquer de la graisse ou du produit anti-grippage sur le filetage d'une bougie non prévue pour cela</td>
      <td>Surépaisseur sur le filetage : couple de serrage réel inférieur à celui lu sur la clé — bougie desserrée, fuite de compression</td>
      <td>N'appliquer un produit anti-grippage que si le constructeur le prescrit explicitement. La plupart des bougies modernes se vissent à sec</td>
    </tr>
  </tbody>
</table>
<div class="callout-warning">
  <strong>Attention acheteur :</strong> Les formules "plus de puissance", "zéro panne" ou "garanti à vie" sur les bougies d'allumage sont des arguments commerciaux sans valeur technique. La compatibilité se vérifie par la référence constructeur exacte (marque, modèle, motorisation, année).
</div>$np_txt$),
    ('conseil-8-S5-1771439214763', '8', 'S5', '1fdf3abcfa0bb08586d2df10a521ab59', 'd8c854e6628c2c21bc3c8bcbc8b588b6',
     'Erreurs à éviter avec les filtre à air :',
     '- ❌ "homologué CT"<br>- ❌ "sécurité garantie"<br>- ❌ "zéro panne"<br>- ❌ "garanti à vie"<br>- ❌ "zéro panne"');

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM np_s5_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM np_s5_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NP s5_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NP s5_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_s5_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM np_s5_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NP s5_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM np_s5_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NP s5_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_s5_retour)) THEN
    RAISE EXCEPTION 'mandat NP s5_retour : une autre colonne a changé';
  END IF;
END
$np_s5_retour$;
