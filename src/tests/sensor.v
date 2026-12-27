`timescale 1ns/1ps
module accel_sim;
    reg clk=0,reset_n=0,sdi=0;
    wire cs,sck,mosi,quake,online;
    wire signed [7:0] ax,ay;
    integer events=0,tx=0,bitcount=0;
    reg [39:0] data,response;
    reg shake=0;
    arcade_accel #(.START_DELAY(32),.SAMPLE_DELAY(20),.HALF_DIV(5)) dut(
        .clk(clk),.reset_n(reset_n),.acl_miso(sdi),.acl_sclk(sck),.acl_csn(cs),
        .acl_mosi(mosi),.raw_x(ax),.raw_y(ay),.online(online));
    always #5 clk=~clk;

    always @(negedge cs) begin
        bitcount=0; data=0;
        response=tx==0 ? 40'h0000f20000 : {16'h0,(shake && tx%2==0 ? 8'he0 : 8'h00),16'h153e};
        sdi=response[39];
    end
    always @(posedge sck) begin
        data={data[38:0],mosi}; bitcount=bitcount+1;
    end
    always @(negedge sck) if(!cs && bitcount<40) sdi=response[39-bitcount];
    always @(posedge cs) if(reset_n) begin
        if(tx==0 && (bitcount!=24 || data!==24'h0b0200)) $fatal(1,"ID read");
        if(tx==1 && (bitcount!=24 || data!==24'h0a2d02)) $fatal(1,"power");
        if(tx>1 && (bitcount!=40 || data!==40'h0b08000000)) $fatal(1,"xyz burst");
        tx=tx+1;
    end
    initial begin
        repeat(3) @(negedge clk); reset_n=1;
        wait(tx==17); #1;
        if(!online || ax!==0 || ay!==21) $fatal(1,"at rest");
        shake=1; wait(tx==22); #1;
        if(ax!==0 || ay!==21) $fatal(1,"sample");
        wait(tx==23); #1; if(ax!==-32 || ay!==21) $fatal(1,"signed axis");
        $display("ADXL362_SPI_PASS"); $finish;
    end
    initial #200000 $fatal(1,"sensor timeout");
endmodule
