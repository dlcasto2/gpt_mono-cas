-- C/C++ project review. Never execute source or blindly rewrite arbitrary code.
do
    local prior=respond
    local name,lang,code,profile
    local function extension()
        if type(nrequire)~="function" then return nil end
        local ok=pcall(nrequire,"monodocs")
        if ok and type(monodocs)=="table" then return monodocs end
    end
    local profiles={size="-Os",speed="-O2",memory="-Os",balanced="-O2"}
    local function review()
        local advice={}
        local function add(s) advice[#advice+1]=s end
        if code:find("malloc%s*%(") or code:find("calloc%s*%(") or code:find("new%s+") then add("Heap allocation: check failures and reuse buffers.") end
        if code:find("strlen%s*%(") then add("Review repeated strlen in loops; cache length only if unchanged.") end
        if code:find("double%s") or code:find("pow%s*%(") then add("Review floating-point cost; measure before changing precision.") end
        if code:find("lcd_blit%s*%(") then add("Review full-screen blits and frame timing.") end
        if code:find("while%s*%(") or code:find("for%s*%(") then add("Measure hot loops and keep bounds checked.") end
        if code:find("printf%s*%(") then add("Review formatted I/O cost and buffer lengths.") end
        if #advice==0 then add("No simple review patterns matched; not a proof of safety.") end
        return table.concat(advice,"\n")
    end
    respond=function(raw)
        local input=trim(raw)
        local q=input:lower():gsub("[?!]+$","")
        if q=="help cpp" or q=="help c" then
            return "open c NAME; open cpp NAME; review c CODE; review cpp CODE; review source; optimize for size/speed/memory; export build; close source. SDK compilation runs on a computer."
        end
        if q=="forget all" then name,lang,code,profile=nil,nil,nil,nil; return prior(raw) end
        if q=="close source" or q=="new app" or q:match("^new app%s") or q:match("^create app%s") then
            name,lang,code,profile=nil,nil,nil,nil
            if q=="close source" then return "C/C++ project closed." end
            return prior(raw)
        end
        local l,n=q:match("^open%s+(c[p]*p?)%s+([%w_%-]+)$")
        if l=="c" or l=="cpp" then
            n=input:match("([%w_%-]+)$")
            if #n>24 then return "Source name limit: 24 characters." end
            local ext=extension()
            if not ext or type(ext.read_source)~="function" then return "Source import needs updated monodocs." end
            local ok,s,err=pcall(ext.read_source,n,l)
            if not ok or type(s)~="string" or #s>8192 or #s==0 then return "Import failed: "..(type(err)=="string" and err or "invalid source") end
            name,lang,code,profile=n,l,s,"balanced"
            return "Opened "..name.."."..lang.." ("..#code.." bytes). Use review source."
        end
        local kind,inline=input:match("^[Rr][Ee][Vv][Ii][Ee][Ww]%s+([Cc][Pp]*[Pp]?)%s+(.+)$")
        if kind and (kind:lower()=="c" or kind:lower()=="cpp") then
            if #inline>8192 then return "Source limit: 8192 bytes." end
            name,lang,code,profile="Snippet",kind:lower(),inline,"balanced"
            return review()
        end
        if not code then return prior(raw) end
        if q=="review source" or q=="how can i optimize it" then return review() end
        if q=="what are we working on" or q=="source status" then
            return name.."."..lang.." | "..profile.." | "..#code.." source bytes."
        end
        local mode=q:match("^optimize for%s+([a-z]+)$")
        if q=="make it faster" then mode="speed"
        elseif q=="make it smaller" then mode="size"
        elseif q=="reduce its memory usage" then mode="memory"
        elseif q=="optimize it" then mode=profile end
        if mode then
            if not profiles[mode] then return "Choose size, speed, memory or balanced." end
            profile=mode
            return "Selected "..profiles[mode].." for "..name..". Export build, then compile with the SDK.\n"..review()
        end
        if q=="export build" or q=="build it" then
            local ext=extension()
            if not ext or type(ext.write_recipe)~="function" then return "Recipe export needs updated monodocs." end
            local recipe="MONO-CBUILD-1\nname="..name.."\nlanguage="..lang.."\nprofile="..profile.."\ntarget=classic\nformat=source\n"
            local ok,result,err=pcall(ext.write_recipe,name.."-build",recipe)
            if not ok or not result then return "Recipe export failed: "..(type(err)=="string" and err or "native error") end
            return "Exported "..name.."-build.tns. Use the host SDK builder; no binary compiled yet."
        end
        return prior(raw)
    end
end
