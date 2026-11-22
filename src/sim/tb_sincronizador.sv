
`timescale 1ns/1ps

module tb_sincronizador;

    logic clk;
    logic entrada;
    logic salida;

    // Modulo a probar
    sincronizador dut (
        .clk(clk),
        .entrada(entrada),
        .salida(salida)
    );

    // Reloj de aproximadamente 27 MHz
    initial clk = 0;
    always #18.5185 clk = ~clk;

    initial begin
        $dumpfile("sincronizador.vcd");
        $dumpvars(0, tb_sincronizador);

        entrada = 0;

        // Inicializar los registros del DUT con dos flancos
        repeat (2) @(negedge clk);

        // Cambiar la entrada entre flancos
        #10 entrada = 1;

        // Dejar que la senal atraviese los dos FF
        repeat (4) @(negedge clk);

        // Cambiar nuevamente la entrada
        #10 entrada = 0;

        repeat (4) @(negedge clk);

        $display("Prueba del sincronizador terminada");
        $finish;
    end

endmodule
