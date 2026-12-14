# The maze lib a student requires. It tracks where the character is, stops the
# program on an illegal move, and writes each command to a file for the browser.
require "json"

module Maze
  DIRECTIONS = %w[up right down left].freeze
  STEPS = { "up" => [-1, 0], "right" => [0, 1], "down" => [1, 0], "left" => [0, -1] }.freeze
  BLOCKERS = { 1 => "hit_wall", 4 => "walked_into_fire", 5 => "walked_into_poop" }.freeze

  setup = JSON.parse(File.read(ENV.fetch("PROJECT_SCENARIO_FILE")))
  @grid = setup["grid"]
  @row = setup["row"]
  @col = setup["col"]
  @direction = setup["direction"]
  @commands = File.open(ENV.fetch("PROJECT_COMMANDS_FILE"), "a")
  @commands.sync = true

  def self.move(line)
    row = @row + STEPS[@direction][0]
    col = @col + STEPS[@direction][1]
    record("move", line, error_at(row, col))
    @row = row
    @col = col
  end

  def self.error_at(row, col)
    return "fell_off_edge" if row.negative? || col.negative? || row >= @grid.size || col >= @grid[0].size

    BLOCKERS[@grid[row][col]]
  end

  def self.turn(name, by, line)
    record(name, line)
    @direction = DIRECTIONS[(DIRECTIONS.index(@direction) + by) % 4]
  end

  def self.record(name, line, error = nil)
    @commands.puts(JSON.generate({ name: name, line: line, error: error }.compact))
    exit 1 if error
  end
end

def move = Maze.move(caller_locations(1, 1).first.lineno)
def turn_left = Maze.turn("turn_left", -1, caller_locations(1, 1).first.lineno)
def turn_right = Maze.turn("turn_right", 1, caller_locations(1, 1).first.lineno)
