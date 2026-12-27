`timescale 1ns/1ps
// Shared game controller. Only the selected game advances at vertical blank.
module arcade_core(
    input wire clk,reset,frame,
    input wire [4:0] keys, // left right up down center
    input wire [4:0] switches, // pause swap invertY invertX keysOnly
    input wire online,input wire signed [7:0] raw_x,raw_y,
    input wire [8:0] x,input wire [7:0] y,
    output reg [1:0] mode,choice,output wire [11:0] rgb,output wire tilt
);
    `include "draw.vh"
    reg [4:0] prior;
    wire [4:0] tap=keys&~prior;
    wire left=keys[4],right=keys[3],up=keys[2],down=keys[1],center=keys[0];
    reg paused;
    always @(posedge clk) if(reset) paused<=0; else if(frame) paused<=switches[4];
    wire pause_game=(frame ? switches[4] : paused) && mode!=0;
    assign tilt=online && !switches[0];
    function signed [3:0] axis;
        input signed [7:0] raw;
        input invert;
        integer s;
        begin
            s=raw;
            if(invert) s=-s;
            axis=s>22 ? 4 : s>11 ? 3 : s>5 ? 2 : s< -22 ? -4 : s< -11 ? -3 : s< -5 ? -2 : 0;
        end
    endfunction
    // VGA connector points away from player. The reference board uses
    // sensor Y for screen X and sensor X for screen Y. Two reference
    // tilts allow either mounting direction without changing the bitstream.
    reg map_swap,flip_h,flip_v;
    reg first_x,first_sign;
    reg [1:0] calibrate;
    wire signed [8:0] abs_x=raw_x<0 ? -$signed({raw_x[7],raw_x}) : raw_x;
    wire signed [8:0] abs_y=raw_y<0 ? -$signed({raw_y[7],raw_y}) : raw_y;
    wire strong_x=abs_x>=9 && abs_x>abs_y+4;
    wire strong_y=abs_y>=9 && abs_y>abs_x+4;
    wire swap_axis=map_swap ^ switches[3];
    wire signed [3:0] tx=axis(swap_axis ? raw_y : raw_x,flip_h ^ switches[1]);
    wire signed [3:0] ty=axis(swap_axis ? raw_x : raw_y,flip_v ^ switches[2]);
    wire signed [3:0] ax=left ? -4'sd4 : right ? 4'sd4 : tilt ? tx : 4'sd0;
    wire signed [3:0] ay=up ? -4'sd4 : down ? 4'sd4 : tilt ? ty : 4'sd0;
    reg [7:0] t;
    wire [2:0] won,lost;
    wire [1:0] level;
    wire win=|won,lose=|lost;
    wire retry=(win || lose) && frame && tap[0] && !pause_game;
    wire play=frame && !pause_game && !(win||lose);
    wire enter_align=mode==3 && tilt && tap[0] && !win && !lose && !pause_game;
    wire aligning=calibrate!=0 || enter_align;
    always @(posedge clk) begin
        if(reset) begin
            calibrate<=0; map_swap<=1; flip_h<=1; flip_v<=0;
            first_x<=0;first_sign<=0;
        end else if(frame) begin
            if(!tilt || mode!=3 || win || lose) calibrate<=0;
            else if(!pause_game) case(calibrate)
                0: if(enter_align) calibrate<=1;
                1: if(tap[0] && (strong_x || strong_y)) begin
                    first_x<=strong_x;
                    first_sign<=strong_x ? raw_x[7] : raw_y[7];
                    calibrate<=2;
                end
                2: if(tap[0] && (first_x ? strong_y : strong_x)) begin
                    // Front sample must map to negative Y. Right to positive X.
                    map_swap<=first_x; flip_v<=!first_sign;
                    flip_h<=first_x ? raw_y[7] : raw_x[7];
                    calibrate<=3;
                end
                3: if(abs_x<=5 && abs_y<=5) calibrate<=0;
            endcase
        end
    end
    always @(posedge clk) begin
        if(reset) begin choice<=1; mode<=0; prior<=0; t<=0; end
        else if(frame) begin
            prior<=keys;
            if(play && !aligning) t<=t+1'b1;
            if(retry) t<=0;
            if(mode==0) begin
                if(tap[0]) begin mode<=choice; t<=0; end
                else if(tap[4] || tap[2]) choice<=choice==1 ? 3 : choice-1'b1;
                else if(tap[3] || tap[1]) choice<=choice==3 ? 1 : choice+1'b1;
            end
        end
    end
    wire [16:0] run_art,sky_art,maze_art;
    wire [12:0] run_fx,sky_fx,maze_fx;
    wire [11:0] run_num,sky_num,maze_num;
    wire signed [6:0] pan;
    runner cloud(clk,reset || mode!=1 || retry,play,tap[4:1],x,y,t,
                 won[0],lost[0],pan,run_art,run_fx,run_num);
    space stars(clk,reset || mode!=2 || retry,play,left,right,up,down,tap[0],x,y,t,
                won[1],lost[1],sky_art,sky_fx,sky_num);
    maze ruins(clk,reset || mode!=3 || retry,play && !aligning,ax,ay,x,y,t,
               level,won[2],lost[2],maze_art,maze_fx,maze_num);
    reg [16:0] sprite,panel;
    reg [12:0] fx;
    reg [11:0] glyph;
    reg [2:0] scene;
    integer dx;
    always @* begin
        scene={1'b0,mode}; fx=0; sprite=0; glyph=0;
        dx=x-(choice==1 ? 55 : choice==2 ? 160 : 265);
        case(mode)
            1: begin sprite=run_art; fx=run_fx; glyph=run_num; end
            2: begin sprite=sky_art; fx=sky_fx; glyph=sky_num; end
            3: begin scene=3+level; sprite=maze_art; fx=maze_fx; glyph=maze_num; end
            default: begin
                if(mag(dx)<=49 && y>=47 && y<=192 && (mag(dx)>=47 || y<=49 || y>=190))
                    fx=t[5] ? 13'h1ffb : 13'h16ff;
                if(y>=40 && y<=46 && mag(dx)<=46-y) fx=13'h1fff;
                if(mag(x-13)+mag(y-228)<=4) fx=tilt ? 13'h14fa : 13'h1f96;
            end
        endcase
        panel=tile(calibrate==1 ? ALIGN_F : calibrate==2 ? ALIGN_R : ALIGN_OK,128,16,x-96,y-112);
        if(mode==3 && calibrate!=0 && panel[16]) begin sprite=panel; fx=0;glyph=0;end
        panel=tile(pause_game ? PAUSE : win ? WIN : LOSE,192,54,x-64,y-93);
        if((win || lose || pause_game) && panel[16]) begin
            sprite=panel; fx=0; glyph=0;
        end
    end
    // RGB444 pipeline. Plane and sprite word reads are registered to infer BRAM.
    // 5 banks avoid padding a non-power-of-two array to 131072 entries.
    (* rom_style="block" *) reg [35:0] plane0[0:16383];
    (* rom_style="block" *) reg [35:0] plane1[0:16383];
    (* rom_style="block" *) reg [35:0] plane2[0:16383];
    (* rom_style="block" *) reg [35:0] plane3[0:16383];
    (* rom_style="block" *) reg [35:0] plane4[0:16383];
    (* rom_style="block" *) reg [7:0] atlas0[0:16383];
    (* rom_style="block" *) reg [7:0] atlas1[0:16383];
    (* rom_style="block" *) reg [7:0] atlas2[0:16383];
    (* rom_style="block" *) reg [7:0] atlas3[0:16383];
    reg [11:0] scenery[0:383],colors[0:255];
    reg [7:0] digits[0:223];
    initial begin
        $readmemh("scene0.mem",plane0); $readmemh("scene1.mem",plane1);
        $readmemh("scene2.mem",plane2); $readmemh("scene3.mem",plane3);
        $readmemh("scene4.mem",plane4);  
        $readmemh("tiles0.mem",atlas0); $readmemh("tiles1.mem",atlas1);
        $readmemh("tiles2.mem",atlas2); $readmemh("tiles3.mem",atlas3);
        $readmemh("scenepal.mem",scenery); $readmemh("spritepal.mem",colors);
        $readmemh("digits.mem",digits);
    end
    wire signed [10:0] moved=$signed({1'b0,x})-pan;
    wire [8:0] skyline=moved<0 ? -moved : moved>319 ? 639-moved : moved;
    wire [16:0] loc=y*320+((mode==1 && y>=22 && y<89) ? skyline : x);
    reg [35:0] bank0,bank1,bank2,bank3,bank4;
    reg [2:0] which_q;
    wire [35:0] word_q=which_q==0 ? bank0 : which_q==1 ? bank1 :
                      which_q==2 ? bank2 : which_q==3 ? bank3 : bank4;
    reg [7:0] tile0,tile1,tile2,tile3;
    reg [1:0] page;
    wire [7:0] index_q=page==0 ? tile0 : page==1 ? tile1 : page==2 ? tile2 : tile3;
    reg valid_q;
    reg [2:0] scene_q;
    reg [12:0] fx_q;
    reg [11:0] label_q;
    reg [11:0] rgb_q;
    wire [5:0] idx=word_q>>(scene_q*6);
    wire [7:0] glyph_row=digits[label_q[10:3]];
    reg [16:0] loc_p;
    (* keep="true" *) reg [16:0] addr_p;
    reg [2:0] scene_p;
    reg [12:0] fx_p;
    reg [11:0] label_p;
    always @(posedge clk) begin
        loc_p<=loc;addr_p<=sprite;scene_p<=scene;fx_p<=fx;label_p<=glyph;
        bank0<=plane0[loc_p[13:0]]; bank1<=plane1[loc_p[13:0]];
        bank2<=plane2[loc_p[13:0]]; bank3<=plane3[loc_p[13:0]]; bank4<=plane4[loc_p[13:0]];
        which_q<=loc_p[16:14]; page<=addr_p[15:14];
        tile0<=atlas0[addr_p[13:0]]; tile1<=atlas1[addr_p[13:0]];
        tile2<=atlas2[addr_p[13:0]]; tile3<=atlas3[addr_p[13:0]];
        valid_q<=addr_p[16]; scene_q<=scene_p; fx_q<=fx_p; label_q<=label_p;
        if(label_q[11] && glyph_row[label_q[2:0]]) rgb_q<=12'hfff;
        else if(valid_q && index_q!=0) rgb_q<=colors[index_q];
        else if(fx_q[12]) rgb_q<=fx_q[11:0];
        else rgb_q<=scenery[{scene_q,idx}];
    end
    assign rgb=rgb_q;
endmodule
