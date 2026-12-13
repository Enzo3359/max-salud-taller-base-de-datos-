# 02 · Cálculo reutilizable y auditoría

[Volver al proyecto](../README.md) · [Ver objetos](../oracle/02_objetos.sql) · [Probar](../oracle/03_verificar.sql)

El segundo trabajo separa el cálculo de la multa del recorrido de los pagos. Esto permite comprobar la fórmula con una entrada conocida antes de investigar problemas en los datos.

- `fn_porc_multa_diario` define la tasa del ejercicio. `fn_calcular_multa` recibe el valor y los días de atraso.
- `proc_calcular_morosos_rango` limita el procesamiento por fechas. La variante general procesa el historial.
- El paquete `pkg_gestion_morosos` agrupa las operaciones y centraliza el registro de errores.

## Cómo interpretar una actualización masiva
Un cambio de dos fechas en una sola instrucción produce dos tipos de evidencia. El trigger por fila registra los valores de cada pago en `auditoria_pago_atencion`. El trigger por sentencia registra una sola operación en `control_proceso_morosos`.

La comprobación compara los conteos antes y después. Se esperan dos filas de auditoría y una de control. Al final se revierten los cambios de prueba. Los valores consumidos de las secuencias no se revierten.
