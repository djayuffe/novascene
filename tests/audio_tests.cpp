// Beat analysis and mixing, checked on generated modules whose tempo is known, then the
// whole chain through a real SDL callback (dummy driver).
#include "Audio.hpp"
#include "Timeline.hpp"
#include <thread>
namespace {
// Four-on-the-floor S3M: kick on every beat, snare on 2 and 4, hat between.
std::vector<uint8_t> makeS3M(int orders, int speed, int tempo, int beat, int off, float pitch, int swing = 0) {
  std::vector<uint8_t> f(96, 0);
  auto u16 = [&](size_t at, int v) { f[at] = uint8_t(v & 255); f[at + 1] = uint8_t(v >> 8); };
  auto align = [&] { while (f.size() % 16) f.push_back(0); return int(f.size() / 16); };
  std::memcpy(f.data(), "nova test", 9); f[28] = 0x1A; f[29] = 16; u16(32, orders); u16(34, 3); u16(36, 1); u16(40, 0x1300); u16(42, 2);
  std::memcpy(&f[44], "SCRM", 4); f[48] = 64; f[49] = uint8_t(speed); f[50] = uint8_t(tempo); f[51] = 0xB0; for (size_t i = 64; i < 96; ++i) f[i] = i < 68 ? uint8_t(i - 64) : 255;
  f.resize(96 + size_t(orders), 0); const size_t para = f.size(); f.resize(para + 8, 0);
  std::vector<uint8_t> pcm[3]; uint32_t rng = 1; auto noise = [&] { rng = rng * 1664525u + 1013904223u; return float(rng >> 16) / 32768.f - 1.f; };
  for (int i = 0; i < 2400; ++i) { const float t = float(i) / 8363.f; pcm[0].push_back(uint8_t(128 + 120 * std::exp(-t * 14.f) * std::sin(2.f * ss::kPi * pitch * t))); }
  for (int i = 0; i < 1400; ++i) pcm[1].push_back(uint8_t(128 + 90 * std::exp(-float(i) / 300.f) * noise()));
  for (int i = 0; i < 1500; ++i) pcm[2].push_back(uint8_t(128 + 50 * std::exp(-float(i) / 300.f) * noise()));
  size_t inst[3];
  for (int k = 0; k < 3; ++k) { const int p = align(); u16(para + size_t(k) * 2, p); inst[k] = f.size(); f.resize(f.size() + 80, 0); f[inst[k]] = 1; u16(inst[k] + 16, int(pcm[k].size())); f[inst[k] + 28] = 64; u16(inst[k] + 32, k == 2 ? 44100 : 8363); std::memcpy(&f[inst[k] + 76], "SCRS", 4); }
  const int pp = align(); u16(para + 6, pp); const size_t start = f.size(); f.resize(start + 2, 0);
  for (int r = 0; r < 64; ++r) {
    auto note = [&](int ch) { f.push_back(uint8_t(ch | 0x20)); f.push_back(0x40); f.push_back(uint8_t(ch + 1)); };
    const int k = (r - off + 64) % 64;
    if (k % beat == 0) note(0);
    if (k % (2 * beat) == beat) note(1);
    if (k % beat == beat / 2) note(2);
    if (swing) { f.push_back(uint8_t(3 | 0x80)); f.push_back(1); f.push_back(uint8_t(r % 2 ? speed - swing : speed + swing)); }   // Axx: alternate the speed
    f.push_back(0);
  }
  u16(start, int(f.size() - start));
  for (int k = 0; k < 3; ++k) { const int p = align(); f[inst[k] + 13] = uint8_t(p >> 16); u16(inst[k] + 14, p & 0xFFFF); f.insert(f.end(), pcm[k].begin(), pcm[k].end()); }
  return f;
}
int fail(const char* m, double v) { std::cerr << "FAILED: " << m << " (" << v << ")\n"; return 1; }
std::filesystem::path save(const char* n, const std::vector<uint8_t>& d) {
  const auto p = std::filesystem::temp_directory_path() / n; std::ofstream(p, std::ios::binary).write(reinterpret_cast<const char*>(d.data()), std::streamsize(d.size())); return p;
}
double bpmOf(int speed, int tempo, int beat) { return 24.0 * tempo / speed / beat; }
// Times of the drum hits of one pitch, from the audio itself.
std::vector<double> hits(const std::vector<float>& x, double hz) {
  std::vector<double> out; double re = 0, im = 0, prev = 0, hold = 0; const double k = 1 - std::exp(-2 * 3.14159265 * 30 / 48000);
  std::vector<double> env; for (size_t i = 0; i < x.size() / 2; ++i) { const double a = 2 * 3.14159265358979 * hz * double(i) / 48000, v = double(x[2 * i]); re += k * (v * std::cos(a) - re); im += k * (v * std::sin(a) - im); env.push_back(std::sqrt(re * re + im * im)); }
  const double top = *std::max_element(env.begin(), env.end());
  for (size_t i = 0; i < env.size(); ++i) { if (env[i] > .25 * top && prev <= .25 * top && double(i) > hold) { out.push_back(double(i) / 48000); hold = double(i) + 9600; } prev = env[i]; }
  return out;
}
}
int main() {
  int rc = 0;
  // --- 1. BPM, beat length and phase ---
  struct Case { int speed, tempo, beat, off, swing = 0; };
  for (const Case c : {Case{6, 125, 4, 0}, {3, 125, 8, 0}, {6, 140, 4, 0}, {4, 110, 6, 0}, {6, 118, 4, 2}, {5, 125, 4, 0}, {7, 150, 4, 0}, {6, 125, 4, 0, 1}, {3, 125, 8, 0, 1}}) {
    const auto p = save("nova_case.s3m", makeS3M(20, c.speed, c.tempo, c.beat, c.off, 62.f, c.swing)); const auto t = ss::analyze(p); const double want = bpmOf(c.speed, c.tempo, c.beat);
    if (!t) return fail("analyze", 0);
    std::printf("speed %d tempo %3d: %6.2f BPM (%6.2f), %d rows/beat, offset %d\n", c.speed, c.tempo, t->bpm, want, t->beatRows, t->beatOffset);
    if (std::fabs(t->bpm - want) > .02 * want || t->beatRows != c.beat) rc = fail("bpm", t->bpm);
    if (t->beatOffset != c.off) rc = fail("beat offset", t->beatOffset);
  }
  // --- 2. Mixing: B must start on A's bar, run at A's tempo, and its hits must land on A's hits ---
  for (const auto [sb, tb, bb, wa, wb] : {std::array{6, 132, 4, 0, 0}, {6, 112, 4, 0, 0}, {3, 128, 8, 0, 0}, {6, 160, 4, 0, 0}, {3, 84, 4, 0, 0}, {6, 74, 4, 0, 0}, {6, 130, 4, 1, 0}, {6, 130, 4, 0, 1}, {6, 128, 4, 2, 1}}) {
    const auto pa = save("nova_a.s3m", makeS3M(24, 6, 125, 4, 0, 62.f, wa)), pb = save("nova_b.s3m", makeS3M(24, sb, tb, bb, 0, 240.f, wb));
    const auto ia = ss::analyze(pa), ib = ss::analyze(pb); if (!ia || !ib) return fail("analyze pair", 0);
    ss::Mixer m; m.play(ss::loadModule(pa), *ia, 0, ss::Mixer::Mode::Cut); std::vector<float> all, buf(1024); double worst = 0, lo = 1e9, hi = 0; int mixing = 0; bool sent = false; double done = 0, start = 0;
    for (int b = 0; b < 48000 * 40 / 512; ++b) {
      if (!sent && b * 512 > 48000 * 3) { m.play(ss::loadModule(pb), *ib, 1, ss::Mixer::Mode::Mix); sent = true; }
      m.render(buf.data(), 512); all.insert(all.end(), buf.begin(), buf.end()); m.collect(); const auto s = m.status(); const double t = b * 512 / 48000.0;
      if (s.state == 2) { if (!mixing++) start = t; lo = std::min(lo, double(s.bpmB)); hi = std::max(hi, double(s.bpmB)); worst = std::max(worst, std::fabs(double(s.phaseError)) * 60000 / double(s.bpmA)); } else if (mixing && done == 0) done = t;
    }
    for (float v : all) if (!(std::fabs(v) <= 1.f)) return fail("clipping", double(v));
    // Hits of both drums while both are audible.
    const auto a = hits(all, 62.0), b = hits(all, 240.0); double off = 0; int n = 0;
    for (double h : b) if (h > start + .3 && h < done - .3) { double best = 1; for (double g : a) best = std::min(best, std::fabs(g - h)); if (best < .2) { off = std::max(off, best); ++n; } }
    const double bar = 4 * 60 / 125.0, late = std::fmod(start + bar * .5, bar) - bar * .5;
    std::printf("125 + %6.2f BPM: starts %+.0f ms from the bar, phase lock within %.2f ms, audible drums within %.1f ms (%d pairs), mix %.1f s, tempo %.2f..%.2f, ends at %.2f BPM\n", bpmOf(sb, tb, bb), late * 1000, worst, off * 1000, n, done - start, lo, hi, double(m.status().bpmA));
    if (hi - lo > 2.6) rc = fail("tempo wobble", hi - lo);
    if (!mixing || done == 0) rc = fail("mix did not finish", mixing);
    if (std::fabs(late) > .025) rc = fail("start on the bar", late);
    if (worst > 6) rc = fail("phase lock", worst);
    if (n < 2 || off > .030) rc = fail("audible alignment", off);
    if (std::fabs(double(m.status().bpmA) - ib->bpm) > .5) rc = fail("tempo glide back", double(m.status().bpmA));
  }
  // --- 3. Live: callback, onsets, library, automatic mix ---
  if (SDL_Init(SDL_INIT_AUDIO) != 0) { std::cerr << "SDL audio: " << SDL_GetError() << '\n'; return 1; }
  const auto dir = std::filesystem::temp_directory_path() / "nova_music_test"; std::filesystem::remove_all(dir); std::filesystem::create_directories(dir);
  std::filesystem::copy_file(save("nova_a.s3m", makeS3M(6, 6, 125, 4, 0, 62.f)), dir / "01 One.s3m"); std::filesystem::copy_file(save("nova_b.s3m", makeS3M(6, 6, 130, 4, 0, 62.f)), dir / "02 Two.s3m"); std::ofstream(dir / "notes.txt") << "x";
  {
    ss::Library lib; if (lib.add(dir) != 0 || lib.size() != 2 || lib.tracks()[1].name != "TWO" || lib.add(dir / "02 Two.s3m") != 1 || lib.size() != 2) rc = fail("library", lib.size());
    ss::AudioPlayer p; ss::SyncEngine sync; if (!p.open(lib, 0)) return fail("open", 0);
    int kicks = 0; float peak = 0, lit = 0; const double from = p.mixer().snapshot().seconds;
    auto run = [&](int frames, auto&& until) { for (int f = 0; f < frames; ++f) { p.poll(true); const auto i = p.mixer().impulse(); kicks += i.kick > 0; const auto c = sync.update(p.mixer().snapshot(), i, 1.0 / 60); peak = std::max(peak, c.kick); for (float v : p.mixer().features().spectrum) lit = std::max(lit, v); if (until()) return true; std::this_thread::sleep_for(std::chrono::microseconds(16667)); } return false; };
    run(300, [] { return false; }); const double expect = (p.mixer().snapshot().seconds - from) / .48;
    std::printf("live: %d kicks, %.1f expected\n", kicks, expect); if (std::fabs(kicks - expect) > 2.5 || peak < .5f || lit < .9f) rc = fail("live kicks", kicks);
    p.mixer().seekBy(20); if (!run(1500, [&] { return p.mixer().status().track == 1 && p.mixer().status().state == 0; })) rc = fail("automatic mix", p.mixer().status().track);
    p.choose(0, ss::Mixer::Mode::Cut); p.choose(1, ss::Mixer::Mode::Cut); p.choose(0, ss::Mixer::Mode::Cut);   // impatient user: the last choice wins
    if (!run(400, [&] { return p.mixer().status().track == 0 && p.mixer().status().state == 0; })) rc = fail("cut", p.mixer().status().track);
    p.close();
  }
  std::filesystem::remove_all(dir); SDL_Quit(); return rc;
}
