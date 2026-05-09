(defsystem "rss-checker"
  :version "testing"
  :author "Oliwier Czerwiński <oliwier.czerwi@proton.me>"
  :license "GPL-3.0"
  :description "Check if all rss feeds in opml file work"
  :depends-on (:clingon :uiop :dexador :plump)
  :components ((:file "main"))
  :build-operation "program-op"
  :build-pathname "rss-checker"
  :entry-point "rss-checker::main")
