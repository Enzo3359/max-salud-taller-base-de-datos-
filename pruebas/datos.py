# Verificación relacional en SQLite, no compila PL/SQL.
from pathlib import Path
import re,sqlite3,datetime
s=(Path(__file__).resolve().parents[1]/'oracle/00_esquema_demo.sql').read_text('utf8')
con=sqlite3.connect(':memory:')
con.execute('pragma foreign_keys=on')
constraints=re.findall(r'ALTER TABLE (\w+) ADD (CONSTRAINT [^;]+);',s,re.I)
for tab,d in re.findall(r'CREATE TABLE (\w+)\s*\((.*?)\);',s,re.S|re.I):
    rest=''.join(', '+c for t,c in constraints if t==tab)
    ddl=re.sub(r'NUMBER\s*\(\d+(?:,\d+)?\)','NUMERIC',d+rest)
    con.execute(f'CREATE TABLE {tab} ({ddl})')
print('Tablas',con.execute("select count(*) from sqlite_master where type='table'").fetchone()[0])
def iso(m):
    d,mo,delta=m.groups()
    return "'"+datetime.date(2026-int(delta or 0),int(mo),int(d)).isoformat()+"'"
statements=re.findall(r'INSERT INTO .*?;',s,flags=re.I|re.S)
for st in statements:
    q=re.sub(r"'(\d{1,2})[-/](\d{1,2})[-/]?'\|\|\(TO_CHAR\(SYSDATE,'YYYY'\)(?:-(\d+))?\)",iso,st)
    q=q.replace('EXTRACT(YEAR FROM SYSDATE)','2026').replace("DATE '","'")
    try:con.execute(q)
    except Exception:
        print(q);raise
assert len(statements)==1134 and not con.execute('pragma foreign_key_check').fetchall()
print('Inserciones',len(statements))
for t,n in [('paciente',100),('medico',33),('atencion',472),('pago_atencion',472)]:
    assert con.execute('select count(*) from '+t).fetchone()[0]==n
valid="valor_a_pagar>0 and monto_pagado>0"
q="""select count(*),sum(cast(valor_a_pagar*(julianday(fecha_pago)-julianday(fecha_venc_pago))/20 as integer))
from pago_atencion where fecha_pago>fecha_venc_pago and """+valid
res=con.execute(q).fetchone()
print('Atrasos válidos y suma de multas',res)
assert res==(59,522220)
bad=[r[0] for r in con.execute("select ate_id from pago_atencion where not ("+valid+") order by ate_id")]
assert bad==[250,323,352,504,509,516]
print('Pagos con importe cero',bad)
assert con.execute('select count(*) from pago_atencion p join atencion using(ate_id) join paciente using(pac_run) join medico using(med_run) join especialidad using(esp_id)').fetchone()[0]==472
print('OK: 472 pagos con relaciones completas')

# Verifica los mismos nueve campos en todas las atenciones de la muestra documental.
import json,sys
if len(sys.argv)>1:
    registros=json.loads(Path(sys.argv[1]).read_text('utf8'))
    assert len(registros)==len({x['_id'] for x in registros})==15
    for a in registros:
        p=a['pago']
        row=con.execute('select fecha_atencion,hr_atencion,costo,fecha_venc_pago,fecha_pago,valor_a_pagar,monto_pagado,med_run,pac_run from atencion join pago_atencion using(ate_id) where ate_id=?',(a['_id'],)).fetchone()
        assert row==(a['fecha_atencion'][:10],a['hora_atencion'],a['costo'],p['fecha_venc_pago'][:10],p['fecha_pago'][:10],p['valor_a_pagar'],p['monto_pagado'],a['medico']['run'],a['paciente']['run']),a['_id']
    print('OK: 15 atenciones, 135 valores coincidentes')
con.execute("update pago_atencion set fecha_pago=null,monto_pagado=null where ate_id=100")
assert con.execute("select count(*) from pago_atencion where fecha_pago is null and monto_pagado is null").fetchone()[0]==1
print('OK: el esquema acepta un pago pendiente')
