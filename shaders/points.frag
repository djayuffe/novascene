LOC(1) flat in vec4 vSeg;
LOC(2) flat in vec4 vCol;
void main(){float d=seg(uv,vSeg.xy,vSeg.zw)/vCol.w;fragColor=vec4(vCol.rgb*max(exp(-d*d)-.002,0.),1.);}
