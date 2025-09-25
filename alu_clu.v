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

module alu_clu
(

//============================================== clk & rst ===========================================//
 input         wire            clk             //clk
,input         wire            rst_n             //active low reset synch to clk

 ,input         wire    [191:0]        inst             //clk

//,input         wire    [3:0]        src1             //active low reset synch to clk
//,input         wire    [3:0]        src2             //active low reset synch to clk
                    
,output     reg    [7:0]        out             //wr data to sram     

,input         wire            data_in_valid         //rd data en 
,input         wire    [103:0]        meta             //active low reset synch to clk
,input         wire    [127:0]        hist             //active low reset synch to clk
    
,input         wire    [4:0]        n_pkt             //active low reset synch to clk
,input         wire    [3:0]        num             //active low reset synch to clk
,input         wire            no_wr             //active low reset synch to clk

);

wire   [11:0] alu_inst;
wire   [7:0] src1,src2,op;

assign  alu_inst    =   (num==4'd0)  ?  inst[11:0]   : 
                        (num==4'd1)  ?  inst[23:12]   : 
                        (num==4'd2)  ?  inst[35:24]   : 
                        (num==4'd3)  ?  inst[47:36]   : 
                        (num==4'd4)  ?  inst[59:48]   : 
                        (num==4'd5)  ?  inst[71:60]   : 
                        (num==4'd6)  ?  inst[83:72]   : 
                        (num==4'd7)  ?  inst[95:84]   : 
                        (num==4'd8)  ?  inst[107:96]   : 
                        (num==4'd9)  ?  inst[119:108]   : 
                        (num==4'd10) ?  inst[131:120]   : 
                        (num==4'd11) ?  inst[143:132]   : 
                        (num==4'd12) ?  inst[155:144]   : 
                        (num==4'd13) ?  inst[167:156]   : 
                        (num==4'd14) ?  inst[179:168]   : 
                                        inst[191:180]   ;
                                        
assign  op          =  alu_inst[11:8];

assign  src1    =       (alu_inst[7:4]==4'd0)  ?  meta[7:0]   : 
                        (alu_inst[7:4]==4'd1)  ?  meta[15:8]   : 
                        (alu_inst[7:4]==4'd2)  ?  meta[23:16]   : 
                        (alu_inst[7:4]==4'd3)  ?  meta[31:24]   : 
                        (alu_inst[7:4]==4'd4)  ?  meta[39:32]   : 
                        (alu_inst[7:4]==4'd5)  ?  meta[47:40]   : 
                        (alu_inst[7:4]==4'd6)  ?  meta[55:48]   : 
                        (alu_inst[7:4]==4'd7)  ?  meta[63:56]   : 
                        (alu_inst[7:4]==4'd8)  ?  meta[71:64]   : 
                        (alu_inst[7:4]==4'd9)  ?  meta[79:72]   : 
                        (alu_inst[7:4]==4'd10) ?  meta[89:80]   : 
                        (alu_inst[7:4]==4'd11) ?  meta[95:88]   : 
                        (alu_inst[7:4]==4'd12) ?  meta[103:96]   : 
                                                  4'b0 ;   
                                        
assign  src2    =       (alu_inst[3:0]==4'd0)  ?  hist[7:0]   : 
                        (alu_inst[3:0]==4'd1)  ?  hist[15:8]   : 
                        (alu_inst[3:0]==4'd2)  ?  hist[23:16]  : 
                        (alu_inst[3:0]==4'd3)  ?  hist[31:24]  : 
                        (alu_inst[3:0]==4'd4)  ?  hist[39:32]  : 
                        (alu_inst[3:0]==4'd5)  ?  hist[47:40]  : 
                        (alu_inst[3:0]==4'd6)  ?  hist[55:48]  : 
                        (alu_inst[3:0]==4'd7)  ?  hist[63:56]  : 
                        (alu_inst[3:0]==4'd8)  ?  hist[71:64]   : 
                        (alu_inst[3:0]==4'd9)  ?  hist[79:72]    : 
                        (alu_inst[3:0]==4'd10) ?  hist[89:80]    : 
                        (alu_inst[3:0]==4'd11) ?  hist[95:88]    : 
                        (alu_inst[3:0]==4'd12) ?  hist[103:96]   : 
                        (alu_inst[3:0]==4'd13) ?  hist[111:104]   : 
                        (alu_inst[3:0]==4'd14) ?  hist[119:112]   : 
                                                  hist[127:120]   ;                                                                            
                                       
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        out        <= 8'b0;
    end
    else begin
        if(data_in_valid)begin
                if(no_wr)
                    out        <= 8'b0;
                else
                case(op)
                    8'd0:    out        <= 8'b0;
                    8'd1:    out        <= src1+src2;
                    8'd2:    out        <= ((src1>src2)?src1:src2);
                    8'd3:    out        <= ((src1>src2)?src2:src1);
                    8'd4:    out        <= src1;
                    8'd5:    out        <= (((n_pkt+src2)==num)?src1:out);
                    default:out        <= 8'b0;
                endcase
        end
        else begin
            out        <= 8'b0;
        end
    end
end                            
                            




endmodule
