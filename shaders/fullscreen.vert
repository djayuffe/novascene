// Fullscreen triangle. uv is y-up in every backend.
LOC(0) out vec2 uv;
void main(){
  vec2 q=vec2((VERTEX_ID<<1)&2,VERTEX_ID&2);
  uv=q;
  gl_Position=vec4(q*2.0-1.0,0.0,1.0);
}
