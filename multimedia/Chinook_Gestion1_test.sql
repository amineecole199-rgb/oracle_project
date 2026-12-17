-- TEST 1 (AUTORISÉ) : Consultation du catalogue multimédia via la vue
-- Résultat attendu : Affiche les 15 lignes actuelles
SELECT Source_Table, Entite, Fichier, Mode_Stockage, Taille_Ko 
FROM CHINOOK.V_SYNTHESE_MULTIMEDIA_GLOBAL;

-- TEST 2 (AUTORISÉ) : Ajout contrôlé d'un média via la procédure PL/SQL
-- Résultat attendu : Procédure PL/SQL terminée (16 lignes désormais dans la vue)
BEGIN
    CHINOOK.PRC_Ajouter_Media_Album(6, 'cover_album.jpg', 'image/jpeg', 'VISUEL_PROMO');
    COMMIT;
END;
/

-- Vérification de l'ajout dans la vue catalogue :
SELECT Source_Table, Entite, Fichier, Type_Contenu, Mode_Stockage, Taille_Ko
FROM CHINOOK.V_SYNTHESE_MULTIMEDIA_GLOBAL
WHERE Type_Contenu = 'VISUEL_PROMO';

-- TEST 3 (BLOQUÉ - ORA-00942) : Tentative de lecture directe des octets BLOB de la table
-- Résultat attendu : ORA-00942: Table ou vue inexistante
SELECT * FROM CHINOOK.Album_Media;

-- TEST 4 (BLOQUÉ - ORA-00942) : Tentative de modification ou suppression sauvage (DML)
-- Résultat attendu : ORA-00942: Table ou vue inexistante (même le gestionnaire doit passer par les procédures)
DELETE FROM CHINOOK.Album_Media;