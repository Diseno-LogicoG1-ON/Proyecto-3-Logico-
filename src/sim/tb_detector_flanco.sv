`timescale 1ns/1ps

module tb_detector_flanco;

    logic clk;
    logic n_reset;
    logic entrada;
    logic pulso;

    // Modulo que queremos probar
    detector_flanco dut (
        .clk(clk),
        .n_reset(n_reset),
        .entrada(entrada),
        .pulso(pulso)
    );

    // Reloj de aproximadamente 27 MHz
    initial clk = 0;
    always #18.5 clk = ~clk;

    initial begin

        $dumpfile("detector_flanco.vcd");
        $dumpvars(0, tb_detector_flanco);

        // Estado inicial
        n_reset = 0;
        entrada = 0;

        #100;
        n_reset = 1;

        // PRUEBA 1: Primera pulsacion
        @(negedge clk);
        entrada = 1;

        #1;
        if (pulso == 1)
            $display("PASS: Primera pulsacion");
        else
            $display("FAIL: Primera pulsacion");

        // Esperar al siguiente flanco positivo
        @(posedge clk);
        #1;

        if (pulso == 0)
            $display("PASS: Pulso de un ciclo");
        else
            $display("FAIL: Pulso de un ciclo");

        // PRUEBA 2: Boton sostenido
        #500;

        if (pulso == 0)
            $display("PASS: Boton sostenido");
        else
            $display("FAIL: Boton sostenido");

        // PRUEBA 3: Liberar boton
        @(negedge clk);
        entrada = 0;

        #100;

        if (pulso == 0)
            $display("PASS: Liberacion del boton");
        else
            $display("FAIL: Liberacion del boton");

        // PRUEBA 4: Segunda pulsacion
        @(negedge clk);
        entrada = 1;

        #1;
        if (pulso == 1)
            $display("PASS: Segunda pulsacion");
        else
            $display("FAIL: Segunda pulsacion");

        @(posedge clk);
        #1;

        if (pulso == 0)
            $display("PASS: Fin del segundo pulso");
        else
            $display("FAIL: Fin del segundo pulso");

        #100;

        $display("Simulacion terminada");
        $finish;

    end

endmodule
