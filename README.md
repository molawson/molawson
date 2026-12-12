# molawson.com

A small Sinatra app that serves the homepage at [molawson.com](https://molawson.com), including a list of recent posts from the blog's RSS feed. The blog itself, [blog.molawson.com](https://blog.molawson.com), is a separate site on GitHub Pages.

## Development

```sh
bundle install
bundle exec rake          # tests
bundle exec puma -C config/puma.rb   # http://localhost:9292
```

## Deployment

This repo only defines the app and its `Dockerfile`. The server that runs it is defined in a separate private repo, `molawson/websites`, which builds the image straight from this repo's `main` branch and puts Caddy in front of it.

To deploy a change:

1. Push to `main` here.
2. In `molawson/websites`, go to **Actions → Deploy → Run workflow**.

Pushing here doesn't deploy by itself. The server also rebuilds from `main` every Sunday, so anything left on `main` goes live then anyway.

The container needs no secrets or environment variables, just outbound HTTPS to `blog.molawson.com`. Restarting it refreshes the post list right away.
