defmodule Excontainers.MixProject do
  use Mix.Project

  @source_url "https://github.com/dallagi/excontainers"
  @version "0.3.2"

  def project do
    [
      app: :excontainers,
      description: "Throwaway containers for your tests",
      source_url: @source_url,
      version: @version,
      elixir: "~> 1.11",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      elixirc_paths: elixirc_paths(Mix.env()),
      package: [
        links: %{"GitHub" => @source_url},
        licenses: ["MIT"]
      ],
      test_coverage: [tool: ExCoveralls],
      preferred_cli_env: [
        coveralls: :test,
        "coveralls.detail": :test,
        "coveralls.post": :test,
        "coveralls.html": :test
      ],
      docs: [
        main: "readme",
        extras: ["README.md", "LICENSE"],
        source_ref: "v#{@version}",
        source_url: @source_url
      ]
    ]
  end

  # Run "mix help compile.app" to learn about applications.
  def application do
    [
      extra_applications: [:logger, :crypto]
    ]
  end

  # Run "mix help deps" to learn about dependencies.
  defp deps do
    [
      # {:dep_from_hexpm, "~> 0.3.0"},
      # {:dep_from_git, git: "https://github.com/elixir-lang/my_dep.git", tag: "0.1.0"}

      # Pinned to 1.x on purpose: we reach the Docker daemon over a unix domain
      # socket (`http+unix://%2Fvar%2Frun%2Fdocker.sock`, see Docker.Api.HackneyHost)
      # and hackney 4.x cannot connect to one. 4.x still parses the URL correctly
      # and ships an identical hackney_local_tcp, but its rewritten connection
      # layer sends the request through hackney_happy (happy-eyeballs DNS) and
      # never dispatches the local_tcp transport:
      #
      #   :hackney.request(:get, "http+unix://%2Fvar%2Frun%2Fdocker.sock/v1.41/version", [], "", [])
      #   1.25.0 => {:error, :enoent}    (tried the socket)
      #   4.7.2  => {:error, :nxdomain}  (tried DNS)
      #
      # Swapping adapters is not an option either — hackney is the only Tesla
      # adapter with unix-socket support. Revisit once upstream restores it.
      {:hackney, "~> 1.16"},
      {:jason, ">= 1.0.0"},
      {:tesla, "~> 1.4"},
      {:gestalt, "~> 1.0 or ~> 2.0"},
      {:excoveralls, "~> 0.13", only: :test},
      {:ex_doc, ">= 0.0.0", only: :dev, runtime: false},
      {:elixir_uuid, "~> 1.2", only: [:dev, :test]},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.0", only: [:dev], runtime: false},
      {:myxql, "~> 0.4.0", only: [:dev, :test]},
      {:postgrex, "~> 0.15", only: [:dev, :test]},
      {:redix, ">= 0.0.0", only: [:dev, :test]}
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]
end
