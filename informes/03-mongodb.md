# 03 · De Oracle a MongoDB

[Volver al proyecto](../README.md) · [Ver script](../mongodb/migracion_crud_maxsalud.js)

La demostración carga documentos de ejemplo preparados a partir del modelo relacional. No abre una conexión a Oracle ni transfiere registros en tiempo real.

| Colección | Información agrupada | Motivo |
|---|---|---|
| pacientes | Identidad ficticia, previsión y tipo de salud | Consultar la cobertura junto al paciente |
| medicos | Especialidad, cargo y unidad | Consultar el perfil y conservar una referencia a la jefatura |
| atenciones | Paciente, médico y pago | Revisar el atraso sin reconstruir varias uniones |

## Operaciones y resultados esperados
El script crea índices, inserta registros de prueba, filtra atenciones, actualiza pagos y elimina datos de prueba. Las dos agregaciones responden preguntas diferentes:

1. **Morosidad por especialidad.** Agrupa atenciones, cuenta atrasos y suma multas. Permite distinguir el volumen de casos del monto acumulado.
2. **Comisión por médico.** Usa `$lookup` para recuperar el porcentaje de comisión desde la colección de médicos y aplicarlo al total facturado.

Al duplicar parte de los datos en la atención, una modificación posterior del perfil no actualiza automáticamente el historial. Para un sistema operativo habría que decidir qué datos deben conservarse tal como estaban en la fecha de atención.
