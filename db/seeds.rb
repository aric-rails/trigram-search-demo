PostFts.delete_all
Post.delete_all

Post.create!(title: "Rails 中文全文搜索", body: "使用 FTS5 trigram 分词器，中文子串搜索更准确")
Post.create!(title: "肩周炎", body: "右肩脱臼需要及时就医")
Post.create!(title: "SQLite 小技巧", body: "unicode61 会把整段中文当成一个词")

puts "Seeded #{Post.count} posts, FTS rows: #{PostFts.count}"
