;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-tokyo-night)
(setq doom-font (font-spec :family "Fira Code" :size 20))

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")
(after! org

  (setq org-todo-keywords
        '((sequence
           "TODO(t)"  ; A task that needs doing & is ready to do
           "PROJ(p)"  ; A project, which usually contains other tasks
           "REVIEW(r)"; A task waiting specificially for review
           "STRT(s)"  ; A task that is in progress
           "WAIT(w)"  ; Something external is holding up this task
           "HOLD(h)"  ; This task is paused/on hold because of me
           "IDEA(i)"  ; An unconfirmed and unapproved task or notion
           "|"
           "DONE(d)"  ; Task successfully completed
           "KILL(k)") ; Task was cancelled, aborted, or is no longer applicable
          (sequence
           "[ ](T)"   ; A task that needs doing
           "[-](S)"   ; Task is in progress
           "[?](W)"   ; Task is being held up or paused
           "|"
           "[X](D)")  ; Task was completed
          (sequence
           "|"
           "OKAY(o)"
           "YES(y)"
           "NO(n)"))
        )
  )

;; org super agenda
(setq org-agenda-custom-commands
      '(("u" "Super view"
         ((agenda ""
                  ((org-super-agenda-groups
                    '((:name "Today" :time-grid t :scheduled today)
                      (:name "Due today" :deadline today)))))
          (alltodo ""
                   ((org-super-agenda-groups
                     '((:name "Active" :tag "active")
                       (:name "Review" :todo "REVIEW")
                       (:name "Everything else" :anything t)))))))))

;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `after!' block, otherwise Doom's defaults may override your settings. E.g.
;;
;;   (after! PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look up their documentation).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `use-package!' for configuring packages
;; - `after!' for running code after a package has loaded
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

(after! which-key
  (setq which-key-idle-delay 0.1) ; shorter time to pop up SPC completion window
  (setq which-key-idle-secondary-delay 0.1) ; shorter time to pop up SPC completion window
  )


;; lsp-ui
(after! lsp-ui
  (setq lsp-ui-doc-enable t
        lsp-ui-doc-show-with-cursor t
        lsp-ui-doc-show-with-mouse t
        lsp-ui-doc-delay 0.1
        lsp-ui-doc-position 'at-point
        lsp-ui-doc-max-width 80
        lsp-ui-doc-max-height 20))

;; Notebooks.  .ipynb files open as `# %%' scripts via jupytext (code-cells)
;; and are converted back on save (outputs are dropped).  To run cells:
;; M-x jupyter-run-repl, then M-x jupyter-repl-associate-buffer in the script.
;; In org, use jupyter-python src blocks with a file header like
;;   #+PROPERTY: header-args:jupyter-python :session NAME :kernel KERNEL
(use-package! code-cells
  :hook ((python-mode python-ts-mode) . code-cells-mode-maybe)
  :config
  (map! :map code-cells-mode-map
        "M-p" #'code-cells-backward-cell
        "M-n" #'code-cells-forward-cell
        "C-c C-c" #'code-cells-eval
        [remap jupyter-eval-line-or-region] #'code-cells-eval)

  ;; code-cells reads the major mode from the notebook's kernelspec, so a new
  ;; (empty) .ipynb fails with (search-failed "{") and lands in
  ;; fundamental-mode.  Seed it with an empty Python notebook instead.
  (defadvice! +code-cells-seed-empty-notebook-a (&rest _)
    :before #'code-cells-convert-ipynb
    (when (zerop (buffer-size))
      (insert "{\"cells\": [], \"metadata\": {\"kernelspec\": {\"display_name\": \"Python 3\", \"language\": \"python\", \"name\": \"python3\"}}, \"nbformat\": 4, \"nbformat_minor\": 5}"))))

;; Make the REPL read like a notebook.  By default, evaluating from a script
;; flashes the last expression's value in the echo area, sends plots to a
;; *jupyter-display* popup, and shows rich-only results such as graphviz
;; graphs as their text repr.  With echo on, each evaluation becomes a REPL
;; cell with Out[n], inline PNG/SVG output included.  Output only goes to the
;; REPL, so make sure it's on screen.
(after! jupyter-repl
  (setq jupyter-repl-echo-eval-p t)
  (defadvice! +jupyter-repl-show-on-eval-a (&rest _)
    :before #'jupyter-eval-string
    (when (cl-typep jupyter-current-client 'jupyter-repl-client)
      (let ((repl (oref jupyter-current-client buffer)))
        (unless (get-buffer-window repl 'visible)
          (display-buffer repl '(nil (inhibit-same-window . t))))))))

;; Org 9.8 requires :pre-blank on drawers, which emacs-jupyter's RESULTS drawer
;; lacks, so inserting results fails with (wrong-type-argument wholenump nil).
;; Drop once https://github.com/emacs-jupyter/jupyter/issues/607 is fixed.
(defadvice! +jupyter-org--results-drawer-pre-blank-a (drawer)
  :filter-return #'jupyter-org-results-drawer
  (org-element-put-property drawer :pre-blank 0))

;; claude-code
(use-package! claude-code-ide
  :bind ("C-c C-'" . claude-code-ide-menu)
  :config
  (claude-code-ide-emacs-tools-setup))
(setq claude-code-ide-terminal-backend 'ghostel)

;; Jai: mode and grammar come from forks (see packages.el).  The grammar
;; fork carries a parser regenerated at ABI 14, because Debian's
;; libtree-sitter 0.22 can't load upstream's ABI 15 parser.
;; On a new machine: M-x treesit-install-language-grammar RET jai
(after! treesit
  (add-to-list 'treesit-language-source-alist
               '(jai "https://github.com/tjleing/tree-sitter-jai")))

(after! eglot
  (add-to-list 'eglot-server-programs '(jai-ts-mode . ("jailsp"))))
(add-hook 'jai-ts-mode-hook #'eglot-ensure)
                                        ;(set-eglot-client! 'jai-ts-mode '("jailsp"))
