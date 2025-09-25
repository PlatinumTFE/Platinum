/* 
    This module is for calculate feature with averaging operations, 
    like packet-per-second, byte-per-second, average packet size a-
    nd average packet arit.

    A 8-bit unsigned integer divider is implement in this module.

*/


module Mean_Var_Unit (
    input              clk,
    input              rst_n,

    input   wire  [7:0]       src1,
    input   wire  [7:0]       src2,
    input   wire  [7:0]       src3,
    input   wire  [7:0]       n_pkt,
    input   wire              vld,
    input   wire    [3:0]     i_dst_id,

    output  wire    [7:0]       o_x_mean,
    output  wire    [7:0]       o_x_var,
    output  wire    [7:0]       o_x_sq,
    output  wire                o_data_v,
    output  wire    [3:0]       o_dst_id
);


assign  o_x_mean                =   x_mean;
assign  o_x_var                 =   x_var;
assign  o_x_sq                  =   x_sq;

wire    [7:0]                       x_mean_w;
wire                                x_mean_ack_w;

divfunc_bak div_x_mean(
    .clk                            (clk),
    .rst_n                          (rst_n),
    .a                              (src1),
    .b                              (n_pkt),
    .vld                            (vld),
    .quo                            (x_mean_w),
    .rem                            (),
    .ack                            (x_mean_ack_w)
);



reg     [7:0]                       x_mean_sq;
reg     [7:0]                       x_mean;
reg                                 x_mean_ack;
reg     [7:0]                       x_sq;


always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        x_mean_ack                  <=      1'b0;
        x_mean_sq                   <=      'd0;
        x_sq                        <=      'd0;
    end
    else begin
        x_mean_ack                  <=      x_mean_ack_w;
        x_mean                      <=      x_mean_w;

        if(x_mean_ack)
            x_mean_sq                   <=      x_mean * x_mean;

        if (vld)
            x_sq                        <=      src2 + src3;
    end
end






wire    [7:0]                       x_sq_mean_w;
wire                                x_sq_mean_ack_w;
reg     [7:0]                       x_sq_mean;
reg                                 x_sq_mean_ack;

divfunc_bak div_x_sq_mean(
    .clk                            (clk),
    .rst_n                          (rst_n),
    .a                              (x_sq),
    .b                              (n_pkt),
    .vld                            (vld),
    .quo                            (x_sq_mean_w),
    .rem                            (),
    .ack                            (x_sq_mean_ack_w)
);



always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        x_sq_mean_ack                  <=      1'b0;
        x_var                          <=      'd0;
        x_sq_mean                      <=      'd0;
        dst_id                         <=      'd0;
    end
    else begin
        x_sq_mean_ack                  <=      x_sq_mean_ack_w;
        x_sq_mean                      <=      x_sq_mean_w;
        x_var                          <=      x_mean_sq - x_sq_mean;
        dst_id                         <=      i_dst_id;
    end
end



reg     [7:0]                       x_var;
reg     [3:0]                       dst_id;
reg                                 data_v;
assign  o_dst_id            =       dst_id;




always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        data_v                          <=      1'b0;
    end
    else begin
        data_v                          <=      x_sq_mean_ack;
    end
end


assign  o_data_v                        =       data_v;



endmodule