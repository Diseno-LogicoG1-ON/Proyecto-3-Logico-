module selector_visualizacion (
    input  logic [1:0] modo,
    input  logic [9:0] credito,
    input  logic [9:0] resultado,

    output logic [9:0] valor_mostrar,
    output logic       mostrar_producto,
    output logic       apagar
);

    // ---------------------------------------
    // SELECCION DEL VALOR A MOSTRAR
    // ---------------------------------------

    always_comb begin

        // Valores iniciales
        valor_mostrar    = 10'd0;
        mostrar_producto = 1'b0;
        apagar           = 1'b0;

        case (modo)

            2'b00: begin
                // Mostrar producto A, B o C
                mostrar_producto = 1'b1;
            end

            2'b01: begin
                // Mostrar credito ingresado
                valor_mostrar = credito;
            end

            2'b10: begin
                // Mostrar vuelto o devolucion
                valor_mostrar = resultado;
            end

            default: begin
                // Apagar los displays
                apagar = 1'b1;
            end

        endcase

    end

endmodule