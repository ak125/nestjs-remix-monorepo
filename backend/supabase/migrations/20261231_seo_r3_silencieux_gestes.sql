-- =============================================================================
-- Migration : Silencieux, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 26, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_silencieux_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_silencieux_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_silencieux_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_silencieux_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-26-S4_REPOSE', 'S4_REPOSE', '1d9b03b571a1edd6e8f12dfea89945ea', '425810b309fd5c080db330dbeab96e10', 1,
     $sec_txt$<li><strong>Démarrer le véhicule et contrôler l'étanchéité</strong> à froid puis à chaud avec la main ou un détecteur de fumée : passer sous le véhicule (moteur arrêté et refroidi) pour inspecter tous les raccords.</li>$sec_txt$,
     $sec_txt$<li><strong>Démarrer le véhicule et contrôler l'étanchéité</strong> : écoutez depuis le côté de la voiture, sans vous glisser dessous. Un bruit de souffle fait suspecter une fuite. Ne cherchez pas la fuite à la main. Coupez le moteur, laissez refroidir complètement et faites contrôler l'étanchéité avec l'équipement adapté.</li>$sec_txt$),
    ('conseil-26-S6', 'S6', 'a83e00b307af72caced0b79eb43f016a', '0688cb1747afd681d7dbaf1dc14c0bb6', 1,
     $sec_txt$<li><strong>Contrôler visuellement l'absence de fuite à froid</strong> : passer la main (prudemment) le long des jonctions et des colliers pour détecter tout courant d'air froid caractéristique d'une fuite de gaz non brûlés.</li>$sec_txt$,
     $sec_txt$<li><strong>Contrôler le montage avant de démarrer</strong> : moteur coupé et ligne froide, regarder chaque jonction et chaque collier.</li>$sec_txt$),
    ('conseil-26-S6', 'S6', 'a83e00b307af72caced0b79eb43f016a', '0688cb1747afd681d7dbaf1dc14c0bb6', 2,
     $sec_txt$<li><strong>Démarrer le moteur et laisser chauffer à température normale</strong> : inspecter toutes les jonctions avec un chiffon propre ou une source de fumée légère pour détecter d'éventuelles fuites de gaz chauds sous pression.</li>$sec_txt$,
     $sec_txt$<li><strong>Démarrer le moteur et laisser chauffer à température normale</strong> : écouter depuis le côté de la voiture, sans se glisser dessous. Ne cherchez pas la fuite à la main. Coupez le moteur, laissez refroidir complètement et faites contrôler l'étanchéité avec l'équipement adapté.</li>$sec_txt$),
    ('conseil-26-S6', 'S6', 'a83e00b307af72caced0b79eb43f016a', '0688cb1747afd681d7dbaf1dc14c0bb6', 3,
     $sec_txt$<li><strong>Vérifier l'absence de contact entre le silencieux et la carrosserie</strong> : passer la main sous le véhicule le long du silencieux pour contrôler les jeux de garde avec la jupe, le train arrière et les passages de roue.</li>$sec_txt$,
     $sec_txt$<li><strong>Vérifier l'absence de contact entre le silencieux et la carrosserie</strong> : moteur coupé et ligne complètement refroidie, voiture soutenue sur un pont ou des chandelles, contrôler les jeux de garde avec la jupe, le train arrière et les passages de roue.</li>$sec_txt$),
    ('conseil-26-S8', 'S8', '862efefeeaadeb17c3e34f660a2f1bb8', 'ef15673119f379d67601c108eb4e42e3', 1,
     $sec_txt$<p>Sur quelques jours, le moteur continue de fonctionner. Mais plusieurs risques existent : le niveau sonore peut dépasser les seuils réglementaires (infraction au code de la route et motif de refus au contrôle technique), des gaz nocifs peuvent remonter vers l'habitacle si la perforation est positionnée sous le plancher, et la fissure s'agrandit progressivement avec les cycles thermiques. L'intervention doit être planifiée dans les jours qui suivent la détection.</p>
$sec_txt$,
     $sec_txt$<p>Ne roulez pas avec une fuite suspectée. Si vous roulez déjà, arrêtez-vous dès que vous pouvez le faire en sécurité, coupez le moteur et faites sortir tout le monde à l'air libre, à l'écart de la circulation. Ne redémarrez pas. Faites remorquer la voiture. En cas de suspicion d'intoxication, appelez immédiatement les secours depuis un endroit sûr, en France le 15, le 18 ou le 112.</p>
$sec_txt$),
    ('conseil-26-S8', 'S8', '862efefeeaadeb17c3e34f660a2f1bb8', 'ef15673119f379d67601c108eb4e42e3', 2,
     $sec_txt$<p>Localiser la fuite en faisant tourner le moteur au ralenti et en passant votre main protégée le long de toute la ligne d'échappement à distance. Une zone de gaz chauds ou de souffle indique la localisation précise de la fuite. Les jonctions entre le silencieux et le tube intermédiaire sont des points de faiblesse fréquents, tout comme les soudures de renforcement sur le corps du silencieux. Un test à la fumée ou à la bougie d'encens peut faciliter le repérage.</p>$sec_txt$,
     $sec_txt$<p>Un bruit de souffle ou des traces de suie, moteur coupé et ligne froide, font suspecter une fuite. Ne cherchez pas la fuite à la main. Coupez le moteur, laissez refroidir complètement et faites contrôler l'étanchéité avec l'équipement adapté. Les jonctions entre le silencieux et le tube intermédiaire sont des points de faiblesse fréquents, tout comme les soudures de renforcement sur le corps du silencieux. Un atelier peut faire un test à la fumée.</p>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_silencieux_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '26' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_silencieux_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_silencieux_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_silencieux_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '26' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_silencieux_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_silencieux_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '26';
  END LOOP;
END
$sec_silencieux_gestes$;
