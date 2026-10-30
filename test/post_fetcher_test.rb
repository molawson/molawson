require 'test_helper'
require 'cgi'

class PostFetcherTest < Minitest::Test

  def test_maps_feed_items_to_posts
    xml = feed(
      title: 'Elixir Pipes in Ruby',
      link: 'https://blog.molawson.com/elixir-pipes-in-ruby',
      date: 'Wed, 01 Oct 2014 00:00:00 +0000',
      body: '<p>Short post</p>'
    )

    post = PostFetcher.parse(xml).first

    assert_equal 'Elixir Pipes in Ruby', post.title
    assert_equal 'https://blog.molawson.com/elixir-pipes-in-ruby', post.url
    assert_equal Time.utc(2014, 10, 1), post.published_at
  end

  def test_read_time_counts_words_outside_of_tags
    body = "<p>#{(['<code>word</code>'] * 401).join(' ')}</p>"

    post = PostFetcher.parse(feed(body: body)).first

    assert_equal 3, post.read_time
  end

  def test_read_time_is_at_least_a_minute
    post = PostFetcher.parse(feed(body: '<p>Hi</p>')).first

    assert_equal 1, post.read_time
  end

  def test_keeps_the_five_most_recent_posts_newest_first
    items = (1..6).map do |day|
      { title: "Day #{day}", date: "0#{day} Jan 2014 00:00:00 +0000" }
    end

    posts = PostFetcher.parse(feed(*items.shuffle))

    assert_equal ['Day 6', 'Day 5', 'Day 4', 'Day 3', 'Day 2'], posts.map(&:title)
  end

  private

  def feed(*items)
    entries = items.map do |item|
      <<~XML
        <item>
          <title>#{item.fetch(:title, 'A Post')}</title>
          <description>#{CGI.escapeHTML(item.fetch(:body, '<p>Words</p>'))}</description>
          <pubDate>#{item.fetch(:date, 'Sat, 02 Nov 2013 00:00:00 +0000')}</pubDate>
          <link>#{item.fetch(:link, 'https://blog.molawson.com/a-post')}</link>
        </item>
      XML
    end

    <<~XML
      <?xml version="1.0" encoding="UTF-8"?>
      <rss version="2.0">
        <channel>
          <title>Mo Lawson</title>
          <link>https://blog.molawson.com/</link>
          <description></description>
          #{entries.join}
        </channel>
      </rss>
    XML
  end
end
