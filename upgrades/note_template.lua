platform.apiLevel = '2.4'
local note = ""
function on.charIn(c)
    if #note+#c<=4096 then note=note..c end
    platform.window:invalidate()
end
function on.backspaceKey()
    note=note:sub(1,-2)
    platform.window:invalidate()
end
function on.enterKey() on.charIn("\n") end
function on.save() return {note} end
function on.restore(state)
    if type(state)=="table" and type(state[1])=="string" then note=state[1]:sub(1,4096) end
end
function on.paint(gc)
    gc:setColorRGB(255,255,255)
    gc:fillRect(0,0,platform.window:width(),platform.window:height())
    gc:setColorRGB(0,0,0)
    gc:setFont("sansserif","r",9)
    gc:drawString("GPT-MONO Notes - Ctrl+S to save",4,4,"top")
    local width=platform.window:width()-8
    local lines={""}
    for i=1,#note do
        local c=note:sub(i,i)
        if c=="\n" then lines[#lines+1]=""
        elseif gc:getStringWidth(lines[#lines]..c)>width then lines[#lines+1]=c
        else lines[#lines]=lines[#lines]..c end
    end
    local count=math.max(1,math.floor((platform.window:height()-24)/12))
    for i=math.max(1,#lines-count+1),#lines do
        gc:drawString(lines[i],4,20+12*(i-math.max(1,#lines-count+1)),"top")
    end
end
