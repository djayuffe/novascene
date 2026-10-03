#include "Analyzer.hpp"

namespace ss {

std::optional<Analysis> Analyzer::inspect(const std::filesystem::path& p) {
  std::ifstream f(p, std::ios::binary);
  if (!f) return {};

  const std::vector<char> data((std::istreambuf_iterator<char>(f)), {});
  openmpt_module* module = openmpt_module_create_from_memory2(
      data.data(), data.size(), nullptr, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr);
  if (!module) return {};

  Analysis analysis;
  const char* title = openmpt_module_get_metadata(module, "title");
  if (title) {
    analysis.title = title;
    openmpt_free_string(title);
  }

  analysis.orders = static_cast<int>(openmpt_module_get_num_orders(module));
  analysis.patterns = static_cast<int>(openmpt_module_get_num_patterns(module));
  analysis.channels = static_cast<int>(openmpt_module_get_num_channels(module));
  analysis.instruments = static_cast<int>(openmpt_module_get_num_instruments(module));
  analysis.samples = static_cast<int>(openmpt_module_get_num_samples(module));
  analysis.duration = openmpt_module_get_duration_seconds(module);
  openmpt_module_destroy(module);
  return analysis;
}


bool Analyzer::writeReport(const std::filesystem::path& path, const Analysis& analysis) {
  std::error_code ec;
  if (const auto parent = path.parent_path(); !parent.empty()) {
    std::filesystem::create_directories(parent, ec);
    if (ec) {
      std::cerr << "Analyzer: cannot create report directory " << parent
                << ": " << ec.message() << '\n';
      return false;
    }
  }

  std::ofstream out(path, std::ios::binary | std::ios::trunc);
  if (!out) {
    std::cerr << "Analyzer: cannot write report " << path << '\n';
    return false;
  }

  out << "# S3M Analysis\n\n"
      << "- Title: " << (analysis.title.empty() ? "(untitled)" : analysis.title) << "\n"
      << "- Orders: " << analysis.orders << "\n"
      << "- Patterns: " << analysis.patterns << "\n"
      << "- Channels: " << analysis.channels << "\n"
      << "- Instruments: " << analysis.instruments << "\n"
      << "- Samples: " << analysis.samples << "\n"
      << "- Duration: " << analysis.duration << " seconds\n";

  out.flush();
  if (!out) {
    std::cerr << "Analyzer: failed while writing report " << path << '\n';
    return false;
  }
  return true;
}

} // namespace ss
