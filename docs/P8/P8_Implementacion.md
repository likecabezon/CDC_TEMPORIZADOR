# Laboratorio 8: Implementación del temporizador de cuenta atrás

**Laboratorio de Diseño CMOS Digital - Máster Multinacional en Microelectrónica**

Luis López - Diciembre de 2026

## 1. Flujo de implementación

Se parte de la netlist obtenida en la síntesis con Genus (`Sintesis/outputs/contador_netlist.v`) y de las restricciones `contador_sintesis.sdc` (reloj de 4 ns, 250 MHz). La implementación se hizo con **Innovus 22.33** sobre la biblioteca de celdas estándar **gsclib045** (tecnología gpdk045, 0.9 V). El entorno se cargó con `source /eda/cdsenv.sh`.

1. Carga de la vista MMMC (`contador.view`): esquina *slow_vdd1v0* para setup y esquina *fast_vdd1v0* para hold, con extracción QRC de gpdk045.
2. Floorplan y colocación de los pines IO (`temporizador_pins.io`).
3. Red de alimentación: anillos VDD/VSS en Metal10/Metal11, stripes en Metal1 y Metal10, y `route_special` hasta los pines de las celdas.
4. End-caps (`DECAP2`), `place_opt_design`, síntesis del árbol de reloj (`ccopt_design`) y rutado (`route_design -global_detail`).
5. Celdas de relleno, extracción RC (SPEF), análisis de tiempos post-route (setup y hold), y verificaciones de DRC y de conectividad.
6. Análisis de potencia y de caída IR estática con Voltus (`era_static`).
7. Exportación de `contador_final.v`, `contador.def`, `contador.spef` y `temporizador.gds` (fusionado con `gsclib045.gds`).

## 2. Librería de Cadence con el layout

En la primera sesión se intentó guardar el diseño directamente en OpenAccess con `saveDesign -cellview {temporizador_oa contador layout}`. Innovus devolvió el error **IMPOAX-1258** (*"OpenAccess (OA) based databases cannot be created from LEF based libraries"*). El diseño se había cargado a partir de ficheros LEF, así que no se podía escribir una vista OA, y el cellview `temporizador_oa/contador/layout` quedó vacío (0 bytes).

Para crear la librería se importó el GDSII final con **XStream In**. La nueva librería **`temporizador_layout`** se asoció a la tecnología `gpdk045`:

```
source /eda/cdsenv.sh
cd Implementacion        # cds.lib incluye gpdk045, gsclib045 y giolib045
strmin -library temporizador_layout -strmFile temporizador.gds \
       -attachTechFileOfLib gpdk045 -view layout -logFile strmIn.log
```

La traducción terminó con **0 errores**. Se generaron 54 cellviews: la celda superior `contador/layout` y las 53 celdas estándar que usa el diseño. En total hay 400 instancias, 2784 vías, 1795 paths y 2993 rectángulos. El único aviso relevante es que se descarta la capa 235:0 (`DIEAREA`), que solo es el contorno del dado. La librería queda definida en `Implementacion/cds.lib` y se puede abrir con Virtuoso (Library Manager -> `temporizador_layout` -> `contador` -> `layout`).

![Layout final](../img/layout.png)

*Figura 1. Layout final de la celda `contador` (todas las capas del GDSII).*

## 3. Componentes y área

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

Las 11 celdas combinacionales adicionales son 5 `BUFX2` y 6 `INVXL` (instancias `FE_OFC*`). La optimización de Innovus las insertó para corregir el fan-out y la carga de las salidas `hex0`/`hex1`, y además redimensionó algunas puertas. Por eso el área lógica crece un 4.4 %.

## 4. Consumo

| Consumo | Síntesis | Implementación |
|---|---:|---:|
| Pérdidas (leakage) | 7.60 nW | 8.47 nW |
| Interno | 22.30 µW | 21.93 µW |
| Conmutación | 4.29 µW | 6.07 µW |
| **Total** | **26.59 µW** | **28.01 µW** |

*Esquina slow, 0.9 V. En Innovus se usó una actividad de entrada por defecto de 0.2.*

La potencia de conmutación crece un 41 % tras la implementación por dos motivos: las capacidades reales de las pistas extraídas tras el rutado y los buffers añadidos. La potencia interna sigue siendo la componente dominante, alrededor del 78 %, y la mayor parte procede de los 21 flip-flops.

## 5. Tiempos (T = 4 ns)

| | Simulación | Síntesis | Implementación |
|---|---:|---:|---:|
| Retraso de la salida respecto al reloj (clk -> `led[1]`) | 0.63 ns (1) | 0.778 ns | 0.894 ns |
| Retraso del camino crítico (reg -> reg) | - | 1.939 ns | 2.355 ns |
| Slack de reloj (setup, WNS) | - | 1.978 ns | 1.505 ns |
| Slack de hold | - | - | 0.055 ns |
| Frecuencia máxima, 1 / (T - slack) | - | 494.6 MHz | 400.8 MHz |
| Frecuencia máxima, 1 / t_camino (criterio de la P7) | - | 515.7 MHz | 424.6 MHz |

*(1) Retardo de propagación medido en la simulación post-síntesis con SDF (P7).*

El camino crítico es el mismo en síntesis y en implementación: `contclk_reg[0]/CK` -> `cuenta_reg[7]/D`. Tras el rutado, su retardo aumenta unos 416 ps por las capacidades y resistencias de las pistas. Aun así sobra margen para el reloj de 250 MHz. La salida más lenta respecto al reloj es `led[1]`, la indicación de `cuenta == 0`. El SDC solo restringe `led` con output delay; las salidas `hex0`/`hex1` no tienen restricción.

## 6. Caída de tensión (IR drop)

El análisis estático de Voltus sobre la red VDD, con dos fuentes en Metal10 en (27.7, 1.7) µm y (17.5, 32.6) µm, dio estos resultados:

- **Caída máxima: 21.1 µV en Metal1**, es decir, un 0.0023 % de 0.9 V. Por capas: Metal2 18.2 µV, Metal3 15.9 µV, ..., Metal11 4.6 µV.
- **Ubicación aproximada:** en los raíles de alimentación de Metal1 del **lado izquierdo del core, a media altura** (x ~ 3-11 µm, y ~ 10-27 µm). Es la zona más alejada de las dos fuentes VDD y la de mayor densidad de celdas.
- Corriente estática total: 31.1 µA. No hay violaciones del umbral de 0.81 V ni de densidad de corriente (EM).

![IR drop](../img/ir_linear.png)

*Figura 2. Mapa de caída IR (Voltus). Las zonas rojas corresponden a la mayor caída.*

## 7. Violaciones

| Verificación | Violaciones | Detalle |
|---|:---:|---|
| Setup (`time_design -post_route`) | 0 | WNS = 1.505 ns, TNS = 0, 48 caminos |
| Hold (`time_design -post_route -hold`) | 0 | WNS = 0.055 ns, TNS = 0, 25 caminos |
| DRC (`check_drc`) | 0 | "No DRC violations were found" |
| Conectividad (`check_connectivity`) | 0 | "Found no problems or warnings" |
| DRV (max_cap / max_tran / max_fanout) | 0 | - |

## 8. Conclusiones

El temporizador se implementó sin violaciones de setup, hold ni DRC, con una frecuencia máxima de unos 400 MHz tras el rutado, frente a los 250 MHz pedidos. Respecto a la síntesis, la implementación aumenta un 4.4 % el área lógica, un 5.3 % el consumo total y unos 416 ps el camino crítico, por los parásitos de rutado y la optimización física. La caída IR es despreciable a esta escala. El layout final queda en la librería OA `temporizador_layout`.
