module control_botones #(
    parameter N = 21
)(
    input  logic clk,
    input  logic n_reset,
    input  logic START,
    input  logic RESTART,

    output logic start_pulso,
    output logic restart_pulso
);

    // Salidas limpias de los Debouncers
    logic start_limpio;
    logic restart_limpio;

    // Debouncer para START
    DeBounce #(.N(N)) DB_START (
        .clk(clk),
        .n_reset(n_reset),
        .button_in(START),
        .DB_out(start_limpio)
    );

    // Debouncer para RESTART
    DeBounce #(.N(N)) DB_RESTART (
        .clk(clk),
        .n_reset(n_reset),
        .button_in(RESTART),
        .DB_out(restart_limpio)
    );

    // Detector de flanco de START
    detector_flanco DF_START (
        .clk(clk),
        .n_reset(n_reset),
        .entrada(start_limpio),
        .pulso(start_pulso)
    );

    // Detector de flanco de RESTART
    detector_flanco DF_RESTART (
        .clk(clk),
        .n_reset(n_reset),
        .entrada(restart_limpio),
        .pulso(restart_pulso)
    );

endmodule
