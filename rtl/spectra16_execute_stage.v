
module spectra16_execute_stage (
    input wire clk,
    input wire rst,
    input wire [103:0] idex_in,

    input wire [90:0] exmem_forward_in,
    input wire [21:0] memwb_forward_in,

    input wire exmem_enable,
    input wire exmem_flush,

    output wire redirect,
    output wire [15:0] redirect_addr,
    output wire [90:0] exmem_out
);

    wire valid = idex_in[103];

    wire [15:0] pc_plus_one = idex_in[102:87];
    wire [15:0] rs1_value = idex_in[86:71];
    wire [15:0] rs2_value = idex_in[70:55];
    wire [15:0] immediate = idex_in[54:39];

    wire [2:0] rd = idex_in[38:36];
    wire [2:0] rs1_addr = idex_in[35:33];
    wire [2:0] rs2_addr = idex_in[32:30];
    wire [2:0] alu_op = idex_in[29:27];

    wire reg_write = idex_in[26];
    wire mem_read = idex_in[25];
    wire mem_write = idex_in[24];
    wire branch_eq = idex_in[23];
    wire branch_ne = idex_in[22];
    wire jump = idex_in[21];
    wire jal = idex_in[20];
    wire alu_src_imm = idex_in[19];
    wire mem_to_reg = idex_in[18];
    wire halt = idex_in[17];

    wire [15:0] instruction = idex_in[16:1];
    wire [3:0] opcode = instruction[15:12];

    // Forwarding control

    wire [1:0] forward_a;
    wire [1:0] forward_b;

    spectra16_forwarding_unit forwarding_unit (
        .idex_valid(valid),
        .idex_rs1(rs1_addr),
        .idex_rs2(rs2_addr),

        .exmem_valid(exmem_forward_in[90]),
        .exmem_reg_write(exmem_forward_in[22]),
        .exmem_mem_to_reg(exmem_forward_in[19]),
        .exmem_rd(exmem_forward_in[25:23]),

        .memwb_valid(memwb_forward_in[21]),
        .memwb_reg_write(memwb_forward_in[1]),
        .memwb_rd(memwb_forward_in[4:2]),

        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    wire [15:0] forwarded_rs1;
    wire [15:0] forwarded_rs2;

    assign forwarded_rs1 =
        (forward_a == 2'b10) ? exmem_forward_in[73:58] :
        (forward_a == 2'b01) ? memwb_forward_in[20:5] :
                               rs1_value;

    assign forwarded_rs2 =
        (forward_b == 2'b10) ? exmem_forward_in[73:58] :
        (forward_b == 2'b01) ? memwb_forward_in[20:5] :
                               rs2_value;

    // Standard ALU

    wire [15:0] alu_a;
    wire [15:0] alu_b;

    assign alu_a =
        (opcode == 4'hA) ? 16'h0000 : forwarded_rs1;

    assign alu_b =
        alu_src_imm ? immediate : forwarded_rs2;

    wire [15:0] alu_result;
    wire alu_zero;

    spectra16_alu arithmetic_unit (
        .a(alu_a),
        .b(alu_b),
        .alu_op(alu_op),
        .y(alu_result),
        .zero(alu_zero)
    );

    // DOT8 accelerator

    wire [15:0] dot8_result;

    spectra16_dot8_unit dot8_unit (
        .a(forwarded_rs1),
        .b(forwarded_rs2),
        .result(dot8_result)
    );

    // Branch comparison

    wire equal;
    wire branch_taken;

    assign equal = (forwarded_rs1 == forwarded_rs2);

    assign branch_taken =
        (branch_eq && equal) ||
        (branch_ne && !equal);

    wire [15:0] branch_target;

    assign branch_target = pc_plus_one + immediate;

    assign redirect = valid && (jump || branch_taken);

    assign redirect_addr =
        jump ? immediate : branch_target;

    // Select result for writeback.

    wire [15:0] result_value;

    assign result_value =
        jal ? pc_plus_one :
        (opcode == 4'hC) ? dot8_result :
                           alu_result;

    wire out_reg_write = valid && reg_write;
    wire out_mem_read = valid && mem_read;
    wire out_mem_write = valid && mem_write;
    wire out_mem_to_reg = valid && mem_to_reg;
    wire out_halt = valid && halt;

    // EX/MEM bundle

    wire [90:0] exmem_in;

    assign exmem_in = {
        valid,
        pc_plus_one,
        result_value,
        forwarded_rs2,
        branch_target,
        rd,
        out_reg_write,
        out_mem_read,
        out_mem_write,
        out_mem_to_reg,
        redirect,
        out_halt,
        instruction,
        1'b0
    };

    spectra16_pipeline_reg #(
        .WIDTH(91)
    ) ex_mem_register (
        .clk(clk),
        .rst(rst),
        .enable(exmem_enable),
        .flush(exmem_flush),
        .data_in(exmem_in),
        .data_out(exmem_out)
    );

endmodule
