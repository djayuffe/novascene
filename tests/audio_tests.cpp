// Integration test: S3M -> libopenmpt -> SDL callback -> analyzer -> SyncEngine -> Timeline.
#include "Audio.hpp"
#include "Timeline.hpp"
#include <thread>
namespace {
// A 24-order module: kick every 8 rows, snare on the off-beat, hat every 2 rows.
std::vector<uint8_t> makeS3M(int orders) {
  std::vector<uint8_t> f(96, 0);
  auto u16 = [&](size_t at, int v) { f[at] = uint8_t(v & 255); f[at + 1] = uint8_t(v >> 8); };
  auto align = [&] { while (f.size() % 16) f.push_back(0); return int(f.size() / 16); };
  std::memcpy(f.data(), "nova test", 9); f[28] = 0x1A; f[29] = 16; u16(32, orders); u16(34, 3); u16(36, 1); u16(40, 0x1300); u16(42, 2);
  std::memcpy(&f[44], "SCRM", 4); f[48] = 64; f[49] = 6; f[50] = 125; f[51] = 0xB0; for (size_t i = 64; i < 96; ++i) f[i] = i < 67 ? uint8_t(i - 64) : 255;
  f.resize(96 + size_t(orders), 0); const size_t para = f.size(); f.resize(para + 8, 0);
  std::vector<uint8_t> pcm[3]; uint32_t rng = 1; auto noise = [&] { rng = rng * 1664525u + 1013904223u; return float(rng >> 16) / 32768.f - 1.f; };
  for (int i = 0; i < 2400; ++i) { const float t = float(i) / 8363.f; pcm[0].push_back(uint8_t(128 + 120 * std::exp(-t * 14.f) * std::sin(2.f * ss::kPi * 62.f * t))); }
  for (int i = 0; i < 1400; ++i) pcm[1].push_back(uint8_t(128 + 90 * std::exp(-float(i) / 300.f) * noise()));
  for (int i = 0; i < 1500; ++i) pcm[2].push_back(uint8_t(128 + 50 * std::exp(-float(i) / 300.f) * noise()));
  size_t inst[3];
  for (int k = 0; k < 3; ++k) { const int p = align(); u16(para + size_t(k) * 2, p); inst[k] = f.size(); f.resize(f.size() + 80, 0); f[inst[k]] = 1; u16(inst[k] + 16, int(pcm[k].size())); f[inst[k] + 28] = 64; u16(inst[k] + 32, k == 2 ? 44100 : 8363); std::memcpy(&f[inst[k] + 76], "SCRS", 4); }
  const int pp = align(); u16(para + 6, pp); const size_t start = f.size(); f.resize(start + 2, 0);
  for (int r = 0; r < 64; ++r) {
    auto note = [&](int ch) { f.push_back(uint8_t(ch | 0x20)); f.push_back(0x40); f.push_back(uint8_t(ch + 1)); };
    if (r % 8 == 0) note(0);
    if (r % 16 == 12) note(1);
    if (r % 2 == 0) note(2);
    f.push_back(0);
  }
  u16(start, int(f.size() - start));
  for (int k = 0; k < 3; ++k) { const int p = align(); f[inst[k] + 13] = uint8_t(p >> 16); u16(inst[k] + 14, p & 0xFFFF); f.insert(f.end(), pcm[k].begin(), pcm[k].end()); }
  return f;
}
int fail(const char* m, double v) { std::cerr << "FAILED: " << m << " (" << v << ")\n"; return 1; }
}
int main() {
  if (SDL_Init(SDL_INIT_AUDIO) != 0) { std::cerr << "SDL audio: " << SDL_GetError() << '\n'; return 1; }
  const auto path = std::filesystem::temp_directory_path() / "nova_audio_test.s3m";
  { const auto d = makeS3M(24); std::ofstream(path, std::ios::binary).write(reinterpret_cast<const char*>(d.data()), std::streamsize(d.size())); }
  int rc = 0;
  {
    ss::AudioPlayer a; ss::SyncEngine sync; ss::Timeline tl;
    if (!a.open(path)) return fail("open", 0);
    if (a.orders() != 24) return fail("orders", a.orders());
    tl.setSongOrders(a.orders());
    int kicks = 0, snares = 0, hats = 0, drops = 0; float peak = 0, lit = 0; const double from = a.snapshot().seconds;
    for (int f = 0; f < 420; ++f) {
      const auto i = a.impulse(); kicks += i.kick > 0; snares += i.snare > 0; hats += i.hat > 0;
      const auto c = sync.update(a.snapshot(), i, 1.0 / 60); peak = std::max(peak, c.kick); drops += c.drop > .99f;
      for (float v : a.features().spectrum) lit = std::max(lit, v);
      std::this_thread::sleep_for(std::chrono::microseconds(16667));
    }
    const double played = a.snapshot().seconds - from, expect = played / (8 * .12);
    std::printf("%.2f s: kick %d (%.1f expected) snare %d hat %d peak %.2f spectrum %.2f\n", played, kicks, expect, snares, hats, double(peak), double(lit));
    if (played < 5) rc = fail("playback speed", played);
    if (std::fabs(kicks - expect) > 2.0) rc = fail("kick count", kicks);
    if (snares < 2 || hats < 8) rc = fail("snare/hat", snares);
    if (peak < .5f || lit < .9f) rc = fail("levels", double(peak));
    for (int ch : {35, 7, 20}) {   // N/P: land exactly on the chapter that was asked for
      const int q = tl.startQuarter(ch); a.seekOrder(q / 4, (q % 4) * 16); std::this_thread::sleep_for(std::chrono::milliseconds(120));
      const auto s = a.snapshot(); if (tl.sceneAt(s.order, s.row) != ch) rc = fail("seek to chapter", ch);
    }
    a.seek(1e9); std::this_thread::sleep_for(std::chrono::milliseconds(400));
    if (a.snapshot().order != 0) rc = fail("loop to start", a.snapshot().order);
    a.close(); if (a.valid()) rc = fail("close", 0);
  }
  std::filesystem::remove(path); SDL_Quit(); return rc;
}
