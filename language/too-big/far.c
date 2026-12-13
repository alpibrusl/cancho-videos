#include <stdio.h>
#include <stdlib.h>

struct shop { int prices[3]; int pin; };

int main(int argc, char **argv) {
    struct shop shop = {{250, 1200, 99}, 4321};
    if (argc < 2) return 2;
    printf("%d\n", shop.prices[atoi(argv[1])]);
}
