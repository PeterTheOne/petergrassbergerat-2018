# Ruby 3.0 compatibility shim.
# Jekyll 3.8's Platforms.bash_on_windows? reads /proc/version through pathutil,
# which raises "no implicit conversion of Hash into Integer" on Ruby 3.0 and
# breaks `jekyll serve --watch`. We're on Linux, so just short-circuit it.
module Jekyll
  module Utils
    module Platforms
      def self.proc_version
        ""
      end

      def self.bash_on_windows?
        false
      end

      def self.windows?
        false
      end
    end
  end
end
