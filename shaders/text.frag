#version 410
// ISOLATED TEXT DEBUG SHADER (--text mode).
// Renders ONLY the font / scroller / title card / greeting columns, big and
// bright on a black background - no scene, no post pass, no tone-map. This
// isolates the text pipeline so it can be verified in isolation on the GPU.
// It reuses the EXACT font/msg/fontChar/textBand/titleCard code from nova.frag
// so what you see here is what the real show renders (just uncluttered).
out vec4 fragColor; in vec2 uv;
uniform vec2 uResolution;
uniform float uTime;
#define PI 3.14159265359

float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453123);}
vec3 pal(float t){return .48+.52*cos(6.28318*(vec3(.02,.30,.58)+t));}

// ---- Font: 5x7 bitmap, A-Z + punctuation. Same code map as nova.frag ----
// A=1 B=2 C=3 D=4 E=5 F=6 G=7 H=8 I=9 J=10 K=11 L=12 M=13 N=14 O=15 P=16 Q=17
// R=18 S=19 T=20 U=21 V=22 W=23 X=24 Y=25 Z=26 . =27 ' '=28 ',' =29 '-' =30
// '!' =31 '/' =32
int rowBits(int ch,int y){if(ch<0||ch>32)return 0;y=clamp(y,0,6);
  if(ch==1){int r[7]=int[7](14,17,17,31,17,17,17);return r[y];}
  if(ch==2){int r[7]=int[7](30,17,17,30,17,17,30);return r[y];}
  if(ch==3){int r[7]=int[7](14,17,16,16,16,17,14);return r[y];}
  if(ch==4){int r[7]=int[7](30,17,17,17,17,17,30);return r[y];}
  if(ch==5){int r[7]=int[7](31,16,16,30,16,16,31);return r[y];}
  if(ch==6){int r[7]=int[7](31,16,16,30,16,16,16);return r[y];}
  if(ch==7){int r[7]=int[7](14,17,16,23,17,17,15);return r[y];}
  if(ch==8){int r[7]=int[7](17,17,17,31,17,17,17);return r[y];}
  if(ch==9){int r[7]=int[7](14,4,4,4,4,4,14);return r[y];}
  if(ch==10){int r[7]=int[7](7,2,2,2,2,18,12);return r[y];}
  if(ch==11){int r[7]=int[7](17,18,20,24,20,18,17);return r[y];}
  if(ch==12){int r[7]=int[7](16,16,16,16,16,16,31);return r[y];}
  if(ch==13){int r[7]=int[7](17,27,21,21,17,17,17);return r[y];}
  if(ch==14){int r[7]=int[7](17,25,21,19,17,17,17);return r[y];}
  if(ch==15){int r[7]=int[7](14,17,17,17,17,17,14);return r[y];}
  if(ch==16){int r[7]=int[7](30,17,17,30,16,16,16);return r[y];}
  if(ch==17){int r[7]=int[7](14,17,17,17,21,18,13);return r[y];}
  if(ch==18){int r[7]=int[7](30,17,17,30,20,18,17);return r[y];}
  if(ch==19){int r[7]=int[7](15,17,16,14,1,17,30);return r[y];}
  if(ch==20){int r[7]=int[7](31,4,4,4,4,4,4);return r[y];}
  if(ch==21){int r[7]=int[7](17,17,17,17,17,17,14);return r[y];}
  if(ch==22){int r[7]=int[7](17,17,17,17,17,10,4);return r[y];}
  if(ch==23){int r[7]=int[7](17,17,17,21,21,27,17);return r[y];}
  if(ch==24){int r[7]=int[7](17,17,10,4,10,17,17);return r[y];}
  if(ch==25){int r[7]=int[7](17,17,10,4,4,4,4);return r[y];}
  if(ch==26){int r[7]=int[7](31,1,2,4,8,16,31);return r[y];}
  if(ch==27){int r[7]=int[7](0,0,0,0,0,0,2);return r[y];}
  if(ch==29){int r[7]=int[7](0,0,0,0,0,2,4);return r[y];}
  if(ch==30){int r[7]=int[7](0,0,0,14,0,0,0);return r[y];}
  if(ch==31){int r[7]=int[7](4,4,4,4,4,0,4);return r[y];}
  if(ch==32){int r[7]=int[7](1,2,2,4,8,8,16);return r[y];}
  return 0;}
// Robust scale-free bitmap sampler (same as nova.frag). u in [0,5] col,
// v in [0,7] row (0=top). col=floor(u+.5), row=floor(v+.5). rowBits is stored
// top-first and row 0 is the top, so index straight through (no flip).
float glyphCell(float u,float v,int ch){
 if(u<0.0||u>5.0||v<0.0||v>7.0)return 0.0;
 int col=int(floor(u+0.5));
 int row=int(floor(v+0.5));
 if(col<0||col>4||row<0||row>6)return 0.0;
 int bits=rowBits(ch,row);
 return float((bits&(1<<(4-col)))!=0);
}
// fontChar: centered 1.4x1 cell -> glyph-local (u in [0,5], v in [0,7]).
float fontChar(vec2 p,int ch){
 vec2 g=vec2((p.x+0.7)/1.4,0.5-p.y);
 vec2 uv=g*vec2(5.0,7.0);
 return glyphCell(uv.x,uv.y,ch);
}
// Greetings scroller (72 chars).
int msg(int i){i=i%72;if(i<0)i+=72;
  if(i==0)return 7; if(i==1)return 18; if(i==2)return 5; if(i==3)return 5; if(i==4)return 20; if(i==5)return 19; if(i==6)return 28; if(i==7)return 20;
  if(i==8)return 15; if(i==9)return 28; if(i==10)return 1; if(i==11)return 7; if(i==12)return 1; if(i==13)return 28; if(i==14)return 18; if(i==15)return 21;
  if(i==16)return 14; if(i==17)return 1; if(i==18)return 18; if(i==19)return 28; if(i==20)return 19; if(i==21)return 20; if(i==22)return 9; if(i==23)return 1;
  if(i==24)return 14; if(i==25)return 28; if(i==26)return 8; if(i==27)return 1; if(i==28)return 22; if(i==29)return 1; if(i==30)return 18; if(i==31)return 4;
  if(i==32)return 28; if(i==33)return 20; if(i==34)return 8; if(i==35)return 15; if(i==36)return 13; if(i==37)return 1; if(i==38)return 19; if(i==39)return 28;
  if(i==40)return 30; if(i==41)return 28; if(i==42)return 14; if(i==43)return 15; if(i==44)return 22; if(i==45)return 1; if(i==46)return 19; if(i==47)return 3;
  if(i==48)return 5; if(i==49)return 14; if(i==50)return 5; if(i==51)return 28; if(i==52)return 19; if(i==53)return 8; if(i==54)return 15; if(i==55)return 3;
  if(i==56)return 11; if(i==57)return 28; if(i==58)return 19; if(i==59)return 3; if(i==60)return 5; if(i==61)return 14; if(i==62)return 5; if(i==63)return 28;
  if(i==64)return 7; if(i==65)return 12; if(i==66)return 15; if(i==67)return 18; if(i==68)return 9; if(i==69)return 15; if(i==70)return 21; if(i==71)return 19;
  return 0;}
float textBand(vec2 p,float t){
  float adv=1.4;
  float x=p.x + t*(.55);
  float fx=x/adv;
  int cell=int(floor(fx));
  float frac=fx-float(cell);
  vec2 g=vec2((frac-0.5)*adv, p.y);
  float a=fontChar(g,msg(cell%72));
  vec2 gn=vec2((frac-1.5)*adv, p.y);
  float b=fontChar(gn,msg((cell+1)%72));
  float m=max(a,b);
  float mask=step(abs(p.y),.5);
  return m*mask+(a+b)*.15;
}
// Title card: NOVASCENE / GLORIOUS. sc = glyph HEIGHT (divide, not multiply).
vec3 titleCard(vec2 p,float t,float yTitle,float ySub){
  float sc=.30, adv=1.4*sc;
  float subSc=.18, subAdv=1.4*subSc;
  vec3 col=vec3(0);
  int title[9]=int[9](14,15,22,1,19,3,5,14,5);  // N O V A S C E N E
  float x0=-4.0*adv;   // centered: -(9-1)/2 * adv
  for(int i=0;i<9;i++){
    vec2 g=(p-vec2(x0+float(i)*adv,yTitle))/sc;
    col+=pal(t*.05+float(i)*.03)*fontChar(g,title[i]);
  }
  int sub[8]=int[8](7,12,15,18,9,15,21,19);     // G L O R I O U S
  float x1=-3.5*subAdv;
  for(int i=0;i<8;i++){
    vec2 g=(p-vec2(x1+float(i)*subAdv,ySub))/subSc;
    col+=vec3(.6,.8,1.0)*fontChar(g,sub[i])*.55;
  }
  return col;
}
void main(){
  float t=uTime;
  vec2 p=(gl_FragCoord.xy*2.-uResolution)/uResolution.y;
  vec3 col=vec3(0);
  // Big bright title card centered.
  col+=titleCard(p,t,0.18,-0.02)*2.5;
  // Scrolling greetings band in the lower third, bright green.
  float band=textBand(p-vec2(0.0,-0.55),t);
  col+=vec3(0.2,1.0,0.7)*band*3.0;
  // A row of the full A-Z alphabet across the top so every glyph is visible.
  {
    float sc=.20, adv=1.5*sc;
    float x0=-12.5*adv;   // centered: -(26-1)/2 * adv
    for(int i=0;i<26;i++){
      vec2 g=(p-vec2(x0+float(i)*adv,0.72))/sc;
      col+=vec3(1.0)*fontChar(g,i+1);   // A=1 .. Z=26
    }
  }
  // Two vertical greeting columns at the far left/right.
  {
    float adv=.26, cs=.24;
    float colL=step(abs(p.x+0.9),.35);
    float colR=step(abs(p.x-0.9),.35);
    int a[13]=int[13](1,7,1,18,21,14,1,18,19,20,9,1,14);   // AGA RUNAR STIAN
    float h1=13*adv; float off1=mod(t*.10,h1);
    for(int i=0;i<13;i++){
      float cy=-h1*.5+float(i)*adv+off1;
      col+=vec3(0.9,0.9,1.0)*colL*fontChar((p-vec2(-0.9,cy))/cs,a[i]);
    }
    int b[12]=int[12](8,1,22,1,18,4,20,8,15,13,1,19);   // HAVARD THOMAS
    float h2=12*adv; float off2=mod(t*.10+3.0,h2);
    for(int i=0;i<12;i++){
      float cy=-h2*.5+float(i)*adv+off2;
      col+=vec3(0.9,0.9,1.0)*colR*fontChar((p-vec2(0.9,cy))/cs,b[i]);
    }
  }
  fragColor=vec4(clamp(col,0.0,1.0),1.0);
}
