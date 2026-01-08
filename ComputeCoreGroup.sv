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
// Module     : ComputeCoreGroup.sv
// Author     : YWT
// Email      : 
// Description: Group ComputeCore for 64 bank.
// Modification History:
//    Date    |    Author   |   Version   |   Change Description
//============================================================================
// 2024-4-10  |     YWT     |     0.1     |   Original Version
//////////////////////////////////////////////////////////////////////////////
module ComputeCoreGroup #(
    // GROUP RELATED
    parameter P_GROUP = 64,
    parameter P_GROUP_LOG2 = $clog2(P_GROUP),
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
    input                                                 clk,
    input                                                 nRst,
    // weight sram related
    input  [P_BITWIDTH_WE - 1:0]                          weightData,
    input  [P_ADDRWIDTH_WE- 1:0]                          weightReadAddr,
    input  [P_ADDRWIDTH_WE- 1:0]                          weightWriteAddr,
    input  [ P_GROUP_LOG2 - 1:0]                          weightWriteSelect,
    input                                                 nWeightCe,
    input                                                 nWeightWe,
    // weight buffer related
    input                                                 enableBuf,
    // compute related
    input  [  P_INNUM_MUL - 1:0][ P_INBITWIDTH_MUL - 1:0] actData,
    input  [                1:0]                          accInst,
    // output
    output [P_BITWIDTH_WE - 1:0]                          oWeightData,
    output [      P_GROUP - 1:0][P_OUTBITWIDTH_ACC - 1:0] outData
);
  wire [P_GROUP - 1:0][P_BITWIDTH_WE - 1:0] oWeightDataGroup;
  assign oWeightData = oWeightDataGroup[weightWriteSelect];
  genvar i;
  generate
    for (i = 0; i < P_GROUP; i = i + 1) begin : Group
      wire nWeightSelect;
      assign nWeightSelect = (weightWriteSelect != i);
      ComputeCore #(
          .P_WORDS_WE(P_WORDS_WE),
          .P_BITWIDTH_WE(P_BITWIDTH_WE),
          .P_ADDRWIDTH_WE(P_ADDRWIDTH_WE),
          .P_INNUM_MUL(P_INNUM_MUL),
          .P_INBITWIDTH_MUL(P_INBITWIDTH_MUL),
          .P_OUTBITWIDTH_MUL(P_OUTBITWIDTH_MUL),
          .P_INNUM_ADD(P_INNUM_ADD),
          .P_INBITWIDTH_ADD(P_INBITWIDTH_ADD),
          .P_STAGES_ADD(P_STAGES_ADD),
          .P_OUTBITWIDTH_ADD(P_OUTBITWIDTH_ADD),
          .P_INBITWIDTH_ACC(P_INBITWIDTH_ACC),
          .P_OUTBITWIDTH_ACC(P_OUTBITWIDTH_ACC)
      ) U_ComputeCore (
          .clk            (clk),
          .nRst           (nRst),
          .weightData     (weightData),
          .weightReadAddr (weightReadAddr),
          .weightWriteAddr(weightWriteAddr),
          .nWeightCe      (nWeightCe),
          .nWeightWe      (nWeightWe | nWeightSelect),
          .enableBuf      (enableBuf),
          .actData        (actData),
          .accInst        (accInst),
          .oWeightData    (oWeightDataGroup[i]),
          .outData        (outData[i])
      );
    end
  endgenerate
endmodule
