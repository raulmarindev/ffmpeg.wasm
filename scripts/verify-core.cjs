#!/usr/bin/env node
// Load a built single-thread core in Node and check it has the components
// PrivAudio relies on. Prints the FFmpeg version and fails if anything is missing.
//
// usage: node scripts/verify-core.cjs [packages/core/dist/umd]
const fs = require('fs');
const path = require('path');

const dir = path.resolve(process.argv[2] || 'packages/core/dist/umd');

const REQUIRED = {
  demuxers: [
    'aac', 'ac3', 'aiff', 'amr', 'amrnb', 'amrwb', 'ape', 'asf', 'avi', 'caf', 'dts', 'eac3',
    'flac', 'flv', 'matroska,webm', 'mov,mp4,m4a,3gp,3g2,mj2', 'mp3', 'mpeg', 'mpegts', 'ogg',
    'w64', 'wav', 'wv',
  ],
  decoders: [
    'aac', 'ac3', 'adpcm_ima_qt', 'adpcm_ima_wav', 'adpcm_ms', 'adpcm_swf', 'alac', 'amrnb',
    'amrwb', 'flac', 'g726', 'gsm', 'gsm_ms', 'mp2', 'mp3', 'nellymoser', 'opus', 'pcm_bluray',
    'pcm_dvd', 'pcm_s16le', 'vorbis', 'wmav1', 'wmav2',
  ],
  encoders: ['aac', 'libmp3lame', 'libvorbis', 'pcm_s16le'],
};

(async () => {
  globalThis.self = globalThis;
  globalThis.location = { href: `file://${dir}/` };
  const createCore = require(path.join(dir, 'ffmpeg-core.js'));
  const core = await createCore({ wasmBinary: fs.readFileSync(path.join(dir, 'ffmpeg-core.wasm')) });
  const lines = [];
  core.setLogger(({ message }) => lines.push(message));

  const list = (flag) => {
    lines.length = 0;
    core.exec('-hide_banner', `-${flag}`);
    // Rows look like " D  name  description" (demuxers) or " A....D name  description" (codecs)
    return new Set(lines.map((l) => l.trim().split(/\s+/)[1]).filter(Boolean));
  };

  lines.length = 0;
  core.exec('-version');
  console.log(lines[0]);

  let missing = 0;
  for (const [kind, names] of Object.entries(REQUIRED)) {
    const have = list(kind);
    const absent = names.filter((n) => !have.has(n));
    missing += absent.length;
    console.log(`${kind}: ${names.length - absent.length}/${names.length}${absent.length ? `  MISSING: ${absent.join(' ')}` : ''}`);
  }
  process.exit(missing ? 1 : 0);
})();
