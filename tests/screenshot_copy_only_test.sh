#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

# Allow only the commands needed by this script; desktop-facing commands are fakes.
tools="$scratch/bin"
mkdir -p "$tools"
for tool in awk bash cat cp id jq magick mkdir mktemp rm; do
    ln -s "$(command -v "$tool")" "$tools/$tool"
done
cat > "$tools/fake" <<'EOF'
#!/usr/bin/env bash
case ${0##*/} in
    date) printf '2026-01-01-000000\n' ;;
    wl-copy)
        printf '%s\n' "$@" >> "$CASE_DIR/clipboard.args"
        if [[ "$CLIPBOARD_FAIL" == 1 ]]; then exit 7; fi
        cat > "$CASE_DIR/clipboard.png"
        ;;
    serpantinum-core)
        case $1 in
            notify) printf '%s\n' "$@" >> "$CASE_DIR/notify" ;;
            monitors) printf '[]\n' ;;
            *) printf 'Unexpected core command: %s\n' "$*" >&2; exit 92 ;;
        esac
        ;;
    grim)
        printf 'Unexpected live capture\n' >&2
        exit 91
        ;;
    *) printf 'Unexpected desktop command: %s\n' "$0" >&2; exit 92 ;;
esac
EOF
chmod +x "$tools/fake"
for fake in date wl-copy serpantinum-core grim quickshell; do
    ln -s fake "$tools/$fake"
done

fail() { printf 'FAIL [%s]: %s\n' "$name" "$*" >&2; exit 1; }

setup() {
    name=$1
    case_dir="$scratch/$name"
    mkdir -p "$case_dir/home" "$case_dir/config/serpantinum" "$case_dir/run" "$case_dir/tmp"
    jq -n --arg dir "$case_dir/pictures" --arg lang "${2:-en}" \
        '{screenshotDir: $dir, general: {language: $lang}}' > "$case_dir/config/serpantinum/settings.json"
    mkdir -p "$case_dir/run/serpantinum/screenshot"
    source_png="$case_dir/run/serpantinum/screenshot/source.png"
}

run_capture() {
    status=0
    env -i PATH="$tools" HOME="$case_dir/home" LC_ALL=C TMPDIR="$case_dir/tmp" \
        XDG_CONFIG_HOME="$case_dir/config" XDG_RUNTIME_DIR="$case_dir/run" \
        CASE_DIR="$case_dir" CLIPBOARD_FAIL="$2" ${1:+SERPANTINUM_SCREENSHOT_COPY_ONLY="$1"} \
        bash "$repo/src/scripts/screenshot.sh" --geometry '0,0 6x6' "${@:3}" \
        > "$case_dir/stdout" 2> "$case_dir/stderr" || status=$?
}

check_result() {
    local expected_status=$1 expected_stderr=${2:-}
    [[ "$status" == "$expected_status" ]] || fail "expected exit $expected_status, got $status: $(<"$case_dir/stderr")"
    [[ ! -s "$case_dir/stdout" ]] || fail "unexpected stdout: $(<"$case_dir/stdout")"
    if [[ -n "$expected_stderr" ]]; then
        diff -u <(printf '%s\n' "$expected_stderr") "$case_dir/stderr" || fail 'unexpected stderr'
    else
        [[ ! -s "$case_dir/stderr" ]] || fail "unexpected stderr: $(<"$case_dir/stderr")"
    fi
    [[ ! -e "$source_png" ]] || fail 'capture source was not cleaned up'
    local temp_files
    temp_files=$(find "$case_dir/run" "$case_dir/tmp" -name '*.png' -print)
    [[ -z "$temp_files" ]] || fail "temporary PNGs remain: $temp_files"
}

check_image_mime() {
    diff -u <(printf '%s\n' --type image/png) "$case_dir/clipboard.args" || fail 'expected one PNG clipboard write'
}

check_copied_notification() {
    diff -u <(printf '%s\n' notify --no-wait --app Screenshot -- 'Screenshot copied' 'Image copied to the clipboard') \
        "$case_dir/notify" || fail 'expected one copied notification'
}

image() {
    env -i HOME="$case_dir/home" XDG_CONFIG_HOME="$case_dir/config" TMPDIR="$case_dir/tmp" \
        PATH="$tools" LC_ALL=C magick "$@"
}

setup normal-save
image -size 24x24 xc:blue "$case_dir/expected.png"
cp "$case_dir/expected.png" "$source_png"
run_capture '' 0 --source "$source_png"
check_result 0
check_image_mime
saved="$case_dir/pictures/Screenshot_2026-01-01-000000.png"
cmp "$case_dir/expected.png" "$saved" && cmp "$saved" "$case_dir/clipboard.png" || fail 'saved and copied PNGs must match the source'
encoded_dir=$(jq -rn --arg p "$case_dir/pictures" '$p | @uri')
diff -u <(printf '%s\n' notify --no-wait --app Screenshot --icon "$saved" --action \
    "open-folder:$encoded_dir=Open folder" -- 'Screenshot saved' "File: ${saved##*/}"$'\n'"Folder: $case_dir/pictures") \
    "$case_dir/notify" || fail 'normal save notification changed'
printf 'PASS: normal capture saves, copies and notifies\n'

setup frozen-crop
recording="$case_dir/run/serpantinum/recording"
mkdir -p "$recording"
printf 'not-a-pid\n' > "$recording/rec_pid"
image -size 24x24 xc:red -fill blue -draw 'rectangle 0,0 11,11' "$source_png"
image -size 12x12 xc:blue "$case_dir/expected.png"
run_capture 1 0 --source "$source_png" --crop '0,0 6x6' --logical-size 12x12
check_result 0
[[ ! -e "$case_dir/pictures" ]] || fail 'copy-only created a save directory'
check_copied_notification
[[ -f "$recording/rec_pid" && "$(<"$recording/rec_pid")" == 'not-a-pid' ]] || fail 'copy-only changed recording state'
check_image_mime
[[ "$(image identify -format '%wx%h' "$case_dir/clipboard.png")" == 12x12 ]] || fail 'incorrect crop size'
image compare -metric AE "$case_dir/expected.png" "$case_dir/clipboard.png" null: 2>/dev/null || fail 'incorrect crop pixels'
printf 'PASS: copy-only uses the frozen selection without saving\n'

setup annotated
image -size 24x24 xc:white -fill black -draw 'line 2,2 18,18' "$case_dir/expected.png"
cp "$case_dir/expected.png" "$source_png"
run_capture 1 0 --source "$source_png"
check_result 0
[[ ! -e "$case_dir/pictures" ]] || fail 'annotated copy-only created a save directory'
check_copied_notification
check_image_mime
cmp "$case_dir/expected.png" "$case_dir/clipboard.png" || fail 'annotated export was not copied verbatim'
printf 'PASS: copy-only keeps the rendered annotations\n'

setup clipboard-failure es
cp "$saved" "$source_png"
printf 'previous clipboard contents\n' > "$case_dir/clipboard.png"
run_capture 1 1 --source "$source_png"
check_result 1 'No se pudo copiar la captura de pantalla'
check_image_mime
[[ ! -e "$case_dir/pictures" ]] || fail 'failed copy created a save directory'
diff -u <(printf '%s\n' 'previous clipboard contents') "$case_dir/clipboard.png" || fail 'failed copy changed the clipboard'
diff -u <(printf '%s\n' notify --no-wait --urgency critical --app 'Captura de pantalla' -- 'No se pudo copiar la captura de pantalla' '') \
    "$case_dir/notify" || fail 'expected only the localized failure notification'
printf 'PASS: clipboard failure reports an error and cleans up\n'

# A --source file outside the runtime directory belongs to the user.
for probe in 'save 0' 'copy 0' 'copy 1'; do
    read -r mode clip <<< "$probe"
    setup "user-source-$mode-$clip"
    image -size 24x24 xc:green "$case_dir/photo.png"
    cp "$case_dir/photo.png" "$case_dir/original.png"
    if [[ "$mode" == copy ]]; then copy_only=1; else copy_only=''; fi
    run_capture "$copy_only" "$clip" --source "$case_dir/photo.png"
    cmp "$case_dir/original.png" "$case_dir/photo.png" || fail 'user image was removed or changed'
done
printf 'PASS: a user image passed as --source is kept\n'
