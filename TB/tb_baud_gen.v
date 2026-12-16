`timescale 1ns/1ps
module tb_baud_gen;
  localparam integer CLK_FREQ=160, BAUD_RATE=10, DIVISOR=CLK_FREQ/BAUD_RATE;
  reg clk=0, rst_n=0; wire baud_tick; integer cycle, tick_count, last_tick;
  baud_gen #(.CLK_FREQ(CLK_FREQ), .BAUD_RATE(BAUD_RATE)) dut
    (.clk(clk), .rst_n(rst_n), .baud_tick(baud_tick));
  always #5 clk=~clk;
  initial begin
    $dumpfile("SIM/tb_baud_gen.vcd"); $dumpvars(0,tb_baud_gen);
    cycle=0; tick_count=0; last_tick=-1;
    repeat(3) @(negedge clk); rst_n=1;
    repeat(3*DIVISOR+2) begin
      @(posedge clk); #1; cycle=cycle+1;
      if (baud_tick) begin
        if (tick_count>0 && cycle-last_tick!=DIVISOR)
          $fatal(1,"FAIL: tick spacing %0d, expected %0d",cycle-last_tick,DIVISOR);
        tick_count=tick_count+1; last_tick=cycle;
      end
    end
    if(tick_count<3) $fatal(1,"FAIL: too few baud ticks (%0d)",tick_count);
    $display("PASS: baud_tick is one clock wide and repeats every %0d clocks",DIVISOR);
    $finish;
  end
endmodule
