#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

int64_t total(int64_t price, int64_t count) { return price * count; }

int main(int argc, char **argv) {
    if (argc < 3) return 2;
    printf("%lld\n", (long long)total(atoll(argv[1]), atoll(argv[2])));
}
