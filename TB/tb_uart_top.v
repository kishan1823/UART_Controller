`timescale 1ns/1ps

module tb_uart_top;

    localparam integer CLK_FREQ  = 50000000;
    localparam integer BAUD_RATE = 9600;
    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
    localparam [1:0] PARITY_MODE = 2'd1; // Even parity

    reg clk;
    reg rst_n;
    reg tx_start;
    reg [7:0] tx_data;
    reg rx;

    wire tx;
    wire tx_busy;
    wire tx_done;
    wire [7:0] rx_data;
    wire rx_valid;
    wire rx_busy;
    wire parity_error;
    wire framing_error;

    integer timeout_count;

    uart_top #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .DATA_WIDTH(8),
        .PARITY_MODE(PARITY_MODE)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done),
        .rx(rx),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_busy(rx_busy),
        .parity_error(parity_error),
        .framing_error(framing_error)
    );

    // 50 MHz clock: 20 ns period.
    initial begin
        clk = 1'b0;
        forever #10 clk = ~clk;
    end

    initial begin
        $dumpfile("SIM/uart_top.vcd");
        $dumpvars(0, tb_uart_top);

        rst_n = 1'b0;
        tx_start = 1'b0;
        tx_data = 8'hB2;
        timeout_count = 0;

        repeat (5) @(negedge clk);
        rst_n = 1'b1;

        // Start one transmission. The TX output is connected to RX
        // by the procedural assignment in the separate loopback process.
        @(negedge clk);
        tx_start = 1'b1;
        @(negedge clk);
        tx_start = 1'b0;

        // Wait for receiver to report a valid byte, with timeout.
        while ((rx_valid !== 1'b1) && (timeout_count < (CLKS_PER_BIT * 15))) begin
            @(negedge clk);
            timeout_count = timeout_count + 1;
        end

        if (rx_valid !== 1'b1)
            $fatal(1, "FAIL: RX timeout");

        if (rx_data !== 8'hB2)
            $fatal(1, "FAIL: Received %h, expected B2", rx_data);

        if (parity_error !== 1'b0)
            $fatal(1, "FAIL: Unexpected parity error");

        if (framing_error !== 1'b0)
            $fatal(1, "FAIL: Unexpected framing error");

        $display("PASS: UART loopback received 0x%02h", rx_data);
        $display("PASS: Even parity check");
        $display("PASS: Stop bit / framing check");

        #100;
        $finish;
    end

    // Physical loopback connection: transmitter output to receiver input.
    always @* rx = tx;

endmodule
