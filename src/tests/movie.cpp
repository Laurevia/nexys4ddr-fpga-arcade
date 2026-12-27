// Sample real pixels from the RTL. Advance 3 controller frames per 20 fps video frame.
#include "Varcade_core.h"
#include <cstdio>
#include <cstdlib>
#include <vector>
#include <iostream>
using namespace std;
static Varcade_core d;
static vector<unsigned char> pixels(320*240*3);
void cycle() {
    d.clk=0; d.eval(); d.clk=1; d.eval();
}
void tick(int key=0) {
    d.frame=1; d.keys=key; cycle(); d.frame=0; cycle();
}
void home() {
    d.online=1; d.raw_x=0; d.raw_y=0; d.switches=0; d.reset=1;
    cycle();cycle();cycle();d.reset=0;tick();
}
void draw() {
    for(int n=0;n<40;++n)cycle();
    int idx=0;
    for(int n=0;n<=76801;++n) {
        d.x=n%320;d.y=n/320;
        cycle();
        if(n<2)continue;
        int c=d.rgb;
        pixels[idx++]=((c>>8)&15)*17;
        pixels[idx++]=((c>>4)&15)*17;
        pixels[idx++]=(c&15)*17;
    }
    if(fwrite(pixels.data(),1,idx,stdout)!=size_t(idx))exit(2);
}
void section(int game) {
    home();
    if(game==2)tick(8); else if(game==3)tick(16);
    for(int n=0;n<20;++n) { tick();tick();tick();draw(); }
    tick(1);
    cerr<<"Playing "<<int(d.mode)<<endl;
}
int main(int argc,char** argv) {
    Verilated::commandArgs(argc,argv);
    section(1);
    // Log, gate, crate, left, gap, right. No game state overrides.
    for(int n=0;n<954;++n) {
        int key=0;
        if(n==149 || n==789) key=4;
        if(n==319) key=2;
        if(n==368 || n==590) key=16;
        if(n==858) key=8;
        tick(key); if(n%3==0) draw();
    }
    section(2);
    for(int n=0;n<420;++n) {
        int key=(n==89 || n==303) ? 1 : 0;
        if(n>=60 && n<81) key|=8;
        if(n>=155 && n<179) key|=16;
        if(n>=188 && n<197) key|=4;
        if(n>=240 && n<263) key|=16;
        if(n>=282 && n<291) key|=2;
        if(n>=330 && n<350) key|=8;
        tick(key); if(n%3==0) draw();
    }
    section(3);
    // Enter alignment, lower the VGA edge, lower the right edge, return level.
    for(int n=0;n<186;++n) {
        d.raw_x=n>=40 && n<69 ? -19 : 0;
        d.raw_y=n>=99 && n<167 ? -18 : 0;
        tick(n==3 || n==61 || n==120 ? 1 : 0);
        if(n%3==0)draw();
    }
    int k;
    for(int n=0;n<420;++n) {
        if(scanf("%d",&k)!=1) return 1;
        // Test the signed accelerometer path using equivalent tilt samples.
        d.raw_y=k==8 ? -26 : k==16 ? 26 : 0;
        d.raw_x=k==4 ? -26 : k==2 ? 26 : 0;
        tick(); if(n%3==0) draw();
    }
    d.final();
    return 0;
}
