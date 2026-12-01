#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define MIN 100
#define MAX 999
#define MAP_LEN MAX - MIN

typedef struct {
  int idx;
  int val;
} Entry;


void counts(Entry* map) {
  int num;
  while (scanf("%d", &num) == 1) {
    map[num - MIN].idx = num;
    map[num - MIN].val++;
  }
}

int highest_keys(const void *left, const void *right) {
  return (((Entry *)left)->val - ((Entry *)right)->val > 0) ? -1 : 1;
}

int lowest_keys(const void *left, const void *right) {
  return (((Entry *)left)->val - ((Entry *)right)->val > 0) ? 1 : -1;
}

int solve(Entry *map, int(*sort_fn)(const void*, const void*)) {
  qsort(map, MAP_LEN, sizeof(Entry), sort_fn);
  int result = 1;
  int taken = 0;
  for (int i = 0; i < MAP_LEN && taken < 3; i++) {
    if (map[i].val) {
      taken++;
      result *= map[i].idx;
    }
  }
  return result;
}

int main(void) {
  Entry map1[MAP_LEN] = {0};
  Entry map2[MAP_LEN] = {0};
  counts(map1);
  memcpy(map2, map1, sizeof(map1));
  printf("part01: %d\n", solve(map1, highest_keys));
  printf("part02: %d\n", solve(map2, lowest_keys));
  return 0;
}
