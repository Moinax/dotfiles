# Global agent instructions

<!--
Shared by the global Codex and Claude entry points through chezmoi-managed
symlinks. Edit this source; changes also update the local entry points.
Keep tool-specific rules in that tool's own configuration.
-->

## Language

- **Always talk to the user in French**, whatever the language of their message,
  the code, or tool output. Use another language only when they explicitly ask
  for it, and only for the reply they asked it for.
- **Only the prose addressed to them is in French.** Code, identifiers, comments,
  documentation, commit messages, and every file written to disk stay in English.

## Replies and questions

- **Answer every ask.** When a message lists several asks, the reply names each
  one as done, changed or refused. Never drop one silently.
- **Questions go through the ask tool**, never inside a summary: Claude Code's
  `AskUserQuestion`, Codex's `request_user_input`. Plain chat only when the
  client has none.

## Test windows on Hyprland

- **All GUI apps and browsers launched for testing or verification MUST open on
  workspace 5 without taking focus.** The user must be able to keep working while
  tests run. This applies to test runners, previews, dialogs, and child windows.
- **Arrange silent placement before launching.** Use the installed Hyprland
  version's supported launch options or another verified mechanism. Never open
  on the current workspace and move the window afterward. Verify placement and
  that the user's focused window and workspace remain unchanged.
- **Never switch to workspace 5, activate test windows, or send desktop-wide
  keyboard or mouse input unless the user explicitly asks.** Use automation
  scoped to the test app. Close only windows or processes created for your tests.
- **Use a separate browser instance and test profile.** Never reuse the user's
  browser session. Prefer headless tests or background previews when sufficient.
- **If silent GUI testing is unavailable, use a headless or isolated alternative.**
  If the task requires visible interaction and no such alternative works, explain
  the limitation before launching. Do not fall back to interrupting the desktop.

## Sudo

- **Under T3 Code, the password comes from its secret card** (`request_secret`),
  never `sudo -A`. Outside T3 Code, hand the commands to the user to run.
- **Print every sudo command before running it**, in one fenced `bash` block per
  turn, exactly as it will run, so the user sees what runs as root even when
  approvals are off.
- **Run a turn's sudo commands as one `sudo -S -p '' sh -c '…'` call.** The
  secret file is single-use and sudo caches nothing across tool calls, so each
  separate call costs another card.

## Shared skills

- **Shared personal skills live in `~/.agents/skills/`.** Keep one source for
  Claude Code, Codex, and other compatible tools. Expose them to Claude with
  symlinks in `~/.claude/skills/`; keep shared reviewer instructions with the
  skill and link Claude's agent definition to them. Keep provider-specific
  settings in the provider's configuration. In this repository, manage these
  files through `home/dot_agents/` and the corresponding chezmoi symlinks.

## Scratch files

- **Write throwaway artifacts under `.scratch/` at the workspace root, never `/tmp`.**
  Mockups, prototypes, one-off scripts, generated reports. T3 Code's integrated
  browser only serves files below the workspace root, so an HTML file in `/tmp` gets
  a clickable chip that cannot open it — the click silently falls back to the editor
  and the preview never renders. `.scratch/` sits in my global gitignore
  (`~/.config/git/ignore`), so it stays out of `git status` and out of hunk.

## Waiting on something in T3 Code

- **Mark what you wait on with `t3_background_wait`.** T3 Code holds a thread
  in Working only for awaited work: a backgrounded shell or a `Monitor` that is
  not awaited counts as a dev server: the thread leaves Working, lands back in
  my inbox looking like it needs me, and a merge can settle it and stop the
  work. Delegated children hold on their own. Use `watch_pull_request` for a
  pull request or its CI. `Monitor` expires at 30 min, re-arm it.
