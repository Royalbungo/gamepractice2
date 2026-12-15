# Makefile — 《午夜失物招領》純 C 核心
#
# 目標：
#   make test    編譯並執行核心邏輯測試
#   make clean   清除編譯產物

CC      := cc
CFLAGS  := -std=c11 -Wall -Wextra -Isrc
SRC     := src/lf_data.c src/lf_game.c
TEST    := test/test_umbrella.c

.PHONY: all test clean

all: test

test: $(SRC) $(TEST) src/lf_data.h src/lf_game.h
	$(CC) $(CFLAGS) $(SRC) $(TEST) -o /tmp/test_umbrella
	/tmp/test_umbrella

clean:
	rm -f /tmp/test_umbrella