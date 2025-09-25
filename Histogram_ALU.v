/*  
    25/09/06    Version 1.0

*/

module Histogram_ALU (
    input   wire                                clk,
    input   wire                                rst_n,

    input   wire    [7:0]                       cur_data,
    input   wire                                cur_data_v,
    input   wire    [63:0]                      history_data,
    input   wire                                i_dst_id,

    output  wire    [63:0]                      o_histogram_data,
    output  wire                                o_histogram_data_v,
    output  wire                                o_dst_id

);


assign  o_histogram_data_v              =       histogram_data_v;
assign  o_dst_id                        =       dst_id;
reg                                             histogram_data_v;
reg                                             dst_id;

always @ (posedge clk or negedge rst_n) begin
    if(~rst_n) begin
        histogram_data_v                <=      1'b0;
    end
    else begin
        histogram_data_v                <=      cur_data_v;
        dst_id                          <=      i_dst_id;
    end
end



reg     [7:0]                   counter     [7:0];
assign      o_histogram_data        =   {
                                        counter[7], 
                                        counter[6], counter[5], counter[4], 
                                        counter[3], counter[2], counter[1], 
                                        counter[0]
                                    };


genvar k;
generate
    for (k = 0; k < 8; k = k + 1) begin : counter_update
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                counter[k] <= 8'd0;
            end
            else begin
                if (cur_data_v) begin
                    // Update all counters in parallel
                    if (cur_data[7:5] == k) begin
                        // Selected counter: increment
                        counter[k] <= history_data[k*8+7 : k*8] + 8'd1;
                    end
                    else begin
                        counter[k] <= history_data[k*8+7 : k*8];
                    end
                end
            end
        end
    end
endgenerate

endmodule