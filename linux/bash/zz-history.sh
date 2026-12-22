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
