---
name: toggle
description: Turn Chinese input proofreading on or off, or check its current state. Run only when the user types the /chinese-proofread:toggle command.
disable-model-invocation: true
argument-hint: "[on|off|status]"
allowed-tools: Bash(python3 "${CLAUDE_PLUGIN_ROOT}/scripts/toggle.py" *)
---

# Turn proofreading on or off

The script below changes or checks the state of proofreading.

Run the command below once with the Bash tool, exactly as written. If the user typed an argument after the command (given on the ARGUMENTS line at the end, if any), add it at the end as one argument in single quotes. If there is no argument, run the command as it is.

```
python3 "${CLAUDE_PLUGIN_ROOT}/scripts/toggle.py"
```

Do not run any other command.

- Report this result to the user in one or two sentences. Write your reply in the language given on the `Chat reply language` line of the output; if that line says `same as the prompt`, use the language the user writes in during this conversation. Do not show the `Explanation language` and `Chat reply language` lines to the user, and do not mention the language of chat replies.
- Do not call any more tools after the command.
- If the output shows usage, tell the user that the available arguments are `on`, `off`, and `status`, and that omitting the argument flips the current state.
