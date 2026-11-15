# peek <img src="man/figures/logo.png" align="right" height="139" alt="peek hex sticker" />

<!-- badges: start -->
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

> Turns detection records from any survey into what was there and how often it was missed

Camera traps, electrofishing passes and environmental DNA samples all miss some of what is
present, so a species that was not detected is not a species that was absent. Monitoring that
informs a conservation or restoration decision has to say where a species occurs and how sure
that is. peek has no functions yet; the work under way to make it do that is in the
[open issues](https://github.com/NewGraphEnvironment/peek/issues).

## Installation

```r
pak::pak("NewGraphEnvironment/peek")
```

The repository is private until a well-tested release, so installing needs a GitHub token with
access to it (`GITHUB_PAT`). peek is under active development and its functions change
between releases (see [NEWS](https://github.com/NewGraphEnvironment/peek/blob/main/NEWS.md)). Pin a release for reproducible work:
`pak::pak("NewGraphEnvironment/peek@vX.Y.Z")`.

## Citation

```r
citation("peek")
```

The same entry is in [CITATION.cff](https://github.com/NewGraphEnvironment/peek/blob/main/CITATION.cff), which GitHub renders as "Cite this repository".

## License

MIT © New Graph Environment Ltd. See [LICENSE.md](https://github.com/NewGraphEnvironment/peek/blob/main/LICENSE.md).
