defmodule Aoc.Day5 do
  @moduledoc "Finds displays reachable by calculator button presses."

  @doc """
      iex> "priv/day5/example.txt" |> Aoc.Day5.input() |> Aoc.Day5.part1()
      4268
  """
  def part1(actions) do
    values =
      for count <- 0..3,
          combination <- SComb.combinations_with_replacement(actions, count),
          presses <- SComb.permutations(combination),
          uniq: true do
        Enum.reduce(presses, 0, fn button, display -> press(display, button) end)
      end

    Enum.sum(values)
  end

  @doc """
      iex> "priv/day5/example.txt" |> Aoc.Day5.input() |> Aoc.Day5.part2()
      35332647
  """
  def part2(actions) do
    start = MapSet.new([0])
    start |> reachable(start, actions) |> Enum.sum()
  end

  defp reachable(frontier, seen, actions) do
    next_frontier =
      for display <- frontier,
          button <- actions,
          next = press(display, button),
          next <= 9999,
          not MapSet.member?(seen, next),
          into: MapSet.new(),
          do: next

    if MapSet.size(next_frontier) == 0 do
      seen
    else
      reachable(next_frontier, MapSet.union(seen, next_frontier), actions)
    end
  end

  def press(number, <<"[", digit, "]">>) when digit in ?0..?9, do: number * 10 + (digit - ?0)

  def press(number, <<"[*", digit, "]">>) when digit in ?0..?9, do: number * (digit - ?0)

  def press(number, <<"[", from, "->", to, "]">>) when from in ?0..?9 and to in ?0..?9 do
    number
    |> Integer.to_string()
    |> String.replace(<<from>>, <<to>>)
    |> String.to_integer()
  end

  def press(number, "[/2]"), do: div(number, 2)
  def press(number, "[oct]"), do: number |> Integer.to_string(8) |> String.to_integer()
  def press(number, "[bksp]"), do: div(number, 10)
  def press(number, _action), do: number

  def input(filename) do
    filename
    |> File.read!()
    |> String.split()
  end
end
