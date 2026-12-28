# Exercism's Ruby test runner

![Tests](https://github.com/exercism/ruby-test-runner/workflows/Tests/badge.svg)

This is Exercism's test runnner for the Ruby track.

It is run with `./bin/run.sh $EXERCISE $PATH_TO_FILES $PATH_FOR_OUTPUT` read the source code from `$PATH_TO_FILES` and write a JSON file with the test results to to `$PATH_FOR_OUTPUT`.

For example:

```bash
./bin/run.sh two-fer ~/solution-238382y7sds7fsadfasj23j/ ~/solution-238382y7sds7fsadfasj23j/output
```

## Features

Every `results.json` has a `features` key, which lists the features supported by this test runner.
It takes the place of the `version` key.

```json
"features": {
  "tests": ["results_per_test", "structured_errors"]
}
```

| Feature | Meaning |
|---|---|
| `tests.results_per_test` | `results.json` has a result for each test. |
| `tests.structured_errors` | When a syntax error or an exception stops the files loading, `results.json` gives the error as data in `errors`, as well as text in `message`. |

### Structured errors

When the status is `error`, `results.json` has an `errors` list next to `message`.
For a syntax error, the list has one entry for each error Prism finds in the file.
For an exception raised while the files load, the list has one entry.

```json
"errors": [
  {
    "kind": "syntax",
    "type": "SyntaxError",
    "message": "unexpected ',', ignoring it",
    "file": "two_fer_test.rb",
    "start_line": 3,
    "start_column": 1,
    "end_line": 3,
    "end_column": 2
  }
]
```

| Key | Value |
|---|---|
| `kind` | `syntax` for a `SyntaxError`, and `runtime` for any other exception |
| `type` | The exception's class name |
| `message` | The error's message, with no file name or position in it |
| `file` | The file, relative to the solution's folder, or `null` when the error is in no file of the solution |
| `start_line` | The line, counted from 1, or `null` when the error is in no file of the solution |
| `start_column`, `end_line`, `end_column` | For a syntax error, the span of the error, counted in characters from 1, where the end column is just after the last character |
| `stack` | For an exception, each place in the solution's files that was running, innermost first, with its `file`, `start_line` and `function` (`null` at the top level of a file or class) |

Errors raised inside a test stay as text in that test's `message`.
`ExtractStructuredErrors` builds the list.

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
