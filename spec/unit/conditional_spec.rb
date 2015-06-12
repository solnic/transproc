require 'spec_helper'

describe Transproc::Conditional do
  describe '.guard' do
    let(:fn) { t(:guard, ->(value) { value.is_a?(::String) }, t(:to_integer)) }

    context 'when predicate returns truthy value' do
      it 'applies the transformation and returns the result' do
        input = '2'

        expect(fn[input]).to eql(2)
      end
    end

    context 'when predicate returns falsey value' do
      it 'returns the original value' do
        input = { 'foo' => 'bar' }

        expect(fn[input]).to eql('foo' => 'bar')
      end
    end
  end

  describe '.maybe' do
    let(:fn) { t(:maybe, ->(value) { value.is_a?(::String) }, default) }

    context 'when a default value is not a proc' do
      let(:default) { 'foo' }

      context 'when predicate returns truthy value' do
        let(:input)   { 'bar' }

        it 'returns the source' do
          expect(fn[input]).to eql(input)
        end
      end

      context 'when predicate returns falsey value' do
        let(:input)   { :bar  }

        it 'returns the default value' do
          expect(fn[input]).to eql(default)
        end
      end

      context 'when default value does not match a predicate' do
        let(:default) { :foo }
        let(:input)   { :bar }

        it 'fails' do
          expect { fn[input] }.to raise_error do |error|
            expect(error.message)
              .to include "Default value :foo doesn't match the predicate"
          end
        end
      end
    end

    context 'when a default value is a proc' do
      let(:default) { -> value { value.to_s } }

      context 'when predicate returns truthy value' do
        let(:input)  { 'bar' }
        let(:outupt) { 'bar' }

        it 'returns the source' do
          expect(fn[input]).to eql(input)
        end
      end

      context 'when predicate returns falsey value' do
        let(:input)  { :bar  }
        let(:output) { 'bar' }

        it 'returns the transformed value' do
          expect(fn[input]).to eql(output)
        end
      end

      context 'when transformed value does not match a predicate' do
        let(:default) { -> value { value.to_sym } }
        let(:input)   { :bar }

        it 'fails' do
          expect { fn[input] }.to raise_error do |error|
            expect(error.message)
              .to include "Default value :bar doesn't match the predicate"
          end
        end
      end
    end
  end
end
