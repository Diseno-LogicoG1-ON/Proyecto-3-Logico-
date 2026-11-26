module captura_entradas (
    input  logic clk,
    input  logic n_reset,

    input  logic [1:0] PROD_SEL,
    input  logic [2:0] IN_COINS,

    input  logic start_pulso,

    output logic [1:0] producto_reg,
    output logic [2:0] monedas_reg,
    output logic inicio_fsm
);

    // Primera etapa de sincronizacion
    logic [1:0] prod_ff1;
    logic [2:0] coins_ff1;

    // Segunda etapa de sincronizacion
    logic [1:0] prod_ff2;
    logic [2:0] coins_ff2;

    // Sincronizacion de los DIP-switches
    always_ff @(posedge clk) begin
        if (!n_reset) begin
            prod_ff1  <= 2'b00;
            prod_ff2  <= 2'b00;
            coins_ff1 <= 3'b000;
            coins_ff2 <= 3'b000;
        end
        else begin
            prod_ff1  <= PROD_SEL;
            prod_ff2  <= prod_ff1;

            coins_ff1 <= IN_COINS;
            coins_ff2 <= coins_ff1;
        end
    end

    // Captura de los datos
    always_ff @(posedge clk) begin
        if (!n_reset) begin
            producto_reg <= 2'b00;
            monedas_reg  <= 3'b000;
            inicio_fsm   <= 1'b0;
        end
        else begin
            inicio_fsm <= start_pulso;

            if (start_pulso) begin
                producto_reg <= prod_ff2;
                monedas_reg  <= coins_ff2;
            end
        end
    end

endmodule
