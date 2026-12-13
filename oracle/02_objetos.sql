SET DEFINE OFF
SET SQLBLANKLINES ON
/* ============================================================
   CLINICA MAXSALUD - EVALUACION PARCIAL N2 (BDY1103)
   Implementacion de procedimientos, funciones, packages y triggers
   para el proceso de gestion de morosidad de pagos.

   Requiere que ya existan las tablas creadas y pobladas por
   00_esquema_demo.sql
   (PAGO_ATENCION, ATENCION, PACIENTE, MEDICO, ESPECIALIDAD,
    PAGO_MOROSO, ERRORES_PROCESO, etc.)
   ============================================================ */

SET SERVEROUTPUT ON


-- ============================================================
-- SECUENCIA DE APOYO (requerida por PROC_CALCULAR_MOROSOS_RANGO
-- y por PKG_GESTION_MOROSOS.REGISTRAR_ERROR para numerar las
-- filas de ERRORES_PROCESO). Se declara aqui para que este script
-- quede autocontenido y no dependa de que antes se haya ejecutado
-- 01_bloque.sql (Evaluacion 1).
-- ============================================================
CREATE SEQUENCE seq_errores_proceso
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE;


-- ============================================================
-- 1. FUNCIONES
-- ============================================================

/* FN_PORC_MULTA_DIARIO
   Funcion SIN PARAMETROS.
   Centraliza la regla de negocio del porcentaje de multa diaria
   (5%), que en el bloque anonimo de la Evaluacion 1 estaba
   repetida como literal (0.05) en mas de un lugar del codigo. */
CREATE OR REPLACE FUNCTION fn_porc_multa_diario
RETURN NUMBER
IS
BEGIN
    RETURN 0.05; -- 5% de recargo por cada dia de atraso
END fn_porc_multa_diario;
/


/* FN_CALCULAR_MULTA
   Funcion CON PARAMETROS.
   Calcula el monto de la multa a partir del valor a pagar y los
   dias de atraso. Reutiliza fn_porc_multa_diario en lugar de
   repetir el 0.05, y queda disponible tanto para otros programas
   PL/SQL como para sentencias SQL directas. */
CREATE OR REPLACE FUNCTION fn_calcular_multa (
    p_valor_a_pagar NUMBER,
    p_dias_atraso   NUMBER
)
RETURN NUMBER
IS
BEGIN
    RETURN TRUNC(p_valor_a_pagar * (p_dias_atraso * fn_porc_multa_diario));
END fn_calcular_multa;
/


-- ============================================================
-- PRUEBA: uso de fn_calcular_multa directamente en una sentencia SQL
-- (esto no era posible con el bloque anonimo de la Evaluacion 1)
-- ============================================================

SELECT ate_id,
       valor_a_pagar,
       fecha_venc_pago,
       TRUNC(SYSDATE - fecha_venc_pago) AS dias_atraso,
       fn_calcular_multa(valor_a_pagar, TRUNC(SYSDATE - fecha_venc_pago)) AS multa_estimada
FROM pago_atencion
WHERE fecha_pago IS NULL
  AND fecha_venc_pago < SYSDATE;


-- ============================================================
-- 2. PROCEDIMIENTOS
-- ============================================================

/* PROC_CALCULAR_MOROSOS_RANGO
   Procedimiento CON PARAMETROS.
   Migra la logica del bloque anonimo de la Evaluacion 1
   (01_bloque.sql) a un objeto con nombre, agregando
   un filtro por rango de fechas de vencimiento. Usa
   fn_calcular_multa en vez de repetir la formula (* 0.05). */
CREATE OR REPLACE PROCEDURE proc_calcular_morosos_rango (
    p_fecha_desde DATE,
    p_fecha_hasta DATE
)
IS
    CURSOR cur_pago_atencion IS /*CURSOR QUE RECORRE PAGO_ATENCION EN EL RANGO DE FECHAS RECIBIDO*/
        SELECT
            pa.ate_id AS atencion_id,
            pa.fecha_venc_pago AS fecha_vencimiento_pago,
            pa.fecha_pago AS fecha_pago,
            pa.valor_a_pagar AS valor_a_pagar,
            pa.monto_pagado AS monto_pagado,
            a.pac_run AS pac_run,
            p.dv_run AS pac_dv_run,
            p.pnombre||' '|| p.snombre||' '|| p.apaterno||' '|| p.amaterno AS pac_nombre,
            e.nombre AS especialidad_atencion,
            a.costo AS costo_atencion
        FROM pago_atencion pa
        JOIN atencion a ON pa.ate_id = a.ate_id
        JOIN paciente p ON a.pac_run = p.pac_run
        JOIN medico m ON a.med_run = m.med_run
        JOIN especialidad e ON m.esp_id = e.esp_id
        WHERE pa.fecha_venc_pago BETWEEN p_fecha_desde AND p_fecha_hasta;

    CURSOR cur_historial_paciente (p_pac_run NUMBER) IS /*CURSOR CON PARAMETRO: historial del paciente*/
        SELECT
            COUNT(*) AS total_atenciones,
            SUM(costo) AS costo_total
        FROM atencion
        WHERE pac_run = p_pac_run;

    TYPE r_moroso IS RECORD(
        pac_run         NUMBER(8,0),
        monto_multa     NUMBER(14,0),
        dias_morosidad  NUMBER(6,0),
        fecha_venc_pago DATE,
        observacion     VARCHAR2(100)
    );

    TYPE t_morosos IS VARRAY(500) OF r_moroso;

    v_morosos         t_morosos := t_morosos();
    v_moroso          r_moroso;
    v_pago_atencion   cur_pago_atencion%ROWTYPE;
    v_historial       cur_historial_paciente%ROWTYPE;
    ex_costo_invalido EXCEPTION;
    v_msg_error       VARCHAR2(500);

BEGIN
    OPEN cur_pago_atencion;
        LOOP
            FETCH cur_pago_atencion INTO v_pago_atencion;
            EXIT WHEN cur_pago_atencion%NOTFOUND;

            BEGIN
                IF (v_pago_atencion.valor_a_pagar IS NULL OR v_pago_atencion.valor_a_pagar <= 0
                OR (v_pago_atencion.fecha_pago IS NOT NULL AND NVL(v_pago_atencion.monto_pagado,0) <= 0)
                OR (v_pago_atencion.fecha_pago IS NULL AND NVL(v_pago_atencion.monto_pagado,0) <> 0)) THEN
                    RAISE ex_costo_invalido;
                END IF;

                v_moroso.pac_run := v_pago_atencion.pac_run;
                v_moroso.fecha_venc_pago := v_pago_atencion.fecha_vencimiento_pago;

                IF (v_pago_atencion.fecha_pago IS NOT NULL AND v_pago_atencion.fecha_pago > v_pago_atencion.fecha_vencimiento_pago) THEN
                    v_moroso.dias_morosidad := TRUNC(v_pago_atencion.fecha_pago - v_pago_atencion.fecha_vencimiento_pago);
                    v_moroso.monto_multa := fn_calcular_multa(v_pago_atencion.valor_a_pagar, v_moroso.dias_morosidad);
                    v_moroso.observacion := 'Pago con atraso: paciente pago fuera de plazo';

                ELSIF (v_pago_atencion.fecha_pago IS NULL AND TRUNC(SYSDATE) > TRUNC(v_pago_atencion.fecha_vencimiento_pago)) THEN
                    v_moroso.dias_morosidad := TRUNC(SYSDATE - v_pago_atencion.fecha_vencimiento_pago);
                    v_moroso.monto_multa := fn_calcular_multa(v_pago_atencion.valor_a_pagar, v_moroso.dias_morosidad);
                    v_moroso.observacion := 'Pago pendiente: paciente no ha pagado teniendo su plazo vencido';
                END IF;

                IF (v_pago_atencion.fecha_pago IS NOT NULL AND v_pago_atencion.fecha_pago > v_pago_atencion.fecha_vencimiento_pago)
                    OR (v_pago_atencion.fecha_pago IS NULL AND TRUNC(SYSDATE) > TRUNC(v_pago_atencion.fecha_vencimiento_pago)) THEN

                    v_morosos.EXTEND;
                    v_morosos(v_morosos.COUNT) := v_moroso;

                    INSERT INTO pago_moroso
                    VALUES(v_pago_atencion.pac_run,
                           v_pago_atencion.pac_dv_run,
                           v_pago_atencion.pac_nombre,
                           v_pago_atencion.atencion_id,
                           v_pago_atencion.fecha_vencimiento_pago,
                           v_pago_atencion.fecha_pago,
                           v_moroso.dias_morosidad,
                           v_pago_atencion.especialidad_atencion,
                           v_pago_atencion.costo_atencion,
                           v_moroso.monto_multa,
                           v_moroso.observacion);
                END IF;

            EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN
                    INSERT INTO errores_proceso (nro_correlativo, subprograma_error, descripcion_error)
                    VALUES(seq_errores_proceso.NEXTVAL, 'PROC_CALCULAR_MOROSOS_RANGO',
                           'Registro duplicado para el paciente de Rut: '|| v_pago_atencion.pac_run || ', atencion: ' ||v_pago_atencion.atencion_id);

                WHEN ex_costo_invalido THEN
                    INSERT INTO errores_proceso (nro_correlativo, subprograma_error, descripcion_error)
                    VALUES(seq_errores_proceso.NEXTVAL, 'PROC_CALCULAR_MOROSOS_RANGO',
                           'El paciente: ' || v_pago_atencion.pac_run || ' de la atencion: ' ||v_pago_atencion.atencion_id || ' su valor a pagar por la atencion es de: ' ||v_pago_atencion.valor_a_pagar);

                WHEN OTHERS THEN
                    v_msg_error := 'Error no controlado en atencion: ' || v_pago_atencion.atencion_id || ': ' || SQLERRM;
                    INSERT INTO errores_proceso (nro_correlativo, subprograma_error, descripcion_error)
                    VALUES(seq_errores_proceso.NEXTVAL,'PROC_CALCULAR_MOROSOS_RANGO', v_msg_error);
            END;

        END LOOP;
    CLOSE cur_pago_atencion;

    FOR i IN 1..v_morosos.COUNT
        LOOP
            OPEN cur_historial_paciente (v_morosos(i).pac_run);
                FETCH cur_historial_paciente INTO v_historial;
            CLOSE cur_historial_paciente;

            v_morosos(i).observacion := SUBSTR(v_morosos(i).observacion || ' - Total atenciones: ' || v_historial.total_atenciones || ', Costo total: ' || v_historial.costo_total, 1, 100);
            DBMS_OUTPUT.PUT_LINE(v_morosos(i).observacion);
        END LOOP;

    COMMIT;
END proc_calcular_morosos_rango;
/


/* PROC_CALCULAR_MOROSOS
   Procedimiento SIN PARAMETROS.
   No duplica logica: delega en proc_calcular_morosos_rango
   cubriendo todo el historial de pagos. Demuestra el uso de
   un procedimiento dentro de otro programa PL/SQL. */
CREATE OR REPLACE PROCEDURE proc_calcular_morosos
IS
BEGIN
    proc_calcular_morosos_rango(DATE '1900-01-01', DATE '9999-12-31');
END proc_calcular_morosos;
/


-- ============================================================
-- PRUEBA: ejecucion del procedimiento sin parametros
-- ============================================================

BEGIN
    proc_calcular_morosos;
END;
/

SELECT COUNT(*) FROM pago_moroso;
SELECT * FROM errores_proceso;


-- ============================================================
-- 3. PACKAGE
-- ============================================================

/* PKG_GESTION_MOROSOS
   Agrupa en una sola unidad logica la constante de negocio, la
   funcion de calculo de multa y los procedimientos de calculo
   de morosos, siguiendo la evolucion progresiva propuesta en el
   informe de la Evaluacion 1: primero objetos sueltos, luego
   agrupados en un package con especificacion (publica) y cuerpo
   (privado). */

-- ===== ESPECIFICACION (PUBLICA) =====
CREATE OR REPLACE PACKAGE pkg_gestion_morosos IS

    c_porc_multa_diario CONSTANT NUMBER := 0.05;

    FUNCTION fn_calcular_multa (
        p_valor_a_pagar NUMBER,
        p_dias_atraso   NUMBER
    ) RETURN NUMBER;

    PROCEDURE proc_calcular_morosos_rango (
        p_fecha_desde DATE,
        p_fecha_hasta DATE
    );

    PROCEDURE proc_calcular_morosos;

END pkg_gestion_morosos;
/


-- ===== CUERPO (PRIVADO) =====
CREATE OR REPLACE PACKAGE BODY pkg_gestion_morosos IS

    /* REGISTRAR_ERROR
       Elemento PRIVADO: no esta declarado en la especificacion,
       por lo tanto no puede invocarse desde fuera del package.
       Centraliza el INSERT INTO errores_proceso, que antes
       estaba repetido en cada rama de la seccion EXCEPTION. */
    PROCEDURE registrar_error (p_subprograma VARCHAR2, p_descripcion VARCHAR2) IS
    BEGIN
        INSERT INTO errores_proceso (nro_correlativo, subprograma_error, descripcion_error)
        VALUES (seq_errores_proceso.NEXTVAL, p_subprograma, p_descripcion);
    END registrar_error;


    FUNCTION fn_calcular_multa (
        p_valor_a_pagar NUMBER,
        p_dias_atraso   NUMBER
    ) RETURN NUMBER IS
    BEGIN
        RETURN TRUNC(p_valor_a_pagar * (p_dias_atraso * c_porc_multa_diario));
    END fn_calcular_multa;


    PROCEDURE proc_calcular_morosos_rango (
        p_fecha_desde DATE,
        p_fecha_hasta DATE
    ) IS
        CURSOR cur_pago_atencion IS
            SELECT
                pa.ate_id AS atencion_id,
                pa.fecha_venc_pago AS fecha_vencimiento_pago,
                pa.fecha_pago AS fecha_pago,
                pa.valor_a_pagar AS valor_a_pagar,
                pa.monto_pagado AS monto_pagado,
                a.pac_run AS pac_run,
                p.dv_run AS pac_dv_run,
                p.pnombre||' '|| p.snombre||' '|| p.apaterno||' '|| p.amaterno AS pac_nombre,
                e.nombre AS especialidad_atencion,
                a.costo AS costo_atencion
            FROM pago_atencion pa
            JOIN atencion a ON pa.ate_id = a.ate_id
            JOIN paciente p ON a.pac_run = p.pac_run
            JOIN medico m ON a.med_run = m.med_run
            JOIN especialidad e ON m.esp_id = e.esp_id
            WHERE pa.fecha_venc_pago BETWEEN p_fecha_desde AND p_fecha_hasta;

        CURSOR cur_historial_paciente (p_pac_run NUMBER) IS
            SELECT
                COUNT(*) AS total_atenciones,
                SUM(costo) AS costo_total
            FROM atencion
            WHERE pac_run = p_pac_run;

        TYPE r_moroso IS RECORD(
            pac_run         NUMBER(8,0),
            monto_multa     NUMBER(14,0),
            dias_morosidad  NUMBER(6,0),
            fecha_venc_pago DATE,
            observacion     VARCHAR2(100)
        );

        TYPE t_morosos IS VARRAY(500) OF r_moroso;

        v_morosos         t_morosos := t_morosos();
        v_moroso          r_moroso;
        v_pago_atencion   cur_pago_atencion%ROWTYPE;
        v_historial       cur_historial_paciente%ROWTYPE;
        ex_costo_invalido EXCEPTION;

    BEGIN
        OPEN cur_pago_atencion;
            LOOP
                FETCH cur_pago_atencion INTO v_pago_atencion;
                EXIT WHEN cur_pago_atencion%NOTFOUND;

                BEGIN
                    IF (v_pago_atencion.valor_a_pagar IS NULL OR v_pago_atencion.valor_a_pagar <= 0
                    OR (v_pago_atencion.fecha_pago IS NOT NULL AND NVL(v_pago_atencion.monto_pagado,0) <= 0)
                OR (v_pago_atencion.fecha_pago IS NULL AND NVL(v_pago_atencion.monto_pagado,0) <> 0)) THEN
                        RAISE ex_costo_invalido;
                    END IF;

                    v_moroso.pac_run := v_pago_atencion.pac_run;
                    v_moroso.fecha_venc_pago := v_pago_atencion.fecha_vencimiento_pago;

                    IF (v_pago_atencion.fecha_pago IS NOT NULL AND v_pago_atencion.fecha_pago > v_pago_atencion.fecha_vencimiento_pago) THEN
                        v_moroso.dias_morosidad := TRUNC(v_pago_atencion.fecha_pago - v_pago_atencion.fecha_vencimiento_pago);
                        v_moroso.monto_multa := fn_calcular_multa(v_pago_atencion.valor_a_pagar, v_moroso.dias_morosidad);
                        v_moroso.observacion := 'Pago con atraso: paciente pago fuera de plazo';

                    ELSIF (v_pago_atencion.fecha_pago IS NULL AND TRUNC(SYSDATE) > TRUNC(v_pago_atencion.fecha_vencimiento_pago)) THEN
                        v_moroso.dias_morosidad := TRUNC(SYSDATE - v_pago_atencion.fecha_vencimiento_pago);
                        v_moroso.monto_multa := fn_calcular_multa(v_pago_atencion.valor_a_pagar, v_moroso.dias_morosidad);
                        v_moroso.observacion := 'Pago pendiente: paciente no ha pagado teniendo su plazo vencido';
                    END IF;

                    IF (v_pago_atencion.fecha_pago IS NOT NULL AND v_pago_atencion.fecha_pago > v_pago_atencion.fecha_vencimiento_pago)
                        OR (v_pago_atencion.fecha_pago IS NULL AND TRUNC(SYSDATE) > TRUNC(v_pago_atencion.fecha_vencimiento_pago)) THEN

                        v_morosos.EXTEND;
                        v_morosos(v_morosos.COUNT) := v_moroso;

                        INSERT INTO pago_moroso
                        VALUES(v_pago_atencion.pac_run,
                               v_pago_atencion.pac_dv_run,
                               v_pago_atencion.pac_nombre,
                               v_pago_atencion.atencion_id,
                               v_pago_atencion.fecha_vencimiento_pago,
                               v_pago_atencion.fecha_pago,
                               v_moroso.dias_morosidad,
                               v_pago_atencion.especialidad_atencion,
                               v_pago_atencion.costo_atencion,
                               v_moroso.monto_multa,
                               v_moroso.observacion);
                    END IF;

                EXCEPTION
                    WHEN DUP_VAL_ON_INDEX THEN
                        registrar_error('PKG_GESTION_MOROSOS.PROC_CALCULAR_MOROSOS_RANGO',
                            'Registro duplicado para el paciente de Rut: '|| v_pago_atencion.pac_run || ', atencion: ' ||v_pago_atencion.atencion_id);

                    WHEN ex_costo_invalido THEN
                        registrar_error('PKG_GESTION_MOROSOS.PROC_CALCULAR_MOROSOS_RANGO',
                            'El paciente: ' || v_pago_atencion.pac_run || ' de la atencion: ' ||v_pago_atencion.atencion_id || ' su valor a pagar por la atencion es de: ' ||v_pago_atencion.valor_a_pagar);

                    WHEN OTHERS THEN
                        registrar_error('PKG_GESTION_MOROSOS.PROC_CALCULAR_MOROSOS_RANGO',
                            'Error no controlado en atencion: ' || v_pago_atencion.atencion_id || ': ' || SQLERRM);
                END;

            END LOOP;
        CLOSE cur_pago_atencion;

        FOR i IN 1..v_morosos.COUNT
            LOOP
                OPEN cur_historial_paciente (v_morosos(i).pac_run);
                    FETCH cur_historial_paciente INTO v_historial;
                CLOSE cur_historial_paciente;

                v_morosos(i).observacion := SUBSTR(v_morosos(i).observacion || ' - Total atenciones: ' || v_historial.total_atenciones || ', Costo total: ' || v_historial.costo_total, 1, 100);
                DBMS_OUTPUT.PUT_LINE(v_morosos(i).observacion);
            END LOOP;

        COMMIT;
    END proc_calcular_morosos_rango;


    PROCEDURE proc_calcular_morosos IS
    BEGIN
        proc_calcular_morosos_rango(DATE '1900-01-01', DATE '9999-12-31');
    END proc_calcular_morosos;

END pkg_gestion_morosos;
/


-- ============================================================
-- PRUEBA: uso del package desde fuera (siempre con prefijo)
-- ============================================================

SELECT ate_id,
       valor_a_pagar,
       pkg_gestion_morosos.fn_calcular_multa(valor_a_pagar, 10) AS multa_simulada_10_dias
FROM pago_atencion
WHERE ROWNUM <= 5;

-- BEGIN
--     pkg_gestion_morosos.proc_calcular_morosos;
-- END;
-- /
-- (descomentar solo si ya se limpio PAGO_MOROSO, para evitar duplicados)

-- Esto deberia fallar en compilacion si se descomenta, porque
-- registrar_error es privado y no esta en la especificacion:
-- BEGIN
--     pkg_gestion_morosos.registrar_error('TEST', 'prueba de acceso privado');
-- END;
-- /


-- ============================================================
-- 4. TRIGGERS
-- ============================================================

-- ----- Tablas y secuencias de apoyo para los triggers -----

CREATE SEQUENCE seq_auditoria_pago
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE;

CREATE TABLE auditoria_pago_atencion (
    nro_auditoria       NUMBER NOT NULL,
    ate_id              NUMBER(3) NOT NULL,
    fecha_pago_anterior DATE,
    fecha_pago_nueva    DATE,
    usuario_bd          VARCHAR2(128) NOT NULL,
    fecha_cambio        DATE NOT NULL
);
ALTER TABLE auditoria_pago_atencion ADD CONSTRAINT pk_auditoria_pago_atencion PRIMARY KEY (nro_auditoria);


CREATE SEQUENCE seq_control_proceso
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE;

CREATE TABLE control_proceso_morosos (
    nro_ejecucion   NUMBER NOT NULL,
    fecha_ejecucion DATE NOT NULL,
    usuario_bd      VARCHAR2(128) NOT NULL
);
ALTER TABLE control_proceso_morosos ADD CONSTRAINT pk_control_proceso_morosos PRIMARY KEY (nro_ejecucion);


/* TRG_AUDITORIA_FECHA_PAGO
   Trigger A NIVEL DE FILA (FOR EACH ROW).
   Se dispara una vez por cada fila de PAGO_ATENCION cuya
   FECHA_PAGO se actualiza, dejando registro del valor anterior
   (:OLD) y el nuevo (:NEW) en AUDITORIA_PAGO_ATENCION. */
CREATE OR REPLACE TRIGGER trg_auditoria_fecha_pago
BEFORE UPDATE OF fecha_pago ON pago_atencion
FOR EACH ROW
BEGIN
    INSERT INTO auditoria_pago_atencion (
        nro_auditoria, ate_id, fecha_pago_anterior, fecha_pago_nueva, usuario_bd, fecha_cambio
    ) VALUES (
        seq_auditoria_pago.NEXTVAL, :OLD.ate_id, :OLD.fecha_pago, :NEW.fecha_pago, USER, SYSDATE
    );
END trg_auditoria_fecha_pago;
/


/* TRG_CONTROL_PROCESO_MOROSOS
   Trigger A NIVEL DE SENTENCIA (sin FOR EACH ROW).
   Asociado al MISMO evento que el trigger de fila anterior
   (UPDATE OF fecha_pago ON pago_atencion), pero sin FOR EACH ROW:
   se dispara UNA SOLA VEZ por cada sentencia UPDATE ejecutada,
   sin importar cuantas filas haya afectado esa sentencia. Esto
   es lo que permite contrastarlo de forma real contra el trigger
   de fila: un UPDATE que modifica varias filas en una sola
   sentencia dispara el trigger de fila varias veces, pero el de
   sentencia solo una vez.
   (Nota de diseno: NO se asocio a PAGO_MOROSO porque
   proc_calcular_morosos inserta fila por fila dentro de un LOOP,
   es decir, ejecuta muchas sentencias INSERT de una sola fila
   cada una -no una sola sentencia masiva-, por lo que un trigger
   de sentencia ahi se dispararia igual de seguido que uno de
   fila y no demostraria la diferencia que pide la pauta.) */
-- DROP defensivo: CREATE OR REPLACE TRIGGER no permite cambiar la
-- tabla de un trigger ya existente (ORA-04095). Este bloque elimina
-- la version anterior si existe, ignorando el error ORA-04080
-- ("trigger no existe") si se ejecuta por primera vez.
BEGIN
    EXECUTE IMMEDIATE 'DROP TRIGGER trg_control_proceso_morosos';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -4080 THEN
            RAISE;
        END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_control_proceso_morosos
AFTER UPDATE OF fecha_pago ON pago_atencion
BEGIN
    INSERT INTO control_proceso_morosos (nro_ejecucion, fecha_ejecucion, usuario_bd)
    VALUES (seq_control_proceso.NEXTVAL, SYSDATE, USER);
END trg_control_proceso_morosos;
/


-- ============================================================
-- PRUEBA: disparar ambos triggers con UNA sola sentencia UPDATE
-- que afecta VARIAS filas (ajustar los ate_id a los de tu entorno)
-- ============================================================

-- UPDATE pago_atencion SET fecha_pago = SYSDATE WHERE ate_id IN (100, 101, 102);

-- Trigger de FILA: deberia haber 1 fila nueva por cada ate_id modificado
-- SELECT * FROM auditoria_pago_atencion;

-- Trigger de SENTENCIA: deberia haber UNA sola fila nueva, sin importar
-- cuantos ate_id se hayan modificado en el UPDATE anterior
-- SELECT * FROM control_proceso_morosos;
