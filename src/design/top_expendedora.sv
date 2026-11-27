module top_expendedora #(
    parameter integer DB_N = 21,
    parameter integer REFRESH_N = 18
)(
    input logic clk,
    input logic reset,   // S1 fisico, activo en bajo

    input logic [1:0] PROD_SEL,
    input logic [2:0] IN_COINS,
    input logic DISP_SEL,

    input logic START,
    input logic RESTART,

    output logic [3:0] dig_sel,
    output logic [6:0] seg,

    output logic [2:0] led_entrega,
    output logic [2:0] led_agotado,
    output logic led_devolucion
);

    // ------------------------------------------
    // RESET
    // ------------------------------------------

    logic rst;
    logic n_reset;

    assign n_reset = reset;
    assign rst = ~reset;

    // ------------------------------------------
    // BOTONES
    // ------------------------------------------

    logic start_pulso;
    logic restart_pulso;

    control_botones #(
        .N(DB_N)
    ) u_botones (
        .clk(clk),
        .n_reset(n_reset),
        .START(START),
        .RESTART(RESTART),
        .start_pulso(start_pulso),
        .restart_pulso(restart_pulso)
    );

    // ------------------------------------------
    // CAPTURA DE ENTRADAS
    // ------------------------------------------

    logic [1:0] producto_reg;
    logic [2:0] monedas_reg;
    logic inicio_fsm;

    captura_entradas u_entradas (
        .clk(clk),
        .n_reset(n_reset),
        .PROD_SEL(PROD_SEL),
        .IN_COINS(IN_COINS),
        .start_pulso(start_pulso),
        .producto_reg(producto_reg),
        .monedas_reg(monedas_reg),
        .inicio_fsm(inicio_fsm)
    );

    // ------------------------------------------
    // NUCLEO DE OSCAR
    // ------------------------------------------

    logic [3:0] producto_compra;
    logic [9:0] credito_compra;
    logic [9:0] resultado_compra;
    logic [1:0] modo_nucleo;

    logic entregar;
    logic devolver;
    logic [2:0] agotados;
    logic [7:0] estado_debug;

    nucleo_oscar u_nucleo (
        .clk(clk),
        .rst(rst),
        .start(inicio_fsm),
        .restart(restart_pulso),
        .producto_sel(producto_reg),
        .cantidad_monedas(monedas_reg),

        .producto(producto_compra),
        .credito(credito_compra),
        .resultado(resultado_compra),
        .modo(modo_nucleo),
        .entregar(entregar),
        .devolver(devolver),
        .agotados(agotados),
        .estado_debug(estado_debug)
    );

    // ------------------------------------------
    // SINCRONIZACION DE LOS DIP-SWITCHES
    // PARA LA VISTA PREVIA DEL DISPLAY
    // ------------------------------------------

    logic [1:0] prod_ff1, prod_ff2;
    logic [2:0] coins_ff1, coins_ff2;
    logic disp_ff1, disp_ff2;

    always_ff @(posedge clk) begin
        if (rst) begin
            prod_ff1  <= 2'b00;
            prod_ff2  <= 2'b00;
            coins_ff1 <= 3'b000;
            coins_ff2 <= 3'b000;
            disp_ff1  <= 1'b0;
            disp_ff2  <= 1'b0;
        end else begin
            prod_ff1  <= PROD_SEL;
            prod_ff2  <= prod_ff1;

            coins_ff1 <= IN_COINS;
            coins_ff2 <= coins_ff1;

            disp_ff1 <= DISP_SEL;
            disp_ff2 <= disp_ff1;
        end
    end

    // ------------------------------------------
    // CONVERSION DEL PRODUCTO A A, B O C
    // ------------------------------------------

    logic [3:0] producto_previo;
    logic [9:0] credito_previo;

    always_comb begin
        case (prod_ff2)
            2'b00: producto_previo = 4'hA;
            2'b01: producto_previo = 4'hB;
            2'b10: producto_previo = 4'hC;
            default: producto_previo = 4'hF;
        endcase
    end

    assign credito_previo = coins_ff2 * 10'd100;

    // ------------------------------------------
    // SELECCION DE VISUALIZACION
    // ------------------------------------------

    logic [1:0] modo_display;
    logic [3:0] producto_display;
    logic [9:0] credito_display;

    always_comb begin

        modo_display = 2'b11;
        producto_display = producto_compra;
        credito_display = credito_compra;

        // Al finalizar, mostrar resultado.
        if (entregar || devolver) begin
            modo_display = 2'b10;
        end

        // Vista previa mientras esta en REPOSO.
        else if (estado_debug == 8'b00000001) begin

            producto_display = producto_previo;
            credito_display = credito_previo;

            if (disp_ff2)
                modo_display = 2'b01;
            else if (prod_ff2 != 2'b11)
                modo_display = 2'b00;
        end

    end

    // ------------------------------------------
    // SALIDAS DE NATHAN
    // ------------------------------------------

    salidas_top #(
        .REFRESH_N(REFRESH_N)
    ) u_salidas (
        .clk(clk),
        .reset(rst),

        .modo(modo_display),
        .producto(producto_display),
        .credito(credito_display),
        .resultado(resultado_compra),

        .entregar(entregar),
        .devolver(devolver),
        .agotados(agotados),

        .dig_sel(dig_sel),
        .seg(seg),

        .led_entrega(led_entrega),
        .led_agotado(led_agotado),
        .led_devolucion(led_devolucion)
    );

endmodule
