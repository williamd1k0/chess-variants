ODIN ?= odin
mode ?= classic

ifeq ($(mode),classic)
	TARGET = chess
else ifeq ($(mode),dynasty)
	TARGET = chess-dynasty
else ifeq ($(mode),copy)
	TARGET = chess-copy
else
	$(error Invalid mode specified. Use 'classic', 'dynasty', or 'copy'.)
endif

all: $(TARGET)

$(TARGET): $(wildcard *.odin) assets/fonts/DejaVuSans.ttf Makefile
	$(ODIN) build . -define:MODE=$(mode) -out:$@

check:
	$(ODIN) check . -define:MODE=$(mode)

clean:
	rm -f $(TARGET)

run: $(TARGET)
	./$(TARGET)

.PHONY: all check clean run
