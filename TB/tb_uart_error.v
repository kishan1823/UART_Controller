`timescale 1ns/1ps
module tb_uart_error;
  localparam integer CLK_FREQ=160, BAUD_RATE=10, CPB=CLK_FREQ/BAUD_RATE;
  reg clk=0,rst_n=0,rx=1; wire [7:0] rx_data; wire rx_valid,rx_busy,parity_error,framing_error;
  integer i,wait_count; reg [7:0] payload; reg seen_parity, seen_framing, seen_valid;
  uart_rx #(.CLK_FREQ(CLK_FREQ),.BAUD_RATE(BAUD_RATE),.DATA_WIDTH(8),.PARITY_MODE(2'd1)) dut
    (.clk(clk),.rst_n(rst_n),.rx(rx),.rx_data(rx_data),.rx_valid(rx_valid),.rx_busy(rx_busy),.parity_error(parity_error),.framing_error(framing_error));
  always #5 clk=~clk;
  always @(posedge clk) begin
    if (!rst_n) begin seen_parity<=0; seen_framing<=0; seen_valid<=0; end
    else begin if (parity_error) seen_parity<=1; if (framing_error) seen_framing<=1; if (rx_valid) seen_valid<=1; end
  end
  task send_bit(input reg value); begin rx=value; repeat(CPB) @(negedge clk); end endtask
  task wait_result; begin wait_count=0; while(!seen_parity && !seen_framing && !seen_valid && wait_count<CPB) begin @(negedge clk); wait_count=wait_count+1; end end endtask
  task send_bad_parity; begin payload=8'hB2; send_bit(0); for(i=0;i<8;i=i+1) send_bit(payload[i]); send_bit(~(^payload)); send_bit(1); rx=1; end endtask
  task send_bad_stop; begin payload=8'h53; send_bit(0); for(i=0;i<8;i=i+1) send_bit(payload[i]); send_bit(^payload); send_bit(0); rx=1; end endtask
  initial begin
    $dumpfile("SIM/tb_uart_error.vcd"); $dumpvars(0,tb_uart_error);
    seen_parity=0; seen_framing=0; seen_valid=0;
    repeat(4) @(negedge clk); rst_n=1; repeat(4) @(negedge clk);
    send_bad_parity(); wait_result();
    if(!seen_parity || seen_valid) $fatal(1,"FAIL: incorrect parity was not rejected");
    $display("PASS: incorrect parity detected");
    repeat(4*CPB) @(negedge clk); seen_parity=0; seen_framing=0; seen_valid=0;
    send_bad_stop(); wait_result();
    if(!seen_framing || seen_valid) $fatal(1,"FAIL: low stop bit was not flagged");
    $display("PASS: framing error detected for low stop bit"); $finish;
  end
endmodule
