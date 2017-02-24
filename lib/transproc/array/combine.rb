module Transproc
  module ArrayTransformations
    class Combine
      class << self
        def combine(array, mappings)
          root, nodes = array
          return root if nodes.nil?
          groups = group_nodes(nodes, mappings)

          root.map do |element|
            element.merge(element_groups(element, groups, mappings))
          end
        end

        private

        def element_groups(element, groups, mappings)
          groups.each_with_index.each_with_object({}) do |(candidates, index), hash|
            mapping = mappings[index]
            resource_key = mapping[0]
            hash[resource_key] = element_candidates(element, candidates, mapping[1].keys)
          end
        end

        def element_candidates(element, candidates, keys)
          candidates[element_candidates_key(element, keys)] || []
        end

        def group_nodes(nodes, mappings)
          nodes.each_with_index.map do |candidates, index|
            mapping = mappings[index]
            group_candidates(candidates, mapping)
          end
        end

        def group_candidates(candidates, mapping)
          nested_mapping = mapping[2]
          candidates = combine(candidates, nested_mapping) unless nested_mapping.nil?
          group_candidates_by_keys(candidates, mapping[1].values)
        end

        def group_candidates_by_keys(candidates, keys)
          return candidates.group_by { |a| a.values_at(*keys) } if keys.size > 1

          key = keys.first
          candidates.group_by { |a| a[key] }
        end

        def element_candidates_key(element, keys)
          return element.values_at(*keys) if keys.size > 1
          element[keys.first]
        end
      end
    end
  end
end
