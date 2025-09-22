module hazard_unit(
    input  logic       clk,
    input  logic       reset_n,
    input  logic [6:0] op_codeE,
    input  logic [6:0] op_codeM,
    input  logic [2:0] funct3M,        
    input  logic [4:0] addr_in_regM,   
    input  logic [4:0] addr_in_regW,   

    input  logic [4:0] rs1D,
    input  logic [4:0] rs2D,
    input  logic [4:0] rs1E,
    input  logic [4:0] rs2E,
    input  logic [4:0] rs2M,
    input  logic jum,

    output logic stallF,
    output logic flushD,
    output logic flushE,

    output logic forwardAD,
    output logic forwardBD,
    output logic [2:0] forwardAE,
    output logic [2:0] forwardBE,
    output logic forwardM
);

    function automatic logic is_nonzero(input logic [4:0] r);
        return (r != 5'd0);
    endfunction

    always_comb begin
        // default outputs
        stallF   = 1'b0;
        flushD   = 1'b0;
        flushE   = 1'b0;    

        forwardAE = 3'b000;
        forwardBE = 3'b000;
        forwardAD = 1'b0;
        forwardBD = 1'b0;

        // rs1E
        if (is_nonzero(rs1E) && (rs1E == addr_in_regW))
                forwardAE = 3'b010;   
        else if (is_nonzero(rs1E) && (rs1E == addr_in_regM))
            if((funct3M == 3'b010) && (op_codeM == 7'b0110011))
                forwardAE = 3'b011;
            else if((op_codeM == 7'b0000011))
                    forwardAE = 3'b100;
                else
                    forwardAE = 3'b001;   
        else
            forwardAE = 3'b000;   

        // rs2E
        if (is_nonzero(rs2E) && (rs2E == addr_in_regW))
            forwardBE = 3'b010;
        else if (is_nonzero(rs2E) && (rs2E == addr_in_regM))
            if((funct3M == 3'b010) && (op_codeM == 7'b0110011))
                forwardBE = 3'b011;
            else if((op_codeM == 7'b0000011))
                    forwardBE = 3'b100;
                else
                    forwardBE = 3'b001;
        else
            forwardBE = 3'b000;

        // rs1D
        if (is_nonzero(rs1D) && (rs1D == addr_in_regW))
            forwardAD = 1'b1;
        else
            forwardAD = 1'b0;
            
        // rs2D
        if (is_nonzero(rs2D) && (rs2D == addr_in_regW))
            forwardBD = 1'b1;
        else
            forwardBD = 1'b0;

        //MEMORY
        if ((rs2M == addr_in_regW))
            forwardM = 1'b1;
        else
            forwardM = 1'b0;

        if (jum) begin
            flushD = 1'b1;
            flushE = 1'b1;
        end


    end

endmodule
