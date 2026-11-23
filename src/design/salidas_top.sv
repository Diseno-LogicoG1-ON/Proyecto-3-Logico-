module salidas_top #(
    parameter REFRESH_N = 18
)(
    input  logic       clk,
    input  logic       reset,

    // Entradas de visualizacion
    input  logic [1:0] modo,
    input  logic [3:0] producto,
    input  logic [9:0] credito,
    input  logic [9:0] resultado,

    // Entradas para los LEDs
    input  logic       entregar,
    input  logic       devolver,
    input  logic [2:0] agotados,

    // Salidas del display
    output logic [3:0] dig_sel,
    output logic [6:0] seg,

    // Salidas de los LEDs
    output logic [2:0] led_entrega,
    output logic [2:0] led_agotado,
    output logic       led_devolucion
);

    // ---------------------------------------
    // MODULO DE VISUALIZACION
    // ---------------------------------------

    display_top #(
        .REFRESH_N(REFRESH_N)
    ) u_display (
        .clk(clk),
        .reset(reset),
        .modo(modo),
        .producto(producto),
        .credito(credito),
        .resultado(resultado),
        .dig_sel(dig_sel),
        .seg(seg)
    );

    // ---------------------------------------
    // MODULO DE LEDS
    // ---------------------------------------

    leds_estado u_leds (
        .producto(producto),
        .entregar(entregar),
        .devolver(devolver),
        .agotados(agotados),
        .led_entrega(led_entrega),
        .led_agotado(led_agotado),
        .led_devolucion(led_devolucion)
    );

endmodule