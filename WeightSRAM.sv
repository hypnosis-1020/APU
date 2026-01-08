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
// Module     : WeightSRAM.sv
// Author     : YWT
// Email      : 
// Description: Weight SRAM for APU.
// Modification History:
//    Date    |    Author   |   Version   |   Change Description
//============================================================================
// 2024-4-10  |     YWT     |     0.1     |   Original Version
// 2024-4-11  |     BTS     |     0.2     |   Replace ram2p module SMIC40LL
//////////////////////////////////////////////////////////////////////////////
module WeightSRAM #(
    parameter P_WORDS = 256,
    parameter P_BITWIDTH = 64,
    parameter P_ADDRWIDTH = $clog2(P_WORDS)
) (
    input                          clk,
    input      [ P_BITWIDTH - 1:0] iData,
    input      [P_ADDRWIDTH - 1:0] iAddra,  // read port
    input      [P_ADDRWIDTH - 1:0] iAddrb,  // read/write port
    input                          nCe,
    input                          nWe,     // for the read/write port
    output reg [ P_BITWIDTH - 1:0] oDataa
    //        output reg [ P_BITWIDTH - 1: 0 ] oDatab
);
  
  
//  s40rf_2p_256x64 #(
//      .BITS (P_BITWIDTH),
//      .WORDS(P_WORDS)
//  ) U_s40rf_2p_256x64 (
//      //Port A for read
//      .CLKA(clk),
//      .CENA(nCe),
//      .AA  (iAddra),
//      //Port B for write
//      .CLKB(clk),
//      .CENB(nWe),
//      .WENB(64'b0),
//      .AB  (iAddrb),
//      .DB  (iData),

//      .EMAA    (3'b011),
//      .EMAB    (3'b011),
//      .RET1N   (1'b1),
//      .COLLDISN(1'b1),

//      .QA(oDataa)
//  );
  
  ram_2p_256x64_reg #(
      .BITS (P_BITWIDTH),
      .WORDS(P_WORDS)
  ) U_s40rf_2p_256x64 (
      //Port A for read
      .CLKA(clk),
      .CENA(nCe),
      .AA  (iAddra),
      //Port B for write
      .CLKB(clk),
      .CENB(nWe),
      .WENB(64'b0),
      .AB  (iAddrb),
      .DB  (iData),
      .QA(oDataa)
  );
endmodule
