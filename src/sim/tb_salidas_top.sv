`timescale 1ns/1ps

module tb_salidas_top;

    // ---------------------------------------
    // Senales del testbench
    // ---------------------------------------

    logic clk, reset;
    logic [1:0] modo;
    logic [3:0] producto;
    logic [9:0] credito, resultado;

    logic entregar, devolver;
    logic [2:0] agotados;

    logic [3:0] dig_sel;
    logic [6:0] seg;
    logic [2:0] led_entrega;
    logic [2:0] led_agotado;
    logic led_devolucion;

    integer errores = 0;

    // ---------------------------------------
    // MODULO BAJO PRUEBA
    // ---------------------------------------

    salidas_top #(
        .REFRESH_N(4)
    ) dut (
        .clk(clk),
        .reset(reset),
        .modo(modo),
        .producto(producto),
        .credito(credito),
        .resultado(resultado),
        .entregar(entregar),
        .devolver(devolver),
        .agotados(agotados),
        .dig_sel(dig_sel),
        .seg(seg),
        .led_entrega(led_entrega),
        .led_agotado(led_agotado),
        .led_devolucion(led_devolucion)
    );

    // ---------------------------------------
    // GENERACION DE FORMAS DE ONDA
    // ---------------------------------------

    initial begin
        $dumpfile("tb_salidas_top.vcd");
        $dumpvars(0, tb_salidas_top);
    end


    // Reloj de 27 MHz
    initial clk = 0;
    always #18.5185 clk = ~clk;

    // ---------------------------------------
    // TAREA DE VERIFICACION
    // ---------------------------------------

    task automatic probar(
        input string nombre,
        input logic [1:0] modo_in,
        input logic [3:0] producto_in,
        input logic [9:0] credito_in,
        input logic [9:0] resultado_in,
        input logic entregar_in,
        input logic devolver_in,
        input logic [2:0] agotados_in,
        input logic [2:0] entrega_esperada,
        input logic devolucion_esperada,
        input logic [3:0] h3, h2, h1, h0
    );

        logic correcto;
        logic [3:0] vistos;
        integer i;

        begin
            @(negedge clk);

            modo      = modo_in;
            producto  = producto_in;
            credito   = credito_in;
            resultado = resultado_in;
            entregar  = entregar_in;
            devolver  = devolver_in;
            agotados  = agotados_in;

            correcto = 1'b1;
            vistos   = 4'b0000;

            // Verificar LEDs
            #1;

            if (led_entrega !== entrega_esperada ||
                led_agotado !== agotados_in ||
                led_devolucion !== devolucion_esperada)
                correcto = 1'b0;

            // Verificar los cuatro digitos durante el refresco
            for (i = 0; i < 20; i = i + 1) begin

                @(posedge clk);
                #1;

                case (dig_sel)
                    4'b0001: begin
                        vistos[0] = 1'b1;
                        if (dut.u_display.hex0 !== h0)
                            correcto = 1'b0;
                    end

                    4'b0010: begin
                        vistos[1] = 1'b1;
                        if (dut.u_display.hex1 !== h1)
                            correcto = 1'b0;
                    end

                    4'b0100: begin
                        vistos[2] = 1'b1;
                        if (dut.u_display.hex2 !== h2)
                            correcto = 1'b0;
                    end

                    4'b1000: begin
                        vistos[3] = 1'b1;
                        if (dut.u_display.hex3 !== h3)
                            correcto = 1'b0;
                    end

                    default: correcto = 1'b0;
                endcase
            end

            if (vistos !== 4'b1111)
                correcto = 1'b0;

            if (correcto)
                $display("PASS | %s", nombre);
            else begin
                $display("FAIL | %s", nombre);
                errores = errores + 1;
            end
        end

    endtask

    // ---------------------------------------
    // PRUEBAS PRINCIPALES
    // ---------------------------------------

    initial begin

        reset     = 1;
        modo      = 2'b11;
        producto  = 4'hA;
        credito   = 0;
        resultado = 0;
        entregar  = 0;
        devolver  = 0;
        agotados  = 3'b000;

        repeat (3) @(negedge clk);
        reset = 0;

        $display("==============================");
        $display(" PRUEBAS SALIDAS PROYECTO 3");
        $display("==============================");

        // Seleccion del producto
        probar("Seleccion producto A",
            2'b00, 4'hA, 0, 0,
            0, 0, 3'b000,
            3'b000, 0,
            4'hF, 4'hF, 4'hF, 4'hA);

        // Credito ingresado
        probar("Credito 200",
            2'b01, 4'hA, 200, 0,
            0, 0, 3'b000,
            3'b000, 0,
            4'hF, 4'h2, 4'h0, 4'h0);

        // Compra con vuelto
        probar("Entrega A y vuelto 50",
            2'b10, 4'hA, 200, 50,
            1, 0, 3'b000,
            3'b001, 0,
            4'hF, 4'hF, 4'h5, 4'h0);

        // Pago insuficiente
        probar("Devolucion 300",
            2'b10, 4'hC, 300, 300,
            0, 1, 3'b000,
            3'b000, 1,
            4'hF, 4'h3, 4'h0, 4'h0);

        // Producto agotado
        probar("Producto A agotado",
            2'b10, 4'hA, 200, 200,
            0, 1, 3'b001,
            3'b000, 1,
            4'hF, 4'h2, 4'h0, 4'h0);

        $display("==============================");

        if (errores == 0)
            $display("TODAS LAS PRUEBAS PASARON");
        else
            $display("TOTAL ERRORES: %0d", errores);

        $display("==============================");

        $finish;
    end

endmodule
