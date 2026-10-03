#include "App.hpp"
int main(int argc,char**argv){try{ss::App app;return app.run(argc,argv);}catch(const std::exception&e){std::cerr<<"fatal: "<<e.what()<<"\n";return 99;}}
