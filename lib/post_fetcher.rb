require 'net/http'
require 'rss'
require_relative 'post'

class PostFetcher

  FEED_URL = URI('https://blog.molawson.com/feed.xml')
  LIMIT = 5
  WORDS_PER_MINUTE = 200

  def self.fetch
    parse(download)
  end

  def self.parse(xml)
    RSS::Parser.parse(xml, false).items.max_by(LIMIT, &:pubDate).map do |item|
      Post.new(
        title: item.title,
        url: item.link,
        published_at: item.pubDate,
        read_time: read_time(item.description)
      )
    end
  end

  def self.download
    Net::HTTP.start(FEED_URL.host, FEED_URL.port, use_ssl: true, open_timeout: 5, read_timeout: 10) do |http|
      response = http.get(FEED_URL.request_uri)
      response.value
      response.body
    end
  end

  def self.read_time(html)
    words = html.gsub(/<[^>]+>/, ' ').split.size
    [(words.to_f / WORDS_PER_MINUTE).ceil, 1].max
  end

  private_class_method :download, :read_time
end
