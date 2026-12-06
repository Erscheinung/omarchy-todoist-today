# Todoist Today for Omarchy Quattro

A theme-native Todoist day calendar for the Omarchy bar. It puts date-only
tasks in an all-day strip, lays timed tasks onto a day rail, resolves overlaps
into lanes, and follows the active Omarchy theme.

![Todoist Today panel with all-day tasks and overlapping events](preview.png)

Preview rendered from the QML calendar with sample tasks in a custom theme.
The installed widget follows your Omarchy palette.

## Install

Requires Omarchy Quattro 4.5 or newer with Qt 6.12.

```bash
omarchy plugin add https://github.com/Erscheinung/omarchy-todoist-today.git --enable
```

## Connect Todoist

Open the new bar widget and paste a
[Todoist personal API token](https://todoist.com/app/settings/integrations/developer)
into its setup card. The token is passed to the local setup helper over stdin
and stored in `~/.config/todoist/omarchy-token` with mode `600`; it is never
written inside the plugin checkout or placed in a process argument.

For terminal-only setup, run:

```bash
~/.config/omarchy/plugins/io.github.erscheinung.todoist-today/scripts/configure-token
```

Calendar dependencies are `curl` and `jq`, both included with Omarchy. Quick
Add uses Todoist's official CLI:

```bash
npm install -g @doist/todoist-cli
td auth login
```

## Use

- Left-click the widget to toggle the calendar. Horizontal bars show the task
  count and the current or next timed task. Left and right bars show a compact
  icon with the same information in its tooltip.
- Middle-click refreshes; right-click opens Todoist Today.
- Click a task to open it, or its circle to complete it.
- Click `+` in the panel to add a task with Todoist Quick Add syntax through
  the official `td` CLI. Task text is sent to the helper over stdin. Typing
  `p` suggests priorities, while `#` searches projects fetched through `td`.
  Todoist natural-language dates, recurring schedules, deadlines, reminders,
  and durations are highlighted as you type, with completions for forms such
  as `tom 14:30 for 15m` and `every day from 10 May until 20 May`. Use Up/Down
  and Tab or Enter to accept a suggestion.
- The completion circle shows a check on hover and responds with a quick press animation.
- Use `j`/`k` and Enter in the panel, or `r` (refresh), `n` (now), `o` (open), and Escape.

<details>
<summary>Quick Add preview</summary>

![Quick Add with a priority suggestion](assets/quick-add-preview.png)

</details>

The panel refreshes every five minutes and when opened after two minutes of
inactivity. Completing a recurring task advances it exactly as Todoist does.

## Remove

```bash
omarchy plugin remove io.github.erscheinung.todoist-today --yes
```

The credential is intentionally kept when the plugin is removed. To remove it
too, delete `~/.config/todoist/omarchy-token`.

## Privacy and permissions

The calendar helper makes HTTPS requests only to `api.todoist.com`. Quick Add
runs the official `td` CLI, which manages its own OAuth credential. The plugin
reads today's active tasks and project names, and sends a close request only
when you click a task's completion circle. Task contents stay in memory and
are not cached.

## Acknowledgements

[OmaTasks by crmne](https://github.com/crmne/omatasks) inspired the compact
all-day rows, priority completion rings, and proportional panel typography.
Thanks to [salmun-nister](https://github.com/salmun-nister) for fixing panel
closing through the Omarchy bar API.

The current/next task label is inspired by
[Gardy Armand's omarchy-todoist](https://github.com/xak47d/omarchy-todoist).
The secure `td` Quick Add bridge is adapted from
[David Ojeda Lopez's omarchy-todoist](https://github.com/davidojedalopez/omarchy-todoist).
Both are MIT-licensed; see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Development

```bash
omarchy plugin validate .
qmllint -I "$OMARCHY_PATH/shell" ./*.qml
omarchy-shell shell rescanPlugins && omarchy plugin list --json
for helper in scripts/todoist scripts/configure-token; do bash -n "$helper"; done
python -m py_compile scripts/quick-add
```

[GitHub Actions](https://github.com/Erscheinung/omarchy-todoist-today/actions/workflows/validate.yml) validates the manifest and helpers and lints QML against both shell versions. The live rescan requires a running Omarchy session.
A version tag matching the manifest, such as `v1.1.0`, publishes a GitHub
release after both jobs pass.
