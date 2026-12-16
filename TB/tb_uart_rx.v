`timescale 1ns/1ps
module tb_uart_rx #(parameter [1:0] PARITY_MODE=2'd1);
  localparam integer CLK_FREQ=160, BAUD_RATE=10, CPB=CLK_FREQ/BAUD_RATE;
  reg clk=0,rst_n=0,rx=1; wire [7:0] rx_data; wire rx_valid,rx_busy,parity_error,framing_error;
  reg [7:0] payload; reg pbit; integer i,wait_count; reg seen_valid, seen_parity, seen_framing;
  uart_rx #(.CLK_FREQ(CLK_FREQ),.BAUD_RATE(BAUD_RATE),.DATA_WIDTH(8),.PARITY_MODE(PARITY_MODE)) dut
    (.clk(clk),.rst_n(rst_n),.rx(rx),.rx_data(rx_data),.rx_valid(rx_valid),.rx_busy(rx_busy),.parity_error(parity_error),.framing_error(framing_error));
  always #5 clk=~clk;
  always @(posedge clk) begin
    if (!rst_n) begin seen_valid<=0; seen_parity<=0; seen_framing<=0; end
    else begin if (rx_valid) seen_valid<=1; if (parity_error) seen_parity<=1; if (framing_error) seen_framing<=1; end
  end
  task send_bit(input reg value); begin rx=value; repeat(CPB) @(negedge clk); end endtask
  task send_frame(input [7:0] value); begin
    send_bit(0); for(i=0;i<8;i=i+1) send_bit(value[i]);
    if(PARITY_MODE==1) send_bit(^value); else if(PARITY_MODE==2) send_bit(~^value);
    send_bit(1); rx=1;
  end endtask
  initial begin
    $dumpfile("SIM/tb_uart_rx.vcd"); $dumpvars(0,tb_uart_rx);
    seen_valid=0; seen_parity=0; seen_framing=0; payload=8'hB2; repeat(4) @(negedge clk); rst_n=1; repeat(4) @(negedge clk);
    send_frame(payload); wait_count=0;
    while(seen_valid!==1 && wait_count<CPB) begin @(negedge clk); wait_count=wait_count+1; end
    if(seen_valid!==1 || rx_data!==payload) $fatal(1,"FAIL: RX did not recover expected byte; data=%h",rx_data);
    if(parity_error!==0 || framing_error!==0) $fatal(1,"FAIL: unexpected RX error flags");
    $display("PASS: RX reconstructed 0x%02h in parity mode %0d",rx_data,PARITY_MODE); $finish;
  end
endmodule
