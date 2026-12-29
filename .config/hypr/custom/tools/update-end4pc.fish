#!/usr/bin/env fish

function file_checksum --argument-names path
    if test -f "$path"
        sha256sum < "$path" | string split --field 1 ' '
    else
        printf 'missing\n'
    end
end

function app_checksums --argument-names build
    for app in "$build"/end4pC-*
        if test -f "$app"; and test -x "$app"
            printf '%s %s\n' (path basename "$app") (file_checksum "$app")
        end
    end
end

set -l repo "$HOME/.config/end4pC"
set -l shell "$repo/build/end4pC"
set -l hypr_config "$repo/hyprland/end4pC.lua"
set -l shell_before (file_checksum "$shell")
set -l apps_before (app_checksums "$repo/build")
set -l hypr_before (file_checksum "$hypr_config")
set -l commit_before (git -C "$repo" rev-parse --verify --quiet HEAD)
set -l stash_before (git -C "$repo" rev-parse --verify --quiet refs/stash)

"$shell" update
set -l update_status $status

if test $update_status -eq 0
    set -l commit_after (git -C "$repo" rev-parse --verify --quiet HEAD)
    set -l stash_after (git -C "$repo" rev-parse --verify --quiet refs/stash)
    set -l stash_subject (git -C "$repo" log -g -1 --format=%gs refs/stash 2>/dev/null)
    if test -n "$stash_after"; and test "$stash_after" != "$stash_before"; and string match -q '*: end4pC update *' -- "$stash_subject"
        printf '\n'
        read --prompt-str 'Restore the local changes saved by this update (git stash pop)? [y/N] ' answer
        switch "$answer"
            case y Y yes YES
                set -l latest_stash (git -C "$repo" rev-parse --verify --quiet refs/stash)
                if test "$latest_stash" = "$stash_after"
                    git -C "$repo" stash pop 'stash@{0}'
                    set update_status $status
                    if test $update_status -eq 0; and not git -C "$repo" diff --quiet HEAD -- src meson.build meson_options.txt
                        printf 'Restored local build sources. Rebuild end4pC to include those edits.\n'
                    end
                else
                    printf 'The stash list changed. Review it with git stash list before restoring.\n'
                    set update_status 1
                end
            case '*'
                printf 'Local changes left in the stash.\n'
        end
    end
    if test $update_status -eq 0
        set -l shell_reasons
        if test "$shell_before" != (file_checksum "$shell")
            set -a shell_reasons 'shell executable'
        end
        if test -n "$commit_before"; and test -n "$commit_after"; and test "$commit_after" != "$commit_before"
            if git -C "$repo" diff --quiet "$commit_before" "$commit_after" -- \
                    assets/icons assets/icon-map.txt assets/i18n assets/fonts assets/shapes.txt assets/emojis.txt
            else if test $status -eq 1
                set -a shell_reasons 'shared UI assets'
            end
        end

        set -l changed_apps
        for app in (app_checksums "$repo/build")
            if not contains -- "$app" $apps_before
                set -a changed_apps (string split --field 1 ' ' -- "$app")
            end
        end
        if set -q changed_apps[1]
            printf '\nUpdated app binaries: %s. Reopen any of these apps that are running to load the update.\n' \
                (string join ', ' $changed_apps)
        end

        if test -n "$HYPRLAND_INSTANCE_SIGNATURE"; and test "$hypr_before" != (file_checksum "$hypr_config")
            printf '\nThe end4pC Hyprland rules or keybinds changed.\n'
            read --local --prompt-str 'Reload Hyprland now? [y/N] ' reload_answer
            if string match --quiet --ignore-case --regex '^y(es)?$' -- "$reload_answer"
                hyprctl reload
                set -l reload_status $status
                if test $reload_status -ne 0
                    printf 'The Hyprland reload exited with status %d.\n' $reload_status
                    set update_status $reload_status
                end
            end
        end

        printf '\n'
        set -l restart_prompt 'Restart end4pC anyway? [y/N] '
        if set -q shell_reasons[1]
            printf 'Shell restart recommended. Changed: %s.\n' (string join ', ' $shell_reasons)
            set restart_prompt 'Restart end4pC now? [y/N] '
        else
            printf 'No shell restart needed for this update.\n'
        end
        read --local --prompt-str "$restart_prompt" restart_answer
        if string match --quiet --ignore-case --regex '^y(es)?$' -- "$restart_answer"
            "$shell" restart
            set -l restart_status $status
            if test $restart_status -ne 0
                printf 'The shell restart exited with status %d.\n' $restart_status
                if test $update_status -eq 0
                    set update_status $restart_status
                end
            end
        end
    end
else
    printf '\nThe updater exited with status %d.\n' $update_status
end

printf '\n'
read --local --prompt-str 'Press Enter to close this window… ' close_input
exit $update_status
