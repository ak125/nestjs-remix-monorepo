-- =============================================================================
-- Retour de 20261227_seo_r3_contacteur_de_feu_de_recul_texte_corrige_mandat_ot.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_contacteur_recul_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_contacteur_recul_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_contacteur_recul_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('478', '807', 'S1', '8416722abaf5ae2261d6daaa98c69859', '3513f1cc9957bd4c5e88e1db0b9e689c',
     'Rôle et fonctionnement : contacteur de feu de recul',
     $ot_txt$<p>Le <b>contacteur de feu de recul</b> est un interrupteur électromécanique vissé dans le carter de la boîte de vitesses. Son rôle est de détecter le passage en marche arrière et d'alimenter électriquement les feux de recul blancs situés à l'arrière du véhicule. Ces feux blancs signalent aux autres usagers que le véhicule recule — leur fonctionnement est exigé au contrôle technique et imposé par le Code de la Route.</p>
<p>Sur les boîtes de vitesses manuelles, le contacteur est actionné mécaniquement par la fourchette de marche arrière ou par la tige de sélection : lorsque la marche arrière est engagée, une came ou un ergot déplace le piston du contacteur, ferme le circuit électrique et alimente les ampoules ou les LEDs des feux de recul. Sur les boîtes automatiques, le signal est généralement fourni par un capteur de position de sélecteur (PRNDL), et le contacteur physique est intégré dans le boîtier de levier ou dans le module de transmission.</p>
<p>Trois catégories de contacteurs coexistent selon les technologies de boîte :</p>
<ul>
<li><b>Contacteur mécanique fileté</b> : le plus répandu sur les boîtes manuelles. Corps métallique vissé dans le carter de boîte (M16x1.5, M18x1.5 selon les marques), piston interne actionné mécaniquement. Pièce peu coûteuse, facilement remplaçable. Son joint d'étanchéité empêche les fuites d'huile de boîte.</li>
<li><b>Contacteur hydraulique</b> : utilisé sur certaines boîtes où la pression hydraulique interne commande le signal électrique lors de l'engagement de la marche arrière. Moins courant, plus délicat à remplacer.</li>
<li><b>Contacteur pneumatique</b> : présent sur certaines transmissions lourdes (véhicules utilitaires, boîtes robotisées). La variation de pression d'air commande le signal électrique.</li>
</ul>
<p>Le contacteur joue également un rôle secondaire sur les véhicules modernes : sur les voitures équipées d'une caméra de recul, le signal du contacteur déclenche l'affichage de l'image sur l'écran central. Sur les véhicules avec radar de stationnement arrière (PDC), ce signal active les capteurs ultrasoniques. Une défaillance du contacteur coupe donc simultanément les feux de recul, la caméra et les radars.</p>$ot_txt$),
    ('479', '807', 'S2', '5b8f2daeefeb449d4faa927b5b257e77', 'f5e728841707aa10521dda7d31a59541',
     'Quand changer les contacteur de feu de recul :',
     $ot_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Feux recul allument plus marche<br>- Feux de recul toujours allumés moteur démarré<br>- Fuite huile visible niveau contacteur<br>- Camera de recul inactive car contacteur défaillant<br>- Odeur huile boîte vitesses autour<br>- Claquement bruit passage marche arrière<br>- Difficulté enclencher marche arrière contacteur<br>- Contacteur place depuis plus contrôle$ot_txt$),
    ('conseil-807-S3-1771439242920', '807', 'S3', '8725c831e14a315b01b550a409f36de4', '41213008d9abebc0566d4746a21f9226',
     'Comment choisir vos contacteur de feu de recul :',
     $ot_txt$Pour choisir les bons contacteur de feu de recul pour votre véhicule :<br>- Renseignez marque, modèle, type puis comparez références et dimensions. Validez ensuite les contraintes de compatibilité pour confirmer Contacteur feu de recul.<br>- Vérifier le type d'ampoule (H1, H4, H7, LED, xénon) compatible avec le véhicule<br>- Respecter la puissance et le culot exact de l'ampoule d'origine<br>- Choisir des ampoules homologuées pour la circulation routière$ot_txt$),
    ('480', '807', 'S4_DEPOSE', '26fb4f79ac48c252fbca0bbe7763e855', '29fc44e87f0722df4c0ae8692299a53e',
     'Démontage d''un contacteur des feux de recul :',
     $ot_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/contacteur-de-feu-de-recul">fiche technique Contacteur de feu de recul #LinkGamme_292#</a> pour connaître les spécifications.</p>
- <b>Débranchez la batterie</b>.<br>- Levez et calez le véhicule si nécessaire.<br>- Dans certain véhicule le <b>contacteur de feux de recul</b> est accessible parla partie moteur dans ce cas il faudra démontez toutes les pièces pour faciliter l'accès (le boîtier du <b><a href="/pieces/filtre-a-air-8.html">filtre à air #LinkGamme_8#</a></b>, la <b>batterie</b>, le bac de la batterie…).<br>- Localisez l'emplacement du <b>contacteur des feux de recul</b>.<br>- Débranchez le connecteur électrique du <b>contacteur des feux de recul</b>.<br>- A l'aide d'une clé appropriée dévissez le <b>contacteur des feux de recul</b> dans le sens antihoraire.<br>- Retirez le <b>contacteur des feux de recul</b>.$ot_txt$),
    ('481', '807', 'S4_REPOSE', 'ab34544a8adf9f50e11a630c13aba104', '176a130477fa253b0c4d1e06bf657653',
     'Repose et remontage : contacteur de feu de recul',
     $ot_txt$<ul>
<li><strong>Vérifier la compatibilité du contacteur neuf avant la pose</strong> : comparer le contacteur neuf avec celui déposé — filetage (M16x1.5 ou M18x1.5 le plus courant), longueur totale du corps, nombre de broches du connecteur et type de connecteur. Un contacteur de dimension différente ne s'engage pas correctement dans le taraudage de la boîte et ne commande pas le circuit correctement.</li>
<li><strong>Contrôler l'état des ampoules de feux de recul</strong> : avant de visser le contacteur neuf, tester les deux ampoules de feux de recul. Si l'ancien contacteur était en court-circuit (feux restés allumés en permanence), les ampoules ont pu être grillées par la surchauffe. Remplacer les deux ampoules simultanément si l'une est grillée.</li>
<li><strong>Préparer le joint d'étanchéité neuf</strong> : déposer l'ancien joint du taraudage si il est resté en place. Appliquer une fine couche de pâte d'étanchéité compatible huile de boîte (cuivre ou silicone) sur le joint neuf si aucun joint n'est fourni avec le contacteur. Ne jamais remonter sans joint — une fuite d'huile de boîte au niveau du contacteur peut entraîner un niveau d'huile insuffisant et une destruction de la boîte.</li>
<li><strong>Engager le contacteur neuf à la main</strong> : visser à la main sur les premiers filets pour s'assurer que le filetage s'engage correctement (pas de vissage en force). Serrer progressivement avec la clé adaptée (clé à douille ou clé à fourche). Couple de serrage : généralement entre 15 et 25 N.m selon le modèle — s'en tenir aux préconisations constructeur. Un serrage excessif sur un carter en aluminium risque de fissurer le logement ou d'arracher le filetage.</li>
<li><strong>Rebrancher le connecteur électrique</strong> : clipser le connecteur jusqu'au clic de verrouillage franc. Tirer légèrement sur le câble après clipsage pour confirmer le verrouillage. Un connecteur mal verrouillé provoque des intermittences à chaud ou lors de vibrations.</li>
<li><strong>Remonter les pièces d'accès démontées</strong> : protections sous-caisse, garde-boue si déposé, cache moteur. Rebrancher la batterie, borne positive en premier.</li>
<li><strong>Mettre le contact et tester immédiatement</strong> : passer en marche arrière. Les deux feux de recul doivent s'allumer simultanément. Repasser en neutre : les feux doivent s'éteindre. Vérifier également que la caméra de recul et les capteurs de stationnement s'activent si le véhicule en est équipé.</li>
</ul>$ot_txt$),
    ('conseil-807-S5-1771439206760', '807', 'S5', '5ca47774b4692a0520606d82dc969452', 'fbdb5330a497107e00590a86b39ffc1c',
     'Erreurs à éviter avec les contacteur de feu de recul :',
     $ot_txt$<p>Lors du remplacement d'un contacteur de feu de recul, voici les erreurs fréquentes :</p>
<ol>
<li><strong>Ne pas vérifier l'ampoule et le fusible avant de remplacer le contacteur</strong> — La panne de feu de recul est le plus souvent causée par une ampoule grillée ou un fusible fondu. Remplacer le contacteur sans vérifier ces points simples est une erreur coûteuse et inutile → Vérifier d'abord l'ampoule et le fusible du circuit de recul avant de diagnostiquer le contacteur.</li>
<li><strong>Monter un contacteur avec un filetage incompatible</strong> — Le contacteur se visse dans le carter de boîte de vitesses ou de pont. Un filetage incorrect entraîne une fuite d'huile ou une installation impossible → Vérifier le pas et le diamètre du filetage du contacteur d'origine avant commande.</li>
<li><strong>Déposer le contacteur sans recueillir l'huile qui s'écoule</strong> — La dépose du contacteur provoque un écoulement d'huile de boîte de vitesses → Placer un bac de récupération sous le contacteur et compenser le niveau d'huile après montage.</li>
<li><strong>Sous-serrer le contacteur et provoquer une fuite d'huile</strong> — Le contacteur doit être serré correctement pour assurer l'étanchéité dans le carter de boîte → Serrer au couple recommandé (à vérifier selon le véhicule) sans forcer pour ne pas détériorer le filetage aluminium.</li>
<li><strong>Confondre contacteur de recul et interrupteur de frein</strong> — Ces deux contacteurs ont des fonctions distinctes et des positions différentes. Lire le code défaut et identifier la position avant commande.</li>
</ol>$ot_txt$),
    ('conseil-807-S6-20260301', '807', 'S6', '95ae5452af141960ed18b5ccaf12b4c5', 'e13ba2a91c541d806db4e7d87457c69a',
     'Vérifications après remplacement : contacteur de feu de recul',
     $ot_txt$<p>Le contacteur de feu de recul est une pièce électrique simple à poser mais qui implique une ouverture du carter de boîte. Les vérifications post-montage portent sur trois axes : fonctionnement électrique, étanchéité mécanique et validation des systèmes associés.</p>
<ul>
<li><strong>Test immédiat du fonctionnement électrique des feux de recul</strong> : mettre le contact, passer la marche arrière avec le pied sur la pédale de frein (boîte automatique) ou en manœuvrant la boîte (boîte manuelle). Les deux feux de recul doivent s'allumer simultanément, avec la même intensité lumineuse. Un seul feu allumé indique que l'ampoule de l'autre côté est défaillante — le contacteur fonctionne correctement mais une ampoule est grillée. Repasser en neutre ou point mort : les feux doivent s'éteindre immédiatement.</li>
<li><strong>Test de l'étanchéité au joint d'huile de boîte</strong> : démarrer le moteur et laisser tourner 5 à 10 minutes pour mettre la boîte à température. Inspecter la zone du contacteur avec une lingette propre — toute trace d'huile ATF (rouge) ou d'huile de boîte manuelle (brun/or) indique une fuite au joint. Serrer légèrement si la fuite est minime (1/8 de tour maximum), ou déposer et revisser avec un joint neuf si la fuite persiste.</li>
<li><strong>Vérification du couple de serrage</strong> : si la clé dynamométrique n'a pas été utilisée lors de la pose, contrôler que le contacteur n'est pas trop lâche (risque de fuite) ni trop serré (risque de fissure du carter). Le couple correct est généralement de 15 à 25 N.m selon le modèle.</li>
<li><strong>Contrôle du connecteur électrique</strong> : tirer légèrement sur le câble du connecteur pour confirmer que le verrouillage est actif. Faire vibrer le câble manuellement pendant que quelqu'un surveille les feux de recul allumés — une intermittence lors de la vibration indique un connecteur mal clipsé ou des contacts oxydés.</li>
<li><strong>Vérification des systèmes associés</strong> : sur les véhicules équipés d'une caméra de recul, vérifier que l'image apparaît sur l'écran central lors du passage en marche arrière. Sur les véhicules avec radar de stationnement arrière (PDC), confirmer que les bips sonores et l'affichage s'activent bien. Un contacteur correctement posé déclenche ces deux fonctions automatiquement.</li>
<li><strong>Dix cycles de marche arrière consécutifs</strong> : passer dix fois consécutivement entre la marche arrière et le point mort (boîte manuelle) ou le neutre (boîte automatique) en observant les feux de recul à chaque cycle. Les feux doivent réagir instantanément sans délai ni intermittence, ce qui valide le bon positionnement du piston du contacteur dans son logement et l'absence d'oxydation sur les contacts.</li>
</ul>$ot_txt$),
    ('conseil-807-S_GARAGE-1775229738823', '807', 'S_GARAGE', 'ca4505f055420325f2497d4ce38e4d27', '0b2fadc6f51dc95da7862dfd86cb7204',
     'Quand confier le remplacement des contacteur de feu de recul à un professionnel :',
     $ot_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$ot_txt$),
    ('conseil-807-S7-1771439206810', '807', 'S7', '1d9434c3f27bbb2b90d33d9430070042', 'ec622fe6d0b4af1e8a03b7d8ea28c4e9',
     'Pièces à contrôler et à remplacer avec les contacteur de feu de recul :',
     $ot_txt$- <b><a href="/pieces/ampoule-feu-arriere">ampoule feu arrière</a></b><br>- <b><a href="/pieces/commande-d-eclairage">commande d'éclairage</a></b><br>- <b><a href="/pieces/feu-arriere">feu arrière</a></b><br>- <b><a href="/pieces/feu-avant">feu avant</a></b><br>- <b><a href="/pieces/feu-clignotant">feu clignotant</a></b>$ot_txt$),
    ('conseil-807-S8-1771439242999', '807', 'S8', 'da00d2be8dc84cf46bdbf1c4014bba0b', 'fc4444766faf2f30793b547ae3877a06',
     'Questions fréquentes sur les contacteur de feu de recul :',
     $ot_txt$<details><summary><b>Contacteur de feu de recul OE ou adaptable ?</b></summary><p>Les contacteurs OES (Hella, FAE) ou adaptables de qualité conviennent. Vérifiez le type de filetage et le connecteur. Pièce peu coûteuse, privilégiez la qualité.</p></details>
<details><summary><b>Comment savoir si mon contacteur de recul est HS ?</b></summary><p>Feux de recul qui ne s'allument jamais, feux qui restent allumés en permanence, feux intermittents. Tester avec un multimètre (continuité en marche arrière).</p></details>
<details><summary><b>Tous les combien changer le contacteur de recul ?</b></summary><p>Pas de périodicité fixe. Durée de vie très variable. À remplacer si les feux de recul ne fonctionnent plus après vérification ampoule et fusible.</p></details>
<details><summary><b>Peut-on changer le contacteur de recul soi-même ?</b></summary><p>Oui, opération simple. Localiser le contacteur sur la boîte (fil électrique), débrancher, dévisser (attention à la fuite d'huile de boîte), revisser le neuf. 15-30 min.</p></details>
<details><summary><b>Quelle erreur éviter avec le contacteur de recul ?</b></summary><p>Prévoir un joint neuf si fourni. Avoir un récipient pour l'huile qui peut couler. Serrer au couple pour éviter les fuites. Vérifier le niveau d'huile de boîte après.</p></details>$ot_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_contacteur_recul_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_contacteur_recul_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OT contacteur_recul_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OT contacteur_recul_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_contacteur_recul_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_contacteur_recul_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OT contacteur_recul_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_contacteur_recul_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OT contacteur_recul_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_contacteur_recul_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OT contacteur_recul_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_contacteur_recul_r3_retour$;
