defmodule Day8Test do
  use ExUnit.Case
  doctest Aoc.Day8

  test "Part 1" do
    input = Aoc.Day8.input("priv/day8/input.txt")
    assert Aoc.Day8.part1(input) == "ftqkwftssqccqspt"
  end

  test "Part 2" do
    input = Aoc.Day8.input("priv/day8/input.txt")
    assert Aoc.Day8.part2(input) == "qspfwkfcqspkwtfc"
  end
end
