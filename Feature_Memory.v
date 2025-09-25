/* 

    2025/8/28   version1.1

*/
`include "define.v"

module Feature_Memory (
    input wire clk,
    input wire rst_n,

    // rd port
    input  wire         rd,
    input  wire [ `HASH_BW:0] rd_addr,
    output wire [127:0] o_mem_vector,
    output wire         o_mem_vector_v,
    output wire [ `HASH_BW:0] o_hash,

    // wr port
    input wire         wea,
    input wire [ `HASH_BW:0] wr_addr,
    input wire [127:0] wdata


);





  wire [127:0] mem_vector_w;
  reg  [127:0] mem_vector;
  reg  [ `HASH_BW:0] hash;
  reg  [ `HASH_BW:0] raddr_r0;
  assign o_hash = hash;
  assign o_mem_vector = mem_vector;

  always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
      mem_vector <= 'd0;
      hash       <= 'd0;
      raddr_r0   <= 'd0;
    end else begin
      mem_vector <= mem_vector_w;
      raddr_r0   <= rd_addr;
      hash       <= raddr_r0;
    end
  end


  reg rd_r0;
  reg rd_r1;
  reg mem_vector_v;
  assign o_mem_vector_v = mem_vector_v;

  always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
      rd_r0        <= 'd0;
      rd_r1        <= 'd0;
      mem_vector_v <= 'd0;
    end else begin
      rd_r0        <= rd;
      rd_r1        <= rd_r0;
      mem_vector_v <= rd_r0;
    end
  end



  Feature_Shared_Memory u_Feature_Shared_Memory (
      // wr port
      .addra(wr_addr),
      .clka (clk),
      .dina (wdata),
      .wea  (wea),

      // rd port
      .addrb(rd_addr),
      .clkb (clk),
      .doutb(mem_vector_w)
  );



endmodule
