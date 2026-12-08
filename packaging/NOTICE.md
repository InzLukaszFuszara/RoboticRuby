# RoboticRuby package notices / Informacje licencyjne pakietu

RoboticRuby source code, the Ruby gem, the Rust extension and the diagnostic launcher are licensed under GPL-3.0-only. Documentation is licensed under CC BY-SA 4.0. The license texts are in this directory. Source code: https://github.com/InzLukaszFuszara/RoboticRuby

The Linux AppImage bundles MRI Ruby 3.3, distributed under the Ruby License or the 2-clause BSD License (`usr/share/licenses/ruby`), and its default gems under their own licenses. The Windows EXE bundles RubyInstaller Ruby 3.3 and its runtime libraries under their own licenses. Both packages also contain the `rb_sys` gem (MIT or Apache-2.0) used to build the extension, and Rust crates compiled into the extension: `magnus` and `rb-sys` (MIT) with their dependencies. `Cargo.lock` lists every crate and its version.

Kod źródłowy RoboticRuby, gem Ruby, rozszerzenie Rust i program diagnostyczny są dostępne na licencji GPL-3.0-only, a dokumentacja na licencji CC BY-SA 4.0. Pakiet AppImage zawiera MRI Ruby 3.3 (licencja Ruby lub BSD-2-Clause), a pakiet EXE Ruby z RubyInstaller. Oba pakiety zawierają gem `rb_sys` (MIT lub Apache-2.0) i skompilowane biblioteki Rust `magnus` i `rb-sys` (MIT) wraz z zależnościami. Pełna lista bibliotek i wersji znajduje się w `Cargo.lock`.
