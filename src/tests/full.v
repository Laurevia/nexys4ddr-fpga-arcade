`timescale 1ns/1ps
module full;
    reg clk=0,reset=1,frame=0,online=0;
    reg [4:0] keys=0,sw=0;
    reg signed [7:0] ax=0,ay=0;
    reg [8:0] x=0; reg [7:0] y=0;
    wire [1:0] mode,choice;
    wire [11:0] rgb; wire tilt;
    arcade_core d(clk,reset,frame,keys,sw,online,ax,ay,x,y,mode,choice,rgb,tilt);
    always #5 clk=~clk;
    task play;
        input integer n,key;
        begin
            keys=key;
            repeat(n) begin frame=1; @(negedge clk); frame=0; @(negedge clk); end
        end
    endtask
    task restart;
        begin reset=1; sw=0; online=0; ax=0; ay=0; repeat(3) @(negedge clk); reset=0; play(2,0); end
    endtask
    integer i,code,j,fd,maxpower,mask,prev_step;
    // Drive only the real button interface. A deliberate miss is checked
    // separately on every introductory encounter.
    task approach;
        input integer gap;
        begin
            while (!d.lose && d.cloud.phase < 1024-gap*d.cloud.speed) play(1,0);
        end
    endtask
    task pass_one;
        integer old;
        begin
            old=d.cloud.sections;
            approach(21);
            case(d.cloud.kind)
                0,5:code=4;
                1:code=2;
                2:code=d.cloud.lane!=d.cloud.block_lane ? 0 : d.cloud.lane==0 ? 8 : 16;
                3:code=16;
                4:code=8;
                default:$fatal(1,"invalid obstacle");
            endcase
            mask=mask | (1<<d.cloud.kind);
            play(1,code); play(1,0);
            repeat(25) if(!d.lose && d.cloud.sections==old) play(1,0);
            if(d.lose || d.cloud.sections!=old+1) $fatal(1,"encounter %d",old);
        end
    endtask
    initial begin
        restart;play(3,16); if(choice!==3) $fatal(1,"wrap/hold");
        play(1,0);play(1,8);if(choice!==1) $fatal(1,"right");
        online=1;ax=29;ay=-19;play(1,0);
        if(!tilt || d.ax!=3 || d.ay!=4) $fatal(1,"tilt");
        sw=6;play(1,0); if(d.ax!=-3 || d.ay!=-4) $fatal(1,"inverse");
        sw=8;play(1,0); if(d.ax!=-4 || d.ay!=-3) $fatal(1,"swap");
        sw=1;play(1,0); if(tilt || d.ax!=0 || d.ay!=0) $fatal(1,"keys only");
        $display("MENU_TILT_PASS");
        play(1,1);play(20,16);
        if(d.cloud.lane!==0 || d.cloud.foot_x!==100) $fatal(1,"left move");
        play(20,8);
        if(d.cloud.lane!==1 || d.cloud.foot_x!==160) $fatal(1,"held right repeated");
        play(1,0);play(12,8); if(d.cloud.lane!==2) $fatal(1,"right move");
        sw=16; prev_step=d.cloud.phase; play(100,4);sw=0;
        if(d.cloud.phase!==prev_step || d.cloud.jump!=0) $fatal(1,"pause");
        mask=0;
        for(i=0;i<6;i=i+1) begin
            restart;play(1,1);
            for(j=0;j<i;j=j+1) pass_one;
            if(d.cloud.kind==3) play(1,8);
            if(d.cloud.kind==4) play(1,16);
            play(180,0);
            if(!d.lose || d.cloud.sections!=i) $fatal(1,"miss %d",i);
            play(1,1);
            if(d.lose || d.cloud.phase!=0 || d.cloud.coins!=0 || d.cloud.lane!=1) $fatal(1,"retry");
        end
        $display("RUNNER_MISSES_PASS log, gate, crate, wrong-left, gap, wrong-right, pause, restart");
        play(1,0);
        for(i=0;i<60;i=i+1) pass_one;
        if(mask!=63 || d.cloud.coins<6 || d.cloud.speed!=12 || d.lose || d.win) $fatal(1,"long run");
        $display("RUNNER_PASS sections=%0d meters=%0d seals=%0d mask=%h",d.cloud.sections,d.cloud.meters,d.cloud.coins,mask);
        restart;play(1,8);play(1,1);
        maxpower=1;
        for(i=0;i<4500 && !d.win && !d.lose;i=i+1) begin
            // Track the boss and trigger each recharged wave with real button edges.
            code=d.stars.bx>d.stars.px+3 ? 8 : d.stars.px>d.stars.bx+3 ? 16 : 0;
            if(d.stars.charge>=192 && i>0) code=code+1;
            play(1,code);
            if(d.stars.power>maxpower) maxpower=d.stars.power;
        end
        if(!d.win || d.stars.stage!=2 || d.stars.hp!=0 || maxpower<2) $fatal(1,"boss win=%d stage=%d hp=%d power=%d",d.win,d.stars.stage,d.stars.hp,maxpower);
        $display("SHOOTER_PASS frames=%d score=%d maxpower=%d",i,d.stars.score*10,maxpower);
        restart;play(1,8); play(1,1);play(1800,0);
        if(!d.lose) $fatal(1,"idle should lose");
        $display("stationary shield=%d hp=%d stage=%d won=%b",d.stars.shield,d.stars.hp,d.stars.stage,d.win);
        $display("SHIELD_LOSS_PASS");
        restart; play(1,16);play(1,1);
        fd=$fopen("path.txt","r");
        for(j=0;j<3;j=j+1) begin
            play(30,0);
            if(d.ruins.level!==j) $fatal(1,"stage %d",j);
            i=0; code=0;
            while(code!=99) begin
                if($fscanf(fd,"%d",code)!=1) $fatal(1,"path");
                if(code!=99) begin play(1,code); i=i+1; end
            end
            if(d.lose || d.ruins.lives!=3 || (j<2 && d.ruins.level!=j+1) || (j==2 && !d.win))
                $fatal(1,"maze %d failed x=%d y=%d items=%b lives=%d",j,d.ruins.bx,d.ruins.by,d.ruins.items,d.ruins.lives);
            $display("MAZE_CLEAR_PASS stage=%d input_frames=%d",j+1,i);
        end
        play(1,0);play(1,1);play(20,16);
        if(d.ruins.bx<30 || d.ruins.level!=0) $fatal(1,"maze retry/wall");
        restart;play(1,16);play(1,1);play(2,0);
        code=0;
        while(code!=99) begin
            if($fscanf(fd,"%d",code)!=1) $fatal(1,"hazard path");
            if(code!=99) play(1,code);
        end
        play(12,2);
        if(d.ruins.lives!=2) $fatal(1,"pit hazard");
        $fclose(fd);
        play(7200,0);
        if(!d.lose || d.ruins.seconds!=0) $fatal(1,"timeout");
        $display("PIT_WALL_TIMEOUT_PASS");
        $display("FULL_GAME_PASS"); $finish;
    end
endmodule
