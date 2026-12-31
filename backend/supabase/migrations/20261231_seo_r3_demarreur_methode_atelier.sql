-- =============================================================================
-- Migration : Démarreur, page conseils R3, méthode complète, travail à confier à un atelier
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 2, 5 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- Demande de Fafa du 31 déc. 2026 : expliquer la méthode, confirmer « professionnel, en atelier ».
-- Les consignes de sécurité déjà en base gardent chaque condition et chaque interdiction.
-- RETOUR : 20261231_seo_r3_demarreur_methode_atelier.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_demarreur_methode_atelier$
DECLARE
  v_total constant integer := 5;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_demarreur_methode_atelier (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_demarreur_methode_atelier (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('7', 'S1', '9ec4fdf0414a4cc7ecbc12571c63544e', '8e692e7ddebb7a0b5d7b155955f80fde', 1,
     $sec_txt$<ul>
<li><strong>Niveau de difficulté</strong> : facile à intermédiaire (accessibilité variable selon véhicule).</li>
<li><strong>Temps estimé</strong> : 30 min à 2 h.</li>
<li><strong>Outils</strong> : clés à œil/douilles 10-13 mm, rallonge + cliquet, lampe.</li>
<li><strong>Précaution</strong> : débranchez impérativement la borne négative de la batterie — le câble B+ du démarreur est sous tension permanente.</li>
<li><strong>Accès</strong> : par le dessus (véhicules compacts) ou par le dessous (cric + chandelles nécessaires).</li>
</ul>$sec_txt$,
     $sec_txt$<ul>
<li><strong>Intervention</strong> : à faire par un professionnel, en atelier.</li>
<li><strong>Précaution</strong> : débrancher impérativement la borne négative de la batterie. Le câble principal du démarreur est sous tension permanente.</li>
<li><strong>Accès</strong> : par le dessus ou par le dessous selon le véhicule. Par le dessous, la voiture doit être posée sur un pont ou sur des chandelles.</li>
<li><strong>Temps</strong> : il dépend surtout de l'accès au démarreur.</li>
<li><strong>Outils</strong> : clés et douilles adaptées aux fixations, rallonge, cliquet, lampe et clé dynamométrique.</li>
</ul>$sec_txt$),
    ('10', 'S4_DEPOSE', '85d28c461c483e362e8b9aa0d566a80b', '193a19c4cdf53901ee411949343cf07d', 1,
     $sec_txt$<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/référence-auto/démarreur">fiche technique Démarreur</a> pour connaître les spécifications.</p>
- Démonter un <b>démarreur</b>.<br>- Débranchez la <b>batterie</b>.<br>- Levez et calez le véhicule si nécessaire.<br>-&nbsp;Identifiez la position du <b>démarreur</b>.<br>- Repérez les branchements et les positions des connexions du <b>démarreur</b>.<br>-&nbsp;Débranchez les connexions du <b>démarreur</b>.<br>- Analyser les points de fixation.<br>- Identifier les différentes fixations du <b>démarreur</b>.<br>Note&nbsp;: le démarreur peut être fixé soit à :<br>- la boîte de vitesse.<br>- la boîte de vitesse et l'arrière du <b>démarreur</b> au moteur.<br>- la boîte de vitesse par des différentes vis, et ces derniers servent à maintenir en place le groupe motopropulseur&nbsp; par exemple Volkswagen, Audi, Seat et Skoda.&nbsp;Dans ce type de fixations&nbsp; il faut faire soutenir le moteur avec les outils et aux points prévus par le constructeur, avant de retirer ces vis. N'appuyez jamais un cric au hasard sous le carter. Sans procédure adaptée, confiez l'intervention à un atelier.<br>- la boîte de vitesse, dans de nombreux autres cas ces mêmes vis sont reliées à des organes (support de&nbsp;<b>filtre à air</b>, support de canalisation etc.).<br>- Déposer votre <b>démarreur</b>.<br>- Après la dépose du <b>démarreur</b>, Il faut récupérer le guide qui sert pour le centrer sur la boîte de vitesse puisqu'il peut rester accroché sur la tête du <b>démarreur</b>.<br>- Récupérez le support de fixation à l'arrière du <b>démarreur</b> car il ne sera pas livré sur la nouvelle pièce.$sec_txt$,
     $sec_txt$<p><strong>À faire par un professionnel, en atelier.</strong> Voici les principales étapes. L'ordre exact, les outils et les couples de serrage sont ceux de la procédure du constructeur pour le véhicule.</p>
<p class="text-sm mb-3">📖 Avant de démonter, consultez la <a href="/reference-auto/demarreur">fiche technique Démarreur</a> pour connaître les spécifications.</p>
<ol>
<li><b>Confirmer la panne.</b> Tester d'abord la <b>batterie</b>, ses câbles et le relais de démarrage : ils donnent les mêmes signes qu'un <b>démarreur</b> en panne.</li>
<li><b>Immobiliser la voiture</b> sur un sol plat et stable, frein de stationnement serré, contact coupé.</li>
<li><b>Débrancher la batterie</b>, borne négative d'abord, comme le demande le constructeur. Tant qu'elle est branchée, le câble principal du démarreur reste sous tension.</li>
<li><b>Dégager l'accès.</b> Si l'accès se fait par le dessous, caler les roues qui restent au sol, lever la voiture aux points de levage prévus et la poser tout de suite sur des chandelles. Ne jamais travailler dessous si elle tient avec le cric seul. Retirer ensuite les pièces qui gênent.</li>
<li><b>Repérer puis débrancher les fils.</b> Noter la place de chaque branchement, puis débrancher le câble principal et le fil de commande du <b>démarreur</b>.</li>
<li><b>Identifier les fixations.</b> Le démarreur est fixé sur la boîte de vitesses, et parfois aussi au moteur par l'arrière. Ses vis peuvent tenir d'autres pièces, comme un support de <b>filtre à air</b> ou de canalisation.</li>
<li><b>Soutenir le moteur si ces vis le tiennent.</b> C'est le cas par exemple sur certaines Volkswagen et Audi. Faire soutenir le moteur avec les outils et aux points prévus par le constructeur, avant tout desserrage de ces vis. Ne jamais appuyer un cric au hasard sous le carter. Sans procédure adaptée, confier le véhicule à un atelier équipé pour cette opération.</li>
<li><b>Retirer le démarreur.</b> Le soutenir, retirer ses fixations en notant leur place, puis le sortir sans tirer sur les fils.</li>
<li><b>Récupérer les pièces à remonter</b> : le guide de centrage, qui peut rester accroché à la tête du démarreur, les cales s'il y en a, et le support arrière, qui n'est pas livré avec la pièce neuve.</li>
<li><b>Contrôler la couronne du volant moteur.</b> Si des dents sont usées ou cassées, la faire réparer ou remplacer avant de monter le démarreur neuf.</li>
</ol>$sec_txt$),
    ('11', 'S4_REPOSE', '371bcd38e6039bf1e493ecb2c0438ff5', 'e7b436b709ff465588bc27e2318e1dba', 1,
     $sec_txt$- Comparer le nouveau <b>démarreur</b> avec celui monté sur le véhicule avant de le remonté,&nbsp;s'assurez que les points de fixations et le nombre de dents soient identiques.<br>- Mettre en place le support de fixation arrière du <b>démarreur</b>.<br>- Remontez le <b>démarreur </b>et vérifiez qu'il soit bien positionné sur son guide.<br>- Serrer les différentes fixations du <b>démarreur</b>.<br>- Nettoyez à l'aide d'une brosse métallique les cosses qui pourraient être oxydées.<br>- Rebranchez les connexions du <b>démarreur</b>.<br>- Rebranchez la borne négative de la <b>batterie</b>.<br>- Vérifiez le bonfonctionnement du <b>démarreur</b>.
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/référence-auto/démarreur">fiche technique Démarreur</a>.</p>$sec_txt$,
     $sec_txt$<p><strong>À faire par un professionnel, en atelier.</strong> La batterie reste débranchée jusqu'à la fin du remontage.</p>
<ol>
<li><b>Comparer le démarreur neuf avec l'ancien</b> : points de fixation, nombre de dents, forme et branchements. S'il diffère, ne pas le monter.</li>
<li><b>Préparer le montage.</b> Remettre en place le support arrière et les cales, comme avant la dépose. Remplacer le guide de centrage s'il est usé. Nettoyer à la brosse métallique les cosses oxydées.</li>
<li><b>Présenter le démarreur</b> et vérifier qu'il est bien placé sur son guide. Engager ses vis à la main, sans forcer.</li>
<li><b>Serrer les fixations</b> au couple et dans l'ordre du constructeur. Si le moteur est soutenu, garder ce soutien tant que les vis qui le tiennent ne sont pas toutes serrées.</li>
<li><b>Rebrancher les fils</b> à leur place et serrer leurs écrous au couple du constructeur. Le faisceau ne doit toucher ni pièce mobile, ni pièce chaude.</li>
<li><b>Remonter les pièces retirées</b>, vérifier qu'aucun outil ne reste, puis redescendre la voiture.</li>
<li><b>Rebrancher la batterie</b>, borne négative en dernier.</li>
<li><b>Essayer le démarrage</b> à l'extérieur, loin des portes et des fenêtres, boîte au point mort ou sur P et frein serré. Ne jamais faire tourner le moteur dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. En cas de bruit anormal, de fumée ou d'odeur de brûlé, couper le contact et reprendre le contrôle.</li>
</ol>
<p class="text-sm mt-3">✅ Après remontage, vérifiez les spécifications dans la <a href="/reference-auto/demarreur">fiche technique Démarreur</a>.</p>$sec_txt$),
    ('795', 'S8', 'c6c3a875cb6b386d0e6246394f3260a4', 'eee5519df441759479e0200dadc75f84', 1,
     $sec_txt$<p>Oui, opération accessible. Débrancher la batterie, dévisser les 2-3 vis de fixation, débrancher les fils. Compter 1h à 2h selon l'accès.</p>$sec_txt$,
     $sec_txt$<p>Non, ce travail est à faire par un professionnel, en atelier. Après avoir isolé l'alimentation selon la procédure du constructeur, l'atelier repère et débranche les fils et vérifie ce que maintiennent les fixations. Si elles soutiennent le moteur ou la boîte, l'atelier soutient l'ensemble aux points prévus avant tout desserrage et jusqu'au serrage prescrit à la repose. Il soutient aussi le démarreur avant de le déposer, contrôle la couronne puis monte le démarreur neuf au couple prescrit.</p>$sec_txt$),
    ('conseil-2-S_GARAGE-1774724327110', 'S_GARAGE', 'ab312f6857fa7d89ecd352b851badcec', '3da3ee2237e048495e8a8fe433b458f3', 1,
     $sec_txt$<strong>Nous vous recommandons de confier cette intervention à un professionnel :</strong>$sec_txt$,
     $sec_txt$<strong>Le remplacement du démarreur est à faire par un professionnel, en atelier :</strong>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_demarreur_methode_atelier) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '2' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_demarreur_methode_atelier : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_demarreur_methode_atelier : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_demarreur_methode_atelier LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '2' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_demarreur_methode_atelier WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_demarreur_methode_atelier : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '2';
  END LOOP;
END
$sec_demarreur_methode_atelier$;
