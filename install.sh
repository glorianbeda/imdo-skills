#!/usr/bin/env bash
set -euo pipefail

REPO_URL="https://github.com/glorianbeda/imdo-skills.git"
SKILLS=("notes" "discuss" "improvements" "list-tasks" "do" "deployer" "release" "release-publish" "release-publish-mayor" "ui-ux-pro-max")

MODE="project"
TARGET_DIR="$(pwd)"
WITH_AGENTS_MD=false
FORCE=false

print_help() {
  cat <<EOF
Antigravity Workflow Skills Installer

Usage:
  ./install.sh [OPTIONS]

Options:
  --project [PATH]   Install skills into <PATH>/.agent/skills (default: current directory)
  --global           Install skills globally into ~/.agents/skills and ~/.gemini/antigravity-cli/skills
  --with-agents-md   Copy AGENTS.md workflow template to project root (if not exists)
  --force            Overwrite existing skill directories without prompting
  -h, --help         Show this help message

Examples:
  # Install into current project
  curl -fsSL https://raw.githubusercontent.com/glorianbeda/imdo-skills/main/install.sh | bash

  # Install globally
  curl -fsSL https://raw.githubusercontent.com/glorianbeda/imdo-skills/main/install.sh | bash -s -- --global

  # Install into specific project with AGENTS.md template
  ./install.sh --project /path/to/my-app --with-agents-md
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --global)
      MODE="global"
      shift
      ;;
    --project)
      MODE="project"
      if [[ $# -gt 1 && ! "$2" =~ ^-- ]]; then
        TARGET_DIR="$2"
        shift 2
      else
        shift
      fi
      ;;
    --with-agents-md)
      WITH_AGENTS_MD=true
      shift
      ;;
    --force)
      FORCE=true
      shift
      ;;
    -h|--help)
      print_help
      exit 0
      ;;
    *)
      echo "❌ Unknown option: $1"
      print_help
      exit 1
      ;;
  esac
done

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

TEMP_DIR=""
cleanup() {
  if [[ -n "$TEMP_DIR" && -d "$TEMP_DIR" ]]; then
    rm -rf "$TEMP_DIR"
  fi
}
trap cleanup EXIT

if [[ -n "$SCRIPT_DIR" && -d "$SCRIPT_DIR/skills" ]]; then
  SOURCE_ROOT="$SCRIPT_DIR"
else
  echo "📦 Mengunduh skills dari GitHub ($REPO_URL)..."
  if ! command -v git >/dev/null 2>&1; then
    echo "❌ Git tidak ditemukan. Silakan install git terlebih dahulu."
    exit 1
  fi
  TEMP_DIR="$(mktemp -d)"
  git clone --depth 1 --quiet "$REPO_URL" "$TEMP_DIR"
  SOURCE_ROOT="$TEMP_DIR"
fi

copy_skills() {
  local dest_base="$1"
  mkdir -p "$dest_base"
  for skill in "${SKILLS[@]}"; do
    local src="$SOURCE_ROOT/skills/$skill"
    local dst="$dest_base/$skill"
    if [[ -d "$dst" ]]; then
      if [[ "$FORCE" == true ]]; then
        rm -rf "$dst"
      else
        echo "  ↻ Memperbarui skill: $skill"
        rm -rf "$dst"
      fi
    else
      echo "  ✓ Menginstall skill: $skill"
    fi
    cp -r "$src" "$dst"
  done
}

echo ""
echo "🚀 Antigravity Workflow Skills Installer"
echo "========================================"

if [[ "$MODE" == "global" ]]; then
  echo "📍 Mode: Global Installation"
  copy_skills "$HOME/.agents/skills"
  if [[ -d "$HOME/.gemini/antigravity-cli" ]]; then
    copy_skills "$HOME/.gemini/antigravity-cli/skills"
  fi
  echo ""
  echo "✅ Skills berhasil diinstall secara global di:"
  echo "   - $HOME/.agents/skills"
else
  TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"
  DEST_SKILLS="$TARGET_DIR/.agent/skills"
  echo "📍 Mode: Project Installation ($DEST_SKILLS)"
  copy_skills "$DEST_SKILLS"

  if [[ "$WITH_AGENTS_MD" == true ]]; then
    if [[ ! -f "$TARGET_DIR/AGENTS.md" ]]; then
      cp "$SOURCE_ROOT/templates/AGENTS.md" "$TARGET_DIR/AGENTS.md"
      echo "  ✓ Membuat $TARGET_DIR/AGENTS.md"
    else
      echo "  ⚠️  $TARGET_DIR/AGENTS.md sudah ada (dilewati agar tidak menimpa aturan Anda)."
    fi
  fi

  echo ""
  echo "✅ Semua skills berhasil diinstall di: $DEST_SKILLS"
fi

echo ""
echo "🎯 Skills yang terpasang:"
for skill in "${SKILLS[@]}"; do
  echo "   - $skill"
done
echo ""
echo "💡 Cara pakai di Antigravity / AI Agent:"
echo "   1. /notes add <catatan>  -> Simpan catatan mentah ke .imdo/notes.json"
echo "   2. /discuss <Nxx|topik>  -> Analisis + opsi jawaban A/B/C yang bisa dipilih"
echo "   3. /improvements <Dxx>   -> Buat PRD, Master Tracker, dan Sub-Tasks (A/B/C)"
echo "   4. /list-tasks           -> Lihat notes, opsi pending, worker, & daftar task"
echo "   5. /do                   -> Eksekusi task paralel (Frontend + Backend)"
echo "   6. /deployer             -> Agen Deployer (pre-flight & pilih mode rilis)"
echo "   7. /release              -> Bersihkan docs/improvements/ & update CHANGELOG.md"
echo "   8. /release-publish      -> Publish versi minor baru (v2.x -> v2.(x+1))"
echo "   9. /release-publish-mayor-> Publish versi major/parent baru (v2.x -> v3.0)"
echo "  10. ui-ux-pro-max         -> Referensi UI/UX design system & anti-AI-slop"
echo ""
