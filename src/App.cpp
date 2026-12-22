#include "App.hpp"
#include "DemoMusic.hpp"
#include <random>
namespace ss {
namespace {
void need(bool ok,const char*what){if(!ok)throw std::runtime_error(std::string(what)+": "+SDL_GetError());}
void usage(){
  std::cout<<"Usage: NovaScene [music.s3m] [options]\n"
    "  --logo PATH      UBER card image, or a directory of cards\n  --no-logo        use the shader-drawn wordmark\n"
    "  --chapter N      start at chapter 1..36\n  --fullscreen     start fullscreen\n  --size WxH       window size\n"
    "  --no-hud         hide the ticker and chapter cards\n  --no-hidpi       render at logical resolution\n  --nosync         no vsync\n"
    "  --gl             OpenGL instead of Metal (macOS)\n  --capture DIR    render every chapter to DIR/NN_NAME.ppm, print timings, exit\n"
    "Keys: SPACE pause  N/P chapter  LEFT/RIGHT 10 s  HOME restart  H hud  F fullscreen  F1 info  ESC quit\n";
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
    SyncEngine sync;Timeline tl;constexpr double dt=1.0/60.0;constexpr int kFrames=150;   // long enough to fill the spectrum history
    const double span=(i==0?1:3)*demo::kOrder,t0=Timeline::startOrderFor(i)*demo::kOrder+span*.62;double ms=0;
    for(int f=0;f<kFrames;++f){
      const double t=t0+f*dt;const auto d=demo::at(t,dt);auto c=sync.update(d.snap,d.imp,dt);std::copy_n(d.feat.spectrum,64,c.spectrum);std::copy_n(d.feat.wave,128,c.wave);c.pan=d.feat.pan;
      auto s=tl.evaluate(c);const bool shot=f==kFrames-1;
      if(!shot&&f>2&&f<kFrames-12){builder_->build(c,s,dt,16,16,16,16,1.f);continue;}   // advance phases only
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
void App::loop(const Options&o){
  using clk=std::chrono::steady_clock;
  bool quit=false,paused=false,info=false;int skip=0;double demoTime=0.0,titleAt=0.0,avg=1.0/60;float flash=0.f;
  ResolutionGovernor gov;
  const bool live=audio_.valid();if(live)timeline_.setSongOrders(audio_.orders());
  auto jump=[&](int chapter){
    chapter=((chapter%Timeline::kSceneCount)+Timeline::kSceneCount)%Timeline::kSceneCount;const int q=timeline_.startQuarter(chapter);
    if(live)audio_.seekOrder(q/4,(q%4)*16);else demoTime=q*demo::kOrder/4+1e-4;};
  if(o.chapter>0)jump(o.chapter-1);
  auto last=clk::now();
  while(!quit){
    SDL_Event e;
    while(SDL_PollEvent(&e)){
      if(e.type==SDL_QUIT)quit=true;
      if(e.type!=SDL_KEYDOWN||e.key.repeat)continue;
      switch(e.key.keysym.sym){
        case SDLK_ESCAPE:quit=true;break;
        case SDLK_SPACE:paused=!paused;audio_.play(!paused);break;
        case SDLK_F1:info=!info;if(!info)SDL_SetWindowTitle(win_,"NovaScene");break;
        case SDLK_h:builder_->setHud(!builder_->hud());break;
        case SDLK_LEFT:if(live)audio_.seek(audio_.snapshot().seconds-10);else demoTime=std::max(0.0,demoTime-10);break;
        case SDLK_RIGHT:if(live)audio_.seek(audio_.snapshot().seconds+10);else demoTime+=10;break;
        case SDLK_HOME:if(live)audio_.seekOrder(0);else demoTime=0;break;
        case SDLK_n:skip=1;break;
        case SDLK_p:skip=-1;break;
        case SDLK_f:SDL_SetWindowFullscreen(win_,(SDL_GetWindowFlags(win_)&SDL_WINDOW_FULLSCREEN_DESKTOP)?0:SDL_WINDOW_FULLSCREEN_DESKTOP);break;
        default:break;
      }
    }
    const auto now=clk::now();const double real=std::chrono::duration<double>(now-last).count();last=now;
    const double dt=paused?0.0:std::clamp(real,0.0,.1);avg+=(real-avg)*.05;
    TrackerSnapshot snap;AudioImpulse imp;const AudioFeatures*feat;demo::Frame d;
    if(live){snap=audio_.snapshot();imp=audio_.impulse();feat=&audio_.features();snap.seconds=paused?snap.seconds:clock_.update(snap.seconds,dt);}
    else{
      demoTime+=dt;if(demoTime>=Timeline::kNativeOrders*demo::kOrder)demoTime=0;
      d=demo::at(demoTime,dt);snap=d.snap;imp=d.imp;feat=&d.feat;
    }
    if(skip){jump(timeline_.sceneAt(snap.order,snap.row)+skip);skip=0;flash=.6f;}
    auto c=sync_.update(snap,imp,dt);
    std::copy_n(feat->spectrum,kSpectrumBins,c.spectrum);std::copy_n(feat->wave,kWaveSize,c.wave);c.pan=feat->pan;
    auto s=timeline_.evaluate(c);flash=std::max(0.f,flash-float(dt));s.sectionPulse=std::max(s.sectionPulse,flash);
    if(SDL_GetWindowFlags(win_)&SDL_WINDOW_MINIMIZED){SDL_Delay(50);continue;}
    const float scale=gov.update(real);renderer_->draw(frame(c,s,dt,scale));
    titleAt+=real;
    if(info&&titleAt>.25){titleAt=0;char b[256];std::snprintf(b,sizeof b,"NovaScene | %s | %.1f fps | scale %.0f%% | %d/%d:%02d | %s | E %.2f K %.2f S %.2f H %.2f B %.2f",
      renderer_->name(),1.0/std::max(avg,1e-6),double(scale)*100,c.order,c.pattern,c.row,Timeline::name(s.current),double(c.energy),double(c.kick),double(c.snare),double(c.hat),double(c.bass));SDL_SetWindowTitle(win_,b);}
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
      else if(a[i]=="--capture")o.capture=value();else if(a[i]=="--chapter")o.chapter=std::clamp(std::stoi(value()),1,Timeline::kSceneCount);
      else if(a[i]=="--size"){if(std::sscanf(value().c_str(),"%dx%d",&o.width,&o.height)!=2||o.width<64||o.height<64)throw std::invalid_argument("--size wants WxH");}
      else if(a[i]=="--no-hidpi")o.noHidpi=true;else if(a[i]=="--nosync")o.noSync=true;else if(a[i]=="--gl")o.forceGL=true;
      else if(a[i]=="--fullscreen")o.fullscreen=true;else if(a[i]=="--no-hud")o.noHud=true;
      else if(a[i].rfind("--",0)==0)throw std::invalid_argument("unknown option "+a[i]);
      else o.music=a[i];
    }
  }catch(const std::exception&e){std::cerr<<e.what()<<'\n';usage();return 2;}
  const bool cap=!o.capture.empty();if(cap){o.noSync=true;o.noHidpi=true;}
  if(o.music.empty())o.music=res/"assets/music.s3m";
  if(o.logo.empty())o.logo=res/"UBER_Fullscreen_Logo_Pack";
  if(SDL_Init(SDL_INIT_VIDEO|SDL_INIT_TIMER)!=0){std::cerr<<"SDL_Init: "<<SDL_GetError()<<'\n';return 1;}
  int rc=0;
  try{
    open(o,res);
    std::random_device rd;builder_=std::make_unique<FrameBuilder>(cap?.0f:float(rd()%1024)/1024.f);builder_->setHud(!o.noHud);
    if(!o.noLogo&&std::filesystem::exists(o.logo)){const LogoSet l=loadLogos(o.logo);renderer_->setLogos(l);builder_->setLogo(int(l.rgba.size()),l.h?float(l.w)/float(l.h):16.f/9.f);}
    if(o.fullscreen)SDL_SetWindowFullscreen(win_,SDL_WINDOW_FULLSCREEN_DESKTOP);
    if(cap)capture(o);
    else{
      if(auto a=Analyzer::inspect(o.music)){Analyzer::writeReport(std::filesystem::temp_directory_path()/"NovaScene-S3M-ANALYSIS.md",*a);std::cout<<"Loaded "<<a->title<<", "<<a->duration<<" s, "<<a->orders<<" orders\n";}
      if(SDL_InitSubSystem(SDL_INIT_AUDIO)!=0||!audio_.open(o.music))std::cerr<<"No music: running the built-in beat. Pass a module path to play one.\n";
      loop(o);
    }
  }catch(const std::exception&e){std::cerr<<"NovaScene: "<<e.what()<<'\n';rc=2;}
  shutdown();return rc;
}
}
