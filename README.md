# llama.cpp-vendored-android

Builds an Android AAR (and demo APK), plus a plain headers+libs devkit
tarball, arm64-v8a / aarch64 only, from
[llama.cpp](https://github.com/ggml-org/llama.cpp), pinned to the upstream
ref recorded in [`version.json`](version.json).

This repo does **not** vendor llama.cpp's C/C++ sources. Instead, at build
time it checks out the pinned upstream ref and overlays [`android/`](android)
(the Gradle project — a `lib` module that builds the AAR, plus a demo `app`
module) on top of it at `examples/llama.android`, matching the layout
upstream's own Android project expects.

## Building locally

```sh
./scripts/prepare.sh                                  # clones upstream into build/upstream and overlays android/
cd build/upstream/examples/llama.android
./gradlew :lib:assembleRelease :app:assembleRelease    # AAR + demo APK
```

The AAR lands at
`build/upstream/examples/llama.android/lib/build/outputs/aar/lib-release.aar`,
the (unsigned) demo APK at
`build/upstream/examples/llama.android/app/build/outputs/apk/release/app-release-unsigned.apk`.

## The devkit tarball

The AAR bundles compiled `.so`s plus a Kotlin API (`com.arm.aichat.InferenceEngine`
etc.) — it does not include llama.cpp's C/C++ headers. Consumers that talk to
llama.cpp's C API directly (bypassing the AAR's Kotlin wrapper) need those
headers instead, so CI also builds `llama-<version>-android-aarch64-devkit.tar.gz`:
a plain `cmake --install` of llama.cpp itself (no Gradle/AGP, no `android/`
overlay involved) containing

```
llama.cpp/
├── include/       (llama.h, ggml.h, ...)
└── lib/
    ├── libllama.so
    ├── libggml.so
    ├── libggml-base.so
    └── libggml-cpu.so
```

## Releasing

Bump `version` (and `upstream_ref` if pulling in a newer llama.cpp — upstream
tags releases as `bNNNN` build numbers, not semver) in `version.json` and
push to `master`. `.github/workflows/release.yml` builds the AAR, APK, and
devkit tarball, tags the repo with the `version` field, and publishes a
GitHub release with all three attached. It can also be run manually via
`workflow_dispatch`.

## Layout

- `version.json` — pins the upstream llama.cpp ref/version to build against.
- `android/` — the Gradle project (`lib` = AAR, `app` = demo app), copied
  into the upstream checkout at build time.
- `scripts/prepare.sh` — checks out upstream and performs the overlay; used
  by both local builds and CI.
- `.github/workflows/release.yml` — builds and publishes the AAR, APK, and
  devkit tarball.
