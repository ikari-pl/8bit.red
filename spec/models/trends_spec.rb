# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Trends do
  describe '.statuses' do
    around do |example|
      described_class.instance_variable_set(:@statuses, nil)
      example.run
      described_class.instance_variable_set(:@statuses, nil)
    end

    it 'uses the small-server defaults' do
      expect(described_class.statuses.options).to include(threshold: 3, score_halflife: 6.hours)
    end

    it 'reads overrides from the environment' do
      ClimateControl.modify TRENDS_STATUSES_THRESHOLD: '2', TRENDS_STATUSES_HALFLIFE_HOURS: '12' do
        expect(described_class.statuses.options).to include(threshold: 2, score_halflife: 12.hours)
      end
    end
  end
end
