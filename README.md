# todo.pl — Command-Line To-Do List Manager

A lightweight, dependency-free command-line to-do list manager written in
Perl. It lets you add, list, complete, and remove tasks directly from your
terminal, with tasks saved locally so they persist between sessions.

## Features

- **Add tasks** — quickly jot down anything you need to do
- **List tasks** — see all tasks with checkboxes showing what's done
- **Mark tasks complete** — check items off without deleting them
- **Remove tasks** — delete tasks you no longer need
- **Clear all tasks** — wipe the list and start fresh
- **Colored output** — done/removed/added tasks are color-coded in the
  terminal (automatically disabled when output isn't a terminal, e.g. when
  piping to a file)
- **No external dependencies** — uses only Perl core modules
  (`File::Spec`), so it runs anywhere Perl is installed

## Requirements

- Perl 5.20 or later
- Windows users: install [Strawberry Perl](https://strawberryperl.com/)

## Installation

1. Download `todo.pl` to a folder of your choice
2. (Optional, macOS/Linux) Make it executable:
   ```bash
   chmod +x todo.pl
   ```

## Usage

```bash
perl todo.pl add <text>     Add a new task
perl todo.pl list            List all tasks (default if no command given)
perl todo.pl done <n>        Mark task number <n> as done
perl todo.pl rm <n>          Remove task number <n>
perl todo.pl clear           Remove all tasks
perl todo.pl help            Show usage information
```

### Example

```bash
$ perl todo.pl add "Buy milk"
Added: Buy milk

$ perl todo.pl add "Write report"
Added: Write report

$ perl todo.pl list
 1. [ ] Buy milk
 2. [ ] Write report

$ perl todo.pl done 1
Marked done: Buy milk

$ perl todo.pl list
 1. [x] Buy milk
 2. [ ] Write report
```

## How it works

Tasks are stored in a plain-text file at `~/.todo.pl.tasks` (your home
directory), one task per line, in the format:

```
<done_flag><TAB><task text>
```

This makes the data easy to inspect, back up, or edit by hand if needed.

## License

Free to use, modify, and share.
