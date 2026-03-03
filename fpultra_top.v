module fpultra_top (
    // System
    input                            fpu_clk             ,
    input                            fpu_rst_n	         ,
    output                           fpu_active	         ,
    output                           fpu_mem_holdup	     ,
    // output                        fpu_rsp_err_irq     ,
    // Control cmd_req
    input                            fpu_req_valid       ,
    output                           fpu_req_ready       ,
    input [31:0]                     fpu_req_inst        ,
    input [31:0]                     fpu_req_rs1         ,
    input [31:0]                     fpu_req_rs2         ,
    input [31:0]                     fpu_req_rs3         ,
    // Control cmd_rsp
    output                           fpu_rsp_valid       ,
    input                            fpu_rsp_ready       ,
    output reg [31:0]                fpu_rsp_rdat        ,
    output                           fpu_rsp_err    	 ,
    // Memory lsu_req
    output                           fpu_icb_cmd_valid   ,
    input                            fpu_icb_cmd_ready   ,
    output reg [31:0]                fpu_icb_cmd_addr    ,
    output reg                       fpu_icb_cmd_read    ,
    output reg [31:0]                fpu_icb_cmd_wdata   ,
    // output [31:0]                 fpu_icb_cmd_wmask   ,
    output [1:0]                     fpu_icb_cmd_size    ,
    // Memory lsu_rsp
    input                            fpu_icb_rsp_valid   ,
    output                           fpu_icb_rsp_ready   ,
    input [31:0]                     fpu_icb_rsp_rdata   ,
    input                            fpu_icb_rsp_err     ,
    output reg [31:0]                fmadd_out
);
    ////////////////////////////////////////////////////////////
    // IDU
    ////////////////////////////////////////////////////////////
    //RV16F
    wire [1:0] opcode_16    = {2{fpu_req_valid}} & fpu_req_inst[1:0];
    wire [2:0] rv16_func3   = {3{fpu_req_valid}} & fpu_req_inst[15:13];
    //RV32F
    wire [4:0] rv32_rs2     = {5{fpu_req_valid}} & fpu_req_inst[24:20];
    wire [6:0] opcode_32    = {7{fpu_req_valid}} & fpu_req_inst[6:0];
    wire [2:0] rv32_func3   = {3{fpu_req_valid}} & fpu_req_inst[14:12];
    wire [6:0] rv32_func7   = {7{fpu_req_valid}} & fpu_req_inst[31:25];

    wire rv32_rs2_00000     = (rv32_rs2 == 5'b00000);
    wire rv32_rs2_00001     = (rv32_rs2 == 5'b00001);

    wire opcode_cflw        = (opcode_16 == 2'b00);
    wire opcode_cfsw        = (opcode_16 == 2'b00);
    wire opcode_cflwsp      = (opcode_16 == 2'b10);
    wire opcode_cfswsp      = (opcode_16 == 2'b10);
    wire opcode_flw         = (opcode_32 == 7'b0000111);
    wire opcode_fsw         = (opcode_32 == 7'b0100111);
    wire opcode_fmadds      = (opcode_32 == 7'b1000011);
    wire opcode_fmsubs      = (opcode_32 == 7'b1000111);
    wire opcode_fnmsubs     = (opcode_32 == 7'b1001011);
    wire opcode_fnmadds     = (opcode_32 == 7'b1001111);
    wire opcode_fadds       = (opcode_32 == 7'b1010011);
    wire opcode_fsubs       = (opcode_32 == 7'b1010011);
    wire opcode_fmuls       = (opcode_32 == 7'b1010011);
    wire opcode_fdivs       = (opcode_32 == 7'b1010011);
    wire opcode_fsqrts      = (opcode_32 == 7'b1010011);
    wire opcode_fsgnjs      = (opcode_32 == 7'b1010011);
    wire opcode_fsgnjns     = (opcode_32 == 7'b1010011);
    wire opcode_fsgnjxs     = (opcode_32 == 7'b1010011);
    wire opcode_fmins       = (opcode_32 == 7'b1010011);
    wire opcode_fmaxs       = (opcode_32 == 7'b1010011);
    wire opcode_fcvtws      = (opcode_32 == 7'b1010011);
    wire opcode_fcvtwus     = (opcode_32 == 7'b1010011);
    wire opcode_fmvxw       = (opcode_32 == 7'b1010011);
    wire opcode_feqs        = (opcode_32 == 7'b1010011);
    wire opcode_flts        = (opcode_32 == 7'b1010011);
    wire opcode_fles        = (opcode_32 == 7'b1010011);
    wire opcode_fclasss     = (opcode_32 == 7'b1010011);
    wire opcode_fcvtsw      = (opcode_32 == 7'b1010011);
    wire opcode_fcvtswu     = (opcode_32 == 7'b1010011);
    wire opcode_fmvwx       = (opcode_32 == 7'b1010011);

    wire rv16_func3_011     = (rv16_func3 == 3'b011);
    wire rv16_func3_111     = (rv16_func3 == 3'b111);
    wire rv32_func3_000     = (rv32_func3 == 3'b000);
    wire rv32_func3_001     = (rv32_func3 == 3'b001);
    wire rv32_func3_010     = (rv32_func3 == 3'b010);

    wire rv32_func7_0000000 = (rv32_func7 == 7'b0000000);
    wire rv32_func7_0000100 = (rv32_func7 == 7'b0000100);
    wire rv32_func7_0001000 = (rv32_func7 == 7'b0001000);
    wire rv32_func7_0001100 = (rv32_func7 == 7'b0001100);
    wire rv32_func7_0101100 = (rv32_func7 == 7'b0101100);
    wire rv32_func7_0010000 = (rv32_func7 == 7'b0010000);
    wire rv32_func7_0010100 = (rv32_func7 == 7'b0010100);
    wire rv32_func7_1100000 = (rv32_func7 == 7'b1100000);
    wire rv32_func7_1110000 = (rv32_func7 == 7'b1110000);
    wire rv32_func7_1010000 = (rv32_func7 == 7'b1010000);
    wire rv32_func7_1101000 = (rv32_func7 == 7'b1101000);
    wire rv32_func7_1111000 = (rv32_func7 == 7'b1111000);

    ////////////////////////////////////////////////////////////
    // FPU
    ////////////////////////////////////////////////////////////
    wire cflw    = opcode_cflw    & rv16_func3_011;
    wire cfsw    = opcode_cfsw    & rv16_func3_111;
    wire cflwsp  = opcode_cflwsp  & rv16_func3_011;
    wire cfswsp  = opcode_cfswsp  & rv16_func3_111;
    wire flw     = opcode_flw     & rv32_func3_010;
    wire fsw     = opcode_fsw     & rv32_func3_010;
    wire fmadds  = opcode_fmadds;
    wire fmsubs  = opcode_fmsubs;
    wire fnmsubs = opcode_fnmsubs;
    wire fnmadds = opcode_fnmadds;
    wire fadds   = opcode_fadds   & rv32_func7_0000000;
    wire fsubs   = opcode_fsubs   & rv32_func7_0000100;
    wire fmuls   = opcode_fmuls   & rv32_func7_0001000;
    wire fdivs   = opcode_fdivs   & rv32_func7_0001100;
    wire fsqrts  = opcode_fsqrts  & rv32_func7_0101100 & rv32_rs2_00000;
    wire fsgnjs  = opcode_fsgnjs  & rv32_func7_0010000 & rv32_func3_000;
    wire fsgnjns = opcode_fsgnjns & rv32_func7_0010000 & rv32_func3_001;
    wire fsgnjxs = opcode_fsgnjxs & rv32_func7_0010000 & rv32_func3_010;
    wire fmins   = opcode_fmins   & rv32_func7_0010100 & rv32_func3_000;
    wire fmaxs   = opcode_fmaxs   & rv32_func7_0010100 & rv32_func3_001;
    wire fcvtws  = opcode_fcvtws  & rv32_func7_1100000 & rv32_rs2_00000;
    wire fcvtwus = opcode_fcvtwus & rv32_func7_1100000 & rv32_rs2_00001;
    wire fmvxw   = opcode_fmvxw   & rv32_func7_1110000 & rv32_rs2_00000 & rv32_func3_000;
    wire feqs    = opcode_feqs    & rv32_func7_1010000 & rv32_func3_010;
    wire flts    = opcode_flts    & rv32_func7_1010000 & rv32_func3_001;
    wire fles    = opcode_fles    & rv32_func7_1010000 & rv32_func3_000;
    wire fclasss = opcode_fclasss & rv32_func7_1110000 & rv32_rs2_00000 & rv32_func3_001;
    wire fcvtsw  = opcode_fcvtsw  & rv32_func7_1101000 & rv32_rs2_00000;
    wire fcvtswu = opcode_fcvtswu & rv32_func7_1101000 & rv32_rs2_00001;
    wire fmvwx   = opcode_fmvwx   & rv32_func7_1111000 & rv32_rs2_00000 & rv32_func3_000;

    wire rv16_cflw    = cflw;
    wire rv16_cflwsp  = cflwsp;
    wire rv32_flw     = flw;
    wire rv16_cfsw    = cfsw;
    wire rv16_cfswsp  = cfswsp;
    wire rv32_fsw     = fsw;
    wire rv32_fmadds  = fmadds;
    wire rv32_fmsubs  = fmsubs;
    wire rv32_fnmsubs = fnmsubs;
    wire rv32_fnmadds = fnmadds;
    wire rv32_fadds   = fadds;
    wire rv32_fsubs   = fsubs;
    wire rv32_fmuls   = fmuls;
    wire rv32_fdivs   = fdivs;
    wire rv32_fsqrts  = fsqrts;
    wire rv32_fsgnjs  = fsgnjs;
    wire rv32_fsgnjns = fsgnjns;
    wire rv32_fsgnjxs = fsgnjxs;
    wire rv32_fmins   = fmins;
    wire rv32_fmaxs   = fmaxs;
    wire rv32_fcvtws  = fcvtws;
    wire rv32_fcvtwus = fcvtwus;
    wire rv32_fmvxw   = fmvxw;
    wire rv32_feqs    = feqs;
    wire rv32_flts    = flts;
    wire rv32_fles    = fles;
    wire rv32_fclasss = fclasss;
    wire rv32_fcvtsw  = fcvtsw;
    wire rv32_fcvtswu = fcvtswu;
    wire rv32_fmvwx   = fmvwx;

    wire fpu_op = rv16_cflw|rv16_cfsw|rv16_cflwsp|rv16_cfswsp|
                    rv32_flw|rv32_fsw|
                    rv32_fmadds|rv32_fmsubs|rv32_fnmsubs|rv32_fnmadds|
                    rv32_fadds|rv32_fsubs|rv32_fmuls|rv32_fdivs|
                    rv32_fsqrts|
                    rv32_fsgnjs|rv32_fsgnjns|rv32_fsgnjxs|
                    rv32_fmins|rv32_fmaxs|
                    rv32_fcvtws|rv32_fcvtwus|
                    rv32_fmvxw|
                    rv32_feqs|rv32_flts|rv32_fles|
                    rv32_fclasss|
                    rv32_fcvtsw|rv32_fcvtswu|
                    rv32_fmvwx;

    wire fpu_mem_op = rv16_cflw|rv16_cfsw|rv16_cflwsp|rv16_cfswsp|
                        rv32_flw|rv32_fsw;

    ////////////////////////////////////////////////////////////
    // FPU FSM 
    ////////////////////////////////////////////////////////////
    parameter FPU_FSM_WIDTH = 5    ;
    parameter IDLE          = 5'd0 ;
    parameter LW            = 5'd1 ;
    parameter SW            = 5'd2 ;
    parameter FMADDS        = 5'd3 ; 
    parameter FMSUBS        = 5'd4 ; 
    parameter FNMSUBS       = 5'd5 ; 
    parameter FNMADDS       = 5'd6 ; 
    parameter FADDS         = 5'd7 ; 
    parameter FSUBS         = 5'd8 ; 
    parameter FMULS         = 5'd9 ; 
    parameter FDIVS         = 5'd10; 
    parameter FSQRTS        = 5'd11; 
    parameter FSGNJS        = 5'd12; 
    parameter FSGNJNS       = 5'd13; 
    parameter FSGNJXS       = 5'd14; 
    parameter FMINS         = 5'd15; 
    parameter FMAXS         = 5'd16; 
    parameter FCVTWS        = 5'd17; 
    parameter FCVTWUS       = 5'd18; 
    parameter FMVXW         = 5'd19; 
    parameter FEQS          = 5'd20; 
    parameter FLTS          = 5'd21; 
    parameter FLES          = 5'd22; 
    parameter FCLASSS       = 5'd23; 
    parameter FCVTSW        = 5'd24; 
    parameter FCVTSWU       = 5'd25; 
    parameter FMVWX         = 5'd26; 

    wire [FPU_FSM_WIDTH-1:0] state_r             ;
    wire [FPU_FSM_WIDTH-1:0] nxt_state           ;
    wire [FPU_FSM_WIDTH-1:0] state_idle_nxt      ;
    wire [FPU_FSM_WIDTH-1:0] state_lw_nxt        ;
    wire [FPU_FSM_WIDTH-1:0] state_sw_nxt        ;
    wire [FPU_FSM_WIDTH-1:0] state_fmadds_nxt    ;
    wire [FPU_FSM_WIDTH-1:0] state_fmsubs_nxt    ;
    wire [FPU_FSM_WIDTH-1:0] state_fnmsubs_nxt   ;
    wire [FPU_FSM_WIDTH-1:0] state_fnmadds_nxt   ;
    wire [FPU_FSM_WIDTH-1:0] state_fadds_nxt     ;
    wire [FPU_FSM_WIDTH-1:0] state_fsubs_nxt     ;
    wire [FPU_FSM_WIDTH-1:0] state_fmuls_nxt     ;
    wire [FPU_FSM_WIDTH-1:0] state_fdivs_nxt     ;
    wire [FPU_FSM_WIDTH-1:0] state_fsqrts_nxt    ;
    wire [FPU_FSM_WIDTH-1:0] state_fsgnjs_nxt    ;
    wire [FPU_FSM_WIDTH-1:0] state_fsgnjns_nxt   ;
    wire [FPU_FSM_WIDTH-1:0] state_fsgnjxs_nxt   ;
    wire [FPU_FSM_WIDTH-1:0] state_fmins_nxt     ;
    wire [FPU_FSM_WIDTH-1:0] state_fmaxs_nxt     ;
    wire [FPU_FSM_WIDTH-1:0] state_fcvtws_nxt    ;
    wire [FPU_FSM_WIDTH-1:0] state_fcvtwus_nxt   ;
    wire [FPU_FSM_WIDTH-1:0] state_fmvxw_nxt     ;
    wire [FPU_FSM_WIDTH-1:0] state_feqs_nxt      ;
    wire [FPU_FSM_WIDTH-1:0] state_flts_nxt      ;
    wire [FPU_FSM_WIDTH-1:0] state_fles_nxt      ;
    wire [FPU_FSM_WIDTH-1:0] state_fclasss_nxt   ;
    wire [FPU_FSM_WIDTH-1:0] state_fcvtsw_nxt    ;
    wire [FPU_FSM_WIDTH-1:0] state_fcvtswu_nxt   ;
    wire [FPU_FSM_WIDTH-1:0] state_fmvwx_nxt     ;

    wire fpu_req_hsked                           ;
    wire fpu_rsp_hsked                           ;
    wire fpu_icb_rsp_hsked                       ;

    wire state_idle_exit_ena                     ;
    wire state_lw_exit_ena                       ;
    wire state_sw_exit_ena                       ;
    wire state_fmadds_exit_ena                   ;
    wire state_fmsubs_exit_ena                   ;
    wire state_fnmsubs_exit_ena                  ;
    wire state_fnmadds_exit_ena                  ;
    wire state_fadds_exit_ena                    ;
    wire state_fsubs_exit_ena                    ;
    wire state_fmuls_exit_ena                    ;
    wire state_fdivs_exit_ena                    ;
    wire state_fsqrts_exit_ena                   ;
    wire state_fsgnjs_exit_ena                   ;
    wire state_fsgnjns_exit_ena                  ;
    wire state_fsgnjxs_exit_ena                  ;
    wire state_fmins_exit_ena                    ;
    wire state_fmaxs_exit_ena                    ;
    wire state_fcvtws_exit_ena                   ;
    wire state_fcvtwus_exit_ena                  ;
    wire state_fmvxw_exit_ena                    ;
    wire state_feqs_exit_ena                     ;
    wire state_flts_exit_ena                     ;
    wire state_fles_exit_ena                     ;
    wire state_fclasss_exit_ena                  ;
    wire state_fcvtsw_exit_ena                   ;
    wire state_fcvtswu_exit_ena                  ;
    wire state_fmvwx_exit_ena                    ;
    wire state_ena                               ;

    wire state_is_idle     = (state_r == IDLE   );
    wire state_is_lw       = (state_r == LW     );
    wire state_is_sw       = (state_r == SW     );
    wire state_is_fmadds   = (state_r == FMADDS );
    wire state_is_fmsubs   = (state_r == FMSUBS );
    wire state_is_fnmsubs  = (state_r == FNMSUBS);
    wire state_is_fnmadds  = (state_r == FNMADDS);
    wire state_is_fadds    = (state_r == FADDS  );
    wire state_is_fsubs    = (state_r == FSUBS  );
    wire state_is_fmuls    = (state_r == FMULS  );
    wire state_is_fdivs    = (state_r == FDIVS  );
    wire state_is_fsqrts   = (state_r == FSQRTS );
    wire state_is_fsgnjs   = (state_r == FSGNJS );
    wire state_is_fsgnjns  = (state_r == FSGNJNS);
    wire state_is_fsgnjxs  = (state_r == FSGNJXS);
    wire state_is_fmins    = (state_r == FMINS  );
    wire state_is_fmaxs    = (state_r == FMAXS  ); 
    wire state_is_fcvtws   = (state_r == FCVTWS );
    wire state_is_fcvtwus  = (state_r == FCVTWUS);
    wire state_is_fmvxw    = (state_r == FMVXW  );
    wire state_is_feqs     = (state_r == FEQS   );
    wire state_is_flts     = (state_r == FLTS   );
    wire state_is_fles     = (state_r == FLES   );
    wire state_is_fclasss  = (state_r == FCLASSS);
    wire state_is_fcvtsw   = (state_r == FCVTSW );
    wire state_is_fcvtswu  = (state_r == FCVTSWU);
    wire state_is_fmvwx    = (state_r == FMVWX  );

    assign state_idle_exit_ena = state_is_idle & fpu_req_hsked & fpu_op;

    assign state_idle_nxt = (rv16_cflw|rv16_cflwsp|rv32_flw)    ? LW      : 
                            (rv16_cfsw|rv16_cfswsp|rv32_fsw)    ? SW      :
                            rv32_fmadds                         ? FMADDS  :
                            rv32_fmsubs                         ? FMSUBS  :
                            rv32_fnmsubs                        ? FNMSUBS :
                            rv32_fnmadds                        ? FNMADDS :
                            rv32_fadds                          ? FADDS   :
                            rv32_fsubs                          ? FSUBS   :
                            rv32_fmuls                          ? FMULS   :
                            rv32_fdivs                          ? FDIVS   :
                            rv32_fsqrts                         ? FSQRTS  :
                            rv32_fsgnjs                         ? FSGNJS  :
                            rv32_fsgnjns                        ? FSGNJNS :
                            rv32_fsgnjxs                        ? FSGNJXS :
                            rv32_fmins                          ? FMINS   :
                            rv32_fmaxs                          ? FMAXS   :
                            rv32_fcvtws                         ? FCVTWS  :
                            rv32_fcvtwus                        ? FCVTWUS :
                            rv32_fmvxw                          ? FMVXW   :
                            rv32_feqs                           ? FEQS    :
                            rv32_flts                           ? FLTS    :
                            rv32_fles                           ? FLES    :
                            rv32_fclasss                        ? FCLASSS :
                            rv32_fcvtsw                         ? FCVTSW  :
                            rv32_fcvtswu                        ? FCVTSWU :
                            rv32_fmvwx                          ? FMVWX   : IDLE;

    wire lw_icb_rsp_hsked_last ;
    wire sw_icb_rsp_hsked_last ;
    wire fmadds_rsp_hsked_last ;
    wire fmsubs_rsp_hsked_last ;
    wire fnmsubs_rsp_hsked_last;
    wire fnmadds_rsp_hsked_last;
    wire fadds_rsp_hsked_last  ;
    wire fsubs_rsp_hsked_last  ;
    wire fmuls_rsp_hsked_last  ;
    wire fdivs_rsp_hsked_last  ;
    wire fsqrts_rsp_hsked_last ;
    wire fsgnjs_rsp_hsked_last ;
    wire fsgnjns_rsp_hsked_last;
    wire fsgnjxs_rsp_hsked_last;
    wire fmins_rsp_hsked_last  ;
    wire fmaxs_rsp_hsked_last  ;
    wire fcvtws_rsp_hsked_last ;
    wire fcvtwus_rsp_hsked_last;
    wire fmvxw_rsp_hsked_last  ;
    wire feqs_rsp_hsked_last   ;
    wire flts_rsp_hsked_last   ;
    wire fles_rsp_hsked_last   ;
    wire fclasss_rsp_hsked_last;
    wire fcvtsw_rsp_hsked_last ;
    wire fcvtswu_rsp_hsked_last;
    wire fmvwx_rsp_hsked_last  ;

    assign state_lw_exit_ena      = state_is_lw      & lw_icb_rsp_hsked_last ;
    assign state_sw_exit_ena      = state_is_sw      & sw_icb_rsp_hsked_last ;
    assign state_fmadds_exit_ena  = state_is_fmadds  & fmadds_rsp_hsked_last ; 
    assign state_fmsubs_exit_ena  = state_is_fmsubs  & fmsubs_rsp_hsked_last ; 
    assign state_fnmsubs_exit_ena = state_is_fnmsubs & fnmsubs_rsp_hsked_last;
    assign state_fnmadds_exit_ena = state_is_fnmadds & fnmadds_rsp_hsked_last; 
    assign state_fadds_exit_ena   = state_is_fadds   & fadds_rsp_hsked_last  ; 
    assign state_fsubs_exit_ena   = state_is_fsubs   & fsubs_rsp_hsked_last  ; 
    assign state_fmuls_exit_ena   = state_is_fmuls   & fmuls_rsp_hsked_last  ;
    assign state_fdivs_exit_ena   = state_is_fdivs   & fdivs_rsp_hsked_last  ; 
    assign state_fsqrts_exit_ena  = state_is_fsqrts  & fsqrts_rsp_hsked_last ; 
    assign state_fsgnjs_exit_ena  = state_is_fsgnjs  & fsgnjs_rsp_hsked_last ; 
    assign state_fsgnjns_exit_ena = state_is_fsgnjns & fsgnjns_rsp_hsked_last;
    assign state_fsgnjxs_exit_ena = state_is_fsgnjxs & fsgnjxs_rsp_hsked_last;
    assign state_fmins_exit_ena   = state_is_fmins   & fmins_rsp_hsked_last  ;
    assign state_fmaxs_exit_ena   = state_is_fmaxs   & fmaxs_rsp_hsked_last  ;
    assign state_fcvtws_exit_ena  = state_is_fcvtws  & fcvtws_rsp_hsked_last ;
    assign state_fcvtwus_exit_ena = state_is_fcvtwus & fcvtwus_rsp_hsked_last; 
    assign state_fmvxw_exit_ena   = state_is_fmvxw   & fmvxw_rsp_hsked_last  ; 
    assign state_feqs_exit_ena    = state_is_feqs    & feqs_rsp_hsked_last   ;  
    assign state_flts_exit_ena    = state_is_flts    & flts_rsp_hsked_last   ; 
    assign state_fles_exit_ena    = state_is_fles    & fles_rsp_hsked_last   ;   
    assign state_fclasss_exit_ena = state_is_fclasss & fclasss_rsp_hsked_last;
    assign state_fcvtsw_exit_ena  = state_is_fcvtsw  & fcvtsw_rsp_hsked_last ;
    assign state_fcvtswu_exit_ena = state_is_fcvtswu & fcvtswu_rsp_hsked_last;
    assign state_fmvwx_exit_ena   = state_is_fmvwx   & fmvwx_rsp_hsked_last  ;

    assign state_lw_nxt      = IDLE;
    assign state_sw_nxt      = IDLE;
    assign state_fmadds_nxt  = IDLE;
    assign state_fmsubs_nxt  = IDLE;
    assign state_fnmsubs_nxt = IDLE;
    assign state_fnmadds_nxt = IDLE;
    assign state_fadds_nxt   = IDLE;
    assign state_fsubs_nxt   = IDLE;
    assign state_fmuls_nxt   = IDLE;
    assign state_fdivs_nxt   = IDLE;
    assign state_fsqrts_nxt  = IDLE;
    assign state_fsgnjs_nxt  = IDLE;
    assign state_fsgnjns_nxt = IDLE;
    assign state_fsgnjxs_nxt = IDLE;
    assign state_fmins_nxt   = IDLE;
    assign state_fmaxs_nxt   = IDLE;
    assign state_fcvtws_nxt  = IDLE;
    assign state_fcvtwus_nxt = IDLE;
    assign state_fmvxw_nxt   = IDLE;
    assign state_feqs_nxt    = IDLE;
    assign state_flts_nxt    = IDLE;
    assign state_fles_nxt    = IDLE;
    assign state_fclasss_nxt = IDLE;
    assign state_fcvtsw_nxt  = IDLE;
    assign state_fcvtswu_nxt = IDLE;
    assign state_fmvwx_nxt   = IDLE;

    assign nxt_state =   ({FPU_FSM_WIDTH{state_idle_exit_ena    }} & state_idle_nxt    )
                        | ({FPU_FSM_WIDTH{state_lw_exit_ena      }} & state_lw_nxt      ) 
                        | ({FPU_FSM_WIDTH{state_sw_exit_ena      }} & state_sw_nxt      ) 
                        | ({FPU_FSM_WIDTH{state_fmadds_exit_ena  }} & state_fmadds_nxt  )
                        | ({FPU_FSM_WIDTH{state_fmsubs_exit_ena  }} & state_fmsubs_nxt  )
                        | ({FPU_FSM_WIDTH{state_fnmsubs_exit_ena }} & state_fnmsubs_nxt )
                        | ({FPU_FSM_WIDTH{state_fnmadds_exit_ena }} & state_fnmadds_nxt )
                        | ({FPU_FSM_WIDTH{state_fadds_exit_ena   }} & state_fadds_nxt   )
                        | ({FPU_FSM_WIDTH{state_fsubs_exit_ena   }} & state_fsubs_nxt   )
                        | ({FPU_FSM_WIDTH{state_fmuls_exit_ena   }} & state_fmuls_nxt   )
                        | ({FPU_FSM_WIDTH{state_fdivs_exit_ena   }} & state_fdivs_nxt   )
                        | ({FPU_FSM_WIDTH{state_fsqrts_exit_ena  }} & state_fsqrts_nxt  )
                        | ({FPU_FSM_WIDTH{state_fsgnjs_exit_ena  }} & state_fsgnjs_nxt  )
                        | ({FPU_FSM_WIDTH{state_fsgnjns_exit_ena }} & state_fsgnjns_nxt )
                        | ({FPU_FSM_WIDTH{state_fsgnjxs_exit_ena }} & state_fsgnjxs_nxt )
                        | ({FPU_FSM_WIDTH{state_fmins_exit_ena   }} & state_fmins_nxt   )
                        | ({FPU_FSM_WIDTH{state_fmaxs_exit_ena   }} & state_fmaxs_nxt   )
                        | ({FPU_FSM_WIDTH{state_fcvtws_exit_ena  }} & state_fcvtws_nxt  )
                        | ({FPU_FSM_WIDTH{state_fcvtwus_exit_ena }} & state_fcvtwus_nxt )
                        | ({FPU_FSM_WIDTH{state_fmvxw_exit_ena   }} & state_fmvxw_nxt   )
                        | ({FPU_FSM_WIDTH{state_feqs_exit_ena    }} & state_feqs_nxt    )
                        | ({FPU_FSM_WIDTH{state_flts_exit_ena    }} & state_flts_nxt    )
                        | ({FPU_FSM_WIDTH{state_fles_exit_ena    }} & state_fles_nxt    )
                        | ({FPU_FSM_WIDTH{state_fclasss_exit_ena }} & state_fclasss_nxt )
                        | ({FPU_FSM_WIDTH{state_fcvtsw_exit_ena  }} & state_fcvtsw_nxt  )
                        | ({FPU_FSM_WIDTH{state_fcvtswu_exit_ena }} & state_fcvtswu_nxt ) 
                        | ({FPU_FSM_WIDTH{state_fmvwx_exit_ena   }} & state_fmvwx_nxt   );

    assign state_ena =   state_idle_exit_ena 
                        | state_lw_exit_ena
                        | state_sw_exit_ena
                        | state_fmadds_exit_ena
                        | state_fmsubs_exit_ena
                        | state_fnmsubs_exit_ena
                        | state_fnmadds_exit_ena
                        | state_fadds_exit_ena
                        | state_fsubs_exit_ena
                        | state_fmuls_exit_ena
                        | state_fdivs_exit_ena
                        | state_fsqrts_exit_ena
                        | state_fsgnjs_exit_ena
                        | state_fsgnjns_exit_ena
                        | state_fsgnjxs_exit_ena
                        | state_fmins_exit_ena
                        | state_fmaxs_exit_ena
                        | state_fcvtws_exit_ena
                        | state_fcvtwus_exit_ena
                        | state_fmvxw_exit_ena
                        | state_feqs_exit_ena
                        | state_flts_exit_ena
                        | state_fles_exit_ena
                        | state_fclasss_exit_ena
                        | state_fcvtsw_exit_ena
                        | state_fcvtswu_exit_ena
                        | state_fmvwx_exit_ena;

    sirv_gnrl_dfflr #(FPU_FSM_WIDTH)   state_dfflr_fpu (state_ena, nxt_state, state_r, fpu_clk, fpu_rst_n);

    ////////////////////////////////////////////////////////////
    // EXU
    ////////////////////////////////////////////////////////////

    reg  [31:0] regs[0:31];

    reg  [ 4:0] fpu_waddr;

    wire [ 4:0] fs1 = fpu_req_inst[19:15];
    wire [ 4:0] fs2 = fpu_req_inst[24:20];
    wire [ 4:0] fs3 = fpu_req_inst[31:27];

    reg  [ 4:0] fpuc_mod;
    reg  [31:0] fpuc_op1;
    reg  [31:0] fpuc_op2;
    reg  [31:0] fpuc_op3;
    wire [31:0] fpuc_data_o;

    //////////// 1. lw
    wire lw_icb_rsp_hsked;
    wire fpu_rsp_valid_lw;
    wire fpu_icb_cmd_valid_lw;

    assign lw_icb_rsp_hsked = state_is_lw & fpu_icb_rsp_hsked;
    assign lw_icb_rsp_hsked_last = lw_icb_rsp_hsked;
    assign fpu_rsp_valid_lw = state_is_lw & fpu_icb_rsp_valid;
    assign fpu_icb_cmd_valid_lw = state_is_lw; // ready;

    //////////// 2. sw
    wire sw_icb_rsp_hsked;
    wire fpu_rsp_valid_sw;
    wire fpu_icb_cmd_valid_sw;

    assign sw_icb_rsp_hsked = state_is_sw & fpu_icb_rsp_hsked;
    assign sw_icb_rsp_hsked_last = sw_icb_rsp_hsked;
    assign fpu_rsp_valid_sw = state_is_sw & fpu_icb_rsp_valid;
    assign fpu_icb_cmd_valid_sw = state_is_sw; // ready;

    //////////// 3. fmadds
    wire fmadds_rsp_hsked;
    wire fpu_rsp_valid_fmadds;

    assign fmadds_rsp_hsked = state_is_fmadds & fpu_rsp_hsked;
    assign fmadds_rsp_hsked_last = fmadds_rsp_hsked;
    assign fpu_rsp_valid_fmadds = state_is_fmadds; // ready;

    //////////// 4. fmsubs
    wire fmsubs_rsp_hsked;
    wire fpu_rsp_valid_fmsubs;

    assign fmsubs_rsp_hsked = state_is_fmsubs & fpu_rsp_hsked;
    assign fmsubs_rsp_hsked_last = fmsubs_rsp_hsked;
    assign fpu_rsp_valid_fmsubs = state_is_fmsubs; // ready;

    //////////// 5. fnmsubs
    wire fnmsubs_rsp_hsked;
    wire fpu_rsp_valid_fnmsubs;

    assign fnmsubs_rsp_hsked = state_is_fnmsubs & fpu_rsp_hsked;
    assign fnmsubs_rsp_hsked_last = fnmsubs_rsp_hsked;
    assign fpu_rsp_valid_fnmsubs = state_is_fnmsubs; // ready;

    //////////// 6. fnmadds
    wire fnmadds_rsp_hsked;
    wire fpu_rsp_valid_fnmadds;

    assign fnmadds_rsp_hsked = state_is_fnmadds & fpu_rsp_hsked;
    assign fnmadds_rsp_hsked_last = fnmadds_rsp_hsked;
    assign fpu_rsp_valid_fnmadds = state_is_fnmadds; // ready;

    //////////// 7. fadds
    wire fadds_rsp_hsked;
    wire fpu_rsp_valid_fadds;

    assign fadds_rsp_hsked = state_is_fadds & fpu_rsp_hsked;
    assign fadds_rsp_hsked_last = fadds_rsp_hsked;
    assign fpu_rsp_valid_fadds = state_is_fadds; // ready;

    //////////// 8. fsubs
    wire fsubs_rsp_hsked;
    wire fpu_rsp_valid_fsubs;

    assign fsubs_rsp_hsked = state_is_fsubs & fpu_rsp_hsked;
    assign fsubs_rsp_hsked_last = fsubs_rsp_hsked;
    assign fpu_rsp_valid_fsubs = state_is_fsubs; // ready;

    //////////// 9. fmuls
    wire fmuls_rsp_hsked;
    wire fpu_rsp_valid_fmuls;

    assign fmuls_rsp_hsked = state_is_fmuls & fpu_rsp_hsked;
    assign fmuls_rsp_hsked_last = fmuls_rsp_hsked;
    assign fpu_rsp_valid_fmuls = state_is_fmuls; // ready;

    //////////// 10. fdivs
    reg  [31:0] fdiv_op1;
    reg  [31:0] fdiv_te;
    reg  [31:0] fdiv_x0;
    reg  [31:0] fdiv_x1;
    wire fdivs_rsp_hsked;
    wire fpu_rsp_valid_fdivs;

    wire [3:0] fdivs_clonum = 4'b1000;
    wire [3:0] fdivs_cnt_r;
    wire [3:0] fdivs_cnt_nxt;
    wire fdivs_cnt_clr;
    wire fdivs_cnt_incr;
    wire fdivs_cnt_ena;
    wire fdivs_cnt_last;

    assign fdivs_rsp_hsked = state_is_fdivs & fpu_rsp_hsked;
    assign fdivs_rsp_hsked_last = fdivs_rsp_hsked;
    assign fpu_rsp_valid_fdivs = state_is_fdivs & fdivs_cnt_last; // ready;

    assign fdivs_cnt_last = (fdivs_cnt_r == fdivs_clonum);
    assign fdivs_cnt_clr = state_is_idle;
    assign fdivs_cnt_incr = state_is_fdivs & ~fdivs_cnt_last;
    assign fdivs_cnt_ena = fdivs_cnt_clr | fdivs_cnt_incr;
    assign fdivs_cnt_nxt =  ({4{fdivs_cnt_clr }} & {4{1'b0}}) | ({4{fdivs_cnt_incr }} & (fdivs_cnt_r + 1'b1));

    sirv_gnrl_dfflr #(4)   fdivs_cnt_dfflr (fdivs_cnt_ena, fdivs_cnt_nxt, fdivs_cnt_r, fpu_clk, fpu_rst_n);

    //////////// 11. fsqrts
    reg  [31:0] fsqrt_op;
    reg  [31:0] fsqrt_te;
    reg  [31:0] fsqrt_x0;
    reg  [31:0] fsqrt_x1;
    // wire [31:0] fsqrt_data_o;
    wire fsqrts_rsp_hsked;
    wire fpu_rsp_valid_fsqrts;

    wire [2:0] fsqrts_clonum = 3'b111;
    wire [2:0] fsqrts_cnt_r;
    wire [2:0] fsqrts_cnt_nxt;
    wire fsqrts_cnt_clr;
    wire fsqrts_cnt_incr;
    wire fsqrts_cnt_ena;
    wire fsqrts_cnt_last;

    assign fsqrts_rsp_hsked = state_is_fsqrts & fpu_rsp_hsked;
    assign fsqrts_rsp_hsked_last = fsqrts_rsp_hsked;
    assign fpu_rsp_valid_fsqrts = state_is_fsqrts & fsqrts_cnt_last; // ready;

    assign fsqrts_cnt_last = (fsqrts_cnt_r == fsqrts_clonum);
    assign fsqrts_cnt_clr = state_is_idle;
    assign fsqrts_cnt_incr = state_is_fsqrts & ~fsqrts_cnt_last;
    assign fsqrts_cnt_ena = fsqrts_cnt_clr | fsqrts_cnt_incr;
    assign fsqrts_cnt_nxt =  ({3{fsqrts_cnt_clr }} & {3{1'b0}}) | ({3{fsqrts_cnt_incr}} & (fsqrts_cnt_r + 1'b1));

    sirv_gnrl_dfflr #(3)   fsqrts_cnt_dfflr (fsqrts_cnt_ena, fsqrts_cnt_nxt, fsqrts_cnt_r, fpu_clk, fpu_rst_n);

    //////////// 12. fsgnjs
    reg  [31:0] fsgnjs_op1;
    reg  [31:0] fsgnjs_op2;
    wire [31:0] fsgnjs_data_o;
    wire fsgnjs_rsp_hsked;
    wire fpu_rsp_valid_fsgnjs;

    assign fsgnjs_data_o = {fsgnjs_op2[31],fsgnjs_op1[30:0]};
    assign fsgnjs_rsp_hsked = state_is_fsgnjs & fpu_rsp_hsked;
    assign fsgnjs_rsp_hsked_last = fsgnjs_rsp_hsked;
    assign fpu_rsp_valid_fsgnjs = state_is_fsgnjs; // ready;

    //////////// 13. fsgnjns
    reg  [31:0] fsgnjns_op1;
    reg  [31:0] fsgnjns_op2;
    wire [31:0] fsgnjns_data_o;
    wire fsgnjns_rsp_hsked;
    wire fpu_rsp_valid_fsgnjns;

    assign fsgnjns_data_o = {~fsgnjns_op2[31],fsgnjns_op1[30:0]};
    assign fsgnjns_rsp_hsked = state_is_fsgnjns & fpu_rsp_hsked;
    assign fsgnjns_rsp_hsked_last = fsgnjns_rsp_hsked;
    assign fpu_rsp_valid_fsgnjns = state_is_fsgnjns; // ready;

    //////////// 14. fsgnjxs
    reg  [31:0] fsgnjxs_op1;
    reg  [31:0] fsgnjxs_op2;
    wire [31:0] fsgnjxs_data_o;
    wire fsgnjxs_rsp_hsked;
    wire fpu_rsp_valid_fsgnjxs;

    assign fsgnjxs_data_o = {fsgnjxs_op1[31]^fsgnjxs_op2[31],fsgnjxs_op1[30:0]};
    assign fsgnjxs_rsp_hsked = state_is_fsgnjxs & fpu_rsp_hsked;
    assign fsgnjxs_rsp_hsked_last = fsgnjxs_rsp_hsked;
    assign fpu_rsp_valid_fsgnjxs = state_is_fsgnjxs; // ready;

    //////////// 15. fmins & 16. fmaxs & 21. flts & 22. fles
    reg  [31:0] fcmp_op1;
    reg  [31:0] fcmp_op2;
    wire [31:0] fcmp_max;

    wire [31:0] fmin_data_o;
    wire fmins_rsp_hsked;
    wire fpu_rsp_valid_fmins;

    wire [31:0] fmax_data_o;
    wire fmaxs_rsp_hsked;
    wire fpu_rsp_valid_fmaxs;

    wire [31:0] flt_data_o;
    wire flts_rsp_hsked;
    wire fpu_rsp_valid_flts;

    wire [31:0] fle_data_o;
    wire fles_rsp_hsked;
    wire fpu_rsp_valid_fles;

    assign fmin_data_o = (fcmp_op1 == fcmp_max) ? fcmp_op2 : fcmp_op1;
    assign fmins_rsp_hsked = state_is_fmins & fpu_rsp_hsked;
    assign fmins_rsp_hsked_last = fmins_rsp_hsked;
    assign fpu_rsp_valid_fmins = state_is_fmins; // ready;

    assign fmax_data_o = fcmp_max;
    assign fmaxs_rsp_hsked = state_is_fmaxs & fpu_rsp_hsked;
    assign fmaxs_rsp_hsked_last = fmaxs_rsp_hsked;
    assign fpu_rsp_valid_fmaxs = state_is_fmaxs; // ready;

    assign flt_data_o = ((fcmp_op2 == fcmp_max) && (fcmp_op1 != fcmp_op2));
    assign flts_rsp_hsked = state_is_flts & fpu_rsp_hsked;
    assign flts_rsp_hsked_last = flts_rsp_hsked;
    assign fpu_rsp_valid_flts = state_is_flts; // ready;

    assign fle_data_o = (fcmp_op2 == fcmp_max);
    assign fles_rsp_hsked = state_is_fles & fpu_rsp_hsked;
    assign fles_rsp_hsked_last = fles_rsp_hsked;
    assign fpu_rsp_valid_fles = state_is_fles; // ready;

    //////////// 17. fcvtws & 18. fcvtwus
    reg  [31:0] ftoi_op;
    reg  [ 4:0] ftoi_mod;
    wire [31:0] ftoi_data_o;

    wire fcvtws_rsp_hsked;
    wire fpu_rsp_valid_fcvtws;

    wire fcvtwus_rsp_hsked;
    wire fpu_rsp_valid_fcvtwus;

    assign fcvtws_rsp_hsked = state_is_fcvtws & fpu_rsp_hsked;
    assign fcvtws_rsp_hsked_last = fcvtws_rsp_hsked;
    assign fpu_rsp_valid_fcvtws = state_is_fcvtws; // ready;

    assign fcvtwus_rsp_hsked = state_is_fcvtwus & fpu_rsp_hsked;
    assign fcvtwus_rsp_hsked_last = fcvtwus_rsp_hsked;
    assign fpu_rsp_valid_fcvtwus = state_is_fcvtwus; // ready;

    //////////// 19. fmvxw
    reg  [31:0] fmvxw_data_o;
    wire fmvxw_rsp_hsked;
    wire fpu_rsp_valid_fmvxw;

    assign fmvxw_rsp_hsked = state_is_fmvxw & fpu_rsp_hsked;
    assign fmvxw_rsp_hsked_last = fmvxw_rsp_hsked;
    assign fpu_rsp_valid_fmvxw = state_is_fmvxw; // ready;

    //////////// 20. feqs
    reg  feqs_data_o;
    wire feqs_rsp_hsked;
    wire fpu_rsp_valid_feqs;

    assign feqs_rsp_hsked = state_is_feqs & fpu_rsp_hsked;
    assign feqs_rsp_hsked_last = feqs_rsp_hsked;
    assign fpu_rsp_valid_feqs = state_is_feqs; // ready;

    //////////// 23. fclasss
    reg  [31:0] fclasss_op;
    wire [31:0] fclass_data_o;
    wire fclasss_rsp_hsked;
    wire fpu_rsp_valid_fclasss;

    assign fclass_data_o = (fclasss_op==32'hFF800000)?32'h00000001:
    ((fclasss_op==32'h80000000)?32'h00000008:
    ((fclasss_op==32'h00000000)?32'h00000010:
    ((fclasss_op==32'h7F800000)?32'h00000080:
    ((fclasss_op[31:20] == 12'h7fc || fclasss_op[31:20] == 12'hffc)?32'h00000100:
    ((fclasss_op[31:20] == 12'h7fa || fclasss_op[31:20] == 12'hffa)?32'h00000200:
    ((fclasss_op[31:23] == 9'b100000000)?32'h00000004:
    ((fclasss_op[31:23] == 9'b000000000)?32'h00000020:
    ((fclasss_op[31] == 1)?32'h00000002:32'h00000040))))))));
    assign fclasss_rsp_hsked = state_is_fclasss & fpu_rsp_hsked;
    assign fclasss_rsp_hsked_last = fclasss_rsp_hsked;
    assign fpu_rsp_valid_fclasss = state_is_fclasss; // ready;

    //////////// 24. fcvtsw & 25. fcvtswu
    reg  [31:0] itof_op;
    reg  [ 4:0] itof_mod;
    wire [31:0] itof_data_o;

    wire fcvtsw_rsp_hsked;
    wire fpu_rsp_valid_fcvtsw;

    wire fcvtswu_rsp_hsked;
    wire fpu_rsp_valid_fcvtswu;

    assign fcvtsw_rsp_hsked = state_is_fcvtsw & fpu_rsp_hsked;
    assign fcvtsw_rsp_hsked_last = fcvtsw_rsp_hsked;
    assign fpu_rsp_valid_fcvtsw = state_is_fcvtsw; // ready;

    assign fcvtswu_rsp_hsked = state_is_fcvtswu & fpu_rsp_hsked;
    assign fcvtswu_rsp_hsked_last = fcvtswu_rsp_hsked;
    assign fpu_rsp_valid_fcvtswu = state_is_fcvtswu; // ready;

    //////////// 26. fmvwx
    reg  [31:0] fmvwx_data_o;
    wire fmvwx_rsp_hsked;
    wire fpu_rsp_valid_fmvwx;

    assign fmvwx_rsp_hsked = state_is_fmvwx & fpu_rsp_hsked;
    assign fmvwx_rsp_hsked_last = fmvwx_rsp_hsked;
    assign fpu_rsp_valid_fmvwx = state_is_fmvwx; // ready;

    ////////////////////////////////////////////////////////////
    // Control cmd_req
    ////////////////////////////////////////////////////////////
    assign fpu_req_hsked = fpu_req_valid & fpu_req_ready;
    assign fpu_req_ready = state_is_idle & (fpu_mem_op ? fpu_icb_cmd_ready : 1'b1);

    ////////////////////////////////////////////////////////////
    // Control cmd_rsp
    ////////////////////////////////////////////////////////////
    assign fpu_rsp_hsked = fpu_rsp_valid & fpu_rsp_ready; 
    assign fpu_rsp_valid =  fpu_rsp_valid_lw 
                            | fpu_rsp_valid_sw 
                            | fpu_rsp_valid_fmadds
                            | fpu_rsp_valid_fmsubs
                            | fpu_rsp_valid_fnmsubs
                            | fpu_rsp_valid_fnmadds
                            | fpu_rsp_valid_fadds
                            | fpu_rsp_valid_fsubs
                            | fpu_rsp_valid_fmuls
                            | fpu_rsp_valid_fdivs 
                            | fpu_rsp_valid_fsqrts 
                            | fpu_rsp_valid_fsgnjs 
                            | fpu_rsp_valid_fsgnjns 
                            | fpu_rsp_valid_fsgnjxs 
                            | fpu_rsp_valid_fmins 
                            | fpu_rsp_valid_fmaxs 
                            | fpu_rsp_valid_fcvtws 
                            | fpu_rsp_valid_fcvtwus
                            | fpu_rsp_valid_fmvxw
                            | fpu_rsp_valid_feqs
                            | fpu_rsp_valid_flts
                            | fpu_rsp_valid_fles
                            | fpu_rsp_valid_fclasss
                            | fpu_rsp_valid_fcvtsw
                            | fpu_rsp_valid_fcvtswu
                            | fpu_rsp_valid_fmvwx;

    ////////////////////////////////////////////////////////////
    // Memory lsu_req
    ////////////////////////////////////////////////////////////
    assign fpu_mem_holdup    = state_is_lw | state_is_sw;
    assign fpu_icb_cmd_valid =   (state_is_idle & fpu_req_valid & fpu_mem_op)
                                | fpu_icb_cmd_valid_lw
                                | fpu_icb_cmd_valid_sw
                                ;
    assign fpu_icb_cmd_size  = 2'b10;

    ////////////////////////////////////////////////////////////
    // Memory lsu_rsp
    ////////////////////////////////////////////////////////////
    assign fpu_icb_rsp_ready = 1'b1;
    assign fpu_icb_rsp_hsked = fpu_icb_rsp_valid & fpu_icb_rsp_ready;

    ////////////////////////////////////////////////////////////
    // Other control
    ////////////////////////////////////////////////////////////
    assign fpu_active  = state_is_idle ? fpu_req_valid : 1'b1;
    assign fpu_rsp_err = (fpu_icb_rsp_hsked & fpu_icb_rsp_err);

    ////////////////////////////////////////////////////////////
    // Input
    ////////////////////////////////////////////////////////////
    always @(negedge fpu_clk) begin
        if(fpu_req_ready) begin
            if(rv16_cflw) begin
                fpu_icb_cmd_addr <= fpu_req_rs2 + {25'b0,fpu_req_inst[5],fpu_req_inst[12:10],fpu_req_inst[6],2'b0};
                fpu_icb_cmd_read <= 1;
                fpu_waddr <= {2'b0,({1'b0,fpu_req_inst[4:2]}+4'b1000)};
            end
            else if(rv16_cflwsp) begin
                fpu_icb_cmd_addr <= fpu_req_rs2 + {24'b0,fpu_req_inst[3:2],fpu_req_inst[12],fpu_req_inst[6:4],2'b0};
                fpu_icb_cmd_read <= 1;
                fpu_waddr <= fpu_req_inst[11:7];
            end
            else if(rv32_flw) begin
                fpu_icb_cmd_addr <= fpu_req_rs1 + (fpu_req_inst[31]?{20'hfffff,fpu_req_inst[31:20]}:{20'h00000,fpu_req_inst[31:20]});
                fpu_icb_cmd_read <= 1;
                fpu_waddr <= fpu_req_inst[11:7];
            end
            else if(rv16_cfsw) begin
                fpu_icb_cmd_addr <= fpu_req_rs1 + {25'b0,fpu_req_inst[5],fpu_req_inst[12:10],fpu_req_inst[6],2'b0};
                fpu_icb_cmd_wdata <= regs[({2'b00,fpu_req_inst[4:2]}+5'b01000)];
                fpu_icb_cmd_read <= 0;
            end
            else if(rv16_cfswsp) begin
                fpu_icb_cmd_addr <= fpu_req_rs1 + {24'b0,fpu_req_inst[8:7],fpu_req_inst[12:9],2'b0};
                fpu_icb_cmd_wdata <= regs[fpu_req_inst[6:2]];
                fpu_icb_cmd_read <= 0;
            end
            else if(rv32_fsw) begin
                fpu_icb_cmd_addr <= fpu_req_rs1 + (fpu_req_inst[31]?{20'hfffff,fpu_req_inst[31:25],fpu_req_inst[11:7]}:{20'h00000,fpu_req_inst[31:25],fpu_req_inst[11:7]});
                fpu_icb_cmd_wdata <= regs[fs2];
                fpu_icb_cmd_read <= 0;
            end
            else if(rv32_fmadds) begin
                fpuc_op1 <= fpu_req_rs1;
                fpuc_op2 <= fpu_req_rs2;
                fpuc_op3 <= fpu_req_rs3;
                fpu_waddr <= fpu_req_inst[11:7];
                fpuc_mod <= FMADDS;
            end 
            else if(rv32_fmsubs) begin
                fpuc_op1 <= regs[fs1];
                fpuc_op2 <= regs[fs2];
                fpuc_op3 <= regs[fs3];
                fpu_waddr <= fpu_req_inst[11:7];
                fpuc_mod <= FMSUBS;
            end
            else if(rv32_fnmsubs) begin
                fpuc_op1 <= regs[fs1];
                fpuc_op2 <= regs[fs2];
                fpuc_op3 <= regs[fs3];
                fpu_waddr <= fpu_req_inst[11:7];
                fpuc_mod <= FNMSUBS;
            end
            else if(rv32_fnmadds) begin
                fpuc_op1 <= regs[fs1];
                fpuc_op2 <= regs[fs2];
                fpuc_op3 <= regs[fs3];
                fpu_waddr <= fpu_req_inst[11:7];
                fpuc_mod <= FNMADDS;
            end
            else if(rv32_fadds) begin
                fpuc_op1 <= regs[fs1];
                fpuc_op2 <= regs[fs2];
                fpu_waddr <= fpu_req_inst[11:7];
                fpuc_mod <= FADDS;
            end
            else if(rv32_fsubs) begin
                fpuc_op1 <= regs[fs1];
                fpuc_op2 <= regs[fs2];
                fpu_waddr <= fpu_req_inst[11:7];
                fpuc_mod <= FSUBS;
            end
            else if(rv32_fmuls) begin
                fpuc_op1 <= regs[fs1];
                fpuc_op2 <= regs[fs2];
                fpu_waddr <= fpu_req_inst[11:7];
                fpuc_mod <= FMULS;
            end
            else if(rv32_fdivs) begin
                fdiv_op1 <= regs[fs1];//op1
                fdiv_x0 <= 32'h5F375A86 - {1'b0, regs[fs2][31:1]};//x0
                fpuc_op1 <= 32'h3F000000;//0.5f
                fpuc_op2 <= regs[fs2];//op2
                fpuc_mod <= FMULS;
                fpu_waddr <= fpu_req_inst[11:7];
            end
            else if(rv32_fsqrts) begin
                fsqrt_op <= regs[fs1];//op
                fsqrt_x0 <= 32'h5F375A86 - {1'b0, regs[fs1][31:1]};//x0
                fpuc_op1 <= 32'h3F000000;//0.5f
                fpuc_op2 <= regs[fs1];//op
                fpuc_mod <= FMULS;
                fpu_waddr <= fpu_req_inst[11:7];
            end
            else if(rv32_fsgnjs) begin
                fsgnjs_op1 <= regs[fs1];
                fsgnjs_op2 <= regs[fs2];
                fpu_waddr <= fpu_req_inst[11:7];
            end
            else if(rv32_fsgnjns) begin;
                fsgnjns_op1 <= regs[fs1];
                fsgnjns_op2 <= regs[fs2];
                fpu_waddr <= fpu_req_inst[11:7];
            end
            else if(rv32_fsgnjxs) begin
                fsgnjxs_op1 <= regs[fs1];
                fsgnjxs_op2 <= regs[fs2];
                fpu_waddr <= fpu_req_inst[11:7];
            end
            else if(rv32_fmins) begin
                fcmp_op1 <= regs[fs1];
                fcmp_op2 <= regs[fs2];
                fpu_waddr <= fpu_req_inst[11:7];
            end
            else if(rv32_fmaxs) begin
                fcmp_op1 <= regs[fs1];
                fcmp_op2 <= regs[fs2];
                fpu_waddr <= fpu_req_inst[11:7];
            end
            else if(rv32_flts) begin
                fcmp_op1 <= regs[fs1];
                fcmp_op2 <= regs[fs2];
            end
            else if(rv32_fles) begin
                fcmp_op1 <= regs[fs1];
                fcmp_op2 <= regs[fs2];
            end
            else if(rv32_fcvtws) begin
                ftoi_op <= regs[fs1];
                ftoi_mod <= FCVTWS;
            end
            else if(rv32_fcvtwus) begin
                ftoi_op <= regs[fs1];
                ftoi_mod <= FCVTWUS;
            end
            else if(rv32_fmvxw) begin
                fmvxw_data_o <= regs[fs1];
            end
            else if(rv32_feqs) begin
                feqs_data_o <= (regs[fs1]==regs[fs2]);
            end
            else if(rv32_fclasss) begin
                fclasss_op <= regs[fs1];
            end
            else if(rv32_fcvtsw) begin
                itof_op <= fpu_req_rs1;
                itof_mod <= FCVTSW;
                fpu_waddr <= fpu_req_inst[11:7];
            end
            else if(rv32_fcvtswu) begin
                itof_op <= fpu_req_rs1;
                itof_mod <= FCVTSWU;
                fpu_waddr <= fpu_req_inst[11:7];
            end
            else if(rv32_fmvwx) begin
                fmvwx_data_o <= fpu_req_rs1;
                fpu_waddr <= fpu_req_inst[11:7];
            end
        end
        else if(state_is_fsqrts) begin
            if(fsqrts_cnt_r == 0) begin
                fsqrt_te <= fpuc_data_o;//0.5f*op
                fpuc_op1 <= fpuc_data_o;//0.5f*op
                fpuc_op2 <= fsqrt_x0;//x0
                fpuc_mod <= FMULS;
            end
            else if(fsqrts_cnt_r == 1) begin
                fpuc_op1 <= fpuc_data_o;//0.5f*op*x0
                fpuc_op2 <= fsqrt_x0;//x0
                fpuc_op3 <= 32'h3FC00000;//1.5f
                fpuc_mod <= FNMSUBS;
            end
            else if(fsqrts_cnt_r == 2) begin
                fpuc_op1 <= fpuc_data_o;//1.5f-0.5f*op*x0*x0
                fpuc_op2 <= fsqrt_x0;//x0
                fpuc_mod <= FMULS;
            end
            else if(fsqrts_cnt_r == 3) begin
                fsqrt_x1 <= fpuc_data_o;//x1
                fpuc_op1 <= fsqrt_te;//0.5f*op
                fpuc_op2 <= fpuc_data_o;//x1
                fpuc_mod <= FMULS;
            end
            else if(fsqrts_cnt_r == 4) begin
                fpuc_op1 <= fpuc_data_o;//0.5f*op*x1
                fpuc_op2 <= fsqrt_x1;//x1
                fpuc_op3 <= 32'h3FC00000;//1.5f
                fpuc_mod <= FNMSUBS;
            end
            else if(fsqrts_cnt_r == 5) begin
                fpuc_op1 <= fpuc_data_o;//1.5f-0.5f*op*x1*x1
                fpuc_op2 <= fsqrt_x1;//x1
                fpuc_mod <= FMULS;
            end
            else if(fsqrts_cnt_r == 6) begin
                fpuc_op1 <= fsqrt_op;//op
                fpuc_op2 <= fpuc_data_o;//x2
                fpuc_mod <= FMULS;
            end    
        end
        else if(state_is_fdivs) begin
            if(fdivs_cnt_r == 0) begin
                fdiv_te <= fpuc_data_o;//0.5f*op2
                fpuc_op1 <= fpuc_data_o;//0.5f*op2
                fpuc_op2 <= fdiv_x0;//x0
                fpuc_mod <= FMULS;
            end
            else if(fdivs_cnt_r == 1) begin
                fpuc_op1 <= fpuc_data_o;//0.5f*op2*x0
                fpuc_op2 <= fdiv_x0;//x0
                fpuc_op3 <= 32'h3FC00000;//1.5f
                fpuc_mod <= FNMSUBS;
            end
            else if(fdivs_cnt_r == 2) begin
                fpuc_op1 <= fpuc_data_o;//1.5f-0.5f*op2*x0*x0
                fpuc_op2 <= fdiv_x0;//x0
                fpuc_mod <= FMULS;
            end
            else if(fdivs_cnt_r == 3) begin
                fdiv_x1 <= fpuc_data_o;//x1
                fpuc_op1 <= fdiv_te;//0.5f*op2
                fpuc_op2 <= fpuc_data_o;//x1
                fpuc_mod <= FMULS;
            end
            else if(fdivs_cnt_r == 4) begin
                fpuc_op1 <= fpuc_data_o;//0.5f*op2*x1
                fpuc_op2 <= fdiv_x1;//x1
                fpuc_op3 <= 32'h3FC00000;//1.5f
                fpuc_mod <= FNMSUBS;
            end
            else if(fdivs_cnt_r == 5) begin
                fpuc_op1 <= fpuc_data_o;//1.5f-0.5f*op2*x1*x1
                fpuc_op2 <= fdiv_x1;//x1
                fpuc_mod <= FMULS;
            end
            else if(fdivs_cnt_r == 6) begin
                fpuc_op1 <= fpuc_data_o;//x2
                fpuc_op2 <= fpuc_data_o;//x2
                fpuc_mod <= FMULS;
            end
            else if(fdivs_cnt_r == 7) begin
                fpuc_op1 <= fdiv_op1;//op1
                fpuc_op2 <= fpuc_data_o;//1/op2
                fpuc_mod <= FMULS;
            end    
        end
    end

    ////////////////////////////////////////////////////////////
    // WB
    ////////////////////////////////////////////////////////////
    always @(negedge fpu_clk) begin
        if(fpu_rsp_hsked) begin
            // write back to rd
            if(state_is_fcvtws) begin
                fpu_rsp_rdat <= ftoi_data_o;
            end
            else if(state_is_fcvtwus) begin
                fpu_rsp_rdat <= ftoi_data_o;
            end
            else if(state_is_fmvxw) begin
                fpu_rsp_rdat <= fmvxw_data_o;
            end
            else if(state_is_feqs) begin
                fpu_rsp_rdat <= feqs_data_o;
            end
            else if(state_is_flts) begin
                fpu_rsp_rdat <= flt_data_o;
            end
            else if(state_is_fles) begin
                fpu_rsp_rdat <= fle_data_o;
            end
            else if(state_is_fclasss) begin
                fpu_rsp_rdat <= fclass_data_o;
            end
            // write back to fd
            else if(state_is_lw) begin
                regs[fpu_waddr] <= fpu_icb_rsp_rdata;
            end
            else if(state_is_fmadds) begin
                regs[fpu_waddr] <= fpuc_data_o;
                fmadd_out <= fpuc_data_o;
            end
            else if(state_is_fmsubs) begin
                regs[fpu_waddr] <= fpuc_data_o;
            end
            else if(state_is_fnmsubs) begin
                regs[fpu_waddr] <= fpuc_data_o;
            end
            else if(state_is_fnmadds) begin;
                regs[fpu_waddr] <= fpuc_data_o;
            end
            else if(state_is_fadds) begin
                regs[fpu_waddr] <= fpuc_data_o;
            end
            else if(state_is_fsubs) begin
                regs[fpu_waddr] <= fpuc_data_o;
            end
            else if(state_is_fmuls) begin
                regs[fpu_waddr] <= fpuc_data_o;
            end
            else if(state_is_fdivs && (fdivs_cnt_r == 8)) begin
                regs[fpu_waddr] <= fpuc_data_o;
            end
            else if(state_is_fsqrts && (fsqrts_cnt_r == 7)) begin
                regs[fpu_waddr] <= fpuc_data_o;
            end
            else if(state_is_fsgnjs) begin
                regs[fpu_waddr] <= fsgnjs_data_o;
            end
            else if(state_is_fsgnjns) begin
                regs[fpu_waddr] <= fsgnjns_data_o;
            end
            else if(state_is_fsgnjxs) begin
                regs[fpu_waddr] <= fsgnjxs_data_o;
            end
            else if(state_is_fmins) begin
                regs[fpu_waddr] <= fmin_data_o;
            end
            else if(state_is_fmaxs) begin
                regs[fpu_waddr] <= fmax_data_o;
            end
            else if(state_is_fcvtsw) begin
                regs[fpu_waddr] <= itof_data_o;
            end
            else if(state_is_fcvtswu) begin
                regs[fpu_waddr] <= itof_data_o;
            end
            else if(state_is_fmvwx) begin
                regs[fpu_waddr] <= fmvwx_data_o;
            end
        end
    end

    ////////////////////////////////////////////////////////////
    // IP
    ////////////////////////////////////////////////////////////

    wire fpuc_ovf;

    fpuc fpuc0(
        .mod(fpuc_mod),
        .op1(fpuc_op1),
        .op2(fpuc_op2),
        .op3(fpuc_op3),
        .out(fpuc_data_o),
        .ovf(fpuc_ovf)
    );

    fcmp fcmp0(
        .op1(fcmp_op1),
        .op2(fcmp_op2),
        .max(fcmp_max)
    );

    ftoi ftoi0(
        .mod(ftoi_mod),
        .op1(ftoi_op),
        .out(ftoi_data_o)
    );

    itof itof0(
        .mod(itof_mod),
        .op1(itof_op),
        .out(itof_data_o)
    );

endmodule