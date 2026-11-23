module leds_estado (
    input  logic [3:0] producto,
    input  logic       entregar,
    input  logic       devolver,
    input  logic [2:0] agotados,

    output logic [2:0] led_entrega,
    output logic [2:0] led_agotado,
    output logic       led_devolucion
);

    // ---------------------------------------
    // CONTROL DE LOS LEDS
    // ---------------------------------------

    always_comb begin

        // Valores iniciales
        led_entrega    = 3'b000;
        led_agotado    = agotados;
        led_devolucion = devolver;

        // Indicar el producto entregado
        if (entregar) begin

            case (producto)

                4'hA: led_entrega = 3'b001;

                4'hB: led_entrega = 3'b010;

                4'hC: led_entrega = 3'b100;

                default: led_entrega = 3'b000;

            endcase

        end

    end

endmodule