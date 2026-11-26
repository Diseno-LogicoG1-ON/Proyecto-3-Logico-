
module generador_pulsos #(
    parameter integer CLK_HZ     = 27_000_000,
    parameter integer BARRIDO_HZ = 1_000
)(
    input  logic clk,
    input  logic rst,
    output logic pulso_barrido
);

    localparam integer CICLOS_POR_PULSO =
        CLK_HZ / BARRIDO_HZ;

    localparam integer ANCHO_CONTADOR =
        (CICLOS_POR_PULSO <= 1) ? 1 :
        $clog2(CICLOS_POR_PULSO);

    logic [ANCHO_CONTADOR-1:0] contador;

    always_ff @(posedge clk) begin

        if (rst) begin
            contador      <= '0;
            pulso_barrido <= 1'b0;
        end

        else if (contador == CICLOS_POR_PULSO - 1) begin
            contador      <= '0;
            pulso_barrido <= 1'b1;
        end

        else begin
            contador      <= contador + 1'b1;
            pulso_barrido <= 1'b0;
        end

    end

endmodule
