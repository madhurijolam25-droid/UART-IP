RTL = rtl/uart_baud_tick.v rtl/uart_tx.v rtl/uart_rx.v rtl/uart.v
TB = tb/uart_tb.v
SIM = build_uart_tb

.PHONY: all compile test lint clean

all: test

compile:
	mkdir -p build
	iverilog -g2012 -Wall -s uart_tb -o build/$(SIM) $(RTL) $(TB)

test: compile
	vvp build/$(SIM)

lint:
	verilator --lint-only --timing -Wall $(RTL) $(TB)

clean:
	rm -rf build
