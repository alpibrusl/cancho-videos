#include <stdio.h>

int first_byte(void) {
    FILE *f = fopen("notes.txt", "r");
    if (!f) return -1;
    return fgetc(f);            /* f is never closed */
}

int main(void) {
    printf("%d\n", first_byte());
    return 0;
}
