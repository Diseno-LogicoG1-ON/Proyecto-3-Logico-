`include "seven_seg_defs.sv"
// Modificaciones:
// 1. N configurable para simulacion y FPGA.
// 2. Codigo A representa signo negativo.
// 3. Codigo F representa display en blanco.

module disp_hex_mux #(         // f_refresh= 103Hz por digito
    parameter N = 18           // se modifica localparam por parameter para cambiar el valor de N
)(                             // en el testbench y no estar cambiandolo aqui
 
    input logic clk, reset,
    input logic [3:0] hex3, hex2, hex1, hex0, //hex digits
    input logic [3:0] dp_in, // 4 decimal points
    output logic [3:0] an, // enable 1-out-of-4 asserted low
    output logic [7:0] sseg // led segments
);

    // Contador de refresco
    logic [N-1:0] q_reg;
    logic [N-1:0] q_next;
    // Dato seleccionado por el multiplexor
    logic [3:0] hex_in;
    logic dp;

    // -----------------------------------
    // REGISTRO DEL CONTADOR
    // -----------------------------------

    // Reset sincronico: solo se atiende en el flanco del reloj.
    always_ff @(posedge clk)
        if (reset)
            q_reg <= 0;
        else
            q_reg <= q_next;
    // Incremento del contador
    assign q_next = q_reg + 1'b1;

    // -----------------------------------
    // MULTIPLEXOR Y SELECCION DE DIGITOS
    // -----------------------------------
    // This logic generates selection mux and anode control
    //  2  MSBs  of   counter   to   control   4-to-1   multiplexing  
    //  and  to generate active-low enable signal 
    always_comb begin

        case (q_reg[N-1:N-2])

            2'b00: begin            // m d c u
                an     = 4'b1110;   // 0 0 0 u
                hex_in = hex0;
                dp     = dp_in[0];
            end

            2'b01: begin
                an     = 4'b1101;  // 0 0 d 0
                hex_in = hex1;
                dp     = dp_in[1];
            end

            2'b10: begin
                an     = 4'b1011;  // 0 c 0 0
                hex_in = hex2;
                dp     = dp_in[2];
            end

            default: begin
                an     = 4'b0111;  // m 0 0 0
                hex_in = hex3;
                dp     = dp_in[3];
            end

        endcase

    end

    // -----------------------------------
    // DECODIFICADOR DE 7 SEGMENTOS
    // -----------------------------------
    // hex  to   seven-segment led   display
    // This logic implements the 7-seg decoder
    always_comb begin

        case (hex_in)

            4'h0: sseg[6:0] = `SS_0;
            4'h1: sseg[6:0] = `SS_1;
            4'h2: sseg[6:0] = `SS_2;
            4'h3: sseg[6:0] = `SS_3;
            4'h4: sseg[6:0] = `SS_4;
            4'h5: sseg[6:0] = `SS_5;
            4'h6: sseg[6:0] = `SS_6;
            4'h7: sseg[6:0] = `SS_7;
            4'h8: sseg[6:0] = `SS_8;
            4'h9: sseg[6:0] = `SS_9;

            // ADAPTACION 1
            // A= mostrar producto A
            4'hA: sseg[6:0] = `SS_A;

            // hexadecimales originales
            4'hB: sseg[6:0] = `SS_B;
            4'hC: sseg[6:0] = `SS_C;
            4'hD: sseg[6:0] = `SS_D;
            4'hE: sseg[6:0] = `SS_E;

            // ADAPTACION 2
            // F= display apagado
            default: sseg[6:0] = 7'b1111111;

        endcase

        // Punto decimal
        // Conservamos la polaridad del profesor
        sseg[7] = dp;

    end

endmodule