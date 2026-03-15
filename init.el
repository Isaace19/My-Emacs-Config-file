;;; GENERAL WARNING, THIS CONFIG FILE IS MERELY A SUGGESTION AS TO
;;; HOW TO CONFIGRE YOUR OWN EMACS. SO MIGHT NOT WORK ON YOUR MACHINE
;;; working on editing my emacs config file following tsoding's video
;;; 02/06/2026 - Something broke my damn config. 

;;; --- System & Package Setup ---

;; Fix AUCTeX/LaTeX issues
(setq site-run-file nil)

;; Disable backup and auto-save files (Git is better)
(setq make-backup-files nil
      auto-save-default nil)


;; disable lock files entirely
(setq create-lockfiles nil)

;; disable all packup files entirely
(setq make-backup-files nil)

;; optional - send all backups to a directory
;; (setq backup-directory-alist '((",") . "~/.emacs.d/backups")))

;; Package Management
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
;; (package-initialize)

;; Ensure themes are installed
(unless package-archive-contents (package-refresh-contents))
(dolist (pkg '(gruber-darker-theme hima-theme))
  (unless (package-installed-p pkg)
    (package-install pkg)))

;;; --- UI & Editor Behavior ---

;; Set Font
(set-face-attribute 'default nil
                    :family "Iosevka"
                    :height 120
                    :weight 'normal
                    :width 'normal)

;; Minimalist UI
(setq inhibit-startup-message t
      initial-scratch-message nil
      scroll-step 1
      scroll-conservatively 10000)

(tool-bar-mode -1)
(menu-bar-mode -1)
(scroll-bar-mode -1)
(global-display-line-numbers-mode)
(electric-pair-mode t)

;; emacs stroustrup style of C++
(setq c-default-style "stroustrup")

;;; --- External Tools (Slime & Org) ---

;; Slime/SBCL
(load (expand-file-name "~/.quicklisp/slime-helper.el"))
(setq inferior-lisp-program "sbcl")


;; adding in pdf tools to allow for reading in emacs
(use-package pdf-tools
  :ensure t
  :magic ("%PDF" . pdf-view-mode)
  :config
  (pdf-tools-install)
  (setq-default pdf-view-display-size 'fit-page)
  
  ;; Force line numbers OFF in PDF buffers to stop the warnings
  (add-hook 'pdf-view-mode-hook (lambda () (display-line-numbers-mode -1)))
  
  ;; Improve rendering on Fedora (Cairos/Poppler)
  (setq pdf-view-use-imagemagick nil) 
  
  :bind (:map pdf-view-mode-map
              ("C-s" . isearch-forward)
              ("C-c m" . pdf-view-midnight-minor-mode) ;; New binding: Ctrl-c then m
              ("C-c C-r" . pdf-view-reset-zoom)))     ;; Reset zoom if it gets weird

;; adding in epub support as well because lots of books are epub
(use-package nov
  :ensure t
  :config
  (add-to-list 'auto-mode-alist '("\\.epub\\'" . nov-mode))
  ;; Optional: nicer rendering
  (setq nov-text-width 80
        nov-variable-pitch t))

;; add in some org-pdf-tools to help with workflow
(use-package org-pdftools
  :ensure t
  :hook ((org-mode . org-pdftools-setup-link)))

;; experimental - apparently will make viewing pdf and epubs faster

;; Leader key setup (optional but clean)
(define-key key-translation-map (kbd "C-SPC") 'my/leader-keymap)
(defvar my/leader-keymap (make-sparse-keymap))

;; PDF/EPUB navigation
(define-key my/leader-keymap (kbd "p") 'pdf-isearch-forward) ; Search PDF text
(define-key my/leader-keymap (kbd "e") 'nov-next-page)       ; Next EPUB page
(define-key my/leader-keymap (kbd "E") 'nov-previous-page)

;; Org capture for notes (see template below)
(define-key my/leader-keymap (kbd "n") 'org-capture)

;; Quick link insertion in Org buffer
(define-key org-mode-map (kbd "C-c l") 'org-pdftools-create-link) ; Copy PDF link

;; Org-mode
(setq org-directory "~/Documents/org")
(unless (file-exists-p org-directory)
  (make-directory org-directory t))
(setq org-default-notes-file (concat org-directory "/classes.org"))

;; set up org-capture
(setq org-capture-templates
      '(("n" "Note" entry (file+headline "~/notes/inbox.org" "Inbox")
         "* %?\n  - Source: %a\n  - Captured: %U"
         :empty-lines 1)
        ("p" "PDF Note" entry (file+headline "~/notes/inbox.org" "Inbox")
         "* %?\n  - PDF: [[%a][Link]]\n  - Page: %:pdfpage\n  - Captured: %U"
         :empty-lines 1
         :if-new (file+headline "~/notes/inbox.org" "Inbox"))))

;; LaTeX Export (XeLaTeX twice for TOC/Refs)
(setq org-latex-pdf-process
      '("xelatex -interaction nonstopmode -output-directory %o %f"
        "xelatex -interaction nonstopmode -output-directory %o %f"))

;; magit logic and setting up melpa proeprly
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(unless (package-installed-p 'magit)
  (package-refresh-contents)
  (package-install 'magit))

;; set global key of magit
(global-set-key (kbd "C-x g") 'magit-status)

;; setting up stock vertico and orderless for minibuffer completions
;; this is just a vanilla rip off the github
;; Enable Vertico.
(use-package vertico
  :custom
  (vertico-scroll-margin 0) ;; Different scroll margin
  (vertico-count 20) ;; Show more candidates
  (vertico-resize t) ;; Grow and shrink the Vertico minibuffer
  (vertico-cycle t) ;; Enable cycling for `vertico-next/previous'
  :init
  (vertico-mode))

;; Persist history over Emacs restarts. Vertico sorts by history position.
(use-package savehist
  :init
  (savehist-mode))

;; Emacs minibuffer configurations.
(use-package emacs
  :custom
  ;; Enable context menu. `vertico-multiform-mode' adds a menu in the minibuffer
  ;; to switch display modes.
  (context-menu-mode t)
  ;; Support opening new minibuffers from inside existing minibuffers.
  (enable-recursive-minibuffers t)
  ;; Hide commands in M-x which do not work in the current mode.  Vertico
  ;; commands are hidden in normal buffers. This setting is useful beyond
  ;; Vertico.
  (read-extended-command-predicate #'command-completion-default-include-p)
  ;; Do not allow the cursor in the minibuffer prompt
  (minibuffer-prompt-properties
   '(read-only t cursor-intangible t face minibuffer-prompt)))

;; Optionally use the `orderless' completion style.
(use-package orderless
  :custom
  ;; Configure a custom style dispatcher (see the Consult wiki)
  ;; (orderless-style-dispatchers '(+orderless-consult-dispatch orderless-affix-dispatch))
  ;; (orderless-component-separator #'orderless-escapable-split-on-space)
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-category-defaults nil) ;; Disable defaults, use our settings
  (completion-pcm-leading-wildcard t)) ;; Emacs 31: partial-completion behaves like substring


;;; --- Theme Toggle Logic ---

(defun my/toggle-theme ()
  "Robustly toggle between gruber-darker and hima."
  (interactive)
  (if (member 'gruber-darker custom-enabled-themes)
      (progn
        (mapc #'disable-theme custom-enabled-themes)
        (load-theme 'hima t))
    (progn
      (mapc #'disable-theme custom-enabled-themes)
      (load-theme 'gruber-darker t)))
  (message "Switched to %s" (car custom-enabled-themes)))

;; Bind to F12
(global-set-key (kbd "<f12>") 'my/toggle-theme)

;; Load initial theme
(load-theme 'gruber-darker t)

;;; --- Custom System Generated (Leave at bottom) ---

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-enabled-themes '(gruber-darker))
 '(custom-safe-themes
   '("5a0ddbd75929d24f5ef34944d78789c6c3421aa943c15218bac791c199fc897d"
     "8363207a952efb78e917230f5a4d3326b2916c63237c1f61d7e5fe07def8d378"
     "e13beeb34b932f309fb2c360a04a460821ca99fe58f69e65557d6c1b10ba18c7"
     "d5fd482fcb0fe42e849caba275a01d4925e422963d1cd165565b31d3f4189c87"
     "8bbe58320d4e14ee7946c139ed595a5fea0fe3d5ad65086f6050a6ba408371bd"
     "47e9b0567f95312468b477f62294a00bfe59e278ebaee0dde69685a4886aaf54"
     default))
 '(package-selected-packages
   '(auctex company flycheck gruber-darker-theme gruvbox-theme
	    highlight-numbers highlight-symbol hima-theme imenu-list
	    lsp-ivy lsp-ui magit nov now orderless org-latex-impatient
	    org-modern org-noter-pdftools org-pdftools org-scrum
	    pdf-tools ripgrep treemacs-projectile vertico vterm)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
