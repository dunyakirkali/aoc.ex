defmodule Aoc.Day4 do
  @moduledoc "Finds repeating patterns in barcode instructions."

  @colors ~w(r o y g b v)

  @doc """
      iex> "priv/day4/example.txt" |> Aoc.Day4.input() |> Aoc.Day4.part1()
      16
  """
  def part1(barcodes) do
    Enum.sum_by(barcodes, &produce/1)
  end

  @doc """
      iex> "priv/day4/example2.txt" |> Aoc.Day4.input() |> Aoc.Day4.part2()
      16
  """
  def part2(barcodes) do
    barcodes |> compact() |> produce()
  end

  @doc """
      iex> Aoc.Day4.produce("rgbrgbrgbr")
      3

      iex> Aoc.Day4.produce("?rv")
      2

      iex> Aoc.Day4.produce("rggr")
      3
  """
  def produce(""), do: 0

  def produce(target) do
    colors = String.graphemes(target)
    known_colors = Enum.reject(Enum.with_index(colors), fn {color, _index} -> color == "?" end)

    Enum.find(1..length(colors), &fits_pattern?(known_colors, &1))
  end

  defp fits_pattern?(known_colors, instruction_count) do
    known_colors
    |> Enum.group_by(fn {_color, index} -> rem(index, instruction_count) end, fn {color, _} ->
      color
    end)
    |> Enum.all?(fn {_slot, colors} -> length(Enum.uniq(colors)) == 1 end)
  end

  @doc """
      iex> Aoc.Day4.wildcard_options("?rv") |> Enum.to_list()
      ["rrv", "orv", "yrv", "grv", "brv", "vrv"]

      iex> Aoc.Day4.wildcard_options("?r?") |> Enum.count()
      36
  """
  def wildcard_options(target) do
    [prefix | suffixes] = String.split(target, "?")

    Enum.reduce(suffixes, Stream.map([prefix], & &1), fn suffix, options ->
      Stream.flat_map(options, &replace_wildcard(&1, suffix))
    end)
  end

  defp replace_wildcard(prefix, suffix) do
    for color <- @colors, do: prefix <> color <> suffix
  end

  @doc """
      iex> "priv/day4/example2.txt" |> Aoc.Day4.input() |> Aoc.Day4.compact()
      "rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r"
  """
  def compact(lines) do
    Enum.join(lines)
  end

  def input(filename) do
    filename
    |> File.read!()
    |> String.split("\n", trim: true)
  end
end
