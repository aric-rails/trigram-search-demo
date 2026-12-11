class Post < ApplicationRecord
  after_save :sync_fts
  after_destroy :remove_from_fts

  scope :search, ->(input) {
    term = input.to_s.strip
    next none if term.empty?

    if term.length < 3
      # trigram 的 MATCH 不支持少于 3 个字符，降级为 LIKE（会退化为全表扫描）
      where("posts.title LIKE :q OR posts.body LIKE :q",
            q: "%#{ActiveRecord::Base.sanitize_sql_like(term)}%")
    else
      # 包成短语查询，并转义内部双引号，避免用户输入被当成 FTS 语法
      phrase = %("#{term.gsub('"', '""')}")
      joins("INNER JOIN posts_fts ON posts_fts.rowid = posts.id")
        .where("posts_fts MATCH ?", phrase)
        .order(Arel.sql("bm25(posts_fts, 10.0, 1.0)"))
    end
  }

  private

  def sync_fts
    ActiveRecord::Base.connection.execute("DELETE FROM posts_fts WHERE rowid = #{id.to_i}")
    insert_sql = ActiveRecord::Base.sanitize_sql_array([
      "INSERT INTO posts_fts(rowid, title, body) VALUES (?, ?, ?)",
      id, title.to_s, body.to_s
    ])
    ActiveRecord::Base.connection.execute(insert_sql)
  end

  def remove_from_fts
    ActiveRecord::Base.connection.execute("DELETE FROM posts_fts WHERE rowid = #{id.to_i}")
  end
end
