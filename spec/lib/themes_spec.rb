# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Themes do
  describe '.names' do
    subject { described_class.instance.names }

    it 'lists each 8bit.red scheme as dark, light, then automatic' do
      expect(subject.grep(/\Ared/))
        .to eq(%w(red red-light red-auto red-wine red-wine-light red-wine-auto red-smoke red-smoke-light red-smoke-auto))
    end

    it 'keeps upstream themes selectable' do
      expect(subject).to include('system', 'default', 'contrast', 'mastodon-light')
    end
  end

  describe '.light?' do
    it 'treats -light themes as light' do
      expect(described_class.light?('red-wine-light')).to be true
      expect(described_class.light?('mastodon-light')).to be true
    end

    it 'treats dark and automatic themes as not light' do
      expect(described_class.light?('red-wine')).to be false
      expect(described_class.light?('red-wine-auto')).to be false
    end
  end
end
