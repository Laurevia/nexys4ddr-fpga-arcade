`timescale 1ns/1ps
// Behavioral clocks for standalone Icarus and Verilator simulation.
// Drive the real pins through both synchronizers, debouncers and frame logic.
module BUFG(input I, output O);
    assign O=I;
endmodule
module MMCME2_BASE #(
    parameter real CLKIN1_PERIOD=10.0, CLKFBOUT_MULT_F=1.0, CLKOUT0_DIVIDE_F=1.0,
    parameter integer DIVCLK_DIVIDE=1
)(input CLKIN1, RST, PWRDWN, CLKFBIN,
  output CLKFBOUT, CLKOUT0, LOCKED, CLKFBOUTB, CLKOUT0B, CLKOUT1, CLKOUT1B,
  CLKOUT2, CLKOUT2B, CLKOUT3, CLKOUT3B, CLKOUT4, CLKOUT5, CLKOUT6);
    assign CLKFBOUT=CLKIN1;
    assign CLKOUT0=CLKIN1;
    assign LOCKED=1;
endmodule
module panel_sim;
    reg clk=0, rst=0;
    reg [4:0] sw=0, keys=0;
    wire [2:0] led;
    wire pause_led,tilt_led;
    wire [7:0] an;
    wire [11:0] rgb;
    wire hs,vs;
    always #5 clk=~clk;
    arcade_top dut(
        .CLK100MHZ(clk),.CPU_RESETN(rst),.SW0(sw[0]),.SW1(sw[1]),.SW2(sw[2]),
        .SW3(sw[3]),.SW15(sw[4]),
        .BTNL(keys[4]),.BTNR(keys[3]),.BTNU(keys[2]),.BTND(keys[1]),.BTNC(keys[0]),
        .ACL_MISO(1'b0),.LED0(led[0]),.LED1(led[1]),.LED2(led[2]),.LED7(pause_led),
        .LED8(tilt_led),.AN(an),.VGA_R(rgb[11:8]),.VGA_G(rgb[7:4]),.VGA_B(rgb[3:0]),
        .VGA_HS(hs),.VGA_VS(vs),.ACL_CSN(),.ACL_MOSI(),.ACL_SCLK());
    task frames;
        input integer n;
        begin repeat(n) begin @(posedge dut.frame); @(negedge dut.frame); end #1; end
    endtask
    integer samples=0;
    reg [7:0] before_pause;
    always @(posedge clk) begin
        if(an!==8'hff) $fatal(1,"digit enable");
        if(dut.ready && rgb!=0) samples<=samples+1;
    end
    initial begin
        repeat(12) @(negedge clk); rst=1;
        frames(1);
        if(led!==1 || dut.mode!==0 || tilt_led!==0 || samples<290000) $fatal(1,"boot %d",samples);
        keys=8; repeat(12000) @(negedge clk); keys=0; frames(1);
        if(led!==1) $fatal(1,"bounce");
        keys=8; frames(2);
        if(led!==2 || dut.mode!==0) $fatal(1,"held key repeat");
        keys=1; frames(1);
        if(led!==2 || dut.mode!==2) $fatal(1,"space mode");
        keys=0; frames(2); sw=16; frames(1); before_pause=dut.games.t;
        frames(2); if(!pause_led || dut.games.t!==before_pause) $fatal(1,"pause");
        sw=0; frames(1);
        if(pause_led || dut.games.t==before_pause) $fatal(1,"resume");
        rst=0; repeat(12) @(negedge clk);
        if(led!==1 || dut.mode!==0 || rgb!==0 || !hs || !vs) $fatal(1,"CPU reset");
        rst=1; keys=16; frames(1); keys=1; frames(1);
        if(led!==4 || dut.mode!==3) $fatal(1,"maze mode");
        $display("TOP_PANEL_PASS 13 scan frames, key bounce/hold, LED, pause, reset, sensor absent");
        $finish;
    end
    initial #65000000 $fatal(1,"panel timeout");
endmodule
