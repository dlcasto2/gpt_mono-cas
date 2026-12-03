#ifdef MONO_HOST_TEST
unsigned show_msgbox(const char *title,const char *msg);
#else
#include <os.h>
#include <libndls.h>
#endif
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <limits.h>

/* Must remain an uncompressed initialized data block in the executable. */
static volatile unsigned char program[528] = "MONOPROG_SLOT_V1";
static int run(const char *script) {
    char buf[513], output[256];
    char *line, *next, *arg, *end;
    long value=0, operand;
    unsigned steps=0;
    size_t used=0;
    memcpy(buf,script,512); buf[512]=0;
    output[0]=0;
    for(line=buf; line && *line; line=next) {
        next=strchr(line,';'); if(next) *next++=0;
        while(*line==' ') line++;
        { size_t l=strlen(line); while(l && line[l-1]==' ') line[--l]=0; }
        if(!*line || ++steps>32) return 0;
        arg=strchr(line,' '); if(arg) { *arg++=0; while(*arg==' ') arg++; }
        if(strcmp(line,"show")==0 && !arg) {
            int n=snprintf(output+used,sizeof(output)-used,"%ld\n",value);
            if(n<0 || (size_t)n>=sizeof(output)-used) return 0;
            used+=(size_t)n; continue;
        }
        if(strcmp(line,"print")==0 && arg) {
            int n=snprintf(output+used,sizeof(output)-used,"%s\n",arg);
            if(n<0 || (size_t)n>=sizeof(output)-used) return 0;
            used+=(size_t)n; continue;
        }
        if(!arg || !*arg) return 0;
        /* Skip redundant leading zeroes while retaining sign and value. */
        { char *digits=arg; int negative=0;
          if(*digits=='+' || *digits=='-') { negative=(*digits=='-'); digits++; }
          while(digits[0]=='0' && digits[1]>='0' && digits[1]<='9') digits++;
          if(strlen(digits)>7 || !*digits) return 0;
          for(end=digits; *end; end++) if(*end<'0' || *end>'9') return 0;
          operand=strtol(digits,&end,10);
          if(negative) operand=-operand;
        }
        if(operand < -1000000 || operand > 1000000) return 0;
        if(strcmp(line,"set")==0) value=operand;
        else if(strcmp(line,"add")==0) value+=operand;
        else if(strcmp(line,"sub")==0) value-=operand;
        else if(strcmp(line,"mul")==0) {
            if(operand && labs(value)>1000000/labs(operand)) return 0;
            value*=operand;
        } else if(strcmp(line,"div")==0 && operand) value/=operand;
        else return 0;
        if(value < -1000000 || value > 1000000) return 0;
    }
    show_msgbox("GPT-MONO program",used?output:"Program completed.");
    return 1;
}
int main(void) {
    char script[512];
    unsigned i;
    for(i=0;i<sizeof(script);i++) script[i]=(char)program[16+i];
    script[511]=0;
    if(!script[0]) show_msgbox("GPT-MONO","Template only. Generate a program in GPT-MONO.");
    else if(!run(script)) show_msgbox("GPT-MONO","Invalid instruction or numeric limit.");
    return 0;
}
