`timescale 1ns/1ps
module arcade_top(
    input wire CLK100MHZ,CPU_RESETN,SW0,SW1,SW2,SW3,SW15,
    input wire BTNL,BTNR,BTNU,BTND,BTNC,ACL_MISO,
    output wire ACL_MOSI,ACL_SCLK,ACL_CSN,
    output wire [3:0] VGA_R,VGA_G,VGA_B,
    output wire VGA_HS,VGA_VS,LED0,LED1,LED2,LED7,LED8,
    output wire [7:0] AN
);
    wire pixel_raw, pixel_clk, feedback_raw, feedback, locked;
    MMCME2_BASE #(
        .CLKIN1_PERIOD(10.0), .DIVCLK_DIVIDE(5),
        .CLKFBOUT_MULT_F(31.5), .CLKOUT0_DIVIDE_F(25.0)
    ) video_clock (
        .CLKIN1(CLK100MHZ), .RST(1'b0), .PWRDWN(1'b0),
        .CLKFBIN(feedback), .CLKFBOUT(feedback_raw),
        .CLKOUT0(pixel_raw), .LOCKED(locked),
        .CLKFBOUTB(), .CLKOUT0B(), .CLKOUT1(), .CLKOUT1B(), .CLKOUT2(),
        .CLKOUT2B(), .CLKOUT3(), .CLKOUT3B(), .CLKOUT4(), .CLKOUT5(), .CLKOUT6()
    );
    BUFG feedback_buffer (.I(feedback_raw), .O(feedback));
    BUFG pixel_buffer (.I(pixel_raw), .O(pixel_clk));

    (* ASYNC_REG = "TRUE" *) reg [2:0] startup = 0;
    always @(posedge pixel_clk or negedge locked) begin
        if (!locked) startup <= 0;
        else startup <= {startup[1:0], CPU_RESETN};
    end
    wire ready = startup[2];
    wire signed [7:0] raw_x,raw_y;
    wire online,tilt;
    arcade_accel sensor(.clk(pixel_clk),.reset_n(ready),.acl_miso(ACL_MISO),
        .acl_sclk(ACL_SCLK),.acl_csn(ACL_CSN),.acl_mosi(ACL_MOSI),
        .online(online),.raw_x(raw_x),.raw_y(raw_y));
    wire [9:0] pins={SW15,SW3,SW2,SW1,SW0,BTNL,BTNR,BTNU,BTND,BTNC};
    (* ASYNC_REG="TRUE" *) reg [9:0] key_a,key_b;
    reg [9:0] held,previous;
    reg [15:0] divider;
    always @(posedge pixel_clk) begin
        key_a<=pins; key_b<=key_a;
        if(!ready) begin held<=0; previous<=0; divider<=0; end
        else begin
            divider<=divider+1'b1;
            if(divider==0) begin
                previous<=key_b;
                held<=(held & (previous ^ key_b)) | (key_b & previous);
            end
        end
    end
    wire [8:0] x;
    wire [7:0] y;
    wire frame;
    wire [11:0] color;
    wire [1:0] mode,choice;
    arcade_core games(pixel_clk,!ready,frame,held[4:0],held[9:5],online,raw_x,raw_y,x,y,mode,choice,color,tilt);
    video scan(pixel_clk,!ready,color,x,y,frame,{VGA_R,VGA_G,VGA_B},VGA_HS,VGA_VS);
    wire [1:0] active=mode==0 ? choice : mode;
    assign {LED2,LED1,LED0}=3'b001<<(active-1'b1);
    assign LED7=held[9] && mode!=0;
    assign LED8=tilt;
    assign AN=8'hff;
endmodule
