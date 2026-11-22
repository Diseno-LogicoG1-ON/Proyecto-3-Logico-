`timescale 1ns / 100ps

module tb_DeBounce #(
    parameter FINALIZAR = 1 // 0 cuando se ejecuta dentro de top_tb.
) (
    output logic pruebas_terminadas = 1'b0
);

    logic clk;
    logic n_reset;
    logic button_in;
    logic DB_out;

    integer pruebas = 0;
    integer errores = 0;

    DeBounce #(.N(10)) dut (
        .clk(clk),
        .n_reset(n_reset),
        .button_in(button_in),
        .DB_out(DB_out)
    );

    // Reloj de aproximadamente 27 MHz (periodo de 37 ns)
    initial clk = 0;
    always #18.5 clk = ~clk;

    // Compara la salida obtenida con la esperada e imprime el resultado.
    task automatic verificar(input string descripcion, input logic esperado);
        begin
            pruebas = pruebas + 1;
            if (DB_out === esperado) begin
                $display("[PASS] t=%0t | %s | button_in=%b | DB_out=%b | esperado=%b",
                         $time, descripcion, button_in, DB_out, esperado);
            end else begin
                errores = errores + 1;
                $display("[FAIL] t=%0t | %s | button_in=%b | DB_out=%b | esperado=%b",
                         $time, descripcion, button_in, DB_out, esperado);
            end
        end
    endtask

    initial begin
        $timeformat(-6, 2, " us", 10);
        $display("========== PRUEBAS DE DEBOUNCE ==========");
        $display("N=10 | clk ~= 27 MHz | debounce ~= 18.96 us");

        n_reset = 0;
        button_in = 0;

        // El reset de salida ahora es sincronico y tiene prioridad.
        @(posedge clk); #1;
        verificar("Salida inicial tras reset sincronico", 1'b0);
        #100;
        n_reset = 1;

        // Esperar a que el contador permita actualizar DB_out a cero.
        #20000;
        verificar("Boton inicialmente liberado", 1'b0);

        // Rebotes al presionar el boton.
        button_in = 1;
        #100;
        button_in = 0;
        #150;
        button_in = 1;
        #80;
        button_in = 0;
        #120;
        button_in = 1;
        #100;
        verificar("Durante el rebote al presionar", 1'b0);

        // Mantener el boton presionado hasta superar el debounce.
        #24900;
        verificar("Boton presionado estable", 1'b1);

        // Reset con salida alta: no debe actuar hasta el proximo flanco.
        @(negedge clk); n_reset = 0;
        #1;
        verificar("Antes del flanco, reset no altera salida alta", 1'b1);
        @(posedge clk); #1;
        verificar("En el flanco, reset limpia la salida", 1'b0);
        @(negedge clk); n_reset = 1;
        #20000;
        verificar("Pulsacion vuelve a calificarse despues del reset", 1'b1);

        // Rebotes al soltar el boton.
        button_in = 0;
        #100;
        button_in = 1;
        #150;
        button_in = 0;
        #80;
        button_in = 1;
        #120;
        button_in = 0;
        #100;
        verificar("Durante el rebote al liberar", 1'b1);

        // Mantener el boton liberado hasta superar el debounce.
        #24900;
        verificar("Boton liberado estable", 1'b0);

        $display("=========================================");
        $display("Total de pruebas: %0d | Correctas: %0d | Fallidas: %0d",
                 pruebas, pruebas - errores, errores);
        if (errores == 0)
            $display("RESULTADO FINAL: TODAS LAS PRUEBAS PASARON");
        else
            $display("RESULTADO FINAL: HAY PRUEBAS FALLIDAS");

        if (errores != 0) $fatal(1, "La verificacion del debounce fallo");
        pruebas_terminadas = 1'b1;
        if (FINALIZAR) $finish;
    end
endmodule
