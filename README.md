<p align="center">
  <img src="docs/images/brand/icon.png" width="128" alt="chinese-proofread icon">
</p>

# chinese-proofread

<p align="center"><b>English</b> | <a href="README.ko.md">한국어</a></p>

A Claude Code plugin for people who write their prompts in Chinese. When you send a Chinese prompt, a separate proofreading agent checks whether the sentence reads naturally and shows the result on screen while Claude works on your request as usual.

It is built for people learning Chinese while they develop with Claude Code. Explanations and replies are in English by default. You can change the language of each with [Changing the explanation language](#changing-the-explanation-language) and [Settings](#settings).

In an evaluation that ran 40 cases three times each and graded them with regular expressions, Sonnet caught 45/45 errors with English explanations and made no unneeded correction in 142/144 runs. The content of the explanations was not verified. See [Design and evaluation](docs/design-and-evaluation.md) for details.

<img src="docs/images/readme-hero.en.png" width="880" alt="The Chinese prompt 让这个function跑的更快 splits into two lanes that run at the same time: Claude works on the request while the proofreader checks the sentence. While Claude keeps working, the correction 让这个函数跑得更快 appears with an English explanation.">

## Getting started

### Requirements

- `python3`: runs the hook scripts.
- A logged-in `claude` command: runs the proofreading.

Each input detected as Chinese costs one Sonnet call on top of the work. In the evaluation this averaged about $0.005 per call, and up to about $0.012 without a prompt cache.

### Installation

Run the following two commands in Claude Code, one at a time. Pasting both lines at once does not work.

```
/plugin marketplace add robinyoon-dev/chinese-proofread
```

```
/plugin install chinese-proofread@chinese-proofread
```

<details>
<summary>Updating and uninstalling</summary>

Run the following in a terminal to update. Restart Claude Code to apply the changes.

```
claude plugin marketplace update chinese-proofread
claude plugin update chinese-proofread@chinese-proofread
```

Run the following in a terminal to uninstall. To turn it off for a while, the commands in [Turning it on and off](#turning-it-on-and-off) are easier.

```
claude plugin uninstall chinese-proofread@chinese-proofread
claude plugin marketplace remove chinese-proofread
```

</details>

## Example output

Here is the same prompt in a real Claude Code session. The correction appears while Claude is still working on the request.

<img src="docs/images/demo.en.gif" width="880" alt="A Claude Code session in the terminal. The prompt 让这个function跑的更快 is typed and sent. While Claude is still looking through the project, the 中文校对 block appears with the correction 让这个函数跑得更快 and an English explanation. Claude then rewrites the function, checks the result, and ends with a two-line summary.">

This prompt gives the following output. Chinese words mentioned in the explanation get Hanyu Pinyin with tone marks. The `原文` (original) and `修正` (corrected) lines that compare the two sentences do not.

```
📝 中文校对
原文: 让这个function跑的更快
修正: 让这个函数跑得更快
Explanation:
- function is 函数(hánshù) in Chinese, used with the measure word 个(gè).
- Use 得(de), not 的(de), between a verb and its complement, as in 跑得更快(pǎo de gèng kuài).
---
```

When you mix Chinese words into an English sentence, it points out only the words to change. If nothing needs changing, it prints a single `✅` line.

```
📝 中文校对
- 例外 → 异常(yìcháng): A programming exception is 异常, and "catch an exception" is 捕获异常(bǔhuò yìcháng). 例外(lìwài) means an exception to a rule.
---
```

- Proofreading usually takes a few seconds. The result appears when a tool call ends or when the reply ends, so it comes after the reply for short requests and during the work for long ones.
- `Stop says:` or `PostToolUse:Bash says:` in front of the block is Claude Code's label for the hook that showed it.
- Claude works from the prompt you wrote and never sees the proofreading result, so it cannot answer questions about the correction.

## What gets proofread

| Proofread | Not proofread |
|---|---|
| Chinese sentences you wrote yourself | Chinese inside quotes or backticks |
| Chinese words mixed into an English or Korean sentence | Chinese you asked to translate |
| Words like `function` written in English or Korean in place of Chinese inside a Chinese sentence | Chinese in pasted logs and in files |

- Because the goal is learning Chinese, it tells you the Chinese for words such as `fix`, `commit`, and `edge case`, even though they are often used in English.
- It leaves code, commands, file paths, identifiers, abbreviations (`API`, `JSON`, `PR`), product and service names, branch names, and words that are settled in English, like `bug`, as they are.
- Hanja (Chinese characters) in a Korean sentence count as an attempt at Chinese and get proofread. For example, writing `中國語` tells you that Chinese says `中文`. If you do not study Chinese this way, you can reduce these corrections with `CHINESE_PROOFREAD_HANZI_RATIO` in [Settings](#settings).

## Turning it on and off

Proofreading is on right after installation. While you work with Chinese material, you can turn it off for a while with these commands.

```
/chinese-proofread:toggle off      Turn proofreading off.
/chinese-proofread:toggle on       Turn proofreading back on.
/chinese-proofread:toggle status   Show the current state.
/chinese-proofread:toggle          Flip the current state.
```

The change applies from your next input and covers all projects and sessions. To keep it off in one project only, see [Always off in a project](docs/configuration.md#always-off-in-a-project).

## Changing the explanation language

Explanations are in English by default. Change the language with the following commands. The change applies from your next input, with no restart.

```
/chinese-proofread:language Korean   Get explanations in Korean.
/chinese-proofread:language          Show the current language.
/chinese-proofread:language reset    Go back to the default, English.
```

Unless you set it separately, replies use the same language as the explanations. The language you set applies to all projects and sessions. If the environment variable `CHINESE_PROOFREAD_LANG` is set, its value takes priority.

## Summarizing your history

This command reads your proofreading history and lists the mistakes you make often and the expressions worth learning.

```
/chinese-proofread:history         Summarize the last 7 days.
/chinese-proofread:history 30      Summarize the last 30 days.
/chinese-proofread:history all     Summarize the whole history.
```

The model of the current conversation writes the summary, so it uses tokens. With a long history it reads only the most recent corrections and tells you how many it used. See [Summarizing the history](docs/configuration.md#summarizing-the-history) for details.

## Settings

These are the environment variables you will use most. See [Environment variables](docs/configuration.md#environment-variables) for the full list and [Reply language](docs/configuration.md#reply-language) for what each language setting covers.

| Variable | Default | Description |
|---|---|---|
| `CHINESE_PROOFREAD_LANG` | `English` | Language of the proofreading explanations. When set, it takes priority over the language saved with `/chinese-proofread:language`. |
| `CHINESE_PROOFREAD_CHAT_LANG` | (none) | Language of Claude's replies. Unset, replies use the explanation language. Set to `prompt`, they use the language of your prompt. |
| `CHINESE_PROOFREAD_LEVEL` | `intermediate` | Learning level. `beginner` gives more detailed explanations. `advanced` also fixes tone or formality that clashes within a sentence. |
| `CHINESE_PROOFREAD_REGION` | `mainland` | Regional standard for corrections. `taiwan` corrects toward Taiwanese vocabulary and traditional characters. |
| `CHINESE_PROOFREAD_PHONETIC` | `pinyin` | Pronunciation notation in explanations. `zhuyin` writes it in Zhuyin (ㄅㄆㄇㄈ). |
| `CHINESE_PROOFREAD_HANZI_RATIO` | `0` | Set to `0.5` to skip Korean sentences with few Hanja. |

For example, to get corrections at the advanced level and replies in the language of your prompt, add the following to `~/.claude/settings.json` and restart Claude Code.

```json
{
  "env": {
    "CHINESE_PROOFREAD_LEVEL": "advanced",
    "CHINESE_PROOFREAD_CHAT_LANG": "prompt"
  }
}
```

## Good to know

- The model writes the explanations and the Pinyin, so they can be wrong. Tones can be wrong especially for characters with several readings (多音字) and for words with tone changes.
- The proofreading agent sees only your prompt. It does not know the earlier conversation or the contents of `@file` references.
- The result is not guaranteed to appear before the work. It does not show while a long command runs, and if proofreading does not finish within 20 seconds after the reply ends, it appears in the next turn.
- Results appear on screen in interactive sessions. They are not part of the final answer of `claude -p`.
- Results that had something to fix are saved in monthly files under `~/.claude/chinese-proofread/history/`. See [Proofreading history](docs/configuration.md#proofreading-history) to turn this off.
- The hook reacts to any English or Korean prompt with even one Chinese character, so it costs one Sonnet call even when there is nothing to proofread.
- If Claude writes its final answer in Chinese, the plugin has it rewrite the answer once in your language. The `Stop hook error:` shown then is Claude Code's label, not a real error.

See [Other limitations](docs/configuration.md#other-limitations) for the rest, and [When proofreading cannot run](docs/configuration.md#when-proofreading-cannot-run) for what you see when it fails.

## Data and privacy

The plugin runs on your computer and has no server of its own. It sends nothing anywhere except through your own `claude` command.

- **What it reads**: the prompt you send, and Claude's final answer at the end of a reply to check whether it is written in Chinese. It does not read the earlier conversation, your files, or Claude's memory.
- **What it sends**: when a prompt is detected as Chinese, the hook starts a separate `claude -p` with your logged-in `claude` command. That call sends the prompt to the same Claude service as your Claude Code session, under the same account. It runs with no tools, no MCP servers, and no saved session.
- **What it changes in the conversation**: it adds an instruction to each Chinese prompt that tells Claude to carry out the request without proofreading the Chinese itself, and which language to reply in. It also asks Claude once to rewrite a final answer written in Chinese. See [Reply language](docs/configuration.md#reply-language) for the rules.
- **What it stores**, all under `~/.claude/chinese-proofread/`:
  - `jobs/`: the prompt and its result, kept only to pass them between the hooks. Folders older than 24 hours are deleted when the next proofreading starts. To remove them right away, delete the `jobs` folder.
  - `history/`: corrections that had something to fix, without your prompt. Set `CHINESE_PROOFREAD_HISTORY=0` to turn this off.
  - `state.json`: the settings you change with the commands.
- It collects no analytics and contacts no other service.

## Documentation

- [Configuration and details](docs/configuration.md): all environment variables, the reply language rules, and the remaining limitations.
- [Design and evaluation](docs/design-and-evaluation.md): the main design decisions and evaluation results, with an English summary at the top.
- The following documents are in Korean.
  - [Development](docs/development.md): how the plugin works, the rules for detecting Chinese, the repository layout, and how to run the tests.
  - [Design decision log](docs/design-decisions.md): the alternatives and trade-offs considered for each decision.
  - [Evaluation results](docs/eval-results.md): the date, commit, model, and numbers for each evaluation.

## Support

Report bugs and ask questions in [GitHub Issues](https://github.com/robinyoon-dev/chinese-proofread/issues). To report a security problem privately, see [SECURITY.md](SECURITY.md).

## License

Released under the [MIT License](LICENSE).
