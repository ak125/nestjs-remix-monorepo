-- =============================================================================
-- Migration : Poulie vilebrequin, page conseils R3, consignes dangereuses relevées par Codex dans le groupe 8
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3213, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gaz d'échappement, fuite sous pression, chute au levage, poussière de frein, remise en marche, essai de freins sur route.
-- RETOUR : 20261231_seo_r3_poulie_vilebrequin_reprise_groupe_8.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_poulie_vilebrequin_reprise_groupe_8$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_poulie_vilebrequin_reprise_groupe_8 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_poulie_vilebrequin_reprise_groupe_8 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3213-S4_DEPOSE', 'S4_DEPOSE', '2a9f6cb8d5d87a13c1bcdee3dbbdad33', '4ae5fe071bc35944c92e815df2b074d1', 1,
     $sec_txt$<b>1.</b> Déposer la courroie$sec_txt$,
     $sec_txt$<b>1.</b> Moteur arrêté et froid, coupez le contact. Éloignez la clé, y compris la clé mains libres, et empêchez toute remise en marche selon la procédure du constructeur. Si vous ne maîtrisez pas la mise en sécurité du véhicule, confiez l'intervention à un professionnel qualifié. Si vous devez lever la voiture, calez les roues qui restent au sol, posez-la sur des chandelles et ne travaillez jamais dessous si elle tient avec le cric seul. Déposer la courroie$sec_txt$),
    ('conseil-3213-S4_DEPOSE', 'S4_DEPOSE', '2a9f6cb8d5d87a13c1bcdee3dbbdad33', '4ae5fe071bc35944c92e815df2b074d1', 2,
     $sec_txt$<b>2.</b> Bloquer le volant moteur (outil de maintien dans la couronne de démarreur ou bloquer en vitesse sur les manuelles).<br>$sec_txt$,
     $sec_txt$<b>2.</b> Utilisez le dispositif de maintien prescrit.<br>$sec_txt$),
    ('conseil-3213-S4_DEPOSE', 'S4_DEPOSE', '2a9f6cb8d5d87a13c1bcdee3dbbdad33', '4ae5fe071bc35944c92e815df2b074d1', 3,
     $sec_txt$<b>3.</b> Dévisser la vis/boulon central de la poulie (sens horaire = desserrage standard, mais certains moteurs ont un filetage inversé — vérifier).<br>$sec_txt$,
     $sec_txt$<b>3.</b> Vérifiez le sens du filetage et suivez la procédure de desserrage, de remplacement et de serrage propre au moteur.<br>$sec_txt$),
    ('670', 'S4_REPOSE', '1ac983b79f522edda20f1e2a239f0a3a', 'd194831474f8274064777a73be981156', 1,
     $sec_txt$- Serrez la vis de fixation de la <b>poulie vilebrequin</b>.$sec_txt$,
     $sec_txt$- Serrez la vis de fixation de la <b>poulie vilebrequin</b> selon la procédure de remplacement et de serrage propre au moteur. En cas de doute sur le calage ou la fixation, ne démarrez pas.$sec_txt$),
    ('conseil-3213-S5', 'S5', '2a951d74230fe22ae3467980a1069db9', '8fae1831f07d3395fa36f6da9a51c57f', 1,
     $sec_txt$Ne pas bloquer le volant moteur avant de desserrer la vis centrale — la vis est serrée à 200-400 Nm, le vilebrequin tourne si non bloqué$sec_txt$,
     $sec_txt$Desserrer la vis centrale sans le dispositif de maintien prescrit : le vilebrequin peut tourner$sec_txt$),
    ('conseil-3213-S6', 'S6', '31b63b47a36d9bff2350f23612b78c04', '98cce7499002cf853543bbf6924532d9', 1,
     $sec_txt$Après le remplacement de la poulie vilebrequin :<br>$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p>Après le remplacement de la poulie vilebrequin :<br>$sec_txt$),
    ('conseil-3213-S6', 'S6', '31b63b47a36d9bff2350f23612b78c04', '98cce7499002cf853543bbf6924532d9', 2,
     $sec_txt$<li><b>Couple de serrage :</b> vis centrale = 200-400 Nm + angle selon constructeur (souvent 90° supplémentaires). Utiliser impérativement une clé dynamométrique</li>$sec_txt$,
     $sec_txt$<li><b>Serrage de la vis centrale :</b> suivez la procédure de remplacement et de serrage propre au moteur, avec une clé dynamométrique. En cas de doute sur le calage ou la fixation, ne démarrez pas.</li>$sec_txt$),
    ('conseil-3213-S6', 'S6', '31b63b47a36d9bff2350f23612b78c04', '98cce7499002cf853543bbf6924532d9', 3,
     $sec_txt$<b>Test moteur :</b> au ralenti,$sec_txt$,
     $sec_txt$<b>Test moteur :</b> capot ouvert, gardez les mains, les cheveux et les vêtements loin des courroies et des poulies. Au ralenti,$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_poulie_vilebrequin_reprise_groupe_8) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3213' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_poulie_vilebrequin_reprise_groupe_8 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_poulie_vilebrequin_reprise_groupe_8 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_poulie_vilebrequin_reprise_groupe_8 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3213' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_poulie_vilebrequin_reprise_groupe_8 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_poulie_vilebrequin_reprise_groupe_8 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3213';
  END LOOP;
END
$sec_poulie_vilebrequin_reprise_groupe_8$;
