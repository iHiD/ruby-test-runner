# Exercism's Ruby test runner

![Tests](https://github.com/exercism/ruby-test-runner/workflows/Tests/badge.svg)

This is Exercism's test runnner for the Ruby track.

It is run with `./bin/run.sh $EXERCISE $PATH_TO_FILES $PATH_FOR_OUTPUT` read the source code from `$PATH_TO_FILES` and write a JSON file with the test results to to `$PATH_FOR_OUTPUT`.

For example:

```bash
./bin/run.sh two-fer ~/solution-238382y7sds7fsadfasj23j/ ~/solution-238382y7sds7fsadfasj23j/output
```

## Running a project

A project is an exercise that is written once and solved in any language.
The student's program calls functions from a small library that ships with the project (for example `move` and `turn_left` for a maze).
The library appends one JSON line per call to a file, and the website replays those calls to animate and judge the run.

`./bin/run-project.sh $PATH_TO_FILES $PATH_FOR_OUTPUT` runs the student's `main.rb` once for each file in `$PATH_TO_FILES/scenarios/*.json`, and writes `$PATH_FOR_OUTPUT/results.json`.

For each run it sets two environment variables:

- `PROJECT_SCENARIO_FILE` is the path of the scenario's JSON file, which the project's library reads.
- `PROJECT_COMMANDS_FILE` is the path of the file to which the project's library appends its JSON lines.

`results.json` looks like this:

```json
{
  "version": 1,
  "scenarios": [
    {
      "slug": "maze-1",
      "exit_code": 0,
      "timed_out": false,
      "stdout": "",
      "stderr": "",
      "commands": [
        { "name": "move", "line": 3 },
        { "name": "turn_left", "line": 4 }
      ]
    }
  ]
}
```

The runner knows nothing about any particular project.
[test/fixtures/project_maze/input](test/fixtures/project_maze/input) holds an example project: a maze library, a scenario and a solution.

To run a project in the Docker image, override the entrypoint:

```bash
docker run --rm --network none \
    --mount type=bind,src="${solution_dir}",dst=/solution \
    --mount type=bind,src="${output_dir}",dst=/output \
    --entrypoint /opt/test-runner/bin/run-project.sh \
    exercism/ruby-test-runner /solution /output
```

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
