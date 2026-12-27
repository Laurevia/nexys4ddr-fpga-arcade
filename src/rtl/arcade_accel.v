`timescale 1ns/1ps
// ADXL362, mode 0 SPI, 787.5 kHz with a 25.2 MHz system clock.
// Read PARTID, enable measurement, then burst-read 8-bit signed X/Y/Z.
module arcade_accel #(
    parameter START_DELAY=504000, SAMPLE_DELAY=250720, HALF_DIV=16
)(
    input wire clk,reset_n,acl_miso,
    output reg acl_sclk,acl_csn,online,
    output wire acl_mosi,
    output reg signed [7:0] raw_x,raw_y
);
    (* ASYNC_REG="TRUE" *) reg meta,sdi;
    reg [19:0] delay_count;
    reg [5:0] bits;
    reg [4:0] divider;
    reg [1:0] stage;
    reg [39:0] tx;
    reg [23:0] rx;
    reg [3:0] warm;
    assign acl_mosi=tx[39];
    always @(posedge clk) begin
        meta<=acl_miso; sdi<=meta;
        if(!reset_n) begin
            acl_csn<=1; acl_sclk<=0; delay_count<=START_DELAY;
            tx<=0; rx<=0; bits<=0; divider<=0; stage<=0;
            raw_x<=0; raw_y<=0; warm<=0; online<=0;
        end else if(acl_csn) begin
            if(delay_count!=0) delay_count<=delay_count-1'b1;
            else begin
                acl_csn<=0; divider<=HALF_DIV-1;
                bits<=stage==2 ? 40 : 24;
                case(stage)
                    0: tx<=40'h0b02000000;
                    1: tx<=40'h0a2d020000;
                    default: tx<=40'h0b08000000;
                endcase
            end
        end else if(divider!=0) divider<=divider-1'b1;
        else begin
            divider<=HALF_DIV-1;
            acl_sclk<=~acl_sclk;
            if(!acl_sclk) rx<={rx[22:0],sdi};
            else if(bits!=1) begin bits<=bits-1'b1; tx<={tx[38:0],1'b0}; end
            else begin
                acl_csn<=1;
                delay_count<=SAMPLE_DELAY;
                if(stage==0) begin
                    if(rx[7:0]==8'hf2) stage<=1;
                end else if(stage==1) begin
                    stage<=2; delay_count<=START_DELAY;
                end else begin
                    if(warm<10) warm<=warm+1'b1;
                    else begin
                        online<=1;
                        raw_x<=rx[23:16]; raw_y<=rx[15:8];
                    end
                end
            end
        end
    end
endmodule
