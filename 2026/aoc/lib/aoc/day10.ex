defmodule Aoc.Day10 do
  @doc """
      iex> "priv/day10/example.txt" |> Aoc.Day10.input() |> Aoc.Day10.part1()
      48384
  """
  def part1(regions) do
    regions
    |> Enum.map(fn {graph, robots, shelters} ->
      robots
      |> Enum.map(fn robot ->
        shelters
        |> Enum.map(fn shelter ->
          case path = :digraph.get_short_path(graph, robot, shelter) do
            false ->
              0

            _ ->
              length(path) - 1
          end
        end)
        |> Enum.sum()
      end)
      |> Enum.sum()
    end)
    |> Enum.product()
  end

  def input(filename) do
    filename
    |> File.read!()
    |> String.split(~r/\r?\n\r?\n/, trim: true)
    |> Enum.map(fn maze ->
      tiles = tiles(maze)

      {
        build_graph(tiles),
        for({position, "@"} <- tiles, do: position),
        for({position, "S"} <- tiles, do: position)
      }
    end)
  end

  def to_digraph(maze) do
    maze |> tiles() |> build_graph()
  end

  defp tiles(maze) do
    for {row, y} <- Enum.with_index(String.split(maze, ~r/\r?\n/, trim: true)),
        {tile, x} <- Enum.with_index(String.graphemes(row)),
        do: {{x, y}, tile}
  end

  defp build_graph(tiles) do
    graph = :digraph.new()

    for {position, tile} <- tiles, tile in [".", "@", "S"] do
      :digraph.add_vertex(graph, position, tile)
    end

    for {x, y} = cell <- :digraph.vertices(graph),
        neighbor <- [{x + 1, y}, {x, y + 1}],
        :digraph.vertex(graph, neighbor) != false do
      :digraph.add_edge(graph, cell, neighbor)
      :digraph.add_edge(graph, neighbor, cell)
    end

    graph
  end
end
