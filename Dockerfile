FROM elixir:1.19-otp-28

RUN apt-get update \
    && apt-get install --yes --no-install-recommends git build-essential \
    && rm -rf /var/lib/apt/lists/* \
    && git config --global --add safe.directory /workspace/source

WORKDIR /app

RUN mix local.hex --force \
    && mix local.rebar --force

COPY mix.exs mix.lock ./
RUN mix deps.get

COPY . .

CMD ["mix", "test"]
