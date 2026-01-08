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
// Module     : WeightBuffer.sv
// Author     : YWT
// Email      : 
// Description: Buffer for weight data, mitigate the timing requirement.
// Modification History:
//    Date    |    Author   |   Version   |   Change Description
//============================================================================
// 2024-4-10  |     YWT     |     0.1     |   Original Version
//////////////////////////////////////////////////////////////////////////////
module WeightBuffer#(
        parameter P_INNUM = 64
    )(
        input clk,
        input nRst,
        input enable,
        input [P_INNUM - 1: 0]iData,
        output [P_INNUM - 1: 0]oData
    );
    reg [P_INNUM - 1: 0]rData;
    always @(posedge clk or negedge nRst)begin
        if (!nRst) begin
            rData <= '0;
        end
        else begin
            if (enable) begin
                rData <= iData;
            end
            else begin
                rData <= rData;
            end
        end
    end

    assign oData = rData;

endmodule
