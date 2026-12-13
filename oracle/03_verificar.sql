SET DEFINE OFF
SET SQLBLANKLINES ON
-- Ejecutar después de 02_objetos.sql, solo en un esquema de prueba.
SET SERVEROUTPUT ON
SELECT fn_calcular_multa(20000,3) AS multa_esperada_3000 FROM dual;
SELECT object_name, status FROM user_objects WHERE status = 'INVALID';
DECLARE
  filas NUMBER;
  operaciones NUMBER;
  nuevas_filas NUMBER;
  nuevas_operaciones NUMBER;
BEGIN
  SAVEPOINT prueba_auditoria;
  SELECT COUNT(*) INTO filas FROM auditoria_pago_atencion;
  SELECT COUNT(*) INTO operaciones FROM control_proceso_morosos;
  UPDATE pago_atencion SET fecha_pago = NVL(fecha_pago, fecha_venc_pago) + 1 WHERE ROWNUM <= 2;
  SELECT COUNT(*) - filas INTO nuevas_filas FROM auditoria_pago_atencion;
  SELECT COUNT(*) - operaciones INTO nuevas_operaciones FROM control_proceso_morosos;
  DBMS_OUTPUT.PUT_LINE('Filas de auditoria: ' || nuevas_filas || ' / esperado: 2');
  DBMS_OUTPUT.PUT_LINE('Operaciones: ' || nuevas_operaciones || ' / esperado: 1');
  IF nuevas_filas <> 2 OR nuevas_operaciones <> 1 THEN
    RAISE_APPLICATION_ERROR(-20006, 'Auditoria incorrecta');
  END IF;
  ROLLBACK TO prueba_auditoria;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK TO prueba_auditoria;
  RAISE;
END;
/
