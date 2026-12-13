# Auditoría de Clínica MaxSalud
13 de diciembre de 2026 · Base local de comparación `9129958`

## Resultado
Oracle XE ejecutó los scripts 00, 02 y 03 mediante un archivo unificado. Las 1.134 inserciones y el cálculo independiente en SQLite concuerdan con los resultados de Oracle. MongoDB se probó en una base temporal. [Registro resumido](pruebas/evidencia-oracle.txt).

## Hallazgos y cambios
1. La atención 550 tenía un costo de 18.795 pero solo correspondía pagar 4.276. Se conservó el costo y se corrigieron el importe, el pago y la multa del documento MongoDB. Para cuatro días de atraso, truncar 4.276 × 4 × 0,05 da 855. La multa anterior era 3.759. La muestra pasó de 414.957 a 400.438 en importes y de 49.383 a 46.479 en multas.
2. El caso de impago era inalcanzable. La columna de fecha no admitía nulos y la validación rechazaba pagos sin importe abonado. Se permite fecha nula con importe abonado cero o nulo cuando la deuda es positiva. Se ampliaron las capacidades numéricas para atrasos prolongados. El cambio de esquema se verificó en SQLite. Oracle compiló la lógica, aunque queda por probar el caso de fecha nula en ese motor.
3. Las fechas de la carga dependían del año de ejecución y de conversiones implícitas. La copia fija las fechas del ejercicio con referencia 2026 para contrastarlas con MongoDB.
4. El ejemplo de actualización de triggers apuntaba a identificadores inexistentes. Se corrigió el ejemplo y se añadió una verificación que exige dos entradas por fila y una por sentencia.

## Evidencia
| Control | Resultado |
|---|---|
| MongoDB local mediante adaptador Node/BSON | 19 operaciones del script, además de la comprobación de base vacía |
| CRUD | 12 pacientes, 11 médicos y 15 atenciones finales. Tres búsquedas con 2, 3 y 5 resultados. Dos actualizaciones individuales, una masiva de 2 filas y dos eliminaciones de prueba |
| Agregaciones | 7 especialidades y 11 médicos. Se contrastaron las sumas, las multas, los conteos y las comisiones con los documentos |
| Integridad relacional | 15 tablas y 1.134 inserciones en SQLite. Las 472 atenciones enlazan con pacientes, médicos, especialidades y pagos |
| Comparación entre modelos | 15 atenciones por 9 campos coincidentes, incluyendo fechas, hora, identificadores de médico y paciente, costo e importes |
| Referencia de cálculo SQL | 59 atrasos válidos y 522.220 en multas. De los 64 registros fuera de fecha, 5 tienen valor cero. Los 6 registros de valor cero son 250, 323, 352, 504, 509 y 516 |
| Oracle XE | 17 tablas, 3 secuencias, 2 funciones, 2 procedimientos, paquete y cuerpo, 2 triggers. Sin objetos inválidos |
| Resultado en Oracle | 59 atrasos, 522.220 en multas y 6 importes inválidos. Ambas funciones devolvieron 3.000 para 20.000 con 3 días de atraso |
| Auditoría | Una actualización de dos filas produjo dos registros individuales y uno por sentencia. El script revirtió el cambio |

El bloque independiente 01 y el procedimiento interno del paquete no se ejecutaron por separado.

El adaptador externo ejecutó las operaciones contra el servidor real y retiró su base temporal. El intérprete mongosh no estaba disponible. Las cifras de MongoDB representan una muestra, no los 472 pagos completos. Los seis casos de importe cero deben conservarse para probar la gestión de errores.

## Repetir las pruebas
Desde la carpeta del proyecto, con Python 3, MongoDB local y mongosh instalados:

```powershell
python pruebas/datos.py
mongosh --file mongodb/migracion_crud_maxsalud.js
mongosh --file pruebas/mongo.js
```

La carga MongoDB requiere una base de demostración vacía. Para repetir el cruce completo con Python, exporta las 15 atenciones como arreglo JSON con fechas ISO simples y usa `python pruebas/datos.py muestra.json`.

Para Oracle, abre SQL*Plus desde esta carpeta con un usuario de laboratorio vacío, sin privilegios administrativos, con cuota y permisos de creación de tablas, procedimientos, secuencias y triggers. Ejecuta `@pruebas/oracle-unificado.sql`. El script crea y conserva objetos de prueba, ejecuta la ruta 02 y comprueba objetos inválidos, multas, errores y triggers. La ruta 01 se ensaya aparte con el esquema 00 y el bloque 01. No repitas los procedimientos sobre datos ya procesados, porque pueden aparecer duplicados en el registro de errores.
