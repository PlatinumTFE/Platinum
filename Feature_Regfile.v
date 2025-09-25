/* 

    2025/8/28   version1.1

*/

module  Feature_Regfile (
    input   wire                                clk,
    input   wire                                rst_n,

    // inst
    input   wire                                feature_v,
    input   wire                                o1_inst,
    input   wire    [3:0]                       on_master_inst,
    input   wire    [3:0]                       on_slave_inst,

    // input feature
    // output direction
    input  wire    [0:0]                        i_pkt_dir, // 1=master, 0=slave
    
    // input O(1) feature, these features' directions follow the input direction
    input  wire    [7:0]                        i_pkt_size,
    input  wire    [7:0]                        i_pkt_arit,
    input  wire    [7:0]                        i_wind_size,
    input  wire    [3:0]                        i_header_size,
    
    
    // input O(n) feature with the master direction
    input  wire     [7:0]                       i_n_pkt_master,
    input  wire     [7:0]                       i_flow_durt_master,
    input  wire     [7:0]                       i_flow_size_master,
    input  wire     [7:0]                       i_rst_cnter_master,
    input  wire     [7:0]                       i_syn_cnter_master,
    input  wire     [7:0]                       i_fin_cnter_master,
    input  wire     [7:0]                       i_ack_cnter_master,
    input  wire     [7:0]                       i_urg_cnter_master,
    input  wire     [7:0]                       i_push_cnter_master,


    // input O(n) feature with the slave direction
    input  wire     [7:0]                       i_n_pkt_slave,
    input  wire     [7:0]                       i_flow_durt_slave,
    input  wire     [7:0]                       i_flow_size_slave,
    input  wire     [7:0]                       i_rst_cnter_slave,
    input  wire     [7:0]                       i_syn_cnter_slave,
    input  wire     [7:0]                       i_fin_cnter_slave,
    input  wire     [7:0]                       i_ack_cnter_slave,
    input  wire     [7:0]                       i_urg_cnter_slave,
    input  wire     [7:0]                       i_push_cnter_slave,

    // output
    output  wire    [16*8-1:0]                  o_frf_vector
);

reg     [7:0]                                   frf0;
reg     [7:0]                                   frf1;
reg     [7:0]                                   frf2;
reg     [7:0]                                   frf3;
reg     [7:0]                                   frf4;
reg     [7:0]                                   frf5;
reg     [7:0]                                   frf6;
reg     [7:0]                                   frf7;
reg     [7:0]                                   frf8;
reg     [7:0]                                   frf9;
reg     [7:0]                                   frf10;
reg     [7:0]                                   frf11;
reg     [7:0]                                   frf12;
reg     [7:0]                                   frf13;
reg     [7:0]                                   frf14;
reg     [7:0]                                   frf15;



always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        frf0                            <=      'd0;
        frf1                            <=      'd0;
        frf2                            <=      'd0;
        frf3                            <=      'd0;
        frf4                            <=      'd0;
        frf5                            <=      'd0;
        frf6                            <=      'd0;
        frf7                            <=      'd0;
        frf8                            <=      'd0;
        frf9                            <=      'd0;
        frf10                           <=      'd0;
        frf11                           <=      'd0;
        frf12                           <=      'd0;
        frf13                           <=      'd0;
        frf14                           <=      'd0;
        frf15                           <=      'd0;
    end
    else begin
        if  (feature_v) begin
            // O(1) feature select
            if  (i_pkt_dir) begin
                frf0                        <=      'd1;
            end
            else begin
                frf0                        <=      'd0;
            end

            frf1                            <=      i_pkt_size;
            frf2                            <=      i_pkt_arit;
            
            if  (o1_inst) begin
                frf3                        <=      i_wind_size;
            end
            else begin
                frf3                        <=      i_header_size;              
            end


            // O(n) master select
            frf4                            <=      i_n_pkt_master;
            frf5                            <=      i_flow_durt_master;
            frf6                            <=      i_flow_size_master;

            case (on_master_inst)
                5'd0:  begin frf7 <= i_rst_cnter_master; frf8 <= i_syn_cnter_master; frf9 <= i_fin_cnter_master; end
                5'd1:  begin frf7 <= i_rst_cnter_master; frf8 <= i_syn_cnter_master; frf9 <= i_ack_cnter_master; end
                5'd2:  begin frf7 <= i_rst_cnter_master; frf8 <= i_syn_cnter_master; frf9 <= i_urg_cnter_master; end
                5'd3:  begin frf7 <= i_rst_cnter_master; frf8 <= i_syn_cnter_master; frf9 <= i_push_cnter_master; end

                5'd4:  begin frf7 <= i_rst_cnter_master; frf8 <= i_fin_cnter_master; frf9 <= i_syn_cnter_master; end
                5'd5:  begin frf7 <= i_rst_cnter_master; frf8 <= i_fin_cnter_master; frf9 <= i_ack_cnter_master; end
                5'd6:  begin frf7 <= i_rst_cnter_master; frf8 <= i_fin_cnter_master; frf9 <= i_urg_cnter_master; end
                5'd7:  begin frf7 <= i_rst_cnter_master; frf8 <= i_fin_cnter_master; frf9 <= i_push_cnter_master; end

                5'd8:  begin frf7 <= i_rst_cnter_master; frf8 <= i_ack_cnter_master; frf9 <= i_syn_cnter_master; end
                5'd9:  begin frf7 <= i_rst_cnter_master; frf8 <= i_ack_cnter_master; frf9 <= i_fin_cnter_master; end
                5'd10: begin frf7 <= i_rst_cnter_master; frf8 <= i_ack_cnter_master; frf9 <= i_urg_cnter_master; end
                5'd11: begin frf7 <= i_rst_cnter_master; frf8 <= i_ack_cnter_master; frf9 <= i_push_cnter_master; end

                5'd12: begin frf7 <= i_rst_cnter_master; frf8 <= i_urg_cnter_master; frf9 <= i_syn_cnter_master; end
                5'd13: begin frf7 <= i_rst_cnter_master; frf8 <= i_urg_cnter_master; frf9 <= i_fin_cnter_master; end
                5'd14: begin frf7 <= i_rst_cnter_master; frf8 <= i_urg_cnter_master; frf9 <= i_ack_cnter_master; end
                5'd15: begin frf7 <= i_rst_cnter_master; frf8 <= i_urg_cnter_master; frf9 <= i_push_cnter_master; end

                5'd16: begin frf7 <= i_rst_cnter_master; frf8 <= i_push_cnter_master; frf9 <= i_syn_cnter_master; end
                5'd17: begin frf7 <= i_rst_cnter_master; frf8 <= i_push_cnter_master; frf9 <= i_fin_cnter_master; end
                5'd18: begin frf7 <= i_rst_cnter_master; frf8 <= i_push_cnter_master; frf9 <= i_ack_cnter_master; end
                5'd19: begin frf7 <= i_rst_cnter_master; frf8 <= i_push_cnter_master; frf9 <= i_urg_cnter_master; end

                default: begin
                    frf7 <= 'd0; frf8 <= 'd0; frf9 <= 'd0; 
                end
            endcase



            // O(n) slave select
            frf10                           <=      i_n_pkt_slave;
            frf11                           <=      i_flow_durt_slave;
            frf12                           <=      i_flow_size_slave;

            case (on_slave_inst)
                5'd0:  begin frf13 <= i_rst_cnter_slave; frf14 <= i_syn_cnter_slave; frf15 <= i_fin_cnter_slave; end
                5'd1:  begin frf13 <= i_rst_cnter_slave; frf14 <= i_syn_cnter_slave; frf15 <= i_ack_cnter_slave; end
                5'd2:  begin frf13 <= i_rst_cnter_slave; frf14 <= i_syn_cnter_slave; frf15 <= i_urg_cnter_slave; end
                5'd3:  begin frf13 <= i_rst_cnter_slave; frf14 <= i_syn_cnter_slave; frf15 <= i_push_cnter_slave; end

                5'd4:  begin frf13 <= i_rst_cnter_slave; frf14 <= i_fin_cnter_slave; frf15 <= i_syn_cnter_slave; end
                5'd5:  begin frf13 <= i_rst_cnter_slave; frf14 <= i_fin_cnter_slave; frf15 <= i_ack_cnter_slave; end
                5'd6:  begin frf13 <= i_rst_cnter_slave; frf14 <= i_fin_cnter_slave; frf15 <= i_urg_cnter_slave; end
                5'd7:  begin frf13 <= i_rst_cnter_slave; frf14 <= i_fin_cnter_slave; frf15 <= i_push_cnter_slave; end

                5'd8:  begin frf13 <= i_rst_cnter_slave; frf14 <= i_ack_cnter_slave; frf15 <= i_syn_cnter_slave; end
                5'd9:  begin frf13 <= i_rst_cnter_slave; frf14 <= i_ack_cnter_slave; frf15 <= i_fin_cnter_slave; end
                5'd10: begin frf13 <= i_rst_cnter_slave; frf14 <= i_ack_cnter_slave; frf15 <= i_urg_cnter_slave; end
                5'd11: begin frf13 <= i_rst_cnter_slave; frf14 <= i_ack_cnter_slave; frf15 <= i_push_cnter_slave; end

                5'd12: begin frf13 <= i_rst_cnter_slave; frf14 <= i_urg_cnter_slave; frf15 <= i_syn_cnter_slave; end
                5'd13: begin frf13 <= i_rst_cnter_slave; frf14 <= i_urg_cnter_slave; frf15 <= i_fin_cnter_slave; end
                5'd14: begin frf13 <= i_rst_cnter_slave; frf14 <= i_urg_cnter_slave; frf15 <= i_ack_cnter_slave; end
                5'd15: begin frf13 <= i_rst_cnter_slave; frf14 <= i_urg_cnter_slave; frf15 <= i_push_cnter_slave; end

                5'd16: begin frf13 <= i_rst_cnter_slave; frf14 <= i_push_cnter_slave; frf15 <= i_syn_cnter_slave; end
                5'd17: begin frf13 <= i_rst_cnter_slave; frf14 <= i_push_cnter_slave; frf15 <= i_fin_cnter_slave; end
                5'd18: begin frf13 <= i_rst_cnter_slave; frf14 <= i_push_cnter_slave; frf15 <= i_ack_cnter_slave; end
                5'd19: begin frf13 <= i_rst_cnter_slave; frf14 <= i_push_cnter_slave; frf15 <= i_urg_cnter_slave; end

                default: begin
                    frf13 <= 'd0; frf14 <= 'd0; frf15 <= 'd0; 
                end
            endcase

        end
        else begin
            frf0                            <=      'd0;
            frf1                            <=      'd0;
            frf2                            <=      'd0;
            frf3                            <=      'd0;
            frf4                            <=      'd0;
            frf5                            <=      'd0;
            frf6                            <=      'd0;
            frf7                            <=      'd0;
            frf8                            <=      'd0;
            frf9                            <=      'd0;
            frf10                           <=      'd0;
            frf11                           <=      'd0;
            frf12                           <=      'd0;
            frf13                           <=      'd0;
            frf14                           <=      'd0;
            frf15                           <=      'd0;
        end
    end
end




reg     [127:0]                                     frf_vector;
assign  o_frf_vector                        =       frf_vector;

always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        frf_vector                          <=      128'b0;
    end
    else begin
        frf_vector = {frf15, frf14, frf13, frf12, frf11, frf10, frf9, frf8, 
                    frf7, frf6, frf5, frf4, frf3, frf2, frf1, frf0};
    end
end






endmodule