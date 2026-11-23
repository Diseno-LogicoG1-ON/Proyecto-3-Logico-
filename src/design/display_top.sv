module display_top #(
    parameter REFRESH_N = 18
)(
    input  logic       clk,
    input  logic       reset,
    input  logic [1:0] modo,
    input  logic [3:0] producto,
    input  logic [9:0] credito,
    input  logic [9:0] resultado,

    output logic [3:0] dig_sel,
    output logic [6:0] seg
);

    // ---------------------------------------
    // Senales internas
    // ---------------------------------------

    logic [9:0] valor_mostrar;
    logic mostrar_producto;
    logic apagar;

    logic [11:0] valor_bcd;

    logic [3:0] centenas;
    logic [3:0] decenas;
    logic [3:0] unidades;

    logic [3:0] hex3;
    logic [3:0] hex2;
    logic [3:0] hex1;
    logic [3:0] hex0;

    logic [3:0] an_original;
    logic [7:0] sseg_original;

    // ---------------------------------------
    // SELECTOR DE VISUALIZACION
    // ---------------------------------------

    selector_visualizacion u_selector (
        .modo(modo),
        .credito(credito),
        .resultado(resultado),
        .valor_mostrar(valor_mostrar),
        .mostrar_producto(mostrar_producto),
        .apagar(apagar)
    );

    // ---------------------------------------
    // CONVERSOR BINARIO A BCD
    // Codigo original
    // ---------------------------------------

    bcd_converter #(
        .N(10),
        .M(12)
    ) u_bcd (
        .input_bin(valor_mostrar),
        .output_bcd(valor_bcd)
    );

    // Separacion de los digitos BCD
    assign centenas = valor_bcd[11:8];
    assign decenas  = valor_bcd[7:4];
    assign unidades = valor_bcd[3:0];

    // ---------------------------------------
    // ADAPTACION DE LOS CUATRO DIGITOS
    // A, B, C = productos
    // F = display en blanco
    // ---------------------------------------

    always_comb begin

        // Valores iniciales
        hex3 = 4'hF;
        hex2 = 4'hF;
        hex1 = 4'hF;
        hex0 = 4'hF;

        if (apagar) begin
            // Todos los digitos apagados
        end

        else if (mostrar_producto) begin
            // Mostrar producto en el extremo derecho
            hex0 = producto;
        end

        else begin
            // Mostrar monto en decimal

            if (centenas != 4'd0)
                hex2 = centenas;

            if (centenas != 4'd0 ||
                decenas != 4'd0)
                hex1 = decenas;

            // Unidades siempre visibles
            hex0 = unidades;
        end

    end

    // ---------------------------------------
    // MULTIPLEXOR ORIGINAL
    // ---------------------------------------

    disp_hex_mux #(
        .N(REFRESH_N)
    ) u_mux (
        .clk(clk),
        .reset(reset),

        .hex3(hex3),
        .hex2(hex2),
        .hex1(hex1),
        .hex0(hex0),

        .dp_in(4'b1111),

        .an(an_original),
        .sseg(sseg_original)
    );

    // ---------------------------------------
    // ADAPTACION DE POLARIDAD
    // Display catdo comun + NPN
    // ---------------------------------------

    always_ff @(posedge clk) begin
        if (reset) begin
            dig_sel <= 4'b0000;
            seg     <= 7'b0000000;
        end else begin
            dig_sel <= ~an_original;
            seg     <= ~sseg_original[6:0];
        end
    end

endmodule