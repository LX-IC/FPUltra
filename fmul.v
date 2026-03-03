module fmul (
    input  wire [31:0] op1,
    input  wire [31:0] op2,
    output wire [31:0] out,
    output wire        ovf
);
    //s: sign, e: exponent, m: mantissa
    wire        op1_s = op1[31];
    wire [ 7:0] op1_e = op1[30:23];
    wire [23:0] op1_m = {1'b1, op1[22:0]};

    wire        op2_s = op2[31];
    wire [ 7:0] op2_e = op2[30:23];
    wire [23:0] op2_m = {1'b1, op2[22:0]};

    //sign result
    wire s_out = op1_s ^ op2_s;//0*1=1*0=1, 0*0=1*1=0

    //exponent result
    wire [ 9:0] e_add = op1_e + op2_e - 9'd127;//0 <= op1_e + op2_e <= 510, -127 <= e_add <= 383, but in IEEE 754, 0 <= e_add <= 255 
    wire [ 9:0] e_shift = e_add + 1;

    wire underflow = (e_add[9] || ~(|op1_e) || ~(|op2_e)) ? 1 : 0;//if e_add < 0 or op1_e = 0 or op2_e = 0, underflow
    wire overflow  = ((~e_add[9] && e_add[8]) || (&e_add[7:0]) || (&op1_e) || (&op2_e)) ? 1 : 0;//if (e_add[9] = 0 && e_add[8] = 1) or e_add[7:0] = 8'b11111111 or op1_e = 8'b11111111 or op2_e = 8'b11111111, overflow

    //mantissa result
    wire [23:0] frac1 = {1'b0, op1_m[22:0]};//0.f1
    wire [23:0] frac2 = {1'b0, op2_m[22:0]};//0.f2
    wire [23:0] sum_frac = {1'b0, frac1} + {1'b0, frac2};//0.f1 + 0.f2
    wire pre_carry = sum_frac[23];//if 0.f1 + 0.f2 = 1.f >= 1, pre_carry = 1, e_add + 1

    wire [23:0] correction = pre_carry ? 24'b0_00001010000000000000000 : 24'b0_00010100000000000000000;//if pre_carry = 1, correction = c/2, else correction = c
    wire [23:0] sum_frac_corrected = {1'b0, sum_frac[22:0]} + correction;
    wire carry = sum_frac_corrected[23];

    wire [ 9:0] e_shift_t = e_shift + 1;

    wire [ 7:0] e_out = underflow ? 8'b00000000  :
                        overflow  ? 8'b11111111  :
                        pre_carry ? e_shift[7:0] : (carry ? e_shift[7:0] : e_add[7:0]);//if 0.f1 + 0.f2 = 1.f >= 1, carry = 1, e_add + 1

    wire [22:0] m_out = (underflow || ovf) ? 23'b0 : ((pre_carry && carry) ? sum_frac[22:0] : sum_frac_corrected[22:0]);//if underflow or overflow, simplified m = 0

    //output result
	assign out = {s_out, e_out, m_out};
	
	//overflow
    assign ovf = overflow || (pre_carry && (&e_shift[7:0])) || (~pre_carry && carry && (&e_shift[7:0]));
endmodule
