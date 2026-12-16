`timescale 1ns/1ps
module tb_uart_tx #(parameter [1:0] PARITY_MODE=2'd1);
  reg clk=0,rst_n=0,baud_tick=0,tx_start=0; reg [7:0] tx_data=8'hB2;
  wire tx,tx_busy,tx_done; reg expected_parity; integer i;
  uart_tx #(.DATA_WIDTH(8),.PARITY_MODE(PARITY_MODE)) dut
    (.clk(clk),.rst_n(rst_n),.baud_tick(baud_tick),.tx_start(tx_start),.tx_data(tx_data),.tx(tx),.tx_busy(tx_busy),.tx_done(tx_done));
  always #5 clk=~clk;
  task tick; begin @(negedge clk); baud_tick=1; @(posedge clk); #1; baud_tick=0; end endtask
  initial begin
    $dumpfile("SIM/tb_uart_tx.vcd"); $dumpvars(0,tb_uart_tx);
    repeat(3) @(negedge clk); rst_n=1; @(negedge clk); tx_start=1;
    @(posedge clk); #1; tx_start=0;
    if(tx_busy!==1) $fatal(1,"FAIL: TX did not become busy");
    tick(); if(tx!==0) $fatal(1,"FAIL: start bit not low");
    for(i=0;i<8;i=i+1) begin
      tick(); if(tx!==tx_data[i]) $fatal(1,"FAIL: data bit %0d expected %b got %b",i,tx_data[i],tx);
    end
    if(PARITY_MODE==1) begin expected_parity=^tx_data; tick(); if(tx!==expected_parity) $fatal(1,"FAIL: even parity bit"); end
    else if(PARITY_MODE==2) begin expected_parity=~^tx_data; tick(); if(tx!==expected_parity) $fatal(1,"FAIL: odd parity bit"); end
    tick(); if(tx!==1) $fatal(1,"FAIL: stop bit not high");
    if(tx_done!==1 || tx_busy!==0) $fatal(1,"FAIL: tx_done/tx_busy completion status");
    $display("PASS: TX frame data order, start/stop and selected parity mode %0d",PARITY_MODE); $finish;
  end
endmodule
