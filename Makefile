rss-checker: main.lisp
	sbcl --noinform --load build.lisp

# .PHONY: copy
# copy: rss-checker
# 	cp -f rss-checker ~/.local/bin/rss-checker
