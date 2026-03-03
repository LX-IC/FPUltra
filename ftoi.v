module ftoi (
    input  wire [ 4:0] mod,
    input  wire [31:0] op1,
    output wire [31:0] out
);
    wire FCVTWS  = (mod == 5'd17);
    wire FCVTWUS = (mod == 5'd18);

    //s: sign, e: exponent, m: mantissa
    wire        op1_s = op1[31];
    wire [ 7:0] op1_e = op1[30:23];
    wire [23:0] op1_m = {1'b1, op1[22:0]};

    wire [ 7:0] shift = (op1_e > 8'd149) ? (op1_e - 8'd150) : (8'd150 - op1_e);//e==8'd150 don't require shifting, 150=23+127

    //left shifting
    wire [31:0] op1_m_l_shift = op1_m << shift;

    //right shifting
    wire [31:0] op1_m_r_shift = op1_m >> (shift - 1);//keep the last bit to determine the rounding
    wire guard = op1_m_r_shift[0];//last bit
    wire [31:0] op1_m_r_final = (op1_m_r_shift >> 1) + guard;//01.1... to 10, 01.0... to 01

    //op1_s==0
    wire [31:0] out_pos = ( op1_e < 8'd126)             ? 32'b0         ://150-125=25, op1_m_r_shift=0
                          ((op1_e > 8'd157) && FCVTWS ) ? 32'h7fffffff  ://158-150=8,op1_m_l_shift overflow to op1_m_l_shift[31], op1_m_l_shift[31] is sign
                          ((op1_e > 8'd158) && FCVTWUS) ? 32'hffffffff  ://159-150=9,op1_m_l_shift overflow
                          ( op1_e > 8'd149)             ? op1_m_l_shift : op1_m_r_final;//FCVTWS: 0<=out_pos<=32'h7fffffff FCVTWUS: 0<=out_pos<=32'hffffffff

    //op1_s==1
    wire [31:0] out_neg = FCVTWS ? (~out_pos + 1) : 0;
    //complement representation of negative number
    //wire [31:0] out_neg = ~out_pos + 1;
    //is the same as 
    //wire [31:0] out_neg = (b_pos == 0) ? 0 : {1'b1, ~b_pos[30:0] + 1};
    //why not wire [31:0] out_neg = {1'b1, ~b_pos[30:0] + 1}; because it isn't allowed to appear -0 for int32

    //output result
    assign out = op1_s ? out_neg : out_pos;
endmodule
