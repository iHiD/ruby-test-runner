# Lines (`programs.executed_lines`)

Before each line of the student's file runs, `RunProgram` sends a `line_started` event with that line's number.

For each local variable a line changed, it sends a `variable_changed` event.
Its fields are the line that made the change, the variable's name and its new value.
The value is the text of the variable's `inspect`, cut at 100 characters.
The changes a line made are sent before the next `line_started`.

```
@line_started	4
@variable_changed	4	steps	0
@line_started	5
move	5
@line_started	6
@variable_changed	6	steps	1
@line_started	5
move	5
```

A change is sent as soon as Ruby can know about it:

- A change made by the last line of a method is sent when the method returns, and one made by the last line of the program is sent when the program ends.
  After an error, or an `exit` with a failing status, the last line's changes are left out.
- When a method returns into a line that then sets a variable, as in `x = walk(2)` on line 3, the change comes after the method's lines and names line 3.
- A method's parameters are sent when the method is called, and name the line of its `def`.
  A block's parameters are sent each time the block runs, and name the line where the block opens.
- A block written on one line, such as `2.times { Maze.move }`, runs as part of the line that is already running, so it sends no `line_started` of its own.

After 10,000 lines `RunProgram` sends a `lines_stopped` event with the line it had reached, and stops sending lines and changes.
The program carries on, and its calls still reach the caller.
