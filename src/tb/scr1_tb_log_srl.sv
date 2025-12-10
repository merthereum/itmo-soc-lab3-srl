// scr1_tb_log_srl.sv
// Несинтезируемый модуль для логирования команды SRL
module scr1_tb_log_srl();

    // Удобно завести локальный регистр под инструкцию
    logic [31:0] instr;

    always_ff @(posedge scr1_top_tb_ahb.i_top.i_imem_ahb.clk) begin
        // valid data from AHB IMEM
        if (scr1_top_tb_ahb.i_top.i_imem_ahb.imem_resp == 2'b01) begin
            instr = scr1_top_tb_ahb.i_top.i_imem_ahb.imem_rdata;

            // Детектируем именно команду SRL (R-type)
            if ( (instr[6:0]   == 7'b0110011) &&   // opcode: OP
                 (instr[14:12] == 3'b101)     &&   // funct3: SRL/SRA
                 (instr[31:25] == 7'b0000000) )    // funct7: SRL
            begin
                // Выделяем атрибуты команды
                logic [6:0] opcode;
                logic [2:0] funct3;
                logic [6:0] funct7;
                logic [4:0] rd;
                logic [4:0] rs1;
                logic [4:0] rs2;

                opcode = instr[6:0];
                rd     = instr[11:7];
                funct3 = instr[14:12];
                rs1    = instr[19:15];
                rs2    = instr[24:20];
                funct7 = instr[31:25];

                // Выводим значения атрибутов команды SRL
                // (и, заодно, PC, чтобы было нагляднее)
                $display("Detect SRL command:"
                         , " PC=%h"
                         , " opcode=%07b"
                         , " funct3=%03b"
                         , " funct7=%07b"
                         , " rd=x%0d"
                         , " rs1=x%0d"
                         , " rs2=x%0d",
                         scr1_top_tb_ahb.i_top.i_imem_ahb.imem_addr,
                         opcode, funct3, funct7, rd, rs1, rs2);
            end
        end
    end

endmodule
