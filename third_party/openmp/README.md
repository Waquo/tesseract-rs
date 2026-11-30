# Windows OpenMP runtimes

These DLLs are upstream LLVM OpenMP builds for use beside an MSVC executable
that imports the corresponding `libomp140` filename. Both use the Microsoft
Visual C++ runtime. See the [CLI installation example](../../cli/README.md#windows-with-openmp).

| File | Source | SHA-256 |
| --- | --- | --- |
| `x64/libomp140.x86_64.dll` | `libomp140.x86_64.dll` from [Gufo v0.38.0](https://github.com/gufo-org/gufo/releases/tag/v0.38.0), asset `gufo-v0.38.0-windows-x86_64.zip` | `67bb0cf50a3b461016ea3f1d835854a87a12e9fc64c7ff7f121f1768e9753ec9` |
| `arm64/libomp140.aarch64.dll` | `Library/bin/libomp.dll` from [conda-forge llvm-openmp 23.1.6 h4eb1551_0](https://conda.anaconda.org/conda-forge/win-arm64/llvm-openmp-23.1.6-h4eb1551_0.conda), renamed without changing its contents | `13aa0015411e327bd8e2bb4b04b53e40b16cd8c08b09fcd98e9717b11e602607` |

- Gufo's `llvm-openmp-version.txt` identifies [LLVM OpenMP 18.1.8, revision `3b5b5c1`](https://github.com/llvm/llvm-project/tree/3b5b5c1ec4a3095ab096dd780e84d7ab81f3d7ff/openmp), built with `OPENMP_MSVC_NAME_SCHEME=ON`. The adjacent license is copied from the release.
- The ARM64 package metadata and recipe identify [LLVM `llvmorg-23.1.6`](https://github.com/llvm/llvm-project/tree/llvmorg-23.1.6/openmp) as the source. The adjacent license comes from `info/licenses/openmp/LICENSE.TXT` in the package metadata archive.
