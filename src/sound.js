// Short tones made in the browser. There are no sound files.
let ctx = null;
function note(freq, at, length, volume, shape = "sine") {
  try {
    ctx ??= new (window.AudioContext || window.webkitAudioContext)();
    const o = ctx.createOscillator(), g = ctx.createGain(), t = ctx.currentTime + at;
    o.type = shape; o.frequency.value = freq;
    o.connect(g); g.connect(ctx.destination);
    g.gain.setValueAtTime(0, t);
    g.gain.linearRampToValueAtTime(volume, t + 0.006);
    g.gain.linearRampToValueAtTime(0, t + length);
    o.start(t); o.stop(t + length);
  } catch { /* no sound here */ }
}
export const sound = {
  on: true,
  tap() { if (this.on) note(900, 0, 0.02, 0.02); },
  right(run) { if (!this.on) return; const b = 520 + Math.min(run, 7) * 55; note(b, 0, 0.07, 0.05); note(b * 1.25, 0.06, 0.1, 0.06); },
  wrong() { if (!this.on) return; note(280, 0, 0.1, 0.03, "triangle"); note(220, 0.08, 0.16, 0.03, "triangle"); },
};
