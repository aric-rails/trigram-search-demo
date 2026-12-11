PostFts.delete_all
Post.delete_all

topics = [
  "Rails 中文全文搜索",
  "SQLite FTS5 trigram",
  "肩周炎复健笔记",
  "北京咖啡店推荐",
  "Docker 容器化部署",
  "上海旅行攻略",
  "用户权限系统设计",
  "Python 数据分析入门",
  "前端性能优化",
  "家庭理财记录"
]

bodies = [
  "使用 trigram 分词器可以让中文子串搜索更准确",
  "unicode61 会把整段中文当成一个词，导致搜索不准",
  "右肩脱臼需要及时就医，肩部疼痛不要忽视",
  "周末去胡同里的咖啡馆坐坐，手冲和拿铁都不错",
  "just up 启动开发环境，prod-up 启动生产环境",
  "外滩夜景很美，豫园附近有很多小吃",
  "用 bm25 对标题和正文做加权排序",
  "用 pandas 清洗数据再做可视化分析",
  "减少首屏 JavaScript，图片使用懒加载",
  "每月记账并做预算复盘，控制非必要开支"
]

# Deterministic output: every seed run produces the same 100 records.
100.times do |i|
  Post.create!(
    title: "#{topics[i % topics.size]} #{i + 1}",
    body: "第 #{i + 1} 条记录：#{bodies[(i * 7) % bodies.size]}"
  )
end

puts "Seeded #{Post.count} posts, FTS rows: #{PostFts.count}"
