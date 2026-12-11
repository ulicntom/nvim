# Nvim Cheat Sheet

`Space` is the leader key: press it, then the letters one after another. Pause after `Space` and a menu of options pops up.

## Debugging (C / C++)

**Typical run:** `F9` on a line → `F5` → `F10` `F10` `F10` … → `F5` to finish → `Space d u` to close the panels.

| Key | Does |
|---|---|
| `F5` | Compile and start / continue to the next breakpoint |
| `F9` | Toggle breakpoint on this line |
| `F10` | Step over (next line) |
| `F11` | Step into the function |
| `F12` | Step out of the function |
| `Space d c` | Run to cursor |
| `Space d b` | Conditional breakpoint, e.g. `i == 500` |
| `Space d e` | Inspect what's under the cursor (or the selection) |
| `Space d w` | Add word under cursor to watches |
| `Space d m` | Memory dump |
| `Space d u` | Show / hide the panels |
| `Space d q` | Quit debugging |

No breakpoint set → it stops at the start of `main`.

### Panels

Move between windows with `Ctrl+h` `Ctrl+j` `Ctrl+k` `Ctrl+l`.

| Panel | What it's for |
|---|---|
| Left, top: scopes | Local variables, registers below them |
| Left, middle: watches | Expressions you follow |
| Left, bottom: stacks | Call stack |
| Bottom | gdb prompt and program output |

| Key in a left panel | Does |
|---|---|
| `Enter` | Expand / collapse an array or struct |
| `e` | Edit a value or a watch |
| `d` | Remove a watch |
| `o` | Jump to a stack frame |
| `i` | In watches: type a new expression, then `Enter` |

### gdb prompt (bottom panel, `i` to type)

| Command | Shows |
|---|---|
| `print v` | A variable |
| `print arr[0]@5` | 5 elements starting at `arr[0]` |
| `print/x n` | A value in hex |
| `x/16xb &arr` | 16 bytes of memory |
| `info locals` | All local variables |

### Reading input

The program runs in the source file's folder, so open the file by name. `cin` is empty in the debugger.

```cpp
std::ifstream in("input.txt");
if (!in) { std::cerr << "can't open input\n"; return 1; }
std::string line;
while (std::getline(in, line)) { }
```

## File tree

| Key | Does |
|---|---|
| `\` | Open / close the tree (from anywhere) |
| `Enter` | Open file / expand folder |
| `s` / `S` | Open in vertical / horizontal split |
| `t` | Open in a new tab |
| `a` | New file (`name/` makes a folder, `day5/day5.cpp` makes both) |
| `r` | Rename |
| `d` | Delete |
| `c` / `m` | Copy / move (asks for the destination) |
| `y` / `x` / `p` | Copy / cut / paste |
| `/` | Search in the tree |
| `H` | Show / hide hidden files |
| `z` | Collapse everything |
| `R` | Refresh |
| `?` | All keys |

### Changing the root folder

| Key | Does |
|---|---|
| `Backspace` | Up one folder |
| `.` | Make the folder under the cursor the root |
| `:cd path` | Go anywhere |
| `:cd %:h` | Folder of the current file |
| `:pwd` | Where am I? |

## Finding things

| Key | Does |
|---|---|
| `Space s f` | Find file by name |
| `Space s g` | Search text in all files |
| `Space s w` | Search the word under the cursor |
| `Space Space` | Switch between open files |
| `Space s .` | Recent files |
| `Space /` | Search in this file |
| `Space s r` | Reopen the last search |
| `Space s k` | **Search all shortcuts** |
| `Space s h` | Search help |
| `Space s n` | My nvim config files |

## Windows and tabs

| Key | Does |
|---|---|
| `Ctrl+h/j/k/l` | Move between windows |
| `:vs` / `:sp` | Split vertically / horizontally |
| `:q` | Close window |
| `Ctrl+w =` | Make windows equal size |
| `:tabnew` / `gt` | New tab / next tab |

## Editing

| Key | Does |
|---|---|
| `Space f` | Format (C, C++, Lua) |
| `gcc` / `gc` (selection) | Comment / uncomment |
| `sa` / `sd` / `sr` | Add / delete / replace surrounding quotes or brackets (`saiw"`, `sd"`, `sr"'`) |
| `Ctrl+y` | Accept completion |
| `Ctrl+n` / `Ctrl+p` | Next / previous completion |
| `Ctrl+Space` | Open completion |
| `Esc` | Clear search highlight |

## Errors and code

Needs a language server. Currently only Lua has one (`clangd` for C/C++ is off).

| Key | Does |
|---|---|
| `]d` / `[d` | Next / previous error |
| `Space q` | List errors |
| `K` | Show docs |
| `grd` / `grr` | Go to definition / references |
| `grn` | Rename symbol |
| `gra` | Code action |

## Git changes (in a git repo)

| Key | Does |
|---|---|
| `]c` / `[c` | Next / previous change |
| `Space h p` | Preview change |
| `Space h s` / `Space h r` | Stage / undo change |
| `Space h b` | Blame line |

## Config files

| File | What |
|---|---|
| `~/.config/nvim/init.lua` | Main config |
| `~/.config/nvim/lua/custom/plugins/debug.lua` | Debugger: keys, compile flags |
| `~/.config/nvim/lua/kickstart/plugins/neo-tree.lua` | File tree |
| `~/.clang-format` | C/C++ formatting |
