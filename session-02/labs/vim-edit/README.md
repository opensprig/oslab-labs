# Guided exercise: vim-edit

## Outcomes
- Open, edit, save and quit a file in Vim and switch between its modes.
- Use search and replace, delete and copy lines, and create a new file.

**Run on:** `servera`.

If you have never used Vim, run `vimtutor` first (about 30 minutes). Install it with `sudo dnf install vim-enhanced` if it is missing.

## Before you begin
On **workstation** as `student`:
```
[student@workstation ~]$ oslab start vim-edit
[student@workstation ~]$ ssh servera
[student@servera ~]$ cat ~/vimlab/app.conf
# application settings
name=demo
port=8080
mode=testing
debug=true
owner=nobody
title=demo portal
```
Remember: Vim starts in **normal mode**. Press `i` to type text and `Esc` to return to normal mode. Lost? Press `Esc` twice.

## Instructions
Open the file: `vim ~/vimlab/app.conf`. After each change you can run `:w` to save.

| Step | Do this in Vim | Keys |
|---|---|---|
| 1 Change the port to 9090 | Search for the old value, then change that word | `/8080` Enter, then `cw`, type `9090`, `Esc` |
| 2 mode=production | Substitute on that line | `/mode` Enter, then `:s/testing/production/` Enter |
| 3 Replace every demo with shop | One command for the whole file | `:%s/demo/shop/g` Enter |
| 4 Delete the debug line | Go to the line and delete it | `/debug` Enter, `dd` |
| 5 owner=student | Go to the owner line, then substitute | `/owner` Enter, then `:s/nobody/student/` Enter |
| 6 Add the last line | Go to the last line and open a new line below | `G`, `o`, type `# reviewed by student`, `Esc` |
| 7 Save and quit | | `:wq` Enter |

Prefer typing a command? `:%s/port=8080/port=9090/` Enter does step 1 in one go. Use `u` to undo a mistake.

8. Create the to-do file: `vim ~/vimlab/todo.txt`. Press `i`, type the three lines (`buy milk`, `call mom`, `learn vim`, Enter after each), press `Esc`, then `:wq` Enter.
9. Reopen it: `vim ~/vimlab/todo.txt`. Go to the line `learn vim` (`G` then `k` if there is an empty last line), press `yy` to copy it and `p` to paste it below. Save and quit with `:wq`.

## Verify your work (before grading)
```
[student@servera ~]$ cat ~/vimlab/app.conf
# application settings
name=shop
port=9090
mode=production
owner=student
title=shop portal
# reviewed by student
[student@servera ~]$ cat ~/vimlab/todo.txt
buy milk
call mom
learn vim
learn vim
```
Check each point:
- There is **no** `debug=` line and the word `demo` appears nowhere: `grep -c demo ~/vimlab/app.conf` prints `0`.
- The **last** line is the review comment: `tail -n 1 ~/vimlab/app.conf`.
- `learn vim` appears exactly twice: `grep -c 'learn vim' ~/vimlab/todo.txt` prints `2`.

| Problem | Fix |
|---|---|
| Your typing appears as commands or nothing happens | You are in normal mode. Press `i`. |
| Letters appear in the file instead of running commands | You are still in insert mode. Press `Esc`. |
| `E37: No write since last change` | Use `:wq` to save, or `:q!` to quit without saving. |
| `E486: Pattern not found` | Check spelling and capital letters. |
| Messed up | Press `u` to undo, or `:q!` and reopen the file. |

## Grade
On workstation: `oslab grade vim-edit`. Expected: `Result: 9 of 9 checks passed.`

## Finish
`oslab finish vim-edit` (on workstation).
