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
// Module     : Ctrl.sv
// Author     : BTS
// Email      : baitianshuo@buaa.edu.cn
// Description: Control module for APU, decoding Instruction From WorkSheet 
//              and generating control signal for all modules.
// Modification History:
//    Date    |    Author   |   Version   |   Change Description
//============================================================================
// 2024-10-31  |     BTS     |     0.2     |   Fix memory overlap problem
// 2024- 4-10  |     BTS     |     0.1     |   Original Version
//////////////////////////////////////////////////////////////////////////////

module Ctrl #(
    parameter P_BINDWIDTH = 64,
    parameter P_FEATURE_MEMORY_SIZE = 65536
) (
    input clk,
    input nRst,
    input nCe,

    //From Instruction Registerfile
    input [31:0] iInstruction,

    //For ActSRAM
    output     [$clog2(P_FEATURE_MEMORY_SIZE/P_BINDWIDTH)-1:0] oActReadCenterAddr,
    output                                                     oActReadEn,
    output     [                                          1:0] oActKernelSize,
    output     [                                          5:0] oActHW,
    output     [                                          3:0] oActlogInC,
    output reg [$clog2(P_FEATURE_MEMORY_SIZE/P_BINDWIDTH)-1:0] oActWriteAddr,       //need delay 3 cycle
    output reg                                                 oActWriteEn,         //need delay 3 cycle
    //For InputBuf
    output reg                                                 oInputBufNWe,
    output reg                                                 oInputBufSelect,     //need delay 1 cycle

    //For OutSRAM
    output     [$clog2(P_FEATURE_MEMORY_SIZE/P_BINDWIDTH)-1:0] oOutReadCenterAddr,
    output                                                     oOutReadEn,
    output     [                                          1:0] oOutKernelSize,
    output     [                                          5:0] oOutHW,
    output     [                                          3:0] oOutlogInC,
    output reg [$clog2(P_FEATURE_MEMORY_SIZE/P_BINDWIDTH)-1:0] oOutWriteAddr,       //need delay 3 cycle
    output reg                                                 oOutWriteEn,         //need delay 3 cycle
    //For SIMD
    output reg [                                          4:0] oBNAddr,
    //For ComputeCoreGroup
    output reg [                                          7:0] oWeightAddr,
    output reg                                                 oWeightReadEn,
    output reg [                                          1:0] oAccInstr,           // 00 for reset, 01 for assign value, 10 for accumulate, 11 for hold on value
    //For WorkSheet to fetch next Instruction
    output reg                                                 oComputeDone
);
  // for debug bn
  reg [4:0] oBNAddr1, oBNAddr2, oBNAddr3;

  reg oInputBufSelect1, oInputBufNWe1, oActWriteEn1, oOutWriteEn1;  //For delay 1 cycle
  reg  [$clog2(P_FEATURE_MEMORY_SIZE/P_BINDWIDTH)-1:0] oActWriteAddr1;  //For delay 3 cycle\
  reg  [$clog2(P_FEATURE_MEMORY_SIZE/P_BINDWIDTH)-1:0] oOutWriteAddr1;  //For delay 3 cycle
  reg  [                                          1:0] oAccInstr1;

  //----------DECODER----------//
  wire [                                          1:0] opcode;
  wire [                                          1:0] kernelSize;
  wire [                                          2:0] logInHW;  //log2(H)
  wire [5:0] inHW1, inHW2, outHW;  //input width/height of Conv1 and Conv2. Output are equal
  wire [3:0] logInC, logOutC;  //log2(C)
  wire [8:0] inC1, inC2, outC;  //input channel of Conv1 and Conv2. Output are equal
  wire [1:0] stride1, stride2;  //stride of Conv1 and Conv2
  wire [7:0] wAddr;  //base weight address of Conv1
  wire [4:0] bnAddr;  //base batchnorm parameter address
  assign {opcode, kernelSize, logInHW, logInC, logOutC, stride1, stride2, wAddr, bnAddr} = iInstruction;
  assign inHW1                                                                           = 1 << logInHW;
  assign inHW2                                                                           = (stride2 == 2'b01) ? inHW1 : ((stride2 == 2'b10) ? (inHW1 << 1) : 0);
  assign outHW                                                                           = (stride1 == 2'b01) ? inHW1 : ((stride1 == 2'b10) ? (inHW1 >> 1) : 0);
  assign inC1                                                                            = 1 << logInC;
  assign inC2                                                                            = (stride2 == 2'b01) ? inC1 : ((stride2 == 2'b10) ? (inC1 >> 1) : 0);
  assign outC                                                                            = 1 << logOutC;

  //----------Produce Control Signal----------//
  wire [10:0] totalRound;
  wire [ 2:0] timePerRound;
  wire [ 5:0] cyclePerTime;
  wire [ 5:0] cyclePerTimeConv1;
  wire [ 1:0] cyclePerTimeConv2;
  wire        residentFlag;
  wire [ 2:0] timePerRoundInC1 = (inC1 >> 6) - 1;
  wire [ 2:0] timePerRoundInC2 = (inC2 >> 6) - 1;
  // total computing round equal with the H*W of output
  assign totalRound        = outHW * outHW - 1;
  // each output pixel need repeat outC/64 time to complete the whole channel

  assign timePerRound      = (outC >> 6) - 1;
  // each time need compute 3*3*(inC1/64) cycles (+ (inC2/64), if compute resident Conv1 and Conv2)
  assign residentFlag      = (opcode == 4'b0001) ? 1 : 0;

  assign cyclePerTimeConv1 = (kernelSize * kernelSize * (inC1 >> 6)) - 1;
  assign cyclePerTimeConv2 = (inC2 >> 6) - 1;
  assign cyclePerTime      = (residentFlag == 1) ? (cyclePerTimeConv1 + cyclePerTimeConv2 + 1) : cyclePerTimeConv1;

  reg [10:0] round;
  reg [ 2:0] t;
  reg [ 5:0] cycle;
  reg [ 1:0] state;
  localparam IDLE = 2'b00, CONV = 2'b01;

  // for ping pong ram control
  reg pingpong;  //switch after each Conv opertaion
  reg [$clog2(P_FEATURE_MEMORY_SIZE/P_BINDWIDTH)-1:0] readCenterAddr, readResidentAddr;
  reg readEn, readResidentEn;
  reg [$clog2(P_FEATURE_MEMORY_SIZE/P_BINDWIDTH)-1:0] writeAddr1;
  reg                                                 writeEn1;
  assign oActReadCenterAddr = (pingpong == 0) ? readCenterAddr : (residentFlag) ? readResidentAddr : 0;  // pingpong == 0, read ActSRAM
  assign oActReadEn         = (pingpong == 0) ? readEn : (residentFlag) ? readResidentEn : 0;  // pinpong == 0, read ActSRAM, or pingpong == 1 && residentFlag, read ActSRAM
  assign oActKernelSize     = (!nCe) ? ((pingpong == 0) ? kernelSize : 1) : 0;
  assign oActHW             = (pingpong == 0) ? (inHW1) : (residentFlag) ? (inHW2) : 0;
  assign oActlogInC         = (pingpong == 0) ? logInC : (residentFlag) ? (logInC - 1) : 0;

  assign oOutReadCenterAddr = (pingpong == 1) ? readCenterAddr : (residentFlag) ? readResidentAddr : 0;  //pingpong == 1, read OutSRAM
  assign oOutReadEn         = (pingpong == 1) ? readEn : (residentFlag) ? readResidentEn : 0;  // pinpong == 1, read OutSRAM, or pingpong == 1 && residentFlag, read OutSRAM
  assign oOutKernelSize     = (!nCe) ? ((pingpong == 1) ? kernelSize : 1) : 0;
  assign oOutHW             = (pingpong == 1) ? (inHW1) : (residentFlag) ? (inHW2) : 0;
  assign oOutlogInC         = (pingpong == 1) ? logInC : (residentFlag) ? (logInC - 1) : 0;

  always @(posedge clk or negedge nRst) begin
    if (!nRst) begin
      readCenterAddr   <= 0;
      readResidentAddr <= 0;
      readEn           <= 0;
      readResidentEn   <= 0;
      oInputBufNWe1    <= 1;
      oInputBufSelect1 <= 0;
      oWeightAddr      <= 0;
      oWeightReadEn    <= 0;
      oBNAddr1          <= 0;
      oAccInstr1       <= 2'b00;

      writeAddr1       <= 0;
      writeEn1         <= 0;
      oComputeDone     <= 0;

      round            <= 0;
      t                <= 0;
      cycle            <= 0;
      state            <= IDLE;
      pingpong         <= 0;
      oBNAddr1        <= 0;
    end else begin
      case (state)
        IDLE: begin
          // Start Conv1
          if (!nCe && !oComputeDone) begin
            readCenterAddr   <= 0;
            readResidentAddr <= 0;
            readEn           <= 1;
            readResidentEn   <= 0;
            writeEn1         <= 0;

            oInputBufNWe1    <= 0;
            oInputBufSelect1 <= pingpong == 1;
            oWeightAddr      <= wAddr;
            oWeightReadEn    <= 1;
            oBNAddr1          <= bnAddr;
            oAccInstr1       <= 2'b01;
            oActWriteAddr1   <= 0;
            oActWriteEn1     <= 0;
            oOutWriteAddr1   <= 0;
            oOutWriteEn1     <= 0;
            oComputeDone     <= 0;

            round            <= 0;
            t                <= 0;
            cycle            <= 0;
            state            <= CONV;
          end else begin
            oComputeDone  <= 0;
            oInputBufNWe1 <= 1;
            oWeightReadEn <= 0;
            writeEn1      <= 0;
            state         <= IDLE;
          end
        end
        CONV: begin  // Normal Conv1
          if (round < totalRound) begin
            if (t < timePerRound) begin
              if (cycle < cyclePerTime) begin
                if (residentFlag && cycle >= cyclePerTimeConv1) begin  /// Start compute the block of Conv2
                  oInputBufSelect1 <= (pingpong == 0);
                  readEn           <= 0;
                  readResidentEn   <= 1;
                end
                writeEn1    <= 0;
                oWeightAddr <= oWeightAddr + 1;
                oAccInstr1  <= 2'b10;
                cycle       <= cycle + 1;
              end else if (cycle == cyclePerTime) begin  // When finish computing current conv kernel, slide to next kernel
                readEn           <= 1;
                readResidentEn   <= 0;
                writeEn1         <= 0;
                oWeightAddr      <= oWeightAddr + 1;
                oBNAddr1          <= oBNAddr1 + 1;
                oInputBufSelect1 <= pingpong == 1;
                oAccInstr1       <= 2'b01;
                writeAddr1       <= writeAddr1 + 1;  //write pixel to outSRAM
                writeEn1         <= 1;
                cycle            <= 0;
                t                <= t + 1;
              end else begin
                // $display("Wrong computing cycle: %d", cycle);
              end
            end else if (t == timePerRound) begin  // start next input window, reset weight address
              if (cycle < cyclePerTime) begin
                if (residentFlag && cycle >= cyclePerTimeConv1) begin  /// Start compute the block of Conv2
                  oInputBufSelect1 <= (pingpong == 0);
                  readEn           <= 0;
                  readResidentEn   <= 1;
                end
                writeEn1    <= 0;
                oWeightAddr <= oWeightAddr + 1;
                oAccInstr1  <= 2'b10;
                cycle       <= cycle + 1;
              end else if (cycle == cyclePerTime) begin  // When finish 1 round for single pixel, slide to next window
                readEn         <= 1;
                readResidentEn <= 0;
                //finish computing one row, when stride == 2, skip one row. Like, round = 15, outHW = 16,readCenterAddr should jump from 30 to 64
                if ((stride1 == 2'd2) && ((round & (outHW - 1)) == (outHW - 1))) begin
                  readCenterAddr <= readCenterAddr + (timePerRoundInC1 + 1) * (stride1 + inHW1);
                end else begin
                  readCenterAddr <= readCenterAddr + (timePerRoundInC1 + 1) * (stride1);
                end
                if ((stride2 == 2'd2) && ((round & (outHW - 1)) == (outHW - 1))) begin
                  readResidentAddr <= readResidentAddr + (timePerRoundInC2 + 1) * (stride2 + inHW2);  // stride 2 defalut to 2
                end else begin
                  readResidentAddr <= readResidentAddr + (timePerRoundInC2 + 1) * (stride2);
                end
                oWeightAddr      <= wAddr;
                oBNAddr1          <= bnAddr;
                oInputBufSelect1 <= pingpong == 1;
                oAccInstr1       <= 2'b01;
                writeAddr1       <= writeAddr1 + 1;  //write pixel to outSRAM
                writeEn1         <= 1;

                cycle            <= 0;
                t                <= 0;
                round            <= round + 1;
              end else begin
                // $display("Wrong computing cycle: %d", cycle);
              end
            end else begin
              // $display("Wrong computing time: %d", t);
            end
          end else if (round == totalRound) begin  // Last round
            if (t < timePerRound) begin
              if (cycle < cyclePerTime) begin
                if (residentFlag && (cycle >= cyclePerTimeConv1)) begin  /// Start compute the block of Conv2
                  oInputBufSelect1 <= (pingpong == 0);
                  readEn           <= 0;
                  readResidentEn   <= 1;
                end
                writeEn1    <= 0;
                oWeightAddr <= oWeightAddr + 1;
                oAccInstr1  <= 2'b10;
                cycle       <= cycle + 1;
              end else if (cycle == cyclePerTime) begin  // When finish computing current conv kernel, slide to next kernel
                readEn           <= 1;
                readResidentEn   <= 0;
                writeEn1         <= 0;
                oWeightAddr      <= oWeightAddr + 1;
                oBNAddr1          <= oBNAddr1 + 1;
                oInputBufSelect1 <= pingpong == 1;
                oAccInstr1       <= 2'b01;
                writeAddr1       <= writeAddr1 + 1;  //write pixel to outSRAM
                writeEn1         <= 1;
                cycle            <= 0;
                t                <= t + 1;
              end else begin
                // $display("Wrong computing cycle: %d", cycle);
              end
            end else if (t == timePerRound) begin  // Last time
              if (cycle < cyclePerTime) begin
                if (residentFlag && (cycle >= cyclePerTimeConv1)) begin  /// Start compute the block of Conv2
                  oInputBufSelect1 <= (pingpong == 0);
                  readEn           <= 0;
                  readResidentEn   <= 1;
                end
                writeEn1    <= 0;
                oWeightAddr <= oWeightAddr + 1;
                oAccInstr1  <= 2'b10;
                cycle       <= cycle + 1;
              end else if (cycle == cyclePerTime) begin  // Last cycle for current conv layer
                readEn           <= 0;
                readResidentEn   <= 0;
                readCenterAddr   <= 0;
                oWeightAddr      <= 0;
                oWeightReadEn    <= 0;
                oBNAddr1          <= 0;
                oInputBufNWe1    <= 1;
                oInputBufSelect1 <= pingpong == 1;
                oAccInstr1       <= 2'b00;
                writeAddr1       <= 0;  //write pixel to outSRAM
                writeEn1         <= 1;

                cycle            <= 0;
                t                <= 0;
                round            <= 0;
                oComputeDone     <= 1;
                pingpong         <= !pingpong;  //switch pingpong ram control after each Conv operation
                state            <= IDLE;
              end else begin
                // $display("Wrong computing cycle: %d", cycle);
              end
            end else begin
              // $display("Wrong computing time: %d", t);
            end
          end else begin
            // $display("Wrong computing round: %d", round);
          end
        end
        default: begin
          // $display("Wrong working state: %d", state);
        end
      endcase
    end
  end

  //For delay signal
  reg [$clog2(P_FEATURE_MEMORY_SIZE/P_BINDWIDTH)-1:0] oOutWriteAddr2, oOutWriteAddr3, oActWriteAddr2, oActWriteAddr3;
  reg [1:0] oAccInstr2;
  reg       pingpong1;
  reg oOutWriteEn2, oOutWriteEn3, oActWriteEn2, oActWriteEn3;
  always @(posedge clk or negedge nRst) begin
    if (!nRst) begin
      oInputBufNWe    <= 1;
      oInputBufSelect <= 0;
      oAccInstr2      <= 0;
      oAccInstr       <= 0;
      oActWriteAddr2  <= 0;
      oActWriteAddr3  <= 0;
      oActWriteAddr   <= 0;
      oActWriteEn2    <= 0;
      oActWriteEn3    <= 0;
      oActWriteEn     <= 0;
      oOutWriteAddr2  <= 0;
      oOutWriteAddr3  <= 0;
      oOutWriteAddr   <= 0;
      oOutWriteEn2    <= 0;
      oOutWriteEn3    <= 0;
      oOutWriteEn     <= 0;
      pingpong1       <= 0;
      
    end else begin
      //Postpone oInputBufNWe, oInputBufSelect, oAccInstr for 1 cycle
      oInputBufSelect <= oInputBufSelect1;
      oInputBufNWe    <= oInputBufNWe1;
      oAccInstr2      <= oAccInstr1;
      oAccInstr       <= oAccInstr2;
      pingpong1       <= pingpong;
      //Postpone oOutWriteAddr, oOutWriteEn for 2 cycle
      oActWriteAddr2  <= (pingpong1 == 1) ? writeAddr1 : 0;  // pingpong == 1, write to ActSRAM
      oActWriteAddr3  <= oActWriteAddr2;
      oActWriteAddr   <= oActWriteAddr3;
      oActWriteEn2    <= (pingpong1 == 1) ? writeEn1 : 0;  // pingpong == 1, write to ActSRAM
      oActWriteEn     <= oActWriteEn2;
      oOutWriteAddr2  <= (pingpong1 == 0) ? writeAddr1 : 0;  // pingpong == 0, write to OutSRAM
      oOutWriteAddr3  <= oOutWriteAddr2;
      oOutWriteAddr   <= oOutWriteAddr3;
      oOutWriteEn2    <= (pingpong1 == 0) ? writeEn1 : 0;  // pingpong == 0, write to OutSRAM
      oOutWriteEn     <= oOutWriteEn2;
	    oBNAddr2        <= oBNAddr1;
      oBNAddr3        <= oBNAddr2;
      oBNAddr         <= oBNAddr3;
    end
  end
endmodule
