/*  
    
    2025/8/29   for TFE version1.1

 */
`include "define.v"


module Programmable_Stage2 (
    input wire clk,
    input wire rst_n,

    input wire [127:0] i_frf_vector,
    input wire [127:0] i_mem_vector,
    input wire         vector_v,
    input wire [ `HASH_BW:0] i_hash,

    input wire [13:0] i_mm_alu0_inst,
    input wire [13:0] i_mm_alu1_inst,

    input wire [6:0] i_vec_alu0_inst,
    input wire [6:0] i_vec_alu1_inst,

    input wire [5:0] i_hist_alu0_inst,
    input wire [5:0] i_hist_alu1_inst,

    input wire [13:0] i_mv_alu0_inst,
    input wire [13:0] i_mv_alu1_inst,

    output wire [7:0] o_mm_alu0_src1,
    output wire [7:0] o_mm_alu0_src2,
    output wire       o_mm_alu0_mode,   // 0=min, 1=max
    output wire       o_mm_alu0_en,
    output wire [3:0] o_mm_alu0_dst_id,

    output wire [7:0] o_mm_alu1_src1,
    output wire [7:0] o_mm_alu1_src2,
    output wire       o_mm_alu1_mode,   // 0=min, 1=max
    output wire       o_mm_alu1_en,
    output wire [3:0] o_mm_alu1_dst_id,

    output wire [  1:0] o_vec_alu0_dst_id,  // 01=63:0, 10=127:64, 11=127:0
    output wire         o_vec_alu0_en,
    output wire [  7:0] o_vec_alu0_src1,
    output wire [127:0] o_vec_alu0_src2,
    output wire [  7:0] o_vec_alu0_n_pkt,

    output wire [  1:0] o_vec_alu1_dst_id,  // 01=63:0, 10=127:64, 11=127:0
    output wire         o_vec_alu1_en,
    output wire [  7:0] o_vec_alu1_src1,
    output wire [127:0] o_vec_alu1_src2,
    output wire [  7:0] o_vec_alu1_n_pkt,

    output wire [ 7:0] o_hist_alu0_src1,
    output wire [63:0] o_hist_alu0_src2,
    output wire        o_hist_alu0_en,
    output wire [ 3:0] o_hist_alu0_dst_id,

    output wire [ 7:0] o_hist_alu1_src1,
    output wire [63:0] o_hist_alu1_src2,
    output wire        o_hist_alu1_en,
    output wire [ 3:0] o_hist_alu1_dst_id,

    output wire [7:0] o_mv_alu0_src1,
    output wire [7:0] o_mv_alu0_src2,
    output wire [7:0] o_mv_alu0_src3,
    output wire       o_mv_alu0_en,
    output wire [3:0] o_mv_alu0_dst_id,
    output wire [7:0] o_mv_alu0_n_pkt,

    output wire [7:0] o_mv_alu1_src1,
    output wire [7:0] o_mv_alu1_src2,
    output wire [7:0] o_mv_alu1_src3,
    output wire       o_mv_alu1_en,
    output wire [3:0] o_mv_alu1_dst_id,
    output wire [7:0] o_mv_alu1_n_pkt
);


  // global info
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  wire [ 7:0] pkt_dir;
  wire [ 7:0] pkt_size;
  wire [ 7:0] pkt_arit;
  wire [ 7:0] o1_sel0;
  wire [31:0] o1_feature_vec;
  wire [ 7:0] n_pkt_master_w;
  wire [ 7:0] n_pkt_slave_w;

  assign pkt_dir        = i_frf_vector[7:0];
  assign pkt_size       = i_frf_vector[15:8];
  assign pkt_arit       = i_frf_vector[23:16];
  assign o1_sel0        = i_frf_vector[31:24];
  assign o1_feature_vec = i_frf_vector[31:0];

  assign n_pkt_master_w = i_frf_vector[39:32];
  assign n_pkt_slave_w  = i_frf_vector[87:80];



  /* MM ALU0 Decoding */
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  // mm_alu0 decoding
  wire [1:0] mm_alu0_src1_id_w;
  wire [3:0] mm_alu0_src2_id_w;
  wire [3:0] mm_alu0_dst_id_w;
  wire [1:0] mm_alu0_dir_w;
  wire       mm_alu0_en_w;
  wire       mm_alu0_mode_w;

  assign mm_alu0_src1_id_w = i_mm_alu0_inst[13:12];
  assign mm_alu0_src2_id_w = i_mm_alu0_inst[11:8];
  assign mm_alu0_dst_id_w = i_mm_alu0_inst[7:4];
  assign mm_alu0_dir_w = i_mm_alu0_inst[3:2];
  assign mm_alu0_en_w = i_mm_alu0_inst[1];
  assign mm_alu0_mode_w = i_mm_alu0_inst[0];


  // mm_alu0 ctrl
  reg [3:0] mm_alu0_dst_id;
  reg       mode_alu0;  // 0=min, 1=max
  reg       mm_alu0_en;

  always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
      mm_alu0_en     <= 'd0;
      mode_alu0      <= 'd0;
      mm_alu0_dst_id <= 'd0;
    end else begin
      if (mm_alu0_en_w == 'b0) begin
        mm_alu0_en     <= 'd0;
        mode_alu0      <= 'd0;
        mm_alu0_dst_id <= 'd0;
      end else begin
        case (mm_alu0_dir_w)
          // master dir
          2'b01: begin
            if (pkt_dir == 1'b1) begin
              mm_alu0_en <= 'd1;
            end else begin
              mm_alu0_en <= 'd0;
            end
          end

          // slave dir
          2'b10: begin
            if (pkt_dir == 1'b1) begin
              mm_alu0_en <= 'd0;
            end else begin
              mm_alu0_en <= 'd1;
            end
          end

          // double dir
          2'b11: begin
            mm_alu0_en <= 'd1;
          end

          default: begin
            mm_alu0_en <= 'd0;
          end
        endcase

        mode_alu0      <= mm_alu0_mode_w;
        mm_alu0_dst_id <= mm_alu0_dst_id_w;
      end
    end
  end


  // mm alu0 data
  reg [7:0] mm_alu0_src1;
  reg [7:0] mm_alu0_src2;

  always @(posedge clk) begin
    case (mm_alu0_src1_id_w)
      2'b00: mm_alu0_src1 <= o1_feature_vec[7:0];
      2'b01: mm_alu0_src1 <= o1_feature_vec[15:8];
      2'b10: mm_alu0_src1 <= o1_feature_vec[23:16];
      2'b11: mm_alu0_src1 <= o1_feature_vec[31:24];
    endcase

    case (mm_alu0_src2_id_w)
      4'b0000: mm_alu0_src2 <= i_mem_vector[7:0];
      4'b0001: mm_alu0_src2 <= i_mem_vector[15:8];
      4'b0010: mm_alu0_src2 <= i_mem_vector[23:16];
      4'b0011: mm_alu0_src2 <= i_mem_vector[31:24];
      4'b0100: mm_alu0_src2 <= i_mem_vector[39:32];
      4'b0101: mm_alu0_src2 <= i_mem_vector[47:40];
      4'b0110: mm_alu0_src2 <= i_mem_vector[55:48];
      4'b0111: mm_alu0_src2 <= i_mem_vector[63:56];
      4'b1000: mm_alu0_src2 <= i_mem_vector[71:64];
      4'b1001: mm_alu0_src2 <= i_mem_vector[79:72];
      4'b1010: mm_alu0_src2 <= i_mem_vector[87:80];
      4'b1011: mm_alu0_src2 <= i_mem_vector[95:88];
      4'b1100: mm_alu0_src2 <= i_mem_vector[103:96];
      4'b1101: mm_alu0_src2 <= i_mem_vector[111:104];
      4'b1110: mm_alu0_src2 <= i_mem_vector[119:112];
      4'b1111: mm_alu0_src2 <= i_mem_vector[127:120];
    endcase
  end


  // mm alu0 output
  assign o_mm_alu0_src1 = mm_alu0_src1;
  assign o_mm_alu0_src2 = mm_alu0_src2;
  assign o_mm_alu0_mode = mode_alu0;
  assign o_mm_alu0_en = mm_alu0_en;
  assign o_mm_alu0_dst_id = mm_alu0_dst_id;







  /* MM ALU1 Decoding */
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  // mm_alu1 decoding
  wire [1:0] mm_alu1_src1_id_w;
  wire [3:0] mm_alu1_src2_id_w;
  wire [3:0] mm_alu1_dst_id_w;
  wire [1:0] mm_alu1_dir_w;
  wire       mm_alu1_en_w;
  wire       mm_alu1_mode_w;

  assign mm_alu1_src1_id_w = i_mm_alu1_inst[13:12];
  assign mm_alu1_src2_id_w = i_mm_alu1_inst[11:8];
  assign mm_alu1_dst_id_w = i_mm_alu1_inst[7:4];
  assign mm_alu1_dir_w = i_mm_alu1_inst[3:2];
  assign mm_alu1_en_w = i_mm_alu1_inst[1];
  assign mm_alu1_mode_w = i_mm_alu1_inst[0];

  // mm_alu1 ctrl
  reg [3:0] mm_alu1_dst_id;
  reg       mode_alu1;  // 0=min, 1=max
  reg       mm_alu1_en;

  always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
      mm_alu1_en     <= 'd0;
      mode_alu1      <= 'd0;
      mm_alu1_dst_id <= 'd0;
    end else begin
      if (mm_alu1_en_w == 'b0) begin
        mm_alu1_en     <= 'd0;
        mode_alu1      <= 'd0;
        mm_alu1_dst_id <= 'd0;
      end else begin
        case (mm_alu1_dir_w)
          // master dir
          2'b01: begin
            if (pkt_dir == 1'b1) begin
              mm_alu1_en <= 'd1;
            end else begin
              mm_alu1_en <= 'd0;
            end
          end

          // slave dir
          2'b10: begin
            if (pkt_dir == 1'b1) begin
              mm_alu1_en <= 'd0;
            end else begin
              mm_alu1_en <= 'd1;
            end
          end

          // double dir
          2'b11: begin
            mm_alu1_en <= 'd1;
          end

          default: begin
            mm_alu1_en <= 'd0;
          end
        endcase

        mode_alu1      <= mm_alu1_mode_w;
        mm_alu1_dst_id <= mm_alu1_dst_id_w;
      end
    end
  end

  // mm alu1 data
  reg [7:0] mm_alu1_src1;
  reg [7:0] mm_alu1_src2;

  always @(posedge clk) begin
    case (mm_alu1_src1_id_w)
      2'b00: mm_alu1_src1 <= o1_feature_vec[7:0];
      2'b01: mm_alu1_src1 <= o1_feature_vec[15:8];
      2'b10: mm_alu1_src1 <= o1_feature_vec[23:16];
      2'b11: mm_alu1_src1 <= o1_feature_vec[31:24];
    endcase

    case (mm_alu1_src2_id_w)
      4'b0000: mm_alu1_src2 <= i_mem_vector[7:0];
      4'b0001: mm_alu1_src2 <= i_mem_vector[15:8];
      4'b0010: mm_alu1_src2 <= i_mem_vector[23:16];
      4'b0011: mm_alu1_src2 <= i_mem_vector[31:24];
      4'b0100: mm_alu1_src2 <= i_mem_vector[39:32];
      4'b0101: mm_alu1_src2 <= i_mem_vector[47:40];
      4'b0110: mm_alu1_src2 <= i_mem_vector[55:48];
      4'b0111: mm_alu1_src2 <= i_mem_vector[63:56];
      4'b1000: mm_alu1_src2 <= i_mem_vector[71:64];
      4'b1001: mm_alu1_src2 <= i_mem_vector[79:72];
      4'b1010: mm_alu1_src2 <= i_mem_vector[87:80];
      4'b1011: mm_alu1_src2 <= i_mem_vector[95:88];
      4'b1100: mm_alu1_src2 <= i_mem_vector[103:96];
      4'b1101: mm_alu1_src2 <= i_mem_vector[111:104];
      4'b1110: mm_alu1_src2 <= i_mem_vector[119:112];
      4'b1111: mm_alu1_src2 <= i_mem_vector[127:120];
    endcase
  end

  // mm alu1 output
  assign o_mm_alu1_src1 = mm_alu1_src1;
  assign o_mm_alu1_src2 = mm_alu1_src2;
  assign o_mm_alu1_mode = mode_alu1;
  assign o_mm_alu1_en = mm_alu1_en;
  assign o_mm_alu1_dst_id = mm_alu1_dst_id;



  /* Vec alu0 Decoding */
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////

  wire [1:0] vec_alu0_src_id_w;
  wire [1:0] vec_alu0_dir_w;
  wire [1:0] vec_alu0_dst_id_w;
  wire       vec_alu0_en_w;

  assign vec_alu0_src_id_w = i_vec_alu0_inst[6:5];
  assign vec_alu0_dir_w = i_vec_alu0_inst[4:3];
  assign vec_alu0_dst_id_w = i_vec_alu0_inst[2:1];
  assign vec_alu0_en_w = i_vec_alu0_inst[0];
  assign o_vec_alu0_src2 = vec_alu0_src2;
  assign o_vec_alu0_n_pkt = vec_alu0_n_pkt;

  // vec_alu0 ctrl and data
  reg [  1:0] vec_alu0_dst_id;
  reg [  1:0] vec_alu0_src_id;
  reg         vec_alu0_en;
  reg [127:0] vec_alu0_src2;
  reg [  7:0] vec_alu0_n_pkt;


  assign o_vec_alu0_dst_id = vec_alu0_dst_id;
  assign o_vec_alu0_en     = vec_alu0_en;

  always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
      vec_alu0_en     <= 'd0;
      vec_alu0_dst_id <= 'd0;
      vec_alu0_src_id <= 'd0;
      vec_alu0_src2   <= 'd0;
      vec_alu0_n_pkt  <= 'd0;
    end else begin
      if (vec_alu0_en_w == 'b0) begin
        vec_alu0_en     <= 'd0;
        vec_alu0_dst_id <= 'd0;
        vec_alu0_src_id <= 'd0;
      end else begin
        case (vec_alu0_dir_w)
          // master dir
          2'b01: begin
            if (pkt_dir == 1'b1) begin
              vec_alu0_en    <= 'd1;
              vec_alu0_n_pkt <= n_pkt_master_w - 'd1;
            end else begin
              vec_alu0_en <= 'd0;
            end
          end

          // slave dir
          2'b10: begin
            if (pkt_dir == 1'b1) begin
              vec_alu0_en <= 'd0;
            end else begin
              vec_alu0_en    <= 'd1;
              vec_alu0_n_pkt <= n_pkt_slave_w - 'd1;
            end
          end

          // double dir
          2'b11: begin
            vec_alu0_en    <= 'd1;
            vec_alu0_n_pkt <= n_pkt_slave_w + n_pkt_master_w - 'd1;
          end

          default: begin
            vec_alu0_en <= 'd0;
          end
        endcase

        vec_alu0_src_id <= vec_alu0_src_id_w;
        vec_alu0_dst_id <= vec_alu0_dst_id_w;
        vec_alu0_src2   <= i_mem_vector;
      end
    end
  end



  reg [7:0] vec_alu0_src1;
  assign o_vec_alu0_src1 = vec_alu0_src1;

  always @(posedge clk) begin
    case (vec_alu0_src_id_w)
      2'b00: vec_alu0_src1 <= o1_feature_vec[7:0];
      2'b01: vec_alu0_src1 <= o1_feature_vec[15:8];
      2'b10: vec_alu0_src1 <= o1_feature_vec[23:16];
      2'b11: vec_alu0_src1 <= o1_feature_vec[31:24];
    endcase
  end














  /* Vec alu1 Decoding */
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////

  wire [1:0] vec_alu1_src_id_w;
  wire [1:0] vec_alu1_dir_w;
  wire [1:0] vec_alu1_dst_id_w;
  wire       vec_alu1_en_w;

  assign vec_alu1_src_id_w = i_vec_alu1_inst[6:5];
  assign vec_alu1_dir_w = i_vec_alu1_inst[4:3];
  assign vec_alu1_dst_id_w = i_vec_alu1_inst[2:1];
  assign vec_alu1_en_w = i_vec_alu1_inst[0];
  assign o_vec_alu1_src2 = vec_alu1_src2;
  assign o_vec_alu1_n_pkt = vec_alu1_n_pkt;

  // vec_alu1 ctrl and data
  reg [  1:0] vec_alu1_dst_id;
  reg [  1:0] vec_alu1_src_id;
  reg         vec_alu1_en;
  reg [127:0] vec_alu1_src2;
  reg [  7:0] vec_alu1_n_pkt;


  assign o_vec_alu1_dst_id = vec_alu1_dst_id;
  assign o_vec_alu1_en     = vec_alu1_en;

  always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
      vec_alu1_en     <= 'd0;
      vec_alu1_dst_id <= 'd0;
      vec_alu1_src_id <= 'd0;
      vec_alu1_src2   <= 'd0;
      vec_alu1_n_pkt  <= 'd0;
    end else begin
      if (vec_alu1_en_w == 'b0) begin
        vec_alu1_en     <= 'd0;
        vec_alu1_dst_id <= 'd0;
        vec_alu1_src_id <= 'd0;
      end else begin
        case (vec_alu1_dir_w)
          // master dir
          2'b01: begin
            if (pkt_dir == 1'b1) begin
              vec_alu1_en    <= 'd1;
              vec_alu1_n_pkt <= n_pkt_master_w - 'd1;
            end else begin
              vec_alu1_en <= 'd0;
            end
          end

          // slave dir
          2'b10: begin
            if (pkt_dir == 1'b1) begin
              vec_alu1_en <= 'd0;
            end else begin
              vec_alu1_en    <= 'd1;
              vec_alu1_n_pkt <= n_pkt_slave_w - 'd1;
            end
          end

          // double dir
          2'b11: begin
            vec_alu1_en    <= 'd1;
            vec_alu1_n_pkt <= n_pkt_slave_w + n_pkt_master_w - 'd1;
          end

          default: begin
            vec_alu1_en <= 'd0;
          end
        endcase

        vec_alu1_src_id <= vec_alu1_src_id_w;
        vec_alu1_dst_id <= vec_alu1_dst_id_w;
        vec_alu1_src2   <= i_mem_vector;
      end
    end
  end



  reg [7:0] vec_alu1_src1;
  assign o_vec_alu1_src1 = vec_alu1_src1;

  always @(posedge clk) begin
    case (vec_alu1_src_id_w)
      2'b00: vec_alu1_src1 <= o1_feature_vec[7:0];
      2'b01: vec_alu1_src1 <= o1_feature_vec[15:8];
      2'b10: vec_alu1_src1 <= o1_feature_vec[23:16];
      2'b11: vec_alu1_src1 <= o1_feature_vec[31:24];
    endcase
  end




  /* Hist alu0 Decoding */
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////


  // hist_alu0 decoding
  wire [1:0] hist_alu0_src1_id_w;
  wire       hist_alu0_dst_id_w;
  wire [1:0] hist_alu0_dir_w;
  wire       hist_alu0_en_w;

  assign hist_alu0_src1_id_w = i_hist_alu0_inst[5:4];
  assign hist_alu0_dir_w = i_hist_alu0_inst[3:2];
  assign hist_alu0_dst_id_w = i_hist_alu0_inst[1];
  assign hist_alu0_en_w = i_hist_alu0_inst[0];

  // hist_alu0 ctrl
  reg hist_alu0_dst_id;
  reg hist_alu0_en;

  always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
      hist_alu0_en     <= 'd0;
      hist_alu0_dst_id <= 'd0;
    end else begin
      if (hist_alu0_en_w == 'b0) begin
        hist_alu0_en     <= 'd0;
        hist_alu0_dst_id <= 'd0;
      end else begin
        case (hist_alu0_dir_w)
          // master dir
          2'b01: begin
            if (pkt_dir == 1'b1) begin
              hist_alu0_en <= 'd1;
            end else begin
              hist_alu0_en <= 'd0;
            end
          end

          // slave dir
          2'b10: begin
            if (pkt_dir == 1'b1) begin
              hist_alu0_en <= 'd0;
            end else begin
              hist_alu0_en <= 'd1;
            end
          end

          // double dir
          2'b11: begin
            hist_alu0_en <= 'd1;
          end

          default: begin
            hist_alu0_en <= 'd0;
          end
        endcase

        hist_alu0_dst_id <= hist_alu0_dst_id_w;
      end
    end
  end


  // hist alu0 data
  reg [ 7:0] hist_alu0_src1;
  reg [63:0] hist_alu0_src2;

  always @(posedge clk) begin
    case (hist_alu0_src1_id_w)
      2'b00: hist_alu0_src1 <= o1_feature_vec[7:0];
      2'b01: hist_alu0_src1 <= o1_feature_vec[15:8];
      2'b10: hist_alu0_src1 <= o1_feature_vec[23:16];
      2'b11: hist_alu0_src1 <= o1_feature_vec[31:24];
    endcase

    case (hist_alu0_dst_id_w)
      1'b0: hist_alu0_src2 <= i_mem_vector[63:0];
      1'b1: hist_alu0_src2 <= i_mem_vector[127:64];
    endcase
  end


  // hist alu0 output
  assign o_hist_alu0_src1 = hist_alu0_src1;
  assign o_hist_alu0_src2 = hist_alu0_src2;
  assign o_hist_alu0_en = hist_alu0_en;
  assign o_hist_alu0_dst_id = hist_alu0_dst_id;



  /* Hist alu1 Decoding */
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////


  // hist_alu1 decoding
  wire [1:0] hist_alu1_src1_id_w;
  wire       hist_alu1_dst_id_w;
  wire [1:0] hist_alu1_dir_w;
  wire       hist_alu1_en_w;

  assign hist_alu1_src1_id_w = i_hist_alu1_inst[5:4];
  assign hist_alu1_dir_w = i_hist_alu1_inst[3:2];
  assign hist_alu1_dst_id_w = i_hist_alu1_inst[1];
  assign hist_alu1_en_w = i_hist_alu1_inst[0];

  // hist_alu1 ctrl
  reg hist_alu1_dst_id;
  reg hist_alu1_en;

  always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
      hist_alu1_en     <= 'd0;
      hist_alu1_dst_id <= 'd0;
    end else begin
      if (hist_alu1_en_w == 'b0) begin
        hist_alu1_en     <= 'd0;
        hist_alu1_dst_id <= 'd0;
      end else begin
        case (hist_alu1_dir_w)
          // master dir
          2'b01: begin
            if (pkt_dir == 1'b1) begin
              hist_alu1_en <= 'd1;
            end else begin
              hist_alu1_en <= 'd0;
            end
          end

          // slave dir
          2'b10: begin
            if (pkt_dir == 1'b1) begin
              hist_alu1_en <= 'd0;
            end else begin
              hist_alu1_en <= 'd1;
            end
          end

          // double dir
          2'b11: begin
            hist_alu1_en <= 'd1;
          end

          default: begin
            hist_alu1_en <= 'd0;
          end
        endcase

        hist_alu1_dst_id <= hist_alu1_dst_id_w;
      end
    end
  end


  // hist alu1 data
  reg [ 7:0] hist_alu1_src1;
  reg [63:0] hist_alu1_src2;

  always @(posedge clk) begin
    case (hist_alu1_src1_id_w)
      2'b00: hist_alu1_src1 <= o1_feature_vec[7:0];
      2'b01: hist_alu1_src1 <= o1_feature_vec[15:8];
      2'b10: hist_alu1_src1 <= o1_feature_vec[23:16];
      2'b11: hist_alu1_src1 <= o1_feature_vec[31:24];
    endcase

    case (hist_alu1_dst_id_w)
      1'b0: hist_alu1_src2 <= i_mem_vector[63:0];
      1'b1: hist_alu1_src2 <= i_mem_vector[127:64];
    endcase
  end


  // hist alu1 output
  assign o_hist_alu1_src1 = hist_alu1_src1;
  assign o_hist_alu1_src2 = hist_alu1_src2;
  assign o_hist_alu1_en = hist_alu1_en;
  assign o_hist_alu1_dst_id = hist_alu1_dst_id;







  /* MV ALU0 Decoding */
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  // mv_alu0 decoding
  wire       mv_alu0_src1_id_w;
  wire       mv_alu0_src2_id_w;
  wire [3:0] mv_alu0_src3_id_w;
  wire [3:0] mv_alu0_dst_id_w;
  wire [1:0] mv_alu0_dir_w;
  wire       mv_alu0_en_w;
  wire       mv_alu0_mode_w;

  assign mv_alu0_mode_w = i_mv_alu0_inst[13];
  assign mv_alu0_src1_id_w = i_mv_alu0_inst[12];
  assign mv_alu0_src2_id_w = i_mv_alu0_inst[11];
  assign mv_alu0_src3_id_w = i_mv_alu0_inst[10:7];
  assign mv_alu0_dir_w = i_mv_alu0_inst[6:5];
  assign mv_alu0_dst_id_w = i_mv_alu0_inst[4:1];
  assign mv_alu0_en_w = i_mv_alu0_inst[0];
  assign o_mv_alu0_n_pkt = mv_alu0_n_pkt;


  // mv_alu0 ctrl
  reg [3:0] mv_alu0_dst_id;
  reg       mv_alu0_en;
  reg [7:0] mv_alu0_n_pkt;

  always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
      mv_alu0_en     <= 'd0;
      mv_alu0_dst_id <= 'd0;
      mv_alu0_n_pkt  <= 'd0;
    end else begin
      if (mv_alu0_en_w == 'b0) begin
        mv_alu0_en     <= 'd0;
        mv_alu0_dst_id <= 'd0;
        mv_alu0_n_pkt  <= 'd0;
      end else begin
        case (mv_alu0_dir_w)
          // master dir
          2'b01: begin
            if (pkt_dir == 1'b1) begin
              mv_alu0_en <= 'd1;
              mv_alu0_n_pkt  <= n_pkt_master_w - 'd1;
            end else begin
              mv_alu0_en <= 'd0;
            end
          end

          // slave dir
          2'b10: begin
            if (pkt_dir == 1'b1) begin
              mv_alu0_en <= 'd0;
            end else begin
              mv_alu0_en <= 'd1;
              mv_alu0_n_pkt  <= n_pkt_slave_w - 'd1;
            end
          end

          // double dir
          2'b11: begin
            mv_alu0_en <= 'd1;
            mv_alu0_n_pkt  <= n_pkt_master_w + n_pkt_slave_w - 'd1;
          end

          default: begin
            mv_alu0_en <= 'd0;
          end
        endcase

        mv_alu0_dst_id <= mv_alu0_dst_id_w;
      end
    end
  end


  // mv alu0 data
  reg [7:0] mv_alu0_src1;
  reg [7:0] mv_alu0_src2;
  reg [7:0] mv_alu0_src3;

  always @(posedge clk) begin
    case (mv_alu0_src1_id_w)
      1'b0: mv_alu0_src1 <= o1_feature_vec[7:0];
      1'b1: mv_alu0_src1 <= o1_feature_vec[15:8];
    endcase

    case (mv_alu0_src2_id_w)
      1'b0: mv_alu0_src2 <= pkt_size;
      1'b1: mv_alu0_src2 <= pkt_arit;
    endcase

    case (mv_alu0_src3_id_w)
      4'b0000: mv_alu0_src3 <= i_mem_vector[7:0];
      4'b0001: mv_alu0_src3 <= i_mem_vector[15:8];
      4'b0010: mv_alu0_src3 <= i_mem_vector[23:16];
      4'b0011: mv_alu0_src3 <= i_mem_vector[31:24];
      4'b0100: mv_alu0_src3 <= i_mem_vector[39:32];
      4'b0101: mv_alu0_src3 <= i_mem_vector[47:40];
      4'b0110: mv_alu0_src3 <= i_mem_vector[55:48];
      4'b0111: mv_alu0_src3 <= i_mem_vector[63:56];
      4'b1000: mv_alu0_src3 <= i_mem_vector[71:64];
      4'b1001: mv_alu0_src3 <= i_mem_vector[79:72];
      4'b1010: mv_alu0_src3 <= i_mem_vector[87:80];
      4'b1011: mv_alu0_src3 <= i_mem_vector[95:88];
      4'b1100: mv_alu0_src3 <= i_mem_vector[103:96];
      4'b1101: mv_alu0_src3 <= i_mem_vector[111:104];
      4'b1110: mv_alu0_src3 <= i_mem_vector[119:112];
      4'b1111: mv_alu0_src3 <= i_mem_vector[127:120];
    endcase
  end


  // mv alu0 output
  assign o_mv_alu0_src1 = mv_alu0_src1;
  assign o_mv_alu0_src2 = mv_alu0_src2;
  assign o_mv_alu0_src3 = mv_alu0_src3;
  assign o_mv_alu0_en = mv_alu0_en;
  assign o_mv_alu0_dst_id = mv_alu0_dst_id;









/* MV ALU1 Decoding */
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  ////////////////////////////////////////////////////////////////////////////////////////////////////////////
  // mv_alu1 decoding
  wire       mv_alu1_src1_id_w;
  wire       mv_alu1_src2_id_w;
  wire [3:0] mv_alu1_src3_id_w;
  wire [3:0] mv_alu1_dst_id_w;
  wire [1:0] mv_alu1_dir_w;
  wire       mv_alu1_en_w;
  wire       mv_alu1_mode_w;

  assign mv_alu1_mode_w = i_mv_alu1_inst[13];
  assign mv_alu1_src1_id_w = i_mv_alu1_inst[12];
  assign mv_alu1_src2_id_w = i_mv_alu1_inst[11];
  assign mv_alu1_src3_id_w = i_mv_alu1_inst[10:7];
  assign mv_alu1_dir_w = i_mv_alu1_inst[6:5];
  assign mv_alu1_dst_id_w = i_mv_alu1_inst[4:1];
  assign mv_alu1_en_w = i_mv_alu1_inst[0];
  assign o_mv_alu1_n_pkt = mv_alu1_n_pkt;


  // mv_alu1 ctrl
  reg [3:0] mv_alu1_dst_id;
  reg       mv_alu1_en;
  reg [7:0] mv_alu1_n_pkt;

  always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin
      mv_alu1_en     <= 'd0;
      mv_alu1_dst_id <= 'd0;
      mv_alu1_n_pkt  <= 'd0;
    end else begin
      if (mv_alu1_en_w == 'b0) begin
        mv_alu1_en     <= 'd0;
        mv_alu1_dst_id <= 'd0;
        mv_alu1_n_pkt  <= 'd0;
      end else begin
        case (mv_alu1_dir_w)
          // master dir
          2'b01: begin
            if (pkt_dir == 1'b1) begin
              mv_alu1_en <= 'd1;
              mv_alu1_n_pkt  <= n_pkt_master_w - 'd1;
            end else begin
              mv_alu1_en <= 'd0;
            end
          end

          // slave dir
          2'b10: begin
            if (pkt_dir == 1'b1) begin
              mv_alu1_en <= 'd0;
            end else begin
              mv_alu1_en <= 'd1;
              mv_alu1_n_pkt  <= n_pkt_slave_w - 'd1;
            end
          end

          // double dir
          2'b11: begin
            mv_alu1_en <= 'd1;
            mv_alu1_n_pkt  <= n_pkt_master_w + n_pkt_slave_w - 'd1;
          end

          default: begin
            mv_alu1_en <= 'd0;
          end
        endcase

        mv_alu1_dst_id <= mv_alu1_dst_id_w;
      end
    end
  end


  // mv alu1 data
  reg [7:0] mv_alu1_src1;
  reg [7:0] mv_alu1_src2;
  reg [7:0] mv_alu1_src3;

  always @(posedge clk) begin
    case (mv_alu1_src1_id_w)
      1'b0: mv_alu1_src1 <= o1_feature_vec[7:0];
      1'b1: mv_alu1_src1 <= o1_feature_vec[15:8];
    endcase

    case (mv_alu1_src2_id_w)
      1'b0: mv_alu1_src2 <= pkt_size;
      1'b1: mv_alu1_src2 <= pkt_arit;
    endcase

    case (mv_alu1_src3_id_w)
      4'b0000: mv_alu1_src3 <= i_mem_vector[7:0];
      4'b0001: mv_alu1_src3 <= i_mem_vector[15:8];
      4'b0010: mv_alu1_src3 <= i_mem_vector[23:16];
      4'b0011: mv_alu1_src3 <= i_mem_vector[31:24];
      4'b0100: mv_alu1_src3 <= i_mem_vector[39:32];
      4'b0101: mv_alu1_src3 <= i_mem_vector[47:40];
      4'b0110: mv_alu1_src3 <= i_mem_vector[55:48];
      4'b0111: mv_alu1_src3 <= i_mem_vector[63:56];
      4'b1000: mv_alu1_src3 <= i_mem_vector[71:64];
      4'b1001: mv_alu1_src3 <= i_mem_vector[79:72];
      4'b1010: mv_alu1_src3 <= i_mem_vector[87:80];
      4'b1011: mv_alu1_src3 <= i_mem_vector[95:88];
      4'b1100: mv_alu1_src3 <= i_mem_vector[103:96];
      4'b1101: mv_alu1_src3 <= i_mem_vector[111:104];
      4'b1110: mv_alu1_src3 <= i_mem_vector[119:112];
      4'b1111: mv_alu1_src3 <= i_mem_vector[127:120];
    endcase
  end


  // mv alu1 output
  assign o_mv_alu1_src1 = mv_alu1_src1;
  assign o_mv_alu1_src2 = mv_alu1_src2;
  assign o_mv_alu1_src3 = mv_alu1_src3;
  assign o_mv_alu1_en = mv_alu1_en;
  assign o_mv_alu1_dst_id = mv_alu1_dst_id;


endmodule
