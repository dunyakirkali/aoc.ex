defmodule Aoc.Day1 do
  @doc """
      iex> "priv/day1/example.txt" |> Aoc.Day1.input() |> Aoc.Day1.part1()
      186276
  """
  def part1(list) do
    list
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_k, v} -> v end, :desc)
    |> Enum.take(3)
    |> Enum.map(fn {k, _v} -> k end)
    |> Enum.reduce(1, fn v, acc -> acc * v end)
  end

  @doc """
      iex> "priv/day1/example.txt" |> Aoc.Day1.input() |> Aoc.Day1.part2()
      193050
  """
  def part2(list) do
    list
    |> Enum.frequencies()
    |> Enum.sort_by(fn {_k, v} -> v end, :asc)
    |> Enum.take(3)
    |> Enum.map(fn {k, _v} -> k end)
    |> Enum.reduce(1, fn v, acc -> acc * v end)
  end

  def input(filename) do
    filename
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Stream.map(&String.to_integer/1)
  end
end
