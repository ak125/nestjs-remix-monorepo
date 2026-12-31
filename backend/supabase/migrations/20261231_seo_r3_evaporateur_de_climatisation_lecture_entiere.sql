-- =============================================================================
-- Migration : Évaporateur de climatisation, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 471, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_evaporateur_de_climatisation_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_evaporateur_de_climatisation_lecture_entiere$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_evaporateur_de_climatisation_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_evaporateur_de_climatisation_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('377', 'S4_DEPOSE', 'fd59b2531de771aed7d8a20edf7aaab8', '1dc043c7b687eb7077fd136b4f6e4dc1', 1,
     $sec_txt$- Dépressuriser le <b>circuit de refroidissement</b>.<br>$sec_txt$,
     $sec_txt$- Moteur arrêté et complètement froid, dépressuriser le <b>circuit de refroidissement</b>. N'ouvrez jamais le circuit quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement.<br>$sec_txt$),
    ('377', 'S4_DEPOSE', 'fd59b2531de771aed7d8a20edf7aaab8', '1dc043c7b687eb7077fd136b4f6e4dc1', 2,
     $sec_txt$- Démontez tous le tableau de bord.<br>$sec_txt$,
     $sec_txt$- Si la voiture a des airbags, faites déposer par un professionnel formé ceux du volant et du tableau de bord : ils peuvent se déclencher et blesser gravement. Ne démontez pas le tableau de bord avant cela.<br>- Démontez tous le tableau de bord.<br>$sec_txt$),
    ('377', 'S4_DEPOSE', 'fd59b2531de771aed7d8a20edf7aaab8', '1dc043c7b687eb7077fd136b4f6e4dc1', 3,
     $sec_txt$il doit être fait par un professionnel si non il faut se référé à la revue technique de vote voiture.<br>- Videz le circuit de climatisation.<br>$sec_txt$,
     $sec_txt$faites appel à un professionnel. Confiez à un professionnel habilité la récupération du fluide, l'ouverture du circuit, la dépose et la repose de l'évaporateur, les raccordements, les contrôles et la recharge. Ne débranchez pas vous-même les canalisations de climatisation. Les étapes suivantes décrivent son travail.<br>- Le professionnel habilité récupère le fluide avant tout démontage. Ce fluide est sous pression et peut geler la peau et les yeux.<br>$sec_txt$),
    ('377', 'S4_DEPOSE', 'fd59b2531de771aed7d8a20edf7aaab8', '1dc043c7b687eb7077fd136b4f6e4dc1', 4,
     $sec_txt$Évacuer un maximum de liquide de refroidissement de l'aérotherme à l'aide d'une soufflette placée en entrée, placer un récipient pour récupérer le liquide de refroidissement.<br>$sec_txt$,
     $sec_txt$Faites récupérer le liquide de refroidissement à froid selon la procédure du constructeur, sans soufflette.<br>$sec_txt$),
    ('378', 'S4_REPOSE', '52a45a084a9a64a26ae302dff1341451', '77f10cfdf8fe646b571de0c33d9d843f', 1,
     $sec_txt$(climatisation, chauffage, éclairage, airbag). Vérifiez le verrouillage de chaque connecteur.$sec_txt$,
     $sec_txt$(climatisation, chauffage, éclairage). Vérifiez le verrouillage de chaque connecteur. Faites remonter et rebrancher les airbags par un professionnel formé, selon la procédure du constructeur, avant de rebrancher la batterie. Ne roulez pas si le voyant d'airbag reste allumé.$sec_txt$),
    ('378', 'S4_REPOSE', '52a45a084a9a64a26ae302dff1341451', '77f10cfdf8fe646b571de0c33d9d843f', 2,
     $sec_txt$Contrôlez le <b>niveau de liquide de refroidissement</b> et purgez le circuit de chauffage si nécessaire.$sec_txt$,
     $sec_txt$Moteur froid, contrôlez le <b>niveau de liquide de refroidissement</b>. Si une purge est nécessaire, suivez la procédure du constructeur. N'ouvrez jamais le circuit quand le moteur est chaud : le liquide et la vapeur sont sous pression et brûlent gravement.$sec_txt$),
    ('378', 'S4_REPOSE', '52a45a084a9a64a26ae302dff1341451', '77f10cfdf8fe646b571de0c33d9d843f', 3,
     $sec_txt$<p>Le remontage d'un évaporateur$sec_txt$,
     $sec_txt$<p><strong>À confier à un professionnel habilité :</strong> Confiez à un professionnel habilité la récupération du fluide, l'ouverture du circuit, la dépose et la repose de l'évaporateur, les raccordements, les contrôles et la recharge. Ne débranchez pas vous-même les canalisations de climatisation. Les étapes suivantes décrivent son travail.</p><p>Le remontage d'un évaporateur$sec_txt$),
    ('conseil-471-S6-20260301', 'S6', '756c5486503eaedacf143f1830427064', '3508f6cdef9df27ccf809607c42061a6', 1,
     $sec_txt$Les vérifications post-remplacement couvrent à la fois l'étanchéité du circuit frigorigène et la propreté du boîtier de ventilation.$sec_txt$,
     $sec_txt$Les vérifications post-remplacement couvrent à la fois l'étanchéité du circuit frigorigène et la propreté du boîtier de ventilation. Confiez la recharge, la recherche de fuite et la mesure des pressions à un professionnel habilité. Le fluide de climatisation est sous pression et peut geler la peau et les yeux : ne l'ouvrez jamais vous-même.$sec_txt$),
    ('conseil-471-S6-20260301', 'S6', '756c5486503eaedacf143f1830427064', '3508f6cdef9df27ccf809607c42061a6', 2,
     $sec_txt$<p>L'évaporateur de climatisation absorbe$sec_txt$,
     $sec_txt$<p><strong>Gaz d'échappement :</strong> avant de démarrer, assurez-vous que la voiture est dehors, loin des portes et des fenêtres. Ne faites jamais tourner le moteur dans un garage, même porte ouverte. Les gaz d'échappement peuvent tuer.</p><p>L'évaporateur de climatisation absorbe$sec_txt$),
    ('conseil-471-S8-1771439211235', 'S8', '167e7a4c05ececc6c8ca01860e2b9ff1', 'f992d10e0864ad558f4b67efc3f3d013', 1,
     $sec_txt$Le montage peut exiger contrôles de couple, alignement et références.$sec_txt$,
     $sec_txt$Non. Confiez à un professionnel habilité la récupération du fluide, l'ouverture du circuit, la dépose et la repose de l'évaporateur, les raccordements, les contrôles et la recharge. Ne débranchez pas vous-même les canalisations de climatisation.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_evaporateur_de_climatisation_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '471' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_evaporateur_de_climatisation_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_evaporateur_de_climatisation_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_evaporateur_de_climatisation_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '471' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_evaporateur_de_climatisation_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_evaporateur_de_climatisation_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '471';
  END LOOP;
END
$sec_evaporateur_de_climatisation_lecture_entiere$;
