const auth=(()=>{
 const KEY='eh-session';
 const ROOT=new URL('..',document.currentScript.src);
 const url=path=>new URL(path,ROOT).href;
 const get=()=>{
  try{const s=JSON.parse(localStorage.getItem(KEY)||'null');
   if(s&&s.token&&Date.parse(s.expiresAt)>Date.now())return s}catch(e){}
  return null};
 const save=s=>{try{localStorage.setItem(KEY,JSON.stringify(s))}catch(e){}};
 const clear=()=>{try{localStorage.removeItem(KEY)}catch(e){}};
 const isAdmin=s=>!!s&&s.user.role==='ADMIN';
 const DEMO=['demo.cliente@ecosense.local','demo.admin@ecosense.local'];
 const isDemo=s=>!!s&&DEMO.includes(String(s.user.email).toLowerCase());
 const home=s=>isAdmin(s)?url('admin/'):url('index.html');
 const safeNext=next=>{
  if(!next)return null;
  try{const u=new URL(next,location.href);
   return u.origin===location.origin&&!u.pathname.endsWith('/login.html')?u.href:null}catch(e){return null}};
 const loginUrl=next=>url('login.html')+(next?`?next=${encodeURIComponent(next)}`:'');
 return{
  get,save,clear,isAdmin,isDemo,home,safeNext,url,
  roleLabel:r=>r==='ADMIN'?'Administrador':'Usuário',
  toLogin(){clear();location.replace(loginUrl(location.href))},
  logout(){clear();location.replace(loginUrl())},
  async demo(role){const s=await api.demo(role==='ADMIN'?'ADMIN':'USER');save(s);return s},
  async ensure(role){
   let s=get();
   if(!s||(isDemo(s)&&isAdmin(s)!==(role==='ADMIN')))s=await this.demo(role);
   return s},
  require(role){
   const s=get();
   if(!s){this.toLogin();return null}
   if(role==='ADMIN'&&!isAdmin(s)){location.replace(home(s));return null}
   return s},
  setUser(user){const s=get();if(s){s.user=user;save(s)}}
 };
})();
