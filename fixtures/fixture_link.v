`timescale 1ns/1ps
module fixture_link (
    input wire clk,
    input wire reset_n,
    input wire input_valid,
    output wire input_ready,
    input wire [71:0] input_word,
    output reg output_valid,
    input wire output_ready,
    output reg [71:0] output_word
);
    assign input_ready = reset_n && (!output_valid || output_ready);
    always @(posedge clk) begin
        if (!reset_n) begin
            output_valid <= 1'b0;
            output_word <= 72'd0;
        end else if (input_ready) begin
            output_valid <= input_valid;
            if (input_valid) output_word <= input_word;
        end
    end
endmodule

