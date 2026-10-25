//Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2018.3 (win64) Build 2405991 Thu Dec  6 23:38:27 MST 2018
//Date        : Sun Oct 25 13:32:07 2026
//Host        : AHURA running 64-bit major release  (build 9200)
//Command     : generate_target design_1_wrapper.bd
//Design      : design_1_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module design_1_wrapper
   (clk,
    key1,
    key2,
    led1);
  input clk;
  input [0:0]key1;
  input [0:0]key2;
  output led1;

  wire clk;
  wire [0:0]key1;
  wire [0:0]key2;
  wire led1;

  design_1 design_1_i
       (.clk(clk),
        .key1(key1),
        .key2(key2),
        .led1(led1));
endmodule
