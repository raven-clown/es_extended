(function(){const e=document.createElement("link").relList;if(e&&e.supports&&e.supports("modulepreload"))return;for(const r of document.querySelectorAll('link[rel="modulepreload"]'))i(r);new MutationObserver(r=>{for(const s of r)if(s.type==="childList")for(const a of s.addedNodes)a.tagName==="LINK"&&a.rel==="modulepreload"&&i(a)}).observe(document,{childList:!0,subtree:!0});function t(r){const s={};return r.integrity&&(s.integrity=r.integrity),r.referrerPolicy&&(s.referrerPolicy=r.referrerPolicy),r.crossOrigin==="use-credentials"?s.credentials="include":r.crossOrigin==="anonymous"?s.credentials="omit":s.credentials="same-origin",s}function i(r){if(r.ep)return;r.ep=!0;const s=t(r);fetch(r.href,s)}})();const Jd=!1;var Kd=Array.isArray,yv=Array.prototype.indexOf,va=Array.prototype.includes,Jl=Array.from,$d=Object.defineProperty,Fr=Object.getOwnPropertyDescriptor,Qd=Object.getOwnPropertyDescriptors,bv=Object.prototype,wv=Array.prototype,uf=Object.getPrototypeOf,dh=Object.isExtensible;function Ev(n){return typeof n=="function"}const _s=()=>{};function Tv(n){return n()}function Kc(n){for(var e=0;e<n.length;e++)n[e]()}function Av(){var n,e,t=new Promise((i,r)=>{n=i,e=r});return{promise:t,resolve:n,reject:e}}const At=2,xs=4,Kl=8,Rv=1<<24,Si=16,qn=32,_i=64,jd=128,ff=256,Mn=512,xi=1024,vn=2048,mi=4096,Rn=8192,hn=16384,Mr=32768,io=1<<25,Vr=65536,Al=1<<17,Cv=1<<18,Eo=1<<19,On=1<<25,ra=1<<21,zr=1<<22,ri=1<<23,Pv=1<<27,yi=1<<26,ps=Symbol("$state"),ep=Symbol("component"),Lv=Symbol("legacy props"),tp=Symbol("attributes"),$c=Symbol("class"),Qc=Symbol("style"),jc=Symbol("text"),cA=Symbol("hmr anchor"),Iv=1,Nv=2,np=4,Dv=8,Uv=16,Fv=1,Ov=2,zv=4,Bv=8,kv=16,Gv=1,Hv=2,Vv=4,ip=1,rp={},Un=Symbol("uninitialized"),Wv="http://www.w3.org/1999/xhtml";function Xv(){console.warn("https://svelte.dev/e/derived_inert")}function qv(){console.warn("https://svelte.dev/e/svelte_boundary_reset_noop")}function sp(n){return n===this.v}function ap(n,e){return n!=n?e==e:n!==e||n!==null&&typeof n=="object"||typeof n=="function"}function op(n){return!ap(n,this.v)}function Yv(n){throw new Error("https://svelte.dev/e/lifecycle_outside_component")}function Zv(n,e,t){throw new Error("https://svelte.dev/e/each_key_duplicate")}function Jv(n){throw new Error("https://svelte.dev/e/effect_in_teardown")}function Kv(){throw new Error("https://svelte.dev/e/effect_in_unowned_derived")}function $v(n){throw new Error("https://svelte.dev/e/effect_orphan")}function Qv(){throw new Error("https://svelte.dev/e/effect_update_depth_exceeded")}function lp(){throw new Error("https://svelte.dev/e/invalid_bundler_config")}function jv(n){throw new Error("https://svelte.dev/e/props_invalid_value")}function e0(){throw new Error("https://svelte.dev/e/state_descriptors_fixed")}function t0(){throw new Error("https://svelte.dev/e/state_prototype_fixed")}function n0(){throw new Error("https://svelte.dev/e/state_unsafe_mutation")}function i0(){throw new Error("https://svelte.dev/e/svelte_boundary_reset_onerror")}let cp=!1,ga=!1,r0=!1,hf=!1;function s0(){ga=!0}let us=[];function up(){var n=us;us=[],Kc(n)}function ro(n){if(us.length===0&&!Qa){var e=us;queueMicrotask(()=>{e===us&&up()})}us.push(n)}function a0(){for(;us.length>0;)up()}const o0=-7169;function Gn(n,e){n.f=n.f&o0|e}function To(n){(n.f&Mn)!==0||n.edges===null?Gn(n,xi):Gn(n,mi)}let Kt=null;function Rl(n){Kt=n}function It(n,e=!1,t){Kt={p:Kt,i:!1,c:null,e:null,s:n,x:null,r:Ut,l:ga&&!e?{s:null,u:null,$:[]}:null}}function Nt(n){var e=Kt,t=e.e;if(t!==null){e.e=null;for(var i of t)wp(i)}return n!==void 0&&(e.x=n),e.i=!0,Kt=e.p,df(n)}function df(n={}){return $d(n,ep,{value:!0}),n}function _a(){return!ga||Kt!==null&&Kt.l===null}let fp=null;function l0(n,e,t,i){var r=e.map(_a()?sa:pf);{i(r);return}}function c0(n){for(;n.merged!==null;)n=n.merged;return n}function sa(n){var e=At|vn;return Ut!==null&&(Ut.f|=Eo),{ctx:Kt,deps:null,dv:null,edges:null,effects:null,equals:sp,f:e,fn:n,reactions:null,rv:0,v:Un,wv:0,parent:Ut,ac:null}}const ph=Symbol("obsolete");function Ee(n){const e=sa(n);return Np(e),e}function pf(n){const e=sa(n);return e.equals=op,e}function u0(n){var e=n.effects;if(e!==null){n.effects=null;for(var t=0;t<e.length;t+=1)Oi(e[t])}}function $l(n){var e=Ut,t=n.parent;if(!Ar&&t!==null&&n.v!==Un&&(t.f&(hn|Rn))!==0)return Xv(),To(n),n.v;Wr(t);try{return u0(n),Op(n)}finally{Wr(e)}}function so(n){var e=n;if(wf(e)){var t=Yn?.records,i=t?.get(e);i!==void 0&&Dl(i.deps,i.dv)?(t.delete(e),kp(e,i)):$l(e)}}function Cl(n){var e=fs,t=e.get(n);if(t!==void 0||Mi!==null&&(n.f&Mn)===0&&(t=W0(n),t!==void 0))return t;var i=lo,r=Yn,s=kt.get(n),a=s??n,o=s===void 0?(n.f&yi)!==0:s.assigned,l=r.get_record(n);return o&&!bf((l??n).deps,a.wv)?t=a:l!==void 0&&Dl(l.deps,l.dv)?t=l:s===void 0&&!o&&n.dv!==null&&Dl(n.deps,n.dv)?t=n:($l(n),t=r.records?.get(n)??n),(n.f&Mn)!==0?e.set(n,t):Mi!==null&&X0(n,t,i),t}function f0(n){if(n.effects!==null)for(const e of n.effects)(e.teardown||(e.f&Pv)!==0)&&(e.teardown?.(),e.fn!==null&&(e.teardown=_s),Ef(e),_f(e))}function hp(n){if(n.effects!==null)for(const e of n.effects)e.teardown&&e.fn!==null&&co(e)}let kr=null,Rs=null,on=null,Lo=null,tn=null;function eu(n){tn=n}function Pl(n){var e=tn={reverted_values:new Map(tn?.reverted_values),derived_cache:new Map,parent:tn};for(const[t,i]of n??[])e.reverted_values.set(t,i);return e}function dp(n){for(var e=tn;e!==null;e=e.parent)e.reverted_values.delete(n),e.derived_cache.clear()}let kt=null,fs=null,Yn=null,tu=null;var cc=new Set;let Qa=!1,ja=null,vl=null;var mh=0,ns=null,uc=0;let h0=1,fc=null,vh=0;const nu=[],Ll=[];function d0(n){for(let e=Ll.length-1;e>=0;e--)n.wv>=Ll[e]&&nu[e].push(n)}class Ki{id=h0++;started=!1;linked=!0;prev=null;next=null;async_deriveds=new Map;current=new Map;previous=new Map;records=null;folded=[];#n=null;#o=null;#e=new Map;#i=[];#r=null;#s=new Map;#t=[];#a=new Set;#c=new Set;is_fork=!1;merged=null;merge_requests=new Set;#E=!1;#u=!1;constructor(){Rs===null?kr=Rs=this:(Rs.next=this,this.prev=Rs),Rs=this}#p(){return!1}#h(e){return this.#a.has(e)||(e.f&On)!==0&&!this.#c.has(e)}is_skipped(e){for(var t=e;t!==null;t=t.parent)if(this.#h(t))return!0;return!1}is_blocked_by(e,t=null){return!1}is_boundary_ready(e){return!0}skip_effect(e){this.#a.add(e),this.#c.delete(e)}unskip_effect(e){(this.#a.delete(e)||!this.#c.has(e)&&((e.f&On)!==0||this.folded.some(t=>t.#a.has(e))))&&this.revalidate_branch(e),this.#c.add(e)}get has_skipped_branches(){return this.#a.size>0}unskip_new_effect(e){this.#c.add(e)}revalidate_branch(e){for(var t=e.first;t!==null;t=t.next){var i=t.f;(i&(hn|Rn))===0&&!this.#h(t)&&((i&(qn|_i|Al))===0&&t.fn!==null&&this.schedule(t,mi),this.revalidate_branch(t))}}#m(e){var t=[];for(const a of this.#t)if(!((a.f&(hn|Rn))!==0||(a.f&(vn|mi))===0)){for(var i=a,r=!1;i.parent!==null;){i=i.parent;var s=i.f;if((s&(_i|qn))!==0){if(i.wv===e){r=!0;break}i.wv=e}}r||t.push(i)}return this.#t=[],t}#f(){for(var e=this;e!==null;)e=e.#M()}#M(){if(on=Lo=this,this.#i.length>0){for(const M of this.#i){var e=this.#e.get(M)??0;e<=1?this.#e.delete(M):this.#e.set(M,e-1)}this.#i.length=0}if(tn?.derived_cache.clear(),this.started=!0,fc=this.id,this.#s.size>0){for(const[M,w]of this.#s)this.#x(M,w);this.#s.clear()}this.activate();for(var t=ja=[],i=[],r=vl=[],s=vh+1;this.#t.length>0;){mh++>1e3&&(this.#d(),g0());var a=++vh,o=this.#m(a);nu.push(o),Ll.push(a);try{for(let M=0;M<o.length;M++){var l=o[M];(l.f&hn)===0&&this.#g(l,t,i,a)}}catch(M){const w=this.#p();if(w)this.#l(i),this.#l(t),this.#l(this.#t),this.#l(r);else{for(const S of this.#t)Gn(S,xi);for(const S of r)Gn(S,xi)}this.#t=[];for(const S of o)iu(S,0);throw w||this.discard(),M}finally{nu.pop(),Ll.pop()}if(this.#t.length>0){for(const M of i)this.#t.push(M);for(const M of t)this.#t.push(M);i.length=0,t.length=0}}if(on=null,r.length>0){var c=Ki.ensure();for(const M of r)(M.f&xi)===0&&c.schedule(M,mi)}if(ja=null,vl=null,this.merge_requests.size>0){const M=Array.from(this.merge_requests,c0).filter(w=>w!==this&&w.linked&&!w.is_fork).sort((w,S)=>w.id-S.id);if(this.merge_requests.clear(),M.length>0){this.#l(i),this.#l(t);for(var u=this,f=M.length;f--;){var h=M[f];h!==u&&(h.#y(u),u=h)}return u}}if(this.#p()){this.#l(i),this.#l(t);for(const M of this.#a)iu(M,s);return r.length>0?on:null}const d=this.#S();if(d)return this.#l(i),this.#l(t),d.#y(this),d;this.#w(!0),this.#b(this.#n);var g=Io,x=Qs;try{Io=!0;var m=gh(i);gh(t,m)}finally{Io=g,Qs=x}this.#r?.resolve();var v=on;if(this.#e.size===0&&(this.#t.length===0||v!==null)&&this.#d(),v!==null&&tn!==null)for(const[M,w]of tn.reverted_values)v.previous.get(M)?.wv!==w.wv&&tn.reverted_values.delete(M);return v}#v(e){}#g(e,t,i,r){e.wv=r-1;for(var s=e.first;s!==null;){var a=s.f,o=(a&(qn|_i))!==0,l=o&&s.wv<r,c=l||(a&(Rn|Al))!==0||this.#h(s);if(!c&&s.fn!==null){o?(a&_i)!==0&&(s.wv=r-1):(a&xs)!==0?t.push(s):wf(s)&&co(s);var u=s.first;if(u!==null){s=u;continue}}for(;s!==null;){var f=s.next;if(f!==null){s=f;break}s=s.parent}}}#S(){for(var e=this.prev;e!==null;e=e.prev)if(!e.is_fork&&this.#T(e))return e;return null}#T(e){for(const t of this.current.keys())if(e.current.has(t))return!0;return!1}#y(e){for(const i of e.merge_requests)this.merge_requests.add(i);e.merge_requests.clear();for(const[i,r]of e.current){if(!this.previous.has(i)){const s=e.previous.get(i);s&&this.previous.set(i,s)}this.current.set(i,r)}for(const[i,r]of e.async_deriveds){const s=this.async_deriveds.get(i);s&&s!==r&&r.promise.then(s.resolve,s.reject),this.async_deriveds.set(i,r)}for(const[i,r]of e.records??[])(i.f&Si)===0&&(this.records?.get(i),(this.records??=new Map).set(i,r),e.records?.delete(i));if(e.async_deriveds.clear(),e.#e.size>0){for(const[i,r]of e.#e)this.#e.set(i,(this.#e.get(i)??0)+r);e.#e.clear()}if(e.#i.length>0){for(const i of e.#i)this.#i.push(i);e.#i.length=0}if(e.#s.size>0){for(const[i,r]of e.#s)this.#_(i,r);e.#s.clear()}const t=()=>e.discard();this.oncommit(t),this.ondiscard(t),e.merged=this,e.#d()}#_(e,t){(t===vn||this.#s.get(e)!==vn)&&this.#s.set(e,t)}#l(e){for(var t=0;t<e.length;t+=1){var i=e[t],r=i.f&(vn|mi);r!==0&&(this.#_(i,i.dv===null?mi:r),Gn(i,xi))}}capture(e,t,i,r=!1,s=null){var a=this.previous.get(e),o=x0(this,e);a===void 0&&(a=o?.previous.get(e),a===void 0&&(e.v!==Un||(e.f&(At|zr))===0)&&(a={v:e.v,wv:e.wv,e:(e.f&ri)!==0,assigned:(e.f&yi)!==0}),a!==void 0&&this.previous.set(e,a)),Ar?dp(e):a!==void 0&&(tn?.reverted_values.set(e,a),tn?.derived_cache.clear());var l={v:t,wv:i?e.wv:yf(),e:r,assigned:(e.f&At)!==0,async:(e.f&zr)!==0};this.current.set(e,l),Io&&(Qs??=new Set).add(e),kt?.set(e,l),i&&Sf(),fs?.delete(e),!this.is_fork&&o!==null&&o.previous.set(e,l),!this.is_fork&&!i&&o===null&&M0(e,l),i||(ns=null,uc=0,this.mark(e,vn,s),ns=null)}deactivate(){on=Lo=kt=fs=Yn=null}flush(){var e=Pl(this.previous);try{if(this.#f(),cc.size>0)for(const t of cc)cc.delete(t),t.linked&&!t.#u&&t.#f()}finally{mh=0,tu=null,ja=null,vl=null,tn=e.parent,this.deactivate()}}discard(){this.#b(this.#o);for(const e of this.async_deriveds.values())e.reject(ph);this.#d(),this.#r?.resolve()}#A(){}commit_writes(){}increment(e){}decrement(e){}oncommit(e){(this.#n??=new Map).set(e,Br?.size?Br:null)}ondiscard(e){(this.#o??=new Map).set(e,Br?.size?Br:null)}#b(e){e===null||e.size===0||(bi(()=>{for(const[i,r]of e){if(r===null){i(this);continue}var t=Pl();for(const[s,a]of r)t.reverted_values.has(s)&&t.reverted_values.set(s,a);try{i(this)}finally{tn=t.parent}}}),e.clear())}settled(){return(this.#r??=Av()).promise}static ensure(){if(on===null){const e=on=new Ki;Lo===null&&!Qa&&ro(()=>{e.started||e.flush()})}return on}activate(){on=this,Yn=this,fc!==this.id&&(fc=null);{kt=fs=null;return}}get_record(e){for(var t=this.records?.get(e),i=this.folded.length;t===void 0&&i--;)t=this.folded[i].records?.get(e);return t}mark(e,t,i=null){var r=e.reactions;if(r!==null){var s=_a(),a=r.length;if(uc+=a,uc>1e5&&ns===null&&(ns=new Set),ns!==null){if(ns.has(e))return;ns.add(e)}for(var o=0;o<a;o++){var l=r[o],c=l.f;if(!(!s&&l===Ut)){var u=(c&vn)===0;if((c&At)!==0){u&&Gn(l,t);var f=l;fs?.delete(f),this.mark(f,mi,i)}else if(u){var h=l;(c&Si)!==0&&ur!==null&&(Gn(h,t),ur.add(h)),i!==null?(Gn(h,t),i.push(h)):this.schedule(h,t)}}}}}schedule(e,t){if(tu=e,Lo===this||!this.started&&!this.is_fork&&e===Pt){this.#x(e,t);return}if(!this.started&&!this.is_fork&&this.prev===null&&this.next===null&&Yn===null){this.#x(e,t);return}(e.f&ra)===0&&(t=mi),this.#_(e,t)}#x(e,t){(e.f&vn)===0&&Gn(e,t),this.#t.push(e)}#w(e=!1){var t=this.records;if(t!==null){this.records=null;for(const[r,s]of t)if((r.f&(At|hn))===0){var i=(r.f&zr)!==0&&yh(s)&&!yh(r);if(e&&!i&&(kp(r,s),(r.f&zr)!==0))for(let a=kr;a!==null;a=a.next)a!==this&&!a.records?.has(r)&&a.async_deriveds.get(r)?.reject(ph);K0(r)}}}#R(){}#d(){if(this.linked){var e=this.prev,t=this.next;e===null?kr=t:e.next=t,t===null?Rs=e:t.prev=e,this.linked=!1,this.#w()}}}let p0=null;function m0(n){return v0(n)}function v0(n){var e=Qa,t=Yn!==on?Yn:null;Qa=!0;try{for(var i;;){if(a0(),on===null)return i;on.flush()}}finally{Qa=e,Yn=t}}function g0(){try{Qv()}catch(n){jl(n,tu)}}var Io=!1,Qs=null;let ur=null,Br=null;function _0(n){if((n.f&(xs|Mr))!==xs)return!1;for(var e=n.b;e!==null;e=e.parent)if(e.is_pending)return e.defer_effect(n),!0;return!1}function gh(n,e=null){var t=n.length;if(t===0)return e;for(var i=0;i<t;){var r=n[i++];if((r.f&(hn|Rn))===0&&!on?.is_skipped(r)&&!_0(r)&&wf(r)){ur=new Set;var s=oo;if(co(r),r.edges===null&&r.first===null&&r.nodes===null&&r.teardown===null&&r.ac===null&&xf(r),ur?.size>0){var a=tn;e!==null&&Pl(e);var o=Br;Br=new Map(e);try{for(const c of ur){if((c.f&(hn|Rn))!==0||on?.is_skipped(c))continue;const u=[c];let f=c.parent;for(;f!==null;)ur.has(f)&&(ur.delete(f),u.push(f)),f=f.parent;for(let h=u.length-1;h>=0;h--){const d=u[h];(d.f&(hn|Rn))!==0||on?.is_skipped(d)||co(d)}}}finally{Br=o,ur?.clear(),tn=a}}if(oo!==s&&on!==null&&Qs!==null)for(const c of Qs){var l=on.current.get(c);l!==void 0&&l.wv>s&&(e??=new Map).set(c,l)}}Qs?.clear()}return ur=null,e}function x0(n,e){for(var t=n.next;t!==null&&(t.is_fork||!t.current.has(e));)t=t.next;return t}function M0(n,e){Sf(),n.v=e.v,n.wv=e.wv,n.f=e.e?n.f|ri:n.f&~ri,(n.f&At)!==0&&(n.f|=yi,To(n))}function iu(n,e){if(!(e!==0&&(n.f&qn)!==0&&n.wv<e)){Gn(n,xi);for(var t=n.first;t!==null;)iu(t,e),t=t.next}}function Il(n,e){var t={f:0,v:n,reactions:null,equals:sp,rv:0,wv:0};return t}function tt(n,e){const t=Il(n);return Np(t),t}function S0(n,e=!1,t=!0){const i=Il(n);return e||(i.equals=op),ga&&t&&Kt!==null&&Kt.l!==null&&(Kt.l.s??=[]).push(i),i}function gl(n){Pt!==null&&(!Di||(Pt.f&Al)!==0)&&_a()&&(Pt.f&(At|Si|zr|Al))!==0&&(qi===null||!qi.has(n))&&n0()}function Ie(n,e,t=!1){return gl(n),Dr(n,e,t)}function Dr(n,e,t=!1){let i=t?vi(e):e;return ru(n,i,vl)}function ru(n,e,t=null){var i=n.equals(e)&&(n.f&ri)===0,r=kt?.get(n);if(!i||r!==void 0&&(r.e||!n.equals.call(r,e))){var s=Ki.ensure();(n.f&(At|vn|yi))===(At|vn)&&$l(n),s.capture(n,e,i,!1,t),_a()&&Ut!==null&&(Ut.f&xi)!==0&&(Ut.f&(qn|_i))===0&&(pi===null?H0([n]):pi.push(n))}else Ar&&dp(n);return e}function _h(n){Dr(n,n.v+1)}function hc(n){return(kt?.get(n)??n).v}function xh(n){var e=Ar&&n.wv<=ec?tn?.reverted_values.get(n):void 0;return(e??kt?.get(n)??n).v}function vi(n){if(typeof n!="object"||n===null||ps in n||ep in n)return n;const e=uf(n);if(e!==bv&&e!==wv)return n;var t=new Map,i=Kd(n),r=tt(0),s=ms,a=l=>{if(ms===s)return l();var c=Pt,u=ms;$i(null),Sh(s);var f=l();return $i(c),Sh(u),f};i&&t.set("length",tt(n.length));var o=(l,c)=>a(()=>{var u=c?.writable?c.value:Un,f=tt(u);try{f.v=vi(u)}catch{}return f});return new Proxy(n,{defineProperty(l,c,u){(!("value"in u)||u.configurable===!1||u.enumerable===!1||u.writable===!1)&&e0(),gl(r);var f=t.get(c);return f===void 0?a(()=>{var h=tt(u.value);return t.set(c,h),h}):Dr(f,u.value,!0),!0},deleteProperty(l,c){gl(r);var u=t.get(c);return u===void 0&&c in l&&(u=o(c,Fr(l,c)),t.set(c,u)),u!==void 0&&(Dr(u,Un),_h(r)),!0},get(l,c,u){if(c===ps)return n;var f=t.get(c),h=c in l;if(f===void 0&&(!h||Fr(l,c)?.writable)&&(f=a(()=>{var g=vi(h?l[c]:Un),x=tt(g);return x}),t.set(c,f)),f!==void 0){var d=p(f);return d===Un?void 0:d}return Reflect.get(l,c,u)},getOwnPropertyDescriptor(l,c){this.has?.(l,c);var u=Reflect.getOwnPropertyDescriptor(l,c),f=t.get(c);if(f!==void 0){var h=p(f);if(h===Un)return;if(u&&"value"in u)u.value=h;else return{enumerable:!0,configurable:!0,value:h,writable:!0}}return u},has(l,c){if(c===ps)return!0;var u=t.get(c),f=u===void 0&&Reflect.has(l,c);if(u!==void 0||(Ut!==null||Pt!==null)&&(!f||Fr(l,c)?.writable)){u===void 0&&(u=a(()=>{var d=f?vi(l[c]):Un,g=tt(d);return g}),t.set(c,u));var h=p(u);return h!==Un}return f},set(l,c,u,f){gl(r);var h=t.get(c),d=c in l;if(i&&c==="length")for(var g=u;g<hc(h);g+=1){var x=t.get(g+"");x===void 0&&g in l&&(x=o(g+"",Fr(l,g)),t.set(g+"",x)),x!==void 0&&Dr(x,Un)}var m=Fr(l,c);if(h===void 0)(!d||m?.writable)&&(h=o(c,m),Dr(h,vi(u)),t.set(c,h));else{d=hc(h)!==Un;var v=a(()=>vi(u));Dr(h,v)}if(m?.set&&m.set.call(f,u),!d){if(i&&typeof c=="string"){var M=t.get("length"),w=Number(c);Number.isInteger(w)&&w>=hc(M)&&Dr(M,w+1)}_h(r)}return!0},ownKeys(l){p(r);var c=Reflect.ownKeys(l).filter(h=>{var d=t.get(h);return d===void 0||xh(d)!==Un});for(var[u,f]of t)xh(f)!==Un&&!(u in l)&&c.push(u);return c},setPrototypeOf(){t0()}})}var Vi,pp=lp,mp=lp;function y0(){if(Vi===void 0){Vi=window;var n=Element.prototype,e=Node.prototype,t=Text.prototype;pp=Fr(e,"firstChild").get,mp=Fr(e,"nextSibling").get,dh(n)&&(n[$c]=void 0,n[tp]=null,n[Qc]=void 0,n.__e=void 0),dh(t)&&(t[jc]=void 0)}}function aa(){return document.createTextNode("")}function Wi(n){return pp.call(n)}function Ao(n){return mp.call(n)}function oe(n,e){return Wi(n)}function Lt(n,e=!1){{var t=Wi(n);return T0(t)&&Sp(t)===""?Ao(t):t}}function st(n,e=!1){return Wi(n)}function X(n,e=1,t=!1){let i=n;for(;e--;)i=Ao(i);return i}function b0(n){n.textContent=""}function vp(){if(Br===null)return!1;var n=Ut.f;return(n&Mr)!==0}function w0(n,e,t){return t?document.createElement(n,{is:t}):document.createElement(n)}function ao(){return document.createDocumentFragment()}function E0(n=""){return document.createComment(n)}function gp(n,e,t=""){if(e.startsWith("xlink:")){n.setAttributeNS("http://www.w3.org/1999/xlink",e,t);return}return n.setAttribute(e,t)}function T0(n){return n instanceof Comment}function _p(n){return n.nodeName}function mf(n){return n.lastChild}function xp(n){return n.parentNode}function Sr(n,e){return n.appendChild(e)}function Ql(n,e){n.before(e)}function Mp(n){n.remove()}function A0(n,e){return n.removeChild(e)}function R0(n,e){n.nodeValue=e}function Sp(n){return n.nodeValue}function C0(n,e){return n.getAttribute(e)}function vf(n,e){n.removeAttribute(e)}function P0(n,e){n.innerHTML=e}function yp(n,e){return document.importNode(n,e)}function L0(n,e,t,i){n.addEventListener(e,t,i)}function I0(n,e,t,i){n.removeEventListener(e,t,i)}function N0(n,e){n.style.cssText=e}function D0(n,e,t){n.classList.toggle(e,t)}function U0(n){var e=Ut;if(e===null)return n;if((e.f&Mr)===0&&(e.f&xs)===0)throw n;jl(n,e)}function jl(n,e){if(n===rp)throw n;if(!(e!==null&&(e.f&hn)!==0)){for(;e!==null;){if((e.f&jd)!==0&&(e.f&(hn|io))===0){if((e.f&Mr)===0)throw n;try{e.b.error(n);return}catch(t){n=t}}e=e.parent}throw n}}function bp(n){Ut===null&&(Pt===null&&$v(),Kv()),Ar&&Jv()}function F0(n,e){var t=e.last;t===null?e.last=e.first=n:(t.next=n,n.prev=t,e.last=n)}function Tr(n,e){var t=Ut;t!==null&&(t.f&Rn)!==0&&(n|=Rn);var i={ctx:Kt,deps:null,dv:null,edges:null,nodes:null,f:n|vn|Mn,first:null,fn:e,last:null,next:null,parent:t,b:t&&t.b,prev:null,teardown:null,wv:0,ac:null,r:fp},r=i;if((n&xs)!==0)ja!==null?ja.push(i):Ki.ensure().schedule(i,vn);else if(e!==null){try{co(i)}catch(a){throw Oi(i),a}r.edges===null&&r.teardown===null&&r.nodes===null&&r.first===r.last&&(r.f&Eo)===0&&(r=r.first,(n&Si)!==0&&(n&Vr)!==0&&r!==null&&(r.f|=Vr))}if(r!==null&&(r.parent=t,t!==null&&F0(r,t),Pt!==null&&(Pt.f&At)!==0&&(n&_i)===0)){var s=Pt;(s.effects??=[]).push(r)}return i}function O0(){return Pt!==null&&!Di}function z0(n){const e=Tr(Kl,null);return Gn(e,xi),e.teardown=n,e}function Zn(n){bp();var e=Ut.f,t=!Pt&&(e&qn)!==0&&Kt!==null&&!Kt.i;if(t){var i=Kt;(i.e??=[]).push(n)}else return wp(n)}function wp(n){return Tr(xs,n)}function Ep(n){return bp(),Tr(Kl,n)}function B0(n){Ki.ensure();const e=Tr(_i|Eo,n);return(t={})=>new Promise(i=>{t.outro?oa(e,()=>{Oi(e),i(void 0)}):(Oi(e),i(void 0))})}function gf(n){return Tr(xs,n)}function Tp(n,e=0){return Tr(Kl|e,n)}function $e(n,e=[],t=[],i=[]){l0(i,e,t,r=>{Tr(Kl,()=>{n(...r.map(p))})})}function Ro(n,e=0){var t=Tr(Si|e,n);return t}function Gr(n){return Tr(qn|Eo,n)}function Ap(n){var e=n.teardown;if(e!==null){n.teardown=null;const t=Ar,i=ec,r=tn,s=Pt;Mh(!0),$i(null);try{e.call(null)}catch(a){jl(a,n.parent)}finally{Mh(t,i),eu(r),$i(s)}}}function _f(n,e=!1){var t=n.first;for(n.first=n.last=null;t!==null;){var i=t.next;(t.f&_i)!==0?Rp(t):Oi(t,e),t=i}}function k0(n){for(var e=n.first;e!==null;){var t=e.next;(e.f&_i)!==0?(xf(e),Rp(e)):(e.f&qn)===0&&Oi(e),e=t}}function Rp(n){n.parent=n.prev=n.next=null,d0(n)}function Oi(n,e=!0){var t=!1;try{(e||(n.f&Cv)!==0)&&n.nodes!==null&&n.nodes.end!==null&&(G0(n.nodes.start,n.nodes.end),t=!0),n.f|=io,_f(n,e&&!t),Ef(n);var i=n.nodes&&n.nodes.t;if(i!==null)for(const s of i)s.stop();Ap(n)}finally{}n.f^=io,n.f|=hn;var r=n.parent;r!==null&&r.first!==null&&xf(n),n.next=n.prev=n.teardown=n.ctx=n.deps=n.dv=n.edges=n.fn=n.nodes=n.ac=n.b=n.r=null}function G0(n,e){for(;n!==null;){var t=n===e?null:Ao(n);Mp(n),n=t}}function xf(n){var e=n.parent,t=n.prev,i=n.next;t!==null&&(t.next=i),i!==null&&(i.prev=t),e!==null&&(e.first===n&&(e.first=i),e.last===n&&(e.last=t))}function oa(n,e,t=!0){var i=[];n.f|=ff,Cp(n,i,!0);var r=()=>{t&&Oi(n),e&&e()},s=i.length;if(s>0){var a=tn,o=()=>{if(!--s){var c=tn;try{a&&(a.derived_cache.clear(),eu(a)),r()}finally{a&&eu(c)}}};for(var l of i)l.out(o)}else r()}function Cp(n,e,t){if((n.f&Rn)===0){n.f^=Rn;var i=n.nodes&&n.nodes.t;if(i!==null)for(const o of i)(o.is_global||t)&&e.push(o);for(var r=n.first;r!==null;){var s=r.next;if((r.f&_i)===0){var a=(r.f&Vr)!==0||(r.f&qn)!==0&&(n.f&Si)!==0;Cp(r,e,a?t:!1)}r=s}}}function Nl(n){n.f&=~ff,Pp(n,!0)}function Pp(n,e){if((n.f&ff)===0&&(n.f&Rn)!==0){n.f^=Rn;var t=cp;((n.f&xi)===0||t)&&Ki.ensure().schedule(n,mi);for(var i=n.first;i!==null;){var r=i.next,s=(i.f&Vr)!==0||(i.f&qn)!==0;Pp(i,s?e:!1),i=r}var a=n.nodes&&n.nodes.t;if(a!==null)for(const o of a)(o.is_global||e)&&o.in()}}function Lp(n,e){if(n.nodes)try{for(var t=n.nodes.start,i=n.nodes.end;t!==null;){var r=t===i?null:Ao(t);Sr(e,t),t=r}}finally{}}function Mf(n){var e=Pt,t=Ut;$i(null),Wr(null);try{return n()}finally{$i(e),Wr(t)}}let Ar=!1,ec=0;function Mh(n,e=oo){Ar=n,ec=e}let Ip={v:void 0,wv:0,e:!1,assigned:!1},Pt=null,Di=!1;function $i(n){Pt=n}let Ut=null;function Wr(n){Ut=n}let qi=null;function Np(n){Pt!==null&&((Pt.f&ra)!==0||(Pt.f&At)!==0)&&(qi??=new Set).add(n)}let nn=null,ii=0,js=null,pi=null;function H0(n){pi=n}let oo=1,hs=0,ms=hs;function Sh(n){ms=n}let Yi=0,Mi=null,lo=0;function Sf(){Yi!==0&&(Mi?.clear(),lo++)}function V0(){Yi=0,Mi=null}function W0(n){if(Mi!==null){var e=Mi.get(n);if(e&&e.entry.wv===e.wv)return e.entry}}function X0(n,e,t){Mi!==null&&t===lo&&Mi.set(n,{entry:e,wv:e.wv})}function yf(n=!1){return n||Sf(),++oo}function Dp(n){return kt===null?(so(n),n.wv):(n.f&At)!==0?Cl(n).wv:(kt.get(n)??n).wv}function Dl(n,e){if(n!==null){Yi!==0&&kt!==null&&(Yi+=e.length,Yi>1e5&&(Mi??=new Map));for(var t=0;t<e.length;t++)if(Dp(n[t])!==e[t])return!1}return!0}function bf(n,e,t=null){if(n!==null)for(var i=0;i<n.length;i++){var r=n[i];if((r.f&At)===0){if(Dp(r)>e)return!0;continue}var s=r;if(kt===null?so(r):s=Cl(r),s.wv>e){var a=s===r?(r.f&yi)!==0:!("dv"in s);if(a)return!0;if(t===null)t=new Set;else if(t.has(s))continue;if(bf(s.deps,e,t))return!0;t.add(s)}}return!1}function Up(n){return(n.f&(Si|zr))!==0&&Yn?.get_record(n)||n}function wf(n){var e=n.f;if((e&(vn|mi))===0)return!1;if((e&yi)!==0){if(bf(n.deps,n.wv))return!0}else{if((e&vn)!==0)return!0;var t=Up(n),i=t.deps,r=t.dv;if(r===null)return!0;if(kt===null){var s=Yi!==0,a=lo;if(s&&(Yi+=r.length,Yi>1e5&&(Mi??=new Map,(e&Mn)===0&&Mi.get(n)===null)))return!1;for(var o=0,l=r.length;o<l;o++){var c=i[o];if(so(c),c.wv!==r[o])return!0}s&&(e&(Mn|At))===At&&a===lo&&Mi?.set(n,null)}else if(!Dl(i,r))return!0}return(e&Mn)!==0&&Gn(n,xi),!1}function Fp(n,e,t){var i=n.reactions;if(i!==null&&!(qi!==null&&qi.has(n)))for(var r=t===void 0?vn:mi,s=0;s<i.length;s++){var a=i[s];if((a.f&At)!==0){var o=a;if(t??=new Set,t.has(o))continue;t.add(o),Fp(o,e,t)}else e===a&&Ki.ensure().schedule(e,r)}}let Zs=null;function yh({deps:n,dv:e}){return e===null||e.some((t,i)=>n[i].wv!==t)}function q0(n){return(n&zr)===0&&(n&(Si|Mr))!==(Si|Mr)?!1:Yn!==null&&Yn===on}function Op(n){var e=nn,t=ii,i=js,r=pi,s=Pt,a=qi,o=Kt,l=Di,c=ms,u=n.f;nn=null,ii=0,js=null,pi=null,Pt=(u&(qn|_i))===0?n:null,qi=null,Rl(n.ctx),Di=!1,ms=++hs;var f=Zs;Zs=null;try{n.f|=ra;var h=n.fn,d=h();if(n.f|=Mr,bh(n,u,d,!1),_a()&&pi!==null&&!Di&&(nn!==null||ii>0)&&(n.f&(At|mi|vn))===0)for(var g=0;g<pi.length;g++)Fp(pi[g],n);if(s!==null&&s!==n){if(hs++,s.deps!==null)for(let m=0;m<t;m+=1)s.deps[m].rv=hs;if(e!==null)for(const m of e)m.rv=hs;pi!==null&&(r===null?r=pi:r.push(...pi))}return d}catch(m){var x=m;try{x=U0(m)}finally{bh(n,u,x,x===m)}return x}finally{Zs?.signal,n.f^=ra,nn=e,ii=t,js=i,pi=r,Pt=s,qi=a,Rl(o),Di=l,ms=c,Zs=f}}function bh(n,e,t,i){var r=n.deps,s=ii+(nn===null?0:nn.length),a=n.dv;if((n.f&hn)===0){if((e&At)!==0&&Ar){for(var o=0,l=0;l<s;l++){var c=l<ii?r[l]:nn[l-ii];o=Math.max(o,Xp(c))}Ip={v:t,wv:o,e:i,assigned:(e&yi)!==0};return}if((e&At)!==0&&kt===null&&kr!==null&&kr.next!==null&&Bp(n,e),nn===null&&kt===null&&a!==null&&s===r?.length&&n.edges===r&&(e&(Si|zr))===0){for(var u=0;u<s;u++)a[u]=r[u].wv;a.length!==s&&(a.length=s),(e&At)!==0&&zp(n,t,i);return}Y0(n,e,s,t,i)}}function zp(n,e,t){var i=n.f&~yi;(t||(i&ri)!==0||!n.equals(e))&&(n.v=e,n.wv=yf(!0),i=t?i|ri:i&~ri),n.f=i,To(n)}function Y0(n,e,t,i,r){var s=q0(e);if(kt!==null&&(e&At)!==0){var a=kt.get(n);a!==void 0&&a.wv!==n.wv&&(s=!0)}var o=n.deps,l=o;(nn!==null||ii!==o?.length)&&(l=ii===0?nn:o.slice(0,ii).concat(nn??[]));for(var c=!s&&kt===null&&n.dv!==null?n.dv:[],u=0;u<t;u++){var f=l[u];c[u]=Z0(f),kt!==null&&(e&At)!==0&&(c[u]!==f.wv||(f.f&(At|xi))===At)&&(s=!0)}c.length!==t&&(c.length=t),!s&&kt!==null&&(e&At)!==0&&Bp(n,e);var h=s||Gp(n),d=O0()&&(n.f&Mn)!==0,g=n.edges;if(s&&g!==null){if(nn!==null){n.edges=g=g.slice();for(f of nn)va.call(g,f)||(g.push(f),d&&(f.reactions??=[]).push(n))}}else if(!h&&g===o){if(g!==null)for(u=ii;u<g.length;u++)Ul(n,g[u]);if(d&&nn!==null)for(f of nn)(f.reactions??=[]).push(n);n.edges=l}else{var x=new Set(l);if(h)for(var m=kr;m!==null;m=m.next)for(f of m.records?.get(n)?.deps??[])x.add(f);var v=h?Array.from(x):l;for(f of g??[])x.delete(f)||Ul(n,f);if(d)for(f of x)(f.reactions??=[]).push(n);n.edges=v}if(s){var M=Yn;(M.records??=new Map).set(n,(e&At)!==0?{deps:l,dv:c,v:i,e:r,wv:J0(n,M,i,r),ac:Zs}:{deps:l,dv:c,ac:Zs})}else n.deps=l,n.dv=c,(e&At)!==0&&(zp(n,i,r),Yn?.records?.delete(n))}function Bp(n,e){var t=n.dv;if(!(t===null||t.length===0||(e&yi)!==0))for(var i,r=kr;r!==null;r=r.next)r!==Yn&&!r.records?.has(n)&&(i??={deps:n.deps,dv:t.slice(),v:n.v,wv:n.wv,e:(e&ri)!==0},(r.records??=new Map).set(n,i))}function Z0(n){if(kt===null)return n.wv;if((n.f&At)!==0){var e=fs,t=e.get(n);return t!==void 0?t.wv:js?.get(n)??-1}return(kt.get(n)??n).wv}function J0(n,e,t,i){if(!i){var r=e.get_record(n);if(r!==void 0&&!r.e&&n.equals.call(r,t))return r.wv;if((n.f&ri)===0&&n.equals(t))return n.wv}return yf(!0)}function kp(n,e){if(n.deps=e.deps,n.dv=(n.f&At)!==0?e.dv.slice():e.dv,(n.f&At)!==0){var t=n;t.v=e.v,t.wv=e.wv,t.f=(e.e?t.f|ri:t.f&~ri)&~yi,To(t)}n.ac=e.ac??null,e.ac=null}function Gp(n){for(var e=kr;e!==null;e=e.next)if(e.records?.has(n))return!0;return!1}function K0(n){var e=n.edges,t=n.deps;if(!(e===t||Gp(n))){for(var i of e)(t===null||!va.call(t,i))&&Ul(n,i);n.edges=t}}function Hp(n,e){var t=n.reactions??=[];va.call(t,e)||t.push(e)}function Ul(n,e){let t=e.reactions;if(t!==null){var i=yv.call(t,n);if(i!==-1){var r=t.length-1;r===0?t=e.reactions=null:(t[i]=t[r],t.pop())}}if(t===null&&(e.f&At)!==0&&(nn===null||!va.call(nn,e))){var s=e;(s.f&Mn)!==0&&(s.f^=Mn,fs?.delete(s)),s.v!==Un&&To(s),f0(s),Ef(s)}}function Ef(n){var e=n.edges;if(e!==null)for(var t=0;t<e.length;t++)Ul(n,e[t])}function co(n){var e=n.f;if((e&hn)===0){Gn(n,xi);var t=Ut;Ut=n;try{if((e&(Si|Rv))!==0?k0(n):_f(n),Ap(n),(n.f&hn)!==0)return;var i=Op(n);n.teardown=typeof i=="function"?i:null,(e&(qn|_i))===0&&(n.wv=oo);var r;Jd&&r0&&(n.f&vn)!==0&&n.edges}finally{Ut=t}}}async function Qi(){await Promise.resolve(),m0()}function p(n){var e=n.f,t=(e&At)!==0,i=!1,r=null;if(Pt!==null&&!Di){var s=Ut!==null&&(Ut.f&hn)!==0;if(!s&&(qi===null||!qi.has(n))){i=t&&(n.f&Mn)===0&&(Pt.f&Mn)!==0;var a=Pt.deps;if((Pt.f&ra)!==0)n.rv<hs&&(n.rv=hs,nn===null&&a!==null&&a[ii]===n?ii++:nn===null?nn=[n]:nn.push(n));else{r=Pt;var o=Pt.edges;(o===null||!va.call(o,n))&&(Pt.edges=o===null?[n]:[...o,n]),Hp(n,Pt)}}}if(Ar){var l=Wp(n);if(l!==void 0){if(l.e)throw l.v;return l.v}}var c;if(t){var u=n,f=(u.f&Mr)===0;if(i&&(u.f|=Mn),(e&Mn)===0&&!f&&Yi===0){Yi=1;try{kt===null?so(u):c=Cl(u)}finally{V0()}}else kt===null?so(u):c=Cl(u);if(c!==void 0&&(u.f&Mn)===0&&Pt!==null&&!Di&&(Pt.f&ra)!==0){var h=(js??=new Map).get(u);js.set(u,h===void 0||h===c.wv?c.wv:-1)}i&&!f&&(hp(u),Vp(u))}else kt!==null&&(c=kt.get(n));if(r!==null&&$0(r,n,c===void 0?n.wv:c.wv),c!==void 0&&c!==n){if(c.e)throw c.v;return c.v}if((n.f&ri)!==0)throw n.v;return n.v}function $0(n,e,t){var i=Up(n),r=i.deps;i.dv!==null&&(r===null||!va.call(r,e))&&(i.deps=r===null?[e]:[...r,e],i.dv.push(t))}function Vp(n){if(n.f|=Mn,n.edges!==null)for(const e of n.edges)Hp(e,n),(e.f&At)!==0&&(e.f&Mn)===0&&(hp(e),Vp(e))}function Wp(n){var e=n.wv>ec?void 0:tn?.reverted_values.get(n);if((n.f&At)===0)return e;var t=n,i=(tn??Pl()).derived_cache,r=i.get(t);if(r!==void 0)return r;var s=e??kt?.get(t),a=s===void 0?(t.f&yi)!==0:s.assigned,o=s===void 0&&!a?t.dv:null,l=t.deps??[],c=a||o!==null,u=o?.length??l.length;s??={v:t.v,wv:t.wv,e:(t.f&ri)!==0,assigned:(t.f&yi)!==0};for(var f=0;c&&f<u;f++){var h=Xp(l[f]);c=o===null?h<=s.wv:h===o[f]}return c?r=s:($l(t),r=Ip,s.wv<r.wv&&!s.e&&!r.e&&t.equals.call(s,r.v)&&(r.wv=s.wv)),i.set(t,r),r}function Xp(n){return(Wp(n)??kt?.get(n)??n).wv}function bi(n){var e=Di;try{return Di=!0,n()}finally{Di=e}}function qp(n){if(!(typeof n!="object"||!n||n instanceof EventTarget)){if(ps in n)su(n);else if(!Array.isArray(n))for(let e in n){const t=n[e];typeof t=="object"&&t&&ps in t&&su(t)}}}function su(n,e=new Set){if(typeof n=="object"&&n!==null&&!(n instanceof EventTarget)&&!e.has(n)){e.add(n),n instanceof Date&&n.getTime();for(let i in n)try{su(n[i],e)}catch{}const t=uf(n);if(t!==Object.prototype&&t!==Array.prototype&&t!==Map.prototype&&t!==Set.prototype&&t!==Date.prototype){const i=Qd(t);for(let r in i){const s=i[r].get;if(s)try{s.call(n)}catch{}}}}}const Q0=["touchstart","touchmove"];function j0(n){return Q0.includes(n)}const Xa=Symbol("events"),_l=Symbol("propagation stopped at"),Yp=new Set,au=new Set;function eg(n,e,t,i={}){function r(...s){var a=s[0];if(i.capture||ou.call(e,a),i.capture||a[_l]!==e)return Mf(()=>t?.call(this,a))}return L0(e,n,r,i),r}function Vn(n,e,t,i,r){var s={capture:i,passive:r},a=eg(n,e,t,s);(e===document.body||e===window||e===document||e instanceof HTMLMediaElement)&&z0(()=>{I0(e,n,a,s)})}function gn(n,e,t){(e[Xa]??={})[n]=t}function si(n){for(var e=0;e<n.length;e++)Yp.add(n[e]);for(var t of au)t(n)}const No=new Map;function tg(n){var e=new Set,t=i=>{for(var r=0;r<i.length;r++){var s=i[r];if(!e.has(s)){e.add(s);var a=j0(s);for(const c of[n,document]){var o=No.get(c);o===void 0&&(o=new Map,No.set(c,o));var l=o.get(s);l===void 0?(c.addEventListener(s,ou,{passive:a}),o.set(s,1)):o.set(s,l+1)}}}};return t(Jl(Yp)),au.add(t),()=>{for(var i of e)for(const a of[n,document]){var r=No.get(a),s=r.get(i);--s==0?(a.removeEventListener(i,ou),r.delete(i),r.size===0&&No.delete(a)):r.set(i,s)}au.delete(t)}}let dc=null,pc=!1;function ou(n){var e=this,t=n.cancelBubble;if(!(t&&n[_l]===e)){t||delete n[_l];var i=e.ownerDocument,r=n.type,s=n.composedPath?.()||[],a=s[0]||n.target;dc=n,pc||(pc=!0,setTimeout(()=>{pc=!1,dc=null}));var o=0,l=dc===n&&n[Xa];if(l){var c=s.indexOf(l);if(c!==-1&&(e===document||e===window)){n[Xa]=e;return}var u=s.indexOf(e);if(u===-1)return;c<=u&&(o=c)}if(a=s[o]||n.target,a!==e){$d(n,"currentTarget",{configurable:!0,get(){return a||i}});var f=Pt,h=Ut;$i(null),Wr(null);try{for(var d,g=[];a!==null&&a!==e;){try{var x=a[Xa]?.[r];x!=null&&(!a.disabled||n.target===a)&&x.call(a,n)}catch(m){d?g.push(m):d=m}if(n.cancelBubble){t||(n[_l]=e);break}o++,a=o<s.length?s[o]:null}if(d){for(let m of g)queueMicrotask(()=>{throw m});throw d}}finally{a=null,n[Xa]=e,delete n.currentTarget,$i(f),Wr(h)}}}}const ng=globalThis?.window?.trustedTypes&&globalThis.window.trustedTypes.createPolicy("svelte-trusted-html",{createHTML:n=>n});function ig(n){return ng?.createHTML(n)??n}function Zp(n){var e=w0("template");return P0(e,ig(n.replaceAll("<!>","<!---->"))),e.content}function uo(n,e){var t=Ut;t.nodes===null&&(t.nodes={start:n,end:e,a:null,t:null})}function Ue(n,e){var t=(e&ip)!==0,i,r=!n.startsWith("<!>");return()=>{i===void 0&&(i=Zp(r?n:"<!>"+n),t||(i=Wi(i)));var s=yp(i,!0);if(t){var a=Wi(s),o=mf(s);uo(a,o)}else uo(s,s);return s}}function rg(n,e,t="svg"){var i=!n.startsWith("<!>"),r=(e&ip)!==0,s=`<${t}>${i?n:"<!>"+n}</${t}>`,a;return()=>{if(!a){var o=Zp(s),l=Wi(o);if(r)for(a=ao();Wi(l);)Sr(a,Wi(l));else a=Wi(l)}var c=yp(a,!0);if(r){var u=Wi(c),f=mf(c);uo(u,f)}else uo(c,c);return c}}function ft(n,e){return rg(n,e,"svg")}function en(){var n=ao(),e=E0(""),t=aa();return Sr(n,e),Sr(n,t),uo(e,t),n}function re(n,e){n!==null&&Ql(n,e)}var sg=Vr|Eo;class ag{parent;is_pending=!1;transform_error;#n;#o=null;#e;#i;#r;#s=null;#t=null;#a=null;#c=null;local_pending_count=0;#E=!1;#u=[];effect_pending=null;effect_pending_subscriber=null;constructor(e,t,i,r){this.#n=e,this.#e=t,this.#i=s=>{var a=Ut;a.b=this,a.f|=jd,i(s)},this.parent=Ut.b,this.transform_error=r??this.parent?.transform_error??(s=>s),this.#r=Ro(()=>{this.#v()},sg)}#p(){try{this.#s=Gr(()=>this.#i(this.#n))}catch(e){this.error(e)}}#h(e){const t=this.#e.failed,{reset:i,invoke_onerror:r}=this.#m(e);ro(r),t&&(this.#a=Gr(()=>{t(this.#n,()=>e,()=>i)}))}#m(e){var t=!1,i=!1;const r=()=>{if(!this.#f()){if(t){qv();return}t=!0,i&&i0(),this.#a!==null&&oa(this.#a,()=>{this.#a=null}),this.#g(()=>{this.#v()})}};return{reset:r,invoke_onerror:()=>{if(!this.#f())try{i=!0,this.#e.onerror?.(e,r),i=!1}catch(a){jl(a,this.#r&&this.#r.parent)}}}}#f(){return(this.#r.f&(hn|io))!==0}#M(){this.#e.pending}#v(){try{this.local_pending_count=0,this.#s=Gr(()=>{this.#i(this.#n)});const i=cp?this.#e.pending:void 0;var e=Ki.ensure(),t;i&&this.is_ready(e)}catch(i){this.error(i)}}defer_effect(e){this.#u.push(e)}#g(e){var t=Ut,i=Pt,r=Kt;Wr(this.#r),$i(this.#r),Rl(this.#r.ctx);try{return Ki.ensure(),e()}finally{Wr(t),$i(i),Rl(r)}}is_ready(e){return e.is_boundary_ready(this.#s)}reveal(){if(this.is_pending=!1,this.#t&&oa(this.#t,()=>{this.#t=null}),this.#c)try{Ql(this.#n,this.#c),this.#c=null}finally{}}queue_effects(e){for(const t of this.#u)Gn(t,vn),e.push(t);this.#u.length=0}update_effect_pending(e){}error(e){throw e}#S(e){}}let lu=!0;function it(n,e){var t=e==null?"":typeof e=="object"?`${e}`:e;t!==(n[jc]??=Sp(n))&&(n[jc]=t,R0(n,`${t}`))}function og(n,e){return lg(n,e)}function lg(n,e){return cg(n,e)}function cg(n,{target:e,anchor:t,props:i={},events:r,context:s,intro:a=!0,transformError:o,renderer:l}){var c=void 0,u=B0(()=>{var f=t??Sr(e,aa());new ag(f,{pending:()=>{}},d=>{It({});var g=Kt;s&&(g.c=s),r&&(i.$$events=r),lu=a,c=n(d,i)||df(),lu=!0,Nt()},o);var h=l?null:tg(e);return()=>{if(h?.(),f!==t){var d=xp(f);d&&A0(d,f)}}});return ug.set(c,u),c}let ug=new WeakMap;class Tf{anchor;#n=new Map;#o=new Map;#e=new Map;#i=new Set;#r=!0;#s=null;constructor(e,t=!0){this.anchor=e,this.#r=t,this.#s=fp}#t=e=>{if(this.#n.has(e))try{var t=this.#n.get(e),i=this.#o.get(t);if(i)Nl(i),this.#i.delete(t);else{var r=this.#e.get(t);r&&(Nl(r.effect),this.#o.set(t,r.effect),this.#e.delete(t),Mp(mf(r.fragment)),Ql(this.anchor,r.fragment),i=r.effect,i.f&=~On)}this.#a(e);for(const[s,a]of this.#o){if(s===t||this.#i.has(s))continue;const o=()=>{if(Array.from(this.#n.values()).includes(s)){var c=ao();Lp(a,c),Sr(c,aa()),this.#e.set(s,{effect:a,fragment:c})}else Oi(a);this.#i.delete(s),this.#o.delete(s)};this.#r||!i?(this.#i.add(s),oa(a,o,!1)):o()}}finally{}};#a=e=>{for(const i of this.#n.keys())(i===e||!i.linked)&&this.#n.delete(i);const t=Array.from(this.#n.values());for(const[i,r]of this.#e)t.includes(i)||(Oi(r.effect),this.#e.delete(i))};ensure(e,t){var i=on,r=vp();if(t&&!this.#o.has(e)&&!this.#e.has(e))if(r){var s=ao(),a=aa();Sr(s,a);var o=Gr(()=>t(a));o.f|=On,i.unskip_new_effect(o),this.#e.set(e,{effect:o,fragment:s})}else this.#o.set(e,Gr(()=>t(this.anchor)));if(this.#n.set(i,e),r){for(const[c,u]of this.#o)c===e?i.unskip_effect(u):i.skip_effect(u);for(const[c,u]of this.#e)c===e?i.unskip_effect(u.effect):i.skip_effect(u.effect);i.oncommit(this.#t),i.ondiscard(this.#a)}else if(this.#t(i),i!==null&&i.has_skipped_branches){var l=this.#o.get(e);l!==void 0&&i.unskip_effect(l)}}}function at(n,e,t=!1){var i=new Tf(n),r=t?Vr:0;function s(a,o){i.ensure(a,o)}Ro(()=>{var a=!1;e((o,l=0)=>{a=!0,s(l,o)}),a||s(-1,null)},r)}const fg=Symbol("NaN");function Af(n,e,t){var i=new Tf(n),r=!_a();Ro(()=>{var s=e();s!==s&&(s=fg),r&&s!==null&&typeof s=="object"&&(s={}),i.ensure(s,t)})}const wh=[...` 	
\r\f \v\uFEFF`];function hg(n,e,t){var i=n==null?"":""+n;if(e&&(i=i?i+" "+e:e),t){for(var r of Object.keys(t))if(t[r])i=i?i+" "+r:r;else if(i.length)for(var s=r.length,a=0;(a=i.indexOf(r,a))>=0;){var o=a+s;(a===0||wh.includes(i[a-1]))&&(o===i.length||wh.includes(i[o]))?i=(a===0?"":i.substring(0,a))+i.substring(o+1):a=o}}return i===""?null:i}function dg(n,e){return n==null?null:String(n)}function jt(n,e){return e}function pg(n,e,t){for(var i=[],r=e.length,s,a=0;a<r;a++){let u=e[a];oa(u,()=>{if(s){if(s.pending.delete(u),s.done.add(u),s.pending.size===0){var f=n.outrogroups;cu(n,Jl(s.done)),f.delete(s),f.size===0&&(n.outrogroups=null)}}else i.push(u)},!1)}if(i.length===r){var o=t!==null&&n.pending.size===0;if(o){var l=t,c=xp(l);b0(c),Sr(c,l),n.items.clear()}cu(n,e,!o)}else{s={pending:new Set(e),done:new Set(i)};for(const u of i)s.pending.delete(u);(n.outrogroups??=new Set).add(s)}}function Jp(n){var e=new Set;for(const t of n.pending.values())for(const i of t)e.add(n.items.get(i).e);return e}function cu(n,e,t=!0){for(var i=n.pending.size>0?Jp(n):void 0,r=0;r<e.length;r++){var s=e[r];if(i?.has(s)){s.f|=On;const a=ao();Lp(s,a),s!==n.effect.last&&(Ni(n,s.prev,s.next),Ni(n,n.effect.last,s),Ni(n,s,null))}else Oi(e[r],t)}}function mg(n,e){if(n.outrogroups!==null){for(const t of n.outrogroups)if(t.pending.has(e)||t.done.has(e))return!0}return!1}var Eh=new WeakMap,Th={};function Ah(){var n=Eh.get(Th);if(n)return n;var e=aa();return Eh.set(Th,e),e}function mt(n,e,t,i,r,s=null){var a=n,o=new Map,l=(e&np)!==0;if(l){var c=n;a=Sr(c,aa())}var u=null,f=pf(()=>{var w=t();return Kd(w)?w:w==null?[]:Jl(w)}),h=new Map,d=!0;function g(w){if((M.effect.f&hn)===0){try{M.pending.delete(w);var S=p(f);M.fallback=u,vg(M,S,a,e,i),u!==null&&(S.length===0?(u.f&On)===0?Nl(u):(u.f^=On,qa(u,null,a)):oa(u,()=>{u=null}))}finally{}m()}}function x(w){M.pending.delete(w),(M.effect.f&hn)===0&&m()}function m(){for(var w,S=M.effect.last;S!==null;){var R=S.prev;if((S.f&qn)!==0&&S!==u){if((S.f&On)===0)break;w??=Jp(M),!w.has(S)&&!mg(M,S)&&Oi(S)}S=R}}var v=Ro(()=>{for(var w=p(f),S=w.length,R=new Set,T=on,_=vp(),b=0;b<S;b+=1){var F=w[b],C=i(F,b),I=d?null:o.get(C);I?(I.v&&ru(I.v,F),I.i&&ru(I.i,b),_&&T.unskip_effect(I.e)):(I=gg(o,d?a:Ah(),F,C,b,r,e,t),d||(I.e.f|=On,_&&T.unskip_new_effect(I.e)),o.set(C,I)),R.add(C)}if(S===0&&s&&!u&&(d?u=Gr(()=>s(a)):(u=Gr(()=>s(Ah())),u.f|=On,_&&T.unskip_new_effect(u))),_&&u!==null&&(S===0?T.unskip_effect(u):T.skip_effect(u)),S>R.size&&Zv(),!d){if(h.set(T,R),_){for(const[D,O]of o)R.has(D)||T.skip_effect(O.e);T.oncommit(g),T.ondiscard(x)}else if(g(T),T!==null&&T.has_skipped_branches){for(const D of R){var U=o.get(D);U!==void 0&&T.unskip_effect(U.e)}S===0&&u!==null&&T.unskip_effect(u)}}p(f)}),M={effect:v,flags:e,items:o,pending:h,outrogroups:null,fallback:u};d=!1}function Pa(n){for(;n!==null&&(n.f&qn)===0;)n=n.next;return n}function vg(n,e,t,i,r){var s=(i&Dv)!==0,a=e.length,o=n.items,l=Pa(n.effect.first),c,u=null,f,h=[],d=[],g,x,m,v;if(s)for(v=0;v<a;v+=1)g=e[v],x=r(g,v),m=o.get(x).e,(m.f&On)===0&&(m.nodes?.a?.measure(),(f??=new Set).add(m));for(v=0;v<a;v+=1){if(g=e[v],x=r(g,v),m=o.get(x).e,n.outrogroups!==null)for(const I of n.outrogroups)I.pending.delete(m),I.done.delete(m);if((m.f&Rn)!==0&&(Nl(m),s&&(m.nodes?.a?.unfix(),(f??=new Set).delete(m))),(m.f&On)!==0)if(m.f^=On,m===l)qa(m,null,t);else{var M=u?u.next:l;m===n.effect.last&&(n.effect.last=m.prev),m.prev&&(m.prev.next=m.next),m.next&&(m.next.prev=m.prev),Ni(n,u,m),Ni(n,m,M),qa(m,M,t),u=m,h=[],d=[],l=Pa(u.next);continue}if(m!==l){if(c!==void 0&&c.has(m)){if(h.length<d.length){var w=d[0],S;u=w.prev;var R=h[0],T=h[h.length-1];for(S=0;S<h.length;S+=1)qa(h[S],w,t);for(S=0;S<d.length;S+=1)c.delete(d[S]);Ni(n,R.prev,T.next),Ni(n,u,R),Ni(n,T,w),l=w,u=T,v-=1,h=[],d=[]}else c.delete(m),qa(m,l,t),Ni(n,m.prev,m.next),Ni(n,m,u===null?n.effect.first:u.next),Ni(n,u,m),u=m;continue}for(h=[],d=[];l!==null&&l!==m;)(c??=new Set).add(l),d.push(l),l=Pa(l.next);if(l===null)continue}(m.f&On)===0&&h.push(m),u=m,l=Pa(m.next)}if(n.outrogroups!==null){for(const I of n.outrogroups)I.pending.size===0&&(cu(n,Jl(I.done)),n.outrogroups?.delete(I));n.outrogroups.size===0&&(n.outrogroups=null)}if(l!==null||c!==void 0){var _=[];if(c!==void 0)for(m of c)(m.f&Rn)===0&&_.push(m);for(;l!==null;)(l.f&Rn)===0&&l!==n.fallback&&_.push(l),l=Pa(l.next);var b=_.length;if(b>0){var F=(i&np)!==0&&a===0?t:null;if(s){for(v=0;v<b;v+=1){var C=_[v].nodes?.a;C?.measure(),C?.capture_size()}for(v=0;v<b;v+=1)_[v].nodes?.a?.set_position();for(v=0;v<b;v+=1)_[v].nodes?.a?.set_transform()}pg(n,_,F)}}s&&ro(()=>{if(f!==void 0)for(m of f)m.nodes?.a?.apply()})}function gg(n,e,t,i,r,s,a,o){var l=(a&Iv)!==0?(a&Uv)===0?S0(t,!1,!1):Il(t):null,c=(a&Nv)!==0?Il(r):null;return{v:l,i:c,e:Gr(()=>(s(e,l??t,c??r,o),()=>{n.delete(i)}))}}function qa(n,e,t){if(n.nodes)for(var i=n.nodes.start,r=n.nodes.end,s=e&&(e.f&On)===0?e.nodes.start:t;i!==null;){var a=Ao(i);if(Ql(s,i),i===r)return;i=a}}function Ni(n,e,t){e===null?n.effect.first=t:e.next=t,t===null?n.effect.last=e:t.prev=e}function _g(n,e,t){var i=new Tf(n);Ro(()=>{var r=e()??null;i.ensure(r,r&&(s=>t(s,r)))},Vr)}const xg=()=>performance.now(),fr={tick:n=>requestAnimationFrame(n),now:()=>xg(),tasks:new Set};function Kp(){const n=fr.now();fr.tasks.forEach(e=>{e.c(n)||(fr.tasks.delete(e),e.f())}),fr.tasks.size!==0&&fr.tick(Kp)}function Mg(n){let e;return fr.tasks.size===0&&fr.tick(Kp),{promise:new Promise(t=>{fr.tasks.add(e={c:n,f:t})}),abort(){fr.tasks.delete(e)}}}function Do(n,e){Mf(()=>{n.dispatchEvent(new CustomEvent(e))})}function Sg(n){if(n==="float")return"cssFloat";if(n==="offset")return"cssOffset";if(n.startsWith("--"))return n;const e=n.split("-");return e.length===1?e[0]:e[0]+e.slice(1).map(t=>t[0].toUpperCase()+t.slice(1)).join("")}function mc(n){const e={},t=n.split(";");for(const i of t){const[r,s]=i.split(":");if(!r||s===void 0)break;const a=Sg(r.trim());e[a]=s.trim()}return e}const yg=n=>n;function ji(n,e,t,i){var r=(n&Gv)!==0,s=(n&Hv)!==0,a=r&&s,o=(n&Vv)!==0,l=a?"both":r?"in":"out",c,u=e.inert,f=e.style.overflow,h,d;function g(){return Mf(()=>c??=t()(e,i?.()??{},{direction:l}))}var x={is_global:o,in(){if(e.inert=u,!r){d?.abort(),d?.reset?.();return}s||h?.abort(),h=uu(e,g(),d,1,()=>{Do(e,"introstart")},()=>{Do(e,"introend"),h?.abort(),h=c=void 0,e.style.overflow=f})},out(w){if(!s){w?.(),c=void 0;return}e.inert=!0,d=uu(e,g(),h,0,()=>{Do(e,"outrostart")},()=>{Do(e,"outroend"),w?.()})},stop:()=>{h?.abort(),d?.abort()}},m=Ut;if((m.nodes.t??=[]).push(x),r&&lu){var v=o;if(!v){for(var M=m.parent;M&&(M.f&Vr)!==0;)for(;(M=M.parent)&&(M.f&Si)===0;);v=!M||(M.f&Mr)!==0}v&&gf(()=>{bi(()=>x.in())})}}function uu(n,e,t,i,r,s){var a=i===1,o=!1;if(Ev(e)){var l;return ro(()=>{if(!o){var M=e({direction:a?"in":"out"});l=uu(n,M,t,i,r,s)}}),{abort:()=>{o=!0,l?.abort()},deactivate:()=>l?.deactivate(),reset:()=>l?.reset(),t:()=>l?.t()??1-i}}t?.deactivate();const{delay:c=0,duration:u=0,css:f,tick:h,easing:d=yg}=e??{};var g,x=()=>1-i;function m(){x=()=>i,h?.(i,1-i),s()}function v(){r();var M=t?.t()??1-i;t?.abort();var w=i-M,S=u*Math.abs(w);if(!S){if(f&&!a){var R=mc(f(i,1-i));g=n.animate([R],{duration:0,fill:"forwards"})}m();return}var T=[],_=!1;if(f)for(var b=Math.ceil(S/16.666666666666668),F=0;F<=b;F+=1){var C=M+w*d(F/b),I=mc(f(C,1-C));T.push(I),_||=I.overflow==="hidden"}_&&(n.style.overflow="hidden"),x=()=>{var U=g.currentTime;return M+w*d(U/S)},h&&Mg(()=>{if(g.playState!=="running")return!1;var U=x();return h(U,1-U),!0}),g=n.animate(T,{duration:S,fill:"forwards"}),g.onfinish=m}return!u&&!c?v():ro(()=>{if(!o){var M=[];if(a&&t===void 0&&(h&&h(0,1),f)){var w=mc(f(0,1));M.push(w,w)}g=n.animate(M,{duration:c,fill:"forwards"}),g.onfinish=()=>{g.cancel(),v()}}}),{abort:()=>{o=!0,g&&(g.cancel(),g.effect=null,g.onfinish=_s)},deactivate:()=>{s=_s},reset:()=>{i===0&&h?.(1,0)},t:()=>x()}}function ln(n,e,t){gf(()=>{var i=bi(()=>e(n,t?.())||{});if(t&&i?.update){var r=!1,s={};Tp(()=>{var a=t();qp(a),r&&ap(s,a)&&(s=a,i.update(a))}),r=!0}if(i?.destroy)return()=>i.destroy()})}function ot(n,e,t,i,r,s){var a=n[$c];if(a!==t||a===void 0||hf){var o=hg(t,i,s);o==null?vf(n,"class"):e?n.className=o:gp(n,"class",o),n[$c]=t}else if(s&&r!==s)for(var l in s){var c=!!s[l];(r==null||c!==!!r[l])&&D0(n,l,c)}return s}function Et(n,e,t,i){var r=n[Qc];if(r!==e||hf){var s=dg(e);s==null?vf(n,"style"):N0(n,s),n[Qc]=e}return i}const bg=Symbol("is custom element"),wg=Symbol("is html");function Yt(n,e,t,i){var r=Eg(n),s=r[e];s!==(r[e]=t)&&(t==null?vf(n,e):typeof t!="string"&&Tg(n).has(e)?n[e]=t:gp(n,e,t))}function Eg(n){return n[tp]??={[bg]:_p(n).includes("-"),[wg]:n.namespaceURI===Wv}}var Rh=new Map;function Tg(n){var e=C0(n,"is"),t=e||_p(n),i=Rh.get(t);if(i)return i;i=new Set,(!customElements||!(e||t.includes("-"))||customElements.get(e||t.toLowerCase()))&&Rh.set(t,i);for(var r,s=n,a=Element.prototype;a!==s;){r=Qd(s);for(var o in r)r[o].set&&o!=="innerHTML"&&o!=="textContent"&&o!=="innerText"&&i.add(o);s=uf(s)}return i}function vc(n,e){return n===e||n?.[ps]===e}function Xt(n=df(),e,t,i){var r=Kt.r,s=Ut;return gf(()=>{var a,o;return Tp(()=>{a=o,o=i?.()||[],bi(()=>{vc(t(...o),n)||(e(n,...o),a&&vc(t(...a),n)&&e(null,...a))})}),()=>{let l=s;for(;l!==r&&l.parent!==null&&l.parent.f&io;)l=l.parent;const c=()=>{o&&vc(t(...o),n)&&e(null,...o)},u=l.teardown;l.teardown=()=>{c(),u?.()}}}),n}function Ag(n=!1){const e=Kt,t=e.l.u;if(!t)return;let i=()=>qp(e.s);if(n){let r=0,s={};const a=sa(()=>{let o=!1;const l=e.s;for(const c in l)l[c]!==s[c]&&(s[c]=l[c],o=!0);return o&&r++,r});i=()=>p(a)}t.b.length&&Ep(()=>{Ch(e,i),Kc(t.b)}),Zn(()=>{const r=bi(()=>t.m.map(Tv));return()=>{for(const s of r)typeof s=="function"&&s()}}),t.a.length&&Zn(()=>{Ch(e,i),Kc(t.a)})}function Ch(n,e){if(n.l.s)for(const t of n.l.s)p(t);e()}let Uo=!1;function Rg(n){var e=Uo;try{return Uo=!1,[n(),Uo]}finally{Uo=e}}function Mt(n,e,t,i){var r=!ga||(t&Ov)!==0,s=(t&Bv)!==0,a=(t&kv)!==0,o=i,l=!0,c=void 0,u=()=>a&&r?(c??=sa(i),p(c)):(l&&(l=!1,o=a?bi(i):i),o);let f;if(s){var h=ps in n||Lv in n;f=Fr(n,e)?.set??(h&&e in n?w=>n[e]=w:void 0)}var d,g=!1;s?[d,g]=Rg(()=>n[e]):d=n[e],d===void 0&&i!==void 0&&(d=u(),f&&(r&&jv(),f(d)));var x;if(r?x=()=>{var w=n[e];return w===void 0?u():(l=!0,w)}:x=()=>{var w=n[e];return w!==void 0&&(o=void 0),w===void 0?o:w},r&&(t&zv)===0)return x;if(f){var m=n.$$legacy;return(function(w,S){return arguments.length>0?((!r||!S||m||g)&&f(S?x():w),w):x()})}var v=((t&Fv)!==0?sa:pf)(x);s&&p(v);var M=Ut;return(function(w,S){if(arguments.length>0){const R=S?p(v):r&&s?vi(w):w;return Ie(v,R),o!==void 0&&(o=R),w}return(M.f&hn)!==0?v.v:p(v)})}function xa(n){Kt===null&&Yv(),ga&&Kt.l!==null?Cg(Kt).m.push(n):Zn(()=>{const e=bi(n);if(typeof e=="function")return e})}function Cg(n){var e=n.l;return e.u??={a:[],b:[],m:[]}}y0();const Pg="5";typeof window<"u"&&((globalThis.__svelte??={}).v??=new Set).add(Pg);var Lg=ft('<rect x="4" y="4" width="6.5" height="6.5" rx="1.6"></rect><rect x="13.5" y="4" width="6.5" height="6.5" rx="1.6"></rect><rect x="4" y="13.5" width="6.5" height="6.5" rx="1.6"></rect><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1.6"></rect>',1),Ig=ft('<circle cx="11" cy="11" r="7"></circle><path d="m20 20-3.5-3.5"></path>',1),Ng=ft('<path d="M6 6l12 12M18 6 6 18"></path>'),Dg=ft('<rect x="2.5" y="6.5" width="19" height="11" rx="2"></rect><circle cx="12" cy="12" r="2.5"></circle><path d="M6 9.5v5M18 9.5v5"></path>',1),Ug=ft('<path d="M3.5 9.5 12 4.5l8.5 5M5 10v7M9.5 10v7M14.5 10v7M19 10v7M3.5 19.5h17"></path>'),Fg=ft('<rect x="2.5" y="6.5" width="19" height="11" rx="2"></rect><path d="M8 15c1.8-.9 2.4-3.6 4.6-4 1.5-.3 2.4.5 2.8 1.4"></path><path d="M6.5 9.5h.01M17.5 14.5h.01"></path>',1),Og=ft('<path d="M5 12h14M13.5 6.5 19 12l-5.5 5.5"></path>'),zg=ft('<path d="m5 12.5 4.5 4.5L19 7.5"></path>'),Bg=ft('<rect x="5" y="10.5" width="14" height="10" rx="2"></rect><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5"></path>',1),kg=ft('<circle cx="12" cy="12" r="8.5"></circle><path d="M12 7.5V12l3 2"></path>',1),Gg=ft('<path d="m12 3.5 8.5 4.5-8.5 4.5L3.5 8z"></path><path d="m3.5 12 8.5 4.5 8.5-4.5M3.5 16l8.5 4.5 8.5-4.5"></path>',1),Hg=ft('<path d="m6 9 6 6 6-6"></path>'),Vg=ft('<path d="M12 5v14M5 12h14"></path>'),Wg=ft('<path d="M5 12h14"></path>'),Xg=ft('<circle cx="12" cy="12" r="8.5"></circle><path d="M12 11v5M12 8h.01"></path>',1),qg=ft('<path d="M14.5 6.5a4 4 0 0 0-5.3 5L3.5 17.2a1.8 1.8 0 0 0 2.5 2.5l5.8-5.7a4 4 0 0 0 5-5.3l-2.4 2.4-2.2-.5-.5-2.2z"></path>'),Yg=ft('<path d="M13.5 9.5 5 18a1.8 1.8 0 0 0 2.5 2.5L16 12"></path><path d="M9.5 5.5c2.5-2 6-2 8.5.5l2.5 2.5-4 4-2.5-2.5-1.5.2-1.3-1.3.2-1.4z"></path>',1),Zg=ft('<path d="M12 19.5S4 15 4 9.3A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 8 2.3c0 5.7-8 10.2-8 10.2z"></path>'),Jg=ft('<rect x="4" y="4" width="16" height="16" rx="3"></rect><path d="M12 8.5v7M8.5 12h7"></path>',1),Kg=ft('<path d="M3.5 7.5h16l1 3h-8.3l-.9 2.4a2 2 0 0 1-1.9 1.3H8.3L7.2 18.5H4l1.4-6L3.5 10.3z"></path><path d="M10.2 10.5v1.6"></path>',1),$g=ft('<path d="M7 3.5v6.5a2 2 0 0 0 4 0V3.5M9 12v8.5M9 3.5v5"></path><path d="M16.5 20.5v-7M16.5 13.5c-1.5 0-2-1.8-2-4.5s.8-5.5 2-5.5 2 2.8 2 5.5-.5 4.5-2 4.5z"></path>',1),Qg=ft('<path d="M9.5 3.5h5M10.5 3.5v6L5.2 18a1.7 1.7 0 0 0 1.5 2.5h10.6a1.7 1.7 0 0 0 1.5-2.5l-5.3-8.5v-6"></path><path d="M7.8 14.5h8.4"></path>',1),jg=ft('<path d="m8.5 4-5 3 2 4 2-1v10h9V10l2 1 2-4-5-3a3.5 3.5 0 0 1-7 0z"></path>'),e_=ft('<path d="M7 4.5h10l3.5 5L12 20 3.5 9.5z"></path><path d="M3.5 9.5h17M9.5 9.5 12 20l2.5-10.5-2-5"></path>',1),t_=ft('<path d="M4 16.5v-4l2-5.5h12l2 5.5v4zM4 12.5h16"></path><path d="M6 16.5v2M18 16.5v2M7.5 14.5h.01M16.5 14.5h.01"></path>',1),n_=ft('<circle cx="8" cy="15" r="4"></circle><path d="m11 12 8.5-8.5M16 7l2.5 2.5"></path>',1),i_=ft('<path d="m12 3.8 2.5 5.1 5.6.8-4 3.9.9 5.6-5-2.6-5 2.6.9-5.6-4-3.9 5.6-.8z"></path>'),r_=ft('<path d="M4 11 12 4.5 20 11M6 9.5V19h12V9.5"></path><path d="M10 19v-5h4v5"></path>',1),s_=ft('<circle cx="9" cy="8.5" r="3"></circle><path d="M3.5 19c.3-3.2 2.4-5 5.5-5s5.2 1.8 5.5 5"></path><path d="M15.5 5.8a3 3 0 0 1 0 5.4M17 14.3c2 .6 3.2 2.200 3.500 4.700"></path>',1),Ph=ft('<path d="m12 3 8.5 4.5v9L12 21l-8.5-4.5v-9z"></path><path d="m3.5 7.5 8.5 4.5 8.5-4.5M12 12v9"></path>',1),a_=ft('<path d="M5 8.5h14l1 11.5H4z"></path><path d="M8.5 11V7a3.5 3.5 0 0 1 7 0v4"></path>',1),o_=ft('<rect x="3.5" y="4" width="17" height="15" rx="2"></rect><circle cx="12" cy="11.5" r="3.5"></circle><path d="M12 8v1.5M12 13.5V15M8.5 11.5H10M14 11.5h1.5M6.5 19v1.5M17.5 19v1.5"></path>',1),l_=ft('<path d="M12 3.5 5 6v5.5c0 4.5 3 7.5 7 9 4-1.5 7-4.5 7-9V6z"></path>'),c_=ft('<path d="M12 19V5.5M6.5 11 12 5.5l5.5 5.5"></path>'),u_=ft('<path d="M4.5 11V9.5a3 3 0 0 1 3-3h11M15.5 3.5l3 3-3 3M19.5 13v1.5a3 3 0 0 1-3 3h-11M8.5 20.5l-3-3 3-3"></path>'),f_=ft('<rect x="3" y="7" width="18" height="11" rx="4"></rect><path d="M8 10.5v4M6 12.5h4M15 11.5h.01M17.5 13.5h.01"></path>',1),h_=ft('<rect x="6.5" y="6.5" width="11" height="11" rx="2"></rect>'),d_=ft('<rect x="4" y="9" width="16" height="11" rx="1.6"></rect><path d="M3 9h18M12 9v11M12 9C9.5 9 7 8 7 5.9 7 4.7 7.9 4 9 4c1.800 0 3 2.400 3 5zM12 9c2.500 0 5-1 5-3.100C17 4.700 16.100 4 15 4c-1.800 0-3 2.400-3 5z"></path>',1),p_=ft('<circle cx="12" cy="12" r="8.5"></circle><circle cx="12" cy="12" r="5"></circle><path d="M12 10v4"></path>',1),m_=ft('<path d="M3.5 7.5h17V11a1.500 1.500 0 0 0 0 3v3.500h-17V14a1.500 1.500 0 0 0 0-3z"></path><path d="M14.500 7.500v10" stroke-dasharray="2 2"></path>',1),v_=ft('<circle cx="12" cy="12" r="8.5"></circle><circle cx="12" cy="12" r="1.8"></circle><path d="M12 3.5v6.700M12 13.800v6.700M3.500 12h6.700M13.800 12h6.700M6 6l4.700 4.700M13.300 13.300 18 18M18 6l-4.700 4.700M10.700 13.300 6 18"></path>',1),g_=ft('<rect x="8" y="4" width="11" height="15" rx="1.8"></rect><path d="M5.500 7.500 5 18.500a1.800 1.800 0 0 0 1.700 2h8"></path>',1),__=ft('<path d="M8.500 9a3.500 3.500 0 1 1 5 3.200c-1 .5-1.500 1.200-1.500 2.300M12 18h.01"></path>'),x_=ft('<path d="M12 4 3 19.5h18z"></path><path d="M12 10v4.5M12 17h.01"></path>',1),M_=ft('<svg class="icon svelte-13so817" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><!></svg>');function yr(n,e){let t=Mt(e,"size",3,null);var i=M_(),r=oe(i);{var s=E=>{var N=Lg();re(E,N)},a=E=>{var N=Ig();re(E,N)},o=E=>{var N=Ng();re(E,N)},l=E=>{var N=Dg();re(E,N)},c=E=>{var N=Ug();re(E,N)},u=E=>{var N=Fg();re(E,N)},f=E=>{var N=Og();re(E,N)},h=E=>{var N=zg();re(E,N)},d=E=>{var N=Bg();re(E,N)},g=E=>{var N=kg();re(E,N)},x=E=>{var N=Gg();re(E,N)},m=E=>{var N=Hg();re(E,N)},v=E=>{var N=Vg();re(E,N)},M=E=>{var N=Wg();re(E,N)},w=E=>{var N=Xg();re(E,N)},S=E=>{var N=qg();re(E,N)},R=E=>{var N=Yg();re(E,N)},T=E=>{var N=Zg();re(E,N)},_=E=>{var N=Jg();re(E,N)},b=E=>{var N=Kg();re(E,N)},F=E=>{var N=$g();re(E,N)},C=E=>{var N=Qg();re(E,N)},I=E=>{var N=jg();re(E,N)},U=E=>{var N=e_();re(E,N)},D=E=>{var N=t_();re(E,N)},O=E=>{var N=n_();re(E,N)},k=E=>{var N=i_();re(E,N)},ne=E=>{var N=r_();re(E,N)},H=E=>{var N=s_();re(E,N)},fe=E=>{var N=Ph();re(E,N)},$=E=>{var N=a_();re(E,N)},ae=E=>{var N=o_();re(E,N)},we=E=>{var N=l_();re(E,N)},ce=E=>{var N=c_();re(E,N)},ve=E=>{var N=u_();re(E,N)},q=E=>{var N=f_();re(E,N)},ue=E=>{var N=h_();re(E,N)},de=E=>{var N=d_();re(E,N)},Se=E=>{var N=p_();re(E,N)},B=E=>{var N=m_();re(E,N)},j=E=>{var N=v_();re(E,N)},V=E=>{var N=g_();re(E,N)},Q=E=>{var N=__();re(E,N)},G=E=>{var N=x_();re(E,N)},J=E=>{var N=Ph();re(E,N)};at(r,E=>{e.name==="grid"?E(s):e.name==="search"?E(a,1):e.name==="x"?E(o,2):e.name==="cash"?E(l,3):e.name==="bank"?E(c,4):e.name==="dirty"?E(u,5):e.name==="arrow"?E(f,6):e.name==="check"?E(h,7):e.name==="lock"?E(d,8):e.name==="clock"?E(g,9):e.name==="stack"?E(x,10):e.name==="chev-down"?E(m,11):e.name==="plus"?E(v,12):e.name==="minus"?E(M,13):e.name==="info"?E(w,14):e.name==="wrench"?E(S,15):e.name==="hammer"?E(R,16):e.name==="heart"?E(T,17):e.name==="medical"?E(_,18):e.name==="pistol"?E(b,19):e.name==="food"?E(F,20):e.name==="flask"?E(C,21):e.name==="shirt"?E(I,22):e.name==="gem"?E(U,23):e.name==="car"?E(D,24):e.name==="key"?E(O,25):e.name==="star"?E(k,26):e.name==="home"?E(ne,27):e.name==="users"?E(H,28):e.name==="box"?E(fe,29):e.name==="bag"?E($,30):e.name==="vault"?E(ae,31):e.name==="shield"?E(we,32):e.name==="up"?E(ce,33):e.name==="repeat"?E(ve,34):e.name==="game"?E(q,35):e.name==="stop"?E(ue,36):e.name==="gift"?E(de,37):e.name==="coin"?E(Se,38):e.name==="ticket"?E(B,39):e.name==="wheel"?E(j,40):e.name==="cards"?E(V,41):e.name==="question"?E(Q,42):e.name==="alert"?E(G,43):E(J,-1)})}$e(()=>Et(i,t()?`width:calc(${t()} * var(--u));height:calc(${t()} * var(--u))`:"")),re(n,i)}var S_=Ue('<img alt="" draggable="false"/>'),y_=Ue('<span class="svelte-hr476q"> </span>'),b_=Ue('<div class="ph svelte-hr476q"><!></div>'),w_=Ue('<div class="pic svelte-hr476q"><!></div>');function E_(n,e){It(e,!0);let t=Mt(e,"src",3,null),i=Mt(e,"srcs",3,null),r=Mt(e,"label",3,""),s=Mt(e,"glyph",3,null),a=Mt(e,"fit",3,"contain"),o=Mt(e,"eager",3,!1);const l=Ee(()=>(i()&&i().length?i():t()?[t()]:[]).filter(Boolean)),c=Ee(()=>p(l).join("|")),u=Ee(()=>(Array.from(String(r()||"").trim())[0]||"?").toUpperCase());let f=tt(0),h=tt(!1);Ep(()=>{p(c),Ie(f,0),Ie(h,!1)});const d=Ee(()=>p(l)[p(f)]);function g(){Ie(h,!1),Ie(f,p(f)+1)}function x(S){S.complete&&S.naturalWidth>0&&Ie(h,!0)}var m=w_(),v=oe(m);{var M=S=>{var R=en(),T=Lt(R);Af(T,()=>p(d),_=>{var b=S_();let F;ln(b,C=>x?.(C)),$e(()=>{Yt(b,"src",p(d)),Yt(b,"loading",o()?"eager":"lazy"),Yt(b,"decoding",o()?"sync":"async"),Et(b,`object-fit:${a()??""}`),F=ot(b,1,"svelte-hr476q",null,F,{loaded:p(h)})}),Vn("load",b,()=>Ie(h,!0)),Vn("error",b,g),re(_,b)}),re(S,R)},w=S=>{var R=b_(),T=oe(R);{var _=F=>{yr(F,{get name(){return s()}})},b=F=>{var C=y_(),I=st(C,!0);$e(()=>it(I,p(u))),re(F,C)};at(T,F=>{s()?F(_):F(b,-1)})}re(S,R)};at(v,S=>{p(d)?S(M):S(w,-1)})}re(n,m),Nt()}const ds=typeof window.GetParentResourceName=="function",T_=ds?window.GetParentResourceName():"raven_itemset";async function rr(n,e={}){if(!ds)return{ok:!0};try{return await(await fetch(`https://${T_}/${n}`,{method:"POST",headers:{"Content-Type":"application/json; charset=UTF-8"},body:JSON.stringify(e)})).json()}catch{return{ok:!1}}}function A_(n){const e=t=>{t.data&&typeof t.data.action=="string"&&n(t.data)};return window.addEventListener("message",e),()=>window.removeEventListener("message",e)}let R_=0;const Ma=n=>(e,t,i={})=>({id:++R_,kind:n,name:e,label:t,count:1,rarity:1,chance:1,...i}),zt=Ma("item"),qt=(n,e={})=>Ma("account")("money","Cash",{count:n,...e}),La=Ma("weapon"),Cr=Ma("vehicle"),Ia=(n="Nothing",e={})=>Ma("nothing")("nothing",n,e),Cs=n=>[{id:"account:money",kind:"account",name:"money",label:"Cash",count:n}],is=(n,e)=>[{id:`item:${n}`,kind:"item",name:n,label:e,count:1}],C_={kind:"random",most:10,skip:!0,always:[],limits:[],cost:[]},Ya={reel:{title:"Street case",set:{name:"street_case",label:"Street case",description:"A legendary prize after 40 at the latest",style:"reel",icon:"box",cost:is("street_case","Street case"),prizes:[zt("bread","Bread",{count:3,chance:40}),zt("bandage","Bandage",{count:2,chance:30}),zt("fixkit","Repair kit",{rarity:2,chance:18}),qt(3e3,{most:8e3,rarity:3,chance:9}),La("WEAPON_PISTOL","Pistol",{ammo:50,rarity:4,chance:2}),Cr("sultan","Sultan",{rarity:4,chance:1})]},state:{points:27},held:{"item:street_case":14},targets:[4,5],after:40},slot:{title:"Lucky slots",set:{name:"lucky_slots",label:"Lucky slots",style:"slot",icon:"game",slot:{reels:3,rows:3},cost:Cs(500),prizes:[Ia("Nothing",{chance:70}),qt(1e3,{chance:20}),qt(2500,{rarity:2,chance:7}),qt(1e4,{rarity:3,chance:2.5}),qt(1e5,{rarity:5,chance:.5})]},held:{"account:money":18450}},capsule:{title:"Gachapon",tabs:[{index:1,label:"Street series"},{index:2,label:"Crown series"}],set:{name:"gacha_street",label:"Street series",style:"capsule",icon:"coin",cost:Cs(1e3),prizes:[zt("bread","Bread",{count:2,chance:35}),zt("water","Water",{count:2,chance:35}),zt("bandage","Bandage",{rarity:2,chance:20}),zt("medikit","First aid kit",{rarity:3,chance:8}),Cr("bmx","BMX",{rarity:4,chance:1}),Cr("sanchez","Sanchez",{rarity:4,chance:1})]},state:{points:41},held:{"account:money":18450},targets:[4,5],after:60,choose:!0},crown:{title:"Gachapon",tabs:[{index:1,label:"Street series"},{index:2,label:"Crown series"}],tab:2,set:{name:"gacha_crown",label:"Crown series",style:"capsule",icon:"coin",cost:Cs(5e3),prizes:[zt("bandage","Bandage",{count:3,chance:60}),zt("fixkit","Repair kit",{count:2,rarity:2,chance:35}),qt(25e3,{rarity:3,chance:4.9}),Cr("adder","Adder",{rarity:5,chance:.1,stock:1})]},held:{"account:money":18450}},wheel:{title:"Wheel of fortune",set:{name:"fortune_wheel",label:"Wheel of fortune",style:"wheel",icon:"wheel",most:1,limits:[{count:1,per:"player"}],prizes:[Ia("Not today",{chance:25}),qt(500,{chance:25}),zt("bread","Bread",{count:10,chance:20}),qt(2e3,{rarity:2,chance:15}),zt("medikit","First aid kit",{count:2,rarity:2,chance:10}),qt(2e4,{rarity:3,chance:4}),Cr("sultan","Sultan",{rarity:4,chance:1})]},state:{limits:[{used:0,left:0}]}},cards:{title:"Tarot deck",set:{name:"tarot_deck",label:"Tarot deck",description:"Three cards, never the same twice",style:"cards",icon:"cards",rolls:3,cost:is("tarot_deck","Tarot deck"),prizes:[zt("bread","Bread",{count:5,chance:30}),zt("water","Water",{count:5,chance:30}),zt("bandage","Bandage",{count:5,chance:20}),Ma("list")("tools","Tools",{rarity:2,chance:14}),qt(1e4,{rarity:3,chance:6})]},held:{"item:tarot_deck":3}},scratch:{title:"Scratch ticket",set:{name:"scratch_ticket",label:"Scratch ticket",description:"Scratch the silver off",style:"scratch",icon:"ticket",cost:is("scratch_ticket","Scratch ticket"),prizes:[Ia("No luck",{chance:60}),qt(500,{chance:28}),qt(2500,{rarity:2,chance:10}),qt(5e4,{rarity:3,chance:1.9}),qt(5e5,{rarity:5,chance:.1})]},held:{"item:scratch_ticket":5}},sticks:{title:"Fortune sticks",set:{name:"fortune_sticks",label:"Fortune sticks",description:"Shake the cup and read what falls out",style:"sticks",icon:"star",cost:Cs(200),prizes:[Ia("Wait for a better day",{chance:40}),zt("water","A calm day",{count:3,chance:30}),qt(800,{label:"Money finds you",rarity:2,chance:25}),qt(7777,{label:"Great fortune",rarity:3,chance:5})]},held:{"account:money":18450}},board:{title:"Ticket board",set:{name:"ticket_board",label:"Ticket board",description:"Every ticket is there only once",style:"board",icon:"ticket",pool:!0,cost:Cs(1500),last:qt(25e3,{rarity:4}),prizes:[zt("bread","Bread",{count:5,chance:58,stock:60,left:39}),zt("bandage","Bandage",{count:5,rarity:2,chance:27,stock:25,left:18}),qt(1e4,{rarity:3,chance:12,stock:12,left:8}),Cr("sultan","Sultan",{rarity:4,chance:3,stock:3,left:2})]},held:{"account:money":18450}},box:{title:"Starter box",set:{name:"starter_box",label:"Starter box",description:"Everything a new citizen needs",kind:"all",style:"box",icon:"gift",most:5,cost:is("starter_box","Starter box"),prizes:[zt("bread","Bread",{count:5,chance:100}),zt("water","Water",{count:5,chance:100}),qt(2500,{chance:100}),zt("bandage","Bandage",{count:3,rarity:2,chance:100}),zt("medikit","First aid kit",{rarity:3,chance:25})]},held:{"item:starter_box":2}},choose:{title:"Weapon crate",set:{name:"weapon_crate",label:"Weapon crate",description:"Take one of these",kind:"pick",pick:1,style:"choose",icon:"shield",most:1,cost:is("weapon_crate","Weapon crate"),prizes:[La("WEAPON_BAT","Baseball Bat"),La("WEAPON_KNIFE","Knife",{rarity:2,chance:0,owned:!0}),La("WEAPON_PISTOL","Pistol",{ammo:24,rarity:4})]},held:{"item:weapon_crate":1}},lootbox:{title:"Supply box",set:{name:"supply_box",label:"Supply box",description:"Four things in every box",style:"lootbox",icon:"box",rolls:4,cost:is("supply_box","Supply box"),prizes:[zt("bread","Bread",{count:5,chance:38}),zt("water","Water",{count:5,chance:30}),qt(5e3,{rarity:2,chance:18}),zt("medikit","First aid kit",{rarity:3,chance:11}),La("WEAPON_PISTOL","Pistol",{ammo:50,rarity:4,chance:3})]},state:{points:12},held:{"item:supply_box":6},targets:[4],after:30},gate:{title:"The old gate",set:{name:"old_gate",label:"The old gate",description:"Whatever is behind it is yours",style:"gate",icon:"key",cost:is("gate_key","Gate key"),prizes:[zt("bandage","Bandage",{count:5,chance:40}),zt("fixkit","Repair kit",{count:2,chance:26}),qt(1e4,{rarity:2,chance:20}),zt("medikit","First aid kit",{count:3,rarity:3,chance:9}),Cr("sanchez","Sanchez",{rarity:4,chance:4}),Cr("adder","Adder",{rarity:5,chance:1,stock:1})]},state:{points:33},held:{"item:gate_key":3},targets:[4,5],after:50},coin:{title:"Heads or tails",set:{name:"coin_toss",label:"Heads or tails",description:"Call the side before it lands",style:"coin",icon:"coin",most:5,cost:Cs(1e3),prizes:[Ia("The other side",{chance:55}),qt(2e3,{chance:40}),qt(1e4,{rarity:3,chance:5})]},held:{"account:money":18450}},waiting:{title:"Street case",like:"reel",state:{waiting:3,points:27}}},P_=[{name:"common",label:"Common",color:"#8b93a7"},{name:"rare",label:"Rare",color:"#3d9bff"},{name:"epic",label:"Epic",color:"#a76bff"},{name:"legendary",label:"Legendary",color:"#ffb340"},{name:"mythic",label:"Mythic",color:"#3fe0c5"}],L_=Object.keys(Ya);function I_(n,e=0){const t={...Ya[n].like?Ya[Ya[n].like]:{},...Ya[n]},i={...C_,...t.set},r=Array.from({length:e},(s,a)=>zt(`thing_${a}`,`Thing ${a+1}`,{count:a+1,rarity:1+a%4,chance:4}));return i.kind==="pick"?i.always=[...i.always,...r]:i.prizes=[...i.prizes,...r],e&&(i.many=!0),t.targets&&(i.guarantee={after:t.after,choose:t.choose,targets:t.targets.map(s=>i.prizes[s].id)}),JSON.parse(JSON.stringify({action:"open",set:i,title:t.title,tabs:t.tabs??[],tab:t.tab??1,held:t.held??{},state:{left:i.prizes.filter(s=>s.stock).map(s=>[s.id,s.left??s.stock]),chances:i.prizes.filter(s=>s.chance>0).map(s=>[s.id,s.chance]),owned:i.prizes.filter(s=>s.owned).map(s=>s.id),limits:[],...t.state},options:{speed:1,each:!1,showOnly:!1},rarities:P_,big:"legendary",images:"",vehicles:"",icons:{money:"cash",bank:"bank",black_money:"dirty"},customs:{}}))}function N_(n,e,t,i){const{set:r,state:s}=n,a=new Map(s.chances),o=()=>{if(i)return r.prizes.find(f=>f.rarity>=i)??r.prizes[0];let u=Math.random()*[...a.values()].reduce((f,h)=>f+h,0);return r.prizes.find(f=>(u-=a.get(f.id)??0)<0)??r.prizes[0]},l=[];for(let u=0;u<e;u++)if(r.kind==="all")l.push(...r.prizes.filter(f=>Math.random()*100<f.chance));else if(r.kind==="pick")l.push(...t.map(f=>r.prizes[f-1]));else if(r.many)l.push(...r.prizes);else for(let f=0;f<(r.rolls??1);f++)l.push(o());l.push(...r.always);const c={...s,points:s.points==null?void 0:(s.points+e)%r.guarantee.after};return c.left=s.left.map(([u,f])=>[u,Math.max(0,f-l.filter(h=>h.id===u).length)]),s.limits.length&&(c.limits=[{used:1,left:36120}]),{action:"drawn",results:l.map(u=>({top:u.id,prize:u,count:u.count})),state:c}}const D_={close:"Close",go:{box:"Open",reel:"Open",choose:"Take it",cards:"Deal the cards",scratch:"Get a card",slot:"Spin",capsule:"Insert and turn",wheel:"Spin the wheel",sticks:"Shake",board:"Draw a ticket",lootbox:"Open",gate:"Open the gate",coin:"Toss"},credit:"Credit",bet:"Bet",win:"Win",heads:"Heads",tails:"Tails",call:"Your call",again:"Again",skip:"Skip",done:"Done",choose:"Choose %s",chosen:"%s of %s chosen",always:"Always",price:"Price",free:"Free",have:"You have %s",missing:"%s missing",amount:"Amount",max:"Max",guarantee:"Guaranteed in %s",guarantee_next:"The next one is guaranteed",guarantee_of:"%s of %s",lock_pick:"Choose the prize you want from the guarantee",locked:"Your guaranteed prize",lock:"Lock this one",only_one:"The only one on the server",left:"%s left",gone:"Gone",left_total:"%s of %s left",last:"Last one",last_prize:"The last ticket also gets",guaranteed:"Guaranteed",limit_left:"%s of %s left",limit_again:"Again in %s",limit_over:"Used up",owned:"You have this",unknown:"Unknown",nothing:"Nothing",nothing_title:"Not this time",you_got:"You got",waiting:"%s things wait for you",waiting_hint:"Make room, then take them",take_waiting:"Take them",flip_one:"Choose a card",flip_rest:"Turn over all of them",scratch_hint:"Scratch here",ticket_hint:"Choose a ticket",sold_out:"Nothing left",rounds:"Ammo %s",idle_soon:"Closes in %s seconds",d:"d",h:"h",m:"m",s:"s"},$p=new Intl.NumberFormat("en-US");function Js(n){return $p.format(Math.floor(Number(n)||0))}function ea(n){n=Math.floor(Number(n)||0);const e=Math.abs(n);if(e<1e5)return $p.format(n);const[t,i]=e<1e6?[1e3,"K"]:e<1e9?[1e6,"M"]:[1e9,"B"];return`${n<0?"-":""}${(Math.floor(e/t*10)/10).toFixed(1).replace(/\.0$/,"")}${i}`}function Qp(n){return n=Number(n)||0,n>0&&n<.01?"<0.01%":`${Number(n.toFixed(n>=10?1:2))}%`}function zn(n,...e){let t=0;return String(n??"").replace(/%[sd]/g,()=>String(e[t++]??""))}function U_(n,e={}){n=Math.max(0,Math.ceil(n));const t=(a,o)=>`${a}${e[o]??o}`,i=Math.floor(n/86400),r=Math.floor(n%86400/3600),s=Math.floor(n%3600/60);return i>0?`${t(i,"d")} ${t(r,"h")}`:r>0?`${t(r,"h")} ${t(s,"m")}`:s>0?`${t(s,"m")} ${t(n%60,"s")}`:t(n,"s")}function rn(n){return Array.isArray(n)?n:[]}function F_(n,e,t){const i=String((n.kind==="vehicle"?t:e)||"").replace(/\/+$/,""),r=n.image?[/[/:]/.test(n.image)?n.image:`${i}/${n.image}`]:[];return n.kind==="nothing"||n.kind==="list"||!n.name?r:[...r,`${i}/${n.name}.png`]}function O_(n,e,t){return n.kind==="account"?e?.[n.name]??"cash":n.kind==="custom"?t?.[n.name]?.icon??"star":n.kind==="vehicle"?"car":n.kind==="list"?"gift":n.kind==="nothing"?"x":null}function Sa(n,e=n.count,t=null){if(["nothing","vehicle","weapon","list"].includes(n.kind))return"";const i=t>e?`${ea(e)}-${ea(t)}`:ea(e);return n.kind==="account"?`$${i}`:e>1||t>e?`x${i}`:""}function Rf(n){return new Map(rn(n).map(([e,t])=>[e,t]))}function Cf(n,e){return rn(n)[(Number(e)||1)-1]??{name:"common",label:"",color:"#8b93a7"}}function z_(n,e){const t=rn(n).findIndex(i=>i.name===e);return t<0?1:t+1}function Xr(n){return(n.prize.kind==="nothing"?0:n.prize.rarity??1)+(n.last?.5:0)}function Fl(n){return rn(n).reduce((e,t)=>!e||Xr(t)>Xr(e)?t:e,null)}function fo(n){const e=new Map;for(const t of rn(n)){const{kind:i,name:r,label:s}=t.prize,a=i==="vehicle"||i==="weapon"||i==="nothing",o=`${i}:${r}:${s}`,l=e.get(o);l?(a?l.times+=1:l.count+=t.count,l.guaranteed=l.guaranteed||t.guaranteed,l.last=l.last||t.last):e.set(o,{...t,times:1})}return[...e.values()].sort((t,i)=>Xr(i)-Xr(t))}function fu(n,e){if(!n?.pool)return null;const t=Rf(e?.left),i=rn(n.prizes);return{left:i.reduce((r,s)=>r+(t.get(s.id)??0),0),of:i.reduce((r,s)=>r+(s.stock??0),0)}}function Pf(n,e,t=0){return rn(n?.limits).map((i,r)=>{const s=rn(e?.limits)[r];if(!s)return null;const a=s.left>0&&s.left-t<=0,o=Math.max(0,i.count-(a?0:s.used));return{count:i.count,per:i.per,left:o,wait:o===0&&s.left>0?s.left-t:0,over:o===0&&!(s.left>0)}}).filter(Boolean).sort((i,r)=>i.left-r.left||r.over-i.over||r.wait-i.wait)}function jp(n,e){return rn(n).reduce((t,i)=>Math.min(t,Math.floor((e?.[i.id]??0)/i.count)),1/0)}function B_(n,e,t,i=0){if(!n)return 0;if(e?.free!=null)return Math.min(n.most,e.free);const r=Pf(n,e,i)[0],s=fu(n,e);return Math.max(0,Math.min(n.most,jp(n.cost,t),r?r.left:1/0,s?s.left:1/0))}function k_(n,e,t,i,r=0){if(e?.waiting>0)return{kind:"waiting"};if(rn(e?.chances).length===0)return{kind:"sold_out"};if(e?.free!=null){if(e.free<1)return{kind:"done"}}else{const s=Pf(n,e,r)[0];if(s?.over)return{kind:"limit_over"};if(s?.left===0)return{kind:"limit_again",wait:s.wait};if(jp(n.cost,t)<1)return{kind:"missing"}}return n.kind==="pick"&&i.length!==n.pick?{kind:"pick"}:{kind:"ready"}}function G_(n,e){const t=n?.guarantee;if(!t)return null;const i=Math.min(t.after-1,Number(e?.points)||0);return{points:i,after:t.after,left:t.after-i,next:i>=t.after-1,choose:t.choose===!0}}function ho(n,e,t=Math.random){const i=rn(n).filter(o=>(e.get(o.id)??0)>0),r=i.length>0?i:rn(n),s=r.map(o=>Math.max(4,e.get(o.id)??1));let a=t()*s.reduce((o,l)=>o+l,0);for(let o=0;o<r.length;o++)if(a-=s[o],a<0)return r[o];return r[r.length-1]}function Lh(n,e,t,{lead:i=[],length:r=44,tail:s=5}={},a=Math.random){const o=[...i];for(;o.length<r;)o.push(ho(n,e,a));o.push(t);for(let l=0;l<s;l++)o.push(ho(n,e,a));return{strip:o,at:r}}function H_(n,e,t,i=Math.random){if(e&&e.kind!=="nothing")return Array.from({length:t},()=>e);const r=rn(n).filter(l=>l.kind!=="nothing"),s=rn(n).find(l=>l.kind==="nothing")??e,a=r.length>1?r:[...r,s].filter(Boolean);if(a.length===0)return Array.from({length:t},()=>e);const o=Array.from({length:t},()=>a[Math.min(a.length-1,Math.floor(i()*a.length))]);return a.length>1&&o.every(l=>l.id===o[0].id)&&(o[t-1]=a[(a.indexOf(o[0])+1)%a.length]),o}function V_(n,e=8){const t=rn(n),i=[...t];for(;t.length>0&&i.length<e;)i.push(...t);return i}function W_(n,e,t,i=[]){const r=Math.min(t,Math.max(1,n)),s=u=>(u*7919+13)%104729%251,a=Array.from({length:r},(u,f)=>f).sort((u,f)=>s(u)-s(f)||u-f),o=e>0?Math.min(r-1,Math.round((n-e)/n*r)):r,l=i.filter(u=>u<r),c=new Set([...l,...a.filter(u=>!l.includes(u))].slice(0,o));return Array.from({length:r},(u,f)=>c.has(f))}const pe=vi({shown:!1,visible:!1,closing:!1,set:null,state:{left:[],chances:[],owned:[],limits:[]},held:{},title:"",tabs:[],tab:0,options:{speed:1,each:!1,showOnly:!1},idle:null,time:null,since:0,clock:0,phase:"rest",results:[],picks:[],holding:!1,message:null,locale:ds?{}:{...D_},rarities:[],big:"legendary",images:"",vehicles:"",icons:{},customs:{}});let hu=0,X_=0;function ut(n){return pe.locale[n]??n}function Lf(){return Math.max(0,pe.clock-pe.since)}function du(){pe.clock=Date.now()/1e3}function Hr(){return Rf(pe.state.chances)}function _n(n){const e=n?.kind==="nothing"?"#5a6072":Cf(pe.rarities,n?.rarity).color;return CSS.supports("color",e)?e:"#8b93a7"}function qr(n){return n?.kind!=="nothing"&&(n?.rarity??1)>=z_(pe.rarities,pe.big)}function pu(n){pe.state=n,du(),pe.since=pe.clock}function q_(n){for(const e of["set","title","tab","images","vehicles","big"])pe[e]=n[e];pe.held=n.held??{},pe.tabs=n.tabs??[],pe.options=n.options??{},pe.idle=n.idle??null,pe.time=n.time??null,pe.icons=n.icons??{},pe.customs=n.customs??{},pe.rarities=n.rarities??[],n.locale&&(pe.locale=n.locale),pe.phase="rest",pe.results=[],pe.picks=[],pe.holding=!1,pe.message=null,pu(n.state)}function Ih(n,e="info"){clearTimeout(hu),pe.message={text:n,kind:e,serial:++X_},hu=setTimeout(()=>pe.message=null,6e3)}function Y_(n){clearTimeout(hu),pe.message={text:zn(ut("idle_soon"),n),kind:"warning",idle:!0,serial:0}}function Z_(){pe.message?.idle&&(pe.message=null)}var J_=Ue('<span class="thing svelte-1kpwvv9"><!></span>');function Jn(n,e){It(e,!0);let t=Mt(e,"size",3,60),i=Mt(e,"tone",3,null),r=Mt(e,"hidden",3,!1);var s=J_(),a=oe(s);{var o=c=>{yr(c,{name:"question"})},l=c=>{{let u=Ee(()=>F_(e.prize,pe.images,pe.vehicles)),f=Ee(()=>O_(e.prize,pe.icons,pe.customs));E_(c,{eager:!0,get srcs(){return p(u)},get label(){return e.prize.label},get glyph(){return p(f)}})}};at(a,c=>{r()?c(o):c(l,-1)})}$e(()=>Et(s,`--s:${t()??""};--ink:${i()??"var(--muted)"??""}`)),re(n,s),Nt()}s0();const Wn=vi({count:1}),hr={buy(){},skip(){},release(){},done(){},take(){},lock(){},tab(){},close(){}},Sn=()=>pe.phase==="asking"||pe.phase==="playing",Bn=()=>pe.phase==="won",mu=()=>B_(pe.set,pe.state,pe.held,Lf()),Cn=()=>pe.set.hidePrizes===!0,nr=()=>Bn()?fo(pe.results):[],ya=()=>Bn()&&pe.results.length>1,ba=()=>pe.options.showOnly===!0,em=(n,e)=>`${n.kind==="account"?"$":""}${e}`;function ai(){const{set:n}=pe,e=Hr(),t=Rf(pe.state.left),i=new Set(rn(pe.state.owned)),r=new Set(n.guarantee?.choose?rn(n.guarantee.targets):[]),s=[...n.prizes].sort((l,c)=>Xr({prize:c})-Xr({prize:l})),a=l=>{const c=t.get(l.id)===0;let u=Cf(pe.rarities,l.rarity).label;l.kind==="nothing"?u="":c?u=ut("gone"):l.stock===1?u=ut("only_one"):i.has(l.id)?u=ut("owned"):l.stock&&!n.pool&&(u=zn(ut("left"),t.get(l.id)??l.stock));const f=e.get(l.id),h=!n.hideChances&&f!==void 0&&!(n.kind==="all"&&f===100)&&n.kind!=="pick";return{id:l.id,prize:l,gone:c,note:u,tone:_n(l),amount:Sa(l,l.count,l.most),chance:h?Qp(f):"",left:t.get(l.id),stock:l.stock,target:r.has(l.id),locked:pe.state.lock===l.id,owned:i.has(l.id)}},o=(l,c,u)=>({...a(l),id:`${u}:${l.id}`,note:c,chance:"",target:!1,kind:u});return[...s.map(a),...rn(n.always).map(l=>o(l,ut("always"),"always")),...n.last?[o(n.last,ut("last_prize"),"last")]:[]]}function tm(){return pe.state.free!=null||ba()?[]:rn(pe.set.cost).map(n=>{const e=pe.held[n.id]??0,t=n.count*Wn.count;return{id:n.id,thing:n,label:n.kind==="account"?"":n.label,amount:n.kind==="account"?`$${ea(t)}`:t>1?`x${ea(t)}`:"",held:em(n,Js(e)),lacking:e<t}})}function nm(){return k_(pe.set,pe.state,pe.held,pe.picks,Lf())}function Ol(){const{set:n}=pe,e=nm();if(e.kind==="missing"){const t=rn(n.cost).find(i=>(pe.held[i.id]??0)<i.count);return t?zn(ut("missing"),em(t,ea(t.count-(pe.held[t.id]??0)))):""}return e.kind==="limit_again"?zn(ut("limit_again"),U_(e.wait,pe.locale)):e.kind==="pick"?n.pick>1?zn(ut("chosen"),pe.picks.length,n.pick):zn(ut("choose"),n.pick):e.kind==="limit_over"||e.kind==="sold_out"?ut(e.kind):null}function im(){const{set:n}=pe,e={key:"done",label:ut("done"),run:()=>hr.done()};if(Sn())return pe.holding&&n.style==="cards"?[{key:"release",label:ut("flip_rest"),run:()=>hr.release()}]:[{key:"skip",label:ut("skip"),off:!n.skip||pe.phase==="asking",run:()=>hr.skip()}];if(pe.state.waiting>0)return[...Bn()?[e]:[],{key:"take",label:ut("take_waiting"),main:!0,run:()=>hr.take()}];if(ba())return[{...e,main:!0,off:!Bn()}];const t=Ol(),i={key:"go",label:t??(Bn()?ut("again"):pe.locale.go?.[n.style]??n.label),times:!t&&Wn.count>1?Wn.count:0,main:!0,off:nm().kind!=="ready",run:()=>hr.buy()};return Bn()?[e,i]:[i]}function K_(){const n=im().find(e=>e.main);n&&!n.off&&n.run()}function $_(){if(pe.message)return pe.message;if(pe.state.waiting>0&&!Sn())return{text:`${zn(ut("waiting"),pe.state.waiting)}. ${ut("waiting_hint")}`,kind:"warning"};const n=pe.state.free!=null?null:Pf(pe.set,pe.state,Lf())[0];return pe.state.free>0?{text:zn(ut("left"),pe.state.free),kind:"info"}:{text:n&&!Sn()&&!Ol()?zn(ut("limit_left"),n.left,n.count):"",kind:"info"}}function Yr(n){const{prize:e}=n,t=e.kind==="nothing";return{blank:t,title:t?ut("nothing_title"):e.label,amount:t?e.label===ut("nothing_title")?"":e.label:n.times>1?`x${n.times}`:Sa(e,n.count)||(e.ammo?zn(ut("rounds"),e.ammo):""),rank:t?"":n.last?ut("last"):n.guaranteed?ut("guaranteed"):Cf(pe.rarities,e.rarity).label,tone:_n(e)}}function Q_(){const n=G_(pe.set,pe.state);return n?{...n,text:n.next?ut("guarantee_next"):zn(ut("guarantee"),n.left),of:zn(ut("guarantee_of"),n.points,n.after),ask:n.choose&&!pe.state.lock?ut("lock_pick"):""}:null}var j_=Ue('<button type="button" class="shut svelte-158zd98"><kbd class="svelte-158zd98">ESC</kbd><!></button>');function oi(n,e){It(e,!1),Ag();var t=j_(),i=X(oe(t));yr(i,{name:"x",size:14}),$e(r=>Yt(t,"aria-label",r),[()=>ut("close")]),gn("click",t,()=>hr.close()),re(n,t),Nt()}si(["click"]);var ex=Ue('<span><!> <span class="svelte-1nqpck3"><b> </b><small class="svelte-1nqpck3"> </small></span></span>'),tx=Ue('<b class="svelte-1nqpck3"> </b>'),nx=Ue('<div class="cost svelte-1nqpck3"></div>');function wi(n,e){It(e,!0);let t=Mt(e,"size",3,48);const i=Ee(tm);var r=en(),s=Lt(r);{var a=l=>{var c=nx();mt(c,21,()=>p(i),u=>u.id,(u,f)=>{var h=ex();let d;var g=oe(h);Jn(g,{get prize(){return p(f).thing},get size(){return t()}});var x=X(g,2),m=oe(x);let v;var M=st(m),w=X(m),S=st(w,!0);$e(R=>{d=ot(h,1,"one svelte-1nqpck3",null,d,{lacking:p(f).lacking}),v=ot(m,1,"svelte-1nqpck3",null,v,{money:!p(f).label}),it(M,`${p(f).label?`${p(f).label} `:""}${p(f).amount??""}`),it(S,R)},[()=>zn(ut("have"),p(f).held)]),re(u,h)},u=>{var f=tx(),h=st(f,!0);$e(d=>it(h,d),[()=>ut("free")]),re(u,f)}),re(l,c)},o=Ee(()=>!ba());at(s,l=>{p(o)&&l(a)})}re(n,r),Nt()}var ix=Ue('<div><button type="button" aria-label="Less"><!></button> <div class="digits svelte-9crcip"><span class="t-digit-group"></span></div> <button type="button" aria-label="More"><!></button> <button type="button"> </button></div>');function rx(n,e){It(e,!0);let t=Mt(e,"value",15,1),i=Mt(e,"min",3,1),r=Mt(e,"max",3,1),s=Mt(e,"disabled",3,!1),a=Mt(e,"maxLabel",3,"Max"),o=Mt(e,"format",3,C=>String(C)),l,c=null;function u(C){return C=Math.floor(Number(C)),Number.isFinite(C)||(C=i()),Math.min(Math.max(r(),i()),Math.max(i(),C))}function f(C,I){t(u(t()+C*(I.shiftKey?10:1)))}function h(C){let I=0;for(;I<c.length&&I<C.length&&c[I]===C[I];)I++;l.classList.remove("is-animating"),l.replaceChildren(),[...C].forEach((U,D)=>{const O=document.createElement("span");if(O.className="t-digit",O.textContent=U,D<I||!/\d/.test(U)){O.dataset.same="",l.appendChild(O);return}const k=document.createElement("span");k.className="t-digit-slot";const ne=C.length-1-D;ne===1?k.dataset.stagger="1":ne===0&&(k.dataset.stagger="2");const H=c[c.length-(C.length-D)];if(H&&/\d/.test(H)){const fe=document.createElement("span");fe.className="t-digit-old",fe.setAttribute("aria-hidden","true"),fe.textContent=H,k.appendChild(fe)}k.appendChild(O),l.appendChild(k)}),c=C,l.offsetHeight,l.classList.add("is-animating")}Zn(()=>{const C=o()(t());if(l){if(c===null){l.textContent=C,c=C;return}C!==c&&h(C)}});var d=ix();let g;var x=oe(d);let m;var v=oe(x);yr(v,{name:"minus",size:15});var M=X(x,2),w=oe(M);Xt(w,C=>l=C,()=>l);var S=X(M,2);let R;var T=oe(S);yr(T,{name:"plus",size:15});var _=X(S,2);let b;var F=st(_,!0);$e(()=>{g=ot(d,1,"stepper svelte-9crcip",null,g,{off:s()}),m=ot(x,1,"step svelte-9crcip",null,m,{dim:s()||t()<=i()}),x.disabled=s()||t()<=i(),R=ot(S,1,"step svelte-9crcip",null,R,{dim:s()||t()>=r()}),S.disabled=s()||t()>=r(),b=ot(_,1,"max svelte-9crcip",null,b,{on:!s()&&t()>=r()&&r()>i()}),_.disabled=s()||r()<=i(),it(F,a())}),gn("click",x,C=>f(-1,C)),gn("click",S,C=>f(1,C)),gn("click",_,()=>t(u(r()))),re(n,d),Nt()}si(["click"]);var sx=Ue('<div class="count"><!></div>');function Ei(n,e){It(e,!0);let t=Mt(e,"width",3,190);const i=Ee(()=>Math.max(1,mu())),r=Ee(()=>pe.set.most>1&&!ba()&&!(pe.state.waiting>0));Zn(()=>{!Sn()&&Wn.count>p(i)&&(Wn.count=p(i))});var s=en(),a=Lt(s);{var o=l=>{var c=sx(),u=oe(c);{let f=Ee(()=>Sn()||mu()<1),h=Ee(()=>ut("max"));rx(u,{min:1,get max(){return p(i)},get disabled(){return p(f)},get maxLabel(){return p(h)},get format(){return Js},get value(){return Wn.count},set value(d){Wn.count=d}})}$e(()=>Et(c,`width:calc(${t()??""} * var(--u))`)),re(l,c)};at(a,l=>{p(r)&&l(o)})}re(n,s),Nt()}var ax=Ue('<em class="svelte-170opcq"> </em>'),ox=Ue('<button type="button"> <!></button>'),lx=Ue('<div class="go svelte-170opcq"></div>');function li(n,e){It(e,!0);let t=Mt(e,"size",3,48),i=Mt(e,"wide",3,220);var r=lx();mt(r,21,im,s=>s.key,(s,a)=>{var o=ox();let l;var c=oe(o),u=X(c);{var f=h=>{var d=ax(),g=st(d);$e(()=>it(g,`x${p(a).times??""}`)),re(h,d)};at(u,h=>{p(a).times&&h(f)})}$e(()=>{o.disabled=p(a).off,l=ot(o,1,"svelte-170opcq",null,l,{main:p(a).main}),it(c,p(a).label)}),gn("click",o,function(...h){p(a).run?.apply(this,h)}),re(s,o)}),$e(()=>Et(r,`--s:${t()??""};--w:${i()??""}`)),re(n,r),Nt()}si(["click"]);var cx=Ue('<img alt="" class="svelte-1hwge53"/>');function If(n,e){It(e,!0);let t=Mt(e,"icon",3,"box"),i=Mt(e,"size",3,14);const r=Ee(()=>/[/.:]/.test(t()));var s=en(),a=Lt(s);{var o=c=>{var u=cx();$e(()=>{Yt(u,"src",t()),Et(u,`width:calc(${i()??""} * var(--u));height:calc(${i()??""} * var(--u))`)}),re(c,u)},l=c=>{yr(c,{get name(){return t()},get size(){return i()}})};at(a,c=>{p(r)?c(o):c(l,-1)})}re(n,s),Nt()}var ux=Ue('<small class="svelte-16dqocm"> </small>'),fx=Ue('<div><span class="ic svelte-16dqocm"><!></span> <span class="names svelte-16dqocm"><b class="svelte-16dqocm"> </b><!></span></div>');function ci(n,e){It(e,!0);let t=Mt(e,"center",3,!1),i=Mt(e,"about",3,!0);var r=fx();let s;var a=oe(r),o=oe(a);{let d=Ee(()=>e.set.icon??"gift");If(o,{get icon(){return p(d)},size:21})}var l=X(a,2),c=oe(l),u=st(c,!0),f=X(c);{var h=d=>{var g=ux(),x=st(g,!0);$e(()=>it(x,e.set.description)),re(d,g)};at(f,d=>{i()&&e.set.description&&d(h)})}$e(()=>{s=ot(r,1,"head svelte-16dqocm",null,s,{center:t()}),it(u,pe.title||e.set.label)}),re(n,r),Nt()}var hx=Ue('<button type="button"><!></button>');function wa(n,e){It(e,!0);let t=Mt(e,"size",3,26);var i=en(),r=Lt(i);{var s=a=>{var o=hx();let l;var c=oe(o);{let u=Ee(()=>t()*.54);yr(c,{name:"lock",get size(){return p(u)}})}$e((u,f,h)=>{l=ot(o,1,"lock svelte-9k71l5",null,l,{on:e.g.locked}),o.disabled=u,Et(o,`--s:${t()??""}`),Yt(o,"aria-pressed",e.g.locked),Yt(o,"aria-label",f),Yt(o,"title",h)},[()=>Sn(),()=>ut(e.g.locked?"locked":"lock"),()=>ut(e.g.locked?"locked":"lock")]),gn("click",o,()=>hr.lock(e.g.prize.id)),re(a,o)};at(r,a=>{e.g.target&&a(s)})}re(n,i),Nt()}si(["click"]);var dx=Ue('<div class="note svelte-1ctu6qg"> </div>'),px=Ue('<span class="lock svelte-1ctu6qg"><!></span>'),mx=Ue('<div><div class="top svelte-1ctu6qg"><span> </span><b> </b></div> <div class="art svelte-1ctu6qg"><!></div> <div class="label svelte-1ctu6qg"> </div> <!> <!></div>');function br(n,e){It(e,!0);let t=Mt(e,"amount",3,""),i=Mt(e,"corner",3,""),r=Mt(e,"note",3,""),s=Mt(e,"label",19,()=>e.prize.label),a=Mt(e,"size",3,104),o=Mt(e,"tall",3,1),l=Mt(e,"gone",3,!1),c=Mt(e,"hidden",3,!1),u=Mt(e,"lock",3,null),f=Mt(e,"plain",3,!1);const h=Ee(()=>String(t()).length>6),d=Ee(()=>r()||(p(h)?i():"")),g=Ee(()=>!c()&&e.prize.kind!=="nothing"&&(e.prize.rarity??1)>1);var x=mx();let m;var v=oe(x),M=oe(v),w=st(M,!0),S=X(M);let R;var T=st(S,!0),_=X(v,2),b=oe(_);{let k=Ee(()=>a()*(o()>1.1?.56:p(d)&&!c()?.46:.5));Jn(b,{get prize(){return e.prize},get hidden(){return c()},get size(){return p(k)}})}var F=X(_,2),C=st(F,!0),I=X(F,2);{var U=k=>{var ne=dx(),H=st(ne,!0);$e(()=>it(H,p(d))),re(k,ne)};at(I,k=>{p(d)&&!c()&&k(U)})}var D=X(I,2);{var O=k=>{var ne=px(),H=oe(ne);{let fe=Ee(()=>Math.max(20,a()*.19));wa(H,{get g(){return u()},get size(){return p(fe)}})}re(k,ne)};at(D,k=>{u()&&k(O)})}$e((k,ne)=>{m=ot(x,1,"tile svelte-1ctu6qg",null,m,{rare:p(g),gone:l(),plain:f()}),Et(x,`--t:${a()??""};--k:${o()??""};--rarity:${k??""}`),it(w,c()||p(h)?"":i()),R=ot(S,1,"svelte-1ctu6qg",null,R,{money:e.prize.kind==="account"}),it(T,c()?"":t()),it(C,ne)},[()=>_n(e.prize),()=>c()?ut("unknown"):s()]),re(n,x),Nt()}function Kn(n,e){It(e,!0);let t=Mt(e,"size",3,150),i=Mt(e,"tall",3,1.12);const r=Ee(()=>Yr(e.row));{let s=Ee(()=>p(r).blank?"":p(r).amount),a=Ee(()=>p(r).blank?p(r).amount:p(r).rank);br(n,{get prize(){return e.row.prize},get label(){return p(r).title},get amount(){return p(s)},get note(){return p(a)},get size(){return t()},get tall(){return i()}})}Nt()}var vx=Ue('<small class="svelte-jpepbv"><!> </small>'),gx=Ue('<div><p class="svelte-jpepbv"><b class="svelte-jpepbv"> </b><span class="svelte-jpepbv"> </span></p> <span class="line svelte-jpepbv"><i class="svelte-jpepbv"></i></span> <!></div>');function Ti(n,e){It(e,!0);const t=Ee(Q_);var i=en(),r=Lt(i);{var s=a=>{var o=gx();let l;var c=oe(o),u=oe(c),f=st(u,!0),h=X(u),d=st(h,!0),g=X(c,2),x=st(g),m=X(g,2);{var v=M=>{var w=vx(),S=oe(w);yr(S,{name:"lock",size:12});var R=X(S,1,!0);$e(()=>it(R,p(t).ask)),re(M,w)};at(m,M=>{p(t).ask&&M(v)})}$e(()=>{l=ot(o,1,"pledge svelte-jpepbv",null,l,{next:p(t).next}),it(f,p(t).text),it(d,p(t).of),Et(x,`transform:scaleX(${(p(t).points+(p(t).next?1:0))/p(t).after})`)}),re(a,o)};at(r,a=>{p(t)&&a(s)})}re(n,i),Nt()}function la(n,e,t,i){const r=(c,u)=>1-3*u+3*c,s=(c,u)=>3*u-6*c,a=c=>3*c,o=(c,u,f)=>((r(u,f)*c+s(u,f))*c+a(u))*c,l=(c,u,f)=>3*r(u,f)*c*c+2*s(u,f)*c+a(u);return c=>{if(c<=0)return 0;if(c>=1)return 1;let u=c;for(let f=0;f<8;f++){const h=o(u,n,t)-c;if(Math.abs(h)<1e-5)break;const d=l(u,n,t);if(Math.abs(d)<1e-6)break;u-=h/d}return u=Math.min(1,Math.max(0,u)),o(u,e,i)}}const tc=la(.22,1,.36,1),ca=()=>typeof matchMedia=="function"&&matchMedia("(prefers-reduced-motion: reduce)").matches,_x=n=>n;function Ms(n,{leaves:e=!1}={}){return e&&Object.assign(n.style,{position:"absolute",left:"0",right:"0",top:"0",height:`${n.offsetHeight}px`,pointerEvents:"none"}),{duration:ca()?0:e?90:180,easing:_x,css:t=>`opacity:${t}`}}function Nf(){return{duration:ca()?0:150,easing:tc,css:(n,e)=>`opacity:${n};filter:blur(${2*e}px)`}}var xx=Ue("<span> </span>"),Mx=Ue('<span role="status"><!></span>');function ui(n,e){It(e,!0);const t=Ee($_),i=Ee(()=>p(t).text.replace(/\d+/g,"0"));var r=en(),s=Lt(r);{var a=o=>{var l=Mx(),c=oe(l);Af(c,()=>p(i),u=>{var f=xx(),h=st(f,!0);$e(()=>it(h,p(t).text)),ji(1,f,()=>Ms),re(u,f)}),$e(()=>ot(l,1,`say ${p(t).kind??""}`,"svelte-1x67raz")),re(o,l)};at(s,o=>{p(t).text&&o(a)})}re(n,r),Nt()}var Sx=Ue('<span class="t-subtle-number"></span>');function yx(n,e){It(e,!0);let t=Mt(e,"value",3,0),i=Mt(e,"format",3,l=>Number(l).toLocaleString("en-US")),r,s=null,a="";Zn(()=>{const l=Number(t())||0,c=i()(l);if(!r)return;if(s===null){r.textContent=c,r.setAttribute("aria-label",c),s=l,a=c;return}if(c===a)return;const u=a,f=u.length===c.length;r.style.setProperty("--subtle-dir",l>=s?"1":"-1"),r.setAttribute("aria-label",c),r.classList.remove("is-animating"),r.replaceChildren(),[...c].forEach((h,d)=>{if(f&&u[d]===h){r.append(h);return}const g=document.createElement("span");if(g.className="t-subtle-slot",f){const m=document.createElement("span");m.className="t-subtle-old",m.setAttribute("aria-hidden","true"),m.textContent=u[d],g.appendChild(m)}const x=document.createElement("span");x.className="t-subtle-new",x.textContent=h,g.appendChild(x),r.appendChild(g)}),s=l,a=c,r.offsetHeight,r.classList.add("is-animating")});var o=Sx();Xt(o,l=>r=l,()=>r),re(n,o),Nt()}var bx=Ue("<span></span>"),wx=Ue('<span class="count svelte-1lde95s"><!></span>'),Ex=Ue('<button type="button" class="t-tab svelte-1lde95s" role="tab"><!> <!> <span> </span> <!></button>'),Tx=Ue('<div class="t-tabs seg svelte-1lde95s" role="tablist"><span class="t-tabs-pill"></span> <!></div>');function Ax(n,e){It(e,!0);let t=Mt(e,"items",19,()=>[]),i,r,s=!1;function a(u){if(!i||!r)return;const f=i.querySelector('.t-tab[aria-selected="true"]')||i.querySelector(".t-tab");if(f)if(u)r.style.transform=`translateX(${f.offsetLeft}px)`,r.style.width=`${f.offsetWidth}px`;else{const h=r.style.transition;r.style.transition="none",r.style.transform=`translateX(${f.offsetLeft}px)`,r.style.width=`${f.offsetWidth}px`,r.offsetWidth,r.style.transition=h}}Zn(()=>{e.value,t().length,a(s),s=!0}),Zn(()=>{if(!i)return;const u=new ResizeObserver(()=>a(s));return u.observe(i),document.fonts?.ready.then(()=>a(!1)),()=>u.disconnect()});var o=Tx(),l=oe(o);Xt(l,u=>r=u,()=>r);var c=X(l,2);mt(c,17,t,u=>u.name,(u,f)=>{var h=Ex(),d=oe(h);{var g=R=>{If(R,{get icon(){return p(f).icon},size:14})};at(d,R=>{p(f).icon&&R(g)})}var x=X(d,2);{var m=R=>{var T=bx();$e(()=>ot(T,1,`dot ${p(f).dot??""}`,"svelte-1lde95s")),re(R,T)};at(x,R=>{p(f).dot&&R(m)})}var v=X(x,2),M=st(v,!0),w=X(v,2);{var S=R=>{var T=wx(),_=oe(T);yx(_,{get value(){return p(f).count},format:b=>String(b)}),re(R,T)};at(w,R=>{p(f).count!=null&&R(S)})}$e(()=>{Yt(h,"aria-selected",e.value===p(f).name?"true":"false"),it(M,p(f).label)}),gn("click",h,()=>e.value!==p(f).name&&e.onchange(p(f).name)),re(u,h)}),Xt(o,u=>i=u,()=>i),re(n,o),Nt()}si(["click"]);function Zr(n){const e=()=>{n.dataset.more=String(n.scrollHeight-n.clientHeight-n.scrollTop>4)},t=new ResizeObserver(e),i=()=>{t.disconnect(),t.observe(n);for(const s of n.children)t.observe(s);e()},r=new MutationObserver(i);return r.observe(n,{childList:!0}),n.addEventListener("scroll",e,{passive:!0}),i(),{destroy(){t.disconnect(),r.disconnect(),n.removeEventListener("scroll",e)}}}function Ss(n){const e=t=>{n.scrollWidth<=n.clientWidth||t.deltaX!==0||(t.preventDefault(),n.scrollLeft+=t.deltaY)};return n.addEventListener("wheel",e,{passive:!1}),{destroy:()=>n.removeEventListener("wheel",e)}}var Rx=Ue('<div class="tabs svelte-1ubhdxk"><!></div>');function fi(n,e){It(e,!0);const t=Ee(()=>pe.tabs.map(a=>({name:a.index,label:a.label,icon:a.icon})));var i=en(),r=Lt(i);{var s=a=>{var o=Rx(),l=oe(o);Ax(l,{get items(){return p(t)},get value(){return pe.tab},onchange:c=>hr.tab(c)}),ln(o,c=>Ss?.(c)),re(a,o)};at(r,a=>{p(t).length>1&&a(s)})}re(n,i),Nt()}var Cx=Ue('<div class="haul svelte-1n792u2"></div>'),Px=Ue('<span class="left-of svelte-1n792u2"><b class="svelte-1n792u2"> </b><small class="svelte-1n792u2"> </small></span><span class="bar svelte-1n792u2"><i class="svelte-1n792u2"></i></span>',1),Lx=Ue('<div><!> <span class="words svelte-1n792u2"><b class="svelte-1n792u2"> <i> </i></b><small class="svelte-1n792u2"> </small></span> <!> <!></div>'),Ix=Ue('<button type="button"><span class="turn svelte-1n792u2"><span class="side front svelte-1n792u2"></span><span class="side back svelte-1n792u2"><!></span></span></button>'),Nx=Ue('<div><div class="left svelte-1n792u2"><div class="air"><!></div> <!> <div class="ranks scroll svelte-1n792u2"><!></div> <!> <div class="pay svelte-1n792u2"><!><!></div> <!> <!></div> <div class="right svelte-1n792u2"><div class="count air svelte-1n792u2"><b class="svelte-1n792u2"> </b><span class="svelte-1n792u2"> </span><!></div> <div class="wall svelte-1n792u2"><div class="grid svelte-1n792u2"></div></div></div></div>');function Dx(n,e){It(e,!0);const t=Ee(mu),i=Ee(ai),r=Ee(nr),s=100;let a=tt([]),o=tt([]),l=tt(new Map),c=tt(new Set),u=bi(()=>fu(e.set,pe.state)?.left??0);const f=Ee(()=>fu(e.set,pe.state)??{left:0,of:1}),h=Ee(()=>W_(p(f).of,p(f).left,s,p(a))),d=Ee(()=>p(h).length>48?10:p(h).length>20?8:5),g=Ee(()=>pe.phase==="rest"||pe.phase==="won");Zn(()=>{p(f).left>u&&Ie(a,[]),u=p(f).left}),Zn(()=>{const B=Math.min(Wn.count,p(t)),j=p(h).map((V,Q)=>V?-1:Q).filter(V=>V>=0);pe.phase==="rest"&&bi(()=>{const V=p(o).filter(G=>j.includes(G)).slice(-B),Q=j.filter(G=>!V.includes(G));for(;V.length<B&&Q.length>0;)V.push(Q.splice(Math.floor(Math.random()*Q.length),1)[0]);(V.length!==p(o).length||V.some((G,J)=>G!==p(o)[J]))&&Ie(o,V)})});function x(B){if(!(pe.phase!=="rest"||p(h)[B]||p(t)<1||ba())){if(p(o).includes(B)){if(p(o).length===1)return;Ie(o,p(o).filter(j=>j!==B))}else Ie(o,Wn.count<p(t)&&Wn.count>1?[...p(o),B]:[...p(o).slice(1),B]);Wn.count=Math.max(1,p(o).length)}}async function m({results:B,run:j,sound:V}){const Q=B.filter(E=>!E.last),G=p(h).map((E,N)=>E?-1:N).filter(E=>E>=0&&!p(o).includes(E));let J=p(o).filter(E=>!p(h)[E]);for(;J.length<Q.length&&G.length>0;)J=[...J,G.splice(Math.floor(Math.random()*G.length),1)[0]];J=J.slice(0,Q.length),Ie(o,J),Ie(l,new Map(J.map((E,N)=>[E,Q[N]]))),await j.wait(200);for(const E of J)Ie(c,new Set([...p(c),E])),V("flip"),await j.wait(J.length>5?130:260);await j.wait(900),Ie(a,[...p(a),...J])}Zn(()=>{p(g)&&(Ie(l,new Map),Ie(c,new Set))});var v={play:m},M=Nx();let w;var S=oe(M),R=oe(S),T=oe(R);ci(T,{get set(){return e.set}});var _=X(R,2);fi(_,{});var b=X(_,2),F=oe(b);{var C=B=>{var j=Cx();mt(j,21,()=>p(r),jt,(V,Q)=>{{let G=Ee(()=>p(r).length>6?98:134);Kn(V,{get row(){return p(Q)},get size(){return p(G)}})}}),re(B,j)},I=B=>{var j=en(),V=Lt(j);mt(V,17,()=>p(i),Q=>Q.id,(Q,G)=>{var J=Lx();let E;var N=oe(J);Jn(N,{get prize(){return p(G).prize},size:62});var W=X(N,2),ie=oe(W),Z=oe(ie),ge=X(Z);let te;var _e=st(ge,!0),le=X(ie),se=st(le,!0),L=X(W,2);wa(L,{get g(){return p(G)}});var Fe=X(L,2);{var Pe=Ce=>{var Me=Px(),We=Lt(Me),Le=oe(We),Xe=st(Le,!0),P=X(Le),y=st(P),ee=X(We),Re=st(ee);$e((Te,ze)=>{it(Xe,Te),it(y,`/ ${ze??""}`),Et(Re,`transform:scaleX(${(p(G).left??0)/p(G).stock})`)},[()=>Js(p(G).left??0),()=>Js(p(G).stock)]),re(Ce,Me)};at(Fe,Ce=>{!p(G).kind&&p(G).stock&&Ce(Pe)})}$e(Ce=>{E=ot(J,1,"rank pane svelte-1n792u2",null,E,{gone:p(G).gone}),Et(J,`--own:${p(G).tone??""}`),it(Z,`${p(G).prize.label??""} `),te=ot(ge,1,"svelte-1n792u2",null,te,{money:p(G).prize.kind==="account"}),it(_e,p(G).amount),it(se,Ce)},[()=>p(G).kind?p(G).note:p(G).gone?ut("gone"):p(G).note]),re(Q,J)}),re(B,j)},U=Ee(()=>!Cn());at(F,B=>{p(r).length>0?B(C):p(U)&&B(I,1)})}ln(b,B=>Zr?.(B));var D=X(b,2);Ti(D,{});var O=X(D,2),k=oe(O);wi(k,{});var ne=X(k);Ei(ne,{});var H=X(O,2);ui(H,{});var fe=X(H,2);li(fe,{size:54,wide:200});var $=X(S,2),ae=oe($),we=oe(ae),ce=st(we,!0),ve=X(we),q=st(ve,!0),ue=X(ve);oi(ue,{});var de=X(ae,2),Se=oe(de);return mt(Se,21,()=>p(h),jt,(B,j,V)=>{const Q=Ee(()=>p(l).get(V));var G=Ix();let J;var E=oe(G),N=oe(E);N.textContent=V+1;var W=X(N),ie=oe(W);{var Z=te=>{{let _e=Ee(()=>p(d)>8?46:64);Jn(te,{get prize(){return p(Q).prize},get size(){return p(_e)}})}},ge=Ee(()=>p(Q)&&p(c).has(V));at(ie,te=>{p(ge)&&te(Z)})}$e((te,_e,le,se,L)=>{J=ot(G,1,"ticket svelte-1n792u2",null,J,{gone:p(j),on:te,turned:_e}),G.disabled=p(j)||pe.phase!=="rest",Et(G,`--tone:${le??""};--n:${se??""}`),Yt(G,"aria-label",L)},[()=>p(o).includes(V)&&!p(j),()=>p(c).has(V),()=>p(Q)?_n(p(Q).prize):"var(--accent)",()=>V%p(d)+Math.floor(V/p(d)),()=>String(V+1)]),gn("click",G,()=>x(V)),re(B,G)}),$e((B,j,V)=>{w=ot(M,1,"board dim svelte-1n792u2",null,w,{live:pe.phase==="rest"}),it(ce,B),it(q,j),Et(Se,`--cols:${p(d)??""};--rows:${V??""}`)},[()=>zn(ut("left_total"),Js(p(f).left),Js(p(f).of)),()=>ut("ticket_hint"),()=>Math.ceil(p(h).length/p(d))]),re(n,M),Nt(v)}si(["click"]);const rm="cubic-bezier(0.22, 1, 0.36, 1)",Df="cubic-bezier(0.12, 0.6, 0.14, 1)",sm="cubic-bezier(0.45, 0, 0.55, 1)";function Ux(n=1){const e=new Set,t=new Set,i=new Set,r=new Set;let s=ca();const a=Math.max(.1,Number(n)||1);function o(d,g,{duration:x=250,easing:m=rm,delay:v=0,onframe:M}={}){if(!d)return Promise.resolve();const w=d.animate(g,{duration:s?0:x/a,delay:s?0:v/a,easing:m,fill:"both"});e.add(w);let S=0;const R=()=>{M(d),S=requestAnimationFrame(R)};return M&&!s&&(S=requestAnimationFrame(R)),w.finished.catch(()=>{}).then(()=>{cancelAnimationFrame(S),e.delete(w),d.isConnected&&(w.commitStyles(),w.cancel())})}function l(d,{duration:g=600,ease:x=tc,delay:m=0}={}){return s?Promise.resolve(d(1)):new Promise(v=>{const M=performance.now()+m/a,w={finish(){cancelAnimationFrame(w.frame),r.delete(w),d(1),v()}},S=R=>{const T=(R-M)/(g/a);if(T>=1)return w.finish();T>=0&&d(x(T)),w.frame=requestAnimationFrame(S)};w.frame=requestAnimationFrame(S),r.add(w)})}function c(d){return s?Promise.resolve():new Promise(g=>{const x={resolve:g};x.id=setTimeout(()=>{t.delete(x),g()},d/a),t.add(x)})}function u(){return s?Promise.resolve():new Promise(d=>i.add(d))}function f(){for(const d of i)d();i.clear()}function h(){s=!0;for(const d of e)d.finish();for(const d of[...r])d.finish();for(const d of t)clearTimeout(d.id),d.resolve();t.clear(),f()}return{move:o,tween:l,wait:c,hold:u,release:f,skip:h}}function am(n,e=70){let t=null,i=0;return r=>{if(r===t)return;const s=t===null;t=r;const a=performance.now();s||a-i<e||(i=a,n("tick"))}}function om(n){return new DOMMatrix(getComputedStyle(n).transform)}var Fx=Ue('<img alt="" draggable="false" class="svelte-16d2egp"/>'),Ox=ft('<svg viewBox="0 0 400 380" aria-hidden="true" class="svelte-16d2egp"><defs><linearGradient id="bx-side" x1="0" x2="1"><stop offset="0" stop-color="#1c2436"></stop><stop offset="0.42" stop-color="#303c57"></stop><stop offset="1" stop-color="#121826"></stop></linearGradient><linearGradient id="bx-lid" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#46557a"></stop><stop offset="1" stop-color="#26304a"></stop></linearGradient><linearGradient id="bx-band" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4fcaff"></stop><stop offset="1" stop-color="#0788c6"></stop></linearGradient></defs><path d="M64 168h272l-14 170a16 16 0 0 1-16 14H94a16 16 0 0 1-16-14z" fill="url(#bx-side)"></path><path d="M64 168h272l-2 22H66z" fill="#000" opacity="0.4"></path><path d="M178 168h44v184h-44z" fill="url(#bx-band)"></path><path d="M178 168h44v22h-44z" fill="#000" opacity="0.35"></path><g class="lid svelte-16d2egp"><rect x="48" y="112" width="304" height="60" rx="10" fill="url(#bx-lid)"></rect><rect x="58" y="112" width="284" height="2" fill="#fff" opacity="0.3"></rect><rect x="174" y="112" width="52" height="60" fill="url(#bx-band)"></rect><path d="M200 112c-20-52-76-66-88-40-10 24 34 40 88 40zM200 112c20-52 76-66 88-40 10 24-34 40-88 40z" fill="none" stroke="#0aaffb" stroke-width="13" stroke-linejoin="round"></path><circle cx="200" cy="108" r="13" fill="#7fd8ff"></circle></g></svg>'),zx=Ue('<span class="glow svelte-16d2egp"></span>'),Bx=Ue('<div role="presentation"><!> <!></div>'),kx=Ue('<div role="presentation"><div class="heart svelte-16d2egp"><span class="light svelte-16d2egp"></span> <div class="whole svelte-16d2egp"><!></div> <!></div> <div class="low air svelte-16d2egp"><!> <!> <!> <!> <!> <!> <!></div> <div class="say air svelte-16d2egp"><!></div></div>');function Nh(n,e){It(e,!0);let t=tt(void 0),i=tt(void 0),r=tt(void 0),s=tt("var(--accent)"),a=tt(!1),o=tt(0),l=tt(null),c=null;const u=Ee(ai),f=Ee(nr),h=Ee(()=>Bn()?p(f).map((ve,q)=>({id:`w${q}`,prize:ve.prize,row:ve,big:qr(ve.prize),tone:_n(ve.prize)})):Cn()?[]:p(u)),d=Ee(()=>360/Math.max(1,p(h).length)),g=Ee(()=>Bn()&&p(h).length<=5);function x(ve){if(p(g)){const de=(ve-(p(h).length-1)/2)*232,Se=-262+Math.abs(ve-(p(h).length-1)/2)**2*26;return`--x:${de};--y:${Se};--k:1;--dim:1;z-index:5`}const q=(ve*p(d)+p(o))*Math.PI/180,ue=(Math.cos(q)+1)/2;return`--x:${(Math.sin(q)*640).toFixed(1)};--y:${(-330+ue*500).toFixed(1)};--k:${(.72+ue*.28).toFixed(3)};--dim:${(.78+ue*.22).toFixed(3)};z-index:${ue>.5?6:1}`}xa(()=>{let ve=0,q=performance.now();const ue=de=>{const Se=Math.min(60,de-q);q=de,!c&&p(l)===null&&!p(g)&&!ca()&&Ie(o,(p(o)+Se*(p(a)?.05:.009))%360),ve=requestAnimationFrame(ue)};return ve=requestAnimationFrame(ue),()=>cancelAnimationFrame(ve)});function m(ve){c&&Ie(o,c.turn+(ve.clientX-c.x)/window.innerWidth*170)}async function v({row:ve,run:q,sound:ue}){Ie(s,_n(ve.prize),!0),p(t).style.transform="",p(i)&&(p(i).style.transform=""),p(r).style.opacity="0",Ie(a,!0);for(let de=0;de<2;de++)ue("tick"),await q.move(p(t),[{transform:"rotate(0deg)"},{transform:"rotate(-2.5deg)"},{transform:"rotate(2.5deg)"},{transform:"rotate(0deg)"}],{duration:420,easing:sm});ue("flip"),q.move(p(r),[{opacity:0,transform:"scaleY(0.2)"},{opacity:.75,transform:"scaleY(1)"}],{duration:750}),await q.move(p(i),[{transform:"translate(0px, 0px) rotate(0deg)"},{transform:"translate(180px, 120px) rotate(38deg)"}],{duration:640,easing:rm}),Ie(a,!1)}function M(){p(i)&&(p(i).style.transform=""),p(r).style.opacity="0",Ie(s,"var(--accent)")}var w={play:v,reset:M},S=kx();Vn("pointermove",Vi,m),Vn("pointerup",Vi,()=>c=null);let R;var T=oe(S),_=oe(T);Xt(_,ve=>Ie(r,ve),()=>p(r));var b=X(_,2),F=oe(b);{var C=ve=>{var q=Fx();$e(()=>Yt(q,"src",e.set.image)),re(ve,q)},I=ve=>{var q=Ox(),ue=X(oe(q),5);Xt(ue,de=>Ie(i,de),()=>p(i)),re(ve,q)};at(F,ve=>{e.set.image?ve(C):ve(I,-1)})}Xt(b,ve=>Ie(t,ve),()=>p(t));var U=X(b,2);mt(U,19,()=>p(h),ve=>ve.id,(ve,q,ue)=>{var de=Bx();let Se;var B=oe(de);{var j=J=>{var E=zx();re(J,E)};at(B,J=>{p(q).big&&J(j)})}var V=X(B,2);{var Q=J=>{{let E=Ee(()=>p(g)?200:160);Kn(J,{get row(){return p(q).row},get size(){return p(E)}})}},G=J=>{br(J,{get prize(){return p(q).prize},size:160,tall:1.12,get amount(){return p(q).amount},get corner(){return p(q).chance},get note(){return p(q).note},get gone(){return p(q).gone},get lock(){return p(q)}})};at(V,J=>{p(q).row?J(Q):J(G,-1)})}$e(J=>{Se=ot(de,1,"float svelte-16d2egp",null,Se,{big:p(q).big}),Et(de,`${J??""};--own:${p(q).tone??""}`)},[()=>x(p(ue))]),Vn("pointerenter",de,()=>Ie(l,p(q).id,!0)),Vn("pointerleave",de,()=>Ie(l,null)),re(ve,de)});var D=X(T,2),O=oe(D);ci(O,{get set(){return e.set}});var k=X(O,2);fi(k,{});var ne=X(k,2);wi(ne,{});var H=X(ne,2);Ei(H,{});var fe=X(H,2);Ti(fe,{});var $=X(fe,2);li($,{size:52,wide:190});var ae=X($,2);oi(ae,{});var we=X(D,2),ce=oe(we);return ui(ce,{}),$e(()=>{R=ot(S,1,"box svelte-16d2egp",null,R,{open:p(a),few:p(g)}),Et(S,`--tone:${p(s)??""}`)}),gn("pointerdown",S,ve=>c={x:ve.clientX,turn:p(o)}),Vn("wheel",S,ve=>Ie(o,p(o)+ve.deltaY*.06)),re(n,S),Nt(w)}si(["pointerdown"]);/**
 * @license
 * Copyright 2010-2026 Three.js Authors
 * SPDX-License-Identifier: MIT
 */const Uf="188",Gx=0,Dh=1,Hx=2,xl=1,Vx=2,Za=3,ys=0,kn=1,ti=2,ta=0,eo=1,Uh=2,Fh=3,Oh=4,lm=5,cs=100,Wx=101,Xx=102,qx=103,Yx=104,cm=200,vu=201,Zx=202,Jx=203,Ff=204,um=205,Kx=206,$x=207,Qx=208,jx=209,eM=210,tM=211,nM=212,iM=213,rM=214,gu=0,_u=1,xu=2,po=3,Mu=4,Su=5,yu=6,bu=7,Of=0,sM=1,aM=2,gr=0,fm=1,hm=2,dm=3,zf=4,pm=5,mm=6,vm=7,gm=300,Jr=301,bs=302,Ml=303,Sl=304,wu=1e3,mr=1001,Eu=1002,Qt=1003,gc=1004,zh=1005,Xn=1006,oM=1007,ua=1008,ni=1009,_m=1010,xm=1011,mo=1012,Bf=1013,er=1014,gi=1015,tr=1016,kf=1017,Gf=1018,fa=1020,Mm=35902,Sm=35899,ym=1021,bm=1022,Xi=1023,wr=1026,dr=1027,Hf=1028,Vf=1029,ws=1030,Wf=1031,Xf=1033,yl=33776,bl=33777,wl=33778,El=33779,Tu=35840,Au=35841,Ru=35842,Cu=35843,Pu=36196,Lu=37492,Iu=37496,Nu=37488,Du=37489,zl=37490,Uu=37491,Fu=37808,Ou=37809,zu=37810,Bu=37811,ku=37812,Gu=37813,Hu=37814,Vu=37815,Wu=37816,Xu=37817,qu=37818,Yu=37819,Zu=37820,Ju=37821,Ku=36492,$u=36494,Qu=36495,ju=36283,ef=36284,Bl=36285,tf=36286,lM=3200,kl=0,cM=1,Or="",jn="srgb",Gl="srgb-linear",Hl="linear",Ot="srgb",_c=7680,uM=519,fM=512,hM=513,dM=514,wm=515,pM=516,mM=517,Em=518,Tm=519,Am=35044,Bh="300 es",Ui=2e3,vo=2001;function vM(n){for(let e=n.length-1;e>=0;--e)if(n[e]>=65535)return!0;return!1}function Vl(n){return document.createElementNS("http://www.w3.org/1999/xhtml",n)}function gM(){const n=Vl("canvas");return n.style.display="block",n}const kh={};function Wl(...n){const e="THREE."+n.shift();console.log(e,...n)}function Rm(n){const e=n[0];if(typeof e=="string"&&e.startsWith("TSL:")){const t=n[1];t&&t.isStackTrace?n[0]+=" "+t.getLocation():n[1]='Stack trace not available. Enable "THREE.Node.captureStackTrace" to capture stack traces.'}return n}function pt(...n){n=Rm(n);const e="THREE."+n.shift();{const t=n[0];t&&t.isStackTrace?console.warn(t.getError(e)):console.warn(e,...n)}}function Ct(...n){n=Rm(n);const e="THREE."+n.shift();{const t=n[0];t&&t.isStackTrace?console.error(t.getError(e)):console.error(e,...n)}}function vr(...n){const e=n.join(" ");e in kh||(kh[e]=!0,pt(...n))}function _M(n,e,t){return new Promise(function(i,r){function s(){switch(n.clientWaitSync(e,n.SYNC_FLUSH_COMMANDS_BIT,0)){case n.WAIT_FAILED:r();break;case n.TIMEOUT_EXPIRED:setTimeout(s,t);break;default:i()}}setTimeout(s,t)})}const xM={[gu]:gu,[xu]:yu,[Mu]:Mu,[po]:Su,[_u]:_u,[yu]:xu,[bu]:bu,[Su]:po};class As{addEventListener(e,t){this._listeners===void 0&&(this._listeners={});const i=this._listeners;i[e]===void 0&&(i[e]=[]),i[e].indexOf(t)===-1&&i[e].push(t)}hasEventListener(e,t){const i=this._listeners;return i===void 0?!1:i[e]!==void 0&&i[e].indexOf(t)!==-1}removeEventListener(e,t){const i=this._listeners;if(i===void 0)return;const r=i[e];if(r!==void 0){const s=r.indexOf(t);s!==-1&&r.splice(s,1)}}dispatchEvent(e){const t=this._listeners;if(t===void 0)return;const i=t[e.type];if(i!==void 0){e.target=this;const r=i.slice(0);for(let s=0,a=r.length;s<a;s++)r[s].call(this,e);e.target=null}}}const wn=["00","01","02","03","04","05","06","07","08","09","0a","0b","0c","0d","0e","0f","10","11","12","13","14","15","16","17","18","19","1a","1b","1c","1d","1e","1f","20","21","22","23","24","25","26","27","28","29","2a","2b","2c","2d","2e","2f","30","31","32","33","34","35","36","37","38","39","3a","3b","3c","3d","3e","3f","40","41","42","43","44","45","46","47","48","49","4a","4b","4c","4d","4e","4f","50","51","52","53","54","55","56","57","58","59","5a","5b","5c","5d","5e","5f","60","61","62","63","64","65","66","67","68","69","6a","6b","6c","6d","6e","6f","70","71","72","73","74","75","76","77","78","79","7a","7b","7c","7d","7e","7f","80","81","82","83","84","85","86","87","88","89","8a","8b","8c","8d","8e","8f","90","91","92","93","94","95","96","97","98","99","9a","9b","9c","9d","9e","9f","a0","a1","a2","a3","a4","a5","a6","a7","a8","a9","aa","ab","ac","ad","ae","af","b0","b1","b2","b3","b4","b5","b6","b7","b8","b9","ba","bb","bc","bd","be","bf","c0","c1","c2","c3","c4","c5","c6","c7","c8","c9","ca","cb","cc","cd","ce","cf","d0","d1","d2","d3","d4","d5","d6","d7","d8","d9","da","db","dc","dd","de","df","e0","e1","e2","e3","e4","e5","e6","e7","e8","e9","ea","eb","ec","ed","ee","ef","f0","f1","f2","f3","f4","f5","f6","f7","f8","f9","fa","fb","fc","fd","fe","ff"],xc=Math.PI/180,Xl=180/Math.PI;function Kr(){const n=Math.random()*4294967295|0,e=Math.random()*4294967295|0,t=Math.random()*4294967295|0,i=Math.random()*4294967295|0;return(wn[n&255]+wn[n>>8&255]+wn[n>>16&255]+wn[n>>24&255]+"-"+wn[e&255]+wn[e>>8&255]+"-"+wn[e>>16&15|64]+wn[e>>24&255]+"-"+wn[t&63|128]+wn[t>>8&255]+"-"+wn[t>>16&255]+wn[t>>24&255]+wn[i&255]+wn[i>>8&255]+wn[i>>16&255]+wn[i>>24&255]).toLowerCase()}function yt(n,e,t){return Math.max(e,Math.min(t,n))}function MM(n,e){return(n%e+e)%e}function Mc(n,e,t){return(1-t)*n+t*e}function nf(n){return Math.pow(2,Math.floor(Math.log2(n)))}function nc(n){switch(n.constructor){case Uint32Array:return 4294967295;case Uint16Array:return 65535;case Uint8Array:case Uint8ClampedArray:return 255;case Int32Array:return 2147483647;case Int16Array:return 32767;case Int8Array:return 127;default:return}}function Cm(n,e){if(e.constructor===Float32Array||typeof Float16Array<"u"&&e.constructor===Float16Array)return n;const t=nc(e);if(t===void 0)throw new Error("THREE.MathUtils: Invalid component type.");return Math.max(n/t,-1)}function Pm(n,e){if(e.constructor===Float32Array||typeof Float16Array<"u"&&e.constructor===Float16Array)return n;const t=nc(e);if(t===void 0)throw new Error("THREE.MathUtils: Invalid component type.");return Math.round(n*t)}class ke{static{this.prototype.isVector2=!0}constructor(e=0,t=0){this.x=e,this.y=t}get width(){return this.x}set width(e){this.x=e}get height(){return this.y}set height(e){this.y=e}set(e,t){return this.x=e,this.y=t,this}setScalar(e){return this.x=e,this.y=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;default:throw new Error("THREE.Vector2: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;default:throw new Error("THREE.Vector2: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y)}copy(e){return this.x=e.x,this.y=e.y,this}add(e){return this.x+=e.x,this.y+=e.y,this}addScalar(e){return this.x+=e,this.y+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this}subScalar(e){return this.x-=e,this.y-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this}multiply(e){return this.x*=e.x,this.y*=e.y,this}multiplyScalar(e){return this.x*=e,this.y*=e,this}divide(e){return this.x/=e.x,this.y/=e.y,this}divideScalar(e){return this.multiplyScalar(1/e)}applyMatrix3(e){const t=this.x,i=this.y,r=e.elements;return this.x=r[0]*t+r[3]*i+r[6],this.y=r[1]*t+r[4]*i+r[7],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this}clamp(e,t){return this.x=yt(this.x,e.x,t.x),this.y=yt(this.y,e.y,t.y),this}clampScalar(e,t){return this.x=yt(this.x,e,t),this.y=yt(this.y,e,t),this}clampLength(e,t){const i=this.length();return this.divideScalar(i||1).multiplyScalar(yt(i,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this}negate(){return this.x=-this.x,this.y=-this.y,this}dot(e){return this.x*e.x+this.y*e.y}cross(e){return this.x*e.y-this.y*e.x}lengthSq(){return this.x*this.x+this.y*this.y}length(){return Math.sqrt(this.x*this.x+this.y*this.y)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)}normalize(){return this.divideScalar(this.length()||1)}angle(){return Math.atan2(-this.y,-this.x)+Math.PI}angleTo(e){const t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;const i=this.dot(e)/t;return Math.acos(yt(i,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){const t=this.x-e.x,i=this.y-e.y;return t*t+i*i}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this}lerpVectors(e,t,i){return this.x=e.x+(t.x-e.x)*i,this.y=e.y+(t.y-e.y)*i,this}equals(e){return e.x===this.x&&e.y===this.y}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this}rotateAround(e,t){const i=Math.cos(t),r=Math.sin(t),s=this.x-e.x,a=this.y-e.y;return this.x=s*i-a*r+e.x,this.y=s*r+a*i+e.y,this}random(){return this.x=Math.random(),this.y=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y}}class Ea{constructor(e=0,t=0,i=0,r=1){this.isQuaternion=!0,this._x=e,this._y=t,this._z=i,this._w=r}static slerpFlat(e,t,i,r,s,a,o){let l=i[r+0],c=i[r+1],u=i[r+2],f=i[r+3],h=s[a+0],d=s[a+1],g=s[a+2],x=s[a+3];if(f!==x||l!==h||c!==d||u!==g){let m=l*h+c*d+u*g+f*x;m<0&&(h=-h,d=-d,g=-g,x=-x,m=-m);let v=1-o;if(m<.9995){const M=Math.acos(m),w=Math.sin(M);v=Math.sin(v*M)/w,o=Math.sin(o*M)/w,l=l*v+h*o,c=c*v+d*o,u=u*v+g*o,f=f*v+x*o}else{l=l*v+h*o,c=c*v+d*o,u=u*v+g*o,f=f*v+x*o;const M=1/Math.sqrt(l*l+c*c+u*u+f*f);l*=M,c*=M,u*=M,f*=M}}e[t]=l,e[t+1]=c,e[t+2]=u,e[t+3]=f}static multiplyQuaternionsFlat(e,t,i,r,s,a){const o=i[r],l=i[r+1],c=i[r+2],u=i[r+3],f=s[a],h=s[a+1],d=s[a+2],g=s[a+3];return e[t]=o*g+u*f+l*d-c*h,e[t+1]=l*g+u*h+c*f-o*d,e[t+2]=c*g+u*d+o*h-l*f,e[t+3]=u*g-o*f-l*h-c*d,e}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get w(){return this._w}set w(e){this._w=e,this._onChangeCallback()}set(e,t,i,r){return this._x=e,this._y=t,this._z=i,this._w=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._w)}copy(e){return this._x=e.x,this._y=e.y,this._z=e.z,this._w=e.w,this._onChangeCallback(),this}setFromEuler(e,t=!0){const i=e._x,r=e._y,s=e._z,a=e._order,o=Math.cos,l=Math.sin,c=o(i/2),u=o(r/2),f=o(s/2),h=l(i/2),d=l(r/2),g=l(s/2);switch(a){case"XYZ":this._x=h*u*f+c*d*g,this._y=c*d*f-h*u*g,this._z=c*u*g+h*d*f,this._w=c*u*f-h*d*g;break;case"YXZ":this._x=h*u*f+c*d*g,this._y=c*d*f-h*u*g,this._z=c*u*g-h*d*f,this._w=c*u*f+h*d*g;break;case"ZXY":this._x=h*u*f-c*d*g,this._y=c*d*f+h*u*g,this._z=c*u*g+h*d*f,this._w=c*u*f-h*d*g;break;case"ZYX":this._x=h*u*f-c*d*g,this._y=c*d*f+h*u*g,this._z=c*u*g-h*d*f,this._w=c*u*f+h*d*g;break;case"YZX":this._x=h*u*f+c*d*g,this._y=c*d*f+h*u*g,this._z=c*u*g-h*d*f,this._w=c*u*f-h*d*g;break;case"XZY":this._x=h*u*f-c*d*g,this._y=c*d*f-h*u*g,this._z=c*u*g+h*d*f,this._w=c*u*f+h*d*g;break;default:pt("Quaternion: .setFromEuler() encountered an unknown order: "+a)}return t===!0&&this._onChangeCallback(),this}setFromAxisAngle(e,t){const i=t/2,r=Math.sin(i);return this._x=e.x*r,this._y=e.y*r,this._z=e.z*r,this._w=Math.cos(i),this._onChangeCallback(),this}setFromRotationMatrix(e){const t=e.elements,i=t[0],r=t[4],s=t[8],a=t[1],o=t[5],l=t[9],c=t[2],u=t[6],f=t[10],h=i+o+f;if(h>0){const d=.5/Math.sqrt(h+1);this._w=.25/d,this._x=(u-l)*d,this._y=(s-c)*d,this._z=(a-r)*d}else if(i>o&&i>f){const d=2*Math.sqrt(1+i-o-f);this._w=(u-l)/d,this._x=.25*d,this._y=(r+a)/d,this._z=(s+c)/d}else if(o>f){const d=2*Math.sqrt(1+o-i-f);this._w=(s-c)/d,this._x=(r+a)/d,this._y=.25*d,this._z=(l+u)/d}else{const d=2*Math.sqrt(1+f-i-o);this._w=(a-r)/d,this._x=(s+c)/d,this._y=(l+u)/d,this._z=.25*d}return this._onChangeCallback(),this}setFromUnitVectors(e,t){let i=e.dot(t)+1;return i<1e-8?(i=0,Math.abs(e.x)>Math.abs(e.z)?(this._x=-e.y,this._y=e.x,this._z=0,this._w=i):(this._x=0,this._y=-e.z,this._z=e.y,this._w=i)):(this._x=e.y*t.z-e.z*t.y,this._y=e.z*t.x-e.x*t.z,this._z=e.x*t.y-e.y*t.x,this._w=i),this.normalize()}angleTo(e){return 2*Math.acos(Math.abs(yt(this.dot(e),-1,1)))}rotateTowards(e,t){const i=this.angleTo(e);if(i===0)return this;const r=Math.min(1,t/i);return this.slerp(e,r),this}identity(){return this.set(0,0,0,1)}invert(){return this.conjugate()}conjugate(){return this._x*=-1,this._y*=-1,this._z*=-1,this._onChangeCallback(),this}dot(e){return this._x*e._x+this._y*e._y+this._z*e._z+this._w*e._w}lengthSq(){return this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w}length(){return Math.sqrt(this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w)}normalize(){let e=this.length();return e===0?(this._x=0,this._y=0,this._z=0,this._w=1):(e=1/e,this._x=this._x*e,this._y=this._y*e,this._z=this._z*e,this._w=this._w*e),this._onChangeCallback(),this}multiply(e){return this.multiplyQuaternions(this,e)}premultiply(e){return this.multiplyQuaternions(e,this)}multiplyQuaternions(e,t){const i=e._x,r=e._y,s=e._z,a=e._w,o=t._x,l=t._y,c=t._z,u=t._w;return this._x=i*u+a*o+r*c-s*l,this._y=r*u+a*l+s*o-i*c,this._z=s*u+a*c+i*l-r*o,this._w=a*u-i*o-r*l-s*c,this._onChangeCallback(),this}slerp(e,t){let i=e._x,r=e._y,s=e._z,a=e._w,o=this.dot(e);o<0&&(i=-i,r=-r,s=-s,a=-a,o=-o);let l=1-t;if(o<.9995){const c=Math.acos(o),u=Math.sin(c);l=Math.sin(l*c)/u,t=Math.sin(t*c)/u,this._x=this._x*l+i*t,this._y=this._y*l+r*t,this._z=this._z*l+s*t,this._w=this._w*l+a*t,this._onChangeCallback()}else this._x=this._x*l+i*t,this._y=this._y*l+r*t,this._z=this._z*l+s*t,this._w=this._w*l+a*t,this.normalize();return this}slerpQuaternions(e,t,i){return this.copy(e).slerp(t,i)}random(){const e=2*Math.PI*Math.random(),t=2*Math.PI*Math.random(),i=Math.random(),r=Math.sqrt(1-i),s=Math.sqrt(i);return this.set(r*Math.sin(e),r*Math.cos(e),s*Math.sin(t),s*Math.cos(t))}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._w===this._w}fromArray(e,t=0){return this._x=e[t],this._y=e[t+1],this._z=e[t+2],this._w=e[t+3],this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._w,e}fromBufferAttribute(e,t){return this._x=e.getX(t),this._y=e.getY(t),this._z=e.getZ(t),this._w=e.getW(t),this._onChangeCallback(),this}toJSON(){return this.toArray()}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._w}}class K{static{this.prototype.isVector3=!0}constructor(e=0,t=0,i=0){this.x=e,this.y=t,this.z=i}set(e,t,i){return i===void 0&&(i=this.z),this.x=e,this.y=t,this.z=i,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;default:throw new Error("THREE.Vector3: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;default:throw new Error("THREE.Vector3: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this}multiplyVectors(e,t){return this.x=e.x*t.x,this.y=e.y*t.y,this.z=e.z*t.z,this}applyEuler(e){return this.applyQuaternion(Gh.setFromEuler(e))}applyAxisAngle(e,t){return this.applyQuaternion(Gh.setFromAxisAngle(e,t))}applyMatrix3(e){const t=this.x,i=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[3]*i+s[6]*r,this.y=s[1]*t+s[4]*i+s[7]*r,this.z=s[2]*t+s[5]*i+s[8]*r,this}applyNormalMatrix(e){return this.applyMatrix3(e).normalize()}applyMatrix4(e){const t=this.x,i=this.y,r=this.z,s=e.elements,a=1/(s[3]*t+s[7]*i+s[11]*r+s[15]);return this.x=(s[0]*t+s[4]*i+s[8]*r+s[12])*a,this.y=(s[1]*t+s[5]*i+s[9]*r+s[13])*a,this.z=(s[2]*t+s[6]*i+s[10]*r+s[14])*a,this}applyQuaternion(e){const t=this.x,i=this.y,r=this.z,s=e.x,a=e.y,o=e.z,l=e.w,c=2*(a*r-o*i),u=2*(o*t-s*r),f=2*(s*i-a*t);return this.x=t+l*c+a*f-o*u,this.y=i+l*u+o*c-s*f,this.z=r+l*f+s*u-a*c,this}project(e){return this.applyMatrix4(e.matrixWorldInverse).applyMatrix4(e.projectionMatrix)}unproject(e){return this.applyMatrix4(e.projectionMatrixInverse).applyMatrix4(e.matrixWorld)}transformDirection(e){const t=this.x,i=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[4]*i+s[8]*r,this.y=s[1]*t+s[5]*i+s[9]*r,this.z=s[2]*t+s[6]*i+s[10]*r,this.normalize()}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this}divideScalar(e){return this.multiplyScalar(1/e)}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this}clamp(e,t){return this.x=yt(this.x,e.x,t.x),this.y=yt(this.y,e.y,t.y),this.z=yt(this.z,e.z,t.z),this}clampScalar(e,t){return this.x=yt(this.x,e,t),this.y=yt(this.y,e,t),this.z=yt(this.z,e,t),this}clampLength(e,t){const i=this.length();return this.divideScalar(i||1).multiplyScalar(yt(i,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this}lerpVectors(e,t,i){return this.x=e.x+(t.x-e.x)*i,this.y=e.y+(t.y-e.y)*i,this.z=e.z+(t.z-e.z)*i,this}cross(e){return this.crossVectors(this,e)}crossVectors(e,t){const i=e.x,r=e.y,s=e.z,a=t.x,o=t.y,l=t.z;return this.x=r*l-s*o,this.y=s*a-i*l,this.z=i*o-r*a,this}projectOnVector(e){const t=e.lengthSq();if(t===0)return this.set(0,0,0);const i=e.dot(this)/t;return this.copy(e).multiplyScalar(i)}projectOnPlane(e){return Sc.copy(this).projectOnVector(e),this.sub(Sc)}reflect(e){return this.sub(Sc.copy(e).multiplyScalar(2*this.dot(e)))}angleTo(e){const t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;const i=this.dot(e)/t;return Math.acos(yt(i,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){const t=this.x-e.x,i=this.y-e.y,r=this.z-e.z;return t*t+i*i+r*r}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)+Math.abs(this.z-e.z)}setFromSpherical(e){return this.setFromSphericalCoords(e.radius,e.phi,e.theta)}setFromSphericalCoords(e,t,i){const r=Math.sin(t)*e;return this.x=r*Math.sin(i),this.y=Math.cos(t)*e,this.z=r*Math.cos(i),this}setFromCylindrical(e){return this.setFromCylindricalCoords(e.radius,e.theta,e.y)}setFromCylindricalCoords(e,t,i){return this.x=e*Math.sin(t),this.y=i,this.z=e*Math.cos(t),this}setFromMatrixPosition(e){const t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this}setFromMatrixScale(e){const t=this.setFromMatrixColumn(e,0).length(),i=this.setFromMatrixColumn(e,1).length(),r=this.setFromMatrixColumn(e,2).length();return this.x=t,this.y=i,this.z=r,this}setFromMatrixColumn(e,t){return this.fromArray(e.elements,t*4)}setFromMatrix3Column(e,t){return this.fromArray(e.elements,t*3)}setFromEuler(e){return this.x=e._x,this.y=e._y,this.z=e._z,this}setFromColor(e){return this.x=e.r,this.y=e.g,this.z=e.b,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this}randomDirection(){const e=Math.random()*Math.PI*2,t=Math.random()*2-1,i=Math.sqrt(1-t*t);return this.x=i*Math.cos(e),this.y=t,this.z=i*Math.sin(e),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z}}const Sc=new K,Gh=new Ea;class vt{static{this.prototype.isMatrix3=!0}constructor(e,t,i,r,s,a,o,l,c){this.elements=[1,0,0,0,1,0,0,0,1],e!==void 0&&this.set(e,t,i,r,s,a,o,l,c)}set(e,t,i,r,s,a,o,l,c){const u=this.elements;return u[0]=e,u[1]=r,u[2]=o,u[3]=t,u[4]=s,u[5]=l,u[6]=i,u[7]=a,u[8]=c,this}identity(){return this.set(1,0,0,0,1,0,0,0,1),this}copy(e){const t=this.elements,i=e.elements;return t[0]=i[0],t[1]=i[1],t[2]=i[2],t[3]=i[3],t[4]=i[4],t[5]=i[5],t[6]=i[6],t[7]=i[7],t[8]=i[8],this}extractBasis(e,t,i){return e.setFromMatrix3Column(this,0),t.setFromMatrix3Column(this,1),i.setFromMatrix3Column(this,2),this}setFromMatrix4(e){const t=e.elements;return this.set(t[0],t[4],t[8],t[1],t[5],t[9],t[2],t[6],t[10]),this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){const i=e.elements,r=t.elements,s=this.elements,a=i[0],o=i[3],l=i[6],c=i[1],u=i[4],f=i[7],h=i[2],d=i[5],g=i[8],x=r[0],m=r[3],v=r[6],M=r[1],w=r[4],S=r[7],R=r[2],T=r[5],_=r[8];return s[0]=a*x+o*M+l*R,s[3]=a*m+o*w+l*T,s[6]=a*v+o*S+l*_,s[1]=c*x+u*M+f*R,s[4]=c*m+u*w+f*T,s[7]=c*v+u*S+f*_,s[2]=h*x+d*M+g*R,s[5]=h*m+d*w+g*T,s[8]=h*v+d*S+g*_,this}multiplyScalar(e){const t=this.elements;return t[0]*=e,t[3]*=e,t[6]*=e,t[1]*=e,t[4]*=e,t[7]*=e,t[2]*=e,t[5]*=e,t[8]*=e,this}determinant(){const e=this.elements,t=e[0],i=e[1],r=e[2],s=e[3],a=e[4],o=e[5],l=e[6],c=e[7],u=e[8];return t*a*u-t*o*c-i*s*u+i*o*l+r*s*c-r*a*l}invert(){const e=this.elements,t=e[0],i=e[1],r=e[2],s=e[3],a=e[4],o=e[5],l=e[6],c=e[7],u=e[8],f=u*a-o*c,h=o*l-u*s,d=c*s-a*l,g=t*f+i*h+r*d;if(g===0)return this.set(0,0,0,0,0,0,0,0,0);const x=1/g;return e[0]=f*x,e[1]=(r*c-u*i)*x,e[2]=(o*i-r*a)*x,e[3]=h*x,e[4]=(u*t-r*l)*x,e[5]=(r*s-o*t)*x,e[6]=d*x,e[7]=(i*l-c*t)*x,e[8]=(a*t-i*s)*x,this}transpose(){let e;const t=this.elements;return e=t[1],t[1]=t[3],t[3]=e,e=t[2],t[2]=t[6],t[6]=e,e=t[5],t[5]=t[7],t[7]=e,this}getNormalMatrix(e){return this.setFromMatrix4(e).invert().transpose()}transposeIntoArray(e){const t=this.elements;return e[0]=t[0],e[1]=t[3],e[2]=t[6],e[3]=t[1],e[4]=t[4],e[5]=t[7],e[6]=t[2],e[7]=t[5],e[8]=t[8],this}setUvTransform(e,t,i,r,s,a,o){const l=Math.cos(s),c=Math.sin(s);return this.set(i*l,i*c,-i*(l*a+c*o)+a+e,-r*c,r*l,-r*(-c*a+l*o)+o+t,0,0,1),this}scale(e,t){return vr("Matrix3: .scale() is deprecated. Use .makeScale() instead."),this.premultiply(yc.makeScale(e,t)),this}rotate(e){return vr("Matrix3: .rotate() is deprecated. Use .makeRotation() instead."),this.premultiply(yc.makeRotation(-e)),this}translate(e,t){return vr("Matrix3: .translate() is deprecated. Use .makeTranslation() instead."),this.premultiply(yc.makeTranslation(e,t)),this}makeTranslation(e,t){return e.isVector2?this.set(1,0,e.x,0,1,e.y,0,0,1):this.set(1,0,e,0,1,t,0,0,1),this}makeRotation(e){const t=Math.cos(e),i=Math.sin(e);return this.set(t,-i,0,i,t,0,0,0,1),this}makeScale(e,t){return this.set(e,0,0,0,t,0,0,0,1),this}equals(e){const t=this.elements,i=e.elements;for(let r=0;r<9;r++)if(t[r]!==i[r])return!1;return!0}fromArray(e,t=0){for(let i=0;i<9;i++)this.elements[i]=e[i+t];return this}toArray(e=[],t=0){const i=this.elements;return e[t]=i[0],e[t+1]=i[1],e[t+2]=i[2],e[t+3]=i[3],e[t+4]=i[4],e[t+5]=i[5],e[t+6]=i[6],e[t+7]=i[7],e[t+8]=i[8],e}clone(){return new this.constructor().fromArray(this.elements)}}const yc=new vt,Hh=new vt().set(.4123908,.3575843,.1804808,.212639,.7151687,.0721923,.0193308,.1191948,.9505322),Vh=new vt().set(3.2409699,-1.5373832,-.4986108,-.9692436,1.8759675,.0415551,.0556301,-.203977,1.0569715);function SM(){const n={enabled:!0,workingColorSpace:Gl,spaces:{},convert:function(r,s,a){return this.enabled===!1||s===a||!s||!a||(this.spaces[s].transfer===Ot&&(r.r=_r(r.r),r.g=_r(r.g),r.b=_r(r.b)),this.spaces[s].primaries!==this.spaces[a].primaries&&(r.applyMatrix3(this.spaces[s].toXYZ),r.applyMatrix3(this.spaces[a].fromXYZ)),this.spaces[a].transfer===Ot&&(r.r=na(r.r),r.g=na(r.g),r.b=na(r.b))),r},workingToColorSpace:function(r,s){return this.convert(r,this.workingColorSpace,s)},colorSpaceToWorking:function(r,s){return this.convert(r,s,this.workingColorSpace)},getPrimaries:function(r){return this.spaces[r].primaries},getTransfer:function(r){return r===Or?Hl:this.spaces[r].transfer},getToneMappingMode:function(r){return this.spaces[r].outputColorSpaceConfig.toneMappingMode||"standard"},getLuminanceCoefficients:function(r,s=this.workingColorSpace){return r.fromArray(this.spaces[s].luminanceCoefficients)},define:function(r){Object.assign(this.spaces,r)},_getMatrix:function(r,s,a){return r.copy(this.spaces[a].fromXYZ).multiply(this.spaces[s].toXYZ)},_getDrawingBufferColorSpace:function(r){return this.spaces[r].outputColorSpaceConfig.drawingBufferColorSpace},_getUnpackColorSpace:function(r=this.workingColorSpace){return this.spaces[r].workingColorSpaceConfig.unpackColorSpace}},e=[.64,.33,.3,.6,.15,.06],t=[.2126,.7152,.0722],i=[.3127,.329];return n.define({[Gl]:{primaries:e,whitePoint:i,transfer:Hl,toXYZ:Hh,fromXYZ:Vh,luminanceCoefficients:t,workingColorSpaceConfig:{unpackColorSpace:jn},outputColorSpaceConfig:{drawingBufferColorSpace:jn}},[jn]:{primaries:e,whitePoint:i,transfer:Ot,toXYZ:Hh,fromXYZ:Vh,luminanceCoefficients:t,outputColorSpaceConfig:{drawingBufferColorSpace:jn}}}),n}const Tt=SM();function _r(n){return n<.04045?n*.0773993808:Math.pow(n*.9478672986+.0521327014,2.4)}function na(n){return n<.0031308?n*12.92:1.055*Math.pow(n,.41666)-.055}let Ps;class yM{static getDataURL(e,t="image/png"){if(/^data:/i.test(e.src)||typeof HTMLCanvasElement>"u")return e.src;let i;if(e instanceof HTMLCanvasElement)i=e;else{Ps===void 0&&(Ps=Vl("canvas")),Ps.width=e.width,Ps.height=e.height;const r=Ps.getContext("2d");e instanceof ImageData?r.putImageData(e,0,0):r.drawImage(e,0,0,e.width,e.height),i=Ps}return i.toDataURL(t)}static sRGBToLinear(e){if(typeof HTMLImageElement<"u"&&e instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&e instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&e instanceof ImageBitmap){const t=Vl("canvas");t.width=e.width,t.height=e.height;const i=t.getContext("2d");i.drawImage(e,0,0,e.width,e.height);const r=i.getImageData(0,0,e.width,e.height),s=r.data;for(let a=0;a<s.length;a++)s[a]=_r(s[a]/255)*255;return i.putImageData(r,0,0),t}else if(e.data){const t=e.data.slice(0);for(let i=0;i<t.length;i++)t instanceof Uint8Array||t instanceof Uint8ClampedArray?t[i]=Math.floor(_r(t[i]/255)*255):t[i]=_r(t[i]);return{data:t,width:e.width,height:e.height}}else return pt("ImageUtils.sRGBToLinear(): Unsupported image type. No color space conversion applied."),e}}let bM=0;class qf{constructor(e=null){this.isTextureSource=!0,Object.defineProperty(this,"id",{value:bM++}),this.uuid=Kr(),this.data=e,this.dataReady=!0,this.version=0}getSize(e){const t=this.data;return typeof HTMLVideoElement<"u"&&t instanceof HTMLVideoElement?e.set(t.videoWidth,t.videoHeight,0):typeof VideoFrame<"u"&&t instanceof VideoFrame?e.set(t.displayWidth,t.displayHeight,0):t!==null?e.set(t.width||0,t.height||0,t.depth||0):e.set(0,0,0),e}set needsUpdate(e){e===!0&&this.version++}toJSON(e){const t=e===void 0||typeof e=="string";if(!t&&e.images[this.uuid]!==void 0)return e.images[this.uuid];const i={uuid:this.uuid,url:""},r=this.data;if(r!==null){let s;if(Array.isArray(r)){s=[];for(let a=0,o=r.length;a<o;a++)r[a].isDataTexture?s.push(bc(r[a].image)):s.push(bc(r[a]))}else s=bc(r);i.url=s}return t||(e.images[this.uuid]=i),i}}function bc(n){return typeof HTMLImageElement<"u"&&n instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&n instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&n instanceof ImageBitmap?yM.getDataURL(n):n.data?{data:Array.from(n.data),width:n.width,height:n.height,type:n.data.constructor.name}:(pt("Texture: Unable to serialize Texture."),{})}let wM=0;const wc=new K;class Pn extends As{constructor(e=Pn.DEFAULT_IMAGE,t=Pn.DEFAULT_MAPPING,i=mr,r=mr,s=Xn,a=ua,o=Xi,l=ni,c=Pn.DEFAULT_ANISOTROPY,u=Or){super(),this.isTexture=!0,Object.defineProperty(this,"id",{value:wM++}),this.uuid=Kr(),this.name="",this.source=new qf(e),this.mipmaps=[],this.mapping=t,this.channel=0,this.wrapS=i,this.wrapT=r,this.magFilter=s,this.minFilter=a,this.anisotropy=c,this.format=o,this.internalFormat=null,this.type=l,this.offset=new ke(0,0),this.repeat=new ke(1,1),this.center=new ke(0,0),this.rotation=0,this.matrixAutoUpdate=!0,this.matrix=new vt,this.generateMipmaps=!0,this.mipmapsAutoUpdate=!0,this.premultiplyAlpha=!1,this.flipY=!0,this.unpackAlignment=4,this.colorSpace=u,this.userData={},this.updateRanges=[],this.version=0,this.onUpdate=null,this.renderTarget=null,this.isRenderTargetTexture=!1,this.isArrayTexture=!!(e&&e.depth&&e.depth>1),this.pmremVersion=0,this.isPMREMTexture=!1,this.normalized=!1}get width(){return this.source.getSize(wc).x}get height(){return this.source.getSize(wc).y}get depth(){return this.source.getSize(wc).z}get image(){return this.source.data}set image(e){this.source.data=e}updateMatrix(){this.matrix.setUvTransform(this.offset.x,this.offset.y,this.repeat.x,this.repeat.y,this.rotation,this.center.x,this.center.y)}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}clone(){return new this.constructor().copy(this)}copy(e){return this.name=e.name,this.source=e.source,this.mipmaps=e.mipmaps.slice(0),this.mapping=e.mapping,this.channel=e.channel,this.wrapS=e.wrapS,this.wrapT=e.wrapT,this.magFilter=e.magFilter,this.minFilter=e.minFilter,this.anisotropy=e.anisotropy,this.format=e.format,this.internalFormat=e.internalFormat,this.type=e.type,this.normalized=e.normalized,this.offset.copy(e.offset),this.repeat.copy(e.repeat),this.center.copy(e.center),this.rotation=e.rotation,this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrix.copy(e.matrix),this.generateMipmaps=e.generateMipmaps,this.mipmapsAutoUpdate=e.mipmapsAutoUpdate,this.premultiplyAlpha=e.premultiplyAlpha,this.flipY=e.flipY,this.unpackAlignment=e.unpackAlignment,this.colorSpace=e.colorSpace,this.renderTarget=e.renderTarget,this.isRenderTargetTexture=e.isRenderTargetTexture,this.isPMREMTexture=e.isPMREMTexture,this.isArrayTexture=e.isArrayTexture,this.userData=JSON.parse(JSON.stringify(e.userData)),this.needsUpdate=!0,this}setValues(e){for(const t in e){const i=e[t];if(i===void 0){pt(`Texture.setValues(): parameter '${t}' has value of undefined.`);continue}const r=this[t];if(r===void 0){pt(`Texture.setValues(): property '${t}' does not exist.`);continue}r&&i&&r.isVector2&&i.isVector2||r&&i&&r.isVector3&&i.isVector3||r&&i&&r.isMatrix3&&i.isMatrix3?r.copy(i):this[t]=i}}toJSON(e){const t=e===void 0||typeof e=="string";if(!t&&e.textures[this.uuid]!==void 0)return e.textures[this.uuid];const i={metadata:{version:4.7,type:"Texture",generator:"Texture.toJSON"},uuid:this.uuid,name:this.name,image:this.source.toJSON(e).uuid,mapping:this.mapping,channel:this.channel,repeat:[this.repeat.x,this.repeat.y],offset:[this.offset.x,this.offset.y],center:[this.center.x,this.center.y],rotation:this.rotation,wrap:[this.wrapS,this.wrapT],format:this.format,internalFormat:this.internalFormat,type:this.type,normalized:this.normalized,colorSpace:this.colorSpace,minFilter:this.minFilter,magFilter:this.magFilter,anisotropy:this.anisotropy,flipY:this.flipY,generateMipmaps:this.generateMipmaps,mipmapsAutoUpdate:this.mipmapsAutoUpdate,premultiplyAlpha:this.premultiplyAlpha,unpackAlignment:this.unpackAlignment};return Object.keys(this.userData).length>0&&(i.userData=this.userData),t||(e.textures[this.uuid]=i),i}dispose(){this.dispatchEvent({type:"dispose"})}transformUv(e){if(this.mapping!==gm)return e;if(e.applyMatrix3(this.matrix),e.x<0||e.x>1)switch(this.wrapS){case wu:e.x=e.x-Math.floor(e.x);break;case mr:e.x=e.x<0?0:1;break;case Eu:Math.abs(Math.floor(e.x)%2)===1?e.x=Math.ceil(e.x)-e.x:e.x=e.x-Math.floor(e.x);break}if(e.y<0||e.y>1)switch(this.wrapT){case wu:e.y=e.y-Math.floor(e.y);break;case mr:e.y=e.y<0?0:1;break;case Eu:Math.abs(Math.floor(e.y)%2)===1?e.y=Math.ceil(e.y)-e.y:e.y=e.y-Math.floor(e.y);break}return this.flipY&&(e.y=1-e.y),e}set needsUpdate(e){e===!0&&(this.version++,this.source.needsUpdate=!0)}set needsPMREMUpdate(e){e===!0&&this.pmremVersion++}}Pn.DEFAULT_IMAGE=null;Pn.DEFAULT_MAPPING=gm;Pn.DEFAULT_ANISOTROPY=1;class Zt{static{this.prototype.isVector4=!0}constructor(e=0,t=0,i=0,r=1){this.x=e,this.y=t,this.z=i,this.w=r}get width(){return this.z}set width(e){this.z=e}get height(){return this.w}set height(e){this.w=e}set(e,t,i,r){return this.x=e,this.y=t,this.z=i,this.w=r,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this.w=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setW(e){return this.w=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;case 3:this.w=t;break;default:throw new Error("THREE.Vector4: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;case 3:return this.w;default:throw new Error("THREE.Vector4: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z,this.w)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this.w=e.w!==void 0?e.w:1,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this.w+=e.w,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this.w+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this.w=e.w+t.w,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this.w+=e.w*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this.w-=e.w,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this.w-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this.w=e.w-t.w,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this.w*=e.w,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this.w*=e,this}applyMatrix4(e){const t=this.x,i=this.y,r=this.z,s=this.w,a=e.elements;return this.x=a[0]*t+a[4]*i+a[8]*r+a[12]*s,this.y=a[1]*t+a[5]*i+a[9]*r+a[13]*s,this.z=a[2]*t+a[6]*i+a[10]*r+a[14]*s,this.w=a[3]*t+a[7]*i+a[11]*r+a[15]*s,this}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this.w/=e.w,this}divideScalar(e){return this.multiplyScalar(1/e)}setAxisAngleFromQuaternion(e){const t=yt(e.w,-1,1);this.w=2*Math.acos(t);const i=Math.sqrt(1-t*t);return i<1e-4?(this.x=1,this.y=0,this.z=0):(this.x=e.x/i,this.y=e.y/i,this.z=e.z/i),this}setAxisAngleFromRotationMatrix(e){let t,i,r,s;const l=e.elements,c=l[0],u=l[4],f=l[8],h=l[1],d=l[5],g=l[9],x=l[2],m=l[6],v=l[10];if(Math.abs(u-h)<.01&&Math.abs(f-x)<.01&&Math.abs(g-m)<.01){if(Math.abs(u+h)<.1&&Math.abs(f+x)<.1&&Math.abs(g+m)<.1&&Math.abs(c+d+v-3)<.1)return this.set(1,0,0,0),this;t=Math.PI;const w=(c+1)/2,S=(d+1)/2,R=(v+1)/2,T=(u+h)/4,_=(f+x)/4,b=(g+m)/4;return w>S&&w>R?w<.01?(i=0,r=.707106781,s=.707106781):(i=Math.sqrt(w),r=T/i,s=_/i):S>R?S<.01?(i=.707106781,r=0,s=.707106781):(r=Math.sqrt(S),i=T/r,s=b/r):R<.01?(i=.707106781,r=.707106781,s=0):(s=Math.sqrt(R),i=_/s,r=b/s),this.set(i,r,s,t),this}let M=Math.sqrt((m-g)*(m-g)+(f-x)*(f-x)+(h-u)*(h-u));return Math.abs(M)<.001&&(M=1),this.x=(m-g)/M,this.y=(f-x)/M,this.z=(h-u)/M,this.w=Math.acos((c+d+v-1)/2),this}setFromMatrixPosition(e){const t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this.w=t[15],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this.w=Math.min(this.w,e.w),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this.w=Math.max(this.w,e.w),this}clamp(e,t){return this.x=yt(this.x,e.x,t.x),this.y=yt(this.y,e.y,t.y),this.z=yt(this.z,e.z,t.z),this.w=yt(this.w,e.w,t.w),this}clampScalar(e,t){return this.x=yt(this.x,e,t),this.y=yt(this.y,e,t),this.z=yt(this.z,e,t),this.w=yt(this.w,e,t),this}clampLength(e,t){const i=this.length();return this.divideScalar(i||1).multiplyScalar(yt(i,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this.w=Math.floor(this.w),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this.w=Math.ceil(this.w),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this.w=Math.round(this.w),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this.w=Math.trunc(this.w),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this.w=-this.w,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z+this.w*e.w}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)+Math.abs(this.w)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this.w+=(e.w-this.w)*t,this}lerpVectors(e,t,i){return this.x=e.x+(t.x-e.x)*i,this.y=e.y+(t.y-e.y)*i,this.z=e.z+(t.z-e.z)*i,this.w=e.w+(t.w-e.w)*i,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z&&e.w===this.w}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this.w=e[t+3],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e[t+3]=this.w,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this.w=e.getW(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this.w=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z,yield this.w}}class EM extends As{constructor(e=1,t=1,i={}){super(),i=Object.assign({generateMipmaps:!1,internalFormat:null,minFilter:Xn,depthBuffer:!0,stencilBuffer:!1,resolveColorBuffer:!0,resolveDepthBuffer:!0,resolveStencilBuffer:!0,storeMultisampledColorBuffer:!0,storeMultisampledDepthBuffer:!0,storeMultisampledStencilBuffer:!0,depthTexture:null,samples:0,count:1,depth:1,multiview:!1,useArrayDepthTexture:!1},i),this.isRenderTarget=!0,this.width=e,this.height=t,this.depth=i.depth,this.scissor=new Zt(0,0,e,t),this.scissorTest=!1,this.viewport=new Zt(0,0,e,t),this.textures=[];const r=i.count;for(let s=0;s<r;s++)this.textures[s]=new Pn({width:e,height:t,depth:i.depth}),this.textures[s].isRenderTargetTexture=!0,this.textures[s].renderTarget=this;this._setTextureOptions(i),this.depthBuffer=i.depthBuffer,this.stencilBuffer=i.stencilBuffer,this.resolveColorBuffer=i.resolveColorBuffer,this.resolveDepthBuffer=i.resolveDepthBuffer,this.resolveStencilBuffer=i.resolveStencilBuffer,this.storeMultisampledColorBuffer=i.storeMultisampledColorBuffer,this.storeMultisampledDepthBuffer=i.storeMultisampledDepthBuffer,this.storeMultisampledStencilBuffer=i.storeMultisampledStencilBuffer,this._depthTexture=null,this.depthTexture=i.depthTexture,this.samples=i.samples,this.multiview=i.multiview,this.useArrayDepthTexture=i.useArrayDepthTexture}_setTextureOptions(e={}){const t={minFilter:Xn,generateMipmaps:!1,flipY:!1,internalFormat:null};e.mapping!==void 0&&(t.mapping=e.mapping),e.wrapS!==void 0&&(t.wrapS=e.wrapS),e.wrapT!==void 0&&(t.wrapT=e.wrapT),e.wrapR!==void 0&&(t.wrapR=e.wrapR),e.magFilter!==void 0&&(t.magFilter=e.magFilter),e.minFilter!==void 0&&(t.minFilter=e.minFilter),e.format!==void 0&&(t.format=e.format),e.type!==void 0&&(t.type=e.type),e.anisotropy!==void 0&&(t.anisotropy=e.anisotropy),e.colorSpace!==void 0&&(t.colorSpace=e.colorSpace),e.flipY!==void 0&&(t.flipY=e.flipY),e.generateMipmaps!==void 0&&(t.generateMipmaps=e.generateMipmaps),e.mipmapsAutoUpdate!==void 0&&(t.mipmapsAutoUpdate=e.mipmapsAutoUpdate),e.internalFormat!==void 0&&(t.internalFormat=e.internalFormat);for(let i=0;i<this.textures.length;i++)this.textures[i].setValues(t)}get texture(){return this.textures[0]}set texture(e){this.textures[0]=e}set depthTexture(e){this._depthTexture!==null&&this._depthTexture.renderTarget===this&&(this._depthTexture.renderTarget=null),e!==null&&e.renderTarget===null&&(e.renderTarget=this),this._depthTexture=e}get depthTexture(){return this._depthTexture}setSize(e,t,i=1){if(this.width!==e||this.height!==t||this.depth!==i){this.width=e,this.height=t,this.depth=i;for(let s=0,a=this.textures.length;s<a;s++){const o=this.textures[s],l=o.images?o.images[0]:o.image;l.width=e,l.height=t,l.depth=i,o.isData3DTexture!==!0&&(o.isArrayTexture=l.depth>1)}const r=this._depthTexture;this.textures.length===0&&r!==null&&r.renderTarget===this&&(r.image.width=e,r.image.height=t,r.image.depth=i),this.dispose()}this.viewport.set(0,0,e,t),this.scissor.set(0,0,e,t)}clone(){return new this.constructor().copy(this)}copy(e){this.width=e.width,this.height=e.height,this.depth=e.depth,this.scissor.copy(e.scissor),this.scissorTest=e.scissorTest,this.viewport.copy(e.viewport),this.textures.length=0;for(let t=0,i=e.textures.length;t<i;t++){this.textures[t]=e.textures[t].clone(),this.textures[t].isRenderTargetTexture=!0,this.textures[t].renderTarget=this;const r=Object.assign({},e.textures[t].image);this.textures[t].source=new qf(r)}if(this.depthBuffer=e.depthBuffer,this.stencilBuffer=e.stencilBuffer,this.resolveColorBuffer=e.resolveColorBuffer,this.resolveDepthBuffer=e.resolveDepthBuffer,this.resolveStencilBuffer=e.resolveStencilBuffer,this.storeMultisampledColorBuffer=e.storeMultisampledColorBuffer,this.storeMultisampledDepthBuffer=e.storeMultisampledDepthBuffer,this.storeMultisampledStencilBuffer=e.storeMultisampledStencilBuffer,e.depthTexture!==null)if(e.depthTexture.renderTarget===e){const t=e.depthTexture.clone();t.renderTarget=null,this.depthTexture=t}else this.depthTexture=e.depthTexture;else this.depthTexture=null;return this.samples=e.samples,this.multiview=e.multiview,this.useArrayDepthTexture=e.useArrayDepthTexture,this}dispose(){this.dispatchEvent({type:"dispose"})}}class Zi extends EM{constructor(e=1,t=1,i={}){super(e,t,i),this.isWebGLRenderTarget=!0}}class Lm extends Pn{constructor(e=null,t=1,i=1,r=1){super(null),this.isDataArrayTexture=!0,this.image={data:e,width:t,height:i,depth:r},this.magFilter=Qt,this.minFilter=Qt,this.wrapR=mr,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1,this.layerUpdates=new Set}copy(e){return super.copy(e),this.wrapR=e.wrapR,this}addLayerUpdate(e){this.layerUpdates.add(e)}clearLayerUpdates(){this.layerUpdates.clear()}}class TM extends Pn{constructor(e=null,t=1,i=1,r=1){super(null),this.isData3DTexture=!0,this.image={data:e,width:t,height:i,depth:r},this.magFilter=Qt,this.minFilter=Qt,this.wrapR=mr,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}copy(e){return super.copy(e),this.wrapR=e.wrapR,this}}class Ft{static{this.prototype.isMatrix4=!0}constructor(e,t,i,r,s,a,o,l,c,u,f,h,d,g,x,m){this.elements=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],e!==void 0&&this.set(e,t,i,r,s,a,o,l,c,u,f,h,d,g,x,m)}set(e,t,i,r,s,a,o,l,c,u,f,h,d,g,x,m){const v=this.elements;return v[0]=e,v[4]=t,v[8]=i,v[12]=r,v[1]=s,v[5]=a,v[9]=o,v[13]=l,v[2]=c,v[6]=u,v[10]=f,v[14]=h,v[3]=d,v[7]=g,v[11]=x,v[15]=m,this}identity(){return this.set(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1),this}clone(){return new Ft().fromArray(this.elements)}copy(e){const t=this.elements,i=e.elements;return t[0]=i[0],t[1]=i[1],t[2]=i[2],t[3]=i[3],t[4]=i[4],t[5]=i[5],t[6]=i[6],t[7]=i[7],t[8]=i[8],t[9]=i[9],t[10]=i[10],t[11]=i[11],t[12]=i[12],t[13]=i[13],t[14]=i[14],t[15]=i[15],this}copyPosition(e){const t=this.elements,i=e.elements;return t[12]=i[12],t[13]=i[13],t[14]=i[14],this}setFromMatrix3(e){const t=e.elements;return this.set(t[0],t[3],t[6],0,t[1],t[4],t[7],0,t[2],t[5],t[8],0,0,0,0,1),this}extractBasis(e,t,i){return this.determinantAffine()===0?(e.set(1,0,0),t.set(0,1,0),i.set(0,0,1),this):(e.setFromMatrixColumn(this,0),t.setFromMatrixColumn(this,1),i.setFromMatrixColumn(this,2),this)}makeBasis(e,t,i){return this.set(e.x,t.x,i.x,0,e.y,t.y,i.y,0,e.z,t.z,i.z,0,0,0,0,1),this}extractRotation(e){if(e.determinantAffine()===0)return this.identity();const t=this.elements,i=e.elements,r=1/Ls.setFromMatrixColumn(e,0).length(),s=1/Ls.setFromMatrixColumn(e,1).length(),a=1/Ls.setFromMatrixColumn(e,2).length();return t[0]=i[0]*r,t[1]=i[1]*r,t[2]=i[2]*r,t[3]=0,t[4]=i[4]*s,t[5]=i[5]*s,t[6]=i[6]*s,t[7]=0,t[8]=i[8]*a,t[9]=i[9]*a,t[10]=i[10]*a,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromEuler(e){const t=this.elements,i=e.x,r=e.y,s=e.z,a=Math.cos(i),o=Math.sin(i),l=Math.cos(r),c=Math.sin(r),u=Math.cos(s),f=Math.sin(s);if(e.order==="XYZ"){const h=a*u,d=a*f,g=o*u,x=o*f;t[0]=l*u,t[4]=-l*f,t[8]=c,t[1]=d+g*c,t[5]=h-x*c,t[9]=-o*l,t[2]=x-h*c,t[6]=g+d*c,t[10]=a*l}else if(e.order==="YXZ"){const h=l*u,d=l*f,g=c*u,x=c*f;t[0]=h+x*o,t[4]=g*o-d,t[8]=a*c,t[1]=a*f,t[5]=a*u,t[9]=-o,t[2]=d*o-g,t[6]=x+h*o,t[10]=a*l}else if(e.order==="ZXY"){const h=l*u,d=l*f,g=c*u,x=c*f;t[0]=h-x*o,t[4]=-a*f,t[8]=g+d*o,t[1]=d+g*o,t[5]=a*u,t[9]=x-h*o,t[2]=-a*c,t[6]=o,t[10]=a*l}else if(e.order==="ZYX"){const h=a*u,d=a*f,g=o*u,x=o*f;t[0]=l*u,t[4]=g*c-d,t[8]=h*c+x,t[1]=l*f,t[5]=x*c+h,t[9]=d*c-g,t[2]=-c,t[6]=o*l,t[10]=a*l}else if(e.order==="YZX"){const h=a*l,d=a*c,g=o*l,x=o*c;t[0]=l*u,t[4]=x-h*f,t[8]=g*f+d,t[1]=f,t[5]=a*u,t[9]=-o*u,t[2]=-c*u,t[6]=d*f+g,t[10]=h-x*f}else if(e.order==="XZY"){const h=a*l,d=a*c,g=o*l,x=o*c;t[0]=l*u,t[4]=-f,t[8]=c*u,t[1]=h*f+x,t[5]=a*u,t[9]=d*f-g,t[2]=g*f-d,t[6]=o*u,t[10]=x*f+h}return t[3]=0,t[7]=0,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromQuaternion(e){return this.compose(AM,e,RM)}lookAt(e,t,i){const r=this.elements;return $n.subVectors(e,t),$n.lengthSq()===0&&($n.z=1),$n.normalize(),Pr.crossVectors(i,$n),Pr.lengthSq()===0&&(Math.abs(i.z)===1?$n.x+=1e-4:$n.z+=1e-4,$n.normalize(),Pr.crossVectors(i,$n)),Pr.normalize(),Fo.crossVectors($n,Pr),r[0]=Pr.x,r[4]=Fo.x,r[8]=$n.x,r[1]=Pr.y,r[5]=Fo.y,r[9]=$n.y,r[2]=Pr.z,r[6]=Fo.z,r[10]=$n.z,this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){const i=e.elements,r=t.elements,s=this.elements,a=i[0],o=i[4],l=i[8],c=i[12],u=i[1],f=i[5],h=i[9],d=i[13],g=i[2],x=i[6],m=i[10],v=i[14],M=i[3],w=i[7],S=i[11],R=i[15],T=r[0],_=r[4],b=r[8],F=r[12],C=r[1],I=r[5],U=r[9],D=r[13],O=r[2],k=r[6],ne=r[10],H=r[14],fe=r[3],$=r[7],ae=r[11],we=r[15];return s[0]=a*T+o*C+l*O+c*fe,s[4]=a*_+o*I+l*k+c*$,s[8]=a*b+o*U+l*ne+c*ae,s[12]=a*F+o*D+l*H+c*we,s[1]=u*T+f*C+h*O+d*fe,s[5]=u*_+f*I+h*k+d*$,s[9]=u*b+f*U+h*ne+d*ae,s[13]=u*F+f*D+h*H+d*we,s[2]=g*T+x*C+m*O+v*fe,s[6]=g*_+x*I+m*k+v*$,s[10]=g*b+x*U+m*ne+v*ae,s[14]=g*F+x*D+m*H+v*we,s[3]=M*T+w*C+S*O+R*fe,s[7]=M*_+w*I+S*k+R*$,s[11]=M*b+w*U+S*ne+R*ae,s[15]=M*F+w*D+S*H+R*we,this}multiplyScalar(e){const t=this.elements;return t[0]*=e,t[4]*=e,t[8]*=e,t[12]*=e,t[1]*=e,t[5]*=e,t[9]*=e,t[13]*=e,t[2]*=e,t[6]*=e,t[10]*=e,t[14]*=e,t[3]*=e,t[7]*=e,t[11]*=e,t[15]*=e,this}determinant(){const e=this.elements,t=e[0],i=e[4],r=e[8],s=e[12],a=e[1],o=e[5],l=e[9],c=e[13],u=e[2],f=e[6],h=e[10],d=e[14],g=e[3],x=e[7],m=e[11],v=e[15],M=l*d-c*h,w=o*d-c*f,S=o*h-l*f,R=a*d-c*u,T=a*h-l*u,_=a*f-o*u;return t*(x*M-m*w+v*S)-i*(g*M-m*R+v*T)+r*(g*w-x*R+v*_)-s*(g*S-x*T+m*_)}determinantAffine(){const e=this.elements,t=e[0],i=e[4],r=e[8],s=e[1],a=e[5],o=e[9],l=e[2],c=e[6],u=e[10];return t*(a*u-o*c)-i*(s*u-o*l)+r*(s*c-a*l)}transpose(){const e=this.elements;let t;return t=e[1],e[1]=e[4],e[4]=t,t=e[2],e[2]=e[8],e[8]=t,t=e[6],e[6]=e[9],e[9]=t,t=e[3],e[3]=e[12],e[12]=t,t=e[7],e[7]=e[13],e[13]=t,t=e[11],e[11]=e[14],e[14]=t,this}setPosition(e,t,i){const r=this.elements;return e.isVector3?(r[12]=e.x,r[13]=e.y,r[14]=e.z):(r[12]=e,r[13]=t,r[14]=i),this}invert(){const e=this.elements,t=e[0],i=e[1],r=e[2],s=e[3],a=e[4],o=e[5],l=e[6],c=e[7],u=e[8],f=e[9],h=e[10],d=e[11],g=e[12],x=e[13],m=e[14],v=e[15],M=t*o-i*a,w=t*l-r*a,S=t*c-s*a,R=i*l-r*o,T=i*c-s*o,_=r*c-s*l,b=u*x-f*g,F=u*m-h*g,C=u*v-d*g,I=f*m-h*x,U=f*v-d*x,D=h*v-d*m,O=M*D-w*U+S*I+R*C-T*F+_*b;if(O===0)return this.set(0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0);const k=1/O;return e[0]=(o*D-l*U+c*I)*k,e[1]=(r*U-i*D-s*I)*k,e[2]=(x*_-m*T+v*R)*k,e[3]=(h*T-f*_-d*R)*k,e[4]=(l*C-a*D-c*F)*k,e[5]=(t*D-r*C+s*F)*k,e[6]=(m*S-g*_-v*w)*k,e[7]=(u*_-h*S+d*w)*k,e[8]=(a*U-o*C+c*b)*k,e[9]=(i*C-t*U-s*b)*k,e[10]=(g*T-x*S+v*M)*k,e[11]=(f*S-u*T-d*M)*k,e[12]=(o*F-a*I-l*b)*k,e[13]=(t*I-i*F+r*b)*k,e[14]=(x*w-g*R-m*M)*k,e[15]=(u*R-f*w+h*M)*k,this}scale(e){const t=this.elements,i=e.x,r=e.y,s=e.z;return t[0]*=i,t[4]*=r,t[8]*=s,t[1]*=i,t[5]*=r,t[9]*=s,t[2]*=i,t[6]*=r,t[10]*=s,t[3]*=i,t[7]*=r,t[11]*=s,this}getMaxScaleOnAxis(){const e=this.elements,t=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],i=e[4]*e[4]+e[5]*e[5]+e[6]*e[6],r=e[8]*e[8]+e[9]*e[9]+e[10]*e[10];return Math.sqrt(Math.max(t,i,r))}makeTranslation(e,t,i){return e.isVector3?this.set(1,0,0,e.x,0,1,0,e.y,0,0,1,e.z,0,0,0,1):this.set(1,0,0,e,0,1,0,t,0,0,1,i,0,0,0,1),this}makeRotationX(e){const t=Math.cos(e),i=Math.sin(e);return this.set(1,0,0,0,0,t,-i,0,0,i,t,0,0,0,0,1),this}makeRotationY(e){const t=Math.cos(e),i=Math.sin(e);return this.set(t,0,i,0,0,1,0,0,-i,0,t,0,0,0,0,1),this}makeRotationZ(e){const t=Math.cos(e),i=Math.sin(e);return this.set(t,-i,0,0,i,t,0,0,0,0,1,0,0,0,0,1),this}makeRotationAxis(e,t){const i=Math.cos(t),r=Math.sin(t),s=1-i,a=e.x,o=e.y,l=e.z,c=s*a,u=s*o;return this.set(c*a+i,c*o-r*l,c*l+r*o,0,c*o+r*l,u*o+i,u*l-r*a,0,c*l-r*o,u*l+r*a,s*l*l+i,0,0,0,0,1),this}makeScale(e,t,i){return this.set(e,0,0,0,0,t,0,0,0,0,i,0,0,0,0,1),this}makeShear(e,t,i,r,s,a){return this.set(1,i,s,0,e,1,a,0,t,r,1,0,0,0,0,1),this}compose(e,t,i){const r=this.elements,s=t._x,a=t._y,o=t._z,l=t._w,c=s+s,u=a+a,f=o+o,h=s*c,d=s*u,g=s*f,x=a*u,m=a*f,v=o*f,M=l*c,w=l*u,S=l*f,R=i.x,T=i.y,_=i.z;return r[0]=(1-(x+v))*R,r[1]=(d+S)*R,r[2]=(g-w)*R,r[3]=0,r[4]=(d-S)*T,r[5]=(1-(h+v))*T,r[6]=(m+M)*T,r[7]=0,r[8]=(g+w)*_,r[9]=(m-M)*_,r[10]=(1-(h+x))*_,r[11]=0,r[12]=e.x,r[13]=e.y,r[14]=e.z,r[15]=1,this}decompose(e,t,i){const r=this.elements;e.x=r[12],e.y=r[13],e.z=r[14];const s=this.determinantAffine();if(s===0)return i.set(1,1,1),t.identity(),this;let a=Ls.set(r[0],r[1],r[2]).length();const o=Ls.set(r[4],r[5],r[6]).length(),l=Ls.set(r[8],r[9],r[10]).length();s<0&&(a=-a),Ci.copy(this);const c=1/a,u=1/o,f=1/l;return Ci.elements[0]*=c,Ci.elements[1]*=c,Ci.elements[2]*=c,Ci.elements[4]*=u,Ci.elements[5]*=u,Ci.elements[6]*=u,Ci.elements[8]*=f,Ci.elements[9]*=f,Ci.elements[10]*=f,t.setFromRotationMatrix(Ci),i.x=a,i.y=o,i.z=l,this}makePerspective(e,t,i,r,s,a,o=Ui,l=!1){const c=this.elements,u=2*s/(t-e),f=2*s/(i-r),h=(t+e)/(t-e),d=(i+r)/(i-r);let g,x;if(l)g=s/(a-s),x=a*s/(a-s);else if(o===Ui)g=-(a+s)/(a-s),x=-2*a*s/(a-s);else if(o===vo)g=-a/(a-s),x=-a*s/(a-s);else throw new Error("THREE.Matrix4.makePerspective(): Invalid coordinate system: "+o);return c[0]=u,c[4]=0,c[8]=h,c[12]=0,c[1]=0,c[5]=f,c[9]=d,c[13]=0,c[2]=0,c[6]=0,c[10]=g,c[14]=x,c[3]=0,c[7]=0,c[11]=-1,c[15]=0,this}makeOrthographic(e,t,i,r,s,a,o=Ui,l=!1){const c=this.elements,u=2/(t-e),f=2/(i-r),h=-(t+e)/(t-e),d=-(i+r)/(i-r);let g,x;if(l)g=1/(a-s),x=a/(a-s);else if(o===Ui)g=-2/(a-s),x=-(a+s)/(a-s);else if(o===vo)g=-1/(a-s),x=-s/(a-s);else throw new Error("THREE.Matrix4.makeOrthographic(): Invalid coordinate system: "+o);return c[0]=u,c[4]=0,c[8]=0,c[12]=h,c[1]=0,c[5]=f,c[9]=0,c[13]=d,c[2]=0,c[6]=0,c[10]=g,c[14]=x,c[3]=0,c[7]=0,c[11]=0,c[15]=1,this}equals(e){const t=this.elements,i=e.elements;for(let r=0;r<16;r++)if(t[r]!==i[r])return!1;return!0}fromArray(e,t=0){for(let i=0;i<16;i++)this.elements[i]=e[i+t];return this}toArray(e=[],t=0){const i=this.elements;return e[t]=i[0],e[t+1]=i[1],e[t+2]=i[2],e[t+3]=i[3],e[t+4]=i[4],e[t+5]=i[5],e[t+6]=i[6],e[t+7]=i[7],e[t+8]=i[8],e[t+9]=i[9],e[t+10]=i[10],e[t+11]=i[11],e[t+12]=i[12],e[t+13]=i[13],e[t+14]=i[14],e[t+15]=i[15],e}}const Ls=new K,Ci=new Ft,AM=new K(0,0,0),RM=new K(1,1,1),Pr=new K,Fo=new K,$n=new K,Wh=new Ft,Xh=new Ea;class Er{constructor(e=0,t=0,i=0,r=Er.DEFAULT_ORDER){this.isEuler=!0,this._x=e,this._y=t,this._z=i,this._order=r}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get order(){return this._order}set order(e){this._order=e,this._onChangeCallback()}set(e,t,i,r=this._order){return this._x=e,this._y=t,this._z=i,this._order=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._order)}copy(e){return this._x=e._x,this._y=e._y,this._z=e._z,this._order=e._order,this._onChangeCallback(),this}setFromRotationMatrix(e,t=this._order,i=!0){const r=e.elements,s=r[0],a=r[4],o=r[8],l=r[1],c=r[5],u=r[9],f=r[2],h=r[6],d=r[10];switch(t){case"XYZ":this._y=Math.asin(yt(o,-1,1)),Math.abs(o)<.9999999?(this._x=Math.atan2(-u,d),this._z=Math.atan2(-a,s)):(this._x=Math.atan2(h,c),this._z=0);break;case"YXZ":this._x=Math.asin(-yt(u,-1,1)),Math.abs(u)<.9999999?(this._y=Math.atan2(o,d),this._z=Math.atan2(l,c)):(this._y=Math.atan2(-f,s),this._z=0);break;case"ZXY":this._x=Math.asin(yt(h,-1,1)),Math.abs(h)<.9999999?(this._y=Math.atan2(-f,d),this._z=Math.atan2(-a,c)):(this._y=0,this._z=Math.atan2(l,s));break;case"ZYX":this._y=Math.asin(-yt(f,-1,1)),Math.abs(f)<.9999999?(this._x=Math.atan2(h,d),this._z=Math.atan2(l,s)):(this._x=0,this._z=Math.atan2(-a,c));break;case"YZX":this._z=Math.asin(yt(l,-1,1)),Math.abs(l)<.9999999?(this._x=Math.atan2(-u,c),this._y=Math.atan2(-f,s)):(this._x=0,this._y=Math.atan2(o,d));break;case"XZY":this._z=Math.asin(-yt(a,-1,1)),Math.abs(a)<.9999999?(this._x=Math.atan2(h,c),this._y=Math.atan2(o,s)):(this._x=Math.atan2(-u,d),this._y=0);break;default:pt("Euler: .setFromRotationMatrix() encountered an unknown order: "+t)}return this._order=t,i===!0&&this._onChangeCallback(),this}setFromQuaternion(e,t,i){return Wh.makeRotationFromQuaternion(e),this.setFromRotationMatrix(Wh,t,i)}setFromVector3(e,t=this._order){return this.set(e.x,e.y,e.z,t)}reorder(e){return Xh.setFromEuler(this),this.setFromQuaternion(Xh,e)}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._order===this._order}fromArray(e){return this._x=e[0],this._y=e[1],this._z=e[2],e[3]!==void 0&&(this._order=e[3]),this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._order,e}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._order}}Er.DEFAULT_ORDER="XYZ";class Im{constructor(){this.mask=1}set(e){this.mask=(1<<e|0)>>>0}enable(e){this.mask|=1<<e|0}enableAll(){this.mask=-1}toggle(e){this.mask^=1<<e|0}disable(e){this.mask&=~(1<<e|0)}disableAll(){this.mask=0}test(e){return(this.mask&e.mask)!==0}isEnabled(e){return(this.mask&(1<<e|0))!==0}}let CM=0;const qh=new K,Is=new Ea,sr=new Ft,Oo=new K,Na=new K,PM=new K,LM=new Ea,Yh=new K(1,0,0),Zh=new K(0,1,0),Jh=new K(0,0,1),Kh={type:"added"},IM={type:"removed"},Ns={type:"childadded",child:null},Ec={type:"childremoved",child:null};let Tc=!0,Ac=!0;class cn extends As{constructor(){super(),this.isObject3D=!0,Object.defineProperty(this,"id",{value:CM++}),this.uuid=Kr(),this.name="",this.type="Object3D",this.parent=null,this.children=[],this.up=cn.DEFAULT_UP.clone();const e=new K,t=new Er,i=new Ea,r=new K(1,1,1);function s(){i.setFromEuler(t,!1)}function a(){t.setFromQuaternion(i,void 0,!1)}t._onChange(s),i._onChange(a),Object.defineProperties(this,{position:{configurable:!0,enumerable:!0,value:e},rotation:{configurable:!0,enumerable:!0,value:t},quaternion:{configurable:!0,enumerable:!0,value:i},scale:{configurable:!0,enumerable:!0,value:r},modelViewMatrix:{value:new Ft},normalMatrix:{value:new vt}}),this.matrix=new Ft,this.matrixWorld=new Ft,this.matrixAutoUpdate=Tc,this.matrixWorldAutoUpdate=Ac,this.matrixWorldNeedsUpdate=!1,this.layers=new Im,this.visible=!0,this.castShadow=!1,this.receiveShadow=!1,this.frustumCulled=!0,this.renderOrder=0,this.animations=[],this.customDepthMaterial=void 0,this.customDistanceMaterial=void 0,this.static=!1,this.userData={},this.pivot=null}onBeforeShadow(){}onAfterShadow(){}onBeforeRender(){}onAfterRender(){}applyMatrix4(e){this.matrixAutoUpdate&&this.updateMatrix(),this.matrix.premultiply(e),this.matrix.decompose(this.position,this.quaternion,this.scale),this.pivot!==null&&this.position.copy(this.pivot).applyMatrix4(this.matrix).sub(this.pivot)}applyQuaternion(e){return this.quaternion.premultiply(e),this}setRotationFromAxisAngle(e,t){this.quaternion.setFromAxisAngle(e,t)}setRotationFromEuler(e){this.quaternion.setFromEuler(e,!0)}setRotationFromMatrix(e){this.quaternion.setFromRotationMatrix(e)}setRotationFromQuaternion(e){this.quaternion.copy(e)}rotateOnAxis(e,t){return Is.setFromAxisAngle(e,t),this.quaternion.multiply(Is),this}rotateOnWorldAxis(e,t){return Is.setFromAxisAngle(e,t),this.quaternion.premultiply(Is),this}rotateX(e){return this.rotateOnAxis(Yh,e)}rotateY(e){return this.rotateOnAxis(Zh,e)}rotateZ(e){return this.rotateOnAxis(Jh,e)}translateOnAxis(e,t){return qh.copy(e).applyQuaternion(this.quaternion),this.position.add(qh.multiplyScalar(t)),this}translateX(e){return this.translateOnAxis(Yh,e)}translateY(e){return this.translateOnAxis(Zh,e)}translateZ(e){return this.translateOnAxis(Jh,e)}localToWorld(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(this.matrixWorld)}worldToLocal(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(sr.copy(this.matrixWorld).invert())}lookAt(e,t,i){e.isVector3?Oo.copy(e):Oo.set(e,t,i);const r=this.parent;this.updateWorldMatrix(!0,!1),Na.setFromMatrixPosition(this.matrixWorld),this.isCamera||this.isLight?sr.lookAt(Na,Oo,this.up):sr.lookAt(Oo,Na,this.up),this.quaternion.setFromRotationMatrix(sr),r&&(sr.extractRotation(r.matrixWorld),Is.setFromRotationMatrix(sr),this.quaternion.premultiply(Is.invert()))}add(e){if(arguments.length>1){for(let t=0;t<arguments.length;t++)this.add(arguments[t]);return this}return e===this?(Ct("Object3D.add: object can't be added as a child of itself.",e),this):(e&&e.isObject3D?(e.removeFromParent(),e.parent=this,this.children.push(e),e.dispatchEvent(Kh),Ns.child=e,this.dispatchEvent(Ns),Ns.child=null):Ct("Object3D.add: object not an instance of THREE.Object3D.",e),this)}remove(e){if(arguments.length>1){for(let i=0;i<arguments.length;i++)this.remove(arguments[i]);return this}const t=this.children.indexOf(e);return t!==-1&&(e.parent=null,this.children.splice(t,1),e.dispatchEvent(IM),Ec.child=e,this.dispatchEvent(Ec),Ec.child=null),this}removeFromParent(){const e=this.parent;return e!==null&&e.remove(this),this}clear(){return this.remove(...this.children)}attach(e){return this.updateWorldMatrix(!0,!1),sr.copy(this.matrixWorld).invert(),e.parent!==null&&(e.parent.updateWorldMatrix(!0,!1),sr.multiply(e.parent.matrixWorld)),e.applyMatrix4(sr),e.removeFromParent(),e.parent=this,this.children.push(e),e.updateWorldMatrix(!1,!0),e.dispatchEvent(Kh),Ns.child=e,this.dispatchEvent(Ns),Ns.child=null,this}getObjectById(e){return this.getObjectByProperty("id",e)}getObjectByName(e){return this.getObjectByProperty("name",e)}getObjectByProperty(e,t){if(this[e]===t)return this;for(let i=0,r=this.children.length;i<r;i++){const a=this.children[i].getObjectByProperty(e,t);if(a!==void 0)return a}}getObjectsByProperty(e,t,i=[]){this[e]===t&&i.push(this);const r=this.children;for(let s=0,a=r.length;s<a;s++)r[s].getObjectsByProperty(e,t,i);return i}getWorldPosition(e){return this.updateWorldMatrix(!0,!1),e.setFromMatrixPosition(this.matrixWorld)}getWorldQuaternion(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(Na,e,PM),e}getWorldScale(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(Na,LM,e),e}getWorldDirection(e){this.updateWorldMatrix(!0,!1);const t=this.matrixWorld.elements;return e.set(t[8],t[9],t[10]).normalize()}raycast(){}intersectsFrustum(){return!0}traverse(e){e(this);const t=this.children;for(let i=0,r=t.length;i<r;i++)t[i].traverse(e)}traverseVisible(e){if(this.visible===!1)return;e(this);const t=this.children;for(let i=0,r=t.length;i<r;i++)t[i].traverseVisible(e)}traverseAncestors(e){const t=this.parent;t!==null&&(e(t),t.traverseAncestors(e))}updateMatrix(){this.matrix.compose(this.position,this.quaternion,this.scale);const e=this.pivot;if(e!==null){const t=e.x,i=e.y,r=e.z,s=this.matrix.elements;s[12]+=t-s[0]*t-s[4]*i-s[8]*r,s[13]+=i-s[1]*t-s[5]*i-s[9]*r,s[14]+=r-s[2]*t-s[6]*i-s[10]*r}this.matrixWorldNeedsUpdate=!0}updateMatrixWorld(e){this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||e)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,e=!0);const t=this.children;for(let i=0,r=t.length;i<r;i++)t[i].updateMatrixWorld(e)}updateWorldMatrix(e,t,i=!1){const r=this.parent;if(e===!0&&r!==null&&r.updateWorldMatrix(!0,!1)===!0&&(i=!0),this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||i)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,i=!0),t===!0){const s=this.children;for(let a=0,o=s.length;a<o;a++)s[a].updateWorldMatrix(!1,!0,i)}return i}toJSON(e){const t=e===void 0||typeof e=="string",i={};t&&(e={geometries:{},materials:{},textures:{},images:{},shapes:{},skeletons:{},animations:{},nodes:{}},i.metadata={version:4.7,type:"Object",generator:"Object3D.toJSON"});const r={};r.uuid=this.uuid,r.type=this.type,r.name=this.name,r.castShadow=this.castShadow,r.receiveShadow=this.receiveShadow,r.visible=this.visible,r.frustumCulled=this.frustumCulled,r.renderOrder=this.renderOrder,r.static=this.static,r.matrixAutoUpdate=this.matrixAutoUpdate,r.matrixWorldAutoUpdate=this.matrixWorldAutoUpdate,Object.keys(this.userData).length>0&&(r.userData=this.userData),r.layers=this.layers.mask,r.matrix=this.matrix.toArray(),r.up=this.up.toArray(),this.pivot!==null&&(r.pivot=this.pivot.toArray()),this.morphTargetDictionary!==void 0&&(r.morphTargetDictionary=Object.assign({},this.morphTargetDictionary)),this.morphTargetInfluences!==void 0&&(r.morphTargetInfluences=this.morphTargetInfluences.slice()),this.isMesh&&(r.count=this.count),this.isInstancedMesh&&(r.type="InstancedMesh",r.instanceMatrix=this.instanceMatrix.toJSON(),this.instanceColor!==null&&(r.instanceColor=this.instanceColor.toJSON()),this.morphTexture!==null&&(r.morphTexture=this.morphTexture.toJSON(e))),this.isBatchedMesh&&(r.type="BatchedMesh",r.perObjectFrustumCulled=this.perObjectFrustumCulled,r.sortObjects=this.sortObjects,r.drawRanges=this._drawRanges,r.reservedRanges=this._reservedRanges,r.geometryInfo=this._geometryInfo.map(o=>({...o,boundingBox:o.boundingBox?o.boundingBox.toJSON():void 0,boundingSphere:o.boundingSphere?o.boundingSphere.toJSON():void 0})),r.instanceInfo=this._instanceInfo.map(o=>({...o})),r.availableInstanceIds=this._availableInstanceIds.slice(),r.availableGeometryIds=this._availableGeometryIds.slice(),r.nextIndexStart=this._nextIndexStart,r.nextVertexStart=this._nextVertexStart,r.geometryCount=this._geometryCount,r.maxInstanceCount=this._maxInstanceCount,r.maxVertexCount=this._maxVertexCount,r.maxIndexCount=this._maxIndexCount,r.geometryInitialized=this._geometryInitialized,r.matricesTexture=this._matricesTexture.toJSON(e),r.indirectTexture=this._indirectTexture.toJSON(e),this._colorsTexture!==null&&(r.colorsTexture=this._colorsTexture.toJSON(e)),this.boundingSphere!==null&&(r.boundingSphere=this.boundingSphere.toJSON()),this.boundingBox!==null&&(r.boundingBox=this.boundingBox.toJSON()));function s(o,l){return o[l.uuid]===void 0&&(o[l.uuid]=l.toJSON(e)),l.uuid}if(this.isScene)this.background&&(this.background.isColor?r.background=this.background.toJSON():this.background.isTexture&&(r.background=this.background.toJSON(e).uuid)),this.environment&&this.environment.isTexture&&this.environment.isRenderTargetTexture!==!0&&(r.environment=this.environment.toJSON(e).uuid);else if(this.isMesh||this.isLine||this.isPoints){r.geometry=s(e.geometries,this.geometry);const o=this.geometry.parameters;if(o!==void 0&&o.shapes!==void 0){const l=o.shapes;if(Array.isArray(l))for(let c=0,u=l.length;c<u;c++){const f=l[c];s(e.shapes,f)}else s(e.shapes,l)}}if(this.isSkinnedMesh&&(r.bindMode=this.bindMode,r.bindMatrix=this.bindMatrix.toArray(),this.skeleton!==void 0&&(s(e.skeletons,this.skeleton),r.skeleton=this.skeleton.uuid)),this.material!==void 0)if(Array.isArray(this.material)){const o=[];for(let l=0,c=this.material.length;l<c;l++)o.push(s(e.materials,this.material[l]));r.material=o}else r.material=s(e.materials,this.material);if(this.children.length>0){r.children=[];for(let o=0;o<this.children.length;o++)r.children.push(this.children[o].toJSON(e).object)}if(this.animations.length>0){r.animations=[];for(let o=0;o<this.animations.length;o++){const l=this.animations[o];r.animations.push(s(e.animations,l))}}if(t){const o=a(e.geometries),l=a(e.materials),c=a(e.textures),u=a(e.images),f=a(e.shapes),h=a(e.skeletons),d=a(e.animations),g=a(e.nodes);o.length>0&&(i.geometries=o),l.length>0&&(i.materials=l),c.length>0&&(i.textures=c),u.length>0&&(i.images=u),f.length>0&&(i.shapes=f),h.length>0&&(i.skeletons=h),d.length>0&&(i.animations=d),g.length>0&&(i.nodes=g)}return i.object=r,i;function a(o){const l=[];for(const c in o){const u=o[c];delete u.metadata,l.push(u)}return l}}clone(e){return new this.constructor().copy(this,e)}copy(e,t=!0){if(this.name=e.name,this.up.copy(e.up),this.position.copy(e.position),this.rotation.order=e.rotation.order,this.quaternion.copy(e.quaternion),this.scale.copy(e.scale),this.pivot=e.pivot!==null?e.pivot.clone():null,this.matrix.copy(e.matrix),this.matrixWorld.copy(e.matrixWorld),this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrixWorldAutoUpdate=e.matrixWorldAutoUpdate,this.matrixWorldNeedsUpdate=e.matrixWorldNeedsUpdate,this.layers.mask=e.layers.mask,this.visible=e.visible,this.castShadow=e.castShadow,this.receiveShadow=e.receiveShadow,this.frustumCulled=e.frustumCulled,this.renderOrder=e.renderOrder,this.static=e.static,this.animations=e.animations.slice(),this.userData=JSON.parse(JSON.stringify(e.userData)),t===!0)for(let i=0;i<e.children.length;i++){const r=e.children[i];this.add(r.clone())}return this}dispose(){this.dispatchEvent({type:"dispose"})}static get DEFAULT_MATRIX_AUTO_UPDATE(){return vr('Object3D: "DEFAULT_MATRIX_AUTO_UPDATE" has been deprecated. Set "matrixAutoUpdate" per object instead.'),Tc}static set DEFAULT_MATRIX_AUTO_UPDATE(e){vr('Object3D: "DEFAULT_MATRIX_AUTO_UPDATE" has been deprecated. Set "matrixAutoUpdate" per object instead.'),Tc=e}static get DEFAULT_MATRIX_WORLD_AUTO_UPDATE(){return vr('Object3D: "DEFAULT_MATRIX_WORLD_AUTO_UPDATE" has been deprecated. Set "matrixWorldAutoUpdate" per object instead.'),Ac}static set DEFAULT_MATRIX_WORLD_AUTO_UPDATE(e){vr('Object3D: "DEFAULT_MATRIX_WORLD_AUTO_UPDATE" has been deprecated. Set "matrixWorldAutoUpdate" per object instead.'),Ac=e}}cn.DEFAULT_UP=new K(0,1,0);class Ja extends cn{constructor(){super(),this.isGroup=!0,this.type="Group"}}const NM={type:"move"};class Rc{constructor(){this._targetRay=null,this._grip=null,this._hand=null}getHandSpace(){return this._hand===null&&(this._hand=new Ja,this._hand.matrixAutoUpdate=!1,this._hand.visible=!1,this._hand.joints={},this._hand.inputState={pinching:!1}),this._hand}getTargetRaySpace(){return this._targetRay===null&&(this._targetRay=new Ja,this._targetRay.matrixAutoUpdate=!1,this._targetRay.visible=!1,this._targetRay.hasLinearVelocity=!1,this._targetRay.linearVelocity=new K,this._targetRay.hasAngularVelocity=!1,this._targetRay.angularVelocity=new K),this._targetRay}getGripSpace(){return this._grip===null&&(this._grip=new Ja,this._grip.matrixAutoUpdate=!1,this._grip.visible=!1,this._grip.hasLinearVelocity=!1,this._grip.linearVelocity=new K,this._grip.hasAngularVelocity=!1,this._grip.angularVelocity=new K,this._grip.eventsEnabled=!1),this._grip}dispatchEvent(e){return this._targetRay!==null&&this._targetRay.dispatchEvent(e),this._grip!==null&&this._grip.dispatchEvent(e),this._hand!==null&&this._hand.dispatchEvent(e),this}connect(e){if(e&&e.hand){const t=this._hand;if(t)for(const i of e.hand.values())this._getHandJoint(t,i)}return this.dispatchEvent({type:"connected",data:e}),this}disconnect(e){return this.dispatchEvent({type:"disconnected",data:e}),this._targetRay!==null&&(this._targetRay.visible=!1),this._grip!==null&&(this._grip.visible=!1),this._hand!==null&&(this._hand.visible=!1),this}update(e,t,i){let r=null,s=null,a=null;const o=this._targetRay,l=this._grip,c=this._hand;if(e&&t.session.visibilityState!=="visible-blurred"){if(c&&e.hand){a=!0;for(const x of e.hand.values()){const m=t.getJointPose(x,i),v=this._getHandJoint(c,x);m!==null&&(v.matrix.fromArray(m.transform.matrix),v.matrix.decompose(v.position,v.quaternion,v.scale),v.matrixWorldNeedsUpdate=!0,v.jointRadius=m.radius),v.visible=m!==null}const u=c.joints["index-finger-tip"],f=c.joints["thumb-tip"],h=u.position.distanceTo(f.position),d=.02,g=.005;c.inputState.pinching&&h>d+g?(c.inputState.pinching=!1,this.dispatchEvent({type:"pinchend",handedness:e.handedness,target:this})):!c.inputState.pinching&&h<=d-g&&(c.inputState.pinching=!0,this.dispatchEvent({type:"pinchstart",handedness:e.handedness,target:this}))}else l!==null&&e.gripSpace&&(s=t.getPose(e.gripSpace,i),s!==null&&(l.matrix.fromArray(s.transform.matrix),l.matrix.decompose(l.position,l.quaternion,l.scale),l.matrixWorldNeedsUpdate=!0,s.linearVelocity?(l.hasLinearVelocity=!0,l.linearVelocity.copy(s.linearVelocity)):l.hasLinearVelocity=!1,s.angularVelocity?(l.hasAngularVelocity=!0,l.angularVelocity.copy(s.angularVelocity)):l.hasAngularVelocity=!1,l.eventsEnabled&&l.dispatchEvent({type:"gripUpdated",data:e,target:this})));o!==null&&(r=t.getPose(e.targetRaySpace,i),r===null&&s!==null&&(r=s),r!==null&&(o.matrix.fromArray(r.transform.matrix),o.matrix.decompose(o.position,o.quaternion,o.scale),o.matrixWorldNeedsUpdate=!0,r.linearVelocity?(o.hasLinearVelocity=!0,o.linearVelocity.copy(r.linearVelocity)):o.hasLinearVelocity=!1,r.angularVelocity?(o.hasAngularVelocity=!0,o.angularVelocity.copy(r.angularVelocity)):o.hasAngularVelocity=!1,this.dispatchEvent(NM)))}return o!==null&&(o.visible=r!==null),l!==null&&(l.visible=s!==null),c!==null&&(c.visible=a!==null),this}_getHandJoint(e,t){if(e.joints[t.jointName]===void 0){const i=new Ja;i.matrixAutoUpdate=!1,i.visible=!1,e.joints[t.jointName]=i,e.add(i)}return e.joints[t.jointName]}}const Nm={aliceblue:15792383,antiquewhite:16444375,aqua:65535,aquamarine:8388564,azure:15794175,beige:16119260,bisque:16770244,black:0,blanchedalmond:16772045,blue:255,blueviolet:9055202,brown:10824234,burlywood:14596231,cadetblue:6266528,chartreuse:8388352,chocolate:13789470,coral:16744272,cornflowerblue:6591981,cornsilk:16775388,crimson:14423100,cyan:65535,darkblue:139,darkcyan:35723,darkgoldenrod:12092939,darkgray:11119017,darkgreen:25600,darkgrey:11119017,darkkhaki:12433259,darkmagenta:9109643,darkolivegreen:5597999,darkorange:16747520,darkorchid:10040012,darkred:9109504,darksalmon:15308410,darkseagreen:9419919,darkslateblue:4734347,darkslategray:3100495,darkslategrey:3100495,darkturquoise:52945,darkviolet:9699539,deeppink:16716947,deepskyblue:49151,dimgray:6908265,dimgrey:6908265,dodgerblue:2003199,firebrick:11674146,floralwhite:16775920,forestgreen:2263842,fuchsia:16711935,gainsboro:14474460,ghostwhite:16316671,gold:16766720,goldenrod:14329120,gray:8421504,green:32768,greenyellow:11403055,grey:8421504,honeydew:15794160,hotpink:16738740,indianred:13458524,indigo:4915330,ivory:16777200,khaki:15787660,lavender:15132410,lavenderblush:16773365,lawngreen:8190976,lemonchiffon:16775885,lightblue:11393254,lightcoral:15761536,lightcyan:14745599,lightgoldenrodyellow:16448210,lightgray:13882323,lightgreen:9498256,lightgrey:13882323,lightpink:16758465,lightsalmon:16752762,lightseagreen:2142890,lightskyblue:8900346,lightslategray:7833753,lightslategrey:7833753,lightsteelblue:11584734,lightyellow:16777184,lime:65280,limegreen:3329330,linen:16445670,magenta:16711935,maroon:8388608,mediumaquamarine:6737322,mediumblue:205,mediumorchid:12211667,mediumpurple:9662683,mediumseagreen:3978097,mediumslateblue:8087790,mediumspringgreen:64154,mediumturquoise:4772300,mediumvioletred:13047173,midnightblue:1644912,mintcream:16121850,mistyrose:16770273,moccasin:16770229,navajowhite:16768685,navy:128,oldlace:16643558,olive:8421376,olivedrab:7048739,orange:16753920,orangered:16729344,orchid:14315734,palegoldenrod:15657130,palegreen:10025880,paleturquoise:11529966,palevioletred:14381203,papayawhip:16773077,peachpuff:16767673,peru:13468991,pink:16761035,plum:14524637,powderblue:11591910,purple:8388736,rebeccapurple:6697881,red:16711680,rosybrown:12357519,royalblue:4286945,saddlebrown:9127187,salmon:16416882,sandybrown:16032864,seagreen:3050327,seashell:16774638,sienna:10506797,silver:12632256,skyblue:8900331,slateblue:6970061,slategray:7372944,slategrey:7372944,snow:16775930,springgreen:65407,steelblue:4620980,tan:13808780,teal:32896,thistle:14204888,tomato:16737095,turquoise:4251856,violet:15631086,wheat:16113331,white:16777215,whitesmoke:16119285,yellow:16776960,yellowgreen:10145074},Pi={h:0,s:0,l:0},rs={h:0,s:0,l:0};function Cc(n,e,t){return t<0&&(t+=1),t>1&&(t-=1),t<1/6?n+(e-n)*6*t:t<1/2?e:t<2/3?n+(e-n)*6*(2/3-t):n}class bt{constructor(e,t,i){return this.isColor=!0,this.r=1,this.g=1,this.b=1,this.set(e,t,i)}set(e,t,i){if(t===void 0&&i===void 0){const r=e;r&&r.isColor?this.copy(r):typeof r=="number"?this.setHex(r):typeof r=="string"&&this.setStyle(r)}else this.setRGB(e,t,i);return this}setScalar(e){return this.r=e,this.g=e,this.b=e,this}setHex(e,t=jn){return e=Math.floor(e),this.r=(e>>16&255)/255,this.g=(e>>8&255)/255,this.b=(e&255)/255,Tt.colorSpaceToWorking(this,t),this}setRGB(e,t,i,r=Tt.workingColorSpace){return this.r=e,this.g=t,this.b=i,Tt.colorSpaceToWorking(this,r),this}setHSL(e,t,i,r=Tt.workingColorSpace){if(e=MM(e,1),t=yt(t,0,1),i=yt(i,0,1),t===0)this.r=this.g=this.b=i;else{const s=i<=.5?i*(1+t):i+t-i*t,a=2*i-s;this.r=Cc(a,s,e+1/3),this.g=Cc(a,s,e),this.b=Cc(a,s,e-1/3)}return Tt.colorSpaceToWorking(this,r),this}setStyle(e,t=jn){function i(s){s!==void 0&&parseFloat(s)<1&&pt("Color: Alpha component of "+e+" will be ignored.")}let r;if(r=/^(\w+)\(([^\)]*)\)/.exec(e)){let s;const a=r[1],o=r[2];switch(a){case"rgb":case"rgba":if(s=/^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return i(s[4]),this.setRGB(Math.min(255,parseInt(s[1],10))/255,Math.min(255,parseInt(s[2],10))/255,Math.min(255,parseInt(s[3],10))/255,t);if(s=/^\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return i(s[4]),this.setRGB(Math.min(100,parseFloat(s[1]))/100,Math.min(100,parseFloat(s[2]))/100,Math.min(100,parseFloat(s[3]))/100,t);break;case"hsl":case"hsla":if(s=/^\s*([+-]?(?:\d+(?:\.\d+)?|\.\d+))\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return i(s[4]),this.setHSL(parseFloat(s[1])/360,parseFloat(s[2])/100,parseFloat(s[3])/100,t);break;default:pt("Color: Unknown color model "+e)}}else if(r=/^\#([A-Fa-f\d]+)$/.exec(e)){const s=r[1],a=s.length;if(a===3)return this.setRGB(parseInt(s.charAt(0),16)/15,parseInt(s.charAt(1),16)/15,parseInt(s.charAt(2),16)/15,t);if(a===6)return this.setHex(parseInt(s,16),t);pt("Color: Invalid hex color "+e)}else if(e&&e.length>0)return this.setColorName(e,t);return this}setColorName(e,t=jn){const i=Nm[e.toLowerCase()];return i!==void 0?this.setHex(i,t):pt("Color: Unknown color "+e),this}clone(){return new this.constructor(this.r,this.g,this.b)}copy(e){return this.r=e.r,this.g=e.g,this.b=e.b,this}copySRGBToLinear(e){return this.r=_r(e.r),this.g=_r(e.g),this.b=_r(e.b),this}copyLinearToSRGB(e){return this.r=na(e.r),this.g=na(e.g),this.b=na(e.b),this}convertSRGBToLinear(){return this.copySRGBToLinear(this),this}convertLinearToSRGB(){return this.copyLinearToSRGB(this),this}getHex(e=jn){return Tt.workingToColorSpace(En.copy(this),e),Math.round(yt(En.r*255,0,255))*65536+Math.round(yt(En.g*255,0,255))*256+Math.round(yt(En.b*255,0,255))}getHexString(e=jn){return("000000"+this.getHex(e).toString(16)).slice(-6)}getHSL(e,t=Tt.workingColorSpace){Tt.workingToColorSpace(En.copy(this),t);const i=En.r,r=En.g,s=En.b,a=Math.max(i,r,s),o=Math.min(i,r,s);let l,c;const u=(o+a)/2;if(o===a)l=0,c=0;else{const f=a-o;switch(c=u<=.5?f/(a+o):f/(2-a-o),a){case i:l=(r-s)/f+(r<s?6:0);break;case r:l=(s-i)/f+2;break;case s:l=(i-r)/f+4;break}l/=6}return e.h=l,e.s=c,e.l=u,e}getRGB(e,t=Tt.workingColorSpace){return Tt.workingToColorSpace(En.copy(this),t),e.r=En.r,e.g=En.g,e.b=En.b,e}getStyle(e=jn){Tt.workingToColorSpace(En.copy(this),e);const t=En.r,i=En.g,r=En.b;return e!==jn?`color(${e} ${t.toFixed(3)} ${i.toFixed(3)} ${r.toFixed(3)})`:`rgb(${Math.round(t*255)},${Math.round(i*255)},${Math.round(r*255)})`}offsetHSL(e,t,i){return this.getHSL(Pi),this.setHSL(Pi.h+e,Pi.s+t,Pi.l+i)}add(e){return this.r+=e.r,this.g+=e.g,this.b+=e.b,this}addColors(e,t){return this.r=e.r+t.r,this.g=e.g+t.g,this.b=e.b+t.b,this}addScalar(e){return this.r+=e,this.g+=e,this.b+=e,this}sub(e){return this.r=Math.max(0,this.r-e.r),this.g=Math.max(0,this.g-e.g),this.b=Math.max(0,this.b-e.b),this}multiply(e){return this.r*=e.r,this.g*=e.g,this.b*=e.b,this}multiplyScalar(e){return this.r*=e,this.g*=e,this.b*=e,this}lerp(e,t){return this.r+=(e.r-this.r)*t,this.g+=(e.g-this.g)*t,this.b+=(e.b-this.b)*t,this}lerpColors(e,t,i){return this.r=e.r+(t.r-e.r)*i,this.g=e.g+(t.g-e.g)*i,this.b=e.b+(t.b-e.b)*i,this}lerpHSL(e,t){this.getHSL(Pi),e.getHSL(rs),Pi.s===0&&(Pi.h=rs.h),rs.s===0&&(rs.h=Pi.h);const i=Mc(Pi.h,rs.h,t),r=Mc(Pi.s,rs.s,t),s=Mc(Pi.l,rs.l,t);return this.setHSL(i,r,s),this}setFromVector3(e){return this.r=e.x,this.g=e.y,this.b=e.z,this}applyMatrix3(e){const t=this.r,i=this.g,r=this.b,s=e.elements;return this.r=s[0]*t+s[3]*i+s[6]*r,this.g=s[1]*t+s[4]*i+s[7]*r,this.b=s[2]*t+s[5]*i+s[8]*r,this}equals(e){return e.r===this.r&&e.g===this.g&&e.b===this.b}fromArray(e,t=0){return this.r=e[t],this.g=e[t+1],this.b=e[t+2],this}toArray(e=[],t=0){return e[t]=this.r,e[t+1]=this.g,e[t+2]=this.b,e}fromBufferAttribute(e,t){return this.r=e.getX(t),this.g=e.getY(t),this.b=e.getZ(t),this}toJSON(){return this.getHex()}*[Symbol.iterator](){yield this.r,yield this.g,yield this.b}}const En=new bt;bt.NAMES=Nm;class Dm extends cn{constructor(){super(),this.isScene=!0,this.type="Scene",this.background=null,this.environment=null,this.fog=null,this.backgroundBlurriness=0,this.backgroundIntensity=1,this.backgroundRotation=new Er,this.environmentIntensity=1,this.environmentRotation=new Er,this.overrideMaterial=null,typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}copy(e,t){return super.copy(e,t),this.background=e.background!==null?e.background.clone():null,this.environment=e.environment!==null?e.environment.clone():null,this.fog=e.fog!==null?e.fog.clone():null,this.backgroundBlurriness=e.backgroundBlurriness,this.backgroundIntensity=e.backgroundIntensity,this.backgroundRotation.copy(e.backgroundRotation),this.environmentIntensity=e.environmentIntensity,this.environmentRotation.copy(e.environmentRotation),this.overrideMaterial=e.overrideMaterial!==null?e.overrideMaterial.clone():null,this.matrixAutoUpdate=e.matrixAutoUpdate,this}toJSON(e){const t=super.toJSON(e);return this.fog!==null&&(t.object.fog=this.fog.toJSON()),t.object.backgroundBlurriness=this.backgroundBlurriness,t.object.backgroundIntensity=this.backgroundIntensity,t.object.backgroundRotation=this.backgroundRotation.toArray(),t.object.environmentIntensity=this.environmentIntensity,t.object.environmentRotation=this.environmentRotation.toArray(),t}}const Li=new K,ar=new K,Pc=new K,or=new K,Ds=new K,Us=new K,$h=new K,Lc=new K,Ic=new K,Nc=new K,Dc=new Zt,Uc=new Zt,Fc=new Zt;class pr{constructor(e=new K,t=new K,i=new K){this.a=e,this.b=t,this.c=i}static getNormal(e,t,i,r){r.subVectors(i,t),Li.subVectors(e,t),r.cross(Li);const s=r.lengthSq();return s>0?r.multiplyScalar(1/Math.sqrt(s)):r.set(0,0,0)}static getBarycoord(e,t,i,r,s){Li.subVectors(r,t),ar.subVectors(i,t),Pc.subVectors(e,t);const a=Li.dot(Li),o=Li.dot(ar),l=Li.dot(Pc),c=ar.dot(ar),u=ar.dot(Pc),f=a*c-o*o;if(f===0)return s.set(0,0,0),null;const h=1/f,d=(c*l-o*u)*h,g=(a*u-o*l)*h;return s.set(1-d-g,g,d)}static containsPoint(e,t,i,r){return this.getBarycoord(e,t,i,r,or)===null?!1:or.x>=0&&or.y>=0&&or.x+or.y<=1}static getInterpolation(e,t,i,r,s,a,o,l){return this.getBarycoord(e,t,i,r,or)===null?(l.x=0,l.y=0,"z"in l&&(l.z=0),"w"in l&&(l.w=0),null):(l.setScalar(0),l.addScaledVector(s,or.x),l.addScaledVector(a,or.y),l.addScaledVector(o,or.z),l)}static getInterpolatedAttribute(e,t,i,r,s,a){return Dc.setScalar(0),Uc.setScalar(0),Fc.setScalar(0),Dc.fromBufferAttribute(e,t),Uc.fromBufferAttribute(e,i),Fc.fromBufferAttribute(e,r),a.setScalar(0),a.addScaledVector(Dc,s.x),a.addScaledVector(Uc,s.y),a.addScaledVector(Fc,s.z),a}static isFrontFacing(e,t,i,r){return Li.subVectors(i,t),ar.subVectors(e,t),Li.cross(ar).dot(r)<0}set(e,t,i){return this.a.copy(e),this.b.copy(t),this.c.copy(i),this}setFromPointsAndIndices(e,t,i,r){return this.a.copy(e[t]),this.b.copy(e[i]),this.c.copy(e[r]),this}setFromAttributeAndIndices(e,t,i,r){return this.a.fromBufferAttribute(e,t),this.b.fromBufferAttribute(e,i),this.c.fromBufferAttribute(e,r),this}clone(){return new this.constructor().copy(this)}copy(e){return this.a.copy(e.a),this.b.copy(e.b),this.c.copy(e.c),this}getArea(){return Li.subVectors(this.c,this.b),ar.subVectors(this.a,this.b),Li.cross(ar).length()*.5}getMidpoint(e){return e.addVectors(this.a,this.b).add(this.c).multiplyScalar(1/3)}getNormal(e){return pr.getNormal(this.a,this.b,this.c,e)}getPlane(e){return e.setFromCoplanarPoints(this.a,this.b,this.c)}getBarycoord(e,t){return pr.getBarycoord(e,this.a,this.b,this.c,t)}getInterpolation(e,t,i,r,s){return pr.getInterpolation(e,this.a,this.b,this.c,t,i,r,s)}containsPoint(e){return pr.containsPoint(e,this.a,this.b,this.c)}isFrontFacing(e){return pr.isFrontFacing(this.a,this.b,this.c,e)}intersectsBox(e){return e.intersectsTriangle(this)}closestPointToPoint(e,t){const i=this.a,r=this.b,s=this.c;let a,o;Ds.subVectors(r,i),Us.subVectors(s,i),Lc.subVectors(e,i);const l=Ds.dot(Lc),c=Us.dot(Lc);if(l<=0&&c<=0)return t.copy(i);Ic.subVectors(e,r);const u=Ds.dot(Ic),f=Us.dot(Ic);if(u>=0&&f<=u)return t.copy(r);const h=l*f-u*c;if(h<=0&&l>=0&&u<=0&&l-u>0)return a=l/(l-u),t.copy(i).addScaledVector(Ds,a);Nc.subVectors(e,s);const d=Ds.dot(Nc),g=Us.dot(Nc);if(g>=0&&d<=g)return t.copy(s);const x=d*c-l*g;if(x<=0&&c>=0&&g<=0)return o=c/(c-g),t.copy(i).addScaledVector(Us,o);const m=u*g-d*f;if(m<=0&&f-u>=0&&d-g>=0)return $h.subVectors(s,r),o=(f-u)/(f-u+(d-g)),t.copy(r).addScaledVector($h,o);const v=1/(m+x+h);return a=x*v,o=h*v,t.copy(i).addScaledVector(Ds,a).addScaledVector(Us,o)}equals(e){return e.a.equals(this.a)&&e.b.equals(this.b)&&e.c.equals(this.c)}}class $r{constructor(e=new K(1/0,1/0,1/0),t=new K(-1/0,-1/0,-1/0)){this.isBox3=!0,this.min=e,this.max=t}set(e,t){return this.min.copy(e),this.max.copy(t),this}setFromArray(e){this.makeEmpty();for(let t=0,i=e.length;t<i;t+=3)this.expandByPoint(Ii.fromArray(e,t));return this}setFromBufferAttribute(e){this.makeEmpty();for(let t=0,i=e.count;t<i;t++)this.expandByPoint(Ii.fromBufferAttribute(e,t));return this}setFromPoints(e){this.makeEmpty();for(let t=0,i=e.length;t<i;t++)this.expandByPoint(e[t]);return this}setFromCenterAndSize(e,t){const i=Ii.copy(t).multiplyScalar(.5);return this.min.copy(e).sub(i),this.max.copy(e).add(i),this}setFromObject(e,t=!1){return this.makeEmpty(),this.expandByObject(e,t)}clone(){return new this.constructor().copy(this)}copy(e){return this.min.copy(e.min),this.max.copy(e.max),this}makeEmpty(){return this.min.x=this.min.y=this.min.z=1/0,this.max.x=this.max.y=this.max.z=-1/0,this}isEmpty(){return this.max.x<this.min.x||this.max.y<this.min.y||this.max.z<this.min.z}getCenter(e){return this.isEmpty()?e.set(0,0,0):e.addVectors(this.min,this.max).multiplyScalar(.5)}getSize(e){return this.isEmpty()?e.set(0,0,0):e.subVectors(this.max,this.min)}expandByPoint(e){return this.min.min(e),this.max.max(e),this}expandByVector(e){return this.min.sub(e),this.max.add(e),this}expandByScalar(e){return this.min.addScalar(-e),this.max.addScalar(e),this}expandByObject(e,t=!1){e.updateWorldMatrix(!1,!1);const i=e.geometry;if(i!==void 0){const s=i.getAttribute("position");if(t===!0&&s!==void 0&&e.isInstancedMesh!==!0&&e.isBatchedMesh!==!0)for(let a=0,o=s.count;a<o;a++)e.isMesh===!0?e.getVertexPosition(a,Ii):Ii.fromBufferAttribute(s,a),Ii.applyMatrix4(e.matrixWorld),this.expandByPoint(Ii);else e.boundingBox!==void 0?(e.boundingBox===null&&e.computeBoundingBox(),zo.copy(e.boundingBox)):(i.boundingBox===null&&i.computeBoundingBox(),zo.copy(i.boundingBox)),zo.applyMatrix4(e.matrixWorld),this.union(zo)}const r=e.children;for(let s=0,a=r.length;s<a;s++)this.expandByObject(r[s],t);return this}containsPoint(e){return e.x>=this.min.x&&e.x<=this.max.x&&e.y>=this.min.y&&e.y<=this.max.y&&e.z>=this.min.z&&e.z<=this.max.z}containsBox(e){return this.min.x<=e.min.x&&e.max.x<=this.max.x&&this.min.y<=e.min.y&&e.max.y<=this.max.y&&this.min.z<=e.min.z&&e.max.z<=this.max.z}getParameter(e,t){return t.set((e.x-this.min.x)/(this.max.x-this.min.x),(e.y-this.min.y)/(this.max.y-this.min.y),(e.z-this.min.z)/(this.max.z-this.min.z))}intersectsBox(e){return e.max.x>=this.min.x&&e.min.x<=this.max.x&&e.max.y>=this.min.y&&e.min.y<=this.max.y&&e.max.z>=this.min.z&&e.min.z<=this.max.z}intersectsSphere(e){return e.isEmpty()?!1:(this.clampPoint(e.center,Ii),Ii.distanceToSquared(e.center)<=e.radius*e.radius)}intersectsPlane(e){let t,i;return e.normal.x>0?(t=e.normal.x*this.min.x,i=e.normal.x*this.max.x):(t=e.normal.x*this.max.x,i=e.normal.x*this.min.x),e.normal.y>0?(t+=e.normal.y*this.min.y,i+=e.normal.y*this.max.y):(t+=e.normal.y*this.max.y,i+=e.normal.y*this.min.y),e.normal.z>0?(t+=e.normal.z*this.min.z,i+=e.normal.z*this.max.z):(t+=e.normal.z*this.max.z,i+=e.normal.z*this.min.z),t<=-e.constant&&i>=-e.constant}intersectsTriangle(e){if(this.isEmpty()||(this.getCenter(Da),Bo.subVectors(this.max,Da),Fs.subVectors(e.a,Da),Os.subVectors(e.b,Da),zs.subVectors(e.c,Da),!Oc(DM,Fs,Os,zs,Bo)))return!1;Lr.subVectors(Os,Fs),Ir.subVectors(zs,Os),ss.subVectors(Fs,zs);let t=[0,-Lr.z,Lr.y,0,-Ir.z,Ir.y,0,-ss.z,ss.y,Lr.z,0,-Lr.x,Ir.z,0,-Ir.x,ss.z,0,-ss.x,-Lr.y,Lr.x,0,-Ir.y,Ir.x,0,-ss.y,ss.x,0];return Oc(t,Fs,Os,zs,Bo)?(ko.crossVectors(Lr,Ir),t=[ko.x,ko.y,ko.z],Oc(t,Fs,Os,zs,Bo)):!1}clampPoint(e,t){return t.copy(e).clamp(this.min,this.max)}distanceToPoint(e){return this.clampPoint(e,Ii).distanceTo(e)}getBoundingSphere(e){return this.isEmpty()?e.makeEmpty():(this.getCenter(e.center),e.radius=this.getSize(Ii).length()*.5),e}intersect(e){return this.min.max(e.min),this.max.min(e.max),this.isEmpty()&&this.makeEmpty(),this}union(e){return this.min.min(e.min),this.max.max(e.max),this}applyMatrix4(e){return this.isEmpty()?this:(lr[0].set(this.min.x,this.min.y,this.min.z).applyMatrix4(e),lr[1].set(this.min.x,this.min.y,this.max.z).applyMatrix4(e),lr[2].set(this.min.x,this.max.y,this.min.z).applyMatrix4(e),lr[3].set(this.min.x,this.max.y,this.max.z).applyMatrix4(e),lr[4].set(this.max.x,this.min.y,this.min.z).applyMatrix4(e),lr[5].set(this.max.x,this.min.y,this.max.z).applyMatrix4(e),lr[6].set(this.max.x,this.max.y,this.min.z).applyMatrix4(e),lr[7].set(this.max.x,this.max.y,this.max.z).applyMatrix4(e),this.setFromPoints(lr),this)}translate(e){return this.min.add(e),this.max.add(e),this}equals(e){return e.min.equals(this.min)&&e.max.equals(this.max)}toJSON(){return{min:this.min.toArray(),max:this.max.toArray()}}fromJSON(e){return this.min.fromArray(e.min),this.max.fromArray(e.max),this}}const lr=[new K,new K,new K,new K,new K,new K,new K,new K],Ii=new K,zo=new $r,Fs=new K,Os=new K,zs=new K,Lr=new K,Ir=new K,ss=new K,Da=new K,Bo=new K,ko=new K,as=new K,DM=[1,0,0,0,1,0,0,0,1];function Oc(n,e,t,i,r){for(let s=0,a=n.length-3;s<=a;s+=3){as.fromArray(n,s);const o=r.x*Math.abs(as.x)+r.y*Math.abs(as.y)+r.z*Math.abs(as.z),l=e.dot(as),c=t.dot(as),u=i.dot(as);if(Math.max(-Math.max(l,c,u),Math.min(l,c,u))>o)return!1}return!0}const an=new K,Go=new ke;let UM=0;class Ji extends As{constructor(e,t,i=!1){if(super(),Array.isArray(e))throw new TypeError("THREE.BufferAttribute: array should be a Typed Array.");this.isBufferAttribute=!0,Object.defineProperty(this,"id",{value:UM++}),this.name="",this.array=e,this.itemSize=t,this.count=e!==void 0?e.length/t:0,this.normalized=i,this.usage=Am,this.updateRanges=[],this.gpuType=gi,this.version=0,this._normalizationScale=e!==void 0?nc(e):void 0}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.name=e.name,this.array=new e.array.constructor(e.array),this.itemSize=e.itemSize,this.count=e.count,this.normalized=e.normalized,this.usage=e.usage,this.gpuType=e.gpuType,this._normalizationScale=e._normalizationScale,this}copyAt(e,t,i){e*=this.itemSize,i*=t.itemSize;for(let r=0,s=this.itemSize;r<s;r++)this.array[e+r]=t.array[i+r];return this}copyArray(e){return this.array.set(e),this}applyMatrix3(e){if(this.itemSize===2)for(let t=0,i=this.count;t<i;t++)Go.fromBufferAttribute(this,t),Go.applyMatrix3(e),this.setXY(t,Go.x,Go.y);else if(this.itemSize===3)for(let t=0,i=this.count;t<i;t++)an.fromBufferAttribute(this,t),an.applyMatrix3(e),this.setXYZ(t,an.x,an.y,an.z);return this}applyMatrix4(e){for(let t=0,i=this.count;t<i;t++)an.fromBufferAttribute(this,t),an.applyMatrix4(e),this.setXYZ(t,an.x,an.y,an.z);return this}applyNormalMatrix(e){for(let t=0,i=this.count;t<i;t++)an.fromBufferAttribute(this,t),an.applyNormalMatrix(e),this.setXYZ(t,an.x,an.y,an.z);return this}transformDirection(e){for(let t=0,i=this.count;t<i;t++)an.fromBufferAttribute(this,t),an.transformDirection(e),this.setXYZ(t,an.x,an.y,an.z);return this}set(e,t=0){return this.array.set(e,t),this}getComponent(e,t){let i=this.array[e*this.itemSize+t];return this.normalized&&(i=this._denormalize(i)),i}setComponent(e,t,i){return this.normalized&&(i=this._normalize(i)),this.array[e*this.itemSize+t]=i,this}getX(e){let t=this.array[e*this.itemSize];return this.normalized&&(t=this._denormalize(t)),t}setX(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize]=t,this}getY(e){let t=this.array[e*this.itemSize+1];return this.normalized&&(t=this._denormalize(t)),t}setY(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize+1]=t,this}getZ(e){let t=this.array[e*this.itemSize+2];return this.normalized&&(t=this._denormalize(t)),t}setZ(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize+2]=t,this}getW(e){let t=this.array[e*this.itemSize+3];return this.normalized&&(t=this._denormalize(t)),t}setW(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize+3]=t,this}setXY(e,t,i){return e*=this.itemSize,this.normalized&&(t=this._normalize(t),i=this._normalize(i)),this.array[e+0]=t,this.array[e+1]=i,this}setXYZ(e,t,i,r){return e*=this.itemSize,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r)),this.array[e+0]=t,this.array[e+1]=i,this.array[e+2]=r,this}setXYZW(e,t,i,r,s){return e*=this.itemSize,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r),s=this._normalize(s)),this.array[e+0]=t,this.array[e+1]=i,this.array[e+2]=r,this.array[e+3]=s,this}onUpload(e){return this.onUploadCallback=e,this}clone(){return new this.constructor(this.array,this.itemSize).copy(this)}toJSON(){const e={itemSize:this.itemSize,type:this.array.constructor.name,array:Array.from(this.array),normalized:this.normalized};return e.name=this.name,e.usage=this.usage,e.gpuType=this.gpuType,e}dispose(){this.dispatchEvent({type:"dispose"})}_denormalize(e){const t=this._normalizationScale;return t!==void 0?Math.max(e/t,-1):Cm(e,this.array)}_normalize(e){const t=this._normalizationScale;return t!==void 0?Math.round(e*t):Pm(e,this.array)}}class Um extends Ji{constructor(e,t,i){super(new Uint16Array(e),t,i)}}class Fm extends Ji{constructor(e,t,i){super(new Uint32Array(e),t,i)}}class Ht extends Ji{constructor(e,t,i){super(new Float32Array(e),t,i)}}const FM=new $r,Ua=new K,zc=new K;class Ta{constructor(e=new K,t=-1){this.isSphere=!0,this.center=e,this.radius=t}set(e,t){return this.center.copy(e),this.radius=t,this}setFromPoints(e,t){const i=this.center;t!==void 0?i.copy(t):FM.setFromPoints(e).getCenter(i);let r=0;for(let s=0,a=e.length;s<a;s++)r=Math.max(r,i.distanceToSquared(e[s]));return this.radius=Math.sqrt(r),this}copy(e){return this.center.copy(e.center),this.radius=e.radius,this}isEmpty(){return this.radius<0}makeEmpty(){return this.center.set(0,0,0),this.radius=-1,this}containsPoint(e){return this.radius>=0&&e.distanceToSquared(this.center)<=this.radius*this.radius}distanceToPoint(e){return e.distanceTo(this.center)-this.radius}intersectsSphere(e){if(this.isEmpty()||e.isEmpty())return!1;const t=this.radius+e.radius;return e.center.distanceToSquared(this.center)<=t*t}intersectsBox(e){return e.intersectsSphere(this)}intersectsPlane(e){return Math.abs(e.distanceToPoint(this.center))<=this.radius}clampPoint(e,t){const i=this.center.distanceToSquared(e);return t.copy(e),i>this.radius*this.radius&&(t.sub(this.center).normalize(),t.multiplyScalar(this.radius).add(this.center)),t}getBoundingBox(e){return this.isEmpty()?(e.makeEmpty(),e):(e.set(this.center,this.center),e.expandByScalar(this.radius),e)}applyMatrix4(e){return this.center.applyMatrix4(e),this.radius=this.radius*e.getMaxScaleOnAxis(),this}translate(e){return this.center.add(e),this}expandByPoint(e){if(this.isEmpty())return this.center.copy(e),this.radius=0,this;Ua.subVectors(e,this.center);const t=Ua.lengthSq();if(t>this.radius*this.radius){const i=Math.sqrt(t),r=(i-this.radius)*.5;this.center.addScaledVector(Ua,r/i),this.radius+=r}return this}union(e){return e.isEmpty()?this:this.isEmpty()?(this.copy(e),this):(this.center.equals(e.center)===!0?this.radius=Math.max(this.radius,e.radius):(zc.subVectors(e.center,this.center).setLength(e.radius),this.expandByPoint(Ua.copy(e.center).add(zc)),this.expandByPoint(Ua.copy(e.center).sub(zc))),this)}equals(e){return e.center.equals(this.center)&&e.radius===this.radius}clone(){return new this.constructor().copy(this)}toJSON(){return{radius:this.radius,center:this.center.toArray()}}fromJSON(e){return this.radius=e.radius,this.center.fromArray(e.center),this}}let OM=0;const hi=new Ft,Bc=new cn,Bs=new K,Qn=new $r,Fa=new $r,Bi=new K,Ho=new K,Vo=new K;class Ln extends As{constructor(){super(),this.isBufferGeometry=!0,Object.defineProperty(this,"id",{value:OM++}),this.uuid=Kr(),this.name="",this.type="BufferGeometry",this.index=null,this.indirect=null,this.indirectOffset=0,this.attributes={},this.morphAttributes={},this.morphTargetsRelative=!1,this.groups=[],this.boundingBox=null,this.boundingSphere=null,this.drawRange={start:0,count:1/0},this.userData={},this._transformed=!1}getIndex(){return this.index}setIndex(e){return Array.isArray(e)?this.index=new(vM(e)?Fm:Um)(e,1):this.index=e,this}setIndirect(e,t=0){return this.indirect=e,this.indirectOffset=t,this}getIndirect(){return this.indirect}getAttribute(e){return this.attributes[e]}setAttribute(e,t){return this.attributes[e]=t,this}deleteAttribute(e){return delete this.attributes[e],this}hasAttribute(e){return this.attributes[e]!==void 0}addGroup(e,t,i=0){this.groups.push({start:e,count:t,materialIndex:i})}clearGroups(){this.groups=[]}setDrawRange(e,t){this.drawRange.start=e,this.drawRange.count=t}applyMatrix4(e){const t=this.attributes.position;t!==void 0&&(t.applyMatrix4(e),t.needsUpdate=!0);const i=this.attributes.normal;if(i!==void 0){const s=new vt().getNormalMatrix(e);i.applyNormalMatrix(s),i.needsUpdate=!0}const r=this.attributes.tangent;return r!==void 0&&(r.transformDirection(e),r.needsUpdate=!0),this.boundingBox!==null&&this.computeBoundingBox(),this.boundingSphere!==null&&this.computeBoundingSphere(),this._transformed=!0,this}applyQuaternion(e){return hi.makeRotationFromQuaternion(e),this.applyMatrix4(hi),this}rotateX(e){return hi.makeRotationX(e),this.applyMatrix4(hi),this}rotateY(e){return hi.makeRotationY(e),this.applyMatrix4(hi),this}rotateZ(e){return hi.makeRotationZ(e),this.applyMatrix4(hi),this}translate(e,t,i){return hi.makeTranslation(e,t,i),this.applyMatrix4(hi),this}scale(e,t,i){return hi.makeScale(e,t,i),this.applyMatrix4(hi),this}lookAt(e){return Bc.lookAt(e),Bc.updateMatrix(),this.applyMatrix4(Bc.matrix),this}center(){return this.computeBoundingBox(),this.boundingBox.getCenter(Bs).negate(),this.translate(Bs.x,Bs.y,Bs.z),this}setFromPoints(e){const t=this.getAttribute("position");if(t===void 0){const i=[];for(let r=0,s=e.length;r<s;r++){const a=e[r];i.push(a.x,a.y,a.z||0)}this.setAttribute("position",new Ht(i,3))}else{const i=Math.min(e.length,t.count);for(let r=0;r<i;r++){const s=e[r];t.setXYZ(r,s.x,s.y,s.z||0)}e.length>t.count&&pt("BufferGeometry: Buffer size too small for points data. Use .dispose() and create a new geometry."),t.needsUpdate=!0}return this}computeBoundingBox(){this.boundingBox===null&&(this.boundingBox=new $r);const e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute){Ct("BufferGeometry.computeBoundingBox(): GLBufferAttribute requires a manual bounding box.",this),this.boundingBox.set(new K(-1/0,-1/0,-1/0),new K(1/0,1/0,1/0));return}if(e!==void 0){if(this.boundingBox.setFromBufferAttribute(e),t)for(let i=0,r=t.length;i<r;i++){const s=t[i];Qn.setFromBufferAttribute(s),this.morphTargetsRelative?(Ho.addVectors(this.boundingBox.min,Qn.min),Vo.addVectors(this.boundingBox.max,Qn.max),this.boundingBox.expandByPoint(Ho),this.boundingBox.expandByPoint(Vo)):(this.boundingBox.expandByPoint(Qn.min),this.boundingBox.expandByPoint(Qn.max))}}else this.boundingBox.makeEmpty();(isNaN(this.boundingBox.min.x)||isNaN(this.boundingBox.min.y)||isNaN(this.boundingBox.min.z))&&Ct('BufferGeometry.computeBoundingBox(): Computed min/max have NaN values. The "position" attribute is likely to have NaN values.',this)}computeBoundingSphere(){this.boundingSphere===null&&(this.boundingSphere=new Ta);const e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute){Ct("BufferGeometry.computeBoundingSphere(): GLBufferAttribute requires a manual bounding sphere.",this),this.boundingSphere.set(new K,1/0);return}if(e){const i=this.boundingSphere.center;if(Qn.setFromBufferAttribute(e),t)for(let s=0,a=t.length;s<a;s++){const o=t[s];Fa.setFromBufferAttribute(o),this.morphTargetsRelative?(Ho.addVectors(Qn.min,Fa.min),Vo.addVectors(Qn.max,Fa.max),Qn.expandByPoint(Ho),Qn.expandByPoint(Vo)):(Qn.expandByPoint(Fa.min),Qn.expandByPoint(Fa.max))}Qn.getCenter(i);let r=0;for(let s=0,a=e.count;s<a;s++)Bi.fromBufferAttribute(e,s),r=Math.max(r,i.distanceToSquared(Bi));if(t)for(let s=0,a=t.length;s<a;s++){const o=t[s],l=this.morphTargetsRelative;for(let c=0,u=o.count;c<u;c++)Bi.fromBufferAttribute(o,c),l&&(Bs.fromBufferAttribute(e,c),Bi.add(Bs)),r=Math.max(r,i.distanceToSquared(Bi))}this.boundingSphere.radius=Math.sqrt(r),isNaN(this.boundingSphere.radius)&&Ct('BufferGeometry.computeBoundingSphere(): Computed radius is NaN. The "position" attribute is likely to have NaN values.',this)}}computeTangents(){const e=this.index,t=this.attributes;if(e===null||t.position===void 0||t.normal===void 0||t.uv===void 0){Ct("BufferGeometry: .computeTangents() failed. Missing required attributes (index, position, normal or uv)");return}const i=t.position,r=t.normal,s=t.uv;let a=this.getAttribute("tangent");(a===void 0||a.count!==i.count)&&(a=new Ji(new Float32Array(4*i.count),4),this.setAttribute("tangent",a));const o=[],l=[],c=new Uint8Array(i.count);for(let F=0;F<i.count;F++)o[F]=new K,l[F]=new K;const u=new K,f=new K,h=new K,d=new ke,g=new ke,x=new ke,m=new K,v=new K;function M(F,C,I){c[F]=c[C]=c[I]=1,u.fromBufferAttribute(i,F),f.fromBufferAttribute(i,C),h.fromBufferAttribute(i,I),d.fromBufferAttribute(s,F),g.fromBufferAttribute(s,C),x.fromBufferAttribute(s,I),f.sub(u),h.sub(u),g.sub(d),x.sub(d);const U=1/(g.x*x.y-x.x*g.y);isFinite(U)&&(m.copy(f).multiplyScalar(x.y).addScaledVector(h,-g.y).multiplyScalar(U),v.copy(h).multiplyScalar(g.x).addScaledVector(f,-x.x).multiplyScalar(U),o[F].add(m),o[C].add(m),o[I].add(m),l[F].add(v),l[C].add(v),l[I].add(v))}let w=this.groups;w.length===0&&(w=[{start:0,count:e.count}]);for(let F=0,C=w.length;F<C;++F){const I=w[F],U=I.start,D=I.count;for(let O=U,k=Math.min(e.count,U+D);O<k;O+=3)M(e.getX(O+0),e.getX(O+1),e.getX(O+2))}const S=new K,R=new K,T=new K,_=new K;function b(F){T.fromBufferAttribute(r,F),_.copy(T);const C=o[F];S.copy(C),S.sub(T.multiplyScalar(T.dot(C))).normalize(),S.lengthSq()===0&&(Math.abs(_.x)<.9?S.set(1,0,0):S.set(0,1,0),S.crossVectors(_,S).normalize()),R.crossVectors(_,C);const U=R.dot(l[F])<0?-1:1;a.setXYZW(F,S.x,S.y,S.z,U)}for(let F=0,C=i.count;F<C;++F)c[F]&&b(F);this._transformed=!0}computeVertexNormals(){const e=this.index,t=this.getAttribute("position");if(t!==void 0){let i=this.getAttribute("normal");if(i===void 0||i.count!==t.count)i=new Ji(new Float32Array(t.count*3),3),this.setAttribute("normal",i);else for(let h=0,d=i.count;h<d;h++)i.setXYZ(h,0,0,0);const r=new K,s=new K,a=new K,o=new K,l=new K,c=new K,u=new K,f=new K;if(e)for(let h=0,d=e.count;h<d;h+=3){const g=e.getX(h+0),x=e.getX(h+1),m=e.getX(h+2);r.fromBufferAttribute(t,g),s.fromBufferAttribute(t,x),a.fromBufferAttribute(t,m),u.subVectors(a,s),f.subVectors(r,s),u.cross(f),o.fromBufferAttribute(i,g),l.fromBufferAttribute(i,x),c.fromBufferAttribute(i,m),o.add(u),l.add(u),c.add(u),i.setXYZ(g,o.x,o.y,o.z),i.setXYZ(x,l.x,l.y,l.z),i.setXYZ(m,c.x,c.y,c.z)}else for(let h=0,d=t.count;h<d;h+=3)r.fromBufferAttribute(t,h+0),s.fromBufferAttribute(t,h+1),a.fromBufferAttribute(t,h+2),u.subVectors(a,s),f.subVectors(r,s),u.cross(f),i.setXYZ(h+0,u.x,u.y,u.z),i.setXYZ(h+1,u.x,u.y,u.z),i.setXYZ(h+2,u.x,u.y,u.z);this.normalizeNormals(),i.needsUpdate=!0}}normalizeNormals(){const e=this.attributes.normal;for(let t=0,i=e.count;t<i;t++)Bi.fromBufferAttribute(e,t),Bi.normalize(),e.setXYZ(t,Bi.x,Bi.y,Bi.z)}toNonIndexed(){function e(o,l){const c=o.array,u=o.itemSize,f=o.normalized,h=new c.constructor(l.length*u);let d=0,g=0;for(let x=0,m=l.length;x<m;x++){o.isInterleavedBufferAttribute?d=l[x]*o.data.stride+o.offset:d=l[x]*u;for(let v=0;v<u;v++)h[g++]=c[d++]}return new Ji(h,u,f)}if(this.index===null)return pt("BufferGeometry.toNonIndexed(): BufferGeometry is already non-indexed."),this;const t=new Ln,i=this.index.array,r=this.attributes;for(const o in r){const l=r[o],c=e(l,i);t.setAttribute(o,c)}const s=this.morphAttributes;for(const o in s){const l=[],c=s[o];for(let u=0,f=c.length;u<f;u++){const h=c[u],d=e(h,i);l.push(d)}t.morphAttributes[o]=l}t.morphTargetsRelative=this.morphTargetsRelative;const a=this.groups;for(let o=0,l=a.length;o<l;o++){const c=a[o];t.addGroup(c.start,c.count,c.materialIndex)}return t}toJSON(){const e={metadata:{version:4.7,type:"BufferGeometry",generator:"BufferGeometry.toJSON"}};if(e.uuid=this.uuid,e.type=this.parameters!==void 0&&this._transformed===!0?"BufferGeometry":this.type,e.name=this.name,Object.keys(this.userData).length>0&&(e.userData=this.userData),this.parameters!==void 0&&this._transformed!==!0){const l=this.parameters;for(const c in l)l[c]!==void 0&&(e[c]=l[c]);return e}e.data={attributes:{}};const t=this.index;t!==null&&(e.data.index={type:t.array.constructor.name,array:Array.prototype.slice.call(t.array)});const i=this.attributes;for(const l in i){const c=i[l];e.data.attributes[l]=c.toJSON(e.data)}const r={};let s=!1;for(const l in this.morphAttributes){const c=this.morphAttributes[l],u=[];for(let f=0,h=c.length;f<h;f++){const d=c[f];u.push(d.toJSON(e.data))}u.length>0&&(r[l]=u,s=!0)}s&&(e.data.morphAttributes=r,e.data.morphTargetsRelative=this.morphTargetsRelative);const a=this.groups;a.length>0&&(e.data.groups=JSON.parse(JSON.stringify(a)));const o=this.boundingSphere;return o!==null&&(e.data.boundingSphere=o.toJSON()),e}clone(){return new this.constructor().copy(this)}copy(e){this.index=null,this.attributes={},this.morphAttributes={},this.groups=[],this.boundingBox=null,this.boundingSphere=null;const t={};this.name=e.name;const i=e.index;i!==null&&this.setIndex(i.clone());const r=e.attributes;for(const c in r){const u=r[c];this.setAttribute(c,u.clone(t))}const s=e.morphAttributes;for(const c in s){const u=[],f=s[c];for(let h=0,d=f.length;h<d;h++)u.push(f[h].clone(t));this.morphAttributes[c]=u}this.morphTargetsRelative=e.morphTargetsRelative;const a=e.groups;for(let c=0,u=a.length;c<u;c++){const f=a[c];this.addGroup(f.start,f.count,f.materialIndex)}const o=e.boundingBox;o!==null&&(this.boundingBox=o.clone());const l=e.boundingSphere;return l!==null&&(this.boundingSphere=l.clone()),this.drawRange.start=e.drawRange.start,this.drawRange.count=e.drawRange.count,this.userData=e.userData,this._transformed=e._transformed,this}dispose(){this.dispatchEvent({type:"dispose"})}}class zM{constructor(e,t){this.isInterleavedBuffer=!0,this.array=e,this.stride=t,this.count=e!==void 0?e.length/t:0,this.usage=Am,this.updateRanges=[],this.version=0,this.uuid=Kr()}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.array=new e.array.constructor(e.array),this.count=e.count,this.stride=e.stride,this.usage=e.usage,this}copyAt(e,t,i){e*=this.stride,i*=t.stride;for(let r=0,s=this.stride;r<s;r++)this.array[e+r]=t.array[i+r];return this}set(e,t=0){return this.array.set(e,t),this}clone(e){e.arrayBuffers===void 0&&(e.arrayBuffers={});const t=Qh(this.array);e.arrayBuffers[t]===void 0&&(e.arrayBuffers[t]=this.array.slice(0).buffer);const i=new this.array.constructor(e.arrayBuffers[t]),r=new this.constructor(i,this.stride);return r.setUsage(this.usage),r}onUpload(e){return this.onUploadCallback=e,this}toJSON(e){e.arrayBuffers===void 0&&(e.arrayBuffers={});const t=Qh(this.array);e.arrayBuffers[t]===void 0&&(e.arrayBuffers[t]=Array.from(new Uint32Array(this.array.slice(0).buffer)));const i={uuid:this.uuid,buffer:t,type:this.array.constructor.name,stride:this.stride};return i.usage=this.usage,i}}function Qh(n){return n.buffer._uuid===void 0&&(n.buffer._uuid=Kr()),n.byteOffset===0&&n.byteLength===n.buffer.byteLength?n.buffer._uuid:n.buffer._uuid+":"+n.byteOffset+":"+n.byteLength}const Nn=new K;class ql{constructor(e,t,i,r=!1){this.isInterleavedBufferAttribute=!0,this.name="",this.data=e,this.itemSize=t,this.offset=i,this.normalized=r,this._normalizationScale=e!==void 0?nc(e.array):void 0}get count(){return this.data.count}get array(){return this.data.array}set needsUpdate(e){this.data.needsUpdate=e}applyMatrix4(e){for(let t=0,i=this.data.count;t<i;t++)Nn.fromBufferAttribute(this,t),Nn.applyMatrix4(e),this.setXYZ(t,Nn.x,Nn.y,Nn.z);return this}applyNormalMatrix(e){for(let t=0,i=this.count;t<i;t++)Nn.fromBufferAttribute(this,t),Nn.applyNormalMatrix(e),this.setXYZ(t,Nn.x,Nn.y,Nn.z);return this}transformDirection(e){for(let t=0,i=this.count;t<i;t++)Nn.fromBufferAttribute(this,t),Nn.transformDirection(e),this.setXYZ(t,Nn.x,Nn.y,Nn.z);return this}getComponent(e,t){let i=this.array[e*this.data.stride+this.offset+t];return this.normalized&&(i=this._denormalize(i)),i}setComponent(e,t,i){return this.normalized&&(i=this._normalize(i)),this.data.array[e*this.data.stride+this.offset+t]=i,this}setX(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset]=t,this}setY(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset+1]=t,this}setZ(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset+2]=t,this}setW(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset+3]=t,this}getX(e){let t=this.data.array[e*this.data.stride+this.offset];return this.normalized&&(t=this._denormalize(t)),t}getY(e){let t=this.data.array[e*this.data.stride+this.offset+1];return this.normalized&&(t=this._denormalize(t)),t}getZ(e){let t=this.data.array[e*this.data.stride+this.offset+2];return this.normalized&&(t=this._denormalize(t)),t}getW(e){let t=this.data.array[e*this.data.stride+this.offset+3];return this.normalized&&(t=this._denormalize(t)),t}setXY(e,t,i){return e=e*this.data.stride+this.offset,this.normalized&&(t=this._normalize(t),i=this._normalize(i)),this.data.array[e+0]=t,this.data.array[e+1]=i,this}setXYZ(e,t,i,r){return e=e*this.data.stride+this.offset,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r)),this.data.array[e+0]=t,this.data.array[e+1]=i,this.data.array[e+2]=r,this}setXYZW(e,t,i,r,s){return e=e*this.data.stride+this.offset,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r),s=this._normalize(s)),this.data.array[e+0]=t,this.data.array[e+1]=i,this.data.array[e+2]=r,this.data.array[e+3]=s,this}clone(e){if(e===void 0){Wl("InterleavedBufferAttribute.clone(): Cloning an interleaved buffer attribute will de-interleave buffer data.");const t=[];for(let i=0;i<this.count;i++){const r=i*this.data.stride+this.offset;for(let s=0;s<this.itemSize;s++)t.push(this.data.array[r+s])}return new Ji(new this.array.constructor(t),this.itemSize,this.normalized)}else return e.interleavedBuffers===void 0&&(e.interleavedBuffers={}),e.interleavedBuffers[this.data.uuid]===void 0&&(e.interleavedBuffers[this.data.uuid]=this.data.clone(e)),new ql(e.interleavedBuffers[this.data.uuid],this.itemSize,this.offset,this.normalized)}toJSON(e){if(e===void 0){Wl("InterleavedBufferAttribute.toJSON(): Serializing an interleaved buffer attribute will de-interleave buffer data.");const t=[];for(let i=0;i<this.count;i++){const r=i*this.data.stride+this.offset;for(let s=0;s<this.itemSize;s++)t.push(this.data.array[r+s])}return{itemSize:this.itemSize,type:this.array.constructor.name,array:t,normalized:this.normalized}}else return e.interleavedBuffers===void 0&&(e.interleavedBuffers={}),e.interleavedBuffers[this.data.uuid]===void 0&&(e.interleavedBuffers[this.data.uuid]=this.data.toJSON(e)),{isInterleavedBufferAttribute:!0,itemSize:this.itemSize,data:this.data.uuid,offset:this.offset,normalized:this.normalized}}_denormalize(e){const t=this._normalizationScale;return t!==void 0?Math.max(e/t,-1):Cm(e,this.data.array)}_normalize(e){const t=this._normalizationScale;return t!==void 0?Math.round(e*t):Pm(e,this.data.array)}}const kc=new K,BM=new K,kM=new vt;class Ur{constructor(e=new K(1,0,0),t=0){this.isPlane=!0,this.normal=e,this.constant=t}set(e,t){return this.normal.copy(e),this.constant=t,this}setComponents(e,t,i,r){return this.normal.set(e,t,i),this.constant=r,this}setFromNormalAndCoplanarPoint(e,t){return this.normal.copy(e),this.constant=-t.dot(this.normal),this}setFromCoplanarPoints(e,t,i){const r=kc.subVectors(i,t).cross(BM.subVectors(e,t)).normalize();return this.setFromNormalAndCoplanarPoint(r,e),this}copy(e){return this.normal.copy(e.normal),this.constant=e.constant,this}normalize(){const e=1/this.normal.length();return this.normal.multiplyScalar(e),this.constant*=e,this}negate(){return this.constant*=-1,this.normal.negate(),this}distanceToPoint(e){return this.normal.dot(e)+this.constant}distanceToSphere(e){return this.distanceToPoint(e.center)-e.radius}projectPoint(e,t){return t.copy(e).addScaledVector(this.normal,-this.distanceToPoint(e))}intersectLine(e,t,i=!0){const r=e.delta(kc),s=this.normal.dot(r);if(s===0)return this.distanceToPoint(e.start)===0?t.copy(e.start):null;const a=-(e.start.dot(this.normal)+this.constant)/s;return i===!0&&(a<0||a>1)?null:t.copy(e.start).addScaledVector(r,a)}intersectsLine(e){const t=this.distanceToPoint(e.start),i=this.distanceToPoint(e.end);return t<0&&i>0||i<0&&t>0}intersectsBox(e){return e.intersectsPlane(this)}intersectsSphere(e){return e.intersectsPlane(this)}coplanarPoint(e){return e.copy(this.normal).multiplyScalar(-this.constant)}applyMatrix4(e,t){const i=t||kM.getNormalMatrix(e),r=this.coplanarPoint(kc).applyMatrix4(e),s=this.normal.applyMatrix3(i).normalize();return this.constant=-r.dot(s),this}translate(e){return this.constant-=e.dot(this.normal),this}equals(e){return e.normal.equals(this.normal)&&e.constant===this.constant}clone(){return new this.constructor().copy(this)}toJSON(){return{normal:this.normal.toArray(),constant:this.constant}}fromJSON(e){return this.normal.fromArray(e.normal),this.constant=e.constant,this}}let GM=0;class Qr extends As{constructor(){super(),this.isMaterial=!0,Object.defineProperty(this,"id",{value:GM++}),this.uuid=Kr(),this.name="",this.type="Material",this.blending=eo,this.side=ys,this.vertexColors=!1,this.opacity=1,this.transparent=!1,this.alphaHash=!1,this.blendSrc=Ff,this.blendDst=um,this.blendEquation=cs,this.blendSrcAlpha=null,this.blendDstAlpha=null,this.blendEquationAlpha=null,this.blendColor=new bt(0,0,0),this.blendAlpha=0,this.depthFunc=po,this.depthTest=!0,this.depthWrite=!0,this.stencilWriteMask=255,this.stencilFunc=uM,this.stencilRef=0,this.stencilFuncMask=255,this.stencilFail=_c,this.stencilZFail=_c,this.stencilZPass=_c,this.stencilWrite=!1,this.clippingPlanes=null,this.clipIntersection=!1,this.clipShadows=!1,this.shadowSide=null,this.colorWrite=!0,this.precision=null,this.polygonOffset=!1,this.polygonOffsetFactor=0,this.polygonOffsetUnits=0,this.dithering=!1,this.alphaToCoverage=!1,this.premultipliedAlpha=!1,this.forceSinglePass=!1,this.allowOverride=!0,this.visible=!0,this.toneMapped=!0,this.userData={},this.version=0,this._alphaTest=0}get alphaTest(){return this._alphaTest}set alphaTest(e){this._alphaTest>0!=e>0&&this.version++,this._alphaTest=e}onBeforeRender(){}onBeforeCompile(){}customProgramCacheKey(){return this.onBeforeCompile.toString()}setValues(e){if(e!==void 0)for(const t in e){const i=e[t];if(i===void 0){pt(`Material: parameter '${t}' has value of undefined.`);continue}const r=this[t];if(r===void 0){pt(`Material: '${t}' is not a property of THREE.${this.type}.`);continue}r&&r.isColor?r.set(i):r&&r.isVector2&&i&&i.isVector2||r&&r.isEuler&&i&&i.isEuler||r&&r.isVector3&&i&&i.isVector3?r.copy(i):this[t]=i}}toJSON(e){const t=e===void 0||typeof e=="string";t&&(e={textures:{},images:{}});const i={metadata:{version:4.7,type:"Material",generator:"Material.toJSON"}};i.uuid=this.uuid,i.type=this.type,i.blending=this.blending,i.side=this.side,i.shadowSide=this.shadowSide,i.vertexColors=this.vertexColors,i.opacity=this.opacity,i.transparent=this.transparent,i.blendSrc=this.blendSrc,i.blendDst=this.blendDst,i.blendEquation=this.blendEquation,i.blendSrcAlpha=this.blendSrcAlpha,i.blendDstAlpha=this.blendDstAlpha,i.blendEquationAlpha=this.blendEquationAlpha,i.blendColor=this.blendColor.getHex(),i.blendAlpha=this.blendAlpha,i.depthFunc=this.depthFunc,i.depthTest=this.depthTest,i.depthWrite=this.depthWrite,i.colorWrite=this.colorWrite,i.clipIntersection=this.clipIntersection,i.clipShadows=this.clipShadows,i.stencilWriteMask=this.stencilWriteMask,i.stencilFunc=this.stencilFunc,i.stencilRef=this.stencilRef,i.stencilFuncMask=this.stencilFuncMask,i.stencilFail=this.stencilFail,i.stencilZFail=this.stencilZFail,i.stencilZPass=this.stencilZPass,i.stencilWrite=this.stencilWrite,i.polygonOffset=this.polygonOffset,i.polygonOffsetFactor=this.polygonOffsetFactor,i.polygonOffsetUnits=this.polygonOffsetUnits,i.dithering=this.dithering,i.alphaTest=this.alphaTest,i.alphaHash=this.alphaHash,i.alphaToCoverage=this.alphaToCoverage,i.premultipliedAlpha=this.premultipliedAlpha,i.forceSinglePass=this.forceSinglePass,i.allowOverride=this.allowOverride,i.visible=this.visible,i.toneMapped=this.toneMapped,i.name=this.name,this.color&&this.color.isColor&&(i.color=this.color.getHex()),this.roughness!==void 0&&(i.roughness=this.roughness),this.metalness!==void 0&&(i.metalness=this.metalness),this.sheen!==void 0&&(i.sheen=this.sheen),this.sheenColor&&this.sheenColor.isColor&&(i.sheenColor=this.sheenColor.getHex()),this.sheenRoughness!==void 0&&(i.sheenRoughness=this.sheenRoughness),this.emissive&&this.emissive.isColor&&(i.emissive=this.emissive.getHex()),this.emissiveIntensity!==void 0&&(i.emissiveIntensity=this.emissiveIntensity),this.specular&&this.specular.isColor&&(i.specular=this.specular.getHex()),this.specularIntensity!==void 0&&(i.specularIntensity=this.specularIntensity),this.specularColor&&this.specularColor.isColor&&(i.specularColor=this.specularColor.getHex()),this.shininess!==void 0&&(i.shininess=this.shininess),this.clearcoat!==void 0&&(i.clearcoat=this.clearcoat),this.clearcoatRoughness!==void 0&&(i.clearcoatRoughness=this.clearcoatRoughness),this.diffuseRoughness!==void 0&&(i.diffuseRoughness=this.diffuseRoughness),this.diffuseRoughnessMap&&this.diffuseRoughnessMap.isTexture&&(i.diffuseRoughnessMap=this.diffuseRoughnessMap.toJSON(e).uuid),this.clearcoatMap&&this.clearcoatMap.isTexture&&(i.clearcoatMap=this.clearcoatMap.toJSON(e).uuid),this.clearcoatRoughnessMap&&this.clearcoatRoughnessMap.isTexture&&(i.clearcoatRoughnessMap=this.clearcoatRoughnessMap.toJSON(e).uuid),this.clearcoatNormalMap&&this.clearcoatNormalMap.isTexture&&(i.clearcoatNormalMap=this.clearcoatNormalMap.toJSON(e).uuid,i.clearcoatNormalScale=this.clearcoatNormalScale.toArray()),this.sheenColorMap&&this.sheenColorMap.isTexture&&(i.sheenColorMap=this.sheenColorMap.toJSON(e).uuid),this.sheenRoughnessMap&&this.sheenRoughnessMap.isTexture&&(i.sheenRoughnessMap=this.sheenRoughnessMap.toJSON(e).uuid),this.dispersion!==void 0&&(i.dispersion=this.dispersion),this.retroreflectivity!==void 0&&(i.retroreflectivity=this.retroreflectivity),this.iridescence!==void 0&&(i.iridescence=this.iridescence),this.iridescenceIOR!==void 0&&(i.iridescenceIOR=this.iridescenceIOR),this.iridescenceThicknessMinimum!==void 0&&(i.iridescenceThicknessMinimum=this.iridescenceThicknessMinimum),this.iridescenceThicknessMaximum!==void 0&&(i.iridescenceThicknessMaximum=this.iridescenceThicknessMaximum),this.iridescenceMap&&this.iridescenceMap.isTexture&&(i.iridescenceMap=this.iridescenceMap.toJSON(e).uuid),this.iridescenceThicknessMap&&this.iridescenceThicknessMap.isTexture&&(i.iridescenceThicknessMap=this.iridescenceThicknessMap.toJSON(e).uuid),this.anisotropy!==void 0&&(i.anisotropy=this.anisotropy),this.anisotropyRotation!==void 0&&(i.anisotropyRotation=this.anisotropyRotation),this.anisotropyMap&&this.anisotropyMap.isTexture&&(i.anisotropyMap=this.anisotropyMap.toJSON(e).uuid),this.map&&this.map.isTexture&&(i.map=this.map.toJSON(e).uuid),this.matcap&&this.matcap.isTexture&&(i.matcap=this.matcap.toJSON(e).uuid),this.alphaMap&&this.alphaMap.isTexture&&(i.alphaMap=this.alphaMap.toJSON(e).uuid),this.lightMap&&this.lightMap.isTexture&&(i.lightMap=this.lightMap.toJSON(e).uuid,i.lightMapIntensity=this.lightMapIntensity),this.aoMap&&this.aoMap.isTexture&&(i.aoMap=this.aoMap.toJSON(e).uuid,i.aoMapIntensity=this.aoMapIntensity),this.bumpMap&&this.bumpMap.isTexture&&(i.bumpMap=this.bumpMap.toJSON(e).uuid,i.bumpScale=this.bumpScale),this.normalMap&&this.normalMap.isTexture&&(i.normalMap=this.normalMap.toJSON(e).uuid,i.normalMapType=this.normalMapType,i.normalScale=this.normalScale.toArray()),this.displacementMap&&this.displacementMap.isTexture&&(i.displacementMap=this.displacementMap.toJSON(e).uuid,i.displacementScale=this.displacementScale,i.displacementBias=this.displacementBias),this.roughnessMap&&this.roughnessMap.isTexture&&(i.roughnessMap=this.roughnessMap.toJSON(e).uuid),this.metalnessMap&&this.metalnessMap.isTexture&&(i.metalnessMap=this.metalnessMap.toJSON(e).uuid),this.emissiveMap&&this.emissiveMap.isTexture&&(i.emissiveMap=this.emissiveMap.toJSON(e).uuid),this.specularMap&&this.specularMap.isTexture&&(i.specularMap=this.specularMap.toJSON(e).uuid),this.specularIntensityMap&&this.specularIntensityMap.isTexture&&(i.specularIntensityMap=this.specularIntensityMap.toJSON(e).uuid),this.specularColorMap&&this.specularColorMap.isTexture&&(i.specularColorMap=this.specularColorMap.toJSON(e).uuid),this.envMap&&this.envMap.isTexture&&(i.envMap=this.envMap.toJSON(e).uuid,this.combine!==void 0&&(i.combine=this.combine)),this.envMapRotation!==void 0&&(i.envMapRotation=this.envMapRotation.toArray()),this.envMapIntensity!==void 0&&(i.envMapIntensity=this.envMapIntensity),this.reflectivity!==void 0&&(i.reflectivity=this.reflectivity),this.refractionRatio!==void 0&&(i.refractionRatio=this.refractionRatio),this.gradientMap&&this.gradientMap.isTexture&&(i.gradientMap=this.gradientMap.toJSON(e).uuid),this.transmission!==void 0&&(i.transmission=this.transmission),this.transmissionMap&&this.transmissionMap.isTexture&&(i.transmissionMap=this.transmissionMap.toJSON(e).uuid),this.thickness!==void 0&&(i.thickness=this.thickness),this.thicknessMap&&this.thicknessMap.isTexture&&(i.thicknessMap=this.thicknessMap.toJSON(e).uuid),this.attenuationDistance!==void 0&&(i.attenuationDistance=this.attenuationDistance),this.attenuationColor!==void 0&&(i.attenuationColor=this.attenuationColor.getHex()),this.size!==void 0&&(i.size=this.size),this.sizeAttenuation!==void 0&&(i.sizeAttenuation=this.sizeAttenuation),Array.isArray(this.clippingPlanes)&&this.clippingPlanes.length>0&&(i.clippingPlanes=this.clippingPlanes.map(s=>s.toJSON())),this.rotation!==void 0&&(i.rotation=this.rotation),this.depthPacking!==void 0&&(i.depthPacking=this.depthPacking),this.linewidth!==void 0&&(i.linewidth=this.linewidth),this.linecap!==void 0&&(i.linecap=this.linecap),this.linejoin!==void 0&&(i.linejoin=this.linejoin),this.dashSize!==void 0&&(i.dashSize=this.dashSize),this.gapSize!==void 0&&(i.gapSize=this.gapSize),this.scale!==void 0&&(i.scale=this.scale),this.wireframe!==void 0&&(i.wireframe=this.wireframe),this.wireframeLinewidth!==void 0&&(i.wireframeLinewidth=this.wireframeLinewidth),this.wireframeLinecap!==void 0&&(i.wireframeLinecap=this.wireframeLinecap),this.wireframeLinejoin!==void 0&&(i.wireframeLinejoin=this.wireframeLinejoin),this.flatShading!==void 0&&(i.flatShading=this.flatShading),this.fog!==void 0&&(i.fog=this.fog),Object.keys(this.userData).length>0&&(i.userData=this.userData);function r(s){const a=[];for(const o in s){const l=s[o];delete l.metadata,a.push(l)}return a}if(t){const s=r(e.textures),a=r(e.images);s.length>0&&(i.textures=s),a.length>0&&(i.images=a)}return i}fromJSON(e,t){if(e.uuid!==void 0&&(this.uuid=e.uuid),e.name!==void 0&&(this.name=e.name),e.color!==void 0&&this.color!==void 0&&this.color.setHex(e.color),e.roughness!==void 0&&(this.roughness=e.roughness),e.metalness!==void 0&&(this.metalness=e.metalness),e.sheen!==void 0&&(this.sheen=e.sheen),e.sheenColor!==void 0&&(this.sheenColor=new bt().setHex(e.sheenColor)),e.sheenRoughness!==void 0&&(this.sheenRoughness=e.sheenRoughness),e.emissive!==void 0&&this.emissive!==void 0&&this.emissive.setHex(e.emissive),e.specular!==void 0&&this.specular!==void 0&&this.specular.setHex(e.specular),e.specularIntensity!==void 0&&(this.specularIntensity=e.specularIntensity),e.specularColor!==void 0&&this.specularColor!==void 0&&this.specularColor.setHex(e.specularColor),e.shininess!==void 0&&(this.shininess=e.shininess),e.clearcoat!==void 0&&(this.clearcoat=e.clearcoat),e.clearcoatRoughness!==void 0&&(this.clearcoatRoughness=e.clearcoatRoughness),e.diffuseRoughness!==void 0&&(this.diffuseRoughness=e.diffuseRoughness),e.dispersion!==void 0&&(this.dispersion=e.dispersion),e.retroreflectivity!==void 0&&(this.retroreflectivity=e.retroreflectivity),e.iridescence!==void 0&&(this.iridescence=e.iridescence),e.iridescenceIOR!==void 0&&(this.iridescenceIOR=e.iridescenceIOR),e.iridescenceThicknessMinimum!==void 0&&(this.iridescenceThicknessMinimum=e.iridescenceThicknessMinimum),e.iridescenceThicknessMaximum!==void 0&&(this.iridescenceThicknessMaximum=e.iridescenceThicknessMaximum),e.iridescenceThicknessRange!==void 0&&(this.iridescenceThicknessMinimum=e.iridescenceThicknessRange[0],this.iridescenceThicknessMaximum=e.iridescenceThicknessRange[1]),e.transmission!==void 0&&(this.transmission=e.transmission),e.thickness!==void 0&&(this.thickness=e.thickness),e.attenuationDistance!==void 0&&(this.attenuationDistance=e.attenuationDistance===null?1/0:e.attenuationDistance),e.attenuationColor!==void 0&&this.attenuationColor!==void 0&&this.attenuationColor.setHex(e.attenuationColor),e.anisotropy!==void 0&&(this.anisotropy=e.anisotropy),e.anisotropyRotation!==void 0&&(this.anisotropyRotation=e.anisotropyRotation),e.fog!==void 0&&(this.fog=e.fog),e.flatShading!==void 0&&(this.flatShading=e.flatShading),e.blending!==void 0&&(this.blending=e.blending),e.combine!==void 0&&(this.combine=e.combine),e.side!==void 0&&(this.side=e.side),e.shadowSide!==void 0&&(this.shadowSide=e.shadowSide),e.opacity!==void 0&&(this.opacity=e.opacity),e.transparent!==void 0&&(this.transparent=e.transparent),e.alphaTest!==void 0&&(this.alphaTest=e.alphaTest),e.alphaHash!==void 0&&(this.alphaHash=e.alphaHash),e.depthFunc!==void 0&&(this.depthFunc=e.depthFunc),e.depthTest!==void 0&&(this.depthTest=e.depthTest),e.depthWrite!==void 0&&(this.depthWrite=e.depthWrite),e.colorWrite!==void 0&&(this.colorWrite=e.colorWrite),e.clippingPlanes!==void 0&&(this.clippingPlanes=e.clippingPlanes.map(i=>new Ur().fromJSON(i))),e.clipIntersection!==void 0&&(this.clipIntersection=e.clipIntersection),e.clipShadows!==void 0&&(this.clipShadows=e.clipShadows),e.depthPacking!==void 0&&(this.depthPacking=e.depthPacking),e.blendSrc!==void 0&&(this.blendSrc=e.blendSrc),e.blendDst!==void 0&&(this.blendDst=e.blendDst),e.blendEquation!==void 0&&(this.blendEquation=e.blendEquation),e.blendSrcAlpha!==void 0&&(this.blendSrcAlpha=e.blendSrcAlpha),e.blendDstAlpha!==void 0&&(this.blendDstAlpha=e.blendDstAlpha),e.blendEquationAlpha!==void 0&&(this.blendEquationAlpha=e.blendEquationAlpha),e.blendColor!==void 0&&this.blendColor!==void 0&&this.blendColor.setHex(e.blendColor),e.blendAlpha!==void 0&&(this.blendAlpha=e.blendAlpha),e.stencilWriteMask!==void 0&&(this.stencilWriteMask=e.stencilWriteMask),e.stencilFunc!==void 0&&(this.stencilFunc=e.stencilFunc),e.stencilRef!==void 0&&(this.stencilRef=e.stencilRef),e.stencilFuncMask!==void 0&&(this.stencilFuncMask=e.stencilFuncMask),e.stencilFail!==void 0&&(this.stencilFail=e.stencilFail),e.stencilZFail!==void 0&&(this.stencilZFail=e.stencilZFail),e.stencilZPass!==void 0&&(this.stencilZPass=e.stencilZPass),e.stencilWrite!==void 0&&(this.stencilWrite=e.stencilWrite),e.wireframe!==void 0&&(this.wireframe=e.wireframe),e.wireframeLinewidth!==void 0&&(this.wireframeLinewidth=e.wireframeLinewidth),e.wireframeLinecap!==void 0&&(this.wireframeLinecap=e.wireframeLinecap),e.wireframeLinejoin!==void 0&&(this.wireframeLinejoin=e.wireframeLinejoin),e.rotation!==void 0&&(this.rotation=e.rotation),e.linewidth!==void 0&&(this.linewidth=e.linewidth),e.linecap!==void 0&&(this.linecap=e.linecap),e.linejoin!==void 0&&(this.linejoin=e.linejoin),e.dashSize!==void 0&&(this.dashSize=e.dashSize),e.gapSize!==void 0&&(this.gapSize=e.gapSize),e.scale!==void 0&&(this.scale=e.scale),e.polygonOffset!==void 0&&(this.polygonOffset=e.polygonOffset),e.polygonOffsetFactor!==void 0&&(this.polygonOffsetFactor=e.polygonOffsetFactor),e.polygonOffsetUnits!==void 0&&(this.polygonOffsetUnits=e.polygonOffsetUnits),e.dithering!==void 0&&(this.dithering=e.dithering),e.alphaToCoverage!==void 0&&(this.alphaToCoverage=e.alphaToCoverage),e.premultipliedAlpha!==void 0&&(this.premultipliedAlpha=e.premultipliedAlpha),e.forceSinglePass!==void 0&&(this.forceSinglePass=e.forceSinglePass),e.allowOverride!==void 0&&(this.allowOverride=e.allowOverride),e.visible!==void 0&&(this.visible=e.visible),e.toneMapped!==void 0&&(this.toneMapped=e.toneMapped),e.userData!==void 0&&(this.userData=e.userData),e.vertexColors!==void 0&&(typeof e.vertexColors=="number"?this.vertexColors=e.vertexColors>0:this.vertexColors=e.vertexColors),e.size!==void 0&&(this.size=e.size),e.sizeAttenuation!==void 0&&(this.sizeAttenuation=e.sizeAttenuation),e.map!==void 0&&(this.map=t[e.map]||null),e.matcap!==void 0&&(this.matcap=t[e.matcap]||null),e.alphaMap!==void 0&&(this.alphaMap=t[e.alphaMap]||null),e.bumpMap!==void 0&&(this.bumpMap=t[e.bumpMap]||null),e.bumpScale!==void 0&&(this.bumpScale=e.bumpScale),e.normalMap!==void 0&&(this.normalMap=t[e.normalMap]||null),e.normalMapType!==void 0&&(this.normalMapType=e.normalMapType),e.normalScale!==void 0){let i=e.normalScale;Array.isArray(i)===!1&&(i=[i,i]),this.normalScale=new ke().fromArray(i)}return e.displacementMap!==void 0&&(this.displacementMap=t[e.displacementMap]||null),e.displacementScale!==void 0&&(this.displacementScale=e.displacementScale),e.displacementBias!==void 0&&(this.displacementBias=e.displacementBias),e.roughnessMap!==void 0&&(this.roughnessMap=t[e.roughnessMap]||null),e.metalnessMap!==void 0&&(this.metalnessMap=t[e.metalnessMap]||null),e.emissiveMap!==void 0&&(this.emissiveMap=t[e.emissiveMap]||null),e.emissiveIntensity!==void 0&&(this.emissiveIntensity=e.emissiveIntensity),e.specularMap!==void 0&&(this.specularMap=t[e.specularMap]||null),e.specularIntensityMap!==void 0&&(this.specularIntensityMap=t[e.specularIntensityMap]||null),e.specularColorMap!==void 0&&(this.specularColorMap=t[e.specularColorMap]||null),e.envMap!==void 0&&(this.envMap=t[e.envMap]||null),e.envMapRotation!==void 0&&this.envMapRotation.fromArray(e.envMapRotation),e.envMapIntensity!==void 0&&(this.envMapIntensity=e.envMapIntensity),e.reflectivity!==void 0&&(this.reflectivity=e.reflectivity),e.refractionRatio!==void 0&&(this.refractionRatio=e.refractionRatio),e.lightMap!==void 0&&(this.lightMap=t[e.lightMap]||null),e.lightMapIntensity!==void 0&&(this.lightMapIntensity=e.lightMapIntensity),e.aoMap!==void 0&&(this.aoMap=t[e.aoMap]||null),e.aoMapIntensity!==void 0&&(this.aoMapIntensity=e.aoMapIntensity),e.gradientMap!==void 0&&(this.gradientMap=t[e.gradientMap]||null),e.clearcoatMap!==void 0&&(this.clearcoatMap=t[e.clearcoatMap]||null),e.clearcoatRoughnessMap!==void 0&&(this.clearcoatRoughnessMap=t[e.clearcoatRoughnessMap]||null),e.clearcoatNormalMap!==void 0&&(this.clearcoatNormalMap=t[e.clearcoatNormalMap]||null),e.clearcoatNormalScale!==void 0&&(this.clearcoatNormalScale=new ke().fromArray(e.clearcoatNormalScale)),e.diffuseRoughnessMap!==void 0&&(this.diffuseRoughnessMap=t[e.diffuseRoughnessMap]||null),e.iridescenceMap!==void 0&&(this.iridescenceMap=t[e.iridescenceMap]||null),e.iridescenceThicknessMap!==void 0&&(this.iridescenceThicknessMap=t[e.iridescenceThicknessMap]||null),e.transmissionMap!==void 0&&(this.transmissionMap=t[e.transmissionMap]||null),e.thicknessMap!==void 0&&(this.thicknessMap=t[e.thicknessMap]||null),e.anisotropyMap!==void 0&&(this.anisotropyMap=t[e.anisotropyMap]||null),e.sheenColorMap!==void 0&&(this.sheenColorMap=t[e.sheenColorMap]||null),e.sheenRoughnessMap!==void 0&&(this.sheenRoughnessMap=t[e.sheenRoughnessMap]||null),this}clone(){return new this.constructor().copy(this)}copy(e){this.name=e.name,this.blending=e.blending,this.side=e.side,this.vertexColors=e.vertexColors,this.opacity=e.opacity,this.transparent=e.transparent,this.blendSrc=e.blendSrc,this.blendDst=e.blendDst,this.blendEquation=e.blendEquation,this.blendSrcAlpha=e.blendSrcAlpha,this.blendDstAlpha=e.blendDstAlpha,this.blendEquationAlpha=e.blendEquationAlpha,this.blendColor.copy(e.blendColor),this.blendAlpha=e.blendAlpha,this.depthFunc=e.depthFunc,this.depthTest=e.depthTest,this.depthWrite=e.depthWrite,this.stencilWriteMask=e.stencilWriteMask,this.stencilFunc=e.stencilFunc,this.stencilRef=e.stencilRef,this.stencilFuncMask=e.stencilFuncMask,this.stencilFail=e.stencilFail,this.stencilZFail=e.stencilZFail,this.stencilZPass=e.stencilZPass,this.stencilWrite=e.stencilWrite;const t=e.clippingPlanes;let i=null;if(t!==null){const r=t.length;i=new Array(r);for(let s=0;s!==r;++s)i[s]=t[s].clone()}return this.clippingPlanes=i,this.clipIntersection=e.clipIntersection,this.clipShadows=e.clipShadows,this.shadowSide=e.shadowSide,this.colorWrite=e.colorWrite,this.precision=e.precision,this.polygonOffset=e.polygonOffset,this.polygonOffsetFactor=e.polygonOffsetFactor,this.polygonOffsetUnits=e.polygonOffsetUnits,this.dithering=e.dithering,this.alphaTest=e.alphaTest,this.alphaHash=e.alphaHash,this.alphaToCoverage=e.alphaToCoverage,this.premultipliedAlpha=e.premultipliedAlpha,this.forceSinglePass=e.forceSinglePass,this.allowOverride=e.allowOverride,this.visible=e.visible,this.toneMapped=e.toneMapped,this.userData=JSON.parse(JSON.stringify(e.userData)),this}dispose(){this.dispatchEvent({type:"dispose"})}set needsUpdate(e){e===!0&&this.version++}}class Om extends Qr{constructor(e){super(),this.isSpriteMaterial=!0,this.type="SpriteMaterial",this.color=new bt(16777215),this.map=null,this.alphaMap=null,this.rotation=0,this.sizeAttenuation=!0,this.transparent=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.rotation=e.rotation,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}}let ks;const Oa=new K,Gs=new K,Hs=new K,Vs=new ke,za=new ke,zm=new Ft,Wo=new K,Ba=new K,Xo=new K,jh=new ke,Gc=new ke,ed=new ke;class HM extends cn{constructor(e=new Om){if(super(),this.isSprite=!0,this.type="Sprite",ks===void 0){ks=new Ln;const t=new Float32Array([-.5,-.5,0,0,0,.5,-.5,0,1,0,.5,.5,0,1,1,-.5,.5,0,0,1]),i=new zM(t,5);ks.setIndex([0,1,2,0,2,3]),ks.setAttribute("position",new ql(i,3,0,!1)),ks.setAttribute("uv",new ql(i,2,3,!1))}this.geometry=ks,this.material=e,this.center=new ke(.5,.5),this.count=1}intersectsFrustum(e){return e.intersectsSprite(this)}raycast(e,t){e.camera===null&&Ct('Sprite: "Raycaster.camera" needs to be set in order to raycast against sprites.'),Gs.setFromMatrixScale(this.matrixWorld),zm.copy(e.camera.matrixWorld),this.modelViewMatrix.multiplyMatrices(e.camera.matrixWorldInverse,this.matrixWorld),Hs.setFromMatrixPosition(this.modelViewMatrix),e.camera.isPerspectiveCamera&&this.material.sizeAttenuation===!1&&Gs.multiplyScalar(-Hs.z);const i=this.material.rotation;let r,s;i!==0&&(s=Math.cos(i),r=Math.sin(i));const a=this.center;qo(Wo.set(-.5,-.5,0),Hs,a,Gs,r,s),qo(Ba.set(.5,-.5,0),Hs,a,Gs,r,s),qo(Xo.set(.5,.5,0),Hs,a,Gs,r,s),jh.set(0,0),Gc.set(1,0),ed.set(1,1);let o=e.ray.intersectTriangle(Wo,Ba,Xo,!1,Oa);if(o===null&&(qo(Ba.set(-.5,.5,0),Hs,a,Gs,r,s),Gc.set(0,1),o=e.ray.intersectTriangle(Wo,Xo,Ba,!1,Oa),o===null))return;const l=e.ray.origin.distanceTo(Oa);l<e.near||l>e.far||t.push({distance:l,point:Oa.clone(),uv:pr.getInterpolation(Oa,Wo,Ba,Xo,jh,Gc,ed,new ke),face:null,object:this})}copy(e,t){return super.copy(e,t),e.center!==void 0&&this.center.copy(e.center),this.material=e.material,this.count=e.count,this}toJSON(e){const t=super.toJSON(e);return t.object.center=this.center.toArray(),t.object.count=this.count,t}}function qo(n,e,t,i,r,s){Vs.subVectors(n,t).addScalar(.5).multiply(i),r!==void 0?(za.x=s*Vs.x-r*Vs.y,za.y=r*Vs.x+s*Vs.y):za.copy(Vs),n.copy(e),n.x+=za.x,n.y+=za.y,n.applyMatrix4(zm)}const cr=new K,Hc=new K,Yo=new K,Zo=new K;class Bm{constructor(e=new K,t=new K(0,0,-1)){this.origin=e,this.direction=t}set(e,t){return this.origin.copy(e),this.direction.copy(t),this}copy(e){return this.origin.copy(e.origin),this.direction.copy(e.direction),this}at(e,t){return t.copy(this.origin).addScaledVector(this.direction,e)}lookAt(e){return this.direction.copy(e).sub(this.origin).normalize(),this}recast(e){return this.origin.copy(this.at(e,cr)),this}closestPointToPoint(e,t){t.subVectors(e,this.origin);const i=t.dot(this.direction);return i<0?t.copy(this.origin):t.copy(this.origin).addScaledVector(this.direction,i)}distanceToPoint(e){return Math.sqrt(this.distanceSqToPoint(e))}distanceSqToPoint(e){const t=cr.subVectors(e,this.origin).dot(this.direction);return t<0?this.origin.distanceToSquared(e):(cr.copy(this.origin).addScaledVector(this.direction,t),cr.distanceToSquared(e))}distanceSqToSegment(e,t,i,r){Hc.copy(e).add(t).multiplyScalar(.5),Yo.copy(t).sub(e).normalize(),Zo.copy(this.origin).sub(Hc);const s=e.distanceTo(t)*.5,a=-this.direction.dot(Yo),o=Zo.dot(this.direction),l=-Zo.dot(Yo),c=Zo.lengthSq(),u=Math.abs(1-a*a);let f,h,d,g;if(u>0)if(f=a*l-o,h=a*o-l,g=s*u,f>=0)if(h>=-g)if(h<=g){const x=1/u;f*=x,h*=x,d=f*(f+a*h+2*o)+h*(a*f+h+2*l)+c}else h=s,f=Math.max(0,-(a*h+o)),d=-f*f+h*(h+2*l)+c;else h=-s,f=Math.max(0,-(a*h+o)),d=-f*f+h*(h+2*l)+c;else h<=-g?(f=Math.max(0,-(-a*s+o)),h=f>0?-s:Math.min(Math.max(-s,-l),s),d=-f*f+h*(h+2*l)+c):h<=g?(f=0,h=Math.min(Math.max(-s,-l),s),d=h*(h+2*l)+c):(f=Math.max(0,-(a*s+o)),h=f>0?s:Math.min(Math.max(-s,-l),s),d=-f*f+h*(h+2*l)+c);else h=a>0?-s:s,f=Math.max(0,-(a*h+o)),d=-f*f+h*(h+2*l)+c;return i&&i.copy(this.origin).addScaledVector(this.direction,f),r&&r.copy(Hc).addScaledVector(Yo,h),d}intersectSphere(e,t){if(e.radius<0)return null;cr.subVectors(e.center,this.origin);const i=cr.dot(this.direction),r=cr.dot(cr)-i*i,s=e.radius*e.radius;if(r>s)return null;const a=Math.sqrt(s-r),o=i-a,l=i+a;return l<0?null:o<0?this.at(l,t):this.at(o,t)}intersectsSphere(e){return e.radius<0?!1:this.distanceSqToPoint(e.center)<=e.radius*e.radius}distanceToPlane(e){const t=e.normal.dot(this.direction);if(t===0)return e.distanceToPoint(this.origin)===0?0:null;const i=-(this.origin.dot(e.normal)+e.constant)/t;return i>=0?i:null}intersectPlane(e,t){const i=this.distanceToPlane(e);return i===null?null:this.at(i,t)}intersectsPlane(e){const t=e.distanceToPoint(this.origin);return t===0||e.normal.dot(this.direction)*t<0}intersectBox(e,t){let i,r,s,a,o,l;const c=1/this.direction.x,u=1/this.direction.y,f=1/this.direction.z,h=this.origin;return c>=0?(i=(e.min.x-h.x)*c,r=(e.max.x-h.x)*c):(i=(e.max.x-h.x)*c,r=(e.min.x-h.x)*c),u>=0?(s=(e.min.y-h.y)*u,a=(e.max.y-h.y)*u):(s=(e.max.y-h.y)*u,a=(e.min.y-h.y)*u),i>a||s>r||((s>i||isNaN(i))&&(i=s),(a<r||isNaN(r))&&(r=a),f>=0?(o=(e.min.z-h.z)*f,l=(e.max.z-h.z)*f):(o=(e.max.z-h.z)*f,l=(e.min.z-h.z)*f),i>l||o>r)||((o>i||i!==i)&&(i=o),(l<r||r!==r)&&(r=l),r<0)?null:this.at(i>=0?i:r,t)}intersectsBox(e){return this.intersectBox(e,cr)!==null}intersectTriangle(e,t,i,r,s){const a=this.origin,o=this.direction,l=o.x,c=o.y,u=o.z,f=e.x-a.x,h=e.y-a.y,d=e.z-a.z,g=t.x-a.x,x=t.y-a.y,m=t.z-a.z,v=i.x-a.x,M=i.y-a.y,w=i.z-a.z,S=Math.abs(l),R=Math.abs(c),T=Math.abs(u);let _,b,F,C,I,U,D,O,k,ne,H,fe;if(S>=R&&S>=T?(F=l,U=f,k=g,fe=v,l>=0?(_=c,b=u,C=h,I=d,D=x,O=m,ne=M,H=w):(_=u,b=c,C=d,I=h,D=m,O=x,ne=w,H=M)):R>=T?(F=c,U=h,k=x,fe=M,c>=0?(_=u,b=l,C=d,I=f,D=m,O=g,ne=w,H=v):(_=l,b=u,C=f,I=d,D=g,O=m,ne=v,H=w)):(F=u,U=d,k=m,fe=w,u>=0?(_=l,b=c,C=f,I=h,D=g,O=x,ne=v,H=M):(_=c,b=l,C=h,I=f,D=x,O=g,ne=M,H=v)),F===0)return null;const $=_/F,ae=b/F,we=1/F,ce=C-$*U,ve=I-ae*U,q=D-$*k,ue=O-ae*k,de=ne-$*fe,Se=H-ae*fe,B=de*ue-Se*q,j=ce*Se-ve*de,V=q*ve-ue*ce;if(r){if(B<0||j<0||V<0)return null}else if((B<0||j<0||V<0)&&(B>0||j>0||V>0))return null;const Q=B+j+V;if(Q===0)return null;const G=we*(B*U+j*k+V*fe);return(Q>0?G<0:G>0)?null:this.at(G/Q,s)}applyMatrix4(e){return this.origin.applyMatrix4(e),this.direction.transformDirection(e),this}equals(e){return e.origin.equals(this.origin)&&e.direction.equals(this.direction)}clone(){return new this.constructor().copy(this)}}class vs extends Qr{constructor(e){super(),this.isMeshBasicMaterial=!0,this.type="MeshBasicMaterial",this.color=new bt(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new Er,this.combine=Of,this.reflectivity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.fog=e.fog,this}}const td=new Ft,os=new Bm,Jo=new Ta,nd=new K,Ko=new K,$o=new K,Qo=new K,id=new K,rd=new K,sd=new K,jo=new ke,el=new ke,tl=new ke,Vc=new Zt,nl=new Zt,ad=new K,il=new K;class xn extends cn{constructor(e=new Ln,t=new vs){super(),this.isMesh=!0,this.type="Mesh",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.count=1,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0?this.morphTargetInfluences=e.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,e.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this.count=e.count,this}updateMorphTargets(){const t=this.geometry.morphAttributes,i=Object.keys(t);if(i.length>0){const r=t[i[0]];if(r!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let s=0,a=r.length;s<a;s++){const o=r[s].name||String(s);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=s}}}}getVertexPosition(e,t){return this.getVertexAttribute("position",e,t)}getVertexAttribute(e,t,i){const r=this.geometry,s=r.attributes[e],a=r.morphAttributes[e],o=r.morphTargetsRelative;i.fromBufferAttribute(s,t);const l=this.morphTargetInfluences;if(a&&l){nl.setScalar(0);for(let c=0,u=a.length;c<u;c++){const f=l[c];f!==0&&(Vc.fromBufferAttribute(a[c],t),o?nl.addScaledVector(Vc,f):nl.addScaledVector(Vc.sub(i),f))}i.add(nl)}return i}intersectsFrustum(e){return e.intersectsObject(this)}raycast(e,t){const i=this.geometry,r=this.material,s=this.matrixWorld;r!==void 0&&(i.boundingSphere===null&&i.computeBoundingSphere(),Jo.copy(i.boundingSphere),Jo.applyMatrix4(s),os.copy(e.ray).recast(e.near),!(Jo.containsPoint(os.origin)===!1&&(os.intersectSphere(Jo,nd)===null||os.origin.distanceToSquared(nd)>(e.far-e.near)**2))&&(td.copy(s).invert(),os.copy(e.ray).applyMatrix4(td),!(i.boundingBox!==null&&os.intersectsBox(i.boundingBox)===!1)&&this._computeIntersections(e,t,os)))}_computeIntersections(e,t,i){let r;const s=this.geometry,a=this.material,o=s.index,l=s.attributes.position,c=s.attributes.uv,u=s.attributes.uv1,f=s.attributes.normal,h=s.groups,d=s.drawRange;if(o!==null)if(Array.isArray(a))for(let g=0,x=h.length;g<x;g++){const m=h[g],v=a[m.materialIndex],M=Math.max(m.start,d.start),w=Math.min(o.count,Math.min(m.start+m.count,d.start+d.count));for(let S=M,R=w;S<R;S+=3){const T=o.getX(S),_=o.getX(S+1),b=o.getX(S+2);r=rl(this,v,e,i,c,u,f,T,_,b),r&&(r.faceIndex=Math.floor(S/3),r.face.materialIndex=m.materialIndex,t.push(r))}}else{const g=Math.max(0,d.start),x=Math.min(o.count,d.start+d.count);for(let m=g,v=x;m<v;m+=3){const M=o.getX(m),w=o.getX(m+1),S=o.getX(m+2);r=rl(this,a,e,i,c,u,f,M,w,S),r&&(r.faceIndex=Math.floor(m/3),t.push(r))}}else if(l!==void 0)if(Array.isArray(a))for(let g=0,x=h.length;g<x;g++){const m=h[g],v=a[m.materialIndex],M=Math.max(m.start,d.start),w=Math.min(l.count,Math.min(m.start+m.count,d.start+d.count));for(let S=M,R=w;S<R;S+=3){const T=S,_=S+1,b=S+2;r=rl(this,v,e,i,c,u,f,T,_,b),r&&(r.faceIndex=Math.floor(S/3),r.face.materialIndex=m.materialIndex,t.push(r))}}else{const g=Math.max(0,d.start),x=Math.min(l.count,d.start+d.count);for(let m=g,v=x;m<v;m+=3){const M=m,w=m+1,S=m+2;r=rl(this,a,e,i,c,u,f,M,w,S),r&&(r.faceIndex=Math.floor(m/3),t.push(r))}}}}function VM(n,e,t,i,r,s,a,o){let l;if(e.side===kn?l=i.intersectTriangle(a,s,r,!0,o):l=i.intersectTriangle(r,s,a,e.side===ys,o),l===null)return null;il.copy(o),il.applyMatrix4(n.matrixWorld);const c=t.ray.origin.distanceTo(il);return c<t.near||c>t.far?null:{distance:c,point:il.clone(),object:n}}function rl(n,e,t,i,r,s,a,o,l,c){n.getVertexAttribute("position",o,Ko),n.getVertexAttribute("position",l,$o),n.getVertexAttribute("position",c,Qo);const u=VM(n,e,t,i,Ko,$o,Qo,ad);if(u){const f=new K;pr.getBarycoord(ad,Ko,$o,Qo,f),r&&(n.getVertexAttribute("uv",o,jo),n.getVertexAttribute("uv",l,el),n.getVertexAttribute("uv",c,tl),u.uv=new ke().addScaledVector(jo,f.x).addScaledVector(el,f.y).addScaledVector(tl,f.z)),s&&(n.getVertexAttribute("uv1",o,jo),n.getVertexAttribute("uv1",l,el),n.getVertexAttribute("uv1",c,tl),u.uv1=new ke().addScaledVector(jo,f.x).addScaledVector(el,f.y).addScaledVector(tl,f.z)),a&&(n.getVertexAttribute("normal",o,id),n.getVertexAttribute("normal",l,rd),n.getVertexAttribute("normal",c,sd),u.normal=new K().addScaledVector(id,f.x).addScaledVector(rd,f.y).addScaledVector(sd,f.z),u.normal.dot(i.direction)>0&&u.normal.multiplyScalar(-1));const h={a:o,b:l,c,normal:new K,materialIndex:0};pr.getNormal(Ko,$o,Qo,h.normal),u.face=h,u.barycoord=f}return u}class km extends Pn{constructor(e=null,t=1,i=1,r,s,a,o,l,c=Qt,u=Qt,f,h){super(null,a,o,l,c,u,r,s,f,h),this.isDataTexture=!0,this.image={data:e,width:t,height:i},this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}}class od extends Ji{constructor(e,t,i,r=1){super(e,t,i),this.isInstancedBufferAttribute=!0,this.meshPerAttribute=r}copy(e){return super.copy(e),this.meshPerAttribute=e.meshPerAttribute,this}toJSON(){const e=super.toJSON();return e.meshPerAttribute=this.meshPerAttribute,e.isInstancedBufferAttribute=!0,e}}const Ws=new Ft,ld=new Ft,sl=[],cd=new $r,WM=new Ft,ka=new xn,Ga=new Ta;class Gm extends xn{constructor(e,t,i){super(e,t),this.isInstancedMesh=!0,this.instanceMatrix=new od(new Float32Array(i*16),16),this.instanceColor=null,this.morphTexture=null,this.previousMorphTexture=null,this.count=i,this.boundingBox=null,this.boundingSphere=null;for(let r=0;r<i;r++)this.setMatrixAt(r,WM)}computeBoundingBox(){const e=this.geometry,t=this.count;this.boundingBox===null&&(this.boundingBox=new $r),e.boundingBox===null&&e.computeBoundingBox(),this.boundingBox.makeEmpty();for(let i=0;i<t;i++)this.getMatrixAt(i,Ws),cd.copy(e.boundingBox).applyMatrix4(Ws),this.boundingBox.union(cd)}computeBoundingSphere(){const e=this.geometry,t=this.count;this.boundingSphere===null&&(this.boundingSphere=new Ta),e.boundingSphere===null&&e.computeBoundingSphere(),this.boundingSphere.makeEmpty();for(let i=0;i<t;i++)this.getMatrixAt(i,Ws),Ga.copy(e.boundingSphere).applyMatrix4(Ws),this.boundingSphere.union(Ga)}copy(e,t){return super.copy(e,t),this.instanceMatrix.copy(e.instanceMatrix),this.morphTexture=e.morphTexture!==null?e.morphTexture.clone():null,this.instanceColor=e.instanceColor!==null?e.instanceColor.clone():null,this.count=e.count,this.boundingBox=e.boundingBox!==null?e.boundingBox.clone():null,this.boundingSphere=e.boundingSphere!==null?e.boundingSphere.clone():null,this}getColorAt(e,t){return this.instanceColor===null?t.setRGB(1,1,1):t.fromArray(this.instanceColor.array,e*3)}getMatrixAt(e,t){return t.fromArray(this.instanceMatrix.array,e*16)}getMorphAt(e,t){const i=t.morphTargetInfluences,r=this.morphTexture.source.data.data,s=i.length+1,a=e*s+1;for(let o=0;o<i.length;o++)i[o]=r[a+o]}raycast(e,t){const i=this.matrixWorld,r=this.count;if(ka.geometry=this.geometry,ka.material=this.material,ka.material!==void 0&&(this.boundingSphere===null&&this.computeBoundingSphere(),Ga.copy(this.boundingSphere),Ga.applyMatrix4(i),e.ray.intersectsSphere(Ga)!==!1))for(let s=0;s<r;s++){this.getMatrixAt(s,Ws),ld.multiplyMatrices(i,Ws),ka.matrixWorld=ld,ka.raycast(e,sl);for(let a=0,o=sl.length;a<o;a++){const l=sl[a];l.instanceId=s,l.object=this,t.push(l)}sl.length=0}}setColorAt(e,t){return this.instanceColor===null&&(this.instanceColor=new od(new Float32Array(this.instanceMatrix.count*3).fill(1),3)),t.toArray(this.instanceColor.array,e*3),this}setMatrixAt(e,t){return t.toArray(this.instanceMatrix.array,e*16),this}setMorphAt(e,t){const i=t.morphTargetInfluences,r=i.length+1;this.morphTexture===null&&(this.morphTexture=new km(new Float32Array(r*this.count),r,this.count,Hf,gi));const s=this.morphTexture.source.data.data;let a=0;for(let c=0;c<i.length;c++)a+=i[c];const o=this.geometry.morphTargetsRelative?1:1-a,l=r*e;return s[l]=o,s.set(i,l+1),this}updateMorphTargets(){}dispose(){super.dispose(),this.instanceMatrix.dispose(),this.instanceColor!==null&&this.instanceColor.dispose(),this.morphTexture!==null&&(this.morphTexture.dispose(),this.morphTexture=null),this.previousMorphTexture!==null&&(this.previousMorphTexture.dispose(),this.previousMorphTexture=null)}}const ls=new Ta,XM=new ke(.5,.5),al=new K;class go{constructor(e=new Ur,t=new Ur,i=new Ur,r=new Ur,s=new Ur,a=new Ur){this.planes=[e,t,i,r,s,a]}set(e,t,i,r,s,a){const o=this.planes;return o[0].copy(e),o[1].copy(t),o[2].copy(i),o[3].copy(r),o[4].copy(s),o[5].copy(a),this}copy(e){const t=this.planes;for(let i=0;i<6;i++)t[i].copy(e.planes[i]);return this}setFromProjectionMatrix(e,t=Ui,i=!1){const r=this.planes,s=e.elements,a=s[0],o=s[1],l=s[2],c=s[3],u=s[4],f=s[5],h=s[6],d=s[7],g=s[8],x=s[9],m=s[10],v=s[11],M=s[12],w=s[13],S=s[14],R=s[15];if(r[0].setComponents(c-a,d-u,v-g,R-M).normalize(),r[1].setComponents(c+a,d+u,v+g,R+M).normalize(),r[2].setComponents(c+o,d+f,v+x,R+w).normalize(),r[3].setComponents(c-o,d-f,v-x,R-w).normalize(),i)r[4].setComponents(l,h,m,S).normalize(),r[5].setComponents(c-l,d-h,v-m,R-S).normalize();else if(r[4].setComponents(c-l,d-h,v-m,R-S).normalize(),t===Ui)r[5].setComponents(c+l,d+h,v+m,R+S).normalize();else if(t===vo)r[5].setComponents(l,h,m,S).normalize();else throw new Error("THREE.Frustum.setFromProjectionMatrix(): Invalid coordinate system: "+t);return this}intersectsObject(e){if(e.boundingSphere!==void 0)e.boundingSphere===null&&e.computeBoundingSphere(),ls.copy(e.boundingSphere).applyMatrix4(e.matrixWorld);else{const t=e.geometry;t.boundingSphere===null&&t.computeBoundingSphere(),ls.copy(t.boundingSphere).applyMatrix4(e.matrixWorld)}return this.intersectsSphere(ls)}intersectsSprite(e){ls.center.set(0,0,0);const t=XM.distanceTo(e.center);return ls.radius=.7071067811865476+t,ls.applyMatrix4(e.matrixWorld),this.intersectsSphere(ls)}intersectsSphere(e){const t=this.planes,i=e.center,r=-e.radius;for(let s=0;s<6;s++)if(t[s].distanceToPoint(i)<r)return!1;return!0}intersectsBox(e){const t=this.planes;for(let i=0;i<6;i++){const r=t[i];if(al.x=r.normal.x>0?e.max.x:e.min.x,al.y=r.normal.y>0?e.max.y:e.min.y,al.z=r.normal.z>0?e.max.z:e.min.z,r.distanceToPoint(al)<0)return!1}return!0}containsPoint(e){const t=this.planes;for(let i=0;i<6;i++)if(t[i].distanceToPoint(e)<0)return!1;return!0}clone(){return new this.constructor().copy(this)}}const ud=new Ft;class Yf{constructor(){this.coordinateSystem=Ui,this._frustums=[],this._count=0}setFromArrayCamera(e){const t=e.cameras,i=this._frustums;for(let r=0;r<t.length;r++){const s=t[r];ud.multiplyMatrices(s.projectionMatrix,s.matrixWorldInverse),i[r]===void 0&&(i[r]=new go),i[r].setFromProjectionMatrix(ud,s.coordinateSystem,s.reversedDepth)}return this._count=t.length,this}getFrustum(e){return this._frustums[e]}intersectsObject(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsObject(e))return!0;return!1}intersectsSprite(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsSprite(e))return!0;return!1}intersectsSphere(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsSphere(e))return!0;return!1}intersectsBox(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsBox(e))return!0;return!1}containsPoint(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].containsPoint(e))return!0;return!1}copy(e){this.coordinateSystem=e.coordinateSystem;const t=this._frustums,i=e._frustums;for(let r=0;r<e._count;r++)t[r]===void 0&&(t[r]=new go),t[r].copy(i[r]);return this._count=e._count,this}clone(){return new Yf().copy(this)}}class Hm extends Qr{constructor(e){super(),this.isPointsMaterial=!0,this.type="PointsMaterial",this.color=new bt(16777215),this.map=null,this.alphaMap=null,this.size=1,this.sizeAttenuation=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.size=e.size,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}}const fd=new Ft,rf=new Bm,ol=new Ta,ll=new K;class qM extends cn{constructor(e=new Ln,t=new Hm){super(),this.isPoints=!0,this.type="Points",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0?this.morphTargetInfluences=e.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,e.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}intersectsFrustum(e){return e.intersectsObject(this)}raycast(e,t){const i=this.geometry,r=this.matrixWorld,s=e.params.Points.threshold,a=i.drawRange;if(i.boundingSphere===null&&i.computeBoundingSphere(),ol.copy(i.boundingSphere),ol.applyMatrix4(r),ol.radius+=s,e.ray.intersectsSphere(ol)===!1)return;fd.copy(r).invert(),rf.copy(e.ray).applyMatrix4(fd);const o=s/r.getMaxScaleOnAxis(),l=o*o,c=i.index,f=i.attributes.position;if(c!==null){const h=Math.max(0,a.start),d=Math.min(c.count,a.start+a.count);for(let g=h,x=d;g<x;g++){const m=c.getX(g);ll.fromBufferAttribute(f,m),hd(ll,m,l,r,e,t,this)}}else{const h=Math.max(0,a.start),d=Math.min(f.count,a.start+a.count);for(let g=h,x=d;g<x;g++)ll.fromBufferAttribute(f,g),hd(ll,g,l,r,e,t,this)}}updateMorphTargets(){const t=this.geometry.morphAttributes,i=Object.keys(t);if(i.length>0){const r=t[i[0]];if(r!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let s=0,a=r.length;s<a;s++){const o=r[s].name||String(s);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=s}}}}}function hd(n,e,t,i,r,s,a){const o=rf.distanceSqToPoint(n);if(o<t){const l=new K;rf.closestPointToPoint(n,l),l.applyMatrix4(i);const c=r.ray.origin.distanceTo(l);if(c<r.near||c>r.far)return;s.push({distance:c,distanceToRay:Math.sqrt(o),point:l,index:e,face:null,faceIndex:null,barycoord:null,object:a})}}class Vm extends Pn{constructor(e=[],t=Jr,i,r,s,a,o,l,c,u){super(e,t,i,r,s,a,o,l,c,u),this.isCubeTexture=!0,this.flipY=!1}get images(){return this.image}set images(e){this.image=e}}class Zf extends Pn{constructor(e,t,i,r,s,a,o,l,c){super(e,t,i,r,s,a,o,l,c),this.isCanvasTexture=!0,this.needsUpdate=!0}}class ha extends Pn{constructor(e,t,i=er,r,s,a,o=Qt,l=Qt,c,u=wr,f=1){if(u!==wr&&u!==dr)throw new Error("THREE.DepthTexture: format must be either THREE.DepthFormat or THREE.DepthStencilFormat");const h={width:e,height:t,depth:f};super(h,r,s,a,o,l,u,i,c),this.isDepthTexture=!0,this.flipY=!1,this.generateMipmaps=!1,this.compareFunction=null}copy(e){return super.copy(e),this.source=new qf(Object.assign({},e.image)),this.compareFunction=e.compareFunction,this}toJSON(e){const t=super.toJSON(e);return t.compareFunction=this.compareFunction,t}}class Wm extends ha{constructor(e,t=er,i=Jr,r,s,a=Qt,o=Qt,l,c=wr){const u={width:e,height:e,depth:1},f=[u,u,u,u,u,u];super(e,e,t,i,r,s,a,o,l,c),this.image=f,this.isCubeDepthTexture=!0,this.isCubeTexture=!0}get images(){return this.image}set images(e){this.image=e}}class Xm extends Pn{constructor(e=null){super(),this.sourceTexture=e,this.isExternalTexture=!0}copy(e){return super.copy(e),this.sourceTexture=e.sourceTexture,this}}class Fn extends Ln{constructor(e=1,t=1,i=1,r=1,s=1,a=1){super(),this.type="BoxGeometry",this.parameters={width:e,height:t,depth:i,widthSegments:r,heightSegments:s,depthSegments:a};const o=this;r=Math.floor(r),s=Math.floor(s),a=Math.floor(a);const l=[],c=[],u=[],f=[];let h=0,d=0;g("z","y","x",-1,-1,i,t,e,a,s,0),g("z","y","x",1,-1,i,t,-e,a,s,1),g("x","z","y",1,1,e,i,t,r,a,2),g("x","z","y",1,-1,e,i,-t,r,a,3),g("x","y","z",1,-1,e,t,i,r,s,4),g("x","y","z",-1,-1,e,t,-i,r,s,5),this.setIndex(l),this.setAttribute("position",new Ht(c,3)),this.setAttribute("normal",new Ht(u,3)),this.setAttribute("uv",new Ht(f,2));function g(x,m,v,M,w,S,R,T,_,b,F){const C=S/_,I=R/b,U=S/2,D=R/2,O=T/2,k=_+1,ne=b+1;let H=0,fe=0;const $=new K;for(let ae=0;ae<ne;ae++){const we=ae*I-D;for(let ce=0;ce<k;ce++){const ve=ce*C-U;$[x]=ve*M,$[m]=we*w,$[v]=O,c.push($.x,$.y,$.z),$[x]=0,$[m]=0,$[v]=T>0?1:-1,u.push($.x,$.y,$.z),f.push(ce/_),f.push(1-ae/b),H+=1}}for(let ae=0;ae<b;ae++)for(let we=0;we<_;we++){const ce=h+we+k*ae,ve=h+we+k*(ae+1),q=h+(we+1)+k*(ae+1),ue=h+(we+1)+k*ae;l.push(ce,ve,ue),l.push(ve,q,ue),fe+=6}o.addGroup(d,fe,F),d+=fe,h+=H}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new Fn(e.width,e.height,e.depth,e.widthSegments,e.heightSegments,e.depthSegments)}}class Jf extends Ln{constructor(e=1,t=32,i=0,r=Math.PI*2){super(),this.type="CircleGeometry",this.parameters={radius:e,segments:t,thetaStart:i,thetaLength:r},t=Math.max(3,t);const s=[],a=[],o=[],l=[],c=new K,u=new ke;a.push(0,0,0),o.push(0,0,1),l.push(.5,.5);for(let f=0,h=3;f<=t;f++,h+=3){const d=i+f/t*r;c.x=e*Math.cos(d),c.y=e*Math.sin(d),a.push(c.x,c.y,c.z),o.push(0,0,1),u.x=(a[h]/e+1)/2,u.y=(a[h+1]/e+1)/2,l.push(u.x,u.y)}for(let f=1;f<=t;f++)s.push(f,f+1,0);this.setIndex(s),this.setAttribute("position",new Ht(a,3)),this.setAttribute("normal",new Ht(o,3)),this.setAttribute("uv",new Ht(l,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new Jf(e.radius,e.segments,e.thetaStart,e.thetaLength)}}class Tn extends Ln{constructor(e=1,t=1,i=1,r=32,s=1,a=!1,o=0,l=Math.PI*2){super(),this.type="CylinderGeometry",this.parameters={radiusTop:e,radiusBottom:t,height:i,radialSegments:r,heightSegments:s,openEnded:a,thetaStart:o,thetaLength:l};const c=this;r=Math.floor(r),s=Math.floor(s);const u=[],f=[],h=[],d=[];let g=0;const x=[],m=i/2;let v=0;M(),a===!1&&(e>0&&w(!0),t>0&&w(!1)),this.setIndex(u),this.setAttribute("position",new Ht(f,3)),this.setAttribute("normal",new Ht(h,3)),this.setAttribute("uv",new Ht(d,2));function M(){const S=new K,R=new K;let T=0;const _=(t-e)/i;for(let b=0;b<=s;b++){const F=[],C=b/s,I=C*(t-e)+e;for(let U=0;U<=r;U++){const D=U/r,O=D*l+o,k=Math.sin(O),ne=Math.cos(O);R.x=I*k,R.y=-C*i+m,R.z=I*ne,f.push(R.x,R.y,R.z),S.set(k,_,ne).normalize(),h.push(S.x,S.y,S.z),d.push(D,1-C),F.push(g++)}x.push(F)}for(let b=0;b<r;b++)for(let F=0;F<s;F++){const C=x[F][b],I=x[F+1][b],U=x[F+1][b+1],D=x[F][b+1];(e>0||F!==0)&&(u.push(C,I,D),T+=3),(t>0||F!==s-1)&&(u.push(I,U,D),T+=3)}c.addGroup(v,T,0),v+=T}function w(S){const R=g,T=new ke,_=new K;let b=0;const F=S===!0?e:t,C=S===!0?1:-1;for(let U=1;U<=r;U++)f.push(0,m*C,0),h.push(0,C,0),d.push(.5,.5),g++;const I=g;for(let U=0;U<=r;U++){const O=U/r*l+o,k=Math.cos(O),ne=Math.sin(O);_.x=F*ne,_.y=m*C,_.z=F*k,f.push(_.x,_.y,_.z),h.push(0,C,0),T.x=k*.5+.5,T.y=ne*.5*C+.5,d.push(T.x,T.y),g++}for(let U=0;U<r;U++){const D=R+U,O=I+U;S===!0?u.push(O,O+1,D):u.push(O+1,O,D),b+=3}c.addGroup(v,b,S===!0?1:2),v+=b}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new Tn(e.radiusTop,e.radiusBottom,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}}class ir{constructor(){this.type="Curve",this.arcLengthDivisions=200,this.needsUpdate=!1,this.cacheArcLengths=null}getPoint(){pt("Curve: .getPoint() not implemented.")}getPointAt(e,t){const i=this.getUtoTmapping(e);return this.getPoint(i,t)}getPoints(e=5){const t=[];for(let i=0;i<=e;i++)t.push(this.getPoint(i/e));return t}getSpacedPoints(e=5){const t=[];for(let i=0;i<=e;i++)t.push(this.getPointAt(i/e));return t}getLength(){const e=this.getLengths();return e[e.length-1]}getLengths(e=this.arcLengthDivisions){if(this.cacheArcLengths&&this.cacheArcLengths.length===e+1&&!this.needsUpdate)return this.cacheArcLengths;this.needsUpdate=!1;const t=[];let i,r=this.getPoint(0),s=0;t.push(0);for(let a=1;a<=e;a++)i=this.getPoint(a/e),s+=i.distanceTo(r),t.push(s),r=i;return this.cacheArcLengths=t,t}updateArcLengths(){this.needsUpdate=!0,this.getLengths()}getUtoTmapping(e,t=null){const i=this.getLengths();let r=0;const s=i.length;let a;t?a=t:a=e*i[s-1];let o=0,l=s-1,c;for(;o<=l;)if(r=Math.floor(o+(l-o)/2),c=i[r]-a,c<0)o=r+1;else if(c>0)l=r-1;else{l=r;break}if(r=l,i[r]===a)return r/(s-1);const u=i[r],h=i[r+1]-u,d=(a-u)/h;return(r+d)/(s-1)}getTangent(e,t){let r=e-1e-4,s=e+1e-4;r<0&&(r=0),s>1&&(s=1);const a=this.getPoint(r),o=this.getPoint(s),l=t||(a.isVector2?new ke:new K);return l.copy(o).sub(a).normalize(),l}getTangentAt(e,t){const i=this.getUtoTmapping(e);return this.getTangent(i,t)}computeFrenetFrames(e,t=!1){const i=new K,r=[],s=[],a=[],o=new K,l=new Ft;for(let d=0;d<=e;d++){const g=d/e;r[d]=this.getTangentAt(g,new K)}s[0]=new K,a[0]=new K;let c=Number.MAX_VALUE;const u=Math.abs(r[0].x),f=Math.abs(r[0].y),h=Math.abs(r[0].z);u<=c&&(c=u,i.set(1,0,0)),f<=c&&(c=f,i.set(0,1,0)),h<=c&&i.set(0,0,1),o.crossVectors(r[0],i).normalize(),s[0].crossVectors(r[0],o),a[0].crossVectors(r[0],s[0]);for(let d=1;d<=e;d++){if(s[d]=s[d-1].clone(),a[d]=a[d-1].clone(),o.crossVectors(r[d-1],r[d]),o.length()>Number.EPSILON){o.normalize();const g=Math.acos(yt(r[d-1].dot(r[d]),-1,1));s[d].applyMatrix4(l.makeRotationAxis(o,g))}a[d].crossVectors(r[d],s[d])}if(t===!0){let d=Math.acos(yt(s[0].dot(s[e]),-1,1));d/=e,r[0].dot(o.crossVectors(s[0],s[e]))>0&&(d=-d);for(let g=1;g<=e;g++)s[g].applyMatrix4(l.makeRotationAxis(r[g],d*g)),a[g].crossVectors(r[g],s[g])}return{tangents:r,normals:s,binormals:a}}clone(){return new this.constructor().copy(this)}copy(e){return this.arcLengthDivisions=e.arcLengthDivisions,this.cacheArcLengths=null,this}toJSON(){const e={metadata:{version:4.7,type:"Curve",generator:"Curve.toJSON"}};return e.arcLengthDivisions=this.arcLengthDivisions,e.type=this.type,e}fromJSON(e){return this.arcLengthDivisions=e.arcLengthDivisions,this.cacheArcLengths=null,this}}class Kf extends ir{constructor(e=0,t=0,i=1,r=1,s=0,a=Math.PI*2,o=!1,l=0){super(),this.isEllipseCurve=!0,this.type="EllipseCurve",this.aX=e,this.aY=t,this.xRadius=i,this.yRadius=r,this.aStartAngle=s,this.aEndAngle=a,this.aClockwise=o,this.aRotation=l}getPoint(e,t=new ke){const i=t,r=Math.PI*2;let s=this.aEndAngle-this.aStartAngle;const a=Math.abs(s)<Number.EPSILON;for(;s<0;)s+=r;for(;s>r;)s-=r;s<Number.EPSILON&&(a?s=0:s=r),this.aClockwise===!0&&!a&&(s===r?s=-r:s=s-r);const o=this.aStartAngle+e*s;let l=this.aX+this.xRadius*Math.cos(o),c=this.aY+this.yRadius*Math.sin(o);if(this.aRotation!==0){const u=Math.cos(this.aRotation),f=Math.sin(this.aRotation),h=l-this.aX,d=c-this.aY;l=h*u-d*f+this.aX,c=h*f+d*u+this.aY}return i.set(l,c)}copy(e){return super.copy(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}toJSON(){const e=super.toJSON();return e.aX=this.aX,e.aY=this.aY,e.xRadius=this.xRadius,e.yRadius=this.yRadius,e.aStartAngle=this.aStartAngle,e.aEndAngle=this.aEndAngle,e.aClockwise=this.aClockwise,e.aRotation=this.aRotation,e}fromJSON(e){return super.fromJSON(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}}class YM extends Kf{constructor(e,t,i,r,s,a){super(e,t,i,i,r,s,a),this.isArcCurve=!0,this.type="ArcCurve"}}function $f(){let n=0,e=0,t=0,i=0;function r(s,a,o,l){n=s,e=o,t=-3*s+3*a-2*o-l,i=2*s-2*a+o+l}return{initCatmullRom:function(s,a,o,l,c){r(a,o,c*(o-s),c*(l-a))},initNonuniformCatmullRom:function(s,a,o,l,c,u,f){let h=(a-s)/c-(o-s)/(c+u)+(o-a)/u,d=(o-a)/u-(l-a)/(u+f)+(l-o)/f;h*=u,d*=u,r(a,o,h,d)},calc:function(s){const a=s*s,o=a*s;return n+e*s+t*a+i*o}}}const dd=new K,pd=new K,Wc=new $f,Xc=new $f,qc=new $f;class ZM extends ir{constructor(e=[],t=!1,i="centripetal",r=.5){super(),this.isCatmullRomCurve3=!0,this.type="CatmullRomCurve3",this.points=e,this.closed=t,this.curveType=i,this.tension=r}getPoint(e,t=new K){const i=t,r=this.points,s=r.length,a=(s-(this.closed?0:1))*e;let o=Math.floor(a),l=a-o;this.closed?o+=o>0?0:(Math.floor(Math.abs(o)/s)+1)*s:l===0&&o===s-1&&(o=s-2,l=1);let c,u;this.closed||o>0?c=r[(o-1)%s]:(pd.subVectors(r[0],r[1]).add(r[0]),c=pd);const f=r[o%s],h=r[(o+1)%s];if(this.closed||o+2<s?u=r[(o+2)%s]:(dd.subVectors(r[s-1],r[s-2]).add(r[s-1]),u=dd),this.curveType==="centripetal"||this.curveType==="chordal"){const d=this.curveType==="chordal"?.5:.25;let g=Math.pow(c.distanceToSquared(f),d),x=Math.pow(f.distanceToSquared(h),d),m=Math.pow(h.distanceToSquared(u),d);x<1e-4&&(x=1),g<1e-4&&(g=x),m<1e-4&&(m=x),Wc.initNonuniformCatmullRom(c.x,f.x,h.x,u.x,g,x,m),Xc.initNonuniformCatmullRom(c.y,f.y,h.y,u.y,g,x,m),qc.initNonuniformCatmullRom(c.z,f.z,h.z,u.z,g,x,m)}else this.curveType==="catmullrom"&&(Wc.initCatmullRom(c.x,f.x,h.x,u.x,this.tension),Xc.initCatmullRom(c.y,f.y,h.y,u.y,this.tension),qc.initCatmullRom(c.z,f.z,h.z,u.z,this.tension));return i.set(Wc.calc(l),Xc.calc(l),qc.calc(l)),i}copy(e){super.copy(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(r.clone())}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}toJSON(){const e=super.toJSON();e.points=[];for(let t=0,i=this.points.length;t<i;t++){const r=this.points[t];e.points.push(r.toArray())}return e.closed=this.closed,e.curveType=this.curveType,e.tension=this.tension,e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(new K().fromArray(r))}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}}function md(n,e,t,i,r){const s=(i-e)*.5,a=(r-t)*.5,o=n*n,l=n*o;return(2*t-2*i+s+a)*l+(-3*t+3*i-2*s-a)*o+s*n+t}function JM(n,e){const t=1-n;return t*t*e}function KM(n,e){return 2*(1-n)*n*e}function $M(n,e){return n*n*e}function to(n,e,t,i){return JM(n,e)+KM(n,t)+$M(n,i)}function QM(n,e){const t=1-n;return t*t*t*e}function jM(n,e){const t=1-n;return 3*t*t*n*e}function e1(n,e){return 3*(1-n)*n*n*e}function t1(n,e){return n*n*n*e}function no(n,e,t,i,r){return QM(n,e)+jM(n,t)+e1(n,i)+t1(n,r)}class qm extends ir{constructor(e=new ke,t=new ke,i=new ke,r=new ke){super(),this.isCubicBezierCurve=!0,this.type="CubicBezierCurve",this.v0=e,this.v1=t,this.v2=i,this.v3=r}getPoint(e,t=new ke){const i=t,r=this.v0,s=this.v1,a=this.v2,o=this.v3;return i.set(no(e,r.x,s.x,a.x,o.x),no(e,r.y,s.y,a.y,o.y)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}}class n1 extends ir{constructor(e=new K,t=new K,i=new K,r=new K){super(),this.isCubicBezierCurve3=!0,this.type="CubicBezierCurve3",this.v0=e,this.v1=t,this.v2=i,this.v3=r}getPoint(e,t=new K){const i=t,r=this.v0,s=this.v1,a=this.v2,o=this.v3;return i.set(no(e,r.x,s.x,a.x,o.x),no(e,r.y,s.y,a.y,o.y),no(e,r.z,s.z,a.z,o.z)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}}class Ym extends ir{constructor(e=new ke,t=new ke){super(),this.isLineCurve=!0,this.type="LineCurve",this.v1=e,this.v2=t}getPoint(e,t=new ke){const i=t;return e===1?i.copy(this.v2):(i.copy(this.v2).sub(this.v1),i.multiplyScalar(e).add(this.v1)),i}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new ke){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class i1 extends ir{constructor(e=new K,t=new K){super(),this.isLineCurve3=!0,this.type="LineCurve3",this.v1=e,this.v2=t}getPoint(e,t=new K){const i=t;return e===1?i.copy(this.v2):(i.copy(this.v2).sub(this.v1),i.multiplyScalar(e).add(this.v1)),i}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new K){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class Zm extends ir{constructor(e=new ke,t=new ke,i=new ke){super(),this.isQuadraticBezierCurve=!0,this.type="QuadraticBezierCurve",this.v0=e,this.v1=t,this.v2=i}getPoint(e,t=new ke){const i=t,r=this.v0,s=this.v1,a=this.v2;return i.set(to(e,r.x,s.x,a.x),to(e,r.y,s.y,a.y)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class r1 extends ir{constructor(e=new K,t=new K,i=new K){super(),this.isQuadraticBezierCurve3=!0,this.type="QuadraticBezierCurve3",this.v0=e,this.v1=t,this.v2=i}getPoint(e,t=new K){const i=t,r=this.v0,s=this.v1,a=this.v2;return i.set(to(e,r.x,s.x,a.x),to(e,r.y,s.y,a.y),to(e,r.z,s.z,a.z)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class Jm extends ir{constructor(e=[]){super(),this.isSplineCurve=!0,this.type="SplineCurve",this.points=e}getPoint(e,t=new ke){const i=t,r=this.points,s=(r.length-1)*e,a=Math.floor(s),o=s-a,l=r[a===0?a:a-1],c=r[a],u=r[a>r.length-2?r.length-1:a+1],f=r[a>r.length-3?r.length-1:a+2];return i.set(md(o,l.x,c.x,u.x,f.x),md(o,l.y,c.y,u.y,f.y)),i}copy(e){super.copy(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(r.clone())}return this}toJSON(){const e=super.toJSON();e.points=[];for(let t=0,i=this.points.length;t<i;t++){const r=this.points[t];e.points.push(r.toArray())}return e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(new ke().fromArray(r))}return this}}var sf=Object.freeze({__proto__:null,ArcCurve:YM,CatmullRomCurve3:ZM,CubicBezierCurve:qm,CubicBezierCurve3:n1,EllipseCurve:Kf,LineCurve:Ym,LineCurve3:i1,QuadraticBezierCurve:Zm,QuadraticBezierCurve3:r1,SplineCurve:Jm});class s1 extends ir{constructor(){super(),this.type="CurvePath",this.curves=[],this.autoClose=!1,this.cacheLengths=null}add(e){this.curves.push(e)}closePath(){const e=this.curves[0].getPoint(0),t=this.curves[this.curves.length-1].getPoint(1);if(!e.equals(t)){const i=e.isVector2===!0?"LineCurve":"LineCurve3";this.curves.push(new sf[i](t,e))}return this}getPoint(e,t){const i=e*this.getLength(),r=this.getCurveLengths();let s=0;for(;s<r.length;){if(r[s]>=i){const a=r[s]-i,o=this.curves[s],l=o.getLength(),c=l===0?0:1-a/l;return o.getPointAt(c,t)}s++}return null}getLength(){const e=this.getCurveLengths();return e[e.length-1]}updateArcLengths(){this.needsUpdate=!0,this.cacheLengths=null,this.getCurveLengths()}getCurveLengths(){if(this.cacheLengths&&this.cacheLengths.length===this.curves.length)return this.cacheLengths;const e=[];let t=0;for(let i=0,r=this.curves.length;i<r;i++)t+=this.curves[i].getLength(),e.push(t);return this.cacheLengths=e,e}getSpacedPoints(e=40){const t=[];for(let i=0;i<=e;i++)t.push(this.getPoint(i/e));return this.autoClose&&t.push(t[0]),t}getPoints(e=12){const t=[];let i;for(let r=0,s=this.curves;r<s.length;r++){const a=s[r],o=a.isEllipseCurve?e*2:a.isLineCurve||a.isLineCurve3?1:a.isSplineCurve?e*a.points.length:e,l=a.getPoints(o);for(let c=0;c<l.length;c++){const u=l[c];i&&i.equals(u)||(t.push(u),i=u)}}return this.autoClose&&t.length>1&&!t[t.length-1].equals(t[0])&&t.push(t[0]),t}copy(e){super.copy(e),this.curves=[];for(let t=0,i=e.curves.length;t<i;t++){const r=e.curves[t];this.curves.push(r.clone())}return this.autoClose=e.autoClose,this.cacheLengths=null,this}toJSON(){const e=super.toJSON();e.autoClose=this.autoClose,e.curves=[];for(let t=0,i=this.curves.length;t<i;t++){const r=this.curves[t];e.curves.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.autoClose=e.autoClose,this.curves=[];for(let t=0,i=e.curves.length;t<i;t++){const r=e.curves[t];this.curves.push(new sf[r.type]().fromJSON(r))}return this.cacheLengths=null,this}}class vd extends s1{constructor(e){super(),this.type="Path",this.currentPoint=new ke,e&&this.setFromPoints(e)}setFromPoints(e){this.moveTo(e[0].x,e[0].y);for(let t=1,i=e.length;t<i;t++)this.lineTo(e[t].x,e[t].y);return this}moveTo(e,t){return this.currentPoint.set(e,t),this}lineTo(e,t){const i=new Ym(this.currentPoint.clone(),new ke(e,t));return this.curves.push(i),this.currentPoint.set(e,t),this}quadraticCurveTo(e,t,i,r){const s=new Zm(this.currentPoint.clone(),new ke(e,t),new ke(i,r));return this.curves.push(s),this.currentPoint.set(i,r),this}bezierCurveTo(e,t,i,r,s,a){const o=new qm(this.currentPoint.clone(),new ke(e,t),new ke(i,r),new ke(s,a));return this.curves.push(o),this.currentPoint.set(s,a),this}splineThru(e){const t=[this.currentPoint.clone()].concat(e),i=new Jm(t);return this.curves.push(i),this.currentPoint.copy(e[e.length-1]),this}arc(e,t,i,r,s,a){const o=this.currentPoint.x,l=this.currentPoint.y;return this.absarc(e+o,t+l,i,r,s,a),this}absarc(e,t,i,r,s,a){return this.absellipse(e,t,i,i,r,s,a),this}ellipse(e,t,i,r,s,a,o,l){const c=this.currentPoint.x,u=this.currentPoint.y;return this.absellipse(e+c,t+u,i,r,s,a,o,l),this}absellipse(e,t,i,r,s,a,o,l){const c=new Kf(e,t,i,r,s,a,o,l);if(this.curves.length>0){const f=c.getPoint(0);f.equals(this.currentPoint)||this.lineTo(f.x,f.y)}this.curves.push(c);const u=c.getPoint(1);return this.currentPoint.copy(u),this}copy(e){return super.copy(e),this.currentPoint.copy(e.currentPoint),this}toJSON(){const e=super.toJSON();return e.currentPoint=this.currentPoint.toArray(),e}fromJSON(e){return super.fromJSON(e),this.currentPoint.fromArray(e.currentPoint),this}}class af extends vd{constructor(e){super(e),this.uuid=Kr(),this.type="Shape",this.holes=[]}getPointsHoles(e){const t=[];for(let i=0,r=this.holes.length;i<r;i++)t[i]=this.holes[i].getPoints(e);return t}extractPoints(e){return{shape:this.getPoints(e),holes:this.getPointsHoles(e)}}copy(e){super.copy(e),this.holes=[];for(let t=0,i=e.holes.length;t<i;t++){const r=e.holes[t];this.holes.push(r.clone())}return this}toJSON(){const e=super.toJSON();e.uuid=this.uuid,e.holes=[];for(let t=0,i=this.holes.length;t<i;t++){const r=this.holes[t];e.holes.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.uuid=e.uuid,this.holes=[];for(let t=0,i=e.holes.length;t<i;t++){const r=e.holes[t];this.holes.push(new vd().fromJSON(r))}return this}}function a1(n,e,t=2){const i=e&&e.length,r=i?e[0]*t:n.length;let s=Km(n,0,r,t,!0);const a=[];if(!s||s.next===s.prev)return a;let o,l,c;if(i&&(s=f1(n,e,s,t)),n.length>80*t){o=n[0],l=n[1];let u=o,f=l;for(let h=t;h<r;h+=t){const d=n[h],g=n[h+1];d<o&&(o=d),g<l&&(l=g),d>u&&(u=d),g>f&&(f=g)}c=Math.max(u-o,f-l),c=c!==0?32767/c:0}return _o(s,a,t,o,l,c,0),a}function Km(n,e,t,i,r){let s;if(r===y1(n,e,t,i)>0)for(let a=e;a<t;a+=i)s=gd(a/i|0,n[a],n[a+1],s);else for(let a=t-i;a>=e;a-=i)s=gd(a/i|0,n[a],n[a+1],s);return s&&da(s,s.next)&&(Mo(s),s=s.next),s}function Es(n,e){if(!n)return n;e||(e=n);let t=n,i;do if(i=!1,!t.steiner&&(da(t,t.next)||Jt(t.prev,t,t.next)===0)){if(Mo(t),t=e=t.prev,t===t.next)break;i=!0}else t=t.next;while(i||t!==e);return e}function _o(n,e,t,i,r,s,a){if(!n)return;!a&&s&&v1(n,i,r,s);let o=n;for(;n.prev!==n.next;){const l=n.prev,c=n.next;if(s?l1(n,i,r,s):o1(n)){e.push(l.i,n.i,c.i),Mo(n),n=c.next,o=c.next;continue}if(n=c,n===o){a?a===1?(n=c1(Es(n),e),_o(n,e,t,i,r,s,2)):a===2&&u1(n,e,t,i,r,s):_o(Es(n),e,t,i,r,s,1);break}}}function o1(n){const e=n.prev,t=n,i=n.next;if(Jt(e,t,i)>=0)return!1;const r=e.x,s=t.x,a=i.x,o=e.y,l=t.y,c=i.y,u=Math.min(r,s,a),f=Math.min(o,l,c),h=Math.max(r,s,a),d=Math.max(o,l,c);let g=i.next;for(;g!==e;){if(g.x>=u&&g.x<=h&&g.y>=f&&g.y<=d&&Ka(r,o,s,l,a,c,g.x,g.y)&&Jt(g.prev,g,g.next)>=0)return!1;g=g.next}return!0}function l1(n,e,t,i){const r=n.prev,s=n,a=n.next;if(Jt(r,s,a)>=0)return!1;const o=r.x,l=s.x,c=a.x,u=r.y,f=s.y,h=a.y,d=Math.min(o,l,c),g=Math.min(u,f,h),x=Math.max(o,l,c),m=Math.max(u,f,h),v=of(d,g,e,t,i),M=of(x,m,e,t,i);let w=n.prevZ,S=n.nextZ;for(;w&&w.z>=v&&S&&S.z<=M;){if(w.x>=d&&w.x<=x&&w.y>=g&&w.y<=m&&w!==r&&w!==a&&Ka(o,u,l,f,c,h,w.x,w.y)&&Jt(w.prev,w,w.next)>=0||(w=w.prevZ,S.x>=d&&S.x<=x&&S.y>=g&&S.y<=m&&S!==r&&S!==a&&Ka(o,u,l,f,c,h,S.x,S.y)&&Jt(S.prev,S,S.next)>=0))return!1;S=S.nextZ}for(;w&&w.z>=v;){if(w.x>=d&&w.x<=x&&w.y>=g&&w.y<=m&&w!==r&&w!==a&&Ka(o,u,l,f,c,h,w.x,w.y)&&Jt(w.prev,w,w.next)>=0)return!1;w=w.prevZ}for(;S&&S.z<=M;){if(S.x>=d&&S.x<=x&&S.y>=g&&S.y<=m&&S!==r&&S!==a&&Ka(o,u,l,f,c,h,S.x,S.y)&&Jt(S.prev,S,S.next)>=0)return!1;S=S.nextZ}return!0}function c1(n,e){let t=n;do{const i=t.prev,r=t.next.next;!da(i,r)&&Qm(i,t,t.next,r)&&xo(i,r)&&xo(r,i)&&(e.push(i.i,t.i,r.i),Mo(t),Mo(t.next),t=n=r),t=t.next}while(t!==n);return Es(t)}function u1(n,e,t,i,r,s){let a=n;do{let o=a.next.next;for(;o!==a.prev;){if(a.i!==o.i&&x1(a,o)){let l=jm(a,o);a=Es(a,a.next),l=Es(l,l.next),_o(a,e,t,i,r,s,0),_o(l,e,t,i,r,s,0);return}o=o.next}a=a.next}while(a!==n)}function f1(n,e,t,i){const r=[];for(let s=0,a=e.length;s<a;s++){const o=e[s]*i,l=s<a-1?e[s+1]*i:n.length,c=Km(n,o,l,i,!1);c===c.next&&(c.steiner=!0),r.push(_1(c))}r.sort(h1);for(let s=0;s<r.length;s++)t=d1(r[s],t);return t}function h1(n,e){let t=n.x-e.x;if(t===0&&(t=n.y-e.y,t===0)){const i=(n.next.y-n.y)/(n.next.x-n.x),r=(e.next.y-e.y)/(e.next.x-e.x);t=i-r}return t}function d1(n,e){const t=p1(n,e);if(!t)return e;const i=jm(t,n);return Es(i,i.next),Es(t,t.next)}function p1(n,e){let t=e;const i=n.x,r=n.y;let s=-1/0,a;if(da(n,t))return t;do{if(da(n,t.next))return t.next;if(r<=t.y&&r>=t.next.y&&t.next.y!==t.y){const f=t.x+(r-t.y)*(t.next.x-t.x)/(t.next.y-t.y);if(f<=i&&f>s&&(s=f,a=t.x<t.next.x?t:t.next,f===i))return a}t=t.next}while(t!==e);if(!a)return null;const o=a,l=a.x,c=a.y;let u=1/0;t=a;do{if(i>=t.x&&t.x>=l&&i!==t.x&&$m(r<c?i:s,r,l,c,r<c?s:i,r,t.x,t.y)){const f=Math.abs(r-t.y)/(i-t.x);xo(t,n)&&(f<u||f===u&&(t.x>a.x||t.x===a.x&&m1(a,t)))&&(a=t,u=f)}t=t.next}while(t!==o);return a}function m1(n,e){return Jt(n.prev,n,e.prev)<0&&Jt(e.next,n,n.next)<0}function v1(n,e,t,i){let r=n;do r.z===0&&(r.z=of(r.x,r.y,e,t,i)),r.prevZ=r.prev,r.nextZ=r.next,r=r.next;while(r!==n);r.prevZ.nextZ=null,r.prevZ=null,g1(r)}function g1(n){let e,t=1;do{let i=n,r;n=null;let s=null;for(e=0;i;){e++;let a=i,o=0;for(let c=0;c<t&&(o++,a=a.nextZ,!!a);c++);let l=t;for(;o>0||l>0&&a;)o!==0&&(l===0||!a||i.z<=a.z)?(r=i,i=i.nextZ,o--):(r=a,a=a.nextZ,l--),s?s.nextZ=r:n=r,r.prevZ=s,s=r;i=a}s.nextZ=null,t*=2}while(e>1);return n}function of(n,e,t,i,r){return n=(n-t)*r|0,e=(e-i)*r|0,n=(n|n<<8)&16711935,n=(n|n<<4)&252645135,n=(n|n<<2)&858993459,n=(n|n<<1)&1431655765,e=(e|e<<8)&16711935,e=(e|e<<4)&252645135,e=(e|e<<2)&858993459,e=(e|e<<1)&1431655765,n|e<<1}function _1(n){let e=n,t=n;do(e.x<t.x||e.x===t.x&&e.y<t.y)&&(t=e),e=e.next;while(e!==n);return t}function $m(n,e,t,i,r,s,a,o){return(r-a)*(e-o)>=(n-a)*(s-o)&&(n-a)*(i-o)>=(t-a)*(e-o)&&(t-a)*(s-o)>=(r-a)*(i-o)}function Ka(n,e,t,i,r,s,a,o){return!(n===a&&e===o)&&$m(n,e,t,i,r,s,a,o)}function x1(n,e){return n.next.i!==e.i&&n.prev.i!==e.i&&!M1(n,e)&&(xo(n,e)&&xo(e,n)&&S1(n,e)&&(Jt(n.prev,n,e.prev)||Jt(n,e.prev,e))||da(n,e)&&Jt(n.prev,n,n.next)>0&&Jt(e.prev,e,e.next)>0)}function Jt(n,e,t){return(e.y-n.y)*(t.x-e.x)-(e.x-n.x)*(t.y-e.y)}function da(n,e){return n.x===e.x&&n.y===e.y}function Qm(n,e,t,i){const r=ul(Jt(n,e,t)),s=ul(Jt(n,e,i)),a=ul(Jt(t,i,n)),o=ul(Jt(t,i,e));return!!(r!==s&&a!==o||r===0&&cl(n,t,e)||s===0&&cl(n,i,e)||a===0&&cl(t,n,i)||o===0&&cl(t,e,i))}function cl(n,e,t){return e.x<=Math.max(n.x,t.x)&&e.x>=Math.min(n.x,t.x)&&e.y<=Math.max(n.y,t.y)&&e.y>=Math.min(n.y,t.y)}function ul(n){return n>0?1:n<0?-1:0}function M1(n,e){let t=n;do{if(t.i!==n.i&&t.next.i!==n.i&&t.i!==e.i&&t.next.i!==e.i&&Qm(t,t.next,n,e))return!0;t=t.next}while(t!==n);return!1}function xo(n,e){return Jt(n.prev,n,n.next)<0?Jt(n,e,n.next)>=0&&Jt(n,n.prev,e)>=0:Jt(n,e,n.prev)<0||Jt(n,n.next,e)<0}function S1(n,e){let t=n,i=!1;const r=(n.x+e.x)/2,s=(n.y+e.y)/2;do t.y>s!=t.next.y>s&&t.next.y!==t.y&&r<(t.next.x-t.x)*(s-t.y)/(t.next.y-t.y)+t.x&&(i=!i),t=t.next;while(t!==n);return i}function jm(n,e){const t=lf(n.i,n.x,n.y),i=lf(e.i,e.x,e.y),r=n.next,s=e.prev;return n.next=e,e.prev=n,t.next=r,r.prev=t,i.next=t,t.prev=i,s.next=i,i.prev=s,i}function gd(n,e,t,i){const r=lf(n,e,t);return i?(r.next=i.next,r.prev=i,i.next.prev=r,i.next=r):(r.prev=r,r.next=r),r}function Mo(n){n.next.prev=n.prev,n.prev.next=n.next,n.prevZ&&(n.prevZ.nextZ=n.nextZ),n.nextZ&&(n.nextZ.prevZ=n.prevZ)}function lf(n,e,t){return{i:n,x:e,y:t,prev:null,next:null,z:0,prevZ:null,nextZ:null,steiner:!1}}function y1(n,e,t,i){let r=0;for(let s=e,a=t-i;s<t;s+=i)r+=(n[a]-n[s])*(n[s+1]+n[a+1]),a=s;return r}class b1{static triangulate(e,t,i=2){return a1(e,t,i)}}class Ks{static area(e){const t=e.length;let i=0;for(let r=t-1,s=0;s<t;r=s++)i+=e[r].x*e[s].y-e[s].x*e[r].y;return i*.5}static isClockWise(e){return Ks.area(e)<0}static triangulateShape(e,t){const i=[],r=[],s=[];_d(e),xd(i,e);let a=e.length;t.forEach(_d);for(let l=0;l<t.length;l++)r.push(a),a+=t[l].length,xd(i,t[l]);const o=b1.triangulate(i,r);for(let l=0;l<o.length;l+=3)s.push(o.slice(l,l+3));return s}}function _d(n){const e=n.length;e>2&&n[e-1].equals(n[0])&&n.pop()}function xd(n,e){for(let t=0;t<e.length;t++)n.push(e[t].x),n.push(e[t].y)}class Yl extends Ln{constructor(e=new af([new ke(.5,.5),new ke(-.5,.5),new ke(-.5,-.5),new ke(.5,-.5)]),t={}){super(),this.type="ExtrudeGeometry",this.parameters={shapes:e,options:t},e=Array.isArray(e)?e:[e];const i=this,r=[],s=[];for(let o=0,l=e.length;o<l;o++){const c=e[o];a(c)}this.setAttribute("position",new Ht(r,3)),this.setAttribute("uv",new Ht(s,2)),this.computeVertexNormals();function a(o){const l=[],c=t.curveSegments!==void 0?t.curveSegments:12,u=t.steps!==void 0?t.steps:1,f=t.depth!==void 0?t.depth:1;let h=t.bevelEnabled!==void 0?t.bevelEnabled:!0,d=t.bevelThickness!==void 0?t.bevelThickness:.2,g=t.bevelSize!==void 0?t.bevelSize:d-.1,x=t.bevelOffset!==void 0?t.bevelOffset:0,m=t.bevelSegments!==void 0?t.bevelSegments:3;const v=t.extrudePath,M=t.UVGenerator!==void 0?t.UVGenerator:w1;let w,S=!1,R,T,_,b;if(v){w=v.getSpacedPoints(u),S=!0,h=!1;const E=v.isCatmullRomCurve3?v.closed:!1;R=v.computeFrenetFrames(u,E),T=new K,_=new K,b=new K}h||(m=0,d=0,g=0,x=0);const F=o.extractPoints(c);let C=F.shape;const I=F.holes;!Ks.isClockWise(C)&&(C=C.reverse());for(let E=0,N=I.length;E<N;E++){const W=I[E];Ks.isClockWise(W)&&(I[E]=W.reverse())}function D(E){const W=10000000000000001e-36;let ie=E[0];for(let Z=1;Z<=E.length;Z++){const ge=Z%E.length,te=E[ge],_e=te.x-ie.x,le=te.y-ie.y,se=_e*_e+le*le,L=Math.max(Math.abs(te.x),Math.abs(te.y),Math.abs(ie.x),Math.abs(ie.y)),Fe=W*L*L;if(se<=Fe){E.splice(ge,1),Z--;continue}ie=te}}D(C),I.forEach(D);const O=I.length,k=C;for(let E=0;E<O;E++){const N=I[E];C=C.concat(N)}function ne(E,N,W){return N||Ct("ExtrudeGeometry: vec does not exist"),E.clone().addScaledVector(N,W)}const H=C.length;function fe(E,N,W){let ie,Z,ge;const te=E.x-N.x,_e=E.y-N.y,le=W.x-E.x,se=W.y-E.y,L=te*te+_e*_e,Fe=te*se-_e*le;if(Math.abs(Fe)>Number.EPSILON){const Pe=Math.sqrt(L),Ce=Math.sqrt(le*le+se*se),Me=N.x-_e/Pe,We=N.y+te/Pe,Le=W.x-se/Ce,Xe=W.y+le/Ce,P=((Le-Me)*se-(Xe-We)*le)/(te*se-_e*le);ie=Me+te*P-E.x,Z=We+_e*P-E.y;const y=ie*ie+Z*Z;if(y<=2)return new ke(ie,Z);ge=Math.sqrt(y/2)}else{let Pe=!1;te>Number.EPSILON?le>Number.EPSILON&&(Pe=!0):te<-Number.EPSILON?le<-Number.EPSILON&&(Pe=!0):Math.sign(_e)===Math.sign(se)&&(Pe=!0),Pe?(ie=-_e,Z=te,ge=Math.sqrt(L)):(ie=te,Z=_e,ge=Math.sqrt(L/2))}return new ke(ie/ge,Z/ge)}const $=[];for(let E=0,N=k.length,W=N-1,ie=E+1;E<N;E++,W++,ie++)W===N&&(W=0),ie===N&&(ie=0),$[E]=fe(k[E],k[W],k[ie]);const ae=[];let we,ce=$.concat();for(let E=0,N=O;E<N;E++){const W=I[E];we=[];for(let ie=0,Z=W.length,ge=Z-1,te=ie+1;ie<Z;ie++,ge++,te++)ge===Z&&(ge=0),te===Z&&(te=0),we[ie]=fe(W[ie],W[ge],W[te]);ae.push(we),ce=ce.concat(we)}let ve;if(m===0)ve=Ks.triangulateShape(k,I);else{const E=[],N=[];for(let W=0;W<m;W++){const ie=W/m,Z=d*Math.cos(ie*Math.PI/2),ge=g*Math.sin(ie*Math.PI/2)+x;for(let te=0,_e=k.length;te<_e;te++){const le=ne(k[te],$[te],ge);j(le.x,le.y,-Z),ie===0&&E.push(le)}for(let te=0,_e=O;te<_e;te++){const le=I[te];we=ae[te];const se=[];for(let L=0,Fe=le.length;L<Fe;L++){const Pe=ne(le[L],we[L],ge);j(Pe.x,Pe.y,-Z),ie===0&&se.push(Pe)}ie===0&&N.push(se)}}ve=Ks.triangulateShape(E,N)}const q=ve.length,ue=g+x;for(let E=0;E<H;E++){const N=h?ne(C[E],ce[E],ue):C[E];S?(_.copy(R.normals[0]).multiplyScalar(N.x),T.copy(R.binormals[0]).multiplyScalar(N.y),b.copy(w[0]).add(_).add(T),j(b.x,b.y,b.z)):j(N.x,N.y,0)}for(let E=1;E<=u;E++)for(let N=0;N<H;N++){const W=h?ne(C[N],ce[N],ue):C[N];S?(_.copy(R.normals[E]).multiplyScalar(W.x),T.copy(R.binormals[E]).multiplyScalar(W.y),b.copy(w[E]).add(_).add(T),j(b.x,b.y,b.z)):j(W.x,W.y,f/u*E)}for(let E=m-1;E>=0;E--){const N=E/m,W=d*Math.cos(N*Math.PI/2),ie=g*Math.sin(N*Math.PI/2)+x;for(let Z=0,ge=k.length;Z<ge;Z++){const te=ne(k[Z],$[Z],ie);j(te.x,te.y,f+W)}for(let Z=0,ge=I.length;Z<ge;Z++){const te=I[Z];we=ae[Z];for(let _e=0,le=te.length;_e<le;_e++){const se=ne(te[_e],we[_e],ie);S?j(se.x,se.y+w[u-1].y,w[u-1].x+W):j(se.x,se.y,f+W)}}}de(),Se();function de(){const E=r.length/3;if(h){let N=0,W=H*N;for(let ie=0;ie<q;ie++){const Z=ve[ie];V(Z[2]+W,Z[1]+W,Z[0]+W)}N=u+m*2,W=H*N;for(let ie=0;ie<q;ie++){const Z=ve[ie];V(Z[0]+W,Z[1]+W,Z[2]+W)}}else{for(let N=0;N<q;N++){const W=ve[N];V(W[2],W[1],W[0])}for(let N=0;N<q;N++){const W=ve[N];V(W[0]+H*u,W[1]+H*u,W[2]+H*u)}}i.addGroup(E,r.length/3-E,0)}function Se(){const E=r.length/3;let N=0;B(k,N),N+=k.length;for(let W=0,ie=I.length;W<ie;W++){const Z=I[W];B(Z,N),N+=Z.length}i.addGroup(E,r.length/3-E,1)}function B(E,N){let W=E.length;for(;--W>=0;){const ie=W;let Z=W-1;Z<0&&(Z=E.length-1);for(let ge=0,te=u+m*2;ge<te;ge++){const _e=H*ge,le=H*(ge+1),se=N+ie+_e,L=N+Z+_e,Fe=N+Z+le,Pe=N+ie+le;Q(se,L,Fe,Pe)}}}function j(E,N,W){l.push(E),l.push(N),l.push(W)}function V(E,N,W){G(E),G(N),G(W);const ie=r.length/3,Z=M.generateTopUV(i,r,ie-3,ie-2,ie-1);J(Z[0]),J(Z[1]),J(Z[2])}function Q(E,N,W,ie){G(E),G(N),G(ie),G(N),G(W),G(ie);const Z=r.length/3,ge=M.generateSideWallUV(i,r,Z-6,Z-3,Z-2,Z-1);J(ge[0]),J(ge[1]),J(ge[3]),J(ge[1]),J(ge[2]),J(ge[3])}function G(E){r.push(l[E*3+0]),r.push(l[E*3+1]),r.push(l[E*3+2])}function J(E){s.push(E.x),s.push(E.y)}}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){const e=super.toJSON(),t=this.parameters.shapes,i=this.parameters.options;return E1(t,i,e)}static fromJSON(e,t){const i=[];for(let s=0,a=e.shapes.length;s<a;s++){const o=t[e.shapes[s]];i.push(o)}const r=e.options.extrudePath;return r!==void 0&&(e.options.extrudePath=new sf[r.type]().fromJSON(r)),new Yl(i,e.options)}}const w1={generateTopUV:function(n,e,t,i,r){const s=e[t*3],a=e[t*3+1],o=e[i*3],l=e[i*3+1],c=e[r*3],u=e[r*3+1];return[new ke(s,a),new ke(o,l),new ke(c,u)]},generateSideWallUV:function(n,e,t,i,r,s){const a=e[t*3],o=e[t*3+1],l=e[t*3+2],c=e[i*3],u=e[i*3+1],f=e[i*3+2],h=e[r*3],d=e[r*3+1],g=e[r*3+2],x=e[s*3],m=e[s*3+1],v=e[s*3+2];return Math.abs(o-u)<Math.abs(a-c)?[new ke(a,1-l),new ke(c,1-f),new ke(h,1-g),new ke(x,1-v)]:[new ke(o,1-l),new ke(u,1-f),new ke(d,1-g),new ke(m,1-v)]}};function E1(n,e,t){if(t.shapes=[],Array.isArray(n))for(let i=0,r=n.length;i<r;i++){const s=n[i];t.shapes.push(s.uuid)}else t.shapes.push(n.uuid);return t.options=Object.assign({},e),e.extrudePath!==void 0&&(t.options.extrudePath=e.extrudePath.toJSON()),t}class gs extends Ln{constructor(e=1,t=1,i=1,r=1){super(),this.type="PlaneGeometry",this.parameters={width:e,height:t,widthSegments:i,heightSegments:r};const s=e/2,a=t/2,o=Math.floor(i),l=Math.floor(r),c=o+1,u=l+1,f=e/o,h=t/l,d=[],g=[],x=[],m=[];for(let v=0;v<u;v++){const M=v*h-a;for(let w=0;w<c;w++){const S=w*f-s;g.push(S,-M,0),x.push(0,0,1),m.push(w/o),m.push(1-v/l)}}for(let v=0;v<l;v++)for(let M=0;M<o;M++){const w=M+c*v,S=M+c*(v+1),R=M+1+c*(v+1),T=M+1+c*v;d.push(w,S,T),d.push(S,R,T)}this.setIndex(d),this.setAttribute("position",new Ht(g,3)),this.setAttribute("normal",new Ht(x,3)),this.setAttribute("uv",new Ht(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new gs(e.width,e.height,e.widthSegments,e.heightSegments)}}class ic extends Ln{constructor(e=.5,t=1,i=32,r=1,s=0,a=Math.PI*2){super(),this.type="RingGeometry",this.parameters={innerRadius:e,outerRadius:t,thetaSegments:i,phiSegments:r,thetaStart:s,thetaLength:a},i=Math.max(3,i),r=Math.max(1,r);const o=[],l=[],c=[],u=[];let f=e;const h=(t-e)/r,d=new K,g=new ke;for(let x=0;x<=r;x++){for(let m=0;m<=i;m++){const v=s+m/i*a;d.x=f*Math.cos(v),d.y=f*Math.sin(v),l.push(d.x,d.y,d.z),c.push(0,0,1),g.x=(d.x/t+1)/2,g.y=(d.y/t+1)/2,u.push(g.x,g.y)}f+=h}for(let x=0;x<r;x++){const m=x*(i+1);for(let v=0;v<i;v++){const M=v+m,w=M,S=M+i+1,R=M+i+2,T=M+1;o.push(w,S,T),o.push(S,R,T)}}this.setIndex(o),this.setAttribute("position",new Ht(l,3)),this.setAttribute("normal",new Ht(c,3)),this.setAttribute("uv",new Ht(u,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new ic(e.innerRadius,e.outerRadius,e.thetaSegments,e.phiSegments,e.thetaStart,e.thetaLength)}}class ia extends Ln{constructor(e=1,t=32,i=16,r=0,s=Math.PI*2,a=0,o=Math.PI){super(),this.type="SphereGeometry",this.parameters={radius:e,widthSegments:t,heightSegments:i,phiStart:r,phiLength:s,thetaStart:a,thetaLength:o},t=Math.max(3,Math.floor(t)),i=Math.max(2,Math.floor(i));const l=Math.min(a+o,Math.PI);let c=0;const u=[],f=new K,h=new K,d=[],g=[],x=[],m=[];for(let v=0;v<=i;v++){const M=[],w=v/i,S=a+w*o,R=e*Math.cos(S),T=Math.sqrt(e*e-R*R);let _=0;v===0&&a===0?_=.5/t:v===i&&l===Math.PI&&(_=-.5/t);for(let b=0;b<=t;b++){const F=b/t,C=r+F*s;f.x=-T*Math.cos(C),f.y=R,f.z=T*Math.sin(C),g.push(f.x,f.y,f.z),h.copy(f).normalize(),x.push(h.x,h.y,h.z),m.push(F+_,1-w),M.push(c++)}u.push(M)}for(let v=0;v<i;v++)for(let M=0;M<t;M++){const w=u[v][M+1],S=u[v][M],R=u[v+1][M],T=u[v+1][M+1];(v!==0||a>0)&&d.push(w,S,T),(v!==i-1||l<Math.PI)&&d.push(S,R,T)}this.setIndex(d),this.setAttribute("position",new Ht(g,3)),this.setAttribute("normal",new Ht(x,3)),this.setAttribute("uv",new Ht(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new ia(e.radius,e.widthSegments,e.heightSegments,e.phiStart,e.phiLength,e.thetaStart,e.thetaLength)}}class So extends Ln{constructor(e=1,t=.4,i=12,r=48,s=Math.PI*2,a=0,o=Math.PI*2){super(),this.type="TorusGeometry",this.parameters={radius:e,tube:t,radialSegments:i,tubularSegments:r,arc:s,thetaStart:a,thetaLength:o},i=Math.floor(i),r=Math.floor(r);const l=[],c=[],u=[],f=[],h=new K,d=new K,g=new K;for(let x=0;x<=i;x++){const m=a+x/i*o;for(let v=0;v<=r;v++){const M=v/r*s;d.x=(e+t*Math.cos(m))*Math.cos(M),d.y=(e+t*Math.cos(m))*Math.sin(M),d.z=t*Math.sin(m),c.push(d.x,d.y,d.z),h.x=e*Math.cos(M),h.y=e*Math.sin(M),g.subVectors(d,h).normalize(),u.push(g.x,g.y,g.z),f.push(v/r),f.push(x/i)}}for(let x=1;x<=i;x++)for(let m=1;m<=r;m++){const v=(r+1)*x+m-1,M=(r+1)*(x-1)+m-1,w=(r+1)*(x-1)+m,S=(r+1)*x+m;l.push(v,M,S),l.push(M,w,S)}this.setIndex(l),this.setAttribute("position",new Ht(c,3)),this.setAttribute("normal",new Ht(u,3)),this.setAttribute("uv",new Ht(f,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new So(e.radius,e.tube,e.radialSegments,e.tubularSegments,e.arc,e.thetaStart,e.thetaLength)}}function pa(n){const e={};for(const t in n){e[t]={};for(const i in n[t]){const r=n[t][i];if(Md(r))r.isRenderTargetTexture?(pt("UniformsUtils: Textures of render targets cannot be cloned via cloneUniforms() or mergeUniforms()."),e[t][i]=null):e[t][i]=r.clone();else if(Array.isArray(r))if(Md(r[0])){const s=[];for(let a=0,o=r.length;a<o;a++)s[a]=r[a].clone();e[t][i]=s}else e[t][i]=r.slice();else e[t][i]=r}}return e}function Dn(n){const e={};for(let t=0;t<n.length;t++){const i=pa(n[t]);for(const r in i)e[r]=i[r]}return e}function Md(n){return n&&(n.isColor||n.isMatrix3||n.isMatrix4||n.isVector2||n.isVector3||n.isVector4||n.isTexture||n.isQuaternion)}function T1(n){const e=[];for(let t=0;t<n.length;t++)e.push(n[t].clone());return e}function ev(n){const e=n.getRenderTarget();return e===null?n.outputColorSpace:e.isXRRenderTarget===!0?e.texture.colorSpace:Tt.workingColorSpace}const A1={clone:pa,merge:Dn};var R1=`void main() {
	gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
}`,C1=`void main() {
	gl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );
}`;class Fi extends Qr{constructor(e){super(),this.isShaderMaterial=!0,this.type="ShaderMaterial",this.defines={},this.uniforms={},this.uniformsGroups=[],this.vertexShader=R1,this.fragmentShader=C1,this.linewidth=1,this.wireframe=!1,this.wireframeLinewidth=1,this.fog=!1,this.lights=!1,this.clipping=!1,this.forceSinglePass=!0,this.extensions={clipCullDistance:!1,multiDraw:!1},this.defaultAttributeValues={color:[1,1,1],uv:[0,0],uv1:[0,0]},this.index0AttributeName=void 0,this.uniformsNeedUpdate=!1,this.glslVersion=null,e!==void 0&&this.setValues(e)}copy(e){return super.copy(e),this.fragmentShader=e.fragmentShader,this.vertexShader=e.vertexShader,this.uniforms=pa(e.uniforms),this.uniformsGroups=T1(e.uniformsGroups),this.defines=Object.assign({},e.defines),this.linewidth=e.linewidth,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.fog=e.fog,this.lights=e.lights,this.clipping=e.clipping,this.extensions=Object.assign({},e.extensions),this.glslVersion=e.glslVersion,this.defaultAttributeValues=Object.assign({},e.defaultAttributeValues),this.index0AttributeName=e.index0AttributeName,this.uniformsNeedUpdate=e.uniformsNeedUpdate,this}toJSON(e){const t=super.toJSON(e);t.glslVersion=this.glslVersion,t.uniforms={};for(const r in this.uniforms){const a=this.uniforms[r].value;a&&a.isTexture?t.uniforms[r]={type:"t",value:a.toJSON(e).uuid}:a&&a.isColor?t.uniforms[r]={type:"c",value:a.getHex()}:a&&a.isVector2?t.uniforms[r]={type:"v2",value:a.toArray()}:a&&a.isVector3?t.uniforms[r]={type:"v3",value:a.toArray()}:a&&a.isVector4?t.uniforms[r]={type:"v4",value:a.toArray()}:a&&a.isMatrix3?t.uniforms[r]={type:"m3",value:a.toArray()}:a&&a.isMatrix4?t.uniforms[r]={type:"m4",value:a.toArray()}:t.uniforms[r]={value:a}}Object.keys(this.defines).length>0&&(t.defines=this.defines),t.vertexShader=this.vertexShader,t.fragmentShader=this.fragmentShader,t.lights=this.lights,t.clipping=this.clipping;const i={};for(const r in this.extensions)this.extensions[r]===!0&&(i[r]=!0);return Object.keys(i).length>0&&(t.extensions=i),t}fromJSON(e,t){if(super.fromJSON(e,t),e.uniforms!==void 0)for(const i in e.uniforms){const r=e.uniforms[i];switch(this.uniforms[i]={},r.type){case"t":this.uniforms[i].value=t[r.value]||null;break;case"c":this.uniforms[i].value=new bt().setHex(r.value);break;case"v2":this.uniforms[i].value=new ke().fromArray(r.value);break;case"v3":this.uniforms[i].value=new K().fromArray(r.value);break;case"v4":this.uniforms[i].value=new Zt().fromArray(r.value);break;case"m3":this.uniforms[i].value=new vt().fromArray(r.value);break;case"m4":this.uniforms[i].value=new Ft().fromArray(r.value);break;default:this.uniforms[i].value=r.value}}if(e.defines!==void 0&&(this.defines=e.defines),e.vertexShader!==void 0&&(this.vertexShader=e.vertexShader),e.fragmentShader!==void 0&&(this.fragmentShader=e.fragmentShader),e.glslVersion!==void 0&&(this.glslVersion=e.glslVersion),e.extensions!==void 0)for(const i in e.extensions)this.extensions[i]=e.extensions[i];return e.lights!==void 0&&(this.lights=e.lights),e.clipping!==void 0&&(this.clipping=e.clipping),this}}class P1 extends Fi{constructor(e){super(e),this.isRawShaderMaterial=!0,this.type="RawShaderMaterial"}}class yo extends Qr{constructor(e){super(),this.isMeshStandardMaterial=!0,this.type="MeshStandardMaterial",this.defines={STANDARD:""},this.color=new bt(16777215),this.roughness=1,this.metalness=0,this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new bt(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=kl,this.normalScale=new ke(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.roughnessMap=null,this.metalnessMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new Er,this.envMapIntensity=1,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.defines={STANDARD:""},this.color.copy(e.color),this.roughness=e.roughness,this.metalness=e.metalness,this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.roughnessMap=e.roughnessMap,this.metalnessMap=e.metalnessMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.envMapIntensity=e.envMapIntensity,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.flatShading=e.flatShading,this.fog=e.fog,this}}class L1 extends Qr{constructor(e){super(),this.isMeshLambertMaterial=!0,this.type="MeshLambertMaterial",this.color=new bt(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new bt(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=kl,this.normalScale=new ke(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new Er,this.combine=Of,this.reflectivity=1,this.envMapIntensity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.envMapIntensity=e.envMapIntensity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.flatShading=e.flatShading,this.fog=e.fog,this}}class I1 extends Qr{constructor(e){super(),this.isMeshDepthMaterial=!0,this.type="MeshDepthMaterial",this.depthPacking=lM,this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.wireframe=!1,this.wireframeLinewidth=1,this.setValues(e)}copy(e){return super.copy(e),this.depthPacking=e.depthPacking,this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this}}class N1 extends Qr{constructor(e){super(),this.isMeshDistanceMaterial=!0,this.type="MeshDistanceMaterial",this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.setValues(e)}copy(e){return super.copy(e),this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this}}class Qf extends cn{static registerNode(e){this.prototype._lightNode=e}constructor(e,t=1){super(),this.isLight=!0,this.type="Light",this.color=new bt(e),this.intensity=t}copy(e,t){return super.copy(e,t),this.color.copy(e.color),this.intensity=e.intensity,this}toJSON(e){const t=super.toJSON(e);return t.object.color=this.color.getHex(),t.object.intensity=this.intensity,t}}const Yc=new Ft,Sd=new K,yd=new K;class jf{constructor(e){this.camera=e,this.intensity=1,this.bias=0,this.biasNode=null,this.filterNode=null,this.shadowNode=null,this.normalBias=0,this.radius=1,this.blurSamples=8,this.mapSize=new ke(512,512),this.mapType=ni,this.map=null,this.mapPass=null,this.matrix=new Ft,this.autoUpdate=!0,this.needsUpdate=!1,this._frustum=new go,this._frameExtents=new ke(1,1),this._viewportCount=1,this._viewports=[new Zt(0,0,1,1)]}getViewportCount(){return this._viewportCount}getCamera(){return this.camera}getFrustum(){return this._frustum}updateMatrices(e){const t=this.camera;Sd.setFromMatrixPosition(e.matrixWorld),t.position.copy(Sd),yd.setFromMatrixPosition(e.target.matrixWorld),t.lookAt(yd),t.updateMatrixWorld(),this._updateMatrix(t,this.matrix,this._frustum)}_updateMatrix(e,t,i,r){Yc.multiplyMatrices(e.projectionMatrix,e.matrixWorldInverse),i.setFromProjectionMatrix(Yc,e.coordinateSystem,e.reversedDepth);const s=this._frameExtents,a=r?r.z/s.x:1,o=r?r.w/s.y:1,l=r?r.x/s.x:0,c=r?r.y/s.y:0;e.coordinateSystem===vo||e.reversedDepth?t.set(.5*a,0,0,.5*a+l,0,.5*o,0,.5*o+c,0,0,1,0,0,0,0,1):t.set(.5*a,0,0,.5*a+l,0,.5*o,0,.5*o+c,0,0,.5,.5,0,0,0,1),t.multiply(Yc)}getViewport(e){return this._viewports[e]}getFrameExtents(){return this._frameExtents}dispose(){this.map&&this.map.dispose(),this.mapPass&&this.mapPass.dispose()}copy(e){return this.camera=e.camera.clone(),this.intensity=e.intensity,this.bias=e.bias,this.radius=e.radius,this.autoUpdate=e.autoUpdate,this.needsUpdate=e.needsUpdate,this.normalBias=e.normalBias,this.blurSamples=e.blurSamples,this.mapSize.copy(e.mapSize),this.mapType=e.mapType,this.biasNode=e.biasNode,this.filterNode=e.filterNode,this}clone(){return new this.constructor().copy(this)}toJSON(){const e={};return e.intensity=this.intensity,e.bias=this.bias,e.normalBias=this.normalBias,e.radius=this.radius,e.autoUpdate=this.autoUpdate,e.blurSamples=this.blurSamples,e.mapSize=this.mapSize.toArray(),e.mapType=this.mapType,e.camera=this.camera.toJSON(!1).object,delete e.camera.matrix,e}}const fl=new K,hl=new Ea,ki=new K;class tv extends cn{constructor(){super(),this.isCamera=!0,this.type="Camera",this.matrixWorldInverse=new Ft,this.projectionMatrix=new Ft,this.projectionMatrixInverse=new Ft,this.coordinateSystem=Ui,this._reversedDepth=!1}get reversedDepth(){return this._reversedDepth}copy(e,t){return super.copy(e,t),this.matrixWorldInverse.copy(e.matrixWorldInverse),this.projectionMatrix.copy(e.projectionMatrix),this.projectionMatrixInverse.copy(e.projectionMatrixInverse),this.coordinateSystem=e.coordinateSystem,this}getWorldDirection(e){return super.getWorldDirection(e).negate()}updateMatrixWorld(e){super.updateMatrixWorld(e),this.matrixWorld.decompose(fl,hl,ki),ki.x===1&&ki.y===1&&ki.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(fl,hl,ki.set(1,1,1)).invert()}updateWorldMatrix(e,t,i=!1){const r=super.updateWorldMatrix(e,t,i);return this.matrixWorld.decompose(fl,hl,ki),ki.x===1&&ki.y===1&&ki.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(fl,hl,ki.set(1,1,1)).invert(),r}clone(){return new this.constructor().copy(this)}}const Nr=new K,bd=new ke,wd=new ke;class ei extends tv{constructor(e=50,t=1,i=.1,r=2e3){super(),this.isPerspectiveCamera=!0,this.type="PerspectiveCamera",this.fov=e,this.zoom=1,this.near=i,this.far=r,this.focus=10,this.aspect=t,this.view=null,this.filmGauge=35,this.filmOffset=0,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.fov=e.fov,this.zoom=e.zoom,this.near=e.near,this.far=e.far,this.focus=e.focus,this.aspect=e.aspect,this.view=e.view===null?null:Object.assign({},e.view),this.filmGauge=e.filmGauge,this.filmOffset=e.filmOffset,this}setFocalLength(e){const t=.5*this.getFilmHeight()/e;this.fov=Xl*2*Math.atan(t),this.updateProjectionMatrix()}getFocalLength(){const e=Math.tan(xc*.5*this.fov);return .5*this.getFilmHeight()/e}getEffectiveFOV(){return Xl*2*Math.atan(Math.tan(xc*.5*this.fov)/this.zoom)}getFilmWidth(){return this.filmGauge*Math.min(this.aspect,1)}getFilmHeight(){return this.filmGauge/Math.max(this.aspect,1)}getViewBounds(e,t,i){Nr.set(-1,-1,.5).applyMatrix4(this.projectionMatrixInverse),t.set(Nr.x,Nr.y).multiplyScalar(-e/Nr.z),Nr.set(1,1,.5).applyMatrix4(this.projectionMatrixInverse),i.set(Nr.x,Nr.y).multiplyScalar(-e/Nr.z)}getViewSize(e,t){return this.getViewBounds(e,bd,wd),t.subVectors(wd,bd)}setViewOffset(e,t,i,r,s,a){this.aspect=e/t,this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=i,this.view.offsetY=r,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){const e=this.near;let t=e*Math.tan(xc*.5*this.fov)/this.zoom,i=2*t,r=this.aspect*i,s=-.5*r;const a=this.view;if(this.view!==null&&this.view.enabled){const l=a.fullWidth,c=a.fullHeight;s+=a.offsetX*r/l,t-=a.offsetY*i/c,r*=a.width/l,i*=a.height/c}const o=this.filmOffset;o!==0&&(s+=e*o/this.getFilmWidth()),this.projectionMatrix.makePerspective(s,s+r,t,t-i,e,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){const t=super.toJSON(e);return t.object.fov=this.fov,t.object.zoom=this.zoom,t.object.near=this.near,t.object.far=this.far,t.object.focus=this.focus,t.object.aspect=this.aspect,this.view!==null&&(t.object.view=Object.assign({},this.view)),t.object.filmGauge=this.filmGauge,t.object.filmOffset=this.filmOffset,t}}class D1 extends jf{constructor(){super(new ei(50,1,.5,500)),this.isSpotLightShadow=!0,this.focus=1,this.aspect=1}updateMatrices(e){const t=this.camera,i=Xl*2*e.angle*this.focus,r=this.mapSize.width/this.mapSize.height*this.aspect,s=e.distance||t.far;(i!==t.fov||r!==t.aspect||s!==t.far)&&(t.fov=i,t.aspect=r,t.far=s,t.updateProjectionMatrix()),super.updateMatrices(e)}copy(e){return super.copy(e),this.focus=e.focus,this.aspect=e.aspect,this}toJSON(){const e=super.toJSON();return e.focus=this.focus,e.aspect=this.aspect,e}}class U1 extends Qf{constructor(e,t,i=0,r=Math.PI/3,s=0,a=2){super(e,t),this.isSpotLight=!0,this.type="SpotLight",this.position.copy(cn.DEFAULT_UP),this.updateMatrix(),this.target=new cn,this.distance=i,this.angle=r,this.penumbra=s,this.decay=a,this.map=null,this.shadow=new D1}get power(){return this.intensity*Math.PI}set power(e){this.intensity=e/Math.PI}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.distance=e.distance,this.angle=e.angle,this.penumbra=e.penumbra,this.decay=e.decay,this.target=e.target.clone(),this.map=e.map,this.shadow=e.shadow.clone(),this}toJSON(e){const t=super.toJSON(e);return t.object.distance=this.distance,t.object.angle=this.angle,t.object.decay=this.decay,t.object.penumbra=this.penumbra,t.object.target=this.target.uuid,this.map&&this.map.isTexture&&(t.object.map=this.map.toJSON(e).uuid),t.object.shadow=this.shadow.toJSON(),t}}class F1 extends jf{constructor(){super(new ei(90,1,.5,500)),this.isPointLightShadow=!0}}class nv extends Qf{constructor(e,t,i=0,r=2){super(e,t),this.isPointLight=!0,this.type="PointLight",this.distance=i,this.decay=r,this.shadow=new F1}get power(){return this.intensity*4*Math.PI}set power(e){this.intensity=e/(4*Math.PI)}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.distance=e.distance,this.decay=e.decay,this.shadow=e.shadow.clone(),this}toJSON(e){const t=super.toJSON(e);return t.object.distance=this.distance,t.object.decay=this.decay,t.object.shadow=this.shadow.toJSON(),t}}class iv extends tv{constructor(e=-1,t=1,i=1,r=-1,s=.1,a=2e3){super(),this.isOrthographicCamera=!0,this.type="OrthographicCamera",this.zoom=1,this.view=null,this.left=e,this.right=t,this.top=i,this.bottom=r,this.near=s,this.far=a,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.left=e.left,this.right=e.right,this.top=e.top,this.bottom=e.bottom,this.near=e.near,this.far=e.far,this.zoom=e.zoom,this.view=e.view===null?null:Object.assign({},e.view),this}setViewOffset(e,t,i,r,s,a){this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=i,this.view.offsetY=r,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){const e=(this.right-this.left)/(2*this.zoom),t=(this.top-this.bottom)/(2*this.zoom),i=(this.right+this.left)/2,r=(this.top+this.bottom)/2;let s=i-e,a=i+e,o=r+t,l=r-t;if(this.view!==null&&this.view.enabled){const c=(this.right-this.left)/this.view.fullWidth/this.zoom,u=(this.top-this.bottom)/this.view.fullHeight/this.zoom;s+=c*this.view.offsetX,a=s+c*this.view.width,o-=u*this.view.offsetY,l=o-u*this.view.height}this.projectionMatrix.makeOrthographic(s,a,o,l,this.near,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){const t=super.toJSON(e);return t.object.zoom=this.zoom,t.object.left=this.left,t.object.right=this.right,t.object.top=this.top,t.object.bottom=this.bottom,t.object.near=this.near,t.object.far=this.far,this.view!==null&&(t.object.view=Object.assign({},this.view)),t}}class O1 extends jf{constructor(){super(new iv(-5,5,5,-5,.5,500)),this.isDirectionalLightShadow=!0}}class ma extends Qf{constructor(e,t){super(e,t),this.isDirectionalLight=!0,this.type="DirectionalLight",this.position.copy(cn.DEFAULT_UP),this.updateMatrix(),this.target=new cn,this.shadow=new O1}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.target=e.target.clone(),this.shadow=e.shadow.clone(),this}toJSON(e){const t=super.toJSON(e);return t.object.shadow=this.shadow.toJSON(),t.object.target=this.target.uuid,t}}const Xs=-90,qs=1;class eh extends cn{constructor(e,t,i){super(),this.type="CubeCamera",this.renderTarget=i,this.coordinateSystem=null,this.activeMipmapLevel=0;const r=new ei(Xs,qs,e,t);r.layers=this.layers,this.add(r);const s=new ei(Xs,qs,e,t);s.layers=this.layers,this.add(s);const a=new ei(Xs,qs,e,t);a.layers=this.layers,this.add(a);const o=new ei(Xs,qs,e,t);o.layers=this.layers,this.add(o);const l=new ei(Xs,qs,e,t);l.layers=this.layers,this.add(l);const c=new ei(Xs,qs,e,t);c.layers=this.layers,this.add(c)}updateCoordinateSystem(){const e=this.coordinateSystem,t=this.children.concat(),[i,r,s,a,o,l]=t;for(const c of t)this.remove(c);if(e===Ui)i.up.set(0,1,0),i.lookAt(1,0,0),r.up.set(0,1,0),r.lookAt(-1,0,0),s.up.set(0,0,-1),s.lookAt(0,1,0),a.up.set(0,0,1),a.lookAt(0,-1,0),o.up.set(0,1,0),o.lookAt(0,0,1),l.up.set(0,1,0),l.lookAt(0,0,-1);else if(e===vo)i.up.set(0,-1,0),i.lookAt(-1,0,0),r.up.set(0,-1,0),r.lookAt(1,0,0),s.up.set(0,0,1),s.lookAt(0,1,0),a.up.set(0,0,-1),a.lookAt(0,-1,0),o.up.set(0,-1,0),o.lookAt(0,0,1),l.up.set(0,-1,0),l.lookAt(0,0,-1);else throw new Error("THREE.CubeCamera.updateCoordinateSystem(): Invalid coordinate system: "+e);for(const c of t)this.add(c),c.updateMatrixWorld()}update(e,t){this.parent===null&&this.updateMatrixWorld();const{renderTarget:i,activeMipmapLevel:r}=this;this.coordinateSystem!==e.coordinateSystem&&(this.coordinateSystem=e.coordinateSystem,this.updateCoordinateSystem());const[s,a,o,l,c,u]=this.children,f=e.getRenderTarget(),h=e.getActiveCubeFace(),d=e.getActiveMipmapLevel(),g=e.xr.enabled;e.xr.enabled=!1;const x=i.texture.mipmapsAutoUpdate;i.texture.mipmapsAutoUpdate=!1;let m=!1;e.isWebGLRenderer===!0?m=e.state.buffers.depth.getReversed():m=e.reversedDepthBuffer,e.setRenderTarget(i,0,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,s),e.setRenderTarget(i,1,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,a),e.setRenderTarget(i,2,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,o),e.setRenderTarget(i,3,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,l),e.setRenderTarget(i,4,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,c),i.texture.mipmapsAutoUpdate=x,e.setRenderTarget(i,5,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,u),e.setRenderTarget(f,h,d),e.xr.enabled=g,i.texture.needsPMREMUpdate=!0}}class z1 extends ei{constructor(e=[]){super(),this.isArrayCamera=!0,this.isMultiViewCamera=!1,this.cameras=e,this.perCameraFrustumCulled=!1}}function Ed(n,e,t,i){const r=B1(i);switch(t){case ym:return n*e;case Hf:return n*e/r.components*r.byteLength;case Vf:return n*e/r.components*r.byteLength;case ws:return n*e*2/r.components*r.byteLength;case Wf:return n*e*2/r.components*r.byteLength;case bm:return n*e*3/r.components*r.byteLength;case Xi:return n*e*4/r.components*r.byteLength;case Xf:return n*e*4/r.components*r.byteLength;case yl:case bl:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*8;case wl:case El:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*16;case Au:case Cu:return Math.max(n,16)*Math.max(e,8)/4;case Tu:case Ru:return Math.max(n,8)*Math.max(e,8)/2;case Pu:case Lu:case Nu:case Du:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*8;case Iu:case zl:case Uu:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*16;case Fu:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*16;case Ou:return Math.floor((n+4)/5)*Math.floor((e+3)/4)*16;case zu:return Math.floor((n+4)/5)*Math.floor((e+4)/5)*16;case Bu:return Math.floor((n+5)/6)*Math.floor((e+4)/5)*16;case ku:return Math.floor((n+5)/6)*Math.floor((e+5)/6)*16;case Gu:return Math.floor((n+7)/8)*Math.floor((e+4)/5)*16;case Hu:return Math.floor((n+7)/8)*Math.floor((e+5)/6)*16;case Vu:return Math.floor((n+7)/8)*Math.floor((e+7)/8)*16;case Wu:return Math.floor((n+9)/10)*Math.floor((e+4)/5)*16;case Xu:return Math.floor((n+9)/10)*Math.floor((e+5)/6)*16;case qu:return Math.floor((n+9)/10)*Math.floor((e+7)/8)*16;case Yu:return Math.floor((n+9)/10)*Math.floor((e+9)/10)*16;case Zu:return Math.floor((n+11)/12)*Math.floor((e+9)/10)*16;case Ju:return Math.floor((n+11)/12)*Math.floor((e+11)/12)*16;case Ku:case $u:case Qu:return Math.ceil(n/4)*Math.ceil(e/4)*16;case ju:case ef:return Math.ceil(n/4)*Math.ceil(e/4)*8;case Bl:case tf:return Math.ceil(n/4)*Math.ceil(e/4)*16}throw new Error(`Unable to determine texture byte length for ${t} format.`)}function B1(n){switch(n){case ni:case _m:return{byteLength:1,components:1};case mo:case xm:case tr:return{byteLength:2,components:1};case kf:case Gf:return{byteLength:2,components:4};case er:case Bf:case gi:return{byteLength:4,components:1};case Mm:case Sm:return{byteLength:4,components:3}}throw new Error(`THREE.TextureUtils: Unknown texture type ${n}.`)}typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("register",{detail:{revision:Uf}}));typeof window<"u"&&(window.__THREE__?pt("WARNING: Multiple instances of Three.js being imported."):window.__THREE__=Uf);/**
 * @license
 * Copyright 2010-2026 Three.js Authors
 * SPDX-License-Identifier: MIT
 */function rv(){let n=null,e=!1,t=null,i=null;function r(s,a){i=n.requestAnimationFrame(r),t(s,a)}return{start:function(){e!==!0&&t!==null&&n!==null&&(i=n.requestAnimationFrame(r),e=!0)},stop:function(){n!==null&&n.cancelAnimationFrame(i),e=!1},setAnimationLoop:function(s){t=s},setContext:function(s){n=s}}}function k1(n){const e=new WeakMap;function t(l,c){const u=l.array,f=l.usage,h=u.byteLength,d=n.createBuffer();n.bindBuffer(c,d),n.bufferData(c,u,f),l.onUploadCallback();let g;if(u instanceof Float32Array)g=n.FLOAT;else if(typeof Float16Array<"u"&&u instanceof Float16Array)g=n.HALF_FLOAT;else if(u instanceof Uint16Array)g=n.UNSIGNED_SHORT;else if(u instanceof Int16Array)g=n.SHORT;else if(u instanceof Uint32Array)g=n.UNSIGNED_INT;else if(u instanceof Int32Array)g=n.INT;else if(u instanceof Int8Array)g=n.BYTE;else if(u instanceof Uint8Array)g=n.UNSIGNED_BYTE;else if(u instanceof Uint8ClampedArray)g=n.UNSIGNED_BYTE;else throw new Error("THREE.WebGLAttributes: Unsupported buffer data format: "+u);return{buffer:d,type:g,bytesPerElement:u.BYTES_PER_ELEMENT,version:l.version,size:h}}function i(l,c,u){const f=c.array,h=c.updateRanges;if(n.bindBuffer(u,l),h.length===0)n.bufferSubData(u,0,f);else{h.sort(r);let d=0;for(let g=1;g<h.length;g++){const x=h[d],m=h[g];m.start<=x.start+x.count+1?x.count=Math.max(x.count,m.start+m.count-x.start):(++d,h[d]=m)}h.length=d+1;for(let g=0,x=h.length;g<x;g++){const m=h[g];n.bufferSubData(u,m.start*f.BYTES_PER_ELEMENT,f,m.start,m.count)}c.clearUpdateRanges()}c.onUploadCallback()}function r(l,c){return l.start-c.start}function s(l){return l.isInterleavedBufferAttribute&&(l=l.data),e.get(l)}function a(l){l.isInterleavedBufferAttribute&&(l=l.data);const c=e.get(l);c&&(n.deleteBuffer(c.buffer),e.delete(l))}function o(l,c){if(l.isInterleavedBufferAttribute&&(l=l.data),l.isGLBufferAttribute){const f=e.get(l);(!f||f.version<l.version)&&e.set(l,{buffer:l.buffer,type:l.type,bytesPerElement:l.elementSize,version:l.version});return}const u=e.get(l);if(u===void 0)e.set(l,t(l,c));else if(u.version<l.version){if(u.size!==l.array.byteLength)throw new Error("THREE.WebGLAttributes: The size of the buffer attribute's array buffer does not match the original size. Resizing buffer attributes is not supported.");i(u.buffer,l,c),u.version=l.version}}return{get:s,remove:a,update:o}}var G1=`#ifdef USE_ALPHAHASH
	if ( diffuseColor.a < getAlphaHashThreshold( vPosition ) ) discard;
#endif`,H1=`#ifdef USE_ALPHAHASH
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
#endif`,V1=`#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, vAlphaMapUv ).g;
#endif`,W1=`#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,X1=`#ifdef USE_ALPHATEST
	#ifdef ALPHA_TO_COVERAGE
	diffuseColor.a = smoothstep( alphaTest, alphaTest + fwidth( diffuseColor.a ), diffuseColor.a );
	if ( diffuseColor.a == 0.0 ) discard;
	#else
	if ( diffuseColor.a < alphaTest ) discard;
	#endif
#endif`,q1=`#ifdef USE_ALPHATEST
	uniform float alphaTest;
#endif`,Y1=`#ifdef USE_AOMAP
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
#endif`,Z1=`#ifdef USE_AOMAP
	uniform sampler2D aoMap;
	uniform float aoMapIntensity;
#endif`,J1=`#ifdef USE_BATCHING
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
#endif`,K1=`#ifdef USE_BATCHING
	mat4 batchingMatrix = getBatchingMatrix( getIndirectIndex( gl_DrawID ) );
#endif`,$1=`vec3 transformed = vec3( position );
#ifdef USE_ALPHAHASH
	vPosition = vec3( position );
#endif`,Q1=`vec3 objectNormal = vec3( normal );
#ifdef USE_TANGENT
	vec3 objectTangent = vec3( tangent.xyz );
#endif`,j1=`float G_BlinnPhong_Implicit( ) {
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
} // validated`,eS=`#ifdef USE_IRIDESCENCE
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
#endif`,tS=`#ifdef USE_BUMPMAP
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
#endif`,nS=`#if NUM_CLIPPING_PLANES > 0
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
#endif`,iS=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
	uniform vec4 clippingPlanes[ NUM_CLIPPING_PLANES ];
#endif`,rS=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
#endif`,sS=`#if NUM_CLIPPING_PLANES > 0
	vClipPosition = - mvPosition.xyz;
#endif`,aS=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	diffuseColor *= vColor;
#endif`,oS=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	varying vec4 vColor;
#endif`,lS=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	varying vec4 vColor;
#endif`,cS=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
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
#endif`,uS=`#define PI 3.141592653589793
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
} // validated`,fS=`vec3 transformedNormal = objectNormal;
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
#endif`,hS=`#ifdef USE_DISPLACEMENTMAP
	uniform sampler2D displacementMap;
	uniform float displacementScale;
	uniform float displacementBias;
#endif`,dS=`#ifdef USE_DISPLACEMENTMAP
	transformed += normalize( objectNormal ) * ( texture2D( displacementMap, vDisplacementMapUv ).x * displacementScale + displacementBias );
#endif`,pS=`#ifdef USE_EMISSIVEMAP
	vec4 emissiveColor = texture2D( emissiveMap, vEmissiveMapUv );
	#ifdef DECODE_VIDEO_TEXTURE_EMISSIVE
		emissiveColor = sRGBTransferEOTF( emissiveColor );
	#endif
	totalEmissiveRadiance *= emissiveColor.rgb;
#endif`,mS=`#ifdef USE_EMISSIVEMAP
	uniform sampler2D emissiveMap;
#endif`,vS="gl_FragColor = linearToOutputTexel( gl_FragColor );",gS=`vec4 LinearTransferOETF( in vec4 value ) {
	return value;
}
vec4 sRGBTransferEOTF( in vec4 value ) {
	return vec4( mix( pow( value.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), value.rgb * 0.0773993808, vec3( lessThanEqual( value.rgb, vec3( 0.04045 ) ) ) ), value.a );
}
vec4 sRGBTransferOETF( in vec4 value ) {
	return vec4( mix( pow( value.rgb, vec3( 0.41666 ) ) * 1.055 - vec3( 0.055 ), value.rgb * 12.92, vec3( lessThanEqual( value.rgb, vec3( 0.0031308 ) ) ) ), value.a );
}`,_S=`#ifdef USE_ENVMAP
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
#endif`,xS=`#ifdef USE_ENVMAP
	uniform float envMapIntensity;
	uniform mat3 envMapRotation;
	uniform samplerCube envMap;
	#ifdef ENVMAP_TYPE_PMREM
		float roughnessToMip( const in float roughness ) {
			float r = clamp( roughness, 0.0, 1.0 );
			return ENVMAP_MAX_LOD * r * ( 2.0 - r );
		}
	#endif
#endif`,MS=`#ifdef USE_ENVMAP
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
#endif`,SS=`#ifdef USE_ENVMAP
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		
		varying vec3 vWorldPosition;
	#else
		varying vec3 vReflect;
		uniform float refractionRatio;
	#endif
#endif`,yS=`#ifdef USE_ENVMAP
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
#endif`,bS=`#ifdef USE_FOG
	vFogDepth = - mvPosition.z;
#endif`,wS=`#ifdef USE_FOG
	varying float vFogDepth;
#endif`,ES=`#ifdef USE_FOG
	#ifdef FOG_EXP2
		float fogFactor = 1.0 - exp( - fogDensity * fogDensity * vFogDepth * vFogDepth );
	#else
		float fogFactor = smoothstep( fogNear, fogFar, vFogDepth );
	#endif
	gl_FragColor.rgb = mix( gl_FragColor.rgb, fogColor, fogFactor );
#endif`,TS=`#ifdef USE_FOG
	uniform vec3 fogColor;
	varying float vFogDepth;
	#ifdef FOG_EXP2
		uniform float fogDensity;
	#else
		uniform float fogNear;
		uniform float fogFar;
	#endif
#endif`,AS=`#ifdef USE_GRADIENTMAP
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
}`,RS=`#ifdef USE_LIGHTMAP
	uniform sampler2D lightMap;
	uniform float lightMapIntensity;
#endif`,CS=`LambertMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularStrength = specularStrength;`,PS=`varying vec3 vViewPosition;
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
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Lambert`,LS=`uniform bool receiveShadow;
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
#include <lightprobes_pars_fragment>`,IS=`#ifdef USE_ANISOTROPY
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
#endif`,NS=`ToonMaterial material;
material.diffuseColor = diffuseColor.rgb;`,DS=`varying vec3 vViewPosition;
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
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Toon`,US=`BlinnPhongMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularColor = specular;
material.specularShininess = shininess;
material.specularStrength = specularStrength;`,FS=`varying vec3 vViewPosition;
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
#define RE_IndirectDiffuse		RE_IndirectDiffuse_BlinnPhong`,OS=`PhysicalMaterial material;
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
#endif`,zS=`uniform sampler2D dfgLUT;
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
}`,BS=`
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
#endif`,kS=`#if defined( RE_IndirectDiffuse )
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
#endif`,GS=`#if defined( RE_IndirectDiffuse )
	RE_IndirectDiffuse( irradiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif
#if defined( RE_IndirectSpecular )
	RE_IndirectSpecular( radiance, clearcoatRadiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif`,HS=`#if NUM_LIGHT_PROBE_GRIDS > 0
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
#endif`,VS=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	gl_FragDepth = vIsPerspective == 0.0 ? gl_FragCoord.z : log2( vFragDepth ) * logDepthBufFC * 0.5;
#endif`,WS=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	uniform float logDepthBufFC;
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,XS=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,qS=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	vFragDepth = 1.0 + gl_Position.w;
	vIsPerspective = float( isPerspectiveMatrix( projectionMatrix ) );
#endif`,YS=`#ifdef USE_MAP
	vec4 sampledDiffuseColor = texture2D( map, vMapUv );
	#ifdef DECODE_VIDEO_TEXTURE
		sampledDiffuseColor = sRGBTransferEOTF( sampledDiffuseColor );
	#endif
	diffuseColor *= sampledDiffuseColor;
#endif`,ZS=`#ifdef USE_MAP
	uniform sampler2D map;
#endif`,JS=`#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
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
#endif`,KS=`#if defined( USE_POINTS_UV )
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
#endif`,$S=`float metalnessFactor = metalness;
#ifdef USE_METALNESSMAP
	vec4 texelMetalness = texture2D( metalnessMap, vMetalnessMapUv );
	metalnessFactor *= texelMetalness.b;
#endif`,QS=`#ifdef USE_METALNESSMAP
	uniform sampler2D metalnessMap;
#endif`,jS=`#ifdef USE_INSTANCING_MORPH
	float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	float morphTargetBaseInfluence = texelFetch( morphTexture, ivec2( 0, gl_InstanceID ), 0 ).r;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		morphTargetInfluences[i] =  texelFetch( morphTexture, ivec2( i + 1, gl_InstanceID ), 0 ).r;
	}
#endif`,ey=`#if defined( USE_MORPHCOLORS )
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
#endif`,ty=`#ifdef USE_MORPHNORMALS
	objectNormal *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) objectNormal += getMorph( gl_VertexID, i, 1 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,ny=`#ifdef USE_MORPHTARGETS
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
#endif`,iy=`#ifdef USE_MORPHTARGETS
	transformed *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) transformed += getMorph( gl_VertexID, i, 0 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,ry=`float faceDirection = gl_FrontFacing ? 1.0 : - 1.0;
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
vec3 nonPerturbedNormal = normal;`,sy=`#ifdef USE_NORMALMAP_OBJECTSPACE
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
#endif`,ay=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,oy=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,ly=`#ifndef FLAT_SHADED
	vNormal = normalize( transformedNormal );
	#ifdef USE_TANGENT
		vTangent = normalize( transformedTangent );
		vBitangent = normalize( cross( vNormal, vTangent ) * tangent.w );
		#ifdef FLIP_SIDED
			vBitangent = - vBitangent;
		#endif
	#endif
#endif`,cy=`#ifdef USE_NORMALMAP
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
#endif`,uy=`#ifdef USE_CLEARCOAT
	vec3 clearcoatNormal = nonPerturbedNormal;
#endif`,fy=`#ifdef USE_CLEARCOAT_NORMALMAP
	vec3 clearcoatMapN = texture2D( clearcoatNormalMap, vClearcoatNormalMapUv ).xyz * 2.0 - 1.0;
	clearcoatMapN.xy *= clearcoatNormalScale;
	clearcoatNormal = normalize( tbn2 * clearcoatMapN );
#endif`,hy=`#ifdef USE_CLEARCOATMAP
	uniform sampler2D clearcoatMap;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform sampler2D clearcoatNormalMap;
	uniform vec2 clearcoatNormalScale;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform sampler2D clearcoatRoughnessMap;
#endif`,dy=`#ifdef USE_IRIDESCENCEMAP
	uniform sampler2D iridescenceMap;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform sampler2D iridescenceThicknessMap;
#endif`,py=`#ifdef OPAQUE
diffuseColor.a = 1.0;
#endif
#ifdef USE_TRANSMISSION
diffuseColor.a *= material.transmissionAlpha;
#endif
gl_FragColor = vec4( outgoingLight, diffuseColor.a );`,my=`vec3 packNormalToRGB( const in vec3 normal ) {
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
}`,vy=`#ifdef PREMULTIPLIED_ALPHA
	gl_FragColor.rgb *= gl_FragColor.a;
#endif`,gy=`vec4 mvPosition = vec4( transformed, 1.0 );
#ifdef USE_BATCHING
	mvPosition = batchingMatrix * mvPosition;
#endif
#ifdef USE_INSTANCING
	mvPosition = instanceMatrix * mvPosition;
#endif
mvPosition = modelViewMatrix * mvPosition;
gl_Position = projectionMatrix * mvPosition;`,_y=`#ifdef DITHERING
	gl_FragColor.rgb = dithering( gl_FragColor.rgb );
#endif`,xy=`#ifdef DITHERING
	vec3 dithering( vec3 color ) {
		float grid_position = rand( gl_FragCoord.xy );
		vec3 dither_shift_RGB = vec3( 0.25 / 255.0, -0.25 / 255.0, 0.25 / 255.0 );
		dither_shift_RGB = mix( 2.0 * dither_shift_RGB, -2.0 * dither_shift_RGB, grid_position );
		return color + dither_shift_RGB;
	}
#endif`,My=`float roughnessFactor = roughness;
#ifdef USE_ROUGHNESSMAP
	vec4 texelRoughness = texture2D( roughnessMap, vRoughnessMapUv );
	roughnessFactor *= texelRoughness.g;
#endif`,Sy=`#ifdef USE_ROUGHNESSMAP
	uniform sampler2D roughnessMap;
#endif`,yy=`#if NUM_SPOT_LIGHT_COORDS > 0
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
#endif`,by=`#if NUM_SPOT_LIGHT_COORDS > 0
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
#endif`,wy=`#if ( defined( USE_SHADOWMAP ) && ( NUM_DIR_LIGHT_SHADOWS > 0 || NUM_SUN_LIGHT_SHADOWS > 0 || NUM_POINT_LIGHT_SHADOWS > 0 ) ) || ( NUM_SPOT_LIGHT_COORDS > 0 )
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
#endif`,Ey=`float getShadowMask() {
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
}`,Ty=`#ifdef USE_SKINNING
	mat4 boneMatX = getBoneMatrix( skinIndex.x );
	mat4 boneMatY = getBoneMatrix( skinIndex.y );
	mat4 boneMatZ = getBoneMatrix( skinIndex.z );
	mat4 boneMatW = getBoneMatrix( skinIndex.w );
#endif`,Ay=`#ifdef USE_SKINNING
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
#endif`,Ry=`#ifdef USE_SKINNING
	vec4 skinVertex = bindMatrix * vec4( transformed, 1.0 );
	vec4 skinned = vec4( 0.0 );
	skinned += boneMatX * skinVertex * skinWeight.x;
	skinned += boneMatY * skinVertex * skinWeight.y;
	skinned += boneMatZ * skinVertex * skinWeight.z;
	skinned += boneMatW * skinVertex * skinWeight.w;
	transformed = ( bindMatrixInverse * skinned ).xyz;
#endif`,Cy=`#ifdef USE_SKINNING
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
#endif`,Py=`float specularStrength;
#ifdef USE_SPECULARMAP
	vec4 texelSpecular = texture2D( specularMap, vSpecularMapUv );
	specularStrength = texelSpecular.r;
#else
	specularStrength = 1.0;
#endif`,Ly=`#ifdef USE_SPECULARMAP
	uniform sampler2D specularMap;
#endif`,Iy=`#if defined( TONE_MAPPING )
	gl_FragColor.rgb = toneMapping( gl_FragColor.rgb );
#endif`,Ny=`#ifndef saturate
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
vec3 CustomToneMapping( vec3 color ) { return color; }`,Dy=`#ifdef USE_TRANSMISSION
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
#endif`,Uy=`#ifdef USE_TRANSMISSION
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
#endif`,Fy=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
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
#endif`,Oy=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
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
#endif`,zy=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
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
#endif`,By=`#if defined( USE_ENVMAP ) || defined( DISTANCE ) || defined ( USE_SHADOWMAP ) || defined ( USE_TRANSMISSION ) || NUM_SPOT_LIGHT_COORDS > 0
	vec4 worldPosition = vec4( transformed, 1.0 );
	#ifdef USE_BATCHING
		worldPosition = batchingMatrix * worldPosition;
	#endif
	#ifdef USE_INSTANCING
		worldPosition = instanceMatrix * worldPosition;
	#endif
	worldPosition = modelMatrix * worldPosition;
#endif`;const ky=`varying vec2 vUv;
uniform mat3 uvTransform;
void main() {
	vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	gl_Position = vec4( position.xy, 1.0, 1.0 );
}`,Gy=`uniform sampler2D t2D;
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
}`,Hy=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,Vy=`uniform float backgroundBlurriness;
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
}`,Wy=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,Xy=`uniform samplerCube tCube;
uniform float tFlip;
uniform float opacity;
varying vec3 vWorldDirection;
void main() {
	vec4 texColor = textureCube( tCube, vec3( tFlip * vWorldDirection.x, vWorldDirection.yz ) );
	gl_FragColor = texColor;
	gl_FragColor.a *= opacity;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,qy=`#include <common>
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
}`,Yy=`#if DEPTH_PACKING == 3200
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
}`,Zy=`#define DISTANCE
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
}`,Jy=`#define DISTANCE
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
}`,Ky=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
}`,$y=`uniform sampler2D tEquirect;
varying vec3 vWorldDirection;
#include <common>
void main() {
	vec3 direction = normalize( vWorldDirection );
	vec2 sampleUV = equirectUv( direction );
	gl_FragColor = texture2D( tEquirect, sampleUV );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,Qy=`uniform float scale;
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
}`,jy=`uniform vec3 diffuse;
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
}`,eb=`#include <common>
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
}`,tb=`uniform vec3 diffuse;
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
}`,nb=`#define LAMBERT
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
}`,ib=`#define LAMBERT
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
}`,rb=`#define MATCAP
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
}`,sb=`#define MATCAP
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
}`,ab=`#define NORMAL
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
}`,ob=`#define NORMAL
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
}`,lb=`#define PHONG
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
}`,cb=`#define PHONG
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
}`,ub=`#define STANDARD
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
}`,fb=`#define STANDARD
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
}`,hb=`#define TOON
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
}`,db=`#define TOON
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
}`,pb=`uniform float size;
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
}`,mb=`uniform vec3 diffuse;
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
}`,vb=`#include <common>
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
}`,gb=`uniform vec3 color;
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
}`,_b=`uniform float rotation;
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
}`,xb=`uniform vec3 diffuse;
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
}`,xt={alphahash_fragment:G1,alphahash_pars_fragment:H1,alphamap_fragment:V1,alphamap_pars_fragment:W1,alphatest_fragment:X1,alphatest_pars_fragment:q1,aomap_fragment:Y1,aomap_pars_fragment:Z1,batching_pars_vertex:J1,batching_vertex:K1,begin_vertex:$1,beginnormal_vertex:Q1,bsdfs:j1,iridescence_fragment:eS,bumpmap_pars_fragment:tS,clipping_planes_fragment:nS,clipping_planes_pars_fragment:iS,clipping_planes_pars_vertex:rS,clipping_planes_vertex:sS,color_fragment:aS,color_pars_fragment:oS,color_pars_vertex:lS,color_vertex:cS,common:uS,defaultnormal_vertex:fS,displacementmap_pars_vertex:hS,displacementmap_vertex:dS,emissivemap_fragment:pS,emissivemap_pars_fragment:mS,colorspace_fragment:vS,colorspace_pars_fragment:gS,envmap_fragment:_S,envmap_common_pars_fragment:xS,envmap_pars_fragment:MS,envmap_pars_vertex:SS,envmap_physical_pars_fragment:IS,envmap_vertex:yS,fog_vertex:bS,fog_pars_vertex:wS,fog_fragment:ES,fog_pars_fragment:TS,gradientmap_pars_fragment:AS,lightmap_pars_fragment:RS,lights_lambert_fragment:CS,lights_lambert_pars_fragment:PS,lights_pars_begin:LS,lights_toon_fragment:NS,lights_toon_pars_fragment:DS,lights_phong_fragment:US,lights_phong_pars_fragment:FS,lights_physical_fragment:OS,lights_physical_pars_fragment:zS,lights_fragment_begin:BS,lights_fragment_maps:kS,lights_fragment_end:GS,lightprobes_pars_fragment:HS,logdepthbuf_fragment:VS,logdepthbuf_pars_fragment:WS,logdepthbuf_pars_vertex:XS,logdepthbuf_vertex:qS,map_fragment:YS,map_pars_fragment:ZS,map_particle_fragment:JS,map_particle_pars_fragment:KS,metalnessmap_fragment:$S,metalnessmap_pars_fragment:QS,morphinstance_vertex:jS,morphcolor_vertex:ey,morphnormal_vertex:ty,morphtarget_pars_vertex:ny,morphtarget_vertex:iy,normal_fragment_begin:ry,normal_fragment_maps:sy,normal_pars_fragment:ay,normal_pars_vertex:oy,normal_vertex:ly,normalmap_pars_fragment:cy,clearcoat_normal_fragment_begin:uy,clearcoat_normal_fragment_maps:fy,clearcoat_pars_fragment:hy,iridescence_pars_fragment:dy,opaque_fragment:py,packing:my,premultiplied_alpha_fragment:vy,project_vertex:gy,dithering_fragment:_y,dithering_pars_fragment:xy,roughnessmap_fragment:My,roughnessmap_pars_fragment:Sy,shadowmap_pars_fragment:yy,shadowmap_pars_vertex:by,shadowmap_vertex:wy,shadowmask_pars_fragment:Ey,skinbase_vertex:Ty,skinning_pars_vertex:Ay,skinning_vertex:Ry,skinnormal_vertex:Cy,specularmap_fragment:Py,specularmap_pars_fragment:Ly,tonemapping_fragment:Iy,tonemapping_pars_fragment:Ny,transmission_fragment:Dy,transmission_pars_fragment:Uy,uv_pars_fragment:Fy,uv_pars_vertex:Oy,uv_vertex:zy,worldpos_vertex:By,background_vert:ky,background_frag:Gy,backgroundCube_vert:Hy,backgroundCube_frag:Vy,cube_vert:Wy,cube_frag:Xy,depth_vert:qy,depth_frag:Yy,distance_vert:Zy,distance_frag:Jy,equirect_vert:Ky,equirect_frag:$y,linedashed_vert:Qy,linedashed_frag:jy,meshbasic_vert:eb,meshbasic_frag:tb,meshlambert_vert:nb,meshlambert_frag:ib,meshmatcap_vert:rb,meshmatcap_frag:sb,meshnormal_vert:ab,meshnormal_frag:ob,meshphong_vert:lb,meshphong_frag:cb,meshphysical_vert:ub,meshphysical_frag:fb,meshtoon_vert:hb,meshtoon_frag:db,points_vert:pb,points_frag:mb,shadow_vert:vb,shadow_frag:gb,sprite_vert:_b,sprite_frag:xb};class th extends Zi{constructor(e=1,t={}){super(e,e,t),this.isWebGLCubeRenderTarget=!0;const i={width:e,height:e,depth:1},r=[i,i,i,i,i,i];this.texture=new Vm(r),this._setTextureOptions(t),this.texture.isRenderTargetTexture=!0}fromEquirectangularTexture(e,t){this.texture.type=t.type,this.texture.colorSpace=t.colorSpace,this.texture.generateMipmaps=t.generateMipmaps,this.texture.minFilter=t.minFilter,this.texture.magFilter=t.magFilter;const i={uniforms:{tEquirect:{value:null}},vertexShader:`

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
			`},r=new Fn(5,5,5),s=new Fi({name:"CubemapFromEquirect",uniforms:pa(i.uniforms),vertexShader:i.vertexShader,fragmentShader:i.fragmentShader,side:kn,blending:ta});s.uniforms.tEquirect.value=t;const a=new xn(r,s),o=t.minFilter;return t.minFilter===ua&&(t.minFilter=Xn),new eh(1,10,this).update(e,a),t.minFilter=o,a.geometry.dispose(),a.material.dispose(),this}clear(e,t=!0,i=!0,r=!0){const s=e.getRenderTarget();for(let a=0;a<6;a++)e.setRenderTarget(this,a),e.clear(t,i,r);e.setRenderTarget(s)}}class sv{constructor(e,t){this._renderer=e,this._name=t,this._cubeCamera=new eh(1,10,null),this._boxMesh=new xn(new Fn(5,5,5),null),this._cubemapMaterial=null,this._equirectMaterial=null}fromTexture(e,t){let i;return e.mapping===Jr||e.mapping===bs?(this._cubemapMaterial===null&&(this._cubemapMaterial=Ad(this._name)),i=this._cubemapMaterial,i.uniforms.flipEnvMap.value=e.isRenderTargetTexture===!1?-1:1):(this._equirectMaterial===null&&(this._equirectMaterial=Td(this._name)),i=this._equirectMaterial),i.uniforms.envMap.value=e,this.render(t,0,i),t}render(e,t,i){const r=this._boxMesh,s=this._cubeCamera;r.material=i,s.renderTarget=e,s.activeMipmapLevel=t;const a=e.width>>t;e.viewport.set(0,0,a,a),s.update(this._renderer,r),e.viewport.set(0,0,e.width,e.height)}compileCubemapShader(){this._cubemapMaterial===null&&(this._cubemapMaterial=Ad(this._name),this._compileMaterial(this._cubemapMaterial))}compileEquirectangularShader(){this._equirectMaterial===null&&(this._equirectMaterial=Td(this._name),this._compileMaterial(this._equirectMaterial))}dispose(){this._cubemapMaterial!==null&&this._cubemapMaterial.dispose(),this._equirectMaterial!==null&&this._equirectMaterial.dispose(),this._boxMesh.geometry.dispose()}_compileMaterial(e){this._boxMesh.material=e,this._renderer.compile(this._boxMesh,this._cubeCamera.children[0])}}function Zl(n,e,t){return new th(n,{minFilter:ua,generateMipmaps:e,type:tr,colorSpace:Gl,depthBuffer:t})}function Aa(n,e,t){return new Fi({name:n,uniforms:e,vertexShader:xt.cube_vert,fragmentShader:t,side:kn,blending:ta,depthTest:!1,depthWrite:!1})}function Td(n){return Aa(n+"EquirectangularToCubemap",{envMap:{value:null}},`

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
	`)}function Ad(n){return Aa(n+"CubemapToCubemap",{envMap:{value:null},flipEnvMap:{value:-1}},`

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float flipEnvMap;

		void main() {

			gl_FragColor = vec4( textureLod( envMap, vec3( flipEnvMap * vWorldDirection.x, vWorldDirection.yz ), 0.0 ).rgb, 1.0 );

		}
	`)}const Mb=256,Rd=256,Sb=512;class yb{constructor(e){this._cubeMapGenerator=new sv(e,"BackgroundBlur"),this._sourceTarget=null,this._blurMaterial=null}fromTexture(e,t,i=null){const r=t*9-1,s=(r<0?Math.max(r+1,0):Math.pow(2,r))/64,a=Math.min(Math.max(nf(6/s),16),Mb),o=Math.min(2*a,Rd),l=2/o,c=2/a,u=Math.max(Math.sqrt(Math.max(s*s-c*c/3-l*l/6,0)),.25*c);i!==null&&i.width!==a&&(i.dispose(),i=null),i===null&&(i=Zl(a,!1,!1),i.texture.minFilter=Xn);const f=this._getSourceTarget(e);this._blurMaterial===null&&(this._blurMaterial=bb());const h=this._blurMaterial.uniforms;return h.envMap.value=f.texture,h.falloff.value=-.5/(u*u),h.level.value=Math.log2(f.width/o),h.sourceSize.value=o,h.radius.value=a>16?Math.ceil(4*u/l):0,this._cubeMapGenerator.render(i,0,this._blurMaterial),i}dispose(){this._sourceTarget!==null&&this._sourceTarget.dispose(),this._blurMaterial!==null&&this._blurMaterial.dispose(),this._cubeMapGenerator.dispose()}_getSourceTarget(e){const t=e.image,r=e.mapping===Jr||e.mapping===bs?t[0].width||t[0].image.width:t.width/8,s=Math.min(Math.max(nf(r),Rd),Sb);return this._sourceTarget!==null&&this._sourceTarget.width!==s&&(this._sourceTarget.dispose(),this._sourceTarget=null),this._sourceTarget===null&&(this._sourceTarget=Zl(s,!0,!1)),this._cubeMapGenerator.fromTexture(e,this._sourceTarget),this._sourceTarget}}function bb(){return Aa("BackgroundBlur",{envMap:{value:null},falloff:{value:0},level:{value:0},sourceSize:{value:0},radius:{value:0}},`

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
	`)}const Je={common:{diffuse:{value:new bt(16777215)},opacity:{value:1},map:{value:null},mapTransform:{value:new vt},alphaMap:{value:null},alphaMapTransform:{value:new vt},alphaTest:{value:0}},specularmap:{specularMap:{value:null},specularMapTransform:{value:new vt}},envmap:{envMap:{value:null},envMapRotation:{value:new vt},reflectivity:{value:1},ior:{value:1.5},refractionRatio:{value:.98},dfgLUT:{value:null}},aomap:{aoMap:{value:null},aoMapIntensity:{value:1},aoMapTransform:{value:new vt}},lightmap:{lightMap:{value:null},lightMapIntensity:{value:1},lightMapTransform:{value:new vt}},bumpmap:{bumpMap:{value:null},bumpMapTransform:{value:new vt},bumpScale:{value:1}},normalmap:{normalMap:{value:null},normalMapTransform:{value:new vt},normalScale:{value:new ke(1,1)}},displacementmap:{displacementMap:{value:null},displacementMapTransform:{value:new vt},displacementScale:{value:1},displacementBias:{value:0}},emissivemap:{emissiveMap:{value:null},emissiveMapTransform:{value:new vt}},metalnessmap:{metalnessMap:{value:null},metalnessMapTransform:{value:new vt}},roughnessmap:{roughnessMap:{value:null},roughnessMapTransform:{value:new vt}},gradientmap:{gradientMap:{value:null}},fog:{fogDensity:{value:25e-5},fogNear:{value:1},fogFar:{value:2e3},fogColor:{value:new bt(16777215)}},lights:{ambientLightColor:{value:[]},sunLights:{value:[],properties:{direction:{},color:{}}},sunLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},sunShadowMatrix:{value:[]},sunShadowCascade:{value:[]},directionalLights:{value:[],properties:{direction:{},color:{}}},directionalLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},directionalShadowMatrix:{value:[]},spotLights:{value:[],properties:{color:{},position:{},direction:{},distance:{},coneCos:{},penumbraCos:{},decay:{}}},spotLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},spotLightMap:{value:[]},spotLightMatrix:{value:[]},pointLights:{value:[],properties:{color:{},position:{},decay:{},distance:{}}},pointLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{},shadowCameraNear:{},shadowCameraFar:{}}},pointShadowMatrix:{value:[]},hemisphereLights:{value:[],properties:{direction:{},skyColor:{},groundColor:{}}},rectAreaLights:{value:[],properties:{color:{},position:{},width:{},height:{}}},ltc_1:{value:null},ltc_2:{value:null},probesSH:{value:[]},probesMin:{value:[]},probesMax:{value:[]},probesResolution:{value:[]},probesIntensity:{value:[]}},points:{diffuse:{value:new bt(16777215)},opacity:{value:1},size:{value:1},scale:{value:1},map:{value:null},alphaMap:{value:null},alphaMapTransform:{value:new vt},alphaTest:{value:0},uvTransform:{value:new vt}},sprite:{diffuse:{value:new bt(16777215)},opacity:{value:1},center:{value:new ke(.5,.5)},rotation:{value:0},map:{value:null},mapTransform:{value:new vt},alphaMap:{value:null},alphaMapTransform:{value:new vt},alphaTest:{value:0}}},Hi={basic:{uniforms:Dn([Je.common,Je.specularmap,Je.envmap,Je.aomap,Je.lightmap,Je.fog]),vertexShader:xt.meshbasic_vert,fragmentShader:xt.meshbasic_frag},lambert:{uniforms:Dn([Je.common,Je.specularmap,Je.envmap,Je.aomap,Je.lightmap,Je.emissivemap,Je.bumpmap,Je.normalmap,Je.displacementmap,Je.fog,Je.lights,{emissive:{value:new bt(0)},envMapIntensity:{value:1}}]),vertexShader:xt.meshlambert_vert,fragmentShader:xt.meshlambert_frag},phong:{uniforms:Dn([Je.common,Je.specularmap,Je.envmap,Je.aomap,Je.lightmap,Je.emissivemap,Je.bumpmap,Je.normalmap,Je.displacementmap,Je.fog,Je.lights,{emissive:{value:new bt(0)},specular:{value:new bt(1118481)},shininess:{value:30},envMapIntensity:{value:1}}]),vertexShader:xt.meshphong_vert,fragmentShader:xt.meshphong_frag},standard:{uniforms:Dn([Je.common,Je.envmap,Je.aomap,Je.lightmap,Je.emissivemap,Je.bumpmap,Je.normalmap,Je.displacementmap,Je.roughnessmap,Je.metalnessmap,Je.fog,Je.lights,{emissive:{value:new bt(0)},roughness:{value:1},metalness:{value:0},envMapIntensity:{value:1}}]),vertexShader:xt.meshphysical_vert,fragmentShader:xt.meshphysical_frag},toon:{uniforms:Dn([Je.common,Je.aomap,Je.lightmap,Je.emissivemap,Je.bumpmap,Je.normalmap,Je.displacementmap,Je.gradientmap,Je.fog,Je.lights,{emissive:{value:new bt(0)}}]),vertexShader:xt.meshtoon_vert,fragmentShader:xt.meshtoon_frag},matcap:{uniforms:Dn([Je.common,Je.bumpmap,Je.normalmap,Je.displacementmap,Je.fog,{matcap:{value:null}}]),vertexShader:xt.meshmatcap_vert,fragmentShader:xt.meshmatcap_frag},points:{uniforms:Dn([Je.points,Je.fog]),vertexShader:xt.points_vert,fragmentShader:xt.points_frag},dashed:{uniforms:Dn([Je.common,Je.fog,{scale:{value:1},dashSize:{value:1},totalSize:{value:2}}]),vertexShader:xt.linedashed_vert,fragmentShader:xt.linedashed_frag},depth:{uniforms:Dn([Je.common,Je.displacementmap]),vertexShader:xt.depth_vert,fragmentShader:xt.depth_frag},normal:{uniforms:Dn([Je.common,Je.bumpmap,Je.normalmap,Je.displacementmap,{opacity:{value:1}}]),vertexShader:xt.meshnormal_vert,fragmentShader:xt.meshnormal_frag},sprite:{uniforms:Dn([Je.sprite,Je.fog]),vertexShader:xt.sprite_vert,fragmentShader:xt.sprite_frag},background:{uniforms:{uvTransform:{value:new vt},t2D:{value:null},backgroundIntensity:{value:1}},vertexShader:xt.background_vert,fragmentShader:xt.background_frag},backgroundCube:{uniforms:{envMap:{value:null},backgroundBlurriness:{value:0},backgroundIntensity:{value:1},backgroundRotation:{value:new vt}},vertexShader:xt.backgroundCube_vert,fragmentShader:xt.backgroundCube_frag},cube:{uniforms:{tCube:{value:null},tFlip:{value:-1},opacity:{value:1}},vertexShader:xt.cube_vert,fragmentShader:xt.cube_frag},equirect:{uniforms:{tEquirect:{value:null}},vertexShader:xt.equirect_vert,fragmentShader:xt.equirect_frag},distance:{uniforms:Dn([Je.common,Je.displacementmap,{referencePosition:{value:new K},nearDistance:{value:1},farDistance:{value:1e3}}]),vertexShader:xt.distance_vert,fragmentShader:xt.distance_frag},shadow:{uniforms:Dn([Je.lights,Je.fog,{color:{value:new bt(0)},opacity:{value:1}}]),vertexShader:xt.shadow_vert,fragmentShader:xt.shadow_frag}};Hi.physical={uniforms:Dn([Hi.standard.uniforms,{clearcoat:{value:0},clearcoatMap:{value:null},clearcoatMapTransform:{value:new vt},clearcoatNormalMap:{value:null},clearcoatNormalMapTransform:{value:new vt},clearcoatNormalScale:{value:new ke(1,1)},clearcoatRoughness:{value:0},clearcoatRoughnessMap:{value:null},clearcoatRoughnessMapTransform:{value:new vt},diffuseRoughness:{value:0},diffuseRoughnessMap:{value:null},diffuseRoughnessMapTransform:{value:new vt},dispersion:{value:0},retroreflectivity:{value:0},iridescence:{value:0},iridescenceMap:{value:null},iridescenceMapTransform:{value:new vt},iridescenceIOR:{value:1.3},iridescenceThicknessMinimum:{value:100},iridescenceThicknessMaximum:{value:400},iridescenceThicknessMap:{value:null},iridescenceThicknessMapTransform:{value:new vt},sheen:{value:0},sheenColor:{value:new bt(0)},sheenColorMap:{value:null},sheenColorMapTransform:{value:new vt},sheenRoughness:{value:1},sheenRoughnessMap:{value:null},sheenRoughnessMapTransform:{value:new vt},transmission:{value:0},transmissionMap:{value:null},transmissionMapTransform:{value:new vt},transmissionSamplerSize:{value:new ke},transmissionSamplerMap:{value:null},thickness:{value:0},thicknessMap:{value:null},thicknessMapTransform:{value:new vt},attenuationDistance:{value:0},attenuationColor:{value:new bt(0)},specularColor:{value:new bt(1,1,1)},specularColorMap:{value:null},specularColorMapTransform:{value:new vt},specularIntensity:{value:1},specularIntensityMap:{value:null},specularIntensityMapTransform:{value:new vt},anisotropyVector:{value:new ke},anisotropyMap:{value:null},anisotropyMapTransform:{value:new vt}}]),vertexShader:xt.meshphysical_vert,fragmentShader:xt.meshphysical_frag};const dl={r:0,b:0,g:0},wb=new Ft,av=new vt;av.set(-1,0,0,0,1,0,0,0,1);function Eb(n,e,t,i,r,s){const a=new bt(0);let o=r===!0?0:1,l,c,u=null,f=0,h=null,d=new WeakMap,g=null;function x(R){let T=R.isScene===!0?R.background:null;if(T&&T.isTexture){const _=T.mapping;(_===Jr||_===bs||_===Ml||_===Sl)&&R.backgroundBlurriness>0&&T.isPMREMTexture===!1?T=m(R):T=e.get(T)}return T}function m(R){const T=R.background;let _=d.get(R);_===void 0&&(_={texture:null,version:0,blurriness:0,renderTarget:null,onTextureDispose:function(){_.texture.removeEventListener("dispose",_.onTextureDispose),_.texture=null,_.renderTarget.dispose(),_.renderTarget=null}},d.set(R,_));const b=R.backgroundBlurriness;if(_.texture!==T||_.version!==T.pmremVersion||_.blurriness!==b){const F=T.image;if(!(F&&(T.isCubeTexture===!0?F.length===6&&F.includes(void 0)===!1:F.height>0)))return null;g===null&&(g=new yb(n)),_.renderTarget=g.fromTexture(T,b,_.renderTarget),_.texture!==T&&(_.texture!==null&&_.texture.removeEventListener("dispose",_.onTextureDispose),T.addEventListener("dispose",_.onTextureDispose),_.texture=T),_.version=T.pmremVersion,_.blurriness=b}return _.renderTarget.texture}function v(R){let T=!1;const _=x(R);_===null?w(a,o):_&&_.isColor&&(w(_,1),T=!0);const b=n.xr.getEnvironmentBlendMode();b==="additive"?t.buffers.color.setClear(0,0,0,1,s):b==="alpha-blend"&&t.buffers.color.setClear(0,0,0,0,s),(n.autoClear||T)&&(t.buffers.depth.setTest(!0),t.buffers.depth.setMask(!0),t.buffers.color.setMask(!0),n.clear(n.autoClearColor,n.autoClearDepth,n.autoClearStencil))}function M(R,T){const _=x(T);_&&_.isCubeTexture?(c===void 0&&(c=new xn(new Fn(1,1,1),new Fi({name:"BackgroundCubeMaterial",uniforms:pa(Hi.backgroundCube.uniforms),vertexShader:Hi.backgroundCube.vertexShader,fragmentShader:Hi.backgroundCube.fragmentShader,side:kn,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),c.geometry.deleteAttribute("normal"),c.geometry.deleteAttribute("uv"),c.onBeforeRender=function(b,F,C){this.matrixWorld.copyPosition(C.matrixWorld)},Object.defineProperty(c.material,"envMap",{get:function(){return this.uniforms.envMap.value}}),i.update(c)),c.material.uniforms.envMap.value=_,c.material.uniforms.backgroundBlurriness.value=T.backgroundBlurriness,c.material.uniforms.backgroundIntensity.value=T.backgroundIntensity,c.material.uniforms.backgroundRotation.value.setFromMatrix4(wb.makeRotationFromEuler(T.backgroundRotation)).transpose(),_.isRenderTargetTexture===!1&&c.material.uniforms.backgroundRotation.value.premultiply(av),c.material.toneMapped=Tt.getTransfer(_.colorSpace)!==Ot,(u!==_||f!==_.version||h!==n.toneMapping)&&(c.material.needsUpdate=!0,u=_,f=_.version,h=n.toneMapping),c.layers.enableAll(),R.unshift(c,c.geometry,c.material,0,0,null)):_&&_.isTexture&&(l===void 0&&(l=new xn(new gs(2,2),new Fi({name:"BackgroundMaterial",uniforms:pa(Hi.background.uniforms),vertexShader:Hi.background.vertexShader,fragmentShader:Hi.background.fragmentShader,side:ys,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),l.geometry.deleteAttribute("normal"),Object.defineProperty(l.material,"map",{get:function(){return this.uniforms.t2D.value}}),i.update(l)),l.material.uniforms.t2D.value=_,l.material.uniforms.backgroundIntensity.value=T.backgroundIntensity,l.material.toneMapped=Tt.getTransfer(_.colorSpace)!==Ot,_.matrixAutoUpdate===!0&&_.updateMatrix(),l.material.uniforms.uvTransform.value.copy(_.matrix),(u!==_||f!==_.version||h!==n.toneMapping)&&(l.material.needsUpdate=!0,u=_,f=_.version,h=n.toneMapping),l.layers.enableAll(),R.unshift(l,l.geometry,l.material,0,0,null))}function w(R,T){R.getRGB(dl,ev(n)),t.buffers.color.setClear(dl.r,dl.g,dl.b,T,s)}function S(){c!==void 0&&(c.geometry.dispose(),c.material.dispose(),c=void 0),l!==void 0&&(l.geometry.dispose(),l.material.dispose(),l=void 0),d=new WeakMap,g!==null&&(g.dispose(),g=null)}return{getClearColor:function(){return a},setClearColor:function(R,T=1){a.set(R),o=T,w(a,o)},getClearAlpha:function(){return o},setClearAlpha:function(R){o=R,w(a,o)},render:v,addToRenderList:M,dispose:S}}function Tb(n,e){const t=n.getParameter(n.MAX_VERTEX_ATTRIBS),i={},r=h(null);let s=r,a=!1;function o(I,U,D,O,k){let ne=!1;const H=f(I,O,D,U);s!==H&&(s=H,c(s.object)),ne=d(I,O,D,k),ne&&g(I,O,D,k),k!==null&&e.update(k,n.ELEMENT_ARRAY_BUFFER),(ne||a)&&(a=!1,S(I,U,D,O),k!==null&&n.bindBuffer(n.ELEMENT_ARRAY_BUFFER,e.get(k).buffer))}function l(){return n.createVertexArray()}function c(I){return n.bindVertexArray(I)}function u(I){return n.deleteVertexArray(I)}function f(I,U,D,O){const k=O.wireframe===!0;let ne=i[U.id];ne===void 0&&(ne={},i[U.id]=ne);const H=I.isInstancedMesh===!0?I.id:0;let fe=ne[H];fe===void 0&&(fe={},ne[H]=fe);let $=fe[D.id];$===void 0&&($={},fe[D.id]=$);let ae=$[k];return ae===void 0&&(ae=h(l()),$[k]=ae),ae}function h(I){const U=[],D=[],O=[];for(let k=0;k<t;k++)U[k]=0,D[k]=0,O[k]=0;return{geometry:null,program:null,wireframe:!1,newAttributes:U,enabledAttributes:D,attributeDivisors:O,object:I,attributes:{},index:null}}function d(I,U,D,O){const k=s.attributes,ne=U.attributes;let H=0;const fe=D.getAttributes();for(const $ in fe)if(fe[$].location>=0){const we=k[$];let ce=ne[$];if(ce===void 0&&($==="instanceMatrix"&&I.instanceMatrix&&(ce=I.instanceMatrix),$==="instanceColor"&&I.instanceColor&&(ce=I.instanceColor)),we===void 0||we.attribute!==ce||ce&&we.data!==ce.data)return!0;H++}return s.attributesNum!==H||s.index!==O}function g(I,U,D,O){const k={},ne=U.attributes;let H=0;const fe=D.getAttributes();for(const $ in fe)if(fe[$].location>=0){let we=ne[$];we===void 0&&($==="instanceMatrix"&&I.instanceMatrix&&(we=I.instanceMatrix),$==="instanceColor"&&I.instanceColor&&(we=I.instanceColor));const ce={};ce.attribute=we,we&&we.data&&(ce.data=we.data),k[$]=ce,H++}s.attributes=k,s.attributesNum=H,s.index=O}function x(){const I=s.newAttributes;for(let U=0,D=I.length;U<D;U++)I[U]=0}function m(I){v(I,0)}function v(I,U){const D=s.newAttributes,O=s.enabledAttributes,k=s.attributeDivisors;D[I]=1,O[I]===0&&(n.enableVertexAttribArray(I),O[I]=1),k[I]!==U&&(n.vertexAttribDivisor(I,U),k[I]=U)}function M(){const I=s.newAttributes,U=s.enabledAttributes;for(let D=0,O=U.length;D<O;D++)U[D]!==I[D]&&(n.disableVertexAttribArray(D),U[D]=0)}function w(I,U,D,O,k,ne,H){H===!0?n.vertexAttribIPointer(I,U,D,k,ne):n.vertexAttribPointer(I,U,D,O,k,ne)}function S(I,U,D,O){x();const k=O.attributes,ne=D.getAttributes(),H=U.defaultAttributeValues;for(const fe in ne){const $=ne[fe];if($.location>=0){let ae=k[fe];if(ae===void 0&&(fe==="instanceMatrix"&&I.instanceMatrix&&(ae=I.instanceMatrix),fe==="instanceColor"&&I.instanceColor&&(ae=I.instanceColor)),ae!==void 0){const we=ae.normalized,ce=ae.itemSize,ve=e.get(ae);if(ve===void 0)continue;const q=ve.buffer,ue=ve.type,de=ve.bytesPerElement,Se=ue===n.INT||ue===n.UNSIGNED_INT||ae.gpuType===Bf;if(ae.isInterleavedBufferAttribute){const B=ae.data,j=B.isInterleavedBuffer===!0?B.stride:B.itemSize,V=ae.offset;if(B.isInstancedInterleavedBuffer||B.isInstancedBufferAttribute){for(let Q=0;Q<$.locationSize;Q++)v($.location+Q,B.meshPerAttribute);I.isInstancedMesh!==!0&&O._maxInstanceCount===void 0&&(O._maxInstanceCount=B.meshPerAttribute*B.count)}else for(let Q=0;Q<$.locationSize;Q++)m($.location+Q);n.bindBuffer(n.ARRAY_BUFFER,q);for(let Q=0;Q<$.locationSize;Q++)w($.location+Q,ce/$.locationSize,ue,we,j*de,(V+ce/$.locationSize*Q)*de,Se)}else{if(ae.isInstancedBufferAttribute){for(let B=0;B<$.locationSize;B++)v($.location+B,ae.meshPerAttribute);I.isInstancedMesh!==!0&&O._maxInstanceCount===void 0&&(O._maxInstanceCount=ae.meshPerAttribute*ae.count)}else for(let B=0;B<$.locationSize;B++)m($.location+B);n.bindBuffer(n.ARRAY_BUFFER,q);for(let B=0;B<$.locationSize;B++)w($.location+B,ce/$.locationSize,ue,we,ce*de,ce/$.locationSize*B*de,Se)}}else if(H!==void 0){const we=H[fe];if(we!==void 0)switch(we.length){case 2:n.vertexAttrib2fv($.location,we);break;case 3:n.vertexAttrib3fv($.location,we);break;case 4:n.vertexAttrib4fv($.location,we);break;default:n.vertexAttrib1fv($.location,we)}}}}M()}function R(){F();for(const I in i){const U=i[I];for(const D in U){const O=U[D];for(const k in O){const ne=O[k];for(const H in ne)u(ne[H].object),delete ne[H];delete O[k]}}delete i[I]}}function T(I){if(i[I.id]===void 0)return;const U=i[I.id];for(const D in U){const O=U[D];for(const k in O){const ne=O[k];for(const H in ne)u(ne[H].object),delete ne[H];delete O[k]}}delete i[I.id]}function _(I){for(const U in i){const D=i[U];for(const O in D){const k=D[O];if(k[I.id]===void 0)continue;const ne=k[I.id];for(const H in ne)u(ne[H].object),delete ne[H];delete k[I.id]}}}function b(I){for(const U in i){const D=i[U],O=I.isInstancedMesh===!0?I.id:0,k=D[O];if(k!==void 0){for(const ne in k){const H=k[ne];for(const fe in H)u(H[fe].object),delete H[fe];delete k[ne]}delete D[O],Object.keys(D).length===0&&delete i[U]}}}function F(){C(),a=!0,s!==r&&(s=r,c(s.object))}function C(){r.geometry=null,r.program=null,r.wireframe=!1}return{setup:o,reset:F,resetDefaultState:C,dispose:R,releaseStatesOfGeometry:T,releaseStatesOfObject:b,releaseStatesOfProgram:_,initAttributes:x,enableAttribute:m,disableUnusedAttributes:M}}function Ab(n,e,t){let i;function r(l){i=l}function s(l,c){n.drawArrays(i,l,c),t.update(c,i,1)}function a(l,c,u){u!==0&&(n.drawArraysInstanced(i,l,c,u),t.update(c,i,u))}function o(l,c,u){if(u===0)return;e.get("WEBGL_multi_draw").multiDrawArraysWEBGL(i,l,0,c,0,u);let h=0;for(let d=0;d<u;d++)h+=c[d];t.update(h,i,1)}this.setMode=r,this.render=s,this.renderInstances=a,this.renderMultiDraw=o}function Rb(n,e,t,i){let r;function s(){if(r!==void 0)return r;if(e.has("EXT_texture_filter_anisotropic")===!0){const _=e.get("EXT_texture_filter_anisotropic");r=n.getParameter(_.MAX_TEXTURE_MAX_ANISOTROPY_EXT)}else r=0;return r}function a(_){return!(_!==Xi&&i.convert(_)!==n.getParameter(n.IMPLEMENTATION_COLOR_READ_FORMAT))}function o(_){const b=_===tr&&(e.has("EXT_color_buffer_half_float")||e.has("EXT_color_buffer_float"));return!(_!==ni&&_!==gi&&!b&&i.convert(_)!==n.getParameter(n.IMPLEMENTATION_COLOR_READ_TYPE))}function l(_){if(_==="highp"){if(n.getShaderPrecisionFormat(n.VERTEX_SHADER,n.HIGH_FLOAT).precision>0&&n.getShaderPrecisionFormat(n.FRAGMENT_SHADER,n.HIGH_FLOAT).precision>0)return"highp";_="mediump"}return _==="mediump"&&n.getShaderPrecisionFormat(n.VERTEX_SHADER,n.MEDIUM_FLOAT).precision>0&&n.getShaderPrecisionFormat(n.FRAGMENT_SHADER,n.MEDIUM_FLOAT).precision>0?"mediump":"lowp"}let c=t.precision!==void 0?t.precision:"highp";const u=l(c);u!==c&&(pt("WebGLRenderer:",c,"not supported, using",u,"instead."),c=u);const f=t.reversedDepthBuffer===!0&&e.has("EXT_clip_control"),h=t.logarithmicDepthBuffer===!0&&f===!1;t.reversedDepthBuffer===!0&&f===!1&&pt("WebGLRenderer: Unable to use reversed depth buffer due to missing EXT_clip_control extension. Fallback to default depth buffer."),t.logarithmicDepthBuffer===!0&&f===!0&&pt("WebGLRenderer: Logarithmic depth buffer is ignored when reversed depth buffer is enabled.");const d=n.getParameter(n.MAX_TEXTURE_IMAGE_UNITS),g=n.getParameter(n.MAX_VERTEX_TEXTURE_IMAGE_UNITS),x=n.getParameter(n.MAX_TEXTURE_SIZE),m=n.getParameter(n.MAX_CUBE_MAP_TEXTURE_SIZE),v=n.getParameter(n.MAX_VERTEX_ATTRIBS),M=n.getParameter(n.MAX_VERTEX_UNIFORM_VECTORS),w=n.getParameter(n.MAX_VARYING_VECTORS),S=n.getParameter(n.MAX_FRAGMENT_UNIFORM_VECTORS),R=n.getParameter(n.MAX_SAMPLES),T=n.getParameter(n.SAMPLES);return{isWebGL2:!0,getMaxAnisotropy:s,getMaxPrecision:l,textureFormatReadable:a,textureTypeReadable:o,precision:c,logarithmicDepthBuffer:h,reversedDepthBuffer:f,maxTextures:d,maxVertexTextures:g,maxTextureSize:x,maxCubemapSize:m,maxAttributes:v,maxVertexUniforms:M,maxVaryings:w,maxFragmentUniforms:S,maxSamples:R,samples:T}}function Cb(n){const e=this;let t=null,i=0,r=!1,s=!1;const a=new Ur,o=new vt,l={value:null,needsUpdate:!1};this.uniform=l,this.numPlanes=0,this.numIntersection=0,this.init=function(f,h){const d=f.length!==0||h||i!==0||r;return r=h,i=f.length,d},this.beginShadows=function(){s=!0,u(null)},this.endShadows=function(){s=!1},this.setGlobalState=function(f,h){t=u(f,h,0)},this.setState=function(f,h,d){const g=f.clippingPlanes,x=f.clipIntersection,m=f.clipShadows,v=n.get(f);if(!r||g===null||g.length===0||s&&!m)s?u(null):c();else{const M=s?0:i,w=M*4;let S=v.clippingState||null;l.value=S,S=u(g,h,w,d);for(let R=0;R!==w;++R)S[R]=t[R];v.clippingState=S,this.numIntersection=x?this.numPlanes:0,this.numPlanes+=M}};function c(){l.value!==t&&(l.value=t,l.needsUpdate=i>0),e.numPlanes=i,e.numIntersection=0}function u(f,h,d,g){const x=f!==null?f.length:0;let m=null;if(x!==0){if(m=l.value,g!==!0||m===null){const v=d+x*4,M=h.matrixWorldInverse;o.getNormalMatrix(M),(m===null||m.length<v)&&(m=new Float32Array(v));for(let w=0,S=d;w!==x;++w,S+=4)a.copy(f[w]).applyMatrix4(M,o),a.normal.toArray(m,S),m[S+3]=a.constant}l.value=m,l.needsUpdate=!0}return e.numPlanes=x,e.numIntersection=0,m}}const Cd=256,Pb=3,Lb=20,ov=256,lv=16,Ib=3,Nb=new K,Db=new bt;class bo{constructor(e){this._renderer=e,this._cubeSize=0,this._sourceTarget=null,this._cubeMapGenerator=new sv(e,"PMREM"),this._blurMaterial=null,this._ggxMaterial=null,this._integrationMaterial=null}fromScene(e,t=0,i=.1,r=100,s={}){const{size:a=256,position:o=Nb}=s,l=this._renderer;this._setSize(a);const c=this._allocateTarget(),u=this._getSourceTarget(!0);t>0&&(u.texture.mipmapsAutoUpdate=!1);const f=l.autoClear,h=l.autoClearColor,d=l.autoClearDepth,g=l.autoClearStencil,x=e.background;l.autoClear=!0,l.autoClearColor=!0,l.autoClearDepth=!0,l.autoClearStencil=!0,x===null&&(e.background=l.getClearColor(Db));const m=new eh(i,r,u);return m.position.copy(o),m.update(l,e),l.autoClear=f,l.autoClearColor=h,l.autoClearDepth=d,l.autoClearStencil=g,e.background=x,t>0&&(u.texture.mipmapsAutoUpdate=!0,this._blur(c,t)),this._applyPMREM(c),c}fromEquirectangular(e,t=null){return this._fromTexture(e,t)}fromCubemap(e,t=null){return this._fromTexture(e,t)}compileCubemapShader(){this._cubeMapGenerator.compileCubemapShader()}compileEquirectangularShader(){this._cubeMapGenerator.compileEquirectangularShader()}dispose(){this._sourceTarget!==null&&this._sourceTarget.dispose(),this._blurMaterial!==null&&this._blurMaterial.dispose(),this._ggxMaterial!==null&&this._ggxMaterial.dispose(),this._integrationMaterial!==null&&this._integrationMaterial.dispose(),this._cubeMapGenerator.dispose()}static lodToRoughness(e,t){return t>0?1-Math.sqrt(1-e/t):0}_setSize(e){this._cubeSize=Math.max(Cd,nf(e))}_fromTexture(e,t){e.mapping===Jr||e.mapping===bs?this._setSize(e.image.length===0?Cd:e.image[0].width||e.image[0].image.width):this._setSize(e.image.width/4);const i=t||this._allocateTarget();return this._cubeMapGenerator.fromTexture(e,this._getSourceTarget()),this._applyPMREM(i),i}_allocateTarget(){const e=this._cubeSize,t=Zl(e,!1,!1),i=Math.log2(e)-Pb;for(let r=0;r<=i;r++)t.texture.mipmaps.push({width:e>>r,height:e>>r});return t.texture.name="PMREM",t.texture.isPMREMTexture=!0,t}_getSourceTarget(e=!1){const t=this._cubeSize,i=this._sourceTarget;return(i===null||i.width!==t||e&&i.depthBuffer===!1)&&(i!==null&&i.dispose(),this._sourceTarget=Zl(t,!0,e)),this._sourceTarget}_applyPMREM(e){this._ggxMaterial===null&&(this._ggxMaterial=Ub(),this._integrationMaterial=Fb());const t=this._cubeSize,i=e.texture.mipmaps.length-1,r=this._ggxMaterial.uniforms;r.envMap.value=this._sourceTarget.texture;const s=this._integrationMaterial.uniforms;s.envMap.value=this._sourceTarget.texture,s.sourceLod.value=Math.log2(t/lv);for(let a=0;a<=i;a++){const o=bo.lodToRoughness(a,i);if(a>i-Ib)s.roughness.value=o,this._cubeMapGenerator.render(e,a,this._integrationMaterial);else{const l=o>0?Math.log2(t)+.5*Math.log2(6/(ov*Math.pow(o,4)))+.5:0;r.roughness.value=o,r.lodBias.value=l,this._cubeMapGenerator.render(e,a,this._ggxMaterial)}}}_blur(e,t){this._blurMaterial===null&&(this._blurMaterial=Ob());const i=this._blurMaterial,r=i.uniforms,s=this._sourceTarget;r.sigma.value=Math.min(t,Math.PI)/Math.SQRT2,r.envMap.value=s.texture,this._cubeMapGenerator.render(e,0,i),r.envMap.value=e.texture,this._cubeMapGenerator.render(s,0,i)}}function Ub(){return Aa("PMREMGGXConvolution",{envMap:{value:null},roughness:{value:0},lodBias:{value:0}},`

		#define GGX_SAMPLES ${ov}u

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
	`)}function Fb(){return Aa("PMREMGGXIntegration",{envMap:{value:null},roughness:{value:0},sourceLod:{value:0},sourceSize:{value:lv}},`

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
	`)}function Ob(){return Aa("PMREMSphericalGaussianBlur",{envMap:{value:null},sigma:{value:0}},`

		#define SAMPLES ${Lb}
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
	`)}function zb(n){let e=new WeakMap,t=new WeakMap,i=null;function r(h,d=!1){return h==null?null:d?a(h):s(h)}function s(h){if(h&&h.isTexture){const d=h.mapping;if(d===Ml||d===Sl)if(e.has(h)){const g=e.get(h).texture;return o(g,h.mapping)}else{const g=h.image;if(g&&g.height>0){const x=new th(g.height);return x.fromEquirectangularTexture(n,h),e.set(h,x),h.addEventListener("dispose",c),o(x.texture,h.mapping)}else return null}}return h}function a(h){if(h&&h.isTexture&&h.isPMREMTexture!==!0){const d=h.mapping,g=d===Ml||d===Sl,x=d===Jr||d===bs;if(g||x){let m=t.get(h);const v=m!==void 0?m.texture.pmremVersion:0;if(h.isRenderTargetTexture&&h.pmremVersion!==v)return i===null&&(i=new bo(n)),m=g?i.fromEquirectangular(h,m):i.fromCubemap(h,m),m.texture.pmremVersion=h.pmremVersion,t.set(h,m),m.texture;if(m!==void 0)return m.texture;{const M=h.image;return g&&M&&M.height>0||x&&M&&l(M)?(i===null&&(i=new bo(n)),m=g?i.fromEquirectangular(h):i.fromCubemap(h),m.texture.pmremVersion=h.pmremVersion,t.set(h,m),h.addEventListener("dispose",u),m.texture):null}}}return h}function o(h,d){return d===Ml?h.mapping=Jr:d===Sl&&(h.mapping=bs),h}function l(h){let d=0;const g=6;for(let x=0;x<g;x++)h[x]!==void 0&&d++;return d===g}function c(h){const d=h.target;d.removeEventListener("dispose",c);const g=e.get(d);g!==void 0&&(e.delete(d),g.dispose())}function u(h){const d=h.target;d.removeEventListener("dispose",u);const g=t.get(d);g!==void 0&&(t.delete(d),g.dispose())}function f(){e=new WeakMap,t=new WeakMap,i!==null&&(i.dispose(),i=null)}return{get:r,dispose:f}}function Bb(n){const e={};function t(i){if(e[i]!==void 0)return e[i];const r=n.getExtension(i);return e[i]=r,r}return{has:function(i){return t(i)!==null},init:function(){t("EXT_color_buffer_float"),t("WEBGL_clip_cull_distance"),t("OES_texture_float_linear"),t("EXT_color_buffer_half_float"),t("WEBGL_multisampled_render_to_texture"),t("WEBGL_render_shared_exponent")},get:function(i){const r=t(i);return r===null&&vr("WebGLRenderer: "+i+" extension not supported."),r}}}function kb(n,e,t,i){const r={},s=new WeakMap,a=new FinalizationRegistry(g=>delete r[g]);function o(g){l(g.target)}function l(g){g.index!==null&&e.remove(g.index);for(const m in g.attributes)e.remove(g.attributes[m]);g.removeEventListener("dispose",o),delete r[g.id],a.unregister(g);const x=s.get(g);x&&(e.remove(x),s.delete(g)),i.releaseStatesOfGeometry(g),g.isInstancedBufferGeometry===!0&&delete g._maxInstanceCount,t.memory.geometries--}function c(g,x){return r[x.id]!==void 0||(x.addEventListener("dispose",o),r[x.id]=new WeakRef(x),a.register(x,x.id,x),t.memory.geometries++),x}function u(g){const x=g.attributes;for(const m in x)e.update(x[m],n.ARRAY_BUFFER)}function f(g){const x=g.index,m=g.attributes.position;let v=0;if(m===void 0)return;const M=x!==null?x.count:m.count-1,w=m.count>=65535?Fm:Um,S=new w(Math.ceil(M/3)*6,1),R=S.array;if(x!==null){const _=x.array;v=x.version;for(let b=0,F=0;b<M;b+=3){const C=_[b+0],I=_[b+1],U=_[b+2];R[F++]=C,R[F++]=I,R[F++]=I,R[F++]=U,R[F++]=U,R[F++]=C}}else{v=m.version;for(let _=0,b=0;_<M;_+=3){const F=_+0,C=_+1,I=_+2;R[b++]=F,R[b++]=C,R[b++]=C,R[b++]=I,R[b++]=I,R[b++]=F}}S.version=v;const T=s.get(g);T&&e.remove(T),s.set(g,S)}function h(g){const x=s.get(g);if(x){const m=g.index;m!==null&&x.version<m.version&&f(g)}else f(g);return s.get(g)}function d(){for(const g in r){const x=r[g].deref();x!==void 0&&l(x)}}return{get:c,update:u,getWireframeAttribute:h,dispose:d}}function Gb(n,e,t){let i;function r(f){i=f}let s,a;function o(f){s=f.type,a=f.bytesPerElement}function l(f,h){n.drawElements(i,h,s,f*a),t.update(h,i,1)}function c(f,h,d){d!==0&&(n.drawElementsInstanced(i,h,s,f*a,d),t.update(h,i,d))}function u(f,h,d){if(d===0)return;e.get("WEBGL_multi_draw").multiDrawElementsWEBGL(i,h,0,s,f,0,d);let x=0;for(let m=0;m<d;m++)x+=h[m];t.update(x,i,1)}this.setMode=r,this.setIndex=o,this.render=l,this.renderInstances=c,this.renderMultiDraw=u}function Hb(n){const e={geometries:0,textures:0},t={frame:0,calls:0,triangles:0,points:0,lines:0};function i(s,a,o){switch(t.calls++,a){case n.TRIANGLES:t.triangles+=o*(s/3);break;case n.LINES:t.lines+=o*(s/2);break;case n.LINE_STRIP:t.lines+=o*(s-1);break;case n.LINE_LOOP:t.lines+=o*s;break;case n.POINTS:t.points+=o*s;break;default:Ct("WebGLInfo: Unknown draw mode:",a);break}}function r(){t.calls=0,t.triangles=0,t.points=0,t.lines=0}return{memory:e,render:t,programs:null,autoReset:!0,reset:r,update:i}}function Vb(n,e,t){const i=new WeakMap,r=new Zt;function s(a,o,l){const c=a.morphTargetInfluences,u=o.morphAttributes.position||o.morphAttributes.normal||o.morphAttributes.color,f=u!==void 0?u.length:0;let h=i.get(o);if(h===void 0||h.count!==f){let C=function(){b.dispose(),i.delete(o),o.removeEventListener("dispose",C)};var d=C;h!==void 0&&h.texture.dispose();const g=o.morphAttributes.position!==void 0,x=o.morphAttributes.normal!==void 0,m=o.morphAttributes.color!==void 0,v=o.morphAttributes.position||[],M=o.morphAttributes.normal||[],w=o.morphAttributes.color||[];let S=0;g===!0&&(S=1),x===!0&&(S=2),m===!0&&(S=3);let R=o.attributes.position.count*S,T=1;R>e.maxTextureSize&&(T=Math.ceil(R/e.maxTextureSize),R=e.maxTextureSize);const _=new Float32Array(R*T*4*f),b=new Lm(_,R,T,f);b.type=gi,b.needsUpdate=!0;const F=S*4;for(let I=0;I<f;I++){const U=v[I],D=M[I],O=w[I],k=R*T*4*I;for(let ne=0;ne<U.count;ne++){const H=ne*F;g===!0&&(r.fromBufferAttribute(U,ne),_[k+H+0]=r.x,_[k+H+1]=r.y,_[k+H+2]=r.z,_[k+H+3]=0),x===!0&&(r.fromBufferAttribute(D,ne),_[k+H+4]=r.x,_[k+H+5]=r.y,_[k+H+6]=r.z,_[k+H+7]=0),m===!0&&(r.fromBufferAttribute(O,ne),_[k+H+8]=r.x,_[k+H+9]=r.y,_[k+H+10]=r.z,_[k+H+11]=O.itemSize===4?r.w:1)}}h={count:f,texture:b,size:new ke(R,T)},i.set(o,h),o.addEventListener("dispose",C)}if(a.isInstancedMesh===!0&&a.morphTexture!==null)l.getUniforms().setValue(n,"morphTexture",a.morphTexture,t);else{let g=0;for(let m=0;m<c.length;m++)g+=c[m];const x=o.morphTargetsRelative?1:1-g;l.getUniforms().setValue(n,"morphTargetBaseInfluence",x),l.getUniforms().setValue(n,"morphTargetInfluences",c)}l.getUniforms().setValue(n,"morphTargetsTexture",h.texture,t),l.getUniforms().setValue(n,"morphTargetsTextureSize",h.size)}return{update:s}}function Wb(n,e,t,i,r){let s=new WeakMap;function a(c){const u=r.render.frame,f=c.geometry,h=e.get(c,f);if(s.get(h)!==u&&(e.update(h),s.set(h,u)),c.isInstancedMesh&&(c.hasEventListener("dispose",l)===!1&&c.addEventListener("dispose",l),s.get(c)!==u&&(t.update(c.instanceMatrix,n.ARRAY_BUFFER),c.instanceColor!==null&&t.update(c.instanceColor,n.ARRAY_BUFFER),s.set(c,u))),c.isSkinnedMesh){const d=c.skeleton;s.get(d)!==u&&(d.update(),s.set(d,u))}return h}function o(){s=new WeakMap}function l(c){const u=c.target;u.removeEventListener("dispose",l),i.releaseStatesOfObject(u),t.remove(u.instanceMatrix),u.instanceColor!==null&&t.remove(u.instanceColor)}return{update:a,dispose:o}}const Xb={[fm]:"LINEAR_TONE_MAPPING",[hm]:"REINHARD_TONE_MAPPING",[dm]:"CINEON_TONE_MAPPING",[zf]:"ACES_FILMIC_TONE_MAPPING",[mm]:"AGX_TONE_MAPPING",[vm]:"NEUTRAL_TONE_MAPPING",[pm]:"CUSTOM_TONE_MAPPING"};function qb(n,e,t,i,r,s){const a=new Zi(e,t,{type:n,depthBuffer:r,stencilBuffer:s,samples:i?4:0,storeMultisampledDepthBuffer:!1,storeMultisampledStencilBuffer:!1,resolveDepthBuffer:!1,resolveStencilBuffer:!1});let o=null,l=null,c=null;const u=new Ln;u.setAttribute("position",new Ht([-1,3,0,-1,-1,0,3,-1,0],3)),u.setAttribute("uv",new Ht([0,2,0,0,2,0],2));const f=new P1({uniforms:{tDiffuse:{value:null}},vertexShader:`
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
			}`,depthTest:!1,depthWrite:!1}),h=new xn(u,f),d=new iv(-1,1,1,-1,0,1);let g=null,x=null,m=!1,v,M=null,w=[],S=!1,R=performance.now();this.setSize=function(T,_){a.setSize(T,_),o!==null&&o.setSize(T,_),l!==null&&l.setSize(T,_);for(let b=0;b<w.length;b++){const F=w[b];F.setSize&&F.setSize(T,_)}},this.setEffects=function(T){w=T,S=w.length>0&&w[0].isRenderPass===!0;const _=a.width,b=a.height;w.length>0&&o===null&&(o=new Zi(_,b,{type:tr,depthBuffer:!1,stencilBuffer:!1}),l=new Zi(_,b,{type:tr,depthBuffer:!1,stencilBuffer:!1}));const F=r===!0&&w.some(C=>C.needsDepthTexture===!0);F!==(a.depthTexture!==null)&&(F===!0&&c===null&&(c=new ha(_,b),s===!0&&(c.format=dr,c.type=fa)),a.dispose(),a.depthTexture=F?c:null,a.resolveDepthBuffer=F,a.storeMultisampledDepthBuffer=F);for(let C=0;C<w.length;C++){const I=w[C];I.setSize&&I.setSize(_,b),F&&I.needsDepthTexture===!0&&I.setDepthTexture&&I.setDepthTexture(c)}},this.begin=function(T,_){if(m||T.toneMapping===gr&&w.length===0)return!1;if(M=_,_!==null){const b=_.width,F=_.height;(a.width!==b||a.height!==F)&&this.setSize(b,F)}return S===!1&&T.setRenderTarget(a),v=T.toneMapping,T.toneMapping=gr,!0},this.hasRenderPass=function(){return S},this.end=function(T){T.toneMapping=v,m=!0;const _=performance.now(),b=(_-R)/1e3;R=_;let F=a,C=o;for(let I=0;I<w.length;I++){const U=w[I];U.enabled!==!1&&(U.render(T,C,F,b),U.needsSwap!==!1&&(F=C,C=C===o?l:o))}if(g!==T.outputColorSpace||x!==T.toneMapping){g=T.outputColorSpace,x=T.toneMapping,f.defines={},Tt.getTransfer(g)===Ot&&(f.defines.SRGB_TRANSFER="");const I=Xb[x];I&&(f.defines[I]=""),f.needsUpdate=!0}f.uniforms.tDiffuse.value=F.texture,T.setRenderTarget(M),T.render(h,d),M=null,m=!1},this.isCompositing=function(){return m},this.dispose=function(){a.dispose(),o!==null&&o.dispose(),l!==null&&l.dispose(),c!==null&&c.dispose(),u.dispose(),f.dispose()}}const cv=new Pn,uv=new ha(1,1),fv=new Wm(1),hv=new Lm,dv=new TM,pv=new Vm,Pd=[],Ld=[],Id=new Float32Array(16),Nd=new Float32Array(9),Dd=new Float32Array(4);function Ra(n,e,t){const i=n[0];if(i<=0||i>0)return n;const r=e*t;let s=Pd[r];if(s===void 0&&(s=new Float32Array(r),Pd[r]=s),e!==0){i.toArray(s,0);for(let a=1,o=0;a!==e;++a)o+=t,n[a].toArray(s,o)}return s}function dn(n,e){if(n.length!==e.length)return!1;for(let t=0,i=n.length;t<i;t++)if(n[t]!==e[t])return!1;return!0}function pn(n,e){for(let t=0,i=e.length;t<i;t++)n[t]=e[t]}function rc(n,e){let t=Ld[e];t===void 0&&(t=new Int32Array(e),Ld[e]=t);for(let i=0;i!==e;++i)t[i]=n.allocateTextureUnit();return t}function Yb(n,e){const t=this.cache;t[0]!==e&&(n.uniform1f(this.addr,e),t[0]=e)}function Zb(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(n.uniform2f(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(dn(t,e))return;n.uniform2fv(this.addr,e),pn(t,e)}}function Jb(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(n.uniform3f(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else if(e.r!==void 0)(t[0]!==e.r||t[1]!==e.g||t[2]!==e.b)&&(n.uniform3f(this.addr,e.r,e.g,e.b),t[0]=e.r,t[1]=e.g,t[2]=e.b);else{if(dn(t,e))return;n.uniform3fv(this.addr,e),pn(t,e)}}function Kb(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(n.uniform4f(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(dn(t,e))return;n.uniform4fv(this.addr,e),pn(t,e)}}function $b(n,e){const t=this.cache,i=e.elements;if(i===void 0){if(dn(t,e))return;n.uniformMatrix2fv(this.addr,!1,e),pn(t,e)}else{if(dn(t,i))return;Dd.set(i),n.uniformMatrix2fv(this.addr,!1,Dd),pn(t,i)}}function Qb(n,e){const t=this.cache,i=e.elements;if(i===void 0){if(dn(t,e))return;n.uniformMatrix3fv(this.addr,!1,e),pn(t,e)}else{if(dn(t,i))return;Nd.set(i),n.uniformMatrix3fv(this.addr,!1,Nd),pn(t,i)}}function jb(n,e){const t=this.cache,i=e.elements;if(i===void 0){if(dn(t,e))return;n.uniformMatrix4fv(this.addr,!1,e),pn(t,e)}else{if(dn(t,i))return;Id.set(i),n.uniformMatrix4fv(this.addr,!1,Id),pn(t,i)}}function ew(n,e){const t=this.cache;e=Number(e),t[0]!==e&&(n.uniform1i(this.addr,e),t[0]=e)}function tw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(n.uniform2i(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(dn(t,e))return;n.uniform2iv(this.addr,e),pn(t,e)}}function nw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(n.uniform3i(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(dn(t,e))return;n.uniform3iv(this.addr,e),pn(t,e)}}function iw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(n.uniform4i(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(dn(t,e))return;n.uniform4iv(this.addr,e),pn(t,e)}}function rw(n,e){const t=this.cache;t[0]!==e&&(n.uniform1ui(this.addr,e),t[0]=e)}function sw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(n.uniform2ui(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(dn(t,e))return;n.uniform2uiv(this.addr,e),pn(t,e)}}function aw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(n.uniform3ui(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(dn(t,e))return;n.uniform3uiv(this.addr,e),pn(t,e)}}function ow(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(n.uniform4ui(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(dn(t,e))return;n.uniform4uiv(this.addr,e),pn(t,e)}}function sc(n){return n.version===0&&(n.compareFunction=Tm,n.needsUpdate=!0),n}function lw(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r);let s;this.type===n.SAMPLER_2D_SHADOW?s=sc(uv):s=cv,t.setTexture2D(e||s,r)}function cw(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r),t.setTexture3D(e||dv,r)}function uw(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r);let s;this.type===n.SAMPLER_CUBE_SHADOW?s=sc(fv):s=pv,t.setTextureCube(e||s,r)}function fw(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r),t.setTexture2DArray(e||hv,r)}function hw(n){switch(n){case 5126:return Yb;case 35664:return Zb;case 35665:return Jb;case 35666:return Kb;case 35674:return $b;case 35675:return Qb;case 35676:return jb;case 5124:case 35670:return ew;case 35667:case 35671:return tw;case 35668:case 35672:return nw;case 35669:case 35673:return iw;case 5125:return rw;case 36294:return sw;case 36295:return aw;case 36296:return ow;case 35678:case 36198:case 36298:case 36306:case 35682:return lw;case 35679:case 36299:case 36307:return cw;case 35680:case 36300:case 36308:case 36293:return uw;case 36289:case 36303:case 36311:case 36292:return fw}}function dw(n,e){n.uniform1fv(this.addr,e)}function pw(n,e){const t=Ra(e,this.size,2);n.uniform2fv(this.addr,t)}function mw(n,e){const t=Ra(e,this.size,3);n.uniform3fv(this.addr,t)}function vw(n,e){const t=Ra(e,this.size,4);n.uniform4fv(this.addr,t)}function gw(n,e){const t=Ra(e,this.size,4);n.uniformMatrix2fv(this.addr,!1,t)}function _w(n,e){const t=Ra(e,this.size,9);n.uniformMatrix3fv(this.addr,!1,t)}function xw(n,e){const t=Ra(e,this.size,16);n.uniformMatrix4fv(this.addr,!1,t)}function Mw(n,e){n.uniform1iv(this.addr,e)}function Sw(n,e){n.uniform2iv(this.addr,e)}function yw(n,e){n.uniform3iv(this.addr,e)}function bw(n,e){n.uniform4iv(this.addr,e)}function ww(n,e){n.uniform1uiv(this.addr,e)}function Ew(n,e){n.uniform2uiv(this.addr,e)}function Tw(n,e){n.uniform3uiv(this.addr,e)}function Aw(n,e){n.uniform4uiv(this.addr,e)}function Rw(n,e,t){const i=this.cache,r=e.length,s=rc(t,r);dn(i,s)||(n.uniform1iv(this.addr,s),pn(i,s));let a;this.type===n.SAMPLER_2D_SHADOW?a=sc(uv):a=cv;for(let o=0;o!==r;++o)t.setTexture2D(e[o]||a,s[o])}function Cw(n,e,t){const i=this.cache,r=e.length,s=rc(t,r);dn(i,s)||(n.uniform1iv(this.addr,s),pn(i,s));for(let a=0;a!==r;++a)t.setTexture3D(e[a]||dv,s[a])}function Pw(n,e,t){const i=this.cache,r=e.length,s=rc(t,r);dn(i,s)||(n.uniform1iv(this.addr,s),pn(i,s));let a;this.type===n.SAMPLER_CUBE_SHADOW?a=sc(fv):a=pv;for(let o=0;o!==r;++o)t.setTextureCube(e[o]||a,s[o])}function Lw(n,e,t){const i=this.cache,r=e.length,s=rc(t,r);dn(i,s)||(n.uniform1iv(this.addr,s),pn(i,s));for(let a=0;a!==r;++a)t.setTexture2DArray(e[a]||hv,s[a])}function Iw(n){switch(n){case 5126:return dw;case 35664:return pw;case 35665:return mw;case 35666:return vw;case 35674:return gw;case 35675:return _w;case 35676:return xw;case 5124:case 35670:return Mw;case 35667:case 35671:return Sw;case 35668:case 35672:return yw;case 35669:case 35673:return bw;case 5125:return ww;case 36294:return Ew;case 36295:return Tw;case 36296:return Aw;case 35678:case 36198:case 36298:case 36306:case 35682:return Rw;case 35679:case 36299:case 36307:return Cw;case 35680:case 36300:case 36308:case 36293:return Pw;case 36289:case 36303:case 36311:case 36292:return Lw}}class Nw{constructor(e,t,i){this.id=e,this.addr=i,this.cache=[],this.type=t.type,this.setValue=hw(t.type)}}class Dw{constructor(e,t,i){this.id=e,this.addr=i,this.cache=[],this.type=t.type,this.size=t.size,this.setValue=Iw(t.type)}}class Uw{constructor(e){this.id=e,this.seq=[],this.map={}}setValue(e,t,i){const r=this.seq;for(let s=0,a=r.length;s!==a;++s){const o=r[s];o.setValue(e,t[o.id],i)}}}const Zc=/(\w+)(\])?(\[|\.)?/g;function Ud(n,e){n.seq.push(e),n.map[e.id]=e}function Fw(n,e,t){const i=n.name,r=i.length;for(Zc.lastIndex=0;;){const s=Zc.exec(i),a=Zc.lastIndex;let o=s[1];const l=s[2]==="]",c=s[3];if(l&&(o=o|0),c===void 0||c==="["&&a+2===r){Ud(t,c===void 0?new Nw(o,n,e):new Dw(o,n,e));break}else{let f=t.map[o];f===void 0&&(f=new Uw(o),Ud(t,f)),t=f}}}class Tl{constructor(e,t){this.seq=[],this.map={};const i=e.getProgramParameter(t,e.ACTIVE_UNIFORMS);for(let a=0;a<i;++a){const o=e.getActiveUniform(t,a),l=e.getUniformLocation(t,o.name);Fw(o,l,this)}const r=[],s=[];for(const a of this.seq)a.type===e.SAMPLER_2D_SHADOW||a.type===e.SAMPLER_CUBE_SHADOW||a.type===e.SAMPLER_2D_ARRAY_SHADOW?r.push(a):s.push(a);r.length>0&&(this.seq=r.concat(s))}setValue(e,t,i,r){const s=this.map[t];s!==void 0&&s.setValue(e,i,r)}setOptional(e,t,i){const r=t[i];r!==void 0&&this.setValue(e,i,r)}static upload(e,t,i,r){for(let s=0,a=t.length;s!==a;++s){const o=t[s],l=i[o.id];l.needsUpdate!==!1&&o.setValue(e,l.value,r)}}static seqWithValue(e,t){const i=[];for(let r=0,s=e.length;r!==s;++r){const a=e[r];a.id in t&&i.push(a)}return i}}function Fd(n,e,t){const i=n.createShader(e);return n.shaderSource(i,t),n.compileShader(i),i}const Ow=37297;let zw=0;function Bw(n,e){const t=n.split(`
`),i=[],r=Math.max(e-6,0),s=Math.min(e+6,t.length);for(let a=r;a<s;a++){const o=a+1;i.push(`${o===e?">":" "} ${o}: ${t[a]}`)}return i.join(`
`)}const Od=new vt;function kw(n){Tt._getMatrix(Od,Tt.workingColorSpace,n);const e=`mat3( ${Od.elements.map(t=>t.toFixed(4))} )`;switch(Tt.getTransfer(n)){case Hl:return[e,"LinearTransferOETF"];case Ot:return[e,"sRGBTransferOETF"];default:return pt("WebGLProgram: Unsupported color space: ",n),[e,"LinearTransferOETF"]}}function zd(n,e,t){const i=n.getShaderParameter(e,n.COMPILE_STATUS),s=(n.getShaderInfoLog(e)||"").trim();if(i&&s==="")return"";const a=/ERROR: 0:(\d+)/.exec(s);if(a){const o=parseInt(a[1]);return t.toUpperCase()+`

`+s+`

`+Bw(n.getShaderSource(e),o)}else return s}function Gw(n,e){const t=kw(e);return[`vec4 ${n}( vec4 value ) {`,`	return ${t[1]}( vec4( ${t[0]} * value.rgb, value.a ) );`,"}"].join(`
`)}const Hw={[fm]:"Linear",[hm]:"Reinhard",[dm]:"Cineon",[zf]:"ACESFilmic",[mm]:"AgX",[vm]:"Neutral",[pm]:"Custom"};function Vw(n,e){const t=Hw[e];return t===void 0?(pt("WebGLProgram: Unsupported toneMapping:",e),"vec3 "+n+"( vec3 color ) { return LinearToneMapping( color ); }"):"vec3 "+n+"( vec3 color ) { return "+t+"ToneMapping( color ); }"}const pl=new K;function Ww(){Tt.getLuminanceCoefficients(pl);const n=pl.x.toFixed(4),e=pl.y.toFixed(4),t=pl.z.toFixed(4);return["float luminance( const in vec3 rgb ) {",`	const vec3 weights = vec3( ${n}, ${e}, ${t} );`,"	return dot( weights, rgb );","}"].join(`
`)}function Xw(n){return[n.extensionClipCullDistance?"#extension GL_ANGLE_clip_cull_distance : require":"",n.extensionMultiDraw?"#extension GL_ANGLE_multi_draw : require":""].filter($a).join(`
`)}function qw(n){const e=[];for(const t in n){const i=n[t];i!==!1&&e.push("#define "+t+" "+i)}return e.join(`
`)}function Yw(n,e){const t={},i=n.getProgramParameter(e,n.ACTIVE_ATTRIBUTES);for(let r=0;r<i;r++){const s=n.getActiveAttrib(e,r),a=s.name;let o=1;s.type===n.FLOAT_MAT2&&(o=2),s.type===n.FLOAT_MAT3&&(o=3),s.type===n.FLOAT_MAT4&&(o=4),t[a]={type:s.type,location:n.getAttribLocation(e,a),locationSize:o}}return t}function $a(n){return n!==""}function Bd(n,e){const t=e.numSpotLightShadows+e.numSpotLightMaps-e.numSpotLightShadowsWithMaps;return n.replace(/NUM_SUN_LIGHTS/g,e.numSunLights).replace(/NUM_DIR_LIGHTS/g,e.numDirLights).replace(/NUM_SPOT_LIGHTS/g,e.numSpotLights).replace(/NUM_SPOT_LIGHT_MAPS/g,e.numSpotLightMaps).replace(/NUM_SPOT_LIGHT_COORDS/g,t).replace(/NUM_RECT_AREA_LIGHTS/g,e.numRectAreaLights).replace(/NUM_POINT_LIGHTS/g,e.numPointLights).replace(/NUM_HEMI_LIGHTS/g,e.numHemiLights).replace(/NUM_SUN_LIGHT_SHADOWS/g,e.numSunLightShadows).replace(/NUM_DIR_LIGHT_SHADOWS/g,e.numDirLightShadows).replace(/NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS/g,e.numSpotLightShadowsWithMaps).replace(/NUM_SPOT_LIGHT_SHADOWS/g,e.numSpotLightShadows).replace(/NUM_POINT_LIGHT_SHADOWS/g,e.numPointLightShadows).replace(/NUM_LIGHT_PROBE_GRIDS/g,e.numLightProbeGrids)}function kd(n,e){return n.replace(/NUM_CLIPPING_PLANES/g,e.numClippingPlanes).replace(/UNION_CLIPPING_PLANES/g,e.numClippingPlanes-e.numClipIntersection)}const Zw=/^[ \t]*#include +<([\w\d./]+)>/gm;function cf(n){return n.replace(Zw,Jw)}function Jw(n,e){const t=xt[e];if(t===void 0)throw new Error("THREE.WebGLProgram: Can not resolve #include <"+e+">");return cf(t)}const Kw=/#pragma unroll_loop_start\s+for\s*\(\s*int\s+i\s*=\s*(\d+)\s*;\s*i\s*<\s*(\d+)\s*;\s*i\s*\+\+\s*\)\s*{([\s\S]+?)}\s+#pragma unroll_loop_end/g;function Gd(n){return n.replace(Kw,$w)}function $w(n,e,t,i){let r="";for(let s=parseInt(e);s<parseInt(t);s++)r+=i.replace(/\[\s*i\s*\]/g,"[ "+s+" ]").replace(/UNROLLED_LOOP_INDEX/g,s);return r}function Hd(n){let e=`precision ${n.precision} float;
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
#define LOW_PRECISION`),e}const Qw={[xl]:"SHADOWMAP_TYPE_PCF",[Za]:"SHADOWMAP_TYPE_VSM"};function jw(n){return Qw[n.shadowMapType]||"SHADOWMAP_TYPE_BASIC"}const eE={[bs]:"ENVMAP_MODE_REFRACTION"};function tE(n){return n.envMap===!1?"ENVMAP_MODE_REFLECTION":eE[n.envMapMode]||"ENVMAP_MODE_REFLECTION"}const nE={[Of]:"ENVMAP_BLENDING_MULTIPLY",[sM]:"ENVMAP_BLENDING_MIX",[aM]:"ENVMAP_BLENDING_ADD"};function iE(n){return n.envMap===!1?"ENVMAP_BLENDING_NONE":nE[n.combine]||"ENVMAP_BLENDING_NONE"}function rE(n,e,t,i){const r=n.getContext(),s=t.defines;let a=t.vertexShader,o=t.fragmentShader;const l=jw(t),c=t.envMapPMREM===!0?"ENVMAP_TYPE_PMREM":"ENVMAP_TYPE_CUBE",u=tE(t),f=iE(t),h=Xw(t),d=qw(s),g=r.createProgram();let x,m,v=t.glslVersion?"#version "+t.glslVersion+`
`:"";t.isRawShaderMaterial?(x=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,d].filter($a).join(`
`),x.length>0&&(x+=`
`),m=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,d].filter($a).join(`
`),m.length>0&&(m+=`
`)):(x=[Hd(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,d,t.extensionClipCullDistance?"#define USE_CLIP_DISTANCE":"",t.batching?"#define USE_BATCHING":"",t.batchingColor?"#define USE_BATCHING_COLOR":"",t.instancing?"#define USE_INSTANCING":"",t.instancingColor?"#define USE_INSTANCING_COLOR":"",t.instancingMorph?"#define USE_INSTANCING_MORPH":"",t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.map?"#define USE_MAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+u:"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.displacementMap?"#define USE_DISPLACEMENTMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.diffuseRoughnessMap?"#define USE_DIFFUSE_ROUGHNESSMAP":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.mapUv?"#define MAP_UV "+t.mapUv:"",t.alphaMapUv?"#define ALPHAMAP_UV "+t.alphaMapUv:"",t.lightMapUv?"#define LIGHTMAP_UV "+t.lightMapUv:"",t.aoMapUv?"#define AOMAP_UV "+t.aoMapUv:"",t.emissiveMapUv?"#define EMISSIVEMAP_UV "+t.emissiveMapUv:"",t.bumpMapUv?"#define BUMPMAP_UV "+t.bumpMapUv:"",t.normalMapUv?"#define NORMALMAP_UV "+t.normalMapUv:"",t.displacementMapUv?"#define DISPLACEMENTMAP_UV "+t.displacementMapUv:"",t.metalnessMapUv?"#define METALNESSMAP_UV "+t.metalnessMapUv:"",t.roughnessMapUv?"#define ROUGHNESSMAP_UV "+t.roughnessMapUv:"",t.anisotropyMapUv?"#define ANISOTROPYMAP_UV "+t.anisotropyMapUv:"",t.clearcoatMapUv?"#define CLEARCOATMAP_UV "+t.clearcoatMapUv:"",t.clearcoatNormalMapUv?"#define CLEARCOAT_NORMALMAP_UV "+t.clearcoatNormalMapUv:"",t.clearcoatRoughnessMapUv?"#define CLEARCOAT_ROUGHNESSMAP_UV "+t.clearcoatRoughnessMapUv:"",t.diffuseRoughnessMapUv?"#define DIFFUSE_ROUGHNESSMAP_UV "+t.diffuseRoughnessMapUv:"",t.iridescenceMapUv?"#define IRIDESCENCEMAP_UV "+t.iridescenceMapUv:"",t.iridescenceThicknessMapUv?"#define IRIDESCENCE_THICKNESSMAP_UV "+t.iridescenceThicknessMapUv:"",t.sheenColorMapUv?"#define SHEEN_COLORMAP_UV "+t.sheenColorMapUv:"",t.sheenRoughnessMapUv?"#define SHEEN_ROUGHNESSMAP_UV "+t.sheenRoughnessMapUv:"",t.specularMapUv?"#define SPECULARMAP_UV "+t.specularMapUv:"",t.specularColorMapUv?"#define SPECULAR_COLORMAP_UV "+t.specularColorMapUv:"",t.specularIntensityMapUv?"#define SPECULAR_INTENSITYMAP_UV "+t.specularIntensityMapUv:"",t.transmissionMapUv?"#define TRANSMISSIONMAP_UV "+t.transmissionMapUv:"",t.thicknessMapUv?"#define THICKNESSMAP_UV "+t.thicknessMapUv:"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexNormals?"#define HAS_NORMAL":"",t.vertexColors?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.flatShading?"#define FLAT_SHADED":"",t.skinning?"#define USE_SKINNING":"",t.morphTargets?"#define USE_MORPHTARGETS":"",t.morphNormals&&t.flatShading===!1?"#define USE_MORPHNORMALS":"",t.morphColors?"#define USE_MORPHCOLORS":"",t.morphTargetsCount>0?"#define MORPHTARGETS_TEXTURE_STRIDE "+t.morphTextureStride:"",t.morphTargetsCount>0?"#define MORPHTARGETS_COUNT "+t.morphTargetsCount:"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+l:"",t.sizeAttenuation?"#define USE_SIZEATTENUATION":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 modelMatrix;","uniform mat4 modelViewMatrix;","uniform mat4 projectionMatrix;","uniform mat4 viewMatrix;","uniform mat3 normalMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;","#ifdef USE_INSTANCING","	attribute mat4 instanceMatrix;","#endif","#ifdef USE_INSTANCING_COLOR","	attribute vec3 instanceColor;","#endif","#ifdef USE_INSTANCING_MORPH","	uniform sampler2D morphTexture;","#endif","attribute vec3 position;","attribute vec3 normal;","attribute vec2 uv;","#ifdef USE_UV1","	attribute vec2 uv1;","#endif","#ifdef USE_UV2","	attribute vec2 uv2;","#endif","#ifdef USE_UV3","	attribute vec2 uv3;","#endif","#ifdef USE_TANGENT","	attribute vec4 tangent;","#endif","#if defined( USE_COLOR_ALPHA )","	attribute vec4 color;","#elif defined( USE_COLOR )","	attribute vec3 color;","#endif","#ifdef USE_SKINNING","	attribute vec4 skinIndex;","	attribute vec4 skinWeight;","#endif",`
`].filter($a).join(`
`),m=[Hd(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,d,t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.alphaToCoverage?"#define ALPHA_TO_COVERAGE":"",t.map?"#define USE_MAP":"",t.matcap?"#define USE_MATCAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+c:"",t.envMap?"#define "+u:"",t.envMap?"#define "+f:"",t.envMapPMREM?"#define ENVMAP_MAX_LOD "+t.envMapMaxLod+".0":"",t.envMapPMREM?"#define ENVMAP_SIZE "+t.envMapSize+".0":"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.packedNormalMap?"#define USE_PACKED_NORMALMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoat?"#define USE_CLEARCOAT":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.diffuseRoughness?"#define USE_DIFFUSE_ROUGHNESS":"",t.diffuseRoughnessMap?"#define USE_DIFFUSE_ROUGHNESSMAP":"",t.dispersion?"#define USE_DISPERSION":"",t.retroreflection?"#define USE_RETROREFLECTION":"",t.iridescence?"#define USE_IRIDESCENCE":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaTest?"#define USE_ALPHATEST":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.sheen?"#define USE_SHEEN":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors||t.instancingColor?"#define USE_COLOR":"",t.vertexAlphas||t.batchingColor?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.gradientMap?"#define USE_GRADIENTMAP":"",t.flatShading?"#define FLAT_SHADED":"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+l:"",t.premultipliedAlpha?"#define PREMULTIPLIED_ALPHA":"",t.decodeVideoTexture?"#define DECODE_VIDEO_TEXTURE":"",t.decodeVideoTextureEmissive?"#define DECODE_VIDEO_TEXTURE_EMISSIVE":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 viewMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;",t.toneMapping!==gr?"#define TONE_MAPPING":"",t.toneMapping!==gr?xt.tonemapping_pars_fragment:"",t.toneMapping!==gr?Vw("toneMapping",t.toneMapping):"",t.dithering?"#define DITHERING":"",t.opaque?"#define OPAQUE":"",xt.colorspace_pars_fragment,Gw("linearToOutputTexel",t.outputColorSpace),Ww(),t.useDepthPacking?"#define DEPTH_PACKING "+t.depthPacking:"",`
`].filter($a).join(`
`)),a=cf(a),a=Bd(a,t),a=kd(a,t),o=cf(o),o=Bd(o,t),o=kd(o,t),a=Gd(a),o=Gd(o),t.isRawShaderMaterial!==!0&&(v=`#version 300 es
`,x=[h,"#define attribute in","#define varying out","#define texture2D texture"].join(`
`)+`
`+x,m=["#define varying in",t.glslVersion===Bh?"":"layout(location = 0) out highp vec4 pc_fragColor;",t.glslVersion===Bh?"":"#define gl_FragColor pc_fragColor","#define gl_FragDepthEXT gl_FragDepth","#define texture2D texture","#define textureCube texture","#define texture2DProj textureProj","#define texture2DLodEXT textureLod","#define texture2DProjLodEXT textureProjLod","#define textureCubeLodEXT textureLod","#define texture2DGradEXT textureGrad","#define texture2DProjGradEXT textureProjGrad","#define textureCubeGradEXT textureGrad"].join(`
`)+`
`+m);const M=v+x+a,w=v+m+o,S=Fd(r,r.VERTEX_SHADER,M),R=Fd(r,r.FRAGMENT_SHADER,w);r.attachShader(g,S),r.attachShader(g,R),t.index0AttributeName!==void 0?r.bindAttribLocation(g,0,t.index0AttributeName):t.hasPositionAttribute===!0&&r.bindAttribLocation(g,0,"position"),r.linkProgram(g);function T(C){if(n.debug.checkShaderErrors){const I=r.getProgramInfoLog(g)||"",U=r.getShaderInfoLog(S)||"",D=r.getShaderInfoLog(R)||"",O=I.trim(),k=U.trim(),ne=D.trim();let H=!0,fe=!0;if(r.getProgramParameter(g,r.LINK_STATUS)===!1)if(H=!1,typeof n.debug.onShaderError=="function")n.debug.onShaderError(r,g,S,R);else{const $=zd(r,S,"vertex"),ae=zd(r,R,"fragment");Ct("WebGLProgram: Shader Error "+r.getError()+" - VALIDATE_STATUS "+r.getProgramParameter(g,r.VALIDATE_STATUS)+`

Material Name: `+C.name+`
Material Type: `+C.type+`

Program Info Log: `+O+`
`+$+`
`+ae)}else O!==""?pt("WebGLProgram: Program Info Log:",O):(k===""||ne==="")&&(fe=!1);fe&&(C.diagnostics={runnable:H,programLog:O,vertexShader:{log:k,prefix:x},fragmentShader:{log:ne,prefix:m}})}r.deleteShader(S),r.deleteShader(R),_=new Tl(r,g),b=Yw(r,g)}let _;this.getUniforms=function(){return _===void 0&&T(this),_};let b;this.getAttributes=function(){return b===void 0&&T(this),b};let F=t.rendererExtensionParallelShaderCompile===!1;return this.isReady=function(){return F===!1&&(F=r.getProgramParameter(g,Ow)),F},this.destroy=function(){i.releaseStatesOfProgram(this),r.deleteProgram(g),this.program=void 0},this.type=t.shaderType,this.name=t.shaderName,this.id=zw++,this.cacheKey=e,this.usedTimes=1,this.program=g,this.vertexShader=S,this.fragmentShader=R,this}let sE=0;class aE{constructor(){this.shaderCache=new Map,this.materialCache=new Map}update(e,t,i){const r=this._getShaderCacheForMaterial(e);return r.has(t)===!1&&(r.add(t),t.usedTimes++),r.has(i)===!1&&(r.add(i),i.usedTimes++),this}remove(e){const t=this.materialCache.get(e);for(const i of t)i.usedTimes--,i.usedTimes===0&&this.shaderCache.delete(i.code);return this.materialCache.delete(e),this}getVertexShaderStage(e){return this._getShaderStage(e.vertexShader)}getFragmentShaderStage(e){return this._getShaderStage(e.fragmentShader)}dispose(){this.shaderCache.clear(),this.materialCache.clear()}_getShaderCacheForMaterial(e){const t=this.materialCache;let i=t.get(e);return i===void 0&&(i=new Set,t.set(e,i)),i}_getShaderStage(e){const t=this.shaderCache;let i=t.get(e);return i===void 0&&(i=new oE(e),t.set(e,i)),i}}class oE{constructor(e){this.id=sE++,this.code=e,this.usedTimes=0}}function lE(n){return n===ws||n===zl||n===Bl}function cE(n,e,t,i,r,s){const a=new Im,o=new aE,l=new Set,c=[],u=new Map,f=i.logarithmicDepthBuffer,h={MeshDepthMaterial:"depth",MeshDistanceMaterial:"distance",MeshNormalMaterial:"normal",MeshBasicMaterial:"basic",MeshLambertMaterial:"lambert",MeshPhongMaterial:"phong",MeshToonMaterial:"toon",MeshStandardMaterial:"physical",MeshPhysicalMaterial:"physical",MeshMatcapMaterial:"matcap",LineBasicMaterial:"basic",LineDashedMaterial:"dashed",PointsMaterial:"points",ShadowMaterial:"shadow",SpriteMaterial:"sprite"};function d(_){return l.add(_),_===0?"uv":`uv${_}`}function g(_,b,F,C,I,U){const D=C.fog,O=I.geometry,k=_.isMeshStandardMaterial||_.isMeshLambertMaterial||_.isMeshPhongMaterial?C.environment:null,ne=_.isMeshStandardMaterial||_.isMeshLambertMaterial&&!_.envMap||_.isMeshPhongMaterial&&!_.envMap,H=e.get(_.envMap||k,ne),fe=h[_.type];let $=i.precision;_.precision!==null&&($=i.getMaxPrecision(_.precision),$!==_.precision&&pt("WebGLProgram.getParameters:",_.precision,"not supported, using",$,"instead."));const ae=O.morphAttributes.position||O.morphAttributes.normal||O.morphAttributes.color,we=ae!==void 0?ae.length:0;let ce=0;O.morphAttributes.position!==void 0&&(ce=1),O.morphAttributes.normal!==void 0&&(ce=2),O.morphAttributes.color!==void 0&&(ce=3);let ve,q,ue,de;if(fe){const Ze=Hi[fe];ve=Ze.vertexShader,q=Ze.fragmentShader}else{ve=_.vertexShader,q=_.fragmentShader;const Ze=o.getVertexShaderStage(_),_t=o.getFragmentShaderStage(_);o.update(_,Ze,_t),ue=Ze.id,de=_t.id}const Se=n.getRenderTarget(),B=n.state.buffers.depth.getReversed(),j=I.isInstancedMesh===!0,V=I.isBatchedMesh===!0,Q=!!_.map,G=!!_.matcap,J=!!H,E=J&&H.isPMREMTexture===!0,N=!!_.aoMap,W=!!_.lightMap,ie=!!_.bumpMap&&_.wireframe===!1,Z=!!_.normalMap,ge=!!_.displacementMap,te=!!_.emissiveMap,_e=!!_.metalnessMap,le=!!_.roughnessMap,se=_.anisotropy>0,L=_.clearcoat>0,Fe=_.diffuseRoughness>0,Pe=_.dispersion>0,Ce=_.retroreflectivity>0,Me=_.iridescence>0,We=_.sheen>0,Le=_.transmission>0,Xe=se&&!!_.anisotropyMap,P=L&&!!_.clearcoatMap,y=L&&!!_.clearcoatNormalMap,ee=L&&!!_.clearcoatRoughnessMap,Re=Fe&&!!_.diffuseRoughnessMap,Te=Me&&!!_.iridescenceMap,ze=Me&&!!_.iridescenceThicknessMap,Oe=We&&!!_.sheenColorMap,ye=We&&!!_.sheenRoughnessMap,Ae=!!_.specularMap,Ge=!!_.specularColorMap,Qe=!!_.specularIntensityMap,z=Le&&!!_.transmissionMap,be=Le&&!!_.thicknessMap,Ne=!!_.gradientMap,Be=!!_.alphaMap,qe=_.alphaTest>0,Ye=!!_.alphaHash,ht=!!_.extensions;let De=gr;_.toneMapped&&(Se===null||Se.isXRRenderTarget===!0)&&(De=n.toneMapping);const gt=E?H.isCompressedCubeTexture?H.image[0].mipmaps:H.mipmaps:null,rt={shaderID:fe,shaderType:_.type,shaderName:_.name,vertexShader:ve,fragmentShader:q,defines:_.defines,customVertexShaderID:ue,customFragmentShaderID:de,isRawShaderMaterial:_.isRawShaderMaterial===!0,glslVersion:_.glslVersion,precision:$,batching:V,batchingColor:V&&I._colorsTexture!==null,instancing:j,instancingColor:j&&I.instanceColor!==null,instancingMorph:j&&I.morphTexture!==null,outputColorSpace:Se===null?n.outputColorSpace:Se.isXRRenderTarget===!0?Se.texture.colorSpace:Tt.workingColorSpace,alphaToCoverage:!!_.alphaToCoverage,map:Q,matcap:G,envMap:J,envMapMode:J&&H.mapping,envMapPMREM:E,envMapMaxLod:E?gt.length-1:null,envMapSize:E?gt[0].width:null,aoMap:N,lightMap:W,bumpMap:ie,normalMap:Z,displacementMap:ge,emissiveMap:te,normalMapObjectSpace:Z&&_.normalMapType===cM,normalMapTangentSpace:Z&&_.normalMapType===kl,packedNormalMap:Z&&_.normalMapType===kl&&lE(_.normalMap.format),metalnessMap:_e,roughnessMap:le,anisotropy:se,anisotropyMap:Xe,clearcoat:L,clearcoatMap:P,clearcoatNormalMap:y,clearcoatRoughnessMap:ee,diffuseRoughness:Fe,diffuseRoughnessMap:Re,dispersion:Pe,retroreflection:Ce,iridescence:Me,iridescenceMap:Te,iridescenceThicknessMap:ze,sheen:We,sheenColorMap:Oe,sheenRoughnessMap:ye,specularMap:Ae,specularColorMap:Ge,specularIntensityMap:Qe,transmission:Le,transmissionMap:z,thicknessMap:be,gradientMap:Ne,opaque:_.transparent===!1&&_.blending===eo&&_.alphaToCoverage===!1,alphaMap:Be,alphaTest:qe,alphaHash:Ye,combine:_.combine,mapUv:Q&&d(_.map.channel),aoMapUv:N&&d(_.aoMap.channel),lightMapUv:W&&d(_.lightMap.channel),bumpMapUv:ie&&d(_.bumpMap.channel),normalMapUv:Z&&d(_.normalMap.channel),displacementMapUv:ge&&d(_.displacementMap.channel),emissiveMapUv:te&&d(_.emissiveMap.channel),metalnessMapUv:_e&&d(_.metalnessMap.channel),roughnessMapUv:le&&d(_.roughnessMap.channel),anisotropyMapUv:Xe&&d(_.anisotropyMap.channel),clearcoatMapUv:P&&d(_.clearcoatMap.channel),clearcoatNormalMapUv:y&&d(_.clearcoatNormalMap.channel),clearcoatRoughnessMapUv:ee&&d(_.clearcoatRoughnessMap.channel),diffuseRoughnessMapUv:Re&&d(_.diffuseRoughnessMap.channel),iridescenceMapUv:Te&&d(_.iridescenceMap.channel),iridescenceThicknessMapUv:ze&&d(_.iridescenceThicknessMap.channel),sheenColorMapUv:Oe&&d(_.sheenColorMap.channel),sheenRoughnessMapUv:ye&&d(_.sheenRoughnessMap.channel),specularMapUv:Ae&&d(_.specularMap.channel),specularColorMapUv:Ge&&d(_.specularColorMap.channel),specularIntensityMapUv:Qe&&d(_.specularIntensityMap.channel),transmissionMapUv:z&&d(_.transmissionMap.channel),thicknessMapUv:be&&d(_.thicknessMap.channel),alphaMapUv:Be&&d(_.alphaMap.channel),vertexTangents:!!O.attributes.tangent&&(Z||se),vertexNormals:!!O.attributes.normal,vertexColors:_.vertexColors,vertexAlphas:_.vertexColors===!0&&!!O.attributes.color&&O.attributes.color.itemSize===4,pointsUvs:I.isPoints===!0&&!!O.attributes.uv&&(Q||Be),fog:!!D,useFog:_.fog===!0,fogExp2:!!D&&D.isFogExp2,flatShading:_.wireframe===!1&&(_.flatShading===!0||O.attributes.normal===void 0&&Z===!1&&(_.isMeshLambertMaterial||_.isMeshPhongMaterial||_.isMeshStandardMaterial||_.isMeshPhysicalMaterial)),sizeAttenuation:_.sizeAttenuation===!0,logarithmicDepthBuffer:f,reversedDepthBuffer:B,skinning:I.isSkinnedMesh===!0,hasPositionAttribute:O.attributes.position!==void 0,morphTargets:O.morphAttributes.position!==void 0,morphNormals:O.morphAttributes.normal!==void 0,morphColors:O.morphAttributes.color!==void 0,morphTargetsCount:we,morphTextureStride:ce,numSunLights:b.sun.length,numDirLights:b.directional.length,numPointLights:b.point.length,numSpotLights:b.spot.length,numSpotLightMaps:b.spotLightMap.length,numRectAreaLights:b.rectArea.length,numHemiLights:b.hemi.length,numSunLightShadows:b.sunShadowMap.length,numDirLightShadows:b.directionalShadowMap.length,numPointLightShadows:b.pointShadowMap.length,numSpotLightShadows:b.spotShadowMap.length,numSpotLightShadowsWithMaps:b.numSpotLightShadowsWithMaps,numLightProbeGrids:U.filter(Ze=>Ze.texture!==null).length,numClippingPlanes:s.numPlanes,numClipIntersection:s.numIntersection,dithering:_.dithering,shadowMapEnabled:n.shadowMap.enabled&&F.length>0,shadowMapType:n.shadowMap.type,toneMapping:De,decodeVideoTexture:Q&&_.map.isVideoTexture===!0&&Tt.getTransfer(_.map.colorSpace)===Ot,decodeVideoTextureEmissive:te&&_.emissiveMap.isVideoTexture===!0&&Tt.getTransfer(_.emissiveMap.colorSpace)===Ot,premultipliedAlpha:_.premultipliedAlpha,doubleSided:_.side===ti,flipSided:_.side===kn,useDepthPacking:_.depthPacking>=0,depthPacking:_.depthPacking||0,index0AttributeName:_.index0AttributeName,extensionClipCullDistance:ht&&_.extensions.clipCullDistance===!0&&t.has("WEBGL_clip_cull_distance"),extensionMultiDraw:(ht&&_.extensions.multiDraw===!0||V)&&t.has("WEBGL_multi_draw"),rendererExtensionParallelShaderCompile:t.has("KHR_parallel_shader_compile"),customProgramCacheKey:_.customProgramCacheKey()};return rt.vertexUv1s=l.has(1),rt.vertexUv2s=l.has(2),rt.vertexUv3s=l.has(3),l.clear(),rt}function x(_){const b=[];if(_.shaderID?b.push(_.shaderID):(b.push(_.customVertexShaderID),b.push(_.customFragmentShaderID)),_.defines!==void 0)for(const F in _.defines)b.push(F),b.push(_.defines[F]);return _.isRawShaderMaterial===!1&&(m(b,_),v(b,_)),b.push(_.customProgramCacheKey),b.join()}function m(_,b){_.push(b.precision),_.push(b.outputColorSpace),_.push(b.envMapMode),_.push(b.envMapPMREM),_.push(b.envMapMaxLod),_.push(b.envMapSize),_.push(b.mapUv),_.push(b.alphaMapUv),_.push(b.lightMapUv),_.push(b.aoMapUv),_.push(b.bumpMapUv),_.push(b.normalMapUv),_.push(b.displacementMapUv),_.push(b.emissiveMapUv),_.push(b.metalnessMapUv),_.push(b.roughnessMapUv),_.push(b.anisotropyMapUv),_.push(b.clearcoatMapUv),_.push(b.clearcoatNormalMapUv),_.push(b.clearcoatRoughnessMapUv),_.push(b.diffuseRoughnessMapUv),_.push(b.iridescenceMapUv),_.push(b.iridescenceThicknessMapUv),_.push(b.sheenColorMapUv),_.push(b.sheenRoughnessMapUv),_.push(b.specularMapUv),_.push(b.specularColorMapUv),_.push(b.specularIntensityMapUv),_.push(b.transmissionMapUv),_.push(b.thicknessMapUv),_.push(b.combine),_.push(b.fogExp2),_.push(b.sizeAttenuation),_.push(b.morphTargetsCount),_.push(b.numSunLights),_.push(b.numDirLights),_.push(b.numPointLights),_.push(b.numSpotLights),_.push(b.numSpotLightMaps),_.push(b.numHemiLights),_.push(b.numRectAreaLights),_.push(b.numSunLightShadows),_.push(b.numDirLightShadows),_.push(b.numPointLightShadows),_.push(b.numSpotLightShadows),_.push(b.numSpotLightShadowsWithMaps),_.push(b.numLightProbeGrids),_.push(b.shadowMapType),_.push(b.toneMapping),_.push(b.numClippingPlanes),_.push(b.numClipIntersection),_.push(b.depthPacking)}function v(_,b){a.disableAll(),b.instancing&&a.enable(0),b.instancingColor&&a.enable(1),b.instancingMorph&&a.enable(2),b.matcap&&a.enable(3),b.envMap&&a.enable(4),b.normalMapObjectSpace&&a.enable(5),b.normalMapTangentSpace&&a.enable(6),b.clearcoat&&a.enable(7),b.iridescence&&a.enable(8),b.alphaTest&&a.enable(9),b.vertexColors&&a.enable(10),b.vertexAlphas&&a.enable(11),b.vertexUv1s&&a.enable(12),b.vertexUv2s&&a.enable(13),b.vertexUv3s&&a.enable(14),b.vertexTangents&&a.enable(15),b.anisotropy&&a.enable(16),b.alphaHash&&a.enable(17),b.batching&&a.enable(18),b.dispersion&&a.enable(19),b.retroreflection&&a.enable(24),b.diffuseRoughness&&a.enable(25),b.batchingColor&&a.enable(20),b.gradientMap&&a.enable(21),b.packedNormalMap&&a.enable(22),b.vertexNormals&&a.enable(23),_.push(a.mask),a.disableAll(),b.fog&&a.enable(0),b.useFog&&a.enable(1),b.flatShading&&a.enable(2),b.logarithmicDepthBuffer&&a.enable(3),b.reversedDepthBuffer&&a.enable(4),b.skinning&&a.enable(5),b.morphTargets&&a.enable(6),b.morphNormals&&a.enable(7),b.morphColors&&a.enable(8),b.premultipliedAlpha&&a.enable(9),b.shadowMapEnabled&&a.enable(10),b.doubleSided&&a.enable(11),b.flipSided&&a.enable(12),b.useDepthPacking&&a.enable(13),b.dithering&&a.enable(14),b.transmission&&a.enable(15),b.sheen&&a.enable(16),b.opaque&&a.enable(17),b.pointsUvs&&a.enable(18),b.decodeVideoTexture&&a.enable(19),b.decodeVideoTextureEmissive&&a.enable(20),b.alphaToCoverage&&a.enable(21),b.numLightProbeGrids>0&&a.enable(22),b.hasPositionAttribute&&a.enable(23),_.push(a.mask)}function M(_){const b=h[_.type];let F;if(b){const C=Hi[b];F=A1.clone(C.uniforms)}else F=_.uniforms;return F}function w(_,b){let F=u.get(b);return F!==void 0?++F.usedTimes:(F=new rE(n,b,_,r),c.push(F),u.set(b,F)),F}function S(_){if(--_.usedTimes===0){const b=c.indexOf(_);c[b]=c[c.length-1],c.pop(),u.delete(_.cacheKey),_.destroy()}}function R(_){o.remove(_)}function T(){o.dispose()}return{getParameters:g,getProgramCacheKey:x,getUniforms:M,acquireProgram:w,releaseProgram:S,releaseShaderCache:R,programs:c,dispose:T}}function uE(){let n=new WeakMap;function e(a){return n.has(a)}function t(a){let o=n.get(a);return o===void 0&&(o={},n.set(a,o)),o}function i(a){n.delete(a)}function r(a,o,l){n.get(a)[o]=l}function s(){n=new WeakMap}return{has:e,get:t,remove:i,update:r,dispose:s}}function fE(n,e){return n.groupOrder!==e.groupOrder?n.groupOrder-e.groupOrder:n.renderOrder!==e.renderOrder?n.renderOrder-e.renderOrder:n.material.id!==e.material.id?n.material.id-e.material.id:n.materialVariant!==e.materialVariant?n.materialVariant-e.materialVariant:n.z!==e.z?n.z-e.z:n.id-e.id}function Vd(n,e){return n.groupOrder!==e.groupOrder?n.groupOrder-e.groupOrder:n.renderOrder!==e.renderOrder?n.renderOrder-e.renderOrder:n.z!==e.z?e.z-n.z:n.id-e.id}function Wd(){const n=[];let e=0;const t=[],i=[],r=[];function s(){e=0,t.length=0,i.length=0,r.length=0}function a(h){let d=0;return h.isInstancedMesh&&(d+=2),h.isSkinnedMesh&&(d+=1),d}function o(h,d,g,x,m,v){let M=n[e];return M===void 0?(M={id:h.id,object:h,geometry:d,material:g,materialVariant:a(h),groupOrder:x,renderOrder:h.renderOrder,z:m,group:v},n[e]=M):(M.id=h.id,M.object=h,M.geometry=d,M.material=g,M.materialVariant=a(h),M.groupOrder=x,M.renderOrder=h.renderOrder,M.z=m,M.group=v),e++,M}function l(h,d,g,x,m,v,M){M.reversedDepth===!0&&(m=-m);const w=o(h,d,g,x,m,v);g.transmission>0?i.push(w):g.transparent===!0?r.push(w):t.push(w)}function c(h,d,g,x,m,v){const M=o(h,d,g,x,m,v);g.transmission>0?i.unshift(M):g.transparent===!0?r.unshift(M):t.unshift(M)}function u(h,d){t.length>1&&t.sort(h||fE),i.length>1&&i.sort(d||Vd),r.length>1&&r.sort(d||Vd)}function f(){for(let h=e,d=n.length;h<d;h++){const g=n[h];if(g.id===null)break;g.id=null,g.object=null,g.geometry=null,g.material=null,g.group=null}}return{opaque:t,transmissive:i,transparent:r,init:s,push:l,unshift:c,finish:f,sort:u}}function hE(){let n=new WeakMap;function e(i,r){const s=n.get(i);let a;return s===void 0?(a=new Wd,n.set(i,[a])):r>=s.length?(a=new Wd,s.push(a)):a=s[r],a}function t(){n=new WeakMap}return{get:e,dispose:t}}function dE(){const n={};return{get:function(e){if(n[e.id]!==void 0)return n[e.id];let t;switch(e.type){case"SunLight":case"DirectionalLight":t={direction:new K,color:new bt};break;case"SpotLight":t={position:new K,direction:new K,color:new bt,distance:0,coneCos:0,penumbraCos:0,decay:0};break;case"PointLight":t={position:new K,color:new bt,distance:0,decay:0};break;case"HemisphereLight":t={direction:new K,skyColor:new bt,groundColor:new bt};break;case"RectAreaLight":t={color:new bt,position:new K,halfWidth:new K,halfHeight:new K};break}return n[e.id]=t,t}}}function pE(){const n={};return{get:function(e){if(n[e.id]!==void 0)return n[e.id];let t;switch(e.type){case"SunLight":case"DirectionalLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new ke};break;case"SpotLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new ke};break;case"PointLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new ke,shadowCameraNear:1,shadowCameraFar:1e3};break}return n[e.id]=t,t}}}let mE=0;function vE(n,e){return(e.castShadow?2:0)-(n.castShadow?2:0)+(e.map?1:0)-(n.map?1:0)}function gE(n){const e=new dE,t=pE(),i={version:0,hash:{sunLength:-1,directionalLength:-1,pointLength:-1,spotLength:-1,rectAreaLength:-1,hemiLength:-1,numSunShadows:-1,numDirectionalShadows:-1,numPointShadows:-1,numSpotShadows:-1,numSpotMaps:-1},ambient:[0,0,0],sun:[],sunShadow:[],sunShadowMap:[],sunShadowMatrix:[],sunShadowCascade:[],directional:[],directionalShadow:[],directionalShadowMap:[],directionalShadowMatrix:[],spot:[],spotLightMap:[],spotShadow:[],spotShadowMap:[],spotLightMatrix:[],rectArea:[],rectAreaLTC1:null,rectAreaLTC2:null,point:[],pointShadow:[],pointShadowMap:[],pointShadowMatrix:[],hemi:[],numSpotLightShadowsWithMaps:0},r=new K,s=new Ft,a=new Ft;function o(c){let u=0,f=0,h=0,d=0,g=0,x=0,m=0,v=0,M=0,w=0,S=0,R=0,T=0,_=0,b=0,F=0;c.sort(vE);for(let I=0,U=c.length;I<U;I++){const D=c[I],O=D.color,k=D.intensity,ne=D.distance;let H=null;if(D.shadow&&D.shadow.map&&(D.shadow.map.texture.format===ws?H=D.shadow.map.texture:H=D.shadow.map.depthTexture||D.shadow.map.texture),D.isAmbientLight)u+=O.r*k,f+=O.g*k,h+=O.b*k;else if(D.isSunLight){const fe=e.get(D);if(fe.color.copy(D.color).multiplyScalar(D.intensity),D.castShadow){const $=D.shadow,ae=t.get(D);ae.shadowIntensity=$.intensity,ae.shadowBias=$.bias,ae.shadowNormalBias=$.normalBias,ae.shadowRadius=$.radius,ae.shadowMapSize.copy($.mapSize).multiply($.getFrameExtents()),i.sunShadow[g]=ae,i.sunShadowMap[g]=H;const we=$.getViewportCount();for(let ce=0;ce<we;ce++)i.sunShadowMatrix[x+ce]=$.getMatrix(ce),i.sunShadowCascade[x+ce]=$._cascadeData[ce];x+=we,g++}i.sun[d]=fe,d++}else if(D.isDirectionalLight){const fe=e.get(D);if(fe.color.copy(D.color).multiplyScalar(D.intensity),D.castShadow){const $=D.shadow,ae=t.get(D);ae.shadowIntensity=$.intensity,ae.shadowBias=$.bias,ae.shadowNormalBias=$.normalBias,ae.shadowRadius=$.radius,ae.shadowMapSize=$.mapSize,i.directionalShadow[m]=ae,i.directionalShadowMap[m]=H,i.directionalShadowMatrix[m]=D.shadow.matrix,R++}i.directional[m]=fe,m++}else if(D.isSpotLight){const fe=e.get(D);fe.position.setFromMatrixPosition(D.matrixWorld),fe.color.copy(O).multiplyScalar(k),fe.distance=ne,fe.coneCos=Math.cos(D.angle),fe.penumbraCos=Math.cos(D.angle*(1-D.penumbra)),fe.decay=D.decay,i.spot[M]=fe;const $=D.shadow;if(D.map&&(i.spotLightMap[b]=D.map,b++,$.updateMatrices(D),D.castShadow&&F++),i.spotLightMatrix[M]=$.matrix,D.castShadow){const ae=t.get(D);ae.shadowIntensity=$.intensity,ae.shadowBias=$.bias,ae.shadowNormalBias=$.normalBias,ae.shadowRadius=$.radius,ae.shadowMapSize=$.mapSize,i.spotShadow[M]=ae,i.spotShadowMap[M]=H,_++}M++}else if(D.isRectAreaLight){const fe=e.get(D);fe.color.copy(O).multiplyScalar(k),fe.halfWidth.set(D.width*.5,0,0),fe.halfHeight.set(0,D.height*.5,0),i.rectArea[w]=fe,w++}else if(D.isPointLight){const fe=e.get(D);if(fe.color.copy(D.color).multiplyScalar(D.intensity),fe.distance=D.distance,fe.decay=D.decay,D.castShadow){const $=D.shadow,ae=t.get(D);ae.shadowIntensity=$.intensity,ae.shadowBias=$.bias,ae.shadowNormalBias=$.normalBias,ae.shadowRadius=$.radius,ae.shadowMapSize=$.mapSize,ae.shadowCameraNear=$.camera.near,ae.shadowCameraFar=$.camera.far,i.pointShadow[v]=ae,i.pointShadowMap[v]=H,i.pointShadowMatrix[v]=D.shadow.matrix,T++}i.point[v]=fe,v++}else if(D.isHemisphereLight){const fe=e.get(D);fe.skyColor.copy(D.color).multiplyScalar(k),fe.groundColor.copy(D.groundColor).multiplyScalar(k),i.hemi[S]=fe,S++}}w>0&&(n.has("OES_texture_float_linear")===!0?(i.rectAreaLTC1=Je.LTC_FLOAT_1,i.rectAreaLTC2=Je.LTC_FLOAT_2):(i.rectAreaLTC1=Je.LTC_HALF_1,i.rectAreaLTC2=Je.LTC_HALF_2)),i.ambient[0]=u,i.ambient[1]=f,i.ambient[2]=h;const C=i.hash;(C.sunLength!==d||C.directionalLength!==m||C.pointLength!==v||C.spotLength!==M||C.rectAreaLength!==w||C.hemiLength!==S||C.numSunShadows!==g||C.numDirectionalShadows!==R||C.numPointShadows!==T||C.numSpotShadows!==_||C.numSpotMaps!==b)&&(i.sun.length=d,i.directional.length=m,i.spot.length=M,i.rectArea.length=w,i.point.length=v,i.hemi.length=S,i.sunShadow.length=g,i.sunShadowMap.length=g,i.sunShadowMatrix.length=x,i.sunShadowCascade.length=x,i.directionalShadow.length=R,i.directionalShadowMap.length=R,i.directionalShadowMatrix.length=R,i.pointShadow.length=T,i.pointShadowMap.length=T,i.pointShadowMatrix.length=T,i.spotShadow.length=_,i.spotShadowMap.length=_,i.spotLightMatrix.length=_+b-F,i.spotLightMap.length=b,i.numSpotLightShadowsWithMaps=F,C.sunLength=d,C.directionalLength=m,C.pointLength=v,C.spotLength=M,C.rectAreaLength=w,C.hemiLength=S,C.numSunShadows=g,C.numDirectionalShadows=R,C.numPointShadows=T,C.numSpotShadows=_,C.numSpotMaps=b,i.version=mE++)}function l(c,u){let f=0,h=0,d=0,g=0,x=0,m=0;const v=u.matrixWorldInverse;for(let M=0,w=c.length;M<w;M++){const S=c[M];if(S.isSunLight){const R=i.sun[f];R.direction.setFromMatrixPosition(S.matrixWorld),R.direction.transformDirection(v),f++}else if(S.isDirectionalLight){const R=i.directional[h];R.direction.setFromMatrixPosition(S.matrixWorld),r.setFromMatrixPosition(S.target.matrixWorld),R.direction.sub(r),R.direction.transformDirection(v),h++}else if(S.isSpotLight){const R=i.spot[g];R.position.setFromMatrixPosition(S.matrixWorld),R.position.applyMatrix4(v),R.direction.setFromMatrixPosition(S.matrixWorld),r.setFromMatrixPosition(S.target.matrixWorld),R.direction.sub(r),R.direction.transformDirection(v),g++}else if(S.isRectAreaLight){const R=i.rectArea[x];R.position.setFromMatrixPosition(S.matrixWorld),R.position.applyMatrix4(v),a.identity(),s.copy(S.matrixWorld),s.premultiply(v),a.extractRotation(s),R.halfWidth.set(S.width*.5,0,0),R.halfHeight.set(0,S.height*.5,0),R.halfWidth.applyMatrix4(a),R.halfHeight.applyMatrix4(a),x++}else if(S.isPointLight){const R=i.point[d];R.position.setFromMatrixPosition(S.matrixWorld),R.position.applyMatrix4(v),d++}else if(S.isHemisphereLight){const R=i.hemi[m];R.direction.setFromMatrixPosition(S.matrixWorld),R.direction.transformDirection(v),m++}}}return{setup:o,setupView:l,state:i}}function Xd(n){const e=new gE(n),t=[],i=[],r=[];function s(f){u.camera=f,t.length=0,i.length=0,r.length=0}function a(f){f.isLightProbeGrid?r.push(f):t.push(f)}function o(f){i.push(f)}function l(){e.setup(t),r.sort((f,h)=>f.priority-h.priority||f.id-h.id)}function c(f){e.setupView(t,f)}const u={lightsArray:t,shadowsArray:i,lightProbeGridArray:r,camera:null,lights:e,transmissionRenderTarget:{},textureUnits:0};return{init:s,state:u,setupLights:l,setupLightsView:c,pushLight:a,pushShadow:o}}function _E(n){let e=new WeakMap;function t(r,s=0){const a=e.get(r);let o;return a===void 0?(o=new Xd(n),e.set(r,[o])):s>=a.length?(o=new Xd(n),a.push(o)):o=a[s],o}function i(){e=new WeakMap}return{get:t,dispose:i}}const xE=`void main() {
	gl_Position = vec4( position, 1.0 );
}`,ME=`uniform sampler2D shadow_pass;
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
}`,SE=[new K(1,0,0),new K(-1,0,0),new K(0,1,0),new K(0,-1,0),new K(0,0,1),new K(0,0,-1)],yE=[new K(0,-1,0),new K(0,-1,0),new K(0,0,1),new K(0,0,-1),new K(0,-1,0),new K(0,-1,0)],qd=new Ft,Ha=new K,Jc=new K;function bE(n,e,t){let i=new go;const r=new ke,s=new ke,a=new Zt,o=new I1,l=new N1,c={},u=t.maxTextureSize,f={[ys]:kn,[kn]:ys,[ti]:ti},h=new Fi({defines:{VSM_SAMPLES:8},uniforms:{shadow_pass:{value:null},resolution:{value:new ke},radius:{value:4}},vertexShader:xE,fragmentShader:ME}),d=h.clone();d.defines.HORIZONTAL_PASS=1;const g=new Ln;g.setAttribute("position",new Ji(new Float32Array([-1,-1,.5,3,-1,.5,-1,3,.5]),3));const x=new xn(g,h),m=this;this.enabled=!1,this.autoUpdate=!0,this.needsUpdate=!1,this.type=xl;let v=this.type;this.render=function(T,_,b){if(m.enabled===!1||m.autoUpdate===!1&&m.needsUpdate===!1||T.length===0)return;this.type===Vx&&(pt("WebGLShadowMap: PCFSoftShadowMap has been removed. Using PCFShadowMap instead."),this.type=xl);const F=n.getRenderTarget(),C=n.getActiveCubeFace(),I=n.getActiveMipmapLevel(),U=n.state;U.setBlending(ta),U.buffers.depth.getReversed()===!0?U.buffers.color.setClear(0,0,0,0):U.buffers.color.setClear(1,1,1,1),U.buffers.depth.setTest(!0),U.setScissorTest(!1);const D=v!==this.type;D&&_.traverse(function(O){O.material&&(Array.isArray(O.material)?O.material.forEach(k=>k.needsUpdate=!0):O.material.needsUpdate=!0)});for(let O=0,k=T.length;O<k;O++){const ne=T[O],H=ne.shadow;if(H===void 0){pt("WebGLShadowMap:",ne,"has no shadow.");continue}if(H.autoUpdate===!1&&H.needsUpdate===!1)continue;r.copy(H.mapSize);const fe=H.getFrameExtents();r.multiply(fe),s.copy(H.mapSize),(r.x>u||r.y>u)&&(r.x>u&&(s.x=Math.floor(u/fe.x),r.x=s.x*fe.x,H.mapSize.x=s.x),r.y>u&&(s.y=Math.floor(u/fe.y),r.y=s.y*fe.y,H.mapSize.y=s.y));const $=n.state.buffers.depth.getReversed();if(H.camera._reversedDepth=$,H.map===null||D===!0){if(H.map!==null&&(H.map.depthTexture!==null&&(H.map.depthTexture.dispose(),H.map.depthTexture=null),H.map.dispose()),this.type===Za){if(ne.isPointLight){pt("WebGLShadowMap: VSM shadow maps are not supported for PointLights. Use PCF or BasicShadowMap instead.");continue}H.map=new Zi(r.x,r.y,{format:ws,type:tr,minFilter:Xn,magFilter:Xn,generateMipmaps:!1}),H.map.texture.name=ne.name+".shadowMap",H.map.depthTexture=new ha(r.x,r.y,gi),H.map.depthTexture.name=ne.name+".shadowMapDepth",H.map.depthTexture.format=wr,H.map.depthTexture.compareFunction=null,H.map.depthTexture.minFilter=Qt,H.map.depthTexture.magFilter=Qt}else ne.isPointLight?(H.map=new th(r.x),H.map.depthTexture=new Wm(r.x,er)):(H.map=new Zi(r.x,r.y),H.map.depthTexture=new ha(r.x,r.y,er)),H.map.depthTexture.name=ne.name+".shadowMap",H.map.depthTexture.format=wr,this.type===xl?(H.map.depthTexture.compareFunction=$?Em:wm,H.map.depthTexture.minFilter=Xn,H.map.depthTexture.magFilter=Xn):(H.map.depthTexture.compareFunction=null,H.map.depthTexture.minFilter=Qt,H.map.depthTexture.magFilter=Qt);H.camera.updateProjectionMatrix()}H.map.isWebGLCubeRenderTarget!==!0&&(H.map.width!==r.x||H.map.height!==r.y)&&H.map.setSize(r.x,r.y);const ae=H.map.isWebGLCubeRenderTarget?6:H.getViewportCount();ne.isPointLight!==!0&&H.updateMatrices(ne,b);const we=(H.camera.layers.mask&4294967294)!==0?H.camera.layers:b.layers;for(let ce=0;ce<ae;ce++){const ve=H.getCamera(ce);if(ne.isPointLight){const q=H.camera,ue=H.matrix,de=ne.distance||q.far;de!==q.far&&(q.far=de,q.updateProjectionMatrix()),Ha.setFromMatrixPosition(ne.matrixWorld),q.position.copy(Ha),Jc.copy(q.position),Jc.add(SE[ce]),q.up.copy(yE[ce]),q.lookAt(Jc),q.updateMatrixWorld(),ue.makeTranslation(-Ha.x,-Ha.y,-Ha.z),qd.multiplyMatrices(q.projectionMatrix,q.matrixWorldInverse),H._frustum.setFromProjectionMatrix(qd,q.coordinateSystem,q.reversedDepth)}if(H.map.isWebGLCubeRenderTarget)n.setRenderTarget(H.map,ce),n.clear();else{ce===0&&(n.setRenderTarget(H.map),n.clear());const q=H.getViewport(ce);a.set(s.x*q.x,s.y*q.y,s.x*q.z,s.y*q.w),U.viewport(a)}i=H.getFrustum(ce),S(_,b,ve,ne,we,this.type)}H.isPointLightShadow!==!0&&this.type===Za&&M(H,b),H.needsUpdate=!1}v=this.type,m.needsUpdate=!1,n.setRenderTarget(F,C,I)};function M(T,_){const b=e.update(x);h.defines.VSM_SAMPLES!==T.blurSamples&&(h.defines.VSM_SAMPLES=T.blurSamples,d.defines.VSM_SAMPLES=T.blurSamples,h.needsUpdate=!0,d.needsUpdate=!0),T.mapPass===null?T.mapPass=new Zi(r.x,r.y,{format:ws,type:tr}):(T.mapPass.width!==T.map.width||T.mapPass.height!==T.map.height)&&T.mapPass.setSize(T.map.width,T.map.height),h.uniforms.shadow_pass.value=T.map.depthTexture,h.uniforms.resolution.value.set(T.map.width,T.map.height),h.uniforms.radius.value=T.radius,n.setRenderTarget(T.mapPass),n.clear(),n.renderBufferDirect(_,null,b,h,x,null),d.uniforms.shadow_pass.value=T.mapPass.texture,d.uniforms.resolution.value.set(T.map.width,T.map.height),d.uniforms.radius.value=T.radius,n.setRenderTarget(T.map),n.clear(),n.renderBufferDirect(_,null,b,d,x,null)}function w(T,_,b,F){let C=null;const I=b.isPointLight===!0?T.customDistanceMaterial:T.customDepthMaterial;if(I!==void 0)C=I;else if(C=b.isPointLight===!0?l:o,n.localClippingEnabled&&_.clipShadows===!0&&Array.isArray(_.clippingPlanes)&&_.clippingPlanes.length!==0||_.displacementMap&&_.displacementScale!==0||_.alphaMap&&_.alphaTest>0||_.map&&_.alphaTest>0||_.alphaToCoverage===!0){const U=C.uuid,D=_.uuid;let O=c[U];O===void 0&&(O={},c[U]=O);let k=O[D];k===void 0&&(k=C.clone(),O[D]=k,_.addEventListener("dispose",R)),C=k}if(C.visible=_.visible,C.wireframe=_.wireframe,F===Za?C.side=_.shadowSide!==null?_.shadowSide:_.side:C.side=_.shadowSide!==null?_.shadowSide:f[_.side],C.alphaMap=_.alphaMap,C.alphaTest=_.alphaToCoverage===!0?.5:_.alphaTest,C.map=_.map,C.clipShadows=_.clipShadows,C.clippingPlanes=_.clippingPlanes,C.clipIntersection=_.clipIntersection,C.displacementMap=_.displacementMap,C.displacementScale=_.displacementScale,C.displacementBias=_.displacementBias,C.wireframeLinewidth=_.wireframeLinewidth,C.linewidth=_.linewidth,b.isPointLight===!0&&C.isMeshDistanceMaterial===!0){const U=n.properties.get(C);U.light=b}return C}function S(T,_,b,F,C,I){if(T.visible===!1)return;if(T.layers.test(C)&&(T.isMesh||T.isLine||T.isPoints)&&(T.castShadow||T.receiveShadow&&I===Za)&&(!T.frustumCulled||T.intersectsFrustum(i))){T.modelViewMatrix.multiplyMatrices(b.matrixWorldInverse,T.matrixWorld);const O=e.update(T),k=T.material;if(Array.isArray(k)){const ne=O.groups;for(let H=0,fe=ne.length;H<fe;H++){const $=ne[H],ae=k[$.materialIndex];if(ae&&ae.visible){const we=w(T,ae,F,I);T.onBeforeShadow(n,T,_,b,O,we,$),n.renderBufferDirect(b,null,O,we,T,$),T.onAfterShadow(n,T,_,b,O,we,$)}}}else if(k.visible){const ne=w(T,k,F,I);T.onBeforeShadow(n,T,_,b,O,ne,null),n.renderBufferDirect(b,null,O,ne,T,null),T.onAfterShadow(n,T,_,b,O,ne,null)}}const D=T.children;for(let O=0,k=D.length;O<k;O++)S(D[O],_,b,F,C,I)}function R(T){T.target.removeEventListener("dispose",R);for(const b in c){const F=c[b],C=T.target.uuid;C in F&&(F[C].dispose(),delete F[C])}}}function wE(n,e){function t(){let z=!1;const be=new Zt;let Ne=null;const Be=new Zt(0,0,0,0);return{setMask:function(qe){Ne!==qe&&!z&&(n.colorMask(qe,qe,qe,qe),Ne=qe)},setLocked:function(qe){z=qe},setClear:function(qe,Ye,ht,De,gt){gt===!0&&(qe*=De,Ye*=De,ht*=De),be.set(qe,Ye,ht,De),Be.equals(be)===!1&&(n.clearColor(qe,Ye,ht,De),Be.copy(be))},reset:function(){z=!1,Ne=null,Be.set(-1,0,0,0)}}}function i(){let z=!1,be=!1,Ne=null,Be=null,qe=null;return{setReversed:function(Ye){if(be!==Ye){const ht=e.get("EXT_clip_control");Ye?ht.clipControlEXT(ht.LOWER_LEFT_EXT,ht.ZERO_TO_ONE_EXT):ht.clipControlEXT(ht.LOWER_LEFT_EXT,ht.NEGATIVE_ONE_TO_ONE_EXT),be=Ye;const De=qe;qe=null,this.setClear(De)}},getReversed:function(){return be},setTest:function(Ye){Ye?B(n.DEPTH_TEST):j(n.DEPTH_TEST)},setMask:function(Ye){Ne!==Ye&&!z&&(n.depthMask(Ye),Ne=Ye)},setFunc:function(Ye){if(be&&(Ye=xM[Ye]),Be!==Ye){switch(Ye){case gu:n.depthFunc(n.NEVER);break;case _u:n.depthFunc(n.ALWAYS);break;case xu:n.depthFunc(n.LESS);break;case po:n.depthFunc(n.LEQUAL);break;case Mu:n.depthFunc(n.EQUAL);break;case Su:n.depthFunc(n.GEQUAL);break;case yu:n.depthFunc(n.GREATER);break;case bu:n.depthFunc(n.NOTEQUAL);break;default:n.depthFunc(n.LEQUAL)}Be=Ye}},setLocked:function(Ye){z=Ye},setClear:function(Ye){qe!==Ye&&(qe=Ye,be&&(Ye=1-Ye),n.clearDepth(Ye))},reset:function(){z=!1,Ne=null,Be=null,qe=null,be=!1}}}function r(){let z=!1,be=null,Ne=null,Be=null,qe=null,Ye=null,ht=null,De=null,gt=null;return{setTest:function(rt){z||(rt?B(n.STENCIL_TEST):j(n.STENCIL_TEST))},setMask:function(rt){be!==rt&&!z&&(n.stencilMask(rt),be=rt)},setFunc:function(rt,Ze,_t){(Ne!==rt||Be!==Ze||qe!==_t)&&(n.stencilFunc(rt,Ze,_t),Ne=rt,Be=Ze,qe=_t)},setOp:function(rt,Ze,_t){(Ye!==rt||ht!==Ze||De!==_t)&&(n.stencilOp(rt,Ze,_t),Ye=rt,ht=Ze,De=_t)},setLocked:function(rt){z=rt},setClear:function(rt){gt!==rt&&(n.clearStencil(rt),gt=rt)},reset:function(){z=!1,be=null,Ne=null,Be=null,qe=null,Ye=null,ht=null,De=null,gt=null}}}const s=new t,a=new i,o=new r;let l={};const c=new WeakMap;let u={},f={},h={},d=new WeakMap,g=[],x=null,m=!1,v=null,M=null,w=null,S=null,R=null,T=null,_=null,b=new bt(0,0,0),F=0,C=!1,I=null,U=null,D=null,O=null,k=null;const ne=n.getParameter(n.MAX_COMBINED_TEXTURE_IMAGE_UNITS);let H=!1,fe=0;const $=n.getParameter(n.VERSION);$.indexOf("WebGL")!==-1?(fe=parseFloat(/^WebGL (\d)/.exec($)[1]),H=fe>=1):$.indexOf("OpenGL ES")!==-1&&(fe=parseFloat(/^OpenGL ES (\d)/.exec($)[1]),H=fe>=2);let ae=null,we={};const ce=n.getParameter(n.SCISSOR_BOX),ve=n.getParameter(n.VIEWPORT),q=new Zt().fromArray(ce),ue=new Zt().fromArray(ve);function de(z,be,Ne,Be){const qe=new Uint8Array(4),Ye=n.createTexture();n.bindTexture(z,Ye),n.texParameteri(z,n.TEXTURE_MIN_FILTER,n.NEAREST),n.texParameteri(z,n.TEXTURE_MAG_FILTER,n.NEAREST);for(let ht=0;ht<Ne;ht++)z===n.TEXTURE_3D||z===n.TEXTURE_2D_ARRAY?n.texImage3D(be,0,n.RGBA,1,1,Be,0,n.RGBA,n.UNSIGNED_BYTE,qe):n.texImage2D(be+ht,0,n.RGBA,1,1,0,n.RGBA,n.UNSIGNED_BYTE,qe);return Ye}const Se={};Se[n.TEXTURE_2D]=de(n.TEXTURE_2D,n.TEXTURE_2D,1),Se[n.TEXTURE_CUBE_MAP]=de(n.TEXTURE_CUBE_MAP,n.TEXTURE_CUBE_MAP_POSITIVE_X,6),Se[n.TEXTURE_2D_ARRAY]=de(n.TEXTURE_2D_ARRAY,n.TEXTURE_2D_ARRAY,1,1),Se[n.TEXTURE_3D]=de(n.TEXTURE_3D,n.TEXTURE_3D,1,1),s.setClear(0,0,0,1),a.setClear(1),o.setClear(0),B(n.DEPTH_TEST),a.setFunc(po),Z(!1),ge(Dh),B(n.CULL_FACE),W(ta);function B(z){u[z]!==!0&&(n.enable(z),u[z]=!0)}function j(z){u[z]!==!1&&(n.disable(z),u[z]=!1)}function V(z,be){return z===n.FRAMEBUFFER?h[n.DRAW_FRAMEBUFFER]===be&&h[n.READ_FRAMEBUFFER]===be?!1:(n.bindFramebuffer(n.FRAMEBUFFER,be),h[n.DRAW_FRAMEBUFFER]=be,h[n.READ_FRAMEBUFFER]=be,!0):h[z]===be?!1:(n.bindFramebuffer(z,be),h[z]=be,!0)}function Q(z){return z===n.FRAMEBUFFER&&(z=n.DRAW_FRAMEBUFFER),h[z]||null}function G(z,be){let Ne=g,Be=!1;if(z){Ne=d.get(be),Ne===void 0&&(Ne=[],d.set(be,Ne));const qe=z.textures;if(Ne.length!==qe.length||Ne[0]!==n.COLOR_ATTACHMENT0){for(let Ye=0,ht=qe.length;Ye<ht;Ye++)Ne[Ye]=n.COLOR_ATTACHMENT0+Ye;Ne.length=qe.length,Be=!0}}else Ne[0]!==n.BACK&&(Ne[0]=n.BACK,Be=!0);Be&&n.drawBuffers(Ne)}function J(z){return x!==z?(n.useProgram(z),x=z,!0):!1}const E={[cs]:n.FUNC_ADD,[Wx]:n.FUNC_SUBTRACT,[Xx]:n.FUNC_REVERSE_SUBTRACT};E[qx]=n.MIN,E[Yx]=n.MAX;const N={[cm]:n.ZERO,[vu]:n.ONE,[Zx]:n.SRC_COLOR,[Ff]:n.SRC_ALPHA,[eM]:n.SRC_ALPHA_SATURATE,[Qx]:n.DST_COLOR,[Kx]:n.DST_ALPHA,[Jx]:n.ONE_MINUS_SRC_COLOR,[um]:n.ONE_MINUS_SRC_ALPHA,[jx]:n.ONE_MINUS_DST_COLOR,[$x]:n.ONE_MINUS_DST_ALPHA,[tM]:n.CONSTANT_COLOR,[nM]:n.ONE_MINUS_CONSTANT_COLOR,[iM]:n.CONSTANT_ALPHA,[rM]:n.ONE_MINUS_CONSTANT_ALPHA};function W(z,be,Ne,Be,qe,Ye,ht,De,gt,rt){if(z===ta){m===!0&&(j(n.BLEND),m=!1);return}if(m===!1&&(B(n.BLEND),m=!0),z!==lm){if(z!==v||rt!==C){if((M!==cs||R!==cs)&&(n.blendEquation(n.FUNC_ADD),M=cs,R=cs),rt)switch(z){case eo:n.blendFuncSeparate(n.ONE,n.ONE_MINUS_SRC_ALPHA,n.ONE,n.ONE_MINUS_SRC_ALPHA);break;case Uh:n.blendFunc(n.ONE,n.ONE);break;case Fh:n.blendFuncSeparate(n.ZERO,n.ONE_MINUS_SRC_COLOR,n.ZERO,n.ONE);break;case Oh:n.blendFuncSeparate(n.DST_COLOR,n.ONE_MINUS_SRC_ALPHA,n.ZERO,n.ONE);break;default:Ct("WebGLState: Invalid blending: ",z);break}else switch(z){case eo:n.blendFuncSeparate(n.SRC_ALPHA,n.ONE_MINUS_SRC_ALPHA,n.ONE,n.ONE_MINUS_SRC_ALPHA);break;case Uh:n.blendFuncSeparate(n.SRC_ALPHA,n.ONE,n.ONE,n.ONE);break;case Fh:Ct("WebGLState: SubtractiveBlending requires material.premultipliedAlpha = true");break;case Oh:Ct("WebGLState: MultiplyBlending requires material.premultipliedAlpha = true");break;default:Ct("WebGLState: Invalid blending: ",z);break}w=null,S=null,T=null,_=null,b.set(0,0,0),F=0,v=z,C=rt}return}qe=qe||be,Ye=Ye||Ne,ht=ht||Be,(be!==M||qe!==R)&&(n.blendEquationSeparate(E[be],E[qe]),M=be,R=qe),(Ne!==w||Be!==S||Ye!==T||ht!==_)&&(n.blendFuncSeparate(N[Ne],N[Be],N[Ye],N[ht]),w=Ne,S=Be,T=Ye,_=ht),(De.equals(b)===!1||gt!==F)&&(n.blendColor(De.r,De.g,De.b,gt),b.copy(De),F=gt),v=z,C=!1}function ie(z,be){z.side===ti?j(n.CULL_FACE):B(n.CULL_FACE);let Ne=z.side===kn;be&&(Ne=!Ne),Z(Ne),z.blending===eo&&z.transparent===!1?W(ta):W(z.blending,z.blendEquation,z.blendSrc,z.blendDst,z.blendEquationAlpha,z.blendSrcAlpha,z.blendDstAlpha,z.blendColor,z.blendAlpha,z.premultipliedAlpha),a.setFunc(z.depthFunc),a.setTest(z.depthTest),a.setMask(z.depthWrite),s.setMask(z.colorWrite);const Be=z.stencilWrite;o.setTest(Be),Be&&(o.setMask(z.stencilWriteMask),o.setFunc(z.stencilFunc,z.stencilRef,z.stencilFuncMask),o.setOp(z.stencilFail,z.stencilZFail,z.stencilZPass)),_e(z.polygonOffset,z.polygonOffsetFactor,z.polygonOffsetUnits),z.alphaToCoverage===!0?B(n.SAMPLE_ALPHA_TO_COVERAGE):j(n.SAMPLE_ALPHA_TO_COVERAGE)}function Z(z){I!==z&&(z?n.frontFace(n.CW):n.frontFace(n.CCW),I=z)}function ge(z){z!==Gx?(B(n.CULL_FACE),z!==U&&(z===Dh?n.cullFace(n.BACK):z===Hx?n.cullFace(n.FRONT):n.cullFace(n.FRONT_AND_BACK))):j(n.CULL_FACE),U=z}function te(z){z!==D&&(H&&n.lineWidth(z),D=z)}function _e(z,be,Ne){z?(B(n.POLYGON_OFFSET_FILL),(O!==be||k!==Ne)&&(O=be,k=Ne,a.getReversed()&&(be=-be,Ne=-Ne),n.polygonOffset(be,Ne))):j(n.POLYGON_OFFSET_FILL)}function le(z){z?B(n.SCISSOR_TEST):j(n.SCISSOR_TEST)}function se(z){z===void 0&&(z=n.TEXTURE0+ne-1),ae!==z&&(n.activeTexture(z),ae=z)}function L(z,be,Ne){Ne===void 0&&(ae===null?Ne=n.TEXTURE0+ne-1:Ne=ae);let Be=we[Ne];Be===void 0&&(Be={type:void 0,texture:void 0},we[Ne]=Be),(Be.type!==z||Be.texture!==be)&&(ae!==Ne&&(n.activeTexture(Ne),ae=Ne),n.bindTexture(z,be||Se[z]),Be.type=z,Be.texture=be)}function Fe(){const z=we[ae];z!==void 0&&z.type!==void 0&&(n.bindTexture(z.type,null),z.type=void 0,z.texture=void 0)}function Pe(){try{n.compressedTexImage2D(...arguments)}catch(z){Ct("WebGLState:",z)}}function Ce(){try{n.compressedTexImage3D(...arguments)}catch(z){Ct("WebGLState:",z)}}function Me(){try{n.texSubImage2D(...arguments)}catch(z){Ct("WebGLState:",z)}}function We(){try{n.texSubImage3D(...arguments)}catch(z){Ct("WebGLState:",z)}}function Le(){try{n.compressedTexSubImage2D(...arguments)}catch(z){Ct("WebGLState:",z)}}function Xe(){try{n.compressedTexSubImage3D(...arguments)}catch(z){Ct("WebGLState:",z)}}function P(){try{n.texStorage2D(...arguments)}catch(z){Ct("WebGLState:",z)}}function y(){try{n.texStorage3D(...arguments)}catch(z){Ct("WebGLState:",z)}}function ee(){try{n.texImage2D(...arguments)}catch(z){Ct("WebGLState:",z)}}function Re(){try{n.texImage3D(...arguments)}catch(z){Ct("WebGLState:",z)}}function Te(z){return f[z]!==void 0?f[z]:n.getParameter(z)}function ze(z,be){f[z]!==be&&(n.pixelStorei(z,be),f[z]=be)}function Oe(z){q.equals(z)===!1&&(n.scissor(z.x,z.y,z.z,z.w),q.copy(z))}function ye(z){ue.equals(z)===!1&&(n.viewport(z.x,z.y,z.z,z.w),ue.copy(z))}function Ae(z,be){let Ne=c.get(be);Ne===void 0&&(Ne=new WeakMap,c.set(be,Ne));let Be=Ne.get(z);Be===void 0&&(Be=n.getUniformBlockIndex(be,z.name),n.uniformBlockBinding(be,Be,Be),Ne.set(z,Be))}function Ge(z,be,Ne){const qe=c.get(be).get(z);l[qe]!==Ne&&(n.bindBufferBase(n.UNIFORM_BUFFER,qe,Ne),l[qe]=Ne)}function Qe(){n.disable(n.BLEND),n.disable(n.CULL_FACE),n.disable(n.DEPTH_TEST),n.disable(n.POLYGON_OFFSET_FILL),n.disable(n.SCISSOR_TEST),n.disable(n.STENCIL_TEST),n.disable(n.SAMPLE_ALPHA_TO_COVERAGE),n.blendEquation(n.FUNC_ADD),n.blendFunc(n.ONE,n.ZERO),n.blendFuncSeparate(n.ONE,n.ZERO,n.ONE,n.ZERO),n.blendColor(0,0,0,0),n.colorMask(!0,!0,!0,!0),n.clearColor(0,0,0,0),n.depthMask(!0),n.depthFunc(n.LESS),a.setReversed(!1),n.clearDepth(1),n.stencilMask(4294967295),n.stencilFunc(n.ALWAYS,0,4294967295),n.stencilOp(n.KEEP,n.KEEP,n.KEEP),n.clearStencil(0),n.cullFace(n.BACK),n.frontFace(n.CCW),n.polygonOffset(0,0),n.activeTexture(n.TEXTURE0),n.bindFramebuffer(n.FRAMEBUFFER,null),n.bindFramebuffer(n.DRAW_FRAMEBUFFER,null),n.bindFramebuffer(n.READ_FRAMEBUFFER,null),n.useProgram(null),n.lineWidth(1),n.scissor(0,0,n.canvas.width,n.canvas.height),n.viewport(0,0,n.canvas.width,n.canvas.height),n.pixelStorei(n.PACK_ALIGNMENT,4),n.pixelStorei(n.UNPACK_ALIGNMENT,4),n.pixelStorei(n.UNPACK_FLIP_Y_WEBGL,!1),n.pixelStorei(n.UNPACK_PREMULTIPLY_ALPHA_WEBGL,!1),n.pixelStorei(n.UNPACK_COLORSPACE_CONVERSION_WEBGL,n.BROWSER_DEFAULT_WEBGL),n.pixelStorei(n.PACK_ROW_LENGTH,0),n.pixelStorei(n.PACK_SKIP_PIXELS,0),n.pixelStorei(n.PACK_SKIP_ROWS,0),n.pixelStorei(n.UNPACK_ROW_LENGTH,0),n.pixelStorei(n.UNPACK_IMAGE_HEIGHT,0),n.pixelStorei(n.UNPACK_SKIP_PIXELS,0),n.pixelStorei(n.UNPACK_SKIP_ROWS,0),n.pixelStorei(n.UNPACK_SKIP_IMAGES,0),u={},f={},ae=null,we={},h={},l={},d=new WeakMap,g=[],x=null,m=!1,v=null,M=null,w=null,S=null,R=null,T=null,_=null,b=new bt(0,0,0),F=0,C=!1,I=null,U=null,D=null,O=null,k=null,q.set(0,0,n.canvas.width,n.canvas.height),ue.set(0,0,n.canvas.width,n.canvas.height),s.reset(),a.reset(),o.reset()}return{buffers:{color:s,depth:a,stencil:o},enable:B,disable:j,bindFramebuffer:V,getBoundFramebuffer:Q,drawBuffers:G,useProgram:J,setBlending:W,setMaterial:ie,setFlipSided:Z,setCullFace:ge,setLineWidth:te,setPolygonOffset:_e,setScissorTest:le,activeTexture:se,bindTexture:L,unbindTexture:Fe,compressedTexImage2D:Pe,compressedTexImage3D:Ce,texImage2D:ee,texImage3D:Re,pixelStorei:ze,getParameter:Te,updateUBOMapping:Ae,uniformBlockBinding:Ge,texStorage2D:P,texStorage3D:y,texSubImage2D:Me,texSubImage3D:We,compressedTexSubImage2D:Le,compressedTexSubImage3D:Xe,scissor:Oe,viewport:ye,reset:Qe}}function EE(n,e,t,i,r,s,a){const o=e.has("WEBGL_multisampled_render_to_texture")?e.get("WEBGL_multisampled_render_to_texture"):null,l=typeof navigator>"u"?!1:/OculusBrowser/g.test(navigator.userAgent),c=new ke,u=new WeakMap,f=new Set;let h;const d=new WeakMap,g=new Set,x=new FinalizationRegistry(P=>g.delete(P));let m=!1;try{m=typeof OffscreenCanvas<"u"&&new OffscreenCanvas(1,1).getContext("2d")!==null}catch{}function v(P,y){return m?new OffscreenCanvas(P,y):Vl("canvas")}function M(P,y,ee){let Re=1;const Te=Xe(P);if((Te.width>ee||Te.height>ee)&&(Re=ee/Math.max(Te.width,Te.height)),Re<1)if(typeof HTMLImageElement<"u"&&P instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&P instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&P instanceof ImageBitmap||typeof VideoFrame<"u"&&P instanceof VideoFrame){const ze=Math.floor(Re*Te.width),Oe=Math.floor(Re*Te.height);h===void 0&&(h=v(ze,Oe));const ye=y?v(ze,Oe):h;return ye.width=ze,ye.height=Oe,ye.getContext("2d").drawImage(P,0,0,ze,Oe),pt("WebGLRenderer: Texture has been resized from ("+Te.width+"x"+Te.height+") to ("+ze+"x"+Oe+")."),ye}else return"data"in P&&pt("WebGLRenderer: Image in DataTexture is too big ("+Te.width+"x"+Te.height+")."),P;return P}function w(P){return P.type===gi&&(e.has("OES_texture_float_linear")===!1||e.has("EXT_color_buffer_float")===!1)?!1:P.generateMipmaps}function S(P){n.generateMipmap(P)}function R(P){return P.isWebGLCubeRenderTarget?n.TEXTURE_CUBE_MAP:P.isWebGL3DRenderTarget?n.TEXTURE_3D:P.isWebGLArrayRenderTarget||P.isCompressedArrayTexture?n.TEXTURE_2D_ARRAY:n.TEXTURE_2D}function T(P,y,ee,Re,Te,ze=!1){if(P!==null){if(n[P]!==void 0)return n[P];pt("WebGLRenderer: Attempt to use non-existing WebGL internal format '"+P+"'")}let Oe;Re&&(Oe=e.get("EXT_texture_norm16"),Oe||pt("WebGLRenderer: Unable to use normalized textures without EXT_texture_norm16 extension"));let ye=y;if(y===n.RED&&(ee===n.FLOAT&&(ye=n.R32F),ee===n.HALF_FLOAT&&(ye=n.R16F),ee===n.UNSIGNED_BYTE&&(ye=n.R8),ee===n.UNSIGNED_SHORT&&Oe&&(ye=Oe.R16_EXT),ee===n.SHORT&&Oe&&(ye=Oe.R16_SNORM_EXT)),y===n.RED_INTEGER&&(ee===n.UNSIGNED_BYTE&&(ye=n.R8UI),ee===n.UNSIGNED_SHORT&&(ye=n.R16UI),ee===n.UNSIGNED_INT&&(ye=n.R32UI),ee===n.BYTE&&(ye=n.R8I),ee===n.SHORT&&(ye=n.R16I),ee===n.INT&&(ye=n.R32I)),y===n.RG&&(ee===n.FLOAT&&(ye=n.RG32F),ee===n.HALF_FLOAT&&(ye=n.RG16F),ee===n.UNSIGNED_BYTE&&(ye=n.RG8),ee===n.UNSIGNED_SHORT&&Oe&&(ye=Oe.RG16_EXT),ee===n.SHORT&&Oe&&(ye=Oe.RG16_SNORM_EXT)),y===n.RG_INTEGER&&(ee===n.UNSIGNED_BYTE&&(ye=n.RG8UI),ee===n.UNSIGNED_SHORT&&(ye=n.RG16UI),ee===n.UNSIGNED_INT&&(ye=n.RG32UI),ee===n.BYTE&&(ye=n.RG8I),ee===n.SHORT&&(ye=n.RG16I),ee===n.INT&&(ye=n.RG32I)),y===n.RGB_INTEGER&&(ee===n.UNSIGNED_BYTE&&(ye=n.RGB8UI),ee===n.UNSIGNED_SHORT&&(ye=n.RGB16UI),ee===n.UNSIGNED_INT&&(ye=n.RGB32UI),ee===n.BYTE&&(ye=n.RGB8I),ee===n.SHORT&&(ye=n.RGB16I),ee===n.INT&&(ye=n.RGB32I)),y===n.RGBA_INTEGER&&(ee===n.UNSIGNED_BYTE&&(ye=n.RGBA8UI),ee===n.UNSIGNED_SHORT&&(ye=n.RGBA16UI),ee===n.UNSIGNED_INT&&(ye=n.RGBA32UI),ee===n.BYTE&&(ye=n.RGBA8I),ee===n.SHORT&&(ye=n.RGBA16I),ee===n.INT&&(ye=n.RGBA32I)),y===n.RGB&&(ee===n.UNSIGNED_SHORT&&Oe&&(ye=Oe.RGB16_EXT),ee===n.SHORT&&Oe&&(ye=Oe.RGB16_SNORM_EXT),ee===n.UNSIGNED_INT_5_9_9_9_REV&&(ye=n.RGB9_E5),ee===n.UNSIGNED_INT_10F_11F_11F_REV&&(ye=n.R11F_G11F_B10F)),y===n.RGBA){const Ae=ze?Hl:Tt.getTransfer(Te);ee===n.FLOAT&&(ye=n.RGBA32F),ee===n.HALF_FLOAT&&(ye=n.RGBA16F),ee===n.UNSIGNED_BYTE&&(ye=Ae===Ot?n.SRGB8_ALPHA8:n.RGBA8),ee===n.UNSIGNED_SHORT&&Oe&&(ye=Oe.RGBA16_EXT),ee===n.SHORT&&Oe&&(ye=Oe.RGBA16_SNORM_EXT),ee===n.UNSIGNED_SHORT_4_4_4_4&&(ye=n.RGBA4),ee===n.UNSIGNED_SHORT_5_5_5_1&&(ye=n.RGB5_A1)}return(ye===n.R16F||ye===n.R32F||ye===n.RG16F||ye===n.RG32F||ye===n.RGBA16F||ye===n.RGBA32F)&&e.get("EXT_color_buffer_float"),ye}function _(P,y){let ee;return P?y===null||y===er||y===fa?ee=n.DEPTH24_STENCIL8:y===gi?ee=n.DEPTH32F_STENCIL8:y===mo&&(ee=n.DEPTH24_STENCIL8,pt("DepthTexture: 16 bit depth attachment is not supported with stencil. Using 24-bit attachment.")):y===null||y===er||y===fa?ee=n.DEPTH_COMPONENT24:y===gi?ee=n.DEPTH_COMPONENT32F:y===mo&&(ee=n.DEPTH_COMPONENT16),ee}function b(P,y){return w(P)===!0||P.isFramebufferTexture&&P.minFilter!==Qt&&P.minFilter!==Xn?Math.log2(Math.max(y.width,y.height))+1:P.mipmaps.length>0?P.mipmaps.length:P.isCompressedTexture&&Array.isArray(P.image)?y.mipmaps.length:1}function F(P){const y=new WeakRef(P);i.get(P).__ref=y,g.add(y),x.register(P,y,y)}function C(P){const y=i.get(P).__ref;y!==void 0&&(g.delete(y),x.unregister(y))}function I(P){D(P.target)}function U(P){O(P.target)}function D(P){P.removeEventListener("dispose",I),C(P),ne(P),P.isVideoTexture&&u.delete(P),P.isHTMLTexture&&f.delete(P)}function O(P){P.removeEventListener("dispose",U),C(P),fe(P)}function k(){for(const P of g){const y=P.deref();y!==void 0&&(y.isRenderTarget===!0?O(y):D(y))}g.clear(),f.clear()}function ne(P){const y=i.get(P);if(y.__webglInit===void 0)return;const ee=P.source,Re=d.get(ee);if(Re){const Te=Re[y.__cacheKey];Te.usedTimes--,Te.usedTimes===0&&H(P),Object.keys(Re).length===0&&d.delete(ee)}i.remove(P)}function H(P){const y=i.get(P);n.deleteTexture(y.__webglTexture);const ee=P.source,Re=d.get(ee);delete Re[y.__cacheKey],a.memory.textures--}function fe(P){const y=i.get(P);y.__depthDisposeCallback&&y.__depthDisposeCallback();const ee=P.depthTexture;if(ee&&ee.renderTarget===P&&D(ee),P.isWebGLCubeRenderTarget)for(let Te=0;Te<6;Te++){if(Array.isArray(y.__webglFramebuffer[Te]))for(let ze=0;ze<y.__webglFramebuffer[Te].length;ze++)n.deleteFramebuffer(y.__webglFramebuffer[Te][ze]);else n.deleteFramebuffer(y.__webglFramebuffer[Te]);y.__webglDepthbuffer&&n.deleteRenderbuffer(y.__webglDepthbuffer[Te])}else{if(Array.isArray(y.__webglFramebuffer))for(let Te=0;Te<y.__webglFramebuffer.length;Te++)n.deleteFramebuffer(y.__webglFramebuffer[Te]);else n.deleteFramebuffer(y.__webglFramebuffer);if(y.__webglDepthbuffer&&n.deleteRenderbuffer(y.__webglDepthbuffer),y.__webglMultisampledFramebuffer&&n.deleteFramebuffer(y.__webglMultisampledFramebuffer),y.__webglColorRenderbuffer)for(let Te=0;Te<y.__webglColorRenderbuffer.length;Te++)y.__webglColorRenderbuffer[Te]&&n.deleteRenderbuffer(y.__webglColorRenderbuffer[Te]);y.__webglDepthRenderbuffer&&n.deleteRenderbuffer(y.__webglDepthRenderbuffer)}const Re=P.textures;for(let Te=0,ze=Re.length;Te<ze;Te++){const Oe=i.get(Re[Te]);Oe.__webglTexture&&(n.deleteTexture(Oe.__webglTexture),a.memory.textures--),i.remove(Re[Te])}i.remove(P)}let $=0;function ae(){$=0}function we(){return $}function ce(P){$=P}function ve(){const P=$;return P>=r.maxTextures&&pt("WebGLTextures: Trying to use "+(P+1)+" texture units while this GPU supports only "+r.maxTextures),$+=1,P}function q(P){const y=[];return y.push(P.wrapS),y.push(P.wrapT),y.push(P.wrapR||0),y.push(P.magFilter),y.push(P.minFilter),y.push(P.anisotropy),y.push(P.internalFormat),y.push(P.format),y.push(P.type),y.push(P.generateMipmaps),y.push(P.mipmapsAutoUpdate),y.push(P.premultiplyAlpha),y.push(P.flipY),y.push(P.unpackAlignment),y.push(P.colorSpace),y.join()}function ue(P,y){const ee=i.get(P);if(P.isVideoTexture&&We(P),P.isRenderTargetTexture===!1&&P.isExternalTexture!==!0&&P.version>0&&ee.__version!==P.version){const Re=P.image;if(Re===null)pt("WebGLRenderer: Texture marked for update but no image data found.");else if(Re.complete===!1)pt("WebGLRenderer: Texture marked for update but image is incomplete");else{W(ee,P,y);return}}else P.isExternalTexture&&(ee.__webglTexture=P.sourceTexture?P.sourceTexture:null);t.bindTexture(n.TEXTURE_2D,ee.__webglTexture,n.TEXTURE0+y)}function de(P,y){const ee=i.get(P);if(P.isRenderTargetTexture===!1&&P.version>0&&ee.__version!==P.version){W(ee,P,y);return}else P.isExternalTexture&&(ee.__webglTexture=P.sourceTexture?P.sourceTexture:null);t.bindTexture(n.TEXTURE_2D_ARRAY,ee.__webglTexture,n.TEXTURE0+y)}function Se(P,y){const ee=i.get(P);if(P.isRenderTargetTexture===!1&&P.version>0&&ee.__version!==P.version){W(ee,P,y);return}t.bindTexture(n.TEXTURE_3D,ee.__webglTexture,n.TEXTURE0+y)}function B(P,y){const ee=i.get(P);if(P.version>0&&ee.__version!==P.version){ie(ee,P,y);return}t.bindTexture(n.TEXTURE_CUBE_MAP,ee.__webglTexture,n.TEXTURE0+y)}const j={[wu]:n.REPEAT,[mr]:n.CLAMP_TO_EDGE,[Eu]:n.MIRRORED_REPEAT},V={[Qt]:n.NEAREST,[gc]:n.NEAREST_MIPMAP_NEAREST,[zh]:n.NEAREST_MIPMAP_LINEAR,[Xn]:n.LINEAR,[oM]:n.LINEAR_MIPMAP_NEAREST,[ua]:n.LINEAR_MIPMAP_LINEAR},Q={[fM]:n.NEVER,[Tm]:n.ALWAYS,[hM]:n.LESS,[wm]:n.LEQUAL,[dM]:n.EQUAL,[Em]:n.GEQUAL,[pM]:n.GREATER,[mM]:n.NOTEQUAL};function G(P,y){let ee=y.magFilter,Re=y.minFilter;if(y.type===gi&&y.format!==wr&&y.format!==dr&&e.has("OES_texture_float_linear")===!1&&((ee!==Qt||Re!==Qt&&Re!==gc)&&vr("WebGLRenderer: Unable to use linear filtering with floating point textures. OES_texture_float_linear not supported on this device. Falling back to nearest filtering."),ee=Qt,Re=Re!==Qt&&Re!==Xn&&y.mipmaps.length>0?gc:Qt),n.texParameteri(P,n.TEXTURE_WRAP_S,j[y.wrapS]),n.texParameteri(P,n.TEXTURE_WRAP_T,j[y.wrapT]),(P===n.TEXTURE_3D||P===n.TEXTURE_2D_ARRAY)&&n.texParameteri(P,n.TEXTURE_WRAP_R,j[y.wrapR]),n.texParameteri(P,n.TEXTURE_MAG_FILTER,V[ee]),n.texParameteri(P,n.TEXTURE_MIN_FILTER,V[Re]),y.compareFunction&&(n.texParameteri(P,n.TEXTURE_COMPARE_MODE,n.COMPARE_REF_TO_TEXTURE),n.texParameteri(P,n.TEXTURE_COMPARE_FUNC,Q[y.compareFunction])),e.has("EXT_texture_filter_anisotropic")===!0){if(y.magFilter===Qt||y.minFilter!==zh&&y.minFilter!==ua||y.type===gi&&e.has("OES_texture_float_linear")===!1)return;if(y.anisotropy>1||i.get(y).__currentAnisotropy){const Te=e.get("EXT_texture_filter_anisotropic");n.texParameterf(P,Te.TEXTURE_MAX_ANISOTROPY_EXT,Math.min(y.anisotropy,r.getMaxAnisotropy())),i.get(y).__currentAnisotropy=y.anisotropy}}}function J(P,y){let ee=!1;P.__webglInit===void 0&&(P.__webglInit=!0,y.addEventListener("dispose",I),F(y));const Re=y.source;let Te=d.get(Re);Te===void 0&&(Te={},d.set(Re,Te));const ze=q(y);if(ze!==P.__cacheKey){Te[ze]===void 0&&(Te[ze]={texture:n.createTexture(),usedTimes:0},a.memory.textures++,ee=!0),Te[ze].usedTimes++;const Oe=Te[P.__cacheKey];Oe!==void 0&&(Te[P.__cacheKey].usedTimes--,Oe.usedTimes===0&&H(y)),P.__cacheKey=ze,P.__webglTexture=Te[ze].texture}return ee}function E(P,y,ee){return Math.floor(Math.floor(P/ee)/y)}function N(P,y,ee,Re){const ze=P.updateRanges;if(ze.length===0)t.texSubImage2D(n.TEXTURE_2D,0,0,0,y.width,y.height,ee,Re,y.data);else{ze.sort((Qe,z)=>Qe.start-z.start);let Oe=0;for(let Qe=1;Qe<ze.length;Qe++){const z=ze[Oe],be=ze[Qe],Ne=z.start+z.count,Be=E(be.start,y.width,4),qe=E(z.start,y.width,4);be.start<=Ne+1&&Be===qe&&E(be.start+be.count-1,y.width,4)===Be?z.count=Math.max(z.count,be.start+be.count-z.start):(++Oe,ze[Oe]=be)}ze.length=Oe+1;const ye=t.getParameter(n.UNPACK_ROW_LENGTH),Ae=t.getParameter(n.UNPACK_SKIP_PIXELS),Ge=t.getParameter(n.UNPACK_SKIP_ROWS);t.pixelStorei(n.UNPACK_ROW_LENGTH,y.width);for(let Qe=0,z=ze.length;Qe<z;Qe++){const be=ze[Qe],Ne=Math.floor(be.start/4),Be=Math.ceil(be.count/4),qe=Ne%y.width,Ye=Math.floor(Ne/y.width),ht=Be,De=1;t.pixelStorei(n.UNPACK_SKIP_PIXELS,qe),t.pixelStorei(n.UNPACK_SKIP_ROWS,Ye),t.texSubImage2D(n.TEXTURE_2D,0,qe,Ye,ht,De,ee,Re,y.data)}P.clearUpdateRanges(),t.pixelStorei(n.UNPACK_ROW_LENGTH,ye),t.pixelStorei(n.UNPACK_SKIP_PIXELS,Ae),t.pixelStorei(n.UNPACK_SKIP_ROWS,Ge)}}function W(P,y,ee){let Re=n.TEXTURE_2D;(y.isDataArrayTexture||y.isCompressedArrayTexture)&&(Re=n.TEXTURE_2D_ARRAY),y.isData3DTexture&&(Re=n.TEXTURE_3D);const Te=J(P,y),ze=y.source;t.bindTexture(Re,P.__webglTexture,n.TEXTURE0+ee);const Oe=i.get(ze);if(ze.version!==Oe.__version||Te===!0){if(t.activeTexture(n.TEXTURE0+ee),(typeof ImageBitmap<"u"&&y.image instanceof ImageBitmap)===!1){const De=Tt.getPrimaries(Tt.workingColorSpace),gt=y.colorSpace===Or?null:Tt.getPrimaries(y.colorSpace),rt=y.colorSpace===Or||De===gt?n.NONE:n.BROWSER_DEFAULT_WEBGL;t.pixelStorei(n.UNPACK_FLIP_Y_WEBGL,y.flipY),t.pixelStorei(n.UNPACK_PREMULTIPLY_ALPHA_WEBGL,y.premultiplyAlpha),t.pixelStorei(n.UNPACK_COLORSPACE_CONVERSION_WEBGL,rt)}t.pixelStorei(n.UNPACK_ALIGNMENT,y.unpackAlignment);let Ae=M(y.image,!1,r.maxTextureSize);Ae=Le(y,Ae);const Ge=s.convert(y.format,y.colorSpace),Qe=s.convert(y.type);let z=T(y.internalFormat,Ge,Qe,y.normalized,y.colorSpace,y.isVideoTexture);G(Re,y);let be;const Ne=y.mipmaps,Be=y.isVideoTexture!==!0,qe=Oe.__version===void 0||Te===!0,Ye=ze.dataReady,ht=b(y,Ae);if(y.isDepthTexture)z=_(y.format===dr,y.type),qe&&(Be?t.texStorage2D(n.TEXTURE_2D,1,z,Ae.width,Ae.height):t.texImage2D(n.TEXTURE_2D,0,z,Ae.width,Ae.height,0,Ge,Qe,null));else if(y.isDataTexture)if(Ne.length>0){Be&&qe&&t.texStorage2D(n.TEXTURE_2D,ht,z,Ne[0].width,Ne[0].height);for(let De=0,gt=Ne.length;De<gt;De++)be=Ne[De],Be?Ye&&t.texSubImage2D(n.TEXTURE_2D,De,0,0,be.width,be.height,Ge,Qe,be.data):t.texImage2D(n.TEXTURE_2D,De,z,be.width,be.height,0,Ge,Qe,be.data);y.generateMipmaps=!1}else Be?(qe&&t.texStorage2D(n.TEXTURE_2D,ht,z,Ae.width,Ae.height),Ye&&N(y,Ae,Ge,Qe)):t.texImage2D(n.TEXTURE_2D,0,z,Ae.width,Ae.height,0,Ge,Qe,Ae.data);else if(y.isCompressedTexture)if(y.isCompressedArrayTexture){Be&&qe&&t.texStorage3D(n.TEXTURE_2D_ARRAY,ht,z,Ne[0].width,Ne[0].height,Ae.depth);for(let De=0,gt=Ne.length;De<gt;De++)if(be=Ne[De],y.format!==Xi)if(Ge!==null)if(Be){if(Ye)if(y.layerUpdates.size>0){const rt=Ed(be.width,be.height,y.format,y.type);for(const Ze of y.layerUpdates){const _t=be.data.subarray(Ze*rt/be.data.BYTES_PER_ELEMENT,(Ze+1)*rt/be.data.BYTES_PER_ELEMENT);t.compressedTexSubImage3D(n.TEXTURE_2D_ARRAY,De,0,0,Ze,be.width,be.height,1,Ge,_t)}}else t.compressedTexSubImage3D(n.TEXTURE_2D_ARRAY,De,0,0,0,be.width,be.height,Ae.depth,Ge,be.data)}else t.compressedTexImage3D(n.TEXTURE_2D_ARRAY,De,z,be.width,be.height,Ae.depth,0,be.data,0,0);else pt("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()");else Be?Ye&&t.texSubImage3D(n.TEXTURE_2D_ARRAY,De,0,0,0,be.width,be.height,Ae.depth,Ge,Qe,be.data):t.texImage3D(n.TEXTURE_2D_ARRAY,De,z,be.width,be.height,Ae.depth,0,Ge,Qe,be.data);y.layerUpdates.size>0&&y.clearLayerUpdates()}else{Be&&qe&&t.texStorage2D(n.TEXTURE_2D,ht,z,Ne[0].width,Ne[0].height);for(let De=0,gt=Ne.length;De<gt;De++)be=Ne[De],y.format!==Xi?Ge!==null?Be?Ye&&t.compressedTexSubImage2D(n.TEXTURE_2D,De,0,0,be.width,be.height,Ge,be.data):t.compressedTexImage2D(n.TEXTURE_2D,De,z,be.width,be.height,0,be.data):pt("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()"):Be?Ye&&t.texSubImage2D(n.TEXTURE_2D,De,0,0,be.width,be.height,Ge,Qe,be.data):t.texImage2D(n.TEXTURE_2D,De,z,be.width,be.height,0,Ge,Qe,be.data)}else if(y.isDataArrayTexture)if(Be){if(qe&&t.texStorage3D(n.TEXTURE_2D_ARRAY,ht,z,Ae.width,Ae.height,Ae.depth),Ye)if(y.layerUpdates.size>0){const De=Ed(Ae.width,Ae.height,y.format,y.type);for(const gt of y.layerUpdates){const rt=Ae.data.subarray(gt*De/Ae.data.BYTES_PER_ELEMENT,(gt+1)*De/Ae.data.BYTES_PER_ELEMENT);t.texSubImage3D(n.TEXTURE_2D_ARRAY,0,0,0,gt,Ae.width,Ae.height,1,Ge,Qe,rt)}y.clearLayerUpdates()}else t.texSubImage3D(n.TEXTURE_2D_ARRAY,0,0,0,0,Ae.width,Ae.height,Ae.depth,Ge,Qe,Ae.data)}else t.texImage3D(n.TEXTURE_2D_ARRAY,0,z,Ae.width,Ae.height,Ae.depth,0,Ge,Qe,Ae.data);else if(y.isData3DTexture)Be?(qe&&t.texStorage3D(n.TEXTURE_3D,ht,z,Ae.width,Ae.height,Ae.depth),Ye&&t.texSubImage3D(n.TEXTURE_3D,0,0,0,0,Ae.width,Ae.height,Ae.depth,Ge,Qe,Ae.data)):t.texImage3D(n.TEXTURE_3D,0,z,Ae.width,Ae.height,Ae.depth,0,Ge,Qe,Ae.data);else if(y.isFramebufferTexture){if(qe)if(Be)t.texStorage2D(n.TEXTURE_2D,ht,z,Ae.width,Ae.height);else{let De=Ae.width,gt=Ae.height;for(let rt=0;rt<ht;rt++)t.texImage2D(n.TEXTURE_2D,rt,z,De,gt,0,Ge,Qe,null),De>>=1,gt>>=1}}else if(y.isHTMLTexture){if(typeof n.texElementSubImage2D=="function"){const De=n.canvas;if(De.getAttribute("content")!=="drawable"&&De.setAttribute("content","drawable"),Ae.hasAttribute("drawable")||Ae.setAttribute("drawable",""),Ae.parentNode!==De){De.appendChild(Ae),f.add(y),De.onpaint=_t=>{const sn=_t.changedElements;for(const Ai of f)sn.includes(Ai.image)&&(Ai.needsUpdate=!0)},De.requestPaint();return}let gt;try{gt=De.getElementImageDefaultSize(Ae)}catch(_t){if(_t.name!=="InvalidStateError")throw _t;De.requestPaint();return}const rt=Math.ceil(gt.width),Ze=Math.ceil(gt.height);if(rt===0||Ze===0)return;(qe||P.__width!==rt||P.__height!==Ze)&&(t.texImage2D(n.TEXTURE_2D,0,n.RGBA8,rt,Ze,0,n.RGBA,n.UNSIGNED_BYTE,null),P.__width=rt,P.__height=Ze),n.texElementSubImage2D(n.TEXTURE_2D,0,0,0,Ae,{width:rt,height:Ze}),n.texParameteri(n.TEXTURE_2D,n.TEXTURE_MIN_FILTER,n.LINEAR),n.texParameteri(n.TEXTURE_2D,n.TEXTURE_WRAP_S,n.CLAMP_TO_EDGE),n.texParameteri(n.TEXTURE_2D,n.TEXTURE_WRAP_T,n.CLAMP_TO_EDGE)}}else if(Ne.length>0){if(Be&&qe){const De=Xe(Ne[0]);t.texStorage2D(n.TEXTURE_2D,ht,z,De.width,De.height)}for(let De=0,gt=Ne.length;De<gt;De++)be=Ne[De],Be?Ye&&t.texSubImage2D(n.TEXTURE_2D,De,0,0,Ge,Qe,be):t.texImage2D(n.TEXTURE_2D,De,z,Ge,Qe,be);y.generateMipmaps=!1}else if(Be){if(qe){const De=Xe(Ae);t.texStorage2D(n.TEXTURE_2D,ht,z,De.width,De.height)}Ye&&t.texSubImage2D(n.TEXTURE_2D,0,0,0,Ge,Qe,Ae)}else t.texImage2D(n.TEXTURE_2D,0,z,Ge,Qe,Ae);w(y)&&y.mipmapsAutoUpdate===!0&&S(Re),Oe.__version=ze.version,y.onUpdate&&y.onUpdate(y)}P.__version=y.version}function ie(P,y,ee){if(y.image.length!==6)return;const Re=J(P,y),Te=y.source;t.bindTexture(n.TEXTURE_CUBE_MAP,P.__webglTexture,n.TEXTURE0+ee);const ze=i.get(Te);if(Te.version!==ze.__version||Re===!0){t.activeTexture(n.TEXTURE0+ee);const Oe=Tt.getPrimaries(Tt.workingColorSpace),ye=y.colorSpace===Or?null:Tt.getPrimaries(y.colorSpace),Ae=y.colorSpace===Or||Oe===ye?n.NONE:n.BROWSER_DEFAULT_WEBGL;t.pixelStorei(n.UNPACK_FLIP_Y_WEBGL,y.flipY),t.pixelStorei(n.UNPACK_PREMULTIPLY_ALPHA_WEBGL,y.premultiplyAlpha),t.pixelStorei(n.UNPACK_ALIGNMENT,y.unpackAlignment),t.pixelStorei(n.UNPACK_COLORSPACE_CONVERSION_WEBGL,Ae);const Ge=y.isCompressedTexture||y.image[0].isCompressedTexture,Qe=y.image[0]&&y.image[0].isDataTexture,z=[];for(let Ze=0;Ze<6;Ze++)!Ge&&!Qe?z[Ze]=M(y.image[Ze],!0,r.maxCubemapSize):z[Ze]=Qe?y.image[Ze].image:y.image[Ze],z[Ze]=Le(y,z[Ze]);const be=z[0],Ne=s.convert(y.format,y.colorSpace),Be=s.convert(y.type);let qe=T(y.internalFormat,Ne,Be,y.normalized,y.colorSpace);const Ye=y.isVideoTexture!==!0,ht=ze.__version===void 0||Re===!0,De=Te.dataReady;let gt=b(y,be);G(n.TEXTURE_CUBE_MAP,y);let rt;if(y.isDepthTexture){if(qe=_(y.format===dr,y.type),ht)if(Ye)t.texStorage2D(n.TEXTURE_CUBE_MAP,1,qe,be.width,be.height);else for(let Ze=0;Ze<6;Ze++)t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,0,qe,be.width,be.height,0,Ne,Be,null)}else if(Ge){Ye&&ht&&t.texStorage2D(n.TEXTURE_CUBE_MAP,gt,qe,be.width,be.height);for(let Ze=0;Ze<6;Ze++){rt=z[Ze].mipmaps;for(let _t=0;_t<rt.length;_t++){const sn=rt[_t];y.format!==Xi?Ne!==null?Ye?De&&t.compressedTexSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,_t,0,0,sn.width,sn.height,Ne,sn.data):t.compressedTexImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,_t,qe,sn.width,sn.height,0,sn.data):pt("WebGLRenderer: Attempt to load unsupported compressed texture format in .setTextureCube()"):Ye?De&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,_t,0,0,sn.width,sn.height,Ne,Be,sn.data):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,_t,qe,sn.width,sn.height,0,Ne,Be,sn.data)}}}else{if(rt=y.mipmaps,Ye&&ht){rt.length>0&&gt++;const Ze=Xe(z[0]);t.texStorage2D(n.TEXTURE_CUBE_MAP,gt,qe,Ze.width,Ze.height)}for(let Ze=0;Ze<6;Ze++)if(Qe){Ye?De&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,0,0,0,z[Ze].width,z[Ze].height,Ne,Be,z[Ze].data):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,0,qe,z[Ze].width,z[Ze].height,0,Ne,Be,z[Ze].data);for(let _t=0;_t<rt.length;_t++){const Ai=rt[_t].image[Ze].image;Ye?De&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,_t+1,0,0,Ai.width,Ai.height,Ne,Be,Ai.data):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,_t+1,qe,Ai.width,Ai.height,0,Ne,Be,Ai.data)}}else{Ye?De&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,0,0,0,Ne,Be,z[Ze]):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,0,qe,Ne,Be,z[Ze]);for(let _t=0;_t<rt.length;_t++){const sn=rt[_t];Ye?De&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,_t+1,0,0,Ne,Be,sn.image[Ze]):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+Ze,_t+1,qe,Ne,Be,sn.image[Ze])}}}w(y)&&y.mipmapsAutoUpdate===!0&&S(n.TEXTURE_CUBE_MAP),ze.__version=Te.version,y.onUpdate&&y.onUpdate(y)}P.__version=y.version}function Z(P,y,ee,Re,Te,ze){const Oe=s.convert(ee.format,ee.colorSpace),ye=s.convert(ee.type),Ae=T(ee.internalFormat,Oe,ye,ee.normalized,ee.colorSpace),Ge=i.get(y),Qe=i.get(ee);if(Qe.__renderTarget=y,!Ge.__hasExternalTextures){const z=Math.max(1,y.width>>ze),be=Math.max(1,y.height>>ze);Te===n.TEXTURE_3D||Te===n.TEXTURE_2D_ARRAY?t.texImage3D(Te,ze,Ae,z,be,y.depth,0,Oe,ye,null):t.texImage2D(Te,ze,Ae,z,be,0,Oe,ye,null)}t.bindFramebuffer(n.FRAMEBUFFER,P),Me(y)?o.framebufferTexture2DMultisampleEXT(n.FRAMEBUFFER,Re,Te,Qe.__webglTexture,0,Ce(y)):(Te===n.TEXTURE_2D||Te>=n.TEXTURE_CUBE_MAP_POSITIVE_X&&Te<=n.TEXTURE_CUBE_MAP_NEGATIVE_Z)&&n.framebufferTexture2D(n.FRAMEBUFFER,Re,Te,Qe.__webglTexture,ze),t.bindFramebuffer(n.FRAMEBUFFER,null)}function ge(P,y,ee){if(n.bindRenderbuffer(n.RENDERBUFFER,P),y.depthBuffer){const Re=y.depthTexture,Te=Re&&Re.isDepthTexture?Re.type:null,ze=_(y.stencilBuffer,Te),Oe=y.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT;Me(y)?o.renderbufferStorageMultisampleEXT(n.RENDERBUFFER,Ce(y),ze,y.width,y.height):ee?n.renderbufferStorageMultisample(n.RENDERBUFFER,Ce(y),ze,y.width,y.height):n.renderbufferStorage(n.RENDERBUFFER,ze,y.width,y.height),n.framebufferRenderbuffer(n.FRAMEBUFFER,Oe,n.RENDERBUFFER,P)}else{const Re=y.textures;for(let Te=0;Te<Re.length;Te++){const ze=Re[Te],Oe=s.convert(ze.format,ze.colorSpace),ye=s.convert(ze.type),Ae=T(ze.internalFormat,Oe,ye,ze.normalized,ze.colorSpace);Me(y)?o.renderbufferStorageMultisampleEXT(n.RENDERBUFFER,Ce(y),Ae,y.width,y.height):ee?n.renderbufferStorageMultisample(n.RENDERBUFFER,Ce(y),Ae,y.width,y.height):n.renderbufferStorage(n.RENDERBUFFER,Ae,y.width,y.height)}}n.bindRenderbuffer(n.RENDERBUFFER,null)}function te(P,y,ee){const Re=y.isWebGLCubeRenderTarget===!0;if(t.bindFramebuffer(n.FRAMEBUFFER,P),!(y.depthTexture&&y.depthTexture.isDepthTexture))throw new Error("THREE.WebGLTextures: renderTarget.depthTexture must be an instance of THREE.DepthTexture.");const Te=i.get(y.depthTexture);Te.__renderTarget=y;const ze=Re?y.depthTexture.image[0]:y.depthTexture.image;(!Te.__webglTexture||ze.width!==y.width||ze.height!==y.height)&&(ze.width=y.width,ze.height=y.height,y.depthTexture.needsUpdate=!0),Re?B(y.depthTexture,0):ue(y.depthTexture,0);const Oe=Te.__webglTexture,ye=Ce(y),Ae=Re?n.TEXTURE_CUBE_MAP_POSITIVE_X+ee:n.TEXTURE_2D,Ge=y.depthTexture.format===dr?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT;if(y.depthTexture.format===wr)Me(y)?o.framebufferTexture2DMultisampleEXT(n.FRAMEBUFFER,Ge,Ae,Oe,0,ye):n.framebufferTexture2D(n.FRAMEBUFFER,Ge,Ae,Oe,0);else if(y.depthTexture.format===dr)Me(y)?o.framebufferTexture2DMultisampleEXT(n.FRAMEBUFFER,Ge,Ae,Oe,0,ye):n.framebufferTexture2D(n.FRAMEBUFFER,Ge,Ae,Oe,0);else throw new Error("THREE.WebGLTextures: Unknown depthTexture format.")}function _e(P){const y=i.get(P),ee=P.isWebGLCubeRenderTarget===!0;if(y.__boundDepthTexture!==P.depthTexture){const Re=P.depthTexture;if(y.__depthDisposeCallback&&y.__depthDisposeCallback(),Re){const Te=()=>{delete y.__boundDepthTexture,delete y.__depthDisposeCallback,Re.removeEventListener("dispose",Te)};Re.addEventListener("dispose",Te),y.__depthDisposeCallback=Te}y.__boundDepthTexture=Re}if(P.depthTexture&&!y.__autoAllocateDepthBuffer)if(ee)for(let Re=0;Re<6;Re++)te(y.__webglFramebuffer[Re],P,Re);else P.texture.mipmaps.length>0?te(y.__webglFramebuffer[0],P,0):te(y.__webglFramebuffer,P,0);else if(ee){y.__webglDepthbuffer=[];for(let Re=0;Re<6;Re++)if(t.bindFramebuffer(n.FRAMEBUFFER,y.__webglFramebuffer[Re]),y.__webglDepthbuffer[Re]===void 0)y.__webglDepthbuffer[Re]=n.createRenderbuffer(),ge(y.__webglDepthbuffer[Re],P,!1);else{const Te=P.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT,ze=y.__webglDepthbuffer[Re];n.bindRenderbuffer(n.RENDERBUFFER,ze),n.framebufferRenderbuffer(n.FRAMEBUFFER,Te,n.RENDERBUFFER,ze)}}else if(P.texture.mipmaps.length>0?t.bindFramebuffer(n.FRAMEBUFFER,y.__webglFramebuffer[0]):t.bindFramebuffer(n.FRAMEBUFFER,y.__webglFramebuffer),y.__webglDepthbuffer===void 0)y.__webglDepthbuffer=n.createRenderbuffer(),ge(y.__webglDepthbuffer,P,!1);else{const Te=P.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT,ze=y.__webglDepthbuffer;n.bindRenderbuffer(n.RENDERBUFFER,ze),n.framebufferRenderbuffer(n.FRAMEBUFFER,Te,n.RENDERBUFFER,ze)}t.bindFramebuffer(n.FRAMEBUFFER,null)}function le(P,y,ee){const Re=i.get(P);y!==void 0&&Z(Re.__webglFramebuffer,P,P.texture,n.COLOR_ATTACHMENT0,n.TEXTURE_2D,0),ee!==void 0&&_e(P)}function se(P){const y=P.texture,ee=i.get(P),Re=i.get(y);P.addEventListener("dispose",U),F(P);const Te=P.textures,ze=P.isWebGLCubeRenderTarget===!0,Oe=Te.length>1;if(Oe||(Re.__webglTexture===void 0&&(Re.__webglTexture=n.createTexture()),Re.__version=y.version,a.memory.textures++),ze){ee.__webglFramebuffer=[];for(let ye=0;ye<6;ye++)if(y.mipmaps.length>0){ee.__webglFramebuffer[ye]=[];for(let Ae=0;Ae<y.mipmaps.length;Ae++)ee.__webglFramebuffer[ye][Ae]=n.createFramebuffer()}else ee.__webglFramebuffer[ye]=n.createFramebuffer()}else{if(y.mipmaps.length>0){ee.__webglFramebuffer=[];for(let ye=0;ye<y.mipmaps.length;ye++)ee.__webglFramebuffer[ye]=n.createFramebuffer()}else ee.__webglFramebuffer=n.createFramebuffer();if(Oe)for(let ye=0,Ae=Te.length;ye<Ae;ye++){const Ge=i.get(Te[ye]);Ge.__webglTexture===void 0&&(Ge.__webglTexture=n.createTexture(),a.memory.textures++)}if(P.samples>0&&Me(P)===!1){ee.__webglMultisampledFramebuffer=n.createFramebuffer(),ee.__webglColorRenderbuffer=[],t.bindFramebuffer(n.FRAMEBUFFER,ee.__webglMultisampledFramebuffer);for(let ye=0;ye<Te.length;ye++){const Ae=Te[ye];ee.__webglColorRenderbuffer[ye]=n.createRenderbuffer(),n.bindRenderbuffer(n.RENDERBUFFER,ee.__webglColorRenderbuffer[ye]);const Ge=s.convert(Ae.format,Ae.colorSpace),Qe=s.convert(Ae.type),z=T(Ae.internalFormat,Ge,Qe,Ae.normalized,Ae.colorSpace,P.isXRRenderTarget===!0),be=Ce(P);n.renderbufferStorageMultisample(n.RENDERBUFFER,be,z,P.width,P.height),n.framebufferRenderbuffer(n.FRAMEBUFFER,n.COLOR_ATTACHMENT0+ye,n.RENDERBUFFER,ee.__webglColorRenderbuffer[ye])}n.bindRenderbuffer(n.RENDERBUFFER,null),P.depthBuffer&&(ee.__webglDepthRenderbuffer=n.createRenderbuffer(),ge(ee.__webglDepthRenderbuffer,P,!0)),t.bindFramebuffer(n.FRAMEBUFFER,null)}}if(ze){t.bindTexture(n.TEXTURE_CUBE_MAP,Re.__webglTexture),G(n.TEXTURE_CUBE_MAP,y);for(let ye=0;ye<6;ye++)if(y.mipmaps.length>0)for(let Ae=0;Ae<y.mipmaps.length;Ae++)Z(ee.__webglFramebuffer[ye][Ae],P,y,n.COLOR_ATTACHMENT0,n.TEXTURE_CUBE_MAP_POSITIVE_X+ye,Ae);else Z(ee.__webglFramebuffer[ye],P,y,n.COLOR_ATTACHMENT0,n.TEXTURE_CUBE_MAP_POSITIVE_X+ye,0);w(y)?S(n.TEXTURE_CUBE_MAP):y.mipmaps.length>0&&n.texParameteri(n.TEXTURE_CUBE_MAP,n.TEXTURE_MAX_LEVEL,y.mipmaps.length-1),t.unbindTexture()}else if(Oe){for(let ye=0,Ae=Te.length;ye<Ae;ye++){const Ge=Te[ye],Qe=i.get(Ge);let z=n.TEXTURE_2D;(P.isWebGL3DRenderTarget||P.isWebGLArrayRenderTarget)&&(z=P.isWebGL3DRenderTarget?n.TEXTURE_3D:n.TEXTURE_2D_ARRAY),t.bindTexture(z,Qe.__webglTexture),G(z,Ge),Z(ee.__webglFramebuffer,P,Ge,n.COLOR_ATTACHMENT0+ye,z,0),w(Ge)&&S(z)}t.unbindTexture()}else{let ye=n.TEXTURE_2D;if((P.isWebGL3DRenderTarget||P.isWebGLArrayRenderTarget)&&(ye=P.isWebGL3DRenderTarget?n.TEXTURE_3D:n.TEXTURE_2D_ARRAY),t.bindTexture(ye,Re.__webglTexture),G(ye,y),y.mipmaps.length>0)for(let Ae=0;Ae<y.mipmaps.length;Ae++)Z(ee.__webglFramebuffer[Ae],P,y,n.COLOR_ATTACHMENT0,ye,Ae);else Z(ee.__webglFramebuffer,P,y,n.COLOR_ATTACHMENT0,ye,0);w(y)?S(ye):y.mipmaps.length>0&&n.texParameteri(ye,n.TEXTURE_MAX_LEVEL,y.mipmaps.length-1),t.unbindTexture()}P.depthBuffer&&_e(P)}function L(P){const y=P.textures;for(let ee=0,Re=y.length;ee<Re;ee++){const Te=y[ee];if(w(Te)&&Te.mipmapsAutoUpdate===!0){const ze=R(P),Oe=i.get(Te).__webglTexture;t.bindTexture(ze,Oe),S(ze),t.unbindTexture()}}}const Fe=[];function Pe(P){if(P.samples>0){if(Me(P)===!1){const y=P.textures,ee=P.width,Re=P.height;let Te=n.COLOR_BUFFER_BIT;const ze=P.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT,Oe=i.get(P),ye=y.length>1;if(ye)for(let Ge=0;Ge<y.length;Ge++)t.bindFramebuffer(n.FRAMEBUFFER,Oe.__webglMultisampledFramebuffer),n.framebufferRenderbuffer(n.FRAMEBUFFER,n.COLOR_ATTACHMENT0+Ge,n.RENDERBUFFER,null),t.bindFramebuffer(n.FRAMEBUFFER,Oe.__webglFramebuffer),n.framebufferTexture2D(n.DRAW_FRAMEBUFFER,n.COLOR_ATTACHMENT0+Ge,n.TEXTURE_2D,null,0);t.bindFramebuffer(n.READ_FRAMEBUFFER,Oe.__webglMultisampledFramebuffer),P.texture.mipmaps.length>0?t.bindFramebuffer(n.DRAW_FRAMEBUFFER,Oe.__webglFramebuffer[0]):t.bindFramebuffer(n.DRAW_FRAMEBUFFER,Oe.__webglFramebuffer);for(let Ge=0;Ge<y.length;Ge++){if(P.resolveDepthBuffer&&(P.depthBuffer&&(Te|=n.DEPTH_BUFFER_BIT),P.stencilBuffer&&P.resolveStencilBuffer&&(Te|=n.STENCIL_BUFFER_BIT)),ye){n.framebufferRenderbuffer(n.READ_FRAMEBUFFER,n.COLOR_ATTACHMENT0,n.RENDERBUFFER,Oe.__webglColorRenderbuffer[Ge]);const Qe=i.get(y[Ge]).__webglTexture;n.framebufferTexture2D(n.DRAW_FRAMEBUFFER,n.COLOR_ATTACHMENT0,n.TEXTURE_2D,Qe,0)}n.blitFramebuffer(0,0,ee,Re,0,0,ee,Re,Te,n.NEAREST),l===!0&&(Fe.length=0,Fe.push(n.COLOR_ATTACHMENT0+Ge),P.depthBuffer&&P.storeMultisampledDepthBuffer===!1&&Fe.push(ze),n.invalidateFramebuffer(n.READ_FRAMEBUFFER,Fe))}if(t.bindFramebuffer(n.READ_FRAMEBUFFER,null),t.bindFramebuffer(n.DRAW_FRAMEBUFFER,null),ye)for(let Ge=0;Ge<y.length;Ge++){t.bindFramebuffer(n.FRAMEBUFFER,Oe.__webglMultisampledFramebuffer),n.framebufferRenderbuffer(n.FRAMEBUFFER,n.COLOR_ATTACHMENT0+Ge,n.RENDERBUFFER,Oe.__webglColorRenderbuffer[Ge]);const Qe=i.get(y[Ge]).__webglTexture;t.bindFramebuffer(n.FRAMEBUFFER,Oe.__webglFramebuffer),n.framebufferTexture2D(n.DRAW_FRAMEBUFFER,n.COLOR_ATTACHMENT0+Ge,n.TEXTURE_2D,Qe,0)}t.bindFramebuffer(n.DRAW_FRAMEBUFFER,Oe.__webglMultisampledFramebuffer)}else if(P.depthBuffer&&P.storeMultisampledDepthBuffer===!1&&l){const y=P.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT;n.invalidateFramebuffer(n.DRAW_FRAMEBUFFER,[y])}}}function Ce(P){return Math.min(r.maxSamples,P.samples)}function Me(P){const y=i.get(P);return P.samples>0&&e.has("WEBGL_multisampled_render_to_texture")===!0&&y.__useRenderToTexture!==!1}function We(P){const y=a.render.frame;u.get(P)!==y&&(u.set(P,y),P.update())}function Le(P,y){const ee=P.colorSpace,Re=P.format,Te=P.type;return P.isCompressedTexture===!0||P.isVideoTexture===!0||ee!==Gl&&ee!==Or&&(Tt.getTransfer(ee)===Ot?(Re!==Xi||Te!==ni)&&pt("WebGLTextures: sRGB encoded textures have to use RGBAFormat and UnsignedByteType."):Ct("WebGLTextures: Unsupported texture color space:",ee)),y}function Xe(P){return typeof HTMLImageElement<"u"&&P instanceof HTMLImageElement?(c.width=P.naturalWidth||P.width,c.height=P.naturalHeight||P.height):typeof VideoFrame<"u"&&P instanceof VideoFrame?(c.width=P.displayWidth,c.height=P.displayHeight):(c.width=P.width,c.height=P.height),c}this.allocateTextureUnit=ve,this.resetTextureUnits=ae,this.getTextureUnits=we,this.setTextureUnits=ce,this.setTexture2D=ue,this.setTexture2DArray=de,this.setTexture3D=Se,this.setTextureCube=B,this.rebindTextures=le,this.setupRenderTarget=se,this.updateRenderTargetMipmap=L,this.updateMultisampleRenderTarget=Pe,this.setupDepthRenderbuffer=_e,this.setupFrameBufferTexture=Z,this.useMultisampledRTT=Me,this.dispose=k}function TE(n,e){function t(i,r=Or){let s;const a=Tt.getTransfer(r);if(i===ni)return n.UNSIGNED_BYTE;if(i===kf)return n.UNSIGNED_SHORT_4_4_4_4;if(i===Gf)return n.UNSIGNED_SHORT_5_5_5_1;if(i===Mm)return n.UNSIGNED_INT_5_9_9_9_REV;if(i===Sm)return n.UNSIGNED_INT_10F_11F_11F_REV;if(i===_m)return n.BYTE;if(i===xm)return n.SHORT;if(i===mo)return n.UNSIGNED_SHORT;if(i===Bf)return n.INT;if(i===er)return n.UNSIGNED_INT;if(i===gi)return n.FLOAT;if(i===tr)return n.HALF_FLOAT;if(i===ym)return n.ALPHA;if(i===bm)return n.RGB;if(i===Xi)return n.RGBA;if(i===wr)return n.DEPTH_COMPONENT;if(i===dr)return n.DEPTH_STENCIL;if(i===Hf)return n.RED;if(i===Vf)return n.RED_INTEGER;if(i===ws)return n.RG;if(i===Wf)return n.RG_INTEGER;if(i===Xf)return n.RGBA_INTEGER;if(i===yl||i===bl||i===wl||i===El)if(a===Ot)if(s=e.get("WEBGL_compressed_texture_s3tc_srgb"),s!==null){if(i===yl)return s.COMPRESSED_SRGB_S3TC_DXT1_EXT;if(i===bl)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT1_EXT;if(i===wl)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT3_EXT;if(i===El)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT5_EXT}else return null;else if(s=e.get("WEBGL_compressed_texture_s3tc"),s!==null){if(i===yl)return s.COMPRESSED_RGB_S3TC_DXT1_EXT;if(i===bl)return s.COMPRESSED_RGBA_S3TC_DXT1_EXT;if(i===wl)return s.COMPRESSED_RGBA_S3TC_DXT3_EXT;if(i===El)return s.COMPRESSED_RGBA_S3TC_DXT5_EXT}else return null;if(i===Tu||i===Au||i===Ru||i===Cu)if(s=e.get("WEBGL_compressed_texture_pvrtc"),s!==null){if(i===Tu)return s.COMPRESSED_RGB_PVRTC_4BPPV1_IMG;if(i===Au)return s.COMPRESSED_RGB_PVRTC_2BPPV1_IMG;if(i===Ru)return s.COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;if(i===Cu)return s.COMPRESSED_RGBA_PVRTC_2BPPV1_IMG}else return null;if(i===Pu||i===Lu||i===Iu||i===Nu||i===Du||i===zl||i===Uu)if(s=e.get("WEBGL_compressed_texture_etc"),s!==null){if(i===Pu||i===Lu)return a===Ot?s.COMPRESSED_SRGB8_ETC2:s.COMPRESSED_RGB8_ETC2;if(i===Iu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ETC2_EAC:s.COMPRESSED_RGBA8_ETC2_EAC;if(i===Nu)return s.COMPRESSED_R11_EAC;if(i===Du)return s.COMPRESSED_SIGNED_R11_EAC;if(i===zl)return s.COMPRESSED_RG11_EAC;if(i===Uu)return s.COMPRESSED_SIGNED_RG11_EAC}else return null;if(i===Fu||i===Ou||i===zu||i===Bu||i===ku||i===Gu||i===Hu||i===Vu||i===Wu||i===Xu||i===qu||i===Yu||i===Zu||i===Ju)if(s=e.get("WEBGL_compressed_texture_astc"),s!==null){if(i===Fu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_4x4_KHR:s.COMPRESSED_RGBA_ASTC_4x4_KHR;if(i===Ou)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_5x4_KHR:s.COMPRESSED_RGBA_ASTC_5x4_KHR;if(i===zu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_5x5_KHR:s.COMPRESSED_RGBA_ASTC_5x5_KHR;if(i===Bu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_6x5_KHR:s.COMPRESSED_RGBA_ASTC_6x5_KHR;if(i===ku)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_6x6_KHR:s.COMPRESSED_RGBA_ASTC_6x6_KHR;if(i===Gu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x5_KHR:s.COMPRESSED_RGBA_ASTC_8x5_KHR;if(i===Hu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x6_KHR:s.COMPRESSED_RGBA_ASTC_8x6_KHR;if(i===Vu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x8_KHR:s.COMPRESSED_RGBA_ASTC_8x8_KHR;if(i===Wu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x5_KHR:s.COMPRESSED_RGBA_ASTC_10x5_KHR;if(i===Xu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x6_KHR:s.COMPRESSED_RGBA_ASTC_10x6_KHR;if(i===qu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x8_KHR:s.COMPRESSED_RGBA_ASTC_10x8_KHR;if(i===Yu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x10_KHR:s.COMPRESSED_RGBA_ASTC_10x10_KHR;if(i===Zu)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_12x10_KHR:s.COMPRESSED_RGBA_ASTC_12x10_KHR;if(i===Ju)return a===Ot?s.COMPRESSED_SRGB8_ALPHA8_ASTC_12x12_KHR:s.COMPRESSED_RGBA_ASTC_12x12_KHR}else return null;if(i===Ku||i===$u||i===Qu)if(s=e.get("EXT_texture_compression_bptc"),s!==null){if(i===Ku)return a===Ot?s.COMPRESSED_SRGB_ALPHA_BPTC_UNORM_EXT:s.COMPRESSED_RGBA_BPTC_UNORM_EXT;if(i===$u)return s.COMPRESSED_RGB_BPTC_SIGNED_FLOAT_EXT;if(i===Qu)return s.COMPRESSED_RGB_BPTC_UNSIGNED_FLOAT_EXT}else return null;if(i===ju||i===ef||i===Bl||i===tf)if(s=e.get("EXT_texture_compression_rgtc"),s!==null){if(i===ju)return s.COMPRESSED_RED_RGTC1_EXT;if(i===ef)return s.COMPRESSED_SIGNED_RED_RGTC1_EXT;if(i===Bl)return s.COMPRESSED_RED_GREEN_RGTC2_EXT;if(i===tf)return s.COMPRESSED_SIGNED_RED_GREEN_RGTC2_EXT}else return null;return i===fa?n.UNSIGNED_INT_24_8:n[i]!==void 0?n[i]:null}return{convert:t}}const AE=`
void main() {

	gl_Position = vec4( position, 1.0 );

}`,RE=`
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

}`;class CE{constructor(){this.texture=null,this.mesh=null,this.depthNear=0,this.depthFar=0}init(e,t){if(this.texture===null){const i=new Xm(e.texture);(e.depthNear!==t.depthNear||e.depthFar!==t.depthFar)&&(this.depthNear=e.depthNear,this.depthFar=e.depthFar),this.texture=i}}getMesh(e){if(this.texture!==null&&this.mesh===null){const t=e.cameras[0].viewport,i=new Fi({vertexShader:AE,fragmentShader:RE,uniforms:{depthColor:{value:this.texture},depthWidth:{value:t.z},depthHeight:{value:t.w}}});this.mesh=new xn(new gs(20,20),i)}return this.mesh}reset(){this.texture=null,this.mesh=null}getDepthTexture(){return this.texture}}class PE extends As{constructor(e,t){super();const i=this;let r=null,s=1,a=null,o="local-floor",l=1,c=null,u=null,f=null,h=null,d=null,g=null;const x=typeof XRWebGLBinding<"u",m=new CE,v={},M=t.getContextAttributes();let w=null,S=null;const R=[],T=[],_=new ke;let b=null,F=null;const C=new ei;C.viewport=new Zt;const I=new ei;I.viewport=new Zt;const U=[C,I],D=new z1;let O=null,k=null;this.cameraAutoUpdate=!0,this.enabled=!1,this.isPresenting=!1,this.getController=function(q){let ue=R[q];return ue===void 0&&(ue=new Rc,R[q]=ue),ue.getTargetRaySpace()},this.getControllerGrip=function(q){let ue=R[q];return ue===void 0&&(ue=new Rc,R[q]=ue),ue.getGripSpace()},this.getHand=function(q){let ue=R[q];return ue===void 0&&(ue=new Rc,R[q]=ue),ue.getHandSpace()};function ne(q){const ue=T.indexOf(q.inputSource);if(ue===-1)return;const de=R[ue];de!==void 0&&(de.update(q.inputSource,q.frame,c||a),de.dispatchEvent({type:q.type,data:q.inputSource}))}function H(){r.removeEventListener("select",ne),r.removeEventListener("selectstart",ne),r.removeEventListener("selectend",ne),r.removeEventListener("squeeze",ne),r.removeEventListener("squeezestart",ne),r.removeEventListener("squeezeend",ne),r.removeEventListener("end",H),r.removeEventListener("inputsourceschange",fe);for(let q=0;q<R.length;q++){const ue=T[q];ue!==null&&(T[q]=null,R[q].disconnect(ue))}O=null,k=null,m.reset();for(const q in v)delete v[q];if(e.setRenderTarget(w),d=null,h=null,f=null,r=null,S=null,ve.stop(),i.isPresenting=!1,e.setPixelRatio(b),e.setSize(_.width,_.height,!1),F!==null){const q=F.camera;q.fov=F.fov,q.zoom=F.zoom,q.updateProjectionMatrix(),F=null}i.dispatchEvent({type:"sessionend"})}this.setFramebufferScaleFactor=function(q){s=q,i.isPresenting===!0&&pt("WebXRManager: Cannot change framebuffer scale while presenting.")},this.setReferenceSpaceType=function(q){o=q,i.isPresenting===!0&&pt("WebXRManager: Cannot change reference space type while presenting.")},this.getReferenceSpace=function(){return c||a},this.setReferenceSpace=function(q){c=q},this.getBaseLayer=function(){return h!==null?h:d},this.getBinding=function(){return f===null&&x&&(f=new XRWebGLBinding(r,t)),f},this.getFrame=function(){return g},this.getSession=function(){return r},this.setSession=async function(q){if(r=q,r!==null){if(w=e.getRenderTarget(),r.addEventListener("select",ne),r.addEventListener("selectstart",ne),r.addEventListener("selectend",ne),r.addEventListener("squeeze",ne),r.addEventListener("squeezestart",ne),r.addEventListener("squeezeend",ne),r.addEventListener("end",H),r.addEventListener("inputsourceschange",fe),M.xrCompatible!==!0&&await t.makeXRCompatible(),b=e.getPixelRatio(),e.getSize(_),x&&"createProjectionLayer"in XRWebGLBinding.prototype){let de=null,Se=null,B=null;M.depth&&(B=M.stencil?t.DEPTH24_STENCIL8:t.DEPTH_COMPONENT24,de=M.stencil?dr:wr,Se=M.stencil?fa:er);const j={colorFormat:t.RGBA8,depthFormat:B,scaleFactor:s};f=this.getBinding(),h=f.createProjectionLayer(j),r.updateRenderState({layers:[h]}),e.setPixelRatio(1),e.setSize(h.textureWidth,h.textureHeight,!1),S=new Zi(h.textureWidth,h.textureHeight,{format:Xi,type:ni,depthTexture:new ha(h.textureWidth,h.textureHeight,Se,void 0,void 0,void 0,void 0,void 0,void 0,de),stencilBuffer:M.stencil,colorSpace:e.outputColorSpace,samples:M.antialias?4:0,resolveDepthBuffer:h.ignoreDepthValues===!1,resolveStencilBuffer:h.ignoreDepthValues===!1,storeMultisampledDepthBuffer:h.ignoreDepthValues===!1,storeMultisampledStencilBuffer:h.ignoreDepthValues===!1})}else{const de={antialias:M.antialias,alpha:!0,depth:M.depth,stencil:M.stencil,framebufferScaleFactor:s};d=new XRWebGLLayer(r,t,de),r.updateRenderState({baseLayer:d}),e.setPixelRatio(1),e.setSize(d.framebufferWidth,d.framebufferHeight,!1),S=new Zi(d.framebufferWidth,d.framebufferHeight,{format:Xi,type:ni,colorSpace:e.outputColorSpace,stencilBuffer:M.stencil,resolveDepthBuffer:d.ignoreDepthValues===!1,resolveStencilBuffer:d.ignoreDepthValues===!1,storeMultisampledDepthBuffer:d.ignoreDepthValues===!1,storeMultisampledStencilBuffer:d.ignoreDepthValues===!1})}S.isXRRenderTarget=!0,this.setFoveation(l),c=null,a=await r.requestReferenceSpace(o),ve.setContext(r),ve.start(),i.isPresenting=!0,i.dispatchEvent({type:"sessionstart"})}},this.getEnvironmentBlendMode=function(){if(r!==null)return r.environmentBlendMode},this.getDepthTexture=function(){return m.getDepthTexture()};function fe(q){for(let ue=0;ue<q.removed.length;ue++){const de=q.removed[ue],Se=T.indexOf(de);Se>=0&&(T[Se]=null,R[Se].disconnect(de))}for(let ue=0;ue<q.added.length;ue++){const de=q.added[ue];let Se=T.indexOf(de);if(Se===-1){for(let j=0;j<R.length;j++)if(j>=T.length){T.push(de),Se=j;break}else if(T[j]===null){T[j]=de,Se=j;break}if(Se===-1)break}const B=R[Se];B&&B.connect(de)}}function $(q,ue){ue===null?q.matrixWorld.copy(q.matrix):q.matrixWorld.multiplyMatrices(ue.matrixWorld,q.matrix),q.matrixWorldInverse.copy(q.matrixWorld).invert()}this.updateCamera=function(q){if(r===null)return;let ue=q.near,de=q.far;m.texture!==null&&(m.depthNear>0&&(ue=m.depthNear),m.depthFar>0&&(de=m.depthFar)),D.near=I.near=C.near=ue,D.far=I.far=C.far=de,(O!==D.near||k!==D.far)&&(r.updateRenderState({depthNear:D.near,depthFar:D.far}),O=D.near,k=D.far),D.layers.mask=q.layers.mask|6,C.layers.mask=D.layers.mask&-5,I.layers.mask=D.layers.mask&-3;const Se=q.parent,B=D.cameras;$(D,Se);for(let j=0;j<B.length;j++)$(B[j],Se);D.projectionMatrix.copy(C.projectionMatrix),D.projectionMatrixInverse.copy(C.projectionMatrixInverse),F===null&&q.isPerspectiveCamera&&(F={camera:q,fov:q.fov,zoom:q.zoom}),ae(q,D,Se)};function ae(q,ue,de){de===null?q.matrix.copy(ue.matrixWorld):(q.matrix.copy(de.matrixWorld),q.matrix.invert(),q.matrix.multiply(ue.matrixWorld)),q.matrix.decompose(q.position,q.quaternion,q.scale),q.updateMatrixWorld(!0),q.projectionMatrix.copy(ue.projectionMatrix),q.projectionMatrixInverse.copy(ue.projectionMatrixInverse),q.isPerspectiveCamera&&(q.fov=Xl*2*Math.atan(1/q.projectionMatrix.elements[5]),q.zoom=1)}this.getCamera=function(){return D},this.getFoveation=function(){if(!(h===null&&d===null))return l},this.setFoveation=function(q){l=q,h!==null&&(h.fixedFoveation=q),d!==null&&d.fixedFoveation!==void 0&&(d.fixedFoveation=q)},this.hasDepthSensing=function(){return m.texture!==null},this.getDepthSensingMesh=function(){return m.getMesh(D)},this.getCameraTexture=function(q){return v[q]};let we=null;function ce(q,ue){if(u=ue.getViewerPose(c||a),g=ue,u!==null){const de=u.views;d!==null&&(e.setRenderTargetFramebuffer(S,d.framebuffer),e.setRenderTarget(S));let Se=!1;de.length!==D.cameras.length&&(D.cameras.length=0,Se=!0);for(let Q=0;Q<de.length;Q++){const G=de[Q];let J=null;if(d!==null)J=d.getViewport(G);else{const N=f.getViewSubImage(h,G);J=N.viewport,Q===0&&(e.setRenderTargetTextures(S,N.colorTexture,N.depthStencilTexture),e.setRenderTarget(S))}let E=U[Q];E===void 0&&(E=new ei,E.layers.enable(Q),E.viewport=new Zt,U[Q]=E),E.matrix.fromArray(G.transform.matrix),E.matrix.decompose(E.position,E.quaternion,E.scale),E.projectionMatrix.fromArray(G.projectionMatrix),E.projectionMatrixInverse.copy(E.projectionMatrix).invert(),E.viewport.set(J.x,J.y,J.width,J.height),Q===0&&(D.matrix.copy(E.matrix),D.matrix.decompose(D.position,D.quaternion,D.scale)),Se===!0&&D.cameras.push(E)}const B=r.enabledFeatures;if(B&&B.includes("depth-sensing")&&r.depthUsage=="gpu-optimized"&&x){f=i.getBinding();const Q=f.getDepthInformation(de[0]);Q&&Q.isValid&&Q.texture&&m.init(Q,r.renderState)}if(B&&B.includes("camera-access")&&x){e.state.unbindTexture(),f=i.getBinding();for(let Q=0;Q<de.length;Q++){const G=de[Q].camera;if(G){let J=v[G];J||(J=new Xm,v[G]=J);const E=f.getCameraImage(G);J.sourceTexture=E}}}}for(let de=0;de<R.length;de++){const Se=T[de],B=R[de];Se!==null&&B!==void 0&&B.update(Se,ue,c||a)}we&&we(q,ue),ue.detectedPlanes&&i.dispatchEvent({type:"planesdetected",data:ue}),g=null}const ve=new rv;ve.setAnimationLoop(ce),this.setAnimationLoop=function(q){we=q},this.dispose=function(){}}}const LE=new Ft,mv=new vt;mv.set(-1,0,0,0,1,0,0,0,1);function IE(n,e){function t(m,v){m.matrixAutoUpdate===!0&&m.updateMatrix(),v.value.copy(m.matrix)}function i(m,v){v.color.getRGB(m.fogColor.value,ev(n)),v.isFog?(m.fogNear.value=v.near,m.fogFar.value=v.far):v.isFogExp2&&(m.fogDensity.value=v.density)}function r(m,v,M,w,S){v.isNodeMaterial?v.uniformsNeedUpdate=!1:v.isMeshBasicMaterial?s(m,v):v.isMeshLambertMaterial?(s(m,v),v.envMap&&(m.envMapIntensity.value=v.envMapIntensity)):v.isMeshToonMaterial?(s(m,v),f(m,v)):v.isMeshPhongMaterial?(s(m,v),u(m,v),v.envMap&&(m.envMapIntensity.value=v.envMapIntensity)):v.isMeshStandardMaterial?(s(m,v),h(m,v),v.isMeshPhysicalMaterial&&d(m,v,S)):v.isMeshMatcapMaterial?(s(m,v),g(m,v)):v.isMeshDepthMaterial?s(m,v):v.isMeshDistanceMaterial?(s(m,v),x(m,v)):v.isMeshNormalMaterial?s(m,v):v.isLineBasicMaterial?(a(m,v),v.isLineDashedMaterial&&o(m,v)):v.isPointsMaterial?l(m,v,M,w):v.isSpriteMaterial?c(m,v):v.isShadowMaterial?(m.color.value.copy(v.color),m.opacity.value=v.opacity):v.isShaderMaterial&&(v.uniformsNeedUpdate=!1)}function s(m,v){m.opacity.value=v.opacity,v.color&&m.diffuse.value.copy(v.color),v.emissive&&m.emissive.value.copy(v.emissive).multiplyScalar(v.emissiveIntensity),v.map&&(m.map.value=v.map,t(v.map,m.mapTransform)),v.alphaMap&&(m.alphaMap.value=v.alphaMap,t(v.alphaMap,m.alphaMapTransform)),v.bumpMap&&(m.bumpMap.value=v.bumpMap,t(v.bumpMap,m.bumpMapTransform),m.bumpScale.value=v.bumpScale,v.side===kn&&(m.bumpScale.value*=-1)),v.normalMap&&(m.normalMap.value=v.normalMap,t(v.normalMap,m.normalMapTransform),m.normalScale.value.copy(v.normalScale),v.side===kn&&m.normalScale.value.negate()),v.displacementMap&&(m.displacementMap.value=v.displacementMap,t(v.displacementMap,m.displacementMapTransform),m.displacementScale.value=v.displacementScale,m.displacementBias.value=v.displacementBias),v.emissiveMap&&(m.emissiveMap.value=v.emissiveMap,t(v.emissiveMap,m.emissiveMapTransform)),v.specularMap&&(m.specularMap.value=v.specularMap,t(v.specularMap,m.specularMapTransform)),v.alphaTest>0&&(m.alphaTest.value=v.alphaTest);const M=e.get(v),w=M.envMap,S=M.envMapRotation;w&&(m.envMap.value=w,m.envMapRotation.value.setFromMatrix4(LE.makeRotationFromEuler(S)).transpose(),w.isCubeTexture&&w.isRenderTargetTexture===!1&&m.envMapRotation.value.premultiply(mv),m.reflectivity.value=v.reflectivity,m.ior.value=v.ior,m.refractionRatio.value=v.refractionRatio),v.lightMap&&(m.lightMap.value=v.lightMap,m.lightMapIntensity.value=v.lightMapIntensity,t(v.lightMap,m.lightMapTransform)),v.aoMap&&(m.aoMap.value=v.aoMap,m.aoMapIntensity.value=v.aoMapIntensity,t(v.aoMap,m.aoMapTransform))}function a(m,v){m.diffuse.value.copy(v.color),m.opacity.value=v.opacity,v.map&&(m.map.value=v.map,t(v.map,m.mapTransform))}function o(m,v){m.dashSize.value=v.dashSize,m.totalSize.value=v.dashSize+v.gapSize,m.scale.value=v.scale}function l(m,v,M,w){m.diffuse.value.copy(v.color),m.opacity.value=v.opacity,m.size.value=v.size*M,m.scale.value=w*.5,v.map&&(m.map.value=v.map,t(v.map,m.uvTransform)),v.alphaMap&&(m.alphaMap.value=v.alphaMap,t(v.alphaMap,m.alphaMapTransform)),v.alphaTest>0&&(m.alphaTest.value=v.alphaTest)}function c(m,v){m.diffuse.value.copy(v.color),m.opacity.value=v.opacity,m.rotation.value=v.rotation,v.map&&(m.map.value=v.map,t(v.map,m.mapTransform)),v.alphaMap&&(m.alphaMap.value=v.alphaMap,t(v.alphaMap,m.alphaMapTransform)),v.alphaTest>0&&(m.alphaTest.value=v.alphaTest)}function u(m,v){m.specular.value.copy(v.specular),m.shininess.value=Math.max(v.shininess,1e-4)}function f(m,v){v.gradientMap&&(m.gradientMap.value=v.gradientMap)}function h(m,v){m.metalness.value=v.metalness,v.metalnessMap&&(m.metalnessMap.value=v.metalnessMap,t(v.metalnessMap,m.metalnessMapTransform)),m.roughness.value=v.roughness,v.roughnessMap&&(m.roughnessMap.value=v.roughnessMap,t(v.roughnessMap,m.roughnessMapTransform)),v.envMap&&(m.envMapIntensity.value=v.envMapIntensity)}function d(m,v,M){m.ior.value=v.ior,v.diffuseRoughness>0&&(m.diffuseRoughness.value=v.diffuseRoughness,v.diffuseRoughnessMap&&(m.diffuseRoughnessMap.value=v.diffuseRoughnessMap,t(v.diffuseRoughnessMap,m.diffuseRoughnessMapTransform))),v.sheen>0&&(m.sheenColor.value.copy(v.sheenColor).multiplyScalar(v.sheen),m.sheenRoughness.value=v.sheenRoughness,v.sheenColorMap&&(m.sheenColorMap.value=v.sheenColorMap,t(v.sheenColorMap,m.sheenColorMapTransform)),v.sheenRoughnessMap&&(m.sheenRoughnessMap.value=v.sheenRoughnessMap,t(v.sheenRoughnessMap,m.sheenRoughnessMapTransform))),v.clearcoat>0&&(m.clearcoat.value=v.clearcoat,m.clearcoatRoughness.value=v.clearcoatRoughness,v.clearcoatMap&&(m.clearcoatMap.value=v.clearcoatMap,t(v.clearcoatMap,m.clearcoatMapTransform)),v.clearcoatRoughnessMap&&(m.clearcoatRoughnessMap.value=v.clearcoatRoughnessMap,t(v.clearcoatRoughnessMap,m.clearcoatRoughnessMapTransform)),v.clearcoatNormalMap&&(m.clearcoatNormalMap.value=v.clearcoatNormalMap,t(v.clearcoatNormalMap,m.clearcoatNormalMapTransform),m.clearcoatNormalScale.value.copy(v.clearcoatNormalScale),v.side===kn&&m.clearcoatNormalScale.value.negate())),v.dispersion>0&&(m.dispersion.value=v.dispersion),v.retroreflectivity>0&&(m.retroreflectivity.value=v.retroreflectivity),v.iridescence>0&&(m.iridescence.value=v.iridescence,m.iridescenceIOR.value=v.iridescenceIOR,m.iridescenceThicknessMinimum.value=v.iridescenceThicknessMinimum,m.iridescenceThicknessMaximum.value=v.iridescenceThicknessMaximum,v.iridescenceMap&&(m.iridescenceMap.value=v.iridescenceMap,t(v.iridescenceMap,m.iridescenceMapTransform)),v.iridescenceThicknessMap&&(m.iridescenceThicknessMap.value=v.iridescenceThicknessMap,t(v.iridescenceThicknessMap,m.iridescenceThicknessMapTransform))),v.transmission>0&&(m.transmission.value=v.transmission,m.transmissionSamplerMap.value=M.texture,m.transmissionSamplerSize.value.set(M.width,M.height),v.transmissionMap&&(m.transmissionMap.value=v.transmissionMap,t(v.transmissionMap,m.transmissionMapTransform)),m.thickness.value=v.thickness,v.thicknessMap&&(m.thicknessMap.value=v.thicknessMap,t(v.thicknessMap,m.thicknessMapTransform)),m.attenuationDistance.value=v.attenuationDistance,m.attenuationColor.value.copy(v.attenuationColor)),v.anisotropy>0&&(m.anisotropyVector.value.set(v.anisotropy*Math.cos(v.anisotropyRotation),v.anisotropy*Math.sin(v.anisotropyRotation)),v.anisotropyMap&&(m.anisotropyMap.value=v.anisotropyMap,t(v.anisotropyMap,m.anisotropyMapTransform))),m.specularIntensity.value=v.specularIntensity,m.specularColor.value.copy(v.specularColor),v.specularColorMap&&(m.specularColorMap.value=v.specularColorMap,t(v.specularColorMap,m.specularColorMapTransform)),v.specularIntensityMap&&(m.specularIntensityMap.value=v.specularIntensityMap,t(v.specularIntensityMap,m.specularIntensityMapTransform))}function g(m,v){v.matcap&&(m.matcap.value=v.matcap)}function x(m,v){const M=e.get(v).light;m.referencePosition.value.setFromMatrixPosition(M.matrixWorld),m.nearDistance.value=M.shadow.camera.near,m.farDistance.value=M.shadow.camera.far}return{refreshFogUniforms:i,refreshMaterialUniforms:r}}function NE(n,e,t,i){let r={},s={};function a(M,w){const S=w.program;i.uniformBlockBinding(M,S,r[M.id])}function o(M,w){let S=r[M.id];S===void 0&&(g(M),S=l(M),r[M.id]=S,M.addEventListener("dispose",m));const R=w.program;i.updateUBOMapping(M,R);const T=e.render.frame;s[M.id]!==T&&(c(M),s[M.id]=T)}function l(M){const w=n.createBuffer(),S=M.__size,R=M.usage;return n.bindBuffer(n.UNIFORM_BUFFER,w),n.bufferData(n.UNIFORM_BUFFER,S,R),n.bindBuffer(n.UNIFORM_BUFFER,null),w}function c(M){const w=r[M.id],S=M.uniforms,R=M.__cache;n.bindBuffer(n.UNIFORM_BUFFER,w);for(let T=0,_=S.length;T<_;T++){const b=S[T];if(Array.isArray(b))for(let F=0,C=b.length;F<C;F++)u(b[F],T,F,R);else u(b,T,0,R)}n.bindBuffer(n.UNIFORM_BUFFER,null)}function u(M,w,S,R){if(h(M,w,S,R)===!0){const T=M.__offset,_=M.value;if(Array.isArray(_)){let b=0;for(let F=0;F<_.length;F++){const C=_[F],I=x(C,!0);f(C,M.__data,b),b+=I.storage/Float32Array.BYTES_PER_ELEMENT}}else f(_,M.__data,0);n.bufferSubData(n.UNIFORM_BUFFER,T,M.__data)}}function f(M,w,S){typeof M=="number"||typeof M=="boolean"?w[S]=M:M.isMatrix3?(w[S]=M.elements[0],w[S+1]=M.elements[1],w[S+2]=M.elements[2],w[S+3]=0,w[S+4]=M.elements[3],w[S+5]=M.elements[4],w[S+6]=M.elements[5],w[S+7]=0,w[S+8]=M.elements[6],w[S+9]=M.elements[7],w[S+10]=M.elements[8],w[S+11]=0):ArrayBuffer.isView(M)?w.set(M.subarray(0,w.length-S),S):M.toArray(w,S)}function h(M,w,S,R){const T=M.value,_=w+"_"+S;if(Array.isArray(T)){R[_]===void 0&&(R[_]=[]);const b=R[_];let F=!1;for(let C=0;C<T.length;C++)d(T[C],b,C)===!0&&(F=!0);return F}return d(T,R,_)}function d(M,w,S){if(w[S]===void 0)return typeof M=="number"||typeof M=="boolean"?w[S]=M:ArrayBuffer.isView(M)?w[S]=M.slice():w[S]=M.clone(),!0;{const R=w[S];if(typeof M=="number"||typeof M=="boolean"){if(R!==M)return w[S]=M,!0}else{if(ArrayBuffer.isView(M))return!0;if(R.equals(M)===!1)return R.copy(M),!0}}return!1}function g(M){const w=M.uniforms;let S=0;const R=16;for(let _=0,b=w.length;_<b;_++){const F=Array.isArray(w[_])?w[_]:[w[_]];for(let C=0,I=F.length;C<I;C++){const U=F[C],D=Array.isArray(U.value)?U.value:[U.value],O=Array.isArray(w[_])||Array.isArray(U.value);let k=S;for(let H=0,fe=D.length;H<fe;H++){const $=D[H],ae=x($,O),we=S%R,ce=we%ae.boundary,ve=we+ce;S+=ce,ve!==0&&R-ve<ae.storage&&(S+=R-ve),H===0&&(k=S),S+=ae.storage}const ne=U.type==="int"?Int32Array:U.type==="uint"?Uint32Array:Float32Array;U.__data=new ne((S-k)/Float32Array.BYTES_PER_ELEMENT),U.__offset=k}}const T=S%R;return T>0&&(S+=R-T),M.__size=S,M.__cache={},this}function x(M,w){const S={boundary:0,storage:0};return typeof M=="number"||typeof M=="boolean"?(S.boundary=4,S.storage=4):M.isVector2?(S.boundary=8,S.storage=8):M.isVector3||M.isColor?(S.boundary=16,S.storage=12):M.isVector4?(S.boundary=16,S.storage=16):M.isMatrix3?(S.boundary=16,S.storage=48):M.isMatrix4?(S.boundary=16,S.storage=64):M.isTexture?pt("WebGLRenderer: Texture samplers can not be part of an uniforms group."):ArrayBuffer.isView(M)?(S.boundary=16,S.storage=M.byteLength):pt("WebGLRenderer: Unsupported uniform value type.",M),w===!0&&(S.boundary=16,S.storage=Math.ceil(S.storage/16)*16),S}function m(M){const w=M.target;w.removeEventListener("dispose",m),n.deleteBuffer(r[w.id]),delete r[w.id],delete s[w.id]}function v(){for(const M in r)n.deleteBuffer(r[M]);r={},s={}}return{bind:a,update:o,dispose:v}}const DE=new Uint16Array([12469,15057,12620,14925,13266,14620,13807,14376,14323,13990,14545,13625,14713,13328,14840,12882,14931,12528,14996,12233,15039,11829,15066,11525,15080,11295,15085,10976,15082,10705,15073,10495,13880,14564,13898,14542,13977,14430,14158,14124,14393,13732,14556,13410,14702,12996,14814,12596,14891,12291,14937,11834,14957,11489,14958,11194,14943,10803,14921,10506,14893,10278,14858,9960,14484,14039,14487,14025,14499,13941,14524,13740,14574,13468,14654,13106,14743,12678,14818,12344,14867,11893,14889,11509,14893,11180,14881,10751,14852,10428,14812,10128,14765,9754,14712,9466,14764,13480,14764,13475,14766,13440,14766,13347,14769,13070,14786,12713,14816,12387,14844,11957,14860,11549,14868,11215,14855,10751,14825,10403,14782,10044,14729,9651,14666,9352,14599,9029,14967,12835,14966,12831,14963,12804,14954,12723,14936,12564,14917,12347,14900,11958,14886,11569,14878,11247,14859,10765,14828,10401,14784,10011,14727,9600,14660,9289,14586,8893,14508,8533,15111,12234,15110,12234,15104,12216,15092,12156,15067,12010,15028,11776,14981,11500,14942,11205,14902,10752,14861,10393,14812,9991,14752,9570,14682,9252,14603,8808,14519,8445,14431,8145,15209,11449,15208,11451,15202,11451,15190,11438,15163,11384,15117,11274,15055,10979,14994,10648,14932,10343,14871,9936,14803,9532,14729,9218,14645,8742,14556,8381,14461,8020,14365,7603,15273,10603,15272,10607,15267,10619,15256,10631,15231,10614,15182,10535,15118,10389,15042,10167,14963,9787,14883,9447,14800,9115,14710,8665,14615,8318,14514,7911,14411,7507,14279,7198,15314,9675,15313,9683,15309,9712,15298,9759,15277,9797,15229,9773,15166,9668,15084,9487,14995,9274,14898,8910,14800,8539,14697,8234,14590,7790,14479,7409,14367,7067,14178,6621,15337,8619,15337,8631,15333,8677,15325,8769,15305,8871,15264,8940,15202,8909,15119,8775,15022,8565,14916,8328,14804,8009,14688,7614,14569,7287,14448,6888,14321,6483,14088,6171,15350,7402,15350,7419,15347,7480,15340,7613,15322,7804,15287,7973,15229,8057,15148,8012,15046,7846,14933,7611,14810,7357,14682,7069,14552,6656,14421,6316,14251,5948,14007,5528,15356,5942,15356,5977,15353,6119,15348,6294,15332,6551,15302,6824,15249,7044,15171,7122,15070,7050,14949,6861,14818,6611,14679,6349,14538,6067,14398,5651,14189,5311,13935,4958,15359,4123,15359,4153,15356,4296,15353,4646,15338,5160,15311,5508,15263,5829,15188,6042,15088,6094,14966,6001,14826,5796,14678,5543,14527,5287,14377,4985,14133,4586,13869,4257,15360,1563,15360,1642,15358,2076,15354,2636,15341,3350,15317,4019,15273,4429,15203,4732,15105,4911,14981,4932,14836,4818,14679,4621,14517,4386,14359,4156,14083,3795,13808,3437,15360,122,15360,137,15358,285,15355,636,15344,1274,15322,2177,15281,2765,15215,3223,15120,3451,14995,3569,14846,3567,14681,3466,14511,3305,14344,3121,14037,2800,13753,2467,15360,0,15360,1,15359,21,15355,89,15346,253,15325,479,15287,796,15225,1148,15133,1492,15008,1749,14856,1882,14685,1886,14506,1783,14324,1608,13996,1398,13702,1183]);let Gi=null;function UE(){return Gi===null&&(Gi=new km(DE,16,16,ws,tr),Gi.name="DFG_LUT",Gi.minFilter=Xn,Gi.magFilter=Xn,Gi.wrapS=mr,Gi.wrapT=mr,Gi.generateMipmaps=!1,Gi.needsUpdate=!0),Gi}class FE{constructor(e={}){const{canvas:t=gM(),context:i=null,depth:r=!0,stencil:s=!1,alpha:a=!1,antialias:o=!1,premultipliedAlpha:l=!0,preserveDrawingBuffer:c=!1,powerPreference:u="default",failIfMajorPerformanceCaveat:f=!1,reversedDepthBuffer:h=!1,outputBufferType:d=ni}=e;this.isWebGLRenderer=!0;let g;if(i!==null){if(typeof WebGLRenderingContext<"u"&&i instanceof WebGLRenderingContext)throw new Error("THREE.WebGLRenderer: WebGL 1 is not supported since r163.");g=i.getContextAttributes().alpha}else g=a;const x=d,m=new Set([Xf,Wf,Vf]),v=new Set([ni,er,mo,fa,kf,Gf]),M=new Uint32Array(4),w=new Int32Array(4),S={textures:[],min:[],max:[],resolution:[],intensity:[]};let R=null,T=null;const _=[],b=[];let F=null;this.domElement=t,this.debug={checkShaderErrors:!0,diagnostics:{keywords:!1},onShaderError:null},this.autoClear=!0,this.autoClearColor=!0,this.autoClearDepth=!0,this.autoClearStencil=!0,this.sortObjects=!0,this.clippingPlanes=[],this.localClippingEnabled=!1,this.toneMapping=gr,this.toneMappingExposure=1,this.transmissionResolutionScale=1;const C=this;let I=!1,U=null,D=null,O=null,k=null;this._outputColorSpace=jn;let ne=0,H=0,fe=null,$=-1,ae=null;const we=new Zt,ce=new Zt;let ve=null;const q=new bt(0);let ue=0,de=t.width,Se=t.height,B=1,j=null,V=null;const Q=new Zt(0,0,de,Se),G=new Zt(0,0,de,Se);let J=!1;const E=new go,N=new Yf;let W=!1,ie=!1;const Z=new Ft,ge=new K,te=new Zt,_e={background:null,fog:null,environment:null,overrideMaterial:null,isScene:!0};let le=!1;function se(){return fe===null?B:1}let L=i;function Fe(A,Y){return t.getContext(A,Y)}let Pe,Ce,Me,We,Le,Xe,P,y,ee,Re,Te,ze,Oe,ye,Ae,Ge,Qe,z,be,Ne,Be,qe,Ye;try{const A={alpha:!0,depth:r,stencil:s,antialias:o,premultipliedAlpha:l,preserveDrawingBuffer:c,powerPreference:u,failIfMajorPerformanceCaveat:f};if("setAttribute"in t&&t.setAttribute("data-engine",`three.js r${Uf}`),t.addEventListener("webglcontextlost",gt,!1),t.addEventListener("webglcontextrestored",rt,!1),t.addEventListener("webglcontextcreationerror",Ze,!1),L===null){const Y="webgl2";if(L=Fe(Y,A),L===null)throw Fe(Y)?new Error("THREE.WebGLRenderer: Error creating WebGL context with your selected attributes."):new Error("THREE.WebGLRenderer: Error creating WebGL context.")}ht()}catch(A){throw t.removeEventListener("webglcontextlost",gt,!1),t.removeEventListener("webglcontextrestored",rt,!1),t.removeEventListener("webglcontextcreationerror",Ze,!1),Ct("WebGLRenderer: "+A.message),A}function ht(){Pe=new Bb(L),Pe.init(),Be=new TE(L,Pe),Ce=new Rb(L,Pe,e,Be),Me=new wE(L,Pe),Ce.reversedDepthBuffer&&h&&Me.buffers.depth.setReversed(!0),D=L.createFramebuffer(),O=L.createFramebuffer(),k=L.createFramebuffer(),We=new Hb(L),Le=new uE,Xe=new EE(L,Pe,Me,Le,Ce,Be,We),P=new zb(C),y=new k1(L),qe=new Tb(L,y),ee=new kb(L,y,We,qe),Re=new Wb(L,ee,y,qe,We),z=new Vb(L,Ce,Xe),Ae=new Cb(Le),Te=new cE(C,P,Pe,Ce,qe,Ae),ze=new IE(C,Le),Oe=new hE,ye=new _E(Pe),Qe=new Eb(C,P,Me,Re,g,l),Ge=new bE(C,Re,Ce),Ye=new NE(L,We,Ce,Me),be=new Ab(L,Pe,We),Ne=new Gb(L,Pe,We),We.programs=Te.programs,C.capabilities=Ce,C.extensions=Pe,C.properties=Le,C.renderLists=Oe,C.shadowMap=Ge,C.state=Me,C.info=We}x!==ni&&(F=new qb(x,t.width,t.height,o,r,s));const De=new PE(C,L);this.xr=De,this.getContext=function(){return L},this.getContextAttributes=function(){return L.getContextAttributes()},this.forceContextLoss=function(){const A=Pe.get("WEBGL_lose_context");A&&A.loseContext()},this.forceContextRestore=function(){const A=Pe.get("WEBGL_lose_context");A&&A.restoreContext()},this.getPixelRatio=function(){return B},this.setPixelRatio=function(A){A===void 0||A===B||(B=A,this.setSize(de,Se,!1))},this.getSize=function(A){return A.set(de,Se)},this.setSize=function(A,Y,xe=!0){if(De.isPresenting){pt("WebGLRenderer: Can't change size while VR device is presenting.");return}de=A,Se=Y,t.width=Math.floor(A*B),t.height=Math.floor(Y*B),xe===!0&&(t.style.width=A+"px",t.style.height=Y+"px"),F!==null&&F.setSize(t.width,t.height),this.setViewport(0,0,A,Y)},this.getDrawingBufferSize=function(A){return A.set(de*B,Se*B).floor()},this.setDrawingBufferSize=function(A,Y,xe){de=A,Se=Y,B=xe,t.width=Math.floor(A*xe),t.height=Math.floor(Y*xe),F!==null&&F.setSize(t.width,t.height),this.setViewport(0,0,A,Y)},this.setEffects=function(A){if(x===ni){Ct("WebGLRenderer: setEffects() requires outputBufferType set to HalfFloatType or FloatType.");return}if(A){for(let Y=0;Y<A.length;Y++)if(A[Y].isOutputPass===!0){pt("WebGLRenderer: OutputPass is not needed in setEffects(). Tone mapping and color space conversion are applied automatically.");break}}F.setEffects(A||[])},this.getCurrentViewport=function(A){return A.copy(we)},this.getViewport=function(A){return A.copy(Q)},this.setViewport=function(A,Y,xe,he){A.isVector4?Q.set(A.x,A.y,A.z,A.w):Q.set(A,Y,xe,he),Me.viewport(we.copy(Q).multiplyScalar(se()).round())},this.getScissor=function(A){return A.copy(G)},this.setScissor=function(A,Y,xe,he){A.isVector4?G.set(A.x,A.y,A.z,A.w):G.set(A,Y,xe,he),Me.scissor(ce.copy(G).multiplyScalar(se()).round())},this.getScissorTest=function(){return J},this.setScissorTest=function(A){Me.setScissorTest(J=A)},this.setOpaqueSort=function(A){j=A},this.setTransparentSort=function(A){V=A},this.getClearColor=function(A){return A.copy(Qe.getClearColor())},this.setClearColor=function(){Qe.setClearColor(...arguments)},this.getClearAlpha=function(){return Qe.getClearAlpha()},this.setClearAlpha=function(){Qe.setClearAlpha(...arguments)},this.clear=function(A=!0,Y=!0,xe=!0){let he=0;if(A){let me=!1;if(fe!==null){const He=fe.texture.format;me=m.has(He)}if(me){const He=fe.texture.type,je=v.has(He),Ve=Qe.getClearColor(),Ke=Qe.getClearAlpha(),lt=Ve.r,dt=Ve.g,wt=Ve.b;je?(M[0]=lt,M[1]=dt,M[2]=wt,M[3]=Ke,L.clearBufferuiv(L.COLOR,0,M)):(w[0]=lt,w[1]=dt,w[2]=wt,w[3]=Ke,L.clearBufferiv(L.COLOR,0,w))}else he|=L.COLOR_BUFFER_BIT}Y&&(he|=L.DEPTH_BUFFER_BIT,this.state.buffers.depth.setMask(!0)),xe&&(he|=L.STENCIL_BUFFER_BIT,this.state.buffers.stencil.setMask(4294967295)),he!==0&&L.clear(he)},this.clearColor=function(){this.clear(!0,!1,!1)},this.clearDepth=function(){this.clear(!1,!0,!1)},this.clearStencil=function(){this.clear(!1,!1,!0)},this.setNodesHandler=function(A){A.setRenderer(this),U=A},this.dispose=function(){t.removeEventListener("webglcontextlost",gt,!1),t.removeEventListener("webglcontextrestored",rt,!1),t.removeEventListener("webglcontextcreationerror",Ze,!1),F!==null&&F.dispose(),Qe.dispose(),Oe.dispose(),ye.dispose(),Xe.dispose(),Le.dispose(),P.dispose(),Re.dispose(),ee.dispose(),qe.dispose(),Ye.dispose(),Te.dispose(),De.dispose(),De.removeEventListener("sessionstart",ih),De.removeEventListener("sessionend",rh),jr.stop()};function gt(A){A.preventDefault(),Wl("WebGLRenderer: Context Lost."),I=!0}function rt(){Wl("WebGLRenderer: Context Restored."),I=!1;const A=We.autoReset,Y=Ge.enabled,xe=Ge.autoUpdate,he=Ge.needsUpdate,me=Ge.type;ht(),We.autoReset=A,Ge.enabled=Y,Ge.autoUpdate=xe,Ge.needsUpdate=he,Ge.type=me}function Ze(A){Ct("WebGLRenderer: A WebGL context could not be created. Reason: ",A.statusMessage)}function _t(A){const Y=A.target;Y.removeEventListener("dispose",_t),sn(Y)}function sn(A){Ai(A),Le.remove(A)}function Ai(A){const Y=Le.get(A).programs;Y!==void 0&&(Y.forEach(function(xe){Te.releaseProgram(xe)}),(A.isShaderMaterial||A.isNodeMaterial)&&Te.releaseShaderCache(A))}this.renderBufferDirect=function(A,Y,xe,he,me,He){Y===null&&(Y=_e);const je=me.isMesh&&me.matrixWorld.determinantAffine()<0,Ve=xv(A,Y,xe,he,me);Me.setMaterial(he,je);let Ke=xe.index,lt=1;if(he.wireframe===!0){if(Ke=ee.getWireframeAttribute(xe),Ke===void 0)return;lt=2}const dt=xe.drawRange,wt=xe.attributes.position;let nt=dt.start*lt,St=(dt.start+dt.count)*lt;He!==null&&(nt=Math.max(nt,He.start*lt),St=Math.min(St,(He.start+He.count)*lt)),Ke!==null?(nt=Math.max(nt,0),St=Math.min(St,Ke.count)):wt!=null&&(nt=Math.max(nt,0),St=Math.min(St,wt.count));const $t=St-nt;if($t<0||$t===1/0)return;qe.setup(me,he,Ve,xe,Ke);let Gt,Bt=be;if(Ke!==null&&(Gt=y.get(Ke),Bt=Ne,Bt.setIndex(Gt)),me.isMesh)he.wireframe===!0?(Me.setLineWidth(he.wireframeLinewidth*se()),Bt.setMode(L.LINES)):Bt.setMode(L.TRIANGLES);else if(me.isLine){let yn=he.linewidth;yn===void 0&&(yn=1),Me.setLineWidth(yn*se()),me.isLineSegments?Bt.setMode(L.LINES):me.isLineLoop?Bt.setMode(L.LINE_LOOP):Bt.setMode(L.LINE_STRIP)}else me.isPoints?Bt.setMode(L.POINTS):me.isSprite&&Bt.setMode(L.TRIANGLES);if(me.isBatchedMesh)if(Pe.get("WEBGL_multi_draw"))Bt.renderMultiDraw(me._multiDrawStarts,me._multiDrawCounts,me._multiDrawCount);else{const yn=me._multiDrawStarts,et=me._multiDrawCounts,In=me._multiDrawCount,Dt=Ke?y.get(Ke).bytesPerElement:1,es=Le.get(he).currentProgram.getUniforms();for(let bn=0;bn<In;bn++)es.setValue(L,"_gl_DrawID",bn),Bt.render(yn[bn]/Dt,et[bn])}else if(me.isInstancedMesh)Bt.renderInstances(nt,$t,me.count);else if(xe.isInstancedBufferGeometry){const yn=xe._maxInstanceCount!==void 0?xe._maxInstanceCount:1/0,et=Math.min(xe.instanceCount,yn);Bt.renderInstances(nt,$t,et)}else Bt.render(nt,$t)};function nh(A,Y,xe,he){U!==null&&A.isNodeMaterial&&U.setObject(he,A),W===!0&&Ae.setState(A,xe,!1),A.transparent===!0&&A.side===ti&&A.forceSinglePass===!1?(A.side=kn,A.needsUpdate=!0,Ca(A,Y,he),A.side=ys,A.needsUpdate=!0,Ca(A,Y,he),A.side=ti):Ca(A,Y,he)}this.compile=function(A,Y,xe=null){xe===null&&(xe=A),U!==null&&U.renderStart(A,Y,xe),T=ye.get(xe),T.init(Y),b.push(T),xe.traverseVisible(function(me){me.isLight&&me.layers.test(Y.layers)&&(T.pushLight(me),me.castShadow&&T.pushShadow(me))}),A!==xe&&A.traverseVisible(function(me){me.isLight&&me.layers.test(Y.layers)&&(T.pushLight(me),me.castShadow&&T.pushShadow(me))}),T.setupLights(),U!==null&&U.updateLights(T.state.lightsArray),ie=this.localClippingEnabled,W=Ae.init(this.clippingPlanes,ie),W===!0&&Ae.setGlobalState(this.clippingPlanes,Y),U!==null&&Ge.render(T.state.shadowsArray,xe,Y);const he=new Set;return A.traverse(function(me){if(!(me.isMesh||me.isPoints||me.isLine||me.isSprite))return;const He=me.material;if(He)if(Array.isArray(He))for(let je=0;je<He.length;je++){const Ve=He[je];nh(Ve,xe,Y,me),he.add(Ve)}else nh(He,xe,Y,me),he.add(He)}),T=b.pop(),U!==null&&U.renderEnd(),he},this.compileAsync=function(A,Y,xe=null){const he=this.compile(A,Y,xe);return new Promise(me=>{function He(){if(he.forEach(function(je){const Ke=Le.get(je).currentProgram;(Ke===void 0||Ke.isReady())&&he.delete(je)}),he.size===0){me(A);return}setTimeout(He,10)}Pe.get("KHR_parallel_shader_compile")!==null?He():setTimeout(He,10)})};let oc=null;function gv(A){oc&&oc(A)}function ih(){jr.stop()}function rh(){jr.start()}const jr=new rv;jr.setAnimationLoop(gv),typeof self<"u"&&jr.setContext(self),this.setAnimationLoop=function(A){oc=A,De.setAnimationLoop(A),A===null?jr.stop():jr.start()},De.addEventListener("sessionstart",ih),De.addEventListener("sessionend",rh),this.render=function(A,Y){if(Y!==void 0&&Y.isCamera!==!0){Ct("WebGLRenderer.render: camera is not an instance of THREE.Camera.");return}if(I===!0)return;U!==null&&U.renderStart(A,Y);const xe=De.enabled===!0&&De.isPresenting===!0,he=F!==null&&(fe===null||xe)&&F.begin(C,fe);if(A.matrixWorldAutoUpdate===!0&&A.updateMatrixWorld(),Y.parent===null&&Y.matrixWorldAutoUpdate===!0&&Y.updateMatrixWorld(),De.enabled===!0&&De.isPresenting===!0&&(F===null||F.isCompositing()===!1)&&(De.cameraAutoUpdate===!0&&De.updateCamera(Y),Y=De.getCamera()),A.isScene===!0&&A.onBeforeRender(C,A,Y,fe),T=ye.get(A,b.length),T.init(Y),T.state.textureUnits=Xe.getTextureUnits(),b.push(T),Z.multiplyMatrices(Y.projectionMatrix,Y.matrixWorldInverse),Y.isArrayCamera?N.setFromArrayCamera(Y):E.setFromProjectionMatrix(Z,Ui,Y.reversedDepth),ie=this.localClippingEnabled,W=Ae.init(this.clippingPlanes,ie),R=Oe.get(A,_.length),R.init(),_.push(R),this.info.render.frame++,De.enabled===!0&&De.isPresenting===!0){const je=C.xr.getDepthSensingMesh();je!==null&&lc(je,Y,-1/0,C.sortObjects)}lc(A,Y,0,C.sortObjects),R.finish(),U!==null&&U.updateLights(T.state.lightsArray),C.sortObjects===!0&&R.sort(j,V),le=De.enabled===!1||De.isPresenting===!1||De.hasDepthSensing()===!1,le&&Qe.addToRenderList(R,A),this.info.autoReset===!0&&this.info.reset(),W===!0&&Ae.beginShadows();const me=T.state.shadowsArray;if(Ge.render(me,A,Y),W===!0&&Ae.endShadows(),(he&&F.hasRenderPass())===!1){const je=R.opaque,Ve=R.transmissive;if(T.setupLights(),Y.isArrayCamera){const Ke=Y.cameras;if(Ve.length>0)for(let lt=0,dt=Ke.length;lt<dt;lt++){const wt=Ke[lt];ah(je,Ve,A,wt)}le&&Qe.render(A);for(let lt=0,dt=Ke.length;lt<dt;lt++){const wt=Ke[lt];sh(R,A,wt,wt.viewport)}}else Ve.length>0&&ah(je,Ve,A,Y),le&&Qe.render(A),sh(R,A,Y)}fe!==null&&H===0&&(Xe.updateMultisampleRenderTarget(fe),Xe.updateRenderTargetMipmap(fe)),he&&F.end(C),A.isScene===!0&&A.onAfterRender(C,A,Y),qe.resetDefaultState(),$=-1,ae=null,b.pop(),b.length>0?(T=b[b.length-1],Xe.setTextureUnits(T.state.textureUnits),W===!0&&Ae.setGlobalState(C.clippingPlanes,T.state.camera)):T=null,_.pop(),_.length>0?R=_[_.length-1]:R=null,U!==null&&U.renderEnd()};function lc(A,Y,xe,he){if(A.visible===!1)return;if(A.layers.test(Y.layers)){if(A.isGroup)xe=A.renderOrder;else if(A.isLOD)A.autoUpdate===!0&&A.update(Y);else if(A.isLight)T.pushLight(A),A.castShadow&&T.pushShadow(A);else if(A.isSprite){const je=Y.isArrayCamera?N:E;if(!A.frustumCulled||A.intersectsFrustum(je)){he&&te.setFromMatrixPosition(A.matrixWorld).applyMatrix4(Z);const Ve=Re.update(A),Ke=A.material;Ke.visible&&R.push(A,Ve,Ke,xe,te.z,null,Y)}}else if(A.isMesh||A.isLine||A.isPoints){const je=Y.isArrayCamera?N:E;if(!A.frustumCulled||A.intersectsFrustum(je)){const Ve=Re.update(A),Ke=A.material;if(he&&(A.boundingSphere!==void 0?(A.boundingSphere===null&&A.computeBoundingSphere(),te.copy(A.boundingSphere.center)):(Ve.boundingSphere===null&&Ve.computeBoundingSphere(),te.copy(Ve.boundingSphere.center)),te.applyMatrix4(A.matrixWorld).applyMatrix4(Z)),Array.isArray(Ke)){const lt=Ve.groups;for(let dt=0,wt=lt.length;dt<wt;dt++){const nt=lt[dt],St=Ke[nt.materialIndex];St&&St.visible&&R.push(A,Ve,St,xe,te.z,nt,Y)}}else Ke.visible&&R.push(A,Ve,Ke,xe,te.z,null,Y)}}}const He=A.children;for(let je=0,Ve=He.length;je<Ve;je++)lc(He[je],Y,xe,he)}function sh(A,Y,xe,he){const{opaque:me,transmissive:He,transparent:je}=A;T.setupLightsView(xe),W===!0&&Ae.setGlobalState(C.clippingPlanes,xe),he&&Me.viewport(we.copy(he)),me.length>0&&Co(me,Y,xe),He.length>0&&Co(He,Y,xe),je.length>0&&Co(je,Y,xe),Me.buffers.depth.setTest(!0),Me.buffers.depth.setMask(!0),Me.buffers.color.setMask(!0),Me.setPolygonOffset(!1)}function ah(A,Y,xe,he){if((xe.isScene===!0?xe.overrideMaterial:null)!==null)return;if(T.state.transmissionRenderTarget[he.id]===void 0){const nt=Pe.has("EXT_color_buffer_half_float")||Pe.has("EXT_color_buffer_float");T.state.transmissionRenderTarget[he.id]=new Zi(1,1,{generateMipmaps:!0,type:nt?tr:ni,minFilter:ua,samples:Math.max(4,Ce.samples),stencilBuffer:s,resolveDepthBuffer:!1,resolveStencilBuffer:!1,storeMultisampledDepthBuffer:!1,storeMultisampledStencilBuffer:!1,colorSpace:Tt.workingColorSpace})}const He=T.state.transmissionRenderTarget[he.id],je=he.viewport||we;He.setSize(je.z*C.transmissionResolutionScale,je.w*C.transmissionResolutionScale);const Ve=C.getRenderTarget(),Ke=C.getActiveCubeFace(),lt=C.getActiveMipmapLevel();C.setRenderTarget(He),C.getClearColor(q),ue=C.getClearAlpha(),ue<1&&C.setClearColor(16777215,.5),C.clear(),le&&Qe.render(xe);const dt=C.toneMapping;C.toneMapping=gr;const wt=he.viewport;if(he.viewport!==void 0&&(he.viewport=void 0),T.setupLightsView(he),W===!0&&Ae.setGlobalState(C.clippingPlanes,he),Co(A,xe,he),Xe.updateMultisampleRenderTarget(He),Xe.updateRenderTargetMipmap(He),Pe.has("WEBGL_multisampled_render_to_texture")===!1){let nt=!1;for(let St=0,$t=Y.length;St<$t;St++){const Gt=Y[St],{object:Bt,geometry:yn,material:et,group:In}=Gt;if(et.side===ti&&Bt.layers.test(he.layers)){const Dt=et.side;et.side=kn,et.needsUpdate=!0,oh(Bt,xe,he,yn,et,In),et.side=Dt,et.needsUpdate=!0,nt=!0}}nt===!0&&(Xe.updateMultisampleRenderTarget(He),Xe.updateRenderTargetMipmap(He))}C.setRenderTarget(Ve,Ke,lt),C.setClearColor(q,ue),wt!==void 0&&(he.viewport=wt),C.toneMapping=dt}function Co(A,Y,xe){const he=Y.isScene===!0?Y.overrideMaterial:null;for(let me=0,He=A.length;me<He;me++){const je=A[me],{object:Ve,geometry:Ke,group:lt}=je;let dt=je.material;dt.allowOverride===!0&&he!==null&&(dt=he),Ve.layers.test(xe.layers)&&oh(Ve,Y,xe,Ke,dt,lt)}}function oh(A,Y,xe,he,me,He){U!==null&&me.isNodeMaterial&&U.setObject(A,me),A.onBeforeRender(C,Y,xe,he,me,He),A.modelViewMatrix.multiplyMatrices(xe.matrixWorldInverse,A.matrixWorld),A.normalMatrix.getNormalMatrix(A.modelViewMatrix),me.onBeforeRender(C,Y,xe,he,A,He),me.transparent===!0&&me.side===ti&&me.forceSinglePass===!1?(me.side=kn,me.needsUpdate=!0,C.renderBufferDirect(xe,Y,he,me,A,He),me.side=ys,me.needsUpdate=!0,C.renderBufferDirect(xe,Y,he,me,A,He),me.side=ti):C.renderBufferDirect(xe,Y,he,me,A,He),A.onAfterRender(C,Y,xe,he,me,He)}function lh(A){let Y=0;for(const xe of A)xe.texture!==null&&Y++;return Y}function Ca(A,Y,xe){Y.isScene!==!0&&(Y=_e);const he=Le.get(A),me=T.state.lights,He=T.state.shadowsArray,je=me.state.version,Ve=Te.getParameters(A,me.state,He,Y,xe,T.state.lightProbeGridArray),Ke=Te.getProgramCacheKey(Ve);let lt=he.programs;he.environment=A.isMeshStandardMaterial||A.isMeshLambertMaterial||A.isMeshPhongMaterial?Y.environment:null,he.fog=Y.fog;const dt=A.isMeshStandardMaterial||A.isMeshLambertMaterial&&!A.envMap||A.isMeshPhongMaterial&&!A.envMap;he.envMap=P.get(A.envMap||he.environment,dt),he.envMapRotation=he.environment!==null&&A.envMap===null?Y.environmentRotation:A.envMapRotation,lt===void 0&&(A.addEventListener("dispose",_t),lt=new Map,he.programs=lt,he.programVariants=new Map);let wt=lt.get(Ke);if(wt!==void 0){if(he.currentProgram===wt&&he.lightsStateVersion===je)return uh(A,Ve),wt}else Ve.uniforms=Te.getUniforms(A),U!==null&&A.isNodeMaterial&&U.build(A,xe,Ve),A.onBeforeCompile(Ve,C),wt=Te.acquireProgram(Ve,Ke),lt.set(Ke,wt),he.uniforms=Ve.uniforms;const nt=he.uniforms;return(!A.isShaderMaterial&&!A.isRawShaderMaterial||A.clipping===!0)&&(nt.clippingPlanes=Ae.uniform),uh(A,Ve),he.needsLights=Sv(A),he.lightsStateVersion=je,he.needsLights&&(nt.ambientLightColor.value=me.state.ambient,nt.sunLights.value=me.state.sun,nt.sunLightShadows.value=me.state.sunShadow,nt.directionalLights.value=me.state.directional,nt.directionalLightShadows.value=me.state.directionalShadow,nt.spotLights.value=me.state.spot,nt.spotLightShadows.value=me.state.spotShadow,nt.rectAreaLights.value=me.state.rectArea,nt.ltc_1.value=me.state.rectAreaLTC1,nt.ltc_2.value=me.state.rectAreaLTC2,nt.pointLights.value=me.state.point,nt.pointLightShadows.value=me.state.pointShadow,nt.hemisphereLights.value=me.state.hemi,nt.sunShadowMatrix.value=me.state.sunShadowMatrix,nt.sunShadowCascade.value=me.state.sunShadowCascade,nt.directionalShadowMatrix.value=me.state.directionalShadowMatrix,nt.spotLightMatrix.value=me.state.spotLightMatrix,nt.spotLightMap.value=me.state.spotLightMap,nt.pointShadowMatrix.value=me.state.pointShadowMatrix),he.numLightProbeGrids=lh(T.state.lightProbeGridArray),he.currentProgram=wt,he.uniformsList=null,wt}function _v(A,Y,xe,he,me){const He=Le.get(A),je=He.currentProgram.id+","+he+","+me;let Ve=He.programVariants.get(je);return Ve===void 0?(Ve=Ca(A,Y,xe),He.programVariants.set(je,Ve)):(He.currentProgram=Ve,He.uniformsList=null,He.outputColorSpace=he,He.toneMapping=me),Ve}function ch(A){if(A.uniformsList===null){const Y=A.currentProgram.getUniforms();A.uniformsList=Tl.seqWithValue(Y.seq,A.uniforms)}return A.uniformsList}function uh(A,Y){const xe=Le.get(A);xe.outputColorSpace=Y.outputColorSpace,xe.batching=Y.batching,xe.batchingColor=Y.batchingColor,xe.instancing=Y.instancing,xe.instancingColor=Y.instancingColor,xe.instancingMorph=Y.instancingMorph,xe.skinning=Y.skinning,xe.morphTargets=Y.morphTargets,xe.morphNormals=Y.morphNormals,xe.morphColors=Y.morphColors,xe.morphTargetsCount=Y.morphTargetsCount,xe.numClippingPlanes=Y.numClippingPlanes,xe.numIntersection=Y.numClipIntersection,xe.vertexAlphas=Y.vertexAlphas,xe.vertexTangents=Y.vertexTangents,xe.toneMapping=Y.toneMapping}function xv(A,Y,xe,he,me){Y.isScene!==!0&&(Y=_e),Xe.resetTextureUnits();const He=Y.fog,je=he.isMeshStandardMaterial||he.isMeshLambertMaterial||he.isMeshPhongMaterial?Y.environment:null,Ve=fe===null?C.outputColorSpace:fe.isXRRenderTarget===!0?fe.texture.colorSpace:Tt.workingColorSpace,Ke=he.isMeshStandardMaterial||he.isMeshLambertMaterial&&!he.envMap||he.isMeshPhongMaterial&&!he.envMap,lt=P.get(he.envMap||je,Ke),dt=he.vertexColors===!0&&!!xe.attributes.color&&xe.attributes.color.itemSize===4,wt=!!xe.attributes.tangent&&(!!he.normalMap||he.anisotropy>0),nt=!!xe.morphAttributes.position,St=!!xe.morphAttributes.normal,$t=!!xe.morphAttributes.color;let Gt=gr;he.toneMapped&&(fe===null||fe.isXRRenderTarget===!0)&&(Gt=C.toneMapping);const Bt=xe.morphAttributes.position||xe.morphAttributes.normal||xe.morphAttributes.color,yn=Bt!==void 0?Bt.length:0,et=Le.get(he),In=T.state.lights;if(W===!0&&(ie===!0||A!==ae)){const Vt=A===ae&&he.id===$;Ae.setState(he,A,Vt)}let Dt=!1,es=!1;he.version===et.__version?et.needsLights&&et.lightsStateVersion!==In.state.version||me.isBatchedMesh&&et.batching===!1||!me.isBatchedMesh&&et.batching===!0||me.isBatchedMesh&&et.batchingColor===!0&&me._colorsTexture===null||me.isBatchedMesh&&et.batchingColor===!1&&me._colorsTexture!==null||me.isInstancedMesh&&et.instancing===!1||!me.isInstancedMesh&&et.instancing===!0||me.isSkinnedMesh&&et.skinning===!1||!me.isSkinnedMesh&&et.skinning===!0||me.isInstancedMesh&&et.instancingColor===!0&&me.instanceColor===null||me.isInstancedMesh&&et.instancingColor===!1&&me.instanceColor!==null||me.isInstancedMesh&&et.instancingMorph===!0&&me.morphTexture===null||me.isInstancedMesh&&et.instancingMorph===!1&&me.morphTexture!==null||et.envMap!==lt||he.fog===!0&&et.fog!==He||et.numClippingPlanes!==void 0&&(et.numClippingPlanes!==Ae.numPlanes||et.numIntersection!==Ae.numIntersection)||et.vertexAlphas!==dt||et.vertexTangents!==wt||et.morphTargets!==nt||et.morphNormals!==St||et.morphColors!==$t||et.morphTargetsCount!==yn||et.numLightProbeGrids!==lh(T.state.lightProbeGridArray)?Dt=!0:(et.outputColorSpace!==Ve||et.toneMapping!==Gt)&&(es=!0):(Dt=!0,et.__version=he.version);let bn=et.currentProgram;(Dt===!0||es===!0)&&(bn=es===!0?_v(he,Y,me,Ve,Gt):Ca(he,Y,me),U&&he.isNodeMaterial&&U.onUpdateProgram(he,bn,et));let Po=!1,Rr=!1,ts=!1;const Rt=bn.getUniforms(),mn=et.uniforms;if(Me.useProgram(bn.program)&&(Po=!0,Rr=!0,ts=!0),he.id!==$&&($=he.id,Rr=!0),Po||ae!==A){Me.buffers.depth.getReversed()&&A.reversedDepth!==!0&&(A._reversedDepth=!0,A.updateProjectionMatrix()),Rt.setValue(L,"projectionMatrix",A.projectionMatrix),Rt.setValue(L,"viewMatrix",A.matrixWorldInverse);const un=Rt.map.cameraPosition;un!==void 0&&un.setValue(L,ge.setFromMatrixPosition(A.matrixWorld)),Ce.logarithmicDepthBuffer&&Rt.setValue(L,"logDepthBufFC",2/(Math.log(A.far+1)/Math.LN2)),(he.isMeshPhongMaterial||he.isMeshToonMaterial||he.isMeshLambertMaterial||he.isMeshBasicMaterial||he.isMeshStandardMaterial||he.isShaderMaterial)&&Rt.setValue(L,"isOrthographic",A.isOrthographicCamera===!0),ae!==A&&(ae=A,Rr=!0,ts=!0)}if(et.needsLights&&(In.state.sunShadowMap.length>0&&Rt.setValue(L,"sunShadowMap",In.state.sunShadowMap,Xe),In.state.directionalShadowMap.length>0&&Rt.setValue(L,"directionalShadowMap",In.state.directionalShadowMap,Xe),In.state.spotShadowMap.length>0&&Rt.setValue(L,"spotShadowMap",In.state.spotShadowMap,Xe),In.state.pointShadowMap.length>0&&Rt.setValue(L,"pointShadowMap",In.state.pointShadowMap,Xe)),me.isSkinnedMesh){Rt.setOptional(L,me,"bindMatrix"),Rt.setOptional(L,me,"bindMatrixInverse");const Vt=me.skeleton;Vt&&(Vt.boneTexture===null&&Vt.computeBoneTexture(),Rt.setValue(L,"boneTexture",Vt.boneTexture,Xe))}me.isBatchedMesh&&(Rt.setOptional(L,me,"batchingTexture"),Rt.setValue(L,"batchingTexture",me._matricesTexture,Xe),Rt.setOptional(L,me,"batchingIdTexture"),Rt.setValue(L,"batchingIdTexture",me._indirectTexture,Xe),Rt.setOptional(L,me,"batchingColorTexture"),me._colorsTexture!==null&&Rt.setValue(L,"batchingColorTexture",me._colorsTexture,Xe));const Ri=xe.morphAttributes;if((Ri.position!==void 0||Ri.normal!==void 0||Ri.color!==void 0)&&z.update(me,xe,bn),(Rr||et.receiveShadow!==me.receiveShadow)&&(et.receiveShadow=me.receiveShadow,Rt.setValue(L,"receiveShadow",me.receiveShadow)),(he.isMeshStandardMaterial||he.isMeshLambertMaterial||he.isMeshPhongMaterial)&&he.envMap===null&&Y.environment!==null&&(mn.envMapIntensity.value=Y.environmentIntensity),mn.dfgLUT!==void 0&&(mn.dfgLUT.value=UE()),Rr){if(Rt.setValue(L,"toneMappingExposure",C.toneMappingExposure),et.needsLights&&Mv(mn,ts),He&&he.fog===!0&&ze.refreshFogUniforms(mn,He),ze.refreshMaterialUniforms(mn,he,B,Se,T.state.transmissionRenderTarget[A.id]),et.needsLights&&et.numLightProbeGrids>0){const Vt=S;let un=0;for(const zi of T.state.lightProbeGridArray)zi.texture!==null&&(Vt.textures[un]=zi.texture,Vt.min[un]=zi.boundingBox.min,Vt.max[un]=zi.boundingBox.max,Vt.resolution[un]=zi.resolution,Vt.intensity[un]=zi.intensity,un++);for(const zi in Vt)Vt[zi].length=un;mn.probesSH.value=Vt.textures,mn.probesMin.value=Vt.min,mn.probesMax.value=Vt.max,mn.probesResolution.value=Vt.resolution,mn.probesIntensity.value=Vt.intensity}Tl.upload(L,ch(et),mn,Xe)}if(he.isShaderMaterial&&he.uniformsNeedUpdate===!0&&(Tl.upload(L,ch(et),mn,Xe),he.uniformsNeedUpdate=!1),he.isSpriteMaterial&&Rt.setValue(L,"center",me.center),Rt.setValue(L,"modelViewMatrix",me.modelViewMatrix),Rt.setValue(L,"normalMatrix",me.normalMatrix),Rt.setValue(L,"modelMatrix",me.matrixWorld),he.uniformsGroups!==void 0){const Vt=he.uniformsGroups;for(let un=0,zi=Vt.length;un<zi;un++){const hh=Vt[un];Ye.update(hh,bn),Ye.bind(hh,bn)}}return bn}function Mv(A,Y){A.ambientLightColor.needsUpdate=Y,A.sunLights.needsUpdate=Y,A.sunLightShadows.needsUpdate=Y,A.directionalLights.needsUpdate=Y,A.directionalLightShadows.needsUpdate=Y,A.pointLights.needsUpdate=Y,A.pointLightShadows.needsUpdate=Y,A.spotLights.needsUpdate=Y,A.spotLightShadows.needsUpdate=Y,A.rectAreaLights.needsUpdate=Y,A.hemisphereLights.needsUpdate=Y}function Sv(A){return A.isMeshLambertMaterial||A.isMeshToonMaterial||A.isMeshPhongMaterial||A.isMeshStandardMaterial||A.isShadowMaterial||A.isShaderMaterial&&A.lights===!0}this.getActiveCubeFace=function(){return ne},this.getActiveMipmapLevel=function(){return H},this.getRenderTarget=function(){return fe},this.setRenderTargetTextures=function(A,Y,xe){const he=Le.get(A);he.__autoAllocateDepthBuffer=A.resolveDepthBuffer===!1,he.__autoAllocateDepthBuffer===!1&&(he.__useRenderToTexture=!1),Le.get(A.texture).__webglTexture=Y,Le.get(A.depthTexture).__webglTexture=he.__autoAllocateDepthBuffer?void 0:xe,he.__hasExternalTextures=!0},this.setRenderTargetFramebuffer=function(A,Y){const xe=Le.get(A);xe.__webglFramebuffer=Y,xe.__useDefaultFramebuffer=Y===void 0},this.setRenderTarget=function(A,Y=0,xe=0){fe=A,ne=Y,H=xe;let he=null,me=!1,He=!1;if(A){const Ve=Le.get(A);if(Ve.__useDefaultFramebuffer!==void 0){Me.bindFramebuffer(L.FRAMEBUFFER,Ve.__webglFramebuffer),we.copy(A.viewport),ce.copy(A.scissor),ve=A.scissorTest,Me.viewport(we),Me.scissor(ce),Me.setScissorTest(ve),$=-1;return}else if(Ve.__webglFramebuffer===void 0)Xe.setupRenderTarget(A);else if(Ve.__hasExternalTextures)Xe.rebindTextures(A,Le.get(A.texture).__webglTexture,Le.get(A.depthTexture).__webglTexture);else if(A.depthBuffer){const dt=A.depthTexture;if(Ve.__boundDepthTexture!==dt){if(dt!==null&&Le.has(dt)&&(A.width!==dt.image.width||A.height!==dt.image.height))throw new Error("THREE.WebGLRenderer: Attached DepthTexture is initialized to the incorrect size.");Xe.setupDepthRenderbuffer(A)}}const Ke=A.texture;(Ke.isData3DTexture||Ke.isDataArrayTexture||Ke.isCompressedArrayTexture)&&(He=!0);const lt=Le.get(A).__webglFramebuffer;A.isWebGLCubeRenderTarget?(Array.isArray(lt[Y])?he=lt[Y][xe]:he=lt[Y],me=!0):A.samples>0&&Xe.useMultisampledRTT(A)===!1?he=Le.get(A).__webglMultisampledFramebuffer:Array.isArray(lt)?he=lt[xe]:he=lt,we.copy(A.viewport),ce.copy(A.scissor),ve=A.scissorTest}else we.copy(Q).multiplyScalar(B).round(),ce.copy(G).multiplyScalar(B).round(),ve=J;if(xe!==0&&(he=D),Me.bindFramebuffer(L.FRAMEBUFFER,he)&&Me.drawBuffers(A,he),Me.viewport(we),Me.scissor(ce),Me.setScissorTest(ve),me){const Ve=Le.get(A.texture);L.framebufferTexture2D(L.FRAMEBUFFER,L.COLOR_ATTACHMENT0,L.TEXTURE_CUBE_MAP_POSITIVE_X+Y,Ve.__webglTexture,xe)}else if(He){const Ve=Y;for(let Ke=0;Ke<A.textures.length;Ke++){const lt=Le.get(A.textures[Ke]);L.framebufferTextureLayer(L.FRAMEBUFFER,L.COLOR_ATTACHMENT0+Ke,lt.__webglTexture,xe,Ve)}}else if(A!==null&&xe!==0){const Ve=Le.get(A.texture);L.framebufferTexture2D(L.FRAMEBUFFER,L.COLOR_ATTACHMENT0,L.TEXTURE_2D,Ve.__webglTexture,xe)}$=-1};function fh(A){const Y=Le.get(A);return(Y.__readFormat!==A.format||Y.__readType!==A.type)&&(Y.__readFormat=A.format,Y.__readType=A.type,Y.__formatReadable=Ce.textureFormatReadable(A.format),Y.__typeReadable=Ce.textureTypeReadable(A.type)),Y}this.readRenderTargetPixels=function(A,Y,xe,he,me,He,je,Ve=0){if(!(A&&A.isWebGLRenderTarget)){Ct("WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");return}let Ke=Le.get(A).__webglFramebuffer;if(A.isWebGLCubeRenderTarget&&je!==void 0&&(Ke=Ke[je]),Array.isArray(Ke)&&(Ke=Ke[0]),Ke){const lt=Me.getBoundFramebuffer(L.READ_FRAMEBUFFER);Me.bindFramebuffer(L.READ_FRAMEBUFFER,Ke);try{const dt=A.textures[Ve],wt=dt.format,nt=dt.type;A.textures.length>1&&L.readBuffer(L.COLOR_ATTACHMENT0+Ve);const St=fh(dt);if(St.__formatReadable===!1){Ct("WebGLRenderer.readRenderTargetPixels: renderTarget is not in RGBA or implementation defined format.");return}if(St.__typeReadable===!1){Ct("WebGLRenderer.readRenderTargetPixels: renderTarget is not in UnsignedByteType or implementation defined type.");return}Y>=0&&Y<=A.width-he&&xe>=0&&xe<=A.height-me&&L.readPixels(Y,xe,he,me,Be.convert(wt),Be.convert(nt),He)}finally{Me.bindFramebuffer(L.READ_FRAMEBUFFER,lt)}}},this.readRenderTargetPixelsAsync=async function(A,Y,xe,he,me,He,je,Ve=0){if(!(A&&A.isWebGLRenderTarget))throw new Error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let Ke=Le.get(A).__webglFramebuffer;if(A.isWebGLCubeRenderTarget&&je!==void 0&&(Ke=Ke[je]),Array.isArray(Ke)&&(Ke=Ke[0]),Ke)if(Y>=0&&Y<=A.width-he&&xe>=0&&xe<=A.height-me){const lt=Me.getBoundFramebuffer(L.READ_FRAMEBUFFER);Me.bindFramebuffer(L.READ_FRAMEBUFFER,Ke);const dt=A.textures[Ve],wt=dt.format,nt=dt.type;A.textures.length>1&&L.readBuffer(L.COLOR_ATTACHMENT0+Ve);const St=fh(dt);if(St.__formatReadable===!1)throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in RGBA or implementation defined format.");if(St.__typeReadable===!1)throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in UnsignedByteType or implementation defined type.");const $t=L.createBuffer();L.bindBuffer(L.PIXEL_PACK_BUFFER,$t),L.bufferData(L.PIXEL_PACK_BUFFER,He.byteLength,L.STREAM_READ),L.readPixels(Y,xe,he,me,Be.convert(wt),Be.convert(nt),0),L.bindBuffer(L.PIXEL_PACK_BUFFER,null),Me.bindFramebuffer(L.READ_FRAMEBUFFER,lt);const Gt=L.fenceSync(L.SYNC_GPU_COMMANDS_COMPLETE,0);return L.flush(),await _M(L,Gt,4),L.bindBuffer(L.PIXEL_PACK_BUFFER,$t),L.getBufferSubData(L.PIXEL_PACK_BUFFER,0,He),L.bindBuffer(L.PIXEL_PACK_BUFFER,null),L.deleteBuffer($t),L.deleteSync(Gt),He}else throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: requested read bounds are out of range.")},this.copyFramebufferToTexture=function(A,Y=null,xe=0){const he=Math.pow(2,-xe),me=Math.floor(A.image.width*he),He=Math.floor(A.image.height*he),je=Y!==null?Y.x:0,Ve=Y!==null?Y.y:0;Xe.setTexture2D(A,0),Me.activeTexture(L.TEXTURE0),L.copyTexSubImage2D(L.TEXTURE_2D,xe,0,0,je,Ve,me,He),Me.unbindTexture()},this.copyTextureToTexture=function(A,Y,xe=null,he=null,me=0,He=0){let je,Ve,Ke,lt,dt,wt,nt,St,$t;const Gt=A.isCompressedTexture?A.mipmaps[He]:A.image;if(xe!==null)je=xe.max.x-xe.min.x,Ve=xe.max.y-xe.min.y,Ke=xe.isBox3?xe.max.z-xe.min.z:1,lt=xe.min.x,dt=xe.min.y,wt=xe.isBox3?xe.min.z:0;else{const Rt=Math.pow(2,-me);je=Math.floor(A.width*Rt),Ve=Math.floor(A.height*Rt),A.isDataArrayTexture?Ke=Gt.depth:A.isData3DTexture?Ke=Math.floor(Gt.depth*Rt):Ke=1,lt=0,dt=0,wt=0}he!==null?(nt=he.x,St=he.y,$t=he.z):(nt=0,St=0,$t=0);const Bt=Be.convert(Y.format),yn=Be.convert(Y.type);let et;Y.isData3DTexture?(Xe.setTexture3D(Y,0),et=L.TEXTURE_3D):Y.isDataArrayTexture||Y.isCompressedArrayTexture?(Xe.setTexture2DArray(Y,0),et=L.TEXTURE_2D_ARRAY):(Xe.setTexture2D(Y,0),et=L.TEXTURE_2D),Me.activeTexture(L.TEXTURE0),Me.pixelStorei(L.UNPACK_FLIP_Y_WEBGL,Y.flipY),Me.pixelStorei(L.UNPACK_PREMULTIPLY_ALPHA_WEBGL,Y.premultiplyAlpha),Me.pixelStorei(L.UNPACK_ALIGNMENT,Y.unpackAlignment);const In=Me.getParameter(L.UNPACK_ROW_LENGTH),Dt=Me.getParameter(L.UNPACK_IMAGE_HEIGHT),es=Me.getParameter(L.UNPACK_SKIP_PIXELS),bn=Me.getParameter(L.UNPACK_SKIP_ROWS),Po=Me.getParameter(L.UNPACK_SKIP_IMAGES);Me.pixelStorei(L.UNPACK_ROW_LENGTH,Gt.width),Me.pixelStorei(L.UNPACK_IMAGE_HEIGHT,Gt.height),Me.pixelStorei(L.UNPACK_SKIP_PIXELS,lt),Me.pixelStorei(L.UNPACK_SKIP_ROWS,dt),Me.pixelStorei(L.UNPACK_SKIP_IMAGES,wt);const Rr=A.isDataArrayTexture||A.isData3DTexture,ts=Y.isDataArrayTexture||Y.isData3DTexture;if(A.isDepthTexture){const Rt=Le.get(A),mn=Le.get(Y),Ri=Le.get(Rt.__renderTarget),Vt=Le.get(mn.__renderTarget);Me.bindFramebuffer(L.READ_FRAMEBUFFER,Ri.__webglFramebuffer),Me.bindFramebuffer(L.DRAW_FRAMEBUFFER,Vt.__webglFramebuffer);for(let un=0;un<Ke;un++)Rr&&(L.framebufferTextureLayer(L.READ_FRAMEBUFFER,L.COLOR_ATTACHMENT0,Le.get(A).__webglTexture,me,wt+un),L.framebufferTextureLayer(L.DRAW_FRAMEBUFFER,L.COLOR_ATTACHMENT0,Le.get(Y).__webglTexture,He,$t+un)),L.blitFramebuffer(lt,dt,lt+je,dt+Ve,nt,St,nt+je,St+Ve,L.DEPTH_BUFFER_BIT,L.NEAREST);Me.bindFramebuffer(L.READ_FRAMEBUFFER,null),Me.bindFramebuffer(L.DRAW_FRAMEBUFFER,null)}else if(me!==0||A.isRenderTargetTexture||Le.has(A)){const Rt=Le.get(A),mn=Le.get(Y);Me.bindFramebuffer(L.READ_FRAMEBUFFER,O),Me.bindFramebuffer(L.DRAW_FRAMEBUFFER,k);for(let Ri=0;Ri<Ke;Ri++)Rr?L.framebufferTextureLayer(L.READ_FRAMEBUFFER,L.COLOR_ATTACHMENT0,Rt.__webglTexture,me,wt+Ri):L.framebufferTexture2D(L.READ_FRAMEBUFFER,L.COLOR_ATTACHMENT0,L.TEXTURE_2D,Rt.__webglTexture,me),ts?L.framebufferTextureLayer(L.DRAW_FRAMEBUFFER,L.COLOR_ATTACHMENT0,mn.__webglTexture,He,$t+Ri):L.framebufferTexture2D(L.DRAW_FRAMEBUFFER,L.COLOR_ATTACHMENT0,L.TEXTURE_2D,mn.__webglTexture,He),me!==0?L.blitFramebuffer(lt,dt,lt+je,dt+Ve,nt,St,nt+je,St+Ve,L.COLOR_BUFFER_BIT,L.NEAREST):ts?L.copyTexSubImage3D(et,He,nt,St,$t+Ri,lt,dt,je,Ve):L.copyTexSubImage2D(et,He,nt,St,lt,dt,je,Ve);Me.bindFramebuffer(L.READ_FRAMEBUFFER,null),Me.bindFramebuffer(L.DRAW_FRAMEBUFFER,null)}else ts?A.isDataTexture||A.isData3DTexture?L.texSubImage3D(et,He,nt,St,$t,je,Ve,Ke,Bt,yn,Gt.data):Y.isCompressedArrayTexture?L.compressedTexSubImage3D(et,He,nt,St,$t,Gt.width,Gt.height,Ke,Bt,Gt.data):L.texSubImage3D(et,He,nt,St,$t,je,Ve,Ke,Bt,yn,Gt):A.isDataTexture?L.texSubImage2D(L.TEXTURE_2D,He,nt,St,je,Ve,Bt,yn,Gt.data):A.isCompressedTexture?L.compressedTexSubImage2D(L.TEXTURE_2D,He,nt,St,Gt.width,Gt.height,Bt,Gt.data):L.texSubImage2D(L.TEXTURE_2D,He,nt,St,je,Ve,Bt,yn,Gt);Me.pixelStorei(L.UNPACK_ROW_LENGTH,In),Me.pixelStorei(L.UNPACK_IMAGE_HEIGHT,Dt),Me.pixelStorei(L.UNPACK_SKIP_PIXELS,es),Me.pixelStorei(L.UNPACK_SKIP_ROWS,bn),Me.pixelStorei(L.UNPACK_SKIP_IMAGES,Po),He===0&&Y.generateMipmaps===!0&&Y.mipmapsAutoUpdate===!0&&L.generateMipmap(et),Me.unbindTexture()},this.initRenderTarget=function(A){Le.get(A).__webglFramebuffer===void 0&&Xe.setupRenderTarget(A)},this.initTexture=function(A){A.isCubeTexture?Xe.setTextureCube(A,0):A.isData3DTexture?Xe.setTexture3D(A,0):A.isDataArrayTexture||A.isCompressedArrayTexture?Xe.setTexture2DArray(A,0):Xe.setTexture2D(A,0),Me.unbindTexture()},this.resetState=function(){ne=0,H=0,fe=null,Me.reset(),qe.reset()},typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}get coordinateSystem(){return Ui}get outputColorSpace(){return this._outputColorSpace}set outputColorSpace(e){this._outputColorSpace=e;const t=this.getContext();t.drawingBufferColorSpace=Tt._getDrawingBufferColorSpace(e),t.unpackColorSpace=Tt._getUnpackColorSpace()}}const Va=new K;function di(n,e,t,i,r,s){const a=2*Math.PI*r/4,o=Math.max(s-2*r,0),l=Math.PI/4;Va.copy(e),Va[i]=0,Va.normalize();const c=.5*a/(a+o),u=1-Va.angleTo(n)/l;return Math.sign(Va[t])===1?u*c:o/(a+o)+c+c*(1-u)}class fn extends Fn{constructor(e=1,t=1,i=1,r=2,s=.1){const a=r*2+1;if(s=Math.min(e/2,t/2,i/2,s),super(1,1,1,a,a,a),this.type="RoundedBoxGeometry",this.parameters={width:e,height:t,depth:i,segments:r,radius:s},a===1)return;const o=this.toNonIndexed();this.index=null,this.attributes.position=o.attributes.position,this.attributes.normal=o.attributes.normal,this.attributes.uv=o.attributes.uv;const l=new K,c=new K,u=new K(e,t,i).divideScalar(2).subScalar(s),f=this.attributes.position.array,h=this.attributes.normal.array,d=this.attributes.uv.array,g=f.length/6,x=new K,m=.5/a;for(let v=0,M=0;v<f.length;v+=3,M+=2)switch(l.fromArray(f,v),c.copy(l),c.x-=Math.sign(c.x)*m,c.y-=Math.sign(c.y)*m,c.z-=Math.sign(c.z)*m,c.normalize(),f[v+0]=u.x*Math.sign(l.x)+c.x*s,f[v+1]=u.y*Math.sign(l.y)+c.y*s,f[v+2]=u.z*Math.sign(l.z)+c.z*s,h[v+0]=c.x,h[v+1]=c.y,h[v+2]=c.z,Math.floor(v/g)){case 0:x.set(1,0,0),d[M+0]=di(x,c,"z","y",s,i),d[M+1]=1-di(x,c,"y","z",s,t);break;case 1:x.set(-1,0,0),d[M+0]=1-di(x,c,"z","y",s,i),d[M+1]=1-di(x,c,"y","z",s,t);break;case 2:x.set(0,1,0),d[M+0]=1-di(x,c,"x","z",s,e),d[M+1]=di(x,c,"z","x",s,i);break;case 3:x.set(0,-1,0),d[M+0]=1-di(x,c,"x","z",s,e),d[M+1]=1-di(x,c,"z","x",s,i);break;case 4:x.set(0,0,1),d[M+0]=1-di(x,c,"x","y",s,e),d[M+1]=1-di(x,c,"y","x",s,t);break;case 5:x.set(0,0,-1),d[M+0]=di(x,c,"x","y",s,e),d[M+1]=1-di(x,c,"y","x",s,t);break}}static fromJSON(e){return new fn(e.width,e.height,e.depth,e.segments,e.radius)}}class OE extends Dm{constructor(){super(),this.name="RoomEnvironment",this.position.y=-3.5;const e=new Fn;e.deleteAttribute("uv");const t=new yo({side:kn}),i=new yo,r=new nv(16777215,900,28,2);r.position.set(.418,16.199,.3),this.add(r);const s=new xn(e,t);s.position.set(-.757,13.219,.717),s.scale.set(31.713,28.305,28.591),this.add(s);const a=new Gm(e,i,6),o=new cn;o.position.set(-10.906,2.009,1.846),o.rotation.set(0,-.195,0),o.scale.set(2.328,7.905,4.651),o.updateMatrix(),a.setMatrixAt(0,o.matrix),o.position.set(-5.607,-.754,-.758),o.rotation.set(0,.994,0),o.scale.set(1.97,1.534,3.955),o.updateMatrix(),a.setMatrixAt(1,o.matrix),o.position.set(6.167,.857,7.803),o.rotation.set(0,.561,0),o.scale.set(3.927,6.285,3.687),o.updateMatrix(),a.setMatrixAt(2,o.matrix),o.position.set(-2.017,.018,6.124),o.rotation.set(0,.333,0),o.scale.set(2.002,4.566,2.064),o.updateMatrix(),a.setMatrixAt(3,o.matrix),o.position.set(2.291,-.756,-2.621),o.rotation.set(0,-.286,0),o.scale.set(1.546,1.552,1.496),o.updateMatrix(),a.setMatrixAt(4,o.matrix),o.position.set(-2.193,-.369,-5.547),o.rotation.set(0,.516,0),o.scale.set(3.875,3.487,2.986),o.updateMatrix(),a.setMatrixAt(5,o.matrix),this.add(a);const l=new xn(e,Ys(50));l.position.set(-16.116,14.37,8.208),l.scale.set(.1,2.428,2.739),this.add(l);const c=new xn(e,Ys(50));c.position.set(-16.109,18.021,-8.207),c.scale.set(.1,2.425,2.751),this.add(c);const u=new xn(e,Ys(17));u.position.set(14.904,12.198,-1.832),u.scale.set(.15,4.265,6.331),this.add(u);const f=new xn(e,Ys(43));f.position.set(-.462,8.89,14.52),f.scale.set(4.38,5.441,.088),this.add(f);const h=new xn(e,Ys(20));h.position.set(3.235,11.486,-12.541),h.scale.set(2.5,2,.1),this.add(h);const d=new xn(e,Ys(100));d.position.set(0,20,0),d.scale.set(1,.1,1),this.add(d)}dispose(){super.dispose();const e=new Set;this.traverse(t=>{t.isMesh&&(e.add(t.geometry),e.add(t.material))});for(const t of e)t.dispose()}}function Ys(n){return new L1({color:0,emissive:16777215,emissiveIntensity:n})}let $s=null;function vv(){if($s)return $s;const n=document.createElement("canvas");n.width=n.height=128;const e=n.getContext("2d"),t=e.createRadialGradient(64,64,0,64,64,64);for(const[i,r]of[[0,1],[.2,.62],[.5,.18],[1,0]])t.addColorStop(i,`rgba(255,255,255,${r})`);return e.fillStyle=t,e.fillRect(0,0,128,128),$s=new Zf(n),$s}const Ts={transparent:!0,depthWrite:!1,toneMapped:!1,blending:lm,blendEquation:cs,blendSrc:Ff,blendDst:vu,blendSrcAlpha:cm,blendDstAlpha:vu};function wo(n,e,t=1){const i=new HM(new Om({...Ts,map:vv(),color:n,opacity:t}));return i.scale.setScalar(e),i}function xr(n){const e=document.createElement("span");e.style.color=n,document.body.appendChild(e);const t=getComputedStyle(e).color.match(/[\d.]+/g)??[255,255,255];return e.remove(),new bt().setRGB(t[0]/255,t[1]/255,t[2]/255,jn)}function ac(n,{fov:e=30,at:t=[0,1.2,8],look:i=[0,.6,0],bright:r=1}={}){const s=new FE({canvas:n,alpha:!0,antialias:!0});s.toneMapping=zf,s.toneMappingExposure=r;const a=new Dm,o=new ei(e,1,.1,80),l=new bo(s),c=l.fromScene(new OE,.03);a.environment=c.texture,l.dispose();const u=new K(...t),f=new K(...i),h={x:0,y:0,wantX:0,wantY:0},d={size:0},g=new Map,x=new Set,m=new K,v=u.distanceTo(f);let M=0,w=performance.now(),S=1,R=1;function T(){S=n.clientWidth||window.innerWidth,R=n.clientHeight||window.innerHeight,s.setPixelRatio(Math.min(1.5,window.devicePixelRatio||1)),s.setSize(S,R,!1),o.aspect=S/R,o.fov=S/R<1.6?Math.atan(Math.tan(e*Math.PI/360)*1.6/(S/R))*360/Math.PI:e,o.updateProjectionMatrix()}function _(U){h.wantX=(U.clientX/window.innerWidth-.5)*2,h.wantY=(U.clientY/window.innerHeight-.5)*2}function b(U){const D=Math.min(.05,(U-w)/1e3);w=U;for(const k of x)k(D,U/1e3);const O=1-Math.exp(-D*4);ca()||(h.x+=(h.wantX-h.x)*O,h.y+=(h.wantY-h.y)*O),o.position.set(u.x+h.x*.28+(Math.random()-.5)*d.size,u.y-h.y*.14+(Math.random()-.5)*d.size,u.z),o.lookAt(f),s.render(a,o);for(const[k,ne]of g){ne.object.getWorldPosition(m);const H=m.distanceTo(o.position);m.project(o);const fe=v/H*ne.object.scale.x*ne.size;k.style.transform=`translate3d(${(m.x+1)/2*S}px, ${(1-m.y)/2*R}px, 0) translate(-50%, -50%) scale(${fe.toFixed(4)})`}M=requestAnimationFrame(b)}function F(U,{from:D=[0,0,0],count:O=160,speed:k=5,up:ne=3,fall:H=7,size:fe=.16,life:$=1.5,spread:ae=1}={}){if(ca())return;const we=new Float32Array(O*3),ce=Array.from({length:O},(B,j)=>{we.set(D,j*3);const V=Math.random()*Math.PI*2,Q=Math.pow(Math.random(),.6)*k;return[Math.cos(V)*Q*ae,ne*(.35+Math.random()),Math.sin(V)*Q*ae]}),ve=new Ln;ve.setAttribute("position",new Ji(we,3));const q=new Hm({...Ts,map:vv(),color:U,size:fe}),ue=new qM(ve,q);ue.frustumCulled=!1,a.add(ue);let de=0;const Se=B=>{de+=B;for(let j=0;j<O;j++){const V=ce[j],Q=Math.exp(-B*1.6);V[0]*=Q,V[2]*=Q,V[1]-=H*B;for(let G=0;G<3;G++)we[j*3+G]+=V[G]*B}ve.attributes.position.needsUpdate=!0,q.opacity=Math.max(0,1-de/$),!(de<$)&&(x.delete(Se),a.remove(ue),ve.dispose(),q.dispose())};x.add(Se)}function C(U,{object:D,size:O=1}){return g.set(U,{object:D,size:O}),{update:k=>g.set(U,{size:1,...k}),destroy:()=>g.delete(U)}}function I(){cancelAnimationFrame(M),window.removeEventListener("resize",T),window.removeEventListener("pointermove",_),a.traverse(U=>{U.geometry?.dispose();for(const D of[U.material].flat())if(D){for(const O of Object.values(D))O?.isTexture&&O!==$s&&O.dispose();D.dispose()}}),c.dispose(),s.dispose(),s.forceContextLoss(),$s=null}return window.addEventListener("resize",T),window.addEventListener("pointermove",_),T(),M=requestAnimationFrame(b),{scene:a,camera:o,eye:u,aim:f,shake:d,burst:F,pin:C,drop:I,each:U=>x.add(U)}}function An(n,{metal:e=0,rough:t=.5,...i}={}){return new yo({color:n,metalness:e,roughness:t,...i})}function ct(n,e,t,i=[0,0,0],r=[0,0,0]){const s=new xn(e,t);return s.position.set(...i),s.rotation.set(...r),n.add(s),s}function Hn(n,e=[0,0,0],t=[0,0,0]){const i=new Ja;return i.position.set(...e),i.rotation.set(...t),n.add(i),i}const Wt=(n,e,t)=>n+(e-n)*t;var zE=Ue('<div class="pinned"><!></div>'),BE=Ue('<button type="button" class="pinned turn svelte-6jd7s7"></button> <!>',1),kE=Ue("<span><!></span>"),GE=Ue('<div class="capsule svelte-6jd7s7"><canvas class="depth"></canvas> <!> <div class="card svelte-6jd7s7"><div class="top air svelte-6jd7s7"><!><!></div> <!> <div class="line scroll svelte-6jd7s7"><!></div> <div class="air"><!></div> <div class="top air svelte-6jd7s7"><!><!></div> <!> <div class="say air svelte-6jd7s7"><!></div></div></div>');function HE(n,e){It(e,!0);const t=la(.45,0,.55,1),i=.31,r=1.42,s=-2.5,a=[.02,-.98,1.05];let o=tt(void 0),l=tt(void 0),c=tt(null),u=tt(null),f,h,d,g,x,m,v,M,w,S=0;const R=Ee(ai),T=Ee(nr);function _(Z,ge){const te=Hn(Z),_e=An(ge,{rough:.28,metal:.05}),le=ct(te,M,_e);le.rotation.x=Math.PI;const se=ct(te,M,v),L=ct(te,new So(i,.018,8,40),_e,[0,0,0],[Math.PI/2,0,0]);return{ball:te,low:le,top:se,belt:L,paint:_e}}function b(Z,ge=0){for(let te=0;te<Z;te++){for(const _e of w)ge?(_e.way.y-=5*ge,_e.at.addScaledVector(_e.way,ge),_e.way.multiplyScalar(1-ge*1.4)):_e.at.y-=.02;for(let _e=0;_e<w.length;_e++){for(let Fe=_e+1;Fe<w.length;Fe++){const Pe=w[_e].at.clone().sub(w[Fe].at),Ce=Pe.length()||.001;Ce>=i*2||(Pe.multiplyScalar((i*2-Ce)/Ce/2),w[_e].at.add(Pe),w[Fe].at.sub(Pe),ge&&(w[_e].way.addScaledVector(Pe,3),w[Fe].way.addScaledVector(Pe,-3)))}const{at:le,way:se}=w[_e],L=r-i-.04;if(le.length()>L){const Fe=le.clone().normalize();le.copy(Fe).multiplyScalar(L);const Pe=se.dot(Fe);Pe>0&&se.addScaledVector(Fe,-Pe*1.35)}le.y<-.72&&(le.y=-.72,se.y=Math.abs(se.y)*.3)}}for(const te of w)te.body.ball.position.copy(te.at)}xa(()=>{const Z=ac(p(o),{fov:28,at:[0,1.9,15],look:[0,1.25,0],bright:.95}),{scene:ge}=Z;m=xr(getComputedStyle(p(o)).getPropertyValue("--accent")||"#0aaffb"),ge.environmentIntensity=.55;const te=new ma("#ffffff",1.5);te.position.set(4,7,7);const _e=new ma(m,2.6);_e.position.set(-6,4,-4),ge.add(te,_e),M=new ia(i,32,16,0,Math.PI*2,0,Math.PI/2),v=new yo({color:"#cfe2f7",roughness:.08,metalness:.1,transparent:!0,opacity:.26,side:ti,depthWrite:!1});const le=An("#222b3f",{rough:.34,metal:.35}),se=An("#0e131e",{rough:.45,metal:.4}),L=An("#9aabcb",{rough:.22,metal:1}),Fe=An(m,{rough:.32,metal:.15});f=Hn(ge,[s,0,0]),ct(f,new fn(2.5,2.3,2.1,8,.36),le,[0,-.05,0]),ct(f,new fn(2.62,.3,2.22,6,.14),Fe,[0,1.08,0]),ct(f,new fn(2.62,.28,2.22,6,.13),Fe,[0,-1.18,0]);for(const Me of[-.92,.92])for(const We of[-.7,.7])ct(f,new Tn(.16,.2,.2,24),se,[Me,-1.4,We]);ct(f,new fn(1.24,.74,.2,6,.1),se,[0,-.66,1]),g=Hn(f,[0,-.36,1.12]),ct(g,new fn(1.04,.56,.05,4,.025),v,[0,-.29,0]),d=Hn(f,[0,.36,1.06]),ct(d,new Tn(.46,.5,.12,48),L,[0,0,0],[Math.PI/2,0,0]),ct(d,new Tn(.37,.37,.16,48),le,[0,0,.06],[Math.PI/2,0,0]),ct(d,new fn(.2,.78,.24,6,.09),Fe,[0,0,.2]),Ie(l,d,!0),h=Hn(f,[0,2.42,0]);const Pe=new yo({color:"#dceaff",roughness:.04,metalness:.2,transparent:!0,opacity:.17,depthWrite:!1}),Ce=ct(h,new ia(r,64,40),Pe);return Ce.renderOrder=5,ct(h,new Tn(.62,.86,.2,48),Fe,[0,1.36,0]),ct(h,new ia(.2,32,20),L,[0,1.56,0]),ct(h,new Tn(1.18,1.24,.14,56),L,[0,-1.18,0]),w=Array.from({length:24},(Me,We)=>{const Le=Cn()?m:xr(_n(ho(e.set.prizes,Hr()))),Xe={body:_(h,Le),at:new K(Math.sin(We*2.4)*.8,-.6+We%8*.2,Math.cos(We*2.4)*.8),way:new K};return Xe.body.ball.rotation.set(We*1.7,We*2.3,We),Xe}),b(160),x=wo(m,9,.3),x.position.set(s,1.6,-2.4),ge.add(x),Z.each((Me,We)=>{if(f.rotation.y=.2+Math.sin(We*.6)*.05,!(S<=0)){S-=Me,b(1,Me);for(const Le of w)Le.body.ball.rotation.x+=Le.way.z*Me*2,Le.body.ball.rotation.z-=Le.way.x*Me*2}}),Ie(c,Z),()=>Z.drop()});function F(Z){S=1.6;for(const{way:ge}of w)ge.set((Math.random()-.5)*Z,Math.random()*Z*1.1,(Math.random()-.5)*Z)}let C=null;function I(){Ie(u,null),C&&(p(c).scene.remove(C.ball),C.paint.dispose(),C=null)}async function U({row:Z,run:ge,sound:te}){I();const _e=xr(_n(Z.prize)),le=qr(Z.prize),se=d.rotation.z;for(let Le=0;Le<2;Le++)te("tick"),F(le?5.4:4),await ge.tween(Xe=>{d.rotation.z=se-Math.PI*(Le+Xe),f.position.x=s+Math.sin(Xe*Math.PI*6)*(1-Xe)*.035},{duration:560,ease:t});const L=_(p(c).scene,_e);C=L;const{ball:Fe}=L,Pe=f.localToWorld(new K(0,-.6,.72)),Ce=f.localToWorld(new K(...a).setZ(1.95)),Me=new K(s*.72,1.4,4.2);te("flip"),ge.tween(Le=>g.rotation.x=-Math.sin(Le*Math.PI)*1.1,{duration:620,ease:t}),await ge.tween(Le=>{Fe.position.lerpVectors(Pe,Ce,Le),Fe.position.y-=Math.sin(Le*Math.PI)*.06,Fe.rotation.x=Le*5},{duration:620,ease:t}),await ge.wait(140),await ge.tween(Le=>{Fe.position.lerpVectors(Ce,Me,Le),Fe.position.y+=Math.sin(Le*Math.PI)*.5,Fe.rotation.set(Wt(5,Math.PI*2,Le),Le*Math.PI*2,0),Fe.scale.setScalar(Wt(1,2.1,Le)),x.material.opacity=Wt(.3,.12,Le)},{duration:760});for(let Le=0;Le<(le?3:1);Le++)await ge.tween(Xe=>Fe.rotation.z=Math.sin(Xe*Math.PI*4)*(1-Xe)*.24,{duration:330,ease:Xe=>Xe});const We=new cn;We.position.copy(Me),We.scale.setScalar(.001),Ie(u,{object:We,row:Z}),await Qi(),te("flip"),x.material.color.copy(_e),p(c).burst(_e,{from:Me.toArray(),count:le?300:110,speed:le?4:2.6,up:le?4:2.6,size:le?.13:.09,life:1.5}),L.paint.transparent=!0,await ge.tween(Le=>{L.top.position.y=Le*.62,L.top.rotation.z=Le*.5,L.low.position.y=L.belt.position.y=-Le*.5,L.paint.opacity=1-Le*.75,x.material.opacity=Math.sin(Le*Math.PI*.75)*.9,We.scale.setScalar(Math.max(.001,Le*.62))},{duration:700}),await ge.wait(200)}function D(){I(),x.material.color.copy(m),x.material.opacity=.3}var O={play:U,reset:D},k=GE(),ne=oe(k);Xt(ne,Z=>Ie(o,Z),()=>p(o));var H=X(ne,2);{var fe=Z=>{var ge=BE(),te=Lt(ge);ln(te,(se,L)=>p(c).pin?.(se,L),()=>({object:p(l)}));var _e=X(te,2);{var le=se=>{var L=zE(),Fe=oe(L);Kn(Fe,{get row(){return p(u).row},size:210,tall:1.14}),ln(L,(Pe,Ce)=>p(c).pin?.(Pe,Ce),()=>({object:p(u).object})),re(se,L)};at(_e,se=>{p(u)&&se(le)})}$e(se=>{te.disabled=se,Yt(te,"aria-label",e.set.label)},[()=>Sn()]),gn("click",te,function(...se){K_?.apply(this,se)}),re(Z,ge)};at(H,Z=>{p(c)&&Z(fe)})}var $=X(H,2),ae=oe($),we=oe(ae);ci(we,{get set(){return e.set}});var ce=X(we);oi(ce,{});var ve=X(ae,2);fi(ve,{});var q=X(ve,2),ue=oe(q);{var de=Z=>{var ge=en(),te=Lt(ge);mt(te,17,()=>p(T),jt,(_e,le)=>{var se=kE(),L=oe(se);Kn(L,{get row(){return p(le)},size:132}),ji(1,se,()=>Nf),re(_e,se)}),re(Z,ge)},Se=Ee(()=>ya()),B=Z=>{var ge=en(),te=Lt(ge);mt(te,17,()=>p(R),_e=>_e.id,(_e,le)=>{{let se=Ee(()=>p(le).gone||!p(le).chance?p(le).note:"");br(_e,{get prize(){return p(le).prize},size:132,get amount(){return p(le).amount},get corner(){return p(le).chance},get note(){return p(se)},get gone(){return p(le).gone},get lock(){return p(le)}})}}),re(Z,ge)},j=Ee(()=>!Cn());at(ue,Z=>{p(Se)?Z(de):p(j)&&Z(B,1)})}ln(q,Z=>Zr?.(Z));var V=X(q,2),Q=oe(V);Ti(Q,{});var G=X(V,2),J=oe(G);wi(J,{});var E=X(J);Ei(E,{});var N=X(G,2);li(N,{size:60,wide:260});var W=X(N,2),ie=oe(W);return ui(ie,{}),re(n,k),Nt(O)}si(["click"]);var VE=Ue('<span class="back svelte-o627cz"><span class="ring svelte-o627cz"><!></span></span>'),WE=Ue('<span class="leaf svelte-o627cz"><!></span>'),XE=Ue('<span class="shine svelte-o627cz"></span> <!> <b class="svelte-o627cz"> </b><span> </span><small class="svelte-o627cz"> </small>',1),qE=Ue('<button type="button"><span></span> <span class="turn svelte-o627cz"><span class="side svelte-o627cz"><!></span> <span class="side face svelte-o627cz"><!></span></span></button>'),YE=Ue('<div class="spread svelte-o627cz"></div>'),ZE=Ue('<div class="more scroll svelte-o627cz"></div>'),JE=Ue('<li><!><span class="svelte-o627cz"><b class="svelte-o627cz"> </b><small class="svelte-o627cz"> </small></span><!></li>'),KE=Ue('<ul class="scroll svelte-o627cz"></ul>'),$E=Ue("<span> </span>"),QE=Ue("<!><!>",1),jE=Ue('<div><div class="fan svelte-o627cz"></div> <!> <div class="book air svelte-o627cz"><!> <!> <!> <!></div> <div class="deal air svelte-o627cz"><!> <!> <div class="svelte-o627cz"><!><!></div></div> <div class="esc svelte-o627cz"><!></div></div>');function eT(n,e){It(e,!0);const t=(V,Q=_s)=>{var G=VE(),J=oe(G),E=oe(J);{let N=Ee(()=>e.set.icon??"cards");If(E,{get icon(){return p(N)},get size(){return Q()}})}re(V,G)},i=10,r=[-4,-3,-2,-1,0,1,2,3,4];let s=tt([]),a=tt(vi([])),o=vi([]),l=tt(void 0),c=tt(!1),u=null;const f=Ee(ai),h=Ee(nr),d=Ee(()=>p(s).length>5?Math.ceil(p(s).length/2):Math.max(1,p(s).length)),g=Ee(()=>p(s).length>5?158:p(s).length>3?206:252);async function x({results:V,run:Q,sound:G}){u={run:Q,sound:G},Ie(c,!1),Ie(a,[],!0);const J=new Set([...V].sort((N,W)=>Xr(W)-Xr(N)).slice(0,i));Ie(s,V.filter(N=>J.has(N))),await Qi();const E=p(l).getBoundingClientRect();await Promise.all(o.slice(0,p(s).length).map((N,W)=>{const ie=N.getBoundingClientRect(),Z=E.left+E.width/2-ie.left-ie.width/2,ge=E.top+E.height/2-ie.top-ie.height/2;return Q.move(N,[{transform:`translate(${Z}px, ${ge}px) rotate(${(W-p(s).length/2)*9}deg) scale(0.8)`,opacity:0},{opacity:1,offset:.15},{transform:"translate(0px, 0px) rotate(0deg) scale(1)",opacity:1}],{duration:640,delay:W*90})})),Ie(c,!0),pe.holding=!0,await Q.hold(),pe.holding=!1,Ie(c,!1);for(let N=0;N<p(s).length;N++)p(a)[N]||(p(a)[N]=!0,G("flip"),await Q.wait(110));await Q.wait(520)}function m(){Ie(s,[]),Ie(a,[],!0)}function v(V){!p(c)||p(a)[V]||(p(a)[V]=!0,u.sound("flip"),p(s).every((Q,G)=>p(a)[G])&&u.run.release())}function M(V){const Q=V.currentTarget.getBoundingClientRect();V.currentTarget.style.setProperty("--ry",`${((V.clientX-Q.left)/Q.width-.5)*22}deg`),V.currentTarget.style.setProperty("--rx",`${((V.clientY-Q.top)/Q.height-.5)*-18}deg`)}function w(V){V.currentTarget.style.setProperty("--ry","0deg"),V.currentTarget.style.setProperty("--rx","0deg")}var S={play:x,reset:m},R=jE();let T;var _=oe(R);mt(_,20,()=>r,V=>V,(V,Q)=>{var G=WE(),J=oe(G);t(J,()=>44),$e(()=>Et(G,`--i:${Q??""}`)),re(V,G)}),Xt(_,V=>Ie(l,V),()=>p(l));var b=X(_,2);{var F=V=>{var Q=YE();mt(Q,21,()=>p(s),jt,(G,J,E)=>{const N=Ee(()=>Yr(p(J)));var W=qE();let ie;var Z=oe(W);let ge;var te=X(Z,2),_e=oe(te),le=oe(_e);t(le,()=>p(g)*.2);var se=X(_e,2),L=oe(se);{var Fe=Pe=>{var Ce=XE(),Me=X(Lt(Ce),2);{let Te=Ee(()=>p(g)*.56);Jn(Me,{get prize(){return p(J).prize},get size(){return p(Te)}})}var We=X(Me,2),Le=st(We,!0),Xe=X(We);let P;var y=st(Xe,!0),ee=X(Xe),Re=st(ee,!0);$e(()=>{it(Le,p(N).title),P=ot(Xe,1,"svelte-o627cz",null,P,{money:p(J).prize.kind==="account"}),it(y,p(N).amount),it(Re,p(N).rank)}),re(Pe,Ce)};at(L,Pe=>{p(a)[E]&&Pe(Fe)})}Xt(W,(Pe,Ce)=>o[Ce]=Pe,Pe=>o?.[Pe],()=>[E]),$e((Pe,Ce,Me)=>{ie=ot(W,1,"place svelte-o627cz",null,ie,{open:p(a)[E],ready:p(c)}),Et(W,`--tone:${Pe??""}`),Yt(W,"aria-label",Ce),ge=ot(Z,1,"halo svelte-o627cz",null,ge,{big:Me})},[()=>_n(p(J).prize),()=>p(a)[E]?p(J).prize.label:ut("flip_one"),()=>qr(p(J).prize)]),gn("click",W,()=>v(E)),gn("pointermove",W,M),Vn("pointerleave",W,w),re(G,W)}),$e(()=>Et(Q,`--cols:${p(d)??""}`)),re(V,Q)};at(b,V=>{p(s).length>0&&V(F)})}var C=X(b,2),I=oe(C);ci(I,{get set(){return e.set}});var U=X(I,2);fi(U,{});var D=X(U,2);{var O=V=>{var Q=ZE();mt(Q,21,()=>p(h),jt,(G,J)=>{Kn(G,{get row(){return p(J)},size:92})}),ln(Q,G=>Zr?.(G)),re(V,Q)},k=Ee(()=>ya()&&pe.results.length>i),ne=V=>{var Q=KE();mt(Q,21,()=>p(f),G=>G.id,(G,J)=>{var E=JE();let N;var W=oe(E);Jn(W,{get prize(){return p(J).prize},size:40});var ie=X(W),Z=oe(ie),ge=st(Z),te=X(Z),_e=st(te,!0),le=X(ie);wa(le,{get g(){return p(J)}}),$e(se=>{Et(E,`--own:${p(J).tone??""}`),N=ot(E,1,"svelte-o627cz",null,N,{gone:p(J).gone}),it(ge,`${p(J).prize.label??""} ${p(J).amount??""}`),it(_e,se)},[()=>p(J).gone?p(J).note:[p(J).note,p(J).chance].filter(Boolean).join(" ")]),re(G,E)}),ln(Q,G=>Zr?.(G)),re(V,Q)},H=Ee(()=>!Cn());at(D,V=>{p(k)?V(O):p(H)&&V(ne,1)})}var fe=X(D,2);Ti(fe,{});var $=X(C,2),ae=oe($);ui(ae,{});var we=X(ae,2);{var ce=V=>{var Q=$E(),G=st(Q,!0);$e(J=>it(G,J),[()=>ut("flip_one")]),re(V,Q)};at(we,V=>{p(c)&&V(ce)})}var ve=X(we,2),q=oe(ve);{var ue=V=>{var Q=QE(),G=Lt(Q);wi(G,{});var J=X(G);Ei(J,{}),re(V,Q)},de=Ee(()=>!Sn());at(q,V=>{p(de)&&V(ue)})}var Se=X(q);li(Se,{size:54,wide:230});var B=X($,2),j=oe(B);return oi(j,{}),$e(()=>{T=ot(R,1,"cards svelte-o627cz",null,T,{dealt:p(s).length>0}),Et(R,`--size:${p(g)??""}`)}),re(n,R),Nt(S)}si(["click","pointermove"]);var tT=Ue('<button type="button"><span class="beam svelte-1rivhm3"></span> <span class="art svelte-1rivhm3"><!></span> <span class="words air svelte-1rivhm3"><small class="svelte-1rivhm3"> </small> <b class="svelte-1rivhm3"> </b> <span class="svelte-1rivhm3"> </span></span> <span class="tick svelte-1rivhm3"><!></span></button>'),nT=Ue("<span><!></span>"),iT=Ue('<div class="extra svelte-1rivhm3"></div>'),rT=Ue('<b class="svelte-1rivhm3"> </b>'),sT=Ue('<div><div class="columns svelte-1rivhm3"></div> <div class="top air svelte-1rivhm3"><!><!><!><!></div> <!> <div class="low air svelte-1rivhm3"><!><!></div></div>');function aT(n,e){It(e,!0);const t=Ee(Hr),i=Ee(()=>new Map(ai().map(I=>[I.id,I]))),r=Ee(()=>Sn()||Bn()),s=Ee(()=>pe.picks.map(I=>e.set.prizes[I-1]?.id)),a=Ee(()=>Bn()?fo(pe.results.filter(I=>!p(s).includes(I.top))):[]),o=I=>Bn()?fo(pe.results.filter(U=>U.top===I))[0]:null;function l(I){Sn()||(Bn()&&(pe.phase="rest"),pe.picks.includes(I)?pe.picks=pe.picks.filter(U=>U!==I):pe.picks=e.set.pick===1?[I]:pe.picks.length<e.set.pick?[...pe.picks,I]:pe.picks)}async function c({run:I,sound:U}){U("flip"),await I.wait(700)}var u={play:c},f=sT();let h;var d=oe(f);mt(d,23,()=>e.set.prizes,I=>I.id,(I,U,D)=>{const O=Ee(()=>pe.picks.includes(p(D)+1)),k=Ee(()=>p(i).get(p(U).id)),ne=Ee(()=>p(O)?o(p(U).id):null),H=Ee(()=>p(ne)?Yr(p(ne)):null);var fe=tT();let $;var ae=X(oe(fe),2),we=oe(ae);{let G=Ee(()=>p(ne)?.prize??p(U)),J=Ee(()=>e.set.prizes.length>5?170:280);Jn(we,{get prize(){return p(G)},get size(){return p(J)}})}var ce=X(ae,2),ve=oe(ce),q=st(ve,!0),ue=X(ve,2),de=st(ue,!0),Se=X(ue,2),B=st(Se,!0),j=X(ce,2),V=oe(j);{var Q=G=>{yr(G,{name:"check",size:20})};at(V,G=>{p(O)&&G(Q)})}$e((G,J,E)=>{$=ot(fe,1,"column svelte-1rivhm3",null,$,{on:p(O)}),fe.disabled=G,Yt(fe,"aria-pressed",p(O)),Et(fe,`--own:${J??""};--i:${p(D)??""}`),it(q,p(k)?.note),it(de,p(H)?.title??p(U).label),it(B,E)},[()=>!p(t).has(p(U).id)&&!p(O),()=>_n(p(U)),()=>p(H)?p(H).amount:Sa(p(U),p(U).count,p(U).most)||(p(U).ammo?zn(ut("rounds"),p(U).ammo):"")]),gn("click",fe,()=>l(p(D)+1)),re(I,fe)}),ln(d,I=>Ss?.(I));var g=X(d,2),x=oe(g);ci(x,{get set(){return e.set}});var m=X(x);fi(m,{});var v=X(m);wi(v,{});var M=X(v);oi(M,{});var w=X(g,2);{var S=I=>{var U=iT();mt(U,21,()=>p(a),jt,(D,O,k)=>{var ne=nT(),H=oe(ne);Kn(H,{get row(){return p(O)},size:112}),ji(1,ne,()=>Ms,()=>({delay:k*30})),re(D,ne)}),re(I,U)};at(w,I=>{p(a).length>0&&I(S)})}var R=X(w,2),T=oe(R);ui(T,{});var _=X(T);{var b=I=>{li(I,{size:60,wide:280})},F=Ee(()=>pe.picks.length>0||!Ol()),C=I=>{var U=rT(),D=st(U,!0);$e(O=>it(D,O),[()=>Ol()]),re(I,U)};at(_,I=>{p(F)?I(b):I(C,-1)})}return $e(()=>{h=ot(f,1,"choose svelte-1rivhm3",null,h,{some:pe.picks.length>0,locked:p(r)}),Et(f,`--n:${e.set.prizes.length??""}`)}),re(n,f),Nt(u)}si(["click"]);var oT=Ue('<button type="button"><b class="svelte-1qkvodv"> </b><small class="svelte-1qkvodv"> </small></button>'),lT=Ue("<span><!></span>"),cT=Ue('<div><canvas class="depth"></canvas> <!> <div class="name air svelte-1qkvodv"><!><!></div> <div class="row svelte-1qkvodv"><!></div> <div class="foot air svelte-1qkvodv"><!><!><!><!></div> <div class="say air svelte-1qkvodv"><!></div> <div class="esc svelte-1qkvodv"><!></div></div>');function uT(n,e){It(e,!0);const t=la(.45,0,.55,1),i=1.75;let r=tt(void 0),s=tt("heads"),a=tt(null),o,l,c,u,f,h,d=0,g=1;const x=Ee(()=>ai().filter(B=>B.prize.kind!=="nothing")),m=Ee(nr);function v(B){const j=document.createElement("canvas");j.width=j.height=512;const V=j.getContext("2d");V.fillStyle="#666",V.fillRect(0,0,512,512),V.translate(256,256),V.strokeStyle=V.fillStyle="#fff",V.lineWidth=12,V.beginPath(),V.arc(0,0,226,0,Math.PI*2),V.stroke();for(let G=0;G<60;G++)V.save(),V.rotate(G*Math.PI/30),V.fillRect(-2.5,-212,5,G%5?10:24),V.restore();if(B==="heads"){V.beginPath(),V.moveTo(-104,74);for(const[G,J]of[[-124,-66],[-58,-6],[0,-112],[58,-6],[124,-66],[104,74]])V.lineTo(G,J);V.closePath(),V.fill(),V.fillRect(-104,92,208,22);for(const[G,J]of[[-124,-84],[0,-132],[124,-84]])V.beginPath(),V.arc(G,J,15,0,Math.PI*2),V.fill()}else{for(const G of[-1,1])for(let J=0;J<5;J++)V.beginPath(),V.moveTo(G*8,-40+J*26),V.quadraticCurveTo(G*(100-J*6),-66+J*20,G*(156-J*24),-124+J*46),V.quadraticCurveTo(G*(110-J*10),-20+J*26,G*8,-18+J*26),V.fill();V.beginPath(),V.moveTo(0,-118),V.lineTo(24,-70),V.lineTo(12,120),V.lineTo(-12,120),V.lineTo(-24,-70),V.fill()}const Q=new Zf(j);return Q.center.set(.5,.5),Q.anisotropy=8,Q}xa(()=>{const B=ac(p(r),{fov:30,at:[0,1.5,13.5],look:[0,1.12,0],bright:1.1}),{scene:j}=B;h=xr(getComputedStyle(p(r)).getPropertyValue("--accent")||"#0aaffb");const V=new ma("#ffffff",3);V.position.set(3,5,7);const Q=new ma(h,5);Q.position.set(-6,2,-3),j.add(V,Q),u=wo(h,9,.34),u.position.set(0,i,-1.6),j.add(u),l=Hn(j,[0,i,0]);const G=An("#6f7e9c",{rough:.24,metal:1}),J=An("#1a2232",{rough:.4,metal:.8});c=new vs({color:h,toneMapped:!1});const E=ct(l,new Tn(1.5,1.5,.24,96,1,!0),J);E.rotation.x=Math.PI/2,ct(l,new So(1.5,.018,8,96),c);for(const N of[1,-1]){ct(l,new So(1.46,.06,14,96),G,[0,0,N*.12]);const W=v(N>0?"heads":"tails"),ie=ct(l,new Jf(1.45,96),An("#8c9cbb",{rough:.3,metal:1,map:W,bumpMap:W,bumpScale:7}),[0,0,N*.12]);N<0&&ie.rotation.set(Math.PI,0,0)}return f=ct(j,new ic(.95,1,80),new vs({...Ts,color:h,opacity:0,side:ti}),[0,i,-.3]),B.each((N,W)=>{l.rotation.y=Math.sin(W*.8)*.42*g,l.position.y+=(i+Math.sin(W*1.4)*.06-l.position.y)*g*Math.min(1,N*6)}),o=B,()=>B.drop()});const M=B=>B==="heads"?0:Math.PI;async function w(B){if(Sn()||p(s)===B)return;Ie(a,null),Ie(s,B,!0);const j=d,V=Math.ceil((j-M(B))/(Math.PI*2))*Math.PI*2+M(B),Q=performance.now(),G=J=>{if(Sn()||p(s)!==B)return;const E=Math.min(1,(J-Q)/520);l.rotation.x=d=Wt(j,V,t(E)),E<1&&requestAnimationFrame(G)};requestAnimationFrame(G)}async function S({row:B,run:j,sound:V}){Ie(a,null);const Q=B.prize.kind!=="nothing",G=Q===(p(s)==="heads")?"heads":"tails",J=xr(_n(B.prize)),E=qr(B.prize),{eye:N,aim:W,shake:ie}=o,Z=d%(Math.PI*2),ge=Math.PI*2*(E?11:8)+M(G);g=0,c.color.copy(h),u.material.color.copy(h),l.scale.setScalar(1),await j.tween(te=>l.position.y=i-te*.4,{duration:260,ease:t}),V("flip"),o.burst(h,{from:[0,i-1,0],count:60,speed:3,up:2.4,size:.1,life:.9}),await j.tween(te=>{const _e=4*te*(1-te);l.position.y=i-.4*(1-te)+_e*2.8,l.position.z=_e*1.6,l.rotation.x=d=Wt(Z,ge,te),l.rotation.y=Math.sin(te*Math.PI)*.35,W.y=1.12+_e*1.9,N.z=13.5+_e*2,u.material.opacity=.34*(1-_e*.7)},{duration:E?2100:1600,ease:te=>te}),V("tick"),d=M(G),l.rotation.x=d,Ie(a,G,!0),Q&&(c.color.copy(J),u.material.color.copy(J),f.material.color.copy(J),o.burst(J,{from:[0,i,.4],count:E?320:130,speed:E?6:4,up:E?5:3.4,size:E?.19:.13,life:1.6}),j.tween(te=>{f.scale.setScalar(1.5+te*4),f.material.opacity=(1-te)*.9},{duration:800})),j.tween(te=>ie.size=(E?.12:.05)*(1-te),{duration:420}),await j.tween(te=>{const _e=Math.sin(te*Math.PI)*.16;l.scale.setScalar(1+_e),l.rotation.x=d+Math.sin(te*Math.PI*3)*(1-te)*.2,u.material.opacity=Q?Wt(1,.55,te):Wt(.1,.2,te)},{duration:620,ease:t}),g=.4,await j.wait(Q?260:420)}function R(){Ie(a,null),g=1,c.color.copy(h),u.material.color.copy(h),u.material.opacity=.34}var T={play:S,reset:R},_=cT();let b;var F=oe(_);Xt(F,B=>Ie(r,B),()=>p(r));var C=X(F,2);mt(C,16,()=>["heads","tails"],B=>B,(B,j)=>{var V=oT();let Q;var G=oe(V),J=st(G,!0),E=X(G),N=st(E,!0);$e((W,ie,Z)=>{Q=ot(V,1,`call ${j??""}`,"svelte-1qkvodv",Q,{on:p(s)===j,hit:p(a)===j}),V.disabled=W,Yt(V,"aria-pressed",p(s)===j),it(J,ie),it(N,Z)},[()=>Sn(),()=>ut(j),()=>p(s)===j?ut("call"):""]),gn("click",V,()=>w(j)),re(B,V)});var I=X(C,2),U=oe(I);ci(U,{get set(){return e.set},center:!0});var D=X(U);fi(D,{});var O=X(I,2),k=oe(O);{var ne=B=>{var j=en(),V=Lt(j);mt(V,17,()=>p(m),jt,(Q,G)=>{var J=lT(),E=oe(J);Kn(E,{get row(){return p(G)},size:132}),ji(1,J,()=>Nf),re(Q,J)}),re(B,j)},H=B=>{var j=en(),V=Lt(j);mt(V,17,()=>p(x),Q=>Q.id,(Q,G)=>{{let J=Ee(()=>p(G).gone||!p(G).chance?p(G).note:"");br(Q,{get prize(){return p(G).prize},size:132,get amount(){return p(G).amount},get corner(){return p(G).chance},get note(){return p(J)},get gone(){return p(G).gone},get lock(){return p(G)}})}}),re(B,j)},fe=Ee(()=>!Cn());at(k,B=>{p(m).length>0?B(ne):p(fe)&&B(H,1)})}ln(O,B=>Ss?.(B));var $=X(O,2),ae=oe($);Ti(ae,{});var we=X(ae);wi(we,{});var ce=X(we);Ei(ce,{});var ve=X(ce);li(ve,{size:58,wide:240});var q=X($,2),ue=oe(q);ui(ue,{});var de=X(q,2),Se=oe(de);return oi(Se,{}),$e(()=>b=ot(_,1,"coin svelte-1qkvodv",null,b,{done:p(a)})),re(n,_),Nt(T)}si(["click"]);const Yd=(n,e=_s)=>{{let t=Ee(()=>e().gone||!e().chance?e().note:"");br(n,{get prize(){return e().prize},size:138,get amount(){return e().amount},get corner(){return e().chance},get note(){return p(t)},get gone(){return e().gone},get lock(){return e()}})}};var fT=Ue('<div class="pinned"><!></div>'),hT=Ue('<div class="side left scroll svelte-ky4l85"></div> <div class="side right scroll svelte-ky4l85"></div>',1),dT=Ue("<span><!></span>"),pT=Ue('<div class="rest svelte-ky4l85"></div>'),mT=Ue('<div><canvas class="depth"></canvas> <!> <!> <div class="name air svelte-ky4l85"><!><!></div> <!> <div class="foot air svelte-ky4l85"><div class="svelte-ky4l85"><!><!></div> <!> <div class="svelte-ky4l85"><!><!></div></div> <div class="esc svelte-ky4l85"><!></div></div>');function vT(n,e){It(e,!0);const t=8,i=2,r=5.2,s=la(.45,0,.55,1),a=la(.6,0,.2,1);let o=tt(void 0),l=tt(null),c=tt([]),u=tt([]);const f=Ee(ai),h=Ee(()=>Math.ceil(p(f).length/2));let d,g,x,m,v,M,w,S,R,T,_=0,b=0;function F(){const le=document.createElement("canvas");le.width=le.height=512;const se=le.getContext("2d");se.fillStyle="#808080",se.fillRect(0,0,512,512),se.translate(256,256),se.strokeStyle="#fff",se.lineWidth=9;for(const L of[236,206,96])se.beginPath(),se.arc(0,0,L,0,Math.PI*2),se.stroke();for(let L=0;L<24;L++)se.save(),se.rotate(L*Math.PI/12),se.beginPath(),se.moveTo(-11,-196),se.lineTo(0,-132),se.lineTo(11,-196),se.stroke(),se.restore();for(let L=0;L<8;L++)se.save(),se.rotate(L*Math.PI/4),se.beginPath(),se.moveTo(0,-20),se.bezierCurveTo(44,-52,30,-84,0,-96),se.bezierCurveTo(-30,-84,-44,-52,0,-20),se.stroke(),se.restore();return new Zf(le)}xa(()=>{const le=ac(p(o),{fov:34,at:[0,2.2,14.8],look:[0,2.05,0],bright:.95}),{scene:se}=le;se.environmentIntensity=.46,S=xr(getComputedStyle(p(o)).getPropertyValue("--accent")||"#0aaffb"),T=new vs({color:S,toneMapped:!1});const L=An("#1c2436",{rough:.42,metal:.5}),Fe=An("#0c1019",{rough:.5,metal:.4}),Pe=An("#141a28",{rough:.7,metal:.3}),Ce=An("#5f6e8c",{rough:.28,metal:1}),Me=new U1("#dfeaff",230,26,.62,.8);Me.position.set(0,8.5,9),Me.target.position.set(0,2.2,0),se.add(Me,Me.target);for(const P of[-1,1]){ct(se,new fn(.74,r+1.1,.78,3,.05),L,[P*(i+.4),r/2+.05,0]),ct(se,new fn(1.02,.4,1.1,3,.05),Ce,[P*(i+.4),-.2,0]),ct(se,new Fn(.07,r-.5,.03),T,[P*(i+.4),r/2-.05,.4]);const y=wo(S,1.5,.5);y.position.set(P*(i+.4),r-.1,.5),se.add(y)}ct(se,new Fn(i*2+.2,.16,.9),Pe,[0,-.24,0]),ct(se,new fn(i*2+2.6,.62,.9,3,.06),L,[0,r+.34,.2]),ct(se,new fn(i*2+2.8,.1,1,2,.03),Ce,[0,r+.02,.2]),ct(se,new fn(i*2+3.2,.12,1.1,2,.03),Ce,[0,r+.68,.2]);const We=new ia(.075,18,12);d=[-1,1].map(P=>{const y=Hn(se,[P*i,0,0]),ee=-P;ct(y,new Fn(i-.012,r,.24),L,[ee*i/2,r/2-.1,0]);for(const Oe of[.09,i-.07])ct(y,new Fn(.11,r,.32),Ce,[ee*Oe,r/2-.1,0]);for(const Oe of[.02,1.35,r-1.55,r-.24])ct(y,new Fn(i,.12,.31),Ce,[ee*i/2,Oe,0]);ct(y,new Fn(i-.42,.9,.28),Fe,[ee*i/2,.69,0]),ct(y,new Fn(i-.42,.92,.28),Fe,[ee*i/2,r-.9,0]);const Re=new Gm(We,Ce,30),Te=new Ft;let ze=0;for(const Oe of[.42,.95,r-1.18,r-.62])for(let ye=0;ye<5;ye++)Re.setMatrixAt(ze++,Te.makeTranslation(ee*(.36+ye*.32),Oe,.15));for(let Oe=0;Oe<10;Oe++)Re.setMatrixAt(ze++,Te.makeTranslation(ee*(.36+Oe%2*.3),1.72+Math.floor(Oe/2)*.42,.13));return y.add(Re),y});const Le=F();g=Hn(se,[0,r/2+.02,.24]);const Xe=An("#7788a8",{rough:.28,metal:1,bumpMap:Le,bumpScale:5});return x=[0,1].map(P=>{const y=new Tn(1.02,1.08,.16,48,1,!1,P*Math.PI,Math.PI);return y.rotateX(Math.PI/2),ct(g,y,Xe)}),m=ct(se,new gs(.5,r),new Fi({...Ts,uniforms:{tone:{value:S.clone()},power:{value:0}},vertexShader:"varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:"varying vec2 p; uniform vec3 tone; uniform float power; void main(){ float x = abs(p.x - 0.5) * 2.0; float y = smoothstep(0.0, 0.08, p.y) * smoothstep(1.0, 0.92, p.y); gl_FragColor = vec4(mix(tone, vec3(1.0), pow(1.0 - x, 12.0)), power * y * pow(1.0 - x, 3.0)); }"}),[0,r/2-.1,.42]),v=ct(se,new gs(i*2,r),new Fi({fog:!1,uniforms:{tone:{value:S.clone()},power:{value:0},time:{value:0}},vertexShader:"varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:`varying vec2 p; uniform vec3 tone; uniform float power; uniform float time;
        void main(){ vec2 c = (p - vec2(0.5, 0.46)) * vec2(1.0, 1.3); float r = length(c); float a = atan(c.y, c.x);
        float rays = 0.72 + 0.28 * sin(a * 14.0 + time * 0.6) * sin(a * 5.0 - time * 0.4);
        vec3 hot = mix(tone * 0.55, vec3(1.0, 0.98, 0.93), smoothstep(0.5, 0.02, r));
        gl_FragColor = vec4(hot * rays * power, 1.0); }`}),[0,r/2-.1,-.22]),M=wo(S,11,0),M.position.set(0,r/2,.2),w=new nv(S,0,18,1.4),w.position.set(0,2.4,1),R=ct(se,new gs(6.4,8),new Fi({...Ts,uniforms:{tone:{value:S.clone()},power:{value:0}},vertexShader:"varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:"varying vec2 p; uniform vec3 tone; uniform float power; void main(){ float w = 0.24 + (1.0 - p.y) * 0.26; float x = smoothstep(w, w * 0.35, abs(p.x - 0.5)); gl_FragColor = vec4(tone, power * x * pow(p.y, 1.6)); }"}),[0,-.09,4],[-Math.PI/2,0,0]),se.add(M,w),le.each((P,y)=>v.material.uniforms.time.value=y),Ie(l,le),()=>le.drop()});function C(le){T.color.copy(le);for(const se of[m,v,R])se.material.uniforms.tone.value.copy(le);M.material.color.copy(le),w.color.copy(le)}function I(le){_=le,d[0].rotation.y=-le*1.86,d[1].rotation.y=le*1.86}function U(le){v.material.uniforms.power.value=le,R.material.uniforms.power.value=le*.55,M.material.opacity=le*.62,w.intensity=le*34}function D(){for(const le of x)g.add(le),le.position.set(0,0,0),le.rotation.set(0,0,0);g.rotation.z=b=0}async function O(le){if(_===0)return;const se=v.material.uniforms.power.value;await le.tween(L=>{I(Wt(1,0,L)),U(se*(1-L));for(const Fe of p(c))Fe.object.scale.setScalar(Math.max(.001,Fe.size*(1-Math.min(1,L*2.4))))},{duration:620,ease:s}),Ie(c,[]),Ie(u,[]),D()}function k(le){const se=le>5?1.4:1.9;return Array.from({length:le},(L,Fe)=>{const Pe=Fe-(le-1)/2;return[Pe*se,2.55-Math.abs(Pe)*.09,3.4-Math.abs(Pe)*.22]})}async function ne({results:le,run:se,sound:L}){await O(se);const Fe=Fl(le),Pe=xr(_n(Fe.prize)).lerp(S,Fe.prize.kind==="nothing"||(Fe.prize.rarity??1)<2?.8:.1),Ce=qr(Fe.prize),{eye:Me,shake:We}=p(l);C(S);for(let y=0;y<2;y++){L("tick");const ee=b;await se.tween(Re=>g.rotation.z=b=Wt(ee,(y+1)*(Math.PI/2),Re),{duration:620,ease:a}),p(l).burst(S,{from:[0,r/2,.5],count:18,speed:1.6,up:1.4,size:.06,life:.7})}C(Pe);for(const y of x){const ee=new $r().setFromObject(y).getCenter(new K).x<0?0:1;d[ee].attach(y)}L("flip"),se.tween(y=>Me.z=Wt(14.8,12.6,y),{duration:1500,ease:s}),await se.tween(y=>{m.material.uniforms.power.value=y*1.5,m.scale.x=1+y*2,I(y*.018),We.size=y*(Ce?.05:.025)},{duration:Ce?900:520,ease:s});const Le=fo(le);Ie(u,Le.slice(t));const Xe=k(Math.min(t,Le.length));Ie(c,Le.slice(0,t).map((y,ee)=>{const Re=new cn;return Re.position.set(0,2.3,-.1),Re.scale.setScalar(.001),{id:ee,object:Re,seat:Xe[ee],size:Xe.length>5?.72:Xe.length===1?1.3:.96,row:y}})),await Qi();const P=se.tween(y=>{I(Wt(.018,1,y)),U(y*(Ce?1.5:1.15)),m.material.uniforms.power.value=1.5*Math.max(0,1-y*3),We.size=(Ce?.07:.03)*(1-y)},{duration:1500,ease:a});await se.wait(560),p(l).burst(Pe,{from:[0,2.2,0],count:Ce?380:200,speed:4,up:2.6,fall:1.4,size:Ce?.14:.1,life:2.4}),L("tick"),se.tween(y=>Me.z=Wt(12.6,14.8,y),{duration:1100}),await Promise.all([P,...p(c).map((y,ee)=>se.tween(Re=>{const[Te,ze,Oe]=y.seat;y.object.position.set(Te*Re,Wt(2.1,ze,Re)+Math.sin(Re*Math.PI)*.35,Wt(-.1,Oe,Re)),y.object.scale.setScalar(Math.max(.001,y.size*Math.min(1,Re*1.05)))},{duration:1e3,delay:ee*120,ease:tc}))]),await se.wait(200)}function H(){I(0),U(0),m.material.uniforms.power.value=0,Ie(c,[]),Ie(u,[]),D(),C(S)}var fe={play:ne,reset:H},$=mT();let ae;var we=oe($);Xt(we,le=>Ie(o,le),()=>p(o));var ce=X(we,2);{var ve=le=>{var se=en(),L=Lt(se);mt(L,17,()=>p(c),Fe=>Fe.id,(Fe,Pe)=>{var Ce=fT(),Me=oe(Ce);Kn(Me,{get row(){return p(Pe).row},size:196,tall:1.14}),ln(Ce,(We,Le)=>p(l).pin?.(We,Le),()=>({object:p(Pe).object})),re(Fe,Ce)}),re(le,se)};at(ce,le=>{p(l)&&le(ve)})}var q=X(ce,2);{var ue=le=>{var se=hT(),L=Lt(se);mt(L,21,()=>p(f).slice(0,p(h)),Pe=>Pe.id,(Pe,Ce)=>{Yd(Pe,()=>p(Ce))}),ln(L,Pe=>Zr?.(Pe));var Fe=X(L,2);mt(Fe,21,()=>p(f).slice(p(h)),Pe=>Pe.id,(Pe,Ce)=>{Yd(Pe,()=>p(Ce))}),ln(Fe,Pe=>Zr?.(Pe)),re(le,se)},de=Ee(()=>!Cn());at(q,le=>{p(de)&&le(ue)})}var Se=X(q,2),B=oe(Se);ci(B,{get set(){return e.set}});var j=X(B);fi(j,{});var V=X(Se,2);{var Q=le=>{var se=pT();mt(se,21,()=>p(u),jt,(L,Fe,Pe)=>{var Ce=dT(),Me=oe(Ce);Kn(Me,{get row(){return p(Fe)},size:92}),ji(1,Ce,()=>Ms,()=>({delay:Pe*30})),re(L,Ce)}),re(le,se)};at(V,le=>{p(u).length>0&&le(Q)})}var G=X(V,2),J=oe(G),E=oe(J);wi(E,{});var N=X(E);Ei(N,{});var W=X(J,2);li(W,{size:62,wide:300});var ie=X(W,2),Z=oe(ie);Ti(Z,{});var ge=X(Z);ui(ge,{});var te=X(G,2),_e=oe(te);return oi(_e,{}),$e(()=>ae=ot($,1,"gate svelte-ky4l85",null,ae,{won:p(c).length>0})),re(n,$),Nt(fe)}var gT=Ue("<div><!></div>"),_T=Ue("<span><!></span>"),xT=Ue('<div class="rest svelte-18o5rkb"></div>'),MT=Ue('<div class="line scroll svelte-18o5rkb"></div>'),ST=Ue('<div><canvas class="depth"></canvas> <!> <!> <div class="name air svelte-18o5rkb"><!><!><!></div> <!> <div class="pay air svelte-18o5rkb"><!><!></div> <div class="deal air svelte-18o5rkb"><!><!></div> <div class="esc svelte-18o5rkb"><!></div></div>');function yT(n,e){It(e,!0);const t=10,i=1.2,r=i*Math.cos(Math.PI/6),s=la(.45,0,.55,1);let a=tt(void 0),o=tt([]),l=tt([]),c=tt(null),u=tt(!1);const f=Ee(ai);let h,d,g,x,m,v,M,w,S,R=1,T=0;xa(()=>{const W=ac(p(a),{fov:28,at:[0,2.7,10.5],look:[0,1.05,0],bright:1.05}),{scene:ie}=W;S=xr(getComputedStyle(p(a)).getPropertyValue("--accent")||"#0aaffb");const Z=An("#273147",{rough:.36,metal:.55}),ge=An("#0b0f18",{rough:.42,metal:.7}),te=An("#6d7c99",{rough:.24,metal:1});M=new vs({color:S,toneMapped:!1});const _e=new ma("#ffffff",2.4);_e.position.set(4,7,6);const le=new ma(S,3);le.position.set(-5,3,-5),ie.add(_e,le),h=Hn(ie,[0,.35,0]),d=Hn(h),ct(d,new Tn(i,i*.86,1.2,6),ge,[0,0,0]),ct(d,new Tn(i*1.045,i*1.045,.05,6),M,[0,.42,0]),ct(d,new Tn(i*.95,i*.95,.05,6),M,[0,-.44,0]),ct(d,new Tn(i*.93,i*.78,.14,6),te,[0,-.66,0]),ct(d,new Tn(i*1.1,i*1.06,.17,6),Z,[0,.55,0]),g=ct(d,new Tn(i*.94,i*.94,.02,6),new vs({color:S,toneMapped:!1}),[0,.642,0]),w=[];for(let se=0;se<6;se++){const L=Hn(d,[0,0,0],[0,(se+.5)*Math.PI/3,0]),Fe=Hn(L,[0,-.02,r*.955],[.12,0,0]);ct(Fe,new fn(.86,.62,.14,3,.05),Z,[0,0,.02]),ct(Fe,new fn(.42,.1,.06,2,.02),ge,[0,.13,.09]),ct(Fe,new Fn(.3,.028,.03),M,[0,.13,.115]),ct(Fe,new fn(.1,.1,.05,2,.02),te,[-.31,-.2,.08]),ct(Fe,new fn(.1,.1,.05,2,.02),te,[.31,-.2,.08]);const Pe=Hn(d,[0,0,0],[0,se*Math.PI/3,0]);ct(Pe,new fn(.2,1.22,.2,3,.05),te,[0,-.02,i*.955],[.13,0,0]),ct(Pe,new fn(.26,.34,.26,3,.07),Z,[0,-.52,i*.9],[.13,0,0]);const Ce=Hn(L,[0,.645,r*1.06]),Me=new af,We=i*.52;Me.moveTo(-We,.02),Me.lineTo(We,.02),Me.lineTo(.035,r*1.02),Me.lineTo(-.035,r*1.02);const Le=new Yl(Me,{depth:.13,bevelEnabled:!0,bevelSize:.028,bevelThickness:.03,bevelSegments:3});Le.rotateX(-Math.PI/2),ct(Ce,Le,Z,[0,.03,0]);const Xe=new af;Xe.moveTo(-We*.56,.16),Xe.lineTo(We*.56,.16),Xe.lineTo(0,r*.72);const P=new Yl(Xe,{depth:.03,bevelEnabled:!1});P.rotateX(-Math.PI/2),ct(Ce,P,se%2?ge:M,[0,.185,0]),w.push(Ce)}return m=wo(S,7,.4),m.position.set(0,.6,-1.4),ie.add(m),x=ct(ie,new Tn(2.6,i*.8,7,40,1,!0),new Fi({...Ts,side:ti,uniforms:{tone:{value:S.clone()},power:{value:0}},vertexShader:"varying float h; varying float edge; void main(){ h = uv.y; vec4 at = modelViewMatrix * vec4(position, 1.0); edge = abs(dot(normalize(normalMatrix * normal), normalize(-at.xyz))); gl_Position = projectionMatrix * at; }",fragmentShader:"varying float h; varying float edge; uniform vec3 tone; uniform float power; void main(){ gl_FragColor = vec4(tone, power * pow(1.0 - h, 1.8) * pow(edge, 2.2) * 0.8); }"}),[0,4.5,0]),v=ct(ie,new ic(.94,1,72),new vs({...Ts,color:S,opacity:0,side:ti}),[0,.9,0],[-Math.PI/2,0,0]),W.each((se,L)=>{h.rotation.y+=se*.32*R,h.position.y=.35+Math.sin(L*1.3)*.05*R,g.material.opacity=1}),Ie(c,W),()=>W.drop()});function _(W){for(const ie of[M,g.material,m.material,v.material])ie.color.copy(W);x.material.uniforms.tone.value.copy(W)}function b(W){T=W,w.forEach((ie,Z)=>ie.rotation.x=W*(2.05+Z%2*.16))}function F(W){const ie=W>5?[Math.ceil(W/2),Math.floor(W/2)]:[W],Z=ie[0]>4?1.36:1.62;return ie.flatMap((ge,te)=>Array.from({length:ge},(_e,le)=>[(le-(ge-1)/2)*Z,ie.length>1?2.75-te*1.55:2.05,2]))}async function C(W){if(T===0&&p(o).length===0)return;const ie=T;Ie(u,!1),await W.tween(Z=>{b(Wt(ie,0,Z)),h.position.y=Wt(-.55,.35,Z),x.material.uniforms.power.value*=1-Z;for(const ge of p(o))ge.object.scale.setScalar(Math.max(.001,ge.size*(1-Z)))},{duration:420}),Ie(o,[]),Ie(l,[]),_(S)}async function I({results:W,run:ie,sound:Z}){await C(ie);const ge=Fl(W),te=xr(_n(ge.prize)),_e=qr(ge.prize),{eye:le,shake:se}=p(c),L=_e?5:3;R=0,ie.tween(Ce=>le.z=Wt(10.5,8.6,Ce),{duration:L*330,ease:s});for(let Ce=0;Ce<L;Ce++){const Me=(Ce+1)/L;Z("tick"),await ie.tween(We=>{const Le=Math.sin(We*Math.PI*4)*(1-We);h.rotation.z=Le*.1*Me,h.rotation.x=Math.cos(We*Math.PI*5)*(1-We)*.05*Me,h.position.y=.35+Math.sin(We*Math.PI)*.22*Me,b(Math.abs(Le)*.07*Me),m.material.opacity=.4+Me*.35,M.color.copy(S).lerp(te,Me*We)},{duration:330,ease:We=>We})}h.rotation.x=h.rotation.z=0,await ie.tween(Ce=>h.scale.set(1+Ce*.07,1-Ce*.17,1+Ce*.07),{duration:170,ease:s}),_(te),Z("flip");const Fe=fo(W);Ie(l,Fe.slice(t));const Pe=F(Math.min(t,Fe.length));Ie(o,Fe.slice(0,t).map((Ce,Me)=>{const We=new cn;return We.position.set(0,.9,0),We.scale.setScalar(.001),{id:Me,object:We,seat:Pe[Me],size:Pe.length>5?.86:1.1,row:Ce,tone:_n(Ce.prize),big:qr(Ce.prize)}})),await Qi(),p(c).burst(te,{from:[0,1,0],count:_e?340:170,speed:_e?6.5:4.5,up:_e?8:6,size:_e?.2:.15,life:1.7}),p(c).burst("#ffffff",{from:[0,1,0],count:60,speed:3,up:9,size:.1,life:1}),se.size=_e?.12:.06,ie.tween(Ce=>se.size=(_e?.12:.06)*(1-Ce),{duration:500}),ie.tween(Ce=>{v.scale.setScalar(1+Ce*7),v.material.opacity=(1-Ce)*.9},{duration:760}),ie.tween(Ce=>{h.scale.set(Wt(1.07,1,Ce),Wt(.83,1,Ce),Wt(1.07,1,Ce)),h.position.y=Wt(.35,-.55,Ce),le.z=Wt(8.6,10.5,Ce),m.material.opacity=Wt(1,.55,Ce),x.material.uniforms.power.value=Wt(_e?1.7:1.1,.5,Ce)},{duration:900}),ie.tween(b,{duration:460}),await Promise.all(p(o).map((Ce,Me)=>ie.tween(We=>{const[Le,Xe,P]=Ce.seat;Ce.object.position.set(Le*We,Wt(.9,Xe,We)+Math.sin(We*Math.PI)*1.5,P*We),Ce.object.scale.setScalar(Math.max(.001,Ce.size*Math.min(1,We*1.15)))},{duration:1050,delay:Me*95,ease:tc}))),Ie(u,!0),R=.35,await ie.wait(200)}function U(){b(0),Ie(u,!1),Ie(o,[]),Ie(l,[]),R=1,h.position.y=.35,x.material.uniforms.power.value=0,m.material.opacity=.4,_(S)}var D={play:I,reset:U},O=ST();let k;var ne=oe(O);Xt(ne,W=>Ie(a,W),()=>p(a));var H=X(ne,2);{var fe=W=>{var ie=en(),Z=Lt(ie);mt(Z,17,()=>p(o),ge=>ge.id,(ge,te)=>{var _e=gT();let le;var se=oe(_e);Kn(se,{get row(){return p(te).row},size:196,tall:1.14}),ln(_e,(L,Fe)=>p(c).pin?.(L,Fe),()=>({object:p(te).object})),$e(()=>{le=ot(_e,1,"pinned svelte-18o5rkb",null,le,{big:p(te).big,lit:p(u)}),Et(_e,`--own:${p(te).tone??""}`)}),re(ge,_e)}),re(W,ie)};at(H,W=>{p(c)&&W(fe)})}var $=X(H,2);{var ae=W=>{var ie=xT();mt(ie,21,()=>p(l),jt,(Z,ge,te)=>{var _e=_T(),le=oe(_e);Kn(le,{get row(){return p(ge)},size:92}),ji(1,_e,()=>Ms,()=>({delay:te*30})),re(Z,_e)}),re(W,ie)};at($,W=>{p(l).length>0&&W(ae)})}var we=X($,2),ce=oe(we);fi(ce,{});var ve=X(ce);ci(ve,{get set(){return e.set}});var q=X(ve);Ti(q,{});var ue=X(we,2);{var de=W=>{var ie=MT();mt(ie,21,()=>p(f),Z=>Z.id,(Z,ge)=>{{let te=Ee(()=>p(ge).gone||!p(ge).chance?p(ge).note:"");br(Z,{get prize(){return p(ge).prize},size:122,get amount(){return p(ge).amount},get corner(){return p(ge).chance},get note(){return p(te)},get gone(){return p(ge).gone},get lock(){return p(ge)}})}}),ln(ie,Z=>Zr?.(Z)),re(W,ie)},Se=Ee(()=>!Cn()&&p(o).length===0);at(ue,W=>{p(Se)&&W(de)})}var B=X(ue,2),j=oe(B);wi(j,{});var V=X(j);Ei(V,{});var Q=X(B,2),G=oe(Q);ui(G,{});var J=X(G);li(J,{size:62,wide:290});var E=X(Q,2),N=oe(E);return oi(N,{}),$e(()=>k=ot(O,1,"lootbox svelte-18o5rkb",null,k,{won:p(o).length>0})),re(n,O),Nt(D)}var bT=Ue("<div><!></div>"),Zd=Ue("<span><!></span>"),wT=Ue('<div><div class="top air svelte-4m175e"><!><!></div> <div class="esc svelte-4m175e"><!></div> <div class="band svelte-4m175e"><div class="track svelte-4m175e"></div> <span class="mark svelte-4m175e"></span></div> <div class="shelf svelte-4m175e"><!></div> <div class="deal air svelte-4m175e"><!><!><!><!></div> <div class="say air svelte-4m175e"><!></div></div>');function ET(n,e){It(e,!0);const t=8;let i=tt(void 0),r=tt(bi(()=>Lh(e.set.prizes,Hr(),ho(e.set.prizes,Hr()),{length:t,tail:t}).strip)),s=tt(t),a=tt(null);const o=Ee(ai),l=Ee(nr),c=$=>`translate3d(calc(${-$} * var(--step)), 0, 0)`;async function u({row:$,run:ae,sound:we}){Ie(a,null);const ce=p(r).slice(p(s)-t,p(s)+t+1),ve=Lh(e.set.prizes,Hr(),{...$.prize,count:$.count,most:void 0},{lead:ce,length:ce.length+40,tail:t});Ie(r,ve.strip),Ie(s,t),await Qi();const q=p(i).scrollWidth/p(r).length,ue=ve.at+(Math.random()-.5)*.7,de=am(we);await ae.move(p(i),[{transform:c(t)},{transform:c(ue)}],{duration:5600,easing:Df,onframe:Se=>de(Math.round(-om(Se).m41/q))}),await ae.move(p(i),[{transform:c(ue)},{transform:c(ve.at)}],{duration:300}),Ie(s,ve.at,!0),Ie(a,$),await ae.wait(250)}function f(){Ie(a,null)}var h={play:u,reset:f},d=wT();let g;var x=oe(d),m=oe(x);ci(m,{get set(){return e.set},center:!0});var v=X(m);fi(v,{});var M=X(x,2),w=oe(M);oi(w,{});var S=X(M,2),R=oe(S);Et(R,"--at:8"),mt(R,21,()=>p(r),jt,($,ae,we)=>{var ce=bT();let ve;var q=oe(ce);{let ue=Ee(()=>Sa(p(ae),p(ae).count,p(ae).most)),de=Ee(()=>Cn()&&!(p(a)&&we===p(s)));br(q,{get prize(){return p(ae)},size:184,tall:1.14,get amount(){return p(ue)},get hidden(){return p(de)},plain:!0})}$e(()=>ve=ot(ce,1,"card svelte-4m175e",null,ve,{on:p(a)&&we===p(s)})),re($,ce)}),Xt(R,$=>Ie(i,$),()=>p(i));var T=X(S,2),_=oe(T);{var b=$=>{var ae=en(),we=Lt(ae);mt(we,17,()=>p(l),jt,(ce,ve,q)=>{var ue=Zd(),de=oe(ue);Kn(de,{get row(){return p(ve)},size:108}),ji(1,ue,()=>Ms,()=>({delay:q*30})),re(ce,ue)}),re($,ae)},F=Ee(()=>ya()),C=$=>{var ae=en(),we=Lt(ae);mt(we,17,()=>p(o),ce=>ce.id,(ce,ve)=>{var q=Zd(),ue=oe(q);{let de=Ee(()=>p(ve).gone||!p(ve).chance?p(ve).note:"");br(ue,{get prize(){return p(ve).prize},size:108,get amount(){return p(ve).amount},get corner(){return p(ve).chance},get note(){return p(de)},get gone(){return p(ve).gone},get lock(){return p(ve)}})}ji(1,q,()=>Ms),re(ce,q)}),re($,ae)},I=Ee(()=>!Cn());at(_,$=>{p(F)?$(b):p(I)&&$(C,1)})}ln(T,$=>Ss?.($));var U=X(T,2),D=oe(U);Ti(D,{});var O=X(D);wi(O,{});var k=X(O);Ei(k,{});var ne=X(k);li(ne,{size:52,wide:250});var H=X(U,2),fe=oe(H);return ui(fe,{}),$e($=>{g=ot(d,1,"reel svelte-4m175e",null,g,{hit:p(a)}),Et(d,`--tone:${$??""}`)},[()=>p(a)?_n(p(a).prize):"var(--accent)"]),re(n,d),Nt(h)}var TT=Ue('<div class="prize svelte-mnktss"><!> <span class="svelte-mnktss"><b> </b><small class="svelte-mnktss"> </small><em class="svelte-mnktss"> </em></span></div>'),AT=Ue('<li class="svelte-mnktss"><!><b class="svelte-mnktss"> </b><span class="svelte-mnktss"> </span></li>'),RT=Ue('<li><!><b> </b><span class="svelte-mnktss"> </span><!></li>'),CT=Ue('<div class="scratch svelte-mnktss"><div class="ticket svelte-mnktss"><div class="sheet svelte-mnktss"><div><!> <canvas></canvas></div></div> <div class="stub svelte-mnktss"><div class="row svelte-mnktss"><!><!></div> <!> <ul class="scroll svelte-mnktss"><!></ul> <!> <div class="row svelte-mnktss"><!><!></div> <!> <!></div></div></div>');function PT(n,e){It(e,!0);const t=18,i=9,r=.48;let s=tt(void 0),a=tt(void 0),o=tt(null),l=tt(!1),c=tt(!1),u=null,f=new Set,h=null;const d=Ee(()=>p(o)?Yr(p(o)):null),g=Ee(()=>ai().filter(G=>G.prize.kind!=="nothing")),x=Ee(nr);function m(){const G=window.devicePixelRatio||1,J=p(a).width=Math.round(p(a).clientWidth*G),E=p(a).height=Math.round(p(a).clientHeight*G),N=p(a).getContext("2d"),W=N.createLinearGradient(0,0,J,E);for(const[ie,Z]of[[0,"#2c374d"],[.28,"#55647f"],[.5,"#33405a"],[.76,"#62728f"],[1,"#2a3549"]])W.addColorStop(ie,Z);N.globalCompositeOperation="source-over",N.fillStyle=W,N.fillRect(0,0,J,E),N.strokeStyle="rgba(255, 255, 255, 0.07)",N.lineWidth=Math.max(1,E/120);for(let ie=-E;ie<J;ie+=E/9)N.beginPath(),N.moveTo(ie,E),N.lineTo(ie+E,0),N.stroke();N.fillStyle="#e8eef8",N.font=`600 ${Math.round(E/11)}px "Bai Jamjuree", "Noto Sans Thai", sans-serif`,N.textAlign="center",N.textBaseline="middle",N.fillText(ut("scratch_hint"),J/2,E/2)}xa(()=>{m(),document.fonts?.ready.then(()=>p(a)&&!p(o)&&m())});function v(G){const J=p(a).getBoundingClientRect();return{x:(G.clientX-J.left)/J.width,y:(G.clientY-J.top)/J.height}}function M(G){if(!p(c))return;const{x:J,y:E}=v(G),N=p(a).getContext("2d"),{width:W,height:ie}=p(a),Z=u??{x:J,y:E};N.globalCompositeOperation="destination-out",N.lineCap="round",N.lineWidth=ie*.24,N.beginPath(),N.moveTo(Z.x*W,Z.y*ie),N.lineTo(J*W+.01,E*ie),N.stroke();const ge=Math.ceil(Math.hypot((J-Z.x)*t,(E-Z.y)*i))||1;for(let te=0;te<=ge;te++){const _e=Math.floor((Z.x+(J-Z.x)*te/ge)*t),le=Math.floor((Z.y+(E-Z.y)*te/ge)*i);for(const se of[-1,0,1])_e>=0&&_e<t&&le+se>=0&&le+se<i&&f.add(_e+(le+se)*t)}u={x:J,y:E},f.size>=t*i*r&&h.run.release()}async function w({row:G,run:J,sound:E}){h={run:J},p(o)&&await J.move(p(s),[{transform:"translate(0px, 0px) rotate(0deg)",opacity:1},{transform:"translate(-160px, 60px) rotate(-9deg)",opacity:0}],{duration:260}),Ie(o,G),Ie(l,!1),f=new Set,u=null,await Qi(),m(),E("flip"),await J.move(p(s),[{transform:"translate(180px, 40px) rotate(8deg)",opacity:0},{transform:"translate(0px, 0px) rotate(0deg)",opacity:1}],{duration:460}),Ie(c,!0),pe.holding=!0,await J.hold(),pe.holding=!1,Ie(c,!1),Ie(l,!0),await J.wait(350)}async function S(){Ie(o,null),Ie(l,!1),await Qi(),m()}var R={play:w,reset:S},T=CT();Vn("pointerup",Vi,()=>u=null);var _=oe(T),b=oe(_),F=oe(b);let C;var I=oe(F);{var U=G=>{var J=TT(),E=oe(J);Jn(E,{get prize(){return p(o).prize},size:210});var N=X(E,2),W=oe(N);let ie;var Z=st(W,!0),ge=X(W),te=st(ge,!0),_e=X(ge),le=st(_e,!0);$e(()=>{ie=ot(W,1,"svelte-mnktss",null,ie,{money:p(o).prize.kind==="account"}),it(Z,p(d).amount||p(d).title),it(te,p(d).blank?p(d).title:p(o).prize.label),it(le,p(d).rank)}),re(G,J)};at(I,G=>{p(o)&&G(U)})}var D=X(I,2);let O;Xt(D,G=>Ie(a,G),()=>p(a)),Xt(b,G=>Ie(s,G),()=>p(s));var k=X(b,2),ne=oe(k),H=oe(ne);ci(H,{get set(){return e.set},about:!1});var fe=X(H);oi(fe,{});var $=X(ne,2);fi($,{});var ae=X($,2),we=oe(ae);{var ce=G=>{var J=en(),E=Lt(J);mt(E,17,()=>p(x),jt,(N,W)=>{const ie=Ee(()=>Yr(p(W)));var Z=AT(),ge=oe(Z);Jn(ge,{get prize(){return p(W).prize},size:34});var te=X(ge),_e=st(te,!0),le=X(te),se=st(le,!0);$e(()=>{Et(Z,`--own:${p(ie).tone??""}`),it(_e,p(ie).blank?p(ie).title:p(W).prize.label),it(se,p(W).times>1?`x${p(W).times}`:p(ie).amount)}),re(N,Z)}),re(G,J)},ve=Ee(()=>ya()),q=G=>{var J=en(),E=Lt(J);mt(E,17,()=>p(g),N=>N.id,(N,W)=>{var ie=RT();let Z;var ge=oe(ie);Jn(ge,{get prize(){return p(W).prize},size:34});var te=X(ge);let _e;var le=st(te,!0),se=X(te),L=st(se,!0),Fe=X(se);wa(Fe,{get g(){return p(W)},size:24}),$e(()=>{Et(ie,`--own:${p(W).tone??""}`),Z=ot(ie,1,"svelte-mnktss",null,Z,{gone:p(W).gone}),_e=ot(te,1,"svelte-mnktss",null,_e,{money:p(W).prize.kind==="account"}),it(le,p(W).prize.kind==="account"?p(W).amount:`${p(W).prize.label} ${p(W).amount}`),it(L,p(W).gone?p(W).note:p(W).chance||p(W).note)}),re(N,ie)}),re(G,J)},ue=Ee(()=>!Cn());at(we,G=>{p(ve)?G(ce):p(ue)&&G(q,1)})}ln(ae,G=>Zr?.(G));var de=X(ae,2);Ti(de,{});var Se=X(de,2),B=oe(Se);wi(B,{});var j=X(B);Ei(j,{width:176});var V=X(Se,2);ui(V,{});var Q=X(V,2);return li(Q,{size:54,wide:180}),$e(()=>{C=ot(F,1,"field svelte-mnktss",null,C,{clear:p(l)}),Et(F,`--own:${p(d)?.tone??"transparent"??""}`),O=ot(D,1,"svelte-mnktss",null,O,{ready:p(c)})}),gn("pointerdown",D,M),gn("pointermove",D,G=>G.buttons&&M(G)),re(n,T),Nt(R)}si(["pointerdown","pointermove"]);var LT=Ue('<span><i class="svelte-1v2k81m"></i> <span class="svelte-1v2k81m"><b class="svelte-1v2k81m"> </b><small class="svelte-1v2k81m"> </small></span> <!></span>'),IT=Ue("<div><!> <b> </b></div>"),NT=Ue('<div class="drum svelte-1v2k81m"><div class="track svelte-1v2k81m"></div></div>'),DT=Ue('<span class="svelte-1v2k81m"><small class="svelte-1v2k81m"> </small><b> </b></span> <span class="svelte-1v2k81m"><small class="svelte-1v2k81m"> </small><b> </b></span>',1),UT=Ue('<div><div class="unit svelte-1v2k81m"><div class="cap svelte-1v2k81m"><!><!><!></div> <div class="pays svelte-1v2k81m"><!></div> <div class="windows svelte-1v2k81m"><!> <span class="payline svelte-1v2k81m"></span> <div class="arm svelte-1v2k81m"><span class="lever svelte-1v2k81m"><i class="svelte-1v2k81m"></i></span><span class="socket svelte-1v2k81m"></span></div></div> <div class="meters svelte-1v2k81m"><!> <span><small class="svelte-1v2k81m"> </small><b class="svelte-1v2k81m"> </b></span></div> <div class="desk svelte-1v2k81m"><!><div class="note svelte-1v2k81m"><!><!></div><!></div></div></div>');function FT(n,e){It(e,!0);const t=bi(()=>e.set.slot?.reels??3),i=bi(()=>e.set.slot?.rows??1),r=()=>ho(e.set.prizes,Hr()),s=E=>Array.from({length:E},r);let a=tt(Array.from({length:t},()=>s(i))),o=vi([]),l=tt(void 0),c=tt(null);const u=Ee(()=>ai().filter(E=>E.prize.kind!=="nothing")),f=Ee(nr),h=Ee(()=>p(f).length?Yr(p(f)[0]):null),d=Ee(()=>tm()[0]);async function g({row:E,run:N,sound:W}){Ie(c,null);const ie={...E.prize,count:E.count,most:void 0},ge=H_(e.set.prizes,ie,t).map(te=>i===3?[r(),te,r()]:[te]);Ie(a,p(a).map((te,_e)=>[...ge[_e],...s(16+_e*8),...te.slice(0,i)])),N.move(p(l),[{transform:"scaleY(1)"},{transform:"scaleY(-0.72)"},{transform:"scaleY(1)"}],{duration:700}),await Qi(),await Promise.all(o.map(async(te,_e)=>{await N.move(te,[{transform:`translate3d(0, calc(${i-p(a)[_e].length} * var(--cell)), 0)`},{transform:"translate3d(0, 0, 0)"}],{duration:1700+_e*620,easing:Df}),W("tick")})),Ie(a,ge),E.prize.kind!=="nothing"&&Ie(c,ie),await N.wait(p(c)?650:350)}function x(){Ie(c,null)}var m={play:g,reset:x},v=UT();let M;var w=oe(v),S=oe(w),R=oe(S);ci(R,{get set(){return e.set}});var T=X(R);fi(T,{});var _=X(T);oi(_,{});var b=X(S,2),F=oe(b);{var C=E=>{var N=en(),W=Lt(N);mt(W,17,()=>p(f),jt,(ie,Z)=>{Kn(ie,{get row(){return p(Z)},size:92})}),re(E,N)},I=Ee(()=>ya()),U=E=>{var N=en(),W=Lt(N);mt(W,17,()=>p(u),ie=>ie.id,(ie,Z)=>{var ge=LT();let te;var _e=oe(ge);mt(_e,21,()=>Array(t),jt,(Me,We)=>{Jn(Me,{get prize(){return p(Z).prize},size:27})});var le=X(_e,2),se=oe(le),L=st(se,!0),Fe=X(se),Pe=st(Fe,!0),Ce=X(le,2);wa(Ce,{get g(){return p(Z)},size:22}),$e(()=>{te=ot(ge,1,"pay svelte-1v2k81m",null,te,{gone:p(Z).gone}),Et(ge,`--own:${p(Z).tone??""}`),it(L,p(Z).amount||p(Z).prize.label),it(Pe,p(Z).gone?p(Z).note:p(Z).chance||p(Z).note)}),re(ie,ge)}),re(E,N)},D=Ee(()=>!Cn());at(F,E=>{p(I)?E(C):p(D)&&E(U,1)})}ln(b,E=>Ss?.(E));var O=X(b,2),k=oe(O);mt(k,17,()=>p(a),jt,(E,N,W)=>{var ie=NT(),Z=oe(ie);mt(Z,21,()=>p(N),jt,(ge,te,_e)=>{var le=IT();let se;var L=oe(le);{let Me=Ee(()=>i===3?84:150),We=Ee(()=>Cn()&&!Bn());Jn(L,{get prize(){return p(te)},get size(){return p(Me)},get hidden(){return p(We)}})}var Fe=X(L,2);let Pe;var Ce=st(Fe,!0);$e(Me=>{se=ot(le,1,"cell svelte-1v2k81m",null,se,{line:_e===(i===3?1:0)}),Pe=ot(Fe,1,"svelte-1v2k81m",null,Pe,{money:p(te).kind==="account"}),it(Ce,Me)},[()=>Cn()&&!Bn()?"":Sa(p(te),p(te).count,p(te).most)||(p(te).kind==="nothing"?"":p(te).label)]),re(ge,le)}),Xt(Z,(ge,te)=>o[te]=ge,ge=>o?.[ge],()=>[W]),re(E,ie)});var ne=X(k,4),H=oe(ne);Xt(H,E=>Ie(l,E),()=>p(l));var fe=X(O,2),$=oe(fe);{var ae=E=>{var N=DT(),W=Lt(N),ie=oe(W),Z=st(ie,!0),ge=X(ie);let te;var _e=st(ge,!0),le=X(W,2),se=oe(le),L=st(se,!0),Fe=X(se);let Pe;var Ce=st(Fe,!0);$e((Me,We,Le,Xe)=>{it(Z,Me),te=ot(ge,1,"svelte-1v2k81m",null,te,{money:p(d)?.thing.kind==="account",lacking:p(d)?.lacking}),it(_e,We),it(L,Le),Pe=ot(Fe,1,"svelte-1v2k81m",null,Pe,{money:p(d)?.thing.kind==="account"}),it(Ce,Xe)},[()=>ut("credit"),()=>p(d)?p(d).held:ut("free"),()=>ut("bet"),()=>p(d)?p(d).amount||p(d).label:ut("free")]),re(E,N)},we=Ee(()=>!ba());at($,E=>{p(we)&&E(ae)})}var ce=X($,2);let ve;var q=oe(ce),ue=st(q,!0),de=X(q),Se=st(de,!0),B=X(fe,2),j=oe(B);Ei(j,{});var V=X(j),Q=oe(V);ui(Q,{});var G=X(Q);Ti(G,{});var J=X(V);return li(J,{size:58,wide:200}),$e((E,N)=>{M=ot(v,1,`slot rows-${i??""}`,"svelte-1v2k81m",M,{hit:p(c)}),Et(v,`--reels:${t??""};--tone:${E??""}`),ve=ot(ce,1,"win svelte-1v2k81m",null,ve,{lit:p(h)&&!p(h).blank}),Et(ce,`--own:${p(h)?.tone??""}`),it(ue,N),it(Se,p(h)?p(h).blank?p(h).title:p(h).amount||p(h).title:"")},[()=>p(c)?_n(p(c)):"var(--accent)",()=>ut("win")]),re(n,v),Nt(m)}var OT=Ue('<div class="tag svelte-16m8ovr"><!></div>'),zT=Ue('<div class="side left svelte-16m8ovr"></div> <div class="side right svelte-16m8ovr"></div>',1),BT=ft('<g><rect x="193" y="82" width="14" height="250" rx="4" fill="url(#st-wood)"></rect><rect x="193" y="82" width="14" height="34" rx="4" fill="var(--accent)"></rect></g>'),kT=ft('<rect x="193" width="14" height="230" rx="4" fill="url(#st-wood)"></rect><rect x="193" width="14" height="22" rx="4" fill="#2a3448"></rect>',1),GT=ft("<g><!></g>"),HT=Ue('<small class="svelte-16m8ovr"> </small>'),VT=Ue('<section><!> <h2 class="svelte-16m8ovr"> </h2> <b> </b> <!></section>'),WT=Ue('<p class="svelte-16m8ovr"> </p>'),XT=Ue('<div><!> <div class="title air svelte-16m8ovr"><!><!></div> <svg viewBox="0 0 400 480" aria-hidden="true" class="svelte-16m8ovr"><defs><linearGradient id="st-cup" x1="0" x2="1"><stop offset="0" stop-color="#0a0d14"></stop><stop offset="0.26" stop-color="#36435e"></stop><stop offset="0.6" stop-color="#1a2131"></stop><stop offset="1" stop-color="#07090e"></stop></linearGradient><linearGradient id="st-edge" x1="0" x2="1"><stop offset="0" stop-color="#033450"></stop><stop offset="0.3" stop-color="#8fdcff"></stop><stop offset="0.6" stop-color="#0aaffb"></stop><stop offset="1" stop-color="#02283e"></stop></linearGradient><linearGradient id="st-wood" x1="0" x2="1"><stop offset="0" stop-color="#77839b"></stop><stop offset="0.45" stop-color="#e6ebf4"></stop><stop offset="1" stop-color="#6b768d"></stop></linearGradient></defs><g class="cup svelte-16m8ovr"><ellipse cx="200" cy="236" rx="74" ry="15" fill="#04060a"></ellipse><!><path d="M126 236c0 9 33 16 74 16s74-7 74-16l-8 208c0 11-29 19-66 19s-66-8-66-19z" fill="url(#st-cup)"></path><path d="M126 236c0 9 33 16 74 16s74-7 74-16l-.4 7c-3 9-34 15-73.600 15s-70.600-6-73.600-15z" fill="url(#st-edge)"></path><path d="M133.300 420c8 8 34 14 66.700 14s58.700-6 66.700-14l-.3 6c-8 8-34 14-66.400 14s-58.400-6-66.400-14z" fill="url(#st-edge)"></path></g></svg> <div class="hang svelte-16m8ovr"><div class="slip svelte-16m8ovr"><!> <!></div></div> <div class="give air svelte-16m8ovr"><!><!><!></div> <div class="keys air svelte-16m8ovr"><!><!></div> <div class="esc svelte-16m8ovr"><!></div></div>');function qT(n,e){It(e,!0);const t=(Se,B=_s,j=_s)=>{var V=OT(),Q=oe(V);{let G=Ee(()=>B().gone||!B().chance?B().note:"");br(Q,{get prize(){return B().prize},size:150,tall:1.16,get amount(){return B().amount},get corner(){return B().chance},get note(){return p(G)},get gone(){return B().gone},get lock(){return B()}})}$e(()=>Et(V,`--drop:${s[j()%s.length]??""};--wait:${j()*45}ms;--sway:${4+j()%3}s`)),re(Se,V)},i=[-15,-11,-7.5,-4,-.5,3,6.5,10.5,14.5],r=[18,4,26,10,0,22,8,28,14],s=[26,84,8,62,40,96,18];let a=tt(void 0),o=tt(void 0),l=tt(void 0),c=tt(null);const u=Ee(ai),f=Ee(()=>Math.ceil(p(u).length/2)),h=Ee(nr),d=Ee(()=>ya()?p(h).slice(0,3):p(c)?[p(c)]:[]),g=Ee(()=>p(h).length>3?p(h).slice(3):[]);async function x({row:Se,run:B,sound:j}){p(c)&&await B.move(p(l),[{opacity:1,transform:"translateY(0px)"},{opacity:0,transform:"translateY(-60px)"}],{duration:220}),Ie(c,null),p(o).style.transform="",p(o).style.opacity="1";for(let V=0;V<3;V++)j("tick"),await B.move(p(a),[{transform:"rotate(0deg)"},{transform:"rotate(-10deg)"},{transform:"rotate(9deg)"},{transform:"rotate(0deg)"}],{duration:520,easing:sm});await B.move(p(o),[{transform:"translateY(0px)"},{transform:"translateY(-150px)"}],{duration:560}),j("flip"),Ie(c,Se),await Promise.all([B.move(p(o),[{transform:"translateY(-150px)",opacity:1},{transform:"translateY(-260px)",opacity:0}],{duration:320}),B.move(p(l),[{opacity:1,transform:"translateY(-105%)"},{opacity:1,transform:"translateY(0px)"}],{duration:900})])}async function m(){Ie(c,null),p(l).style.opacity="0",p(o).style.transform="",p(o).style.opacity="1"}var v={play:x,reset:m},M=XT();let w;var S=oe(M);{var R=Se=>{var B=zT(),j=Lt(B);mt(j,23,()=>p(u).slice(0,p(f)),Q=>Q.id,(Q,G,J)=>{t(Q,()=>p(G),()=>p(J))}),ln(j,Q=>Ss?.(Q));var V=X(j,2);mt(V,23,()=>p(u).slice(p(f)),Q=>Q.id,(Q,G,J)=>{t(Q,()=>p(G),()=>p(J)+3)}),ln(V,Q=>Ss?.(Q)),re(Se,B)},T=Ee(()=>!Cn());at(S,Se=>{p(T)&&Se(R)})}var _=X(S,2),b=oe(_);ci(b,{get set(){return e.set},center:!0});var F=X(b);fi(F,{});var C=X(_,2),I=X(oe(C)),U=X(oe(I));mt(U,17,()=>i,jt,(Se,B,j)=>{var V=GT(),Q=oe(V);{var G=E=>{var N=BT();Xt(N,W=>Ie(o,W),()=>p(o)),re(E,N)},J=E=>{var N=kT(),W=Lt(N),ie=X(W);$e(()=>{Yt(W,"y",96+r[j]),Yt(ie,"y",96+r[j])}),re(E,N)};at(Q,E=>{j===4?E(G):E(J,-1)})}$e(()=>Yt(V,"transform",`rotate(${p(B)??""} 200 440)`)),re(Se,V)}),Xt(I,Se=>Ie(a,Se),()=>p(a));var D=X(C,2),O=oe(D),k=oe(O);mt(k,17,()=>p(d),jt,(Se,B)=>{const j=Ee(()=>Yr(p(B)));var V=VT();let Q;var G=oe(V);{var J=_e=>{{let le=Ee(()=>p(d).length>1?88:190);Jn(_e,{get prize(){return p(B).prize},get size(){return p(le)}})}};at(G,_e=>{p(j).blank||_e(J)})}var E=X(G,2),N=st(E,!0),W=X(E,2);let ie;var Z=st(W,!0),ge=X(W,2);{var te=_e=>{var le=HT(),se=st(le,!0);$e(()=>it(se,p(j).rank)),re(_e,le)};at(ge,_e=>{p(d).length===1&&_e(te)})}$e(()=>{Et(V,`--own:${p(j).tone??""}`),Q=ot(V,1,"svelte-16m8ovr",null,Q,{tight:p(d).length>1}),it(N,p(j).blank?p(B).prize.label:p(j).title),ie=ot(W,1,"svelte-16m8ovr",null,ie,{money:p(B).prize.kind==="account"}),it(Z,p(j).blank?p(j).title:p(j).amount)}),re(Se,V)});var ne=X(k,2);{var H=Se=>{var B=WT(),j=st(B,!0);$e(V=>it(j,V),[()=>p(g).map(V=>{const Q=Yr(V);return`${Q.title} ${Q.amount}`}).join(", ")]),re(Se,B)};at(ne,Se=>{p(g).length&&Se(H)})}Xt(O,Se=>Ie(l,Se),()=>p(l));var fe=X(D,2),$=oe(fe);Ti($,{});var ae=X($);wi(ae,{});var we=X(ae);Ei(we,{});var ce=X(fe,2),ve=oe(ce);li(ve,{size:58,wide:170});var q=X(ve);ui(q,{});var ue=X(ce,2),de=oe(ue);return oi(de,{}),$e(()=>w=ot(M,1,"sticks svelte-16m8ovr",null,w,{read:!!p(c)})),re(n,M),Nt(v)}var YT=ft('<g><path></path><path class="lit svelte-1jl7njn"></path><path fill="var(--own)"></path></g>'),ZT=ft('<line y1="-20" y2="-100" stroke="rgba(255,255,255,0.13)" stroke-width="0.2"></line>'),JT=Ue('<small class="svelte-1jl7njn"> </small>'),KT=Ue("<b> </b> <!> <!>",1),$T=Ue("<div><!> <!></div>"),QT=Ue('<div class="loot svelte-1jl7njn"></div>'),jT=Ue('<div><span class="glow svelte-1jl7njn"></span> <div class="round svelte-1jl7njn"><div class="disc svelte-1jl7njn"><svg viewBox="-100 -100 200 200" aria-hidden="true" class="svelte-1jl7njn"><!><!></svg> <!></div></div> <span class="pin svelte-1jl7njn"></span> <div class="hub glass svelte-1jl7njn"><!><!><!></div> <div class="top air svelte-1jl7njn"><!><!></div> <div class="esc svelte-1jl7njn"><!></div> <div class="count air svelte-1jl7njn"><!><!></div> <!></div>');function eA(n,e){It(e,!0);const t=Ee(()=>V_(e.set.prizes,10)),i=Ee(()=>360/p(t).length),r=Ee(()=>Math.max(44,Math.min(104,Math.PI*2*560/p(t).length-34))),s=Ee(Hr),a=Ee(()=>new Map(ai().map(ue=>[ue.prize.id,ue]))),o=Ee(()=>Cn()&&!Bn()),l=Ee(nr),c=Ee(()=>p(l).length>0&&!(p(l).length===1&&p(l)[0].prize.kind==="nothing"));let u=tt(void 0),f=tt(void 0),h=0,d=tt(-1);function g(ue,de=0,Se=100){const B=(G,J)=>`${(J*Math.sin(G*Math.PI/180)).toFixed(3)} ${(-J*Math.cos(G*Math.PI/180)).toFixed(3)}`,j=ue*p(i),V=j+p(i),Q=p(i)>180?1:0;return`M${B(j,de)}L${B(j,Se)}A${Se} ${Se} 0 ${Q} 1 ${B(V,Se)}L${B(V,de)}A${de} ${de} 0 ${Q} 0 ${B(j,de)}z`}async function x({row:ue,run:de,sound:Se}){Ie(d,-1);const B=p(t).map((J,E)=>J.id===ue.top?E:-1).filter(J=>J>=0),j=B[Math.floor(Math.random()*B.length)]??0,V=-(j+.5)*p(i)+(Math.random()-.5)*p(i)*.7,Q=h+360*6+((V-h)%360+360)%360,G=am(J=>{Se(J),p(f)?.animate([{transform:"rotate(-13deg)"},{transform:"rotate(0deg)"}],{duration:130,easing:"ease-out"})});await de.move(p(u),[{transform:`rotate(${h}deg)`},{transform:`rotate(${Q}deg)`}],{duration:6400,easing:Df,onframe:J=>{const E=om(J);G(Math.floor((Math.atan2(E.b,E.a)*180/Math.PI+360)/p(i)))}}),h=Q%360,p(u).style.transform=`rotate(${h}deg)`,Ie(d,j,!0),await de.wait(700)}function m(){Ie(d,-1)}var v={play:x,reset:m},M=jT();let w;var S=X(oe(M),2),R=oe(S),T=oe(R),_=oe(T);mt(_,17,()=>p(t),jt,(ue,de,Se)=>{var B=YT();let j;var V=oe(B);Yt(V,"fill",Se%2?"#0c1018":"#151b29");var Q=X(V),G=X(Q);$e((J,E,N,W)=>{j=ot(B,0,"part svelte-1jl7njn",null,j,{on:Se===p(d)}),Et(B,`--own:${J??""}`),Yt(V,"d",E),Yt(Q,"d",N),Yt(G,"d",W)},[()=>p(o)?"#39445b":_n(p(de)),()=>g(Se,20,97.4),()=>g(Se,20,97.4),()=>g(Se,97.4,100)]),re(ue,B)});var b=X(_);mt(b,17,()=>p(t),jt,(ue,de,Se)=>{var B=ZT();$e(()=>Yt(B,"transform",`rotate(${Se*p(i)})`)),re(ue,B)});var F=X(T,2);mt(F,17,()=>p(t),jt,(ue,de,Se)=>{var B=$T();let j;var V=oe(B);Jn(V,{get prize(){return p(de)},get size(){return p(r)},get hidden(){return p(o)}});var Q=X(V,2);{var G=J=>{var E=KT(),N=Lt(E);let W;var ie=st(N,!0),Z=X(N,2);{var ge=L=>{var Fe=JT(),Pe=st(Fe,!0);$e(Ce=>it(Pe,Ce),[()=>Qp(p(s).get(p(de).id))]),re(L,Fe)},te=Ee(()=>!e.set.hideChances&&p(s).has(p(de).id));at(Z,L=>{p(te)&&L(ge)})}var _e=X(Z,2);{var le=L=>{{let Fe=Ee(()=>p(a).get(p(de).id));wa(L,{get g(){return p(Fe)}})}},se=Ee(()=>p(a).get(p(de).id));at(_e,L=>{p(se)&&L(le)})}$e(L=>{W=ot(N,1,"svelte-1jl7njn",null,W,{money:p(de).kind==="account"}),it(ie,L)},[()=>Sa(p(de),p(de).count,p(de).most)||p(de).label]),re(J,E)};at(Q,J=>{p(o)||J(G)})}$e(()=>{j=ot(B,1,"spoke svelte-1jl7njn",null,j,{on:Se===p(d)}),Et(B,`transform:rotate(${(Se+.5)*p(i)}deg)`)}),re(ue,B)}),Xt(R,ue=>Ie(u,ue),()=>p(u));var C=X(S,2);Xt(C,ue=>Ie(f,ue),()=>p(f));var I=X(C,2),U=oe(I);wi(U,{size:34});var D=X(U);li(D,{size:56,wide:150});var O=X(D);ui(O,{});var k=X(I,2),ne=oe(k);ci(ne,{get set(){return e.set},center:!0});var H=X(ne);fi(H,{});var fe=X(k,2),$=oe(fe);oi($,{});var ae=X(fe,2),we=oe(ae);Ei(we,{});var ce=X(we);Ti(ce,{});var ve=X(ae,2);{var q=ue=>{var de=QT();mt(de,21,()=>p(l),jt,(Se,B)=>{{let j=Ee(()=>p(l).length>7?104:p(l).length>4?132:176);Kn(Se,{get row(){return p(B)},get size(){return p(j)}})}}),ji(3,de,()=>Nf),re(ue,de)};at(ve,ue=>{p(c)&&ue(q)})}return $e(ue=>{w=ot(M,1,"wheel svelte-1jl7njn",null,w,{hit:p(d)>=0,told:p(c)}),Et(M,`--size:${p(r)??""};--tone:${ue??""}`)},[()=>p(d)>=0?_n(p(t)[p(d)]):"var(--accent)"]),re(n,M),Nt(v)}let Wa=null;function tA(){if(Wa!==null)return Wa;try{const n=document.createElement("canvas").getContext("webgl2");Wa=!!n,n?.getExtension("WEBGL_lose_context")?.loseContext()}catch{Wa=!1}return Wa}const ml={accent:"--accent",success:"--ok",warning:"--warn",danger:"--red",text:"--text",panel:"--glass-panel",window:"--frame",backdrop:"--scrim"};function nA(n){const e=document.createElement("span");e.style.color=n,document.body.appendChild(e);const t=getComputedStyle(e).color.match(/[\d.]+/g);return e.remove(),t?t.slice(0,3).join(", "):null}function iA(n){if(!n||typeof n!="object")return;const e=document.documentElement.style;for(const i of["--ui-scale","--accent-rgb","--red-rgb",...Object.values(ml)])e.removeProperty(i);const t=Number(n.scale);t>0&&e.setProperty("--ui-scale",String(Math.min(2,Math.max(.5,t))));for(const[i,r]of Object.entries(n.colors||{}))if(!(!ml[i]||typeof r!="string"||!CSS.supports("color",r))&&(e.setProperty(ml[i],r),i==="accent"||i==="danger")){const s=nA(r);s&&e.setProperty(`${ml[i]}-rgb`,s)}}var rA=Ue("<div><!></div>"),sA=Ue('<button type="button"> </button>'),aA=Ue('<div class="devbar"><!> <button type="button">text</button></div>'),oA=Ue("<!> <!>",1);function lA(n,e){It(e,!0);const t={reel:ET,slot:FT,capsule:HE,wheel:eA,cards:eT,scratch:PT,sticks:qT,board:Dx,box:Nh,choose:aT,lootbox:yT,gate:vT,coin:uT},i=["lootbox","gate","coin","capsule"];let r=tt(void 0),s=tt(void 0),a=tt(0),o=null,l=0,c=0,u=null,f=null;const h=Ee(()=>pe.set),d=Ee(()=>(!i.includes(p(h)?.style)||tA())&&t[p(h)?.style]||Nh),g=ce=>rr("sound",{name:ce});Zn(()=>{if(!pe.shown)return;du();const ce=setInterval(du,1e3);return()=>clearInterval(ce)});async function x(){clearTimeout(c),pe.closing=!1,pe.shown=!0,await Qi(),p(s)?.offsetWidth,pe.visible=!0}function m(ce=!0,ve=""){!pe.shown||pe.closing||(ce&&rr("close",{why:ve}),l+=1,o?.skip(),clearTimeout(c),pe.closing=!0,pe.visible=!1,c=setTimeout(()=>{pe.closing=!1,pe.shown=!1},150))}let v=0,M=0,w=0,S=!1;function R(){v=performance.now(),S||Z_()}Zn(()=>{const ce=Number(pe.idle)||1/0,ve=Number(pe.time)||1/0;if(Math.min(ce,ve)===1/0||!pe.visible)return;if(Sn()&&!pe.holding){const ue=performance.now();return()=>w+=performance.now()-ue}v=performance.now();const q=setInterval(()=>{const ue=performance.now(),de=Math.ceil(ce-(ue-v)/1e3),Se=Math.ceil(ve-(ue-M-w)/1e3),B=Math.min(de,Se);S=Se<=Math.min(10,ve/2),B<=0?m(!0,Se<=0?"time":"idle"):(S||de<=Math.min(10,ce/2))&&Y_(B)},500);return()=>clearInterval(q)});function T(ce){const ve=!pe.shown||pe.closing;l+=1,o?.skip(),iA(ce.look),q_(ce),Wn.count=1,Ie(a,p(a)+1),S=!1,ve&&(M=performance.now(),w=0,g("open")),x()}async function _(){if(Sn())return;pe.phase="asking",pe.message=null;const ce={count:Wn.count,picks:[...pe.picks]};if(!ds)return setTimeout(()=>U(N_(u,ce.count,ce.picks,u.rank)),80);!(await rr("open",ce))?.ok&&pe.phase==="asking"&&(pe.phase="rest")}async function b(ce){const ve=rn(ce.results),q=Fl(ve);if(f=null,!pe.shown)return rr("seen");if(!q)return pu(ce.state),pe.phase="rest",Ih(ut("nothing_title")),rr("seen");await Qi();const ue=++l;o?.skip(),o=Ux(pe.options.speed),pe.results=ve,pe.phase="playing",pe.message=null;const de=["reel","slot","capsule","wheel","scratch","sticks","coin"].includes(p(h).style),Se=ve.filter(j=>p(h).prizes.some(V=>V.id===j.top)),B=de&&Se.length?Se:ve;for(const j of de&&pe.options.each?B:[Fl(B)]){try{await p(r)?.play({row:j,results:ve,run:o,sound:g})}catch(V){console.error(V)}if(ue!==l)return}pe.holding=!1,u&&(u.state=ce.state),pu(ce.state),f!==null&&(pe.state.waiting=f),pe.phase="won",g(q.prize.kind==="nothing"?"nothing":qr(q.prize)?"rare":"won"),rr("seen")}function F(){if(pe.options.showOnly)return m();pe.phase="rest",pe.results=[],pe.picks=[],pe.message=null,p(r)?.reset?.()}function C(ce){Sn()||(pe.state.lock=ce,rr("lock",{id:ce}))}function I(ce){Sn()||(ds?rr("tab",{index:ce}):k(ce===2?"crown":"capsule"))}Object.assign(hr,{buy:_,skip:()=>o?.skip(),release:()=>o?.release(),done:F,take:()=>rr("take"),lock:C,tab:I,close:()=>m()});function U(ce){switch(ce.action){case"open":return T(ce);case"close":return m(!1);case"drawn":return b(ce);case"held":return void(pe.held=ce.held);case"waiting":return void(pe.state.waiting=f=ce.count);case"refused":return void(pe.phase==="asking"&&(pe.phase="rest"));case"text":return Ih(ce.text,ce.kind)}}Zn(()=>A_(U));function D(ce){ce.key==="Escape"&&pe.shown&&m()}const O=new URLSearchParams(location.search);function k(ce){u=I_(ce,Number(O.get("many"))||0),u.rank=Number(O.get("rank"))||0,O.get("speed")&&(u.options.speed=Number(O.get("speed"))),O.has("pics")&&(u.images=u.vehicles=O.get("pics")),O.has("hide")&&(u.set.hidePrizes=!0),O.has("only")&&(u.options.showOnly=!0),O.has("each")&&(u.options.each=!0),T(u)}ds||(k(O.get("set")||"reel"),O.has("play")&&setTimeout(()=>{Wn.count=Math.max(1,Number(O.get("play"))),p(h).kind==="pick"&&(pe.picks=[3]),_()},500));var ne=oA();Vn("keydown",Vi,D),Vn("keydown",Vi,R,!0),Vn("pointermove",Vi,R),Vn("pointerdown",Vi,R),Vn("wheel",Vi,R);var H=Lt(ne);{var fe=ce=>{var ve=en(),q=Lt(ve);Af(q,()=>p(a),ue=>{var de=rA();let Se;var B=oe(de);_g(B,()=>p(d),(j,V)=>{Xt(V(j,{get set(){return p(h)}}),Q=>Ie(r,Q,!0),()=>p(r))}),Xt(de,j=>Ie(s,j),()=>p(s)),$e(()=>Se=ot(de,1,`world w-${p(h).style??""} ${p(h).theme?`theme-${p(h).theme}`:""}`,null,Se,{"is-open":pe.visible,"is-closing":pe.closing})),ji(1,de,()=>Ms),re(ue,de)}),re(ce,ve)};at(H,ce=>{pe.shown&&p(h)&&ce(fe)})}var $=X(H,2);{var ae=ce=>{var ve=aA(),q=oe(ve);mt(q,16,()=>L_,de=>de,(de,Se)=>{var B=sA(),j=st(B,!0);$e(()=>it(j,Se)),gn("click",B,()=>k(Se)),re(de,B)});var ue=X(q,2);gn("click",ue,()=>U({action:"text",text:"You need $200 more in Cash",kind:"error"})),re(ce,ve)},we=Ee(()=>!ds&&!O.has("bare"));at($,ce=>{p(we)&&ce(ae)})}re(n,ne),Nt()}si(["click"]);og(lA,{target:document.getElementById("app")});
