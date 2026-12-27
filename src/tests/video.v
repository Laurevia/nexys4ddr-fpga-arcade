`timescale 1ns/1ps
module video_test;
    reg clk=0,reset=1;
    wire [8:0] x; wire [7:0] y;
    wire [11:0] rgb;
    wire hs,vs,frame;
    reg [11:0] d1,d2,d3;
    video scan(clk,reset,d3,x,y,frame,rgb,hs,vs);
    always @(posedge clk) begin d1<={y[5:0],x[5:0]}^12'h6b5; d2<=d1; d3<=d2; end
    always #1 clk=~clk;
    integer n,u,v,pulses=0;
    reg [11:0] ref_pixel;
    initial begin
        repeat(3) @(negedge clk); reset=0;
        repeat(3) @(negedge clk);
        for(n=0;n<840000;n=n+1) begin
            @(negedge clk);
            u=n%800;v=(n/800)%525;
            ref_pixel=u<640 && v<480 ? {v[6:1],u[6:1]}^12'h6b5 : 0;
            if(rgb!==ref_pixel || hs!==(u<656 || u>=752) || vs!==(v<490 || v>=492))
                $fatal(1,"video mismatch at %0d %0d",u,v);
            if(frame) pulses=pulses+1;
        end
        if(pulses!=2) $fatal(1,"frame strobes");
        $display("VGA_SYNC_PASS 840000 clocks, two 640x480 frames"); $finish;
    end
endmodule
