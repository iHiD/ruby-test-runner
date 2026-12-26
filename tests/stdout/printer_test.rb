require 'minitest/autorun'
require_relative 'printer'

class PrinterTest < Minitest::Test
  def test_printing
    assert_equal "hello", Printer.print_all("hello")
  end

  def test_no_printing
    assert_equal 2, 1 + 1
  end

  def test_printing_before_a_failure
    puts "Before the failure"
    assert_equal 1, 2
  end

  def test_assert_output
    assert_output("puts hi\nprint hi\nprintf hi\nwrite hi\n{pp: \"hi\"}\n\"hi\"\n") { Printer.print_all("hi") }
  end

  def test_printing_elsewhere
    assert_equal :done, Printer.print_elsewhere
  end

  def test_long_output
    puts "a" * 600
  end
end
