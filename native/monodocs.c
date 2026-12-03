#include <os.h>
#include <lauxlib.h>
#include <libndls.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <errno.h>

/* Only create named TNS documents directly under My Documents. */
static int fail(lua_State *L, const char *msg) {
    lua_pushnil(L); lua_pushstring(L,msg); return 2;
}
static int create(lua_State *L) {
    size_t n, size, i;
    const char *name=luaL_checklstring(L,1,&n);
    const char *data=luaL_checklstring(L,2,&size);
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
    if(size<64 || size>128*1024 || (memcmp(data,"*TIMLP",6)!=0 && memcmp(data,"PK\003\004",4)!=0))
        return fail(L,"Invalid TNS template.");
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
static const luaL_reg funcs[]={{"create",create},{NULL,NULL}};
int main(void) {
    lua_State *L=nl_lua_getstate();
    if(!L) return 0;
    luaL_register(L,"monodocs",funcs);
    _exit(0);
}
