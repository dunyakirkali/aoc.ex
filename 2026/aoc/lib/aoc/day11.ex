defmodule Aoc.Day11 do
  @doc """
      iex> "priv/day11/example.txt" |> Aoc.Day11.input() |> Aoc.Day11.part1()
      3545
  """
  def part1(lines) do
    lines
    |> Enum.reduce(2026, fn code, acc ->
      {value, _updated_bindings} = Code.eval_string(code, acc: acc)
      value
    end)
  end

  @doc """
      iex> "priv/day11/example.txt" |> Aoc.Day11.input() |> Aoc.Day11.part2()
      40
  """
  def part2(lines) do
    Stream.iterate(1, &(&1 + 1))
    |> Enum.take_while(fn i -> i < 20_260_000 end)
    |> Enum.map(fn x ->
      result =
        lines
        |> Enum.reduce(x, fn code, acc ->
          {value, _updated_bindings} = Code.eval_string(code, acc: acc)
          value
        end)
        |> Kernel.==(2026)

      if result, do: x, else: nil
    end)
    |> Enum.filter(fn i -> i != nil end)
    |> Enum.count()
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
