class PostFts < ApplicationRecord
  self.table_name = "posts_fts"
  self.primary_key = "rowid"
end
