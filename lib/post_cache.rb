class PostCache

  attr_reader :posts

  def initialize(refresh_every:, &fetch)
    @refresh_every = refresh_every
    @fetch = fetch
    @posts = [].freeze
  end

  def refresh
    @posts = @fetch.call.freeze
  rescue StandardError => e
    warn "Post refresh failed, keeping #{@posts.size} cached posts: #{e.class}: #{e.message}"
  end

  def start
    @thread ||= Thread.new do
      loop do
        refresh
        sleep @refresh_every
      end
    end
  end
end
