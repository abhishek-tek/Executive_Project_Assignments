`timescale 1ns/1ps

module tb_sa_top;

    reg clk;
    reg reset;
    reg start;

    wire done;
    wire signed [15:0] best_x;
    wire signed [31:0] best_cost;

    // Instantiate DUT
    sa_top dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .done(done),
        .best_x(best_x),
        .best_cost(best_cost)
    );

    // 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // Initial conditions
        reset = 1;
        start = 0;

        // Hold reset
        #20;
        reset = 0;

        // Start SA
        #20;
        start = 1;

        // Wait for completion
        wait(done);

        // Display results
        $display("====================================");
        $display("SIMULATED ANNEALING FINISHED");
        $display("Best x (Q4.12)    = %0d", best_x);
        $display("Best cost (Q20.12)= %0d", best_cost);
        $display("====================================");

        #20;
        $finish;
    end

endmodule
