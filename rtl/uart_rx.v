module uart_rx (
    input wire clk,
    input wire rst_n,
    input wire rx_tick,
    input wire rx,
    output reg [7:0] rx_data,
    output reg rx_valid,
    output reg framing_error
);

    localparam [1:0] IDLE = 2'd0;
    localparam [1:0] START = 2'd1;
    localparam [1:0] DATA = 2'd2;
    localparam [1:0] STOP = 2'd3;

    reg [1:0] state;
    reg rx_sync0, rx_sync1;
    reg [3:0] sample_count;
    reg [2:0] bit_index;
    reg [7:0] shift_reg;

    always @(posedge clk) begin
        if (!rst_n) begin
            rx_sync0 <= 1'b1;
            rx_sync1 <= 1'b1;
        end else begin
            rx_sync0 <= rx;
            rx_sync1 <= rx_sync0;
        end
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            state <= IDLE;
            sample_count <= 4'd0;
            bit_index <= 3'd0;
            shift_reg <= 8'd0;
            rx_data <= 8'd0;
            rx_valid <= 1'b0;
            framing_error <= 1'b0;
        end else begin
            rx_valid <= 1'b0;
            framing_error <= 1'b0;

            case (state)
                IDLE: begin
                    sample_count <= 4'd0;
                    bit_index <= 3'd0;
                    if (rx_sync1 && !rx_sync0)
                        state <= START;
                end

                START: begin
                    if (rx_tick) begin
                        if (sample_count == 4'd7) begin
                            if (!rx_sync1) begin
                                sample_count <= 4'd0;
                                state <= DATA;
                            end else begin
                                state <= IDLE;
                            end
                        end else begin
                            sample_count <= sample_count + 4'd1;
                        end
                    end
                end

                DATA: begin
                    if (rx_tick) begin
                        if (sample_count == 4'd7)
                            shift_reg <= {shift_reg[6:0], rx_sync1};

                        if (sample_count == 4'd15) begin
                            sample_count <= 4'd0;
                            if (bit_index == 3'd7) begin
                                rx_data <= {shift_reg[6:0], rx_sync1};
                                state <= STOP;
                            end else begin
                                bit_index <= bit_index + 3'd1;
                            end
                        end else begin
                            sample_count <= sample_count + 4'd1;
                        end
                    end
                end

                STOP: begin
                    if (rx_tick) begin
                        if (sample_count == 4'd7) begin
                            if (rx_sync1)
                                rx_valid <= 1'b1;
                            else
                                framing_error <= 1'b1;
                            state <= IDLE;
                            sample_count <= 4'd0;
                        end else begin
                            sample_count <= sample_count + 4'd1;
                        end
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
module uart_rx (
    input wire clk,
    input wire rst_n,
    input wire rx_tick,
    input wire rx,
    output reg [7:0] rx_data,
    output reg rx_valid,
    output reg framing_error
);

    localparam [1:0] IDLE = 2'd0;
    localparam [1:0] START = 2'd1;
    localparam [1:0] DATA = 2'd2;
    localparam [1:0] STOP = 2'd3;

    reg [1:0] state;
    reg rx_sync0, rx_sync1;
    reg [3:0] sample_count;
    reg [2:0] bit_index;
    reg [7:0] shift_reg;

    always @(posedge clk) begin
        if (!rst_n) begin
            rx_sync0 <= 1'b1;
            rx_sync1 <= 1'b1;
        end else begin
            rx_sync0 <= rx;
            rx_sync1 <= rx_sync0;
        end
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            state <= IDLE;
            sample_count <= 4'd0;
            bit_index <= 3'd0;
            shift_reg <= 8'd0;
            rx_data <= 8'd0;
            rx_valid <= 1'b0;
            framing_error <= 1'b0;
        end else begin
            rx_valid <= 1'b0;
            framing_error <= 1'b0;

            case (state)
                IDLE: begin
                    sample_count <= 4'd0;
                    bit_index <= 3'd0;
                    if (rx_sync1 && !rx_sync0)
                        state <= START;
                end

                START: begin
                    if (rx_tick) begin
                        if (sample_count == 4'd7) begin
                            if (!rx_sync1) begin
                                sample_count <= 4'd0;
                                state <= DATA;
                            end else begin
                                state <= IDLE;
                            end
                        end else begin
                            sample_count <= sample_count + 4'd1;
                        end
                    end
                end

                DATA: begin
                    if (rx_tick) begin
                        if (sample_count == 4'd7)
                            shift_reg <= {shift_reg[6:0], rx_sync1};

                        if (sample_count == 4'd15) begin
                            sample_count <= 4'd0;
                            if (bit_index == 3'd7) begin
                                rx_data <= {shift_reg[6:0], rx_sync1};
                                state <= STOP;
                            end else begin
                                bit_index <= bit_index + 3'd1;
                            end
                        end else begin
                            sample_count <= sample_count + 4'd1;
                        end
                    end
                end

                STOP: begin
                    if (rx_tick) begin
                        if (sample_count == 4'd15) begin
                            if (rx_sync1)
                                rx_valid <= 1'b1;
                            else
                                framing_error <= 1'b1;
                            state <= IDLE;
                            sample_count <= 4'd0;
                        end else begin
                            sample_count <= sample_count + 4'd1;
                        end
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
