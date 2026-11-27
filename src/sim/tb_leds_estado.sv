`timescale 1ns/1ps

module tb_leds_estado;

    logic [3:0] producto;
    logic entregar;
    logic devolver;
    logic [2:0] agotados;

    logic [2:0] led_entrega;
    logic [2:0] led_agotado;
    logic led_devolucion;

    integer errores = 0;

    // ---------------------------------------
    // MODULO BAJO PRUEBA
    // ---------------------------------------

    leds_estado dut (
        .producto(producto),
        .entregar(entregar),
        .devolver(devolver),
        .agotados(agotados),
        .led_entrega(led_entrega),
        .led_agotado(led_agotado),
        .led_devolucion(led_devolucion)
    );

    // ---------------------------------------
    // TAREA DE VERIFICACION
    // ---------------------------------------

    task automatic probar(
        input string nombre,
        input logic [2:0] entrega_esperada,
        input logic [2:0] agotado_esperado,
        input logic devolucion_esperada
    );

        begin
            #10;

            if (led_entrega === entrega_esperada &&
                led_agotado === agotado_esperado &&
                led_devolucion === devolucion_esperada)

                $display("PASS | %s", nombre);

            else begin
                $display("FAIL | %s", nombre);
                errores = errores + 1;
            end

        end

    endtask

    // ---------------------------------------
    // PRUEBAS
    // ---------------------------------------

    initial begin

        producto = 4'hA;
        entregar = 0;
        devolver = 0;
        agotados = 3'b000;

        $display("==============================");
        $display(" PRUEBAS LEDS PROYECTO 3");
        $display("==============================");

        probar("Reposo", 3'b000, 3'b000, 1'b0);

        entregar = 1;
        producto = 4'hA;
        probar("Entrega A", 3'b001, 3'b000, 1'b0);

        producto = 4'hB;
        probar("Entrega B", 3'b010, 3'b000, 1'b0);

        producto = 4'hC;
        probar("Entrega C", 3'b100, 3'b000, 1'b0);

        entregar = 0;
        agotados = 3'b001;
        probar("Agotado A", 3'b000, 3'b001, 1'b0);

        agotados = 3'b010;
        probar("Agotado B", 3'b000, 3'b010, 1'b0);

        agotados = 3'b100;
        probar("Agotado C", 3'b000, 3'b100, 1'b0);

        agotados = 3'b000;
        devolver = 1;
        probar("Devolucion", 3'b000, 3'b000, 1'b1);

        agotados = 3'b001;
        probar("Agotado y devolucion",
               3'b000, 3'b001, 1'b1);

        $display("==============================");

        if (errores == 0)
            $display("TODAS LAS PRUEBAS PASARON");
        else
            $display("TOTAL ERRORES: %0d", errores);

        $display("==============================");

        $finish;

    end

endmodule
