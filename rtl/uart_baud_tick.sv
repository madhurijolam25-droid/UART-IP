module uart_baud_tick #(
    parameter integer CLK_FREQ_HZ = 50_000_000,
    parameter integer BAUD_RATE = 9600
) (
    input  logic clk,
    input  logic rst_n,
    output logic tick
);

    localparam integer DIVISOR = (CLK_FREQ_HZ + BAUD_RATE / 2) / BAUD_RATE;
    localparam integer COUNT_WIDTH = $clog2(DIVISOR);

    logic [COUNT_WIDTH-1:0] counter;

    always_comb begin
        tick = (counter == DIVISOR - 1);
    end

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            counter <= '0;
        end else if (counter == DIVISOR - 1) begin
            counter <= '0;
        end else begin
            counter <= counter + 1'b1;
        end
    end

endmodule
