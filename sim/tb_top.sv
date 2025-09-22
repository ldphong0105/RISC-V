`timescale 1ns/1ps

module tb_top;

    // Tin hieu cho clock va reset
    logic clk;
    logic reset_n;

    // Khoi tao module can kiem tra (Device Under Test - DUT)
    top dut (
        .clk(clk),
        .reset_n(reset_n)
    );

    // --- BO NHO LENH (INSTRUCTION MEMORY) ---
    // Khai bao mot mang de chua chuong trinh assembly
    logic [31:0] instructions[0:20];

    // Nhiem vu (task) de nap chuong trinh vao bo nho lenh cua DUT
    task load_program;
        $display("------------------------------------------------------");
        $display("---           NAP CHUONG TRINH VAO BO NHO          ---");
        $display("------------------------------------------------------");
        instructions[0]  = 32'h00500113; // addi x2, x0, 5
        instructions[1]  = 32'h00C00193; // addi x3, x0, 12
        instructions[2]  = 32'hFF718393; // addi x7, x3, -9
        instructions[3]  = 32'h0023E233; // or   x4, x7, x2
        instructions[4]  = 32'h0041F2B3; // and  x5, x3, x4
        instructions[5]  = 32'h004282B3; // add  x5, x5, x4
        instructions[6]  = 32'h02728863; // beq  x5, x7, end
        instructions[7]  = 32'h0041A233; // slt  x4, x3, x4
        instructions[8]  = 32'h00020463; // beq  x4, x0, around
        instructions[9]  = 32'h00000293; // addi x5, x0, 0
        instructions[10] = 32'h0023A233; // slt  x4, x7, x2
        instructions[11] = 32'h005203B3; // add  x7, x4, x5
        instructions[12] = 32'h402383B3; // sub  x7, x7, x2
        instructions[13] = 32'h0471AA23; // sw   x7, 84(x3)
        instructions[14] = 32'h06002103; // lw   x2, 96(x0)
        instructions[15] = 32'h005104B3; // add  x9, x2, x5
        instructions[16] = 32'h008001EF; // jal  x3, end
        instructions[17] = 32'h00100113; // addi x2, x0, 1
        instructions[18] = 32'h00910133; // add  x2, x2, x9
        instructions[19] = 32'h0221A023; // sw   x2, 0x20(x3)
        instructions[20] = 32'h00210063; // beq  x2, x2, done (loop)

        // Dung vong lap for de nap vao bo nho cua DUT
        for (int i = 0; i <= 20; i++) begin
            dut.ins_mem.mem[i] = instructions[i];
        end
        $display("---              NAP CHUONG TRINH THANH CONG              ---");
        $display("------------------------------------------------------\n");
    endtask

    // --- TAO CLOCK ---
    // Tao clock voi chu ky 10ns (tan so 100MHz)
    always #5 clk = ~clk;

    // --- TIEN TRINH CHINH CUA TESTBENCH ---
    initial begin
        // Khoi tao gia tri ban dau
        clk = 0;
        reset_n = 0; // Bat dau o trang thai reset

        // Nap chuong trinh
        load_program();

        // Cho mot chut roi giai phong reset
        #20;
        reset_n = 1;
        $display("TIME\t\tPC (Hex)\tWB Addr\t\tWB Data (Dec)\t\tWB Data (Hex)");
        $display("----------------------------------------------------------------------------------");
    end

    // --- THEO DOI VA BAO CAO (LOGGING) ---
    // Luon theo doi o suon len cua clock de in ra log
    always @(posedge clk) begin
        // Chi bat dau log sau khi da giai phong reset
        if (reset_n) begin
            // Kiem tra xem co hoat dong ghi vao thanh ghi o tang Write-Back khong
            if (dut.write_en_regW && dut.addr_in_regW != 0) begin
                $display("%0t ns\t\tPC=%h\t\tx%0d\t\t%0d\t\t\t0x%h",
                         $time, dut.PCW, dut.addr_in_regW, dut.w_data_regW, dut.w_data_regW);
            end else begin
                // Neu khong co ghi, chi can hien thi PC
                $display("%0t ns\t\tPC=%h\t\t--\t\t--\t\t\t--",
                         $time, dut.PCW);
            end

            // Dieu kien dung mo phong: khi PC tro den lenh lap vo han (dia chi 0x50)
            if (dut.PCF == 32'h50) begin
                $display("\n------------------------------------------------------");
                $display("---      CHUONG TRINH DA THUC THI XONG (DEN VONG LAP)     ---");
                $display("------------------------------------------------------");
                #50
                // KIEM TRA KET QUA CUOI CUNG
                check_results();
                
                $display("\n---                 MO PHONG KET THUC                 ---");
                $display("------------------------------------------------------");
                $finish;
            end
        end
    end

    // --- KIEM TRA KET QUA (VERIFICATION) ---
    task check_results;
        logic [31:0] final_x2, final_x3, final_x9;
        logic [31:0] mem_val_96, mem_val_100;
        logic test_passed;

        test_passed = 1'b1;

        // Doc gia tri cuoi cung tu cac thanh ghi va bo nho
        final_x2 = dut.register_file.register[2];
        final_x3 = dut.register_file.register[3];
        final_x9 = dut.register_file.register[9];
        mem_val_96 = dut.data_mem.mem[96/4];
        mem_val_100 = dut.data_mem.mem[100/4];

        
        $display("\n---           KIEM TRA KET QUA CUOI CUNG           ---");

        // Kiem tra thanh ghi x2
        if (final_x2 == 25) begin
            $display("[PASS] Thanh ghi x2 = %0d (Du kien: 25)", final_x2);
        end else begin
            $display("[FAIL] Thanh ghi x2 = %0d (Du kien: 25)", final_x2);
            test_passed = 1'b0;
        end

        // Kiem tra thanh ghi x3
        if (final_x3 == 32'h44) begin
            $display("[PASS] Thanh ghi x3 = 0x%h (Du kien: 0x44 - Dia chi tra ve cua JAL)", final_x3);
        end else begin
            $display("[FAIL] Thanh ghi x3 = 0x%h (Du kien: 0x44)", final_x3);
            test_passed = 1'b0;
        end
        
        // Kiem tra thanh ghi x9
        if (final_x9 == 18) begin
            $display("[PASS] Thanh ghi x9 = %0d (Du kien: 18)", final_x9);
        end else begin
            $display("[FAIL] Thanh ghi x9 = %0d (Du kien: 18)", final_x9);
            test_passed = 1'b0;
        end

        // Kiem tra o nho tai dia chi 96
        if (mem_val_96 == 7) begin
            $display("[PASS] Bo nho tai dia chi 96 = %0d (Du kien: 7)", mem_val_96);
        end else begin
            $display("[FAIL] Bo nho tai dia chi 96 = %0d (Du kien: 7)", mem_val_96);
            test_passed = 1'b0;
        end

        // Kiem tra o nho tai dia chi 100
        if (mem_val_100 == 25) begin
            $display("[PASS] Bo nho tai dia chi 100 = %0d (Du kien: 25)", mem_val_100);
        end else begin
            $display("[FAIL] Bo nho tai dia chi 100 = %0d (Du kien: 25)", mem_val_100);
            test_passed = 1'b0;
        end
        
        if (test_passed) begin
            $display("\n===> KET LUAN: TAT CA KIEM TRA DEU THANH CONG! ✅");
        end else begin
            $display("\n===> KET LUAN: CO LOI XAY RA TRONG QUA TRINH KIEM TRA! ❌");
        end
    endtask

endmodule