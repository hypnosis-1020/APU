//////////////////////////////////////////////////////////////////////////////
// Copyright 2024 YDXS. All rights reserved.                                //
//                                                                          //
//                       __   _________   __ _____                          //
//                       \ \ / /  _  \ \ / //  ___|                         //
//                        \ V /| | | |\ V / \ `--.                          //
//                         \ / | | | |/   \  `--. \                         //
//                         | | | |/ // /^\ \/\__/ /                         //
//                         \_/ |___/ \/   \/\____/                          //
//                                                                          //
//////////////////////////////////////////////////////////////////////////////
// Project    : APU
// Module     : FeatureProcessor.sv
// Author     : YWT
// Email      : 
// Description: This module is used to analyze the window size and generate
//              the intermediate signals oStep and oNoPadding based on the
//              window size. 
// Modification History:
//    Date    |    Author   |   Version   |   Change Description
//============================================================================
// 2024-4-10  |     YWT     |     0.1     |   Original Version
// 2024-4-17  |     YWT     |     0.2     |   Fix some bugs and add comments
//////////////////////////////////////////////////////////////////////////////

module FeatureProcessor #(
    parameter P_FEATURE_MEMORY_SIZE = 65536,
    parameter P_BINDWIDTH = 64
) (
    input clk,
    input nRst,

    // FeatureCtrl Inputs
    input [$clog2(P_FEATURE_MEMORY_SIZE/P_BINDWIDTH)-1:0] iReadCenterAddr,//12，卷积中心像素地址，该地址只能是iDepth的倍数
    input [                                          1:0] iKernelSize,//1/3，卷积核尺寸
    input [                                          5:0] inHW,//最大64*64，输入特征图的高/宽尺寸
    input [                                          3:0] iDepth,//通道深度切片数，true depth = 64 * iDepth

    // FeatureFetchSRAM Inputs
    input                                                 nWe,//写入SRAM 使能，低有效
    input [$clog2(P_FEATURE_MEMORY_SIZE/P_BINDWIDTH)-1:0] iWriteAddr,
    input [                              P_BINDWIDTH-1:0] iWriteData,
    input                                                 nCe,//模块使能，低有效，触发后，按周期输出本轮计算滑窗对应的输入数据

    // Outputs
    output [P_BINDWIDTH-1:0] oFeatureData//该轮读出的待计算数据，传给inbuf
);
    reg [$clog2(P_FEATURE_MEMORY_SIZE/P_BINDWIDTH)-1:0] readAddr;//12，卷积操作所需数据地址
    reg [                                         31:0] countConvCycles;//卷积操作计数器
    reg [                                         31:0] countDepthCycles;//数据深度计数器


    always @(posedge clk or negedge nRst) begin
        if (!nRst) begin
            countDepthCycles <= 0;
        end else begin
            if (!nCe) begin
                if (countDepthCycles == iDepth - 1) begin
                    countDepthCycles <= 0;
                end else begin
                    countDepthCycles <= countDepthCycles + 1;
                end
            end else begin
                countDepthCycles <= 0;
            end
        end
    end

    always @(posedge clk or negedge nRst) begin
        if (!nRst) begin
            countConvCycles <= 0;
        end else begin
            if (!nCe) begin
                if (countDepthCycles == iDepth - 1) begin
                    if (countConvCycles == 8) begin
                        countConvCycles <= 0;
                    end else begin
                        countConvCycles <= countConvCycles + 1;
                    end
                end else begin
                    countConvCycles <= countConvCycles;
                end
            end else begin
                countConvCycles <= 0;
            end
        end
    end

    always @(*) begin
        if (iKernelSize == 3) begin
            case (countConvCycles)
                0: readAddr = iReadCenterAddr + countDepthCycles - inHW * iDepth - iDepth;
                1: readAddr = iReadCenterAddr + countDepthCycles - inHW * iDepth;
                2: readAddr = iReadCenterAddr + countDepthCycles - inHW * iDepth + iDepth;
                3: readAddr = iReadCenterAddr + countDepthCycles - iDepth;
                4: readAddr = iReadCenterAddr + countDepthCycles;
                5: readAddr = iReadCenterAddr + countDepthCycles + iDepth;
                6: readAddr = iReadCenterAddr + countDepthCycles + inHW * iDepth - iDepth;
                7: readAddr = iReadCenterAddr + countDepthCycles + inHW * iDepth;
                8: readAddr = iReadCenterAddr + countDepthCycles + inHW * iDepth + iDepth;
                default: readAddr = 0;
            endcase
        end else begin
            readAddr = iReadCenterAddr + countDepthCycles;
        end
    end

    reg zeroMask;  // 0 for pass, 1 for zero
    always @(posedge clk or negedge nRst) begin
        if (!nRst) begin
            zeroMask <= 0;
        end else begin
            if (iReadCenterAddr > 0 && iReadCenterAddr < (inHW - 1) * iDepth) begin//顶边非角
                case (countConvCycles)
                    0: zeroMask <= 1;
                    1: zeroMask <= 1;
                    2: zeroMask <= 1;
                    3: zeroMask <= 0;
                    4: zeroMask <= 0;
                    5: zeroMask <= 0;
                    6: zeroMask <= 0;
                    7: zeroMask <= 0;
                    8: zeroMask <= 0;
                    default: zeroMask <= 0;
                endcase
            end else if (iReadCenterAddr > (inHW - 1) * inHW * iDepth && iReadCenterAddr < (inHW * inHW - 1) * iDepth) begin//底边非角
                case (countConvCycles)
                    0: zeroMask <= 0;
                    1: zeroMask <= 0;
                    2: zeroMask <= 0;
                    3: zeroMask <= 0;
                    4: zeroMask <= 0;
                    5: zeroMask <= 0;
                    6: zeroMask <= 1;
                    7: zeroMask <= 1;
                    8: zeroMask <= 1;
                    default: zeroMask <= 0;
                endcase
            end else if (((iReadCenterAddr & (inHW * iDepth - 1))) == 0 && iReadCenterAddr > 0 && iReadCenterAddr < (inHW - 1) * inHW * iDepth) begin//左边非角
                case (countConvCycles)
                    0: zeroMask <= 1;
                    1: zeroMask <= 0;
                    2: zeroMask <= 0;
                    3: zeroMask <= 1;
                    4: zeroMask <= 0;
                    5: zeroMask <= 0;
                    6: zeroMask <= 1;
                    7: zeroMask <= 0;
                    8: zeroMask <= 0;
                    default: zeroMask <= 0;
                endcase
            end else if (((iReadCenterAddr & (inHW * iDepth - 1))) == (inHW - 1) * iDepth && iReadCenterAddr > (inHW - 1) * iDepth && iReadCenterAddr < (inHW * inHW - 1) * iDepth) begin//右边非角
                case (countConvCycles)
                    0: zeroMask <= 0;
                    1: zeroMask <= 0;
                    2: zeroMask <= 1;
                    3: zeroMask <= 0;
                    4: zeroMask <= 0;
                    5: zeroMask <= 1;
                    6: zeroMask <= 0;
                    7: zeroMask <= 0;
                    8: zeroMask <= 1;
                    default: zeroMask <= 0;
                endcase
            end else if (iReadCenterAddr == 0) begin//左上角
                case (countConvCycles)
                    0: zeroMask <= 1;
                    1: zeroMask <= 1;
                    2: zeroMask <= 1;
                    3: zeroMask <= 1;
                    4: zeroMask <= 0;
                    5: zeroMask <= 0;
                    6: zeroMask <= 1;
                    7: zeroMask <= 0;
                    8: zeroMask <= 0;
                    default: zeroMask <= 0;
                endcase
            end else if (iReadCenterAddr == (inHW - 1) * iDepth) begin//右上角
                case (countConvCycles)
                    0: zeroMask <= 1;
                    1: zeroMask <= 1;
                    2: zeroMask <= 1;
                    3: zeroMask <= 0;
                    4: zeroMask <= 0;
                    5: zeroMask <= 1;
                    6: zeroMask <= 0;
                    7: zeroMask <= 0;
                    8: zeroMask <= 1;
                    default: zeroMask <= 0;
                endcase
            end else if (iReadCenterAddr == (inHW - 1) * inHW * iDepth) begin//左下角
                case (countConvCycles)
                    0: zeroMask <= 1;
                    1: zeroMask <= 0;
                    2: zeroMask <= 0;
                    3: zeroMask <= 1;
                    4: zeroMask <= 0;
                    5: zeroMask <= 0;
                    6: zeroMask <= 1;
                    7: zeroMask <= 1;
                    8: zeroMask <= 1;
                    default: zeroMask <= 0;
                endcase
            end else if (iReadCenterAddr == (inHW * inHW - 1) * iDepth) begin//右下角
                case (countConvCycles)
                    0: zeroMask <= 0;
                    1: zeroMask <= 0;
                    2: zeroMask <= 1;
                    3: zeroMask <= 0;
                    4: zeroMask <= 0;
                    5: zeroMask <= 1;
                    6: zeroMask <= 1;
                    7: zeroMask <= 1;
                    8: zeroMask <= 1;
                    default: zeroMask <= 0;
                endcase
            end else begin
                zeroMask <= 0;
            end
        end
    end

    wire [P_BINDWIDTH-1:0] oFeatureData_temp;

    reg  [            1:0] rKernelSize;//卷积核尺寸寄存器，用于时钟同步，防止亚稳态
    always @(posedge clk or negedge nRst) begin
        if (!nRst) begin
            rKernelSize <= 0;
        end else begin
            if (iKernelSize != rKernelSize) begin
                rKernelSize <= iKernelSize;
            end
        end
    end

    assign oFeatureData = (rKernelSize == 1) ? oFeatureData_temp : zeroMask ? '0 : oFeatureData_temp;
    
    ram_2p_1024x64_reg #(
        .BITS (P_BINDWIDTH),
        .WORDS(P_FEATURE_MEMORY_SIZE / P_BINDWIDTH)
    ) U_s40rf_2p_1024x64 (
        //Port A for read
        .CLKA(clk),
        .CENA(nCe),
        .AA  (readAddr),
        //Port B for write
        .CLKB(clk),
        .CENB(nWe),
        .WENB(64'b0),
        .AB  (iWriteAddr),
        .DB  (iWriteData),

        .QA(oFeatureData_temp)
    );
endmodule
