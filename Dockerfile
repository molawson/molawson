FROM ruby:3.4-slim AS build

RUN apt-get update \
  && apt-get install -y --no-install-recommends build-essential \
  && rm -rf /var/lib/apt/lists/*

WORKDIR /app
ENV BUNDLE_FROZEN=true BUNDLE_WITHOUT=test
COPY Gemfile Gemfile.lock ./
RUN bundle install

FROM ruby:3.4-slim

RUN useradd --system --no-create-home app

WORKDIR /app
ENV RACK_ENV=production BUNDLE_FROZEN=true BUNDLE_WITHOUT=test
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY . .

USER app
EXPOSE 9292
CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]
