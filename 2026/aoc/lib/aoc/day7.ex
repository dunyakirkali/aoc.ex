defmodule Aoc.Day7 do
  @moduledoc "Resolves landmark coordinates from relative clues."

  @doc """
      iex> "priv/day7/example.txt" |> Aoc.Day7.input() |> Aoc.Day7.part1()
      "10185,13797"
  """
  def part1(graph) do
    graph
    |> Enum.find(fn item ->
      elem(item, 1) == "SHOVEL"
    end)
    |> parse(graph)
    |> Enum.join(",")
  end

  def part2(graph) do
    equations = Enum.reduce(graph, %{}, &add_equation/2)

    case equations do
      %{"X" => {%{"X" => coefficient}, [x, y]}}
      when rem(x, coefficient) == 0 and rem(y, coefficient) == 0 ->
        Enum.join([div(x, coefficient), div(y, coefficient)], ",")
    end
  end

  defp add_equation(clue, equations) do
    {terms, coordinates} = equation(clue)

    coefficients =
      Enum.reduce(terms, %{}, fn {point, coefficient}, row ->
        Map.update(row, point, coefficient, &(&1 + coefficient))
      end)

    eliminate(equations, coefficients, coordinates)
  end

  defp equation({:isat, point, coordinates}), do: {[{point, 1}], coordinates}
  defp equation({:from, point, offset, origin}), do: {[{point, 1}, {origin, -1}], offset}
  defp equation({:between, point, [a, b]}), do: {[{point, 2}, {a, -1}, {b, -1}], [0, 0]}

  defp eliminate(equations, coefficients, [x, y]) do
    coefficients = Map.reject(coefficients, fn {_, value} -> value == 0 end)

    # Pivot on X last so its row contains only X when the clues determine it.
    pivot = Enum.min_by(Map.keys(coefficients), &{&1 == "X", &1}, fn -> nil end)

    case pivot do
      nil when x == 0 and y == 0 ->
        equations

      pivot ->
        eliminate_pivot(equations, pivot, coefficients, [x, y])
    end
  end

  defp eliminate_pivot(equations, pivot, coefficients, [x, y]) do
    case Map.fetch(equations, pivot) do
      :error ->
        Map.put(equations, pivot, {coefficients, [x, y]})

      {:ok, previous} ->
        {reduced, coordinates} = cancel_pivot(pivot, {coefficients, [x, y]}, previous)
        eliminate(equations, reduced, coordinates)
    end
  end

  defp cancel_pivot(pivot, {coefficients, [x, y]}, {previous, [px, py]}) do
    scale = Map.fetch!(previous, pivot)
    factor = Map.fetch!(coefficients, pivot)
    scaled = Map.new(coefficients, fn {point, value} -> {point, value * scale} end)

    reduced =
      Enum.reduce(previous, scaled, fn {point, value}, row ->
        product = value * factor
        Map.update(row, point, -product, &(&1 - product))
      end)

    {reduced, [x * scale - px * factor, y * scale - py * factor]}
  end

  def parse({:between, _item, [from, to]}, graph) do
    f =
      graph
      |> Enum.find(fn i ->
        elem(i, 1) == from
      end)

    t =
      graph
      |> Enum.find(fn i ->
        elem(i, 1) == to
      end)

    [x1, y1] = parse(f, graph)
    [x2, y2] = parse(t, graph)

    [div(x1 + x2, 2), div(y1 + y2, 2)]
  end

  def parse({:isat, _p, coords}, _g), do: coords

  def parse({:from, _to, [dx, dy], from}, graph) do
    f =
      graph
      |> Enum.find(fn i ->
        elem(i, 1) == from
      end)

    [x1, y1] = parse(f, graph)

    [x1 + dx, y1 + dy]
  end

  def input(filename) do
    filename
    |> File.read!()
    |> String.split("\n", trim: true)
    |> Enum.map(&parse_clue/1)
  end

  defp parse_clue(line) do
    cond do
      String.contains?(line, " is at ") ->
        [point, coords] = String.split(line, " is at ")
        {:isat, point, String.split(coords, ",") |> Enum.map(&String.to_integer/1)}

      String.contains?(line, " from ") ->
        [h, from] = String.split(line, " from ")
        [point, coords] = String.split(h, " is ")
        {:from, point, String.split(coords, ",") |> Enum.map(&String.to_integer/1), from}

      true ->
        parse_between_clue(line)
    end
  end

  defp parse_between_clue(line) do
    case String.split(line, " is between ") do
      [^line] ->
        line

      [target, points] ->
        [first, second] = String.split(points, " and ")
        {:between, target, [first, second]}
    end
  end
end
