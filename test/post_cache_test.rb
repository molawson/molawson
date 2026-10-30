require 'test_helper'

class PostCacheTest < Minitest::Test

  def test_is_empty_until_refreshed
    cache = PostCache.new(refresh_every: 60) { [post] }

    assert_empty cache.posts
  end

  def test_refresh_replaces_posts
    cache = PostCache.new(refresh_every: 60) { [post] }

    cache.refresh

    assert_equal [post], cache.posts
  end

  def test_failed_refresh_keeps_the_last_good_posts
    results = [-> { [post] }, -> { raise SocketError, 'getaddrinfo failed' }]
    cache = PostCache.new(refresh_every: 60) { results.shift.call }
    cache.refresh

    _, err = capture_io { cache.refresh }

    assert_equal [post], cache.posts
    assert_match 'SocketError: getaddrinfo failed', err
  end

  def test_start_refreshes_in_the_background_on_an_interval
    fetches = Queue.new
    cache = PostCache.new(refresh_every: 0.01) { fetches << :fetched; [post] }

    thread = cache.start
    2.times { Timeout.timeout(1) { fetches.pop } }

    assert_equal [post], cache.posts
  ensure
    thread&.kill
  end

  private

  def post
    Post.new(title: 'A Post', url: 'https://blog.molawson.com/a-post', published_at: Time.utc(2014, 10, 1), read_time: 3)
  end
end
