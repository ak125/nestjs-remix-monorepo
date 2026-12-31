-- =============================================================================
-- Migration : Faisceau d'allumage, page conseils R3, gestes près d'organes chauds, mobiles ou sous pression
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 685, 2 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gestes dangereux dans le texte en ligne : main ou visage près d'organes chauds, mobiles ou sous pression, contrôle sous la voiture, circuit ouvert sans contrôle de la pression.
-- RETOUR : 20261231_seo_r3_faisceau_d_allumage_gestes.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_faisceau_d_allumage_gestes$
DECLARE
  v_total constant integer := 2;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_faisceau_d_allumage_gestes (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_faisceau_d_allumage_gestes (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('453', 'S2', '1d6cf99ff1f2d6f6e5562b391ca9ccd6', 'f4ead1017d25f991e53fe82c07f426de', 1,
     $sec_txt$  <li><strong>Démarrage difficile, surtout par temps humide ou pluvieux</strong> — Le moteur démarre mal après une nuit de pluie ou par temps de brouillard. Cause : l'humidité s'infiltre dans les microfissures de l'isolation des câbles et crée des courts-circuits locaux, particulièrement sur les câbles vieillissants. Symptôme qui disparaît en roulant (la chaleur assèche les câbles). Action : inspecter les câbles dans l'obscurité avec le moteur tournant pour détecter des arcs électriques bleutés le long des câbles.</li>$sec_txt$,
     $sec_txt$  <li><strong>Démarrage difficile, surtout par temps humide ou pluvieux</strong> — Le moteur démarre mal après une nuit de pluie ou par temps de brouillard. Cause : l'humidité s'infiltre dans les microfissures de l'isolation des câbles et crée des courts-circuits locaux, particulièrement sur les câbles vieillissants. Symptôme qui disparaît en roulant (la chaleur assèche les câbles). Action : ne touchez ni n'humidifiez les câbles d'allumage. En cas d'arc ou de défaut d'isolation suspecté, coupez le contact et faites contrôler le faisceau en atelier. La haute tension peut provoquer un choc grave.</li>$sec_txt$),
    ('453', 'S2', '1d6cf99ff1f2d6f6e5562b391ca9ccd6', 'f4ead1017d25f991e53fe82c07f426de', 2,
     $sec_txt$  <li><strong>Arc électrique visible sur les câbles dans l'obscurité</strong> — En inspectant le compartiment moteur dans le noir (moteur tournant), des crépitements lumineux bleutés ou violets sont visibles sur un ou plusieurs câbles. C'est le signe d'une fuite de courant à travers l'isolation dégradée. Action : identifier les câbles concernés et remplacer l'ensemble du faisceau (ne jamais remplacer un seul câble — les autres sont au même stade d'usure et la résistance de câble varie selon l'ancienneté).</li>$sec_txt$,
     $sec_txt$  <li><strong>Arc électrique visible sur les câbles dans l'obscurité</strong> — Des crépitements lumineux bleutés ou violets peuvent apparaître sur un ou plusieurs câbles. C'est le signe d'une fuite de courant à travers l'isolation dégradée. Action : ne touchez ni n'humidifiez les câbles d'allumage. En cas d'arc ou de défaut d'isolation suspecté, coupez le contact et faites contrôler le faisceau en atelier. Faire remplacer l'ensemble du faisceau (ne jamais remplacer un seul câble — les autres sont au même stade d'usure et la résistance de câble varie selon l'ancienneté).</li>$sec_txt$),
    ('conseil-685-S6-20260301', 'S6', '6dceb36860bd52a8bfb24a8e266a2506', '12988eb3ffe34e5837848b39326c1bb4', 1,
     $sec_txt$<li><b>Test d'arc électrique dans l'obscurité</b> — Démarrez le moteur dans un endroit sombre et observez l'ensemble du faisceau. Aucun arc bleuté ne doit être visible sur les câbles ni aux jonctions bobine ou bougies. Un arc révèle une isolation défaillante ou une connexion insuffisante.</li>$sec_txt$,
     $sec_txt$<li><b>Isolation du faisceau</b> — Ne touchez ni n'humidifiez les câbles d'allumage. En cas d'arc ou de défaut d'isolation suspecté, coupez le contact et faites contrôler le faisceau en atelier.</li>$sec_txt$),
    ('conseil-685-S6-20260301', 'S6', '6dceb36860bd52a8bfb24a8e266a2506', '12988eb3ffe34e5837848b39326c1bb4', 2,
     $sec_txt$<li><b>Test de démarrage par temps humide</b> — Humidifiez légèrement les câbles avec un linge humide ou testez après pluie. Le démarrage difficile par temps humide — symptôme caractéristique du faisceau défaillant — doit avoir totalement disparu.</li>$sec_txt$,
     $sec_txt$<li><b>Fixation et dégagement thermique des câbles</b> — Avant de démarrer, moteur froid, contact coupé et redémarrage empêché, faites vérifier la fixation et le cheminement des câbles. Ne touchez jamais le faisceau contact mis ou moteur tournant. Les câbles ne doivent toucher ni le collecteur d'échappement, ni les courroies, ni les arêtes métalliques vives. Tous les colliers de maintien d'origine doivent être en place.</li>$sec_txt$),
    ('conseil-685-S6-20260301', 'S6', '6dceb36860bd52a8bfb24a8e266a2506', '12988eb3ffe34e5837848b39326c1bb4', 3,
     $sec_txt$<li><b>Absence d'odeur de carburant à l'échappement</b> — Après 5 minutes de fonctionnement, aucune odeur d'essence non brûlée ne doit être perceptible à l'arrière du véhicule. Une odeur persistante indique qu'un cylindre ne s'enflamme pas correctement.</li><li><b>Fixation et dégagement thermique des câbles</b> — Vérifiez que les câbles ne touchent pas le collecteur d'échappement, les courroies ni les arêtes métalliques vives. Remettez en place tous les colliers de maintien d'origine pour éviter les vibrations et l'usure prématurée de l'isolation.</li>$sec_txt$,
     $sec_txt$<li><b>Absence d'odeur de carburant à l'échappement</b> — Après 5 minutes de fonctionnement, aucune odeur d'essence non brûlée ne doit être perceptible à l'arrière du véhicule. Une odeur persistante indique qu'un cylindre ne s'enflamme pas correctement.</li>$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_faisceau_d_allumage_gestes) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '685' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_faisceau_d_allumage_gestes : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_faisceau_d_allumage_gestes : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_faisceau_d_allumage_gestes LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '685' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_faisceau_d_allumage_gestes WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_faisceau_d_allumage_gestes : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '685';
  END LOOP;
END
$sec_faisceau_d_allumage_gestes$;
