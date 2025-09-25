/*  
    
    2025/8/29   for TFE version1.1


 */

module Programmable_Stage3_Mem (
    input wire clk,
    input wire rst_n,
    
    input   wire    [7:0]       mm_alu0_data,
    input   wire    [3:0]       mm_alu0_dst_id,
    input   wire                mm_alu0_data_v,

    input   wire    [7:0]       mm_alu1_data,
    input   wire    [3:0]       mm_alu1_dst_id,
    input   wire                mm_alu1_data_v,

    input   wire    [127:0]     vec_alu0_data,
    input   wire    [1:0]       vec_alu0_dst_id,
    input   wire                vec_alu0_data_v,

    input   wire    [127:0]     vec_alu1_data,
    input   wire    [1:0]       vec_alu1_dst_id,
    input   wire                vec_alu1_data_v,

    input   wire    [63:0]      hist_alu0_data,
    input   wire                hist_alu0_dst_id,
    input   wire                hist_alu0_data_v,

    input   wire    [63:0]      hist_alu1_data,
    input   wire                hist_alu1_dst_id,
    input   wire                hist_alu1_data_v,

    input   wire    [7:0]       mv_alu0_mean,
    input   wire    [7:0]       mv_alu0_var,
    input   wire    [7:0]       mv_alu0_sq,
    input   wire    [3:0]       mv_alu0_dst_id,
    input   wire                mv_alu0_data_v,

    input   wire    [7:0]       mv_alu1_mean,
    input   wire    [7:0]       mv_alu1_var,
    input   wire    [7:0]       mv_alu1_sq,
    input   wire    [3:0]       mv_alu1_dst_id,
    input   wire                mv_alu1_data_v,

    output  wire    [127:0]     mem_wdata,
    output  wire                mem_wen

);

genvar k;



reg     [7:0]                   mem_reg_stage0_vec0     [15:0];

generate
    for (k = 0; k < 16; k = k + 1) begin : mem_reg_stage0_vec0_update
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                mem_reg_stage0_vec0[k] <= 8'd0;
            end
            else begin
                if (vec_alu0_data_v) begin
                    case (vec_alu0_dst_id)
                        2'b01: begin
                            if (k < 8) begin
                                mem_reg_stage0_vec0[k]  <=  vec_alu0_data[k*8+7:k*8];
                            end
                            else begin
                                mem_reg_stage0_vec0[k]  <=  8'b0;
                            end
                        end

                        2'b10: begin
                            if (k > 7) begin
                                mem_reg_stage0_vec0[k]  <=  vec_alu0_data[(k-8)*8+7:(k-8)*8];
                            end
                            else begin
                                mem_reg_stage0_vec0[k]  <=  8'b0;
                            end
                        end

                        2'b11: begin
                            mem_reg_stage0_vec0[k]  <=  vec_alu0_data[k*8+7:k*8];
                        end

                        default: begin
                            mem_reg_stage0_vec0[k]  <=  8'b0;
                        end
                    endcase
                end
                else begin
                    mem_reg_stage0_vec0[k]  <=  8'b0;
                end
            end
        end
    end
endgenerate




reg     [7:0]                   mem_reg_stage0_vec1     [15:0];

generate
    for (k = 0; k < 16; k = k + 1) begin : mem_reg_stage0_vec1_update
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                mem_reg_stage0_vec1[k] <= 8'd0;
            end
            else begin
                if (vec_alu1_data_v) begin
                    case (vec_alu1_dst_id)
                        2'b01: begin
                            if (k < 8) begin
                                mem_reg_stage0_vec1[k]  <=  vec_alu1_data[k*8+7:k*8];
                            end
                            else begin
                                mem_reg_stage0_vec1[k]  <=  8'b0;
                            end
                        end

                        2'b10: begin
                            if (k > 7) begin
                                mem_reg_stage0_vec1[k]  <=  vec_alu1_data[(k-8)*8+7:(k-8)*8];
                            end
                            else begin
                                mem_reg_stage0_vec1[k]  <=  8'b0;
                            end
                        end

                        2'b11: begin
                            mem_reg_stage0_vec1[k]  <=  vec_alu1_data[k*8+7:k*8];
                        end

                        default: begin
                            mem_reg_stage0_vec1[k]  <=  8'b0;
                        end
                    endcase
                end
                else begin
                    mem_reg_stage0_vec1[k]  <=  8'b0;
                end
            end
        end
    end
endgenerate




reg     [7:0]                   mem_reg_stage0_mm0     [15:0];


generate
    for (k = 0; k < 16; k = k + 1) begin : mem_reg_stage0_mm0_update
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                mem_reg_stage0_mm0[k] <= 8'd0;
            end
            else begin
                if (mv_alu0_data_v) begin
                    if(k == mm_alu0_dst_id) begin
                        mem_reg_stage0_mm0[k] <= mm_alu0_data;
                    end                    
                    else begin
                        mem_reg_stage0_mm0[k] <= 'd0;
                    end
                end
                else begin
                    mem_reg_stage0_mm0[k] <= 8'd0;
                end
            end
        end
    end
endgenerate




reg     [7:0]                   mem_reg_stage0_mm1     [15:0];

generate
    for (k = 0; k < 16; k = k + 1) begin : mem_reg_stage0_mm1_update
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                mem_reg_stage0_mm1[k] <= 8'd0;
            end
            else begin
                if (mv_alu1_data_v) begin
                    if(k == mm_alu1_dst_id) begin
                        mem_reg_stage0_mm1[k] <= mm_alu1_data;
                    end                    
                    else begin
                        mem_reg_stage0_mm1[k] <= 'd0;
                    end
                end
                else begin
                    mem_reg_stage0_mm1[k] <= 8'd0;
                end
            end
        end
    end
endgenerate










reg     [7:0]                   mem_reg_stage0_hist0     [15:0];

generate
    for (k = 0; k < 16; k = k + 1) begin : mem_reg_stage0_hist0_update
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                mem_reg_stage0_hist0[k] <= 8'd0;
            end
            else begin
                if (hist_alu0_data_v) begin
                    case (hist_alu0_dst_id)
                    1'b0: begin
                        if (k < 8) begin
                            mem_reg_stage0_hist0[k] <= hist_alu0_data[k*8+7:k*8];
                        end
                        else begin
                            mem_reg_stage0_hist0[k] <= 8'd0;
                        end
                    end

                    1'b1: begin
                        if (k > 7) begin
                            mem_reg_stage0_hist0[k] <= hist_alu0_data[(k-8)*8+7:(k-8)*8];
                        end
                        else begin
                            mem_reg_stage0_hist0[k] <= 8'd0;
                        end
                    end
                    endcase
                end
                else begin
                    mem_reg_stage0_hist0[k] <= 8'd0;
                end
            end
        end
    end
endgenerate






reg     [7:0]                   mem_reg_stage0_hist1     [15:0];

generate
    for (k = 0; k < 16; k = k + 1) begin : mem_reg_stage0_hist1_update
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                mem_reg_stage0_hist1[k] <= 8'd0;
            end
            else begin
                if (hist_alu1_data_v) begin
                    case (hist_alu1_dst_id)
                    1'b0: begin
                        if (k < 8) begin
                            mem_reg_stage0_hist1[k] <= hist_alu1_data[k*8+7:k*8];
                        end
                        else begin
                            mem_reg_stage0_hist1[k] <= 8'd0;
                        end
                    end

                    1'b1: begin
                        if (k > 7) begin
                            mem_reg_stage0_hist1[k] <= hist_alu1_data[(k-8)*8+7:(k-8)*8];
                        end
                        else begin
                            mem_reg_stage0_hist1[k] <= 8'd0;
                        end
                    end
                    endcase
                end
                else begin
                    mem_reg_stage0_hist1[k] <= 8'd0;
                end
            end
        end
    end
endgenerate








reg     [7:0]                   mem_reg_stage0_mv0     [15:0];


generate
    for (k = 0; k < 16; k = k + 1) begin : mem_reg_stage0_mv0_update
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                mem_reg_stage0_mv0[k] <= 8'd0;
            end
            else begin
                if (mv_alu0_data_v) begin
                    if(k == mv_alu0_dst_id) begin
                        mem_reg_stage0_mv0[k] <= mv_alu0_sq;
                    end                    
                    else begin
                        mem_reg_stage0_mv0[k] <= 'd0;
                    end
                end
                else begin
                    mem_reg_stage0_mv0[k] <= 8'd0;
                end
            end
        end
    end
endgenerate





reg     [7:0]                   mem_reg_stage0_mv1     [15:0];

generate
    for (k = 0; k < 16; k = k + 1) begin : mem_reg_stage0_mv1_update
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                mem_reg_stage0_mv1[k] <= 8'd0;
            end
            else begin
                if (mv_alu1_data_v) begin
                    if(k == mv_alu1_dst_id) begin
                        mem_reg_stage0_mv1[k] <= mv_alu1_sq;
                    end                    
                    else begin
                        mem_reg_stage0_mv1[k] <= 'd0;
                    end
                end
                else begin
                    mem_reg_stage0_mv1[k] <= 8'd0;
                end
            end
        end
    end
endgenerate




reg     [7:0]                   mem_reg_stage1     [15:0];
generate
    for (k = 0; k < 16; k = k + 1) begin : mem_reg_stage1_update
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                mem_reg_stage1[k] <= 8'd0;
            end
            else begin
                if (mem_reg_stage0_vec0[k] != 8'd0) begin
                    mem_reg_stage1[k] <= mem_reg_stage0_vec0[k];
                end
                else if (mem_reg_stage0_vec1[k] != 8'd0) begin
                    mem_reg_stage1[k] <= mem_reg_stage0_vec1[k];
                end
                else if (mem_reg_stage0_hist0[k] != 8'd0) begin
                    mem_reg_stage1[k] <= mem_reg_stage0_hist0[k];
                end
                else if (mem_reg_stage0_hist1[k] != 8'd0) begin
                    mem_reg_stage1[k] <= mem_reg_stage0_hist1[k];
                end
                else if (mem_reg_stage0_mv0[k] != 8'd0) begin
                    mem_reg_stage1[k] <= mem_reg_stage0_mv0[k];
                end
                else if (mem_reg_stage0_mv1[k] != 8'd0) begin
                    mem_reg_stage1[k] <= mem_reg_stage0_mv1[k];
                end
                else if (mem_reg_stage0_mm0[k] != 8'd0) begin
                    mem_reg_stage1[k] <= mem_reg_stage0_mm0[k];
                end
                else if (mem_reg_stage0_mm1[k] != 8'd0) begin
                    mem_reg_stage1[k] <= mem_reg_stage0_mm1[k];
                end
                else begin
                    mem_reg_stage1[k] <= 8'd0;
                end
            end
        end
    end
endgenerate


reg     [7:0]                   mem_reg_stage2     [15:0];
generate
    for (k = 0; k < 16; k = k + 1) begin : mem_reg_stage2_update
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                mem_reg_stage2[k] <= 8'd0;
            end
            else begin
                mem_reg_stage2[k] <= mem_reg_stage1[k];
            end
        end
    end
endgenerate



reg                             mem_wen_r0;
reg                             mem_wen_r1;
reg                             mem_wen_r2;

always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        mem_wen_r0      <=      1'b0;     
        mem_wen_r1      <=      1'b0;     
        mem_wen_r2      <=      1'b0;     
    end
    else begin
        mem_wen_r0      <=      mv_alu0_data_v | mv_alu1_data_v | mm_alu0_data_v | mm_alu1_data_v | hist_alu0_data_v | hist_alu1_data_v | vec_alu0_data_v | vec_alu1_data_v;
        mem_wen_r1      <=      mem_wen_r0;
        mem_wen_r2      <=      mem_wen_r1;
    end
end


assign  mem_wen         =       mem_wen_r2;
assign  mem_wdata       = {mem_reg_stage2[15], mem_reg_stage2[14], mem_reg_stage2[13], mem_reg_stage2[12],
                            mem_reg_stage2[11], mem_reg_stage2[10], mem_reg_stage2[9],  mem_reg_stage2[8],
                            mem_reg_stage2[7],  mem_reg_stage2[6],  mem_reg_stage2[5],  mem_reg_stage2[4],
                            mem_reg_stage2[3],  mem_reg_stage2[2],  mem_reg_stage2[1],  mem_reg_stage2[0]};


endmodule