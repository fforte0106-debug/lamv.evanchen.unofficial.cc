# MIT 18.02: Linear Algebra and Multivariable Calculus (LAMV)

18.02 is multivariable calculus at MIT.
Originally, this was a repository for [DLC](https://w.wiki/B6m3)'s
that I wrote when teaching 18.02 recitation.
Gradually, it involved into a separate textbook,
now published by [MIT OpenCourseWare](https://ocw.mit.edu/courses/res-18-016-multivariable-calculus-recitation-notes-fall-2024/).

## Download links

- [Full PDF textbook (500 pages)](https://web.evanchen.cc/textbooks/lamv.pdf)
- [Accessible HTML version (experimental)](https://lamv.evanchen.cc)
- [Historical 18.02 recitation page](https://web.evanchen.cc/lamv.html)

## License and contributing

Per MIT OpenCourseWare, we use [CC BY-NC-SA 4.0](LICENSE).
Issues and pull requests are welcome, see [CONTRIBUTING](CONTRIBUTING.md).

## Fan translations

The [CC BY-NC-SA 4.0 license](LICENSE) permits
noncommercial fan translations of the book under compatible licenses.
So far we have:

- Simplified Chinese: <https://github.com/Madin-David/lamv-zh>

## Build process

### Install Typst and packages

The main text is written in [Typst 0.15](https://typst.app).
It uses the custom package
[evan@1.0.0](https://github.com/vEnhance/dotfiles/blob/main/typst/packages/local/evan/1.0.0).
The command `make install-evan` will try to download this for you.
Or you can manually place the relevant files in
`~/.local/share/typst/packages/local/`.

### Asymptote

The figures are all in `figures/`.
These are [Asymptote figures](https://web.evanchen.cc/asyguide.html).

### Compiling

Run `make all` for most targets.
LaTeX should be compiled separately using e.g. `latexmk`.
