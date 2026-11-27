`timescale 1ns/1ps

module disp_hex_mux_tb;

    // Reloj y reset
    logic clk;
    logic reset;

    // Entradas de los cuatro displays
    logic [3:0] hex3, hex2, hex1, hex0;
    logic [3:0] dp_in;

    // Salidas del multiplexor
    wire [3:0] an;
    wire [7:0] sseg;

    integer errores;
    integer pruebas;
    integer i;

    // Instancia del modulo del profesor adaptado
    // N=5 permite acelerar la simulacion
    disp_hex_mux #(
        .N(5)
    ) dut (
        .clk(clk),
        .reset(reset),
        .hex3(hex3),
        .hex2(hex2),
        .hex1(hex1),
        .hex0(hex0),
        .dp_in(dp_in),
        .an(an),
        .sseg(sseg)
    );

    // Reloj de periodo 10 ns
    initial clk = 0;
    always #5 clk = ~clk;

    // Verificar un digito seleccionado
    task automatic verificar(
        input logic [3:0] an_esperado,
        input logic [6:0] seg_esperado
    );
        begin
            pruebas = pruebas + 1;

            if (an !== an_esperado ||
                sseg[6:0] !== seg_esperado) begin

                $display(
                    "ERROR: an=%b seg=%b | Esperado: an=%b seg=%b",
                    an, sseg[6:0],
                    an_esperado, seg_esperado
                );

                errores = errores + 1;

            end
            else begin

                $display(
                    "OK: an=%b seg=%b",
                    an, sseg[6:0]
                );

            end
        end
    endtask

    initial begin

        $dumpfile("disp_hex_mux_tb.vcd");
        $dumpvars(0, disp_hex_mux_tb);

        errores = 0;
        pruebas = 0;

        // Representacion de -78
        hex3 = 4'hA;  // Signo negativo
        hex2 = 4'hF;  // Blanco
        hex1 = 4'h7;  // Decenas
        hex0 = 4'h8;  // Unidades

        // Puntos decimales apagados
        // Salida original activa en bajo
        dp_in = 4'b1111;

        reset = 1;
        #12;
        reset = 0;

        // N=5: cada posicion dura 8 ciclos
        // Un ciclo dura 10 ns

        // D0: Numero 8
        #10;
        verificar(4'b1110, 7'b0000000);

        // D1: Numero 7
        #80;
        verificar(4'b1101, 7'b0001111);

        // D2: Blanco
        #80;
        verificar(4'b1011, 7'b1111111);

        // D3: Signo negativo
        #80;
        verificar(4'b0111, 7'b1111110);

        // Regresar a D0
        #80;
        verificar(4'b1110, 7'b0000000);

        $display("---------------------------");
        $display("Pruebas realizadas: %0d", pruebas);
        $display("Errores encontrados: %0d", errores);

        if (errores == 0)
            $display("TODAS LAS PRUEBAS PASARON");
        else
            $display("EXISTEN PRUEBAS FALLIDAS");

        $finish;

    end

endmodule
