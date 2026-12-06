module uart #(
    parameter CLK_FREQ_HZ = 50000000,
    parameter BAUD_RATE = 9600
) (
    input wire clk,
    input wire rst_n,

    input wire tx_start,
    input wire [7:0] tx_data,
    output wire tx,
    output wire tx_busy,
    output wire tx_done,

    input wire rx,
    output wire [7:0] rx_data,
    output wire rx_valid,
    output wire framing_error
);

    wire tx_tick;
    wire rx_tick;

    uart_baud_tick #(
        .CLK_FREQ_HZ(CLK_FREQ_HZ),
        .BAUD_RATE(BAUD_RATE)
    ) tx_baud_tick (
        .clk(clk),
        .rst_n(rst_n),
        .tick(tx_tick)
    );

    uart_baud_tick #(
        .CLK_FREQ_HZ(CLK_FREQ_HZ),
        .BAUD_RATE(BAUD_RATE * 16)
    ) rx_baud_tick (
        .clk(clk),
        .rst_n(rst_n),
        .tick(rx_tick)
    );

    uart_tx tx_inst (
        .clk(clk),
        .rst_n(rst_n),
        .tx_tick(tx_tick),
        .start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .busy(tx_busy),
        .done(tx_done)
    );

    uart_rx rx_inst (
        .clk(clk),
        .rst_n(rst_n),
        .rx_tick(rx_tick),
        .rx(rx),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .framing_error(framing_error)
    );

endmodule
