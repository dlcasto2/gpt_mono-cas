#include <assert.h>
#include <stdio.h>
#include <string.h>
static char shown[256];
#define MONO_HOST_TEST
#define main device_main
#include "../native/monoprogram.c"
#undef main
unsigned show_msgbox(const char *title,const char *msg) {
    (void)title; snprintf(shown,sizeof(shown),"%s",msg); return 0;
}
static int test(const char *s) {
    char data[512]={0};
    assert(strlen(s)<sizeof(data));
    strcpy(data,s); return run(data);
}
int main(void) {
    assert(test("set 5 ; add 2 ; show "));
    assert(strcmp(shown,"7\n")==0);
    assert(test("set 0000000005; add +0000000002; show"));
    assert(strcmp(shown,"7\n")==0);
    assert(test("set -0000000005; show"));
    assert(strcmp(shown,"-5\n")==0);
    assert(!test("set 1000001; show"));
    assert(!test("set 1; div 0"));
    assert(!test("set 999999999999999999999"));
    assert(!test("set +; show"));
    assert(!test("set 1; ; show"));
    puts("Native runner host regressions passed.");
    return 0;
}
