module testbench;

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

    // Load the test program into instruction memory
    // Note: The hex values below are placeholders based on manual assembly.
    // Use a RISC-V assembler (e.g., riscvasm.lucasteske.dev or rvcodec.js) to get accurate machine code.
    // The assembly code is commented next to each instruction for reference.
    initial begin
        // la t0, array (assume array at 0x1000)
        dut.ins_mem.mem[0] = 32'h00001297;  // auipc t0, 0x1
        dut.ins_mem.mem[1] = 32'h00028293;  // addi t0, t0, 0

        // li t1, 0
        dut.ins_mem.mem[2] = 32'h00000313;  // addi t1, x0, 0

        // loop1: mv t2, t1
        dut.ins_mem.mem[3] = 32'h00030393;  // addi t2, t1, 0

        // slli t3, t1, 2
        dut.ins_mem.mem[4] = 32'h00231413;  // slli t3, t1, 2

        // add t5, t0, t3
        dut.ins_mem.mem[5] = 32'h00828333;  // add t5, t0, t3

        // lw t3, 0(t5)
        dut.ins_mem.mem[6] = 32'h00052383;  // lw t3, 0(t5)

        // loop2: addi t2, t2, 1
        dut.ins_mem.mem[7] = 32'h00138393;  // addi t2, t2, 1

        // li t6, 5
        dut.ins_mem.mem[8] = 32'h00500313;  // addi t6, x0, 5

        // bge t2, t6, loop3 (offset placeholder, calculate based on address)
        dut.ins_mem.mem[9] = 32'h0063c463;  // bge t2, t6, offset (adjust offset)

        // slli t4, t2, 2
        dut.ins_mem.mem[10] = 32'h00239413;  // slli t4, t2, 2

        // add t6, t0, t4
        dut.ins_mem.mem[11] = 32'h00928333;  // add t6, t0, t4

        // lw t4, 0(t6)
        dut.ins_mem.mem[12] = 32'h00032383;  // lw t4, 0(t6)

        // ble t3, t4, loop2 (implemented as bge t4, t3, loop2, offset placeholder)
        dut.ins_mem.mem[13] = 32'h0033c463;  // bge t4, t3, offset (adjust offset)

        // sw t4, 0(t5)
        dut.ins_mem.mem[14] = 32'h00352023;  // sw t4, 0(t5)

        // sw t3, 0(t6)
        dut.ins_mem.mem[15] = 32'h00332023;  // sw t3, 0(t6)

        // mv t3, t4
        dut.ins_mem.mem[16] = 32'h000383b3;  // addi t3, t4, 0

        // j loop2 (offset placeholder)
        dut.ins_mem.mem[17] = 32'hfe0006e3;  // jal x0, offset (adjust offset)

        // loop3: addi t1, t1, 1
        dut.ins_mem.mem[18] = 32'h00130313;  // addi t1, t1, 1

        // li t6, 4
        dut.ins_mem.mem[19] = 32'h00400313;  // addi t6, x0, 4

        // blt t1, t6, loop1 (offset placeholder)
        dut.ins_mem.mem[20] = 32'h00634463;  // blt t1, t6, offset (adjust offset)

        // li a7, 93
        dut.ins_mem.mem[21] = 32'h05d00893;  // addi a7, x0, 93

        // li a0, 0
        dut.ins_mem.mem[22] = 32'h00000513;  // addi a0, x0, 0

        // ecall
        dut.ins_mem.mem[23] = 32'h00000073;  // ecall
    end

    initial begin
        dut.data_mem.mem[0] = 32'h00000005; // array[0] = 5
        dut.data_mem.mem[1] = 32'h00000002; // array[1] = 2
        dut.data_mem.mem[2] = 32'h00000003; // array[2] = 3
        dut.data_mem.mem[3] = 32'h00000001; // array[3] = 1
        dut.data_mem.mem[4] = 32'h00000004; // array[4] = 4
    end

    // Run the simulation and check results
    initial begin
        #15;  // Wait for reset to complete
        #2000;  // Run for sufficient cycles (adjust based on program length, e.g., for bubble sort on 5 elements)

        // Check the sorted array in data memory (assume array at addresses 0-4 in data_mem.mem)
        if (dut.data_mem.mem[0] == 32'h00000001 &&
            dut.data_mem.mem[1] == 32'h00000002 &&
            dut.data_mem.mem[2] == 32'h00000003 &&
            dut.data_mem.mem[3] == 32'h00000004 &&
            dut.data_mem.mem[4] == 32'h00000005) begin
            $display("Test passed: Array sorted correctly [1, 2, 3, 4, 5]");
        end else begin
            $display("Test failed: Array not sorted correctly");
            $display("Array: [%h, %h, %h, %h, %h]",
                     dut.data_mem.mem[0], dut.data_mem.mem[1], dut.data_mem.mem[2],
                     dut.data_mem.mem[3], dut.data_mem.mem[4]);
        end

        $finish;
    end

endmodule