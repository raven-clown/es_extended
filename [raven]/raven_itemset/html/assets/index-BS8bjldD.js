(function(){const e=document.createElement("link").relList;if(e&&e.supports&&e.supports("modulepreload"))return;for(const r of document.querySelectorAll('link[rel="modulepreload"]'))i(r);new MutationObserver(r=>{for(const s of r)if(s.type==="childList")for(const a of s.addedNodes)a.tagName==="LINK"&&a.rel==="modulepreload"&&i(a)}).observe(document,{childList:!0,subtree:!0});function t(r){const s={};return r.integrity&&(s.integrity=r.integrity),r.referrerPolicy&&(s.referrerPolicy=r.referrerPolicy),r.crossOrigin==="use-credentials"?s.credentials="include":r.crossOrigin==="anonymous"?s.credentials="omit":s.credentials="same-origin",s}function i(r){if(r.ep)return;r.ep=!0;const s=t(r);fetch(r.href,s)}})();const qd=!1;var Yd=Array.isArray,Mv=Array.prototype.indexOf,ma=Array.prototype.includes,ql=Array.from,Zd=Object.defineProperty,Ur=Object.getOwnPropertyDescriptor,Jd=Object.getOwnPropertyDescriptors,Sv=Object.prototype,yv=Array.prototype,af=Object.getPrototypeOf,fh=Object.isExtensible;function bv(n){return typeof n=="function"}const ms=()=>{};function wv(n){return n()}function Yc(n){for(var e=0;e<n.length;e++)n[e]()}function Ev(){var n,e,t=new Promise((i,r)=>{n=i,e=r});return{promise:t,resolve:n,reject:e}}const At=2,vs=4,Yl=8,Tv=1<<24,Mi=16,Xn=32,vi=64,Kd=128,of=256,Mn=512,gi=1024,vn=2048,di=4096,Cn=8192,fn=16384,_r=32768,to=1<<25,Hr=65536,wl=1<<17,Av=1<<18,yo=1<<19,zn=1<<25,na=1<<21,Or=1<<22,ni=1<<23,Rv=1<<27,Si=1<<26,fs=Symbol("$state"),$d=Symbol("component"),Cv=Symbol("legacy props"),Qd=Symbol("attributes"),Zc=Symbol("class"),Jc=Symbol("style"),Kc=Symbol("text"),rA=Symbol("hmr anchor"),Pv=1,Lv=2,jd=4,Iv=8,Nv=16,Dv=1,Uv=2,Fv=4,Ov=8,zv=16,Bv=1,kv=2,Gv=4,ep=1,tp={},Fn=Symbol("uninitialized"),Hv="http://www.w3.org/1999/xhtml";function Vv(){console.warn("https://svelte.dev/e/derived_inert")}function Wv(){console.warn("https://svelte.dev/e/svelte_boundary_reset_noop")}function np(n){return n===this.v}function ip(n,e){return n!=n?e==e:n!==e||n!==null&&typeof n=="object"||typeof n=="function"}function rp(n){return!ip(n,this.v)}function Xv(n){throw new Error("https://svelte.dev/e/lifecycle_outside_component")}function qv(n,e,t){throw new Error("https://svelte.dev/e/each_key_duplicate")}function Yv(n){throw new Error("https://svelte.dev/e/effect_in_teardown")}function Zv(){throw new Error("https://svelte.dev/e/effect_in_unowned_derived")}function Jv(n){throw new Error("https://svelte.dev/e/effect_orphan")}function Kv(){throw new Error("https://svelte.dev/e/effect_update_depth_exceeded")}function sp(){throw new Error("https://svelte.dev/e/invalid_bundler_config")}function $v(n){throw new Error("https://svelte.dev/e/props_invalid_value")}function Qv(){throw new Error("https://svelte.dev/e/state_descriptors_fixed")}function jv(){throw new Error("https://svelte.dev/e/state_prototype_fixed")}function e0(){throw new Error("https://svelte.dev/e/state_unsafe_mutation")}function t0(){throw new Error("https://svelte.dev/e/svelte_boundary_reset_onerror")}let ap=!1,va=!1,n0=!1,lf=!1;function i0(){va=!0}let os=[];function op(){var n=os;os=[],Yc(n)}function no(n){if(os.length===0&&!Ka){var e=os;queueMicrotask(()=>{e===os&&op()})}os.push(n)}function r0(){for(;os.length>0;)op()}const s0=-7169;function kn(n,e){n.f=n.f&s0|e}function bo(n){(n.f&Mn)!==0||n.edges===null?kn(n,gi):kn(n,di)}let Kt=null;function El(n){Kt=n}function It(n,e=!1,t){Kt={p:Kt,i:!1,c:null,e:null,s:n,x:null,r:Ut,l:va&&!e?{s:null,u:null,$:[]}:null}}function Nt(n){var e=Kt,t=e.e;if(t!==null){e.e=null;for(var i of t)Sp(i)}return n!==void 0&&(e.x=n),e.i=!0,Kt=e.p,cf(n)}function cf(n={}){return Zd(n,$d,{value:!0}),n}function ga(){return!va||Kt!==null&&Kt.l===null}let lp=null;function a0(n,e,t,i){var r=e.map(ga()?ia:uf);{i(r);return}}function o0(n){for(;n.merged!==null;)n=n.merged;return n}function ia(n){var e=At|vn;return Ut!==null&&(Ut.f|=yo),{ctx:Kt,deps:null,dv:null,edges:null,effects:null,equals:np,f:e,fn:n,reactions:null,rv:0,v:Fn,wv:0,parent:Ut,ac:null}}const hh=Symbol("obsolete");function Re(n){const e=ia(n);return Pp(e),e}function uf(n){const e=ia(n);return e.equals=rp,e}function l0(n){var e=n.effects;if(e!==null){n.effects=null;for(var t=0;t<e.length;t+=1)Fi(e[t])}}function Zl(n){var e=Ut,t=n.parent;if(!Er&&t!==null&&n.v!==Fn&&(t.f&(fn|Cn))!==0)return Vv(),bo(n),n.v;Vr(t);try{return l0(n),Dp(n)}finally{Vr(e)}}function io(n){var e=n;if(Mf(e)){var t=qn?.records,i=t?.get(e);i!==void 0&&Ll(i.deps,i.dv)?(t.delete(e),Op(e,i)):Zl(e)}}function Tl(n){var e=ls,t=e.get(n);if(t!==void 0||xi!==null&&(n.f&Mn)===0&&(t=H0(n),t!==void 0))return t;var i=ao,r=qn,s=kt.get(n),a=s??n,o=s===void 0?(n.f&Si)!==0:s.assigned,l=r.get_record(n);return o&&!xf((l??n).deps,a.wv)?t=a:l!==void 0&&Ll(l.deps,l.dv)?t=l:s===void 0&&!o&&n.dv!==null&&Ll(n.deps,n.dv)?t=n:(Zl(n),t=r.records?.get(n)??n),(n.f&Mn)!==0?e.set(n,t):xi!==null&&V0(n,t,i),t}function c0(n){if(n.effects!==null)for(const e of n.effects)(e.teardown||(e.f&Rv)!==0)&&(e.teardown?.(),e.fn!==null&&(e.teardown=ms),Sf(e),pf(e))}function cp(n){if(n.effects!==null)for(const e of n.effects)e.teardown&&e.fn!==null&&oo(e)}let Br=null,Ts=null,an=null,Ro=null,en=null;function $c(n){en=n}function Al(n){var e=en={reverted_values:new Map(en?.reverted_values),derived_cache:new Map,parent:en};for(const[t,i]of n??[])e.reverted_values.set(t,i);return e}function up(n){for(var e=en;e!==null;e=e.parent)e.reverted_values.delete(n),e.derived_cache.clear()}let kt=null,ls=null,qn=null,Qc=null;var ac=new Set;let Ka=!1,$a=null,dl=null;var dh=0,jr=null,oc=0;let u0=1,lc=null,ph=0;const jc=[],Rl=[];function f0(n){for(let e=Rl.length-1;e>=0;e--)n.wv>=Rl[e]&&jc[e].push(n)}class Ki{id=u0++;started=!1;linked=!0;prev=null;next=null;async_deriveds=new Map;current=new Map;previous=new Map;records=null;folded=[];#n=null;#o=null;#e=new Map;#i=[];#r=null;#s=new Map;#t=[];#a=new Set;#c=new Set;is_fork=!1;merged=null;merge_requests=new Set;#E=!1;#u=!1;constructor(){Ts===null?Br=Ts=this:(Ts.next=this,this.prev=Ts),Ts=this}#p(){return!1}#h(e){return this.#a.has(e)||(e.f&zn)!==0&&!this.#c.has(e)}is_skipped(e){for(var t=e;t!==null;t=t.parent)if(this.#h(t))return!0;return!1}is_blocked_by(e,t=null){return!1}is_boundary_ready(e){return!0}skip_effect(e){this.#a.add(e),this.#c.delete(e)}unskip_effect(e){(this.#a.delete(e)||!this.#c.has(e)&&((e.f&zn)!==0||this.folded.some(t=>t.#a.has(e))))&&this.revalidate_branch(e),this.#c.add(e)}get has_skipped_branches(){return this.#a.size>0}unskip_new_effect(e){this.#c.add(e)}revalidate_branch(e){for(var t=e.first;t!==null;t=t.next){var i=t.f;(i&(fn|Cn))===0&&!this.#h(t)&&((i&(Xn|vi|wl))===0&&t.fn!==null&&this.schedule(t,di),this.revalidate_branch(t))}}#m(e){var t=[];for(const a of this.#t)if(!((a.f&(fn|Cn))!==0||(a.f&(vn|di))===0)){for(var i=a,r=!1;i.parent!==null;){i=i.parent;var s=i.f;if((s&(vi|Xn))!==0){if(i.wv===e){r=!0;break}i.wv=e}}r||t.push(i)}return this.#t=[],t}#f(){for(var e=this;e!==null;)e=e.#M()}#M(){if(an=Ro=this,this.#i.length>0){for(const M of this.#i){var e=this.#e.get(M)??0;e<=1?this.#e.delete(M):this.#e.set(M,e-1)}this.#i.length=0}if(en?.derived_cache.clear(),this.started=!0,lc=this.id,this.#s.size>0){for(const[M,E]of this.#s)this.#x(M,E);this.#s.clear()}this.activate();for(var t=$a=[],i=[],r=dl=[],s=ph+1;this.#t.length>0;){dh++>1e3&&(this.#d(),m0());var a=++ph,o=this.#m(a);jc.push(o),Rl.push(a);try{for(let M=0;M<o.length;M++){var l=o[M];(l.f&fn)===0&&this.#g(l,t,i,a)}}catch(M){const E=this.#p();if(E)this.#l(i),this.#l(t),this.#l(this.#t),this.#l(r);else{for(const S of this.#t)kn(S,gi);for(const S of r)kn(S,gi)}this.#t=[];for(const S of o)eu(S,0);throw E||this.discard(),M}finally{jc.pop(),Rl.pop()}if(this.#t.length>0){for(const M of i)this.#t.push(M);for(const M of t)this.#t.push(M);i.length=0,t.length=0}}if(an=null,r.length>0){var c=Ki.ensure();for(const M of r)(M.f&gi)===0&&c.schedule(M,di)}if($a=null,dl=null,this.merge_requests.size>0){const M=Array.from(this.merge_requests,o0).filter(E=>E!==this&&E.linked&&!E.is_fork).sort((E,S)=>E.id-S.id);if(this.merge_requests.clear(),M.length>0){this.#l(i),this.#l(t);for(var u=this,f=M.length;f--;){var h=M[f];h!==u&&(h.#y(u),u=h)}return u}}if(this.#p()){this.#l(i),this.#l(t);for(const M of this.#a)eu(M,s);return r.length>0?an:null}const d=this.#S();if(d)return this.#l(i),this.#l(t),d.#y(this),d;this.#w(!0),this.#b(this.#n);var g=Co,x=Ks;try{Co=!0;var m=mh(i);mh(t,m)}finally{Co=g,Ks=x}this.#r?.resolve();var v=an;if(this.#e.size===0&&(this.#t.length===0||v!==null)&&this.#d(),v!==null&&en!==null)for(const[M,E]of en.reverted_values)v.previous.get(M)?.wv!==E.wv&&en.reverted_values.delete(M);return v}#v(e){}#g(e,t,i,r){e.wv=r-1;for(var s=e.first;s!==null;){var a=s.f,o=(a&(Xn|vi))!==0,l=o&&s.wv<r,c=l||(a&(Cn|wl))!==0||this.#h(s);if(!c&&s.fn!==null){o?(a&vi)!==0&&(s.wv=r-1):(a&vs)!==0?t.push(s):Mf(s)&&oo(s);var u=s.first;if(u!==null){s=u;continue}}for(;s!==null;){var f=s.next;if(f!==null){s=f;break}s=s.parent}}}#S(){for(var e=this.prev;e!==null;e=e.prev)if(!e.is_fork&&this.#T(e))return e;return null}#T(e){for(const t of this.current.keys())if(e.current.has(t))return!0;return!1}#y(e){for(const i of e.merge_requests)this.merge_requests.add(i);e.merge_requests.clear();for(const[i,r]of e.current){if(!this.previous.has(i)){const s=e.previous.get(i);s&&this.previous.set(i,s)}this.current.set(i,r)}for(const[i,r]of e.async_deriveds){const s=this.async_deriveds.get(i);s&&s!==r&&r.promise.then(s.resolve,s.reject),this.async_deriveds.set(i,r)}for(const[i,r]of e.records??[])(i.f&Mi)===0&&(this.records?.get(i),(this.records??=new Map).set(i,r),e.records?.delete(i));if(e.async_deriveds.clear(),e.#e.size>0){for(const[i,r]of e.#e)this.#e.set(i,(this.#e.get(i)??0)+r);e.#e.clear()}if(e.#i.length>0){for(const i of e.#i)this.#i.push(i);e.#i.length=0}if(e.#s.size>0){for(const[i,r]of e.#s)this.#_(i,r);e.#s.clear()}const t=()=>e.discard();this.oncommit(t),this.ondiscard(t),e.merged=this,e.#d()}#_(e,t){(t===vn||this.#s.get(e)!==vn)&&this.#s.set(e,t)}#l(e){for(var t=0;t<e.length;t+=1){var i=e[t],r=i.f&(vn|di);r!==0&&(this.#_(i,i.dv===null?di:r),kn(i,gi))}}capture(e,t,i,r=!1,s=null){var a=this.previous.get(e),o=g0(this,e);a===void 0&&(a=o?.previous.get(e),a===void 0&&(e.v!==Fn||(e.f&(At|Or))===0)&&(a={v:e.v,wv:e.wv,e:(e.f&ni)!==0,assigned:(e.f&Si)!==0}),a!==void 0&&this.previous.set(e,a)),Er?up(e):a!==void 0&&(en?.reverted_values.set(e,a),en?.derived_cache.clear());var l={v:t,wv:i?e.wv:_f(),e:r,assigned:(e.f&At)!==0,async:(e.f&Or)!==0};this.current.set(e,l),Co&&(Ks??=new Set).add(e),kt?.set(e,l),i&&gf(),ls?.delete(e),!this.is_fork&&o!==null&&o.previous.set(e,l),!this.is_fork&&!i&&o===null&&_0(e,l),i||(jr=null,oc=0,this.mark(e,vn,s),jr=null)}deactivate(){an=Ro=kt=ls=qn=null}flush(){var e=Al(this.previous);try{if(this.#f(),ac.size>0)for(const t of ac)ac.delete(t),t.linked&&!t.#u&&t.#f()}finally{dh=0,Qc=null,$a=null,dl=null,en=e.parent,this.deactivate()}}discard(){this.#b(this.#o);for(const e of this.async_deriveds.values())e.reject(hh);this.#d(),this.#r?.resolve()}#A(){}commit_writes(){}increment(e){}decrement(e){}oncommit(e){(this.#n??=new Map).set(e,zr?.size?zr:null)}ondiscard(e){(this.#o??=new Map).set(e,zr?.size?zr:null)}#b(e){e===null||e.size===0||(yi(()=>{for(const[i,r]of e){if(r===null){i(this);continue}var t=Al();for(const[s,a]of r)t.reverted_values.has(s)&&t.reverted_values.set(s,a);try{i(this)}finally{en=t.parent}}}),e.clear())}settled(){return(this.#r??=Ev()).promise}static ensure(){if(an===null){const e=an=new Ki;Ro===null&&!Ka&&no(()=>{e.started||e.flush()})}return an}activate(){an=this,qn=this,lc!==this.id&&(lc=null);{kt=ls=null;return}}get_record(e){for(var t=this.records?.get(e),i=this.folded.length;t===void 0&&i--;)t=this.folded[i].records?.get(e);return t}mark(e,t,i=null){var r=e.reactions;if(r!==null){var s=ga(),a=r.length;if(oc+=a,oc>1e5&&jr===null&&(jr=new Set),jr!==null){if(jr.has(e))return;jr.add(e)}for(var o=0;o<a;o++){var l=r[o],c=l.f;if(!(!s&&l===Ut)){var u=(c&vn)===0;if((c&At)!==0){u&&kn(l,t);var f=l;ls?.delete(f),this.mark(f,di,i)}else if(u){var h=l;(c&Mi)!==0&&lr!==null&&(kn(h,t),lr.add(h)),i!==null?(kn(h,t),i.push(h)):this.schedule(h,t)}}}}}schedule(e,t){if(Qc=e,Ro===this||!this.started&&!this.is_fork&&e===Pt){this.#x(e,t);return}if(!this.started&&!this.is_fork&&this.prev===null&&this.next===null&&qn===null){this.#x(e,t);return}(e.f&na)===0&&(t=di),this.#_(e,t)}#x(e,t){(e.f&vn)===0&&kn(e,t),this.#t.push(e)}#w(e=!1){var t=this.records;if(t!==null){this.records=null;for(const[r,s]of t)if((r.f&(At|fn))===0){var i=(r.f&Or)!==0&&Mh(s)&&!Mh(r);if(e&&!i&&(Op(r,s),(r.f&Or)!==0))for(let a=Br;a!==null;a=a.next)a!==this&&!a.records?.has(r)&&a.async_deriveds.get(r)?.reject(hh);Z0(r)}}}#R(){}#d(){if(this.linked){var e=this.prev,t=this.next;e===null?Br=t:e.next=t,t===null?Ts=e:t.prev=e,this.linked=!1,this.#w()}}}let h0=null;function d0(n){return p0(n)}function p0(n){var e=Ka,t=qn!==an?qn:null;Ka=!0;try{for(var i;;){if(r0(),an===null)return i;an.flush()}}finally{Ka=e,qn=t}}function m0(){try{Kv()}catch(n){Kl(n,Qc)}}var Co=!1,Ks=null;let lr=null,zr=null;function v0(n){if((n.f&(vs|_r))!==vs)return!1;for(var e=n.b;e!==null;e=e.parent)if(e.is_pending)return e.defer_effect(n),!0;return!1}function mh(n,e=null){var t=n.length;if(t===0)return e;for(var i=0;i<t;){var r=n[i++];if((r.f&(fn|Cn))===0&&!an?.is_skipped(r)&&!v0(r)&&Mf(r)){lr=new Set;var s=so;if(oo(r),r.edges===null&&r.first===null&&r.nodes===null&&r.teardown===null&&r.ac===null&&mf(r),lr?.size>0){var a=en;e!==null&&Al(e);var o=zr;zr=new Map(e);try{for(const c of lr){if((c.f&(fn|Cn))!==0||an?.is_skipped(c))continue;const u=[c];let f=c.parent;for(;f!==null;)lr.has(f)&&(lr.delete(f),u.push(f)),f=f.parent;for(let h=u.length-1;h>=0;h--){const d=u[h];(d.f&(fn|Cn))!==0||an?.is_skipped(d)||oo(d)}}}finally{zr=o,lr?.clear(),en=a}}if(so!==s&&an!==null&&Ks!==null)for(const c of Ks){var l=an.current.get(c);l!==void 0&&l.wv>s&&(e??=new Map).set(c,l)}}Ks?.clear()}return lr=null,e}function g0(n,e){for(var t=n.next;t!==null&&(t.is_fork||!t.current.has(e));)t=t.next;return t}function _0(n,e){gf(),n.v=e.v,n.wv=e.wv,n.f=e.e?n.f|ni:n.f&~ni,(n.f&At)!==0&&(n.f|=Si,bo(n))}function eu(n,e){if(!(e!==0&&(n.f&Xn)!==0&&n.wv<e)){kn(n,gi);for(var t=n.first;t!==null;)eu(t,e),t=t.next}}function Cl(n,e){var t={f:0,v:n,reactions:null,equals:np,rv:0,wv:0};return t}function it(n,e){const t=Cl(n);return Pp(t),t}function x0(n,e=!1,t=!0){const i=Cl(n);return e||(i.equals=rp),va&&t&&Kt!==null&&Kt.l!==null&&(Kt.l.s??=[]).push(i),i}function pl(n){Pt!==null&&(!Ni||(Pt.f&wl)!==0)&&ga()&&(Pt.f&(At|Mi|Or|wl))!==0&&(qi===null||!qi.has(n))&&e0()}function Pe(n,e,t=!1){return pl(n),Nr(n,e,t)}function Nr(n,e,t=!1){let i=t?pi(e):e;return tu(n,i,dl)}function tu(n,e,t=null){var i=n.equals(e)&&(n.f&ni)===0,r=kt?.get(n);if(!i||r!==void 0&&(r.e||!n.equals.call(r,e))){var s=Ki.ensure();(n.f&(At|vn|Si))===(At|vn)&&Zl(n),s.capture(n,e,i,!1,t),ga()&&Ut!==null&&(Ut.f&gi)!==0&&(Ut.f&(Xn|vi))===0&&(hi===null?k0([n]):hi.push(n))}else Er&&up(n);return e}function vh(n){Nr(n,n.v+1)}function cc(n){return(kt?.get(n)??n).v}function gh(n){var e=Er&&n.wv<=$l?en?.reverted_values.get(n):void 0;return(e??kt?.get(n)??n).v}function pi(n){if(typeof n!="object"||n===null||fs in n||$d in n)return n;const e=af(n);if(e!==Sv&&e!==yv)return n;var t=new Map,i=Yd(n),r=it(0),s=hs,a=l=>{if(hs===s)return l();var c=Pt,u=hs;$i(null),xh(s);var f=l();return $i(c),xh(u),f};i&&t.set("length",it(n.length));var o=(l,c)=>a(()=>{var u=c?.writable?c.value:Fn,f=it(u);try{f.v=pi(u)}catch{}return f});return new Proxy(n,{defineProperty(l,c,u){(!("value"in u)||u.configurable===!1||u.enumerable===!1||u.writable===!1)&&Qv(),pl(r);var f=t.get(c);return f===void 0?a(()=>{var h=it(u.value);return t.set(c,h),h}):Nr(f,u.value,!0),!0},deleteProperty(l,c){pl(r);var u=t.get(c);return u===void 0&&c in l&&(u=o(c,Ur(l,c)),t.set(c,u)),u!==void 0&&(Nr(u,Fn),vh(r)),!0},get(l,c,u){if(c===fs)return n;var f=t.get(c),h=c in l;if(f===void 0&&(!h||Ur(l,c)?.writable)&&(f=a(()=>{var g=pi(h?l[c]:Fn),x=it(g);return x}),t.set(c,f)),f!==void 0){var d=p(f);return d===Fn?void 0:d}return Reflect.get(l,c,u)},getOwnPropertyDescriptor(l,c){this.has?.(l,c);var u=Reflect.getOwnPropertyDescriptor(l,c),f=t.get(c);if(f!==void 0){var h=p(f);if(h===Fn)return;if(u&&"value"in u)u.value=h;else return{enumerable:!0,configurable:!0,value:h,writable:!0}}return u},has(l,c){if(c===fs)return!0;var u=t.get(c),f=u===void 0&&Reflect.has(l,c);if(u!==void 0||(Ut!==null||Pt!==null)&&(!f||Ur(l,c)?.writable)){u===void 0&&(u=a(()=>{var d=f?pi(l[c]):Fn,g=it(d);return g}),t.set(c,u));var h=p(u);return h!==Fn}return f},set(l,c,u,f){pl(r);var h=t.get(c),d=c in l;if(i&&c==="length")for(var g=u;g<cc(h);g+=1){var x=t.get(g+"");x===void 0&&g in l&&(x=o(g+"",Ur(l,g)),t.set(g+"",x)),x!==void 0&&Nr(x,Fn)}var m=Ur(l,c);if(h===void 0)(!d||m?.writable)&&(h=o(c,m),Nr(h,pi(u)),t.set(c,h));else{d=cc(h)!==Fn;var v=a(()=>pi(u));Nr(h,v)}if(m?.set&&m.set.call(f,u),!d){if(i&&typeof c=="string"){var M=t.get("length"),E=Number(c);Number.isInteger(E)&&E>=cc(M)&&Nr(M,E+1)}vh(r)}return!0},ownKeys(l){p(r);var c=Reflect.ownKeys(l).filter(h=>{var d=t.get(h);return d===void 0||gh(d)!==Fn});for(var[u,f]of t)gh(f)!==Fn&&!(u in l)&&c.push(u);return c},setPrototypeOf(){jv()}})}var Vi,fp=sp,hp=sp;function M0(){if(Vi===void 0){Vi=window;var n=Element.prototype,e=Node.prototype,t=Text.prototype;fp=Ur(e,"firstChild").get,hp=Ur(e,"nextSibling").get,fh(n)&&(n[Zc]=void 0,n[Qd]=null,n[Jc]=void 0,n.__e=void 0),fh(t)&&(t[Kc]=void 0)}}function ra(){return document.createTextNode("")}function Wi(n){return fp.call(n)}function wo(n){return hp.call(n)}function ce(n,e){return Wi(n)}function Lt(n,e=!1){{var t=Wi(n);return w0(t)&&_p(t)===""?wo(t):t}}function nt(n,e=!1){return Wi(n)}function X(n,e=1,t=!1){let i=n;for(;e--;)i=wo(i);return i}function S0(n){n.textContent=""}function dp(){if(zr===null)return!1;var n=Ut.f;return(n&_r)!==0}function y0(n,e,t){return t?document.createElement(n,{is:t}):document.createElement(n)}function ro(){return document.createDocumentFragment()}function b0(n=""){return document.createComment(n)}function pp(n,e,t=""){if(e.startsWith("xlink:")){n.setAttributeNS("http://www.w3.org/1999/xlink",e,t);return}return n.setAttribute(e,t)}function w0(n){return n instanceof Comment}function mp(n){return n.nodeName}function ff(n){return n.lastChild}function vp(n){return n.parentNode}function xr(n,e){return n.appendChild(e)}function Jl(n,e){n.before(e)}function gp(n){n.remove()}function E0(n,e){return n.removeChild(e)}function T0(n,e){n.nodeValue=e}function _p(n){return n.nodeValue}function A0(n,e){return n.getAttribute(e)}function hf(n,e){n.removeAttribute(e)}function R0(n,e){n.innerHTML=e}function xp(n,e){return document.importNode(n,e)}function C0(n,e,t,i){n.addEventListener(e,t,i)}function P0(n,e,t,i){n.removeEventListener(e,t,i)}function L0(n,e){n.style.cssText=e}function I0(n,e,t){n.classList.toggle(e,t)}function N0(n){var e=Ut;if(e===null)return n;if((e.f&_r)===0&&(e.f&vs)===0)throw n;Kl(n,e)}function Kl(n,e){if(n===tp)throw n;if(!(e!==null&&(e.f&fn)!==0)){for(;e!==null;){if((e.f&Kd)!==0&&(e.f&(fn|to))===0){if((e.f&_r)===0)throw n;try{e.b.error(n);return}catch(t){n=t}}e=e.parent}throw n}}function Mp(n){Ut===null&&(Pt===null&&Jv(),Zv()),Er&&Yv()}function D0(n,e){var t=e.last;t===null?e.last=e.first=n:(t.next=n,n.prev=t,e.last=n)}function wr(n,e){var t=Ut;t!==null&&(t.f&Cn)!==0&&(n|=Cn);var i={ctx:Kt,deps:null,dv:null,edges:null,nodes:null,f:n|vn|Mn,first:null,fn:e,last:null,next:null,parent:t,b:t&&t.b,prev:null,teardown:null,wv:0,ac:null,r:lp},r=i;if((n&vs)!==0)$a!==null?$a.push(i):Ki.ensure().schedule(i,vn);else if(e!==null){try{oo(i)}catch(a){throw Fi(i),a}r.edges===null&&r.teardown===null&&r.nodes===null&&r.first===r.last&&(r.f&yo)===0&&(r=r.first,(n&Mi)!==0&&(n&Hr)!==0&&r!==null&&(r.f|=Hr))}if(r!==null&&(r.parent=t,t!==null&&D0(r,t),Pt!==null&&(Pt.f&At)!==0&&(n&vi)===0)){var s=Pt;(s.effects??=[]).push(r)}return i}function U0(){return Pt!==null&&!Ni}function F0(n){const e=wr(Yl,null);return kn(e,gi),e.teardown=n,e}function Yn(n){Mp();var e=Ut.f,t=!Pt&&(e&Xn)!==0&&Kt!==null&&!Kt.i;if(t){var i=Kt;(i.e??=[]).push(n)}else return Sp(n)}function Sp(n){return wr(vs,n)}function yp(n){return Mp(),wr(Yl,n)}function O0(n){Ki.ensure();const e=wr(vi|yo,n);return(t={})=>new Promise(i=>{t.outro?sa(e,()=>{Fi(e),i(void 0)}):(Fi(e),i(void 0))})}function df(n){return wr(vs,n)}function bp(n,e=0){return wr(Yl|e,n)}function Je(n,e=[],t=[],i=[]){a0(i,e,t,r=>{wr(Yl,()=>{n(...r.map(p))})})}function Eo(n,e=0){var t=wr(Mi|e,n);return t}function kr(n){return wr(Xn|yo,n)}function wp(n){var e=n.teardown;if(e!==null){n.teardown=null;const t=Er,i=$l,r=en,s=Pt;_h(!0),$i(null);try{e.call(null)}catch(a){Kl(a,n.parent)}finally{_h(t,i),$c(r),$i(s)}}}function pf(n,e=!1){var t=n.first;for(n.first=n.last=null;t!==null;){var i=t.next;(t.f&vi)!==0?Ep(t):Fi(t,e),t=i}}function z0(n){for(var e=n.first;e!==null;){var t=e.next;(e.f&vi)!==0?(mf(e),Ep(e)):(e.f&Xn)===0&&Fi(e),e=t}}function Ep(n){n.parent=n.prev=n.next=null,f0(n)}function Fi(n,e=!0){var t=!1;try{(e||(n.f&Av)!==0)&&n.nodes!==null&&n.nodes.end!==null&&(B0(n.nodes.start,n.nodes.end),t=!0),n.f|=to,pf(n,e&&!t),Sf(n);var i=n.nodes&&n.nodes.t;if(i!==null)for(const s of i)s.stop();wp(n)}finally{}n.f^=to,n.f|=fn;var r=n.parent;r!==null&&r.first!==null&&mf(n),n.next=n.prev=n.teardown=n.ctx=n.deps=n.dv=n.edges=n.fn=n.nodes=n.ac=n.b=n.r=null}function B0(n,e){for(;n!==null;){var t=n===e?null:wo(n);gp(n),n=t}}function mf(n){var e=n.parent,t=n.prev,i=n.next;t!==null&&(t.next=i),i!==null&&(i.prev=t),e!==null&&(e.first===n&&(e.first=i),e.last===n&&(e.last=t))}function sa(n,e,t=!0){var i=[];n.f|=of,Tp(n,i,!0);var r=()=>{t&&Fi(n),e&&e()},s=i.length;if(s>0){var a=en,o=()=>{if(!--s){var c=en;try{a&&(a.derived_cache.clear(),$c(a)),r()}finally{a&&$c(c)}}};for(var l of i)l.out(o)}else r()}function Tp(n,e,t){if((n.f&Cn)===0){n.f^=Cn;var i=n.nodes&&n.nodes.t;if(i!==null)for(const o of i)(o.is_global||t)&&e.push(o);for(var r=n.first;r!==null;){var s=r.next;if((r.f&vi)===0){var a=(r.f&Hr)!==0||(r.f&Xn)!==0&&(n.f&Mi)!==0;Tp(r,e,a?t:!1)}r=s}}}function Pl(n){n.f&=~of,Ap(n,!0)}function Ap(n,e){if((n.f&of)===0&&(n.f&Cn)!==0){n.f^=Cn;var t=ap;((n.f&gi)===0||t)&&Ki.ensure().schedule(n,di);for(var i=n.first;i!==null;){var r=i.next,s=(i.f&Hr)!==0||(i.f&Xn)!==0;Ap(i,s?e:!1),i=r}var a=n.nodes&&n.nodes.t;if(a!==null)for(const o of a)(o.is_global||e)&&o.in()}}function Rp(n,e){if(n.nodes)try{for(var t=n.nodes.start,i=n.nodes.end;t!==null;){var r=t===i?null:wo(t);xr(e,t),t=r}}finally{}}function vf(n){var e=Pt,t=Ut;$i(null),Vr(null);try{return n()}finally{$i(e),Vr(t)}}let Er=!1,$l=0;function _h(n,e=so){Er=n,$l=e}let Cp={v:void 0,wv:0,e:!1,assigned:!1},Pt=null,Ni=!1;function $i(n){Pt=n}let Ut=null;function Vr(n){Ut=n}let qi=null;function Pp(n){Pt!==null&&((Pt.f&na)!==0||(Pt.f&At)!==0)&&(qi??=new Set).add(n)}let tn=null,ti=0,$s=null,hi=null;function k0(n){hi=n}let so=1,cs=0,hs=cs;function xh(n){hs=n}let Yi=0,xi=null,ao=0;function gf(){Yi!==0&&(xi?.clear(),ao++)}function G0(){Yi=0,xi=null}function H0(n){if(xi!==null){var e=xi.get(n);if(e&&e.entry.wv===e.wv)return e.entry}}function V0(n,e,t){xi!==null&&t===ao&&xi.set(n,{entry:e,wv:e.wv})}function _f(n=!1){return n||gf(),++so}function Lp(n){return kt===null?(io(n),n.wv):(n.f&At)!==0?Tl(n).wv:(kt.get(n)??n).wv}function Ll(n,e){if(n!==null){Yi!==0&&kt!==null&&(Yi+=e.length,Yi>1e5&&(xi??=new Map));for(var t=0;t<e.length;t++)if(Lp(n[t])!==e[t])return!1}return!0}function xf(n,e,t=null){if(n!==null)for(var i=0;i<n.length;i++){var r=n[i];if((r.f&At)===0){if(Lp(r)>e)return!0;continue}var s=r;if(kt===null?io(r):s=Tl(r),s.wv>e){var a=s===r?(r.f&Si)!==0:!("dv"in s);if(a)return!0;if(t===null)t=new Set;else if(t.has(s))continue;if(xf(s.deps,e,t))return!0;t.add(s)}}return!1}function Ip(n){return(n.f&(Mi|Or))!==0&&qn?.get_record(n)||n}function Mf(n){var e=n.f;if((e&(vn|di))===0)return!1;if((e&Si)!==0){if(xf(n.deps,n.wv))return!0}else{if((e&vn)!==0)return!0;var t=Ip(n),i=t.deps,r=t.dv;if(r===null)return!0;if(kt===null){var s=Yi!==0,a=ao;if(s&&(Yi+=r.length,Yi>1e5&&(xi??=new Map,(e&Mn)===0&&xi.get(n)===null)))return!1;for(var o=0,l=r.length;o<l;o++){var c=i[o];if(io(c),c.wv!==r[o])return!0}s&&(e&(Mn|At))===At&&a===ao&&xi?.set(n,null)}else if(!Ll(i,r))return!0}return(e&Mn)!==0&&kn(n,gi),!1}function Np(n,e,t){var i=n.reactions;if(i!==null&&!(qi!==null&&qi.has(n)))for(var r=t===void 0?vn:di,s=0;s<i.length;s++){var a=i[s];if((a.f&At)!==0){var o=a;if(t??=new Set,t.has(o))continue;t.add(o),Np(o,e,t)}else e===a&&Ki.ensure().schedule(e,r)}}let qs=null;function Mh({deps:n,dv:e}){return e===null||e.some((t,i)=>n[i].wv!==t)}function W0(n){return(n&Or)===0&&(n&(Mi|_r))!==(Mi|_r)?!1:qn!==null&&qn===an}function Dp(n){var e=tn,t=ti,i=$s,r=hi,s=Pt,a=qi,o=Kt,l=Ni,c=hs,u=n.f;tn=null,ti=0,$s=null,hi=null,Pt=(u&(Xn|vi))===0?n:null,qi=null,El(n.ctx),Ni=!1,hs=++cs;var f=qs;qs=null;try{n.f|=na;var h=n.fn,d=h();if(n.f|=_r,Sh(n,u,d,!1),ga()&&hi!==null&&!Ni&&(tn!==null||ti>0)&&(n.f&(At|di|vn))===0)for(var g=0;g<hi.length;g++)Np(hi[g],n);if(s!==null&&s!==n){if(cs++,s.deps!==null)for(let m=0;m<t;m+=1)s.deps[m].rv=cs;if(e!==null)for(const m of e)m.rv=cs;hi!==null&&(r===null?r=hi:r.push(...hi))}return d}catch(m){var x=m;try{x=N0(m)}finally{Sh(n,u,x,x===m)}return x}finally{qs?.signal,n.f^=na,tn=e,ti=t,$s=i,hi=r,Pt=s,qi=a,El(o),Ni=l,hs=c,qs=f}}function Sh(n,e,t,i){var r=n.deps,s=ti+(tn===null?0:tn.length),a=n.dv;if((n.f&fn)===0){if((e&At)!==0&&Er){for(var o=0,l=0;l<s;l++){var c=l<ti?r[l]:tn[l-ti];o=Math.max(o,Hp(c))}Cp={v:t,wv:o,e:i,assigned:(e&Si)!==0};return}if((e&At)!==0&&kt===null&&Br!==null&&Br.next!==null&&Fp(n,e),tn===null&&kt===null&&a!==null&&s===r?.length&&n.edges===r&&(e&(Mi|Or))===0){for(var u=0;u<s;u++)a[u]=r[u].wv;a.length!==s&&(a.length=s),(e&At)!==0&&Up(n,t,i);return}X0(n,e,s,t,i)}}function Up(n,e,t){var i=n.f&~Si;(t||(i&ni)!==0||!n.equals(e))&&(n.v=e,n.wv=_f(!0),i=t?i|ni:i&~ni),n.f=i,bo(n)}function X0(n,e,t,i,r){var s=W0(e);if(kt!==null&&(e&At)!==0){var a=kt.get(n);a!==void 0&&a.wv!==n.wv&&(s=!0)}var o=n.deps,l=o;(tn!==null||ti!==o?.length)&&(l=ti===0?tn:o.slice(0,ti).concat(tn??[]));for(var c=!s&&kt===null&&n.dv!==null?n.dv:[],u=0;u<t;u++){var f=l[u];c[u]=q0(f),kt!==null&&(e&At)!==0&&(c[u]!==f.wv||(f.f&(At|gi))===At)&&(s=!0)}c.length!==t&&(c.length=t),!s&&kt!==null&&(e&At)!==0&&Fp(n,e);var h=s||zp(n),d=U0()&&(n.f&Mn)!==0,g=n.edges;if(s&&g!==null){if(tn!==null){n.edges=g=g.slice();for(f of tn)ma.call(g,f)||(g.push(f),d&&(f.reactions??=[]).push(n))}}else if(!h&&g===o){if(g!==null)for(u=ti;u<g.length;u++)Il(n,g[u]);if(d&&tn!==null)for(f of tn)(f.reactions??=[]).push(n);n.edges=l}else{var x=new Set(l);if(h)for(var m=Br;m!==null;m=m.next)for(f of m.records?.get(n)?.deps??[])x.add(f);var v=h?Array.from(x):l;for(f of g??[])x.delete(f)||Il(n,f);if(d)for(f of x)(f.reactions??=[]).push(n);n.edges=v}if(s){var M=qn;(M.records??=new Map).set(n,(e&At)!==0?{deps:l,dv:c,v:i,e:r,wv:Y0(n,M,i,r),ac:qs}:{deps:l,dv:c,ac:qs})}else n.deps=l,n.dv=c,(e&At)!==0&&(Up(n,i,r),qn?.records?.delete(n))}function Fp(n,e){var t=n.dv;if(!(t===null||t.length===0||(e&Si)!==0))for(var i,r=Br;r!==null;r=r.next)r!==qn&&!r.records?.has(n)&&(i??={deps:n.deps,dv:t.slice(),v:n.v,wv:n.wv,e:(e&ni)!==0},(r.records??=new Map).set(n,i))}function q0(n){if(kt===null)return n.wv;if((n.f&At)!==0){var e=ls,t=e.get(n);return t!==void 0?t.wv:$s?.get(n)??-1}return(kt.get(n)??n).wv}function Y0(n,e,t,i){if(!i){var r=e.get_record(n);if(r!==void 0&&!r.e&&n.equals.call(r,t))return r.wv;if((n.f&ni)===0&&n.equals(t))return n.wv}return _f(!0)}function Op(n,e){if(n.deps=e.deps,n.dv=(n.f&At)!==0?e.dv.slice():e.dv,(n.f&At)!==0){var t=n;t.v=e.v,t.wv=e.wv,t.f=(e.e?t.f|ni:t.f&~ni)&~Si,bo(t)}n.ac=e.ac??null,e.ac=null}function zp(n){for(var e=Br;e!==null;e=e.next)if(e.records?.has(n))return!0;return!1}function Z0(n){var e=n.edges,t=n.deps;if(!(e===t||zp(n))){for(var i of e)(t===null||!ma.call(t,i))&&Il(n,i);n.edges=t}}function Bp(n,e){var t=n.reactions??=[];ma.call(t,e)||t.push(e)}function Il(n,e){let t=e.reactions;if(t!==null){var i=Mv.call(t,n);if(i!==-1){var r=t.length-1;r===0?t=e.reactions=null:(t[i]=t[r],t.pop())}}if(t===null&&(e.f&At)!==0&&(tn===null||!ma.call(tn,e))){var s=e;(s.f&Mn)!==0&&(s.f^=Mn,ls?.delete(s)),s.v!==Fn&&bo(s),c0(s),Sf(s)}}function Sf(n){var e=n.edges;if(e!==null)for(var t=0;t<e.length;t++)Il(n,e[t])}function oo(n){var e=n.f;if((e&fn)===0){kn(n,gi);var t=Ut;Ut=n;try{if((e&(Mi|Tv))!==0?z0(n):pf(n),wp(n),(n.f&fn)!==0)return;var i=Dp(n);n.teardown=typeof i=="function"?i:null,(e&(Xn|vi))===0&&(n.wv=so);var r;qd&&n0&&(n.f&vn)!==0&&n.edges}finally{Ut=t}}}async function Qi(){await Promise.resolve(),d0()}function p(n){var e=n.f,t=(e&At)!==0,i=!1,r=null;if(Pt!==null&&!Ni){var s=Ut!==null&&(Ut.f&fn)!==0;if(!s&&(qi===null||!qi.has(n))){i=t&&(n.f&Mn)===0&&(Pt.f&Mn)!==0;var a=Pt.deps;if((Pt.f&na)!==0)n.rv<cs&&(n.rv=cs,tn===null&&a!==null&&a[ti]===n?ti++:tn===null?tn=[n]:tn.push(n));else{r=Pt;var o=Pt.edges;(o===null||!ma.call(o,n))&&(Pt.edges=o===null?[n]:[...o,n]),Bp(n,Pt)}}}if(Er){var l=Gp(n);if(l!==void 0){if(l.e)throw l.v;return l.v}}var c;if(t){var u=n,f=(u.f&_r)===0;if(i&&(u.f|=Mn),(e&Mn)===0&&!f&&Yi===0){Yi=1;try{kt===null?io(u):c=Tl(u)}finally{G0()}}else kt===null?io(u):c=Tl(u);if(c!==void 0&&(u.f&Mn)===0&&Pt!==null&&!Ni&&(Pt.f&na)!==0){var h=($s??=new Map).get(u);$s.set(u,h===void 0||h===c.wv?c.wv:-1)}i&&!f&&(cp(u),kp(u))}else kt!==null&&(c=kt.get(n));if(r!==null&&J0(r,n,c===void 0?n.wv:c.wv),c!==void 0&&c!==n){if(c.e)throw c.v;return c.v}if((n.f&ni)!==0)throw n.v;return n.v}function J0(n,e,t){var i=Ip(n),r=i.deps;i.dv!==null&&(r===null||!ma.call(r,e))&&(i.deps=r===null?[e]:[...r,e],i.dv.push(t))}function kp(n){if(n.f|=Mn,n.edges!==null)for(const e of n.edges)Bp(e,n),(e.f&At)!==0&&(e.f&Mn)===0&&(cp(e),kp(e))}function Gp(n){var e=n.wv>$l?void 0:en?.reverted_values.get(n);if((n.f&At)===0)return e;var t=n,i=(en??Al()).derived_cache,r=i.get(t);if(r!==void 0)return r;var s=e??kt?.get(t),a=s===void 0?(t.f&Si)!==0:s.assigned,o=s===void 0&&!a?t.dv:null,l=t.deps??[],c=a||o!==null,u=o?.length??l.length;s??={v:t.v,wv:t.wv,e:(t.f&ni)!==0,assigned:(t.f&Si)!==0};for(var f=0;c&&f<u;f++){var h=Hp(l[f]);c=o===null?h<=s.wv:h===o[f]}return c?r=s:(Zl(t),r=Cp,s.wv<r.wv&&!s.e&&!r.e&&t.equals.call(s,r.v)&&(r.wv=s.wv)),i.set(t,r),r}function Hp(n){return(Gp(n)??kt?.get(n)??n).wv}function yi(n){var e=Ni;try{return Ni=!0,n()}finally{Ni=e}}function Vp(n){if(!(typeof n!="object"||!n||n instanceof EventTarget)){if(fs in n)nu(n);else if(!Array.isArray(n))for(let e in n){const t=n[e];typeof t=="object"&&t&&fs in t&&nu(t)}}}function nu(n,e=new Set){if(typeof n=="object"&&n!==null&&!(n instanceof EventTarget)&&!e.has(n)){e.add(n),n instanceof Date&&n.getTime();for(let i in n)try{nu(n[i],e)}catch{}const t=af(n);if(t!==Object.prototype&&t!==Array.prototype&&t!==Map.prototype&&t!==Set.prototype&&t!==Date.prototype){const i=Jd(t);for(let r in i){const s=i[r].get;if(s)try{s.call(n)}catch{}}}}}const K0=["touchstart","touchmove"];function $0(n){return K0.includes(n)}const Va=Symbol("events"),ml=Symbol("propagation stopped at"),Wp=new Set,iu=new Set;function Q0(n,e,t,i={}){function r(...s){var a=s[0];if(i.capture||ru.call(e,a),i.capture||a[ml]!==e)return vf(()=>t?.call(this,a))}return C0(e,n,r,i),r}function Hn(n,e,t,i,r){var s={capture:i,passive:r},a=Q0(n,e,t,s);(e===document.body||e===window||e===document||e instanceof HTMLMediaElement)&&F0(()=>{P0(e,n,a,s)})}function gn(n,e,t){(e[Va]??={})[n]=t}function ii(n){for(var e=0;e<n.length;e++)Wp.add(n[e]);for(var t of iu)t(n)}const Po=new Map;function j0(n){var e=new Set,t=i=>{for(var r=0;r<i.length;r++){var s=i[r];if(!e.has(s)){e.add(s);var a=$0(s);for(const c of[n,document]){var o=Po.get(c);o===void 0&&(o=new Map,Po.set(c,o));var l=o.get(s);l===void 0?(c.addEventListener(s,ru,{passive:a}),o.set(s,1)):o.set(s,l+1)}}}};return t(ql(Wp)),iu.add(t),()=>{for(var i of e)for(const a of[n,document]){var r=Po.get(a),s=r.get(i);--s==0?(a.removeEventListener(i,ru),r.delete(i),r.size===0&&Po.delete(a)):r.set(i,s)}iu.delete(t)}}let uc=null,fc=!1;function ru(n){var e=this,t=n.cancelBubble;if(!(t&&n[ml]===e)){t||delete n[ml];var i=e.ownerDocument,r=n.type,s=n.composedPath?.()||[],a=s[0]||n.target;uc=n,fc||(fc=!0,setTimeout(()=>{fc=!1,uc=null}));var o=0,l=uc===n&&n[Va];if(l){var c=s.indexOf(l);if(c!==-1&&(e===document||e===window)){n[Va]=e;return}var u=s.indexOf(e);if(u===-1)return;c<=u&&(o=c)}if(a=s[o]||n.target,a!==e){Zd(n,"currentTarget",{configurable:!0,get(){return a||i}});var f=Pt,h=Ut;$i(null),Vr(null);try{for(var d,g=[];a!==null&&a!==e;){try{var x=a[Va]?.[r];x!=null&&(!a.disabled||n.target===a)&&x.call(a,n)}catch(m){d?g.push(m):d=m}if(n.cancelBubble){t||(n[ml]=e);break}o++,a=o<s.length?s[o]:null}if(d){for(let m of g)queueMicrotask(()=>{throw m});throw d}}finally{a=null,n[Va]=e,delete n.currentTarget,$i(f),Vr(h)}}}}const eg=globalThis?.window?.trustedTypes&&globalThis.window.trustedTypes.createPolicy("svelte-trusted-html",{createHTML:n=>n});function tg(n){return eg?.createHTML(n)??n}function Xp(n){var e=y0("template");return R0(e,tg(n.replaceAll("<!>","<!---->"))),e.content}function lo(n,e){var t=Ut;t.nodes===null&&(t.nodes={start:n,end:e,a:null,t:null})}function De(n,e){var t=(e&ep)!==0,i,r=!n.startsWith("<!>");return()=>{i===void 0&&(i=Xp(r?n:"<!>"+n),t||(i=Wi(i)));var s=xp(i,!0);if(t){var a=Wi(s),o=ff(s);lo(a,o)}else lo(s,s);return s}}function ng(n,e,t="svg"){var i=!n.startsWith("<!>"),r=(e&ep)!==0,s=`<${t}>${i?n:"<!>"+n}</${t}>`,a;return()=>{if(!a){var o=Xp(s),l=Wi(o);if(r)for(a=ro();Wi(l);)xr(a,Wi(l));else a=Wi(l)}var c=xp(a,!0);if(r){var u=Wi(c),f=ff(c);lo(u,f)}else lo(c,c);return c}}function ft(n,e){return ng(n,e,"svg")}function jt(){var n=ro(),e=b0(""),t=ra();return xr(n,e),xr(n,t),lo(e,t),n}function oe(n,e){n!==null&&Jl(n,e)}var ig=Hr|yo;class rg{parent;is_pending=!1;transform_error;#n;#o=null;#e;#i;#r;#s=null;#t=null;#a=null;#c=null;local_pending_count=0;#E=!1;#u=[];effect_pending=null;effect_pending_subscriber=null;constructor(e,t,i,r){this.#n=e,this.#e=t,this.#i=s=>{var a=Ut;a.b=this,a.f|=Kd,i(s)},this.parent=Ut.b,this.transform_error=r??this.parent?.transform_error??(s=>s),this.#r=Eo(()=>{this.#v()},ig)}#p(){try{this.#s=kr(()=>this.#i(this.#n))}catch(e){this.error(e)}}#h(e){const t=this.#e.failed,{reset:i,invoke_onerror:r}=this.#m(e);no(r),t&&(this.#a=kr(()=>{t(this.#n,()=>e,()=>i)}))}#m(e){var t=!1,i=!1;const r=()=>{if(!this.#f()){if(t){Wv();return}t=!0,i&&t0(),this.#a!==null&&sa(this.#a,()=>{this.#a=null}),this.#g(()=>{this.#v()})}};return{reset:r,invoke_onerror:()=>{if(!this.#f())try{i=!0,this.#e.onerror?.(e,r),i=!1}catch(a){Kl(a,this.#r&&this.#r.parent)}}}}#f(){return(this.#r.f&(fn|to))!==0}#M(){this.#e.pending}#v(){try{this.local_pending_count=0,this.#s=kr(()=>{this.#i(this.#n)});const i=ap?this.#e.pending:void 0;var e=Ki.ensure(),t;i&&this.is_ready(e)}catch(i){this.error(i)}}defer_effect(e){this.#u.push(e)}#g(e){var t=Ut,i=Pt,r=Kt;Vr(this.#r),$i(this.#r),El(this.#r.ctx);try{return Ki.ensure(),e()}finally{Vr(t),$i(i),El(r)}}is_ready(e){return e.is_boundary_ready(this.#s)}reveal(){if(this.is_pending=!1,this.#t&&sa(this.#t,()=>{this.#t=null}),this.#c)try{Jl(this.#n,this.#c),this.#c=null}finally{}}queue_effects(e){for(const t of this.#u)kn(t,vn),e.push(t);this.#u.length=0}update_effect_pending(e){}error(e){throw e}#S(e){}}let su=!0;function tt(n,e){var t=e==null?"":typeof e=="object"?`${e}`:e;t!==(n[Kc]??=_p(n))&&(n[Kc]=t,T0(n,`${t}`))}function sg(n,e){return ag(n,e)}function ag(n,e){return og(n,e)}function og(n,{target:e,anchor:t,props:i={},events:r,context:s,intro:a=!0,transformError:o,renderer:l}){var c=void 0,u=O0(()=>{var f=t??xr(e,ra());new rg(f,{pending:()=>{}},d=>{It({});var g=Kt;s&&(g.c=s),r&&(i.$$events=r),su=a,c=n(d,i)||cf(),su=!0,Nt()},o);var h=l?null:j0(e);return()=>{if(h?.(),f!==t){var d=vp(f);d&&E0(d,f)}}});return lg.set(c,u),c}let lg=new WeakMap;class yf{anchor;#n=new Map;#o=new Map;#e=new Map;#i=new Set;#r=!0;#s=null;constructor(e,t=!0){this.anchor=e,this.#r=t,this.#s=lp}#t=e=>{if(this.#n.has(e))try{var t=this.#n.get(e),i=this.#o.get(t);if(i)Pl(i),this.#i.delete(t);else{var r=this.#e.get(t);r&&(Pl(r.effect),this.#o.set(t,r.effect),this.#e.delete(t),gp(ff(r.fragment)),Jl(this.anchor,r.fragment),i=r.effect,i.f&=~zn)}this.#a(e);for(const[s,a]of this.#o){if(s===t||this.#i.has(s))continue;const o=()=>{if(Array.from(this.#n.values()).includes(s)){var c=ro();Rp(a,c),xr(c,ra()),this.#e.set(s,{effect:a,fragment:c})}else Fi(a);this.#i.delete(s),this.#o.delete(s)};this.#r||!i?(this.#i.add(s),sa(a,o,!1)):o()}}finally{}};#a=e=>{for(const i of this.#n.keys())(i===e||!i.linked)&&this.#n.delete(i);const t=Array.from(this.#n.values());for(const[i,r]of this.#e)t.includes(i)||(Fi(r.effect),this.#e.delete(i))};ensure(e,t){var i=an,r=dp();if(t&&!this.#o.has(e)&&!this.#e.has(e))if(r){var s=ro(),a=ra();xr(s,a);var o=kr(()=>t(a));o.f|=zn,i.unskip_new_effect(o),this.#e.set(e,{effect:o,fragment:s})}else this.#o.set(e,kr(()=>t(this.anchor)));if(this.#n.set(i,e),r){for(const[c,u]of this.#o)c===e?i.unskip_effect(u):i.skip_effect(u);for(const[c,u]of this.#e)c===e?i.unskip_effect(u.effect):i.skip_effect(u.effect);i.oncommit(this.#t),i.ondiscard(this.#a)}else if(this.#t(i),i!==null&&i.has_skipped_branches){var l=this.#o.get(e);l!==void 0&&i.unskip_effect(l)}}}function at(n,e,t=!1){var i=new yf(n),r=t?Hr:0;function s(a,o){i.ensure(a,o)}Eo(()=>{var a=!1;e((o,l=0)=>{a=!0,s(l,o)}),a||s(-1,null)},r)}const cg=Symbol("NaN");function bf(n,e,t){var i=new yf(n),r=!ga();Eo(()=>{var s=e();s!==s&&(s=cg),r&&s!==null&&typeof s=="object"&&(s={}),i.ensure(s,t)})}const yh=[...` 	
\r\f \v\uFEFF`];function ug(n,e,t){var i=n==null?"":""+n;if(e&&(i=i?i+" "+e:e),t){for(var r of Object.keys(t))if(t[r])i=i?i+" "+r:r;else if(i.length)for(var s=r.length,a=0;(a=i.indexOf(r,a))>=0;){var o=a+s;(a===0||yh.includes(i[a-1]))&&(o===i.length||yh.includes(i[o]))?i=(a===0?"":i.substring(0,a))+i.substring(o+1):a=o}}return i===""?null:i}function fg(n,e){return n==null?null:String(n)}function hn(n,e){return e}function hg(n,e,t){for(var i=[],r=e.length,s,a=0;a<r;a++){let u=e[a];sa(u,()=>{if(s){if(s.pending.delete(u),s.done.add(u),s.pending.size===0){var f=n.outrogroups;au(n,ql(s.done)),f.delete(s),f.size===0&&(n.outrogroups=null)}}else i.push(u)},!1)}if(i.length===r){var o=t!==null&&n.pending.size===0;if(o){var l=t,c=vp(l);S0(c),xr(c,l),n.items.clear()}au(n,e,!o)}else{s={pending:new Set(e),done:new Set(i)};for(const u of i)s.pending.delete(u);(n.outrogroups??=new Set).add(s)}}function qp(n){var e=new Set;for(const t of n.pending.values())for(const i of t)e.add(n.items.get(i).e);return e}function au(n,e,t=!0){for(var i=n.pending.size>0?qp(n):void 0,r=0;r<e.length;r++){var s=e[r];if(i?.has(s)){s.f|=zn;const a=ro();Rp(s,a),s!==n.effect.last&&(Ii(n,s.prev,s.next),Ii(n,n.effect.last,s),Ii(n,s,null))}else Fi(e[r],t)}}function dg(n,e){if(n.outrogroups!==null){for(const t of n.outrogroups)if(t.pending.has(e)||t.done.has(e))return!0}return!1}var bh=new WeakMap,wh={};function Eh(){var n=bh.get(wh);if(n)return n;var e=ra();return bh.set(wh,e),e}function gt(n,e,t,i,r,s=null){var a=n,o=new Map,l=(e&jd)!==0;if(l){var c=n;a=xr(c,ra())}var u=null,f=uf(()=>{var E=t();return Yd(E)?E:E==null?[]:ql(E)}),h=new Map,d=!0;function g(E){if((M.effect.f&fn)===0){try{M.pending.delete(E);var S=p(f);M.fallback=u,pg(M,S,a,e,i),u!==null&&(S.length===0?(u.f&zn)===0?Pl(u):(u.f^=zn,Wa(u,null,a)):sa(u,()=>{u=null}))}finally{}m()}}function x(E){M.pending.delete(E),(M.effect.f&fn)===0&&m()}function m(){for(var E,S=M.effect.last;S!==null;){var R=S.prev;if((S.f&Xn)!==0&&S!==u){if((S.f&zn)===0)break;E??=qp(M),!E.has(S)&&!dg(M,S)&&Fi(S)}S=R}}var v=Eo(()=>{for(var E=p(f),S=E.length,R=new Set,w=an,_=dp(),b=0;b<S;b+=1){var U=E[b],C=i(U,b),I=d?null:o.get(C);I?(I.v&&tu(I.v,U),I.i&&tu(I.i,b),_&&w.unskip_effect(I.e)):(I=mg(o,d?a:Eh(),U,C,b,r,e,t),d||(I.e.f|=zn,_&&w.unskip_new_effect(I.e)),o.set(C,I)),R.add(C)}if(S===0&&s&&!u&&(d?u=kr(()=>s(a)):(u=kr(()=>s(Eh())),u.f|=zn,_&&w.unskip_new_effect(u))),_&&u!==null&&(S===0?w.unskip_effect(u):w.skip_effect(u)),S>R.size&&qv(),!d){if(h.set(w,R),_){for(const[D,G]of o)R.has(D)||w.skip_effect(G.e);w.oncommit(g),w.ondiscard(x)}else if(g(w),w!==null&&w.has_skipped_branches){for(const D of R){var z=o.get(D);z!==void 0&&w.unskip_effect(z.e)}S===0&&u!==null&&w.unskip_effect(u)}}p(f)}),M={effect:v,flags:e,items:o,pending:h,outrogroups:null,fallback:u};d=!1}function Ra(n){for(;n!==null&&(n.f&Xn)===0;)n=n.next;return n}function pg(n,e,t,i,r){var s=(i&Iv)!==0,a=e.length,o=n.items,l=Ra(n.effect.first),c,u=null,f,h=[],d=[],g,x,m,v;if(s)for(v=0;v<a;v+=1)g=e[v],x=r(g,v),m=o.get(x).e,(m.f&zn)===0&&(m.nodes?.a?.measure(),(f??=new Set).add(m));for(v=0;v<a;v+=1){if(g=e[v],x=r(g,v),m=o.get(x).e,n.outrogroups!==null)for(const I of n.outrogroups)I.pending.delete(m),I.done.delete(m);if((m.f&Cn)!==0&&(Pl(m),s&&(m.nodes?.a?.unfix(),(f??=new Set).delete(m))),(m.f&zn)!==0)if(m.f^=zn,m===l)Wa(m,null,t);else{var M=u?u.next:l;m===n.effect.last&&(n.effect.last=m.prev),m.prev&&(m.prev.next=m.next),m.next&&(m.next.prev=m.prev),Ii(n,u,m),Ii(n,m,M),Wa(m,M,t),u=m,h=[],d=[],l=Ra(u.next);continue}if(m!==l){if(c!==void 0&&c.has(m)){if(h.length<d.length){var E=d[0],S;u=E.prev;var R=h[0],w=h[h.length-1];for(S=0;S<h.length;S+=1)Wa(h[S],E,t);for(S=0;S<d.length;S+=1)c.delete(d[S]);Ii(n,R.prev,w.next),Ii(n,u,R),Ii(n,w,E),l=E,u=w,v-=1,h=[],d=[]}else c.delete(m),Wa(m,l,t),Ii(n,m.prev,m.next),Ii(n,m,u===null?n.effect.first:u.next),Ii(n,u,m),u=m;continue}for(h=[],d=[];l!==null&&l!==m;)(c??=new Set).add(l),d.push(l),l=Ra(l.next);if(l===null)continue}(m.f&zn)===0&&h.push(m),u=m,l=Ra(m.next)}if(n.outrogroups!==null){for(const I of n.outrogroups)I.pending.size===0&&(au(n,ql(I.done)),n.outrogroups?.delete(I));n.outrogroups.size===0&&(n.outrogroups=null)}if(l!==null||c!==void 0){var _=[];if(c!==void 0)for(m of c)(m.f&Cn)===0&&_.push(m);for(;l!==null;)(l.f&Cn)===0&&l!==n.fallback&&_.push(l),l=Ra(l.next);var b=_.length;if(b>0){var U=(i&jd)!==0&&a===0?t:null;if(s){for(v=0;v<b;v+=1){var C=_[v].nodes?.a;C?.measure(),C?.capture_size()}for(v=0;v<b;v+=1)_[v].nodes?.a?.set_position();for(v=0;v<b;v+=1)_[v].nodes?.a?.set_transform()}hg(n,_,U)}}s&&no(()=>{if(f!==void 0)for(m of f)m.nodes?.a?.apply()})}function mg(n,e,t,i,r,s,a,o){var l=(a&Pv)!==0?(a&Nv)===0?x0(t,!1,!1):Cl(t):null,c=(a&Lv)!==0?Cl(r):null;return{v:l,i:c,e:kr(()=>(s(e,l??t,c??r,o),()=>{n.delete(i)}))}}function Wa(n,e,t){if(n.nodes)for(var i=n.nodes.start,r=n.nodes.end,s=e&&(e.f&zn)===0?e.nodes.start:t;i!==null;){var a=wo(i);if(Jl(s,i),i===r)return;i=a}}function Ii(n,e,t){e===null?n.effect.first=t:e.next=t,t===null?n.effect.last=e:t.prev=e}function vg(n,e,t){var i=new yf(n);Eo(()=>{var r=e()??null;i.ensure(r,r&&(s=>t(s,r)))},Hr)}const gg=()=>performance.now(),cr={tick:n=>requestAnimationFrame(n),now:()=>gg(),tasks:new Set};function Yp(){const n=cr.now();cr.tasks.forEach(e=>{e.c(n)||(cr.tasks.delete(e),e.f())}),cr.tasks.size!==0&&cr.tick(Yp)}function _g(n){let e;return cr.tasks.size===0&&cr.tick(Yp),{promise:new Promise(t=>{cr.tasks.add(e={c:n,f:t})}),abort(){cr.tasks.delete(e)}}}function Lo(n,e){vf(()=>{n.dispatchEvent(new CustomEvent(e))})}function xg(n){if(n==="float")return"cssFloat";if(n==="offset")return"cssOffset";if(n.startsWith("--"))return n;const e=n.split("-");return e.length===1?e[0]:e[0]+e.slice(1).map(t=>t[0].toUpperCase()+t.slice(1)).join("")}function hc(n){const e={},t=n.split(";");for(const i of t){const[r,s]=i.split(":");if(!r||s===void 0)break;const a=xg(r.trim());e[a]=s.trim()}return e}const Mg=n=>n;function gs(n,e,t,i){var r=(n&Bv)!==0,s=(n&kv)!==0,a=r&&s,o=(n&Gv)!==0,l=a?"both":r?"in":"out",c,u=e.inert,f=e.style.overflow,h,d;function g(){return vf(()=>c??=t()(e,i?.()??{},{direction:l}))}var x={is_global:o,in(){if(e.inert=u,!r){d?.abort(),d?.reset?.();return}s||h?.abort(),h=ou(e,g(),d,1,()=>{Lo(e,"introstart")},()=>{Lo(e,"introend"),h?.abort(),h=c=void 0,e.style.overflow=f})},out(E){if(!s){E?.(),c=void 0;return}e.inert=!0,d=ou(e,g(),h,0,()=>{Lo(e,"outrostart")},()=>{Lo(e,"outroend"),E?.()})},stop:()=>{h?.abort(),d?.abort()}},m=Ut;if((m.nodes.t??=[]).push(x),r&&su){var v=o;if(!v){for(var M=m.parent;M&&(M.f&Hr)!==0;)for(;(M=M.parent)&&(M.f&Mi)===0;);v=!M||(M.f&_r)!==0}v&&df(()=>{yi(()=>x.in())})}}function ou(n,e,t,i,r,s){var a=i===1,o=!1;if(bv(e)){var l;return no(()=>{if(!o){var M=e({direction:a?"in":"out"});l=ou(n,M,t,i,r,s)}}),{abort:()=>{o=!0,l?.abort()},deactivate:()=>l?.deactivate(),reset:()=>l?.reset(),t:()=>l?.t()??1-i}}t?.deactivate();const{delay:c=0,duration:u=0,css:f,tick:h,easing:d=Mg}=e??{};var g,x=()=>1-i;function m(){x=()=>i,h?.(i,1-i),s()}function v(){r();var M=t?.t()??1-i;t?.abort();var E=i-M,S=u*Math.abs(E);if(!S){if(f&&!a){var R=hc(f(i,1-i));g=n.animate([R],{duration:0,fill:"forwards"})}m();return}var w=[],_=!1;if(f)for(var b=Math.ceil(S/16.666666666666668),U=0;U<=b;U+=1){var C=M+E*d(U/b),I=hc(f(C,1-C));w.push(I),_||=I.overflow==="hidden"}_&&(n.style.overflow="hidden"),x=()=>{var z=g.currentTime;return M+E*d(z/S)},h&&_g(()=>{if(g.playState!=="running")return!1;var z=x();return h(z,1-z),!0}),g=n.animate(w,{duration:S,fill:"forwards"}),g.onfinish=m}return!u&&!c?v():no(()=>{if(!o){var M=[];if(a&&t===void 0&&(h&&h(0,1),f)){var E=hc(f(0,1));M.push(E,E)}g=n.animate(M,{duration:c,fill:"forwards"}),g.onfinish=()=>{g.cancel(),v()}}}),{abort:()=>{o=!0,g&&(g.cancel(),g.effect=null,g.onfinish=ms)},deactivate:()=>{s=ms},reset:()=>{i===0&&h?.(1,0)},t:()=>x()}}function on(n,e,t){df(()=>{var i=yi(()=>e(n,t?.())||{});if(t&&i?.update){var r=!1,s={};bp(()=>{var a=t();Vp(a),r&&ip(s,a)&&(s=a,i.update(a))}),r=!0}if(i?.destroy)return()=>i.destroy()})}function ot(n,e,t,i,r,s){var a=n[Zc];if(a!==t||a===void 0||lf){var o=ug(t,i,s);o==null?hf(n,"class"):e?n.className=o:pp(n,"class",o),n[Zc]=t}else if(s&&r!==s)for(var l in s){var c=!!s[l];(r==null||c!==!!r[l])&&I0(n,l,c)}return s}function Et(n,e,t,i){var r=n[Jc];if(r!==e||lf){var s=fg(e);s==null?hf(n,"style"):L0(n,s),n[Jc]=e}return i}const Sg=Symbol("is custom element"),yg=Symbol("is html");function Yt(n,e,t,i){var r=bg(n),s=r[e];s!==(r[e]=t)&&(t==null?hf(n,e):typeof t!="string"&&wg(n).has(e)?n[e]=t:pp(n,e,t))}function bg(n){return n[Qd]??={[Sg]:mp(n).includes("-"),[yg]:n.namespaceURI===Hv}}var Th=new Map;function wg(n){var e=A0(n,"is"),t=e||mp(n),i=Th.get(t);if(i)return i;i=new Set,(!customElements||!(e||t.includes("-"))||customElements.get(e||t.toLowerCase()))&&Th.set(t,i);for(var r,s=n,a=Element.prototype;a!==s;){r=Jd(s);for(var o in r)r[o].set&&o!=="innerHTML"&&o!=="textContent"&&o!=="innerText"&&i.add(o);s=af(s)}return i}function dc(n,e){return n===e||n?.[fs]===e}function Xt(n=cf(),e,t,i){var r=Kt.r,s=Ut;return df(()=>{var a,o;return bp(()=>{a=o,o=i?.()||[],yi(()=>{dc(t(...o),n)||(e(n,...o),a&&dc(t(...a),n)&&e(null,...a))})}),()=>{let l=s;for(;l!==r&&l.parent!==null&&l.parent.f&to;)l=l.parent;const c=()=>{o&&dc(t(...o),n)&&e(null,...o)},u=l.teardown;l.teardown=()=>{c(),u?.()}}}),n}function Eg(n=!1){const e=Kt,t=e.l.u;if(!t)return;let i=()=>Vp(e.s);if(n){let r=0,s={};const a=ia(()=>{let o=!1;const l=e.s;for(const c in l)l[c]!==s[c]&&(s[c]=l[c],o=!0);return o&&r++,r});i=()=>p(a)}t.b.length&&yp(()=>{Ah(e,i),Yc(t.b)}),Yn(()=>{const r=yi(()=>t.m.map(wv));return()=>{for(const s of r)typeof s=="function"&&s()}}),t.a.length&&Yn(()=>{Ah(e,i),Yc(t.a)})}function Ah(n,e){if(n.l.s)for(const t of n.l.s)p(t);e()}let Io=!1;function Tg(n){var e=Io;try{return Io=!1,[n(),Io]}finally{Io=e}}function Mt(n,e,t,i){var r=!va||(t&Uv)!==0,s=(t&Ov)!==0,a=(t&zv)!==0,o=i,l=!0,c=void 0,u=()=>a&&r?(c??=ia(i),p(c)):(l&&(l=!1,o=a?yi(i):i),o);let f;if(s){var h=fs in n||Cv in n;f=Ur(n,e)?.set??(h&&e in n?E=>n[e]=E:void 0)}var d,g=!1;s?[d,g]=Tg(()=>n[e]):d=n[e],d===void 0&&i!==void 0&&(d=u(),f&&(r&&$v(),f(d)));var x;if(r?x=()=>{var E=n[e];return E===void 0?u():(l=!0,E)}:x=()=>{var E=n[e];return E!==void 0&&(o=void 0),E===void 0?o:E},r&&(t&Fv)===0)return x;if(f){var m=n.$$legacy;return(function(E,S){return arguments.length>0?((!r||!S||m||g)&&f(S?x():E),E):x()})}var v=((t&Dv)!==0?ia:uf)(x);s&&p(v);var M=Ut;return(function(E,S){if(arguments.length>0){const R=S?p(v):r&&s?pi(E):E;return Pe(v,R),o!==void 0&&(o=R),E}return(M.f&fn)!==0?v.v:p(v)})}function _a(n){Kt===null&&Xv(),va&&Kt.l!==null?Ag(Kt).m.push(n):Yn(()=>{const e=yi(n);if(typeof e=="function")return e})}function Ag(n){var e=n.l;return e.u??={a:[],b:[],m:[]}}M0();const Rg="5";typeof window<"u"&&((globalThis.__svelte??={}).v??=new Set).add(Rg);var Cg=ft('<rect x="4" y="4" width="6.5" height="6.5" rx="1.6"></rect><rect x="13.5" y="4" width="6.5" height="6.5" rx="1.6"></rect><rect x="4" y="13.5" width="6.5" height="6.5" rx="1.6"></rect><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1.6"></rect>',1),Pg=ft('<circle cx="11" cy="11" r="7"></circle><path d="m20 20-3.5-3.5"></path>',1),Lg=ft('<path d="M6 6l12 12M18 6 6 18"></path>'),Ig=ft('<rect x="2.5" y="6.5" width="19" height="11" rx="2"></rect><circle cx="12" cy="12" r="2.5"></circle><path d="M6 9.5v5M18 9.5v5"></path>',1),Ng=ft('<path d="M3.5 9.5 12 4.5l8.5 5M5 10v7M9.5 10v7M14.5 10v7M19 10v7M3.5 19.5h17"></path>'),Dg=ft('<rect x="2.5" y="6.5" width="19" height="11" rx="2"></rect><path d="M8 15c1.8-.9 2.4-3.6 4.6-4 1.5-.3 2.4.5 2.8 1.4"></path><path d="M6.5 9.5h.01M17.5 14.5h.01"></path>',1),Ug=ft('<path d="M5 12h14M13.5 6.5 19 12l-5.5 5.5"></path>'),Fg=ft('<path d="m5 12.5 4.5 4.5L19 7.5"></path>'),Og=ft('<rect x="5" y="10.5" width="14" height="10" rx="2"></rect><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5"></path>',1),zg=ft('<circle cx="12" cy="12" r="8.5"></circle><path d="M12 7.5V12l3 2"></path>',1),Bg=ft('<path d="m12 3.5 8.5 4.5-8.5 4.5L3.5 8z"></path><path d="m3.5 12 8.5 4.5 8.5-4.5M3.5 16l8.5 4.5 8.5-4.5"></path>',1),kg=ft('<path d="m6 9 6 6 6-6"></path>'),Gg=ft('<path d="M12 5v14M5 12h14"></path>'),Hg=ft('<path d="M5 12h14"></path>'),Vg=ft('<circle cx="12" cy="12" r="8.5"></circle><path d="M12 11v5M12 8h.01"></path>',1),Wg=ft('<path d="M14.5 6.5a4 4 0 0 0-5.3 5L3.5 17.2a1.8 1.8 0 0 0 2.5 2.5l5.8-5.7a4 4 0 0 0 5-5.3l-2.4 2.4-2.2-.5-.5-2.2z"></path>'),Xg=ft('<path d="M13.5 9.5 5 18a1.8 1.8 0 0 0 2.5 2.5L16 12"></path><path d="M9.5 5.5c2.5-2 6-2 8.5.5l2.5 2.5-4 4-2.5-2.5-1.5.2-1.3-1.3.2-1.4z"></path>',1),qg=ft('<path d="M12 19.5S4 15 4 9.3A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 8 2.3c0 5.7-8 10.2-8 10.2z"></path>'),Yg=ft('<rect x="4" y="4" width="16" height="16" rx="3"></rect><path d="M12 8.5v7M8.5 12h7"></path>',1),Zg=ft('<path d="M3.5 7.5h16l1 3h-8.3l-.9 2.4a2 2 0 0 1-1.9 1.3H8.3L7.2 18.5H4l1.4-6L3.5 10.3z"></path><path d="M10.2 10.5v1.6"></path>',1),Jg=ft('<path d="M7 3.5v6.5a2 2 0 0 0 4 0V3.5M9 12v8.5M9 3.5v5"></path><path d="M16.5 20.5v-7M16.5 13.5c-1.5 0-2-1.8-2-4.5s.8-5.5 2-5.5 2 2.8 2 5.5-.5 4.5-2 4.5z"></path>',1),Kg=ft('<path d="M9.5 3.5h5M10.5 3.5v6L5.2 18a1.7 1.7 0 0 0 1.5 2.5h10.6a1.7 1.7 0 0 0 1.5-2.5l-5.3-8.5v-6"></path><path d="M7.8 14.5h8.4"></path>',1),$g=ft('<path d="m8.5 4-5 3 2 4 2-1v10h9V10l2 1 2-4-5-3a3.5 3.5 0 0 1-7 0z"></path>'),Qg=ft('<path d="M7 4.5h10l3.5 5L12 20 3.5 9.5z"></path><path d="M3.5 9.5h17M9.5 9.5 12 20l2.5-10.5-2-5"></path>',1),jg=ft('<path d="M4 16.5v-4l2-5.5h12l2 5.5v4zM4 12.5h16"></path><path d="M6 16.5v2M18 16.5v2M7.5 14.5h.01M16.5 14.5h.01"></path>',1),e_=ft('<circle cx="8" cy="15" r="4"></circle><path d="m11 12 8.5-8.5M16 7l2.5 2.5"></path>',1),t_=ft('<path d="m12 3.8 2.5 5.1 5.6.8-4 3.9.9 5.6-5-2.6-5 2.6.9-5.6-4-3.9 5.6-.8z"></path>'),n_=ft('<path d="M4 11 12 4.5 20 11M6 9.5V19h12V9.5"></path><path d="M10 19v-5h4v5"></path>',1),i_=ft('<circle cx="9" cy="8.5" r="3"></circle><path d="M3.5 19c.3-3.2 2.4-5 5.5-5s5.2 1.8 5.5 5"></path><path d="M15.5 5.8a3 3 0 0 1 0 5.4M17 14.3c2 .6 3.2 2.200 3.500 4.700"></path>',1),Rh=ft('<path d="m12 3 8.5 4.5v9L12 21l-8.5-4.5v-9z"></path><path d="m3.5 7.5 8.5 4.5 8.5-4.5M12 12v9"></path>',1),r_=ft('<path d="M5 8.5h14l1 11.5H4z"></path><path d="M8.5 11V7a3.5 3.5 0 0 1 7 0v4"></path>',1),s_=ft('<rect x="3.5" y="4" width="17" height="15" rx="2"></rect><circle cx="12" cy="11.5" r="3.5"></circle><path d="M12 8v1.5M12 13.5V15M8.5 11.5H10M14 11.5h1.5M6.5 19v1.5M17.5 19v1.5"></path>',1),a_=ft('<path d="M12 3.5 5 6v5.5c0 4.5 3 7.5 7 9 4-1.5 7-4.5 7-9V6z"></path>'),o_=ft('<path d="M12 19V5.5M6.5 11 12 5.5l5.5 5.5"></path>'),l_=ft('<path d="M4.5 11V9.5a3 3 0 0 1 3-3h11M15.5 3.5l3 3-3 3M19.5 13v1.5a3 3 0 0 1-3 3h-11M8.5 20.5l-3-3 3-3"></path>'),c_=ft('<rect x="3" y="7" width="18" height="11" rx="4"></rect><path d="M8 10.5v4M6 12.5h4M15 11.5h.01M17.5 13.5h.01"></path>',1),u_=ft('<rect x="6.5" y="6.5" width="11" height="11" rx="2"></rect>'),f_=ft('<rect x="4" y="9" width="16" height="11" rx="1.6"></rect><path d="M3 9h18M12 9v11M12 9C9.5 9 7 8 7 5.9 7 4.7 7.9 4 9 4c1.800 0 3 2.400 3 5zM12 9c2.500 0 5-1 5-3.100C17 4.700 16.100 4 15 4c-1.800 0-3 2.400-3 5z"></path>',1),h_=ft('<circle cx="12" cy="12" r="8.5"></circle><circle cx="12" cy="12" r="5"></circle><path d="M12 10v4"></path>',1),d_=ft('<path d="M3.5 7.5h17V11a1.500 1.500 0 0 0 0 3v3.500h-17V14a1.500 1.500 0 0 0 0-3z"></path><path d="M14.500 7.500v10" stroke-dasharray="2 2"></path>',1),p_=ft('<circle cx="12" cy="12" r="8.5"></circle><circle cx="12" cy="12" r="1.8"></circle><path d="M12 3.5v6.700M12 13.800v6.700M3.500 12h6.700M13.800 12h6.700M6 6l4.700 4.700M13.300 13.300 18 18M18 6l-4.700 4.700M10.700 13.300 6 18"></path>',1),m_=ft('<rect x="8" y="4" width="11" height="15" rx="1.8"></rect><path d="M5.500 7.500 5 18.500a1.800 1.800 0 0 0 1.700 2h8"></path>',1),v_=ft('<path d="M8.500 9a3.500 3.500 0 1 1 5 3.200c-1 .5-1.500 1.200-1.500 2.300M12 18h.01"></path>'),g_=ft('<path d="M12 4 3 19.5h18z"></path><path d="M12 10v4.5M12 17h.01"></path>',1),__=ft('<svg class="icon svelte-13so817" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><!></svg>');function Mr(n,e){let t=Mt(e,"size",3,null);var i=__(),r=ce(i);{var s=T=>{var N=Cg();oe(T,N)},a=T=>{var N=Pg();oe(T,N)},o=T=>{var N=Lg();oe(T,N)},l=T=>{var N=Ig();oe(T,N)},c=T=>{var N=Ng();oe(T,N)},u=T=>{var N=Dg();oe(T,N)},f=T=>{var N=Ug();oe(T,N)},h=T=>{var N=Fg();oe(T,N)},d=T=>{var N=Og();oe(T,N)},g=T=>{var N=zg();oe(T,N)},x=T=>{var N=Bg();oe(T,N)},m=T=>{var N=kg();oe(T,N)},v=T=>{var N=Gg();oe(T,N)},M=T=>{var N=Hg();oe(T,N)},E=T=>{var N=Vg();oe(T,N)},S=T=>{var N=Wg();oe(T,N)},R=T=>{var N=Xg();oe(T,N)},w=T=>{var N=qg();oe(T,N)},_=T=>{var N=Yg();oe(T,N)},b=T=>{var N=Zg();oe(T,N)},U=T=>{var N=Jg();oe(T,N)},C=T=>{var N=Kg();oe(T,N)},I=T=>{var N=$g();oe(T,N)},z=T=>{var N=Qg();oe(T,N)},D=T=>{var N=jg();oe(T,N)},G=T=>{var N=e_();oe(T,N)},k=T=>{var N=t_();oe(T,N)},se=T=>{var N=n_();oe(T,N)},H=T=>{var N=i_();oe(T,N)},ne=T=>{var N=Rh();oe(T,N)},j=T=>{var N=r_();oe(T,N)},fe=T=>{var N=s_();oe(T,N)},ie=T=>{var N=a_();oe(T,N)},_e=T=>{var N=o_();oe(T,N)},Se=T=>{var N=l_();oe(T,N)},O=T=>{var N=c_();oe(T,N)},re=T=>{var N=u_();oe(T,N)},ge=T=>{var N=f_();oe(T,N)},xe=T=>{var N=h_();oe(T,N)},W=T=>{var N=d_();oe(T,N)},V=T=>{var N=p_();oe(T,N)},J=T=>{var N=m_();oe(T,N)},q=T=>{var N=v_();oe(T,N)},B=T=>{var N=g_();oe(T,N)},$=T=>{var N=Rh();oe(T,N)};at(r,T=>{e.name==="grid"?T(s):e.name==="search"?T(a,1):e.name==="x"?T(o,2):e.name==="cash"?T(l,3):e.name==="bank"?T(c,4):e.name==="dirty"?T(u,5):e.name==="arrow"?T(f,6):e.name==="check"?T(h,7):e.name==="lock"?T(d,8):e.name==="clock"?T(g,9):e.name==="stack"?T(x,10):e.name==="chev-down"?T(m,11):e.name==="plus"?T(v,12):e.name==="minus"?T(M,13):e.name==="info"?T(E,14):e.name==="wrench"?T(S,15):e.name==="hammer"?T(R,16):e.name==="heart"?T(w,17):e.name==="medical"?T(_,18):e.name==="pistol"?T(b,19):e.name==="food"?T(U,20):e.name==="flask"?T(C,21):e.name==="shirt"?T(I,22):e.name==="gem"?T(z,23):e.name==="car"?T(D,24):e.name==="key"?T(G,25):e.name==="star"?T(k,26):e.name==="home"?T(se,27):e.name==="users"?T(H,28):e.name==="box"?T(ne,29):e.name==="bag"?T(j,30):e.name==="vault"?T(fe,31):e.name==="shield"?T(ie,32):e.name==="up"?T(_e,33):e.name==="repeat"?T(Se,34):e.name==="game"?T(O,35):e.name==="stop"?T(re,36):e.name==="gift"?T(ge,37):e.name==="coin"?T(xe,38):e.name==="ticket"?T(W,39):e.name==="wheel"?T(V,40):e.name==="cards"?T(J,41):e.name==="question"?T(q,42):e.name==="alert"?T(B,43):T($,-1)})}Je(()=>Et(i,t()?`width:calc(${t()} * var(--u));height:calc(${t()} * var(--u))`:"")),oe(n,i)}var x_=De('<img alt="" draggable="false"/>'),M_=De('<span class="svelte-hr476q"> </span>'),S_=De('<div class="ph svelte-hr476q"><!></div>'),y_=De('<div class="pic svelte-hr476q"><!></div>');function b_(n,e){It(e,!0);let t=Mt(e,"src",3,null),i=Mt(e,"srcs",3,null),r=Mt(e,"label",3,""),s=Mt(e,"glyph",3,null),a=Mt(e,"fit",3,"contain"),o=Mt(e,"eager",3,!1);const l=Re(()=>(i()&&i().length?i():t()?[t()]:[]).filter(Boolean)),c=Re(()=>p(l).join("|")),u=Re(()=>(Array.from(String(r()||"").trim())[0]||"?").toUpperCase());let f=it(0),h=it(!1);yp(()=>{p(c),Pe(f,0),Pe(h,!1)});const d=Re(()=>p(l)[p(f)]);function g(){Pe(h,!1),Pe(f,p(f)+1)}function x(S){S.complete&&S.naturalWidth>0&&Pe(h,!0)}var m=y_(),v=ce(m);{var M=S=>{var R=jt(),w=Lt(R);bf(w,()=>p(d),_=>{var b=x_();let U;on(b,C=>x?.(C)),Je(()=>{Yt(b,"src",p(d)),Yt(b,"loading",o()?"eager":"lazy"),Yt(b,"decoding",o()?"sync":"async"),Et(b,`object-fit:${a()??""}`),U=ot(b,1,"svelte-hr476q",null,U,{loaded:p(h)})}),Hn("load",b,()=>Pe(h,!0)),Hn("error",b,g),oe(_,b)}),oe(S,R)},E=S=>{var R=S_(),w=ce(R);{var _=U=>{Mr(U,{get name(){return s()}})},b=U=>{var C=M_(),I=nt(C,!0);Je(()=>tt(I,p(u))),oe(U,C)};at(w,U=>{s()?U(_):U(b,-1)})}oe(S,R)};at(v,S=>{p(d)?S(M):S(E,-1)})}oe(n,m),Nt()}const us=typeof window.GetParentResourceName=="function",w_=us?window.GetParentResourceName():"raven_itemset";async function Ar(n,e={}){if(!us)return{ok:!0};try{return await(await fetch(`https://${w_}/${n}`,{method:"POST",headers:{"Content-Type":"application/json; charset=UTF-8"},body:JSON.stringify(e)})).json()}catch{return{ok:!1}}}function E_(n){const e=t=>{t.data&&typeof t.data.action=="string"&&n(t.data)};return window.addEventListener("message",e),()=>window.removeEventListener("message",e)}let T_=0;const xa=n=>(e,t,i={})=>({id:++T_,kind:n,name:e,label:t,count:1,rarity:1,chance:1,...i}),Bt=xa("item"),qt=(n,e={})=>xa("account")("money","Cash",{count:n,...e}),Ca=xa("weapon"),Rr=xa("vehicle"),Pa=(n="Nothing",e={})=>xa("nothing")("nothing",n,e),As=n=>[{id:"account:money",kind:"account",name:"money",label:"Cash",count:n}],es=(n,e)=>[{id:`item:${n}`,kind:"item",name:n,label:e,count:1}],A_={kind:"random",most:10,skip:!0,always:[],limits:[],cost:[]},Xa={reel:{title:"Street case",set:{name:"street_case",label:"Street case",description:"A legendary prize after 40 at the latest",style:"reel",icon:"box",cost:es("street_case","Street case"),prizes:[Bt("bread","Bread",{count:3,chance:40}),Bt("bandage","Bandage",{count:2,chance:30}),Bt("fixkit","Repair kit",{rarity:2,chance:18}),qt(3e3,{most:8e3,rarity:3,chance:9}),Ca("WEAPON_PISTOL","Pistol",{ammo:50,rarity:4,chance:2}),Rr("sultan","Sultan",{rarity:4,chance:1})]},state:{points:27},held:{"item:street_case":14},targets:[4,5],after:40},slot:{title:"Lucky slots",set:{name:"lucky_slots",label:"Lucky slots",style:"slot",icon:"game",slot:{reels:3,rows:3},cost:As(500),prizes:[Pa("Nothing",{chance:70}),qt(1e3,{chance:20}),qt(2500,{rarity:2,chance:7}),qt(1e4,{rarity:3,chance:2.5}),qt(1e5,{rarity:5,chance:.5})]},held:{"account:money":18450}},capsule:{title:"Gachapon",tabs:[{index:1,label:"Street series"},{index:2,label:"Crown series"}],set:{name:"gacha_street",label:"Street series",style:"capsule",icon:"coin",cost:As(1e3),prizes:[Bt("bread","Bread",{count:2,chance:35}),Bt("water","Water",{count:2,chance:35}),Bt("bandage","Bandage",{rarity:2,chance:20}),Bt("medikit","First aid kit",{rarity:3,chance:8}),Rr("bmx","BMX",{rarity:4,chance:1}),Rr("sanchez","Sanchez",{rarity:4,chance:1})]},state:{points:41},held:{"account:money":18450},targets:[4,5],after:60,choose:!0},crown:{title:"Gachapon",tabs:[{index:1,label:"Street series"},{index:2,label:"Crown series"}],tab:2,set:{name:"gacha_crown",label:"Crown series",style:"capsule",icon:"coin",cost:As(5e3),prizes:[Bt("bandage","Bandage",{count:3,chance:60}),Bt("fixkit","Repair kit",{count:2,rarity:2,chance:35}),qt(25e3,{rarity:3,chance:4.9}),Rr("adder","Adder",{rarity:5,chance:.1,stock:1})]},held:{"account:money":18450}},wheel:{title:"Wheel of fortune",set:{name:"fortune_wheel",label:"Wheel of fortune",style:"wheel",icon:"wheel",most:1,limits:[{count:1,per:"player"}],prizes:[Pa("Not today",{chance:25}),qt(500,{chance:25}),Bt("bread","Bread",{count:10,chance:20}),qt(2e3,{rarity:2,chance:15}),Bt("medikit","First aid kit",{count:2,rarity:2,chance:10}),qt(2e4,{rarity:3,chance:4}),Rr("sultan","Sultan",{rarity:4,chance:1})]},state:{limits:[{used:0,left:0}]}},cards:{title:"Tarot deck",set:{name:"tarot_deck",label:"Tarot deck",description:"Three cards, never the same twice",style:"cards",icon:"cards",rolls:3,cost:es("tarot_deck","Tarot deck"),prizes:[Bt("bread","Bread",{count:5,chance:30}),Bt("water","Water",{count:5,chance:30}),Bt("bandage","Bandage",{count:5,chance:20}),xa("list")("tools","Tools",{rarity:2,chance:14}),qt(1e4,{rarity:3,chance:6})]},held:{"item:tarot_deck":3}},scratch:{title:"Scratch ticket",set:{name:"scratch_ticket",label:"Scratch ticket",description:"Scratch the silver off",style:"scratch",icon:"ticket",cost:es("scratch_ticket","Scratch ticket"),prizes:[Pa("No luck",{chance:60}),qt(500,{chance:28}),qt(2500,{rarity:2,chance:10}),qt(5e4,{rarity:3,chance:1.9}),qt(5e5,{rarity:5,chance:.1})]},held:{"item:scratch_ticket":5}},sticks:{title:"Fortune sticks",set:{name:"fortune_sticks",label:"Fortune sticks",description:"Shake the cup and read what falls out",style:"sticks",icon:"star",cost:As(200),prizes:[Pa("Wait for a better day",{chance:40}),Bt("water","A calm day",{count:3,chance:30}),qt(800,{label:"Money finds you",rarity:2,chance:25}),qt(7777,{label:"Great fortune",rarity:3,chance:5})]},held:{"account:money":18450}},board:{title:"Ticket board",set:{name:"ticket_board",label:"Ticket board",description:"Every ticket is there only once",style:"board",icon:"ticket",pool:!0,cost:As(1500),last:qt(25e3,{rarity:4}),prizes:[Bt("bread","Bread",{count:5,chance:58,stock:60,left:39}),Bt("bandage","Bandage",{count:5,rarity:2,chance:27,stock:25,left:18}),qt(1e4,{rarity:3,chance:12,stock:12,left:8}),Rr("sultan","Sultan",{rarity:4,chance:3,stock:3,left:2})]},held:{"account:money":18450}},box:{title:"Starter box",set:{name:"starter_box",label:"Starter box",description:"Everything a new citizen needs",kind:"all",style:"box",icon:"gift",most:5,cost:es("starter_box","Starter box"),prizes:[Bt("bread","Bread",{count:5,chance:100}),Bt("water","Water",{count:5,chance:100}),qt(2500,{chance:100}),Bt("bandage","Bandage",{count:3,rarity:2,chance:100}),Bt("medikit","First aid kit",{rarity:3,chance:25})]},held:{"item:starter_box":2}},choose:{title:"Weapon crate",set:{name:"weapon_crate",label:"Weapon crate",description:"Take one of these",kind:"pick",pick:1,style:"choose",icon:"shield",most:1,cost:es("weapon_crate","Weapon crate"),prizes:[Ca("WEAPON_BAT","Baseball Bat"),Ca("WEAPON_KNIFE","Knife",{rarity:2,chance:0,owned:!0}),Ca("WEAPON_PISTOL","Pistol",{ammo:24,rarity:4})]},held:{"item:weapon_crate":1}},lootbox:{title:"Supply box",set:{name:"supply_box",label:"Supply box",description:"Four things in every box",style:"lootbox",icon:"box",rolls:4,cost:es("supply_box","Supply box"),prizes:[Bt("bread","Bread",{count:5,chance:38}),Bt("water","Water",{count:5,chance:30}),qt(5e3,{rarity:2,chance:18}),Bt("medikit","First aid kit",{rarity:3,chance:11}),Ca("WEAPON_PISTOL","Pistol",{ammo:50,rarity:4,chance:3})]},state:{points:12},held:{"item:supply_box":6},targets:[4],after:30},gate:{title:"The old gate",set:{name:"old_gate",label:"The old gate",description:"Whatever is behind it is yours",style:"gate",icon:"key",cost:es("gate_key","Gate key"),prizes:[Bt("bandage","Bandage",{count:5,chance:40}),Bt("fixkit","Repair kit",{count:2,chance:26}),qt(1e4,{rarity:2,chance:20}),Bt("medikit","First aid kit",{count:3,rarity:3,chance:9}),Rr("sanchez","Sanchez",{rarity:4,chance:4}),Rr("adder","Adder",{rarity:5,chance:1,stock:1})]},state:{points:33},held:{"item:gate_key":3},targets:[4,5],after:50},coin:{title:"Heads or tails",set:{name:"coin_toss",label:"Heads or tails",description:"Call the side before it lands",style:"coin",icon:"coin",most:5,cost:As(1e3),prizes:[Pa("The other side",{chance:55}),qt(2e3,{chance:40}),qt(1e4,{rarity:3,chance:5})]},held:{"account:money":18450}},waiting:{title:"Street case",like:"reel",state:{waiting:3,points:27}}},R_=[{name:"common",label:"Common",color:"#8b93a7"},{name:"rare",label:"Rare",color:"#3d9bff"},{name:"epic",label:"Epic",color:"#a76bff"},{name:"legendary",label:"Legendary",color:"#ffb340"},{name:"mythic",label:"Mythic",color:"#3fe0c5"}],C_=Object.keys(Xa);function P_(n){const e={...Xa[n].like?Xa[Xa[n].like]:{},...Xa[n]},t={...A_,...e.set};return e.targets&&(t.guarantee={after:e.after,choose:e.choose,targets:e.targets.map(i=>t.prizes[i].id)}),JSON.parse(JSON.stringify({action:"open",set:t,title:e.title,tabs:e.tabs??[],tab:e.tab??1,held:e.held??{},state:{left:t.prizes.filter(i=>i.stock).map(i=>[i.id,i.left??i.stock]),chances:t.prizes.filter(i=>i.chance>0).map(i=>[i.id,i.chance]),owned:t.prizes.filter(i=>i.owned).map(i=>i.id),limits:[],...e.state},options:{speed:1,each:!1,showOnly:!1},rarities:R_,big:"legendary",images:"",vehicles:"",icons:{money:"cash",bank:"bank",black_money:"dirty"},customs:{}}))}function L_(n,e,t,i){const{set:r,state:s}=n,a=new Map(s.chances),o=()=>{if(i)return r.prizes.find(f=>f.rarity>=i)??r.prizes[0];let u=Math.random()*[...a.values()].reduce((f,h)=>f+h,0);return r.prizes.find(f=>(u-=a.get(f.id)??0)<0)??r.prizes[0]},l=[];for(let u=0;u<e;u++)if(r.kind==="all")l.push(...r.prizes.filter(f=>Math.random()*100<f.chance));else if(r.kind==="pick")l.push(...t.map(f=>r.prizes[f-1]));else for(let f=0;f<(r.rolls??1);f++)l.push(o());const c={...s,points:s.points==null?void 0:(s.points+e)%r.guarantee.after};return c.left=s.left.map(([u,f])=>[u,Math.max(0,f-l.filter(h=>h.id===u).length)]),s.limits.length&&(c.limits=[{used:1,left:36120}]),{action:"drawn",results:l.map(u=>({top:u.id,prize:u,count:u.count})),state:c}}const I_={close:"Close",go:{box:"Open",reel:"Open",choose:"Take it",cards:"Deal the cards",scratch:"Get a card",slot:"Spin",capsule:"Insert and turn",wheel:"Spin the wheel",sticks:"Shake",board:"Draw a ticket",lootbox:"Open",gate:"Open the gate",coin:"Toss"},credit:"Credit",bet:"Bet",win:"Win",heads:"Heads",tails:"Tails",call:"Your call",again:"Again",skip:"Skip",done:"Done",choose:"Choose %s",chosen:"%s of %s chosen",always:"Always",price:"Price",free:"Free",have:"You have %s",missing:"%s missing",amount:"Amount",max:"Max",guarantee:"Guaranteed in %s",guarantee_next:"The next one is guaranteed",guarantee_of:"%s of %s",lock_pick:"Choose the prize you want from the guarantee",locked:"Your guaranteed prize",lock:"Lock this one",only_one:"The only one on the server",left:"%s left",gone:"Gone",left_total:"%s of %s left",last:"Last one",last_prize:"The last ticket also gets",guaranteed:"Guaranteed",limit_left:"%s of %s left",limit_again:"Again in %s",limit_over:"Used up",owned:"You have this",unknown:"Unknown",nothing:"Nothing",nothing_title:"Not this time",you_got:"You got",waiting:"%s things wait for you",waiting_hint:"Make room, then take them",take_waiting:"Take them",flip_one:"Choose a card",flip_rest:"Turn over all of them",scratch_hint:"Scratch here",ticket_hint:"Choose a ticket",sold_out:"Nothing left",rounds:"Ammo %s",more:"%s more",idle_soon:"Closes in %s seconds",d:"d",h:"h",m:"m",s:"s"},Zp=new Intl.NumberFormat("en-US");function Ys(n){return Zp.format(Math.floor(Number(n)||0))}function Qs(n){n=Math.floor(Number(n)||0);const e=Math.abs(n);if(e<1e5)return Zp.format(n);const[t,i]=e<1e6?[1e3,"K"]:e<1e9?[1e6,"M"]:[1e9,"B"];return`${n<0?"-":""}${(Math.floor(e/t*10)/10).toFixed(1).replace(/\.0$/,"")}${i}`}function Jp(n){return n=Number(n)||0,n>0&&n<.01?"<0.01%":`${Number(n.toFixed(n>=10?1:2))}%`}function Sn(n,...e){let t=0;return String(n??"").replace(/%[sd]/g,()=>String(e[t++]??""))}function N_(n,e={}){n=Math.max(0,Math.ceil(n));const t=(a,o)=>`${a}${e[o]??o}`,i=Math.floor(n/86400),r=Math.floor(n%86400/3600),s=Math.floor(n%3600/60);return i>0?`${t(i,"d")} ${t(r,"h")}`:r>0?`${t(r,"h")} ${t(s,"m")}`:s>0?`${t(s,"m")} ${t(n%60,"s")}`:t(n,"s")}function nn(n){return Array.isArray(n)?n:[]}function D_(n,e,t){const i=String((n.kind==="vehicle"?t:e)||"").replace(/\/+$/,""),r=n.image?[/[/:]/.test(n.image)?n.image:`${i}/${n.image}`]:[];return n.kind==="nothing"||n.kind==="list"||!n.name?r:[...r,`${i}/${n.name}.png`]}function U_(n,e,t){return n.kind==="account"?e?.[n.name]??"cash":n.kind==="custom"?t?.[n.name]?.icon??"star":n.kind==="vehicle"?"car":n.kind==="list"?"gift":n.kind==="nothing"?"x":null}function Ma(n,e=n.count,t=null){if(["nothing","vehicle","weapon","list"].includes(n.kind))return"";const i=t>e?`${Qs(e)}-${Qs(t)}`:Qs(e);return n.kind==="account"?`$${i}`:e>1||t>e?`x${i}`:""}function wf(n){return new Map(nn(n).map(([e,t])=>[e,t]))}function Ef(n,e){return nn(n)[(Number(e)||1)-1]??{name:"common",label:"",color:"#8b93a7"}}function F_(n,e){const t=nn(n).findIndex(i=>i.name===e);return t<0?1:t+1}function aa(n){return(n.prize.kind==="nothing"?0:n.prize.rarity??1)+(n.last?.5:0)}function Tf(n){return nn(n).reduce((e,t)=>!e||aa(t)>aa(e)?t:e,null)}function Af(n){const e=new Map;for(const t of nn(n)){const{kind:i,name:r,label:s}=t.prize,a=i==="vehicle"||i==="weapon"||i==="nothing",o=`${i}:${r}:${s}`,l=e.get(o);l?(a?l.times+=1:l.count+=t.count,l.guaranteed=l.guaranteed||t.guaranteed,l.last=l.last||t.last):e.set(o,{...t,times:1})}return[...e.values()].sort((t,i)=>aa(i)-aa(t))}function lu(n,e){if(!n?.pool)return null;const t=wf(e?.left),i=nn(n.prizes);return{left:i.reduce((r,s)=>r+(t.get(s.id)??0),0),of:i.reduce((r,s)=>r+(s.stock??0),0)}}function Rf(n,e,t=0){return nn(n?.limits).map((i,r)=>{const s=nn(e?.limits)[r];if(!s)return null;const a=s.left>0&&s.left-t<=0,o=Math.max(0,i.count-(a?0:s.used));return{count:i.count,per:i.per,left:o,wait:o===0&&s.left>0?s.left-t:0,over:o===0&&!(s.left>0)}}).filter(Boolean).sort((i,r)=>i.left-r.left||r.over-i.over||r.wait-i.wait)}function Kp(n,e){return nn(n).reduce((t,i)=>Math.min(t,Math.floor((e?.[i.id]??0)/i.count)),1/0)}function O_(n,e,t,i=0){if(!n)return 0;if(e?.free!=null)return Math.min(n.most,e.free);const r=Rf(n,e,i)[0],s=lu(n,e);return Math.max(0,Math.min(n.most,Kp(n.cost,t),r?r.left:1/0,s?s.left:1/0))}function z_(n,e,t,i,r=0){if(e?.waiting>0)return{kind:"waiting"};if(nn(e?.chances).length===0)return{kind:"sold_out"};if(e?.free!=null){if(e.free<1)return{kind:"done"}}else{const s=Rf(n,e,r)[0];if(s?.over)return{kind:"limit_over"};if(s?.left===0)return{kind:"limit_again",wait:s.wait};if(Kp(n.cost,t)<1)return{kind:"missing"}}return n.kind==="pick"&&i.length!==n.pick?{kind:"pick"}:{kind:"ready"}}function B_(n,e){const t=n?.guarantee;if(!t)return null;const i=Math.min(t.after-1,Number(e?.points)||0);return{points:i,after:t.after,left:t.after-i,next:i>=t.after-1,choose:t.choose===!0}}function co(n,e,t=Math.random){const i=nn(n).filter(o=>(e.get(o.id)??0)>0),r=i.length>0?i:nn(n),s=r.map(o=>Math.max(4,e.get(o.id)??1));let a=t()*s.reduce((o,l)=>o+l,0);for(let o=0;o<r.length;o++)if(a-=s[o],a<0)return r[o];return r[r.length-1]}function Ch(n,e,t,{lead:i=[],length:r=44,tail:s=5}={},a=Math.random){const o=[...i];for(;o.length<r;)o.push(co(n,e,a));o.push(t);for(let l=0;l<s;l++)o.push(co(n,e,a));return{strip:o,at:r}}function k_(n,e,t,i=Math.random){if(e&&e.kind!=="nothing")return Array.from({length:t},()=>e);const r=nn(n).filter(l=>l.kind!=="nothing"),s=nn(n).find(l=>l.kind==="nothing")??e,a=r.length>1?r:[...r,s].filter(Boolean);if(a.length===0)return Array.from({length:t},()=>e);const o=Array.from({length:t},()=>a[Math.min(a.length-1,Math.floor(i()*a.length))]);return a.length>1&&o.every(l=>l.id===o[0].id)&&(o[t-1]=a[(a.indexOf(o[0])+1)%a.length]),o}function G_(n,e=8){const t=nn(n),i=[...t];for(;t.length>0&&i.length<e;)i.push(...t);return i}function H_(n,e,t,i=[]){const r=Math.min(t,Math.max(1,n)),s=u=>(u*7919+13)%104729%251,a=Array.from({length:r},(u,f)=>f).sort((u,f)=>s(u)-s(f)||u-f),o=e>0?Math.min(r-1,Math.round((n-e)/n*r)):r,l=i.filter(u=>u<r),c=new Set([...l,...a.filter(u=>!l.includes(u))].slice(0,o));return Array.from({length:r},(u,f)=>c.has(f))}const me=pi({shown:!1,visible:!1,closing:!1,set:null,state:{left:[],chances:[],owned:[],limits:[]},held:{},title:"",tabs:[],tab:0,options:{speed:1,each:!1,showOnly:!1},idle:null,time:null,since:0,clock:0,phase:"rest",results:[],picks:[],holding:!1,message:null,locale:us?{}:{...I_},rarities:[],big:"legendary",images:"",vehicles:"",icons:{},customs:{}});let cu=0,V_=0;function ut(n){return me.locale[n]??n}function Cf(){return Math.max(0,me.clock-me.since)}function uu(){me.clock=Date.now()/1e3}function Gr(){return wf(me.state.chances)}function _n(n){const e=n?.kind==="nothing"?"#5a6072":Ef(me.rarities,n?.rarity).color;return CSS.supports("color",e)?e:"#8b93a7"}function Wr(n){return n?.kind!=="nothing"&&(n?.rarity??1)>=F_(me.rarities,me.big)}function $p(n){me.state=n,uu(),me.since=me.clock}function W_(n){for(const e of["set","title","tab","images","vehicles","big"])me[e]=n[e];me.held=n.held??{},me.tabs=n.tabs??[],me.options=n.options??{},me.idle=n.idle??null,me.time=n.time??null,me.icons=n.icons??{},me.customs=n.customs??{},me.rarities=n.rarities??[],n.locale&&(me.locale=n.locale),me.phase="rest",me.results=[],me.picks=[],me.holding=!1,me.message=null,$p(n.state)}function X_(n,e="info"){clearTimeout(cu),me.message={text:n,kind:e,serial:++V_},cu=setTimeout(()=>me.message=null,6e3)}function q_(n){clearTimeout(cu),me.message={text:Sn(ut("idle_soon"),n),kind:"warning",idle:!0,serial:0}}function Y_(){me.message?.idle&&(me.message=null)}var Z_=De('<span class="thing svelte-1kpwvv9"><!></span>');function Zn(n,e){It(e,!0);let t=Mt(e,"size",3,60),i=Mt(e,"tone",3,null),r=Mt(e,"hidden",3,!1);var s=Z_(),a=ce(s);{var o=c=>{Mr(c,{name:"question"})},l=c=>{{let u=Re(()=>D_(e.prize,me.images,me.vehicles)),f=Re(()=>U_(e.prize,me.icons,me.customs));b_(c,{eager:!0,get srcs(){return p(u)},get label(){return e.prize.label},get glyph(){return p(f)}})}};at(a,c=>{r()?c(o):c(l,-1)})}Je(()=>Et(s,`--s:${t()??""};--ink:${i()??"var(--muted)"??""}`)),oe(n,s),Nt()}i0();const Vn=pi({count:1}),ur={buy(){},skip(){},release(){},done(){},take(){},lock(){},tab(){},close(){}},yn=()=>me.phase==="asking"||me.phase==="playing",_i=()=>me.phase==="won",fu=()=>O_(me.set,me.state,me.held,Cf()),Pn=()=>me.set.hidePrizes===!0,tr=()=>_i()?Af(me.results):[],Sa=()=>me.options.showOnly===!0,Qp=(n,e)=>`${n.kind==="account"?"$":""}${e}`;function ri(){const{set:n}=me,e=Gr(),t=wf(me.state.left),i=new Set(nn(me.state.owned)),r=new Set(n.guarantee?.choose?nn(n.guarantee.targets):[]),s=[...n.prizes].sort((l,c)=>aa({prize:c})-aa({prize:l})),a=l=>{const c=t.get(l.id)===0;let u=Ef(me.rarities,l.rarity).label;l.kind==="nothing"?u="":c?u=ut("gone"):l.stock===1?u=ut("only_one"):i.has(l.id)?u=ut("owned"):l.stock&&!n.pool&&(u=Sn(ut("left"),t.get(l.id)??l.stock));const f=e.get(l.id),h=!n.hideChances&&f!==void 0&&!(n.kind==="all"&&f===100)&&n.kind!=="pick";return{id:l.id,prize:l,gone:c,note:u,tone:_n(l),amount:Ma(l,l.count,l.most),chance:h?Jp(f):"",left:t.get(l.id),stock:l.stock,target:r.has(l.id),locked:me.state.lock===l.id,owned:i.has(l.id)}},o=(l,c,u)=>({...a(l),id:`${u}:${l.id}`,note:c,chance:"",target:!1,kind:u});return[...s.map(a),...nn(n.always).map(l=>o(l,ut("always"),"always")),...n.last?[o(n.last,ut("last_prize"),"last")]:[]]}function jp(){return me.state.free!=null||Sa()?[]:nn(me.set.cost).map(n=>{const e=me.held[n.id]??0,t=n.count*Vn.count;return{id:n.id,thing:n,label:n.kind==="account"?"":n.label,amount:n.kind==="account"?`$${Qs(t)}`:t>1?`x${Qs(t)}`:"",held:Qp(n,Ys(e)),lacking:e<t}})}function em(){return z_(me.set,me.state,me.held,me.picks,Cf())}function Nl(){const{set:n}=me,e=em();if(e.kind==="missing"){const t=nn(n.cost).find(i=>(me.held[i.id]??0)<i.count);return t?Sn(ut("missing"),Qp(t,Qs(t.count-(me.held[t.id]??0)))):""}return e.kind==="limit_again"?Sn(ut("limit_again"),N_(e.wait,me.locale)):e.kind==="pick"?n.pick>1?Sn(ut("chosen"),me.picks.length,n.pick):Sn(ut("choose"),n.pick):e.kind==="limit_over"||e.kind==="sold_out"?ut(e.kind):null}function tm(){const{set:n}=me,e={key:"done",label:ut("done"),run:()=>ur.done()};if(yn())return me.holding&&n.style==="cards"?[{key:"release",label:ut("flip_rest"),run:()=>ur.release()}]:[{key:"skip",label:ut("skip"),off:!n.skip||me.phase==="asking",run:()=>ur.skip()}];if(me.state.waiting>0)return[..._i()?[e]:[],{key:"take",label:ut("take_waiting"),main:!0,run:()=>ur.take()}];if(Sa())return[{...e,main:!0,off:!_i()}];const t=Nl(),i={key:"go",label:t??(_i()?ut("again"):me.locale.go?.[n.style]??n.label),times:!t&&Vn.count>1?Vn.count:0,main:!0,off:em().kind!=="ready",run:()=>ur.buy()};return _i()?[e,i]:[i]}function J_(){const n=tm().find(e=>e.main);n&&!n.off&&n.run()}function K_(){if(me.message)return me.message;if(me.state.waiting>0&&!yn())return{text:`${Sn(ut("waiting"),me.state.waiting)}. ${ut("waiting_hint")}`,kind:"warning"};const n=me.state.free!=null?null:Rf(me.set,me.state,Cf())[0];return me.state.free>0?{text:Sn(ut("left"),me.state.free),kind:"info"}:{text:n&&!yn()&&!Nl()?Sn(ut("limit_left"),n.left,n.count):"",kind:"info"}}function _s(n){const{prize:e}=n,t=e.kind==="nothing";return{blank:t,title:t?ut("nothing_title"):e.label,amount:t?e.label===ut("nothing_title")?"":e.label:n.times>1?`x${n.times}`:Ma(e,n.count)||(e.ammo?Sn(ut("rounds"),e.ammo):""),rank:t?"":n.last?ut("last"):n.guaranteed?ut("guaranteed"):Ef(me.rarities,e.rarity).label,tone:_n(e)}}function $_(){const n=B_(me.set,me.state);return n?{...n,text:n.next?ut("guarantee_next"):Sn(ut("guarantee"),n.left),of:Sn(ut("guarantee_of"),n.points,n.after),ask:n.choose&&!me.state.lock?ut("lock_pick"):""}:null}var Q_=De('<button type="button" class="shut svelte-158zd98"><kbd class="svelte-158zd98">ESC</kbd><!></button>');function si(n,e){It(e,!1),Eg();var t=Q_(),i=X(ce(t));Mr(i,{name:"x",size:14}),Je(r=>Yt(t,"aria-label",r),[()=>ut("close")]),gn("click",t,()=>ur.close()),oe(n,t),Nt()}ii(["click"]);var j_=De('<span><!> <span class="svelte-1nqpck3"><b> </b><small class="svelte-1nqpck3"> </small></span></span>'),ex=De('<b class="svelte-1nqpck3"> </b>'),tx=De('<div class="cost svelte-1nqpck3"></div>');function bi(n,e){It(e,!0);let t=Mt(e,"size",3,48);const i=Re(jp);var r=jt(),s=Lt(r);{var a=l=>{var c=tx();gt(c,21,()=>p(i),u=>u.id,(u,f)=>{var h=j_();let d;var g=ce(h);Zn(g,{get prize(){return p(f).thing},get size(){return t()}});var x=X(g,2),m=ce(x);let v;var M=nt(m),E=X(m),S=nt(E,!0);Je(R=>{d=ot(h,1,"one svelte-1nqpck3",null,d,{lacking:p(f).lacking}),v=ot(m,1,"svelte-1nqpck3",null,v,{money:!p(f).label}),tt(M,`${p(f).label?`${p(f).label} `:""}${p(f).amount??""}`),tt(S,R)},[()=>Sn(ut("have"),p(f).held)]),oe(u,h)},u=>{var f=ex(),h=nt(f,!0);Je(d=>tt(h,d),[()=>ut("free")]),oe(u,f)}),oe(l,c)},o=Re(()=>!Sa());at(s,l=>{p(o)&&l(a)})}oe(n,r),Nt()}var nx=De('<div><button type="button" aria-label="Less"><!></button> <div class="digits svelte-9crcip"><span class="t-digit-group"></span></div> <button type="button" aria-label="More"><!></button> <button type="button"> </button></div>');function ix(n,e){It(e,!0);let t=Mt(e,"value",15,1),i=Mt(e,"min",3,1),r=Mt(e,"max",3,1),s=Mt(e,"disabled",3,!1),a=Mt(e,"maxLabel",3,"Max"),o=Mt(e,"format",3,C=>String(C)),l,c=null;function u(C){return C=Math.floor(Number(C)),Number.isFinite(C)||(C=i()),Math.min(Math.max(r(),i()),Math.max(i(),C))}function f(C,I){t(u(t()+C*(I.shiftKey?10:1)))}function h(C){let I=0;for(;I<c.length&&I<C.length&&c[I]===C[I];)I++;l.classList.remove("is-animating"),l.replaceChildren(),[...C].forEach((z,D)=>{const G=document.createElement("span");if(G.className="t-digit",G.textContent=z,D<I||!/\d/.test(z)){G.dataset.same="",l.appendChild(G);return}const k=document.createElement("span");k.className="t-digit-slot";const se=C.length-1-D;se===1?k.dataset.stagger="1":se===0&&(k.dataset.stagger="2");const H=c[c.length-(C.length-D)];if(H&&/\d/.test(H)){const ne=document.createElement("span");ne.className="t-digit-old",ne.setAttribute("aria-hidden","true"),ne.textContent=H,k.appendChild(ne)}k.appendChild(G),l.appendChild(k)}),c=C,l.offsetHeight,l.classList.add("is-animating")}Yn(()=>{const C=o()(t());if(l){if(c===null){l.textContent=C,c=C;return}C!==c&&h(C)}});var d=nx();let g;var x=ce(d);let m;var v=ce(x);Mr(v,{name:"minus",size:15});var M=X(x,2),E=ce(M);Xt(E,C=>l=C,()=>l);var S=X(M,2);let R;var w=ce(S);Mr(w,{name:"plus",size:15});var _=X(S,2);let b;var U=nt(_,!0);Je(()=>{g=ot(d,1,"stepper svelte-9crcip",null,g,{off:s()}),m=ot(x,1,"step svelte-9crcip",null,m,{dim:s()||t()<=i()}),x.disabled=s()||t()<=i(),R=ot(S,1,"step svelte-9crcip",null,R,{dim:s()||t()>=r()}),S.disabled=s()||t()>=r(),b=ot(_,1,"max svelte-9crcip",null,b,{on:!s()&&t()>=r()&&r()>i()}),_.disabled=s()||r()<=i(),tt(U,a())}),gn("click",x,C=>f(-1,C)),gn("click",S,C=>f(1,C)),gn("click",_,()=>t(u(r()))),oe(n,d),Nt()}ii(["click"]);var rx=De('<div class="count"><!></div>');function wi(n,e){It(e,!0);let t=Mt(e,"width",3,190);const i=Re(()=>Math.max(1,fu())),r=Re(()=>me.set.most>1&&!Sa()&&!(me.state.waiting>0));Yn(()=>{!yn()&&Vn.count>p(i)&&(Vn.count=p(i))});var s=jt(),a=Lt(s);{var o=l=>{var c=rx(),u=ce(c);{let f=Re(()=>yn()||fu()<1),h=Re(()=>ut("max"));ix(u,{min:1,get max(){return p(i)},get disabled(){return p(f)},get maxLabel(){return p(h)},get format(){return Ys},get value(){return Vn.count},set value(d){Vn.count=d}})}Je(()=>Et(c,`width:calc(${t()??""} * var(--u))`)),oe(l,c)};at(a,l=>{p(r)&&l(o)})}oe(n,s),Nt()}var sx=De('<em class="svelte-170opcq"> </em>'),ax=De('<button type="button"> <!></button>'),ox=De('<div class="go svelte-170opcq"></div>');function ai(n,e){It(e,!0);let t=Mt(e,"size",3,48),i=Mt(e,"wide",3,220);var r=ox();gt(r,21,tm,s=>s.key,(s,a)=>{var o=ax();let l;var c=ce(o),u=X(c);{var f=h=>{var d=sx(),g=nt(d);Je(()=>tt(g,`x${p(a).times??""}`)),oe(h,d)};at(u,h=>{p(a).times&&h(f)})}Je(()=>{o.disabled=p(a).off,l=ot(o,1,"svelte-170opcq",null,l,{main:p(a).main}),tt(c,p(a).label)}),gn("click",o,function(...h){p(a).run?.apply(this,h)}),oe(s,o)}),Je(()=>Et(r,`--s:${t()??""};--w:${i()??""}`)),oe(n,r),Nt()}ii(["click"]);var lx=De('<img alt="" class="svelte-1hwge53"/>');function Pf(n,e){It(e,!0);let t=Mt(e,"icon",3,"box"),i=Mt(e,"size",3,14);const r=Re(()=>/[/.:]/.test(t()));var s=jt(),a=Lt(s);{var o=c=>{var u=lx();Je(()=>{Yt(u,"src",t()),Et(u,`width:calc(${i()??""} * var(--u));height:calc(${i()??""} * var(--u))`)}),oe(c,u)},l=c=>{Mr(c,{get name(){return t()},get size(){return i()}})};at(a,c=>{p(r)?c(o):c(l,-1)})}oe(n,s),Nt()}var cx=De('<small class="svelte-16dqocm"> </small>'),ux=De('<div><span class="ic svelte-16dqocm"><!></span> <span class="names svelte-16dqocm"><b class="svelte-16dqocm"> </b><!></span></div>');function oi(n,e){It(e,!0);let t=Mt(e,"center",3,!1),i=Mt(e,"about",3,!0);var r=ux();let s;var a=ce(r),o=ce(a);{let d=Re(()=>e.set.icon??"gift");Pf(o,{get icon(){return p(d)},size:21})}var l=X(a,2),c=ce(l),u=nt(c,!0),f=X(c);{var h=d=>{var g=cx(),x=nt(g,!0);Je(()=>tt(x,e.set.description)),oe(d,g)};at(f,d=>{i()&&e.set.description&&d(h)})}Je(()=>{s=ot(r,1,"head svelte-16dqocm",null,s,{center:t()}),tt(u,me.title||e.set.label)}),oe(n,r),Nt()}var fx=De('<button type="button"><!></button>');function ya(n,e){It(e,!0);let t=Mt(e,"size",3,26);var i=jt(),r=Lt(i);{var s=a=>{var o=fx();let l;var c=ce(o);{let u=Re(()=>t()*.54);Mr(c,{name:"lock",get size(){return p(u)}})}Je((u,f,h)=>{l=ot(o,1,"lock svelte-9k71l5",null,l,{on:e.g.locked}),o.disabled=u,Et(o,`--s:${t()??""}`),Yt(o,"aria-pressed",e.g.locked),Yt(o,"aria-label",f),Yt(o,"title",h)},[()=>yn(),()=>ut(e.g.locked?"locked":"lock"),()=>ut(e.g.locked?"locked":"lock")]),gn("click",o,()=>ur.lock(e.g.prize.id)),oe(a,o)};at(r,a=>{e.g.target&&a(s)})}oe(n,i),Nt()}ii(["click"]);var hx=De('<div class="note svelte-1ctu6qg"> </div>'),dx=De('<span class="lock svelte-1ctu6qg"><!></span>'),px=De('<div><div class="top svelte-1ctu6qg"><span> </span><b> </b></div> <div class="art svelte-1ctu6qg"><!></div> <div class="label svelte-1ctu6qg"> </div> <!> <!></div>');function Sr(n,e){It(e,!0);let t=Mt(e,"amount",3,""),i=Mt(e,"corner",3,""),r=Mt(e,"note",3,""),s=Mt(e,"label",19,()=>e.prize.label),a=Mt(e,"size",3,104),o=Mt(e,"tall",3,1),l=Mt(e,"gone",3,!1),c=Mt(e,"hidden",3,!1),u=Mt(e,"lock",3,null),f=Mt(e,"plain",3,!1);const h=Re(()=>String(t()).length>6),d=Re(()=>r()||(p(h)?i():"")),g=Re(()=>!c()&&e.prize.kind!=="nothing"&&(e.prize.rarity??1)>1);var x=px();let m;var v=ce(x),M=ce(v),E=nt(M,!0),S=X(M);let R;var w=nt(S,!0),_=X(v,2),b=ce(_);{let k=Re(()=>a()*(o()>1.1?.56:p(d)&&!c()?.46:.5));Zn(b,{get prize(){return e.prize},get hidden(){return c()},get size(){return p(k)}})}var U=X(_,2),C=nt(U,!0),I=X(U,2);{var z=k=>{var se=hx(),H=nt(se,!0);Je(()=>tt(H,p(d))),oe(k,se)};at(I,k=>{p(d)&&!c()&&k(z)})}var D=X(I,2);{var G=k=>{var se=dx(),H=ce(se);{let ne=Re(()=>Math.max(20,a()*.19));ya(H,{get g(){return u()},get size(){return p(ne)}})}oe(k,se)};at(D,k=>{u()&&k(G)})}Je((k,se)=>{m=ot(x,1,"tile svelte-1ctu6qg",null,m,{rare:p(g),gone:l(),plain:f()}),Et(x,`--t:${a()??""};--k:${o()??""};--rarity:${k??""}`),tt(E,c()||p(h)?"":i()),R=ot(S,1,"svelte-1ctu6qg",null,R,{money:e.prize.kind==="account"}),tt(w,c()?"":t()),tt(C,se)},[()=>_n(e.prize),()=>c()?ut("unknown"):s()]),oe(n,x),Nt()}function Oi(n,e){It(e,!0);let t=Mt(e,"size",3,150),i=Mt(e,"tall",3,1.12);const r=Re(()=>_s(e.row));{let s=Re(()=>p(r).blank?"":p(r).amount),a=Re(()=>p(r).blank?p(r).amount:p(r).rank);Sr(n,{get prize(){return e.row.prize},get label(){return p(r).title},get amount(){return p(s)},get note(){return p(a)},get size(){return t()},get tall(){return i()}})}Nt()}var mx=De('<small class="svelte-jpepbv"><!> </small>'),vx=De('<div><p class="svelte-jpepbv"><b class="svelte-jpepbv"> </b><span class="svelte-jpepbv"> </span></p> <span class="line svelte-jpepbv"><i class="svelte-jpepbv"></i></span> <!></div>');function Ei(n,e){It(e,!0);const t=Re($_);var i=jt(),r=Lt(i);{var s=a=>{var o=vx();let l;var c=ce(o),u=ce(c),f=nt(u,!0),h=X(u),d=nt(h,!0),g=X(c,2),x=nt(g),m=X(g,2);{var v=M=>{var E=mx(),S=ce(E);Mr(S,{name:"lock",size:12});var R=X(S,1,!0);Je(()=>tt(R,p(t).ask)),oe(M,E)};at(m,M=>{p(t).ask&&M(v)})}Je(()=>{l=ot(o,1,"pledge svelte-jpepbv",null,l,{next:p(t).next}),tt(f,p(t).text),tt(d,p(t).of),Et(x,`transform:scaleX(${(p(t).points+(p(t).next?1:0))/p(t).after})`)}),oe(a,o)};at(r,a=>{p(t)&&a(s)})}oe(n,i),Nt()}function oa(n,e,t,i){const r=(c,u)=>1-3*u+3*c,s=(c,u)=>3*u-6*c,a=c=>3*c,o=(c,u,f)=>((r(u,f)*c+s(u,f))*c+a(u))*c,l=(c,u,f)=>3*r(u,f)*c*c+2*s(u,f)*c+a(u);return c=>{if(c<=0)return 0;if(c>=1)return 1;let u=c;for(let f=0;f<8;f++){const h=o(u,n,t)-c;if(Math.abs(h)<1e-5)break;const d=l(u,n,t);if(Math.abs(d)<1e-6)break;u-=h/d}return u=Math.min(1,Math.max(0,u)),o(u,e,i)}}const Ql=oa(.22,1,.36,1),la=()=>typeof matchMedia=="function"&&matchMedia("(prefers-reduced-motion: reduce)").matches,gx=n=>n;function Dl(n,{leaves:e=!1}={}){return e&&Object.assign(n.style,{position:"absolute",left:"0",right:"0",top:"0",height:`${n.offsetHeight}px`,pointerEvents:"none"}),{duration:la()?0:e?90:180,easing:gx,css:t=>`opacity:${t}`}}function Lf(){return{duration:la()?0:150,easing:Ql,css:(n,e)=>`opacity:${n};filter:blur(${2*e}px)`}}var _x=De("<span> </span>"),xx=De('<span role="status"><!></span>');function li(n,e){It(e,!0);const t=Re(K_),i=Re(()=>p(t).text.replace(/\d+/g,"0"));var r=jt(),s=Lt(r);{var a=o=>{var l=xx(),c=ce(l);bf(c,()=>p(i),u=>{var f=_x(),h=nt(f,!0);Je(()=>tt(h,p(t).text)),gs(1,f,()=>Dl),oe(u,f)}),Je(()=>ot(l,1,`say ${p(t).kind??""}`,"svelte-1x67raz")),oe(o,l)};at(s,o=>{p(t).text&&o(a)})}oe(n,r),Nt()}var Mx=De('<span class="t-subtle-number"></span>');function Sx(n,e){It(e,!0);let t=Mt(e,"value",3,0),i=Mt(e,"format",3,l=>Number(l).toLocaleString("en-US")),r,s=null,a="";Yn(()=>{const l=Number(t())||0,c=i()(l);if(!r)return;if(s===null){r.textContent=c,r.setAttribute("aria-label",c),s=l,a=c;return}if(c===a)return;const u=a,f=u.length===c.length;r.style.setProperty("--subtle-dir",l>=s?"1":"-1"),r.setAttribute("aria-label",c),r.classList.remove("is-animating"),r.replaceChildren(),[...c].forEach((h,d)=>{if(f&&u[d]===h){r.append(h);return}const g=document.createElement("span");if(g.className="t-subtle-slot",f){const m=document.createElement("span");m.className="t-subtle-old",m.setAttribute("aria-hidden","true"),m.textContent=u[d],g.appendChild(m)}const x=document.createElement("span");x.className="t-subtle-new",x.textContent=h,g.appendChild(x),r.appendChild(g)}),s=l,a=c,r.offsetHeight,r.classList.add("is-animating")});var o=Mx();Xt(o,l=>r=l,()=>r),oe(n,o),Nt()}var yx=De("<span></span>"),bx=De('<span class="count svelte-1lde95s"><!></span>'),wx=De('<button type="button" class="t-tab svelte-1lde95s" role="tab"><!> <!> <span> </span> <!></button>'),Ex=De('<div class="t-tabs seg svelte-1lde95s" role="tablist"><span class="t-tabs-pill"></span> <!></div>');function Tx(n,e){It(e,!0);let t=Mt(e,"items",19,()=>[]),i,r,s=!1;function a(u){if(!i||!r)return;const f=i.querySelector('.t-tab[aria-selected="true"]')||i.querySelector(".t-tab");if(f)if(u)r.style.transform=`translateX(${f.offsetLeft}px)`,r.style.width=`${f.offsetWidth}px`;else{const h=r.style.transition;r.style.transition="none",r.style.transform=`translateX(${f.offsetLeft}px)`,r.style.width=`${f.offsetWidth}px`,r.offsetWidth,r.style.transition=h}}Yn(()=>{e.value,t().length,a(s),s=!0}),Yn(()=>{if(!i)return;const u=new ResizeObserver(()=>a(s));return u.observe(i),document.fonts?.ready.then(()=>a(!1)),()=>u.disconnect()});var o=Ex(),l=ce(o);Xt(l,u=>r=u,()=>r);var c=X(l,2);gt(c,17,t,u=>u.name,(u,f)=>{var h=wx(),d=ce(h);{var g=R=>{Pf(R,{get icon(){return p(f).icon},size:14})};at(d,R=>{p(f).icon&&R(g)})}var x=X(d,2);{var m=R=>{var w=yx();Je(()=>ot(w,1,`dot ${p(f).dot??""}`,"svelte-1lde95s")),oe(R,w)};at(x,R=>{p(f).dot&&R(m)})}var v=X(x,2),M=nt(v,!0),E=X(v,2);{var S=R=>{var w=bx(),_=ce(w);Sx(_,{get value(){return p(f).count},format:b=>String(b)}),oe(R,w)};at(E,R=>{p(f).count!=null&&R(S)})}Je(()=>{Yt(h,"aria-selected",e.value===p(f).name?"true":"false"),tt(M,p(f).label)}),gn("click",h,()=>e.value!==p(f).name&&e.onchange(p(f).name)),oe(u,h)}),Xt(o,u=>i=u,()=>i),oe(n,o),Nt()}ii(["click"]);function Xr(n){const e=()=>{n.dataset.more=String(n.scrollHeight-n.clientHeight-n.scrollTop>4)},t=new ResizeObserver(e),i=()=>{t.disconnect(),t.observe(n);for(const s of n.children)t.observe(s);e()},r=new MutationObserver(i);return r.observe(n,{childList:!0}),n.addEventListener("scroll",e,{passive:!0}),i(),{destroy(){t.disconnect(),r.disconnect(),n.removeEventListener("scroll",e)}}}function xs(n){const e=t=>{n.scrollWidth<=n.clientWidth||t.deltaX!==0||(t.preventDefault(),n.scrollLeft+=t.deltaY)};return n.addEventListener("wheel",e,{passive:!1}),{destroy:()=>n.removeEventListener("wheel",e)}}var Ax=De('<div class="tabs svelte-1ubhdxk"><!></div>');function ci(n,e){It(e,!0);const t=Re(()=>me.tabs.map(a=>({name:a.index,label:a.label,icon:a.icon})));var i=jt(),r=Lt(i);{var s=a=>{var o=Ax(),l=ce(o);Tx(l,{get items(){return p(t)},get value(){return me.tab},onchange:c=>ur.tab(c)}),on(o,c=>xs?.(c)),oe(a,o)};at(r,a=>{p(t).length>1&&a(s)})}oe(n,i),Nt()}var Rx=De('<div class="haul svelte-1n792u2"></div>'),Cx=De('<span class="left-of svelte-1n792u2"><b class="svelte-1n792u2"> </b><small class="svelte-1n792u2"> </small></span><span class="bar svelte-1n792u2"><i class="svelte-1n792u2"></i></span>',1),Px=De('<div><!> <span class="words svelte-1n792u2"><b class="svelte-1n792u2"> <i> </i></b><small class="svelte-1n792u2"> </small></span> <!> <!></div>'),Lx=De('<button type="button"><span class="turn svelte-1n792u2"><span class="side front svelte-1n792u2"></span><span class="side back svelte-1n792u2"><!></span></span></button>'),Ix=De('<div><div class="left svelte-1n792u2"><div class="air"><!></div> <!> <div class="ranks scroll svelte-1n792u2"><!></div> <!> <div class="pay svelte-1n792u2"><!><!></div> <!> <!></div> <div class="right svelte-1n792u2"><div class="count air svelte-1n792u2"><b class="svelte-1n792u2"> </b><span class="svelte-1n792u2"> </span><!></div> <div class="wall svelte-1n792u2"><div class="grid svelte-1n792u2"></div></div></div></div>');function Nx(n,e){It(e,!0);const t=Re(fu),i=Re(ri),r=Re(tr),s=100;let a=it([]),o=it([]),l=it(new Map),c=it(new Set),u=yi(()=>lu(e.set,me.state)?.left??0);const f=Re(()=>lu(e.set,me.state)??{left:0,of:1}),h=Re(()=>H_(p(f).of,p(f).left,s,p(a))),d=Re(()=>p(h).length>48?10:p(h).length>20?8:5),g=Re(()=>me.phase==="rest"||me.phase==="won");Yn(()=>{p(f).left>u&&Pe(a,[]),u=p(f).left}),Yn(()=>{const W=Math.min(Vn.count,p(t)),V=p(h).map((J,q)=>J?-1:q).filter(J=>J>=0);me.phase==="rest"&&yi(()=>{const J=p(o).filter(B=>V.includes(B)).slice(-W),q=V.filter(B=>!J.includes(B));for(;J.length<W&&q.length>0;)J.push(q.splice(Math.floor(Math.random()*q.length),1)[0]);(J.length!==p(o).length||J.some((B,$)=>B!==p(o)[$]))&&Pe(o,J)})});function x(W){if(!(me.phase!=="rest"||p(h)[W]||p(t)<1||Sa())){if(p(o).includes(W)){if(p(o).length===1)return;Pe(o,p(o).filter(V=>V!==W))}else Pe(o,Vn.count<p(t)&&Vn.count>1?[...p(o),W]:[...p(o).slice(1),W]);Vn.count=Math.max(1,p(o).length)}}async function m({results:W,run:V,sound:J}){const q=W.filter(T=>!T.last),B=p(h).map((T,N)=>T?-1:N).filter(T=>T>=0&&!p(o).includes(T));let $=p(o).filter(T=>!p(h)[T]);for(;$.length<q.length&&B.length>0;)$=[...$,B.splice(Math.floor(Math.random()*B.length),1)[0]];$=$.slice(0,q.length),Pe(o,$),Pe(l,new Map($.map((T,N)=>[T,q[N]]))),await V.wait(200);for(const T of $)Pe(c,new Set([...p(c),T])),J("flip"),await V.wait($.length>5?130:260);await V.wait(900),Pe(a,[...p(a),...$])}Yn(()=>{p(g)&&(Pe(l,new Map),Pe(c,new Set))});var v={play:m},M=Ix();let E;var S=ce(M),R=ce(S),w=ce(R);oi(w,{get set(){return e.set}});var _=X(R,2);ci(_,{});var b=X(_,2),U=ce(b);{var C=W=>{var V=Rx();gt(V,21,()=>p(r),hn,(J,q)=>{{let B=Re(()=>p(r).length>6?98:134);Oi(J,{get row(){return p(q)},get size(){return p(B)}})}}),oe(W,V)},I=W=>{var V=jt(),J=Lt(V);gt(J,17,()=>p(i),q=>q.id,(q,B)=>{var $=Px();let T;var N=ce($);Zn(N,{get prize(){return p(B).prize},size:62});var Q=X(N,2),Z=ce(Q),ee=ce(Z),pe=X(ee);let ae;var ye=nt(pe,!0),he=X(Z),le=nt(he,!0),L=X(Q,2);ya(L,{get g(){return p(B)}});var Oe=X(L,2);{var Ne=Ce=>{var Me=Cx(),Ue=Lt(Me),ke=ce(Ue),$e=nt(ke,!0),P=X(ke),y=nt(P),te=X(Ue),Ae=nt(te);Je((Ee,ze)=>{tt($e,Ee),tt(y,`/ ${ze??""}`),Et(Ae,`transform:scaleX(${(p(B).left??0)/p(B).stock})`)},[()=>Ys(p(B).left??0),()=>Ys(p(B).stock)]),oe(Ce,Me)};at(Oe,Ce=>{!p(B).kind&&p(B).stock&&Ce(Ne)})}Je(Ce=>{T=ot($,1,"rank pane svelte-1n792u2",null,T,{gone:p(B).gone}),Et($,`--own:${p(B).tone??""}`),tt(ee,`${p(B).prize.label??""} `),ae=ot(pe,1,"svelte-1n792u2",null,ae,{money:p(B).prize.kind==="account"}),tt(ye,p(B).amount),tt(le,Ce)},[()=>p(B).kind?p(B).note:p(B).gone?ut("gone"):p(B).note]),oe(q,$)}),oe(W,V)},z=Re(()=>!Pn());at(U,W=>{p(r).length>0?W(C):p(z)&&W(I,1)})}on(b,W=>Xr?.(W));var D=X(b,2);Ei(D,{});var G=X(D,2),k=ce(G);bi(k,{});var se=X(k);wi(se,{});var H=X(G,2);li(H,{});var ne=X(H,2);ai(ne,{size:54,wide:200});var j=X(S,2),fe=ce(j),ie=ce(fe),_e=nt(ie,!0),Se=X(ie),O=nt(Se,!0),re=X(Se);si(re,{});var ge=X(fe,2),xe=ce(ge);return gt(xe,21,()=>p(h),hn,(W,V,J)=>{const q=Re(()=>p(l).get(J));var B=Lx();let $;var T=ce(B),N=ce(T);N.textContent=J+1;var Q=X(N),Z=ce(Q);{var ee=ae=>{{let ye=Re(()=>p(d)>8?46:64);Zn(ae,{get prize(){return p(q).prize},get size(){return p(ye)}})}},pe=Re(()=>p(q)&&p(c).has(J));at(Z,ae=>{p(pe)&&ae(ee)})}Je((ae,ye,he,le,L)=>{$=ot(B,1,"ticket svelte-1n792u2",null,$,{gone:p(V),on:ae,turned:ye}),B.disabled=p(V)||me.phase!=="rest",Et(B,`--tone:${he??""};--n:${le??""}`),Yt(B,"aria-label",L)},[()=>p(o).includes(J)&&!p(V),()=>p(c).has(J),()=>p(q)?_n(p(q).prize):"var(--accent)",()=>J%p(d)+Math.floor(J/p(d)),()=>String(J+1)]),gn("click",B,()=>x(J)),oe(W,B)}),Je((W,V,J)=>{E=ot(M,1,"board dim svelte-1n792u2",null,E,{live:me.phase==="rest"}),tt(_e,W),tt(O,V),Et(xe,`--cols:${p(d)??""};--rows:${J??""}`)},[()=>Sn(ut("left_total"),Ys(p(f).left),Ys(p(f).of)),()=>ut("ticket_hint"),()=>Math.ceil(p(h).length/p(d))]),oe(n,M),Nt(v)}ii(["click"]);const nm="cubic-bezier(0.22, 1, 0.36, 1)",If="cubic-bezier(0.12, 0.6, 0.14, 1)",im="cubic-bezier(0.45, 0, 0.55, 1)";function Dx(n=1){const e=new Set,t=new Set,i=new Set,r=new Set;let s=la();const a=Math.max(.1,Number(n)||1);function o(d,g,{duration:x=250,easing:m=nm,delay:v=0,onframe:M}={}){if(!d)return Promise.resolve();const E=d.animate(g,{duration:s?0:x/a,delay:s?0:v/a,easing:m,fill:"both"});e.add(E);let S=0;const R=()=>{M(d),S=requestAnimationFrame(R)};return M&&!s&&(S=requestAnimationFrame(R)),E.finished.catch(()=>{}).then(()=>{cancelAnimationFrame(S),e.delete(E),d.isConnected&&(E.commitStyles(),E.cancel())})}function l(d,{duration:g=600,ease:x=Ql,delay:m=0}={}){return s?Promise.resolve(d(1)):new Promise(v=>{const M=performance.now()+m/a,E={finish(){cancelAnimationFrame(E.frame),r.delete(E),d(1),v()}},S=R=>{const w=(R-M)/(g/a);if(w>=1)return E.finish();w>=0&&d(x(w)),E.frame=requestAnimationFrame(S)};E.frame=requestAnimationFrame(S),r.add(E)})}function c(d){return s?Promise.resolve():new Promise(g=>{const x={resolve:g};x.id=setTimeout(()=>{t.delete(x),g()},d/a),t.add(x)})}function u(){return s?Promise.resolve():new Promise(d=>i.add(d))}function f(){for(const d of i)d();i.clear()}function h(){s=!0;for(const d of e)d.finish();for(const d of[...r])d.finish();for(const d of t)clearTimeout(d.id),d.resolve();t.clear(),f()}return{move:o,tween:l,wait:c,hold:u,release:f,skip:h}}function rm(n,e=70){let t=null,i=0;return r=>{if(r===t)return;const s=t===null;t=r;const a=performance.now();s||a-i<e||(i=a,n("tick"))}}function sm(n){return new DOMMatrix(getComputedStyle(n).transform)}var Ux=De('<img alt="" draggable="false" class="svelte-16d2egp"/>'),Fx=ft('<svg viewBox="0 0 400 380" aria-hidden="true" class="svelte-16d2egp"><defs><linearGradient id="bx-side" x1="0" x2="1"><stop offset="0" stop-color="#1c2436"></stop><stop offset="0.42" stop-color="#303c57"></stop><stop offset="1" stop-color="#121826"></stop></linearGradient><linearGradient id="bx-lid" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#46557a"></stop><stop offset="1" stop-color="#26304a"></stop></linearGradient><linearGradient id="bx-band" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4fcaff"></stop><stop offset="1" stop-color="#0788c6"></stop></linearGradient></defs><path d="M64 168h272l-14 170a16 16 0 0 1-16 14H94a16 16 0 0 1-16-14z" fill="url(#bx-side)"></path><path d="M64 168h272l-2 22H66z" fill="#000" opacity="0.4"></path><path d="M178 168h44v184h-44z" fill="url(#bx-band)"></path><path d="M178 168h44v22h-44z" fill="#000" opacity="0.35"></path><g class="lid svelte-16d2egp"><rect x="48" y="112" width="304" height="60" rx="10" fill="url(#bx-lid)"></rect><rect x="58" y="112" width="284" height="2" fill="#fff" opacity="0.3"></rect><rect x="174" y="112" width="52" height="60" fill="url(#bx-band)"></rect><path d="M200 112c-20-52-76-66-88-40-10 24 34 40 88 40zM200 112c20-52 76-66 88-40 10 24-34 40-88 40z" fill="none" stroke="#0aaffb" stroke-width="13" stroke-linejoin="round"></path><circle cx="200" cy="108" r="13" fill="#7fd8ff"></circle></g></svg>'),Ox=De('<span class="glow svelte-16d2egp"></span>'),zx=De('<div role="presentation"><!> <!></div>'),Bx=De('<div role="presentation"><div class="heart svelte-16d2egp"><span class="light svelte-16d2egp"></span> <div class="whole svelte-16d2egp"><!></div> <!></div> <div class="low air svelte-16d2egp"><!> <!> <!> <!> <!> <!> <!></div> <div class="say air svelte-16d2egp"><!></div></div>');function Ph(n,e){It(e,!0);let t=it(void 0),i=it(void 0),r=it(void 0),s=it("var(--accent)"),a=it(!1),o=it(0),l=it(null),c=null;const u=Re(ri),f=Re(tr),h=Re(()=>_i()?p(f).map((Se,O)=>({id:`w${O}`,prize:Se.prize,row:Se,big:Wr(Se.prize),tone:_n(Se.prize)})):Pn()?[]:p(u)),d=Re(()=>360/Math.max(1,p(h).length)),g=Re(()=>_i()&&p(h).length<=5);function x(Se){if(p(g)){const ge=(Se-(p(h).length-1)/2)*232,xe=-262+Math.abs(Se-(p(h).length-1)/2)**2*26;return`--x:${ge};--y:${xe};--k:1;--dim:1;z-index:5`}const O=(Se*p(d)+p(o))*Math.PI/180,re=(Math.cos(O)+1)/2;return`--x:${(Math.sin(O)*640).toFixed(1)};--y:${(-330+re*500).toFixed(1)};--k:${(.72+re*.28).toFixed(3)};--dim:${(.78+re*.22).toFixed(3)};z-index:${re>.5?6:1}`}_a(()=>{let Se=0,O=performance.now();const re=ge=>{const xe=Math.min(60,ge-O);O=ge,!c&&p(l)===null&&!p(g)&&!la()&&Pe(o,(p(o)+xe*(p(a)?.05:.009))%360),Se=requestAnimationFrame(re)};return Se=requestAnimationFrame(re),()=>cancelAnimationFrame(Se)});function m(Se){c&&Pe(o,c.turn+(Se.clientX-c.x)/window.innerWidth*170)}async function v({row:Se,run:O,sound:re}){Pe(s,_n(Se.prize),!0),p(t).style.transform="",p(i)&&(p(i).style.transform=""),p(r).style.opacity="0",Pe(a,!0);for(let ge=0;ge<2;ge++)re("tick"),await O.move(p(t),[{transform:"rotate(0deg)"},{transform:"rotate(-2.5deg)"},{transform:"rotate(2.5deg)"},{transform:"rotate(0deg)"}],{duration:420,easing:im});re("flip"),O.move(p(r),[{opacity:0,transform:"scaleY(0.2)"},{opacity:.75,transform:"scaleY(1)"}],{duration:750}),await O.move(p(i),[{transform:"translate(0px, 0px) rotate(0deg)"},{transform:"translate(180px, 120px) rotate(38deg)"}],{duration:640,easing:nm}),Pe(a,!1)}function M(){p(i)&&(p(i).style.transform=""),p(r).style.opacity="0",Pe(s,"var(--accent)")}var E={play:v,reset:M},S=Bx();Hn("pointermove",Vi,m),Hn("pointerup",Vi,()=>c=null);let R;var w=ce(S),_=ce(w);Xt(_,Se=>Pe(r,Se),()=>p(r));var b=X(_,2),U=ce(b);{var C=Se=>{var O=Ux();Je(()=>Yt(O,"src",e.set.image)),oe(Se,O)},I=Se=>{var O=Fx(),re=X(ce(O),5);Xt(re,ge=>Pe(i,ge),()=>p(i)),oe(Se,O)};at(U,Se=>{e.set.image?Se(C):Se(I,-1)})}Xt(b,Se=>Pe(t,Se),()=>p(t));var z=X(b,2);gt(z,19,()=>p(h),Se=>Se.id,(Se,O,re)=>{var ge=zx();let xe;var W=ce(ge);{var V=$=>{var T=Ox();oe($,T)};at(W,$=>{p(O).big&&$(V)})}var J=X(W,2);{var q=$=>{{let T=Re(()=>p(g)?200:160);Oi($,{get row(){return p(O).row},get size(){return p(T)}})}},B=$=>{Sr($,{get prize(){return p(O).prize},size:160,tall:1.12,get amount(){return p(O).amount},get corner(){return p(O).chance},get note(){return p(O).note},get gone(){return p(O).gone},get lock(){return p(O)}})};at(J,$=>{p(O).row?$(q):$(B,-1)})}Je($=>{xe=ot(ge,1,"float svelte-16d2egp",null,xe,{big:p(O).big}),Et(ge,`${$??""};--own:${p(O).tone??""}`)},[()=>x(p(re))]),Hn("pointerenter",ge,()=>Pe(l,p(O).id,!0)),Hn("pointerleave",ge,()=>Pe(l,null)),oe(Se,ge)});var D=X(w,2),G=ce(D);oi(G,{get set(){return e.set}});var k=X(G,2);ci(k,{});var se=X(k,2);bi(se,{});var H=X(se,2);wi(H,{});var ne=X(H,2);Ei(ne,{});var j=X(ne,2);ai(j,{size:52,wide:190});var fe=X(j,2);si(fe,{});var ie=X(D,2),_e=ce(ie);return li(_e,{}),Je(()=>{R=ot(S,1,"box svelte-16d2egp",null,R,{open:p(a),few:p(g)}),Et(S,`--tone:${p(s)??""}`)}),gn("pointerdown",S,Se=>c={x:Se.clientX,turn:p(o)}),Hn("wheel",S,Se=>Pe(o,p(o)+Se.deltaY*.06)),oe(n,S),Nt(E)}ii(["pointerdown"]);/**
 * @license
 * Copyright 2010-2026 Three.js Authors
 * SPDX-License-Identifier: MIT
 */const Nf="188",kx=0,Lh=1,Gx=2,vl=1,Hx=2,qa=3,Ms=0,Bn=1,jn=2,js=0,Qa=1,Ih=2,Nh=3,Dh=4,am=5,as=100,Vx=101,Wx=102,Xx=103,qx=104,om=200,hu=201,Yx=202,Zx=203,Df=204,lm=205,Jx=206,Kx=207,$x=208,Qx=209,jx=210,eM=211,tM=212,nM=213,iM=214,du=0,pu=1,mu=2,uo=3,vu=4,gu=5,_u=6,xu=7,Uf=0,rM=1,sM=2,mr=0,cm=1,um=2,fm=3,Ff=4,hm=5,dm=6,pm=7,mm=300,qr=301,Ss=302,gl=303,_l=304,Mu=1e3,dr=1001,Su=1002,Qt=1003,pc=1004,Uh=1005,Wn=1006,aM=1007,ca=1008,ei=1009,vm=1010,gm=1011,fo=1012,Of=1013,ji=1014,mi=1015,er=1016,zf=1017,Bf=1018,ua=1020,_m=35902,xm=35899,Mm=1021,Sm=1022,Xi=1023,yr=1026,fr=1027,kf=1028,Gf=1029,ys=1030,Hf=1031,Vf=1033,xl=33776,Ml=33777,Sl=33778,yl=33779,yu=35840,bu=35841,wu=35842,Eu=35843,Tu=36196,Au=37492,Ru=37496,Cu=37488,Pu=37489,Ul=37490,Lu=37491,Iu=37808,Nu=37809,Du=37810,Uu=37811,Fu=37812,Ou=37813,zu=37814,Bu=37815,ku=37816,Gu=37817,Hu=37818,Vu=37819,Wu=37820,Xu=37821,qu=36492,Yu=36494,Zu=36495,Ju=36283,Ku=36284,Fl=36285,$u=36286,oM=3200,Ol=0,lM=1,Fr="",$n="srgb",zl="srgb-linear",Bl="linear",Ot="srgb",mc=7680,cM=519,uM=512,fM=513,hM=514,ym=515,dM=516,pM=517,bm=518,wm=519,Em=35044,Fh="300 es",Di=2e3,ho=2001;function mM(n){for(let e=n.length-1;e>=0;--e)if(n[e]>=65535)return!0;return!1}function kl(n){return document.createElementNS("http://www.w3.org/1999/xhtml",n)}function vM(){const n=kl("canvas");return n.style.display="block",n}const Oh={};function Gl(...n){const e="THREE."+n.shift();console.log(e,...n)}function Tm(n){const e=n[0];if(typeof e=="string"&&e.startsWith("TSL:")){const t=n[1];t&&t.isStackTrace?n[0]+=" "+t.getLocation():n[1]='Stack trace not available. Enable "THREE.Node.captureStackTrace" to capture stack traces.'}return n}function pt(...n){n=Tm(n);const e="THREE."+n.shift();{const t=n[0];t&&t.isStackTrace?console.warn(t.getError(e)):console.warn(e,...n)}}function Ct(...n){n=Tm(n);const e="THREE."+n.shift();{const t=n[0];t&&t.isStackTrace?console.error(t.getError(e)):console.error(e,...n)}}function pr(...n){const e=n.join(" ");e in Oh||(Oh[e]=!0,pt(...n))}function gM(n,e,t){return new Promise(function(i,r){function s(){switch(n.clientWaitSync(e,n.SYNC_FLUSH_COMMANDS_BIT,0)){case n.WAIT_FAILED:r();break;case n.TIMEOUT_EXPIRED:setTimeout(s,t);break;default:i()}}setTimeout(s,t)})}const _M={[du]:du,[mu]:_u,[vu]:vu,[uo]:gu,[pu]:pu,[_u]:mu,[xu]:xu,[gu]:uo};class Es{addEventListener(e,t){this._listeners===void 0&&(this._listeners={});const i=this._listeners;i[e]===void 0&&(i[e]=[]),i[e].indexOf(t)===-1&&i[e].push(t)}hasEventListener(e,t){const i=this._listeners;return i===void 0?!1:i[e]!==void 0&&i[e].indexOf(t)!==-1}removeEventListener(e,t){const i=this._listeners;if(i===void 0)return;const r=i[e];if(r!==void 0){const s=r.indexOf(t);s!==-1&&r.splice(s,1)}}dispatchEvent(e){const t=this._listeners;if(t===void 0)return;const i=t[e.type];if(i!==void 0){e.target=this;const r=i.slice(0);for(let s=0,a=r.length;s<a;s++)r[s].call(this,e);e.target=null}}}const En=["00","01","02","03","04","05","06","07","08","09","0a","0b","0c","0d","0e","0f","10","11","12","13","14","15","16","17","18","19","1a","1b","1c","1d","1e","1f","20","21","22","23","24","25","26","27","28","29","2a","2b","2c","2d","2e","2f","30","31","32","33","34","35","36","37","38","39","3a","3b","3c","3d","3e","3f","40","41","42","43","44","45","46","47","48","49","4a","4b","4c","4d","4e","4f","50","51","52","53","54","55","56","57","58","59","5a","5b","5c","5d","5e","5f","60","61","62","63","64","65","66","67","68","69","6a","6b","6c","6d","6e","6f","70","71","72","73","74","75","76","77","78","79","7a","7b","7c","7d","7e","7f","80","81","82","83","84","85","86","87","88","89","8a","8b","8c","8d","8e","8f","90","91","92","93","94","95","96","97","98","99","9a","9b","9c","9d","9e","9f","a0","a1","a2","a3","a4","a5","a6","a7","a8","a9","aa","ab","ac","ad","ae","af","b0","b1","b2","b3","b4","b5","b6","b7","b8","b9","ba","bb","bc","bd","be","bf","c0","c1","c2","c3","c4","c5","c6","c7","c8","c9","ca","cb","cc","cd","ce","cf","d0","d1","d2","d3","d4","d5","d6","d7","d8","d9","da","db","dc","dd","de","df","e0","e1","e2","e3","e4","e5","e6","e7","e8","e9","ea","eb","ec","ed","ee","ef","f0","f1","f2","f3","f4","f5","f6","f7","f8","f9","fa","fb","fc","fd","fe","ff"],vc=Math.PI/180,Hl=180/Math.PI;function Yr(){const n=Math.random()*4294967295|0,e=Math.random()*4294967295|0,t=Math.random()*4294967295|0,i=Math.random()*4294967295|0;return(En[n&255]+En[n>>8&255]+En[n>>16&255]+En[n>>24&255]+"-"+En[e&255]+En[e>>8&255]+"-"+En[e>>16&15|64]+En[e>>24&255]+"-"+En[t&63|128]+En[t>>8&255]+"-"+En[t>>16&255]+En[t>>24&255]+En[i&255]+En[i>>8&255]+En[i>>16&255]+En[i>>24&255]).toLowerCase()}function yt(n,e,t){return Math.max(e,Math.min(t,n))}function xM(n,e){return(n%e+e)%e}function gc(n,e,t){return(1-t)*n+t*e}function Qu(n){return Math.pow(2,Math.floor(Math.log2(n)))}function jl(n){switch(n.constructor){case Uint32Array:return 4294967295;case Uint16Array:return 65535;case Uint8Array:case Uint8ClampedArray:return 255;case Int32Array:return 2147483647;case Int16Array:return 32767;case Int8Array:return 127;default:return}}function Am(n,e){if(e.constructor===Float32Array||typeof Float16Array<"u"&&e.constructor===Float16Array)return n;const t=jl(e);if(t===void 0)throw new Error("THREE.MathUtils: Invalid component type.");return Math.max(n/t,-1)}function Rm(n,e){if(e.constructor===Float32Array||typeof Float16Array<"u"&&e.constructor===Float16Array)return n;const t=jl(e);if(t===void 0)throw new Error("THREE.MathUtils: Invalid component type.");return Math.round(n*t)}class Ge{static{this.prototype.isVector2=!0}constructor(e=0,t=0){this.x=e,this.y=t}get width(){return this.x}set width(e){this.x=e}get height(){return this.y}set height(e){this.y=e}set(e,t){return this.x=e,this.y=t,this}setScalar(e){return this.x=e,this.y=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;default:throw new Error("THREE.Vector2: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;default:throw new Error("THREE.Vector2: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y)}copy(e){return this.x=e.x,this.y=e.y,this}add(e){return this.x+=e.x,this.y+=e.y,this}addScalar(e){return this.x+=e,this.y+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this}subScalar(e){return this.x-=e,this.y-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this}multiply(e){return this.x*=e.x,this.y*=e.y,this}multiplyScalar(e){return this.x*=e,this.y*=e,this}divide(e){return this.x/=e.x,this.y/=e.y,this}divideScalar(e){return this.multiplyScalar(1/e)}applyMatrix3(e){const t=this.x,i=this.y,r=e.elements;return this.x=r[0]*t+r[3]*i+r[6],this.y=r[1]*t+r[4]*i+r[7],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this}clamp(e,t){return this.x=yt(this.x,e.x,t.x),this.y=yt(this.y,e.y,t.y),this}clampScalar(e,t){return this.x=yt(this.x,e,t),this.y=yt(this.y,e,t),this}clampLength(e,t){const i=this.length();return this.divideScalar(i||1).multiplyScalar(yt(i,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this}negate(){return this.x=-this.x,this.y=-this.y,this}dot(e){return this.x*e.x+this.y*e.y}cross(e){return this.x*e.y-this.y*e.x}lengthSq(){return this.x*this.x+this.y*this.y}length(){return Math.sqrt(this.x*this.x+this.y*this.y)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)}normalize(){return this.divideScalar(this.length()||1)}angle(){return Math.atan2(-this.y,-this.x)+Math.PI}angleTo(e){const t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;const i=this.dot(e)/t;return Math.acos(yt(i,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){const t=this.x-e.x,i=this.y-e.y;return t*t+i*i}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this}lerpVectors(e,t,i){return this.x=e.x+(t.x-e.x)*i,this.y=e.y+(t.y-e.y)*i,this}equals(e){return e.x===this.x&&e.y===this.y}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this}rotateAround(e,t){const i=Math.cos(t),r=Math.sin(t),s=this.x-e.x,a=this.y-e.y;return this.x=s*i-a*r+e.x,this.y=s*r+a*i+e.y,this}random(){return this.x=Math.random(),this.y=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y}}class ba{constructor(e=0,t=0,i=0,r=1){this.isQuaternion=!0,this._x=e,this._y=t,this._z=i,this._w=r}static slerpFlat(e,t,i,r,s,a,o){let l=i[r+0],c=i[r+1],u=i[r+2],f=i[r+3],h=s[a+0],d=s[a+1],g=s[a+2],x=s[a+3];if(f!==x||l!==h||c!==d||u!==g){let m=l*h+c*d+u*g+f*x;m<0&&(h=-h,d=-d,g=-g,x=-x,m=-m);let v=1-o;if(m<.9995){const M=Math.acos(m),E=Math.sin(M);v=Math.sin(v*M)/E,o=Math.sin(o*M)/E,l=l*v+h*o,c=c*v+d*o,u=u*v+g*o,f=f*v+x*o}else{l=l*v+h*o,c=c*v+d*o,u=u*v+g*o,f=f*v+x*o;const M=1/Math.sqrt(l*l+c*c+u*u+f*f);l*=M,c*=M,u*=M,f*=M}}e[t]=l,e[t+1]=c,e[t+2]=u,e[t+3]=f}static multiplyQuaternionsFlat(e,t,i,r,s,a){const o=i[r],l=i[r+1],c=i[r+2],u=i[r+3],f=s[a],h=s[a+1],d=s[a+2],g=s[a+3];return e[t]=o*g+u*f+l*d-c*h,e[t+1]=l*g+u*h+c*f-o*d,e[t+2]=c*g+u*d+o*h-l*f,e[t+3]=u*g-o*f-l*h-c*d,e}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get w(){return this._w}set w(e){this._w=e,this._onChangeCallback()}set(e,t,i,r){return this._x=e,this._y=t,this._z=i,this._w=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._w)}copy(e){return this._x=e.x,this._y=e.y,this._z=e.z,this._w=e.w,this._onChangeCallback(),this}setFromEuler(e,t=!0){const i=e._x,r=e._y,s=e._z,a=e._order,o=Math.cos,l=Math.sin,c=o(i/2),u=o(r/2),f=o(s/2),h=l(i/2),d=l(r/2),g=l(s/2);switch(a){case"XYZ":this._x=h*u*f+c*d*g,this._y=c*d*f-h*u*g,this._z=c*u*g+h*d*f,this._w=c*u*f-h*d*g;break;case"YXZ":this._x=h*u*f+c*d*g,this._y=c*d*f-h*u*g,this._z=c*u*g-h*d*f,this._w=c*u*f+h*d*g;break;case"ZXY":this._x=h*u*f-c*d*g,this._y=c*d*f+h*u*g,this._z=c*u*g+h*d*f,this._w=c*u*f-h*d*g;break;case"ZYX":this._x=h*u*f-c*d*g,this._y=c*d*f+h*u*g,this._z=c*u*g-h*d*f,this._w=c*u*f+h*d*g;break;case"YZX":this._x=h*u*f+c*d*g,this._y=c*d*f+h*u*g,this._z=c*u*g-h*d*f,this._w=c*u*f-h*d*g;break;case"XZY":this._x=h*u*f-c*d*g,this._y=c*d*f-h*u*g,this._z=c*u*g+h*d*f,this._w=c*u*f+h*d*g;break;default:pt("Quaternion: .setFromEuler() encountered an unknown order: "+a)}return t===!0&&this._onChangeCallback(),this}setFromAxisAngle(e,t){const i=t/2,r=Math.sin(i);return this._x=e.x*r,this._y=e.y*r,this._z=e.z*r,this._w=Math.cos(i),this._onChangeCallback(),this}setFromRotationMatrix(e){const t=e.elements,i=t[0],r=t[4],s=t[8],a=t[1],o=t[5],l=t[9],c=t[2],u=t[6],f=t[10],h=i+o+f;if(h>0){const d=.5/Math.sqrt(h+1);this._w=.25/d,this._x=(u-l)*d,this._y=(s-c)*d,this._z=(a-r)*d}else if(i>o&&i>f){const d=2*Math.sqrt(1+i-o-f);this._w=(u-l)/d,this._x=.25*d,this._y=(r+a)/d,this._z=(s+c)/d}else if(o>f){const d=2*Math.sqrt(1+o-i-f);this._w=(s-c)/d,this._x=(r+a)/d,this._y=.25*d,this._z=(l+u)/d}else{const d=2*Math.sqrt(1+f-i-o);this._w=(a-r)/d,this._x=(s+c)/d,this._y=(l+u)/d,this._z=.25*d}return this._onChangeCallback(),this}setFromUnitVectors(e,t){let i=e.dot(t)+1;return i<1e-8?(i=0,Math.abs(e.x)>Math.abs(e.z)?(this._x=-e.y,this._y=e.x,this._z=0,this._w=i):(this._x=0,this._y=-e.z,this._z=e.y,this._w=i)):(this._x=e.y*t.z-e.z*t.y,this._y=e.z*t.x-e.x*t.z,this._z=e.x*t.y-e.y*t.x,this._w=i),this.normalize()}angleTo(e){return 2*Math.acos(Math.abs(yt(this.dot(e),-1,1)))}rotateTowards(e,t){const i=this.angleTo(e);if(i===0)return this;const r=Math.min(1,t/i);return this.slerp(e,r),this}identity(){return this.set(0,0,0,1)}invert(){return this.conjugate()}conjugate(){return this._x*=-1,this._y*=-1,this._z*=-1,this._onChangeCallback(),this}dot(e){return this._x*e._x+this._y*e._y+this._z*e._z+this._w*e._w}lengthSq(){return this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w}length(){return Math.sqrt(this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w)}normalize(){let e=this.length();return e===0?(this._x=0,this._y=0,this._z=0,this._w=1):(e=1/e,this._x=this._x*e,this._y=this._y*e,this._z=this._z*e,this._w=this._w*e),this._onChangeCallback(),this}multiply(e){return this.multiplyQuaternions(this,e)}premultiply(e){return this.multiplyQuaternions(e,this)}multiplyQuaternions(e,t){const i=e._x,r=e._y,s=e._z,a=e._w,o=t._x,l=t._y,c=t._z,u=t._w;return this._x=i*u+a*o+r*c-s*l,this._y=r*u+a*l+s*o-i*c,this._z=s*u+a*c+i*l-r*o,this._w=a*u-i*o-r*l-s*c,this._onChangeCallback(),this}slerp(e,t){let i=e._x,r=e._y,s=e._z,a=e._w,o=this.dot(e);o<0&&(i=-i,r=-r,s=-s,a=-a,o=-o);let l=1-t;if(o<.9995){const c=Math.acos(o),u=Math.sin(c);l=Math.sin(l*c)/u,t=Math.sin(t*c)/u,this._x=this._x*l+i*t,this._y=this._y*l+r*t,this._z=this._z*l+s*t,this._w=this._w*l+a*t,this._onChangeCallback()}else this._x=this._x*l+i*t,this._y=this._y*l+r*t,this._z=this._z*l+s*t,this._w=this._w*l+a*t,this.normalize();return this}slerpQuaternions(e,t,i){return this.copy(e).slerp(t,i)}random(){const e=2*Math.PI*Math.random(),t=2*Math.PI*Math.random(),i=Math.random(),r=Math.sqrt(1-i),s=Math.sqrt(i);return this.set(r*Math.sin(e),r*Math.cos(e),s*Math.sin(t),s*Math.cos(t))}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._w===this._w}fromArray(e,t=0){return this._x=e[t],this._y=e[t+1],this._z=e[t+2],this._w=e[t+3],this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._w,e}fromBufferAttribute(e,t){return this._x=e.getX(t),this._y=e.getY(t),this._z=e.getZ(t),this._w=e.getW(t),this._onChangeCallback(),this}toJSON(){return this.toArray()}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._w}}class K{static{this.prototype.isVector3=!0}constructor(e=0,t=0,i=0){this.x=e,this.y=t,this.z=i}set(e,t,i){return i===void 0&&(i=this.z),this.x=e,this.y=t,this.z=i,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;default:throw new Error("THREE.Vector3: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;default:throw new Error("THREE.Vector3: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this}multiplyVectors(e,t){return this.x=e.x*t.x,this.y=e.y*t.y,this.z=e.z*t.z,this}applyEuler(e){return this.applyQuaternion(zh.setFromEuler(e))}applyAxisAngle(e,t){return this.applyQuaternion(zh.setFromAxisAngle(e,t))}applyMatrix3(e){const t=this.x,i=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[3]*i+s[6]*r,this.y=s[1]*t+s[4]*i+s[7]*r,this.z=s[2]*t+s[5]*i+s[8]*r,this}applyNormalMatrix(e){return this.applyMatrix3(e).normalize()}applyMatrix4(e){const t=this.x,i=this.y,r=this.z,s=e.elements,a=1/(s[3]*t+s[7]*i+s[11]*r+s[15]);return this.x=(s[0]*t+s[4]*i+s[8]*r+s[12])*a,this.y=(s[1]*t+s[5]*i+s[9]*r+s[13])*a,this.z=(s[2]*t+s[6]*i+s[10]*r+s[14])*a,this}applyQuaternion(e){const t=this.x,i=this.y,r=this.z,s=e.x,a=e.y,o=e.z,l=e.w,c=2*(a*r-o*i),u=2*(o*t-s*r),f=2*(s*i-a*t);return this.x=t+l*c+a*f-o*u,this.y=i+l*u+o*c-s*f,this.z=r+l*f+s*u-a*c,this}project(e){return this.applyMatrix4(e.matrixWorldInverse).applyMatrix4(e.projectionMatrix)}unproject(e){return this.applyMatrix4(e.projectionMatrixInverse).applyMatrix4(e.matrixWorld)}transformDirection(e){const t=this.x,i=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[4]*i+s[8]*r,this.y=s[1]*t+s[5]*i+s[9]*r,this.z=s[2]*t+s[6]*i+s[10]*r,this.normalize()}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this}divideScalar(e){return this.multiplyScalar(1/e)}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this}clamp(e,t){return this.x=yt(this.x,e.x,t.x),this.y=yt(this.y,e.y,t.y),this.z=yt(this.z,e.z,t.z),this}clampScalar(e,t){return this.x=yt(this.x,e,t),this.y=yt(this.y,e,t),this.z=yt(this.z,e,t),this}clampLength(e,t){const i=this.length();return this.divideScalar(i||1).multiplyScalar(yt(i,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this}lerpVectors(e,t,i){return this.x=e.x+(t.x-e.x)*i,this.y=e.y+(t.y-e.y)*i,this.z=e.z+(t.z-e.z)*i,this}cross(e){return this.crossVectors(this,e)}crossVectors(e,t){const i=e.x,r=e.y,s=e.z,a=t.x,o=t.y,l=t.z;return this.x=r*l-s*o,this.y=s*a-i*l,this.z=i*o-r*a,this}projectOnVector(e){const t=e.lengthSq();if(t===0)return this.set(0,0,0);const i=e.dot(this)/t;return this.copy(e).multiplyScalar(i)}projectOnPlane(e){return _c.copy(this).projectOnVector(e),this.sub(_c)}reflect(e){return this.sub(_c.copy(e).multiplyScalar(2*this.dot(e)))}angleTo(e){const t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;const i=this.dot(e)/t;return Math.acos(yt(i,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){const t=this.x-e.x,i=this.y-e.y,r=this.z-e.z;return t*t+i*i+r*r}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)+Math.abs(this.z-e.z)}setFromSpherical(e){return this.setFromSphericalCoords(e.radius,e.phi,e.theta)}setFromSphericalCoords(e,t,i){const r=Math.sin(t)*e;return this.x=r*Math.sin(i),this.y=Math.cos(t)*e,this.z=r*Math.cos(i),this}setFromCylindrical(e){return this.setFromCylindricalCoords(e.radius,e.theta,e.y)}setFromCylindricalCoords(e,t,i){return this.x=e*Math.sin(t),this.y=i,this.z=e*Math.cos(t),this}setFromMatrixPosition(e){const t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this}setFromMatrixScale(e){const t=this.setFromMatrixColumn(e,0).length(),i=this.setFromMatrixColumn(e,1).length(),r=this.setFromMatrixColumn(e,2).length();return this.x=t,this.y=i,this.z=r,this}setFromMatrixColumn(e,t){return this.fromArray(e.elements,t*4)}setFromMatrix3Column(e,t){return this.fromArray(e.elements,t*3)}setFromEuler(e){return this.x=e._x,this.y=e._y,this.z=e._z,this}setFromColor(e){return this.x=e.r,this.y=e.g,this.z=e.b,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this}randomDirection(){const e=Math.random()*Math.PI*2,t=Math.random()*2-1,i=Math.sqrt(1-t*t);return this.x=i*Math.cos(e),this.y=t,this.z=i*Math.sin(e),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z}}const _c=new K,zh=new ba;class mt{static{this.prototype.isMatrix3=!0}constructor(e,t,i,r,s,a,o,l,c){this.elements=[1,0,0,0,1,0,0,0,1],e!==void 0&&this.set(e,t,i,r,s,a,o,l,c)}set(e,t,i,r,s,a,o,l,c){const u=this.elements;return u[0]=e,u[1]=r,u[2]=o,u[3]=t,u[4]=s,u[5]=l,u[6]=i,u[7]=a,u[8]=c,this}identity(){return this.set(1,0,0,0,1,0,0,0,1),this}copy(e){const t=this.elements,i=e.elements;return t[0]=i[0],t[1]=i[1],t[2]=i[2],t[3]=i[3],t[4]=i[4],t[5]=i[5],t[6]=i[6],t[7]=i[7],t[8]=i[8],this}extractBasis(e,t,i){return e.setFromMatrix3Column(this,0),t.setFromMatrix3Column(this,1),i.setFromMatrix3Column(this,2),this}setFromMatrix4(e){const t=e.elements;return this.set(t[0],t[4],t[8],t[1],t[5],t[9],t[2],t[6],t[10]),this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){const i=e.elements,r=t.elements,s=this.elements,a=i[0],o=i[3],l=i[6],c=i[1],u=i[4],f=i[7],h=i[2],d=i[5],g=i[8],x=r[0],m=r[3],v=r[6],M=r[1],E=r[4],S=r[7],R=r[2],w=r[5],_=r[8];return s[0]=a*x+o*M+l*R,s[3]=a*m+o*E+l*w,s[6]=a*v+o*S+l*_,s[1]=c*x+u*M+f*R,s[4]=c*m+u*E+f*w,s[7]=c*v+u*S+f*_,s[2]=h*x+d*M+g*R,s[5]=h*m+d*E+g*w,s[8]=h*v+d*S+g*_,this}multiplyScalar(e){const t=this.elements;return t[0]*=e,t[3]*=e,t[6]*=e,t[1]*=e,t[4]*=e,t[7]*=e,t[2]*=e,t[5]*=e,t[8]*=e,this}determinant(){const e=this.elements,t=e[0],i=e[1],r=e[2],s=e[3],a=e[4],o=e[5],l=e[6],c=e[7],u=e[8];return t*a*u-t*o*c-i*s*u+i*o*l+r*s*c-r*a*l}invert(){const e=this.elements,t=e[0],i=e[1],r=e[2],s=e[3],a=e[4],o=e[5],l=e[6],c=e[7],u=e[8],f=u*a-o*c,h=o*l-u*s,d=c*s-a*l,g=t*f+i*h+r*d;if(g===0)return this.set(0,0,0,0,0,0,0,0,0);const x=1/g;return e[0]=f*x,e[1]=(r*c-u*i)*x,e[2]=(o*i-r*a)*x,e[3]=h*x,e[4]=(u*t-r*l)*x,e[5]=(r*s-o*t)*x,e[6]=d*x,e[7]=(i*l-c*t)*x,e[8]=(a*t-i*s)*x,this}transpose(){let e;const t=this.elements;return e=t[1],t[1]=t[3],t[3]=e,e=t[2],t[2]=t[6],t[6]=e,e=t[5],t[5]=t[7],t[7]=e,this}getNormalMatrix(e){return this.setFromMatrix4(e).invert().transpose()}transposeIntoArray(e){const t=this.elements;return e[0]=t[0],e[1]=t[3],e[2]=t[6],e[3]=t[1],e[4]=t[4],e[5]=t[7],e[6]=t[2],e[7]=t[5],e[8]=t[8],this}setUvTransform(e,t,i,r,s,a,o){const l=Math.cos(s),c=Math.sin(s);return this.set(i*l,i*c,-i*(l*a+c*o)+a+e,-r*c,r*l,-r*(-c*a+l*o)+o+t,0,0,1),this}scale(e,t){return pr("Matrix3: .scale() is deprecated. Use .makeScale() instead."),this.premultiply(xc.makeScale(e,t)),this}rotate(e){return pr("Matrix3: .rotate() is deprecated. Use .makeRotation() instead."),this.premultiply(xc.makeRotation(-e)),this}translate(e,t){return pr("Matrix3: .translate() is deprecated. Use .makeTranslation() instead."),this.premultiply(xc.makeTranslation(e,t)),this}makeTranslation(e,t){return e.isVector2?this.set(1,0,e.x,0,1,e.y,0,0,1):this.set(1,0,e,0,1,t,0,0,1),this}makeRotation(e){const t=Math.cos(e),i=Math.sin(e);return this.set(t,-i,0,i,t,0,0,0,1),this}makeScale(e,t){return this.set(e,0,0,0,t,0,0,0,1),this}equals(e){const t=this.elements,i=e.elements;for(let r=0;r<9;r++)if(t[r]!==i[r])return!1;return!0}fromArray(e,t=0){for(let i=0;i<9;i++)this.elements[i]=e[i+t];return this}toArray(e=[],t=0){const i=this.elements;return e[t]=i[0],e[t+1]=i[1],e[t+2]=i[2],e[t+3]=i[3],e[t+4]=i[4],e[t+5]=i[5],e[t+6]=i[6],e[t+7]=i[7],e[t+8]=i[8],e}clone(){return new this.constructor().fromArray(this.elements)}}const xc=new mt,Bh=new mt().set(.4123908,.3575843,.1804808,.212639,.7151687,.0721923,.0193308,.1191948,.9505322),kh=new mt().set(3.2409699,-1.5373832,-.4986108,-.9692436,1.8759675,.0415551,.0556301,-.203977,1.0569715);function MM(){const n={enabled:!0,workingColorSpace:zl,spaces:{},convert:function(r,s,a){return this.enabled===!1||s===a||!s||!a||(this.spaces[s].transfer===Ot&&(r.r=vr(r.r),r.g=vr(r.g),r.b=vr(r.b)),this.spaces[s].primaries!==this.spaces[a].primaries&&(r.applyMatrix3(this.spaces[s].toXYZ),r.applyMatrix3(this.spaces[a].fromXYZ)),this.spaces[a].transfer===Ot&&(r.r=ea(r.r),r.g=ea(r.g),r.b=ea(r.b))),r},workingToColorSpace:function(r,s){return this.convert(r,this.workingColorSpace,s)},colorSpaceToWorking:function(r,s){return this.convert(r,s,this.workingColorSpace)},getPrimaries:function(r){return this.spaces[r].primaries},getTransfer:function(r){return r===Fr?Bl:this.spaces[r].transfer},getToneMappingMode:function(r){return this.spaces[r].outputColorSpaceConfig.toneMappingMode||"standard"},getLuminanceCoefficients:function(r,s=this.workingColorSpace){return r.fromArray(this.spaces[s].luminanceCoefficients)},define:function(r){Object.assign(this.spaces,r)},_getMatrix:function(r,s,a){return r.copy(this.spaces[a].fromXYZ).multiply(this.spaces[s].toXYZ)},_getDrawingBufferColorSpace:function(r){return this.spaces[r].outputColorSpaceConfig.drawingBufferColorSpace},_getUnpackColorSpace:function(r=this.workingColorSpace){return this.spaces[r].workingColorSpaceConfig.unpackColorSpace}},e=[.64,.33,.3,.6,.15,.06],t=[.2126,.7152,.0722],i=[.3127,.329];return n.define({[zl]:{primaries:e,whitePoint:i,transfer:Bl,toXYZ:Bh,fromXYZ:kh,luminanceCoefficients:t,workingColorSpaceConfig:{unpackColorSpace:$n},outputColorSpaceConfig:{drawingBufferColorSpace:$n}},[$n]:{primaries:e,whitePoint:i,transfer:Ot,toXYZ:Bh,fromXYZ:kh,luminanceCoefficients:t,outputColorSpaceConfig:{drawingBufferColorSpace:$n}}}),n}const Tt=MM();function vr(n){return n<.04045?n*.0773993808:Math.pow(n*.9478672986+.0521327014,2.4)}function ea(n){return n<.0031308?n*12.92:1.055*Math.pow(n,.41666)-.055}let Rs;class SM{static getDataURL(e,t="image/png"){if(/^data:/i.test(e.src)||typeof HTMLCanvasElement>"u")return e.src;let i;if(e instanceof HTMLCanvasElement)i=e;else{Rs===void 0&&(Rs=kl("canvas")),Rs.width=e.width,Rs.height=e.height;const r=Rs.getContext("2d");e instanceof ImageData?r.putImageData(e,0,0):r.drawImage(e,0,0,e.width,e.height),i=Rs}return i.toDataURL(t)}static sRGBToLinear(e){if(typeof HTMLImageElement<"u"&&e instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&e instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&e instanceof ImageBitmap){const t=kl("canvas");t.width=e.width,t.height=e.height;const i=t.getContext("2d");i.drawImage(e,0,0,e.width,e.height);const r=i.getImageData(0,0,e.width,e.height),s=r.data;for(let a=0;a<s.length;a++)s[a]=vr(s[a]/255)*255;return i.putImageData(r,0,0),t}else if(e.data){const t=e.data.slice(0);for(let i=0;i<t.length;i++)t instanceof Uint8Array||t instanceof Uint8ClampedArray?t[i]=Math.floor(vr(t[i]/255)*255):t[i]=vr(t[i]);return{data:t,width:e.width,height:e.height}}else return pt("ImageUtils.sRGBToLinear(): Unsupported image type. No color space conversion applied."),e}}let yM=0;class Wf{constructor(e=null){this.isTextureSource=!0,Object.defineProperty(this,"id",{value:yM++}),this.uuid=Yr(),this.data=e,this.dataReady=!0,this.version=0}getSize(e){const t=this.data;return typeof HTMLVideoElement<"u"&&t instanceof HTMLVideoElement?e.set(t.videoWidth,t.videoHeight,0):typeof VideoFrame<"u"&&t instanceof VideoFrame?e.set(t.displayWidth,t.displayHeight,0):t!==null?e.set(t.width||0,t.height||0,t.depth||0):e.set(0,0,0),e}set needsUpdate(e){e===!0&&this.version++}toJSON(e){const t=e===void 0||typeof e=="string";if(!t&&e.images[this.uuid]!==void 0)return e.images[this.uuid];const i={uuid:this.uuid,url:""},r=this.data;if(r!==null){let s;if(Array.isArray(r)){s=[];for(let a=0,o=r.length;a<o;a++)r[a].isDataTexture?s.push(Mc(r[a].image)):s.push(Mc(r[a]))}else s=Mc(r);i.url=s}return t||(e.images[this.uuid]=i),i}}function Mc(n){return typeof HTMLImageElement<"u"&&n instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&n instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&n instanceof ImageBitmap?SM.getDataURL(n):n.data?{data:Array.from(n.data),width:n.width,height:n.height,type:n.data.constructor.name}:(pt("Texture: Unable to serialize Texture."),{})}let bM=0;const Sc=new K;class Ln extends Es{constructor(e=Ln.DEFAULT_IMAGE,t=Ln.DEFAULT_MAPPING,i=dr,r=dr,s=Wn,a=ca,o=Xi,l=ei,c=Ln.DEFAULT_ANISOTROPY,u=Fr){super(),this.isTexture=!0,Object.defineProperty(this,"id",{value:bM++}),this.uuid=Yr(),this.name="",this.source=new Wf(e),this.mipmaps=[],this.mapping=t,this.channel=0,this.wrapS=i,this.wrapT=r,this.magFilter=s,this.minFilter=a,this.anisotropy=c,this.format=o,this.internalFormat=null,this.type=l,this.offset=new Ge(0,0),this.repeat=new Ge(1,1),this.center=new Ge(0,0),this.rotation=0,this.matrixAutoUpdate=!0,this.matrix=new mt,this.generateMipmaps=!0,this.mipmapsAutoUpdate=!0,this.premultiplyAlpha=!1,this.flipY=!0,this.unpackAlignment=4,this.colorSpace=u,this.userData={},this.updateRanges=[],this.version=0,this.onUpdate=null,this.renderTarget=null,this.isRenderTargetTexture=!1,this.isArrayTexture=!!(e&&e.depth&&e.depth>1),this.pmremVersion=0,this.isPMREMTexture=!1,this.normalized=!1}get width(){return this.source.getSize(Sc).x}get height(){return this.source.getSize(Sc).y}get depth(){return this.source.getSize(Sc).z}get image(){return this.source.data}set image(e){this.source.data=e}updateMatrix(){this.matrix.setUvTransform(this.offset.x,this.offset.y,this.repeat.x,this.repeat.y,this.rotation,this.center.x,this.center.y)}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}clone(){return new this.constructor().copy(this)}copy(e){return this.name=e.name,this.source=e.source,this.mipmaps=e.mipmaps.slice(0),this.mapping=e.mapping,this.channel=e.channel,this.wrapS=e.wrapS,this.wrapT=e.wrapT,this.magFilter=e.magFilter,this.minFilter=e.minFilter,this.anisotropy=e.anisotropy,this.format=e.format,this.internalFormat=e.internalFormat,this.type=e.type,this.normalized=e.normalized,this.offset.copy(e.offset),this.repeat.copy(e.repeat),this.center.copy(e.center),this.rotation=e.rotation,this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrix.copy(e.matrix),this.generateMipmaps=e.generateMipmaps,this.mipmapsAutoUpdate=e.mipmapsAutoUpdate,this.premultiplyAlpha=e.premultiplyAlpha,this.flipY=e.flipY,this.unpackAlignment=e.unpackAlignment,this.colorSpace=e.colorSpace,this.renderTarget=e.renderTarget,this.isRenderTargetTexture=e.isRenderTargetTexture,this.isPMREMTexture=e.isPMREMTexture,this.isArrayTexture=e.isArrayTexture,this.userData=JSON.parse(JSON.stringify(e.userData)),this.needsUpdate=!0,this}setValues(e){for(const t in e){const i=e[t];if(i===void 0){pt(`Texture.setValues(): parameter '${t}' has value of undefined.`);continue}const r=this[t];if(r===void 0){pt(`Texture.setValues(): property '${t}' does not exist.`);continue}r&&i&&r.isVector2&&i.isVector2||r&&i&&r.isVector3&&i.isVector3||r&&i&&r.isMatrix3&&i.isMatrix3?r.copy(i):this[t]=i}}toJSON(e){const t=e===void 0||typeof e=="string";if(!t&&e.textures[this.uuid]!==void 0)return e.textures[this.uuid];const i={metadata:{version:4.7,type:"Texture",generator:"Texture.toJSON"},uuid:this.uuid,name:this.name,image:this.source.toJSON(e).uuid,mapping:this.mapping,channel:this.channel,repeat:[this.repeat.x,this.repeat.y],offset:[this.offset.x,this.offset.y],center:[this.center.x,this.center.y],rotation:this.rotation,wrap:[this.wrapS,this.wrapT],format:this.format,internalFormat:this.internalFormat,type:this.type,normalized:this.normalized,colorSpace:this.colorSpace,minFilter:this.minFilter,magFilter:this.magFilter,anisotropy:this.anisotropy,flipY:this.flipY,generateMipmaps:this.generateMipmaps,mipmapsAutoUpdate:this.mipmapsAutoUpdate,premultiplyAlpha:this.premultiplyAlpha,unpackAlignment:this.unpackAlignment};return Object.keys(this.userData).length>0&&(i.userData=this.userData),t||(e.textures[this.uuid]=i),i}dispose(){this.dispatchEvent({type:"dispose"})}transformUv(e){if(this.mapping!==mm)return e;if(e.applyMatrix3(this.matrix),e.x<0||e.x>1)switch(this.wrapS){case Mu:e.x=e.x-Math.floor(e.x);break;case dr:e.x=e.x<0?0:1;break;case Su:Math.abs(Math.floor(e.x)%2)===1?e.x=Math.ceil(e.x)-e.x:e.x=e.x-Math.floor(e.x);break}if(e.y<0||e.y>1)switch(this.wrapT){case Mu:e.y=e.y-Math.floor(e.y);break;case dr:e.y=e.y<0?0:1;break;case Su:Math.abs(Math.floor(e.y)%2)===1?e.y=Math.ceil(e.y)-e.y:e.y=e.y-Math.floor(e.y);break}return this.flipY&&(e.y=1-e.y),e}set needsUpdate(e){e===!0&&(this.version++,this.source.needsUpdate=!0)}set needsPMREMUpdate(e){e===!0&&this.pmremVersion++}}Ln.DEFAULT_IMAGE=null;Ln.DEFAULT_MAPPING=mm;Ln.DEFAULT_ANISOTROPY=1;class Zt{static{this.prototype.isVector4=!0}constructor(e=0,t=0,i=0,r=1){this.x=e,this.y=t,this.z=i,this.w=r}get width(){return this.z}set width(e){this.z=e}get height(){return this.w}set height(e){this.w=e}set(e,t,i,r){return this.x=e,this.y=t,this.z=i,this.w=r,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this.w=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setW(e){return this.w=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;case 3:this.w=t;break;default:throw new Error("THREE.Vector4: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;case 3:return this.w;default:throw new Error("THREE.Vector4: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z,this.w)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this.w=e.w!==void 0?e.w:1,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this.w+=e.w,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this.w+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this.w=e.w+t.w,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this.w+=e.w*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this.w-=e.w,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this.w-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this.w=e.w-t.w,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this.w*=e.w,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this.w*=e,this}applyMatrix4(e){const t=this.x,i=this.y,r=this.z,s=this.w,a=e.elements;return this.x=a[0]*t+a[4]*i+a[8]*r+a[12]*s,this.y=a[1]*t+a[5]*i+a[9]*r+a[13]*s,this.z=a[2]*t+a[6]*i+a[10]*r+a[14]*s,this.w=a[3]*t+a[7]*i+a[11]*r+a[15]*s,this}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this.w/=e.w,this}divideScalar(e){return this.multiplyScalar(1/e)}setAxisAngleFromQuaternion(e){const t=yt(e.w,-1,1);this.w=2*Math.acos(t);const i=Math.sqrt(1-t*t);return i<1e-4?(this.x=1,this.y=0,this.z=0):(this.x=e.x/i,this.y=e.y/i,this.z=e.z/i),this}setAxisAngleFromRotationMatrix(e){let t,i,r,s;const l=e.elements,c=l[0],u=l[4],f=l[8],h=l[1],d=l[5],g=l[9],x=l[2],m=l[6],v=l[10];if(Math.abs(u-h)<.01&&Math.abs(f-x)<.01&&Math.abs(g-m)<.01){if(Math.abs(u+h)<.1&&Math.abs(f+x)<.1&&Math.abs(g+m)<.1&&Math.abs(c+d+v-3)<.1)return this.set(1,0,0,0),this;t=Math.PI;const E=(c+1)/2,S=(d+1)/2,R=(v+1)/2,w=(u+h)/4,_=(f+x)/4,b=(g+m)/4;return E>S&&E>R?E<.01?(i=0,r=.707106781,s=.707106781):(i=Math.sqrt(E),r=w/i,s=_/i):S>R?S<.01?(i=.707106781,r=0,s=.707106781):(r=Math.sqrt(S),i=w/r,s=b/r):R<.01?(i=.707106781,r=.707106781,s=0):(s=Math.sqrt(R),i=_/s,r=b/s),this.set(i,r,s,t),this}let M=Math.sqrt((m-g)*(m-g)+(f-x)*(f-x)+(h-u)*(h-u));return Math.abs(M)<.001&&(M=1),this.x=(m-g)/M,this.y=(f-x)/M,this.z=(h-u)/M,this.w=Math.acos((c+d+v-1)/2),this}setFromMatrixPosition(e){const t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this.w=t[15],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this.w=Math.min(this.w,e.w),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this.w=Math.max(this.w,e.w),this}clamp(e,t){return this.x=yt(this.x,e.x,t.x),this.y=yt(this.y,e.y,t.y),this.z=yt(this.z,e.z,t.z),this.w=yt(this.w,e.w,t.w),this}clampScalar(e,t){return this.x=yt(this.x,e,t),this.y=yt(this.y,e,t),this.z=yt(this.z,e,t),this.w=yt(this.w,e,t),this}clampLength(e,t){const i=this.length();return this.divideScalar(i||1).multiplyScalar(yt(i,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this.w=Math.floor(this.w),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this.w=Math.ceil(this.w),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this.w=Math.round(this.w),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this.w=Math.trunc(this.w),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this.w=-this.w,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z+this.w*e.w}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)+Math.abs(this.w)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this.w+=(e.w-this.w)*t,this}lerpVectors(e,t,i){return this.x=e.x+(t.x-e.x)*i,this.y=e.y+(t.y-e.y)*i,this.z=e.z+(t.z-e.z)*i,this.w=e.w+(t.w-e.w)*i,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z&&e.w===this.w}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this.w=e[t+3],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e[t+3]=this.w,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this.w=e.getW(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this.w=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z,yield this.w}}class wM extends Es{constructor(e=1,t=1,i={}){super(),i=Object.assign({generateMipmaps:!1,internalFormat:null,minFilter:Wn,depthBuffer:!0,stencilBuffer:!1,resolveColorBuffer:!0,resolveDepthBuffer:!0,resolveStencilBuffer:!0,storeMultisampledColorBuffer:!0,storeMultisampledDepthBuffer:!0,storeMultisampledStencilBuffer:!0,depthTexture:null,samples:0,count:1,depth:1,multiview:!1,useArrayDepthTexture:!1},i),this.isRenderTarget=!0,this.width=e,this.height=t,this.depth=i.depth,this.scissor=new Zt(0,0,e,t),this.scissorTest=!1,this.viewport=new Zt(0,0,e,t),this.textures=[];const r=i.count;for(let s=0;s<r;s++)this.textures[s]=new Ln({width:e,height:t,depth:i.depth}),this.textures[s].isRenderTargetTexture=!0,this.textures[s].renderTarget=this;this._setTextureOptions(i),this.depthBuffer=i.depthBuffer,this.stencilBuffer=i.stencilBuffer,this.resolveColorBuffer=i.resolveColorBuffer,this.resolveDepthBuffer=i.resolveDepthBuffer,this.resolveStencilBuffer=i.resolveStencilBuffer,this.storeMultisampledColorBuffer=i.storeMultisampledColorBuffer,this.storeMultisampledDepthBuffer=i.storeMultisampledDepthBuffer,this.storeMultisampledStencilBuffer=i.storeMultisampledStencilBuffer,this._depthTexture=null,this.depthTexture=i.depthTexture,this.samples=i.samples,this.multiview=i.multiview,this.useArrayDepthTexture=i.useArrayDepthTexture}_setTextureOptions(e={}){const t={minFilter:Wn,generateMipmaps:!1,flipY:!1,internalFormat:null};e.mapping!==void 0&&(t.mapping=e.mapping),e.wrapS!==void 0&&(t.wrapS=e.wrapS),e.wrapT!==void 0&&(t.wrapT=e.wrapT),e.wrapR!==void 0&&(t.wrapR=e.wrapR),e.magFilter!==void 0&&(t.magFilter=e.magFilter),e.minFilter!==void 0&&(t.minFilter=e.minFilter),e.format!==void 0&&(t.format=e.format),e.type!==void 0&&(t.type=e.type),e.anisotropy!==void 0&&(t.anisotropy=e.anisotropy),e.colorSpace!==void 0&&(t.colorSpace=e.colorSpace),e.flipY!==void 0&&(t.flipY=e.flipY),e.generateMipmaps!==void 0&&(t.generateMipmaps=e.generateMipmaps),e.mipmapsAutoUpdate!==void 0&&(t.mipmapsAutoUpdate=e.mipmapsAutoUpdate),e.internalFormat!==void 0&&(t.internalFormat=e.internalFormat);for(let i=0;i<this.textures.length;i++)this.textures[i].setValues(t)}get texture(){return this.textures[0]}set texture(e){this.textures[0]=e}set depthTexture(e){this._depthTexture!==null&&this._depthTexture.renderTarget===this&&(this._depthTexture.renderTarget=null),e!==null&&e.renderTarget===null&&(e.renderTarget=this),this._depthTexture=e}get depthTexture(){return this._depthTexture}setSize(e,t,i=1){if(this.width!==e||this.height!==t||this.depth!==i){this.width=e,this.height=t,this.depth=i;for(let s=0,a=this.textures.length;s<a;s++){const o=this.textures[s],l=o.images?o.images[0]:o.image;l.width=e,l.height=t,l.depth=i,o.isData3DTexture!==!0&&(o.isArrayTexture=l.depth>1)}const r=this._depthTexture;this.textures.length===0&&r!==null&&r.renderTarget===this&&(r.image.width=e,r.image.height=t,r.image.depth=i),this.dispose()}this.viewport.set(0,0,e,t),this.scissor.set(0,0,e,t)}clone(){return new this.constructor().copy(this)}copy(e){this.width=e.width,this.height=e.height,this.depth=e.depth,this.scissor.copy(e.scissor),this.scissorTest=e.scissorTest,this.viewport.copy(e.viewport),this.textures.length=0;for(let t=0,i=e.textures.length;t<i;t++){this.textures[t]=e.textures[t].clone(),this.textures[t].isRenderTargetTexture=!0,this.textures[t].renderTarget=this;const r=Object.assign({},e.textures[t].image);this.textures[t].source=new Wf(r)}if(this.depthBuffer=e.depthBuffer,this.stencilBuffer=e.stencilBuffer,this.resolveColorBuffer=e.resolveColorBuffer,this.resolveDepthBuffer=e.resolveDepthBuffer,this.resolveStencilBuffer=e.resolveStencilBuffer,this.storeMultisampledColorBuffer=e.storeMultisampledColorBuffer,this.storeMultisampledDepthBuffer=e.storeMultisampledDepthBuffer,this.storeMultisampledStencilBuffer=e.storeMultisampledStencilBuffer,e.depthTexture!==null)if(e.depthTexture.renderTarget===e){const t=e.depthTexture.clone();t.renderTarget=null,this.depthTexture=t}else this.depthTexture=e.depthTexture;else this.depthTexture=null;return this.samples=e.samples,this.multiview=e.multiview,this.useArrayDepthTexture=e.useArrayDepthTexture,this}dispose(){this.dispatchEvent({type:"dispose"})}}class Zi extends wM{constructor(e=1,t=1,i={}){super(e,t,i),this.isWebGLRenderTarget=!0}}class Cm extends Ln{constructor(e=null,t=1,i=1,r=1){super(null),this.isDataArrayTexture=!0,this.image={data:e,width:t,height:i,depth:r},this.magFilter=Qt,this.minFilter=Qt,this.wrapR=dr,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1,this.layerUpdates=new Set}copy(e){return super.copy(e),this.wrapR=e.wrapR,this}addLayerUpdate(e){this.layerUpdates.add(e)}clearLayerUpdates(){this.layerUpdates.clear()}}class EM extends Ln{constructor(e=null,t=1,i=1,r=1){super(null),this.isData3DTexture=!0,this.image={data:e,width:t,height:i,depth:r},this.magFilter=Qt,this.minFilter=Qt,this.wrapR=dr,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}copy(e){return super.copy(e),this.wrapR=e.wrapR,this}}class Ft{static{this.prototype.isMatrix4=!0}constructor(e,t,i,r,s,a,o,l,c,u,f,h,d,g,x,m){this.elements=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],e!==void 0&&this.set(e,t,i,r,s,a,o,l,c,u,f,h,d,g,x,m)}set(e,t,i,r,s,a,o,l,c,u,f,h,d,g,x,m){const v=this.elements;return v[0]=e,v[4]=t,v[8]=i,v[12]=r,v[1]=s,v[5]=a,v[9]=o,v[13]=l,v[2]=c,v[6]=u,v[10]=f,v[14]=h,v[3]=d,v[7]=g,v[11]=x,v[15]=m,this}identity(){return this.set(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1),this}clone(){return new Ft().fromArray(this.elements)}copy(e){const t=this.elements,i=e.elements;return t[0]=i[0],t[1]=i[1],t[2]=i[2],t[3]=i[3],t[4]=i[4],t[5]=i[5],t[6]=i[6],t[7]=i[7],t[8]=i[8],t[9]=i[9],t[10]=i[10],t[11]=i[11],t[12]=i[12],t[13]=i[13],t[14]=i[14],t[15]=i[15],this}copyPosition(e){const t=this.elements,i=e.elements;return t[12]=i[12],t[13]=i[13],t[14]=i[14],this}setFromMatrix3(e){const t=e.elements;return this.set(t[0],t[3],t[6],0,t[1],t[4],t[7],0,t[2],t[5],t[8],0,0,0,0,1),this}extractBasis(e,t,i){return this.determinantAffine()===0?(e.set(1,0,0),t.set(0,1,0),i.set(0,0,1),this):(e.setFromMatrixColumn(this,0),t.setFromMatrixColumn(this,1),i.setFromMatrixColumn(this,2),this)}makeBasis(e,t,i){return this.set(e.x,t.x,i.x,0,e.y,t.y,i.y,0,e.z,t.z,i.z,0,0,0,0,1),this}extractRotation(e){if(e.determinantAffine()===0)return this.identity();const t=this.elements,i=e.elements,r=1/Cs.setFromMatrixColumn(e,0).length(),s=1/Cs.setFromMatrixColumn(e,1).length(),a=1/Cs.setFromMatrixColumn(e,2).length();return t[0]=i[0]*r,t[1]=i[1]*r,t[2]=i[2]*r,t[3]=0,t[4]=i[4]*s,t[5]=i[5]*s,t[6]=i[6]*s,t[7]=0,t[8]=i[8]*a,t[9]=i[9]*a,t[10]=i[10]*a,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromEuler(e){const t=this.elements,i=e.x,r=e.y,s=e.z,a=Math.cos(i),o=Math.sin(i),l=Math.cos(r),c=Math.sin(r),u=Math.cos(s),f=Math.sin(s);if(e.order==="XYZ"){const h=a*u,d=a*f,g=o*u,x=o*f;t[0]=l*u,t[4]=-l*f,t[8]=c,t[1]=d+g*c,t[5]=h-x*c,t[9]=-o*l,t[2]=x-h*c,t[6]=g+d*c,t[10]=a*l}else if(e.order==="YXZ"){const h=l*u,d=l*f,g=c*u,x=c*f;t[0]=h+x*o,t[4]=g*o-d,t[8]=a*c,t[1]=a*f,t[5]=a*u,t[9]=-o,t[2]=d*o-g,t[6]=x+h*o,t[10]=a*l}else if(e.order==="ZXY"){const h=l*u,d=l*f,g=c*u,x=c*f;t[0]=h-x*o,t[4]=-a*f,t[8]=g+d*o,t[1]=d+g*o,t[5]=a*u,t[9]=x-h*o,t[2]=-a*c,t[6]=o,t[10]=a*l}else if(e.order==="ZYX"){const h=a*u,d=a*f,g=o*u,x=o*f;t[0]=l*u,t[4]=g*c-d,t[8]=h*c+x,t[1]=l*f,t[5]=x*c+h,t[9]=d*c-g,t[2]=-c,t[6]=o*l,t[10]=a*l}else if(e.order==="YZX"){const h=a*l,d=a*c,g=o*l,x=o*c;t[0]=l*u,t[4]=x-h*f,t[8]=g*f+d,t[1]=f,t[5]=a*u,t[9]=-o*u,t[2]=-c*u,t[6]=d*f+g,t[10]=h-x*f}else if(e.order==="XZY"){const h=a*l,d=a*c,g=o*l,x=o*c;t[0]=l*u,t[4]=-f,t[8]=c*u,t[1]=h*f+x,t[5]=a*u,t[9]=d*f-g,t[2]=g*f-d,t[6]=o*u,t[10]=x*f+h}return t[3]=0,t[7]=0,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromQuaternion(e){return this.compose(TM,e,AM)}lookAt(e,t,i){const r=this.elements;return Jn.subVectors(e,t),Jn.lengthSq()===0&&(Jn.z=1),Jn.normalize(),Cr.crossVectors(i,Jn),Cr.lengthSq()===0&&(Math.abs(i.z)===1?Jn.x+=1e-4:Jn.z+=1e-4,Jn.normalize(),Cr.crossVectors(i,Jn)),Cr.normalize(),No.crossVectors(Jn,Cr),r[0]=Cr.x,r[4]=No.x,r[8]=Jn.x,r[1]=Cr.y,r[5]=No.y,r[9]=Jn.y,r[2]=Cr.z,r[6]=No.z,r[10]=Jn.z,this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){const i=e.elements,r=t.elements,s=this.elements,a=i[0],o=i[4],l=i[8],c=i[12],u=i[1],f=i[5],h=i[9],d=i[13],g=i[2],x=i[6],m=i[10],v=i[14],M=i[3],E=i[7],S=i[11],R=i[15],w=r[0],_=r[4],b=r[8],U=r[12],C=r[1],I=r[5],z=r[9],D=r[13],G=r[2],k=r[6],se=r[10],H=r[14],ne=r[3],j=r[7],fe=r[11],ie=r[15];return s[0]=a*w+o*C+l*G+c*ne,s[4]=a*_+o*I+l*k+c*j,s[8]=a*b+o*z+l*se+c*fe,s[12]=a*U+o*D+l*H+c*ie,s[1]=u*w+f*C+h*G+d*ne,s[5]=u*_+f*I+h*k+d*j,s[9]=u*b+f*z+h*se+d*fe,s[13]=u*U+f*D+h*H+d*ie,s[2]=g*w+x*C+m*G+v*ne,s[6]=g*_+x*I+m*k+v*j,s[10]=g*b+x*z+m*se+v*fe,s[14]=g*U+x*D+m*H+v*ie,s[3]=M*w+E*C+S*G+R*ne,s[7]=M*_+E*I+S*k+R*j,s[11]=M*b+E*z+S*se+R*fe,s[15]=M*U+E*D+S*H+R*ie,this}multiplyScalar(e){const t=this.elements;return t[0]*=e,t[4]*=e,t[8]*=e,t[12]*=e,t[1]*=e,t[5]*=e,t[9]*=e,t[13]*=e,t[2]*=e,t[6]*=e,t[10]*=e,t[14]*=e,t[3]*=e,t[7]*=e,t[11]*=e,t[15]*=e,this}determinant(){const e=this.elements,t=e[0],i=e[4],r=e[8],s=e[12],a=e[1],o=e[5],l=e[9],c=e[13],u=e[2],f=e[6],h=e[10],d=e[14],g=e[3],x=e[7],m=e[11],v=e[15],M=l*d-c*h,E=o*d-c*f,S=o*h-l*f,R=a*d-c*u,w=a*h-l*u,_=a*f-o*u;return t*(x*M-m*E+v*S)-i*(g*M-m*R+v*w)+r*(g*E-x*R+v*_)-s*(g*S-x*w+m*_)}determinantAffine(){const e=this.elements,t=e[0],i=e[4],r=e[8],s=e[1],a=e[5],o=e[9],l=e[2],c=e[6],u=e[10];return t*(a*u-o*c)-i*(s*u-o*l)+r*(s*c-a*l)}transpose(){const e=this.elements;let t;return t=e[1],e[1]=e[4],e[4]=t,t=e[2],e[2]=e[8],e[8]=t,t=e[6],e[6]=e[9],e[9]=t,t=e[3],e[3]=e[12],e[12]=t,t=e[7],e[7]=e[13],e[13]=t,t=e[11],e[11]=e[14],e[14]=t,this}setPosition(e,t,i){const r=this.elements;return e.isVector3?(r[12]=e.x,r[13]=e.y,r[14]=e.z):(r[12]=e,r[13]=t,r[14]=i),this}invert(){const e=this.elements,t=e[0],i=e[1],r=e[2],s=e[3],a=e[4],o=e[5],l=e[6],c=e[7],u=e[8],f=e[9],h=e[10],d=e[11],g=e[12],x=e[13],m=e[14],v=e[15],M=t*o-i*a,E=t*l-r*a,S=t*c-s*a,R=i*l-r*o,w=i*c-s*o,_=r*c-s*l,b=u*x-f*g,U=u*m-h*g,C=u*v-d*g,I=f*m-h*x,z=f*v-d*x,D=h*v-d*m,G=M*D-E*z+S*I+R*C-w*U+_*b;if(G===0)return this.set(0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0);const k=1/G;return e[0]=(o*D-l*z+c*I)*k,e[1]=(r*z-i*D-s*I)*k,e[2]=(x*_-m*w+v*R)*k,e[3]=(h*w-f*_-d*R)*k,e[4]=(l*C-a*D-c*U)*k,e[5]=(t*D-r*C+s*U)*k,e[6]=(m*S-g*_-v*E)*k,e[7]=(u*_-h*S+d*E)*k,e[8]=(a*z-o*C+c*b)*k,e[9]=(i*C-t*z-s*b)*k,e[10]=(g*w-x*S+v*M)*k,e[11]=(f*S-u*w-d*M)*k,e[12]=(o*U-a*I-l*b)*k,e[13]=(t*I-i*U+r*b)*k,e[14]=(x*E-g*R-m*M)*k,e[15]=(u*R-f*E+h*M)*k,this}scale(e){const t=this.elements,i=e.x,r=e.y,s=e.z;return t[0]*=i,t[4]*=r,t[8]*=s,t[1]*=i,t[5]*=r,t[9]*=s,t[2]*=i,t[6]*=r,t[10]*=s,t[3]*=i,t[7]*=r,t[11]*=s,this}getMaxScaleOnAxis(){const e=this.elements,t=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],i=e[4]*e[4]+e[5]*e[5]+e[6]*e[6],r=e[8]*e[8]+e[9]*e[9]+e[10]*e[10];return Math.sqrt(Math.max(t,i,r))}makeTranslation(e,t,i){return e.isVector3?this.set(1,0,0,e.x,0,1,0,e.y,0,0,1,e.z,0,0,0,1):this.set(1,0,0,e,0,1,0,t,0,0,1,i,0,0,0,1),this}makeRotationX(e){const t=Math.cos(e),i=Math.sin(e);return this.set(1,0,0,0,0,t,-i,0,0,i,t,0,0,0,0,1),this}makeRotationY(e){const t=Math.cos(e),i=Math.sin(e);return this.set(t,0,i,0,0,1,0,0,-i,0,t,0,0,0,0,1),this}makeRotationZ(e){const t=Math.cos(e),i=Math.sin(e);return this.set(t,-i,0,0,i,t,0,0,0,0,1,0,0,0,0,1),this}makeRotationAxis(e,t){const i=Math.cos(t),r=Math.sin(t),s=1-i,a=e.x,o=e.y,l=e.z,c=s*a,u=s*o;return this.set(c*a+i,c*o-r*l,c*l+r*o,0,c*o+r*l,u*o+i,u*l-r*a,0,c*l-r*o,u*l+r*a,s*l*l+i,0,0,0,0,1),this}makeScale(e,t,i){return this.set(e,0,0,0,0,t,0,0,0,0,i,0,0,0,0,1),this}makeShear(e,t,i,r,s,a){return this.set(1,i,s,0,e,1,a,0,t,r,1,0,0,0,0,1),this}compose(e,t,i){const r=this.elements,s=t._x,a=t._y,o=t._z,l=t._w,c=s+s,u=a+a,f=o+o,h=s*c,d=s*u,g=s*f,x=a*u,m=a*f,v=o*f,M=l*c,E=l*u,S=l*f,R=i.x,w=i.y,_=i.z;return r[0]=(1-(x+v))*R,r[1]=(d+S)*R,r[2]=(g-E)*R,r[3]=0,r[4]=(d-S)*w,r[5]=(1-(h+v))*w,r[6]=(m+M)*w,r[7]=0,r[8]=(g+E)*_,r[9]=(m-M)*_,r[10]=(1-(h+x))*_,r[11]=0,r[12]=e.x,r[13]=e.y,r[14]=e.z,r[15]=1,this}decompose(e,t,i){const r=this.elements;e.x=r[12],e.y=r[13],e.z=r[14];const s=this.determinantAffine();if(s===0)return i.set(1,1,1),t.identity(),this;let a=Cs.set(r[0],r[1],r[2]).length();const o=Cs.set(r[4],r[5],r[6]).length(),l=Cs.set(r[8],r[9],r[10]).length();s<0&&(a=-a),Ri.copy(this);const c=1/a,u=1/o,f=1/l;return Ri.elements[0]*=c,Ri.elements[1]*=c,Ri.elements[2]*=c,Ri.elements[4]*=u,Ri.elements[5]*=u,Ri.elements[6]*=u,Ri.elements[8]*=f,Ri.elements[9]*=f,Ri.elements[10]*=f,t.setFromRotationMatrix(Ri),i.x=a,i.y=o,i.z=l,this}makePerspective(e,t,i,r,s,a,o=Di,l=!1){const c=this.elements,u=2*s/(t-e),f=2*s/(i-r),h=(t+e)/(t-e),d=(i+r)/(i-r);let g,x;if(l)g=s/(a-s),x=a*s/(a-s);else if(o===Di)g=-(a+s)/(a-s),x=-2*a*s/(a-s);else if(o===ho)g=-a/(a-s),x=-a*s/(a-s);else throw new Error("THREE.Matrix4.makePerspective(): Invalid coordinate system: "+o);return c[0]=u,c[4]=0,c[8]=h,c[12]=0,c[1]=0,c[5]=f,c[9]=d,c[13]=0,c[2]=0,c[6]=0,c[10]=g,c[14]=x,c[3]=0,c[7]=0,c[11]=-1,c[15]=0,this}makeOrthographic(e,t,i,r,s,a,o=Di,l=!1){const c=this.elements,u=2/(t-e),f=2/(i-r),h=-(t+e)/(t-e),d=-(i+r)/(i-r);let g,x;if(l)g=1/(a-s),x=a/(a-s);else if(o===Di)g=-2/(a-s),x=-(a+s)/(a-s);else if(o===ho)g=-1/(a-s),x=-s/(a-s);else throw new Error("THREE.Matrix4.makeOrthographic(): Invalid coordinate system: "+o);return c[0]=u,c[4]=0,c[8]=0,c[12]=h,c[1]=0,c[5]=f,c[9]=0,c[13]=d,c[2]=0,c[6]=0,c[10]=g,c[14]=x,c[3]=0,c[7]=0,c[11]=0,c[15]=1,this}equals(e){const t=this.elements,i=e.elements;for(let r=0;r<16;r++)if(t[r]!==i[r])return!1;return!0}fromArray(e,t=0){for(let i=0;i<16;i++)this.elements[i]=e[i+t];return this}toArray(e=[],t=0){const i=this.elements;return e[t]=i[0],e[t+1]=i[1],e[t+2]=i[2],e[t+3]=i[3],e[t+4]=i[4],e[t+5]=i[5],e[t+6]=i[6],e[t+7]=i[7],e[t+8]=i[8],e[t+9]=i[9],e[t+10]=i[10],e[t+11]=i[11],e[t+12]=i[12],e[t+13]=i[13],e[t+14]=i[14],e[t+15]=i[15],e}}const Cs=new K,Ri=new Ft,TM=new K(0,0,0),AM=new K(1,1,1),Cr=new K,No=new K,Jn=new K,Gh=new Ft,Hh=new ba;class br{constructor(e=0,t=0,i=0,r=br.DEFAULT_ORDER){this.isEuler=!0,this._x=e,this._y=t,this._z=i,this._order=r}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get order(){return this._order}set order(e){this._order=e,this._onChangeCallback()}set(e,t,i,r=this._order){return this._x=e,this._y=t,this._z=i,this._order=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._order)}copy(e){return this._x=e._x,this._y=e._y,this._z=e._z,this._order=e._order,this._onChangeCallback(),this}setFromRotationMatrix(e,t=this._order,i=!0){const r=e.elements,s=r[0],a=r[4],o=r[8],l=r[1],c=r[5],u=r[9],f=r[2],h=r[6],d=r[10];switch(t){case"XYZ":this._y=Math.asin(yt(o,-1,1)),Math.abs(o)<.9999999?(this._x=Math.atan2(-u,d),this._z=Math.atan2(-a,s)):(this._x=Math.atan2(h,c),this._z=0);break;case"YXZ":this._x=Math.asin(-yt(u,-1,1)),Math.abs(u)<.9999999?(this._y=Math.atan2(o,d),this._z=Math.atan2(l,c)):(this._y=Math.atan2(-f,s),this._z=0);break;case"ZXY":this._x=Math.asin(yt(h,-1,1)),Math.abs(h)<.9999999?(this._y=Math.atan2(-f,d),this._z=Math.atan2(-a,c)):(this._y=0,this._z=Math.atan2(l,s));break;case"ZYX":this._y=Math.asin(-yt(f,-1,1)),Math.abs(f)<.9999999?(this._x=Math.atan2(h,d),this._z=Math.atan2(l,s)):(this._x=0,this._z=Math.atan2(-a,c));break;case"YZX":this._z=Math.asin(yt(l,-1,1)),Math.abs(l)<.9999999?(this._x=Math.atan2(-u,c),this._y=Math.atan2(-f,s)):(this._x=0,this._y=Math.atan2(o,d));break;case"XZY":this._z=Math.asin(-yt(a,-1,1)),Math.abs(a)<.9999999?(this._x=Math.atan2(h,c),this._y=Math.atan2(o,s)):(this._x=Math.atan2(-u,d),this._y=0);break;default:pt("Euler: .setFromRotationMatrix() encountered an unknown order: "+t)}return this._order=t,i===!0&&this._onChangeCallback(),this}setFromQuaternion(e,t,i){return Gh.makeRotationFromQuaternion(e),this.setFromRotationMatrix(Gh,t,i)}setFromVector3(e,t=this._order){return this.set(e.x,e.y,e.z,t)}reorder(e){return Hh.setFromEuler(this),this.setFromQuaternion(Hh,e)}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._order===this._order}fromArray(e){return this._x=e[0],this._y=e[1],this._z=e[2],e[3]!==void 0&&(this._order=e[3]),this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._order,e}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._order}}br.DEFAULT_ORDER="XYZ";class Pm{constructor(){this.mask=1}set(e){this.mask=(1<<e|0)>>>0}enable(e){this.mask|=1<<e|0}enableAll(){this.mask=-1}toggle(e){this.mask^=1<<e|0}disable(e){this.mask&=~(1<<e|0)}disableAll(){this.mask=0}test(e){return(this.mask&e.mask)!==0}isEnabled(e){return(this.mask&(1<<e|0))!==0}}let RM=0;const Vh=new K,Ps=new ba,ir=new Ft,Do=new K,La=new K,CM=new K,PM=new ba,Wh=new K(1,0,0),Xh=new K(0,1,0),qh=new K(0,0,1),Yh={type:"added"},LM={type:"removed"},Ls={type:"childadded",child:null},yc={type:"childremoved",child:null};let bc=!0,wc=!0;class ln extends Es{constructor(){super(),this.isObject3D=!0,Object.defineProperty(this,"id",{value:RM++}),this.uuid=Yr(),this.name="",this.type="Object3D",this.parent=null,this.children=[],this.up=ln.DEFAULT_UP.clone();const e=new K,t=new br,i=new ba,r=new K(1,1,1);function s(){i.setFromEuler(t,!1)}function a(){t.setFromQuaternion(i,void 0,!1)}t._onChange(s),i._onChange(a),Object.defineProperties(this,{position:{configurable:!0,enumerable:!0,value:e},rotation:{configurable:!0,enumerable:!0,value:t},quaternion:{configurable:!0,enumerable:!0,value:i},scale:{configurable:!0,enumerable:!0,value:r},modelViewMatrix:{value:new Ft},normalMatrix:{value:new mt}}),this.matrix=new Ft,this.matrixWorld=new Ft,this.matrixAutoUpdate=bc,this.matrixWorldAutoUpdate=wc,this.matrixWorldNeedsUpdate=!1,this.layers=new Pm,this.visible=!0,this.castShadow=!1,this.receiveShadow=!1,this.frustumCulled=!0,this.renderOrder=0,this.animations=[],this.customDepthMaterial=void 0,this.customDistanceMaterial=void 0,this.static=!1,this.userData={},this.pivot=null}onBeforeShadow(){}onAfterShadow(){}onBeforeRender(){}onAfterRender(){}applyMatrix4(e){this.matrixAutoUpdate&&this.updateMatrix(),this.matrix.premultiply(e),this.matrix.decompose(this.position,this.quaternion,this.scale),this.pivot!==null&&this.position.copy(this.pivot).applyMatrix4(this.matrix).sub(this.pivot)}applyQuaternion(e){return this.quaternion.premultiply(e),this}setRotationFromAxisAngle(e,t){this.quaternion.setFromAxisAngle(e,t)}setRotationFromEuler(e){this.quaternion.setFromEuler(e,!0)}setRotationFromMatrix(e){this.quaternion.setFromRotationMatrix(e)}setRotationFromQuaternion(e){this.quaternion.copy(e)}rotateOnAxis(e,t){return Ps.setFromAxisAngle(e,t),this.quaternion.multiply(Ps),this}rotateOnWorldAxis(e,t){return Ps.setFromAxisAngle(e,t),this.quaternion.premultiply(Ps),this}rotateX(e){return this.rotateOnAxis(Wh,e)}rotateY(e){return this.rotateOnAxis(Xh,e)}rotateZ(e){return this.rotateOnAxis(qh,e)}translateOnAxis(e,t){return Vh.copy(e).applyQuaternion(this.quaternion),this.position.add(Vh.multiplyScalar(t)),this}translateX(e){return this.translateOnAxis(Wh,e)}translateY(e){return this.translateOnAxis(Xh,e)}translateZ(e){return this.translateOnAxis(qh,e)}localToWorld(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(this.matrixWorld)}worldToLocal(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(ir.copy(this.matrixWorld).invert())}lookAt(e,t,i){e.isVector3?Do.copy(e):Do.set(e,t,i);const r=this.parent;this.updateWorldMatrix(!0,!1),La.setFromMatrixPosition(this.matrixWorld),this.isCamera||this.isLight?ir.lookAt(La,Do,this.up):ir.lookAt(Do,La,this.up),this.quaternion.setFromRotationMatrix(ir),r&&(ir.extractRotation(r.matrixWorld),Ps.setFromRotationMatrix(ir),this.quaternion.premultiply(Ps.invert()))}add(e){if(arguments.length>1){for(let t=0;t<arguments.length;t++)this.add(arguments[t]);return this}return e===this?(Ct("Object3D.add: object can't be added as a child of itself.",e),this):(e&&e.isObject3D?(e.removeFromParent(),e.parent=this,this.children.push(e),e.dispatchEvent(Yh),Ls.child=e,this.dispatchEvent(Ls),Ls.child=null):Ct("Object3D.add: object not an instance of THREE.Object3D.",e),this)}remove(e){if(arguments.length>1){for(let i=0;i<arguments.length;i++)this.remove(arguments[i]);return this}const t=this.children.indexOf(e);return t!==-1&&(e.parent=null,this.children.splice(t,1),e.dispatchEvent(LM),yc.child=e,this.dispatchEvent(yc),yc.child=null),this}removeFromParent(){const e=this.parent;return e!==null&&e.remove(this),this}clear(){return this.remove(...this.children)}attach(e){return this.updateWorldMatrix(!0,!1),ir.copy(this.matrixWorld).invert(),e.parent!==null&&(e.parent.updateWorldMatrix(!0,!1),ir.multiply(e.parent.matrixWorld)),e.applyMatrix4(ir),e.removeFromParent(),e.parent=this,this.children.push(e),e.updateWorldMatrix(!1,!0),e.dispatchEvent(Yh),Ls.child=e,this.dispatchEvent(Ls),Ls.child=null,this}getObjectById(e){return this.getObjectByProperty("id",e)}getObjectByName(e){return this.getObjectByProperty("name",e)}getObjectByProperty(e,t){if(this[e]===t)return this;for(let i=0,r=this.children.length;i<r;i++){const a=this.children[i].getObjectByProperty(e,t);if(a!==void 0)return a}}getObjectsByProperty(e,t,i=[]){this[e]===t&&i.push(this);const r=this.children;for(let s=0,a=r.length;s<a;s++)r[s].getObjectsByProperty(e,t,i);return i}getWorldPosition(e){return this.updateWorldMatrix(!0,!1),e.setFromMatrixPosition(this.matrixWorld)}getWorldQuaternion(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(La,e,CM),e}getWorldScale(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(La,PM,e),e}getWorldDirection(e){this.updateWorldMatrix(!0,!1);const t=this.matrixWorld.elements;return e.set(t[8],t[9],t[10]).normalize()}raycast(){}intersectsFrustum(){return!0}traverse(e){e(this);const t=this.children;for(let i=0,r=t.length;i<r;i++)t[i].traverse(e)}traverseVisible(e){if(this.visible===!1)return;e(this);const t=this.children;for(let i=0,r=t.length;i<r;i++)t[i].traverseVisible(e)}traverseAncestors(e){const t=this.parent;t!==null&&(e(t),t.traverseAncestors(e))}updateMatrix(){this.matrix.compose(this.position,this.quaternion,this.scale);const e=this.pivot;if(e!==null){const t=e.x,i=e.y,r=e.z,s=this.matrix.elements;s[12]+=t-s[0]*t-s[4]*i-s[8]*r,s[13]+=i-s[1]*t-s[5]*i-s[9]*r,s[14]+=r-s[2]*t-s[6]*i-s[10]*r}this.matrixWorldNeedsUpdate=!0}updateMatrixWorld(e){this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||e)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,e=!0);const t=this.children;for(let i=0,r=t.length;i<r;i++)t[i].updateMatrixWorld(e)}updateWorldMatrix(e,t,i=!1){const r=this.parent;if(e===!0&&r!==null&&r.updateWorldMatrix(!0,!1)===!0&&(i=!0),this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||i)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,i=!0),t===!0){const s=this.children;for(let a=0,o=s.length;a<o;a++)s[a].updateWorldMatrix(!1,!0,i)}return i}toJSON(e){const t=e===void 0||typeof e=="string",i={};t&&(e={geometries:{},materials:{},textures:{},images:{},shapes:{},skeletons:{},animations:{},nodes:{}},i.metadata={version:4.7,type:"Object",generator:"Object3D.toJSON"});const r={};r.uuid=this.uuid,r.type=this.type,r.name=this.name,r.castShadow=this.castShadow,r.receiveShadow=this.receiveShadow,r.visible=this.visible,r.frustumCulled=this.frustumCulled,r.renderOrder=this.renderOrder,r.static=this.static,r.matrixAutoUpdate=this.matrixAutoUpdate,r.matrixWorldAutoUpdate=this.matrixWorldAutoUpdate,Object.keys(this.userData).length>0&&(r.userData=this.userData),r.layers=this.layers.mask,r.matrix=this.matrix.toArray(),r.up=this.up.toArray(),this.pivot!==null&&(r.pivot=this.pivot.toArray()),this.morphTargetDictionary!==void 0&&(r.morphTargetDictionary=Object.assign({},this.morphTargetDictionary)),this.morphTargetInfluences!==void 0&&(r.morphTargetInfluences=this.morphTargetInfluences.slice()),this.isMesh&&(r.count=this.count),this.isInstancedMesh&&(r.type="InstancedMesh",r.instanceMatrix=this.instanceMatrix.toJSON(),this.instanceColor!==null&&(r.instanceColor=this.instanceColor.toJSON()),this.morphTexture!==null&&(r.morphTexture=this.morphTexture.toJSON(e))),this.isBatchedMesh&&(r.type="BatchedMesh",r.perObjectFrustumCulled=this.perObjectFrustumCulled,r.sortObjects=this.sortObjects,r.drawRanges=this._drawRanges,r.reservedRanges=this._reservedRanges,r.geometryInfo=this._geometryInfo.map(o=>({...o,boundingBox:o.boundingBox?o.boundingBox.toJSON():void 0,boundingSphere:o.boundingSphere?o.boundingSphere.toJSON():void 0})),r.instanceInfo=this._instanceInfo.map(o=>({...o})),r.availableInstanceIds=this._availableInstanceIds.slice(),r.availableGeometryIds=this._availableGeometryIds.slice(),r.nextIndexStart=this._nextIndexStart,r.nextVertexStart=this._nextVertexStart,r.geometryCount=this._geometryCount,r.maxInstanceCount=this._maxInstanceCount,r.maxVertexCount=this._maxVertexCount,r.maxIndexCount=this._maxIndexCount,r.geometryInitialized=this._geometryInitialized,r.matricesTexture=this._matricesTexture.toJSON(e),r.indirectTexture=this._indirectTexture.toJSON(e),this._colorsTexture!==null&&(r.colorsTexture=this._colorsTexture.toJSON(e)),this.boundingSphere!==null&&(r.boundingSphere=this.boundingSphere.toJSON()),this.boundingBox!==null&&(r.boundingBox=this.boundingBox.toJSON()));function s(o,l){return o[l.uuid]===void 0&&(o[l.uuid]=l.toJSON(e)),l.uuid}if(this.isScene)this.background&&(this.background.isColor?r.background=this.background.toJSON():this.background.isTexture&&(r.background=this.background.toJSON(e).uuid)),this.environment&&this.environment.isTexture&&this.environment.isRenderTargetTexture!==!0&&(r.environment=this.environment.toJSON(e).uuid);else if(this.isMesh||this.isLine||this.isPoints){r.geometry=s(e.geometries,this.geometry);const o=this.geometry.parameters;if(o!==void 0&&o.shapes!==void 0){const l=o.shapes;if(Array.isArray(l))for(let c=0,u=l.length;c<u;c++){const f=l[c];s(e.shapes,f)}else s(e.shapes,l)}}if(this.isSkinnedMesh&&(r.bindMode=this.bindMode,r.bindMatrix=this.bindMatrix.toArray(),this.skeleton!==void 0&&(s(e.skeletons,this.skeleton),r.skeleton=this.skeleton.uuid)),this.material!==void 0)if(Array.isArray(this.material)){const o=[];for(let l=0,c=this.material.length;l<c;l++)o.push(s(e.materials,this.material[l]));r.material=o}else r.material=s(e.materials,this.material);if(this.children.length>0){r.children=[];for(let o=0;o<this.children.length;o++)r.children.push(this.children[o].toJSON(e).object)}if(this.animations.length>0){r.animations=[];for(let o=0;o<this.animations.length;o++){const l=this.animations[o];r.animations.push(s(e.animations,l))}}if(t){const o=a(e.geometries),l=a(e.materials),c=a(e.textures),u=a(e.images),f=a(e.shapes),h=a(e.skeletons),d=a(e.animations),g=a(e.nodes);o.length>0&&(i.geometries=o),l.length>0&&(i.materials=l),c.length>0&&(i.textures=c),u.length>0&&(i.images=u),f.length>0&&(i.shapes=f),h.length>0&&(i.skeletons=h),d.length>0&&(i.animations=d),g.length>0&&(i.nodes=g)}return i.object=r,i;function a(o){const l=[];for(const c in o){const u=o[c];delete u.metadata,l.push(u)}return l}}clone(e){return new this.constructor().copy(this,e)}copy(e,t=!0){if(this.name=e.name,this.up.copy(e.up),this.position.copy(e.position),this.rotation.order=e.rotation.order,this.quaternion.copy(e.quaternion),this.scale.copy(e.scale),this.pivot=e.pivot!==null?e.pivot.clone():null,this.matrix.copy(e.matrix),this.matrixWorld.copy(e.matrixWorld),this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrixWorldAutoUpdate=e.matrixWorldAutoUpdate,this.matrixWorldNeedsUpdate=e.matrixWorldNeedsUpdate,this.layers.mask=e.layers.mask,this.visible=e.visible,this.castShadow=e.castShadow,this.receiveShadow=e.receiveShadow,this.frustumCulled=e.frustumCulled,this.renderOrder=e.renderOrder,this.static=e.static,this.animations=e.animations.slice(),this.userData=JSON.parse(JSON.stringify(e.userData)),t===!0)for(let i=0;i<e.children.length;i++){const r=e.children[i];this.add(r.clone())}return this}dispose(){this.dispatchEvent({type:"dispose"})}static get DEFAULT_MATRIX_AUTO_UPDATE(){return pr('Object3D: "DEFAULT_MATRIX_AUTO_UPDATE" has been deprecated. Set "matrixAutoUpdate" per object instead.'),bc}static set DEFAULT_MATRIX_AUTO_UPDATE(e){pr('Object3D: "DEFAULT_MATRIX_AUTO_UPDATE" has been deprecated. Set "matrixAutoUpdate" per object instead.'),bc=e}static get DEFAULT_MATRIX_WORLD_AUTO_UPDATE(){return pr('Object3D: "DEFAULT_MATRIX_WORLD_AUTO_UPDATE" has been deprecated. Set "matrixWorldAutoUpdate" per object instead.'),wc}static set DEFAULT_MATRIX_WORLD_AUTO_UPDATE(e){pr('Object3D: "DEFAULT_MATRIX_WORLD_AUTO_UPDATE" has been deprecated. Set "matrixWorldAutoUpdate" per object instead.'),wc=e}}ln.DEFAULT_UP=new K(0,1,0);class Ya extends ln{constructor(){super(),this.isGroup=!0,this.type="Group"}}const IM={type:"move"};class Ec{constructor(){this._targetRay=null,this._grip=null,this._hand=null}getHandSpace(){return this._hand===null&&(this._hand=new Ya,this._hand.matrixAutoUpdate=!1,this._hand.visible=!1,this._hand.joints={},this._hand.inputState={pinching:!1}),this._hand}getTargetRaySpace(){return this._targetRay===null&&(this._targetRay=new Ya,this._targetRay.matrixAutoUpdate=!1,this._targetRay.visible=!1,this._targetRay.hasLinearVelocity=!1,this._targetRay.linearVelocity=new K,this._targetRay.hasAngularVelocity=!1,this._targetRay.angularVelocity=new K),this._targetRay}getGripSpace(){return this._grip===null&&(this._grip=new Ya,this._grip.matrixAutoUpdate=!1,this._grip.visible=!1,this._grip.hasLinearVelocity=!1,this._grip.linearVelocity=new K,this._grip.hasAngularVelocity=!1,this._grip.angularVelocity=new K,this._grip.eventsEnabled=!1),this._grip}dispatchEvent(e){return this._targetRay!==null&&this._targetRay.dispatchEvent(e),this._grip!==null&&this._grip.dispatchEvent(e),this._hand!==null&&this._hand.dispatchEvent(e),this}connect(e){if(e&&e.hand){const t=this._hand;if(t)for(const i of e.hand.values())this._getHandJoint(t,i)}return this.dispatchEvent({type:"connected",data:e}),this}disconnect(e){return this.dispatchEvent({type:"disconnected",data:e}),this._targetRay!==null&&(this._targetRay.visible=!1),this._grip!==null&&(this._grip.visible=!1),this._hand!==null&&(this._hand.visible=!1),this}update(e,t,i){let r=null,s=null,a=null;const o=this._targetRay,l=this._grip,c=this._hand;if(e&&t.session.visibilityState!=="visible-blurred"){if(c&&e.hand){a=!0;for(const x of e.hand.values()){const m=t.getJointPose(x,i),v=this._getHandJoint(c,x);m!==null&&(v.matrix.fromArray(m.transform.matrix),v.matrix.decompose(v.position,v.quaternion,v.scale),v.matrixWorldNeedsUpdate=!0,v.jointRadius=m.radius),v.visible=m!==null}const u=c.joints["index-finger-tip"],f=c.joints["thumb-tip"],h=u.position.distanceTo(f.position),d=.02,g=.005;c.inputState.pinching&&h>d+g?(c.inputState.pinching=!1,this.dispatchEvent({type:"pinchend",handedness:e.handedness,target:this})):!c.inputState.pinching&&h<=d-g&&(c.inputState.pinching=!0,this.dispatchEvent({type:"pinchstart",handedness:e.handedness,target:this}))}else l!==null&&e.gripSpace&&(s=t.getPose(e.gripSpace,i),s!==null&&(l.matrix.fromArray(s.transform.matrix),l.matrix.decompose(l.position,l.quaternion,l.scale),l.matrixWorldNeedsUpdate=!0,s.linearVelocity?(l.hasLinearVelocity=!0,l.linearVelocity.copy(s.linearVelocity)):l.hasLinearVelocity=!1,s.angularVelocity?(l.hasAngularVelocity=!0,l.angularVelocity.copy(s.angularVelocity)):l.hasAngularVelocity=!1,l.eventsEnabled&&l.dispatchEvent({type:"gripUpdated",data:e,target:this})));o!==null&&(r=t.getPose(e.targetRaySpace,i),r===null&&s!==null&&(r=s),r!==null&&(o.matrix.fromArray(r.transform.matrix),o.matrix.decompose(o.position,o.quaternion,o.scale),o.matrixWorldNeedsUpdate=!0,r.linearVelocity?(o.hasLinearVelocity=!0,o.linearVelocity.copy(r.linearVelocity)):o.hasLinearVelocity=!1,r.angularVelocity?(o.hasAngularVelocity=!0,o.angularVelocity.copy(r.angularVelocity)):o.hasAngularVelocity=!1,this.dispatchEvent(IM)))}return o!==null&&(o.visible=r!==null),l!==null&&(l.visible=s!==null),c!==null&&(c.visible=a!==null),this}_getHandJoint(e,t){if(e.joints[t.jointName]===void 0){const i=new Ya;i.matrixAutoUpdate=!1,i.visible=!1,e.joints[t.jointName]=i,e.add(i)}return e.joints[t.jointName]}}const Lm={aliceblue:15792383,antiquewhite:16444375,aqua:65535,aquamarine:8388564,azure:15794175,beige:16119260,bisque:16770244,black:0,blanchedalmond:16772045,blue:255,blueviolet:9055202,brown:10824234,burlywood:14596231,cadetblue:6266528,chartreuse:8388352,chocolate:13789470,coral:16744272,cornflowerblue:6591981,cornsilk:16775388,crimson:14423100,cyan:65535,darkblue:139,darkcyan:35723,darkgoldenrod:12092939,darkgray:11119017,darkgreen:25600,darkgrey:11119017,darkkhaki:12433259,darkmagenta:9109643,darkolivegreen:5597999,darkorange:16747520,darkorchid:10040012,darkred:9109504,darksalmon:15308410,darkseagreen:9419919,darkslateblue:4734347,darkslategray:3100495,darkslategrey:3100495,darkturquoise:52945,darkviolet:9699539,deeppink:16716947,deepskyblue:49151,dimgray:6908265,dimgrey:6908265,dodgerblue:2003199,firebrick:11674146,floralwhite:16775920,forestgreen:2263842,fuchsia:16711935,gainsboro:14474460,ghostwhite:16316671,gold:16766720,goldenrod:14329120,gray:8421504,green:32768,greenyellow:11403055,grey:8421504,honeydew:15794160,hotpink:16738740,indianred:13458524,indigo:4915330,ivory:16777200,khaki:15787660,lavender:15132410,lavenderblush:16773365,lawngreen:8190976,lemonchiffon:16775885,lightblue:11393254,lightcoral:15761536,lightcyan:14745599,lightgoldenrodyellow:16448210,lightgray:13882323,lightgreen:9498256,lightgrey:13882323,lightpink:16758465,lightsalmon:16752762,lightseagreen:2142890,lightskyblue:8900346,lightslategray:7833753,lightslategrey:7833753,lightsteelblue:11584734,lightyellow:16777184,lime:65280,limegreen:3329330,linen:16445670,magenta:16711935,maroon:8388608,mediumaquamarine:6737322,mediumblue:205,mediumorchid:12211667,mediumpurple:9662683,mediumseagreen:3978097,mediumslateblue:8087790,mediumspringgreen:64154,mediumturquoise:4772300,mediumvioletred:13047173,midnightblue:1644912,mintcream:16121850,mistyrose:16770273,moccasin:16770229,navajowhite:16768685,navy:128,oldlace:16643558,olive:8421376,olivedrab:7048739,orange:16753920,orangered:16729344,orchid:14315734,palegoldenrod:15657130,palegreen:10025880,paleturquoise:11529966,palevioletred:14381203,papayawhip:16773077,peachpuff:16767673,peru:13468991,pink:16761035,plum:14524637,powderblue:11591910,purple:8388736,rebeccapurple:6697881,red:16711680,rosybrown:12357519,royalblue:4286945,saddlebrown:9127187,salmon:16416882,sandybrown:16032864,seagreen:3050327,seashell:16774638,sienna:10506797,silver:12632256,skyblue:8900331,slateblue:6970061,slategray:7372944,slategrey:7372944,snow:16775930,springgreen:65407,steelblue:4620980,tan:13808780,teal:32896,thistle:14204888,tomato:16737095,turquoise:4251856,violet:15631086,wheat:16113331,white:16777215,whitesmoke:16119285,yellow:16776960,yellowgreen:10145074},Ci={h:0,s:0,l:0},ts={h:0,s:0,l:0};function Tc(n,e,t){return t<0&&(t+=1),t>1&&(t-=1),t<1/6?n+(e-n)*6*t:t<1/2?e:t<2/3?n+(e-n)*6*(2/3-t):n}class bt{constructor(e,t,i){return this.isColor=!0,this.r=1,this.g=1,this.b=1,this.set(e,t,i)}set(e,t,i){if(t===void 0&&i===void 0){const r=e;r&&r.isColor?this.copy(r):typeof r=="number"?this.setHex(r):typeof r=="string"&&this.setStyle(r)}else this.setRGB(e,t,i);return this}setScalar(e){return this.r=e,this.g=e,this.b=e,this}setHex(e,t=$n){return e=Math.floor(e),this.r=(e>>16&255)/255,this.g=(e>>8&255)/255,this.b=(e&255)/255,Tt.colorSpaceToWorking(this,t),this}setRGB(e,t,i,r=Tt.workingColorSpace){return this.r=e,this.g=t,this.b=i,Tt.colorSpaceToWorking(this,r),this}setHSL(e,t,i,r=Tt.workingColorSpace){if(e=xM(e,1),t=yt(t,0,1),i=yt(i,0,1),t===0)this.r=this.g=this.b=i;else{const s=i<=.5?i*(1+t):i+t-i*t,a=2*i-s;this.r=Tc(a,s,e+1/3),this.g=Tc(a,s,e),this.b=Tc(a,s,e-1/3)}return Tt.colorSpaceToWorking(this,r),this}setStyle(e,t=$n){function i(s){s!==void 0&&parseFloat(s)<1&&pt("Color: Alpha component of "+e+" will be ignored.")}let r;if(r=/^(\w+)\(([^\)]*)\)/.exec(e)){let s;const a=r[1],o=r[2];switch(a){case"rgb":case"rgba":if(s=/^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return i(s[4]),this.setRGB(Math.min(255,parseInt(s[1],10))/255,Math.min(255,parseInt(s[2],10))/255,Math.min(255,parseInt(s[3],10))/255,t);if(s=/^\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return i(s[4]),this.setRGB(Math.min(100,parseFloat(s[1]))/100,Math.min(100,parseFloat(s[2]))/100,Math.min(100,parseFloat(s[3]))/100,t);break;case"hsl":case"hsla":if(s=/^\s*([+-]?(?:\d+(?:\.\d+)?|\.\d+))\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return i(s[4]),this.setHSL(parseFloat(s[1])/360,parseFloat(s[2])/100,parseFloat(s[3])/100,t);break;default:pt("Color: Unknown color model "+e)}}else if(r=/^\#([A-Fa-f\d]+)$/.exec(e)){const s=r[1],a=s.length;if(a===3)return this.setRGB(parseInt(s.charAt(0),16)/15,parseInt(s.charAt(1),16)/15,parseInt(s.charAt(2),16)/15,t);if(a===6)return this.setHex(parseInt(s,16),t);pt("Color: Invalid hex color "+e)}else if(e&&e.length>0)return this.setColorName(e,t);return this}setColorName(e,t=$n){const i=Lm[e.toLowerCase()];return i!==void 0?this.setHex(i,t):pt("Color: Unknown color "+e),this}clone(){return new this.constructor(this.r,this.g,this.b)}copy(e){return this.r=e.r,this.g=e.g,this.b=e.b,this}copySRGBToLinear(e){return this.r=vr(e.r),this.g=vr(e.g),this.b=vr(e.b),this}copyLinearToSRGB(e){return this.r=ea(e.r),this.g=ea(e.g),this.b=ea(e.b),this}convertSRGBToLinear(){return this.copySRGBToLinear(this),this}convertLinearToSRGB(){return this.copyLinearToSRGB(this),this}getHex(e=$n){return Tt.workingToColorSpace(Tn.copy(this),e),Math.round(yt(Tn.r*255,0,255))*65536+Math.round(yt(Tn.g*255,0,255))*256+Math.round(yt(Tn.b*255,0,255))}getHexString(e=$n){return("000000"+this.getHex(e).toString(16)).slice(-6)}getHSL(e,t=Tt.workingColorSpace){Tt.workingToColorSpace(Tn.copy(this),t);const i=Tn.r,r=Tn.g,s=Tn.b,a=Math.max(i,r,s),o=Math.min(i,r,s);let l,c;const u=(o+a)/2;if(o===a)l=0,c=0;else{const f=a-o;switch(c=u<=.5?f/(a+o):f/(2-a-o),a){case i:l=(r-s)/f+(r<s?6:0);break;case r:l=(s-i)/f+2;break;case s:l=(i-r)/f+4;break}l/=6}return e.h=l,e.s=c,e.l=u,e}getRGB(e,t=Tt.workingColorSpace){return Tt.workingToColorSpace(Tn.copy(this),t),e.r=Tn.r,e.g=Tn.g,e.b=Tn.b,e}getStyle(e=$n){Tt.workingToColorSpace(Tn.copy(this),e);const t=Tn.r,i=Tn.g,r=Tn.b;return e!==$n?`color(${e} ${t.toFixed(3)} ${i.toFixed(3)} ${r.toFixed(3)})`:`rgb(${Math.round(t*255)},${Math.round(i*255)},${Math.round(r*255)})`}offsetHSL(e,t,i){return this.getHSL(Ci),this.setHSL(Ci.h+e,Ci.s+t,Ci.l+i)}add(e){return this.r+=e.r,this.g+=e.g,this.b+=e.b,this}addColors(e,t){return this.r=e.r+t.r,this.g=e.g+t.g,this.b=e.b+t.b,this}addScalar(e){return this.r+=e,this.g+=e,this.b+=e,this}sub(e){return this.r=Math.max(0,this.r-e.r),this.g=Math.max(0,this.g-e.g),this.b=Math.max(0,this.b-e.b),this}multiply(e){return this.r*=e.r,this.g*=e.g,this.b*=e.b,this}multiplyScalar(e){return this.r*=e,this.g*=e,this.b*=e,this}lerp(e,t){return this.r+=(e.r-this.r)*t,this.g+=(e.g-this.g)*t,this.b+=(e.b-this.b)*t,this}lerpColors(e,t,i){return this.r=e.r+(t.r-e.r)*i,this.g=e.g+(t.g-e.g)*i,this.b=e.b+(t.b-e.b)*i,this}lerpHSL(e,t){this.getHSL(Ci),e.getHSL(ts),Ci.s===0&&(Ci.h=ts.h),ts.s===0&&(ts.h=Ci.h);const i=gc(Ci.h,ts.h,t),r=gc(Ci.s,ts.s,t),s=gc(Ci.l,ts.l,t);return this.setHSL(i,r,s),this}setFromVector3(e){return this.r=e.x,this.g=e.y,this.b=e.z,this}applyMatrix3(e){const t=this.r,i=this.g,r=this.b,s=e.elements;return this.r=s[0]*t+s[3]*i+s[6]*r,this.g=s[1]*t+s[4]*i+s[7]*r,this.b=s[2]*t+s[5]*i+s[8]*r,this}equals(e){return e.r===this.r&&e.g===this.g&&e.b===this.b}fromArray(e,t=0){return this.r=e[t],this.g=e[t+1],this.b=e[t+2],this}toArray(e=[],t=0){return e[t]=this.r,e[t+1]=this.g,e[t+2]=this.b,e}fromBufferAttribute(e,t){return this.r=e.getX(t),this.g=e.getY(t),this.b=e.getZ(t),this}toJSON(){return this.getHex()}*[Symbol.iterator](){yield this.r,yield this.g,yield this.b}}const Tn=new bt;bt.NAMES=Lm;class Im extends ln{constructor(){super(),this.isScene=!0,this.type="Scene",this.background=null,this.environment=null,this.fog=null,this.backgroundBlurriness=0,this.backgroundIntensity=1,this.backgroundRotation=new br,this.environmentIntensity=1,this.environmentRotation=new br,this.overrideMaterial=null,typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}copy(e,t){return super.copy(e,t),this.background=e.background!==null?e.background.clone():null,this.environment=e.environment!==null?e.environment.clone():null,this.fog=e.fog!==null?e.fog.clone():null,this.backgroundBlurriness=e.backgroundBlurriness,this.backgroundIntensity=e.backgroundIntensity,this.backgroundRotation.copy(e.backgroundRotation),this.environmentIntensity=e.environmentIntensity,this.environmentRotation.copy(e.environmentRotation),this.overrideMaterial=e.overrideMaterial!==null?e.overrideMaterial.clone():null,this.matrixAutoUpdate=e.matrixAutoUpdate,this}toJSON(e){const t=super.toJSON(e);return this.fog!==null&&(t.object.fog=this.fog.toJSON()),t.object.backgroundBlurriness=this.backgroundBlurriness,t.object.backgroundIntensity=this.backgroundIntensity,t.object.backgroundRotation=this.backgroundRotation.toArray(),t.object.environmentIntensity=this.environmentIntensity,t.object.environmentRotation=this.environmentRotation.toArray(),t}}const Pi=new K,rr=new K,Ac=new K,sr=new K,Is=new K,Ns=new K,Zh=new K,Rc=new K,Cc=new K,Pc=new K,Lc=new Zt,Ic=new Zt,Nc=new Zt;class hr{constructor(e=new K,t=new K,i=new K){this.a=e,this.b=t,this.c=i}static getNormal(e,t,i,r){r.subVectors(i,t),Pi.subVectors(e,t),r.cross(Pi);const s=r.lengthSq();return s>0?r.multiplyScalar(1/Math.sqrt(s)):r.set(0,0,0)}static getBarycoord(e,t,i,r,s){Pi.subVectors(r,t),rr.subVectors(i,t),Ac.subVectors(e,t);const a=Pi.dot(Pi),o=Pi.dot(rr),l=Pi.dot(Ac),c=rr.dot(rr),u=rr.dot(Ac),f=a*c-o*o;if(f===0)return s.set(0,0,0),null;const h=1/f,d=(c*l-o*u)*h,g=(a*u-o*l)*h;return s.set(1-d-g,g,d)}static containsPoint(e,t,i,r){return this.getBarycoord(e,t,i,r,sr)===null?!1:sr.x>=0&&sr.y>=0&&sr.x+sr.y<=1}static getInterpolation(e,t,i,r,s,a,o,l){return this.getBarycoord(e,t,i,r,sr)===null?(l.x=0,l.y=0,"z"in l&&(l.z=0),"w"in l&&(l.w=0),null):(l.setScalar(0),l.addScaledVector(s,sr.x),l.addScaledVector(a,sr.y),l.addScaledVector(o,sr.z),l)}static getInterpolatedAttribute(e,t,i,r,s,a){return Lc.setScalar(0),Ic.setScalar(0),Nc.setScalar(0),Lc.fromBufferAttribute(e,t),Ic.fromBufferAttribute(e,i),Nc.fromBufferAttribute(e,r),a.setScalar(0),a.addScaledVector(Lc,s.x),a.addScaledVector(Ic,s.y),a.addScaledVector(Nc,s.z),a}static isFrontFacing(e,t,i,r){return Pi.subVectors(i,t),rr.subVectors(e,t),Pi.cross(rr).dot(r)<0}set(e,t,i){return this.a.copy(e),this.b.copy(t),this.c.copy(i),this}setFromPointsAndIndices(e,t,i,r){return this.a.copy(e[t]),this.b.copy(e[i]),this.c.copy(e[r]),this}setFromAttributeAndIndices(e,t,i,r){return this.a.fromBufferAttribute(e,t),this.b.fromBufferAttribute(e,i),this.c.fromBufferAttribute(e,r),this}clone(){return new this.constructor().copy(this)}copy(e){return this.a.copy(e.a),this.b.copy(e.b),this.c.copy(e.c),this}getArea(){return Pi.subVectors(this.c,this.b),rr.subVectors(this.a,this.b),Pi.cross(rr).length()*.5}getMidpoint(e){return e.addVectors(this.a,this.b).add(this.c).multiplyScalar(1/3)}getNormal(e){return hr.getNormal(this.a,this.b,this.c,e)}getPlane(e){return e.setFromCoplanarPoints(this.a,this.b,this.c)}getBarycoord(e,t){return hr.getBarycoord(e,this.a,this.b,this.c,t)}getInterpolation(e,t,i,r,s){return hr.getInterpolation(e,this.a,this.b,this.c,t,i,r,s)}containsPoint(e){return hr.containsPoint(e,this.a,this.b,this.c)}isFrontFacing(e){return hr.isFrontFacing(this.a,this.b,this.c,e)}intersectsBox(e){return e.intersectsTriangle(this)}closestPointToPoint(e,t){const i=this.a,r=this.b,s=this.c;let a,o;Is.subVectors(r,i),Ns.subVectors(s,i),Rc.subVectors(e,i);const l=Is.dot(Rc),c=Ns.dot(Rc);if(l<=0&&c<=0)return t.copy(i);Cc.subVectors(e,r);const u=Is.dot(Cc),f=Ns.dot(Cc);if(u>=0&&f<=u)return t.copy(r);const h=l*f-u*c;if(h<=0&&l>=0&&u<=0&&l-u>0)return a=l/(l-u),t.copy(i).addScaledVector(Is,a);Pc.subVectors(e,s);const d=Is.dot(Pc),g=Ns.dot(Pc);if(g>=0&&d<=g)return t.copy(s);const x=d*c-l*g;if(x<=0&&c>=0&&g<=0)return o=c/(c-g),t.copy(i).addScaledVector(Ns,o);const m=u*g-d*f;if(m<=0&&f-u>=0&&d-g>=0)return Zh.subVectors(s,r),o=(f-u)/(f-u+(d-g)),t.copy(r).addScaledVector(Zh,o);const v=1/(m+x+h);return a=x*v,o=h*v,t.copy(i).addScaledVector(Is,a).addScaledVector(Ns,o)}equals(e){return e.a.equals(this.a)&&e.b.equals(this.b)&&e.c.equals(this.c)}}class Zr{constructor(e=new K(1/0,1/0,1/0),t=new K(-1/0,-1/0,-1/0)){this.isBox3=!0,this.min=e,this.max=t}set(e,t){return this.min.copy(e),this.max.copy(t),this}setFromArray(e){this.makeEmpty();for(let t=0,i=e.length;t<i;t+=3)this.expandByPoint(Li.fromArray(e,t));return this}setFromBufferAttribute(e){this.makeEmpty();for(let t=0,i=e.count;t<i;t++)this.expandByPoint(Li.fromBufferAttribute(e,t));return this}setFromPoints(e){this.makeEmpty();for(let t=0,i=e.length;t<i;t++)this.expandByPoint(e[t]);return this}setFromCenterAndSize(e,t){const i=Li.copy(t).multiplyScalar(.5);return this.min.copy(e).sub(i),this.max.copy(e).add(i),this}setFromObject(e,t=!1){return this.makeEmpty(),this.expandByObject(e,t)}clone(){return new this.constructor().copy(this)}copy(e){return this.min.copy(e.min),this.max.copy(e.max),this}makeEmpty(){return this.min.x=this.min.y=this.min.z=1/0,this.max.x=this.max.y=this.max.z=-1/0,this}isEmpty(){return this.max.x<this.min.x||this.max.y<this.min.y||this.max.z<this.min.z}getCenter(e){return this.isEmpty()?e.set(0,0,0):e.addVectors(this.min,this.max).multiplyScalar(.5)}getSize(e){return this.isEmpty()?e.set(0,0,0):e.subVectors(this.max,this.min)}expandByPoint(e){return this.min.min(e),this.max.max(e),this}expandByVector(e){return this.min.sub(e),this.max.add(e),this}expandByScalar(e){return this.min.addScalar(-e),this.max.addScalar(e),this}expandByObject(e,t=!1){e.updateWorldMatrix(!1,!1);const i=e.geometry;if(i!==void 0){const s=i.getAttribute("position");if(t===!0&&s!==void 0&&e.isInstancedMesh!==!0&&e.isBatchedMesh!==!0)for(let a=0,o=s.count;a<o;a++)e.isMesh===!0?e.getVertexPosition(a,Li):Li.fromBufferAttribute(s,a),Li.applyMatrix4(e.matrixWorld),this.expandByPoint(Li);else e.boundingBox!==void 0?(e.boundingBox===null&&e.computeBoundingBox(),Uo.copy(e.boundingBox)):(i.boundingBox===null&&i.computeBoundingBox(),Uo.copy(i.boundingBox)),Uo.applyMatrix4(e.matrixWorld),this.union(Uo)}const r=e.children;for(let s=0,a=r.length;s<a;s++)this.expandByObject(r[s],t);return this}containsPoint(e){return e.x>=this.min.x&&e.x<=this.max.x&&e.y>=this.min.y&&e.y<=this.max.y&&e.z>=this.min.z&&e.z<=this.max.z}containsBox(e){return this.min.x<=e.min.x&&e.max.x<=this.max.x&&this.min.y<=e.min.y&&e.max.y<=this.max.y&&this.min.z<=e.min.z&&e.max.z<=this.max.z}getParameter(e,t){return t.set((e.x-this.min.x)/(this.max.x-this.min.x),(e.y-this.min.y)/(this.max.y-this.min.y),(e.z-this.min.z)/(this.max.z-this.min.z))}intersectsBox(e){return e.max.x>=this.min.x&&e.min.x<=this.max.x&&e.max.y>=this.min.y&&e.min.y<=this.max.y&&e.max.z>=this.min.z&&e.min.z<=this.max.z}intersectsSphere(e){return e.isEmpty()?!1:(this.clampPoint(e.center,Li),Li.distanceToSquared(e.center)<=e.radius*e.radius)}intersectsPlane(e){let t,i;return e.normal.x>0?(t=e.normal.x*this.min.x,i=e.normal.x*this.max.x):(t=e.normal.x*this.max.x,i=e.normal.x*this.min.x),e.normal.y>0?(t+=e.normal.y*this.min.y,i+=e.normal.y*this.max.y):(t+=e.normal.y*this.max.y,i+=e.normal.y*this.min.y),e.normal.z>0?(t+=e.normal.z*this.min.z,i+=e.normal.z*this.max.z):(t+=e.normal.z*this.max.z,i+=e.normal.z*this.min.z),t<=-e.constant&&i>=-e.constant}intersectsTriangle(e){if(this.isEmpty()||(this.getCenter(Ia),Fo.subVectors(this.max,Ia),Ds.subVectors(e.a,Ia),Us.subVectors(e.b,Ia),Fs.subVectors(e.c,Ia),!Dc(NM,Ds,Us,Fs,Fo)))return!1;Pr.subVectors(Us,Ds),Lr.subVectors(Fs,Us),ns.subVectors(Ds,Fs);let t=[0,-Pr.z,Pr.y,0,-Lr.z,Lr.y,0,-ns.z,ns.y,Pr.z,0,-Pr.x,Lr.z,0,-Lr.x,ns.z,0,-ns.x,-Pr.y,Pr.x,0,-Lr.y,Lr.x,0,-ns.y,ns.x,0];return Dc(t,Ds,Us,Fs,Fo)?(Oo.crossVectors(Pr,Lr),t=[Oo.x,Oo.y,Oo.z],Dc(t,Ds,Us,Fs,Fo)):!1}clampPoint(e,t){return t.copy(e).clamp(this.min,this.max)}distanceToPoint(e){return this.clampPoint(e,Li).distanceTo(e)}getBoundingSphere(e){return this.isEmpty()?e.makeEmpty():(this.getCenter(e.center),e.radius=this.getSize(Li).length()*.5),e}intersect(e){return this.min.max(e.min),this.max.min(e.max),this.isEmpty()&&this.makeEmpty(),this}union(e){return this.min.min(e.min),this.max.max(e.max),this}applyMatrix4(e){return this.isEmpty()?this:(ar[0].set(this.min.x,this.min.y,this.min.z).applyMatrix4(e),ar[1].set(this.min.x,this.min.y,this.max.z).applyMatrix4(e),ar[2].set(this.min.x,this.max.y,this.min.z).applyMatrix4(e),ar[3].set(this.min.x,this.max.y,this.max.z).applyMatrix4(e),ar[4].set(this.max.x,this.min.y,this.min.z).applyMatrix4(e),ar[5].set(this.max.x,this.min.y,this.max.z).applyMatrix4(e),ar[6].set(this.max.x,this.max.y,this.min.z).applyMatrix4(e),ar[7].set(this.max.x,this.max.y,this.max.z).applyMatrix4(e),this.setFromPoints(ar),this)}translate(e){return this.min.add(e),this.max.add(e),this}equals(e){return e.min.equals(this.min)&&e.max.equals(this.max)}toJSON(){return{min:this.min.toArray(),max:this.max.toArray()}}fromJSON(e){return this.min.fromArray(e.min),this.max.fromArray(e.max),this}}const ar=[new K,new K,new K,new K,new K,new K,new K,new K],Li=new K,Uo=new Zr,Ds=new K,Us=new K,Fs=new K,Pr=new K,Lr=new K,ns=new K,Ia=new K,Fo=new K,Oo=new K,is=new K,NM=[1,0,0,0,1,0,0,0,1];function Dc(n,e,t,i,r){for(let s=0,a=n.length-3;s<=a;s+=3){is.fromArray(n,s);const o=r.x*Math.abs(is.x)+r.y*Math.abs(is.y)+r.z*Math.abs(is.z),l=e.dot(is),c=t.dot(is),u=i.dot(is);if(Math.max(-Math.max(l,c,u),Math.min(l,c,u))>o)return!1}return!0}const sn=new K,zo=new Ge;let DM=0;class Ji extends Es{constructor(e,t,i=!1){if(super(),Array.isArray(e))throw new TypeError("THREE.BufferAttribute: array should be a Typed Array.");this.isBufferAttribute=!0,Object.defineProperty(this,"id",{value:DM++}),this.name="",this.array=e,this.itemSize=t,this.count=e!==void 0?e.length/t:0,this.normalized=i,this.usage=Em,this.updateRanges=[],this.gpuType=mi,this.version=0,this._normalizationScale=e!==void 0?jl(e):void 0}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.name=e.name,this.array=new e.array.constructor(e.array),this.itemSize=e.itemSize,this.count=e.count,this.normalized=e.normalized,this.usage=e.usage,this.gpuType=e.gpuType,this._normalizationScale=e._normalizationScale,this}copyAt(e,t,i){e*=this.itemSize,i*=t.itemSize;for(let r=0,s=this.itemSize;r<s;r++)this.array[e+r]=t.array[i+r];return this}copyArray(e){return this.array.set(e),this}applyMatrix3(e){if(this.itemSize===2)for(let t=0,i=this.count;t<i;t++)zo.fromBufferAttribute(this,t),zo.applyMatrix3(e),this.setXY(t,zo.x,zo.y);else if(this.itemSize===3)for(let t=0,i=this.count;t<i;t++)sn.fromBufferAttribute(this,t),sn.applyMatrix3(e),this.setXYZ(t,sn.x,sn.y,sn.z);return this}applyMatrix4(e){for(let t=0,i=this.count;t<i;t++)sn.fromBufferAttribute(this,t),sn.applyMatrix4(e),this.setXYZ(t,sn.x,sn.y,sn.z);return this}applyNormalMatrix(e){for(let t=0,i=this.count;t<i;t++)sn.fromBufferAttribute(this,t),sn.applyNormalMatrix(e),this.setXYZ(t,sn.x,sn.y,sn.z);return this}transformDirection(e){for(let t=0,i=this.count;t<i;t++)sn.fromBufferAttribute(this,t),sn.transformDirection(e),this.setXYZ(t,sn.x,sn.y,sn.z);return this}set(e,t=0){return this.array.set(e,t),this}getComponent(e,t){let i=this.array[e*this.itemSize+t];return this.normalized&&(i=this._denormalize(i)),i}setComponent(e,t,i){return this.normalized&&(i=this._normalize(i)),this.array[e*this.itemSize+t]=i,this}getX(e){let t=this.array[e*this.itemSize];return this.normalized&&(t=this._denormalize(t)),t}setX(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize]=t,this}getY(e){let t=this.array[e*this.itemSize+1];return this.normalized&&(t=this._denormalize(t)),t}setY(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize+1]=t,this}getZ(e){let t=this.array[e*this.itemSize+2];return this.normalized&&(t=this._denormalize(t)),t}setZ(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize+2]=t,this}getW(e){let t=this.array[e*this.itemSize+3];return this.normalized&&(t=this._denormalize(t)),t}setW(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize+3]=t,this}setXY(e,t,i){return e*=this.itemSize,this.normalized&&(t=this._normalize(t),i=this._normalize(i)),this.array[e+0]=t,this.array[e+1]=i,this}setXYZ(e,t,i,r){return e*=this.itemSize,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r)),this.array[e+0]=t,this.array[e+1]=i,this.array[e+2]=r,this}setXYZW(e,t,i,r,s){return e*=this.itemSize,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r),s=this._normalize(s)),this.array[e+0]=t,this.array[e+1]=i,this.array[e+2]=r,this.array[e+3]=s,this}onUpload(e){return this.onUploadCallback=e,this}clone(){return new this.constructor(this.array,this.itemSize).copy(this)}toJSON(){const e={itemSize:this.itemSize,type:this.array.constructor.name,array:Array.from(this.array),normalized:this.normalized};return e.name=this.name,e.usage=this.usage,e.gpuType=this.gpuType,e}dispose(){this.dispatchEvent({type:"dispose"})}_denormalize(e){const t=this._normalizationScale;return t!==void 0?Math.max(e/t,-1):Am(e,this.array)}_normalize(e){const t=this._normalizationScale;return t!==void 0?Math.round(e*t):Rm(e,this.array)}}class Nm extends Ji{constructor(e,t,i){super(new Uint16Array(e),t,i)}}class Dm extends Ji{constructor(e,t,i){super(new Uint32Array(e),t,i)}}class Ht extends Ji{constructor(e,t,i){super(new Float32Array(e),t,i)}}const UM=new Zr,Na=new K,Uc=new K;class wa{constructor(e=new K,t=-1){this.isSphere=!0,this.center=e,this.radius=t}set(e,t){return this.center.copy(e),this.radius=t,this}setFromPoints(e,t){const i=this.center;t!==void 0?i.copy(t):UM.setFromPoints(e).getCenter(i);let r=0;for(let s=0,a=e.length;s<a;s++)r=Math.max(r,i.distanceToSquared(e[s]));return this.radius=Math.sqrt(r),this}copy(e){return this.center.copy(e.center),this.radius=e.radius,this}isEmpty(){return this.radius<0}makeEmpty(){return this.center.set(0,0,0),this.radius=-1,this}containsPoint(e){return this.radius>=0&&e.distanceToSquared(this.center)<=this.radius*this.radius}distanceToPoint(e){return e.distanceTo(this.center)-this.radius}intersectsSphere(e){if(this.isEmpty()||e.isEmpty())return!1;const t=this.radius+e.radius;return e.center.distanceToSquared(this.center)<=t*t}intersectsBox(e){return e.intersectsSphere(this)}intersectsPlane(e){return Math.abs(e.distanceToPoint(this.center))<=this.radius}clampPoint(e,t){const i=this.center.distanceToSquared(e);return t.copy(e),i>this.radius*this.radius&&(t.sub(this.center).normalize(),t.multiplyScalar(this.radius).add(this.center)),t}getBoundingBox(e){return this.isEmpty()?(e.makeEmpty(),e):(e.set(this.center,this.center),e.expandByScalar(this.radius),e)}applyMatrix4(e){return this.center.applyMatrix4(e),this.radius=this.radius*e.getMaxScaleOnAxis(),this}translate(e){return this.center.add(e),this}expandByPoint(e){if(this.isEmpty())return this.center.copy(e),this.radius=0,this;Na.subVectors(e,this.center);const t=Na.lengthSq();if(t>this.radius*this.radius){const i=Math.sqrt(t),r=(i-this.radius)*.5;this.center.addScaledVector(Na,r/i),this.radius+=r}return this}union(e){return e.isEmpty()?this:this.isEmpty()?(this.copy(e),this):(this.center.equals(e.center)===!0?this.radius=Math.max(this.radius,e.radius):(Uc.subVectors(e.center,this.center).setLength(e.radius),this.expandByPoint(Na.copy(e.center).add(Uc)),this.expandByPoint(Na.copy(e.center).sub(Uc))),this)}equals(e){return e.center.equals(this.center)&&e.radius===this.radius}clone(){return new this.constructor().copy(this)}toJSON(){return{radius:this.radius,center:this.center.toArray()}}fromJSON(e){return this.radius=e.radius,this.center.fromArray(e.center),this}}let FM=0;const ui=new Ft,Fc=new ln,Os=new K,Kn=new Zr,Da=new Zr,Bi=new K,Bo=new K,ko=new K;class In extends Es{constructor(){super(),this.isBufferGeometry=!0,Object.defineProperty(this,"id",{value:FM++}),this.uuid=Yr(),this.name="",this.type="BufferGeometry",this.index=null,this.indirect=null,this.indirectOffset=0,this.attributes={},this.morphAttributes={},this.morphTargetsRelative=!1,this.groups=[],this.boundingBox=null,this.boundingSphere=null,this.drawRange={start:0,count:1/0},this.userData={},this._transformed=!1}getIndex(){return this.index}setIndex(e){return Array.isArray(e)?this.index=new(mM(e)?Dm:Nm)(e,1):this.index=e,this}setIndirect(e,t=0){return this.indirect=e,this.indirectOffset=t,this}getIndirect(){return this.indirect}getAttribute(e){return this.attributes[e]}setAttribute(e,t){return this.attributes[e]=t,this}deleteAttribute(e){return delete this.attributes[e],this}hasAttribute(e){return this.attributes[e]!==void 0}addGroup(e,t,i=0){this.groups.push({start:e,count:t,materialIndex:i})}clearGroups(){this.groups=[]}setDrawRange(e,t){this.drawRange.start=e,this.drawRange.count=t}applyMatrix4(e){const t=this.attributes.position;t!==void 0&&(t.applyMatrix4(e),t.needsUpdate=!0);const i=this.attributes.normal;if(i!==void 0){const s=new mt().getNormalMatrix(e);i.applyNormalMatrix(s),i.needsUpdate=!0}const r=this.attributes.tangent;return r!==void 0&&(r.transformDirection(e),r.needsUpdate=!0),this.boundingBox!==null&&this.computeBoundingBox(),this.boundingSphere!==null&&this.computeBoundingSphere(),this._transformed=!0,this}applyQuaternion(e){return ui.makeRotationFromQuaternion(e),this.applyMatrix4(ui),this}rotateX(e){return ui.makeRotationX(e),this.applyMatrix4(ui),this}rotateY(e){return ui.makeRotationY(e),this.applyMatrix4(ui),this}rotateZ(e){return ui.makeRotationZ(e),this.applyMatrix4(ui),this}translate(e,t,i){return ui.makeTranslation(e,t,i),this.applyMatrix4(ui),this}scale(e,t,i){return ui.makeScale(e,t,i),this.applyMatrix4(ui),this}lookAt(e){return Fc.lookAt(e),Fc.updateMatrix(),this.applyMatrix4(Fc.matrix),this}center(){return this.computeBoundingBox(),this.boundingBox.getCenter(Os).negate(),this.translate(Os.x,Os.y,Os.z),this}setFromPoints(e){const t=this.getAttribute("position");if(t===void 0){const i=[];for(let r=0,s=e.length;r<s;r++){const a=e[r];i.push(a.x,a.y,a.z||0)}this.setAttribute("position",new Ht(i,3))}else{const i=Math.min(e.length,t.count);for(let r=0;r<i;r++){const s=e[r];t.setXYZ(r,s.x,s.y,s.z||0)}e.length>t.count&&pt("BufferGeometry: Buffer size too small for points data. Use .dispose() and create a new geometry."),t.needsUpdate=!0}return this}computeBoundingBox(){this.boundingBox===null&&(this.boundingBox=new Zr);const e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute){Ct("BufferGeometry.computeBoundingBox(): GLBufferAttribute requires a manual bounding box.",this),this.boundingBox.set(new K(-1/0,-1/0,-1/0),new K(1/0,1/0,1/0));return}if(e!==void 0){if(this.boundingBox.setFromBufferAttribute(e),t)for(let i=0,r=t.length;i<r;i++){const s=t[i];Kn.setFromBufferAttribute(s),this.morphTargetsRelative?(Bo.addVectors(this.boundingBox.min,Kn.min),ko.addVectors(this.boundingBox.max,Kn.max),this.boundingBox.expandByPoint(Bo),this.boundingBox.expandByPoint(ko)):(this.boundingBox.expandByPoint(Kn.min),this.boundingBox.expandByPoint(Kn.max))}}else this.boundingBox.makeEmpty();(isNaN(this.boundingBox.min.x)||isNaN(this.boundingBox.min.y)||isNaN(this.boundingBox.min.z))&&Ct('BufferGeometry.computeBoundingBox(): Computed min/max have NaN values. The "position" attribute is likely to have NaN values.',this)}computeBoundingSphere(){this.boundingSphere===null&&(this.boundingSphere=new wa);const e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute){Ct("BufferGeometry.computeBoundingSphere(): GLBufferAttribute requires a manual bounding sphere.",this),this.boundingSphere.set(new K,1/0);return}if(e){const i=this.boundingSphere.center;if(Kn.setFromBufferAttribute(e),t)for(let s=0,a=t.length;s<a;s++){const o=t[s];Da.setFromBufferAttribute(o),this.morphTargetsRelative?(Bo.addVectors(Kn.min,Da.min),ko.addVectors(Kn.max,Da.max),Kn.expandByPoint(Bo),Kn.expandByPoint(ko)):(Kn.expandByPoint(Da.min),Kn.expandByPoint(Da.max))}Kn.getCenter(i);let r=0;for(let s=0,a=e.count;s<a;s++)Bi.fromBufferAttribute(e,s),r=Math.max(r,i.distanceToSquared(Bi));if(t)for(let s=0,a=t.length;s<a;s++){const o=t[s],l=this.morphTargetsRelative;for(let c=0,u=o.count;c<u;c++)Bi.fromBufferAttribute(o,c),l&&(Os.fromBufferAttribute(e,c),Bi.add(Os)),r=Math.max(r,i.distanceToSquared(Bi))}this.boundingSphere.radius=Math.sqrt(r),isNaN(this.boundingSphere.radius)&&Ct('BufferGeometry.computeBoundingSphere(): Computed radius is NaN. The "position" attribute is likely to have NaN values.',this)}}computeTangents(){const e=this.index,t=this.attributes;if(e===null||t.position===void 0||t.normal===void 0||t.uv===void 0){Ct("BufferGeometry: .computeTangents() failed. Missing required attributes (index, position, normal or uv)");return}const i=t.position,r=t.normal,s=t.uv;let a=this.getAttribute("tangent");(a===void 0||a.count!==i.count)&&(a=new Ji(new Float32Array(4*i.count),4),this.setAttribute("tangent",a));const o=[],l=[],c=new Uint8Array(i.count);for(let U=0;U<i.count;U++)o[U]=new K,l[U]=new K;const u=new K,f=new K,h=new K,d=new Ge,g=new Ge,x=new Ge,m=new K,v=new K;function M(U,C,I){c[U]=c[C]=c[I]=1,u.fromBufferAttribute(i,U),f.fromBufferAttribute(i,C),h.fromBufferAttribute(i,I),d.fromBufferAttribute(s,U),g.fromBufferAttribute(s,C),x.fromBufferAttribute(s,I),f.sub(u),h.sub(u),g.sub(d),x.sub(d);const z=1/(g.x*x.y-x.x*g.y);isFinite(z)&&(m.copy(f).multiplyScalar(x.y).addScaledVector(h,-g.y).multiplyScalar(z),v.copy(h).multiplyScalar(g.x).addScaledVector(f,-x.x).multiplyScalar(z),o[U].add(m),o[C].add(m),o[I].add(m),l[U].add(v),l[C].add(v),l[I].add(v))}let E=this.groups;E.length===0&&(E=[{start:0,count:e.count}]);for(let U=0,C=E.length;U<C;++U){const I=E[U],z=I.start,D=I.count;for(let G=z,k=Math.min(e.count,z+D);G<k;G+=3)M(e.getX(G+0),e.getX(G+1),e.getX(G+2))}const S=new K,R=new K,w=new K,_=new K;function b(U){w.fromBufferAttribute(r,U),_.copy(w);const C=o[U];S.copy(C),S.sub(w.multiplyScalar(w.dot(C))).normalize(),S.lengthSq()===0&&(Math.abs(_.x)<.9?S.set(1,0,0):S.set(0,1,0),S.crossVectors(_,S).normalize()),R.crossVectors(_,C);const z=R.dot(l[U])<0?-1:1;a.setXYZW(U,S.x,S.y,S.z,z)}for(let U=0,C=i.count;U<C;++U)c[U]&&b(U);this._transformed=!0}computeVertexNormals(){const e=this.index,t=this.getAttribute("position");if(t!==void 0){let i=this.getAttribute("normal");if(i===void 0||i.count!==t.count)i=new Ji(new Float32Array(t.count*3),3),this.setAttribute("normal",i);else for(let h=0,d=i.count;h<d;h++)i.setXYZ(h,0,0,0);const r=new K,s=new K,a=new K,o=new K,l=new K,c=new K,u=new K,f=new K;if(e)for(let h=0,d=e.count;h<d;h+=3){const g=e.getX(h+0),x=e.getX(h+1),m=e.getX(h+2);r.fromBufferAttribute(t,g),s.fromBufferAttribute(t,x),a.fromBufferAttribute(t,m),u.subVectors(a,s),f.subVectors(r,s),u.cross(f),o.fromBufferAttribute(i,g),l.fromBufferAttribute(i,x),c.fromBufferAttribute(i,m),o.add(u),l.add(u),c.add(u),i.setXYZ(g,o.x,o.y,o.z),i.setXYZ(x,l.x,l.y,l.z),i.setXYZ(m,c.x,c.y,c.z)}else for(let h=0,d=t.count;h<d;h+=3)r.fromBufferAttribute(t,h+0),s.fromBufferAttribute(t,h+1),a.fromBufferAttribute(t,h+2),u.subVectors(a,s),f.subVectors(r,s),u.cross(f),i.setXYZ(h+0,u.x,u.y,u.z),i.setXYZ(h+1,u.x,u.y,u.z),i.setXYZ(h+2,u.x,u.y,u.z);this.normalizeNormals(),i.needsUpdate=!0}}normalizeNormals(){const e=this.attributes.normal;for(let t=0,i=e.count;t<i;t++)Bi.fromBufferAttribute(e,t),Bi.normalize(),e.setXYZ(t,Bi.x,Bi.y,Bi.z)}toNonIndexed(){function e(o,l){const c=o.array,u=o.itemSize,f=o.normalized,h=new c.constructor(l.length*u);let d=0,g=0;for(let x=0,m=l.length;x<m;x++){o.isInterleavedBufferAttribute?d=l[x]*o.data.stride+o.offset:d=l[x]*u;for(let v=0;v<u;v++)h[g++]=c[d++]}return new Ji(h,u,f)}if(this.index===null)return pt("BufferGeometry.toNonIndexed(): BufferGeometry is already non-indexed."),this;const t=new In,i=this.index.array,r=this.attributes;for(const o in r){const l=r[o],c=e(l,i);t.setAttribute(o,c)}const s=this.morphAttributes;for(const o in s){const l=[],c=s[o];for(let u=0,f=c.length;u<f;u++){const h=c[u],d=e(h,i);l.push(d)}t.morphAttributes[o]=l}t.morphTargetsRelative=this.morphTargetsRelative;const a=this.groups;for(let o=0,l=a.length;o<l;o++){const c=a[o];t.addGroup(c.start,c.count,c.materialIndex)}return t}toJSON(){const e={metadata:{version:4.7,type:"BufferGeometry",generator:"BufferGeometry.toJSON"}};if(e.uuid=this.uuid,e.type=this.parameters!==void 0&&this._transformed===!0?"BufferGeometry":this.type,e.name=this.name,Object.keys(this.userData).length>0&&(e.userData=this.userData),this.parameters!==void 0&&this._transformed!==!0){const l=this.parameters;for(const c in l)l[c]!==void 0&&(e[c]=l[c]);return e}e.data={attributes:{}};const t=this.index;t!==null&&(e.data.index={type:t.array.constructor.name,array:Array.prototype.slice.call(t.array)});const i=this.attributes;for(const l in i){const c=i[l];e.data.attributes[l]=c.toJSON(e.data)}const r={};let s=!1;for(const l in this.morphAttributes){const c=this.morphAttributes[l],u=[];for(let f=0,h=c.length;f<h;f++){const d=c[f];u.push(d.toJSON(e.data))}u.length>0&&(r[l]=u,s=!0)}s&&(e.data.morphAttributes=r,e.data.morphTargetsRelative=this.morphTargetsRelative);const a=this.groups;a.length>0&&(e.data.groups=JSON.parse(JSON.stringify(a)));const o=this.boundingSphere;return o!==null&&(e.data.boundingSphere=o.toJSON()),e}clone(){return new this.constructor().copy(this)}copy(e){this.index=null,this.attributes={},this.morphAttributes={},this.groups=[],this.boundingBox=null,this.boundingSphere=null;const t={};this.name=e.name;const i=e.index;i!==null&&this.setIndex(i.clone());const r=e.attributes;for(const c in r){const u=r[c];this.setAttribute(c,u.clone(t))}const s=e.morphAttributes;for(const c in s){const u=[],f=s[c];for(let h=0,d=f.length;h<d;h++)u.push(f[h].clone(t));this.morphAttributes[c]=u}this.morphTargetsRelative=e.morphTargetsRelative;const a=e.groups;for(let c=0,u=a.length;c<u;c++){const f=a[c];this.addGroup(f.start,f.count,f.materialIndex)}const o=e.boundingBox;o!==null&&(this.boundingBox=o.clone());const l=e.boundingSphere;return l!==null&&(this.boundingSphere=l.clone()),this.drawRange.start=e.drawRange.start,this.drawRange.count=e.drawRange.count,this.userData=e.userData,this._transformed=e._transformed,this}dispose(){this.dispatchEvent({type:"dispose"})}}class OM{constructor(e,t){this.isInterleavedBuffer=!0,this.array=e,this.stride=t,this.count=e!==void 0?e.length/t:0,this.usage=Em,this.updateRanges=[],this.version=0,this.uuid=Yr()}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.array=new e.array.constructor(e.array),this.count=e.count,this.stride=e.stride,this.usage=e.usage,this}copyAt(e,t,i){e*=this.stride,i*=t.stride;for(let r=0,s=this.stride;r<s;r++)this.array[e+r]=t.array[i+r];return this}set(e,t=0){return this.array.set(e,t),this}clone(e){e.arrayBuffers===void 0&&(e.arrayBuffers={});const t=Jh(this.array);e.arrayBuffers[t]===void 0&&(e.arrayBuffers[t]=this.array.slice(0).buffer);const i=new this.array.constructor(e.arrayBuffers[t]),r=new this.constructor(i,this.stride);return r.setUsage(this.usage),r}onUpload(e){return this.onUploadCallback=e,this}toJSON(e){e.arrayBuffers===void 0&&(e.arrayBuffers={});const t=Jh(this.array);e.arrayBuffers[t]===void 0&&(e.arrayBuffers[t]=Array.from(new Uint32Array(this.array.slice(0).buffer)));const i={uuid:this.uuid,buffer:t,type:this.array.constructor.name,stride:this.stride};return i.usage=this.usage,i}}function Jh(n){return n.buffer._uuid===void 0&&(n.buffer._uuid=Yr()),n.byteOffset===0&&n.byteLength===n.buffer.byteLength?n.buffer._uuid:n.buffer._uuid+":"+n.byteOffset+":"+n.byteLength}const Dn=new K;class Vl{constructor(e,t,i,r=!1){this.isInterleavedBufferAttribute=!0,this.name="",this.data=e,this.itemSize=t,this.offset=i,this.normalized=r,this._normalizationScale=e!==void 0?jl(e.array):void 0}get count(){return this.data.count}get array(){return this.data.array}set needsUpdate(e){this.data.needsUpdate=e}applyMatrix4(e){for(let t=0,i=this.data.count;t<i;t++)Dn.fromBufferAttribute(this,t),Dn.applyMatrix4(e),this.setXYZ(t,Dn.x,Dn.y,Dn.z);return this}applyNormalMatrix(e){for(let t=0,i=this.count;t<i;t++)Dn.fromBufferAttribute(this,t),Dn.applyNormalMatrix(e),this.setXYZ(t,Dn.x,Dn.y,Dn.z);return this}transformDirection(e){for(let t=0,i=this.count;t<i;t++)Dn.fromBufferAttribute(this,t),Dn.transformDirection(e),this.setXYZ(t,Dn.x,Dn.y,Dn.z);return this}getComponent(e,t){let i=this.array[e*this.data.stride+this.offset+t];return this.normalized&&(i=this._denormalize(i)),i}setComponent(e,t,i){return this.normalized&&(i=this._normalize(i)),this.data.array[e*this.data.stride+this.offset+t]=i,this}setX(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset]=t,this}setY(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset+1]=t,this}setZ(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset+2]=t,this}setW(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset+3]=t,this}getX(e){let t=this.data.array[e*this.data.stride+this.offset];return this.normalized&&(t=this._denormalize(t)),t}getY(e){let t=this.data.array[e*this.data.stride+this.offset+1];return this.normalized&&(t=this._denormalize(t)),t}getZ(e){let t=this.data.array[e*this.data.stride+this.offset+2];return this.normalized&&(t=this._denormalize(t)),t}getW(e){let t=this.data.array[e*this.data.stride+this.offset+3];return this.normalized&&(t=this._denormalize(t)),t}setXY(e,t,i){return e=e*this.data.stride+this.offset,this.normalized&&(t=this._normalize(t),i=this._normalize(i)),this.data.array[e+0]=t,this.data.array[e+1]=i,this}setXYZ(e,t,i,r){return e=e*this.data.stride+this.offset,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r)),this.data.array[e+0]=t,this.data.array[e+1]=i,this.data.array[e+2]=r,this}setXYZW(e,t,i,r,s){return e=e*this.data.stride+this.offset,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r),s=this._normalize(s)),this.data.array[e+0]=t,this.data.array[e+1]=i,this.data.array[e+2]=r,this.data.array[e+3]=s,this}clone(e){if(e===void 0){Gl("InterleavedBufferAttribute.clone(): Cloning an interleaved buffer attribute will de-interleave buffer data.");const t=[];for(let i=0;i<this.count;i++){const r=i*this.data.stride+this.offset;for(let s=0;s<this.itemSize;s++)t.push(this.data.array[r+s])}return new Ji(new this.array.constructor(t),this.itemSize,this.normalized)}else return e.interleavedBuffers===void 0&&(e.interleavedBuffers={}),e.interleavedBuffers[this.data.uuid]===void 0&&(e.interleavedBuffers[this.data.uuid]=this.data.clone(e)),new Vl(e.interleavedBuffers[this.data.uuid],this.itemSize,this.offset,this.normalized)}toJSON(e){if(e===void 0){Gl("InterleavedBufferAttribute.toJSON(): Serializing an interleaved buffer attribute will de-interleave buffer data.");const t=[];for(let i=0;i<this.count;i++){const r=i*this.data.stride+this.offset;for(let s=0;s<this.itemSize;s++)t.push(this.data.array[r+s])}return{itemSize:this.itemSize,type:this.array.constructor.name,array:t,normalized:this.normalized}}else return e.interleavedBuffers===void 0&&(e.interleavedBuffers={}),e.interleavedBuffers[this.data.uuid]===void 0&&(e.interleavedBuffers[this.data.uuid]=this.data.toJSON(e)),{isInterleavedBufferAttribute:!0,itemSize:this.itemSize,data:this.data.uuid,offset:this.offset,normalized:this.normalized}}_denormalize(e){const t=this._normalizationScale;return t!==void 0?Math.max(e/t,-1):Am(e,this.data.array)}_normalize(e){const t=this._normalizationScale;return t!==void 0?Math.round(e*t):Rm(e,this.data.array)}}const Oc=new K,zM=new K,BM=new mt;class Dr{constructor(e=new K(1,0,0),t=0){this.isPlane=!0,this.normal=e,this.constant=t}set(e,t){return this.normal.copy(e),this.constant=t,this}setComponents(e,t,i,r){return this.normal.set(e,t,i),this.constant=r,this}setFromNormalAndCoplanarPoint(e,t){return this.normal.copy(e),this.constant=-t.dot(this.normal),this}setFromCoplanarPoints(e,t,i){const r=Oc.subVectors(i,t).cross(zM.subVectors(e,t)).normalize();return this.setFromNormalAndCoplanarPoint(r,e),this}copy(e){return this.normal.copy(e.normal),this.constant=e.constant,this}normalize(){const e=1/this.normal.length();return this.normal.multiplyScalar(e),this.constant*=e,this}negate(){return this.constant*=-1,this.normal.negate(),this}distanceToPoint(e){return this.normal.dot(e)+this.constant}distanceToSphere(e){return this.distanceToPoint(e.center)-e.radius}projectPoint(e,t){return t.copy(e).addScaledVector(this.normal,-this.distanceToPoint(e))}intersectLine(e,t,i=!0){const r=e.delta(Oc),s=this.normal.dot(r);if(s===0)return this.distanceToPoint(e.start)===0?t.copy(e.start):null;const a=-(e.start.dot(this.normal)+this.constant)/s;return i===!0&&(a<0||a>1)?null:t.copy(e.start).addScaledVector(r,a)}intersectsLine(e){const t=this.distanceToPoint(e.start),i=this.distanceToPoint(e.end);return t<0&&i>0||i<0&&t>0}intersectsBox(e){return e.intersectsPlane(this)}intersectsSphere(e){return e.intersectsPlane(this)}coplanarPoint(e){return e.copy(this.normal).multiplyScalar(-this.constant)}applyMatrix4(e,t){const i=t||BM.getNormalMatrix(e),r=this.coplanarPoint(Oc).applyMatrix4(e),s=this.normal.applyMatrix3(i).normalize();return this.constant=-r.dot(s),this}translate(e){return this.constant-=e.dot(this.normal),this}equals(e){return e.normal.equals(this.normal)&&e.constant===this.constant}clone(){return new this.constructor().copy(this)}toJSON(){return{normal:this.normal.toArray(),constant:this.constant}}fromJSON(e){return this.normal.fromArray(e.normal),this.constant=e.constant,this}}let kM=0;class Jr extends Es{constructor(){super(),this.isMaterial=!0,Object.defineProperty(this,"id",{value:kM++}),this.uuid=Yr(),this.name="",this.type="Material",this.blending=Qa,this.side=Ms,this.vertexColors=!1,this.opacity=1,this.transparent=!1,this.alphaHash=!1,this.blendSrc=Df,this.blendDst=lm,this.blendEquation=as,this.blendSrcAlpha=null,this.blendDstAlpha=null,this.blendEquationAlpha=null,this.blendColor=new bt(0,0,0),this.blendAlpha=0,this.depthFunc=uo,this.depthTest=!0,this.depthWrite=!0,this.stencilWriteMask=255,this.stencilFunc=cM,this.stencilRef=0,this.stencilFuncMask=255,this.stencilFail=mc,this.stencilZFail=mc,this.stencilZPass=mc,this.stencilWrite=!1,this.clippingPlanes=null,this.clipIntersection=!1,this.clipShadows=!1,this.shadowSide=null,this.colorWrite=!0,this.precision=null,this.polygonOffset=!1,this.polygonOffsetFactor=0,this.polygonOffsetUnits=0,this.dithering=!1,this.alphaToCoverage=!1,this.premultipliedAlpha=!1,this.forceSinglePass=!1,this.allowOverride=!0,this.visible=!0,this.toneMapped=!0,this.userData={},this.version=0,this._alphaTest=0}get alphaTest(){return this._alphaTest}set alphaTest(e){this._alphaTest>0!=e>0&&this.version++,this._alphaTest=e}onBeforeRender(){}onBeforeCompile(){}customProgramCacheKey(){return this.onBeforeCompile.toString()}setValues(e){if(e!==void 0)for(const t in e){const i=e[t];if(i===void 0){pt(`Material: parameter '${t}' has value of undefined.`);continue}const r=this[t];if(r===void 0){pt(`Material: '${t}' is not a property of THREE.${this.type}.`);continue}r&&r.isColor?r.set(i):r&&r.isVector2&&i&&i.isVector2||r&&r.isEuler&&i&&i.isEuler||r&&r.isVector3&&i&&i.isVector3?r.copy(i):this[t]=i}}toJSON(e){const t=e===void 0||typeof e=="string";t&&(e={textures:{},images:{}});const i={metadata:{version:4.7,type:"Material",generator:"Material.toJSON"}};i.uuid=this.uuid,i.type=this.type,i.blending=this.blending,i.side=this.side,i.shadowSide=this.shadowSide,i.vertexColors=this.vertexColors,i.opacity=this.opacity,i.transparent=this.transparent,i.blendSrc=this.blendSrc,i.blendDst=this.blendDst,i.blendEquation=this.blendEquation,i.blendSrcAlpha=this.blendSrcAlpha,i.blendDstAlpha=this.blendDstAlpha,i.blendEquationAlpha=this.blendEquationAlpha,i.blendColor=this.blendColor.getHex(),i.blendAlpha=this.blendAlpha,i.depthFunc=this.depthFunc,i.depthTest=this.depthTest,i.depthWrite=this.depthWrite,i.colorWrite=this.colorWrite,i.clipIntersection=this.clipIntersection,i.clipShadows=this.clipShadows,i.stencilWriteMask=this.stencilWriteMask,i.stencilFunc=this.stencilFunc,i.stencilRef=this.stencilRef,i.stencilFuncMask=this.stencilFuncMask,i.stencilFail=this.stencilFail,i.stencilZFail=this.stencilZFail,i.stencilZPass=this.stencilZPass,i.stencilWrite=this.stencilWrite,i.polygonOffset=this.polygonOffset,i.polygonOffsetFactor=this.polygonOffsetFactor,i.polygonOffsetUnits=this.polygonOffsetUnits,i.dithering=this.dithering,i.alphaTest=this.alphaTest,i.alphaHash=this.alphaHash,i.alphaToCoverage=this.alphaToCoverage,i.premultipliedAlpha=this.premultipliedAlpha,i.forceSinglePass=this.forceSinglePass,i.allowOverride=this.allowOverride,i.visible=this.visible,i.toneMapped=this.toneMapped,i.name=this.name,this.color&&this.color.isColor&&(i.color=this.color.getHex()),this.roughness!==void 0&&(i.roughness=this.roughness),this.metalness!==void 0&&(i.metalness=this.metalness),this.sheen!==void 0&&(i.sheen=this.sheen),this.sheenColor&&this.sheenColor.isColor&&(i.sheenColor=this.sheenColor.getHex()),this.sheenRoughness!==void 0&&(i.sheenRoughness=this.sheenRoughness),this.emissive&&this.emissive.isColor&&(i.emissive=this.emissive.getHex()),this.emissiveIntensity!==void 0&&(i.emissiveIntensity=this.emissiveIntensity),this.specular&&this.specular.isColor&&(i.specular=this.specular.getHex()),this.specularIntensity!==void 0&&(i.specularIntensity=this.specularIntensity),this.specularColor&&this.specularColor.isColor&&(i.specularColor=this.specularColor.getHex()),this.shininess!==void 0&&(i.shininess=this.shininess),this.clearcoat!==void 0&&(i.clearcoat=this.clearcoat),this.clearcoatRoughness!==void 0&&(i.clearcoatRoughness=this.clearcoatRoughness),this.diffuseRoughness!==void 0&&(i.diffuseRoughness=this.diffuseRoughness),this.diffuseRoughnessMap&&this.diffuseRoughnessMap.isTexture&&(i.diffuseRoughnessMap=this.diffuseRoughnessMap.toJSON(e).uuid),this.clearcoatMap&&this.clearcoatMap.isTexture&&(i.clearcoatMap=this.clearcoatMap.toJSON(e).uuid),this.clearcoatRoughnessMap&&this.clearcoatRoughnessMap.isTexture&&(i.clearcoatRoughnessMap=this.clearcoatRoughnessMap.toJSON(e).uuid),this.clearcoatNormalMap&&this.clearcoatNormalMap.isTexture&&(i.clearcoatNormalMap=this.clearcoatNormalMap.toJSON(e).uuid,i.clearcoatNormalScale=this.clearcoatNormalScale.toArray()),this.sheenColorMap&&this.sheenColorMap.isTexture&&(i.sheenColorMap=this.sheenColorMap.toJSON(e).uuid),this.sheenRoughnessMap&&this.sheenRoughnessMap.isTexture&&(i.sheenRoughnessMap=this.sheenRoughnessMap.toJSON(e).uuid),this.dispersion!==void 0&&(i.dispersion=this.dispersion),this.retroreflectivity!==void 0&&(i.retroreflectivity=this.retroreflectivity),this.iridescence!==void 0&&(i.iridescence=this.iridescence),this.iridescenceIOR!==void 0&&(i.iridescenceIOR=this.iridescenceIOR),this.iridescenceThicknessMinimum!==void 0&&(i.iridescenceThicknessMinimum=this.iridescenceThicknessMinimum),this.iridescenceThicknessMaximum!==void 0&&(i.iridescenceThicknessMaximum=this.iridescenceThicknessMaximum),this.iridescenceMap&&this.iridescenceMap.isTexture&&(i.iridescenceMap=this.iridescenceMap.toJSON(e).uuid),this.iridescenceThicknessMap&&this.iridescenceThicknessMap.isTexture&&(i.iridescenceThicknessMap=this.iridescenceThicknessMap.toJSON(e).uuid),this.anisotropy!==void 0&&(i.anisotropy=this.anisotropy),this.anisotropyRotation!==void 0&&(i.anisotropyRotation=this.anisotropyRotation),this.anisotropyMap&&this.anisotropyMap.isTexture&&(i.anisotropyMap=this.anisotropyMap.toJSON(e).uuid),this.map&&this.map.isTexture&&(i.map=this.map.toJSON(e).uuid),this.matcap&&this.matcap.isTexture&&(i.matcap=this.matcap.toJSON(e).uuid),this.alphaMap&&this.alphaMap.isTexture&&(i.alphaMap=this.alphaMap.toJSON(e).uuid),this.lightMap&&this.lightMap.isTexture&&(i.lightMap=this.lightMap.toJSON(e).uuid,i.lightMapIntensity=this.lightMapIntensity),this.aoMap&&this.aoMap.isTexture&&(i.aoMap=this.aoMap.toJSON(e).uuid,i.aoMapIntensity=this.aoMapIntensity),this.bumpMap&&this.bumpMap.isTexture&&(i.bumpMap=this.bumpMap.toJSON(e).uuid,i.bumpScale=this.bumpScale),this.normalMap&&this.normalMap.isTexture&&(i.normalMap=this.normalMap.toJSON(e).uuid,i.normalMapType=this.normalMapType,i.normalScale=this.normalScale.toArray()),this.displacementMap&&this.displacementMap.isTexture&&(i.displacementMap=this.displacementMap.toJSON(e).uuid,i.displacementScale=this.displacementScale,i.displacementBias=this.displacementBias),this.roughnessMap&&this.roughnessMap.isTexture&&(i.roughnessMap=this.roughnessMap.toJSON(e).uuid),this.metalnessMap&&this.metalnessMap.isTexture&&(i.metalnessMap=this.metalnessMap.toJSON(e).uuid),this.emissiveMap&&this.emissiveMap.isTexture&&(i.emissiveMap=this.emissiveMap.toJSON(e).uuid),this.specularMap&&this.specularMap.isTexture&&(i.specularMap=this.specularMap.toJSON(e).uuid),this.specularIntensityMap&&this.specularIntensityMap.isTexture&&(i.specularIntensityMap=this.specularIntensityMap.toJSON(e).uuid),this.specularColorMap&&this.specularColorMap.isTexture&&(i.specularColorMap=this.specularColorMap.toJSON(e).uuid),this.envMap&&this.envMap.isTexture&&(i.envMap=this.envMap.toJSON(e).uuid,this.combine!==void 0&&(i.combine=this.combine)),this.envMapRotation!==void 0&&(i.envMapRotation=this.envMapRotation.toArray()),this.envMapIntensity!==void 0&&(i.envMapIntensity=this.envMapIntensity),this.reflectivity!==void 0&&(i.reflectivity=this.reflectivity),this.refractionRatio!==void 0&&(i.refractionRatio=this.refractionRatio),this.gradientMap&&this.gradientMap.isTexture&&(i.gradientMap=this.gradientMap.toJSON(e).uuid),this.transmission!==void 0&&(i.transmission=this.transmission),this.transmissionMap&&this.transmissionMap.isTexture&&(i.transmissionMap=this.transmissionMap.toJSON(e).uuid),this.thickness!==void 0&&(i.thickness=this.thickness),this.thicknessMap&&this.thicknessMap.isTexture&&(i.thicknessMap=this.thicknessMap.toJSON(e).uuid),this.attenuationDistance!==void 0&&(i.attenuationDistance=this.attenuationDistance),this.attenuationColor!==void 0&&(i.attenuationColor=this.attenuationColor.getHex()),this.size!==void 0&&(i.size=this.size),this.sizeAttenuation!==void 0&&(i.sizeAttenuation=this.sizeAttenuation),Array.isArray(this.clippingPlanes)&&this.clippingPlanes.length>0&&(i.clippingPlanes=this.clippingPlanes.map(s=>s.toJSON())),this.rotation!==void 0&&(i.rotation=this.rotation),this.depthPacking!==void 0&&(i.depthPacking=this.depthPacking),this.linewidth!==void 0&&(i.linewidth=this.linewidth),this.linecap!==void 0&&(i.linecap=this.linecap),this.linejoin!==void 0&&(i.linejoin=this.linejoin),this.dashSize!==void 0&&(i.dashSize=this.dashSize),this.gapSize!==void 0&&(i.gapSize=this.gapSize),this.scale!==void 0&&(i.scale=this.scale),this.wireframe!==void 0&&(i.wireframe=this.wireframe),this.wireframeLinewidth!==void 0&&(i.wireframeLinewidth=this.wireframeLinewidth),this.wireframeLinecap!==void 0&&(i.wireframeLinecap=this.wireframeLinecap),this.wireframeLinejoin!==void 0&&(i.wireframeLinejoin=this.wireframeLinejoin),this.flatShading!==void 0&&(i.flatShading=this.flatShading),this.fog!==void 0&&(i.fog=this.fog),Object.keys(this.userData).length>0&&(i.userData=this.userData);function r(s){const a=[];for(const o in s){const l=s[o];delete l.metadata,a.push(l)}return a}if(t){const s=r(e.textures),a=r(e.images);s.length>0&&(i.textures=s),a.length>0&&(i.images=a)}return i}fromJSON(e,t){if(e.uuid!==void 0&&(this.uuid=e.uuid),e.name!==void 0&&(this.name=e.name),e.color!==void 0&&this.color!==void 0&&this.color.setHex(e.color),e.roughness!==void 0&&(this.roughness=e.roughness),e.metalness!==void 0&&(this.metalness=e.metalness),e.sheen!==void 0&&(this.sheen=e.sheen),e.sheenColor!==void 0&&(this.sheenColor=new bt().setHex(e.sheenColor)),e.sheenRoughness!==void 0&&(this.sheenRoughness=e.sheenRoughness),e.emissive!==void 0&&this.emissive!==void 0&&this.emissive.setHex(e.emissive),e.specular!==void 0&&this.specular!==void 0&&this.specular.setHex(e.specular),e.specularIntensity!==void 0&&(this.specularIntensity=e.specularIntensity),e.specularColor!==void 0&&this.specularColor!==void 0&&this.specularColor.setHex(e.specularColor),e.shininess!==void 0&&(this.shininess=e.shininess),e.clearcoat!==void 0&&(this.clearcoat=e.clearcoat),e.clearcoatRoughness!==void 0&&(this.clearcoatRoughness=e.clearcoatRoughness),e.diffuseRoughness!==void 0&&(this.diffuseRoughness=e.diffuseRoughness),e.dispersion!==void 0&&(this.dispersion=e.dispersion),e.retroreflectivity!==void 0&&(this.retroreflectivity=e.retroreflectivity),e.iridescence!==void 0&&(this.iridescence=e.iridescence),e.iridescenceIOR!==void 0&&(this.iridescenceIOR=e.iridescenceIOR),e.iridescenceThicknessMinimum!==void 0&&(this.iridescenceThicknessMinimum=e.iridescenceThicknessMinimum),e.iridescenceThicknessMaximum!==void 0&&(this.iridescenceThicknessMaximum=e.iridescenceThicknessMaximum),e.iridescenceThicknessRange!==void 0&&(this.iridescenceThicknessMinimum=e.iridescenceThicknessRange[0],this.iridescenceThicknessMaximum=e.iridescenceThicknessRange[1]),e.transmission!==void 0&&(this.transmission=e.transmission),e.thickness!==void 0&&(this.thickness=e.thickness),e.attenuationDistance!==void 0&&(this.attenuationDistance=e.attenuationDistance===null?1/0:e.attenuationDistance),e.attenuationColor!==void 0&&this.attenuationColor!==void 0&&this.attenuationColor.setHex(e.attenuationColor),e.anisotropy!==void 0&&(this.anisotropy=e.anisotropy),e.anisotropyRotation!==void 0&&(this.anisotropyRotation=e.anisotropyRotation),e.fog!==void 0&&(this.fog=e.fog),e.flatShading!==void 0&&(this.flatShading=e.flatShading),e.blending!==void 0&&(this.blending=e.blending),e.combine!==void 0&&(this.combine=e.combine),e.side!==void 0&&(this.side=e.side),e.shadowSide!==void 0&&(this.shadowSide=e.shadowSide),e.opacity!==void 0&&(this.opacity=e.opacity),e.transparent!==void 0&&(this.transparent=e.transparent),e.alphaTest!==void 0&&(this.alphaTest=e.alphaTest),e.alphaHash!==void 0&&(this.alphaHash=e.alphaHash),e.depthFunc!==void 0&&(this.depthFunc=e.depthFunc),e.depthTest!==void 0&&(this.depthTest=e.depthTest),e.depthWrite!==void 0&&(this.depthWrite=e.depthWrite),e.colorWrite!==void 0&&(this.colorWrite=e.colorWrite),e.clippingPlanes!==void 0&&(this.clippingPlanes=e.clippingPlanes.map(i=>new Dr().fromJSON(i))),e.clipIntersection!==void 0&&(this.clipIntersection=e.clipIntersection),e.clipShadows!==void 0&&(this.clipShadows=e.clipShadows),e.depthPacking!==void 0&&(this.depthPacking=e.depthPacking),e.blendSrc!==void 0&&(this.blendSrc=e.blendSrc),e.blendDst!==void 0&&(this.blendDst=e.blendDst),e.blendEquation!==void 0&&(this.blendEquation=e.blendEquation),e.blendSrcAlpha!==void 0&&(this.blendSrcAlpha=e.blendSrcAlpha),e.blendDstAlpha!==void 0&&(this.blendDstAlpha=e.blendDstAlpha),e.blendEquationAlpha!==void 0&&(this.blendEquationAlpha=e.blendEquationAlpha),e.blendColor!==void 0&&this.blendColor!==void 0&&this.blendColor.setHex(e.blendColor),e.blendAlpha!==void 0&&(this.blendAlpha=e.blendAlpha),e.stencilWriteMask!==void 0&&(this.stencilWriteMask=e.stencilWriteMask),e.stencilFunc!==void 0&&(this.stencilFunc=e.stencilFunc),e.stencilRef!==void 0&&(this.stencilRef=e.stencilRef),e.stencilFuncMask!==void 0&&(this.stencilFuncMask=e.stencilFuncMask),e.stencilFail!==void 0&&(this.stencilFail=e.stencilFail),e.stencilZFail!==void 0&&(this.stencilZFail=e.stencilZFail),e.stencilZPass!==void 0&&(this.stencilZPass=e.stencilZPass),e.stencilWrite!==void 0&&(this.stencilWrite=e.stencilWrite),e.wireframe!==void 0&&(this.wireframe=e.wireframe),e.wireframeLinewidth!==void 0&&(this.wireframeLinewidth=e.wireframeLinewidth),e.wireframeLinecap!==void 0&&(this.wireframeLinecap=e.wireframeLinecap),e.wireframeLinejoin!==void 0&&(this.wireframeLinejoin=e.wireframeLinejoin),e.rotation!==void 0&&(this.rotation=e.rotation),e.linewidth!==void 0&&(this.linewidth=e.linewidth),e.linecap!==void 0&&(this.linecap=e.linecap),e.linejoin!==void 0&&(this.linejoin=e.linejoin),e.dashSize!==void 0&&(this.dashSize=e.dashSize),e.gapSize!==void 0&&(this.gapSize=e.gapSize),e.scale!==void 0&&(this.scale=e.scale),e.polygonOffset!==void 0&&(this.polygonOffset=e.polygonOffset),e.polygonOffsetFactor!==void 0&&(this.polygonOffsetFactor=e.polygonOffsetFactor),e.polygonOffsetUnits!==void 0&&(this.polygonOffsetUnits=e.polygonOffsetUnits),e.dithering!==void 0&&(this.dithering=e.dithering),e.alphaToCoverage!==void 0&&(this.alphaToCoverage=e.alphaToCoverage),e.premultipliedAlpha!==void 0&&(this.premultipliedAlpha=e.premultipliedAlpha),e.forceSinglePass!==void 0&&(this.forceSinglePass=e.forceSinglePass),e.allowOverride!==void 0&&(this.allowOverride=e.allowOverride),e.visible!==void 0&&(this.visible=e.visible),e.toneMapped!==void 0&&(this.toneMapped=e.toneMapped),e.userData!==void 0&&(this.userData=e.userData),e.vertexColors!==void 0&&(typeof e.vertexColors=="number"?this.vertexColors=e.vertexColors>0:this.vertexColors=e.vertexColors),e.size!==void 0&&(this.size=e.size),e.sizeAttenuation!==void 0&&(this.sizeAttenuation=e.sizeAttenuation),e.map!==void 0&&(this.map=t[e.map]||null),e.matcap!==void 0&&(this.matcap=t[e.matcap]||null),e.alphaMap!==void 0&&(this.alphaMap=t[e.alphaMap]||null),e.bumpMap!==void 0&&(this.bumpMap=t[e.bumpMap]||null),e.bumpScale!==void 0&&(this.bumpScale=e.bumpScale),e.normalMap!==void 0&&(this.normalMap=t[e.normalMap]||null),e.normalMapType!==void 0&&(this.normalMapType=e.normalMapType),e.normalScale!==void 0){let i=e.normalScale;Array.isArray(i)===!1&&(i=[i,i]),this.normalScale=new Ge().fromArray(i)}return e.displacementMap!==void 0&&(this.displacementMap=t[e.displacementMap]||null),e.displacementScale!==void 0&&(this.displacementScale=e.displacementScale),e.displacementBias!==void 0&&(this.displacementBias=e.displacementBias),e.roughnessMap!==void 0&&(this.roughnessMap=t[e.roughnessMap]||null),e.metalnessMap!==void 0&&(this.metalnessMap=t[e.metalnessMap]||null),e.emissiveMap!==void 0&&(this.emissiveMap=t[e.emissiveMap]||null),e.emissiveIntensity!==void 0&&(this.emissiveIntensity=e.emissiveIntensity),e.specularMap!==void 0&&(this.specularMap=t[e.specularMap]||null),e.specularIntensityMap!==void 0&&(this.specularIntensityMap=t[e.specularIntensityMap]||null),e.specularColorMap!==void 0&&(this.specularColorMap=t[e.specularColorMap]||null),e.envMap!==void 0&&(this.envMap=t[e.envMap]||null),e.envMapRotation!==void 0&&this.envMapRotation.fromArray(e.envMapRotation),e.envMapIntensity!==void 0&&(this.envMapIntensity=e.envMapIntensity),e.reflectivity!==void 0&&(this.reflectivity=e.reflectivity),e.refractionRatio!==void 0&&(this.refractionRatio=e.refractionRatio),e.lightMap!==void 0&&(this.lightMap=t[e.lightMap]||null),e.lightMapIntensity!==void 0&&(this.lightMapIntensity=e.lightMapIntensity),e.aoMap!==void 0&&(this.aoMap=t[e.aoMap]||null),e.aoMapIntensity!==void 0&&(this.aoMapIntensity=e.aoMapIntensity),e.gradientMap!==void 0&&(this.gradientMap=t[e.gradientMap]||null),e.clearcoatMap!==void 0&&(this.clearcoatMap=t[e.clearcoatMap]||null),e.clearcoatRoughnessMap!==void 0&&(this.clearcoatRoughnessMap=t[e.clearcoatRoughnessMap]||null),e.clearcoatNormalMap!==void 0&&(this.clearcoatNormalMap=t[e.clearcoatNormalMap]||null),e.clearcoatNormalScale!==void 0&&(this.clearcoatNormalScale=new Ge().fromArray(e.clearcoatNormalScale)),e.diffuseRoughnessMap!==void 0&&(this.diffuseRoughnessMap=t[e.diffuseRoughnessMap]||null),e.iridescenceMap!==void 0&&(this.iridescenceMap=t[e.iridescenceMap]||null),e.iridescenceThicknessMap!==void 0&&(this.iridescenceThicknessMap=t[e.iridescenceThicknessMap]||null),e.transmissionMap!==void 0&&(this.transmissionMap=t[e.transmissionMap]||null),e.thicknessMap!==void 0&&(this.thicknessMap=t[e.thicknessMap]||null),e.anisotropyMap!==void 0&&(this.anisotropyMap=t[e.anisotropyMap]||null),e.sheenColorMap!==void 0&&(this.sheenColorMap=t[e.sheenColorMap]||null),e.sheenRoughnessMap!==void 0&&(this.sheenRoughnessMap=t[e.sheenRoughnessMap]||null),this}clone(){return new this.constructor().copy(this)}copy(e){this.name=e.name,this.blending=e.blending,this.side=e.side,this.vertexColors=e.vertexColors,this.opacity=e.opacity,this.transparent=e.transparent,this.blendSrc=e.blendSrc,this.blendDst=e.blendDst,this.blendEquation=e.blendEquation,this.blendSrcAlpha=e.blendSrcAlpha,this.blendDstAlpha=e.blendDstAlpha,this.blendEquationAlpha=e.blendEquationAlpha,this.blendColor.copy(e.blendColor),this.blendAlpha=e.blendAlpha,this.depthFunc=e.depthFunc,this.depthTest=e.depthTest,this.depthWrite=e.depthWrite,this.stencilWriteMask=e.stencilWriteMask,this.stencilFunc=e.stencilFunc,this.stencilRef=e.stencilRef,this.stencilFuncMask=e.stencilFuncMask,this.stencilFail=e.stencilFail,this.stencilZFail=e.stencilZFail,this.stencilZPass=e.stencilZPass,this.stencilWrite=e.stencilWrite;const t=e.clippingPlanes;let i=null;if(t!==null){const r=t.length;i=new Array(r);for(let s=0;s!==r;++s)i[s]=t[s].clone()}return this.clippingPlanes=i,this.clipIntersection=e.clipIntersection,this.clipShadows=e.clipShadows,this.shadowSide=e.shadowSide,this.colorWrite=e.colorWrite,this.precision=e.precision,this.polygonOffset=e.polygonOffset,this.polygonOffsetFactor=e.polygonOffsetFactor,this.polygonOffsetUnits=e.polygonOffsetUnits,this.dithering=e.dithering,this.alphaTest=e.alphaTest,this.alphaHash=e.alphaHash,this.alphaToCoverage=e.alphaToCoverage,this.premultipliedAlpha=e.premultipliedAlpha,this.forceSinglePass=e.forceSinglePass,this.allowOverride=e.allowOverride,this.visible=e.visible,this.toneMapped=e.toneMapped,this.userData=JSON.parse(JSON.stringify(e.userData)),this}dispose(){this.dispatchEvent({type:"dispose"})}set needsUpdate(e){e===!0&&this.version++}}class Um extends Jr{constructor(e){super(),this.isSpriteMaterial=!0,this.type="SpriteMaterial",this.color=new bt(16777215),this.map=null,this.alphaMap=null,this.rotation=0,this.sizeAttenuation=!0,this.transparent=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.rotation=e.rotation,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}}let zs;const Ua=new K,Bs=new K,ks=new K,Gs=new Ge,Fa=new Ge,Fm=new Ft,Go=new K,Oa=new K,Ho=new K,Kh=new Ge,zc=new Ge,$h=new Ge;class GM extends ln{constructor(e=new Um){if(super(),this.isSprite=!0,this.type="Sprite",zs===void 0){zs=new In;const t=new Float32Array([-.5,-.5,0,0,0,.5,-.5,0,1,0,.5,.5,0,1,1,-.5,.5,0,0,1]),i=new OM(t,5);zs.setIndex([0,1,2,0,2,3]),zs.setAttribute("position",new Vl(i,3,0,!1)),zs.setAttribute("uv",new Vl(i,2,3,!1))}this.geometry=zs,this.material=e,this.center=new Ge(.5,.5),this.count=1}intersectsFrustum(e){return e.intersectsSprite(this)}raycast(e,t){e.camera===null&&Ct('Sprite: "Raycaster.camera" needs to be set in order to raycast against sprites.'),Bs.setFromMatrixScale(this.matrixWorld),Fm.copy(e.camera.matrixWorld),this.modelViewMatrix.multiplyMatrices(e.camera.matrixWorldInverse,this.matrixWorld),ks.setFromMatrixPosition(this.modelViewMatrix),e.camera.isPerspectiveCamera&&this.material.sizeAttenuation===!1&&Bs.multiplyScalar(-ks.z);const i=this.material.rotation;let r,s;i!==0&&(s=Math.cos(i),r=Math.sin(i));const a=this.center;Vo(Go.set(-.5,-.5,0),ks,a,Bs,r,s),Vo(Oa.set(.5,-.5,0),ks,a,Bs,r,s),Vo(Ho.set(.5,.5,0),ks,a,Bs,r,s),Kh.set(0,0),zc.set(1,0),$h.set(1,1);let o=e.ray.intersectTriangle(Go,Oa,Ho,!1,Ua);if(o===null&&(Vo(Oa.set(-.5,.5,0),ks,a,Bs,r,s),zc.set(0,1),o=e.ray.intersectTriangle(Go,Ho,Oa,!1,Ua),o===null))return;const l=e.ray.origin.distanceTo(Ua);l<e.near||l>e.far||t.push({distance:l,point:Ua.clone(),uv:hr.getInterpolation(Ua,Go,Oa,Ho,Kh,zc,$h,new Ge),face:null,object:this})}copy(e,t){return super.copy(e,t),e.center!==void 0&&this.center.copy(e.center),this.material=e.material,this.count=e.count,this}toJSON(e){const t=super.toJSON(e);return t.object.center=this.center.toArray(),t.object.count=this.count,t}}function Vo(n,e,t,i,r,s){Gs.subVectors(n,t).addScalar(.5).multiply(i),r!==void 0?(Fa.x=s*Gs.x-r*Gs.y,Fa.y=r*Gs.x+s*Gs.y):Fa.copy(Gs),n.copy(e),n.x+=Fa.x,n.y+=Fa.y,n.applyMatrix4(Fm)}const or=new K,Bc=new K,Wo=new K,Xo=new K;class Om{constructor(e=new K,t=new K(0,0,-1)){this.origin=e,this.direction=t}set(e,t){return this.origin.copy(e),this.direction.copy(t),this}copy(e){return this.origin.copy(e.origin),this.direction.copy(e.direction),this}at(e,t){return t.copy(this.origin).addScaledVector(this.direction,e)}lookAt(e){return this.direction.copy(e).sub(this.origin).normalize(),this}recast(e){return this.origin.copy(this.at(e,or)),this}closestPointToPoint(e,t){t.subVectors(e,this.origin);const i=t.dot(this.direction);return i<0?t.copy(this.origin):t.copy(this.origin).addScaledVector(this.direction,i)}distanceToPoint(e){return Math.sqrt(this.distanceSqToPoint(e))}distanceSqToPoint(e){const t=or.subVectors(e,this.origin).dot(this.direction);return t<0?this.origin.distanceToSquared(e):(or.copy(this.origin).addScaledVector(this.direction,t),or.distanceToSquared(e))}distanceSqToSegment(e,t,i,r){Bc.copy(e).add(t).multiplyScalar(.5),Wo.copy(t).sub(e).normalize(),Xo.copy(this.origin).sub(Bc);const s=e.distanceTo(t)*.5,a=-this.direction.dot(Wo),o=Xo.dot(this.direction),l=-Xo.dot(Wo),c=Xo.lengthSq(),u=Math.abs(1-a*a);let f,h,d,g;if(u>0)if(f=a*l-o,h=a*o-l,g=s*u,f>=0)if(h>=-g)if(h<=g){const x=1/u;f*=x,h*=x,d=f*(f+a*h+2*o)+h*(a*f+h+2*l)+c}else h=s,f=Math.max(0,-(a*h+o)),d=-f*f+h*(h+2*l)+c;else h=-s,f=Math.max(0,-(a*h+o)),d=-f*f+h*(h+2*l)+c;else h<=-g?(f=Math.max(0,-(-a*s+o)),h=f>0?-s:Math.min(Math.max(-s,-l),s),d=-f*f+h*(h+2*l)+c):h<=g?(f=0,h=Math.min(Math.max(-s,-l),s),d=h*(h+2*l)+c):(f=Math.max(0,-(a*s+o)),h=f>0?s:Math.min(Math.max(-s,-l),s),d=-f*f+h*(h+2*l)+c);else h=a>0?-s:s,f=Math.max(0,-(a*h+o)),d=-f*f+h*(h+2*l)+c;return i&&i.copy(this.origin).addScaledVector(this.direction,f),r&&r.copy(Bc).addScaledVector(Wo,h),d}intersectSphere(e,t){if(e.radius<0)return null;or.subVectors(e.center,this.origin);const i=or.dot(this.direction),r=or.dot(or)-i*i,s=e.radius*e.radius;if(r>s)return null;const a=Math.sqrt(s-r),o=i-a,l=i+a;return l<0?null:o<0?this.at(l,t):this.at(o,t)}intersectsSphere(e){return e.radius<0?!1:this.distanceSqToPoint(e.center)<=e.radius*e.radius}distanceToPlane(e){const t=e.normal.dot(this.direction);if(t===0)return e.distanceToPoint(this.origin)===0?0:null;const i=-(this.origin.dot(e.normal)+e.constant)/t;return i>=0?i:null}intersectPlane(e,t){const i=this.distanceToPlane(e);return i===null?null:this.at(i,t)}intersectsPlane(e){const t=e.distanceToPoint(this.origin);return t===0||e.normal.dot(this.direction)*t<0}intersectBox(e,t){let i,r,s,a,o,l;const c=1/this.direction.x,u=1/this.direction.y,f=1/this.direction.z,h=this.origin;return c>=0?(i=(e.min.x-h.x)*c,r=(e.max.x-h.x)*c):(i=(e.max.x-h.x)*c,r=(e.min.x-h.x)*c),u>=0?(s=(e.min.y-h.y)*u,a=(e.max.y-h.y)*u):(s=(e.max.y-h.y)*u,a=(e.min.y-h.y)*u),i>a||s>r||((s>i||isNaN(i))&&(i=s),(a<r||isNaN(r))&&(r=a),f>=0?(o=(e.min.z-h.z)*f,l=(e.max.z-h.z)*f):(o=(e.max.z-h.z)*f,l=(e.min.z-h.z)*f),i>l||o>r)||((o>i||i!==i)&&(i=o),(l<r||r!==r)&&(r=l),r<0)?null:this.at(i>=0?i:r,t)}intersectsBox(e){return this.intersectBox(e,or)!==null}intersectTriangle(e,t,i,r,s){const a=this.origin,o=this.direction,l=o.x,c=o.y,u=o.z,f=e.x-a.x,h=e.y-a.y,d=e.z-a.z,g=t.x-a.x,x=t.y-a.y,m=t.z-a.z,v=i.x-a.x,M=i.y-a.y,E=i.z-a.z,S=Math.abs(l),R=Math.abs(c),w=Math.abs(u);let _,b,U,C,I,z,D,G,k,se,H,ne;if(S>=R&&S>=w?(U=l,z=f,k=g,ne=v,l>=0?(_=c,b=u,C=h,I=d,D=x,G=m,se=M,H=E):(_=u,b=c,C=d,I=h,D=m,G=x,se=E,H=M)):R>=w?(U=c,z=h,k=x,ne=M,c>=0?(_=u,b=l,C=d,I=f,D=m,G=g,se=E,H=v):(_=l,b=u,C=f,I=d,D=g,G=m,se=v,H=E)):(U=u,z=d,k=m,ne=E,u>=0?(_=l,b=c,C=f,I=h,D=g,G=x,se=v,H=M):(_=c,b=l,C=h,I=f,D=x,G=g,se=M,H=v)),U===0)return null;const j=_/U,fe=b/U,ie=1/U,_e=C-j*z,Se=I-fe*z,O=D-j*k,re=G-fe*k,ge=se-j*ne,xe=H-fe*ne,W=ge*re-xe*O,V=_e*xe-Se*ge,J=O*Se-re*_e;if(r){if(W<0||V<0||J<0)return null}else if((W<0||V<0||J<0)&&(W>0||V>0||J>0))return null;const q=W+V+J;if(q===0)return null;const B=ie*(W*z+V*k+J*ne);return(q>0?B<0:B>0)?null:this.at(B/q,s)}applyMatrix4(e){return this.origin.applyMatrix4(e),this.direction.transformDirection(e),this}equals(e){return e.origin.equals(this.origin)&&e.direction.equals(this.direction)}clone(){return new this.constructor().copy(this)}}class ds extends Jr{constructor(e){super(),this.isMeshBasicMaterial=!0,this.type="MeshBasicMaterial",this.color=new bt(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new br,this.combine=Uf,this.reflectivity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.fog=e.fog,this}}const Qh=new Ft,rs=new Om,qo=new wa,jh=new K,Yo=new K,Zo=new K,Jo=new K,ed=new K,td=new K,nd=new K,Ko=new Ge,$o=new Ge,Qo=new Ge,kc=new Zt,jo=new Zt,id=new K,el=new K;class xn extends ln{constructor(e=new In,t=new ds){super(),this.isMesh=!0,this.type="Mesh",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.count=1,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0?this.morphTargetInfluences=e.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,e.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this.count=e.count,this}updateMorphTargets(){const t=this.geometry.morphAttributes,i=Object.keys(t);if(i.length>0){const r=t[i[0]];if(r!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let s=0,a=r.length;s<a;s++){const o=r[s].name||String(s);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=s}}}}getVertexPosition(e,t){return this.getVertexAttribute("position",e,t)}getVertexAttribute(e,t,i){const r=this.geometry,s=r.attributes[e],a=r.morphAttributes[e],o=r.morphTargetsRelative;i.fromBufferAttribute(s,t);const l=this.morphTargetInfluences;if(a&&l){jo.setScalar(0);for(let c=0,u=a.length;c<u;c++){const f=l[c];f!==0&&(kc.fromBufferAttribute(a[c],t),o?jo.addScaledVector(kc,f):jo.addScaledVector(kc.sub(i),f))}i.add(jo)}return i}intersectsFrustum(e){return e.intersectsObject(this)}raycast(e,t){const i=this.geometry,r=this.material,s=this.matrixWorld;r!==void 0&&(i.boundingSphere===null&&i.computeBoundingSphere(),qo.copy(i.boundingSphere),qo.applyMatrix4(s),rs.copy(e.ray).recast(e.near),!(qo.containsPoint(rs.origin)===!1&&(rs.intersectSphere(qo,jh)===null||rs.origin.distanceToSquared(jh)>(e.far-e.near)**2))&&(Qh.copy(s).invert(),rs.copy(e.ray).applyMatrix4(Qh),!(i.boundingBox!==null&&rs.intersectsBox(i.boundingBox)===!1)&&this._computeIntersections(e,t,rs)))}_computeIntersections(e,t,i){let r;const s=this.geometry,a=this.material,o=s.index,l=s.attributes.position,c=s.attributes.uv,u=s.attributes.uv1,f=s.attributes.normal,h=s.groups,d=s.drawRange;if(o!==null)if(Array.isArray(a))for(let g=0,x=h.length;g<x;g++){const m=h[g],v=a[m.materialIndex],M=Math.max(m.start,d.start),E=Math.min(o.count,Math.min(m.start+m.count,d.start+d.count));for(let S=M,R=E;S<R;S+=3){const w=o.getX(S),_=o.getX(S+1),b=o.getX(S+2);r=tl(this,v,e,i,c,u,f,w,_,b),r&&(r.faceIndex=Math.floor(S/3),r.face.materialIndex=m.materialIndex,t.push(r))}}else{const g=Math.max(0,d.start),x=Math.min(o.count,d.start+d.count);for(let m=g,v=x;m<v;m+=3){const M=o.getX(m),E=o.getX(m+1),S=o.getX(m+2);r=tl(this,a,e,i,c,u,f,M,E,S),r&&(r.faceIndex=Math.floor(m/3),t.push(r))}}else if(l!==void 0)if(Array.isArray(a))for(let g=0,x=h.length;g<x;g++){const m=h[g],v=a[m.materialIndex],M=Math.max(m.start,d.start),E=Math.min(l.count,Math.min(m.start+m.count,d.start+d.count));for(let S=M,R=E;S<R;S+=3){const w=S,_=S+1,b=S+2;r=tl(this,v,e,i,c,u,f,w,_,b),r&&(r.faceIndex=Math.floor(S/3),r.face.materialIndex=m.materialIndex,t.push(r))}}else{const g=Math.max(0,d.start),x=Math.min(l.count,d.start+d.count);for(let m=g,v=x;m<v;m+=3){const M=m,E=m+1,S=m+2;r=tl(this,a,e,i,c,u,f,M,E,S),r&&(r.faceIndex=Math.floor(m/3),t.push(r))}}}}function HM(n,e,t,i,r,s,a,o){let l;if(e.side===Bn?l=i.intersectTriangle(a,s,r,!0,o):l=i.intersectTriangle(r,s,a,e.side===Ms,o),l===null)return null;el.copy(o),el.applyMatrix4(n.matrixWorld);const c=t.ray.origin.distanceTo(el);return c<t.near||c>t.far?null:{distance:c,point:el.clone(),object:n}}function tl(n,e,t,i,r,s,a,o,l,c){n.getVertexAttribute("position",o,Yo),n.getVertexAttribute("position",l,Zo),n.getVertexAttribute("position",c,Jo);const u=HM(n,e,t,i,Yo,Zo,Jo,id);if(u){const f=new K;hr.getBarycoord(id,Yo,Zo,Jo,f),r&&(n.getVertexAttribute("uv",o,Ko),n.getVertexAttribute("uv",l,$o),n.getVertexAttribute("uv",c,Qo),u.uv=new Ge().addScaledVector(Ko,f.x).addScaledVector($o,f.y).addScaledVector(Qo,f.z)),s&&(n.getVertexAttribute("uv1",o,Ko),n.getVertexAttribute("uv1",l,$o),n.getVertexAttribute("uv1",c,Qo),u.uv1=new Ge().addScaledVector(Ko,f.x).addScaledVector($o,f.y).addScaledVector(Qo,f.z)),a&&(n.getVertexAttribute("normal",o,ed),n.getVertexAttribute("normal",l,td),n.getVertexAttribute("normal",c,nd),u.normal=new K().addScaledVector(ed,f.x).addScaledVector(td,f.y).addScaledVector(nd,f.z),u.normal.dot(i.direction)>0&&u.normal.multiplyScalar(-1));const h={a:o,b:l,c,normal:new K,materialIndex:0};hr.getNormal(Yo,Zo,Jo,h.normal),u.face=h,u.barycoord=f}return u}class zm extends Ln{constructor(e=null,t=1,i=1,r,s,a,o,l,c=Qt,u=Qt,f,h){super(null,a,o,l,c,u,r,s,f,h),this.isDataTexture=!0,this.image={data:e,width:t,height:i},this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}}class rd extends Ji{constructor(e,t,i,r=1){super(e,t,i),this.isInstancedBufferAttribute=!0,this.meshPerAttribute=r}copy(e){return super.copy(e),this.meshPerAttribute=e.meshPerAttribute,this}toJSON(){const e=super.toJSON();return e.meshPerAttribute=this.meshPerAttribute,e.isInstancedBufferAttribute=!0,e}}const Hs=new Ft,sd=new Ft,nl=[],ad=new Zr,VM=new Ft,za=new xn,Ba=new wa;class Bm extends xn{constructor(e,t,i){super(e,t),this.isInstancedMesh=!0,this.instanceMatrix=new rd(new Float32Array(i*16),16),this.instanceColor=null,this.morphTexture=null,this.previousMorphTexture=null,this.count=i,this.boundingBox=null,this.boundingSphere=null;for(let r=0;r<i;r++)this.setMatrixAt(r,VM)}computeBoundingBox(){const e=this.geometry,t=this.count;this.boundingBox===null&&(this.boundingBox=new Zr),e.boundingBox===null&&e.computeBoundingBox(),this.boundingBox.makeEmpty();for(let i=0;i<t;i++)this.getMatrixAt(i,Hs),ad.copy(e.boundingBox).applyMatrix4(Hs),this.boundingBox.union(ad)}computeBoundingSphere(){const e=this.geometry,t=this.count;this.boundingSphere===null&&(this.boundingSphere=new wa),e.boundingSphere===null&&e.computeBoundingSphere(),this.boundingSphere.makeEmpty();for(let i=0;i<t;i++)this.getMatrixAt(i,Hs),Ba.copy(e.boundingSphere).applyMatrix4(Hs),this.boundingSphere.union(Ba)}copy(e,t){return super.copy(e,t),this.instanceMatrix.copy(e.instanceMatrix),this.morphTexture=e.morphTexture!==null?e.morphTexture.clone():null,this.instanceColor=e.instanceColor!==null?e.instanceColor.clone():null,this.count=e.count,this.boundingBox=e.boundingBox!==null?e.boundingBox.clone():null,this.boundingSphere=e.boundingSphere!==null?e.boundingSphere.clone():null,this}getColorAt(e,t){return this.instanceColor===null?t.setRGB(1,1,1):t.fromArray(this.instanceColor.array,e*3)}getMatrixAt(e,t){return t.fromArray(this.instanceMatrix.array,e*16)}getMorphAt(e,t){const i=t.morphTargetInfluences,r=this.morphTexture.source.data.data,s=i.length+1,a=e*s+1;for(let o=0;o<i.length;o++)i[o]=r[a+o]}raycast(e,t){const i=this.matrixWorld,r=this.count;if(za.geometry=this.geometry,za.material=this.material,za.material!==void 0&&(this.boundingSphere===null&&this.computeBoundingSphere(),Ba.copy(this.boundingSphere),Ba.applyMatrix4(i),e.ray.intersectsSphere(Ba)!==!1))for(let s=0;s<r;s++){this.getMatrixAt(s,Hs),sd.multiplyMatrices(i,Hs),za.matrixWorld=sd,za.raycast(e,nl);for(let a=0,o=nl.length;a<o;a++){const l=nl[a];l.instanceId=s,l.object=this,t.push(l)}nl.length=0}}setColorAt(e,t){return this.instanceColor===null&&(this.instanceColor=new rd(new Float32Array(this.instanceMatrix.count*3).fill(1),3)),t.toArray(this.instanceColor.array,e*3),this}setMatrixAt(e,t){return t.toArray(this.instanceMatrix.array,e*16),this}setMorphAt(e,t){const i=t.morphTargetInfluences,r=i.length+1;this.morphTexture===null&&(this.morphTexture=new zm(new Float32Array(r*this.count),r,this.count,kf,mi));const s=this.morphTexture.source.data.data;let a=0;for(let c=0;c<i.length;c++)a+=i[c];const o=this.geometry.morphTargetsRelative?1:1-a,l=r*e;return s[l]=o,s.set(i,l+1),this}updateMorphTargets(){}dispose(){super.dispose(),this.instanceMatrix.dispose(),this.instanceColor!==null&&this.instanceColor.dispose(),this.morphTexture!==null&&(this.morphTexture.dispose(),this.morphTexture=null),this.previousMorphTexture!==null&&(this.previousMorphTexture.dispose(),this.previousMorphTexture=null)}}const ss=new wa,WM=new Ge(.5,.5),il=new K;class po{constructor(e=new Dr,t=new Dr,i=new Dr,r=new Dr,s=new Dr,a=new Dr){this.planes=[e,t,i,r,s,a]}set(e,t,i,r,s,a){const o=this.planes;return o[0].copy(e),o[1].copy(t),o[2].copy(i),o[3].copy(r),o[4].copy(s),o[5].copy(a),this}copy(e){const t=this.planes;for(let i=0;i<6;i++)t[i].copy(e.planes[i]);return this}setFromProjectionMatrix(e,t=Di,i=!1){const r=this.planes,s=e.elements,a=s[0],o=s[1],l=s[2],c=s[3],u=s[4],f=s[5],h=s[6],d=s[7],g=s[8],x=s[9],m=s[10],v=s[11],M=s[12],E=s[13],S=s[14],R=s[15];if(r[0].setComponents(c-a,d-u,v-g,R-M).normalize(),r[1].setComponents(c+a,d+u,v+g,R+M).normalize(),r[2].setComponents(c+o,d+f,v+x,R+E).normalize(),r[3].setComponents(c-o,d-f,v-x,R-E).normalize(),i)r[4].setComponents(l,h,m,S).normalize(),r[5].setComponents(c-l,d-h,v-m,R-S).normalize();else if(r[4].setComponents(c-l,d-h,v-m,R-S).normalize(),t===Di)r[5].setComponents(c+l,d+h,v+m,R+S).normalize();else if(t===ho)r[5].setComponents(l,h,m,S).normalize();else throw new Error("THREE.Frustum.setFromProjectionMatrix(): Invalid coordinate system: "+t);return this}intersectsObject(e){if(e.boundingSphere!==void 0)e.boundingSphere===null&&e.computeBoundingSphere(),ss.copy(e.boundingSphere).applyMatrix4(e.matrixWorld);else{const t=e.geometry;t.boundingSphere===null&&t.computeBoundingSphere(),ss.copy(t.boundingSphere).applyMatrix4(e.matrixWorld)}return this.intersectsSphere(ss)}intersectsSprite(e){ss.center.set(0,0,0);const t=WM.distanceTo(e.center);return ss.radius=.7071067811865476+t,ss.applyMatrix4(e.matrixWorld),this.intersectsSphere(ss)}intersectsSphere(e){const t=this.planes,i=e.center,r=-e.radius;for(let s=0;s<6;s++)if(t[s].distanceToPoint(i)<r)return!1;return!0}intersectsBox(e){const t=this.planes;for(let i=0;i<6;i++){const r=t[i];if(il.x=r.normal.x>0?e.max.x:e.min.x,il.y=r.normal.y>0?e.max.y:e.min.y,il.z=r.normal.z>0?e.max.z:e.min.z,r.distanceToPoint(il)<0)return!1}return!0}containsPoint(e){const t=this.planes;for(let i=0;i<6;i++)if(t[i].distanceToPoint(e)<0)return!1;return!0}clone(){return new this.constructor().copy(this)}}const od=new Ft;class Xf{constructor(){this.coordinateSystem=Di,this._frustums=[],this._count=0}setFromArrayCamera(e){const t=e.cameras,i=this._frustums;for(let r=0;r<t.length;r++){const s=t[r];od.multiplyMatrices(s.projectionMatrix,s.matrixWorldInverse),i[r]===void 0&&(i[r]=new po),i[r].setFromProjectionMatrix(od,s.coordinateSystem,s.reversedDepth)}return this._count=t.length,this}getFrustum(e){return this._frustums[e]}intersectsObject(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsObject(e))return!0;return!1}intersectsSprite(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsSprite(e))return!0;return!1}intersectsSphere(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsSphere(e))return!0;return!1}intersectsBox(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsBox(e))return!0;return!1}containsPoint(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].containsPoint(e))return!0;return!1}copy(e){this.coordinateSystem=e.coordinateSystem;const t=this._frustums,i=e._frustums;for(let r=0;r<e._count;r++)t[r]===void 0&&(t[r]=new po),t[r].copy(i[r]);return this._count=e._count,this}clone(){return new Xf().copy(this)}}class km extends Jr{constructor(e){super(),this.isPointsMaterial=!0,this.type="PointsMaterial",this.color=new bt(16777215),this.map=null,this.alphaMap=null,this.size=1,this.sizeAttenuation=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.size=e.size,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}}const ld=new Ft,ju=new Om,rl=new wa,sl=new K;class XM extends ln{constructor(e=new In,t=new km){super(),this.isPoints=!0,this.type="Points",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0?this.morphTargetInfluences=e.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,e.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}intersectsFrustum(e){return e.intersectsObject(this)}raycast(e,t){const i=this.geometry,r=this.matrixWorld,s=e.params.Points.threshold,a=i.drawRange;if(i.boundingSphere===null&&i.computeBoundingSphere(),rl.copy(i.boundingSphere),rl.applyMatrix4(r),rl.radius+=s,e.ray.intersectsSphere(rl)===!1)return;ld.copy(r).invert(),ju.copy(e.ray).applyMatrix4(ld);const o=s/r.getMaxScaleOnAxis(),l=o*o,c=i.index,f=i.attributes.position;if(c!==null){const h=Math.max(0,a.start),d=Math.min(c.count,a.start+a.count);for(let g=h,x=d;g<x;g++){const m=c.getX(g);sl.fromBufferAttribute(f,m),cd(sl,m,l,r,e,t,this)}}else{const h=Math.max(0,a.start),d=Math.min(f.count,a.start+a.count);for(let g=h,x=d;g<x;g++)sl.fromBufferAttribute(f,g),cd(sl,g,l,r,e,t,this)}}updateMorphTargets(){const t=this.geometry.morphAttributes,i=Object.keys(t);if(i.length>0){const r=t[i[0]];if(r!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let s=0,a=r.length;s<a;s++){const o=r[s].name||String(s);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=s}}}}}function cd(n,e,t,i,r,s,a){const o=ju.distanceSqToPoint(n);if(o<t){const l=new K;ju.closestPointToPoint(n,l),l.applyMatrix4(i);const c=r.ray.origin.distanceTo(l);if(c<r.near||c>r.far)return;s.push({distance:c,distanceToRay:Math.sqrt(o),point:l,index:e,face:null,faceIndex:null,barycoord:null,object:a})}}class Gm extends Ln{constructor(e=[],t=qr,i,r,s,a,o,l,c,u){super(e,t,i,r,s,a,o,l,c,u),this.isCubeTexture=!0,this.flipY=!1}get images(){return this.image}set images(e){this.image=e}}class qf extends Ln{constructor(e,t,i,r,s,a,o,l,c){super(e,t,i,r,s,a,o,l,c),this.isCanvasTexture=!0,this.needsUpdate=!0}}class fa extends Ln{constructor(e,t,i=ji,r,s,a,o=Qt,l=Qt,c,u=yr,f=1){if(u!==yr&&u!==fr)throw new Error("THREE.DepthTexture: format must be either THREE.DepthFormat or THREE.DepthStencilFormat");const h={width:e,height:t,depth:f};super(h,r,s,a,o,l,u,i,c),this.isDepthTexture=!0,this.flipY=!1,this.generateMipmaps=!1,this.compareFunction=null}copy(e){return super.copy(e),this.source=new Wf(Object.assign({},e.image)),this.compareFunction=e.compareFunction,this}toJSON(e){const t=super.toJSON(e);return t.compareFunction=this.compareFunction,t}}class Hm extends fa{constructor(e,t=ji,i=qr,r,s,a=Qt,o=Qt,l,c=yr){const u={width:e,height:e,depth:1},f=[u,u,u,u,u,u];super(e,e,t,i,r,s,a,o,l,c),this.image=f,this.isCubeDepthTexture=!0,this.isCubeTexture=!0}get images(){return this.image}set images(e){this.image=e}}class Vm extends Ln{constructor(e=null){super(),this.sourceTexture=e,this.isExternalTexture=!0}copy(e){return super.copy(e),this.sourceTexture=e.sourceTexture,this}}class On extends In{constructor(e=1,t=1,i=1,r=1,s=1,a=1){super(),this.type="BoxGeometry",this.parameters={width:e,height:t,depth:i,widthSegments:r,heightSegments:s,depthSegments:a};const o=this;r=Math.floor(r),s=Math.floor(s),a=Math.floor(a);const l=[],c=[],u=[],f=[];let h=0,d=0;g("z","y","x",-1,-1,i,t,e,a,s,0),g("z","y","x",1,-1,i,t,-e,a,s,1),g("x","z","y",1,1,e,i,t,r,a,2),g("x","z","y",1,-1,e,i,-t,r,a,3),g("x","y","z",1,-1,e,t,i,r,s,4),g("x","y","z",-1,-1,e,t,-i,r,s,5),this.setIndex(l),this.setAttribute("position",new Ht(c,3)),this.setAttribute("normal",new Ht(u,3)),this.setAttribute("uv",new Ht(f,2));function g(x,m,v,M,E,S,R,w,_,b,U){const C=S/_,I=R/b,z=S/2,D=R/2,G=w/2,k=_+1,se=b+1;let H=0,ne=0;const j=new K;for(let fe=0;fe<se;fe++){const ie=fe*I-D;for(let _e=0;_e<k;_e++){const Se=_e*C-z;j[x]=Se*M,j[m]=ie*E,j[v]=G,c.push(j.x,j.y,j.z),j[x]=0,j[m]=0,j[v]=w>0?1:-1,u.push(j.x,j.y,j.z),f.push(_e/_),f.push(1-fe/b),H+=1}}for(let fe=0;fe<b;fe++)for(let ie=0;ie<_;ie++){const _e=h+ie+k*fe,Se=h+ie+k*(fe+1),O=h+(ie+1)+k*(fe+1),re=h+(ie+1)+k*fe;l.push(_e,Se,re),l.push(Se,O,re),ne+=6}o.addGroup(d,ne,U),d+=ne,h+=H}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new On(e.width,e.height,e.depth,e.widthSegments,e.heightSegments,e.depthSegments)}}class Yf extends In{constructor(e=1,t=32,i=0,r=Math.PI*2){super(),this.type="CircleGeometry",this.parameters={radius:e,segments:t,thetaStart:i,thetaLength:r},t=Math.max(3,t);const s=[],a=[],o=[],l=[],c=new K,u=new Ge;a.push(0,0,0),o.push(0,0,1),l.push(.5,.5);for(let f=0,h=3;f<=t;f++,h+=3){const d=i+f/t*r;c.x=e*Math.cos(d),c.y=e*Math.sin(d),a.push(c.x,c.y,c.z),o.push(0,0,1),u.x=(a[h]/e+1)/2,u.y=(a[h+1]/e+1)/2,l.push(u.x,u.y)}for(let f=1;f<=t;f++)s.push(f,f+1,0);this.setIndex(s),this.setAttribute("position",new Ht(a,3)),this.setAttribute("normal",new Ht(o,3)),this.setAttribute("uv",new Ht(l,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new Yf(e.radius,e.segments,e.thetaStart,e.thetaLength)}}class An extends In{constructor(e=1,t=1,i=1,r=32,s=1,a=!1,o=0,l=Math.PI*2){super(),this.type="CylinderGeometry",this.parameters={radiusTop:e,radiusBottom:t,height:i,radialSegments:r,heightSegments:s,openEnded:a,thetaStart:o,thetaLength:l};const c=this;r=Math.floor(r),s=Math.floor(s);const u=[],f=[],h=[],d=[];let g=0;const x=[],m=i/2;let v=0;M(),a===!1&&(e>0&&E(!0),t>0&&E(!1)),this.setIndex(u),this.setAttribute("position",new Ht(f,3)),this.setAttribute("normal",new Ht(h,3)),this.setAttribute("uv",new Ht(d,2));function M(){const S=new K,R=new K;let w=0;const _=(t-e)/i;for(let b=0;b<=s;b++){const U=[],C=b/s,I=C*(t-e)+e;for(let z=0;z<=r;z++){const D=z/r,G=D*l+o,k=Math.sin(G),se=Math.cos(G);R.x=I*k,R.y=-C*i+m,R.z=I*se,f.push(R.x,R.y,R.z),S.set(k,_,se).normalize(),h.push(S.x,S.y,S.z),d.push(D,1-C),U.push(g++)}x.push(U)}for(let b=0;b<r;b++)for(let U=0;U<s;U++){const C=x[U][b],I=x[U+1][b],z=x[U+1][b+1],D=x[U][b+1];(e>0||U!==0)&&(u.push(C,I,D),w+=3),(t>0||U!==s-1)&&(u.push(I,z,D),w+=3)}c.addGroup(v,w,0),v+=w}function E(S){const R=g,w=new Ge,_=new K;let b=0;const U=S===!0?e:t,C=S===!0?1:-1;for(let z=1;z<=r;z++)f.push(0,m*C,0),h.push(0,C,0),d.push(.5,.5),g++;const I=g;for(let z=0;z<=r;z++){const G=z/r*l+o,k=Math.cos(G),se=Math.sin(G);_.x=U*se,_.y=m*C,_.z=U*k,f.push(_.x,_.y,_.z),h.push(0,C,0),w.x=k*.5+.5,w.y=se*.5*C+.5,d.push(w.x,w.y),g++}for(let z=0;z<r;z++){const D=R+z,G=I+z;S===!0?u.push(G,G+1,D):u.push(G+1,G,D),b+=3}c.addGroup(v,b,S===!0?1:2),v+=b}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new An(e.radiusTop,e.radiusBottom,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}}class nr{constructor(){this.type="Curve",this.arcLengthDivisions=200,this.needsUpdate=!1,this.cacheArcLengths=null}getPoint(){pt("Curve: .getPoint() not implemented.")}getPointAt(e,t){const i=this.getUtoTmapping(e);return this.getPoint(i,t)}getPoints(e=5){const t=[];for(let i=0;i<=e;i++)t.push(this.getPoint(i/e));return t}getSpacedPoints(e=5){const t=[];for(let i=0;i<=e;i++)t.push(this.getPointAt(i/e));return t}getLength(){const e=this.getLengths();return e[e.length-1]}getLengths(e=this.arcLengthDivisions){if(this.cacheArcLengths&&this.cacheArcLengths.length===e+1&&!this.needsUpdate)return this.cacheArcLengths;this.needsUpdate=!1;const t=[];let i,r=this.getPoint(0),s=0;t.push(0);for(let a=1;a<=e;a++)i=this.getPoint(a/e),s+=i.distanceTo(r),t.push(s),r=i;return this.cacheArcLengths=t,t}updateArcLengths(){this.needsUpdate=!0,this.getLengths()}getUtoTmapping(e,t=null){const i=this.getLengths();let r=0;const s=i.length;let a;t?a=t:a=e*i[s-1];let o=0,l=s-1,c;for(;o<=l;)if(r=Math.floor(o+(l-o)/2),c=i[r]-a,c<0)o=r+1;else if(c>0)l=r-1;else{l=r;break}if(r=l,i[r]===a)return r/(s-1);const u=i[r],h=i[r+1]-u,d=(a-u)/h;return(r+d)/(s-1)}getTangent(e,t){let r=e-1e-4,s=e+1e-4;r<0&&(r=0),s>1&&(s=1);const a=this.getPoint(r),o=this.getPoint(s),l=t||(a.isVector2?new Ge:new K);return l.copy(o).sub(a).normalize(),l}getTangentAt(e,t){const i=this.getUtoTmapping(e);return this.getTangent(i,t)}computeFrenetFrames(e,t=!1){const i=new K,r=[],s=[],a=[],o=new K,l=new Ft;for(let d=0;d<=e;d++){const g=d/e;r[d]=this.getTangentAt(g,new K)}s[0]=new K,a[0]=new K;let c=Number.MAX_VALUE;const u=Math.abs(r[0].x),f=Math.abs(r[0].y),h=Math.abs(r[0].z);u<=c&&(c=u,i.set(1,0,0)),f<=c&&(c=f,i.set(0,1,0)),h<=c&&i.set(0,0,1),o.crossVectors(r[0],i).normalize(),s[0].crossVectors(r[0],o),a[0].crossVectors(r[0],s[0]);for(let d=1;d<=e;d++){if(s[d]=s[d-1].clone(),a[d]=a[d-1].clone(),o.crossVectors(r[d-1],r[d]),o.length()>Number.EPSILON){o.normalize();const g=Math.acos(yt(r[d-1].dot(r[d]),-1,1));s[d].applyMatrix4(l.makeRotationAxis(o,g))}a[d].crossVectors(r[d],s[d])}if(t===!0){let d=Math.acos(yt(s[0].dot(s[e]),-1,1));d/=e,r[0].dot(o.crossVectors(s[0],s[e]))>0&&(d=-d);for(let g=1;g<=e;g++)s[g].applyMatrix4(l.makeRotationAxis(r[g],d*g)),a[g].crossVectors(r[g],s[g])}return{tangents:r,normals:s,binormals:a}}clone(){return new this.constructor().copy(this)}copy(e){return this.arcLengthDivisions=e.arcLengthDivisions,this.cacheArcLengths=null,this}toJSON(){const e={metadata:{version:4.7,type:"Curve",generator:"Curve.toJSON"}};return e.arcLengthDivisions=this.arcLengthDivisions,e.type=this.type,e}fromJSON(e){return this.arcLengthDivisions=e.arcLengthDivisions,this.cacheArcLengths=null,this}}class Zf extends nr{constructor(e=0,t=0,i=1,r=1,s=0,a=Math.PI*2,o=!1,l=0){super(),this.isEllipseCurve=!0,this.type="EllipseCurve",this.aX=e,this.aY=t,this.xRadius=i,this.yRadius=r,this.aStartAngle=s,this.aEndAngle=a,this.aClockwise=o,this.aRotation=l}getPoint(e,t=new Ge){const i=t,r=Math.PI*2;let s=this.aEndAngle-this.aStartAngle;const a=Math.abs(s)<Number.EPSILON;for(;s<0;)s+=r;for(;s>r;)s-=r;s<Number.EPSILON&&(a?s=0:s=r),this.aClockwise===!0&&!a&&(s===r?s=-r:s=s-r);const o=this.aStartAngle+e*s;let l=this.aX+this.xRadius*Math.cos(o),c=this.aY+this.yRadius*Math.sin(o);if(this.aRotation!==0){const u=Math.cos(this.aRotation),f=Math.sin(this.aRotation),h=l-this.aX,d=c-this.aY;l=h*u-d*f+this.aX,c=h*f+d*u+this.aY}return i.set(l,c)}copy(e){return super.copy(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}toJSON(){const e=super.toJSON();return e.aX=this.aX,e.aY=this.aY,e.xRadius=this.xRadius,e.yRadius=this.yRadius,e.aStartAngle=this.aStartAngle,e.aEndAngle=this.aEndAngle,e.aClockwise=this.aClockwise,e.aRotation=this.aRotation,e}fromJSON(e){return super.fromJSON(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}}class qM extends Zf{constructor(e,t,i,r,s,a){super(e,t,i,i,r,s,a),this.isArcCurve=!0,this.type="ArcCurve"}}function Jf(){let n=0,e=0,t=0,i=0;function r(s,a,o,l){n=s,e=o,t=-3*s+3*a-2*o-l,i=2*s-2*a+o+l}return{initCatmullRom:function(s,a,o,l,c){r(a,o,c*(o-s),c*(l-a))},initNonuniformCatmullRom:function(s,a,o,l,c,u,f){let h=(a-s)/c-(o-s)/(c+u)+(o-a)/u,d=(o-a)/u-(l-a)/(u+f)+(l-o)/f;h*=u,d*=u,r(a,o,h,d)},calc:function(s){const a=s*s,o=a*s;return n+e*s+t*a+i*o}}}const ud=new K,fd=new K,Gc=new Jf,Hc=new Jf,Vc=new Jf;class YM extends nr{constructor(e=[],t=!1,i="centripetal",r=.5){super(),this.isCatmullRomCurve3=!0,this.type="CatmullRomCurve3",this.points=e,this.closed=t,this.curveType=i,this.tension=r}getPoint(e,t=new K){const i=t,r=this.points,s=r.length,a=(s-(this.closed?0:1))*e;let o=Math.floor(a),l=a-o;this.closed?o+=o>0?0:(Math.floor(Math.abs(o)/s)+1)*s:l===0&&o===s-1&&(o=s-2,l=1);let c,u;this.closed||o>0?c=r[(o-1)%s]:(fd.subVectors(r[0],r[1]).add(r[0]),c=fd);const f=r[o%s],h=r[(o+1)%s];if(this.closed||o+2<s?u=r[(o+2)%s]:(ud.subVectors(r[s-1],r[s-2]).add(r[s-1]),u=ud),this.curveType==="centripetal"||this.curveType==="chordal"){const d=this.curveType==="chordal"?.5:.25;let g=Math.pow(c.distanceToSquared(f),d),x=Math.pow(f.distanceToSquared(h),d),m=Math.pow(h.distanceToSquared(u),d);x<1e-4&&(x=1),g<1e-4&&(g=x),m<1e-4&&(m=x),Gc.initNonuniformCatmullRom(c.x,f.x,h.x,u.x,g,x,m),Hc.initNonuniformCatmullRom(c.y,f.y,h.y,u.y,g,x,m),Vc.initNonuniformCatmullRom(c.z,f.z,h.z,u.z,g,x,m)}else this.curveType==="catmullrom"&&(Gc.initCatmullRom(c.x,f.x,h.x,u.x,this.tension),Hc.initCatmullRom(c.y,f.y,h.y,u.y,this.tension),Vc.initCatmullRom(c.z,f.z,h.z,u.z,this.tension));return i.set(Gc.calc(l),Hc.calc(l),Vc.calc(l)),i}copy(e){super.copy(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(r.clone())}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}toJSON(){const e=super.toJSON();e.points=[];for(let t=0,i=this.points.length;t<i;t++){const r=this.points[t];e.points.push(r.toArray())}return e.closed=this.closed,e.curveType=this.curveType,e.tension=this.tension,e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(new K().fromArray(r))}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}}function hd(n,e,t,i,r){const s=(i-e)*.5,a=(r-t)*.5,o=n*n,l=n*o;return(2*t-2*i+s+a)*l+(-3*t+3*i-2*s-a)*o+s*n+t}function ZM(n,e){const t=1-n;return t*t*e}function JM(n,e){return 2*(1-n)*n*e}function KM(n,e){return n*n*e}function ja(n,e,t,i){return ZM(n,e)+JM(n,t)+KM(n,i)}function $M(n,e){const t=1-n;return t*t*t*e}function QM(n,e){const t=1-n;return 3*t*t*n*e}function jM(n,e){return 3*(1-n)*n*n*e}function e1(n,e){return n*n*n*e}function eo(n,e,t,i,r){return $M(n,e)+QM(n,t)+jM(n,i)+e1(n,r)}class Wm extends nr{constructor(e=new Ge,t=new Ge,i=new Ge,r=new Ge){super(),this.isCubicBezierCurve=!0,this.type="CubicBezierCurve",this.v0=e,this.v1=t,this.v2=i,this.v3=r}getPoint(e,t=new Ge){const i=t,r=this.v0,s=this.v1,a=this.v2,o=this.v3;return i.set(eo(e,r.x,s.x,a.x,o.x),eo(e,r.y,s.y,a.y,o.y)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}}class t1 extends nr{constructor(e=new K,t=new K,i=new K,r=new K){super(),this.isCubicBezierCurve3=!0,this.type="CubicBezierCurve3",this.v0=e,this.v1=t,this.v2=i,this.v3=r}getPoint(e,t=new K){const i=t,r=this.v0,s=this.v1,a=this.v2,o=this.v3;return i.set(eo(e,r.x,s.x,a.x,o.x),eo(e,r.y,s.y,a.y,o.y),eo(e,r.z,s.z,a.z,o.z)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}}class Xm extends nr{constructor(e=new Ge,t=new Ge){super(),this.isLineCurve=!0,this.type="LineCurve",this.v1=e,this.v2=t}getPoint(e,t=new Ge){const i=t;return e===1?i.copy(this.v2):(i.copy(this.v2).sub(this.v1),i.multiplyScalar(e).add(this.v1)),i}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new Ge){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class n1 extends nr{constructor(e=new K,t=new K){super(),this.isLineCurve3=!0,this.type="LineCurve3",this.v1=e,this.v2=t}getPoint(e,t=new K){const i=t;return e===1?i.copy(this.v2):(i.copy(this.v2).sub(this.v1),i.multiplyScalar(e).add(this.v1)),i}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new K){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class qm extends nr{constructor(e=new Ge,t=new Ge,i=new Ge){super(),this.isQuadraticBezierCurve=!0,this.type="QuadraticBezierCurve",this.v0=e,this.v1=t,this.v2=i}getPoint(e,t=new Ge){const i=t,r=this.v0,s=this.v1,a=this.v2;return i.set(ja(e,r.x,s.x,a.x),ja(e,r.y,s.y,a.y)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class i1 extends nr{constructor(e=new K,t=new K,i=new K){super(),this.isQuadraticBezierCurve3=!0,this.type="QuadraticBezierCurve3",this.v0=e,this.v1=t,this.v2=i}getPoint(e,t=new K){const i=t,r=this.v0,s=this.v1,a=this.v2;return i.set(ja(e,r.x,s.x,a.x),ja(e,r.y,s.y,a.y),ja(e,r.z,s.z,a.z)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class Ym extends nr{constructor(e=[]){super(),this.isSplineCurve=!0,this.type="SplineCurve",this.points=e}getPoint(e,t=new Ge){const i=t,r=this.points,s=(r.length-1)*e,a=Math.floor(s),o=s-a,l=r[a===0?a:a-1],c=r[a],u=r[a>r.length-2?r.length-1:a+1],f=r[a>r.length-3?r.length-1:a+2];return i.set(hd(o,l.x,c.x,u.x,f.x),hd(o,l.y,c.y,u.y,f.y)),i}copy(e){super.copy(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(r.clone())}return this}toJSON(){const e=super.toJSON();e.points=[];for(let t=0,i=this.points.length;t<i;t++){const r=this.points[t];e.points.push(r.toArray())}return e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(new Ge().fromArray(r))}return this}}var ef=Object.freeze({__proto__:null,ArcCurve:qM,CatmullRomCurve3:YM,CubicBezierCurve:Wm,CubicBezierCurve3:t1,EllipseCurve:Zf,LineCurve:Xm,LineCurve3:n1,QuadraticBezierCurve:qm,QuadraticBezierCurve3:i1,SplineCurve:Ym});class r1 extends nr{constructor(){super(),this.type="CurvePath",this.curves=[],this.autoClose=!1,this.cacheLengths=null}add(e){this.curves.push(e)}closePath(){const e=this.curves[0].getPoint(0),t=this.curves[this.curves.length-1].getPoint(1);if(!e.equals(t)){const i=e.isVector2===!0?"LineCurve":"LineCurve3";this.curves.push(new ef[i](t,e))}return this}getPoint(e,t){const i=e*this.getLength(),r=this.getCurveLengths();let s=0;for(;s<r.length;){if(r[s]>=i){const a=r[s]-i,o=this.curves[s],l=o.getLength(),c=l===0?0:1-a/l;return o.getPointAt(c,t)}s++}return null}getLength(){const e=this.getCurveLengths();return e[e.length-1]}updateArcLengths(){this.needsUpdate=!0,this.cacheLengths=null,this.getCurveLengths()}getCurveLengths(){if(this.cacheLengths&&this.cacheLengths.length===this.curves.length)return this.cacheLengths;const e=[];let t=0;for(let i=0,r=this.curves.length;i<r;i++)t+=this.curves[i].getLength(),e.push(t);return this.cacheLengths=e,e}getSpacedPoints(e=40){const t=[];for(let i=0;i<=e;i++)t.push(this.getPoint(i/e));return this.autoClose&&t.push(t[0]),t}getPoints(e=12){const t=[];let i;for(let r=0,s=this.curves;r<s.length;r++){const a=s[r],o=a.isEllipseCurve?e*2:a.isLineCurve||a.isLineCurve3?1:a.isSplineCurve?e*a.points.length:e,l=a.getPoints(o);for(let c=0;c<l.length;c++){const u=l[c];i&&i.equals(u)||(t.push(u),i=u)}}return this.autoClose&&t.length>1&&!t[t.length-1].equals(t[0])&&t.push(t[0]),t}copy(e){super.copy(e),this.curves=[];for(let t=0,i=e.curves.length;t<i;t++){const r=e.curves[t];this.curves.push(r.clone())}return this.autoClose=e.autoClose,this.cacheLengths=null,this}toJSON(){const e=super.toJSON();e.autoClose=this.autoClose,e.curves=[];for(let t=0,i=this.curves.length;t<i;t++){const r=this.curves[t];e.curves.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.autoClose=e.autoClose,this.curves=[];for(let t=0,i=e.curves.length;t<i;t++){const r=e.curves[t];this.curves.push(new ef[r.type]().fromJSON(r))}return this.cacheLengths=null,this}}class dd extends r1{constructor(e){super(),this.type="Path",this.currentPoint=new Ge,e&&this.setFromPoints(e)}setFromPoints(e){this.moveTo(e[0].x,e[0].y);for(let t=1,i=e.length;t<i;t++)this.lineTo(e[t].x,e[t].y);return this}moveTo(e,t){return this.currentPoint.set(e,t),this}lineTo(e,t){const i=new Xm(this.currentPoint.clone(),new Ge(e,t));return this.curves.push(i),this.currentPoint.set(e,t),this}quadraticCurveTo(e,t,i,r){const s=new qm(this.currentPoint.clone(),new Ge(e,t),new Ge(i,r));return this.curves.push(s),this.currentPoint.set(i,r),this}bezierCurveTo(e,t,i,r,s,a){const o=new Wm(this.currentPoint.clone(),new Ge(e,t),new Ge(i,r),new Ge(s,a));return this.curves.push(o),this.currentPoint.set(s,a),this}splineThru(e){const t=[this.currentPoint.clone()].concat(e),i=new Ym(t);return this.curves.push(i),this.currentPoint.copy(e[e.length-1]),this}arc(e,t,i,r,s,a){const o=this.currentPoint.x,l=this.currentPoint.y;return this.absarc(e+o,t+l,i,r,s,a),this}absarc(e,t,i,r,s,a){return this.absellipse(e,t,i,i,r,s,a),this}ellipse(e,t,i,r,s,a,o,l){const c=this.currentPoint.x,u=this.currentPoint.y;return this.absellipse(e+c,t+u,i,r,s,a,o,l),this}absellipse(e,t,i,r,s,a,o,l){const c=new Zf(e,t,i,r,s,a,o,l);if(this.curves.length>0){const f=c.getPoint(0);f.equals(this.currentPoint)||this.lineTo(f.x,f.y)}this.curves.push(c);const u=c.getPoint(1);return this.currentPoint.copy(u),this}copy(e){return super.copy(e),this.currentPoint.copy(e.currentPoint),this}toJSON(){const e=super.toJSON();return e.currentPoint=this.currentPoint.toArray(),e}fromJSON(e){return super.fromJSON(e),this.currentPoint.fromArray(e.currentPoint),this}}class tf extends dd{constructor(e){super(e),this.uuid=Yr(),this.type="Shape",this.holes=[]}getPointsHoles(e){const t=[];for(let i=0,r=this.holes.length;i<r;i++)t[i]=this.holes[i].getPoints(e);return t}extractPoints(e){return{shape:this.getPoints(e),holes:this.getPointsHoles(e)}}copy(e){super.copy(e),this.holes=[];for(let t=0,i=e.holes.length;t<i;t++){const r=e.holes[t];this.holes.push(r.clone())}return this}toJSON(){const e=super.toJSON();e.uuid=this.uuid,e.holes=[];for(let t=0,i=this.holes.length;t<i;t++){const r=this.holes[t];e.holes.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.uuid=e.uuid,this.holes=[];for(let t=0,i=e.holes.length;t<i;t++){const r=e.holes[t];this.holes.push(new dd().fromJSON(r))}return this}}function s1(n,e,t=2){const i=e&&e.length,r=i?e[0]*t:n.length;let s=Zm(n,0,r,t,!0);const a=[];if(!s||s.next===s.prev)return a;let o,l,c;if(i&&(s=u1(n,e,s,t)),n.length>80*t){o=n[0],l=n[1];let u=o,f=l;for(let h=t;h<r;h+=t){const d=n[h],g=n[h+1];d<o&&(o=d),g<l&&(l=g),d>u&&(u=d),g>f&&(f=g)}c=Math.max(u-o,f-l),c=c!==0?32767/c:0}return mo(s,a,t,o,l,c,0),a}function Zm(n,e,t,i,r){let s;if(r===S1(n,e,t,i)>0)for(let a=e;a<t;a+=i)s=pd(a/i|0,n[a],n[a+1],s);else for(let a=t-i;a>=e;a-=i)s=pd(a/i|0,n[a],n[a+1],s);return s&&ha(s,s.next)&&(go(s),s=s.next),s}function bs(n,e){if(!n)return n;e||(e=n);let t=n,i;do if(i=!1,!t.steiner&&(ha(t,t.next)||Jt(t.prev,t,t.next)===0)){if(go(t),t=e=t.prev,t===t.next)break;i=!0}else t=t.next;while(i||t!==e);return e}function mo(n,e,t,i,r,s,a){if(!n)return;!a&&s&&m1(n,i,r,s);let o=n;for(;n.prev!==n.next;){const l=n.prev,c=n.next;if(s?o1(n,i,r,s):a1(n)){e.push(l.i,n.i,c.i),go(n),n=c.next,o=c.next;continue}if(n=c,n===o){a?a===1?(n=l1(bs(n),e),mo(n,e,t,i,r,s,2)):a===2&&c1(n,e,t,i,r,s):mo(bs(n),e,t,i,r,s,1);break}}}function a1(n){const e=n.prev,t=n,i=n.next;if(Jt(e,t,i)>=0)return!1;const r=e.x,s=t.x,a=i.x,o=e.y,l=t.y,c=i.y,u=Math.min(r,s,a),f=Math.min(o,l,c),h=Math.max(r,s,a),d=Math.max(o,l,c);let g=i.next;for(;g!==e;){if(g.x>=u&&g.x<=h&&g.y>=f&&g.y<=d&&Za(r,o,s,l,a,c,g.x,g.y)&&Jt(g.prev,g,g.next)>=0)return!1;g=g.next}return!0}function o1(n,e,t,i){const r=n.prev,s=n,a=n.next;if(Jt(r,s,a)>=0)return!1;const o=r.x,l=s.x,c=a.x,u=r.y,f=s.y,h=a.y,d=Math.min(o,l,c),g=Math.min(u,f,h),x=Math.max(o,l,c),m=Math.max(u,f,h),v=nf(d,g,e,t,i),M=nf(x,m,e,t,i);let E=n.prevZ,S=n.nextZ;for(;E&&E.z>=v&&S&&S.z<=M;){if(E.x>=d&&E.x<=x&&E.y>=g&&E.y<=m&&E!==r&&E!==a&&Za(o,u,l,f,c,h,E.x,E.y)&&Jt(E.prev,E,E.next)>=0||(E=E.prevZ,S.x>=d&&S.x<=x&&S.y>=g&&S.y<=m&&S!==r&&S!==a&&Za(o,u,l,f,c,h,S.x,S.y)&&Jt(S.prev,S,S.next)>=0))return!1;S=S.nextZ}for(;E&&E.z>=v;){if(E.x>=d&&E.x<=x&&E.y>=g&&E.y<=m&&E!==r&&E!==a&&Za(o,u,l,f,c,h,E.x,E.y)&&Jt(E.prev,E,E.next)>=0)return!1;E=E.prevZ}for(;S&&S.z<=M;){if(S.x>=d&&S.x<=x&&S.y>=g&&S.y<=m&&S!==r&&S!==a&&Za(o,u,l,f,c,h,S.x,S.y)&&Jt(S.prev,S,S.next)>=0)return!1;S=S.nextZ}return!0}function l1(n,e){let t=n;do{const i=t.prev,r=t.next.next;!ha(i,r)&&Km(i,t,t.next,r)&&vo(i,r)&&vo(r,i)&&(e.push(i.i,t.i,r.i),go(t),go(t.next),t=n=r),t=t.next}while(t!==n);return bs(t)}function c1(n,e,t,i,r,s){let a=n;do{let o=a.next.next;for(;o!==a.prev;){if(a.i!==o.i&&_1(a,o)){let l=$m(a,o);a=bs(a,a.next),l=bs(l,l.next),mo(a,e,t,i,r,s,0),mo(l,e,t,i,r,s,0);return}o=o.next}a=a.next}while(a!==n)}function u1(n,e,t,i){const r=[];for(let s=0,a=e.length;s<a;s++){const o=e[s]*i,l=s<a-1?e[s+1]*i:n.length,c=Zm(n,o,l,i,!1);c===c.next&&(c.steiner=!0),r.push(g1(c))}r.sort(f1);for(let s=0;s<r.length;s++)t=h1(r[s],t);return t}function f1(n,e){let t=n.x-e.x;if(t===0&&(t=n.y-e.y,t===0)){const i=(n.next.y-n.y)/(n.next.x-n.x),r=(e.next.y-e.y)/(e.next.x-e.x);t=i-r}return t}function h1(n,e){const t=d1(n,e);if(!t)return e;const i=$m(t,n);return bs(i,i.next),bs(t,t.next)}function d1(n,e){let t=e;const i=n.x,r=n.y;let s=-1/0,a;if(ha(n,t))return t;do{if(ha(n,t.next))return t.next;if(r<=t.y&&r>=t.next.y&&t.next.y!==t.y){const f=t.x+(r-t.y)*(t.next.x-t.x)/(t.next.y-t.y);if(f<=i&&f>s&&(s=f,a=t.x<t.next.x?t:t.next,f===i))return a}t=t.next}while(t!==e);if(!a)return null;const o=a,l=a.x,c=a.y;let u=1/0;t=a;do{if(i>=t.x&&t.x>=l&&i!==t.x&&Jm(r<c?i:s,r,l,c,r<c?s:i,r,t.x,t.y)){const f=Math.abs(r-t.y)/(i-t.x);vo(t,n)&&(f<u||f===u&&(t.x>a.x||t.x===a.x&&p1(a,t)))&&(a=t,u=f)}t=t.next}while(t!==o);return a}function p1(n,e){return Jt(n.prev,n,e.prev)<0&&Jt(e.next,n,n.next)<0}function m1(n,e,t,i){let r=n;do r.z===0&&(r.z=nf(r.x,r.y,e,t,i)),r.prevZ=r.prev,r.nextZ=r.next,r=r.next;while(r!==n);r.prevZ.nextZ=null,r.prevZ=null,v1(r)}function v1(n){let e,t=1;do{let i=n,r;n=null;let s=null;for(e=0;i;){e++;let a=i,o=0;for(let c=0;c<t&&(o++,a=a.nextZ,!!a);c++);let l=t;for(;o>0||l>0&&a;)o!==0&&(l===0||!a||i.z<=a.z)?(r=i,i=i.nextZ,o--):(r=a,a=a.nextZ,l--),s?s.nextZ=r:n=r,r.prevZ=s,s=r;i=a}s.nextZ=null,t*=2}while(e>1);return n}function nf(n,e,t,i,r){return n=(n-t)*r|0,e=(e-i)*r|0,n=(n|n<<8)&16711935,n=(n|n<<4)&252645135,n=(n|n<<2)&858993459,n=(n|n<<1)&1431655765,e=(e|e<<8)&16711935,e=(e|e<<4)&252645135,e=(e|e<<2)&858993459,e=(e|e<<1)&1431655765,n|e<<1}function g1(n){let e=n,t=n;do(e.x<t.x||e.x===t.x&&e.y<t.y)&&(t=e),e=e.next;while(e!==n);return t}function Jm(n,e,t,i,r,s,a,o){return(r-a)*(e-o)>=(n-a)*(s-o)&&(n-a)*(i-o)>=(t-a)*(e-o)&&(t-a)*(s-o)>=(r-a)*(i-o)}function Za(n,e,t,i,r,s,a,o){return!(n===a&&e===o)&&Jm(n,e,t,i,r,s,a,o)}function _1(n,e){return n.next.i!==e.i&&n.prev.i!==e.i&&!x1(n,e)&&(vo(n,e)&&vo(e,n)&&M1(n,e)&&(Jt(n.prev,n,e.prev)||Jt(n,e.prev,e))||ha(n,e)&&Jt(n.prev,n,n.next)>0&&Jt(e.prev,e,e.next)>0)}function Jt(n,e,t){return(e.y-n.y)*(t.x-e.x)-(e.x-n.x)*(t.y-e.y)}function ha(n,e){return n.x===e.x&&n.y===e.y}function Km(n,e,t,i){const r=ol(Jt(n,e,t)),s=ol(Jt(n,e,i)),a=ol(Jt(t,i,n)),o=ol(Jt(t,i,e));return!!(r!==s&&a!==o||r===0&&al(n,t,e)||s===0&&al(n,i,e)||a===0&&al(t,n,i)||o===0&&al(t,e,i))}function al(n,e,t){return e.x<=Math.max(n.x,t.x)&&e.x>=Math.min(n.x,t.x)&&e.y<=Math.max(n.y,t.y)&&e.y>=Math.min(n.y,t.y)}function ol(n){return n>0?1:n<0?-1:0}function x1(n,e){let t=n;do{if(t.i!==n.i&&t.next.i!==n.i&&t.i!==e.i&&t.next.i!==e.i&&Km(t,t.next,n,e))return!0;t=t.next}while(t!==n);return!1}function vo(n,e){return Jt(n.prev,n,n.next)<0?Jt(n,e,n.next)>=0&&Jt(n,n.prev,e)>=0:Jt(n,e,n.prev)<0||Jt(n,n.next,e)<0}function M1(n,e){let t=n,i=!1;const r=(n.x+e.x)/2,s=(n.y+e.y)/2;do t.y>s!=t.next.y>s&&t.next.y!==t.y&&r<(t.next.x-t.x)*(s-t.y)/(t.next.y-t.y)+t.x&&(i=!i),t=t.next;while(t!==n);return i}function $m(n,e){const t=rf(n.i,n.x,n.y),i=rf(e.i,e.x,e.y),r=n.next,s=e.prev;return n.next=e,e.prev=n,t.next=r,r.prev=t,i.next=t,t.prev=i,s.next=i,i.prev=s,i}function pd(n,e,t,i){const r=rf(n,e,t);return i?(r.next=i.next,r.prev=i,i.next.prev=r,i.next=r):(r.prev=r,r.next=r),r}function go(n){n.next.prev=n.prev,n.prev.next=n.next,n.prevZ&&(n.prevZ.nextZ=n.nextZ),n.nextZ&&(n.nextZ.prevZ=n.prevZ)}function rf(n,e,t){return{i:n,x:e,y:t,prev:null,next:null,z:0,prevZ:null,nextZ:null,steiner:!1}}function S1(n,e,t,i){let r=0;for(let s=e,a=t-i;s<t;s+=i)r+=(n[a]-n[s])*(n[s+1]+n[a+1]),a=s;return r}class y1{static triangulate(e,t,i=2){return s1(e,t,i)}}class Zs{static area(e){const t=e.length;let i=0;for(let r=t-1,s=0;s<t;r=s++)i+=e[r].x*e[s].y-e[s].x*e[r].y;return i*.5}static isClockWise(e){return Zs.area(e)<0}static triangulateShape(e,t){const i=[],r=[],s=[];md(e),vd(i,e);let a=e.length;t.forEach(md);for(let l=0;l<t.length;l++)r.push(a),a+=t[l].length,vd(i,t[l]);const o=y1.triangulate(i,r);for(let l=0;l<o.length;l+=3)s.push(o.slice(l,l+3));return s}}function md(n){const e=n.length;e>2&&n[e-1].equals(n[0])&&n.pop()}function vd(n,e){for(let t=0;t<e.length;t++)n.push(e[t].x),n.push(e[t].y)}class Wl extends In{constructor(e=new tf([new Ge(.5,.5),new Ge(-.5,.5),new Ge(-.5,-.5),new Ge(.5,-.5)]),t={}){super(),this.type="ExtrudeGeometry",this.parameters={shapes:e,options:t},e=Array.isArray(e)?e:[e];const i=this,r=[],s=[];for(let o=0,l=e.length;o<l;o++){const c=e[o];a(c)}this.setAttribute("position",new Ht(r,3)),this.setAttribute("uv",new Ht(s,2)),this.computeVertexNormals();function a(o){const l=[],c=t.curveSegments!==void 0?t.curveSegments:12,u=t.steps!==void 0?t.steps:1,f=t.depth!==void 0?t.depth:1;let h=t.bevelEnabled!==void 0?t.bevelEnabled:!0,d=t.bevelThickness!==void 0?t.bevelThickness:.2,g=t.bevelSize!==void 0?t.bevelSize:d-.1,x=t.bevelOffset!==void 0?t.bevelOffset:0,m=t.bevelSegments!==void 0?t.bevelSegments:3;const v=t.extrudePath,M=t.UVGenerator!==void 0?t.UVGenerator:b1;let E,S=!1,R,w,_,b;if(v){E=v.getSpacedPoints(u),S=!0,h=!1;const T=v.isCatmullRomCurve3?v.closed:!1;R=v.computeFrenetFrames(u,T),w=new K,_=new K,b=new K}h||(m=0,d=0,g=0,x=0);const U=o.extractPoints(c);let C=U.shape;const I=U.holes;!Zs.isClockWise(C)&&(C=C.reverse());for(let T=0,N=I.length;T<N;T++){const Q=I[T];Zs.isClockWise(Q)&&(I[T]=Q.reverse())}function D(T){const Q=10000000000000001e-36;let Z=T[0];for(let ee=1;ee<=T.length;ee++){const pe=ee%T.length,ae=T[pe],ye=ae.x-Z.x,he=ae.y-Z.y,le=ye*ye+he*he,L=Math.max(Math.abs(ae.x),Math.abs(ae.y),Math.abs(Z.x),Math.abs(Z.y)),Oe=Q*L*L;if(le<=Oe){T.splice(pe,1),ee--;continue}Z=ae}}D(C),I.forEach(D);const G=I.length,k=C;for(let T=0;T<G;T++){const N=I[T];C=C.concat(N)}function se(T,N,Q){return N||Ct("ExtrudeGeometry: vec does not exist"),T.clone().addScaledVector(N,Q)}const H=C.length;function ne(T,N,Q){let Z,ee,pe;const ae=T.x-N.x,ye=T.y-N.y,he=Q.x-T.x,le=Q.y-T.y,L=ae*ae+ye*ye,Oe=ae*le-ye*he;if(Math.abs(Oe)>Number.EPSILON){const Ne=Math.sqrt(L),Ce=Math.sqrt(he*he+le*le),Me=N.x-ye/Ne,Ue=N.y+ae/Ne,ke=Q.x-le/Ce,$e=Q.y+he/Ce,P=((ke-Me)*le-($e-Ue)*he)/(ae*le-ye*he);Z=Me+ae*P-T.x,ee=Ue+ye*P-T.y;const y=Z*Z+ee*ee;if(y<=2)return new Ge(Z,ee);pe=Math.sqrt(y/2)}else{let Ne=!1;ae>Number.EPSILON?he>Number.EPSILON&&(Ne=!0):ae<-Number.EPSILON?he<-Number.EPSILON&&(Ne=!0):Math.sign(ye)===Math.sign(le)&&(Ne=!0),Ne?(Z=-ye,ee=ae,pe=Math.sqrt(L)):(Z=ae,ee=ye,pe=Math.sqrt(L/2))}return new Ge(Z/pe,ee/pe)}const j=[];for(let T=0,N=k.length,Q=N-1,Z=T+1;T<N;T++,Q++,Z++)Q===N&&(Q=0),Z===N&&(Z=0),j[T]=ne(k[T],k[Q],k[Z]);const fe=[];let ie,_e=j.concat();for(let T=0,N=G;T<N;T++){const Q=I[T];ie=[];for(let Z=0,ee=Q.length,pe=ee-1,ae=Z+1;Z<ee;Z++,pe++,ae++)pe===ee&&(pe=0),ae===ee&&(ae=0),ie[Z]=ne(Q[Z],Q[pe],Q[ae]);fe.push(ie),_e=_e.concat(ie)}let Se;if(m===0)Se=Zs.triangulateShape(k,I);else{const T=[],N=[];for(let Q=0;Q<m;Q++){const Z=Q/m,ee=d*Math.cos(Z*Math.PI/2),pe=g*Math.sin(Z*Math.PI/2)+x;for(let ae=0,ye=k.length;ae<ye;ae++){const he=se(k[ae],j[ae],pe);V(he.x,he.y,-ee),Z===0&&T.push(he)}for(let ae=0,ye=G;ae<ye;ae++){const he=I[ae];ie=fe[ae];const le=[];for(let L=0,Oe=he.length;L<Oe;L++){const Ne=se(he[L],ie[L],pe);V(Ne.x,Ne.y,-ee),Z===0&&le.push(Ne)}Z===0&&N.push(le)}}Se=Zs.triangulateShape(T,N)}const O=Se.length,re=g+x;for(let T=0;T<H;T++){const N=h?se(C[T],_e[T],re):C[T];S?(_.copy(R.normals[0]).multiplyScalar(N.x),w.copy(R.binormals[0]).multiplyScalar(N.y),b.copy(E[0]).add(_).add(w),V(b.x,b.y,b.z)):V(N.x,N.y,0)}for(let T=1;T<=u;T++)for(let N=0;N<H;N++){const Q=h?se(C[N],_e[N],re):C[N];S?(_.copy(R.normals[T]).multiplyScalar(Q.x),w.copy(R.binormals[T]).multiplyScalar(Q.y),b.copy(E[T]).add(_).add(w),V(b.x,b.y,b.z)):V(Q.x,Q.y,f/u*T)}for(let T=m-1;T>=0;T--){const N=T/m,Q=d*Math.cos(N*Math.PI/2),Z=g*Math.sin(N*Math.PI/2)+x;for(let ee=0,pe=k.length;ee<pe;ee++){const ae=se(k[ee],j[ee],Z);V(ae.x,ae.y,f+Q)}for(let ee=0,pe=I.length;ee<pe;ee++){const ae=I[ee];ie=fe[ee];for(let ye=0,he=ae.length;ye<he;ye++){const le=se(ae[ye],ie[ye],Z);S?V(le.x,le.y+E[u-1].y,E[u-1].x+Q):V(le.x,le.y,f+Q)}}}ge(),xe();function ge(){const T=r.length/3;if(h){let N=0,Q=H*N;for(let Z=0;Z<O;Z++){const ee=Se[Z];J(ee[2]+Q,ee[1]+Q,ee[0]+Q)}N=u+m*2,Q=H*N;for(let Z=0;Z<O;Z++){const ee=Se[Z];J(ee[0]+Q,ee[1]+Q,ee[2]+Q)}}else{for(let N=0;N<O;N++){const Q=Se[N];J(Q[2],Q[1],Q[0])}for(let N=0;N<O;N++){const Q=Se[N];J(Q[0]+H*u,Q[1]+H*u,Q[2]+H*u)}}i.addGroup(T,r.length/3-T,0)}function xe(){const T=r.length/3;let N=0;W(k,N),N+=k.length;for(let Q=0,Z=I.length;Q<Z;Q++){const ee=I[Q];W(ee,N),N+=ee.length}i.addGroup(T,r.length/3-T,1)}function W(T,N){let Q=T.length;for(;--Q>=0;){const Z=Q;let ee=Q-1;ee<0&&(ee=T.length-1);for(let pe=0,ae=u+m*2;pe<ae;pe++){const ye=H*pe,he=H*(pe+1),le=N+Z+ye,L=N+ee+ye,Oe=N+ee+he,Ne=N+Z+he;q(le,L,Oe,Ne)}}}function V(T,N,Q){l.push(T),l.push(N),l.push(Q)}function J(T,N,Q){B(T),B(N),B(Q);const Z=r.length/3,ee=M.generateTopUV(i,r,Z-3,Z-2,Z-1);$(ee[0]),$(ee[1]),$(ee[2])}function q(T,N,Q,Z){B(T),B(N),B(Z),B(N),B(Q),B(Z);const ee=r.length/3,pe=M.generateSideWallUV(i,r,ee-6,ee-3,ee-2,ee-1);$(pe[0]),$(pe[1]),$(pe[3]),$(pe[1]),$(pe[2]),$(pe[3])}function B(T){r.push(l[T*3+0]),r.push(l[T*3+1]),r.push(l[T*3+2])}function $(T){s.push(T.x),s.push(T.y)}}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){const e=super.toJSON(),t=this.parameters.shapes,i=this.parameters.options;return w1(t,i,e)}static fromJSON(e,t){const i=[];for(let s=0,a=e.shapes.length;s<a;s++){const o=t[e.shapes[s]];i.push(o)}const r=e.options.extrudePath;return r!==void 0&&(e.options.extrudePath=new ef[r.type]().fromJSON(r)),new Wl(i,e.options)}}const b1={generateTopUV:function(n,e,t,i,r){const s=e[t*3],a=e[t*3+1],o=e[i*3],l=e[i*3+1],c=e[r*3],u=e[r*3+1];return[new Ge(s,a),new Ge(o,l),new Ge(c,u)]},generateSideWallUV:function(n,e,t,i,r,s){const a=e[t*3],o=e[t*3+1],l=e[t*3+2],c=e[i*3],u=e[i*3+1],f=e[i*3+2],h=e[r*3],d=e[r*3+1],g=e[r*3+2],x=e[s*3],m=e[s*3+1],v=e[s*3+2];return Math.abs(o-u)<Math.abs(a-c)?[new Ge(a,1-l),new Ge(c,1-f),new Ge(h,1-g),new Ge(x,1-v)]:[new Ge(o,1-l),new Ge(u,1-f),new Ge(d,1-g),new Ge(m,1-v)]}};function w1(n,e,t){if(t.shapes=[],Array.isArray(n))for(let i=0,r=n.length;i<r;i++){const s=n[i];t.shapes.push(s.uuid)}else t.shapes.push(n.uuid);return t.options=Object.assign({},e),e.extrudePath!==void 0&&(t.options.extrudePath=e.extrudePath.toJSON()),t}class ps extends In{constructor(e=1,t=1,i=1,r=1){super(),this.type="PlaneGeometry",this.parameters={width:e,height:t,widthSegments:i,heightSegments:r};const s=e/2,a=t/2,o=Math.floor(i),l=Math.floor(r),c=o+1,u=l+1,f=e/o,h=t/l,d=[],g=[],x=[],m=[];for(let v=0;v<u;v++){const M=v*h-a;for(let E=0;E<c;E++){const S=E*f-s;g.push(S,-M,0),x.push(0,0,1),m.push(E/o),m.push(1-v/l)}}for(let v=0;v<l;v++)for(let M=0;M<o;M++){const E=M+c*v,S=M+c*(v+1),R=M+1+c*(v+1),w=M+1+c*v;d.push(E,S,w),d.push(S,R,w)}this.setIndex(d),this.setAttribute("position",new Ht(g,3)),this.setAttribute("normal",new Ht(x,3)),this.setAttribute("uv",new Ht(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new ps(e.width,e.height,e.widthSegments,e.heightSegments)}}class ec extends In{constructor(e=.5,t=1,i=32,r=1,s=0,a=Math.PI*2){super(),this.type="RingGeometry",this.parameters={innerRadius:e,outerRadius:t,thetaSegments:i,phiSegments:r,thetaStart:s,thetaLength:a},i=Math.max(3,i),r=Math.max(1,r);const o=[],l=[],c=[],u=[];let f=e;const h=(t-e)/r,d=new K,g=new Ge;for(let x=0;x<=r;x++){for(let m=0;m<=i;m++){const v=s+m/i*a;d.x=f*Math.cos(v),d.y=f*Math.sin(v),l.push(d.x,d.y,d.z),c.push(0,0,1),g.x=(d.x/t+1)/2,g.y=(d.y/t+1)/2,u.push(g.x,g.y)}f+=h}for(let x=0;x<r;x++){const m=x*(i+1);for(let v=0;v<i;v++){const M=v+m,E=M,S=M+i+1,R=M+i+2,w=M+1;o.push(E,S,w),o.push(S,R,w)}}this.setIndex(o),this.setAttribute("position",new Ht(l,3)),this.setAttribute("normal",new Ht(c,3)),this.setAttribute("uv",new Ht(u,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new ec(e.innerRadius,e.outerRadius,e.thetaSegments,e.phiSegments,e.thetaStart,e.thetaLength)}}class ta extends In{constructor(e=1,t=32,i=16,r=0,s=Math.PI*2,a=0,o=Math.PI){super(),this.type="SphereGeometry",this.parameters={radius:e,widthSegments:t,heightSegments:i,phiStart:r,phiLength:s,thetaStart:a,thetaLength:o},t=Math.max(3,Math.floor(t)),i=Math.max(2,Math.floor(i));const l=Math.min(a+o,Math.PI);let c=0;const u=[],f=new K,h=new K,d=[],g=[],x=[],m=[];for(let v=0;v<=i;v++){const M=[],E=v/i,S=a+E*o,R=e*Math.cos(S),w=Math.sqrt(e*e-R*R);let _=0;v===0&&a===0?_=.5/t:v===i&&l===Math.PI&&(_=-.5/t);for(let b=0;b<=t;b++){const U=b/t,C=r+U*s;f.x=-w*Math.cos(C),f.y=R,f.z=w*Math.sin(C),g.push(f.x,f.y,f.z),h.copy(f).normalize(),x.push(h.x,h.y,h.z),m.push(U+_,1-E),M.push(c++)}u.push(M)}for(let v=0;v<i;v++)for(let M=0;M<t;M++){const E=u[v][M+1],S=u[v][M],R=u[v+1][M],w=u[v+1][M+1];(v!==0||a>0)&&d.push(E,S,w),(v!==i-1||l<Math.PI)&&d.push(S,R,w)}this.setIndex(d),this.setAttribute("position",new Ht(g,3)),this.setAttribute("normal",new Ht(x,3)),this.setAttribute("uv",new Ht(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new ta(e.radius,e.widthSegments,e.heightSegments,e.phiStart,e.phiLength,e.thetaStart,e.thetaLength)}}class _o extends In{constructor(e=1,t=.4,i=12,r=48,s=Math.PI*2,a=0,o=Math.PI*2){super(),this.type="TorusGeometry",this.parameters={radius:e,tube:t,radialSegments:i,tubularSegments:r,arc:s,thetaStart:a,thetaLength:o},i=Math.floor(i),r=Math.floor(r);const l=[],c=[],u=[],f=[],h=new K,d=new K,g=new K;for(let x=0;x<=i;x++){const m=a+x/i*o;for(let v=0;v<=r;v++){const M=v/r*s;d.x=(e+t*Math.cos(m))*Math.cos(M),d.y=(e+t*Math.cos(m))*Math.sin(M),d.z=t*Math.sin(m),c.push(d.x,d.y,d.z),h.x=e*Math.cos(M),h.y=e*Math.sin(M),g.subVectors(d,h).normalize(),u.push(g.x,g.y,g.z),f.push(v/r),f.push(x/i)}}for(let x=1;x<=i;x++)for(let m=1;m<=r;m++){const v=(r+1)*x+m-1,M=(r+1)*(x-1)+m-1,E=(r+1)*(x-1)+m,S=(r+1)*x+m;l.push(v,M,S),l.push(M,E,S)}this.setIndex(l),this.setAttribute("position",new Ht(c,3)),this.setAttribute("normal",new Ht(u,3)),this.setAttribute("uv",new Ht(f,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new _o(e.radius,e.tube,e.radialSegments,e.tubularSegments,e.arc,e.thetaStart,e.thetaLength)}}function da(n){const e={};for(const t in n){e[t]={};for(const i in n[t]){const r=n[t][i];if(gd(r))r.isRenderTargetTexture?(pt("UniformsUtils: Textures of render targets cannot be cloned via cloneUniforms() or mergeUniforms()."),e[t][i]=null):e[t][i]=r.clone();else if(Array.isArray(r))if(gd(r[0])){const s=[];for(let a=0,o=r.length;a<o;a++)s[a]=r[a].clone();e[t][i]=s}else e[t][i]=r.slice();else e[t][i]=r}}return e}function Un(n){const e={};for(let t=0;t<n.length;t++){const i=da(n[t]);for(const r in i)e[r]=i[r]}return e}function gd(n){return n&&(n.isColor||n.isMatrix3||n.isMatrix4||n.isVector2||n.isVector3||n.isVector4||n.isTexture||n.isQuaternion)}function E1(n){const e=[];for(let t=0;t<n.length;t++)e.push(n[t].clone());return e}function Qm(n){const e=n.getRenderTarget();return e===null?n.outputColorSpace:e.isXRRenderTarget===!0?e.texture.colorSpace:Tt.workingColorSpace}const T1={clone:da,merge:Un};var A1=`void main() {
	gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
}`,R1=`void main() {
	gl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );
}`;class Ui extends Jr{constructor(e){super(),this.isShaderMaterial=!0,this.type="ShaderMaterial",this.defines={},this.uniforms={},this.uniformsGroups=[],this.vertexShader=A1,this.fragmentShader=R1,this.linewidth=1,this.wireframe=!1,this.wireframeLinewidth=1,this.fog=!1,this.lights=!1,this.clipping=!1,this.forceSinglePass=!0,this.extensions={clipCullDistance:!1,multiDraw:!1},this.defaultAttributeValues={color:[1,1,1],uv:[0,0],uv1:[0,0]},this.index0AttributeName=void 0,this.uniformsNeedUpdate=!1,this.glslVersion=null,e!==void 0&&this.setValues(e)}copy(e){return super.copy(e),this.fragmentShader=e.fragmentShader,this.vertexShader=e.vertexShader,this.uniforms=da(e.uniforms),this.uniformsGroups=E1(e.uniformsGroups),this.defines=Object.assign({},e.defines),this.linewidth=e.linewidth,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.fog=e.fog,this.lights=e.lights,this.clipping=e.clipping,this.extensions=Object.assign({},e.extensions),this.glslVersion=e.glslVersion,this.defaultAttributeValues=Object.assign({},e.defaultAttributeValues),this.index0AttributeName=e.index0AttributeName,this.uniformsNeedUpdate=e.uniformsNeedUpdate,this}toJSON(e){const t=super.toJSON(e);t.glslVersion=this.glslVersion,t.uniforms={};for(const r in this.uniforms){const a=this.uniforms[r].value;a&&a.isTexture?t.uniforms[r]={type:"t",value:a.toJSON(e).uuid}:a&&a.isColor?t.uniforms[r]={type:"c",value:a.getHex()}:a&&a.isVector2?t.uniforms[r]={type:"v2",value:a.toArray()}:a&&a.isVector3?t.uniforms[r]={type:"v3",value:a.toArray()}:a&&a.isVector4?t.uniforms[r]={type:"v4",value:a.toArray()}:a&&a.isMatrix3?t.uniforms[r]={type:"m3",value:a.toArray()}:a&&a.isMatrix4?t.uniforms[r]={type:"m4",value:a.toArray()}:t.uniforms[r]={value:a}}Object.keys(this.defines).length>0&&(t.defines=this.defines),t.vertexShader=this.vertexShader,t.fragmentShader=this.fragmentShader,t.lights=this.lights,t.clipping=this.clipping;const i={};for(const r in this.extensions)this.extensions[r]===!0&&(i[r]=!0);return Object.keys(i).length>0&&(t.extensions=i),t}fromJSON(e,t){if(super.fromJSON(e,t),e.uniforms!==void 0)for(const i in e.uniforms){const r=e.uniforms[i];switch(this.uniforms[i]={},r.type){case"t":this.uniforms[i].value=t[r.value]||null;break;case"c":this.uniforms[i].value=new bt().setHex(r.value);break;case"v2":this.uniforms[i].value=new Ge().fromArray(r.value);break;case"v3":this.uniforms[i].value=new K().fromArray(r.value);break;case"v4":this.uniforms[i].value=new Zt().fromArray(r.value);break;case"m3":this.uniforms[i].value=new mt().fromArray(r.value);break;case"m4":this.uniforms[i].value=new Ft().fromArray(r.value);break;default:this.uniforms[i].value=r.value}}if(e.defines!==void 0&&(this.defines=e.defines),e.vertexShader!==void 0&&(this.vertexShader=e.vertexShader),e.fragmentShader!==void 0&&(this.fragmentShader=e.fragmentShader),e.glslVersion!==void 0&&(this.glslVersion=e.glslVersion),e.extensions!==void 0)for(const i in e.extensions)this.extensions[i]=e.extensions[i];return e.lights!==void 0&&(this.lights=e.lights),e.clipping!==void 0&&(this.clipping=e.clipping),this}}class C1 extends Ui{constructor(e){super(e),this.isRawShaderMaterial=!0,this.type="RawShaderMaterial"}}class xo extends Jr{constructor(e){super(),this.isMeshStandardMaterial=!0,this.type="MeshStandardMaterial",this.defines={STANDARD:""},this.color=new bt(16777215),this.roughness=1,this.metalness=0,this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new bt(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=Ol,this.normalScale=new Ge(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.roughnessMap=null,this.metalnessMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new br,this.envMapIntensity=1,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.defines={STANDARD:""},this.color.copy(e.color),this.roughness=e.roughness,this.metalness=e.metalness,this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.roughnessMap=e.roughnessMap,this.metalnessMap=e.metalnessMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.envMapIntensity=e.envMapIntensity,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.flatShading=e.flatShading,this.fog=e.fog,this}}class P1 extends Jr{constructor(e){super(),this.isMeshLambertMaterial=!0,this.type="MeshLambertMaterial",this.color=new bt(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new bt(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=Ol,this.normalScale=new Ge(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new br,this.combine=Uf,this.reflectivity=1,this.envMapIntensity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.envMapIntensity=e.envMapIntensity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.flatShading=e.flatShading,this.fog=e.fog,this}}class L1 extends Jr{constructor(e){super(),this.isMeshDepthMaterial=!0,this.type="MeshDepthMaterial",this.depthPacking=oM,this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.wireframe=!1,this.wireframeLinewidth=1,this.setValues(e)}copy(e){return super.copy(e),this.depthPacking=e.depthPacking,this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this}}class I1 extends Jr{constructor(e){super(),this.isMeshDistanceMaterial=!0,this.type="MeshDistanceMaterial",this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.setValues(e)}copy(e){return super.copy(e),this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this}}class Kf extends ln{static registerNode(e){this.prototype._lightNode=e}constructor(e,t=1){super(),this.isLight=!0,this.type="Light",this.color=new bt(e),this.intensity=t}copy(e,t){return super.copy(e,t),this.color.copy(e.color),this.intensity=e.intensity,this}toJSON(e){const t=super.toJSON(e);return t.object.color=this.color.getHex(),t.object.intensity=this.intensity,t}}const Wc=new Ft,_d=new K,xd=new K;class $f{constructor(e){this.camera=e,this.intensity=1,this.bias=0,this.biasNode=null,this.filterNode=null,this.shadowNode=null,this.normalBias=0,this.radius=1,this.blurSamples=8,this.mapSize=new Ge(512,512),this.mapType=ei,this.map=null,this.mapPass=null,this.matrix=new Ft,this.autoUpdate=!0,this.needsUpdate=!1,this._frustum=new po,this._frameExtents=new Ge(1,1),this._viewportCount=1,this._viewports=[new Zt(0,0,1,1)]}getViewportCount(){return this._viewportCount}getCamera(){return this.camera}getFrustum(){return this._frustum}updateMatrices(e){const t=this.camera;_d.setFromMatrixPosition(e.matrixWorld),t.position.copy(_d),xd.setFromMatrixPosition(e.target.matrixWorld),t.lookAt(xd),t.updateMatrixWorld(),this._updateMatrix(t,this.matrix,this._frustum)}_updateMatrix(e,t,i,r){Wc.multiplyMatrices(e.projectionMatrix,e.matrixWorldInverse),i.setFromProjectionMatrix(Wc,e.coordinateSystem,e.reversedDepth);const s=this._frameExtents,a=r?r.z/s.x:1,o=r?r.w/s.y:1,l=r?r.x/s.x:0,c=r?r.y/s.y:0;e.coordinateSystem===ho||e.reversedDepth?t.set(.5*a,0,0,.5*a+l,0,.5*o,0,.5*o+c,0,0,1,0,0,0,0,1):t.set(.5*a,0,0,.5*a+l,0,.5*o,0,.5*o+c,0,0,.5,.5,0,0,0,1),t.multiply(Wc)}getViewport(e){return this._viewports[e]}getFrameExtents(){return this._frameExtents}dispose(){this.map&&this.map.dispose(),this.mapPass&&this.mapPass.dispose()}copy(e){return this.camera=e.camera.clone(),this.intensity=e.intensity,this.bias=e.bias,this.radius=e.radius,this.autoUpdate=e.autoUpdate,this.needsUpdate=e.needsUpdate,this.normalBias=e.normalBias,this.blurSamples=e.blurSamples,this.mapSize.copy(e.mapSize),this.mapType=e.mapType,this.biasNode=e.biasNode,this.filterNode=e.filterNode,this}clone(){return new this.constructor().copy(this)}toJSON(){const e={};return e.intensity=this.intensity,e.bias=this.bias,e.normalBias=this.normalBias,e.radius=this.radius,e.autoUpdate=this.autoUpdate,e.blurSamples=this.blurSamples,e.mapSize=this.mapSize.toArray(),e.mapType=this.mapType,e.camera=this.camera.toJSON(!1).object,delete e.camera.matrix,e}}const ll=new K,cl=new ba,ki=new K;class jm extends ln{constructor(){super(),this.isCamera=!0,this.type="Camera",this.matrixWorldInverse=new Ft,this.projectionMatrix=new Ft,this.projectionMatrixInverse=new Ft,this.coordinateSystem=Di,this._reversedDepth=!1}get reversedDepth(){return this._reversedDepth}copy(e,t){return super.copy(e,t),this.matrixWorldInverse.copy(e.matrixWorldInverse),this.projectionMatrix.copy(e.projectionMatrix),this.projectionMatrixInverse.copy(e.projectionMatrixInverse),this.coordinateSystem=e.coordinateSystem,this}getWorldDirection(e){return super.getWorldDirection(e).negate()}updateMatrixWorld(e){super.updateMatrixWorld(e),this.matrixWorld.decompose(ll,cl,ki),ki.x===1&&ki.y===1&&ki.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(ll,cl,ki.set(1,1,1)).invert()}updateWorldMatrix(e,t,i=!1){const r=super.updateWorldMatrix(e,t,i);return this.matrixWorld.decompose(ll,cl,ki),ki.x===1&&ki.y===1&&ki.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(ll,cl,ki.set(1,1,1)).invert(),r}clone(){return new this.constructor().copy(this)}}const Ir=new K,Md=new Ge,Sd=new Ge;class Qn extends jm{constructor(e=50,t=1,i=.1,r=2e3){super(),this.isPerspectiveCamera=!0,this.type="PerspectiveCamera",this.fov=e,this.zoom=1,this.near=i,this.far=r,this.focus=10,this.aspect=t,this.view=null,this.filmGauge=35,this.filmOffset=0,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.fov=e.fov,this.zoom=e.zoom,this.near=e.near,this.far=e.far,this.focus=e.focus,this.aspect=e.aspect,this.view=e.view===null?null:Object.assign({},e.view),this.filmGauge=e.filmGauge,this.filmOffset=e.filmOffset,this}setFocalLength(e){const t=.5*this.getFilmHeight()/e;this.fov=Hl*2*Math.atan(t),this.updateProjectionMatrix()}getFocalLength(){const e=Math.tan(vc*.5*this.fov);return .5*this.getFilmHeight()/e}getEffectiveFOV(){return Hl*2*Math.atan(Math.tan(vc*.5*this.fov)/this.zoom)}getFilmWidth(){return this.filmGauge*Math.min(this.aspect,1)}getFilmHeight(){return this.filmGauge/Math.max(this.aspect,1)}getViewBounds(e,t,i){Ir.set(-1,-1,.5).applyMatrix4(this.projectionMatrixInverse),t.set(Ir.x,Ir.y).multiplyScalar(-e/Ir.z),Ir.set(1,1,.5).applyMatrix4(this.projectionMatrixInverse),i.set(Ir.x,Ir.y).multiplyScalar(-e/Ir.z)}getViewSize(e,t){return this.getViewBounds(e,Md,Sd),t.subVectors(Sd,Md)}setViewOffset(e,t,i,r,s,a){this.aspect=e/t,this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=i,this.view.offsetY=r,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){const e=this.near;let t=e*Math.tan(vc*.5*this.fov)/this.zoom,i=2*t,r=this.aspect*i,s=-.5*r;const a=this.view;if(this.view!==null&&this.view.enabled){const l=a.fullWidth,c=a.fullHeight;s+=a.offsetX*r/l,t-=a.offsetY*i/c,r*=a.width/l,i*=a.height/c}const o=this.filmOffset;o!==0&&(s+=e*o/this.getFilmWidth()),this.projectionMatrix.makePerspective(s,s+r,t,t-i,e,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){const t=super.toJSON(e);return t.object.fov=this.fov,t.object.zoom=this.zoom,t.object.near=this.near,t.object.far=this.far,t.object.focus=this.focus,t.object.aspect=this.aspect,this.view!==null&&(t.object.view=Object.assign({},this.view)),t.object.filmGauge=this.filmGauge,t.object.filmOffset=this.filmOffset,t}}class N1 extends $f{constructor(){super(new Qn(50,1,.5,500)),this.isSpotLightShadow=!0,this.focus=1,this.aspect=1}updateMatrices(e){const t=this.camera,i=Hl*2*e.angle*this.focus,r=this.mapSize.width/this.mapSize.height*this.aspect,s=e.distance||t.far;(i!==t.fov||r!==t.aspect||s!==t.far)&&(t.fov=i,t.aspect=r,t.far=s,t.updateProjectionMatrix()),super.updateMatrices(e)}copy(e){return super.copy(e),this.focus=e.focus,this.aspect=e.aspect,this}toJSON(){const e=super.toJSON();return e.focus=this.focus,e.aspect=this.aspect,e}}class D1 extends Kf{constructor(e,t,i=0,r=Math.PI/3,s=0,a=2){super(e,t),this.isSpotLight=!0,this.type="SpotLight",this.position.copy(ln.DEFAULT_UP),this.updateMatrix(),this.target=new ln,this.distance=i,this.angle=r,this.penumbra=s,this.decay=a,this.map=null,this.shadow=new N1}get power(){return this.intensity*Math.PI}set power(e){this.intensity=e/Math.PI}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.distance=e.distance,this.angle=e.angle,this.penumbra=e.penumbra,this.decay=e.decay,this.target=e.target.clone(),this.map=e.map,this.shadow=e.shadow.clone(),this}toJSON(e){const t=super.toJSON(e);return t.object.distance=this.distance,t.object.angle=this.angle,t.object.decay=this.decay,t.object.penumbra=this.penumbra,t.object.target=this.target.uuid,this.map&&this.map.isTexture&&(t.object.map=this.map.toJSON(e).uuid),t.object.shadow=this.shadow.toJSON(),t}}class U1 extends $f{constructor(){super(new Qn(90,1,.5,500)),this.isPointLightShadow=!0}}class ev extends Kf{constructor(e,t,i=0,r=2){super(e,t),this.isPointLight=!0,this.type="PointLight",this.distance=i,this.decay=r,this.shadow=new U1}get power(){return this.intensity*4*Math.PI}set power(e){this.intensity=e/(4*Math.PI)}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.distance=e.distance,this.decay=e.decay,this.shadow=e.shadow.clone(),this}toJSON(e){const t=super.toJSON(e);return t.object.distance=this.distance,t.object.decay=this.decay,t.object.shadow=this.shadow.toJSON(),t}}class tv extends jm{constructor(e=-1,t=1,i=1,r=-1,s=.1,a=2e3){super(),this.isOrthographicCamera=!0,this.type="OrthographicCamera",this.zoom=1,this.view=null,this.left=e,this.right=t,this.top=i,this.bottom=r,this.near=s,this.far=a,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.left=e.left,this.right=e.right,this.top=e.top,this.bottom=e.bottom,this.near=e.near,this.far=e.far,this.zoom=e.zoom,this.view=e.view===null?null:Object.assign({},e.view),this}setViewOffset(e,t,i,r,s,a){this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=i,this.view.offsetY=r,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){const e=(this.right-this.left)/(2*this.zoom),t=(this.top-this.bottom)/(2*this.zoom),i=(this.right+this.left)/2,r=(this.top+this.bottom)/2;let s=i-e,a=i+e,o=r+t,l=r-t;if(this.view!==null&&this.view.enabled){const c=(this.right-this.left)/this.view.fullWidth/this.zoom,u=(this.top-this.bottom)/this.view.fullHeight/this.zoom;s+=c*this.view.offsetX,a=s+c*this.view.width,o-=u*this.view.offsetY,l=o-u*this.view.height}this.projectionMatrix.makeOrthographic(s,a,o,l,this.near,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){const t=super.toJSON(e);return t.object.zoom=this.zoom,t.object.left=this.left,t.object.right=this.right,t.object.top=this.top,t.object.bottom=this.bottom,t.object.near=this.near,t.object.far=this.far,this.view!==null&&(t.object.view=Object.assign({},this.view)),t}}class F1 extends $f{constructor(){super(new tv(-5,5,5,-5,.5,500)),this.isDirectionalLightShadow=!0}}class pa extends Kf{constructor(e,t){super(e,t),this.isDirectionalLight=!0,this.type="DirectionalLight",this.position.copy(ln.DEFAULT_UP),this.updateMatrix(),this.target=new ln,this.shadow=new F1}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.target=e.target.clone(),this.shadow=e.shadow.clone(),this}toJSON(e){const t=super.toJSON(e);return t.object.shadow=this.shadow.toJSON(),t.object.target=this.target.uuid,t}}const Vs=-90,Ws=1;class Qf extends ln{constructor(e,t,i){super(),this.type="CubeCamera",this.renderTarget=i,this.coordinateSystem=null,this.activeMipmapLevel=0;const r=new Qn(Vs,Ws,e,t);r.layers=this.layers,this.add(r);const s=new Qn(Vs,Ws,e,t);s.layers=this.layers,this.add(s);const a=new Qn(Vs,Ws,e,t);a.layers=this.layers,this.add(a);const o=new Qn(Vs,Ws,e,t);o.layers=this.layers,this.add(o);const l=new Qn(Vs,Ws,e,t);l.layers=this.layers,this.add(l);const c=new Qn(Vs,Ws,e,t);c.layers=this.layers,this.add(c)}updateCoordinateSystem(){const e=this.coordinateSystem,t=this.children.concat(),[i,r,s,a,o,l]=t;for(const c of t)this.remove(c);if(e===Di)i.up.set(0,1,0),i.lookAt(1,0,0),r.up.set(0,1,0),r.lookAt(-1,0,0),s.up.set(0,0,-1),s.lookAt(0,1,0),a.up.set(0,0,1),a.lookAt(0,-1,0),o.up.set(0,1,0),o.lookAt(0,0,1),l.up.set(0,1,0),l.lookAt(0,0,-1);else if(e===ho)i.up.set(0,-1,0),i.lookAt(-1,0,0),r.up.set(0,-1,0),r.lookAt(1,0,0),s.up.set(0,0,1),s.lookAt(0,1,0),a.up.set(0,0,-1),a.lookAt(0,-1,0),o.up.set(0,-1,0),o.lookAt(0,0,1),l.up.set(0,-1,0),l.lookAt(0,0,-1);else throw new Error("THREE.CubeCamera.updateCoordinateSystem(): Invalid coordinate system: "+e);for(const c of t)this.add(c),c.updateMatrixWorld()}update(e,t){this.parent===null&&this.updateMatrixWorld();const{renderTarget:i,activeMipmapLevel:r}=this;this.coordinateSystem!==e.coordinateSystem&&(this.coordinateSystem=e.coordinateSystem,this.updateCoordinateSystem());const[s,a,o,l,c,u]=this.children,f=e.getRenderTarget(),h=e.getActiveCubeFace(),d=e.getActiveMipmapLevel(),g=e.xr.enabled;e.xr.enabled=!1;const x=i.texture.mipmapsAutoUpdate;i.texture.mipmapsAutoUpdate=!1;let m=!1;e.isWebGLRenderer===!0?m=e.state.buffers.depth.getReversed():m=e.reversedDepthBuffer,e.setRenderTarget(i,0,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,s),e.setRenderTarget(i,1,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,a),e.setRenderTarget(i,2,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,o),e.setRenderTarget(i,3,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,l),e.setRenderTarget(i,4,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,c),i.texture.mipmapsAutoUpdate=x,e.setRenderTarget(i,5,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,u),e.setRenderTarget(f,h,d),e.xr.enabled=g,i.texture.needsPMREMUpdate=!0}}class O1 extends Qn{constructor(e=[]){super(),this.isArrayCamera=!0,this.isMultiViewCamera=!1,this.cameras=e,this.perCameraFrustumCulled=!1}}function yd(n,e,t,i){const r=z1(i);switch(t){case Mm:return n*e;case kf:return n*e/r.components*r.byteLength;case Gf:return n*e/r.components*r.byteLength;case ys:return n*e*2/r.components*r.byteLength;case Hf:return n*e*2/r.components*r.byteLength;case Sm:return n*e*3/r.components*r.byteLength;case Xi:return n*e*4/r.components*r.byteLength;case Vf:return n*e*4/r.components*r.byteLength;case xl:case Ml:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*8;case Sl:case yl:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*16;case bu:case Eu:return Math.max(n,16)*Math.max(e,8)/4;case yu:case wu:return Math.max(n,8)*Math.max(e,8)/2;case Tu:case Au:case Cu:case Pu:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*8;case Ru:case Ul:case Lu:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*16;case Iu:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*16;case Nu:return Math.floor((n+4)/5)*Math.floor((e+3)/4)*16;case Du:return Math.floor((n+4)/5)*Math.floor((e+4)/5)*16;case Uu:return Math.floor((n+5)/6)*Math.floor((e+4)/5)*16;case Fu:return Math.floor((n+5)/6)*Math.floor((e+5)/6)*16;case Ou:return Math.floor((n+7)/8)*Math.floor((e+4)/5)*16;case zu:return Math.floor((n+7)/8)*Math.floor((e+5)/6)*16;case Bu:return Math.floor((n+7)/8)*Math.floor((e+7)/8)*16;case ku:return Math.floor((n+9)/10)*Math.floor((e+4)/5)*16;case Gu:return Math.floor((n+9)/10)*Math.floor((e+5)/6)*16;case Hu:return Math.floor((n+9)/10)*Math.floor((e+7)/8)*16;case Vu:return Math.floor((n+9)/10)*Math.floor((e+9)/10)*16;case Wu:return Math.floor((n+11)/12)*Math.floor((e+9)/10)*16;case Xu:return Math.floor((n+11)/12)*Math.floor((e+11)/12)*16;case qu:case Yu:case Zu:return Math.ceil(n/4)*Math.ceil(e/4)*16;case Ju:case Ku:return Math.ceil(n/4)*Math.ceil(e/4)*8;case Fl:case $u:return Math.ceil(n/4)*Math.ceil(e/4)*16}throw new Error(`Unable to determine texture byte length for ${t} format.`)}function z1(n){switch(n){case ei:case vm:return{byteLength:1,components:1};case fo:case gm:case er:return{byteLength:2,components:1};case zf:case Bf:return{byteLength:2,components:4};case ji:case Of:case mi:return{byteLength:4,components:1};case _m:case xm:return{byteLength:4,components:3}}throw new Error(`THREE.TextureUtils: Unknown texture type ${n}.`)}typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("register",{detail:{revision:Nf}}));typeof window<"u"&&(window.__THREE__?pt("WARNING: Multiple instances of Three.js being imported."):window.__THREE__=Nf);/**
 * @license
 * Copyright 2010-2026 Three.js Authors
 * SPDX-License-Identifier: MIT
 */function nv(){let n=null,e=!1,t=null,i=null;function r(s,a){i=n.requestAnimationFrame(r),t(s,a)}return{start:function(){e!==!0&&t!==null&&n!==null&&(i=n.requestAnimationFrame(r),e=!0)},stop:function(){n!==null&&n.cancelAnimationFrame(i),e=!1},setAnimationLoop:function(s){t=s},setContext:function(s){n=s}}}function B1(n){const e=new WeakMap;function t(l,c){const u=l.array,f=l.usage,h=u.byteLength,d=n.createBuffer();n.bindBuffer(c,d),n.bufferData(c,u,f),l.onUploadCallback();let g;if(u instanceof Float32Array)g=n.FLOAT;else if(typeof Float16Array<"u"&&u instanceof Float16Array)g=n.HALF_FLOAT;else if(u instanceof Uint16Array)g=n.UNSIGNED_SHORT;else if(u instanceof Int16Array)g=n.SHORT;else if(u instanceof Uint32Array)g=n.UNSIGNED_INT;else if(u instanceof Int32Array)g=n.INT;else if(u instanceof Int8Array)g=n.BYTE;else if(u instanceof Uint8Array)g=n.UNSIGNED_BYTE;else if(u instanceof Uint8ClampedArray)g=n.UNSIGNED_BYTE;else throw new Error("THREE.WebGLAttributes: Unsupported buffer data format: "+u);return{buffer:d,type:g,bytesPerElement:u.BYTES_PER_ELEMENT,version:l.version,size:h}}function i(l,c,u){const f=c.array,h=c.updateRanges;if(n.bindBuffer(u,l),h.length===0)n.bufferSubData(u,0,f);else{h.sort(r);let d=0;for(let g=1;g<h.length;g++){const x=h[d],m=h[g];m.start<=x.start+x.count+1?x.count=Math.max(x.count,m.start+m.count-x.start):(++d,h[d]=m)}h.length=d+1;for(let g=0,x=h.length;g<x;g++){const m=h[g];n.bufferSubData(u,m.start*f.BYTES_PER_ELEMENT,f,m.start,m.count)}c.clearUpdateRanges()}c.onUploadCallback()}function r(l,c){return l.start-c.start}function s(l){return l.isInterleavedBufferAttribute&&(l=l.data),e.get(l)}function a(l){l.isInterleavedBufferAttribute&&(l=l.data);const c=e.get(l);c&&(n.deleteBuffer(c.buffer),e.delete(l))}function o(l,c){if(l.isInterleavedBufferAttribute&&(l=l.data),l.isGLBufferAttribute){const f=e.get(l);(!f||f.version<l.version)&&e.set(l,{buffer:l.buffer,type:l.type,bytesPerElement:l.elementSize,version:l.version});return}const u=e.get(l);if(u===void 0)e.set(l,t(l,c));else if(u.version<l.version){if(u.size!==l.array.byteLength)throw new Error("THREE.WebGLAttributes: The size of the buffer attribute's array buffer does not match the original size. Resizing buffer attributes is not supported.");i(u.buffer,l,c),u.version=l.version}}return{get:s,remove:a,update:o}}var k1=`#ifdef USE_ALPHAHASH
	if ( diffuseColor.a < getAlphaHashThreshold( vPosition ) ) discard;
#endif`,G1=`#ifdef USE_ALPHAHASH
	const float ALPHA_HASH_SCALE = 0.05;
	float hash2D( vec2 value ) {
		return fract( 1.0e4 * sin( 17.0 * value.x + 0.1 * value.y ) * ( 0.1 + abs( sin( 13.0 * value.y + value.x ) ) ) );
	}
	float hash3D( vec3 value ) {
		return hash2D( vec2( hash2D( value.xy ), value.z ) );
	}
	float getAlphaHashThreshold( vec3 position ) {
		float maxDeriv = max(
			length( dFdx( position.xyz ) ),
			length( dFdy( position.xyz ) )
		);
		float pixScale = 1.0 / ( ALPHA_HASH_SCALE * maxDeriv );
		vec2 pixScales = vec2(
			exp2( floor( log2( pixScale ) ) ),
			exp2( ceil( log2( pixScale ) ) )
		);
		vec2 alpha = vec2(
			hash3D( floor( pixScales.x * position.xyz ) ),
			hash3D( floor( pixScales.y * position.xyz ) )
		);
		float lerpFactor = fract( log2( pixScale ) );
		float x = ( 1.0 - lerpFactor ) * alpha.x + lerpFactor * alpha.y;
		float a = min( lerpFactor, 1.0 - lerpFactor );
		vec3 cases = vec3(
			x * x / ( 2.0 * a * ( 1.0 - a ) ),
			( x - 0.5 * a ) / ( 1.0 - a ),
			1.0 - ( ( 1.0 - x ) * ( 1.0 - x ) / ( 2.0 * a * ( 1.0 - a ) ) )
		);
		float threshold = ( x < ( 1.0 - a ) )
			? ( ( x < a ) ? cases.x : cases.y )
			: cases.z;
		return clamp( threshold , 1.0e-6, 1.0 );
	}
#endif`,H1=`#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, vAlphaMapUv ).g;
#endif`,V1=`#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,W1=`#ifdef USE_ALPHATEST
	#ifdef ALPHA_TO_COVERAGE
	diffuseColor.a = smoothstep( alphaTest, alphaTest + fwidth( diffuseColor.a ), diffuseColor.a );
	if ( diffuseColor.a == 0.0 ) discard;
	#else
	if ( diffuseColor.a < alphaTest ) discard;
	#endif
#endif`,X1=`#ifdef USE_ALPHATEST
	uniform float alphaTest;
#endif`,q1=`#ifdef USE_AOMAP
	float ambientOcclusion = ( texture2D( aoMap, vAoMapUv ).r - 1.0 ) * aoMapIntensity + 1.0;
	#if defined( STANDARD )
		reflectedLight.indirectDiffuse *= computeMultiBounceOcclusion( ambientOcclusion, material.diffuseContribution );
	#else
		reflectedLight.indirectDiffuse *= ambientOcclusion;
	#endif
	#if defined( USE_CLEARCOAT ) 
		clearcoatSpecularIndirect *= computeSpecularOcclusion( saturate( dot( geometryClearcoatNormal, geometryViewDir ) ), ambientOcclusion, material.clearcoatRoughness );
	#endif
	#if defined( USE_SHEEN ) 
		sheenSpecularIndirect *= ambientOcclusion;
	#endif
	#if defined( STANDARD )
		float dotNV = saturate( dot( geometryNormal, geometryViewDir ) );
		float specularOcclusion = computeSpecularOcclusion( dotNV, ambientOcclusion, material.roughness );
		reflectedLight.indirectSpecular *= computeMultiBounceOcclusion( specularOcclusion, material.specularColorBlended );
	#endif
#endif`,Y1=`#ifdef USE_AOMAP
	uniform sampler2D aoMap;
	uniform float aoMapIntensity;
#endif`,Z1=`#ifdef USE_BATCHING
	#if ! defined( GL_ANGLE_multi_draw )
	#define gl_DrawID _gl_DrawID
	uniform int _gl_DrawID;
	#endif
	uniform highp sampler2D batchingTexture;
	uniform highp usampler2D batchingIdTexture;
	mat4 getBatchingMatrix( const in float i ) {
		int size = textureSize( batchingTexture, 0 ).x;
		int j = int( i ) * 4;
		int x = j % size;
		int y = j / size;
		vec4 v1 = texelFetch( batchingTexture, ivec2( x, y ), 0 );
		vec4 v2 = texelFetch( batchingTexture, ivec2( x + 1, y ), 0 );
		vec4 v3 = texelFetch( batchingTexture, ivec2( x + 2, y ), 0 );
		vec4 v4 = texelFetch( batchingTexture, ivec2( x + 3, y ), 0 );
		return mat4( v1, v2, v3, v4 );
	}
	float getIndirectIndex( const in int i ) {
		int size = textureSize( batchingIdTexture, 0 ).x;
		int x = i % size;
		int y = i / size;
		return float( texelFetch( batchingIdTexture, ivec2( x, y ), 0 ).r );
	}
#endif
#ifdef USE_BATCHING_COLOR
	uniform sampler2D batchingColorTexture;
	vec4 getBatchingColor( const in float i ) {
		int size = textureSize( batchingColorTexture, 0 ).x;
		int j = int( i );
		int x = j % size;
		int y = j / size;
		return texelFetch( batchingColorTexture, ivec2( x, y ), 0 );
	}
#endif`,J1=`#ifdef USE_BATCHING
	mat4 batchingMatrix = getBatchingMatrix( getIndirectIndex( gl_DrawID ) );
#endif`,K1=`vec3 transformed = vec3( position );
#ifdef USE_ALPHAHASH
	vPosition = vec3( position );
#endif`,$1=`vec3 objectNormal = vec3( normal );
#ifdef USE_TANGENT
	vec3 objectTangent = vec3( tangent.xyz );
#endif`,Q1=`float G_BlinnPhong_Implicit( ) {
	return 0.25;
}
float D_BlinnPhong( const in float shininess, const in float dotNH ) {
	return RECIPROCAL_PI * ( shininess * 0.5 + 1.0 ) * pow( dotNH, shininess );
}
vec3 BRDF_BlinnPhong( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in vec3 specularColor, const in float shininess ) {
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNH = saturate( dot( normal, halfDir ) );
	float dotVH = saturate( dot( viewDir, halfDir ) );
	vec3 F = F_Schlick( specularColor, 1.0, dotVH );
	float G = G_BlinnPhong_Implicit( );
	float D = D_BlinnPhong( shininess, dotNH );
	return F * ( G * D );
} // validated`,j1=`#ifdef USE_IRIDESCENCE
	const mat3 XYZ_TO_REC709 = mat3(
		 3.2404542, -0.9692660,  0.0556434,
		-1.5371385,  1.8760108, -0.2040259,
		-0.4985314,  0.0415560,  1.0572252
	);
	vec3 Fresnel0ToIor( vec3 fresnel0 ) {
		vec3 sqrtF0 = sqrt( fresnel0 );
		return ( vec3( 1.0 ) + sqrtF0 ) / ( vec3( 1.0 ) - sqrtF0 );
	}
	vec3 IorToFresnel0( vec3 transmittedIor, float incidentIor ) {
		return pow2( ( transmittedIor - vec3( incidentIor ) ) / ( transmittedIor + vec3( incidentIor ) ) );
	}
	float IorToFresnel0( float transmittedIor, float incidentIor ) {
		return pow2( ( transmittedIor - incidentIor ) / ( transmittedIor + incidentIor ));
	}
	vec3 evalSensitivity( float OPD, vec3 shift ) {
		float phase = 2.0 * PI * OPD * 1.0e-9;
		vec3 val = vec3( 5.4856e-13, 4.4201e-13, 5.2481e-13 );
		vec3 pos = vec3( 1.6810e+06, 1.7953e+06, 2.2084e+06 );
		vec3 var = vec3( 4.3278e+09, 9.3046e+09, 6.6121e+09 );
		vec3 xyz = val * sqrt( 2.0 * PI * var ) * cos( pos * phase + shift ) * exp( - pow2( phase ) * var );
		xyz.x += 9.7470e-14 * sqrt( 2.0 * PI * 4.5282e+09 ) * cos( 2.2399e+06 * phase + shift[ 0 ] ) * exp( - 4.5282e+09 * pow2( phase ) );
		xyz /= 1.0685e-7;
		vec3 rgb = XYZ_TO_REC709 * xyz;
		return rgb;
	}
	vec3 evalIridescence( float outsideIOR, float eta2, float cosTheta1, float thinFilmThickness, vec3 baseF0 ) {
		vec3 I;
		float iridescenceIOR = mix( outsideIOR, eta2, smoothstep( 0.0, 0.03, thinFilmThickness ) );
		float sinTheta2Sq = pow2( outsideIOR / iridescenceIOR ) * ( 1.0 - pow2( cosTheta1 ) );
		float cosTheta2Sq = 1.0 - sinTheta2Sq;
		if ( cosTheta2Sq < 0.0 ) {
			return vec3( 1.0 );
		}
		float cosTheta2 = sqrt( cosTheta2Sq );
		float R0 = IorToFresnel0( iridescenceIOR, outsideIOR );
		float R12 = F_Schlick( R0, 1.0, cosTheta1 );
		float T121 = 1.0 - R12;
		float phi12 = 0.0;
		if ( iridescenceIOR < outsideIOR ) phi12 = PI;
		float phi21 = PI - phi12;
		vec3 baseIOR = Fresnel0ToIor( clamp( baseF0, 0.0, 0.9999 ) );		vec3 R1 = IorToFresnel0( baseIOR, iridescenceIOR );
		vec3 R23 = F_Schlick( R1, 1.0, cosTheta2 );
		vec3 phi23 = vec3( 0.0 );
		if ( baseIOR[ 0 ] < iridescenceIOR ) phi23[ 0 ] = PI;
		if ( baseIOR[ 1 ] < iridescenceIOR ) phi23[ 1 ] = PI;
		if ( baseIOR[ 2 ] < iridescenceIOR ) phi23[ 2 ] = PI;
		float OPD = 2.0 * iridescenceIOR * thinFilmThickness * cosTheta2;
		vec3 phi = vec3( phi21 ) + phi23;
		vec3 R123 = clamp( R12 * R23, 1e-5, 0.9999 );
		vec3 r123 = sqrt( R123 );
		vec3 Rs = pow2( T121 ) * R23 / ( vec3( 1.0 ) - R123 );
		vec3 C0 = R12 + Rs;
		I = C0;
		vec3 Cm = Rs - T121;
		for ( int m = 1; m <= 2; ++ m ) {
			Cm *= r123;
			vec3 Sm = 2.0 * evalSensitivity( float( m ) * OPD, float( m ) * phi );
			I += Cm * Sm;
		}
		return max( I, vec3( 0.0 ) );
	}
#endif`,eS=`#ifdef USE_BUMPMAP
	uniform sampler2D bumpMap;
	uniform float bumpScale;
	vec2 dHdxy_fwd() {
		vec2 dSTdx = dFdx( vBumpMapUv );
		vec2 dSTdy = dFdy( vBumpMapUv );
		float Hll = bumpScale * texture2D( bumpMap, vBumpMapUv ).x;
		float dBx = bumpScale * texture2D( bumpMap, vBumpMapUv + dSTdx ).x - Hll;
		float dBy = bumpScale * texture2D( bumpMap, vBumpMapUv + dSTdy ).x - Hll;
		return vec2( dBx, dBy );
	}
	vec3 perturbNormalArb( vec3 surf_pos, vec3 surf_norm, vec2 dHdxy, float faceDirection ) {
		vec3 vSigmaX = normalize( dFdx( surf_pos.xyz ) );
		vec3 vSigmaY = normalize( dFdy( surf_pos.xyz ) );
		vec3 vN = surf_norm;
		vec3 R1 = cross( vSigmaY, vN );
		vec3 R2 = cross( vN, vSigmaX );
		float fDet = dot( vSigmaX, R1 ) * faceDirection;
		vec3 vGrad = sign( fDet ) * ( dHdxy.x * R1 + dHdxy.y * R2 );
		return normalize( abs( fDet ) * surf_norm - vGrad );
	}
#endif`,tS=`#if NUM_CLIPPING_PLANES > 0
	vec4 plane;
	#ifdef ALPHA_TO_COVERAGE
		float distanceToPlane, distanceGradient;
		float clipOpacity = 1.0;
		#pragma unroll_loop_start
		for ( int i = 0; i < UNION_CLIPPING_PLANES; i ++ ) {
			plane = clippingPlanes[ i ];
			distanceToPlane = - dot( vClipPosition, plane.xyz ) + plane.w;
			distanceGradient = fwidth( distanceToPlane ) / 2.0;
			clipOpacity *= smoothstep( - distanceGradient, distanceGradient, distanceToPlane );
			if ( clipOpacity == 0.0 ) discard;
		}
		#pragma unroll_loop_end
		#if UNION_CLIPPING_PLANES < NUM_CLIPPING_PLANES
			float unionClipOpacity = 1.0;
			#pragma unroll_loop_start
			for ( int i = UNION_CLIPPING_PLANES; i < NUM_CLIPPING_PLANES; i ++ ) {
				plane = clippingPlanes[ i ];
				distanceToPlane = - dot( vClipPosition, plane.xyz ) + plane.w;
				distanceGradient = fwidth( distanceToPlane ) / 2.0;
				unionClipOpacity *= 1.0 - smoothstep( - distanceGradient, distanceGradient, distanceToPlane );
			}
			#pragma unroll_loop_end
			clipOpacity *= 1.0 - unionClipOpacity;
		#endif
		diffuseColor.a *= clipOpacity;
		if ( diffuseColor.a == 0.0 ) discard;
	#else
		#pragma unroll_loop_start
		for ( int i = 0; i < UNION_CLIPPING_PLANES; i ++ ) {
			plane = clippingPlanes[ i ];
			if ( dot( vClipPosition, plane.xyz ) > plane.w ) discard;
		}
		#pragma unroll_loop_end
		#if UNION_CLIPPING_PLANES < NUM_CLIPPING_PLANES
			bool clipped = true;
			#pragma unroll_loop_start
			for ( int i = UNION_CLIPPING_PLANES; i < NUM_CLIPPING_PLANES; i ++ ) {
				plane = clippingPlanes[ i ];
				clipped = ( dot( vClipPosition, plane.xyz ) > plane.w ) && clipped;
			}
			#pragma unroll_loop_end
			if ( clipped ) discard;
		#endif
	#endif
#endif`,nS=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
	uniform vec4 clippingPlanes[ NUM_CLIPPING_PLANES ];
#endif`,iS=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
#endif`,rS=`#if NUM_CLIPPING_PLANES > 0
	vClipPosition = - mvPosition.xyz;
#endif`,sS=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	diffuseColor *= vColor;
#endif`,aS=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	varying vec4 vColor;
#endif`,oS=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	varying vec4 vColor;
#endif`,lS=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	vColor = vec4( 1.0 );
#endif
#ifdef USE_COLOR_ALPHA
	vColor *= color;
#elif defined( USE_COLOR )
	vColor.rgb *= color;
#endif
#ifdef USE_INSTANCING_COLOR
	vColor.rgb *= instanceColor.rgb;
#endif
#ifdef USE_BATCHING_COLOR
	vColor *= getBatchingColor( getIndirectIndex( gl_DrawID ) );
#endif`,cS=`#define PI 3.141592653589793
#define PI2 6.283185307179586
#define PI_HALF 1.5707963267948966
#define RECIPROCAL_PI 0.3183098861837907
#define RECIPROCAL_PI2 0.15915494309189535
#define EPSILON 1e-6
#ifndef saturate
#define saturate( a ) clamp( a, 0.0, 1.0 )
#endif
#define whiteComplement( a ) ( 1.0 - saturate( a ) )
float pow2( const in float x ) { return x*x; }
vec3 pow2( const in vec3 x ) { return x*x; }
float pow3( const in float x ) { return x*x*x; }
float pow4( const in float x ) { float x2 = x*x; return x2*x2; }
float max3( const in vec3 v ) { return max( max( v.x, v.y ), v.z ); }
float average( const in vec3 v ) { return dot( v, vec3( 0.3333333 ) ); }
highp float rand( const in vec2 uv ) {
	const highp float a = 12.9898, b = 78.233, c = 43758.5453;
	highp float dt = dot( uv.xy, vec2( a,b ) ), sn = mod( dt, PI );
	return fract( sin( sn ) * c );
}
#ifdef HIGH_PRECISION
	float precisionSafeLength( vec3 v ) { return length( v ); }
#else
	float precisionSafeLength( vec3 v ) {
		float maxComponent = max3( abs( v ) );
		return length( v / maxComponent ) * maxComponent;
	}
#endif
struct IncidentLight {
	vec3 color;
	vec3 direction;
	bool visible;
};
struct ReflectedLight {
	vec3 directDiffuse;
	vec3 directSpecular;
	vec3 indirectDiffuse;
	vec3 indirectSpecular;
};
#ifdef USE_ALPHAHASH
	varying vec3 vPosition;
#endif
vec3 transformDirection( in vec3 dir, in mat4 matrix ) {
	return normalize( ( matrix * vec4( dir, 0.0 ) ).xyz );
}
#define inverseTransformDirection transformDirectionByInverseViewMatrix
vec3 transformNormalByInverseViewMatrix( in vec3 normal, in mat4 viewMatrix ) {
	return normalize( ( vec4( normal, 0.0 ) * viewMatrix ).xyz );
}
vec3 transformDirectionByInverseViewMatrix( in vec3 dir, in mat4 viewMatrix ) {
	return normalize( ( vec4( dir, 0.0 ) * viewMatrix ).xyz );
}
bool isPerspectiveMatrix( mat4 m ) {
	return m[ 2 ][ 3 ] == - 1.0;
}
vec2 equirectUv( in vec3 dir ) {
	float u = atan( dir.z, dir.x ) * RECIPROCAL_PI2 + 0.5;
	float v = asin( clamp( dir.y, - 1.0, 1.0 ) ) * RECIPROCAL_PI + 0.5;
	return vec2( u, v );
}
vec3 BRDF_Lambert( const in vec3 diffuseColor ) {
	return RECIPROCAL_PI * diffuseColor;
}
vec3 F_Schlick( const in vec3 f0, const in float f90, const in float dotVH ) {
	float fresnel = exp2( ( - 5.55473 * dotVH - 6.98316 ) * dotVH );
	return f0 * ( 1.0 - fresnel ) + ( f90 * fresnel );
}
float F_Schlick( const in float f0, const in float f90, const in float dotVH ) {
	float fresnel = exp2( ( - 5.55473 * dotVH - 6.98316 ) * dotVH );
	return f0 * ( 1.0 - fresnel ) + ( f90 * fresnel );
} // validated`,uS=`vec3 transformedNormal = objectNormal;
#ifdef USE_TANGENT
	vec3 transformedTangent = objectTangent;
#endif
#ifdef USE_BATCHING
	mat3 bm = mat3( batchingMatrix );
	transformedNormal /= vec3( dot( bm[ 0 ], bm[ 0 ] ), dot( bm[ 1 ], bm[ 1 ] ), dot( bm[ 2 ], bm[ 2 ] ) );
	transformedNormal = bm * transformedNormal;
	#ifdef USE_TANGENT
		transformedTangent = bm * transformedTangent;
	#endif
#endif
#ifdef USE_INSTANCING
	mat3 im = mat3( instanceMatrix );
	transformedNormal /= vec3( dot( im[ 0 ], im[ 0 ] ), dot( im[ 1 ], im[ 1 ] ), dot( im[ 2 ], im[ 2 ] ) );
	transformedNormal = im * transformedNormal;
	#ifdef USE_TANGENT
		transformedTangent = im * transformedTangent;
	#endif
#endif
transformedNormal = normalMatrix * transformedNormal;
#ifdef FLIP_SIDED
	transformedNormal = - transformedNormal;
#endif
#ifdef USE_TANGENT
	transformedTangent = ( modelViewMatrix * vec4( transformedTangent, 0.0 ) ).xyz;
#endif`,fS=`#ifdef USE_DISPLACEMENTMAP
	uniform sampler2D displacementMap;
	uniform float displacementScale;
	uniform float displacementBias;
#endif`,hS=`#ifdef USE_DISPLACEMENTMAP
	transformed += normalize( objectNormal ) * ( texture2D( displacementMap, vDisplacementMapUv ).x * displacementScale + displacementBias );
#endif`,dS=`#ifdef USE_EMISSIVEMAP
	vec4 emissiveColor = texture2D( emissiveMap, vEmissiveMapUv );
	#ifdef DECODE_VIDEO_TEXTURE_EMISSIVE
		emissiveColor = sRGBTransferEOTF( emissiveColor );
	#endif
	totalEmissiveRadiance *= emissiveColor.rgb;
#endif`,pS=`#ifdef USE_EMISSIVEMAP
	uniform sampler2D emissiveMap;
#endif`,mS="gl_FragColor = linearToOutputTexel( gl_FragColor );",vS=`vec4 LinearTransferOETF( in vec4 value ) {
	return value;
}
vec4 sRGBTransferEOTF( in vec4 value ) {
	return vec4( mix( pow( value.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), value.rgb * 0.0773993808, vec3( lessThanEqual( value.rgb, vec3( 0.04045 ) ) ) ), value.a );
}
vec4 sRGBTransferOETF( in vec4 value ) {
	return vec4( mix( pow( value.rgb, vec3( 0.41666 ) ) * 1.055 - vec3( 0.055 ), value.rgb * 12.92, vec3( lessThanEqual( value.rgb, vec3( 0.0031308 ) ) ) ), value.a );
}`,gS=`#ifdef USE_ENVMAP
	#ifdef ENV_WORLDPOS
		vec3 cameraToFrag;
		if ( isOrthographic ) {
			cameraToFrag = normalize( vec3( - viewMatrix[ 0 ][ 2 ], - viewMatrix[ 1 ][ 2 ], - viewMatrix[ 2 ][ 2 ] ) );
		} else {
			cameraToFrag = normalize( vWorldPosition - cameraPosition );
		}
		vec3 worldNormal = transformNormalByInverseViewMatrix( normal, viewMatrix );
		#ifdef ENVMAP_MODE_REFLECTION
			vec3 reflectVec = reflect( cameraToFrag, worldNormal );
		#else
			vec3 reflectVec = refract( cameraToFrag, worldNormal, refractionRatio );
		#endif
	#else
		vec3 reflectVec = vReflect;
	#endif
	#ifdef ENVMAP_TYPE_CUBE
		vec4 envColor = textureCube( envMap, envMapRotation * reflectVec );
		#ifdef ENVMAP_BLENDING_MULTIPLY
			outgoingLight = mix( outgoingLight, outgoingLight * envColor.xyz, specularStrength * reflectivity );
		#elif defined( ENVMAP_BLENDING_MIX )
			outgoingLight = mix( outgoingLight, envColor.xyz, specularStrength * reflectivity );
		#elif defined( ENVMAP_BLENDING_ADD )
			outgoingLight += envColor.xyz * specularStrength * reflectivity;
		#endif
	#endif
#endif`,_S=`#ifdef USE_ENVMAP
	uniform float envMapIntensity;
	uniform mat3 envMapRotation;
	uniform samplerCube envMap;
	#ifdef ENVMAP_TYPE_PMREM
		float roughnessToMip( const in float roughness ) {
			float r = clamp( roughness, 0.0, 1.0 );
			return ENVMAP_MAX_LOD * r * ( 2.0 - r );
		}
	#endif
#endif`,xS=`#ifdef USE_ENVMAP
	uniform float reflectivity;
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		varying vec3 vWorldPosition;
		uniform float refractionRatio;
	#else
		varying vec3 vReflect;
	#endif
#endif`,MS=`#ifdef USE_ENVMAP
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		
		varying vec3 vWorldPosition;
	#else
		varying vec3 vReflect;
		uniform float refractionRatio;
	#endif
#endif`,SS=`#ifdef USE_ENVMAP
	#ifdef ENV_WORLDPOS
		vWorldPosition = worldPosition.xyz;
	#else
		vec3 cameraToVertex;
		if ( isOrthographic ) {
			cameraToVertex = normalize( vec3( - viewMatrix[ 0 ][ 2 ], - viewMatrix[ 1 ][ 2 ], - viewMatrix[ 2 ][ 2 ] ) );
		} else {
			cameraToVertex = normalize( worldPosition.xyz - cameraPosition );
		}
		vec3 worldNormal = transformNormalByInverseViewMatrix( transformedNormal, viewMatrix );
		#ifdef ENVMAP_MODE_REFLECTION
			vReflect = reflect( cameraToVertex, worldNormal );
		#else
			vReflect = refract( cameraToVertex, worldNormal, refractionRatio );
		#endif
	#endif
#endif`,yS=`#ifdef USE_FOG
	vFogDepth = - mvPosition.z;
#endif`,bS=`#ifdef USE_FOG
	varying float vFogDepth;
#endif`,wS=`#ifdef USE_FOG
	#ifdef FOG_EXP2
		float fogFactor = 1.0 - exp( - fogDensity * fogDensity * vFogDepth * vFogDepth );
	#else
		float fogFactor = smoothstep( fogNear, fogFar, vFogDepth );
	#endif
	gl_FragColor.rgb = mix( gl_FragColor.rgb, fogColor, fogFactor );
#endif`,ES=`#ifdef USE_FOG
	uniform vec3 fogColor;
	varying float vFogDepth;
	#ifdef FOG_EXP2
		uniform float fogDensity;
	#else
		uniform float fogNear;
		uniform float fogFar;
	#endif
#endif`,TS=`#ifdef USE_GRADIENTMAP
	uniform sampler2D gradientMap;
#endif
vec3 getGradientIrradiance( vec3 normal, vec3 lightDirection ) {
	float dotNL = dot( normal, lightDirection );
	vec2 coord = vec2( dotNL * 0.5 + 0.5, 0.0 );
	#ifdef USE_GRADIENTMAP
		return vec3( textureLod( gradientMap, coord, 0.0 ).r );
	#else
		vec2 fw = fwidth( coord ) * 0.5;
		return mix( vec3( 0.7 ), vec3( 1.0 ), smoothstep( 0.7 - fw.x, 0.7 + fw.x, coord.x ) );
	#endif
}`,AS=`#ifdef USE_LIGHTMAP
	uniform sampler2D lightMap;
	uniform float lightMapIntensity;
#endif`,RS=`LambertMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularStrength = specularStrength;`,CS=`varying vec3 vViewPosition;
struct LambertMaterial {
	vec3 diffuseColor;
	float specularStrength;
};
void RE_Direct_Lambert( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in LambertMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
void RE_IndirectDiffuse_Lambert( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in LambertMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_Lambert
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Lambert`,PS=`uniform bool receiveShadow;
uniform vec3 ambientLightColor;
vec3 getAmbientLightIrradiance( const in vec3 ambientLightColor ) {
	vec3 irradiance = ambientLightColor;
	return irradiance;
}
float getDistanceAttenuation( const in float lightDistance, const in float cutoffDistance, const in float decayExponent ) {
	float distanceFalloff = 1.0 / max( pow( lightDistance, decayExponent ), 0.01 );
	if ( cutoffDistance > 0.0 ) {
		distanceFalloff *= pow2( saturate( 1.0 - pow4( lightDistance / cutoffDistance ) ) );
	}
	return distanceFalloff;
}
float getSpotAttenuation( const in float coneCosine, const in float penumbraCosine, const in float angleCosine ) {
	return smoothstep( coneCosine, penumbraCosine, angleCosine );
}
#if NUM_SUN_LIGHTS > 0
	struct SunLight {
		vec3 direction;
		vec3 color;
	};
	uniform SunLight sunLights[ NUM_SUN_LIGHTS ];
	void getSunLightInfo( const in SunLight sunLight, out IncidentLight light ) {
		light.color = sunLight.color;
		light.direction = sunLight.direction;
		light.visible = true;
	}
#endif
#if NUM_DIR_LIGHTS > 0
	struct DirectionalLight {
		vec3 direction;
		vec3 color;
	};
	uniform DirectionalLight directionalLights[ NUM_DIR_LIGHTS ];
	void getDirectionalLightInfo( const in DirectionalLight directionalLight, out IncidentLight light ) {
		light.color = directionalLight.color;
		light.direction = directionalLight.direction;
		light.visible = true;
	}
#endif
#if NUM_POINT_LIGHTS > 0
	struct PointLight {
		vec3 position;
		vec3 color;
		float distance;
		float decay;
	};
	uniform PointLight pointLights[ NUM_POINT_LIGHTS ];
	void getPointLightInfo( const in PointLight pointLight, const in vec3 geometryPosition, out IncidentLight light ) {
		vec3 lVector = pointLight.position - geometryPosition;
		light.direction = normalize( lVector );
		float lightDistance = length( lVector );
		light.color = pointLight.color;
		light.color *= getDistanceAttenuation( lightDistance, pointLight.distance, pointLight.decay );
		light.visible = ( light.color != vec3( 0.0 ) );
	}
#endif
#if NUM_SPOT_LIGHTS > 0
	struct SpotLight {
		vec3 position;
		vec3 direction;
		vec3 color;
		float distance;
		float decay;
		float coneCos;
		float penumbraCos;
	};
	uniform SpotLight spotLights[ NUM_SPOT_LIGHTS ];
	void getSpotLightInfo( const in SpotLight spotLight, const in vec3 geometryPosition, out IncidentLight light ) {
		vec3 lVector = spotLight.position - geometryPosition;
		light.direction = normalize( lVector );
		float angleCos = dot( light.direction, spotLight.direction );
		float spotAttenuation = getSpotAttenuation( spotLight.coneCos, spotLight.penumbraCos, angleCos );
		if ( spotAttenuation > 0.0 ) {
			float lightDistance = length( lVector );
			light.color = spotLight.color * spotAttenuation;
			light.color *= getDistanceAttenuation( lightDistance, spotLight.distance, spotLight.decay );
			light.visible = ( light.color != vec3( 0.0 ) );
		} else {
			light.color = vec3( 0.0 );
			light.visible = false;
		}
	}
#endif
#if NUM_RECT_AREA_LIGHTS > 0
	struct RectAreaLight {
		vec3 color;
		vec3 position;
		vec3 halfWidth;
		vec3 halfHeight;
	};
	uniform sampler2D ltc_1;	uniform sampler2D ltc_2;
	uniform RectAreaLight rectAreaLights[ NUM_RECT_AREA_LIGHTS ];
#endif
#if NUM_HEMI_LIGHTS > 0
	struct HemisphereLight {
		vec3 direction;
		vec3 skyColor;
		vec3 groundColor;
	};
	uniform HemisphereLight hemisphereLights[ NUM_HEMI_LIGHTS ];
	vec3 getHemisphereLightIrradiance( const in HemisphereLight hemiLight, const in vec3 normal ) {
		float dotNL = dot( normal, hemiLight.direction );
		float hemiDiffuseWeight = 0.5 * dotNL + 0.5;
		vec3 irradiance = mix( hemiLight.groundColor, hemiLight.skyColor, hemiDiffuseWeight );
		return irradiance;
	}
	vec3 getHemisphereLightRadiance( const in HemisphereLight hemiLight, const in vec3 radianceVec, const in float roughness ) {
		float alpha = pow2( roughness );
		float t = 2.0 * alpha / ( 1.0 + alpha );
		float dotRL = dot( radianceVec, hemiLight.direction );
		float pixelHalfWidth = 0.5 * length( vec2( dFdx( dotRL ), dFdy( dotRL ) ) );
		float lobeWidth2 = pow2( t ) * ( 1.0 - pow2( dotRL ) );
		float upper = sqrt( pow2( dotRL + pixelHalfWidth ) + lobeWidth2 );
		float lower = sqrt( pow2( dotRL - pixelHalfWidth ) + lobeWidth2 );
		float hemiSpecularWeight = saturate( dotRL / max( upper + lower, 2e-4 ) + 0.5 );
		return mix( hemiLight.groundColor, hemiLight.skyColor, hemiSpecularWeight ) * RECIPROCAL_PI;
	}
#endif
vec3 getIndirectLightRadiance( const in vec3 lookupVec, const in vec3 lookupNormal, const in float roughness ) {
	vec3 radiance = getAmbientLightIrradiance( ambientLightColor ) * RECIPROCAL_PI;
	#if ( NUM_HEMI_LIGHTS > 0 )
		vec3 radianceVec = normalize( mix( lookupVec, lookupNormal, pow4( roughness ) ) );
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_HEMI_LIGHTS; i ++ ) {
			radiance += getHemisphereLightRadiance( hemisphereLights[ i ], radianceVec, roughness );
		}
		#pragma unroll_loop_end
	#endif
	return radiance;
}
#include <lightprobes_pars_fragment>`,LS=`#ifdef USE_ANISOTROPY
	vec3 getAnisotropyBentNormal( const in vec3 viewDir, const in vec3 normal, const in float roughness, const in vec3 bitangent, const in float anisotropy ) {
		vec3 bentNormal = cross( bitangent, viewDir );
		bentNormal = normalize( cross( bentNormal, bitangent ) );
		return normalize( mix( bentNormal, normal, pow2( pow2( 1.0 - anisotropy * ( 1.0 - roughness ) ) ) ) );
	}
#endif
#ifdef USE_ENVMAP
	vec3 getIBLIrradiance( const in vec3 normal ) {
		#ifdef ENVMAP_TYPE_PMREM
			vec3 worldNormal = transformNormalByInverseViewMatrix( normal, viewMatrix );
			vec4 envMapColor = textureLod( envMap, envMapRotation * worldNormal, ENVMAP_MAX_LOD );
			return PI * envMapColor.rgb * envMapIntensity;
		#else
			return vec3( 0.0 );
		#endif
	}
	vec3 getIBLRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness ) {
		#ifdef ENVMAP_TYPE_PMREM
			vec3 reflectVec = reflect( - viewDir, normal );
			reflectVec = normalize( mix( reflectVec, normal, pow4( roughness ) ) );
			reflectVec = transformDirectionByInverseViewMatrix( reflectVec, viewMatrix );
			vec4 envMapColor = textureLod( envMap, envMapRotation * reflectVec, roughnessToMip( roughness ) );
			return envMapColor.rgb * envMapIntensity;
		#else
			return vec3( 0.0 );
		#endif
	}
	#ifdef USE_RETROREFLECTION
		vec3 getIBLRetroRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness ) {
			#ifdef ENVMAP_TYPE_PMREM
				vec3 retroVec = normalize( mix( viewDir, normal, pow4( roughness ) ) );
				retroVec = transformDirectionByInverseViewMatrix( retroVec, viewMatrix );
				vec4 envMapColor = textureLod( envMap, envMapRotation * retroVec, roughnessToMip( roughness ) );
				return envMapColor.rgb * envMapIntensity;
			#else
				return vec3( 0.0 );
			#endif
		}
	#endif
	#ifdef USE_ANISOTROPY
		vec3 getIBLAnisotropyRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness, const in vec3 bitangent, const in float anisotropy ) {
			#ifdef ENVMAP_TYPE_PMREM
				return getIBLRadiance( viewDir, getAnisotropyBentNormal( viewDir, normal, roughness, bitangent, anisotropy ), roughness );
			#else
				return vec3( 0.0 );
			#endif
		}
		#ifdef USE_RETROREFLECTION
			vec3 getIBLAnisotropyRetroRadiance( const in vec3 viewDir, const in vec3 normal, const in float roughness, const in vec3 bitangent, const in float anisotropy ) {
				#ifdef ENVMAP_TYPE_PMREM
					return getIBLRetroRadiance( viewDir, getAnisotropyBentNormal( viewDir, normal, roughness, bitangent, anisotropy ), roughness );
				#else
					return vec3( 0.0 );
				#endif
			}
		#endif
	#endif
#endif`,IS=`ToonMaterial material;
material.diffuseColor = diffuseColor.rgb;`,NS=`varying vec3 vViewPosition;
struct ToonMaterial {
	vec3 diffuseColor;
};
void RE_Direct_Toon( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in ToonMaterial material, inout ReflectedLight reflectedLight ) {
	vec3 irradiance = getGradientIrradiance( geometryNormal, directLight.direction ) * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
void RE_IndirectDiffuse_Toon( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in ToonMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_Toon
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Toon`,DS=`BlinnPhongMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularColor = specular;
material.specularShininess = shininess;
material.specularStrength = specularStrength;`,US=`varying vec3 vViewPosition;
struct BlinnPhongMaterial {
	vec3 diffuseColor;
	vec3 specularColor;
	float specularShininess;
	float specularStrength;
};
void RE_Direct_BlinnPhong( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in BlinnPhongMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	reflectedLight.directDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
	reflectedLight.directSpecular += irradiance * BRDF_BlinnPhong( directLight.direction, geometryViewDir, geometryNormal, material.specularColor, material.specularShininess ) * material.specularStrength;
}
void RE_IndirectDiffuse_BlinnPhong( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in BlinnPhongMaterial material, inout ReflectedLight reflectedLight ) {
	reflectedLight.indirectDiffuse += irradiance * BRDF_Lambert( material.diffuseColor );
}
#define RE_Direct				RE_Direct_BlinnPhong
#define RE_IndirectDiffuse		RE_IndirectDiffuse_BlinnPhong`,FS=`PhysicalMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.diffuseContribution = diffuseColor.rgb * ( 1.0 - metalnessFactor );
material.metalness = metalnessFactor;
vec3 dxy = max( abs( dFdx( nonPerturbedNormal ) ), abs( dFdy( nonPerturbedNormal ) ) );
float geometryRoughness = max( max( dxy.x, dxy.y ), dxy.z );
material.roughness = max( roughnessFactor, 0.045 );
material.roughness += geometryRoughness;
material.roughness = min( material.roughness, 1.0 );
#ifdef USE_DIFFUSE_ROUGHNESS
	float diffuseRoughnessFactor = diffuseRoughness;
	#ifdef USE_DIFFUSE_ROUGHNESSMAP
		diffuseRoughnessFactor *= texture2D( diffuseRoughnessMap, vDiffuseRoughnessMapUv ).r;
	#endif
	material.diffuseRoughness = saturate( diffuseRoughnessFactor );
#endif
#ifdef IOR
	material.ior = ior;
	#ifdef USE_SPECULAR
		float specularIntensityFactor = specularIntensity;
		vec3 specularColorFactor = specularColor;
		#ifdef USE_SPECULAR_COLORMAP
			specularColorFactor *= texture2D( specularColorMap, vSpecularColorMapUv ).rgb;
		#endif
		#ifdef USE_SPECULAR_INTENSITYMAP
			specularIntensityFactor *= texture2D( specularIntensityMap, vSpecularIntensityMapUv ).a;
		#endif
		material.specularF90 = mix( specularIntensityFactor, 1.0, metalnessFactor );
	#else
		float specularIntensityFactor = 1.0;
		vec3 specularColorFactor = vec3( 1.0 );
		material.specularF90 = 1.0;
	#endif
	material.specularColor = min( pow2( ( material.ior - 1.0 ) / ( material.ior + 1.0 ) ) * specularColorFactor, vec3( 1.0 ) ) * specularIntensityFactor;
	material.specularColorBlended = mix( material.specularColor, diffuseColor.rgb, metalnessFactor );
#else
	material.specularColor = vec3( 0.04 );
	material.specularColorBlended = mix( material.specularColor, diffuseColor.rgb, metalnessFactor );
	material.specularF90 = 1.0;
#endif
#ifdef USE_CLEARCOAT
	material.clearcoat = clearcoat;
	material.clearcoatRoughness = clearcoatRoughness;
	material.clearcoatF0 = vec3( 0.04 );
	material.clearcoatF90 = 1.0;
	#ifdef USE_CLEARCOATMAP
		material.clearcoat *= texture2D( clearcoatMap, vClearcoatMapUv ).x;
	#endif
	#ifdef USE_CLEARCOAT_ROUGHNESSMAP
		material.clearcoatRoughness *= texture2D( clearcoatRoughnessMap, vClearcoatRoughnessMapUv ).y;
	#endif
	material.clearcoat = saturate( material.clearcoat );	material.clearcoatRoughness = max( material.clearcoatRoughness, 0.045 );
	material.clearcoatRoughness += geometryRoughness;
	material.clearcoatRoughness = min( material.clearcoatRoughness, 1.0 );
#endif
#ifdef USE_DISPERSION
	material.dispersion = dispersion;
#endif
#ifdef USE_RETROREFLECTION
	material.retroreflectivity = retroreflectivity;
#endif
#ifdef USE_IRIDESCENCE
	material.iridescence = iridescence;
	material.iridescenceIOR = iridescenceIOR;
	#ifdef USE_IRIDESCENCEMAP
		material.iridescence *= texture2D( iridescenceMap, vIridescenceMapUv ).r;
	#endif
	#ifdef USE_IRIDESCENCE_THICKNESSMAP
		material.iridescenceThickness = (iridescenceThicknessMaximum - iridescenceThicknessMinimum) * texture2D( iridescenceThicknessMap, vIridescenceThicknessMapUv ).g + iridescenceThicknessMinimum;
	#else
		material.iridescenceThickness = iridescenceThicknessMaximum;
	#endif
#endif
#ifdef USE_SHEEN
	material.sheenColor = sheenColor;
	#ifdef USE_SHEEN_COLORMAP
		material.sheenColor *= texture2D( sheenColorMap, vSheenColorMapUv ).rgb;
	#endif
	material.sheenRoughness = clamp( sheenRoughness, 0.0001, 1.0 );
	#ifdef USE_SHEEN_ROUGHNESSMAP
		material.sheenRoughness *= texture2D( sheenRoughnessMap, vSheenRoughnessMapUv ).a;
	#endif
#endif
#ifdef USE_ANISOTROPY
	#ifdef USE_ANISOTROPYMAP
		mat2 anisotropyMat = mat2( anisotropyVector.x, anisotropyVector.y, - anisotropyVector.y, anisotropyVector.x );
		vec3 anisotropyPolar = texture2D( anisotropyMap, vAnisotropyMapUv ).rgb;
		vec2 anisotropyV = anisotropyMat * normalize( 2.0 * anisotropyPolar.rg - vec2( 1.0 ) ) * anisotropyPolar.b;
	#else
		vec2 anisotropyV = anisotropyVector;
	#endif
	material.anisotropy = length( anisotropyV );
	if( material.anisotropy == 0.0 ) {
		anisotropyV = vec2( 1.0, 0.0 );
	} else {
		anisotropyV /= material.anisotropy;
		material.anisotropy = saturate( material.anisotropy );
	}
	material.alphaT = mix( pow2( material.roughness ), 1.0, pow2( material.anisotropy ) );
	material.anisotropyT = tbn[ 0 ] * anisotropyV.x + tbn[ 1 ] * anisotropyV.y;
	material.anisotropyB = tbn[ 1 ] * anisotropyV.x - tbn[ 0 ] * anisotropyV.y;
#endif`,OS=`uniform sampler2D dfgLUT;
struct PhysicalMaterial {
	vec3 diffuseColor;
	vec3 diffuseContribution;
	vec3 specularColor;
	vec3 specularColorBlended;
	float roughness;
	float metalness;
	float specularF90;
	float dispersion;
	vec2 dfg;
	vec3 multiScatteringCompensation;
	#ifdef USE_DIFFUSE_ROUGHNESS
		float diffuseRoughness;
	#endif
	#ifdef USE_RETROREFLECTION
		float retroreflectivity;
	#endif
	#ifdef USE_CLEARCOAT
		float clearcoat;
		float clearcoatRoughness;
		vec3 clearcoatF0;
		float clearcoatF90;
	#endif
	#ifdef USE_IRIDESCENCE
		float iridescence;
		float iridescenceIOR;
		float iridescenceThickness;
		vec3 iridescenceFresnel;
		vec3 iridescenceF0Dielectric;
		vec3 iridescenceF0Metallic;
	#endif
	#ifdef USE_SHEEN
		vec3 sheenColor;
		float sheenRoughness;
	#endif
	#ifdef IOR
		float ior;
	#endif
	#ifdef USE_TRANSMISSION
		float transmission;
		float transmissionAlpha;
		float thickness;
		float attenuationDistance;
		vec3 attenuationColor;
	#endif
	#ifdef USE_ANISOTROPY
		float anisotropy;
		float alphaT;
		vec3 anisotropyT;
		vec3 anisotropyB;
	#endif
};
vec3 clearcoatSpecularDirect = vec3( 0.0 );
vec3 clearcoatSpecularIndirect = vec3( 0.0 );
vec3 sheenSpecularDirect = vec3( 0.0 );
vec3 sheenSpecularIndirect = vec3(0.0 );
vec3 Schlick_to_F0( const in vec3 f, const in float f90, const in float dotVH ) {
    float x = clamp( 1.0 - dotVH, 0.0, 1.0 );
    float x2 = x * x;
    float x5 = clamp( x * x2 * x2, 0.0, 0.9999 );
    return ( f - vec3( f90 ) * x5 ) / ( 1.0 - x5 );
}
#ifdef USE_DIFFUSE_ROUGHNESS
	const float EON_EPSILON = 1e-7;
	float FON_DirectionalAlbedo( const in float mu, const in float roughness, const in float A ) {
		float muComp = 1.0 - mu;
		float gOverPi = muComp * ( 0.0571085289 + muComp * ( 0.491881867 + muComp * ( - 0.332181442 + muComp * 0.0714429953 ) ) );
		return A * ( 1.0 + roughness * gOverPi );
	}
	vec3 BRDF_EON( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in vec3 diffuseColor, const in float roughness ) {
		vec3 rho = saturate( diffuseColor );
		if ( roughness <= EON_EPSILON ) return BRDF_Lambert( rho );
		float dotNL = saturate( dot( normal, lightDir ) );
		float dotNV = saturate( dot( normal, viewDir ) );
		float s = dot( lightDir, viewDir ) - dotNL * dotNV;
		float sOverT = ( s > 0.0 ) ? s / max( max( dotNL, dotNV ), EON_EPSILON ) : s;
		float A = 1.0 / ( 1.0 + ( 0.5 - 2.0 / ( 3.0 * PI ) ) * roughness );
		vec3 singleScatter = rho * RECIPROCAL_PI * A * ( 1.0 + roughness * sOverT );
		float averageAlbedo = A * ( 1.0 + ( 2.0 / 3.0 - 28.0 / ( 15.0 * PI ) ) * roughness );
		float albedoV = FON_DirectionalAlbedo( dotNV, roughness, A );
		float albedoL = FON_DirectionalAlbedo( dotNL, roughness, A );
		vec3 rhoMultiScatter = rho * rho * averageAlbedo / max( vec3( EON_EPSILON ), vec3( 1.0 ) - rho * ( 1.0 - averageAlbedo ) );
		vec3 multiScatter = rhoMultiScatter * RECIPROCAL_PI
			* max( EON_EPSILON, 1.0 - albedoV )
			* max( EON_EPSILON, 1.0 - albedoL )
			/ max( EON_EPSILON, 1.0 - averageAlbedo );
		return singleScatter + multiScatter;
	}
	vec3 EON_DirectionalAlbedo( const in vec3 diffuseColor, const in float roughness, const in float dotNV ) {
		vec3 rho = saturate( diffuseColor );
		if ( roughness <= EON_EPSILON ) return rho;
		float A = 1.0 / ( 1.0 + ( 0.5 - 2.0 / ( 3.0 * PI ) ) * roughness );
		float directionalAlbedo = FON_DirectionalAlbedo( dotNV, roughness, A );
		float averageAlbedo = A * ( 1.0 + ( 2.0 / 3.0 - 28.0 / ( 15.0 * PI ) ) * roughness );
		vec3 rhoMultiScatter = rho * rho * averageAlbedo / max( vec3( EON_EPSILON ), vec3( 1.0 ) - rho * ( 1.0 - averageAlbedo ) );
		return rho * directionalAlbedo + rhoMultiScatter * ( 1.0 - directionalAlbedo );
	}
#endif
float V_GGX_SmithCorrelated( const in float alpha, const in float dotNL, const in float dotNV ) {
	float a2 = pow2( alpha );
	float gv = dotNL * sqrt( a2 + ( 1.0 - a2 ) * pow2( dotNV ) );
	float gl = dotNV * sqrt( a2 + ( 1.0 - a2 ) * pow2( dotNL ) );
	return 0.5 / max( gv + gl, EPSILON );
}
float D_GGX( const in float alpha, const in float dotNH ) {
	float a2 = pow2( alpha );
	float denom = pow2( dotNH ) * ( a2 - 1.0 ) + 1.0;
	return RECIPROCAL_PI * a2 / pow2( denom );
}
#ifdef USE_ANISOTROPY
	float V_GGX_SmithCorrelated_Anisotropic( const in float alphaT, const in float alphaB, const in float dotTV, const in float dotBV, const in float dotTL, const in float dotBL, const in float dotNV, const in float dotNL ) {
		float gv = dotNL * length( vec3( alphaT * dotTV, alphaB * dotBV, dotNV ) );
		float gl = dotNV * length( vec3( alphaT * dotTL, alphaB * dotBL, dotNL ) );
		return 0.5 / max( gv + gl, EPSILON );
	}
	float D_GGX_Anisotropic( const in float alphaT, const in float alphaB, const in float dotNH, const in float dotTH, const in float dotBH ) {
		float a2 = alphaT * alphaB;
		highp vec3 v = vec3( alphaB * dotTH, alphaT * dotBH, a2 * dotNH );
		highp float v2 = dot( v, v );
		float w2 = a2 / v2;
		return RECIPROCAL_PI * a2 * pow2 ( w2 );
	}
#endif
#ifdef USE_CLEARCOAT
	vec3 BRDF_GGX_Clearcoat( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in PhysicalMaterial material) {
		vec3 f0 = material.clearcoatF0;
		float f90 = material.clearcoatF90;
		float roughness = max( material.clearcoatRoughness, 0.045 );
		float alpha = pow2( roughness );
		vec3 halfDir = normalize( lightDir + viewDir );
		float dotNL = saturate( dot( normal, lightDir ) );
		float dotNV = saturate( dot( normal, viewDir ) );
		float dotNH = saturate( dot( normal, halfDir ) );
		float dotVH = saturate( dot( viewDir, halfDir ) );
		vec3 F = F_Schlick( f0, f90, dotVH );
		float V = V_GGX_SmithCorrelated( alpha, dotNL, dotNV );
		float D = D_GGX( alpha, dotNH );
		return F * ( V * D );
	}
#endif
vec3 BRDF_GGX( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, const in PhysicalMaterial material ) {
	vec3 f0 = material.specularColorBlended;
	float f90 = material.specularF90;
	float roughness = max( material.roughness, 0.045 );
	float alpha = pow2( roughness );
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNL = saturate( dot( normal, lightDir ) );
	float dotNV = saturate( dot( normal, viewDir ) );
	float dotNH = saturate( dot( normal, halfDir ) );
	float dotVH = saturate( dot( viewDir, halfDir ) );
	vec3 F = F_Schlick( f0, f90, dotVH );
	#ifdef USE_IRIDESCENCE
		F = mix( F, material.iridescenceFresnel, material.iridescence );
	#endif
	#ifdef USE_ANISOTROPY
		float dotTL = dot( material.anisotropyT, lightDir );
		float dotTV = dot( material.anisotropyT, viewDir );
		float dotTH = dot( material.anisotropyT, halfDir );
		float dotBL = dot( material.anisotropyB, lightDir );
		float dotBV = dot( material.anisotropyB, viewDir );
		float dotBH = dot( material.anisotropyB, halfDir );
		float alphaT = max( material.alphaT, alpha );
		float V = V_GGX_SmithCorrelated_Anisotropic( alphaT, alpha, dotTV, dotBV, dotTL, dotBL, dotNV, dotNL );
		float D = D_GGX_Anisotropic( alphaT, alpha, dotNH, dotTH, dotBH );
	#else
		float V = V_GGX_SmithCorrelated( alpha, dotNL, dotNV );
		float D = D_GGX( alpha, dotNH );
	#endif
	return F * ( V * D );
}
vec2 LTC_Uv( const in vec3 N, const in vec3 V, const in float roughness ) {
	const float LUT_SIZE = 64.0;
	const float LUT_SCALE = ( LUT_SIZE - 1.0 ) / LUT_SIZE;
	const float LUT_BIAS = 0.5 / LUT_SIZE;
	float dotNV = saturate( dot( N, V ) );
	vec2 uv = vec2( roughness, sqrt( 1.0 - dotNV ) );
	uv = uv * LUT_SCALE + LUT_BIAS;
	return uv;
}
float LTC_ClippedSphereFormFactor( const in vec3 f ) {
	float l = length( f );
	return max( ( l * l + f.z ) / ( l + 1.0 ), 0.0 );
}
vec3 LTC_EdgeVectorFormFactor( const in vec3 v1, const in vec3 v2 ) {
	float x = dot( v1, v2 );
	float y = abs( x );
	float a = 0.8543985 + ( 0.4965155 + 0.0145206 * y ) * y;
	float b = 3.4175940 + ( 4.1616724 + y ) * y;
	float v = a / b;
	float theta_sintheta = ( x > 0.0 ) ? v : 0.5 * inversesqrt( max( 1.0 - x * x, 1e-7 ) ) - v;
	return cross( v1, v2 ) * theta_sintheta;
}
vec3 LTC_Evaluate( const in vec3 N, const in vec3 V, const in vec3 P, const in mat3 mInv, const in vec3 rectCoords[ 4 ] ) {
	vec3 v1 = rectCoords[ 1 ] - rectCoords[ 0 ];
	vec3 v2 = rectCoords[ 3 ] - rectCoords[ 0 ];
	vec3 lightNormal = cross( v1, v2 );
	if( dot( lightNormal, P - rectCoords[ 0 ] ) < 0.0 ) return vec3( 0.0 );
	vec3 T1, T2;
	T1 = normalize( V - N * dot( V, N ) );
	T2 = - cross( N, T1 );
	mat3 mat = mInv * transpose( mat3( T1, T2, N ) );
	vec3 coords[ 4 ];
	coords[ 0 ] = mat * ( rectCoords[ 0 ] - P );
	coords[ 1 ] = mat * ( rectCoords[ 1 ] - P );
	coords[ 2 ] = mat * ( rectCoords[ 2 ] - P );
	coords[ 3 ] = mat * ( rectCoords[ 3 ] - P );
	coords[ 0 ] = normalize( coords[ 0 ] );
	coords[ 1 ] = normalize( coords[ 1 ] );
	coords[ 2 ] = normalize( coords[ 2 ] );
	coords[ 3 ] = normalize( coords[ 3 ] );
	vec3 vectorFormFactor = vec3( 0.0 );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 0 ], coords[ 1 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 1 ], coords[ 2 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 2 ], coords[ 3 ] );
	vectorFormFactor += LTC_EdgeVectorFormFactor( coords[ 3 ], coords[ 0 ] );
	float result = LTC_ClippedSphereFormFactor( vectorFormFactor );
	return vec3( result );
}
#if defined( USE_SHEEN )
float D_Charlie( float roughness, float dotNH ) {
	float alpha = pow2( roughness );
	float invAlpha = 1.0 / alpha;
	float cos2h = dotNH * dotNH;
	float sin2h = max( 1.0 - cos2h, 0.0078125 );
	return ( 2.0 + invAlpha ) * pow( sin2h, invAlpha * 0.5 ) / ( 2.0 * PI );
}
float V_Neubelt( float dotNV, float dotNL ) {
	return saturate( 1.0 / ( 4.0 * ( dotNL + dotNV - dotNL * dotNV ) ) );
}
vec3 BRDF_Sheen( const in vec3 lightDir, const in vec3 viewDir, const in vec3 normal, vec3 sheenColor, const in float sheenRoughness ) {
	vec3 halfDir = normalize( lightDir + viewDir );
	float dotNL = saturate( dot( normal, lightDir ) );
	float dotNV = saturate( dot( normal, viewDir ) );
	float dotNH = saturate( dot( normal, halfDir ) );
	float D = D_Charlie( sheenRoughness, dotNH );
	float V = V_Neubelt( dotNV, dotNL );
	return sheenColor * ( D * V );
}
#endif
float IBLSheenBRDF( const in vec3 normal, const in vec3 viewDir, const in float roughness ) {
	float dotNV = saturate( dot( normal, viewDir ) );
	float r2 = roughness * roughness;
	float rInv = 1.0 / ( roughness + 0.1 );
	float a = -1.9362 + 1.0678 * roughness + 0.4573 * r2 - 0.8469 * rInv;
	float b = -0.6014 + 0.5538 * roughness - 0.4670 * r2 - 0.1255 * rInv;
	float DG = exp( a * dotNV + b );
	return saturate( DG );
}
vec3 EnvironmentBRDF( const in vec3 normal, const in vec3 viewDir, const in vec3 specularColor, const in float specularF90, const in float roughness ) {
	float dotNV = saturate( dot( normal, viewDir ) );
	vec2 fab = textureLod( dfgLUT, vec2( roughness, dotNV ), 0.0 ).rg;
	return specularColor * fab.x + specularF90 * fab.y;
}
#ifdef USE_IRIDESCENCE
void computeMultiscatteringIridescence( const in vec2 fab, const in vec3 specularColor, const in float specularF90, const in float iridescence, const in vec3 iridescenceF0, inout vec3 singleScatter, inout vec3 multiScatter ) {
#else
void computeMultiscattering( const in vec2 fab, const in vec3 specularColor, const in float specularF90, inout vec3 singleScatter, inout vec3 multiScatter ) {
#endif
	#ifdef USE_IRIDESCENCE
		vec3 Fr = mix( specularColor, iridescenceF0, iridescence );
	#else
		vec3 Fr = specularColor;
	#endif
	vec3 FssEss = Fr * fab.x + specularF90 * fab.y;
	float Ess = fab.x + fab.y;
	float Ems = 1.0 - Ess;
	vec3 Favg = Fr + ( 1.0 - Fr ) * 0.047619;	vec3 Fms = FssEss * Favg / ( 1.0 - Ems * Favg );
	singleScatter += FssEss;
	multiScatter += Fms * Ems;
}
#if NUM_RECT_AREA_LIGHTS > 0
	void RE_Direct_RectArea_Physical( const in RectAreaLight rectAreaLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
		vec3 normal = geometryNormal;
		vec3 viewDir = geometryViewDir;
		vec3 position = geometryPosition;
		vec3 lightPos = rectAreaLight.position;
		vec3 halfWidth = rectAreaLight.halfWidth;
		vec3 halfHeight = rectAreaLight.halfHeight;
		vec3 lightColor = rectAreaLight.color;
		float roughness = material.roughness;
		vec3 rectCoords[ 4 ];
		rectCoords[ 0 ] = lightPos + halfWidth - halfHeight;		rectCoords[ 1 ] = lightPos - halfWidth - halfHeight;
		rectCoords[ 2 ] = lightPos - halfWidth + halfHeight;
		rectCoords[ 3 ] = lightPos + halfWidth + halfHeight;
		vec2 uv = LTC_Uv( normal, viewDir, roughness );
		vec4 t1 = textureLod( ltc_1, uv, 0.0 );
		vec4 t2 = textureLod( ltc_2, uv, 0.0 );
		mat3 mInv = mat3(
			vec3( t1.x, 0, t1.y ),
			vec3(    0, 1,    0 ),
			vec3( t1.z, 0, t1.w )
		);
		vec3 fresnel = ( material.specularColorBlended * t2.x + ( material.specularF90 - material.specularColorBlended ) * t2.y );
		reflectedLight.directSpecular += lightColor * fresnel * LTC_Evaluate( normal, viewDir, position, mInv, rectCoords );
		reflectedLight.directDiffuse += lightColor * material.diffuseContribution * LTC_Evaluate( normal, viewDir, position, mat3( 1.0 ), rectCoords );
		#ifdef USE_CLEARCOAT
			vec3 Ncc = geometryClearcoatNormal;
			vec2 uvClearcoat = LTC_Uv( Ncc, viewDir, material.clearcoatRoughness );
			vec4 t1Clearcoat = textureLod( ltc_1, uvClearcoat, 0.0 );
			vec4 t2Clearcoat = textureLod( ltc_2, uvClearcoat, 0.0 );
			mat3 mInvClearcoat = mat3(
				vec3( t1Clearcoat.x, 0, t1Clearcoat.y ),
				vec3(             0, 1,             0 ),
				vec3( t1Clearcoat.z, 0, t1Clearcoat.w )
			);
			vec3 fresnelClearcoat = material.clearcoatF0 * t2Clearcoat.x + ( material.clearcoatF90 - material.clearcoatF0 ) * t2Clearcoat.y;
			clearcoatSpecularDirect += lightColor * fresnelClearcoat * LTC_Evaluate( Ncc, viewDir, position, mInvClearcoat, rectCoords );
		#endif
	}
#endif
void RE_Direct_Physical( const in IncidentLight directLight, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
	float dotNL = saturate( dot( geometryNormal, directLight.direction ) );
	vec3 irradiance = dotNL * directLight.color;
	#ifdef USE_CLEARCOAT
		float dotNLcc = saturate( dot( geometryClearcoatNormal, directLight.direction ) );
		vec3 ccIrradiance = dotNLcc * directLight.color;
		clearcoatSpecularDirect += ccIrradiance * BRDF_GGX_Clearcoat( directLight.direction, geometryViewDir, geometryClearcoatNormal, material );
	#endif
	#ifdef USE_SHEEN
 
 		sheenSpecularDirect += irradiance * BRDF_Sheen( directLight.direction, geometryViewDir, geometryNormal, material.sheenColor, material.sheenRoughness );
 
 		float sheenAlbedoV = IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
 		float sheenAlbedoL = IBLSheenBRDF( geometryNormal, directLight.direction, material.sheenRoughness );
 
 		float sheenEnergyComp = 1.0 - max3( material.sheenColor ) * max( sheenAlbedoV, sheenAlbedoL );
 
 		irradiance *= sheenEnergyComp;
 
 	#endif
	vec3 specularBRDF = BRDF_GGX( directLight.direction, geometryViewDir, geometryNormal, material );
	#ifdef USE_RETROREFLECTION
		vec3 retroViewDir = reflect( - geometryViewDir, geometryNormal );
		vec3 retroSpecularBRDF = BRDF_GGX( directLight.direction, retroViewDir, geometryNormal, material );
		specularBRDF = mix( specularBRDF, retroSpecularBRDF, saturate( material.retroreflectivity ) );
	#endif
	reflectedLight.directSpecular += irradiance * specularBRDF * material.multiScatteringCompensation;
	vec3 halfDir = normalize( directLight.direction + geometryViewDir );
	float dotVH = saturate( dot( geometryViewDir, halfDir ) );
	vec3 F = F_Schlick( material.specularColor, material.specularF90, dotVH );
	#ifdef USE_RETROREFLECTION
		vec3 retroHalfDir = normalize( directLight.direction + retroViewDir );
		float dotRetroVH = saturate( dot( retroViewDir, retroHalfDir ) );
		vec3 retroF = F_Schlick( material.specularColor, material.specularF90, dotRetroVH );
		F = mix( F, retroF, saturate( material.retroreflectivity ) );
	#endif
	#ifdef USE_DIFFUSE_ROUGHNESS
		vec3 diffuseBRDF = BRDF_EON( directLight.direction, geometryViewDir, geometryNormal, material.diffuseColor, material.diffuseRoughness ) * ( 1.0 - material.metalness );
	#else
		vec3 diffuseBRDF = BRDF_Lambert( material.diffuseContribution );
	#endif
	reflectedLight.directDiffuse += irradiance * diffuseBRDF * ( 1.0 - F );
}
void RE_IndirectDiffuse_Physical( const in vec3 irradiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight ) {
	vec3 singleScattering = vec3( 0.0 );
	vec3 multiScattering = vec3( 0.0 );
	#ifdef USE_IRIDESCENCE
		computeMultiscatteringIridescence( material.dfg, material.specularColor, material.specularF90, material.iridescence, material.iridescenceF0Dielectric, singleScattering, multiScattering );
	#else
		computeMultiscattering( material.dfg, material.specularColor, material.specularF90, singleScattering, multiScattering );
	#endif
	#ifdef USE_DIFFUSE_ROUGHNESS
		float dotNV = saturate( dot( geometryNormal, geometryViewDir ) );
		vec3 diffuseAlbedo = EON_DirectionalAlbedo( material.diffuseColor, material.diffuseRoughness, dotNV ) * ( 1.0 - material.metalness );
		vec3 diffuse = irradiance * RECIPROCAL_PI * diffuseAlbedo * ( 1.0 - singleScattering - multiScattering );
	#else
		vec3 diffuse = irradiance * BRDF_Lambert( material.diffuseContribution ) * ( 1.0 - singleScattering - multiScattering );
	#endif
	#ifdef USE_SHEEN
		float sheenAlbedo = IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
		sheenSpecularIndirect += irradiance * material.sheenColor * sheenAlbedo * RECIPROCAL_PI;
		float sheenEnergyComp = 1.0 - max3( material.sheenColor ) * sheenAlbedo;
		diffuse *= sheenEnergyComp;
	#endif
	reflectedLight.indirectDiffuse += diffuse;
}
void RE_IndirectSpecular_Physical( const in vec3 radiance, const in vec3 clearcoatRadiance, const in vec3 geometryPosition, const in vec3 geometryNormal, const in vec3 geometryViewDir, const in vec3 geometryClearcoatNormal, const in PhysicalMaterial material, inout ReflectedLight reflectedLight) {
	#ifdef USE_CLEARCOAT
		clearcoatSpecularIndirect += clearcoatRadiance * EnvironmentBRDF( geometryClearcoatNormal, geometryViewDir, material.clearcoatF0, material.clearcoatF90, material.clearcoatRoughness );
	#endif
	vec3 singleScatteringDielectric = vec3( 0.0 );
	vec3 multiScatteringDielectric = vec3( 0.0 );
	vec3 singleScatteringMetallic = vec3( 0.0 );
	vec3 multiScatteringMetallic = vec3( 0.0 );
	#ifdef USE_IRIDESCENCE
		computeMultiscatteringIridescence( material.dfg, material.specularColor, material.specularF90, material.iridescence, material.iridescenceF0Dielectric, singleScatteringDielectric, multiScatteringDielectric );
		computeMultiscatteringIridescence( material.dfg, material.diffuseColor, material.specularF90, material.iridescence, material.iridescenceF0Metallic, singleScatteringMetallic, multiScatteringMetallic );
	#else
		computeMultiscattering( material.dfg, material.specularColor, material.specularF90, singleScatteringDielectric, multiScatteringDielectric );
		computeMultiscattering( material.dfg, material.diffuseColor, material.specularF90, singleScatteringMetallic, multiScatteringMetallic );
	#endif
	vec3 singleScattering = mix( singleScatteringDielectric, singleScatteringMetallic, material.metalness );
	vec3 multiScattering = mix( multiScatteringDielectric, multiScatteringMetallic, material.metalness );
	vec3 indirectSpecular = radiance * ( singleScattering + multiScattering );
	#ifdef USE_SHEEN
		float sheenAlbedo = IBLSheenBRDF( geometryNormal, geometryViewDir, material.sheenRoughness );
		float sheenEnergyComp = 1.0 - max3( material.sheenColor ) * sheenAlbedo;
		indirectSpecular *= sheenEnergyComp;
	#endif
	reflectedLight.indirectSpecular += indirectSpecular;
}
#define RE_Direct				RE_Direct_Physical
#define RE_Direct_RectArea		RE_Direct_RectArea_Physical
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Physical
#define RE_IndirectSpecular		RE_IndirectSpecular_Physical
float computeSpecularOcclusion( const in float dotNV, const in float ambientOcclusion, const in float roughness ) {
	return saturate( pow( dotNV + ambientOcclusion, exp2( - 16.0 * roughness - 1.0 ) ) - 1.0 + ambientOcclusion );
}
vec3 computeMultiBounceOcclusion( const in float visibility, const in vec3 albedo ) {
	vec3 a = 2.0404 * albedo - 0.3324;
	vec3 b = - 4.7951 * albedo + 0.6417;
	vec3 c = 2.7552 * albedo + 0.6903;
	return max( vec3( visibility ), ( ( visibility * a + b ) * visibility + c ) * visibility );
}`,zS=`
vec3 geometryPosition = - vViewPosition;
vec3 geometryNormal = normal;
vec3 geometryViewDir = ( isOrthographic ) ? vec3( 0, 0, 1 ) : normalize( vViewPosition );
vec3 geometryClearcoatNormal = vec3( 0.0 );
#ifdef USE_CLEARCOAT
	geometryClearcoatNormal = clearcoatNormal;
#endif
#ifdef USE_IRIDESCENCE
	float dotNVi = saturate( dot( normal, geometryViewDir ) );
	if ( material.iridescenceThickness == 0.0 ) {
		material.iridescence = 0.0;
	} else {
		material.iridescence = saturate( material.iridescence );
	}
	if ( material.iridescence > 0.0 ) {
		vec3 iridescenceFresnelDielectric = evalIridescence( 1.0, material.iridescenceIOR, dotNVi, material.iridescenceThickness, material.specularColor );
		vec3 iridescenceFresnelMetallic = evalIridescence( 1.0, material.iridescenceIOR, dotNVi, material.iridescenceThickness, material.diffuseColor );
		material.iridescenceFresnel = mix( iridescenceFresnelDielectric, iridescenceFresnelMetallic, material.metalness );
		material.iridescenceF0Dielectric = Schlick_to_F0( iridescenceFresnelDielectric, 1.0, dotNVi );
		material.iridescenceF0Metallic = Schlick_to_F0( iridescenceFresnelMetallic, 1.0, dotNVi );
	}
#endif
#ifdef STANDARD
	float dotNVms = saturate( dot( geometryNormal, geometryViewDir ) );
	material.dfg = textureLod( dfgLUT, vec2( material.roughness, dotNVms ), 0.0 ).rg;
	#if ( NUM_SUN_LIGHTS > 0 || NUM_DIR_LIGHTS > 0 || NUM_POINT_LIGHTS > 0 || NUM_SPOT_LIGHTS > 0 )
		float EssMs = material.dfg.x + material.dfg.y;
		material.multiScatteringCompensation = 1.0 + material.specularColorBlended * ( 1.0 / EssMs - 1.0 );
	#endif
#endif
IncidentLight directLight;
#if ( NUM_POINT_LIGHTS > 0 ) && defined( RE_Direct )
	PointLight pointLight;
	#if defined( USE_SHADOWMAP ) && NUM_POINT_LIGHT_SHADOWS > 0
	PointLightShadow pointLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_POINT_LIGHTS; i ++ ) {
		pointLight = pointLights[ i ];
		getPointLightInfo( pointLight, geometryPosition, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_POINT_LIGHT_SHADOWS ) && ( defined( SHADOWMAP_TYPE_PCF ) || defined( SHADOWMAP_TYPE_BASIC ) )
		pointLightShadow = pointLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getPointShadow( pointShadowMap[ i ], pointLightShadow.shadowMapSize, pointLightShadow.shadowIntensity, pointLightShadow.shadowBias, pointLightShadow.shadowRadius, vPointShadowCoord[ i ], pointLightShadow.shadowCameraNear, pointLightShadow.shadowCameraFar ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_SPOT_LIGHTS > 0 ) && defined( RE_Direct )
	SpotLight spotLight;
	vec4 spotColor;
	vec3 spotLightCoord;
	bool inSpotLightMap;
	#if defined( USE_SHADOWMAP ) && NUM_SPOT_LIGHT_SHADOWS > 0
	SpotLightShadow spotLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHTS; i ++ ) {
		spotLight = spotLights[ i ];
		getSpotLightInfo( spotLight, geometryPosition, directLight );
		#if ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS )
		#define SPOT_LIGHT_MAP_INDEX UNROLLED_LOOP_INDEX
		#elif ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
		#define SPOT_LIGHT_MAP_INDEX NUM_SPOT_LIGHT_MAPS
		#else
		#define SPOT_LIGHT_MAP_INDEX ( UNROLLED_LOOP_INDEX - NUM_SPOT_LIGHT_SHADOWS + NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS )
		#endif
		#if ( SPOT_LIGHT_MAP_INDEX < NUM_SPOT_LIGHT_MAPS )
			spotLightCoord = vSpotLightCoord[ i ].xyz / vSpotLightCoord[ i ].w;
			inSpotLightMap = all( lessThan( abs( spotLightCoord * 2. - 1. ), vec3( 1.0 ) ) );
			spotColor = texture2D( spotLightMap[ SPOT_LIGHT_MAP_INDEX ], spotLightCoord.xy );
			directLight.color = inSpotLightMap ? directLight.color * spotColor.rgb : directLight.color;
		#endif
		#undef SPOT_LIGHT_MAP_INDEX
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
		spotLightShadow = spotLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getShadow( spotShadowMap[ i ], spotLightShadow.shadowMapSize, spotLightShadow.shadowIntensity, spotLightShadow.shadowBias, spotLightShadow.shadowRadius, vSpotLightCoord[ i ] ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_SUN_LIGHTS > 0 ) && defined( RE_Direct )
	SunLight sunLight;
	#if defined( USE_SHADOWMAP ) && NUM_SUN_LIGHT_SHADOWS > 0
	SunLightShadow sunLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SUN_LIGHTS; i ++ ) {
		sunLight = sunLights[ i ];
		getSunLightInfo( sunLight, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_SUN_LIGHT_SHADOWS )
		sunLightShadow = sunLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getSunShadow( sunShadowMap[ i ], sunLightShadow, UNROLLED_LOOP_INDEX ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_DIR_LIGHTS > 0 ) && defined( RE_Direct )
	DirectionalLight directionalLight;
	#if defined( USE_SHADOWMAP ) && NUM_DIR_LIGHT_SHADOWS > 0
	DirectionalLightShadow directionalLightShadow;
	#endif
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_DIR_LIGHTS; i ++ ) {
		directionalLight = directionalLights[ i ];
		getDirectionalLightInfo( directionalLight, directLight );
		#if defined( USE_SHADOWMAP ) && ( UNROLLED_LOOP_INDEX < NUM_DIR_LIGHT_SHADOWS )
		directionalLightShadow = directionalLightShadows[ i ];
		directLight.color *= ( directLight.visible && receiveShadow ) ? getShadow( directionalShadowMap[ i ], directionalLightShadow.shadowMapSize, directionalLightShadow.shadowIntensity, directionalLightShadow.shadowBias, directionalLightShadow.shadowRadius, vDirectionalShadowCoord[ i ] ) : 1.0;
		#endif
		RE_Direct( directLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if ( NUM_RECT_AREA_LIGHTS > 0 ) && defined( RE_Direct_RectArea )
	RectAreaLight rectAreaLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_RECT_AREA_LIGHTS; i ++ ) {
		rectAreaLight = rectAreaLights[ i ];
		RE_Direct_RectArea( rectAreaLight, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
	}
	#pragma unroll_loop_end
#endif
#if defined( RE_IndirectDiffuse )
	vec3 irradiance = getAmbientLightIrradiance( ambientLightColor );
	#if ( NUM_HEMI_LIGHTS > 0 )
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_HEMI_LIGHTS; i ++ ) {
			irradiance += getHemisphereLightIrradiance( hemisphereLights[ i ], geometryNormal );
		}
		#pragma unroll_loop_end
	#endif
	#if NUM_LIGHT_PROBE_GRIDS > 0
		vec3 probeWorldPos = ( ( vec4( geometryPosition, 1.0 ) - viewMatrix[ 3 ] ) * viewMatrix ).xyz;
		vec3 probeWorldNormal = transformNormalByInverseViewMatrix( geometryNormal, viewMatrix );
		int probeGrid = - 1;
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_LIGHT_PROBE_GRIDS; i ++ ) {
			if ( isInsideLightProbeGrid( probeWorldPos, probeWorldNormal, probesMin[ i ], probesMax[ i ], probesResolution[ i ] ) ) probeGrid = UNROLLED_LOOP_INDEX;
		}
		#pragma unroll_loop_end
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_LIGHT_PROBE_GRIDS; i ++ ) {
			if ( probeGrid == UNROLLED_LOOP_INDEX ) irradiance += getLightProbeGridIrradiance( probesSH[ i ], probesMin[ i ], probesMax[ i ], probesResolution[ i ], probeWorldPos, probeWorldNormal ) * probesIntensity[ i ];
		}
		#pragma unroll_loop_end
	#endif
#endif
#if defined( RE_IndirectSpecular )
	#ifdef USE_ANISOTROPY
		vec3 radianceNormal = getAnisotropyBentNormal( geometryViewDir, geometryNormal, material.roughness, material.anisotropyB, material.anisotropy );
	#else
		vec3 radianceNormal = geometryNormal;
	#endif
	vec3 radiance = getIndirectLightRadiance( reflect( - geometryViewDir, radianceNormal ), radianceNormal, material.roughness );
	#ifdef USE_RETROREFLECTION
		radiance = mix( radiance, getIndirectLightRadiance( geometryViewDir, radianceNormal, material.roughness ), saturate( material.retroreflectivity ) );
	#endif
	vec3 clearcoatRadiance = vec3( 0.0 );
	#ifdef USE_CLEARCOAT
		clearcoatRadiance += getIndirectLightRadiance( reflect( - geometryViewDir, geometryClearcoatNormal ), geometryClearcoatNormal, material.clearcoatRoughness );
	#endif
#endif`,BS=`#if defined( RE_IndirectDiffuse )
	#ifdef USE_LIGHTMAP
		vec4 lightMapTexel = texture2D( lightMap, vLightMapUv );
		vec3 lightMapIrradiance = lightMapTexel.rgb * lightMapIntensity;
		irradiance += lightMapIrradiance;
	#endif
	#if defined( USE_ENVMAP ) && defined( ENVMAP_TYPE_PMREM )
		#if defined( STANDARD ) || defined( LAMBERT ) || defined( PHONG )
			irradiance += getIBLIrradiance( geometryNormal );
		#endif
	#endif
#endif
#if defined( USE_ENVMAP ) && defined( RE_IndirectSpecular )
	#ifdef USE_ANISOTROPY
		vec3 iblRadiance = getIBLAnisotropyRadiance( geometryViewDir, geometryNormal, material.roughness, material.anisotropyB, material.anisotropy );
	#else
		vec3 iblRadiance = getIBLRadiance( geometryViewDir, geometryNormal, material.roughness );
	#endif
	#ifdef USE_RETROREFLECTION
		#ifdef USE_ANISOTROPY
			vec3 retroIBLRadiance = getIBLAnisotropyRetroRadiance( geometryViewDir, geometryNormal, material.roughness, material.anisotropyB, material.anisotropy );
		#else
			vec3 retroIBLRadiance = getIBLRetroRadiance( geometryViewDir, geometryNormal, material.roughness );
		#endif
		iblRadiance = mix( iblRadiance, retroIBLRadiance, saturate( material.retroreflectivity ) );
	#endif
	radiance += iblRadiance;
	#ifdef USE_CLEARCOAT
		clearcoatRadiance += getIBLRadiance( geometryViewDir, geometryClearcoatNormal, material.clearcoatRoughness );
	#endif
#endif`,kS=`#if defined( RE_IndirectDiffuse )
	RE_IndirectDiffuse( irradiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif
#if defined( RE_IndirectSpecular )
	RE_IndirectSpecular( radiance, clearcoatRadiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif`,GS=`#if NUM_LIGHT_PROBE_GRIDS > 0
uniform highp sampler3D probesSH[ NUM_LIGHT_PROBE_GRIDS ];
uniform vec3 probesMin[ NUM_LIGHT_PROBE_GRIDS ];
uniform vec3 probesMax[ NUM_LIGHT_PROBE_GRIDS ];
uniform vec3 probesResolution[ NUM_LIGHT_PROBE_GRIDS ];
uniform float probesIntensity[ NUM_LIGHT_PROBE_GRIDS ];
bool isInsideLightProbeGrid( vec3 worldPos, vec3 worldNormal, vec3 probesMin, vec3 probesMax, vec3 probesResolution ) {
	vec3 spacing = ( probesMax - probesMin ) / probesResolution;
	vec3 samplePos = worldPos + worldNormal * spacing * 0.5 * step( 1.5, probesResolution );
	vec3 margin = spacing * 0.01;
	return all( greaterThanEqual( samplePos, probesMin - margin ) ) && all( lessThanEqual( samplePos, probesMax + margin ) );
}
vec3 getLightProbeGridIrradiance( highp sampler3D probesSH, vec3 probesMin, vec3 probesMax, vec3 probesResolution, vec3 worldPos, vec3 worldNormal ) {
	vec3 res = probesResolution;
	vec3 gridRange = probesMax - probesMin;
	vec3 probeSpacing = gridRange / res;
	vec3 samplePos = worldPos + worldNormal * probeSpacing * 0.5;
	vec3 uvw = clamp( ( samplePos - probesMin ) / gridRange, 0.5 / res, 1.0 - 0.5 / res );
	float nz          = res.z;
	float paddedSlices = nz + 2.0;
	float atlasDepth  = 7.0 * paddedSlices;
	float uvZBase     = uvw.z * nz + 1.0;
	vec4 s0 = textureLod( probesSH, vec3( uvw.xy, ( uvZBase                       ) / atlasDepth ), 0.0 );
	vec4 s1 = textureLod( probesSH, vec3( uvw.xy, ( uvZBase +       paddedSlices   ) / atlasDepth ), 0.0 );
	vec4 s2 = textureLod( probesSH, vec3( uvw.xy, ( uvZBase + 2.0 * paddedSlices   ) / atlasDepth ), 0.0 );
	vec4 s3 = textureLod( probesSH, vec3( uvw.xy, ( uvZBase + 3.0 * paddedSlices   ) / atlasDepth ), 0.0 );
	vec4 s4 = textureLod( probesSH, vec3( uvw.xy, ( uvZBase + 4.0 * paddedSlices   ) / atlasDepth ), 0.0 );
	vec4 s5 = textureLod( probesSH, vec3( uvw.xy, ( uvZBase + 5.0 * paddedSlices   ) / atlasDepth ), 0.0 );
	vec4 s6 = textureLod( probesSH, vec3( uvw.xy, ( uvZBase + 6.0 * paddedSlices   ) / atlasDepth ), 0.0 );
	vec3 c0 = s0.xyz;
	vec3 c1 = vec3( s0.w, s1.xy );
	vec3 c2 = vec3( s1.zw, s2.x );
	vec3 c3 = s2.yzw;
	vec3 c4 = s3.xyz;
	vec3 c5 = vec3( s3.w, s4.xy );
	vec3 c6 = vec3( s4.zw, s5.x );
	vec3 c7 = s5.yzw;
	vec3 c8 = s6.xyz;
	float x = worldNormal.x, y = worldNormal.y, z = worldNormal.z;
	vec3 result = c0 * 0.886227;
	result += c1 * 2.0 * 0.511664 * y;
	result += c2 * 2.0 * 0.511664 * z;
	result += c3 * 2.0 * 0.511664 * x;
	result += c4 * 2.0 * 0.429043 * x * y;
	result += c5 * 2.0 * 0.429043 * y * z;
	result += c6 * ( 0.743125 * z * z - 0.247708 );
	result += c7 * 2.0 * 0.429043 * x * z;
	result += c8 * 0.429043 * ( x * x - y * y );
	return max( result, vec3( 0.0 ) );
}
#endif`,HS=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	gl_FragDepth = vIsPerspective == 0.0 ? gl_FragCoord.z : log2( vFragDepth ) * logDepthBufFC * 0.5;
#endif`,VS=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	uniform float logDepthBufFC;
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,WS=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,XS=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	vFragDepth = 1.0 + gl_Position.w;
	vIsPerspective = float( isPerspectiveMatrix( projectionMatrix ) );
#endif`,qS=`#ifdef USE_MAP
	vec4 sampledDiffuseColor = texture2D( map, vMapUv );
	#ifdef DECODE_VIDEO_TEXTURE
		sampledDiffuseColor = sRGBTransferEOTF( sampledDiffuseColor );
	#endif
	diffuseColor *= sampledDiffuseColor;
#endif`,YS=`#ifdef USE_MAP
	uniform sampler2D map;
#endif`,ZS=`#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
	#if defined( USE_POINTS_UV )
		vec2 uv = vUv;
	#else
		vec2 uv = ( uvTransform * vec3( gl_PointCoord.x, 1.0 - gl_PointCoord.y, 1 ) ).xy;
	#endif
#endif
#ifdef USE_MAP
	diffuseColor *= texture2D( map, uv );
#endif
#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, uv ).g;
#endif`,JS=`#if defined( USE_POINTS_UV )
	varying vec2 vUv;
#else
	#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
		uniform mat3 uvTransform;
	#endif
#endif
#ifdef USE_MAP
	uniform sampler2D map;
#endif
#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,KS=`float metalnessFactor = metalness;
#ifdef USE_METALNESSMAP
	vec4 texelMetalness = texture2D( metalnessMap, vMetalnessMapUv );
	metalnessFactor *= texelMetalness.b;
#endif`,$S=`#ifdef USE_METALNESSMAP
	uniform sampler2D metalnessMap;
#endif`,QS=`#ifdef USE_INSTANCING_MORPH
	float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	float morphTargetBaseInfluence = texelFetch( morphTexture, ivec2( 0, gl_InstanceID ), 0 ).r;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		morphTargetInfluences[i] =  texelFetch( morphTexture, ivec2( i + 1, gl_InstanceID ), 0 ).r;
	}
#endif`,jS=`#if defined( USE_MORPHCOLORS )
	#if defined( USE_COLOR_ALPHA )
		vColor *= morphTargetBaseInfluence;
	#elif defined( USE_COLOR )
		vColor.rgb *= morphTargetBaseInfluence;
	#endif
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		#if defined( USE_COLOR_ALPHA )
			if ( morphTargetInfluences[ i ] != 0.0 ) vColor += getMorph( gl_VertexID, i, 2 ) * morphTargetInfluences[ i ];
		#elif defined( USE_COLOR )
			if ( morphTargetInfluences[ i ] != 0.0 ) vColor.rgb += getMorph( gl_VertexID, i, 2 ).rgb * morphTargetInfluences[ i ];
		#endif
	}
#endif`,ey=`#ifdef USE_MORPHNORMALS
	objectNormal *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) objectNormal += getMorph( gl_VertexID, i, 1 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,ty=`#ifdef USE_MORPHTARGETS
	#ifndef USE_INSTANCING_MORPH
		uniform float morphTargetBaseInfluence;
		uniform float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	#endif
	uniform sampler2DArray morphTargetsTexture;
	uniform ivec2 morphTargetsTextureSize;
	vec4 getMorph( const in int vertexIndex, const in int morphTargetIndex, const in int offset ) {
		int texelIndex = vertexIndex * MORPHTARGETS_TEXTURE_STRIDE + offset;
		int y = texelIndex / morphTargetsTextureSize.x;
		int x = texelIndex - y * morphTargetsTextureSize.x;
		ivec3 morphUV = ivec3( x, y, morphTargetIndex );
		return texelFetch( morphTargetsTexture, morphUV, 0 );
	}
#endif`,ny=`#ifdef USE_MORPHTARGETS
	transformed *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) transformed += getMorph( gl_VertexID, i, 0 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,iy=`float faceDirection = gl_FrontFacing ? 1.0 : - 1.0;
#ifdef FLAT_SHADED
	vec3 fdx = dFdx( vViewPosition );
	vec3 fdy = dFdy( vViewPosition );
	vec3 normal = normalize( cross( fdx, fdy ) );
#else
	vec3 normal = normalize( vNormal );
	#ifdef DOUBLE_SIDED
		normal *= faceDirection;
	#endif
#endif
#if defined( USE_NORMALMAP_TANGENTSPACE ) || defined( USE_CLEARCOAT_NORMALMAP ) || defined( USE_ANISOTROPY )
	#ifdef USE_TANGENT
		mat3 tbn = mat3( normalize( vTangent ), normalize( vBitangent ), normal );
	#else
		mat3 tbn = getTangentFrame( - vViewPosition, normal,
		#if defined( USE_NORMALMAP )
			vNormalMapUv
		#elif defined( USE_CLEARCOAT_NORMALMAP )
			vClearcoatNormalMapUv
		#else
			vUv
		#endif
		);
	#endif
	#ifdef DOUBLE_SIDED
		tbn[0] *= faceDirection;
		tbn[1] *= faceDirection;
	#endif
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	#ifdef USE_TANGENT
		mat3 tbn2 = mat3( normalize( vTangent ), normalize( vBitangent ), normal );
	#else
		mat3 tbn2 = getTangentFrame( - vViewPosition, normal, vClearcoatNormalMapUv );
	#endif
	#ifdef DOUBLE_SIDED
		tbn2[0] *= faceDirection;
		tbn2[1] *= faceDirection;
	#endif
#endif
vec3 nonPerturbedNormal = normal;`,ry=`#ifdef USE_NORMALMAP_OBJECTSPACE
	normal = texture2D( normalMap, vNormalMapUv ).xyz * 2.0 - 1.0;
	#ifdef FLIP_SIDED
		normal = - normal;
	#endif
	#ifdef DOUBLE_SIDED
		normal = normal * faceDirection;
	#endif
	normal = normalize( normalMatrix * normal );
#elif defined( USE_NORMALMAP_TANGENTSPACE )
	vec3 mapN = texture2D( normalMap, vNormalMapUv ).xyz * 2.0 - 1.0;
	#if defined( USE_PACKED_NORMALMAP )
		mapN = vec3( mapN.xy, sqrt( saturate( 1.0 - dot( mapN.xy, mapN.xy ) ) ) );
	#endif
	mapN.xy *= normalScale;
	normal = normalize( tbn * mapN );
#elif defined( USE_BUMPMAP )
	normal = perturbNormalArb( - vViewPosition, normal, dHdxy_fwd(), faceDirection );
#endif`,sy=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,ay=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,oy=`#ifndef FLAT_SHADED
	vNormal = normalize( transformedNormal );
	#ifdef USE_TANGENT
		vTangent = normalize( transformedTangent );
		vBitangent = normalize( cross( vNormal, vTangent ) * tangent.w );
		#ifdef FLIP_SIDED
			vBitangent = - vBitangent;
		#endif
	#endif
#endif`,ly=`#ifdef USE_NORMALMAP
	uniform sampler2D normalMap;
	uniform vec2 normalScale;
#endif
#ifdef USE_NORMALMAP_OBJECTSPACE
	uniform mat3 normalMatrix;
#endif
#if ! defined ( USE_TANGENT ) && ( defined ( USE_NORMALMAP_TANGENTSPACE ) || defined ( USE_CLEARCOAT_NORMALMAP ) || defined( USE_ANISOTROPY ) )
	mat3 getTangentFrame( vec3 eye_pos, vec3 surf_norm, vec2 uv ) {
		vec3 q0 = dFdx( eye_pos.xyz );
		vec3 q1 = dFdy( eye_pos.xyz );
		vec2 st0 = dFdx( uv.st );
		vec2 st1 = dFdy( uv.st );
		vec3 N = surf_norm;
		vec3 q1perp = cross( q1, N );
		vec3 q0perp = cross( N, q0 );
		vec3 T = q1perp * st0.x + q0perp * st1.x;
		vec3 B = q1perp * st0.y + q0perp * st1.y;
		float det = max( dot( T, T ), dot( B, B ) );
		float scale = ( det == 0.0 ) ? 0.0 : inversesqrt( det );
		return mat3( T * scale, B * scale, N );
	}
#endif`,cy=`#ifdef USE_CLEARCOAT
	vec3 clearcoatNormal = nonPerturbedNormal;
#endif`,uy=`#ifdef USE_CLEARCOAT_NORMALMAP
	vec3 clearcoatMapN = texture2D( clearcoatNormalMap, vClearcoatNormalMapUv ).xyz * 2.0 - 1.0;
	clearcoatMapN.xy *= clearcoatNormalScale;
	clearcoatNormal = normalize( tbn2 * clearcoatMapN );
#endif`,fy=`#ifdef USE_CLEARCOATMAP
	uniform sampler2D clearcoatMap;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform sampler2D clearcoatNormalMap;
	uniform vec2 clearcoatNormalScale;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform sampler2D clearcoatRoughnessMap;
#endif`,hy=`#ifdef USE_IRIDESCENCEMAP
	uniform sampler2D iridescenceMap;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform sampler2D iridescenceThicknessMap;
#endif`,dy=`#ifdef OPAQUE
diffuseColor.a = 1.0;
#endif
#ifdef USE_TRANSMISSION
diffuseColor.a *= material.transmissionAlpha;
#endif
gl_FragColor = vec4( outgoingLight, diffuseColor.a );`,py=`vec3 packNormalToRGB( const in vec3 normal ) {
	return normalize( normal ) * 0.5 + 0.5;
}
vec3 unpackRGBToNormal( const in vec3 rgb ) {
	return 2.0 * rgb.xyz - 1.0;
}
const float PackUpscale = 256. / 255.;const float UnpackDownscale = 255. / 256.;const float ShiftRight8 = 1. / 256.;
const float Inv255 = 1. / 255.;
const vec4 PackFactors = vec4( 1.0, 256.0, 256.0 * 256.0, 256.0 * 256.0 * 256.0 );
const vec2 UnpackFactors2 = vec2( UnpackDownscale, 1.0 / PackFactors.g );
const vec3 UnpackFactors3 = vec3( UnpackDownscale / PackFactors.rg, 1.0 / PackFactors.b );
const vec4 UnpackFactors4 = vec4( UnpackDownscale / PackFactors.rgb, 1.0 / PackFactors.a );
vec4 packDepthToRGBA( const in float v ) {
	if( v <= 0.0 )
		return vec4( 0., 0., 0., 0. );
	if( v >= 1.0 )
		return vec4( 1., 1., 1., 1. );
	float vuf;
	float af = modf( v * PackFactors.a, vuf );
	float bf = modf( vuf * ShiftRight8, vuf );
	float gf = modf( vuf * ShiftRight8, vuf );
	return vec4( vuf * Inv255, gf * PackUpscale, bf * PackUpscale, af );
}
vec3 packDepthToRGB( const in float v ) {
	if( v <= 0.0 )
		return vec3( 0., 0., 0. );
	if( v >= 1.0 )
		return vec3( 1., 1., 1. );
	float vuf;
	float bf = modf( v * PackFactors.b, vuf );
	float gf = modf( vuf * ShiftRight8, vuf );
	return vec3( vuf * Inv255, gf * PackUpscale, bf );
}
vec2 packDepthToRG( const in float v ) {
	if( v <= 0.0 )
		return vec2( 0., 0. );
	if( v >= 1.0 )
		return vec2( 1., 1. );
	float vuf;
	float gf = modf( v * 256., vuf );
	return vec2( vuf * Inv255, gf );
}
float unpackRGBAToDepth( const in vec4 v ) {
	return dot( v, UnpackFactors4 );
}
float unpackRGBToDepth( const in vec3 v ) {
	return dot( v, UnpackFactors3 );
}
float unpackRGToDepth( const in vec2 v ) {
	return v.r * UnpackFactors2.r + v.g * UnpackFactors2.g;
}
vec4 pack2HalfToRGBA( const in vec2 v ) {
	vec4 r = vec4( v.x, fract( v.x * 255.0 ), v.y, fract( v.y * 255.0 ) );
	return vec4( r.x - r.y / 255.0, r.y, r.z - r.w / 255.0, r.w );
}
vec2 unpackRGBATo2Half( const in vec4 v ) {
	return vec2( v.x + ( v.y / 255.0 ), v.z + ( v.w / 255.0 ) );
}
float viewZToOrthographicDepth( const in float viewZ, const in float near, const in float far ) {
	return ( viewZ + near ) / ( near - far );
}
float orthographicDepthToViewZ( const in float depth, const in float near, const in float far ) {
	#ifdef USE_REVERSED_DEPTH_BUFFER
	
		return depth * ( far - near ) - far;
	#else
		return depth * ( near - far ) - near;
	#endif
}
float viewZToPerspectiveDepth( const in float viewZ, const in float near, const in float far ) {
	return ( ( near + viewZ ) * far ) / ( ( far - near ) * viewZ );
}
float perspectiveDepthToViewZ( const in float depth, const in float near, const in float far ) {
	
	#ifdef USE_REVERSED_DEPTH_BUFFER
		return ( near * far ) / ( ( near - far ) * depth - near );
	#else
		return ( near * far ) / ( ( far - near ) * depth - far );
	#endif
}`,my=`#ifdef PREMULTIPLIED_ALPHA
	gl_FragColor.rgb *= gl_FragColor.a;
#endif`,vy=`vec4 mvPosition = vec4( transformed, 1.0 );
#ifdef USE_BATCHING
	mvPosition = batchingMatrix * mvPosition;
#endif
#ifdef USE_INSTANCING
	mvPosition = instanceMatrix * mvPosition;
#endif
mvPosition = modelViewMatrix * mvPosition;
gl_Position = projectionMatrix * mvPosition;`,gy=`#ifdef DITHERING
	gl_FragColor.rgb = dithering( gl_FragColor.rgb );
#endif`,_y=`#ifdef DITHERING
	vec3 dithering( vec3 color ) {
		float grid_position = rand( gl_FragCoord.xy );
		vec3 dither_shift_RGB = vec3( 0.25 / 255.0, -0.25 / 255.0, 0.25 / 255.0 );
		dither_shift_RGB = mix( 2.0 * dither_shift_RGB, -2.0 * dither_shift_RGB, grid_position );
		return color + dither_shift_RGB;
	}
#endif`,xy=`float roughnessFactor = roughness;
#ifdef USE_ROUGHNESSMAP
	vec4 texelRoughness = texture2D( roughnessMap, vRoughnessMapUv );
	roughnessFactor *= texelRoughness.g;
#endif`,My=`#ifdef USE_ROUGHNESSMAP
	uniform sampler2D roughnessMap;
#endif`,Sy=`#if NUM_SPOT_LIGHT_COORDS > 0
	varying vec4 vSpotLightCoord[ NUM_SPOT_LIGHT_COORDS ];
#endif
#if NUM_SPOT_LIGHT_MAPS > 0
	uniform sampler2D spotLightMap[ NUM_SPOT_LIGHT_MAPS ];
#endif
#ifdef USE_SHADOWMAP
	#if NUM_SUN_LIGHT_SHADOWS > 0
		#define SUN_LIGHT_CASCADES 2
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform sampler2DShadow sunShadowMap[ NUM_SUN_LIGHT_SHADOWS ];
		#else
			uniform sampler2D sunShadowMap[ NUM_SUN_LIGHT_SHADOWS ];
		#endif
		uniform mat4 sunShadowMatrix[ NUM_SUN_LIGHT_SHADOWS * SUN_LIGHT_CASCADES ];
		uniform vec4 sunShadowCascade[ NUM_SUN_LIGHT_SHADOWS * SUN_LIGHT_CASCADES ];
		varying vec4 vSunShadowWorldPosition;
		varying vec3 vSunShadowWorldNormal;
		struct SunLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SunLightShadow sunLightShadows[ NUM_SUN_LIGHT_SHADOWS ];
	#endif
	#if NUM_DIR_LIGHT_SHADOWS > 0
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform sampler2DShadow directionalShadowMap[ NUM_DIR_LIGHT_SHADOWS ];
		#else
			uniform sampler2D directionalShadowMap[ NUM_DIR_LIGHT_SHADOWS ];
		#endif
		varying vec4 vDirectionalShadowCoord[ NUM_DIR_LIGHT_SHADOWS ];
		struct DirectionalLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform DirectionalLightShadow directionalLightShadows[ NUM_DIR_LIGHT_SHADOWS ];
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform sampler2DShadow spotShadowMap[ NUM_SPOT_LIGHT_SHADOWS ];
		#else
			uniform sampler2D spotShadowMap[ NUM_SPOT_LIGHT_SHADOWS ];
		#endif
		struct SpotLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SpotLightShadow spotLightShadows[ NUM_SPOT_LIGHT_SHADOWS ];
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		#if defined( SHADOWMAP_TYPE_PCF )
			uniform samplerCubeShadow pointShadowMap[ NUM_POINT_LIGHT_SHADOWS ];
		#elif defined( SHADOWMAP_TYPE_BASIC )
			uniform samplerCube pointShadowMap[ NUM_POINT_LIGHT_SHADOWS ];
		#endif
		varying vec4 vPointShadowCoord[ NUM_POINT_LIGHT_SHADOWS ];
		struct PointLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
			float shadowCameraNear;
			float shadowCameraFar;
		};
		uniform PointLightShadow pointLightShadows[ NUM_POINT_LIGHT_SHADOWS ];
	#endif
	#if defined( SHADOWMAP_TYPE_PCF )
		float interleavedGradientNoise( vec2 position ) {
			return fract( 52.9829189 * fract( dot( position, vec2( 0.06711056, 0.00583715 ) ) ) );
		}
		vec2 vogelDiskSample( int sampleIndex, int samplesCount, float phi ) {
			const float goldenAngle = 2.399963229728653;
			float r = sqrt( ( float( sampleIndex ) + 0.5 ) / float( samplesCount ) );
			float theta = float( sampleIndex ) * goldenAngle + phi;
			return vec2( cos( theta ), sin( theta ) ) * r;
		}
	#endif
	#if defined( SHADOWMAP_TYPE_PCF )
		float getShadow( sampler2DShadow shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
			float shadow = 1.0;
			shadowCoord.xyz /= shadowCoord.w;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				shadowCoord.z -= shadowBias;
			#else
				shadowCoord.z += shadowBias;
			#endif
			bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
			bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
			if ( frustumTest ) {
				vec2 texelSize = vec2( 1.0 ) / shadowMapSize;
				vec2 radius = shadowRadius * texelSize;
				float phi = interleavedGradientNoise( gl_FragCoord.xy ) * PI2;
				shadow = (
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 0, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 1, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 2, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 3, 5, phi ) * radius, shadowCoord.z ) ) +
					texture( shadowMap, vec3( shadowCoord.xy + vogelDiskSample( 4, 5, phi ) * radius, shadowCoord.z ) )
				) * 0.2;
			}
			return mix( 1.0, shadow, shadowIntensity );
		}
	#elif defined( SHADOWMAP_TYPE_VSM )
		float getShadow( sampler2D shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
			float shadow = 1.0;
			shadowCoord.xyz /= shadowCoord.w;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				shadowCoord.z -= shadowBias;
			#else
				shadowCoord.z += shadowBias;
			#endif
			bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
			bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
			if ( frustumTest ) {
				vec2 distribution = textureLod( shadowMap, shadowCoord.xy, 0.0 ).rg;
				float mean = distribution.x;
				float variance = distribution.y * distribution.y;
				#ifdef USE_REVERSED_DEPTH_BUFFER
					float hard_shadow = step( mean, shadowCoord.z );
				#else
					float hard_shadow = step( shadowCoord.z, mean );
				#endif
				
				if ( hard_shadow == 1.0 ) {
					shadow = 1.0;
				} else {
					variance = max( variance, 0.0000001 );
					float d = shadowCoord.z - mean;
					float p_max = variance / ( variance + d * d );
					p_max = clamp( ( p_max - 0.3 ) / 0.65, 0.0, 1.0 );
					shadow = max( hard_shadow, p_max );
				}
			}
			return mix( 1.0, shadow, shadowIntensity );
		}
	#else
		float getShadow( sampler2D shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord ) {
			float shadow = 1.0;
			shadowCoord.xyz /= shadowCoord.w;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				shadowCoord.z -= shadowBias;
			#else
				shadowCoord.z += shadowBias;
			#endif
			bool inFrustum = shadowCoord.x >= 0.0 && shadowCoord.x <= 1.0 && shadowCoord.y >= 0.0 && shadowCoord.y <= 1.0;
			bool frustumTest = inFrustum && shadowCoord.z <= 1.0;
			if ( frustumTest ) {
				float depth = textureLod( shadowMap, shadowCoord.xy, 0.0 ).r;
				#ifdef USE_REVERSED_DEPTH_BUFFER
					shadow = step( depth, shadowCoord.z );
				#else
					shadow = step( shadowCoord.z, depth );
				#endif
			}
			return mix( 1.0, shadow, shadowIntensity );
		}
	#endif
	#if NUM_SUN_LIGHT_SHADOWS > 0
		float getSunShadow(
			#if defined( SHADOWMAP_TYPE_PCF )
				sampler2DShadow shadowMap,
			#else
				sampler2D shadowMap,
			#endif
			SunLightShadow sunLightShadow,
			int shadowIndex
		) {
			vec4 shadowWorldPosition = vec4( vSunShadowWorldPosition.xyz + vSunShadowWorldNormal * sunLightShadow.shadowNormalBias, 1.0 );
			float viewDepth = vSunShadowWorldPosition.w;
			int cascadeOffset = shadowIndex * SUN_LIGHT_CASCADES;
			float shadow = 1.0;
			for ( int i = SUN_LIGHT_CASCADES - 1; i >= 0; i -- ) {
				vec4 cascade = sunShadowCascade[ cascadeOffset + i ];
				if ( viewDepth >= cascade.x && viewDepth < cascade.y ) {
					float cascadeShadow = getShadow(
						shadowMap,
						sunLightShadow.shadowMapSize,
						sunLightShadow.shadowIntensity,
						sunLightShadow.shadowBias,
						sunLightShadow.shadowRadius,
						sunShadowMatrix[ cascadeOffset + i ] * shadowWorldPosition
					);
					shadow = mix( cascadeShadow, shadow, smoothstep( cascade.z, cascade.y, viewDepth ) );
				}
			}
			return shadow;
		}
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
	#if defined( SHADOWMAP_TYPE_PCF )
	float getPointShadow( samplerCubeShadow shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord, float shadowCameraNear, float shadowCameraFar ) {
		float shadow = 1.0;
		vec3 lightToPosition = shadowCoord.xyz;
		vec3 bd3D = normalize( lightToPosition );
		vec3 absVec = abs( lightToPosition );
		float viewSpaceZ = max( max( absVec.x, absVec.y ), absVec.z );
		if ( viewSpaceZ - shadowCameraFar <= 0.0 && viewSpaceZ - shadowCameraNear >= 0.0 ) {
			float lightDistance = length( lightToPosition );
			float depthRange = shadowCameraFar - shadowCameraNear;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				float depthA = - shadowCameraNear / depthRange - shadowBias;
				float depthB = shadowCameraNear * shadowCameraFar / ( depthRange * lightDistance );
			#else
				float depthA = shadowCameraFar / depthRange + shadowBias;
				float depthB = - shadowCameraNear * shadowCameraFar / ( depthRange * lightDistance );
			#endif
			float texelSize = shadowRadius / shadowMapSize.x;
			vec3 absDir = abs( bd3D );
			vec3 tangent = absDir.x > absDir.z ? vec3( 0.0, 1.0, 0.0 ) : vec3( 1.0, 0.0, 0.0 );
			tangent = normalize( cross( bd3D, tangent ) );
			vec3 bitangent = cross( bd3D, tangent );
			float phi = interleavedGradientNoise( gl_FragCoord.xy ) * PI2;
			shadow = 0.0;
			for ( int i = 0; i < 5; i ++ ) {
				vec2 offset = vogelDiskSample( i, 5, phi );
				vec3 direction = bd3D + ( tangent * offset.x + bitangent * offset.y ) * texelSize;
				vec3 absDirection = abs( direction );
				float dp = depthA + depthB / max( max( absDirection.x, absDirection.y ), absDirection.z );
				shadow += texture( shadowMap, vec4( direction, dp ) );
			}
			shadow *= 0.2;
		}
		return mix( 1.0, shadow, shadowIntensity );
	}
	#elif defined( SHADOWMAP_TYPE_BASIC )
	float getPointShadow( samplerCube shadowMap, vec2 shadowMapSize, float shadowIntensity, float shadowBias, float shadowRadius, vec4 shadowCoord, float shadowCameraNear, float shadowCameraFar ) {
		float shadow = 1.0;
		vec3 lightToPosition = shadowCoord.xyz;
		vec3 absVec = abs( lightToPosition );
		float viewSpaceZ = max( max( absVec.x, absVec.y ), absVec.z );
		if ( viewSpaceZ - shadowCameraFar <= 0.0 && viewSpaceZ - shadowCameraNear >= 0.0 ) {
			float dp = ( shadowCameraFar * ( viewSpaceZ - shadowCameraNear ) ) / ( viewSpaceZ * ( shadowCameraFar - shadowCameraNear ) );
			dp += shadowBias;
			vec3 bd3D = normalize( lightToPosition );
			float depth = textureLod( shadowMap, bd3D, 0.0 ).r;
			#ifdef USE_REVERSED_DEPTH_BUFFER
				depth = 1.0 - depth;
			#endif
			shadow = step( dp, depth );
		}
		return mix( 1.0, shadow, shadowIntensity );
	}
	#endif
	#endif
#endif`,yy=`#if NUM_SPOT_LIGHT_COORDS > 0
	uniform mat4 spotLightMatrix[ NUM_SPOT_LIGHT_COORDS ];
	varying vec4 vSpotLightCoord[ NUM_SPOT_LIGHT_COORDS ];
#endif
#ifdef USE_SHADOWMAP
	#if NUM_SUN_LIGHT_SHADOWS > 0
		varying vec4 vSunShadowWorldPosition;
		varying vec3 vSunShadowWorldNormal;
	#endif
	#if NUM_DIR_LIGHT_SHADOWS > 0
		uniform mat4 directionalShadowMatrix[ NUM_DIR_LIGHT_SHADOWS ];
		varying vec4 vDirectionalShadowCoord[ NUM_DIR_LIGHT_SHADOWS ];
		struct DirectionalLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform DirectionalLightShadow directionalLightShadows[ NUM_DIR_LIGHT_SHADOWS ];
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
		struct SpotLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
		};
		uniform SpotLightShadow spotLightShadows[ NUM_SPOT_LIGHT_SHADOWS ];
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		uniform mat4 pointShadowMatrix[ NUM_POINT_LIGHT_SHADOWS ];
		varying vec4 vPointShadowCoord[ NUM_POINT_LIGHT_SHADOWS ];
		struct PointLightShadow {
			float shadowIntensity;
			float shadowBias;
			float shadowNormalBias;
			float shadowRadius;
			vec2 shadowMapSize;
			float shadowCameraNear;
			float shadowCameraFar;
		};
		uniform PointLightShadow pointLightShadows[ NUM_POINT_LIGHT_SHADOWS ];
	#endif
#endif`,by=`#if ( defined( USE_SHADOWMAP ) && ( NUM_DIR_LIGHT_SHADOWS > 0 || NUM_SUN_LIGHT_SHADOWS > 0 || NUM_POINT_LIGHT_SHADOWS > 0 ) ) || ( NUM_SPOT_LIGHT_COORDS > 0 )
	#ifdef HAS_NORMAL
		vec3 shadowWorldNormal = transformNormalByInverseViewMatrix( transformedNormal, viewMatrix );
	#else
		vec3 shadowWorldNormal = vec3( 0.0 );
	#endif
	vec4 shadowWorldPosition;
#endif
#if defined( USE_SHADOWMAP )
	#if NUM_SUN_LIGHT_SHADOWS > 0
		vSunShadowWorldPosition = vec4( worldPosition.xyz, - mvPosition.z );
		vSunShadowWorldNormal = shadowWorldNormal;
	#endif
	#if NUM_DIR_LIGHT_SHADOWS > 0
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_DIR_LIGHT_SHADOWS; i ++ ) {
			shadowWorldPosition = worldPosition + vec4( shadowWorldNormal * directionalLightShadows[ i ].shadowNormalBias, 0 );
			vDirectionalShadowCoord[ i ] = directionalShadowMatrix[ i ] * shadowWorldPosition;
		}
		#pragma unroll_loop_end
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0
		#pragma unroll_loop_start
		for ( int i = 0; i < NUM_POINT_LIGHT_SHADOWS; i ++ ) {
			shadowWorldPosition = worldPosition + vec4( shadowWorldNormal * pointLightShadows[ i ].shadowNormalBias, 0 );
			vPointShadowCoord[ i ] = pointShadowMatrix[ i ] * shadowWorldPosition;
		}
		#pragma unroll_loop_end
	#endif
#endif
#if NUM_SPOT_LIGHT_COORDS > 0
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHT_COORDS; i ++ ) {
		shadowWorldPosition = worldPosition;
		#if ( defined( USE_SHADOWMAP ) && UNROLLED_LOOP_INDEX < NUM_SPOT_LIGHT_SHADOWS )
			shadowWorldPosition.xyz += shadowWorldNormal * spotLightShadows[ i ].shadowNormalBias;
		#endif
		vSpotLightCoord[ i ] = spotLightMatrix[ i ] * shadowWorldPosition;
	}
	#pragma unroll_loop_end
#endif`,wy=`float getShadowMask() {
	float shadow = 1.0;
	#ifdef USE_SHADOWMAP
	#if NUM_SUN_LIGHT_SHADOWS > 0
	SunLightShadow sunLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SUN_LIGHT_SHADOWS; i ++ ) {
		sunLight = sunLightShadows[ i ];
		shadow *= receiveShadow ? getSunShadow( sunShadowMap[ i ], sunLight, UNROLLED_LOOP_INDEX ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_DIR_LIGHT_SHADOWS > 0
	DirectionalLightShadow directionalLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_DIR_LIGHT_SHADOWS; i ++ ) {
		directionalLight = directionalLightShadows[ i ];
		shadow *= receiveShadow ? getShadow( directionalShadowMap[ i ], directionalLight.shadowMapSize, directionalLight.shadowIntensity, directionalLight.shadowBias, directionalLight.shadowRadius, vDirectionalShadowCoord[ i ] ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_SPOT_LIGHT_SHADOWS > 0
	SpotLightShadow spotLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_SPOT_LIGHT_SHADOWS; i ++ ) {
		spotLight = spotLightShadows[ i ];
		shadow *= receiveShadow ? getShadow( spotShadowMap[ i ], spotLight.shadowMapSize, spotLight.shadowIntensity, spotLight.shadowBias, spotLight.shadowRadius, vSpotLightCoord[ i ] ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#if NUM_POINT_LIGHT_SHADOWS > 0 && ( defined( SHADOWMAP_TYPE_PCF ) || defined( SHADOWMAP_TYPE_BASIC ) )
	PointLightShadow pointLight;
	#pragma unroll_loop_start
	for ( int i = 0; i < NUM_POINT_LIGHT_SHADOWS; i ++ ) {
		pointLight = pointLightShadows[ i ];
		shadow *= receiveShadow ? getPointShadow( pointShadowMap[ i ], pointLight.shadowMapSize, pointLight.shadowIntensity, pointLight.shadowBias, pointLight.shadowRadius, vPointShadowCoord[ i ], pointLight.shadowCameraNear, pointLight.shadowCameraFar ) : 1.0;
	}
	#pragma unroll_loop_end
	#endif
	#endif
	return shadow;
}`,Ey=`#ifdef USE_SKINNING
	mat4 boneMatX = getBoneMatrix( skinIndex.x );
	mat4 boneMatY = getBoneMatrix( skinIndex.y );
	mat4 boneMatZ = getBoneMatrix( skinIndex.z );
	mat4 boneMatW = getBoneMatrix( skinIndex.w );
#endif`,Ty=`#ifdef USE_SKINNING
	uniform mat4 bindMatrix;
	uniform mat4 bindMatrixInverse;
	uniform highp sampler2D boneTexture;
	mat4 getBoneMatrix( const in float i ) {
		int size = textureSize( boneTexture, 0 ).x;
		int j = int( i ) * 4;
		int x = j % size;
		int y = j / size;
		vec4 v1 = texelFetch( boneTexture, ivec2( x, y ), 0 );
		vec4 v2 = texelFetch( boneTexture, ivec2( x + 1, y ), 0 );
		vec4 v3 = texelFetch( boneTexture, ivec2( x + 2, y ), 0 );
		vec4 v4 = texelFetch( boneTexture, ivec2( x + 3, y ), 0 );
		return mat4( v1, v2, v3, v4 );
	}
#endif`,Ay=`#ifdef USE_SKINNING
	vec4 skinVertex = bindMatrix * vec4( transformed, 1.0 );
	vec4 skinned = vec4( 0.0 );
	skinned += boneMatX * skinVertex * skinWeight.x;
	skinned += boneMatY * skinVertex * skinWeight.y;
	skinned += boneMatZ * skinVertex * skinWeight.z;
	skinned += boneMatW * skinVertex * skinWeight.w;
	transformed = ( bindMatrixInverse * skinned ).xyz;
#endif`,Ry=`#ifdef USE_SKINNING
	mat4 skinMatrix = mat4( 0.0 );
	skinMatrix += skinWeight.x * boneMatX;
	skinMatrix += skinWeight.y * boneMatY;
	skinMatrix += skinWeight.z * boneMatZ;
	skinMatrix += skinWeight.w * boneMatW;
	skinMatrix = bindMatrixInverse * skinMatrix * bindMatrix;
	objectNormal = vec4( skinMatrix * vec4( objectNormal, 0.0 ) ).xyz;
	#ifdef USE_TANGENT
		objectTangent = vec4( skinMatrix * vec4( objectTangent, 0.0 ) ).xyz;
	#endif
#endif`,Cy=`float specularStrength;
#ifdef USE_SPECULARMAP
	vec4 texelSpecular = texture2D( specularMap, vSpecularMapUv );
	specularStrength = texelSpecular.r;
#else
	specularStrength = 1.0;
#endif`,Py=`#ifdef USE_SPECULARMAP
	uniform sampler2D specularMap;
#endif`,Ly=`#if defined( TONE_MAPPING )
	gl_FragColor.rgb = toneMapping( gl_FragColor.rgb );
#endif`,Iy=`#ifndef saturate
#define saturate( a ) clamp( a, 0.0, 1.0 )
#endif
uniform float toneMappingExposure;
vec3 LinearToneMapping( vec3 color ) {
	return saturate( toneMappingExposure * color );
}
vec3 ReinhardToneMapping( vec3 color ) {
	color *= toneMappingExposure;
	return saturate( color / ( vec3( 1.0 ) + color ) );
}
vec3 CineonToneMapping( vec3 color ) {
	color *= toneMappingExposure;
	color = max( vec3( 0.0 ), color - 0.004 );
	return pow( ( color * ( 6.2 * color + 0.5 ) ) / ( color * ( 6.2 * color + 1.7 ) + 0.06 ), vec3( 2.2 ) );
}
vec3 RRTAndODTFit( vec3 v ) {
	vec3 a = v * ( v + 0.0245786 ) - 0.000090537;
	vec3 b = v * ( 0.983729 * v + 0.4329510 ) + 0.238081;
	return a / b;
}
vec3 ACESFilmicToneMapping( vec3 color ) {
	const mat3 ACESInputMat = mat3(
		vec3( 0.59719, 0.07600, 0.02840 ),		vec3( 0.35458, 0.90834, 0.13383 ),
		vec3( 0.04823, 0.01566, 0.83777 )
	);
	const mat3 ACESOutputMat = mat3(
		vec3(  1.60475, -0.10208, -0.00327 ),		vec3( -0.53108,  1.10813, -0.07276 ),
		vec3( -0.07367, -0.00605,  1.07602 )
	);
	color *= toneMappingExposure / 0.6;
	color = ACESInputMat * color;
	color = RRTAndODTFit( color );
	color = ACESOutputMat * color;
	return saturate( color );
}
const mat3 LINEAR_REC2020_TO_LINEAR_SRGB = mat3(
	vec3( 1.6605, - 0.1246, - 0.0182 ),
	vec3( - 0.5876, 1.1329, - 0.1006 ),
	vec3( - 0.0728, - 0.0083, 1.1187 )
);
const mat3 LINEAR_SRGB_TO_LINEAR_REC2020 = mat3(
	vec3( 0.6274, 0.0691, 0.0164 ),
	vec3( 0.3293, 0.9195, 0.0880 ),
	vec3( 0.0433, 0.0113, 0.8956 )
);
vec3 agxDefaultContrastApprox( vec3 x ) {
	vec3 x2 = x * x;
	vec3 x4 = x2 * x2;
	return + 15.5 * x4 * x2
		- 40.14 * x4 * x
		+ 31.96 * x4
		- 6.868 * x2 * x
		+ 0.4298 * x2
		+ 0.1191 * x
		- 0.00232;
}
vec3 AgXToneMapping( vec3 color ) {
	const mat3 AgXInsetMatrix = mat3(
		vec3( 0.856627153315983, 0.137318972929847, 0.11189821299995 ),
		vec3( 0.0951212405381588, 0.761241990602591, 0.0767994186031903 ),
		vec3( 0.0482516061458583, 0.101439036467562, 0.811302368396859 )
	);
	const mat3 AgXOutsetMatrix = mat3(
		vec3( 1.1271005818144368, - 0.1413297634984383, - 0.14132976349843826 ),
		vec3( - 0.11060664309660323, 1.157823702216272, - 0.11060664309660294 ),
		vec3( - 0.016493938717834573, - 0.016493938717834257, 1.2519364065950405 )
	);
	const float AgxMinEv = - 12.47393;	const float AgxMaxEv = 4.026069;
	color *= toneMappingExposure;
	color = LINEAR_SRGB_TO_LINEAR_REC2020 * color;
	color = AgXInsetMatrix * color;
	color = max( color, 1e-10 );	color = log2( color );
	color = ( color - AgxMinEv ) / ( AgxMaxEv - AgxMinEv );
	color = clamp( color, 0.0, 1.0 );
	color = agxDefaultContrastApprox( color );
	color = AgXOutsetMatrix * color;
	color = pow( max( vec3( 0.0 ), color ), vec3( 2.2 ) );
	color = LINEAR_REC2020_TO_LINEAR_SRGB * color;
	color = clamp( color, 0.0, 1.0 );
	return color;
}
vec3 NeutralToneMapping( vec3 color ) {
	const float StartCompression = 0.8 - 0.04;
	const float Desaturation = 0.15;
	color *= toneMappingExposure;
	float x = min( color.r, min( color.g, color.b ) );
	float offset = x < 0.08 ? x - 6.25 * x * x : 0.04;
	color -= offset;
	float peak = max( color.r, max( color.g, color.b ) );
	if ( peak < StartCompression ) return color;
	float d = 1. - StartCompression;
	float newPeak = 1. - d * d / ( peak + d - StartCompression );
	color *= newPeak / peak;
	float g = 1. - 1. / ( Desaturation * ( peak - newPeak ) + 1. );
	return mix( color, vec3( newPeak ), g );
}
vec3 CustomToneMapping( vec3 color ) { return color; }`,Ny=`#ifdef USE_TRANSMISSION
	material.transmission = transmission;
	material.transmissionAlpha = 1.0;
	material.thickness = thickness;
	material.attenuationDistance = attenuationDistance;
	material.attenuationColor = attenuationColor;
	#ifdef USE_TRANSMISSIONMAP
		material.transmission *= texture2D( transmissionMap, vTransmissionMapUv ).r;
	#endif
	#ifdef USE_THICKNESSMAP
		material.thickness *= texture2D( thicknessMap, vThicknessMapUv ).g;
	#endif
	vec3 pos = vWorldPosition;
	vec3 v = normalize( cameraPosition - pos );
	vec3 n = transformNormalByInverseViewMatrix( normal, viewMatrix );
	vec4 transmitted = getIBLVolumeRefraction(
		n, v, material.roughness, material.diffuseContribution, material.specularColorBlended, material.specularF90,
		pos, modelMatrix, viewMatrix, projectionMatrix, material.dispersion, material.ior, material.thickness,
		material.attenuationColor, material.attenuationDistance );
	material.transmissionAlpha = mix( material.transmissionAlpha, transmitted.a, material.transmission );
	totalDiffuse = mix( totalDiffuse, transmitted.rgb, material.transmission );
#endif`,Dy=`#ifdef USE_TRANSMISSION
	uniform float transmission;
	uniform float thickness;
	uniform float attenuationDistance;
	uniform vec3 attenuationColor;
	#ifdef USE_TRANSMISSIONMAP
		uniform sampler2D transmissionMap;
	#endif
	#ifdef USE_THICKNESSMAP
		uniform sampler2D thicknessMap;
	#endif
	uniform vec2 transmissionSamplerSize;
	uniform sampler2D transmissionSamplerMap;
	uniform mat4 modelMatrix;
	uniform mat4 projectionMatrix;
	varying vec3 vWorldPosition;
	float w0( float a ) {
		return ( 1.0 / 6.0 ) * ( a * ( a * ( - a + 3.0 ) - 3.0 ) + 1.0 );
	}
	float w1( float a ) {
		return ( 1.0 / 6.0 ) * ( a *  a * ( 3.0 * a - 6.0 ) + 4.0 );
	}
	float w2( float a ){
		return ( 1.0 / 6.0 ) * ( a * ( a * ( - 3.0 * a + 3.0 ) + 3.0 ) + 1.0 );
	}
	float w3( float a ) {
		return ( 1.0 / 6.0 ) * ( a * a * a );
	}
	float g0( float a ) {
		return w0( a ) + w1( a );
	}
	float g1( float a ) {
		return w2( a ) + w3( a );
	}
	float h0( float a ) {
		return - 1.0 + w1( a ) / ( w0( a ) + w1( a ) );
	}
	float h1( float a ) {
		return 1.0 + w3( a ) / ( w2( a ) + w3( a ) );
	}
	vec4 bicubic( sampler2D tex, vec2 uv, vec4 texelSize, float lod ) {
		uv = uv * texelSize.zw + 0.5;
		vec2 iuv = floor( uv );
		vec2 fuv = fract( uv );
		float g0x = g0( fuv.x );
		float g1x = g1( fuv.x );
		float h0x = h0( fuv.x );
		float h1x = h1( fuv.x );
		float h0y = h0( fuv.y );
		float h1y = h1( fuv.y );
		vec2 p0 = ( vec2( iuv.x + h0x, iuv.y + h0y ) - 0.5 ) * texelSize.xy;
		vec2 p1 = ( vec2( iuv.x + h1x, iuv.y + h0y ) - 0.5 ) * texelSize.xy;
		vec2 p2 = ( vec2( iuv.x + h0x, iuv.y + h1y ) - 0.5 ) * texelSize.xy;
		vec2 p3 = ( vec2( iuv.x + h1x, iuv.y + h1y ) - 0.5 ) * texelSize.xy;
		return g0( fuv.y ) * ( g0x * textureLod( tex, p0, lod ) + g1x * textureLod( tex, p1, lod ) ) +
			g1( fuv.y ) * ( g0x * textureLod( tex, p2, lod ) + g1x * textureLod( tex, p3, lod ) );
	}
	vec4 textureBicubic( sampler2D sampler, vec2 uv, float lod ) {
		vec2 fLodSize = vec2( textureSize( sampler, int( lod ) ) );
		vec2 cLodSize = vec2( textureSize( sampler, int( lod + 1.0 ) ) );
		vec2 fLodSizeInv = 1.0 / fLodSize;
		vec2 cLodSizeInv = 1.0 / cLodSize;
		vec4 fSample = bicubic( sampler, uv, vec4( fLodSizeInv, fLodSize ), floor( lod ) );
		vec4 cSample = bicubic( sampler, uv, vec4( cLodSizeInv, cLodSize ), ceil( lod ) );
		return mix( fSample, cSample, fract( lod ) );
	}
	vec3 getVolumeTransmissionRay( const in vec3 n, const in vec3 v, const in float thickness, const in float ior, const in mat4 modelMatrix ) {
		vec3 refractionVector = refract( - v, normalize( n ), 1.0 / ior );
		vec3 modelScale;
		modelScale.x = length( vec3( modelMatrix[ 0 ].xyz ) );
		modelScale.y = length( vec3( modelMatrix[ 1 ].xyz ) );
		modelScale.z = length( vec3( modelMatrix[ 2 ].xyz ) );
		return normalize( refractionVector ) * thickness * modelScale;
	}
	float applyIorToRoughness( const in float roughness, const in float ior ) {
		return roughness * clamp( ior * 2.0 - 2.0, 0.0, 1.0 );
	}
	vec4 getTransmissionSample( const in vec2 fragCoord, const in float roughness, const in float ior ) {
		float lod = log2( transmissionSamplerSize.x ) * applyIorToRoughness( roughness, ior );
		return textureBicubic( transmissionSamplerMap, fragCoord.xy, lod );
	}
	vec3 volumeAttenuation( const in float transmissionDistance, const in vec3 attenuationColor, const in float attenuationDistance ) {
		if ( isinf( attenuationDistance ) ) {
			return vec3( 1.0 );
		} else {
			vec3 attenuationCoefficient = -log( attenuationColor ) / attenuationDistance;
			vec3 transmittance = exp( - attenuationCoefficient * transmissionDistance );			return transmittance;
		}
	}
	vec4 getIBLVolumeRefraction( const in vec3 n, const in vec3 v, const in float roughness, const in vec3 diffuseColor,
		const in vec3 specularColor, const in float specularF90, const in vec3 position, const in mat4 modelMatrix,
		const in mat4 viewMatrix, const in mat4 projMatrix, const in float dispersion, const in float ior, const in float thickness,
		const in vec3 attenuationColor, const in float attenuationDistance ) {
		vec4 transmittedLight;
		vec3 transmittance;
		#ifdef USE_DISPERSION
			float halfSpread = ( ior - 1.0 ) * 0.025 * dispersion;
			vec3 iors = vec3( ior - halfSpread, ior, ior + halfSpread );
			for ( int i = 0; i < 3; i ++ ) {
				vec3 transmissionRay = getVolumeTransmissionRay( n, v, thickness, iors[ i ], modelMatrix );
				vec3 refractedRayExit = position + transmissionRay;
				vec4 ndcPos = projMatrix * viewMatrix * vec4( refractedRayExit, 1.0 );
				vec2 refractionCoords = ndcPos.xy / ndcPos.w;
				refractionCoords += 1.0;
				refractionCoords /= 2.0;
				vec4 transmissionSample = getTransmissionSample( refractionCoords, roughness, iors[ i ] );
				transmittedLight[ i ] = transmissionSample[ i ];
				transmittedLight.a += transmissionSample.a;
				transmittance[ i ] = diffuseColor[ i ] * volumeAttenuation( length( transmissionRay ), attenuationColor, attenuationDistance )[ i ];
			}
			transmittedLight.a /= 3.0;
		#else
			vec3 transmissionRay = getVolumeTransmissionRay( n, v, thickness, ior, modelMatrix );
			vec3 refractedRayExit = position + transmissionRay;
			vec4 ndcPos = projMatrix * viewMatrix * vec4( refractedRayExit, 1.0 );
			vec2 refractionCoords = ndcPos.xy / ndcPos.w;
			refractionCoords += 1.0;
			refractionCoords /= 2.0;
			transmittedLight = getTransmissionSample( refractionCoords, roughness, ior );
			transmittance = diffuseColor * volumeAttenuation( length( transmissionRay ), attenuationColor, attenuationDistance );
		#endif
		vec3 attenuatedColor = transmittance * transmittedLight.rgb;
		vec3 F = EnvironmentBRDF( n, v, specularColor, specularF90, roughness );
		float transmittanceFactor = ( transmittance.r + transmittance.g + transmittance.b ) / 3.0;
		return vec4( ( 1.0 - F ) * attenuatedColor, 1.0 - ( 1.0 - transmittedLight.a ) * transmittanceFactor );
	}
#endif`,Uy=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	varying vec2 vUv;
#endif
#ifdef USE_MAP
	varying vec2 vMapUv;
#endif
#ifdef USE_ALPHAMAP
	varying vec2 vAlphaMapUv;
#endif
#ifdef USE_LIGHTMAP
	varying vec2 vLightMapUv;
#endif
#ifdef USE_AOMAP
	varying vec2 vAoMapUv;
#endif
#ifdef USE_BUMPMAP
	varying vec2 vBumpMapUv;
#endif
#ifdef USE_NORMALMAP
	varying vec2 vNormalMapUv;
#endif
#ifdef USE_EMISSIVEMAP
	varying vec2 vEmissiveMapUv;
#endif
#ifdef USE_METALNESSMAP
	varying vec2 vMetalnessMapUv;
#endif
#ifdef USE_ROUGHNESSMAP
	varying vec2 vRoughnessMapUv;
#endif
#ifdef USE_DIFFUSE_ROUGHNESSMAP
	varying vec2 vDiffuseRoughnessMapUv;
#endif
#ifdef USE_ANISOTROPYMAP
	varying vec2 vAnisotropyMapUv;
#endif
#ifdef USE_CLEARCOATMAP
	varying vec2 vClearcoatMapUv;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	varying vec2 vClearcoatNormalMapUv;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	varying vec2 vClearcoatRoughnessMapUv;
#endif
#ifdef USE_IRIDESCENCEMAP
	varying vec2 vIridescenceMapUv;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	varying vec2 vIridescenceThicknessMapUv;
#endif
#ifdef USE_SHEEN_COLORMAP
	varying vec2 vSheenColorMapUv;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	varying vec2 vSheenRoughnessMapUv;
#endif
#ifdef USE_SPECULARMAP
	varying vec2 vSpecularMapUv;
#endif
#ifdef USE_SPECULAR_COLORMAP
	varying vec2 vSpecularColorMapUv;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	varying vec2 vSpecularIntensityMapUv;
#endif
#ifdef USE_TRANSMISSIONMAP
	uniform mat3 transmissionMapTransform;
	varying vec2 vTransmissionMapUv;
#endif
#ifdef USE_THICKNESSMAP
	uniform mat3 thicknessMapTransform;
	varying vec2 vThicknessMapUv;
#endif`,Fy=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	varying vec2 vUv;
#endif
#ifdef USE_MAP
	uniform mat3 mapTransform;
	varying vec2 vMapUv;
#endif
#ifdef USE_ALPHAMAP
	uniform mat3 alphaMapTransform;
	varying vec2 vAlphaMapUv;
#endif
#ifdef USE_LIGHTMAP
	uniform mat3 lightMapTransform;
	varying vec2 vLightMapUv;
#endif
#ifdef USE_AOMAP
	uniform mat3 aoMapTransform;
	varying vec2 vAoMapUv;
#endif
#ifdef USE_BUMPMAP
	uniform mat3 bumpMapTransform;
	varying vec2 vBumpMapUv;
#endif
#ifdef USE_NORMALMAP
	uniform mat3 normalMapTransform;
	varying vec2 vNormalMapUv;
#endif
#ifdef USE_DISPLACEMENTMAP
	uniform mat3 displacementMapTransform;
	varying vec2 vDisplacementMapUv;
#endif
#ifdef USE_EMISSIVEMAP
	uniform mat3 emissiveMapTransform;
	varying vec2 vEmissiveMapUv;
#endif
#ifdef USE_METALNESSMAP
	uniform mat3 metalnessMapTransform;
	varying vec2 vMetalnessMapUv;
#endif
#ifdef USE_ROUGHNESSMAP
	uniform mat3 roughnessMapTransform;
	varying vec2 vRoughnessMapUv;
#endif
#ifdef USE_DIFFUSE_ROUGHNESSMAP
	uniform mat3 diffuseRoughnessMapTransform;
	varying vec2 vDiffuseRoughnessMapUv;
#endif
#ifdef USE_ANISOTROPYMAP
	uniform mat3 anisotropyMapTransform;
	varying vec2 vAnisotropyMapUv;
#endif
#ifdef USE_CLEARCOATMAP
	uniform mat3 clearcoatMapTransform;
	varying vec2 vClearcoatMapUv;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform mat3 clearcoatNormalMapTransform;
	varying vec2 vClearcoatNormalMapUv;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform mat3 clearcoatRoughnessMapTransform;
	varying vec2 vClearcoatRoughnessMapUv;
#endif
#ifdef USE_SHEEN_COLORMAP
	uniform mat3 sheenColorMapTransform;
	varying vec2 vSheenColorMapUv;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	uniform mat3 sheenRoughnessMapTransform;
	varying vec2 vSheenRoughnessMapUv;
#endif
#ifdef USE_IRIDESCENCEMAP
	uniform mat3 iridescenceMapTransform;
	varying vec2 vIridescenceMapUv;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform mat3 iridescenceThicknessMapTransform;
	varying vec2 vIridescenceThicknessMapUv;
#endif
#ifdef USE_SPECULARMAP
	uniform mat3 specularMapTransform;
	varying vec2 vSpecularMapUv;
#endif
#ifdef USE_SPECULAR_COLORMAP
	uniform mat3 specularColorMapTransform;
	varying vec2 vSpecularColorMapUv;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	uniform mat3 specularIntensityMapTransform;
	varying vec2 vSpecularIntensityMapUv;
#endif
#ifdef USE_TRANSMISSIONMAP
	uniform mat3 transmissionMapTransform;
	varying vec2 vTransmissionMapUv;
#endif
#ifdef USE_THICKNESSMAP
	uniform mat3 thicknessMapTransform;
	varying vec2 vThicknessMapUv;
#endif`,Oy=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
	vUv = vec3( uv, 1 ).xy;
#endif
#ifdef USE_MAP
	vMapUv = ( mapTransform * vec3( MAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ALPHAMAP
	vAlphaMapUv = ( alphaMapTransform * vec3( ALPHAMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_LIGHTMAP
	vLightMapUv = ( lightMapTransform * vec3( LIGHTMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_AOMAP
	vAoMapUv = ( aoMapTransform * vec3( AOMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_BUMPMAP
	vBumpMapUv = ( bumpMapTransform * vec3( BUMPMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_NORMALMAP
	vNormalMapUv = ( normalMapTransform * vec3( NORMALMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_DISPLACEMENTMAP
	vDisplacementMapUv = ( displacementMapTransform * vec3( DISPLACEMENTMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_EMISSIVEMAP
	vEmissiveMapUv = ( emissiveMapTransform * vec3( EMISSIVEMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_METALNESSMAP
	vMetalnessMapUv = ( metalnessMapTransform * vec3( METALNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ROUGHNESSMAP
	vRoughnessMapUv = ( roughnessMapTransform * vec3( ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_DIFFUSE_ROUGHNESSMAP
	vDiffuseRoughnessMapUv = ( diffuseRoughnessMapTransform * vec3( DIFFUSE_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_ANISOTROPYMAP
	vAnisotropyMapUv = ( anisotropyMapTransform * vec3( ANISOTROPYMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOATMAP
	vClearcoatMapUv = ( clearcoatMapTransform * vec3( CLEARCOATMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	vClearcoatNormalMapUv = ( clearcoatNormalMapTransform * vec3( CLEARCOAT_NORMALMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	vClearcoatRoughnessMapUv = ( clearcoatRoughnessMapTransform * vec3( CLEARCOAT_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_IRIDESCENCEMAP
	vIridescenceMapUv = ( iridescenceMapTransform * vec3( IRIDESCENCEMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	vIridescenceThicknessMapUv = ( iridescenceThicknessMapTransform * vec3( IRIDESCENCE_THICKNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SHEEN_COLORMAP
	vSheenColorMapUv = ( sheenColorMapTransform * vec3( SHEEN_COLORMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SHEEN_ROUGHNESSMAP
	vSheenRoughnessMapUv = ( sheenRoughnessMapTransform * vec3( SHEEN_ROUGHNESSMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULARMAP
	vSpecularMapUv = ( specularMapTransform * vec3( SPECULARMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULAR_COLORMAP
	vSpecularColorMapUv = ( specularColorMapTransform * vec3( SPECULAR_COLORMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_SPECULAR_INTENSITYMAP
	vSpecularIntensityMapUv = ( specularIntensityMapTransform * vec3( SPECULAR_INTENSITYMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_TRANSMISSIONMAP
	vTransmissionMapUv = ( transmissionMapTransform * vec3( TRANSMISSIONMAP_UV, 1 ) ).xy;
#endif
#ifdef USE_THICKNESSMAP
	vThicknessMapUv = ( thicknessMapTransform * vec3( THICKNESSMAP_UV, 1 ) ).xy;
#endif`,zy=`#if defined( USE_ENVMAP ) || defined( DISTANCE ) || defined ( USE_SHADOWMAP ) || defined ( USE_TRANSMISSION ) || NUM_SPOT_LIGHT_COORDS > 0
	vec4 worldPosition = vec4( transformed, 1.0 );
	#ifdef USE_BATCHING
		worldPosition = batchingMatrix * worldPosition;
	#endif
	#ifdef USE_INSTANCING
		worldPosition = instanceMatrix * worldPosition;
	#endif
	worldPosition = modelMatrix * worldPosition;
#endif`;const By=`varying vec2 vUv;
uniform mat3 uvTransform;
void main() {
	vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	gl_Position = vec4( position.xy, 1.0, 1.0 );
}`,ky=`uniform sampler2D t2D;
uniform float backgroundIntensity;
varying vec2 vUv;
void main() {
	vec4 texColor = texture2D( t2D, vUv );
	#ifdef DECODE_VIDEO_TEXTURE
		texColor = vec4( mix( pow( texColor.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), texColor.rgb * 0.0773993808, vec3( lessThanEqual( texColor.rgb, vec3( 0.04045 ) ) ) ), texColor.w );
	#endif
	texColor.rgb *= backgroundIntensity;
	gl_FragColor = texColor;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,Gy=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,Hy=`uniform float backgroundBlurriness;
uniform float backgroundIntensity;
uniform mat3 backgroundRotation;
varying vec3 vWorldDirection;
#include <envmap_common_pars_fragment>
#ifndef ENVMAP_TYPE_PMREM
vec3 cubeDirection( int axis, float side, vec2 uv ) {
	vec3 d = vec3( 2.0 * uv - 1.0, side );
	return axis == 0 ? d.zxy : axis == 1 ? d.yzx : d;
}
vec4 sampleBlurred( vec3 direction ) {
	vec3 a = abs( direction );
	int axis = a.x > a.z && a.x > a.y ? 0 : a.z > a.y ? 2 : 1;
	vec3 d = direction / max( max( a.x, a.y ), a.z );
	float side = d[ axis ];
	vec2 uv = 0.5 * ( axis == 0 ? d.yz : axis == 1 ? d.zx : d.xy ) + 0.5;
	float size = float( textureSize( envMap, 0 ).x );
	vec2 p = uv * size - 0.5;
	vec2 i = floor( p );
	vec2 f = p - i;
	vec2 s1 = ( 1.0 + f * ( 3.0 + f * ( 3.0 - 2.0 * f ) ) ) / 6.0;
	vec2 s0 = 1.0 - s1;
	vec2 q = 1.0 - f;
	vec2 t0 = ( i + 0.5 - q * q * q / ( 6.0 * s0 ) ) / size;
	vec2 t1 = ( i + 1.5 + f * f * f / ( 6.0 * s1 ) ) / size;
	return mix(
		mix( textureCube( envMap, cubeDirection( axis, side, t0 ) ), textureCube( envMap, cubeDirection( axis, side, vec2( t1.x, t0.y ) ) ), s1.x ),
		mix( textureCube( envMap, cubeDirection( axis, side, vec2( t0.x, t1.y ) ) ), textureCube( envMap, cubeDirection( axis, side, t1 ) ), s1.x ),
		s1.y
	);
}
#endif
void main() {
	#ifdef ENVMAP_TYPE_PMREM
		vec4 texColor = textureLod( envMap, backgroundRotation * vWorldDirection, roughnessToMip( backgroundBlurriness ) );
	#else
		vec3 direction = backgroundRotation * vWorldDirection;
		vec4 texColor;
		if ( backgroundBlurriness > 0.0 ) {
			texColor = sampleBlurred( direction );
		} else {
			texColor = textureCube( envMap, direction );
		}
	#endif
	texColor.rgb *= backgroundIntensity;
	gl_FragColor = texColor;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,Vy=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,Wy=`uniform samplerCube tCube;
uniform float tFlip;
uniform float opacity;
varying vec3 vWorldDirection;
void main() {
	vec4 texColor = textureCube( tCube, vec3( tFlip * vWorldDirection.x, vWorldDirection.yz ) );
	gl_FragColor = texColor;
	gl_FragColor.a *= opacity;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,Xy=`#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
varying vec2 vHighPrecisionZW;
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <skinbase_vertex>
	#include <morphinstance_vertex>
	#ifdef USE_DISPLACEMENTMAP
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vHighPrecisionZW = gl_Position.zw;
}`,qy=`#if DEPTH_PACKING == 3200
	uniform float opacity;
#endif
#include <common>
#include <packing>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
varying vec2 vHighPrecisionZW;
void main() {
	vec4 diffuseColor = vec4( 1.0 );
	#include <clipping_planes_fragment>
	#if DEPTH_PACKING == 3200
		diffuseColor.a = opacity;
	#endif
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <logdepthbuf_fragment>
	#ifdef USE_REVERSED_DEPTH_BUFFER
		float fragCoordZ = vHighPrecisionZW[ 0 ] / vHighPrecisionZW[ 1 ];
	#else
		float fragCoordZ = 0.5 * vHighPrecisionZW[ 0 ] / vHighPrecisionZW[ 1 ] + 0.5;
	#endif
	#if DEPTH_PACKING == 3200
		gl_FragColor = vec4( vec3( 1.0 - fragCoordZ ), opacity );
	#elif DEPTH_PACKING == 3201
		gl_FragColor = packDepthToRGBA( fragCoordZ );
	#elif DEPTH_PACKING == 3202
		gl_FragColor = vec4( packDepthToRGB( fragCoordZ ), 1.0 );
	#elif DEPTH_PACKING == 3203
		gl_FragColor = vec4( packDepthToRG( fragCoordZ ), 0.0, 1.0 );
	#endif
}`,Yy=`#define DISTANCE
varying vec3 vWorldPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <skinbase_vertex>
	#include <morphinstance_vertex>
	#ifdef USE_DISPLACEMENTMAP
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <worldpos_vertex>
	#include <clipping_planes_vertex>
	vWorldPosition = worldPosition.xyz;
}`,Zy=`#define DISTANCE
uniform vec3 referencePosition;
uniform float nearDistance;
uniform float farDistance;
varying vec3 vWorldPosition;
#include <common>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( 1.0 );
	#include <clipping_planes_fragment>
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	float dist = length( vWorldPosition - referencePosition );
	dist = ( dist - nearDistance ) / ( farDistance - nearDistance );
	dist = saturate( dist );
	gl_FragColor = vec4( dist, 0.0, 0.0, 1.0 );
}`,Jy=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
}`,Ky=`uniform sampler2D tEquirect;
varying vec3 vWorldDirection;
#include <common>
void main() {
	vec3 direction = normalize( vWorldDirection );
	vec2 sampleUV = equirectUv( direction );
	gl_FragColor = texture2D( tEquirect, sampleUV );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,$y=`uniform float scale;
attribute float lineDistance;
varying float vLineDistance;
#include <common>
#include <uv_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	vLineDistance = scale * lineDistance;
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
}`,Qy=`uniform vec3 diffuse;
uniform float opacity;
uniform float dashSize;
uniform float totalSize;
varying float vLineDistance;
#include <common>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	if ( mod( vLineDistance, totalSize ) > dashSize ) {
		discard;
	}
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,jy=`#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#if defined ( USE_ENVMAP ) || defined ( USE_SKINNING )
		#include <beginnormal_vertex>
		#include <morphnormal_vertex>
		#include <skinbase_vertex>
		#include <skinnormal_vertex>
		#include <defaultnormal_vertex>
	#endif
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <fog_vertex>
}`,eb=`uniform vec3 diffuse;
uniform float opacity;
#ifndef FLAT_SHADED
	varying vec3 vNormal;
#endif
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <fog_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	#ifdef USE_LIGHTMAP
		vec4 lightMapTexel = texture2D( lightMap, vLightMapUv );
		reflectedLight.indirectDiffuse += lightMapTexel.rgb * lightMapIntensity * RECIPROCAL_PI;
	#else
		reflectedLight.indirectDiffuse += vec3( 1.0 );
	#endif
	#include <aomap_fragment>
	reflectedLight.indirectDiffuse *= diffuseColor.rgb;
	vec3 outgoingLight = reflectedLight.indirectDiffuse;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,tb=`#define LAMBERT
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,nb=`#define LAMBERT
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float opacity;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_lambert_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_lambert_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + totalEmissiveRadiance;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,ib=`#define MATCAP
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <color_pars_vertex>
#include <displacementmap_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
	vViewPosition = - mvPosition.xyz;
}`,rb=`#define MATCAP
uniform vec3 diffuse;
uniform float opacity;
uniform sampler2D matcap;
varying vec3 vViewPosition;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <normal_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	vec3 viewDir = normalize( vViewPosition );
	vec3 x = normalize( vec3( viewDir.z, 0.0, - viewDir.x ) );
	vec3 y = cross( viewDir, x );
	vec2 uv = vec2( dot( x, normal ), dot( y, normal ) ) * 0.495 + 0.5;
	#ifdef USE_MATCAP
		vec4 matcapColor = texture2D( matcap, uv );
	#else
		vec4 matcapColor = vec4( vec3( mix( 0.2, 0.8, uv.y ) ), 1.0 );
	#endif
	vec3 outgoingLight = diffuseColor.rgb * matcapColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,sb=`#define NORMAL
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	varying vec3 vViewPosition;
#endif
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	vViewPosition = - mvPosition.xyz;
#endif
}`,ab=`#define NORMAL
uniform float opacity;
#if defined( FLAT_SHADED ) || defined( USE_BUMPMAP ) || defined( USE_NORMALMAP_TANGENTSPACE )
	varying vec3 vViewPosition;
#endif
#include <uv_pars_fragment>
#include <normal_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( 0.0, 0.0, 0.0, opacity );
	#include <clipping_planes_fragment>
	#include <logdepthbuf_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	gl_FragColor = vec4( normalize( normal ) * 0.5 + 0.5, diffuseColor.a );
	#ifdef OPAQUE
		gl_FragColor.a = 1.0;
	#endif
}`,ob=`#define PHONG
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <envmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <envmap_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,lb=`#define PHONG
uniform vec3 diffuse;
uniform vec3 emissive;
uniform vec3 specular;
uniform float shininess;
uniform float opacity;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_phong_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <specularmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <specularmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_phong_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + reflectedLight.directSpecular + reflectedLight.indirectSpecular + totalEmissiveRadiance;
	#include <envmap_fragment>
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,cb=`#define STANDARD
varying vec3 vViewPosition;
#ifdef USE_TRANSMISSION
	varying vec3 vWorldPosition;
#endif
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
#ifdef USE_TRANSMISSION
	vWorldPosition = worldPosition.xyz;
#endif
}`,ub=`#define STANDARD
#ifdef PHYSICAL
	#define IOR
	#define USE_SPECULAR
#endif
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float roughness;
uniform float metalness;
uniform float opacity;
#ifdef IOR
	uniform float ior;
#endif
#ifdef USE_SPECULAR
	uniform float specularIntensity;
	uniform vec3 specularColor;
	#ifdef USE_SPECULAR_COLORMAP
		uniform sampler2D specularColorMap;
	#endif
	#ifdef USE_SPECULAR_INTENSITYMAP
		uniform sampler2D specularIntensityMap;
	#endif
#endif
#ifdef USE_CLEARCOAT
	uniform float clearcoat;
	uniform float clearcoatRoughness;
#endif
#ifdef USE_DIFFUSE_ROUGHNESS
	uniform float diffuseRoughness;
	#ifdef USE_DIFFUSE_ROUGHNESSMAP
		uniform sampler2D diffuseRoughnessMap;
	#endif
#endif
#ifdef USE_DISPERSION
	uniform float dispersion;
#endif
#ifdef USE_RETROREFLECTION
	uniform float retroreflectivity;
#endif
#ifdef USE_IRIDESCENCE
	uniform float iridescence;
	uniform float iridescenceIOR;
	uniform float iridescenceThicknessMinimum;
	uniform float iridescenceThicknessMaximum;
#endif
#ifdef USE_SHEEN
	uniform vec3 sheenColor;
	uniform float sheenRoughness;
	#ifdef USE_SHEEN_COLORMAP
		uniform sampler2D sheenColorMap;
	#endif
	#ifdef USE_SHEEN_ROUGHNESSMAP
		uniform sampler2D sheenRoughnessMap;
	#endif
#endif
#ifdef USE_ANISOTROPY
	uniform vec2 anisotropyVector;
	#ifdef USE_ANISOTROPYMAP
		uniform sampler2D anisotropyMap;
	#endif
#endif
varying vec3 vViewPosition;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <iridescence_fragment>
#include <envmap_common_pars_fragment>
#include <envmap_physical_pars_fragment>
#include <fog_pars_fragment>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_physical_pars_fragment>
#include <transmission_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <clearcoat_pars_fragment>
#include <iridescence_pars_fragment>
#include <roughnessmap_pars_fragment>
#include <metalnessmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <roughnessmap_fragment>
	#include <metalnessmap_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <clearcoat_normal_fragment_begin>
	#include <clearcoat_normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_physical_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 totalDiffuse = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse;
	vec3 totalSpecular = reflectedLight.directSpecular + reflectedLight.indirectSpecular;
	#include <transmission_fragment>
	vec3 outgoingLight = totalDiffuse + totalSpecular + totalEmissiveRadiance;
	#ifdef USE_SHEEN
 
		outgoingLight = outgoingLight + sheenSpecularDirect + sheenSpecularIndirect;
 
 	#endif
	#ifdef USE_CLEARCOAT
		float dotNVcc = saturate( dot( geometryClearcoatNormal, geometryViewDir ) );
		vec3 Fcc = F_Schlick( material.clearcoatF0, material.clearcoatF90, dotNVcc );
		outgoingLight = outgoingLight * ( 1.0 - material.clearcoat * Fcc ) + ( clearcoatSpecularDirect + clearcoatSpecularIndirect ) * material.clearcoat;
	#endif
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,fb=`#define TOON
varying vec3 vViewPosition;
#include <common>
#include <batching_pars_vertex>
#include <uv_pars_vertex>
#include <displacementmap_pars_vertex>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <normal_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <shadowmap_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <normal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <displacementmap_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	vViewPosition = - mvPosition.xyz;
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,hb=`#define TOON
uniform vec3 diffuse;
uniform vec3 emissive;
uniform float opacity;
#include <common>
#include <dithering_pars_fragment>
#include <color_pars_fragment>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <aomap_pars_fragment>
#include <lightmap_pars_fragment>
#include <emissivemap_pars_fragment>
#include <gradientmap_pars_fragment>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <normal_pars_fragment>
#include <lights_toon_pars_fragment>
#include <shadowmap_pars_fragment>
#include <bumpmap_pars_fragment>
#include <normalmap_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	ReflectedLight reflectedLight = ReflectedLight( vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ), vec3( 0.0 ) );
	vec3 totalEmissiveRadiance = emissive;
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <color_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	#include <normal_fragment_begin>
	#include <normal_fragment_maps>
	#include <emissivemap_fragment>
	#include <lights_toon_fragment>
	#include <lights_fragment_begin>
	#include <lights_fragment_maps>
	#include <lights_fragment_end>
	#include <aomap_fragment>
	vec3 outgoingLight = reflectedLight.directDiffuse + reflectedLight.indirectDiffuse + totalEmissiveRadiance;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
	#include <dithering_fragment>
}`,db=`uniform float size;
uniform float scale;
#include <common>
#include <color_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
#ifdef USE_POINTS_UV
	varying vec2 vUv;
	uniform mat3 uvTransform;
#endif
void main() {
	#ifdef USE_POINTS_UV
		vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	#endif
	#include <color_vertex>
	#include <morphinstance_vertex>
	#include <morphcolor_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <project_vertex>
	gl_PointSize = size;
	#ifdef USE_SIZEATTENUATION
		bool isPerspective = isPerspectiveMatrix( projectionMatrix );
		if ( isPerspective ) gl_PointSize *= ( scale / - mvPosition.z );
	#endif
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <worldpos_vertex>
	#include <fog_vertex>
}`,pb=`uniform vec3 diffuse;
uniform float opacity;
#include <common>
#include <color_pars_fragment>
#include <map_particle_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_particle_fragment>
	#include <color_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,mb=`#include <common>
#include <batching_pars_vertex>
#include <fog_pars_vertex>
#include <morphtarget_pars_vertex>
#include <skinning_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <shadowmap_pars_vertex>
void main() {
	#include <batching_vertex>
	#include <beginnormal_vertex>
	#include <morphinstance_vertex>
	#include <morphnormal_vertex>
	#include <skinbase_vertex>
	#include <skinnormal_vertex>
	#include <defaultnormal_vertex>
	#include <begin_vertex>
	#include <morphtarget_vertex>
	#include <skinning_vertex>
	#include <project_vertex>
	#include <logdepthbuf_vertex>
	#include <worldpos_vertex>
	#include <shadowmap_vertex>
	#include <fog_vertex>
}`,vb=`uniform vec3 color;
uniform float opacity;
#include <common>
#include <fog_pars_fragment>
#include <bsdfs>
#include <lights_pars_begin>
#include <logdepthbuf_pars_fragment>
#include <shadowmap_pars_fragment>
#include <shadowmask_pars_fragment>
void main() {
	#include <logdepthbuf_fragment>
	gl_FragColor = vec4( color, opacity * ( 1.0 - getShadowMask() ) );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
	#include <premultiplied_alpha_fragment>
}`,gb=`uniform float rotation;
uniform vec2 center;
#include <common>
#include <uv_pars_vertex>
#include <fog_pars_vertex>
#include <logdepthbuf_pars_vertex>
#include <clipping_planes_pars_vertex>
void main() {
	#include <uv_vertex>
	vec4 mvPosition = modelViewMatrix[ 3 ];
	vec2 scale = vec2( length( modelMatrix[ 0 ].xyz ), length( modelMatrix[ 1 ].xyz ) );
	#ifndef USE_SIZEATTENUATION
		bool isPerspective = isPerspectiveMatrix( projectionMatrix );
		if ( isPerspective ) scale *= - mvPosition.z;
	#endif
	vec2 alignedPosition = ( position.xy - ( center - vec2( 0.5 ) ) ) * scale;
	vec2 rotatedPosition;
	rotatedPosition.x = cos( rotation ) * alignedPosition.x - sin( rotation ) * alignedPosition.y;
	rotatedPosition.y = sin( rotation ) * alignedPosition.x + cos( rotation ) * alignedPosition.y;
	mvPosition.xy += rotatedPosition;
	gl_Position = projectionMatrix * mvPosition;
	#include <logdepthbuf_vertex>
	#include <clipping_planes_vertex>
	#include <fog_vertex>
}`,_b=`uniform vec3 diffuse;
uniform float opacity;
#include <common>
#include <uv_pars_fragment>
#include <map_pars_fragment>
#include <alphamap_pars_fragment>
#include <alphatest_pars_fragment>
#include <alphahash_pars_fragment>
#include <fog_pars_fragment>
#include <logdepthbuf_pars_fragment>
#include <clipping_planes_pars_fragment>
void main() {
	vec4 diffuseColor = vec4( diffuse, opacity );
	#include <clipping_planes_fragment>
	vec3 outgoingLight = vec3( 0.0 );
	#include <logdepthbuf_fragment>
	#include <map_fragment>
	#include <alphamap_fragment>
	#include <alphatest_fragment>
	#include <alphahash_fragment>
	outgoingLight = diffuseColor.rgb;
	#include <opaque_fragment>
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
	#include <fog_fragment>
}`,xt={alphahash_fragment:k1,alphahash_pars_fragment:G1,alphamap_fragment:H1,alphamap_pars_fragment:V1,alphatest_fragment:W1,alphatest_pars_fragment:X1,aomap_fragment:q1,aomap_pars_fragment:Y1,batching_pars_vertex:Z1,batching_vertex:J1,begin_vertex:K1,beginnormal_vertex:$1,bsdfs:Q1,iridescence_fragment:j1,bumpmap_pars_fragment:eS,clipping_planes_fragment:tS,clipping_planes_pars_fragment:nS,clipping_planes_pars_vertex:iS,clipping_planes_vertex:rS,color_fragment:sS,color_pars_fragment:aS,color_pars_vertex:oS,color_vertex:lS,common:cS,defaultnormal_vertex:uS,displacementmap_pars_vertex:fS,displacementmap_vertex:hS,emissivemap_fragment:dS,emissivemap_pars_fragment:pS,colorspace_fragment:mS,colorspace_pars_fragment:vS,envmap_fragment:gS,envmap_common_pars_fragment:_S,envmap_pars_fragment:xS,envmap_pars_vertex:MS,envmap_physical_pars_fragment:LS,envmap_vertex:SS,fog_vertex:yS,fog_pars_vertex:bS,fog_fragment:wS,fog_pars_fragment:ES,gradientmap_pars_fragment:TS,lightmap_pars_fragment:AS,lights_lambert_fragment:RS,lights_lambert_pars_fragment:CS,lights_pars_begin:PS,lights_toon_fragment:IS,lights_toon_pars_fragment:NS,lights_phong_fragment:DS,lights_phong_pars_fragment:US,lights_physical_fragment:FS,lights_physical_pars_fragment:OS,lights_fragment_begin:zS,lights_fragment_maps:BS,lights_fragment_end:kS,lightprobes_pars_fragment:GS,logdepthbuf_fragment:HS,logdepthbuf_pars_fragment:VS,logdepthbuf_pars_vertex:WS,logdepthbuf_vertex:XS,map_fragment:qS,map_pars_fragment:YS,map_particle_fragment:ZS,map_particle_pars_fragment:JS,metalnessmap_fragment:KS,metalnessmap_pars_fragment:$S,morphinstance_vertex:QS,morphcolor_vertex:jS,morphnormal_vertex:ey,morphtarget_pars_vertex:ty,morphtarget_vertex:ny,normal_fragment_begin:iy,normal_fragment_maps:ry,normal_pars_fragment:sy,normal_pars_vertex:ay,normal_vertex:oy,normalmap_pars_fragment:ly,clearcoat_normal_fragment_begin:cy,clearcoat_normal_fragment_maps:uy,clearcoat_pars_fragment:fy,iridescence_pars_fragment:hy,opaque_fragment:dy,packing:py,premultiplied_alpha_fragment:my,project_vertex:vy,dithering_fragment:gy,dithering_pars_fragment:_y,roughnessmap_fragment:xy,roughnessmap_pars_fragment:My,shadowmap_pars_fragment:Sy,shadowmap_pars_vertex:yy,shadowmap_vertex:by,shadowmask_pars_fragment:wy,skinbase_vertex:Ey,skinning_pars_vertex:Ty,skinning_vertex:Ay,skinnormal_vertex:Ry,specularmap_fragment:Cy,specularmap_pars_fragment:Py,tonemapping_fragment:Ly,tonemapping_pars_fragment:Iy,transmission_fragment:Ny,transmission_pars_fragment:Dy,uv_pars_fragment:Uy,uv_pars_vertex:Fy,uv_vertex:Oy,worldpos_vertex:zy,background_vert:By,background_frag:ky,backgroundCube_vert:Gy,backgroundCube_frag:Hy,cube_vert:Vy,cube_frag:Wy,depth_vert:Xy,depth_frag:qy,distance_vert:Yy,distance_frag:Zy,equirect_vert:Jy,equirect_frag:Ky,linedashed_vert:$y,linedashed_frag:Qy,meshbasic_vert:jy,meshbasic_frag:eb,meshlambert_vert:tb,meshlambert_frag:nb,meshmatcap_vert:ib,meshmatcap_frag:rb,meshnormal_vert:sb,meshnormal_frag:ab,meshphong_vert:ob,meshphong_frag:lb,meshphysical_vert:cb,meshphysical_frag:ub,meshtoon_vert:fb,meshtoon_frag:hb,points_vert:db,points_frag:pb,shadow_vert:mb,shadow_frag:vb,sprite_vert:gb,sprite_frag:_b};class jf extends Zi{constructor(e=1,t={}){super(e,e,t),this.isWebGLCubeRenderTarget=!0;const i={width:e,height:e,depth:1},r=[i,i,i,i,i,i];this.texture=new Gm(r),this._setTextureOptions(t),this.texture.isRenderTargetTexture=!0}fromEquirectangularTexture(e,t){this.texture.type=t.type,this.texture.colorSpace=t.colorSpace,this.texture.generateMipmaps=t.generateMipmaps,this.texture.minFilter=t.minFilter,this.texture.magFilter=t.magFilter;const i={uniforms:{tEquirect:{value:null}},vertexShader:`

				varying vec3 vWorldDirection;

				vec3 transformDirection( in vec3 dir, in mat4 matrix ) {

					return normalize( ( matrix * vec4( dir, 0.0 ) ).xyz );

				}

				void main() {

					vWorldDirection = transformDirection( position, modelMatrix );

					#include <begin_vertex>
					#include <project_vertex>

				}
			`,fragmentShader:`

				uniform sampler2D tEquirect;

				varying vec3 vWorldDirection;

				#include <common>

				void main() {

					vec3 direction = normalize( vWorldDirection );

					vec2 sampleUV = equirectUv( direction );

					gl_FragColor = texture2D( tEquirect, sampleUV );

				}
			`},r=new On(5,5,5),s=new Ui({name:"CubemapFromEquirect",uniforms:da(i.uniforms),vertexShader:i.vertexShader,fragmentShader:i.fragmentShader,side:Bn,blending:js});s.uniforms.tEquirect.value=t;const a=new xn(r,s),o=t.minFilter;return t.minFilter===ca&&(t.minFilter=Wn),new Qf(1,10,this).update(e,a),t.minFilter=o,a.geometry.dispose(),a.material.dispose(),this}clear(e,t=!0,i=!0,r=!0){const s=e.getRenderTarget();for(let a=0;a<6;a++)e.setRenderTarget(this,a),e.clear(t,i,r);e.setRenderTarget(s)}}class iv{constructor(e,t){this._renderer=e,this._name=t,this._cubeCamera=new Qf(1,10,null),this._boxMesh=new xn(new On(5,5,5),null),this._cubemapMaterial=null,this._equirectMaterial=null}fromTexture(e,t){let i;return e.mapping===qr||e.mapping===Ss?(this._cubemapMaterial===null&&(this._cubemapMaterial=wd(this._name)),i=this._cubemapMaterial,i.uniforms.flipEnvMap.value=e.isRenderTargetTexture===!1?-1:1):(this._equirectMaterial===null&&(this._equirectMaterial=bd(this._name)),i=this._equirectMaterial),i.uniforms.envMap.value=e,this.render(t,0,i),t}render(e,t,i){const r=this._boxMesh,s=this._cubeCamera;r.material=i,s.renderTarget=e,s.activeMipmapLevel=t;const a=e.width>>t;e.viewport.set(0,0,a,a),s.update(this._renderer,r),e.viewport.set(0,0,e.width,e.height)}compileCubemapShader(){this._cubemapMaterial===null&&(this._cubemapMaterial=wd(this._name),this._compileMaterial(this._cubemapMaterial))}compileEquirectangularShader(){this._equirectMaterial===null&&(this._equirectMaterial=bd(this._name),this._compileMaterial(this._equirectMaterial))}dispose(){this._cubemapMaterial!==null&&this._cubemapMaterial.dispose(),this._equirectMaterial!==null&&this._equirectMaterial.dispose(),this._boxMesh.geometry.dispose()}_compileMaterial(e){this._boxMesh.material=e,this._renderer.compile(this._boxMesh,this._cubeCamera.children[0])}}function Xl(n,e,t){return new jf(n,{minFilter:ca,generateMipmaps:e,type:er,colorSpace:zl,depthBuffer:t})}function Ea(n,e,t){return new Ui({name:n,uniforms:e,vertexShader:xt.cube_vert,fragmentShader:t,side:Bn,blending:js,depthTest:!1,depthWrite:!1})}function bd(n){return Ea(n+"EquirectangularToCubemap",{envMap:{value:null}},`

		varying vec3 vWorldDirection;

		uniform sampler2D envMap;

		#include <common>

		void main() {

			// Average four subpixel samples to preserve small, bright features.
			vec3 direction = normalize( vWorldDirection );
			vec3 dx = dFdx( direction ) * 0.25;
			vec3 dy = dFdy( direction ) * 0.25;

			vec3 color = textureLod( envMap, equirectUv( normalize( direction - dx - dy ) ), 0.0 ).rgb;
			color += textureLod( envMap, equirectUv( normalize( direction + dx - dy ) ), 0.0 ).rgb;
			color += textureLod( envMap, equirectUv( normalize( direction - dx + dy ) ), 0.0 ).rgb;
			color += textureLod( envMap, equirectUv( normalize( direction + dx + dy ) ), 0.0 ).rgb;
			gl_FragColor = vec4( color * 0.25, 1.0 );

		}
	`)}function wd(n){return Ea(n+"CubemapToCubemap",{envMap:{value:null},flipEnvMap:{value:-1}},`

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float flipEnvMap;

		void main() {

			gl_FragColor = vec4( textureLod( envMap, vec3( flipEnvMap * vWorldDirection.x, vWorldDirection.yz ), 0.0 ).rgb, 1.0 );

		}
	`)}const xb=256,Ed=256,Mb=512;class Sb{constructor(e){this._cubeMapGenerator=new iv(e,"BackgroundBlur"),this._sourceTarget=null,this._blurMaterial=null}fromTexture(e,t,i=null){const r=t*9-1,s=(r<0?Math.max(r+1,0):Math.pow(2,r))/64,a=Math.min(Math.max(Qu(6/s),16),xb),o=Math.min(2*a,Ed),l=2/o,c=2/a,u=Math.max(Math.sqrt(Math.max(s*s-c*c/3-l*l/6,0)),.25*c);i!==null&&i.width!==a&&(i.dispose(),i=null),i===null&&(i=Xl(a,!1,!1),i.texture.minFilter=Wn);const f=this._getSourceTarget(e);this._blurMaterial===null&&(this._blurMaterial=yb());const h=this._blurMaterial.uniforms;return h.envMap.value=f.texture,h.falloff.value=-.5/(u*u),h.level.value=Math.log2(f.width/o),h.sourceSize.value=o,h.radius.value=a>16?Math.ceil(4*u/l):0,this._cubeMapGenerator.render(i,0,this._blurMaterial),i}dispose(){this._sourceTarget!==null&&this._sourceTarget.dispose(),this._blurMaterial!==null&&this._blurMaterial.dispose(),this._cubeMapGenerator.dispose()}_getSourceTarget(e){const t=e.image,r=e.mapping===qr||e.mapping===Ss?t[0].width||t[0].image.width:t.width/8,s=Math.min(Math.max(Qu(r),Ed),Mb);return this._sourceTarget!==null&&this._sourceTarget.width!==s&&(this._sourceTarget.dispose(),this._sourceTarget=null),this._sourceTarget===null&&(this._sourceTarget=Xl(s,!0,!1)),this._cubeMapGenerator.fromTexture(e,this._sourceTarget),this._sourceTarget}}function yb(){return Ea("BackgroundBlur",{envMap:{value:null},falloff:{value:0},level:{value:0},sourceSize:{value:0},radius:{value:0}},`

		#include <common>

		uniform samplerCube envMap;
		uniform float falloff;
		uniform float level;
		uniform int sourceSize;
		uniform int radius;

		varying vec3 vWorldDirection;

		// The texels of a cube map get smaller towards the edges of a face.
		// Taps read a coarser level there, so that they do not skip texels.
		vec3 sampleSource( vec3 tap ) {

			vec3 a = abs( tap );

			float m = max( a.x, max( a.y, a.z ) );

			return textureLod( envMap, tap, m < 1.0 ? level - 2.0 * log2( m ) : level ).rgb;

		}

		void main() {

			vec3 direction = normalize( vWorldDirection );
			float spacing = 2.0 / float( sourceSize );
			vec3 color = vec3( 0.0 );
			float weightSum = 0.0;

			if ( radius > 0 ) {

				vec3 up = abs( direction.z ) < 0.999 ? vec3( 0.0, 0.0, 1.0 ) : vec3( 1.0, 0.0, 0.0 );
				vec3 tangent = normalize( cross( up, direction ) );
				vec3 bitangent = cross( direction, tangent );

				// Weight tangent-plane taps by angular Gaussian and solid angle.
				// Uniform bounds prevent loop unrolling.
				int radius2 = radius * radius;

				for ( int i = - radius; i <= radius; i ++ ) {

					int jMax = int( sqrt( float( radius2 - i * i ) + 0.5 ) );
					float ox = float( i ) * spacing;
					vec3 row = direction + ox * tangent;

					for ( int j = 0; j <= jMax; j ++ ) {

						float oy = float( j ) * spacing;
						float r2 = ox * ox + oy * oy;
						float theta = atan( sqrt( r2 ) );
						float invR = inversesqrt( 1.0 + r2 );
						float weight = exp( falloff * theta * theta ) * invR * invR * invR;
						vec3 dy = oy * bitangent;

						color += weight * sampleSource( row + dy );
						weightSum += weight;

						// Mirrored taps share Gaussian and solid angle weights.
						if ( j > 0 ) {

							color += weight * sampleSource( row - dy );
							weightSum += weight;

						}

					}

				}

			} else {

				// Wide blurs pair every texel of the source with its antipode.
				for ( int axis = 0; axis < 3; axis ++ ) {

					for ( int y = 0; y < sourceSize; y ++ ) {

						for ( int x = 0; x < sourceSize; x ++ ) {

							vec2 st = ( vec2( float( x ), float( y ) ) + 0.5 ) * spacing - 1.0;

							vec3 d = axis == 0 ? vec3( 1.0, st ) : axis == 1 ? vec3( st.x, 1.0, st.y ) : vec3( st, 1.0 );
							float r2 = dot( d, d );
							float solidAngle = inversesqrt( r2 * r2 * r2 );
							float theta = acos( clamp( dot( direction, d * inversesqrt( r2 ) ), - 1.0, 1.0 ) );
							float weight = exp( falloff * theta * theta ) * solidAngle;

							color += weight * textureLod( envMap, d, level ).rgb;
							weightSum += weight;

							theta = PI - theta;
							weight = exp( falloff * theta * theta ) * solidAngle;

							color += weight * textureLod( envMap, - d, level ).rgb;
							weightSum += weight;

						}

					}

				}

			}

			gl_FragColor = vec4( color / weightSum, 1.0 );

		}
	`)}const Ze={common:{diffuse:{value:new bt(16777215)},opacity:{value:1},map:{value:null},mapTransform:{value:new mt},alphaMap:{value:null},alphaMapTransform:{value:new mt},alphaTest:{value:0}},specularmap:{specularMap:{value:null},specularMapTransform:{value:new mt}},envmap:{envMap:{value:null},envMapRotation:{value:new mt},reflectivity:{value:1},ior:{value:1.5},refractionRatio:{value:.98},dfgLUT:{value:null}},aomap:{aoMap:{value:null},aoMapIntensity:{value:1},aoMapTransform:{value:new mt}},lightmap:{lightMap:{value:null},lightMapIntensity:{value:1},lightMapTransform:{value:new mt}},bumpmap:{bumpMap:{value:null},bumpMapTransform:{value:new mt},bumpScale:{value:1}},normalmap:{normalMap:{value:null},normalMapTransform:{value:new mt},normalScale:{value:new Ge(1,1)}},displacementmap:{displacementMap:{value:null},displacementMapTransform:{value:new mt},displacementScale:{value:1},displacementBias:{value:0}},emissivemap:{emissiveMap:{value:null},emissiveMapTransform:{value:new mt}},metalnessmap:{metalnessMap:{value:null},metalnessMapTransform:{value:new mt}},roughnessmap:{roughnessMap:{value:null},roughnessMapTransform:{value:new mt}},gradientmap:{gradientMap:{value:null}},fog:{fogDensity:{value:25e-5},fogNear:{value:1},fogFar:{value:2e3},fogColor:{value:new bt(16777215)}},lights:{ambientLightColor:{value:[]},sunLights:{value:[],properties:{direction:{},color:{}}},sunLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},sunShadowMatrix:{value:[]},sunShadowCascade:{value:[]},directionalLights:{value:[],properties:{direction:{},color:{}}},directionalLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},directionalShadowMatrix:{value:[]},spotLights:{value:[],properties:{color:{},position:{},direction:{},distance:{},coneCos:{},penumbraCos:{},decay:{}}},spotLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},spotLightMap:{value:[]},spotLightMatrix:{value:[]},pointLights:{value:[],properties:{color:{},position:{},decay:{},distance:{}}},pointLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{},shadowCameraNear:{},shadowCameraFar:{}}},pointShadowMatrix:{value:[]},hemisphereLights:{value:[],properties:{direction:{},skyColor:{},groundColor:{}}},rectAreaLights:{value:[],properties:{color:{},position:{},width:{},height:{}}},ltc_1:{value:null},ltc_2:{value:null},probesSH:{value:[]},probesMin:{value:[]},probesMax:{value:[]},probesResolution:{value:[]},probesIntensity:{value:[]}},points:{diffuse:{value:new bt(16777215)},opacity:{value:1},size:{value:1},scale:{value:1},map:{value:null},alphaMap:{value:null},alphaMapTransform:{value:new mt},alphaTest:{value:0},uvTransform:{value:new mt}},sprite:{diffuse:{value:new bt(16777215)},opacity:{value:1},center:{value:new Ge(.5,.5)},rotation:{value:0},map:{value:null},mapTransform:{value:new mt},alphaMap:{value:null},alphaMapTransform:{value:new mt},alphaTest:{value:0}}},Hi={basic:{uniforms:Un([Ze.common,Ze.specularmap,Ze.envmap,Ze.aomap,Ze.lightmap,Ze.fog]),vertexShader:xt.meshbasic_vert,fragmentShader:xt.meshbasic_frag},lambert:{uniforms:Un([Ze.common,Ze.specularmap,Ze.envmap,Ze.aomap,Ze.lightmap,Ze.emissivemap,Ze.bumpmap,Ze.normalmap,Ze.displacementmap,Ze.fog,Ze.lights,{emissive:{value:new bt(0)},envMapIntensity:{value:1}}]),vertexShader:xt.meshlambert_vert,fragmentShader:xt.meshlambert_frag},phong:{uniforms:Un([Ze.common,Ze.specularmap,Ze.envmap,Ze.aomap,Ze.lightmap,Ze.emissivemap,Ze.bumpmap,Ze.normalmap,Ze.displacementmap,Ze.fog,Ze.lights,{emissive:{value:new bt(0)},specular:{value:new bt(1118481)},shininess:{value:30},envMapIntensity:{value:1}}]),vertexShader:xt.meshphong_vert,fragmentShader:xt.meshphong_frag},standard:{uniforms:Un([Ze.common,Ze.envmap,Ze.aomap,Ze.lightmap,Ze.emissivemap,Ze.bumpmap,Ze.normalmap,Ze.displacementmap,Ze.roughnessmap,Ze.metalnessmap,Ze.fog,Ze.lights,{emissive:{value:new bt(0)},roughness:{value:1},metalness:{value:0},envMapIntensity:{value:1}}]),vertexShader:xt.meshphysical_vert,fragmentShader:xt.meshphysical_frag},toon:{uniforms:Un([Ze.common,Ze.aomap,Ze.lightmap,Ze.emissivemap,Ze.bumpmap,Ze.normalmap,Ze.displacementmap,Ze.gradientmap,Ze.fog,Ze.lights,{emissive:{value:new bt(0)}}]),vertexShader:xt.meshtoon_vert,fragmentShader:xt.meshtoon_frag},matcap:{uniforms:Un([Ze.common,Ze.bumpmap,Ze.normalmap,Ze.displacementmap,Ze.fog,{matcap:{value:null}}]),vertexShader:xt.meshmatcap_vert,fragmentShader:xt.meshmatcap_frag},points:{uniforms:Un([Ze.points,Ze.fog]),vertexShader:xt.points_vert,fragmentShader:xt.points_frag},dashed:{uniforms:Un([Ze.common,Ze.fog,{scale:{value:1},dashSize:{value:1},totalSize:{value:2}}]),vertexShader:xt.linedashed_vert,fragmentShader:xt.linedashed_frag},depth:{uniforms:Un([Ze.common,Ze.displacementmap]),vertexShader:xt.depth_vert,fragmentShader:xt.depth_frag},normal:{uniforms:Un([Ze.common,Ze.bumpmap,Ze.normalmap,Ze.displacementmap,{opacity:{value:1}}]),vertexShader:xt.meshnormal_vert,fragmentShader:xt.meshnormal_frag},sprite:{uniforms:Un([Ze.sprite,Ze.fog]),vertexShader:xt.sprite_vert,fragmentShader:xt.sprite_frag},background:{uniforms:{uvTransform:{value:new mt},t2D:{value:null},backgroundIntensity:{value:1}},vertexShader:xt.background_vert,fragmentShader:xt.background_frag},backgroundCube:{uniforms:{envMap:{value:null},backgroundBlurriness:{value:0},backgroundIntensity:{value:1},backgroundRotation:{value:new mt}},vertexShader:xt.backgroundCube_vert,fragmentShader:xt.backgroundCube_frag},cube:{uniforms:{tCube:{value:null},tFlip:{value:-1},opacity:{value:1}},vertexShader:xt.cube_vert,fragmentShader:xt.cube_frag},equirect:{uniforms:{tEquirect:{value:null}},vertexShader:xt.equirect_vert,fragmentShader:xt.equirect_frag},distance:{uniforms:Un([Ze.common,Ze.displacementmap,{referencePosition:{value:new K},nearDistance:{value:1},farDistance:{value:1e3}}]),vertexShader:xt.distance_vert,fragmentShader:xt.distance_frag},shadow:{uniforms:Un([Ze.lights,Ze.fog,{color:{value:new bt(0)},opacity:{value:1}}]),vertexShader:xt.shadow_vert,fragmentShader:xt.shadow_frag}};Hi.physical={uniforms:Un([Hi.standard.uniforms,{clearcoat:{value:0},clearcoatMap:{value:null},clearcoatMapTransform:{value:new mt},clearcoatNormalMap:{value:null},clearcoatNormalMapTransform:{value:new mt},clearcoatNormalScale:{value:new Ge(1,1)},clearcoatRoughness:{value:0},clearcoatRoughnessMap:{value:null},clearcoatRoughnessMapTransform:{value:new mt},diffuseRoughness:{value:0},diffuseRoughnessMap:{value:null},diffuseRoughnessMapTransform:{value:new mt},dispersion:{value:0},retroreflectivity:{value:0},iridescence:{value:0},iridescenceMap:{value:null},iridescenceMapTransform:{value:new mt},iridescenceIOR:{value:1.3},iridescenceThicknessMinimum:{value:100},iridescenceThicknessMaximum:{value:400},iridescenceThicknessMap:{value:null},iridescenceThicknessMapTransform:{value:new mt},sheen:{value:0},sheenColor:{value:new bt(0)},sheenColorMap:{value:null},sheenColorMapTransform:{value:new mt},sheenRoughness:{value:1},sheenRoughnessMap:{value:null},sheenRoughnessMapTransform:{value:new mt},transmission:{value:0},transmissionMap:{value:null},transmissionMapTransform:{value:new mt},transmissionSamplerSize:{value:new Ge},transmissionSamplerMap:{value:null},thickness:{value:0},thicknessMap:{value:null},thicknessMapTransform:{value:new mt},attenuationDistance:{value:0},attenuationColor:{value:new bt(0)},specularColor:{value:new bt(1,1,1)},specularColorMap:{value:null},specularColorMapTransform:{value:new mt},specularIntensity:{value:1},specularIntensityMap:{value:null},specularIntensityMapTransform:{value:new mt},anisotropyVector:{value:new Ge},anisotropyMap:{value:null},anisotropyMapTransform:{value:new mt}}]),vertexShader:xt.meshphysical_vert,fragmentShader:xt.meshphysical_frag};const ul={r:0,b:0,g:0},bb=new Ft,rv=new mt;rv.set(-1,0,0,0,1,0,0,0,1);function wb(n,e,t,i,r,s){const a=new bt(0);let o=r===!0?0:1,l,c,u=null,f=0,h=null,d=new WeakMap,g=null;function x(R){let w=R.isScene===!0?R.background:null;if(w&&w.isTexture){const _=w.mapping;(_===qr||_===Ss||_===gl||_===_l)&&R.backgroundBlurriness>0&&w.isPMREMTexture===!1?w=m(R):w=e.get(w)}return w}function m(R){const w=R.background;let _=d.get(R);_===void 0&&(_={texture:null,version:0,blurriness:0,renderTarget:null,onTextureDispose:function(){_.texture.removeEventListener("dispose",_.onTextureDispose),_.texture=null,_.renderTarget.dispose(),_.renderTarget=null}},d.set(R,_));const b=R.backgroundBlurriness;if(_.texture!==w||_.version!==w.pmremVersion||_.blurriness!==b){const U=w.image;if(!(U&&(w.isCubeTexture===!0?U.length===6&&U.includes(void 0)===!1:U.height>0)))return null;g===null&&(g=new Sb(n)),_.renderTarget=g.fromTexture(w,b,_.renderTarget),_.texture!==w&&(_.texture!==null&&_.texture.removeEventListener("dispose",_.onTextureDispose),w.addEventListener("dispose",_.onTextureDispose),_.texture=w),_.version=w.pmremVersion,_.blurriness=b}return _.renderTarget.texture}function v(R){let w=!1;const _=x(R);_===null?E(a,o):_&&_.isColor&&(E(_,1),w=!0);const b=n.xr.getEnvironmentBlendMode();b==="additive"?t.buffers.color.setClear(0,0,0,1,s):b==="alpha-blend"&&t.buffers.color.setClear(0,0,0,0,s),(n.autoClear||w)&&(t.buffers.depth.setTest(!0),t.buffers.depth.setMask(!0),t.buffers.color.setMask(!0),n.clear(n.autoClearColor,n.autoClearDepth,n.autoClearStencil))}function M(R,w){const _=x(w);_&&_.isCubeTexture?(c===void 0&&(c=new xn(new On(1,1,1),new Ui({name:"BackgroundCubeMaterial",uniforms:da(Hi.backgroundCube.uniforms),vertexShader:Hi.backgroundCube.vertexShader,fragmentShader:Hi.backgroundCube.fragmentShader,side:Bn,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),c.geometry.deleteAttribute("normal"),c.geometry.deleteAttribute("uv"),c.onBeforeRender=function(b,U,C){this.matrixWorld.copyPosition(C.matrixWorld)},Object.defineProperty(c.material,"envMap",{get:function(){return this.uniforms.envMap.value}}),i.update(c)),c.material.uniforms.envMap.value=_,c.material.uniforms.backgroundBlurriness.value=w.backgroundBlurriness,c.material.uniforms.backgroundIntensity.value=w.backgroundIntensity,c.material.uniforms.backgroundRotation.value.setFromMatrix4(bb.makeRotationFromEuler(w.backgroundRotation)).transpose(),_.isRenderTargetTexture===!1&&c.material.uniforms.backgroundRotation.value.premultiply(rv),c.material.toneMapped=Tt.getTransfer(_.colorSpace)!==Ot,(u!==_||f!==_.version||h!==n.toneMapping)&&(c.material.needsUpdate=!0,u=_,f=_.version,h=n.toneMapping),c.layers.enableAll(),R.unshift(c,c.geometry,c.material,0,0,null)):_&&_.isTexture&&(l===void 0&&(l=new xn(new ps(2,2),new Ui({name:"BackgroundMaterial",uniforms:da(Hi.background.uniforms),vertexShader:Hi.background.vertexShader,fragmentShader:Hi.background.fragmentShader,side:Ms,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),l.geometry.deleteAttribute("normal"),Object.defineProperty(l.material,"map",{get:function(){return this.uniforms.t2D.value}}),i.update(l)),l.material.uniforms.t2D.value=_,l.material.uniforms.backgroundIntensity.value=w.backgroundIntensity,l.material.toneMapped=Tt.getTransfer(_.colorSpace)!==Ot,_.matrixAutoUpdate===!0&&_.updateMatrix(),l.material.uniforms.uvTransform.value.copy(_.matrix),(u!==_||f!==_.version||h!==n.toneMapping)&&(l.material.needsUpdate=!0,u=_,f=_.version,h=n.toneMapping),l.layers.enableAll(),R.unshift(l,l.geometry,l.material,0,0,null))}function E(R,w){R.getRGB(ul,Qm(n)),t.buffers.color.setClear(ul.r,ul.g,ul.b,w,s)}function S(){c!==void 0&&(c.geometry.dispose(),c.material.dispose(),c=void 0),l!==void 0&&(l.geometry.dispose(),l.material.dispose(),l=void 0),d=new WeakMap,g!==null&&(g.dispose(),g=null)}return{getClearColor:function(){return a},setClearColor:function(R,w=1){a.set(R),o=w,E(a,o)},getClearAlpha:function(){return o},setClearAlpha:function(R){o=R,E(a,o)},render:v,addToRenderList:M,dispose:S}}function Eb(n,e){const t=n.getParameter(n.MAX_VERTEX_ATTRIBS),i={},r=h(null);let s=r,a=!1;function o(I,z,D,G,k){let se=!1;const H=f(I,G,D,z);s!==H&&(s=H,c(s.object)),se=d(I,G,D,k),se&&g(I,G,D,k),k!==null&&e.update(k,n.ELEMENT_ARRAY_BUFFER),(se||a)&&(a=!1,S(I,z,D,G),k!==null&&n.bindBuffer(n.ELEMENT_ARRAY_BUFFER,e.get(k).buffer))}function l(){return n.createVertexArray()}function c(I){return n.bindVertexArray(I)}function u(I){return n.deleteVertexArray(I)}function f(I,z,D,G){const k=G.wireframe===!0;let se=i[z.id];se===void 0&&(se={},i[z.id]=se);const H=I.isInstancedMesh===!0?I.id:0;let ne=se[H];ne===void 0&&(ne={},se[H]=ne);let j=ne[D.id];j===void 0&&(j={},ne[D.id]=j);let fe=j[k];return fe===void 0&&(fe=h(l()),j[k]=fe),fe}function h(I){const z=[],D=[],G=[];for(let k=0;k<t;k++)z[k]=0,D[k]=0,G[k]=0;return{geometry:null,program:null,wireframe:!1,newAttributes:z,enabledAttributes:D,attributeDivisors:G,object:I,attributes:{},index:null}}function d(I,z,D,G){const k=s.attributes,se=z.attributes;let H=0;const ne=D.getAttributes();for(const j in ne)if(ne[j].location>=0){const ie=k[j];let _e=se[j];if(_e===void 0&&(j==="instanceMatrix"&&I.instanceMatrix&&(_e=I.instanceMatrix),j==="instanceColor"&&I.instanceColor&&(_e=I.instanceColor)),ie===void 0||ie.attribute!==_e||_e&&ie.data!==_e.data)return!0;H++}return s.attributesNum!==H||s.index!==G}function g(I,z,D,G){const k={},se=z.attributes;let H=0;const ne=D.getAttributes();for(const j in ne)if(ne[j].location>=0){let ie=se[j];ie===void 0&&(j==="instanceMatrix"&&I.instanceMatrix&&(ie=I.instanceMatrix),j==="instanceColor"&&I.instanceColor&&(ie=I.instanceColor));const _e={};_e.attribute=ie,ie&&ie.data&&(_e.data=ie.data),k[j]=_e,H++}s.attributes=k,s.attributesNum=H,s.index=G}function x(){const I=s.newAttributes;for(let z=0,D=I.length;z<D;z++)I[z]=0}function m(I){v(I,0)}function v(I,z){const D=s.newAttributes,G=s.enabledAttributes,k=s.attributeDivisors;D[I]=1,G[I]===0&&(n.enableVertexAttribArray(I),G[I]=1),k[I]!==z&&(n.vertexAttribDivisor(I,z),k[I]=z)}function M(){const I=s.newAttributes,z=s.enabledAttributes;for(let D=0,G=z.length;D<G;D++)z[D]!==I[D]&&(n.disableVertexAttribArray(D),z[D]=0)}function E(I,z,D,G,k,se,H){H===!0?n.vertexAttribIPointer(I,z,D,k,se):n.vertexAttribPointer(I,z,D,G,k,se)}function S(I,z,D,G){x();const k=G.attributes,se=D.getAttributes(),H=z.defaultAttributeValues;for(const ne in se){const j=se[ne];if(j.location>=0){let fe=k[ne];if(fe===void 0&&(ne==="instanceMatrix"&&I.instanceMatrix&&(fe=I.instanceMatrix),ne==="instanceColor"&&I.instanceColor&&(fe=I.instanceColor)),fe!==void 0){const ie=fe.normalized,_e=fe.itemSize,Se=e.get(fe);if(Se===void 0)continue;const O=Se.buffer,re=Se.type,ge=Se.bytesPerElement,xe=re===n.INT||re===n.UNSIGNED_INT||fe.gpuType===Of;if(fe.isInterleavedBufferAttribute){const W=fe.data,V=W.isInterleavedBuffer===!0?W.stride:W.itemSize,J=fe.offset;if(W.isInstancedInterleavedBuffer||W.isInstancedBufferAttribute){for(let q=0;q<j.locationSize;q++)v(j.location+q,W.meshPerAttribute);I.isInstancedMesh!==!0&&G._maxInstanceCount===void 0&&(G._maxInstanceCount=W.meshPerAttribute*W.count)}else for(let q=0;q<j.locationSize;q++)m(j.location+q);n.bindBuffer(n.ARRAY_BUFFER,O);for(let q=0;q<j.locationSize;q++)E(j.location+q,_e/j.locationSize,re,ie,V*ge,(J+_e/j.locationSize*q)*ge,xe)}else{if(fe.isInstancedBufferAttribute){for(let W=0;W<j.locationSize;W++)v(j.location+W,fe.meshPerAttribute);I.isInstancedMesh!==!0&&G._maxInstanceCount===void 0&&(G._maxInstanceCount=fe.meshPerAttribute*fe.count)}else for(let W=0;W<j.locationSize;W++)m(j.location+W);n.bindBuffer(n.ARRAY_BUFFER,O);for(let W=0;W<j.locationSize;W++)E(j.location+W,_e/j.locationSize,re,ie,_e*ge,_e/j.locationSize*W*ge,xe)}}else if(H!==void 0){const ie=H[ne];if(ie!==void 0)switch(ie.length){case 2:n.vertexAttrib2fv(j.location,ie);break;case 3:n.vertexAttrib3fv(j.location,ie);break;case 4:n.vertexAttrib4fv(j.location,ie);break;default:n.vertexAttrib1fv(j.location,ie)}}}}M()}function R(){U();for(const I in i){const z=i[I];for(const D in z){const G=z[D];for(const k in G){const se=G[k];for(const H in se)u(se[H].object),delete se[H];delete G[k]}}delete i[I]}}function w(I){if(i[I.id]===void 0)return;const z=i[I.id];for(const D in z){const G=z[D];for(const k in G){const se=G[k];for(const H in se)u(se[H].object),delete se[H];delete G[k]}}delete i[I.id]}function _(I){for(const z in i){const D=i[z];for(const G in D){const k=D[G];if(k[I.id]===void 0)continue;const se=k[I.id];for(const H in se)u(se[H].object),delete se[H];delete k[I.id]}}}function b(I){for(const z in i){const D=i[z],G=I.isInstancedMesh===!0?I.id:0,k=D[G];if(k!==void 0){for(const se in k){const H=k[se];for(const ne in H)u(H[ne].object),delete H[ne];delete k[se]}delete D[G],Object.keys(D).length===0&&delete i[z]}}}function U(){C(),a=!0,s!==r&&(s=r,c(s.object))}function C(){r.geometry=null,r.program=null,r.wireframe=!1}return{setup:o,reset:U,resetDefaultState:C,dispose:R,releaseStatesOfGeometry:w,releaseStatesOfObject:b,releaseStatesOfProgram:_,initAttributes:x,enableAttribute:m,disableUnusedAttributes:M}}function Tb(n,e,t){let i;function r(l){i=l}function s(l,c){n.drawArrays(i,l,c),t.update(c,i,1)}function a(l,c,u){u!==0&&(n.drawArraysInstanced(i,l,c,u),t.update(c,i,u))}function o(l,c,u){if(u===0)return;e.get("WEBGL_multi_draw").multiDrawArraysWEBGL(i,l,0,c,0,u);let h=0;for(let d=0;d<u;d++)h+=c[d];t.update(h,i,1)}this.setMode=r,this.render=s,this.renderInstances=a,this.renderMultiDraw=o}function Ab(n,e,t,i){let r;function s(){if(r!==void 0)return r;if(e.has("EXT_texture_filter_anisotropic")===!0){const _=e.get("EXT_texture_filter_anisotropic");r=n.getParameter(_.MAX_TEXTURE_MAX_ANISOTROPY_EXT)}else r=0;return r}function a(_){return!(_!==Xi&&i.convert(_)!==n.getParameter(n.IMPLEMENTATION_COLOR_READ_FORMAT))}function o(_){const b=_===er&&(e.has("EXT_color_buffer_half_float")||e.has("EXT_color_buffer_float"));return!(_!==ei&&_!==mi&&!b&&i.convert(_)!==n.getParameter(n.IMPLEMENTATION_COLOR_READ_TYPE))}function l(_){if(_==="highp"){if(n.getShaderPrecisionFormat(n.VERTEX_SHADER,n.HIGH_FLOAT).precision>0&&n.getShaderPrecisionFormat(n.FRAGMENT_SHADER,n.HIGH_FLOAT).precision>0)return"highp";_="mediump"}return _==="mediump"&&n.getShaderPrecisionFormat(n.VERTEX_SHADER,n.MEDIUM_FLOAT).precision>0&&n.getShaderPrecisionFormat(n.FRAGMENT_SHADER,n.MEDIUM_FLOAT).precision>0?"mediump":"lowp"}let c=t.precision!==void 0?t.precision:"highp";const u=l(c);u!==c&&(pt("WebGLRenderer:",c,"not supported, using",u,"instead."),c=u);const f=t.reversedDepthBuffer===!0&&e.has("EXT_clip_control"),h=t.logarithmicDepthBuffer===!0&&f===!1;t.reversedDepthBuffer===!0&&f===!1&&pt("WebGLRenderer: Unable to use reversed depth buffer due to missing EXT_clip_control extension. Fallback to default depth buffer."),t.logarithmicDepthBuffer===!0&&f===!0&&pt("WebGLRenderer: Logarithmic depth buffer is ignored when reversed depth buffer is enabled.");const d=n.getParameter(n.MAX_TEXTURE_IMAGE_UNITS),g=n.getParameter(n.MAX_VERTEX_TEXTURE_IMAGE_UNITS),x=n.getParameter(n.MAX_TEXTURE_SIZE),m=n.getParameter(n.MAX_CUBE_MAP_TEXTURE_SIZE),v=n.getParameter(n.MAX_VERTEX_ATTRIBS),M=n.getParameter(n.MAX_VERTEX_UNIFORM_VECTORS),E=n.getParameter(n.MAX_VARYING_VECTORS),S=n.getParameter(n.MAX_FRAGMENT_UNIFORM_VECTORS),R=n.getParameter(n.MAX_SAMPLES),w=n.getParameter(n.SAMPLES);return{isWebGL2:!0,getMaxAnisotropy:s,getMaxPrecision:l,textureFormatReadable:a,textureTypeReadable:o,precision:c,logarithmicDepthBuffer:h,reversedDepthBuffer:f,maxTextures:d,maxVertexTextures:g,maxTextureSize:x,maxCubemapSize:m,maxAttributes:v,maxVertexUniforms:M,maxVaryings:E,maxFragmentUniforms:S,maxSamples:R,samples:w}}function Rb(n){const e=this;let t=null,i=0,r=!1,s=!1;const a=new Dr,o=new mt,l={value:null,needsUpdate:!1};this.uniform=l,this.numPlanes=0,this.numIntersection=0,this.init=function(f,h){const d=f.length!==0||h||i!==0||r;return r=h,i=f.length,d},this.beginShadows=function(){s=!0,u(null)},this.endShadows=function(){s=!1},this.setGlobalState=function(f,h){t=u(f,h,0)},this.setState=function(f,h,d){const g=f.clippingPlanes,x=f.clipIntersection,m=f.clipShadows,v=n.get(f);if(!r||g===null||g.length===0||s&&!m)s?u(null):c();else{const M=s?0:i,E=M*4;let S=v.clippingState||null;l.value=S,S=u(g,h,E,d);for(let R=0;R!==E;++R)S[R]=t[R];v.clippingState=S,this.numIntersection=x?this.numPlanes:0,this.numPlanes+=M}};function c(){l.value!==t&&(l.value=t,l.needsUpdate=i>0),e.numPlanes=i,e.numIntersection=0}function u(f,h,d,g){const x=f!==null?f.length:0;let m=null;if(x!==0){if(m=l.value,g!==!0||m===null){const v=d+x*4,M=h.matrixWorldInverse;o.getNormalMatrix(M),(m===null||m.length<v)&&(m=new Float32Array(v));for(let E=0,S=d;E!==x;++E,S+=4)a.copy(f[E]).applyMatrix4(M,o),a.normal.toArray(m,S),m[S+3]=a.constant}l.value=m,l.needsUpdate=!0}return e.numPlanes=x,e.numIntersection=0,m}}const Td=256,Cb=3,Pb=20,sv=256,av=16,Lb=3,Ib=new K,Nb=new bt;class Mo{constructor(e){this._renderer=e,this._cubeSize=0,this._sourceTarget=null,this._cubeMapGenerator=new iv(e,"PMREM"),this._blurMaterial=null,this._ggxMaterial=null,this._integrationMaterial=null}fromScene(e,t=0,i=.1,r=100,s={}){const{size:a=256,position:o=Ib}=s,l=this._renderer;this._setSize(a);const c=this._allocateTarget(),u=this._getSourceTarget(!0);t>0&&(u.texture.mipmapsAutoUpdate=!1);const f=l.autoClear,h=l.autoClearColor,d=l.autoClearDepth,g=l.autoClearStencil,x=e.background;l.autoClear=!0,l.autoClearColor=!0,l.autoClearDepth=!0,l.autoClearStencil=!0,x===null&&(e.background=l.getClearColor(Nb));const m=new Qf(i,r,u);return m.position.copy(o),m.update(l,e),l.autoClear=f,l.autoClearColor=h,l.autoClearDepth=d,l.autoClearStencil=g,e.background=x,t>0&&(u.texture.mipmapsAutoUpdate=!0,this._blur(c,t)),this._applyPMREM(c),c}fromEquirectangular(e,t=null){return this._fromTexture(e,t)}fromCubemap(e,t=null){return this._fromTexture(e,t)}compileCubemapShader(){this._cubeMapGenerator.compileCubemapShader()}compileEquirectangularShader(){this._cubeMapGenerator.compileEquirectangularShader()}dispose(){this._sourceTarget!==null&&this._sourceTarget.dispose(),this._blurMaterial!==null&&this._blurMaterial.dispose(),this._ggxMaterial!==null&&this._ggxMaterial.dispose(),this._integrationMaterial!==null&&this._integrationMaterial.dispose(),this._cubeMapGenerator.dispose()}static lodToRoughness(e,t){return t>0?1-Math.sqrt(1-e/t):0}_setSize(e){this._cubeSize=Math.max(Td,Qu(e))}_fromTexture(e,t){e.mapping===qr||e.mapping===Ss?this._setSize(e.image.length===0?Td:e.image[0].width||e.image[0].image.width):this._setSize(e.image.width/4);const i=t||this._allocateTarget();return this._cubeMapGenerator.fromTexture(e,this._getSourceTarget()),this._applyPMREM(i),i}_allocateTarget(){const e=this._cubeSize,t=Xl(e,!1,!1),i=Math.log2(e)-Cb;for(let r=0;r<=i;r++)t.texture.mipmaps.push({width:e>>r,height:e>>r});return t.texture.name="PMREM",t.texture.isPMREMTexture=!0,t}_getSourceTarget(e=!1){const t=this._cubeSize,i=this._sourceTarget;return(i===null||i.width!==t||e&&i.depthBuffer===!1)&&(i!==null&&i.dispose(),this._sourceTarget=Xl(t,!0,e)),this._sourceTarget}_applyPMREM(e){this._ggxMaterial===null&&(this._ggxMaterial=Db(),this._integrationMaterial=Ub());const t=this._cubeSize,i=e.texture.mipmaps.length-1,r=this._ggxMaterial.uniforms;r.envMap.value=this._sourceTarget.texture;const s=this._integrationMaterial.uniforms;s.envMap.value=this._sourceTarget.texture,s.sourceLod.value=Math.log2(t/av);for(let a=0;a<=i;a++){const o=Mo.lodToRoughness(a,i);if(a>i-Lb)s.roughness.value=o,this._cubeMapGenerator.render(e,a,this._integrationMaterial);else{const l=o>0?Math.log2(t)+.5*Math.log2(6/(sv*Math.pow(o,4)))+.5:0;r.roughness.value=o,r.lodBias.value=l,this._cubeMapGenerator.render(e,a,this._ggxMaterial)}}}_blur(e,t){this._blurMaterial===null&&(this._blurMaterial=Fb());const i=this._blurMaterial,r=i.uniforms,s=this._sourceTarget;r.sigma.value=Math.min(t,Math.PI)/Math.SQRT2,r.envMap.value=s.texture,this._cubeMapGenerator.render(e,0,i),r.envMap.value=e.texture,this._cubeMapGenerator.render(s,0,i)}}function Db(){return Ea("PMREMGGXConvolution",{envMap:{value:null},roughness:{value:0},lodBias:{value:0}},`

		#define GGX_SAMPLES ${sv}u

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float roughness;
		uniform float lodBias;

		#include <common>

		// Van der Corput radical inverse
		float radicalInverse_VdC( uint bits ) {

			bits = ( bits << 16u ) | ( bits >> 16u );
			bits = ( ( bits & 0x55555555u ) << 1u ) | ( ( bits & 0xAAAAAAAAu ) >> 1u );
			bits = ( ( bits & 0x33333333u ) << 2u ) | ( ( bits & 0xCCCCCCCCu ) >> 2u );
			bits = ( ( bits & 0x0F0F0F0Fu ) << 4u ) | ( ( bits & 0xF0F0F0F0u ) >> 4u );
			bits = ( ( bits & 0x00FF00FFu ) << 8u ) | ( ( bits & 0xFF00FF00u ) >> 8u );
			return float( bits ) * 2.3283064365386963e-10; // / 0x100000000

		}

		// Hammersley sequence
		vec2 hammersley( uint i, uint N ) {

			return vec2( float( i ) / float( N ), radicalInverse_VdC( i ) );

		}

		void main() {

			vec3 N = normalize( vWorldDirection );

			// For very low roughness, just sample the environment directly
			if ( roughness < 0.001 ) {

				gl_FragColor = vec4( textureLod( envMap, N, 0.0 ).rgb, 1.0 );
				return;

			}

			float alpha = roughness * roughness;
			float alpha2 = alpha * alpha;

			// Tangent space basis for VNDF sampling
			vec3 up = abs( N.z ) < 0.999 ? vec3( 0.0, 0.0, 1.0 ) : vec3( 1.0, 0.0, 0.0 );
			vec3 tangent = normalize( cross( up, N ) );
			vec3 bitangent = cross( N, tangent );

			vec3 prefilteredColor = vec3( 0.0 );
			float totalWeight = 0.0;

			for ( uint i = 0u; i < GGX_SAMPLES; i ++ ) {

				vec2 Xi = hammersley( i, GGX_SAMPLES );

				// With V = N, sample the reflected direction directly.
				float invQ = 1.0 / ( 1.0 - Xi.x + alpha2 * Xi.x );
				float NdotL = ( 1.0 - Xi.x - alpha2 * Xi.x ) * invQ;

				if ( NdotL > 0.0 ) {

					float phi = 2.0 * PI * Xi.y;
					float sinTheta = 2.0 * alpha * sqrt( Xi.x * ( 1.0 - Xi.x ) ) * invQ;
					vec3 L = N * NdotL + ( tangent * cos( phi ) + bitangent * sin( phi ) ) * sinTheta;

					// Match the source mip to the sample's solid angle. The terms
					// independent of the sample are precomputed in lodBias.
					float d = alpha2 * invQ;
					float lod = max( log2( d ) + lodBias, 0.0 );

					// Weight by NdotL for the split-sum approximation
					prefilteredColor += textureLod( envMap, L, lod ).rgb * NdotL;
					totalWeight += NdotL;

				}

			}

			gl_FragColor = vec4( prefilteredColor / totalWeight, 1.0 );

		}
	`)}function Ub(){return Ea("PMREMGGXIntegration",{envMap:{value:null},roughness:{value:0},sourceLod:{value:0},sourceSize:{value:av}},`

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float roughness;
		uniform float sourceLod;
		uniform int sourceSize;

		void main() {

			vec3 N = normalize( vWorldDirection );

			float alpha = roughness * roughness;
			float alpha2 = alpha * alpha;

			float texelSize = 2.0 / float( sourceSize );

			vec3 prefilteredColor = vec3( 0.0 );
			float totalWeight = 0.0;

			// Pair opposite texels: only the one in N's hemisphere contributes.
			for ( int face = 0; face < 3; face ++ ) {

				for ( int y = 0; y < sourceSize; y ++ ) {

					for ( int x = 0; x < sourceSize; x ++ ) {

						vec2 uv = ( vec2( x, y ) + 0.5 ) * texelSize - 1.0;
						vec3 texelDirection = face == 0 ? vec3( 1.0, uv ) : ( face == 1 ? vec3( uv.x, 1.0, uv.y ) : vec3( uv, 1.0 ) );

						float invDistance = inversesqrt( 1.0 + dot( uv, uv ) );
						float NdotL = dot( N, texelDirection );
						texelDirection *= NdotL < 0.0 ? - 1.0 : 1.0;
						NdotL = abs( NdotL ) * invDistance;

						// With V = N, NdotH squared is ( 1 + NdotL ) / 2. Common factors
						// in the GGX distribution and texel solid angle cancel when normalized.
						float d = 1.0 + alpha2 + ( alpha2 - 1.0 ) * NdotL;
						float weight = NdotL * invDistance * invDistance * invDistance / ( d * d );

						prefilteredColor += textureLod( envMap, texelDirection, sourceLod ).rgb * weight;
						totalWeight += weight;

					}

				}

			}

			gl_FragColor = vec4( prefilteredColor / totalWeight, 1.0 );

		}
	`)}function Fb(){return Ea("PMREMSphericalGaussianBlur",{envMap:{value:null},sigma:{value:0}},`

		#define SAMPLES ${Pb}
		#define GOLDEN_ANGLE 2.39996322973

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float sigma;

		#include <common>

		void main() {

			vec3 outputDirection = normalize( vWorldDirection );

			vec3 up = abs( outputDirection.z ) < 0.999 ? vec3( 0.0, 0.0, 1.0 ) : vec3( 1.0, 0.0, 0.0 );
			vec3 tangent = normalize( cross( up, outputDirection ) );
			vec3 bitangent = cross( outputDirection, tangent );

			// Truncate the kernel at three standard deviations or at the antipode.
			float thetaMax = min( 3.0 * sigma, PI );
			float truncation = 1.0 - exp( - 0.5 * thetaMax * thetaMax / ( sigma * sigma ) );

			vec3 accumColor = vec3( 0.0 );
			float accumWeight = 0.0;

			for ( int i = 0; i < SAMPLES; i ++ ) {

				// Stratified inverse-CDF sampling of the Gaussian, placed on a golden-angle spiral.
				float stratum = ( float( i ) + 0.5 ) / float( SAMPLES );
				float theta = sigma * sqrt( - 2.0 * log( 1.0 - stratum * truncation ) );
				float phi = float( i ) * GOLDEN_ANGLE;

				vec3 offset = cos( phi ) * tangent + sin( phi ) * bitangent;
				vec3 sampleDirection = cos( theta ) * outputDirection + sin( theta ) * offset;

				// Correct the planar sample density to solid angle.
				float weight = sin( theta ) / theta;

				accumColor += weight * textureLod( envMap, sampleDirection, 0.0 ).rgb;
				accumWeight += weight;

			}

			gl_FragColor = vec4( accumColor / accumWeight, 1.0 );

		}
	`)}function Ob(n){let e=new WeakMap,t=new WeakMap,i=null;function r(h,d=!1){return h==null?null:d?a(h):s(h)}function s(h){if(h&&h.isTexture){const d=h.mapping;if(d===gl||d===_l)if(e.has(h)){const g=e.get(h).texture;return o(g,h.mapping)}else{const g=h.image;if(g&&g.height>0){const x=new jf(g.height);return x.fromEquirectangularTexture(n,h),e.set(h,x),h.addEventListener("dispose",c),o(x.texture,h.mapping)}else return null}}return h}function a(h){if(h&&h.isTexture&&h.isPMREMTexture!==!0){const d=h.mapping,g=d===gl||d===_l,x=d===qr||d===Ss;if(g||x){let m=t.get(h);const v=m!==void 0?m.texture.pmremVersion:0;if(h.isRenderTargetTexture&&h.pmremVersion!==v)return i===null&&(i=new Mo(n)),m=g?i.fromEquirectangular(h,m):i.fromCubemap(h,m),m.texture.pmremVersion=h.pmremVersion,t.set(h,m),m.texture;if(m!==void 0)return m.texture;{const M=h.image;return g&&M&&M.height>0||x&&M&&l(M)?(i===null&&(i=new Mo(n)),m=g?i.fromEquirectangular(h):i.fromCubemap(h),m.texture.pmremVersion=h.pmremVersion,t.set(h,m),h.addEventListener("dispose",u),m.texture):null}}}return h}function o(h,d){return d===gl?h.mapping=qr:d===_l&&(h.mapping=Ss),h}function l(h){let d=0;const g=6;for(let x=0;x<g;x++)h[x]!==void 0&&d++;return d===g}function c(h){const d=h.target;d.removeEventListener("dispose",c);const g=e.get(d);g!==void 0&&(e.delete(d),g.dispose())}function u(h){const d=h.target;d.removeEventListener("dispose",u);const g=t.get(d);g!==void 0&&(t.delete(d),g.dispose())}function f(){e=new WeakMap,t=new WeakMap,i!==null&&(i.dispose(),i=null)}return{get:r,dispose:f}}function zb(n){const e={};function t(i){if(e[i]!==void 0)return e[i];const r=n.getExtension(i);return e[i]=r,r}return{has:function(i){return t(i)!==null},init:function(){t("EXT_color_buffer_float"),t("WEBGL_clip_cull_distance"),t("OES_texture_float_linear"),t("EXT_color_buffer_half_float"),t("WEBGL_multisampled_render_to_texture"),t("WEBGL_render_shared_exponent")},get:function(i){const r=t(i);return r===null&&pr("WebGLRenderer: "+i+" extension not supported."),r}}}function Bb(n,e,t,i){const r={},s=new WeakMap,a=new FinalizationRegistry(g=>delete r[g]);function o(g){l(g.target)}function l(g){g.index!==null&&e.remove(g.index);for(const m in g.attributes)e.remove(g.attributes[m]);g.removeEventListener("dispose",o),delete r[g.id],a.unregister(g);const x=s.get(g);x&&(e.remove(x),s.delete(g)),i.releaseStatesOfGeometry(g),g.isInstancedBufferGeometry===!0&&delete g._maxInstanceCount,t.memory.geometries--}function c(g,x){return r[x.id]!==void 0||(x.addEventListener("dispose",o),r[x.id]=new WeakRef(x),a.register(x,x.id,x),t.memory.geometries++),x}function u(g){const x=g.attributes;for(const m in x)e.update(x[m],n.ARRAY_BUFFER)}function f(g){const x=g.index,m=g.attributes.position;let v=0;if(m===void 0)return;const M=x!==null?x.count:m.count-1,E=m.count>=65535?Dm:Nm,S=new E(Math.ceil(M/3)*6,1),R=S.array;if(x!==null){const _=x.array;v=x.version;for(let b=0,U=0;b<M;b+=3){const C=_[b+0],I=_[b+1],z=_[b+2];R[U++]=C,R[U++]=I,R[U++]=I,R[U++]=z,R[U++]=z,R[U++]=C}}else{v=m.version;for(let _=0,b=0;_<M;_+=3){const U=_+0,C=_+1,I=_+2;R[b++]=U,R[b++]=C,R[b++]=C,R[b++]=I,R[b++]=I,R[b++]=U}}S.version=v;const w=s.get(g);w&&e.remove(w),s.set(g,S)}function h(g){const x=s.get(g);if(x){const m=g.index;m!==null&&x.version<m.version&&f(g)}else f(g);return s.get(g)}function d(){for(const g in r){const x=r[g].deref();x!==void 0&&l(x)}}return{get:c,update:u,getWireframeAttribute:h,dispose:d}}function kb(n,e,t){let i;function r(f){i=f}let s,a;function o(f){s=f.type,a=f.bytesPerElement}function l(f,h){n.drawElements(i,h,s,f*a),t.update(h,i,1)}function c(f,h,d){d!==0&&(n.drawElementsInstanced(i,h,s,f*a,d),t.update(h,i,d))}function u(f,h,d){if(d===0)return;e.get("WEBGL_multi_draw").multiDrawElementsWEBGL(i,h,0,s,f,0,d);let x=0;for(let m=0;m<d;m++)x+=h[m];t.update(x,i,1)}this.setMode=r,this.setIndex=o,this.render=l,this.renderInstances=c,this.renderMultiDraw=u}function Gb(n){const e={geometries:0,textures:0},t={frame:0,calls:0,triangles:0,points:0,lines:0};function i(s,a,o){switch(t.calls++,a){case n.TRIANGLES:t.triangles+=o*(s/3);break;case n.LINES:t.lines+=o*(s/2);break;case n.LINE_STRIP:t.lines+=o*(s-1);break;case n.LINE_LOOP:t.lines+=o*s;break;case n.POINTS:t.points+=o*s;break;default:Ct("WebGLInfo: Unknown draw mode:",a);break}}function r(){t.calls=0,t.triangles=0,t.points=0,t.lines=0}return{memory:e,render:t,programs:null,autoReset:!0,reset:r,update:i}}function Hb(n,e,t){const i=new WeakMap,r=new Zt;function s(a,o,l){const c=a.morphTargetInfluences,u=o.morphAttributes.position||o.morphAttributes.normal||o.morphAttributes.color,f=u!==void 0?u.length:0;let h=i.get(o);if(h===void 0||h.count!==f){let C=function(){b.dispose(),i.delete(o),o.removeEventListener("dispose",C)};var d=C;h!==void 0&&h.texture.dispose();const g=o.morphAttributes.position!==void 0,x=o.morphAttributes.normal!==void 0,m=o.morphAttributes.color!==void 0,v=o.morphAttributes.position||[],M=o.morphAttributes.normal||[],E=o.morphAttributes.color||[];let S=0;g===!0&&(S=1),x===!0&&(S=2),m===!0&&(S=3);let R=o.attributes.position.count*S,w=1;R>e.maxTextureSize&&(w=Math.ceil(R/e.maxTextureSize),R=e.maxTextureSize);const _=new Float32Array(R*w*4*f),b=new Cm(_,R,w,f);b.type=mi,b.needsUpdate=!0;const U=S*4;for(let I=0;I<f;I++){const z=v[I],D=M[I],G=E[I],k=R*w*4*I;for(let se=0;se<z.count;se++){const H=se*U;g===!0&&(r.fromBufferAttribute(z,se),_[k+H+0]=r.x,_[k+H+1]=r.y,_[k+H+2]=r.z,_[k+H+3]=0),x===!0&&(r.fromBufferAttribute(D,se),_[k+H+4]=r.x,_[k+H+5]=r.y,_[k+H+6]=r.z,_[k+H+7]=0),m===!0&&(r.fromBufferAttribute(G,se),_[k+H+8]=r.x,_[k+H+9]=r.y,_[k+H+10]=r.z,_[k+H+11]=G.itemSize===4?r.w:1)}}h={count:f,texture:b,size:new Ge(R,w)},i.set(o,h),o.addEventListener("dispose",C)}if(a.isInstancedMesh===!0&&a.morphTexture!==null)l.getUniforms().setValue(n,"morphTexture",a.morphTexture,t);else{let g=0;for(let m=0;m<c.length;m++)g+=c[m];const x=o.morphTargetsRelative?1:1-g;l.getUniforms().setValue(n,"morphTargetBaseInfluence",x),l.getUniforms().setValue(n,"morphTargetInfluences",c)}l.getUniforms().setValue(n,"morphTargetsTexture",h.texture,t),l.getUniforms().setValue(n,"morphTargetsTextureSize",h.size)}return{update:s}}function Vb(n,e,t,i,r){let s=new WeakMap;function a(c){const u=r.render.frame,f=c.geometry,h=e.get(c,f);if(s.get(h)!==u&&(e.update(h),s.set(h,u)),c.isInstancedMesh&&(c.hasEventListener("dispose",l)===!1&&c.addEventListener("dispose",l),s.get(c)!==u&&(t.update(c.instanceMatrix,n.ARRAY_BUFFER),c.instanceColor!==null&&t.update(c.instanceColor,n.ARRAY_BUFFER),s.set(c,u))),c.isSkinnedMesh){const d=c.skeleton;s.get(d)!==u&&(d.update(),s.set(d,u))}return h}function o(){s=new WeakMap}function l(c){const u=c.target;u.removeEventListener("dispose",l),i.releaseStatesOfObject(u),t.remove(u.instanceMatrix),u.instanceColor!==null&&t.remove(u.instanceColor)}return{update:a,dispose:o}}const Wb={[cm]:"LINEAR_TONE_MAPPING",[um]:"REINHARD_TONE_MAPPING",[fm]:"CINEON_TONE_MAPPING",[Ff]:"ACES_FILMIC_TONE_MAPPING",[dm]:"AGX_TONE_MAPPING",[pm]:"NEUTRAL_TONE_MAPPING",[hm]:"CUSTOM_TONE_MAPPING"};function Xb(n,e,t,i,r,s){const a=new Zi(e,t,{type:n,depthBuffer:r,stencilBuffer:s,samples:i?4:0,storeMultisampledDepthBuffer:!1,storeMultisampledStencilBuffer:!1,resolveDepthBuffer:!1,resolveStencilBuffer:!1});let o=null,l=null,c=null;const u=new In;u.setAttribute("position",new Ht([-1,3,0,-1,-1,0,3,-1,0],3)),u.setAttribute("uv",new Ht([0,2,0,0,2,0],2));const f=new C1({uniforms:{tDiffuse:{value:null}},vertexShader:`
			precision highp float;

			uniform mat4 modelViewMatrix;
			uniform mat4 projectionMatrix;

			attribute vec3 position;
			attribute vec2 uv;

			varying vec2 vUv;

			void main() {
				vUv = uv;
				gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
			}`,fragmentShader:`
			precision highp float;

			uniform sampler2D tDiffuse;

			varying vec2 vUv;

			#include <tonemapping_pars_fragment>
			#include <colorspace_pars_fragment>

			void main() {
				gl_FragColor = texture2D( tDiffuse, vUv );

				#ifdef LINEAR_TONE_MAPPING
					gl_FragColor.rgb = LinearToneMapping( gl_FragColor.rgb );
				#elif defined( REINHARD_TONE_MAPPING )
					gl_FragColor.rgb = ReinhardToneMapping( gl_FragColor.rgb );
				#elif defined( CINEON_TONE_MAPPING )
					gl_FragColor.rgb = CineonToneMapping( gl_FragColor.rgb );
				#elif defined( ACES_FILMIC_TONE_MAPPING )
					gl_FragColor.rgb = ACESFilmicToneMapping( gl_FragColor.rgb );
				#elif defined( AGX_TONE_MAPPING )
					gl_FragColor.rgb = AgXToneMapping( gl_FragColor.rgb );
				#elif defined( NEUTRAL_TONE_MAPPING )
					gl_FragColor.rgb = NeutralToneMapping( gl_FragColor.rgb );
				#elif defined( CUSTOM_TONE_MAPPING )
					gl_FragColor.rgb = CustomToneMapping( gl_FragColor.rgb );
				#endif

				#ifdef SRGB_TRANSFER
					gl_FragColor = sRGBTransferOETF( gl_FragColor );
				#endif
			}`,depthTest:!1,depthWrite:!1}),h=new xn(u,f),d=new tv(-1,1,1,-1,0,1);let g=null,x=null,m=!1,v,M=null,E=[],S=!1,R=performance.now();this.setSize=function(w,_){a.setSize(w,_),o!==null&&o.setSize(w,_),l!==null&&l.setSize(w,_);for(let b=0;b<E.length;b++){const U=E[b];U.setSize&&U.setSize(w,_)}},this.setEffects=function(w){E=w,S=E.length>0&&E[0].isRenderPass===!0;const _=a.width,b=a.height;E.length>0&&o===null&&(o=new Zi(_,b,{type:er,depthBuffer:!1,stencilBuffer:!1}),l=new Zi(_,b,{type:er,depthBuffer:!1,stencilBuffer:!1}));const U=r===!0&&E.some(C=>C.needsDepthTexture===!0);U!==(a.depthTexture!==null)&&(U===!0&&c===null&&(c=new fa(_,b),s===!0&&(c.format=fr,c.type=ua)),a.dispose(),a.depthTexture=U?c:null,a.resolveDepthBuffer=U,a.storeMultisampledDepthBuffer=U);for(let C=0;C<E.length;C++){const I=E[C];I.setSize&&I.setSize(_,b),U&&I.needsDepthTexture===!0&&I.setDepthTexture&&I.setDepthTexture(c)}},this.begin=function(w,_){if(m||w.toneMapping===mr&&E.length===0)return!1;if(M=_,_!==null){const b=_.width,U=_.height;(a.width!==b||a.height!==U)&&this.setSize(b,U)}return S===!1&&w.setRenderTarget(a),v=w.toneMapping,w.toneMapping=mr,!0},this.hasRenderPass=function(){return S},this.end=function(w){w.toneMapping=v,m=!0;const _=performance.now(),b=(_-R)/1e3;R=_;let U=a,C=o;for(let I=0;I<E.length;I++){const z=E[I];z.enabled!==!1&&(z.render(w,C,U,b),z.needsSwap!==!1&&(U=C,C=C===o?l:o))}if(g!==w.outputColorSpace||x!==w.toneMapping){g=w.outputColorSpace,x=w.toneMapping,f.defines={},Tt.getTransfer(g)===Ot&&(f.defines.SRGB_TRANSFER="");const I=Wb[x];I&&(f.defines[I]=""),f.needsUpdate=!0}f.uniforms.tDiffuse.value=U.texture,w.setRenderTarget(M),w.render(h,d),M=null,m=!1},this.isCompositing=function(){return m},this.dispose=function(){a.dispose(),o!==null&&o.dispose(),l!==null&&l.dispose(),c!==null&&c.dispose(),u.dispose(),f.dispose()}}const ov=new Ln,lv=new fa(1,1),cv=new Hm(1),uv=new Cm,fv=new EM,hv=new Gm,Ad=[],Rd=[],Cd=new Float32Array(16),Pd=new Float32Array(9),Ld=new Float32Array(4);function Ta(n,e,t){const i=n[0];if(i<=0||i>0)return n;const r=e*t;let s=Ad[r];if(s===void 0&&(s=new Float32Array(r),Ad[r]=s),e!==0){i.toArray(s,0);for(let a=1,o=0;a!==e;++a)o+=t,n[a].toArray(s,o)}return s}function dn(n,e){if(n.length!==e.length)return!1;for(let t=0,i=n.length;t<i;t++)if(n[t]!==e[t])return!1;return!0}function pn(n,e){for(let t=0,i=e.length;t<i;t++)n[t]=e[t]}function tc(n,e){let t=Rd[e];t===void 0&&(t=new Int32Array(e),Rd[e]=t);for(let i=0;i!==e;++i)t[i]=n.allocateTextureUnit();return t}function qb(n,e){const t=this.cache;t[0]!==e&&(n.uniform1f(this.addr,e),t[0]=e)}function Yb(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(n.uniform2f(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(dn(t,e))return;n.uniform2fv(this.addr,e),pn(t,e)}}function Zb(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(n.uniform3f(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else if(e.r!==void 0)(t[0]!==e.r||t[1]!==e.g||t[2]!==e.b)&&(n.uniform3f(this.addr,e.r,e.g,e.b),t[0]=e.r,t[1]=e.g,t[2]=e.b);else{if(dn(t,e))return;n.uniform3fv(this.addr,e),pn(t,e)}}function Jb(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(n.uniform4f(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(dn(t,e))return;n.uniform4fv(this.addr,e),pn(t,e)}}function Kb(n,e){const t=this.cache,i=e.elements;if(i===void 0){if(dn(t,e))return;n.uniformMatrix2fv(this.addr,!1,e),pn(t,e)}else{if(dn(t,i))return;Ld.set(i),n.uniformMatrix2fv(this.addr,!1,Ld),pn(t,i)}}function $b(n,e){const t=this.cache,i=e.elements;if(i===void 0){if(dn(t,e))return;n.uniformMatrix3fv(this.addr,!1,e),pn(t,e)}else{if(dn(t,i))return;Pd.set(i),n.uniformMatrix3fv(this.addr,!1,Pd),pn(t,i)}}function Qb(n,e){const t=this.cache,i=e.elements;if(i===void 0){if(dn(t,e))return;n.uniformMatrix4fv(this.addr,!1,e),pn(t,e)}else{if(dn(t,i))return;Cd.set(i),n.uniformMatrix4fv(this.addr,!1,Cd),pn(t,i)}}function jb(n,e){const t=this.cache;e=Number(e),t[0]!==e&&(n.uniform1i(this.addr,e),t[0]=e)}function ew(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(n.uniform2i(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(dn(t,e))return;n.uniform2iv(this.addr,e),pn(t,e)}}function tw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(n.uniform3i(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(dn(t,e))return;n.uniform3iv(this.addr,e),pn(t,e)}}function nw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(n.uniform4i(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(dn(t,e))return;n.uniform4iv(this.addr,e),pn(t,e)}}function iw(n,e){const t=this.cache;t[0]!==e&&(n.uniform1ui(this.addr,e),t[0]=e)}function rw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(n.uniform2ui(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(dn(t,e))return;n.uniform2uiv(this.addr,e),pn(t,e)}}function sw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(n.uniform3ui(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(dn(t,e))return;n.uniform3uiv(this.addr,e),pn(t,e)}}function aw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(n.uniform4ui(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(dn(t,e))return;n.uniform4uiv(this.addr,e),pn(t,e)}}function nc(n){return n.version===0&&(n.compareFunction=wm,n.needsUpdate=!0),n}function ow(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r);let s;this.type===n.SAMPLER_2D_SHADOW?s=nc(lv):s=ov,t.setTexture2D(e||s,r)}function lw(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r),t.setTexture3D(e||fv,r)}function cw(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r);let s;this.type===n.SAMPLER_CUBE_SHADOW?s=nc(cv):s=hv,t.setTextureCube(e||s,r)}function uw(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r),t.setTexture2DArray(e||uv,r)}function fw(n){switch(n){case 5126:return qb;case 35664:return Yb;case 35665:return Zb;case 35666:return Jb;case 35674:return Kb;case 35675:return $b;case 35676:return Qb;case 5124:case 35670:return jb;case 35667:case 35671:return ew;case 35668:case 35672:return tw;case 35669:case 35673:return nw;case 5125:return iw;case 36294:return rw;case 36295:return sw;case 36296:return aw;case 35678:case 36198:case 36298:case 36306:case 35682:return ow;case 35679:case 36299:case 36307:return lw;case 35680:case 36300:case 36308:case 36293:return cw;case 36289:case 36303:case 36311:case 36292:return uw}}function hw(n,e){n.uniform1fv(this.addr,e)}function dw(n,e){const t=Ta(e,this.size,2);n.uniform2fv(this.addr,t)}function pw(n,e){const t=Ta(e,this.size,3);n.uniform3fv(this.addr,t)}function mw(n,e){const t=Ta(e,this.size,4);n.uniform4fv(this.addr,t)}function vw(n,e){const t=Ta(e,this.size,4);n.uniformMatrix2fv(this.addr,!1,t)}function gw(n,e){const t=Ta(e,this.size,9);n.uniformMatrix3fv(this.addr,!1,t)}function _w(n,e){const t=Ta(e,this.size,16);n.uniformMatrix4fv(this.addr,!1,t)}function xw(n,e){n.uniform1iv(this.addr,e)}function Mw(n,e){n.uniform2iv(this.addr,e)}function Sw(n,e){n.uniform3iv(this.addr,e)}function yw(n,e){n.uniform4iv(this.addr,e)}function bw(n,e){n.uniform1uiv(this.addr,e)}function ww(n,e){n.uniform2uiv(this.addr,e)}function Ew(n,e){n.uniform3uiv(this.addr,e)}function Tw(n,e){n.uniform4uiv(this.addr,e)}function Aw(n,e,t){const i=this.cache,r=e.length,s=tc(t,r);dn(i,s)||(n.uniform1iv(this.addr,s),pn(i,s));let a;this.type===n.SAMPLER_2D_SHADOW?a=nc(lv):a=ov;for(let o=0;o!==r;++o)t.setTexture2D(e[o]||a,s[o])}function Rw(n,e,t){const i=this.cache,r=e.length,s=tc(t,r);dn(i,s)||(n.uniform1iv(this.addr,s),pn(i,s));for(let a=0;a!==r;++a)t.setTexture3D(e[a]||fv,s[a])}function Cw(n,e,t){const i=this.cache,r=e.length,s=tc(t,r);dn(i,s)||(n.uniform1iv(this.addr,s),pn(i,s));let a;this.type===n.SAMPLER_CUBE_SHADOW?a=nc(cv):a=hv;for(let o=0;o!==r;++o)t.setTextureCube(e[o]||a,s[o])}function Pw(n,e,t){const i=this.cache,r=e.length,s=tc(t,r);dn(i,s)||(n.uniform1iv(this.addr,s),pn(i,s));for(let a=0;a!==r;++a)t.setTexture2DArray(e[a]||uv,s[a])}function Lw(n){switch(n){case 5126:return hw;case 35664:return dw;case 35665:return pw;case 35666:return mw;case 35674:return vw;case 35675:return gw;case 35676:return _w;case 5124:case 35670:return xw;case 35667:case 35671:return Mw;case 35668:case 35672:return Sw;case 35669:case 35673:return yw;case 5125:return bw;case 36294:return ww;case 36295:return Ew;case 36296:return Tw;case 35678:case 36198:case 36298:case 36306:case 35682:return Aw;case 35679:case 36299:case 36307:return Rw;case 35680:case 36300:case 36308:case 36293:return Cw;case 36289:case 36303:case 36311:case 36292:return Pw}}class Iw{constructor(e,t,i){this.id=e,this.addr=i,this.cache=[],this.type=t.type,this.setValue=fw(t.type)}}class Nw{constructor(e,t,i){this.id=e,this.addr=i,this.cache=[],this.type=t.type,this.size=t.size,this.setValue=Lw(t.type)}}class Dw{constructor(e){this.id=e,this.seq=[],this.map={}}setValue(e,t,i){const r=this.seq;for(let s=0,a=r.length;s!==a;++s){const o=r[s];o.setValue(e,t[o.id],i)}}}const Xc=/(\w+)(\])?(\[|\.)?/g;function Id(n,e){n.seq.push(e),n.map[e.id]=e}function Uw(n,e,t){const i=n.name,r=i.length;for(Xc.lastIndex=0;;){const s=Xc.exec(i),a=Xc.lastIndex;let o=s[1];const l=s[2]==="]",c=s[3];if(l&&(o=o|0),c===void 0||c==="["&&a+2===r){Id(t,c===void 0?new Iw(o,n,e):new Nw(o,n,e));break}else{let f=t.map[o];f===void 0&&(f=new Dw(o),Id(t,f)),t=f}}}class bl{constructor(e,t){this.seq=[],this.map={};const i=e.getProgramParameter(t,e.ACTIVE_UNIFORMS);for(let a=0;a<i;++a){const o=e.getActiveUniform(t,a),l=e.getUniformLocation(t,o.name);Uw(o,l,this)}const r=[],s=[];for(const a of this.seq)a.type===e.SAMPLER_2D_SHADOW||a.type===e.SAMPLER_CUBE_SHADOW||a.type===e.SAMPLER_2D_ARRAY_SHADOW?r.push(a):s.push(a);r.length>0&&(this.seq=r.concat(s))}setValue(e,t,i,r){const s=this.map[t];s!==void 0&&s.setValue(e,i,r)}setOptional(e,t,i){const r=t[i];r!==void 0&&this.setValue(e,i,r)}static upload(e,t,i,r){for(let s=0,a=t.length;s!==a;++s){const o=t[s],l=i[o.id];l.needsUpdate!==!1&&o.setValue(e,l.value,r)}}static seqWithValue(e,t){const i=[];for(let r=0,s=e.length;r!==s;++r){const a=e[r];a.id in t&&i.push(a)}return i}}function Nd(n,e,t){const i=n.createShader(e);return n.shaderSource(i,t),n.compileShader(i),i}const Fw=37297;let Ow=0;function zw(n,e){const t=n.split(`
`),i=[],r=Math.max(e-6,0),s=Math.min(e+6,t.length);for(let a=r;a<s;a++){const o=a+1;i.push(`${o===e?">":" "} ${o}: ${t[a]}`)}return i.join(`
`)}const Dd=new mt;function Bw(n){Tt._getMatrix(Dd,Tt.workingColorSpace,n);const e=`mat3( ${Dd.elements.map(t=>t.toFixed(4))} )`;switch(Tt.getTransfer(n)){case Bl:return[e,"LinearTransferOETF"];case Ot:return[e,"sRGBTransferOETF"];default:return pt("WebGLProgram: Unsupported color space: ",n),[e,"LinearTransferOETF"]}}function Ud(n,e,t){const i=n.getShaderParameter(e,n.COMPILE_STATUS),s=(n.getShaderInfoLog(e)||"").trim();if(i&&s==="")return"";const a=/ERROR: 0:(\d+)/.exec(s);if(a){const o=parseInt(a[1]);return t.toUpperCase()+`

`+s+`

`+zw(n.getShaderSource(e),o)}else return s}function kw(n,e){const t=Bw(e);return[`vec4 ${n}( vec4 value ) {`,`	return ${t[1]}( vec4( ${t[0]} * value.rgb, value.a ) );`,"}"].join(`
`)}const Gw={[cm]:"Linear",[um]:"Reinhard",[fm]:"Cineon",[Ff]:"ACESFilmic",[dm]:"AgX",[pm]:"Neutral",[hm]:"Custom"};function Hw(n,e){const t=Gw[e];return t===void 0?(pt("WebGLProgram: Unsupported toneMapping:",e),"vec3 "+n+"( vec3 color ) { return LinearToneMapping( color ); }"):"vec3 "+n+"( vec3 color ) { return "+t+"ToneMapping( color ); }"}const fl=new K;function Vw(){Tt.getLuminanceCoefficients(fl);const n=fl.x.toFixed(4),e=fl.y.toFixed(4),t=fl.z.toFixed(4);return["float luminance( const in vec3 rgb ) {",`	const vec3 weights = vec3( ${n}, ${e}, ${t} );`,"	return dot( weights, rgb );","}"].join(`
`)}function Ww(n){return[n.extensionClipCullDistance?"#extension GL_ANGLE_clip_cull_distance : require":"",n.extensionMultiDraw?"#extension GL_ANGLE_multi_draw : require":""].filter(Ja).join(`
`)}function Xw(n){const e=[];for(const t in n){const i=n[t];i!==!1&&e.push("#define "+t+" "+i)}return e.join(`
`)}function qw(n,e){const t={},i=n.getProgramParameter(e,n.ACTIVE_ATTRIBUTES);for(let r=0;r<i;r++){const s=n.getActiveAttrib(e,r),a=s.name;let o=1;s.type===n.FLOAT_MAT2&&(o=2),s.type===n.FLOAT_MAT3&&(o=3),s.type===n.FLOAT_MAT4&&(o=4),t[a]={type:s.type,location:n.getAttribLocation(e,a),locationSize:o}}return t}function Ja(n){return n!==""}function Fd(n,e){const t=e.numSpotLightShadows+e.numSpotLightMaps-e.numSpotLightShadowsWithMaps;return n.replace(/NUM_SUN_LIGHTS/g,e.numSunLights).replace(/NUM_DIR_LIGHTS/g,e.numDirLights).replace(/NUM_SPOT_LIGHTS/g,e.numSpotLights).replace(/NUM_SPOT_LIGHT_MAPS/g,e.numSpotLightMaps).replace(/NUM_SPOT_LIGHT_COORDS/g,t).replace(/NUM_RECT_AREA_LIGHTS/g,e.numRectAreaLights).replace(/NUM_POINT_LIGHTS/g,e.numPointLights).replace(/NUM_HEMI_LIGHTS/g,e.numHemiLights).replace(/NUM_SUN_LIGHT_SHADOWS/g,e.numSunLightShadows).replace(/NUM_DIR_LIGHT_SHADOWS/g,e.numDirLightShadows).replace(/NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS/g,e.numSpotLightShadowsWithMaps).replace(/NUM_SPOT_LIGHT_SHADOWS/g,e.numSpotLightShadows).replace(/NUM_POINT_LIGHT_SHADOWS/g,e.numPointLightShadows).replace(/NUM_LIGHT_PROBE_GRIDS/g,e.numLightProbeGrids)}function Od(n,e){return n.replace(/NUM_CLIPPING_PLANES/g,e.numClippingPlanes).replace(/UNION_CLIPPING_PLANES/g,e.numClippingPlanes-e.numClipIntersection)}const Yw=/^[ \t]*#include +<([\w\d./]+)>/gm;function sf(n){return n.replace(Yw,Zw)}function Zw(n,e){const t=xt[e];if(t===void 0)throw new Error("THREE.WebGLProgram: Can not resolve #include <"+e+">");return sf(t)}const Jw=/#pragma unroll_loop_start\s+for\s*\(\s*int\s+i\s*=\s*(\d+)\s*;\s*i\s*<\s*(\d+)\s*;\s*i\s*\+\+\s*\)\s*{([\s\S]+?)}\s+#pragma unroll_loop_end/g;function zd(n){return n.replace(Jw,Kw)}function Kw(n,e,t,i){let r="";for(let s=parseInt(e);s<parseInt(t);s++)r+=i.replace(/\[\s*i\s*\]/g,"[ "+s+" ]").replace(/UNROLLED_LOOP_INDEX/g,s);return r}function Bd(n){let e=`precision ${n.precision} float;
	precision ${n.precision} int;
	precision ${n.precision} sampler2D;
	precision ${n.precision} samplerCube;
	precision ${n.precision} sampler3D;
	precision ${n.precision} sampler2DArray;
	precision ${n.precision} sampler2DShadow;
	precision ${n.precision} samplerCubeShadow;
	precision ${n.precision} sampler2DArrayShadow;
	precision ${n.precision} isampler2D;
	precision ${n.precision} isampler3D;
	precision ${n.precision} isamplerCube;
	precision ${n.precision} isampler2DArray;
	precision ${n.precision} usampler2D;
	precision ${n.precision} usampler3D;
	precision ${n.precision} usamplerCube;
	precision ${n.precision} usampler2DArray;
	`;return n.precision==="highp"?e+=`
#define HIGH_PRECISION`:n.precision==="mediump"?e+=`
#define MEDIUM_PRECISION`:n.precision==="lowp"&&(e+=`
#define LOW_PRECISION`),e}const $w={[vl]:"SHADOWMAP_TYPE_PCF",[qa]:"SHADOWMAP_TYPE_VSM"};function Qw(n){return $w[n.shadowMapType]||"SHADOWMAP_TYPE_BASIC"}const jw={[Ss]:"ENVMAP_MODE_REFRACTION"};function eE(n){return n.envMap===!1?"ENVMAP_MODE_REFLECTION":jw[n.envMapMode]||"ENVMAP_MODE_REFLECTION"}const tE={[Uf]:"ENVMAP_BLENDING_MULTIPLY",[rM]:"ENVMAP_BLENDING_MIX",[sM]:"ENVMAP_BLENDING_ADD"};function nE(n){return n.envMap===!1?"ENVMAP_BLENDING_NONE":tE[n.combine]||"ENVMAP_BLENDING_NONE"}function iE(n,e,t,i){const r=n.getContext(),s=t.defines;let a=t.vertexShader,o=t.fragmentShader;const l=Qw(t),c=t.envMapPMREM===!0?"ENVMAP_TYPE_PMREM":"ENVMAP_TYPE_CUBE",u=eE(t),f=nE(t),h=Ww(t),d=Xw(s),g=r.createProgram();let x,m,v=t.glslVersion?"#version "+t.glslVersion+`
`:"";t.isRawShaderMaterial?(x=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,d].filter(Ja).join(`
`),x.length>0&&(x+=`
`),m=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,d].filter(Ja).join(`
`),m.length>0&&(m+=`
`)):(x=[Bd(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,d,t.extensionClipCullDistance?"#define USE_CLIP_DISTANCE":"",t.batching?"#define USE_BATCHING":"",t.batchingColor?"#define USE_BATCHING_COLOR":"",t.instancing?"#define USE_INSTANCING":"",t.instancingColor?"#define USE_INSTANCING_COLOR":"",t.instancingMorph?"#define USE_INSTANCING_MORPH":"",t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.map?"#define USE_MAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+u:"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.displacementMap?"#define USE_DISPLACEMENTMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.diffuseRoughnessMap?"#define USE_DIFFUSE_ROUGHNESSMAP":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.mapUv?"#define MAP_UV "+t.mapUv:"",t.alphaMapUv?"#define ALPHAMAP_UV "+t.alphaMapUv:"",t.lightMapUv?"#define LIGHTMAP_UV "+t.lightMapUv:"",t.aoMapUv?"#define AOMAP_UV "+t.aoMapUv:"",t.emissiveMapUv?"#define EMISSIVEMAP_UV "+t.emissiveMapUv:"",t.bumpMapUv?"#define BUMPMAP_UV "+t.bumpMapUv:"",t.normalMapUv?"#define NORMALMAP_UV "+t.normalMapUv:"",t.displacementMapUv?"#define DISPLACEMENTMAP_UV "+t.displacementMapUv:"",t.metalnessMapUv?"#define METALNESSMAP_UV "+t.metalnessMapUv:"",t.roughnessMapUv?"#define ROUGHNESSMAP_UV "+t.roughnessMapUv:"",t.anisotropyMapUv?"#define ANISOTROPYMAP_UV "+t.anisotropyMapUv:"",t.clearcoatMapUv?"#define CLEARCOATMAP_UV "+t.clearcoatMapUv:"",t.clearcoatNormalMapUv?"#define CLEARCOAT_NORMALMAP_UV "+t.clearcoatNormalMapUv:"",t.clearcoatRoughnessMapUv?"#define CLEARCOAT_ROUGHNESSMAP_UV "+t.clearcoatRoughnessMapUv:"",t.diffuseRoughnessMapUv?"#define DIFFUSE_ROUGHNESSMAP_UV "+t.diffuseRoughnessMapUv:"",t.iridescenceMapUv?"#define IRIDESCENCEMAP_UV "+t.iridescenceMapUv:"",t.iridescenceThicknessMapUv?"#define IRIDESCENCE_THICKNESSMAP_UV "+t.iridescenceThicknessMapUv:"",t.sheenColorMapUv?"#define SHEEN_COLORMAP_UV "+t.sheenColorMapUv:"",t.sheenRoughnessMapUv?"#define SHEEN_ROUGHNESSMAP_UV "+t.sheenRoughnessMapUv:"",t.specularMapUv?"#define SPECULARMAP_UV "+t.specularMapUv:"",t.specularColorMapUv?"#define SPECULAR_COLORMAP_UV "+t.specularColorMapUv:"",t.specularIntensityMapUv?"#define SPECULAR_INTENSITYMAP_UV "+t.specularIntensityMapUv:"",t.transmissionMapUv?"#define TRANSMISSIONMAP_UV "+t.transmissionMapUv:"",t.thicknessMapUv?"#define THICKNESSMAP_UV "+t.thicknessMapUv:"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexNormals?"#define HAS_NORMAL":"",t.vertexColors?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.flatShading?"#define FLAT_SHADED":"",t.skinning?"#define USE_SKINNING":"",t.morphTargets?"#define USE_MORPHTARGETS":"",t.morphNormals&&t.flatShading===!1?"#define USE_MORPHNORMALS":"",t.morphColors?"#define USE_MORPHCOLORS":"",t.morphTargetsCount>0?"#define MORPHTARGETS_TEXTURE_STRIDE "+t.morphTextureStride:"",t.morphTargetsCount>0?"#define MORPHTARGETS_COUNT "+t.morphTargetsCount:"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+l:"",t.sizeAttenuation?"#define USE_SIZEATTENUATION":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 modelMatrix;","uniform mat4 modelViewMatrix;","uniform mat4 projectionMatrix;","uniform mat4 viewMatrix;","uniform mat3 normalMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;","#ifdef USE_INSTANCING","	attribute mat4 instanceMatrix;","#endif","#ifdef USE_INSTANCING_COLOR","	attribute vec3 instanceColor;","#endif","#ifdef USE_INSTANCING_MORPH","	uniform sampler2D morphTexture;","#endif","attribute vec3 position;","attribute vec3 normal;","attribute vec2 uv;","#ifdef USE_UV1","	attribute vec2 uv1;","#endif","#ifdef USE_UV2","	attribute vec2 uv2;","#endif","#ifdef USE_UV3","	attribute vec2 uv3;","#endif","#ifdef USE_TANGENT","	attribute vec4 tangent;","#endif","#if defined( USE_COLOR_ALPHA )","	attribute vec4 color;","#elif defined( USE_COLOR )","	attribute vec3 color;","#endif","#ifdef USE_SKINNING","	attribute vec4 skinIndex;","	attribute vec4 skinWeight;","#endif",`
`].filter(Ja).join(`
`),m=[Bd(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,d,t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.alphaToCoverage?"#define ALPHA_TO_COVERAGE":"",t.map?"#define USE_MAP":"",t.matcap?"#define USE_MATCAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+c:"",t.envMap?"#define "+u:"",t.envMap?"#define "+f:"",t.envMapPMREM?"#define ENVMAP_MAX_LOD "+t.envMapMaxLod+".0":"",t.envMapPMREM?"#define ENVMAP_SIZE "+t.envMapSize+".0":"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.packedNormalMap?"#define USE_PACKED_NORMALMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoat?"#define USE_CLEARCOAT":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.diffuseRoughness?"#define USE_DIFFUSE_ROUGHNESS":"",t.diffuseRoughnessMap?"#define USE_DIFFUSE_ROUGHNESSMAP":"",t.dispersion?"#define USE_DISPERSION":"",t.retroreflection?"#define USE_RETROREFLECTION":"",t.iridescence?"#define USE_IRIDESCENCE":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaTest?"#define USE_ALPHATEST":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.sheen?"#define USE_SHEEN":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors||t.instancingColor?"#define USE_COLOR":"",t.vertexAlphas||t.batchingColor?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.gradientMap?"#define USE_GRADIENTMAP":"",t.flatShading?"#define FLAT_SHADED":"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+l:"",t.premultipliedAlpha?"#define PREMULTIPLIED_ALPHA":"",t.decodeVideoTexture?"#define DECODE_VIDEO_TEXTURE":"",t.decodeVideoTextureEmissive?"#define DECODE_VIDEO_TEXTURE_EMISSIVE":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 viewMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;",t.toneMapping!==mr?"#define TONE_MAPPING":"",t.toneMapping!==mr?xt.tonemapping_pars_fragment:"",t.toneMapping!==mr?Hw("toneMapping",t.toneMapping):"",t.dithering?"#define DITHERING":"",t.opaque?"#define OPAQUE":"",xt.colorspace_pars_fragment,kw("linearToOutputTexel",t.outputColorSpace),Vw(),t.useDepthPacking?"#define DEPTH_PACKING "+t.depthPacking:"",`
`].filter(Ja).join(`
`)),a=sf(a),a=Fd(a,t),a=Od(a,t),o=sf(o),o=Fd(o,t),o=Od(o,t),a=zd(a),o=zd(o),t.isRawShaderMaterial!==!0&&(v=`#version 300 es
`,x=[h,"#define attribute in","#define varying out","#define texture2D texture"].join(`
`)+`
`+x,m=["#define varying in",t.glslVersion===Fh?"":"layout(location = 0) out highp vec4 pc_fragColor;",t.glslVersion===Fh?"":"#define gl_FragColor pc_fragColor","#define gl_FragDepthEXT gl_FragDepth","#define texture2D texture","#define textureCube texture","#define texture2DProj textureProj","#define texture2DLodEXT textureLod","#define texture2DProjLodEXT textureProjLod","#define textureCubeLodEXT textureLod","#define texture2DGradEXT textureGrad","#define texture2DProjGradEXT textureProjGrad","#define textureCubeGradEXT textureGrad"].join(`
`)+`
`+m);const M=v+x+a,E=v+m+o,S=Nd(r,r.VERTEX_SHADER,M),R=Nd(r,r.FRAGMENT_SHADER,E);r.attachShader(g,S),r.attachShader(g,R),t.index0AttributeName!==void 0?r.bindAttribLocation(g,0,t.index0AttributeName):t.hasPositionAttribute===!0&&r.bindAttribLocation(g,0,"position"),r.linkProgram(g);function w(C){if(n.debug.checkShaderErrors){const I=r.getProgramInfoLog(g)||"",z=r.getShaderInfoLog(S)||"",D=r.getShaderInfoLog(R)||"",G=I.trim(),k=z.trim(),se=D.trim();let H=!0,ne=!0;if(r.getProgramParameter(g,r.LINK_STATUS)===!1)if(H=!1,typeof n.debug.onShaderError=="function")n.debug.onShaderError(r,g,S,R);else{const j=Ud(r,S,"vertex"),fe=Ud(r,R,"fragment");Ct("WebGLProgram: Shader Error "+r.getError()+" - VALIDATE_STATUS "+r.getProgramParameter(g,r.VALIDATE_STATUS)+`

Material Name: `+C.name+`
Material Type: `+C.type+`

Program Info Log: `+G+`
`+j+`
`+fe)}else G!==""?pt("WebGLProgram: Program Info Log:",G):(k===""||se==="")&&(ne=!1);ne&&(C.diagnostics={runnable:H,programLog:G,vertexShader:{log:k,prefix:x},fragmentShader:{log:se,prefix:m}})}r.deleteShader(S),r.deleteShader(R),_=new bl(r,g),b=qw(r,g)}let _;this.getUniforms=function(){return _===void 0&&w(this),_};let b;this.getAttributes=function(){return b===void 0&&w(this),b};let U=t.rendererExtensionParallelShaderCompile===!1;return this.isReady=function(){return U===!1&&(U=r.getProgramParameter(g,Fw)),U},this.destroy=function(){i.releaseStatesOfProgram(this),r.deleteProgram(g),this.program=void 0},this.type=t.shaderType,this.name=t.shaderName,this.id=Ow++,this.cacheKey=e,this.usedTimes=1,this.program=g,this.vertexShader=S,this.fragmentShader=R,this}let rE=0;class sE{constructor(){this.shaderCache=new Map,this.materialCache=new Map}update(e,t,i){const r=this._getShaderCacheForMaterial(e);return r.has(t)===!1&&(r.add(t),t.usedTimes++),r.has(i)===!1&&(r.add(i),i.usedTimes++),this}remove(e){const t=this.materialCache.get(e);for(const i of t)i.usedTimes--,i.usedTimes===0&&this.shaderCache.delete(i.code);return this.materialCache.delete(e),this}getVertexShaderStage(e){return this._getShaderStage(e.vertexShader)}getFragmentShaderStage(e){return this._getShaderStage(e.fragmentShader)}dispose(){this.shaderCache.clear(),this.materialCache.clear()}_getShaderCacheForMaterial(e){const t=this.materialCache;let i=t.get(e);return i===void 0&&(i=new Set,t.set(e,i)),i}_getShaderStage(e){const t=this.shaderCache;let i=t.get(e);return i===void 0&&(i=new aE(e),t.set(e,i)),i}}class aE{constructor(e){this.id=rE++,this.code=e,this.usedTimes=0}}function oE(n){return n===ys||n===Ul||n===Fl}function lE(n,e,t,i,r,s){const a=new Pm,o=new sE,l=new Set,c=[],u=new Map,f=i.logarithmicDepthBuffer,h={MeshDepthMaterial:"depth",MeshDistanceMaterial:"distance",MeshNormalMaterial:"normal",MeshBasicMaterial:"basic",MeshLambertMaterial:"lambert",MeshPhongMaterial:"phong",MeshToonMaterial:"toon",MeshStandardMaterial:"physical",MeshPhysicalMaterial:"physical",MeshMatcapMaterial:"matcap",LineBasicMaterial:"basic",LineDashedMaterial:"dashed",PointsMaterial:"points",ShadowMaterial:"shadow",SpriteMaterial:"sprite"};function d(_){return l.add(_),_===0?"uv":`uv${_}`}function g(_,b,U,C,I,z){const D=C.fog,G=I.geometry,k=_.isMeshStandardMaterial||_.isMeshLambertMaterial||_.isMeshPhongMaterial?C.environment:null,se=_.isMeshStandardMaterial||_.isMeshLambertMaterial&&!_.envMap||_.isMeshPhongMaterial&&!_.envMap,H=e.get(_.envMap||k,se),ne=h[_.type];let j=i.precision;_.precision!==null&&(j=i.getMaxPrecision(_.precision),j!==_.precision&&pt("WebGLProgram.getParameters:",_.precision,"not supported, using",j,"instead."));const fe=G.morphAttributes.position||G.morphAttributes.normal||G.morphAttributes.color,ie=fe!==void 0?fe.length:0;let _e=0;G.morphAttributes.position!==void 0&&(_e=1),G.morphAttributes.normal!==void 0&&(_e=2),G.morphAttributes.color!==void 0&&(_e=3);let Se,O,re,ge;if(ne){const Ye=Hi[ne];Se=Ye.vertexShader,O=Ye.fragmentShader}else{Se=_.vertexShader,O=_.fragmentShader;const Ye=o.getVertexShaderStage(_),_t=o.getFragmentShaderStage(_);o.update(_,Ye,_t),re=Ye.id,ge=_t.id}const xe=n.getRenderTarget(),W=n.state.buffers.depth.getReversed(),V=I.isInstancedMesh===!0,J=I.isBatchedMesh===!0,q=!!_.map,B=!!_.matcap,$=!!H,T=$&&H.isPMREMTexture===!0,N=!!_.aoMap,Q=!!_.lightMap,Z=!!_.bumpMap&&_.wireframe===!1,ee=!!_.normalMap,pe=!!_.displacementMap,ae=!!_.emissiveMap,ye=!!_.metalnessMap,he=!!_.roughnessMap,le=_.anisotropy>0,L=_.clearcoat>0,Oe=_.diffuseRoughness>0,Ne=_.dispersion>0,Ce=_.retroreflectivity>0,Me=_.iridescence>0,Ue=_.sheen>0,ke=_.transmission>0,$e=le&&!!_.anisotropyMap,P=L&&!!_.clearcoatMap,y=L&&!!_.clearcoatNormalMap,te=L&&!!_.clearcoatRoughnessMap,Ae=Oe&&!!_.diffuseRoughnessMap,Ee=Me&&!!_.iridescenceMap,ze=Me&&!!_.iridescenceThicknessMap,Fe=Ue&&!!_.sheenColorMap,be=Ue&&!!_.sheenRoughnessMap,Te=!!_.specularMap,He=!!_.specularColorMap,Qe=!!_.specularIntensityMap,F=ke&&!!_.transmissionMap,we=ke&&!!_.thicknessMap,Le=!!_.gradientMap,Be=!!_.alphaMap,Xe=_.alphaTest>0,qe=!!_.alphaHash,ht=!!_.extensions;let Ie=mr;_.toneMapped&&(xe===null||xe.isXRRenderTarget===!0)&&(Ie=n.toneMapping);const vt=T?H.isCompressedCubeTexture?H.image[0].mipmaps:H.mipmaps:null,st={shaderID:ne,shaderType:_.type,shaderName:_.name,vertexShader:Se,fragmentShader:O,defines:_.defines,customVertexShaderID:re,customFragmentShaderID:ge,isRawShaderMaterial:_.isRawShaderMaterial===!0,glslVersion:_.glslVersion,precision:j,batching:J,batchingColor:J&&I._colorsTexture!==null,instancing:V,instancingColor:V&&I.instanceColor!==null,instancingMorph:V&&I.morphTexture!==null,outputColorSpace:xe===null?n.outputColorSpace:xe.isXRRenderTarget===!0?xe.texture.colorSpace:Tt.workingColorSpace,alphaToCoverage:!!_.alphaToCoverage,map:q,matcap:B,envMap:$,envMapMode:$&&H.mapping,envMapPMREM:T,envMapMaxLod:T?vt.length-1:null,envMapSize:T?vt[0].width:null,aoMap:N,lightMap:Q,bumpMap:Z,normalMap:ee,displacementMap:pe,emissiveMap:ae,normalMapObjectSpace:ee&&_.normalMapType===lM,normalMapTangentSpace:ee&&_.normalMapType===Ol,packedNormalMap:ee&&_.normalMapType===Ol&&oE(_.normalMap.format),metalnessMap:ye,roughnessMap:he,anisotropy:le,anisotropyMap:$e,clearcoat:L,clearcoatMap:P,clearcoatNormalMap:y,clearcoatRoughnessMap:te,diffuseRoughness:Oe,diffuseRoughnessMap:Ae,dispersion:Ne,retroreflection:Ce,iridescence:Me,iridescenceMap:Ee,iridescenceThicknessMap:ze,sheen:Ue,sheenColorMap:Fe,sheenRoughnessMap:be,specularMap:Te,specularColorMap:He,specularIntensityMap:Qe,transmission:ke,transmissionMap:F,thicknessMap:we,gradientMap:Le,opaque:_.transparent===!1&&_.blending===Qa&&_.alphaToCoverage===!1,alphaMap:Be,alphaTest:Xe,alphaHash:qe,combine:_.combine,mapUv:q&&d(_.map.channel),aoMapUv:N&&d(_.aoMap.channel),lightMapUv:Q&&d(_.lightMap.channel),bumpMapUv:Z&&d(_.bumpMap.channel),normalMapUv:ee&&d(_.normalMap.channel),displacementMapUv:pe&&d(_.displacementMap.channel),emissiveMapUv:ae&&d(_.emissiveMap.channel),metalnessMapUv:ye&&d(_.metalnessMap.channel),roughnessMapUv:he&&d(_.roughnessMap.channel),anisotropyMapUv:$e&&d(_.anisotropyMap.channel),clearcoatMapUv:P&&d(_.clearcoatMap.channel),clearcoatNormalMapUv:y&&d(_.clearcoatNormalMap.channel),clearcoatRoughnessMapUv:te&&d(_.clearcoatRoughnessMap.channel),diffuseRoughnessMapUv:Ae&&d(_.diffuseRoughnessMap.channel),iridescenceMapUv:Ee&&d(_.iridescenceMap.channel),iridescenceThicknessMapUv:ze&&d(_.iridescenceThicknessMap.channel),sheenColorMapUv:Fe&&d(_.sheenColorMap.channel),sheenRoughnessMapUv:be&&d(_.sheenRoughnessMap.channel),specularMapUv:Te&&d(_.specularMap.channel),specularColorMapUv:He&&d(_.specularColorMap.channel),specularIntensityMapUv:Qe&&d(_.specularIntensityMap.channel),transmissionMapUv:F&&d(_.transmissionMap.channel),thicknessMapUv:we&&d(_.thicknessMap.channel),alphaMapUv:Be&&d(_.alphaMap.channel),vertexTangents:!!G.attributes.tangent&&(ee||le),vertexNormals:!!G.attributes.normal,vertexColors:_.vertexColors,vertexAlphas:_.vertexColors===!0&&!!G.attributes.color&&G.attributes.color.itemSize===4,pointsUvs:I.isPoints===!0&&!!G.attributes.uv&&(q||Be),fog:!!D,useFog:_.fog===!0,fogExp2:!!D&&D.isFogExp2,flatShading:_.wireframe===!1&&(_.flatShading===!0||G.attributes.normal===void 0&&ee===!1&&(_.isMeshLambertMaterial||_.isMeshPhongMaterial||_.isMeshStandardMaterial||_.isMeshPhysicalMaterial)),sizeAttenuation:_.sizeAttenuation===!0,logarithmicDepthBuffer:f,reversedDepthBuffer:W,skinning:I.isSkinnedMesh===!0,hasPositionAttribute:G.attributes.position!==void 0,morphTargets:G.morphAttributes.position!==void 0,morphNormals:G.morphAttributes.normal!==void 0,morphColors:G.morphAttributes.color!==void 0,morphTargetsCount:ie,morphTextureStride:_e,numSunLights:b.sun.length,numDirLights:b.directional.length,numPointLights:b.point.length,numSpotLights:b.spot.length,numSpotLightMaps:b.spotLightMap.length,numRectAreaLights:b.rectArea.length,numHemiLights:b.hemi.length,numSunLightShadows:b.sunShadowMap.length,numDirLightShadows:b.directionalShadowMap.length,numPointLightShadows:b.pointShadowMap.length,numSpotLightShadows:b.spotShadowMap.length,numSpotLightShadowsWithMaps:b.numSpotLightShadowsWithMaps,numLightProbeGrids:z.filter(Ye=>Ye.texture!==null).length,numClippingPlanes:s.numPlanes,numClipIntersection:s.numIntersection,dithering:_.dithering,shadowMapEnabled:n.shadowMap.enabled&&U.length>0,shadowMapType:n.shadowMap.type,toneMapping:Ie,decodeVideoTexture:q&&_.map.isVideoTexture===!0&&Tt.getTransfer(_.map.colorSpace)===Ot,decodeVideoTextureEmissive:ae&&_.emissiveMap.isVideoTexture===!0&&Tt.getTransfer(_.emissiveMap.colorSpace)===Ot,premultipliedAlpha:_.premultipliedAlpha,doubleSided:_.side===jn,flipSided:_.side===Bn,useDepthPacking:_.depthPacking>=0,depthPacking:_.depthPacking||0,index0AttributeName:_.index0AttributeName,extensionClipCullDistance:ht&&_.extensions.clipCullDistance===!0&&t.has("WEBGL_clip_cull_distance"),extensionMultiDraw:(ht&&_.extensions.multiDraw===!0||J)&&t.has("WEBGL_multi_draw"),rendererExtensionParallelShaderCompile:t.has("KHR_parallel_shader_compile"),customProgramCacheKey:_.customProgramCacheKey()};return st.vertexUv1s=l.has(1),st.vertexUv2s=l.has(2),st.vertexUv3s=l.has(3),l.clear(),st}function x(_){const b=[];if(_.shaderID?b.push(_.shaderID):(b.push(_.customVertexShaderID),b.push(_.customFragmentShaderID)),_.defines!==void 0)for(const U in _.defines)b.push(U),b.push(_.defines[U]);return _.isRawShaderMaterial===!1&&(m(b,_),v(b,_)),b.push(_.customProgramCacheKey),b.join()}function m(_,b){_.push(b.precision),_.push(b.outputColorSpace),_.push(b.envMapMode),_.push(b.envMapPMREM),_.push(b.envMapMaxLod),_.push(b.envMapSize),_.push(b.mapUv),_.push(b.alphaMapUv),_.push(b.lightMapUv),_.push(b.aoMapUv),_.push(b.bumpMapUv),_.push(b.normalMapUv),_.push(b.displacementMapUv),_.push(b.emissiveMapUv),_.push(b.metalnessMapUv),_.push(b.roughnessMapUv),_.push(b.anisotropyMapUv),_.push(b.clearcoatMapUv),_.push(b.clearcoatNormalMapUv),_.push(b.clearcoatRoughnessMapUv),_.push(b.diffuseRoughnessMapUv),_.push(b.iridescenceMapUv),_.push(b.iridescenceThicknessMapUv),_.push(b.sheenColorMapUv),_.push(b.sheenRoughnessMapUv),_.push(b.specularMapUv),_.push(b.specularColorMapUv),_.push(b.specularIntensityMapUv),_.push(b.transmissionMapUv),_.push(b.thicknessMapUv),_.push(b.combine),_.push(b.fogExp2),_.push(b.sizeAttenuation),_.push(b.morphTargetsCount),_.push(b.numSunLights),_.push(b.numDirLights),_.push(b.numPointLights),_.push(b.numSpotLights),_.push(b.numSpotLightMaps),_.push(b.numHemiLights),_.push(b.numRectAreaLights),_.push(b.numSunLightShadows),_.push(b.numDirLightShadows),_.push(b.numPointLightShadows),_.push(b.numSpotLightShadows),_.push(b.numSpotLightShadowsWithMaps),_.push(b.numLightProbeGrids),_.push(b.shadowMapType),_.push(b.toneMapping),_.push(b.numClippingPlanes),_.push(b.numClipIntersection),_.push(b.depthPacking)}function v(_,b){a.disableAll(),b.instancing&&a.enable(0),b.instancingColor&&a.enable(1),b.instancingMorph&&a.enable(2),b.matcap&&a.enable(3),b.envMap&&a.enable(4),b.normalMapObjectSpace&&a.enable(5),b.normalMapTangentSpace&&a.enable(6),b.clearcoat&&a.enable(7),b.iridescence&&a.enable(8),b.alphaTest&&a.enable(9),b.vertexColors&&a.enable(10),b.vertexAlphas&&a.enable(11),b.vertexUv1s&&a.enable(12),b.vertexUv2s&&a.enable(13),b.vertexUv3s&&a.enable(14),b.vertexTangents&&a.enable(15),b.anisotropy&&a.enable(16),b.alphaHash&&a.enable(17),b.batching&&a.enable(18),b.dispersion&&a.enable(19),b.retroreflection&&a.enable(24),b.diffuseRoughness&&a.enable(25),b.batchingColor&&a.enable(20),b.gradientMap&&a.enable(21),b.packedNormalMap&&a.enable(22),b.vertexNormals&&a.enable(23),_.push(a.mask),a.disableAll(),b.fog&&a.enable(0),b.useFog&&a.enable(1),b.flatShading&&a.enable(2),b.logarithmicDepthBuffer&&a.enable(3),b.reversedDepthBuffer&&a.enable(4),b.skinning&&a.enable(5),b.morphTargets&&a.enable(6),b.morphNormals&&a.enable(7),b.morphColors&&a.enable(8),b.premultipliedAlpha&&a.enable(9),b.shadowMapEnabled&&a.enable(10),b.doubleSided&&a.enable(11),b.flipSided&&a.enable(12),b.useDepthPacking&&a.enable(13),b.dithering&&a.enable(14),b.transmission&&a.enable(15),b.sheen&&a.enable(16),b.opaque&&a.enable(17),b.pointsUvs&&a.enable(18),b.decodeVideoTexture&&a.enable(19),b.decodeVideoTextureEmissive&&a.enable(20),b.alphaToCoverage&&a.enable(21),b.numLightProbeGrids>0&&a.enable(22),b.hasPositionAttribute&&a.enable(23),_.push(a.mask)}function M(_){const b=h[_.type];let U;if(b){const C=Hi[b];U=T1.clone(C.uniforms)}else U=_.uniforms;return U}function E(_,b){let U=u.get(b);return U!==void 0?++U.usedTimes:(U=new iE(n,b,_,r),c.push(U),u.set(b,U)),U}function S(_){if(--_.usedTimes===0){const b=c.indexOf(_);c[b]=c[c.length-1],c.pop(),u.delete(_.cacheKey),_.destroy()}}function R(_){o.remove(_)}function w(){o.dispose()}return{getParameters:g,getProgramCacheKey:x,getUniforms:M,acquireProgram:E,releaseProgram:S,releaseShaderCache:R,programs:c,dispose:w}}function cE(){let n=new WeakMap;function e(a){return n.has(a)}function t(a){let o=n.get(a);return o===void 0&&(o={},n.set(a,o)),o}function i(a){n.delete(a)}function r(a,o,l){n.get(a)[o]=l}function s(){n=new WeakMap}return{has:e,get:t,remove:i,update:r,dispose:s}}function uE(n,e){return n.groupOrder!==e.groupOrder?n.groupOrder-e.groupOrder:n.renderOrder!==e.renderOrder?n.renderOrder-e.renderOrder:n.material.id!==e.material.id?n.material.id-e.material.id:n.materialVariant!==e.materialVariant?n.materialVariant-e.materialVariant:n.z!==e.z?n.z-e.z:n.id-e.id}function kd(n,e){return n.groupOrder!==e.groupOrder?n.groupOrder-e.groupOrder:n.renderOrder!==e.renderOrder?n.renderOrder-e.renderOrder:n.z!==e.z?e.z-n.z:n.id-e.id}function Gd(){const n=[];let e=0;const t=[],i=[],r=[];function s(){e=0,t.length=0,i.length=0,r.length=0}function a(h){let d=0;return h.isInstancedMesh&&(d+=2),h.isSkinnedMesh&&(d+=1),d}function o(h,d,g,x,m,v){let M=n[e];return M===void 0?(M={id:h.id,object:h,geometry:d,material:g,materialVariant:a(h),groupOrder:x,renderOrder:h.renderOrder,z:m,group:v},n[e]=M):(M.id=h.id,M.object=h,M.geometry=d,M.material=g,M.materialVariant=a(h),M.groupOrder=x,M.renderOrder=h.renderOrder,M.z=m,M.group=v),e++,M}function l(h,d,g,x,m,v,M){M.reversedDepth===!0&&(m=-m);const E=o(h,d,g,x,m,v);g.transmission>0?i.push(E):g.transparent===!0?r.push(E):t.push(E)}function c(h,d,g,x,m,v){const M=o(h,d,g,x,m,v);g.transmission>0?i.unshift(M):g.transparent===!0?r.unshift(M):t.unshift(M)}function u(h,d){t.length>1&&t.sort(h||uE),i.length>1&&i.sort(d||kd),r.length>1&&r.sort(d||kd)}function f(){for(let h=e,d=n.length;h<d;h++){const g=n[h];if(g.id===null)break;g.id=null,g.object=null,g.geometry=null,g.material=null,g.group=null}}return{opaque:t,transmissive:i,transparent:r,init:s,push:l,unshift:c,finish:f,sort:u}}function fE(){let n=new WeakMap;function e(i,r){const s=n.get(i);let a;return s===void 0?(a=new Gd,n.set(i,[a])):r>=s.length?(a=new Gd,s.push(a)):a=s[r],a}function t(){n=new WeakMap}return{get:e,dispose:t}}function hE(){const n={};return{get:function(e){if(n[e.id]!==void 0)return n[e.id];let t;switch(e.type){case"SunLight":case"DirectionalLight":t={direction:new K,color:new bt};break;case"SpotLight":t={position:new K,direction:new K,color:new bt,distance:0,coneCos:0,penumbraCos:0,decay:0};break;case"PointLight":t={position:new K,color:new bt,distance:0,decay:0};break;case"HemisphereLight":t={direction:new K,skyColor:new bt,groundColor:new bt};break;case"RectAreaLight":t={color:new bt,position:new K,halfWidth:new K,halfHeight:new K};break}return n[e.id]=t,t}}}function dE(){const n={};return{get:function(e){if(n[e.id]!==void 0)return n[e.id];let t;switch(e.type){case"SunLight":case"DirectionalLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Ge};break;case"SpotLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Ge};break;case"PointLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Ge,shadowCameraNear:1,shadowCameraFar:1e3};break}return n[e.id]=t,t}}}let pE=0;function mE(n,e){return(e.castShadow?2:0)-(n.castShadow?2:0)+(e.map?1:0)-(n.map?1:0)}function vE(n){const e=new hE,t=dE(),i={version:0,hash:{sunLength:-1,directionalLength:-1,pointLength:-1,spotLength:-1,rectAreaLength:-1,hemiLength:-1,numSunShadows:-1,numDirectionalShadows:-1,numPointShadows:-1,numSpotShadows:-1,numSpotMaps:-1},ambient:[0,0,0],sun:[],sunShadow:[],sunShadowMap:[],sunShadowMatrix:[],sunShadowCascade:[],directional:[],directionalShadow:[],directionalShadowMap:[],directionalShadowMatrix:[],spot:[],spotLightMap:[],spotShadow:[],spotShadowMap:[],spotLightMatrix:[],rectArea:[],rectAreaLTC1:null,rectAreaLTC2:null,point:[],pointShadow:[],pointShadowMap:[],pointShadowMatrix:[],hemi:[],numSpotLightShadowsWithMaps:0},r=new K,s=new Ft,a=new Ft;function o(c){let u=0,f=0,h=0,d=0,g=0,x=0,m=0,v=0,M=0,E=0,S=0,R=0,w=0,_=0,b=0,U=0;c.sort(mE);for(let I=0,z=c.length;I<z;I++){const D=c[I],G=D.color,k=D.intensity,se=D.distance;let H=null;if(D.shadow&&D.shadow.map&&(D.shadow.map.texture.format===ys?H=D.shadow.map.texture:H=D.shadow.map.depthTexture||D.shadow.map.texture),D.isAmbientLight)u+=G.r*k,f+=G.g*k,h+=G.b*k;else if(D.isSunLight){const ne=e.get(D);if(ne.color.copy(D.color).multiplyScalar(D.intensity),D.castShadow){const j=D.shadow,fe=t.get(D);fe.shadowIntensity=j.intensity,fe.shadowBias=j.bias,fe.shadowNormalBias=j.normalBias,fe.shadowRadius=j.radius,fe.shadowMapSize.copy(j.mapSize).multiply(j.getFrameExtents()),i.sunShadow[g]=fe,i.sunShadowMap[g]=H;const ie=j.getViewportCount();for(let _e=0;_e<ie;_e++)i.sunShadowMatrix[x+_e]=j.getMatrix(_e),i.sunShadowCascade[x+_e]=j._cascadeData[_e];x+=ie,g++}i.sun[d]=ne,d++}else if(D.isDirectionalLight){const ne=e.get(D);if(ne.color.copy(D.color).multiplyScalar(D.intensity),D.castShadow){const j=D.shadow,fe=t.get(D);fe.shadowIntensity=j.intensity,fe.shadowBias=j.bias,fe.shadowNormalBias=j.normalBias,fe.shadowRadius=j.radius,fe.shadowMapSize=j.mapSize,i.directionalShadow[m]=fe,i.directionalShadowMap[m]=H,i.directionalShadowMatrix[m]=D.shadow.matrix,R++}i.directional[m]=ne,m++}else if(D.isSpotLight){const ne=e.get(D);ne.position.setFromMatrixPosition(D.matrixWorld),ne.color.copy(G).multiplyScalar(k),ne.distance=se,ne.coneCos=Math.cos(D.angle),ne.penumbraCos=Math.cos(D.angle*(1-D.penumbra)),ne.decay=D.decay,i.spot[M]=ne;const j=D.shadow;if(D.map&&(i.spotLightMap[b]=D.map,b++,j.updateMatrices(D),D.castShadow&&U++),i.spotLightMatrix[M]=j.matrix,D.castShadow){const fe=t.get(D);fe.shadowIntensity=j.intensity,fe.shadowBias=j.bias,fe.shadowNormalBias=j.normalBias,fe.shadowRadius=j.radius,fe.shadowMapSize=j.mapSize,i.spotShadow[M]=fe,i.spotShadowMap[M]=H,_++}M++}else if(D.isRectAreaLight){const ne=e.get(D);ne.color.copy(G).multiplyScalar(k),ne.halfWidth.set(D.width*.5,0,0),ne.halfHeight.set(0,D.height*.5,0),i.rectArea[E]=ne,E++}else if(D.isPointLight){const ne=e.get(D);if(ne.color.copy(D.color).multiplyScalar(D.intensity),ne.distance=D.distance,ne.decay=D.decay,D.castShadow){const j=D.shadow,fe=t.get(D);fe.shadowIntensity=j.intensity,fe.shadowBias=j.bias,fe.shadowNormalBias=j.normalBias,fe.shadowRadius=j.radius,fe.shadowMapSize=j.mapSize,fe.shadowCameraNear=j.camera.near,fe.shadowCameraFar=j.camera.far,i.pointShadow[v]=fe,i.pointShadowMap[v]=H,i.pointShadowMatrix[v]=D.shadow.matrix,w++}i.point[v]=ne,v++}else if(D.isHemisphereLight){const ne=e.get(D);ne.skyColor.copy(D.color).multiplyScalar(k),ne.groundColor.copy(D.groundColor).multiplyScalar(k),i.hemi[S]=ne,S++}}E>0&&(n.has("OES_texture_float_linear")===!0?(i.rectAreaLTC1=Ze.LTC_FLOAT_1,i.rectAreaLTC2=Ze.LTC_FLOAT_2):(i.rectAreaLTC1=Ze.LTC_HALF_1,i.rectAreaLTC2=Ze.LTC_HALF_2)),i.ambient[0]=u,i.ambient[1]=f,i.ambient[2]=h;const C=i.hash;(C.sunLength!==d||C.directionalLength!==m||C.pointLength!==v||C.spotLength!==M||C.rectAreaLength!==E||C.hemiLength!==S||C.numSunShadows!==g||C.numDirectionalShadows!==R||C.numPointShadows!==w||C.numSpotShadows!==_||C.numSpotMaps!==b)&&(i.sun.length=d,i.directional.length=m,i.spot.length=M,i.rectArea.length=E,i.point.length=v,i.hemi.length=S,i.sunShadow.length=g,i.sunShadowMap.length=g,i.sunShadowMatrix.length=x,i.sunShadowCascade.length=x,i.directionalShadow.length=R,i.directionalShadowMap.length=R,i.directionalShadowMatrix.length=R,i.pointShadow.length=w,i.pointShadowMap.length=w,i.pointShadowMatrix.length=w,i.spotShadow.length=_,i.spotShadowMap.length=_,i.spotLightMatrix.length=_+b-U,i.spotLightMap.length=b,i.numSpotLightShadowsWithMaps=U,C.sunLength=d,C.directionalLength=m,C.pointLength=v,C.spotLength=M,C.rectAreaLength=E,C.hemiLength=S,C.numSunShadows=g,C.numDirectionalShadows=R,C.numPointShadows=w,C.numSpotShadows=_,C.numSpotMaps=b,i.version=pE++)}function l(c,u){let f=0,h=0,d=0,g=0,x=0,m=0;const v=u.matrixWorldInverse;for(let M=0,E=c.length;M<E;M++){const S=c[M];if(S.isSunLight){const R=i.sun[f];R.direction.setFromMatrixPosition(S.matrixWorld),R.direction.transformDirection(v),f++}else if(S.isDirectionalLight){const R=i.directional[h];R.direction.setFromMatrixPosition(S.matrixWorld),r.setFromMatrixPosition(S.target.matrixWorld),R.direction.sub(r),R.direction.transformDirection(v),h++}else if(S.isSpotLight){const R=i.spot[g];R.position.setFromMatrixPosition(S.matrixWorld),R.position.applyMatrix4(v),R.direction.setFromMatrixPosition(S.matrixWorld),r.setFromMatrixPosition(S.target.matrixWorld),R.direction.sub(r),R.direction.transformDirection(v),g++}else if(S.isRectAreaLight){const R=i.rectArea[x];R.position.setFromMatrixPosition(S.matrixWorld),R.position.applyMatrix4(v),a.identity(),s.copy(S.matrixWorld),s.premultiply(v),a.extractRotation(s),R.halfWidth.set(S.width*.5,0,0),R.halfHeight.set(0,S.height*.5,0),R.halfWidth.applyMatrix4(a),R.halfHeight.applyMatrix4(a),x++}else if(S.isPointLight){const R=i.point[d];R.position.setFromMatrixPosition(S.matrixWorld),R.position.applyMatrix4(v),d++}else if(S.isHemisphereLight){const R=i.hemi[m];R.direction.setFromMatrixPosition(S.matrixWorld),R.direction.transformDirection(v),m++}}}return{setup:o,setupView:l,state:i}}function Hd(n){const e=new vE(n),t=[],i=[],r=[];function s(f){u.camera=f,t.length=0,i.length=0,r.length=0}function a(f){f.isLightProbeGrid?r.push(f):t.push(f)}function o(f){i.push(f)}function l(){e.setup(t),r.sort((f,h)=>f.priority-h.priority||f.id-h.id)}function c(f){e.setupView(t,f)}const u={lightsArray:t,shadowsArray:i,lightProbeGridArray:r,camera:null,lights:e,transmissionRenderTarget:{},textureUnits:0};return{init:s,state:u,setupLights:l,setupLightsView:c,pushLight:a,pushShadow:o}}function gE(n){let e=new WeakMap;function t(r,s=0){const a=e.get(r);let o;return a===void 0?(o=new Hd(n),e.set(r,[o])):s>=a.length?(o=new Hd(n),a.push(o)):o=a[s],o}function i(){e=new WeakMap}return{get:t,dispose:i}}const _E=`void main() {
	gl_Position = vec4( position, 1.0 );
}`,xE=`uniform sampler2D shadow_pass;
uniform vec2 resolution;
uniform float radius;
void main() {
	const float samples = float( VSM_SAMPLES );
	float mean = 0.0;
	float squared_mean = 0.0;
	float uvStride = samples <= 1.0 ? 0.0 : 2.0 / ( samples - 1.0 );
	float uvStart = samples <= 1.0 ? 0.0 : - 1.0;
	for ( float i = 0.0; i < samples; i ++ ) {
		float uvOffset = uvStart + i * uvStride;
		#ifdef HORIZONTAL_PASS
			vec2 distribution = textureLod( shadow_pass, ( gl_FragCoord.xy + vec2( uvOffset, 0.0 ) * radius ) / resolution, 0.0 ).rg;
			mean += distribution.x;
			squared_mean += distribution.y * distribution.y + distribution.x * distribution.x;
		#else
			float depth = textureLod( shadow_pass, ( gl_FragCoord.xy + vec2( 0.0, uvOffset ) * radius ) / resolution, 0.0 ).r;
			mean += depth;
			squared_mean += depth * depth;
		#endif
	}
	mean = mean / samples;
	squared_mean = squared_mean / samples;
	float std_dev = sqrt( max( 0.0, squared_mean - mean * mean ) );
	gl_FragColor = vec4( mean, std_dev, 0.0, 1.0 );
}`,ME=[new K(1,0,0),new K(-1,0,0),new K(0,1,0),new K(0,-1,0),new K(0,0,1),new K(0,0,-1)],SE=[new K(0,-1,0),new K(0,-1,0),new K(0,0,1),new K(0,0,-1),new K(0,-1,0),new K(0,-1,0)],Vd=new Ft,ka=new K,qc=new K;function yE(n,e,t){let i=new po;const r=new Ge,s=new Ge,a=new Zt,o=new L1,l=new I1,c={},u=t.maxTextureSize,f={[Ms]:Bn,[Bn]:Ms,[jn]:jn},h=new Ui({defines:{VSM_SAMPLES:8},uniforms:{shadow_pass:{value:null},resolution:{value:new Ge},radius:{value:4}},vertexShader:_E,fragmentShader:xE}),d=h.clone();d.defines.HORIZONTAL_PASS=1;const g=new In;g.setAttribute("position",new Ji(new Float32Array([-1,-1,.5,3,-1,.5,-1,3,.5]),3));const x=new xn(g,h),m=this;this.enabled=!1,this.autoUpdate=!0,this.needsUpdate=!1,this.type=vl;let v=this.type;this.render=function(w,_,b){if(m.enabled===!1||m.autoUpdate===!1&&m.needsUpdate===!1||w.length===0)return;this.type===Hx&&(pt("WebGLShadowMap: PCFSoftShadowMap has been removed. Using PCFShadowMap instead."),this.type=vl);const U=n.getRenderTarget(),C=n.getActiveCubeFace(),I=n.getActiveMipmapLevel(),z=n.state;z.setBlending(js),z.buffers.depth.getReversed()===!0?z.buffers.color.setClear(0,0,0,0):z.buffers.color.setClear(1,1,1,1),z.buffers.depth.setTest(!0),z.setScissorTest(!1);const D=v!==this.type;D&&_.traverse(function(G){G.material&&(Array.isArray(G.material)?G.material.forEach(k=>k.needsUpdate=!0):G.material.needsUpdate=!0)});for(let G=0,k=w.length;G<k;G++){const se=w[G],H=se.shadow;if(H===void 0){pt("WebGLShadowMap:",se,"has no shadow.");continue}if(H.autoUpdate===!1&&H.needsUpdate===!1)continue;r.copy(H.mapSize);const ne=H.getFrameExtents();r.multiply(ne),s.copy(H.mapSize),(r.x>u||r.y>u)&&(r.x>u&&(s.x=Math.floor(u/ne.x),r.x=s.x*ne.x,H.mapSize.x=s.x),r.y>u&&(s.y=Math.floor(u/ne.y),r.y=s.y*ne.y,H.mapSize.y=s.y));const j=n.state.buffers.depth.getReversed();if(H.camera._reversedDepth=j,H.map===null||D===!0){if(H.map!==null&&(H.map.depthTexture!==null&&(H.map.depthTexture.dispose(),H.map.depthTexture=null),H.map.dispose()),this.type===qa){if(se.isPointLight){pt("WebGLShadowMap: VSM shadow maps are not supported for PointLights. Use PCF or BasicShadowMap instead.");continue}H.map=new Zi(r.x,r.y,{format:ys,type:er,minFilter:Wn,magFilter:Wn,generateMipmaps:!1}),H.map.texture.name=se.name+".shadowMap",H.map.depthTexture=new fa(r.x,r.y,mi),H.map.depthTexture.name=se.name+".shadowMapDepth",H.map.depthTexture.format=yr,H.map.depthTexture.compareFunction=null,H.map.depthTexture.minFilter=Qt,H.map.depthTexture.magFilter=Qt}else se.isPointLight?(H.map=new jf(r.x),H.map.depthTexture=new Hm(r.x,ji)):(H.map=new Zi(r.x,r.y),H.map.depthTexture=new fa(r.x,r.y,ji)),H.map.depthTexture.name=se.name+".shadowMap",H.map.depthTexture.format=yr,this.type===vl?(H.map.depthTexture.compareFunction=j?bm:ym,H.map.depthTexture.minFilter=Wn,H.map.depthTexture.magFilter=Wn):(H.map.depthTexture.compareFunction=null,H.map.depthTexture.minFilter=Qt,H.map.depthTexture.magFilter=Qt);H.camera.updateProjectionMatrix()}H.map.isWebGLCubeRenderTarget!==!0&&(H.map.width!==r.x||H.map.height!==r.y)&&H.map.setSize(r.x,r.y);const fe=H.map.isWebGLCubeRenderTarget?6:H.getViewportCount();se.isPointLight!==!0&&H.updateMatrices(se,b);const ie=(H.camera.layers.mask&4294967294)!==0?H.camera.layers:b.layers;for(let _e=0;_e<fe;_e++){const Se=H.getCamera(_e);if(se.isPointLight){const O=H.camera,re=H.matrix,ge=se.distance||O.far;ge!==O.far&&(O.far=ge,O.updateProjectionMatrix()),ka.setFromMatrixPosition(se.matrixWorld),O.position.copy(ka),qc.copy(O.position),qc.add(ME[_e]),O.up.copy(SE[_e]),O.lookAt(qc),O.updateMatrixWorld(),re.makeTranslation(-ka.x,-ka.y,-ka.z),Vd.multiplyMatrices(O.projectionMatrix,O.matrixWorldInverse),H._frustum.setFromProjectionMatrix(Vd,O.coordinateSystem,O.reversedDepth)}if(H.map.isWebGLCubeRenderTarget)n.setRenderTarget(H.map,_e),n.clear();else{_e===0&&(n.setRenderTarget(H.map),n.clear());const O=H.getViewport(_e);a.set(s.x*O.x,s.y*O.y,s.x*O.z,s.y*O.w),z.viewport(a)}i=H.getFrustum(_e),S(_,b,Se,se,ie,this.type)}H.isPointLightShadow!==!0&&this.type===qa&&M(H,b),H.needsUpdate=!1}v=this.type,m.needsUpdate=!1,n.setRenderTarget(U,C,I)};function M(w,_){const b=e.update(x);h.defines.VSM_SAMPLES!==w.blurSamples&&(h.defines.VSM_SAMPLES=w.blurSamples,d.defines.VSM_SAMPLES=w.blurSamples,h.needsUpdate=!0,d.needsUpdate=!0),w.mapPass===null?w.mapPass=new Zi(r.x,r.y,{format:ys,type:er}):(w.mapPass.width!==w.map.width||w.mapPass.height!==w.map.height)&&w.mapPass.setSize(w.map.width,w.map.height),h.uniforms.shadow_pass.value=w.map.depthTexture,h.uniforms.resolution.value.set(w.map.width,w.map.height),h.uniforms.radius.value=w.radius,n.setRenderTarget(w.mapPass),n.clear(),n.renderBufferDirect(_,null,b,h,x,null),d.uniforms.shadow_pass.value=w.mapPass.texture,d.uniforms.resolution.value.set(w.map.width,w.map.height),d.uniforms.radius.value=w.radius,n.setRenderTarget(w.map),n.clear(),n.renderBufferDirect(_,null,b,d,x,null)}function E(w,_,b,U){let C=null;const I=b.isPointLight===!0?w.customDistanceMaterial:w.customDepthMaterial;if(I!==void 0)C=I;else if(C=b.isPointLight===!0?l:o,n.localClippingEnabled&&_.clipShadows===!0&&Array.isArray(_.clippingPlanes)&&_.clippingPlanes.length!==0||_.displacementMap&&_.displacementScale!==0||_.alphaMap&&_.alphaTest>0||_.map&&_.alphaTest>0||_.alphaToCoverage===!0){const z=C.uuid,D=_.uuid;let G=c[z];G===void 0&&(G={},c[z]=G);let k=G[D];k===void 0&&(k=C.clone(),G[D]=k,_.addEventListener("dispose",R)),C=k}if(C.visible=_.visible,C.wireframe=_.wireframe,U===qa?C.side=_.shadowSide!==null?_.shadowSide:_.side:C.side=_.shadowSide!==null?_.shadowSide:f[_.side],C.alphaMap=_.alphaMap,C.alphaTest=_.alphaToCoverage===!0?.5:_.alphaTest,C.map=_.map,C.clipShadows=_.clipShadows,C.clippingPlanes=_.clippingPlanes,C.clipIntersection=_.clipIntersection,C.displacementMap=_.displacementMap,C.displacementScale=_.displacementScale,C.displacementBias=_.displacementBias,C.wireframeLinewidth=_.wireframeLinewidth,C.linewidth=_.linewidth,b.isPointLight===!0&&C.isMeshDistanceMaterial===!0){const z=n.properties.get(C);z.light=b}return C}function S(w,_,b,U,C,I){if(w.visible===!1)return;if(w.layers.test(C)&&(w.isMesh||w.isLine||w.isPoints)&&(w.castShadow||w.receiveShadow&&I===qa)&&(!w.frustumCulled||w.intersectsFrustum(i))){w.modelViewMatrix.multiplyMatrices(b.matrixWorldInverse,w.matrixWorld);const G=e.update(w),k=w.material;if(Array.isArray(k)){const se=G.groups;for(let H=0,ne=se.length;H<ne;H++){const j=se[H],fe=k[j.materialIndex];if(fe&&fe.visible){const ie=E(w,fe,U,I);w.onBeforeShadow(n,w,_,b,G,ie,j),n.renderBufferDirect(b,null,G,ie,w,j),w.onAfterShadow(n,w,_,b,G,ie,j)}}}else if(k.visible){const se=E(w,k,U,I);w.onBeforeShadow(n,w,_,b,G,se,null),n.renderBufferDirect(b,null,G,se,w,null),w.onAfterShadow(n,w,_,b,G,se,null)}}const D=w.children;for(let G=0,k=D.length;G<k;G++)S(D[G],_,b,U,C,I)}function R(w){w.target.removeEventListener("dispose",R);for(const b in c){const U=c[b],C=w.target.uuid;C in U&&(U[C].dispose(),delete U[C])}}}function bE(n,e){function t(){let F=!1;const we=new Zt;let Le=null;const Be=new Zt(0,0,0,0);return{setMask:function(Xe){Le!==Xe&&!F&&(n.colorMask(Xe,Xe,Xe,Xe),Le=Xe)},setLocked:function(Xe){F=Xe},setClear:function(Xe,qe,ht,Ie,vt){vt===!0&&(Xe*=Ie,qe*=Ie,ht*=Ie),we.set(Xe,qe,ht,Ie),Be.equals(we)===!1&&(n.clearColor(Xe,qe,ht,Ie),Be.copy(we))},reset:function(){F=!1,Le=null,Be.set(-1,0,0,0)}}}function i(){let F=!1,we=!1,Le=null,Be=null,Xe=null;return{setReversed:function(qe){if(we!==qe){const ht=e.get("EXT_clip_control");qe?ht.clipControlEXT(ht.LOWER_LEFT_EXT,ht.ZERO_TO_ONE_EXT):ht.clipControlEXT(ht.LOWER_LEFT_EXT,ht.NEGATIVE_ONE_TO_ONE_EXT),we=qe;const Ie=Xe;Xe=null,this.setClear(Ie)}},getReversed:function(){return we},setTest:function(qe){qe?W(n.DEPTH_TEST):V(n.DEPTH_TEST)},setMask:function(qe){Le!==qe&&!F&&(n.depthMask(qe),Le=qe)},setFunc:function(qe){if(we&&(qe=_M[qe]),Be!==qe){switch(qe){case du:n.depthFunc(n.NEVER);break;case pu:n.depthFunc(n.ALWAYS);break;case mu:n.depthFunc(n.LESS);break;case uo:n.depthFunc(n.LEQUAL);break;case vu:n.depthFunc(n.EQUAL);break;case gu:n.depthFunc(n.GEQUAL);break;case _u:n.depthFunc(n.GREATER);break;case xu:n.depthFunc(n.NOTEQUAL);break;default:n.depthFunc(n.LEQUAL)}Be=qe}},setLocked:function(qe){F=qe},setClear:function(qe){Xe!==qe&&(Xe=qe,we&&(qe=1-qe),n.clearDepth(qe))},reset:function(){F=!1,Le=null,Be=null,Xe=null,we=!1}}}function r(){let F=!1,we=null,Le=null,Be=null,Xe=null,qe=null,ht=null,Ie=null,vt=null;return{setTest:function(st){F||(st?W(n.STENCIL_TEST):V(n.STENCIL_TEST))},setMask:function(st){we!==st&&!F&&(n.stencilMask(st),we=st)},setFunc:function(st,Ye,_t){(Le!==st||Be!==Ye||Xe!==_t)&&(n.stencilFunc(st,Ye,_t),Le=st,Be=Ye,Xe=_t)},setOp:function(st,Ye,_t){(qe!==st||ht!==Ye||Ie!==_t)&&(n.stencilOp(st,Ye,_t),qe=st,ht=Ye,Ie=_t)},setLocked:function(st){F=st},setClear:function(st){vt!==st&&(n.clearStencil(st),vt=st)},reset:function(){F=!1,we=null,Le=null,Be=null,Xe=null,qe=null,ht=null,Ie=null,vt=null}}}const s=new t,a=new i,o=new r;let l={};const c=new WeakMap;let u={},f={},h={},d=new WeakMap,g=[],x=null,m=!1,v=null,M=null,E=null,S=null,R=null,w=null,_=null,b=new bt(0,0,0),U=0,C=!1,I=null,z=null,D=null,G=null,k=null;const se=n.getParameter(n.MAX_COMBINED_TEXTURE_IMAGE_UNITS);let H=!1,ne=0;const j=n.getParameter(n.VERSION);j.indexOf("WebGL")!==-1?(ne=parseFloat(/^WebGL (\d)/.exec(j)[1]),H=ne>=1):j.indexOf("OpenGL ES")!==-1&&(ne=parseFloat(/^OpenGL ES (\d)/.exec(j)[1]),H=ne>=2);let fe=null,ie={};const _e=n.getParameter(n.SCISSOR_BOX),Se=n.getParameter(n.VIEWPORT),O=new Zt().fromArray(_e),re=new Zt().fromArray(Se);function ge(F,we,Le,Be){const Xe=new Uint8Array(4),qe=n.createTexture();n.bindTexture(F,qe),n.texParameteri(F,n.TEXTURE_MIN_FILTER,n.NEAREST),n.texParameteri(F,n.TEXTURE_MAG_FILTER,n.NEAREST);for(let ht=0;ht<Le;ht++)F===n.TEXTURE_3D||F===n.TEXTURE_2D_ARRAY?n.texImage3D(we,0,n.RGBA,1,1,Be,0,n.RGBA,n.UNSIGNED_BYTE,Xe):n.texImage2D(we+ht,0,n.RGBA,1,1,0,n.RGBA,n.UNSIGNED_BYTE,Xe);return qe}const xe={};xe[n.TEXTURE_2D]=ge(n.TEXTURE_2D,n.TEXTURE_2D,1),xe[n.TEXTURE_CUBE_MAP]=ge(n.TEXTURE_CUBE_MAP,n.TEXTURE_CUBE_MAP_POSITIVE_X,6),xe[n.TEXTURE_2D_ARRAY]=ge(n.TEXTURE_2D_ARRAY,n.TEXTURE_2D_ARRAY,1,1),xe[n.TEXTURE_3D]=ge(n.TEXTURE_3D,n.TEXTURE_3D,1,1),s.setClear(0,0,0,1),a.setClear(1),o.setClear(0),W(n.DEPTH_TEST),a.setFunc(uo),ee(!1),pe(Lh),W(n.CULL_FACE),Q(js);function W(F){u[F]!==!0&&(n.enable(F),u[F]=!0)}function V(F){u[F]!==!1&&(n.disable(F),u[F]=!1)}function J(F,we){return F===n.FRAMEBUFFER?h[n.DRAW_FRAMEBUFFER]===we&&h[n.READ_FRAMEBUFFER]===we?!1:(n.bindFramebuffer(n.FRAMEBUFFER,we),h[n.DRAW_FRAMEBUFFER]=we,h[n.READ_FRAMEBUFFER]=we,!0):h[F]===we?!1:(n.bindFramebuffer(F,we),h[F]=we,!0)}function q(F){return F===n.FRAMEBUFFER&&(F=n.DRAW_FRAMEBUFFER),h[F]||null}function B(F,we){let Le=g,Be=!1;if(F){Le=d.get(we),Le===void 0&&(Le=[],d.set(we,Le));const Xe=F.textures;if(Le.length!==Xe.length||Le[0]!==n.COLOR_ATTACHMENT0){for(let qe=0,ht=Xe.length;qe<ht;qe++)Le[qe]=n.COLOR_ATTACHMENT0+qe;Le.length=Xe.length,Be=!0}}else Le[0]!==n.BACK&&(Le[0]=n.BACK,Be=!0);Be&&n.drawBuffers(Le)}function $(F){return x!==F?(n.useProgram(F),x=F,!0):!1}const T={[as]:n.FUNC_ADD,[Vx]:n.FUNC_SUBTRACT,[Wx]:n.FUNC_REVERSE_SUBTRACT};T[Xx]=n.MIN,T[qx]=n.MAX;const N={[om]:n.ZERO,[hu]:n.ONE,[Yx]:n.SRC_COLOR,[Df]:n.SRC_ALPHA,[jx]:n.SRC_ALPHA_SATURATE,[$x]:n.DST_COLOR,[Jx]:n.DST_ALPHA,[Zx]:n.ONE_MINUS_SRC_COLOR,[lm]:n.ONE_MINUS_SRC_ALPHA,[Qx]:n.ONE_MINUS_DST_COLOR,[Kx]:n.ONE_MINUS_DST_ALPHA,[eM]:n.CONSTANT_COLOR,[tM]:n.ONE_MINUS_CONSTANT_COLOR,[nM]:n.CONSTANT_ALPHA,[iM]:n.ONE_MINUS_CONSTANT_ALPHA};function Q(F,we,Le,Be,Xe,qe,ht,Ie,vt,st){if(F===js){m===!0&&(V(n.BLEND),m=!1);return}if(m===!1&&(W(n.BLEND),m=!0),F!==am){if(F!==v||st!==C){if((M!==as||R!==as)&&(n.blendEquation(n.FUNC_ADD),M=as,R=as),st)switch(F){case Qa:n.blendFuncSeparate(n.ONE,n.ONE_MINUS_SRC_ALPHA,n.ONE,n.ONE_MINUS_SRC_ALPHA);break;case Ih:n.blendFunc(n.ONE,n.ONE);break;case Nh:n.blendFuncSeparate(n.ZERO,n.ONE_MINUS_SRC_COLOR,n.ZERO,n.ONE);break;case Dh:n.blendFuncSeparate(n.DST_COLOR,n.ONE_MINUS_SRC_ALPHA,n.ZERO,n.ONE);break;default:Ct("WebGLState: Invalid blending: ",F);break}else switch(F){case Qa:n.blendFuncSeparate(n.SRC_ALPHA,n.ONE_MINUS_SRC_ALPHA,n.ONE,n.ONE_MINUS_SRC_ALPHA);break;case Ih:n.blendFuncSeparate(n.SRC_ALPHA,n.ONE,n.ONE,n.ONE);break;case Nh:Ct("WebGLState: SubtractiveBlending requires material.premultipliedAlpha = true");break;case Dh:Ct("WebGLState: MultiplyBlending requires material.premultipliedAlpha = true");break;default:Ct("WebGLState: Invalid blending: ",F);break}E=null,S=null,w=null,_=null,b.set(0,0,0),U=0,v=F,C=st}return}Xe=Xe||we,qe=qe||Le,ht=ht||Be,(we!==M||Xe!==R)&&(n.blendEquationSeparate(T[we],T[Xe]),M=we,R=Xe),(Le!==E||Be!==S||qe!==w||ht!==_)&&(n.blendFuncSeparate(N[Le],N[Be],N[qe],N[ht]),E=Le,S=Be,w=qe,_=ht),(Ie.equals(b)===!1||vt!==U)&&(n.blendColor(Ie.r,Ie.g,Ie.b,vt),b.copy(Ie),U=vt),v=F,C=!1}function Z(F,we){F.side===jn?V(n.CULL_FACE):W(n.CULL_FACE);let Le=F.side===Bn;we&&(Le=!Le),ee(Le),F.blending===Qa&&F.transparent===!1?Q(js):Q(F.blending,F.blendEquation,F.blendSrc,F.blendDst,F.blendEquationAlpha,F.blendSrcAlpha,F.blendDstAlpha,F.blendColor,F.blendAlpha,F.premultipliedAlpha),a.setFunc(F.depthFunc),a.setTest(F.depthTest),a.setMask(F.depthWrite),s.setMask(F.colorWrite);const Be=F.stencilWrite;o.setTest(Be),Be&&(o.setMask(F.stencilWriteMask),o.setFunc(F.stencilFunc,F.stencilRef,F.stencilFuncMask),o.setOp(F.stencilFail,F.stencilZFail,F.stencilZPass)),ye(F.polygonOffset,F.polygonOffsetFactor,F.polygonOffsetUnits),F.alphaToCoverage===!0?W(n.SAMPLE_ALPHA_TO_COVERAGE):V(n.SAMPLE_ALPHA_TO_COVERAGE)}function ee(F){I!==F&&(F?n.frontFace(n.CW):n.frontFace(n.CCW),I=F)}function pe(F){F!==kx?(W(n.CULL_FACE),F!==z&&(F===Lh?n.cullFace(n.BACK):F===Gx?n.cullFace(n.FRONT):n.cullFace(n.FRONT_AND_BACK))):V(n.CULL_FACE),z=F}function ae(F){F!==D&&(H&&n.lineWidth(F),D=F)}function ye(F,we,Le){F?(W(n.POLYGON_OFFSET_FILL),(G!==we||k!==Le)&&(G=we,k=Le,a.getReversed()&&(we=-we,Le=-Le),n.polygonOffset(we,Le))):V(n.POLYGON_OFFSET_FILL)}function he(F){F?W(n.SCISSOR_TEST):V(n.SCISSOR_TEST)}function le(F){F===void 0&&(F=n.TEXTURE0+se-1),fe!==F&&(n.activeTexture(F),fe=F)}function L(F,we,Le){Le===void 0&&(fe===null?Le=n.TEXTURE0+se-1:Le=fe);let Be=ie[Le];Be===void 0&&(Be={type:void 0,texture:void 0},ie[Le]=Be),(Be.type!==F||Be.texture!==we)&&(fe!==Le&&(n.activeTexture(Le),fe=Le),n.bindTexture(F,we||xe[F]),Be.type=F,Be.texture=we)}function Oe(){const F=ie[fe];F!==void 0&&F.type!==void 0&&(n.bindTexture(F.type,null),F.type=void 0,F.texture=void 0)}function Ne(){try{n.compressedTexImage2D(...arguments)}catch(F){Ct("WebGLState:",F)}}function Ce(){try{n.compressedTexImage3D(...arguments)}catch(F){Ct("WebGLState:",F)}}function Me(){try{n.texSubImage2D(...arguments)}catch(F){Ct("WebGLState:",F)}}function Ue(){try{n.texSubImage3D(...arguments)}catch(F){Ct("WebGLState:",F)}}function ke(){try{n.compressedTexSubImage2D(...arguments)}catch(F){Ct("WebGLState:",F)}}function $e(){try{n.compressedTexSubImage3D(...arguments)}catch(F){Ct("WebGLState:",F)}}function P(){try{n.texStorage2D(...arguments)}catch(F){Ct("WebGLState:",F)}}function y(){try{n.texStorage3D(...arguments)}catch(F){Ct("WebGLState:",F)}}function te(){try{n.texImage2D(...arguments)}catch(F){Ct("WebGLState:",F)}}function Ae(){try{n.texImage3D(...arguments)}catch(F){Ct("WebGLState:",F)}}function Ee(F){return f[F]!==void 0?f[F]:n.getParameter(F)}function ze(F,we){f[F]!==we&&(n.pixelStorei(F,we),f[F]=we)}function Fe(F){O.equals(F)===!1&&(n.scissor(F.x,F.y,F.z,F.w),O.copy(F))}function be(F){re.equals(F)===!1&&(n.viewport(F.x,F.y,F.z,F.w),re.copy(F))}function Te(F,we){let Le=c.get(we);Le===void 0&&(Le=new WeakMap,c.set(we,Le));let Be=Le.get(F);Be===void 0&&(Be=n.getUniformBlockIndex(we,F.name),n.uniformBlockBinding(we,Be,Be),Le.set(F,Be))}function He(F,we,Le){const Xe=c.get(we).get(F);l[Xe]!==Le&&(n.bindBufferBase(n.UNIFORM_BUFFER,Xe,Le),l[Xe]=Le)}function Qe(){n.disable(n.BLEND),n.disable(n.CULL_FACE),n.disable(n.DEPTH_TEST),n.disable(n.POLYGON_OFFSET_FILL),n.disable(n.SCISSOR_TEST),n.disable(n.STENCIL_TEST),n.disable(n.SAMPLE_ALPHA_TO_COVERAGE),n.blendEquation(n.FUNC_ADD),n.blendFunc(n.ONE,n.ZERO),n.blendFuncSeparate(n.ONE,n.ZERO,n.ONE,n.ZERO),n.blendColor(0,0,0,0),n.colorMask(!0,!0,!0,!0),n.clearColor(0,0,0,0),n.depthMask(!0),n.depthFunc(n.LESS),a.setReversed(!1),n.clearDepth(1),n.stencilMask(4294967295),n.stencilFunc(n.ALWAYS,0,4294967295),n.stencilOp(n.KEEP,n.KEEP,n.KEEP),n.clearStencil(0),n.cullFace(n.BACK),n.frontFace(n.CCW),n.polygonOffset(0,0),n.activeTexture(n.TEXTURE0),n.bindFramebuffer(n.FRAMEBUFFER,null),n.bindFramebuffer(n.DRAW_FRAMEBUFFER,null),n.bindFramebuffer(n.READ_FRAMEBUFFER,null),n.useProgram(null),n.lineWidth(1),n.scissor(0,0,n.canvas.width,n.canvas.height),n.viewport(0,0,n.canvas.width,n.canvas.height),n.pixelStorei(n.PACK_ALIGNMENT,4),n.pixelStorei(n.UNPACK_ALIGNMENT,4),n.pixelStorei(n.UNPACK_FLIP_Y_WEBGL,!1),n.pixelStorei(n.UNPACK_PREMULTIPLY_ALPHA_WEBGL,!1),n.pixelStorei(n.UNPACK_COLORSPACE_CONVERSION_WEBGL,n.BROWSER_DEFAULT_WEBGL),n.pixelStorei(n.PACK_ROW_LENGTH,0),n.pixelStorei(n.PACK_SKIP_PIXELS,0),n.pixelStorei(n.PACK_SKIP_ROWS,0),n.pixelStorei(n.UNPACK_ROW_LENGTH,0),n.pixelStorei(n.UNPACK_IMAGE_HEIGHT,0),n.pixelStorei(n.UNPACK_SKIP_PIXELS,0),n.pixelStorei(n.UNPACK_SKIP_ROWS,0),n.pixelStorei(n.UNPACK_SKIP_IMAGES,0),u={},f={},fe=null,ie={},h={},l={},d=new WeakMap,g=[],x=null,m=!1,v=null,M=null,E=null,S=null,R=null,w=null,_=null,b=new bt(0,0,0),U=0,C=!1,I=null,z=null,D=null,G=null,k=null,O.set(0,0,n.canvas.width,n.canvas.height),re.set(0,0,n.canvas.width,n.canvas.height),s.reset(),a.reset(),o.reset()}return{buffers:{color:s,depth:a,stencil:o},enable:W,disable:V,bindFramebuffer:J,getBoundFramebuffer:q,drawBuffers:B,useProgram:$,setBlending:Q,setMaterial:Z,setFlipSided:ee,setCullFace:pe,setLineWidth:ae,setPolygonOffset:ye,setScissorTest:he,activeTexture:le,bindTexture:L,unbindTexture:Oe,compressedTexImage2D:Ne,compressedTexImage3D:Ce,texImage2D:te,texImage3D:Ae,pixelStorei:ze,getParameter:Ee,updateUBOMapping:Te,uniformBlockBinding:He,texStorage2D:P,texStorage3D:y,texSubImage2D:Me,texSubImage3D:Ue,compressedTexSubImage2D:ke,compressedTexSubImage3D:$e,scissor:Fe,viewport:be,reset:Qe}}function wE(n,e,t,i,r,s,a){const o=e.has("WEBGL_multisampled_render_to_texture")?e.get("WEBGL_multisampled_render_to_texture"):null,l=typeof navigator>"u"?!1:/OculusBrowser/g.test(navigator.userAgent),c=new Ge,u=new WeakMap,f=new Set;let h;const d=new WeakMap,g=new Set,x=new FinalizationRegistry(P=>g.delete(P));let m=!1;try{m=typeof OffscreenCanvas<"u"&&new OffscreenCanvas(1,1).getContext("2d")!==null}catch{}function v(P,y){return m?new OffscreenCanvas(P,y):kl("canvas")}function M(P,y,te){let Ae=1;const Ee=$e(P);if((Ee.width>te||Ee.height>te)&&(Ae=te/Math.max(Ee.width,Ee.height)),Ae<1)if(typeof HTMLImageElement<"u"&&P instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&P instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&P instanceof ImageBitmap||typeof VideoFrame<"u"&&P instanceof VideoFrame){const ze=Math.floor(Ae*Ee.width),Fe=Math.floor(Ae*Ee.height);h===void 0&&(h=v(ze,Fe));const be=y?v(ze,Fe):h;return be.width=ze,be.height=Fe,be.getContext("2d").drawImage(P,0,0,ze,Fe),pt("WebGLRenderer: Texture has been resized from ("+Ee.width+"x"+Ee.height+") to ("+ze+"x"+Fe+")."),be}else return"data"in P&&pt("WebGLRenderer: Image in DataTexture is too big ("+Ee.width+"x"+Ee.height+")."),P;return P}function E(P){return P.type===mi&&(e.has("OES_texture_float_linear")===!1||e.has("EXT_color_buffer_float")===!1)?!1:P.generateMipmaps}function S(P){n.generateMipmap(P)}function R(P){return P.isWebGLCubeRenderTarget?n.TEXTURE_CUBE_MAP:P.isWebGL3DRenderTarget?n.TEXTURE_3D:P.isWebGLArrayRenderTarget||P.isCompressedArrayTexture?n.TEXTURE_2D_ARRAY:n.TEXTURE_2D}function w(P,y,te,Ae,Ee,ze=!1){if(P!==null){if(n[P]!==void 0)return n[P];pt("WebGLRenderer: Attempt to use non-existing WebGL internal format '"+P+"'")}let Fe;Ae&&(Fe=e.get("EXT_texture_norm16"),Fe||pt("WebGLRenderer: Unable to use normalized textures without EXT_texture_norm16 extension"));let be=y;if(y===n.RED&&(te===n.FLOAT&&(be=n.R32F),te===n.HALF_FLOAT&&(be=n.R16F),te===n.UNSIGNED_BYTE&&(be=n.R8),te===n.UNSIGNED_SHORT&&Fe&&(be=Fe.R16_EXT),te===n.SHORT&&Fe&&(be=Fe.R16_SNORM_EXT)),y===n.RED_INTEGER&&(te===n.UNSIGNED_BYTE&&(be=n.R8UI),te===n.UNSIGNED_SHORT&&(be=n.R16UI),te===n.UNSIGNED_INT&&(be=n.R32UI),te===n.BYTE&&(be=n.R8I),te===n.SHORT&&(be=n.R16I),te===n.INT&&(be=n.R32I)),y===n.RG&&(te===n.FLOAT&&(be=n.RG32F),te===n.HALF_FLOAT&&(be=n.RG16F),te===n.UNSIGNED_BYTE&&(be=n.RG8),te===n.UNSIGNED_SHORT&&Fe&&(be=Fe.RG16_EXT),te===n.SHORT&&Fe&&(be=Fe.RG16_SNORM_EXT)),y===n.RG_INTEGER&&(te===n.UNSIGNED_BYTE&&(be=n.RG8UI),te===n.UNSIGNED_SHORT&&(be=n.RG16UI),te===n.UNSIGNED_INT&&(be=n.RG32UI),te===n.BYTE&&(be=n.RG8I),te===n.SHORT&&(be=n.RG16I),te===n.INT&&(be=n.RG32I)),y===n.RGB_INTEGER&&(te===n.UNSIGNED_BYTE&&(be=n.RGB8UI),te===n.UNSIGNED_SHORT&&(be=n.RGB16UI),te===n.UNSIGNED_INT&&(be=n.RGB32UI),te===n.BYTE&&(be=n.RGB8I),te===n.SHORT&&(be=n.RGB16I),te===n.INT&&(be=n.RGB32I)),y===n.RGBA_INTEGER&&(te===n.UNSIGNED_BYTE&&(be=n.RGBA8UI),te===n.UNSIGNED_SHORT&&(be=n.RGBA16UI),te===n.UNSIGNED_INT&&(be=n.RGBA32UI),te===n.BYTE&&(be=n.RGBA8I),te===n.SHORT&&(be=n.RGBA16I),te===n.INT&&(be=n.RGBA32I)),y===n.RGB&&(te===n.UNSIGNED_SHORT&&Fe&&(be=Fe.RGB16_EXT),te===n.SHORT&&Fe&&(be=Fe.RGB16_SNORM_EXT),te===n.UNSIGNED_INT_5_9_9_9_REV&&(be=n.RGB9_E5),te===n.UNSIGNED_INT_10F_11F_11F_REV&&(be=n.R11F_G11F_B10F)),y===n.RGBA){const Te=ze?Bl:Tt.getTransfer(Ee);te===n.FLOAT&&(be=n.RGBA32F),te===n.HALF_FLOAT&&(be=n.RGBA16F),te===n.UNSIGNED_BYTE&&(be=Te===Ot?n.SRGB8_ALPHA8:n.RGBA8),te===n.UNSIGNED_SHORT&&Fe&&(be=Fe.RGBA16_EXT),te===n.SHORT&&Fe&&(be=Fe.RGBA16_SNORM_EXT),te===n.UNSIGNED_SHORT_4_4_4_4&&(be=n.RGBA4),te===n.UNSIGNED_SHORT_5_5_5_1&&(be=n.RGB5_A1)}return(be===n.R16F||be===n.R32F||be===n.RG16F||be===n.RG32F||be===n.RGBA16F||be===n.RGBA32F)&&e.get("EXT_color_buffer_float"),be}function _(P,y){let te;return P?y===null||y===ji||y===ua?te=n.DEPTH24_STENCIL8:y===mi?te=n.DEPTH32F_STENCIL8:y===fo&&(te=n.DEPTH24_STENCIL8,pt("DepthTexture: 16 bit depth attachment is not supported with stencil. Using 24-bit attachment.")):y===null||y===ji||y===ua?te=n.DEPTH_COMPONENT24:y===mi?te=n.DEPTH_COMPONENT32F:y===fo&&(te=n.DEPTH_COMPONENT16),te}function b(P,y){return E(P)===!0||P.isFramebufferTexture&&P.minFilter!==Qt&&P.minFilter!==Wn?Math.log2(Math.max(y.width,y.height))+1:P.mipmaps.length>0?P.mipmaps.length:P.isCompressedTexture&&Array.isArray(P.image)?y.mipmaps.length:1}function U(P){const y=new WeakRef(P);i.get(P).__ref=y,g.add(y),x.register(P,y,y)}function C(P){const y=i.get(P).__ref;y!==void 0&&(g.delete(y),x.unregister(y))}function I(P){D(P.target)}function z(P){G(P.target)}function D(P){P.removeEventListener("dispose",I),C(P),se(P),P.isVideoTexture&&u.delete(P),P.isHTMLTexture&&f.delete(P)}function G(P){P.removeEventListener("dispose",z),C(P),ne(P)}function k(){for(const P of g){const y=P.deref();y!==void 0&&(y.isRenderTarget===!0?G(y):D(y))}g.clear(),f.clear()}function se(P){const y=i.get(P);if(y.__webglInit===void 0)return;const te=P.source,Ae=d.get(te);if(Ae){const Ee=Ae[y.__cacheKey];Ee.usedTimes--,Ee.usedTimes===0&&H(P),Object.keys(Ae).length===0&&d.delete(te)}i.remove(P)}function H(P){const y=i.get(P);n.deleteTexture(y.__webglTexture);const te=P.source,Ae=d.get(te);delete Ae[y.__cacheKey],a.memory.textures--}function ne(P){const y=i.get(P);y.__depthDisposeCallback&&y.__depthDisposeCallback();const te=P.depthTexture;if(te&&te.renderTarget===P&&D(te),P.isWebGLCubeRenderTarget)for(let Ee=0;Ee<6;Ee++){if(Array.isArray(y.__webglFramebuffer[Ee]))for(let ze=0;ze<y.__webglFramebuffer[Ee].length;ze++)n.deleteFramebuffer(y.__webglFramebuffer[Ee][ze]);else n.deleteFramebuffer(y.__webglFramebuffer[Ee]);y.__webglDepthbuffer&&n.deleteRenderbuffer(y.__webglDepthbuffer[Ee])}else{if(Array.isArray(y.__webglFramebuffer))for(let Ee=0;Ee<y.__webglFramebuffer.length;Ee++)n.deleteFramebuffer(y.__webglFramebuffer[Ee]);else n.deleteFramebuffer(y.__webglFramebuffer);if(y.__webglDepthbuffer&&n.deleteRenderbuffer(y.__webglDepthbuffer),y.__webglMultisampledFramebuffer&&n.deleteFramebuffer(y.__webglMultisampledFramebuffer),y.__webglColorRenderbuffer)for(let Ee=0;Ee<y.__webglColorRenderbuffer.length;Ee++)y.__webglColorRenderbuffer[Ee]&&n.deleteRenderbuffer(y.__webglColorRenderbuffer[Ee]);y.__webglDepthRenderbuffer&&n.deleteRenderbuffer(y.__webglDepthRenderbuffer)}const Ae=P.textures;for(let Ee=0,ze=Ae.length;Ee<ze;Ee++){const Fe=i.get(Ae[Ee]);Fe.__webglTexture&&(n.deleteTexture(Fe.__webglTexture),a.memory.textures--),i.remove(Ae[Ee])}i.remove(P)}let j=0;function fe(){j=0}function ie(){return j}function _e(P){j=P}function Se(){const P=j;return P>=r.maxTextures&&pt("WebGLTextures: Trying to use "+(P+1)+" texture units while this GPU supports only "+r.maxTextures),j+=1,P}function O(P){const y=[];return y.push(P.wrapS),y.push(P.wrapT),y.push(P.wrapR||0),y.push(P.magFilter),y.push(P.minFilter),y.push(P.anisotropy),y.push(P.internalFormat),y.push(P.format),y.push(P.type),y.push(P.generateMipmaps),y.push(P.mipmapsAutoUpdate),y.push(P.premultiplyAlpha),y.push(P.flipY),y.push(P.unpackAlignment),y.push(P.colorSpace),y.join()}function re(P,y){const te=i.get(P);if(P.isVideoTexture&&Ue(P),P.isRenderTargetTexture===!1&&P.isExternalTexture!==!0&&P.version>0&&te.__version!==P.version){const Ae=P.image;if(Ae===null)pt("WebGLRenderer: Texture marked for update but no image data found.");else if(Ae.complete===!1)pt("WebGLRenderer: Texture marked for update but image is incomplete");else{Q(te,P,y);return}}else P.isExternalTexture&&(te.__webglTexture=P.sourceTexture?P.sourceTexture:null);t.bindTexture(n.TEXTURE_2D,te.__webglTexture,n.TEXTURE0+y)}function ge(P,y){const te=i.get(P);if(P.isRenderTargetTexture===!1&&P.version>0&&te.__version!==P.version){Q(te,P,y);return}else P.isExternalTexture&&(te.__webglTexture=P.sourceTexture?P.sourceTexture:null);t.bindTexture(n.TEXTURE_2D_ARRAY,te.__webglTexture,n.TEXTURE0+y)}function xe(P,y){const te=i.get(P);if(P.isRenderTargetTexture===!1&&P.version>0&&te.__version!==P.version){Q(te,P,y);return}t.bindTexture(n.TEXTURE_3D,te.__webglTexture,n.TEXTURE0+y)}function W(P,y){const te=i.get(P);if(P.version>0&&te.__version!==P.version){Z(te,P,y);return}t.bindTexture(n.TEXTURE_CUBE_MAP,te.__webglTexture,n.TEXTURE0+y)}const V={[Mu]:n.REPEAT,[dr]:n.CLAMP_TO_EDGE,[Su]:n.MIRRORED_REPEAT},J={[Qt]:n.NEAREST,[pc]:n.NEAREST_MIPMAP_NEAREST,[Uh]:n.NEAREST_MIPMAP_LINEAR,[Wn]:n.LINEAR,[aM]:n.LINEAR_MIPMAP_NEAREST,[ca]:n.LINEAR_MIPMAP_LINEAR},q={[uM]:n.NEVER,[wm]:n.ALWAYS,[fM]:n.LESS,[ym]:n.LEQUAL,[hM]:n.EQUAL,[bm]:n.GEQUAL,[dM]:n.GREATER,[pM]:n.NOTEQUAL};function B(P,y){let te=y.magFilter,Ae=y.minFilter;if(y.type===mi&&y.format!==yr&&y.format!==fr&&e.has("OES_texture_float_linear")===!1&&((te!==Qt||Ae!==Qt&&Ae!==pc)&&pr("WebGLRenderer: Unable to use linear filtering with floating point textures. OES_texture_float_linear not supported on this device. Falling back to nearest filtering."),te=Qt,Ae=Ae!==Qt&&Ae!==Wn&&y.mipmaps.length>0?pc:Qt),n.texParameteri(P,n.TEXTURE_WRAP_S,V[y.wrapS]),n.texParameteri(P,n.TEXTURE_WRAP_T,V[y.wrapT]),(P===n.TEXTURE_3D||P===n.TEXTURE_2D_ARRAY)&&n.texParameteri(P,n.TEXTURE_WRAP_R,V[y.wrapR]),n.texParameteri(P,n.TEXTURE_MAG_FILTER,J[te]),n.texParameteri(P,n.TEXTURE_MIN_FILTER,J[Ae]),y.compareFunction&&(n.texParameteri(P,n.TEXTURE_COMPARE_MODE,n.COMPARE_REF_TO_TEXTURE),n.texParameteri(P,n.TEXTURE_COMPARE_FUNC,q[y.compareFunction])),e.has("EXT_texture_filter_anisotropic")===!0){if(y.magFilter===Qt||y.minFilter!==Uh&&y.minFilter!==ca||y.type===mi&&e.has("OES_texture_float_linear")===!1)return;if(y.anisotropy>1||i.get(y).__currentAnisotropy){const Ee=e.get("EXT_texture_filter_anisotropic");n.texParameterf(P,Ee.TEXTURE_MAX_ANISOTROPY_EXT,Math.min(y.anisotropy,r.getMaxAnisotropy())),i.get(y).__currentAnisotropy=y.anisotropy}}}function $(P,y){let te=!1;P.__webglInit===void 0&&(P.__webglInit=!0,y.addEventListener("dispose",I),U(y));const Ae=y.source;let Ee=d.get(Ae);Ee===void 0&&(Ee={},d.set(Ae,Ee));const ze=O(y);if(ze!==P.__cacheKey){Ee[ze]===void 0&&(Ee[ze]={texture:n.createTexture(),usedTimes:0},a.memory.textures++,te=!0),Ee[ze].usedTimes++;const Fe=Ee[P.__cacheKey];Fe!==void 0&&(Ee[P.__cacheKey].usedTimes--,Fe.usedTimes===0&&H(y)),P.__cacheKey=ze,P.__webglTexture=Ee[ze].texture}return te}function T(P,y,te){return Math.floor(Math.floor(P/te)/y)}function N(P,y,te,Ae){const ze=P.updateRanges;if(ze.length===0)t.texSubImage2D(n.TEXTURE_2D,0,0,0,y.width,y.height,te,Ae,y.data);else{ze.sort((Qe,F)=>Qe.start-F.start);let Fe=0;for(let Qe=1;Qe<ze.length;Qe++){const F=ze[Fe],we=ze[Qe],Le=F.start+F.count,Be=T(we.start,y.width,4),Xe=T(F.start,y.width,4);we.start<=Le+1&&Be===Xe&&T(we.start+we.count-1,y.width,4)===Be?F.count=Math.max(F.count,we.start+we.count-F.start):(++Fe,ze[Fe]=we)}ze.length=Fe+1;const be=t.getParameter(n.UNPACK_ROW_LENGTH),Te=t.getParameter(n.UNPACK_SKIP_PIXELS),He=t.getParameter(n.UNPACK_SKIP_ROWS);t.pixelStorei(n.UNPACK_ROW_LENGTH,y.width);for(let Qe=0,F=ze.length;Qe<F;Qe++){const we=ze[Qe],Le=Math.floor(we.start/4),Be=Math.ceil(we.count/4),Xe=Le%y.width,qe=Math.floor(Le/y.width),ht=Be,Ie=1;t.pixelStorei(n.UNPACK_SKIP_PIXELS,Xe),t.pixelStorei(n.UNPACK_SKIP_ROWS,qe),t.texSubImage2D(n.TEXTURE_2D,0,Xe,qe,ht,Ie,te,Ae,y.data)}P.clearUpdateRanges(),t.pixelStorei(n.UNPACK_ROW_LENGTH,be),t.pixelStorei(n.UNPACK_SKIP_PIXELS,Te),t.pixelStorei(n.UNPACK_SKIP_ROWS,He)}}function Q(P,y,te){let Ae=n.TEXTURE_2D;(y.isDataArrayTexture||y.isCompressedArrayTexture)&&(Ae=n.TEXTURE_2D_ARRAY),y.isData3DTexture&&(Ae=n.TEXTURE_3D);const Ee=$(P,y),ze=y.source;t.bindTexture(Ae,P.__webglTexture,n.TEXTURE0+te);const Fe=i.get(ze);if(ze.version!==Fe.__version||Ee===!0){if(t.activeTexture(n.TEXTURE0+te),(typeof ImageBitmap<"u"&&y.image instanceof ImageBitmap)===!1){const Ie=Tt.getPrimaries(Tt.workingColorSpace),vt=y.colorSpace===Fr?null:Tt.getPrimaries(y.colorSpace),st=y.colorSpace===Fr||Ie===vt?n.NONE:n.BROWSER_DEFAULT_WEBGL;t.pixelStorei(n.UNPACK_FLIP_Y_WEBGL,y.flipY),t.pixelStorei(n.UNPACK_PREMULTIPLY_ALPHA_WEBGL,y.premultiplyAlpha),t.pixelStorei(n.UNPACK_COLORSPACE_CONVERSION_WEBGL,st)}t.pixelStorei(n.UNPACK_ALIGNMENT,y.unpackAlignment);let Te=M(y.image,!1,r.maxTextureSize);Te=ke(y,Te);const He=s.convert(y.format,y.colorSpace),Qe=s.convert(y.type);let F=w(y.internalFormat,He,Qe,y.normalized,y.colorSpace,y.isVideoTexture);B(Ae,y);let we;const Le=y.mipmaps,Be=y.isVideoTexture!==!0,Xe=Fe.__version===void 0||Ee===!0,qe=ze.dataReady,ht=b(y,Te);if(y.isDepthTexture)F=_(y.format===fr,y.type),Xe&&(Be?t.texStorage2D(n.TEXTURE_2D,1,F,Te.width,Te.height):t.texImage2D(n.TEXTURE_2D,0,F,Te.width,Te.height,0,He,Qe,null));else if(y.isDataTexture)if(Le.length>0){Be&&Xe&&t.texStorage2D(n.TEXTURE_2D,ht,F,Le[0].width,Le[0].height);for(let Ie=0,vt=Le.length;Ie<vt;Ie++)we=Le[Ie],Be?qe&&t.texSubImage2D(n.TEXTURE_2D,Ie,0,0,we.width,we.height,He,Qe,we.data):t.texImage2D(n.TEXTURE_2D,Ie,F,we.width,we.height,0,He,Qe,we.data);y.generateMipmaps=!1}else Be?(Xe&&t.texStorage2D(n.TEXTURE_2D,ht,F,Te.width,Te.height),qe&&N(y,Te,He,Qe)):t.texImage2D(n.TEXTURE_2D,0,F,Te.width,Te.height,0,He,Qe,Te.data);else if(y.isCompressedTexture)if(y.isCompressedArrayTexture){Be&&Xe&&t.texStorage3D(n.TEXTURE_2D_ARRAY,ht,F,Le[0].width,Le[0].height,Te.depth);for(let Ie=0,vt=Le.length;Ie<vt;Ie++)if(we=Le[Ie],y.format!==Xi)if(He!==null)if(Be){if(qe)if(y.layerUpdates.size>0){const st=yd(we.width,we.height,y.format,y.type);for(const Ye of y.layerUpdates){const _t=we.data.subarray(Ye*st/we.data.BYTES_PER_ELEMENT,(Ye+1)*st/we.data.BYTES_PER_ELEMENT);t.compressedTexSubImage3D(n.TEXTURE_2D_ARRAY,Ie,0,0,Ye,we.width,we.height,1,He,_t)}}else t.compressedTexSubImage3D(n.TEXTURE_2D_ARRAY,Ie,0,0,0,we.width,we.height,Te.depth,He,we.data)}else t.compressedTexImage3D(n.TEXTURE_2D_ARRAY,Ie,F,we.width,we.height,Te.depth,0,we.data,0,0);else pt("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()");else Be?qe&&t.texSubImage3D(n.TEXTURE_2D_ARRAY,Ie,0,0,0,we.width,we.height,Te.depth,He,Qe,we.data):t.texImage3D(n.TEXTURE_2D_ARRAY,Ie,F,we.width,we.height,Te.depth,0,He,Qe,we.data);y.layerUpdates.size>0&&y.clearLayerUpdates()}else{Be&&Xe&&t.texStorage2D(n.TEXTURE_2D,ht,F,Le[0].width,Le[0].height);for(let Ie=0,vt=Le.length;Ie<vt;Ie++)we=Le[Ie],y.format!==Xi?He!==null?Be?qe&&t.compressedTexSubImage2D(n.TEXTURE_2D,Ie,0,0,we.width,we.height,He,we.data):t.compressedTexImage2D(n.TEXTURE_2D,Ie,F,we.width,we.height,0,we.data):pt("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()"):Be?qe&&t.texSubImage2D(n.TEXTURE_2D,Ie,0,0,we.width,we.height,He,Qe,we.data):t.texImage2D(n.TEXTURE_2D,Ie,F,we.width,we.height,0,He,Qe,we.data)}else if(y.isDataArrayTexture)if(Be){if(Xe&&t.texStorage3D(n.TEXTURE_2D_ARRAY,ht,F,Te.width,Te.height,Te.depth),qe)if(y.layerUpdates.size>0){const Ie=yd(Te.width,Te.height,y.format,y.type);for(const vt of y.layerUpdates){const st=Te.data.subarray(vt*Ie/Te.data.BYTES_PER_ELEMENT,(vt+1)*Ie/Te.data.BYTES_PER_ELEMENT);t.texSubImage3D(n.TEXTURE_2D_ARRAY,0,0,0,vt,Te.width,Te.height,1,He,Qe,st)}y.clearLayerUpdates()}else t.texSubImage3D(n.TEXTURE_2D_ARRAY,0,0,0,0,Te.width,Te.height,Te.depth,He,Qe,Te.data)}else t.texImage3D(n.TEXTURE_2D_ARRAY,0,F,Te.width,Te.height,Te.depth,0,He,Qe,Te.data);else if(y.isData3DTexture)Be?(Xe&&t.texStorage3D(n.TEXTURE_3D,ht,F,Te.width,Te.height,Te.depth),qe&&t.texSubImage3D(n.TEXTURE_3D,0,0,0,0,Te.width,Te.height,Te.depth,He,Qe,Te.data)):t.texImage3D(n.TEXTURE_3D,0,F,Te.width,Te.height,Te.depth,0,He,Qe,Te.data);else if(y.isFramebufferTexture){if(Xe)if(Be)t.texStorage2D(n.TEXTURE_2D,ht,F,Te.width,Te.height);else{let Ie=Te.width,vt=Te.height;for(let st=0;st<ht;st++)t.texImage2D(n.TEXTURE_2D,st,F,Ie,vt,0,He,Qe,null),Ie>>=1,vt>>=1}}else if(y.isHTMLTexture){if(typeof n.texElementSubImage2D=="function"){const Ie=n.canvas;if(Ie.getAttribute("content")!=="drawable"&&Ie.setAttribute("content","drawable"),Te.hasAttribute("drawable")||Te.setAttribute("drawable",""),Te.parentNode!==Ie){Ie.appendChild(Te),f.add(y),Ie.onpaint=_t=>{const rn=_t.changedElements;for(const Ti of f)rn.includes(Ti.image)&&(Ti.needsUpdate=!0)},Ie.requestPaint();return}let vt;try{vt=Ie.getElementImageDefaultSize(Te)}catch(_t){if(_t.name!=="InvalidStateError")throw _t;Ie.requestPaint();return}const st=Math.ceil(vt.width),Ye=Math.ceil(vt.height);if(st===0||Ye===0)return;(Xe||P.__width!==st||P.__height!==Ye)&&(t.texImage2D(n.TEXTURE_2D,0,n.RGBA8,st,Ye,0,n.RGBA,n.UNSIGNED_BYTE,null),P.__width=st,P.__height=Ye),n.texElementSubImage2D(n.TEXTURE_2D,0,0,0,Te,{width:st,height:Ye}),n.texParameteri(n.TEXTURE_2D,n.TEXTURE_MIN_FILTER,n.LINEAR),n.texParameteri(n.TEXTURE_2D,n.TEXTURE_WRAP_S,n.CLAMP_TO_EDGE),n.texParameteri(n.TEXTURE_2D,n.TEXTURE_WRAP_T,n.CLAMP_TO_EDGE)}}else if(Le.length>0){if(Be&&Xe){const Ie=$e(Le[0]);t.texStorage2D(n.TEXTURE_2D,ht,F,Ie.width,Ie.height)}for(let Ie=0,vt=Le.length;Ie<vt;Ie++)we=Le[Ie],Be?qe&&t.texSubImage2D(n.TEXTURE_2D,Ie,0,0,He,Qe,we):t.texImage2D(n.TEXTURE_2D,Ie,F,He,Qe,we);y.generateMipmaps=!1}else if(Be){if(Xe){const Ie=$e(Te);t.texStorage2D(n.TEXTURE_2D,ht,F,Ie.width,Ie.height)}qe&&t.texSubImage2D(n.TEXTURE_2D,0,0,0,He,Qe,Te)}else t.texImage2D(n.TEXTURE_2D,0,F,He,Qe,Te);E(y)&&y.mipmapsAutoUpdate===!0&&S(Ae),Fe.__version=ze.version,y.onUpdate&&y.onUpdate(y)}P.__version=y.version}function Z(P,y,te){if(y.image.length!==6)return;const Ae=$(P,y),Ee=y.source;t.bindTexture(n.TEXTURE_CUBE_MAP,P.__webglTexture,n.TEXTURE0+te);const ze=i.get(Ee);if(Ee.version!==ze.__version||Ae===!0){t.activeTexture(n.TEXTURE0+te);const Fe=Tt.getPrimaries(Tt.workingColorSpace),be=y.colorSpace===Fr?null:Tt.getPrimaries(y.colorSpace),Te=y.colorSpace===Fr||Fe===be?n.NONE:n.BROWSER_DEFAULT_WEBGL;t.pixelStorei(n.UNPACK_FLIP_Y_WEBGL,y.flipY),t.pixelStorei(n.UNPACK_PREMULTIPLY_ALPHA_WEBGL,y.premultiplyAlpha),t.pixelStorei(n.UNPACK_ALIGNMENT,y.unpackAlignment),t.pixelStorei(n.UNPACK_COLORSPACE_CONVERSION_WEBGL,Te);const He=y.isCompressedTexture||y.image[0].isCompressedTexture,Qe=y.image[0]&&y.image[0].isDataTexture,F=[];for(let Ye=0;Ye<6;Ye++)!He&&!Qe?F[Ye]=M(y.image[Ye],!0,r.maxCubemapSize):F[Ye]=Qe?y.image[Ye].image:y.image[Ye],F[Ye]=ke(y,F[Ye]);const we=F[0],Le=s.convert(y.format,y.colorSpace),Be=s.convert(y.type);let Xe=w(y.internalFormat,Le,Be,y.normalized,y.colorSpace);const qe=y.isVideoTexture!==!0,ht=ze.__version===void 0||Ae===!0,Ie=Ee.dataReady;let vt=b(y,we);B(n.TEXTURE_CUBE_MAP,y);let st;if(y.isDepthTexture){if(Xe=_(y.format===fr,y.type),ht)if(qe)t.texStorage2D(n.TEXTURE_CUBE_MAP,1,Xe,we.width,we.height);else for(let Ye=0;Ye<6;Ye++)t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,0,Xe,we.width,we.height,0,Le,Be,null)}else if(He){qe&&ht&&t.texStorage2D(n.TEXTURE_CUBE_MAP,vt,Xe,we.width,we.height);for(let Ye=0;Ye<6;Ye++){st=F[Ye].mipmaps;for(let _t=0;_t<st.length;_t++){const rn=st[_t];y.format!==Xi?Le!==null?qe?Ie&&t.compressedTexSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,_t,0,0,rn.width,rn.height,Le,rn.data):t.compressedTexImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,_t,Xe,rn.width,rn.height,0,rn.data):pt("WebGLRenderer: Attempt to load unsupported compressed texture format in .setTextureCube()"):qe?Ie&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,_t,0,0,rn.width,rn.height,Le,Be,rn.data):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,_t,Xe,rn.width,rn.height,0,Le,Be,rn.data)}}}else{if(st=y.mipmaps,qe&&ht){st.length>0&&vt++;const Ye=$e(F[0]);t.texStorage2D(n.TEXTURE_CUBE_MAP,vt,Xe,Ye.width,Ye.height)}for(let Ye=0;Ye<6;Ye++)if(Qe){qe?Ie&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,0,0,0,F[Ye].width,F[Ye].height,Le,Be,F[Ye].data):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,0,Xe,F[Ye].width,F[Ye].height,0,Le,Be,F[Ye].data);for(let _t=0;_t<st.length;_t++){const Ti=st[_t].image[Ye].image;qe?Ie&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,_t+1,0,0,Ti.width,Ti.height,Le,Be,Ti.data):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,_t+1,Xe,Ti.width,Ti.height,0,Le,Be,Ti.data)}}else{qe?Ie&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,0,0,0,Le,Be,F[Ye]):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,0,Xe,Le,Be,F[Ye]);for(let _t=0;_t<st.length;_t++){const rn=st[_t];qe?Ie&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,_t+1,0,0,Le,Be,rn.image[Ye]):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ye,_t+1,Xe,Le,Be,rn.image[Ye])}}}E(y)&&y.mipmapsAutoUpdate===!0&&S(n.TEXTURE_CUBE_MAP),ze.__version=Ee.version,y.onUpdate&&y.onUpdate(y)}P.__version=y.version}function ee(P,y,te,Ae,Ee,ze){const Fe=s.convert(te.format,te.colorSpace),be=s.convert(te.type),Te=w(te.internalFormat,Fe,be,te.normalized,te.colorSpace),He=i.get(y),Qe=i.get(te);if(Qe.__renderTarget=y,!He.__hasExternalTextures){const F=Math.max(1,y.width>>ze),we=Math.max(1,y.height>>ze);Ee===n.TEXTURE_3D||Ee===n.TEXTURE_2D_ARRAY?t.texImage3D(Ee,ze,Te,F,we,y.depth,0,Fe,be,null):t.texImage2D(Ee,ze,Te,F,we,0,Fe,be,null)}t.bindFramebuffer(n.FRAMEBUFFER,P),Me(y)?o.framebufferTexture2DMultisampleEXT(n.FRAMEBUFFER,Ae,Ee,Qe.__webglTexture,0,Ce(y)):(Ee===n.TEXTURE_2D||Ee>=n.TEXTURE_CUBE_MAP_POSITIVE_X&&Ee<=n.TEXTURE_CUBE_MAP_NEGATIVE_Z)&&n.framebufferTexture2D(n.FRAMEBUFFER,Ae,Ee,Qe.__webglTexture,ze),t.bindFramebuffer(n.FRAMEBUFFER,null)}function pe(P,y,te){if(n.bindRenderbuffer(n.RENDERBUFFER,P),y.depthBuffer){const Ae=y.depthTexture,Ee=Ae&&Ae.isDepthTexture?Ae.type:null,ze=_(y.stencilBuffer,Ee),Fe=y.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT;Me(y)?o.renderbufferStorageMultisampleEXT(n.RENDERBUFFER,Ce(y),ze,y.width,y.height):te?n.renderbufferStorageMultisample(n.RENDERBUFFER,Ce(y),ze,y.width,y.height):n.renderbufferStorage(n.RENDERBUFFER,ze,y.width,y.height),n.framebufferRenderbuffer(n.FRAMEBUFFER,Fe,n.RENDERBUFFER,P)}else{const Ae=y.textures;for(let Ee=0;Ee<Ae.length;Ee++){const ze=Ae[Ee],Fe=s.convert(ze.format,ze.colorSpace),be=s.convert(ze.type),Te=w(ze.internalFormat,Fe,be,ze.normalized,ze.colorSpace);Me(y)?o.renderbufferStorageMultisampleEXT(n.RENDERBUFFER,Ce(y),Te,y.width,y.height):te?n.renderbufferStorageMultisample(n.RENDERBUFFER,Ce(y),Te,y.width,y.height):n.renderbufferStorage(n.RENDERBUFFER,Te,y.width,y.height)}}n.bindRenderbuffer(n.RENDERBUFFER,null)}function ae(P,y,te){const Ae=y.isWebGLCubeRenderTarget===!0;if(t.bindFramebuffer(n.FRAMEBUFFER,P),!(y.depthTexture&&y.depthTexture.isDepthTexture))throw new Error("THREE.WebGLTextures: renderTarget.depthTexture must be an instance of THREE.DepthTexture.");const Ee=i.get(y.depthTexture);Ee.__renderTarget=y;const ze=Ae?y.depthTexture.image[0]:y.depthTexture.image;(!Ee.__webglTexture||ze.width!==y.width||ze.height!==y.height)&&(ze.width=y.width,ze.height=y.height,y.depthTexture.needsUpdate=!0),Ae?W(y.depthTexture,0):re(y.depthTexture,0);const Fe=Ee.__webglTexture,be=Ce(y),Te=Ae?n.TEXTURE_CUBE_MAP_POSITIVE_X+te:n.TEXTURE_2D,He=y.depthTexture.format===fr?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT;if(y.depthTexture.format===yr)Me(y)?o.framebufferTexture2DMultisampleEXT(n.FRAMEBUFFER,He,Te,Fe,0,be):n.framebufferTexture2D(n.FRAMEBUFFER,He,Te,Fe,0);else if(y.depthTexture.format===fr)Me(y)?o.framebufferTexture2DMultisampleEXT(n.FRAMEBUFFER,He,Te,Fe,0,be):n.framebufferTexture2D(n.FRAMEBUFFER,He,Te,Fe,0);else throw new Error("THREE.WebGLTextures: Unknown depthTexture format.")}function ye(P){const y=i.get(P),te=P.isWebGLCubeRenderTarget===!0;if(y.__boundDepthTexture!==P.depthTexture){const Ae=P.depthTexture;if(y.__depthDisposeCallback&&y.__depthDisposeCallback(),Ae){const Ee=()=>{delete y.__boundDepthTexture,delete y.__depthDisposeCallback,Ae.removeEventListener("dispose",Ee)};Ae.addEventListener("dispose",Ee),y.__depthDisposeCallback=Ee}y.__boundDepthTexture=Ae}if(P.depthTexture&&!y.__autoAllocateDepthBuffer)if(te)for(let Ae=0;Ae<6;Ae++)ae(y.__webglFramebuffer[Ae],P,Ae);else P.texture.mipmaps.length>0?ae(y.__webglFramebuffer[0],P,0):ae(y.__webglFramebuffer,P,0);else if(te){y.__webglDepthbuffer=[];for(let Ae=0;Ae<6;Ae++)if(t.bindFramebuffer(n.FRAMEBUFFER,y.__webglFramebuffer[Ae]),y.__webglDepthbuffer[Ae]===void 0)y.__webglDepthbuffer[Ae]=n.createRenderbuffer(),pe(y.__webglDepthbuffer[Ae],P,!1);else{const Ee=P.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT,ze=y.__webglDepthbuffer[Ae];n.bindRenderbuffer(n.RENDERBUFFER,ze),n.framebufferRenderbuffer(n.FRAMEBUFFER,Ee,n.RENDERBUFFER,ze)}}else if(P.texture.mipmaps.length>0?t.bindFramebuffer(n.FRAMEBUFFER,y.__webglFramebuffer[0]):t.bindFramebuffer(n.FRAMEBUFFER,y.__webglFramebuffer),y.__webglDepthbuffer===void 0)y.__webglDepthbuffer=n.createRenderbuffer(),pe(y.__webglDepthbuffer,P,!1);else{const Ee=P.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT,ze=y.__webglDepthbuffer;n.bindRenderbuffer(n.RENDERBUFFER,ze),n.framebufferRenderbuffer(n.FRAMEBUFFER,Ee,n.RENDERBUFFER,ze)}t.bindFramebuffer(n.FRAMEBUFFER,null)}function he(P,y,te){const Ae=i.get(P);y!==void 0&&ee(Ae.__webglFramebuffer,P,P.texture,n.COLOR_ATTACHMENT0,n.TEXTURE_2D,0),te!==void 0&&ye(P)}function le(P){const y=P.texture,te=i.get(P),Ae=i.get(y);P.addEventListener("dispose",z),U(P);const Ee=P.textures,ze=P.isWebGLCubeRenderTarget===!0,Fe=Ee.length>1;if(Fe||(Ae.__webglTexture===void 0&&(Ae.__webglTexture=n.createTexture()),Ae.__version=y.version,a.memory.textures++),ze){te.__webglFramebuffer=[];for(let be=0;be<6;be++)if(y.mipmaps.length>0){te.__webglFramebuffer[be]=[];for(let Te=0;Te<y.mipmaps.length;Te++)te.__webglFramebuffer[be][Te]=n.createFramebuffer()}else te.__webglFramebuffer[be]=n.createFramebuffer()}else{if(y.mipmaps.length>0){te.__webglFramebuffer=[];for(let be=0;be<y.mipmaps.length;be++)te.__webglFramebuffer[be]=n.createFramebuffer()}else te.__webglFramebuffer=n.createFramebuffer();if(Fe)for(let be=0,Te=Ee.length;be<Te;be++){const He=i.get(Ee[be]);He.__webglTexture===void 0&&(He.__webglTexture=n.createTexture(),a.memory.textures++)}if(P.samples>0&&Me(P)===!1){te.__webglMultisampledFramebuffer=n.createFramebuffer(),te.__webglColorRenderbuffer=[],t.bindFramebuffer(n.FRAMEBUFFER,te.__webglMultisampledFramebuffer);for(let be=0;be<Ee.length;be++){const Te=Ee[be];te.__webglColorRenderbuffer[be]=n.createRenderbuffer(),n.bindRenderbuffer(n.RENDERBUFFER,te.__webglColorRenderbuffer[be]);const He=s.convert(Te.format,Te.colorSpace),Qe=s.convert(Te.type),F=w(Te.internalFormat,He,Qe,Te.normalized,Te.colorSpace,P.isXRRenderTarget===!0),we=Ce(P);n.renderbufferStorageMultisample(n.RENDERBUFFER,we,F,P.width,P.height),n.framebufferRenderbuffer(n.FRAMEBUFFER,n.COLOR_ATTACHMENT0+be,n.RENDERBUFFER,te.__webglColorRenderbuffer[be])}n.bindRenderbuffer(n.RENDERBUFFER,null),P.depthBuffer&&(te.__webglDepthRenderbuffer=n.createRenderbuffer(),pe(te.__webglDepthRenderbuffer,P,!0)),t.bindFramebuffer(n.FRAMEBUFFER,null)}}if(ze){t.bindTexture(n.TEXTURE_CUBE_MAP,Ae.__webglTexture),B(n.TEXTURE_CUBE_MAP,y);for(let be=0;be<6;be++)if(y.mipmaps.length>0)for(let Te=0;Te<y.mipmaps.length;Te++)ee(te.__webglFramebuffer[be][Te],P,y,n.COLOR_ATTACHMENT0,n.TEXTURE_CUBE_MAP_POSITIVE_X+be,Te);else ee(te.__webglFramebuffer[be],P,y,n.COLOR_ATTACHMENT0,n.TEXTURE_CUBE_MAP_POSITIVE_X+be,0);E(y)?S(n.TEXTURE_CUBE_MAP):y.mipmaps.length>0&&n.texParameteri(n.TEXTURE_CUBE_MAP,n.TEXTURE_MAX_LEVEL,y.mipmaps.length-1),t.unbindTexture()}else if(Fe){for(let be=0,Te=Ee.length;be<Te;be++){const He=Ee[be],Qe=i.get(He);let F=n.TEXTURE_2D;(P.isWebGL3DRenderTarget||P.isWebGLArrayRenderTarget)&&(F=P.isWebGL3DRenderTarget?n.TEXTURE_3D:n.TEXTURE_2D_ARRAY),t.bindTexture(F,Qe.__webglTexture),B(F,He),ee(te.__webglFramebuffer,P,He,n.COLOR_ATTACHMENT0+be,F,0),E(He)&&S(F)}t.unbindTexture()}else{let be=n.TEXTURE_2D;if((P.isWebGL3DRenderTarget||P.isWebGLArrayRenderTarget)&&(be=P.isWebGL3DRenderTarget?n.TEXTURE_3D:n.TEXTURE_2D_ARRAY),t.bindTexture(be,Ae.__webglTexture),B(be,y),y.mipmaps.length>0)for(let Te=0;Te<y.mipmaps.length;Te++)ee(te.__webglFramebuffer[Te],P,y,n.COLOR_ATTACHMENT0,be,Te);else ee(te.__webglFramebuffer,P,y,n.COLOR_ATTACHMENT0,be,0);E(y)?S(be):y.mipmaps.length>0&&n.texParameteri(be,n.TEXTURE_MAX_LEVEL,y.mipmaps.length-1),t.unbindTexture()}P.depthBuffer&&ye(P)}function L(P){const y=P.textures;for(let te=0,Ae=y.length;te<Ae;te++){const Ee=y[te];if(E(Ee)&&Ee.mipmapsAutoUpdate===!0){const ze=R(P),Fe=i.get(Ee).__webglTexture;t.bindTexture(ze,Fe),S(ze),t.unbindTexture()}}}const Oe=[];function Ne(P){if(P.samples>0){if(Me(P)===!1){const y=P.textures,te=P.width,Ae=P.height;let Ee=n.COLOR_BUFFER_BIT;const ze=P.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT,Fe=i.get(P),be=y.length>1;if(be)for(let He=0;He<y.length;He++)t.bindFramebuffer(n.FRAMEBUFFER,Fe.__webglMultisampledFramebuffer),n.framebufferRenderbuffer(n.FRAMEBUFFER,n.COLOR_ATTACHMENT0+He,n.RENDERBUFFER,null),t.bindFramebuffer(n.FRAMEBUFFER,Fe.__webglFramebuffer),n.framebufferTexture2D(n.DRAW_FRAMEBUFFER,n.COLOR_ATTACHMENT0+He,n.TEXTURE_2D,null,0);t.bindFramebuffer(n.READ_FRAMEBUFFER,Fe.__webglMultisampledFramebuffer),P.texture.mipmaps.length>0?t.bindFramebuffer(n.DRAW_FRAMEBUFFER,Fe.__webglFramebuffer[0]):t.bindFramebuffer(n.DRAW_FRAMEBUFFER,Fe.__webglFramebuffer);for(let He=0;He<y.length;He++){if(P.resolveDepthBuffer&&(P.depthBuffer&&(Ee|=n.DEPTH_BUFFER_BIT),P.stencilBuffer&&P.resolveStencilBuffer&&(Ee|=n.STENCIL_BUFFER_BIT)),be){n.framebufferRenderbuffer(n.READ_FRAMEBUFFER,n.COLOR_ATTACHMENT0,n.RENDERBUFFER,Fe.__webglColorRenderbuffer[He]);const Qe=i.get(y[He]).__webglTexture;n.framebufferTexture2D(n.DRAW_FRAMEBUFFER,n.COLOR_ATTACHMENT0,n.TEXTURE_2D,Qe,0)}n.blitFramebuffer(0,0,te,Ae,0,0,te,Ae,Ee,n.NEAREST),l===!0&&(Oe.length=0,Oe.push(n.COLOR_ATTACHMENT0+He),P.depthBuffer&&P.storeMultisampledDepthBuffer===!1&&Oe.push(ze),n.invalidateFramebuffer(n.READ_FRAMEBUFFER,Oe))}if(t.bindFramebuffer(n.READ_FRAMEBUFFER,null),t.bindFramebuffer(n.DRAW_FRAMEBUFFER,null),be)for(let He=0;He<y.length;He++){t.bindFramebuffer(n.FRAMEBUFFER,Fe.__webglMultisampledFramebuffer),n.framebufferRenderbuffer(n.FRAMEBUFFER,n.COLOR_ATTACHMENT0+He,n.RENDERBUFFER,Fe.__webglColorRenderbuffer[He]);const Qe=i.get(y[He]).__webglTexture;t.bindFramebuffer(n.FRAMEBUFFER,Fe.__webglFramebuffer),n.framebufferTexture2D(n.DRAW_FRAMEBUFFER,n.COLOR_ATTACHMENT0+He,n.TEXTURE_2D,Qe,0)}t.bindFramebuffer(n.DRAW_FRAMEBUFFER,Fe.__webglMultisampledFramebuffer)}else if(P.depthBuffer&&P.storeMultisampledDepthBuffer===!1&&l){const y=P.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT;n.invalidateFramebuffer(n.DRAW_FRAMEBUFFER,[y])}}}function Ce(P){return Math.min(r.maxSamples,P.samples)}function Me(P){const y=i.get(P);return P.samples>0&&e.has("WEBGL_multisampled_render_to_texture")===!0&&y.__useRenderToTexture!==!1}function Ue(P){const y=a.render.frame;u.get(P)!==y&&(u.set(P,y),P.update())}function ke(P,y){const te=P.colorSpace,Ae=P.format,Ee=P.type;return P.isCompressedTexture===!0||P.isVideoTexture===!0||te!==zl&&te!==Fr&&(Tt.getTransfer(te)===Ot?(Ae!==Xi||Ee!==ei)&&pt("WebGLTextures: sRGB encoded textures have to use RGBAFormat and UnsignedByteType."):Ct("WebGLTextures: Unsupported texture color space:",te)),y}function $e(P){return typeof HTMLImageElement<"u"&&P instanceof HTMLImageElement?(c.width=P.naturalWidth||P.width,c.height=P.naturalHeight||P.height):typeof VideoFrame<"u"&&P instanceof VideoFrame?(c.width=P.displayWidth,c.height=P.displayHeight):(c.width=P.width,c.height=P.height),c}this.allocateTextureUnit=Se,this.resetTextureUnits=fe,this.getTextureUnits=ie,this.setTextureUnits=_e,this.setTexture2D=re,this.setTexture2DArray=ge,this.setTexture3D=xe,this.setTextureCube=W,this.rebindTextures=he,this.setupRenderTarget=le,this.updateRenderTargetMipmap=L,this.updateMultisampleRenderTarget=Ne,this.setupDepthRenderbuffer=ye,this.setupFrameBufferTexture=ee,this.useMultisampledRTT=Me,this.dispose=k}function EE(n,e){function t(i,r=Fr){let s;const a=Tt.getTransfer(r);if(i===ei)return n.UNSIGNED_BYTE;if(i===zf)return n.UNSIGNED_SHORT_4_4_4_4;if(i===Bf)return n.UNSIGNED_SHORT_5_5_5_1;if(i===_m)return n.UNSIGNED_INT_5_9_9_9_REV;if(i===xm)return n.UNSIGNED_INT_10F_11F_11F_REV;if(i===vm)return n.BYTE;if(i===gm)return n.SHORT;if(i===fo)return n.UNSIGNED_SHORT;if(i===Of)return n.INT;if(i===ji)return n.UNSIGNED_INT;if(i===mi)return n.FLOAT;if(i===er)return n.HALF_FLOAT;if(i===Mm)return n.ALPHA;if(i===Sm)return n.RGB;if(i===Xi)return n.RGBA;if(i===yr)return n.DEPTH_COMPONENT;if(i===fr)return n.DEPTH_STENCIL;if(i===kf)return n.RED;if(i===Gf)return n.RED_INTEGER;if(i===ys)return n.RG;if(i===Hf)return n.RG_INTEGER;if(i===Vf)return n.RGBA_INTEGER;if(i===xl||i===Ml||i===Sl||i===yl)if(a===Ot)if(s=e.get("WEBGL_compressed_texture_s3tc_srgb"),s!==null){if(i===xl)return s.COMPRESSED_SRGB_S3TC_DXT1_EXT;if(i===Ml)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT1_EXT;if(i===Sl)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT3_EXT;if(i===yl)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT5_EXT}else return null;else if(s=e.get("WEBGL_compressed_texture_s3tc"),s!==null){if(i===xl)return s.COMPRESSED_RGB_S3TC_DXT1_EXT;if(i===Ml)return s.COMPRESSED_RGBA_S3TC_DXT1_EXT;if(i===Sl)return s.COMPRESSED_RGBA_S3TC_DXT3_EXT;if(i===yl)return s.COMPRESSED_RGBA_S3TC_DXT5_EXT}else return null;if(i===yu||i===bu||i===wu||i===Eu)if(s=e.get("WEBGL_compressed_texture_pvrtc"),s!==null){if(i===yu)return s.COMPRESSED_RGB_PVRTC_4BPPV1_IMG;if(i===bu)return s.COMPRESSED_RGB_PVRTC_2BPPV1_IMG;if(i===wu)return s.COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;if(i===Eu)return s.COMPRESSED_RGBA_PVRTC_2BPPV1_IMG}else return null;if(i===Tu||i===Au||i===Ru||i===Cu||i===Pu||i===Ul||i===Lu)if(s=e.get("WEBGL_compressed_texture_etc"),s!==null){if(i===Tu||i===Au)return a===Ot?s.COMPRESSED_SRGB8_ETC2:s.COMPRESSED_RGB8_ETC2;if(i===Ru)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ETC2_EAC:s.COMPRESSED_RGBA8_ETC2_EAC;if(i===Cu)return s.COMPRESSED_R11_EAC;if(i===Pu)return s.COMPRESSED_SIGNED_R11_EAC;if(i===Ul)return s.COMPRESSED_RG11_EAC;if(i===Lu)return s.COMPRESSED_SIGNED_RG11_EAC}else return null;if(i===Iu||i===Nu||i===Du||i===Uu||i===Fu||i===Ou||i===zu||i===Bu||i===ku||i===Gu||i===Hu||i===Vu||i===Wu||i===Xu)if(s=e.get("WEBGL_compressed_texture_astc"),s!==null){if(i===Iu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_4x4_KHR:s.COMPRESSED_RGBA_ASTC_4x4_KHR;if(i===Nu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_5x4_KHR:s.COMPRESSED_RGBA_ASTC_5x4_KHR;if(i===Du)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_5x5_KHR:s.COMPRESSED_RGBA_ASTC_5x5_KHR;if(i===Uu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_6x5_KHR:s.COMPRESSED_RGBA_ASTC_6x5_KHR;if(i===Fu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_6x6_KHR:s.COMPRESSED_RGBA_ASTC_6x6_KHR;if(i===Ou)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x5_KHR:s.COMPRESSED_RGBA_ASTC_8x5_KHR;if(i===zu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x6_KHR:s.COMPRESSED_RGBA_ASTC_8x6_KHR;if(i===Bu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x8_KHR:s.COMPRESSED_RGBA_ASTC_8x8_KHR;if(i===ku)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x5_KHR:s.COMPRESSED_RGBA_ASTC_10x5_KHR;if(i===Gu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x6_KHR:s.COMPRESSED_RGBA_ASTC_10x6_KHR;if(i===Hu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x8_KHR:s.COMPRESSED_RGBA_ASTC_10x8_KHR;if(i===Vu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x10_KHR:s.COMPRESSED_RGBA_ASTC_10x10_KHR;if(i===Wu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_12x10_KHR:s.COMPRESSED_RGBA_ASTC_12x10_KHR;if(i===Xu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_12x12_KHR:s.COMPRESSED_RGBA_ASTC_12x12_KHR}else return null;if(i===qu||i===Yu||i===Zu)if(s=e.get("EXT_texture_compression_bptc"),s!==null){if(i===qu)return a===Ot?s.COMPRESSED_SRGB_ALPHA_BPTC_UNORM_EXT:s.COMPRESSED_RGBA_BPTC_UNORM_EXT;if(i===Yu)return s.COMPRESSED_RGB_BPTC_SIGNED_FLOAT_EXT;if(i===Zu)return s.COMPRESSED_RGB_BPTC_UNSIGNED_FLOAT_EXT}else return null;if(i===Ju||i===Ku||i===Fl||i===$u)if(s=e.get("EXT_texture_compression_rgtc"),s!==null){if(i===Ju)return s.COMPRESSED_RED_RGTC1_EXT;if(i===Ku)return s.COMPRESSED_SIGNED_RED_RGTC1_EXT;if(i===Fl)return s.COMPRESSED_RED_GREEN_RGTC2_EXT;if(i===$u)return s.COMPRESSED_SIGNED_RED_GREEN_RGTC2_EXT}else return null;return i===ua?n.UNSIGNED_INT_24_8:n[i]!==void 0?n[i]:null}return{convert:t}}const TE=`
void main() {

	gl_Position = vec4( position, 1.0 );

}`,AE=`
uniform sampler2DArray depthColor;
uniform float depthWidth;
uniform float depthHeight;

void main() {

	vec2 coord = vec2( gl_FragCoord.x / depthWidth, gl_FragCoord.y / depthHeight );

	if ( coord.x >= 1.0 ) {

		gl_FragDepth = texture( depthColor, vec3( coord.x - 1.0, coord.y, 1 ) ).r;

	} else {

		gl_FragDepth = texture( depthColor, vec3( coord.x, coord.y, 0 ) ).r;

	}

}`;class RE{constructor(){this.texture=null,this.mesh=null,this.depthNear=0,this.depthFar=0}init(e,t){if(this.texture===null){const i=new Vm(e.texture);(e.depthNear!==t.depthNear||e.depthFar!==t.depthFar)&&(this.depthNear=e.depthNear,this.depthFar=e.depthFar),this.texture=i}}getMesh(e){if(this.texture!==null&&this.mesh===null){const t=e.cameras[0].viewport,i=new Ui({vertexShader:TE,fragmentShader:AE,uniforms:{depthColor:{value:this.texture},depthWidth:{value:t.z},depthHeight:{value:t.w}}});this.mesh=new xn(new ps(20,20),i)}return this.mesh}reset(){this.texture=null,this.mesh=null}getDepthTexture(){return this.texture}}class CE extends Es{constructor(e,t){super();const i=this;let r=null,s=1,a=null,o="local-floor",l=1,c=null,u=null,f=null,h=null,d=null,g=null;const x=typeof XRWebGLBinding<"u",m=new RE,v={},M=t.getContextAttributes();let E=null,S=null;const R=[],w=[],_=new Ge;let b=null,U=null;const C=new Qn;C.viewport=new Zt;const I=new Qn;I.viewport=new Zt;const z=[C,I],D=new O1;let G=null,k=null;this.cameraAutoUpdate=!0,this.enabled=!1,this.isPresenting=!1,this.getController=function(O){let re=R[O];return re===void 0&&(re=new Ec,R[O]=re),re.getTargetRaySpace()},this.getControllerGrip=function(O){let re=R[O];return re===void 0&&(re=new Ec,R[O]=re),re.getGripSpace()},this.getHand=function(O){let re=R[O];return re===void 0&&(re=new Ec,R[O]=re),re.getHandSpace()};function se(O){const re=w.indexOf(O.inputSource);if(re===-1)return;const ge=R[re];ge!==void 0&&(ge.update(O.inputSource,O.frame,c||a),ge.dispatchEvent({type:O.type,data:O.inputSource}))}function H(){r.removeEventListener("select",se),r.removeEventListener("selectstart",se),r.removeEventListener("selectend",se),r.removeEventListener("squeeze",se),r.removeEventListener("squeezestart",se),r.removeEventListener("squeezeend",se),r.removeEventListener("end",H),r.removeEventListener("inputsourceschange",ne);for(let O=0;O<R.length;O++){const re=w[O];re!==null&&(w[O]=null,R[O].disconnect(re))}G=null,k=null,m.reset();for(const O in v)delete v[O];if(e.setRenderTarget(E),d=null,h=null,f=null,r=null,S=null,Se.stop(),i.isPresenting=!1,e.setPixelRatio(b),e.setSize(_.width,_.height,!1),U!==null){const O=U.camera;O.fov=U.fov,O.zoom=U.zoom,O.updateProjectionMatrix(),U=null}i.dispatchEvent({type:"sessionend"})}this.setFramebufferScaleFactor=function(O){s=O,i.isPresenting===!0&&pt("WebXRManager: Cannot change framebuffer scale while presenting.")},this.setReferenceSpaceType=function(O){o=O,i.isPresenting===!0&&pt("WebXRManager: Cannot change reference space type while presenting.")},this.getReferenceSpace=function(){return c||a},this.setReferenceSpace=function(O){c=O},this.getBaseLayer=function(){return h!==null?h:d},this.getBinding=function(){return f===null&&x&&(f=new XRWebGLBinding(r,t)),f},this.getFrame=function(){return g},this.getSession=function(){return r},this.setSession=async function(O){if(r=O,r!==null){if(E=e.getRenderTarget(),r.addEventListener("select",se),r.addEventListener("selectstart",se),r.addEventListener("selectend",se),r.addEventListener("squeeze",se),r.addEventListener("squeezestart",se),r.addEventListener("squeezeend",se),r.addEventListener("end",H),r.addEventListener("inputsourceschange",ne),M.xrCompatible!==!0&&await t.makeXRCompatible(),b=e.getPixelRatio(),e.getSize(_),x&&"createProjectionLayer"in XRWebGLBinding.prototype){let ge=null,xe=null,W=null;M.depth&&(W=M.stencil?t.DEPTH24_STENCIL8:t.DEPTH_COMPONENT24,ge=M.stencil?fr:yr,xe=M.stencil?ua:ji);const V={colorFormat:t.RGBA8,depthFormat:W,scaleFactor:s};f=this.getBinding(),h=f.createProjectionLayer(V),r.updateRenderState({layers:[h]}),e.setPixelRatio(1),e.setSize(h.textureWidth,h.textureHeight,!1),S=new Zi(h.textureWidth,h.textureHeight,{format:Xi,type:ei,depthTexture:new fa(h.textureWidth,h.textureHeight,xe,void 0,void 0,void 0,void 0,void 0,void 0,ge),stencilBuffer:M.stencil,colorSpace:e.outputColorSpace,samples:M.antialias?4:0,resolveDepthBuffer:h.ignoreDepthValues===!1,resolveStencilBuffer:h.ignoreDepthValues===!1,storeMultisampledDepthBuffer:h.ignoreDepthValues===!1,storeMultisampledStencilBuffer:h.ignoreDepthValues===!1})}else{const ge={antialias:M.antialias,alpha:!0,depth:M.depth,stencil:M.stencil,framebufferScaleFactor:s};d=new XRWebGLLayer(r,t,ge),r.updateRenderState({baseLayer:d}),e.setPixelRatio(1),e.setSize(d.framebufferWidth,d.framebufferHeight,!1),S=new Zi(d.framebufferWidth,d.framebufferHeight,{format:Xi,type:ei,colorSpace:e.outputColorSpace,stencilBuffer:M.stencil,resolveDepthBuffer:d.ignoreDepthValues===!1,resolveStencilBuffer:d.ignoreDepthValues===!1,storeMultisampledDepthBuffer:d.ignoreDepthValues===!1,storeMultisampledStencilBuffer:d.ignoreDepthValues===!1})}S.isXRRenderTarget=!0,this.setFoveation(l),c=null,a=await r.requestReferenceSpace(o),Se.setContext(r),Se.start(),i.isPresenting=!0,i.dispatchEvent({type:"sessionstart"})}},this.getEnvironmentBlendMode=function(){if(r!==null)return r.environmentBlendMode},this.getDepthTexture=function(){return m.getDepthTexture()};function ne(O){for(let re=0;re<O.removed.length;re++){const ge=O.removed[re],xe=w.indexOf(ge);xe>=0&&(w[xe]=null,R[xe].disconnect(ge))}for(let re=0;re<O.added.length;re++){const ge=O.added[re];let xe=w.indexOf(ge);if(xe===-1){for(let V=0;V<R.length;V++)if(V>=w.length){w.push(ge),xe=V;break}else if(w[V]===null){w[V]=ge,xe=V;break}if(xe===-1)break}const W=R[xe];W&&W.connect(ge)}}function j(O,re){re===null?O.matrixWorld.copy(O.matrix):O.matrixWorld.multiplyMatrices(re.matrixWorld,O.matrix),O.matrixWorldInverse.copy(O.matrixWorld).invert()}this.updateCamera=function(O){if(r===null)return;let re=O.near,ge=O.far;m.texture!==null&&(m.depthNear>0&&(re=m.depthNear),m.depthFar>0&&(ge=m.depthFar)),D.near=I.near=C.near=re,D.far=I.far=C.far=ge,(G!==D.near||k!==D.far)&&(r.updateRenderState({depthNear:D.near,depthFar:D.far}),G=D.near,k=D.far),D.layers.mask=O.layers.mask|6,C.layers.mask=D.layers.mask&-5,I.layers.mask=D.layers.mask&-3;const xe=O.parent,W=D.cameras;j(D,xe);for(let V=0;V<W.length;V++)j(W[V],xe);D.projectionMatrix.copy(C.projectionMatrix),D.projectionMatrixInverse.copy(C.projectionMatrixInverse),U===null&&O.isPerspectiveCamera&&(U={camera:O,fov:O.fov,zoom:O.zoom}),fe(O,D,xe)};function fe(O,re,ge){ge===null?O.matrix.copy(re.matrixWorld):(O.matrix.copy(ge.matrixWorld),O.matrix.invert(),O.matrix.multiply(re.matrixWorld)),O.matrix.decompose(O.position,O.quaternion,O.scale),O.updateMatrixWorld(!0),O.projectionMatrix.copy(re.projectionMatrix),O.projectionMatrixInverse.copy(re.projectionMatrixInverse),O.isPerspectiveCamera&&(O.fov=Hl*2*Math.atan(1/O.projectionMatrix.elements[5]),O.zoom=1)}this.getCamera=function(){return D},this.getFoveation=function(){if(!(h===null&&d===null))return l},this.setFoveation=function(O){l=O,h!==null&&(h.fixedFoveation=O),d!==null&&d.fixedFoveation!==void 0&&(d.fixedFoveation=O)},this.hasDepthSensing=function(){return m.texture!==null},this.getDepthSensingMesh=function(){return m.getMesh(D)},this.getCameraTexture=function(O){return v[O]};let ie=null;function _e(O,re){if(u=re.getViewerPose(c||a),g=re,u!==null){const ge=u.views;d!==null&&(e.setRenderTargetFramebuffer(S,d.framebuffer),e.setRenderTarget(S));let xe=!1;ge.length!==D.cameras.length&&(D.cameras.length=0,xe=!0);for(let q=0;q<ge.length;q++){const B=ge[q];let $=null;if(d!==null)$=d.getViewport(B);else{const N=f.getViewSubImage(h,B);$=N.viewport,q===0&&(e.setRenderTargetTextures(S,N.colorTexture,N.depthStencilTexture),e.setRenderTarget(S))}let T=z[q];T===void 0&&(T=new Qn,T.layers.enable(q),T.viewport=new Zt,z[q]=T),T.matrix.fromArray(B.transform.matrix),T.matrix.decompose(T.position,T.quaternion,T.scale),T.projectionMatrix.fromArray(B.projectionMatrix),T.projectionMatrixInverse.copy(T.projectionMatrix).invert(),T.viewport.set($.x,$.y,$.width,$.height),q===0&&(D.matrix.copy(T.matrix),D.matrix.decompose(D.position,D.quaternion,D.scale)),xe===!0&&D.cameras.push(T)}const W=r.enabledFeatures;if(W&&W.includes("depth-sensing")&&r.depthUsage=="gpu-optimized"&&x){f=i.getBinding();const q=f.getDepthInformation(ge[0]);q&&q.isValid&&q.texture&&m.init(q,r.renderState)}if(W&&W.includes("camera-access")&&x){e.state.unbindTexture(),f=i.getBinding();for(let q=0;q<ge.length;q++){const B=ge[q].camera;if(B){let $=v[B];$||($=new Vm,v[B]=$);const T=f.getCameraImage(B);$.sourceTexture=T}}}}for(let ge=0;ge<R.length;ge++){const xe=w[ge],W=R[ge];xe!==null&&W!==void 0&&W.update(xe,re,c||a)}ie&&ie(O,re),re.detectedPlanes&&i.dispatchEvent({type:"planesdetected",data:re}),g=null}const Se=new nv;Se.setAnimationLoop(_e),this.setAnimationLoop=function(O){ie=O},this.dispose=function(){}}}const PE=new Ft,dv=new mt;dv.set(-1,0,0,0,1,0,0,0,1);function LE(n,e){function t(m,v){m.matrixAutoUpdate===!0&&m.updateMatrix(),v.value.copy(m.matrix)}function i(m,v){v.color.getRGB(m.fogColor.value,Qm(n)),v.isFog?(m.fogNear.value=v.near,m.fogFar.value=v.far):v.isFogExp2&&(m.fogDensity.value=v.density)}function r(m,v,M,E,S){v.isNodeMaterial?v.uniformsNeedUpdate=!1:v.isMeshBasicMaterial?s(m,v):v.isMeshLambertMaterial?(s(m,v),v.envMap&&(m.envMapIntensity.value=v.envMapIntensity)):v.isMeshToonMaterial?(s(m,v),f(m,v)):v.isMeshPhongMaterial?(s(m,v),u(m,v),v.envMap&&(m.envMapIntensity.value=v.envMapIntensity)):v.isMeshStandardMaterial?(s(m,v),h(m,v),v.isMeshPhysicalMaterial&&d(m,v,S)):v.isMeshMatcapMaterial?(s(m,v),g(m,v)):v.isMeshDepthMaterial?s(m,v):v.isMeshDistanceMaterial?(s(m,v),x(m,v)):v.isMeshNormalMaterial?s(m,v):v.isLineBasicMaterial?(a(m,v),v.isLineDashedMaterial&&o(m,v)):v.isPointsMaterial?l(m,v,M,E):v.isSpriteMaterial?c(m,v):v.isShadowMaterial?(m.color.value.copy(v.color),m.opacity.value=v.opacity):v.isShaderMaterial&&(v.uniformsNeedUpdate=!1)}function s(m,v){m.opacity.value=v.opacity,v.color&&m.diffuse.value.copy(v.color),v.emissive&&m.emissive.value.copy(v.emissive).multiplyScalar(v.emissiveIntensity),v.map&&(m.map.value=v.map,t(v.map,m.mapTransform)),v.alphaMap&&(m.alphaMap.value=v.alphaMap,t(v.alphaMap,m.alphaMapTransform)),v.bumpMap&&(m.bumpMap.value=v.bumpMap,t(v.bumpMap,m.bumpMapTransform),m.bumpScale.value=v.bumpScale,v.side===Bn&&(m.bumpScale.value*=-1)),v.normalMap&&(m.normalMap.value=v.normalMap,t(v.normalMap,m.normalMapTransform),m.normalScale.value.copy(v.normalScale),v.side===Bn&&m.normalScale.value.negate()),v.displacementMap&&(m.displacementMap.value=v.displacementMap,t(v.displacementMap,m.displacementMapTransform),m.displacementScale.value=v.displacementScale,m.displacementBias.value=v.displacementBias),v.emissiveMap&&(m.emissiveMap.value=v.emissiveMap,t(v.emissiveMap,m.emissiveMapTransform)),v.specularMap&&(m.specularMap.value=v.specularMap,t(v.specularMap,m.specularMapTransform)),v.alphaTest>0&&(m.alphaTest.value=v.alphaTest);const M=e.get(v),E=M.envMap,S=M.envMapRotation;E&&(m.envMap.value=E,m.envMapRotation.value.setFromMatrix4(PE.makeRotationFromEuler(S)).transpose(),E.isCubeTexture&&E.isRenderTargetTexture===!1&&m.envMapRotation.value.premultiply(dv),m.reflectivity.value=v.reflectivity,m.ior.value=v.ior,m.refractionRatio.value=v.refractionRatio),v.lightMap&&(m.lightMap.value=v.lightMap,m.lightMapIntensity.value=v.lightMapIntensity,t(v.lightMap,m.lightMapTransform)),v.aoMap&&(m.aoMap.value=v.aoMap,m.aoMapIntensity.value=v.aoMapIntensity,t(v.aoMap,m.aoMapTransform))}function a(m,v){m.diffuse.value.copy(v.color),m.opacity.value=v.opacity,v.map&&(m.map.value=v.map,t(v.map,m.mapTransform))}function o(m,v){m.dashSize.value=v.dashSize,m.totalSize.value=v.dashSize+v.gapSize,m.scale.value=v.scale}function l(m,v,M,E){m.diffuse.value.copy(v.color),m.opacity.value=v.opacity,m.size.value=v.size*M,m.scale.value=E*.5,v.map&&(m.map.value=v.map,t(v.map,m.uvTransform)),v.alphaMap&&(m.alphaMap.value=v.alphaMap,t(v.alphaMap,m.alphaMapTransform)),v.alphaTest>0&&(m.alphaTest.value=v.alphaTest)}function c(m,v){m.diffuse.value.copy(v.color),m.opacity.value=v.opacity,m.rotation.value=v.rotation,v.map&&(m.map.value=v.map,t(v.map,m.mapTransform)),v.alphaMap&&(m.alphaMap.value=v.alphaMap,t(v.alphaMap,m.alphaMapTransform)),v.alphaTest>0&&(m.alphaTest.value=v.alphaTest)}function u(m,v){m.specular.value.copy(v.specular),m.shininess.value=Math.max(v.shininess,1e-4)}function f(m,v){v.gradientMap&&(m.gradientMap.value=v.gradientMap)}function h(m,v){m.metalness.value=v.metalness,v.metalnessMap&&(m.metalnessMap.value=v.metalnessMap,t(v.metalnessMap,m.metalnessMapTransform)),m.roughness.value=v.roughness,v.roughnessMap&&(m.roughnessMap.value=v.roughnessMap,t(v.roughnessMap,m.roughnessMapTransform)),v.envMap&&(m.envMapIntensity.value=v.envMapIntensity)}function d(m,v,M){m.ior.value=v.ior,v.diffuseRoughness>0&&(m.diffuseRoughness.value=v.diffuseRoughness,v.diffuseRoughnessMap&&(m.diffuseRoughnessMap.value=v.diffuseRoughnessMap,t(v.diffuseRoughnessMap,m.diffuseRoughnessMapTransform))),v.sheen>0&&(m.sheenColor.value.copy(v.sheenColor).multiplyScalar(v.sheen),m.sheenRoughness.value=v.sheenRoughness,v.sheenColorMap&&(m.sheenColorMap.value=v.sheenColorMap,t(v.sheenColorMap,m.sheenColorMapTransform)),v.sheenRoughnessMap&&(m.sheenRoughnessMap.value=v.sheenRoughnessMap,t(v.sheenRoughnessMap,m.sheenRoughnessMapTransform))),v.clearcoat>0&&(m.clearcoat.value=v.clearcoat,m.clearcoatRoughness.value=v.clearcoatRoughness,v.clearcoatMap&&(m.clearcoatMap.value=v.clearcoatMap,t(v.clearcoatMap,m.clearcoatMapTransform)),v.clearcoatRoughnessMap&&(m.clearcoatRoughnessMap.value=v.clearcoatRoughnessMap,t(v.clearcoatRoughnessMap,m.clearcoatRoughnessMapTransform)),v.clearcoatNormalMap&&(m.clearcoatNormalMap.value=v.clearcoatNormalMap,t(v.clearcoatNormalMap,m.clearcoatNormalMapTransform),m.clearcoatNormalScale.value.copy(v.clearcoatNormalScale),v.side===Bn&&m.clearcoatNormalScale.value.negate())),v.dispersion>0&&(m.dispersion.value=v.dispersion),v.retroreflectivity>0&&(m.retroreflectivity.value=v.retroreflectivity),v.iridescence>0&&(m.iridescence.value=v.iridescence,m.iridescenceIOR.value=v.iridescenceIOR,m.iridescenceThicknessMinimum.value=v.iridescenceThicknessMinimum,m.iridescenceThicknessMaximum.value=v.iridescenceThicknessMaximum,v.iridescenceMap&&(m.iridescenceMap.value=v.iridescenceMap,t(v.iridescenceMap,m.iridescenceMapTransform)),v.iridescenceThicknessMap&&(m.iridescenceThicknessMap.value=v.iridescenceThicknessMap,t(v.iridescenceThicknessMap,m.iridescenceThicknessMapTransform))),v.transmission>0&&(m.transmission.value=v.transmission,m.transmissionSamplerMap.value=M.texture,m.transmissionSamplerSize.value.set(M.width,M.height),v.transmissionMap&&(m.transmissionMap.value=v.transmissionMap,t(v.transmissionMap,m.transmissionMapTransform)),m.thickness.value=v.thickness,v.thicknessMap&&(m.thicknessMap.value=v.thicknessMap,t(v.thicknessMap,m.thicknessMapTransform)),m.attenuationDistance.value=v.attenuationDistance,m.attenuationColor.value.copy(v.attenuationColor)),v.anisotropy>0&&(m.anisotropyVector.value.set(v.anisotropy*Math.cos(v.anisotropyRotation),v.anisotropy*Math.sin(v.anisotropyRotation)),v.anisotropyMap&&(m.anisotropyMap.value=v.anisotropyMap,t(v.anisotropyMap,m.anisotropyMapTransform))),m.specularIntensity.value=v.specularIntensity,m.specularColor.value.copy(v.specularColor),v.specularColorMap&&(m.specularColorMap.value=v.specularColorMap,t(v.specularColorMap,m.specularColorMapTransform)),v.specularIntensityMap&&(m.specularIntensityMap.value=v.specularIntensityMap,t(v.specularIntensityMap,m.specularIntensityMapTransform))}function g(m,v){v.matcap&&(m.matcap.value=v.matcap)}function x(m,v){const M=e.get(v).light;m.referencePosition.value.setFromMatrixPosition(M.matrixWorld),m.nearDistance.value=M.shadow.camera.near,m.farDistance.value=M.shadow.camera.far}return{refreshFogUniforms:i,refreshMaterialUniforms:r}}function IE(n,e,t,i){let r={},s={};function a(M,E){const S=E.program;i.uniformBlockBinding(M,S,r[M.id])}function o(M,E){let S=r[M.id];S===void 0&&(g(M),S=l(M),r[M.id]=S,M.addEventListener("dispose",m));const R=E.program;i.updateUBOMapping(M,R);const w=e.render.frame;s[M.id]!==w&&(c(M),s[M.id]=w)}function l(M){const E=n.createBuffer(),S=M.__size,R=M.usage;return n.bindBuffer(n.UNIFORM_BUFFER,E),n.bufferData(n.UNIFORM_BUFFER,S,R),n.bindBuffer(n.UNIFORM_BUFFER,null),E}function c(M){const E=r[M.id],S=M.uniforms,R=M.__cache;n.bindBuffer(n.UNIFORM_BUFFER,E);for(let w=0,_=S.length;w<_;w++){const b=S[w];if(Array.isArray(b))for(let U=0,C=b.length;U<C;U++)u(b[U],w,U,R);else u(b,w,0,R)}n.bindBuffer(n.UNIFORM_BUFFER,null)}function u(M,E,S,R){if(h(M,E,S,R)===!0){const w=M.__offset,_=M.value;if(Array.isArray(_)){let b=0;for(let U=0;U<_.length;U++){const C=_[U],I=x(C,!0);f(C,M.__data,b),b+=I.storage/Float32Array.BYTES_PER_ELEMENT}}else f(_,M.__data,0);n.bufferSubData(n.UNIFORM_BUFFER,w,M.__data)}}function f(M,E,S){typeof M=="number"||typeof M=="boolean"?E[S]=M:M.isMatrix3?(E[S]=M.elements[0],E[S+1]=M.elements[1],E[S+2]=M.elements[2],E[S+3]=0,E[S+4]=M.elements[3],E[S+5]=M.elements[4],E[S+6]=M.elements[5],E[S+7]=0,E[S+8]=M.elements[6],E[S+9]=M.elements[7],E[S+10]=M.elements[8],E[S+11]=0):ArrayBuffer.isView(M)?E.set(M.subarray(0,E.length-S),S):M.toArray(E,S)}function h(M,E,S,R){const w=M.value,_=E+"_"+S;if(Array.isArray(w)){R[_]===void 0&&(R[_]=[]);const b=R[_];let U=!1;for(let C=0;C<w.length;C++)d(w[C],b,C)===!0&&(U=!0);return U}return d(w,R,_)}function d(M,E,S){if(E[S]===void 0)return typeof M=="number"||typeof M=="boolean"?E[S]=M:ArrayBuffer.isView(M)?E[S]=M.slice():E[S]=M.clone(),!0;{const R=E[S];if(typeof M=="number"||typeof M=="boolean"){if(R!==M)return E[S]=M,!0}else{if(ArrayBuffer.isView(M))return!0;if(R.equals(M)===!1)return R.copy(M),!0}}return!1}function g(M){const E=M.uniforms;let S=0;const R=16;for(let _=0,b=E.length;_<b;_++){const U=Array.isArray(E[_])?E[_]:[E[_]];for(let C=0,I=U.length;C<I;C++){const z=U[C],D=Array.isArray(z.value)?z.value:[z.value],G=Array.isArray(E[_])||Array.isArray(z.value);let k=S;for(let H=0,ne=D.length;H<ne;H++){const j=D[H],fe=x(j,G),ie=S%R,_e=ie%fe.boundary,Se=ie+_e;S+=_e,Se!==0&&R-Se<fe.storage&&(S+=R-Se),H===0&&(k=S),S+=fe.storage}const se=z.type==="int"?Int32Array:z.type==="uint"?Uint32Array:Float32Array;z.__data=new se((S-k)/Float32Array.BYTES_PER_ELEMENT),z.__offset=k}}const w=S%R;return w>0&&(S+=R-w),M.__size=S,M.__cache={},this}function x(M,E){const S={boundary:0,storage:0};return typeof M=="number"||typeof M=="boolean"?(S.boundary=4,S.storage=4):M.isVector2?(S.boundary=8,S.storage=8):M.isVector3||M.isColor?(S.boundary=16,S.storage=12):M.isVector4?(S.boundary=16,S.storage=16):M.isMatrix3?(S.boundary=16,S.storage=48):M.isMatrix4?(S.boundary=16,S.storage=64):M.isTexture?pt("WebGLRenderer: Texture samplers can not be part of an uniforms group."):ArrayBuffer.isView(M)?(S.boundary=16,S.storage=M.byteLength):pt("WebGLRenderer: Unsupported uniform value type.",M),E===!0&&(S.boundary=16,S.storage=Math.ceil(S.storage/16)*16),S}function m(M){const E=M.target;E.removeEventListener("dispose",m),n.deleteBuffer(r[E.id]),delete r[E.id],delete s[E.id]}function v(){for(const M in r)n.deleteBuffer(r[M]);r={},s={}}return{bind:a,update:o,dispose:v}}const NE=new Uint16Array([12469,15057,12620,14925,13266,14620,13807,14376,14323,13990,14545,13625,14713,13328,14840,12882,14931,12528,14996,12233,15039,11829,15066,11525,15080,11295,15085,10976,15082,10705,15073,10495,13880,14564,13898,14542,13977,14430,14158,14124,14393,13732,14556,13410,14702,12996,14814,12596,14891,12291,14937,11834,14957,11489,14958,11194,14943,10803,14921,10506,14893,10278,14858,9960,14484,14039,14487,14025,14499,13941,14524,13740,14574,13468,14654,13106,14743,12678,14818,12344,14867,11893,14889,11509,14893,11180,14881,10751,14852,10428,14812,10128,14765,9754,14712,9466,14764,13480,14764,13475,14766,13440,14766,13347,14769,13070,14786,12713,14816,12387,14844,11957,14860,11549,14868,11215,14855,10751,14825,10403,14782,10044,14729,9651,14666,9352,14599,9029,14967,12835,14966,12831,14963,12804,14954,12723,14936,12564,14917,12347,14900,11958,14886,11569,14878,11247,14859,10765,14828,10401,14784,10011,14727,9600,14660,9289,14586,8893,14508,8533,15111,12234,15110,12234,15104,12216,15092,12156,15067,12010,15028,11776,14981,11500,14942,11205,14902,10752,14861,10393,14812,9991,14752,9570,14682,9252,14603,8808,14519,8445,14431,8145,15209,11449,15208,11451,15202,11451,15190,11438,15163,11384,15117,11274,15055,10979,14994,10648,14932,10343,14871,9936,14803,9532,14729,9218,14645,8742,14556,8381,14461,8020,14365,7603,15273,10603,15272,10607,15267,10619,15256,10631,15231,10614,15182,10535,15118,10389,15042,10167,14963,9787,14883,9447,14800,9115,14710,8665,14615,8318,14514,7911,14411,7507,14279,7198,15314,9675,15313,9683,15309,9712,15298,9759,15277,9797,15229,9773,15166,9668,15084,9487,14995,9274,14898,8910,14800,8539,14697,8234,14590,7790,14479,7409,14367,7067,14178,6621,15337,8619,15337,8631,15333,8677,15325,8769,15305,8871,15264,8940,15202,8909,15119,8775,15022,8565,14916,8328,14804,8009,14688,7614,14569,7287,14448,6888,14321,6483,14088,6171,15350,7402,15350,7419,15347,7480,15340,7613,15322,7804,15287,7973,15229,8057,15148,8012,15046,7846,14933,7611,14810,7357,14682,7069,14552,6656,14421,6316,14251,5948,14007,5528,15356,5942,15356,5977,15353,6119,15348,6294,15332,6551,15302,6824,15249,7044,15171,7122,15070,7050,14949,6861,14818,6611,14679,6349,14538,6067,14398,5651,14189,5311,13935,4958,15359,4123,15359,4153,15356,4296,15353,4646,15338,5160,15311,5508,15263,5829,15188,6042,15088,6094,14966,6001,14826,5796,14678,5543,14527,5287,14377,4985,14133,4586,13869,4257,15360,1563,15360,1642,15358,2076,15354,2636,15341,3350,15317,4019,15273,4429,15203,4732,15105,4911,14981,4932,14836,4818,14679,4621,14517,4386,14359,4156,14083,3795,13808,3437,15360,122,15360,137,15358,285,15355,636,15344,1274,15322,2177,15281,2765,15215,3223,15120,3451,14995,3569,14846,3567,14681,3466,14511,3305,14344,3121,14037,2800,13753,2467,15360,0,15360,1,15359,21,15355,89,15346,253,15325,479,15287,796,15225,1148,15133,1492,15008,1749,14856,1882,14685,1886,14506,1783,14324,1608,13996,1398,13702,1183]);let Gi=null;function DE(){return Gi===null&&(Gi=new zm(NE,16,16,ys,er),Gi.name="DFG_LUT",Gi.minFilter=Wn,Gi.magFilter=Wn,Gi.wrapS=dr,Gi.wrapT=dr,Gi.generateMipmaps=!1,Gi.needsUpdate=!0),Gi}class UE{constructor(e={}){const{canvas:t=vM(),context:i=null,depth:r=!0,stencil:s=!1,alpha:a=!1,antialias:o=!1,premultipliedAlpha:l=!0,preserveDrawingBuffer:c=!1,powerPreference:u="default",failIfMajorPerformanceCaveat:f=!1,reversedDepthBuffer:h=!1,outputBufferType:d=ei}=e;this.isWebGLRenderer=!0;let g;if(i!==null){if(typeof WebGLRenderingContext<"u"&&i instanceof WebGLRenderingContext)throw new Error("THREE.WebGLRenderer: WebGL 1 is not supported since r163.");g=i.getContextAttributes().alpha}else g=a;const x=d,m=new Set([Vf,Hf,Gf]),v=new Set([ei,ji,fo,ua,zf,Bf]),M=new Uint32Array(4),E=new Int32Array(4),S={textures:[],min:[],max:[],resolution:[],intensity:[]};let R=null,w=null;const _=[],b=[];let U=null;this.domElement=t,this.debug={checkShaderErrors:!0,diagnostics:{keywords:!1},onShaderError:null},this.autoClear=!0,this.autoClearColor=!0,this.autoClearDepth=!0,this.autoClearStencil=!0,this.sortObjects=!0,this.clippingPlanes=[],this.localClippingEnabled=!1,this.toneMapping=mr,this.toneMappingExposure=1,this.transmissionResolutionScale=1;const C=this;let I=!1,z=null,D=null,G=null,k=null;this._outputColorSpace=$n;let se=0,H=0,ne=null,j=-1,fe=null;const ie=new Zt,_e=new Zt;let Se=null;const O=new bt(0);let re=0,ge=t.width,xe=t.height,W=1,V=null,J=null;const q=new Zt(0,0,ge,xe),B=new Zt(0,0,ge,xe);let $=!1;const T=new po,N=new Xf;let Q=!1,Z=!1;const ee=new Ft,pe=new K,ae=new Zt,ye={background:null,fog:null,environment:null,overrideMaterial:null,isScene:!0};let he=!1;function le(){return ne===null?W:1}let L=i;function Oe(A,Y){return t.getContext(A,Y)}let Ne,Ce,Me,Ue,ke,$e,P,y,te,Ae,Ee,ze,Fe,be,Te,He,Qe,F,we,Le,Be,Xe,qe;try{const A={alpha:!0,depth:r,stencil:s,antialias:o,premultipliedAlpha:l,preserveDrawingBuffer:c,powerPreference:u,failIfMajorPerformanceCaveat:f};if("setAttribute"in t&&t.setAttribute("data-engine",`three.js r${Nf}`),t.addEventListener("webglcontextlost",vt,!1),t.addEventListener("webglcontextrestored",st,!1),t.addEventListener("webglcontextcreationerror",Ye,!1),L===null){const Y="webgl2";if(L=Oe(Y,A),L===null)throw Oe(Y)?new Error("THREE.WebGLRenderer: Error creating WebGL context with your selected attributes."):new Error("THREE.WebGLRenderer: Error creating WebGL context.")}ht()}catch(A){throw t.removeEventListener("webglcontextlost",vt,!1),t.removeEventListener("webglcontextrestored",st,!1),t.removeEventListener("webglcontextcreationerror",Ye,!1),Ct("WebGLRenderer: "+A.message),A}function ht(){Ne=new zb(L),Ne.init(),Be=new EE(L,Ne),Ce=new Ab(L,Ne,e,Be),Me=new bE(L,Ne),Ce.reversedDepthBuffer&&h&&Me.buffers.depth.setReversed(!0),D=L.createFramebuffer(),G=L.createFramebuffer(),k=L.createFramebuffer(),Ue=new Gb(L),ke=new cE,$e=new wE(L,Ne,Me,ke,Ce,Be,Ue),P=new Ob(C),y=new B1(L),Xe=new Eb(L,y),te=new Bb(L,y,Ue,Xe),Ae=new Vb(L,te,y,Xe,Ue),F=new Hb(L,Ce,$e),Te=new Rb(ke),Ee=new lE(C,P,Ne,Ce,Xe,Te),ze=new LE(C,ke),Fe=new fE,be=new gE(Ne),Qe=new wb(C,P,Me,Ae,g,l),He=new yE(C,Ae,Ce),qe=new IE(L,Ue,Ce,Me),we=new Tb(L,Ne,Ue),Le=new kb(L,Ne,Ue),Ue.programs=Ee.programs,C.capabilities=Ce,C.extensions=Ne,C.properties=ke,C.renderLists=Fe,C.shadowMap=He,C.state=Me,C.info=Ue}x!==ei&&(U=new Xb(x,t.width,t.height,o,r,s));const Ie=new CE(C,L);this.xr=Ie,this.getContext=function(){return L},this.getContextAttributes=function(){return L.getContextAttributes()},this.forceContextLoss=function(){const A=Ne.get("WEBGL_lose_context");A&&A.loseContext()},this.forceContextRestore=function(){const A=Ne.get("WEBGL_lose_context");A&&A.restoreContext()},this.getPixelRatio=function(){return W},this.setPixelRatio=function(A){A===void 0||A===W||(W=A,this.setSize(ge,xe,!1))},this.getSize=function(A){return A.set(ge,xe)},this.setSize=function(A,Y,ve=!0){if(Ie.isPresenting){pt("WebGLRenderer: Can't change size while VR device is presenting.");return}ge=A,xe=Y,t.width=Math.floor(A*W),t.height=Math.floor(Y*W),ve===!0&&(t.style.width=A+"px",t.style.height=Y+"px"),U!==null&&U.setSize(t.width,t.height),this.setViewport(0,0,A,Y)},this.getDrawingBufferSize=function(A){return A.set(ge*W,xe*W).floor()},this.setDrawingBufferSize=function(A,Y,ve){ge=A,xe=Y,W=ve,t.width=Math.floor(A*ve),t.height=Math.floor(Y*ve),U!==null&&U.setSize(t.width,t.height),this.setViewport(0,0,A,Y)},this.setEffects=function(A){if(x===ei){Ct("WebGLRenderer: setEffects() requires outputBufferType set to HalfFloatType or FloatType.");return}if(A){for(let Y=0;Y<A.length;Y++)if(A[Y].isOutputPass===!0){pt("WebGLRenderer: OutputPass is not needed in setEffects(). Tone mapping and color space conversion are applied automatically.");break}}U.setEffects(A||[])},this.getCurrentViewport=function(A){return A.copy(ie)},this.getViewport=function(A){return A.copy(q)},this.setViewport=function(A,Y,ve,ue){A.isVector4?q.set(A.x,A.y,A.z,A.w):q.set(A,Y,ve,ue),Me.viewport(ie.copy(q).multiplyScalar(le()).round())},this.getScissor=function(A){return A.copy(B)},this.setScissor=function(A,Y,ve,ue){A.isVector4?B.set(A.x,A.y,A.z,A.w):B.set(A,Y,ve,ue),Me.scissor(_e.copy(B).multiplyScalar(le()).round())},this.getScissorTest=function(){return $},this.setScissorTest=function(A){Me.setScissorTest($=A)},this.setOpaqueSort=function(A){V=A},this.setTransparentSort=function(A){J=A},this.getClearColor=function(A){return A.copy(Qe.getClearColor())},this.setClearColor=function(){Qe.setClearColor(...arguments)},this.getClearAlpha=function(){return Qe.getClearAlpha()},this.setClearAlpha=function(){Qe.setClearAlpha(...arguments)},this.clear=function(A=!0,Y=!0,ve=!0){let ue=0;if(A){let de=!1;if(ne!==null){const Ve=ne.texture.format;de=m.has(Ve)}if(de){const Ve=ne.texture.type,je=v.has(Ve),We=Qe.getClearColor(),Ke=Qe.getClearAlpha(),lt=We.r,dt=We.g,wt=We.b;je?(M[0]=lt,M[1]=dt,M[2]=wt,M[3]=Ke,L.clearBufferuiv(L.COLOR,0,M)):(E[0]=lt,E[1]=dt,E[2]=wt,E[3]=Ke,L.clearBufferiv(L.COLOR,0,E))}else ue|=L.COLOR_BUFFER_BIT}Y&&(ue|=L.DEPTH_BUFFER_BIT,this.state.buffers.depth.setMask(!0)),ve&&(ue|=L.STENCIL_BUFFER_BIT,this.state.buffers.stencil.setMask(4294967295)),ue!==0&&L.clear(ue)},this.clearColor=function(){this.clear(!0,!1,!1)},this.clearDepth=function(){this.clear(!1,!0,!1)},this.clearStencil=function(){this.clear(!1,!1,!0)},this.setNodesHandler=function(A){A.setRenderer(this),z=A},this.dispose=function(){t.removeEventListener("webglcontextlost",vt,!1),t.removeEventListener("webglcontextrestored",st,!1),t.removeEventListener("webglcontextcreationerror",Ye,!1),U!==null&&U.dispose(),Qe.dispose(),Fe.dispose(),be.dispose(),$e.dispose(),ke.dispose(),P.dispose(),Ae.dispose(),te.dispose(),Xe.dispose(),qe.dispose(),Ee.dispose(),Ie.dispose(),Ie.removeEventListener("sessionstart",th),Ie.removeEventListener("sessionend",nh),Kr.stop()};function vt(A){A.preventDefault(),Gl("WebGLRenderer: Context Lost."),I=!0}function st(){Gl("WebGLRenderer: Context Restored."),I=!1;const A=Ue.autoReset,Y=He.enabled,ve=He.autoUpdate,ue=He.needsUpdate,de=He.type;ht(),Ue.autoReset=A,He.enabled=Y,He.autoUpdate=ve,He.needsUpdate=ue,He.type=de}function Ye(A){Ct("WebGLRenderer: A WebGL context could not be created. Reason: ",A.statusMessage)}function _t(A){const Y=A.target;Y.removeEventListener("dispose",_t),rn(Y)}function rn(A){Ti(A),ke.remove(A)}function Ti(A){const Y=ke.get(A).programs;Y!==void 0&&(Y.forEach(function(ve){Ee.releaseProgram(ve)}),(A.isShaderMaterial||A.isNodeMaterial)&&Ee.releaseShaderCache(A))}this.renderBufferDirect=function(A,Y,ve,ue,de,Ve){Y===null&&(Y=ye);const je=de.isMesh&&de.matrixWorld.determinantAffine()<0,We=gv(A,Y,ve,ue,de);Me.setMaterial(ue,je);let Ke=ve.index,lt=1;if(ue.wireframe===!0){if(Ke=te.getWireframeAttribute(ve),Ke===void 0)return;lt=2}const dt=ve.drawRange,wt=ve.attributes.position;let rt=dt.start*lt,St=(dt.start+dt.count)*lt;Ve!==null&&(rt=Math.max(rt,Ve.start*lt),St=Math.min(St,(Ve.start+Ve.count)*lt)),Ke!==null?(rt=Math.max(rt,0),St=Math.min(St,Ke.count)):wt!=null&&(rt=Math.max(rt,0),St=Math.min(St,wt.count));const $t=St-rt;if($t<0||$t===1/0)return;Xe.setup(de,ue,We,ve,Ke);let Gt,zt=we;if(Ke!==null&&(Gt=y.get(Ke),zt=Le,zt.setIndex(Gt)),de.isMesh)ue.wireframe===!0?(Me.setLineWidth(ue.wireframeLinewidth*le()),zt.setMode(L.LINES)):zt.setMode(L.TRIANGLES);else if(de.isLine){let bn=ue.linewidth;bn===void 0&&(bn=1),Me.setLineWidth(bn*le()),de.isLineSegments?zt.setMode(L.LINES):de.isLineLoop?zt.setMode(L.LINE_LOOP):zt.setMode(L.LINE_STRIP)}else de.isPoints?zt.setMode(L.POINTS):de.isSprite&&zt.setMode(L.TRIANGLES);if(de.isBatchedMesh)if(Ne.get("WEBGL_multi_draw"))zt.renderMultiDraw(de._multiDrawStarts,de._multiDrawCounts,de._multiDrawCount);else{const bn=de._multiDrawStarts,et=de._multiDrawCounts,Nn=de._multiDrawCount,Dt=Ke?y.get(Ke).bytesPerElement:1,$r=ke.get(ue).currentProgram.getUniforms();for(let wn=0;wn<Nn;wn++)$r.setValue(L,"_gl_DrawID",wn),zt.render(bn[wn]/Dt,et[wn])}else if(de.isInstancedMesh)zt.renderInstances(rt,$t,de.count);else if(ve.isInstancedBufferGeometry){const bn=ve._maxInstanceCount!==void 0?ve._maxInstanceCount:1/0,et=Math.min(ve.instanceCount,bn);zt.renderInstances(rt,$t,et)}else zt.render(rt,$t)};function eh(A,Y,ve,ue){z!==null&&A.isNodeMaterial&&z.setObject(ue,A),Q===!0&&Te.setState(A,ve,!1),A.transparent===!0&&A.side===jn&&A.forceSinglePass===!1?(A.side=Bn,A.needsUpdate=!0,Aa(A,Y,ue),A.side=Ms,A.needsUpdate=!0,Aa(A,Y,ue),A.side=jn):Aa(A,Y,ue)}this.compile=function(A,Y,ve=null){ve===null&&(ve=A),z!==null&&z.renderStart(A,Y,ve),w=be.get(ve),w.init(Y),b.push(w),ve.traverseVisible(function(de){de.isLight&&de.layers.test(Y.layers)&&(w.pushLight(de),de.castShadow&&w.pushShadow(de))}),A!==ve&&A.traverseVisible(function(de){de.isLight&&de.layers.test(Y.layers)&&(w.pushLight(de),de.castShadow&&w.pushShadow(de))}),w.setupLights(),z!==null&&z.updateLights(w.state.lightsArray),Z=this.localClippingEnabled,Q=Te.init(this.clippingPlanes,Z),Q===!0&&Te.setGlobalState(this.clippingPlanes,Y),z!==null&&He.render(w.state.shadowsArray,ve,Y);const ue=new Set;return A.traverse(function(de){if(!(de.isMesh||de.isPoints||de.isLine||de.isSprite))return;const Ve=de.material;if(Ve)if(Array.isArray(Ve))for(let je=0;je<Ve.length;je++){const We=Ve[je];eh(We,ve,Y,de),ue.add(We)}else eh(Ve,ve,Y,de),ue.add(Ve)}),w=b.pop(),z!==null&&z.renderEnd(),ue},this.compileAsync=function(A,Y,ve=null){const ue=this.compile(A,Y,ve);return new Promise(de=>{function Ve(){if(ue.forEach(function(je){const Ke=ke.get(je).currentProgram;(Ke===void 0||Ke.isReady())&&ue.delete(je)}),ue.size===0){de(A);return}setTimeout(Ve,10)}Ne.get("KHR_parallel_shader_compile")!==null?Ve():setTimeout(Ve,10)})};let rc=null;function mv(A){rc&&rc(A)}function th(){Kr.stop()}function nh(){Kr.start()}const Kr=new nv;Kr.setAnimationLoop(mv),typeof self<"u"&&Kr.setContext(self),this.setAnimationLoop=function(A){rc=A,Ie.setAnimationLoop(A),A===null?Kr.stop():Kr.start()},Ie.addEventListener("sessionstart",th),Ie.addEventListener("sessionend",nh),this.render=function(A,Y){if(Y!==void 0&&Y.isCamera!==!0){Ct("WebGLRenderer.render: camera is not an instance of THREE.Camera.");return}if(I===!0)return;z!==null&&z.renderStart(A,Y);const ve=Ie.enabled===!0&&Ie.isPresenting===!0,ue=U!==null&&(ne===null||ve)&&U.begin(C,ne);if(A.matrixWorldAutoUpdate===!0&&A.updateMatrixWorld(),Y.parent===null&&Y.matrixWorldAutoUpdate===!0&&Y.updateMatrixWorld(),Ie.enabled===!0&&Ie.isPresenting===!0&&(U===null||U.isCompositing()===!1)&&(Ie.cameraAutoUpdate===!0&&Ie.updateCamera(Y),Y=Ie.getCamera()),A.isScene===!0&&A.onBeforeRender(C,A,Y,ne),w=be.get(A,b.length),w.init(Y),w.state.textureUnits=$e.getTextureUnits(),b.push(w),ee.multiplyMatrices(Y.projectionMatrix,Y.matrixWorldInverse),Y.isArrayCamera?N.setFromArrayCamera(Y):T.setFromProjectionMatrix(ee,Di,Y.reversedDepth),Z=this.localClippingEnabled,Q=Te.init(this.clippingPlanes,Z),R=Fe.get(A,_.length),R.init(),_.push(R),this.info.render.frame++,Ie.enabled===!0&&Ie.isPresenting===!0){const je=C.xr.getDepthSensingMesh();je!==null&&sc(je,Y,-1/0,C.sortObjects)}sc(A,Y,0,C.sortObjects),R.finish(),z!==null&&z.updateLights(w.state.lightsArray),C.sortObjects===!0&&R.sort(V,J),he=Ie.enabled===!1||Ie.isPresenting===!1||Ie.hasDepthSensing()===!1,he&&Qe.addToRenderList(R,A),this.info.autoReset===!0&&this.info.reset(),Q===!0&&Te.beginShadows();const de=w.state.shadowsArray;if(He.render(de,A,Y),Q===!0&&Te.endShadows(),(ue&&U.hasRenderPass())===!1){const je=R.opaque,We=R.transmissive;if(w.setupLights(),Y.isArrayCamera){const Ke=Y.cameras;if(We.length>0)for(let lt=0,dt=Ke.length;lt<dt;lt++){const wt=Ke[lt];rh(je,We,A,wt)}he&&Qe.render(A);for(let lt=0,dt=Ke.length;lt<dt;lt++){const wt=Ke[lt];ih(R,A,wt,wt.viewport)}}else We.length>0&&rh(je,We,A,Y),he&&Qe.render(A),ih(R,A,Y)}ne!==null&&H===0&&($e.updateMultisampleRenderTarget(ne),$e.updateRenderTargetMipmap(ne)),ue&&U.end(C),A.isScene===!0&&A.onAfterRender(C,A,Y),Xe.resetDefaultState(),j=-1,fe=null,b.pop(),b.length>0?(w=b[b.length-1],$e.setTextureUnits(w.state.textureUnits),Q===!0&&Te.setGlobalState(C.clippingPlanes,w.state.camera)):w=null,_.pop(),_.length>0?R=_[_.length-1]:R=null,z!==null&&z.renderEnd()};function sc(A,Y,ve,ue){if(A.visible===!1)return;if(A.layers.test(Y.layers)){if(A.isGroup)ve=A.renderOrder;else if(A.isLOD)A.autoUpdate===!0&&A.update(Y);else if(A.isLight)w.pushLight(A),A.castShadow&&w.pushShadow(A);else if(A.isSprite){const je=Y.isArrayCamera?N:T;if(!A.frustumCulled||A.intersectsFrustum(je)){ue&&ae.setFromMatrixPosition(A.matrixWorld).applyMatrix4(ee);const We=Ae.update(A),Ke=A.material;Ke.visible&&R.push(A,We,Ke,ve,ae.z,null,Y)}}else if(A.isMesh||A.isLine||A.isPoints){const je=Y.isArrayCamera?N:T;if(!A.frustumCulled||A.intersectsFrustum(je)){const We=Ae.update(A),Ke=A.material;if(ue&&(A.boundingSphere!==void 0?(A.boundingSphere===null&&A.computeBoundingSphere(),ae.copy(A.boundingSphere.center)):(We.boundingSphere===null&&We.computeBoundingSphere(),ae.copy(We.boundingSphere.center)),ae.applyMatrix4(A.matrixWorld).applyMatrix4(ee)),Array.isArray(Ke)){const lt=We.groups;for(let dt=0,wt=lt.length;dt<wt;dt++){const rt=lt[dt],St=Ke[rt.materialIndex];St&&St.visible&&R.push(A,We,St,ve,ae.z,rt,Y)}}else Ke.visible&&R.push(A,We,Ke,ve,ae.z,null,Y)}}}const Ve=A.children;for(let je=0,We=Ve.length;je<We;je++)sc(Ve[je],Y,ve,ue)}function ih(A,Y,ve,ue){const{opaque:de,transmissive:Ve,transparent:je}=A;w.setupLightsView(ve),Q===!0&&Te.setGlobalState(C.clippingPlanes,ve),ue&&Me.viewport(ie.copy(ue)),de.length>0&&To(de,Y,ve),Ve.length>0&&To(Ve,Y,ve),je.length>0&&To(je,Y,ve),Me.buffers.depth.setTest(!0),Me.buffers.depth.setMask(!0),Me.buffers.color.setMask(!0),Me.setPolygonOffset(!1)}function rh(A,Y,ve,ue){if((ve.isScene===!0?ve.overrideMaterial:null)!==null)return;if(w.state.transmissionRenderTarget[ue.id]===void 0){const rt=Ne.has("EXT_color_buffer_half_float")||Ne.has("EXT_color_buffer_float");w.state.transmissionRenderTarget[ue.id]=new Zi(1,1,{generateMipmaps:!0,type:rt?er:ei,minFilter:ca,samples:Math.max(4,Ce.samples),stencilBuffer:s,resolveDepthBuffer:!1,resolveStencilBuffer:!1,storeMultisampledDepthBuffer:!1,storeMultisampledStencilBuffer:!1,colorSpace:Tt.workingColorSpace})}const Ve=w.state.transmissionRenderTarget[ue.id],je=ue.viewport||ie;Ve.setSize(je.z*C.transmissionResolutionScale,je.w*C.transmissionResolutionScale);const We=C.getRenderTarget(),Ke=C.getActiveCubeFace(),lt=C.getActiveMipmapLevel();C.setRenderTarget(Ve),C.getClearColor(O),re=C.getClearAlpha(),re<1&&C.setClearColor(16777215,.5),C.clear(),he&&Qe.render(ve);const dt=C.toneMapping;C.toneMapping=mr;const wt=ue.viewport;if(ue.viewport!==void 0&&(ue.viewport=void 0),w.setupLightsView(ue),Q===!0&&Te.setGlobalState(C.clippingPlanes,ue),To(A,ve,ue),$e.updateMultisampleRenderTarget(Ve),$e.updateRenderTargetMipmap(Ve),Ne.has("WEBGL_multisampled_render_to_texture")===!1){let rt=!1;for(let St=0,$t=Y.length;St<$t;St++){const Gt=Y[St],{object:zt,geometry:bn,material:et,group:Nn}=Gt;if(et.side===jn&&zt.layers.test(ue.layers)){const Dt=et.side;et.side=Bn,et.needsUpdate=!0,sh(zt,ve,ue,bn,et,Nn),et.side=Dt,et.needsUpdate=!0,rt=!0}}rt===!0&&($e.updateMultisampleRenderTarget(Ve),$e.updateRenderTargetMipmap(Ve))}C.setRenderTarget(We,Ke,lt),C.setClearColor(O,re),wt!==void 0&&(ue.viewport=wt),C.toneMapping=dt}function To(A,Y,ve){const ue=Y.isScene===!0?Y.overrideMaterial:null;for(let de=0,Ve=A.length;de<Ve;de++){const je=A[de],{object:We,geometry:Ke,group:lt}=je;let dt=je.material;dt.allowOverride===!0&&ue!==null&&(dt=ue),We.layers.test(ve.layers)&&sh(We,Y,ve,Ke,dt,lt)}}function sh(A,Y,ve,ue,de,Ve){z!==null&&de.isNodeMaterial&&z.setObject(A,de),A.onBeforeRender(C,Y,ve,ue,de,Ve),A.modelViewMatrix.multiplyMatrices(ve.matrixWorldInverse,A.matrixWorld),A.normalMatrix.getNormalMatrix(A.modelViewMatrix),de.onBeforeRender(C,Y,ve,ue,A,Ve),de.transparent===!0&&de.side===jn&&de.forceSinglePass===!1?(de.side=Bn,de.needsUpdate=!0,C.renderBufferDirect(ve,Y,ue,de,A,Ve),de.side=Ms,de.needsUpdate=!0,C.renderBufferDirect(ve,Y,ue,de,A,Ve),de.side=jn):C.renderBufferDirect(ve,Y,ue,de,A,Ve),A.onAfterRender(C,Y,ve,ue,de,Ve)}function ah(A){let Y=0;for(const ve of A)ve.texture!==null&&Y++;return Y}function Aa(A,Y,ve){Y.isScene!==!0&&(Y=ye);const ue=ke.get(A),de=w.state.lights,Ve=w.state.shadowsArray,je=de.state.version,We=Ee.getParameters(A,de.state,Ve,Y,ve,w.state.lightProbeGridArray),Ke=Ee.getProgramCacheKey(We);let lt=ue.programs;ue.environment=A.isMeshStandardMaterial||A.isMeshLambertMaterial||A.isMeshPhongMaterial?Y.environment:null,ue.fog=Y.fog;const dt=A.isMeshStandardMaterial||A.isMeshLambertMaterial&&!A.envMap||A.isMeshPhongMaterial&&!A.envMap;ue.envMap=P.get(A.envMap||ue.environment,dt),ue.envMapRotation=ue.environment!==null&&A.envMap===null?Y.environmentRotation:A.envMapRotation,lt===void 0&&(A.addEventListener("dispose",_t),lt=new Map,ue.programs=lt,ue.programVariants=new Map);let wt=lt.get(Ke);if(wt!==void 0){if(ue.currentProgram===wt&&ue.lightsStateVersion===je)return lh(A,We),wt}else We.uniforms=Ee.getUniforms(A),z!==null&&A.isNodeMaterial&&z.build(A,ve,We),A.onBeforeCompile(We,C),wt=Ee.acquireProgram(We,Ke),lt.set(Ke,wt),ue.uniforms=We.uniforms;const rt=ue.uniforms;return(!A.isShaderMaterial&&!A.isRawShaderMaterial||A.clipping===!0)&&(rt.clippingPlanes=Te.uniform),lh(A,We),ue.needsLights=xv(A),ue.lightsStateVersion=je,ue.needsLights&&(rt.ambientLightColor.value=de.state.ambient,rt.sunLights.value=de.state.sun,rt.sunLightShadows.value=de.state.sunShadow,rt.directionalLights.value=de.state.directional,rt.directionalLightShadows.value=de.state.directionalShadow,rt.spotLights.value=de.state.spot,rt.spotLightShadows.value=de.state.spotShadow,rt.rectAreaLights.value=de.state.rectArea,rt.ltc_1.value=de.state.rectAreaLTC1,rt.ltc_2.value=de.state.rectAreaLTC2,rt.pointLights.value=de.state.point,rt.pointLightShadows.value=de.state.pointShadow,rt.hemisphereLights.value=de.state.hemi,rt.sunShadowMatrix.value=de.state.sunShadowMatrix,rt.sunShadowCascade.value=de.state.sunShadowCascade,rt.directionalShadowMatrix.value=de.state.directionalShadowMatrix,rt.spotLightMatrix.value=de.state.spotLightMatrix,rt.spotLightMap.value=de.state.spotLightMap,rt.pointShadowMatrix.value=de.state.pointShadowMatrix),ue.numLightProbeGrids=ah(w.state.lightProbeGridArray),ue.currentProgram=wt,ue.uniformsList=null,wt}function vv(A,Y,ve,ue,de){const Ve=ke.get(A),je=Ve.currentProgram.id+","+ue+","+de;let We=Ve.programVariants.get(je);return We===void 0?(We=Aa(A,Y,ve),Ve.programVariants.set(je,We)):(Ve.currentProgram=We,Ve.uniformsList=null,Ve.outputColorSpace=ue,Ve.toneMapping=de),We}function oh(A){if(A.uniformsList===null){const Y=A.currentProgram.getUniforms();A.uniformsList=bl.seqWithValue(Y.seq,A.uniforms)}return A.uniformsList}function lh(A,Y){const ve=ke.get(A);ve.outputColorSpace=Y.outputColorSpace,ve.batching=Y.batching,ve.batchingColor=Y.batchingColor,ve.instancing=Y.instancing,ve.instancingColor=Y.instancingColor,ve.instancingMorph=Y.instancingMorph,ve.skinning=Y.skinning,ve.morphTargets=Y.morphTargets,ve.morphNormals=Y.morphNormals,ve.morphColors=Y.morphColors,ve.morphTargetsCount=Y.morphTargetsCount,ve.numClippingPlanes=Y.numClippingPlanes,ve.numIntersection=Y.numClipIntersection,ve.vertexAlphas=Y.vertexAlphas,ve.vertexTangents=Y.vertexTangents,ve.toneMapping=Y.toneMapping}function gv(A,Y,ve,ue,de){Y.isScene!==!0&&(Y=ye),$e.resetTextureUnits();const Ve=Y.fog,je=ue.isMeshStandardMaterial||ue.isMeshLambertMaterial||ue.isMeshPhongMaterial?Y.environment:null,We=ne===null?C.outputColorSpace:ne.isXRRenderTarget===!0?ne.texture.colorSpace:Tt.workingColorSpace,Ke=ue.isMeshStandardMaterial||ue.isMeshLambertMaterial&&!ue.envMap||ue.isMeshPhongMaterial&&!ue.envMap,lt=P.get(ue.envMap||je,Ke),dt=ue.vertexColors===!0&&!!ve.attributes.color&&ve.attributes.color.itemSize===4,wt=!!ve.attributes.tangent&&(!!ue.normalMap||ue.anisotropy>0),rt=!!ve.morphAttributes.position,St=!!ve.morphAttributes.normal,$t=!!ve.morphAttributes.color;let Gt=mr;ue.toneMapped&&(ne===null||ne.isXRRenderTarget===!0)&&(Gt=C.toneMapping);const zt=ve.morphAttributes.position||ve.morphAttributes.normal||ve.morphAttributes.color,bn=zt!==void 0?zt.length:0,et=ke.get(ue),Nn=w.state.lights;if(Q===!0&&(Z===!0||A!==fe)){const Vt=A===fe&&ue.id===j;Te.setState(ue,A,Vt)}let Dt=!1,$r=!1;ue.version===et.__version?et.needsLights&&et.lightsStateVersion!==Nn.state.version||de.isBatchedMesh&&et.batching===!1||!de.isBatchedMesh&&et.batching===!0||de.isBatchedMesh&&et.batchingColor===!0&&de._colorsTexture===null||de.isBatchedMesh&&et.batchingColor===!1&&de._colorsTexture!==null||de.isInstancedMesh&&et.instancing===!1||!de.isInstancedMesh&&et.instancing===!0||de.isSkinnedMesh&&et.skinning===!1||!de.isSkinnedMesh&&et.skinning===!0||de.isInstancedMesh&&et.instancingColor===!0&&de.instanceColor===null||de.isInstancedMesh&&et.instancingColor===!1&&de.instanceColor!==null||de.isInstancedMesh&&et.instancingMorph===!0&&de.morphTexture===null||de.isInstancedMesh&&et.instancingMorph===!1&&de.morphTexture!==null||et.envMap!==lt||ue.fog===!0&&et.fog!==Ve||et.numClippingPlanes!==void 0&&(et.numClippingPlanes!==Te.numPlanes||et.numIntersection!==Te.numIntersection)||et.vertexAlphas!==dt||et.vertexTangents!==wt||et.morphTargets!==rt||et.morphNormals!==St||et.morphColors!==$t||et.morphTargetsCount!==bn||et.numLightProbeGrids!==ah(w.state.lightProbeGridArray)?Dt=!0:(et.outputColorSpace!==We||et.toneMapping!==Gt)&&($r=!0):(Dt=!0,et.__version=ue.version);let wn=et.currentProgram;(Dt===!0||$r===!0)&&(wn=$r===!0?vv(ue,Y,de,We,Gt):Aa(ue,Y,de),z&&ue.isNodeMaterial&&z.onUpdateProgram(ue,wn,et));let Ao=!1,Tr=!1,Qr=!1;const Rt=wn.getUniforms(),mn=et.uniforms;if(Me.useProgram(wn.program)&&(Ao=!0,Tr=!0,Qr=!0),ue.id!==j&&(j=ue.id,Tr=!0),Ao||fe!==A){Me.buffers.depth.getReversed()&&A.reversedDepth!==!0&&(A._reversedDepth=!0,A.updateProjectionMatrix()),Rt.setValue(L,"projectionMatrix",A.projectionMatrix),Rt.setValue(L,"viewMatrix",A.matrixWorldInverse);const cn=Rt.map.cameraPosition;cn!==void 0&&cn.setValue(L,pe.setFromMatrixPosition(A.matrixWorld)),Ce.logarithmicDepthBuffer&&Rt.setValue(L,"logDepthBufFC",2/(Math.log(A.far+1)/Math.LN2)),(ue.isMeshPhongMaterial||ue.isMeshToonMaterial||ue.isMeshLambertMaterial||ue.isMeshBasicMaterial||ue.isMeshStandardMaterial||ue.isShaderMaterial)&&Rt.setValue(L,"isOrthographic",A.isOrthographicCamera===!0),fe!==A&&(fe=A,Tr=!0,Qr=!0)}if(et.needsLights&&(Nn.state.sunShadowMap.length>0&&Rt.setValue(L,"sunShadowMap",Nn.state.sunShadowMap,$e),Nn.state.directionalShadowMap.length>0&&Rt.setValue(L,"directionalShadowMap",Nn.state.directionalShadowMap,$e),Nn.state.spotShadowMap.length>0&&Rt.setValue(L,"spotShadowMap",Nn.state.spotShadowMap,$e),Nn.state.pointShadowMap.length>0&&Rt.setValue(L,"pointShadowMap",Nn.state.pointShadowMap,$e)),de.isSkinnedMesh){Rt.setOptional(L,de,"bindMatrix"),Rt.setOptional(L,de,"bindMatrixInverse");const Vt=de.skeleton;Vt&&(Vt.boneTexture===null&&Vt.computeBoneTexture(),Rt.setValue(L,"boneTexture",Vt.boneTexture,$e))}de.isBatchedMesh&&(Rt.setOptional(L,de,"batchingTexture"),Rt.setValue(L,"batchingTexture",de._matricesTexture,$e),Rt.setOptional(L,de,"batchingIdTexture"),Rt.setValue(L,"batchingIdTexture",de._indirectTexture,$e),Rt.setOptional(L,de,"batchingColorTexture"),de._colorsTexture!==null&&Rt.setValue(L,"batchingColorTexture",de._colorsTexture,$e));const Ai=ve.morphAttributes;if((Ai.position!==void 0||Ai.normal!==void 0||Ai.color!==void 0)&&F.update(de,ve,wn),(Tr||et.receiveShadow!==de.receiveShadow)&&(et.receiveShadow=de.receiveShadow,Rt.setValue(L,"receiveShadow",de.receiveShadow)),(ue.isMeshStandardMaterial||ue.isMeshLambertMaterial||ue.isMeshPhongMaterial)&&ue.envMap===null&&Y.environment!==null&&(mn.envMapIntensity.value=Y.environmentIntensity),mn.dfgLUT!==void 0&&(mn.dfgLUT.value=DE()),Tr){if(Rt.setValue(L,"toneMappingExposure",C.toneMappingExposure),et.needsLights&&_v(mn,Qr),Ve&&ue.fog===!0&&ze.refreshFogUniforms(mn,Ve),ze.refreshMaterialUniforms(mn,ue,W,xe,w.state.transmissionRenderTarget[A.id]),et.needsLights&&et.numLightProbeGrids>0){const Vt=S;let cn=0;for(const zi of w.state.lightProbeGridArray)zi.texture!==null&&(Vt.textures[cn]=zi.texture,Vt.min[cn]=zi.boundingBox.min,Vt.max[cn]=zi.boundingBox.max,Vt.resolution[cn]=zi.resolution,Vt.intensity[cn]=zi.intensity,cn++);for(const zi in Vt)Vt[zi].length=cn;mn.probesSH.value=Vt.textures,mn.probesMin.value=Vt.min,mn.probesMax.value=Vt.max,mn.probesResolution.value=Vt.resolution,mn.probesIntensity.value=Vt.intensity}bl.upload(L,oh(et),mn,$e)}if(ue.isShaderMaterial&&ue.uniformsNeedUpdate===!0&&(bl.upload(L,oh(et),mn,$e),ue.uniformsNeedUpdate=!1),ue.isSpriteMaterial&&Rt.setValue(L,"center",de.center),Rt.setValue(L,"modelViewMatrix",de.modelViewMatrix),Rt.setValue(L,"normalMatrix",de.normalMatrix),Rt.setValue(L,"modelMatrix",de.matrixWorld),ue.uniformsGroups!==void 0){const Vt=ue.uniformsGroups;for(let cn=0,zi=Vt.length;cn<zi;cn++){const uh=Vt[cn];qe.update(uh,wn),qe.bind(uh,wn)}}return wn}function _v(A,Y){A.ambientLightColor.needsUpdate=Y,A.sunLights.needsUpdate=Y,A.sunLightShadows.needsUpdate=Y,A.directionalLights.needsUpdate=Y,A.directionalLightShadows.needsUpdate=Y,A.pointLights.needsUpdate=Y,A.pointLightShadows.needsUpdate=Y,A.spotLights.needsUpdate=Y,A.spotLightShadows.needsUpdate=Y,A.rectAreaLights.needsUpdate=Y,A.hemisphereLights.needsUpdate=Y}function xv(A){return A.isMeshLambertMaterial||A.isMeshToonMaterial||A.isMeshPhongMaterial||A.isMeshStandardMaterial||A.isShadowMaterial||A.isShaderMaterial&&A.lights===!0}this.getActiveCubeFace=function(){return se},this.getActiveMipmapLevel=function(){return H},this.getRenderTarget=function(){return ne},this.setRenderTargetTextures=function(A,Y,ve){const ue=ke.get(A);ue.__autoAllocateDepthBuffer=A.resolveDepthBuffer===!1,ue.__autoAllocateDepthBuffer===!1&&(ue.__useRenderToTexture=!1),ke.get(A.texture).__webglTexture=Y,ke.get(A.depthTexture).__webglTexture=ue.__autoAllocateDepthBuffer?void 0:ve,ue.__hasExternalTextures=!0},this.setRenderTargetFramebuffer=function(A,Y){const ve=ke.get(A);ve.__webglFramebuffer=Y,ve.__useDefaultFramebuffer=Y===void 0},this.setRenderTarget=function(A,Y=0,ve=0){ne=A,se=Y,H=ve;let ue=null,de=!1,Ve=!1;if(A){const We=ke.get(A);if(We.__useDefaultFramebuffer!==void 0){Me.bindFramebuffer(L.FRAMEBUFFER,We.__webglFramebuffer),ie.copy(A.viewport),_e.copy(A.scissor),Se=A.scissorTest,Me.viewport(ie),Me.scissor(_e),Me.setScissorTest(Se),j=-1;return}else if(We.__webglFramebuffer===void 0)$e.setupRenderTarget(A);else if(We.__hasExternalTextures)$e.rebindTextures(A,ke.get(A.texture).__webglTexture,ke.get(A.depthTexture).__webglTexture);else if(A.depthBuffer){const dt=A.depthTexture;if(We.__boundDepthTexture!==dt){if(dt!==null&&ke.has(dt)&&(A.width!==dt.image.width||A.height!==dt.image.height))throw new Error("THREE.WebGLRenderer: Attached DepthTexture is initialized to the incorrect size.");$e.setupDepthRenderbuffer(A)}}const Ke=A.texture;(Ke.isData3DTexture||Ke.isDataArrayTexture||Ke.isCompressedArrayTexture)&&(Ve=!0);const lt=ke.get(A).__webglFramebuffer;A.isWebGLCubeRenderTarget?(Array.isArray(lt[Y])?ue=lt[Y][ve]:ue=lt[Y],de=!0):A.samples>0&&$e.useMultisampledRTT(A)===!1?ue=ke.get(A).__webglMultisampledFramebuffer:Array.isArray(lt)?ue=lt[ve]:ue=lt,ie.copy(A.viewport),_e.copy(A.scissor),Se=A.scissorTest}else ie.copy(q).multiplyScalar(W).round(),_e.copy(B).multiplyScalar(W).round(),Se=$;if(ve!==0&&(ue=D),Me.bindFramebuffer(L.FRAMEBUFFER,ue)&&Me.drawBuffers(A,ue),Me.viewport(ie),Me.scissor(_e),Me.setScissorTest(Se),de){const We=ke.get(A.texture);L.framebufferTexture2D(L.FRAMEBUFFER,L.COLOR_ATTACHMENT0,L.TEXTURE_CUBE_MAP_POSITIVE_X+Y,We.__webglTexture,ve)}else if(Ve){const We=Y;for(let Ke=0;Ke<A.textures.length;Ke++){const lt=ke.get(A.textures[Ke]);L.framebufferTextureLayer(L.FRAMEBUFFER,L.COLOR_ATTACHMENT0+Ke,lt.__webglTexture,ve,We)}}else if(A!==null&&ve!==0){const We=ke.get(A.texture);L.framebufferTexture2D(L.FRAMEBUFFER,L.COLOR_ATTACHMENT0,L.TEXTURE_2D,We.__webglTexture,ve)}j=-1};function ch(A){const Y=ke.get(A);return(Y.__readFormat!==A.format||Y.__readType!==A.type)&&(Y.__readFormat=A.format,Y.__readType=A.type,Y.__formatReadable=Ce.textureFormatReadable(A.format),Y.__typeReadable=Ce.textureTypeReadable(A.type)),Y}this.readRenderTargetPixels=function(A,Y,ve,ue,de,Ve,je,We=0){if(!(A&&A.isWebGLRenderTarget)){Ct("WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");return}let Ke=ke.get(A).__webglFramebuffer;if(A.isWebGLCubeRenderTarget&&je!==void 0&&(Ke=Ke[je]),Array.isArray(Ke)&&(Ke=Ke[0]),Ke){const lt=Me.getBoundFramebuffer(L.READ_FRAMEBUFFER);Me.bindFramebuffer(L.READ_FRAMEBUFFER,Ke);try{const dt=A.textures[We],wt=dt.format,rt=dt.type;A.textures.length>1&&L.readBuffer(L.COLOR_ATTACHMENT0+We);const St=ch(dt);if(St.__formatReadable===!1){Ct("WebGLRenderer.readRenderTargetPixels: renderTarget is not in RGBA or implementation defined format.");return}if(St.__typeReadable===!1){Ct("WebGLRenderer.readRenderTargetPixels: renderTarget is not in UnsignedByteType or implementation defined type.");return}Y>=0&&Y<=A.width-ue&&ve>=0&&ve<=A.height-de&&L.readPixels(Y,ve,ue,de,Be.convert(wt),Be.convert(rt),Ve)}finally{Me.bindFramebuffer(L.READ_FRAMEBUFFER,lt)}}},this.readRenderTargetPixelsAsync=async function(A,Y,ve,ue,de,Ve,je,We=0){if(!(A&&A.isWebGLRenderTarget))throw new Error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let Ke=ke.get(A).__webglFramebuffer;if(A.isWebGLCubeRenderTarget&&je!==void 0&&(Ke=Ke[je]),Array.isArray(Ke)&&(Ke=Ke[0]),Ke)if(Y>=0&&Y<=A.width-ue&&ve>=0&&ve<=A.height-de){const lt=Me.getBoundFramebuffer(L.READ_FRAMEBUFFER);Me.bindFramebuffer(L.READ_FRAMEBUFFER,Ke);const dt=A.textures[We],wt=dt.format,rt=dt.type;A.textures.length>1&&L.readBuffer(L.COLOR_ATTACHMENT0+We);const St=ch(dt);if(St.__formatReadable===!1)throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in RGBA or implementation defined format.");if(St.__typeReadable===!1)throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in UnsignedByteType or implementation defined type.");const $t=L.createBuffer();L.bindBuffer(L.PIXEL_PACK_BUFFER,$t),L.bufferData(L.PIXEL_PACK_BUFFER,Ve.byteLength,L.STREAM_READ),L.readPixels(Y,ve,ue,de,Be.convert(wt),Be.convert(rt),0),L.bindBuffer(L.PIXEL_PACK_BUFFER,null),Me.bindFramebuffer(L.READ_FRAMEBUFFER,lt);const Gt=L.fenceSync(L.SYNC_GPU_COMMANDS_COMPLETE,0);return L.flush(),await gM(L,Gt,4),L.bindBuffer(L.PIXEL_PACK_BUFFER,$t),L.getBufferSubData(L.PIXEL_PACK_BUFFER,0,Ve),L.bindBuffer(L.PIXEL_PACK_BUFFER,null),L.deleteBuffer($t),L.deleteSync(Gt),Ve}else throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: requested read bounds are out of range.")},this.copyFramebufferToTexture=function(A,Y=null,ve=0){const ue=Math.pow(2,-ve),de=Math.floor(A.image.width*ue),Ve=Math.floor(A.image.height*ue),je=Y!==null?Y.x:0,We=Y!==null?Y.y:0;$e.setTexture2D(A,0),Me.activeTexture(L.TEXTURE0),L.copyTexSubImage2D(L.TEXTURE_2D,ve,0,0,je,We,de,Ve),Me.unbindTexture()},this.copyTextureToTexture=function(A,Y,ve=null,ue=null,de=0,Ve=0){let je,We,Ke,lt,dt,wt,rt,St,$t;const Gt=A.isCompressedTexture?A.mipmaps[Ve]:A.image;if(ve!==null)je=ve.max.x-ve.min.x,We=ve.max.y-ve.min.y,Ke=ve.isBox3?ve.max.z-ve.min.z:1,lt=ve.min.x,dt=ve.min.y,wt=ve.isBox3?ve.min.z:0;else{const Rt=Math.pow(2,-de);je=Math.floor(A.width*Rt),We=Math.floor(A.height*Rt),A.isDataArrayTexture?Ke=Gt.depth:A.isData3DTexture?Ke=Math.floor(Gt.depth*Rt):Ke=1,lt=0,dt=0,wt=0}ue!==null?(rt=ue.x,St=ue.y,$t=ue.z):(rt=0,St=0,$t=0);const zt=Be.convert(Y.format),bn=Be.convert(Y.type);let et;Y.isData3DTexture?($e.setTexture3D(Y,0),et=L.TEXTURE_3D):Y.isDataArrayTexture||Y.isCompressedArrayTexture?($e.setTexture2DArray(Y,0),et=L.TEXTURE_2D_ARRAY):($e.setTexture2D(Y,0),et=L.TEXTURE_2D),Me.activeTexture(L.TEXTURE0),Me.pixelStorei(L.UNPACK_FLIP_Y_WEBGL,Y.flipY),Me.pixelStorei(L.UNPACK_PREMULTIPLY_ALPHA_WEBGL,Y.premultiplyAlpha),Me.pixelStorei(L.UNPACK_ALIGNMENT,Y.unpackAlignment);const Nn=Me.getParameter(L.UNPACK_ROW_LENGTH),Dt=Me.getParameter(L.UNPACK_IMAGE_HEIGHT),$r=Me.getParameter(L.UNPACK_SKIP_PIXELS),wn=Me.getParameter(L.UNPACK_SKIP_ROWS),Ao=Me.getParameter(L.UNPACK_SKIP_IMAGES);Me.pixelStorei(L.UNPACK_ROW_LENGTH,Gt.width),Me.pixelStorei(L.UNPACK_IMAGE_HEIGHT,Gt.height),Me.pixelStorei(L.UNPACK_SKIP_PIXELS,lt),Me.pixelStorei(L.UNPACK_SKIP_ROWS,dt),Me.pixelStorei(L.UNPACK_SKIP_IMAGES,wt);const Tr=A.isDataArrayTexture||A.isData3DTexture,Qr=Y.isDataArrayTexture||Y.isData3DTexture;if(A.isDepthTexture){const Rt=ke.get(A),mn=ke.get(Y),Ai=ke.get(Rt.__renderTarget),Vt=ke.get(mn.__renderTarget);Me.bindFramebuffer(L.READ_FRAMEBUFFER,Ai.__webglFramebuffer),Me.bindFramebuffer(L.DRAW_FRAMEBUFFER,Vt.__webglFramebuffer);for(let cn=0;cn<Ke;cn++)Tr&&(L.framebufferTextureLayer(L.READ_FRAMEBUFFER,L.COLOR_ATTACHMENT0,ke.get(A).__webglTexture,de,wt+cn),L.framebufferTextureLayer(L.DRAW_FRAMEBUFFER,L.COLOR_ATTACHMENT0,ke.get(Y).__webglTexture,Ve,$t+cn)),L.blitFramebuffer(lt,dt,lt+je,dt+We,rt,St,rt+je,St+We,L.DEPTH_BUFFER_BIT,L.NEAREST);Me.bindFramebuffer(L.READ_FRAMEBUFFER,null),Me.bindFramebuffer(L.DRAW_FRAMEBUFFER,null)}else if(de!==0||A.isRenderTargetTexture||ke.has(A)){const Rt=ke.get(A),mn=ke.get(Y);Me.bindFramebuffer(L.READ_FRAMEBUFFER,G),Me.bindFramebuffer(L.DRAW_FRAMEBUFFER,k);for(let Ai=0;Ai<Ke;Ai++)Tr?L.framebufferTextureLayer(L.READ_FRAMEBUFFER,L.COLOR_ATTACHMENT0,Rt.__webglTexture,de,wt+Ai):L.framebufferTexture2D(L.READ_FRAMEBUFFER,L.COLOR_ATTACHMENT0,L.TEXTURE_2D,Rt.__webglTexture,de),Qr?L.framebufferTextureLayer(L.DRAW_FRAMEBUFFER,L.COLOR_ATTACHMENT0,mn.__webglTexture,Ve,$t+Ai):L.framebufferTexture2D(L.DRAW_FRAMEBUFFER,L.COLOR_ATTACHMENT0,L.TEXTURE_2D,mn.__webglTexture,Ve),de!==0?L.blitFramebuffer(lt,dt,lt+je,dt+We,rt,St,rt+je,St+We,L.COLOR_BUFFER_BIT,L.NEAREST):Qr?L.copyTexSubImage3D(et,Ve,rt,St,$t+Ai,lt,dt,je,We):L.copyTexSubImage2D(et,Ve,rt,St,lt,dt,je,We);Me.bindFramebuffer(L.READ_FRAMEBUFFER,null),Me.bindFramebuffer(L.DRAW_FRAMEBUFFER,null)}else Qr?A.isDataTexture||A.isData3DTexture?L.texSubImage3D(et,Ve,rt,St,$t,je,We,Ke,zt,bn,Gt.data):Y.isCompressedArrayTexture?L.compressedTexSubImage3D(et,Ve,rt,St,$t,Gt.width,Gt.height,Ke,zt,Gt.data):L.texSubImage3D(et,Ve,rt,St,$t,je,We,Ke,zt,bn,Gt):A.isDataTexture?L.texSubImage2D(L.TEXTURE_2D,Ve,rt,St,je,We,zt,bn,Gt.data):A.isCompressedTexture?L.compressedTexSubImage2D(L.TEXTURE_2D,Ve,rt,St,Gt.width,Gt.height,zt,Gt.data):L.texSubImage2D(L.TEXTURE_2D,Ve,rt,St,je,We,zt,bn,Gt);Me.pixelStorei(L.UNPACK_ROW_LENGTH,Nn),Me.pixelStorei(L.UNPACK_IMAGE_HEIGHT,Dt),Me.pixelStorei(L.UNPACK_SKIP_PIXELS,$r),Me.pixelStorei(L.UNPACK_SKIP_ROWS,wn),Me.pixelStorei(L.UNPACK_SKIP_IMAGES,Ao),Ve===0&&Y.generateMipmaps===!0&&Y.mipmapsAutoUpdate===!0&&L.generateMipmap(et),Me.unbindTexture()},this.initRenderTarget=function(A){ke.get(A).__webglFramebuffer===void 0&&$e.setupRenderTarget(A)},this.initTexture=function(A){A.isCubeTexture?$e.setTextureCube(A,0):A.isData3DTexture?$e.setTexture3D(A,0):A.isDataArrayTexture||A.isCompressedArrayTexture?$e.setTexture2DArray(A,0):$e.setTexture2D(A,0),Me.unbindTexture()},this.resetState=function(){se=0,H=0,ne=null,Me.reset(),Xe.reset()},typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}get coordinateSystem(){return Di}get outputColorSpace(){return this._outputColorSpace}set outputColorSpace(e){this._outputColorSpace=e;const t=this.getContext();t.drawingBufferColorSpace=Tt._getDrawingBufferColorSpace(e),t.unpackColorSpace=Tt._getUnpackColorSpace()}}const Ga=new K;function fi(n,e,t,i,r,s){const a=2*Math.PI*r/4,o=Math.max(s-2*r,0),l=Math.PI/4;Ga.copy(e),Ga[i]=0,Ga.normalize();const c=.5*a/(a+o),u=1-Ga.angleTo(n)/l;return Math.sign(Ga[t])===1?u*c:o/(a+o)+c+c*(1-u)}class un extends On{constructor(e=1,t=1,i=1,r=2,s=.1){const a=r*2+1;if(s=Math.min(e/2,t/2,i/2,s),super(1,1,1,a,a,a),this.type="RoundedBoxGeometry",this.parameters={width:e,height:t,depth:i,segments:r,radius:s},a===1)return;const o=this.toNonIndexed();this.index=null,this.attributes.position=o.attributes.position,this.attributes.normal=o.attributes.normal,this.attributes.uv=o.attributes.uv;const l=new K,c=new K,u=new K(e,t,i).divideScalar(2).subScalar(s),f=this.attributes.position.array,h=this.attributes.normal.array,d=this.attributes.uv.array,g=f.length/6,x=new K,m=.5/a;for(let v=0,M=0;v<f.length;v+=3,M+=2)switch(l.fromArray(f,v),c.copy(l),c.x-=Math.sign(c.x)*m,c.y-=Math.sign(c.y)*m,c.z-=Math.sign(c.z)*m,c.normalize(),f[v+0]=u.x*Math.sign(l.x)+c.x*s,f[v+1]=u.y*Math.sign(l.y)+c.y*s,f[v+2]=u.z*Math.sign(l.z)+c.z*s,h[v+0]=c.x,h[v+1]=c.y,h[v+2]=c.z,Math.floor(v/g)){case 0:x.set(1,0,0),d[M+0]=fi(x,c,"z","y",s,i),d[M+1]=1-fi(x,c,"y","z",s,t);break;case 1:x.set(-1,0,0),d[M+0]=1-fi(x,c,"z","y",s,i),d[M+1]=1-fi(x,c,"y","z",s,t);break;case 2:x.set(0,1,0),d[M+0]=1-fi(x,c,"x","z",s,e),d[M+1]=fi(x,c,"z","x",s,i);break;case 3:x.set(0,-1,0),d[M+0]=1-fi(x,c,"x","z",s,e),d[M+1]=1-fi(x,c,"z","x",s,i);break;case 4:x.set(0,0,1),d[M+0]=1-fi(x,c,"x","y",s,e),d[M+1]=1-fi(x,c,"y","x",s,t);break;case 5:x.set(0,0,-1),d[M+0]=fi(x,c,"x","y",s,e),d[M+1]=1-fi(x,c,"y","x",s,t);break}}static fromJSON(e){return new un(e.width,e.height,e.depth,e.segments,e.radius)}}class FE extends Im{constructor(){super(),this.name="RoomEnvironment",this.position.y=-3.5;const e=new On;e.deleteAttribute("uv");const t=new xo({side:Bn}),i=new xo,r=new ev(16777215,900,28,2);r.position.set(.418,16.199,.3),this.add(r);const s=new xn(e,t);s.position.set(-.757,13.219,.717),s.scale.set(31.713,28.305,28.591),this.add(s);const a=new Bm(e,i,6),o=new ln;o.position.set(-10.906,2.009,1.846),o.rotation.set(0,-.195,0),o.scale.set(2.328,7.905,4.651),o.updateMatrix(),a.setMatrixAt(0,o.matrix),o.position.set(-5.607,-.754,-.758),o.rotation.set(0,.994,0),o.scale.set(1.97,1.534,3.955),o.updateMatrix(),a.setMatrixAt(1,o.matrix),o.position.set(6.167,.857,7.803),o.rotation.set(0,.561,0),o.scale.set(3.927,6.285,3.687),o.updateMatrix(),a.setMatrixAt(2,o.matrix),o.position.set(-2.017,.018,6.124),o.rotation.set(0,.333,0),o.scale.set(2.002,4.566,2.064),o.updateMatrix(),a.setMatrixAt(3,o.matrix),o.position.set(2.291,-.756,-2.621),o.rotation.set(0,-.286,0),o.scale.set(1.546,1.552,1.496),o.updateMatrix(),a.setMatrixAt(4,o.matrix),o.position.set(-2.193,-.369,-5.547),o.rotation.set(0,.516,0),o.scale.set(3.875,3.487,2.986),o.updateMatrix(),a.setMatrixAt(5,o.matrix),this.add(a);const l=new xn(e,Xs(50));l.position.set(-16.116,14.37,8.208),l.scale.set(.1,2.428,2.739),this.add(l);const c=new xn(e,Xs(50));c.position.set(-16.109,18.021,-8.207),c.scale.set(.1,2.425,2.751),this.add(c);const u=new xn(e,Xs(17));u.position.set(14.904,12.198,-1.832),u.scale.set(.15,4.265,6.331),this.add(u);const f=new xn(e,Xs(43));f.position.set(-.462,8.89,14.52),f.scale.set(4.38,5.441,.088),this.add(f);const h=new xn(e,Xs(20));h.position.set(3.235,11.486,-12.541),h.scale.set(2.5,2,.1),this.add(h);const d=new xn(e,Xs(100));d.position.set(0,20,0),d.scale.set(1,.1,1),this.add(d)}dispose(){super.dispose();const e=new Set;this.traverse(t=>{t.isMesh&&(e.add(t.geometry),e.add(t.material))});for(const t of e)t.dispose()}}function Xs(n){return new P1({color:0,emissive:16777215,emissiveIntensity:n})}let Js=null;function pv(){if(Js)return Js;const n=document.createElement("canvas");n.width=n.height=128;const e=n.getContext("2d"),t=e.createRadialGradient(64,64,0,64,64,64);for(const[i,r]of[[0,1],[.2,.62],[.5,.18],[1,0]])t.addColorStop(i,`rgba(255,255,255,${r})`);return e.fillStyle=t,e.fillRect(0,0,128,128),Js=new qf(n),Js}const ws={transparent:!0,depthWrite:!1,toneMapped:!1,blending:am,blendEquation:as,blendSrc:Df,blendDst:hu,blendSrcAlpha:om,blendDstAlpha:hu};function So(n,e,t=1){const i=new GM(new Um({...ws,map:pv(),color:n,opacity:t}));return i.scale.setScalar(e),i}function gr(n){const e=document.createElement("span");e.style.color=n,document.body.appendChild(e);const t=getComputedStyle(e).color.match(/[\d.]+/g)??[255,255,255];return e.remove(),new bt().setRGB(t[0]/255,t[1]/255,t[2]/255,$n)}function ic(n,{fov:e=30,at:t=[0,1.2,8],look:i=[0,.6,0],bright:r=1}={}){const s=new UE({canvas:n,alpha:!0,antialias:!0});s.toneMapping=Ff,s.toneMappingExposure=r;const a=new Im,o=new Qn(e,1,.1,80),l=new Mo(s),c=l.fromScene(new FE,.03);a.environment=c.texture,l.dispose();const u=new K(...t),f=new K(...i),h={x:0,y:0,wantX:0,wantY:0},d={size:0},g=new Map,x=new Set,m=new K,v=u.distanceTo(f);let M=0,E=performance.now(),S=1,R=1;function w(){S=n.clientWidth||window.innerWidth,R=n.clientHeight||window.innerHeight,s.setPixelRatio(Math.min(1.5,window.devicePixelRatio||1)),s.setSize(S,R,!1),o.aspect=S/R,o.fov=S/R<1.6?Math.atan(Math.tan(e*Math.PI/360)*1.6/(S/R))*360/Math.PI:e,o.updateProjectionMatrix()}function _(z){h.wantX=(z.clientX/window.innerWidth-.5)*2,h.wantY=(z.clientY/window.innerHeight-.5)*2}function b(z){const D=Math.min(.05,(z-E)/1e3);E=z;for(const k of x)k(D,z/1e3);const G=1-Math.exp(-D*4);la()||(h.x+=(h.wantX-h.x)*G,h.y+=(h.wantY-h.y)*G),o.position.set(u.x+h.x*.28+(Math.random()-.5)*d.size,u.y-h.y*.14+(Math.random()-.5)*d.size,u.z),o.lookAt(f),s.render(a,o);for(const[k,se]of g){se.object.getWorldPosition(m);const H=m.distanceTo(o.position);m.project(o);const ne=v/H*se.object.scale.x*se.size;k.style.transform=`translate3d(${(m.x+1)/2*S}px, ${(1-m.y)/2*R}px, 0) translate(-50%, -50%) scale(${ne.toFixed(4)})`}M=requestAnimationFrame(b)}function U(z,{from:D=[0,0,0],count:G=160,speed:k=5,up:se=3,fall:H=7,size:ne=.16,life:j=1.5,spread:fe=1}={}){if(la())return;const ie=new Float32Array(G*3),_e=Array.from({length:G},(W,V)=>{ie.set(D,V*3);const J=Math.random()*Math.PI*2,q=Math.pow(Math.random(),.6)*k;return[Math.cos(J)*q*fe,se*(.35+Math.random()),Math.sin(J)*q*fe]}),Se=new In;Se.setAttribute("position",new Ji(ie,3));const O=new km({...ws,map:pv(),color:z,size:ne}),re=new XM(Se,O);re.frustumCulled=!1,a.add(re);let ge=0;const xe=W=>{ge+=W;for(let V=0;V<G;V++){const J=_e[V],q=Math.exp(-W*1.6);J[0]*=q,J[2]*=q,J[1]-=H*W;for(let B=0;B<3;B++)ie[V*3+B]+=J[B]*W}Se.attributes.position.needsUpdate=!0,O.opacity=Math.max(0,1-ge/j),!(ge<j)&&(x.delete(xe),a.remove(re),Se.dispose(),O.dispose())};x.add(xe)}function C(z,{object:D,size:G=1}){return g.set(z,{object:D,size:G}),{update:k=>g.set(z,{size:1,...k}),destroy:()=>g.delete(z)}}function I(){cancelAnimationFrame(M),window.removeEventListener("resize",w),window.removeEventListener("pointermove",_),a.traverse(z=>{z.geometry?.dispose();for(const D of[z.material].flat())if(D){for(const G of Object.values(D))G?.isTexture&&G!==Js&&G.dispose();D.dispose()}}),c.dispose(),s.dispose(),s.forceContextLoss(),Js=null}return window.addEventListener("resize",w),window.addEventListener("pointermove",_),w(),M=requestAnimationFrame(b),{scene:a,camera:o,eye:u,aim:f,shake:d,burst:U,pin:C,drop:I,each:z=>x.add(z)}}function Rn(n,{metal:e=0,rough:t=.5,...i}={}){return new xo({color:n,metalness:e,roughness:t,...i})}function ct(n,e,t,i=[0,0,0],r=[0,0,0]){const s=new xn(e,t);return s.position.set(...i),s.rotation.set(...r),n.add(s),s}function Gn(n,e=[0,0,0],t=[0,0,0]){const i=new Ya;return i.position.set(...e),i.rotation.set(...t),n.add(i),i}const Wt=(n,e,t)=>n+(e-n)*t;var OE=De('<div class="pinned"><!></div>'),zE=De('<button type="button" class="pinned turn svelte-6jd7s7"></button> <!>',1),BE=De("<span><!></span>"),kE=De('<div class="capsule svelte-6jd7s7"><canvas class="depth"></canvas> <!> <div class="card svelte-6jd7s7"><div class="top air svelte-6jd7s7"><!><!></div> <!> <div class="line scroll svelte-6jd7s7"><!></div> <div class="air"><!></div> <div class="top air svelte-6jd7s7"><!><!></div> <!> <div class="say air svelte-6jd7s7"><!></div></div></div>');function GE(n,e){It(e,!0);const t=oa(.45,0,.55,1),i=.31,r=1.42,s=-2.5,a=[.02,-.98,1.05];let o=it(void 0),l=it(void 0),c=it(null),u=it(null),f,h,d,g,x,m,v,M,E,S=0;const R=Re(ri),w=Re(tr);function _(Z,ee){const pe=Gn(Z),ae=Rn(ee,{rough:.28,metal:.05}),ye=ct(pe,M,ae);ye.rotation.x=Math.PI;const he=ct(pe,M,v),le=ct(pe,new _o(i,.018,8,40),ae,[0,0,0],[Math.PI/2,0,0]);return{ball:pe,low:ye,top:he,belt:le,paint:ae}}function b(Z,ee=0){for(let pe=0;pe<Z;pe++){for(const ae of E)ee?(ae.way.y-=5*ee,ae.at.addScaledVector(ae.way,ee),ae.way.multiplyScalar(1-ee*1.4)):ae.at.y-=.02;for(let ae=0;ae<E.length;ae++){for(let L=ae+1;L<E.length;L++){const Oe=E[ae].at.clone().sub(E[L].at),Ne=Oe.length()||.001;Ne>=i*2||(Oe.multiplyScalar((i*2-Ne)/Ne/2),E[ae].at.add(Oe),E[L].at.sub(Oe),ee&&(E[ae].way.addScaledVector(Oe,3),E[L].way.addScaledVector(Oe,-3)))}const{at:ye,way:he}=E[ae],le=r-i-.04;if(ye.length()>le){const L=ye.clone().normalize();ye.copy(L).multiplyScalar(le);const Oe=he.dot(L);Oe>0&&he.addScaledVector(L,-Oe*1.35)}ye.y<-.72&&(ye.y=-.72,he.y=Math.abs(he.y)*.3)}}for(const pe of E)pe.body.ball.position.copy(pe.at)}_a(()=>{const Z=ic(p(o),{fov:28,at:[0,1.9,15],look:[0,1.25,0],bright:.95}),{scene:ee}=Z;m=gr(getComputedStyle(p(o)).getPropertyValue("--accent")||"#0aaffb"),ee.environmentIntensity=.55;const pe=new pa("#ffffff",1.5);pe.position.set(4,7,7);const ae=new pa(m,2.6);ae.position.set(-6,4,-4),ee.add(pe,ae),M=new ta(i,32,16,0,Math.PI*2,0,Math.PI/2),v=new xo({color:"#cfe2f7",roughness:.08,metalness:.1,transparent:!0,opacity:.26,side:jn,depthWrite:!1});const ye=Rn("#222b3f",{rough:.34,metal:.35}),he=Rn("#0e131e",{rough:.45,metal:.4}),le=Rn("#9aabcb",{rough:.22,metal:1}),L=Rn(m,{rough:.32,metal:.15});f=Gn(ee,[s,0,0]),ct(f,new un(2.5,2.3,2.1,8,.36),ye,[0,-.05,0]),ct(f,new un(2.62,.3,2.22,6,.14),L,[0,1.08,0]),ct(f,new un(2.62,.28,2.22,6,.13),L,[0,-1.18,0]);for(const Ce of[-.92,.92])for(const Me of[-.7,.7])ct(f,new An(.16,.2,.2,24),he,[Ce,-1.4,Me]);ct(f,new un(1.24,.74,.2,6,.1),he,[0,-.66,1]),g=Gn(f,[0,-.36,1.12]),ct(g,new un(1.04,.56,.05,4,.025),v,[0,-.29,0]),d=Gn(f,[0,.36,1.06]),ct(d,new An(.46,.5,.12,48),le,[0,0,0],[Math.PI/2,0,0]),ct(d,new An(.37,.37,.16,48),ye,[0,0,.06],[Math.PI/2,0,0]),ct(d,new un(.2,.78,.24,6,.09),L,[0,0,.2]),Pe(l,d,!0),h=Gn(f,[0,2.42,0]);const Oe=new xo({color:"#dceaff",roughness:.04,metalness:.2,transparent:!0,opacity:.17,depthWrite:!1}),Ne=ct(h,new ta(r,64,40),Oe);return Ne.renderOrder=5,ct(h,new An(.62,.86,.2,48),L,[0,1.36,0]),ct(h,new ta(.2,32,20),le,[0,1.56,0]),ct(h,new An(1.18,1.24,.14,56),le,[0,-1.18,0]),E=Array.from({length:24},(Ce,Me)=>{const Ue=Pn()?m:gr(_n(co(e.set.prizes,Gr()))),ke={body:_(h,Ue),at:new K(Math.sin(Me*2.4)*.8,-.6+Me%8*.2,Math.cos(Me*2.4)*.8),way:new K};return ke.body.ball.rotation.set(Me*1.7,Me*2.3,Me),ke}),b(160),x=So(m,9,.3),x.position.set(s,1.6,-2.4),ee.add(x),Z.each((Ce,Me)=>{if(f.rotation.y=.2+Math.sin(Me*.6)*.05,!(S<=0)){S-=Ce,b(1,Ce);for(const Ue of E)Ue.body.ball.rotation.x+=Ue.way.z*Ce*2,Ue.body.ball.rotation.z-=Ue.way.x*Ce*2}}),Pe(c,Z),()=>Z.drop()});function U(Z){S=1.6;for(const{way:ee}of E)ee.set((Math.random()-.5)*Z,Math.random()*Z*1.1,(Math.random()-.5)*Z)}let C=null;function I(){Pe(u,null),C&&(p(c).scene.remove(C.ball),C.paint.dispose(),C=null)}async function z({row:Z,run:ee,sound:pe}){I();const ae=gr(_n(Z.prize)),ye=Wr(Z.prize),he=d.rotation.z;for(let Ue=0;Ue<2;Ue++)pe("tick"),U(ye?5.4:4),await ee.tween(ke=>{d.rotation.z=he-Math.PI*(Ue+ke),f.position.x=s+Math.sin(ke*Math.PI*6)*(1-ke)*.035},{duration:560,ease:t});const le=_(p(c).scene,ae);C=le;const{ball:L}=le,Oe=f.localToWorld(new K(0,-.6,.72)),Ne=f.localToWorld(new K(...a).setZ(1.95)),Ce=new K(s*.72,1.4,4.2);pe("flip"),ee.tween(Ue=>g.rotation.x=-Math.sin(Ue*Math.PI)*1.1,{duration:620,ease:t}),await ee.tween(Ue=>{L.position.lerpVectors(Oe,Ne,Ue),L.position.y-=Math.sin(Ue*Math.PI)*.06,L.rotation.x=Ue*5},{duration:620,ease:t}),await ee.wait(140),await ee.tween(Ue=>{L.position.lerpVectors(Ne,Ce,Ue),L.position.y+=Math.sin(Ue*Math.PI)*.5,L.rotation.set(Wt(5,Math.PI*2,Ue),Ue*Math.PI*2,0),L.scale.setScalar(Wt(1,2.1,Ue)),x.material.opacity=Wt(.3,.12,Ue)},{duration:760});for(let Ue=0;Ue<(ye?3:1);Ue++)await ee.tween(ke=>L.rotation.z=Math.sin(ke*Math.PI*4)*(1-ke)*.24,{duration:330,ease:ke=>ke});const Me=new ln;Me.position.copy(Ce),Me.scale.setScalar(.001),Pe(u,{object:Me,row:Z}),await Qi(),pe("flip"),x.material.color.copy(ae),p(c).burst(ae,{from:Ce.toArray(),count:ye?300:110,speed:ye?4:2.6,up:ye?4:2.6,size:ye?.13:.09,life:1.5}),le.paint.transparent=!0,await ee.tween(Ue=>{le.top.position.y=Ue*.62,le.top.rotation.z=Ue*.5,le.low.position.y=le.belt.position.y=-Ue*.5,le.paint.opacity=1-Ue*.75,x.material.opacity=Math.sin(Ue*Math.PI*.75)*.9,Me.scale.setScalar(Math.max(.001,Ue*.62))},{duration:700}),await ee.wait(200)}function D(){I(),x.material.color.copy(m),x.material.opacity=.3}var G={play:z,reset:D},k=kE(),se=ce(k);Xt(se,Z=>Pe(o,Z),()=>p(o));var H=X(se,2);{var ne=Z=>{var ee=zE(),pe=Lt(ee);on(pe,(he,le)=>p(c).pin?.(he,le),()=>({object:p(l)}));var ae=X(pe,2);{var ye=he=>{var le=OE(),L=ce(le);Oi(L,{get row(){return p(u).row},size:210,tall:1.14}),on(le,(Oe,Ne)=>p(c).pin?.(Oe,Ne),()=>({object:p(u).object})),oe(he,le)};at(ae,he=>{p(u)&&he(ye)})}Je(he=>{pe.disabled=he,Yt(pe,"aria-label",e.set.label)},[()=>yn()]),gn("click",pe,function(...he){J_?.apply(this,he)}),oe(Z,ee)};at(H,Z=>{p(c)&&Z(ne)})}var j=X(H,2),fe=ce(j),ie=ce(fe);oi(ie,{get set(){return e.set}});var _e=X(ie);si(_e,{});var Se=X(fe,2);ci(Se,{});var O=X(Se,2),re=ce(O);{var ge=Z=>{var ee=jt(),pe=Lt(ee);gt(pe,17,()=>p(w),hn,(ae,ye)=>{var he=BE(),le=ce(he);Oi(le,{get row(){return p(ye)},size:132}),gs(1,he,()=>Lf),oe(ae,he)}),oe(Z,ee)},xe=Z=>{var ee=jt(),pe=Lt(ee);gt(pe,17,()=>p(R),ae=>ae.id,(ae,ye)=>{{let he=Re(()=>p(ye).gone||!p(ye).chance?p(ye).note:"");Sr(ae,{get prize(){return p(ye).prize},size:132,get amount(){return p(ye).amount},get corner(){return p(ye).chance},get note(){return p(he)},get gone(){return p(ye).gone},get lock(){return p(ye)}})}}),oe(Z,ee)},W=Re(()=>!Pn());at(re,Z=>{p(w).length>1?Z(ge):p(W)&&Z(xe,1)})}on(O,Z=>Xr?.(Z));var V=X(O,2),J=ce(V);Ei(J,{});var q=X(V,2),B=ce(q);bi(B,{});var $=X(B);wi($,{});var T=X(q,2);ai(T,{size:60,wide:260});var N=X(T,2),Q=ce(N);return li(Q,{}),oe(n,k),Nt(G)}ii(["click"]);var HE=De('<span class="back svelte-o627cz"><span class="ring svelte-o627cz"><!></span></span>'),VE=De('<span class="leaf svelte-o627cz"><!></span>'),WE=De('<span class="shine svelte-o627cz"></span> <!> <b class="svelte-o627cz"> </b><span> </span><small class="svelte-o627cz"> </small>',1),XE=De('<button type="button"><span></span> <span class="turn svelte-o627cz"><span class="side svelte-o627cz"><!></span> <span class="side face svelte-o627cz"><!></span></span></button>'),qE=De('<div class="spread svelte-o627cz"></div>'),YE=De('<div class="more scroll svelte-o627cz"></div>'),ZE=De('<li><!><span class="svelte-o627cz"><b class="svelte-o627cz"> </b><small class="svelte-o627cz"> </small></span><!></li>'),JE=De('<ul class="scroll svelte-o627cz"></ul>'),KE=De("<span> </span>"),$E=De("<!><!>",1),QE=De('<div><div class="fan svelte-o627cz"></div> <!> <div class="book air svelte-o627cz"><!> <!> <!> <!></div> <div class="deal air svelte-o627cz"><!> <!> <div class="svelte-o627cz"><!><!></div></div> <div class="esc svelte-o627cz"><!></div></div>');function jE(n,e){It(e,!0);const t=(V,J=ms)=>{var q=HE(),B=ce(q),$=ce(B);{let T=Re(()=>e.set.icon??"cards");Pf($,{get icon(){return p(T)},get size(){return J()}})}oe(V,q)},i=10,r=[-4,-3,-2,-1,0,1,2,3,4];let s=it([]),a=it(pi([])),o=pi([]),l=it(void 0),c=it(!1),u=null;const f=Re(ri),h=Re(tr),d=Re(()=>p(s).length>5?Math.ceil(p(s).length/2):Math.max(1,p(s).length)),g=Re(()=>p(s).length>5?158:p(s).length>3?206:252);async function x({results:V,run:J,sound:q}){u={run:J,sound:q},Pe(c,!1),Pe(a,[],!0),Pe(s,V.slice(0,i)),await Qi();const B=p(l).getBoundingClientRect();await Promise.all(o.slice(0,p(s).length).map(($,T)=>{const N=$.getBoundingClientRect(),Q=B.left+B.width/2-N.left-N.width/2,Z=B.top+B.height/2-N.top-N.height/2;return J.move($,[{transform:`translate(${Q}px, ${Z}px) rotate(${(T-p(s).length/2)*9}deg) scale(0.8)`,opacity:0},{opacity:1,offset:.15},{transform:"translate(0px, 0px) rotate(0deg) scale(1)",opacity:1}],{duration:640,delay:T*90})})),Pe(c,!0),me.holding=!0,await J.hold(),me.holding=!1,Pe(c,!1);for(let $=0;$<p(s).length;$++)p(a)[$]||(p(a)[$]=!0,q("flip"),await J.wait(110));await J.wait(520)}function m(){Pe(s,[]),Pe(a,[],!0)}function v(V){!p(c)||p(a)[V]||(p(a)[V]=!0,u.sound("flip"),p(s).every((J,q)=>p(a)[q])&&u.run.release())}function M(V){const J=V.currentTarget.getBoundingClientRect();V.currentTarget.style.setProperty("--ry",`${((V.clientX-J.left)/J.width-.5)*22}deg`),V.currentTarget.style.setProperty("--rx",`${((V.clientY-J.top)/J.height-.5)*-18}deg`)}function E(V){V.currentTarget.style.setProperty("--ry","0deg"),V.currentTarget.style.setProperty("--rx","0deg")}var S={play:x,reset:m},R=QE();let w;var _=ce(R);gt(_,20,()=>r,V=>V,(V,J)=>{var q=VE(),B=ce(q);t(B,()=>44),Je(()=>Et(q,`--i:${J??""}`)),oe(V,q)}),Xt(_,V=>Pe(l,V),()=>p(l));var b=X(_,2);{var U=V=>{var J=qE();gt(J,21,()=>p(s),hn,(q,B,$)=>{const T=Re(()=>_s(p(B)));var N=XE();let Q;var Z=ce(N);let ee;var pe=X(Z,2),ae=ce(pe),ye=ce(ae);t(ye,()=>p(g)*.2);var he=X(ae,2),le=ce(he);{var L=Oe=>{var Ne=WE(),Ce=X(Lt(Ne),2);{let Ae=Re(()=>p(g)*.56);Zn(Ce,{get prize(){return p(B).prize},get size(){return p(Ae)}})}var Me=X(Ce,2),Ue=nt(Me,!0),ke=X(Me);let $e;var P=nt(ke,!0),y=X(ke),te=nt(y,!0);Je(()=>{tt(Ue,p(T).title),$e=ot(ke,1,"svelte-o627cz",null,$e,{money:p(B).prize.kind==="account"}),tt(P,p(T).amount),tt(te,p(T).rank)}),oe(Oe,Ne)};at(le,Oe=>{p(a)[$]&&Oe(L)})}Xt(N,(Oe,Ne)=>o[Ne]=Oe,Oe=>o?.[Oe],()=>[$]),Je((Oe,Ne,Ce)=>{Q=ot(N,1,"place svelte-o627cz",null,Q,{open:p(a)[$],ready:p(c)}),Et(N,`--tone:${Oe??""}`),Yt(N,"aria-label",Ne),ee=ot(Z,1,"halo svelte-o627cz",null,ee,{big:Ce})},[()=>_n(p(B).prize),()=>p(a)[$]?p(B).prize.label:ut("flip_one"),()=>Wr(p(B).prize)]),gn("click",N,()=>v($)),gn("pointermove",N,M),Hn("pointerleave",N,E),oe(q,N)}),Je(()=>Et(J,`--cols:${p(d)??""}`)),oe(V,J)};at(b,V=>{p(s).length>0&&V(U)})}var C=X(b,2),I=ce(C);oi(I,{get set(){return e.set}});var z=X(I,2);ci(z,{});var D=X(z,2);{var G=V=>{var J=YE();gt(J,21,()=>p(h),hn,(q,B)=>{Oi(q,{get row(){return p(B)},size:92})}),on(J,q=>Xr?.(q)),oe(V,J)},k=V=>{var J=JE();gt(J,21,()=>p(f),q=>q.id,(q,B)=>{var $=ZE();let T;var N=ce($);Zn(N,{get prize(){return p(B).prize},size:40});var Q=X(N),Z=ce(Q),ee=nt(Z),pe=X(Z),ae=nt(pe,!0),ye=X(Q);ya(ye,{get g(){return p(B)}}),Je(he=>{Et($,`--own:${p(B).tone??""}`),T=ot($,1,"svelte-o627cz",null,T,{gone:p(B).gone}),tt(ee,`${p(B).prize.label??""} ${p(B).amount??""}`),tt(ae,he)},[()=>p(B).gone?p(B).note:[p(B).note,p(B).chance].filter(Boolean).join(" ")]),oe(q,$)}),on(J,q=>Xr?.(q)),oe(V,J)},se=Re(()=>!Pn());at(D,V=>{p(h).length>i?V(G):p(se)&&V(k,1)})}var H=X(D,2);Ei(H,{});var ne=X(C,2),j=ce(ne);li(j,{});var fe=X(j,2);{var ie=V=>{var J=KE(),q=nt(J,!0);Je(B=>tt(q,B),[()=>ut("flip_one")]),oe(V,J)};at(fe,V=>{p(c)&&V(ie)})}var _e=X(fe,2),Se=ce(_e);{var O=V=>{var J=$E(),q=Lt(J);bi(q,{});var B=X(q);wi(B,{}),oe(V,J)},re=Re(()=>!yn());at(Se,V=>{p(re)&&V(O)})}var ge=X(Se);ai(ge,{size:54,wide:230});var xe=X(ne,2),W=ce(xe);return si(W,{}),Je(()=>{w=ot(R,1,"cards svelte-o627cz",null,w,{dealt:p(s).length>0}),Et(R,`--size:${p(g)??""}`)}),oe(n,R),Nt(S)}ii(["click","pointermove"]);var eT=De('<button type="button"><span class="beam svelte-1rivhm3"></span> <span class="art svelte-1rivhm3"><!></span> <span class="words air svelte-1rivhm3"><small class="svelte-1rivhm3"> </small> <b class="svelte-1rivhm3"> </b> <span class="svelte-1rivhm3"> </span></span> <span class="tick svelte-1rivhm3"><!></span></button>'),tT=De('<b class="svelte-1rivhm3"> </b>'),nT=De('<div><div class="columns svelte-1rivhm3"></div> <div class="top air svelte-1rivhm3"><!><!><!><!></div> <div class="low air svelte-1rivhm3"><!><!></div></div>');function iT(n,e){It(e,!0);const t=Re(Gr),i=Re(()=>new Map(ri().map(w=>[w.id,w]))),r=Re(()=>yn()||_i());function s(w){yn()||(_i()&&(me.phase="rest"),me.picks.includes(w)?me.picks=me.picks.filter(_=>_!==w):me.picks=e.set.pick===1?[w]:me.picks.length<e.set.pick?[...me.picks,w]:me.picks)}async function a({run:w,sound:_}){_("flip"),await w.wait(700)}var o={play:a},l=nT();let c;var u=ce(l);gt(u,23,()=>e.set.prizes,w=>w.id,(w,_,b)=>{const U=Re(()=>me.picks.includes(p(b)+1)),C=Re(()=>p(i).get(p(_).id));var I=eT();let z;var D=X(ce(I),2),G=ce(D);{let re=Re(()=>e.set.prizes.length>5?170:280);Zn(G,{get prize(){return p(_)},get size(){return p(re)}})}var k=X(D,2),se=ce(k),H=nt(se,!0),ne=X(se,2),j=nt(ne,!0),fe=X(ne,2),ie=nt(fe,!0),_e=X(k,2),Se=ce(_e);{var O=re=>{Mr(re,{name:"check",size:20})};at(Se,re=>{p(U)&&re(O)})}Je((re,ge,xe)=>{z=ot(I,1,"column svelte-1rivhm3",null,z,{on:p(U)}),I.disabled=re,Yt(I,"aria-pressed",p(U)),Et(I,`--own:${ge??""};--i:${p(b)??""}`),tt(H,p(C)?.note),tt(j,p(_).label),tt(ie,xe)},[()=>!p(t).has(p(_).id)&&!p(U),()=>_n(p(_)),()=>Ma(p(_),p(_).count,p(_).most)||(p(_).ammo?Sn(ut("rounds"),p(_).ammo):"")]),gn("click",I,()=>s(p(b)+1)),oe(w,I)}),on(u,w=>xs?.(w));var f=X(u,2),h=ce(f);oi(h,{get set(){return e.set}});var d=X(h);ci(d,{});var g=X(d);bi(g,{});var x=X(g);si(x,{});var m=X(f,2),v=ce(m);li(v,{});var M=X(v);{var E=w=>{ai(w,{size:60,wide:280})},S=Re(()=>me.picks.length>0||!Nl()),R=w=>{var _=tT(),b=nt(_,!0);Je(U=>tt(b,U),[()=>Nl()]),oe(w,_)};at(M,w=>{p(S)?w(E):w(R,-1)})}return Je(()=>{c=ot(l,1,"choose svelte-1rivhm3",null,c,{some:me.picks.length>0,locked:p(r)}),Et(l,`--n:${e.set.prizes.length??""}`)}),oe(n,l),Nt(o)}ii(["click"]);var rT=De('<button type="button"><b class="svelte-1qkvodv"> </b><small class="svelte-1qkvodv"> </small></button>'),sT=De("<span><!></span>"),aT=De('<div><canvas class="depth"></canvas> <!> <div class="name air svelte-1qkvodv"><!><!></div> <div class="row svelte-1qkvodv"><!></div> <div class="foot air svelte-1qkvodv"><!><!><!><!></div> <div class="say air svelte-1qkvodv"><!></div> <div class="esc svelte-1qkvodv"><!></div></div>');function oT(n,e){It(e,!0);const t=oa(.45,0,.55,1),i=1.75;let r=it(void 0),s=it("heads"),a=it(null),o,l,c,u,f,h,d=0,g=1;const x=Re(()=>ri().filter(W=>W.prize.kind!=="nothing")),m=Re(tr);function v(W){const V=document.createElement("canvas");V.width=V.height=512;const J=V.getContext("2d");J.fillStyle="#666",J.fillRect(0,0,512,512),J.translate(256,256),J.strokeStyle=J.fillStyle="#fff",J.lineWidth=12,J.beginPath(),J.arc(0,0,226,0,Math.PI*2),J.stroke();for(let B=0;B<60;B++)J.save(),J.rotate(B*Math.PI/30),J.fillRect(-2.5,-212,5,B%5?10:24),J.restore();if(W==="heads"){J.beginPath(),J.moveTo(-104,74);for(const[B,$]of[[-124,-66],[-58,-6],[0,-112],[58,-6],[124,-66],[104,74]])J.lineTo(B,$);J.closePath(),J.fill(),J.fillRect(-104,92,208,22);for(const[B,$]of[[-124,-84],[0,-132],[124,-84]])J.beginPath(),J.arc(B,$,15,0,Math.PI*2),J.fill()}else{for(const B of[-1,1])for(let $=0;$<5;$++)J.beginPath(),J.moveTo(B*8,-40+$*26),J.quadraticCurveTo(B*(100-$*6),-66+$*20,B*(156-$*24),-124+$*46),J.quadraticCurveTo(B*(110-$*10),-20+$*26,B*8,-18+$*26),J.fill();J.beginPath(),J.moveTo(0,-118),J.lineTo(24,-70),J.lineTo(12,120),J.lineTo(-12,120),J.lineTo(-24,-70),J.fill()}const q=new qf(V);return q.center.set(.5,.5),q.anisotropy=8,q}_a(()=>{const W=ic(p(r),{fov:30,at:[0,1.5,13.5],look:[0,1.12,0],bright:1.1}),{scene:V}=W;h=gr(getComputedStyle(p(r)).getPropertyValue("--accent")||"#0aaffb");const J=new pa("#ffffff",3);J.position.set(3,5,7);const q=new pa(h,5);q.position.set(-6,2,-3),V.add(J,q),u=So(h,9,.34),u.position.set(0,i,-1.6),V.add(u),l=Gn(V,[0,i,0]);const B=Rn("#6f7e9c",{rough:.24,metal:1}),$=Rn("#1a2232",{rough:.4,metal:.8});c=new ds({color:h,toneMapped:!1});const T=ct(l,new An(1.5,1.5,.24,96,1,!0),$);T.rotation.x=Math.PI/2,ct(l,new _o(1.5,.018,8,96),c);for(const N of[1,-1]){ct(l,new _o(1.46,.06,14,96),B,[0,0,N*.12]);const Q=v(N>0?"heads":"tails"),Z=ct(l,new Yf(1.45,96),Rn("#8c9cbb",{rough:.3,metal:1,map:Q,bumpMap:Q,bumpScale:7}),[0,0,N*.12]);N<0&&Z.rotation.set(Math.PI,0,0)}return f=ct(V,new ec(.95,1,80),new ds({...ws,color:h,opacity:0,side:jn}),[0,i,-.3]),W.each((N,Q)=>{l.rotation.y=Math.sin(Q*.8)*.42*g,l.position.y+=(i+Math.sin(Q*1.4)*.06-l.position.y)*g*Math.min(1,N*6)}),o=W,()=>W.drop()});const M=W=>W==="heads"?0:Math.PI;async function E(W){if(yn()||p(s)===W)return;Pe(a,null),Pe(s,W,!0);const V=d,J=Math.ceil((V-M(W))/(Math.PI*2))*Math.PI*2+M(W),q=performance.now(),B=$=>{if(yn()||p(s)!==W)return;const T=Math.min(1,($-q)/520);l.rotation.x=d=Wt(V,J,t(T)),T<1&&requestAnimationFrame(B)};requestAnimationFrame(B)}async function S({row:W,run:V,sound:J}){Pe(a,null);const q=W.prize.kind!=="nothing",B=q===(p(s)==="heads")?"heads":"tails",$=gr(_n(W.prize)),T=Wr(W.prize),{eye:N,aim:Q,shake:Z}=o,ee=d%(Math.PI*2),pe=Math.PI*2*(T?11:8)+M(B);g=0,c.color.copy(h),u.material.color.copy(h),l.scale.setScalar(1),await V.tween(ae=>l.position.y=i-ae*.4,{duration:260,ease:t}),J("flip"),o.burst(h,{from:[0,i-1,0],count:60,speed:3,up:2.4,size:.1,life:.9}),await V.tween(ae=>{const ye=4*ae*(1-ae);l.position.y=i-.4*(1-ae)+ye*2.8,l.position.z=ye*1.6,l.rotation.x=d=Wt(ee,pe,ae),l.rotation.y=Math.sin(ae*Math.PI)*.35,Q.y=1.12+ye*1.9,N.z=13.5+ye*2,u.material.opacity=.34*(1-ye*.7)},{duration:T?2100:1600,ease:ae=>ae}),J("tick"),d=M(B),l.rotation.x=d,Pe(a,B,!0),q&&(c.color.copy($),u.material.color.copy($),f.material.color.copy($),o.burst($,{from:[0,i,.4],count:T?320:130,speed:T?6:4,up:T?5:3.4,size:T?.19:.13,life:1.6}),V.tween(ae=>{f.scale.setScalar(1.5+ae*4),f.material.opacity=(1-ae)*.9},{duration:800})),V.tween(ae=>Z.size=(T?.12:.05)*(1-ae),{duration:420}),await V.tween(ae=>{const ye=Math.sin(ae*Math.PI)*.16;l.scale.setScalar(1+ye),l.rotation.x=d+Math.sin(ae*Math.PI*3)*(1-ae)*.2,u.material.opacity=q?Wt(1,.55,ae):Wt(.1,.2,ae)},{duration:620,ease:t}),g=.4,await V.wait(q?260:420)}function R(){Pe(a,null),g=1,c.color.copy(h),u.material.color.copy(h),u.material.opacity=.34}var w={play:S,reset:R},_=aT();let b;var U=ce(_);Xt(U,W=>Pe(r,W),()=>p(r));var C=X(U,2);gt(C,16,()=>["heads","tails"],W=>W,(W,V)=>{var J=rT();let q;var B=ce(J),$=nt(B,!0),T=X(B),N=nt(T,!0);Je((Q,Z,ee)=>{q=ot(J,1,`call ${V??""}`,"svelte-1qkvodv",q,{on:p(s)===V,hit:p(a)===V}),J.disabled=Q,Yt(J,"aria-pressed",p(s)===V),tt($,Z),tt(N,ee)},[()=>yn(),()=>ut(V),()=>p(s)===V?ut("call"):""]),gn("click",J,()=>E(V)),oe(W,J)});var I=X(C,2),z=ce(I);oi(z,{get set(){return e.set},center:!0});var D=X(z);ci(D,{});var G=X(I,2),k=ce(G);{var se=W=>{var V=jt(),J=Lt(V);gt(J,17,()=>p(m),hn,(q,B)=>{var $=sT(),T=ce($);Oi(T,{get row(){return p(B)},size:132}),gs(1,$,()=>Lf),oe(q,$)}),oe(W,V)},H=W=>{var V=jt(),J=Lt(V);gt(J,17,()=>p(x),q=>q.id,(q,B)=>{{let $=Re(()=>p(B).gone||!p(B).chance?p(B).note:"");Sr(q,{get prize(){return p(B).prize},size:132,get amount(){return p(B).amount},get corner(){return p(B).chance},get note(){return p($)},get gone(){return p(B).gone},get lock(){return p(B)}})}}),oe(W,V)},ne=Re(()=>!Pn());at(k,W=>{p(m).length>0?W(se):p(ne)&&W(H,1)})}on(G,W=>xs?.(W));var j=X(G,2),fe=ce(j);Ei(fe,{});var ie=X(fe);bi(ie,{});var _e=X(ie);wi(_e,{});var Se=X(_e);ai(Se,{size:58,wide:240});var O=X(j,2),re=ce(O);li(re,{});var ge=X(O,2),xe=ce(ge);return si(xe,{}),Je(()=>b=ot(_,1,"coin svelte-1qkvodv",null,b,{done:p(a)})),oe(n,_),Nt(w)}ii(["click"]);const Wd=(n,e=ms)=>{{let t=Re(()=>e().gone||!e().chance?e().note:"");Sr(n,{get prize(){return e().prize},size:138,get amount(){return e().amount},get corner(){return e().chance},get note(){return p(t)},get gone(){return e().gone},get lock(){return e()}})}};var lT=De('<div class="pinned"><!></div>'),cT=De('<div class="side left scroll svelte-ky4l85"></div> <div class="side right scroll svelte-ky4l85"></div>',1),uT=De('<p class="rest air svelte-ky4l85"> </p>'),fT=De('<div><canvas class="depth"></canvas> <!> <!> <div class="name air svelte-ky4l85"><!><!></div> <!> <div class="foot air svelte-ky4l85"><div class="svelte-ky4l85"><!><!></div> <!> <div class="svelte-ky4l85"><!><!></div></div> <div class="esc svelte-ky4l85"><!></div></div>');function hT(n,e){It(e,!0);const t=8,i=2,r=5.2,s=oa(.45,0,.55,1),a=oa(.6,0,.2,1);let o=it(void 0),l=it(null),c=it([]),u=it(0);const f=Re(ri),h=Re(()=>Math.ceil(p(f).length/2));let d,g,x,m,v,M,E,S,R,w,_=0,b=0;function U(){const he=document.createElement("canvas");he.width=he.height=512;const le=he.getContext("2d");le.fillStyle="#808080",le.fillRect(0,0,512,512),le.translate(256,256),le.strokeStyle="#fff",le.lineWidth=9;for(const L of[236,206,96])le.beginPath(),le.arc(0,0,L,0,Math.PI*2),le.stroke();for(let L=0;L<24;L++)le.save(),le.rotate(L*Math.PI/12),le.beginPath(),le.moveTo(-11,-196),le.lineTo(0,-132),le.lineTo(11,-196),le.stroke(),le.restore();for(let L=0;L<8;L++)le.save(),le.rotate(L*Math.PI/4),le.beginPath(),le.moveTo(0,-20),le.bezierCurveTo(44,-52,30,-84,0,-96),le.bezierCurveTo(-30,-84,-44,-52,0,-20),le.stroke(),le.restore();return new qf(he)}_a(()=>{const he=ic(p(o),{fov:34,at:[0,2.2,14.8],look:[0,2.05,0],bright:.95}),{scene:le}=he;le.environmentIntensity=.46,S=gr(getComputedStyle(p(o)).getPropertyValue("--accent")||"#0aaffb"),w=new ds({color:S,toneMapped:!1});const L=Rn("#1c2436",{rough:.42,metal:.5}),Oe=Rn("#0c1019",{rough:.5,metal:.4}),Ne=Rn("#141a28",{rough:.7,metal:.3}),Ce=Rn("#5f6e8c",{rough:.28,metal:1}),Me=new D1("#dfeaff",230,26,.62,.8);Me.position.set(0,8.5,9),Me.target.position.set(0,2.2,0),le.add(Me,Me.target);for(const P of[-1,1]){ct(le,new un(.74,r+1.1,.78,3,.05),L,[P*(i+.4),r/2+.05,0]),ct(le,new un(1.02,.4,1.1,3,.05),Ce,[P*(i+.4),-.2,0]),ct(le,new On(.07,r-.5,.03),w,[P*(i+.4),r/2-.05,.4]);const y=So(S,1.5,.5);y.position.set(P*(i+.4),r-.1,.5),le.add(y)}ct(le,new On(i*2+.2,.16,.9),Ne,[0,-.24,0]),ct(le,new un(i*2+2.6,.62,.9,3,.06),L,[0,r+.34,.2]),ct(le,new un(i*2+2.8,.1,1,2,.03),Ce,[0,r+.02,.2]),ct(le,new un(i*2+3.2,.12,1.1,2,.03),Ce,[0,r+.68,.2]);const Ue=new ta(.075,18,12);d=[-1,1].map(P=>{const y=Gn(le,[P*i,0,0]),te=-P;ct(y,new On(i-.012,r,.24),L,[te*i/2,r/2-.1,0]);for(const Fe of[.09,i-.07])ct(y,new On(.11,r,.32),Ce,[te*Fe,r/2-.1,0]);for(const Fe of[.02,1.35,r-1.55,r-.24])ct(y,new On(i,.12,.31),Ce,[te*i/2,Fe,0]);ct(y,new On(i-.42,.9,.28),Oe,[te*i/2,.69,0]),ct(y,new On(i-.42,.92,.28),Oe,[te*i/2,r-.9,0]);const Ae=new Bm(Ue,Ce,30),Ee=new Ft;let ze=0;for(const Fe of[.42,.95,r-1.18,r-.62])for(let be=0;be<5;be++)Ae.setMatrixAt(ze++,Ee.makeTranslation(te*(.36+be*.32),Fe,.15));for(let Fe=0;Fe<10;Fe++)Ae.setMatrixAt(ze++,Ee.makeTranslation(te*(.36+Fe%2*.3),1.72+Math.floor(Fe/2)*.42,.13));return y.add(Ae),y});const ke=U();g=Gn(le,[0,r/2+.02,.24]);const $e=Rn("#7788a8",{rough:.28,metal:1,bumpMap:ke,bumpScale:5});return x=[0,1].map(P=>{const y=new An(1.02,1.08,.16,48,1,!1,P*Math.PI,Math.PI);return y.rotateX(Math.PI/2),ct(g,y,$e)}),m=ct(le,new ps(.5,r),new Ui({...ws,uniforms:{tone:{value:S.clone()},power:{value:0}},vertexShader:"varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:"varying vec2 p; uniform vec3 tone; uniform float power; void main(){ float x = abs(p.x - 0.5) * 2.0; float y = smoothstep(0.0, 0.08, p.y) * smoothstep(1.0, 0.92, p.y); gl_FragColor = vec4(mix(tone, vec3(1.0), pow(1.0 - x, 12.0)), power * y * pow(1.0 - x, 3.0)); }"}),[0,r/2-.1,.42]),v=ct(le,new ps(i*2,r),new Ui({fog:!1,uniforms:{tone:{value:S.clone()},power:{value:0},time:{value:0}},vertexShader:"varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:`varying vec2 p; uniform vec3 tone; uniform float power; uniform float time;
        void main(){ vec2 c = (p - vec2(0.5, 0.46)) * vec2(1.0, 1.3); float r = length(c); float a = atan(c.y, c.x);
        float rays = 0.72 + 0.28 * sin(a * 14.0 + time * 0.6) * sin(a * 5.0 - time * 0.4);
        vec3 hot = mix(tone * 0.55, vec3(1.0, 0.98, 0.93), smoothstep(0.5, 0.02, r));
        gl_FragColor = vec4(hot * rays * power, 1.0); }`}),[0,r/2-.1,-.22]),M=So(S,11,0),M.position.set(0,r/2,.2),E=new ev(S,0,18,1.4),E.position.set(0,2.4,1),R=ct(le,new ps(6.4,8),new Ui({...ws,uniforms:{tone:{value:S.clone()},power:{value:0}},vertexShader:"varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:"varying vec2 p; uniform vec3 tone; uniform float power; void main(){ float w = 0.24 + (1.0 - p.y) * 0.26; float x = smoothstep(w, w * 0.35, abs(p.x - 0.5)); gl_FragColor = vec4(tone, power * x * pow(p.y, 1.6)); }"}),[0,-.09,4],[-Math.PI/2,0,0]),le.add(M,E),he.each((P,y)=>v.material.uniforms.time.value=y),Pe(l,he),()=>he.drop()});function C(he){w.color.copy(he);for(const le of[m,v,R])le.material.uniforms.tone.value.copy(he);M.material.color.copy(he),E.color.copy(he)}function I(he){_=he,d[0].rotation.y=-he*1.86,d[1].rotation.y=he*1.86}function z(he){v.material.uniforms.power.value=he,R.material.uniforms.power.value=he*.55,M.material.opacity=he*.62,E.intensity=he*34}function D(){for(const he of x)g.add(he),he.position.set(0,0,0),he.rotation.set(0,0,0);g.rotation.z=b=0}async function G(he){if(_===0)return;const le=v.material.uniforms.power.value;await he.tween(L=>{I(Wt(1,0,L)),z(le*(1-L));for(const Oe of p(c))Oe.object.scale.setScalar(Math.max(.001,Oe.size*(1-Math.min(1,L*2.4))))},{duration:620,ease:s}),Pe(c,[]),Pe(u,0),D()}function k(he){const le=he>5?1.4:1.9;return Array.from({length:he},(L,Oe)=>{const Ne=Oe-(he-1)/2;return[Ne*le,2.55-Math.abs(Ne)*.09,3.4-Math.abs(Ne)*.22]})}async function se({results:he,run:le,sound:L}){await G(le);const Oe=Tf(he),Ne=gr(_n(Oe.prize)).lerp(S,Oe.prize.kind==="nothing"||(Oe.prize.rarity??1)<2?.8:.1),Ce=Wr(Oe.prize),{eye:Me,shake:Ue}=p(l);C(S);for(let y=0;y<2;y++){L("tick");const te=b;await le.tween(Ae=>g.rotation.z=b=Wt(te,(y+1)*(Math.PI/2),Ae),{duration:620,ease:a}),p(l).burst(S,{from:[0,r/2,.5],count:18,speed:1.6,up:1.4,size:.06,life:.7})}C(Ne);for(const y of x){const te=new Zr().setFromObject(y).getCenter(new K).x<0?0:1;d[te].attach(y)}L("flip"),le.tween(y=>Me.z=Wt(14.8,12.6,y),{duration:1500,ease:s}),await le.tween(y=>{m.material.uniforms.power.value=y*1.5,m.scale.x=1+y*2,I(y*.018),Ue.size=y*(Ce?.05:.025)},{duration:Ce?900:520,ease:s});const ke=Af(he);Pe(u,Math.max(0,ke.length-t),!0);const $e=k(Math.min(t,ke.length));Pe(c,ke.slice(0,t).map((y,te)=>{const Ae=new ln;return Ae.position.set(0,2.3,-.1),Ae.scale.setScalar(.001),{id:te,object:Ae,seat:$e[te],size:$e.length>5?.72:$e.length===1?1.3:.96,row:y}})),await Qi();const P=le.tween(y=>{I(Wt(.018,1,y)),z(y*(Ce?1.5:1.15)),m.material.uniforms.power.value=1.5*Math.max(0,1-y*3),Ue.size=(Ce?.07:.03)*(1-y)},{duration:1500,ease:a});await le.wait(560),p(l).burst(Ne,{from:[0,2.2,0],count:Ce?380:200,speed:4,up:2.6,fall:1.4,size:Ce?.14:.1,life:2.4}),L("tick"),le.tween(y=>Me.z=Wt(12.6,14.8,y),{duration:1100}),await Promise.all([P,...p(c).map((y,te)=>le.tween(Ae=>{const[Ee,ze,Fe]=y.seat;y.object.position.set(Ee*Ae,Wt(2.1,ze,Ae)+Math.sin(Ae*Math.PI)*.35,Wt(-.1,Fe,Ae)),y.object.scale.setScalar(Math.max(.001,y.size*Math.min(1,Ae*1.05)))},{duration:1e3,delay:te*120,ease:Ql}))]),await le.wait(200)}function H(){I(0),z(0),m.material.uniforms.power.value=0,Pe(c,[]),Pe(u,0),D(),C(S)}var ne={play:se,reset:H},j=fT();let fe;var ie=ce(j);Xt(ie,he=>Pe(o,he),()=>p(o));var _e=X(ie,2);{var Se=he=>{var le=jt(),L=Lt(le);gt(L,17,()=>p(c),Oe=>Oe.id,(Oe,Ne)=>{var Ce=lT(),Me=ce(Ce);Oi(Me,{get row(){return p(Ne).row},size:196,tall:1.14}),on(Ce,(Ue,ke)=>p(l).pin?.(Ue,ke),()=>({object:p(Ne).object})),oe(Oe,Ce)}),oe(he,le)};at(_e,he=>{p(l)&&he(Se)})}var O=X(_e,2);{var re=he=>{var le=cT(),L=Lt(le);gt(L,21,()=>p(f).slice(0,p(h)),Ne=>Ne.id,(Ne,Ce)=>{Wd(Ne,()=>p(Ce))}),on(L,Ne=>Xr?.(Ne));var Oe=X(L,2);gt(Oe,21,()=>p(f).slice(p(h)),Ne=>Ne.id,(Ne,Ce)=>{Wd(Ne,()=>p(Ce))}),on(Oe,Ne=>Xr?.(Ne)),oe(he,le)},ge=Re(()=>!Pn());at(O,he=>{p(ge)&&he(re)})}var xe=X(O,2),W=ce(xe);oi(W,{get set(){return e.set}});var V=X(W);ci(V,{});var J=X(xe,2);{var q=he=>{var le=uT(),L=nt(le,!0);Je(Oe=>tt(L,Oe),[()=>Sn(ut("more"),p(u))]),oe(he,le)};at(J,he=>{p(u)>0&&he(q)})}var B=X(J,2),$=ce(B),T=ce($);bi(T,{});var N=X(T);wi(N,{});var Q=X($,2);ai(Q,{size:62,wide:300});var Z=X(Q,2),ee=ce(Z);Ei(ee,{});var pe=X(ee);li(pe,{});var ae=X(B,2),ye=ce(ae);return si(ye,{}),Je(()=>fe=ot(j,1,"gate svelte-ky4l85",null,fe,{won:p(c).length>0})),oe(n,j),Nt(ne)}var dT=De("<div><!></div>"),pT=De('<p class="rest air svelte-18o5rkb"> </p>'),mT=De('<div class="line scroll svelte-18o5rkb"></div>'),vT=De('<div><canvas class="depth"></canvas> <!> <!> <div class="name air svelte-18o5rkb"><!><!><!></div> <!> <div class="pay air svelte-18o5rkb"><!><!></div> <div class="deal air svelte-18o5rkb"><!><!></div> <div class="esc svelte-18o5rkb"><!></div></div>');function gT(n,e){It(e,!0);const t=10,i=1.2,r=i*Math.cos(Math.PI/6),s=oa(.45,0,.55,1);let a=it(void 0),o=it([]),l=it(0),c=it(null),u=it(!1);const f=Re(ri);let h,d,g,x,m,v,M,E,S,R=1,w=0;_a(()=>{const Q=ic(p(a),{fov:28,at:[0,2.7,10.5],look:[0,1.05,0],bright:1.05}),{scene:Z}=Q;S=gr(getComputedStyle(p(a)).getPropertyValue("--accent")||"#0aaffb");const ee=Rn("#273147",{rough:.36,metal:.55}),pe=Rn("#0b0f18",{rough:.42,metal:.7}),ae=Rn("#6d7c99",{rough:.24,metal:1});M=new ds({color:S,toneMapped:!1});const ye=new pa("#ffffff",2.4);ye.position.set(4,7,6);const he=new pa(S,3);he.position.set(-5,3,-5),Z.add(ye,he),h=Gn(Z,[0,.35,0]),d=Gn(h),ct(d,new An(i,i*.86,1.2,6),pe,[0,0,0]),ct(d,new An(i*1.045,i*1.045,.05,6),M,[0,.42,0]),ct(d,new An(i*.95,i*.95,.05,6),M,[0,-.44,0]),ct(d,new An(i*.93,i*.78,.14,6),ae,[0,-.66,0]),ct(d,new An(i*1.1,i*1.06,.17,6),ee,[0,.55,0]),g=ct(d,new An(i*.94,i*.94,.02,6),new ds({color:S,toneMapped:!1}),[0,.642,0]),E=[];for(let le=0;le<6;le++){const L=Gn(d,[0,0,0],[0,(le+.5)*Math.PI/3,0]),Oe=Gn(L,[0,-.02,r*.955],[.12,0,0]);ct(Oe,new un(.86,.62,.14,3,.05),ee,[0,0,.02]),ct(Oe,new un(.42,.1,.06,2,.02),pe,[0,.13,.09]),ct(Oe,new On(.3,.028,.03),M,[0,.13,.115]),ct(Oe,new un(.1,.1,.05,2,.02),ae,[-.31,-.2,.08]),ct(Oe,new un(.1,.1,.05,2,.02),ae,[.31,-.2,.08]);const Ne=Gn(d,[0,0,0],[0,le*Math.PI/3,0]);ct(Ne,new un(.2,1.22,.2,3,.05),ae,[0,-.02,i*.955],[.13,0,0]),ct(Ne,new un(.26,.34,.26,3,.07),ee,[0,-.52,i*.9],[.13,0,0]);const Ce=Gn(L,[0,.645,r*1.06]),Me=new tf,Ue=i*.52;Me.moveTo(-Ue,.02),Me.lineTo(Ue,.02),Me.lineTo(.035,r*1.02),Me.lineTo(-.035,r*1.02);const ke=new Wl(Me,{depth:.13,bevelEnabled:!0,bevelSize:.028,bevelThickness:.03,bevelSegments:3});ke.rotateX(-Math.PI/2),ct(Ce,ke,ee,[0,.03,0]);const $e=new tf;$e.moveTo(-Ue*.56,.16),$e.lineTo(Ue*.56,.16),$e.lineTo(0,r*.72);const P=new Wl($e,{depth:.03,bevelEnabled:!1});P.rotateX(-Math.PI/2),ct(Ce,P,le%2?pe:M,[0,.185,0]),E.push(Ce)}return m=So(S,7,.4),m.position.set(0,.6,-1.4),Z.add(m),x=ct(Z,new An(2.6,i*.8,7,40,1,!0),new Ui({...ws,side:jn,uniforms:{tone:{value:S.clone()},power:{value:0}},vertexShader:"varying float h; varying float edge; void main(){ h = uv.y; vec4 at = modelViewMatrix * vec4(position, 1.0); edge = abs(dot(normalize(normalMatrix * normal), normalize(-at.xyz))); gl_Position = projectionMatrix * at; }",fragmentShader:"varying float h; varying float edge; uniform vec3 tone; uniform float power; void main(){ gl_FragColor = vec4(tone, power * pow(1.0 - h, 1.8) * pow(edge, 2.2) * 0.8); }"}),[0,4.5,0]),v=ct(Z,new ec(.94,1,72),new ds({...ws,color:S,opacity:0,side:jn}),[0,.9,0],[-Math.PI/2,0,0]),Q.each((le,L)=>{h.rotation.y+=le*.32*R,h.position.y=.35+Math.sin(L*1.3)*.05*R,g.material.opacity=1}),Pe(c,Q),()=>Q.drop()});function _(Q){for(const Z of[M,g.material,m.material,v.material])Z.color.copy(Q);x.material.uniforms.tone.value.copy(Q)}function b(Q){w=Q,E.forEach((Z,ee)=>Z.rotation.x=Q*(2.05+ee%2*.16))}function U(Q){const Z=Q>5?[Math.ceil(Q/2),Math.floor(Q/2)]:[Q],ee=Z[0]>4?1.36:1.62;return Z.flatMap((pe,ae)=>Array.from({length:pe},(ye,he)=>[(he-(pe-1)/2)*ee,Z.length>1?2.75-ae*1.55:2.05,2]))}async function C(Q){if(w===0&&p(o).length===0)return;const Z=w;Pe(u,!1),await Q.tween(ee=>{b(Wt(Z,0,ee)),h.position.y=Wt(-.55,.35,ee),x.material.uniforms.power.value*=1-ee;for(const pe of p(o))pe.object.scale.setScalar(Math.max(.001,pe.size*(1-ee)))},{duration:420}),Pe(o,[]),Pe(l,0),_(S)}async function I({results:Q,run:Z,sound:ee}){await C(Z);const pe=Tf(Q),ae=gr(_n(pe.prize)),ye=Wr(pe.prize),{eye:he,shake:le}=p(c),L=ye?5:3;R=0,Z.tween(Ce=>he.z=Wt(10.5,8.6,Ce),{duration:L*330,ease:s});for(let Ce=0;Ce<L;Ce++){const Me=(Ce+1)/L;ee("tick"),await Z.tween(Ue=>{const ke=Math.sin(Ue*Math.PI*4)*(1-Ue);h.rotation.z=ke*.1*Me,h.rotation.x=Math.cos(Ue*Math.PI*5)*(1-Ue)*.05*Me,h.position.y=.35+Math.sin(Ue*Math.PI)*.22*Me,b(Math.abs(ke)*.07*Me),m.material.opacity=.4+Me*.35,M.color.copy(S).lerp(ae,Me*Ue)},{duration:330,ease:Ue=>Ue})}h.rotation.x=h.rotation.z=0,await Z.tween(Ce=>h.scale.set(1+Ce*.07,1-Ce*.17,1+Ce*.07),{duration:170,ease:s}),_(ae),ee("flip");const Oe=Af(Q);Pe(l,Math.max(0,Oe.length-t),!0);const Ne=U(Math.min(t,Oe.length));Pe(o,Oe.slice(0,t).map((Ce,Me)=>{const Ue=new ln;return Ue.position.set(0,.9,0),Ue.scale.setScalar(.001),{id:Me,object:Ue,seat:Ne[Me],size:Ne.length>5?.86:1.1,row:Ce,tone:_n(Ce.prize),big:Wr(Ce.prize)}})),await Qi(),p(c).burst(ae,{from:[0,1,0],count:ye?340:170,speed:ye?6.5:4.5,up:ye?8:6,size:ye?.2:.15,life:1.7}),p(c).burst("#ffffff",{from:[0,1,0],count:60,speed:3,up:9,size:.1,life:1}),le.size=ye?.12:.06,Z.tween(Ce=>le.size=(ye?.12:.06)*(1-Ce),{duration:500}),Z.tween(Ce=>{v.scale.setScalar(1+Ce*7),v.material.opacity=(1-Ce)*.9},{duration:760}),Z.tween(Ce=>{h.scale.set(Wt(1.07,1,Ce),Wt(.83,1,Ce),Wt(1.07,1,Ce)),h.position.y=Wt(.35,-.55,Ce),he.z=Wt(8.6,10.5,Ce),m.material.opacity=Wt(1,.55,Ce),x.material.uniforms.power.value=Wt(ye?1.7:1.1,.5,Ce)},{duration:900}),Z.tween(b,{duration:460}),await Promise.all(p(o).map((Ce,Me)=>Z.tween(Ue=>{const[ke,$e,P]=Ce.seat;Ce.object.position.set(ke*Ue,Wt(.9,$e,Ue)+Math.sin(Ue*Math.PI)*1.5,P*Ue),Ce.object.scale.setScalar(Math.max(.001,Ce.size*Math.min(1,Ue*1.15)))},{duration:1050,delay:Me*95,ease:Ql}))),Pe(u,!0),R=.35,await Z.wait(200)}function z(){b(0),Pe(u,!1),Pe(o,[]),Pe(l,0),R=1,h.position.y=.35,x.material.uniforms.power.value=0,m.material.opacity=.4,_(S)}var D={play:I,reset:z},G=vT();let k;var se=ce(G);Xt(se,Q=>Pe(a,Q),()=>p(a));var H=X(se,2);{var ne=Q=>{var Z=jt(),ee=Lt(Z);gt(ee,17,()=>p(o),pe=>pe.id,(pe,ae)=>{var ye=dT();let he;var le=ce(ye);Oi(le,{get row(){return p(ae).row},size:196,tall:1.14}),on(ye,(L,Oe)=>p(c).pin?.(L,Oe),()=>({object:p(ae).object})),Je(()=>{he=ot(ye,1,"pinned svelte-18o5rkb",null,he,{big:p(ae).big,lit:p(u)}),Et(ye,`--own:${p(ae).tone??""}`)}),oe(pe,ye)}),oe(Q,Z)};at(H,Q=>{p(c)&&Q(ne)})}var j=X(H,2);{var fe=Q=>{var Z=pT(),ee=nt(Z,!0);Je(pe=>tt(ee,pe),[()=>Sn(ut("more"),p(l))]),oe(Q,Z)};at(j,Q=>{p(l)>0&&Q(fe)})}var ie=X(j,2),_e=ce(ie);ci(_e,{});var Se=X(_e);oi(Se,{get set(){return e.set}});var O=X(Se);Ei(O,{});var re=X(ie,2);{var ge=Q=>{var Z=mT();gt(Z,21,()=>p(f),ee=>ee.id,(ee,pe)=>{{let ae=Re(()=>p(pe).gone||!p(pe).chance?p(pe).note:"");Sr(ee,{get prize(){return p(pe).prize},size:122,get amount(){return p(pe).amount},get corner(){return p(pe).chance},get note(){return p(ae)},get gone(){return p(pe).gone},get lock(){return p(pe)}})}}),on(Z,ee=>Xr?.(ee)),oe(Q,Z)},xe=Re(()=>!Pn()&&p(o).length===0);at(re,Q=>{p(xe)&&Q(ge)})}var W=X(re,2),V=ce(W);bi(V,{});var J=X(V);wi(J,{});var q=X(W,2),B=ce(q);li(B,{});var $=X(B);ai($,{size:62,wide:290});var T=X(q,2),N=ce(T);return si(N,{}),Je(()=>k=ot(G,1,"lootbox svelte-18o5rkb",null,k,{won:p(o).length>0})),oe(n,G),Nt(D)}var _T=De("<div><!></div>"),Xd=De("<span><!></span>"),xT=De('<div><div class="top air svelte-4m175e"><!><!></div> <div class="esc svelte-4m175e"><!></div> <div class="band svelte-4m175e"><div class="track svelte-4m175e"></div> <span class="mark svelte-4m175e"></span></div> <div class="shelf svelte-4m175e"><!></div> <div class="deal air svelte-4m175e"><!><!><!><!></div> <div class="say air svelte-4m175e"><!></div></div>');function MT(n,e){It(e,!0);const t=8;let i=it(void 0),r=it(yi(()=>Ch(e.set.prizes,Gr(),co(e.set.prizes,Gr()),{length:t,tail:t}).strip)),s=it(t),a=it(null);const o=Re(ri),l=Re(tr),c=ne=>`translate3d(calc(${-ne} * var(--step)), 0, 0)`;async function u({row:ne,run:j,sound:fe}){Pe(a,null);const ie=p(r).slice(p(s)-t,p(s)+t+1),_e=Ch(e.set.prizes,Gr(),{...ne.prize,count:ne.count,most:void 0},{lead:ie,length:ie.length+40,tail:t});Pe(r,_e.strip),Pe(s,t),await Qi();const Se=p(i).scrollWidth/p(r).length,O=_e.at+(Math.random()-.5)*.7,re=rm(fe);await j.move(p(i),[{transform:c(t)},{transform:c(O)}],{duration:5600,easing:If,onframe:ge=>re(Math.round(-sm(ge).m41/Se))}),await j.move(p(i),[{transform:c(O)},{transform:c(_e.at)}],{duration:300}),Pe(s,_e.at,!0),Pe(a,ne),await j.wait(250)}function f(){Pe(a,null)}var h={play:u,reset:f},d=xT();let g;var x=ce(d),m=ce(x);oi(m,{get set(){return e.set},center:!0});var v=X(m);ci(v,{});var M=X(x,2),E=ce(M);si(E,{});var S=X(M,2),R=ce(S);Et(R,"--at:8"),gt(R,21,()=>p(r),hn,(ne,j,fe)=>{var ie=_T();let _e;var Se=ce(ie);{let O=Re(()=>Ma(p(j),p(j).count,p(j).most)),re=Re(()=>Pn()&&!(p(a)&&fe===p(s)));Sr(Se,{get prize(){return p(j)},size:184,tall:1.14,get amount(){return p(O)},get hidden(){return p(re)},plain:!0})}Je(()=>_e=ot(ie,1,"card svelte-4m175e",null,_e,{on:p(a)&&fe===p(s)})),oe(ne,ie)}),Xt(R,ne=>Pe(i,ne),()=>p(i));var w=X(S,2),_=ce(w);{var b=ne=>{var j=jt(),fe=Lt(j);gt(fe,17,()=>p(l),hn,(ie,_e,Se)=>{var O=Xd(),re=ce(O);Oi(re,{get row(){return p(_e)},size:108}),gs(1,O,()=>Dl,()=>({delay:Se*30})),oe(ie,O)}),oe(ne,j)},U=ne=>{var j=jt(),fe=Lt(j);gt(fe,17,()=>p(o),ie=>ie.id,(ie,_e)=>{var Se=Xd(),O=ce(Se);{let re=Re(()=>p(_e).gone||!p(_e).chance?p(_e).note:"");Sr(O,{get prize(){return p(_e).prize},size:108,get amount(){return p(_e).amount},get corner(){return p(_e).chance},get note(){return p(re)},get gone(){return p(_e).gone},get lock(){return p(_e)}})}gs(1,Se,()=>Dl),oe(ie,Se)}),oe(ne,j)},C=Re(()=>!Pn());at(_,ne=>{p(l).length>1?ne(b):p(C)&&ne(U,1)})}on(w,ne=>xs?.(ne));var I=X(w,2),z=ce(I);Ei(z,{});var D=X(z);bi(D,{});var G=X(D);wi(G,{});var k=X(G);ai(k,{size:52,wide:250});var se=X(I,2),H=ce(se);return li(H,{}),Je(ne=>{g=ot(d,1,"reel svelte-4m175e",null,g,{hit:p(a)}),Et(d,`--tone:${ne??""}`)},[()=>p(a)?_n(p(a).prize):"var(--accent)"]),oe(n,d),Nt(h)}var ST=De('<div class="prize svelte-mnktss"><!> <span class="svelte-mnktss"><b> </b><small class="svelte-mnktss"> </small><em class="svelte-mnktss"> </em></span></div>'),yT=De('<li class="svelte-mnktss"><!><b class="svelte-mnktss"> </b><span class="svelte-mnktss"> </span></li>'),bT=De('<li><!><b> </b><span class="svelte-mnktss"> </span><!></li>'),wT=De('<div class="scratch svelte-mnktss"><div class="ticket svelte-mnktss"><div class="sheet svelte-mnktss"><div><!> <canvas></canvas></div></div> <div class="stub svelte-mnktss"><div class="row svelte-mnktss"><!><!></div> <!> <ul class="scroll svelte-mnktss"><!></ul> <!> <div class="row svelte-mnktss"><!><!></div> <!> <!></div></div></div>');function ET(n,e){It(e,!0);const t=18,i=9,r=.48;let s=it(void 0),a=it(void 0),o=it(null),l=it(!1),c=it(!1),u=null,f=new Set,h=null;const d=Re(()=>p(o)?_s(p(o)):null),g=Re(()=>ri().filter(q=>q.prize.kind!=="nothing")),x=Re(tr);function m(){const q=window.devicePixelRatio||1,B=p(a).width=Math.round(p(a).clientWidth*q),$=p(a).height=Math.round(p(a).clientHeight*q),T=p(a).getContext("2d"),N=T.createLinearGradient(0,0,B,$);for(const[Q,Z]of[[0,"#2c374d"],[.28,"#55647f"],[.5,"#33405a"],[.76,"#62728f"],[1,"#2a3549"]])N.addColorStop(Q,Z);T.globalCompositeOperation="source-over",T.fillStyle=N,T.fillRect(0,0,B,$),T.strokeStyle="rgba(255, 255, 255, 0.07)",T.lineWidth=Math.max(1,$/120);for(let Q=-$;Q<B;Q+=$/9)T.beginPath(),T.moveTo(Q,$),T.lineTo(Q+$,0),T.stroke();T.fillStyle="#e8eef8",T.font=`600 ${Math.round($/11)}px "Bai Jamjuree", "Noto Sans Thai", sans-serif`,T.textAlign="center",T.textBaseline="middle",T.fillText(ut("scratch_hint"),B/2,$/2)}_a(()=>{m(),document.fonts?.ready.then(()=>p(a)&&!p(o)&&m())});function v(q){const B=p(a).getBoundingClientRect();return{x:(q.clientX-B.left)/B.width,y:(q.clientY-B.top)/B.height}}function M(q){if(!p(c))return;const{x:B,y:$}=v(q),T=p(a).getContext("2d"),{width:N,height:Q}=p(a),Z=u??{x:B,y:$};T.globalCompositeOperation="destination-out",T.lineCap="round",T.lineWidth=Q*.24,T.beginPath(),T.moveTo(Z.x*N,Z.y*Q),T.lineTo(B*N+.01,$*Q),T.stroke();const ee=Math.ceil(Math.hypot((B-Z.x)*t,($-Z.y)*i))||1;for(let pe=0;pe<=ee;pe++){const ae=Math.floor((Z.x+(B-Z.x)*pe/ee)*t),ye=Math.floor((Z.y+($-Z.y)*pe/ee)*i);for(const he of[-1,0,1])ae>=0&&ae<t&&ye+he>=0&&ye+he<i&&f.add(ae+(ye+he)*t)}u={x:B,y:$},f.size>=t*i*r&&h.run.release()}async function E({row:q,run:B,sound:$}){h={run:B},p(o)&&await B.move(p(s),[{transform:"translate(0px, 0px) rotate(0deg)",opacity:1},{transform:"translate(-160px, 60px) rotate(-9deg)",opacity:0}],{duration:260}),Pe(o,q),Pe(l,!1),f=new Set,u=null,await Qi(),m(),$("flip"),await B.move(p(s),[{transform:"translate(180px, 40px) rotate(8deg)",opacity:0},{transform:"translate(0px, 0px) rotate(0deg)",opacity:1}],{duration:460}),Pe(c,!0),me.holding=!0,await B.hold(),me.holding=!1,Pe(c,!1),Pe(l,!0),await B.wait(350)}async function S(){Pe(o,null),Pe(l,!1),await Qi(),m()}var R={play:E,reset:S},w=wT();Hn("pointerup",Vi,()=>u=null);var _=ce(w),b=ce(_),U=ce(b);let C;var I=ce(U);{var z=q=>{var B=ST(),$=ce(B);Zn($,{get prize(){return p(o).prize},size:210});var T=X($,2),N=ce(T);let Q;var Z=nt(N,!0),ee=X(N),pe=nt(ee,!0),ae=X(ee),ye=nt(ae,!0);Je(()=>{Q=ot(N,1,"svelte-mnktss",null,Q,{money:p(o).prize.kind==="account"}),tt(Z,p(d).amount||p(d).title),tt(pe,p(d).blank?p(d).title:p(o).prize.label),tt(ye,p(d).rank)}),oe(q,B)};at(I,q=>{p(o)&&q(z)})}var D=X(I,2);let G;Xt(D,q=>Pe(a,q),()=>p(a)),Xt(b,q=>Pe(s,q),()=>p(s));var k=X(b,2),se=ce(k),H=ce(se);oi(H,{get set(){return e.set},about:!1});var ne=X(H);si(ne,{});var j=X(se,2);ci(j,{});var fe=X(j,2),ie=ce(fe);{var _e=q=>{var B=jt(),$=Lt(B);gt($,17,()=>p(x),hn,(T,N)=>{const Q=Re(()=>_s(p(N)));var Z=yT(),ee=ce(Z);Zn(ee,{get prize(){return p(N).prize},size:34});var pe=X(ee),ae=nt(pe,!0),ye=X(pe),he=nt(ye,!0);Je(()=>{Et(Z,`--own:${p(Q).tone??""}`),tt(ae,p(Q).blank?p(Q).title:p(N).prize.label),tt(he,p(N).times>1?`x${p(N).times}`:p(Q).amount)}),oe(T,Z)}),oe(q,B)},Se=q=>{var B=jt(),$=Lt(B);gt($,17,()=>p(g),T=>T.id,(T,N)=>{var Q=bT();let Z;var ee=ce(Q);Zn(ee,{get prize(){return p(N).prize},size:34});var pe=X(ee);let ae;var ye=nt(pe,!0),he=X(pe),le=nt(he,!0),L=X(he);ya(L,{get g(){return p(N)},size:24}),Je(()=>{Et(Q,`--own:${p(N).tone??""}`),Z=ot(Q,1,"svelte-mnktss",null,Z,{gone:p(N).gone}),ae=ot(pe,1,"svelte-mnktss",null,ae,{money:p(N).prize.kind==="account"}),tt(ye,p(N).prize.kind==="account"?p(N).amount:`${p(N).prize.label} ${p(N).amount}`),tt(le,p(N).gone?p(N).note:p(N).chance||p(N).note)}),oe(T,Q)}),oe(q,B)},O=Re(()=>!Pn());at(ie,q=>{p(x).length>1?q(_e):p(O)&&q(Se,1)})}on(fe,q=>Xr?.(q));var re=X(fe,2);Ei(re,{});var ge=X(re,2),xe=ce(ge);bi(xe,{});var W=X(xe);wi(W,{width:176});var V=X(ge,2);li(V,{});var J=X(V,2);return ai(J,{size:54,wide:180}),Je(()=>{C=ot(U,1,"field svelte-mnktss",null,C,{clear:p(l)}),Et(U,`--own:${p(d)?.tone??"transparent"??""}`),G=ot(D,1,"svelte-mnktss",null,G,{ready:p(c)})}),gn("pointerdown",D,M),gn("pointermove",D,q=>q.buttons&&M(q)),oe(n,w),Nt(R)}ii(["pointerdown","pointermove"]);var TT=De('<span><i class="svelte-1v2k81m"></i> <span class="svelte-1v2k81m"><b class="svelte-1v2k81m"> </b><small class="svelte-1v2k81m"> </small></span> <!></span>'),AT=De("<div><!> <b> </b></div>"),RT=De('<div class="drum svelte-1v2k81m"><div class="track svelte-1v2k81m"></div></div>'),CT=De('<span class="svelte-1v2k81m"><small class="svelte-1v2k81m"> </small><b> </b></span> <span class="svelte-1v2k81m"><small class="svelte-1v2k81m"> </small><b> </b></span>',1),PT=De('<div><div class="unit svelte-1v2k81m"><div class="cap svelte-1v2k81m"><!><!><!></div> <div class="pays svelte-1v2k81m"><!></div> <div class="windows svelte-1v2k81m"><!> <span class="payline svelte-1v2k81m"></span> <div class="arm svelte-1v2k81m"><span class="lever svelte-1v2k81m"><i class="svelte-1v2k81m"></i></span><span class="socket svelte-1v2k81m"></span></div></div> <div class="meters svelte-1v2k81m"><!> <span><small class="svelte-1v2k81m"> </small><b class="svelte-1v2k81m"> </b></span></div> <div class="desk svelte-1v2k81m"><!><div class="note svelte-1v2k81m"><!><!></div><!></div></div></div>');function LT(n,e){It(e,!0);const t=yi(()=>e.set.slot?.reels??3),i=yi(()=>e.set.slot?.rows??1),r=()=>co(e.set.prizes,Gr()),s=$=>Array.from({length:$},r);let a=it(Array.from({length:t},()=>s(i))),o=pi([]),l=it(void 0),c=it(null);const u=Re(()=>ri().filter($=>$.prize.kind!=="nothing")),f=Re(tr),h=Re(()=>p(f).length?_s(p(f)[0]):null),d=Re(()=>jp()[0]);async function g({row:$,run:T,sound:N}){Pe(c,null);const Q={...$.prize,count:$.count,most:void 0},ee=k_(e.set.prizes,Q,t).map(pe=>i===3?[r(),pe,r()]:[pe]);Pe(a,p(a).map((pe,ae)=>[...ee[ae],...s(16+ae*8),...pe.slice(0,i)])),T.move(p(l),[{transform:"scaleY(1)"},{transform:"scaleY(-0.72)"},{transform:"scaleY(1)"}],{duration:700}),await Qi(),await Promise.all(o.map(async(pe,ae)=>{await T.move(pe,[{transform:`translate3d(0, calc(${i-p(a)[ae].length} * var(--cell)), 0)`},{transform:"translate3d(0, 0, 0)"}],{duration:1700+ae*620,easing:If}),N("tick")})),Pe(a,ee),$.prize.kind!=="nothing"&&Pe(c,Q),await T.wait(p(c)?650:350)}function x(){Pe(c,null)}var m={play:g,reset:x},v=PT();let M;var E=ce(v),S=ce(E),R=ce(S);oi(R,{get set(){return e.set}});var w=X(R);ci(w,{});var _=X(w);si(_,{});var b=X(S,2),U=ce(b);{var C=$=>{var T=jt(),N=Lt(T);gt(N,17,()=>p(f),hn,(Q,Z)=>{Oi(Q,{get row(){return p(Z)},size:92})}),oe($,T)},I=$=>{var T=jt(),N=Lt(T);gt(N,17,()=>p(u),Q=>Q.id,(Q,Z)=>{var ee=TT();let pe;var ae=ce(ee);gt(ae,21,()=>Array(t),hn,(Ce,Me)=>{Zn(Ce,{get prize(){return p(Z).prize},size:27})});var ye=X(ae,2),he=ce(ye),le=nt(he,!0),L=X(he),Oe=nt(L,!0),Ne=X(ye,2);ya(Ne,{get g(){return p(Z)},size:22}),Je(()=>{pe=ot(ee,1,"pay svelte-1v2k81m",null,pe,{gone:p(Z).gone}),Et(ee,`--own:${p(Z).tone??""}`),tt(le,p(Z).amount||p(Z).prize.label),tt(Oe,p(Z).gone?p(Z).note:p(Z).chance||p(Z).note)}),oe(Q,ee)}),oe($,T)},z=Re(()=>!Pn());at(U,$=>{p(f).length>1?$(C):p(z)&&$(I,1)})}on(b,$=>xs?.($));var D=X(b,2),G=ce(D);gt(G,17,()=>p(a),hn,($,T,N)=>{var Q=RT(),Z=ce(Q);gt(Z,21,()=>p(T),hn,(ee,pe,ae)=>{var ye=AT();let he;var le=ce(ye);{let Ce=Re(()=>i===3?84:150),Me=Re(()=>Pn()&&!_i());Zn(le,{get prize(){return p(pe)},get size(){return p(Ce)},get hidden(){return p(Me)}})}var L=X(le,2);let Oe;var Ne=nt(L,!0);Je(Ce=>{he=ot(ye,1,"cell svelte-1v2k81m",null,he,{line:ae===(i===3?1:0)}),Oe=ot(L,1,"svelte-1v2k81m",null,Oe,{money:p(pe).kind==="account"}),tt(Ne,Ce)},[()=>Pn()&&!_i()?"":Ma(p(pe),p(pe).count,p(pe).most)||(p(pe).kind==="nothing"?"":p(pe).label)]),oe(ee,ye)}),Xt(Z,(ee,pe)=>o[pe]=ee,ee=>o?.[ee],()=>[N]),oe($,Q)});var k=X(G,4),se=ce(k);Xt(se,$=>Pe(l,$),()=>p(l));var H=X(D,2),ne=ce(H);{var j=$=>{var T=CT(),N=Lt(T),Q=ce(N),Z=nt(Q,!0),ee=X(Q);let pe;var ae=nt(ee,!0),ye=X(N,2),he=ce(ye),le=nt(he,!0),L=X(he);let Oe;var Ne=nt(L,!0);Je((Ce,Me,Ue,ke)=>{tt(Z,Ce),pe=ot(ee,1,"svelte-1v2k81m",null,pe,{money:p(d)?.thing.kind==="account",lacking:p(d)?.lacking}),tt(ae,Me),tt(le,Ue),Oe=ot(L,1,"svelte-1v2k81m",null,Oe,{money:p(d)?.thing.kind==="account"}),tt(Ne,ke)},[()=>ut("credit"),()=>p(d)?p(d).held:ut("free"),()=>ut("bet"),()=>p(d)?p(d).amount||p(d).label:ut("free")]),oe($,T)},fe=Re(()=>!Sa());at(ne,$=>{p(fe)&&$(j)})}var ie=X(ne,2);let _e;var Se=ce(ie),O=nt(Se,!0),re=X(Se),ge=nt(re,!0),xe=X(H,2),W=ce(xe);wi(W,{});var V=X(W),J=ce(V);li(J,{});var q=X(J);Ei(q,{});var B=X(V);return ai(B,{size:58,wide:200}),Je(($,T)=>{M=ot(v,1,`slot rows-${i??""}`,"svelte-1v2k81m",M,{hit:p(c)}),Et(v,`--reels:${t??""};--tone:${$??""}`),_e=ot(ie,1,"win svelte-1v2k81m",null,_e,{lit:p(h)&&!p(h).blank}),Et(ie,`--own:${p(h)?.tone??""}`),tt(O,T),tt(ge,p(h)?p(h).blank?p(h).title:p(h).amount||p(h).title:"")},[()=>p(c)?_n(p(c)):"var(--accent)",()=>ut("win")]),oe(n,v),Nt(m)}var IT=De('<div class="tag svelte-16m8ovr"><!></div>'),NT=De('<div class="side left svelte-16m8ovr"></div> <div class="side right svelte-16m8ovr"></div>',1),DT=ft('<g><rect x="193" y="82" width="14" height="250" rx="4" fill="url(#st-wood)"></rect><rect x="193" y="82" width="14" height="34" rx="4" fill="var(--accent)"></rect></g>'),UT=ft('<rect x="193" width="14" height="230" rx="4" fill="url(#st-wood)"></rect><rect x="193" width="14" height="22" rx="4" fill="#2a3448"></rect>',1),FT=ft("<g><!></g>"),OT=De('<small class="svelte-16m8ovr"> </small>'),zT=De('<section><!> <h2 class="svelte-16m8ovr"> </h2> <b> </b> <!></section>'),BT=De('<p class="svelte-16m8ovr"> </p>'),kT=De('<div><!> <div class="title air svelte-16m8ovr"><!><!></div> <svg viewBox="0 0 400 480" aria-hidden="true" class="svelte-16m8ovr"><defs><linearGradient id="st-cup" x1="0" x2="1"><stop offset="0" stop-color="#0a0d14"></stop><stop offset="0.26" stop-color="#36435e"></stop><stop offset="0.6" stop-color="#1a2131"></stop><stop offset="1" stop-color="#07090e"></stop></linearGradient><linearGradient id="st-edge" x1="0" x2="1"><stop offset="0" stop-color="#033450"></stop><stop offset="0.3" stop-color="#8fdcff"></stop><stop offset="0.6" stop-color="#0aaffb"></stop><stop offset="1" stop-color="#02283e"></stop></linearGradient><linearGradient id="st-wood" x1="0" x2="1"><stop offset="0" stop-color="#77839b"></stop><stop offset="0.45" stop-color="#e6ebf4"></stop><stop offset="1" stop-color="#6b768d"></stop></linearGradient></defs><g class="cup svelte-16m8ovr"><ellipse cx="200" cy="236" rx="74" ry="15" fill="#04060a"></ellipse><!><path d="M126 236c0 9 33 16 74 16s74-7 74-16l-8 208c0 11-29 19-66 19s-66-8-66-19z" fill="url(#st-cup)"></path><path d="M126 236c0 9 33 16 74 16s74-7 74-16l-.4 7c-3 9-34 15-73.600 15s-70.600-6-73.600-15z" fill="url(#st-edge)"></path><path d="M133.300 420c8 8 34 14 66.700 14s58.700-6 66.700-14l-.3 6c-8 8-34 14-66.400 14s-58.400-6-66.400-14z" fill="url(#st-edge)"></path></g></svg> <div class="hang svelte-16m8ovr"><div class="slip svelte-16m8ovr"><!> <!></div></div> <div class="give air svelte-16m8ovr"><!><!><!></div> <div class="keys air svelte-16m8ovr"><!><!></div> <div class="esc svelte-16m8ovr"><!></div></div>');function GT(n,e){It(e,!0);const t=(xe,W=ms,V=ms)=>{var J=IT(),q=ce(J);{let B=Re(()=>W().gone||!W().chance?W().note:"");Sr(q,{get prize(){return W().prize},size:150,tall:1.16,get amount(){return W().amount},get corner(){return W().chance},get note(){return p(B)},get gone(){return W().gone},get lock(){return W()}})}Je(()=>Et(J,`--drop:${s[V()%s.length]??""};--wait:${V()*45}ms;--sway:${4+V()%3}s`)),oe(xe,J)},i=[-15,-11,-7.5,-4,-.5,3,6.5,10.5,14.5],r=[18,4,26,10,0,22,8,28,14],s=[26,84,8,62,40,96,18];let a=it(void 0),o=it(void 0),l=it(void 0),c=it(null);const u=Re(ri),f=Re(()=>Math.ceil(p(u).length/2)),h=Re(tr),d=Re(()=>p(h).length>1?p(h).slice(0,3):p(c)?[p(c)]:[]),g=Re(()=>p(h).length>3?p(h).slice(3):[]);async function x({row:xe,run:W,sound:V}){p(c)&&await W.move(p(l),[{opacity:1,transform:"translateY(0px)"},{opacity:0,transform:"translateY(-60px)"}],{duration:220}),Pe(c,null),p(o).style.transform="",p(o).style.opacity="1";for(let J=0;J<3;J++)V("tick"),await W.move(p(a),[{transform:"rotate(0deg)"},{transform:"rotate(-10deg)"},{transform:"rotate(9deg)"},{transform:"rotate(0deg)"}],{duration:520,easing:im});await W.move(p(o),[{transform:"translateY(0px)"},{transform:"translateY(-150px)"}],{duration:560}),V("flip"),Pe(c,xe),await Promise.all([W.move(p(o),[{transform:"translateY(-150px)",opacity:1},{transform:"translateY(-260px)",opacity:0}],{duration:320}),W.move(p(l),[{opacity:1,transform:"translateY(-105%)"},{opacity:1,transform:"translateY(0px)"}],{duration:900})])}async function m(){Pe(c,null),p(l).style.opacity="0",p(o).style.transform="",p(o).style.opacity="1"}var v={play:x,reset:m},M=kT();let E;var S=ce(M);{var R=xe=>{var W=NT(),V=Lt(W);gt(V,23,()=>p(u).slice(0,p(f)),q=>q.id,(q,B,$)=>{t(q,()=>p(B),()=>p($))}),on(V,q=>xs?.(q));var J=X(V,2);gt(J,23,()=>p(u).slice(p(f)),q=>q.id,(q,B,$)=>{t(q,()=>p(B),()=>p($)+3)}),on(J,q=>xs?.(q)),oe(xe,W)},w=Re(()=>!Pn());at(S,xe=>{p(w)&&xe(R)})}var _=X(S,2),b=ce(_);oi(b,{get set(){return e.set},center:!0});var U=X(b);ci(U,{});var C=X(_,2),I=X(ce(C)),z=X(ce(I));gt(z,17,()=>i,hn,(xe,W,V)=>{var J=FT(),q=ce(J);{var B=T=>{var N=DT();Xt(N,Q=>Pe(o,Q),()=>p(o)),oe(T,N)},$=T=>{var N=UT(),Q=Lt(N),Z=X(Q);Je(()=>{Yt(Q,"y",96+r[V]),Yt(Z,"y",96+r[V])}),oe(T,N)};at(q,T=>{V===4?T(B):T($,-1)})}Je(()=>Yt(J,"transform",`rotate(${p(W)??""} 200 440)`)),oe(xe,J)}),Xt(I,xe=>Pe(a,xe),()=>p(a));var D=X(C,2),G=ce(D),k=ce(G);gt(k,17,()=>p(d),hn,(xe,W)=>{const V=Re(()=>_s(p(W)));var J=zT();let q;var B=ce(J);{var $=ye=>{{let he=Re(()=>p(d).length>1?88:190);Zn(ye,{get prize(){return p(W).prize},get size(){return p(he)}})}};at(B,ye=>{p(V).blank||ye($)})}var T=X(B,2),N=nt(T,!0),Q=X(T,2);let Z;var ee=nt(Q,!0),pe=X(Q,2);{var ae=ye=>{var he=OT(),le=nt(he,!0);Je(()=>tt(le,p(V).rank)),oe(ye,he)};at(pe,ye=>{p(d).length===1&&ye(ae)})}Je(()=>{Et(J,`--own:${p(V).tone??""}`),q=ot(J,1,"svelte-16m8ovr",null,q,{tight:p(d).length>1}),tt(N,p(V).blank?p(W).prize.label:p(V).title),Z=ot(Q,1,"svelte-16m8ovr",null,Z,{money:p(W).prize.kind==="account"}),tt(ee,p(V).blank?p(V).title:p(V).amount)}),oe(xe,J)});var se=X(k,2);{var H=xe=>{var W=BT(),V=nt(W,!0);Je(J=>tt(V,J),[()=>p(g).map(J=>{const q=_s(J);return`${q.title} ${q.amount}`}).join(", ")]),oe(xe,W)};at(se,xe=>{p(g).length&&xe(H)})}Xt(G,xe=>Pe(l,xe),()=>p(l));var ne=X(D,2),j=ce(ne);Ei(j,{});var fe=X(j);bi(fe,{});var ie=X(fe);wi(ie,{});var _e=X(ne,2),Se=ce(_e);ai(Se,{size:58,wide:170});var O=X(Se);li(O,{});var re=X(_e,2),ge=ce(re);return si(ge,{}),Je(()=>E=ot(M,1,"sticks svelte-16m8ovr",null,E,{read:!!p(c)})),oe(n,M),Nt(v)}var HT=ft('<g><path></path><path class="lit svelte-1jl7njn"></path><path fill="var(--own)"></path></g>'),VT=ft('<line y1="-20" y2="-100" stroke="rgba(255,255,255,0.13)" stroke-width="0.2"></line>'),WT=De('<small class="svelte-1jl7njn"> </small>'),XT=De("<b> </b> <!> <!>",1),qT=De("<div><!> <!></div>"),YT=De('<div class="loot svelte-1jl7njn"></div>'),ZT=De('<div><span class="glow svelte-1jl7njn"></span> <div class="round svelte-1jl7njn"><div class="disc svelte-1jl7njn"><svg viewBox="-100 -100 200 200" aria-hidden="true" class="svelte-1jl7njn"><!><!></svg> <!></div></div> <span class="pin svelte-1jl7njn"></span> <div class="hub glass svelte-1jl7njn"><!><!><!></div> <div class="top air svelte-1jl7njn"><!><!></div> <div class="esc svelte-1jl7njn"><!></div> <div class="count air svelte-1jl7njn"><!><!></div> <!></div>');function JT(n,e){It(e,!0);const t=Re(()=>G_(e.set.prizes,10)),i=Re(()=>360/p(t).length),r=Re(()=>Math.max(44,Math.min(104,Math.PI*2*560/p(t).length-34))),s=Re(Gr),a=Re(()=>new Map(ri().map(O=>[O.prize.id,O]))),o=Re(()=>Pn()&&!_i()),l=Re(tr);let c=it(void 0),u=it(void 0),f=0,h=it(-1);function d(O,re=0,ge=100){const xe=(q,B)=>`${(B*Math.sin(q*Math.PI/180)).toFixed(3)} ${(-B*Math.cos(q*Math.PI/180)).toFixed(3)}`,W=O*p(i),V=W+p(i),J=p(i)>180?1:0;return`M${xe(W,re)}L${xe(W,ge)}A${ge} ${ge} 0 ${J} 1 ${xe(V,ge)}L${xe(V,re)}A${re} ${re} 0 ${J} 0 ${xe(W,re)}z`}async function g({row:O,run:re,sound:ge}){Pe(h,-1);const xe=p(t).map((B,$)=>B.id===O.top?$:-1).filter(B=>B>=0),W=xe[Math.floor(Math.random()*xe.length)]??0,V=-(W+.5)*p(i)+(Math.random()-.5)*p(i)*.7,J=f+360*6+((V-f)%360+360)%360,q=rm(B=>{ge(B),p(u)?.animate([{transform:"rotate(-13deg)"},{transform:"rotate(0deg)"}],{duration:130,easing:"ease-out"})});await re.move(p(c),[{transform:`rotate(${f}deg)`},{transform:`rotate(${J}deg)`}],{duration:6400,easing:If,onframe:B=>{const $=sm(B);q(Math.floor((Math.atan2($.b,$.a)*180/Math.PI+360)/p(i)))}}),f=J%360,p(c).style.transform=`rotate(${f}deg)`,Pe(h,W,!0),await re.wait(700)}function x(){Pe(h,-1)}var m={play:g,reset:x},v=ZT();let M;var E=X(ce(v),2),S=ce(E),R=ce(S),w=ce(R);gt(w,17,()=>p(t),hn,(O,re,ge)=>{var xe=HT();let W;var V=ce(xe);Yt(V,"fill",ge%2?"#0c1018":"#151b29");var J=X(V),q=X(J);Je((B,$,T,N)=>{W=ot(xe,0,"part svelte-1jl7njn",null,W,{on:ge===p(h)}),Et(xe,`--own:${B??""}`),Yt(V,"d",$),Yt(J,"d",T),Yt(q,"d",N)},[()=>p(o)?"#39445b":_n(p(re)),()=>d(ge,20,97.4),()=>d(ge,20,97.4),()=>d(ge,97.4,100)]),oe(O,xe)});var _=X(w);gt(_,17,()=>p(t),hn,(O,re,ge)=>{var xe=VT();Je(()=>Yt(xe,"transform",`rotate(${ge*p(i)})`)),oe(O,xe)});var b=X(R,2);gt(b,17,()=>p(t),hn,(O,re,ge)=>{var xe=qT();let W;var V=ce(xe);Zn(V,{get prize(){return p(re)},get size(){return p(r)},get hidden(){return p(o)}});var J=X(V,2);{var q=B=>{var $=XT(),T=Lt($);let N;var Q=nt(T,!0),Z=X(T,2);{var ee=le=>{var L=WT(),Oe=nt(L,!0);Je(Ne=>tt(Oe,Ne),[()=>Jp(p(s).get(p(re).id))]),oe(le,L)},pe=Re(()=>!e.set.hideChances&&p(s).has(p(re).id));at(Z,le=>{p(pe)&&le(ee)})}var ae=X(Z,2);{var ye=le=>{{let L=Re(()=>p(a).get(p(re).id));ya(le,{get g(){return p(L)}})}},he=Re(()=>p(a).get(p(re).id));at(ae,le=>{p(he)&&le(ye)})}Je(le=>{N=ot(T,1,"svelte-1jl7njn",null,N,{money:p(re).kind==="account"}),tt(Q,le)},[()=>Ma(p(re),p(re).count,p(re).most)||p(re).label]),oe(B,$)};at(J,B=>{p(o)||B(q)})}Je(()=>{W=ot(xe,1,"spoke svelte-1jl7njn",null,W,{on:ge===p(h)}),Et(xe,`transform:rotate(${(ge+.5)*p(i)}deg)`)}),oe(O,xe)}),Xt(S,O=>Pe(c,O),()=>p(c));var U=X(E,2);Xt(U,O=>Pe(u,O),()=>p(u));var C=X(U,2),I=ce(C);bi(I,{size:34});var z=X(I);ai(z,{size:56,wide:150});var D=X(z);li(D,{});var G=X(C,2),k=ce(G);oi(k,{get set(){return e.set},center:!0});var se=X(k);ci(se,{});var H=X(G,2),ne=ce(H);si(ne,{});var j=X(H,2),fe=ce(j);wi(fe,{});var ie=X(fe);Ei(ie,{});var _e=X(j,2);{var Se=O=>{var re=YT();gt(re,21,()=>p(l).slice(0,7),hn,(ge,xe)=>{{let W=Re(()=>p(l).length>4?132:176);Oi(ge,{get row(){return p(xe)},get size(){return p(W)}})}}),gs(3,re,()=>Lf),oe(O,re)};at(_e,O=>{p(l).length>0&&!(p(l).length===1&&p(l)[0].prize.kind==="nothing")&&O(Se)})}return Je(O=>{M=ot(v,1,"wheel svelte-1jl7njn",null,M,{hit:p(h)>=0,told:p(l).length>0}),Et(v,`--size:${p(r)??""};--tone:${O??""}`)},[()=>p(h)>=0?_n(p(t)[p(h)]):"var(--accent)"]),oe(n,v),Nt(m)}let Ha=null;function KT(){if(Ha!==null)return Ha;try{const n=document.createElement("canvas").getContext("webgl2");Ha=!!n,n?.getExtension("WEBGL_lose_context")?.loseContext()}catch{Ha=!1}return Ha}const hl={accent:"--accent",success:"--ok",warning:"--warn",danger:"--red",text:"--text",panel:"--glass-panel",window:"--frame",backdrop:"--scrim"};function $T(n){const e=document.createElement("span");e.style.color=n,document.body.appendChild(e);const t=getComputedStyle(e).color.match(/[\d.]+/g);return e.remove(),t?t.slice(0,3).join(", "):null}function QT(n){if(!n||typeof n!="object")return;const e=document.documentElement.style;for(const i of["--ui-scale","--accent-rgb","--red-rgb",...Object.values(hl)])e.removeProperty(i);const t=Number(n.scale);t>0&&e.setProperty("--ui-scale",String(Math.min(2,Math.max(.5,t))));for(const[i,r]of Object.entries(n.colors||{}))if(!(!hl[i]||typeof r!="string"||!CSS.supports("color",r))&&(e.setProperty(hl[i],r),i==="accent"||i==="danger")){const s=$T(r);s&&e.setProperty(`${hl[i]}-rgb`,s)}}var jT=De("<div><!></div>"),eA=De('<button type="button"> </button>'),tA=De('<div class="devbar"><!> <button type="button">text</button></div>'),nA=De("<!> <!>",1);function iA(n,e){It(e,!0);const t={reel:MT,slot:LT,capsule:GE,wheel:JT,cards:jE,scratch:ET,sticks:GT,board:Nx,box:Ph,choose:iT,lootbox:gT,gate:hT,coin:oT},i=["lootbox","gate","coin","capsule"];let r=it(void 0),s=it(void 0),a=it(0),o=null,l=0,c=0,u=null;const f=Re(()=>me.set),h=Re(()=>(!i.includes(p(f)?.style)||KT())&&t[p(f)?.style]||Ph),d=ie=>Ar("sound",{name:ie});Yn(()=>{if(!me.shown)return;uu();const ie=setInterval(uu,1e3);return()=>clearInterval(ie)});async function g(){clearTimeout(c),me.closing=!1,me.shown=!0,await Qi(),p(s)?.offsetWidth,me.visible=!0}function x(ie=!0,_e=""){!me.shown||me.closing||(ie&&Ar("close",{why:_e}),l+=1,o?.skip(),clearTimeout(c),me.closing=!0,me.visible=!1,c=setTimeout(()=>{me.closing=!1,me.shown=!1},150))}let m=0,v=0,M=0,E=!1;function S(){m=performance.now(),E||Y_()}Yn(()=>{const ie=Number(me.idle)||1/0,_e=Number(me.time)||1/0;if(Math.min(ie,_e)===1/0||!me.visible)return;if(yn()&&!me.holding){const O=performance.now();return()=>M+=performance.now()-O}m=performance.now();const Se=setInterval(()=>{const O=performance.now(),re=Math.ceil(ie-(O-m)/1e3),ge=Math.ceil(_e-(O-v-M)/1e3),xe=Math.min(re,ge);E=ge<=Math.min(10,_e/2),xe<=0?x(!0,ge<=0?"time":"idle"):(E||re<=Math.min(10,ie/2))&&q_(xe)},500);return()=>clearInterval(Se)});function R(ie){const _e=!me.shown||me.closing;l+=1,o?.skip(),QT(ie.look),W_(ie),Vn.count=1,Pe(a,p(a)+1),E=!1,_e&&(v=performance.now(),M=0,d("open")),g()}async function w(){if(yn())return;me.phase="asking",me.message=null;const ie={count:Vn.count,picks:[...me.picks]};if(!us)return setTimeout(()=>I(L_(u,ie.count,ie.picks,u.rank)),80);!(await Ar("open",ie))?.ok&&me.phase==="asking"&&(me.phase="rest")}async function _(ie){const _e=nn(ie.results),Se=Tf(_e);if(!me.shown||!Se)return Ar("seen");await Qi();const O=++l;o?.skip(),o=Dx(me.options.speed),me.results=_e,me.phase="playing",me.message=null;const re=["reel","slot","capsule","wheel","scratch","sticks","coin"].includes(p(f).style);for(const ge of re&&me.options.each?_e:[Se])if(await p(r)?.play({row:ge,results:_e,run:o,sound:d}),O!==l)return;me.holding=!1,u&&(u.state=ie.state),$p(ie.state),me.phase="won",d(Se.prize.kind==="nothing"?"nothing":Wr(Se.prize)?"rare":"won"),Ar("seen")}function b(){if(me.options.showOnly)return x();me.phase="rest",me.results=[],me.picks=[],me.message=null,p(r)?.reset?.()}function U(ie){yn()||(me.state.lock=ie,Ar("lock",{id:ie}))}function C(ie){yn()||(us?Ar("tab",{index:ie}):G(ie===2?"crown":"capsule"))}Object.assign(ur,{buy:w,skip:()=>o?.skip(),release:()=>o?.release(),done:b,take:()=>Ar("take"),lock:U,tab:C,close:()=>x()});function I(ie){switch(ie.action){case"open":return R(ie);case"close":return x(!1);case"drawn":return _(ie);case"held":return void(me.held=ie.held);case"waiting":return void(me.state.waiting=ie.count);case"refused":return void(me.phase==="asking"&&(me.phase="rest"));case"text":return X_(ie.text,ie.kind)}}Yn(()=>E_(I));function z(ie){ie.key==="Escape"&&me.shown&&x()}const D=new URLSearchParams(location.search);function G(ie){u=P_(ie),u.rank=Number(D.get("rank"))||0,D.get("speed")&&(u.options.speed=Number(D.get("speed"))),D.has("pics")&&(u.images=u.vehicles=D.get("pics")),D.has("hide")&&(u.set.hidePrizes=!0),D.has("only")&&(u.options.showOnly=!0),D.has("each")&&(u.options.each=!0),R(u)}us||(G(D.get("set")||"reel"),D.has("play")&&setTimeout(()=>{Vn.count=Math.max(1,Number(D.get("play"))),p(f).kind==="pick"&&(me.picks=[3]),w()},500));var k=nA();Hn("keydown",Vi,z),Hn("keydown",Vi,S,!0),Hn("pointermove",Vi,S),Hn("pointerdown",Vi,S),Hn("wheel",Vi,S);var se=Lt(k);{var H=ie=>{var _e=jt(),Se=Lt(_e);bf(Se,()=>p(a),O=>{var re=jT();let ge;var xe=ce(re);vg(xe,()=>p(h),(W,V)=>{Xt(V(W,{get set(){return p(f)}}),J=>Pe(r,J,!0),()=>p(r))}),Xt(re,W=>Pe(s,W),()=>p(s)),Je(()=>ge=ot(re,1,`world w-${p(f).style??""} ${p(f).theme?`theme-${p(f).theme}`:""}`,null,ge,{"is-open":me.visible,"is-closing":me.closing})),gs(1,re,()=>Dl),oe(O,re)}),oe(ie,_e)};at(se,ie=>{me.shown&&p(f)&&ie(H)})}var ne=X(se,2);{var j=ie=>{var _e=tA(),Se=ce(_e);gt(Se,16,()=>C_,re=>re,(re,ge)=>{var xe=eA(),W=nt(xe,!0);Je(()=>tt(W,ge)),gn("click",xe,()=>G(ge)),oe(re,xe)});var O=X(Se,2);gn("click",O,()=>I({action:"text",text:"You need $200 more in Cash",kind:"error"})),oe(ie,_e)},fe=Re(()=>!us&&!D.has("bare"));at(ne,ie=>{p(fe)&&ie(j)})}oe(n,k),Nt()}ii(["click"]);sg(iA,{target:document.getElementById("app")});
