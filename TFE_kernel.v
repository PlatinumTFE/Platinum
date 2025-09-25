/*  
    version 1.0
    This file is the top file of kernel processing of TFE, which includes
    flow-tracking, 1-stage and 2-stage feature extracting, pushing ready
    feature to DL engine/RV core, receiving complete signal from exteral
    modules and free space.
    
    The main module in this top as listed:
    * flow_tracker: establish and free the tracking to a flow;
    * Main_Feature_Cache: storing 1-stage feature and temporate feature;
    * Buffer2alu: clk-align the data from main_feature_cache and flow_-
    tracker;
    * ALU_Cluster: processing 2-stage feature;
    * Interface_TFE2Ext: Preparing ready feature and its address to out-
    side memory and external processing elements (RV core and DL engine);
    * Inflight_Flow_Addr: Keeping the hash and r_hash of inflight flow,
    receving free signal from external PE and relasing free signal to fl-
    ow_tracker.


    25/7/15 version 1.1

    Modify
    * Re-construct the Tracker_11 (tracker.v).

    Remove
    * remove the flow_tracker (flow_tracker.v), Tracker_11 is directly in-
    tegrated in the TFE_kernel top.

    
*/
`include "define.v"
`define META_LEN 168


module  TFE_Kernel (
    input   wire                                clk,
    input   wire                                rst_n,

    // input ports from externel data plane
    input   wire    [31:0]                      hash, // hash value of packet
    input   wire    [31:0]                      r_hash, // hash value of reverse direction
    input   wire                                hash_v,
    input   wire    [15:0]                      pkt_arvt,
    input   wire    [15:0]                      pkt_size,
    
    // flag input
    input   wire                                i_rst_flag,
    input   wire                                i_syn_flag,
    input   wire                                i_fin_flag,
    input   wire                                i_ack_flag,
    input   wire                                i_urg_flag,
    input   wire                                i_push_flag,
    input   wire    [7:0]                       i_wind_size,
    input   wire    [3:0]                       i_header_size,

    // input inst
    input   wire    [95:0]                      i_inst,

    (* DONT_TOUCH = "yes" *)  output                                      o_feature


);


wire    [0:0]                                   pkt_dir_tracker2frf;
wire    [7:0]                                   pkt_size_tracker2frf;
wire    [7:0]                                   pkt_arit_tracker2frf;
wire    [7:0]                                   wind_size_tracker2frf;
wire    [7:0]                                   header_size_tracker2frf;

wire    [7:0]                                   n_pkt_master_tracker2frf;
wire    [7:0]                                   flow_durt_master_tracker2frf;
wire    [7:0]                                   flow_size_master_tracker2frf;
wire    [7:0]                                   rst_cnter_master_tracker2frf;
wire    [7:0]                                   syn_cnter_master_tracker2frf;
wire    [7:0]                                   fin_cnter_master_tracker2frf;
wire    [7:0]                                   ack_cnter_master_tracker2frf;
wire    [7:0]                                   urg_cnter_master_tracker2frf;
wire    [7:0]                                   push_cnter_master_tracker2frf;

wire    [7:0]                                   n_pkt_slave_tracker2frf;
wire    [7:0]                                   flow_durt_slave_tracker2frf;
wire    [7:0]                                   flow_size_slave_tracker2frf;
wire    [7:0]                                   rst_cnter_slave_tracker2frf;
wire    [7:0]                                   syn_cnter_slave_tracker2frf;
wire    [7:0]                                   fin_cnter_slave_tracker2frf;
wire    [7:0]                                   ack_cnter_slave_tracker2frf;
wire    [7:0]                                   urg_cnter_slave_tracker2frf;
wire    [7:0]                                   push_cnter_slave_tracker2frf;

wire                                                    feature_v_track2frf;
wire    [`HASH_BW:0]                                  master_hash_track2frf;


(* DONT_TOUCH = "yes" *) Tracker_11 Flow_Tracker_Imp (
    // basic input
    .clk                                        (clk),
    .rst_n                                      (rst_n),
    .hash                                       (hash),
    .r_hash                                     (r_hash),
    .hash_v                                     (hash_v),

    // O(1) input
    .pkt_arvt                                   (pkt_arvt),
    .i_pkt_size                                 (pkt_size),

    // flag input
    .i_rst_flag                                 (i_rst_flag),
    .i_syn_flag                                 (i_syn_flag),
    .i_fin_flag                                 (i_fin_flag),
    .i_ack_flag                                 (i_ack_flag),
    .i_urg_flag                                 (i_urg_flag),
    .i_push_flag                                (i_push_flag),
    .i_wind_size                                (i_wind_size),
    .i_header_size                              (i_header_size),

    // five O(1) output
    .o_pkt_dir                                  (pkt_dir_tracker2frf),
    .o_pkt_size                                 (pkt_size_tracker2frf),
    .o_pkt_arit                                 (pkt_arit_tracker2frf),
    .o_wind_size                                (wind_size_tracker2frf),
    .o_header_size                              (header_size_tracker2frf),

    // O(n) feature with the master direction
    .o_n_pkt_master                             (n_pkt_master_tracker2frf),
    .o_flow_durt_master                         (flow_durt_master_tracker2frf),
    .o_flow_size_master                         (flow_size_master_tracker2frf),
    .o_rst_cnter_master                         (rst_cnter_master_tracker2frf),
    .o_syn_cnter_master                         (syn_cnter_master_tracker2frf),
    .o_fin_cnter_master                         (fin_cnter_master_tracker2frf),
    .o_ack_cnter_master                         (ack_cnter_master_tracker2frf),
    .o_urg_cnter_master                         (urg_cnter_master_tracker2frf),
    .o_push_cnter_master                        (push_cnter_master_tracker2frf),

    // O(n) feature with the slave direction
    .o_n_pkt_slave                              (n_pkt_slave_tracker2frf),
    .o_flow_durt_slave                          (flow_durt_slave_tracker2frf),
    .o_flow_size_slave                          (flow_size_slave_tracker2frf),
    .o_rst_cnter_slave                          (rst_cnter_slave_tracker2frf),
    .o_syn_cnter_slave                          (syn_cnter_slave_tracker2frf),
    .o_fin_cnter_slave                          (fin_cnter_slave_tracker2frf),
    .o_ack_cnter_slave                          (ack_cnter_slave_tracker2frf),
    .o_urg_cnter_slave                          (urg_cnter_slave_tracker2frf),
    .o_push_cnter_slave                         (push_cnter_slave_tracker2frf),

    .o_feature_v                                (feature_v_track2frf),
    .o_master_hash                              (master_hash_track2frf)
);





wire                                            inst_valid_pstage1;
wire                                            o1_inst_pstage1;
wire    [4:0]                                   on_master_inst_pstage1;
wire    [4:0]                                   on_slave_inst_pstage1;

wire                                            inst_valid_pstage2;
wire    [13:0]                                  mm_alu0_inst;
wire    [13:0]                                  mm_alu1_inst;
wire    [6:0]                                   vec_alu0_inst;
wire    [6:0]                                   vec_alu1_inst;
wire    [5:0]                                   hist_alu0_inst;
wire    [5:0]                                   hist_alu1_inst;
wire    [13:0]                                  var_alu0_inst;
wire    [13:0]                                  var_alu1_inst;

(* DONT_TOUCH = "yes" *) Inst_Pipe Inst_Pipe_Imp (
    .clk                                        (clk),
    .rst_n                                      (rst_n),
    .i_inst                                     (i_inst),
    .i_inst_valid                               (hash_v),

    .o_inst_valid_pstage1                       (inst_valid_pstage1),
    .o1_inst                                    (o1_inst_pstage1),
    .on_master_inst                             (on_master_inst_pstage1),
    .on_slave_inst                              (on_slave_inst_pstage1),
    
    .o_inst_valid_pstage2                       (inst_valid_pstage2),
    .mm_alu0_inst                               (mm_alu0_inst),
    .mm_alu1_inst                               (mm_alu1_inst),
    .vec_alu0_inst                              (vec_alu0_inst),
    .vec_alu1_inst                              (vec_alu1_inst),
    .hist_alu0_inst                             (hist_alu0_inst),
    .hist_alu1_inst                             (hist_alu1_inst),
    .var_alu0_inst                              (var_alu0_inst),
    .var_alu1_inst                              (var_alu1_inst)
);



wire    [127:0]                                 frf_vector;

(* DONT_TOUCH = "yes" *) Feature_Regfile u_feature_regfile (
    .clk               ( clk                ),
    .rst_n             ( rst_n              ),

    .feature_v         ( feature_v_track2frf ),
    .o1_inst           ( o1_inst_pstage1     ),
    .on_master_inst    ( on_master_inst_pstage1 ),
    .on_slave_inst     ( on_slave_inst_pstage1  ),

    .i_pkt_dir         ( pkt_dir_tracker2frf),
    .i_pkt_size        ( pkt_size_tracker2frf),
    .i_pkt_arit        ( pkt_arit_tracker2frf),
    .i_wind_size       ( wind_size_tracker2frf),
    .i_header_size     ( header_size_tracker2frf),

    .i_n_pkt_master    ( n_pkt_master_tracker2frf     ),
    .i_flow_durt_master( flow_durt_master_tracker2frf ),
    .i_flow_size_master( flow_size_master_tracker2frf ),
    .i_rst_cnter_master( rst_cnter_master_tracker2frf ),
    .i_syn_cnter_master( syn_cnter_master_tracker2frf ),
    .i_fin_cnter_master( fin_cnter_master_tracker2frf ),
    .i_ack_cnter_master( ack_cnter_master_tracker2frf ),
    .i_urg_cnter_master( urg_cnter_master_tracker2frf ),
    .i_push_cnter_master( push_cnter_master_tracker2frf ),

    .i_n_pkt_slave     ( n_pkt_slave_tracker2frf      ),
    .i_flow_durt_slave ( flow_durt_slave_tracker2frf  ),
    .i_flow_size_slave ( flow_size_slave_tracker2frf  ),
    .i_rst_cnter_slave ( rst_cnter_slave_tracker2frf  ),
    .i_syn_cnter_slave ( syn_cnter_slave_tracker2frf  ),
    .i_fin_cnter_slave ( fin_cnter_slave_tracker2frf  ),
    .i_ack_cnter_slave ( ack_cnter_slave_tracker2frf  ),
    .i_urg_cnter_slave ( urg_cnter_slave_tracker2frf  ),
    .i_push_cnter_slave ( push_cnter_slave_tracker2frf ),

    .o_frf_vector      ( frf_vector )
);





wire    [127:0]                                 mem_vector;
wire                                            mem_vector_v;
wire    [`HASH_BW:0]                                  o_hash_mem;
wire    [`HASH_BW:0]                                  mem_waddr;
wire    [127:0]                                 mem_wdata;
wire                                            mem_wen;



(* DONT_TOUCH = "yes" *) Feature_Memory u_feature_memory (
    .clk            ( clk            ),
    .rst_n          ( rst_n          ),

    // rd ports
    .rd             ( feature_v_track2frf   ),
    .rd_addr        ( master_hash_track2frf ),
    .o_mem_vector   ( mem_vector   ),
    .o_mem_vector_v ( mem_vector_v ),
    .o_hash         (o_hash_mem),

    // wr_ports
    .wea            (mem_wen),
    .wdata          (mem_wdata),
    .wr_addr        (mem_waddr)
);







// 实例化PStage2模块
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////


wire    [7:0]               mm_alu0_src1;
wire    [7:0]               mm_alu0_src2;
wire                        mm_alu0_mode;
wire                        mm_alu0_en;
wire    [3:0]               mm_alu0_dst_id;

wire    [7:0]               mm_alu1_src1;
wire    [7:0]               mm_alu1_src2;
wire                        mm_alu1_mode;
wire                        mm_alu1_en;
wire    [3:0]               mm_alu1_dst_id;

wire    [1:0]               vec_alu0_dst_id;
wire                        vec_alu0_en;
wire    [7:0]               vec_alu0_src1;
wire    [127:0]             vec_alu0_src2;
wire    [7:0]               vec_alu0_n_pkt;

wire    [1:0]               vec_alu1_dst_id;
wire                        vec_alu1_en;
wire    [7:0]               vec_alu1_src1;
wire    [127:0]             vec_alu1_src2;
wire    [7:0]               vec_alu1_n_pkt;

wire                        hist_alu0_dst_id;
wire                        hist_alu0_en;
wire    [7:0]               hist_alu0_src1;
wire    [63:0]              hist_alu0_src2;

wire    [3:0]               mv_alu0_dst_id;
wire                        mv_alu0_en;
wire    [7:0]               mv_alu0_src1;
wire    [7:0]               mv_alu0_src2;
wire    [7:0]               mv_alu0_src3;
wire    [7:0]               mv_alu0_n_pkt;

wire    [3:0]               mv_alu1_dst_id;
wire                        mv_alu1_en;
wire    [7:0]               mv_alu1_src1;
wire    [7:0]               mv_alu1_src2;
wire    [7:0]               mv_alu1_src3;
wire    [7:0]               mv_alu1_n_pkt;


(* DONT_TOUCH = "yes" *) Programmable_Stage2 u_Programmable_Stage2 (
    // 时钟和复位
    .clk                    (clk),
    .rst_n                  (rst_n),
    
    // 输入数据总线
    .i_frf_vector           (frf_vector),    
    .i_mem_vector           (mem_vector), 
    .vector_v               (mem_vector_v),
    .i_hash                 (o_hash_mem),
    
    // ALU指令输入
    .i_mm_alu0_inst         (mm_alu0_inst),  
    .i_mm_alu1_inst         (mm_alu1_inst), 
    .i_vec_alu0_inst        (vec_alu0_inst),
    .i_vec_alu1_inst        (vec_alu1_inst),
    .i_hist_alu0_inst       (hist_alu0_inst),
    .i_hist_alu1_inst       (hist_alu1_inst),
    .i_mv_alu0_inst        (var_alu0_inst),
    .i_mv_alu1_inst        (var_alu1_inst),
    
    // MM0输出
    .o_mm_alu0_src1         (mm_alu0_src1),  // 8-bit 源操作数1
    .o_mm_alu0_src2         (mm_alu0_src2),  // 8-bit 源操作数2
    .o_mm_alu0_mode         (mm_alu0_mode),        // 1-bit 运算模式
    .o_mm_alu0_en           (mm_alu0_en),      // 1-bit 使能信号
    .o_mm_alu0_dst_id       (mm_alu0_dst_id),// 4-bit 目标寄存器ID
    
    // MM1输出
    .o_mm_alu1_src1         (mm_alu1_src1),  // 8-bit 源操作数1
    .o_mm_alu1_src2         (mm_alu1_src2),  // 8-bit 源操作数2
    .o_mm_alu1_mode         (mm_alu1_mode),        // 1-bit 运算模式
    .o_mm_alu1_en           (mm_alu1_en),      // 1-bit 使能信号
    .o_mm_alu1_dst_id       (mm_alu1_dst_id), // 4-bit 目标寄存器ID

    // Vec0输出
    .o_vec_alu0_dst_id      (vec_alu0_dst_id),  
    .o_vec_alu0_en          (vec_alu0_en),  
    .o_vec_alu0_src1        (vec_alu0_src1),
    .o_vec_alu0_src2        (vec_alu0_src2),
    .o_vec_alu0_n_pkt       (vec_alu0_n_pkt),

    // Vec1输出
    .o_vec_alu1_dst_id      (vec_alu1_dst_id),  
    .o_vec_alu1_en          (vec_alu1_en),  
    .o_vec_alu1_src1        (vec_alu1_src1),
    .o_vec_alu1_src2        (vec_alu1_src2),
    .o_vec_alu1_n_pkt       (vec_alu1_n_pkt),

    // Hist0 输出
    .o_hist_alu0_dst_id      (hist_alu0_dst_id),  
    .o_hist_alu0_en          (hist_alu0_en),  
    .o_hist_alu0_src1        (hist_alu0_src1),
    .o_hist_alu0_src2        (hist_alu0_src2),

    // Hist1 输出
    .o_hist_alu1_dst_id      (hist_alu1_dst_id),  
    .o_hist_alu1_en          (hist_alu1_en),  
    .o_hist_alu1_src1        (hist_alu1_src1),
    .o_hist_alu1_src2        (hist_alu1_src2),

    // MV0 输出
    .o_mv_alu0_dst_id      (mv_alu0_dst_id),  
    .o_mv_alu0_en          (mv_alu0_en),  
    .o_mv_alu0_src1        (mv_alu0_src1),
    .o_mv_alu0_src2        (mv_alu0_src2),
    .o_mv_alu0_src3        (mv_alu0_src3),
    .o_mv_alu0_n_pkt       (mv_alu0_n_pkt),

    // MV1 输出
    .o_mv_alu1_dst_id      (mv_alu1_dst_id),  
    .o_mv_alu1_en          (mv_alu1_en),  
    .o_mv_alu1_src1        (mv_alu1_src1),
    .o_mv_alu1_src2        (mv_alu1_src2),
    .o_mv_alu1_src3        (mv_alu1_src3),
    .o_mv_alu1_n_pkt       (mv_alu1_n_pkt)
);




// 实例化Max_Min_Alu模块
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////

wire    [7:0]                   mm_alu0_data;
wire    [7:0]                   mm_alu1_data;
wire                            mm_alu0_data_v;
wire                            mm_alu1_data_v;
wire    [3:0]                   o_mm_alu0_dst_id;
wire    [3:0]                   o_mm_alu1_dst_id;


(* DONT_TOUCH = "yes" *) Max_Min_Alu u0_Max_Min_Alu (
    .clk                        (clk),                      
    .rst_n                      (rst_n),                  
    
    .hist_data                  (mm_alu0_src2),          
    .cur_data                   (mm_alu0_src1),           
    .cur_data_v                 (mm_alu0_en),   
    .i_dst_id                   (mm_alu0_dst_id),   
    
    .func                       (mm_alu0_mode),   
    
    .o_extreme_data             (mm_alu0_data),
    .o_extreme_data_v           (mm_alu0_data_v),
    .o_dst_id                   (o_mm_alu0_dst_id)
);


(* DONT_TOUCH = "yes" *) Max_Min_Alu u1_Max_Min_Alu (
    .clk                        (clk),                      
    .rst_n                      (rst_n),                  
    
    .hist_data                  (mm_alu1_src2),          
    .cur_data                   (mm_alu1_src1),           
    .cur_data_v                 (mm_alu1_en),   
    .i_dst_id                   (mm_alu1_dst_id),   
    
    .func                       (mm_alu1_mode),   
    
    .o_extreme_data             (mm_alu1_data),
    .o_extreme_data_v           (mm_alu1_data_v),
    .o_dst_id                   (o_mm_alu1_dst_id)
);








// 实例化Vec_Alu模块
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////

wire    [127:0]                 vec_alu0_data;
wire    [127:0]                 vec_alu1_data;
wire                            vec_alu0_data_v;
wire                            vec_alu1_data_v;
wire    [1:0]                   o_vec_alu0_dst_id;
wire    [1:0]                   o_vec_alu1_dst_id;


(* DONT_TOUCH = "yes" *) Vec_ALU u0_Vec_ALU (
    .clk                (clk            ),
    .rst_n              (rst_n          ),

    .cur_data           (vec_alu0_src1  ),
    .cur_data_v         (vec_alu0_en    ),

    .hist_vec           (vec_alu0_src2  ),
    .i_dst_id           (vec_alu0_dst_id),
    .i_n_pkt            (vec_alu0_n_pkt ),
    .i_en               (vec_alu0_en),

    .vec_feature        (vec_alu0_data),
    .vec_feature_v_w    (vec_alu0_data_v),
    .o_dst_id           (o_vec_alu0_dst_id)
);




(* DONT_TOUCH = "yes" *) Vec_ALU u1_Vec_ALU (
    .clk                (clk            ),
    .rst_n              (rst_n          ),

    .cur_data           (vec_alu1_src1  ),
    .cur_data_v         (vec_alu1_en    ),

    .hist_vec           (vec_alu1_src2  ),
    .i_dst_id           (vec_alu1_dst_id),
    .i_n_pkt            (vec_alu1_n_pkt ),
    .i_en               (vec_alu1_en),

    .vec_feature        (vec_alu1_data),
    .vec_feature_v_w    (vec_alu1_data_v),
    .o_dst_id           (o_vec_alu1_dst_id)
);






// 实例化Hist_Alu模块
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
wire    [63:0]                  hist_alu0_data;
wire    [63:0]                  hist_alu1_data;
wire                            hist_alu0_data_v;
wire                            hist_alu1_data_v;
wire                            o_hist_alu0_dst_id;
wire                            o_hist_alu1_dst_id;

(* DONT_TOUCH = "yes" *) Histogram_ALU u0_Histogram_ALU (
    .clk                (clk                ), // input  clk
    .rst_n              (rst_n              ), // input  rst_n
    .cur_data           (hist_alu0_src1), // input  [7:0]  cur_data
    .cur_data_v         (hist_alu0_en), // input         cur_data_v
    .history_data       (hist_alu0_src2), // input  [63:0] history_data
    .i_dst_id           (hist_alu0_dst_id), // input         i_dst_id

    .o_histogram_data   (hist_alu0_data), // output [63:0] o_histogram_data
    .o_histogram_data_v (hist_alu0_data_v), // output        o_histogram_data_v
    .o_dst_id           (o_hist_alu0_dst_id)  // output        o_dst_id
);



(* DONT_TOUCH = "yes" *) Histogram_ALU u1_Histogram_ALU (
    .clk                (clk                ), // input  clk
    .rst_n              (rst_n              ), // input  rst_n
    .cur_data           (hist_alu1_src1), // input  [7:0]  cur_data
    .cur_data_v         (hist_alu1_en), // input         cur_data_v
    .history_data       (hist_alu1_src2), // input  [63:0] history_data
    .i_dst_id           (hist_alu1_dst_id), // input         i_dst_id

    .o_histogram_data   (hist_alu1_data), // output [63:0] o_histogram_data
    .o_histogram_data_v (hist_alu1_data_v), // output        o_histogram_data_v
    .o_dst_id           (o_hist_alu1_dst_id)  // output        o_dst_id
);








// 实例化 Mean_Var_Unit 模块
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
wire    [7:0]                   mv_alu0_mean;
wire    [7:0]                   mv_alu1_mean;
wire    [7:0]                   mv_alu0_var;
wire    [7:0]                   mv_alu1_var;
wire    [7:0]                   mv_alu0_sq;
wire    [7:0]                   mv_alu1_sq;
wire    [3:0]                   o_mv_alu0_dst_id;
wire    [3:0]                   o_mv_alu1_dst_id;  
wire                            mv_alu0_data_v;                
wire                            mv_alu1_data_v;                


(* DONT_TOUCH = "yes" *) Mean_Var_Unit u0_Mean_Var_Unit (
    .clk        (clk        ),  // input              clk
    .rst_n      (rst_n      ),  // input              rst_n

    .src1       (mv_alu0_src1),  // input   wire [7:0] src1
    .src2       (mv_alu0_src2),  // input   wire [7:0] src2
    .src3       (mv_alu0_src3),  // input   wire [7:0] src3
    .n_pkt      (mv_alu0_n_pkt),  // input   wire [7:0] n_pkt
    .vld        ( mv_alu0_en ),  // input   wire       vld
    .i_dst_id   (mv_alu0_dst_id),

    .o_x_mean   (mv_alu0_mean),  // output  wire [7:0] o_x_mean
    .o_x_var    (mv_alu0_var),  // output  wire [7:0] o_x_var
    .o_x_sq     (mv_alu0_sq),   // output  wire [7:0] o_x_sq
    .o_dst_id   (o_mv_alu0_dst_id),
    .o_data_v   (mv_alu0_data_v)
);



(* DONT_TOUCH = "yes" *) Mean_Var_Unit u1_Mean_Var_Unit (
    .clk        (clk        ),  // input              clk
    .rst_n      (rst_n      ),  // input              rst_n

    .src1       (mv_alu1_src1),  // input   wire [7:0] src1
    .src2       (mv_alu1_src2),  // input   wire [7:0] src2
    .src3       (mv_alu1_src3),  // input   wire [7:0] src3
    .n_pkt      (mv_alu1_n_pkt),  // input   wire [7:0] n_pkt
    .vld        ( mv_alu1_en ),  // input   wire       vld
    .i_dst_id   (mv_alu1_dst_id),

    .o_x_mean   (mv_alu1_mean),  // output  wire [7:0] o_x_mean
    .o_x_var    (mv_alu1_var),  // output  wire [7:0] o_x_var
    .o_x_sq     (mv_alu1_sq),   // output  wire [7:0] o_x_sq
    .o_dst_id   (o_mv_alu1_dst_id),
    .o_data_v   (mv_alu1_data_v)
);





// PStage3 组件
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////

// 实例化：Programmable_Stage3_Mem
(* DONT_TOUCH = "yes" *) Programmable_Stage3_Mem u_Programmable_Stage3_Mem (
    .clk                (clk                ),
    .rst_n              (rst_n              ),

    .mm_alu0_data       (mm_alu0_data       ),
    .mm_alu0_dst_id     (o_mm_alu0_dst_id     ),
    .mm_alu0_data_v     (mm_alu0_data_v     ),

    .mm_alu1_data       (mm_alu1_data       ),
    .mm_alu1_dst_id     (o_mm_alu1_dst_id     ),
    .mm_alu1_data_v     (mm_alu1_data_v     ),

    .vec_alu0_data      (vec_alu0_data      ),
    .vec_alu0_dst_id    (o_vec_alu0_dst_id    ),
    .vec_alu0_data_v    (vec_alu0_data_v    ),

    .vec_alu1_data      (vec_alu1_data      ),
    .vec_alu1_dst_id    (o_vec_alu1_dst_id    ),
    .vec_alu1_data_v    (vec_alu1_data_v    ),

    .hist_alu0_data     (hist_alu0_data     ),
    .hist_alu0_dst_id   (o_hist_alu0_dst_id   ),
    .hist_alu0_data_v   (hist_alu0_data_v   ),

    .hist_alu1_data     (hist_alu1_data     ),
    .hist_alu1_dst_id   (o_hist_alu1_dst_id   ),
    .hist_alu1_data_v   (hist_alu1_data_v   ),

    .mv_alu0_mean       (mv_alu0_mean       ),
    .mv_alu0_var        (mv_alu0_var        ),
    .mv_alu0_sq         (mv_alu0_sq         ),
    .mv_alu0_dst_id     (o_mv_alu0_dst_id     ),
    .mv_alu0_data_v     (mv_alu0_data_v     ),

    .mv_alu1_mean       (mv_alu1_mean       ),
    .mv_alu1_var        (mv_alu1_var        ),
    .mv_alu1_sq         (mv_alu1_sq         ),
    .mv_alu1_dst_id     (o_mv_alu1_dst_id     ),
    .mv_alu1_data_v     (mv_alu1_data_v     ),

    .mem_wdata          (mem_wdata          ),
    .mem_wen            (mem_wen            )
);







// Hash, O1, On feature cache, and false output
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////
////////////////////////////////////////////////////////////////////////////////////////////////////////////

wire    [127:0]                             final_feature;

// 实例化 Cache_Pipe 模块
(* DONT_TOUCH = "yes" *) Cache_Pipe u_Cache_Pipe (
    .clk        (clk        ),  // 输入：时钟信号
    .rst_n      (rst_n      ),  // 输入：低电平复位信号
    .i_hash     (o_hash_mem),  // 输入：12bit 哈希值
    .i_feature  (frf_vector),  // 输入：128bit 特征数据
    .o_hash     (mem_waddr  ),  // 输出：延迟10周期后的哈希值
    .o_feature  (final_feature)   // 输出：延迟10周期后的特征数据
);



wire                            o_final_feature;
wire                            o_final_mem;

// 实例化 False_Output 模块
(* DONT_TOUCH = "yes" *) False_Output u0_False_Output (
    .clk       (clk       ),  // 输入：时钟信号
    .rst_n     (rst_n     ),  // 输入：低电平复位信号
    .data_in   (final_feature   ),  // 输入：128位数据
    .result    (o_final_feature )
);

(* DONT_TOUCH = "yes" *) False_Output u1_False_Output (
    .clk       (clk       ),  // 输入：时钟信号
    .rst_n     (rst_n     ),  // 输入：低电平复位信号
    .data_in   (mem_wdata ),  // 输入：128位数据
    .result    (o_final_mem )
);


assign  o_feature = o_final_feature & o_final_feature;



endmodule