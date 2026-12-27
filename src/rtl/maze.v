`timescale 1ns/1ps
module maze(
    input wire clk,reset,step,
    input wire signed [3:0] ax,ay,
    input wire [8:0] x,input wire [7:0] y,t,
    output reg [1:0] level,output reg won,lost,
    output reg [16:0] art,output reg [12:0] ink,output reg [11:0] num
);
    `include "draw.vh"
    // World coordinates use 4 fractional bits. Map origin (8,29), 16-pixel tiles.
    reg [18:0] wall[0:47],pit[0:47];
    reg [8:0] points[0:23];
    initial begin
        $readmemh("wall.mem",wall); $readmemh("pit.mem",pit);
        $readmemh("points.mem",points);
    end
    reg signed [13:0] px,py;
    reg signed [7:0] vx,vy;
    reg [4:0] items;
    reg [1:0] lives,minutes;
    reg [5:0] seconds,frame;
    reg [5:0] stun;
    reg spawn;
    wire [8:0] startxy=points[{level,3'd0}];
    wire [8:0] bx=px[12:4];
    wire [7:0] by=py[11:4];
    wire [8:0] col=bx-8;
    wire [7:0] row=by-29;
    wire hazard=pit[{level,row[7:4]}][col[8:4]];
    wire exit_cell=col[8:4]==17 && row[7:4]==1;
    wire [2:0] gems=items[0]+items[1]+items[2]+items[3]+items[4];
    wire [19:0] sec;
    decimal sec_bcd(clk,{11'd0,seconds},sec);
    function signed [7:0] velocity;
        input signed [7:0] old;
        input signed [3:0] push;
        integer vel;
        begin
            vel=old;
            if(vel>0) vel=vel-1-(vel>>>4);
            if(vel<0) vel=vel+1+((-vel)>>>4);
            vel=vel+push;
            velocity=vel>34 ? 34 : vel< -34 ? -34 : vel;
        end
    endfunction
    function blocked;
        input [8:0] cx;
        input [7:0] cy;
        reg [8:0] l,rgt;
        reg [7:0] top,bot;
        reg [18:0] row1,row2;
        begin
            l=cx-14; rgt=cx-2; top=cy-35; bot=cy-23;
            row1=wall[{level,top[7:4]}]; row2=wall[{level,bot[7:4]}];
            blocked=row1[l[8:4]] || row1[rgt[8:4]] || row2[l[8:4]] || row2[rgt[8:4]];
        end
    endfunction
    wire signed [7:0] sx=velocity(vx,ax),sy=velocity(vy,ay);
    wire signed [13:0] nx=px+sx,ny=py+sy;
    wire stopx=blocked(nx[12:4],by);
    wire stopy=blocked(stopx ? bx : nx[12:4],ny[11:4]);
    wire [4:0] touch;
    wire [8:0] gemx[0:4],gemy[0:4];
    genvar k;
    generate for(k=0;k<5;k=k+1) begin : locations
        localparam [2:0] IDX=k+1;
        wire [8:0] p=points[{level,IDX}];
        assign gemx[k]=16+{p[4:0],4'd0};
        assign gemy[k]=37+{p[8:5],4'd0};
        assign touch[k]=col[8:4]==p[4:0] && row[7:4]==p[8:5];
    end endgenerate
    always @(posedge clk) begin
        if(reset) begin
            level<=0; lives<=3; items<=0; minutes<=2; seconds<=0; frame<=0;
            spawn<=1; won<=0; lost<=0; stun<=0; px<=0; py<=0; vx<=0; vy<=0;
        end else if(spawn) begin
            px<=(16+startxy[4:0]*16)*16; py<=(37+startxy[8:5]*16)*16;
            vx<=0; vy<=0; spawn<=0;
        end else if(step && !won && !lost) begin
            if(frame==59) begin
                frame<=0;
                if(seconds==0) begin seconds<=59; minutes<=minutes-1'b1; end
                else seconds<=seconds-1'b1;
            end else frame<=frame+1'b1;
            if(exit_cell && &items) begin
                if(level==2) won<=1;
                else begin
                    level<=level+1'b1; spawn<=1; items<=0; stun<=24;
                    minutes<=2; seconds<=0; frame<=0; lives<=3;
                end
            end else if(minutes==0 && seconds==1 && frame==59) lost<=1;
            else if(hazard) begin
                if(lives==1) begin lost<=1; lives<=0; end
                else begin lives<=lives-1'b1; spawn<=1; stun<=38; end
            end else if(stun!=0) stun<=stun-1'b1;
            else begin
                items<=items | touch;
                if(stopx) vx<=-(sx>>>2); else begin px<=nx; vx<=sx; end
                if(stopy) vy<=-(sy>>>2); else begin py<=ny; vy<=sy; end
            end
        end
    end
    integer i,dx,dy;
    reg [16:0] candidate;
    always @* begin
        art=0; ink=0; num=0; dx=0; dy=0;
        if(x>=136 && x<144) num=number(x-136,y-5,1,gems);
        if(x>=194) num=number(x-194,y-5,5,{2'd0,4'd0,2'd0,minutes,4'ha,sec[7:0]});
        for(i=0;i<3;i=i+1) begin
            candidate=tile(HEART,16,16,x-253-18*i,y-3);
            if(i<lives && candidate[16]) art=candidate;
        end
        // Flickering torches occupy wall tiles only.
        if(y>=24 && (x[3:0]==0 || x[3:0]==1) && y[3:0]==(t[3]?12:13) &&
            ((x==32 && (y==92 || y==93 || y==156 || y==157)) ||
             (x==208 && (y==188 || y==189)) || (x==272 && (y==156 || y==157))) &&
            wall[{level,y[7:4]-4'd1}][x[8:4]-1]) ink=13'h1ff9;
        for(i=0;i<5;i=i+1) begin
            dx=x-gemx[i];dy=y-gemy[i]+t[4];
            candidate=tile(GEM,16,16,dx+8,dy+8);
            if(!items[i] && candidate[16]) art=candidate;
            if(!items[i] && t[4] && ((dx==5 && mag(dy+5)<3)||(dy==-5 && mag(dx-5)<3))) ink=13'h1fff;
        end
        if(mag(x-288)<5 && mag(y-50)<6) begin
            if(!(&items)) begin
                if(mag(x-288)<=3 && y>=49 && y<=53) ink=13'h1fd5;
                else if(mag(x-288)==2 || y==46) ink=13'h1fff;
                else ink=13'h1525;
            end else if(t[3]) ink=13'h1aff;
        end
        candidate=tile(BALL,16,16,x-bx+8,y-by+8);
        if(candidate[16] && (stun==0 || !t[2])) art=candidate;
    end
endmodule
