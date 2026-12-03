-- Appended to the legacy test harness to reuse its local helpers.
loadApp()
has(send('gcd 48 18'), 'GCD: 6', 'greatest common divisor')
has(send('lcm 12 18'), 'LCM: 36', 'least common multiple')
has(send('lcm 0 0'), 'LCM: 0', 'zero lcm')
has(send('gcd -48 18'), 'GCD: 6', 'negative gcd')
has(send('prime 97'), '97 is prime', 'prime check')
has(send('prime 91'), 'divisor 7', 'composite check')
has(send('2+3'), 'Result: 5', 'numeric context seed')
has(send('ans*4'), 'Result: 20', 'numeric context')
has(send('lookup gravity'), 'Gravity attracts masses', 'knowledge retrieval')
has(send('history gravity'), 'lookup gravity', 'chat history search')
has(send('lookup unknown'), 'Topic not indexed', 'unknown lookup')
print('GPT-MONO 2.7 preview tests passed.')

has(send('define atom'), 'nucleus', 'natural language knowledge')
has(send('what is momentum?'), 'mass times velocity', 'question punctuation')
has(send('lookup gravty'), 'Did you mean gravity?', 'bounded typo correction')
has(send('lookup ohms law'), 'V=IR', 'knowledge alias')
has(send('topics 2'), 'Topics 2/', 'paginated knowledge')
has(send('factor 84'), '2 * 2 * 3 * 7', 'integer factorization')
has(send('factor -12'), '-1 * 2 * 2 * 3', 'signed factorization')
has(send('factor 0'), 'nonzero integer', 'invalid factorization')
has(send('5+5'), 'Result: 10', 'context seed')
has(send('multiply 3'), 'Result: 30', 'context continuation')
print('Extended knowledge and language tests passed.')

has(send('7*8'), 'Result: 56', 'persistent context seed')
has(send('save context'), 'Context saved', 'save numeric context')
loadApp()
has(send('restore context'), 'Context restored: 56', 'restore numeric context')
has(send('ans+4'), 'Result: 60', 'continue restored calculation')
has(send('forget context'), 'Saved numeric context erased', 'erase context')
loadApp()
has(send('restore context'), 'No saved numeric context', 'verify erased context')
has(send('2+2'), 'Result: 4', 'second context seed')
has(send('save context'), 'Context saved', 'save before forget all')
has(send('forget all'), 'All saved notes, facts, and rules have been erased', 'forget all context')
loadApp()
has(send('restore context'), 'No saved numeric context', 'forget all persisted')
print('Persistent numeric context tests passed.')

has(send('lookup isotope'), 'equal proton counts', 'reference shard lookup')
has(send('what is a black hole?'), 'event horizon', 'article-aware knowledge question')
has(send('define binary search'), 'halves a sorted search interval', 'reference natural language')
has(send('reference astronomy'), 'astronomical unit', 'reference category')
has(send('reference unknown'), 'Unknown reference category', 'unknown category')
print('Reference shard tests passed.')

has(send('create tns ../escape'), 'character file name', 'reject unsafe filename')
has(send('create tns Notes'), 'needs Ndless', 'stock Lua fallback')
nrequire=function(name) assert(name=='monodocs') end
monodocs={create=function(name, bytes)
    assert(name=='Notes')
    assert(#bytes>=64)
    assert(bytes:sub(1,6)=='*TIMLP' or bytes:sub(1,4)=='PK\3\4')
    local file=assert(io.open('preview/note-template.tns','rb'))
    local expected=file:read('*a')
    file:close()
    assert(bytes==expected,'embedded template differs from generated TNS')
    return true
end}
has(send('create tns Notes.tns'), 'Created My Documents/Notes.tns', 'mock native export')
nrequire=nil
monodocs=nil

has(send('create ndless Demo: set 5; add 2; show'), 'needs Ndless', 'native program fallback')
has(send('create ndless Demo: div 0'), 'Invalid integer operand', 'native zero division')
has(send('create ndless Demo: execute anything'), 'Unknown instruction', 'native instruction validation')
nrequire=function(name) assert(name=='monodocs') end
monodocs={create_program=function(name,script)
    assert(name=='Demo' and (script=='set 5; add 2; show' or script=='set 0000000005 ; add 2 ; show'))
    return true
end}
has(send('create ndless Demo: set 5; add 2; show'), 'Created native program My Documents/Demo.tns', 'native generation mock')
has(send('create ndless Demo: set 0000000005 ; add 2 ; show'), 'Created native program My Documents/Demo.tns', 'spaced and zero-padded operands')
nrequire=nil
monodocs=nil

has(send('define atom'), 'nucleus', 'topic context seed')
has(send('current topic'), 'Current topic: atom', 'topic context')
has(send('explain that'), 'nucleus', 'topic followup')
has(send('plan 5+3; multiply 2; subtract 4'), 'Result: 12', 'multi-step plan')
has(send('plan 5; divide 0'), 'Plan stopped at step 2', 'failed plan')
has(send('ans+1'), 'Result: 13', 'failed plan retains answer')
has(send('plan 1; add 1; add 1; add 1; add 1; add 1; add 1'), 'Plan limit', 'bounded plan')
nrequire=function(name) assert(name=='monodocs') end
monodocs={knowledge_lookup=function(key) if key=='external sample' then return 'Storage-backed sample.' end end}
has(send('lookup external sample'), 'Storage-backed sample.', 'disk retrieval integration')
nrequire=nil
monodocs=nil

has(send('lookup ndless build'), 'nspire-gcc', 'Ndless build knowledge')
has(send('how to create an ndless app'), 'genzehn', 'natural language SDK routing')
has(send('ndless tutorial'), 'Install a matching Ndless', 'Ndless tutorial')
has(send('reference ndless 2'), 'page 2/6', 'Ndless reference pagination')
has(send('lookup ndless luna'), 'does not compile C', 'native vs Lua formats')
