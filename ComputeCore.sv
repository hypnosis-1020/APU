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
// Module     : ComputeCore.sv
// Author     : YWT
// Email      : 
// Description: Sigle bank of Compute Core, fetch weight from weight SRAM and 
//              perform multiplication and accumulation with the InBuf data.
// Modification History:
//    Date    |    Author   |   Version   |   Change Description
//============================================================================
// 2024-4-10  |     YWT     |     0.1     |   Original Version
//////////////////////////////////////////////////////////////////////////////
module ComputeCore #(
    // WEIGHT RELATED
    parameter P_WORDS_WE = 256,
    parameter P_BITWIDTH_WE = 64,
    parameter P_ADDRWIDTH_WE = $clog2(P_WORDS_WE),
    // MULTIPLIER RELATED
    parameter P_INNUM_MUL = P_BITWIDTH_WE,
    parameter P_INBITWIDTH_MUL = 1,
    parameter P_OUTBITWIDTH_MUL = 1,
    // ADDERTREE RELADTED
    parameter P_INNUM_ADD = P_INNUM_MUL,
    parameter P_INBITWIDTH_ADD = P_OUTBITWIDTH_MUL,
    parameter P_STAGES_ADD = $clog2(P_INNUM_ADD),
    parameter P_OUTBITWIDTH_ADD = P_INBITWIDTH_ADD + P_STAGES_ADD,
    // ACCUMULATOR RELATED
    parameter P_INBITWIDTH_ACC = 7,
    parameter P_OUTBITWIDTH_ACC = 12
) (
    input                                                    clk,
    input                                                    nRst,
    // weight sram related
    input  [    P_BITWIDTH_WE - 1:0]                         weightData,
    input  [   P_ADDRWIDTH_WE - 1:0]                         weightReadAddr,
    input  [   P_ADDRWIDTH_WE - 1:0]                         weightWriteAddr,
    input                                                    nWeightCe,
    input                                                    nWeightWe,
    // weight buffer related
    input                                                    enableBuf,
    // compute related
    input  [      P_INNUM_MUL - 1:0][P_INBITWIDTH_MUL - 1:0] actData,
    input  [                    1:0]                         accInst,
    // output
    output [    P_BITWIDTH_WE - 1:0]                         oWeightData,
    output [P_OUTBITWIDTH_ACC - 1:0]                         outData
);

  WeightSRAM #(
      .P_WORDS(P_WORDS_WE),
      .P_BITWIDTH(P_BITWIDTH_WE),
      .P_ADDRWIDTH(P_ADDRWIDTH_WE)
  ) U_WeightSRAM (
      .clk   (clk),
      .iData (weightData),
      .iAddra(weightReadAddr),
      .iAddrb(weightWriteAddr),
      .nCe   (nWeightCe),
      .nWe   (nWeightWe),
      .oDataa(oWeightData)
  );

  wire [P_BITWIDTH_WE - 1:0] oWeightBuffer;
  WeightBuffer #(
      .P_INNUM(P_BITWIDTH_WE)
  ) u_WeightBuffer (
      .clk   (clk),
      .nRst  (nRst),
      .enable(enableBuf),
      .iData (oWeightData),
      .oData (oWeightBuffer)
  );


  wire [P_INNUM_MUL - 1:0][P_OUTBITWIDTH_MUL - 1:0] oMultiplyData;
  Multiplier #(
      .P_INNUM(P_INNUM_MUL),
      .P_INBITWIDTH(P_INBITWIDTH_MUL),
      .P_OUTBITWIDTH(P_OUTBITWIDTH_MUL)
  ) U_Multiplier (
      .iDataA(oWeightBuffer),
      .iDataB(actData),
      .oData (oMultiplyData)
  );

  wire [P_OUTBITWIDTH_ADD - 1:0] oAddData;
  AdderTree #(
      .P_INNUM(P_INNUM_ADD),
      .P_INBITWIDTH(P_INBITWIDTH_ADD)
  ) U_AdderTree (
      .iData(oMultiplyData),
      .oData(oAddData)
  );

  Accumulator #(
      .P_INBITWIDTH (P_INBITWIDTH_ACC),
      .P_OUTBITWIDTH(P_OUTBITWIDTH_ACC)
  ) U_Accumulator (
      .clk  (clk),
      .nRst (nRst),
      .inst (accInst),
      .iData(oAddData),
      .oData(outData)
  );



endmodule
