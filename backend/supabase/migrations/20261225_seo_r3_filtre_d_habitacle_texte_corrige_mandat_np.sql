-- =============================================================================
-- Migration : filtre d'habitacle, texte servi de la page conseils R3 corrigé (mandat NP)
-- Date      : 2026-12-25
-- Scope     : public.__seo_gamme_conseil (sgc_title, sgc_content), gamme 424, 9 lignes.
--               Aucun DDL, aucun DELETE. Titre et description Google inchangés.
-- =============================================================================
-- POURQUOI : pourcentages, normes, tailles de particules et prix sans source ; réponses
--    coupées ; « filtre universel » conseillé puis déconseillé ; fautes ; questions creuses
--    dans les pièces liées. Seules les causes du tableau de symptômes sont précisées, deux
--    éditeurs chacune. Sources : rapport du mandat NP.
-- GARDE : chaque ligne est tenue par sa clé, sa gamme, sa section et le md5 de son texte.
--    Les 9 à l'état d'origine : corrigées. Toutes déjà corrigées : rien à faire. Tout
--    autre cas : erreur, rien n'est écrit.
-- RETOUR : 20261225_seo_r3_filtre_d_habitacle_texte_corrige_mandat_np.down.sql, à la main.

DO $np_g424$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE np_g424 (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO np_g424 (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('315', '424', 'S1', 'f6b1274e1cdba7996a8de3d7901a7f36', '649e7f2008196b0b1abf138b97cb7000',
     'Rôle d''un filtre d''habitacle :',
     $np_txt$Le <b>filtre d'habitacle</b> filtre l'air extérieur et retient les impuretés (poussières, pollen, suie). Il améliore la qualité de l'air dans l'habitacle, pour le confort des passagers. Certains véhicules ont deux <b>filtres d'habitacle</b>.<br>Il existe 3 types de <b>filtre d'habitacle</b> :<br>- <b>Filtre simple</b> : il retient le pollen et les poussières.<br>- <b>Filtre au charbon actif</b> : il retient aussi des gaz et des mauvaises odeurs.<br>- <b>Filtre anti-allergènes</b> : il a en plus un traitement contre les allergènes.<br><br><a href="/reference-auto/filtre-d-habitacle">En savoir plus : filtre d'habitacle — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-filtre-d-habitacle">Bruit du filtre d'habitacle : causes et diagnostic</a></p>$np_txt$),
    ('317', '424', 'S2', 'c72e8ced4735f32645b6ab0b4cdcb94e', '08b26d32f741a846c65d5bddb5c273c2',
     'Quand changer le filtre d''habitacle — symptômes et causes',
     $np_txt$<table>
<thead><tr><th>Symptôme</th><th>Cause probable</th><th>Action recommandée</th></tr></thead>
<tbody>
<tr><td>Mauvaises odeurs à la mise en route de la ventilation</td><td>Filtre encrassé, où se développent moisissures et bactéries</td><td>Remplacez le filtre. Si l'odeur persiste, faites contrôler l'évaporateur de climatisation.</td></tr>
<tr><td>Débit d'air faible, même à la vitesse maximale</td><td>Filtre encrassé, qui freine le passage de l'air</td><td>Remplacez le filtre. Si le débit reste faible, faites contrôler le pulseur d'air d'habitacle.</td></tr>
<tr><td>Buée persistante sur le pare-brise</td><td>Filtre encrassé, qui garde l'humidité et réduit le débit d'air</td><td>Remplacez le filtre et respectez le sens de montage.</td></tr>
<tr><td>Ventilation plus bruyante</td><td>Filtre encrassé, qui fait forcer le ventilateur</td><td>Remplacez le filtre. Si le bruit continue, vérifiez que le filtre est bien calé et le boîtier fermé.</td></tr>
<tr><td>Climatisation moins efficace qu'avant</td><td>Débit d'air réduit par un filtre encrassé</td><td>Remplacez le filtre. Si la climatisation reste faible, faites-la contrôler par un professionnel.</td></tr>
<tr><td>Échéance d'entretien atteinte</td><td>Encrassement normal du filtre</td><td>Remplacez le filtre selon le carnet d'entretien, plus tôt en ville polluée ou sur des routes poussiéreuses.</td></tr>
<tr><td>Allergies ou irritations en voiture</td><td>Filtre encrassé, qui retient moins bien les pollens et les particules</td><td>Remplacez le filtre. Un filtre anti-allergènes existe pour certains véhicules.</td></tr>
</tbody>
</table>$np_txt$),
    ('conseil-424-S3-1771439215994', '424', 'S3', '0df6acaeaa75537fefa8f8beea0d53d3', '50e7a97e3340fb20a57bc73de68767d9',
     'Comment bien choisir le filtre d''habitacle',
     $np_txt$<p>Le filtre d'habitacle, aussi appelé filtre à pollen, nettoie l'air qui entre dans la voiture par la ventilation. Un filtre encrassé réduit le débit d'air, fait forcer le ventilateur et retient moins bien les pollens et les particules. Voici les points à vérifier pour choisir la bonne pièce.</p>
<ul>
<li><strong>Véhicule : marque, modèle, motorisation et année</strong> — Le filtre est souvent logé derrière la boîte à gants ou sous le tableau de bord, parfois au pied du pare-brise. Ses dimensions doivent correspondre exactement : un filtre trop épais n'entre pas, un filtre trop mince laisse passer de l'air non filtré sur les côtés.</li>
<li><strong>Type : filtre simple ou au charbon actif</strong> — Le filtre simple retient les poussières et les pollens. Le filtre au charbon actif, dit « combiné », retient aussi des gaz et des odeurs. Il est utile si vous roulez surtout en ville.</li>
<li><strong>Sens de montage</strong> — Une flèche sur le cadre du filtre indique souvent le sens à respecter. Repérez-la avant la pose.</li>
<li><strong>Intervalle de remplacement</strong> — Suivez le carnet d'entretien du véhicule ; le repère courant est au moins une fois par an. Contrôlez le filtre plus souvent en ville polluée ou sur des routes poussiéreuses.</li>
<li><strong>État de la ventilation</strong> — Lors du remplacement, vérifiez aussi que le pulseur d'air ne fait pas de bruit anormal.</li>
<li><strong>Ni « lavable » ni « universel »</strong> — Le filtre d'habitacle se remplace, il ne se lave pas. Un filtre « universel » n'a pas forcément les dimensions exactes demandées par votre véhicule.</li>
</ul><p class="mt-4 text-sm"><strong>Pour aller plus loin :</strong> consultez notre <a href="/blog-pieces-auto/guide-achat/filtre-d-habitacle">guide d'achat filtre d'habitacle</a> — comparatif marques, critères de choix et prix.</p>$np_txt$),
    ('319', '424', 'S4_DEPOSE', 'cddfb09d4f78d543c93cff258b3cd18f', '809782497e5b088db893a514a6881f39',
     'Démontage d''un filtre d''habitacle (côté habitacle) :',
     $np_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/filtre-d-habitacle">fiche technique Filtre d'habitacle</a> pour connaître les spécifications.</p>
- Repérez l'emplacement de votre <b>filtre d'habitacle</b> : consultez la notice d'utilisation ou la revue technique du véhicule.<br>- Si le filtre est sous le capot, au pied du pare-brise : selon Renault et Nissan, coupez le contact et laissez refroidir le moteur. Selon Renault, mettez aussi les essuie-vitres sur arrêt : risque de blessures. Gardez les mains loin du ventilateur du moteur : il peut démarrer seul.<br>- Selon Renault et Nissan, ne touchez pas au circuit de climatisation : seul un technicien peut y travailler. Sa haute pression peut blesser et son gaz est nocif.<br>- Démontez la boîte à gants si nécessaire.<br>- Sur certains véhicules, il faut seulement démonter le cache sous la boîte à gants, ou le cache latéral de la console centrale, côté pédale d'accélérateur.<br>- Démontez le couvercle du boîtier du <b>filtre d'habitacle</b>.<br>- Repérez le sens du filtre en place, puis retirez-le.$np_txt$),
    ('320', '424', 'S4_REPOSE', '8a91007d2c5d05111ab0819091492ea9', '817615eb5eb33032f21224649d4d706e',
     'Remontage d''un filtre d''habitacle :',
     $np_txt$- Vérifiez que le <b>filtre d'habitacle</b> neuf est identique à celui démonté.<br>- Nettoyez le logement du filtre avant la pose.<br>- Mettez en place le <b>filtre d'habitacle</b> en respectant le sens de montage indiqué par les flèches.<br>- Remontez le couvercle du boîtier du <b>filtre d'habitacle</b>.<br>- Remettez en place les caches ou la boîte à gants, selon l'emplacement de votre <b>filtre d'habitacle</b>.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/filtre-d-habitacle">fiche technique Filtre d'habitacle</a>.</p>$np_txt$),
    ('conseil-424-S5-1771439216040', '424', 'S5', 'acdb77a665824376574abeff748501a5', 'b5b3e7088584b2ce4056d862930f6c38',
     'Erreurs fréquentes avec le filtre d''habitacle',
     $np_txt$<p>Ces erreurs réduisent la qualité de filtration et annulent les bénéfices d'un filtre neuf.</p>
<table>
  <thead>
    <tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr>
  </thead>
  <tbody>
    <tr>
      <td>Dépasser l'intervalle de remplacement</td>
      <td>Un filtre encrassé réduit le débit d'air, fait forcer le ventilateur et retient moins bien les pollens et les polluants</td>
      <td>Suivre l'intervalle du carnet d'entretien, plus tôt en ville polluée ou sur des routes poussiéreuses</td>
    </tr>
    <tr>
      <td>Installer le filtre dans le mauvais sens</td>
      <td>Le filtre est prévu pour un seul sens de passage de l'air : monté à l'envers, il retient moins de saletés</td>
      <td>Suivre la flèche imprimée sur le cadre du filtre</td>
    </tr>
    <tr>
      <td>Choisir un filtre simple quand on roule surtout en ville</td>
      <td>Le filtre simple ne retient pas les gaz ni les odeurs</td>
      <td>Choisir un filtre au charbon actif s'il existe pour votre véhicule</td>
    </tr>
    <tr>
      <td>Tenter de nettoyer ou de souffler le filtre à l'air comprimé</td>
      <td>Le filtre encrassé ne retrouve pas son efficacité</td>
      <td>Remplacer le filtre : il ne se nettoie pas</td>
    </tr>
    <tr>
      <td>Ne pas nettoyer le logement du filtre lors du remplacement</td>
      <td>Les feuilles, la poussière et les insectes restés dans le boîtier salissent le filtre neuf</td>
      <td>Aspirer le logement ou l'essuyer avant de poser le filtre neuf</td>
    </tr>
    <tr>
      <td>Monter un filtre aux mauvaises dimensions</td>
      <td>Un filtre trop mince laisse passer de l'air non filtré sur les côtés et tient mal en place</td>
      <td>Comparer les dimensions exactes (longueur, largeur, épaisseur) avec celles de l'ancien filtre</td>
    </tr>
    <tr>
      <td>Rouler sans filtre d'habitacle</td>
      <td>Les insectes, les feuilles et les poussières entrent dans la ventilation et peuvent la bloquer</td>
      <td>Ne jamais laisser le logement vide : garder l'ancien filtre en place jusqu'à l'arrivée du bon filtre</td>
    </tr>
  </tbody>
</table>$np_txt$),
    ('conseil-424-S6-20260301', '424', 'S6', '8ddb703280d65c487c8b2bb8943c93a6', 'cf4b7c0d18f45ef8d2552b53df65b886',
     'Vérifications après remplacement du filtre d''habitacle',
     $np_txt$<p>Après le remplacement du filtre d'habitacle, vérifiez que le filtre est bien placé et que la ventilation fonctionne normalement.</p>

<ul>
  <li><b>Sens de montage :</b> vérifiez que la flèche du filtre est dans le bon sens. Un filtre monté à l'envers retient moins de saletés.</li>
  <li><b>Position dans le logement :</b> le filtre doit être bien calé. Sinon, de l'air non filtré passe sur les côtés.</li>
  <li><b>Fermeture du boîtier :</b> replacez le couvercle ou remontez la boîte à gants. Vérifiez que les clips ou les vis sont bien en place.</li>
  <li><b>Débit d'air :</b> mettez la ventilation au maximum. Si le débit reste faible, vérifiez la position du filtre et la fermeture du boîtier, puis faites contrôler le <b>pulseur d'air d'habitacle</b>.</li>
  <li><b>Odeurs :</b> si une odeur persiste avec un filtre neuf, faites contrôler l'évaporateur de climatisation.</li>
  <li><b>Buée sur le pare-brise :</b> si la buée persiste avec un filtre neuf, le filtre n'était pas la seule cause : faites contrôler la ventilation.</li>
  <li><b>Prochain remplacement :</b> notez la date et le kilométrage, puis suivez l'intervalle du carnet d'entretien.</li>
</ul>$np_txt$),
    ('conseil-424-S7-1771439216086', '424', 'S7', '034818546b211cb9894e0285c77cc3ab', 'ad5e5a897ccf75d3023f3789a306b85f',
     'Pièces à contrôler et à remplacer avec le filtre d''habitacle :',
     $np_txt$- <b><a href="/pieces/filtre-a-air">filtre à air</a></b><br>- <b><a href="/pieces/filtre-a-carburant">filtre à carburant</a></b><br>- <b><a href="/pieces/filtre-a-huile">filtre à huile</a></b><br>- <b><a href="/pieces/pulseur-d-air-d-habitacle">pulseur d'air d'habitacle</a></b>$np_txt$),
    ('conseil-424-S8-1771439216125', '424', 'S8', 'b06ad503cffa3e53530f5a4750e63e54', '2301f7cf4b75c69a74958f1db88e6f20',
     'Questions fréquentes sur le filtre d''habitacle :',
     $np_txt$<details><summary><b>Comment choisir un filtre d'habitacle compatible avec mon véhicule ?</b></summary><p>Renseignez la marque, le modèle, la motorisation et l'année, puis vérifiez la référence et les dimensions du filtre.</p></details>
<details><summary><b>Quand remplacer le filtre d'habitacle ?</b></summary><p>À l'intervalle indiqué dans le carnet d'entretien, au moins une fois par an en général. Remplacez-le plus tôt en cas de buée persistante, de mauvaises odeurs ou de débit d'air réduit.</p></details>
<details><summary><b>Puis-je changer le filtre d'habitacle moi-même ?</b></summary><p>Oui, sur beaucoup de véhicules : le filtre est souvent derrière la boîte à gants ou sous le tableau de bord. Consultez la notice pour y accéder et respectez le sens de montage.</p></details>$np_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM np_g424) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM np_g424 t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat NP g424 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat NP g424 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g424);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM np_g424 t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat NP g424 : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM np_g424 t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat NP g424 : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM np_g424)) THEN
    RAISE EXCEPTION 'mandat NP g424 : une autre colonne a changé';
  END IF;
END
$np_g424$;
