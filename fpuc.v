module fpuc (
    input  wire [ 4:0] mod,
    input  wire [31:0] op1,
    input  wire [31:0] op2,
    input  wire [31:0] op3,
    output wire [31:0] out,
    output wire        ovf
);
    wire FMADDS   = (mod == 5'd3);
    wire FMSUBS   = (mod == 5'd4);
    wire FNMSUBS  = (mod == 5'd5);
    wire FNMADDS  = (mod == 5'd6);
    wire FADDS    = (mod == 5'd7);
    wire FSUBS    = (mod == 5'd8);
    wire FMULS    = (mod == 5'd9);

    wire [31:0] fmul_result;
    wire fmul_ovf;

    wire [31:0] faddsub_result;
    wire faddsub_ovf;

    fmul fmul0(
        .op1(op1),
        .op2(op2),
        .out(fmul_result),
        .ovf(fmul_ovf)
    );

    wire [31:0] faddsub_op1 = (FMADDS | FMSUBS | FNMSUBS | FNMADDS | FMULS) ? fmul_result : op1;
    wire [31:0] faddsub_op2 = (FADDS | FSUBS) ? op2 : op3;

    wire is_sub = FMSUBS | FNMSUBS | FSUBS;

    faddsub faddsub0(
        .op1(faddsub_op1),
        .op2(faddsub_op2),
        .is_sub(is_sub),
        .out(faddsub_result),
        .ovf(faddsub_ovf)
    );

    wire sign_negate = FNMSUBS | FNMADDS;
    wire [31:0] final_result = sign_negate ? {~faddsub_result[31], faddsub_result[30:0]} : faddsub_result;

    assign out = FMULS ? fmul_result : final_result;

    assign ovf = FMULS ? fmul_ovf : ((FADDS | FSUBS) ? faddsub_ovf : (fmul_ovf | faddsub_ovf));
endmodule