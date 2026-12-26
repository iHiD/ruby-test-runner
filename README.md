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
  "tests": ["results_per_test", "stdout", "stdout_per_test"],
  "programs": []
}
```

`tests` lists what the runner can do when it runs tests, and `programs` lists what it can do when it runs a program.

| Feature | Meaning |
|---|---|
| `tests.results_per_test` | `results.json` has a result for each test, with its name, code, status and message |
| `tests.stdout` | `results.json` has a top-level `stdout` with everything the code printed during the run, in the order it was printed |
| `tests.stdout_per_test` | Each test's result has an `output` with what the code printed while that test ran |

Printing means writing to `$stdout`, with `puts`, `print`, `p`, `pp`, `printf` or `$stdout.write`, or passing something to the runner's own `debug` method.
The top-level `stdout` also holds what is printed while a file loads, before any test starts.
Each test's `output` is cut at 500 characters, and so is the top-level `stdout`.
A run that prints nothing has no `stdout` key, and a test that prints nothing has no `output` key.
Output written to the `STDOUT` constant, to standard error or by a child process is left out of both.

`TestRunner::ListFeatures` builds the object.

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
