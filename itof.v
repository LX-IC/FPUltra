module itof (
    input  wire [ 4:0] mod,
    input  wire [31:0] op1,
    output wire [31:0] out
);
    wire FCVTSW  = (mod == 5'd24);
    wire FCVTSWU = (mod == 5'd25);
    
    wire [ 5:0] lzc_result;

    wire op1_s = FCVTSW ? op1[31] : 0;//FCVTSW==1, op1[31]==1, op1_s==1, others, op1_s==0
    wire [31:0] op1_av = (FCVTSW && op1_s) ? (~op1 + 1) : op1;
    //|op1|, for (FCVTSW && op1_s), the special value 32'h80000000 has been resolved in out, other (~op1 + 1), op1_av[31]==0
    //for FCVTSW==1, op1_s==0, op1_av[31]==0, but for FCVTSWU==1, op1_av[31] may be 1

    LZC32bit lzc(op1_av, lzc_result);

    wire [ 5:0] shift = (lzc_result > 7) ? (lzc_result - 8) : (8 - lzc_result);////lzc_result==8 don't require shifting, 8=32-24

    //left shifting
    wire [22:0] op1_m_l_shift = op1_av << shift;

    //right shifting
    wire [23:0] op1_m_r_shift = op1_av >> (shift - 1);//keep the last bit to determine the rounding
    wire guard = op1_m_r_shift[0];//last bit
    wire [23:0] op1_m_r_final = (op1_m_r_shift >> 1) + guard;//01.1... to 10, 01.0... to 01

    //choose exponent
    wire [ 7:0] op1_final = 8'd158 - lzc_result;//127+31-lzc_result
    wire [ 7:0] op1_e = (lzc_result > 7) ? op1_final : (op1_m_r_final[23] ? (op1_final + 1) : op1_final);

    //choose mantissa
    wire [22:0] op1_m = (lzc_result > 7) ? op1_m_l_shift : op1_m_r_final[22:0];

    //output result
    assign out =  (op1 == 32'b0)                   ? 32'b0        : 
                 ((op1 == 32'h80000000) && FCVTSW) ? 32'hcf000000 : {op1_s, op1_e, op1_m};
endmodule

//Leading Zero Counter
module LZC32bit (
    input  wire [31:0] op,
    output wire [ 5:0] count
);
    assign count =
    op[31] ?  0 :
    op[30] ?  1 :
    op[29] ?  2 :
    op[28] ?  3 :
    op[27] ?  4 :
    op[26] ?  5 :
    op[25] ?  6 :
    op[24] ?  7 :
    op[23] ?  8 :
    op[22] ?  9 :
    op[21] ? 10 :
    op[20] ? 11 :
    op[19] ? 12 :
    op[18] ? 13 :
    op[17] ? 14 :
    op[16] ? 15 :
    op[15] ? 16 :
    op[14] ? 17 :
    op[13] ? 18 :
    op[12] ? 19 :
    op[11] ? 20 :
    op[10] ? 21 :
    op[ 9] ? 22 :
    op[ 8] ? 23 :
    op[ 7] ? 24 :
    op[ 6] ? 25 :
    op[ 5] ? 26 :
    op[ 4] ? 27 :
    op[ 3] ? 28 :
    op[ 2] ? 29 :
    op[ 1] ? 30 :
    op[ 0] ? 31 : 32;
endmodule
