module enigma(ip,rtr_set,intl_l,intl_m,intl_r,ringset_l,ringset_m,ringset_r,refl_set,clk,rst,op);

input [7:0] ip;
input [23:0] rtr_set;
input [4:0] intl_l,intl_m,intl_r;
input [4:0] ringset_l,ringset_m,ringset_r;
input [7:0] refl_set;
input clk,rst;
output reg [7:0] op;

// rotor selections: [9:7]=left, [6:4]=middle, [3:1]=right
wire [7:0] sel_l = rtr_set[23:16];
wire [7:0] sel_m = rtr_set[15:8];
wire [7:0] sel_r = rtr_set[7:0];

wire [1:0] sel_ref = refl_set[1:0];

reg [4:0] pos_l, pos_m, pos_r;
reg [7:0] ip_prev;

function [4:0] notch_val;
    input [2:0] sel;
    begin
        case (sel)
            3'd0: notch_val = 5'd16; // I
            3'd1: notch_val = 5'd4;  // II
            3'd2: notch_val = 5'd21; // III
            default: notch_val = 5'd16;
        endcase
    end
endfunction

function [4:0] add26;
    input [4:0] a, b;
    reg [5:0] s;
    begin
        s = a + b;
        add26 = (s >= 26) ? s - 26 : s[4:0];
    end
endfunction

function [4:0] sub26;
    input [4:0] a, b;
    begin
        sub26 = (a >= b) ? (a - b) : (a + 5'd26 - b);
    end
endfunction

function [4:0] rotor_fwd;
    input [7:0] sel;
    input [4:0] idx;
    begin
        case (sel)
            "A": case(idx)
                0: rotor_fwd=5'd4; 1: rotor_fwd=5'd10; 2: rotor_fwd=5'd12; 3: rotor_fwd=5'd5;
                4: rotor_fwd=5'd11; 5: rotor_fwd=5'd6; 6: rotor_fwd=5'd3; 7: rotor_fwd=5'd16;
                8: rotor_fwd=5'd21; 9: rotor_fwd=5'd25; 10: rotor_fwd=5'd13; 11: rotor_fwd=5'd19;
                12: rotor_fwd=5'd14; 13: rotor_fwd=5'd22; 14: rotor_fwd=5'd24; 15: rotor_fwd=5'd7;
                16: rotor_fwd=5'd23; 17: rotor_fwd=5'd20; 18: rotor_fwd=5'd18; 19: rotor_fwd=5'd15;
                20: rotor_fwd=5'd0; 21: rotor_fwd=5'd8; 22: rotor_fwd=5'd1; 23: rotor_fwd=5'd17;
                24: rotor_fwd=5'd2; 25: rotor_fwd=5'd9;
            endcase
            "B": case(idx)
                0: rotor_fwd=5'd0; 1: rotor_fwd=5'd9; 2: rotor_fwd=5'd3; 3: rotor_fwd=5'd10;
                4: rotor_fwd=5'd18; 5: rotor_fwd=5'd8; 6: rotor_fwd=5'd17; 7: rotor_fwd=5'd20;
                8: rotor_fwd=5'd23; 9: rotor_fwd=5'd1; 10: rotor_fwd=5'd11; 11: rotor_fwd=5'd7;
                12: rotor_fwd=5'd22; 13: rotor_fwd=5'd19; 14: rotor_fwd=5'd12; 15: rotor_fwd=5'd2;
                16: rotor_fwd=5'd16; 17: rotor_fwd=5'd6; 18: rotor_fwd=5'd25; 19: rotor_fwd=5'd13;
                20: rotor_fwd=5'd15; 21: rotor_fwd=5'd24; 22: rotor_fwd=5'd5; 23: rotor_fwd=5'd21;
                24: rotor_fwd=5'd14; 25: rotor_fwd=5'd4;
            endcase
            "C": case(idx)
                0: rotor_fwd=5'd1; 1: rotor_fwd=5'd3; 2: rotor_fwd=5'd5; 3: rotor_fwd=5'd7;
                4: rotor_fwd=5'd9; 5: rotor_fwd=5'd11; 6: rotor_fwd=5'd2; 7: rotor_fwd=5'd15;
                8: rotor_fwd=5'd17; 9: rotor_fwd=5'd19; 10: rotor_fwd=5'd23; 11: rotor_fwd=5'd21;
                12: rotor_fwd=5'd25; 13: rotor_fwd=5'd13; 14: rotor_fwd=5'd24; 15: rotor_fwd=5'd4;
                16: rotor_fwd=5'd8; 17: rotor_fwd=5'd22; 18: rotor_fwd=5'd6; 19: rotor_fwd=5'd0;
                20: rotor_fwd=5'd10; 21: rotor_fwd=5'd12; 22: rotor_fwd=5'd20; 23: rotor_fwd=5'd18;
                24: rotor_fwd=5'd16; 25: rotor_fwd=5'd14;
            endcase
            default: rotor_fwd=idx;
        endcase
    end
endfunction

function [4:0] rotor_bwd;
    input [7:0] sel;
    input [4:0] idx;
    begin
        case (sel)
            "A": case(idx)
                0: rotor_bwd=5'd20; 1: rotor_bwd=5'd22; 2: rotor_bwd=5'd24; 3: rotor_bwd=5'd6;
                4: rotor_bwd=5'd0; 5: rotor_bwd=5'd3; 6: rotor_bwd=5'd5; 7: rotor_bwd=5'd15;
                8: rotor_bwd=5'd21; 9: rotor_bwd=5'd25; 10: rotor_bwd=5'd1; 11: rotor_bwd=5'd4;
                12: rotor_bwd=5'd2; 13: rotor_bwd=5'd10; 14: rotor_bwd=5'd12; 15: rotor_bwd=5'd19;
                16: rotor_bwd=5'd7; 17: rotor_bwd=5'd23; 18: rotor_bwd=5'd18; 19: rotor_bwd=5'd11;
                20: rotor_bwd=5'd17; 21: rotor_bwd=5'd8; 22: rotor_bwd=5'd13; 23: rotor_bwd=5'd16;
                24: rotor_bwd=5'd14; 25: rotor_bwd=5'd9;
            endcase
            "B": case(idx)
                0: rotor_bwd=5'd0; 1: rotor_bwd=5'd9; 2: rotor_bwd=5'd15; 3: rotor_bwd=5'd2;
                4: rotor_bwd=5'd25; 5: rotor_bwd=5'd22; 6: rotor_bwd=5'd17; 7: rotor_bwd=5'd11;
                8: rotor_bwd=5'd5; 9: rotor_bwd=5'd1; 10: rotor_bwd=5'd3; 11: rotor_bwd=5'd10;
                12: rotor_bwd=5'd14; 13: rotor_bwd=5'd19; 14: rotor_bwd=5'd24; 15: rotor_bwd=5'd20;
                16: rotor_bwd=5'd16; 17: rotor_bwd=5'd6; 18: rotor_bwd=5'd4; 19: rotor_bwd=5'd13;
                20: rotor_bwd=5'd7; 21: rotor_bwd=5'd23; 22: rotor_bwd=5'd12; 23: rotor_bwd=5'd8;
                24: rotor_bwd=5'd21; 25: rotor_bwd=5'd18;
            endcase
            "C": case(idx)
                0: rotor_bwd=5'd19; 1: rotor_bwd=5'd0; 2: rotor_bwd=5'd6; 3: rotor_bwd=5'd1;
                4: rotor_bwd=5'd15; 5: rotor_bwd=5'd2; 6: rotor_bwd=5'd18; 7: rotor_bwd=5'd3;
                8: rotor_bwd=5'd16; 9: rotor_bwd=5'd4; 10: rotor_bwd=5'd20; 11: rotor_bwd=5'd5;
                12: rotor_bwd=5'd21; 13: rotor_bwd=5'd13; 14: rotor_bwd=5'd25; 15: rotor_bwd=5'd7;
                16: rotor_bwd=5'd24; 17: rotor_bwd=5'd8; 18: rotor_bwd=5'd23; 19: rotor_bwd=5'd9;
                20: rotor_bwd=5'd22; 21: rotor_bwd=5'd11; 22: rotor_bwd=5'd17; 23: rotor_bwd=5'd10;
                24: rotor_bwd=5'd14; 25: rotor_bwd=5'd12;
            endcase
            default: rotor_bwd=idx;
        endcase
    end
endfunction

// reflector
function [4:0] reflector;
    input [7:0] sel;
    input [4:0] idx;
    begin
        case (sel)
            "A": begin // Reflector A: "EJMZALYXVBWFCRQUONTSPIKHGD"
                case (idx)
                    0: reflector=4;  1: reflector=9;  2: reflector=12;
                    3: reflector=25; 4: reflector=0;  5: reflector=11;
                    6: reflector=24; 7: reflector=23; 8: reflector=21;
                    9: reflector=1;  10: reflector=22; 11: reflector=5;
                    12: reflector=2; 13: reflector=17; 14: reflector=16;
                    15: reflector=20;16: reflector=14; 17: reflector=13;
                    18: reflector=19;19: reflector=18; 20: reflector=15;
                    21: reflector=8; 22: reflector=10; 23: reflector=7;
                    24: reflector=6; 25: reflector=3;
                endcase
            end
            "B": begin // Reflector B: "YRUHQSLDPXNGOKMIEBFZCWVJAT"
                case (idx)
                    0: reflector=24; 1: reflector=17; 2: reflector=20;
                    3: reflector=7;  4: reflector=16; 5: reflector=18;
                    6: reflector=11; 7: reflector=3;  8: reflector=15;
                    9: reflector=23; 10: reflector=13;11: reflector=6;
                    12: reflector=14;13: reflector=10;14: reflector=12;
                    15: reflector=8; 16: reflector=4;  17: reflector=1;
                    18: reflector=5; 19: reflector=25;20: reflector=2;
                    21: reflector=22;22: reflector=21;23: reflector=9;
                    24: reflector=0; 25: reflector=19;
                endcase
            end
            "C": begin // Reflector C: "FVPJIAOYEDRZXWGCTKUQSBNMHL"
                case (idx)
                    0: reflector=5;  1: reflector=21; 2: reflector=15;
                    3: reflector=9;  4: reflector=8;  5: reflector=0;
                    6: reflector=14; 7: reflector=24; 8: reflector=4;
                    9: reflector=3;  10: reflector=17;11: reflector=25;
                    12: reflector=23;13: reflector=22;14: reflector=6;
                    15: reflector=2; 16: reflector=19;17: reflector=10;
                    18: reflector=20;19: reflector=16;20: reflector=18;
                    21: reflector=1; 22: reflector=13;23: reflector=12;
                    24: reflector=7; 25: reflector=11;
                endcase
            end
            default: begin 
                case (idx)
                    0: reflector=24; 1: reflector=17; 2: reflector=20;
                    3: reflector=7;  4: reflector=16; 5: reflector=18;
                    6: reflector=11; 7: reflector=3;  8: reflector=15;
                    9: reflector=23; 10: reflector=13;11: reflector=6;
                    12: reflector=14;13: reflector=10;14: reflector=12;
                    15: reflector=8; 16: reflector=4;  17: reflector=1;
                    18: reflector=5; 19: reflector=25;20: reflector=2;
                    21: reflector=22;22: reflector=21;23: reflector=9;
                    24: reflector=0; 25: reflector=19;
                endcase
            end
        endcase
    end
endfunction

always @(posedge clk or posedge rst) begin
    if (rst) begin
        pos_l   <= intl_l;
        pos_m   <= intl_m;
        pos_r   <= intl_r;
        ip_prev <= 8'h00;
    end else begin
        if ((ip >= 8'h41 && ip <= 8'h5A) && (ip != ip_prev)) begin
            if (pos_m == notch_val(sel_m)) begin
                pos_l <= add26(pos_l, 5'd1);
                pos_m <= add26(pos_m, 5'd1);
            end else if (pos_r == notch_val(sel_r)) begin
                pos_m <= add26(pos_m, 5'd1);
            end
            pos_r <= add26(pos_r, 5'd1);
        end
        ip_prev <= ip;
    end
end

reg [4:0] x, y;
always @(*) begin
    if (ip < 8'h41 || ip > 8'h5A) begin
        op = ip;
    end else begin
        x = ip - 8'h41;

        // forward
        y = add26(x, sub26(pos_r, ringset_r)); y = rotor_fwd(sel_r,y); x = add26(y, sub26(ringset_r,pos_r));
        y = add26(x, sub26(pos_m, ringset_m)); y = rotor_fwd(sel_m,y); x = add26(y, sub26(ringset_m,pos_m));
        y = add26(x, sub26(pos_l, ringset_l)); y = rotor_fwd(sel_l,y); x = add26(y, sub26(ringset_l,pos_l));

        x = reflector(sel_ref, x);

        y = add26(x, sub26(pos_l, ringset_l)); y = rotor_bwd(sel_l,y); x = add26(y, sub26(ringset_l,pos_l));
        y = add26(x, sub26(pos_m, ringset_m)); y = rotor_bwd(sel_m,y); x = add26(y, sub26(ringset_m,pos_m));
        y = add26(x, sub26(pos_r, ringset_r)); y = rotor_bwd(sel_r,y); x = add26(y, sub26(ringset_r,pos_r));

        op = 8'h41 + x;
    end
end

endmodule

`timescale 1ns/1ps

module tb_enigma;

    reg  [7:0] ip;
    reg  [23:0] rtr_set;
    reg  [4:0] intl_l, intl_m, intl_r;
    reg  [4:0] ringset_l, ringset_m, ringset_r;
    reg  [7:0] refl_set;
    reg  clk, rst;
    wire [7:0] op;

    enigma uut (
        .ip(ip),
        .rtr_set(rtr_set),
        .intl_l(intl_l),
        .intl_m(intl_m),
        .intl_r(intl_r),
        .ringset_l(ringset_l),
        .ringset_m(ringset_m),
        .ringset_r(ringset_r),
        .refl_set(refl_set),
        .clk(clk),
        .rst(rst),
        .op(op)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end

    initial begin
        $dumpfile("enigma_tb.vcd");
        $dumpvars(0, tb_enigma);

        // Initialize
        rst = 1;
        ip  = 8'h00;
        rtr_set = "ABC";   // L=0, M=1, R=2 rotors
        intl_l = 5'd0; intl_m = 5'd0; intl_r = 5'd0; // Window positions
        ringset_l = 5'd0; ringset_m = 5'd0; ringset_r = 5'd0; // Ring settings
        refl_set = "B"; // Reflector B
        #20 rst = 0;

        #20 ip = "A";
        #20 $display("Input=A Output=%s", op);

        #20 ip = "B";
        #20 $display("Input=B Output=%s", op);

        #20 ip = "C";
        #20 $display("Input=C Output=%s", op);

        #20 ip = "D";
        #20 $display("Input=D Output=%s", op);

        $display("\n");


        rst = 1;
        ip  = 8'h00;
        rtr_set = "ABC";   // L=0, M=1, R=2 rotors
        intl_l = 5'd0; intl_m = 5'd0; intl_r = 5'd0; // Window positions
        ringset_l = 5'd0; ringset_m = 5'd0; ringset_r = 5'd0; // Ring settings
        refl_set = "B"; // Reflector B
        #20 rst = 0;

        #20 ip = "B";
        #20 $display("Input=B Output=%s", op);

        #20 ip = "J";
        #20 $display("Input=J Output=%s", op);

        #20 ip = "E";
        #20 $display("Input=E Output=%s", op);

        #20 ip = "L";
        #20 $display("Input=L Output=%s", op);


        #40 $finish;
    end

endmodule