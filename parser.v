/*========================================================================================================*\
          Filename : systolic_array.v
            Author : LL
       Description : top of compute array
         Called by : 
  Revision History : 04/9/2022 Revision 0.0  LL
           Company : 662
============================================================================================================
          Comments :
          a. 
          b. 
          c. 
          d. 
\*========================================================================================================*/

module parser
(

//============================================== clk & rst ===========================================//

 input         wire            clk             //clk
,input         wire            rst_n             //active low reset synch to clk


,input         wire        [519:0]    data_in             //rd data from sram 
,input         wire            data_in_valid         //rd data en 

,output         reg        [7:0] pkt_size
,output         reg        [7:0] flag
,output         reg        [31:0] SIP
,output         reg        [31:0] DIP
,output         reg        [7:0] protocol

);

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        pkt_size        <= 8'b0;
        flag      <= 8'b1;
        SIP     <= 32'b0;
        DIP            <= 32'b0;
        protocol            <= 8'b0;
    end
    
    else begin
    if(data_in_valid)begin
        pkt_size              <= data_in[375:368];
        flag                  <= ((data_in[327:320]==8'h6) ? 8'h1 : 8'h2);
        SIP                   <= data_in[303:256];
        DIP                   <= data_in[255:208];
        protocol              <= data_in[327:320];
        end
    else begin
        pkt_size              <= 'b0;
        flag                  <=  'b0;
        SIP                   <=  'b0;
        DIP                   <= 'b0;
        protocol              <=  'b0;
    end
    end
end    

                                                                       

endmodule
