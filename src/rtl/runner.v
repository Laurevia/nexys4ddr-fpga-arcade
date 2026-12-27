`timescale 1ns/1ps
// Cloud Ridge. 1024 substeps per encounter. The courier is projected at
// depth 120, with three lane centres 60 pixels apart at the player's feet.
module runner(
    input wire clk,reset,step,input wire [3:0] tap,
    input wire [8:0] x,input wire [7:0] y,t,
    output wire won,output reg lost,output wire signed [6:0] pan,
    output reg [16:0] art,output reg [12:0] ink,output reg [11:0] num
);
    `include "draw.vh"
    localparam [2:0] LOG=0, GATE=1, BLOCK=2, WEST=3, EAST=4, GAP=5;
    reg [2:0] kind;
    reg [1:0] lane,block_lane,coin_lane;
    reg [7:0] foot_x;
    reg [9:0] phase;
    reg [11:0] sections;
    reg [15:0] rnd,coins;
    reg [5:0] jump,slide;
    reg [4:0] sparkle;
    reg committed;
    reg [5:0] sweep;
    reg look_left;
    // Fade the camera displacement to zero at the bridge horizon.
    wire [7:0] skyline_fade=y<89 ? 89-y : 0;
    wire [5:0] horizon_shift=sweep[5:1]<skyline_fade[7:1] ? sweep[5:2] : skyline_fade[7:2];
    assign pan=look_left ? $signed({1'b0,horizon_shift}) : -$signed({1'b0,horizon_shift});
    wire [7:0] runner_x=look_left ? foot_x-sweep[5:1] : foot_x+sweep[5:1];
    reg [7:0] depth[0:255],paving[0:255];
    reg [5:0] lift[0:63];
    initial begin
        $readmemh("depth.mem",depth);
        $readmemh("paving.mem",paving);
        $readmemh("jump.mem",lift);
    end
    assign won=1'b0; // endless run
    wire [3:0] speed=sections<4 ? 6 : sections<10 ? 8 : sections<18 ? 10 : 12;
    // Signal action at ~0.6 s before impact, at all four speeds.
    wire cue=phase>=1024-36*speed;
    wire [10:0] next_phase={1'b0,phase}+speed;
    wire impact=next_phase[10];
    wire corner=kind==WEST || kind==EAST;
    wire turn_ok=(kind==WEST && tap[3] && !tap[2]) || (kind==EAST && tap[2] && !tap[3]);
    wire [1:0] next_lane=corner || tap[3]==tap[2] ? lane :
        tap[3] ? (lane==0 ? 0 : lane-1'b1) : (lane==2 ? 2 : lane+1'b1);
    wire [7:0] target=next_lane==0 ? 100 : next_lane==1 ? 160 : 220;
    wire [5:0] height=lift[jump];
    wire unsafe=corner ? !(committed || turn_ok) :
        kind==BLOCK ? (lane==block_lane) :
        kind==GATE ? slide==0 : height<10;
    wire [16:0] meters={sections,phase[9:5]};
    wire [19:0] dist_d,gold_d;
    decimal d1(clk, meters>99999 ? 17'd99999 : meters,dist_d);
    decimal d2(clk,{1'b0,coins},gold_d);
    // Gold seals cross the runner at 1/4, 1/2, and 3/4 of a section.
    wire collect=phase[9:8]!=3 && phase[8]!=next_phase[8] && lane==coin_lane;
    function [2:0] pick_event;
        input [11:0] n;
        input [2:0] bits;
        begin
            case(n)
                0:pick_event=GATE;
                1:pick_event=BLOCK;
                2:pick_event=WEST;
                3:pick_event=GAP;
                4:pick_event=EAST;
                default:pick_event=bits<6 ? bits : bits==6 ? BLOCK : LOG;
            endcase
        end
    endfunction
    wire [2:0] upcoming=pick_event(sections,rnd[11:9]);
    always @(posedge clk) begin
        if(reset) begin
            lane<=1; foot_x<=160; phase<=0; sections<=0; coins<=0;
            jump<=0; slide<=0; sparkle<=0; committed<=0; lost<=0;
            sweep<=0; look_left<=0; kind<=LOG; rnd<=16'h9db3; block_lane<=1; coin_lane<=1;
        end else if(step && !lost) begin
            if(sparkle!=0) sparkle<=sparkle-1'b1;
            if(collect) begin
                if(coins!=65535) coins<=coins+1'b1;
                sparkle<=12;
            end
            lane<=next_lane;
            if(foot_x<target) foot_x<=foot_x+6;
            if(foot_x>target) foot_x<=foot_x-6;
            if(corner && turn_ok) committed<=1;
            if(corner && committed && phase>=768) begin
                look_left<=kind==WEST;
                if(sweep<46) sweep<=sweep+2;
            end else if(sweep!=0) sweep<=sweep-2;
            if(jump!=0) jump<=jump-1'b1;
            else if(slide!=0) slide<=slide-1'b1;
            else if(tap[1]) jump<=44;
            else if(tap[0]) slide<=38;
            if(impact && unsafe) lost<=1;
            else begin
                phase<=next_phase[9:0];
                if(impact) begin
                    if(sections!=4095) sections<=sections+1'b1;
                    rnd<={rnd[14:0],rnd[15]^rnd[13]^rnd[12]^rnd[10]};
                    committed<=0;
                    kind<=upcoming;
                    block_lane<=sections==1 ? 1 : rnd[5:4]==3 ? 1 : rnd[5:4];
                    coin_lane<=(upcoming==WEST || upcoming==EAST) ? next_lane :
                        sections==0 ? 1 : sections==1 ? 0 :
                        rnd[7:6]==3 ? 1 : rnd[7:6];
                end
            end
        end
    end
    // Precompute perspective variables in blanking. These values are constant
    // for every visible pixel of a frame. Avoid combinational division.
    wire [7:0] far_z=depth[~phase[9:2]];
    wire [7:0] z0=depth[{2'b00,~phase[7:2]}];
    wire [7:0] z1=depth[{2'b01,~phase[7:2]}];
    wire [7:0] z2=depth[{2'b10,~phase[7:2]}];
    reg [7:0] hz,player_y;
    reg [15:0] pose,hint;
    reg [7:0] gx[0:2],gy[0:2],gr[0:2];
    wire [7:0] cz[0:2];
    assign cz[0]=z0; assign cz[1]=z1; assign cz[2]=z2;
    integer k;
    always @(posedge clk) begin
        hz<=far_z;
        player_y<=200-height;
        for(k=0;k<3;k=k+1) begin
            gx[k]<=coin_lane==0 ? 160-(cz[k]>>1) : coin_lane==2 ? 160+(cz[k]>>1) : 160;
            gy[k]<=76+cz[k]-(cz[k]>>3);
            gr[k]<=2+(cz[k]>>4);
        end
        if(jump!=0) pose<=POSE4;
        else if(slide!=0) pose<=POSE5;
        else case(t[4:3])
            0:pose<=POSE0;1:pose<=POSE1;2:pose<=POSE2;default:pose<=POSE3;
        endcase
        case(kind)
            GATE:hint<=H_DUCK;
            BLOCK:hint<=H_LANE;
            WEST:hint<=committed ? H_GO : H_LEFT;
            EAST:hint<=committed ? H_GO : H_RIGHT;
            default:hint<=H_JUMP;
        endcase
    end
    wire [7:0] d=y-80;
    wire [7:0] stone=paving[d]+phase[7:0];
    wire [8:0] width_d=(d>>1)+(d>>2);
    wire [8:0] adx=x>=160 ? x-160 : 160-x;
    wire [8:0] bw=(hz>>1)+(hz>>2);
    wire [7:0] by=80+hz;
    wire [7:0] bh=3+(hz>>3);
    wire [7:0] obj_x=block_lane==0 ? 160-(hz>>1) : block_lane==2 ? 160+(hz>>1) : 160;
    wire [8:0] bx=x>=obj_x ? x-obj_x : obj_x-x;
    wire [8:0] shadow_x=x>=runner_x ? x-runner_x : runner_x-x;
    wire [7:0] row=by-y;
    wire [7:0] wood_x=x+row;
    wire [7:0] edge_y=by-(hz>>2);
    reg [16:0] candidate;
    integer i,dx,dy;
    always @* begin
        ink=0; art=0;num=0;dx=0;dy=0;candidate=0;
        if(y<21) begin
            if(x<100) num=number(x-30,y-5,5,dist_d);
            else num=number(x-260,y-5,5,gold_d);
            if(sparkle!=0 && x>=260 && x<302 && y==18) ink=13'h1ff5;
        end
        if(y>=90 && y<219) begin
            // Moving paving joints, inlaid jade trim and lamp stones.
            if(adx<width_d && stone[5:0]<(d>>5)+1) ink=13'h1865;
            if(adx<width_d && stone[5:0]==5) ink=13'h1fda;
            if(adx>=width_d && adx<width_d+3) ink=13'h1ffb;
            if(adx>=width_d+3 && adx<width_d+8) ink=stone[6] ? 13'h1146 : 13'h1277;
            if(adx>=width_d+4 && adx<width_d+7 && stone[7:5]==0) ink=13'h17ff;
            if(adx>=width_d+8 && adx<width_d+10) ink=13'h1fd7;
            if(adx>=width_d+10 && adx<width_d+13 && stone[7:5]==0) ink=13'h1a43;
        end
        if(y>=70 && y<219) begin
            case(kind)
              LOG: if(row<bh && adx<bw) begin
                 ink=wood_x[3] ? 13'h1f82 : 13'h1b32;
                 if(row<2) ink=13'h1423;
                 if(row==bh-1 || row==bh-2) ink=13'h1fe9;
              end
              GAP: if(row<bh && adx<width_d+2)
                 ink=row<2 || row==bh-1 ? 13'h1f64 : row>bh/2 ? 13'h1425 : 13'h1214;
              BLOCK: if(row<bh+bh && bx<bh+1) begin
                 ink=bx+3>=bh || row<2 ? 13'h1324 : 13'h1b33;
                 if(row+4>=bh+bh) ink=13'h1fc6;
                 if(bx+2>=mag(row-bh) && bx<=mag(row-bh)+1) ink=13'h1ff9;
              end
              GATE: if(adx<bw+3 && row<(hz>>2)+bh) begin
                 if(adx+4>=bw) ink=13'h1134;
                 else if(row>=(hz>>2)) begin
                    ink=wood_x[3] ? 13'h1236 : 13'h1079;
                    if(row==(hz>>2) || row==(hz>>2)+1) ink=13'h17ff;
                 end
              end
              default: begin
                 // A side span replaces the straight path at a turn.
                 if(y>=edge_y && y<=by && (kind==WEST ? x<160 : x>=160))
                    ink=y==edge_y || row<2 ? 13'h1ffb : row<4 || y==edge_y+1 ? 13'h1266 :
                        x[4:0]==0 ? 13'h1865 : x[5] ? 13'h1d86 : 13'h1e97;
                 if(row<(hz>>2)+8 && adx<bw && row>=(hz>>2)) begin
                    ink=committed ? 13'h1066 : 13'h1724;
                    if(((kind==WEST ? 319-x : x)+mag(row-(hz>>2)-4))%16<4) ink=13'h1ff9;
                 end
              end
            endcase
            for(i=2;i>=0;i=i-1) begin
                dx=mag(x-gx[i]);dy=mag(y-gy[i]);
                if(phase[9:8]<3-i && dx<=gr[i] && dy<=gr[i] && dx+dy<=gr[i]+(gr[i]>>1)) begin
                    ink=dx==gr[i] || dy==gr[i] ? 13'h1c63 : 13'h1fd3;
                    if(dx+dy<=(gr[i]>>1)) ink=13'h1a42;
                    if(y<gy[i] && x<gx[i]) ink=13'h1ffa;
                end
            end
            if(shadow_x+mag(y-201)*4<15) ink=13'h1434;
            if(sparkle>0 && shadow_x>=14 && shadow_x<=16 && (y+sparkle==179 || y+sparkle==190)) ink=13'h1ff9;
            candidate=tile(pose,32,40,x-runner_x+16,y-player_y+39);
            if(candidate[16]) art=candidate;
        end
        candidate=tile(hint,48,16,x-136,y-221);
        if(candidate[16]) art=candidate;
        // Time to contact: fills from either side. Coral marks the action window.
        if(y>=225 && y<=232 && adx>=28 && adx<=67)
            ink=(67-adx)*6<=phase[9:2] ? (cue ? 13'h1f74 : 13'h14ec) : 13'h1456;
    end
endmodule
