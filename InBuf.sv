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
// Module     : InBuf.sv
// Author     : GHL
// Email      : 
// Description: Buf for input feature data, selecting data between ActSRAM and 
//              OutSRAM.
// Modification History:
//    Date    |    Author   |   Version   |   Change Description
//============================================================================
// 2025-4-29  |     GJC     |     0.2     |   Fix bug of reading data from FeatureProcessor when doing residual computation
// 2024-4-10  |     GHL     |     0.1     |   Original Version
//////////////////////////////////////////////////////////////////////////////
module InBuf #(
    parameter P_BINDWIDTH = 64
) (
    input clk,
    input nRst,

    input                   nWe,
    input [P_BINDWIDTH-1:0] iWriteDataA,
    input [P_BINDWIDTH-1:0] iWriteDataB,
    input                   iSelect,
    input                   nCe,

    output [P_BINDWIDTH-1:0] oInData,

    //io for bug fix
    input [9:0] iActSramReadCenterAddr,
    input [31:0] iInstruction
);

  wire [1:0] opcode;
  wire [1:0] kernelSize;
  wire [2:0] logInHW;  //log2(H)
  wire [5:0] inHW1, inHW2, outHW;  //input width/height of Conv1 and Conv2. Output are equal
  wire [3:0] logInC, logOutC;  //log2(C)
  wire [8:0] inC1, inC2, outC;  //input channel of Conv1 and Conv2. Output are equal
  wire [1:0] stride1, stride2;  //stride of Conv1 and Conv2
  wire [7:0] wAddr;  //base weight address of Conv1
  wire [4:0] bnAddr;  //base batchnorm parameter address
  wire iresidualFlag;
  assign {opcode, kernelSize, logInHW, logInC, logOutC, stride1, stride2, wAddr, bnAddr} = iInstruction;
  assign iresidualFlag=  (opcode == 2'b01) ? 1 : 0;
  reg rresidualFlag;
  reg rresidualFlag1;
  wire residualFlag;
  assign residualFlag=rresidualFlag;

  reg [9:0] rRamAddr;
  reg [9:0] rRamAddr1;
  reg [P_BINDWIDTH-1:0] rInData;
  assign oInData=rInData;

  reg [P_BINDWIDTH-1:0] rBuf;
  reg [P_BINDWIDTH-1:0] rBuf_residual;
  reg [P_BINDWIDTH-1:0] rBuf_residual1;
  reg rSelect; //a delayed iSelect

  reg cnt;
  reg [1:0]flag256;

  always@(*) begin
    if (!nRst) begin
      rInData <= '0;
    end
    else if((!nCe)&(!residualFlag))begin
      rInData=rBuf;
    end
    else if(!nCe&residualFlag)begin
      if(logOutC==4'd7) begin
        if(rSelect==1)begin
          rInData<=rBuf;
        end
        else if(rSelect==0)begin
          rInData<=rBuf_residual;
        end
        else begin
          rInData<=rInData;
        end
      end else if(4'd8) begin
        if(rSelect==1)begin
          rInData<=rBuf;
        end
        else if(rSelect==0)begin
          if(cnt==1) begin rInData=rBuf_residual; end
          else if(cnt==0) begin rInData=rBuf_residual1; end
        end
        else begin  rInData<=rInData;end
      end
    end
    else begin
      rInData='0;
    end
  end

  always @(posedge clk or negedge nRst) begin
    if (!nRst) begin
      rBuf <= '0;
      rBuf_residual <= '0;
      rBuf_residual1 <= '0;
      rRamAddr <= 10'd0;
      rRamAddr1 <= 10'd0;
      cnt<=0;
      rSelect<=0;
      rresidualFlag<=0;
      rresidualFlag1<=0;
      flag256<=0;
    end else begin
      rSelect<=iSelect;
      rresidualFlag<=iresidualFlag;
      rresidualFlag1<=rresidualFlag;
      case ({nWe, iSelect})
        2'b00:   begin
          if(!residualFlag)begin
            rBuf<=iWriteDataA;
          end
          else if(residualFlag&(logOutC==4'd7)) begin
            rRamAddr<=iActSramReadCenterAddr;
            rRamAddr1<=rRamAddr;
            if(rRamAddr==iActSramReadCenterAddr)begin
              rBuf_residual<=iWriteDataA;end
            else begin rBuf_residual<=rBuf_residual;end
            end
          else if(residualFlag&(logOutC==4'd8)) begin
            cnt<=cnt+1;
            if(cnt==0)begin
              if((rRamAddr==iActSramReadCenterAddr)&(flag256==0))begin
                rBuf_residual<=iWriteDataA; 
                flag256<=flag256+1;end
              else begin rBuf_residual<=rBuf_residual;flag256<=flag256+1;end
              end
            else if(cnt==1) begin
              if((rRamAddr==iActSramReadCenterAddr)&(flag256==1))begin
                rBuf_residual1<=iWriteDataA; end
              else begin rBuf_residual1<=rBuf_residual1;end
              rRamAddr<=iActSramReadCenterAddr;
              rRamAddr1<=rRamAddr;end
            else begin  rBuf_residual<=rBuf_residual; rBuf_residual1<=rBuf_residual1; end
          end
        end
        2'b01:   begin rBuf <= iWriteDataB; end
        default: begin rBuf <= rBuf; end
      endcase
    end
  end
endmodule 
