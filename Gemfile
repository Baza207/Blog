source "https://rubygems.org"
ruby RUBY_VERSION

# Hello! This is where you manage which Jekyll version is used to run.
# When you want to use a different version, change it below, save the
# file and run `bundle install`. Run Jekyll with `bundle exec`, like so:
#
#     bundle exec jekyll serve
#
# This will help ensure the proper Jekyll version is running.
# Happy Jekylling!
gem "jekyll", "~> 3.10"

# rexml was removed from Ruby's default gems in 3.0; kramdown (pulled in by
# jekyll) requires it implicitly for its HTML parser.
gem "rexml"

# base64 was removed from Ruby's default gems in 3.4; safe_yaml (via
# jekyll's front matter parser) requires it implicitly.
gem "base64"

# cgi was removed from Ruby's default gems in 3.5; rouge (kramdown's syntax
# highlighter, via jekyll) calls CGI.parse without requiring it itself,
# assuming it's already loaded.
gem "cgi"

# Ruby 3.1 bundles Psych 4, which changed YAML.load to be safe by default
# and altered its positional-argument handling. safe_yaml (via jekyll's
# front matter parser) calls the old Psych 3 signature, crashing every
# file read with "no implicit conversion of Hash into Integer". Pin back
# to the Psych 3.x line jekyll 3.4.3 was written against.
gem "psych", "~> 3.3"

# This is the default theme for new Jekyll sites. You may change this to anything you like.
gem "minima", "~> 2.0"

# html-proofer 3.9.2 (the version this previously resolved to) pins
# nokogiri ~> 1.8.1, which has no precompiled platform gem and fails to
# compile its native extension on modern GCC (mkmf's own compiler sanity
# check rejects the K&R-style `main()` it uses under -Werror). Bumping also
# fixes a separate problem: 3.19.x itself caps at Ruby < 4.0, so it refuses
# to install outright on Ruby 4.0+. 5.x lifts both the nokogiri pin (now
# ~> 1.13+, which has precompiled platform gems available — see the
# `bundle lock --add-platform` note below for actually getting one) and the
# Ruby cap (now < 5.0), at the cost of a rewritten CLI — see script/cibuild
# for the updated flag names.
gem "html-proofer", "~> 5.0"

# The old ffi resolved via ethon's loose constraint (>= 1.3.0) has a native
# extension built against a Ruby C API symbol (rb_safe_level) that no longer
# exists, crashing html-proofer's external link checker with a symbol
# lookup error.
gem "ffi", ">= 1.15"

# If you want to use GitHub Pages, remove the "gem "jekyll"" above and
# uncomment the line below. To upgrade, run `bundle update github-pages`.
# gem "github-pages", group: :jekyll_plugins

# If you have any plugins, put them here!
group :jekyll_plugins do
   gem "jekyll-feed", "~> 0.6"
   gem "jekyll-json-feed"
   gem "jekyll-sitemap"
   # 1.0.1 (the version this previously resolved to) depends on posix-spawn,
   # whose C extension doesn't compile on Ruby 4.0 (rb_hash_foreach's callback
   # signature became stricter about function pointer types). 1.3.2 dropped
   # the posix-spawn dependency entirely.
   gem "jekyll-last-modified-at", "~> 1.3"
   gem "jekyll-paginate"
end

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: [:mingw, :mswin, :x64_mingw, :jruby]
