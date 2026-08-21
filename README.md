# Pig on a Hill Blog

Source for [blog.pigonahill.com](https://blog.pigonahill.com) — a static blog built with [Jekyll](https://jekyllrb.com).

## Prerequisites

- **Ruby** — a version manager like [rbenv](https://github.com/rbenv/rbenv) or [rvm](https://rvm.io) is recommended. `.ruby-version` pins 3.1.6, but the Gemfile compatibility shims described below target Ruby 3.1 through 4.0+, so a newer system Ruby (e.g. Homebrew's) works fine too
- **Bundler** — `gem install bundler`
- **A UTF-8 locale** — Ruby reads files using the system locale; without one set, front matter and post content containing non-ASCII characters (curly quotes, em dashes, etc.) will crash the build. Most systems have one by default; if not, `export LANG=en_US.UTF-8` (or `C.utf8` where that's the only option installed)

## Installation

```sh
bundle install
```

## Local development

```sh
bundle exec jekyll serve
```

Opens at <http://localhost:4000> with live reload enabled.

## Build for production

```sh
bundle exec jekyll build
```

Output goes to the `_site` directory.

## Tests

```sh
bundle exec htmlproofer ./_site --ignore-urls '/#fn:*/' --ignore-missing-alt --ignore-status-codes '404'
```

Or run the same steps `script/cibuild` uses in CI:

```sh
./script/cibuild
```

This checks images, scripts, and internal/external links in the built site. External link checks need outbound internet access to every linked domain, so they won't pass in a network-restricted environment (e.g. a sandboxed container) even when the site itself is fine — the image/script/internal-link checks are the meaningful signal there.

## Gems

| Gem | Purpose |
|-----|---------|
| `jekyll` | Static site generator |
| `minima` | Default Jekyll theme |
| `jekyll-feed` | Generates the Atom feed |
| `jekyll-json-feed` | Generates a JSON feed |
| `jekyll-sitemap` | Generates `sitemap.xml` |
| `jekyll-last-modified-at` | Adds accurate last-modified dates to the sitemap |
| `jekyll-paginate` | Paginates the post index |
| `html-proofer` | Validates the built HTML (images, links, scripts) |

## Running on modern Ruby

Jekyll 3.4.3's original dependency tree — safe_yaml, the pinned old Bundler,
and unbundled stdlib gems — predates Ruby 3+ by several years, so getting it
running on a current Ruby takes a few targeted fixes, all in the `Gemfile`
with a comment above each explaining the reasoning:

- **`rexml`** — removed from Ruby's default gems in 3.0; kramdown (via
  jekyll) needs it.
- **`psych`** pinned to `~> 3.3` — Ruby 3.1 bundles Psych 4, which changed
  `YAML.load`'s default safety and argument handling; safe_yaml still calls
  the Psych 3 signature.
- **`jekyll`** bumped to `~> 3.10` (from 3.4.3) — the 3.4.3-era `File.read`
  call sites pass an options hash as a second positional argument, which
  Ruby 3's keyword-argument separation no longer accepts; 3.10 (the last 3.x
  release) fixed these upstream without the breaking API changes 4.x brings.
- **`html-proofer`** bumped to `~> 5.0` (from unpinned, which resolved to
  3.9.2) — 3.9.2 pins `nokogiri ~> 1.8.1`, which has no precompiled platform
  gem and fails to compile on modern GCC (mkmf's compiler sanity check
  rejects the K&R-style `main()` it uses under `-Werror`); separately, every
  3.19.x release itself caps at Ruby < 4.0 and refuses to install at all on
  Ruby 4.0+. 5.x lifts both the nokogiri pin (now `~> 1.13+`) and the Ruby
  cap, at the cost of a rewritten CLI: `script/cibuild`'s flags were renamed
  accordingly (`--url-ignore` → `--ignore-urls`, `--alt-ignore '/.*/'` →
  `--ignore-missing-alt`, `--http-status-ignore` → `--ignore-status-codes`).
- **`ffi`** bumped to `>= 1.15` — the old `ffi` resolved via `ethon`'s loose
  constraint has a native extension built against a removed Ruby C API
  symbol (`rb_safe_level`), crashing html-proofer's external link checker
  with a symbol lookup error.
- **`jekyll-last-modified-at`** bumped to `~> 1.3` (from unpinned, which
  resolved to 1.0.1) — 1.0.1 depends on `posix-spawn`, whose C extension
  doesn't compile on Ruby 4.0 (a callback it passes to `rb_hash_foreach`
  has a stricter function-pointer type than Ruby 4.0 accepts). 1.3.2
  dropped the `posix-spawn` dependency entirely.
- **`Gemfile.lock`**'s `BUNDLED WITH` pin — `1.17.1` made Bundler
  auto-install and switch to that version, which calls the long-removed
  `String#untaint` and crashes on Ruby 3.2+. Bumped to `2.6.9`.
- **`Gemfile.lock`**'s `PLATFORMS` list — bundler only recorded the generic
  `ruby` platform, so gems with native extensions got built from source on
  every machine instead of using a precompiled binary, even when one was
  available. Added explicit platforms (`bundle lock --add-platform
  x86_64-linux aarch64-linux x86_64-darwin arm64-darwin`) so `bundle
  install` fetches one instead. If you're on a platform not in that list
  and hit a similar native-extension failure, add yours the same way
  (`bundle lock --add-platform $(ruby -e 'puts Gem::Platform.local')`).

If you hit a new crash after a Ruby upgrade, it's most likely the same
pattern: either another stdlib gem Ruby has unbundled (add it to the Gemfile
next to the existing ones), a gem whose pinned version predates precompiled
binaries / modern Ruby's C API (bump it next to the existing fixes), or a
missing platform in `Gemfile.lock` forcing a source build (add it with
`bundle lock --add-platform`).

### Nokogiri failing to compile on Apple Silicon

Even with the platform fixed above, we saw a case (Ruby 4.0.6, bundler
2.6.9) where bundler still built nokogiri from source instead of using the
precompiled `arm64-darwin` binary already in the lockfile — the cause
wasn't narrowed down further. If that happens to you and the build fails
linking `liblzma` ("found architecture x86_64, required architecture
arm64"), it means there's a stray Intel Homebrew install under `/usr/local`
(left over from before migrating to Apple Silicon) shadowing the correct
arm64 library. The fix is to skip building nokogiri's vendored libxml2
altogether and link against Homebrew's own (arm64-correct) system library:

```sh
brew install libxml2 libxslt
bundle config set build.nokogiri --use-system-libraries
bundle install
```

That's a local `bundle config` (stored in the gitignored `.bundle/config`),
not something this repo forces on everyone — the precompiled-binary path
above works fine without it on machines without that stray Intel install.
Worth cleaning up the leftover `/usr/local` Homebrew separately, since it'll
cause the same class of failure in other projects too.
