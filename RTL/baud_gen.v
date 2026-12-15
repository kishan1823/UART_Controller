`timescale 1ns/1ps

module baud_gen #(
    parameter integer CLK_FREQ  = 50000000,
    parameter integer BAUD_RATE = 9600
)(
    input  wire clk,
    input  wire rst_n,
    output reg  baud_tick
);

    localparam integer DIVISOR = CLK_FREQ / BAUD_RATE;
    reg [31:0] counter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter   <= 32'd0;
            baud_tick <= 1'b0;
        end else begin
            if (counter == DIVISOR - 1) begin
                counter   <= 32'd0;
                baud_tick <= 1'b1;
            end else begin
                counter   <= counter + 1'b1;
                baud_tick <= 1'b0;
            end
        end
    end

endmodule
