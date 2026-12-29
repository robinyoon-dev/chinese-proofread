---
name: language
description: Change or check the language used for proofreading explanations. Run only when the user types the /chinese-proofread:language command.
disable-model-invocation: true
argument-hint: "[language|reset|status]"
allowed-tools: Bash(python3 "${CLAUDE_PLUGIN_ROOT}/scripts/language.py" *)
---

# Change the explanation language

The script below changes or checks the language of proofreading explanations.

Run the command below once with the Bash tool, exactly as written. If the user typed an argument after the command (given on the ARGUMENTS line at the end, if any), add it at the end as one argument in single quotes. If there is no argument, run the command as it is.

```
python3 "${CLAUDE_PLUGIN_ROOT}/scripts/language.py"
```

Do not run any other command.

- Report this result to the user in one or two sentences. Write your reply in the language given on the `Chat reply language` line of the output; if that line says `same as the prompt`, use the language the user writes in during this conversation. Tell the user what the current explanation language is, but do not show the `Explanation language` and `Chat reply language` lines as they are. Do not mention the language of chat replies.
- Do not call any more tools after the command.
- Only if the output has a `set to` line or a `reset` line, add that the new language applies from the next input. If the user only checked the current language, just tell them the current language.
- If there is a `CHINESE_PROOFREAD_LANG is set` line, tell the user that an environment variable is set, so its language is used instead of the saved one.
- Only if the output has a `Usage:` line, explain the usage: the argument is a language name such as `English` or `Korean`, `reset` returns to the default (English), and omitting the argument or using `status` shows the current language.
