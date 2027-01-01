.PHONY: package build-ipa check

IPA ?=
OUT ?= out/chrome-mod.ipa
GMAKE ?= gmake

package:
	$(GMAKE) -C theos clean package

build-ipa:
	@test -n "$(IPA)" || (echo "Usage: make build-ipa IPA=/path/to/decrypted-spotify.ipa [OUT=out/chrome-mod.ipa]" >&2; exit 2)
	./scripts/build-ipa.sh "$(IPA)" "$(OUT)"

check:
	cmake -S . -B build -DBUILD_TESTING=ON
	cmake --build build --config Release
	ctest --test-dir build --output-on-failure
