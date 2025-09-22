module tb_top_3;

    reg clk;
    reg reset_n;

    top dut (
        .clk(clk),
        .reset_n(reset_n)
    );

    // Clock generator
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Reset sequence
    initial begin
        reset_n = 0;
        #15 reset_n = 1;
    end

    initial begin
        dut.ins_mem.mem[0] = 32'h00D60613;
        dut.ins_mem.mem[1] = 32'h000600B3;
    end

    initial begin
    #15;  // Wait for reset to complete
    #100;  // Run
    $finish;
    end

    

endmodule