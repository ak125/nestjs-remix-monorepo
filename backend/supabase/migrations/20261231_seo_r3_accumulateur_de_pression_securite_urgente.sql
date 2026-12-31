-- =============================================================================
-- Migration : Accumulateur de pression, page conseils R3, circuits sous pression, marche arrière et échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1064, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou chiffon près d'un circuit sous pression, personne derrière la voiture, contrôle d'échappement à la main.
-- RETOUR : 20261231_seo_r3_accumulateur_de_pression_securite_urgente.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_accumulateur_de_pression_securite_urgente$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_accumulateur_de_pression_securite_urgente (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_accumulateur_de_pression_securite_urgente (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1064-S4_DEPOSE-1772409919', 'S4_DEPOSE', '9ce5e32102edd010ea303e7f63da10d1', '0b82b71c71cdc5e401de554fe8cdd0b9', 1,
     $sec_txt$<p><strong>Intervention sur circuit haute pression (jusqu'à 200 bar). La dépressurisation complète est impérative avant toute ouverture d'un raccord hydraulique. Un circuit sous pression ouvert sans précaution projette du liquide hydraulique LHM ou DOT à très grande vitesse, pouvant causer des blessures graves.</strong></p>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p><strong>Intervention sur circuit haute pression (jusqu'à 200 bar). La dépressurisation complète est impérative avant toute ouverture d'un raccord hydraulique. Un circuit sous pression ouvert sans précaution projette du liquide hydraulique LHM ou DOT à très grande vitesse, pouvant causer des blessures graves.</strong></p>$sec_txt$),
    ('conseil-1064-S4_DEPOSE-1772409919', 'S4_DEPOSE', '9ce5e32102edd010ea303e7f63da10d1', '0b82b71c71cdc5e401de554fe8cdd0b9', 2,
     $sec_txt$<li><strong>Dépressuriser le circuit hydraulique</strong> : couper le contact et appuyer sur la pédale de frein 25 à 30 fois d'affilée, à fond, contact coupé. La pédale doit progressivement devenir dure et résistante — c'est la preuve que la pression de l'accumulateur est dissipée. Sur les Citroën avec suspension hydraulique, appuyer également sur le bouton de relevage/abaissement de la suspension pour vider les sphères de suspension.</li>$sec_txt$,
     $sec_txt$<li><strong>Dépressuriser le circuit hydraulique</strong> : couper le contact avant toute intervention. Ne manœuvrez pas la suspension pour tenter de supprimer la pression. Faites sécuriser le véhicule et contrôler la dépressurisation du circuit concerné selon la procédure du constructeur avant toute ouverture. Ni la hauteur de caisse, ni la dureté de la pédale, ni un nombre d'appuis ne prouvent que l'intervention est sûre.</li>$sec_txt$),
    ('conseil-1064-S4_DEPOSE-1772409919', 'S4_DEPOSE', '9ce5e32102edd010ea303e7f63da10d1', '0b82b71c71cdc5e401de554fe8cdd0b9', 3,
     $sec_txt$<li><strong>Déposer l'accumulateur</strong> : utiliser une clé adaptée à la taille du corps (souvent 30, 32 ou 36 mm selon le modèle). Desserrer lentement — un léger suintement hydraulique est attendu et normal, signe que la dépressurisation n'est pas totale. Continuer à dévisser progressivement en laissant le liquide s'écouler. Récupérer le joint plat ou torique qui se détache souvent avec l'accumulateur.</li>$sec_txt$,
     $sec_txt$<li><strong>Déposer l'accumulateur</strong> : utiliser une clé adaptée à la taille du corps (souvent 30, 32 ou 36 mm selon le modèle). Ne desserrer qu'une fois la pression vérifiée. Si du liquide apparaît au desserrage, n'insistez pas. Éloignez-vous et faites contrôler le circuit. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Récupérer le joint plat ou torique qui se détache souvent avec l'accumulateur.</li>$sec_txt$),
    ('conseil-1064-S4_DEPOSE-1772409919', 'S4_DEPOSE', '9ce5e32102edd010ea303e7f63da10d1', '0b82b71c71cdc5e401de554fe8cdd0b9', 4,
     $sec_txt$<li><strong>Purger et remettre en service</strong> : vérifier le niveau de liquide hydraulique dans le réservoir. Démarrer le moteur et laisser la pompe monter en pression. Sur les systèmes Citroën, la suspension doit se relever à la hauteur normale en moins de 30 secondes. Appuyer plusieurs fois sur la pédale de frein pour valider la pression.</li>$sec_txt$,
     $sec_txt$<li><strong>Purger et remettre en service</strong> : utilisez uniquement le liquide prescrit pour le circuit exact du véhicule. Ne le choisissez ni à la couleur ni à la marque de la voiture. Faites contrôler en atelier la purge, l'étanchéité, la pression et l'efficacité du freinage avant toute remise en circulation. En cas de doute, de fuite, de voyant ou de pédale anormale, ne roulez pas. Faites transporter le véhicule.</li>$sec_txt$),
    ('conseil-1064-S5-1772409919', 'S5', '66d4af1bc44b91aa338b5aa3901ed70c', 'a86efef88418f90670503ba1f74154cc', 1,
     $sec_txt$<li><strong>Ouvrir le circuit sans dépressurisation complète</strong> : le circuit de freinage hydraulique Citroën/Peugeot peut maintenir une pression résiduelle de 150 à 200 bar plusieurs minutes après l'arrêt du moteur. À cette pression, du liquide projeté traverse la peau et provoque des embolies graisseuses potentiellement mortelles. Toujours effectuer les 25 à 30 appuis sur pédale contact coupé et attendre que la pédale soit dure avant d'ouvrir un raccord.</li>$sec_txt$,
     $sec_txt$<li><strong>Ouvrir le circuit sans dépressurisation complète</strong> : le circuit de freinage hydraulique Citroën/Peugeot peut maintenir une pression résiduelle de 150 à 200 bar plusieurs minutes après l'arrêt du moteur. À cette pression, du liquide projeté traverse la peau et provoque des embolies graisseuses potentiellement mortelles. Ne manœuvrez pas la suspension pour tenter de supprimer la pression. Faites sécuriser le véhicule et contrôler la dépressurisation du circuit concerné selon la procédure du constructeur avant toute ouverture. Ni la hauteur de caisse, ni la dureté de la pédale, ni un nombre d'appuis ne prouvent que l'intervention est sûre.</li>$sec_txt$),
    ('conseil-1064-S5-1772409919', 'S5', '66d4af1bc44b91aa338b5aa3901ed70c', 'a86efef88418f90670503ba1f74154cc', 2,
     $sec_txt$<li><strong>Omettre la purge après montage</strong> : si de l'air a été introduit dans le circuit de freinage hydraulique pendant l'ouverture du raccord, l'assistance ne fonctionne pas correctement. Sur les systèmes Citroën LDS/LHM, la pompe hydraulique doit pouvoir évacuer l'air en quelques cycles. Si la pédale reste spongieuse après 5 minutes de fonctionnement, une purge complète du circuit de freinage s'impose.</li>$sec_txt$,
     $sec_txt$<li><strong>Omettre la purge après montage</strong> : si de l'air a été introduit dans le circuit de freinage hydraulique pendant l'ouverture du raccord, l'assistance ne fonctionne pas correctement. Faites contrôler en atelier la purge, l'étanchéité, la pression et l'efficacité du freinage avant toute remise en circulation. En cas de doute, de fuite, de voyant ou de pédale anormale, ne roulez pas. Faites transporter le véhicule.</li>$sec_txt$),
    ('conseil-1064-S5-1772409919', 'S5', '66d4af1bc44b91aa338b5aa3901ed70c', 'a86efef88418f90670503ba1f74154cc', 3,
     $sec_txt$<li><strong>Remplacer l'accumulateur sans vérifier la pompe hydraulique</strong> : si la pompe tourne en permanence avec un accumulateur neuf, la pompe elle-même est défaillante. Diagnostiquer les deux pièces avant commande. Tester en coupant le moteur et en comptant les appuis pédale avant durcissement : 10 à 20 appuis = accumulateur sain ; moins de 5 appuis avec accumulateur neuf = pompe défaillante.</li>$sec_txt$,
     $sec_txt$<li><strong>Remplacer l'accumulateur sans vérifier la pompe hydraulique</strong> : si la pompe tourne en permanence avec un accumulateur neuf, la pompe, l'accumulateur ou une fuite peuvent être en cause. Diagnostiquer les deux pièces avant commande. Un nombre d'appuis sur la pédale ne permet pas de dire laquelle est en cause : faites contrôler le circuit en atelier.</li>$sec_txt$),
    ('conseil-1064-S6-1772409919', 'S6', '07daf4da9078b53cde6a71c17a687884', '5670ccec7e4d059a64a3fd891b8a0582', 1,
     $sec_txt$<ul>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><ul>$sec_txt$),
    ('conseil-1064-S6-1772409919', 'S6', '07daf4da9078b53cde6a71c17a687884', '5670ccec7e4d059a64a3fd891b8a0582', 2,
     $sec_txt$<li><strong>Test de l'assistance au freinage</strong> : couper le moteur et appuyer sur la pédale de frein à fond 10 fois de suite. Compter le nombre d'appuis avant que la pédale devienne dure et résistante. Un accumulateur neuf et correctement préchargé doit tenir 10 à 20 appuis. Moins de 5 appuis avec une pièce neuve indique une précharge azote incorrecte ou une membrane interne défaillante — retourner la pièce.</li>$sec_txt$,
     $sec_txt$<li><strong>Test de l'assistance au freinage</strong> : le nombre d'appuis avant que la pédale durcisse ne permet pas de juger l'accumulateur ni la pompe. Faites contrôler la pression en atelier.</li>$sec_txt$),
    ('conseil-1064-S6-1772409919', 'S6', '07daf4da9078b53cde6a71c17a687884', '5670ccec7e4d059a64a3fd891b8a0582', 3,
     $sec_txt$<li><strong>Contrôle d'étanchéité au raccord</strong> : après 5 minutes de fonctionnement sous pression, inspecter visuellement la zone du raccord avec une lingette propre. Toute trace de liquide LHM (vert) ou LDS (jaune/vert) impose un reserrage ou un remplacement du joint. Laisser tourner le moteur 15 minutes supplémentaires et refaire l'inspection — les fuites à chaud apparaissent souvent en second contrôle.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle d'étanchéité au raccord</strong> : après 5 minutes de fonctionnement, regardez la zone du raccord à distance, sans approcher les mains. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression. Ne desserrez et ne resserrez rien. Faites contrôler le circuit en atelier selon la procédure du constructeur, avec vérification de la dépressurisation avant toute intervention. Ne roulez pas si vous avez un doute sur les freins. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.</li>$sec_txt$),
    ('conseil-1064-S6-1772409919', 'S6', '07daf4da9078b53cde6a71c17a687884', '5670ccec7e4d059a64a3fd891b8a0582', 4,
     $sec_txt$<li><strong>Vérification du niveau de liquide hydraulique</strong> : compléter le réservoir si le niveau a baissé pendant l'opération. Sur les systèmes Citroën, le réservoir de liquide LHM/LDS se situe généralement dans le compartiment moteur. Ne jamais mélanger LHM (minéral, vert) avec du DOT (synthétique, incolore/brun) — incompatibilité totale qui détruit les joints en quelques heures.</li>$sec_txt$,
     $sec_txt$<li><strong>Vérification du niveau de liquide hydraulique</strong> : compléter le réservoir si le niveau a baissé pendant l'opération. Sur les systèmes Citroën, le réservoir de liquide LHM/LDS se situe généralement dans le compartiment moteur. Utilisez uniquement le liquide prescrit pour le circuit exact du véhicule. Ne le choisissez ni à la couleur ni à la marque de la voiture. Ne jamais mélanger LHM et DOT — incompatibilité totale qui détruit les joints en quelques heures.</li>$sec_txt$),
    ('conseil-1064-S6-1772409919', 'S6', '07daf4da9078b53cde6a71c17a687884', '5670ccec7e4d059a64a3fd891b8a0582', 5,
     $sec_txt$<li><strong>Essai sur route avec freinages successifs</strong> : effectuer 5 à 10 freinages francs à vitesse modérée. L'assistance doit être présente et constante du premier au dixième freinage. Sur les Citroën avec suspension hydraulique, vérifier également le maintien de hauteur de caisse en virage et sur obstacles — un accumulateur de freinage neuf ne doit pas modifier le comportement de la suspension.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle en atelier avant de reprendre la route</strong> : faites contrôler en atelier la purge, l'étanchéité, la pression et l'efficacité du freinage avant toute remise en circulation. En cas de doute, de fuite, de voyant ou de pédale anormale, ne roulez pas. Faites transporter le véhicule.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_accumulateur_de_pression_securite_urgente) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1064' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_accumulateur_de_pression_securite_urgente : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_accumulateur_de_pression_securite_urgente : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_accumulateur_de_pression_securite_urgente LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1064' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_accumulateur_de_pression_securite_urgente WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_accumulateur_de_pression_securite_urgente : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1064';
  END LOOP;
END
$sec_accumulateur_de_pression_securite_urgente$;
