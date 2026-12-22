#include "LogoCards.hpp"
#include <thread>
#if defined(__GNUC__) || defined(__clang__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wconversion"
#pragma GCC diagnostic ignored "-Wsign-conversion"
#pragma GCC diagnostic ignored "-Wshadow"
#pragma GCC diagnostic ignored "-Wpedantic"
#pragma GCC diagnostic ignored "-Wextra"
#pragma GCC diagnostic ignored "-Wunused-function"
#endif
#define STB_IMAGE_IMPLEMENTATION
#define STB_IMAGE_STATIC
#include "stb_image.h"
#if defined(__GNUC__) || defined(__clang__)
#pragma GCC diagnostic pop
#endif
namespace ss {
LogoSet loadLogos(const std::filesystem::path& p) {
  std::vector<std::filesystem::path> files; std::error_code ec;
  if (std::filesystem::is_directory(p, ec)) {
    for (const auto& e : std::filesystem::directory_iterator(p, ec)) {
      const auto n = e.path().filename().string(), x = e.path().extension().string();
      if (n.rfind("UBER_", 0) == 0 && n.find("original") == std::string::npos && (x == ".jpg" || x == ".jpeg" || x == ".png")) files.push_back(e.path());
    }
    std::sort(files.begin(), files.end());
  } else files.push_back(p);
  struct Img { int w{}, h{}; std::vector<uint8_t> px; };
  std::vector<Img> img(files.size()); std::atomic<size_t> next{0}; std::vector<std::thread> pool;
  auto work = [&] { for (size_t i; (i = next.fetch_add(1)) < files.size();) { int c = 0; Img& m = img[i];
    if (unsigned char* d = stbi_load(files[i].string().c_str(), &m.w, &m.h, &c, 4)) { m.px.assign(d, d + size_t(m.w) * size_t(m.h) * 4); stbi_image_free(d); } } };
  const unsigned n = std::min<unsigned>(std::max(1u, std::thread::hardware_concurrency()), 8u);
  for (unsigned i = 1; i < n && i < files.size(); ++i) pool.emplace_back(work);
  work(); for (auto& t : pool) t.join();
  LogoSet s;
  for (auto& m : img) { if (m.px.empty()) continue; if (s.empty()) { s.w = m.w; s.h = m.h; } if (m.w == s.w && m.h == s.h) s.rgba.push_back(std::move(m.px)); }
  if (s.empty()) std::cerr << "[logo] nothing decodable at " << p << ", using the drawn wordmark\n";
  return s;
}
}
