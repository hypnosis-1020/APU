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
// Module     : WorkSheet.sv
// Author     : BTS
// Email      : baitianshuo@buaa.edu.cn
// Description: Storing instructions in regfile and sending them to Ctrl to launch computing.
// Modification History:
//    Date    |    Author   |   Version   |   Change Description
//============================================================================
// 2024-4-10  |     BTS     |     0.1     |   Original Version
//////////////////////////////////////////////////////////////////////////////
module WorkSheet #(
    parameter P_INSTRUCTION_NUM = 16
) (
    input clk,
    input nRst,

    //From AHB slave
    input                                 nWe,
    input [$clog2(P_INSTRUCTION_NUM)-1:0] iWriteAddr,
    input [                         31:0] iWriteData,
    input [$clog2(P_INSTRUCTION_NUM)-1:0] iReadAddr,
    input                                 iAPUReady,
    //From Ctrl
    input                                 iComputeDone,

    //For AHB slave
    output reg        oWorkSheetDone,
    output  [31:0] oWorkSheetData,
    //For Ctrl
    output reg        oCtrlnCe,
    output reg [31:0] oInstruction
);
  reg [                         31:0] r_Instruction       [0:(P_INSTRUCTION_NUM-1)];
  reg [$clog2(P_INSTRUCTION_NUM)-1:0] currentInstrAddress;
  reg [$clog2(P_INSTRUCTION_NUM)-1:0] totalInstrCount;

  // add a register to delay for ahb 0-wait
  reg [31:0] oWorkSheetDatar;
  always@(posedge clk or negedge nRst) begin
    if(!nRst) begin
      oWorkSheetDatar <= 0;
    end else begin
      oWorkSheetDatar <= r_Instruction[iReadAddr];
    end
  end
  assign oWorkSheetData = oWorkSheetDatar;

  integer i;
  always @(posedge clk or negedge nRst) begin
    if (!nRst) begin
      for (i = 0; i < P_INSTRUCTION_NUM; i = i + 1) begin
        r_Instruction[i] <= 0;
      end
      totalInstrCount <= 0;
    end else begin
      if (nWe == 0) begin
        r_Instruction[iWriteAddr] <= iWriteData;
        totalInstrCount           <= totalInstrCount + 1;
      end else begin
        if ((currentInstrAddress == (totalInstrCount - 1)) && iComputeDone) begin
          totalInstrCount <= 0;
                  end
      end
    end
  end
  reg IDEL;  //0 for computing, 1 for idle
  always @(posedge clk or negedge nRst) begin
    if (!nRst) begin
      oWorkSheetDone      <= 0;
      oCtrlnCe            <= 1;
      oInstruction        <= 0;
      currentInstrAddress <= 0;
      IDEL                <= 1;
    end else if (IDEL == 1) begin  //waiting for iAPUReady
      if (iAPUReady) begin  // APU is ready to accept new instruction.
        oInstruction        <= r_Instruction[currentInstrAddress];
        currentInstrAddress <= 0;
        oCtrlnCe            <= 0;
        IDEL                <= 0;
      end
      oWorkSheetDone <= 0;
    end else begin
      if ((currentInstrAddress == (totalInstrCount - 1)) && iComputeDone) begin  // All instructions are sent to Ctrl and launched.
        oWorkSheetDone      <= 1;
        oCtrlnCe            <= 1;
        oInstruction        <= 0;
        currentInstrAddress <= 0;
        IDEL                <= 1;
      end else if (iComputeDone) begin  // APU is ready to accept new instruction.
        oWorkSheetDone      <= 0;
        oInstruction        <= r_Instruction[currentInstrAddress+1];
        currentInstrAddress <= currentInstrAddress + 1;
        oCtrlnCe            <= 0;
        IDEL                <= 0;
      end else begin  // APU is not ready to accept new instruction.
        oWorkSheetDone      <= 0;
        oInstruction        <= oInstruction;
        currentInstrAddress <= currentInstrAddress;
        oCtrlnCe            <= 0;
        IDEL                <= 0;
      end
    end
  end
endmodule
