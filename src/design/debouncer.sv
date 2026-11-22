`timescale 1 ns / 100 ps
module DeBounce
    (
    input  logic clk, n_reset, button_in,      // inputs
    output logic DB_out                       // output
    );

//// ---------------- internal constants --------------
// Supposing a 27 MHz clock, such as that in the TangNano
// T= (2^N)/Fclk
// We can check when a counter of N size reaches the top count,
// but to avoid using a magnitude comparator we instead
// calculate what would be the required N-1 count to reach the desired
// debouncing period, and would check for the MSB bit of the N-bit counter
// becoming "1". So, we use instead this formula
// T= [2^(N-1)]/Fclk
   parameter N = 21 ;      // (2^ (21-1) )/ 27 MHz = 39 ms debounce time
//
// Uncomment this N for real debouncing and comment following N definition
  //parameter N = 10 ;      // Using N=10 to shorten simulation

////---------------- internal variables ---------------
    logic [N-1 : 0] q_reg;                  // timing regs
    logic [N-1 : 0] q_next;
    logic DFF1, DFF2;                       // input flip-flops
    logic q_add;                            // control flags
    logic q_reset;
//// ----------------------------------------------------------

////continuous assignment for counter control
    assign q_reset = (DFF1 ^ DFF2);
    assign q_add = ~(q_reg[N-1]);

//// combo counter to manage q_next
    always_comb
        begin
            case({q_reset, q_add})
                2'b00 :
                        q_next = q_reg;
                2'b01 :
                        q_next = q_reg + 1;
                default :
                        q_next = {N{1'b0}};
            endcase
        end

//// Flip flop inputs and q_reg update
    always_ff @(posedge clk)
        begin
            if(n_reset == 1'b0)
                begin
                    DFF1 <= 1'b0;
                    DFF2 <= 1'b0;
                    q_reg <= {N{1'b0}};
                end
            else
                begin
                    DFF1 <= button_in;
                    DFF2 <= DFF1;
                    q_reg <= q_next;
                end
        end

//// counter control
    always_ff @(posedge clk)
        begin
            // Prioridad de reset, tambien para el registro de salida.
            if (n_reset == 1'b0)
                DB_out <= 1'b0;
            else if(q_reg[N-1] == 1'b1)
                DB_out <= DFF2;
            else
                DB_out <= DB_out;
        end

endmodule
