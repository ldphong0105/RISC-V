module ins_mem(
    input [31:0] A,
    output [31:0] r_data
);
    logic [31:0][31:0] mem;

//     always_comb begin
//     mem[0]    = 32'h00000297;
//     mem[1]    = 32'h00028293;
//     mem[2]   = 32'hFFF50513;
//     mem[3]  = 32'hFFF58593;
//     mem[4]  = 32'h00460613;
//     mem[5]  = 32'hFFF60713;
//     mem[6]  = 32'h00150513;
//     mem[7]  = 32'h40A606B3;
//     mem[8]  = 32'h00158593;
//     mem[9]  = 32'h02D5D463;
//     mem[10]  = 32'h00208333;
//     mem[11]  = 32'h00130213;
//     mem[12]  = 32'h00020403;
//     mem[13]  = 32'h283C0663;
//     mem[14]  = 32'hFEB302E3;
//     mem[15]  = 32'h40B585B3;
//     mem[16]  = 32'hFFF58593;
//     mem[17]  = 32'hFD9FF06F;
//     mem[18]  = 32'h02C55263;
//     mem[19]  = 32'h00150513;
//     mem[20]  = 32'h40B585B3;
//     mem[21]  = 32'hFFF58593;
//     mem[22]  = 32'hFC5FF06F;
//     mem[23]  = 32'h00008013;
//     mem[24]  = 32'h07200223;
//     mem[25]= 32'h00830203;
//     mem[26]= 32'hFB5FF06F;
//     mem[27]= 32'h00008067;
// end


    assign r_data = mem[A[31:2]];
endmodule


