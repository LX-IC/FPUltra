module fcmp (
    input  [31:0] op1,
    input  [31:0] op2,
    output [31:0] max
);
    //s: sign, e: exponent, m: mantissa
    wire        op1_s = op1[31];
    wire [ 7:0] op1_e = op1[30:23];
    wire [22:0] op1_m = op1[22:0];

    wire        op2_s = op2[31];
    wire [ 7:0] op2_e = op2[30:23];
    wire [22:0] op2_m = op2[22:0];
    
    wire op1_e_op2 = (op1 == op2);//op1 == op2

    //sign comparison
    wire op1_s_l_op2_s = (~op1_s) & op2_s;//op1_s > op2_s, op1_s: +, op2_s: -
    wire op1_s_e_op2_s = (op1_s == op2_s);//op1_s == op2_s

    //exponent comparison
    wire op1_e_l_op2_e = (op1_e > op2_e) ? 1 : 0;//op1_e > op2_e
    wire op1_e_s_op2_e = (op1_e < op2_e) ? 1 : 0;//op1_e < op2_e
    wire op1_e_e_op2_e = (op1_e == op2_e);//op1_e == op2_e

    //mantissa comparison
    wire op1_m_l_op2_m = (op1_m > op2_m) ? 1 : 0;//op1_m > op2_m
    wire op1_m_s_op2_m = (op1_m < op2_m) ? 1 : 0;//op1_m < op2_m
    
    //conditions to output op1
    wire condition =     op1_e_op2                                                              //op1 == op2   
                    | ((~op1_e_op2) & op1_s_l_op2_s)                                            //op1 != op2, op1_s > op2_s, op1_s: +, op2_s: -
                    | ((~op1_e_op2) & op1_s_e_op2_s & (~op1_s) & op1_e_l_op2_e)                 //op1 != op2, op1_s == op2_s: +, op1_e > op2_e
                    | ((~op1_e_op2) & op1_s_e_op2_s & (~op1_s) & op1_e_e_op2_e & op1_m_l_op2_m) //op1 != op2, op1_s == op2_s: +, op1_e == op2_e, op1_m > op2_m
                    | ((~op1_e_op2) & op1_s_e_op2_s & ( op1_s) & op1_e_s_op2_e)                 //op1 != op2, op1_s == op2_s: -, op1_e < op2_e
                    | ((~op1_e_op2) & op1_s_e_op2_s & ( op1_s) & op1_e_e_op2_e & op1_m_s_op2_m);//op1 != op2, op1_s == op2_s: -, op1_e == op2_e, op1_m < op2_m

    //output max one
    assign max = condition ? op1 : op2;
endmodule
