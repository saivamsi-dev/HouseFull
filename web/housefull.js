// Small browser helpers used by lib/platform/platform_web.dart.
(() => {
  let installPrompt = null;
  window.addEventListener('beforeinstallprompt', (e) => {
    e.preventDefault();
    installPrompt = e;
  });
  window.addEventListener('appinstalled', () => { installPrompt = null; });

  // ---- The phone's keyboard. ----
  // Flutter remembers the wrong page height when the keyboard opens or closes
  // while a text box is connecting, and the board then stays cut in half.
  // So let the keyboard lie over the page, and report its height instead.
  let keyboardChanged = () => {};
  // A box that keeps the cursor after its keyboard closed confuses Flutter too.
  const stopTyping = () => {
    const box = document.activeElement;
    if (box && /^(INPUT|TEXTAREA)$/.test(box.tagName)) box.blur();
  };
  const keyboard = navigator.virtualKeyboard;
  if (keyboard) {
    keyboard.overlaysContent = true;
    keyboard.addEventListener('geometrychange', () => {
      const { height } = keyboard.boundingRect;
      if (height === 0) stopTyping();
      keyboardChanged(height);
    });
  }
  // Other browsers shrink the page. This runs before Flutter's own listener.
  const view = window.visualViewport;
  if (view) {
    let { width, height } = view;
    view.addEventListener('resize', () => {
      if (view.width === width && view.height - height > 100) stopTyping();
      ({ width, height } = view);
    });
  }

  // ---- Sound. Everything is made here, so there are no files to download. ----
  let audio = null;
  let output = null;
  let volume = null;
  let noise = null;
  let later = 0; // Seconds until the sound being made should start.
  let muted = false;
  try { muted = localStorage.getItem('housefull-muted') === '1'; } catch { /* private mode */ }

  // Phones allow sound only after a tap. iPhones count the end of the tap,
  // not the start, so listen for both.
  const wake = () => {
    const Ctx = window.AudioContext || window.webkitAudioContext;
    if (!Ctx) return;
    if (!audio) {
      audio = new Ctx();
      output = audio.createDynamicsCompressor();
      volume = audio.createGain();
      volume.gain.value = muted ? 0 : 1;
      output.connect(volume).connect(audio.destination);
      noise = audio.createBuffer(1, audio.sampleRate / 2, audio.sampleRate);
      const data = noise.getChannelData(0);
      for (let i = 0; i < data.length; i++) data[i] = Math.random() * 2 - 1;
    }
    if (audio.state !== 'running') audio.resume().catch(() => {});
  };
  // Calls and other apps can pause the sound. Carry on when the player is back.
  document.addEventListener('visibilitychange', () => {
    if (audio && !document.hidden) audio.resume().catch(() => {});
  });
  for (const type of ['pointerdown', 'pointerup', 'touchend', 'click', 'keydown']) {
    window.addEventListener(type, wake, true);
  }

  const fade = (volume, at, length) => {
    const gain = audio.createGain();
    gain.gain.setValueAtTime(0.0001, at);
    gain.gain.exponentialRampToValueAtTime(volume, at + 0.005);
    gain.gain.exponentialRampToValueAtTime(0.0001, at + length);
    gain.connect(output);
    return gain;
  };
  // A note, optionally sliding to another pitch.
  const tone = (freq, start, length, volume, { type = 'triangle', to = freq } = {}) => {
    const at = audio.currentTime + later + start;
    const osc = audio.createOscillator();
    osc.type = type;
    osc.frequency.setValueAtTime(freq, at);
    osc.frequency.exponentialRampToValueAtTime(to, at + length);
    osc.connect(fade(volume, at, length));
    osc.start(at);
    osc.stop(at + length + 0.02);
  };
  // A burst of filtered noise: knocks, rattles and whooshes.
  const knock = (freq, start, length, volume, { q = 4, to = freq } = {}) => {
    const at = audio.currentTime + later + start;
    const source = audio.createBufferSource();
    source.buffer = noise;
    const filter = audio.createBiquadFilter();
    filter.type = 'bandpass';
    filter.Q.value = q;
    filter.frequency.setValueAtTime(freq, at);
    filter.frequency.exponentialRampToValueAtTime(to, at + length);
    source.connect(filter).connect(fade(volume, at, length));
    source.start(at, Math.random() * 0.2);
    source.stop(at + length + 0.02);
  };
  // Hard plastic hitting wood: a few short, unrelated rings and a tiny click.
  const clack = (start, volume) => {
    const pitch = 0.88 + Math.random() * 0.24;
    [[1150, 0.045, 1], [1930, 0.03, 0.6], [3270, 0.018, 0.35]].forEach(([f, length, part]) =>
      tone(f * pitch, start, length, volume * part, { type: 'sine' }));
    knock(2400 * pitch, start, 0.012, volume, { q: 0.8 });
  };
  const tune = (notes, gap, length, volume) =>
    notes.forEach((f, i) => tone(f, i * gap, i === notes.length - 1 ? length * 2.5 : length, volume));

  // A dappu drum: a deep skin and a sharp stick.
  const drum = (start, volume, high = false) => {
    tone(high ? 330 : 150, start, high ? 0.09 : 0.2, volume, { type: 'sine', to: high ? 210 : 62 });
    knock(high ? 2600 : 700, start, high ? 0.05 : 0.07, volume * 0.9, { q: 1.2 });
  };
  const claps = (start, count, gap, volume) => {
    for (let i = 0; i < count; i++) {
      knock(1200 + Math.random() * 1400, start + i * gap + Math.random() * 0.02, 0.035, volume, { q: 1.4 });
    }
  };
  // Teenmaar, as [time in beats, high or low drum].
  const teenmaar = (start, beat, rounds, volume) => {
    for (let r = 0; r < rounds; r++) {
      for (const [t, high] of [[0, 0], [0.5, 1], [0.75, 1], [1, 0], [1.5, 1], [2, 0], [2.25, 1], [2.5, 1], [2.75, 1]]) {
        drum(start + (r * 3 + t) * beat, volume, !!high);
      }
    }
  };

  const sounds = {
    tap: () => knock(1800, 0, 0.03, 0.25),
    // Balls tumble in the cage, then one pops out.
    ball: () => {
      for (let i = 0; i < 9; i++) knock(1700 + Math.random() * 1500, i * 0.045 + Math.random() * 0.02, 0.025, 0.2, { q: 6 });
      tone(300, 0.44, 0.12, 0.4, { type: 'sine', to: 900 });
      tone(1320, 0.54, 0.3, 0.16);
    },
    // A rubber stamp on paper.
    stamp: () => {
      tone(190, 0, 0.09, 0.6, { type: 'sine', to: 70 });
      knock(900, 0, 0.05, 0.6, { q: 0.9 });
      tone(880, 0.05, 0.08, 0.12);
    },
    lift: () => tone(700, 0, 0.09, 0.2, { type: 'sine', to: 380 }),
    // "Uh-uh."
    nope: () => [0, 0.13].forEach((t) => tone(190, t, 0.1, 0.2, { type: 'square', to: 150 })),
    // A sad trombone: "waah, waah, waaah".
    bogey: () => [[311, 0, 0.26], [294, 0.3, 0.26], [277, 0.6, 0.26], [247, 0.9, 0.8]].forEach(([f, t, length]) => {
      tone(f, t, length, 0.16, { type: 'sawtooth', to: f * 0.94 });
      tone(f / 2, t, length, 0.2, { to: f * 0.47 });
    }),
    // Somebody won a prize.
    prize: () => {
      teenmaar(0, 0.2, 1, 0.4);
      tune([659, 784, 988], 0.12, 0.14, 0.2);
      claps(0.4, 10, 0.07, 0.25);
    },
    // You won a prize.
    mine: () => {
      teenmaar(0, 0.19, 2, 0.5);
      tune([523, 659, 784, 1047, 784, 1047, 1319], 0.12, 0.15, 0.25);
      claps(0.3, 18, 0.06, 0.35);
    },
    // House Full: a long teenmaar, whistles and the whole theatre clapping.
    house: () => {
      teenmaar(0, 0.19, 7, 0.5);
      tune([523, 523, 659, 784, 784, 659, 784, 1047, 1047, 988, 1047, 1319], 0.19, 0.2, 0.24);
      for (const t of [0.5, 1.5, 2.6]) {
        tone(1500, t, 0.18, 0.12, { type: 'sine', to: 2700 });
        tone(2700, t + 0.19, 0.3, 0.12, { type: 'sine', to: 1500 });
      }
      claps(0.4, 55, 0.065, 0.3);
    },
    // You need one number for House Full.
    heart: () => [0, 0.22, 0.85, 1.07].forEach((t, i) => tone(i % 2 ? 62 : 78, t, 0.16, 0.9, { type: 'sine', to: 44 })),
    // The bell before a show.
    start: () => {
      for (let i = 0; i < 16; i++) tone(i % 2 ? 1760 : 2093, i * 0.05, 0.1, 0.13, { type: 'square' });
      teenmaar(0.95, 0.19, 1, 0.45);
    },
    last: () => tune([880, 659, 880, 659], 0.16, 0.16, 0.22),
    join: () => tune([523, 784], 0.09, 0.12, 0.22),
    emoji: () => tone(600, 0, 0.12, 0.25, { type: 'sine', to: 1100 }),
  };
  const buzz = {
    stamp: 25, nope: [30, 40, 30], bogey: [150, 80, 150, 80, 300], mine: [60, 60, 60, 60, 160],
    heart: [60, 120, 60], house: [80, 60, 80, 60, 80, 60, 300],
  };

  // ---- The caller's voice. ----
  const recall = (key) => { try { return localStorage.getItem(key) ?? ''; } catch { return ''; } };
  const remember = (key, value) => { try { localStorage.setItem(key, value); } catch { /* private mode */ } };
  const speech = window.speechSynthesis;
  let callerMuted = recall('housefull-caller-muted') === '1';
  const voiceFor = (...languages) => {
    const voices = speech.getVoices();
    for (const l of languages) {
      const voice = voices.find((v) => v.lang.replace('_', '-').toLowerCase().startsWith(l));
      if (voice) return voice;
    }
    return null;
  };
  let speaking = []; // Chrome can forget a voice that nothing refers to.
  const speak = (text, voice, rate) => {
    const words = new SpeechSynthesisUtterance(text);
    if (voice) { words.voice = voice; words.lang = voice.lang; } else words.lang = 'en-IN';
    words.rate = rate;
    speaking.push(words);
    speech.speak(words);
  };
  const call = (number, line, telugu) => {
    if (!speech || callerMuted || document.hidden) return;
    speech.cancel();
    speaking = [];
    const english = voiceFor('en-in', 'en-gb', 'en');
    const digits = String(number).split('').join(' ');
    speak(number > 9 ? `${digits}, ${number}!` : `Number ${number}!`, english, 1.1);
    const local = voiceFor('te');
    if (local) speak(telugu, local, 1.1);
    else speak(line, voiceFor('en-in', 'hi', 'en'), 1);
  };
  if (speech) {
    speech.getVoices(); // Starts loading them.
    // iPhones let a page speak only after it has spoken once during a tap.
    const unlock = () => {
      const quiet = new SpeechSynthesisUtterance(' ');
      quiet.volume = 0;
      speech.speak(quiet);
      window.removeEventListener('click', unlock, true);
    };
    window.addEventListener('click', unlock, true);
  }

  // ---- Keeping the screen on. The browser drops this whenever the page hides. ----
  let awake = false;
  let lock = null;
  const holdScreen = async () => {
    if (!awake || document.hidden || !navigator.wakeLock) return;
    try {
      const next = await navigator.wakeLock.request('screen');
      await lock?.release();
      lock = next;
      if (!awake) await lock.release();
    } catch { /* low battery, or not allowed */ }
  };
  document.addEventListener('visibilitychange', holdScreen);

  const ua = navigator.userAgent;
  const isIos = /iPhone|iPad|iPod/.test(ua) ||
    (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1);
  const isInAppBrowser = /FBAN|FBAV|Instagram|; wv\)/.test(ua);
  window.housefull = {
    isInstalled: () => navigator.standalone === true ||
      window.matchMedia('(display-mode: standalone)').matches,
    canInstall: () => installPrompt !== null,
    isIos: () => isIos,
    isIosSafari: () => isIos && !isInAppBrowser && /Safari\//.test(ua) &&
      !/CriOS|FxiOS|EdgiOS|OPiOS|OPT\/|GSA\/|DuckDuckGo|Brave/.test(ua),
    isInAppBrowser: () => isInAppBrowser,
    install: async () => {
      if (!installPrompt) return;
      const prompt = installPrompt;
      installPrompt = null;
      await prompt.prompt();
    },
    share: async (text, url) => {
      if (!navigator.share) return false;
      try {
        await navigator.share({ text, url });
      } catch (e) {
        // Closing the share menu is not a failure.
        return e.name === 'AbortError';
      }
      return true;
    },
    // Delays use the sound card's own clock, so a covered window keeps time.
    playSound: (name, delay = 0) => {
      if (muted) return;
      if (buzz[name] && navigator.vibrate) setTimeout(() => navigator.vibrate(buzz[name]), delay);
      if (!audio) return;
      const asked = performance.now();
      const make = () => {
        const wait = delay - (performance.now() - asked);
        if (wait < -300) return; // Too late to make sense.
        later = Math.max(0, wait) / 1000;
        sounds[name]?.();
        later = 0;
      };
      if (audio.state === 'running') make();
      else audio.resume().then(make).catch(() => {});
    },
    isMuted: () => muted,
    setMuted: (value) => {
      muted = value;
      if (volume) volume.gain.value = value ? 0 : 1;
      try { localStorage.setItem('housefull-muted', value ? '1' : '0'); } catch { /* private mode */ }
    },
    call,
    hush: () => speech?.cancel(),
    isCallerMuted: () => callerMuted,
    setCallerMuted: (value) => {
      callerMuted = value;
      if (value) speech?.cancel();
      remember('housefull-caller-muted', value ? '1' : '0');
    },
    keepAwake: (value) => {
      awake = value;
      if (value) holdScreen(); else lock?.release().catch(() => {});
    },
    remember,
    recall,
    onKeyboard: (changed) => { keyboardChanged = changed; },
    setPath: (path) => history.replaceState(history.state, '', path),
  };
})();
