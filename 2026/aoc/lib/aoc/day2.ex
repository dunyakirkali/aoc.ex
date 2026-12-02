defmodule Aoc.Day2 do
  @doc """
      iex> "priv/day2/example.txt" |> Aoc.Day2.input() |> Aoc.Day2.part1()
      16

      iex> "priv/day2/example2.txt" |> Aoc.Day2.input() |> Aoc.Day2.part1()
      11

      iex> "priv/day2/example3.txt" |> Aoc.Day2.input() |> Aoc.Day2.part1()
      30
  """
  def part1(program) do
    colors =
      ["r", "o", "y", "g", "b", "v"]
      |> Enum.with_index()
      |> Map.new()

    program
    |> Enum.reduce({0, 0}, fn color, {dist, index} ->
      next_index = next_index(index, Map.get(colors, color))
      {dist + (next_index - index), next_index}
    end)
    |> elem(0)
  end

  @doc """
      iex> "priv/day2/example4.txt" |> Aoc.Day2.input() |> Aoc.Day2.part2()
      32

      iex> "priv/day2/example5.txt" |> Aoc.Day2.input() |> Aoc.Day2.part2()
      33
  """
  def part2(program) do
    step(program, [], 0)
  end

  defp step([], collected, _index), do: collected |> Enum.reverse() |> part1()

  defp step(rest, collected, index) do
    colors =
      ["r", "o", "y", "g", "b", "v"]
      |> Enum.with_index()
      |> Map.new()

    [{k, v} | t] =
      rest
      |> Enum.map(fn p ->
        {p, next_index(0, Map.get(colors, p))}
      end)
      |> Enum.sort_by(fn {_k, v} -> v end, :desc)

    step(t |> Enum.map(fn {k, _v} -> k end), [k | collected], index + v)
  end

  defp next_index(index, position) when index < position, do: position
  defp next_index(index, position), do: next_index(index, position + 6)

  def input(filename) do
    filename
    |> File.read!()
    |> String.trim()
    |> String.graphemes()
  end
end
