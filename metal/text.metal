// text.metal - the isolated --text debug pass. Renders ONLY the font / scroller
// / title card / greeting columns, big and bright on black (no scene, no post).
// MSL translation of shaders/text.frag. Reuses the same font as nova.metal (the
// rowBits/glyphCell/fontChar here are the identical table; kept self-contained
// so this entry point compiles standalone with just uResolution + uTime).
//
// MSL changes: gl_FragCoord -> built from VSOut uv * uResolution; texture() N/A
// (no textures); `uniform` -> TextUniforms [[buffer(0)]]; int[9](..) -> {..}.

#include <metal_stdlib>
using namespace metal;

struct VSOut {
  float4 position [[position]];
  float2 uv;
};

struct TextUniforms { float resolution[2]; float time; float _pad[2]; };

namespace {
  constexpr float PI = 3.14159265359f;
  float hash(float2 p){ return fract(sin(dot(p, float2(127.1, 311.7))) * 43758.5453123); }
  float3 pal(float t){ return 0.48 + 0.52 * cos(6.28318 * (float3(0.02, 0.30, 0.58) + t)); }
  int rowBits(int ch, int y){
    if (ch < 0 || ch > 32) return 0;
    if (y < 0) y = 0; if (y > 6) y = 6;
    if(ch==1){int r[7]={14,17,17,31,17,17,17};return r[y];}
    if(ch==2){int r[7]={30,17,17,30,17,17,30};return r[y];}
    if(ch==3){int r[7]={14,17,16,16,16,17,14};return r[y];}
    if(ch==4){int r[7]={30,17,17,17,17,17,30};return r[y];}
    if(ch==5){int r[7]={31,16,16,30,16,16,31};return r[y];}
    if(ch==6){int r[7]={31,16,16,30,16,16,16};return r[y];}
    if(ch==7){int r[7]={14,17,16,23,17,17,15};return r[y];}
    if(ch==8){int r[7]={17,17,17,31,17,17,17};return r[y];}
    if(ch==9){int r[7]={14,4,4,4,4,4,14};return r[y];}
    if(ch==10){int r[7]={7,2,2,2,2,18,12};return r[y];}
    if(ch==11){int r[7]={17,18,20,24,20,18,17};return r[y];}
    if(ch==12){int r[7]={16,16,16,16,16,16,31};return r[y];}
    if(ch==13){int r[7]={17,27,21,21,17,17,17};return r[y];}
    if(ch==14){int r[7]={17,25,21,19,17,17,17};return r[y];}
    if(ch==15){int r[7]={14,17,17,17,17,17,14};return r[y];}
    if(ch==16){int r[7]={30,17,17,30,16,16,16};return r[y];}
    if(ch==17){int r[7]={14,17,17,17,21,18,13};return r[y];}
    if(ch==18){int r[7]={30,17,17,30,20,18,17};return r[y];}
    if(ch==19){int r[7]={15,17,16,14,1,17,30};return r[y];}
    if(ch==20){int r[7]={31,4,4,4,4,4,4};return r[y];}
    if(ch==21){int r[7]={17,17,17,17,17,17,14};return r[y];}
    if(ch==22){int r[7]={17,17,17,17,17,10,4};return r[y];}
    if(ch==23){int r[7]={17,17,17,21,21,27,17};return r[y];}
    if(ch==24){int r[7]={17,17,10,4,10,17,17};return r[y];}
    if(ch==25){int r[7]={17,17,10,4,4,4,4};return r[y];}
    if(ch==26){int r[7]={31,1,2,4,8,16,31};return r[y];}
    if(ch==27){int r[7]={0,0,0,0,0,0,2};return r[y];}
    if(ch==29){int r[7]={0,0,0,0,0,2,4};return r[y];}
    if(ch==30){int r[7]={0,0,0,14,0,0,0};return r[y];}
    if(ch==31){int r[7]={4,4,4,4,4,0,4};return r[y];}
    if(ch==32){int r[7]={1,2,2,4,8,8,16};return r[y];}
    return 0;
  }
  float glyphCell(float uu, float vv, int ch){
    if (uu < 0.0 || uu > 5.0 || vv < 0.0 || vv > 7.0) return 0.0;
    int col = int(floor(uu + 0.5));
    int row = int(floor(vv + 0.5));
    if (col < 0 || col > 4 || row < 0 || row > 6) return 0.0;
    int bits = rowBits(ch, row);
    return float((bits & (1 << (4 - col))) != 0);
  }
  float fontChar(float2 p, int ch){
    float2 g = float2((p.x + 0.7) / 1.4, 0.5 - p.y);
    float2 uv = g * float2(5.0, 7.0);
    return glyphCell(uv.x, uv.y, ch);
  }
  int msg(int i){ i = i % 72; if (i < 0) i += 72;
    if(i==0)return 7; if(i==1)return 18; if(i==2)return 5; if(i==3)return 5; if(i==4)return 20; if(i==5)return 19; if(i==6)return 28; if(i==7)return 20;
    if(i==8)return 15; if(i==9)return 28; if(i==10)return 1; if(i==11)return 7; if(i==12)return 1; if(i==13)return 28; if(i==14)return 18; if(i==15)return 21;
    if(i==16)return 14; if(i==17)return 1; if(i==18)return 18; if(i==19)return 28; if(i==20)return 19; if(i==21)return 20; if(i==22)return 9; if(i==23)return 1;
    if(i==24)return 14; if(i==25)return 28; if(i==26)return 8; if(i==27)return 1; if(i==28)return 22; if(i==29)return 1; if(i==30)return 18; if(i==31)return 4;
    if(i==32)return 28; if(i==33)return 20; if(i==34)return 8; if(i==35)return 15; if(i==36)return 13; if(i==37)return 1; if(i==38)return 19; if(i==39)return 28;
    if(i==40)return 30; if(i==41)return 28; if(i==42)return 14; if(i==43)return 15; if(i==44)return 22; if(i==45)return 1; if(i==46)return 19; if(i==47)return 3;
    if(i==48)return 5; if(i==49)return 14; if(i==50)return 5; if(i==51)return 28; if(i==52)return 19; if(i==53)return 8; if(i==54)return 15; if(i==55)return 3;
    if(i==56)return 11; if(i==57)return 28; if(i==58)return 19; if(i==59)return 3; if(i==60)return 5; if(i==61)return 14; if(i==62)return 5; if(i==63)return 28;
    if(i==64)return 7; if(i==65)return 12; if(i==66)return 15; if(i==67)return 18; if(i==68)return 9; if(i==69)return 15; if(i==70)return 21; if(i==71)return 19;
    return 0; }
  float textBand(float2 p, float t){
    float adv = 1.4;
    float x = p.x + t * 0.55;
    float fx = x / adv;
    int cell = int(floor(fx));
    float frac = fx - float(cell);
    float2 g = float2((frac - 0.5) * adv, p.y);
    float a = fontChar(g, msg(cell % 72));
    float2 gn = float2((frac - 1.5) * adv, p.y);
    float b = fontChar(gn, msg((cell + 1) % 72));
    float m = max(a, b);
    float mask = step(abs(p.y), 0.5);
    return m * mask + (a + b) * 0.15;
  }
  float3 titleCard(float2 p, float t, float yTitle, float ySub){
    float sc = 0.30, adv = 1.4 * sc;
    float subSc = 0.18, subAdv = 1.4 * subSc;
    float3 col = float3(0);
    int title[9] = {14,15,22,1,19,3,5,14,5};   // N O V A S C E N E
    float x0 = -4.0 * adv;
    for (int i = 0; i < 9; i++) {
      float2 g = (p - float2(x0 + float(i) * adv, yTitle)) / sc;
      col += pal(t * 0.05 + float(i) * 0.03) * fontChar(g, title[i]);
    }
    int sub[8] = {7,12,15,18,9,15,21,19};      // G L O R I O U S
    float x1 = -3.5 * subAdv;
    for (int i = 0; i < 8; i++) {
      float2 g = (p - float2(x1 + float(i) * subAdv, ySub)) / subSc;
      col += float3(0.6, 0.8, 1.0) * fontChar(g, sub[i]) * 0.55;
    }
    return col;
  }
}

fragment float4 novaText(constant TextUniforms &u [[buffer(0)]], VSOut vs) {
  float t = u.time;
  float2 fragPx = vs.uv * 0.5 * float2(u.resolution[0], u.resolution[1]);
  float2 p = (fragPx * 2.0 - float2(u.resolution)) / u.resolution[1];
  float3 col = float3(0);
  col += titleCard(p, t, 0.18, -0.02) * 2.5;
  float band = textBand(p - float2(0.0, -0.55), t);
  col += float3(0.2, 1.0, 0.7) * band * 3.0;
  // A-Z alphabet row across the top.
  {
    float sc = 0.20, adv = 1.5 * sc;
    float x0 = -12.5 * adv;
    for (int i = 0; i < 26; i++) {
      float2 g = (p - float2(x0 + float(i) * adv, 0.72)) / sc;
      col += float3(1.0) * fontChar(g, i + 1);
    }
  }
  // Two vertical greeting columns (far left/right).
  {
    float adv = 0.26, cs = 0.24;
    float colL = step(abs(p.x + 0.9), 0.35);
    float colR = step(abs(p.x - 0.9), 0.35);
    int a[13] = {1,7,1,18,21,14,1,18,19,20,9,1,14};   // AGA RUNAR STIAN
    float h1 = 13 * adv; float off1 = fmod(t * 0.10, h1);
    for (int i = 0; i < 13; i++) {
      float cy = -h1 * 0.5 + float(i) * adv + off1;
      col += float3(0.9, 0.9, 1.0) * colL * fontChar((p - float2(-0.9, cy)) / cs, a[i]);
    }
    int b[12] = {8,1,22,1,18,4,20,8,15,13,1,19};      // HAVARD THOMAS
    float h2 = 12 * adv; float off2 = fmod(t * 0.10 + 3.0, h2);
    for (int i = 0; i < 12; i++) {
      float cy = -h2 * 0.5 + float(i) * adv + off2;
      col += float3(0.9, 0.9, 1.0) * colR * fontChar((p - float2(0.9, cy)) / cs, b[i]);
    }
  }
  return float4(clamp(col, 0.0, 1.0), 1.0);
}
