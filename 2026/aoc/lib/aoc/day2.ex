defmodule Aoc.Day2 do
  @moduledoc "Finds the maximum click count on a color wheel."

  # Positions count forward from the starting r, whose next stop is a full lap away.
  @positions ~w(o y g b v r) |> Enum.with_index(1) |> Map.new()
  @wheel_size map_size(@positions)

  @doc """
      iex> "priv/day2/example.txt" |> Aoc.Day2.input() |> Aoc.Day2.part1()
      16

      iex> "priv/day2/example2.txt" |> Aoc.Day2.input() |> Aoc.Day2.part1()
      11

      iex> "priv/day2/example3.txt" |> Aoc.Day2.input() |> Aoc.Day2.part1()
      30
  """
  def part1(program) do
    Enum.reduce(program, 0, fn color, cursor ->
      target = position(color)
      cursor + Integer.mod(target - cursor - 1, @wheel_size) + 1
    end)
  end

  @doc """
      iex> "priv/day2/example4.txt" |> Aoc.Day2.input() |> Aoc.Day2.part2()
      32

      iex> "priv/day2/example5.txt" |> Aoc.Day2.input() |> Aoc.Day2.part2()
      33
  """
  def part2(program) do
    program
    |> Enum.sort_by(&position/1, :desc)
    |> part1()
  end

  defp position(color), do: Map.fetch!(@positions, color)

  def input(filename) do
    filename
    |> File.read!()
    |> String.trim()
    |> String.graphemes()
  end
end
