# Laboratorio 8: Implementación del temporizador de cuenta atrás

**Laboratorio de Diseño CMOS Digital - Máster Multinacional en Microelectrónica**

Luis López - Diciembre de 2026

## 1. Layout del circuito implementado

El layout final se encuentra en la librería de Cadence **`temporizador_layout`** (celda `contador`, vista `layout`), definida en `Implementacion/cds.lib`. Abrimos la librería con Virtuoso Layout XL y generamos la siguiente imagen con *Export Image*.

![Layout exportado desde Virtuoso Layout XL](../img/layout_virtuoso.png)

*Figura 1. Celda `temporizador_layout / contador / layout`, imagen generada con Export Image desde Virtuoso Layout XL.*

Fuente: `Implementacion/strmIn.log` (creación de la librería).

```
Summary of Objects Translated:
	Instances:                              400
	StandardVias:                           2784
	Polygons:                               488
	Paths:                                  1795
	Rectangles:                             2993
	Text:                                   658
	Cells:                                  54
INFO (XSTRM-234): Translation completed. '0' error(s) and '2' warning(s) found.
```

## 2. Componentes y área

| | Síntesis (Genus) | Implementación (Innovus) |
|---|---:|---:|
| Registros (secuenciales) | 21 | 21 |
| Combinacionales | 155 | 166 |
| **Total celdas lógicas** | **176** | **187** |
| Celdas físicas (fillers + end-caps) | - | 213 (179 + 34) |
| Instancias totales en el layout | - | 400 |
| Área de celdas lógicas | 370.04 µm² | 386.46 µm² |
| Área del core | - | 32.00 × 29.07 = 930.2 µm² |
| Área del dado | - | 37.20 × 34.39 = 1279.3 µm² |
| Densidad de ocupación | - | 42.6 % (100 % con fillers) |

Las 11 celdas combinacionales adicionales son 5 `BUFX2` y 6 `INVXL` (instancias `FE_OFC*`). La optimización de Innovus las insertó para corregir el fan-out y la carga de las salidas `hex0`/`hex1`.

| Dato | Fichero |
|---|---|
| Celdas y área tras la síntesis | `Sintesis/reports/report_qor.rpt` |
| Celdas tras la implementación | `Implementacion/contador_final.v` y `Implementacion/contador.def` (sección `COMPONENTS`) |
| Área de celdas tras la implementación | Suma de las áreas (`SIZE`) de `gsclib045_macro.lef` para cada celda de `contador_final.v` |
| Core y dado | `Implementacion/innovus.log` y `Implementacion/contador.def` (`DIEAREA`) |
| Densidad | `Implementacion/timingReports/contador_postRoute.summary.gz` |

`Sintesis/reports/report_qor.rpt`:

```
Instance Count
--------------
Leaf Instance Count             176
Sequential Instance Count        21
Combinational Instance Count    155

Area
----
Cell Area                          370.044
Total Area (Cell+Physical+Net)     370.044
```

`Implementacion/contador.def` e `Implementacion/innovus.log`:

```
DIEAREA ( 0 0 ) ( 74400 68780 ) ;          # unidades DEF: 2000/um -> 37.20 x 34.39 um
COMPONENTS 400 ;
Adjusting core size to PlacementGrid : width :32 height : 29.07
```

Conteo de instancias en `contador.def` (celdas físicas):

```
     34 ENDCAP DECAP2
     48 FILLER FILL1      51 FILLER FILL2     25 FILLER FILL4     19 FILLER FILL8
     16 FILLER FILL16     13 FILLER FILL32     7 FILLER FILL64
     11 FE_OFC* (5 BUFX2 + 6 INVXL)   <- añadidas por la optimización de Innovus
```

## 3. Consumo

| Consumo | Síntesis | Implementación |
|---|---:|---:|
| Pérdidas (leakage) | 7.60 nW | 8.47 nW |
| Interno | 22.30 µW | 21.93 µW |
| Conmutación | 4.29 µW | 6.07 µW |
| **Total** | **26.59 µW** | **28.01 µW** |

*Esquina slow, 0.9 V. En Innovus se usó una actividad de entrada por defecto de 0.2.*

La potencia de conmutación crece un 41 % tras la implementación por dos motivos: las capacidades reales de las pistas extraídas tras el rutado y los buffers añadidos.

| Dato | Fichero |
|---|---|
| Consumo tras la síntesis | `Sintesis/reports/report_power.rpt` |
| Consumo tras la implementación | `Implementacion/innovus.log` (salida de `report_power`); el detalle por celda está en `Implementacion/run_power/contador.rpt` |

`Sintesis/reports/report_power.rpt` (unidades: W):

```
    Category         Leakage     Internal    Switching        Total    Row%
    register     2.89107e-09  1.58912e-05  9.43489e-07  1.68376e-05  63.31%
       logic     4.70941e-09  6.40907e-06  2.49289e-06  8.90667e-06  33.49%
       clock     0.00000e+00  0.00000e+00  8.50500e-07  8.50500e-07   3.20%
    Subtotal     7.60048e-09  2.23003e-05  4.28688e-06  2.65948e-05 100.00%
```

`Implementacion/innovus.log`, `report_power` (unidades: mW):

```
Total Power
-----------------------------------------------------------------------------------------
Total Internal Power:        0.02193349 	   78.3105%
Total Switching Power:       0.00606642 	   21.6593%
Total Leakage Power:         0.00000847 	    0.0302%
Total Power:                 0.02800838
```

## 4. Tiempos (T = 4 ns)

| | Simulación | Síntesis | Implementación |
|---|---:|---:|---:|
| Retraso de la salida respecto al reloj (clk -> `led[1]`) | 0.63 ns (1) | 0.778 ns | 0.894 ns |
| Retraso del camino crítico (reg -> reg) | - | 1.939 ns | 2.355 ns |
| Slack de reloj (setup, WNS) | - | 1.978 ns | 1.505 ns |
| Frecuencia máxima, 1 / (T - slack) | - | 494.6 MHz | 400.8 MHz |
| Frecuencia máxima, 1 / t_camino (criterio de la P7) | - | 515.7 MHz | 424.6 MHz |

*(1) Retardo de propagación medido en la simulación post-síntesis con SDF (P7).*

El camino crítico es el mismo en síntesis y en implementación: `contclk_reg[0]/CK` -> `cuenta_reg[7]/D`. Tras el rutado, su retardo aumenta unos 416 ps. La salida más lenta respecto al reloj es `led[1]`. El SDC solo restringe `led` con output delay; las salidas `hex0`/`hex1` no tienen restricción.

| Dato | Fichero |
|---|---|
| Camino crítico y slack tras la síntesis | `Sintesis/reports/report_timing.rpt` |
| Retraso de salida tras la síntesis | `Sintesis/reports/report_timing_salidas.rpt` (`report_timing -to [get_ports led*]` en Genus sobre la netlist sintetizada) |
| Camino crítico y slack tras la implementación | `Implementacion/timingReports/contador_postRoute_reg2reg.tarpt.gz` |
| Retraso de salida tras la implementación | `Implementacion/timingReports/contador_postRoute_default.tarpt.gz` |
| Retraso en la simulación | Memoria de la P7 (`P7.pdf`) |

`Sintesis/reports/report_timing.rpt`:

```
Path 1: MET (1978 ps) Setup Check with Pin cuenta_reg[7]/CK->D
     Startpoint: (R) contclk_reg[0]/CK
       Endpoint: (F) cuenta_reg[7]/D
             Setup:-      73
       Uncertainty:-      10
     Required Time:=    3917
         Data Path:-    1939
             Slack:=    1978
```

`Sintesis/reports/report_timing_salidas.rpt`:

```
Path 1: MET (2222 ps) Late External Delay Assertion at pin led[1]
     Startpoint: (R) cuenta_reg[2]/CK
       Endpoint: (R) led[1]
      Output Delay:-    1000
     Required Time:=    3000
         Data Path:-     778
             Slack:=    2222
```

`Implementacion/timingReports/contador_postRoute_reg2reg.tarpt.gz`:

```
Path 1: MET (1.505 ns) Setup Check with Pin cuenta_reg[7]/CK->D
         Startpoint: (R) contclk_reg[0]/CK
           Endpoint: (F) cuenta_reg[7]/D
              Setup:-    0.130
        Uncertainty:-    0.010
      Required Time:=    3.860
          Data Path:+    2.355
              Slack:=    1.505
```

`Implementacion/timingReports/contador_postRoute_default.tarpt.gz`:

```
Path 1: MET (2.106 ns) Late Output Delay Assertion
         Startpoint: (R) cuenta_reg[2]/CK
           Endpoint: (R) led[1]
       Output Delay:-    1.000
      Required Time:=    3.000
          Data Path:+    0.894
              Slack:=    2.106
```

## 5. Caída de tensión (IR drop)

- **Caída máxima: 21.1 µV en Metal1**, es decir, un 0.0023 % de 0.9 V.
- **Ubicación aproximada:** en los raíles de alimentación de Metal1 del **lado izquierdo del core, a media altura** (x ~ 3-11 µm, y ~ 10-27 µm). Es la zona más alejada de las dos fuentes VDD, situadas en Metal10 en (27.7, 1.7) µm y (17.5, 32.6) µm.
- Corriente estática total: 31.1 µA. No hay violaciones del umbral de 0.81 V.

| Dato | Fichero |
|---|---|
| Caída máxima por capa | `Implementacion/run_power/VDD_25C_avg_3/Reports/VDD/VDD.layerbased_ir.rpt` e `innovus.log` (`report_rail`) |
| Resumen y violaciones | `Implementacion/run_power/VDD_25C_avg_3/Reports/VDD/VDD.main.rpt` |
| Ubicación | `Implementacion/run_power/VDD_25C_avg_3/Reports/VDD/ir_linear.gif` (Figura 2) |
| Fuentes de VDD | `Implementacion/temporizador.pp` |

`VDD.layerbased_ir.rpt`:

```
Layer                | IR drop (volt) | IR drop range (volt) | Elements
---------------------|----------------|----------------------|---------
METAL_11             | 4.65e-06       | 0.9      -> 0.9      | 18
METAL_10             | 5.78e-06       | 0.9      -> 0.9      | 99
METAL_5              | 1.17e-05       | 0.9      -> 0.9      | 81
METAL_2              | 1.82e-05       | 0.9      -> 0.9      | 81
METAL_1              | 2.11e-05       | 0.9      -> 0.9      | 628
```

`VDD.main.rpt` y `temporizador.pp`:

```
Power Net: VDD
Voltage: 0.900
Threshold: 0.810
...
Total Static Current Loaded: -3.1141755243879743e-05A
Number of Violations: 0

*vsrc_name   x   y   layer_name
VDDvsrc1 27.735 1.740 Metal10
VDDvsrc2 17.495 32.615 Metal10
```

![IR drop](../img/ir_linear.png)

*Figura 2. Mapa de caída IR (`ir_linear.gif`). Las zonas rojas corresponden a la mayor caída.*

## 6. Violaciones

| Verificación | Violaciones | Detalle |
|---|:---:|---|
| Setup | 0 | WNS = 1.505 ns, TNS = 0, 48 caminos |
| Hold | 0 | WNS = 0.055 ns, TNS = 0, 25 caminos |
| DRC | 0 | "No DRC violations were found" |
| Conectividad | 0 | "Found no problems or warnings" |
| DRV (max_cap / max_tran / max_fanout) | 0 | - |

| Dato | Fichero |
|---|---|
| Setup y DRV | `Implementacion/timingReports/contador_postRoute.summary.gz` |
| Hold | `Implementacion/timingReports/contador_postRoute_hold.summary.gz` |
| DRC | `Implementacion/contador.drc.rpt` |
| Conectividad | `Implementacion/contador.conn.rpt` |

`contador_postRoute.summary.gz` (`time_design -post_route`):

```
|     Setup mode     |   all   | reg2reg | default |
|           WNS (ns):|  1.505  |  1.505  |  2.106  |
|           TNS (ns):|  0.000  |  0.000  |  0.000  |
|    Violating Paths:|    0    |    0    |    0    |
|          All Paths:|   48    |   25    |   26    |

|   max_cap      |      0 (0)       |   0.000    |      0 (0)       |
|   max_tran     |      0 (0)       |   0.000    |      0 (0)       |
|   max_fanout   |      0 (0)       |     0      |      0 (0)       |
Density: 42.609%
```

`contador_postRoute_hold.summary.gz` (`time_design -post_route -hold`):

```
|     Hold mode      |   all   | reg2reg | default |
|           WNS (ns):|  0.055  |  0.055  |  0.000  |
|           TNS (ns):|  0.000  |  0.000  |  0.000  |
|    Violating Paths:|    0    |    0    |    0    |
```

`contador.drc.rpt` y `contador.conn.rpt`:

```
No DRC violations were found

Begin Summary
    Found no problems or warnings.
End Summary
```

## 7. Implementación con herramientas open source (sky130)

Repetimos la implementación del mismo RTL (`DESCRIPCION/Contador.v`) con un flujo completamente abierto: **LibreLane 3.0.19** sobre el PDK **SkyWater sky130A** (130 nm) y la librería de celdas `sky130_fd_sc_hd`. El flujo completo se lanza con `make` desde `Sky130_LibreLane/`.

| Etapa | Cadence (gpdk045) | Open source (sky130) |
|---|---|---|
| Síntesis | Genus | Yosys 0.62 + ABC |
| Floorplan, colocación, CTS y rutado | Innovus | OpenROAD |
| Extracción RC y tiempos | Innovus | OpenROAD (OpenRCX y OpenSTA) |
| Caída IR | Voltus | OpenROAD (PDNSim) |
| GDSII | Innovus | Magic 8.3.623 y KLayout 0.30.7 |
| DRC | Innovus | Magic y KLayout |
| LVS | - | Netgen 1.5.316 |

Las restricciones se adaptaron al nodo de 130 nm (`Sky130_LibreLane/constraints/contador.sdc`): periodo de 20 ns (50 MHz), incertidumbre de reloj de 0.25 ns y 4 ns de retardo de entrada y de salida. A diferencia del flujo de Cadence, aquí también están restringidas las salidas `hex0`/`hex1`.

En el RTL solo hubo que declarar explícitamente `reset`, `prog` y `start_stop`, porque LibreLane usa `` `default_nettype none ``. No se ha hecho simulación a nivel de puertas de la netlist de sky130.

Los ficheros citados en este apartado están en `Sky130_LibreLane/resultados/`, copiados de la ejecución `RUN_2026-12-20_19-07-36`.

### 7.1. Layout

![Layout en sky130](../img/layout_sky130.png)

*Figura 3. Layout final de `contador` en sky130, imagen generada por LibreLane con KLayout.*

La vista 2.5D (`make 3d`) extruye cada capa con las alturas y grosores que define el PDK en `sky130A.tech`, sin exagerar la escala vertical.

![Vista 2.5D del chip](../img/sky130_3d_chip.png)

*Figura 4. Vista 2.5D del chip completo: malla de alimentación en met4 (amarillo) y met5 (naranja) sobre los raíles de met1 (azul).*

![Vista 2.5D de las celdas](../img/sky130_3d_celdas.png)

*Figura 5. Detalle de unas celdas (`make 3d ZONA="50 50 56 56"`): difusión, puertas de poly (rojo), contactos, li1 (morado) y met1 (azul).*

### 7.2. Componentes y área

| | Síntesis (Yosys) | Implementación (OpenROAD) |
|---|---:|---:|
| Registros (secuenciales) | 24 | 24 |
| Combinacionales, buffers e inversores | 157 | 191 |
| **Total celdas lógicas** | **181** | **215** |
| Celdas físicas (decap + fill + tap) | - | 2373 (2012 + 209 + 152) |
| Instancias totales en el layout | - | 2588 |
| Área de celdas lógicas | 2137.05 µm² | 2521.17 µm² |
| Área del core | - | 108.56 × 97.92 = 10630.2 µm² |
| Área del dado | - | 120 × 120 = 14400 µm² |
| Densidad de ocupación | - | 25.5 % (23.7 % sin las celdas tap) |

- **Registros:** hay 24 en lugar de los 21 de Genus porque Yosys recodifica la máquina de 6 estados en *one-hot* (6 biestables en lugar de 3).
- **Celdas añadidas:** las 34 celdas adicionales son 19 buffers de entrada/salida, 11 celdas de retardo para corregir el hold y 4 buffers del árbol de reloj.
- **Área del dado:** se fijó a mano en `config.json`, con holgura; la densidad baja no es una limitación del flujo.

| Dato | Fichero |
|---|---|
| Celdas y área tras la síntesis | `sintesis_stat.rpt` |
| Celdas, áreas y densidad tras la implementación | `metrics.csv` |
| Netlist y dado | `contador_final.v` y `contador.def` |

`sintesis_stat.rpt`:

```
      181  2137.05 cells
       22  578.054   sky130_fd_sc_hd__dfrtp_2
        2    52.55   sky130_fd_sc_hd__dfstp_2
   Chip area for module '\contador': 2137.049600
     of which used for sequential elements: 630.604800 (29.51%)
```

`metrics.csv`:

```
design__instance__count,2588
design__instance__count__stdcell,367                      # 215 lógicas + 152 tap
design__instance__area__stdcell,2711.35                   # 2521.17 + 190.18 (tap)
design__instance__count__class:sequential_cell,24
design__instance__count__class:timing_repair_buffer,30
design__instance__count__class:clock_buffer,4
design__instance__count__class:fill_cell,2221
design__core__area,10630.2
design__die__area,14400
design__instance__utilization,0.255061
```

### 7.3. Consumo

| Consumo | Síntesis | Implementación |
|---|---:|---:|
| Pérdidas (leakage) | 0.94 nW | 7.63 nW |
| Interno | 126.23 µW | 169.72 µW |
| Conmutación | 56.88 µW | 90.65 µW |
| **Total** | **183.11 µW** | **260.38 µW** |

*Esquina típica `nom_tt_025C_1v80` (1.8 V, 25 °C) a 50 MHz, con la actividad por defecto de OpenSTA.*

El consumo total crece un 42 % tras la implementación. El árbol de reloj, que en síntesis es ideal, explica 47.3 µW de los 77.3 µW de aumento; el resto se debe a los buffers añadidos y a las capacidades reales de las pistas. Entre las nueve esquinas, el consumo va de 206.6 µW (`min_ss_100C_1v60`) a 304.1 µW (`max_ff_n40C_1v95`).

| Dato | Fichero |
|---|---|
| Consumo tras la síntesis | `sintesis_power_nom_tt.rpt` |
| Consumo tras la implementación | `power_nom_tt.rpt` |

`power_nom_tt.rpt` (unidades: W):

```
Group                    Internal    Switching      Leakage        Total
Sequential           6.234009e-05 1.546155e-05 2.709148e-10 7.780191e-05  29.9%
Combinational        7.683970e-05 5.842581e-05 7.909671e-10 1.352663e-04  51.9%
Clock                3.054087e-05 1.676636e-05 6.563177e-09 4.731380e-05  18.2%
Total                1.697207e-04 9.065372e-05 7.625057e-09 2.603820e-04 100.0%
```

### 7.4. Tiempos (T = 20 ns)

| | Síntesis, lenta | Implementación, lenta | Síntesis, típica | Implementación, típica |
|---|---:|---:|---:|---:|
| Retraso de la salida (clk -> `led[1]`) | 2.660 ns | 3.538 ns | 1.289 ns | 1.742 ns |
| Retraso del camino crítico (reg -> reg) | 5.628 ns | 5.895 ns | 2.554 ns | 2.678 ns |
| Slack de setup (reg -> reg) | 13.989 ns | 13.704 ns | 17.111 ns | 16.966 ns |
| Frecuencia máxima, 1 / (T - slack) | 166.4 MHz | 158.8 MHz | 346.2 MHz | 329.6 MHz |
| Frecuencia máxima, 1 / t_camino (criterio de la P7) | 177.7 MHz | 169.6 MHz | 391.6 MHz | 373.4 MHz |

*Esquina lenta: ss, 100 °C, 1.6 V (interconexión `nom` en síntesis y `max` en implementación). Esquina típica: tt, 25 °C, 1.8 V (`nom`). Los retardos se miden desde el pin de reloj del registro de origen.*

En la esquina lenta, el camino crítico entre registros va de `contclk[3]` a `contclk[0]` (`_308_/CLK` -> `_305_/D`), dentro del prescaler, y es el mismo en síntesis y en implementación. El rutado aumenta su retardo en 267 ps.

El peor slack global es de **11.535 ns**, en la salida `hex1[3]`, y ya descuenta los 4 ns de retardo de salida del SDC. Las frecuencias máximas son una extrapolación del slack: el diseño solo se ha implementado con T = 20 ns.

| Dato | Fichero |
|---|---|
| Resumen de las nueve esquinas | `timing/summary.rpt` |
| Caminos tras la síntesis | `timing/sintesis_nom_ss_100C_1v60_setup.rpt.gz` y `timing/sintesis_nom_tt_025C_1v80_setup.rpt.gz` |
| Caminos tras la implementación | `timing/max_ss_100C_1v60_setup.rpt.gz` y `timing/nom_tt_025C_1v80_setup.rpt.gz` |

`timing/max_ss_100C_1v60_setup.rpt.gz` (camino crítico reg -> reg, abreviado):

```
Startpoint: _308_ (rising edge-triggered flip-flop clocked by clk)
Endpoint: _305_ (rising edge-triggered flip-flop clocked by clk)
    0.443575 ^ _308_/CLK (sky130_fd_sc_hd__dfrtp_2)
    6.338692 v _305_/D (sky130_fd_sc_hd__dfstp_2)
   -0.250000   clock uncertainty
   -0.148254   library setup time
   20.042282   data required time
   -6.338692   data arrival time
   13.703588   slack (MET)
```

### 7.5. Caída de tensión (IR drop)

- **Caída máxima en VPWR: 60.6 µV**, es decir, un 0.0034 % de 1.8 V. En VGND la subida máxima es de 52.3 µV.
- **Ubicación:** en la fila de celdas con x ~ 50-56 µm, y ~ 79 µm, en el centro horizontal del core y dentro de la zona con más lógica. Ahí está también el buffer raíz del reloj (`clkbuf_0_clk`).
- El análisis no define la posición de las fuentes (`VSRC_LOC_FILES`), y LibreLane avisa de que por eso el resultado puede ser impreciso.

| Dato | Fichero |
|---|---|
| Caída máxima y media | `irdrop.rpt` |
| Ubicación | `irdrop_VPWR.csv.gz` |

`irdrop.rpt`:

```
Net              : VPWR
Corner           : nom_tt_025C_1v80
Total power      : 2.60e-04 W
Supply voltage   : 1.80e+00 V
Average IR drop  : 5.24e-06 V
Worstcase IR drop: 6.06e-05 V
```

### 7.6. Violaciones

| Verificación | Violaciones | Detalle |
|---|:---:|---|
| Setup | 0 | Peor slack = 11.535 ns (`max_ss_100C_1v60`), TNS = 0 |
| Hold | 0 | Peor slack = 0.105 ns (`min_ff_n40C_1v95`), TNS = 0 |
| DRC (Magic y KLayout) | 0 | Los dos informes dan 0 errores |
| LVS (Netgen) | 0 | "Circuits match uniquely" |
| XOR entre los GDSII de Magic y KLayout | 0 | Sin diferencias |
| Antenas | 0 | - |
| DRV (max_cap / max_slew / max_fanout) | 0 | - |

El lint de Verilator no da errores, pero sí 447 avisos: 446 son `TIMESCALEMOD` (módulos sin `timescale`) y el otro indica que la señal `prescaler` del RTL se declara y no se usa.

| Dato | Fichero |
|---|---|
| Setup, hold y DRV | `timing/summary.rpt` |
| DRC | `drc.magic.rpt` y `drc.klayout.json` |
| LVS | `lvs.netgen.rpt.gz` |
| XOR, antenas y lint | `metrics.csv` |
| Resumen de fabricabilidad | `manufacturability.rpt` |

`manufacturability.rpt` y `lvs.netgen.rpt.gz`:

```
* Antenna   Passed
* LVS       Passed
* DRC       Passed

Final result: Circuits match uniquely.
```

### 7.7. Comparación con el flujo de Cadence

| Tras la implementación | Cadence, gpdk045 | Open source, sky130 |
|---|---:|---:|
| Nodo y tensión del análisis de potencia | 45 nm, 0.9 V | 130 nm, 1.8 V |
| Frecuencia objetivo | 250 MHz | 50 MHz |
| Celdas lógicas (registros) | 187 (21) | 215 (24) |
| Área de celdas lógicas | 386.5 µm² | 2521.2 µm² |
| Área del dado | 1279 µm² | 14400 µm² |
| Camino crítico (reg -> reg), esquina lenta | 2.355 ns | 5.895 ns |
| Frecuencia máxima, 1 / (T - slack), esquina lenta | 400.8 MHz | 158.8 MHz |
| Consumo total | 28.0 µW (slow) | 260.4 µW (tt) |
| Energía por ciclo (consumo / frecuencia) | 0.11 pJ | 5.21 pJ |
| Caída IR máxima | 21.1 µV | 60.6 µV |
| Violaciones de setup / hold / DRC | 0 / 0 / 0 | 0 / 0 / 0 |

La comparación mezcla tecnología y herramientas, así que no mide la calidad de un flujo frente al otro. El área de celdas es 6.5 veces mayor y el camino crítico 2.5 veces más lento, un resultado coherente con el salto de 45 a 130 nm. El consumo tampoco es directamente comparable, porque cambian la esquina, la tensión, la frecuencia y la actividad supuesta.

Ambos flujos cierran sin violaciones. El flujo abierto permite además publicar todos los resultados, ya que ni el PDK ni las celdas son propietarios.
