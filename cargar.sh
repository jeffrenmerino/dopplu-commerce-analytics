#!/usr/bin/env bash
# Ejecutar desde la carpeta Dopplu en Cloud Shell. Sin borrados ni adiciones a tablas existentes.
set -euo pipefail
: "${DOPPLU_PROJECT:?Define DOPPLU_PROJECT primero}"
echo "Proyecto: $DOPPLU_PROJECT | Región US | Nuevos datasets dopplu_lab_raw y dopplu_lab_bi"
test -f datos/visits.csv
read -rp 'Para crear ambos datasets nuevos y cargar los tres CSV, escribe CREAR: ' ok
[[ "$ok" == CREAR ]] || exit 1
bq --location=US mk --dataset "$DOPPLU_PROJECT:dopplu_lab_bi"
bq --location=US mk --dataset "$DOPPLU_PROJECT:dopplu_lab_raw"
load_table(){
 bq --location=US load --source_format=CSV --skip_leading_rows=1 "$DOPPLU_PROJECT:dopplu_lab_raw.$1" "$2" "$3"
}
load_table orders datos/Dopplu_Simulated_Orders.csv datos/Dopplu_BigQuery_Schema.json
load_table order_link datos/order_link.csv 'order_id:STRING,user_id:STRING'
load_table visits datos/visits.csv 'user_id:STRING,variant:STRING,visit_min:INTEGER,preview_min:INTEGER,checkout_min:INTEGER,pay_min:INTEGER'
echo 'Carga terminada. Verifica los recuentos antes de pasar a dbt.'
