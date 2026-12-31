"""Prueba local de la lógica con SQLite y adaptaciones de fecha. No ejecuta dbt ni GCP."""
from pathlib import Path
import csv, sqlite3, re, math, datetime, calendar
p=Path(__file__).parent
db=sqlite3.connect(':memory:')
for name,filename in [('orders','Dopplu_Simulated_Orders'),('order_link','order_link'),('visits','visits')]:
    with (p/'datos'/(filename+'.csv')).open() as file:
        rows=csv.reader(file)
        cols=next(rows)
        numbers='quantity unit_price visit_min preview_min checkout_min pay_min'.split()
        types=','.join(c+(' integer' if c in numbers else ' text') for c in cols)
        db.execute(f'create table {name} ({types})')
        db.executemany(f"insert into {name} values ({','.join('?' for c in cols)})",[[v or None for v in r] for r in rows])
def sql(path):
    s=path.read_text()
    s=re.sub(r"\{\{ (?:ref\(|source\('lab', )'([a-z_]+)'\) \}\}",r"\1",s)
    s=s.replace("dopplu_training_final.","").replace("dopplu_lab_raw.","")
    s=re.sub(r"date_trunc\((\w+), month\)",r"date(\1, 'start of month')",s,flags=re.I)
    s=s.replace('date_diff(purchase_month,cohort_month,month)=1',"purchase_month=date(cohort_month,'+1 month')")
    s=s.replace("last_day(date_add(cohort_month, interval 1 month)) <= date '2026-11-12'","date(cohort_month,'+2 months','-1 day') <= '2026-11-12'")
    return s
db.create_function("safe_divide",2,lambda a,b:a/b if b else None)
def check(statement):
    cur=db.execute(statement)
    print(' | '.join(c[0] for c in cur.description))
    rows=cur.fetchall()
    for row in rows: print(' | '.join(str(x) if x is not None else 'pendiente' for x in row))
    return rows
for source in sorted((p/'sql').glob('0[123]*sql')):
    print(source.name)
    check(sql(source))
for m in ('purchases','funnel','cohorts','ab_summary'):
    db.execute('create view '+m+' as '+sql(p/'dbt_project/models'/(m+'.sql')))
for test in sorted((p/'dbt_project/tests').glob('*.sql')):
    assert not db.execute(sql(test)).fetchall(), test
    print('OK',test.name)
for table,k in [('funnel','user_id'),('purchases','order_id')]:
    assert db.execute(f'select count(*)=count(distinct {k}) from {table}').fetchone()[0]
print('Resultados de referencia locales')
check('select * from cohorts order by 1')
a,b=check('select * from ab_summary order by 1')
check('select sum(first_revenue_usd) as first_revenue_usd from funnel')
diff=b[-1]-a[-1]
se=math.sqrt(sum(row[-1]*(1-row[-1])/row[1] for row in (a,b)))
print('B menos A en puntos porcentuales: %.2f. IC normal ilustrativo al 95%% [%.2f, %.2f]'%(100*diff,100*(diff-1.96*se),100*(diff+1.96*se)))
print('Datos artificiales con resultados fijados antes de asignar variantes. Sin evidencia comercial.')
