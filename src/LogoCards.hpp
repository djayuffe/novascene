#pragma once
#include "Common.hpp"
namespace ss {
struct LogoSet { int w{}, h{}; std::vector<std::vector<uint8_t>> rgba; bool empty() const { return rgba.empty(); } };
// Loads one image, or every UBER_* card in a directory (decoded in parallel, ordered by name).
LogoSet loadLogos(const std::filesystem::path& p);
}
