
module spectra16_forwarding_unit (

    // Instruction currently in Execute
    input wire idex_valid,
    input wire [2:0] idex_rs1,
    input wire [2:0] idex_rs2,

    // Instruction in Memory stage
    input wire exmem_valid,
    input wire exmem_reg_write,
    input wire exmem_mem_to_reg,
    input wire [2:0] exmem_rd,

    // Instruction in Writeback stage
    input wire memwb_valid,
    input wire memwb_reg_write,
    input wire [2:0] memwb_rd,

    // Operand selection
    output reg [1:0] forward_a,
    output reg [1:0] forward_b
);

    // 00: Use value from ID/EX
    // 10: Forward from EX/MEM
    // 01: Forward from MEM/WB

    always @(*) begin

        forward_a = 2'b00;
        forward_b = 2'b00;

        if (idex_valid) begin

            // Forward operand A
            if (exmem_valid &&
                exmem_reg_write &&
                !exmem_mem_to_reg &&
                exmem_rd == idex_rs1) begin

                forward_a = 2'b10;

            end
            else if (memwb_valid &&
                     memwb_reg_write &&
                     memwb_rd == idex_rs1) begin

                forward_a = 2'b01;

            end

            // Forward operand B
            if (exmem_valid &&
                exmem_reg_write &&
                !exmem_mem_to_reg &&
                exmem_rd == idex_rs2) begin

                forward_b = 2'b10;

            end
            else if (memwb_valid &&
                     memwb_reg_write &&
                     memwb_rd == idex_rs2) begin

                forward_b = 2'b01;

            end

        end

    end

endmodule
