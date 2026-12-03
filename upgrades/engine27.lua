-- GPT-MONO 2.7 source preview; injected in the original lexical scope.
do
    local baseRespond = respond
    local knowledge = {
        ["gravity"] = "Gravity attracts masses. Near Earth's surface, g is about 9.81 m/s^2.",
        ["pythagorean theorem"] = "For a right triangle, a^2+b^2=c^2.",
        ["ohm's law"] = "Voltage = current * resistance (V=IR).",
        ["photosynthesis"] = "Plants use light, water and carbon dioxide to make sugars and release oxygen.",
        ["kinetic energy"] = "Kinetic energy = 0.5*m*v^2.",
        ["density"] = "Density = mass / volume.",
        ["newton's second law"] = "Net force = mass * acceleration (F=ma).",
        ["quadratic formula"] = "For ax^2+bx+c=0, x=(-b +/- sqrt(b^2-4ac))/(2a).",
        ["mean"] = "Arithmetic mean = sum of values / number of values.",
        ["binary"] = "Binary represents numbers using base 2, with digits 0 and 1.",
        ["algorithm"] = "An algorithm is a finite sequence of steps for solving a problem.",
        ["derivative"] = "A derivative measures the instantaneous rate of change of a function."
    }
    knowledge["acceleration"] = "Acceleration is the rate of change of velocity with time."
    knowledge["velocity"] = "Velocity describes speed and direction."
    knowledge["momentum"] = "Momentum is mass times velocity: p=m*v."
    knowledge["work"] = "Mechanical work for constant force is force times displacement in the force direction."
    knowledge["power"] = "Power is energy transferred per unit time."
    knowledge["pressure"] = "Pressure is force per unit area."
    knowledge["frequency"] = "Frequency is cycles per second, measured in hertz."
    knowledge["wavelength"] = "Wavelength is the distance between corresponding points on successive waves."
    knowledge["electric current"] = "Electric current is the rate of flow of electric charge."
    knowledge["resistance"] = "Electrical resistance opposes current and is measured in ohms."
    knowledge["atom"] = "An atom consists of a nucleus surrounded by electrons."
    knowledge["molecule"] = "A molecule consists of two or more atoms bonded together."
    knowledge["element"] = "An element consists of atoms with the same number of protons."
    knowledge["ion"] = "An ion is an atom or molecule with net electric charge."
    knowledge["catalyst"] = "A catalyst increases reaction rate without being consumed overall."
    knowledge["cell"] = "A cell is the basic structural and functional unit of life."
    knowledge["dna"] = "DNA stores hereditary information using nucleotide sequences."
    knowledge["rna"] = "RNA helps express genetic information and has other cellular functions."
    knowledge["mitosis"] = "Mitosis divides a nucleus into two genetically similar nuclei."
    knowledge["osmosis"] = "Osmosis is movement of water through a selectively permeable membrane."
    knowledge["ecosystem"] = "An ecosystem includes organisms and their physical environment."
    knowledge["fraction"] = "A fraction represents a numerator divided by a nonzero denominator."
    knowledge["percent"] = "A percent represents a quantity per hundred."
    knowledge["median"] = "The median is the middle value of sorted data, or the mean of the two middle values."
    knowledge["mode"] = "A mode is a most frequently occurring value."
    knowledge["variance"] = "Population variance is the mean of squared deviations from the mean."
    knowledge["standard deviation"] = "Standard deviation is the square root of variance."
    knowledge["probability"] = "Probability measures likelihood on a scale from zero to one."
    knowledge["logarithm"] = "A logarithm gives the exponent needed to raise a base to a specified positive value."
    knowledge["integral"] = "A definite integral represents signed accumulation over an interval."
    knowledge["matrix"] = "A matrix is a rectangular array of entries."
    knowledge["determinant"] = "The determinant of a 2x2 matrix [a b; c d] is a*d-b*c."
    knowledge["vector"] = "A vector can represent magnitude and direction through components."
    knowledge["prime number"] = "A prime is an integer greater than one with exactly two positive divisors."
    knowledge["recursion"] = "Recursion solves a problem using smaller instances of itself and a base case."
    knowledge["variable"] = "A variable is a named value or symbol."
    knowledge["boolean"] = "A Boolean value is true or false."
    knowledge["ram"] = "RAM holds working data while programs run; it differs from persistent storage."
    knowledge["compression"] = "Compression represents data using fewer bits by exploiting structure or redundancy."
    knowledge["operating system"] = "An operating system manages hardware and provides services to applications."
    local aliases = { ["dna"] = "dna", ["ohms law"] = "ohm's law",
        ["pythagoras"] = "pythagorean theorem", ["g"] = "gravity",
        ["sd"] = "standard deviation", ["prime numbers"] = "prime number" }
    local function normalized(s)
        return trim(s:lower():gsub("[?!.,]+$", ""):gsub("%s+", " "))
    end
    -- Bounded edit distance, evaluated only for explicit lookup failures.
    local function distance(a,b)
        if #a>40 or #b>40 or math.abs(#a-#b)>2 then return 99 end
        local prev,row={},{}
        for j=0,#b do prev[j]=j end
        for i=1,#a do
            row[0]=i
            for j=1,#b do
                local cost=(a:sub(i,i)==b:sub(j,j)) and 0 or 1
                row[j]=math.min(prev[j]+1,row[j-1]+1,prev[j-1]+cost)
            end
            prev,row=row,prev
        end
        return prev[#b]
    end
    -- Scan only the relevant initial-letter shard; avoid per-entry tables.
    local function referenceLookup(topic)
        local shard=referenceShards[topic:sub(1,1)]
        if not shard then return nil end
        for key,category,value in shard:gmatch("([^\t\n]+)\t([^\t\n]+)\t([^\n]+)") do
            if key==topic then return value end
            if key>topic then break end
        end
    end
    local diskReady=false
    local function diskLookup(topic)
        if not diskReady and type(nrequire)=="function" then
            local ok=pcall(nrequire,"monodocs")
            diskReady=ok and type(monodocs)=="table" and type(monodocs.knowledge_lookup)=="function"
        end
        if diskReady then
            local ok,value=pcall(monodocs.knowledge_lookup,topic)
            if ok and type(value)=="string" and #value<=175 then return value end
        end
    end
    local activeTopic,activeAnswer
    local function lookup(topic,explicit)
        topic=normalized(topic)
        topic=aliases[topic] or topic
        local ref=knowledge[topic] or referenceLookup(topic) or diskLookup(topic)
        if ref then activeTopic,activeAnswer=topic,ref; return ref end
        if not explicit or #topic<4 or #topic>40 then return nil end
        local best,score,tie=nil,3,false
        for k in pairs(knowledge) do
            local d=distance(topic,k)
            if d<score then best,score,tie=k,d,false
            elseif d==score then tie=true end
        end
        if best and not tie and score<=1+(#topic>=8 and 1 or 0) then
            activeTopic,activeAnswer=best,knowledge[best]
            return "Did you mean "..best.."? "..activeAnswer
        end
    end
    local function gcd(a,b)
        a,b=math.abs(a),math.abs(b)
        while b~=0 do a,b=b,a%b end
        return a
    end
    local function integerPair(q,cmd)
        local a,b=q:match("^"..cmd.."%s+([+-]?%d+)%s*[, ]%s*([+-]?%d+)$")
        a,b=tonumber(a),tonumber(b)
        if a and b and math.abs(a)<=1000000 and math.abs(b)<=1000000 then return a,b end
    end
    -- Explicitly saved context; document variables survive reopening after save.
    local contextKey="gptmono27context"
    respond = function(raw)
        local q=trim(raw):lower()
        if q=="current topic" then return activeTopic and ("Current topic: "..activeTopic) or "No current topic." end
        if q=="explain that" or q=="tell me about it" or q=="repeat that" then
            return activeAnswer or "Ask a knowledge question first."
        end
        if q=="clear" or q=="forget all" then activeTopic,activeAnswer=nil,nil end
        if q=="help plan" then return "Use plan 5+3; multiply 2; subtract 4. Up to 6 arithmetic steps. Use why to review." end
        local body=q:match("^plan%s+(.+)$")
        if body then
            if body:match("^%s*;") or body:match(";%s*;") or body:match(";%s*$") then return "Invalid plan syntax." end
            local steps,trace={},{}
            local value
            for part in body:gmatch("[^;]+") do
                part=trim(part)
                if #steps>=6 or #part>100 then return "Plan limit: six short steps." end
                steps[#steps+1]=part
            end
            local ops={add="+",subtract="-",multiply="*",divide="/"}
            for i,part in ipairs(steps) do
                local expr=part
                if i>1 then
                    local op,operand=part:match("^(%a+)%s+(.+)$")
                    if op and ops[op] then expr="("..string.format("%.15g",value)..")"..ops[op].."("..operand..")"
                    else
                        if not part:match("^ans%s*[%+%-%*/%^]") then return "Plan step "..i.." must use ans or an arithmetic continuation." end
                        expr=part:gsub("^ans","("..string.format("%.15g",value)..")")
                    end
                end
                local ok,result=pcall(evaluateExpression,expr,nil,{})
                if not ok or type(result)~="number" or result~=result or math.abs(result)==math.huge then
                    return "Plan stopped at step "..i.."; previous answer unchanged."
                end
                value=result
                trace[#trace+1]="Step "..i..": "..formatNumber(value)
            end
            if value==nil then return "Plan needs at least one step." end
            lastCalculationValue=value
            lastCalculationExpression=steps[#steps]
            lastProblemAnswer="Result: "..formatNumber(value)
            lastReason=table.concat(trace,"\n")
            return lastReason.."\n"..lastProblemAnswer
        end
        local programName,script=trim(raw):match("^[Cc][Rr][Ee][Aa][Tt][Ee]%s+[Nn][Dd][Ll][Ee][Ss][Ss]%s+([%w_%-]+)%s*:%s*(.+)$")
        if programName then
            if #programName>32 or #script>511 then return "Program name or source is too long." end
            if script:find("[^ -~]") or script:match("^%s*;") or script:match(";%s*;") then return "Invalid program syntax." end
            local steps=0
            for instruction in script:gmatch("[^;]+") do
                instruction=trim(instruction)
                steps=steps+1
                local op,arg=instruction:match("^(%a+)%s+(.+)$")
                if instruction~="show" then
                    if op=="print" then
                        if #arg>120 then return "Print text too long." end
                    elseif op=="set" or op=="add" or op=="sub" or op=="mul" or op=="div" then
                        local v=tonumber(arg)
                        if not arg:match("^[+-]?%d+$") or not v or math.abs(v)>1000000 or (op=="div" and v==0) then
                            return "Invalid integer operand."
                        end
                    else return "Unknown instruction. Use set, add, sub, mul, div, print, show." end
                end
            end
            if steps==0 or steps>32 then return "Use 1-32 instructions." end
            if type(nrequire)~="function" then return "Native program creation needs Ndless." end
            local ok=pcall(nrequire,"monodocs")
            if not ok or type(monodocs)~="table" or type(monodocs.create_program)~="function" then return "Install the updated monodocs.luax.tns." end
            local called,created,err=pcall(monodocs.create_program,programName,script)
            if not called then return "Native program creation failed." end
            if not created then return err or "Native program creation failed." end
            return "Created native program My Documents/"..programName..".tns"
        end
        local filename=trim(raw):match("^[Cc][Rr][Ee][Aa][Tt][Ee]%s+[Tt][Nn][Ss]%s+(.+)$")
        if filename then
            filename=filename:gsub("%.[Tt][Nn][Ss]$","")
            if #filename>32 or not filename:match("^[%w_%-]+$") then return "Use a 1-32 character file name." end
            if type(nrequire)~="function" then return "Automatic creation needs Ndless. Use TI Save As for a manual copy." end
            local ok=pcall(nrequire,"monodocs")
            if not ok or type(monodocs)~="table" or type(monodocs.create)~="function" then return "Install monodocs.luax.tns first." end
            if not noteTemplate then return "Document template missing from this build." end
            local called,created,err=pcall(monodocs.create,filename,noteTemplate)
            if not called then return "Document creation failed." end
            if not created then return err or "Document creation failed." end
            return "Created My Documents/"..filename..".tns. Open it to enter notes."
        end
        if q=="save context" then
            local v=lastCalculationValue
            if type(v)~="number" or v~=v or math.abs(v)==math.huge then
                return "No finite numeric answer to save."
            end
            local ok,result=pcall(var.store,contextKey,string.format("%.17g",v))
            if not ok or result~=nil then return "Could not save context." end
            return "Context saved. Save the TI document to keep it."
        end
        if q=="restore context" then
            local ok,v=pcall(var.recall,contextKey)
            if not ok or (type(v)~="string" and type(v)~="number") then return "No saved numeric context." end
            v=tonumber(v)
            if not v or v~=v or math.abs(v)==math.huge then return "No saved numeric context." end
            lastCalculationValue=v
            lastProblemAnswer="Result: "..formatNumber(v)
            lastReason="Restored the explicitly saved numeric answer."
            return "Context restored: "..formatNumber(v)
        end
        if q=="forget context" or q=="forget all" then
            local ok,result=pcall(var.store,contextKey,"")
            if not ok or result~=nil then return "Could not erase saved context." end
            lastCalculationValue=nil
            if q=="forget context" then return "Saved numeric context erased." end
            return baseRespond(raw)
        end
        if q=="help extra" then
            return "New: help plan; current topic; explain that; create ndless NAME: set 5; add 2; show. create tns NAME; gcd 48 18; lcm 12 18; prime 97; factor 84; ans*2; multiply 4; lookup gravity; define atom; topics 2; reference physics; history gravity; save context; restore context; forget context."
        end
        local category,pageText=q:match("^reference%s+([a-z]+)%s+(%d+)$")
        category=category or q:match("^reference%s+([a-z]+)$")
        if category then
            local keys={}
            for _,shard in pairs(referenceShards) do
                for key,group in shard:gmatch("([^\t\n]+)\t([^\t\n]+)\t[^\n]+") do
                    if group==category then keys[#keys+1]=key end
                end
            end
            table.sort(keys)
            local result={}
            if #keys==0 then return "Unknown reference category." end
            local pages=math.ceil(#keys/8)
            local page=tonumber(pageText) or 1
            if page<1 or page>pages then return "Reference pages: 1-"..pages end
            for i=(page-1)*8+1,math.min(#keys,page*8) do result[#result+1]=keys[i] end
            return category..": "..table.concat(result,", ").." (page "..page.."/"..pages..")"
        end
        if q=="topics" or q:match("^topics%s+%d+$") then
            local keys={}
            for k in pairs(knowledge) do keys[#keys+1]=k end
            table.sort(keys)
            local page=tonumber(q:match("%d+$")) or 1
            local pages=math.ceil(#keys/8)
            if page<1 or page>pages then return "Topic pages: 1-"..pages end
            local result={}
            for i=(page-1)*8+1,math.min(page*8,#keys) do result[#result+1]=keys[i] end
            return "Topics "..page.."/"..pages..": "..table.concat(result,", ")
        end
        local topic=q:match("^lookup%s+(.+)$")
        if topic then return lookup(topic,true) or "Topic not indexed. Type topics." end
        local question=normalized(q)
        local ndlessIntent={
            ["how do i create an ndless app"]="ndless build",
            ["how to create an ndless app"]="ndless build",
            ["how to make an ndless program"]="ndless build",
            ["how do i compile ndless code"]="ndless compiler",
            ["how to draw graphics in ndless"]="ndless graphics",
            ["how to read keys in ndless"]="ndless keypad"
        }
        if ndlessIntent[question] then return lookup(ndlessIntent[question],false) end
        if question=="ndless tutorial" then
            return "1. Install a matching Ndless release and SDK.\n2. Write main in C or C++.\n3. Compile and link for ARM.\n4. Package with genzehn and make-prg.\n5. Transfer the TNS and test on Clickpad."
        end
        local term=question:match("^what is%s+(.+)$") or question:match("^define%s+(.+)$") or question:match("^explain%s+(.+)$")
        if term then
            local answer=lookup(term,false) or lookup(term:gsub("^the%s+",""),false) or lookup(term:gsub("^an?%s+",""),false)
            if answer then return answer end
        end
        local factor=q:match("^factor%s+([+-]?%d+)$")
        if factor then
            local n=tonumber(factor)
            if not n or math.abs(n)>1000000 or n==0 then return "Factorization requires a nonzero integer up to 1000000 in magnitude." end
            local result={}
            if n<0 then result[1]="-1"; n=-n end
            local d=2
            while d*d<=n do
                while n%d==0 do result[#result+1]=tostring(d); n=n/d end
                if d==2 then d=3 else d=d+2 end
            end
            if n>1 then result[#result+1]=tostring(n) end
            if #result==0 then result[1]="1" end
            return "Factors: "..table.concat(result," * ")
        end
        local op,value=q:match("^([%a]+)%s+([+-]?%d+%.?%d*)$")
        local operators={add="+",subtract="-",multiply="*",divide="/"}
        if op and operators[op] and lastCalculationValue and value then
            return baseRespond("("..string.format("%.15g",lastCalculationValue)..")"..operators[op].."("..value..")")
        end
        local needle=q:match("^history%s+(.+)$")
        if needle then
            local found={}
            for i=#messages-1,1,-1 do
                local m=messages[i]
                if m.role=="YOU" and m.text:lower():find(needle,1,true) then
                    found[#found+1]=m.text:sub(1,80)
                    if #found==4 then break end
                end
            end
            return #found>0 and table.concat(found,"\n") or "No matching chat questions."
        end
        for _,cmd in ipairs({"gcd","lcm"}) do
            if q:match("^"..cmd.."%s") then
                local a,b=integerPair(q,cmd)
                if not a then return "Use two integers, each at most 1000000 in magnitude." end
                local g=gcd(a,b)
                local v=g
                if cmd=="lcm" then v=(g==0) and 0 or math.abs(a/g*b) end
                lastCalculationValue=v
                lastProblemAnswer=cmd:upper()..": "..string.format("%.0f",v)
                lastReason="Euclidean algorithm: repeatedly take the remainder until it is zero."
                if cmd=="lcm" then lastReason=lastReason.." LCM = abs(a*b)/GCD for nonzero inputs." end
                return lastProblemAnswer
            end
        end
        local p=q:match("^prime%s+([+-]?%d+)$")
        if p then
            local v=tonumber(p)
            if not v or math.abs(v)>1000000 then return "Prime check limit: 1000000." end
            if v<2 then return p.." is not prime." end
            local d=2
            while d*d<=v do
                if v%d==0 then return p.." is composite; divisor "..d.."." end
                if d==2 then d=3 else d=d+2 end
            end
            return p.." is prime."
        end
        if q:match("^ans%s*[%+%-%*/%^]") then
            if not lastCalculationValue then return "No previous numeric answer." end
            local expr=q:gsub("^ans","("..string.format("%.15g",lastCalculationValue)..")")
            return baseRespond(expr)
        end
        local answer=baseRespond(raw)
        if q=="help" then answer=answer.."\nType HELP EXTRA for new commands." end
        return answer
    end
end
