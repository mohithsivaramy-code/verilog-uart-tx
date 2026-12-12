`timescale 1ns/1ps

module tb_uart_tx;
    localparam integer CPB = 8;
    reg clk = 0;
    reg rst = 1;
    reg start = 0;
    reg [7:0] data_in = 0;
    wire tx, busy;

    always #5 clk = ~clk;
    uart_tx #(.CLKS_PER_BIT(CPB)) dut (
        .clk(clk), .rst(rst), .start(start), .data_in(data_in),
        .tx(tx), .busy(busy)
    );

    task send_and_check;
        input [7:0] value;
        reg [9:0] expected;
        integer bit_no, cycle_no;
        begin
            expected = {1'b1, value, 1'b0};
            @(negedge clk);
            if (busy !== 0 || tx !== 1) $fatal(1, "Not idle before send");
            data_in = value;
            start = 1;
            // Sample at each falling edge, after the DUT's rising-edge update.
            for (bit_no = 0; bit_no < 10; bit_no = bit_no + 1) begin
                for (cycle_no = 0; cycle_no < CPB; cycle_no = cycle_no + 1) begin
                    @(negedge clk);
                    if (busy !== 1 || tx !== expected[bit_no])
                        $fatal(1, "Byte %02h: bit %0d cycle %0d expected %b got %b, busy=%b",
                            value, bit_no, cycle_no, expected[bit_no], tx, busy);
                    start = 0;
                    data_in = ~value; // Input changes must not alter the active frame.
                    if (bit_no == 3 && cycle_no == 0) start = 1; // Ignored while busy.
                end
            end
            @(negedge clk);
            if (busy !== 0 || tx !== 1) $fatal(1, "Not idle after stop bit");
            $display("PASS: transmitted 0x%02h", value);
        end
    endtask

    initial begin
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, tb_uart_tx);
        repeat (3) @(negedge clk);
        rst = 0;
        send_and_check(8'h53); // LSB-first order is distinguishable on the wire.
        send_and_check(8'h00);
        send_and_check(8'hFF);
        $display("PASS: all UART checks");
        $finish;
    end
endmodule
