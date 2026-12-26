# Command history, suggestions as you type, and fuzzy search.
# Named zz- so ~/.bashrc.d loads it last.

# Only interactive shells need any of this
if [[ $- == *i* ]]; then
    HISTSIZE=100000     # Commands kept in memory
    HISTFILESIZE=100000 # Commands kept in ~/.bash_history
    shopt -s histappend # Add to the file instead of overwriting it

    # Save each command right away, so closing a terminal loses nothing
    if [[ " ${PROMPT_COMMAND[*]} " != *"history -a"* ]]; then
        PROMPT_COMMAND+=('history -a')
    fi

    if [[ -f ~/.local/share/blesh/ble.sh ]]; then
        # Grey suggestions from history: Right arrow accepts
        source ~/.local/share/blesh/ble.sh --attach=prompt

        # Soft text colors while typing, with no bright background blocks
        if [[ -n ${BLE_VERSION-} ]]; then
            ble-face auto_complete=fg=247       # Grey suggestion
            ble-face syntax_error=fg=210        # Light red for mistakes
            ble-face argument_error=fg=210
            ble-face syntax_command=fg=151      # Pale green for commands
            ble-face command_file=fg=151
            ble-face command_builtin=fg=151
            ble-face command_builtin_dot=fg=151
            ble-face command_alias=fg=151
            ble-face command_function=fg=151
            ble-face command_jobs=fg=151
            ble-face command_keyword=fg=146     # Pale lavender for if, for, etc.
            ble-face command_directory=fg=153,underline
            ble-face filename_directory=fg=153,underline # Pale blue for folders
            ble-face filename_link=fg=152,underline
            ble-face filename_executable=fg=151,underline
            ble-face filename_orphan=fg=210,underline
            ble-face filename_warning=fg=210,underline
            ble-face filename_url=fg=229,underline # Pale yellow for links
            ble-face argument_option=fg=152     # Pale teal for flags like -l
            ble-face syntax_quoted=fg=187       # Pale tan for text in quotes
            ble-face syntax_quotation=fg=187
            ble-face syntax_escape=fg=182
            ble-face syntax_expr=fg=153
            ble-face syntax_glob=fg=182
            ble-face syntax_brace=fg=152
            ble-face syntax_tilde=fg=153
            ble-face syntax_varname=fg=180
            ble-face syntax_param_expansion=fg=182
            ble-face syntax_function_name=fg=146
            ble-face syntax_history_expansion=fg=180
            ble-face syntax_comment=fg=247
            ble-face menu_filter_input=fg=229
        fi

        # Ctrl+R searches history, Ctrl+T finds files
        # BLE_VERSION is empty in `bash -c` shells, where ble.sh does not load
        if [[ -n ${BLE_VERSION-} ]] && command -v fzf >/dev/null; then
            ble-import -d integration/fzf-completion
            ble-import -d integration/fzf-key-bindings
        fi
    elif command -v fzf >/dev/null; then
        # Without ble.sh, load fzf the standard way
        eval "$(fzf --bash)"
    fi
fi
