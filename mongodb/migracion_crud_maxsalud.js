const demo = db.getSiblingDB("maxsalud_portafolio");
if (demo.getCollectionNames().length) throw new Error("La base de demostración debe estar vacía.");

// pacientes: PACIENTE + SALUD + TIPO_SALUD en un solo documento
demo.pacientes.insertMany([
  { _id: 10038,  dv_run: "0", nombre_completo: "Persona demo 1",
    fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
    sistema_salud: { sal_id: 40, descripcion: "Tramo D", costo_pago: 45,
      tipo_salud: { tipo_sal_id: "F", descripcion: "Fonasa" } } },

  { _id: 10072,  dv_run: "0", nombre_completo: "Persona demo 2",
    fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
    sistema_salud: { sal_id: 130, descripcion: "Personal Retirado FFAA", costo_pago: 35,
      tipo_salud: { tipo_sal_id: "FA", descripcion: "Fuerzas Armadas" } } },

  { _id: 10119,  dv_run: "0", nombre_completo: "Persona demo 3",
    fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
    sistema_salud: { sal_id: 10, descripcion: "Tramo A", costo_pago: 0,
      tipo_salud: { tipo_sal_id: "F", descripcion: "Fonasa" } } },

  { _id: 10063,  dv_run: "0", nombre_completo: "Persona demo 4",
    fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
    sistema_salud: { sal_id: 40, descripcion: "Tramo D", costo_pago: 45,
      tipo_salud: { tipo_sal_id: "F", descripcion: "Fonasa" } } },

  { _id: 10049,  dv_run: "0", nombre_completo: "Persona demo 5",
    fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
    sistema_salud: { sal_id: 90, descripcion: "Consalud", costo_pago: 70,
      tipo_salud: { tipo_sal_id: "I", descripcion: "Isapre" } } },

  { _id: 10126,  dv_run: "0", nombre_completo: "Persona demo 6",
    fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
    sistema_salud: { sal_id: 10, descripcion: "Tramo A", costo_pago: 0,
      tipo_salud: { tipo_sal_id: "F", descripcion: "Fonasa" } } },

  { _id: 10034,  dv_run: "0", nombre_completo: "Persona demo 7",
    fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
    sistema_salud: { sal_id: 120, descripcion: "Carga Familiar FFAA", costo_pago: 50,
      tipo_salud: { tipo_sal_id: "FA", descripcion: "Fuerzas Armadas" } } },

  { _id: 10041,  dv_run: "0", nombre_completo: "Persona demo 8",
    fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
    sistema_salud: { sal_id: 50, descripcion: "Mas Vida", costo_pago: 46,
      tipo_salud: { tipo_sal_id: "I", descripcion: "Isapre" } } },

  { _id: 10035,  dv_run: "0", nombre_completo: "Persona demo 9",
    fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
    sistema_salud: { sal_id: 70, descripcion: "Banmedica", costo_pago: 37,
      tipo_salud: { tipo_sal_id: "I", descripcion: "Isapre" } } },

  { _id: 10058,  dv_run: "0", nombre_completo: "Persona demo 10",
    fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
    sistema_salud: { sal_id: 60, descripcion: "Colmena", costo_pago: 55,
      tipo_salud: { tipo_sal_id: "I", descripcion: "Isapre" } } },

  { _id: 10050,  dv_run: "0", nombre_completo: "Persona demo 11",
    fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
    sistema_salud: { sal_id: 110, descripcion: "Personal activo FFAA", costo_pago: 30,
      tipo_salud: { tipo_sal_id: "FA", descripcion: "Fuerzas Armadas" } } },

  { _id: 10107, dv_run: "0", nombre_completo: "Persona demo 12",
    fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
    sistema_salud: { sal_id: 20, descripcion: "Tramo B", costo_pago: 25,
      tipo_salud: { tipo_sal_id: "F", descripcion: "Fonasa" } } }
]);


// medicos: MEDICO + ESPECIALIDAD + CARGO + UNIDAD en un solo documento; jefe_rut queda como referencia (relacion jerarquica)
demo.medicos.insertMany([
  { _id: 10003,  dv_run: "0", nombre_completo: "Persona demo 13",
    telefono: "000000000", sueldo_base: 500000, fecha_contrato: ISODate("2020-05-09"),
    comision: 0.15,
    especialidad: { esp_id: 900, nombre: "Dermatologia" },
    cargo:        { car_id: 500, nombre: "Medico Atencion Infantil" },
    unidad:       { uni_id: 100, nombre: "Atencion Ambulatoria" },
    jefe_rut: 10002 },

  { _id: 10002,  dv_run: "0", nombre_completo: "Persona demo 14",
    telefono: "000000000", sueldo_base: 500000, fecha_contrato: ISODate("2011-08-23"),
    comision: null,
    especialidad: { esp_id: 200, nombre: "Gastroenterologia" },
    cargo:        { car_id: 200, nombre: "Medico Auditor" },
    unidad:       { uni_id: 100, nombre: "Atencion Ambulatoria" },
    jefe_rut: 10001 },

  { _id: 10006,  dv_run: "0", nombre_completo: "Persona demo 15",
    telefono: "000000000", sueldo_base: 500000, fecha_contrato: ISODate("2023-05-15"),
    comision: 0.09,
    especialidad: { esp_id: 200, nombre: "Gastroenterologia" },
    cargo:        { car_id: 500, nombre: "Medico Atencion Infantil" },
    unidad:       { uni_id: 100, nombre: "Atencion Ambulatoria" },
    jefe_rut: 10005 },

  { _id: 10004,  dv_run: "0", nombre_completo: "Persona demo 16",
    telefono: "000000000", sueldo_base: 500000, fecha_contrato: ISODate("2020-08-24"),
    comision: 0.05,
    especialidad: { esp_id: 900, nombre: "Dermatologia" },
    cargo:        { car_id: 800, nombre: "Medico Atencion Urgencia" },
    unidad:       { uni_id: 700, nombre: "Cirugia" },
    jefe_rut: 10003 },

  { _id: 10018,  dv_run: "0", nombre_completo: "Persona demo 17",
    telefono: "000000000", sueldo_base: 500000, fecha_contrato: ISODate("2018-08-16"),
    comision: null,
    especialidad: { esp_id: 700, nombre: "Medicina General" },
    cargo:        { car_id: 500, nombre: "Medico Atencion Infantil" },
    unidad:       { uni_id: 100, nombre: "Atencion Ambulatoria" },
    jefe_rut: 10017 },

  { _id: 10009,  dv_run: "0", nombre_completo: "Persona demo 18",
    telefono: "000000000", sueldo_base: 500000, fecha_contrato: ISODate("2024-04-20"),
    comision: null,
    especialidad: { esp_id: 400, nombre: "Geriatria" },
    cargo:        { car_id: 400, nombre: "Medico Atencion Ambulatoria" },
    unidad:       { uni_id: 400, nombre: "Atencion Adulto" },
    jefe_rut: 10002 },

  { _id: 10008,  dv_run: "0", nombre_completo: "Persona demo 19",
    telefono: "000000000", sueldo_base: 500000, fecha_contrato: ISODate("2017-06-02"),
    comision: 0.14,
    especialidad: { esp_id: 200, nombre: "Gastroenterologia" },
    cargo:        { car_id: 500, nombre: "Medico Atencion Infantil" },
    unidad:       { uni_id: 200, nombre: "Atencion Urgencia" },
    jefe_rut: 10005 },

  { _id: 10026,  dv_run: "0", nombre_completo: "Persona demo 20",
    telefono: "000000000", sueldo_base: 500000, fecha_contrato: ISODate("2019-10-15"),
    comision: 0.07,
    especialidad: { esp_id: 600, nombre: "Pediatria" },
    cargo:        { car_id: 600, nombre: "Medico Maternidad" },
    unidad:       { uni_id: 500, nombre: "Atencion Infantil" },
    jefe_rut: 10025 },

  { _id: 10027,  dv_run: "0", nombre_completo: "Persona demo 21",
    telefono: "000000000", sueldo_base: 500000, fecha_contrato: ISODate("2011-03-20"),
    comision: 0.07,
    especialidad: { esp_id: 600, nombre: "Pediatria" },
    cargo:        { car_id: 600, nombre: "Medico Maternidad" },
    unidad:       { uni_id: 700, nombre: "Cirugia" },
    jefe_rut: 10025 },

  { _id: 10019,  dv_run: "0", nombre_completo: "Persona demo 22",
    telefono: "000000000", sueldo_base: 500000, fecha_contrato: ISODate("2009-06-23"),
    comision: 0.03,
    especialidad: { esp_id: 300, nombre: "Neurologia" },
    cargo:        { car_id: 800, nombre: "Medico Atencion Urgencia" },
    unidad:       { uni_id: 300, nombre: "Paciente Critico" },
    jefe_rut: 10002 },

  { _id: 10023,  dv_run: "0", nombre_completo: "Persona demo 23",
    telefono: "000000000", sueldo_base: 500000, fecha_contrato: ISODate("2017-01-27"),
    comision: 0.16,
    especialidad: { esp_id: 500, nombre: "Oftalmologia" },
    cargo:        { car_id: 500, nombre: "Medico Atencion Infantil" },
    unidad:       { uni_id: 200, nombre: "Atencion Urgencia" },
    jefe_rut: 10022 }
]);


// atenciones: equivale al JOIN de ATENCION + PAGO_ATENCION + PACIENTE + MEDICO + ESPECIALIDAD
// pago.monto_multa sigue la regla de negocio: multa = TRUNC(valor_a_pagar * dias_atraso * 0.05)
demo.atenciones.insertMany([
  { _id: 540, fecha_atencion: ISODate("2023-05-02"), hora_atencion: "11:15", costo: 14343,
    medico:   { run: 10023, nombre: "Persona demo 23", especialidad: "Oftalmologia" },
    paciente: { run: 10126, nombre: "Persona demo 6", sistema_salud: "Tramo A (Fonasa)" },
    pago: { fecha_venc_pago: ISODate("2023-06-02"), fecha_pago: ISODate("2023-06-02"),
            valor_a_pagar: 14343, monto_pagado: 14343, dias_morosidad: 0, monto_multa: 0,
            estado_pago: "Pagado a tiempo" } },

  { _id: 542, fecha_atencion: ISODate("2024-01-08"), hora_atencion: "09:45", costo: 16852,
    medico:   { run: 10009, nombre: "Persona demo 18", especialidad: "Geriatria" },
    paciente: { run: 10107, nombre: "Persona demo 12", sistema_salud: "Tramo B (Fonasa)" },
    pago: { fecha_venc_pago: ISODate("2024-02-08"), fecha_pago: ISODate("2024-02-20"),
            valor_a_pagar: 16852, monto_pagado: 16852, dias_morosidad: 12, monto_multa: 10111,
            estado_pago: "Pagado con atraso" } },

  { _id: 550, fecha_atencion: ISODate("2025-02-16"), hora_atencion: "18:45", costo: 18795,
    medico:   { run: 10004, nombre: "Persona demo 16", especialidad: "Dermatologia" },
    paciente: { run: 10107, nombre: "Persona demo 12", sistema_salud: "Tramo B (Fonasa)" },
    pago: { fecha_venc_pago: ISODate("2025-03-16"), fecha_pago: ISODate("2025-03-20"),
            valor_a_pagar: 18795, monto_pagado: 18795, dias_morosidad: 4, monto_multa: 3759,
            estado_pago: "Pagado con atraso" } },

  { _id: 551, fecha_atencion: ISODate("2026-03-28"), hora_atencion: "13:30", costo: 15396,
    medico:   { run: 10008, nombre: "Persona demo 19", especialidad: "Gastroenterologia" },
    paciente: { run: 10107, nombre: "Persona demo 12", sistema_salud: "Tramo B (Fonasa)" },
    pago: { fecha_venc_pago: ISODate("2026-04-28"), fecha_pago: ISODate("2026-04-28"),
            valor_a_pagar: 15396, monto_pagado: 15396, dias_morosidad: 0, monto_multa: 0,
            estado_pago: "Pagado a tiempo" } },

  { _id: 554, fecha_atencion: ISODate("2026-01-23"), hora_atencion: "12:30", costo: 9158,
    medico:   { run: 10003, nombre: "Persona demo 13", especialidad: "Dermatologia" },
    paciente: { run: 10119, nombre: "Persona demo 3", sistema_salud: "Tramo A (Fonasa)" },
    pago: { fecha_venc_pago: ISODate("2026-02-23"), fecha_pago: ISODate("2026-02-23"),
            valor_a_pagar: 9158, monto_pagado: 9158, dias_morosidad: 0, monto_multa: 0,
            estado_pago: "Pagado a tiempo" } },

  { _id: 555, fecha_atencion: ISODate("2026-01-11"), hora_atencion: "13:00", costo: 52852,
    medico:   { run: 10018, nombre: "Persona demo 17", especialidad: "Medicina General" },
    paciente: { run: 10035, nombre: "Persona demo 9", sistema_salud: "Banmedica (Isapre)" },
    pago: { fecha_venc_pago: ISODate("2026-02-11"), fecha_pago: ISODate("2026-02-20"),
            valor_a_pagar: 52852, monto_pagado: 52852, dias_morosidad: 9, monto_multa: 23783,
            estado_pago: "Pagado con atraso" } },

  { _id: 560, fecha_atencion: ISODate("2023-07-05"), hora_atencion: "17:45", costo: 34336,
    medico:   { run: 10006, nombre: "Persona demo 15", especialidad: "Gastroenterologia" },
    paciente: { run: 10063, nombre: "Persona demo 4", sistema_salud: "Tramo D (Fonasa)" },
    pago: { fecha_venc_pago: ISODate("2023-08-05"), fecha_pago: ISODate("2023-08-05"),
            valor_a_pagar: 34336, monto_pagado: 34336, dias_morosidad: 0, monto_multa: 0,
            estado_pago: "Pagado a tiempo" } },

  { _id: 563, fecha_atencion: ISODate("2023-03-25"), hora_atencion: "17:15", costo: 40681,
    medico:   { run: 10009, nombre: "Persona demo 18", especialidad: "Geriatria" },
    paciente: { run: 10035, nombre: "Persona demo 9", sistema_salud: "Banmedica (Isapre)" },
    pago: { fecha_venc_pago: ISODate("2023-04-25"), fecha_pago: ISODate("2023-04-25"),
            valor_a_pagar: 40681, monto_pagado: 40681, dias_morosidad: 0, monto_multa: 0,
            estado_pago: "Pagado a tiempo" } },

  { _id: 565, fecha_atencion: ISODate("2023-12-15"), hora_atencion: "10:30", costo: 33295,
    medico:   { run: 10009, nombre: "Persona demo 18", especialidad: "Geriatria" },
    paciente: { run: 10038, nombre: "Persona demo 1", sistema_salud: "Tramo D (Fonasa)" },
    pago: { fecha_venc_pago: ISODate("2024-01-15"), fecha_pago: ISODate("2024-01-15"),
            valor_a_pagar: 33295, monto_pagado: 33295, dias_morosidad: 0, monto_multa: 0,
            estado_pago: "Pagado a tiempo" } },

  { _id: 566, fecha_atencion: ISODate("2023-06-16"), hora_atencion: "16:30", costo: 27702,
    medico:   { run: 10002, nombre: "Persona demo 14", especialidad: "Gastroenterologia" },
    paciente: { run: 10050, nombre: "Persona demo 11", sistema_salud: "Personal activo FFAA (Fuerzas Armadas)" },
    pago: { fecha_venc_pago: ISODate("2023-07-16"), fecha_pago: ISODate("2023-07-16"),
            valor_a_pagar: 27702, monto_pagado: 27702, dias_morosidad: 0, monto_multa: 0,
            estado_pago: "Pagado a tiempo" } },

  { _id: 567, fecha_atencion: ISODate("2026-02-13"), hora_atencion: "17:30", costo: 37779,
    medico:   { run: 10008, nombre: "Persona demo 19", especialidad: "Gastroenterologia" },
    paciente: { run: 10041, nombre: "Persona demo 8", sistema_salud: "Mas Vida (Isapre)" },
    pago: { fecha_venc_pago: ISODate("2026-03-13"), fecha_pago: ISODate("2026-03-13"),
            valor_a_pagar: 37779, monto_pagado: 37779, dias_morosidad: 0, monto_multa: 0,
            estado_pago: "Pagado a tiempo" } },

  { _id: 568, fecha_atencion: ISODate("2026-01-22"), hora_atencion: "20:00", costo: 4668,
    medico:   { run: 10026, nombre: "Persona demo 20", especialidad: "Pediatria" },
    paciente: { run: 10072, nombre: "Persona demo 2", sistema_salud: "Personal Retirado FFAA (Fuerzas Armadas)" },
    pago: { fecha_venc_pago: ISODate("2026-02-22"), fecha_pago: ISODate("2026-03-05"),
            valor_a_pagar: 4668, monto_pagado: 4668, dias_morosidad: 11, monto_multa: 2567,
            estado_pago: "Pagado con atraso" } },

  { _id: 569, fecha_atencion: ISODate("2025-04-14"), hora_atencion: "17:30", costo: 31019,
    medico:   { run: 10027, nombre: "Persona demo 21", especialidad: "Pediatria" },
    paciente: { run: 10034, nombre: "Persona demo 7", sistema_salud: "Carga Familiar FFAA (Fuerzas Armadas)" },
    pago: { fecha_venc_pago: ISODate("2025-05-14"), fecha_pago: ISODate("2025-05-14"),
            valor_a_pagar: 15510, monto_pagado: 15510, dias_morosidad: 0, monto_multa: 0,
            estado_pago: "Pagado a tiempo" } },

  { _id: 570, fecha_atencion: ISODate("2024-01-11"), hora_atencion: "09:30", costo: 63045,
    medico:   { run: 10019, nombre: "Persona demo 22", especialidad: "Neurologia" },
    paciente: { run: 10049, nombre: "Persona demo 5", sistema_salud: "Consalud (Isapre)" },
    pago: { fecha_venc_pago: ISODate("2024-02-11"), fecha_pago: ISODate("2024-02-11"),
            valor_a_pagar: 63045, monto_pagado: 63045, dias_morosidad: 0, monto_multa: 0,
            estado_pago: "Pagado a tiempo" } },

  { _id: 571, fecha_atencion: ISODate("2025-05-12"), hora_atencion: "10:00", costo: 55536,
    medico:   { run: 10004, nombre: "Persona demo 16", especialidad: "Dermatologia" },
    paciente: { run: 10058, nombre: "Persona demo 10", sistema_salud: "Colmena (Isapre)" },
    pago: { fecha_venc_pago: ISODate("2025-06-12"), fecha_pago: ISODate("2025-06-18"),
            valor_a_pagar: 30545, monto_pagado: 30545, dias_morosidad: 6, monto_multa: 9163,
            estado_pago: "Pagado con atraso" } }
]);


// indices sobre los sub-campos, para mantener las consultas eficientes sin FKs
demo.atenciones.createIndex({ "paciente.run": 1 });
demo.atenciones.createIndex({ "medico.especialidad": 1 });
demo.atenciones.createIndex({ "pago.estado_pago": 1 });
demo.pacientes.createIndex({ "sistema_salud.tipo_salud.tipo_sal_id": 1 });


// --- CRUD ---

// CREATE: nueva atencion con pago pendiente
demo.atenciones.insertOne({
  _id: 900,
  fecha_atencion: new Date(),
  hora_atencion: "09:00",
  costo: 42000,
  medico:   { run: 10009, nombre: "Persona demo 18", especialidad: "Geriatria" },
  paciente: { run: 10041, nombre: "Persona demo 8", sistema_salud: "Mas Vida (Isapre)" },
  pago: {
    fecha_venc_pago: new Date(new Date().setDate(new Date().getDate() + 30)),
    fecha_pago: null,
    valor_a_pagar: 42000,
    monto_pagado: 0,
    dias_morosidad: 0,
    monto_multa: 0,
    estado_pago: "Pendiente"
  }
});

// CREATE: nuevo paciente
demo.pacientes.insertOne({
  _id: 10134, dv_run: "0", nombre_completo: "Persona demo 24",
  fecha_nacimiento: ISODate("1980-01-01"), telefono: "000000000",
  sistema_salud: { sal_id: 90, descripcion: "Consalud", costo_pago: 70,
    tipo_salud: { tipo_sal_id: "I", descripcion: "Isapre" } }
});


// READ: atenciones de un paciente, por su RUN
demo.atenciones.find({ "paciente.run": 10035 });

// READ: atenciones de una especialidad, con proyeccion de solo lo relevante
demo.atenciones.find(
  { "medico.especialidad": "Dermatologia" },
  { _id: 1, fecha_atencion: 1, "paciente.nombre": 1, "pago.estado_pago": 1 }
);

// READ: pagos con atraso, ordenados de mayor a menor dias de mora
demo.atenciones.find(
  { "pago.estado_pago": "Pagado con atraso" }
).sort({ "pago.dias_morosidad": -1 });


// UPDATE: registrar el pago de la atencion 900 creada en el CREATE
demo.atenciones.updateOne(
  { _id: 900 },
  {
    $set: {
      "pago.fecha_pago": new Date(),
      "pago.monto_pagado": 42000,
      "pago.estado_pago": "Pagado a tiempo"
    }
  }
);

// UPDATE: correccion de telefono de un medico
demo.medicos.updateOne(
  { _id: 10006 },
  { $set: { telefono: "000000001" } }
);

// UPDATE masivo: prioridad de cobranza para atenciones con mas de 10 dias de mora
demo.atenciones.updateMany(
  { "pago.dias_morosidad": { $gt: 10 } },
  { $set: { prioridad_cobranza: "Alta" } }
);


// DELETE: eliminar el paciente de prueba
demo.pacientes.deleteOne({ _id: 10134 });

// DELETE masivo: eliminar atenciones de prueba
demo.atenciones.deleteMany({ _id: { $in: [900] } });


// consulta de negocio: morosidad y multas totales por especialidad medica
printjson(demo.atenciones.aggregate([
  {
    $group: {
      _id: "$medico.especialidad",
      total_atenciones: { $sum: 1 },
      total_facturado: { $sum: "$pago.valor_a_pagar" },
      atenciones_morosas: {
        $sum: { $cond: [{ $eq: ["$pago.estado_pago", "Pagado con atraso"] }, 1, 0] }
      },
      total_multas: { $sum: "$pago.monto_multa" }
    }
  },
  {
    $project: {
      _id: 0,
      especialidad: "$_id",
      total_atenciones: 1,
      total_facturado: 1,
      atenciones_morosas: 1,
      total_multas: 1,
      porc_morosidad: {
        $round: [
          { $multiply: [{ $divide: ["$atenciones_morosas", "$total_atenciones"] }, 100] }, 1
        ]
      }
    }
  },
  { $sort: { total_multas: -1 } }
]).toArray());


// consulta de negocio 2: comision a pagar por medico (cruza atenciones con medicos,
// ya que el % de comision no se duplico dentro de atenciones)
printjson(demo.atenciones.aggregate([
  {
    $group: {
      _id: "$medico.run",
      nombre_medico: { $first: "$medico.nombre" },
      total_atenciones: { $sum: 1 },
      total_facturado: { $sum: "$pago.valor_a_pagar" }
    }
  },
  {
    $lookup: {
      from: "medicos",
      localField: "_id",
      foreignField: "_id",
      as: "info_medico"
    }
  },
  { $unwind: "$info_medico" },
  {
    $project: {
      _id: 0,
      run_medico: "$_id",
      nombre_medico: 1,
      total_atenciones: 1,
      total_facturado: 1,
      comision_pct: "$info_medico.comision",
      monto_comision: {
        $round: [
          { $multiply: ["$total_facturado", { $ifNull: ["$info_medico.comision", 0] }] }, 0
        ]
      }
    }
  },
  { $sort: { monto_comision: -1, total_facturado: -1 } }
]).toArray());
