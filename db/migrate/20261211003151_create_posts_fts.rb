class CreatePostsFts < ActiveRecord::Migration[8.1]
  def up
    create_virtual_table :posts_fts, :fts5, [
      "title",
      "body",
      "tokenize='trigram'"
    ]

    execute <<~SQL
      INSERT INTO posts_fts(rowid, title, body)
      SELECT id, title, body FROM posts
    SQL
  end

  def down
    execute "DROP TABLE IF EXISTS posts_fts"
  end
end
