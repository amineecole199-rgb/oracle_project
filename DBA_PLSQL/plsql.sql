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
  



