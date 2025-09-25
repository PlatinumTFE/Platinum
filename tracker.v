/*  
    This module is used for tracking a direction within a flow.
    
    This module will track and keep state information for master dir-
    ection, slave direction and global flow. 
    It is defined that the direction of first packet is the master d-
    irection. 


    25/7/16 version: 1.1
    New
    * introduce flag and flag_cnt
    * introduce window_size and header_size
    * introduce pkt direction, 1=master, 0=slave
    * introduce state_ram_global to provide feature info of global traffic

    Modify
    * all output signals must have directions attribute, facilitated with state_ram_global


    Remove
    * remove the free_state_ram and free functional state.
    * remove rst or threshold design, replaced by continuous monitoring.

 */
`include "define.v"


module Tracker_11 (
    input   wire                                clk,
    input   wire                                rst_n,

    input   wire    [31:0]                      hash, // hash value of packet
    input   wire    [31:0]                      r_hash, // hash value of packet with reverse ip tuple
    input   wire                                hash_v,

    // feature used for 1-stage extracting
    input   wire    [15:0]                      pkt_arvt, // initial time be 16-bit, unit is us
    input   wire    [15:0]                      i_pkt_size, // TCP uses 16-bit to doc pkt_size

    output  wire                                hit_w,
    output  wire                                rd_main_cache,
    output  wire    [`HASH_BW:0]                      rd_main_cache_addr_w,

    // threshold and 1-stage feature output to buffer/alu
    input   wire    [7:0]                       threshold,



    // input flag
    input                                       i_rst_flag,
    input                                       i_syn_flag,
    input                                       i_fin_flag,
    input                                       i_ack_flag,
    input                                       i_urg_flag,
    input                                       i_push_flag,
    input   [7:0]                               i_wind_size,
    input   [3:0]                               i_header_size,

    // output direction
    output  wire    [0:0]                       o_pkt_dir, // 1=master, 0=slave
    
    // output O(1) feature, these features' directions follow the output direction
    output  wire    [7:0]                       o_pkt_size,
    output  wire    [7:0]                       o_pkt_arit,
    output  wire    [7:0]                       o_wind_size,
    output  wire    [3:0]                       o_header_size,
    
    
    // output O(n) feature with the master direction
    output  reg     [7:0]                       o_n_pkt_master,
    output  reg     [7:0]                       o_flow_durt_master,
    output  reg     [7:0]                       o_flow_size_master,
    output  reg     [7:0]                       o_rst_cnter_master,
    output  reg     [7:0]                       o_syn_cnter_master,
    output  reg     [7:0]                       o_fin_cnter_master,
    output  reg     [7:0]                       o_ack_cnter_master,
    output  reg     [7:0]                       o_urg_cnter_master,
    output  reg     [7:0]                       o_push_cnter_master,


    // output O(n) feature with the slave direction
    output  reg     [7:0]                       o_n_pkt_slave,
    output  reg     [7:0]                       o_flow_durt_slave,
    output  reg     [7:0]                       o_flow_size_slave,
    output  reg     [7:0]                       o_rst_cnter_slave,
    output  reg     [7:0]                       o_syn_cnter_slave,
    output  reg     [7:0]                       o_fin_cnter_slave,
    output  reg     [7:0]                       o_ack_cnter_slave,
    output  reg     [7:0]                       o_urg_cnter_slave,
    output  reg     [7:0]                       o_push_cnter_slave,

    // output feature valid
    output  wire                                o_feature_v,

    // other output signal
    output  wire    [`HASH_BW:0]                      o_master_hash,
    output  wire                                o_reach_thrh
    
);








// identify flow directions
reg         [0:0]                                   pkt_dir;
assign      o_pkt_dir                       =       pkt_dir;










// rd state ram related signal
wire    [49:0]                                  master_ram_rdata;
wire    [49:0]                                  slave_ram_rdata;
wire    [49:0]                                  global_ram_rdata;
reg                                             tracked_state_v;
reg                                             tracked_state_v_r0;
reg                                             tracked_state_v_r1;
reg                                             tracked_state_v_r2;
reg                                             tracked_state_v_r3;

// hit or not related signal
reg                                             hash_hit_master;
reg                                             hash_hit_slave;




// wr state ram related signal
reg     [31:0]                                  slave_ram_waddr;
reg     [31:0]                                  master_ram_waddr;
reg     [31:0]                                  global_ram_waddr;
reg                                             wr_ram_master;
reg                                             wr_ram_slave;
reg                                             wr_ram_global;
reg     [49:0]                                  master_ram_wdata;
reg     [49:0]                                  slave_ram_wdata;
reg     [49:0]                                  global_ram_wdata;

// 1-stage feature extracting related signal
wire    [7:0]                                    first_pkt_arvt;
wire    [7:0]                                    last_pkt_arvt;
wire    [7:0]                                    flow_durt;
wire    [7:0]                                    flow_size;
assign        first_pkt_arvt               =        master_ram_rdata_r1[49:42];
assign        last_pkt_arvt                =        master_ram_rdata_r1[41:34];
assign        flow_durt                    =        master_ram_rdata_r1[33:26];
assign        flow_size                    =        master_ram_rdata_r1[25:18];
assign        pkt_arit                     =        master_ram_rdata_r1[9:2];

wire    [7:0]                                    slave_first_pkt_arvt;
wire    [7:0]                                    slave_last_pkt_arvt;
wire    [7:0]                                    slave_flow_durt;
wire    [7:0]                                    slave_flow_size;
assign        slave_first_pkt_arvt        =        slave_ram_rdata_r1[49:42];
assign        slave_last_pkt_arvt         =        slave_ram_rdata_r1[41:34];
assign        slave_flow_durt             =        slave_ram_rdata_r1[33:26];
assign        slave_flow_size             =        slave_ram_rdata_r1[25:18];
assign        slave_pkt_arit              =        slave_ram_rdata_r1[9:2];




// read main feature cache and transfer hit information
reg                                                hit;
reg                                                being_judge_hit;
reg     [`HASH_BW:0]                                     rd_main_cache_addr;
reg     [`HASH_BW:0]                                     o_r_hash_r;
assign        hit_w                          =        hit;
assign        rd_main_cache                  =        being_judge_hit;
assign        rd_main_cache_addr_w           =        rd_main_cache_addr;
assign        o_r_hash                       =        r_hash_r2[`HASH_BW:0];


always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        rd_main_cache_addr                  <=      12'd0;
        o_r_hash_r                          <=      12'd0;
    end
    else begin
        if(tracked_state_v_r1) begin
            case({hash_hit_master, hash_hit_slave})
            2'b00: begin
                rd_main_cache_addr              <=       hash_r2[`HASH_BW:0];
                o_r_hash_r                      <=       r_hash_r2[`HASH_BW:0];
            end
            2'b01: begin
                rd_main_cache_addr              <=       r_hash_r2[`HASH_BW:0];
                o_r_hash_r                      <=       hash_r2[`HASH_BW:0];
            end
            2'b10: begin
                rd_main_cache_addr              <=       hash_r2[`HASH_BW:0];
                o_r_hash_r                      <=       r_hash_r2[`HASH_BW:0];
            end
            endcase
        end
    end
end



// 1-stage feature for output
reg        [7:0]                                    o_pkt_size_r;
reg        [7:0]                                    o_pkt_arit_r;
reg        [7:0]                                    o_n_pkt_r;
reg                                                 o_size_arit_v_r;
reg        [7:0]                                    o_flow_durt_r;
reg        [7:0]                                    o_flow_size_r;

assign        o_pkt_size                    =        pkt_size_r3;
assign        o_wind_size                   =        wind_size_r3;
assign        o_header_size                 =        header_size_r3;
assign        o_pkt_arit                    =        wpkt_arit;
assign        o_n_pkt                       =        wn_pkt;
assign        o_feature_v                   =        o_size_arit_v_r;
assign        o_hash                        =        hash_r3[`HASH_BW:0];
assign        o_r_hash                      =        r_hash_r3[`HASH_BW:0];
assign        o_flow_durt                   =        wflow_durt;
assign        o_flow_size                   =        wflow_size;

assign          o_rst_cnter                 =       rst_cnter;
assign          o_syn_cnter                 =       syn_cnter;
assign          o_fin_cnter                 =       fin_cnter;
assign          o_ack_cnter                 =       ack_cnter;
assign          o_urg_cnter                 =       urg_cnter;
assign          o_push_cnter                =       push_cnter;


// key feature from master/slave ram
reg     [7:0]                                       n_pkt_master;
reg     [7:0]                                       flow_durt_master;
reg     [7:0]                                       flow_size_master;

reg     [7:0]                                       n_pkt_slave;
reg     [7:0]                                       flow_durt_slave;
reg     [7:0]                                       flow_size_slave;

reg     [7:0]                                       n_pkt_global;
reg     [7:0]                                       flow_durt_global;
reg     [7:0]                                       flow_size_global;


always @ (*) begin
    n_pkt_master                        =          master_ram_rdata_r1[17:10];
    flow_durt_master                    =          master_ram_rdata_r1[33:26];
    flow_size_master                    =          master_ram_rdata_r1[25:18];

    n_pkt_slave                         =          slave_ram_rdata_r1[17:10];
    flow_durt_slave                     =          slave_ram_rdata_r1[33:26];
    flow_size_slave                     =          slave_ram_rdata_r1[25:18];

    n_pkt_global                        =          global_ram_rdata_r1[17:10];
    flow_durt_global                    =          global_ram_rdata_r1[33:26];
    flow_size_global                    =          global_ram_rdata_r1[25:18];
end



wire    [7:0]                                       n_pkt_master_tb;
assign  n_pkt_master_tb                 =           master_ram_rdata_r1[17:10];



// threshold control signal
reg                                                o_reach_thrh_r;
assign        o_reach_thrh                =        o_reach_thrh_r;
reg        [7:0]                                    threshold_r;
always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        threshold_r                        <=        'd0;
    end
    else begin
        threshold_r                        <=        threshold;
    end
end

reg                                                occupied_flag;
reg                                                reach_thrh_flag;



// DFT signal
wire    [7:0]                                    wfirst_pkt_arvt;
wire    [7:0]                                    wlast_pkt_arvt;
wire    [7:0]                                    wflow_durt;
wire    [7:0]                                    wflow_size;
wire    [7:0]                                    wn_pkt;
assign        wfirst_pkt_arvt                =        master_ram_wdata[49:42];
assign        wlast_pkt_arvt                 =        master_ram_wdata[41:34];
assign        wflow_durt                     =        master_ram_wdata[33:26];
assign        wflow_size                     =        master_ram_wdata[25:18];
assign        wn_pkt                         =        master_ram_wdata[17:10];


reg     [7:0]                                    wpkt_arit;
reg     [3:0]                                    rst_cnter;
reg     [3:0]                                    syn_cnter;
reg     [3:0]                                    fin_cnter;
reg     [3:0]                                    ack_cnter;
reg     [3:0]                                    urg_cnter;
reg     [3:0]                                    push_cnter;

always @ (*) begin
    if (wr_ram_master) begin
        wpkt_arit                           =        master_ram_wdata[9:2];
        rst_cnter                           =        flag_master_ram_wdata[23:20];
        syn_cnter                           =        flag_master_ram_wdata[19:16];
        fin_cnter                           =        flag_master_ram_wdata[15:12];
        ack_cnter                           =        flag_master_ram_wdata[11:8];
        urg_cnter                           =        flag_master_ram_wdata[7:4];
        push_cnter                          =        flag_master_ram_wdata[3:0];
    end
    else if (wr_ram_slave) begin
        wpkt_arit                           =        slave_ram_wdata[9:2];
        rst_cnter                           =        flag_slave_ram_wdata[23:20];
        syn_cnter                           =        flag_slave_ram_wdata[19:16];
        fin_cnter                           =        flag_slave_ram_wdata[15:12];
        ack_cnter                           =        flag_slave_ram_wdata[11:8];
        urg_cnter                           =        flag_slave_ram_wdata[7:4];
        push_cnter                          =        flag_slave_ram_wdata[3:0];
    end
    else begin
        wpkt_arit                           =        8'd0;
        rst_cnter                           =        4'b0;
        syn_cnter                           =        4'b0;
        fin_cnter                           =        4'b0;
        ack_cnter                           =        4'b0;
        urg_cnter                           =        4'b0;
        push_cnter                          =        4'b0;
    end
end






// caching related signal
reg                                             master;
reg     [31:0]                                  hash_r0;
reg     [31:0]                                  hash_r1;
reg     [31:0]                                  hash_r2;
reg     [31:0]                                  hash_r3;
reg     [31:0]                                  r_hash_r0;
reg     [31:0]                                  r_hash_r1;
reg     [31:0]                                  r_hash_r2;
reg     [31:0]                                  r_hash_r3;

reg                                             rst_flag_r0;
reg                                             rst_flag_r1;
reg                                             rst_flag_r2;
reg                                             rst_flag_r3;
reg                                             syn_flag_r0;
reg                                             syn_flag_r1;
reg                                             syn_flag_r2;
reg                                             syn_flag_r3;
reg                                             fin_flag_r0;
reg                                             fin_flag_r1;
reg                                             fin_flag_r2;
reg                                             fin_flag_r3;
reg                                             ack_flag_r0;
reg                                             ack_flag_r1;
reg                                             ack_flag_r2;
reg                                             ack_flag_r3;
reg                                             urg_flag_r0;
reg                                             urg_flag_r1;
reg                                             urg_flag_r2;
reg                                             urg_flag_r3;
reg                                             push_flag_r0;
reg                                             push_flag_r1;
reg                                             push_flag_r2;
reg                                             push_flag_r3;


always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        hash_r0                            <=        32'd0;
        hash_r1                            <=        32'd0;
        hash_r2                            <=        32'd0;
        hash_r3                            <=        32'd0;
        r_hash_r0                          <=        32'd0;
        r_hash_r1                          <=        32'd0;
        r_hash_r2                          <=        32'd0;

        rst_flag_r0                        <=        1'b0;
        rst_flag_r1                        <=        1'b0;
        rst_flag_r2                        <=        1'b0;
        rst_flag_r3                        <=        1'b0;
        syn_flag_r0                        <=        1'b0;
        syn_flag_r1                        <=        1'b0;
        syn_flag_r2                        <=        1'b0;
        syn_flag_r3                        <=        1'b0;
        fin_flag_r0                        <=        1'b0;
        fin_flag_r1                        <=        1'b0;
        fin_flag_r2                        <=        1'b0;
        fin_flag_r3                        <=        1'b0;
        ack_flag_r0                        <=        1'b0;
        ack_flag_r1                        <=        1'b0;
        ack_flag_r2                        <=        1'b0;
        ack_flag_r3                        <=        1'b0;
        urg_flag_r0                        <=        1'b0;
        urg_flag_r1                        <=        1'b0;
        urg_flag_r2                        <=        1'b0;
        urg_flag_r3                        <=        1'b0;
        push_flag_r0                       <=        1'b0;
        push_flag_r1                       <=        1'b0;
        push_flag_r2                       <=        1'b0;
        push_flag_r3                       <=        1'b0;
    end
    else begin
        hash_r0                            <=        hash;
        hash_r1                            <=        hash_r0;
        hash_r2                            <=        hash_r1;
        hash_r3                            <=        hash_r2;
        r_hash_r0                          <=        r_hash;
        r_hash_r1                          <=        r_hash_r0;
        r_hash_r2                          <=        r_hash_r1;
        r_hash_r3                          <=        r_hash_r2;

        rst_flag_r0                        <=       i_rst_flag;
        rst_flag_r1                        <=       rst_flag_r0;
        rst_flag_r2                        <=       rst_flag_r1;
        rst_flag_r3                        <=       rst_flag_r2;
        syn_flag_r0                        <=       i_syn_flag;
        syn_flag_r1                        <=       syn_flag_r0;
        syn_flag_r2                        <=       syn_flag_r1;
        syn_flag_r3                        <=       syn_flag_r2;
        fin_flag_r0                        <=       i_fin_flag;
        fin_flag_r1                        <=       fin_flag_r0;
        fin_flag_r2                        <=       fin_flag_r1;
        fin_flag_r3                        <=       fin_flag_r2;
        ack_flag_r0                        <=       i_ack_flag;
        ack_flag_r1                        <=       ack_flag_r0;
        ack_flag_r2                        <=       ack_flag_r1;
        ack_flag_r3                        <=       ack_flag_r2;
        urg_flag_r0                        <=       i_urg_flag;
        urg_flag_r1                        <=       urg_flag_r0;
        urg_flag_r2                        <=       urg_flag_r1;
        urg_flag_r3                        <=       urg_flag_r2;
        push_flag_r0                       <=       i_push_flag;
        push_flag_r1                       <=       push_flag_r0;
        push_flag_r2                       <=       push_flag_r1;
        push_flag_r3                       <=       push_flag_r2;
    end
end



// caching pkt_size and pkt_arit
reg     [15:0]                                  pkt_arvt_r0;
reg     [7:0]                                   pkt_arvt_r1;
reg     [7:0]                                   pkt_arvt_r2;
reg     [7:0]                                   pkt_arvt_r3;

reg     [15:0]                                  pkt_size_r0;
reg     [7:0]                                   pkt_size_r1;
reg     [7:0]                                   pkt_size_r2;
reg     [7:0]                                   pkt_size_r3;

reg     [15:0]                                  wind_size_r0;
reg     [7:0]                                   wind_size_r1;
reg     [7:0]                                   wind_size_r2;
reg     [7:0]                                   wind_size_r3;

reg     [3:0]                                   header_size_r0;
reg     [3:0]                                   header_size_r1;
reg     [3:0]                                   header_size_r2;
reg     [3:0]                                   header_size_r3;

always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        tracked_state_v_r0                <=        1'd0;
        tracked_state_v_r1                <=        1'd0;
        tracked_state_v_r2                <=        1'd0;
        tracked_state_v_r3                <=        1'd0;

        pkt_arvt_r0                       <=        16'd0;
        pkt_arvt_r1                       <=        8'd0;
        pkt_arvt_r2                       <=        8'd0;
        pkt_arvt_r3                       <=        8'd0;

        pkt_size_r0                       <=        16'd0;
        pkt_size_r1                       <=        8'd0;
        pkt_size_r2                       <=        8'd0;
        pkt_size_r3                       <=        8'd0;

        wind_size_r0                      <=        16'd0;
        wind_size_r1                      <=        8'd0;
        wind_size_r2                      <=        8'd0;
        wind_size_r3                      <=        8'd0;

        header_size_r0                    <=        4'd0;
        header_size_r1                    <=        4'd0;
        header_size_r2                    <=        4'd0;
        header_size_r3                    <=        4'd0;
    end
    else begin
        tracked_state_v_r0                <=        tracked_state_v;
        tracked_state_v_r1                <=        tracked_state_v_r0;
        tracked_state_v_r2                <=        tracked_state_v_r1;
        tracked_state_v_r3                <=        tracked_state_v_r2;

        pkt_arvt_r0                        <=        pkt_arvt;
        pkt_arvt_r1                        <=        pkt_arvt_r0[7:0];
        pkt_arvt_r2                        <=        pkt_arvt_r1;
        pkt_arvt_r3                        <=        pkt_arvt_r2;

        pkt_size_r0                        <=        i_pkt_size;
        pkt_size_r1                        <=        pkt_size_r0[10:3];
        pkt_size_r2                        <=        pkt_size_r1;
        pkt_size_r3                        <=        pkt_size_r2;

        wind_size_r0                       <=        i_wind_size;
        wind_size_r1                       <=        wind_size_r0[10:3];
        wind_size_r2                       <=        wind_size_r1;
        wind_size_r3                       <=        wind_size_r2;

        header_size_r0                     <=        i_header_size;
        header_size_r1                     <=        header_size_r0;
        header_size_r2                     <=        header_size_r1;
        header_size_r3                     <=        header_size_r2;
    end
end





// read track info
always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        tracked_state_v                 <=      1'd0;
    end
    else begin
        if(hash_v) begin
            tracked_state_v             <=      1'b1;
        end
        else begin
            tracked_state_v             <=      1'b0;
        end
    end
end


// judging master hit and slave hit
always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        hash_hit_master                     <=          1'd0;
        hash_hit_slave                      <=          1'd0;
    end
    else begin
        hash_hit_master                     <=          master_ram_rdata_r0[0] & tracked_state_v_r0;
        hash_hit_slave                      <=          slave_ram_rdata_r0[0] & tracked_state_v_r0;
    end
end


reg     [`HASH_BW:0]                                          master_hash;
assign  o_master_hash                       =           master_hash;
always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        master                              <=          'd0;
    end
    else begin
        case ({hash_hit_master, hash_hit_slave})
        2'b00: master_hash                  <=          hash_r2;
        2'b01: master_hash                  <=          r_hash_r2;
        2'b10: master_hash                  <=          hash_r2;
        default: master_hash                <=          'd0;
        endcase
    end
end




/*     
    Updating hit flag in the state ram: 
    1. If both master ram and slave ram are non-hit, then
    it is a new flow, using hash to flag master ram and u-
    sing rhash to flag slave ram.
    2. If a packet from master direction comes, it will h-
    it master ram and non-hit slave ram.
    3. If a packet from slave direction comes, it will non-
    hit master ram and hit slave ram.

*/
always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        wr_ram_master                       <=        1'b0;
        wr_ram_slave                        <=        1'b0;
        wr_ram_global                       <=        1'b0;
        master_ram_wdata                    <=        50'b0;
        slave_ram_wdata                     <=        50'b0;
        global_ram_wdata                    <=        50'b0;
        slave_ram_waddr                     <=        32'b0;
        master_ram_waddr                    <=        32'b0;
        global_ram_waddr                    <=        32'b0;
        
        flag_master_ram_wdata               <=        24'b0;
        flag_slave_ram_wdata                <=        24'b0;
        being_judge_hit                     <=        1'd0;
        hit                                 <=        1'd0;
        occupied_flag                       <=        1'd0;
        reach_thrh_flag                     <=        1'd0;
        pkt_dir                             <=        1'b1;

        o_n_pkt_master                      <=          'd0;
        o_flow_durt_master                  <=          'd0;
        o_flow_size_master                  <=          'd0;
        o_rst_cnter_master                  <=          'd0;
        o_syn_cnter_master                  <=          'd0;
        o_fin_cnter_master                  <=          'd0;
        o_ack_cnter_master                  <=          'd0;
        o_urg_cnter_master                  <=          'd0;
        o_push_cnter_master                 <=          'd0;

        o_n_pkt_slave                       <=          'd0;
        o_flow_durt_slave                   <=          'd0;
        o_flow_size_slave                   <=          'd0;
        o_rst_cnter_slave                   <=          'd0;
        o_syn_cnter_slave                   <=          'd0;
        o_fin_cnter_slave                   <=          'd0;
        o_ack_cnter_slave                   <=          'd0;
        o_urg_cnter_slave                   <=          'd0;
        o_push_cnter_slave                  <=          'd0;

    end
    else begin
        // after getting information
        if(tracked_state_v_r1) begin
            being_judge_hit             <=        1'd1;

            
            case({hash_hit_master, hash_hit_slave})
            2'b00: begin // a new flow
                hit                     <=        1'd0;
                pkt_dir                 <=        1'b1;

                // flag both master and slave ram
                wr_ram_master           <=        1'b1;
                wr_ram_slave            <=        1'b1;
                wr_ram_global           <=        1'b1;
                

                // master ram and slave ram use different addr
                master_ram_waddr        <=        hash_r2;
                slave_ram_waddr         <=        r_hash_r2;
                global_ram_waddr        <=        r_hash_r2;

                // set initial val for first pkt, and same for slave ram to keep data consisteny
                //                                 1st_pkt_arvt, last_pkt_arvt, flow_durt,      flow_size,   n_pkt, pkt_arit,   flag
                master_ram_wdata        <=        {pkt_arvt_r2, pkt_arvt_r2,      8'd0,         pkt_size_r2, 8'd1,    8'd0,      2'b01};
                slave_ram_wdata         <=        {pkt_arvt_r2, 8'd0,             8'd0,         8'd0,        8'd0,    8'd0,      2'b01};
                global_ram_wdata        <=        {pkt_arvt_r2, pkt_arvt_r2,      8'd0,         pkt_size_r2, 8'd1,    8'd0,      2'b01};
                
                // flag conuter
                flag_master_ram_wdata   <=        {{3'b0, rst_flag_r2}, {3'b0, syn_flag_r2}, {3'b0, fin_flag_r2}, {3'b0, ack_flag_r2}, {3'b0, urg_flag_r2}, {3'b0, push_flag_r2}};
                flag_slave_ram_wdata    <=        24'b0;
                flag_global_ram_wdata   <=        {{3'b0, rst_flag_r2}, {3'b0, syn_flag_r2}, {3'b0, fin_flag_r2}, {3'b0, ack_flag_r2}, {3'b0, urg_flag_r2}, {3'b0, push_flag_r2}};


                // 1-stage and vector feature output
                o_pkt_size_r            <=        pkt_size_r2;
                o_pkt_arit_r            <=        'd0;
                o_n_pkt_r               <=        'd1;
                o_size_arit_v_r         <=        'd1;
                o_flow_durt_r           <=        'd0;
                o_flow_size_r           <=        pkt_size_r2;
                o_reach_thrh_r          <=        'd0;

                // output O(n) feature with the master/slave direction
                o_n_pkt_master          <=          8'd1;
                o_flow_durt_master      <=          8'd0;
                o_flow_size_master      <=          pkt_size_r2;
                o_rst_cnter_master      <=          {3'b0, rst_flag_r2};
                o_syn_cnter_master      <=          {3'b0, syn_flag_r2};
                o_fin_cnter_master      <=          {3'b0, fin_flag_r2};
                o_ack_cnter_master      <=          {3'b0, ack_flag_r2};
                o_urg_cnter_master      <=          {3'b0, urg_flag_r2};
                o_push_cnter_master     <=          {3'b0, push_flag_r2};

                o_n_pkt_slave           <=          8'd0;
                o_flow_durt_slave       <=          8'd0;
                o_flow_size_slave       <=          8'd0;
                o_rst_cnter_slave       <=          8'd0;
                o_syn_cnter_slave       <=          8'd0;
                o_fin_cnter_slave       <=          8'd0;
                o_ack_cnter_slave       <=          8'd0;
                o_urg_cnter_slave       <=          8'd0;
                o_push_cnter_slave      <=          8'd0;

            end

            2'b01: begin // a slave pkt
                // this bit is used for judging reach_thrh
                if(slave_ram_rdata_r1[1] == 'd0) begin // not reach thrh
                    hit                       <=        1'd1;
                    pkt_dir                   <=        1'b0;

                    wr_ram_master             <=        1'b0;
                    wr_ram_slave              <=        1'b1;
                    wr_ram_global             <=        1'b1;

                    // update master ram with slave direction for flow feature extratcing
                    master_ram_waddr           <=        r_hash_r2;
                    slave_ram_waddr            <=        hash_r2;
                    global_ram_waddr           <=        r_hash_r2;
                    
                    // using consisteny data in slave ram
                    //                                 1st_pkt_arvt,       last_pkt_arvt, flow_durt,                        flow_size,                  n_pkt,              pkt_arit,                       flag
                    master_ram_wdata      <=        {slave_first_pkt_arvt, pkt_arvt_r2, pkt_arvt_r2-slave_first_pkt_arvt, slave_flow_size+pkt_size_r2, n_pkt_slave+1'b1, pkt_arvt_r2-slave_last_pkt_arvt,  2'b01};
                    slave_ram_wdata       <=        {slave_first_pkt_arvt, pkt_arvt_r2, pkt_arvt_r2-slave_first_pkt_arvt, slave_flow_size+pkt_size_r2, n_pkt_slave+1'b1, pkt_arvt_r2-slave_last_pkt_arvt,  2'b01};
                    global_ram_wdata      <=        {slave_first_pkt_arvt, pkt_arvt_r2, pkt_arvt_r2-slave_first_pkt_arvt, slave_flow_size+pkt_size_r2, n_pkt_slave+1'b1, pkt_arvt_r2-slave_last_pkt_arvt,  2'b01};
                    
                    
                    // flag conuter
                    flag_master_ram_wdata   <=        24'b0;
                    flag_slave_ram_wdata    <=        {slave_rst_flag+rst_flag_r2, slave_syn_flag+syn_flag_r2, slave_fin_flag+fin_flag_r2, slave_ack_flag+ack_flag_r2, slave_urg_flag+urg_flag_r2, slave_push_flag+push_flag_r2};
                    flag_global_ram_wdata   <=        {slave_rst_flag+rst_flag_r2, slave_syn_flag+syn_flag_r2, slave_fin_flag+fin_flag_r2, slave_ack_flag+ack_flag_r2, slave_urg_flag+urg_flag_r2, slave_push_flag+push_flag_r2};

                    
                    
                    o_reach_thrh_r        <=        'd0;

                    // 1-stage and vector feature output
                    o_pkt_size_r            <=        pkt_size_r2;
                    o_pkt_arit_r            <=        pkt_arvt_r2-slave_last_pkt_arvt;
                    o_n_pkt_r               <=        n_pkt_slave+1'b1;
                    o_size_arit_v_r         <=        'd1;
                    o_flow_durt_r           <=        pkt_arvt_r2-slave_first_pkt_arvt;
                    o_flow_size_r           <=        slave_flow_size+pkt_size_r2;

                    // output O(n) feature with the master/slave direction
                    o_n_pkt_master          <=          n_pkt_global;
                    o_flow_durt_master      <=          flow_durt_global;
                    o_flow_size_master      <=          flow_size_global;
                    o_rst_cnter_master      <=          global_rst_flag;
                    o_syn_cnter_master      <=          global_syn_flag;
                    o_fin_cnter_master      <=          global_fin_flag;
                    o_ack_cnter_master      <=          global_ack_flag;
                    o_urg_cnter_master      <=          global_urg_flag;
                    o_push_cnter_master     <=          global_push_flag;

                    o_n_pkt_slave           <=          n_pkt_slave + 1'b1;
                    o_flow_durt_slave       <=          pkt_arvt_r2-slave_first_pkt_arvt;
                    o_flow_size_slave       <=          slave_flow_size + pkt_size_r2;
                    o_rst_cnter_slave       <=          slave_rst_flag + rst_flag_r2;
                    o_syn_cnter_slave       <=          slave_syn_flag + syn_flag_r2;
                    o_fin_cnter_slave       <=          slave_fin_flag + fin_flag_r2;
                    o_ack_cnter_slave       <=          slave_ack_flag + ack_flag_r2;
                    o_urg_cnter_slave       <=          slave_urg_flag + urg_flag_r2;
                    o_push_cnter_slave      <=          slave_push_flag + push_flag_r2;


                end
                // flow that reach_thrh, thus nothing needs to be done
                else begin
                    wr_ram_master           <=        1'b0;
                    wr_ram_slave            <=        1'b0;
                    master_ram_wdata        <=        50'd0;
                    slave_ram_wdata         <=        50'd0;
                    slave_ram_waddr         <=        32'd0;
                    hit                     <=        1'd0;
                    pkt_dir                 <=        1'b0;

                    // 1-stage and vector feature output
                    o_pkt_size_r            <=        'd0;
                    o_pkt_arit_r            <=        'd0;
                    o_n_pkt_r               <=        'd0;
                    o_size_arit_v_r         <=        'd0;
                    o_flow_durt_r           <=        'd0;
                    o_flow_size_r           <=        'd0;
                    o_reach_thrh_r          <=        'd0;

                end
                
            end
            
            2'b10: begin // a master pkt
                // this bit is used for judging reach_thrh
                if(master_ram_rdata_r1[1] == 'd0) begin  // not reach thrh
                    hit                        <=        1'd1;
                    pkt_dir                    <=        1'b1;

                    wr_ram_master              <=        1'b1;
                    wr_ram_slave               <=        1'b0;
                    wr_ram_global              <=        1'b1;
                    
                    // update master ram for master direction, and same for slave ram to keep data consisteny
                    //                              1st_pkt_arvt,  last_pkt_arvt, flow_durt,                   flow_size,             n_pkt,      pkt_arit,                     flag
                    master_ram_waddr            <=        hash_r2;
                    slave_ram_waddr             <=        r_hash_r2;
                    global_ram_waddr            <=        r_hash_r2;
                
                    // 1-stage and vector feature output
                    o_pkt_size_r               <=        pkt_size_r2;
                    o_pkt_arit_r               <=        pkt_arvt_r2-slave_last_pkt_arvt;
                    o_n_pkt_r                  <=        n_pkt_slave+1'b1;
                    o_size_arit_v_r            <=        'd1;
                    o_flow_durt_r              <=        pkt_arvt_r2-first_pkt_arvt;
                    o_flow_size_r              <=        flow_size+pkt_size_r2;
                    
                    master_ram_wdata       <=        {first_pkt_arvt, pkt_arvt_r2, pkt_arvt_r2-first_pkt_arvt, flow_size+pkt_size_r2, n_pkt_master+1'b1, pkt_arvt_r2-last_pkt_arvt, 2'b01};
                    slave_ram_wdata        <=        {first_pkt_arvt, pkt_arvt_r2, pkt_arvt_r2-first_pkt_arvt, flow_size+pkt_size_r2, n_pkt_master+1'b1, pkt_arvt_r2-last_pkt_arvt, 2'b01};
                    global_ram_wdata       <=        {first_pkt_arvt, pkt_arvt_r2, pkt_arvt_r2-first_pkt_arvt, flow_size+pkt_size_r2, n_pkt_master+1'b1, pkt_arvt_r2-last_pkt_arvt, 2'b01};
                    
                    // flag conuter
                    flag_master_ram_wdata  <=        {master_rst_flag+rst_flag_r2, master_syn_flag+syn_flag_r2, master_fin_flag+fin_flag_r2, master_ack_flag+ack_flag_r2, master_urg_flag+urg_flag_r2, master_push_flag+push_flag_r2};
                    flag_slave_ram_wdata   <=        24'b0;
                    flag_global_ram_wdata  <=        {master_rst_flag+rst_flag_r2, master_syn_flag+syn_flag_r2, master_fin_flag+fin_flag_r2, master_ack_flag+ack_flag_r2, master_urg_flag+urg_flag_r2, master_push_flag+push_flag_r2};
                    
                    o_reach_thrh_r         <=        'd0;


                    // output O(n) feature with the master/slave direction
                    o_n_pkt_master          <=          n_pkt_master + 1'b1;
                    o_flow_durt_master      <=          pkt_arvt_r2-first_pkt_arvt;
                    o_flow_size_master      <=          flow_size + pkt_size_r2;
                    o_rst_cnter_master      <=          master_rst_flag + rst_flag_r2;
                    o_syn_cnter_master      <=          master_syn_flag + syn_flag_r2;
                    o_fin_cnter_master      <=          master_fin_flag + fin_flag_r2;
                    o_ack_cnter_master      <=          master_ack_flag + ack_flag_r2;
                    o_urg_cnter_master      <=          master_urg_flag + urg_flag_r2;
                    o_push_cnter_master     <=          master_push_flag + push_flag_r2;

                    o_n_pkt_slave           <=          n_pkt_global;
                    o_flow_durt_slave       <=          flow_durt_global;
                    o_flow_size_slave       <=          flow_size_global;
                    o_rst_cnter_slave       <=          global_rst_flag;
                    o_syn_cnter_slave       <=          global_syn_flag;
                    o_fin_cnter_slave       <=          global_fin_flag;
                    o_ack_cnter_slave       <=          global_ack_flag;
                    o_urg_cnter_slave       <=          global_urg_flag;
                    o_push_cnter_slave      <=          global_push_flag;

                end

                // flow that reach_thrh, thus nothing needs to be done
                else begin
                    wr_ram_master            <=        1'b0;
                    wr_ram_slave             <=        1'b0;
                    master_ram_wdata         <=        50'd0;
                    slave_ram_wdata          <=        50'd0;
                    slave_ram_waddr          <=        32'd0;
                    hit                      <=        1'd0;
                    pkt_dir                  <=        1'b1;

                    // 1-stage and vector feature output
                    o_pkt_size_r             <=        'd0;
                    o_pkt_arit_r             <=        'd0;
                    o_n_pkt_r                <=        'd0;
                    o_size_arit_v_r          <=        'd0;
                    o_flow_durt_r            <=        'd0;
                    o_flow_size_r            <=        'd0;
                    o_reach_thrh_r           <=        'd0;

                end
            end
            
            default: begin
                wr_ram_master            <=        1'b0;
                wr_ram_slave             <=        1'b0;
                wr_ram_global            <=        1'b0;

                master_ram_wdata         <=        50'd0;
                slave_ram_wdata          <=        50'd0;
                global_ram_wdata         <=        50'd0;

                
                master_ram_waddr         <=        32'd0;
                slave_ram_waddr          <=        32'd0;
                global_ram_waddr         <=        32'd0;

                hit                      <=        1'd0;
                pkt_dir                  <=        1'b1;

                // 1-stage and vector feature output
                o_pkt_size_r             <=        'd0;
                o_pkt_arit_r             <=        'd0;
                o_n_pkt_r                <=        'd0;
                o_size_arit_v_r          <=        'd0;
                o_flow_durt_r            <=        'd0;
                o_flow_size_r            <=        'd0;
                o_reach_thrh_r           <=        'd0;


                o_n_pkt_master          <=          'd0;
                o_flow_durt_master      <=          'd0;
                o_flow_size_master      <=          'd0;
                o_rst_cnter_master      <=          'd0;
                o_syn_cnter_master      <=          'd0;
                o_fin_cnter_master      <=          'd0;
                o_ack_cnter_master      <=          'd0;
                o_urg_cnter_master      <=          'd0;
                o_push_cnter_master     <=          'd0;

                o_n_pkt_slave           <=          'd0;
                o_flow_durt_slave       <=          'd0;
                o_flow_size_slave       <=          'd0;
                o_rst_cnter_slave       <=          'd0;
                o_syn_cnter_slave       <=          'd0;
                o_fin_cnter_slave       <=          'd0;
                o_ack_cnter_slave       <=          'd0;
                o_urg_cnter_slave       <=          'd0;
                o_push_cnter_slave      <=          'd0;

            end
            endcase

        end
        else begin
            wr_ram_master                   <=        1'b0;
            wr_ram_slave                    <=        1'b0;
            master_ram_wdata                <=        50'd0;
            slave_ram_wdata                 <=        50'd0;
            flag_master_ram_wdata           <=        24'd0;
            flag_slave_ram_wdata            <=        24'd0;            
            being_judge_hit                 <=        1'd0;
            hit                             <=        1'd0;
            pkt_dir                         <=        1'b1;

            // 1-stage and vector feature output
            o_pkt_size_r                    <=        'd0;
            o_pkt_arit_r                    <=        'd0;
            o_n_pkt_r                       <=        'd0;
            o_size_arit_v_r                 <=        'd0;
            o_flow_durt_r                   <=        'd0;
            o_flow_size_r                   <=        'd0;
            o_reach_thrh_r                  <=        'd0;


            o_n_pkt_master          <=          'd0;
            o_flow_durt_master      <=          'd0;
            o_flow_size_master      <=          'd0;
            o_rst_cnter_master      <=          'd0;
            o_syn_cnter_master      <=          'd0;
            o_fin_cnter_master      <=          'd0;
            o_ack_cnter_master      <=          'd0;
            o_urg_cnter_master      <=          'd0;
            o_push_cnter_master     <=          'd0;

            o_n_pkt_slave           <=          'd0;
            o_flow_durt_slave       <=          'd0;
            o_flow_size_slave       <=          'd0;
            o_rst_cnter_slave       <=          'd0;
            o_syn_cnter_slave       <=          'd0;
            o_fin_cnter_slave       <=          'd0;
            o_ack_cnter_slave       <=          'd0;
            o_urg_cnter_slave       <=          'd0;
            o_push_cnter_slave      <=          'd0;

        end
    end
end



/*  
    The data-format of two state ram: 
    Size is in 50bit x 4k.
    49b-42b            41b-34b            33b-26b        25b-18b        17b-10b        9b-2b        1b-0b
    1st_pkt_arvt    last_pkt_arvt         flow_durt      flow_size      n_pkt          pkt_arit    flag

*/






// used for tracking flow with hash value of positive direction
TRACKER_STATE_RAM state_ram_master(
    // wr port
    .addra                          (master_ram_waddr[`HASH_BW:0]),
    .clka                           (clk),
    .dina                           (master_ram_wdata),
    .wea                            (wr_ram_master),

    // rd port
    .addrb                          (hash[`HASH_BW:0]),
    .doutb                          (master_ram_rdata),
    .clkb                           (clk),
    .enb                            (1'b1)
);

// used for tracking flow with reverse hash value
TRACKER_STATE_RAM state_ram_slave(
    // wr port
    .addra                          (slave_ram_waddr[`HASH_BW:0]), // r_hash or hash, hash in new flow cases
    .clka                           (clk),
    .dina                           (slave_ram_wdata),
    .wea                            (wr_ram_slave),

    // rd port
    .addrb                          (hash[`HASH_BW:0]),
    .doutb                          (slave_ram_rdata),
    .clkb                           (clk),
    .enb                            (1'b1)
);




// introduce GlobalRAM to provide feature info of global traffic
TRACKER_STATE_RAM state_ram_global (
    // wr port
    .addra                          (global_ram_waddr[`HASH_BW:0]), // r_hash or hash, hash in new flow cases
    .clka                           (clk),
    .dina                           (global_ram_wdata),
    .wea                            (wr_ram_global),

    // rd port
    .addrb                          (hash[`HASH_BW:0]),
    .doutb                          (global_ram_rdata),
    .clkb                           (clk),
    .enb                            (1'b1)
);












reg     [49:0]                          master_ram_rdata_r0;
reg     [49:0]                          master_ram_rdata_r1;
reg     [49:0]                          master_ram_rdata_r2;

reg     [49:0]                          slave_ram_rdata_r0;
reg     [49:0]                          slave_ram_rdata_r1;
reg     [49:0]                          slave_ram_rdata_r2;


reg     [49:0]                          global_ram_rdata_r0;
reg     [49:0]                          global_ram_rdata_r1;
reg     [49:0]                          global_ram_rdata_r2;

always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        master_ram_rdata_r0                <=              50'd0;
        master_ram_rdata_r1                <=              50'd0;
        master_ram_rdata_r2                <=              50'd0;

        slave_ram_rdata_r0                 <=              50'd0;
        slave_ram_rdata_r1                 <=              50'd0;
        slave_ram_rdata_r2                 <=              50'd0;

        global_ram_rdata_r0                <=              50'd0;
        global_ram_rdata_r1                <=              50'd0;
        global_ram_rdata_r2                <=              50'd0;
    end
    else begin
        master_ram_rdata_r0                <=              master_ram_rdata;
        master_ram_rdata_r1                <=              master_ram_rdata_r0;
        master_ram_rdata_r2                <=              master_ram_rdata_r1;

        slave_ram_rdata_r0                 <=              slave_ram_rdata;
        slave_ram_rdata_r1                 <=              slave_ram_rdata_r0;
        slave_ram_rdata_r2                 <=              slave_ram_rdata_r1;

        global_ram_rdata_r0                <=              global_ram_rdata;
        global_ram_rdata_r1                <=              global_ram_rdata_r0;
        global_ram_rdata_r2                <=              global_ram_rdata_r1;
    end
end







/*  
    The data-format of two flag ram: 
    Size is in 24bit x 4k.
    23-20b      19-16b      15-12b      11-8b       7-4b        3-0b
    rst_cnt     syn_cnt     fin_cnt     ack_cnt     urg_cnt     push_cnt
*/


reg     [23:0]                                      flag_master_ram_wdata;
reg     [23:0]                                      flag_slave_ram_wdata;
reg     [23:0]                                      flag_global_ram_wdata;
wire    [23:0]                                      flag_master_ram_rdata;
wire    [23:0]                                      flag_slave_ram_rdata;
wire    [23:0]                                      flag_global_ram_rdata;

// used for tracking flags with hash value of positive direction
FLAG_COUNTER_RAM flag_ram_master(
    // wr port
    .addra                          (master_ram_waddr[`HASH_BW:0]),
    .clka                           (clk),
    .dina                           (flag_master_ram_wdata),
    .wea                            (wr_ram_master),

    // rd port
    .addrb                          (hash[`HASH_BW:0]),
    .doutb                          (flag_master_ram_rdata),
    .clkb                           (clk),
    .enb                            (1'b1)
);

// used for tracking flags with reverse hash value
FLAG_COUNTER_RAM flag_ram_slave(
    // wr port
    .addra                          (slave_ram_waddr[`HASH_BW:0]), // r_hash or hash, hash in new flow cases
    .clka                           (clk),
    .dina                           (flag_slave_ram_wdata),
    .wea                            (wr_ram_slave),

    // rd port
    .addrb                          (hash[`HASH_BW:0]),
    .doutb                          (flag_slave_ram_rdata),
    .clkb                           (clk),
    .enb                            (1'b1)

);




FLAG_COUNTER_RAM flag_ram_global(
    // wr port
    .addra                          (global_ram_waddr[`HASH_BW:0]), // r_hash or hash, hash in new flow cases
    .clka                           (clk),
    .dina                           (flag_global_ram_wdata),
    .wea                            (wr_ram_global),

    // rd port
    .addrb                          (hash[`HASH_BW:0]),
    .doutb                          (flag_global_ram_rdata),
    .clkb                           (clk),
    .enb                            (1'b1)
);




reg     [23:0]                          flag_master_ram_rdata_r0;
reg     [23:0]                          flag_master_ram_rdata_r1;
reg     [23:0]                          flag_master_ram_rdata_r2;

reg     [23:0]                          flag_slave_ram_rdata_r0;
reg     [23:0]                          flag_slave_ram_rdata_r1;
reg     [23:0]                          flag_slave_ram_rdata_r2;


reg     [23:0]                          flag_global_ram_rdata_r0;
reg     [23:0]                          flag_global_ram_rdata_r1;
reg     [23:0]                          flag_global_ram_rdata_r2;

always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        flag_master_ram_rdata_r0                <=              24'd0;
        flag_master_ram_rdata_r1                <=              24'd0;
        flag_master_ram_rdata_r2                <=              24'd0;

        flag_slave_ram_rdata_r0                 <=              24'd0;
        flag_slave_ram_rdata_r1                 <=              24'd0;
        flag_slave_ram_rdata_r2                 <=              24'd0;

        flag_global_ram_rdata_r0                <=              24'd0;
        flag_global_ram_rdata_r1                <=              24'd0;
        flag_global_ram_rdata_r2                <=              24'd0;
    end
    else begin
        flag_master_ram_rdata_r0                <=              flag_master_ram_rdata;
        flag_master_ram_rdata_r1                <=              flag_master_ram_rdata_r0;
        flag_master_ram_rdata_r2                <=              flag_master_ram_rdata_r1;

        flag_slave_ram_rdata_r0                 <=              flag_slave_ram_rdata;
        flag_slave_ram_rdata_r1                 <=              flag_slave_ram_rdata_r0;
        flag_slave_ram_rdata_r2                 <=              flag_slave_ram_rdata_r1;

        flag_global_ram_rdata_r0                <=              flag_global_ram_rdata;
        flag_global_ram_rdata_r1                <=              flag_global_ram_rdata_r0;
        flag_global_ram_rdata_r2                <=              flag_global_ram_rdata_r1;
    end
end


wire    [3:0]                                                   slave_rst_flag;
wire    [3:0]                                                   slave_syn_flag;
wire    [3:0]                                                   slave_fin_flag;
wire    [3:0]                                                   slave_ack_flag;
wire    [3:0]                                                   slave_urg_flag;
wire    [3:0]                                                   slave_push_flag;

assign        slave_rst_flag                    =        flag_slave_ram_rdata_r1[23:20];
assign        slave_syn_flag                    =        flag_slave_ram_rdata_r1[19:16];
assign        slave_fin_flag                    =        flag_slave_ram_rdata_r1[15:12];
assign        slave_ack_flag                    =        flag_slave_ram_rdata_r1[11:8];
assign        slave_urg_flag                    =        flag_slave_ram_rdata_r1[7:4];
assign        slave_push_flag                   =        flag_slave_ram_rdata_r1[3:0];



wire    [3:0]                                                   master_rst_flag;
wire    [3:0]                                                   master_syn_flag;
wire    [3:0]                                                   master_fin_flag;
wire    [3:0]                                                   master_ack_flag;
wire    [3:0]                                                   master_urg_flag;
wire    [3:0]                                                   master_push_flag;

assign        master_rst_flag                    =        flag_master_ram_rdata_r1[23:20];
assign        master_syn_flag                    =        flag_master_ram_rdata_r1[19:16];
assign        master_fin_flag                    =        flag_master_ram_rdata_r1[15:12];
assign        master_ack_flag                    =        flag_master_ram_rdata_r1[11:8];
assign        master_urg_flag                    =        flag_master_ram_rdata_r1[7:4];
assign        master_push_flag                   =        flag_master_ram_rdata_r1[3:0];



wire    [3:0]                                                   global_rst_flag;
wire    [3:0]                                                   global_syn_flag;
wire    [3:0]                                                   global_fin_flag;
wire    [3:0]                                                   global_ack_flag;
wire    [3:0]                                                   global_urg_flag;
wire    [3:0]                                                   global_push_flag;

assign        global_rst_flag                    =        flag_global_ram_rdata_r1[23:20];
assign        global_syn_flag                    =        flag_global_ram_rdata_r1[19:16];
assign        global_fin_flag                    =        flag_global_ram_rdata_r1[15:12];
assign        global_ack_flag                    =        flag_global_ram_rdata_r1[11:8];
assign        global_urg_flag                    =        flag_global_ram_rdata_r1[7:4];
assign        global_push_flag                   =        flag_global_ram_rdata_r1[3:0];



endmodule
