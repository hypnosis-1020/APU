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
// Module     : Multiplier.sv
// Author     : YWT
// Email      : 
// Description: Multiply the weight data and InbuF data.
// Modification History:
//    Date    |    Author   |   Version   |   Change Description
//============================================================================
// 2024-4-10  |     YWT     |     0.1     |   Original Version
//////////////////////////////////////////////////////////////////////////////
module Multiplier #(
    parameter P_INNUM = 64,
    parameter P_INBITWIDTH = 1,
    parameter P_OUTBITWIDTH = 1
) (
    input  [P_INNUM - 1:0][ P_INBITWIDTH - 1:0] iDataA,
    input  [P_INNUM - 1:0][ P_INBITWIDTH - 1:0] iDataB,
    output [P_INNUM - 1:0][P_OUTBITWIDTH - 1:0] oData
);
  // ------------------------------------------------------------------
  // 展开 generate：显式逐位异或
  // ------------------------------------------------------------------
  `define XOR_ASSIGN(IDX) assign oData[IDX] = iDataA[IDX] ^ iDataB[IDX];

  `XOR_ASSIGN(0)
  `XOR_ASSIGN(1)
  `XOR_ASSIGN(2)
  `XOR_ASSIGN(3)
  `XOR_ASSIGN(4)
  `XOR_ASSIGN(5)
  `XOR_ASSIGN(6)
  `XOR_ASSIGN(7)
  `XOR_ASSIGN(8)
  `XOR_ASSIGN(9)
  `XOR_ASSIGN(10)
  `XOR_ASSIGN(11)
  `XOR_ASSIGN(12)
  `XOR_ASSIGN(13)
  `XOR_ASSIGN(14)
  `XOR_ASSIGN(15)
  `XOR_ASSIGN(16)
  `XOR_ASSIGN(17)
  `XOR_ASSIGN(18)
  `XOR_ASSIGN(19)
  `XOR_ASSIGN(20)
  `XOR_ASSIGN(21)
  `XOR_ASSIGN(22)
  `XOR_ASSIGN(23)
  `XOR_ASSIGN(24)
  `XOR_ASSIGN(25)
  `XOR_ASSIGN(26)
  `XOR_ASSIGN(27)
  `XOR_ASSIGN(28)
  `XOR_ASSIGN(29)
  `XOR_ASSIGN(30)
  `XOR_ASSIGN(31)
  `XOR_ASSIGN(32)
  `XOR_ASSIGN(33)
  `XOR_ASSIGN(34)
  `XOR_ASSIGN(35)
  `XOR_ASSIGN(36)
  `XOR_ASSIGN(37)
  `XOR_ASSIGN(38)
  `XOR_ASSIGN(39)
  `XOR_ASSIGN(40)
  `XOR_ASSIGN(41)
  `XOR_ASSIGN(42)
  `XOR_ASSIGN(43)
  `XOR_ASSIGN(44)
  `XOR_ASSIGN(45)
  `XOR_ASSIGN(46)
  `XOR_ASSIGN(47)
  `XOR_ASSIGN(48)
  `XOR_ASSIGN(49)
  `XOR_ASSIGN(50)
  `XOR_ASSIGN(51)
  `XOR_ASSIGN(52)
  `XOR_ASSIGN(53)
  `XOR_ASSIGN(54)
  `XOR_ASSIGN(55)
  `XOR_ASSIGN(56)
  `XOR_ASSIGN(57)
  `XOR_ASSIGN(58)
  `XOR_ASSIGN(59)
  `XOR_ASSIGN(60)
  `XOR_ASSIGN(61)
  `XOR_ASSIGN(62)
  `XOR_ASSIGN(63)

  `undef XOR_ASSIGN
   
 endmodule
