defmodule Aoc.Day3 do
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

    for {y, xs} <- rows, left <- xs, right <- xs, left < right, reduce: 0 do
      total ->
        bottom = y + (right - left)

        if MapSet.member?(occupied, {left, bottom}) and
             MapSet.member?(occupied, {right, bottom}) do
          total + 1
        else
          total
        end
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

  defp count_diagonals([{x1, y1} | remaining], occupied, count) do
    count =
      Enum.reduce(remaining, count, fn {x2, y2}, total ->
        x_sum = x1 + x2
        y_sum = y1 + y2
        dx = x2 - x1
        dy = y2 - y1

        if rem(x_sum - dy, 2) == 0 and
             MapSet.member?(occupied, {div(x_sum - dy, 2), div(y_sum + dx, 2)}) and
             MapSet.member?(occupied, {div(x_sum + dy, 2), div(y_sum - dx, 2)}) do
          total + 1
        else
          total
        end
      end)

    count_diagonals(remaining, occupied, count)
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
    filename
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Enum.with_index()
    |> Enum.reduce([], fn {line, row}, acc ->
      line
      |> String.graphemes()
      |> Enum.with_index()
      |> Enum.reduce(acc, fn {char, col}, acc ->
        if char == "#" do
          [{col, row} | acc]
        else
          acc
        end
      end)
    end)
  end
end
