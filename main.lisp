(defpackage :rss-checker
  (:use :cl))
(in-package :rss-checker)

(ql:quickload :clingon)
(ql:quickload :uiop)
(ql:quickload :plump)
(ql:quickload :dexador)

(defun get-children-outlines-from-element (element)
  (sequence:remove-if
   (lambda (item)
     (not (equal (ignore-errors
                  (plump-dom:tag-name item))
                 "outline")))
   (plump-dom:children element)))

(defun get-outlines-from-file (file)
  (let* ((root (plump:parse file))
         (opml-element
           (find "opml" (plump-dom:children root)
                 :test (lambda (x y)
                         (equal x (ignore-errors
                                   (plump-dom:tag-name y))))))
         (body-element
           (find "body" (plump-dom:children opml-element)
                 :test (lambda (x y)
                         (equal x (ignore-errors
                                   (plump-dom:tag-name y))))))
         (outlines-element
           (get-children-outlines-from-element body-element)))
    outlines-element))

(defun does-element-have-feeds-p (element)
  (not (zerop (length (plump-dom:children element)))))

(defun collect-feeds (outlines)
  "OUTLINES is a outline element list returned by
`get-outlines-from-file'."
  (let ((feed-list))
    (mapcar
     (lambda (element)
       (if (does-element-have-feeds-p element)
           (setf feed-list
                 (append feed-list
                         (map 'list #'identity
                              (get-children-outlines-from-element
                               element))))
           (push element feed-list)))
     outlines)
    feed-list))

(defun test-feed (element)
  (let* ((attributes (plump-dom:attributes element))
         (url (gethash "xmlUrl" attributes)))
    (handler-case (dexador:get url)
      (error (c)
        (format t "The download returned ~A~%" c)))
    (format t "The feed works.~%")))

(defun check-feeds-from-list (outline-list)
  (let ((list-length (length outline-list))
        (counter 1))
    (mapc (lambda (item)
            (let* ((attributes (plump-dom:attributes item))
                   (url (gethash "xmlUrl" attributes))
                   (title (gethash "title" attributes)))
              (format t "[~A/~A] Checking \"~A\" (~A)... "
                      (format nil "~v@a"
                              (- (length (write-to-string list-length))
                                 (length (write-to-string counter)))
                              (write-to-string counter))
                      list-length
                      title url)
              (force-output)
              (test-feed item)
              (setf counter (1+ counter))))
          outline-list)))

(defun cli-handler (cmd)
  (let* ((file (car (clingon:command-arguments cmd))))
    (if (probe-file file)
        (check-feeds-from-list
         (collect-feeds
          (map 'list #'identity
               (get-outlines-from-file
                (merge-pathnames (uiop:native-namestring file))))))
        (format t "Seems like the file ~A doesn't exitst.~%" file))))

(defun cli-command ()
  "A command to the app."
  (clingon:make-command
   :name "rss-checker"
   :description "Check if all rss feeds in opml file work"
   :version "testing"
   :authors '("Oliwier Czerwiński <oliwier.czerwi@proton.me>")
   :license "GPL 3.0"
   :options nil
   :handler #'cli-handler))

(defun main ()
  "The main entrypoint of our CLI program"
  (clingon:run (cli-command)))
