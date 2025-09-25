`include "define.v"


module Cache_Pipe (
    input         clk,
    input         rst_n,     // 低电平复位
    input [ `HASH_BW:0] i_hash,    // 12bit输入信号
    input [127:0] i_feature,

    output [ `HASH_BW:0] o_hash,    // 延迟10个cycle后的输出
    output [127:0] o_feature
);

  // 定义一个10级的寄存器链，用于延迟
  reg [`HASH_BW:0] hash_reg[9:0];

  // 时序逻辑：每个时钟上升沿将数据向前移位
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      hash_reg[0] <= 12'd0;
      hash_reg[1] <= 12'd0;
      hash_reg[2] <= 12'd0;
      hash_reg[3] <= 12'd0;
      hash_reg[4] <= 12'd0;
      hash_reg[5] <= 12'd0;
      hash_reg[6] <= 12'd0;
      hash_reg[7] <= 12'd0;
      hash_reg[8] <= 12'd0;
      hash_reg[9] <= 12'd0;
    end else begin
      // 移位操作
      hash_reg[0] <= i_hash;  // 第一级寄存输入
      hash_reg[1] <= hash_reg[0];  // 依次后移
      hash_reg[2] <= hash_reg[1];
      hash_reg[3] <= hash_reg[2];
      hash_reg[4] <= hash_reg[3];
      hash_reg[5] <= hash_reg[4];
      hash_reg[6] <= hash_reg[5];
      hash_reg[7] <= hash_reg[6];
      hash_reg[8] <= hash_reg[7];
      hash_reg[9] <= hash_reg[8];  // 第十级输出
    end
  end
  assign o_hash = hash_reg[9];

  
  
  reg [127:0] feature_reg[9:0];
  // 时序逻辑：每个时钟上升沿将数据向前移位
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      feature_reg[0] <= 12'd0;
      feature_reg[1] <= 12'd0;
      feature_reg[2] <= 12'd0;
      feature_reg[3] <= 12'd0;
      feature_reg[4] <= 12'd0;
      feature_reg[5] <= 12'd0;
      feature_reg[6] <= 12'd0;
      feature_reg[7] <= 12'd0;
      feature_reg[8] <= 12'd0;
      feature_reg[9] <= 12'd0;
    end else begin
      // 移位操作
      feature_reg[0] <= i_feature;  // 第一级寄存输入
      feature_reg[1] <= feature_reg[0];  // 依次后移
      feature_reg[2] <= feature_reg[1];
      feature_reg[3] <= feature_reg[2];
      feature_reg[4] <= feature_reg[3];
      feature_reg[5] <= feature_reg[4];
      feature_reg[6] <= feature_reg[5];
      feature_reg[7] <= feature_reg[6];
      feature_reg[8] <= feature_reg[7];
      feature_reg[9] <= feature_reg[8];  // 第十级输出
    end
  end

  // 输出最后一级寄存器的值
  assign o_feature = feature_reg[9];

endmodule
