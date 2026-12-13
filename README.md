# Clínica MaxSalud
**Oracle SQL · PL/SQL · MongoDB** — Proyecto académico grupal de bases de datos, Duoc UC. Portafolio de Enzo Moraga Cabrera.

¿Qué pagos están atrasados, qué multa corresponde y cómo se puede rastrear un cambio de fecha? El proyecto aborda estas preguntas en Oracle y explora cómo consultar la misma información con un modelo documental.

**Oracle XE** · 59 atrasos válidos, 6 importes inválidos y 522.220 en multas. [Resultados y límites](AUDITORIA.md) · [Registro resumido](pruebas/evidencia-oracle.txt)

## Recorrido de dos minutos
| Pregunta | Informe | Código |
|---|---|---|
| ¿Cómo se detecta un atraso? | [01 · Morosidad](informes/01-morosidad.md) | [Bloque PL/SQL](oracle/01_bloque.sql) |
| ¿Cómo se audita un cambio? | [02 · Auditoría](informes/02-auditoria.md) | [Funciones, paquete y triggers](oracle/02_objetos.sql) |
| ¿Qué especialidades acumulan multas? | [03 · Modelo documental](informes/03-mongodb.md) | [CRUD y agregaciones](mongodb/migracion_crud_maxsalud.js) |

La carga de demostración de Oracle incluye 100 pacientes, 33 médicos, 472 atenciones y 472 pagos. Son recuentos de las instrucciones de inserción. La muestra de MongoDB es independiente y más pequeña.

## Cómo probarlo
Usa exclusivamente entornos desechables y vacíos. Los scripts crean objetos y modifican datos. No requieren credenciales incluidas en el repositorio.

**Oracle** — En SQL Developer, ejecuta [el esquema de demostración](oracle/00_esquema_demo.sql) con F5. Después elige **una** ruta.

- Para estudiar cursores y colecciones, ejecuta `oracle/01_bloque.sql`.
- Para probar funciones y auditoría, ejecuta `oracle/02_objetos.sql` y después [las comprobaciones](oracle/03_verificar.sql).

Las dos rutas crean `seq_errores_proceso`. Para comparar ambas, prepara un esquema nuevo para cada una. Las fechas de la muestra se fijaron con 2026 como año de referencia. Consulta la [auditoría y las pruebas](AUDITORIA.md).

**MongoDB** — Con una instancia local de prueba en ejecución, abre una terminal en la raíz de este proyecto y ejecuta:

```sh
mongosh --file mongodb/migracion_crud_maxsalud.js
```

La demostración se detiene si la base `maxsalud_portafolio` ya contiene colecciones. Las dos consultas finales imprimen los resultados.

## Alcance
Este material adapta tres entregas académicas. Se sustituyeron los datos identificativos, se retiró la limpieza inicial de tablas y colecciones, y se añadieron comprobaciones y resúmenes técnicos para el portafolio. Los informes son síntesis, no reproducciones de los originales. Se utilizó Claude Code como apoyo durante el proyecto. El cálculo de multas es una regla del ejercicio académico.
