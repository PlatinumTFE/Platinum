/*  
    25/09/06    Version 1.1

    Using AIGC code to fully re-construct the vec alu module.

    
*/

module Vec_ALU (
    input   wire                                clk,
    input   wire                                rst_n,

    input   wire    [7:0]                       cur_data,
    input   wire                                cur_data_v,
    
    input   wire    [127:0]                     hist_vec,
    input   wire    [1:0]                       i_dst_id,
    input   wire    [7:0]                       i_n_pkt,
    input   wire                                i_en,

    output  wire    [127:0]                     vec_feature,
    output  wire                                vec_feature_v_w,
    output  wire    [1:0]                       o_dst_id
);




reg     [7:0]                                   vec_reg     [15:0];
reg                                             vec_feature_v;
reg     [1:0]                                   dst_id;

assign      vec_feature_v_w                    =        vec_feature_v;
assign      vec_feature         =   {
                                        vec_reg[15], vec_reg[14], 
                                        vec_reg[13], vec_reg[12], vec_reg[11], 
                                        vec_reg[10], 
                                        vec_reg[9], vec_reg[8], vec_reg[7], 
                                        vec_reg[6], vec_reg[5], vec_reg[4], 
                                        vec_reg[3], vec_reg[2], vec_reg[1], 
                                        vec_reg[0]
                                    };
assign      o_dst_id            =       dst_id;










wire [15:0] we_hot_16b;
wire [7:0] we_hot_8b;
assign we_hot_16b = 16'b1 << i_n_pkt[3:0];
assign we_hot_8b = 8'b1 << i_n_pkt[2:0];


// 每个寄存器独立更新：减少关键路径
genvar i;
generate
    for (i = 0; i < 16; i = i + 1) begin : reg_update
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                vec_reg[i] <= 8'h00;
            end
            else begin
                if(cur_data_v & i_en) begin
                    // write 16B
                    if (i_dst_id == 2'b11) begin
                        if (i_n_pkt < 8'd15) begin
                            vec_reg[i] <= we_hot_16b[i] ? cur_data : hist_vec[i*8+7:i*8];
                        end
                        else begin
                            if(i != 15) begin
                                vec_reg[i]              <=              hist_vec[i*8+7:i*8];
                            end
                            else begin
                                vec_reg[15]             <=              cur_data;
                            end
                        end
                    end

                    // write 8B
                    else if (i_dst_id == 2'b01 || i_dst_id == 2'b10) begin
                        if (i_n_pkt < 8'd7) begin
                            vec_reg[i] <= we_hot_8b[i] ? cur_data : hist_vec[i*8+7:i*8];
                        end
                        else begin
                            if(i != 7) begin
                                vec_reg[i]              <=              hist_vec[i*8+7:i*8];
                            end
                            else begin
                                vec_reg[7]              <=              cur_data;
                            end
                        end
                    end
                end
            end
        end
    end
endgenerate









always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        vec_feature_v                           <=              1'd0;
        dst_id                                  <=              2'b00;
    end
    else begin
        if(cur_data_v) begin
            vec_feature_v                       <=              1'd1;
        end
        else begin
            vec_feature_v                       <=              1'd0;
        end
        dst_id                                  <=              i_dst_id;
    end
end


endmodule