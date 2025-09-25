/* 

    2025/8/27 version 1.1



*/

module Inst_Pipe (
    input   wire                                        clk,
    input   wire                                        rst_n,
    input   wire    [95:0]                              i_inst,
    input   wire                                        i_inst_valid,


    output  wire                                        o_inst_valid_pstage1,
    output  wire                                        o1_inst,
    output  wire    [4:0]                               on_master_inst,
    output  wire    [4:0]                               on_slave_inst,
    
    
    output  wire                                        o_inst_valid_pstage2,
    output  wire    [13:0]                              mm_alu0_inst,
    output  wire    [13:0]                              mm_alu1_inst,
    output  wire    [6:0]                               vec_alu0_inst,
    output  wire    [6:0]                               vec_alu1_inst,
    output  wire    [5:0]                               hist_alu0_inst,
    output  wire    [5:0]                               hist_alu1_inst,
    output  wire    [13:0]                              var_alu0_inst,
    output  wire    [13:0]                              var_alu1_inst
    
);

reg [95:0] pipeline [0:14];
reg valid_pipeline [0:14];

genvar i;
generate
    for (i = 0; i < 15; i = i + 1) begin : reg_stage
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                pipeline[i] <= 96'b0;
                valid_pipeline[i] <= 1'b0;
            end else begin
                if (i == 0) begin
                    pipeline[i] <= i_inst;
                    valid_pipeline[i] <= i_inst_valid;
                end else begin
                    pipeline[i] <= pipeline[i-1];
                    valid_pipeline[i] <= valid_pipeline[i-1];
                end
            end
        end
    end
endgenerate


// ctrl signals programmable stage1
assign  o_inst_valid_pstage1    =   valid_pipeline[3];
assign  o1_inst                 =   pipeline[3][95];
assign  on_master_inst          =   pipeline[3][94:90];
assign  on_slave_inst           =   pipeline[3][89:85];



// ctrl signals programmable stage2
assign  o_inst_valid_pstage2    =   valid_pipeline[5];
assign  mm_alu0_inst            =   pipeline[5][84:71];
assign  mm_alu1_inst            =   pipeline[5][70:57];
assign  vec_alu0_inst           =   pipeline[5][56:50];
assign  vec_alu1_inst           =   pipeline[5][49:43];
assign  hist_alu0_inst          =   pipeline[5][42:37];
assign  hist_alu1_inst          =   pipeline[5][36:31];
assign  var_alu0_inst           =   pipeline[5][30:17];
assign  var_alu1_inst           =   pipeline[5][16:3];






endmodule