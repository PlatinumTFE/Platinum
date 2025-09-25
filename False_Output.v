module False_Output (
    input                 clk,
    input                 rst_n,      // 低电平复�??
    input        [127:0]  data_in,
    output reg          result,
    output reg          valid       // 输出有效标志
);

// 每段16位，�??8�??
localparam WIDTH = 16;
localparam STAGES = 8;

// 中间结果寄存器：每级保存�??�??16位段的按位与结果
reg [STAGES-1:0] and_results;

// 流水线级控制信号（有效标志）
reg [STAGES:0] valid_pipe;

genvar i;
generate
for (i = 1; i < STAGES; i=i+1) begin: valid_gen
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            valid_pipe <= 'd0;
        end 
        else begin
            valid_pipe[0] <= 1'b1;  // 每周期都有新输入
            valid_pipe[i] <= valid_pipe[i-1];
        end
    end
end
endgenerate


// 8级流水线：每级计算一�??16位段的按位与

generate
    for (i = 0; i < STAGES; i = i + 1) begin : gen_and_stages
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n) begin
                and_results[i] <= 1'b1;  // 复位时设�??1（与操作单位元）
            end else if (valid_pipe[i]) begin
                // 计算第i�??16位的按位�??
                and_results[i] <= &data_in[(i+1)*WIDTH - 1 : i*WIDTH];
            end
        end
    end
endgenerate

// �??终结果：�??8个段的结果进行与操作
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        result <= 1'b0;
        valid  <= 1'b0;
    end else if (valid_pipe[STAGES]) begin
        result <= &and_results;  // �??有段结果都为1，整体才�??1
        valid  <= 1'b1;
    end else begin
        valid <= 1'b0;
    end
end

endmodule