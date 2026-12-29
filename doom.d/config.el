;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
(setq user-full-name "Antoine Laurent"
      user-mail-address "antoine@famille-laurent.com")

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
                                        ; (setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light))
                                        ; doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
(setq doom-font (font-spec :family "FiraCode Nerd Font Mono" :size 12 :weight 'semi-light)
      doom-unicode-font (font-spec :family "FiraCode Nerd Font Mono" :size 12 :weight 'semi-light)
      doom-variable-pitch-font (font-spec :family "FiraCode Nerd Font Mono" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)
(add-to-list 'default-frame-alist '(undecorated . t))

;; Display

;; Allow mixed fonts in a buffer. This is particularly useful for Org mode,
;; so I can mix source and prose blocks in the same document. I also manually
;; enable solaire-mode in Org mode as a workaround for font scaling not 
;; working properly.

(add-hook! 'org-mode-hook #'mixed-pitch-mode)
;;(add-hook! 'org-mode-hook #'solaire-mojde)
(setq mixed-pitch-variable-pitch-cursor nil)


;; (setq doom-theme 'spacemacs-light)
(setq doom-theme 'doom-palenight)

;; maximize windows
(setq frame-resize-pixelwise t)
(add-to-list 'default-frame-alist '(fullscreen . maximized))
;; doesn't work on WSL with multiple screen
;; (add-hook 'window-setup-hook #'toggle-frame-maximized)
;; (add-hook 'window-setup-hook #'toggle-frame-fullscreen)

(custom-set-faces!
  '(doom-dashboard-banner :inherit default)
  '(doom-dashboard-loaded :inherit default))
;;(setq spacemacs-theme-comment-bg nil)

;; Truncate lines in ivy childframes
;; (setq posframe-arghandler
;;       (lambda (buffer-or-name key value)
;;         (or (and (eq key :lines-truncate)
;;                  (equal ivy-posframe-buffer
;;                         (if (stringp buffer-or-name)
;;                             buffer-or-name
;;                           (buffer-name buffer-or-name)))
;;                  t)
;;             value)))

;; word count
(setq doom-modeline-enable-word-count t)

;; Variables paths
(setq al/local-root
      (if (string-equal system-type "windows-nt")
          "C:/Users/alaurent"
        "~/"))
(setq al/org-dir (expand-file-name "org" al/local-root))
;;(setq al/org-brain-path (expand-file-name "brain" al/org-dir))
(setq al/projects (expand-file-name "projects" al/local-root))

(after! exec-path-from-shell
  (exec-path-from-shell-initialize))

;; Org mode
(after! org
  (add-hook 'org-mode-hook (lambda () (electric-indent-local-mode -1)))
  (setq org-todo-keywords
        '((sequence "TODO(t!)" "TODAY(a!)" "NEXT(n!)" "STARTED(s!)" "IN-PROGRESS(p!)" "UNDERWAY(u!)" "WAITING(w@)" "SOMEDAY(o!)" "MAYBE(m!)" "|" "DONE(d@)" "CANCELED(c@)")
          (sequence "CHECK(k!)" "|" "DONE(d@)")
          (sequence "TO-READ(r!)" "READING(R!)" "|" "HAVE-READ(d@)")
          (sequence "TO-WATCH(!)" "WATCHING(!)" "SEEN(!)")))
  (setq org-imenu-depth 7)
  (setq org-ellipsis " ▾ ")
  (setq org-superstar-headline-bullets-list '("⁖"))
  ;;(add-hook! 'org-mode-hook #'mixed-pitch-mode)
  ;;(add-hook! 'org-mode-hook #'olivetti-mode)
  (setq org-babel-python-command "python3")
  (setq org-plantuml-jar-path (expand-file-name "~/.local/bin/plantuml/plantuml-1.2025.1.jar"))
  (setq org-cycle-separator-lines 1)
  (setq org-edit-src-content-indentation 0)
  (setq org-export-initial-scope 'subtree)
  (setq org-image-actual-width 400)
  (setq org-src-window-setup 'current-window)
  (setq org-startup-indented t)
  (setq org-log-done t)
  (setq org-log-into-drawer t))

;; remove completion when writting
(defun al/adjust-org-company-backends ()
  (remove-hook 'after-change-major-mode-hook '+company-init-backends-h)
  (setq-local company-backends nil))
(add-hook! org-mode (al/adjust-org-company-backends))
(add-hook! markdown-mode (al/adjust-org-company-backends))

(add-hook! org-mode :append
           #'visual-line-mode
           #'variable-pitch-mode)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory al/org-dir
      ;; I'm not sure how to use this
      ;; org-id-locations-file (expand-file-name ".orgids" al/org-dir)
      ;; org-id-locations-file-relative t
      org-roam-directory (expand-file-name "roam" al/org-dir))

(setq org-agenda-files (list al/org-dir))

(after! org-capture
  (setq org-capture-templates
        '(("b" "Basic task for future review" entry
           (file+headline "tasks.org" "Basic tasks that need to be reviewed")
           "* %^{Title}\n:PROPERTIES:\n:CAPTURED: %U\n:END:\n\n%i%l"
           :empty-lines 0)

          ("w" "Work")
          ("wt" "Task or assignment" entry
           (file+headline "work.org" "Tasks and assignments")
           "\n\n* TODO [#A] %^{Title} :@work:\nSCHEDULED: %^t\n:PROPERTIES:\n:CAPTURED: %U\n:END:\n\n%i%?"
           :empty-lines 0)

          ("wm" "Meeting, event, appointment" entry
           (file+headline "work.org" "Meetings, events, and appointments")
           "\n\n* MEET [#A] %^{Title} :@work:\nSCHEDULED: %^T\n:PROPERTIES:\n:CAPTURED: %U\n:END:\n\n%i%?"
           :empty-lines 0)

          ("t" "Task with a due date" entry
           (file+headline "tasks.org" "Task list with a date")
           "\n\n* %^{Scope of task||TODO|STUDY|MEET} %^{Title} %^g\nSCHEDULED: %^t\n:PROPERTIES:\n:CAPTURED: %U\n:END:\n\n%i%?"
           :empty-lines 0)

          ("j" "Journal" entry
           (file+olp+datetree "journal.org")
           "* %?\n"
           :empty-lines 0))))

(after! org-capture
  (defvar al/hugo-blog-org-dir
    (expand-file-name "alaurent34.github.io/content-org/blog" al/projects)
    "Directory holding per-post ox-hugo bundles.")

  (defvar al/hugo--capture-file nil
    "Target file path for the in-progress Hugo post capture.")

  (defun al/hugo-new-post-template ()
    "Prompt for Hugo post metadata and return the `org-capture' template string."
    (require 'ox-hugo)
    (let* ((title (string-trim (read-string "Post title: ")))
           (_ (when (string-empty-p title)
                (user-error "Post title cannot be empty")))
           (slug (string-trim (read-string "Slug: " (org-hugo-slug title))))
           (_ (when (string-empty-p slug)
                (user-error "Post slug cannot be empty")))
           (file (expand-file-name (format "%s/index.org" slug) al/hugo-blog-org-dir))
           (_ (when (file-exists-p file)
                (user-error "Post already exists: %s" file)))
           (categories (string-join
                        (completing-read-multiple
                         "Categories (comma-separated, e.g. tech,urban): "
                         '("tech" "food" "urban"))
                        " "))
           (lang (completing-read "Language: " '("en" "fr") nil t nil nil "en"))
           (description (string-trim (read-string "Description (optional): "))))
      (setq al/hugo--capture-file file)
      (mapconcat
       #'identity
       (list (format "#+title: %s" title)
             "#+date: %<%Y-%m-%d>"
             (if (string-empty-p description)
                 "#+description:"
               (format "#+description: %s" description))
             (if (string-empty-p categories)
                 "#+hugo_categories:"
               (format "#+hugo_categories: %s" categories))
             "#+hugo_tags:"
             "#+hugo_draft: true"
             (format "#+hugo_custom_front_matter: :lang %s" lang)
             (format "#+hugo_bundle: %s" slug)
             "#+export_file_name: index"
             ""
             "%?\n")
       "\n")))

  (defun al/hugo-new-post-file ()
    "Create the bundle directory for the captured post and return its path."
    (unless al/hugo--capture-file
      (user-error "No Hugo post capture in progress"))
    (make-directory (file-name-directory al/hugo--capture-file) t)
    al/hugo--capture-file)

  (defun al/hugo-prepare-finalize ()
    "Avoid saving an empty file if the Hugo post capture was aborted."
    (when org-note-abort
      (org-capture-put :no-save t)))

  (defun al/hugo-after-finalize ()
    "Remove the empty bundle directory if the Hugo post capture was aborted."
    (when (and org-note-abort al/hugo--capture-file)
      (ignore-errors
        (delete-directory (file-name-directory al/hugo--capture-file))))
    (setq al/hugo--capture-file nil))

  (setq org-capture-templates (assoc-delete-all "h" org-capture-templates))
  (add-to-list 'org-capture-templates
               '("h" "Hugo post" plain
                 (file al/hugo-new-post-file)
                 (function al/hugo-new-post-template)
                 :prepare-finalize al/hugo-prepare-finalize
                 :after-finalize al/hugo-after-finalize
                 :empty-lines 0)))

(use-package org-web-tools
  :commands org-web-tools-insert-link-for-url)

(after! org-roam
  
  ;; Keep the DB in sync automatically
  (org-roam-db-autosync-mode)
  
  ;; Show backlinks panel automatically when opening a note
  (add-hook 'org-roam-mode-hook #'org-roam-buffer-toggle)
  
  ;; Note template: simple timestamped file
  (setq org-roam-capture-templates
        '(("n" "note" plain "%?"
           :target (file+head "%<%Y%m%d%H%M%S>-${slug}.org"
                              "#+title: ${title}\n#+date: %U\n\n")
           :unnarrowed t)
          
          ("i" "inbox" plain "* %?"
           :target (file+head "inbox.org"
                              "#+title: Inbox\n")
           :unnarrowed t)))
  
  ;; Daily notes template 
  (setq org-roam-dailies-capture-templates
        '(("d" "daily" entry "* %?"
           :target (file+head "%<%Y-%m-%d>.org"
                              "#+title: %<%Y-%m-%d>\n\n* Tasks\n\n* Notes\n\n"))))
  
  (setq org-roam-dailies-directory "daily/")
  
  ;; Keybinds
  (map! :leader
        :prefix ("n r" . "roam")
        "c" (lambda ()                         ; quick inbox capture
              (interactive)
              (org-roam-capture- :node (org-roam-node-create)
                                 :templates '(("i" "inbox" plain "* %?"
                                               :target (file+head "inbox.org" "#+title: Inbox\n")
                                               :unnarrowed t))))))

(after! org-agenda
  ;; (setq org-agenda-prefix-format
  ;;       '((agenda . " %i %-12:c%?-12t% s")
  ;;         ;; Indent todo items by level to show nesting
  ;;         (todo . " %i %-12:c%l")
  ;;         (tags . " %i %-12:c")
  ;;        (search . " %i %-12:c")))
  (setq org-agenda-include-diary t))

(use-package! org-super-agenda
  :after org-agenda
  :config
  (setq org-super-agenda-groups '((:auto-dir-name t)))
  (org-super-agenda-mode))

(use-package! org-archive
  :after org
  :config
  (setq org-archive-location "archive.org::datetree/"))

(after! org-clock
  (setq org-clock-persist t)
  (org-clock-persistence-insinuate))

(use-package! ox-hugo
  :after ox
  :config
  (setq org-hugo-use-code-for-kbd t))

(defun zz/org-reformat-buffer ()
  (interactive)
  (when (y-or-n-p "Really format current buffer? ")
    (let ((document (org-element-interpret-data (org-element-parse-buffer))))
      (erase-buffer)
      (insert document)
      (goto-char (point-min)))))

(use-package org-pandoc-import)

(after! dap-mode
  (require 'dap-python)
  (setq dap-python-debugger 'debugpy)
  (dap-register-debug-template "lapin-study"
                               (list :type "python"
                                     :args "${file}"
                                     :target-module "launch-study"
                                     :module "lapin"
                                     :cwd (expand-file-name "~/repos/lapin")
                                     :env '(("DEBUG" . "1"))
                                     :request "launch"
                                     :name "LAPIN"))
  )

;; LSP inlay hints
(after! lsp-mode
  (setq lsp-inlay-hints-enable t)
  (add-hook 'lsp-mode-hook #'lsp-inlay-hints-mode))

;; Narrow buffer
(use-package! olivetti
  :custom
  (setq olivetti-body-width 180)
  :config
  (setq-default olivetti-body-width 180)
  (add-hook 'mixed-pitch-mode-hook  (lambda () (setq-local olivetti-body-width 180))))

(use-package! auto-olivetti
  :custom
  (auto-olivetti-enabled-modes '(text-mode helpful-mode ibuffer-mode image-mode)) ;;prog-mode
  :config
  (auto-olivetti-mode))

(after! org
  (org-babel-do-load-languages
   'org-babel-load-languages
   '(
     (awk . t)
     (calc .t)
     (C . t)
     (emacs-lisp . t)
     (haskell . t)
     (gnuplot . t)
     (latex . t)
     ;;(ledger . t)
     (js . t)
     (haskell . t)
     (http . t)
     (perl . t)
     (python . t)
     (ipython . t)
     (jupyter . t)
     (gnuplot . t)
     ;; org-babel does not currently support php.  That is really sad.
     ;;(php . t)
     (R . t)
     (scheme . t)
     (sh . t)
     (sql . t)
     ;; (sqlite . t)
     )))

(use-package! org
  :config
  (require 'org-tempo)

  ;; extra languages for src blocks
  (pushnew! org-structure-template-alist
            '("el" . "src emacs-lisp")
            '("js" . "src javascript")
            '("lu" . "src lua")
            '("py" . "src python")
            '("sh" . "src shell")
            '("ya" . "src yaml"))

  ;; extra org structure templates
  (pushnew! org-src-lang-modes
            '("conf-unix" . conf-unix)
            '("toml"      . conf-toml)))

(after! numpydoc
  (setq jnumpydoc-insertion-style nil))

(after! magit
  (setq magit-diff-hide-trailing-cr-characters t))

;; (use-package! org-transclusion)

(after! projectile
  (setq projectile-project-search-path '(al/projects))
  (projectile-discover-projects-in-directory al/projects 1)
  )

(after! plantuml-mode
  (setq plantuml-jar-path "~/.local/bin/plantuml/plantuml-1.2025.1.jar")
  (setq plantuml-default-exec-mode 'jar)
  )

(after! ox-latex
  (add-to-list 'org-latex-classes '("letter" "\\documentclass{letter}"))
  )

(use-package! uv
  :hook (python-mode . uv-mode-auto-activate-hook))

;; accept completion from copilot and fallback to company
(use-package! copilot
  :hook (prog-mode . copilot-mode)
  :bind (:map copilot-completion-map
              ("<tab>" . 'copilot-accept-completion)
              ("TAB" . 'copilot-accept-completion)
              ("C-TAB" . 'copilot-accept-completion-by-word)
              ("C-<tab>" . 'copilot-accept-completion-by-word)))

(after! (evil copilot)
  ;; Define the custom function that either accepts the completion or does the default behavior
  (defun my/copilot-tab-or-default ()
    (interactive)
    (if (and (bound-and-true-p copilot-mode)
             ;; Add any other conditions to check for active copilot suggestions if necessary
             )
        (copilot-accept-completion)
      (evil-insert 1))) ; Default action to insert a tab. Adjust as needed.

  ;; Bind the custom function to <tab> in Evil's insert state
  (evil-define-key 'insert 'global (kbd "<tab>") 'my/copilot-tab-or-default))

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

(setq doom-leader-key ","
      doom-localleader-key "\\")
