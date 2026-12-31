defmodule Islands.State.MixProject do
  use Mix.Project

  def project do
    [
      app: :islands_state,
      version: "0.1.39",
      elixir: "~> 1.18",
      start_permanent: Mix.env() == :prod,
      name: "Islands State",
      source_url: source_url(),
      description: description(),
      package: package(),
      deps: deps(),
      docs: docs()
    ]
  end

  defp docs do
    [
      main: "readme",
      extras: ["README.md"]
    ]
  end

  defp source_url do
    "https://github.com/RaymondLoranger/islands_state"
  end

  defp description do
    "A functional state machine struct and functions for the Game of Islands."
  end

  defp package do
    [
      files: ["lib", "mix.exs", "README*"],
      maintainers: ["Raymond Loranger"],
      licenses: ["MIT"],
      links: %{"GitHub" => source_url()}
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
      {:dialyxir, "~> 1.0", only: :dev, runtime: false},
      {:ex_doc, "~> 0.40", only: :dev, runtime: false},
      {:islands_player_id, "~> 0.1"}
    ]
  end
end
