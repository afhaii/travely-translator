import assert from 'node:assert/strict';
let checks=0;
async function api(method,path,status,token,body){
  const res=await fetch('http://127.0.0.1:8080/api/'+path,{
    method,headers:{'Content-Type':'application/json',...(token?{Authorization:'Bearer '+token}:{})},
    body:JSON.stringify(body)
  });
  const json=await res.json();
  assert.equal(res.status,status,method+' '+path+' '+res.status+' '+json.message);
  console.log('OK',++checks,method,path,status);
  return json.data;
}
const login=(name,password='travely123',code=200)=>api('POST','auth/login',code,null,{email:name+'@travely.app',password});
await login('nurradit','salah',401);
await api('GET','favorites',401);
const a=await login('nurradit'), b=await login('erge');
assert.ok(!('password' in a.user));
assert.equal((await api('GET','auth/me',200,a.token)).id,a.user.id);
const payload={source_text:'Hotel? 🏨',translated_text:'ホテル',source_language:'English',target_language:'Japanese',category:'Hotel',user_id:b.user.id};
await api('POST','favorites',422,a.token,{...payload,category:'Invalid'});
const row=await api('POST','favorites',201,a.token,payload);
const path='favorites/'+row.id;
try {
  assert.equal(row.user_id,a.user.id);
  assert.equal((await api('GET',path,200,a.token)).source_text,payload.source_text);
  assert.ok((await api('GET','favorites',200,a.token)).some(x=>x.id===row.id));
  assert.ok(!(await api('GET','favorites',200,b.token)).some(x=>x.id===row.id));
  for(const method of ['GET','PUT','DELETE']) await api(method,path,404,b.token,method==='PUT'?payload:undefined);
  assert.equal((await api('PUT',path,200,a.token,{...payload,category:'General'})).category,'General');
} finally {
  await api('DELETE',path,200,a.token);
  await api('GET',path,404,a.token);
  for(const user of [a,b]) await api('POST','auth/logout',200,user.token);
}
await api('GET','auth/me',401,a.token);
console.log(checks,'tes lulus');