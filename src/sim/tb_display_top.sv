`timescale 1ns/1ps
`include "seven_seg_defs.sv"

module tb_display_top;

    // ---------------------------------------
    // Senales del testbench
    // ---------------------------------------

    logic clk;
    logic reset;

    logic [1:0] modo;
    logic [3:0] producto;
    logic [9:0] credito;
    logic [9:0] resultado;

    logic [3:0] dig_sel;
    logic [6:0] seg;

    integer errores = 0;

    // ---------------------------------------
    // MODULO BAJO PRUEBA
    // ---------------------------------------

    display_top #(
        .REFRESH_N(4)
    ) dut (
        .clk(clk),
        .reset(reset),
        .modo(modo),
        .producto(producto),
        .credito(credito),
        .resultado(resultado),
        .dig_sel(dig_sel),
        .seg(seg)
    );

    // ---------------------------------------
    // RELOJ DE 27 MHz
    // ---------------------------------------

    initial clk = 0;
    always #18.5185 clk = ~clk;

    // ---------------------------------------
    // PATRONES ESPERADOS
    // ---------------------------------------

    // Las salidas finales son activas en alto.
    // F representa un display apagado.

    function automatic [6:0] segmento(
        input logic [3:0] numero
    );
        case (numero)
            4'h0: segmento = ~`SS_0;
            4'h1: segmento = ~`SS_1;
            4'h2: segmento = ~`SS_2;
            4'h3: segmento = ~`SS_3;
            4'h4: segmento = ~`SS_4;
            4'h5: segmento = ~`SS_5;
            4'h6: segmento = ~`SS_6;
            4'h7: segmento = ~`SS_7;
            4'h8: segmento = ~`SS_8;
            4'h9: segmento = ~`SS_9;
            4'hA: segmento = ~`SS_A;
            4'hB: segmento = ~`SS_B;
            4'hC: segmento = ~`SS_C;
            default: segmento = 7'b0000000;
        endcase
    endfunction

    // ---------------------------------------
    // TAREA PARA VERIFICAR LOS DISPLAYS
    // ---------------------------------------

    task automatic probar(
        input string nombre,
        input logic [1:0] modo_prueba,
        input logic [3:0] producto_prueba,
        input logic [9:0] credito_prueba,
        input logic [9:0] resultado_prueba,
        input logic [3:0] h3, h2, h1, h0
    );

        logic [6:0] esperado;
        logic [3:0] vistos;
        logic correcto;
        integer i;

        begin
            // Colocar entradas
            @(negedge clk);

            modo      = modo_prueba;
            producto  = producto_prueba;
            credito   = credito_prueba;
            resultado = resultado_prueba;

            vistos   = 4'b0000;
            correcto = 1'b1;

            // Observar varios ciclos de refresco
            for (i = 0; i < 20; i = i + 1) begin

                @(posedge clk);
                #1;

                case (dig_sel)

                    4'b0001: begin
                        esperado = segmento(h0);
                        vistos[0] = 1'b1;
                    end

                    4'b0010: begin
                        esperado = segmento(h1);
                        vistos[1] = 1'b1;
                    end

                    4'b0100: begin
                        esperado = segmento(h2);
                        vistos[2] = 1'b1;
                    end

                    4'b1000: begin
                        esperado = segmento(h3);
                        vistos[3] = 1'b1;
                    end

                    default: begin
                        esperado = 7'b0000000;
                        correcto = 1'b0;
                    end

                endcase

                if (seg !== esperado)
                    correcto = 1'b0;

            end

            // Verificar los cuatro digitos
            if (vistos != 4'b1111)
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

        reset     = 1'b1;
        modo      = 2'b11;
        producto  = 4'hA;
        credito   = 10'd0;
        resultado = 10'd0;

        // Reset sincronico
        repeat (3) @(negedge clk);
        reset = 1'b0;

        $display("================================");
        $display("  PRUEBAS DISPLAY PROYECTO 3");
        $display("================================");

        // PRODUCTOS
        probar("Producto A", 2'b00, 4'hA,
               0, 0, 4'hF, 4'hF, 4'hF, 4'hA);

        probar("Producto B", 2'b00, 4'hB,
               0, 0, 4'hF, 4'hF, 4'hF, 4'hB);

        probar("Producto C", 2'b00, 4'hC,
               0, 0, 4'hF, 4'hF, 4'hF, 4'hC);

        // CREDITO
        probar("Credito 200", 2'b01, 4'hA,
               200, 0, 4'hF, 4'h2, 4'h0, 4'h0);

        // VUELTO
        probar("Vuelto 50", 2'b10, 4'hA,
               200, 50, 4'hF, 4'hF, 4'h5, 4'h0);

        // DEVOLUCION
        probar("Devolucion 300", 2'b10, 4'hC,
               300, 300, 4'hF, 4'h3, 4'h0, 4'h0);

        // PAGO EXACTO
        probar("Vuelto 0", 2'b10, 4'hC,
               400, 0, 4'hF, 4'hF, 4'hF, 4'h0);

        // DISPLAY APAGADO
        probar("Display apagado", 2'b11, 4'hA,
               200, 50, 4'hF, 4'hF, 4'hF, 4'hF);

        // ---------------------------------------
        // RESULTADO FINAL
        // ---------------------------------------

        $display("================================");

        if (errores == 0)
            $display("TODAS LAS PRUEBAS PASARON");
        else
            $display("TOTAL DE ERRORES: %0d", errores);

        $display("================================");

        $finish;

    end

endmodule
