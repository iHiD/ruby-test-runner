# Errors (`programs.structured_errors`)

When the program has a syntax error, raises an exception or is stopped for running too long, `RunProgram` sends an `error_raised` event.
Its fields are:

| Field | Value |
|---|---|
| Kind | `syntax`, `runtime` or `timeout` |
| Line | The line of the student's file, counted from 1, or empty when no line of that file was running |
| Type | The exception's class name, or empty for a timeout |
| Message | The error's message alone, with no file name or position in it, or empty for a timeout |

After those come pairs of fields, a name and then its value:

| Name | Sent for | Value |
|---|---|---|
| `file` | Every error | The student's file, relative to the folder that was run |
| `start_column` | `syntax`, and `runtime` where Ruby can tell | The column, counted from 1 |
| `end_line`, `end_column` | The same errors as `start_column` | The end of the error's span, where the end column is just after the last character |
| `raw` | `syntax` and `runtime` | The text Ruby prints, which still goes to the error output |

For an exception, an `error_frame_added` event follows for each place in the student's file that was running, innermost first.
Its fields are the line, the file and the method's name, which is empty at the top level.

```
@error_raised	runtime	4	ZeroDivisionError	divided by 0	file	main.rb	start_column	9	end_line	4	end_column	10	raw	...
@error_frame_added	4	main.rb	average
@error_frame_added	8	main.rb	
```

The caller stops a program by sending it `TERM`, and `RunProgram` then sends an error with the kind `timeout` and the line the program was on:

```
@error_raised	timeout	4			file	main.rb
```

After a syntax error or an exception the program exits with code 1.

A program that calls `exit`, or that the library stops after a failed call, sends no error.
