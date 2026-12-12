defmodule Aoc.MixProject do
  use Mix.Project

  def project do
    [
      app: :aoc,
      version: "0.1.0",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      deps: deps()
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      {:nimble_parsec, "~> 1.4.2"},
      {:memoize, "~> 1.4.5"},
      {:poison, "~> 6.0.0"},
      {:scomb, "~> 0.3"},
      {:flow, "~> 1.2.4"},
      {:cll, "~> 0.2.0"},
      {:math, "~> 0.7.0"},
      {:fixpoint, "~> 0.22.7"},
      {:dantzig, "~> 0.2.0"},
      {:lynx, "~> 0.2.0", only: :test},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:benchee, "~> 1.5", only: :dev}
    ]
  end
end
