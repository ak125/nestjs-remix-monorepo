-- =============================================================================
-- Retour de 20261227_seo_r3_poulie_d_arbre_a_came_texte_corrige_mandat_pp.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_poulie_arbre_a_came_r3_retour$
DECLARE
  v_total  constant integer := 10;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_poulie_arbre_a_came_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_poulie_arbre_a_came_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('521', '1067', 'S1', '939bf12b8d695bc417753d7afd90f982', 'c3813db5918bd0bb86ac3047957298eb',
     'Rôle d''une poulie d''arbre à cames :',
     $pp_txt$Le rôle de la <b>poulie d'arbre à cames</b> est de transformer le mouvement du vilebrequin à travers la <b><a href="/pieces/courroie-de-distribution-306.html">courroie de distribution #LinkGamme_306#</a></b> ou la <b><a href="/pieces/chaine-de-distribution-1123.html">chaîne de distribution #LinkGamme_1123#</a></b> à l'arbre à cames pour commander l'ouverture et la fermeture des <b><a href="/pieces/soupape-d-admission-1269.html">soupapes d'admission</a></b> et des <b><a href="/pieces/soupape-d-echappement-1270.html">soupapes d'échappement</a></b>.<br>Une&nbsp;<b>poulie d'arbre à cames</b>&nbsp;est sous forme d'une roue dentée composée de plusieurs dents ou se fixe la courroie ou la chaîne de distribution pour mettre en mouvement les <b><a href="/pieces/arbre-a-came-566.html">arbres à cames</a></b> après le démarrage du moteur. Le nombre des&nbsp;<b>poulies d'arbre à cames</b> ça change d'un moteur à autre selon le nombre d'arbre à cames.<br>Un moteur peut comporter soit un ou deux ou quatre arbre à cames puisque sa dépend de nombres de soupapes au niveau du moteur par exemple un moteur V6 comporte 4 arbre à cames.<br><br><a href="/reference-auto/poulie-d-arbre-a-came">En savoir plus : poulie d'arbre à came #LinkGamme_566# — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-poulie-d-arbre-a-came">Bruit Poulie d'arbre à came : causes et diagnostic</a></p>$pp_txt$),
    ('523', '1067', 'S2', '3b2c3016740d876be44cb2bcd6c7651a', '76d174da95c138db70f4df9fece83c48',
     'Quand changer les poulie d''arbre à came :',
     $pp_txt$Ne pas attendre la panne complète pour intervenir.<br><b>Symptômes d'usure :</b><br>- Bruit de claquement au niveau de la culasse<br>- Perte de puissance progressive<br>- Moteur qui cale au ralenti<br>- Fumée anormale à l'échappement<br>- Voyant moteur allume codes calage<br>- Distribution à remplacer selon carnet d'entretien$pp_txt$),
    ('conseil-1067-S3-1771509162517', '1067', 'S3', 'f1bb29a60a14bd8d77b6af28775c7331', '444a52409f180a4e22c756d328f784be',
     'Comment choisir vos poulie d''arbre à came :',
     $pp_txt$<p>La poulie d'arbre à cames synchronise la rotation de l'arbre à cames avec le vilebrequin via la courroie de distribution. Un mauvais choix de référence — nombre de dents ou profil de dent incorrect — compromet le calage de la distribution et risque la casse moteur par interférence pistons-soupapes. C'est une pièce à remplacer dans le cadre du kit de distribution complet.</p>

<h4>Critères de sélection</h4>
<ul>
  <li><strong>Marque et modèle du véhicule</strong> — la référence exacte garantit le nombre de dents et le profil de denture correspondant à la courroie d'origine</li>
  <li><strong>Code moteur</strong> — deux motorisations identiques en cylindrée peuvent avoir des calages différents</li>
  <li><strong>Remplacer dans le kit de distribution complet</strong> — courroie, galets et poulie à remplacer ensemble pour garantir la synchronisation</li>
  <li><strong>Poulie à calage variable (VVT)</strong> — sur les moteurs à distribution variable, vérifier la compatibilité avec le système de phasage hydraulique</li>
  <li><strong>Ne pas réutiliser les pièces démontées</strong> — une poulie ayant subi une dépose ne doit pas être remontée</li>
  <li><strong>Respecter le couple de serrage</strong> — à vérifier selon les recommandations constructeur, car la vis de poulie est souvent à utilisation unique</li>
</ul>

<h4>Marques recommandées</h4>
<ul>
  <li><strong>Premium :</strong> Gates, Continental/Contitech — référence en distribution, fournisseurs OE des constructeurs</li>
  <li><strong>Standard :</strong> Dayco, SKF, INA — kits de distribution complets de qualité OES</li>
  <li><strong>Budget :</strong> Ridex — adaptables, vérifier impérativement le nombre de dents avant commande</li>
</ul>

$pp_txt$),
    ('524', '1067', 'S4_DEPOSE', 'fbe2266ddfb407174ebd8b7b92a88635', 'e2928989d970e034a1dbd23138b80c36',
     'Démontage d''une poulie d''arbre à cames :',
     $pp_txt$<ol>
<li><strong>Immobiliser le véhicule et préparer l'intervention</strong> — Serrer le frein à main, caler les roues. Rassembler les outils : kit de calage distribution, clé dynamométrique, extracteur de poulie, clé à ergots si nécessaire.</li>
<li><strong>Déposer le cache moteur</strong> — Retirer les clips ou vis de fixation du cache supérieur moteur pour dégager l'accès au carter de distribution.</li>
<li><strong>Débrancher la batterie</strong> — Déconnecter la borne négative (-) avant toute intervention sur la distribution.</li>
<li><strong>Vidanger le liquide de refroidissement</strong> — Ouvrir la vis de vidange du radiateur ou déconnecter la durite inférieure en plaçant un bac de récupération. Nécessaire si la pompe à eau est entraînée par la courroie de distribution.</li>
<li><strong>Déposer la courroie d'accessoires</strong> — Détendre le galet tendeur automatique à l'aide de la clé appropriée et faire glisser la courroie hors des poulies. Repérer son cheminement avant dépose.</li>
<li><strong>Caler le moteur au point mort haut (PMH)</strong> — Faire tourner le vilebrequin à la main dans le sens horaire jusqu'à l'alignement des repères de calage sur le vilebrequin et l'arbre à cames. Insérer les broches de blocage (kit calage distribution) pour immobiliser la distribution.</li>
<li><strong>Déposer les carters de distribution</strong> — Retirer les vis de fixation des carters supérieur et inférieur en prenant soin de noter leur emplacement respectif (longueurs différentes selon les moteurs).</li>
<li><strong>Immobiliser l'arbre à cames avec l'outil de blocage</strong> — Engager l'outil de maintien spécifique dans le méplat ou le trou de l'arbre à cames pour l'empêcher de tourner lors du desserrage de la vis centrale de la poulie.</li>
<li><strong>Desserrer et retirer la vis centrale de la poulie</strong> — La vis peut être à filetage normal ou inversé (certains moteurs). Dévisser en sens antihoraire (filetage normal) ou horaire (filetage inversé). La vis TTY est à usage unique : la mettre de côté et prévoir une vis neuve.</li>
<li><strong>Extraire la poulie d'arbre à cames</strong> — La poulie peut être maintenue par une clavette ou un téton de positionnement. Vérifier l'état de la clavette avant de l'extraire : une clavette usée ou déformée impose son remplacement.</li>
</ol>$pp_txt$),
    ('525', '1067', 'S4_REPOSE', '4b39942b8fd2ea21ca44bdddb77fa528', '918a4def3aaa2ff2f1731c80be4cb86a',
     'Remontage dune poulie d''arbre à cames :',
     $pp_txt$- Vérifiez que la poulie d'arbre à cames neuf est identique à celle démontée.<br>- Remontez le pignon d'arbre à cames et serrez les fixations.<br>- Démontez l'outil de blocage de l'arbre à cames.<br>- Remontez les courroies de distribution et d'accessoires.<br>- Contrôlez le bon calage de la courroie de distribution #LinkGamme_306#.<br>- Remplir le liquide de refroidissement.<br>- Rebranchez la batterie.<br>- Contrôlez le fonctionnement du moteur.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/poulie-d-arbre-a-came">fiche technique Poulie d'arbre à came #LinkGamme_566#</a>.</p>$pp_txt$),
    ('conseil-1067-S5-1771439223128', '1067', 'S5', '10b26a07c3b032fd7594886bec1c158d', '321cae76b9502c6a8ea003c169006597',
     'Erreurs à éviter avec les poulie d''arbre à came :',
     $pp_txt$<p>La poulie d'arbre à cames synchronise l'arbre à cames avec le vilebrequin via la courroie de distribution. Une erreur lors de son remplacement peut décaler la distribution et détruire le moteur.</p>
<ol>
  <li><strong>Remplacement de la poulie seule sans changer la courroie de distribution</strong> — une courroie usée montée sur une poulie neuve peut sauter → remplacer poulie et courroie ensemble dans le cadre du kit de distribution complet</li>
  <li><strong>Mauvais positionnement de la poulie sur l'arbre à cames</strong> — une poulie décalée d'une dent décale toute la distribution et peut provoquer le contact soupapes/pistons → utiliser les outils de calage dédiés au moteur pour positionner la poulie</li>
  <li><strong>Couple de serrage insuffisant sur le boulon de poulie</strong> — la poulie peut tourner librement sur l'arbre et décaler la distribution en roulant → respecter impérativement le couple de serrage constructeur, souvent supérieur à 80 Nm sur les boulons de poulie de distribution</li>
  <li><strong>Réutilisation du boulon de poulie à usage unique</strong> — certains boulons de poulie sont à usage unique avec un filetage qui se déforme au serrage → remplacer systématiquement le boulon avec la poulie</li>
  <li><strong>Oubli de recalibrer le calage variable si la poulie est à calage variable</strong> — une poulie à calage variable (VVT/VVTi) nécessite une procédure de remise à zéro → vérifier si le calculateur doit être réinitialisé avec un outil de diagnostic</li>
</ol>$pp_txt$),
    ('conseil-1067-S6', '1067', 'S6', 'a2ffeaac8931375e6339b46ed20ef293', '71fd35d8a48d034c686535d35fb4e076',
     'Vérifications après remplacement — Poulie d''arbre à came',
     $pp_txt$<p>La poulie d'arbre à came (pignon de calage) synchronise la rotation de l'arbre à cames avec le vilebrequin via la courroie ou la chaîne de distribution. Un calage incorrect de un seul degré peut provoquer des à-coups, une perte de puissance ou, sur moteur interférence, un contact pistons/soupapes. Les contrôles post-remplacement sont donc particulièrement rigoureux.</p>
<ul>
<li><strong>Calage de la distribution vérifié aux repères constructeur :</strong> après pose, faire tourner le moteur à la main sur 720 ° (deux tours de vilebrequin) et reconfirmer l'alignement de la marque sur la poulie d'arbre à came avec le repère fixe du cache de distribution ou de la culasse. Toute déviation impose un recalage immédiat avant démarrage.</li>
<li><strong>Couple de serrage du boulon central respecté :</strong> le boulon de poulie d'arbre à came est un élément critique — souvent à usage unique sur les moteurs récents (vis à serrage angulaire). Le couple est généralement élevé : 60 à 120 N·m suivi d'un angle de 45 à 90 ° selon le constructeur. Utiliser un dynamomètre calibré et une vis neuve si prescrit.</li>
<li><strong>Absence de codes défaut de calage :</strong> après démarrage, brancher l'outil de diagnostic et vérifier l'absence de codes P0016 (corrélation de position arbre à cames/vilebrequin, bancA), P0017 (banc B), P0340 ou P0345 (capteur de phase arbre à cames). Ces codes confirment un problème de calage ou un capteur de position à repositionner.</li>
<li><strong>Absence de claquement au niveau de la culasse :</strong> au démarrage à froid, écouter la culasse pendant les premières secondes. Un claquement rythmique (au rythme du moteur divisé par 2) indique un problème de calage ou un patin de chaîne en contact anormal avec la poulie. Couper le moteur immédiatement si le bruit est franc.</li>
<li><strong>Régime moteur stable et absence de calage au ralenti :</strong> laisser le moteur monter en température et observer la stabilité du régime de ralenti (750 à 850 tr/min selon moteur). Un ralenti instable ou des calages répétés après remplacement de la poulie signalent un calage incorrect ou un problème du capteur de phase à couplage serré avec la poulie (systèmes VVT/VANOS).</li>
<li><strong>Contrôle du déphaseur (système VVT si équipé) :</strong> sur les moteurs à calage variable (VVT, VANOS, VTEC), vérifier via l'outil de diagnostic que le déphaseur répond aux commandes du calculateur moteur en temps réel. La valeur de décalage doit évoluer de façon continue entre 0 et la valeur maximale (souvent 40 à 60 °) lors d'une montée progressive en régime de 1 000 à 4 000 tr/min.</li>
</ul>$pp_txt$),
    ('conseil-1067-S7-1771439223174', '1067', 'S7', '108dc0f2b7f673cd55a3b424ee035c2d', '137a21489d6c490a23398b0e230e8c9c',
     'Pièces à contrôler et à remplacer avec les poulie d''arbre à came :',
     $pp_txt$- <b><a href="/pieces/arbre-a-came">arbre à came</a></b><br>- <b><a href="/pieces/capteur-impulsion">capteur impulsion</a></b><br>- <b><a href="/pieces/chaine-de-distribution">chaîne de distribution</a></b><br>- <b><a href="/pieces/courroie-de-distribution">courroie de distribution</a></b><br>- <b><a href="/pieces/kit-de-chaine-de-distribution">kit de chaîne de distribution</a></b><br>- <b><a href="/pieces/kit-de-distribution">kit de distribution</a></b>$pp_txt$),
    ('conseil-1067-S8-1771509162567', '1067', 'S8', 'e840a8941ac89a9358bebeef8a2c835b', 'f18e3e881ef9b2e3cd71682490b414e6',
     'Questions fréquentes sur les poulie d''arbre à came :',
     $pp_txt$<details><summary><b>Poulie d'arbre à came OE ou adaptable ?</b></summary><p>Privilégiez l'OE ou le kit distribution complet. C'est une pièce critique pour le calage moteur.</p></details>
<details><summary><b>Comment savoir si ma poulie d'arbre à came est HS ?</b></summary><p>Bruit de claquement moteur, calage distribution décalé, perte de puissance, moteur qui cale.</p></details>
<details><summary><b>Tous les combien changer la poulie d'arbre à came ?</b></summary><p>À chaque remplacement du kit de distribution (80 000 à 120 000 km selon véhicule). Jamais seule.</p></details>
<details><summary><b>Peut-on changer la poulie d'arbre à came soi-même ?</b></summary><p>Déconseillé sans expérience. Nécessite de caler la distribution. Erreur = destruction moteur.</p></details>
<details><summary><b>Quelle erreur éviter avec la poulie d'arbre à came ?</b></summary><p>Ne jamais réutiliser une poulie usée. Respecter les repères de calage. Serrer au couple exact.</p></details>$pp_txt$),
    ('conseil-1067-S_GARAGE-1775230111042', '1067', 'S_GARAGE', 'fa9d3ffc3a15da196a37ecb36e73687f', '5dcfa809824cd021f76870972086f750',
     'Quand confier le remplacement des poulie d''arbre à came à un professionnel :',
     $pp_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (3 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$pp_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_poulie_arbre_a_came_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_poulie_arbre_a_came_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat PP poulie_arbre_a_came_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_poulie_arbre_a_came_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_poulie_arbre_a_came_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_poulie_arbre_a_came_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_poulie_arbre_a_came_r3_retour)) THEN
    RAISE EXCEPTION 'mandat PP poulie_arbre_a_came_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_poulie_arbre_a_came_r3_retour$;
