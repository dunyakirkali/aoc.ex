defmodule Aoc.Day3 do
  @moduledoc "Counts axis-aligned and rotated squares on a lattice."

  @doc """
      iex> "priv/day3/example.txt" |> Aoc.Day3.input() |> Aoc.Day3.part1()
      5

      iex> "priv/day3/example2.txt" |> Aoc.Day3.input() |> Aoc.Day3.part2()
      1

      iex> "priv/day3/example3.txt" |> Aoc.Day3.input() |> Aoc.Day3.part1()
      30
  """
  def part1(points) do
    occupied = MapSet.new(points)
    rows = Enum.group_by(occupied, fn {_x, y} -> y end, fn {x, _y} -> x end)

    for {y, xs} <- rows,
        left <- xs,
        right <- xs,
        left < right,
        bottom = y + (right - left),
        MapSet.member?(occupied, {left, bottom}),
        MapSet.member?(occupied, {right, bottom}),
        reduce: 0 do
      total -> total + 1
    end
  end

  @doc """
      iex> "priv/day3/example.txt" |> Aoc.Day3.input() |> Aoc.Day3.part2()
      6

      iex> "priv/day3/example2.txt" |> Aoc.Day3.input() |> Aoc.Day3.part2()
      1

      iex> "priv/day3/example3.txt" |> Aoc.Day3.input() |> Aoc.Day3.part2()
      50
  """
  def part2(points) do
    occupied = MapSet.new(points)
    div(count_diagonals(MapSet.to_list(occupied), occupied, 0), 2)
  end

  defp count_diagonals([], _occupied, count), do: count

  defp count_diagonals([point | remaining], occupied, count) do
    count = count + Enum.count(remaining, &square_diagonal?(point, &1, occupied))
    count_diagonals(remaining, occupied, count)
  end

  defp square_diagonal?({x1, y1}, {x2, y2}, occupied) do
    x_sum = x1 + x2
    y_sum = y1 + y2
    dx = x2 - x1
    dy = y2 - y1

    rem(x_sum - dy, 2) == 0 and
      MapSet.member?(occupied, {div(x_sum - dy, 2), div(y_sum + dx, 2)}) and
      MapSet.member?(occupied, {div(x_sum + dy, 2), div(y_sum - dx, 2)})
  end

  def square?([{x1, y1}, {x2, y2}, {x3, y3}, {x4, y4}]) do
    xs = [x1, x2, x3, x4] |> Enum.uniq() |> Enum.sort()
    ys = [y1, y2, y3, y4] |> Enum.uniq() |> Enum.sort()

    length(xs) == 2 and
      length(ys) == 2 and
      Enum.at(xs, 1) - Enum.at(xs, 0) ==
        Enum.at(ys, 1) - Enum.at(ys, 0)
  end

  def square?(_), do: false

  def input(filename) do
    rows = filename |> File.read!() |> String.split("\n", trim: true)

    for {line, row} <- Enum.with_index(rows),
        {"#", col} <- Enum.with_index(String.graphemes(line)),
        reduce: [] do
      points -> [{col, row} | points]
    end
  end
end
