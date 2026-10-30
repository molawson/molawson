require './application'

desc 'import posts from Roon'
task :update_posts do
  require 'post_fetcher'

  puts 'Fetching posts'
  PostFetcher.fetch

  puts 'Done'
end
