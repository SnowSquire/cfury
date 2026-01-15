

#include <stdio.h>
#include <stdlib.h>
#include <uchar.h>
#include <windows.h>
int main(void) {
  // Enable UTF-8 output on Windows console
  SetConsoleCP(CP_UTF8);
  SetConsoleOutputCP(CP_UTF8);

  const char emoji[] = u8"🤔";
  printf("%s\n", emoji);

  printf("Emoji bytes (hex, including NUL):");
  for (size_t i = 0; i < sizeof(emoji); ++i) {
    printf(" %02X", (unsigned char)emoji[i]);
  }
  printf("\n");

  // Get random seed from Windows CSPRNG via QueryPerformanceCounter
  LARGE_INTEGER counter;
  QueryPerformanceCounter(&counter);
  srand((unsigned int)counter.QuadPart);

  int a = rand() % 100;
  int b = rand() % 100;
  int sum = a + b;

  printf("Random number 1: %d\n", a);
  printf("Random number 2: %d\n", b);
  printf("Sum: %d\n", sum);

  return 0;
}
