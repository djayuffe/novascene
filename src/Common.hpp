#pragma once
#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <memory>
#include <numeric>
#include <optional>
#include <sstream>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>
#if defined(__APPLE__)
#include <mach-o/dyld.h>
#endif
namespace ss {
constexpr float kPi=3.14159265358979323846f;
inline float clamp01(float x){return std::clamp(x,0.0f,1.0f);} inline float smooth(float a,float b,float x){x=clamp01((x-a)/(b-a));return x*x*(3.f-2.f*x);} inline float fract(float x){return x-std::floor(x);} inline float lerp(float a,float b,float t){return a+(b-a)*t;}
struct Vec2{float x{},y{};};
inline std::filesystem::path executableDir(){
#if defined(__APPLE__)
  uint32_t n=0; _NSGetExecutablePath(nullptr,&n); std::string b(n,'\0');
  if(_NSGetExecutablePath(b.data(),&n)==0) return std::filesystem::weakly_canonical(std::filesystem::path(b.c_str())).parent_path();
#endif
#if defined(__linux__)
  std::error_code ec; if(auto p=std::filesystem::read_symlink("/proc/self/exe",ec);!ec) return p.parent_path();
#endif
  return std::filesystem::current_path();
}
inline std::filesystem::path resourceRoot(){
#if defined(__APPLE__)
  auto e=executableDir();
  if(e.filename()=="MacOS" && e.parent_path().filename()=="Contents") return e.parent_path()/"Resources";
#endif
  return executableDir();
}
inline std::string readText(const std::filesystem::path&p){std::ifstream f(p,std::ios::binary);if(!f)throw std::runtime_error("cannot read "+p.string());return {std::istreambuf_iterator<char>(f),{}};}
}
