const fs=require('node:fs'),assert=require('node:assert/strict')
const source=fs.readFileSync(__dirname+'/../index.html','utf8')
const fn=new Function(source.slice(source.indexOf('function investigate('),source.indexOf('function askAgent('))+';return investigate')()
function run(now,prev,opts={}){
 const rows=[prev,now].flatMap((period,p)=>period.map(([group,a,b=0,ad])=>({p,row:[group],a,b,ad,day:0})))
 const sum=(p,i)=>p.reduce((s,a)=>s+a[i],0)
 const value=p=>sum(p,1)/(opts.ratio?sum(p,2):1)
 const current=value(now),previous=value(prev)
 return fn({rows,fields:[0],groupKey:(r,i)=>r[i],label:()=> 'group',n:1,current,previous,delta:current-previous,first:-1,...opts})
}
const before=[['A',100],['B',100]]
assert.equal(run([['A',10],['B',110]],before).path[0].k,'A')
assert.equal(run([['A',100],['B',150]],before).path[0].k,'B')
assert.match(run([['A',50],['B',150]],before).title,/Offsetting/)
assert.match(run(before,before).title,/No net/)
assert.match(run(before,before,{warning:true}).title,/coverage/)
assert.match(run([['A',100]],before).title,/gaps/)
assert.match(run([['A',1,0]],[['A',2,3]],{ratio:true}).title,/undefined/)
const r=run([['A',5,50],['B',10,50]],[['A',10,50],['B',10,50]],{ratio:true})
assert(Math.abs(r.path[0].c+.05)<1e-8)
const ads=(n,rev)=>[['x',rev,0,[n,n,n,rev]]]
assert.match(run(ads(100,50),ads(100,100)).evidence.join(),/eCPM/)
assert.match(run(ads(50,50),ads(100,100)).evidence.join(),/Request volume/)
console.log('10 investigation checks passed')
