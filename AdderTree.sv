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
// Module     : AdderTree.sv
// Author     : YWT
// Email      : 
// Description: Adder Tree.
// Modification History:
//    Date    |    Author   |   Version   |   Change Description
//============================================================================
// 2024-4-10  |     YWT     |     0.1     |   Original Version
// 2024-4-18  |     YWT     |     0.2     |   DC bugs are fixed
//////////////////////////////////////////////////////////////////////////////
module AdderTree #(
    parameter P_INNUM = 64,
    parameter P_INBITWIDTH = 1,
    parameter P_STAGES = $clog2(P_INNUM),
    parameter P_OUTBITWIDTH = P_INBITWIDTH + P_STAGES
) (
    input  [      P_INNUM - 1:0][P_INBITWIDTH - 1:0] iData,
    output [P_OUTBITWIDTH - 1:0]                     oData
);
    // ----------------------------------------------------------------------------
    // 去除 generate：使用组合过程 for 循环实现 popcount
    // ----------------------------------------------------------------------------
    logic [P_OUTBITWIDTH-1:0] sum_r;
    integer idx;

    always_comb begin
        sum_r = '0;
        for (idx = 0; idx < P_INNUM; idx = idx + 1) begin
            sum_r = sum_r + iData[idx];
        end
    end

    assign oData = sum_r;
endmodule

