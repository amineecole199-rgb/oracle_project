--afficher les tables existants :
select table_name from user_tables;
--afficher les 10 premiers lignes dune table:
select * from EMPLOYEE 
Fetch First 10 rows only;
--aficher les colonnes dune table 
DESC EMPLOYEE;

--amine elhamri :
-- Requête 1 : Liste de tous les morceaux (nom et durée en minutes) durant plus de 5 minutes (300 000 ms), triés par durée décroissante.
select name,Milliseconds/1000/60 as durée
from Track 
where Milliseconds >300000
order by Milliseconds desc;

-- Requête 2 : Liste des clients résidant en France, en Allemagne ou au Brésil, avec nom complet et adresse email, classés par pays puis par nom.
desc customer ; 

select firstname ||' '|| lastname as nom_complet, email , country from customer where country in ('France','Germany','Brazil')
order by country ASC,lastname ASC;

--ESSOUABENY HANAE :
--Catalogue complet des morceaux avec leur album et leur artiste
SELECT 
    t.Name AS Titre_Morceau,
    al.Title AS Album,
    ar.Name AS Artiste,
    t.UnitPrice AS Prix
FROM Track t
JOIN Album al ON t.AlbumId = al.AlbumId
JOIN Artist ar ON al.ArtistId = ar.ArtistId
ORDER BY ar.Name, al.Title;
--Liste des clients par pays (Tri et filtrage simple)
SELECT 
    FirstName AS Prenom,
    LastName AS Nom,
    City AS Ville,
    Country AS Pays,
    Email
FROM Customer
WHERE Country IN ('France', 'Canada')
ORDER BY Country, LastName;
--Catalogue des pistes avec leur album et leur artiste
SELECT 
    t.Name AS Titre_Morceau,
    al.Title AS Album,
    ar.Name AS Artiste,
    t.UnitPrice AS Prix
FROM Track t
JOIN Album al ON t.AlbumId = al.AlbumId
JOIN Artist ar ON al.ArtistId = ar.ArtistId
ORDER BY ar.Name, al.Title;
--Nombre de morceaux et prix moyen par genre musical
SELECT 
      g.Name AS Genre_Musical,
      COUNT(t.TrackId) AS Nombre_Morceaux,
      ROUND(AVG(t.UnitPrice), 2) AS Prix_Moyen
FROM Genre g
JOIN Track t ON g.GenreId = t.GenreId
GROUP BY g.Name
ORDER BY Nombre_Morceaux DESC;
--Les 10 meilleurs clients de la boutique
SELECT 
    c.FirstName || ' ' || c.LastName AS Client,
    c.Country AS Pays,
    COUNT(i.InvoiceId) AS Nombre_Factures,
    SUM(i.Total) AS Total_Depense
FROM Customer c
JOIN Invoice i ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId, c.FirstName, c.LastName, c.Country
HAVING SUM(i.Total) > 40
ORDER BY Total_Depense DESC
FETCH FIRST 10 ROWS ONLY;
--Chiffre d'affaires total par pays et par année
SELECT 
    BillingCountry AS Pays,
    EXTRACT(YEAR FROM InvoiceDate) AS Annee,
    COUNT(InvoiceId) AS Nb_Ventes,
    SUM(Total) AS Chiffre_Affaires
FROM Invoice
GROUP BY BillingCountry, EXTRACT(YEAR FROM InvoiceDate)
ORDER BY Pays, Annee;
--identifier les styles musicaux les plus rentables de la boutique et leur pourcentage dans le chiffre d'affaires global.
SELECT 
    g.Name AS Genre,
    COUNT(il.InvoiceLineId) AS NbPistesVendues,
    SUM(il.UnitPrice * il.Quantity) AS ChiffreAffaires,
    ROUND(
        SUM(il.UnitPrice * il.Quantity) * 100 / SUM(SUM(il.UnitPrice * il.Quantity)) OVER (), 
        2
    ) AS PartMarchePct
FROM Genre g
JOIN Track t ON g.GenreId = t.GenreId
JOIN InvoiceLine il ON t.TrackId = il.TrackId
GROUP BY g.Name
ORDER BY ChiffreAffaires DESC;

--Catalogue mort : pistes n'ayant jamais été achetées 
SELECT 
    t.TrackId,
    t.Name AS Piste,
    al.Title AS Album,
    ar.Name AS Artiste,
    g.Name AS Genre,
    t.UnitPrice AS PrixUnitaire
FROM Track t
JOIN Album al ON t.AlbumId = al.AlbumId
JOIN Artist ar ON al.ArtistId = ar.ArtistId
JOIN Genre g ON t.GenreId = g.GenreId
LEFT JOIN InvoiceLine il ON t.TrackId = il.TrackId
WHERE il.InvoiceLineId IS NULL
ORDER BY ar.Name, al.Title;
--Segmentation des clients selon leurs dépenses
SELECT 
    c.FirstName || ' ' || c.LastName AS Client,
    c.Country AS Pays,
    SUM(i.Total) AS Total_Depense,
    CASE 
        WHEN SUM(i.Total) >= 45 THEN 'Client VIP'
        WHEN SUM(i.Total) >= 38 THEN 'Client Regulier'
        ELSE 'Client Occasionnel'
    END AS Categorie_Client
FROM Customer c
JOIN Invoice i ON c.CustomerId = i.CustomerId
GROUP BY c.CustomerId, c.FirstName, c.LastName, c.Country
ORDER BY Total_Depense DESC;
--Top 5 des albums qui rapportent le plus d'argent
SELECT 
    ar.Name AS Artiste,
    al.Title AS Album,
    COUNT(il.InvoiceLineId) AS Ventes_Unites,
    SUM(il.UnitPrice * il.Quantity) AS Revenu_Total
FROM InvoiceLine il
JOIN Track t ON il.TrackId = t.TrackId
JOIN Album al ON t.AlbumId = al.AlbumId
JOIN Artist ar ON al.ArtistId = ar.ArtistId
GROUP BY al.AlbumId, al.Title, ar.Name
ORDER BY Revenu_Total DESC
FETCH FIRST 5 ROWS ONLY;
--Afficher tous les avis détaillés avec le nom du client, le morceau et l'artiste
SELECT 
    c.FirstName || ' ' || c.LastName AS Client,
    ar.Name AS Artiste,
    t.Name AS Morceau,
    tr.Rating AS Note_Sur_5,
    tr.ReviewComment AS Commentaire,
    tr.ReviewDate AS Date_Avis
FROM TrackReview tr
JOIN Customer c ON tr.CustomerId = c.CustomerId
JOIN Track t ON tr.TrackId = t.TrackId
JOIN Album al ON t.AlbumId = al.AlbumId
JOIN Artist ar ON al.ArtistId = ar.ArtistId
ORDER BY tr.ReviewDate DESC;
--Note moyenne et nombre d'avis par morceau
SELECT 
    t.Name AS Morceau,
    ar.Name AS Artiste,
    COUNT(tr.ReviewId) AS Nb_Avis,
    ROUND(AVG(tr.Rating), 2) AS Note_Moyenne
FROM TrackReview tr
JOIN Track t ON tr.TrackId = t.TrackId
JOIN Album al ON t.AlbumId = al.AlbumId
JOIN Artist ar ON al.ArtistId = ar.ArtistId
GROUP BY t.TrackId, t.Name, ar.Name
ORDER BY Note_Moyenne DESC, Nb_Avis DESC;
--Vérifier si un client a noté un morceau qu'il a réellement acheté
SELECT 
    c.FirstName || ' ' || c.LastName AS Client,
    t.Name AS Morceau,
    tr.Rating AS Note,
    CASE 
        WHEN EXISTS (
            SELECT 1 
            FROM Invoice i 
            JOIN InvoiceLine il ON i.InvoiceId = il.InvoiceId
            WHERE i.CustomerId = tr.CustomerId AND il.TrackId = tr.TrackId
        ) THEN 'Achat Verifie'
        ELSE 'Non Achete'
    END AS Statut_Achat
FROM TrackReview tr
JOIN Customer c ON tr.CustomerId = c.CustomerId
JOIN Track t ON tr.TrackId = t.TrackId;
--Liste des morceaux qui ont subit un changement de prix
SELECT 
    t.TrackId,
    t.Name AS Titre_Morceau,
    pa.OldPrice AS Ancien_Prix,
    pa.NewPrice AS Nouveau_Prix,
    pa.ChangedBy AS Modifie_Par,
    pa.ChangeDate AS Date_Modification
FROM Track t
JOIN PriceAudit pa ON t.TrackId = pa.TrackId
ORDER BY pa.ChangeDate DESC;
--Hierarchie des employes : affichage de chaque employe et son manager
SELECT 
    emp.FirstName || ' ' || emp.LastName AS Employe,
    emp.Title AS Poste_Employe,
    NVL(mgr.FirstName || ' ' || mgr.LastName, 'Direction Generale') AS Responsable
FROM Employee emp
LEFT JOIN Employee mgr ON emp.ReportsTo = mgr.EmployeeId
ORDER BY emp.EmployeeId;
--Moteur de recommandation : suggerer au client ID 1 des morceaux populaires
--     dans son genre musical prefere qu'il n'a pas encore achetes
-- Moteur de recommandation dynamique (demande l'ID du client a l'execution)
UNDEFINE id_client;

WITH GenrePrefereClient AS (
    SELECT t.GenreId
    FROM Invoice i
    JOIN InvoiceLine il ON i.InvoiceId = il.InvoiceId
    JOIN Track t ON il.TrackId = t.TrackId
    WHERE i.CustomerId = &&id_client
    GROUP BY t.GenreId
    ORDER BY COUNT(*) DESC
    FETCH FIRST 1 ROWS ONLY
)
SELECT 
    t.Name AS Morceau_Recommande,
    ar.Name AS Artiste,
    g.Name AS Genre,
    COUNT(il.InvoiceLineId) AS Popularite_Ventes
FROM Track t
JOIN Album al ON t.AlbumId = al.AlbumId
JOIN Artist ar ON al.ArtistId = ar.ArtistId
JOIN Genre g ON t.GenreId = g.GenreId
JOIN InvoiceLine il ON t.TrackId = il.TrackId
WHERE t.GenreId = (SELECT GenreId FROM GenrePrefereClient)
  AND t.TrackId NOT IN (
      SELECT il2.TrackId 
      FROM Invoice i2 
      JOIN InvoiceLine il2 ON i2.InvoiceId = il2.InvoiceId 
      WHERE i2.CustomerId = &&id_client
  )
GROUP BY t.TrackId, t.Name, ar.Name, g.Name
ORDER BY Popularite_Ventes DESC
FETCH FIRST 5 ROWS ONLY;
--Vue recapitulative de la performance commerciale des employes
CREATE OR REPLACE VIEW V_Bilan_Employes AS
SELECT 
    e.FirstName || ' ' || e.LastName AS Employe,
    e.Title AS Poste,
    COUNT(DISTINCT c.CustomerId) AS Nb_Clients,
    NVL(SUM(i.Total), 0) AS Total_Ventes
FROM Employee e
LEFT JOIN Customer c ON e.EmployeeId = c.SupportRepId
LEFT JOIN Invoice i ON c.CustomerId = i.CustomerId
GROUP BY e.EmployeeId, e.FirstName, e.LastName, e.Title;
--affichage de la vue
SELECT * FROM V_Bilan_Employes ORDER BY Total_Ventes DESC;



