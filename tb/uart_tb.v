module uart_tb;
    reg clk;
    reg rst_n;
    reg tx_start;
    reg [7:0] tx_data;
    wire tx;
    wire tx_busy;
    wire tx_done;
    wire [7:0] rx_data;
    wire rx_valid;
    wire framing_error;

    uart #(
        .CLK_FREQ_HZ(50000000),
        .BAUD_RATE(9600)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done),
        .rx(tx),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .framing_error(framing_error)
    );

    initial begin
        clk = 1'b0;
        forever #10 clk = ~clk;
    end

    task send_byte;
        input [7:0] value;
        integer timeout;
        begin
            @(negedge clk);
            tx_data = value;
            tx_start = 1'b1;
            @(negedge clk);
            tx_start = 1'b0;

            timeout = 0;
            while (!tx_done && timeout < 70000) begin
                @(posedge clk);
                timeout = timeout + 1;
            end
            if (!tx_done)
                $fatal(1, "TX timeout");

            timeout = 0;
            while (!rx_valid && timeout < 70000) begin
                @(posedge clk);
                timeout = timeout + 1;
            end
            if (!rx_valid)
                $fatal(1, "RX timeout");
            if (framing_error)
                $fatal(1, "Unexpected framing error");
            if (rx_data !== value)
                $fatal(1, "Loopback mismatch: sent=%h received=%h", value, rx_data);

            $display("PASS: loopback byte %h", value);
        end
    endtask

    initial begin
        rst_n = 1'b0;
        tx_start = 1'b0;
        tx_data = 8'd0;

        repeat (5) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        send_byte(8'h55);
        send_byte(8'hA5);
        send_byte(8'h3C);

        $display("UART loopback testbench PASS");
        $finish;
    end

endmodule
