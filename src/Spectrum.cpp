#include "Spectrum.hpp"
#include "Simd.hpp"
namespace ss {
using namespace simd;
RealFft::RealFft() {
  for (int i = 0; i < kFftSize; ++i) window_[i] = 0.5f - 0.5f * std::cos(2.f * kPi * float(i) / float(kFftSize));
  for (int i = 0; i < H; ++i) {
    const double a = -2.0 * 3.14159265358979323846 * i / H, b = a * 0.5;
    twr_[i] = float(std::cos(a)); twi_[i] = float(std::sin(a));
    ur_[i] = float(std::cos(b)); ui_[i] = float(std::sin(b));
  }
}
void RealFft::magnitudes(const float* in, float* mag) {
  // Pack N reals as N/2 complex values, windowed.
  for (int i = 0; i < H; i += 4) {
    const f4 a = load(in + 2 * i) * load(window_ + 2 * i), b = load(in + 2 * i + 4) * load(window_ + 2 * i + 4);
    store(ar_ + i, even(a, b)); store(ai_ + i, odd(a, b));
  }
  // Stockham autosort radix-2: no bit reversal, every stage walks memory linearly.
  float *xr = ar_, *xi = ai_, *yr = br_, *yi = bi_;
  for (int s = 1, m = H / 2; m >= 1; s *= 2, m /= 2) {
    const int n2 = H / 2;
    if (s == 1) {
      for (int p = 0; p < m; p += 4) {
        const f4 r0 = load(xr + p), i0 = load(xi + p), r1 = load(xr + p + n2), i1 = load(xi + p + n2);
        const f4 wr = load(twr_ + p), wi = load(twi_ + p), sr = r0 + r1, si = i0 + i1, dr = r0 - r1, di = i0 - i1;
        const f4 tr = dr * wr - di * wi, ti = dr * wi + di * wr;
        store(yr + 2 * p, ziplo(sr, tr)); store(yr + 2 * p + 4, ziphi(sr, tr));
        store(yi + 2 * p, ziplo(si, ti)); store(yi + 2 * p + 4, ziphi(si, ti));
      }
    } else {
      for (int p = 0; p < m; ++p) {
        const float wr = twr_[p * s], wi = twi_[p * s];
        const float *r0 = xr + s * p, *i0 = xi + s * p, *r1 = r0 + n2, *i1 = i0 + n2;
        float *a = yr + 2 * s * p, *b = yi + 2 * s * p, *c = a + s, *d = b + s;
        if (s >= 4) {
          const f4 vr = set1(wr), vi = set1(wi);
          for (int q = 0; q < s; q += 4) {
            const f4 R0 = load(r0 + q), I0 = load(i0 + q), R1 = load(r1 + q), I1 = load(i1 + q), dr = R0 - R1, di = I0 - I1;
            store(a + q, R0 + R1); store(b + q, I0 + I1);
            store(c + q, dr * vr - di * vi); store(d + q, dr * vi + di * vr);
          }
        } else for (int q = 0; q < s; ++q) {
          const float dr = r0[q] - r1[q], di = i0[q] - i1[q];
          a[q] = r0[q] + r1[q]; b[q] = i0[q] + i1[q];
          c[q] = dr * wr - di * wi; d[q] = dr * wi + di * wr;
        }
      }
    }
    std::swap(xr, yr); std::swap(xi, yi);
  }
  // Untangle the real spectrum: X[k] = E[k] + W^k O[k].
  const float g = 4.f / float(kFftSize);   // Hann coherent gain is 1/2
  auto one = [&](int k) {
    const int j = (H - k) & (H - 1);
    const float er = .5f * (xr[k] + xr[j]), ei = .5f * (xi[k] - xi[j]), or_ = .5f * (xi[k] + xi[j]), oi = .5f * (xr[j] - xr[k]);
    const float r = er + or_ * ur_[k] - oi * ui_[k], i = ei + or_ * ui_[k] + oi * ur_[k];
    mag[k] = g * std::sqrt(r * r + i * i);
  };
  one(0);
  const f4 h = set1(.5f), vg = set1(g);
  int k = 1;
  for (; k + 4 <= H; k += 4) {
    const f4 a = load(xr + k), b = load(xi + k), c = rev(load(xr + H - k - 3)), d = rev(load(xi + H - k - 3));
    const f4 er = h * (a + c), ei = h * (b - d), orr = h * (b + d), oi = h * (c - a), ur = load(ur_ + k), ui = load(ui_ + k);
    const f4 r = er + orr * ur - oi * ui, i = ei + orr * ui + oi * ur;
    store(mag + k, vg * vsqrt(r * r + i * i));
  }
  for (; k < H; ++k) one(k);
}
void SpectrumAnalyzer::reset(int sampleRate) {
  rate_ = float(std::max(8000, sampleRate));
  std::fill(std::begin(ring_), std::end(ring_), 0.f); pos_ = 0; agc_ = .05f; kick_ = snare_ = hat_ = {}; f_ = {};
  // 64 bands, 40 Hz..16 kHz, evenly spaced in log frequency.
  const float top = std::min(16000.f, rate_ * .45f), bin = rate_ / float(kFftSize);
  for (int b = 0; b < kSpectrumBins; ++b) {
    const float f0 = 40.f * std::pow(top / 40.f, float(b) / 64.f) / bin, f1 = 40.f * std::pow(top / 40.f, float(b + 1) / 64.f) / bin;
    lo_[b] = std::clamp(int(f0), 1, kFftSize / 2 - 2); frac_[b] = clamp01(f0 - float(lo_[b]));
    hi_[b] = f1 - f0 < 1.f ? lo_[b] + 1 : std::clamp(int(std::ceil(f1)), lo_[b] + 1, kFftSize / 2 - 1);   // narrower than a bin: interpolate
  }
}
float SpectrumAnalyzer::Detector::step(float e, float dt, float minimum) {
  const float flux = std::max(0.f, e - prev); prev = e;
  hold = std::max(0.f, hold - dt);
  // Relative to this band's own recent hits, so a snare leaking into the lows is not a kick.
  const bool on = hold <= 0.f && flux > minimum && flux > 2.2f * mean && flux > .45f * top;
  top = std::max(flux, top * std::exp(-dt * .35f));
  mean += (flux - mean) * (1.f - std::exp(-dt * 3.f));
  if (!on) return 0.f;
  hold = .09f;
  return clamp01(.55f + 1.6f * flux);
}
SpectrumAnalyzer::Onsets SpectrumAnalyzer::process(const float* st, int n) {
  Onsets o; if (n <= 0) return o;
  // De-interleave, downmix, and take level + balance in the same pass.
  f4 sl = set1(0), sr = set1(0), pk = set1(0); const f4 half = set1(.5f);
  int i = 0; const float* tail = st;
  auto push = [&](float m) { ring_[pos_] = m; pos_ = (pos_ + 1) & (kFftSize - 1); };
  if ((pos_ & 3) == 0) for (; i + 4 <= n; i += 4) {
    const f4 a = load(st + 2 * i), b = load(st + 2 * i + 4), l = even(a, b), r = odd(a, b), m = half * (l + r);
    sl = sl + l * l; sr = sr + r * r; pk = vmax(pk, vabs(m));
    store(ring_ + pos_, m); pos_ = (pos_ + 4) & (kFftSize - 1);
  }
  float L = hsum(sl), R = hsum(sr);
  for (; i < n; ++i) { const float l = tail[2 * i], r = tail[2 * i + 1]; L += l * l; R += r * r; push(.5f * (l + r)); }
  const float dt = float(n) / rate_, rms = std::sqrt((L + R) / float(2 * n));
  std::copy(ring_ + pos_, ring_ + kFftSize, lin_); std::copy(ring_, ring_ + pos_, lin_ + kFftSize - pos_);
  fft_.magnitudes(lin_, mag_);
  // Automatic gain: follow the loudest band down slowly so quiet modules still fill the screen.
  float raw[kSpectrumBins], top = 1e-6f;
  for (int b = 0; b < kSpectrumBins; ++b) {
    float v;
    if (hi_[b] - lo_[b] <= 1) v = mag_[lo_[b]] * (1.f - frac_[b]) + mag_[lo_[b] + 1] * frac_[b];
    else { v = 0.f; for (int k = lo_[b]; k < hi_[b]; ++k) v = std::max(v, mag_[k]); }
    raw[b] = v * (1.f + 2.2f * float(b) / 64.f); top = std::max(top, raw[b]);   // tilt: treble carries less energy
  }
  agc_ = std::max({top, agc_ * std::exp(-dt * .25f), .01f});
  const float inv = 1.f / agc_, fall = std::exp(-dt * 7.f);
  for (int b = 0; b < kSpectrumBins; b += 4) {   // sqrt = gentle compression; fast attack, smooth fall
    const f4 v = vmin(vsqrt(load(raw + b) * set1(inv)), set1(1.f));
    store(f_.spectrum + b, vmax(v, load(f_.spectrum + b) * set1(fall)));
  }
  auto band = [&](float a, float z) { const float bin = rate_ / float(kFftSize); const int x = std::max(1, int(a / bin)), y = std::min(kFftSize / 2, int(z / bin) + 1);
    float s = 0.f; for (int k = x; k < y; ++k) s += mag_[k] * mag_[k]; return std::sqrt(s) * inv; };
  const float lo = band(35.f, 150.f), sn = band(1200.f, 5000.f) * 1.6f, hh = band(7000.f, 16000.f) * 3.f;
  o.kick = kick_.step(lo, dt, .10f); o.snare = snare_.step(sn, dt, .12f); o.hat = hat_.step(hh, dt, .10f);
  if (lo > sn && (o.kick > 0.f || kick_.hold > .04f)) o.snare = 0.f;   // the click of a kick is not a snare
  f_.low = clamp01(lo * .8f); f_.mid = clamp01(band(150.f, 2500.f) * .7f); f_.high = clamp01(hh * .8f); f_.level = clamp01(rms * 2.8f);
  const float pan = (L + R) > 1e-7f ? (std::sqrt(R) - std::sqrt(L)) / (std::sqrt(R) + std::sqrt(L)) : 0.f;
  f_.pan += (pan - f_.pan) * (1.f - std::exp(-dt * 6.f));
  // Scope: 128 points over 512 samples, triggered on a rising zero crossing so it stands still.
  int z = 0; for (int k = 1; k < kFftSize - 512; ++k) if (lin_[k - 1] < 0.f && lin_[k] >= 0.f) { z = k; break; }
  const float amp = 1.f / std::max(.08f, hmax(pk) * 1.1f);
  for (int k = 0; k < kWaveSize; ++k) f_.wave[k] = std::clamp(lin_[z + 4 * k] * amp, -1.f, 1.f);
  return o;
}
}
