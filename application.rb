require_relative './environment'

require 'sinatra/base'
require 'sinatra/content_for'

require 'post'

class MoLawson < Sinatra::Base
  helpers Sinatra::ContentFor

  get '/' do
    @posts = Post.all
    erb :home
  end
end
