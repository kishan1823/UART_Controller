`timescale 1ns/1ps
module tb_uart_parity;
  reg [7:0] data_in; reg parity_in; reg [1:0] parity_mode;
  wire parity_out, parity_error; integer i;
  uart_parity #(.DATA_WIDTH(8)) dut(data_in,parity_in,parity_mode,parity_out,parity_error);
  initial begin
    $dumpfile("SIM/tb_uart_parity.vcd"); $dumpvars(0,tb_uart_parity);
    parity_mode=1;
    for(i=0;i<256;i=i+1) begin
      data_in=i; #1; parity_in=^data_in; #1;
      if(parity_out!== (^data_in) || parity_error!==0) $fatal(1,"FAIL even parity data=%h",data_in);
      parity_in=~(^data_in); #1;
      if(parity_error!==1) $fatal(1,"FAIL even parity error detection data=%h",data_in);
    end
    parity_mode=2;
    for(i=0;i<256;i=i+1) begin
      data_in=i; #1; parity_in=~(^data_in); #1;
      if(parity_out!== (~^data_in) || parity_error!==0) $fatal(1,"FAIL odd parity data=%h",data_in);
      parity_in=^data_in; #1;
      if(parity_error!==1) $fatal(1,"FAIL odd parity error detection data=%h",data_in);
    end
    parity_mode=0; data_in=8'hA5; parity_in=1'b1; #1;
    if(parity_out!==0 || parity_error!==0) $fatal(1,"FAIL no-parity mode");
    $display("PASS: parity generation/error comparison for all 256 data values (even and odd)");
    $display("PASS: no-parity mode disables parity error"); $finish;
  end
endmodule
