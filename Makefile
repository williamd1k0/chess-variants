CXX = g++
CXXFLAGS = -std=c++11 -Wall -Wextra
LDFLAGS = -lSDL2 -lSDL2_ttf
mode = classic

ifeq ($(mode), classic)
	TARGET = chess
else ifeq ($(mode), dynasty)
	CXXFLAGS += -DDYNASTY_MODE
	TARGET = chess-dynasty
else ifeq ($(mode), copy)
	CXXFLAGS += -DCOPY_MODE
	TARGET = chess-copy
else
	$(error Invalid mode specified. Use 'classic', 'dynasty', or 'copy'.)
endif
SOURCE = main.cpp

all: $(TARGET)

$(TARGET): $(SOURCE)
	$(CXX) $(CXXFLAGS) -o $(TARGET) $(SOURCE) $(LDFLAGS)

clean:
	rm -f $(TARGET)

run: $(TARGET)
	./$(TARGET)

.PHONY: all clean run
