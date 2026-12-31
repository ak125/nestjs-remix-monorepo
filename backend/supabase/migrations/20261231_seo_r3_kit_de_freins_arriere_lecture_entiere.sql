-- =============================================================================
-- Migration : kit de freins arrière, page conseils R3, gestes dangereux trouvés à la lecture entière des pages
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 3859, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : voiture non calée, essai sur route avant le contrôle de la pédale, roulement usé, poussière de frein, gaz d'échappement.
-- RETOUR : 20261231_seo_r3_kit_de_freins_arriere_lecture_entiere.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_kit_de_freins_arriere_lecture_entiere$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_kit_de_freins_arriere_lecture_entiere (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_kit_de_freins_arriere_lecture_entiere (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-3859-S4_DEPOSE', 'S4_DEPOSE', 'e35cfc947fcebce3dd5009f81f9fe26f', '23440f2d0fb987652a16c4b433bb5113', 1,
     $sec_txt$<b>1.</b> Lever le véhicule, déposer les roues arrière, sécuriser sur chandelles.$sec_txt$,
     $sec_txt$<b>1.</b> Garez la voiture sur un sol plat et stable, puis calez les roues avant : le frein à main sera relâché et ne retiendra plus la voiture. Levez-la aux points de levage prévus et posez-la tout de suite sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul. Déposez ensuite les roues arrière.$sec_txt$),
    ('conseil-3859-S4_DEPOSE', 'S4_DEPOSE', 'e35cfc947fcebce3dd5009f81f9fe26f', '23440f2d0fb987652a16c4b433bb5113', 2,
     $sec_txt$<b>2.</b> Desserrer le frein à main.$sec_txt$,
     $sec_txt$<b>2.</b> Vérifiez que les cales tiennent bien, puis desserrez le frein à main. N'appuyez pas sur la pédale de frein quand un tambour est démonté. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.$sec_txt$),
    ('conseil-3859-S4_DEPOSE', 'S4_DEPOSE', 'e35cfc947fcebce3dd5009f81f9fe26f', '23440f2d0fb987652a16c4b433bb5113', 3,
     $sec_txt$(frapper légèrement si collé par la corrosion)$sec_txt$,
     $sec_txt$(s'il reste bloqué, ne frappez jamais en son centre : suivez la méthode du constructeur ou appelez un professionnel)$sec_txt$),
    ('675', 'S4_REPOSE', 'fa8e8f6e287b896e2b9dc2ecf40e3b00', 'b54dd59efc10b3783edd3aa7fe6eba05', 1,
     $sec_txt$(généralement 2 vis M8, couple 10-12 Nm)$sec_txt$,
     $sec_txt$au couple donné par le constructeur$sec_txt$),
    ('675', 'S4_REPOSE', 'fa8e8f6e287b896e2b9dc2ecf40e3b00', 'b54dd59efc10b3783edd3aa7fe6eba05', 2,
     $sec_txt$puis au couple (12-14 Nm)$sec_txt$,
     $sec_txt$puis la serrer au couple donné par le constructeur$sec_txt$),
    ('675', 'S4_REPOSE', 'fa8e8f6e287b896e2b9dc2ecf40e3b00', 'b54dd59efc10b3783edd3aa7fe6eba05', 3,
     $sec_txt$serrer la vis de retenue (8 Nm)$sec_txt$,
     $sec_txt$serrer la vis de retenue au couple donné par le constructeur$sec_txt$),
    ('675', 'S4_REPOSE', 'fa8e8f6e287b896e2b9dc2ecf40e3b00', 'b54dd59efc10b3783edd3aa7fe6eba05', 4,
     $sec_txt$purger obligatoirement le circuit au niveau de la vis de purge. Purger jusqu'à l'écoulement de liquide sans bulles.$sec_txt$,
     $sec_txt$la purge du circuit est obligatoire. Faites effectuer la purge selon la procédure et avec le matériel prescrits pour votre véhicule. Le bocal doit toujours contenir du liquide neuf pendant la purge.$sec_txt$),
    ('675', 'S4_REPOSE', 'fa8e8f6e287b896e2b9dc2ecf40e3b00', 'b54dd59efc10b3783edd3aa7fe6eba05', 5,
     $sec_txt$Régler la tension du câble pour obtenir un blocage entre 3 et 5 clics. Reposer la roue, descendre le véhicule et serrer au couple.$sec_txt$,
     $sec_txt$Reposer la roue, descendre le véhicule et serrer les vis de roue au couple du constructeur. Faites effectuer la purge et le réglage du frein de stationnement selon la procédure du constructeur. Faites contrôler l'étanchéité et l'efficacité des freins avant de rouler. Au moindre doute, ne roulez pas.$sec_txt$),
    ('675', 'S4_REPOSE', 'fa8e8f6e287b896e2b9dc2ecf40e3b00', 'b54dd59efc10b3783edd3aa7fe6eba05', 6,
     $sec_txt$<li><b>Rodage</b> — Effectuer 5 à 10 freinages progressifs depuis 50 km/h pour roder les garnitures. Les 200 premiers kilomètres, éviter les freinages d'urgence pour permettre le rodage complet des surfaces de contact.$sec_txt$,
     $sec_txt$<li><b>Premier essai</b> — Avant de rouler, appuyez plusieurs fois sur la pédale, jusqu'à ce qu'elle soit ferme. Si elle est molle ou descend, ne roulez pas. Si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. Suivez les consignes de rodage du fabricant. En cas de danger, freinez immédiatement, même pendant le rodage.$sec_txt$),
    ('conseil-3859-S6', 'S6', '053bf983942df34871b7728345beb500', '5f4acc4acdeed9348dd7dc4e3b074a88', 1,
     $sec_txt$<ul><li><b>Purge :</b> purger le circuit hydraulique arrière (commencer par la roue la plus éloignée du maître-cylindre)</li><li><b>Frein à main :</b> régler le câble et vérifier que le frein de parking tient le véhicule en pente (3 à 5 clics)</li><li><b>Rodage :</b> 200 km de freinages progressifs — ne pas freiner brusquement pendant le rodage des garnitures</li><li><b>Test freinage :</b> à 30 km/h, freiner progressivement — le véhicule ne doit pas dévier. Si déviation = purge incomplète ou montage asymétrique</li><li><b>Vérification étanchéité :</b> après 50 km, vérifier l'absence de fuite au niveau des raccords hydrauliques et des cylindres</li></ul>$sec_txt$,
     $sec_txt$<ul><li><b>Avant de rouler :</b> Faites effectuer la purge et le réglage du frein de stationnement selon la procédure du constructeur. Faites contrôler l'étanchéité et l'efficacité des freins avant de rouler. Au moindre doute, ne roulez pas.</li><li><b>Pédale :</b> appuyez plusieurs fois, jusqu'à ce qu'elle soit ferme. Si elle est molle ou descend, ou s'il y a une trace humide près d'une roue, ne roulez pas.</li><li><b>Premier essai :</b> si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. La voiture doit freiner droit. Sinon, ne roulez plus et faites contrôler les freins</li><li><b>Rodage :</b> Suivez les consignes de rodage du fabricant. En cas de danger, freinez immédiatement, même pendant le rodage.</li></ul>$sec_txt$),
    ('676', 'S7', '23843524bbb68b3535258330b4006b8b', 'c6132e7d4b211b635fd72b4068cc6322', 1,
     $sec_txt$Cela dépend de la gravité du dysfonctionnement et du rôle de la pièce dans la sécurité du véhicule. Consultez la section symptômes pour évaluer l'urgence du remplacement.$sec_txt$,
     $sec_txt$Non. Ne roulez pas si du liquide de frein fuit, si la pédale est molle, si une roue chauffe ou se bloque, ou si le frein à main ne tient plus. Faites contrôler les freins avant de reprendre la route.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_de_freins_arriere_lecture_entiere) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '3859' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_kit_de_freins_arriere_lecture_entiere : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_kit_de_freins_arriere_lecture_entiere : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_kit_de_freins_arriere_lecture_entiere LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '3859' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_kit_de_freins_arriere_lecture_entiere WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_kit_de_freins_arriere_lecture_entiere : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '3859';
  END LOOP;
END
$sec_kit_de_freins_arriere_lecture_entiere$;
