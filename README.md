## Artem's CV

### Requirements

* Haskell toolchain (cabal, ghc)
* LaTeX toolchain (latexmk to use the Makefile)


### Build

The main way to build this CV is via Nix: call `nix-build` to get `restult/cv.pdf`.
For convenience, `make` (and `make all`) does that plus it copies the result in CWD.

The nix-less way of building the CV is `make pdf`.
It assumes GHC has the necessary packages in its package database (the packages are listed in `default.nix`).
The easiest way to set this up is probably by doing `cabal install --lib package1 package2... --package-env .` manually.


### Publishing

The CV is at <https://cv.pelenitsyn.site>, which opens [`cv.pdf`](https://cv.pelenitsyn.site/cv.pdf); [`cv-teaching-first.pdf`](https://cv.pelenitsyn.site/cv-teaching-first.pdf) and [`cv.txt`](https://cv.pelenitsyn.site/cv.txt) are next to it.
Cloudflare serves it, so it stays up when GitHub does not.

* A push to `master` publishes it: the `publish` job in [the workflow](./.github/workflows).
* `make publish` does the same from my machine, with nothing of GitHub's, for when CI is down.

Both run [`publish.sh`](./publish.sh), which checks afterwards that the live files are the ones it sent.
A failed deploy leaves the previous version up.

The same files are also in the [`cv-head` release](https://github.com/ulysses4ever/cv/releases/tag/head), for the links that already point there.


### Architecture

I've been keeping this CV for many years as just a Latex file.
But then I got tired of navigating tons of Latex code to make simple updates.
I bit the bullet and harnessed a [template engine][wikipedia:template].
As a Haskell fan, naturally, I implemented a Haskell script ([`cv.hs`](./cv.hs)) that uses [Ginger][hackage:ginger] (a Haskell re-implementation of Python's Jinja) for templating (the template is [`cv.tex.ginger`](./cv.tex.ginger)).

[wikipedia:template]: https://en.wikipedia.org/wiki/Template_processor
[hackage:ginger]: https://hackage.haskell.org/package/ginger

The basic info about me is stored in the Haskell script itself.
The list of publications with DOI's (the thing that gets updated most of all these days) is in [`pubs.json`](./pubs.json), newest first.
Each entry needs `title`, `authors`, `venue`, `venueshort` and `year`; `doi`, `preprint`, `pdf`, `award` and `status` are optional (`"status": "submitted"` marks a paper under review: the homepage lists it under "In submission", the CV leaves it out), and a key `cv.hs` does not know stops the build rather than vanishing quietly.

I owe Ming-Ho Yee the [idea of radically separating data and representation][mingho:resume].
Though, the technical details are different: he uses Ruby and its ERB system for templating and YAML to store the data.
Ming-Ho also generates his homepage from the same source.
For the publications, I'm there: [my homepage](https://a.pelenitsyn.top)'s build fetches `pubs.json` from this repo and renders the same list.
The rest may follow one day…

[mingho:resume]: https://github.com/mhyee/resume
