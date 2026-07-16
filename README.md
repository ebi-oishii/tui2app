# tui2app

Turn any TUI/CLI program into a real macOS desktop app — with its own Dock icon, window identity, and title — **hosted by your own terminal emulator** (Ghostty), not a bundled knock-off.

```sh
./tui2app --name Lazygit --command "$(command -v lazygit)" --emoji 🐙
./tui2app --name K9s     --command "$(command -v k9s)"     --icon ./k9s.png --on-exit prompt
./tui2app --name Btop    --command "$(command -v btop)"    --emoji 📈 --terminal wezterm
```

Each invocation generates `/Applications/<Name>.app`. Click it in the Dock and your TUI opens in a dedicated window — GPU rendering, your fonts, your theme, because it *is* your terminal.

## Why

TUIs are great apps trapped behind a `$ command`. macOS gives real apps a Dock tile, Spotlight entry, Cmd+Tab identity, and muscle memory. Existing wrappers embed their own terminal emulator, which never renders as well as the one you actually use. tui2app instead gives your daily terminal a second identity per tool.

## Requirements

- macOS (tested on Apple Silicon, macOS 26)
- [Ghostty](https://ghostty.org) for the default mode (or iTerm2 / WezTerm / Terminal.app for light mode)
- Xcode Command Line Tools (`xcode-select --install`) — `cc` and `swift` are used at build time

## Options

| flag | meaning |
|---|---|
| `--name <Name>` | (required) app name → `/Applications/<Name>.app` |
| `--command <cmd>` | (required) command line to run (evaluated by zsh) |
| `--icon <png>` | icon source image (square PNG; converted to a macOS squircle) |
| `--emoji <emoji>` | generate the icon from an emoji instead |
| `--terminal <t>` | `ghostty` (default) / `iterm2` / `wezterm` / `terminal` |
| `--on-exit <mode>` | `close` (default) or `prompt` (offer restart when the command exits) |
| `--runner <script>` | advanced: your own runner script (see below) |
| `--title <text>` | window title (default: `<emoji> <name>`) |
| `--bundle-id <id>` | bundle identifier (default: `local.tui2app.<slug>`) |

## Modes

**ghostty (default)** — duplicates Ghostty.app under a new bundle ID. The app is fully independent in the Dock: its own icon even while running, no interference with your real Ghostty's pinned tile. When Ghostty updates, the app detects it at next launch and rebuilds itself automatically. Costs a ~60MB copy per app.

**iterm2 / wezterm / terminal** — a lightweight launcher that opens your TUI in the chosen terminal. No copy, update-proof, but the window carries that terminal's Dock identity (your icon lives on the launcher tile only). First click asks for an Automation permission once.

## Custom runners

`--on-exit prompt` covers most tools. For session-based TUIs (tmux, zellij, [herdr](https://herdr.dev)) you can supply `--runner your-loop.sh` — a self-contained script the window executes; when it exits the window closes. See [herdr-shortcut](https://github.com/ebi-oishii/herdr-shortcut) (the project tui2app was extracted from) for a real example: its runner shows a session picker on detach.

## How it works (the macOS landmines this navigates)

1. Ghostty 1.3 shows an unsuppressible confirmation dialog for commands passed via `-e` — but trusts commands from config files, so the app injects a private config with `--config-default-files=false --config-file=...`
2. Dock identity cannot be separated within one bundle ID — AppKit's check-in rewrites the LaunchServices record — so the ghostty mode duplicates the bundle and rewrites `CFBundleIdentifier`
3. Editing `Info.plist` invalidates the Mach-O signature (it embeds the plist hash) — everything is re-signed ad-hoc
4. launchd refuses to spawn a signed bundle whose main executable is a shell script — a tiny C stub execs the bundled ghostty
5. Builds go to a staging directory and swap in at the end, so a failed (auto-)rebuild never leaves you without a working app
6. Ghostty persists custom Dock icons in `defaults` (`CustomGhosttyIcon2`) — per-app bundle IDs keep them isolated

## Uninstall

```sh
rm -rf "/Applications/<Name>.app"
defaults delete local.tui2app.<slug> 2>/dev/null; killall Dock
```

## 日本語での概要

TUI/CLI プログラムを、専用の Dock アイコン・ウィンドウ識別・タイトルを持つ本物の macOS アプリにするツール。内蔵ターミナル方式のラッパーと違い、**普段使いのターミナル（Ghostty）がそのままホストになる**ので、描画品質・フォント・テーマが日常と同じ。デフォルトの ghostty モードは Ghostty.app を別バンドル ID で複製する方式（Ghostty 更新には次回起動時に自動追従）、iterm2/wezterm/terminal モードは複製なしの軽量ランチャー。[herdr-shortcut](https://github.com/ebi-oishii/herdr-shortcut) から汎用部分を切り出したプロジェクト。

## License

MIT. Ghostty belongs to the Ghostty project; the apps you generate are for your own machine (the ghostty mode makes a locally re-signed copy, which is not redistributable).
