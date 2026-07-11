#include <stdio.h>

int i = 1;
char c = 'a';
short s = 1;
double d = 1.0;
long l = 1;
long long ll = 1;

int main() {

printf("Integer: %zu\n ", sizeof(i));
printf("Char: %zu\n", sizeof(c));
printf("Short: %zu\n ", sizeof(s));
printf("Double: %zu\n", sizeof(d));
printf("Long: %zu\n ", sizeof(l));
printf("Long Long: %zu\n", sizeof(ll));

return 0;
}
