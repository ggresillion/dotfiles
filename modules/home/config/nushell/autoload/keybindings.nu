$env.config.keybindings ++= [
    {
        name: fuzzy_history
        modifier: none
        keycode: char_/
        mode: [vi_normal]
        event: [
            {
                send: ExecuteHostCommand
                cmd: "do {
                    commandline edit --insert (
                      history
                      | get command
                      | reverse
                      | uniq
                      | str join (char -i 0)
                      | fzf --scheme=history
                          --read0
                          --layout=reverse
                          --height=40%
                      | decode utf-8
                      | str trim
                    )
                }"
            }
        ]
    }
    {
        # `p` pastes Nushell's own register, `P` the system clipboard. Both paste after the cursor.
        # Insert mode comes first, otherwise the cursor ends one character short at the end of the line
        name: paste_system_clipboard
        modifier: shift
        keycode: char_p
        mode: [vi_normal]
        event: [
            { send: SwitchMode, mode: vi_insert }
            {
                send: ExecuteHostCommand
                cmd: "try {
                    let text = clip paste --raw | str trim --right
                    let end = commandline | str length --grapheme-clusters
                    commandline set-cursor ([((commandline get-cursor) + 1) $end] | math min)
                    commandline edit --insert $text
                }"
            }
        ]
    }
]
