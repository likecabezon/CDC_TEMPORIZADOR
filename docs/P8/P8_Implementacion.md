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
