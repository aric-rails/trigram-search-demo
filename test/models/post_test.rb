require "test_helper"

class PostTest < ActiveSupport::TestCase
  setup do
    PostFts.delete_all
    Post.delete_all

    @long = Post.create!(
      title: "Rails 中文全文搜索",
      body: "使用 trigram 分词器提升中文搜索准确度"
    )
    @short = Post.create!(title: "肩周炎", body: "右肩脱臼")
  end

  test "trigram matches a Chinese substring inside a longer token" do
    assert_includes Post.search("全文搜索").to_a, @long
  end

  test "query shorter than three characters falls back to LIKE" do
    assert_includes Post.search("肩").to_a, @short
  end

  test "FTS metacharacters in user input are treated as a phrase" do
    post = Post.create!(title: "C++ 技巧", body: "含引号 \" 与星号 * 的文本")
    assert_includes Post.search("引号 \" 与星号").to_a, post
  end

  test "FTS index follows updates and destroys" do
    @long.update!(title: "新的标题", body: "内容也改了")
    assert_empty Post.search("全文搜索").to_a
    assert_includes Post.search("新的标题").to_a, @long

    @long.destroy!
    assert_empty Post.search("新的标题").to_a
  end

  test "title matches rank above body-only matches" do
    body_only = Post.create!(title: "其他主题", body: "这里才提到全文搜索四个字")
    results = Post.search("全文搜索").to_a

    assert_equal @long.id, results.first.id
    assert_includes results, body_only
  end
end
