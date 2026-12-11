defmodule Aoc.Day11 do
  @doc """
      iex> "priv/day11/example.txt" |> Aoc.Day11.input() |> Aoc.Day11.part1()
      3545
  """
  def part1(lines) do
    run(lines, 2026)
  end

  @doc """
      iex> "priv/day11/example.txt" |> Aoc.Day11.input() |> Aoc.Day11.part2()
      40
  """
  def part2(lines) do
    Enum.count(1..2025, fn start -> run(lines, start) == 2026 end)
  end

  defp run(lines, start) do
    Enum.reduce(lines, start, fn code, acc ->
      {value, _bindings} = Code.eval_string(code, acc: acc)
      value
    end)
  end

  def input(filename) do
    filename
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Enum.map(fn line ->
      if String.contains?(line, "if") do
        [l, r] = String.split(line, " = ")
        [lf, rf] = String.split(r, " if ")
        "#{l} = if #{rf}, do: #{lf}, else: acc"
      else
        line
      end
    end)
  end
end
