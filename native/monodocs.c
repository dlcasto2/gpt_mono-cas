#include <os.h>
#include <lauxlib.h>
#include <libndls.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <errno.h>
#include <stdlib.h>

/* Only create named TNS documents directly under My Documents. */
static int fail(lua_State *L, const char *msg) {
    lua_pushnil(L); lua_pushstring(L,msg); return 2;
}
static int write_file(lua_State *L, const char *name, size_t n, const char *data, size_t size) {
    size_t i;
    char path[64];
    struct stat st;
    FILE *f;
    int ok;
    if (!n || n>32) return fail(L,"Use a 1-32 character name.");
    for(i=0;i<n;i++) {
        unsigned char c=name[i];
        if (!((c>='a'&&c<='z')||(c>='A'&&c<='Z')||(c>='0'&&c<='9')||c=='_'||c=='-'))
            return fail(L,"Use letters, digits, underscore or hyphen.");
    }
    if(size<64 || size>128*1024) return fail(L,"Invalid file size.");
    snprintf(path,sizeof(path),"/documents/%s.tns",name);
    if(stat(path,&st)==0) return fail(L,"Document already exists.");
    if(errno!=ENOENT) return fail(L,"Unable to check destination.");
    f=fopen(path,"wb");
    if(!f) return fail(L,"Cannot create document.");
    ok=fwrite(data,1,size,f)==size;
    if(fclose(f)!=0) ok=0;
    if(!ok) { remove(path); return fail(L,"Write failed; check free storage."); }
    lua_pushboolean(L,1); return 1;
}
static int create(lua_State *L) {
    size_t n,size;
    const char *name=luaL_checklstring(L,1,&n);
    const char *data=luaL_checklstring(L,2,&size);
    if(size<64 || (memcmp(data,"*TIMLP",6)!=0 && memcmp(data,"PK\003\004",4)!=0))
        return fail(L,"Invalid TNS template.");
    return write_file(L,name,n,data,size);
}
static int create_program(lua_State *L) {
    size_t n,len,size,i,j,slot=0,count=0;
    const char *name=luaL_checklstring(L,1,&n);
    const char *script=luaL_checklstring(L,2,&len);
    const char marker[]="MONOPROG_SLOT_V1";
    unsigned char *data;
    FILE *f;
    long end;
    int result;
    if(!len || len>511) return fail(L,"Program must contain 1-511 characters.");
    for(i=0;i<len;i++) if((unsigned char)script[i]<32 || (unsigned char)script[i]>126)
        return fail(L,"Program must use printable ASCII.");
    f=fopen("/documents/MonoProgramTemplate.tns","rb");
    if(!f) return fail(L,"Install MonoProgramTemplate.tns in My Documents.");
    if(fseek(f,0,SEEK_END)!=0 || (end=ftell(f))<528 || end>128*1024 || fseek(f,0,SEEK_SET)!=0) {
        fclose(f); return fail(L,"Invalid native template size.");
    }
    size=(size_t)end; data=malloc(size);
    if(!data) { fclose(f); return fail(L,"Not enough RAM."); }
    i=fread(data,1,size,f);
    fclose(f);
    if(i!=size) { free(data); return fail(L,"Cannot read native template."); }
    for(i=0;i<=size-528;i++) {
        if(memcmp(data+i,marker,16)!=0) continue;
        for(j=16;j<528 && data[i+j]==0;j++);
        if(j==528) { slot=i; count++; }
    }
    if(count!=1) { free(data); return fail(L,"Invalid or compressed native template."); }
    memcpy(data+slot+16,script,len);
    result=write_file(L,name,n,(const char *)data,size);
    free(data);
    return result;
}
/* Fixed-record sorted index, binary search using constant-size buffers. */
static int knowledge_lookup(lua_State *L) {
    size_t n;
    const char *key=luaL_checklstring(L,1,&n);
    unsigned char record[256];
    FILE *f;
    long bytes,lo,hi;
    if(!n || n>79 || strlen(key)!=n) return fail(L,"Invalid knowledge key.");
    f=fopen("/documents/MonoKnowledge.tns","rb");
    if(!f) return fail(L,"Knowledge pack not installed.");
    if(fseek(f,0,SEEK_END)!=0 || (bytes=ftell(f))<256 || bytes>8*1024*1024 || bytes%256) {
        fclose(f); return fail(L,"Invalid knowledge pack size.");
    }
    lo=0; hi=bytes/256;
    while(lo<hi) {
        long mid=lo+(hi-lo)/2;
        int cmp;
        if(fseek(f,mid*256,SEEK_SET)!=0 || fread(record,1,256,f)!=256) {
            fclose(f); return fail(L,"Knowledge read failed.");
        }
        if(!memchr(record,0,80) || !memchr(record+80,0,176)) {
            fclose(f); return fail(L,"Invalid knowledge record.");
        }
        cmp=strcmp(key,(const char *)record);
        if(cmp==0) { fclose(f); lua_pushstring(L,(const char *)record+80); return 1; }
        if(cmp<0) hi=mid; else lo=mid+1;
    }
    fclose(f); lua_pushnil(L); return 1;
}
/* Source documents are plain-text transfers, not TI script documents. */
static int read_source(lua_State *L) {
    size_t n, ln, i, got;
    const char *name=luaL_checklstring(L,1,&n);
    const char *lang=luaL_checklstring(L,2,&ln);
    char path[80], *data;
    FILE *f;
    long size;
    if(!n||n>24 || !((ln==1 && !memcmp(lang,"c",1)) || (ln==3 && !memcmp(lang,"cpp",3))))
        return fail(L,"Invalid source name or language.");
    for(i=0;i<n;i++) {
        unsigned char c=name[i];
        if(!((c>='a'&&c<='z')||(c>='A'&&c<='Z')||(c>='0'&&c<='9')||c=='_'||c=='-'))
            return fail(L,"Invalid source name.");
    }
    snprintf(path,sizeof(path),"/documents/%s.%s.tns",name,lang);
    f=fopen(path,"rb");
    if(!f) return fail(L,"Source document not found.");
    if(fseek(f,0,SEEK_END)!=0 || (size=ftell(f))<1 || size>8192 || fseek(f,0,SEEK_SET)!=0) {
        fclose(f); return fail(L,"Source limit is 8192 bytes.");
    }
    data=malloc((size_t)size);
    if(!data) { fclose(f); return fail(L,"Not enough RAM."); }
    got=fread(data,1,(size_t)size,f);
    fclose(f);
    if(got!=(size_t)size || memchr(data,0,got)) { free(data); return fail(L,"Cannot read text source."); }
    lua_pushlstring(L,data,got);
    free(data); return 1;
}
static int write_recipe(lua_State *L) {
    size_t n,size;
    const char *name=luaL_checklstring(L,1,&n);
    const char *data=luaL_checklstring(L,2,&size);
    if(size<64||size>512||memcmp(data,"MONO-CBUILD-1\n",14)) return fail(L,"Invalid build recipe.");
    return write_file(L,name,n,data,size);
}
static const luaL_reg funcs[]={{"create",create},{"create_program",create_program},{"knowledge_lookup",knowledge_lookup},{"read_source",read_source},{"write_recipe",write_recipe},{NULL,NULL}};
int main(void) {
    lua_State *L=nl_lua_getstate();
    if(!L) return 0;
    luaL_register(L,"monodocs",funcs);
    _exit(0);
}
