`timescale 1ns/1ps

module uart_top #(
    parameter integer CLK_FREQ  = 50000000,
    parameter integer BAUD_RATE = 9600,
    parameter integer DATA_WIDTH = 8,
    parameter [1:0] PARITY_MODE = 2'd1
)(
    input  wire                  clk,
    input  wire                  rst_n,

    input  wire                  tx_start,
    input  wire [DATA_WIDTH-1:0] tx_data,
    output wire                  tx,
    output wire                  tx_busy,
    output wire                  tx_done,

    input  wire                  rx,
    output wire [DATA_WIDTH-1:0] rx_data,
    output wire                  rx_valid,
    output wire                  rx_busy,
    output wire                  parity_error,
    output wire                  framing_error
);

    wire baud_tick;

    baud_gen #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_gen_inst (
        .clk(clk),
        .rst_n(rst_n),
        .baud_tick(baud_tick)
    );

    uart_tx #(
        .DATA_WIDTH(DATA_WIDTH),
        .PARITY_MODE(PARITY_MODE)
    ) uart_tx_inst (
        .clk(clk),
        .rst_n(rst_n),
        .baud_tick(baud_tick),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    uart_rx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .DATA_WIDTH(DATA_WIDTH),
        .PARITY_MODE(PARITY_MODE)
    ) uart_rx_inst (
        .clk(clk),
        .rst_n(rst_n),
        .rx(rx),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_busy(rx_busy),
        .parity_error(parity_error),
        .framing_error(framing_error)
    );

endmodule
