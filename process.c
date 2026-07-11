#include <stdio.h>

int process(int x, int y) {
    int a = x + 10;
    int b = y + 20;
    int c = a * b;
    int d = c - 5;
    return d;
}

int main() {
    int x = 3;
    int y = 4;

    int result = process(x, y);

    printf("Result = %d\n", result);

    return 0;
}
