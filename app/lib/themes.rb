# frozen_string_literal: true

require 'singleton'
require 'yaml'

class Themes
  include Singleton

  THEME_COLORS = {
    dark: '#181820',
    light: '#ffffff',
  }.freeze

  # Themes that follow the browser's light/dark preference: name => [light, dark].
  # They have no stylesheet of their own; ThemeHelper loads the pair with
  # prefers-color-scheme media queries.
  AUTO_THEMES = {
    'system' => %w(mastodon-light default),
    'red-auto' => %w(red-light red),
    'red-wine-auto' => %w(red-wine-light red-wine),
    'red-smoke-auto' => %w(red-smoke-light red-smoke),
  }.freeze

  def initialize
    @conf = YAML.load_file(Rails.root.join('config', 'themes.yml'))
  end

  # Each auto theme is listed right after its light variant: dark, light, auto.
  def names
    ['system'] + @conf.keys.flat_map do |name|
      auto = "#{name.delete_suffix('-light')}-auto"
      name.end_with?('-light') && AUTO_THEMES.key?(auto) ? [name, auto] : [name]
    end
  end

  def self.light?(theme)
    theme == 'mastodon-light' || theme.to_s.end_with?('-light')
  end
end
