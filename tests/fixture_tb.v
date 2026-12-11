`timescale 1ns/1ps
module fixture_tb;
    reg clk = 0;
    reg reset_n = 0;
    reg input_valid = 0;
    wire input_ready;
    reg [71:0] input_word = 0;
    wire output_valid;
    reg output_ready = 0;
    wire [71:0] output_word;
    reg [71:0] expected [0:47];
    reg [71:0] pending_word;
    reg was_held;
    integer count, file, fields, i, out_count, cycles, in_count, equal_stamp;
    integer stamp, kind, a, b, c, previous_stamp;
    reg [31:0] mix;
    reg [1023:0] line;
    integer got;
    string trace_path;
    string vcd_path;

    fixture_link check_link (.clk(clk), .reset_n(reset_n), .input_valid(input_valid),
        .input_ready(input_ready), .input_word(input_word), .output_valid(output_valid),
        .output_ready(output_ready), .output_word(output_word));
    always #5 clk = !clk;

    always @(posedge clk) begin
        if (!reset_n) begin
            was_held = 0;
            out_count = 0;
            cycles = 0;
            mix = 32'h10305071;
        end else begin
            cycles = cycles + 1;
            if (cycles > 800) $fatal(1, "fixture watchdog");
            if (was_held && (!output_valid || pending_word !== output_word))
                $fatal(1, "input evidence changed while held");
            was_held = output_valid && !output_ready;
            pending_word = output_word;
            if (output_valid && output_ready) begin
                if (out_count >= count || output_word !== expected[out_count])
                    $fatal(1, "fixture record lost, changed or reordered at %0d", out_count);
                $display("RAW t=%0d kind=%0d a=%0d b=%0d c=%0d",
                    output_word[71:56], output_word[55:48],
                    $signed(output_word[47:32]), $signed(output_word[31:16]),
                    $signed(output_word[15:0]));
                mix = {mix[30:0], mix[31]} ^ output_word[31:0] ^
                    {output_word[63:48], output_word[47:32]} ^ {16'd0, output_word[71:56]};
                out_count = out_count + 1;
            end
        end
    end

    initial begin
        if (!$value$plusargs("trace=%s", trace_path)) $fatal(1, "missing trace");
        if ($value$plusargs("vcd=%s", vcd_path)) begin
            $dumpfile(vcd_path);
            $dumpvars(0, fixture_tb);
        end
        file = $fopen(trace_path, "r");
        if (!file) $fatal(1, "cannot open trace");
        count = 0;
        equal_stamp = 0;
        previous_stamp = -1;
        while (!$feof(file)) begin
            got = $fgets(line, file);
            fields = got ? $sscanf(line, "%d %d %d %d %d", stamp, kind, a, b, c) : -1;
            if (fields == 5) begin
                if (count == 48 || stamp < previous_stamp || stamp > 511 ||
                    kind < 1 || kind > 255 || a < -32768 || a > 32767 ||
                    b < -32768 || b > 32767 || c < -32768 || c > 32767)
                    $fatal(1, "fixture record outside transport contract");
                if (stamp == previous_stamp) equal_stamp = equal_stamp + 1;
                expected[count] = {stamp[15:0], kind[7:0], a[15:0], b[15:0], c[15:0]};
                previous_stamp = stamp;
                count = count + 1;
            end else if (fields != -1) $fatal(1, "invalid trace row");
        end
        $fclose(file);
        if (count < 3) $fatal(1, "trace too short");
        repeat (2) @(negedge clk);
        reset_n = 1;
        in_count = 0;
        while (out_count < count) begin
            output_ready = cycles % 7 > 1;
            input_valid = in_count < count && cycles >= int'(expected[in_count][71:56]);
            if (input_valid) input_word = expected[in_count];
            @(posedge clk);
            if (input_valid && input_ready) in_count = in_count + 1;
            @(negedge clk);
        end
        $display("WITNESS records=%0d last=%0d simultaneous=%0d digest=%08x",
            out_count, previous_stamp, equal_stamp, mix);
        $finish;
    end
endmodule

