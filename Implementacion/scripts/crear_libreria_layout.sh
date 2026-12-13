#!/bin/bash
# Crea la librería Cadence (OpenAccess) "temporizador_layout" con el layout final
# del circuito, importando el GDSII exportado por Innovus (XStream In).
#
# Motivo: "saveDesign -cellview" falla en Innovus (IMPOAX-1258) porque el diseño
# se cargó desde LEF; el GDS sí contiene el layout completo (merge con gsclib045).
#
# Uso (desde cualquier sitio):  bash Implementacion/scripts/crear_libreria_layout.sh
set -euo pipefail

LIB=temporizador_layout
cd "$(dirname "$0")/.."            # -> Implementacion/

# Entorno de Cadence (licencias, PATH de IC23.1 / strmin)
set +u; [ "${CDS_ENV_SETUP:-}" = "HECHO" ] || source /eda/cdsenv.sh; set -u

# cds.lib con las librerías del PDK (equivalente a lo que genera /eda/gpdk045_start)
if [ ! -f cds.lib ]; then
  {
    echo "INCLUDE /eda/gpdk045_v_6_0/cds.lib"
    echo "INCLUDE /eda/gsclib045_all_v4.4/cds.lib"
    echo "INCLUDE /eda/giolib045_v3.3/cds.lib"
  } > cds.lib
fi

if [ -d "$LIB" ]; then
  echo "La librería $LIB ya existe; bórrala antes de regenerarla." >&2
  exit 1
fi

strmin -library "$LIB" \
       -strmFile temporizador.gds \
       -attachTechFileOfLib gpdk045 \
       -view layout \
       -case preserve \
       -logFile strmIn.log

echo "Librería creada: $(pwd)/$LIB  (abrir en Virtuoso: $LIB / contador / layout)"
