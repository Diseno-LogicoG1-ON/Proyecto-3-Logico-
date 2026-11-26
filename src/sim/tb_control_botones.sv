`timescale 1ns/1ps

module tb_control_botones;

    logic clk;
    logic n_reset;
    logic START;
    logic RESTART;

    logic start_pulso;
    logic restart_pulso;

    integer errores = 0;
    integer pulsos_start = 0;
    integer pulsos_restart = 0;

    // Modulo que queremos probar
    control_botones #(.N(10)) dut (
        .clk(clk),
        .n_reset(n_reset),
        .START(START),
        .RESTART(RESTART),
        .start_pulso(start_pulso),
        .restart_pulso(restart_pulso)
    );

    // Reloj aproximado de 27 MHz
    initial clk = 0;
    always #18.5 clk = ~clk;

    // Contar pulsos generados
    always @(posedge start_pulso)
        pulsos_start = pulsos_start + 1;

    always @(posedge restart_pulso)
        pulsos_restart = pulsos_restart + 1;

    initial begin

        $dumpfile("control_botones.vcd");
        $dumpvars(0, tb_control_botones);

        START = 0;
        RESTART = 0;
        n_reset = 0;

        // Reset inicial
        repeat (3) @(negedge clk);
        n_reset = 1;

        // PRUEBA 1: Pulsacion de START
        $display("Prueba 1: START");

        START = 1;
        #25000;

        if (pulsos_start == 1 &&
            pulsos_restart == 0)
            $display("PASS: START genera un pulso");
        else begin
            $display("FAIL: START");
            errores = errores + 1;
        end

        // PRUEBA 2: START sostenido
        $display("Prueba 2: START sostenido");

        #25000;

        if (pulsos_start == 1)
            $display("PASS: No hay pulsos repetidos");
        else begin
            $display("FAIL: Pulsos repetidos");
            errores = errores + 1;
        end

        // Liberar START
        START = 0;
        #25000;

        // PRUEBA 3: Segunda pulsacion
        $display("Prueba 3: Segunda pulsacion");

        START = 1;
        #25000;

        if (pulsos_start == 2)
            $display("PASS: Segunda pulsacion");
        else begin
            $display("FAIL: Segunda pulsacion");
            errores = errores + 1;
        end

        START = 0;
        #25000;

        // PRUEBA 4: RESTART
        $display("Prueba 4: RESTART");

        RESTART = 1;
        #25000;

        if (pulsos_restart == 1 &&
            pulsos_start == 2)
            $display("PASS: RESTART independiente");
        else begin
            $display("FAIL: RESTART");
            errores = errores + 1;
        end

        RESTART = 0;
        #25000;

        // Resultado final
        $display("-----------------------------");
        $display("Pulsos START: %0d", pulsos_start);
        $display("Pulsos RESTART: %0d", pulsos_restart);
        $display("Errores: %0d", errores);

        if (errores == 0)
            $display("TODAS LAS PRUEBAS PASARON");
        else
            $display("HAY PRUEBAS FALLIDAS");

        $finish;

    end

endmodule
