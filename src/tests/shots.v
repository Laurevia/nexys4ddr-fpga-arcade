`timescale 1ns/1ps
module shots;
    reg clk=0,reset=0,frame=0;
    reg [4:0] keys=0,sw=0;
    reg [8:0] x=0; reg [7:0] y=0;
    wire [1:0] mode,choice;
    wire [11:0] rgb;
    wire tilt;
    reg signed [7:0] raw_x=0,raw_y=0;
    arcade_core dut(clk,reset,frame,keys,sw,1'b1,raw_x,raw_y,x,y,mode,choice,rgb,tilt);
    task cycle; begin #1 clk=1; #1 clk=0; end endtask
    task play;
        input integer count,key;
        begin keys=key; repeat(count) begin frame=1; cycle; frame=0; cycle; end end
    endtask
    task home;
        begin reset=1; sw=0; repeat(5) cycle; reset=0; play(1,0); end
    endtask
    task grab;
        input [8*16-1:0] name;
        integer file,n;
        begin
            repeat(45) cycle;
            file=$fopen(name,"wb");
            for(n=0;n<=76801;n=n+1) begin
                x=n%320; y=n/320; cycle;
                if(n>1) $fwrite(file,"%c%c%c",rgb[11:8]*17,rgb[7:4]*17,rgb[3:0]*17);
            end
            $fclose(file);
            $display("FRAME %s mode=%d",name,mode);
        end
    endtask
    integer k,fd,stage,keycode;
    initial begin
        home; grab("00.rgb");
        play(1,1);play(109,0);grab("01.rgb");
        play(40,0);play(1,4);play(18,0);grab("04.rgb");
        sw=16;play(1,0);grab("05.rgb");
        sw=0;play(140,0);play(1,2);play(30,0);grab("12.rgb");
        play(140,0);grab("13.rgb");play(1,16);play(84,0);grab("14.rgb");
        play(60,0);play(1,16);play(36,0);grab("15.rgb");
        play(300,0); if(!dut.lose) $fatal(1,"expected fall");grab("07.rgb");
        home; play(1,8);play(1,1);play(57,0);grab("02.rgb");
        play(11,1);grab("06.rgb");
        home; play(1,8);play(1,1);play(1800,0);
        if(!dut.lose) $fatal(1,"shield");
        grab("08.rgb");
        home; play(1,16);play(1,1);play(20,4);grab("03.rgb");
        play(1,1);grab("16.rgb");play(1,0);raw_x=-21;play(1,1);grab("17.rgb");
        raw_x=0;raw_y=-20;play(1,0);play(1,1);grab("18.rgb");raw_y=0;
        home; play(1,16);play(1,1);
        fd=$fopen("path.txt","r");
        for(stage=0;stage<3;stage=stage+1) begin
            play(30,0);
            if(stage==1) grab("09.rgb");
            if(stage==2) grab("10.rgb");
            keycode=0;
            while(keycode!=99) begin
                if($fscanf(fd,"%d",keycode)!=1) $fatal(1,"route");
                if(keycode!=99) play(1,keycode);
            end
        end
        $fclose(fd);
        if(!dut.win) $fatal(1,"maze victory");
        grab("11.rgb");
        $finish;
    end
endmodule
