-- =============================================================================
-- Retour de 20261227_seo_r3_galet_tendeur_accessoire_texte_corrige_mandat_pk.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_galet_tendeur_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_galet_tendeur_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_galet_tendeur_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('251', '310', 'S2', 'b4cde2d9666cb2fa0cf0e61c776bb1e2', 'd824d69be6073284144220fbd27be0bc',
     'Quand changer les galet tendeur de courroie d''accessoire :',
     $pk_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Sifflement de la courroie<br>- Bruit de roulement côté accessoires<br>- Courroie qui patine témoin batterie<br>- Galet qui ne bouge plus tendeur bloqué<br>- Vibrations dans le moteur<br>- Bruit de claquement courroie détendue<br>- Courroie qui saute de son logement$pk_txt$),
    ('conseil-310-S_GARAGE-1772504556390', '310', 'S_GARAGE', '9a8e44103c409b6c26c4ffd64b1430e0', 'fce5d7eb2fd42aa374f0b99b78b34d5f',
     'Quand confier le remplacement des galet tendeur de courroie d''accessoire à un professionnel :',
     $pk_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$pk_txt$),
    ('conseil-310-S6', '310', 'S6', 'a4c06f6e68e8cc00df848877b952685f', '95000d85f456be6e8b38fbffc5cafb46',
     'Vérifications après remplacement — Galet tendeur de courroie d''accessoire',
     $pk_txt$<p>Une fois le galet tendeur de courroie d'accessoire #LinkGamme_10# remplacé, effectuez ces contrôles avant de remettre le véhicule en circulation. La courroie d'accessoire entraîne des organes vitaux (alternateur #LinkGamme_4#, pompe de direction, compresseur de climatisation #LinkGamme_447#) : un montage insuffisamment vérifié peut conduire à une immobilisation rapide.</p>
<ul>
<li><strong>Contrôle visuel de la tension courroie :</strong> la courroie ne doit pas présenter de jeu excessif ni être trop tendue. Sur la branche libre la plus longue, une pression du pouce doit engendrer une flexion de 5 à 10 mm maximum selon les préconisations constructeur — au-delà, le tendeur est mal positionné.</li>
<li><strong>Vérification du couple de serrage :</strong> confirmer que l'axe du galet est serré au couple constructeur (généralement 20 à 50 N·m selon le moteur). Un boulon insuffisamment serré provoque un desserrage et une dérive de la courroie à chaud.</li>
<li><strong>Test au démarrage — écoute sonore :</strong> démarrer le moteur et laisser tourner au ralenti 2 minutes. Aucun sifflement, aucun couinement ni bruit de roulement ne doit être audible côté accessoires. Un bruit persistant indique un problème d'alignement ou un galet défectueux.</li>
<li><strong>Contrôle visuel courroie après 5 minutes de fonctionnement :</strong> stopper le moteur, vérifier que la courroie n'a pas déjaugé de son logement, que les nervures sont bien engagées sur toutes les poulies et que le galet ne présente pas de jeu latéral perceptible à la main.</li>
<li><strong>Contrôle de la charge alternateur :</strong> mesurer la tension de charge au voltmètre — entre 13,8 V et 14,4 V moteur tournant. Une valeur hors de cette plage signale que la courroie patine ou que l'alternateur n'est pas correctement entraîné.</li>
<li><strong>Vérification des pièces associées :</strong> inspecter l'état du galet enrouleur, de la poulie d'alternateur et de la poulie de vilebrequin. Un composant adjacent usé peut transmettre des vibrations à la nouvelle courroie et provoquer une usure prématurée.</li>
<li><strong>Second contrôle à froid (30 minutes après arrêt) :</strong> revérifier que le boulon de fixation du tendeur est toujours correctement serré et qu'aucune trace d'échauffement anormal n'est visible sur le galet, la courroie ou les surfaces de contact.</li>
</ul>$pk_txt$),
    ('conseil-310-S7-1771439217415', '310', 'S7', '46ae1c2a225ea903bf51e9e6b5c2e4a0', 'e271dddf16212f86300b8bc8f43303df',
     'Pièces à contrôler et à remplacer avec les galet tendeur de courroie d''accessoire :',
     $pk_txt$- <b><a href="/pieces/alternateur">alternateur</a></b><br>- <b><a href="/pieces/compresseur-de-climatisation">compresseur de climatisation</a></b><br>- <b><a href="/pieces/courroie-d-accessoire">courroie d'accessoire</a></b><br>- <b><a href="/pieces/galet-enrouleur-de-courroie-d-accessoire">galet enrouleur de courroie d'accessoire</a></b><br>- <b><a href="/pieces/pompe-de-direction-assistee">pompe de direction assistée</a></b><br>- <b><a href="/pieces/poulie-d-alternateur">poulie d'alternateur</a></b><br>- <b><a href="/pieces/poulie-vilebrequin">poulie vilebrequin</a></b>$pk_txt$),
    ('conseil-310-S5-1771439217361', '310', 'S5', '96a55cdd3cba0c877937e7eda4460f57', 'ff1a6c2a6b7a734181b67fa30d54edd9',
     'Erreurs à éviter avec les galet tendeur de courroie d''accessoire :',
     $pk_txt$<p>Le galet tendeur de courroie d'accessoire est souvent remplacé seul alors que la courroie et la poulie sont aussi en fin de vie. Voici les erreurs à éviter lors de cette intervention.</p>
<ol>
  <li><strong>Remplacement du galet seul sans changer la courroie d'accessoire</strong> — une courroie usée peut casser peu après sur un galet neuf, entraînant la perte de l'alternateur, de la direction assistée et de la pompe à eau sur certains moteurs → remplacer galet et courroie en même temps</li>
  <li><strong>Mauvaise tension de la courroie après réglage du galet</strong> — une courroie trop tendue accélère l'usure du galet et des roulements d'accessoires ; trop lâche, elle glisse et siffle → vérifier la tension à la main ou avec un tensiomètre selon la méthode constructeur</li>
  <li><strong>Confusion entre galet tendeur et galet enrouleur</strong> — les deux galets ont des rôles différents et ne sont pas interchangeables → le galet tendeur est mobile (à ressort ou réglable), le galet enrouleur est fixe</li>
  <li><strong>Montage d'un galet sans respecter le sens de rotation de la gorge</strong> — certains galets ont une gorge profilée directionnelle → vérifier le sens de montage indiqué par le fabricant</li>
  <li><strong>Oubli de vérifier l'état des poulies d'accessoires lors du remplacement</strong> — une poulie d'alternateur ou de compresseur oxydée accélère l'usure du nouveau galet → inspecter toutes les poulies à chaque remplacement de galet</li>
</ol>$pk_txt$),
    ('252', '310', 'S4_DEPOSE', '0c2ad45e349560194288f14f2fe1371c', 'c3ed013611e805c10a020a579694232c',
     'Diagnostic des galet tendeur de courroie d''accessoire :',
     $pk_txt$<b>Procédure de diagnostic d'un galet tendeur :</b><br><br><b>1. Contrôle visuel moteur arrêté :</b><br>- Vérifier l'état de la courroie : fissures, glaçage, flancs usés.<br>- Vérifier que le galet tourne librement à la main — il ne doit pas gripper ni avoir de jeu axial.<br>- Rechercher des traces de poussière noire (usure roulement).<br><br><b>2. Test de tension :</b><br>- Appuyer sur le brin le plus long de la courroie : la flèche ne doit pas dépasser 10-15 mm. Au-delà, le tendeur ne fait plus son travail.<br>- Sur les tendeurs automatiques : vérifier que le ressort rappelle bien le galet en position.<br><br><b>3. Test sonore moteur tournant :</b><br>- Sifflement aigu = courroie qui patine (tension insuffisante).<br>- Grondement sourd = roulement du galet usé.<br>- Utiliser un stéthoscope mécanique sur le galet pour isoler le bruit.<br><br><b>4. Test de rotation :</b><br>- Déposer la courroie et faire tourner le galet seul. Il doit tourner silencieusement, sans point dur ni jeu radial.$pk_txt$),
    ('conseil-310-S8-1771439217507', '310', 'S8', '00d463891c8f96aa5d1fe4a4d60d7cdd', '3dec5caebb68ef1a6aebeb1e25bab455',
     'Questions fréquentes sur les galet tendeur de courroie d''accessoire :',
     $pk_txt$<details><summary><b>Comment savoir si le tendeur est HS ?</b></summary><p>Vérifiez s'il bouge librement (ressort interne). Un tendeur bloqué ne compense plus l'usure de la courroie. Bruit de roulement = roulement HS.</p></details>
<details><summary><b>Peut-on changer le galet sans la courroie ?</b></summary><p>Oui si la courroie est récente. Mais généralement, on change les deux ensemble car l'accès est le même.</p></details>
<details><summary><b>Tendeur manuel ou automatique ?</b></summary><p>La plupart des véhicules modernes ont un tendeur automatique à ressort. Les anciens ont un tendeur manuel à régler.</p></details>
<details><summary><b>Quelles sont les erreurs fréquentes à éviter ?</b></summary><p>Forcer sur un tendeur automatique. Mal positionner le tendeur au remontage. Ignorer le bruit de roulement.</p></details>
<details><summary><b>Comment faire un diagnostic rapide ?</b></summary><p>Tendeur qui ne bouge pas → ressort cassé ou galet grippé. Bruit de roulement → galet à changer. Courroie détendue → vérifier tendeur en premier.</p></details>$pk_txt$),
    ('249', '310', 'S1', '252263138435ecde4f28a003e8a22ca8', '0ee9b503977de32c064e60728c502bdc',
     'Rôle d''un galet tendeur d''accessoires :',
     $pk_txt$Le rôle du <b>galet tendeur</b>&nbsp;<b>d'accessoires</b> est assuré la tension de la courroie et réduire les vibrations. Le réglage de la tension de la courroie se fait manuellement ou automatiquement suivant le type du <b>galet tendeur</b>.<br>Il existe deux types de <b>galet tendeur</b>&nbsp;:<br>- <b>Galet tendeur</b> mécanique est composé d'un ressort de torsion et d'éléments de friction.<br>- <b>Galet tendeur</b> hydraulique est composé d'un ressort de compression et d'un circuit hydraulique où un fluide est forcé par un orifice calibré<br><br><a href="/reference-auto/galet-tendeur-de-courroie-d-accessoire">En savoir plus : galet tendeur de courroie d'accessoire #LinkGamme_10# — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-galet-tendeur-de-courroie-d-accessoire">Bruit Galet tendeur de courroie d'accessoire : causes et diagnostic</a></p>$pk_txt$),
    ('253', '310', 'S4_REPOSE', '06097a3f546adc666e0e3d88e39b1fc5', '4b1a689beb8784fb41c12299c588c80e',
     'Remontage d''un galet tendeur d''accessoires :',
     $pk_txt$- Vérifiez que le galet tendeur neuf est identique à celui démonté.<br>- Remplacez la courroie d'accessoires.<br>- Remontez le galet tendeur.<br>- Serrez la fixation du galet tendeur.<br>- Mettre en place la courroie d'accessoires en respectant le cheminement.<br>- Rebranchez la batterie.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/galet-tendeur-de-courroie-d-accessoire">fiche technique Galet tendeur de courroie d'accessoire #LinkGamme_10#</a>.</p>$pk_txt$),
    ('conseil-310-S3-1771439217320', '310', 'S3', 'b2be80621ef81632536be0b81255e4b4', '689c088ab6c01faa52caae2cddb1d398',
     'Comment choisir vos galet tendeur de courroie d''accessoire :',
     $pk_txt$<p>Le galet tendeur maintient la tension de la courroie d'accessoire constante quel que soit le régime moteur. Un galet défaillant — roulement grippé ou bras de tendeur bloqué — provoque un relâchement de courroie qui peut endommager l'alternateur, le compresseur de climatisation ou la pompe de direction assistée.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><strong>Marque et modèle du véhicule</strong> — la référence garantit le type de tendeur (automatique ou fixe) et les dimensions du roulement</li>
  <li><strong>Motorisation et équipements</strong> — la configuration des accessoires entraînés détermine le type de galet</li>
  <li><strong>Remplacer avec la courroie d'accessoire</strong> — un galet neuf sur une courroie usée ou une courroie neuve sur un galet usé compromet la durée de vie de l'ensemble</li>
  <li><strong>Type de tendeur</strong> — automatique à ressort ou fixe (avec vis de réglage) selon la conception d'origine</li>
  <li><strong>Vérifier le galet enrouleur</strong> — s'il est présent sur votre circuit, le remplacer simultanément</li>
  <li><strong>Ne pas confondre</strong> avec le galet tendeur de courroie de distribution, qui concerne un circuit différent et critique</li>
</ul>

<h4>Marques recommandées</h4>
<ul>
  <li><strong>Premium :</strong> Gates, Continental/Contitech — fabricants de référence pour les kits d'accessoires moteur</li>
  <li><strong>Standard :</strong> Dayco, SKF, INA — qualité OES pour la grande majorité des applications</li>
  <li><strong>Budget :</strong> Ridex — adaptables, vérifier le type de tendeur et les dimensions avant commande</li>
</ul>

$pk_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_galet_tendeur_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_galet_tendeur_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PK galet_tendeur_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_galet_tendeur_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_galet_tendeur_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_galet_tendeur_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_galet_tendeur_r3_retour)) THEN
    RAISE EXCEPTION 'mandat PK galet_tendeur_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_galet_tendeur_r3_retour$;
