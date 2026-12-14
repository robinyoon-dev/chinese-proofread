# Configuration and details

**English** | [한국어](configuration.ko.md)

This document covers all environment variables, the reply language rules, detailed behavior, and limitations. See the [README](../README.md) for installation and basic use.

## Environment variables

Environment variables adjust the behavior. Add them to `env` in `~/.claude/settings.json`, and restart Claude Code after adding or changing one. The [Settings section of the README](../README.md#settings) has an example.

| Variable | Default | Description |
|---|---|---|
| `CHINESE_PROOFREAD_ENABLED` | (none) | Set to `0` to turn proofreading off. See [Always off in a project](#always-off-in-a-project). |
| `CHINESE_PROOFREAD_LANG` | `English` | Language of the explanations and the `✅` line in the proofreading block. See [Changing the explanation language](#changing-the-explanation-language). |
| `CHINESE_PROOFREAD_CHAT_LANG` | (none) | Language of what Claude says to you outside the proofreading block. Unset, it follows `CHINESE_PROOFREAD_LANG`. Set to `prompt`, it uses the language of your prompt. See [Reply language](#reply-language). |
| `CHINESE_PROOFREAD_LEVEL` | `intermediate` | Learning level. See [Learning level](#learning-level). |
| `CHINESE_PROOFREAD_REGION` | `mainland` | Regional standard for corrections. See [Regional standard](#regional-standard). |
| `CHINESE_PROOFREAD_PHONETIC` | `pinyin` | Pronunciation notation in explanations. See [Pronunciation notation](#pronunciation-notation). |
| `CHINESE_PROOFREAD_MIN_HANZI` | `4` | Minimum number of Chinese characters for an input to count as Chinese. |
| `CHINESE_PROOFREAD_MIN_HANZI_MIXED` | `1` | Minimum number of Chinese characters for inputs that also contain Latin letters or Hangul. A value larger than `CHINESE_PROOFREAD_MIN_HANZI` falls back to `CHINESE_PROOFREAD_MIN_HANZI`. |
| `CHINESE_PROOFREAD_HANZI_RATIO` | `0` | Minimum share of Chinese characters among Chinese characters and Hangul combined. Set to `0.5` to skip Korean sentences with few Hanja. |
| `CHINESE_PROOFREAD_HISTORY` | (none) | Set to `0` to stop recording the proofreading history. See [Proofreading history](#proofreading-history). |
| `NO_COLOR` | (none) | Any value turns off the colors of the proofreading block. Many programs follow this variable, not only this plugin. |

A setting that takes a number falls back to its default when given something that is not a number.

[Rules for detecting Chinese](development.md#중국어-판별-기준) (in Korean) explains how `MIN_HANZI`, `MIN_HANZI_MIXED`, and `HANZI_RATIO` are used.

## Reply language

Claude writes three kinds of text, and each decides its language differently.

| Kind | Contents | Decided by |
|---|---|---|
| Proofreading block | The explanations of each correction, word correction lines, and the `✅` line | `CHINESE_PROOFREAD_LANG` |
| Replies | What Claude says to you outside the proofreading block (progress during the work, follow-up questions, and the summary of results) | `CHINESE_PROOFREAD_CHAT_LANG` |
| Work output | Code, code comments, commit messages, and the contents of files you asked for | Your request and the conventions of the repository |

- By default, replies use the explanation language even when you write in Chinese. A report on the work includes things that matter if misread, such as what was deleted or whether the tests ran, so replies in Chinese are something you turn on yourself.
- If Claude still writes its final answer in Chinese, the plugin has it rewrite the answer once in your language. The first Chinese answer stays on screen, followed by an English notice starting with `Stop hook error:` and the rewritten answer. `error` is Claude Code's label, not a real error.
- If your prompt contains `中文` or `汉语`, a Chinese answer is not rewritten.
- If your prompt names a reply language, Claude follows the prompt over the setting.
- For a prompt that contains only quoted or pasted Chinese, Claude replies in the language of the words you wrote yourself. A prompt with Chinese words mixed into English may also get an English reply.
- The setting does not apply to work output. For example, if you ask `用中文写注释` (write the comments in Chinese), the comments are in Chinese even when replies are in English.

To get replies in Chinese when you write in Chinese, add the following to `~/.claude/settings.json`.

```json
{
  "env": {
    "CHINESE_PROOFREAD_CHAT_LANG": "prompt"
  }
}
```

## Learning level

`CHINESE_PROOFREAD_LEVEL` decides what gets fixed and how detailed the explanations are.

| Value | What gets fixed | Explanations |
|---|---|---|
| `beginner` | Same as `intermediate`. | One line per reason, with the name of the grammar point and a short example. |
| `intermediate` (default) | Only expressions that are wrong or that a native speaker would find awkward. | One short line per reason. |
| `advanced` | Everything `intermediate` fixes, plus tone or formality that clashes within a sentence even when the grammar is correct. | One short line per reason, and no lines about parts left unchanged. |

- Every level adds Pinyin to the words in the explanations.
- `advanced` keeps the tone of the whole sentence. For example, it does not turn a colloquial sentence into a written one. It only matches a clashing part, like `麻烦您…搞一下`, to the rest of the sentence. It does not fix something only because a more natural or shorter expression exists.
- Any other value works as `intermediate`. HSK levels are not accepted.

For example, to get corrections at the advanced level, add the following to `~/.claude/settings.json`.

```json
{
  "env": {
    "CHINESE_PROOFREAD_LEVEL": "advanced"
  }
}
```

## Regional standard

`CHINESE_PROOFREAD_REGION` decides which region's Chinese the corrections follow.

| Value | Vocabulary | Character forms | Pronunciation |
|---|---|---|---|
| `mainland` (default) | Corrects toward mainland vocabulary. | Keeps the simplified or traditional characters you wrote. | Uses mainland pronunciation. |
| `taiwan` | Changes mainland words (for example `软件`, `视频`, `默认`) to Taiwanese ones (`軟體`, `影片`, `預設`). | Changes every simplified character to traditional. | Uses the pronunciation in the Taiwan Ministry of Education's 《重編國語辭典修訂本》. |

- With `taiwan`, a proofreading block appears even for a sentence whose only problem is simplified characters. The change from simplified to traditional is summarized in one explanation line instead of listing each character.
- With `taiwan`, characters that have two forms in common use in Taiwan (for example `台` and `臺`) keep the form you wrote.
- No dictionary is looked up during proofreading. The pronunciation standard is only written in the proofreading rules, so the model may sometimes use mainland pronunciation.
- Any other value works as `mainland`.

## Pronunciation notation

`CHINESE_PROOFREAD_PHONETIC` decides the script used for the pronunciation after each Chinese word in the explanations. Which pronunciation is written follows the [Regional standard](#regional-standard).

| Value | Notation | Example |
|---|---|---|
| `pinyin` (default) | Hanyu Pinyin with tone marks | `运行得更快(yùnxíng de gèng kuài)` |
| `zhuyin` | Zhuyin | `运行得更快(ㄩㄣˋ ㄒㄧㄥˊ ˙ㄉㄜ ㄍㄥˋ ㄎㄨㄞˋ)` |

- The proofreading model always writes Pinyin, and with `zhuyin` the proofreading process converts it to Zhuyin. So this setting does not change the corrections or the cost.
- Zhuyin separates every syllable with a space, unlike Pinyin, which separates words.
- Parts inside the parentheses that are not Pinyin (for example identifiers, English words, or glosses) stay as they are.
- It is independent of the region, so you can use Zhuyin with `mainland`. Any other value works as `pinyin`.

For example, to follow the Taiwanese standard and get the pronunciation in Zhuyin, add the following to `~/.claude/settings.json`.

```json
{
  "env": {
    "CHINESE_PROOFREAD_REGION": "taiwan",
    "CHINESE_PROOFREAD_PHONETIC": "zhuyin"
  }
}
```

## Changing the explanation language

- The explanation language comes from `CHINESE_PROOFREAD_LANG`, then the language saved with `/chinese-proofread:language`, then the default, `English`. If you set the environment variable, the command does not change the behavior, and its output says that the environment variable takes priority.
- The language saved with `/chinese-proofread:language` is written to `~/.claude/chinese-proofread/state.json`. It applies from your next input with no restart and stays after a restart.
- A language name may contain only letters, spaces, and hyphens, up to 30 characters. The first letter is saved in upper case (for example `korean` → `Korean`).
- `CHINESE_PROOFREAD_LEVEL`, `CHINESE_PROOFREAD_REGION`, and `CHINESE_PROOFREAD_PHONETIC` are read in the same order. No command saves them to `state.json` yet, so set them as environment variables.
- The command runs only when you type it yourself.

## Turning proofreading on and off

- The state you set with `/chinese-proofread:toggle` is saved in `~/.claude/chinese-proofread/state.json`, so it stays after you restart Claude Code.
- The command runs only when you type it yourself. Claude does not turn proofreading on or off on its own.

### Always off in a project

To keep proofreading off in one project, such as a repository of Chinese documents, add the following to that project's `.claude/settings.json`.

```json
{
  "env": {
    "CHINESE_PROOFREAD_ENABLED": "0"
  }
}
```

- With this variable set, proofreading is off even if you turned it on with `/chinese-proofread:toggle on`. `status` also tells you that the environment variable turned it off.
- To keep it off in every project, add the same lines to `~/.claude/settings.json`. To turn it off for a while, `/chinese-proofread:toggle off` is easier than the environment variable.

## Proofreading history

Results that had something to fix are added one per line to monthly files (`2026-11.jsonl`) in `~/.claude/chinese-proofread/history/`. The month follows the same local time as `time`. The files do not separate projects or sessions and are never created inside a repository.

```json
{"v": 1, "time": "2026-11-01T12:34:56+09:00", "lang": "English", "block": "📝 中文校对\n原文: 让他更快\n修正: 让它更快\nExplanation:\n- Use 它(tā) instead of 他(tā) to refer to a thing.\n---"}
```

| Field | Description |
|---|---|
| `v` | Version of the record format. |
| `time` | When the proofreading finished. |
| `lang` | Language of the explanations. |
| `block` | The proofreading block shown on screen. |

- `✅` lines and failed proofreading are not recorded.
- The full prompt is not recorded. The `原文` line, however, contains the sentence you wrote as it is.
- The files are never deleted automatically. To remove old records, delete the file for that month. To remove all of them, delete the `history` folder.
- If recording fails, the result is still shown.

### Summarizing the history

`/chinese-proofread:history [days|all]` reads the explanation lines of the history and shows the following. Without an argument it reads the last 7 days.

- The period, the number of proofreadings, and the number of points: each explanation line counts as one point.
- Points by type: another language used in place of Chinese, word choice, sentence structure, punctuation, and typos.
- Frequent patterns: up to three patterns in word choice and sentence structure that share a cause.
- Expressions to learn: up to ten Chinese expressions for words you wrote in English or Korean.

The summary has these limits.

- The model of the current conversation writes the summary, so it uses tokens, and the explanation lines it reads stay in the conversation. It reads up to 24,000 bytes of the most recent records, usually 40 to 50 proofreadings. If the period has more, it tells you how many it used.
- A script counts the proofreadings and points, but the model sorts the types and patterns, so they can differ a little from run to run. A change in the counts does not mean your Chinese changed.
- The summary is written in the reply language. The model also translates the type names into that language, so they may differ slightly from the names above.
- Records from before you changed the explanation language are read too. Chinese expressions and Pinyin are shown as recorded, and the rest of the explanation is translated into the reply language. The original word you wrote in place of Chinese is shown in the language of the record.
- The history builds up from development prompts, so the summary is full of development terms and work expressions.

## When proofreading cannot run

- `python3` is tested on Python 3.9 and 3.14. Without `python3`, proofreading does not work and a `python3: not found` hook error appears when you send a prompt and when a reply ends. The work you asked for goes on as usual.
- Proofreading runs through `claude -p`, started by the hook. If it cannot run, the work goes on and a `⚠️ 中文校对: proofreading failed (...)` line gives the reason.

## Other limitations

The [Good to know section of the README](../README.md#good-to-know) lists the limitations you are most likely to meet. This section covers the rest.

### Detection and proofreading

- A Japanese sentence written only in kanji, with no kana, may be detected as Chinese.
- The proofreading agent decides whether Chinese was written by you or quoted. When it is wrong, it may proofread quoted Chinese or miss a word you wrote.
- The content of the explanations is not verified by the evaluation, so an explanation can be wrong. The regular expression graders check only the format.

### Language

- The plugin, not the model, adds the label above the explanations and the text of the `✅` line. They exist only in Korean (`설명:`, `자연스럽습니다.`) and English (`Explanation:`, `Looks natural.`). With `CHINESE_PROOFREAD_LANG` set to another language, there is no label and the `✅` line is just `📝 中文校对: ✅`. The explanations follow the English examples, written in the language you set.
- With an explanation language other than Korean or English, some Korean may remain in the explanations. The proofreading rules are written in Korean, and the model seems to copy their sentences. Measured before the examples were split by language, Hangul remained in all 10 runs in Japanese and in 4 of 6 runs in French for a sentence with an English word such as `function`. These languages were not measured again after the split.
- The reply language depends on Claude following the instruction. The plugin has Claude rewrite only a final answer that is mostly Chinese, once. So anything Claude first wrote in Chinese stays on screen, and the rewrite costs one more reply. Progress messages during the work are not rewritten.
- If you ask for Chinese text without writing `中文` or `汉语` (for example `帮我写一句生日祝福的话`, write me a birthday wish), the answer is rewritten in your language. The first Chinese text stays on screen.
