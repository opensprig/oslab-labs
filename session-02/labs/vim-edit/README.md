# Guided exercise: vim-edit

**Goal:** edit a small configuration file with Vim: change values, search and replace, delete and add lines, and create a new file.

**Run on:** `servera` (log in from workstation with `ssh student@servera`).

## Prepare
On workstation: `oslab start vim-edit`

Tip: if you have never used Vim, run `vimtutor` first (about 30 minutes). Install it with `sudo dnf install vim-enhanced` if it is missing.

## Tasks
The file `~/vimlab/app.conf` was created for you. Open it with `vim ~/vimlab/app.conf`.

1. Change the line `port=8080` so that it reads `port=9090`.
2. Use a substitute command to change `mode=testing` to `mode=production`.
3. Use one command to replace every `demo` in the file with `shop`.
4. Delete the line `debug=true`.
5. Change `owner=nobody` to `owner=student`.
6. Add a last line: `# reviewed by student`
7. Save the file and quit.
8. Create a new file `~/vimlab/todo.txt` with Vim. Write three lines: `buy milk`, `call mom`, `learn vim`. Save and quit.
9. Open `todo.txt` again, copy the line `learn vim` with `yy` and paste it with `p` so it appears twice. Save and quit.

## Useful keys
| Key | Action |
|---|---|
| `i`, `a`, `o` | insert before, insert after, open a new line below |
| `Esc` | return to command mode |
| `x`, `dd`, `yy`, `p` | delete character, delete line, copy line, paste |
| `/text`, `n` | search, next match |
| `:%s/old/new/g` | replace everywhere |
| `:wq`, `:q!` | save and quit, quit without saving |
| `u` | undo |

## Check and clean up
`oslab grade vim-edit` checks your result. Compare with `solution.sh` if you get stuck.
When you are done: `oslab finish vim-edit`
