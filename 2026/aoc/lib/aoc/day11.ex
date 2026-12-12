defmodule Aoc.Day11 do
  @moduledoc "Runs accumulator programs and counts inputs that reach a target."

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
    lines
    |> Enum.reduce(%{{:negative_infinity, :infinity} => 1}, &advance_intervals/2)
    |> Enum.sum_by(&count_target/1)
  end

  defp count_target({{low, high}, count})
       when (low == :negative_infinity or low <= 2026) and (high == :infinity or high >= 2026),
       do: count

  defp count_target(_interval), do: 0

  defp advance_intervals(code, intervals) do
    {operation, guard} = decode_instruction(code)

    for {interval, count} <- intervals,
        {{low, high}, transform} <- split_interval(interval, operation, guard),
        low == :negative_infinity or high == :infinity or low <= high,
        reduce: %{} do
      next ->
        range = transform_interval({low, high}, transform)
        Map.update(next, range, count, &(&1 + count))
    end
  end

  defp decode_instruction(code) do
    {:=, _, [_, expression]} = Code.string_to_quoted!(code)

    case expression do
      {:if, _, [{comparison, _, [_, limit]}, [do: body, else: _]]} ->
        {affine(body), {comparison, integer(limit)}}

      body ->
        {affine(body), nil}
    end
  end

  defp split_interval(interval, operation, nil), do: [{interval, operation}]

  defp split_interval(interval, operation, {:<, limit}) do
    {below, above} = partition_interval(interval, limit)
    [{below, operation}, {above, {1, 0}}]
  end

  defp split_interval(interval, operation, {_comparison, limit}) do
    {below, above} = partition_interval(interval, limit + 1)
    [{below, {1, 0}}, {above, operation}]
  end

  defp partition_interval({low, high}, cut) do
    below = {low, if(high == :infinity, do: cut - 1, else: min(high, cut - 1))}
    above = {if(low == :negative_infinity, do: cut, else: max(low, cut)), high}
    {below, above}
  end

  defp affine({:+, _, [{:acc, _, _}, offset]}), do: {1, integer(offset)}
  defp affine({:-, _, [offset, {:acc, _, _}]}), do: {-1, integer(offset)}

  defp integer({:-, _, [value]}), do: -value
  defp integer(value) when is_integer(value), do: value

  defp transform_interval({low, high}, {1, offset}) do
    {shift(low, offset), shift(high, offset)}
  end

  defp transform_interval({low, high}, {-1, offset}) do
    {reflect(high, offset), reflect(low, offset)}
  end

  defp shift(bound, offset) when is_integer(bound), do: bound + offset
  defp shift(bound, _offset), do: bound

  defp reflect(:infinity, _offset), do: :negative_infinity
  defp reflect(:negative_infinity, _offset), do: :infinity
  defp reflect(bound, offset), do: offset - bound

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
    |> Enum.map(&rewrite_conditional/1)
  end

  defp rewrite_conditional(line) do
    if String.contains?(line, "if") do
      [l, r] = String.split(line, " = ")
      [lf, rf] = String.split(r, " if ")
      "#{l} = if #{rf}, do: #{lf}, else: acc"
    else
      line
    end
  end
end
