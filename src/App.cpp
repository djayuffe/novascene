#include "App.hpp"
#include "DemoMusic.hpp"
#include <random>
namespace ss {
namespace {
void need(bool ok,const char*what){if(!ok)throw std::runtime_error(std::string(what)+": "+SDL_GetError());}
void usage(){
  std::cout<<"Usage: NovaScene [module or directory ...] [options]\n"
    "  --track N        start with track N of the list\n  --list           print the track list with BPM, exit\n  --no-mix         stay on the chosen track, do not mix on by itself\n"
    "  --logo PATH      UBER card image, or a directory of cards\n  --no-logo        use the shader-drawn wordmark\n"
    "  --chapter N      start at chapter 1..53\n  --scroll TEXT    scroll text (default UBER)\n  --fullscreen     start fullscreen\n  --size WxH       window size\n"
    "  --no-hud         hide the ticker and chapter cards\n  --no-hidpi       render at logical resolution\n  --nosync         no vsync\n"
    "  --gl             OpenGL instead of Metal (macOS)\n  --capture DIR    render every chapter to DIR/NN_NAME.ppm, print timings, exit\n  --frames N       with --capture: frames to run before the picture (default 150)\n"
    "Keys: M music list (UP/DOWN, ENTER mix in, SHIFT+ENTER cut)  [ ] previous/next track  A automix\n"
    "      N/P chapter  SPACE pause  LEFT/RIGHT 10 s  HOME restart track  H hud  F fullscreen  F1 info  ESC quit\n"
    "      Drop a module on the window to mix it in.\n";
}
}
void App::shutdown(){
  audio_.close();
  if(renderer_){renderer_->shutdown();renderer_.reset();}
  if(gl_){SDL_GL_DeleteContext(gl_);gl_=nullptr;}
  if(win_){SDL_DestroyWindow(win_);win_=nullptr;}
  SDL_Quit();
}
void App::open(const Options&o,const std::filesystem::path&res){
  Uint32 base=SDL_WINDOW_RESIZABLE;if(!o.noHidpi)base|=SDL_WINDOW_ALLOW_HIGHDPI;
#if defined(__APPLE__) && defined(NOVA_METAL)
  if(!o.forceGL){
    win_=SDL_CreateWindow("NovaScene",SDL_WINDOWPOS_CENTERED,SDL_WINDOWPOS_CENTERED,o.width,o.height,base|SDL_WINDOW_METAL);
    need(win_!=nullptr,"SDL_CreateWindow");renderer_=makeRenderer(true);
    if(renderer_&&renderer_->init(win_,res,!o.noSync))return;
    std::cerr<<"Metal unavailable, falling back to OpenGL\n";
    if(renderer_){renderer_->shutdown();renderer_.reset();}
    SDL_DestroyWindow(win_);win_=nullptr;
  }
#endif
  const std::pair<SDL_GLattr,int>attrs[]={{SDL_GL_CONTEXT_MAJOR_VERSION,4},{SDL_GL_CONTEXT_MINOR_VERSION,1},{SDL_GL_CONTEXT_PROFILE_MASK,SDL_GL_CONTEXT_PROFILE_CORE},
    {SDL_GL_CONTEXT_FLAGS,SDL_GL_CONTEXT_FORWARD_COMPATIBLE_FLAG},{SDL_GL_DOUBLEBUFFER,1},{SDL_GL_DEPTH_SIZE,0},{SDL_GL_STENCIL_SIZE,0}};
  for(auto[a,v]:attrs)need(SDL_GL_SetAttribute(a,v)==0,"SDL_GL_SetAttribute");
  win_=SDL_CreateWindow("NovaScene",SDL_WINDOWPOS_CENTERED,SDL_WINDOWPOS_CENTERED,o.width,o.height,base|SDL_WINDOW_OPENGL);need(win_!=nullptr,"SDL_CreateWindow");
  gl_=SDL_GL_CreateContext(win_);need(gl_!=nullptr,"SDL_GL_CreateContext");
  renderer_=makeRenderer(false);
  if(!renderer_->init(win_,res,!o.noSync))throw std::runtime_error("renderer initialization failed");
}
const FrameInput& App::frame(const MusicalControls&c,const SceneState&s,double dt,float scale){
  int w=1,h=1;renderer_->drawableSize(w,h);
  // Scenes are never shaded above ~3.7 MP; composite, bloom and text stay at native size.
  const double cap=std::min(1.0,std::sqrt(3.7e6/(double(w)*double(h))));const double k=cap*double(scale);
  return builder_->build(c,s,dt,std::max(16,int(w*k)&~1),std::max(16,int(h*k)&~1),w,h,clamp01((scale-.5f)*2.f));
}
void App::capture(const Options&o){
  std::filesystem::create_directories(o.capture);std::vector<uint8_t>px;double total=0;
  const int first=o.chapter>0?o.chapter-1:0,last=o.chapter>0?first+1:Timeline::kSceneCount;
  for(int i=first;i<last;++i){
    SyncEngine sync;constexpr double dt=1.0/60.0;const int kFrames=o.frames;   // the default is long enough to fill the spectrum history
    const double t0=(i*2+1)*demo::kOrder+4.7;double ms=0;
    for(int f=0;f<kFrames;++f){
      const double t=t0+f*dt;const auto d=demo::at(t,dt);auto c=sync.update(d.snap,d.imp,dt);std::copy_n(d.feat.spectrum,64,c.spectrum);std::copy_n(d.feat.wave,128,c.wave);c.pan=d.feat.pan;
      auto s=Timeline::still(i,.62f);const bool shot=f==kFrames-1;
      if(!shot&&f>2&&f<kFrames-12){int W=1,H=1;renderer_->drawableSize(W,H);FrameInput in=builder_->build(c,s,dt,W,H,W,H,1.f);in.simOnly=true;renderer_->draw(in);continue;}
      const auto&in=frame(c,s,dt,1.f);const auto a=std::chrono::steady_clock::now();renderer_->draw(in,&px);if(f>=kFrames-6)ms+=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-a).count()/6;
    }
    int w=0,h=0;renderer_->drawableSize(w,h);char name[64];std::snprintf(name,sizeof name,"%02d_%s.ppm",i+1,Timeline::name(SceneId(i)));for(char*q=name;*q;++q)if(*q==' ')*q='_';
    std::ofstream out(o.capture/name,std::ios::binary);out<<"P6\n"<<w<<' '<<h<<"\n255\n";double sum=0;std::vector<char>rgb;rgb.reserve(px.size()/4*3);
    for(size_t k=0;k<px.size();k+=4)for(size_t j=0;j<3;++j){rgb.push_back(char(px[k+j]));sum+=px[k+j];}
    out.write(rgb.data(),std::streamsize(rgb.size()));
    std::printf("%2d %-13s %8.2f ms  mean %5.1f\n",i+1,Timeline::name(SceneId(i)),ms,sum/double(rgb.size()));std::fflush(stdout);total+=ms;
    if(sum/double(rgb.size())<2.0)throw std::runtime_error(std::string("chapter renders black: ")+Timeline::name(SceneId(i)));
  }
  std::printf("total %.2f ms over %d chapters\n",total,last-first);
}
void App::pick(int t,Mixer::Mode mode){
  if(library_.size()<1)return;
  t=(t%library_.size()+library_.size())%library_.size();cursor_=t;
  if(audio_.valid())audio_.choose(t,mode);else if(audio_.open(library_,t))director_.jump(director_.scene());
}
void App::key(const SDL_KeyboardEvent&e){
  const bool shift=(e.keysym.mod&KMOD_SHIFT)!=0;const int playing=audio_.valid()?audio_.mixer().status().track:0,n=std::max(1,library_.size());
  if(menu_)switch(e.keysym.sym){
    case SDLK_UP:cursor_=(cursor_+n-1)%n;return;
    case SDLK_DOWN:cursor_=(cursor_+1)%n;return;
    case SDLK_PAGEUP:cursor_=std::max(0,cursor_-12);return;
    case SDLK_PAGEDOWN:cursor_=std::min(n-1,cursor_+12);return;
    case SDLK_RETURN:case SDLK_KP_ENTER:pick(cursor_,shift?Mixer::Mode::Cut:Mixer::Mode::Mix);return;
    case SDLK_ESCAPE:menu_=false;return;
    default:break;
  }
  if(e.repeat)return;
  switch(e.keysym.sym){
    case SDLK_ESCAPE:quit_=true;break;
    case SDLK_m:case SDLK_TAB:menu_=!menu_;cursor_=std::max(0,playing);break;
    case SDLK_RIGHTBRACKET:pick(playing+1,shift?Mixer::Mode::Cut:Mixer::Mode::Mix);break;
    case SDLK_LEFTBRACKET:pick(playing-1,shift?Mixer::Mode::Cut:Mixer::Mode::Mix);break;
    case SDLK_a:autoMix_=!autoMix_;nowUntil_=time_+3;break;
    case SDLK_SPACE:paused_=!paused_;audio_.play(!paused_);break;
    case SDLK_F1:info_=!info_;if(!info_)SDL_SetWindowTitle(win_,"NovaScene");break;
    case SDLK_h:builder_->setHud(!builder_->hud());break;
    case SDLK_LEFT:if(audio_.valid())audio_.mixer().seekBy(-10);break;
    case SDLK_RIGHT:if(audio_.valid())audio_.mixer().seekBy(10);break;
    case SDLK_HOME:if(audio_.valid())audio_.mixer().restart();break;
    case SDLK_n:director_.jump(director_.scene()+1);flash_=.6f;break;
    case SDLK_p:director_.jump(director_.scene()-1);flash_=.6f;break;
    case SDLK_f:SDL_SetWindowFullscreen(win_,(SDL_GetWindowFlags(win_)&SDL_WINDOW_FULLSCREEN_DESKTOP)?0:SDL_WINDOW_FULLSCREEN_DESKTOP);break;
    default:break;
  }
}
void App::ui(double dt){
  time_+=dt;menuOpen_+=((menu_?1.f:0.f)-menuOpen_)*float(1.0-std::exp(-dt*14.0));if(!menu_&&menuOpen_<.004f)menuOpen_=0.f;
  const MixStatus m=audio_.valid()?audio_.mixer().status():MixStatus{};char b[96];
  if(m.track!=shownTrack_&&m.track>=0){shownTrack_=m.track;nowUntil_=time_+7;}
  if(shownTrack_>=0){const auto&t=library_.tracks()[size_t(shownTrack_)];std::snprintf(b,sizeof b,"%.44s  %.0f BPM%s",t.name.c_str(),double(m.track>=0&&m.state==0?m.bpmA:m.bpmB),autoMix_?"":"  AUTOMIX OFF");
    if(time_<nowUntil_)ui_.now=b;}
  ui_.nowShown=clamp01(float(nowUntil_-time_)*1.5f)*(builder_->hud()?1.f:0.f);
  ui_.open=menuOpen_;ui_.help="ENTER MIX  SHIFT+ENTER CUT  A AUTOMIX  M CLOSE";
  const int n=library_.size(),lines=std::min(12,n),top=std::clamp(cursor_-lines/2,0,std::max(0,n-lines));ui_.lines=std::max(1,lines);ui_.selected=cursor_-top;
  if(n==0)ui_.line[0]="NO MUSIC. RUN ASSETS/FETCH_MUSIC.PY";
  for(int i=0;i<lines;++i){const auto&t=library_.tracks()[size_t(top+i)];const char mark=top+i==m.track?'>':top+i==audio_.loading()?'*':' ';
    if(t.info)std::snprintf(b,sizeof b,"%c %-34.34s %3.0f",mark,t.name.c_str(),t.info->bpm);else std::snprintf(b,sizeof b,"%c %-34.34s",mark,t.name.c_str());ui_.line[size_t(i)]=b;}
  const bool busy=audio_.loading()>=0&&m.state==0;ui_.state=builder_->hud()||menu_?(m.state?m.state:busy?1:0):0;ui_.fade=m.progress;ui_.bpmA=m.bpmA;ui_.bpmB=m.bpmB;
  if(time_>statusAt_){statusAt_=time_+.12;
    if(m.state==2)std::snprintf(b,sizeof b,"MIXING  %.1f > %.1f BPM  OFFSET %+.1f MS",double(m.bpmA),double(m.bpmB),double(m.phaseError*60000.f/std::max(1.f,m.bpmA)));
    else if(m.state==1)std::snprintf(b,sizeof b,"CUED  %.0f BPM  WAITING FOR THE BAR",double(m.bpmB));else std::snprintf(b,sizeof b,"ANALYSING BEATS");
    ui_.status=b;}
  builder_->setUi(ui_);
}
void App::loop(const Options&o){
  using clk=std::chrono::steady_clock;double demoTime=0.0,titleAt=0.0,avg=1.0/60;ResolutionGovernor gov;autoMix_=!o.noMix;
  if(o.chapter>0)director_.jump(o.chapter-1);
  auto last=clk::now();
  while(!quit_){
    SDL_Event e;
    while(SDL_PollEvent(&e)){
      if(e.type==SDL_QUIT)quit_=true;
      else if(e.type==SDL_KEYDOWN)key(e.key);
      else if(e.type==SDL_DROPFILE){const int t=library_.add(e.drop.file);SDL_free(e.drop.file);if(t>=0)pick(t,Mixer::Mode::Mix);}
    }
    const auto now=clk::now();const double real=std::chrono::duration<double>(now-last).count();last=now;
    const double dt=paused_?0.0:std::clamp(real,0.0,.1);avg+=(real-avg)*.05;
    TrackerSnapshot snap;AudioImpulse imp;const AudioFeatures*feat;demo::Frame d;
    if(audio_.valid()){audio_.poll(autoMix_);Mixer&m=audio_.mixer();snap=m.snapshot();imp=m.impulse();feat=&m.features();if(!paused_)snap.seconds=clock_.update(snap.seconds,dt);}
    else{demoTime+=dt;d=demo::at(demoTime,dt);snap=d.snap;snap.deck=-1;imp=d.imp;feat=&d.feat;}
    ui(real);
    auto c=sync_.update(snap,imp,dt);
    std::copy_n(feat->spectrum,kSpectrumBins,c.spectrum);std::copy_n(feat->wave,kWaveSize,c.wave);c.pan=feat->pan;
    auto s=director_.update(snap,c.inRow);flash_=std::max(0.f,flash_-float(dt));s.sectionPulse=std::max(s.sectionPulse,flash_);
    if(SDL_GetWindowFlags(win_)&SDL_WINDOW_MINIMIZED){SDL_Delay(50);continue;}
    const float scale=gov.update(real);renderer_->draw(frame(c,s,dt,scale));
    titleAt+=real;
    if(info_&&titleAt>.25){titleAt=0;char b[256];const MixStatus m=audio_.valid()?audio_.mixer().status():MixStatus{};std::snprintf(b,sizeof b,"NovaScene | %s | %.1f fps | scale %.0f%% | %d/%d:%02d | %.1f BPM | %s | E %.2f K %.2f S %.2f H %.2f",
      renderer_->name(),1.0/std::max(avg,1e-6),double(scale)*100,c.order,c.pattern,c.row,double(m.bpmA),Timeline::name(s.current),double(c.energy),double(c.kick),double(c.snare),double(c.hat));SDL_SetWindowTitle(win_,b);}
  }
}
int App::run(int argc,char**argv){
  const auto res=resourceRoot();Options o;
  try{
    const std::vector<std::string>a(argv+1,argv+argc);
    for(size_t i=0;i<a.size();++i){
      auto value=[&]()->const std::string&{if(i+1>=a.size())throw std::invalid_argument(a[i]+" needs a value");return a[++i];};
      if(a[i]=="-h"||a[i]=="--help"){usage();return 0;}
      else if(a[i]=="--logo")o.logo=value();else if(a[i]=="--no-logo")o.noLogo=true;
      else if(a[i]=="--scroll")o.scroll=value();
      else if(a[i]=="--capture")o.capture=value();else if(a[i]=="--frames")o.frames=std::clamp(std::stoi(value()),20,20000);else if(a[i]=="--chapter")o.chapter=std::clamp(std::stoi(value()),1,Timeline::kSceneCount);
      else if(a[i]=="--size"){if(std::sscanf(value().c_str(),"%dx%d",&o.width,&o.height)!=2||o.width<64||o.height<64)throw std::invalid_argument("--size wants WxH");}
      else if(a[i]=="--no-hidpi")o.noHidpi=true;else if(a[i]=="--nosync")o.noSync=true;else if(a[i]=="--gl")o.forceGL=true;
      else if(a[i]=="--track")o.track=std::stoi(value());else if(a[i]=="--list")o.list=true;else if(a[i]=="--no-mix")o.noMix=true;
      else if(a[i]=="--fullscreen")o.fullscreen=true;else if(a[i]=="--no-hud")o.noHud=true;
      else if(a[i].rfind("--",0)==0)throw std::invalid_argument("unknown option "+a[i]);
      else o.music.emplace_back(a[i]);
    }
  }catch(const std::exception&e){std::cerr<<e.what()<<'\n';usage();return 2;}
  const bool cap=!o.capture.empty();if(cap){o.noSync=true;o.noHidpi=true;}
  const bool own=!o.music.empty();int first=-1;
  for(const auto&p:o.music){const int t=library_.add(p);if(t<0)std::cerr<<"Nothing playable at "<<p<<'\n';else if(first<0)first=t;}
  library_.add(res/"assets/music");library_.add(res/"assets/music.s3m");
  if(o.track>0)first=std::min(o.track,library_.size())-1;
  if(first<0)first=library_.size()>1&&!own?int(std::random_device{}()%unsigned(library_.size())):0;
  if(o.list){for(int i=0;i<library_.size();++i){const auto&t=library_.tracks()[size_t(i)];const auto a=analyze(t.path);if(a)std::printf("%2d  %-44s %6.1f BPM  %d rows/beat  %2d ch  %d:%02d\n",i+1,t.name.c_str(),a->bpm,a->beatRows,a->channels,int(a->seconds)/60,int(a->seconds)%60);else std::printf("%2d  %-44s unreadable\n",i+1,t.name.c_str());}
    return library_.size()?0:1;}
  if(o.logo.empty())o.logo=res/"UBER_Fullscreen_Logo_Pack";
  if(SDL_Init(SDL_INIT_VIDEO|SDL_INIT_TIMER)!=0){std::cerr<<"SDL_Init: "<<SDL_GetError()<<'\n';return 1;}
  int rc=0;
  try{
    open(o,res);
    std::random_device rd;builder_=std::make_unique<FrameBuilder>(cap?.0f:float(rd()%1024)/1024.f);builder_->setHud(!o.noHud);builder_->setScroll(o.scroll);
    if(!o.noLogo&&std::filesystem::exists(o.logo)){const LogoSet l=loadLogos(o.logo);renderer_->setLogos(l);builder_->setLogo(int(l.rgba.size()),l.h?float(l.w)/float(l.h):16.f/9.f);}
    if(o.fullscreen)SDL_SetWindowFullscreen(win_,SDL_WINDOW_FULLSCREEN_DESKTOP);
    if(cap)capture(o);
    else{
      if(library_.size()==0||SDL_InitSubSystem(SDL_INIT_AUDIO)!=0||!audio_.open(library_,first))std::cerr<<"No music: running the built-in beat. assets/fetch_music.py fetches the playlist.\n";
      loop(o);
    }
  }catch(const std::exception&e){std::cerr<<"NovaScene: "<<e.what()<<'\n';rc=2;}
  shutdown();return rc;
}
}
