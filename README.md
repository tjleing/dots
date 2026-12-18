# dots
dotfiles etc

## doom

[Doom Emacs](https://github.com/doomemacs/doomemacs) user config (`$DOOMDIR`).

Setup:

```sh
git clone https://github.com/tjleing/dots ~/dots
git clone --depth 1 https://github.com/doomemacs/doomemacs ~/.config/emacs
ln -s ~/dots/doom ~/.config/doom
~/.config/emacs/bin/doom install
```

On macOS, install Emacs and the tools `doom doctor` checks for first:

```sh
brew tap d12frosted/emacs-plus && brew trust d12frosted/emacs-plus
brew install d12frosted/emacs-plus/emacs-plus@31 ripgrep fd pyright go shfmt \
  markdown font-fira-code font-symbols-only-nerd-font
GOBIN=~/.local/bin go install golang.org/x/tools/gopls@latest  # + gomodifytags, gotests, gore
```

### Notebooks

Org `jupyter-python` blocks (`:lang (org +jupyter)`) and `.ipynb` files opened
as `# %%` scripts via [code-cells](https://github.com/astoff/code-cells.el).
The `jupyter` CLI needs `ipykernel` in its own env, because emacs-jupyter starts
a default kernel just to pick ports:

```sh
brew install uv automake libtool pkgconf  # last three build emacs-zmq
uv tool install jupyter-core --with jupyter-client --with ipykernel
uv tool install jupytext
# Per project: register its venv as a kernel
.venv/bin/python -m ipykernel install --user --name NAME
```

emacs-zmq has no prebuilt module for recent macOS. When Emacs asks, let it
build one; that needs the autotools above.

In an org file:

```org
#+PROPERTY: header-args:jupyter-python :session NAME :kernel NAME
```

For a `.py`/`.ipynb` buffer: `M-x jupyter-run-repl`, then
`M-x jupyter-repl-associate-buffer`. `C-c C-c` evaluates the cell and
`M-n`/`M-p` move between cells. Evaluated cells are echoed into the REPL,
which shows their output (last-expression values, plots, graphviz) inline.

### Jai

Uses forks of [jai-ts-mode](https://github.com/tjleing/jai-ts-mode) (installed
by `doom sync`) and [tree-sitter-jai](https://github.com/tjleing/tree-sitter-jai)
(parser regenerated at ABI 14 for Debian's libtree-sitter 0.22).
Install the grammar once per machine:

```
M-x treesit-install-language-grammar RET jai
```

The LSP is `jailsp` (Jacket), which must be on `PATH`.
