/////////////////////////////////////////////////////////////
// Created by: Synopsys DC Ultra(TM) in wire load mode
// Version   : U-2022.12-SP7-2
// Date      : Wed Nov 25 22:40:01 2026
/////////////////////////////////////////////////////////////


module pre_accum_ff_WIDTH16_ACCW24 ( clk, reset, in_valid, in_product, in_Q, 
        out_valid, out_product, out_Q );
  input [31:0] in_product;
  input [6:0] in_Q;
  output [31:0] out_product;
  output [6:0] out_Q;
  input clk, reset, in_valid;
  output out_valid;
  wire   N3, N4, N5, N6, N7, N8, N9, N10, N11, N12, N13, N14, N15, N16, N17,
         N18, N19, N20, N21, N22, N23, N24, N25, N26, N35, N36, N37, N38, N39,
         N40, N41, N42, n1;
  tri   clk;
  tri   reset;
  tri   [31:0] in_product;
  tri   out_valid;
  tri   [6:0] out_Q;

  DFF_X1 \out_Q_reg[6]  ( .D(N42), .CK(clk), .Q(out_Q[6]) );
  DFF_X1 \out_Q_reg[5]  ( .D(N41), .CK(clk), .Q(out_Q[5]) );
  DFF_X1 \out_Q_reg[4]  ( .D(N40), .CK(clk), .Q(out_Q[4]) );
  DFF_X1 \out_Q_reg[3]  ( .D(N39), .CK(clk), .Q(out_Q[3]) );
  DFF_X1 \out_Q_reg[2]  ( .D(N38), .CK(clk), .Q(out_Q[2]) );
  DFF_X1 \out_Q_reg[1]  ( .D(N37), .CK(clk), .Q(out_Q[1]) );
  DFF_X1 \out_Q_reg[0]  ( .D(N36), .CK(clk), .Q(out_Q[0]) );
  DFF_X1 \out_product_reg[23]  ( .D(N26), .CK(clk), .Q(out_product[23]) );
  DFF_X1 \out_product_reg[22]  ( .D(N25), .CK(clk), .Q(out_product[22]) );
  DFF_X1 \out_product_reg[21]  ( .D(N24), .CK(clk), .Q(out_product[21]) );
  DFF_X1 \out_product_reg[20]  ( .D(N23), .CK(clk), .Q(out_product[20]) );
  DFF_X1 \out_product_reg[19]  ( .D(N22), .CK(clk), .Q(out_product[19]) );
  DFF_X1 \out_product_reg[18]  ( .D(N21), .CK(clk), .Q(out_product[18]) );
  DFF_X1 \out_product_reg[17]  ( .D(N20), .CK(clk), .Q(out_product[17]) );
  DFF_X1 \out_product_reg[16]  ( .D(N19), .CK(clk), .Q(out_product[16]) );
  DFF_X1 \out_product_reg[15]  ( .D(N18), .CK(clk), .Q(out_product[15]) );
  DFF_X1 \out_product_reg[14]  ( .D(N17), .CK(clk), .Q(out_product[14]) );
  DFF_X1 \out_product_reg[13]  ( .D(N16), .CK(clk), .Q(out_product[13]) );
  DFF_X1 \out_product_reg[12]  ( .D(N15), .CK(clk), .Q(out_product[12]) );
  DFF_X1 \out_product_reg[11]  ( .D(N14), .CK(clk), .Q(out_product[11]) );
  DFF_X1 \out_product_reg[10]  ( .D(N13), .CK(clk), .Q(out_product[10]) );
  DFF_X1 \out_product_reg[9]  ( .D(N12), .CK(clk), .Q(out_product[9]) );
  DFF_X1 \out_product_reg[8]  ( .D(N11), .CK(clk), .Q(out_product[8]) );
  DFF_X1 \out_product_reg[7]  ( .D(N10), .CK(clk), .Q(out_product[7]) );
  DFF_X1 \out_product_reg[6]  ( .D(N9), .CK(clk), .Q(out_product[6]) );
  DFF_X1 \out_product_reg[5]  ( .D(N8), .CK(clk), .Q(out_product[5]) );
  DFF_X1 \out_product_reg[4]  ( .D(N7), .CK(clk), .Q(out_product[4]) );
  DFF_X1 \out_product_reg[3]  ( .D(N6), .CK(clk), .Q(out_product[3]) );
  DFF_X1 \out_product_reg[2]  ( .D(N5), .CK(clk), .Q(out_product[2]) );
  DFF_X1 \out_product_reg[1]  ( .D(N4), .CK(clk), .Q(out_product[1]) );
  DFF_X1 \out_product_reg[0]  ( .D(N3), .CK(clk), .Q(out_product[0]) );
  DFF_X1 out_valid_reg ( .D(N35), .CK(clk), .Q(out_valid) );
  INV_X1 U3 ( .A(reset), .ZN(n1) );
  AND2_X1 U4 ( .A1(in_Q[0]), .A2(n1), .ZN(N36) );
  AND2_X1 U5 ( .A1(in_Q[1]), .A2(n1), .ZN(N37) );
  AND2_X1 U6 ( .A1(in_Q[2]), .A2(n1), .ZN(N38) );
  AND2_X1 U7 ( .A1(in_Q[3]), .A2(n1), .ZN(N39) );
  AND2_X1 U8 ( .A1(in_Q[4]), .A2(n1), .ZN(N40) );
  AND2_X1 U9 ( .A1(in_Q[5]), .A2(n1), .ZN(N41) );
  AND2_X1 U10 ( .A1(in_Q[6]), .A2(n1), .ZN(N42) );
  AND2_X1 U11 ( .A1(in_valid), .A2(n1), .ZN(N35) );
  AND2_X1 U12 ( .A1(in_product[0]), .A2(n1), .ZN(N3) );
  AND2_X1 U13 ( .A1(in_product[1]), .A2(n1), .ZN(N4) );
  AND2_X1 U14 ( .A1(in_product[2]), .A2(n1), .ZN(N5) );
  AND2_X1 U15 ( .A1(in_product[3]), .A2(n1), .ZN(N6) );
  AND2_X1 U16 ( .A1(in_product[4]), .A2(n1), .ZN(N7) );
  AND2_X1 U17 ( .A1(in_product[5]), .A2(n1), .ZN(N8) );
  AND2_X1 U18 ( .A1(in_product[6]), .A2(n1), .ZN(N9) );
  AND2_X1 U19 ( .A1(in_product[7]), .A2(n1), .ZN(N10) );
  AND2_X1 U20 ( .A1(in_product[8]), .A2(n1), .ZN(N11) );
  AND2_X1 U21 ( .A1(in_product[9]), .A2(n1), .ZN(N12) );
  AND2_X1 U22 ( .A1(in_product[10]), .A2(n1), .ZN(N13) );
  AND2_X1 U23 ( .A1(in_product[11]), .A2(n1), .ZN(N14) );
  AND2_X1 U24 ( .A1(in_product[12]), .A2(n1), .ZN(N15) );
  AND2_X1 U25 ( .A1(in_product[13]), .A2(n1), .ZN(N16) );
  AND2_X1 U26 ( .A1(in_product[14]), .A2(n1), .ZN(N17) );
  AND2_X1 U27 ( .A1(in_product[15]), .A2(n1), .ZN(N18) );
  AND2_X1 U28 ( .A1(in_product[16]), .A2(n1), .ZN(N19) );
  AND2_X1 U29 ( .A1(in_product[17]), .A2(n1), .ZN(N20) );
  AND2_X1 U30 ( .A1(in_product[18]), .A2(n1), .ZN(N21) );
  AND2_X1 U31 ( .A1(in_product[19]), .A2(n1), .ZN(N22) );
  AND2_X1 U32 ( .A1(in_product[20]), .A2(n1), .ZN(N23) );
  AND2_X1 U33 ( .A1(in_product[21]), .A2(n1), .ZN(N24) );
  AND2_X1 U34 ( .A1(in_product[22]), .A2(n1), .ZN(N25) );
  AND2_X1 U35 ( .A1(in_product[23]), .A2(n1), .ZN(N26) );
endmodule


module mac_pipe ( input0, input1, init_value, Q, out, clk, reset, init_acc, 
        input_valid );
  input [15:0] input0;
  input [15:0] input1;
  input [15:0] init_value;
  input [6:0] Q;
  output [15:0] out;
  input clk, reset, init_acc, input_valid;
  wire   input_valid_n, n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13,
         n14, n16, n17, n18, n21, n22, n23, n24, n33, n37, n38, n39, n40, n42,
         n43, n44, n45, n47, n48, n49, n50, n52, n53, n54, n55, n57, n58, n59,
         n60, n62, n63, n64, n65, n67, n68, n69, n70, n72, n75, n76, n77, n78,
         n79, n80, n81, n82, n83, n84, n85, n86, n87, n88, n89, n90, n91, n92,
         n93, n94, n95, n96, n97, n98, n99, n100, n101, n102, n103, n104, n105,
         n106, n107, n108, n109, n110, n111, n112, n113, n114, n115, n116,
         n117, n118, n119, n120, n121, n122, n123, n124, n125, n126, n127,
         n128, n129, n130, n131, n132, n133, n134, n136, \add_x_1/n24 ,
         \add_x_1/n23 , \add_x_1/n22 , \add_x_1/n21 , \add_x_1/n20 ,
         \add_x_1/n19 , \add_x_1/n18 , \add_x_1/n17 , \add_x_1/n16 ,
         \add_x_1/n15 , \add_x_1/n14 , \add_x_1/n13 , \add_x_1/n12 ,
         \add_x_1/n11 , \add_x_1/n10 , \add_x_1/n9 , \add_x_1/n8 ,
         \add_x_1/n7 , \add_x_1/n6 , \add_x_1/n5 , \add_x_1/n4 , \add_x_1/n3 ,
         \add_x_1/n2 , \add_x_1/n1 , n156, n157, n158, n159, n160, n161, n162,
         n163, n164, n165, n166, n167, n168, n169, n170, n171, n172, n173,
         n174, n175, n176, n177, n178, n179, n180, n181, n182;
  wire   [6:0] Q_n;
  wire   [31:0] product1;
  tri   [15:0] input0;
  tri   [15:0] input1;
  tri   clk;
  tri   reset;
  tri   [31:0] product;
  tri   init_acc_n;
  tri   init_value_n;
  tri   input_valid1;
  tri   [6:0] Q1;
  tri   [23:0] accum;
  tri   [23:0] next_accum;
  tri   [6:0] Q2;
  tri   N24;
  tri   n154;
  wire   SYNOPSYS_UNCONNECTED__0, SYNOPSYS_UNCONNECTED__1, 
        SYNOPSYS_UNCONNECTED__2, SYNOPSYS_UNCONNECTED__3, 
        SYNOPSYS_UNCONNECTED__4, SYNOPSYS_UNCONNECTED__5, 
        SYNOPSYS_UNCONNECTED__6, SYNOPSYS_UNCONNECTED__7;
  assign out[15] = N24;

  DW02_mul_2_stage multinstance ( .p1(input0), .p2(input1), .p3(1'b1), .p4(clk), .p5(product) );
  pre_accum_ff_WIDTH16_ACCW24 reg1 ( .clk(clk), .reset(reset), .in_valid(
        input_valid_n), .in_product({1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 
        1'b0, product[23:0]}), .in_Q(Q_n), .out_valid(input_valid1), 
        .out_product({SYNOPSYS_UNCONNECTED__0, SYNOPSYS_UNCONNECTED__1, 
        SYNOPSYS_UNCONNECTED__2, SYNOPSYS_UNCONNECTED__3, 
        SYNOPSYS_UNCONNECTED__4, SYNOPSYS_UNCONNECTED__5, 
        SYNOPSYS_UNCONNECTED__6, SYNOPSYS_UNCONNECTED__7, product1[23:0]}), 
        .out_Q(Q1) );
  accum_post_ff reg2 ( .clk(clk), .reset(reset), .en(input_valid1), .in_Q(Q1), 
        .load_init(init_acc_n), .init_value(init_value_n), .in_accum(
        next_accum), .out_Q(Q2), .out_accum({N24, accum[22:0]}) );
  DFF_X1 input_valid_n_reg ( .D(input_valid), .CK(clk), .Q(input_valid_n) );
  DFF_X1 \Q_n_reg[6]  ( .D(Q[6]), .CK(clk), .Q(Q_n[6]) );
  DFF_X1 \Q_n_reg[5]  ( .D(Q[5]), .CK(clk), .Q(Q_n[5]) );
  DFF_X1 \Q_n_reg[4]  ( .D(Q[4]), .CK(clk), .Q(Q_n[4]) );
  DFF_X1 \Q_n_reg[3]  ( .D(Q[3]), .CK(clk), .Q(Q_n[3]) );
  DFF_X1 \Q_n_reg[2]  ( .D(Q[2]), .CK(clk), .Q(Q_n[2]) );
  DFF_X1 \Q_n_reg[1]  ( .D(Q[1]), .CK(clk), .Q(Q_n[1]) );
  DFF_X1 \Q_n_reg[0]  ( .D(Q[0]), .CK(clk), .Q(Q_n[0]) );
  DFF_X1 init_value_n_reg ( .D(init_value[0]), .CK(clk), .Q(init_value_n) );
  DFF_X1 init_acc_n_reg ( .D(init_acc), .CK(clk), .Q(init_acc_n) );
  NAND2_X1 U3 ( .A1(N24), .A2(Q2[4]), .ZN(n11) );
  AOI21_X1 U7 ( .B1(Q2[4]), .B2(n11), .A(n1), .ZN(n18) );
  AOI22_X1 U9 ( .A1(Q2[0]), .A2(accum[22]), .B1(accum[21]), .B2(n121), .ZN(n4)
         );
  AOI22_X1 U10 ( .A1(Q2[0]), .A2(accum[20]), .B1(accum[19]), .B2(n121), .ZN(n5) );
  AOI22_X1 U12 ( .A1(Q2[1]), .A2(n4), .B1(n5), .B2(n122), .ZN(n10) );
  NAND2_X1 U17 ( .A1(N24), .A2(Q2[3]), .ZN(n17) );
  OAI21_X1 U18 ( .B1(Q2[3]), .B2(n49), .A(n17), .ZN(n101) );
  NOR2_X1 U21 ( .A1(Q2[0]), .A2(accum[22]), .ZN(n3) );
  AOI21_X1 U22 ( .B1(n121), .B2(n122), .A(N24), .ZN(n2) );
  AOI22_X1 U24 ( .A1(Q2[0]), .A2(accum[21]), .B1(accum[20]), .B2(n121), .ZN(n6) );
  AOI22_X1 U25 ( .A1(Q2[0]), .A2(accum[19]), .B1(accum[18]), .B2(n121), .ZN(n8) );
  AOI22_X1 U26 ( .A1(Q2[1]), .A2(n6), .B1(n8), .B2(n122), .ZN(n22) );
  AOI22_X1 U27 ( .A1(Q2[2]), .A2(n13), .B1(n22), .B2(n125), .ZN(n54) );
  OAI21_X1 U28 ( .B1(Q2[3]), .B2(n54), .A(n17), .ZN(n109) );
  AOI22_X1 U30 ( .A1(Q2[1]), .A2(n33), .B1(n4), .B2(n122), .ZN(n14) );
  AOI22_X1 U31 ( .A1(Q2[0]), .A2(accum[18]), .B1(accum[17]), .B2(n121), .ZN(n9) );
  AOI22_X1 U32 ( .A1(Q2[1]), .A2(n5), .B1(n9), .B2(n122), .ZN(n38) );
  AOI22_X1 U33 ( .A1(Q2[2]), .A2(n14), .B1(n38), .B2(n125), .ZN(n59) );
  OAI21_X1 U34 ( .B1(Q2[3]), .B2(n59), .A(n17), .ZN(n118) );
  AOI22_X1 U36 ( .A1(Q2[0]), .A2(N24), .B1(accum[22]), .B2(n121), .ZN(n7) );
  AOI22_X1 U37 ( .A1(Q2[1]), .A2(n7), .B1(n6), .B2(n122), .ZN(n16) );
  AOI22_X1 U38 ( .A1(Q2[0]), .A2(accum[17]), .B1(accum[16]), .B2(n121), .ZN(
        n21) );
  AOI22_X1 U39 ( .A1(Q2[1]), .A2(n8), .B1(n21), .B2(n122), .ZN(n43) );
  AOI22_X1 U40 ( .A1(Q2[2]), .A2(n16), .B1(n43), .B2(n125), .ZN(n64) );
  OAI21_X1 U41 ( .B1(Q2[3]), .B2(n64), .A(n17), .ZN(n132) );
  AOI22_X1 U44 ( .A1(Q2[0]), .A2(accum[16]), .B1(accum[15]), .B2(n121), .ZN(
        n37) );
  AOI22_X1 U45 ( .A1(Q2[1]), .A2(n9), .B1(n37), .B2(n122), .ZN(n48) );
  AOI22_X1 U46 ( .A1(Q2[2]), .A2(n10), .B1(n48), .B2(n125), .ZN(n70) );
  OAI211_X1 U47 ( .C1(Q2[3]), .C2(n70), .A(n11), .B(n17), .ZN(n12) );
  OAI21_X1 U50 ( .B1(Q2[3]), .B2(n23), .A(n17), .ZN(n79) );
  OAI21_X1 U53 ( .B1(Q2[3]), .B2(n39), .A(n17), .ZN(n86) );
  OAI21_X1 U56 ( .B1(Q2[3]), .B2(n44), .A(n17), .ZN(n93) );
  AOI22_X1 U62 ( .A1(Q2[0]), .A2(accum[15]), .B1(accum[14]), .B2(n121), .ZN(
        n42) );
  AOI22_X1 U63 ( .A1(Q2[1]), .A2(n21), .B1(n42), .B2(n122), .ZN(n53) );
  AOI22_X1 U64 ( .A1(Q2[2]), .A2(n22), .B1(n53), .B2(n125), .ZN(n78) );
  AOI22_X1 U71 ( .A1(Q2[0]), .A2(accum[14]), .B1(accum[13]), .B2(n121), .ZN(
        n47) );
  AOI22_X1 U72 ( .A1(Q2[1]), .A2(n37), .B1(n47), .B2(n122), .ZN(n58) );
  AOI22_X1 U73 ( .A1(Q2[2]), .A2(n38), .B1(n58), .B2(n125), .ZN(n85) );
  AOI22_X1 U77 ( .A1(Q2[0]), .A2(accum[13]), .B1(accum[12]), .B2(n121), .ZN(
        n52) );
  AOI22_X1 U78 ( .A1(Q2[1]), .A2(n42), .B1(n52), .B2(n122), .ZN(n63) );
  AOI22_X1 U79 ( .A1(Q2[2]), .A2(n43), .B1(n63), .B2(n125), .ZN(n92) );
  AOI22_X1 U83 ( .A1(Q2[0]), .A2(accum[12]), .B1(accum[11]), .B2(n121), .ZN(
        n57) );
  AOI22_X1 U84 ( .A1(Q2[1]), .A2(n47), .B1(n57), .B2(n122), .ZN(n68) );
  AOI22_X1 U85 ( .A1(Q2[2]), .A2(n48), .B1(n68), .B2(n125), .ZN(n100) );
  AOI22_X1 U89 ( .A1(Q2[0]), .A2(accum[11]), .B1(accum[10]), .B2(n121), .ZN(
        n62) );
  AOI22_X1 U90 ( .A1(Q2[1]), .A2(n52), .B1(n62), .B2(n122), .ZN(n76) );
  AOI22_X1 U91 ( .A1(Q2[2]), .A2(n53), .B1(n76), .B2(n125), .ZN(n108) );
  AOI22_X1 U95 ( .A1(Q2[0]), .A2(accum[10]), .B1(accum[9]), .B2(n121), .ZN(n67) );
  AOI22_X1 U96 ( .A1(Q2[1]), .A2(n57), .B1(n67), .B2(n122), .ZN(n83) );
  AOI22_X1 U97 ( .A1(Q2[2]), .A2(n58), .B1(n83), .B2(n125), .ZN(n117) );
  AOI22_X1 U101 ( .A1(Q2[0]), .A2(accum[9]), .B1(accum[8]), .B2(n121), .ZN(n75) );
  AOI22_X1 U102 ( .A1(Q2[1]), .A2(n62), .B1(n75), .B2(n122), .ZN(n90) );
  AOI22_X1 U103 ( .A1(Q2[2]), .A2(n63), .B1(n90), .B2(n125), .ZN(n130) );
  AOI22_X1 U107 ( .A1(Q2[0]), .A2(accum[8]), .B1(accum[7]), .B2(n121), .ZN(n82) );
  AOI22_X1 U108 ( .A1(Q2[1]), .A2(n67), .B1(n82), .B2(n122), .ZN(n98) );
  AOI22_X1 U109 ( .A1(Q2[2]), .A2(n68), .B1(n98), .B2(n125), .ZN(n69) );
  AOI22_X1 U113 ( .A1(Q2[0]), .A2(accum[7]), .B1(accum[6]), .B2(n121), .ZN(n89) );
  AOI22_X1 U114 ( .A1(Q2[1]), .A2(n75), .B1(n89), .B2(n122), .ZN(n106) );
  AOI22_X1 U115 ( .A1(Q2[2]), .A2(n76), .B1(n106), .B2(n125), .ZN(n77) );
  AOI22_X1 U116 ( .A1(Q2[3]), .A2(n78), .B1(n77), .B2(n128), .ZN(n80) );
  OAI221_X1 U118 ( .B1(Q2[4]), .B2(n80), .C1(n133), .C2(n79), .A(n131), .ZN(
        n81) );
  AOI22_X1 U120 ( .A1(Q2[0]), .A2(accum[6]), .B1(accum[5]), .B2(n121), .ZN(n96) );
  AOI22_X1 U121 ( .A1(Q2[1]), .A2(n82), .B1(n96), .B2(n122), .ZN(n115) );
  AOI22_X1 U122 ( .A1(Q2[2]), .A2(n83), .B1(n115), .B2(n125), .ZN(n84) );
  AOI22_X1 U123 ( .A1(Q2[3]), .A2(n85), .B1(n84), .B2(n128), .ZN(n87) );
  OAI221_X1 U124 ( .B1(Q2[4]), .B2(n87), .C1(n133), .C2(n86), .A(n131), .ZN(
        n88) );
  AOI22_X1 U126 ( .A1(Q2[0]), .A2(accum[5]), .B1(accum[4]), .B2(n121), .ZN(
        n104) );
  AOI22_X1 U127 ( .A1(Q2[1]), .A2(n89), .B1(n104), .B2(n122), .ZN(n127) );
  AOI22_X1 U128 ( .A1(Q2[2]), .A2(n90), .B1(n127), .B2(n125), .ZN(n91) );
  AOI22_X1 U129 ( .A1(Q2[3]), .A2(n92), .B1(n91), .B2(n128), .ZN(n94) );
  OAI221_X1 U130 ( .B1(Q2[4]), .B2(n94), .C1(n133), .C2(n93), .A(n131), .ZN(
        n95) );
  AOI22_X1 U132 ( .A1(Q2[0]), .A2(accum[4]), .B1(accum[3]), .B2(n121), .ZN(
        n113) );
  AOI22_X1 U133 ( .A1(Q2[1]), .A2(n96), .B1(n113), .B2(n122), .ZN(n97) );
  AOI22_X1 U134 ( .A1(Q2[2]), .A2(n98), .B1(n97), .B2(n125), .ZN(n99) );
  AOI22_X1 U135 ( .A1(Q2[3]), .A2(n100), .B1(n99), .B2(n128), .ZN(n102) );
  OAI221_X1 U136 ( .B1(Q2[4]), .B2(n102), .C1(n133), .C2(n101), .A(n131), .ZN(
        n103) );
  AOI22_X1 U138 ( .A1(Q2[0]), .A2(accum[3]), .B1(accum[2]), .B2(n121), .ZN(
        n124) );
  AOI22_X1 U139 ( .A1(Q2[1]), .A2(n104), .B1(n124), .B2(n122), .ZN(n105) );
  AOI22_X1 U140 ( .A1(Q2[2]), .A2(n106), .B1(n105), .B2(n125), .ZN(n107) );
  AOI22_X1 U141 ( .A1(Q2[3]), .A2(n108), .B1(n107), .B2(n128), .ZN(n110) );
  OAI221_X1 U142 ( .B1(Q2[4]), .B2(n110), .C1(n133), .C2(n109), .A(n131), .ZN(
        n111) );
  AOI22_X1 U144 ( .A1(Q2[0]), .A2(accum[2]), .B1(accum[1]), .B2(n121), .ZN(
        n112) );
  AOI22_X1 U145 ( .A1(Q2[1]), .A2(n113), .B1(n112), .B2(n122), .ZN(n114) );
  AOI22_X1 U146 ( .A1(Q2[2]), .A2(n115), .B1(n114), .B2(n125), .ZN(n116) );
  AOI22_X1 U147 ( .A1(Q2[3]), .A2(n117), .B1(n116), .B2(n128), .ZN(n119) );
  OAI221_X1 U148 ( .B1(Q2[4]), .B2(n119), .C1(n133), .C2(n118), .A(n131), .ZN(
        n120) );
  AOI22_X1 U150 ( .A1(Q2[0]), .A2(accum[1]), .B1(accum[0]), .B2(n121), .ZN(
        n123) );
  AOI22_X1 U151 ( .A1(Q2[1]), .A2(n124), .B1(n123), .B2(n122), .ZN(n126) );
  AOI22_X1 U152 ( .A1(Q2[2]), .A2(n127), .B1(n126), .B2(n125), .ZN(n129) );
  AOI22_X1 U153 ( .A1(Q2[3]), .A2(n130), .B1(n129), .B2(n128), .ZN(n134) );
  OAI221_X1 U154 ( .B1(Q2[4]), .B2(n134), .C1(n133), .C2(n132), .A(n131), .ZN(
        n136) );
  HA_X1 \add_x_1/U25  ( .A(product1[0]), .B(accum[0]), .CO(\add_x_1/n24 ), .S(
        next_accum[0]) );
  FA_X1 \add_x_1/U24  ( .A(product1[1]), .B(accum[1]), .CI(\add_x_1/n24 ), 
        .CO(\add_x_1/n23 ), .S(next_accum[1]) );
  FA_X1 \add_x_1/U23  ( .A(product1[2]), .B(accum[2]), .CI(\add_x_1/n23 ), 
        .CO(\add_x_1/n22 ), .S(next_accum[2]) );
  FA_X1 \add_x_1/U22  ( .A(product1[3]), .B(accum[3]), .CI(\add_x_1/n22 ), 
        .CO(\add_x_1/n21 ), .S(next_accum[3]) );
  FA_X1 \add_x_1/U21  ( .A(product1[4]), .B(accum[4]), .CI(\add_x_1/n21 ), 
        .CO(\add_x_1/n20 ), .S(next_accum[4]) );
  FA_X1 \add_x_1/U20  ( .A(product1[5]), .B(accum[5]), .CI(\add_x_1/n20 ), 
        .CO(\add_x_1/n19 ), .S(next_accum[5]) );
  FA_X1 \add_x_1/U19  ( .A(product1[6]), .B(accum[6]), .CI(\add_x_1/n19 ), 
        .CO(\add_x_1/n18 ), .S(next_accum[6]) );
  FA_X1 \add_x_1/U18  ( .A(product1[7]), .B(accum[7]), .CI(\add_x_1/n18 ), 
        .CO(\add_x_1/n17 ), .S(next_accum[7]) );
  FA_X1 \add_x_1/U17  ( .A(product1[8]), .B(accum[8]), .CI(\add_x_1/n17 ), 
        .CO(\add_x_1/n16 ), .S(next_accum[8]) );
  FA_X1 \add_x_1/U16  ( .A(product1[9]), .B(accum[9]), .CI(\add_x_1/n16 ), 
        .CO(\add_x_1/n15 ), .S(next_accum[9]) );
  FA_X1 \add_x_1/U15  ( .A(product1[10]), .B(accum[10]), .CI(\add_x_1/n15 ), 
        .CO(\add_x_1/n14 ), .S(next_accum[10]) );
  FA_X1 \add_x_1/U14  ( .A(product1[11]), .B(accum[11]), .CI(\add_x_1/n14 ), 
        .CO(\add_x_1/n13 ), .S(next_accum[11]) );
  FA_X1 \add_x_1/U13  ( .A(product1[12]), .B(accum[12]), .CI(\add_x_1/n13 ), 
        .CO(\add_x_1/n12 ), .S(next_accum[12]) );
  FA_X1 \add_x_1/U12  ( .A(product1[13]), .B(accum[13]), .CI(\add_x_1/n12 ), 
        .CO(\add_x_1/n11 ), .S(next_accum[13]) );
  FA_X1 \add_x_1/U11  ( .A(product1[14]), .B(accum[14]), .CI(\add_x_1/n11 ), 
        .CO(\add_x_1/n10 ), .S(next_accum[14]) );
  FA_X1 \add_x_1/U10  ( .A(product1[15]), .B(accum[15]), .CI(\add_x_1/n10 ), 
        .CO(\add_x_1/n9 ), .S(next_accum[15]) );
  FA_X1 \add_x_1/U9  ( .A(product1[16]), .B(accum[16]), .CI(\add_x_1/n9 ), 
        .CO(\add_x_1/n8 ), .S(next_accum[16]) );
  FA_X1 \add_x_1/U8  ( .A(product1[17]), .B(accum[17]), .CI(\add_x_1/n8 ), 
        .CO(\add_x_1/n7 ), .S(next_accum[17]) );
  FA_X1 \add_x_1/U7  ( .A(product1[18]), .B(accum[18]), .CI(\add_x_1/n7 ), 
        .CO(\add_x_1/n6 ), .S(next_accum[18]) );
  FA_X1 \add_x_1/U6  ( .A(product1[19]), .B(accum[19]), .CI(\add_x_1/n6 ), 
        .CO(\add_x_1/n5 ), .S(next_accum[19]) );
  FA_X1 \add_x_1/U5  ( .A(product1[20]), .B(accum[20]), .CI(\add_x_1/n5 ), 
        .CO(\add_x_1/n4 ), .S(next_accum[20]) );
  FA_X1 \add_x_1/U4  ( .A(product1[21]), .B(accum[21]), .CI(\add_x_1/n4 ), 
        .CO(\add_x_1/n3 ), .S(next_accum[21]) );
  FA_X1 \add_x_1/U3  ( .A(product1[22]), .B(accum[22]), .CI(\add_x_1/n3 ), 
        .CO(\add_x_1/n2 ), .S(next_accum[22]) );
  XOR2_X1 \add_x_1/U1  ( .A(\add_x_1/n2 ), .B(\add_x_1/n1 ), .Z(next_accum[23]) );
  AOI221_X1 U104 ( .B1(Q2[3]), .B2(n64), .C1(n128), .C2(n130), .A(Q2[4]), .ZN(
        n65) );
  AOI221_X1 U74 ( .B1(Q2[3]), .B2(n39), .C1(n128), .C2(n85), .A(Q2[4]), .ZN(
        n40) );
  AOI221_X1 U80 ( .B1(Q2[3]), .B2(n44), .C1(n128), .C2(n92), .A(Q2[4]), .ZN(
        n45) );
  AOI221_X1 U86 ( .B1(Q2[3]), .B2(n49), .C1(n128), .C2(n100), .A(Q2[4]), .ZN(
        n50) );
  AOI221_X1 U92 ( .B1(Q2[3]), .B2(n54), .C1(n128), .C2(n108), .A(Q2[4]), .ZN(
        n55) );
  AOI221_X1 U98 ( .B1(Q2[3]), .B2(n59), .C1(n128), .C2(n117), .A(Q2[4]), .ZN(
        n60) );
  AOI221_X1 U65 ( .B1(Q2[3]), .B2(n23), .C1(n128), .C2(n78), .A(Q2[4]), .ZN(
        n24) );
  AOI221_X1 U110 ( .B1(Q2[3]), .B2(n70), .C1(n128), .C2(n69), .A(Q2[4]), .ZN(
        n72) );
  NOR2_X1 U5 ( .A1(Q2[6]), .A2(Q2[5]), .ZN(n131) );
  INV_X1 U14 ( .A(N24), .ZN(n33) );
  INV_X1 U117 ( .A(Q2[4]), .ZN(n133) );
  OR4_X1 U157 ( .A1(n79), .A2(n86), .A3(n93), .A4(n12), .ZN(n156) );
  INV_X1 U158 ( .A(n131), .ZN(n1) );
  INV_X1 U159 ( .A(n12), .ZN(n158) );
  INV_X1 U160 ( .A(n11), .ZN(n159) );
  OAI21_X1 U161 ( .B1(n101), .B2(n159), .A(n18), .ZN(n164) );
  OAI21_X1 U162 ( .B1(n118), .B2(n159), .A(n18), .ZN(n163) );
  NOR2_X1 U163 ( .A1(n109), .A2(n159), .ZN(n157) );
  NOR4_X1 U164 ( .A1(n158), .A2(n164), .A3(n163), .A4(n157), .ZN(n162) );
  NAND3_X1 U165 ( .A1(n79), .A2(n86), .A3(n93), .ZN(n160) );
  OAI21_X1 U166 ( .B1(n132), .B2(n159), .A(n18), .ZN(n165) );
  AOI21_X1 U167 ( .B1(n11), .B2(n160), .A(n165), .ZN(n161) );
  AOI21_X1 U168 ( .B1(n162), .B2(n161), .A(n33), .ZN(n181) );
  NOR2_X1 U169 ( .A1(n181), .A2(n1), .ZN(n178) );
  INV_X1 U170 ( .A(n178), .ZN(n169) );
  OAI21_X1 U171 ( .B1(n109), .B2(n156), .A(n18), .ZN(n166) );
  NAND4_X1 U172 ( .A1(n166), .A2(n165), .A3(n164), .A4(n163), .ZN(n168) );
  INV_X1 U173 ( .A(n33), .ZN(n167) );
  AOI22_X1 U174 ( .A1(n33), .A2(n168), .B1(n1), .B2(n167), .ZN(n180) );
  OAI21_X1 U175 ( .B1(n11), .B2(n169), .A(n180), .ZN(n177) );
  AOI21_X1 U176 ( .B1(n178), .B2(n72), .A(n177), .ZN(n170) );
  INV_X1 U177 ( .A(n170), .ZN(out[7]) );
  AOI21_X1 U178 ( .B1(n178), .B2(n24), .A(n177), .ZN(n171) );
  INV_X1 U179 ( .A(n171), .ZN(out[14]) );
  AOI21_X1 U180 ( .B1(n178), .B2(n60), .A(n177), .ZN(n172) );
  INV_X1 U181 ( .A(n172), .ZN(out[9]) );
  AOI21_X1 U182 ( .B1(n178), .B2(n55), .A(n177), .ZN(n173) );
  INV_X1 U183 ( .A(n173), .ZN(out[10]) );
  AOI21_X1 U184 ( .B1(n178), .B2(n50), .A(n177), .ZN(n174) );
  INV_X1 U185 ( .A(n174), .ZN(out[11]) );
  AOI21_X1 U186 ( .B1(n178), .B2(n45), .A(n177), .ZN(n175) );
  INV_X1 U187 ( .A(n175), .ZN(out[12]) );
  AOI21_X1 U188 ( .B1(n178), .B2(n40), .A(n177), .ZN(n176) );
  INV_X1 U189 ( .A(n176), .ZN(out[13]) );
  AOI21_X1 U190 ( .B1(n178), .B2(n65), .A(n177), .ZN(n179) );
  INV_X1 U191 ( .A(n179), .ZN(out[8]) );
  OAI21_X1 U193 ( .B1(n181), .B2(n136), .A(n180), .ZN(out[0]) );
  OAI21_X1 U194 ( .B1(n181), .B2(n120), .A(n180), .ZN(out[1]) );
  OAI21_X1 U195 ( .B1(n181), .B2(n111), .A(n180), .ZN(out[2]) );
  OAI21_X1 U196 ( .B1(n181), .B2(n103), .A(n180), .ZN(out[3]) );
  OAI21_X1 U197 ( .B1(n181), .B2(n95), .A(n180), .ZN(out[4]) );
  OAI21_X1 U198 ( .B1(n181), .B2(n88), .A(n180), .ZN(out[5]) );
  OAI21_X1 U199 ( .B1(n181), .B2(n81), .A(n180), .ZN(out[6]) );
  NOR2_X1 U200 ( .A1(n33), .A2(n125), .ZN(n182) );
  AOI21_X1 U201 ( .B1(n125), .B2(n16), .A(n182), .ZN(n44) );
  AOI21_X1 U202 ( .B1(n125), .B2(n14), .A(n182), .ZN(n39) );
  AOI21_X1 U203 ( .B1(n122), .B2(n3), .A(n2), .ZN(n13) );
  AOI21_X1 U204 ( .B1(n125), .B2(n13), .A(n182), .ZN(n23) );
  AOI21_X1 U205 ( .B1(n125), .B2(n10), .A(n182), .ZN(n49) );
  INV_X1 U206 ( .A(Q2[3]), .ZN(n128) );
  INV_X1 U207 ( .A(Q2[2]), .ZN(n125) );
  INV_X1 U208 ( .A(Q2[1]), .ZN(n122) );
  INV_X1 U209 ( .A(Q2[0]), .ZN(n121) );
  XOR2_X1 U210 ( .A(N24), .B(product1[23]), .Z(\add_x_1/n1 ) );
endmodule

