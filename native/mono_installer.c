#ifdef MONO_INSTALL_HOST
#include <stdio.h>
#define show_msgbox(title,msg) puts(msg)
#else
#include <os.h>
#include <libndls.h>
#endif
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <errno.h>
#ifndef DOCROOT
#define DOCROOT "/documents/"
#endif
#define INSTALLER DOCROOT "GPT-MONO-All-in-One.tns"
static const char *paths[] = {DOCROOT "GPT-MONO-2.7.tns", DOCROOT "monodocs.luax.tns",
    DOCROOT "MonoProgramTemplate.tns", DOCROOT "MonoKnowledge.tns"};
static unsigned long u32(const unsigned char *p) {
    return (unsigned long)p[0]|((unsigned long)p[1]<<8)|((unsigned long)p[2]<<16)|((unsigned long)p[3]<<24);
}
static int copy_raw(FILE *in, FILE *out, unsigned long n) {
    unsigned char b[512];
    while(n) {
        size_t k=n>sizeof(b)?sizeof(b):(size_t)n;
        if(fread(b,1,k,in)!=k || fwrite(b,1,k,out)!=k) return 0;
        n-=k;
    }
    return 1;
}
static int unpack_db(FILE *in, FILE *out, unsigned long n) {
    unsigned char record[256], prev[80]={0};
    unsigned count=0;
    while(n) {
        int k,v;
        if(n<2) return 0;
        k=fgetc(in); v=fgetc(in); n-=2;
        if(k<1||k>79||v<1||v>175||n<(unsigned long)(k+v)||count>=24576) return 0;
        memset(record,0,sizeof(record));
        if(fread(record,1,(size_t)k,in)!=(size_t)k || fread(record+80,1,(size_t)v,in)!=(size_t)v) return 0;
        if(memchr(record,0,(size_t)k)||memchr(record+80,0,(size_t)v)||strcmp((char *)prev,(char *)record)>=0) return 0;
        memcpy(prev,record,80);
        if(fwrite(record,1,sizeof(record),out)!=sizeof(record)) return 0;
        n-=(unsigned long)(k+v); count++;
    }
    return count==24576;
}
int main(void) {
    FILE *in=fopen(INSTALLER,"rb"), *out;
    unsigned char footer[32];
    unsigned long sizes[5], start, total=0;
    long end;
    unsigned i, made=0;
    struct stat st;
    const char *error="Invalid installer or wrong filename.";
    if(!in) goto fail;
    if(fseek(in,0,SEEK_END)!=0||(end=ftell(in))<32||end>4*1024*1024||
       fseek(in,end-32,SEEK_SET)!=0||fread(footer,1,32,in)!=32||memcmp(footer,"MONOINS1",8)) goto fail;
    start=u32(footer+8);
    if(start<64 || start>(unsigned long)end-32) goto fail;
    for(i=0;i<5;i++) {
        sizes[i]=u32(footer+12+i*4);
        if(!sizes[i]||sizes[i]>4*1024*1024||total+sizes[i]>(unsigned long)end-32-start) goto fail;
        total+=sizes[i];
    }
    if(total!=(unsigned long)end-32-start||sizes[0]>512*1024||sizes[1]>128*1024||sizes[2]>128*1024) goto fail;
    for(i=0;i<4;i++) {
        if(stat(paths[i],&st)==0) { error="Existing GPT-MONO files found. Back up or move them first."; goto fail; }
        if(errno!=ENOENT) { error="Cannot check My Documents."; goto fail; }
    }
    if(fseek(in,(long)start,SEEK_SET)!=0) goto fail;
    error="Installation failed. Check free storage.";
    for(i=0;i<4;i++) {
        int ok;
        out=fopen(paths[i],"wb");
        if(!out) goto fail;
        made++;
        ok=i==3?unpack_db(in,out,sizes[i]):copy_raw(in,out,sizes[i]);
        if(fclose(out)!=0) ok=0;
        if(!ok) goto fail;
    }
    fclose(in);
    show_msgbox("GPT-MONO","Installed. Open GPT-MONO-2.7.tns. You may delete the installer.");
    return 0;
fail:
    if(in) fclose(in);
    while(made) remove(paths[--made]);
    show_msgbox("GPT-MONO",error);
    return 1;
}
