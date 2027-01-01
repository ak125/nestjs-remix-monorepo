-- =============================================================================
-- Retour de 20261227_seo_r3_maitre_cylindre_de_frein_texte_corrige_mandat_om.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.
-- Les 11 lignes et les deux textes Google reviennent tels que relevés le 26 décembre 2026.

DO $om_maitre_cylindre_r3_retour$
DECLARE
  v_total  constant integer := 11;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
  v_google text;
  v_autres jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE om_maitre_cylindre_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO om_maitre_cylindre_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('182', '258', 'S1', '5a1a19b73c1350b05400d3430a7e44eb', 'c53e8209fdaec46e42e7664926b634eb',
     'Fonction des maître cylindre de frein :',
     $om_txt$Le <b>maître-cylindre de frein</b> est le cœur du circuit de freinage hydraulique. Fixé sur le servo-frein, il transforme la pression mécanique de votre pédale en <b>pression hydraulique</b> transmise aux étriers et cylindres de roue.<br><br>Il contient deux pistons indépendants alimentant deux circuits séparés (diagonal ou avant/arrière selon le véhicule). Ce <b>double circuit</b> garantit un freinage résiduel si un circuit fuit — c'est une sécurité obligatoire depuis les années 70.<br><br>Le réservoir de liquide de frein est fixé sur le maître-cylindre. Toute baisse de niveau sans usure de plaquettes indique une fuite au maître-cylindre ou dans le circuit.<br><br>⚠️ <b>Pièce de sécurité critique.</b> Une défaillance du maître-cylindre entraîne une perte partielle ou totale du freinage.$om_txt$),
    ('183', '258', 'S2', '9a9d2ce4921ded0110e9dceb1ec73b4b', '3fb2bb06999f92e1eb67c772c672c7cb',
     'Quand changer les maître cylindre de frein :',
     $om_txt$<b>Symptômes d'un maître-cylindre de frein défaillant :</b><br><br><b>Symptômes critiques (sécurité) :</b><br>- <b>Pédale de frein qui s'enfonce lentement à l'arrêt</b> — fuite interne entre les deux circuits. Le joint du piston laisse passer le liquide. Symptôme le plus caractéristique.<br>- <b>Pédale molle malgré une purge récente</b> — si la purge est correcte et que la pédale reste spongieuse, le maître-cylindre a une fuite interne.<br>- <b>Perte de freinage progressive sur un circuit</b> — un des deux circuits ne monte plus en pression. Le véhicule tire d'un côté au freinage.<br><br><b>Symptômes visuels :</b><br>- <b>Niveau de liquide qui baisse</b> sans usure de plaquettes — fuite au maître-cylindre, aux raccords ou dans le servo.<br>- <b>Liquide de frein qui fuit dans l'habitacle</b> — le maître-cylindre fuit côté servo-frein. Trace de liquide sur la moquette côté conducteur.<br>- <b>Voyant niveau liquide allumé</b> — vérifier d'abord l'usure des plaquettes avant de suspecter le maître-cylindre.<br><br><b>Test simple :</b><br>Moteur tournant, appuyez fort sur la pédale et maintenez 30 secondes. Si la pédale s'enfonce progressivement sans lâcher → fuite interne = maître-cylindre HS.$om_txt$),
    ('3c6d0db1-079a-4b1e-80fe-073f3ac12c18', '258', 'S3', 'a2f1d2a5b1cd0f36c3f212950cd4497f', '46a8bd2a7ea7315b4d37af181bcc908b',
     'Comment choisir vos maître cylindre de frein :',
     $om_txt$Pour choisir les bons maître cylindre de frein pour votre véhicule :<br>- Marque de votre véhicule<br>- Modèle de votre véhicule<br>- Année de votre véhicule<br>- Vérifier : pédale de frein qui s'enfonce lentement à l'arrêt<br>- Vérifier : niveau liquide baisse fuite visible<br>- Vérifier : pédale de frein molle malgré une purge récente<br>- Vérifier : liquide de frein qui fuit dans l'habitacle servo<br>- Vérifier : perte de freinage progressive sur un circuit<br>- Vérifier : voyant niveau liquide de frein allume$om_txt$),
    ('185', '258', 'S4_DEPOSE', 'fbac159833b6da5e0a5379914b2ba2c5', '55fb08e8111bcc584d7a4632379af5d8',
     'Diagnostic des maître cylindre de frein :',
     $om_txt$<b>Procédure de diagnostic du maître-cylindre :</b><br><br><b>1. Test de la pédale (moteur tournant) :</b><br>- Appuyez fort sur la pédale de frein et maintenez 30 secondes.<br>- Si la pédale s'enfonce lentement sans lâcher = fuite interne → maître-cylindre HS.<br>- Si la pédale reste ferme = le maître-cylindre est probablement bon.<br><br><b>2. Inspection visuelle :</b><br>- Vérifier le niveau de liquide dans le réservoir — une baisse sans usure de plaquettes est suspecte.<br>- Chercher des traces de fuite au raccord maître-cylindre/servo-frein (côté cloison pare-feu).<br>- Inspecter la moquette côté conducteur — le liquide de frein coule dans l'habitacle en cas de fuite arrière.<br><br><b>3. Contrôle des raccords :</b><br>- Vérifier l'étanchéité aux deux sorties hydrauliques (circuits 1 et 2).<br>- Traces de liquide ou cristallisation blanche = fuite externe.<br><br><b>4. Test différentiel :</b><br>- Si le véhicule tire d'un côté au freinage, un circuit du maître-cylindre ne monte plus en pression. Comparer la pression aux 4 roues avec un manomètre.$om_txt$),
    ('186', '258', 'S4_REPOSE', '7f57a112310f914dd453962683be5bc9', 'b300d517a8551e5456b111965bdeab49',
     'Remontage du maître-cylindre de frein : procédure complète',
     $om_txt$<p>Le remontage du maître-cylindre de frein est une intervention de sécurité critique. Une purge incomplète du circuit hydraulique laisse de l'air compressible dans les canalisations, ce qui rend la pédale molle et réduit drastiquement l'efficacité de freinage. La procédure doit être suivie dans son intégralité avant tout essai routier.</p>
<ol>
<li><strong>Contrôler la conformité du maître-cylindre neuf</strong> — Comparer le <b>maître-cylindre neuf</b> avec celui déposé : nombre de sorties hydrauliques, diamètre du piston, longueur totale et position du réservoir. Une référence incorrecte peut être non compatible avec la pédale ou le servofrein.</li>
<li><strong>Remplacer le joint d'étanchéité</strong> — Monter le <b>joint d'étanchéité neuf</b> fourni dans le kit sur le maître-cylindre avant pose. Ce joint assure l'étanchéité entre le maître-cylindre et le servofrein. Ne jamais réutiliser l'ancien joint.</li>
<li><strong>Pré-remplir le maître-cylindre</strong> — Remplir le réservoir du <b>maître-cylindre</b> de liquide de frein neuf (DOT4 ou selon préconisation constructeur) avant de le positionner sur le servofrein. Cette étape évite d'introduire de l'air en excès dans le circuit primaire.</li>
<li><strong>Positionner et fixer le maître-cylindre</strong> — Guider le piston du <b>maître-cylindre</b> sur la tige de poussée du servofrein, puis engager la bride sur le tablier. Serrer les <b>écrous de fixation</b> au couple prescrit en croix pour assurer un appui uniforme sur le joint.</li>
<li><strong>Reconnecter les canalisations hydrauliques</strong> — Brancher les <b>flexibles et canalisations de frein</b> sur chacune des sorties du maître-cylindre. Serrer les raccords banjo ou les unions à la clé dynamométrique. Un serrage insuffisant provoque une fuite de liquide de frein sous pression.</li>
<li><strong>Remplir le circuit de frein</strong> — Compléter le niveau dans le réservoir jusqu'au repère MAX avec du <b>liquide de frein neuf</b>. Ne pas mélanger des liquides de différentes spécifications DOT.</li>
<li><strong>Purger le circuit hydraulique complet</strong> — Purger chaque roue dans l'ordre constructeur (généralement roue la plus éloignée en premier : arrière droit, arrière gauche, avant droit, avant gauche). Pomper la pédale lentement et maintenir la pression pendant l'ouverture de la vis de purge. Recommencer jusqu'à l'absence de bulles dans le liquide.</li>
<li><strong>Vérifier la dureté de la pédale</strong> — Après purge, appuyer fermement sur la <b>pédale de frein</b> : elle doit être dure immédiatement, sans enfoncement progressif. Un enfoncement lent indique une fuite interne ou une purge incomplète — ne pas rouler dans cet état.</li>
<li><strong>Contrôler les fixations et le niveau de liquide</strong> — Vérifier l'absence de fuite sur les raccords hydrauliques et autour du joint du maître-cylindre. Compléter le niveau si nécessaire et refermer le bocal.</li>
<li><strong>Essai routier contrôlé</strong> — Effectuer un premier essai à faible allure en zone dégagée pour confirmer l'efficacité du freinage. Tester le freinage d'urgence à 40 km/h avant tout usage en circulation normale.</li>
</ol>$om_txt$),
    ('8c2975b7-4c96-4fe9-8461-dcabfa816992', '258', 'S5', '7d52b79de7925ffc15c936322e534a65', 'e8aa7e4881dd371b77dfe0979bfdad5d',
     'Erreurs à éviter avec les maître cylindre de frein :',
     $om_txt$<b>Erreurs fréquentes avec le maître-cylindre de frein :</b><br><br>- ❌ <b>Oublier le bench bleeding</b> — un maître-cylindre neuf contient de l'air. Il faut le purger sur l'établi AVANT de le monter. Sans ça, la pédale restera molle.<br>- ❌ <b>Purger dans le mauvais ordre</b> — après montage, purger en partant de la roue la plus éloignée du maître-cylindre (généralement arrière droite → arrière gauche → avant droite → avant gauche).<br>- ❌ <b>Mélanger les liquides de frein</b> — DOT 3, DOT 4 et DOT 5.1 sont miscibles entre eux, mais PAS avec le DOT 5 (base silicone). Vérifier la spécification constructeur.<br>- ❌ <b>Ne pas protéger la peinture</b> — le liquide de frein attaque la peinture et le plastique. Couvrir les zones autour du maître-cylindre.<br>- ❌ <b>Réutiliser l'ancien liquide</b> — le liquide de frein absorbe l'humidité. Utiliser uniquement du liquide neuf, bidon scellé.<br>- ❌ <b>Ignorer le servo-frein</b> — si le servo est percé, le liquide y pénètre. Vérifier l'état du servo lors du remplacement.$om_txt$),
    ('conseil-258-S_GARAGE-1772763702183', '258', 'S_GARAGE', '439b0bea9d5cfbabc25c8dbddc3188c6', '2460446d94a0cb2e0c87caf3b6f3d62c',
     'Quand confier le remplacement des maître cylindre de frein à un professionnel :',
     $om_txt$<div class="garage-callout"><p><strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong></p><br>- Plusieurs causes possibles de défaillance (4 identifiées) nécessitent un diagnostic professionnel<br><br><p>Un garagiste qualifié dispose de l'outillage et de l'expérience nécessaires pour effectuer cette opération en toute sécurité.</p></div>$om_txt$),
    ('9ec79f5e-c299-4468-8524-96b5151f467a', '258', 'S6', 'bfb456ec45553a36d884204b63c1ee73', '1c3d5ff16f50cc373faaac847d462469',
     'Vérification finale et essai routier',
     $om_txt$<div class="conseil-section">
<h4>Contrôles statiques</h4>
<ul>
<li>Vérifier l'absence de fuite à tous les raccords hydrauliques et entre le maître-cylindre et le servo-frein</li>
<li>Contrôler le niveau de liquide dans le bocal (entre MIN et MAX)</li>
<li>Pomper la pédale : elle doit devenir dure et ne pas s'enfoncer progressivement (signe d'air résiduel ou de fuite interne)</li>
<li>Maintenir la pédale enfoncée 30 secondes : elle ne doit pas descendre (test de fuite interne)</li>
</ul>
<h4>Essai routier progressif</h4>
<ul>
<li>Démarrer sur parking : freinages doux à 10 km/h, vérifier la progressivité de la pédale</li>
<li>Augmenter à 30, 50, puis 70 km/h avec des freinages normaux</li>
<li>Freinage d'urgence à 50 km/h sur route dégagée : la pédale doit rester ferme et le véhicule freiner droit</li>
<li>Après 10 km, vérifier le niveau du bocal (il ne doit pas avoir baissé)</li>
</ul>
<div class="warning-box"><strong>⚠️ Arrêter immédiatement si :</strong> pédale molle ou qui s'enfonce, perte de liquide visible, distance de freinage anormale, pédale qui descend lentement pied maintenu.</div>
</div>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-maitre-cylindre-de-frein">Bruit Maître cylindre de frein : causes et diagnostic</a></p>$om_txt$),
    ('187', '258', 'S7', '3495d55e8963d73593232a35f2a97f76', 'fc83f165ddc24ff6040bbcbacc354757',
     'Pièces à contrôler et à remplacer avec les maître cylindre de frein :',
     $om_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un maître cylindre de frein ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le maître cylindre de frein compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon maître cylindre de frein est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un maître cylindre de frein défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/agregat-de-freinage">agrégat de freinage</a></b><br>- <b><a href="/pieces/capteur-abs">capteur abs</a></b><br>- <b><a href="/pieces/cylindre-de-roue">cylindre de roue #LinkGamme_277#</a></b><br>- <b><a href="/pieces/disque-de-frein">disque de frein #LinkGamme_82#</a></b><br>- <b><a href="/pieces/etrier-de-frein">étrier de frein</a></b><br>- <b><a href="/pieces/flexible-de-frein">flexible de frein #LinkGamme_83#</a></b><br>- <b><a href="/pieces/interrupteur-des-feux-de-freins">interrupteur des feux de freins</a></b><br>- <b><a href="/pieces/kit-de-freins-arrière">kit de freins arrière</a></b>$om_txt$),
    ('6f9edf34-8bc5-4d8c-8a20-286095c80bb7', '258', 'S8', 'cf72604ce47d368329359d947287b23b', '5492c9de1bcab154c6a8104619ddbdad',
     'Questions fréquentes sur les maître cylindre de frein :',
     $om_txt$<details><summary><b>Maître-cylindre neuf ou échange standard ?</b></summary><p>L'échange standard est 30-40% moins cher. Qualité équivalente au neuf si le reconditionnement est fait par un spécialiste.</p></details>
<details><summary><b>Comment savoir si mon maître-cylindre est HS ?</b></summary><p>Pédale de frein qui s'enfonce lentement au feu rouge, niveau de liquide qui baisse sans fuite visible, pédale molle après purge.</p></details>
<details><summary><b>Tous les combien changer le maître-cylindre ?</b></summary><p>Pas de périodicité fixe. C'est une pièce durable (souvent plus de 200 000 km). À remplacer en cas de fuite interne ou défaillance.</p></details>
<details><summary><b>Peut-on changer le maître-cylindre soi-même ?</b></summary><p>Oui mais technique. Il faut purger tout le circuit après. Réglage de la garde de pédale parfois nécessaire. Comptez 2h.</p></details>
<details><summary><b>Quelle erreur éviter avec le maître-cylindre ?</b></summary><p>Ne jamais rouler avec une pédale qui s'enfonce (danger). Purger dans le bon ordre (roue la plus éloignée en premier). Utiliser du liquide de frein neuf.</p></details>$om_txt$),
    ('4e869425-2668-4509-919b-7b4afdd960a8', '258', 'META', 'fcbb9d3ff6b5705296da7e99d55c773a', '08a51c62e58043d7ddd9d41b6cbb5f73',
     'Conseils de remplacement du maître-cylindre de frein',
     $om_txt${"og_title": "Maître-cylindre de frein : diagnostic pédale molle", "meta_title": "Maître-cylindre de frein : pédale molle, diagnostic et prix | AutoMecanik", "gate_report": "PASS", "schema_type": "HowTo", "og_description": "Pédale de frein molle ou qui s'enfonce ? Le maître-cylindre fuit peut-être. Diagnostic, purge et remplacement.", "primary_intent": "diagnostic", "meta_description": "Pédale de frein qui s'enfonce ? Fuite de liquide ? Le maître-cylindre est probablement HS. Diagnostic, bench bleeding et remplacement."}$om_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM om_maitre_cylindre_r3_retour) FOR UPDATE;
  PERFORM 1 FROM public.__seo_r3_keyword_plan WHERE skp_id = 41 FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM om_maitre_cylindre_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) INTO v_google
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 41 AND p.skp_pg_id = 258;

  IF v_apres = v_total AND v_google IS NOT DISTINCT FROM '3412bc84ad3bb0856b6dffc86077177f' THEN
    RAISE NOTICE 'mandat OM maitre_cylindre_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total OR v_google IS DISTINCT FROM '08a024052e0b08870ee949e0f70c1d24' THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_r3_retour : % ligne(s) sur % au texte attendu, textes Google % ; rien n''est écrit', v_avant, v_total, CASE WHEN v_google IS NOT DISTINCT FROM '08a024052e0b08870ee949e0f70c1d24' THEN 'attendus' ELSE 'différents' END;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM om_maitre_cylindre_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM om_maitre_cylindre_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM om_maitre_cylindre_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM om_maitre_cylindre_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_r3_retour : une autre colonne a changé';
  END IF;

  -- Titre et description Google : deux clés de skp_seo_brief, déjà présentes au départ ; le reste identique.
  SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description') INTO v_autres
    FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 41 AND jsonb_typeof(p.skp_seo_brief) = 'object';
  IF v_autres IS NULL THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_r3_retour : skp_seo_brief n''est pas un objet ; rien n''est écrit';
  END IF;
  UPDATE public.__seo_r3_keyword_plan p
     SET skp_seo_brief = p.skp_seo_brief || jsonb_build_object(
           'meta_title', 'Maitre-cylindre : symptomes, remplacement et purge'::text,
           'meta_description', 'Pedale molle, fuite ou voyant allume ? Remplacez votre maitre-cylindre de frein en suivant nos conseils : diagnostic, depose, bench bleeding et purge complete.'::text)
   WHERE p.skp_id = 41 AND p.skp_pg_id = 258
     AND md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) = '08a024052e0b08870ee949e0f70c1d24';
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> 1 OR v_autres IS DISTINCT FROM (
       SELECT jsonb_build_array(to_jsonb(p) - 'skp_seo_brief', p.skp_seo_brief - 'meta_title' - 'meta_description')
         FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 41)
     OR '3412bc84ad3bb0856b6dffc86077177f' IS DISTINCT FROM (SELECT md5(coalesce(p.skp_seo_brief->>'meta_title', '') || chr(1) || coalesce(p.skp_seo_brief->>'meta_description', '')) FROM public.__seo_r3_keyword_plan p WHERE p.skp_id = 41) THEN
    RAISE EXCEPTION 'mandat OM maitre_cylindre_r3_retour : textes Google, % ligne(s) écrite(s) ou autre valeur changée', v_rows;
  END IF;
END
$om_maitre_cylindre_r3_retour$;
