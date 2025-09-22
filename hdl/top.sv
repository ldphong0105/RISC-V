
    module top(
    input  clk,
    input  reset_n,
    output [31:0] debug_PC,
    output [31:0] debug_ALU
);


    logic flushD;
    logic flushE;

    //Fetch
    logic [31:0] r_data_insF;
    logic jum;
    logic flag;

    logic [6:0] op_codeF;
    logic [2:0] funct3F;

    logic [31:0] PC_next; 
    logic [31:0] PC_next_pre;
    logic [31:0] PCF;
    logic stallF;
    logic [31:0] add_result;

    ins_mem ins_mem (
        .A(PCF),
        .r_data(r_data_insF)
    );

    always_comb begin
        if(jum)
            PC_next_pre = add_result;
        else
            PC_next_pre = PCF +4;

        if (stallF)
            PC_next = PCF;
        else 
            PC_next = PC_next_pre;
    end

    always_ff @(posedge clk, negedge reset_n) begin
        if(!reset_n)
            PCF <= 'b0;
        else
            PCF <= PC_next;
    end

    assign op_codeF = r_data_insF[6:0];
    assign funct3F = r_data_insF[14:12];
    

    //Decode
    logic [31:0] PCD;
    logic [31:0] r_data_insD;

    logic [2:0] imm_control;
    logic [3:0] priority_memD;
    logic write_en_regD;
    logic [3:0] w_data_reg_controlD;
    logic input_a_controlD;
    logic [1:0] input_b_controlD;
    logic [3:0] ALU_controlD;
    logic write_en_memD;
    logic add_controlD;
    logic jumD;
    logic [2:0] flag_controlD;
    logic [6:0] op_codeD;
    logic [2:0] funct3D;

    control_unit control(
        .clk(clk),
        .reset_n(reset_n),
        .op_code(r_data_insD[6:0]),
        .funct3(r_data_insD[14:12]),
        .funct7(r_data_insD[31:25]),

        .imm_control (imm_control),
        .priority_mem (priority_memD),
        .write_en_reg(write_en_regD),
        .w_data_reg_control(w_data_reg_controlD),
        .input_a_control(input_a_controlD),
        .input_b_control(input_b_controlD),
        .ALU_control(ALU_controlD),
        .write_en_mem(write_en_memD),
        .add_control(add_controlD),
        .jum(jumD),
        .flag_control(flag_controlD)
    );

    logic write_en_regW;            //**
    logic [4:0] rs1D;
    logic [4:0] rs2D;
    logic [4:0] addr_in_regW;      //**
    logic [31:0] w_data_regW;
    logic [31:0] r_data_1_regD;
    logic [31:0] r_data_2_regD;

    logic [31:0] imm_extendD;
    logic [4:0] addr_in_regD;

    logic [31:0] r_data_1_regD_post;
    logic [31:0] r_data_2_regD_post;

    logic forwardAD;
    logic forwardBD;



    

    register_file register_file (
        .clk(clk),
        .reset_n(reset_n),
        .write_en(write_en_regW),
        .A1(rs1D),
        .A2(rs2D),
        .A3(addr_in_regW),
        .w_data(w_data_regW),
        .r_data_1(r_data_1_regD),
        .r_data_2(r_data_2_regD)
    );

    always_ff @(posedge clk, negedge reset_n) begin
        if(!reset_n ) begin
            r_data_insD <= 'b0;
            PCD <= 'b0;
            op_codeD <= 'b0; 
            funct3D <= 'b0;;
        end
        else begin
            if(flushD) begin
                r_data_insD <= 'b0;
                PCD <= 'b0;
                op_codeD <= 'b0; 
                funct3D <= 'b0;
            end
            else begin
                r_data_insD <= r_data_insF;
                PCD <= PCF;
                op_codeD <= op_codeF;
                funct3D <= funct3F;
            end
        end
    end

    assign addr_in_regD = r_data_insD [11:7];
    assign rs1D = r_data_insD [19:15];
    assign rs2D = r_data_insD [24:20];

    always_comb begin

        if(forwardAD)
            r_data_1_regD_post = w_data_regW;
        else
            r_data_1_regD_post = r_data_1_regD;

        if(forwardBD)
            r_data_2_regD_post = w_data_regW;
        else
            r_data_2_regD_post = r_data_2_regD;

        

        case (imm_control)
            3'b000: imm_extendD = {r_data_insD [31:12],12'b0};
            3'b001: imm_extendD = {{20{r_data_insD[31]}},r_data_insD[31:20]};
            3'b010: imm_extendD = {{27{1'b0}},r_data_insD[24:20]};
            3'b011: imm_extendD = {{20{r_data_insD[31]}},r_data_insD [31:25],r_data_insD[11:7]};
            3'b100: imm_extendD = {r_data_insD[31],r_data_insD[7],r_data_insD[30:25],r_data_insD[11:8],1'b0};
            3'b101: imm_extendD = {r_data_insD[31],r_data_insD[19:12],r_data_insD[20],r_data_insD[30:21],1'b0};
            default: imm_extendD = 'b0;
        endcase
    end



    //Execute

    logic [31:0] input_a;
    logic [31:0] input_b;
    logic [31:0] ALU_resultE;
    logic zeroflag;
    logic overflowflag;
    logic signflagE;
    logic [3:0] ALU_controlE;

    ALU ALU (.a(input_a), 
            .b(input_b), 
            .ALU_control(ALU_controlE), 
            .ALU_result(ALU_resultE),
            .zeroflag(zeroflag),
            .overflowflag(overflowflag),
            .signflag(signflagE)
    );


    
    logic [3:0] priority_memE;
    logic write_en_regE;
    logic [3:0] w_data_reg_controlE;
    logic input_a_controlE;
    logic [1:0] input_b_controlE;
    logic write_en_memE;
    logic add_controlE;
    logic jumE;
    logic [2:0] flag_controlE;

    logic [31:0] imm_extendE;
    logic [31:0] r_data_1_regE;
    logic [31:0] r_data_2_regE;
    logic [31:0] PCE;
    logic [4:0] addr_in_regE;
    logic [4:0] rs1E;
    logic [4:0] rs2E;

    logic [2:0] forwardAE;
    logic [2:0] forwardBE;

    logic [31:0] add_1;
    logic [31:0] add_2;


    logic [31:0] r_data_1_regE_post;
    logic [31:0] r_data_2_regE_post;

    logic [31:0] ALU_resultM;

    logic signflagM;
    logic [6:0] op_codeE;
    logic [2:0] funct3E;
    logic [31:0] r_data_memM;

    always_ff @(posedge clk, negedge reset_n) begin
        if(!reset_n ) begin
            priority_memE <= 'b0;
            write_en_regE <= 'b0;
            w_data_reg_controlE <= 'b0;
            input_a_controlE <= 'b0;
            input_b_controlE <= 'b0;
            ALU_controlE <= 'b0;
            write_en_memE <= 'b0;
            add_controlE <= 'b0;
            jumE <= 'b0;
            flag_controlE <= 'b0;

            imm_extendE <= 'b0;
            r_data_1_regE <= 'b0;
            r_data_2_regE <= 'b0;
            PCE <= 'b0;
            addr_in_regE <='b0;
            rs1E <= 'b0;
            rs2E <= 'b0;
            op_codeE <= 'b0;
            funct3E <= 'b0;
        end
        else begin
            if(flushE) begin
                priority_memE <= 'b0;
                write_en_regE <= 'b0;
                w_data_reg_controlE <= 'b0;
                input_a_controlE <= 'b0;
                input_b_controlE <= 'b0;
                ALU_controlE <= 'b0;
                write_en_memE <= 'b0;
                add_controlE <= 'b0;
                jumE <= 'b0;
                flag_controlE <= 'b0;

                imm_extendE <= 'b0;
                r_data_1_regE <= 'b0;
                r_data_2_regE <= 'b0;
                PCE <= 'b0;
                addr_in_regE <='b0;
                rs1E <= 'b0;
                rs2E <= 'b0;
                op_codeE <= 'b0;
                funct3E <= 'b0;
            end
            else begin
                priority_memE <= priority_memD;
                write_en_regE <= write_en_regD;
                w_data_reg_controlE <= w_data_reg_controlD;
                input_a_controlE <= input_a_controlD;
                input_b_controlE <= input_b_controlD;
                ALU_controlE <= ALU_controlD;
                write_en_memE <= write_en_memD;
                add_controlE <= add_controlD;
                jumE <= jumD;
                flag_controlE <= flag_controlD;

                imm_extendE <= imm_extendD;
                r_data_1_regE <= r_data_1_regD_post;
                r_data_2_regE <= r_data_2_regD_post;
                PCE <= PCD;
                addr_in_regE <= addr_in_regD;
                rs1E <= rs1D;
                rs2E <= rs2D;
                op_codeE <= op_codeD;
                funct3E <= funct3D;
            end
        end
    end

    always_comb begin

        case(flag_controlE)
            3'b000: flag = zeroflag;
            3'b001: flag = ~zeroflag;
            3'b010: flag = (signflagE != overflowflag);
            3'b011: flag = (signflagE == overflowflag) | zeroflag;
            3'b100: flag = |ALU_resultE;
            3'b101: flag = |ALU_resultE;
            3'b110: flag = 1'b1;
            3'b111: flag = 1'b0;
            default: flag = 1'b0;
        endcase

        case(forwardAE)
            3'b000: r_data_1_regE_post = r_data_1_regE;
            3'b001: r_data_1_regE_post = ALU_resultM ;
            3'b010: r_data_1_regE_post = w_data_regW;
            3'b011: r_data_1_regE_post = signflagM;
            3'b100: r_data_1_regE_post = r_data_memM;
            default: r_data_1_regE_post = r_data_1_regE;
        endcase

        case(forwardBE)
            3'b000: r_data_2_regE_post = r_data_2_regE;
            3'b001: r_data_2_regE_post = ALU_resultM ;
            3'b010: r_data_2_regE_post = w_data_regW;
            3'b011: r_data_2_regE_post = signflagM;
            3'b100: r_data_2_regE_post = r_data_memM;
            default: r_data_2_regE_post = r_data_2_regE;
        endcase

        if(input_a_controlE)
            input_a = imm_extendE;
        else
            input_a = r_data_1_regE_post;

        if(add_controlE)
            add_1 = PCE;    
        else
            add_1 = r_data_1_regE_post;

        case(input_b_controlE)
            2'b00: input_b = r_data_2_regE_post;
            2'b01: input_b = imm_extendE;
            2'b10: input_b = PCE;
            default: input_b = r_data_2_regE_post;
        endcase
    end

    assign add_2 = imm_extendE;
    assign add_result = add_1 + add_2;
    assign jum = jumE & flag;


    //Memory
    logic [3:0] priority_memM;
    logic write_en_regM;
    logic [3:0] w_data_reg_controlM;
    logic write_en_memM;
    logic [31:0] w_data_mem;

    logic [31:0] imm_extendM;
    logic [31:0] PCM;
    logic [4:0] addr_in_regM;

    logic [31:0] r_data_2_regM;


    logic [6:0] op_codeM;
    logic [2:0] funct3M;


    logic [4:0] rs2M;
    logic forwardM;



    data_mem data_mem (
        .clk(clk),
        .reset_n(reset_n),
        .write_en(write_en_memM),
        .A(ALU_resultM),
        .w_data(w_data_mem),
        .priority_mem(priority_memM),
        .r_data(r_data_memM)
    );

    always_ff @(posedge clk, negedge reset_n) begin
        if (!reset_n) begin
            priority_memM <= 'b0;
            write_en_regM <= 'b0;
            w_data_reg_controlM <= 'b0;
            write_en_memM <= 'b0;
            op_codeM <= 'b0;
            funct3M <= 'b0;
            
            signflagM <= 1'b0;
            ALU_resultM <= 'b0;
            imm_extendM <= 'b0;
            r_data_2_regM <= 'b0;
            PCM <= 'b0;
            addr_in_regM <='b0;
            rs2M <= 'b0;
        end
        else begin
            priority_memM <= priority_memE;
            write_en_regM <= write_en_regE;
            w_data_reg_controlM <= w_data_reg_controlE;
            write_en_memM <= write_en_memE;

            ALU_resultM <= ALU_resultE;
            signflagM <= signflagE;
            imm_extendM <= imm_extendE;
            r_data_2_regM <= r_data_2_regE_post;
            PCM <= PCE;
            addr_in_regM <= addr_in_regE;
            op_codeM <= op_codeE;
            funct3M <= funct3E;
            rs2M <= rs2E;
        end
    end

    always_comb begin
        if(forwardM)
            w_data_mem = w_data_regW;
        else
            w_data_mem = r_data_2_regM;
    end

    //Whiteback

    logic [3:0] w_data_reg_controlW;
    logic [31:0] ALU_resultW;
    logic signflagW;
    logic [31:0] imm_extendW;
    logic [31:0] PCW;

    logic [31:0] r_data_memW;


    always_ff @(posedge clk,negedge reset_n) begin
        if(!reset_n) begin
            w_data_reg_controlW <= 'b0;
            write_en_regW <= 'b0;
            r_data_memW <= 'b0;

            ALU_resultW <= 'b0;
            signflagW <= 1'b0;
            imm_extendW <= 'b0;
            PCW <= 'b0;
            addr_in_regW <='b0;
        end
        else begin
            w_data_reg_controlW <= w_data_reg_controlM;
            write_en_regW <= write_en_regM;
            r_data_memW <= r_data_memM;

            ALU_resultW <= ALU_resultM;
            signflagW <= signflagM;
            imm_extendW <= imm_extendM;
            PCW <= PCM;
            addr_in_regW <= addr_in_regM;
        end
    end

    always_comb begin
        case(w_data_reg_controlW)
            4'b0000: w_data_regW = {{24{r_data_memW[7]}},r_data_memW[7:0]};
            4'b0001: w_data_regW = {{16{r_data_memW[15]}},r_data_memW[15:0]};
            4'b0010: w_data_regW = r_data_memW;
            4'b0011: w_data_regW = {{24{1'b0}},r_data_memW[7:0]};
            4'b0100: w_data_regW = {{16{1'b0}},r_data_memW[15:0]};
            4'b0101: w_data_regW = ALU_resultW;
            4'b0110: w_data_regW = {{31{1'b0}},signflagW};
            4'b0111: w_data_regW = imm_extendW;
            4'b1000: w_data_regW = PCW +4;
            default : w_data_regW = '0;
        endcase
    end



    

    hazard_unit hazard_unit (
        .clk(clk),
        .reset_n(reset_n),
        .op_codeE(op_codeE),
        .op_codeM(op_codeM),
        .funct3M(funct3M),
        .addr_in_regM(addr_in_regM),
        .addr_in_regW(addr_in_regW),
        .rs1D(rs1D),
        .rs2D(rs2D),
        .rs1E(rs1E),
        .rs2E(rs2E),
        .rs2M(rs2M),
        .jum(jum),
        .stallF(stallF),
        .flushD(flushD),
        .flushE(flushE),
        .forwardAD(forwardAD),
        .forwardBD(forwardBD),
        .forwardAE(forwardAE),
        .forwardBE(forwardBE),
        .forwardM(forwardM)
    );

    assign debug_PC  = PCF;
    assign debug_ALU = ALU_resultM;


endmodule 