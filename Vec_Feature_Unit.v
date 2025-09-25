/*  
    This module is the output buffer of alu cluster.
    
*/

module Vec_ALU (
    input   wire                                clk,
    input   wire                                rst_n,

    input   wire    [7:0]                       cur_data,
    input   wire                                cur_data_v,
    
    input   wire    [127:0]                     hist_vec,
    input   wire    [1:0]                       i_dst_id,
    input   wire    [3:0]                       i_n_pkt_4b,
    input   wire    [2:0]                       i_n_pkt_3b,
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






reg     [7:0]                                   mid_reg     [15:0];
reg                                             mid_reg_v;

always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        mid_reg[0]                              <=              8'd0;
        mid_reg[1]                              <=              8'd0;
        mid_reg[2]                              <=              8'd0;
        mid_reg[3]                              <=              8'd0;
        mid_reg[4]                              <=              8'd0;
        mid_reg[5]                              <=              8'd0;
        mid_reg[6]                              <=              8'd0;
        mid_reg[7]                              <=              8'd0;
        mid_reg[8]                              <=              8'd0;
        mid_reg[9]                              <=              8'd0;
        mid_reg[10]                             <=              8'd0;
        mid_reg[11]                             <=              8'd0;
        mid_reg[12]                             <=              8'd0;
        mid_reg[13]                             <=              8'd0;
        mid_reg[14]                             <=              8'd0;
        mid_reg[15]                             <=              8'd0;
    end
    else begin
        mid_reg[0]                              <=              hist_vec[7:0];
        mid_reg[1]                              <=              hist_vec[15:8];
        mid_reg[2]                              <=              hist_vec[23:16];
        mid_reg[3]                              <=              hist_vec[31:24];
        mid_reg[4]                              <=              hist_vec[39:32];
        mid_reg[5]                              <=              hist_vec[47:40];
        mid_reg[6]                              <=              hist_vec[55:48];
        mid_reg[7]                              <=              hist_vec[63:56];
        mid_reg[8]                              <=              hist_vec[71:64];
        mid_reg[9]                              <=              hist_vec[79:72];
        mid_reg[10]                             <=              hist_vec[87:80];
        mid_reg[11]                             <=              hist_vec[95:88];
        mid_reg[12]                             <=              hist_vec[103:96];
        mid_reg[13]                             <=              hist_vec[111:104];
        mid_reg[14]                             <=              hist_vec[119:112];
        mid_reg[15]                             <=              hist_vec[127:120];
    end
end





















always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        vec_reg[0]                              <=              8'd0;
        vec_reg[1]                              <=              8'd0;
        vec_reg[2]                              <=              8'd0;
        vec_reg[3]                              <=              8'd0;
        vec_reg[4]                              <=              8'd0;
        vec_reg[5]                              <=              8'd0;
        vec_reg[6]                              <=              8'd0;
        vec_reg[7]                              <=              8'd0;
        vec_reg[8]                              <=              8'd0;
        vec_reg[9]                              <=              8'd0;
        vec_reg[10]                             <=              8'd0;
        vec_reg[11]                             <=              8'd0;
        vec_reg[12]                             <=              8'd0;
        vec_reg[13]                             <=              8'd0;
        vec_reg[14]                             <=              8'd0;
        vec_reg[15]                             <=              8'd0;
    end
    else begin
        if(cur_data_v & i_en) begin
            // double dir
            if (i_dst_id == 2'b11) begin
                if (i_n_pkt_4b != 4'b1111) begin
                    vec_reg[i_n_pkt_4b]         <=              cur_data;
                end
                else begin
                    vec_reg[0]                  <=              mid_reg[1];
                    vec_reg[1]                  <=              mid_reg[2];
                    vec_reg[2]                  <=              mid_reg[3];
                    vec_reg[3]                  <=              mid_reg[4];
                    vec_reg[4]                  <=              mid_reg[5];
                    vec_reg[5]                  <=              mid_reg[6];
                    vec_reg[6]                  <=              mid_reg[7];
                    vec_reg[7]                  <=              mid_reg[8];
                    vec_reg[8]                  <=              mid_reg[9];
                    vec_reg[9]                  <=              mid_reg[10];
                    vec_reg[10]                 <=              mid_reg[11];
                    vec_reg[11]                 <=              mid_reg[12];
                    vec_reg[12]                 <=              mid_reg[13];
                    vec_reg[13]                 <=              mid_reg[14];
                    vec_reg[14]                 <=              mid_reg[15];
                    vec_reg[15]                 <=              cur_data;
                end
            end

            // single dir
            else if (i_dst_id == 2'b01 || i_dst_id == 2'b10) begin
                if (i_n_pkt_3b != 3'b111) begin
                    vec_reg[i_n_pkt_3b]         <=              cur_data;
                end
                else begin
                    vec_reg[0]                  <=              mid_reg[1];
                    vec_reg[1]                  <=              mid_reg[2];
                    vec_reg[2]                  <=              mid_reg[3];
                    vec_reg[3]                  <=              mid_reg[4];
                    vec_reg[4]                  <=              mid_reg[5];
                    vec_reg[5]                  <=              mid_reg[6];
                    vec_reg[6]                  <=              mid_reg[7];
                    vec_reg[7]                  <=              cur_data;
                end
            end
        end
    end
end


reg     [1:0]                                   dst_id_r0;

always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        vec_feature_v                           <=              1'd0;
        dst_id                                  <=              2'b00;
        dst_id_r0                               <=              2'b00;
        mid_reg_v                               <=              1'b0;
    end
    else begin
        mid_reg_v                               <=              cur_data_v;
        dst_id_r0                               <=              i_dst_id;

        if(mid_reg_v) begin
            vec_feature_v                       <=              1'd1;
        end
        else begin
            vec_feature_v                       <=              1'd0;
        end
        dst_id                                  <=              dst_id_r0;
    end
end


endmodule