#include "speed_tick.h"
__declspec(dllexport) void tick(unsigned short timer, float r, float *y) {
    unsigned short duty;
    speed_tick(timer,r,r>0 && r<=4000,&y[0],&y[1],&duty);
    y[2]=duty;
}
