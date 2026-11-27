# Proyecto III: Máquina expendedora digital en FPGA

**Escuela de Ingeniería Electrónica — Instituto Tecnológico de Costa Rica**  
**EL-3307 Diseño Lógico | II Semestre de 2026**  
**Proyecto Corto 3**  
**Integrantes:** Luis Gabriel, Óscar y Nathan  
**Fecha límite según el enunciado:** 4 de diciembre de 2026.

> **Estado de este documento:** avance de desarrollo. Se documentan los resultados comprobados del subsistema de salidas de Nathan. La integración de la máquina completa, la colocación y ruteo, las pruebas temporizadas y las pruebas físicas aún no se reportan como completadas.

## 1. Abreviaturas y definiciones

| Término | Significado |
|---|---|
| **FPGA** | *Field-Programmable Gate Array*: dispositivo reconfigurable para implementar circuitos digitales. |
| **HDL** | *Hardware Description Language*: lenguaje de descripción de hardware. |
| **RTL** | *Register-Transfer Level*: descripción de lógica combinacional y registros. |
| **FSM** | *Finite-State Machine*: máquina de estados finitos. |
| **BCD** | *Binary-Coded Decimal*: codificación decimal mediante grupos de cuatro bits. |
| **ROM** | *Read-Only Memory*: memoria de consulta, utilizada para la conversión binario-BCD. |
| **GPIO** | *General-Purpose Input/Output*: terminal configurable de entrada o salida. |
| **LUT** | *Look-Up Table*: recurso lógico de la FPGA. |
| **PnR** | *Place and Route*: colocación y ruteo. |
| **VCD** | *Value Change Dump*: registro de cambios de señales para su visualización en GTKWave. |
| **Testbench** | Banco de pruebas que genera estímulos y comprueba el comportamiento de módulos. |
| **Antirrebote** | Filtrado de cambios mecánicos rápidos de pulsadores. |
| **Multiplexación** | Activación secuencial de varios dígitos que comparten las líneas de segmentos. |

## 2. Introducción

Este proyecto plantea la implementación de una **máquina expendedora digital** en la FPGA **Tang Nano 9K**, descrita en **SystemVerilog** y sincronizada con el reloj integrado de **27 MHz**. La máquina permite seleccionar uno de tres productos —**A (₡150), B (₡275) y C (₡400)**—, introducir una cantidad de monedas de **₡100** y controlar la entrega del producto, la devolución de dinero y el estado del inventario.

El diseño se divide en el acondicionamiento de entradas, el control de estados y la ruta de datos, y el subsistema de salidas. Este último reutiliza módulos del Proyecto Corto 2 para convertir valores binarios a BCD, multiplexar un display de cuatro dígitos y añadir indicadores LED.

## 3. Objetivos

### 3.1. Objetivo general

Desarrollar y verificar una máquina expendedora sincrónica basada en FPGA que gestione selección de producto, crédito, entrega, devolución e indicadores de disponibilidad.

### 3.2. Objetivos específicos

- Sincronizar y acondicionar las entradas externas de switches y pulsadores.
- Implementar el control de estados, el crédito, los cálculos y el inventario de productos.
- Reutilizar la conversión binario-BCD y la multiplexación de cuatro dígitos del Proyecto Corto 2.
- Mostrar el producto seleccionado, el crédito ingresado y el resultado de una transacción mediante distintos modos de visualización.
- Indicar entrega, agotamiento y devolución mediante siete LEDs externos.
- Verificar mediante testbenches RTL, síntesis y, posteriormente, las etapas de implementación y comprobación física.

## 4. Desarrollo

### 4.1. Requerimientos y alcance

| Elemento | Descripción | Estado |
|---|---|---|
| Plataforma | Tang Nano 9K, reloj de 27 MHz | Definida |
| Productos | A = ₡150; B = ₡275; C = ₡400 | Definidos para el control |
| Entrada monetaria | Monedas de ₡100 | Interfaz propuesta |
| Selección | `PROD_SEL[1:0]` | Interfaz propuesta |
| Cantidad de monedas | `IN_COINS[2:0]` | Interfaz propuesta; representa 0–7 monedas |
| Control | `START`, `RESTART` y reset global | Integración pendiente |
| Visualización | Display de cuatro dígitos de siete segmentos | Pruebas RTL aprobadas |
| Indicadores | Tres LEDs de entrega, tres de agotamiento y uno de devolución | Pruebas RTL aprobadas |
| Síntesis del subsistema de salidas | Yosys / `synth_gowin` | Completada, 0 problemas estructurales |
| PnR y pruebas físicas | Implementación final en placa | Pendientes |

### 4.2. Organización y responsabilidades

| Integrante | Responsabilidad principal |
|---|---|
| **Luis Gabriel** | Entradas externas, sincronización y antirrebote. |
| **Óscar** | FSM, crédito, cálculos, inventario e integración de control. |
| **Nathan** | Conversión BCD, display, multiplexación, LEDs, simulación y síntesis del subsistema de salidas. |
| **Equipo** | Integración total, validación de pines, pruebas físicas y documentación final. |

### 4.3. Estructura de archivos de trabajo

El proyecto se organiza en directorios separados para los módulos de diseño, los archivos de simulación, las restricciones de pines y los archivos generados durante la implementación.

La estructura de trabajo utilizada para la integración de la máquina expendedora es la siguiente:

```text
src/
├── build/
│   ├── Makefile
│   ├── bcdtable.txt
│   ├── expendedora.json
│   ├── expendedora_tangnano9k.fs
│   ├── synthesis_tangnano9k.log
│   └── pnr_tangnano9k.log
│
├── constr/
│   └── expendedora.cst
│
├── design/
│   ├── top_expendedora.sv
│   │
│   ├── control_botones.sv
│   ├── captura_entradas.sv
│   ├── debouncer.sv
│   ├── detector_flanco.sv
│   ├── sincronizador.sv
│   ├── generador_pulsos.sv
│   │
│   ├── nucleo_oscar.sv
│   ├── control_fsm.sv
│   ├── registros_compra.sv
│   ├── aritmetica_compra.sv
│   ├── inventario.sv
│   │
│   ├── salidas_top.sv
│   ├── display_top.sv
│   ├── selector_visualizacion.sv
│   ├── disp_hex_mux.sv
│   ├── seven_seg_defs.sv
│   ├── bcd_converter.sv
│   ├── rom_reg.sv
│   └── leds_estado.sv
│
└── sim/
    ├── tb_display_top.sv
    ├── tb_leds_estado.sv
    ├── tb_salidas_top.sv
    └── tb_top_expendedora.sv
```

### 4.4. Subsistema de entradas — Luis Gabriel

**Estado:** se recibieron los archivos `sincronizador.sv` y `debouncer.sv`; la integración del acondicionamiento de entradas con la FSM todavía está pendiente de comprobar.

- `sincronizador.sv` contiene dos flip-flops tipo D en cascada para disminuir el riesgo de metastabilidad al incorporar una entrada externa al dominio de reloj.
- `debouncer.sv` define el módulo `DeBounce`, que combina sincronización y un contador de antirrebote. Su parámetro por defecto es `N = 21`; con 27 MHz equivale aproximadamente a **38,84 ms** de filtrado según la expresión `2^(N-1)/f_clk`.
- El módulo `DeBounce` emplea la entrada `n_reset` activa en bajo y su salida `DB_out` es un **nivel estable**, no un pulso de un ciclo.

**Pendiente — Luis Gabriel/equipo:** conexiones definitivas, testbenches, eventos únicos de pulsador y validación con la FSM.

### 4.5. Subsistema de control, cálculo e inventario — Óscar

**Estado:** pendiente de incorporar código, diagramas, interfaz definitiva y evidencias del responsable.

El controlador debe determinar si la cantidad ingresada permite una compra, si corresponde devolver dinero y si existen unidades disponibles del producto seleccionado. Su interfaz con el subsistema de salidas deberá suministrar las señales de crédito, resultado, modo de presentación e indicadores.

### 4.6. Subsistema de visualización e indicadores — Nathan

**Estado:** diseño, pruebas RTL, síntesis independiente, integración con el controlador, implementación en FPGA y validación física completados.

#### 4.6.1. Conversión binario a BCD

Se reutilizaron `bcd_converter.sv` y `rom_reg.sv` del Proyecto Corto 2, junto con el archivo `bcdtable.txt`. El conversor se parametriza para recibir **10 bits binarios** y entregar **12 bits BCD** correspondientes a centenas, decenas y unidades. La tabla contempla los valores de 0 a 999, y contiene posiciones adicionales hasta completar 1024 direcciones.

#### 4.6.2. Selector de visualización

Se desarrolló `selector_visualizacion.sv` para elegir, según `modo[1:0]`, el contenido mostrado por el display:

| `modo` | Contenido |
|---|---|
| `00` | Código del producto (`A`, `B` o `C`) |
| `01` | Crédito ingresado |
| `10` | Resultado: vuelto o devolución |
| `11` | Display apagado |

El selector es combinacional. Recibe valores de crédito y resultado de 10 bits y genera señales de control para la visualización.

#### 4.6.3. Display de cuatro dígitos

`display_top.sv` integra el selector, el conversor BCD y `disp_hex_mux.sv`. Los valores numéricos se separan en centenas, decenas y unidades; se eliminan los ceros iniciales innecesarios. Cuando se selecciona la visualización de producto, se presenta el código hexadecimal correspondiente a `A`, `B` o `C`.

La multiplexación utiliza un contador de **18 bits** para el funcionamiento previsto en la FPGA. Con un reloj de **27 MHz**, el ciclo completo de cuatro dígitos se repite aproximadamente a **103 Hz**. En los testbenches se redujo el parámetro de refresco para facilitar la observación de las transiciones.

Para la implementación física se utilizó un display 5643AS-1 de cuatro dígitos y cátodo común, controlado mediante cuatro transistores NPN 2N2222 para la selección de dígitos. Se emplearon resistencias de 220 Ω para limitar la corriente de los segmentos y resistencias de 1 kΩ en las bases de los transistores.

#### 4.6.4. LEDs indicadores

`leds_estado.sv` controla siete salidas:

- `led_entrega[2:0]`: identifica la entrega de los productos A, B y C.
- `led_agotado[2:0]`: refleja el estado de agotamiento de los productos.
- `led_devolucion`: indica una operación de devolución.

Los indicadores se implementaron como salidas activas en alto y se conectaron a siete LEDs externos mediante resistencias limitadoras de corriente.

#### 4.6.5. Integración del subsistema

El módulo `salidas_top.sv` reúne el display y los LEDs. Su interfaz actualmente contempla:

| Entrada | Ancho | Función |
|---|---:|---|
| `clk` | 1 | Reloj del sistema |
| `reset` | 1 | Reinicio interno activo en alto |
| `modo` | 2 | Selección del contenido del display |
| `producto` | 4 | Código del producto en hexadecimal |
| `credito` | 10 | Crédito en colones |
| `resultado` | 10 | Vuelto o devolución |
| `entregar` | 1 | Señal de entrega |
| `devolver` | 1 | Señal de devolución |
| `agotados` | 3 | Indicadores de productos agotados |

Las salidas son `dig_sel[3:0]`, `seg[6:0]`, `led_entrega[2:0]`, `led_agotado[2:0]` y `led_devolucion`.

El subsistema se integró con los módulos de entradas y control mediante top_expendedora.sv, que conecta las señales del núcleo de compra con la visualización y los indicadores.

En las pruebas individuales del subsistema de salidas se aprobaron 22 de 22 verificaciones. Posteriormente, el sistema completo superó 32 de 32 verificaciones en su testbench integrado.

La implementación final se sintetizó mediante Yosys y se realizó la colocación y el ruteo mediante nextpnr-gowin para la FPGA Tang Nano 9K. El análisis temporal reportó una frecuencia máxima estimada de 34.14 MHz, cumpliendo el requisito de operación de 27 MHz.

Finalmente, el subsistema fue programado y probado físicamente, verificando la visualización correcta de los productos, el crédito, el vuelto y las devoluciones, así como la activación de los indicadores LED correspondientes.

## 5. Simulación funcional

### 5.1. Pruebas RTL del subsistema de salidas

Se ejecutaron los testbenches mediante **Icarus Verilog**. Los resultados reportados fueron:

| Testbench | Casos aprobados | Errores |
|---|---:|---:|
| `tb_display_top.sv` | 8 | 0 |
| `tb_leds_estado.sv` | 9 | 0 |
| `tb_salidas_top.sv` | 5 | 0 |
| **Total** | **22** | **0** |

Los casos incluyeron selección de productos A, B y C, presentación de crédito, resultados de 0, 50 y 300 colones, apagado del display y activación de LEDs de entrega, devolución y agotamiento.

### 5.2. Formas de onda con GTKWave

Se generó `tb_salidas_top.vcd` para observar las transiciones de las principales señales del subsistema. Se verificó el avance del contador de refresco (`q_reg`), la selección de los dígitos (`dig_sel`), los patrones de segmentos (`seg`) y la activación de los indicadores LED. En la simulación integrada se empleó una configuración reducida del contador de refresco (`N = 4`) para acelerar el barrido.

<img width="1600" height="851" alt="image" src="https://github.com/user-attachments/assets/03881717-35f7-4c55-b6ab-3c34ef6bcb28" />


### 5.3. Comandos empleados

Desde `src/build`:

```powershell
iverilog -g2012 -s tb_salidas_top -I ../design -o sim_salidas ../sim/tb_salidas_top.sv ../design/salidas_top.sv ../design/display_top.sv ../design/leds_estado.sv ../design/selector_visualizacion.sv ../design/disp_hex_mux.sv ../design/bcd_converter.sv ../design/rom_reg.sv
vvp sim_salidas
gtkwave tb_salidas_top.vcd
```

> El archivo `bcdtable.txt` debe estar disponible en el directorio desde el cual se ejecuta la simulación.


## 6. Síntesis y recursos de FPGA

### 6.1. Herramientas

| Herramienta | Uso |
|---|---|
| Icarus Verilog | Compilación y pruebas RTL |
| GTKWave | Visualización de archivos VCD |
| Yosys | Síntesis para FPGA Gowin |
| nextpnr-gowin | Colocación, ruteo y análisis temporal |
| gowin_pack | Generación del bitstream |
| openFPGALoader | Programación de la FPGA Tang Nano 9K |
| Git/GitHub | Gestión de archivos y documentación |

### 6.2. Síntesis de `salidas_top.sv`

Se ajustó temporalmente el Makefile para usar `TOP_DESIGN = salidas_top` y `PROYECT = salidas`. La lectura de fuentes incluyó la ruta `../design`.

Se ejecutó:

```powershell
make synth
Get-Content .\synthesis_tangnano9k.log -Tail 40
```

El reporte de Yosys confirmó que el módulo principal fue `salidas_top`, se generó la salida JSON y el paso `CHECK` concluyó con **0 problemas**.

| Estadística | Resultado |
|---|---:|
| Señales (wires) | 788 |
| Bits de señales | 1116 |
| Celdas totales | 892 |
| Flip-flops DFFR | 29 |
| Celdas ALU | 18 |
| LUT1 | 181 |
| LUT2 | 31 |
| LUT3 | 27 |
| LUT4 | 199 |
| Multiplexores MUX2_LUT5 a MUX2_LUT8 | 354 |
| IBUF | 33 |
| OBUF | 18 |
| Memorias remanentes tras el mapeo | 0 |
| Problemas reportados por CHECK | 0 |

Los 29 flip-flops son coherentes con los 18 bits del contador de refresco y los 11 bits registrados de las salidas del display.

Este informe corresponde exclusivamente al subsistema de salidas y no representa el consumo total de recursos del sistema integrado.

### 6.3. Restricciones y montaje

Se elaboró el archivo de restricciones `expendedora.cst` para asignar los pines de la FPGA Tang Nano 9K a las entradas y salidas del sistema.

Las restricciones contemplan:

- Reloj principal de 27 MHz.
- Reset global activo en bajo.
- Dos entradas de selección de producto.
- Tres entradas para la cantidad de monedas.
- Pulsadores START y RESTART.
- Entrada adicional `DISP_SEL` para seleccionar el contenido del display.
- Cuatro señales de selección de dígitos.
- Siete señales de segmentos.
- Siete salidas para los indicadores LED.

Para el montaje físico se utilizó un display **5643AS-1 de cuatro dígitos y cátodo común**, junto con cuatro transistores NPN **2N2222** para seleccionar los dígitos. Se incorporaron resistencias de 220 Ω para los segmentos, resistencias de 1 kΩ para las bases de los transistores y resistencias limitadoras para los siete LEDs externos, realizando el montaje sobre la protoboard, conectando los periféricos a los GPIO definidos en `expendedora.cst`.

### 6.4. Síntesis del sistema integrado

Después de completar las pruebas individuales de los subsistemas, se realizó la integración de los módulos desarrollados por los integrantes del equipo mediante `top_expendedora.sv`.

Este módulo conecta la captura y acondicionamiento de entradas, el núcleo de control y el subsistema de visualización e indicadores.

Se configuró el Makefile con:

```makefile
TOP_DESIGN = top_expendedora
PROYECT = expendedora
```

Posteriormente, se ejecutó:

```powershell
make synth
```

La síntesis se completó correctamente mediante Yosys. El proceso generó el archivo JSON utilizado por nextpnr-gowin y el paso `CHECK` finalizó sin problemas reportados.

Antes de la implementación física, el sistema integrado fue evaluado mediante un testbench que completó **32 verificaciones exitosas de 32 realizadas**, incluyendo selección de productos, cálculo del vuelto, devolución, control del inventario y funcionamiento de las señales de salida.

### 6.5. Colocación, ruteo y generación del bitstream

Con la síntesis completada, se ejecutó el proceso de colocación y ruteo mediante nextpnr-gowin:

```powershell
make pnr
```

El proceso utilizó las restricciones definidas en `expendedora.cst` y la frecuencia objetivo de 27 MHz.

El reporte de análisis temporal mostró:

| Parámetro | Resultado |
|---|---|
| FPGA | Tang Nano 9K |
| Dispositivo | GW1NR-LV9QN88PC6/I5 |
| Frecuencia objetivo | 27.00 MHz |
| Frecuencia máxima estimada | 34.14 MHz |
| Cumplimiento de frecuencia | PASS |
| Errores de PnR | 0 |
| Finalización del proceso | Normal |

La frecuencia máxima estimada de **34.14 MHz** supera la frecuencia requerida de **27 MHz**, por lo que el diseño cumplió la restricción temporal evaluada durante el proceso de colocación y ruteo.

En el reporte inicial se registraron 21 advertencias asociadas con líneas de comentarios del archivo de restricciones. Estas advertencias no impidieron completar el proceso de implementación.

Posteriormente, se ejecutó:

```powershell
make bitstream
```

Mediante `gowin_pack` se generó el archivo:

```text
expendedora_tangnano9k.fs
```

El archivo obtenido tuvo un tamaño de **2 070 048 bytes** y se utilizó para programar la FPGA.

### 6.6. Programación y validación física

La programación de la Tang Nano 9K se realizó mediante `openFPGALoader`, utilizando el bitstream generado durante la implementación.

Durante las pruebas físicas se verificó el funcionamiento conjunto de los subsistemas, incluyendo:

- Selección y visualización de los productos A, B y C.
- Captura de la cantidad de monedas ingresadas.
- Funcionamiento de los pulsadores START y RESTART.
- Visualización del crédito ingresado.
- Cálculo y visualización del vuelto.
- Entrega de productos cuando el crédito es suficiente.
- Devolución del crédito en operaciones no completadas.
- Actualización del inventario después de cada compra.
- Identificación de productos agotados.
- Activación de los indicadores LED de entrega, devolución y agotamiento.
- Restablecimiento del inventario mediante el reset global.

Los resultados permitieron comprobar el funcionamiento del sistema integrado en hardware real.

La principal corrección realizada durante esta etapa fue el ajuste físico del orden de los dígitos del display. Después de corregir el cableado, se verificó que los valores numéricos se visualizaran en el orden correcto.

Con ello, se completaron las etapas de simulación RTL, síntesis, colocación y ruteo, generación del bitstream, programación de la FPGA y validación física de la máquina expendedora.



## 7. Integración general del sistema

La integración de la máquina expendedora se realizó mediante el módulo principal `top_expendedora.sv`, encargado de conectar los subsistemas de entradas, control y salidas desarrollados por los integrantes del equipo.

### 7.1. Integración de los subsistemas

El sistema completo se organizó en tres bloques principales:

| Subsistema | Responsable | Módulo principal | Función |
|---|---|---|---|
| Entradas | Luis Gabriel | `control_botones.sv` y `captura_entradas.sv` | Acondicionamiento de pulsadores y captura de producto y monedas |
| Control | Óscar | `nucleo_oscar.sv` | FSM, cálculo del vuelto, devolución y control de inventario |
| Salidas | Nathan | `salidas_top.sv` | Visualización de productos, crédito y resultados, además de los indicadores LED |

El módulo `top_expendedora.sv` conecta los tres subsistemas y permite su funcionamiento conjunto.

### 7.2. Conexión entre el controlador y las salidas

Durante la integración se definió la interfaz de comunicación entre `nucleo_oscar.sv` y `salidas_top.sv`.

Las señales utilizadas fueron:

| Señal | Ancho | Función |
|---|---|---|
| `producto` | 4 bits | Código del producto seleccionado |
| `credito` | 10 bits | Crédito ingresado |
| `resultado` | 10 bits | Vuelto o cantidad devuelta |
| `modo` | 2 bits | Selección del contenido mostrado |
| `entregar` | 1 bit | Indicación de entrega |
| `devolver` | 1 bit | Indicación de devolución |
| `agotados` | 3 bits | Estado de agotamiento de los productos |

Adicionalmente, `top_expendedora.sv` incorporó la entrada `DISP_SEL` para permitir al usuario alternar entre la visualización del producto seleccionado y el crédito ingresado antes de iniciar una compra.

### 7.3. Integración de entradas y sincronización

Los pulsadores START y RESTART se procesan mediante `control_botones.sv`, que utiliza antirrebote y detección de flancos para generar pulsos de control.

El módulo `captura_entradas.sv` registra la selección del producto y la cantidad de monedas al iniciar una operación, permitiendo transmitir estos valores al núcleo de control.

Aunque se desarrolló el archivo `sincronizador.sv`, este no fue instanciado directamente en la jerarquía final. La sincronización de los switches se implementó mediante etapas de flip-flops dentro de `top_expendedora.sv` y `captura_entradas.sv`.

De forma similar, `generador_pulsos.sv` no fue instanciado en el sistema final, ya que `disp_hex_mux.sv` dispone de su propio contador para realizar la multiplexación del display.

### 7.4. Verificación del sistema integrado

Después de conectar los subsistemas, se desarrolló `tb_top_expendedora.sv` para comprobar el funcionamiento general mediante simulación RTL.

Se evaluaron diferentes escenarios, entre ellos:

- Selección de productos A, B y C.
- Visualización del crédito ingresado.
- Compras con crédito suficiente.
- Cálculo del vuelto.
- Compras con crédito insuficiente.
- Devolución del crédito.
- Actualización del inventario.
- Detección de productos agotados.
- Funcionamiento de START, RESTART y reset global.
- Activación de los indicadores LED.

El testbench integrado finalizó con **32 pruebas aprobadas de 32 realizadas**.

Las señales del sistema también se inspeccionaron mediante GTKWave, utilizando el archivo VCD generado durante la simulación.

### 7.5. Implementación y resultados físicos

Una vez completadas las simulaciones, el diseño se sintetizó con Yosys y se implementó mediante nextpnr-gowin, cumpliendo la frecuencia objetivo de 27 MHz.

Posteriormente, se generó el bitstream con gowin_pack y se programó la FPGA Tang Nano 9K mediante openFPGALoader.

Durante las pruebas físicas se comprobó el funcionamiento de los tres subsistemas integrados, incluyendo la selección de productos, procesamiento de monedas, cálculo del vuelto, entrega, devolución, agotamiento de inventario y visualización mediante el display y los LEDs.

Se detectó inicialmente una inversión en el orden de las centenas y unidades del display. Este problema fue corregido intercambiando las conexiones físicas correspondientes, sin modificar la lógica de control ni el código SystemVerilog.

Después de realizar esta corrección, el sistema presentó el comportamiento esperado en las pruebas físicas realizadas.

---

## 8. Dificultades encontradas

Durante el desarrollo del proyecto se presentaron dificultades relacionadas con la síntesis, la integración de los módulos y el montaje físico.

| Incidencia | Causa identificada | Acción y resultado |
|---|---|---|
| Primera síntesis falló al leer la ROM | `rom_reg.sv` tenía el parámetro predeterminado `fileName = "dataFile"`, inexistente en el directorio de trabajo. | Se cambió el valor predeterminado a `"bcdtable.txt"` y Yosys logró leer el archivo correctamente. |
| Error `Selection ".json" did not match any module` | Espacio sobrante en la expansión de `PROYECT` dentro del Makefile. | Se eliminó el espacio y se aplicó `$(strip ${PROYECT})`, permitiendo completar la síntesis. |
| Advertencias de simulación de Icarus | Avisos de compatibilidad de `always_*` y lectura de la ROM. | Se revisaron los avisos y se comprobó el funcionamiento mediante los testbenches RTL. |
| Integración inicialmente pendiente | El módulo principal de control todavía no estaba disponible durante las primeras etapas. | Se sintetizó `salidas_top.sv` de forma independiente y posteriormente se integró con `nucleo_oscar.sv` mediante `top_expendedora.sv`. |
| Fallos iniciales en el testbench integrado | La condición de RESTART no contemplaba correctamente la finalización por devolución. | Se ajustó la lógica correspondiente en `nucleo_oscar.sv`, permitiendo completar las 32 verificaciones del testbench. |
| Advertencias durante el PnR | nextpnr-gowin interpretó las líneas de comentarios del archivo `.cst` como restricciones inválidas. | Se identificaron 21 advertencias asociadas con comentarios. Estas no impidieron completar el PnR ni cumplir la frecuencia objetivo. |
| Advertencia de NumPy al generar el bitstream | La versión de NumPy utilizada por el entorno de herramientas fue compilada con MinGW-w64. | A pesar de la advertencia, gowin_pack completó el proceso y se verificó la generación del archivo `.fs`. |
| Números invertidos en el display | Las conexiones de selección de los dígitos de centenas y unidades estaban intercambiadas. | Se intercambiaron las conexiones físicas correspondientes. Los valores `500` y `125`, que inicialmente aparecían como `005` y `521`, se visualizaron correctamente después de la corrección. |

Estas dificultades permitieron identificar problemas tanto de configuración de herramientas como de integración lógica y conexión física.

La resolución de cada incidencia contribuyó a completar la implementación y validar el funcionamiento de la máquina expendedora en la FPGA Tang Nano 9K.


## 9. Conclusiones finales

El desarrollo de la máquina expendedora permitió implementar un sistema digital modular en la FPGA **Tang Nano 9K**, integrando los subsistemas de entradas, control y salidas. Esta arquitectura facilitó el desarrollo independiente de los módulos, su posterior integración y la verificación del funcionamiento completo del sistema.

El subsistema de visualización e indicadores reutilizó componentes del Proyecto Corto 2, específicamente los módulos de conversión binario a BCD y lectura de memoria ROM. Las simulaciones RTL del display, los indicadores LED y la integración del subsistema finalizaron con **22 pruebas aprobadas y ningún error reportado**.

La síntesis independiente de `salidas_top.sv` mediante Yosys se completó con **892 celdas, 29 flip-flops DFFR y cero problemas en el paso CHECK**, demostrando que el subsistema podía implementarse mediante los recursos lógicos de la FPGA.

Posteriormente, los tres subsistemas se integraron mediante `top_expendedora.sv`. El sistema completo superó **32 de 32 verificaciones RTL**, incluyendo selección de productos, captura de monedas, cálculo del vuelto, devolución de crédito, control del inventario y activación de los indicadores LED.

La síntesis del sistema integrado se completó correctamente y el proceso de colocación y ruteo mediante nextpnr-gowin reportó una **frecuencia máxima estimada de 34.14 MHz**, superior a la frecuencia de operación requerida de **27 MHz**. Esto permitió cumplir la restricción temporal evaluada y generar el bitstream necesario para programar la FPGA.

Durante la implementación física se comprobó el funcionamiento de la máquina expendedora utilizando un display **5643AS-1 de cátodo común**, transistores **2N2222**, interruptores, pulsadores e indicadores LED. Las pruebas permitieron verificar el procesamiento de las compras, la visualización del crédito y el vuelto, las devoluciones y la actualización del inventario.

Una de las principales dificultades encontradas durante las pruebas físicas fue la inversión en el orden de las centenas y unidades del display. El problema se solucionó modificando las conexiones de selección de los dígitos, sin necesidad de alterar el código SystemVerilog. Esto evidenció la importancia de complementar las simulaciones digitales con pruebas reales de hardware.

Finalmente, **se logró implementar y validar físicamente la máquina expendedora**, cumpliendo las funcionalidades desarrolladas por el equipo. El proyecto permitió aplicar conocimientos de diseño lógico, máquinas de estados finitos, sistemas combinacionales y secuenciales, descripción de hardware en SystemVerilog e implementación de circuitos digitales sobre FPGA.












## 10. Referencias
[0] David Harris y Sarah Harris. *Digital Design and Computer Architecture. RISC-V Edition.* Morgan Kaufmann, 2022. ISBN: 978-0-12-820064-3


