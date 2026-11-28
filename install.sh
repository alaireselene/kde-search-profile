#!/usr/bin/env bash
set -euo pipefail

config_dir=${XDG_CONFIG_HOME:-$HOME/.config}
data_dir=${XDG_DATA_HOME:-$HOME/.local/share}
state_dir=${XDG_STATE_HOME:-$HOME/.local/state}/kde-search-profile
baloo="$config_dir/baloofilerc"
provider="$data_dir/krunner/dbusplugins/plasma-runner-baloosearch.desktop"
system_provider=/usr/share/krunner/dbusplugins/plasma-runner-baloosearch.desktop

case "${1:-apply}" in
    apply)
        test -r "$system_provider"
        if [[ ! -e "$state_dir/snapshot" ]]; then
            install -d -m 700 "$state_dir"
            [[ ! -f "$baloo" ]] || cp -p -- "$baloo" "$state_dir/baloofilerc"
            [[ ! -f "$provider" ]] || cp -p -- "$provider" "$state_dir/baloo-provider.desktop"
            touch "$state_dir/snapshot"
        fi

        add_if_missing() {
            local group=$1 value=$2 expected=$2
            if [[ "$group" == *Folders ]]; then expected="${value%/}/"; fi
            if ! balooctl6 config list "$group" | grep -Fx "    $expected" >/dev/null; then
                balooctl6 config add "$group" "$value"
            fi
        }

        documents=$(xdg-user-dir DOCUMENTS)
        if [[ "$documents" == "$HOME" || ! -d "$documents" ]]; then
            printf '%s\n' 'Set an explicit Documents directory before applying this profile.' >&2
            exit 1
        fi
        included_folders=()
        for kind in DOCUMENTS DOWNLOAD PICTURES VIDEOS; do
            folder=$(xdg-user-dir "$kind")
            if [[ "$folder" != "$HOME" && -d "$folder" ]]; then
                included_folders+=("${folder%/}/")
                add_if_missing includeFolders "$folder"
            fi
        done
        mapfile -t current_folders < <(balooctl6 config list includeFolders | sed -n 's/^    //p')
        for folder in "${current_folders[@]}"; do
            if ! printf '%s\n' "${included_folders[@]}" | grep -Fxq "$folder"; then
                balooctl6 config remove includeFolders "$folder"
            fi
        done

        if [[ -d "$documents/Codex" ]]; then
            while IFS= read -r -d '' folder; do
                add_if_missing excludeFolders "$folder"
            done < <(find "$documents/Codex" -mindepth 3 -maxdepth 3 -type d -name work -print0)
        fi
        for filter in uv-cache pip-cache npm-cache pnpm-store site-packages bower_components __MACOSX '*.crdownload' '*.download'; do
            add_if_missing excludeFilters "$filter"
        done
        balooctl6 config set hidden no
        balooctl6 config set contentIndexing yes

        install -d "$(dirname -- "$provider")"
        {
            sed '/^X-Plasma-Runner-Match-Regex=/d' "$system_provider"
            printf '\n%s\n' 'X-Plasma-Runner-Match-Regex=^(?!(?:[0-9]{1,2} */ *[0-9]{1,2}(?: */ *[0-9]{4})?|[0-9]{4}-[0-9]{2}-[0-9]{2})$).*'
        } > "$provider"
        ;;
    restore)
        test -f "$state_dir/snapshot" || { printf '%s\n' 'No saved KDE search profile.' >&2; exit 1; }
        if [[ -f "$state_dir/baloofilerc" ]]; then
            install -Dm644 "$state_dir/baloofilerc" "$baloo"
        elif [[ -f "$baloo" ]]; then
            rm -- "$baloo"
        fi
        if [[ -f "$state_dir/baloo-provider.desktop" ]]; then
            install -Dm644 "$state_dir/baloo-provider.desktop" "$provider"
        elif [[ -f "$provider" ]]; then
            rm -- "$provider"
        fi
        ;;
    *)
        printf 'Usage: %s [apply|restore]\n' "$0" >&2
        exit 2
        ;;
esac

if [[ "${2:-}" != --no-reload ]]; then
    if systemctl --user is-active --quiet kde-baloo.service; then
        busctl --user call org.kde.baloo / org.kde.baloo.main updateConfig
    fi
    systemctl --user restart plasma-krunner.service
fi
