# Exercism's Ruby test runner

![Tests](https://github.com/exercism/ruby-test-runner/workflows/Tests/badge.svg)

This is Exercism's test runnner for the Ruby track.

It is run with `./bin/run.sh $EXERCISE $PATH_TO_FILES $PATH_FOR_OUTPUT` read the source code from `$PATH_TO_FILES` and write a JSON file with the test results to to `$PATH_FOR_OUTPUT`.

For example:

```bash
./bin/run.sh two-fer ~/solution-238382y7sds7fsadfasj23j/ ~/solution-238382y7sds7fsadfasj23j/output
```

## Features

`results.json` has a `features` object, which lists what this runner can do.
It is the same in every result, and takes the place of the `version` key, which the file no longer has.

```json
"features": {
  "tests": ["results_per_test"],
  "programs": ["stdout"]
}
```

`tests` lists what the runner can do when it runs tests, and `programs` lists what it can do when it runs a program.

| Feature | Meaning |
|---|---|
| `tests.results_per_test` | `results.json` has a result for each test, with its name, code, status, message and output |
| `programs.stdout` | What a program prints reaches the caller untouched, on the program's standard output |

Each further feature of a program run has its own page in [docs/programs](docs/programs), named after the feature.
The `programs` list holds `stdout` and one name for each of those pages.

`TestRunner::ListFeatures` builds the object.

## Running a program

The runner can also run a student's program once, connected to a caller on the other end of two named pipes.
The program calls functions from a small library, each call goes to the caller over one pipe, and the reply comes back over the other.
The caller decides what each call does.

`./bin/run-program.sh $PATH_TO_FILES` runs `main.rb` in `$PATH_TO_FILES`.
The caller sets two environment variables before it starts the script:

- `INTEROP_CALLS` is the path of the pipe to which the program writes its calls.
- `INTEROP_REPLIES` is the path of the pipe from which the program reads the reply to each call.

The script runs the program with `TestRunner::RunProgram`.
The program's output, error output and exit code are the same as with `ruby main.rb`.

`RunProgram` can also send events to the caller on the calls pipe.
An event is one line of fields with a tab between each: `@` and the event's name, then the event's own fields.
Inside a field, a tab is written `\t`, a new line `\n`, a carriage return `\r` and a backslash `\\`.
An event gets no reply.
Events and calls share one pipe, so the caller reads them in the order they happened.

It sends one event before the program starts, which names every feature of the runner as its group, a dot and its name:

```
@launched	tests.results_per_test	programs.stdout
```

[test/fixtures/program_maze/input](test/fixtures/program_maze/input) holds an example: a maze library (its functions are called as `Maze.move`), the Ruby layer that sends its calls, and a solution.
The library and that layer come from the caller's side, and are only here for the tests.
[test/fake_caller.rb](test/fake_caller.rb) stands in for the caller in the tests.

## Running the tests

Before running the tests, first install the dependencies:

```bash
bundle config set --local with 'test'
bundle install
```

Then, in [test/test_helper.rb](test/test_helper.rb),
comment the "Production command" `system(…)` out
and uncomment either of the "Testing commands".

Lastly, run the following command to run the tests:

```bash
bundle exec rake test
```
