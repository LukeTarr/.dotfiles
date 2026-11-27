if status is-interactive
    # Commands to run in interactive sessions can go here
    if test -d ~/.local/bin
        fish_add_path -g ~/.local/bin
    end

    set -l mise_bin (command -s mise)
    if test -z "$mise_bin"; and test -x /opt/homebrew/bin/mise
        set mise_bin /opt/homebrew/bin/mise
    end

    if test -n "$mise_bin"
        $mise_bin activate fish | source

        # Keep generated mise completions local (outside the Stow repo) and in sync with the local binary.
        set -l mise_comp ~/.config/fish/completions/mise.fish
        if test -L "$mise_comp"; or not test -f "$mise_comp"; or test "$mise_bin" -nt "$mise_comp"; or test ~/.config/fish/config.fish -nt "$mise_comp"
            mkdir -p ~/.config/fish/completions
            set -l mise_comp_tmp "$mise_comp.tmp.$fish_pid"
            if $mise_bin completion fish >"$mise_comp_tmp"
                # Work around mise versions (e.g. 2026.8.15) whose `mise use` completer only emits files
                # instead of registry tools/versions; auto-skips once upstream fixes `mise use`.
                if string match -q '*function __usage_complete_mise*' -- (string collect <"$mise_comp_tmp")
                    and not string match -q '*go@*' -- ($mise_bin __complete_word__ --shell fish --line 'mise use go' 2>/dev/null)
                    printf '%s\n' \
                        '' \
                        '# Workaround for mise versions missing tool@version completion on `mise use`.' \
                        'functions -e __usage_complete_mise_orig' \
                        'functions -c __usage_complete_mise __usage_complete_mise_orig' \
                        'function __usage_complete_mise' \
                        '    set -l tokens (commandline -opc)' \
                        '    set -l token (commandline -ct)' \
                        '    set -l subcmd ""' \
                        '    set -l skip_next 0' \
                        '    for tok in $tokens[2..]' \
                        '        if test $skip_next -eq 1' \
                        '            set skip_next 0' \
                        '            continue' \
                        '        end' \
                        '        switch $tok' \
                        '            case -C --cd -E' \
                        '                set skip_next 1' \
                        '            case "-*"' \
                        '                continue' \
                        '            case "*"' \
                        '                set subcmd $tok' \
                        '                break' \
                        '        end' \
                        '    end' \
                        '    if contains -- "$subcmd" use u; and not string match -q -- "-*" "$token"' \
                        '        switch $tokens[-1]' \
                        '            case -C --cd -E -e --env -j --jobs -p --path --minimum-release-age --postinstall --remove' \
                        '                __usage_complete_mise_orig' \
                        '                return' \
                        '        end' \
                        '        for entry in (command mise __complete_word__ --shell fish --line "mise install $token" 2>/dev/null)' \
                        '            if test -n "$entry"; and not string match -q (printf "\x01*") -- "$entry"' \
                        '                printf "%s\n" $entry' \
                        '            end' \
                        '        end' \
                        '        return' \
                        '    end' \
                        '    __usage_complete_mise_orig' \
                        'end' >>"$mise_comp_tmp"
                end
                mv -f "$mise_comp_tmp" "$mise_comp"
                complete -e -c mise
                source "$mise_comp"
            else
                rm -f "$mise_comp_tmp"
            end
        end
    end

    alias fe="code ~/.config/fish"
    alias fu="source ~/.config/fish/config.fish"
    alias ag="agy --dangerously-skip-permissions"

    #oxidize
    alias cd="z"
    alias ls="eza -lah"
    if command -q bat
        alias cat="bat"
    else if command -q batcat
        alias cat="batcat"
    end
    alias grep="rg"

    # Invoke a local script for environment variables and platform-specific aliases.
    # local.fish is intentionally not tracked, so only load it when it exists.
    if test -f ~/.config/fish/local.fish
        source ~/.config/fish/local.fish
    end


    function fish_greeting
    end
end

zoxide init fish | source


