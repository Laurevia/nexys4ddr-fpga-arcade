`timescale 1ns/1ps
module smoke;
    reg clk=0,reset=1,frame=0;
    reg [4:0] keys=0,sw=0;
    wire [1:0] mode,choice;
    wire [11:0] rgb;
    wire tilt;
    reg passed=0;
    arcade_core dut(clk,reset,frame,keys,sw,1'b1,8'd0,8'd0,9'd40,8'd60,mode,choice,rgb,tilt);
    always #5 clk=~clk;
    task play;
        input integer n,key;
        begin
            keys=key;
            repeat(n) begin frame=1; @(negedge clk); frame=0; @(negedge clk); end
        end
    endtask
    task restart;
        begin reset=1; repeat(3) @(negedge clk); reset=0; play(2,0); end
    endtask
    initial begin
        restart;
        if(choice!==1 || mode!==0 || ^rgb===1'bx) $finish;
        play(1,1); play(100,0); play(1,8);
        if(mode!==1 || dut.cloud.lane!==2 || dut.cloud.phase!==606) $finish;
        sw=16; play(6,2); sw=0;
        if(dut.cloud.phase!==606) $finish;
        play(48,0);play(1,4);play(22,0);
        if(dut.lose || dut.cloud.sections!==1 || dut.cloud.coins!==2) $finish;
        restart; play(2,8); play(1,1); play(12,0); play(1,1);
        if(mode!==2 || dut.stars.hp!==148 || dut.stars.pulse!==30) $finish;
        restart; play(1,16); play(1,1); play(20,4);
        if(mode!==3 || dut.ruins.by>=213 || dut.ruins.bx!==32) $finish;
        passed=1;
        $display("ARCADE_SMOKE_PASS");
        $finish;
    end
endmodule
