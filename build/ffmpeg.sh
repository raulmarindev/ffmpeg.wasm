#!/bin/bash

set -euo pipefail

CONF_FLAGS=(
  --target-os=none              # disable target specific configs
  --arch=x86_32                 # use x86_32 arch
  --enable-cross-compile        # use cross compile configs
  --disable-asm                 # disable asm
  --disable-stripping           # disable stripping as it won't work
  --disable-programs            # disable ffmpeg, ffprobe and ffplay build
  --disable-doc                 # disable doc build
  --disable-debug               # disable debug mode
  --disable-runtime-cpudetect   # disable cpu detection
  --disable-autodetect          # disable env auto detect

  # assign toolchains and extra flags
  --nm=emnm
  --ar=emar
  --ranlib=emranlib
  --cc=emcc
  --cxx=em++
  --objcc=emcc
  --dep-cc=emcc
  --extra-cflags="$CFLAGS"
  --extra-cxxflags="$CXXFLAGS"

  # disable thread when FFMPEG_ST is NOT defined
  ${FFMPEG_ST:+ --disable-pthreads --disable-w32threads --disable-os2threads}

  # Audio only: disable everything, then enable what PrivAudio needs
  --disable-everything

  # Core protocols (required for I/O)
  --enable-protocol=file
  --enable-protocol=pipe
  --enable-protocol=data

  # Essential libraries
  --enable-swresample              # resampling, needed for -ar and -ac

  # External audio codec libraries (passed from Dockerfile)
  --enable-libmp3lame              # MP3 encoding
  --enable-libopus                 # Opus codec
  --enable-libvorbis               # Vorbis codec

  # Audio decoders - Built-in lossless formats
  --enable-decoder=flac
  --enable-decoder=alac
  --enable-decoder=ape
  --enable-decoder=tak
  --enable-decoder=tta
  --enable-decoder=wavpack
  --enable-decoder=wmalossless

  # Audio decoders - MP3 variants
  --enable-decoder=mp3
  --enable-decoder=mp3float
  --enable-decoder=mp3on4
  --enable-decoder=mp3adu

  # Audio decoders - AAC variants
  --enable-decoder=aac
  --enable-decoder=aac_latm
  --enable-decoder=aac_fixed

  # Audio decoders - External libraries
  --enable-decoder=libopus
  --enable-decoder=libvorbis

  # Audio decoders - Windows Media Audio
  --enable-decoder=wmav1
  --enable-decoder=wmav2
  --enable-decoder=wmapro
  --enable-decoder=wmavoice

  # Audio decoders - Other formats
  --enable-decoder=ac3
  --enable-decoder=eac3
  --enable-decoder=dca
  --enable-decoder=truehd
  --enable-decoder=mlp
  --enable-decoder=opus
  --enable-decoder=vorbis

  # Audio decoders - PCM formats
  --enable-decoder=pcm_s16le
  --enable-decoder=pcm_s24le
  --enable-decoder=pcm_s32le
  --enable-decoder=pcm_f32le
  --enable-decoder=pcm_f64le
  --enable-decoder=pcm_u8
  --enable-decoder=pcm_s16be
  --enable-decoder=pcm_s24be
  --enable-decoder=pcm_s32be
  --enable-decoder=pcm_f32be
  --enable-decoder=pcm_f64be
  --enable-decoder=pcm_mulaw
  --enable-decoder=pcm_alaw

  # Audio decoders - formats found inside video files, phones and old web media
  # (all on Fedora's legal-reviewed ffmpeg-free list)
  --enable-decoder=mp2               # MPEG-1/2 Layer II: DVD, DVB, .mpg
  --enable-decoder=pcm_dvd           # DVD-Video LPCM (.vob)
  --enable-decoder=pcm_bluray        # Blu-ray/AVCHD LPCM (.m2ts)
  --enable-decoder=amrnb             # AMR voice memos (.amr, .3gp)
  --enable-decoder=amrwb             # AMR-WB (.awb)
  --enable-decoder=adpcm_ima_wav     # IMA ADPCM WAV (voice recorders)
  --enable-decoder=adpcm_ms          # Microsoft ADPCM WAV
  --enable-decoder=adpcm_ima_qt      # IMA4 in .caf/.mov
  --enable-decoder=adpcm_g726        # G.726 WAV
  --enable-decoder=adpcm_swf         # Flash ADPCM (.flv)
  --enable-decoder=gsm               # GSM 06.10
  --enable-decoder=gsm_ms            # GSM in WAV
  --enable-decoder=nellymoser        # Flash voice (.flv)

  # Audio encoders - Built-in formats
  --enable-encoder=flac
  --enable-encoder=aac
  --enable-encoder=alac
  --enable-encoder=wavpack
  --enable-encoder=tta

  # Audio encoders - External libraries
  --enable-encoder=libmp3lame
  --enable-encoder=libopus
  --enable-encoder=libvorbis

  # Audio encoders - PCM formats
  --enable-encoder=pcm_s16le
  --enable-encoder=pcm_s24le
  --enable-encoder=pcm_s32le
  --enable-encoder=pcm_f32le
  --enable-encoder=pcm_f64le
  --enable-encoder=pcm_u8
  --enable-encoder=pcm_s16be
  --enable-encoder=pcm_s24be
  --enable-encoder=pcm_s32be
  --enable-encoder=pcm_f32be
  --enable-encoder=pcm_f64be
  --enable-encoder=pcm_mulaw
  --enable-encoder=pcm_alaw

  # Muxers (output containers)
  --enable-muxer=wav
  --enable-muxer=mp3
  --enable-muxer=flac
  --enable-muxer=ogg
  --enable-muxer=opus
  --enable-muxer=oga
  --enable-muxer=ipod
  --enable-muxer=mp4
  --enable-muxer=caf
  --enable-muxer=aiff
  --enable-muxer=au
  --enable-muxer=tta
  --enable-muxer=tak
  --enable-muxer=wv
  --enable-muxer=ape
  --enable-muxer=matroska
  --enable-muxer=webm
  --enable-muxer=adts
  --enable-muxer=latm
  --enable-muxer=null

  # Demuxers (input containers)
  --enable-demuxer=wav
  --enable-demuxer=mp3
  --enable-demuxer=flac
  --enable-demuxer=ogg
  --enable-demuxer=opus
  --enable-demuxer=mov
  --enable-demuxer=m4v
  --enable-demuxer=caf
  --enable-demuxer=aiff
  --enable-demuxer=au
  --enable-demuxer=tta
  --enable-demuxer=tak
  --enable-demuxer=wv
  --enable-demuxer=ape
  --enable-demuxer=matroska
  --enable-demuxer=webm
  --enable-demuxer=aac
  --enable-demuxer=ac3
  --enable-demuxer=eac3
  --enable-demuxer=dts
  --enable-demuxer=truehd
  --enable-demuxer=mlp
  --enable-demuxer=asf
  --enable-demuxer=xwma

  # Demuxers - video containers and phone formats (audio track only is used)
  --enable-demuxer=mpegps            # .mpg .mpeg .vob
  --enable-demuxer=mpegts            # .ts .mts .m2ts
  --enable-demuxer=avi
  --enable-demuxer=flv
  --enable-demuxer=amr               # .amr with "#!AMR" header
  --enable-demuxer=amrnb             # raw AMR-NB
  --enable-demuxer=amrwb             # raw AMR-WB
  --enable-demuxer=w64               # Sony Wave64
  # Raw video probers: MPEG-PS has no codec field for video, so FFmpeg probes the
  # stream. Without these, MPEG/H.264 video gets mislabeled as MP3 audio.
  # They only identify the stream; no video is decoded.
  --enable-demuxer=mpegvideo
  --enable-demuxer=h264

  # Parsers (format parsing)
  --enable-parser=aac
  --enable-parser=aac_latm
  --enable-parser=ac3
  --enable-parser=flac
  --enable-parser=mpegaudio
  --enable-parser=opus
  --enable-parser=vorbis
  --enable-parser=tak
  --enable-parser=amr
  --enable-parser=dca
  --enable-parser=mlp
  --enable-parser=gsm

  # Bitstream filters
  --enable-bsf=aac_adtstoasc
  --enable-bsf=mp3_header_decompress
  --enable-bsf=opus_metadata
  --enable-bsf=vorbis_metadata
  --enable-bsf=pcm_rechunk
  --enable-bsf=null

  # Audio filters
  --enable-filter=aresample
  --enable-filter=aformat
  --enable-filter=anull
  --enable-filter=atrim
  --enable-filter=volume
  --enable-filter=apad
  --enable-filter=asetnsamples
  --enable-filter=asetpts
  --enable-filter=asetrate
  --enable-filter=asettb
)

# Patch configure to bypass pkg-config for vorbis (Emscripten compatibility)
# Replace require_pkg_config with check_lib for direct library detection
sed -i 's/enabled libvorbis.*require_pkg_config libvorbis vorbis.*/enabled libvorbis \&\& check_lib libvorbis vorbis\/codec.h vorbis_info_init -lvorbis -logg \&\&/' configure
sed -i 's/require_pkg_config libvorbisenc vorbisenc.*/check_lib libvorbisenc vorbis\/vorbisenc.h vorbis_encode_init -lvorbisenc -lvorbis -logg/' configure

emconfigure ./configure "${CONF_FLAGS[@]}" "$@"
emmake make -j
