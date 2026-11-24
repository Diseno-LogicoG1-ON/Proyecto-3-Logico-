module inventario (
    input logic clk,
    input logic rst,             // Vuelve a poner 3 unidades de cada producto.
    input logic descontar,       // La FSM lo activa cuando se entrega uno.
    input logic [3:0] producto,   // Codigo A, B o C de la compra guardada.

    output logic [1:0] cantidad_a,
    output logic [1:0] cantidad_b,
    output logic [1:0] cantidad_c,

    output logic disponible,     // Dice si queda del producto seleccionado.
    output logic [2:0] agotados   // Un bit por producto, para los LEDs.
);

    // Guardamos las cantidades con el reloj.
    always_ff @(posedge clk) begin

        // Solo el reset global vuelve a llenar el inventario.
        if (rst) begin
            cantidad_a <= 2'd3;
            cantidad_b <= 2'd3;
            cantidad_c <= 2'd3;
        end else if (descontar) begin

            // Quitamos una unidad del producto que se entrego.
            case (producto)

                4'hA: begin
                    if (cantidad_a != 2'd0)
                        cantidad_a <= cantidad_a - 2'd1;
                end

                4'hB: begin
                    if (cantidad_b != 2'd0)
                        cantidad_b <= cantidad_b - 2'd1;
                end

                4'hC: begin
                    if (cantidad_c != 2'd0)
                        cantidad_c <= cantidad_c - 2'd1;
                end

                default: begin
                    // Si el producto no es valido, no cambiamos nada.
                end
            endcase
        end

        // Si no hay entrega, las cantidades se quedan como estaban.
    end

    // Revisamos si queda del producto seleccionado.
    always_comb begin
        disponible = 1'b0;

        case (producto)
            4'hA: disponible = (cantidad_a != 2'd0);
            4'hB: disponible = (cantidad_b != 2'd0);
            4'hC: disponible = (cantidad_c != 2'd0);

            default: disponible = 1'b0;
        endcase

        // Cada bit se enciende cuando ese producto llega a cero.
        agotados[0] = (cantidad_a == 2'd0);
        agotados[1] = (cantidad_b == 2'd0);
        agotados[2] = (cantidad_c == 2'd0);
    end

endmodule