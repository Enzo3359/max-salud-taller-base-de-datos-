-- Ejecutar desde la raíz del proyecto con SQL*Plus en un usuario de pruebas vacío.
WHENEVER SQLERROR EXIT FAILURE ROLLBACK
WHENEVER OSERROR EXIT FAILURE ROLLBACK
SET SERVEROUTPUT ON
SET SQLBLANKLINES ON
DECLARE
  n NUMBER;
BEGIN
  SELECT COUNT(*) INTO n FROM user_objects;
  IF n > 0 OR USER IN ('SYS','SYSTEM') THEN
    RAISE_APPLICATION_ERROR(-20001,'Usa un esquema de prueba completamente vacio.');
  END IF;
END;
/
@@../oracle/00_esquema_demo.sql
@@../oracle/02_objetos.sql
@@../oracle/03_verificar.sql
DECLARE
  n NUMBER;
  m NUMBER;
BEGIN
  SELECT COUNT(*) INTO n FROM user_objects WHERE status='INVALID';
  IF n<>0 THEN RAISE_APPLICATION_ERROR(-20002,'Objetos invalidos'); END IF;
  SELECT COUNT(*), SUM(monto_multa) INTO n,m FROM pago_moroso;
  IF n<>59 OR NVL(m,0)<>522220 THEN RAISE_APPLICATION_ERROR(-20003,'Conteo o multas incorrectas'); END IF;
  SELECT COUNT(*) INTO n FROM errores_proceso;
  IF n<>6 THEN RAISE_APPLICATION_ERROR(-20004,'Se esperaban 6 importes invalidos'); END IF;
  IF NVL(fn_calcular_multa(20000,3),0)<>3000 OR NVL(pkg_gestion_morosos.fn_calcular_multa(20000,3),0)<>3000 THEN
    RAISE_APPLICATION_ERROR(-20005,'Calculo incorrecto');
  END IF;
  DBMS_OUTPUT.PUT_LINE('OK: 59 atrasos, 522220 en multas, 6 pagos invalidos');
END;
/
EXIT SUCCESS
