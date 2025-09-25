/*  
    This module is alu cluster for extracting 2-stage features.
    
    It contains four max/min sub-alu, 4 averaging sub-alu and t-
    wo vector sub-alu, which extracts max_pkt_size, min_pkt_size, 
    max_pkt_arit, min_pkt_arit, average_pkt_size, average_pkt_ar-
    it, pkt_per_second, bytes_per_second, pkt_size_vec, pkt_arit-
    _vec.
    
    2025/8/28   version1.1
    Code re-construct.



 */

module ALU_Cluster (
    input   wire                                clk,
    input   wire                                rst_n,

    input   wire    [127:0]                     i_frf_vector,
    input   wire    [127:0]                     i_mem_vector,
    input   wire                                vector_v,
    input   wire    [11:0]                      i_hash,

    input   wire    [12:0]                      mm_alu0_inst,
    input   wire    [12:0]                      mm_alu1_inst,

    input   wire    [6:0]                       vec_alu0_inst,
    input   wire    [6:0]                       vec_alu1_inst,

    input   wire    [5:0]                       hist_alu0_inst,
    input   wire    [5:0]                       hist_alu1_inst,

    input   wire    [14:0]                      var_alu0_inst,
    input   wire    [14:0]                      var_alu1_inst

    
);



endmodule