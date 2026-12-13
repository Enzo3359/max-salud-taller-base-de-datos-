# 01 · Identificación de pagos atrasados

[Volver al proyecto](../README.md) · [Ver implementación](../oracle/01_bloque.sql)

Una atención puede estar pagada fuera de plazo o seguir pendiente después del vencimiento. Comparar solo los importes deja fuera el primer caso.

## Decisión de cálculo
El cursor `cur_pago_atencion` recorre los pagos. Para los ya pagados compara la fecha efectiva con el vencimiento. Si no hay pago, utiliza la fecha del sistema. Un registro compuesto reúne los datos del caso y un VARRAY conserva los resultados. El cursor parametrizado `cur_historial_paciente` recupera las atenciones del paciente.

## Ejemplo calculado con datos ficticios
Para una cuenta de $20.000 que vence el 10 de abril, la regla del ejercicio aplica un 5 % diario y trunca las fracciones.

| Situación | Días de atraso | Multa esperada |
|---|---:|---:|
| Pago el 10 de abril | 0 | $0 |
| Pago el 13 de abril | 3 | $3.000 |
| Sin pago al 15 de abril | 5 | $5.000 |

## Diagnóstico
Si una multa parece incorrecta, revisa primero las fechas de la atención, después los días calculados y finalmente la tasa. El bloque termina con consultas a `pago_moroso` y `errores_proceso`. La colección admite 500 elementos, un límite que conviene revisar antes de ampliar la muestra.
