`timescale 1ns/1ps

module uart_rx #(
    parameter integer CLK_FREQ  = 50000000,
    parameter integer BAUD_RATE = 9600,
    parameter integer DATA_WIDTH = 8,
    parameter [1:0] PARITY_MODE = 2'd1
)(
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  rx,
    output reg  [DATA_WIDTH-1:0] rx_data,
    output reg                   rx_valid,
    output wire                  rx_busy,
    output reg                   parity_error,
    output reg                   framing_error
);

    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
    localparam integer HALF_BIT     = CLKS_PER_BIT / 2;

    localparam [2:0] IDLE   = 3'd0,
                     START  = 3'd1,
                     DATA   = 3'd2,
                     PARITY = 3'd3,
                     STOP   = 3'd4;

    reg [2:0] state;
    reg [31:0] clk_count;
    reg [DATA_WIDTH-1:0] bit_count;
    reg [DATA_WIDTH-1:0] shift_reg;

    // Two-flop synchronizer for the asynchronous RX input.
    reg rx_sync1, rx_sync2;
    reg received_parity;

    wire calculated_parity;
    wire parity_error_comb;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end
    end

    uart_parity #(.DATA_WIDTH(DATA_WIDTH)) parity_unit (
        .data_in(shift_reg),
        .parity_in(received_parity),
        .parity_mode(PARITY_MODE),
        .parity_out(calculated_parity),
        .parity_error(parity_error_comb)
    );

    assign rx_busy = (state != IDLE);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state         <= IDLE;
            clk_count     <= 32'd0;
            bit_count     <= {DATA_WIDTH{1'b0}};
            shift_reg     <= {DATA_WIDTH{1'b0}};
            rx_data       <= {DATA_WIDTH{1'b0}};
            received_parity <= 1'b0;
            rx_valid      <= 1'b0;
            parity_error  <= 1'b0;
            framing_error <= 1'b0;
        end else begin
            rx_valid <= 1'b0;
            parity_error <= 1'b0;
            framing_error <= 1'b0;

            case (state)
                IDLE: begin
                    clk_count <= 32'd0;
                    bit_count <= {DATA_WIDTH{1'b0}};
                    if (rx_sync2 == 1'b0) begin
                        state <= START;
                    end
                end

                START: begin
                    // Sample near the middle of the start bit.
                    if (clk_count == HALF_BIT - 1) begin
                        clk_count <= 32'd0;
                        if (rx_sync2 == 1'b0) begin
                            state <= DATA;
                            bit_count <= {DATA_WIDTH{1'b0}};
                            shift_reg <= {DATA_WIDTH{1'b0}};
                        end else begin
                            // A short low glitch was detected, not a start bit.
                            state <= IDLE;
                        end
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                DATA: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 32'd0;
                        shift_reg[bit_count] <= rx_sync2;

                        if (bit_count == DATA_WIDTH - 1) begin
                            if (PARITY_MODE == 2'd0)
                                state <= STOP;
                            else
                                state <= PARITY;
                        end else begin
                            bit_count <= bit_count + 1'b1;
                        end
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                PARITY: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 32'd0;
                        received_parity <= rx_sync2;
                        state <= STOP;
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                STOP: begin
                    if (clk_count == CLKS_PER_BIT - 1) begin
                        clk_count <= 32'd0;
                        if (rx_sync2 == 1'b1) begin
                            if (PARITY_MODE == 2'd0) begin
                                rx_data <= shift_reg;
                                rx_valid <= 1'b1;
                            end else if (!parity_error_comb) begin
                                rx_data <= shift_reg;
                                rx_valid <= 1'b1;
                            end else begin
                                parity_error <= 1'b1;
                            end
                        end else begin
                            framing_error <= 1'b1;
                        end
                        state <= IDLE;
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                default: begin
                    state <= IDLE;
                    clk_count <= 32'd0;
                end
            endcase
        end
    end

endmodule
