module sincronizador (
    input  logic clk,
    input  logic entrada,
    output logic salida
);

    logic etapa1;
    logic etapa2;

    always_ff @(posedge clk) begin
        etapa1 <= entrada;
        etapa2 <= etapa1;
    end

    assign salida = etapa2;

endmodule
