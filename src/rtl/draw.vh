// Each pixel request carries a valid bit followed by an atlas address.
`include "atlas.vh"
function [16:0] tile;
    input [15:0] base;
    input integer width,height,dx,dy;
    begin
        tile[16]=dx>=0 && dx<width && dy>=0 && dy<height;
        tile[15:0]=base+dy*width+dx;
    end
endfunction
// Packed nibbles in reading order. The units digit is at bits 3:0.
function [11:0] number;
    input integer dx,dy,count;
    input [31:0] value;
    reg [3:0] n;
    begin
        n=value >> ((count-1-(dx>>>3))*4);
        number={dx>=0 && dx<count*8 && dy>=0 && dy<12 && n<13,n,dy[3:0],dx[2:0]};
    end
endfunction
function integer mag;
    input integer a;
    begin mag=a<0 ? -a : a; end
endfunction
