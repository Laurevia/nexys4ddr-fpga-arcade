`timescale 1ns/1ps
// End-to-end check of the final VGA path. After driving normal key events
// on frame strobes, hold the game still and capture one physical raster.
module scan_capture;
    reg clk=0,reset=0,strobe=0,scan_reset=1;
    reg [4:0] keys=0;
    wire [8:0] x;
    wire [7:0] y;
    wire [1:0] choice,mode;
    wire [11:0] color,rgb;
    wire tilt,frame,hs,vs;
    arcade_core dut(clk,reset,strobe,keys,5'd0,1'b1,8'd0,8'd0,x,y,mode,choice,color,tilt);
    video scan(clk,scan_reset,color,x,y,frame,rgb,hs,vs);
    task cycle; begin #1 clk=1; #1 clk=0; end endtask
    task keys_for;
        input integer n,key;
        begin keys=key;repeat(n) begin strobe=1;cycle;strobe=0;cycle;end end
    endtask
    task home;
        begin reset=1;scan_reset=1;repeat(5) cycle;reset=0;keys_for(1,0);end
    endtask
    task grab;
        input [8*16-1:0] name;
        integer file,n,h,v;
        begin
            scan_reset=1;repeat(45) cycle;
            file=$fopen(name,"wb");scan_reset=0;repeat(3) cycle;
            for(n=0;n<420000;n=n+1) begin
                h=n%800;v=n/800;cycle;
                if(hs!==(h<656 || h>=752) || vs!==(v<490 || v>=492)) $fatal(1,"sync at %0d,%0d",h,v);
                if(h<640 && v<480) $fwrite(file,"%c%c%c",rgb[11:8]*17,rgb[7:4]*17,rgb[3:0]*17);
                else if(rgb!==0) $fatal(1,"blanking");
            end
            $fclose(file);
        end
    endtask
    initial begin
        home;grab("00.rgb");
        keys_for(1,1);keys_for(109,0);grab("01.rgb");
        home;keys_for(1,8);keys_for(1,1);keys_for(57,0);grab("02.rgb");
        home;keys_for(1,16);keys_for(1,1);keys_for(20,4);grab("03.rgb");
        keys_for(1,1);grab("16.rgb");
        $finish;
    end
endmodule
