#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_COL 32
#define MAX_LEN 28115

char match_char(char x, char y) {
  if (x == y) return x;
  if (x == '?' && y != '?') return y;
  if (x != '?' && y == '?') return x;
  return 0;
}

int match_str(char *pattern, size_t psize, const char* barcode, size_t bsize) {
  for (size_t bi = 0; bi < bsize; bi++) {
    size_t pi = bi % psize;
    char bc = barcode[bi];
    char pc = pattern[pi];
    char res = match_char(pc, bc);
    if (res == 0) {
      return 0;
    } else {
      pattern[pi] = res;
    }
  }
  return 1;
}

int instruction_count(const char* pattern, size_t psize, const char* barcode, size_t bsize) {
  char new_pattern[psize + 1] = {};
  memcpy(new_pattern, pattern, psize);
  int res = match_str(new_pattern, psize, barcode, bsize);
  return res * psize;
}

int min_instruction_count(const char* barcode) {
  size_t bsize = strlen(barcode);
  for (size_t i = 1; i <= bsize; i++) {
    int res = instruction_count(barcode, i, barcode, bsize);
    if (res) return res;
  }
  return 0;
}

void test() {
  printf("%d\n", min_instruction_count("rgbrgbrgbr"));
  printf("%d\n", min_instruction_count("?rv"));
  printf("%d\n", min_instruction_count("o??v???y"));
  printf("%d\n", min_instruction_count("??bg?v??"));
  printf("%d\n", min_instruction_count("??b?????"));
  printf("%d\n", min_instruction_count("???"));
}

void solve01() {
  char line[MAX_COL] = {};
  int sum = 0;
  while (scanf("%s", line) == 1) {
    sum += min_instruction_count(line);
  }
  printf("Part 01: %d\n", sum);
}

void solve02() {
  char barcode[MAX_LEN] = {};

  char line[MAX_COL] = {};
  size_t end = 0;
  while (scanf("%s", line) == 1) {
    size_t len = strlen(line);
    memcpy(&barcode[end], line, len);
    end += len;
  }

  int res = min_instruction_count(barcode);
  printf("Part 02: %d\n", res);
}

int main() {
  //solve01();
  solve02();
  return 0;
}

