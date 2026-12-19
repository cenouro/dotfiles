;;; init.el ---  -*- lexical-binding: t; -*-

;;; Commentary:
;;
;; After experimenting for more than a year with a highly modular
;; `init.el', whose main purpose was to load a bunch of other
;; `init-*.el' files, I've decided to move most configurations back
;; here. Deciding how to divide things into separate files is too
;; cumbersome, and some files had very few lines.
;;
;; Configurations can still be grouped in dedicated `init-*.el' files
;; when doing so is self-evidently a viable option, such as when
;; setting up a programming language. Consider `init-ruby.el' as an
;; example; here is what it does (or, at least, what it was supposed
;; to do):
;;
;;   * installs an inferior shell and a package for viewing
;;     documentation;
;;   * tweaks some `compilation-mode' settings for working with Rails;
;;   * makes `eglot' work with Sorbet LSP (this also requires the
;;     ad-hoc advice `my/jsonrpc-connection-receive');
;;   * implements a skeleton for minitest
;;
;; It would be hard to argue in favor of moving all those settings to
;; `init.el'. Moreover, loading `init-ruby.el' could be deferred as a
;; whole, in a very simple way, and then loaded entirely if work is to
;; be done in a Ruby project.
;;
;; Regarding use-package:
;;
;; I've also decided to stop using `use-package'. Since it tries its
;; best to do the right thing, it's a very good package for those new
;; to Emacs and a lot can be learned from it's macro expansions.
;;
;; However, I've come to realize that use-package's keywords are no
;; better than simply using functions that do the same thing. The most
;; obvious example would be the `:custom' keyword vs `setopt'; even
;; before `setopt' was part of Emacs, I had implemented an ad-hoc
;; function that had the same behavior and signature.
;;
;; The point here is that I'd rather use `progn' and functions instead
;; of `use-package' keywords. And I also had this idea of using
;; keywords in `progn' for organization and labeling purposes.
;; Keywords are symbols that self-evaluate in Elisp, so they are
;; pretty much a no-op in `progn'.
;;

;;; Code:
;; These must be run before everything
(prog1 :essential-initialization
  (add-to-list 'load-path (locate-user-emacs-file "elisp"))
  (customize-set-variable 'custom-file "~/.emacs.d/custom.el"
                          "This must be set and loaded as early as possible.")
  (load custom-file))

(require 'init-functions)

(prog1 :xdg
  ;; Functions in this library don't seem to load automatically, so
  ;; it's better to require it as early as possible and also where
  ;; they are used.
  (require 'xdg))


(require 'init-package)


;;;; User Interface
;;
(prog1 :modus-themes
  (ensure-package 'modus-themes)
  (require 'modus-themes)
  (customize-set-variable 'modus-themes-prompts '(bold))
  (load-theme 'modus-operandi :no-confirm))

(prog1 :all-the-icons
  (ensure-vc-package
   'all-the-icons
   (github "domtronn/all-the-icons.el"))
  (when (display-graphic-p)
    (require 'all-the-icons)))

(prog1 :page-break-lines
  (ensure-package 'page-break-lines 'nongnu)
  (require 'page-break-lines)
  (my/add-to-list 'page-break-lines-modes 'makefile-gmake-mode)
  (global-page-break-lines-mode 1))

(prog1 :eldoc
  (setopt eldoc-echo-area-prefer-doc-buffer t
          eldoc-echo-area-use-multiline-p   3))

(prog1 :imenu
  (my/customize-set-variable
   "Although 'group is more pleasing to the eyes, it prevents group"
   "headings from being filtered and selected in the minibuffer,"
   "which is a problem in org-mode files."
   "With `imenu-level-separator' and `imenu-space-replacement'"
   "properly configured, 'prefix gets the job done very well."
   'imenu-flatten 'prefix)
  (setopt imenu-level-separator " > "
          imenu-space-replacement " ")
  (my/add-to-list
   "Safe value for use in init.el"
   'safe-local-variable-values
   '(imenu-generic-expression
     . ((nil "^(prog1 :\\(\\(\\w\\|-\\)+\\)" 1)))))

(prog1 :diminish
  (ensure-package 'diminish)
  (add-hook 'emacs-startup-hook
            #'(lambda ()
                (diminish 'auto-revert-mode)
                (diminish 'flyspell-mode)
                (diminish 'page-break-lines-mode)
                (diminish 'subword-mode))))

(prog1 :windmove
  (windmove-default-keybindings 'super)
  (windmove-swap-states-default-keybindings '(shift super)))

(prog1 :emacs
  (my/customize-set-variable
   "Follow symlinks to files in git repositories without asking for"
   "confirmation."
   'vc-follow-symlinks t)
  (keymap-global-set "M-o" #'other-window))


;;;; Completion
;;
(prog1 :vertico
  (ensure-package 'vertico)
  (vertico-mode 1))

(prog1 :marginalia
  (ensure-package 'marginalia)
  (marginalia-mode 1))

(prog1 :corfu
  (ensure-package 'corfu)
  (setopt tab-always-indent 'complete
          corfu-auto nil
          corfu-cycle t
          corfu-preview-current nil
          corfu-quit-at-boundary nil
          corfu-quit-no-match nil
          corfu-scroll-margin 3)
  (global-corfu-mode 1))

(prog1 :orderless
  (ensure-package 'orderless)
  (require 'orderless)
  (setopt completion-styles '(orderless basic)
          completion-category-overrides
          '((file (styles basic partial-completion))
            (eglot (styles orderless))
            (eglot-capf (styles orderless)))))

(prog1 :tempel
  (ensure-package 'tempel)
  (keymap-global-set "M-i" #'tempel-complete)
  (with-eval-after-load 'tempel
    (keymap-set tempel-map "M-n" #'tempel-next)
    (keymap-set tempel-map "M-p" #'tempel-previous)))


;;;; Version Control and Diffs
;;
(prog1 :changelog
  (customize-set-variable 'add-log-full-name "Mario Maia")
  (customize-set-variable 'add-log-mailing-address
                          "mario.mtbr+github@outlook.com")
  (my/customize-set-variable
   "Using t here results in a much more consistent and predictable"
   "behavior than using nil."
   'add-log-keep-changes-together t)
  (with-eval-after-load 'init-flymake
    (add-hook 'change-log-mode-hook #'my/flymake-languagetool-load)))

(prog1 :vc-git
  (customize-set-variable 'vc-git-diff-switches "--patience"))

(prog1 :ediff
  (customize-set-variable
   'ediff-window-setup-function
   #'ediff-setup-windows-plain "Don't use a separate frame")
  (customize-set-variable
   'ediff-split-window-function
   #'split-window-horizontally "Diff side-by-side"))

(prog1 :magit
  (ensure-package 'magit 'nongnu)
  (require 'magit)
  (setopt    git-commit-major-mode #'my/git-commit-mode)
  (add-hook 'git-commit-setup-hook #'git-commit-turn-on-auto-fill)
  (add-hook 'git-commit-setup-hook #'git-commit-turn-on-flyspell))


;;;; Programming Languages
;;
(prog1 :project
  (require 'project)
  ;; The most reasonable folder to store the project list file is
  ;; $XDG_STATE_HOME. According to the XDG Base Directory
  ;; Specification version 0.8 (8th May 2021):

  ;; "The $XDG_STATE_HOME contains state data that should persist
  ;; between (application) restarts, but that is not important or
  ;; portable enough to the user that it should be stored in
  ;; $XDG_DATA_HOME. It may contain:

  ;; * actions history (logs, history, recently used files, ...)

  ;; * current state of the application that can be reused on a
  ;;   restart (view, layout, open files, undo history, ...)"
  (setopt project-list-file "~/.local/state/emacs/projects"))

(prog1 :eglot
  (require 'eglot)
  (my/customize-set-variable
   "I've tested Eglot+Imenu a bit in a Ruby+Sorbet project and it"
   "bugs when *Rescan* is used, whereas Imenu works fine by itself."
   'eglot-stay-out-of '(imenu))
  (when (version<= emacs-version "30.2")
    (advice-add #'jsonrpc-connection-receive :before
                #'my/jsonrpc-connection-receive)))

(prog1 :prog-mode
  (add-hook 'prog-mode-hook #'flyspell-prog-mode)
  (add-hook 'prog-mode-hook #'(lambda () (setq truncate-lines t))))

(prog1 :hl-todo
  (ensure-vc-package 'hl-todo (github "tarsius/hl-todo"))
  (global-hl-todo-mode 1))

(prog1 :apache-mode
  (ensure-package 'apache-mode 'nongnu))

(prog1 :markdown-mode
  (ensure-package 'markdown-mode 'nongnu))

(prog1 :ssh-config-mode
  ;; Honestly, it's better and simpler to just use Vim or Neovim to
  ;; edit SSH configuration files: such files don't need to be edited
  ;; often enough to justify the installation of packages available
  ;; only through GitHub or MELPA.
  nil)

(prog1 :yaml-mode
  (ensure-package 'yaml-mode 'nongnu)
  (with-eval-after-load 'yaml-mode
    (add-hook 'yaml-mode-hook
              #'(lambda () (setq truncate-lines t)))))

(prog1 :asdf
  ;; See: https://www.emacswiki.org/emacs/ExecPath
  ;; See: https://mise.jdx.dev/ide-integration.html#emacs
  (let ((asdf-shims-path (expand-file-name ".asdf/shims" "~")))
    (setenv "PATH" (concat asdf-shims-path ":" (getenv "PATH")))
    (add-to-list 'exec-path asdf-shims-path)))

(prog1 :elisp
  (with-eval-after-load 'flymake
    (add-hook 'emacs-lisp-mode-hook
              #'elisp/flymake-mode-without-byte-compile)))

(prog1 :ruby-mode
  (ensure-package 'inf-ruby 'nongnu)
  (ensure-vc-package 'yari (github "hron/yari.el"))
  (with-eval-after-load 'ruby-mode
    (require 'init-ruby)))



(prog1 :bookmark
  (my/customize-set-variable
   "This ensures enough space for showing appended '[tags]' when"
   "`list-bookmarks' is used."
   'bookmark-bmenu-file-column 60)
  (setopt bookmark-default-file      "~/.local/share/emacs/bookmarks"
          bookmark-save-flag         1
          bookmark-automatically-show-annotations t)

  ;; `bookmark-save-flag' only works when bookmarks themselves are
  ;; modified, such as when a bookmark is renamed or added. It DOESN'T
  ;; work when the annotations of a bookmark are modified (in this
  ;; case, it will still save when Emacs exits). The following advice
  ;; ensures `bookmark-save' is called after annotations are modified.
  (advice-add 'bookmark-edit-annotation-confirm :after #'my/bookmark-save)

  (with-eval-after-load 'init-flymake
    (add-hook 'bookmark-edit-annotation-mode-hook #'my/flymake-languagetool-load)))


(prog1 :dired
  (with-eval-after-load 'dired
    ;; Using "o" for `dired-display-file' makes browsing more
    ;; comfortable and doable with only one hand in the keyboard: go
    ;; up and down with "n" and "p", and "preview" files with "o".
    (keymap-set dired-mode-map "C-o" #'dired-find-file-other-window)
    (keymap-set dired-mode-map "o"   #'dired-display-file)))

(prog1 :flyspell
  ;; Just a placeholder section, for now. Until my personal dictionary
  ;; becomes big enough, there is no reason to add it to version
  ;; control and further tweak this section.
  (setopt ispell-program-name   "aspell"
          ispell-silently-savep t))

(prog1 :org-mode
  (my/customize-set-variable
   "I've tried using -2, -1, 1 and 2. Each value has it's quirks, and"
   "my conclusion is that -2 is the clear winner. The problem with -1"
   "and 1 is that they add spacing between headings when there is a"
   "blank line after the first heading last paragraph. The problem"
   "with 2 is that blank lines can be considered as content for empty"
   "headings. -2 works like 2, which is what I want, without the"
   "empty headings shenanigans."
   'org-cycle-separator-lines -2)

  (setopt org-agenda-files '("~/Documents/org/")
          org-startup-indented t
          org-startup-folded 'show2levels
          org-enforce-todo-dependencies t
          org-enforce-todo-checkbox-dependencies t
          org-special-ctrl-a/e 'reversed
          org-ctrl-k-protect-subtree 'error
          org-fold-catch-invisible-edits 'error)
  (setopt org-todo-keywords
          '((sequence "TODO(t)" "WAITING(w)" "VERIFY(v)"
                      "|" "DONE(d)" "CANCELED(c)"))
          org-todo-keyword-faces
          '(("SKIP" . (:background "gold" :inherit org-done)))
          org-log-into-drawer t)

  (global-set-key (kbd "C-c a") #'org-agenda)
  (global-set-key (kbd "C-c c") #'org-capture)
  (global-set-key (kbd "C-c l") #'org-store-link)

  ;; It's important to use emacs-startup-hook here instead of
  ;; after-init-hook to ensure point will be correctly placed at the
  ;; end of the *scratch* buffer. For finer point control, use
  ;; `set-window-point'.
  ;; See: https://emacs.stackexchange.com/questions/21464/how-to-persistently-move-the-cursor-in-a-buffer-other-than-the-current-one
  (add-hook 'emacs-startup-hook #'org-agenda-list))


(prog1 :fortune-in-scratch-buffer
  ;; See: https://www.emacswiki.org/emacs/Fortune
  (when (executable-find "fortune")
    (customize-set-variable 'initial-scratch-message
                            (with-temp-buffer
                              (shell-command "fortune" t)
                              (let ((comment-start ";;"))
                                (comment-region (point-min) (point-max)))
                              (concat (buffer-string) "\n")))))


(require 'init-emacs)
(require 'init-flymake)


(provide 'init)
;;; init.el ends here

;; Local Variables:
;; imenu-generic-expression: ((nil "^(prog1 :\\(\\(\\w\\|-\\)+\\)" 1))
;; End:
