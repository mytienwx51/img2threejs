#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(pwd)"

# Keep ~/.local/bin on PATH for both interactive and non-interactive shells.
touch "$HOME/.bashrc"
sed -i '/case \$- in/,/esac/d' "$HOME/.bashrc" 2>/dev/null || true
grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.bashrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
export PATH="$HOME/.local/bin:$PATH"

# Install Node devDependencies (three, playwright-core).
npm install --no-audit --no-fund

# Link the base img2threejs skill and CLI launcher.
mkdir -p "$HOME/.agents/skills" "$HOME/.gemini/config/skills" "$HOME/.local/bin"
ln -sfn "$REPO_ROOT" "$HOME/.agents/skills/img2threejs"
ln -sfn "$REPO_ROOT" "$HOME/.gemini/config/skills/img2threejs"
ln -sfn "$REPO_ROOT/bin/img2threejs.mjs" "$HOME/.local/bin/img2threejs"

# Bootstrap the img2 harness if not yet installed.
if [ ! -f "$HOME/.img2/harness/bin/img2.mjs" ]; then
  npx --yes @img2threejs/img2@latest install --yes --no-core
fi
ln -sfn "$HOME/.img2/harness/bin/img2.mjs" "$HOME/.local/bin/img2"

# Install and verify the four default domain plugins and runtimes (character, cs2, interior, pixi2d).
# Skip the optional CUDA-dependent vision-* deps so CPU-only environments pass offline probes.
"$HOME/.local/bin/img2" setup --minimal --yes \
  --skip vision-mediapipe \
  --skip vision-numpy \
  --skip vision-pillow \
  --skip vision-torch \
  --skip vision-torchvision \
  --skip vision-transformers \
  --skip vision-transitive \
  --skip vision-model-sam2-weights \
  --skip vision-model-sam2-config \
  --skip vision-model-depth-anything-weights \
  --skip vision-model-depth-anything-config \
  --skip vision-model-mediapipe-face \
  --skip vision-model-mediapipe-pose

# Link installed domain plugin skills so agent hosts discover them.
for p in character cs2 interior pixi2d; do
  if [ -f "$HOME/.img2/plugins/$p/SKILL.md" ]; then
    ln -sfn "$HOME/.img2/plugins/$p" "$HOME/.agents/skills/img2-$p"
    ln -sfn "$HOME/.img2/plugins/$p" "$HOME/.gemini/config/skills/img2-$p"
  fi
done
