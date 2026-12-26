function git --wraps git --description "Git wrapper with AI commit assistance via agy"
    # Pass through non-commit commands immediately
    if test (count $argv) -eq 0; or test "$argv[1]" != "commit"
        command git $argv
        return $status
    end

    # Pass through in non-interactive sessions or if stdin is not a terminal
    if not status is-interactive; or not isatty stdin
        command git $argv
        return $status
    end

    # Pass through if help is requested
    if contains -- -h $argv; or contains -- --help $argv
        command git $argv
        return $status
    end

    # Pass through if not inside a git repository
    if not command git rev-parse --is-inside-work-tree >/dev/null 2>&1
        command git $argv
        return $status
    end

    # Check if a commit message flag is already provided (-m, -F, --message, --file, --fixup, --squash, etc.)
    set -l has_msg_flag 0
    for arg in $argv[2..-1]
        switch $arg
            case "-m" "-m*" "-F" "-F*" "--message" "--message=*" "--file" "--file=*" "--fixup*" "--squash*"
                set has_msg_flag 1
                break
            case "-*m*"
                set has_msg_flag 1
                break
        end
    end

    if test $has_msg_flag -eq 1
        command git $argv
        return $status
    end

    # Check for flags like --amend and -a / --all
    set -l is_amend 0
    set -l is_all 0
    for arg in $argv[2..-1]
        switch $arg
            case "--amend"
                set is_amend 1
            case "-a" "--all" "-*a*"
                set is_all 1
        end
    end

    # Check if there are changes to commit
    if test $is_amend -eq 0
        if test $is_all -eq 1
            if command git diff --quiet 2>/dev/null; and command git diff --cached --quiet 2>/dev/null
                echo (set_color red)"No changes found to commit."(set_color normal)
                return 1
            end
        else
            if command git diff --cached --quiet 2>/dev/null
                echo (set_color red)"No changes staged to commit. Use 'git add <file>...' before committing (or pass -a)."(set_color normal)
                return 1
            end
        end
    end

    # Collect diff and summary for agy
    set -l diff_stat ""
    set -l diff_body ""
    if test $is_all -eq 1
        set diff_stat (command git diff HEAD --stat 2>/dev/null; or command git diff --stat 2>/dev/null | string collect)
        set diff_body (command git diff HEAD 2>/dev/null | head -n 350 | string collect; or command git diff 2>/dev/null | head -n 350 | string collect)
    else if test $is_amend -eq 1
        set diff_stat (command git diff HEAD~1 --stat 2>/dev/null; or command git diff --cached --stat 2>/dev/null | string collect)
        set diff_body (command git diff HEAD~1 2>/dev/null | head -n 350 | string collect; or command git diff --cached 2>/dev/null | head -n 350 | string collect)
    else
        set diff_stat (command git diff --cached --stat 2>/dev/null | string collect)
        set diff_body (command git diff --cached 2>/dev/null | head -n 350 | string collect)
    end

    set -l recent_commits (command git log -n 5 --oneline 2>/dev/null | string collect)

    # Generation loop
    while true
        echo (set_color cyan --bold)"Generating commit message with agy..."(set_color normal)

        set -l prompt "You are an expert Git commit assistant.
Generate a strictly single-line, clear commit message for the following git diff in English.

Rules:
1. Output ONLY a single short line (under 72 characters, ideally ~50). Absolutely no body, no bullet points, no extra lines.
2. Do NOT use Conventional Commits prefixes (do NOT write 'feat:', 'fix:', 'chore:', 'refactor:', 'docs:', etc.). Start directly with a capitalized imperative verb (e.g. 'Add feature', 'Fix crash', 'Update config', 'Refactor database').
3. Do NOT use emojis, quotes, or markdown backticks/blocks.
4. Be direct, clear, and concise.

Recent commits for reference:
$recent_commits

File changes summary:
$diff_stat

Git diff:
$diff_body"

        set -l err_file (mktemp -t agy_err.XXXXXX)
        set -l raw_msg (agy --effort low -p "$prompt" 2>"$err_file" | string collect)
        set -l agy_status $status
        set -l agy_err (cat "$err_file" 2>/dev/null | string trim)
        rm -f "$err_file"

        if test $agy_status -ne 0; or test -z "$raw_msg"
            echo (set_color red --bold)"Error: agy failed to generate commit message."(set_color normal)
            if test -n "$agy_err"
                echo (set_color red)"$agy_err"(set_color normal)
            end
            echo ""
            set -l fallback_choice
            read -P (printf "%sOpen standard git commit editor? [y/N]: %s" (set_color yellow) (set_color normal)) fallback_choice
            if test (string lower -- (string trim -- "$fallback_choice")) = "y"
                command git $argv
                return $status
            else
                echo (set_color red)"Commit aborted."(set_color normal)
                return 1
            end
        end

        # Take strictly the first non-empty line without code fences
        set -l commit_msg (printf "%s\n" $raw_msg | string match -rv '^```' | string match -rv '^\s*$' | head -n 1 | string trim)
        # Strip enclosing quotes if present
        set commit_msg (string replace -r '^["\'](.*)["\']$' '$1' -- "$commit_msg")
        # Strip conventional commits prefix if present (e.g. feat:, fix(scope):, etc.)
        set commit_msg (string replace -r '^(?i)(feat|fix|docs|style|refactor|perf|test|build|ci|chore|revert)(\([^)]+\))?:\s*' '' -- "$commit_msg")
        # Capitalize the first letter
        if test -n "$commit_msg"
            set -l first (string upper (string sub -s 1 -l 1 "$commit_msg"))
            set -l rest (string sub -s 2 "$commit_msg")
            set commit_msg "$first$rest"
        end

        echo ""
        echo (set_color green --bold)"Proposed commit message:"(set_color normal)
        echo (set_color yellow)"--------------------------------------------------"(set_color normal)
        echo "$commit_msg"
        echo (set_color yellow)"--------------------------------------------------"(set_color normal)
        echo ""

        set -l prompt_text (printf "%s[Y/n/e/r]%s (Enter/y: commit, e: edit, r: retry, n: cancel): " (set_color cyan --bold) (set_color normal))
        read -P "$prompt_text" user_choice
        if test $status -ne 0
            echo ""
            echo (set_color red)"Commit aborted."(set_color normal)
            return 1
        end

        set -l choice (string lower -- (string trim -- "$user_choice"))
        set -l commit_args $argv[2..-1]

        switch "$choice"
            case "" "y" "yes"
                command git commit $commit_args -m "$commit_msg"
                return $status

            case "e" "edit"
                # Open standard git editor with pre-filled message
                command git commit $commit_args -e -m "$commit_msg"
                return $status

            case "r" "retry"
                echo (set_color magenta)"Regenerating commit message..."(set_color normal)
                continue

            case "*"
                echo (set_color red)"Commit aborted."(set_color normal)
                return 1
        end
    end
end
