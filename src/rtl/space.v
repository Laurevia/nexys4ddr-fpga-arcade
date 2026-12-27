`timescale 1ns/1ps
module space(
    input wire clk,reset,step,left,right,up,down,fire,
    input wire [8:0] x,input wire [7:0] y,t,
    output reg won,lost,
    output reg [16:0] art,output reg [12:0] ink,output reg [11:0] num
);
    `include "draw.vh"
    reg [8:0] px;
    reg [7:0] py,bx,hp,charge;
    reg toward_left;
    reg [1:0] stage,power;
    reg [3:0] shield,combo;
    reg [6:0] safe;
    reg [5:0] pulse;
    reg [8:0] wave_x,blast_x;
    reg [7:0] wave_y,blast_y;
    reg [4:0] flash;
    reg [16:0] score;
    reg [7:0] chain;
    reg [2:0] reload_time,slot;
    reg [8:0] sx[0:5];
    reg [7:0] sy[0:5];
    reg [5:0] volley;
    reg [1:0] bank;
    reg [8:0] ex[0:19];
    reg [7:0] ey[0:19];
    reg signed [2:0] ev[0:19];
    reg [7:0] respawn[0:2];
    reg [8:0] dropx;
    reg [7:0] dropy;
    wire [19:0] bcd;
    decimal score_d(clk,score,bcd);
    reg [8:0] aim[0:3];
    wire [7:0] full=160+stage*32;
    wire blast=fire && charge>=192;
    wire [5:0] swing=t[6] ? ~t[5:0] : t[5:0];
    wire [8:0] drone_x[0:2];
    wire [7:0] drone_y[0:2];
    assign drone_x[0]=27+swing;
    assign drone_x[1]=293-swing;
    assign drone_x[2]=98+2*swing;
    assign drone_y[0]=87+{1'b0,swing[5:2]};
    assign drone_y[1]=111-{1'b0,swing[5:2]};
    assign drone_y[2]=116+(swing>>3);
    // 6 volleys in flight, 4 banks of 5 independently moving enemy bolts.
    wire [5:0] core_hit,intercept;
    wire [17:0] kills;
    wire [19:0] hit;
    wire [2:0] body;
    genvar g,h;
    generate
        for(g=0;g<6;g=g+1) begin : beams
            assign core_hit[g]=sy[g]>38 && sy[g]<=75 && mag(sx[g]-bx)<(power==3 ? 50 : 34);
            for(h=0;h<3;h=h+1) begin : drones
                assign kills[h*6+g]=respawn[h]==0 && mag(sx[g]-drone_x[h])<20 && mag(sy[g]-drone_y[h])<10;
            end
            assign intercept[g]=kills[g] || kills[6+g] || kills[12+g];
        end
        for(g=0;g<20;g=g+1) begin : collision
            assign hit[g]=ey[g]!=0 && mag(ex[g]-px)<8 && mag(ey[g]-py)<9;
        end
        for(g=0;g<3;g=g+1) begin : contact
            assign body[g]=respawn[g]==0 && mag(px-drone_x[g])<16 && mag(py-drone_y[g])<15;
        end
    endgenerate
    wire [3:0] damage=blast ? 12 : |core_hit ? {2'b0,power}+1'b1 : 0;
    wire [16:0] reward=(|kills ? 20+combo*2 : 0)+(|core_hit ? 5 : 0);
    integer i;
    always @(posedge clk) begin
        if(reset) begin
            px<=160; py<=187; bx<=160; toward_left<=0; hp<=160; stage<=0;
            power<=1; shield<=8; safe<=60; charge<=192; score<=0; combo<=0; chain<=0;
            pulse<=0; flash<=0; dropx<=0; dropy<=0; wave_x<=0; wave_y<=0; blast_x<=0; blast_y<=0;
            bank<=0; volley<=10; reload_time<=0; slot<=0; won<=0; lost<=0;
            for(i=0;i<6;i=i+1) begin sx[i]<=0; sy[i]<=0; end
            for(i=0;i<4;i=i+1) aim[i]<=160;
            for(i=0;i<20;i=i+1) begin ex[i]<=0; ey[i]<=0; ev[i]<=0; end
            for(i=0;i<3;i=i+1) respawn[i]<=0;
        end else if(step && !won && !lost) begin
            if(left && px>25) px<=px-3; else if(right && px<294) px<=px+3;
            if(up && py>131) py<=py-3; else if(down && py<194) py<=py+3;
            if(t[0] || stage==2) begin
                if(bx>=238) toward_left<=1;
                if(bx<=82) toward_left<=0;
                bx<=toward_left ? bx-1'b1 : bx+1'b1;
            end
            if(flash!=0) flash<=flash-1'b1;
            if(pulse!=0) pulse<=pulse-1'b1;
            if(safe!=0) safe<=safe-1'b1;
            if(charge<192) charge<=charge+1'b1;
            if(chain!=0) chain<=chain-1'b1; else combo<=0;
            if(reward!=0 && score<99900) score<=score+reward;
            if(dropy!=0) begin
                if(mag(dropx-px)<22 && mag(dropy-py)<20) begin
                    if(power<3) power<=power+1'b1;
                    else if(charge<158 && !blast) charge<=charge+34;
                    dropy<=0;
                end else dropy<=dropy>209 ? 0 : dropy+1'b1;
            end
            for(i=0;i<3;i=i+1) begin
                if(respawn[i]!=0) respawn[i]<=respawn[i]-1'b1;
                else if(|kills[i*6+:6]) begin
                    respawn[i]<=145; flash<=17; blast_x<=drone_x[i]; blast_y<=drone_y[i];
                    dropx<=drone_x[i]; dropy<=drone_y[i]; chain<=210;
                    if(combo<9) combo<=combo+1'b1;
                end
            end
            for(i=0;i<6;i=i+1) begin
                if(sy[i]!=0) sy[i]<=intercept[i] || core_hit[i] || sy[i]<40 ? 0 : sy[i]-5;
            end
            if(reload_time==0) begin
                reload_time<=6; sx[slot]<=px; sy[slot]<=py-22; slot<=slot==5 ? 0 : slot+1'b1;
            end else reload_time<=reload_time-1'b1;
            if(volley==0) begin volley<=34-stage*6; bank<=bank+1'b1; end
            else volley<=volley-1'b1;
            for(i=0;i<20;i=i+1) begin
                if(blast) ey[i]<=0;
                else if(volley==0 && bank==i/5) begin
                    // Outer cannons converge or fan out. Center shot aims at current x.
                    ex[i]<=bx+((i%5)-2)*27; ey[i]<=76;
                    if(i%5==2) begin aim[i/5]<=px; ev[i]<=0; end
                    else ev[i]<=bank[0] ? 2-(i%5) : ((i%5)<2 ? -1 : 1);
                end else if(ey[i]!=0) begin
                    if(i%5==2) begin
                        if(ex[i]+3<aim[i/5]) ex[i]<=ex[i]+4;
                        else if(ex[i]>aim[i/5]+3) ex[i]<=ex[i]-4;
                        else ex[i]<=aim[i/5];
                    end else ex[i]<=$signed({1'b0,ex[i]})+$signed(ev[i]);
                    ey[i]<=ey[i]>208 || ex[i]<4 || ex[i]>315 ? 0 : ey[i]+2;
                end
            end
            if(blast) begin charge<=0; pulse<=30; safe<=45; wave_x<=px; wave_y<=py; end
            if(|core_hit) begin flash<=8; blast_x<=bx; blast_y<=63; end
            if(hp<=damage) begin
                if(stage==2) begin won<=1; hp<=0; end
                else begin
                    stage<=stage+1'b1; hp<=full+32; safe<=90; charge<=192; shield<=8;
                    for(i=0;i<20;i=i+1) ey[i]<=0;
                    for(i=0;i<6;i=i+1) sy[i]<=0;
                    for(i=0;i<3;i=i+1) respawn[i]<=0;
                end
            end else begin
                hp<=hp-damage;
                if((|hit || |body) && safe==0 && !blast) begin
                    safe<=52; shield<=shield-1'b1; combo<=0;
                    if(shield==1) lost<=1;
                end
            end
        end
    end
    integer j,dx,dy,rad,star_x,star_y;
    reg [16:0] candidate;
    always @* begin
        ink=0; art=0; num=0; dx=0; dy=0;
        star_x=(x+((y-t)&8'hc0))&63;
        star_y=(y-t)&63;
        if(y>28 && y<215 && ((star_x==12 && star_y<5) || (star_y==2 && mag(star_x-12)<=2))) ink=13'h1bdf;
        if(y<26) begin
            if(x<90) num=number(x-31,y-4,6,{bcd,4'd0});
            else if(x>256) num=number(x-264,y-4,2,stage+1);
            if(y>=17 && y<22 && x>=100 && x<220 && x%5!=4)
                ink=(x-100)*full<hp*120 ? (x<160 ? 13'h1f47 : 13'h1f95) : 13'h1424;
            if(y>=6 && y<15 && x>=289 && x<310 && (x-289)%7<5)
                ink=x<289+power*7 ? 13'h16ef : 13'h1345;
        end
        if(y>=223 && y<232) begin
            if(x>=30 && x<86 && (x-30)%7<6) ink=x<30+shield*7 ? 13'h13ef : 13'h1245;
            if(x>=232 && x<280 && x[2:0]!=7) ink=(x-232)*4<charge ? 13'h1fb5 : 13'h1456;
        end
        if(combo!=0 && x<24) num=number(x-5,y-27,2,{4'hc,combo});
        candidate=tile(BOSS,160,48,x-bx+80,y-39);
        if(candidate[16]) art=candidate;
        for(j=0;j<3;j=j+1) begin
            candidate=tile(DRONE,32,24,x-drone_x[j]+16,y-drone_y[j]+12);
            if(respawn[j]==0 && candidate[16]) art=candidate;
        end
        if(dropy!=0 && mag(x-dropx)+mag(y-dropy)<7)
            ink=mag(x-dropx)+mag(y-dropy)<3 ? 13'h1fff : 13'h13eb;
        for(j=0;j<6;j=j+1) begin
            dx=mag(x-sx[j]); dy=mag(y-sy[j]);
            if(sy[j]!=0 && dy<=5 && (mag(dx-10)<=1 || (power>=2 && dx<=1) || (power>=3 && mag(dx-19)<=1)))
                ink=(dx==0 || dx==10 || dx==19) ? 13'h1dff : 13'h11be;
        end
        for(j=0;j<20;j=j+1) begin
            dx=mag(x-ex[j]); dy=mag(y-ey[j]);
            if(ey[j]!=0 && dx<=2 && dy<=3 && dx+dy<=4)
                ink=(dx<=1 && dy<=1) ? 13'h1fe8 : 13'h1f36;
        end
        rad=mag(x-wave_x)+mag(y-wave_y);
        if(pulse!=0 && mag(rad-(30-pulse)*12)<3 && y>28 && y<215) ink=13'h18ff;
        candidate=tile(BOOM,48,48,x-blast_x+24,y-blast_y+24);
        if(flash!=0 && candidate[16] && mag(x-blast_x)+mag(y-blast_y)<flash+7) art=candidate;
        candidate=tile(SHIP,64,64,x-px+32,y-py+25);
        if(candidate[16]) art=candidate;
        if(safe!=0 && t[2] && mag(x-px)+mag(y-py)==26) ink=13'h16ff;
    end
endmodule
