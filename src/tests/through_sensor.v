`timescale 1ns/1ps
// Check signed sensor bytes through the SPI reader, control mapping, maze
// velocities and wall tests. The payloads are stimuli, not board measurements.
module spi_to_maze;
    reg clk=0,reset_n=0,sdi=0,frame=0;
    wire cs,sck,mosi,online,tilt;
    wire signed [7:0] ax,ay;
    wire [1:0] mode,choice;
    wire [11:0] rgb;
    reg [4:0] keys=0;
    reg signed [7:0] srcx=0,srcy=0;
    reg [39:0] response;
    integer tx=0,bitcount=0;
    arcade_accel #(.START_DELAY(32),.SAMPLE_DELAY(20),.HALF_DIV(5)) device(
        .clk(clk),.reset_n(reset_n),.acl_miso(sdi),.acl_sclk(sck),.acl_csn(cs),
        .acl_mosi(mosi),.raw_x(ax),.raw_y(ay),.online(online));
    arcade_core a(clk,!reset_n,frame,keys,5'b0,online,ax,ay,9'd240,8'd136,mode,choice,rgb,tilt);
    always #5 clk=~clk;
    always @(negedge cs) begin
        bitcount=0;
        response=(tx==0) ? 40'h0000f20000 : {16'h0,srcx,srcy,8'h3e};
        sdi=response[39];
    end
    always @(posedge sck) bitcount=bitcount+1;
    always @(negedge sck) if(!cs && bitcount<40) sdi=response[39-bitcount];
    always @(posedge cs) if(reset_n) tx=tx+1;
    task key_frame;
        input integer code;
        begin keys=code; frame=1;@(negedge clk);frame=0;@(negedge clk);end
    endtask
    task change;
        input integer front,side;
        begin
            srcx=front;srcy=side;
            repeat(2) @(posedge cs);
            @(negedge clk);
        end
    endtask
    initial begin
        repeat(4) @(negedge clk);reset_n=1;wait(online);@(negedge clk);
        key_frame(16);key_frame(1);key_frame(0);
        if(!tilt || mode!=3 || a.ruins.bx!=32 || a.ruins.by!=213) $fatal(1,"spawn");
        change(-30,0);repeat(12) key_frame(0);
        if(a.ruins.by>=213 || a.ruins.bx!=32 || a.ay!=-4) $fatal(1,"VGA edge");
        change(30,0);repeat(24) key_frame(0);
        if(a.ruins.by<210 || a.ay!=4) $fatal(1,"switch edge");
        change(0,-28);repeat(18) key_frame(0);
        if(a.ruins.bx<=36 || a.ax!=4) $fatal(1,"right edge");
        change(0,28);repeat(32) key_frame(0);
        if(a.ruins.bx>34 || a.ax!=-4) $fatal(1,"left edge");
        $display("SPI_TO_MAZE_PASS 4 directions from ADXL362 serial samples to maze motion");$finish;
    end
    initial #300000 $fatal(1,"sensor timeout");
endmodule
