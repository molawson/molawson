require 'test_helper'

class AppTest < Minitest::Test
  include Rack::Test::Methods

  def app
    MoLawson
  end

  def test_lists_cached_posts
    post = Post.new(title: 'Elixir Pipes in Ruby', url: 'https://blog.molawson.com/elixir-pipes-in-ruby', published_at: Time.utc(2014, 10, 1), read_time: 4)
    cache_posts [post]

    get '/'

    assert last_response.ok?
    assert_includes last_response.body, '<a href="https://blog.molawson.com/elixir-pipes-in-ruby">Elixir Pipes in Ruby</a>'
    assert_includes last_response.body, 'Oct 1'
    assert_includes last_response.body, '4 minute read'
  end

  def test_links_to_the_blog_before_posts_are_cached
    cache_posts []

    get '/'

    assert last_response.ok?
    assert_includes last_response.body, 'Read the blog'
  end

  private

  def cache_posts(posts)
    app.set :post_cache, PostCache.new(refresh_every: 60) { posts }.tap(&:refresh)
  end
end
