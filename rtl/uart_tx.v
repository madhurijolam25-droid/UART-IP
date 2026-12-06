module uart_tx (
    input wire clk,
    input wire rst_n,
    input wire tx_tick,
    input wire start,
    input wire [7:0] tx_data,
    output reg tx,
    output reg busy,
    output reg done
);

    localparam [1:0] IDLE = 2'd0;
    localparam [1:0] START_BIT = 2'd1;
    localparam [1:0] DATA_BITS = 2'd2;
    localparam [1:0] STOP_BIT = 2'd3;

    reg [1:0] state;
    reg [7:0] shift_reg;
    reg [2:0] bit_index;

    always @(posedge clk) begin
        if (!rst_n) begin
            state <= IDLE;
            shift_reg <= 8'd0;
            bit_index <= 3'd0;
            tx <= 1'b1;
            busy <= 1'b0;
            done <= 1'b0;
        end else begin
            done <= 1'b0;

            case (state)
                IDLE: begin
                    tx <= 1'b1;
                    busy <= 1'b0;
                    if (start) begin
                        shift_reg <= tx_data;
                        bit_index <= 3'd0;
                        tx <= 1'b0;
                        busy <= 1'b1;
                        state <= START_BIT;
                    end
                end

                START_BIT: begin
                    if (tx_tick) begin
                        tx <= shift_reg[0];
                        shift_reg <= shift_reg >> 1;
                        state <= DATA_BITS;
                    end
                end

                DATA_BITS: begin
                    if (tx_tick) begin
                        if (bit_index == 3'd7) begin
                            tx <= 1'b1;
                            state <= STOP_BIT;
                        end else begin
                            tx <= shift_reg[0];
                            shift_reg <= shift_reg >> 1;
                            bit_index <= bit_index + 3'd1;
                        end
                    end
                end

                STOP_BIT: begin
                    if (tx_tick) begin
                        tx <= 1'b1;
                        busy <= 1'b0;
                        done <= 1'b1;
                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                    tx <= 1'b1;
                    busy <= 1'b0;
                end
            endcase
        end
    end

endmodule
