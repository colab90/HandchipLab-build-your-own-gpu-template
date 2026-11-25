module warp_scheduler (
    input  logic       clk,
    input  logic       rst,
    input  logic [3:0] warp_valid_i,
    input  logic [3:0] warp_ready_i,
    output logic [1:0] warp_id_o,
    output logic       issue_valid_o,
    output logic       mem_valid_o,
    input  logic       mem_ready_i,
    input  logic       mem_response_i
);
    logic [3:0] eligible_warps;

    always_comb begin
        eligible_warps = warp_valid_i & warp_ready_i;
        warp_id_o      = 2'b0;
        issue_valid_o  = 1'b0;
        // TODO: Select the lowest-numbered eligible warp and hold memory requests.
    end

    always_ff @(posedge clk) begin
        if (rst) begin
            mem_valid_o <= 1'b0;
        end else begin
            mem_valid_o <= mem_valid_o;
            // TODO: Track request acceptance and response completion.
        end
    end
endmodule
