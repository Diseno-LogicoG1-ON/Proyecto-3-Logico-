module aritmetica_compra (
    input logic clk,
    input logic rst,
    input logic limpiar_compra,
    input logic calcular,        // Nos dice cuando guardar la cuenta.

    input logic [9:0] credito,    // Plata que se ingreso.
    input logic [9:0] precio,     // Lo que cuesta el producto.

    output logic alcanza,        // Indica si alcanza la plata.
    output logic [9:0] vuelto,
    output logic [9:0] faltante,
    output logic resultado_valido
);

    // El bit extra nos permite saber si la resta dio negativa.
    logic signed [10:0] diferencia;

    // Agregamos un cero para que credito y precio entren como positivos.
    // En este proyecto si podemos usar el signo de resta.
    always_comb begin
        diferencia = $signed({1'b0, credito})
                   - $signed({1'b0, precio});
    end

    always_ff @(posedge clk) begin

        // Si reiniciamos o limpiamos, borramos lo que habia.
        if (rst || limpiar_compra) begin
            alcanza          <= 1'b0;
            vuelto           <= 10'd0;
            faltante         <= 10'd0;
            resultado_valido <= 1'b0;
        end else begin

            // Si no hacemos una cuenta, no avisamos un resultado nuevo.
            resultado_valido <= 1'b0;

            if (calcular) begin

                // Revisamos el signo, sin comparar credito con precio.
                if (diferencia[10] == 1'b1) begin

                    // Dio negativo, entonces no alcanza.
                    alcanza <= 1'b0;
                    vuelto  <= 10'd0;

                    // Quitamos el signo para saber cuanto falta.
                    // Por ejemplo, si dio -100, guardamos 100.
                    faltante <= -diferencia;
                end else begin

                    // Dio cero o positivo, entonces si alcanza.
                    alcanza  <= 1'b1;
                    vuelto   <= diferencia[9:0];
                    faltante <= 10'd0;
                end

                // Los resultados quedan listos despues de este flanco.
                resultado_valido <= 1'b1;
            end

            // Sin una cuenta nueva, los montos se quedan guardados.
        end
    end

endmodule