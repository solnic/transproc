module Transproc
  # Conditional transformation functions
  #
  # @example
  #   require 'transproc/conditional'
  #
  #   include Transproc::Helper
  #
  #   fn = t(:guard, -> s { s.is_a?(::String) }, -> s { s.to_sym })
  #
  #   [fn[2], fn['Jane']]
  #   # => [2, :Jane]
  #
  # @api public
  module Conditional
    extend Functions

    # Apply the transformation function to subject if the predicate returns true, or return un-modified
    #
    # @example
    #   [2, 'Jane'].map do |subject|
    #     Transproc(:guard, -> s { s.is_a?(::String) }, -> s { s.to_sym })[subject]
    #   end
    #   # => [2, :Jane]
    #
    # @param [Mixed]
    #
    # @return [Mixed]
    #
    # @api public
    def guard(value, predicate, fn)
      predicate[value] ? fn[value] : value
    end

    # Calls a function when type-check passes
    #
    # @example
    #   fn = Transproc(:is, Array, -> arr { arr.map(&:upcase) })
    #   fn.call(['a', 'b', 'c']) # => ['A', 'B', 'C']
    #
    #   fn = Transproc(:is, Array, -> arr { arr.map(&:upcase) })
    #   fn.call('foo') # => "foo"
    #
    # @param [Object]
    # @param [Class]
    # @param [Proc]
    #
    # @return [Object]
    #
    # @api public
    def is(value, type, fn)
      guard(value, -> v { v.is_a?(type) }, fn)
    end

    # If the predicate is true for value, returns value,
    # otherwise returns default.
    #
    # Raises [TypeError] if default doesn't match a predicate
    #
    # @example
    #   predicate = lambda do |value|
    #     value.is_a?(::Array) && value.map(&:class).compact == [::Hash]
    #   end
    #   fn = t(:maybe, predicate, [{}])
    #   fn[:foo]                  # => [{}]
    #   fn[[:foo]]                # => [{}]
    #   fn[[{ foo: :FOO }]]       # => [{ foo: :FOO }]
    #   fn[[{ foo: :FOO }, :bar]] # => [{}]
    #
    # @param [Object] value
    # @param [Proc] predicate The proc to check the value
    # @param [Object] transformer Either the default value or transformer
    #
    # @return [Type]
    #
    # @raise [TypeError] if default doesn't match the predicate
    #
    def maybe(value, predicate, transformer)
      return value   if predicate.call(value)
      default = transformer.is_a?(Proc) ? transformer.call(value) : transformer
      return default if predicate.call(default)
      raise "Default value #{default.inspect} doesn't match the predicate"
    end
  end
end
