-- =============================================================================
-- Retour de 20261227_seo_r3_carter_d_huile_texte_corrige_mandat_ou.sql
-- =============================================================================
-- Remet les textes d'avant, mêmes gardes que l'aller. À lancer à la main seulement :
-- le moteur du dépôt est forward-only et ignore ce fichier.

DO $oo_carter_huile_r3_retour$
DECLARE
  v_total  constant integer := 9;
  v_avant  integer;
  v_apres  integer;
  v_rows   integer;
  v_reste  jsonb;
BEGIN
  -- Empreinte : md5 du titre et du texte, séparés par chr(1).
  CREATE TEMP TABLE oo_carter_huile_r3_retour (id text PRIMARY KEY, pg_id text, section text, md5_avant text, md5_apres text, titre text, texte text) ON COMMIT DROP;
  INSERT INTO oo_carter_huile_r3_retour (id, pg_id, section, md5_avant, md5_apres, titre, texte) VALUES
    ('416', '592', 'S1', '33b9751133afd0676849ccfc95bda4f0', '314e4f00c6b6b8019652756218d33ae5',
     'Avant de commencer',
     $ou_txt$Le <b>carter d'huile</b> est sous forme d'une cuve métallique fabriqué en aluminium (suivant la motorisation). Il se situe dans la partie inférieure du moteur, il contient l'huile de lubrification nécessaire pour les différents composants mobiles du moteur (haut moteur et bas moteur).<br>Le <b>carter d'huile</b> joue le rôle d'un réservoir d'huile moteur.<br>L'huile moteur redescend par simple gravité dans le carter après avoir été envoyée sous pression par la pompe à huile #LinkGamme_596# à travers le <b><a href="/pieces/filtre-a-huile-7.html">filtre à huile #LinkGamme_7#</a></b> dans le moteur pour lubrifier les différents composants (vilebrequin, <b><a href="/pieces/arbre-a-came-566.html">arbre à cames</a></b>, <b><a href="/pieces/turbo-2234.html">turbo</a></b>…).<br>Le <b>carter d'huile</b> est fixé à par des vis (à peut près 20vis) au bloc moteur&nbsp;et dans la partie inférieure du carter se situe le <b>bouchon de vidange #LinkGamme_593# d'huile</b> pour vider ce dernier pendant la révision du moteur.<br>Le <b>carter d'huile</b> est équipé de deux joints d'étanchéité&nbsp;:<br>- Un pour l'étanchéité du carter d'huile avec le bloc moteur.<br>- Un pour le <b>bouchon de vidange d'huile</b>.<br><br><a href="/référence-auto/carter-d-huile">En savoir plus : carter d'huile — définition et rôle mécanique</a>
<p class="text-sm mt-3">🚨 <a href="/diagnostic-auto/bruit-carter-d-huile">Bruit Carter d'huile : causes et diagnostic</a></p>$ou_txt$),
    ('418', '592', 'S2', '5b271b527c577a19ad2b1c709e3665c5', '9866d2bb738515bf489ac27658db9442',
     'Symptômes et pannes d''un carter d''huile :',
     $ou_txt$Un <b>carter d'huile défectueux</b> présente plusieurs symptômes&nbsp;:<br>- Lors d'un contrôle visuel vous remarquez des tâches d'huile sous le véhicule à cause d'une fuite d'huile au niveau du carter.<br>- Allumage du témoin de niveau d'huile moteur dans le tableau de bord à cause d'une fuite d'huile dans le carter.<br>- Fissure ou déformation dans le <b>carter d'huile</b>.<br>- Une fausse manœuvre lors du serrage du bouchon de vidange #LinkGamme_593# d'huile peut endommager le filetage quiva créer une fuite d'huile dans le carter.<br>Un <b>carter d'huile HS</b> et qu'il n'est pas remplacé à temps amène à une fuite d'huile dans ce cas tous les pièces du moteur ne serrons pas lubrifié ce qui peut causer la casse du moteur.<br><br><a href="/diagnostic-auto/bruit-carter-d-huile">Diagnostic complet : identifier une panne de carter d'huile</a>$ou_txt$),
    ('conseil-592-S3-1771439202756', '592', 'S3', '93e0b0ebe18cf7f511f2229d2b78df16', '05805b38f6d75c7fa3ca28a9b008ae84',
     'Comment bien choisir — Carter d''huile',
     $ou_txt$<p>Le carter d'huile est une pièce mécanique de précision qui doit s'adapter exactement au bloc moteur de votre véhicule : forme du fond de carter, position et diamètre du bouchon de vidange, emplacement du capteur de niveau, et souvent les points de fixation du carter de protection plastique sous caisse. Un carter inadapté génère des fuites, un niveau de huile mal mesuré, ou une impossibilité de remontage propre.</p>
<ul>
<li><strong>Référence exacte par motorisation (cylindrée, variante) :</strong> un même modèle de véhicule peut recevoir des carters différents selon la version moteur. Par exemple, sur un Volkswagen Golf VII, le carter du moteur 1.6 TDI 105ch diffère de celui du 2.0 TDI 150ch en capacité (4,5L vs 5,7L) et en forme. Vérifier la motorisation précise, pas seulement le modèle.</li>
<li><strong>Matériau : aluminium moulé ou tôle d'acier emboutie :</strong> les carters aluminium (montage d'origine sur la plupart des moteurs récents) offrent une meilleure dissipation thermique et une plus grande rigidité. Les carters acier emboutis sont plus légers et moins coûteux mais plus vulnérables aux chocs. Ne pas substituer un carter acier à un carter aluminium d'origine sans vérifier la compatibilité du joint de carter.</li>
<li><strong>Joint de carter intégré ou joint papier séparé :</strong> les carters modernes utilisent un joint RTV (Silicone) ou un joint embossé métallique ; les anciens un joint papier compressible. La surface d'étanchéité du bloc moteur doit correspondre au type de joint prévu. Commandez toujours le joint adapté au carter sélectionné — un joint inadapté est la première cause de fuite après remplacement.</li>
<li><strong>Diamètre et pas de vis du bouchon de vidange :</strong> les filetages M12x1,5, M14x1,5 et M16x1,5 sont les plus courants. Un carter avec un pas de vis différent de l'original oblige à changer aussi la clé de vidange et peut créer des confusions lors des futures vidanges.</li>
<li><strong>Présence d'un emplacement pour le capteur de niveau d'huile :</strong> si votre véhicule d'origine dispose d'un capteur de niveau électronique, le carter de remplacement doit intégrer le même taraudage de fixation (M14x1,5 généralement). Un carter sans cet emplacement désactivera l'alerte de niveau et supprimera la surveillance électronique.</li>
<li><strong>Profondeur et capacité en litres :</strong> la capacité du carter détermine la quantité d'huile à introduire lors de la vidange (généralement entre 3,5L et 8L selon les moteurs). Un carter plus profond ou plus plat que l'original modifie le niveau de huile au ralenti et peut créer des problèmes de lubrification à froid ou en forte inclinaison.</li>
</ul>$ou_txt$),
    ('419', '592', 'S4_DEPOSE', '2fd13ee55c4f40ff558cfb4eddb66faf', '00490fbb588cd01cc1316a3e44e586a2',
     'Démontage d''un carter d''huile :',
     $ou_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/carter-d-huile">fiche technique Carter d'huile</a> pour connaître les spécifications.</p>
- <b>Débranchez la batterie</b>.<br>- Levez et calez le véhicule.<br>- Démontez les fixations de la protection inférieure du moteur (si équipé).<br>- Démontez la protection inférieure du moteur (si équipé).<br>- Démontez le connecteur du <b><a href="/pieces/capteur-niveau-d-huile-moteur-1289.html">capteur de niveau d'huile moteur</a></b> (si équipé).<br>- Mettre un récipient de récupération en dessous du carter d'huile.<br>- Ouvrir le bouchon de vidange #LinkGamme_593# d'huile.<br>- Vider l'huile du moteur.<br>- Resserrez le bouchon de vidange d'huile.<br>- Démontez les vis de fixations du <b>carter d'huile</b>.<br>- Démontez le <b>carter d'huile</b> et le joint d'étanchéité.$ou_txt$),
    ('420', '592', 'S4_REPOSE', '7ca161e7e56985f8ccd4a128611722cc', '3fbb5bb2ccf9387cf6713911b919787b',
     'Remontage d''un carter d''huile :',
     $ou_txt$- Vérifiez que le <b>carter d'huile</b> neuf est identique à celui démonté.<br>- Changez systématiquement les vis de fixation&nbsp;et le joint d'étanchéité.<br>- Contrôlez l'état d'usure de la vis de vidange et la remplacée si nécessaire.<br>- Remontez le <b>carter d'huile</b> moteur avec un joint d'étanchéité neuf.<br>- Serrez les vis de fixation du <b>carter d'huile</b> en respectant l'ordre et le couple de serrage.<br>- Rebranchez le connecteur du <b>capteur de niveau d'huile moteur</b> (si équipé).<br>- <b>Rebranchez la batterie</b>.<br>- <b><a href="/pieces/filtre-a-huile-7.html">Remontez un filtre à huile #LinkGamme_7# neuf</a></b>.<br>- Remplissez l'huile moteur.<br>- Démarrez le moteur et le laisser tourner au ralenti.<br>- Arrêtez le moteur.<br>- Contrôlez le niveau d'huile et le corrigé si nécessaire.<br>- Vérifiez que le <b>carter d'huile</b> ne présente aucune fuite.<br>- Remontez la protection sous moteur.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/carter-d-huile">fiche technique Carter d'huile</a>.</p>$ou_txt$),
    ('conseil-592-S5-1771439202803', '592', 'S5', 'd7b0e5b5a9b08286165d88d624453c2c', '295d93addd8c88d744db398659e9069b',
     'Erreurs fréquentes avec le carter d''huile',
     $ou_txt$<p>Le carter d'huile est une pièce mécanique simple en apparence, mais son remplacement ou son entretien concentre des erreurs techniques qui provoquent fuites persistantes ou destruction du moteur.</p>
<table>
  <thead>
    <tr><th>Erreur</th><th>Risque</th><th>Correctif</th></tr>
  </thead>
  <tbody>
    <tr>
      <td>Ne pas nettoyer le plan de joint sur le bloc moteur avant montage</td>
      <td>Des résidus d'ancien joint ou de silicone créent des points hauts sur le plan d'appui — la fuite apparaît dès les premières minutes de fonctionnement</td>
      <td>Gratter méticuleusement le plan de joint sur le bloc avec un grattoir plastique, puis dégraisser au nettoyant frein. Aucun résidu ne doit subsister avant d'appliquer le nouveau joint</td>
    </tr>
    <tr>
      <td>Trop serrer les vis de fixation du carter aluminium</td>
      <td>Le carter aluminium se déforme sous une contrainte excessive — le joint ne porte plus uniformément et les fuites apparaissent malgré un joint neuf</td>
      <td>Serrer les vis du carter en croix et progressivement, au couple prescrit par le constructeur. Ne jamais utiliser une clé à choc sur les vis de carter aluminium</td>
    </tr>
    <tr>
      <td>Oublier de remplacer le joint de bouchon de vidange en même temps</td>
      <td>Le joint de bouchon s'écrase et perd son élasticité à chaque vidange — source de fuite d'huile la plus fréquente et la plus simple à prévenir</td>
      <td>Remplacer le joint de bouchon de vidange à chaque vidange ou lors de tout changement de carter. Le joint coûte moins d'un euro et évite une fuite chronique</td>
    </tr>
    <tr>
      <td>Ne pas vérifier l'état du carter après un choc sous le véhicule</td>
      <td>Une déformation légère du carter après un obstacle ou un dos d'âne provoque une fuite lente qui s'aggrave — le moteur se vide progressivement sans alerte visible</td>
      <td>Inspecter visuellement le carter après tout choc sous caisse. Une bosse même légère compromet l'étanchéité du joint. Remplacer si déformation visible</td>
    </tr>
    <tr>
      <td>Rouler avec un niveau d'huile bas après avoir détecté une fuite au carter</td>
      <td>Un moteur qui tourne avec un niveau d'huile insuffisant détruit les paliers vilebrequin et les arbres à cames — casse moteur irréparable en quelques minutes</td>
      <td>Arrêter le véhicule dès la détection d'une fuite active. Faire l'appoint avant tout déplacement, même court. Réparer la fuite sans délai</td>
    </tr>
    <tr>
      <td>Utiliser un produit colmatant au lieu de remplacer le carter fissuré</td>
      <td>Les colmatants bouchent temporairement la fissure mais migrent dans les canaux d'huile du moteur — risque de colmatage de la crépine ou des gicleurs de piston</td>
      <td>Remplacer le carter fissuré. Un carter neuf coûte 50 à 200 euros selon le véhicule — nettement moins qu'une intervention moteur causée par un colmatage interne</td>
    </tr>
  </tbody>
</table>$ou_txt$),
    ('conseil-592-S6-20260301', '592', 'S6', 'd9d3a4404a865f96b1300a41d4b0a2e1', 'e147152a779ecee21f6fa9082ba77b99',
     NULL,
     $ou_txt$<p>Après le remplacement de votre carter d'huile, effectuez ces vérifications dans l'ordre.</p>

<ul>
  <li>Vérifiez le serrage du bouchon de vidange au couple constructeur (généralement 20 à 30 Nm) avec une clé dynamométrique avant toute mise en route.</li>
  <li>Contrôlez le serrage de tous les boulons de fixation du carter sur le bloc moteur en suivant l'ordre croisé préconisé par le constructeur.</li>
  <li>Faites le plein d'huile moteur à la contenance exacte indiquée dans le manuel (généralement 4 à 6 litres selon le moteur) et confirmez le niveau à la jauge.</li>
  <li>Démarrez le moteur et laissez-le tourner 3 minutes au ralenti : inspectez visuellement le tour complet du carter — aucune trace de suintement autour du joint de carter ou du bouchon de vidange.</li>
  <li>Coupez le moteur, attendez 5 minutes que l'huile redescende, puis vérifiez à nouveau le niveau à la jauge : il doit rester entre MIN et MAX.</li>
  <li>Posez le véhicule sur sol propre et effectuez un trajet de 15 minutes : à votre retour, contrôlez l'absence de tache d'huile sous le moteur.</li>
</ul>

<p>Consultez également la page <a href="/reference-auto/carter-d-huile">références carter d'huile</a> pour identifier la pièce compatible avec votre véhicule.</p>$ou_txt$),
    ('421', '592', 'S7', 'a0dd735d765f8c4e2518269bf7e0ca2f', '042fe0787ba4b6e48445dc17d2a675b5',
     'Pièces à contrôler et à remplacer avec le carter d''huile',
     $ou_txt$<div class="faq-section" itemscope itemtype="https://schema.org/FAQPage"><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Quel est le prix d'un carter d'huile ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Le prix varie selon le véhicule et la marque. Utilisez notre sélecteur pour trouver le carter d'huile compatible avec votre véhicule et comparer les tarifs des différents équipementiers.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Comment savoir si mon carter d'huile est à changer ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Les signes d'usure les plus courants sont détaillés dans la section diagnostic ci-dessus. En cas de doute, faites contrôler la pièce par un professionnel.</p></div></div><div itemscope itemprop="mainEntity" itemtype="https://schema.org/Question"><h3 itemprop="name">Peut-on rouler avec un carter d'huile défaillant ?</h3><div itemscope itemprop="acceptedAnswer" itemtype="https://schema.org/Answer"><p itemprop="text">Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.</p></div></div></div><hr>- <b><a href="/pieces/filtre-a-huile-7.html">Filtre à huile #LinkGamme_7#</a></b>.<br>- <b><a href="/pieces/radiateur-d-huile-469.html">Radiateur d'huile #LinkGamme_469#</a></b>.<br>- <b><a href="/pieces/pompe-a-huile-596.html">Pompe à huile #LinkGamme_596#</a></b>.
<p class="text-sm mt-3"><a href="/reference-auto/carter-d-huile">Fiche technique : carter d'huile</a></p>$ou_txt$),
    ('conseil-592-S8-1771439202841', '592', 'S8', '3ab9befccd05bf52f048ea4df86b5bc8', '358bb736b9d0ae345a337b0020550f4a',
     'Questions fréquentes sur les carter d''huile :',
     $ou_txt$<details><summary><b>Comment choisir Carter d'huile compatible avec mon véhicule ?</b></summary><p>Renseignez marque, modèle, type moteur et année, puis vérifiez la référence</p></details>
<details><summary><b>Quand remplacer Carter d'huile ?</b></summary><p>En cas de fuite d'huile importante sous le moteur ou de dégradation mesurable,</p></details>
<details><summary><b>Puis-je monter Carter d'huile sans vérification atelier ?</b></summary><p>Le montage peut exiger contrôles de couple, alignement et références.</p></details>$ou_txt$);

  PERFORM 1 FROM public.__seo_gamme_conseil WHERE sgc_id IN (SELECT id FROM oo_carter_huile_r3_retour) FOR UPDATE;

  SELECT count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant),
         count(*) FILTER (WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres)
    INTO v_avant, v_apres
    FROM oo_carter_huile_r3_retour t
    JOIN public.__seo_gamme_conseil c
      ON c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section;

  IF v_apres = v_total THEN
    RAISE NOTICE 'mandat OU carter_huile_r3_retour : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'mandat OU carter_huile_r3_retour : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;

  SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content') INTO v_reste
    FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_carter_huile_r3_retour);

  UPDATE public.__seo_gamme_conseil c
     SET sgc_title = t.titre, sgc_content = t.texte
    FROM oo_carter_huile_r3_retour t
   WHERE c.sgc_id = t.id AND c.sgc_pg_id = t.pg_id AND c.sgc_section_type = t.section
     AND md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_avant;
  GET DIAGNOSTICS v_rows = ROW_COUNT;
  IF v_rows <> v_total THEN
    RAISE EXCEPTION 'mandat OU carter_huile_r3_retour : % ligne(s) écrite(s) au lieu de %', v_rows, v_total;
  END IF;

  -- Relecture : des déclencheurs réécrivent les accents.
  SELECT count(*) INTO v_apres
    FROM oo_carter_huile_r3_retour t JOIN public.__seo_gamme_conseil c ON c.sgc_id = t.id
   WHERE md5(coalesce(c.sgc_title, '') || chr(1) || coalesce(c.sgc_content, '')) = t.md5_apres;
  IF v_apres <> v_total THEN
    RAISE EXCEPTION 'mandat OU carter_huile_r3_retour : % texte(s) relu(s) conforme(s) sur %', v_apres, v_total;
  END IF;
  IF v_reste IS DISTINCT FROM (SELECT jsonb_object_agg(c.sgc_id, to_jsonb(c) - 'sgc_title' - 'sgc_content')
       FROM public.__seo_gamme_conseil c WHERE c.sgc_id IN (SELECT id FROM oo_carter_huile_r3_retour)) THEN
    RAISE EXCEPTION 'mandat OU carter_huile_r3_retour : une autre colonne a changé';
  END IF;
END
$oo_carter_huile_r3_retour$;
