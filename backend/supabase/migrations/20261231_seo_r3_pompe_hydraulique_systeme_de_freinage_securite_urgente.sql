-- =============================================================================
-- Migration : Pompe hydraulique système de freinage, page conseils R3, circuits sous pression, marche arrière et échappement
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1115, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou chiffon près d'un circuit sous pression, personne derrière la voiture, contrôle d'échappement à la main.
-- RETOUR : 20261231_seo_r3_pompe_hydraulique_systeme_de_freinage_securite_urgente.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_pompe_hydraulique_systeme_de_freinage_securite_urgente$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_pompe_hydraulique_systeme_de_freinage_securite_urgente (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_pompe_hydraulique_systeme_de_freinage_securite_urgente (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1115-S4_DEPOSE-1772410241', 'S4_DEPOSE', '1530e67bcf1a25ac441772a76d502cac', '1a3c397e762ab5368f14a08944d3f10b', 1,
     $sec_txt$<p><strong>Intervention sur circuit haute pression (150 à 200 bar). Dépressurisation complète obligatoire avant toute ouverture du circuit. Le liquide hydraulique sous pression projette à grande vitesse et les liquides LHM ou DOT sont nocifs au contact des muqueuses et des yeux.</strong></p>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p><strong>Intervention sur circuit haute pression (150 à 200 bar). Dépressurisation complète obligatoire avant toute ouverture du circuit. Le liquide hydraulique sous pression projette à grande vitesse et les liquides LHM ou DOT sont nocifs au contact des muqueuses et des yeux.</strong></p>$sec_txt$),
    ('conseil-1115-S4_DEPOSE-1772410241', 'S4_DEPOSE', '1530e67bcf1a25ac441772a76d502cac', '1a3c397e762ab5368f14a08944d3f10b', 2,
     $sec_txt$<li><strong>Dépressuriser le circuit hydraulique</strong> : couper le contact. Appuyer sur la pédale de frein à fond 25 à 30 fois consécutives, contact coupé, jusqu'à ce que la pédale devienne dure et résistante. Sur les systèmes Citroën avec suspension hydraulique, baisser également la suspension manuellement si possible pour décharger les sphères. Attendre 5 minutes supplémentaires.</li>$sec_txt$,
     $sec_txt$<li><strong>Dépressuriser le circuit hydraulique</strong> : couper le contact avant toute intervention. Ne manœuvrez pas la suspension pour tenter de supprimer la pression. Faites sécuriser le véhicule et contrôler la dépressurisation du circuit concerné selon la procédure du constructeur avant toute ouverture. Ni la hauteur de caisse, ni la dureté de la pédale, ni un nombre d'appuis ne prouvent que l'intervention est sûre.</li>$sec_txt$),
    ('conseil-1115-S4_DEPOSE-1772410241', 'S4_DEPOSE', '1530e67bcf1a25ac441772a76d502cac', '1a3c397e762ab5368f14a08944d3f10b', 3,
     $sec_txt$<li><strong>Déposer les raccords hydrauliques haute pression</strong> : utiliser des clés plates adaptées (doubles) pour dévisser chaque raccord sans tordre les tuyauteries. Obturer immédiatement chaque orifice ouvert avec des bouchons plastiques propres pour éviter toute introduction de poussières ou d'humidité dans le circuit hydraulique.</li>$sec_txt$,
     $sec_txt$<li><strong>Déposer les raccords hydrauliques haute pression</strong> : une fois la pression vérifiée, utiliser des clés plates adaptées (doubles) pour dévisser chaque raccord sans tordre les tuyauteries. Si du liquide apparaît au desserrage, n'insistez pas. Éloignez-vous et faites contrôler le circuit. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite. Obturer immédiatement chaque orifice ouvert avec des bouchons plastiques propres pour éviter toute introduction de poussières ou d'humidité dans le circuit hydraulique.</li>$sec_txt$),
    ('conseil-1115-S4_DEPOSE-1772410241', 'S4_DEPOSE', '1530e67bcf1a25ac441772a76d502cac', '1a3c397e762ab5368f14a08944d3f10b', 4,
     $sec_txt$<li><strong>Purger le circuit et remettre en service</strong> : remplir le réservoir de liquide hydraulique jusqu'au repère MAX. Rebrancher la batterie. Démarrer et laisser tourner la pompe pendant 2 à 3 minutes pour amorcer le circuit. Vérifier le niveau de liquide après pompage — il peut baisser de 10 à 20 % lors de la purge. Compléter si nécessaire.</li>$sec_txt$,
     $sec_txt$<li><strong>Purger le circuit et remettre en service</strong> : rebrancher la batterie une fois les raccords serrés. Utilisez uniquement le liquide prescrit pour le circuit exact du véhicule. Ne le choisissez ni à la couleur ni à la marque de la voiture. Faites contrôler en atelier la purge, l'étanchéité, la pression et l'efficacité du freinage avant toute remise en circulation. En cas de doute, de fuite, de voyant ou de pédale anormale, ne roulez pas. Faites transporter le véhicule.</li>$sec_txt$),
    ('conseil-1115-S5-1772410241', 'S5', '77f53995035ee782d85aad4697305be8', 'b5ef1ed617804652857a9e2213f3ace4', 1,
     $sec_txt$<li><strong>Ouvrir le circuit sans dépressurisation complète</strong> : une pression résiduelle de 150 à 200 bar dans le circuit hydraulique projette du liquide à très grande vitesse lors de l'ouverture d'un raccord. Une projection dans l'œil ou sur la peau à haute pression peut causer des blessures graves nécessitant une intervention médicale. Les 25 à 30 appuis pédale contact coupé sont non négociables.</li>$sec_txt$,
     $sec_txt$<li><strong>Ouvrir le circuit sans dépressurisation complète</strong> : une pression résiduelle de 150 à 200 bar dans le circuit hydraulique projette du liquide à très grande vitesse lors de l'ouverture d'un raccord. Une projection dans l'œil ou sur la peau à haute pression peut causer des blessures graves nécessitant une intervention médicale. Ne manœuvrez pas la suspension pour tenter de supprimer la pression. Faites sécuriser le véhicule et contrôler la dépressurisation du circuit concerné selon la procédure du constructeur avant toute ouverture. Ni la hauteur de caisse, ni la dureté de la pédale, ni un nombre d'appuis ne prouvent que l'intervention est sûre.</li>$sec_txt$),
    ('conseil-1115-S5-1772410241', 'S5', '77f53995035ee782d85aad4697305be8', 'b5ef1ed617804652857a9e2213f3ace4', 2,
     $sec_txt$<li><strong>Mélanger LHM et liquide DOT</strong> : les deux types de liquide hydraulique sont absolument incompatibles. Le LHM (minéral, vert) est à base d'huile minérale. Le DOT (synthétique) est à base de glycol. La moindre contamination croisée détruit les joints en caoutchouc du circuit en quelques heures et nécessite le rinçage complet du circuit et le remplacement de tous les composants à joints. Identifier le type de liquide sur l'étiquette du réservoir avant toute intervention.</li>$sec_txt$,
     $sec_txt$<li><strong>Mélanger LHM et liquide DOT</strong> : les deux types de liquide hydraulique sont absolument incompatibles. Le LHM (minéral, vert) est à base d'huile minérale. Le DOT (synthétique) est à base de glycol. La moindre contamination croisée détruit les joints en caoutchouc du circuit en quelques heures et nécessite le rinçage complet du circuit et le remplacement de tous les composants à joints. Utilisez uniquement le liquide prescrit pour le circuit exact du véhicule. Ne le choisissez ni à la couleur ni à la marque de la voiture.</li>$sec_txt$),
    ('conseil-1115-S5-1772410241', 'S5', '77f53995035ee782d85aad4697305be8', 'b5ef1ed617804652857a9e2213f3ace4', 3,
     $sec_txt$<li><strong>Négliger la purge du circuit</strong> : de l'air introduit dans les tuyauteries haute pression pendant l'ouverture des raccords provoque une assistance irrégulière, des coups de bélier hydrauliques et une cavitation de la pompe. Une purge complète du circuit (mise en pression, purge des freins si nécessaire) est systématique.</li>$sec_txt$,
     $sec_txt$<li><strong>Négliger la purge du circuit</strong> : de l'air introduit dans les tuyauteries haute pression pendant l'ouverture des raccords provoque une assistance irrégulière, des coups de bélier hydrauliques et une cavitation de la pompe. Faites contrôler en atelier la purge, l'étanchéité, la pression et l'efficacité du freinage avant toute remise en circulation. En cas de doute, de fuite, de voyant ou de pédale anormale, ne roulez pas. Faites transporter le véhicule.</li>$sec_txt$),
    ('conseil-1115-S6-1772410241', 'S6', 'e12477ef5a06a0ad635259ebaa78c175', 'd1f85e83ca19c4d55d969214c8e13a67', 1,
     $sec_txt$<ul>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><ul>$sec_txt$),
    ('conseil-1115-S6-1772410241', 'S6', 'e12477ef5a06a0ad635259ebaa78c175', 'd1f85e83ca19c4d55d969214c8e13a67', 2,
     $sec_txt$<li><strong>Test de l'assistance au freinage</strong> : couper le contact immédiatement après le démarrage, puis appuyer sur la pédale 10 fois à fond. Les 8 à 10 premiers appuis doivent rencontrer une résistance assistée souple. La pédale doit durcir progressivement à partir du 10e appui. Une pédale immédiatement dure dès le premier appui ou un durcissement avant le 5e appui indique une pression de circuit insuffisante.</li>$sec_txt$,
     $sec_txt$<li><strong>Test de l'assistance au freinage</strong> : le nombre d'appuis avant que la pédale durcisse ne permet pas de juger l'accumulateur ni la pompe. Faites contrôler la pression en atelier.</li>$sec_txt$),
    ('conseil-1115-S6-1772410241', 'S6', 'e12477ef5a06a0ad635259ebaa78c175', 'd1f85e83ca19c4d55d969214c8e13a67', 3,
     $sec_txt$<li><strong>Contrôle d'étanchéité de tous les raccords</strong> : passer une lingette propre sur chaque raccord hydraulique reconstruit pendant l'intervention après 5 minutes de fonctionnement moteur. Inspecter à nouveau après 15 minutes de fonctionnement à chaud. Une trace de liquide LHM (vert) ou DOT impose un reserrage immédiat ou un remplacement du joint.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle d'étanchéité de tous les raccords</strong> : après 5 minutes de fonctionnement du moteur, regardez à distance chaque raccord refait, sans approcher les mains. En cas de fuite suspectée, arrêtez le moteur, éloignez-vous et ne redémarrez pas. N'approchez ni main ni chiffon d'un raccord sous pression. Ne desserrez et ne resserrez rien. Faites contrôler le circuit en atelier selon la procédure du constructeur, avec vérification de la dépressurisation avant toute intervention. Ne roulez pas si vous avez un doute sur les freins. Un jet sous pression peut traverser la peau : si vous êtes touché, consultez immédiatement les urgences, même si la plaie paraît petite.</li>$sec_txt$),
    ('conseil-1115-S6-1772410241', 'S6', 'e12477ef5a06a0ad635259ebaa78c175', 'd1f85e83ca19c4d55d969214c8e13a67', 4,
     $sec_txt$<li><strong>Niveau de liquide hydraulique</strong> : vérifier le niveau dans le réservoir après la purge initiale. Le niveau peut baisser légèrement pendant les premiers cycles de chargement. Compléter jusqu'au repère MAX avec le liquide correct (LHM sur les systèmes Citroën/Peugeot hydrauliques, DOT 4 ou 5.1 sur les autres).</li>$sec_txt$,
     $sec_txt$<li><strong>Niveau de liquide hydraulique</strong> : vérifier le niveau dans le réservoir après la purge initiale. Le niveau peut baisser légèrement pendant les premiers cycles de chargement. Compléter jusqu'au repère MAX. Utilisez uniquement le liquide prescrit pour le circuit exact du véhicule. Ne le choisissez ni à la couleur ni à la marque de la voiture.</li>$sec_txt$),
    ('conseil-1115-S6-1772410241', 'S6', 'e12477ef5a06a0ad635259ebaa78c175', 'd1f85e83ca19c4d55d969214c8e13a67', 5,
     $sec_txt$<li><strong>Essai routier avec freinages successifs</strong> : effectuer 10 freinages francs à 50 km/h sur une route dégagée. L'assistance doit être présente et régulière du premier au dixième freinage. Sur les Citroën/Peugeot hydrauliques, vérifier également que la suspension maintient la hauteur de caisse sans affaissement ni oscillations anormales pendant les accélérations.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôle en atelier avant de reprendre la route</strong> : faites contrôler en atelier la purge, l'étanchéité, la pression et l'efficacité du freinage avant toute remise en circulation. En cas de doute, de fuite, de voyant ou de pédale anormale, ne roulez pas. Faites transporter le véhicule.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_hydraulique_systeme_de_freinage_securite_urgente) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1115' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_pompe_hydraulique_systeme_de_freinage_securite_urgente : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_pompe_hydraulique_systeme_de_freinage_securite_urgente : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_pompe_hydraulique_systeme_de_freinage_securite_urgente LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1115' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_pompe_hydraulique_systeme_de_freinage_securite_urgente WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_pompe_hydraulique_systeme_de_freinage_securite_urgente : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1115';
  END LOOP;
END
$sec_pompe_hydraulique_systeme_de_freinage_securite_urgente$;
