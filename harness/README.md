# Build and runtime harnesses

The IPA pipeline validates archive structure and the Spotify bundle identifier before injection. The Theos package still needs a macOS/Xcode build and device-side runtime validation. Add a dedicated harness for each new private Spotify integration before enabling it in the production tweak; do not treat a successful compile as proof that the runtime class or selector exists.
