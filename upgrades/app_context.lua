-- Bounded project conversation layer for the native instruction language.
do
    local previousRespond=respond
    local project,source,undo
    local profile="balanced"
    local storageKey="gptmonoappdraft"
    local function nameOK(name)
        return type(name)=="string" and #name>=1 and #name<=32 and name:match("^[%w_%-]+$")
    end
    -- Simulate the actual native runner, including truncating integer division,
    -- intermediate bounds, and cumulative output limit.
    local function analyze(code)
        if type(code)~="string" or #code==0 or #code>511 or code:find("[^ -~]") then
            return nil,"Use 1-511 printable characters."
        end
        if code:match("^%s*;") or code:match(";%s*;") or code:match(";%s*$") then
            return nil,"Empty instruction."
        end
        local steps,emitted={},{}
        local value,bytes=0,0
        for part in code:gmatch("[^;]+") do
            part=trim(part)
            if #steps>=32 then return nil,"Limit: 32 instructions." end
            local op,arg=part:match("^(%a+)%s+(.+)$")
            if part=="show" then
                bytes=bytes+#string.format("%.0f\n",value)
                emitted[#emitted+1]={op="show",value=value}
                steps[#steps+1]="show"
            elseif op=="print" then
                if #arg>120 then return nil,"Print text limit: 120 characters." end
                bytes=bytes+#arg+1
                emitted[#emitted+1]={op="print",text=arg}
                steps[#steps+1]="print "..arg
            elseif op=="set" or op=="add" or op=="sub" or op=="mul" or op=="div" then
                local n=tonumber(arg)
                if not arg:match("^[+-]?%d+$") or not n or math.abs(n)>1000000 or (op=="div" and n==0) then
                    return nil,"Invalid integer operand."
                end
                if op=="set" then value=n
                elseif op=="add" then value=value+n
                elseif op=="sub" then value=value-n
                elseif op=="mul" then value=value*n
                else
                    value=value/n
                    value=value<0 and math.ceil(value) or math.floor(value)
                end
                if value==0 then value=0 end
                if math.abs(value)>1000000 then return nil,"Intermediate value exceeds native limit." end
                steps[#steps+1]=op.." "..string.format("%.0f",n)
            else return nil,"Unknown instruction. Use set, add, sub, mul, div, print, show." end
            if bytes>255 then return nil,"Native output exceeds 255 bytes." end
        end
        return {steps=steps,emitted=emitted,final=value,bytes=bytes}
    end
    local function optimize(code)
        local a,err=analyze(code)
        if not a then return nil,err end
        local steps,known={},0
        for _,event in ipairs(a.emitted) do
            if event.op=="show" then
                if known~=event.value then
                    steps[#steps+1]="set "..string.format("%.0f",event.value)
                    known=event.value
                end
                steps[#steps+1]="show"
            else steps[#steps+1]="print "..event.text end
        end
        -- Preserve final accumulator as well as displayed output.
        if known~=a.final then steps[#steps+1]="set "..string.format("%.0f",a.final) end
        if #steps==0 then steps[1]="set 0" end
        local candidate=table.concat(steps,"; ")
        local normalized=table.concat(a.steps,"; ")
        local b=analyze(candidate)
        if b and #b.steps<=#a.steps and #candidate<=#normalized then
            return candidate,a,b
        end
        -- Do not expand a program merely to normalize spacing.
        return code,a,a
    end
    local function installDraft(name,code,mode)
        if not nameOK(name) or (mode~="balanced" and mode~="size" and mode~="speed" and mode~="memory") then
            return false
        end
        if not analyze(code) then return false end
        project,source,profile,undo=name,code,mode,nil
        return true
    end
    local function summarize()
        local a=analyze(source)
        return project.." | "..profile.." | "..#a.steps.." instructions, "..#source.." source bytes. Clickpad target."
    end
    respond=function(raw)
        local input=trim(raw)
        local q=input:lower():gsub("[?!]+$","")
        local phrases={
            ["make it faster"]="optimize for speed",
            ["make it smaller"]="optimize for size",
            ["reduce its memory usage"]="optimize for memory",
            ["what are we working on"]="app status",
            ["show me the code"]="show app",
            ["what will it output"]="preview app",
            ["save this project"]="save app",
            ["continue my project"]="restore app",
            ["create the tns"]="build it",
            ["undo that"]="undo optimization"
        }
        if project or q=="continue my project" then q=phrases[q] or q end
        if q=="help app" then
            return "new app NAME; app code SCRIPT; append instruction; optimize it; show app; preview app; undo optimization; build it; build app as NAME; save app; restore app; forget app."
        end
        local name=input:match("^[Nn][Ee][Ww]%s+[Aa][Pp][Pp]%s+([%w_%-]+)$")
            or input:match("^[Cc][Rr][Ee][Aa][Tt][Ee]%s+[Aa][Pp][Pp]%s+([%w_%-]+)$")
        if name then
            if not nameOK(name) then return "Use a 1-32 character app name." end
            installDraft(name,"set 0","balanced")
            return "App project "..name.." started. Use app code or append to edit."
        end
        if q=="restore app" then
            local ok,v=pcall(var.recall,storageKey)
            if not ok or type(v)~="string" or #v>570 then return "No saved app draft." end
            local n,m,c=v:match("^1\n([^\n]+)\n([^\n]+)\n(.+)$")
            if not installDraft(n,c,m) then return "No valid saved app draft." end
            return "App restored: "..summarize()
        end
        if q=="forget app" or q=="forget all" then
            local ok,r=pcall(var.store,storageKey,"")
            if not ok or r~=nil then return "Could not erase saved app." end
            project,source,undo=nil,nil,nil
            if q=="forget app" then return "App draft erased." end
            return previousRespond(raw)
        end
        local replacement=input:match("^[Aa][Pp][Pp]%s+[Cc][Oo][Dd][Ee]%s+(.+)$")
        local append=input:match("^[Aa][Pp][Pp][Ee][Nn][Dd]%s+(.+)$")
        local mode=q:match("^optimize for%s+([a-z]+)$")
        local outputName=input:match("^[Bb][Uu][Ii][Ll][Dd]%s+[Aa][Pp][Pp]%s+[Aa][Ss]%s+([%w_%-]+)$")
        local wantsApp=replacement or append or mode or outputName or q=="optimize it" or q=="optimize app"
            or q=="show app" or q=="preview app" or q=="undo optimization" or q=="build it"
            or q=="build app" or q=="save app" or q=="app status" or q=="how can i optimize it"
        if not wantsApp then
            local result=previousRespond(raw)
            if q=="help" or q=="help extra" then result=result.."\nType HELP APP for app projects." end
            return result
        end
        if not project then return "Start an app project with new app NAME." end
        if replacement or append then
            local candidate=replacement or (source.."; "..append)
            local a,err=analyze(candidate)
            if not a then return "App unchanged: "..err end
            local canonical=table.concat(a.steps,"; ")
            if #canonical>511 then canonical=candidate end
            undo,source=source,canonical
            return "App updated: "..summarize()
        end
        if q=="app status" then return summarize() end
        if q=="show app" then return project..": "..source end
        if q=="preview app" then
            local a=analyze(source)
            local out={}
            for _,e in ipairs(a.emitted) do
                out[#out+1]=e.op=="show" and string.format("%.0f",e.value) or e.text
            end
            return "Preview: "..(#out>0 and table.concat(out,"\n") or "Program completed.")
        end
        if q=="how can i optimize it" then
            if profile=="memory" then
                return "Reuse fixed buffers; avoid large stack arrays and unnecessary allocation. This draft uses a fixed native runner; folding instructions cannot shrink its buffers."
            elseif profile=="size" then
                return "Compile C with -Os and remove unused assets. Folding this draft shortens its instruction text, but its fixed-size native template remains the same size."
            elseif profile=="speed" then
                return "Fold constant arithmetic and remove redundant writes. For larger native apps, measure hot loops and avoid repeated rendering work."
            end
            return "Fold constant arithmetic, remove redundant accumulator writes, reuse buffers and keep output bounded. Use optimize it to rewrite this draft."
        end
        if mode or q=="optimize it" or q=="optimize app" then
            if mode and mode~="size" and mode~="speed" and mode~="memory" and mode~="balanced" then
                return "Choose size, speed, memory or balanced."
            end
            local optimized,a,b=optimize(source)
            if not optimized then return "Optimization refused: "..a end
            if mode then profile=mode end
            if optimized~=source then undo,source=source,optimized end
            return "Optimized "..project..": "..#a.steps.." -> "..#b.steps.." instructions. Output preserved. Native template size unchanged."
        end
        if q=="undo optimization" then
            if not undo then return "No previous draft." end
            source,undo=undo,nil
            return "Previous draft restored."
        end
        if q=="save app" then
            local ok,r=pcall(var.store,storageKey,"1\n"..project.."\n"..profile.."\n"..source)
            if not ok or r~=nil then return "Could not save app draft." end
            return "App draft saved. Save the TI document."
        end
        local target=outputName or project
        if not nameOK(target) then return "Invalid output name." end
        -- Export via the existing validated native creation path, without
        -- executing the generated program or overwriting an existing file.
        return previousRespond("create ndless "..target..": "..source)
    end
end
