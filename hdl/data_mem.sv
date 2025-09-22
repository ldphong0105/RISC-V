module data_mem (
    input  logic        clk,
    input  logic        reset_n,
    input  logic        write_en,
    input  logic [31:0] A,
    input  logic [31:0] w_data,
    input  logic [3:0]  priority_mem,
    output logic [31:0] r_data
);

    logic [31:0] [31:0] mem ;

    always_ff @(posedge clk or negedge reset_n) begin
    if (!reset_n) begin
        mem <= '{default:32'b0};   // reset toàn bộ mảng về 0
    end else if (write_en) begin
        case (priority_mem)
            4'b0001: mem[A[31:2]][7:0]   <= w_data[7:0];
            4'b0010: mem[A[31:2]][15:8]  <= w_data[7:0];
            4'b0100: mem[A[31:2]][23:16] <= w_data[7:0];
            4'b1000: mem[A[31:2]][31:24] <= w_data[7:0];
            4'b0011: mem[A[31:2]][15:0]  <= w_data[15:0];
            4'b1100: mem[A[31:2]][31:16] <= w_data[15:0];
            4'b1111: mem[A[31:2]]        <= w_data;
            default: mem[A[31:2]]        <= w_data;
        endcase
    end
end

    // asynchronous read
    assign r_data = mem[A[31:2]];

endmodule
