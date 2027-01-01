#!/usr/bin/env bash
# Assembles the release packages of the Third-Person Vehicle Camera Tool from src/
# into build/<release>/, keeping the exact folder structure of src/.
# Optionally packs each release into a dated 7z archive.
# Usage: $0 <release> [<release> ...] [--archive]

set -euo pipefail

# ── Colors ────────────────────────────────────────────────────────────────────

nc='\033[0m'
red='\033[0;31m'
green='\033[0;32m'
yellow='\033[1;33m'
white='\033[1;37m'
ol='\033[53m'
ul='\033[4m'

# ── Paths ─────────────────────────────────────────────────────────────────────

root="$(dirname "$(realpath "$0")")"
src="$root/src"
build="$root/build"
mod_name="ThirdPersonVehicleCameraTool"
mod_rel="bin/x64/plugins/cyber_engine_tweaks/mods/$mod_name"
archive_name="TPVCT"
stamp="$(date +%Y-%m-%d_%H-%M)"

releases_all=(source-code-release main-release main-no-presets custom-presets addon-crowd-lookup)

# Files the game writes into the mod folder at runtime.
runtime_excludes=(--exclude='db.sqlite3' --exclude='*.log' --exclude='*.json' --exclude='*.bak')

# ── Args ──────────────────────────────────────────────────────────────────────

archive=0
releases=()

print_help() {
    echo -e "
${ul}${white}Description${nc}
  Assembles the release packages of the Third-Person Vehicle Camera Tool.
  Every release is copied from src/ into build/<release>/ with the exact
  folder structure of src/ (bin/x64/plugins/cyber_engine_tweaks/mods/...).

${ul}${white}Usage${nc}
  $(basename "$0") <release> [<release> ...] [--archive]

${ul}${white}Releases${nc}
  ${green}0${nc}, ${green}source-code-release${nc}
              Everything in src/.

  ${green}1${nc}, ${green}main-release${nc}
              Everything except api.lua, addons/ and the .lua files in presets/.
              The presets/ folder structure and its other files are kept.

  ${green}2${nc}, ${green}main-no-presets${nc}
              Like main-release, but without the .lua files in presets-vanilla/ as well.

  ${green}3${nc}, ${green}custom-presets${nc}
              Only the presets/ folder with its full content.

  ${green}4${nc}, ${green}addon-crowd-lookup${nc}
              Only addons/ with __DO_NOT_TOUCH_THIS_FILES__ and crowd_lookup.lua.

  ${green}all${nc}         All releases above.

${ul}${white}Options${nc}
  ${green}--archive, -a${nc}
              Pack each release into build/${archive_name}_<release>_<YYYY-MM-DD_HH-MM>.7z
              and remove all release folders afterwards (including ones left
              over from earlier runs), so that only the archives remain in build/.

  ${green}--help, -h${nc}
              Show this help text and exit.

${ul}${white}Details${nc}
  - An existing build/<release>/ folder is replaced on every run.
  - Runtime files (db.sqlite3, *.log, *.json, *.bak) are never copied.
  - init.lua and text.lua (main-release, main-no-presets) and crowd_lookup.lua
    (addon-crowd-lookup) are minified with luamin from the VS Code extension
    'informagico.vscode-lua-minify', run via node or VS Code's Electron.
  - The global alias assignment at the top of init.lua is renamed as well
    but stays global, because CET rejects files with too many locals.
  - An existing archive with the same name is replaced.

${ul}${white}Examples${nc}
  $(basename "$0") all
  $(basename "$0") main-release custom-presets
  $(basename "$0") 1 2 --archive
  $(basename "$0") all -a
"
}

add_release() {
    local r="$1"
    for i in "${releases[@]}"; do
        [[ "$i" == "$r" ]] && return
    done
    releases+=("$r")
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        0|source-code-release) add_release source-code-release ;;
        1|main-release)        add_release main-release ;;
        2|main-no-presets)     add_release main-no-presets ;;
        3|custom-presets)      add_release custom-presets ;;
        4|addon-crowd-lookup)  add_release addon-crowd-lookup ;;
        all)                   for r in "${releases_all[@]}"; do add_release "$r"; done ;;
        --archive|-a)          archive=1 ;;
        --help|-h)             print_help; exit 0 ;;
        -*)                    echo -e "${red}[ERROR]${nc} Unknown option: $1"; exit 1 ;;
        *)                     echo -e "${red}[ERROR]${nc} Unknown release: $1"; exit 1 ;;
    esac
    shift
done

if [[ "${#releases[@]}" -eq 0 ]]; then
    echo -e "${red}[ERROR]${nc} Usage: $(basename "$0") <0-4|release name|all> [...] [--archive]"
    exit 1
fi

if [[ ! -d "$src/$mod_rel" ]]; then
    echo -e "${red}[ERROR]${nc} Mod folder not found: $src/$mod_rel"
    exit 1
fi

echo -e "\n${ul}${white}Starting ${green}${ul}$(basename "$0") [${releases[*]}]${white}${ul}...${nc}\n"

# ── Dependency check ──────────────────────────────────────────────────────────

deps=(rsync)
[[ "$archive" -eq 1 ]] && deps+=(7z)
for cmd in "${deps[@]}"; do
    if [[ ! -x "$(command -v "$cmd")" ]]; then
        echo -e "${red}[ERROR]${nc} Executable not found: $cmd"
        exit 1
    fi
done

needs_minify=0
for r in "${releases[@]}"; do
    [[ "$r" == main-release || "$r" == main-no-presets || "$r" == addon-crowd-lookup ]] && needs_minify=1
done

if [[ "$needs_minify" -eq 1 ]]; then
    # luamin comes from the "Lua Minify" VS Code extension, newest installed version first.
    luamin_dirs=()
    for d in "$HOME"/.vscode{-oss,}/extensions/informagico.vscode-lua-minify-*/node_modules/luamin; do
        [[ -d "$d" ]] && luamin_dirs+=("$d")
    done
    luamin_dir="$(printf '%s\n' "${luamin_dirs[@]}" | sort -V | tail -n 1)"
    if [[ -z "$luamin_dir" ]]; then
        echo -e "${red}[ERROR]${nc} luamin not found (VS Code extension 'informagico.vscode-lua-minify' required)"
        exit 1
    fi

    js_runtime=()
    if [[ -x "$(command -v node)" ]]; then
        js_runtime=(node)
    else
        electron="$(compgen -c electron | sort -V | tail -n 1 || true)"
        if [[ -z "$electron" ]]; then
            echo -e "${red}[ERROR]${nc} No JavaScript runtime found (node or electron required for luamin)"
            exit 1
        fi
        js_runtime=(env ELECTRON_RUN_AS_NODE=1 "$electron")
    fi

    tmp_dir="$(mktemp -d)"
    trap 'rm -rf "$tmp_dir"' EXIT

    cat > "$tmp_dir/luamin.js" <<'EOF'
const fs = require('fs');
const luamin = require(process.argv[2]);
process.stdout.write(luamin.minify(fs.readFileSync(process.argv[3]).toString('utf8')));
EOF
fi

# ── Helpers ───────────────────────────────────────────────────────────────────

# Extra arguments are passed to rsync as filters.
x_copy() {
    local release="$1" sub="$2"
    shift 2
    rsync -a --mkpath "${runtime_excludes[@]}" "$@" \
          "$src/$mod_rel/$sub" "$build/$release/$mod_rel/$sub"
}

# --global-aliases lets luamin rename the alias assignment of init.lua but keeps it global,
# because CET refuses to load the file with that many locals.
x_minify() {
    local file="$1" aliases="${2:-}"
    local input="$tmp_dir/input.lua" output="$tmp_dir/output.lua"

    if [[ "$aliases" == "--global-aliases" ]]; then
        if ! awk '!done && /^[A-Za-z_][A-Za-z0-9_]*[ \t]*,/ { print "local " $0; done = 1; next }
                  { print }
                  END { exit !done }' "$file" > "$input"; then
            echo -e "${red}[ERROR]${nc} Global alias assignment not found: $file"
            return 1
        fi
    else
        cp "$file" "$input"
    fi

    if ! "${js_runtime[@]}" "$tmp_dir/luamin.js" "$luamin_dir" "$input" > "$output"; then
        echo -e "${red}[ERROR]${nc} luamin failed: $file"
        return 1
    fi

    if [[ "$aliases" == "--global-aliases" ]]; then
        if [[ "$(head -c 6 "$output")" != "local " ]]; then
            echo -e "${red}[ERROR]${nc} Unexpected luamin output for global aliases: $file"
            return 1
        fi
        tail -c +7 "$output" > "$file"
    else
        cp "$output" "$file"
    fi
}

# ── Releases ──────────────────────────────────────────────────────────────────

build_source_code_release() {
    rsync -a --mkpath "${runtime_excludes[@]}" "$src/" "$build/$1/"
}

minify_main() {
    x_minify "$build/$1/$mod_rel/init.lua" --global-aliases
    x_minify "$build/$1/$mod_rel/text.lua"
}

build_main_release() {
    x_copy "$1" "" \
           --exclude='/api.lua' \
           --exclude='/addons/' \
           --exclude='/presets/**.lua'
    minify_main "$1"
}

build_main_no_presets() {
    x_copy "$1" "" \
           --exclude='/api.lua' \
           --exclude='/addons/' \
           --exclude='/presets/**.lua' \
           --exclude='/presets-vanilla/**.lua'
    minify_main "$1"
}

build_custom_presets() {
    x_copy "$1" "presets/"
}

build_addon_crowd_lookup() {
    x_copy "$1" "addons/" \
           --include='__DO_NOT_TOUCH_THIS_FILES__' \
           --include='crowd_lookup.lua' \
           --exclude='*'
    x_minify "$build/$1/$mod_rel/addons/crowd_lookup.lua"
}

# ── Archive ───────────────────────────────────────────────────────────────────

archive_release() {
    local release="$1"
    local out="$build/${archive_name}_${release}_${stamp}.7z"

    rm -f "$out"
    if ! ( cd "$build/$release" && 7z a -t7z -mx=9 "$out" bin > /dev/null ); then
        echo -e "${red}[ERROR]${nc} Archiving failed, folder was kept: build/$release/"
        rm -f "$out"
        return 1
    fi

    rm -rf "${build:?}/$release"
    echo -e "  -> build/$(basename "$out")"
}

# ── Build ─────────────────────────────────────────────────────────────────────

mkdir -p "$build"
failed=0

for release in "${releases[@]}"; do
    echo -e "${white}[BUILD]${nc} $release"

    rm -rf "${build:?}/$release"
    "build_${release//-/_}" "$release"
    echo -e "  -> build/$release/"

    if [[ "$archive" -eq 1 ]]; then
        archive_release "$release" || failed=1
    fi
done

if [[ "$archive" -eq 1 && "$failed" -eq 0 ]]; then
    for r in "${releases_all[@]}"; do
        rm -rf "${build:?}/$r"
    done
fi

if [[ "$failed" -eq 1 ]]; then
    echo -e "\n${yellow}[WARN]${nc} At least one archive could not be created.\n"
    exit 1
fi

echo -e "\n${green}${ol}$(basename "$0")${white}${ol} done!${nc}\n"
