on = {}
platform = { window = { width=function() return 320 end, height=function() return 217 end, invalidate=function() end, setFocus=function() end } }
local store = {}
local function deepCopy(v)
  if type(v) ~= 'table' then return v end
  local c = {}; for k,x in pairs(v) do c[k] = deepCopy(x) end; return c
end
var = {
  store=function(name, value) store[name] = deepCopy(value); return nil end,
  recall=function(name) return deepCopy(store[name]) end,
  recallStr=function(name) return store[name] end,
}
local output = {}
local gc = {
 setColorRGB=function() end, fillRect=function() end, setFont=function() end,
 drawString=function(self,s) table.insert(output,tostring(s)) end, drawLine=function() end,
 getStringHeight=function() return 8 end,
 getStringWidth=function(self,s) return #s*4 end
}
local function loadApp()
  on = {}
  local f, err = loadfile('GPT-MONO-2.6.lua'); assert(f, err); f(); on.create()
end
local function send(s)
  for i=1,#s do on.charIn(string.sub(s,i,i)) end
  on.enterKey(); output = {}; on.paint(gc); return table.concat(output,' | ')
end
local function has(s, needle, label)
  assert(string.find(s, needle, 1, true), label .. ' failed; output was: ' .. s)
end
local function lacks(s, needle, label)
  assert(not string.find(s, needle, 1, true), label .. ' unexpectedly included: ' .. needle .. '; output: ' .. s)
end
loadApp()
has(send('2*(8+3)^2'), 'Result: 242', 'arithmetic regression')
has(send('why'), '8 + 3 = 11', 'operation trace parentheses')
has(send('why'), '2 * 121 = 242', 'operation trace outer multiplication')
has(send('2+3*4'), 'Result: 14', 'precedence')
has(send('why'), '3 * 4 = 12', 'precedence trace multiply')
has(send('why'), '2 + 12 = 14', 'precedence trace add')
has(send('differentiate x^3+2*x^2+5*x+7'), '3*x^2 + 4*x + 5', 'symbolic derivative')
has(send('integrate 3*x^2+4*x+2'), 'x^3 + 2*x^2 + 2*x + C', 'symbolic integral')
has(send('solve x^2-5*x+6=0'), 'x = 2 or x = 3', 'quadratic solver')
has(send('solve system: 2*x+3*y=7; x-y=1'), 'x = 2', '2x2 system x')
has(send('solve system: 2*x+3*y=7; x-y=1'), 'y = 1', '2x2 system y')
has(send('why'), 'R2 <- R2', 'system elimination trace')
has(send('solve system: y=4; x+y=6'), 'x = 2', 'pivot swap system x')
has(send('solve system: y=4; x+y=6'), 'y = 4', 'pivot swap system y')
has(send('solve system: x+y+z=6; 2*x-y+z=3; x+2*y-z=2'), 'x = 1', '3x3 system x')
has(send('solve system: x+y+z=6; 2*x-y+z=3; x+2*y-z=2'), 'y = 2', '3x3 system y')
has(send('solve system: x+y+z=6; 2*x-y+z=3; x+2*y-z=2'), 'z = 3', '3x3 system z')
has(send('solve system: x+y=2; 2*x+2*y=4'), 'infinitely many', 'dependent system')
has(send('solve system: x+y=2; x+y=3'), 'inconsistent', 'inconsistent system')
has(send('solve system: x*y=4; x+y=5'), 'nonlinear', 'reject nonlinear system')
has(send('what is twenty percent of fifty'), 'Result: 10', 'spoken percentage')
has(send('average of 4, 8 and 12'), 'Result: 8', 'spoken average')
has(send('what is one hundred and twenty one plus thirty two'), 'Result: 153', 'compound spoken hundreds')
has(send('what is three squared'), 'Result: 9', 'spoken square')
has(send('what is ten percent of two hundred'), 'Result: 20', 'word percentage')
has(send('remember project=DevonCraft'), 'Remembered', 'save named note')
has(send('fact rain'), 'Fact stored', 'save fact')
has(send('if rain then ground is wet'), 'I understood that as a rule', 'save rule')
loadApp()
has(send('what is my project?'), 'Your project is DevonCraft', 'persistent note reload')
has(send('ask rain'), 'KNOWN: rain', 'persistent fact reload')
has(send('infer'), 'derived 1 new fact', 'persistent inference')
has(send('ask ground is wet'), 'KNOWN: ground is wet', 'persistent inferred fact')
has(send('clear'), 'Saved notes, facts, and rules were kept', 'chat clear retains memory')
has(send('what is my project?'), 'Your project is DevonCraft', 'memory survives chat clear')
has(send('forget project'), 'Forgot the saved note', 'forget persistent note')
loadApp()
has(send('what is my project?'), "don't have that in my session memory", 'forget persists')
has(send('memory status'), 'Restored', 'memory status')
has(send('forget all'), 'All saved notes, facts, and rules have been erased', 'forget all')
loadApp()
has(send('memory status'), 'Restored 0 note(s), 0 fact(s), and 0 rule(s)', 'empty memory reload')
has(send('evaluate x^2+1 at x=3'), 'At x = 3: x^2+1 = 10', 'function evaluation')
has(send('why'), 'Substitute x = 3', 'function evaluation trace')
has(send('table x^2 from -2 to 2 step 1'), '-2 4', 'table first row')
has(send('table x^2 from -2 to 2 step 1'), '2 4', 'table last row')
has(send('table x from 3 to 1'), '3 3', 'descending table default step')
has(send('stats: 2,4,4,6,8'), 'Mean: 4.8', 'statistics mean')
has(send('stats: 2,4,4,6,8'), 'Median: 4', 'statistics median')
has(send('stats: 2,4,4,6,8'), 'Mode: 4 (2 times)', 'statistics mode')
has(send('stats: 2,4,4,6,8'), 'Population SD:', 'population standard deviation')
has(send('stats: 1,2,3,4'), 'Sample SD:', 'sample standard deviation')
has(send('table x^2 from 1 to 20'), 'increase the step size', 'table row safety cap')
has(send('stats: 1, two, 3'), 'each data item must be a number', 'invalid statistics input')
print('GPT-MONO 2.6 tests passed: legacy compatibility, operation traces, symbolic calculus, linear systems, spoken math, persistent memory, inference, function evaluation/tables and statistics.')
