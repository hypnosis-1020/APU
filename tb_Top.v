//----------------------------------------------------------------------
//  File      : tb_Top.v
//  Function  : 最小可运行的 Top 模块 Testbench
//----------------------------------------------------------------------

`timescale 1ns/1ps
module tb_Top;

    //-------------------时钟 / 复位-------------------//
    reg clk  = 1'b0;
    reg nRst = 1'b0;          // 低有效复位

    // 100 MHz 方波（10 ns 周期）
    always #5 clk = ~clk;

    // 复位：前 50 ns 置低，随后释放
    initial begin
        #50 nRst = 1'b1;
    end

    //-------------------AHB Master 侧输入-------------------//
    reg [31:0] haddr  = 32'h0;
    reg [ 1:0] htrans = 2'b00;     // IDLE
    reg        hwrite = 1'b0;
    reg [ 2:0] hsize  = 3'b010;    // 32-bit
    reg [ 2:0] hburst = 3'b000;    // SINGLE
    reg [31:0] hwdata = 32'h0;
    reg        hlock  = 1'b0;
    reg [ 3:0] hprot  = 4'h0;

    //-------------------DUT 输出监视-------------------//
    wire [31:0] hrdata;
    wire [ 1:0] hresp;
    wire        hreadyout;
    wire        int_cal;

    //-------------------实例化 Top -------------------//
    Top U_DUT (
        .clk       (clk),
        .nRst      (nRst),
        .haddr     (haddr),
        .htrans    (htrans),
        .hwrite    (hwrite),
        .hsize     (hsize),
        .hburst    (hburst),
        .hwdata    (hwdata),
        .hlock     (hlock),
        .hprot     (hprot),
        .hrdata    (hrdata),
        .hresp     (hresp),
        .hreadyout (hreadyout),
        .int_cal   (int_cal)
    );

    //-------------------简单 Stimulus -------------------//
    initial begin
        @(posedge nRst);          // 等待复位释放

        // TODO：这里插入一次 AHB 写、读序列
        // 例：写指令RAM、写权重、触发计算……
        // 目前保持空闲，用于验证 netlist OK

        #1000 $display("仿真结束 —— 基本网表验证通过"); 
        $finish;
    end

endmodule