-- =============================================================================
-- Retour de 20261227_seo_r3_support_moteur_texte_corrige_mandat_ov.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- Remet le titre et le texte des dix lignes servis avant ce mandat.

DO $ov_support_moteur_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE ov_support_moteur_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO ov_support_moteur_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('175', '247', 'S1', '45a6298655c32bad443eab330866a048', '1dc8d55f25744598858da8b582852796',
     'Rôle d''un support moteur :',
     $ov_txt$Le rôle d'un <b>support moteur</b> est de supporter le moteur, d'amortir les vibrations et à coups du moteur provenant de son fonctionnement.<br>Généralement le <b>support moteur</b> est constitué de deux matières&nbsp;caoutchouc et métal afin de offreuvoir une action tampon entre le support et l'élément supporté.<br>Les&nbsp;<b>supports moteurs</b>&nbsp;sont situés à gauche et à droite pour bien soutenir le moteur. Il peut être composé de deux parties une partie supérieure et une partie inférieure.&nbsp;<br><br><a href="/reference-auto/support-moteur">En savoir plus : support moteur — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-support-moteur">Bruit Support moteur : causes et diagnostic</a></p>$ov_txt$),
    ('177', '247', 'S2', 'fbe5d0e6b11af480f27a835b40ec2983', '9cea95e3e188b0f24e2954c1f705eb38',
     'Quand changer les support moteur :',
     $ov_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Vibrations excessives ressenties volant habitacle<br>- Caoutchouc support visiblement fissuré affaissé<br>- Bruit sourd ou claquement lors des accélérations<br>- Moteur bouge anormalement ouverture capot<br>- À-coups au passage des vitesses<br>- Plus de 120 000 km ou vibrations au ralenti$ov_txt$),
    ('conseil-247-S3-1771439229646', '247', 'S3', '27a03694311e467893e68a57c7e5cfe9', 'f8e590b48f3b463dbca8bd2f43a0da71',
     'Comment choisir vos support moteur :',
     $ov_txt$Pour choisir les bons support moteur pour votre véhicule :<br>- Identifier la position exacte du support (avant droit, avant gauche, arrière, inférieur)<br>- Vérifier la référence OE sur la pièce d'origine ou dans le catalogue constructeur<br>- Choisir un support de dureté équivalente à l OE (trop souple = vibrations, trop dur = bruit)$ov_txt$),
    ('178', '247', 'S4_DEPOSE', 'fed54a63bffc3a9e7571cf9061ce9203', 'fdbd586bead9e2f6d9060bcb7135bacc',
     'Remplacement du support moteur : étapes de dépose',
     $ov_txt$<p>La dépose d'un support moteur nécessite de soulever et sécuriser préalablement le groupe motopropulseur pour éviter qu'il ne bascule lors du démontage. Prévoir une clé dynamométrique, un cric hydraulique de plancher et une cale bois pour protéger le carter.</p>
<ol>
<li><strong>Lever le véhicule et le placer sur chandelles rigides</strong> aux points de levage constructeur. Ne jamais travailler sous un véhicule soutenu uniquement par un cric hydraulique.</li>
<li><strong>Déposer le cache plastique sous le moteur</strong> (si présent) pour accéder aux fixations inférieures du support et repérer son emplacement exact.</li>
<li><strong>Positionner un cric hydraulique sous le carter moteur</strong> avec une cale en bois entre le cric et la surface du carter pour éviter toute déformation. Monter en pression jusqu'à soulager légèrement le poids du moteur sans le soulever.</li>
<li><strong>Dévisser les vis de fixation côté châssis</strong> (généralement 2 à 3 vis, clé de 16 ou 18 mm). Conserver les vis dans un récipient — elles seront réutilisées ou remplacées selon leur état.</li>
<li><strong>Dévisser la fixation côté moteur</strong> (1 ou 2 vis, couple de serrage plus élevé côté bloc). Sur les supports hydrauliques, cette vis traverse un insert fileté — ne pas forcer si elle résiste, appliquer du dégrippant 15 minutes avant.</li>
<li><strong>Soulever légèrement le moteur</strong> avec le cric (5 à 15 mm) pour dégager le support de ses logements. Ne pas monter trop haut — les durites de refroidissement et les câbles peuvent être mis sous tension.</li>
<li><strong>Extraire le support usé</strong> en notant son orientation et la position des éventuelles rondelles ou entretoises. Photographier l'ensemble avant démontage est une bonne pratique.</li>
<li><strong>Inspecter les filetages et l'état du berceau</strong> — des filetages endommagés doivent être retravaillés au taraud avant montage du support neuf.</li>
</ol>$ov_txt$),
    ('179', '247', 'S4_REPOSE', 'f1d0f485f5a52cef47e581d54ac8bf30', '8f101bd08b368f98c3095bd8f549353e',
     'Repose du support moteur : étapes de remontage',
     $ov_txt$<p>La repose correcte du support moteur conditionne directement l'efficacité de l'intervention. Un support mal aligné ou insuffisamment serré recrée les vibrations dès les premiers kilomètres.</p>
<ol>
<li><strong>Comparer le support neuf avec l'ancien</strong> avant de le monter : vérifier que les points de fixation, la géométrie de l'insert caoutchouc et le profil de la semelle métallique correspondent exactement. Un support légèrement différent peut créer des contraintes angulaires sur l'élastomère.</li>
<li><strong>Positionner le support neuf</strong> en alignant les trous de fixation sur les goujons ou les filetages du berceau. Ne pas forcer si l'alignement n'est pas naturel — monter le cric d'un cran pour ajuster la hauteur du moteur.</li>
<li><strong>Engager toutes les vis à la main</strong> sans les serrer. Vérifier que chaque vis est bien dans son filetage sur au moins 3 tours avant d'utiliser la clé.</li>
<li><strong>Descendre le cric progressivement</strong> pour que le moteur repose naturellement sur le support neuf. Ce transfert de charge progressif aide à centrer le caoutchouc sur ses appuis sans créer de précontrainte angulaire.</li>
<li><strong>Serrer les fixations au couple constructeur</strong> avec la clé dynamométrique : généralement 40 à 60 Nm côté châssis, 60 à 80 Nm côté moteur selon le véhicule. Ne jamais serrer au ressenti sur des pièces antivibratoires — un sous-serrage laisse le support se désolidariser progressivement.</li>
<li><strong>Reposer le cache plastique sous le moteur</strong> et retirer les chandelles avec précaution.</li>
<li><strong>Démarrer le moteur</strong> et observer depuis le compartiment moteur, capot ouvert, l'absence de mouvement anormal du bloc lors d'une accélération franche. Aucun déplacement visible ne doit se produire.</li>
<li><strong>Test routier</strong> : réaliser plusieurs accélérations progressives de 0 à 50 km/h — les vibrations au ralenti et les à-coups au passage des vitesses doivent avoir disparu.</li>
</ol>$ov_txt$),
    ('conseil-247-S5-1771439229697', '247', 'S5', 'ad309bdc5d0460d508f014b65d277daf', '9b24ed02760f6008456182837dcc4591',
     'Erreurs à éviter avec les support moteur :',
     $ov_txt$<p>Le support moteur absorbe les vibrations entre le moteur et le châssis. Un mauvais remplacement peut générer des vibrations persistantes ou compromettre la fixation du groupe motopropulseur.</p>
<ol>
  <li><strong>Remplacement d'un seul support sans vérifier les autres</strong> — quand un support est très usé, les autres le sont souvent aussi car ils compensent → inspecter tous les supports moteur lors de chaque intervention</li>
  <li><strong>Mauvais positionnement du moteur avant serrage du support neuf</strong> — le moteur doit être positionné à la bonne hauteur et alignement avant serrage → utiliser un cric d'atelier pour soutenir et ajuster la position du moteur</li>
  <li><strong>Support de dureté trop différente de l'OE</strong> — un support trop souple génère des vibrations excessives ; trop dur, il transmet les bruits du moteur dans l'habitacle → choisir une référence OE ou OES avec la même dureté Shore</li>
  <li><strong>Oubli de déposer la biellette de reprise de couple en même temps</strong> — la biellette de reprise travaille avec les supports, son usure combinée peut annuler le bénéfice des supports neufs → vérifier l'état de la biellette lors de chaque remplacement de supports</li>
  <li><strong>Couple de serrage insuffisant sur les vis de fixation</strong> — un support mal serré peut se desserrer en roulant, créant un jeu dangereux dans la fixation du moteur → respecter les valeurs de couple constructeur, souvent entre 60 et 100 Nm selon le support</li>
</ol>$ov_txt$),
    ('conseil-247-S6', '247', 'S6', '75b602f348c07c6ca9b1eaba5a32ea6b', '0a26bf7dd1dbec69ffef742efc4608bc',
     'Vérifications après remplacement — Support moteur',
     $ov_txt$<p>Après le remplacement du support moteur, une série de contrôles précis permet de s'assurer que le montage est correct et que les symptômes initiaux ont disparu. Ces vérifications se font moteur froid puis à chaud, en conditions réelles de conduite.</p>
<ul>
<li><strong>Contrôle visuel des fixations</strong> : vérifier que les vis et boulons de fixation du support sont serrés au couple préconisé par le constructeur (typiquement 40 à 80 Nm selon le modèle) — aucun jeu ne doit être perceptible en sollicitant le moteur à la main.</li>
<li><strong>Test de vibrations au ralenti</strong> : démarrer le moteur et laisser tourner au ralenti (750-900 tr/min) — les vibrations transmises à l'habitacle et au volant de direction doivent avoir disparu ou être nettement atténuées par rapport à l'état défectueux.</li>
<li><strong>Vérification du positionnement moteur</strong> : capot ouvert et moteur tournant, observer que le groupe motopropulseur ne bouge plus de manière anormale ni lors des accélérations franche depuis le ralenti, ni lors des rétrogradages.</li>
<li><strong>Test dynamique à l'accélération</strong> : effectuer plusieurs accélérations progressives de 0 à 50 km/h — le bruit sourd ou le claquement caractéristique qui signalait le support défectueux ne doit plus être audible.</li>
<li><strong>Test au passage des vitesses</strong> : vérifier l'absence d'à-coups lors des changements de rapport, en particulier entre les 1ère et 2ème vitesses où les sollicitations en couple sont maximales.</li>
<li><strong>Inspection du caoutchouc neuf</strong> : contrôler visuellement que l'élément en caoutchouc du nouveau support n'est pas pincé, tordu ou mal positionné dans son logement métallique, ce qui provoquerait une usure prématurée.</li>
<li><strong>Vérification des pièces adjacentes</strong> : profiter du remontage pour inspecter visuellement la courroie d'accessoire et la courroie de distribution, dont les fixations et la tension peuvent avoir été perturbées lors de l'intervention.</li>
</ul>$ov_txt$),
    ('conseil-247-S_GARAGE-1774390842598', '247', 'S_GARAGE', 'f64c66af2ee85ea8bc5be8e3aca678de', 'f3f2dcc7c7fca51fc550d2892155030b',
     'Quand confier le remplacement des support moteur à un professionnel :',
     $ov_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$ov_txt$),
    ('conseil-247-S7-1771439229748', '247', 'S7', 'a79fb4930ade0fb1125352bc4eb64713', 'be049e5570648a7b33fe307545222ef8',
     'Pièces à contrôler et à remplacer avec le support moteur',
     $ov_txt$<p>Le moteur est soulevé pour changer le support. Contrôlez ces pièces avant et après le remontage.</p>
<ul>
<li><strong><a href="/pieces/support-de-boite-vitesse-249.html">Support de boîte de vitesses</a></strong> : Contrôlez-le aussi : si un support est affaissé, l'autre travaille davantage.</li>
<li><strong><span data-gamme-link="unresolved">Biellette anti-couple</span></strong> : Elle limite le mouvement du moteur à l'accélération. Remplacez-la si son caoutchouc est fendu.</li>
<li><strong><a href="/pieces/durite-de-refroidissement-475.html">Durites de refroidissement</a></strong> : Après le remontage, vérifiez qu'aucune durite n'est pliée ou fendue et qu'il n'y a pas de fuite.</li>
<li><strong><span data-gamme-link="unresolved">Câbles électriques</span></strong> : Après le remontage, vérifiez qu'aucun câble n'est pincé ou trop tendu.</li>
<li><strong><span data-gamme-link="unresolved">Échappement</span></strong> : Contrôlez le serrage des colliers et l'état du flexible, le tuyau souple de l'échappement.</li>
</ul>$ov_txt$),
    ('conseil-247-S8-1771439229836', '247', 'S8', '657005c3641b0bbdf0241e56de0cc7bd', '1f1c8e16722b69fe5622f8d802eeb34e',
     'Questions fréquentes sur les support moteur :',
     $ov_txt$<details><summary><b>Support moteur OE, OES ou adaptable ?</b></summary><p>Les supports OES (Lemförder, Corteco, Hutchinson) sont de qualité équivalente à l'OE. adaptables (Febi, Meyle) offrent un bon rapport qualité/prix.</p></details>
<details><summary><b>Comment savoir si mon support moteur est HS ?</b></summary><p>Vibrations excessives au ralenti, à-coups au démarrage ou passage de vitesses, bruit sourd en accélération, moteur qui bouge visiblement.</p></details>
<details><summary><b>Tous les combien changer les supports moteur ?</b></summary><p>Pas de périodicité fixe. Durée de vie 100 000 à 200 000 km selon utilisation. À vérifier si vibrations anormales au ralenti.</p></details>
<details><summary><b>Peut-on changer un support moteur soi-même ?</b></summary><p>Possible mais nécessite de soutenir le moteur avec un cric. Attention à ne pas endommager le carter. Prévoir 1 à 2h par support.</p></details>
<details><summary><b>Quelle erreur éviter avec les supports moteur ?</b></summary><p>Ne pas serrer les vis moteur en charge. Serrer au couple moteur soulevé puis reposer. Vérifier l'alignement des autres supports.</p></details>$ov_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM ov_support_moteur_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM ov_support_moteur_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OV support_moteur_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OV support_moteur_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ov_support_moteur_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM ov_support_moteur_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OV support_moteur_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM ov_support_moteur_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OV support_moteur_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM ov_support_moteur_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OV support_moteur_r3_retour : une autre colonne a changé';
  END IF;
END
$ov_support_moteur_r3_retour$;
