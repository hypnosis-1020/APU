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
// Module     : Accumulator.sv
// Author     : YWT
// Email      : 
// Description: Accumulate the data of Addertree result.
// Modification History:
//    Date    |    Author   |   Version   |   Change Description
//============================================================================
// 2024-4-10  |     YWT     |     0.1     |   Original Version
//////////////////////////////////////////////////////////////////////////////
module Accumulator #(
    parameter P_INBITWIDTH  = 7,
    parameter P_OUTBITWIDTH = 12
) (
    input                        clk,
    input                        nRst,
    input  [                1:0] inst,   // 00 for IDLE, 01 for receiving the Data, 10 for shifting & accumulating
    input  [ P_INBITWIDTH - 1:0] iData,
    output [P_OUTBITWIDTH - 1:0] oData
);
  reg [P_OUTBITWIDTH - 1:0] rData;
  always @(posedge clk or negedge nRst) begin
    if (!nRst) begin
      rData <= '0;
    end else begin
      if (inst == 2'b01) begin
        rData <= iData;
      end else if (inst == 2'b10) begin
        rData <= rData + iData;
      end else if (inst == 2'b00) begin
        rData <= '0;
      end else begin
        rData <= rData;
      end
    end
  end
  assign oData = rData;
endmodule
