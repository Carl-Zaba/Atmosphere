#ifndef FIELD_RENDERER_H
#define FIELD_RENDERER_H
#include <stdint.h>
#ifdef __cplusplus
extern "C" {
#endif
typedef struct { float x,y,r,g,b,radius,strength,stretch,rotation,falloff; } FRNode;
typedef struct { int32_t first,count,space,blend; float opacity,softness,warp; } FRLayer;
typedef struct { float haze,fog,mist,shadow,weatherScale,weatherR,weatherG,weatherB,grain,grainSize,dither; uint32_t seed; } FRSettings;
// Outputs packed RGBA8 or native-endian RGB16. firstRow is an absolute canvas row.
void fr_render8(const FRNode*, const FRLayer*, int32_t, FRSettings, int32_t width,int32_t height,int32_t firstRow,int32_t rows,uint8_t*);
void fr_render16(const FRNode*, const FRLayer*, int32_t, FRSettings, int32_t width,int32_t height,int32_t firstRow,int32_t rows,uint16_t*);
#ifdef __cplusplus
}
#endif
#endif
