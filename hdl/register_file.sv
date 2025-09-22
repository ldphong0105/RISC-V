module register_file(
    input clk,
    input reset_n,
    input write_en,
    input [4:0] A1,
    input [4:0] A2,
    input [4:0] A3,
    input [31:0] w_data,
    
    output [31:0] r_data_1,
    output [31:0] r_data_2
);

    logic [31:0]register [31:0];
    assign r_data_1 = register [A1];
    assign r_data_2 = register [A2];

    always_ff @(posedge clk, negedge reset_n) begin
        if (~reset_n) begin
            for (int i = 0; i < 32; i++) begin
                register[i] <= 32'b0;
            end
        end else begin
            if (write_en) begin
                register[A3] <= w_data;
            end
        end
    end

endmodule