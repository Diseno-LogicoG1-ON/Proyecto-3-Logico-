`timescale 1ns/1ps

module tb_captura_entradas;

    logic clk;
    logic n_reset;

    logic [1:0] PROD_SEL;
    logic [2:0] IN_COINS;

    logic start_pulso;

    logic [1:0] producto_reg;
    logic [2:0] monedas_reg;
    logic inicio_fsm;

    captura_entradas dut (
        .clk(clk),
        .n_reset(n_reset),
        .PROD_SEL(PROD_SEL),
        .IN_COINS(IN_COINS),
        .start_pulso(start_pulso),
        .producto_reg(producto_reg),
        .monedas_reg(monedas_reg),
        .inicio_fsm(inicio_fsm)
    );

    initial clk = 0;
    always #18.5 clk = ~clk;

    initial begin

        $dumpfile("captura_entradas.vcd");
        $dumpvars(0, tb_captura_entradas);

        n_reset = 0;
        PROD_SEL = 2'b00;
        IN_COINS = 3'b000;
        start_pulso = 0;

        // Inicializar
        repeat (3) @(negedge clk);
        n_reset = 1;

        // PRUEBA 1: Producto B y 3 monedas
        PROD_SEL = 2'b01;
        IN_COINS = 3'b011;

        // Esperar sincronizacion
        repeat (4) @(negedge clk);

        // Generar pulso START
        start_pulso = 1;

        @(posedge clk);
        #1;

        if (producto_reg == 2'b01 &&
            monedas_reg == 3'b011 &&
            inicio_fsm == 1'b1)
            $display("PASS: Captura correcta");
        else
            $display("FAIL: Captura incorrecta");

        @(negedge clk);
        start_pulso = 0;

        @(posedge clk);
        #1;

        if (inicio_fsm == 0)
            $display("PASS: Fin de inicio_fsm");
        else
            $display("FAIL: Pulso de inicio");

        // PRUEBA 2: Cambiar DIP sin START
        @(negedge clk);
        PROD_SEL = 2'b10;
        IN_COINS = 3'b100;

        repeat (4) @(negedge clk);

        if (producto_reg == 2'b01 &&
            monedas_reg == 3'b011)
            $display("PASS: Registros mantienen datos");
        else
            $display("FAIL: Datos cambiaron sin START");

        // PRUEBA 3: Nueva captura
        start_pulso = 1;

        @(posedge clk);
        #1;

        if (producto_reg == 2'b10 &&
            monedas_reg == 3'b100)
            $display("PASS: Segunda captura");
        else
            $display("FAIL: Segunda captura");

        @(negedge clk);
        start_pulso = 0;

        repeat (2) @(negedge clk);

        $display("Simulacion terminada");
        $finish;

    end

endmodule
