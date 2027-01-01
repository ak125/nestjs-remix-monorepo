-- =============================================================================
-- Retour de 20270102_seo_r3_bobine_d_allumage_texte_corrige_mandat_qp.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- ATTENTION : ce retour remet des passages DANGEREUX : S2 prend un code P0301 à P0306 pour la preuve d'une bobine
-- en panne ; S4_REPOSE et S8 décrivent des gestes sans leur protection. À ne passer qu'en dernier recours.
-- Pour S5, S6 et S7, le texte remis est celui des lots de sécurité, groupes 47 et 48 : l'échange de bobines n'y est plus.
-- Si une ligne était NULL ou vide au départ, la garde s'arrête : les deux états sont distincts.

DO $qp_r3_bobine_allumage_retour$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1) ; NULL vaut chr(2), distinct d'une chaîne vide.
  CREATE TEMP TABLE qp_r3_bobine_allumage_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO qp_r3_bobine_allumage_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('463', '689', 'S1', '5cef259e4bd37ef5bd813fbd8eda0159', 'd32c65042f0ce7f9816952a8124b2163',
     'Rôle et fonctionnement de la bobine d''allumage :',
     $qp_txt$La <b>bobine d'allumage</b> transmet du courant haute tension aux <b>bougies d'allumage</b> à travers le <b><a href="/pieces/faisceau-d-allumage-685.html">faisceau d'allumage</a></b> pour produire l'étincelle nécessaire à la combustion du moteur essence.<br>Lorsqu'on démarre le moteur le courant passe directement dans la <b>bobine d'allumage</b>. Le courant haute tension produit une étincelle qui passe de l'électrode centrale à l'électrode de masse de la <b>bougie d'allumage </b>pour enflammer le mélange air-carburant.<br>La <b>bobine d'allumage</b> est un quadripôle mettant à profit le phénomène d'induction électromagnétique pour engendrer une impulsion sous une très haute tension.<br>Types de bobines&nbsp;:<br>- Bobine classique.<br>- Bobine double indépendante.<br>- Bobine rampe à distributeur haute tension?..<br><br><a href="/reference-auto/bobine-d-allumage">En savoir plus : bobine d'allumage — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-bobine-d-allumage">Bruit Bobine d'allumage : causes et diagnostic</a></p>$qp_txt$),
    ('465', '689', 'S2', '5fc804f74d11623ab6947fd08c95a13a', '3ac80121b04272764b97090866ff36b2',
     'Quand changer les bobine d''allumage :',
     $qp_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Ratés du moteur, surtout à l'accélération : un cylindre travaille mal<br>- Perte de puissance : l'étincelle est trop faible, ou le moteur passe en mode dégradé<br>- Démarrage difficile ou impossible : la bougie ne reçoit plus assez de tension<br>- Voyant moteur allumé : un défaut est enregistré, à lire avec un outil de diagnostic
<p>Un raté moteur localise sur un cylindre précis avec le code P0301 à P0306 confirme une bobine défaillante sur ce cylindre</p>
<p>En cas de voyant moteur clignotant (pas fixe), ne pas continuer à rouler — cela signale un raté actif qui peut endommager le catalyseur</p>
<p>Tester la bobine à l'ohmmètre : résistance primaire 0,5-2 Ohm, résistance secondaire 6-15 kOhm selon spécification</p>$qp_txt$),
    ('conseil-689-S3-1771509071715', '689', 'S3', '6f4a1495d11098fdd4b05d498f06eb1d', 'fc07161950217aefe02b9a5dafcae422',
     'Comment choisir vos bobine d''allumage :',
     $qp_txt$Pour choisir les bons bobine d'allumage pour votre véhicule :<br>- Marque de votre véhicule<br>- Modèle de votre véhicule<br>- Année de votre véhicule<br>- Vérifier : raté moteur localise sur un cylindre précis<br>- Vérifier : voyant moteur allume code p030x<br>- Vérifier : perte de puissance brutale ou progressive<br>- Vérifier : surconsommation de carburant<br>- Vérifier : odeur d'essence non brûlée à l'échappement<br>- Vérifier : démarrage difficile par temps humide$qp_txt$),
    ('466', '689', 'S4_DEPOSE', '405326f4e00ccedbf445c6e3da0bf1be', 'e06713b50cf6bf2e03dd43b9f8ca86f2',
     'Procédure de remplacement des bobine d''allumage :',
     $qp_txt$<b>1.</b> Coupez le moteur, retirez la clé et laissez refroidir : l'allumage travaille sous haute tension et le moteur brûle. Débranchez ensuite la batterie (borne négative).<br><b>2.</b> Retirez le cache moteur et la cloison d'accès pour atteindre la bobine d'allumage.<br><b>3.</b> Débranchez le connecteur électrique de la bobine (desserrez le clip de verrouillage).<br><b>4.</b> Dévissez la bobine de son logement et retirez-la.<br><b>5.</b> Vérifiez l'état de la bougie d'allumage en dessous (remplacer si usée).<br><b>6.</b> Installez la bobine neuve en vérifiant qu'elle est bien centrée au-dessus de la bougie.<br><b>7.</b> Appuyez fermement pour assurer l'étanchéité, rebranchez le connecteur électrique.$qp_txt$),
    ('467', '689', 'S4_REPOSE', 'c8724dab077955b7da126d07ad95bcbf', '1074a24ab9fca7e5a20571f59637af65',
     'Remontage d''une bobine d''allumage :',
     $qp_txt$- Vérifier que la <b>bobine d'allumage</b> neuve est identique à celle démonté.<br>- Remplacez les <b>bougies d'allumage</b>.<br>- Contrôlez le <b>faisceau d'allumage</b> et le remplacé si nécessaire.<br>- Reposez la <b>bobine d'allumage</b>.<br>- Serrez les vis de fixation de la <b>bobine d'allumage</b>.<br>- Rebrancher le connecteur et le faisceau haut tension de la <b>bobine d'allumage</b>.<br>- Rebranchez les fils des <b>bougies d'allumage</b>.<br>- Remettez le boîtier <b>filtre à air #LinkGamme_8#</b>.<br>- Rebranchez la <b>batterie</b>.<br>- Contrôlez le fonctionnement du moteur.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/bobine-d-allumage">fiche technique Bobine d'allumage</a>.</p>$qp_txt$),
    ('conseil-689-S5-1771439200296', '689', 'S5', '0527a85cc7ddf47429cfa6d7c31e9c9d', '7c29eeb9d0d73fcd41f39e5dc1faa1b4',
     'Erreurs à éviter avec la bobine d''allumage',
     $qp_txt$<p>La bobine d'allumage est une pièce électrique sensible. Ces erreurs de diagnostic ou de montage sont les plus fréquentes rencontrées sur les moteurs essence.</p>
<table>
  <thead>
    <tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr>
  </thead>
  <tbody>
    <tr>
      <td>Remplacer toutes les bobines par précaution sans diagnostic préalable</td>
      <td>Coût inutile (25 à 245 € par bobine) — la pièce défaillante est précisément identifiable par code OBD</td>
      <td>Lire le code défaut P030x (P0301 = cylindre 1, P0302 = cylindre 2...) pour cibler la bobine concernée avant toute intervention</td>
    </tr>
    <tr>
      <td>Ne pas vérifier l'état des bougies avant de remplacer la bobine</td>
      <td>Une bougie usée ou encrassée sursollicite la bobine neuve et réduit sa durée de vie — récidive dans les 20 000 km</td>
      <td>Inspecter et remplacer les bougies en même temps que la bobine — c'est la règle de base sur les moteurs à bobines crayon individuelles</td>
    </tr>
    <tr>
      <td>Confondre un problème de faisceau haute tension avec un défaut de bobine</td>
      <td>Remplacement de bobine inutile si le capuchon de bougie ou le fil haute tension est la vraie cause du raté</td>
      <td>Tester la résistance du faisceau d'allumage (valeur de référence selon constructeur) à l'ohmmètre avant de conclure à une bobine HS</td>
    </tr>
    <tr>
      <td>Ignorer des ratés moteur intermittents par temps humide ou après pluie</td>
      <td>Micro-fissure dans l'isolant de la bobine créant des arcs parasites — détérioration progressive jusqu'à panne franche</td>
      <td>Un raté qui disparaît par temps sec mais revient sous pluie est le signe classique d'une bobine fissurée — intervenir avant l'aggravation</td>
    </tr>
    <tr>
      <td>Ne pas effacer les codes défaut après remplacement de la bobine</td>
      <td>Le calculateur maintient le mode dégradé (limitation régime, richesse modifiée) même avec la bobine neuve</td>
      <td>Notez les codes avant tout effacement. Après réparation, suivez la procédure de contrôle du constructeur.</td>
    </tr>
    <tr>
      <td>Choisir une bobine bas de gamme sans vérifier les résistances primaire et secondaire</td>
      <td>Bobine hors tolérance : arc insuffisant, ratés persistants, catalyseur endommagé si ratés prolongés</td>
      <td>Privilégier OE ou équipementier de rang 1 (Bosch, Denso, NGK). En cas de doute, mesurer : résistance primaire 0,5–2 Ω, secondaire 6–15 kΩ</td>
    </tr>
  </tbody>
</table>
<div class="callout-warning">
  <strong>Attention :</strong> Un voyant moteur <em>clignotant</em> (et non fixe) indique un raté actif — ne pas continuer à rouler. Des ratés prolongés sans intervention peuvent endommager le catalyseur, dont le remplacement est bien plus coûteux que la bobine.
</div>$qp_txt$),
    ('conseil-689-S6-20260301', '689', 'S6', 'b0f59f5919485e9683f0c65947baf34b', '7db78fd6e062a43edb675441a67fd2a0',
     'Vérifications après remplacement des bobine d''allumage :',
     $qp_txt$<b>Gaz d'échappement :</b> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.<br>- Ne prenez pas la route pour reproduire un raté. Si le moteur tourne mal, perd de la puissance ou si le voyant moteur clignote, arrêtez-vous en sécurité, coupez le moteur et faites dépanner le véhicule. En cas de fuite de carburant suspectée, ne redémarrez pas.<br>- Ne démarrez que dehors, loin des portes et des fenêtres, jamais dans un garage, même porte ouverte. En cas de fuite de carburant suspectée, de ratés, de perte de puissance ou de voyant moteur clignotant, ne redémarrez pas et faites dépanner la voiture. Sinon, démarrez le moteur et vérifiez que le ralenti est stable.<br>- Vérifier le voyant moteur : doit s'éteindre après quelques cycles de démarrage<br>- Effacer les codes défaut OBD (P030x) et vérifier qu'ils ne reviennent pas<br>- Ne toucher ni la bobine ni ses câbles moteur tournant : la haute tension peut provoquer un choc grave. Si un arc électrique est visible, couper le contact et faire contrôler l'allumage$qp_txt$),
    ('conseil-689-S7-1771439200332', '689', 'S7', '77f3c3fb14ec8d3c27c37d020d4d944e', 'dcdb89b6065a8b4f2f3e3c4a8bcfbb47',
     'Pièces à contrôler et à remplacer avec la bobine d''allumage',
     $qp_txt$<p>La bobine travaille avec les bougies et leurs câbles. Contrôlez aussi ces pièces pour éviter le retour des ratés du moteur.</p>
<ul>
<li><strong><a href="/pieces/bougie-d-allumage-686.html">Bougies d'allumage</a></strong> : Une bougie usée fait forcer la bobine. Remplacez les bougies en même temps, de préférence sur tous les cylindres.</li>
<li><strong><a href="/pieces/faisceau-d-allumage-685.html">Faisceau d'allumage</a></strong> : Si votre moteur a des fils de bougie, regardez s'ils sont fissurés et si leurs capuchons sont oxydés. Faites mesurer la résistance de chaque fil.</li>
<li><strong><span data-gamme-link="unresolved">Module d'allumage</span></strong> : En panne, il provoque des ratés sur plusieurs cylindres ou coupe l'étincelle. Si une bobine neuve ne règle rien, faites-le contrôler avant d'en changer d'autres.</li>
<li><strong><span data-gamme-link="unresolved">Capteur de position du vilebrequin</span></strong> : Il sert à déclencher l'étincelle au bon moment. Faites-le contrôler si les ratés continuent avec une bobine et des bougies neuves.</li>
<li><strong><span data-gamme-link="unresolved">Connecteur de la bobine</span></strong> : Contrôlez-le avant d'acheter une bobine : un contact oxydé ou un connecteur desserré provoque des ratés par moments.</li>
<li><strong><a href="/pieces/injecteur-3902.html">Injecteur</a></strong> : Un raté sur un seul cylindre peut venir de la bobine ou de l'injecteur. Ne touchez pas à l'allumage. En cas de ratés, ne roulez pas. Faites dépanner la voiture et faites contrôler en atelier la bobine, la bougie et l'injecteur.</li>
</ul>$qp_txt$),
    ('conseil-689-S8-1771509071769', '689', 'S8', 'a33a50f52a8601163694fd1d3b739536', 'b8f4a0221f1c154458b69827e4bec418',
     'Questions fréquentes sur les bobine d''allumage :',
     $qp_txt$<details><summary><b>Bobine d'allumage OE ou adaptable ?</b></summary><p>Privilégiez l'OE ou OES (Bosch, Denso, NGK). Les bobines bas de gamme ont une durée de vie réduite et peuvent</p></details>
<details><summary><b>Comment savoir si ma bobine d'allumage est HS ?</b></summary><p>Raté moteur localisé sur un cylindre, voyant moteur + code P030x, perte de puissance, test à l'ohmmètre hors tolérance.</p></details>
<details><summary><b>Tous les combien changer les bobines d'allumage ?</b></summary><p>Pas de périodicité fixe. Durée de vie 100 000 à 200 000 km. À remplacer uniquement en cas de défaut avéré (test</p></details>
<details><summary><b>Peut-on changer une bobine d'allumage soi-même ?</b></summary><p>Oui, opération simple sur bobines crayon. Débrancher le connecteur, dévisser la vis de fixation, extraire la bobine.</p></details>
<details><summary><b>Quelle erreur éviter avec les bobines d'allumage ?</b></summary><p>Ne pas changer toutes les bobines par précaution (inutile et coûteux). Vérifier l'état des bougies avant de remplacer</p></details>$qp_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM qp_r3_bobine_allumage_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres)
    INTO v_avant, v_apres
    FROM qp_r3_bobine_allumage_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat QP r3_bobine_allumage_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat QP r3_bobine_allumage_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qp_r3_bobine_allumage_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM qp_r3_bobine_allumage_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat QP r3_bobine_allumage_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM qp_r3_bobine_allumage_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, chr(2)) || chr(1) || coalesce(c.sgc_content, chr(2))) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat QP r3_bobine_allumage_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM qp_r3_bobine_allumage_retour)) THEN
    RAISE EXCEPTION 'mandat QP r3_bobine_allumage_retour : une autre colonne a changé';
  END IF;
END
$qp_r3_bobine_allumage_retour$;
