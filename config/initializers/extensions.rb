# Load lib/rails_ext/* (framework reopenings that Zeitwerk ignores).
Dir["#{Rails.root}/lib/rails_ext/*.rb"].each { |path| require path }
