`timescale 1ns/1ns
module controller_tb;
    reg clk = 0, reset = 0, enable = 0, input_a = 0, input_b = 0;
    wire out;
    integer fd, code, id, r, en, a, b, exp_out;
    integer total = 0, passed = 0;
    reg [8*128-1:0] line;

    controller dut (.clk(clk), .reset(reset), .enable(enable),
                    .input_a(input_a), .input_b(input_b), .out(out));

    always #5 clk = ~clk;

    initial begin
        fd = $fopen("practice-data.csv", "r");
        if (fd == 0) begin
            $display("ERROR: cannot open practice-data.csv");
            $finish;
        end
        code = $fgets(line, fd);              // skip header
        while ($fgets(line, fd) != 0) begin
            code = $sscanf(line, "T%d,%d,%d,%d,%d,%d", id, r, en, a, b, exp_out);
            if (code == 6) begin
                @(negedge clk);
                reset = r; enable = en; input_a = a; input_b = b;
                @(posedge clk); #1;
                total = total + 1;
                if (out === exp_out[0]) passed = passed + 1;
                $display("T%02d reset=%b enable=%b a=%b b=%b expected=%0d observed=%b %s",
                         id, reset, enable, input_a, input_b, exp_out, out,
                         (out === exp_out[0]) ? "PASS" : "FAIL");
            end
        end
        $fclose(fd);
        $display("%0d/%0d passed", passed, total);
        $finish;
    end
endmodule
