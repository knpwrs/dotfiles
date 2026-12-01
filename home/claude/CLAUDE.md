# Global instructions

## Git

- Before committing a new or changed image, optimize it in place (both tools are installed with
  Homebrew). Do this in every repo, including screenshots and generated images.
  - PNG: `oxipng -o max --strip safe <file>`
  - JPEG (`.jpg`, `.jpeg`): `jpegoptim --strip-all <file>` (lossless; it also removes EXIF data
    such as GPS location)
