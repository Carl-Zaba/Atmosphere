#include "FieldRenderer.h"
#include <cassert>
#include <iostream>
#include <vector>
int main(){ FRNode n[]={{.1f,.1f,1,0,0,.3f,1,1,0,2.5f},{.9f,.9f,0,0,1,.3f,1,1,0,2.5f}}; FRLayer l={0,2,2,0,1,.45f,.1f}; FRSettings s={0,0,0,0,3,1,1,1,.02f,1,1,42}; const int w=97,h=65; std::vector<uint16_t>a(w*h*3),b(w*h*3); std::vector<uint8_t> p(w*h*4),q(w*h*4); fr_render16(n,&l,1,s,w,h,0,h,a.data()); fr_render16(n,&l,1,s,w,h,0,32,b.data()); fr_render16(n,&l,1,s,w,h,32,h-32,b.data()+w*32*3); assert(a==b); assert(a[0]>a[2]); assert(a[a.size()-3]<a.back()); fr_render8(n,&l,1,s,w,h,0,h,p.data()); for(size_t i=3;i<p.size();i+=4)assert(p[i]==255); for(int k=0;k<4;k++){l.space=k;fr_render8(n,&l,1,s,w,h,0,h,q.data());assert(q[0]>q[2]);} l.space=2; s.fog=.7f;fr_render8(n,&l,1,s,w,h,0,h,q.data());assert(q!=p); std::cout<<"PASS: deterministic strip rendering, source placement, RGBA alpha, all four interpolation modes, weather response\n"; }
