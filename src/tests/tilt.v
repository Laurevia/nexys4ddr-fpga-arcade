`timescale 1ns/1ps
// Same routes as full.v, but with signed sensor samples on the game inputs.
// No directional buttons are supplied outside the menu.
module tilt_run;
    reg clk=0,reset=1,frame=0,online=1;
    reg [4:0] keys=0,sw=0;
    reg signed [7:0] ax=0,ay=0;
    wire [1:0] mode,choice;
    wire [11:0] rgb; wire tilt;
    arcade_core d(clk,reset,frame,keys,sw,online,ax,ay,9'd16,8'd60,mode,choice,rgb,tilt);
    always #5 clk=~clk;
    task tick;
        begin frame=1; @(negedge clk); frame=0; @(negedge clk); end
    endtask
    integer fd,stage,keycode;
    initial begin
        repeat(8) @(negedge clk); reset=0;
        ax=-4;ay=5;tick;
        if(!tilt || d.ax!=0 || d.ay!=0) $fatal(1,"dead zone");
        keys=16;tick;keys=1;tick;keys=0;
        fd=$fopen("path.txt","r");
        for(stage=0;stage<3;stage=stage+1) begin
            ax=0;ay=0;repeat(30) tick;
            if(d.ruins.level!==stage) $fatal(1,"stage mismatch");
            keycode=0;
            while(keycode!=99) begin
                if($fscanf(fd,"%d",keycode)!=1) $fatal(1,"missing route");
                if(keycode!=99) begin
                    ay=keycode==8 ? -26 : keycode==16 ? 26 : 0;
                    ax=keycode==4 ? -26 : keycode==2 ? 26 : 0;
                    tick;
                end
            end
            if(d.ruins.lives!=3 || d.lose) $fatal(1,"tilt collision");
        end
        if(!d.win) $fatal(1,"incomplete");
        $fclose(fd);
        reset=1; ax=0; ay=0; tick;reset=0;keys=16;tick;keys=1;tick;keys=0;tick;
        ax=-26;repeat(14) tick;
        if(d.ruins.by>=210 || d.ruins.bx!=32) $fatal(1,"VGA down must roll up");
        online=0;keys=4;tick;
        if(d.ay!=-4) $fatal(1,"up key with sensor disabled");
        keys=0; tick;
        if(tilt || d.ax!=0 || d.ay!=0) $fatal(1,"disconnected sensor");
        $display("TILT_PLAY_PASS 3 mazes via raw sensor, VGA forward, dead zone, no sensor data");
        $finish;
    end
endmodule
