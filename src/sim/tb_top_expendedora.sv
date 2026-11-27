`timescale 1ns / 1ps

module tb_top_expendedora;

    // ----------------------------------------
    // ENTRADAS
    // ----------------------------------------

    logic clk;
    logic reset;

    logic [1:0] PROD_SEL;
    logic [2:0] IN_COINS;
    logic DISP_SEL;

    logic START;
    logic RESTART;

    // ----------------------------------------
    // SALIDAS
    // ----------------------------------------

    wire [3:0] dig_sel;
    wire [6:0] seg;

    wire [2:0] led_entrega;
    wire [2:0] led_agotado;
    wire led_devolucion;

    integer pruebas = 0;
    integer errores = 0;

    // ----------------------------------------
    // MODULO PRINCIPAL
    // ----------------------------------------

    top_expendedora #(
        .DB_N(4),
        .REFRESH_N(4)
    ) dut (
        .clk(clk),
        .reset(reset),

        .PROD_SEL(PROD_SEL),
        .IN_COINS(IN_COINS),
        .DISP_SEL(DISP_SEL),

        .START(START),
        .RESTART(RESTART),

        .dig_sel(dig_sel),
        .seg(seg),

        .led_entrega(led_entrega),
        .led_agotado(led_agotado),
        .led_devolucion(led_devolucion)
    );

    // ----------------------------------------
    // RELOJ DE SIMULACION
    // ----------------------------------------

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // ----------------------------------------
    // GTKWave
    // ----------------------------------------

    initial begin
        $dumpfile("tb_top_expendedora.vcd");
        $dumpvars(0, tb_top_expendedora);
    end

    // Proteccion contra simulacion bloqueada
    initial begin
        #200000;
        $display("ERROR: Tiempo maximo de simulacion");
        $finish;
    end

    // ----------------------------------------
    // COMPROBACION AUTOMATICA
    // ----------------------------------------

    task automatic verificar(
        input logic condicion,
        input string descripcion
    );
        begin
            pruebas = pruebas + 1;

            if (condicion === 1'b1) begin
                $display("[PASS] %s", descripcion);
            end
            else begin
                errores = errores + 1;
                $display("[FAIL] %s", descripcion);
            end
        end
    endtask

    // ----------------------------------------
    // ESPERAR CICLOS DE RELOJ
    // ----------------------------------------

    task automatic esperar(input integer ciclos);
        begin
            repeat (ciclos)
                @(negedge clk);
        end
    endtask

    // ----------------------------------------
    // PULSADOR START
    // ----------------------------------------

    task automatic pulsar_start;
        begin
            @(negedge clk);
            START = 1'b1;

            // Tiempo suficiente para DeBounce
            esperar(30);

            START = 1'b0;
            esperar(30);
        end
    endtask

    // ----------------------------------------
    // PULSADOR RESTART
    // ----------------------------------------

    task automatic pulsar_restart;
        begin
            @(negedge clk);
            RESTART = 1'b1;

            esperar(30);

            RESTART = 1'b0;
            esperar(30);
        end
    endtask

    // ----------------------------------------
    // PREPARAR Y EJECUTAR COMPRA
    // ----------------------------------------

    task automatic comprar(
        input logic [1:0] producto,
        input logic [2:0] monedas
    );
        begin
            @(negedge clk);

            PROD_SEL = producto;
            IN_COINS = monedas;

            // Estabilizar las entradas sincronizadas
            esperar(10);

            pulsar_start();

            // Dar tiempo a la FSM y registros
            esperar(30);
        end
    endtask

    // ----------------------------------------
    // PRUEBAS
    // ----------------------------------------

    initial begin

        reset = 1'b0;
        START = 1'b0;
        RESTART = 1'b0;

        PROD_SEL = 2'b00;
        IN_COINS = 3'd0;
        DISP_SEL = 1'b0;

        $display("");
        $display("==================================");
        $display(" TESTBENCH MAQUINA EXPENDEDORA");
        $display("==================================");

        esperar(5);
        reset = 1'b1;
        esperar(12);

        // ------------------------------------
        // PRUEBA 1: VISTA PREVIA
        // ------------------------------------

        $display("");
        $display("PRUEBA 1: VISTA PREVIA");

        PROD_SEL = 2'b01;  // Producto B
        IN_COINS = 3'd3;   // 300 colones
        DISP_SEL = 1'b0;

        esperar(10);

        verificar(
            dut.modo_display == 2'b00,
            "Modo producto activado"
        );

        verificar(
            dut.producto_display == 4'hB,
            "Vista previa del producto B"
        );

        DISP_SEL = 1'b1;
        esperar(10);

        verificar(
            dut.modo_display == 2'b01,
            "Modo credito activado"
        );

        verificar(
            dut.credito_display == 10'd300,
            "Vista previa de 300 colones"
        );

        // ------------------------------------
        // PRUEBA 2: PAGO EXACTO
        // ------------------------------------

        $display("");
        $display("PRUEBA 2: PAGO EXACTO C");

        comprar(2'b10, 3'd4);

        verificar(
            dut.entregar == 1'b1,
            "Entrega del producto C"
        );

        verificar(
            led_entrega == 3'b100,
            "LED entrega C"
        );

        verificar(
            dut.resultado_compra == 10'd0,
            "Vuelto igual a 0"
        );

        verificar(
            dut.modo_display == 2'b10,
            "Display muestra resultado"
        );

        verificar(
            dut.u_nucleo.cantidad_c == 2'd2,
            "Inventario C disminuye a 2"
        );

        pulsar_restart();
        esperar(10);

        verificar(
            dut.entregar == 1'b0,
            "RESTART limpia entrega"
        );

        // ------------------------------------
        // PRUEBA 3: SOBREPAGO
        // ------------------------------------

        $display("");
        $display("PRUEBA 3: SOBREPAGO A");

        comprar(2'b00, 3'd2);

        verificar(
            dut.entregar == 1'b1,
            "Entrega del producto A"
        );

        verificar(
            led_entrega == 3'b001,
            "LED entrega A"
        );

        verificar(
            dut.resultado_compra == 10'd50,
            "Vuelto igual a 50"
        );

        verificar(
            dut.u_nucleo.cantidad_a == 2'd2,
            "Inventario A disminuye a 2"
        );

        pulsar_restart();
        esperar(10);

        // ------------------------------------
        // PRUEBA 4: AGOTAR PRODUCTO A
        // ------------------------------------

        $display("");
        $display("PRUEBA 4: AGOTAMIENTO A");

        // Segunda compra del producto A
        comprar(2'b00, 3'd2);

        verificar(
            dut.u_nucleo.cantidad_a == 2'd1,
            "Inventario A disminuye a 1"
        );

        pulsar_restart();
        esperar(10);

        // Tercera compra del producto A
        comprar(2'b00, 3'd2);

        verificar(
            dut.u_nucleo.cantidad_a == 2'd0,
            "Inventario A llega a 0"
        );

        verificar(
            led_agotado[0] == 1'b1,
            "LED agotado A encendido"
        );

        pulsar_restart();
        esperar(10);

        // ------------------------------------
        // PRUEBA 5: PRODUCTO AGOTADO
        // ------------------------------------

        $display("");
        $display("PRUEBA 5: COMPRA AGOTADA");

        comprar(2'b00, 3'd2);

        verificar(
            dut.entregar == 1'b0,
            "No entrega producto agotado"
        );

        verificar(
            dut.devolver == 1'b1,
            "Activa devolucion"
        );

        verificar(
            led_devolucion == 1'b1,
            "LED devolucion encendido"
        );

        verificar(
            dut.resultado_compra == 10'd200,
            "Devuelve los 200 colones"
        );

        verificar(
            dut.u_nucleo.cantidad_a == 2'd0,
            "Inventario A permanece en 0"
        );

        // Esta prueba detecta la correccion
        // pendiente del nucleo de Oscar.
        pulsar_restart();
        esperar(10);

        verificar(
            dut.devolver == 1'b0,
            "RESTART limpia devolucion"
        );

        // ------------------------------------
        // PRUEBA 6: RESET GLOBAL
        // ------------------------------------

        $display("");
        $display("PRUEBA 6: RESET GLOBAL");

        reset = 1'b0;
        esperar(5);

        reset = 1'b1;
        esperar(12);

        verificar(
            dut.u_nucleo.cantidad_a == 2'd3,
            "Reset restaura inventario A"
        );

        verificar(
            dut.u_nucleo.cantidad_b == 2'd3,
            "Reset restaura inventario B"
        );

        verificar(
            dut.u_nucleo.cantidad_c == 2'd3,
            "Reset restaura inventario C"
        );

        verificar(
            led_agotado == 3'b000,
            "LEDs de agotamiento apagados"
        );

        // ------------------------------------
        // PRUEBA 7: PAGO INSUFICIENTE
        // ------------------------------------

        $display("");
        $display("PRUEBA 7: PAGO INSUFICIENTE");

        comprar(2'b10, 3'd3);

        verificar(
            dut.entregar == 1'b0,
            "No entrega producto C"
        );

        verificar(
            dut.devolver == 1'b1,
            "Se activa devolucion"
        );

        verificar(
            dut.resultado_compra == 10'd300,
            "Devuelve 300 colones"
        );

        verificar(
            dut.u_nucleo.cantidad_c == 2'd3,
            "Inventario C no disminuye"
        );

        pulsar_restart();
        esperar(10);

        verificar(
            dut.devolver == 1'b0,
            "RESTART limpia devolucion insuficiente"
        );

        // ------------------------------------
        // RESULTADO FINAL
        // ------------------------------------

        $display("");
        $display("==================================");
        $display(" RESULTADOS DEL TESTBENCH");
        $display("==================================");

        $display("Comprobaciones: %0d", pruebas);
        $display("Aprobadas: %0d", pruebas - errores);
        $display("Fallidas: %0d", errores);

        if (errores == 0)
            $display("RESULTADO FINAL: PASS");
        else
            $display("RESULTADO FINAL: FAIL");

        $finish;

    end

endmodule
