/*========================================================================================================*\
          Filename : Feature_extractor.v
            Author : winters
       Description : function kernel of feature extraction
         Called by : 
  Revision History : 20/6/2022 Revision 0.0  LL
  Revision History : 28/8/2023 Revision 1.0  winter
           Company : NUDT 662
============================================================================================================
          Comments :
          a. pkt_in is 512b, needs AXI make up two 256b words
          b. 
          c. 
          d. 
\*========================================================================================================*/

module Feature_extraction
(

//============================================== clk & rst ===========================================//

 input         wire                                clk             //clk
,input      wire                                clk_comp
,input         wire                                rst_n             //active low reset synch to clk

,input         wire    [127:0]                        mem_data_i         //rd data from sram 
,input         wire                                mem_data_i_v     //rd data en         
                
,output     reg        [127:0]                        mem_data_o_fm     //wr data to sram     
    
,output     reg        [11:0]                        addr2fea_mem_fm //wr data addr to sram     
,output     reg                                    wr2fea_mem_fm     //wr data en     

,output     reg        [11:0]                        addr2ai         //wr data to sram     

,output     reg        [9:0]                        rdy_fifo_depth     //wr data to sram 
,input         wire                                rdy_fifo_rd     //rd data en 

,output     reg        [103:0]                        tuple2rv         //wr data to sram 

,output     reg        [47:0]                        mac2rv             //wr data to sram 


,input         wire                                flight_fifo_rd     //rd data en 
,input         wire    [31:0]                        ctrl_info_i     //rd data from sram 
,input         wire                                ctrl_info_i_v     //rd data en 
,input         wire    [31:0]                        ctrl_info_addr_i    //rd data from sram 

,input         wire    [519:0]                        pkt_in            // input pkt content
,input         wire                                pkt_in_v        // input pkt valid

);

reg        [127:0]    mem_data_o         ;    //wr data to sram     

reg        [11:0]    addr2fea_mem     ;        //wr data to sram     
reg            wr2fea_mem     ;    //wr data en     

wire  [163:0]  inflightfifo_o;
reg    rdyfifo_i_v, inflightfifo_i_v;
reg     [11:0]  rdyfifo_i;
reg     [163:0]inflightfifo_i;

reg [15:0]   cur_time;
reg [47:0]   mac;
reg [15:0]   cur_pkt_arvt;

reg pkt_in_v;

reg    [4:0]   N_pkt_thrh;
reg             use_payload;
reg             dir_settings;
reg     [4:0]   N_pkt;
reg     no_wr;
wire    [11:0]  rdy_fifo_o;

wire[7:0]     pkt_size;
wire[7:0]     flag;
wire[31:0]     SIP;
wire[31:0]     DIP;
wire[7:0]    protocol;

reg [1:0]clear_crc;
reg [172:0]pkt_ram_in;
reg [16:0]pkt_arvt_in;
reg [172:0]clear_hash;

reg pkt_wr_arvt;
reg pkt_wr_ram;
reg clear;
wire[172:0] pkt_ram;

reg [2:0]   current_state;   

wire  [15:0]  cur_pkt_intv;


reg    [191:0]inst;
wire    [103:0]meta;
reg    [127:0]hist;
wire   [7:0] out_reg[15:0];

reg     [4095:0]    ini_reg;




localparam    IDLE_S          =    2'd0    ,
            wait_read_S     =    2'd1    ,
            check_s          =    2'd2    ,
            finish_s        =    2'd3    ;




reg     [103:0]                             tuple;
wire    [31:0]                              CRC;
wire    [11:0]                              crc;
assign  crc =   CRC[11:0];
// generate hash value
CRC32_D104   CRC32_D104_inst   (
.d(tuple)
,.crc_last(32'hffff_ffff)
,.crc_out(CRC  )
);


// get tuple
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
            tuple                <= 104'b0;
            mac                    <= 48'b0;
            cur_pkt_arvt        <= 16'b0;
            pkt_in_v            <= 1'b0;
    end
    else begin
        if((pkt_in_v)&&(pkt_in[519]==1'b1)) begin
            if(pkt_in[327:320] == 'd6 || pkt_in[327:320] == 'd17) begin // is a TCP or UCP pkt
                tuple            <= {pkt_in[399:392], pkt_in[303:208]};
            end
            end begin
                tuple           <=  tuple;
            end

            mac                    <= pkt_in[511:464];
            cur_pkt_arvt        <= cur_time;
            pkt_in_v            <= 1'b1;
        end 
        else begin
            tuple                <= tuple;
            mac                    <= pkt_in[511:464];
            cur_pkt_arvt        <= cur_time;
            pkt_in_v            <= 1'b0;
        end 
    end
end    




wire    data_in_valid_head;

assign data_in_valid_head  =  (pkt_in_v)&&(pkt_in[519]==1'b1);

(* DONT_TOUCH = "yes" *) truedualportram_signleclock_rdenab_outputaclr_w173d4096 hash_inst(
        .rsta      (!rst_n               ),  //asynchronous reset(high active)
        // .rstb      (!rst_n               ),
        .regcea     (1'b1),
        .regceb     (1'b1),            
         
        .addra     (crc                         ),  //RAM read address
        .addrb     (clear_crc                         ),  //RAM write address
        .clka      (clk                        ),  //ASYNC WriteClk, SYNC use wrclk,
        .clkb      (clk                        ),
        .dina      (pkt_ram_in            ),  //
        .dinb      (clear_hash            ),  //RAM input data
        .ena       (1'b1                   ),  //RAM read request(high active)
        .enb       (1'b1                   ),  //
        .wea       (pkt_wr_ram                   ),  //
        .web       (clear             ),  //RAM write request(high active)
        .douta     (pkt_ram                    ),  //RAM output data
        .doutb     (                       )   //
);      
/*
truedualportram_singleclock_rdenab_outputaclr_w16d4096 arvt_inst(
        .rsta      (!rst_n               ),  //asynchronous reset(high active)
        .rstb      (!rst_n               ),
        .regcea     (1'b1),
        .regceb     (1'b1),            
         
        .addra     (crc                         ),  //RAM read address
        .addrb     (clear_crc                         ),  //RAM write address
        .clka      (clk                        ),  //ASYNC WriteClk, SYNC use wrclk,
        .clkb      (clk                        ),
        .dina      (pkt_arvt_in            ),  //
        .dinb      (clear_hash            ),  //RAM input data
        .ena       (1'b1                   ),  //RAM read request(high active)
        .enb       (1'b1                   ),  //
        .wea       (pkt_wr_arvt                   ),  //
        .web       (clear             ),  //RAM write request(high active)
        .douta     (pkt_ram                    ),  //RAM output data
        .doutb     (                       )   //
);      

*/
assign cur_pkt_intv =   cur_time - pkt_ram[20:5];

assign meta =   {pkt_size,cur_pkt_intv,flag,7'b0,dir_settings,SIP,DIP,protocol};

(* DONT_TOUCH = "yes" *) parser inst_perser(
.        clk(clk)             //clk
,.        rst_n(rst_n)             //active low reset synch to clk


,.    pkt_in (pkt_in)            //rd data from sram 
,.    pkt_in_v(data_in_valid_head)         //rd data en 

,.     pkt_size(pkt_size)
,.     flag(flag)
,.     SIP(SIP)
,.     DIP(DIP)
,.    protocol(protocol)
);



sync_fifo_w12_d32_fifo rdy_fifo(  
    .rst(~rst_n),
    .wr_en(rdyfifo_i_v),
    .din(rdyfifo_i),
    .rd_en(rdy_fifo_rd),
    .dout(rdy_fifo_o),
    .wr_clk(clk),
    .rd_clk(clk_comp),
    .full(),
    .empty()
);
reg     [519:0] data_in_reg;
reg     tcp_flag;
reg     sec_flag;

wire [127:0]   feature;


always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        data_in_reg        <= 520'b0;
        tcp_flag        <= 1'b0;
        mem_data_o        <= 128'b0;
        wr2fea_mem      <=1'b0;
        sec_flag        <=1'b0;
    end
    else begin
        if(pkt_in_v && (pkt_in[519:518]==2'b10) && (pkt_in[327:320]==8'h06))begin
            mem_data_o        <= 256'b0;
            wr2fea_mem      <=1'b0;
            data_in_reg        <= pkt_in;
            tcp_flag        <= 1'b1;
            sec_flag        <=1'b1;
        end 
        else if(sec_flag)begin
            if(tcp_flag)begin
                // mem_data_o        <= {feature,data_in_reg[79:0],pkt_in[511:464]};
                mem_data_o        <= feature;
                tcp_flag        <= 1'b0;
            end 
            else begin
                mem_data_o        <= data_in_reg[519:392];
                // mem_data_o        <= {feature,data_in_reg[175:48]};
            end
            wr2fea_mem          <=1'b1;
            addr2fea_mem        <=   crc;
            sec_flag            <=1'b0;
        end 
        else if(pkt_in_v && (pkt_in[519]==1'b1) && (pkt_in[327:320]==8'h11))begin
            data_in_reg        <= pkt_in;
            sec_flag        <=1'b1;
        end 
        else begin
            mem_data_o        <= 256'b0;
            wr2fea_mem      <=1'b0;
            addr2fea_mem       <=   12'b0;
            sec_flag        <=1'b0;
            data_in_reg        <= 520'b0;    
        end
    end
end    

reg[11:0]addr2fea_mem_r1,addr2fea_mem_r2,addr2fea_mem_r3;
reg[127:0]mem_data_o_r1,mem_data_o_r2,mem_data_o_r3;
reg     wr2fea_mem_r1,wr2fea_mem_r2,wr2fea_mem_r3;

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        addr2fea_mem_r1        <= 'b0;
        addr2fea_mem_r2        <= 'b0;
        addr2fea_mem_fm        <= 'b0;
        mem_data_o_r1        <= 'b0;
        mem_data_o_r2        <= 'b0;
        mem_data_o_fm        <= 'b0;
        wr2fea_mem_r1        <= 'b0;
        wr2fea_mem_r2        <= 'b0;
        wr2fea_mem_fm        <= 'b0;
    end
    else begin
   
        addr2fea_mem_r1        <= addr2fea_mem;
        addr2fea_mem_r2        <= addr2fea_mem_r1;
        addr2fea_mem_fm        <= no_wr ? 12'b0 :addr2fea_mem_r2;
        mem_data_o_r1        <= mem_data_o;
        mem_data_o_r2        <= mem_data_o_r1;
        mem_data_o_fm        <= no_wr ? 256'b0 :mem_data_o_r2;
        wr2fea_mem_r1        <= wr2fea_mem;
        wr2fea_mem_r2        <= wr2fea_mem_r1;
        wr2fea_mem_fm        <= no_wr ? 1'b0 :wr2fea_mem_r2;
   
    end
end

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        addr2ai        <= 12'b0;
    end
    else begin
    if(rdy_fifo_rd)
        addr2ai        <= rdy_fifo_o;
    end
end

(* DONT_TOUCH = "yes" *) sync_fifo_w164_d32_dfifo inflight_fifo(  
    .rst(~rst_n),
    .wr_en(inflightfifo_i_v),
    .din(inflightfifo_i),
    .rd_en(flight_fifo_rd),
    .dout(inflightfifo_o),
    .rd_clk(clk_comp),
    .wr_clk(clk),
    .full(),
    .empty()
);


assign  feature =   {out_reg[0],out_reg[1],out_reg[2],out_reg[3],out_reg[4],out_reg[5],out_reg[6],out_reg[7],out_reg[8],out_reg[9],out_reg[10],out_reg[11],out_reg[12],out_reg[13],out_reg[14],out_reg[15]};

(* DONT_TOUCH = "yes" *) alu_clu    inst0(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[0])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd0) ,.no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst1(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[1])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd1) ,.no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst2(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[2])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd2) ,.no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst3(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[3])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd3) ,.no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst4(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[4])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd4) ,.no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst5(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[5])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd5) ,.no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst6(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[6])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd6) ,.no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst7(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[7])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd7) ,.no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst8(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[8])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd8) ,.no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst9(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[9])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd9) ,.no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst10(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[10])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd10),    .no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst11(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[11])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd11),    .no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst12(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[12])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd12),    .no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst13(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[13])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd13),    .no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst14(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[14])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd14),    .no_wr(no_wr)    );
(* DONT_TOUCH = "yes" *) alu_clu    inst15(.clk(clk)     ,    .rst_n(rst_n)     ,    .inst(inst)     ,    .meta(meta) ,        .hist(hist)         ,    .    pkt_in_v(data_in_valid_head) ,        .out(out_reg[15])         ,            .n_pkt(N_pkt_thrh)     ,    .num(4'd15),    .no_wr(no_wr)    );

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        N_pkt_thrh        <= 5'b0;
       use_payload      <= 1'b1;
       dir_settings     <= 1'b0;
       inst      <= 192'b0;
    end
    else begin
    if(ctrl_info_i_v)
        case(ctrl_info_addr_i)
            32'h0:begin N_pkt_thrh        <= ctrl_info_i[4:0]; use_payload      <= ctrl_info_i[8]; dir_settings     <= ctrl_info_i[16];end
            32'h1:inst[31:0]     <= ctrl_info_i;
            32'h2:inst[63:32]     <= ctrl_info_i;
            32'h3:inst[95:64]     <= ctrl_info_i; 
            32'h4:inst[127:96]     <= ctrl_info_i;
            32'h5:inst[159:128]     <= ctrl_info_i;
            32'h6:inst[191:160]     <= ctrl_info_i;
            default:begin N_pkt_thrh        <= 5'b0; use_payload      <= 1'b1; dir_settings     <=  1'b0;end
        endcase
    end
end    

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        hist        <= 128'b0;
    end
    else begin
    if(mem_data_i_v)
        hist        <= mem_data_i;
    end
end    

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        cur_time        <= 16'b0;
    end
    else begin
        cur_time        <= cur_time+16'b1;
    end
end    



always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
            clear_crc            <= 12'b0;
            clear                <= 1'b0;
            clear_hash            <=    173'b0;
    end
    else begin
        if(flight_fifo_rd)
        begin
            clear_crc            <= inflightfifo_o[163:152];
            clear                <= 1'b1;
            clear_hash            <=    173'b0;
        end
    end
end    

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
            tuple2rv     =     104'b0;    //wr data to sram 

            mac2rv         = 48'b0;    //wr data to sram 
    end
    else begin
        if(flight_fifo_rd)
        begin
            tuple2rv     =     inflightfifo_o[151:48];    //wr data to sram 

            mac2rv         = inflightfifo_o[47:0];    //wr data to sram 
        end
    
    end    
end

always @(posedge clk or negedge rst_n)begin
    if(!rst_n)begin
        current_state                    <=    IDLE_S;
        pkt_wr_ram        <=    1'b0;
        no_wr            <=    1'b0;
        pkt_ram_in        <=    173'b0;
        ini_reg         <=4096'b0;
        N_pkt            <='b0;    
    end
    else begin
        case(current_state)
            //wait compute command                
            IDLE_S:begin
                 no_wr            <=    1'b0;
                if(pkt_in_v)    begin    
                    current_state    <=    wait_read_S;    
                    pkt_wr_ram        <=    1'b0;
                end        
                else begin
                    current_state    <=    IDLE_S;    
                end    
                
            
            end

            wait_read_S:begin
                current_state    <=    check_s;
                
            end
            check_s:begin
                if((ini_reg[crc]==1'b0)||(pkt_ram[4:0]==5'b0))    begin    
                    pkt_wr_ram        <=    1'b1;
                    pkt_ram_in        <=    {tuple,mac,cur_pkt_arvt,5'b1};
                    ini_reg [crc]  <=1'b1;
                    if(N_pkt_thrh==5'b1)begin
                        current_state    <=    finish_s;
                
                    end else 
                    begin
                        current_state    <= IDLE_S;

                    end
                end        
                else begin
                    if(N_pkt_thrh==pkt_ram[4:0])begin
                        current_state    <=    finish_s;
                        no_wr            <=    1'b1;

                    end else 
                    if(N_pkt_thrh==(pkt_ram[4:0]+5'b1))begin
                        current_state    <= finish_s;
                        pkt_wr_ram        <=    1'b1;
                        pkt_ram_in        <=    {tuple,mac,cur_pkt_arvt,N_pkt_thrh};
                    end    
                    else begin
                       pkt_wr_ram        <=    1'b1;
                        pkt_ram_in        <=    {tuple,mac,cur_pkt_arvt,pkt_ram[4:0]+5'b1};
                        current_state    <= IDLE_S;
                    end
                end
                
            end
            finish_s:begin
                current_state    <=    IDLE_S;
                no_wr            <=    1'b0;                
                rdyfifo_i        <=    crc;
                rdyfifo_i_v        <=    1'b1;
                inflightfifo_i        <=    {crc,tuple,mac};
                inflightfifo_i_v        <=    1'b1;    
                N_pkt            <=N_pkt_thrh;    
                        
            end
            
        endcase
        
    end
end

                                                                       

endmodule
