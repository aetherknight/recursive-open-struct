# frozen_string_literal: true

class RecursiveOpenStruct < OpenStruct
  class DeepDup
    def initialize(opts = {})
      @recurse_over_arrays = opts.fetch(:recurse_over_arrays, false)
      @preserve_original_keys = opts.fetch(:preserve_original_keys, false)
    end

    def call(obj)
      deep_dup(obj)
    end

    private

    # rubocop:disable Metrics/PerceivedComplexity
    # rubocop:disable Metrics/CyclomaticComplexity
    def deep_dup(obj, visited = Set.new)
      if obj.is_a?(Hash)
        obj.each_with_object({}) do |(key, value), h|
          h[@preserve_original_keys ? key : key.to_sym] = value_or_deep_dup(value, visited)
        end
      elsif obj.is_a?(Array) && @recurse_over_arrays
        obj.each_with_object([]) do |value, arr|
          value = value.is_a?(RecursiveOpenStruct) ? value.to_h : value
          arr << value_or_deep_dup(value, visited)
        end
      else
        obj
      end
    end
    # rubocop:enable Metrics/PerceivedComplexity
    # rubocop:enable Metrics/CyclomaticComplexity

    def value_or_deep_dup(value, visited)
      obj_id = value.object_id
      return value if visited.include?(obj_id)

      # Only the parents of a value can form a loop, not its siblings
      visited << obj_id
      deep_dup(value, visited).tap { visited.delete(obj_id) }
    end
  end
end
