#!/bin/sh
# The two speech models (30 MB each, Apache-2.0, by Udgam Labs). Too big for git, so they are fetched and checked here.
set -eu
cd "$(dirname "$0")/../www/ear"
get() {
  if [ -f "$1" ] && echo "$3  $1" | sha256sum -c - >/dev/null 2>&1; then echo "$1 is here"; return; fi
  curl -fL --retry 3 -o "$1" "$2"
  echo "$3  $1" | sha256sum -c -
}
get te.cact https://huggingface.co/udgamlabs/shruti-telugu/resolve/main/shruti-telugu.cact 197166720f32163bc2102ebf9dc0374d51ec9928175649071da92d943cca0d9e
get hi.cact https://huggingface.co/udgamlabs/Shruti/resolve/main/shruti.cact b189e954aaed4a9fd41acbad3ac05e486381e96325b22a4c695b9ea5153d7065
