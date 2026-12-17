
module spectra16_execute_stage (
    input wire clk,
    input wire rst,

    // ID/EX input bundle
    input wire [103:0] idex_in,

    // EX/MEM controls
    input wire exmem_enable,
    input wire exmem_flush,

    // Branch and jump interface
    output wire redirect,
    output wire [15:0] redirect_addr,

    // EX/MEM output bundle
    output wire [90:0] exmem_out
);

    // Extract ID/EX information
    wire valid;
    wire [15:0] pc_plus_one;
    wire [15:0] rs1_value;
    wire [15:0] rs2_value;
    wire [15:0] immediate;
    wire [2:0] rd;
    wire [2:0] alu_op;
    wire [15:0] instruction;

    assign valid         = idex_in[103];
    assign pc_plus_one   = idex_in[102:87];
    assign rs1_value     = idex_in[86:71];
    assign rs2_value     = idex_in[70:55];
    assign immediate     = idex_in[54:39];
    assign rd            = idex_in[38:36];
    assign alu_op        = idex_in[29:27];
    assign instruction   = idex_in[16:1];

    // Extract control signals
    wire reg_write;
    wire mem_read;
    wire mem_write;
    wire branch_eq;
    wire branch_ne;
    wire jump;
    wire jal;
    wire alu_src_imm;
    wire mem_to_reg;
    wire halt;

    assign reg_write   = idex_in[26];
    assign mem_read    = idex_in[25];
    assign mem_write   = idex_in[24];
    assign branch_eq   = idex_in[23];
    assign branch_ne   = idex_in[22];
    assign jump        = idex_in[21];
    assign jal         = idex_in[20];
    assign alu_src_imm = idex_in[19];
    assign mem_to_reg  = idex_in[18];
    assign halt        = idex_in[17];

    wire [3:0] opcode;
    assign opcode = instruction[15:12];

    // Operand selection
    // LUI must not depend on the value stored in R0.
    wire [15:0] alu_a;

    assign alu_a =
        (opcode == 4'hA) ? 16'h0000 : rs1_value;

    wire [15:0] alu_b;

    assign alu_b =
        alu_src_imm ? immediate : rs2_value;

    // ALU
    wire [15:0] alu_result;
    wire alu_zero;

    spectra16_alu arithmetic_unit (
        .a(alu_a),
        .b(alu_b),
        .alu_op(alu_op),
        .y(alu_result),
        .zero(alu_zero)
    );

    // Branch calculations
    wire equal;
    wire branch_taken;

    assign equal = (rs1_value == rs2_value);

    assign branch_taken =
        (branch_eq && equal) ||
        (branch_ne && !equal);

    wire [15:0] branch_target;

    assign branch_target =
        pc_plus_one + immediate;

    // Redirect only valid instructions
    assign redirect =
        valid && (jump || branch_taken);

    assign redirect_addr =
        jump ? immediate : branch_target;

    // JAL writes the return address
    wire [15:0] result_value;

    assign result_value =
        jal ? pc_plus_one : alu_result;

    // Prevent invalid instructions from changing state
    wire out_reg_write;
    wire out_mem_read;
    wire out_mem_write;
    wire out_mem_to_reg;
    wire out_halt;

    assign out_reg_write = valid && reg_write;
    assign out_mem_read = valid && mem_read;
    assign out_mem_write = valid && mem_write;
    assign out_mem_to_reg = valid && mem_to_reg;
    assign out_halt = valid && halt;

    // EX/MEM format: 91 bits
    //
    // [90]     Valid
    // [89:74]  PC + 1
    // [73:58]  Result
    // [57:42]  Store data
    // [41:26]  Branch target
    // [25:23]  Destination register
    // [22]     Register write
    // [21]     Memory read
    // [20]     Memory write
    // [19]     Memory to register
    // [18]     Redirect taken
    // [17]     Halt
    // [16:1]   Original instruction
    // [0]      Reserved

    wire [90:0] exmem_in;

    assign exmem_in = {
        valid,
        pc_plus_one,
        result_value,
        rs2_value,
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

    // EX/MEM pipeline register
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
