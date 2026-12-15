`timescale 1ns/1ps

module uart_tx #(
    parameter integer DATA_WIDTH = 8,
    parameter [1:0] PARITY_MODE = 2'd1
)(
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  baud_tick,
    input  wire                  tx_start,
    input  wire [DATA_WIDTH-1:0] tx_data,
    output reg                   tx,
    output wire                  tx_busy,
    output reg                   tx_done
);

    localparam [2:0] IDLE   = 3'd0,
                     START  = 3'd1,
                     DATA   = 3'd2,
                     PARITY = 3'd3,
                     STOP   = 3'd4;

    reg [2:0] state;
    reg [DATA_WIDTH-1:0] shift_reg;
    reg [DATA_WIDTH-1:0] bit_count;
    reg parity_reg;
    wire parity_value;
    wire parity_error_unused;

    // Calculate parity from the original input byte, then save it
    // when the byte is accepted. The shift register changes during TX.
    uart_parity #(.DATA_WIDTH(DATA_WIDTH)) parity_unit (
        .data_in(tx_data),
        .parity_in(1'b0),
        .parity_mode(PARITY_MODE),
        .parity_out(parity_value),
        .parity_error(parity_error_unused)
    );

    assign tx_busy = (state != IDLE);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state     <= IDLE;
            shift_reg <= {DATA_WIDTH{1'b0}};
            bit_count <= {DATA_WIDTH{1'b0}};
            parity_reg <= 1'b0;
            tx        <= 1'b1;
            tx_done   <= 1'b0;
        end else begin
            tx_done <= 1'b0;

            case (state)
                IDLE: begin
                    tx <= 1'b1;
                    if (tx_start) begin
                        shift_reg <= tx_data;
                        parity_reg <= parity_value;
                        bit_count <= {DATA_WIDTH{1'b0}};
                        state <= START;
                    end
                end

                START: begin
                    if (baud_tick) begin
                        tx <= 1'b0;
                        state <= DATA;
                    end
                end

                DATA: begin
                    if (baud_tick) begin
                        tx <= shift_reg[0];
                        shift_reg <= shift_reg >> 1;

                        if (bit_count == DATA_WIDTH - 1) begin
                            if (PARITY_MODE == 2'd0)
                                state <= STOP;
                            else
                                state <= PARITY;
                        end else begin
                            bit_count <= bit_count + 1'b1;
                        end
                    end
                end

                PARITY: begin
                    if (baud_tick) begin
                        tx <= parity_reg;
                        state <= STOP;
                    end
                end

                STOP: begin
                    if (baud_tick) begin
                        tx <= 1'b1;
                        state <= IDLE;
                        tx_done <= 1'b1;
                    end
                end

                default: begin
                    state <= IDLE;
                    tx <= 1'b1;
                end
            endcase
        end
    end

endmodule
