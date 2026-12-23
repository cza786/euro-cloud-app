#!/usr/bin/env bash
set -euo pipefail

# Ensure unzip is available for Flutter's Dart SDK bootstrap on minimal Linux containers.
if ! command -v unzip >/dev/null 2>&1; then
  mkdir -p /tmp/bin
  cat <<'EOF' > /tmp/bin/unzip
#!/usr/bin/env python3
import os
import sys
import zipfile

args = sys.argv[1:]
dest = "."
zpath = None
i = 0
while i < len(args):
    if args[i] == "-d" and i + 1 < len(args):
        dest = args[i + 1]
        i += 2
    elif args[i].startswith("-"):
        i += 1
    else:
        zpath = args[i]
        i += 1

if not zpath:
    sys.exit(1)

with zipfile.ZipFile(zpath, "r") as zf:
    for info in zf.infolist():
        out = zf.extract(info, dest)
        perm = info.external_attr >> 16
        if perm:
            os.chmod(out, perm)
EOF
  chmod +x /tmp/bin/unzip
  export PATH="/tmp/bin:$PATH"
fi

FLUTTER_DIR="/tmp/flutter"
if [ ! -d "$FLUTTER_DIR" ]; then
  echo "Cloning Flutter stable SDK..."
  git clone --depth 1 -b stable https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi

git config --global --add safe.directory "$FLUTTER_DIR" || true
export PATH="$FLUTTER_DIR/bin:$PATH"

flutter --version
flutter config --enable-web --no-analytics
flutter pub get
flutter build web --release --no-wasm-dry-run
