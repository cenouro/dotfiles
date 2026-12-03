;;; init-ruby.el ---  -*- lexical-binding: t; -*-

;;; Commentary:

;;; Code:
(add-to-list 'auto-mode-alist '("/\\.irbrc\\'" . ruby-mode))


(add-hook 'ruby-mode-hook #'inf-ruby-minor-mode)
(define-key ruby-mode-map (kbd "C-c C-s") #'inf-ruby-console-auto)


(define-key ruby-mode-map (kbd "C-c ?") #'yari)


(with-eval-after-load 'compile
  (add-hook 'ruby-mode-hook
            #'(lambda () (setq-local compile-command "bundle exec rake test")))
  (add-to-list 'compilation-error-regexp-alist-alist
               '(rails-minitest-failure "\\[\\(.*?.rb\\):\\([0-9]+\\)\\]:$" 1 2))
  (add-to-list 'compilation-error-regexp-alist 'rails-minitest-failure)
  (font-lock-add-keywords 'compilation-mode
                          '(("^Expected" . 'compilation-error)
                            ("false\\|true\\|truthy\\|nil"
                             . 'font-lock-constant-face))))


(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               `(ruby-mode . ("bundle" "exec"
                              ,(if (executable-find "watchman")
                                   "srb tc --lsp"
                                 "srb tc --lsp --disable-watchman")))))


(define-skeleton minitest-skeleton
  "Skeleton for test_*.rb and *_test.rb minitest files."
  nil
  "# typed: true" \n
  "# frozen_string_literal: true" \n \n
  "require 'test_helper'" \n \n
  (when (string-match-p (rx (and bos "test_")) (buffer-name))
    (format "class Test%s"
            (replace-regexp-in-string (rx (or (and bos "test_")
                                              "-"
                                              "_"
                                              (and ".rb" eos)))
                                      "" (capitalize (buffer-name)))))
  (when (string-match-p (rx (and "_test.rb" eos)) (buffer-name))
    (format "class %sTest"
            (replace-regexp-in-string (rx (or "-"
                                              "_"
                                              (and "test.rb" eos)))
                                      "" (capitalize (buffer-name)))))
  " < Minitest::Test" \n
  "def test_" _ > \n
  "end" > \n
  "end" > "\n")


(provide 'init-ruby)
;;; init-ruby.el ends here
