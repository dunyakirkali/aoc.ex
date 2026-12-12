defmodule Day12Test do
  use ExUnit.Case
  doctest Aoc.Day12

  test "Part 1" do
    input = Aoc.Day12.input("priv/day12/input.txt")
    assert Aoc.Day12.part1(input) == 960_306_442_706_122
  end

  test "Part 1 with fewer expansions" do
    input = Aoc.Day12.input("priv/day12/example.txt")
    assert Aoc.Day12.part1(input, 0) == 40
    assert Aoc.Day12.part1(input, 1) == 222
  end

  #   test "Part 2" do
  #     input = Aoc.Day12.input("priv/day12/input.txt")
  #     assert Aoc.Day12.part2(input) == 134_650_287_810_228
  #   end
end
