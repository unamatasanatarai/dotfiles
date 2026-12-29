.PHONY: build

SRCS := \
	src/_top \
	src/xdg \
	src/path \
	src/brew \
	src/settings \
	src/colors \
	src/functions \
	src/prompt \
	src/history \
	src/aliases

# Always rebuild: installers append to bashrc, which makes it newer than its sources
build:
	cat $(SRCS) > bashrc
