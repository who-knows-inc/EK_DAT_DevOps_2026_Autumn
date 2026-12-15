
# Strip Prompt Characters from Pasted Commands

Why: When pasting commands from markdown, the prompt character `$` should never be run. 

Solutions:

| Shell              | Strips on |
|--------------------|-----------|
| Zsh                | Paste     |
| Bash               | Enter     |
| Git Bash           | Enter     |
| Windows PowerShell | Enter     |

---

# zsh

Add to the end of `.zshrc`:

```zsh
function strip_prompt_characters_from_paste() {
  local line
  local -a cleaned_lines

  for line in "${(@f)PASTED}"; do
    [[ $line =~ '^[[:blank:]]*\$ (.*)$' ]] && line=$match[1]
    cleaned_lines+=("$line")
  done

  PASTED="${(F)cleaned_lines}"
}
autoload -Uz bracketed-paste-magic
zle -N bracketed-paste bracketed-paste-magic
zstyle :bracketed-paste-magic paste-init strip_prompt_characters_from_paste
```

**Test**: `printf '  $ echo one\n    echo indented' | pbcopy`. Then paste.

**Expect**: `echo one` and `    echo indented`.

---

# bash / Git Bash

Add to `~/.bashrc`:

```bash
strip_prompt_characters_from_line() {
  local pattern='^[[:blank:]]*\$ (.*)$'
  local line cleaned_text=""
  while IFS= read -r line || [[ -n $line ]]; do
    [[ $line =~ $pattern ]] && line=${BASH_REMATCH[1]}
    cleaned_text+=${cleaned_text:+$'\n'}$line
  done <<< "$READLINE_LINE"
  READLINE_LINE=$cleaned_text
  READLINE_POINT=${#READLINE_LINE}
}

bind 'set enable-bracketed-paste on'
bind -x '"\C-x\C-s": strip_prompt_characters_from_line'
bind '"\C-m": "\C-x\C-s\C-j"'   # Enter = strip, then accept-line (\C-j)
```

**Test (Bash)**: `printf '  $ echo one' | pbcopy`, paste, Enter. 

**Test (Git Bash)**: `printf '  $ echo one' | clip`, paste, Enter.

**Expect**: `one`.

---

# Windows PowerShell

It needs to be added to `$PROFILE` but first allow Powershell to run it (remember to strip the `$` prompt characters):

```powershell
$ Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

Create the file if it doesn't exist first and then open it in Notepad:

```powershell
$ if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Force $PROFILE }
$ notepad $PROFILE
```

And add the following to the end of `$PROFILE`:

```powershell
Set-PSReadLineKeyHandler -Key Enter -ScriptBlock {
    $line = $null
    $cursor = $null
    [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
    $cleanedLine = $line -replace '(?m)^[ \t]*\$ ', ''
    if ($cleanedLine -ne $line) {
        [Microsoft.PowerShell.PSConsoleReadLine]::Replace(0, $line.Length, $cleanedLine)
    }
    [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine()
}
```

**Test**: ``Set-Clipboard "  `$ echo one"``, Ctrl+V, Enter. 

**Expect**: `one`.
