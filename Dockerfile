# Same layering as aric-tpls/rails-blueprint, using the shared Ruby 4.0.10 image.
# That image already carries Rails runtime libs (sqlite3, libvips, jemalloc) and the
# native build toolchain, so no apt step is needed here.
ARG BASE_IMAGE=crpi-waqi49lkajb6myha.cn-hangzhou.personal.cr.aliyuncs.com/jswork/ruby-rails:4.0.10-slim-bookworm

FROM ${BASE_IMAGE} AS base

ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development:test" \
    LD_PRELOAD="/usr/local/lib/libjemalloc.so"

WORKDIR /rails

# Development: gems installed inside the container, source bind-mounted via compose.
FROM base AS development

ENV RAILS_ENV="development" \
    BUNDLE_DEPLOYMENT="" \
    BUNDLE_WITHOUT=""

COPY Gemfile Gemfile.lock ./
RUN --mount=type=cache,target=/usr/local/bundle/cache,sharing=locked \
    bundle install

COPY . .

EXPOSE 3000
CMD ["./bin/rails", "server", "-b", "0.0.0.0"]

# Production build: install only runtime gems into BUNDLE_PATH, then copy app + gems.
FROM base AS build

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY . .

# Production runtime: non-root, entrypoint prepares SQLite before the server starts.
FROM base AS production

RUN groupadd --system --gid 1000 rails && \
    useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash

COPY --from=build --chown=rails:rails /usr/local/bundle /usr/local/bundle
COPY --from=build --chown=rails:rails /rails /rails

USER 1000:1000
ENTRYPOINT ["/rails/bin/docker-entrypoint"]
EXPOSE 3000
CMD ["./bin/rails", "server", "-b", "0.0.0.0"]
