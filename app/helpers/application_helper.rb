module ApplicationHelper
  # app/assets/images 配下の SVG をインラインで埋め込む（CSS で色を変えたいため）。
  def embedded_svg(filename, options = {})
    document = Nokogiri::HTML::DocumentFragment.parse(read_svg(filename))
    svg = document.at_css("svg")
    svg["class"] = options[:class] if svg && options[:class].present?
    document.to_html.html_safe
  end

  # Ajax でボタンだけ差し替えるための DOM id。
  # ビューと js.erb の両方から呼ぶので、必ずここを経由させる。
  def vote_button_id(keyword)
    "vote_keyword_#{keyword.id}"
  end

  def like_button_id(user)
    "like_user_#{user.id}"
  end

  private

  def read_svg(filename)
    path = Rails.root.join("app", "assets", "images", filename)
    if Rails.env.development?
      File.read(path)
    else
      # 本番では毎リクエストのファイル読み込みを避ける
      Rails.cache.fetch("embedded_svg/#{filename}") { File.read(path) }
    end
  end
end
