defmodule Day11Test do
  use ExUnit.Case
  doctest Aoc.Day11

  test "Part 1" do
    input = Aoc.Day11.input("priv/day11/input.txt")
    assert Aoc.Day11.part1(input) == 15_206_733
  end

  test "Part 2" do
    input = Aoc.Day11.input("priv/day11/input.txt")
    assert Aoc.Day11.part2(input) == 134_650_287_810_228
  end
end
