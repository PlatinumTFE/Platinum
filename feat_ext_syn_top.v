/*========================================================================================================*\
          Filename : feat_ext_syn_top.v
            Author : Dong WEN
       Description : top of feature extractors for syn test
         Called by : 
  Revision History : 22/6/2023 
           Company : 662
============================================================================================================
          Comments :
          a. 
          b. 
          c. 
          d. 
\*========================================================================================================*/

module feature_extraction_domain
(
    input                                       clk_fea,
    input                                       rst,
    input                                       clk_comp,

    // ports with feature memory
    input   [127:0]                             mem_data_i,
    input                                       mem_data_i_v,
    output  [127:0]                             mem_data_o_fm,
    output  [11:0]                              addr2fea_mem_fm,
    output                                      wr2fea_mem_fm,

    // ports with computing domain
    input                                       rdy_fifo_rd,
    output  [11:0]                              addr2ai,

    // ports with rv
    output  [103:0]                             tuple2rv,
    output  [47:0]                              mac2rv,
    input                                       flight_fifo_rd,
    input   [31:0]                              ctrl_info_i,
    input                                       ctrl_info_i_v,
    input   [31:0]                              ctrl_info_addr_i,
    
    // ports with data-plane
    input   [519:0]                             data_in,
    input                                       data_in_valid
);


(* DONT_TOUCH = "yes" *) Feature_extraction fea_extor(
    .clk                                        (clk_fea),
    .rst_n                                      (rst),
    .clk_comp                                   (clk_comp),
    .mem_data_i                                 (mem_data_i),
    .mem_data_i_v                               (mem_data_i_v),
    .mem_data_o_fm                              (mem_data_o_fm),
    .addr2fea_mem_fm                            (addr2fea_mem_fm),
    .wr2fea_mem_fm                              (wr2fea_mem_fm),
    .addr2ai                                    (addr2ai),
    .rdy_fifo_depth                             (rdy_fifo_depth),
    .rdy_fifo_rd                                (rdy_fifo_rd),
    .tuple2rv                                   (tuple2rv),
    .mac2rv                                     (mac2rv),
    .flight_fifo_rd                             (flight_fifo_rd),
    .ctrl_info_i                                (ctrl_info_i),
    .ctrl_info_i_v                              (ctrl_info_i_v),
    .ctrl_info_addr_i                           (ctrl_info_addr_i),
    .data_in                                    (data_in),
    .data_in_valid                              (data_in_valid)
);



endmodule