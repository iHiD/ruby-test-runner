# Output (`programs.stdout_per_line`)

For each write to `$stdout`, `RunProgram` sends a `stdout_written` event.
Its fields are the line of the student's file that printed it and the text.
The line is empty when the write didn't come from that file.
The caller then knows which calls each piece of output came between.
The text still goes to the program's output.

```
move	3
@stdout_written	4	Turning\n
turn_left	5
```
