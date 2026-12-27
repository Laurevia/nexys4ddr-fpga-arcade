`timescale 1ns/1ps
// Repeated double dabble conversion. Refresh in <= 18 clocks, inside vertical blank.
module decimal(input wire clk, input wire [16:0] bin, output reg [19:0] bcd);
    reg [4:0] cycle=0;
    reg [36:0] work,adj;
    integer i;
    always @* begin
        adj=work;
        for(i=17;i<37;i=i+4)
            if(work[i+:4]>=5) adj[i+:4]=work[i+:4]+4'd3;
    end
    always @(posedge clk) begin
        if(cycle==0) begin
            bcd<=work[36:17]; work<={20'd0,bin}; cycle<=17;
        end else begin
            work<=adj<<1; cycle<=cycle-1'b1;
        end
    end
endmodule
