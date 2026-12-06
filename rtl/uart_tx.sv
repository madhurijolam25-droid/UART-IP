module uart_tx (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       tx_tick,
    input  logic       start,
    input  logic [7:0] tx_data,
    output logic       tx,
    output logic       busy,
    output logic       done
);

    typedef enum logic [1:0] {IDLE, START_BIT, DATA_BITS, STOP_BIT} state_t;

    state_t state;
    logic [7:0] shift_reg;
    logic [2:0] bit_index;

    always_ff @(posedge clk) begin
        if (!rst_n) begin
            state <= IDLE;
            shift_reg <= '0;
            bit_index <= '0;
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
                        bit_index <= '0;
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
                            bit_index <= bit_index + 1'b1;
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
