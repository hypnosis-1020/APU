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
    input  [  P_INNUM_MUL - 1:0]                          actData,
    input  [                1:0]                          accInst,
    // output
    output [P_BITWIDTH_WE - 1:0]                          oWeightData,
    output [      P_GROUP * P_OUTBITWIDTH_ACC : 0] outData
);
  wire [P_GROUP * P_BITWIDTH_WE - 1:0] oWeightDataGroup;
  assign oWeightData = oWeightDataGroup[(weightWriteSelect+1) * P_BITWIDTH_WE -1 -: P_BITWIDTH_WE];
  // -------------------------------------------------------------------------
  // 以下内容为手动展开的 ComputeCore 实例（共 64 组），替代原先的 generate 块。
  // -------------------------------------------------------------------------
  // Instance 0
  ComputeCore U_ComputeCore_0 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 0)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(0+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(0+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 1
  ComputeCore U_ComputeCore_1 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 1)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(1+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(1+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 2
  ComputeCore U_ComputeCore_2 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 2)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(2+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(2+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 3
  ComputeCore U_ComputeCore_3 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 3)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(3+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(3+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 4
  ComputeCore U_ComputeCore_4 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 4)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(4+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(4+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 5
  ComputeCore U_ComputeCore_5 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 5)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(5+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(5+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 6
  ComputeCore U_ComputeCore_6 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 6)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(6+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(6+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 7
  ComputeCore U_ComputeCore_7 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 7)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(7+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(7+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 8
  ComputeCore U_ComputeCore_8 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 8)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(8+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(8+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 9
  ComputeCore U_ComputeCore_9 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 9)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(9+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(9+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 10
  ComputeCore U_ComputeCore_10 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 10)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(10+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(10+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 11
  ComputeCore U_ComputeCore_11 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 11)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(11+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(11+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 12
  ComputeCore U_ComputeCore_12 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 12)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(12+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(12+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 13
  ComputeCore U_ComputeCore_13 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 13)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(13+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(13+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 14
  ComputeCore U_ComputeCore_14 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 14)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(14+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(14+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 15
  ComputeCore U_ComputeCore_15 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 15)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(15+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(15+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 16
  ComputeCore U_ComputeCore_16 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 16)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(16+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(16+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 17
  ComputeCore U_ComputeCore_17 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 17)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(17+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(17+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 18
  ComputeCore U_ComputeCore_18 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 18)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(18+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(18+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 19
  ComputeCore U_ComputeCore_19 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 19)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(19+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(19+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 20
  ComputeCore U_ComputeCore_20 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 20)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(20+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(20+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 21
  ComputeCore U_ComputeCore_21 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 21)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(21+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(21+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 22
  ComputeCore U_ComputeCore_22 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 22)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(22+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(22+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 23
  ComputeCore U_ComputeCore_23 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 23)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(23+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(23+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 24
  ComputeCore U_ComputeCore_24 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 24)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(24+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(24+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 25
  ComputeCore U_ComputeCore_25 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 25)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(25+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(25+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 26
  ComputeCore U_ComputeCore_26 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 26)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(26+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(26+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 27
  ComputeCore U_ComputeCore_27 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 27)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(27+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(27+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 28
  ComputeCore U_ComputeCore_28 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 28)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(28+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(28+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 29
  ComputeCore U_ComputeCore_29 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 29)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(29+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(29+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 30
  ComputeCore U_ComputeCore_30 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 30)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(30+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(30+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 31
  ComputeCore U_ComputeCore_31 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 31)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(31+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(31+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 32
  ComputeCore U_ComputeCore_32 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 32)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(32+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(32+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 33
  ComputeCore U_ComputeCore_33 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 33)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(33+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(33+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 34
  ComputeCore U_ComputeCore_34 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 34)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(34+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(34+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 35
  ComputeCore U_ComputeCore_35 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 35)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(35+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(35+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 36
  ComputeCore U_ComputeCore_36 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 36)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(36+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(36+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 37
  ComputeCore U_ComputeCore_37 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 37)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(37+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(37+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 38
  ComputeCore U_ComputeCore_38 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 38)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(38+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(38+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 39
  ComputeCore U_ComputeCore_39 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 39)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(39+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(39+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 40
  ComputeCore U_ComputeCore_40 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 40)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(40+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(40+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 41
  ComputeCore U_ComputeCore_41 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 41)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(41+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(41+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 42
  ComputeCore U_ComputeCore_42 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 42)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(42+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(42+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 43
  ComputeCore U_ComputeCore_43 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 43)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(43+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(43+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 44
  ComputeCore U_ComputeCore_44 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 44)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(44+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(44+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 45
  ComputeCore U_ComputeCore_45 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 45)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(45+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(45+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 46
  ComputeCore U_ComputeCore_46 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 46)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(46+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(46+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 47
  ComputeCore U_ComputeCore_47 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 47)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(47+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(47+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 48
  ComputeCore U_ComputeCore_48 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 48)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(48+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(48+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 49
  ComputeCore U_ComputeCore_49 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 49)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(49+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(49+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 50
  ComputeCore U_ComputeCore_50 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 50)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(50+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(50+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 51
  ComputeCore U_ComputeCore_51 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 51)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(51+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(51+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 52
  ComputeCore U_ComputeCore_52 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 52)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(52+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(52+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 53
  ComputeCore U_ComputeCore_53 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 53)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(53+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(53+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 54
  ComputeCore U_ComputeCore_54 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 54)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(54+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(54+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 55
  ComputeCore U_ComputeCore_55 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 55)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(55+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(55+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 56
  ComputeCore U_ComputeCore_56 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 56)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(56+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(56+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 57
  ComputeCore U_ComputeCore_57 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 57)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(57+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(57+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 58
  ComputeCore U_ComputeCore_58 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 58)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(58+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(58+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 59
  ComputeCore U_ComputeCore_59 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 59)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(59+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(59+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 60
  ComputeCore U_ComputeCore_60 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 60)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(60+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(60+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 61
  ComputeCore U_ComputeCore_61 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 61)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(61+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(61+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 62
  ComputeCore U_ComputeCore_62 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 62)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(62+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(62+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // Instance 63
  ComputeCore U_ComputeCore_63 (
      .clk            (clk),
      .nRst           (nRst),
      .weightData     (weightData),
      .weightReadAddr (weightReadAddr),
      .weightWriteAddr(weightWriteAddr),
      .nWeightCe      (nWeightCe),
      .nWeightWe      (nWeightWe | (weightWriteSelect != 63)),
      .enableBuf      (enableBuf),
      .actData        (actData),
      .accInst        (accInst),
      .oWeightData    (oWeightDataGroup[(63+1) * P_BITWIDTH_WE-1 -: P_BITWIDTH_WE]),
      .outData        (outData[(63+1) * P_OUTBITWIDTH_ACC-1 -: P_OUTBITWIDTH_ACC])
  );
  // -------------------------------------------------------------------------
  // 手动展开结束
  // -------------------------------------------------------------------------
endmodule
