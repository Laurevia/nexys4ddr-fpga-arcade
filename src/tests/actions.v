`timescale 1ns/1ps
// Verify the on-screen warning itself is sufficient for humans to play.
// Use constant delays of 0 to 0.5 seconds from the coral cue. No manipulation
// of internal state, and no altitude/slide knowledge inside the input driver.
module actions;
    reg clk=0,reset=1,step=0;
    reg [3:0] tap=0;
    reg [7:0] t=0;
    wire won,lost;
    wire signed [6:0] pan;
    wire [16:0] art;
    wire [12:0] ink;
    wire [11:0] num;
    always #1 clk=~clk;
    // Sample the always-filled outer end of the bar, not an unfilled inner pixel.
    runner r(clk,reset,step,tap,9'd93,8'd229,t,won,lost,pan,art,ink,num);
    integer segment,cycles,delay,types;
    reg [3:0] action;
    task advance;
        input integer command;
        begin
            tap=command;step=1;@(negedge clk);step=0;tap=0;t=t+1;@(negedge clk);
            cycles=cycles+1;
            if(lost || cycles>180) $fatal(1,"missed segment %0d after delay %0d",segment,delay);
        end
    endtask
    initial begin
        for(delay=0;delay<=30;delay=delay+5) begin
            reset=1;repeat(2) @(negedge clk);reset=0;
            types=0;
            for(segment=0;segment<36;segment=segment+1) begin
                cycles=0;types=types|(1<<r.kind);
                while(ink!==13'h1f74) advance(0);
                repeat(delay) advance(0);
                case(r.kind)
                    0,5:action=2;
                    1:action=1;
                    2:action=r.lane!=r.block_lane ? 0 : r.lane==0 ? 4 : 8;
                    3:action=8;
                    4:action=4;
                    default:$fatal(1,"kind");
                endcase
                advance(action);
                while(r.sections==segment) advance(0);
            end
            if(types!=63 || r.speed!=12) $fatal(1,"coverage");
            $display("CUE_DELAY_PASS %d frames, 36 segments, all speeds and encounters",delay);
        end
        $finish;
    end
endmodule
