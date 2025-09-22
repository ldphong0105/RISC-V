module ALU(
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic [3:0]  ALU_control,

    output logic [31:0] ALU_result,
    output logic zeroflag,
    output logic overflowflag,
    output logic signflag
);
    logic [32:0] temp; 

    always_comb begin
        case (ALU_control)
            4'b0000: begin // AND
                ALU_result   = a & b;
                overflowflag = 1'b0;
            end

            4'b0001: begin // OR
                ALU_result   = a | b;
                overflowflag = 1'b0;
            end

            4'b0010: begin // ADD
                ALU_result   = a + b;
                overflowflag = (~a[31] & ~b[31] & ALU_result[31]) | 
                               (a[31] & b[31] & ~ALU_result[31]);
            end

            4'b0011: begin // XOR
                ALU_result   = a ^ b;
                overflowflag = 1'b0;
            end

            4'b0100: begin // less than unsigned
                ALU_result   = a < b;
                overflowflag = 1'b0;
            end

            4'b0101: begin // more than unsigned
                ALU_result   = (a > b) | (a == b);
                overflowflag = 1'b0;
            end
            
            4'b0110: begin // SUB
                ALU_result   = a - b;
                overflowflag = (~a[31] & b[31] & ALU_result[31]) | 
                               (a[31] & ~b[31] & ~ALU_result[31]);
            end



            4'b1000: begin // shift right
                ALU_result   = a >> {27'b0,b[4:0]};
                overflowflag = 1'b0;
            end

            4'b1001: begin // shift left
                ALU_result   = a << {27'b0,b[4:0]};
                overflowflag = 1'b1;
            end

            4'b1010: begin // shift right arithmetic
                ALU_result   = a >>> {27'b0,b[4:0]};
                overflowflag = 1'b0;
            end

            // 4'b1011: begin // shift left arithmetic
            //     ALU_result   = a <<< {27'b0,b[4:0]};
            //     overflowflag = 1'b1;
            // end
            

            default: begin
                ALU_result   = 32'b0;
                overflowflag = 1'b0;
            end

        endcase

        zeroflag   = (ALU_result == 0);
        signflag   = ALU_result[31]; 
    end
endmodule
