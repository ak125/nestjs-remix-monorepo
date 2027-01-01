-- =============================================================================
-- Retour de 20261226_seo_r3_pieces_a_controler_leve_vitre_mandat_ob.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $ob_leve_vitre_retour$
DECLARE
  v_total  constant integer := 2;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE ob_leve_vitre_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ob_leve_vitre_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('conseil-1561-S7-1771439221479', '1561', 'S7', '205d142fc8e0eaf0f60796b4cf40c8d3', '89e07d051ff1ec8de81991399004f125',
     'Erreurs à éviter avec le lève-vitre',
     $ob_txt$<table>
  <thead>
    <tr>
      <th>Erreur fréquente</th>
      <th>Risque</th>
      <th>Correctif</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>Ne pas tester le moteur ni l'interrupteur avant de remplacer le mécanisme complet</td>
      <td>Remplacement inutile et coûteux (80–250 EUR) alors que le fusible ou l'interrupteur est seul en cause</td>
      <td>Tester fusible, interrupteur et moteur séparément. Un bruit de moteur sans mouvement de vitre indique un câble cassé, pas forcément un moteur HS</td>
    </tr>
    <tr>
      <td>Acheter sans vérifier le côté (conducteur/passager) et la position (avant/arrière)</td>
      <td>Mécanisme incompatible — les lève-vitres ne sont pas symétriques et les dimensions diffèrent entre portes avant et arrière</td>
      <td>Identifier précisément : gauche ou droite, avant ou arrière. Consulter la référence constructeur ou la revue technique</td>
    </tr>
    <tr>
      <td>Confondre lève-vitre électrique et lève-vitre mécanique (à manivelle)</td>
      <td>Montage impossible — les systèmes n'utilisent pas les mêmes supports, connecteurs ni points de fixation</td>
      <td>Vérifier le type de lève-vitre d'origine sur le véhicule avant toute commande. Un lève-vitre électrique inclut un moteur intégré ou séparé</td>
    </tr>
    <tr>
      <td>Déposer la garniture de porte sans précaution (forcer les clips plastique)</td>
      <td>Clips cassés non remplaçables facilement — garniture qui claque au roulage, infiltrations d'air et bruit de vent</td>
      <td>Utiliser un outil de démontage clips plastique. Repérer l'emplacement de chaque clip avant dépose. Ne jamais tirer brutalement sur le panneau</td>
    </tr>
    <tr>
      <td>Négliger les joints de vitre lors du remplacement</td>
      <td>Infiltrations d'eau dans la porte, corrosion du moteur et des connecteurs électriques, bruit de vent en roulage</td>
      <td>Inspecter l'état des joints de baie et des joints de lèvre. Les remplacer si collés, fissurés ou décollés lors de l'intervention</td>
    </tr>
    <tr>
      <td>Réutiliser les curseurs et glissières usés sans vérification</td>
      <td>Le nouveau mécanisme force sur des rails dégradés — usure prématurée, grincements persistants, surtension sur le moteur</td>
      <td>Nettoyer les rails de guidage. Graisser avec une graisse compatible caoutchouc. Remplacer curseurs ou glissières si déformés ou corrodés</td>
    </tr>
    <tr>
      <td>Tenter le montage avec la vitre mal positionnée ou non maintenue</td>
      <td>Vitre qui tombe dans la porte pendant l'opération — risque de casse, rayure de la peinture, blessure</td>
      <td>Monter la vitre en position haute et la bloquer avec du scotch large collé sur le montant de porte avant tout démontage du mécanisme</td>
    </tr>
    <tr>
      <td>Ne pas recalibrer (initialisation) le système après remplacement sur véhicules récents avec anti-pincement</td>
      <td>Le module de confort détecte une anomalie et bloque la course de la vitre ou déclenche une erreur OBD</td>
      <td>Après remontage, maintenir l'interrupteur en position haute 5 secondes après la course complète pour réinitialiser le module anti-pincement. Consulter la revue technique du véhicule pour la procédure exacte</td>
    </tr>
  </tbody>
</table>$ob_txt$),
    ('conseil-1561-S5', '1561', 'S5', 'd06dba8574732d3bc48142793f52415b', 'a21d0f8a81edc223fb023a6984fe2106',
     'Erreurs à éviter avec les lève-vitre :',
     $ob_txt$<p>Le lève-vitre électrique est une pièce mécanique et électronique dont le mauvais remplacement peut bloquer définitivement la vitre ou endommager le vitrage.</p>
<ol>
  <li><strong>Montage d'un lève-vitre de mauvaise portière (avant/arrière, gauche/droite)</strong> — les mécanismes ne sont pas interchangeables entre portières → vérifier impérativement la position exacte (AV gauche, AR droite, etc.) avant la commande</li>
  <li><strong>Oubli d'initialiser le lève-vitre électronique après remplacement</strong> — certains véhicules nécessitent une procédure d'apprentissage de fin de course → effectuer la procédure décrite dans la notice du fabricant ou le manuel constructeur</li>
  <li><strong>Vitre non solidarisée correctement sur le mécanisme</strong> — une vitre qui se désolidarise du lève-vitre tombe dans la portière → s'assurer que les clips ou la colle de fixation de vitre sont en bon état</li>
  <li><strong>Mauvais couple sur les boulons de fixation du mécanisme dans la portière</strong> — un mécanisme mal fixé vibre et fait du bruit → se référer aux valeurs constructeur pour les vis de fixation</li>
  <li><strong>Réutilisation du moteur électrique usagé sur un mécanisme neuf</strong> — un moteur en fin de vie va rapidement forcer sur le nouveau mécanisme → remplacer moteur et mécanisme ensemble si le moteur est d'usure douteuse</li>
</ol>$ob_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ob_leve_vitre_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ob_leve_vitre_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OB leve_vitre_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OB leve_vitre_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ob_leve_vitre_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ob_leve_vitre_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OB leve_vitre_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ob_leve_vitre_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OB leve_vitre_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ob_leve_vitre_retour)) THEN
    RAISE EXCEPTION 'mandat OB leve_vitre_retour : une autre colonne a changé';
  END IF;
END
$ob_leve_vitre_retour$;
