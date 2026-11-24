module registros_compra (
    input logic clk,
    input logic rst,
    input logic limpiar_compra,
    input logic cargar_compra,

    // 00 es A, 01 es B y 10 es C.
    // El 11 no lo usamos.
    input logic [1:0] producto_sel,

    // Cantidad de monedas de 100 que se ingresaron.
    input logic [2:0] cantidad_monedas,

    output logic [3:0] producto,
    output logic [9:0] precio,
    output logic [9:0] credito
);

    always_ff @(posedge clk) begin

        // Borramos los datos de la compra anterior.
        if (rst || limpiar_compra) begin
            producto <= 4'd0;
            precio   <= 10'd0;
            credito  <= 10'd0;
        end

        // Guardamos los datos si el producto es valido.
        else if (cargar_compra && (producto_sel != 2'b11)) begin

            // Guardamos el producto y su precio.
            case (producto_sel)

                2'b00: begin
                    producto <= 4'hA;
                    precio   <= 10'd150;
                end

                2'b01: begin
                    producto <= 4'hB;
                    precio   <= 10'd275;
                end

                2'b10: begin
                    producto <= 4'hC;
                    precio   <= 10'd400;
                end

                default: begin
                    // Dejamos lo que ya teniamos.
                end

            endcase

            // Guardamos la plata que se ingreso.
            case (cantidad_monedas)
                3'd0: credito <= 10'd0;
                3'd1: credito <= 10'd100;
                3'd2: credito <= 10'd200;
                3'd3: credito <= 10'd300;
                3'd4: credito <= 10'd400;
                3'd5: credito <= 10'd500;
                3'd6: credito <= 10'd600;
                3'd7: credito <= 10'd700;
                default: credito <= 10'd0;
            endcase

        end

        // Si no cargamos ni borramos, mantenemos los datos.
    end

endmodule