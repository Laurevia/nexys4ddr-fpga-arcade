`timescale 1ns/1ps
// 25.2 MHz / (800 * 525) = 60 Hz. A 2x2 block represents one game pixel.
module video(
    input wire clk,reset,input wire [11:0] color,
    output wire [8:0] x,output wire [7:0] y,output wire frame,
    output reg [11:0] rgb,output reg hs,vs
);
    reg [9:0] h,v;
    reg [2:0] visible,h_delay,v_delay;
    assign frame=h==0 && v==480;
    assign x=h<640 ? h[9:1] : 0;
    assign y=v<480 ? v[8:1] : 0;
    always @(posedge clk) begin
        if(reset) begin
            h<=0; v<=0; visible<=0; h_delay<=7; v_delay<=7; hs<=1; vs<=1; rgb<=0;
        end else begin
            if(h==799) begin h<=0; v<=v==524 ? 0 : v+1'b1; end
            else h<=h+1'b1;
            visible<={visible[1:0],h<640 && v<480};
            h_delay<={h_delay[1:0],h<656 || h>=752};
            v_delay<={v_delay[1:0],v<490 || v>=492};
            hs<=h_delay[2]; vs<=v_delay[2]; rgb<=visible[2] ? color : 0;
        end
    end
endmodule
