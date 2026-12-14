#!/usr/bin/env bash
# Records docs/images/demo.en.gif with VHS.
#
# Needs vhs, ttyd, ffmpeg, a logged-in claude, and the fonts
# "Noto Sans Mono CJK SC" and "Noto Color Emoji".
#
# The demo project lives in ~/demo. The script creates it on the first run
# and leaves a marker in its .git folder; it stops if ~/demo exists without
# that marker, because the recording resets the folder with git checkout.
# After the first run creates it, start claude once in ~/demo and trust the
# folder; the trust prompt would stop the recording.
#
# The installed plugin is turned off for the session and a copy of this
# checkout is loaded instead. The copy keeps its state and history in a
# temporary folder, so ~/.claude/chinese-proofread is not touched.
set -euo pipefail

repo=$(cd "$(dirname "$0")/../.." && pwd)
demo=~/demo
marker="$demo/.git/chinese-proofread-demo"
if [ -e "$demo" ] && [ ! -f "$marker" ]; then
  echo "$demo exists but was not made by this script; move it away first." >&2
  exit 1
fi
# The recording shows the default settings. Plugin settings in the shell are
# dropped here; those in the env of the user settings reach the hooks through
# claude itself, so the script stops instead.
for v in $(compgen -e | grep '^CHINESE_PROOFREAD_' || true); do
  unset "$v"
done
python3 - "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json" <<'PY'
import json, pathlib, sys
path = pathlib.Path(sys.argv[1])
env = json.loads(path.read_text(encoding="utf-8")).get("env", {}) if path.exists() else {}
found = sorted(k for k in env if k.startswith("CHINESE_PROOFREAD_"))
if found:
    sys.exit(f"Remove {', '.join(found)} from the env of {path} first.")
PY

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Copy of the plugin with its state paths moved into $work.
cp -r "$repo/plugins/chinese-proofread" "$work/plugin"
python3 - "$work" <<'PY'
import pathlib, sys
work = sys.argv[1]
p = pathlib.Path(work, "plugin/hooks/jobs.py")
src = p.read_text(encoding="utf-8")
old = 'os.path.expanduser("~/.claude/chinese-proofread/'
assert src.count(old) == 3, "jobs.py paths changed; update record.sh"
p.write_text(src.replace(old, f'os.path.join("{work}/state", "'), encoding="utf-8")
PY

# A small project with one slow function. Claude is asked to keep its final
# reply short so the end of the recording fits on screen.
if [ ! -e "$demo" ]; then
  mkdir -p "$demo"
  cat > "$demo/primes.py" <<'PY'
def count_primes(limit):
    count = 0
    for n in range(2, limit):
        is_prime = True
        for d in range(2, n):
            if n % d == 0:
                is_prime = False
        if is_prime:
            count += 1
    return count


if __name__ == "__main__":
    print(count_primes(20000))
PY
  echo "Keep your final reply to two short lines." > "$demo/CLAUDE.md"
  echo "__pycache__/" > "$demo/.gitignore"
  git -C "$demo" init -q
  git -C "$demo" add -A
  git -C "$demo" -c user.name=demo -c user.email=demo@example.invalid commit -qm init
  touch "$marker"
fi

cd "$work"
DEMO_DIR="$demo" DEMO_PLUGIN="$work/plugin" \
  DEMO_SETTINGS="$repo/docs/demo/settings.json" \
  vhs "$repo/docs/demo/demo.tape"
cp demo.gif "$repo/docs/images/demo.en.gif"
git -C "$demo" checkout -q -- .
echo "Wrote docs/images/demo.en.gif"
