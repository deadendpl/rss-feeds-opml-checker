(pushnew (uiop:getcwd) ql:*local-project-directories*)
(ql:quickload :rss-checker)
(asdf:make :rss-checker)
