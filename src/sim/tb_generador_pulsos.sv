`timescale 1ns/1ps

module tb_generador_pulsos;

    logic clk;
    logic rst;
    logic pulso_barrido;

    integer ciclos;
    integer total_pulsos;
    integer errores;

    // Instancia del generador de pulsos
    generador_pulsos #(
        .CLK_HZ(100),
        .BARRIDO_HZ(10)
    ) dut (
        .clk(clk),
        .rst(rst),
        .pulso_barrido(pulso_barrido)
    );

    // Generador de reloj para simulacion
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        $dumpfile("generador_pulsos.vcd");
        $dumpvars(0, tb_generador_pulsos);

        rst = 1;
        ciclos = 0;
        total_pulsos = 0;
        errores = 0;

        // Reset inicial
        repeat (3) @(negedge clk);
        rst = 0;

        // Verificar 45 ciclos de reloj
        for (ciclos = 1; ciclos <= 45;
             ciclos = ciclos + 1) begin

            @(negedge clk);

            // El pulso debe aparecer cada 10 ciclos
            if (ciclos % 10 == 0) begin

                if (pulso_barrido == 1) begin
                    total_pulsos = total_pulsos + 1;
                    $display("PASS: Pulso en ciclo %0d",
                             ciclos);
                end
                else begin
                    $display("FAIL: Falta pulso en ciclo %0d",
                             ciclos);
                    errores = errores + 1;
                end

            end
            else begin

                if (pulso_barrido != 0) begin
                    $display("FAIL: Pulso inesperado");
                    errores = errores + 1;
                end

            end

        end

        // Resultado final
        $display("-----------------------------");
        $display("Total de pulsos: %0d", total_pulsos);
        $display("Errores: %0d", errores);

        if (total_pulsos == 4 && errores == 0)
            $display("TODAS LAS PRUEBAS PASARON");
        else
            $display("HAY PRUEBAS FALLIDAS");

        $finish;

    end

endmodule
