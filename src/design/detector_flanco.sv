module detector_flanco (
    input  logic clk,
    input  logic n_reset,
    input  logic entrada,
    output logic pulso
);

    logic entrada_anterior;

    always_ff @(posedge clk) begin
        if (!n_reset)
            entrada_anterior <= 1'b0;
        else
            entrada_anterior <= entrada;
    end

    assign pulso = entrada & ~entrada_anterior;

endmodule