IVERILOG = iverilog
VVP = vvp

RTL = RTL/baud_gen.v RTL/uart_parity.v RTL/uart_tx.v RTL/uart_rx.v RTL/uart_top.v
TB  = TB/tb_uart_top.v

.PHONY: all compile run clean

all: run

compile:
	mkdir -p SIM
	$(IVERILOG) -g2012 -s tb_uart_top -o SIM/uart_sim $(RTL) $(TB)

run: compile
	$(VVP) SIM/uart_sim

clean:
	rm -f SIM/uart_sim SIM/*.vcd
