module uart_baud_tick #(
    parameter CLK_FREQ_HZ = 50000000,
    parameter BAUD_RATE = 9600
) (
    input wire clk,
    input wire rst_n,
    output reg tick
);

    localparam [31:0] DIVISOR = (CLK_FREQ_HZ + (BAUD_RATE / 2)) / BAUD_RATE;
    reg [31:0] counter;

    always @(posedge clk) begin
        if (!rst_n) begin
            counter <= 32'd0;
            tick <= 1'b0;
        end else if (counter >= DIVISOR - 1) begin
            counter <= 32'd0;
            tick <= 1'b1;
        end else begin
            counter <= counter + 32'd1;
            tick <= 1'b0;
        end
    end

endmodule
