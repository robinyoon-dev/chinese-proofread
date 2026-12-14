# Records the README demo GIF. Run it through record.sh, which sets
# DEMO_DIR, DEMO_PLUGIN and DEMO_SETTINGS and prepares the demo project.
Output demo.gif

Require claude

Set Shell "bash"
Set FontFamily "Noto Sans Mono CJK SC"
Set FontSize 16
Set Width 1100
Set Height 660
Set Padding 16
Set TypingSpeed 90ms
Set Framerate 24

# The terminal title would otherwise show up in the input box, and the
# agent view would show "← 1 agent" when another claude session is running.
# Bash is allowed only for git and python3, which Claude uses to read the
# project and to time the function.
Hide
Type 'cd "$DEMO_DIR" && git checkout -q -- . && clear && CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1 CLAUDE_CODE_DISABLE_AGENT_VIEW=1 CLAUDE_CODE_ENABLE_PROMPT_SUGGESTION=false claude --plugin-dir "$DEMO_PLUGIN" --settings "$DEMO_SETTINGS" --permission-mode acceptEdits --allowedTools "Bash(git:*)" "Bash(python3:*)"'
Enter
Wait+Screen@30s /accept edits/
Sleep 1s
Show

Sleep 1s
Type "让这个function跑的更快"
Sleep 800ms
Enter
Wait+Screen@90s /中文校对/
Sleep 4s
Wait+Screen@180s /\d+s · done/
Sleep 4s
