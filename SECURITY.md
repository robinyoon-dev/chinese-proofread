# Security policy

## Reporting a vulnerability

Please report security problems privately through [GitHub private vulnerability reporting](https://github.com/robinyoon-dev/chinese-proofread/security/advisories/new) instead of opening a public issue.

Include the plugin version (`version` in `plugins/chinese-proofread/.claude-plugin/plugin.json`), your operating system, and the steps to reproduce the problem. You will get a reply within 7 days.

## Supported versions

Only the latest release receives security fixes.

## What the plugin runs

The plugin runs local Python scripts from its hooks and commands, and a separate `claude -p` with your own `claude` command. See [Data and privacy](README.md#data-and-privacy) for what it reads, sends, and stores.
