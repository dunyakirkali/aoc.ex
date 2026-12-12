defmodule Aoc.Day8 do
  @moduledoc "Reads letters from a string grown by reversed appends."

  @doc """
      iex> "priv/day8/example.txt" |> Aoc.Day8.input() |> Aoc.Day8.part1()
      "dceacbed"
  """
  def part1({seed, start, length}) do
    seed
    |> String.graphemes()
    |> extend(0, start + length - 1)
    |> String.slice(start - 1, length)
  end

  @doc """
      iex> "priv/day8/example.txt" |> Aoc.Day8.input() |> Aoc.Day8.part2()
      "edebcaac"
  """
  def part2({seed, start, length}) do
    start = start + 100_000_000_000_000
    seed = seed |> String.graphemes() |> List.to_tuple()

    Enum.map_join(start..(start + length - 1), fn position ->
      letter_at(seed, tuple_size(seed), position)
    end)
  end

  def letter_at(seed, size, position) when position <= size do
    elem(seed, position - 1)
  end

  def letter_at(seed, size, position) do
    distance = position - size
    step = containing_step(distance, 1, distance)
    previous_length = size + triangular(step - 1)
    letter_at(seed, size, previous_length + 2 * step - position)
  end

  def containing_step(_distance, low, low), do: low

  def containing_step(distance, low, high) do
    mid = div(low + high, 2)

    if triangular(mid) < distance do
      containing_step(distance, mid + 1, high)
    else
      containing_step(distance, low, mid)
    end
  end

  def triangular(n), do: div(n * (n + 1), 2)

  @doc """
      iex> Aoc.Day8.extend(["a", "b", "c", "d", "e"], 0, 68)
      "abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc"
  """
  def extend(seed, index, length) do
    piece = Enum.slice(seed, index, index + 1)

    result = seed ++ Enum.reverse(piece)

    if length(result) < length do
      extend(result, index + 1, length)
    else
      result |> Enum.join()
    end

    # |> Enum.join()
  end

  def input(filename) do
    [ss, ps, pl] =
      filename
      |> File.read!()
      |> String.split("\n", trim: true)

    [_, seed] = String.split(ss, " ", trim: true)
    start = String.split(ps, " ", trim: true) |> List.last() |> String.to_integer()
    length = String.split(pl, " ", trim: true) |> List.last() |> String.to_integer()

    {seed, start, length}
  end
end
