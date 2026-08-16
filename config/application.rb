require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module App
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.0

    # 日本語圏向けサービスなので、画面表示は日本時間で行う。
    # DB への保存は UTC のまま（Rails のデフォルト）。
    config.time_zone = "Tokyo"

    # ジェネレータが不要なファイルを作らないようにしておく。
    config.generators do |g|
      g.helper false
      g.assets false
      g.system_tests nil
    end
  end
end
