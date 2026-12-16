SET SERVEROUTPUT ON;
--total depensé par client  
BEGIN
  FOR r IN (
    SELECT CustomerId, SUM(Total) AS total_depense
    FROM Invoice
    GROUP BY CustomerId
    ORDER BY CustomerId
  ) LOOP
    DBMS_OUTPUT.PUT_LINE('Client : ' || r.CustomerId || ' | Total : ' || r.total_depense);
  END LOOP;
END;
/

declare 
v_total invoice.total%type;
v_name VARCHAR2(100) ;
v_id number:=5;

begin 
  select c.firstname||' '||c.lastname ,sum(total) into v_name,v_total
  from customer c 
  left join invoice on c.CustomerId=invoice.CustomerId
  where c.CustomerId=v_id
  group by(c.firstname,c.lastname);

    if v_total > 40 then
  DBMS_OUTPUT.PUT_LINE('client '||v_name||': VIP');

    elsif v_total < 20 then 
  DBMS_OUTPUT.PUT_LINE('client '||v_name||': Standard');
  
    else
  DBMS_OUTPUT.PUT_LINE('client'||v_name||'fidèle');
    end if ;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
  DBMS_OUTPUT.PUT_LINE('Aucun client trouve avec l''ID ' || v_id); 
end ;
/

--CHAIMAE HAZZOT
-- EXERCICE 1 : afficher le nombre de clients
DECLARE
  v_n NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_n FROM Customer;
  DBMS_OUTPUT.PUT_LINE('Nombre de clients : ' || v_n);
END;
/

-- EXERCICE 2 : afficher un artiste (ID 1)
DECLARE
  v_nom Artist.Name%TYPE;
BEGIN
  SELECT Name INTO v_nom FROM Artist WHERE ArtistId = 1;
  DBMS_OUTPUT.PUT_LINE('Artiste : ' || v_nom);
EXCEPTION WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.PUT_LINE('Artiste introuvable');
END;
/

-- EXERCICE 3 : afficher les details d'une piste (TrackId 1)
DECLARE
  v_t Track%ROWTYPE;
BEGIN
  SELECT * INTO v_t FROM Track WHERE TrackId = 1;
  DBMS_OUTPUT.PUT_LINE('Piste : ' || v_t.Name || ' | duree(ms) : ' || v_t.Milliseconds || ' | prix : ' || v_t.UnitPrice);
EXCEPTION WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.PUT_LINE('Piste introuvable');
END;
/

-- EXERCICE 4 : verifier le prix d'une piste
DECLARE
  v_prix Track.UnitPrice%TYPE;
BEGIN
  SELECT UnitPrice INTO v_prix FROM Track WHERE TrackId = 1;
  IF v_prix > 1 THEN DBMS_OUTPUT.PUT_LINE('Prix eleve');
  ELSE DBMS_OUTPUT.PUT_LINE('Prix standard ou faible'); END IF;
END;
/

-- EXERCICE 5 : total facture (Invoice 1)
DECLARE
  v_total Invoice.Total%TYPE;
BEGIN
  SELECT Total INTO v_total FROM Invoice WHERE InvoiceId = 1;
  DBMS_OUTPUT.PUT_LINE('Facture 1 : ' || v_total);
EXCEPTION WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.PUT_LINE('Facture absente');
END;
/

-- EXERCICE 6 : nombre de pistes par genre (curseur implicite)
BEGIN
  FOR g IN (SELECT GenreId, Name FROM Genre ORDER BY Name) LOOP
    DECLARE v_nb NUMBER;
    BEGIN
      SELECT COUNT(*) INTO v_nb FROM Track WHERE GenreId = g.GenreId;
      DBMS_OUTPUT.PUT_LINE(g.Name || ' : ' || v_nb || ' pistes');
    END;
  END LOOP;
END;
/

-- EXERCICE 7 : parcourir les artistes
BEGIN
  FOR a IN (SELECT ArtistId, Name FROM Artist ORDER BY ArtistId) LOOP
    DBMS_OUTPUT.PUT_LINE(a.ArtistId || ' - ' || a.Name);
  END LOOP;
END;
/

-- EXERCICE 8 : parcourir les albums avec leur artiste (jointure)
BEGIN
  FOR a IN (SELECT al.Title, ar.Name AS ArtistName
            FROM Album al JOIN Artist ar ON ar.ArtistId = al.ArtistId
            ORDER BY ar.Name, al.Title) LOOP
    DBMS_OUTPUT.PUT_LINE(a.ArtistName || ' | ' || a.Title);
  END LOOP;
END;
/

-- EXERCICE 9 : pistes longues (plus de 5 minutes)
BEGIN
  FOR t IN (SELECT Name, Milliseconds FROM Track WHERE Milliseconds > 300000 ORDER BY Milliseconds DESC) LOOP
    DBMS_OUTPUT.PUT_LINE(t.Name || ' | ' || ROUND(t.Milliseconds/60000,2) || ' min');
  END LOOP;
END;
/

-- EXERCICE 10 : afficher les clients et le nombre de factures
BEGIN
  FOR c IN (SELECT c.CustomerId, c.FirstName, c.LastName, COUNT(i.InvoiceId) AS Nb
            FROM Customer c LEFT JOIN Invoice i ON i.CustomerId = c.CustomerId
            GROUP BY c.CustomerId, c.FirstName, c.LastName ORDER BY c.CustomerId) LOOP
    DBMS_OUTPUT.PUT_LINE(c.FirstName || ' ' || c.LastName || ' | factures : ' || c.Nb);
  END LOOP;
END;
/

-- EXERCICE 11 : total facture calcule depuis InvoiceLine (facture 1)
DECLARE
  v_calc NUMBER;
BEGIN
  SELECT NVL(SUM(UnitPrice * Quantity),0) INTO v_calc FROM InvoiceLine WHERE InvoiceId = 1;
  DBMS_OUTPUT.PUT_LINE('Total calcule : ' || v_calc);
END;
/

-- EXERCICE 12 : top clients par montant (parcours des clients ayant facture)
BEGIN
  FOR c IN (SELECT c.CustomerId, c.FirstName, c.LastName, SUM(i.Total) AS Depense
            FROM Customer c JOIN Invoice i ON i.CustomerId = c.CustomerId
            GROUP BY c.CustomerId, c.FirstName, c.LastName
            ORDER BY Depense DESC) LOOP
    DBMS_OUTPUT.PUT_LINE(c.FirstName || ' ' || c.LastName || ' : ' || ROUND(c.Depense,2));
  END LOOP;
END;
/

-- EXERCICE 13 : nombre de pistes dans chaque playlist
BEGIN
  FOR p IN (SELECT PlaylistId, Name FROM Playlist ORDER BY PlaylistId) LOOP
    DECLARE v_nb NUMBER;
    BEGIN
      SELECT COUNT(*) INTO v_nb FROM PlaylistTrack WHERE PlaylistId = p.PlaylistId;
      DBMS_OUTPUT.PUT_LINE(p.Name || ' : ' || v_nb || ' titres');
    END;
  END LOOP;
END;
/

-- EXERCICE 14 : contenu d'une playlist (PlaylistId 1)
BEGIN
  FOR t IN (SELECT tr.Name, ar.Name AS ArtistName
            FROM PlaylistTrack pt JOIN Track tr ON tr.TrackId = pt.TrackId
            LEFT JOIN Album al ON al.AlbumId = tr.AlbumId
            LEFT JOIN Artist ar ON ar.ArtistId = al.ArtistId
            WHERE pt.PlaylistId = 1 ORDER BY tr.Name) LOOP
    DBMS_OUTPUT.PUT_LINE(t.Name || ' - ' || NVL(t.ArtistName,'Artiste inconnu'));
  END LOOP;
END;
/

-- EXERCICE 15 : exceptions, rechercher un client avec ID impossible
DECLARE
  v_nom Customer.LastName%TYPE;
BEGIN
  SELECT LastName INTO v_nom FROM Customer WHERE CustomerId = -1;
  DBMS_OUTPUT.PUT_LINE(v_nom);
EXCEPTION WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.PUT_LINE('Client inexistant');
          WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Erreur : ' || SQLERRM);
END;
/

-- EXERCICE 16 : procedure afficher_client (creation)
CREATE OR REPLACE PROCEDURE afficher_client(p_id IN Customer.CustomerId%TYPE) IS
  v_c Customer%ROWTYPE;
BEGIN
  SELECT * INTO v_c FROM Customer WHERE CustomerId = p_id;
  DBMS_OUTPUT.PUT_LINE(v_c.FirstName || ' ' || v_c.LastName || ' | ' || v_c.Email);
EXCEPTION WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.PUT_LINE('Client introuvable');
END;
/
-- Appel :
BEGIN afficher_client(1); END;
/
-- EXERCICE 17 : procedure afficher_album (album et artiste)
CREATE OR REPLACE PROCEDURE afficher_album(p_album IN Album.AlbumId%TYPE) IS
  v_title Album.Title%TYPE; v_artist Artist.Name%TYPE;
BEGIN
  SELECT al.Title, ar.Name INTO v_title, v_artist
  FROM Album al JOIN Artist ar ON ar.ArtistId = al.ArtistId
  WHERE al.AlbumId = p_album;
  DBMS_OUTPUT.PUT_LINE(v_title || ' | ' || v_artist);
EXCEPTION WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.PUT_LINE('Album introuvable');
END;
/
-- Appel :
BEGIN afficher_album(1); END;
/
-- EXERCICE 18 : fonction retourne nombre de pistes d'un album
CREATE OR REPLACE FUNCTION nb_pistes_album(p_album IN Album.AlbumId%TYPE) RETURN NUMBER IS
  v_n NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_n FROM Track WHERE AlbumId = p_album;
  RETURN v_n;
END;
/
-- Appel :
BEGIN DBMS_OUTPUT.PUT_LINE('Pistes : ' || nb_pistes_album(1)); END;
/
-- EXERCICE 19 : fonction depenses totales d'un client
CREATE OR REPLACE FUNCTION depenses_client(p_client IN Customer.CustomerId%TYPE) RETURN NUMBER IS
  v_total NUMBER;
BEGIN
  SELECT NVL(SUM(Total),0) INTO v_total FROM Invoice WHERE CustomerId = p_client;
  RETURN v_total;
END;
/
-- Appel :
BEGIN DBMS_OUTPUT.PUT_LINE('Depenses : ' || depenses_client(1)); END;
/
-- EXERCICE 20 : procedure OUT - retourner les depenses et le nombre de factures
CREATE OR REPLACE PROCEDURE bilan_client(p_id IN Customer.CustomerId%TYPE,
                                         p_nb OUT NUMBER, p_total OUT NUMBER) IS
BEGIN
  SELECT COUNT(*), NVL(SUM(Total),0) INTO p_nb, p_total
  FROM Invoice WHERE CustomerId = p_id;
END;
/
-- Appel :
DECLARE v_nb NUMBER; v_total NUMBER;
BEGIN
  bilan_client(1, v_nb, v_total);
  DBMS_OUTPUT.PUT_LINE('Factures=' || v_nb || ' | total=' || v_total);
END;
/

-- EXERCICE 21 : function recherche du nombre de titres d'un genre
CREATE OR REPLACE FUNCTION nb_titres_genre(p_genre IN Genre.GenreId%TYPE) RETURN NUMBER IS
  v_n NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_n FROM Track WHERE GenreId = p_genre;
  RETURN v_n;
END;
/
-- Appel :
BEGIN DBMS_OUTPUT.PUT_LINE('Titres : ' || nb_titres_genre(1)); END;
/
-- EXERCICE 22 : procedure afficher facture et ses lignes (Invoice + Customer + InvoiceLine + Track)
CREATE OR REPLACE PROCEDURE details_facture(p_facture IN Invoice.InvoiceId%TYPE) IS
  v_client VARCHAR2(200); v_total Invoice.Total%TYPE;
BEGIN
  SELECT c.FirstName || ' ' || c.LastName, i.Total INTO v_client, v_total
  FROM Invoice i JOIN Customer c ON c.CustomerId = i.CustomerId
  WHERE i.InvoiceId = p_facture;
  DBMS_OUTPUT.PUT_LINE('Client : ' || v_client || ' | total facture : ' || v_total);
  FOR l IN (SELECT t.Name, il.Quantity, il.UnitPrice
            FROM InvoiceLine il JOIN Track t ON t.TrackId = il.TrackId
            WHERE il.InvoiceId = p_facture) LOOP
    DBMS_OUTPUT.PUT_LINE(l.Name || ' | qte=' || l.Quantity || ' | prix=' || l.UnitPrice);
  END LOOP;
EXCEPTION WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.PUT_LINE('Facture introuvable');
END;
/
-- Appel :
BEGIN details_facture(1); END;
/
-- EXERCICE 23 : trigger bloque prix de ligne <= 0
CREATE OR REPLACE TRIGGER trg_verif_prix_ligne
BEFORE INSERT OR UPDATE OF UnitPrice ON InvoiceLine
FOR EACH ROW
BEGIN
  IF :NEW.UnitPrice <= 0 THEN
    RAISE_APPLICATION_ERROR(-20001, 'Le prix doit etre positif');
  END IF;
END;
/

-- EXERCICE 24 : trigger bloque une quantite <= 0
CREATE OR REPLACE TRIGGER trg_verif_quantite_ligne
BEFORE INSERT OR UPDATE OF Quantity ON InvoiceLine
FOR EACH ROW
BEGIN
  IF :NEW.Quantity <= 0 THEN
    RAISE_APPLICATION_ERROR(-20002, 'La quantite doit etre positive');
  END IF;
END;
/

-- EXERCICE 25 : trigger d'audit simple sur changement de prix d'une piste
-- Attention : cette version affiche seulement un message; elle ne stocke pas un journal.
CREATE OR REPLACE TRIGGER trg_message_prix_track
AFTER UPDATE OF UnitPrice ON Track
FOR EACH ROW
BEGIN
  IF :OLD.UnitPrice <> :NEW.UnitPrice THEN
    DBMS_OUTPUT.PUT_LINE('Prix modifie pour TrackId ' || :NEW.TrackId);
  END IF;
END;
/

-- EXERCICE 26 : statistiques globales - artistes, albums, pistes, clients, factures
DECLARE
  v_artistes NUMBER; v_albums NUMBER; v_pistes NUMBER; v_clients NUMBER; v_factures NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_artistes FROM Artist;
  SELECT COUNT(*) INTO v_albums FROM Album;
  SELECT COUNT(*) INTO v_pistes FROM Track;
  SELECT COUNT(*) INTO v_clients FROM Customer;
  SELECT COUNT(*) INTO v_factures FROM Invoice;
  DBMS_OUTPUT.PUT_LINE('Artistes=' || v_artistes || ' Albums=' || v_albums ||
                       ' Pistes=' || v_pistes || ' Clients=' || v_clients ||
                       ' Factures=' || v_factures);
END;
/

-- EXERCICE 27 : rapport des ventes par artiste (InvoiceLine -> Track -> Album -> Artist)
BEGIN
  FOR a IN (SELECT ar.Name, SUM(il.UnitPrice * il.Quantity) AS Ventes
            FROM Artist ar JOIN Album al ON al.ArtistId = ar.ArtistId
            JOIN Track tr ON tr.AlbumId = al.AlbumId
            JOIN InvoiceLine il ON il.TrackId = tr.TrackId
            GROUP BY ar.Name ORDER BY Ventes DESC) LOOP
    DBMS_OUTPUT.PUT_LINE(a.Name || ' : ' || ROUND(a.Ventes,2));
  END LOOP;
END;
/

-- EXERCICE 28 : rapport par genre - nombre de ventes et montant
BEGIN
  FOR g IN (SELECT ge.Name, SUM(il.Quantity) AS Quantite,
                   SUM(il.UnitPrice * il.Quantity) AS Montant
            FROM Genre ge JOIN Track tr ON tr.GenreId = ge.GenreId
            JOIN InvoiceLine il ON il.TrackId = tr.TrackId
            GROUP BY ge.Name ORDER BY Montant DESC) LOOP
    DBMS_OUTPUT.PUT_LINE(g.Name || ' | qte=' || g.Quantite || ' | ventes=' || ROUND(g.Montant,2));
  END LOOP;
END;
/

-- EXERCICE 29 : rapport par employe (clients rattaches et chiffre des factures)
-- Chinook relie Customer.SupportRepId a Employee.EmployeeId.
BEGIN
  FOR e IN (SELECT emp.EmployeeId, emp.FirstName, emp.LastName,
                    COUNT(DISTINCT c.CustomerId) AS NbClients, NVL(SUM(i.Total),0) AS Ventes
            FROM Employee emp LEFT JOIN Customer c ON c.SupportRepId = emp.EmployeeId
            LEFT JOIN Invoice i ON i.CustomerId = c.CustomerId
            GROUP BY emp.EmployeeId, emp.FirstName, emp.LastName
            ORDER BY Ventes DESC) LOOP
    DBMS_OUTPUT.PUT_LINE(e.FirstName || ' ' || e.LastName || ' | clients=' || e.NbClients || ' | ventes=' || ROUND(e.Ventes,2));
  END LOOP;
END;
/

-- EXERCICE 30 : classement playlists par nombre de titres (Playlist + PlaylistTrack + Track)
BEGIN
  FOR p IN (SELECT pl.Name, COUNT(pt.TrackId) AS Nb
            FROM Playlist pl LEFT JOIN PlaylistTrack pt ON pt.PlaylistId = pl.PlaylistId
            GROUP BY pl.Name ORDER BY Nb DESC) LOOP
    DBMS_OUTPUT.PUT_LINE(p.Name || ' | titres=' || p.Nb);
  END LOOP;
END;
/



-- Procedure augmenter_prix (Amine ELHAMRI)
create or replace procedure augmenter_prix(
  p_genre IN VARCHAR2 ,
  p_percent in number 
  )IS --equivalent {}

  begin
  update track t 
  set Unitprice = Unitprice*(1+p_percent/100)
  where genreid =(select genreid
                   from genre 
                  where name=p_genre );
 DBMS_OUTPUT.PUT_LINE(sql%rowcount||'morceaux mis a jour pour le genre : '||p_genre);
end ;
/

