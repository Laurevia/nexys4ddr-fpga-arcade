`timescale 1ns/1ps
module alignment;
    reg clk=0,reset=1,frame=0;
    reg [4:0] keys=0,sw=0;
    reg signed [7:0] sx=0,sy=0;
    wire [1:0] mode,choice;
    wire [11:0] rgb;
    wire tilt;
    arcade_core d(clk,reset,frame,keys,sw,1'b1,sx,sy,9'd140,8'd116,mode,choice,rgb,tilt);
    always #5 clk=~clk;
    task tick;
        input integer key;
        begin keys=key; frame=1; @(negedge clk); frame=0; @(negedge clk); end
    endtask
    task press;
        begin tick(0);tick(1);tick(0);end
    endtask
    integer s,hi,vj,fwd,rt;
    reg [5:0] before_cal;
    task measure;
        input integer front,right,expect_x,expect_y;
        begin
            sx=s ? front : right;
            sy=s ? right : front;
            #1;
            if(d.ax!==expect_x || d.ay!==expect_y) $fatal(1,"map %d %d %d got %d %d",s,hi,vj,d.ax,d.ay);
        end
    endtask
    initial begin
        for(s=0;s<2;s=s+1) for(hi=0;hi<2;hi=hi+1) for(vj=0;vj<2;vj=vj+1) begin
            sx=0;sy=0;reset=1;tick(0);reset=0;tick(16);tick(1);tick(0);
            before_cal=d.ruins.frame;
            tick(1);if(d.calibrate!=1) $fatal(1,"enter");
            sx=15;sy=16;press;if(d.calibrate!=1) $fatal(1,"reject diagonal");
            fwd=hi ? 26 : -26; rt=vj ? 26 : -26;
            sx=s ? fwd : 0;sy=s ? 0 : fwd;press;
            if(d.calibrate!=2) $fatal(1,"front");
            press;if(d.calibrate!=2) $fatal(1,"same axis");
            sx=s ? 0 : rt;sy=s ? rt : 0;press;
            if(d.calibrate!=3 || d.ruins.frame!=before_cal) $fatal(1,"calibration timer");
            sx=0;sy=0;tick(0);if(d.calibrate!=0) $fatal(1,"level resume");
            measure(fwd,0,0,-4);measure(-fwd,0,0,4);
            measure(0,rt,4,0);measure(0,-rt,-4,0);measure(0,0,0,0);
            press;sw=1;tick(0);if(d.calibrate!=0) $fatal(1,"cancel");sw=0;
        end
        $display("ALIGN_PASS 8 sensor orientations, 4 directions, ambiguous/same-axis reject, timer hold, cancel");
        $finish;
    end
endmodule
