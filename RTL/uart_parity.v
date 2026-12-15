`timescale 1ns/1ps

// PARITY_MODE:
// 0 = no parity
// 1 = even parity
// 2 = odd parity
module uart_parity #(
    parameter integer DATA_WIDTH = 8
)(
    input  wire [DATA_WIDTH-1:0] data_in,
    input  wire                  parity_in,
    input  wire [1:0]            parity_mode,
    output reg                   parity_out,
    output wire                  parity_error
);

    always @* begin
        case (parity_mode)
            2'd1: parity_out = ^data_in;   // Even parity
            2'd2: parity_out = ~^data_in;  // Odd parity
            default: parity_out = 1'b0;    // Unused in no-parity mode
        endcase
    end

    assign parity_error =
        (parity_mode == 2'd0) ? 1'b0 : (parity_in != parity_out);

endmodule
