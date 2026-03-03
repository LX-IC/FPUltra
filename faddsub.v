module faddsub (
    input  wire [31:0] op1,
    input  wire [31:0] op2,
    input  wire     is_sub,//0: add, 1: sub
    output wire [31:0] out,
    output wire        ovf
);
    //s: sign, e: exponent, m: mantissa
    wire        op1_s = op1[31];
    wire [ 7:0] op1_e = op1[30:23];
    wire [23:0] op1_m = {1'b1, op1[22:0]};

    wire        op2_s = is_sub ? ~op2[31] : op2[31];//-op2=+(-op2)
    wire [ 7:0] op2_e = op2[30:23];
    wire [23:0] op2_m = {1'b1, op2[22:0]};

    wire larger = (op1_e > op2_e) ? 1 : (((op1_e == op2_e) && (op1_m > op2_m)) ? 1 : 0);

    //l: larger, s: smaller
    wire        l_s = larger ? op1_s : op2_s;
    wire        s_s = larger ? op2_s : op1_s;
    wire [ 7:0] l_e = larger ? op1_e : op2_e;
    wire [ 7:0] s_e = larger ? op2_e : op1_e;
    wire [23:0] l_m = larger ? op1_m : op2_m;
    wire [23:0] s_m = larger ? op2_m : op1_m;

    //match exponents
    wire [ 7:0] diff      = l_e - s_e;
    wire [ 4:0] diff_e    = (diff > 5'd24) ? 5'd24 : diff;//0 <= diff <= 24
    wire [23:0] s_m_shift = s_m >> diff_e;

    //l_s != s_s: sub, l_s = s_s: add
    wire [24:0] m_result = (l_s ^ s_s) ? l_m - s_m_shift : l_m + s_m_shift;
    wire carry           = m_result[24];//carry bit

    //IEEE 754 normalization
    wire [ 4:0] m_shift;
    LZC24bit lzc(m_result[23:0], m_shift);
    wire [47:0] m_result_shift = m_result[23:0] << m_shift;
    wire [22:0] m_out = carry ? m_result[23:1] : m_result_shift[22:0];//if carry = 1, m_result don't require shifting

    wire [ 8:0] e_shift = l_e - m_shift;
    wire [ 8:0] e_carry = l_e + 1;
    wire [ 7:0] e_out   = (carry && e_carry[8]) ? 8'b11111111  :                //carry = 1, but exponent overflow, infinity
                          (carry                ? e_carry[7:0] :                //carry = 1, but exponent is normal
                          (e_shift[8]           ? 8'b00000000  : e_shift[7:0]));//carry = 0, but exponent underflow, unnormalized

    //output result
    assign out =  (~(|e_out)) ? {l_s, 31'b0}        :                           //e_out = 8'b00000000, out = {l_s, 31'b0},    simplified m = 0, unnormalized is 0
                  ((&e_out)   ? {l_s, e_out, 23'b0} : {l_s, e_out, m_out});     //e_out = 8'b11111111, out = {l_s, infinity}, simplified m = 0, NaN is infinity

    //overflow
    assign ovf = (~(&op1_e) && ~(&op2_e) && (&e_out)) ? 1 : 0;//op1_e != 8'b11111111, op2_e != 8'b11111111, but e_out = 8'b11111111, ovf = 1
endmodule

//Leading Zero Counter
module LZC24bit (
    input  wire [23:0] op,
    output wire [ 4:0] count
);
    assign count =
    op[23] ?  0 :
    op[22] ?  1 :
    op[21] ?  2 :
    op[20] ?  3 :
    op[19] ?  4 :
    op[18] ?  5 :
    op[17] ?  6 :
    op[16] ?  7 :
    op[15] ?  8 :
    op[14] ?  9 :
    op[13] ? 10 :
    op[12] ? 11 :
    op[11] ? 12 :
    op[10] ? 13 :
    op[ 9] ? 14 :
    op[ 8] ? 15 :
    op[ 7] ? 16 :
    op[ 6] ? 17 :
    op[ 5] ? 18 :
    op[ 4] ? 19 :
    op[ 3] ? 20 :
    op[ 2] ? 21 :
    op[ 1] ? 22 :
    op[ 0] ? 23 : 24;
endmodule
