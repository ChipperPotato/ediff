# ediff

## Description

So let's say that we somehow got an EPUB from Adobe Digital Editions from one source and another source, they might actually contain the exact same file contents but the archive is different. This is just an example scenerio but EPUB files are really a special kind of ZIP archives. Differences in compression settings, timestamps, and file orderings makes regular hashing useless.

`ediff` is a a command-line utility written in Haskell for comparing the contents of EPUB files independently of the non-deterministic aspects of ZIP archives. Essentially, `ediff` computes a SHA-256 hash of each decompressed file within an EPUB and compares the resulting file manifests to identify difference without extracting the files to disk.

## Build

Run `$ cabal build` to build the project

## Documentation

Run `$ cabal haddock --open` to generate a reference for the API of the project.
