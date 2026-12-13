SET DEFINE OFF
SET SQLBLANKLINES ON
CREATE SEQUENCE seq_errores_proceso  -- Genera automaticamente el numero correlativo (NRO_CORRELATIVO) para cada fila que se inserta en ERRORES_PROCESO, sin repetirse aunque el bloque se ejecute varias veces
START WITH 1
INCREMENT BY 1
NOCACHE
NOCYCLE;


SET SERVEROUTPUT ON
DECLARE
    CURSOR cur_pago_atencion IS /*CURSOR QUE RECORRA TODA LA TABLA "PAGO_ATENCION"*/
        SELECT
            pa.ate_id AS ATENCION_ID,
            pa.fecha_venc_pago AS FECHA_VENCIMIENTO_PAGO,
            pa.fecha_pago AS FECHA_PAGO,
            pa.valor_a_pagar AS VALOR_A_PAGAR,
            pa.monto_pagado AS MONTO_PAGADO,
            pa.obs_pago AS OBS_PAGO,
            a.pac_run AS PAC_RUN,
            p.dv_run AS PAC_DV_RUN,
            p.pnombre||' '|| p.snombre||' '|| p.apaterno||' '|| p.amaterno AS PAC_NOMBRE,
            e.nombre AS ESPECIALIDAD_ATENCION,
            a.costo AS COSTO_ATENCION
            
        FROM pago_atencion pa
        JOIN atencion a ON pa.ate_id = a.ate_id
        JOIN paciente p ON a.pac_run = p.pac_run
        JOIN medico m ON a.med_run = m.med_run
        JOIN especialidad e ON m.esp_id = e.esp_id;
        
    CURSOR cur_historial_paciente (p_pac_run NUMBER) IS /*CURSOR CON PARAMETRO: recibe el RUN de un paciente moroso y calcula su historial completo en ATENCION*/
        SELECT 
            COUNT(*) AS TOTAL_ATENCIONES, -- Cuantas atenciones ha tenido el paciente en total (moroso o no)
            SUM(costo) AS COSTO_TOTAL  -- Suma del costo de todas esas atenciones
        FROM atencion
        WHERE pac_run = p_pac_run;  -- p_pac_run cambia en cada vuelta del FOR, segun el paciente que se este consultando
        
        TYPE r_moroso IS RECORD( /*ESTRUCTURA QUE AGRUPA LOS DATOS DE UN PACIENTE MOROSO YA CALCULADO*/
            pac_run             NUMBER(8,0),
            monto_multa         NUMBER(14,0),
            dias_morosidad      NUMBER(6,0),
            fecha_venc_pago     DATE,
            observacion       VARCHAR2(100)
        );
        
        TYPE t_morosos IS VARRAY(500) OF r_moroso; /*LISTA DE HASTA 500 REGISTROS TIPO r_moroso (1 POR CADA POSIBLE ATENCION MOROSA)*/
            
    v_morosos           t_morosos := t_morosos(); /*VARIABLE VARRAY INICIALIZADA VACIA*/
    v_moroso            r_moroso;
    v_pago_atencion     cur_pago_atencion%ROWTYPE; /*Variable tipo RECORD que almacena una fila completa devuelta por el cursor (todas las columnas del SELECT)*/
    v_historial         cur_historial_paciente%ROWTYPE;
    ex_costo_invalido   EXCEPTION;  -- Validación de importes según el estado del pago
    v_msg_error         VARCHAR2(500);
    
BEGIN
    OPEN cur_pago_atencion; /*ABRE EL CURSOR Y EJECUTA SU SELECT AUTOMATICAMENTE*/
        LOOP
            FETCH cur_pago_atencion INTO v_pago_atencion; /*Trae la siguiente fila del cursor y la guarda en el RECORD v_pago_atencion*/
            EXIT WHEN cur_pago_atencion%NOTFOUND; /*Si ya no hay mas filas que traer, corta el loop*/
            
            BEGIN
                
                /*EXCEPCION DE COSTO INVALIDO*/
                IF (v_pago_atencion.VALOR_A_PAGAR IS NULL OR v_pago_atencion.VALOR_A_PAGAR <= 0 
                OR (v_pago_atencion.fecha_pago IS NOT NULL AND NVL(v_pago_atencion.monto_pagado,0) <= 0)
                OR (v_pago_atencion.fecha_pago IS NULL AND NVL(v_pago_atencion.monto_pagado,0) <> 0)) THEN
                    RAISE ex_costo_invalido;
                END IF;
                
                v_moroso.pac_run := v_pago_atencion.PAC_RUN; /*Copia el RUN del paciente (no depende del escenario)*/
                v_moroso.fecha_venc_pago := v_pago_atencion.FECHA_VENCIMIENTO_PAGO; /*Copia la fecha de vencimiento (tampoco depende del escenario)*/
            
                /*CALCULOS + CONDICIONALES IF*/
                IF (v_pago_atencion.FECHA_PAGO IS NOT NULL AND v_pago_atencion.FECHA_PAGO > v_pago_atencion.FECHA_VENCIMIENTO_PAGO) THEN
                    /*ESCENARIO A: el paciente pago, pero despues de la fecha de vencimiento (pago con atraso)*/
                    v_moroso.dias_morosidad := TRUNC(v_pago_atencion.FECHA_PAGO - v_pago_atencion.FECHA_VENCIMIENTO_PAGO); -- Dias de atraso = fecha en que pago menos fecha limite
                    v_moroso.monto_multa := TRUNC(v_pago_atencion.VALOR_A_PAGAR * (v_moroso.dias_morosidad * 0.05)); -- monto de la multa
                    v_moroso.observacion := 'Pago con atraso: paciente pagó fuera de plazo';
                
                ELSIF (v_pago_atencion.FECHA_PAGO IS NULL AND TRUNC(SYSDATE) > TRUNC(v_pago_atencion.fecha_vencimiento_pago)) THEN
                    /*ESCENARIO B: el paciente aun no ha pagado y ya se paso la fecha de vencimiento*/
                    v_moroso.dias_morosidad := TRUNC(SYSDATE - v_pago_atencion.FECHA_VENCIMIENTO_PAGO); -- Dias de atraso = hoy menos fecha limite
                    v_moroso.monto_multa := TRUNC(v_pago_atencion.VALOR_A_PAGAR * (v_moroso.dias_morosidad * 0.05)); -- monto de la multa
                    v_moroso.observacion := 'Pago pendiente: paciente no ha pagado teniendo su plazo vencido';
                
                END IF;
            
                IF (v_pago_atencion.FECHA_PAGO IS NOT NULL AND v_pago_atencion.FECHA_PAGO > v_pago_atencion.FECHA_VENCIMIENTO_PAGO) 
                    OR (v_pago_atencion.FECHA_PAGO IS NULL AND TRUNC(SYSDATE) > TRUNC(v_pago_atencion.fecha_vencimiento_pago)) THEN -- Es moroso? se guarda en el VARRAY
                    
                    v_morosos.EXTEND;
                    v_morosos(v_morosos.COUNT) := v_moroso;   
                    
                    /*INSERCION DE LOS DATOS EN LA TABLA "PAGO_MOROSO"*/
                    INSERT INTO pago_moroso
                    VALUES(v_pago_atencion.PAC_RUN,
                           v_pago_atencion.PAC_DV_RUN,
                           v_pago_atencion.PAC_NOMBRE,
                           v_pago_atencion.ATENCION_ID,
                           v_pago_atencion.FECHA_VENCIMIENTO_PAGO,
                           v_pago_atencion.FECHA_PAGO,
                           v_moroso.dias_morosidad,
                           v_pago_atencion.ESPECIALIDAD_ATENCION,
                           v_pago_atencion.COSTO_ATENCION,
                           v_moroso.monto_multa,
                           v_moroso.observacion);
                    
                END IF; 
                
            EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN  -- Excepcion predefinida de Oracle: salta si el INSERT intenta repetir la llave primaria (pac_run, ate_id) ya existente en PAGO_MOROSO
                    INSERT INTO errores_proceso (nro_correlativo, subprograma_error, descripcion_error)
                    VALUES(seq_errores_proceso.NEXTVAL, 'PROCESO_CALCULO_MOROSOS', 'Registro duplicado para el paciente de Rut: '|| v_pago_atencion.PAC_RUN || ', atencion: ' ||v_pago_atencion.ATENCION_ID);
                    
                WHEN ex_costo_invalido THEN  -- Validación de importes según el estado del pago
                    INSERT INTO errores_proceso (nro_correlativo, subprograma_error, descripcion_error)
                    VALUES(seq_errores_proceso.NEXTVAL, 'PROCESO_CALCULO_MOROSOS', 'El paciente: ' || v_pago_atencion.PAC_RUN || ' de la atencion: ' ||v_pago_atencion.ATENCION_ID || ' su valor a pagar por la atencion es de: ' ||v_pago_atencion.VALOR_A_PAGAR);
                
                WHEN OTHERS THEN  -- Red de seguridad generica: captura cualquier otro error no anticipado, usando SQLERRM (guardado antes en variable, no directo en el INSERT) para saber el detalle exacto del error
                    v_msg_error := 'Error no controlado en atencion: ' || v_pago_atencion.ATENCION_ID || ': ' || SQLERRM;
                    INSERT INTO errores_proceso
                    VALUES(seq_errores_proceso.NEXTVAL,'PROCESO_CALCULO_MOROSOS', v_msg_error);
            END;
                
        END LOOP;
    CLOSE cur_pago_atencion;
    
    /*LOOP ANIDADO: recorre el VARRAY ya lleno (despues de cerrar el cursor principal) para enriquecer la observacion de cada moroso con su historial*/
    FOR i IN 1..v_morosos.COUNT 
        LOOP
            OPEN cur_historial_paciente (v_morosos(i).pac_run); -- Abre el segundo cursor, pasandole el RUN del moroso actual como parametro
                FETCH cur_historial_paciente INTO v_historial;  -- Trae el resultado (siempre 1 fila, por ser COUNT/SUM)
            CLOSE cur_historial_paciente;  -- Cierra el cursor para poder reabrirlo con el siguiente paciente
            
            v_morosos(i).observacion := SUBSTR(v_morosos(i).observacion || ' - Total atenciones: ' || v_historial.TOTAL_ATENCIONES || ', Costo total: ' || v_historial.COSTO_TOTAL, 1, 100);  -- Concatena el historial al texto ya existente, cortando a 100 caracteres para no exceder el VARCHAR2(100) de la columna
            DBMS_OUTPUT.PUT_LINE(v_morosos(i).observacion);   -- Muestra el resultado final en pantalla, para verificar el proceso
        END LOOP;

END;
/

SELECT COUNT(*) FROM pago_moroso;
SELECT * FROM errores_proceso;
