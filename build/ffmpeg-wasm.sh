#!/bin/bash
# `-o <OUTPUT_FILE_NAME>` must be provided when using this build script.
# ex:
#     bash ffmpeg-wasm.sh -o ffmpeg.js

set -euo pipefail

EXPORT_NAME="createFFmpegCore"

CONF_FLAGS=(
  -I. 
  -I./src/fftools 
  -I$INSTALL_DIR/include 
  -L$INSTALL_DIR/lib 
  -Llibavcodec 
  -Llibavdevice 
  -Llibavfilter 
  -Llibavformat 
  -Llibavutil 
  -Llibswresample 
  -Llibswscale 
  -lavcodec 
  -lavdevice 
  -lavfilter 
  -lavformat 
  -lavutil 
  -lswresample 
  -lswscale 
  -Wno-deprecated-declarations 
  $LDFLAGS 
  -sENVIRONMENT=worker
  -sWASM_BIGINT                            # enable big int support
  -sUSE_SDL=2                              # use emscripten SDL2 lib port
  -sUSE_ZLIB=1                             # use Emscripten's built-in zlib
  -sSTACK_SIZE=5MB                         # increase stack size to support libopus
  -sMODULARIZE                             # modularized to use as a library
  # Memory
  ${FFMPEG_MT:+ -sINITIAL_MEMORY=128MB}         # upstream: 1024MB
  ${FFMPEG_MT:+ -sMAXIMUM_MEMORY=2GB}           # cap
  ${FFMPEG_MT:+ -sALLOW_MEMORY_GROWTH=1}        # grow for large files
  ${FFMPEG_MT:+ -sPTHREAD_POOL_SIZE=4}          # worker threads
  ${FFMPEG_MT:+ -sPTHREAD_POOL_DELAY_LOAD=1}    # start workers on first use
  ${FFMPEG_ST:+ -sINITIAL_MEMORY=32MB}          # same as upstream
  ${FFMPEG_ST:+ -sMAXIMUM_MEMORY=512MB}         # cap
  ${FFMPEG_ST:+ -sALLOW_MEMORY_GROWTH=1}        # grow for large files
  ${FFMPEG_ST:+ -sSTACK_SIZE=2MB}               # libopus needs a larger stack
  -sEXPORT_NAME="$EXPORT_NAME"             # required in browser env, so that user can access this module from window object
  -sEXPORTED_FUNCTIONS=$(node src/bind/ffmpeg/export.js) # exported functions
  -sEXPORTED_RUNTIME_METHODS=$(node src/bind/ffmpeg/export-runtime.js) # exported built-in functions
  -lworkerfs.js
  # Smaller output. Not used: --closure 1 (incompatible with this build) and
  # -sASSERTIONS=0 (may break error handling).
  -sAGGRESSIVE_VARIABLE_ELIMINATION=1      # more dead code removed
  -sSTACK_OVERFLOW_CHECK=0                 # no stack checks
  -sSUPPORT_BIG_ENDIAN=0                   # little-endian only
  -sAUTO_NATIVE_LIBRARIES=0                # link only the libraries listed
  -sDYNAMIC_EXECUTION=0                    # no eval(), CSP-friendly
  -sTEXTDECODER=2                          # always use TextDecoder
  --pre-js src/bind/ffmpeg/bind.js        # extra bindings, contains most of the ffmpeg.wasm javascript code
  # ffmpeg source code
  src/fftools/cmdutils.c 
  src/fftools/ffmpeg.c 
  src/fftools/ffmpeg_filter.c 
  src/fftools/ffmpeg_hw.c 
  src/fftools/ffmpeg_mux.c 
  src/fftools/ffmpeg_opt.c 
  src/fftools/opt_common.c 
  src/fftools/ffprobe.c 
)

emcc "${CONF_FLAGS[@]}" $@
