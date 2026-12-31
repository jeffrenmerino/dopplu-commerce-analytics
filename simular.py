"""Datos educativos. No identifica compradores ni mide tráfico real."""
from pathlib import Path
import csv, random
p = Path(__file__).parent / 'datos'
with (p/'Dopplu_Simulated_Orders.csv').open() as f:
    orders = list(csv.DictReader(f))
assert len(orders)==len({x['order_id'] for x in orders})==60
assert sum(int(x['quantity'])*int(x['unit_price']) for x in orders)==7194
# Pares inventados en meses distintos. No deducimos la identidad de un comprador.
pairs = {34:18, 33:1, 7:16, 5:30, 50:59, 41:35, 40:15, 13:45, 11:43, 58:17}
# Asignar usuarios sintéticos, conservando el pedido original.
def key(n): return f'U{n:04d}'
link = []
for o in orders:
    n=int(o['order_id'][-4:])
    link.append([o['order_id'], key(pairs.get(n,n))])
buyers = sorted({u for _,u in link})
users = buyers + [key(n) for n in range(61,1011)]
assert len(users)==len(set(users))==1000 and len(buyers)==50
# Asignación aleatoria balanceada sobre resultados prefijados. No hay efecto causal incorporado.
r=random.Random(202612)
arms=list('A'*500+'B'*500)
r.shuffle(arms)
# Una fila por primera visita. Minutos desde la entrada, campos vacíos si abandona.
events=[]
nonbuyers=users[50:]
r.shuffle(nonbuyers)
preview=set(buyers+nonbuyers[:350])
checkout=set(buyers+nonbuyers[:100])
for u,arm in zip(users,arms):
    events.append([u,arm,0,r.randint(1,4) if u in preview else '',
                  r.randint(5,9) if u in checkout else '',r.randint(10,20) if u in buyers else ''])
r.shuffle(events)
for name,fields,rows in [('order_link','order_id,user_id',link),
        ('visits','user_id,variant,visit_min,preview_min,checkout_min,pay_min',events)]:
    with (p/(name+'.csv')).open('w',newline='') as f:
        out=csv.writer(f)
        out.writerow(fields.split(','))
        out.writerows(rows)
print('Listo. Se generaron order_link y visits. El CSV de Rize permanece intacto.')
