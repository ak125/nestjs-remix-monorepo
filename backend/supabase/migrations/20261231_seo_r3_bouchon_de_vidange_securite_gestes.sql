-- =============================================================================
-- Migration : Bouchon de vidange, page conseils R3, gestes dangereux
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 593, 3 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : ces pages faisaient purger un circuit chaud ouvert, ou contrôler dessous moteur en marche.
-- RETOUR : 20261231_seo_r3_bouchon_de_vidange_securite_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_bouchon_de_vidange_securite_gestes$
DECLARE
  v_total constant integer := 3;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_bouchon_de_vidange_securite_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_bouchon_de_vidange_securite_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-593-S6', 'S6', '7e0b86dc6d10c952f2e31729fdb3efb2', 'bf92085cd15039ced4c06874df6d79bc', 1,
     $sec_txt$démarrer le moteur et s'assurer que$sec_txt$,
     $sec_txt$démarrer le moteur à l'extérieur, loin des portes et des fenêtres, jamais dans un garage, même porte ouverte, et s'assurer que$sec_txt$),
    ('conseil-593-S6', 'S6', '7e0b86dc6d10c952f2e31729fdb3efb2', 'bf92085cd15039ced4c06874df6d79bc', 2,
     $sec_txt$<strong>Inspection sous le véhicule moteur tournant</strong> : laisser le moteur tourner au ralenti 2 minutes et inspecter à nouveau sous le véhicule. Aucune goutte d'huile ne doit tomber du bouchon ou du carter. Une fuite active nécessite un arrêt immédiat.$sec_txt$,
     $sec_txt$<strong>Contrôle du sol, moteur arrêté</strong> : après 2 minutes au ralenti, arrêter le moteur et regarder le sol sous le carter. Aucune goutte d'huile ne doit être tombée. Une fuite active nécessite un arrêt immédiat. Si une goutte est tombée, ne redémarrez pas et faites reprendre le montage. Ne vous glissez jamais sous une voiture dont le moteur tourne, même sur chandelles. Ne faites jamais tourner le moteur dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer.$sec_txt$),
    ('conseil-593-S6', 'S6', '7e0b86dc6d10c952f2e31729fdb3efb2', 'bf92085cd15039ced4c06874df6d79bc', 3,
     $sec_txt$inspecter visuellement le bouchon depuis le dessous du véhicule.$sec_txt$,
     $sec_txt$contrôler visuellement le bouchon, moteur arrêté. Avant de regarder sous la voiture, immobilisez-la et faites-la soutenir aux points prescrits sur un pont ou des chandelles adaptés. Ne passez jamais dessous sur un simple cric.$sec_txt$),
    ('conseil-593-S4_REPOSE', 'S4_REPOSE', '0e9b77c3d8612dcc38f49a2d9ac6cf31', 'e189464464c01c5351d75b1e6fac128f', 1,
     $sec_txt$démarrez le moteur et laissez tourner 2 minutes. Vérifiez sous le véhicule qu'aucune fuite ne se produit autour du bouchon de vidange. Éteignez le moteur, attendez 5 minutes, et vérifiez à nouveau$sec_txt$,
     $sec_txt$démarrez le moteur à l'extérieur, loin des portes et des fenêtres, et laissez tourner 2 minutes. Ne le faites jamais dans un garage, même porte ouverte : les gaz d'échappement peuvent tuer. En cas de fuite ou de voyant de pression persistant, coupez immédiatement le moteur. Pour contrôler l'étanchéité, coupez le moteur, immobilisez la voiture et regardez le sol depuis le côté, sans vous glisser dessous. En cas de fuite, ne redémarrez pas. Attendez 5 minutes après l'arrêt, puis vérifiez à nouveau$sec_txt$),
    ('conseil-593-S4_DEPOSE', 'S4_DEPOSE', '55d768156eae43dc434e65e5590ff17d', '86a0de659a311cfa2ee201bfbfdc4fb6', 1,
     $sec_txt$<p>Le remplacement ou la réintégration d$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>Le remplacement ou la réintégration d$sec_txt$),
    ('conseil-593-S4_DEPOSE', 'S4_DEPOSE', '55d768156eae43dc434e65e5590ff17d', '86a0de659a311cfa2ee201bfbfdc4fb6', 2,
     $sec_txt$ de vidange s'effectue lors de cha$sec_txt$,
     $sec_txt$ de vidange se fait lors de cha$sec_txt$),
    ('conseil-593-S4_DEPOSE', 'S4_DEPOSE', '55d768156eae43dc434e65e5590ff17d', '86a0de659a311cfa2ee201bfbfdc4fb6', 3,
     $sec_txt$L'huile chaude est cependant dangereuse : attendre 10 à 15 minutes après l'arrêt pour qu'elle revienne à une température supportable (environ 50-60 °C) avant de travailler sous le véhicule.$sec_txt$,
     $sec_txt$L'huile chaude peut brûler gravement. Moteur coupé, laissez refroidir l'huile et le carter avant d'intervenir. Un délai fixe ne garantit pas l'absence de brûlure. Portez les protections adaptées et gardez les mains hors du jet.$sec_txt$),
    ('conseil-593-S4_DEPOSE', 'S4_DEPOSE', '55d768156eae43dc434e65e5590ff17d', '86a0de659a311cfa2ee201bfbfdc4fb6', 4,
     $sec_txt$monter sur chandelles ou utiliser des cales de surélévation.$sec_txt$,
     $sec_txt$avant de regarder sous la voiture, immobilisez-la et faites-la soutenir aux points prescrits sur un pont ou des chandelles adaptés. Ne passez jamais dessous sur un simple cric.$sec_txt$),
    ('conseil-593-S4_DEPOSE', 'S4_DEPOSE', '55d768156eae43dc434e65e5590ff17d', '86a0de659a311cfa2ee201bfbfdc4fb6', 5,
     $sec_txt$Lors du dernier demi-tour, tenir le bouchon à la main pour contrôler l'écoulement. L'huile chaude peut couler rapidement dès que le bouchon se dégage.$sec_txt$,
     $sec_txt$Gardez les mains et le visage hors du jet : l'huile peut couler rapidement dès que le bouchon se dégage.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bouchon_de_vidange_securite_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '593' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_bouchon_de_vidange_securite_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_bouchon_de_vidange_securite_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_bouchon_de_vidange_securite_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '593' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_bouchon_de_vidange_securite_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_bouchon_de_vidange_securite_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '593';
  END LOOP;
END
$sec_bouchon_de_vidange_securite_gestes$;
