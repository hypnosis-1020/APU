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
// Module     : SIMD.sv
// Author     : GJC
// Email      : gujingcheng2018@buaa.edu.cn
// Description: SIMD module for APU or other BNN processors, support BatchNorm+Tanh+Binarize compute.
// Modification History:
//    Date    |    Author   |   Version   |   Change Description
//============================================================================
// 2024-4-11  | GJC YWT BTS |     0.1     |   Original Version
//////////////////////////////////////////////////////////////////////////////
module SIMD #(
    parameter P_CHANNELS = 64,
    parameter P_COMPAREWIDTH = 13,
    parameter P_TOTAL64BN = 32
) (
    input clk,
    input nRst,  //reset signal, active low
    input nWe,   //register write enable, 1 for write, 0 for read

    input [$clog2(P_TOTAL64BN)-1:0] iWriteAddr,  //address of the register to be written or read, stand for which BatchNorm layer it is in
    input [ $clog2(P_CHANNELS)-1:0] iChannel,    //channel number to be written, stand for the channel where the register data will writte to 
    input [     P_COMPAREWIDTH-1:0] iWriteData,  // the data writte to the register, Highest bit for sign, others for compare

    input [$clog2(P_TOTAL64BN)-1:0]                     iAddr,    //address of the register to be written or read, stand for which BatchNorm layer it is in
    input [         P_CHANNELS-1:0][P_COMPAREWIDTH-2:0] iAccData, //data from ACC module, input here for BatchNorm+Tanh+Binarize compute

    output [P_COMPAREWIDTH-1:0] oReadData,
    output [    P_CHANNELS-1:0] oSIMDData   //output data to OUT_SRAM module

);

  // Write SIMD 
  reg [P_COMPAREWIDTH-1:0] SIMD_Reg[P_TOTAL64BN-1:0][P_CHANNELS-1:0];
  integer i, j;
  always @(posedge clk or negedge nRst) begin
    if (!nRst) begin  //reset
      for (i = 0; i < P_TOTAL64BN; i = i + 1) begin
        for (j = 0; j < P_CHANNELS; j = j + 1) begin
          SIMD_Reg[i][j] <= 0;
        end
      end
    end else if (!nWe) begin
      SIMD_Reg[iWriteAddr][iChannel] <= iWriteData;  //writte data to register when nWe is 0, iAddr is the BN layer location of the register, iChannel is the channel number to be written
    end
  end

  //Read SIMD
  // add a register to delay for ahb 0-wait
  reg [P_COMPAREWIDTH-1:0] oReadDatar;
  assign oReadData = oReadDatar;

  always@(posedge clk or negedge nRst)begin
    if (!nRst) begin
      oReadDatar<=0;
    end else begin
      oReadDatar<=SIMD_Reg[iAddr][iChannel];
    end
  end

  // SIMD commputation part
  // realized in combinational logic, when given input data, it will compute instantly
  // for fomulation detail, please see the code document
  // ------------------------------------------------------------------
  // 去除 generate：使用组合过程 for 循环
  // ------------------------------------------------------------------
  integer ch;
  always_comb begin
    for (ch = 0; ch < P_CHANNELS; ch = ch + 1) begin
      logic weightSign;
      logic [P_COMPAREWIDTH-2:0] compare;
      logic SIMD_Temp;

      weightSign = SIMD_Reg[iAddr][ch][P_COMPAREWIDTH-1];
      compare    = SIMD_Reg[iAddr][ch][P_COMPAREWIDTH-2:0];
      SIMD_Temp  = (iAccData[ch] <= compare) ? 1'b0 : 1'b1;
      oSIMDData[ch] = weightSign ? SIMD_Temp : ~SIMD_Temp;
    end
  end
endmodule
