// Ejecutar con mongosh después de cargar la demostración.
const basePrueba = db.getSiblingDB("maxsalud_portafolio");
const citas = basePrueba.atenciones.find().toArray();
function verificar(ok, mensaje) { if (!ok) throw new Error(mensaje); }
verificar(citas.length === 15, "Número de atenciones");
verificar(basePrueba.pacientes.countDocuments({}) === 12, "Pacientes");
verificar(basePrueba.medicos.countDocuments({}) === 11, "Médicos");
verificar(basePrueba.medicos.findOne({_id:10006}).telefono === "000000001", "Cambio de teléfono");
let total = 0, multas = 0;
for (const a of citas) {
  const p = a.pago;
  const dias = Math.max(0,Math.trunc((p.fecha_pago-p.fecha_venc_pago)/86400000));
  verificar(dias === p.dias_morosidad && Math.trunc(p.valor_a_pagar*dias/20) === p.monto_multa, "Multa "+a._id);
  verificar((dias>10) === (a.prioridad_cobranza==="Alta"), "Prioridad "+a._id);
  total += p.valor_a_pagar;
  multas += p.monto_multa;
}
verificar(total === 400438 && multas === 46479, "Totales");
print("OK: 15 atenciones, monto a pagar 400438, multas 46479");
