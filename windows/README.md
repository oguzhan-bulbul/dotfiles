# VS Code + Neovim on Windows

Manual setup for a Windows machine that does not clone this repo. Download
each file from GitHub (open it, then **Raw** → Save As) and put it where the
table says. The result matches the Mac: same leader keys, same look, and the
panel keys under the same thumb: `alt+1…5` here, `cmd+1…5` on the Mac.

## 1. Install

```powershell
winget install Neovim.Neovim
```

Font: JetBrainsMono Nerd Font, from <https://www.nerdfonts.com/font-downloads>
(unzip, select the `.ttf` files, right-click → Install). Open a new
PowerShell afterwards so `nvim` is on `PATH`.

## 2. Copy the files

| Repo file | Windows location |
| --- | --- |
| `.config/nvim/init.lua` | `%LOCALAPPDATA%\nvim\init.lua` |
| `Library/Application Support/Code/User/settings.json` | `%APPDATA%\Code\User\settings.json` |
| `windows/vscode-keybindings.json` | `%APPDATA%\Code\User\keybindings.json` |

Paste the location into Explorer's address bar to open it. Only `init.lua` is
needed from the nvim config: inside VS Code it returns before any plugin loads.

`settings.json` is shared with the Mac as is. Its Mac-only paths
(`/opt/homebrew/...`, the Flutter SDK) do nothing on Windows.

## 3. Extensions

Download `windows/vscode-extensions.txt`, then in PowerShell, in that folder:

```powershell
Get-Content vscode-extensions.txt | ForEach-Object { code --install-extension $_ }
```

Delete lines you do not need at work first. The one that matters is
`asvetliakov.vscode-neovim`.

## 4. Check

Restart VS Code, open a file, press `Space f f`: the file picker opens.

If the Neovim extension says it cannot find `nvim`, add to `settings.json`:

```jsonc
"vscode-neovim.neovimExecutablePaths.win32": "C:\\Program Files\\Neovim\\bin\\nvim.exe",
```

## Differences from the Mac

On the Mac, editor shortcuts use `cmd` and never reach Neovim. On Windows they
use `ctrl`, and in normal mode the Neovim extension takes many `ctrl` keys:

- `ctrl+v` starts visual block mode. Paste with `p`.
- `ctrl+f` scrolls the page. Search with `/`, or `Space f g` across files.

Insert mode keeps the usual Windows `ctrl+c` / `ctrl+v`.

## Keeping both machines in step

The Mac files are the source. After changing them, download the changed files
again on Windows. A change made on Windows has to be carried back to the repo
by hand. `windows/vscode-keybindings.json` mirrors the Mac `keybindings.json`
with `cmd` → `alt`: change both together.

Turn VS Code Settings Sync off on the work machine (or leave Settings and
Keybindings unticked), so it does not overwrite these files.
