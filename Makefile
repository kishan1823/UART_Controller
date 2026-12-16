IVERILOG = iverilog
VVP = vvp
RTL = RTL/baud_gen.v RTL/uart_parity.v RTL/uart_tx.v RTL/uart_rx.v RTL/uart_top.v

.PHONY: all run run-baud run-parity run-tx-even run-tx-odd run-tx-none run-rx-even run-rx-odd run-rx-none run-errors run-top clean
all: run
run: run-baud run-parity run-tx-even run-tx-odd run-tx-none run-rx-even run-rx-odd run-rx-none run-errors run-top

run-baud:
	mkdir -p SIM
	$(IVERILOG) -g2012 -s tb_baud_gen -o SIM/tb_baud_gen $(RTL) TB/tb_baud_gen.v
	$(VVP) SIM/tb_baud_gen
run-parity:
	mkdir -p SIM
	$(IVERILOG) -g2012 -s tb_uart_parity -o SIM/tb_uart_parity RTL/uart_parity.v TB/tb_uart_parity.v
	$(VVP) SIM/tb_uart_parity
run-tx-even:
	$(IVERILOG) -g2012 -s tb_uart_tx -Ptb_uart_tx.PARITY_MODE=1 -o SIM/tb_uart_tx_even $(RTL) TB/tb_uart_tx.v
	$(VVP) SIM/tb_uart_tx_even
run-tx-odd:
	$(IVERILOG) -g2012 -s tb_uart_tx -Ptb_uart_tx.PARITY_MODE=2 -o SIM/tb_uart_tx_odd $(RTL) TB/tb_uart_tx.v
	$(VVP) SIM/tb_uart_tx_odd
run-tx-none:
	$(IVERILOG) -g2012 -s tb_uart_tx -Ptb_uart_tx.PARITY_MODE=0 -o SIM/tb_uart_tx_none $(RTL) TB/tb_uart_tx.v
	$(VVP) SIM/tb_uart_tx_none
run-rx-even:
	$(IVERILOG) -g2012 -s tb_uart_rx -Ptb_uart_rx.PARITY_MODE=1 -o SIM/tb_uart_rx_even $(RTL) TB/tb_uart_rx.v
	$(VVP) SIM/tb_uart_rx_even
run-rx-odd:
	$(IVERILOG) -g2012 -s tb_uart_rx -Ptb_uart_rx.PARITY_MODE=2 -o SIM/tb_uart_rx_odd $(RTL) TB/tb_uart_rx.v
	$(VVP) SIM/tb_uart_rx_odd
run-rx-none:
	$(IVERILOG) -g2012 -s tb_uart_rx -Ptb_uart_rx.PARITY_MODE=0 -o SIM/tb_uart_rx_none $(RTL) TB/tb_uart_rx.v
	$(VVP) SIM/tb_uart_rx_none
run-errors:
	$(IVERILOG) -g2012 -s tb_uart_error -o SIM/tb_uart_error $(RTL) TB/tb_uart_error.v
	$(VVP) SIM/tb_uart_error
run-top:
	$(IVERILOG) -g2012 -s tb_uart_top -o SIM/uart_sim $(RTL) TB/tb_uart_top.v
	$(VVP) SIM/uart_sim
clean:
	rm -f SIM/tb_* SIM/uart_sim SIM/*.vcd
