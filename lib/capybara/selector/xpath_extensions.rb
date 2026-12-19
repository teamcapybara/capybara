# frozen_string_literal: true

module XPath
  class Renderer
    def join(*expressions)
      expressions.join('/')
    end

    def labelledby(current, labels)
      binary_operator('=', attribute(current, 'id'), attribute(labels, 'for'))
    end
  end
end

module XPath
  module DSL
    def join(*expressions)
      XPath::Expression.new(:join, *[self, expressions].flatten)
    end

    def labelledby(labels)
      XPath::Expression.new(:labelledby, current, labels)
    end
  end
end
