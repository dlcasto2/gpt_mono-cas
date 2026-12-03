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
    respond = function(raw)
        local q=trim(raw):lower()
        if q=="help extra" then
            return "New: gcd 48 18; lcm 12 18; prime 97; ans*2; lookup gravity; topics; history gravity."
        end
        if q=="topics" then
            local keys={}
            for k in pairs(knowledge) do keys[#keys+1]=k end
            table.sort(keys)
            return table.concat(keys,", ")
        end
        local topic=q:match("^lookup%s+(.+)$")
        if topic then return knowledge[topic] or "Topic not indexed. Type topics." end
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
