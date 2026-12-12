`timescale 1ns/1ps

// UART TX: 1 start bit, 8 data bits (LSB first), 1 stop bit, no parity.
// CLKS_PER_BIT must be >= 1. Example: 50 MHz / 9600 baud rounds to 5208.
// Pulse start for one clock when busy is low.
module uart_tx #(
    parameter integer CLKS_PER_BIT = 5208
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire [7:0] data_in,
    output wire       tx,
    output reg        busy
);
    localparam integer TICK_WIDTH = (CLKS_PER_BIT > 1) ? $clog2(CLKS_PER_BIT) : 1;
    reg [TICK_WIDTH-1:0] tick_count;
    reg [3:0] bit_index;
    reg [9:0] frame;

    assign tx = busy ? frame[0] : 1'b1;

    always @(posedge clk) begin
        if (rst) begin
            tick_count <= 0;
            bit_index  <= 0;
            frame      <= 10'b1111111111;
            busy       <= 1'b0;
        end else if (!busy) begin
            if (start) begin
                frame      <= {1'b1, data_in, 1'b0};
                tick_count <= 0;
                bit_index  <= 0;
                busy       <= 1'b1;
            end
        end else if (tick_count == CLKS_PER_BIT - 1) begin
            tick_count <= 0;
            if (bit_index == 4'd9) begin
                busy <= 1'b0;
            end else begin
                frame     <= {1'b1, frame[9:1]};
                bit_index <= bit_index + 1'b1;
            end
        end else begin
            tick_count <= tick_count + 1'b1;
        end
    end
endmodule
