-- =============================================================================
-- Migration : Accessoires de mâchoire, page conseils R3, consignes dangereuses relevées par Codex dans le groupe 8
-- Date      : 2026-12-31
-- Scope     : public.__seo_gamme_conseil, gamme 1502, 4 ligne(s), colonne sgc_content.
--             Seules les phrases listées changent. Aucun DDL, aucun DELETE, aucun titre, aucune adresse.
-- =============================================================================
-- POURQUOI : gaz d'échappement, fuite sous pression, chute au levage, poussière de frein, remise en marche, essai de freins sur route.
-- RETOUR : 20261231_seo_r3_accessoires_de_machoire_reprise_groupe_8.down.sql, à la main.
-- GARDE : empreinte md5 du texte avant et après. Déjà corrigé : rien à faire. Autre état : erreur, rien n'est écrit.

DO $sec_accessoires_de_machoire_reprise_groupe_8$
DECLARE
  v_total constant integer := 4;
  v_avant integer;
  v_apres integer;
  v_texte text;
  r record;
  p record;
BEGIN
  CREATE TEMP TABLE sec_accessoires_de_machoire_reprise_groupe_8 (id text, section text, md5_avant text, md5_apres text, rang integer, avant text, apres text) ON COMMIT DROP;
  INSERT INTO sec_accessoires_de_machoire_reprise_groupe_8 (id, section, md5_avant, md5_apres, rang, avant, apres) VALUES
    ('conseil-1502-S4_DEPOSE-1772410298', 'S4_DEPOSE', 'fbac91d5f3324293f9b54917a7a4148f', 'ddcd50f5549e0af6670bde75181d59d5', 1,
     $sec_txt$<p>L'opération s'effectue roue déposée, tambour retiré.$sec_txt$,
     $sec_txt$<p><strong>Avant toute dépose :</strong> Si les freins peuvent contenir de l'amiante ou si vous avez un doute, ne démontez et ne nettoyez rien vous-même. Confiez le travail à un professionnel équipé.</p>
<p>Garez la voiture sur un sol plat et stable, puis calez les roues qui restent au sol. Levez-la aux points de levage prévus et posez-la tout de suite sur des chandelles. Ne travaillez jamais dessous si elle tient avec le cric seul. Ne soufflez pas les freins à l'air comprimé : leur poussière est nocive.</p>
<p>L'opération se fait roue déposée, tambour retiré.$sec_txt$),
    ('conseil-1502-S4_DEPOSE-1772410298', 'S4_DEPOSE', 'fbac91d5f3324293f9b54917a7a4148f', 'ddcd50f5549e0af6670bde75181d59d5', 2,
     $sec_txt$dépoussiérer au pinceau sec ou au souffleur (port du masque FFP2 obligatoire — les véhicules antérieurs à 2000 peuvent contenir des poussières d'amiante).$sec_txt$,
     $sec_txt$nettoyez avec un chiffon humide et le produit demandé par le fabricant, sans soulever de poussière.$sec_txt$),
    ('conseil-1502-S5-1772410298', 'S5', '2f7bebe1ceb27420f0721a2fa024d309', '723e655851f0490ce22b1ba10fcd0cfa', 1,
     $sec_txt$<li><strong>Omettre le rodage des mâchoires neuves</strong> : effectuer 8 à 10 freinages progressifs depuis 50 km/h en laissant le véhicule ralentir naturellement entre chaque frein, avant tout arrêt d'urgence. Le rodage assure le contact parfait entre la surface de la garniture neuve et la géométrie du tambour.</li>$sec_txt$,
     $sec_txt$<li><strong>Oublier que des mâchoires neuves demandent un rodage</strong> : pendant les premiers trajets, gardez plus de distance. Évitez les freinages brusques inutiles. En urgence, freinez sans hésiter aussi fort que nécessaire.</li>$sec_txt$),
    ('conseil-1502-S6-1772410298', 'S6', 'a26015e105907e02e1e93a89573d9f86', 'b46dc4c87489d3b54d057c677af23e98', 1,
     $sec_txt$<ul>
<li><strong>Rotation à la main$sec_txt$,
     $sec_txt$<ul>
<li><strong>Pédale de frein, avant de rouler</strong> : appuyez plusieurs fois, jusqu'à ce qu'elle soit ferme. Si elle est molle ou descend, ne roulez pas.</li>
<li><strong>Rotation à la main$sec_txt$),
    ('conseil-1502-S6-1772410298', 'S6', 'a26015e105907e02e1e93a89573d9f86', 'b46dc4c87489d3b54d057c677af23e98', 2,
     $sec_txt$<li><strong>Test du frein à main avant tout déplacement</strong> : actionner le levier de frein à main 8 à 10 fois de suite pour déclencher l'auto-réglage sur les mécanismes automatiques. Vérifier ensuite que le tambour se bloque correctement en tentant de le faire tourner à la main.</li>$sec_txt$,
     $sec_txt$<li><strong>Frein à main, avant tout déplacement</strong> : faites régler et contrôler le frein de stationnement selon la procédure du constructeur. Un nombre d'actions du levier ne suffit pas à vérifier sa tenue. Roues remontées et serrées au couple prescrit, voiture au sol, faites vérifier le freinage avant tout déplacement. Au moindre doute, ne roulez pas.</li>$sec_txt$),
    ('conseil-1502-S6-1772410298', 'S6', 'a26015e105907e02e1e93a89573d9f86', 'b46dc4c87489d3b54d057c677af23e98', 3,
     $sec_txt$<strong>Essai routier de rodage : 8 à 10 freinages progressifs depuis 50 km/h</strong> à vitesse décroissante (ne pas bloquer les roues), en laissant le véhicule refroidir brièvement entre chaque. Ne pas effectuer de frein d'urgence avant ce rodage.$sec_txt$,
     $sec_txt$<strong>Premier essai</strong> : si tout est bon, roulez à basse vitesse sur une route dégagée et freinez doucement. Pendant les premiers trajets, gardez plus de distance. Évitez les freinages brusques inutiles. En urgence, freinez sans hésiter aussi fort que nécessaire.$sec_txt$),
    ('conseil-1502-S6-1772410298', 'S6', 'a26015e105907e02e1e93a89573d9f86', 'b46dc4c87489d3b54d057c677af23e98', 4,
     $sec_txt$<li><strong>Vérification de la pédale de frein et du frein à main</strong> : la pédale doit avoir une résistance ferme dès le début de la course. Le frein à main doit tenir le véhicule sur une pente à 10 % en 2 à 4 crans. Au-delà de 6 crans, un réglage de câble peut être nécessaire.</li>$sec_txt$,
     $sec_txt$<li><strong>Vérification de la pédale de frein</strong> : la pédale doit avoir une résistance ferme dès le début de la course.</li>$sec_txt$),
    ('conseil-1502-S8-1772410298', 'S8', 'fcd4cc750892208085dc9b09cbcf0737', 'b71ffd42f96c10f9b9ddd95bce016fae', 1,
     $sec_txt$<p>Le véhicule se déplace mais avec un risque significatif. Sans ressort$sec_txt$,
     $sec_txt$<p>Non, ne roulez pas. Sans ressort$sec_txt$),
    ('conseil-1502-S8-1772410298', 'S8', 'fcd4cc750892208085dc9b09cbcf0737', 'b71ffd42f96c10f9b9ddd95bce016fae', 2,
     $sec_txt$Une intervention dans les 24 heures est requise — utiliser le véhicule uniquement pour rejoindre un atelier si aucun autre moyen de transport n'est disponible.$sec_txt$,
     $sec_txt$Faites remorquer la voiture et réparer le frein avant de reprendre la route.$sec_txt$),
    ('conseil-1502-S8-1772410298', 'S8', 'fcd4cc750892208085dc9b09cbcf0737', 'b71ffd42f96c10f9b9ddd95bce016fae', 3,
     $sec_txt$La correspondance sur deux des trois critères est suffisante pour commander avec confiance.$sec_txt$,
     $sec_txt$Ne commandez que si tout correspond : véhicule, dimensions et référence. Au moindre doute, faites confirmer la pièce avant l'achat.$sec_txt$);
  SELECT count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_avant), count(*) FILTER (WHERE md5(c.sgc_content) = t.md5_apres)
    INTO v_avant, v_apres
    FROM (SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_accessoires_de_machoire_reprise_groupe_8) t
    JOIN public.__seo_gamme_conseil c ON c.sgc_id::text = t.id AND c.sgc_pg_id::text = '1502' AND c.sgc_section_type::text = t.section;
  IF v_apres = v_total THEN
    RAISE NOTICE 'sec_accessoires_de_machoire_reprise_groupe_8 : déjà fait, rien à écrire';
    RETURN;
  END IF;
  IF v_avant <> v_total THEN
    RAISE EXCEPTION 'sec_accessoires_de_machoire_reprise_groupe_8 : % ligne(s) sur % au texte attendu ; rien n''est écrit', v_avant, v_total;
  END IF;
  FOR r IN SELECT DISTINCT id, section, md5_avant, md5_apres FROM sec_accessoires_de_machoire_reprise_groupe_8 LOOP
    SELECT c.sgc_content INTO STRICT v_texte FROM public.__seo_gamme_conseil c
      WHERE c.sgc_id::text = r.id AND c.sgc_pg_id::text = '1502' AND md5(c.sgc_content) = r.md5_avant FOR UPDATE;
    FOR p IN SELECT avant, apres FROM sec_accessoires_de_machoire_reprise_groupe_8 WHERE id = r.id ORDER BY rang LOOP
      v_texte := replace(v_texte, p.avant, p.apres);
    END LOOP;
    IF md5(v_texte) <> r.md5_apres THEN
      RAISE EXCEPTION 'sec_accessoires_de_machoire_reprise_groupe_8 : empreinte finale inattendue pour la ligne % ; rien n''est écrit', r.id;
    END IF;
    UPDATE public.__seo_gamme_conseil SET sgc_content = v_texte WHERE sgc_id::text = r.id AND sgc_pg_id::text = '1502';
  END LOOP;
END
$sec_accessoires_de_machoire_reprise_groupe_8$;
