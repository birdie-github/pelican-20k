// Writes the soundtrack to a WAV file:  g++ -O2 wav.cpp -o wav && ./wav audio.wav
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cmath>
#include <cstdint>
#include <initializer_list>
enum { SR = 44100 };
#include "synth_d.inc"
static int16_t pcm[N*2];
int main(int c, char **v) {
  FILE *f = fopen(c > 1 ? v[1] : "audio.wav", "wb");
  if (!f) { perror("wav"); return 1; }
  synth(pcm);
  for (int i = 0; i < N*2; i++) pcm[i] = pcm[i]*.8414f;      // -1.5 dB, so lossy encoders have room
  uint32_t n = sizeof pcm, h[11] = {0x46464952, n+36, 0x45564157, 0x20746d66, 16, 0x20001, SR, SR*4, 0x100004, 0x61746164, n};
  fwrite(h, 1, 44, f); fwrite(pcm, 1, n, f); fclose(f);
}
