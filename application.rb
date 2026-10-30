require 'sinatra/base'
require 'sinatra/content_for'

require_relative 'lib/post_cache'
require_relative 'lib/post_fetcher'

class MoLawson < Sinatra::Base
  helpers Sinatra::ContentFor

  set :post_cache, PostCache.new(refresh_every: 60 * 60) { PostFetcher.fetch }

  get '/' do
    @posts = settings.post_cache.posts
    erb :home
  end
end
