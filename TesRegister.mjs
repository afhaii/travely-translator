import assert from 'node:assert/strict';
import {randomUUID} from 'node:crypto';

const port = Number(process.env.TRAVELY_TEST_PORT || 8080);
const url = 'http://127.0.0.1:' + port + '/api/auth/';
const email = 'qa-' + randomUUID() + '@example.test';
const password = randomUUID();
const form = {name:'  Demo Register  ', email, password};
let checks = 0;
async function check(route, status, body, token) {
  const response = await fetch(url + route, {
    method: route === 'me' ? 'GET' : 'POST',
    headers: {'Content-Type':'application/json', ...(token ? {Authorization:'Bearer '+token} : {})},
    body: JSON.stringify(body),
  });
  assert.equal(response.status, status, route+' returned '+response.status);
  const json = await response.json();
  assert.ok(!JSON.stringify(json).includes(password));
  assert.ok(!json.data?.user?.password);
  console.log(++checks, route, status);
  return json;
}

for (const [field,value] of [
  ['name','  '], ['name','a'.repeat(101)], ['email','invalid'],
  ['email','a'.repeat(151)+'@example.test'], ['password','short'],
  ['password','a'.repeat(73)], ['password',[]], ['password','12345678\0'],
  ['name','X'], ['password_confirmation','different']
]) {
  const result=await check('register',422,{...form,[field]:value});
  assert.ok(result.errors[field]);
}
const result=await check('register',201,{...form,email:' '+email.toUpperCase()+' ',id:0});
const user=result.data.user;
assert.ok(user.id>0);
assert.match(result.data.token,/^[a-f0-9]{64}$/);
assert.equal((await check('me',200,undefined,result.data.token)).data.id,user.id);
await check('logout',200,undefined,result.data.token);
await check('me',401,undefined,result.data.token);
assert.equal(user.name,'Demo Register');
assert.equal(user.email,email);
assert.ok((await check('register',409,form)).errors.email);
await check('me',401);
const login=await check('login',200,{email,password});
assert.equal((await check('me',200,undefined,login.data.token)).data.id,user.id);
await check('logout',200,undefined,login.data.token);
await check('me',401,undefined,login.data.token);
console.log(checks,'passed. Test account:',email);