module alu (
    input  logic        clk,
    input  logic        rst,
    input  logic        valid_i,
    input  logic [3:0]  opcode_i,
    input  logic [31:0] operand_a_i,
    input  logic [31:0] operand_b_i,
    output logic [31:0] result_o,
    output logic        valid_o
);
    localparam logic [3:0] OP_ADD = 4'd0;
    localparam logic [3:0] OP_SUB = 4'd1;
    localparam logic [3:0] OP_AND = 4'd2;
    localparam logic [3:0] OP_OR  = 4'd3;
    localparam logic [3:0] OP_XOR = 4'd4;
    localparam logic [3:0] OP_SLL = 4'd5;
    localparam logic [3:0] OP_SRL = 4'd6;

    logic [31:0] result_d;

    always_comb begin
        result_d = 32'b0;
        // TODO: Decode opcode_i and compute result_d, including the default case.
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            result_o <= 32'b0;
            valid_o  <= 1'b0;
        end else begin
            result_o <= result_d;
            valid_o  <= valid_i;
        end
    end
endmodule
