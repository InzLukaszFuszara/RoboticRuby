#!/usr/bin/env bash
# Builds RoboticRuby-<version>-linux-x86_64.AppImage with its own relocatable Ruby,
# the robotic_ruby gem and its Rust extension. Needs Rust, a C toolchain, curl and
# network access to cache.ruby-lang.org, rubygems.org and github.com.
#   packaging/linux/build-appimage.sh [output-dir]
set -euo pipefail

root=$(cd "$(dirname "$0")/../.." && pwd)
out=$(mkdir -p "${1:-$root/dist}" && cd "${1:-$root/dist}" && pwd)
work=${WORK_DIR:-$root/tmp/appimage}
ruby_version=3.3.6
ruby_sha256=8dc48fffaf270f86f1019053f28e51e4da4cce32a36760a0603a9aee67d7fd8d
appimagetool_sha256=ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0
runtime_sha256=2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d
version=$(ruby -e 'load ARGV[0]; print RoboticRuby::VERSION' "$root/lib/robotic_ruby/version.rb")
appdir="$work/RoboticRuby.AppDir"

rm -rf "$appdir"
mkdir -p "$work" "$appdir"

# 1. Relocatable Ruby. --enable-load-relative resolves the standard library from the binary location.
if [ ! -x "$work/ruby-$ruby_version/ruby" ]; then
  curl -fsSL --retry 3 "https://cache.ruby-lang.org/pub/ruby/3.3/ruby-$ruby_version.tar.gz" -o "$work/ruby.tar.gz"
  printf '%s  %s\n' "$ruby_sha256" "$work/ruby.tar.gz" | sha256sum -c -
  tar -xzf "$work/ruby.tar.gz" -C "$work"
  (cd "$work/ruby-$ruby_version" &&
    ./configure --prefix=/usr --enable-load-relative --enable-shared --disable-install-doc --without-gmp \
      --with-out-ext=tk,win32,win32ole &&
    make -j"$(nproc)")
fi
make -C "$work/ruby-$ruby_version" install DESTDIR="$appdir" >/dev/null
ruby_bin="$appdir/usr/bin/ruby"

# Bundle the non-glibc libraries libruby links against.
for lib in $(ldd "$appdir"/usr/lib/libruby.so.* | awk '/=> \//{print $3}' | grep -Ev '/(libc|libm|libpthread|libdl|librt|ld-linux|libgcc_s|libstdc\+\+)[.-]'); do
  install -m 0644 "$lib" "$appdir/usr/lib/"
done

# 2. The gem, built and installed with the bundled Ruby.
(cd "$root" && env -u GEM_HOME -u GEM_PATH -u RUBYOPT -u RUBYLIB -u BUNDLE_GEMFILE \
  "$ruby_bin" "$appdir/usr/bin/gem" build robotic_ruby.gemspec --output "$work/robotic_ruby.gem")
env -u GEM_HOME -u GEM_PATH -u RUBYOPT -u RUBYLIB -u BUNDLE_GEMFILE \
  "$ruby_bin" "$appdir/usr/bin/gem" install --no-document "$work/robotic_ruby.gem"
gem_dir=$(cd "$appdir" && ls -d usr/lib/ruby/gems/*/gems/robotic_ruby-"$version")

# 3. AppDir metadata, launcher and notices.
sed "s|@GEM_DIR@|$gem_dir|" "$root/packaging/linux/AppRun" > "$appdir/AppRun"
chmod +x "$appdir/AppRun"
install -m 0644 "$root/packaging/RoboticRuby.desktop" "$root/packaging/roboticruby.svg" "$appdir/"
install -D -m 0644 -t "$appdir/usr/share/licenses/roboticruby" "$root"/LICENSES/*.txt "$root/packaging/NOTICE.md"
install -D -m 0644 "$work/ruby-$ruby_version/COPYING" "$appdir/usr/share/licenses/ruby/COPYING"
install -D -m 0644 "$work/ruby-$ruby_version/BSDL" "$appdir/usr/share/licenses/ruby/BSDL"

# 4. AppImage with pinned tooling.
tool="$work/appimagetool.AppImage"
runtime="$work/appimage-runtime"
[ -f "$tool" ] || curl -fsSL --retry 3 \
  https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage -o "$tool"
[ -f "$runtime" ] || curl -fsSL --retry 3 \
  https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64 -o "$runtime"
printf '%s  %s\n' "$appimagetool_sha256" "$tool" "$runtime_sha256" "$runtime" | sha256sum -c -
chmod +x "$tool"
asset="$out/RoboticRuby-$version-linux-x86_64.AppImage"
APPIMAGE_EXTRACT_AND_RUN=1 ARCH=x86_64 "$tool" --no-appstream --runtime-file "$runtime" "$appdir" "$asset"
echo "$asset"
