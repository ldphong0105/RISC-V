module control_unit(
    input clk,
    input reset_n,
    input [2:0] funct3,
    input [6:0] funct7,
    input [6:0] op_code,

    output logic [2:0] imm_control,
    output logic [3:0] priority_mem,
    output logic write_en_reg,
    output logic [3:0] w_data_reg_control,
    output logic input_a_control,
    output logic [1:0] input_b_control,
    output logic [3:0] ALU_control,
    output logic write_en_mem,
    output logic add_control,
    output logic jum,
    output logic [2:0] flag_control
);
    
    always_comb begin
        imm_control        = 3'b000;
        priority_mem       = 4'b1111;
        flag_control       = 3'b111;
        write_en_reg       = 1'b0;
        w_data_reg_control = 4'b0000;
        input_a_control    = 1'b0;
        input_b_control    = 2'b00;
        ALU_control        = 4'b0000;
        write_en_mem       = 1'b0;
        add_control        = 1'b0;
        jum                = 1'b0;
        case(op_code)
            //I-type load
            7'b0000011: begin
                write_en_reg = 1'b1; 
                ALU_control = 4'b0010;
                input_b_control = 2'b01;
                imm_control = 3'b001;

                case(funct3)
                    // lb
                    3'b000: begin
                        w_data_reg_control = 4'b0000;
                    end
                    // lh 
                    3'b001: begin
                        w_data_reg_control = 4'b0001;
                    end
                    // lw
                    3'b010: begin
                        w_data_reg_control = 4'b0010;
                    end
                    // lbu
                    3'b100: begin
                        w_data_reg_control = 4'b0011;
                    end
                    //lhu
                    3'b101: begin
                        w_data_reg_control = 4'b0100;
                    end
                    default: w_data_reg_control = 4'b0000;
                endcase
            end

            //I-type compare
            7'b0010011: begin
                write_en_reg = 1'b1; 
                input_b_control = 2'b01;
                imm_control = 3'b001;

                case(funct3)
                    3'b000: begin   // addi
                        w_data_reg_control = 4'b0101;
                        ALU_control = 4'b0010;
                    end
                    3'b001: begin   // slli
                        imm_control = 3'b010;
                        w_data_reg_control = 4'b0101;
                        ALU_control = 4'b1001;
                    end
                    3'b010: begin   //slti
                        w_data_reg_control = 4'b0110;
                        ALU_control = 4'b0110;
                    end

                    3'b011: begin   //sltiu
                        w_data_reg_control = 4'b0101;
                        ALU_control = 4'b0100;
                    end

                    3'b100: begin   //xori
                        w_data_reg_control = 4'b0101;
                        ALU_control = 4'b0011;
                    end

                    3'b101: begin   //shift right
                        imm_control = 3'b010;
                        w_data_reg_control = 4'b0101;

                        case (funct7)
                            7'b0000000: ALU_control = 4'b1000; 
                            7'b0100000: ALU_control = 4'b1010;
                            default : ALU_control = 4'b1000;
                        endcase
                    end

                    3'b110: begin   //ori
                        w_data_reg_control = 4'b0101;
                        ALU_control = 4'b0001;
                    end

                    3'b111: begin   //andi
                        w_data_reg_control = 4'b0101;
                        ALU_control = 4'b0000;
                    end

                    default: begin
                        w_data_reg_control = 'b0;
                        ALU_control = 'b0;
                        input_b_control = 2'b00;
                    end

                endcase
            end

            
            7'b0010111: begin   //auipc //U-type
                write_en_reg = 1'b1; 
                imm_control = 3'b000;
                input_a_control = 1'b1;
                input_b_control = 2'b10;
                w_data_reg_control = 4'b0101;
                ALU_control = 4'b0010;
            end

            7'b0100011 : begin  //S-Type store
                write_en_mem = 1'b1;
                input_b_control = 2'b01;
                ALU_control = 4'b0010;
                imm_control = 3'b011;
                
                case(funct3)
                    3'b000: begin   //sb
                        priority_mem = 4'b0001;
                    end
                    3'b001: begin   //sh
                        priority_mem = 4'b0011;
                    end
                    3'b010: begin   //sw
                        priority_mem = 4'b1111;
                    end
                    default: priority_mem = 4'b1111;
                endcase
            end

            7'b0110011: begin   //R-type
                write_en_reg = 1'b1; 
                w_data_reg_control = 4'b0101;

                case(funct3)
                    3'b000: begin  //add sub
                        case(funct7)
                            7'b0000000: begin
                                ALU_control = 4'b0010;
                            end
                             7'b0100000: begin
                                ALU_control = 4'b0110;
                            end
                            default: begin
                                ALU_control = 4'b0010;
                            end
                        endcase
                    end
                    3'b001: begin   //sll
                        input_b_control = 2'b00;
                        ALU_control = 4'b1001;
                    end

                    3'b010: begin   //slt
                        ALU_control = 4'b0110;
                        w_data_reg_control = 4'b0110;
                    end

                    3'b011: begin   //sltu
                        ALU_control = 4'b0100;
                    end

                    3'b100: begin   //xor
                        ALU_control = 4'b0011;
                    end

                    3'b101: begin   //shift right
                        input_b_control = 2'b00;
                        case(funct7)
                            7'b0000000: begin
                                ALU_control = 4'b1000;
                            end
                            7'b0100000: begin
                                ALU_control = 4'b1010;
                            end
                            default: ALU_control = 4'b1000;
                        endcase
                    end
                    3'b110: begin   //or
                        ALU_control = 4'b0001;
                    end
                    3'b111: begin   // and
                        ALU_control = 4'b0000;
                    end
                    default : ALU_control = 4'b0000;
                endcase
            end
            7'b0110111: begin   //lui
                write_en_reg = 1'b1;     
                w_data_reg_control = 4'b0111;
                imm_control = 3'b000;

            end

            7'b1100011: begin   //B-type
                add_control = 1'b1;
                imm_control = 3'b100;
                jum = 1'b1; 
        
                case(funct3)
                    3'b000: begin       //beq
                        flag_control = 3'b000;
                        ALU_control = 4'b0110;
                    end
                    3'b001: begin       //bne
                        flag_control = 3'b001;
                        ALU_control = 4'b0110;
                    end 

                    3'b100: begin       //blt
                        ALU_control = 4'b0110;
                        flag_control = 3'b010;
                    end
                    3'b101: begin   //bge
                        ALU_control = 4'b0110;
                        flag_control = 3'b011;
                    end

                     3'b110: begin  //bltu
                        ALU_control = 4'b0100;
                        flag_control = 3'b100;
                    end
                    3'b111: begin   //bgeu
                        ALU_control = 4'b0101;
                        flag_control = 3'b101;
                    end
                    default: begin      
                        flag_control = 3'b000;
                        ALU_control = 4'b0110;
                    end
                endcase
            end

            7'b1100111: begin   //jalr
                write_en_reg = 1'b1;
                add_control = 1'b0;
                jum = 1'b1;
                w_data_reg_control = 4'b1000;
                imm_control = 3'b001;
                flag_control = 3'b110;
            end

            7'b1101111: begin   //jal
                write_en_reg = 1'b1;
                add_control = 1'b1;
                jum = 1'b1;
                w_data_reg_control = 4'b1000;
                imm_control = 3'b101;
                flag_control = 3'b110;
            end

            default: begin
                imm_control = 3'b111;
                flag_control = 3'b111;
                priority_mem = 4'b1111;
                write_en_reg = 1'b0;
                w_data_reg_control = 'b0;
                input_a_control = 'b0;
                input_b_control = 'b0;
                ALU_control = 'b0;
                write_en_mem = 1'b0;
                add_control = 'b0;
                jum = 1'b0;
            end
        endcase
    end

endmodule