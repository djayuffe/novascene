#include "Library.hpp"
#include <array>
namespace ss {
openmpt_module* loadModule(const std::filesystem::path& p) {
  std::ifstream f(p, std::ios::binary); if (!f) return nullptr;
  const std::vector<char> d((std::istreambuf_iterator<char>(f)), {});
  return openmpt_module_create_from_memory2(d.data(), d.size(), openmpt_log_func_silent, nullptr, nullptr, nullptr, nullptr, nullptr, nullptr);
}
int Library::add(const std::filesystem::path& p) {
  std::error_code ec; std::vector<std::filesystem::path> files;
  auto playable = [](const std::filesystem::path& f) { auto x = f.extension().string(); return x.size() > 1 && openmpt_is_extension_supported(x.c_str() + 1) == 1; };
  if (std::filesystem::is_directory(p, ec)) {
    for (const auto& e : std::filesystem::directory_iterator(p, ec)) if (e.is_regular_file(ec) && playable(e.path())) files.push_back(e.path());
    std::sort(files.begin(), files.end());
  } else if (std::filesystem::is_regular_file(p, ec)) files.push_back(p);
  int first = -1;
  for (const auto& f : files) {
    int at = -1; for (int i = 0; i < size(); ++i) if (std::filesystem::equivalent(tracks_[size_t(i)].path, f, ec)) at = i;
    if (at < 0) {
      std::string n = f.stem().string(); size_t k = 0; while (k < n.size() && std::isdigit(static_cast<unsigned char>(n[k]))) ++k;
      if (k && k < n.size() && n[k] == ' ') n.erase(0, k + 1);   // "03 Artist - Title"
      for (char& c : n) c = c == '_' ? ' ' : char(std::toupper(static_cast<unsigned char>(c)));
      at = size(); tracks_.push_back({f, n, {}});
    }
    if (first < 0) first = at;
  }
  return first;
}
std::optional<TrackInfo> analyze(const std::filesystem::path& p) {
  openmpt_module* m = loadModule(p); if (!m) return {};
  constexpr int kRate = 22050, kBlock = 96;                      // 4.4 ms
  openmpt_module_set_render_param(m, OPENMPT_MODULE_RENDER_INTERPOLATIONFILTER_LENGTH, 1);
  struct Row { int order, row; float low{}, full{}, power{}; int blocks{}; };
  std::vector<Row> rows; std::array<float, kBlock> x{}; float lp = 0, lp2 = 0, el = 0, ef = 0; int order = -1, row = -1; size_t blocks = 0;
  for (; blocks < size_t(kRate) * 600 / kBlock; ++blocks) {
    if (openmpt_module_read_float_mono(m, kRate, kBlock, x.data()) == 0) break;
    const int o = openmpt_module_get_current_order(m), r = openmpt_module_get_current_row(m);
    if (o != order || r != row) { rows.push_back({o, r}); order = o; row = r; }
    float l = 0, f = 0; for (float v : x) { lp += .045f * (v - lp); lp2 += .045f * (lp - lp2); l += lp2 * lp2; f += v * v; }
    const float nl = std::log1p(4000.f * l / kBlock), nf = std::log1p(1000.f * f / kBlock);
    Row& q = rows.back(); q.low = std::max(q.low, nl - el); q.full = std::max(q.full, nf - ef); q.power += f / kBlock; ++q.blocks;
    el += (nl - el) * .35f; ef += (nf - ef) * .35f;
  }
  TrackInfo t; t.channels = openmpt_module_get_num_channels(m); t.orders = openmpt_module_get_num_orders(m); openmpt_module_destroy(m);
  t.seconds = double(blocks) * kBlock / kRate;
  const int N = int(rows.size()); if (N < 32) return t;
  for (Row& r : rows) { r.power /= float(std::max(1, r.blocks)); }
  // Typical row length over eight rows at a time: many modules swing by alternating the speed.
  auto span = [&](int i, int n) { int b = 0; for (int k = i; k < i + n; ++k) b += rows[size_t(k)].blocks; return b * double(kBlock) / kRate / n; };
  std::vector<double> len; for (int i = 0; i + 8 <= N; ++i) len.push_back(span(i, 8));
  std::nth_element(len.begin(), len.begin() + long(len.size() / 2), len.end()); double sum = 0; int cnt = 0; const double typical = len[len.size() / 2];
  for (double l : len) if (std::fabs(l / typical - 1) < .02) { sum += l; ++cnt; }
  const double rowSec = sum / std::max(1, cnt);
  // Autocorrelation of the per-row onsets, weighted towards tempos people dance to.
  std::vector<float> on(static_cast<size_t>(N)); float mean = 0; for (int i = 0; i < N; ++i) { on[size_t(i)] = 1.6f * rows[size_t(i)].low + rows[size_t(i)].full; mean += on[size_t(i)] / float(N); }
  for (float& v : on) v -= mean;
  auto ac = [&](int lag) { if (lag >= N / 2) return 0.0; double s = 0; for (int i = lag; i < N; ++i) s += double(on[size_t(i)]) * double(on[size_t(i - lag)]); return s / (N - lag); };
  const double r0 = std::max(1e-9, ac(0)); double best = -1e9;
  for (int lag = 2; lag <= 24; ++lag) {
    const double bpm = 60.0 / (rowSec * lag); if (bpm < 70 || bpm > 190) continue;
    const double o = std::log2(bpm / 126.0) / .55, grid = lag == 4 || lag == 8 ? .16 : lag == 6 || lag == 12 || lag == 3 || lag == 16 ? .05 : 0.0;   // trackers think in fours
    const double s = (ac(lag) + .6 * ac(2 * lag) + .4 * ac(4 * lag)) / (2.0 * r0) * std::exp(-.5 * o * o) + grid;
    if (s > best) { best = s; t.beatRows = lag; t.bpm = bpm; }
  }
  // Which row of the beat, and which beat of the bar, carries the weight.
  const int B = t.beatRows, bar = 4 * B; std::vector<double> h(size_t(bar), 0.0);
  for (const Row& r : rows) h[size_t(r.row % bar)] += double(r.low) * 1.6 + double(r.full);
  double top = -1; for (int o = 0; o < B; ++o) { double s = o == 0 ? .10 * std::accumulate(h.begin(), h.end(), 0.0) / B : 0; for (int k = 0; k < 4; ++k) s += h[size_t(o + k * B)]; if (s > top) { top = s; t.beatOffset = o; } }
  top = -1; for (int k = 0; k < 4; ++k) { const double s = h[size_t(t.beatOffset + k * B)] * (k == 0 ? 1.25 : 1.0); if (s > top) { top = s; t.barOffset = t.beatOffset + k * B; } }
  // Loudness of the busy half of the track.
  std::vector<float> pw; for (const Row& r : rows) pw.push_back(r.power);
  std::nth_element(pw.begin(), pw.begin() + N / 2, pw.end()); float loud = 0; int nl = 0; const float med = pw[size_t(N / 2)];
  for (const Row& r : rows) if (r.power >= med) { loud += r.power; ++nl; }
  const float rms = std::sqrt(loud / float(std::max(1, nl))); t.gain = std::clamp(.17f / std::max(rms, .01f), .4f, 2.5f);
  t.inBpm = t.bpm;
  auto barPower = [&](int i) { float s = 0; const int e = std::min(N, i + bar); for (int k = i; k < e; ++k) s += rows[size_t(k)].power; return s / float(std::max(1, e - i)); };
  auto isBar = [&](int i) { return ((rows[size_t(i)].row - t.barOffset) % bar + bar) % bar == 0; };
  for (int i = 0; i < N / 4; ++i) if (isBar(i) && barPower(i) > .30f * med) { t.inOrder = rows[size_t(i)].order; t.inRow = rows[size_t(i)].row; t.inBpm = 60.0 / (span(i, bar) * B); break; }
  for (int i = N - 6 * bar; i > N * 3 / 5; --i) if (isBar(i) && barPower(i + bar) > .45f * med && barPower(i + 3 * bar) > .30f * med) { t.outOrder = rows[size_t(i)].order; t.outRow = rows[size_t(i)].row; break; }
  if (t.outOrder == 1 << 20) { const Row& r = rows[size_t(N * 17 / 20)]; t.outOrder = r.order; t.outRow = r.row; }
  return t;
}
}
