(function(){const e=document.createElement("link").relList;if(e&&e.supports&&e.supports("modulepreload"))return;for(const r of document.querySelectorAll('link[rel="modulepreload"]'))i(r);new MutationObserver(r=>{for(const s of r)if(s.type==="childList")for(const a of s.addedNodes)a.tagName==="LINK"&&a.rel==="modulepreload"&&i(a)}).observe(document,{childList:!0,subtree:!0});function t(r){const s={};return r.integrity&&(s.integrity=r.integrity),r.referrerPolicy&&(s.referrerPolicy=r.referrerPolicy),r.crossOrigin==="use-credentials"?s.credentials="include":r.crossOrigin==="anonymous"?s.credentials="omit":s.credentials="same-origin",s}function i(r){if(r.ep)return;r.ep=!0;const s=t(r);fetch(r.href,s)}})();const dp=!1;var hp=Array.isArray,Hv=Array.prototype.indexOf,Ca=Array.prototype.includes,ac=Array.from,pp=Object.defineProperty,Zr=Object.getOwnPropertyDescriptor,mp=Object.getOwnPropertyDescriptors,Vv=Object.prototype,Wv=Array.prototype,Af=Object.getPrototypeOf,Pd=Object.isExtensible;function Xv(n){return typeof n=="function"}const Ls=()=>{};function qv(n){return n()}function du(n){for(var e=0;e<n.length;e++)n[e]()}function Yv(){var n,e,t=new Promise((i,r)=>{n=i,e=r});return{promise:t,resolve:n,reject:e}}const It=2,Is=4,oc=8,Zv=1<<24,Ai=16,ri=32,wi=64,vp=128,Rf=256,Pn=512,Ei=1024,En=2048,Si=4096,zn=8192,Mn=16384,Nr=32768,po=1<<25,ns=65536,Fl=1<<17,Jv=1<<18,Io=1<<19,Jn=1<<25,pa=1<<21,Kr=1<<22,mi=1<<23,Kv=1<<27,Ri=1<<26,Rs=Symbol("$state"),_p=Symbol("component"),$v=Symbol("legacy props"),gp=Symbol("attributes"),hu=Symbol("class"),pu=Symbol("style"),mu=Symbol("text"),TA=Symbol("hmr anchor"),Qv=1,jv=2,xp=4,e0=8,t0=16,n0=1,i0=2,r0=4,s0=8,a0=16,o0=1,l0=2,c0=4,Mp=1,yp={},Yn=Symbol("uninitialized"),u0="http://www.w3.org/1999/xhtml";function f0(){console.warn("https://svelte.dev/e/derived_inert")}function d0(){console.warn("https://svelte.dev/e/svelte_boundary_reset_noop")}function Sp(n){return n===this.v}function bp(n,e){return n!=n?e==e:n!==e||n!==null&&typeof n=="object"||typeof n=="function"}function wp(n){return!bp(n,this.v)}function h0(n){throw new Error("https://svelte.dev/e/lifecycle_outside_component")}function p0(n,e,t){throw new Error("https://svelte.dev/e/each_key_duplicate")}function m0(n){throw new Error("https://svelte.dev/e/effect_in_teardown")}function v0(){throw new Error("https://svelte.dev/e/effect_in_unowned_derived")}function _0(n){throw new Error("https://svelte.dev/e/effect_orphan")}function g0(){throw new Error("https://svelte.dev/e/effect_update_depth_exceeded")}function Ep(){throw new Error("https://svelte.dev/e/invalid_bundler_config")}function x0(n){throw new Error("https://svelte.dev/e/props_invalid_value")}function M0(){throw new Error("https://svelte.dev/e/state_descriptors_fixed")}function y0(){throw new Error("https://svelte.dev/e/state_prototype_fixed")}function S0(){throw new Error("https://svelte.dev/e/state_unsafe_mutation")}function b0(){throw new Error("https://svelte.dev/e/svelte_boundary_reset_onerror")}let Tp=!1,Pa=!1,w0=!1,Cf=!1;function E0(){Pa=!0}let bs=[];function Ap(){var n=bs;bs=[],du(n)}function mo(n){if(bs.length===0&&!lo){var e=bs;queueMicrotask(()=>{e===bs&&Ap()})}bs.push(n)}function T0(){for(;bs.length>0;)Ap()}const A0=-7169;function ti(n,e){n.f=n.f&A0|e}function No(n){(n.f&Pn)!==0||n.edges===null?ti(n,Ei):ti(n,Si)}let rn=null;function Ol(n){rn=n}function Rt(n,e=!1,t){rn={p:rn,i:!1,c:null,e:null,s:n,x:null,r:Ot,l:Pa&&!e?{s:null,u:null,$:[]}:null}}function Ct(n){var e=rn,t=e.e;if(t!==null){e.e=null;for(var i of t)Gp(i)}return n!==void 0&&(e.x=n),e.i=!0,rn=e.p,Pf(n)}function Pf(n={}){return pp(n,_p,{value:!0}),n}function La(){return!Pa||rn!==null&&rn.l===null}let Rp=null;function R0(n,e,t,i){var r=e.map(La()?ma:Lf);{i(r);return}}function C0(n){for(;n.merged!==null;)n=n.merged;return n}function ma(n){var e=It|En;return Ot!==null&&(Ot.f|=Io),{ctx:rn,deps:null,dv:null,edges:null,effects:null,equals:Sp,f:e,fn:n,reactions:null,rv:0,v:Yn,wv:0,parent:Ot,ac:null}}const Ld=Symbol("obsolete");function _e(n){const e=ma(n);return Kp(e),e}function Lf(n){const e=ma(n);return e.equals=wp,e}function P0(n){var e=n.effects;if(e!==null){n.effects=null;for(var t=0;t<e.length;t+=1)Vi(e[t])}}function lc(n){var e=Ot,t=n.parent;if(!Br&&t!==null&&n.v!==Yn&&(t.f&(Mn|zn))!==0)return f0(),No(n),n.v;is(t);try{return P0(n),em(n)}finally{is(e)}}function vo(n){var e=n;if(Gf(e)){var t=si?.records,i=t?.get(e);i!==void 0&&Vl(i.deps,i.dv)?(t.delete(e),im(e,i)):lc(e)}}function zl(n){var e=ws,t=e.get(n);if(t!==void 0||Ti!==null&&(n.f&Pn)===0&&(t=f_(n),t!==void 0))return t;var i=xo,r=si,s=Xt.get(n),a=s??n,o=s===void 0?(n.f&Ri)!==0:s.assigned,l=r.get_record(n);return o&&!Bf((l??n).deps,a.wv)?t=a:l!==void 0&&Vl(l.deps,l.dv)?t=l:s===void 0&&!o&&n.dv!==null&&Vl(n.deps,n.dv)?t=n:(lc(n),t=r.records?.get(n)??n),(n.f&Pn)!==0?e.set(n,t):Ti!==null&&d_(n,t,i),t}function L0(n){if(n.effects!==null)for(const e of n.effects)(e.teardown||(e.f&Kv)!==0)&&(e.teardown?.(),e.fn!==null&&(e.teardown=Ls),Hf(e),Uf(e))}function Cp(n){if(n.effects!==null)for(const e of n.effects)e.teardown&&e.fn!==null&&Mo(e)}let Qr=null,Gs=null,pn=null,Bo=null,un=null;function vu(n){un=n}function kl(n){var e=un={reverted_values:new Map(un?.reverted_values),derived_cache:new Map,parent:un};for(const[t,i]of n??[])e.reverted_values.set(t,i);return e}function Pp(n){for(var e=un;e!==null;e=e.parent)e.reverted_values.delete(n),e.derived_cache.clear()}let Xt=null,ws=null,si=null,_u=null;var wc=new Set;let lo=!1,co=null,El=null;var Id=0,ms=null,Ec=0;let I0=1,Tc=null,Nd=0;const gu=[],Bl=[];function N0(n){for(let e=Bl.length-1;e>=0;e--)n.wv>=Bl[e]&&gu[e].push(n)}class or{id=I0++;started=!1;linked=!0;prev=null;next=null;async_deriveds=new Map;current=new Map;previous=new Map;records=null;folded=[];#n=null;#o=null;#e=new Map;#i=[];#r=null;#s=new Map;#t=[];#a=new Set;#c=new Set;is_fork=!1;merged=null;merge_requests=new Set;#E=!1;#u=!1;constructor(){Gs===null?Qr=Gs=this:(Gs.next=this,this.prev=Gs),Gs=this}#p(){return!1}#d(e){return this.#a.has(e)||(e.f&Jn)!==0&&!this.#c.has(e)}is_skipped(e){for(var t=e;t!==null;t=t.parent)if(this.#d(t))return!0;return!1}is_blocked_by(e,t=null){return!1}is_boundary_ready(e){return!0}skip_effect(e){this.#a.add(e),this.#c.delete(e)}unskip_effect(e){(this.#a.delete(e)||!this.#c.has(e)&&((e.f&Jn)!==0||this.folded.some(t=>t.#a.has(e))))&&this.revalidate_branch(e),this.#c.add(e)}get has_skipped_branches(){return this.#a.size>0}unskip_new_effect(e){this.#c.add(e)}revalidate_branch(e){for(var t=e.first;t!==null;t=t.next){var i=t.f;(i&(Mn|zn))===0&&!this.#d(t)&&((i&(ri|wi|Fl))===0&&t.fn!==null&&this.schedule(t,Si),this.revalidate_branch(t))}}#m(e){var t=[];for(const a of this.#t)if(!((a.f&(Mn|zn))!==0||(a.f&(En|Si))===0)){for(var i=a,r=!1;i.parent!==null;){i=i.parent;var s=i.f;if((s&(wi|ri))!==0){if(i.wv===e){r=!0;break}i.wv=e}}r||t.push(i)}return this.#t=[],t}#f(){for(var e=this;e!==null;)e=e.#M()}#M(){if(pn=Bo=this,this.#i.length>0){for(const y of this.#i){var e=this.#e.get(y)??0;e<=1?this.#e.delete(y):this.#e.set(y,e-1)}this.#i.length=0}if(un?.derived_cache.clear(),this.started=!0,Tc=this.id,this.#s.size>0){for(const[y,w]of this.#s)this.#x(y,w);this.#s.clear()}this.activate();for(var t=co=[],i=[],r=El=[],s=Nd+1;this.#t.length>0;){Id++>1e3&&(this.#h(),O0());var a=++Nd,o=this.#m(a);gu.push(o),Bl.push(a);try{for(let y=0;y<o.length;y++){var l=o[y];(l.f&Mn)===0&&this.#_(l,t,i,a)}}catch(y){const w=this.#p();if(w)this.#l(i),this.#l(t),this.#l(this.#t),this.#l(r);else{for(const S of this.#t)ti(S,Ei);for(const S of r)ti(S,Ei)}this.#t=[];for(const S of o)xu(S,0);throw w||this.discard(),y}finally{gu.pop(),Bl.pop()}if(this.#t.length>0){for(const y of i)this.#t.push(y);for(const y of t)this.#t.push(y);i.length=0,t.length=0}}if(pn=null,r.length>0){var c=or.ensure();for(const y of r)(y.f&Ei)===0&&c.schedule(y,Si)}if(co=null,El=null,this.merge_requests.size>0){const y=Array.from(this.merge_requests,C0).filter(w=>w!==this&&w.linked&&!w.is_fork).sort((w,S)=>w.id-S.id);if(this.merge_requests.clear(),y.length>0){this.#l(i),this.#l(t);for(var f=this,d=y.length;d--;){var h=y[d];h!==f&&(h.#S(f),f=h)}return f}}if(this.#p()){this.#l(i),this.#l(t);for(const y of this.#a)xu(y,s);return r.length>0?pn:null}const p=this.#y();if(p)return this.#l(i),this.#l(t),p.#S(this),p;this.#w(!0),this.#b(this.#n);var v=Go,x=ca;try{Go=!0;var m=Dd(i);Dd(t,m)}finally{Go=v,ca=x}this.#r?.resolve();var _=pn;if(this.#e.size===0&&(this.#t.length===0||_!==null)&&this.#h(),_!==null&&un!==null)for(const[y,w]of un.reverted_values)_.previous.get(y)?.wv!==w.wv&&un.reverted_values.delete(y);return _}#v(e){}#_(e,t,i,r){e.wv=r-1;for(var s=e.first;s!==null;){var a=s.f,o=(a&(ri|wi))!==0,l=o&&s.wv<r,c=l||(a&(zn|Fl))!==0||this.#d(s);if(!c&&s.fn!==null){o?(a&wi)!==0&&(s.wv=r-1):(a&Is)!==0?t.push(s):Gf(s)&&Mo(s);var f=s.first;if(f!==null){s=f;continue}}for(;s!==null;){var d=s.next;if(d!==null){s=d;break}s=s.parent}}}#y(){for(var e=this.prev;e!==null;e=e.prev)if(!e.is_fork&&this.#T(e))return e;return null}#T(e){for(const t of this.current.keys())if(e.current.has(t))return!0;return!1}#S(e){for(const i of e.merge_requests)this.merge_requests.add(i);e.merge_requests.clear();for(const[i,r]of e.current){if(!this.previous.has(i)){const s=e.previous.get(i);s&&this.previous.set(i,s)}this.current.set(i,r)}for(const[i,r]of e.async_deriveds){const s=this.async_deriveds.get(i);s&&s!==r&&r.promise.then(s.resolve,s.reject),this.async_deriveds.set(i,r)}for(const[i,r]of e.records??[])(i.f&Ai)===0&&(this.records?.get(i),(this.records??=new Map).set(i,r),e.records?.delete(i));if(e.async_deriveds.clear(),e.#e.size>0){for(const[i,r]of e.#e)this.#e.set(i,(this.#e.get(i)??0)+r);e.#e.clear()}if(e.#i.length>0){for(const i of e.#i)this.#i.push(i);e.#i.length=0}if(e.#s.size>0){for(const[i,r]of e.#s)this.#g(i,r);e.#s.clear()}const t=()=>e.discard();this.oncommit(t),this.ondiscard(t),e.merged=this,e.#h()}#g(e,t){(t===En||this.#s.get(e)!==En)&&this.#s.set(e,t)}#l(e){for(var t=0;t<e.length;t+=1){var i=e[t],r=i.f&(En|Si);r!==0&&(this.#g(i,i.dv===null?Si:r),ti(i,Ei))}}capture(e,t,i,r=!1,s=null){var a=this.previous.get(e),o=k0(this,e);a===void 0&&(a=o?.previous.get(e),a===void 0&&(e.v!==Yn||(e.f&(It|Kr))===0)&&(a={v:e.v,wv:e.wv,e:(e.f&mi)!==0,assigned:(e.f&Ri)!==0}),a!==void 0&&this.previous.set(e,a)),Br?Pp(e):a!==void 0&&(un?.reverted_values.set(e,a),un?.derived_cache.clear());var l={v:t,wv:i?e.wv:kf(),e:r,assigned:(e.f&It)!==0,async:(e.f&Kr)!==0};this.current.set(e,l),Go&&(ca??=new Set).add(e),Xt?.set(e,l),i&&zf(),ws?.delete(e),!this.is_fork&&o!==null&&o.previous.set(e,l),!this.is_fork&&!i&&o===null&&B0(e,l),i||(ms=null,Ec=0,this.mark(e,En,s),ms=null)}deactivate(){pn=Bo=Xt=ws=si=null}flush(){var e=kl(this.previous);try{if(this.#f(),wc.size>0)for(const t of wc)wc.delete(t),t.linked&&!t.#u&&t.#f()}finally{Id=0,_u=null,co=null,El=null,un=e.parent,this.deactivate()}}discard(){this.#b(this.#o);for(const e of this.async_deriveds.values())e.reject(Ld);this.#h(),this.#r?.resolve()}#A(){}commit_writes(){}increment(e){}decrement(e){}oncommit(e){(this.#n??=new Map).set(e,$r?.size?$r:null)}ondiscard(e){(this.#o??=new Map).set(e,$r?.size?$r:null)}#b(e){e===null||e.size===0||($n(()=>{for(const[i,r]of e){if(r===null){i(this);continue}var t=kl();for(const[s,a]of r)t.reverted_values.has(s)&&t.reverted_values.set(s,a);try{i(this)}finally{un=t.parent}}}),e.clear())}settled(){return(this.#r??=Yv()).promise}static ensure(){if(pn===null){const e=pn=new or;Bo===null&&!lo&&mo(()=>{e.started||e.flush()})}return pn}activate(){pn=this,si=this,Tc!==this.id&&(Tc=null);{Xt=ws=null;return}}get_record(e){for(var t=this.records?.get(e),i=this.folded.length;t===void 0&&i--;)t=this.folded[i].records?.get(e);return t}mark(e,t,i=null){var r=e.reactions;if(r!==null){var s=La(),a=r.length;if(Ec+=a,Ec>1e5&&ms===null&&(ms=new Set),ms!==null){if(ms.has(e))return;ms.add(e)}for(var o=0;o<a;o++){var l=r[o],c=l.f;if(!(!s&&l===Ot)){var f=(c&En)===0;if((c&It)!==0){f&&ti(l,t);var d=l;ws?.delete(d),this.mark(d,Si,i)}else if(f){var h=l;(c&Ai)!==0&&Sr!==null&&(ti(h,t),Sr.add(h)),i!==null?(ti(h,t),i.push(h)):this.schedule(h,t)}}}}}schedule(e,t){if(_u=e,Bo===this||!this.started&&!this.is_fork&&e===Ut){this.#x(e,t);return}if(!this.started&&!this.is_fork&&this.prev===null&&this.next===null&&si===null){this.#x(e,t);return}(e.f&pa)===0&&(t=Si),this.#g(e,t)}#x(e,t){(e.f&En)===0&&ti(e,t),this.#t.push(e)}#w(e=!1){var t=this.records;if(t!==null){this.records=null;for(const[r,s]of t)if((r.f&(It|Mn))===0){var i=(r.f&Kr)!==0&&kd(s)&&!kd(r);if(e&&!i&&(im(r,s),(r.f&Kr)!==0))for(let a=Qr;a!==null;a=a.next)a!==this&&!a.records?.has(r)&&a.async_deriveds.get(r)?.reject(Ld);__(r)}}}#R(){}#h(){if(this.linked){var e=this.prev,t=this.next;e===null?Qr=t:e.next=t,t===null?Gs=e:t.prev=e,this.linked=!1,this.#w()}}}let D0=null;function U0(n){return F0(n)}function F0(n){var e=lo,t=si!==pn?si:null;lo=!0;try{for(var i;;){if(T0(),pn===null)return i;pn.flush()}}finally{lo=e,si=t}}function O0(){try{g0()}catch(n){uc(n,_u)}}var Go=!1,ca=null;let Sr=null,$r=null;function z0(n){if((n.f&(Is|Nr))!==Is)return!1;for(var e=n.b;e!==null;e=e.parent)if(e.is_pending)return e.defer_effect(n),!0;return!1}function Dd(n,e=null){var t=n.length;if(t===0)return e;for(var i=0;i<t;){var r=n[i++];if((r.f&(Mn|zn))===0&&!pn?.is_skipped(r)&&!z0(r)&&Gf(r)){Sr=new Set;var s=go;if(Mo(r),r.edges===null&&r.first===null&&r.nodes===null&&r.teardown===null&&r.ac===null&&Ff(r),Sr?.size>0){var a=un;e!==null&&kl(e);var o=$r;$r=new Map(e);try{for(const c of Sr){if((c.f&(Mn|zn))!==0||pn?.is_skipped(c))continue;const f=[c];let d=c.parent;for(;d!==null;)Sr.has(d)&&(Sr.delete(d),f.push(d)),d=d.parent;for(let h=f.length-1;h>=0;h--){const p=f[h];(p.f&(Mn|zn))!==0||pn?.is_skipped(p)||Mo(p)}}}finally{$r=o,Sr?.clear(),un=a}}if(go!==s&&pn!==null&&ca!==null)for(const c of ca){var l=pn.current.get(c);l!==void 0&&l.wv>s&&(e??=new Map).set(c,l)}}ca?.clear()}return Sr=null,e}function k0(n,e){for(var t=n.next;t!==null&&(t.is_fork||!t.current.has(e));)t=t.next;return t}function B0(n,e){zf(),n.v=e.v,n.wv=e.wv,n.f=e.e?n.f|mi:n.f&~mi,(n.f&It)!==0&&(n.f|=Ri,No(n))}function xu(n,e){if(!(e!==0&&(n.f&ri)!==0&&n.wv<e)){ti(n,Ei);for(var t=n.first;t!==null;)xu(t,e),t=t.next}}function Gl(n,e){var t={f:0,v:n,reactions:null,equals:Sp,rv:0,wv:0};return t}function st(n,e){const t=Gl(n);return Kp(t),t}function G0(n,e=!1,t=!0){const i=Gl(n);return e||(i.equals=wp),Pa&&t&&rn!==null&&rn.l!==null&&(rn.l.s??=[]).push(i),i}function Tl(n){Ut!==null&&(!Bi||(Ut.f&Fl)!==0)&&La()&&(Ut.f&(It|Ai|Kr|Fl))!==0&&(nr===null||!nr.has(n))&&S0()}function ke(n,e,t=!1){return Tl(n),qr(n,e,t)}function qr(n,e,t=!1){let i=t?di(e):e;return Mu(n,i,El)}function Mu(n,e,t=null){var i=n.equals(e)&&(n.f&mi)===0,r=Xt?.get(n);if(!i||r!==void 0&&(r.e||!n.equals.call(r,e))){var s=or.ensure();(n.f&(It|En|Ri))===(It|En)&&lc(n),s.capture(n,e,i,!1,t),La()&&Ot!==null&&(Ot.f&Ei)!==0&&(Ot.f&(ri|wi))===0&&(yi===null?c_([n]):yi.push(n))}else Br&&Pp(n);return e}function Ud(n){qr(n,n.v+1)}function Ac(n){return(Xt?.get(n)??n).v}function Fd(n){var e=Br&&n.wv<=fc?un?.reverted_values.get(n):void 0;return(e??Xt?.get(n)??n).v}function di(n){if(typeof n!="object"||n===null||Rs in n||_p in n)return n;const e=Af(n);if(e!==Vv&&e!==Wv)return n;var t=new Map,i=hp(n),r=st(0),s=Cs,a=l=>{if(Cs===s)return l();var c=Ut,f=Cs;lr(null),zd(s);var d=l();return lr(c),zd(f),d};i&&t.set("length",st(n.length));var o=(l,c)=>a(()=>{var f=c?.writable?c.value:Yn,d=st(f);try{d.v=di(f)}catch{}return d});return new Proxy(n,{defineProperty(l,c,f){(!("value"in f)||f.configurable===!1||f.enumerable===!1||f.writable===!1)&&M0(),Tl(r);var d=t.get(c);return d===void 0?a(()=>{var h=st(f.value);return t.set(c,h),h}):qr(d,f.value,!0),!0},deleteProperty(l,c){Tl(r);var f=t.get(c);return f===void 0&&c in l&&(f=o(c,Zr(l,c)),t.set(c,f)),f!==void 0&&(qr(f,Yn),Ud(r)),!0},get(l,c,f){if(c===Rs)return n;var d=t.get(c),h=c in l;if(d===void 0&&(!h||Zr(l,c)?.writable)&&(d=a(()=>{var v=di(h?l[c]:Yn),x=st(v);return x}),t.set(c,d)),d!==void 0){var p=u(d);return p===Yn?void 0:p}return Reflect.get(l,c,f)},getOwnPropertyDescriptor(l,c){this.has?.(l,c);var f=Reflect.getOwnPropertyDescriptor(l,c),d=t.get(c);if(d!==void 0){var h=u(d);if(h===Yn)return;if(f&&"value"in f)f.value=h;else return{enumerable:!0,configurable:!0,value:h,writable:!0}}return f},has(l,c){if(c===Rs)return!0;var f=t.get(c),d=f===void 0&&Reflect.has(l,c);if(f!==void 0||(Ot!==null||Ut!==null)&&(!d||Zr(l,c)?.writable)){f===void 0&&(f=a(()=>{var p=d?di(l[c]):Yn,v=st(p);return v}),t.set(c,f));var h=u(f);return h!==Yn}return d},set(l,c,f,d){Tl(r);var h=t.get(c),p=c in l;if(i&&c==="length")for(var v=f;v<Ac(h);v+=1){var x=t.get(v+"");x===void 0&&v in l&&(x=o(v+"",Zr(l,v)),t.set(v+"",x)),x!==void 0&&qr(x,Yn)}var m=Zr(l,c);if(h===void 0)(!p||m?.writable)&&(h=o(c,m),qr(h,di(f)),t.set(c,h));else{p=Ac(h)!==Yn;var _=a(()=>di(f));qr(h,_)}if(m?.set&&m.set.call(d,f),!p){if(i&&typeof c=="string"){var y=t.get("length"),w=Number(c);Number.isInteger(w)&&w>=Ac(y)&&qr(y,w+1)}Ud(r)}return!0},ownKeys(l){u(r);var c=Reflect.ownKeys(l).filter(h=>{var p=t.get(h);return p===void 0||Fd(p)!==Yn});for(var[f,d]of t)Fd(d)!==Yn&&!(f in l)&&c.push(f);return c},setPrototypeOf(){y0()}})}var $i,Lp=Ep,Ip=Ep;function H0(){if($i===void 0){$i=window;var n=Element.prototype,e=Node.prototype,t=Text.prototype;Lp=Zr(e,"firstChild").get,Ip=Zr(e,"nextSibling").get,Pd(n)&&(n[hu]=void 0,n[gp]=null,n[pu]=void 0,n.__e=void 0),Pd(t)&&(t[mu]=void 0)}}function V0(n){return document.createTextNode(n)}function va(){return document.createTextNode("")}function Qi(n){return Lp.call(n)}function Do(n){return Ip.call(n)}function J(n,e){return Qi(n)}function Mt(n,e=!1){{var t=Qi(n);return Y0(t)&&zp(t)===""?Do(t):t}}function Xe(n,e=!1){return Qi(n)}function D(n,e=1,t=!1){let i=n;for(;e--;)i=Do(i);return i}function W0(n){n.textContent=""}function Np(){if($r===null)return!1;var n=Ot.f;return(n&Nr)!==0}function X0(n,e,t){return t?document.createElement(n,{is:t}):document.createElement(n)}function _o(){return document.createDocumentFragment()}function q0(n=""){return document.createComment(n)}function Dp(n,e,t=""){if(e.startsWith("xlink:")){n.setAttributeNS("http://www.w3.org/1999/xlink",e,t);return}return n.setAttribute(e,t)}function Y0(n){return n instanceof Comment}function Up(n){return n.nodeName}function If(n){return n.lastChild}function Fp(n){return n.parentNode}function Dr(n,e){return n.appendChild(e)}function cc(n,e){n.before(e)}function Op(n){n.remove()}function Z0(n,e){return n.removeChild(e)}function J0(n,e){n.nodeValue=e}function zp(n){return n.nodeValue}function K0(n,e){return n.getAttribute(e)}function Nf(n,e){n.removeAttribute(e)}function $0(n,e){n.innerHTML=e}function kp(n,e){return document.importNode(n,e)}function Q0(n,e,t,i){n.addEventListener(e,t,i)}function j0(n,e,t,i){n.removeEventListener(e,t,i)}function e_(n,e){n.style.cssText=e}function t_(n,e,t){n.classList.toggle(e,t)}function n_(n){var e=Ot;if(e===null)return n;if((e.f&Nr)===0&&(e.f&Is)===0)throw n;uc(n,e)}function uc(n,e){if(n===yp)throw n;if(!(e!==null&&(e.f&Mn)!==0)){for(;e!==null;){if((e.f&vp)!==0&&(e.f&(Mn|po))===0){if((e.f&Nr)===0)throw n;try{e.b.error(n);return}catch(t){n=t}}e=e.parent}throw n}}function Bp(n){Ot===null&&(Ut===null&&_0(),v0()),Br&&m0()}function i_(n,e){var t=e.last;t===null?e.last=e.first=n:(t.next=n,n.prev=t,e.last=n)}function kr(n,e){var t=Ot;t!==null&&(t.f&zn)!==0&&(n|=zn);var i={ctx:rn,deps:null,dv:null,edges:null,nodes:null,f:n|En|Pn,first:null,fn:e,last:null,next:null,parent:t,b:t&&t.b,prev:null,teardown:null,wv:0,ac:null,r:Rp},r=i;if((n&Is)!==0)co!==null?co.push(i):or.ensure().schedule(i,En);else if(e!==null){try{Mo(i)}catch(a){throw Vi(i),a}r.edges===null&&r.teardown===null&&r.nodes===null&&r.first===r.last&&(r.f&Io)===0&&(r=r.first,(n&Ai)!==0&&(n&ns)!==0&&r!==null&&(r.f|=ns))}if(r!==null&&(r.parent=t,t!==null&&i_(r,t),Ut!==null&&(Ut.f&It)!==0&&(n&wi)===0)){var s=Ut;(s.effects??=[]).push(r)}return i}function r_(){return Ut!==null&&!Bi}function s_(n){const e=kr(oc,null);return ti(e,Ei),e.teardown=n,e}function Tn(n){Bp();var e=Ot.f,t=!Ut&&(e&ri)!==0&&rn!==null&&!rn.i;if(t){var i=rn;(i.e??=[]).push(n)}else return Gp(n)}function Gp(n){return kr(Is,n)}function Hp(n){return Bp(),kr(oc,n)}function a_(n){or.ensure();const e=kr(wi|Io,n);return(t={})=>new Promise(i=>{t.outro?_a(e,()=>{Vi(e),i(void 0)}):(Vi(e),i(void 0))})}function Df(n){return kr(Is,n)}function Vp(n,e=0){return kr(oc|e,n)}function He(n,e=[],t=[],i=[]){R0(i,e,t,r=>{kr(oc,()=>{n(...r.map(u))})})}function Uo(n,e=0){var t=kr(Ai|e,n);return t}function jr(n){return kr(ri|Io,n)}function Wp(n){var e=n.teardown;if(e!==null){n.teardown=null;const t=Br,i=fc,r=un,s=Ut;Od(!0),lr(null);try{e.call(null)}catch(a){uc(a,n.parent)}finally{Od(t,i),vu(r),lr(s)}}}function Uf(n,e=!1){var t=n.first;for(n.first=n.last=null;t!==null;){var i=t.next;(t.f&wi)!==0?Xp(t):Vi(t,e),t=i}}function o_(n){for(var e=n.first;e!==null;){var t=e.next;(e.f&wi)!==0?(Ff(e),Xp(e)):(e.f&ri)===0&&Vi(e),e=t}}function Xp(n){n.parent=n.prev=n.next=null,N0(n)}function Vi(n,e=!0){var t=!1;try{(e||(n.f&Jv)!==0)&&n.nodes!==null&&n.nodes.end!==null&&(l_(n.nodes.start,n.nodes.end),t=!0),n.f|=po,Uf(n,e&&!t),Hf(n);var i=n.nodes&&n.nodes.t;if(i!==null)for(const s of i)s.stop();Wp(n)}finally{}n.f^=po,n.f|=Mn;var r=n.parent;r!==null&&r.first!==null&&Ff(n),n.next=n.prev=n.teardown=n.ctx=n.deps=n.dv=n.edges=n.fn=n.nodes=n.ac=n.b=n.r=null}function l_(n,e){for(;n!==null;){var t=n===e?null:Do(n);Op(n),n=t}}function Ff(n){var e=n.parent,t=n.prev,i=n.next;t!==null&&(t.next=i),i!==null&&(i.prev=t),e!==null&&(e.first===n&&(e.first=i),e.last===n&&(e.last=t))}function _a(n,e,t=!0){var i=[];n.f|=Rf,qp(n,i,!0);var r=()=>{t&&Vi(n),e&&e()},s=i.length;if(s>0){var a=un,o=()=>{if(!--s){var c=un;try{a&&(a.derived_cache.clear(),vu(a)),r()}finally{a&&vu(c)}}};for(var l of i)l.out(o)}else r()}function qp(n,e,t){if((n.f&zn)===0){n.f^=zn;var i=n.nodes&&n.nodes.t;if(i!==null)for(const o of i)(o.is_global||t)&&e.push(o);for(var r=n.first;r!==null;){var s=r.next;if((r.f&wi)===0){var a=(r.f&ns)!==0||(r.f&ri)!==0&&(n.f&Ai)!==0;qp(r,e,a?t:!1)}r=s}}}function Hl(n){n.f&=~Rf,Yp(n,!0)}function Yp(n,e){if((n.f&Rf)===0&&(n.f&zn)!==0){n.f^=zn;var t=Tp;((n.f&Ei)===0||t)&&or.ensure().schedule(n,Si);for(var i=n.first;i!==null;){var r=i.next,s=(i.f&ns)!==0||(i.f&ri)!==0;Yp(i,s?e:!1),i=r}var a=n.nodes&&n.nodes.t;if(a!==null)for(const o of a)(o.is_global||e)&&o.in()}}function Zp(n,e){if(n.nodes)try{for(var t=n.nodes.start,i=n.nodes.end;t!==null;){var r=t===i?null:Do(t);Dr(e,t),t=r}}finally{}}function Of(n){var e=Ut,t=Ot;lr(null),is(null);try{return n()}finally{lr(e),is(t)}}let Br=!1,fc=0;function Od(n,e=go){Br=n,fc=e}let Jp={v:void 0,wv:0,e:!1,assigned:!1},Ut=null,Bi=!1;function lr(n){Ut=n}let Ot=null;function is(n){Ot=n}let nr=null;function Kp(n){Ut!==null&&((Ut.f&pa)!==0||(Ut.f&It)!==0)&&(nr??=new Set).add(n)}let fn=null,pi=0,ua=null,yi=null;function c_(n){yi=n}let go=1,Es=0,Cs=Es;function zd(n){Cs=n}let ir=0,Ti=null,xo=0;function zf(){ir!==0&&(Ti?.clear(),xo++)}function u_(){ir=0,Ti=null}function f_(n){if(Ti!==null){var e=Ti.get(n);if(e&&e.entry.wv===e.wv)return e.entry}}function d_(n,e,t){Ti!==null&&t===xo&&Ti.set(n,{entry:e,wv:e.wv})}function kf(n=!1){return n||zf(),++go}function $p(n){return Xt===null?(vo(n),n.wv):(n.f&It)!==0?zl(n).wv:(Xt.get(n)??n).wv}function Vl(n,e){if(n!==null){ir!==0&&Xt!==null&&(ir+=e.length,ir>1e5&&(Ti??=new Map));for(var t=0;t<e.length;t++)if($p(n[t])!==e[t])return!1}return!0}function Bf(n,e,t=null){if(n!==null)for(var i=0;i<n.length;i++){var r=n[i];if((r.f&It)===0){if($p(r)>e)return!0;continue}var s=r;if(Xt===null?vo(r):s=zl(r),s.wv>e){var a=s===r?(r.f&Ri)!==0:!("dv"in s);if(a)return!0;if(t===null)t=new Set;else if(t.has(s))continue;if(Bf(s.deps,e,t))return!0;t.add(s)}}return!1}function Qp(n){return(n.f&(Ai|Kr))!==0&&si?.get_record(n)||n}function Gf(n){var e=n.f;if((e&(En|Si))===0)return!1;if((e&Ri)!==0){if(Bf(n.deps,n.wv))return!0}else{if((e&En)!==0)return!0;var t=Qp(n),i=t.deps,r=t.dv;if(r===null)return!0;if(Xt===null){var s=ir!==0,a=xo;if(s&&(ir+=r.length,ir>1e5&&(Ti??=new Map,(e&Pn)===0&&Ti.get(n)===null)))return!1;for(var o=0,l=r.length;o<l;o++){var c=i[o];if(vo(c),c.wv!==r[o])return!0}s&&(e&(Pn|It))===It&&a===xo&&Ti?.set(n,null)}else if(!Vl(i,r))return!0}return(e&Pn)!==0&&ti(n,Ei),!1}function jp(n,e,t){var i=n.reactions;if(i!==null&&!(nr!==null&&nr.has(n)))for(var r=t===void 0?En:Si,s=0;s<i.length;s++){var a=i[s];if((a.f&It)!==0){var o=a;if(t??=new Set,t.has(o))continue;t.add(o),jp(o,e,t)}else e===a&&or.ensure().schedule(e,r)}}let aa=null;function kd({deps:n,dv:e}){return e===null||e.some((t,i)=>n[i].wv!==t)}function h_(n){return(n&Kr)===0&&(n&(Ai|Nr))!==(Ai|Nr)?!1:si!==null&&si===pn}function em(n){var e=fn,t=pi,i=ua,r=yi,s=Ut,a=nr,o=rn,l=Bi,c=Cs,f=n.f;fn=null,pi=0,ua=null,yi=null,Ut=(f&(ri|wi))===0?n:null,nr=null,Ol(n.ctx),Bi=!1,Cs=++Es;var d=aa;aa=null;try{n.f|=pa;var h=n.fn,p=h();if(n.f|=Nr,Bd(n,f,p,!1),La()&&yi!==null&&!Bi&&(fn!==null||pi>0)&&(n.f&(It|Si|En))===0)for(var v=0;v<yi.length;v++)jp(yi[v],n);if(s!==null&&s!==n){if(Es++,s.deps!==null)for(let m=0;m<t;m+=1)s.deps[m].rv=Es;if(e!==null)for(const m of e)m.rv=Es;yi!==null&&(r===null?r=yi:r.push(...yi))}return p}catch(m){var x=m;try{x=n_(m)}finally{Bd(n,f,x,x===m)}return x}finally{aa?.signal,n.f^=pa,fn=e,pi=t,ua=i,yi=r,Ut=s,nr=a,Ol(o),Bi=l,Cs=c,aa=d}}function Bd(n,e,t,i){var r=n.deps,s=pi+(fn===null?0:fn.length),a=n.dv;if((n.f&Mn)===0){if((e&It)!==0&&Br){for(var o=0,l=0;l<s;l++){var c=l<pi?r[l]:fn[l-pi];o=Math.max(o,lm(c))}Jp={v:t,wv:o,e:i,assigned:(e&Ri)!==0};return}if((e&It)!==0&&Xt===null&&Qr!==null&&Qr.next!==null&&nm(n,e),fn===null&&Xt===null&&a!==null&&s===r?.length&&n.edges===r&&(e&(Ai|Kr))===0){for(var f=0;f<s;f++)a[f]=r[f].wv;a.length!==s&&(a.length=s),(e&It)!==0&&tm(n,t,i);return}p_(n,e,s,t,i)}}function tm(n,e,t){var i=n.f&~Ri;(t||(i&mi)!==0||!n.equals(e))&&(n.v=e,n.wv=kf(!0),i=t?i|mi:i&~mi),n.f=i,No(n)}function p_(n,e,t,i,r){var s=h_(e);if(Xt!==null&&(e&It)!==0){var a=Xt.get(n);a!==void 0&&a.wv!==n.wv&&(s=!0)}var o=n.deps,l=o;(fn!==null||pi!==o?.length)&&(l=pi===0?fn:o.slice(0,pi).concat(fn??[]));for(var c=!s&&Xt===null&&n.dv!==null?n.dv:[],f=0;f<t;f++){var d=l[f];c[f]=m_(d),Xt!==null&&(e&It)!==0&&(c[f]!==d.wv||(d.f&(It|Ei))===It)&&(s=!0)}c.length!==t&&(c.length=t),!s&&Xt!==null&&(e&It)!==0&&nm(n,e);var h=s||rm(n),p=r_()&&(n.f&Pn)!==0,v=n.edges;if(s&&v!==null){if(fn!==null){n.edges=v=v.slice();for(d of fn)Ca.call(v,d)||(v.push(d),p&&(d.reactions??=[]).push(n))}}else if(!h&&v===o){if(v!==null)for(f=pi;f<v.length;f++)Wl(n,v[f]);if(p&&fn!==null)for(d of fn)(d.reactions??=[]).push(n);n.edges=l}else{var x=new Set(l);if(h)for(var m=Qr;m!==null;m=m.next)for(d of m.records?.get(n)?.deps??[])x.add(d);var _=h?Array.from(x):l;for(d of v??[])x.delete(d)||Wl(n,d);if(p)for(d of x)(d.reactions??=[]).push(n);n.edges=_}if(s){var y=si;(y.records??=new Map).set(n,(e&It)!==0?{deps:l,dv:c,v:i,e:r,wv:v_(n,y,i,r),ac:aa}:{deps:l,dv:c,ac:aa})}else n.deps=l,n.dv=c,(e&It)!==0&&(tm(n,i,r),si?.records?.delete(n))}function nm(n,e){var t=n.dv;if(!(t===null||t.length===0||(e&Ri)!==0))for(var i,r=Qr;r!==null;r=r.next)r!==si&&!r.records?.has(n)&&(i??={deps:n.deps,dv:t.slice(),v:n.v,wv:n.wv,e:(e&mi)!==0},(r.records??=new Map).set(n,i))}function m_(n){if(Xt===null)return n.wv;if((n.f&It)!==0){var e=ws,t=e.get(n);return t!==void 0?t.wv:ua?.get(n)??-1}return(Xt.get(n)??n).wv}function v_(n,e,t,i){if(!i){var r=e.get_record(n);if(r!==void 0&&!r.e&&n.equals.call(r,t))return r.wv;if((n.f&mi)===0&&n.equals(t))return n.wv}return kf(!0)}function im(n,e){if(n.deps=e.deps,n.dv=(n.f&It)!==0?e.dv.slice():e.dv,(n.f&It)!==0){var t=n;t.v=e.v,t.wv=e.wv,t.f=(e.e?t.f|mi:t.f&~mi)&~Ri,No(t)}n.ac=e.ac??null,e.ac=null}function rm(n){for(var e=Qr;e!==null;e=e.next)if(e.records?.has(n))return!0;return!1}function __(n){var e=n.edges,t=n.deps;if(!(e===t||rm(n))){for(var i of e)(t===null||!Ca.call(t,i))&&Wl(n,i);n.edges=t}}function sm(n,e){var t=n.reactions??=[];Ca.call(t,e)||t.push(e)}function Wl(n,e){let t=e.reactions;if(t!==null){var i=Hv.call(t,n);if(i!==-1){var r=t.length-1;r===0?t=e.reactions=null:(t[i]=t[r],t.pop())}}if(t===null&&(e.f&It)!==0&&(fn===null||!Ca.call(fn,e))){var s=e;(s.f&Pn)!==0&&(s.f^=Pn,ws?.delete(s)),s.v!==Yn&&No(s),L0(s),Hf(s)}}function Hf(n){var e=n.edges;if(e!==null)for(var t=0;t<e.length;t++)Wl(n,e[t])}function Mo(n){var e=n.f;if((e&Mn)===0){ti(n,Ei);var t=Ot;Ot=n;try{if((e&(Ai|Zv))!==0?o_(n):Uf(n),Wp(n),(n.f&Mn)!==0)return;var i=em(n);n.teardown=typeof i=="function"?i:null,(e&(ri|wi))===0&&(n.wv=go);var r;dp&&w0&&(n.f&En)!==0&&n.edges}finally{Ot=t}}}async function cr(){await Promise.resolve(),U0()}function u(n){var e=n.f,t=(e&It)!==0,i=!1,r=null;if(Ut!==null&&!Bi){var s=Ot!==null&&(Ot.f&Mn)!==0;if(!s&&(nr===null||!nr.has(n))){i=t&&(n.f&Pn)===0&&(Ut.f&Pn)!==0;var a=Ut.deps;if((Ut.f&pa)!==0)n.rv<Es&&(n.rv=Es,fn===null&&a!==null&&a[pi]===n?pi++:fn===null?fn=[n]:fn.push(n));else{r=Ut;var o=Ut.edges;(o===null||!Ca.call(o,n))&&(Ut.edges=o===null?[n]:[...o,n]),sm(n,Ut)}}}if(Br){var l=om(n);if(l!==void 0){if(l.e)throw l.v;return l.v}}var c;if(t){var f=n,d=(f.f&Nr)===0;if(i&&(f.f|=Pn),(e&Pn)===0&&!d&&ir===0){ir=1;try{Xt===null?vo(f):c=zl(f)}finally{u_()}}else Xt===null?vo(f):c=zl(f);if(c!==void 0&&(f.f&Pn)===0&&Ut!==null&&!Bi&&(Ut.f&pa)!==0){var h=(ua??=new Map).get(f);ua.set(f,h===void 0||h===c.wv?c.wv:-1)}i&&!d&&(Cp(f),am(f))}else Xt!==null&&(c=Xt.get(n));if(r!==null&&g_(r,n,c===void 0?n.wv:c.wv),c!==void 0&&c!==n){if(c.e)throw c.v;return c.v}if((n.f&mi)!==0)throw n.v;return n.v}function g_(n,e,t){var i=Qp(n),r=i.deps;i.dv!==null&&(r===null||!Ca.call(r,e))&&(i.deps=r===null?[e]:[...r,e],i.dv.push(t))}function am(n){if(n.f|=Pn,n.edges!==null)for(const e of n.edges)sm(e,n),(e.f&It)!==0&&(e.f&Pn)===0&&(Cp(e),am(e))}function om(n){var e=n.wv>fc?void 0:un?.reverted_values.get(n);if((n.f&It)===0)return e;var t=n,i=(un??kl()).derived_cache,r=i.get(t);if(r!==void 0)return r;var s=e??Xt?.get(t),a=s===void 0?(t.f&Ri)!==0:s.assigned,o=s===void 0&&!a?t.dv:null,l=t.deps??[],c=a||o!==null,f=o?.length??l.length;s??={v:t.v,wv:t.wv,e:(t.f&mi)!==0,assigned:(t.f&Ri)!==0};for(var d=0;c&&d<f;d++){var h=lm(l[d]);c=o===null?h<=s.wv:h===o[d]}return c?r=s:(lc(t),r=Jp,s.wv<r.wv&&!s.e&&!r.e&&t.equals.call(s,r.v)&&(r.wv=s.wv)),i.set(t,r),r}function lm(n){return(om(n)??Xt?.get(n)??n).wv}function $n(n){var e=Bi;try{return Bi=!0,n()}finally{Bi=e}}function cm(n){if(!(typeof n!="object"||!n||n instanceof EventTarget)){if(Rs in n)yu(n);else if(!Array.isArray(n))for(let e in n){const t=n[e];typeof t=="object"&&t&&Rs in t&&yu(t)}}}function yu(n,e=new Set){if(typeof n=="object"&&n!==null&&!(n instanceof EventTarget)&&!e.has(n)){e.add(n),n instanceof Date&&n.getTime();for(let i in n)try{yu(n[i],e)}catch{}const t=Af(n);if(t!==Object.prototype&&t!==Array.prototype&&t!==Map.prototype&&t!==Set.prototype&&t!==Date.prototype){const i=mp(t);for(let r in i){const s=i[r].get;if(s)try{s.call(n)}catch{}}}}}const x_=["touchstart","touchmove"];function M_(n){return x_.includes(n)}const to=Symbol("events"),Al=Symbol("propagation stopped at"),um=new Set,Su=new Set;function y_(n,e,t,i={}){function r(...s){var a=s[0];if(i.capture||bu.call(e,a),i.capture||a[Al]!==e)return Of(()=>t?.call(this,a))}return Q0(e,n,r,i),r}function An(n,e,t,i,r){var s={capture:i,passive:r},a=y_(n,e,t,s);(e===document.body||e===window||e===document||e instanceof HTMLMediaElement)&&s_(()=>{j0(e,n,a,s)})}function sn(n,e,t){(e[to]??={})[n]=t}function Ln(n){for(var e=0;e<n.length;e++)um.add(n[e]);for(var t of Su)t(n)}const Ho=new Map;function S_(n){var e=new Set,t=i=>{for(var r=0;r<i.length;r++){var s=i[r];if(!e.has(s)){e.add(s);var a=M_(s);for(const c of[n,document]){var o=Ho.get(c);o===void 0&&(o=new Map,Ho.set(c,o));var l=o.get(s);l===void 0?(c.addEventListener(s,bu,{passive:a}),o.set(s,1)):o.set(s,l+1)}}}};return t(ac(um)),Su.add(t),()=>{for(var i of e)for(const a of[n,document]){var r=Ho.get(a),s=r.get(i);--s==0?(a.removeEventListener(i,bu),r.delete(i),r.size===0&&Ho.delete(a)):r.set(i,s)}Su.delete(t)}}let Rc=null,Cc=!1;function bu(n){var e=this,t=n.cancelBubble;if(!(t&&n[Al]===e)){t||delete n[Al];var i=e.ownerDocument,r=n.type,s=n.composedPath?.()||[],a=s[0]||n.target;Rc=n,Cc||(Cc=!0,setTimeout(()=>{Cc=!1,Rc=null}));var o=0,l=Rc===n&&n[to];if(l){var c=s.indexOf(l);if(c!==-1&&(e===document||e===window)){n[to]=e;return}var f=s.indexOf(e);if(f===-1)return;c<=f&&(o=c)}if(a=s[o]||n.target,a!==e){pp(n,"currentTarget",{configurable:!0,get(){return a||i}});var d=Ut,h=Ot;lr(null),is(null);try{for(var p,v=[];a!==null&&a!==e;){try{var x=a[to]?.[r];x!=null&&(!a.disabled||n.target===a)&&x.call(a,n)}catch(m){p?v.push(m):p=m}if(n.cancelBubble){t||(n[Al]=e);break}o++,a=o<s.length?s[o]:null}if(p){for(let m of v)queueMicrotask(()=>{throw m});throw p}}finally{a=null,n[to]=e,delete n.currentTarget,lr(d),is(h)}}}}const b_=globalThis?.window?.trustedTypes&&globalThis.window.trustedTypes.createPolicy("svelte-trusted-html",{createHTML:n=>n});function w_(n){return b_?.createHTML(n)??n}function fm(n){var e=X0("template");return $0(e,w_(n.replaceAll("<!>","<!---->"))),e.content}function ga(n,e){var t=Ot;t.nodes===null&&(t.nodes={start:n,end:e,a:null,t:null})}function Pe(n,e){var t=(e&Mp)!==0,i,r=!n.startsWith("<!>");return()=>{i===void 0&&(i=fm(r?n:"<!>"+n),t||(i=Qi(i)));var s=kp(i,!0);if(t){var a=Qi(s),o=If(s);ga(a,o)}else ga(s,s);return s}}function E_(n,e,t="svg"){var i=!n.startsWith("<!>"),r=(e&Mp)!==0,s=`<${t}>${i?n:"<!>"+n}</${t}>`,a;return()=>{if(!a){var o=fm(s),l=Qi(o);if(r)for(a=_o();Qi(l);)Dr(a,Qi(l));else a=Qi(l)}var c=kp(a,!0);if(r){var f=Qi(c),d=If(c);ga(f,d)}else ga(c,c);return c}}function ht(n,e){return E_(n,e,"svg")}function wu(n=""){{var e=V0(n+"");return ga(e,e),e}}function Yt(){var n=_o(),e=q0(""),t=va();return Dr(n,e),Dr(n,t),ga(e,t),n}function Z(n,e){n!==null&&cc(n,e)}var T_=ns|Io;class A_{parent;is_pending=!1;transform_error;#n;#o=null;#e;#i;#r;#s=null;#t=null;#a=null;#c=null;local_pending_count=0;#E=!1;#u=[];effect_pending=null;effect_pending_subscriber=null;constructor(e,t,i,r){this.#n=e,this.#e=t,this.#i=s=>{var a=Ot;a.b=this,a.f|=vp,i(s)},this.parent=Ot.b,this.transform_error=r??this.parent?.transform_error??(s=>s),this.#r=Uo(()=>{this.#v()},T_)}#p(){try{this.#s=jr(()=>this.#i(this.#n))}catch(e){this.error(e)}}#d(e){const t=this.#e.failed,{reset:i,invoke_onerror:r}=this.#m(e);mo(r),t&&(this.#a=jr(()=>{t(this.#n,()=>e,()=>i)}))}#m(e){var t=!1,i=!1;const r=()=>{if(!this.#f()){if(t){d0();return}t=!0,i&&b0(),this.#a!==null&&_a(this.#a,()=>{this.#a=null}),this.#_(()=>{this.#v()})}};return{reset:r,invoke_onerror:()=>{if(!this.#f())try{i=!0,this.#e.onerror?.(e,r),i=!1}catch(a){uc(a,this.#r&&this.#r.parent)}}}}#f(){return(this.#r.f&(Mn|po))!==0}#M(){this.#e.pending}#v(){try{this.local_pending_count=0,this.#s=jr(()=>{this.#i(this.#n)});const i=Tp?this.#e.pending:void 0;var e=or.ensure(),t;i&&this.is_ready(e)}catch(i){this.error(i)}}defer_effect(e){this.#u.push(e)}#_(e){var t=Ot,i=Ut,r=rn;is(this.#r),lr(this.#r),Ol(this.#r.ctx);try{return or.ensure(),e()}finally{is(t),lr(i),Ol(r)}}is_ready(e){return e.is_boundary_ready(this.#s)}reveal(){if(this.is_pending=!1,this.#t&&_a(this.#t,()=>{this.#t=null}),this.#c)try{cc(this.#n,this.#c),this.#c=null}finally{}}queue_effects(e){for(const t of this.#u)ti(t,En),e.push(t);this.#u.length=0}update_effect_pending(e){}error(e){throw e}#y(e){}}let Eu=!0;function We(n,e){var t=e==null?"":typeof e=="object"?`${e}`:e;t!==(n[mu]??=zp(n))&&(n[mu]=t,J0(n,`${t}`))}function R_(n,e){return C_(n,e)}function C_(n,e){return P_(n,e)}function P_(n,{target:e,anchor:t,props:i={},events:r,context:s,intro:a=!0,transformError:o,renderer:l}){var c=void 0,f=a_(()=>{var d=t??Dr(e,va());new A_(d,{pending:()=>{}},p=>{Rt({});var v=rn;s&&(v.c=s),r&&(i.$$events=r),Eu=a,c=n(p,i)||Pf(),Eu=!0,Ct()},o);var h=l?null:S_(e);return()=>{if(h?.(),d!==t){var p=Fp(d);p&&Z0(p,d)}}});return L_.set(c,f),c}let L_=new WeakMap;class Vf{anchor;#n=new Map;#o=new Map;#e=new Map;#i=new Set;#r=!0;#s=null;constructor(e,t=!0){this.anchor=e,this.#r=t,this.#s=Rp}#t=e=>{if(this.#n.has(e))try{var t=this.#n.get(e),i=this.#o.get(t);if(i)Hl(i),this.#i.delete(t);else{var r=this.#e.get(t);r&&(Hl(r.effect),this.#o.set(t,r.effect),this.#e.delete(t),Op(If(r.fragment)),cc(this.anchor,r.fragment),i=r.effect,i.f&=~Jn)}this.#a(e);for(const[s,a]of this.#o){if(s===t||this.#i.has(s))continue;const o=()=>{if(Array.from(this.#n.values()).includes(s)){var c=_o();Zp(a,c),Dr(c,va()),this.#e.set(s,{effect:a,fragment:c})}else Vi(a);this.#i.delete(s),this.#o.delete(s)};this.#r||!i?(this.#i.add(s),_a(a,o,!1)):o()}}finally{}};#a=e=>{for(const i of this.#n.keys())(i===e||!i.linked)&&this.#n.delete(i);const t=Array.from(this.#n.values());for(const[i,r]of this.#e)t.includes(i)||(Vi(r.effect),this.#e.delete(i))};ensure(e,t){var i=pn,r=Np();if(t&&!this.#o.has(e)&&!this.#e.has(e))if(r){var s=_o(),a=va();Dr(s,a);var o=jr(()=>t(a));o.f|=Jn,i.unskip_new_effect(o),this.#e.set(e,{effect:o,fragment:s})}else this.#o.set(e,jr(()=>t(this.anchor)));if(this.#n.set(i,e),r){for(const[c,f]of this.#o)c===e?i.unskip_effect(f):i.skip_effect(f);for(const[c,f]of this.#e)c===e?i.unskip_effect(f.effect):i.skip_effect(f.effect);i.oncommit(this.#t),i.ondiscard(this.#a)}else if(this.#t(i),i!==null&&i.has_skipped_branches){var l=this.#o.get(e);l!==void 0&&i.unskip_effect(l)}}}function Ze(n,e,t=!1){var i=new Vf(n),r=t?ns:0;function s(a,o){i.ensure(a,o)}Uo(()=>{var a=!1;e((o,l=0)=>{a=!0,s(l,o)}),a||s(-1,null)},r)}const I_=Symbol("NaN");function dc(n,e,t){var i=new Vf(n),r=!La();Uo(()=>{var s=e();s!==s&&(s=I_),r&&s!==null&&typeof s=="object"&&(s={}),i.ensure(s,t)})}const Gd=[...` 	
\r\f \v\uFEFF`];function N_(n,e,t){var i=n==null?"":""+n;if(e&&(i=i?i+" "+e:e),t){for(var r of Object.keys(t))if(t[r])i=i?i+" "+r:r;else if(i.length)for(var s=r.length,a=0;(a=i.indexOf(r,a))>=0;){var o=a+s;(a===0||Gd.includes(i[a-1]))&&(o===i.length||Gd.includes(i[o]))?i=(a===0?"":i.substring(0,a))+i.substring(o+1):a=o}}return i===""?null:i}function D_(n,e){return n==null?null:String(n)}function $t(n,e){return e}function U_(n,e,t){for(var i=[],r=e.length,s,a=0;a<r;a++){let f=e[a];_a(f,()=>{if(s){if(s.pending.delete(f),s.done.add(f),s.pending.size===0){var d=n.outrogroups;Tu(n,ac(s.done)),d.delete(s),d.size===0&&(n.outrogroups=null)}}else i.push(f)},!1)}if(i.length===r){var o=t!==null&&n.pending.size===0;if(o){var l=t,c=Fp(l);W0(c),Dr(c,l),n.items.clear()}Tu(n,e,!o)}else{s={pending:new Set(e),done:new Set(i)};for(const f of i)s.pending.delete(f);(n.outrogroups??=new Set).add(s)}}function dm(n){var e=new Set;for(const t of n.pending.values())for(const i of t)e.add(n.items.get(i).e);return e}function Tu(n,e,t=!0){for(var i=n.pending.size>0?dm(n):void 0,r=0;r<e.length;r++){var s=e[r];if(i?.has(s)){s.f|=Jn;const a=_o();Zp(s,a),s!==n.effect.last&&(zi(n,s.prev,s.next),zi(n,n.effect.last,s),zi(n,s,null))}else Vi(e[r],t)}}function F_(n,e){if(n.outrogroups!==null){for(const t of n.outrogroups)if(t.pending.has(e)||t.done.has(e))return!0}return!1}var Hd=new WeakMap,Vd={};function Wd(){var n=Hd.get(Vd);if(n)return n;var e=va();return Hd.set(Vd,e),e}function ft(n,e,t,i,r,s=null){var a=n,o=new Map,l=(e&xp)!==0;if(l){var c=n;a=Dr(c,va())}var f=null,d=Lf(()=>{var w=t();return hp(w)?w:w==null?[]:ac(w)}),h=new Map,p=!0;function v(w){if((y.effect.f&Mn)===0){try{y.pending.delete(w);var S=u(d);y.fallback=f,O_(y,S,a,e,i),f!==null&&(S.length===0?(f.f&Jn)===0?Hl(f):(f.f^=Jn,no(f,null,a)):_a(f,()=>{f=null}))}finally{}m()}}function x(w){y.pending.delete(w),(y.effect.f&Mn)===0&&m()}function m(){for(var w,S=y.effect.last;S!==null;){var A=S.prev;if((S.f&ri)!==0&&S!==f){if((S.f&Jn)===0)break;w??=dm(y),!w.has(S)&&!F_(y,S)&&Vi(S)}S=A}}var _=Uo(()=>{for(var w=u(d),S=w.length,A=new Set,T=pn,g=Np(),E=0;E<S;E+=1){var z=w[E],C=i(z,E),L=p?null:o.get(C);L?(L.v&&Mu(L.v,z),L.i&&Mu(L.i,E),g&&T.unskip_effect(L.e)):(L=z_(o,p?a:Wd(),z,C,E,r,e,t),p||(L.e.f|=Jn,g&&T.unskip_new_effect(L.e)),o.set(C,L)),A.add(C)}if(S===0&&s&&!f&&(p?f=jr(()=>s(a)):(f=jr(()=>s(Wd())),f.f|=Jn,g&&T.unskip_new_effect(f))),g&&f!==null&&(S===0?T.unskip_effect(f):T.skip_effect(f)),S>A.size&&p0(),!p){if(h.set(T,A),g){for(const[U,F]of o)A.has(U)||T.skip_effect(F.e);T.oncommit(v),T.ondiscard(x)}else if(v(T),T!==null&&T.has_skipped_branches){for(const U of A){var k=o.get(U);k!==void 0&&T.unskip_effect(k.e)}S===0&&f!==null&&T.unskip_effect(f)}}u(d)}),y={effect:_,flags:e,items:o,pending:h,outrogroups:null,fallback:f};p=!1}function Ga(n){for(;n!==null&&(n.f&ri)===0;)n=n.next;return n}function O_(n,e,t,i,r){var s=(i&e0)!==0,a=e.length,o=n.items,l=Ga(n.effect.first),c,f=null,d,h=[],p=[],v,x,m,_;if(s)for(_=0;_<a;_+=1)v=e[_],x=r(v,_),m=o.get(x).e,(m.f&Jn)===0&&(m.nodes?.a?.measure(),(d??=new Set).add(m));for(_=0;_<a;_+=1){if(v=e[_],x=r(v,_),m=o.get(x).e,n.outrogroups!==null)for(const L of n.outrogroups)L.pending.delete(m),L.done.delete(m);if((m.f&zn)!==0&&(Hl(m),s&&(m.nodes?.a?.unfix(),(d??=new Set).delete(m))),(m.f&Jn)!==0)if(m.f^=Jn,m===l)no(m,null,t);else{var y=f?f.next:l;m===n.effect.last&&(n.effect.last=m.prev),m.prev&&(m.prev.next=m.next),m.next&&(m.next.prev=m.prev),zi(n,f,m),zi(n,m,y),no(m,y,t),f=m,h=[],p=[],l=Ga(f.next);continue}if(m!==l){if(c!==void 0&&c.has(m)){if(h.length<p.length){var w=p[0],S;f=w.prev;var A=h[0],T=h[h.length-1];for(S=0;S<h.length;S+=1)no(h[S],w,t);for(S=0;S<p.length;S+=1)c.delete(p[S]);zi(n,A.prev,T.next),zi(n,f,A),zi(n,T,w),l=w,f=T,_-=1,h=[],p=[]}else c.delete(m),no(m,l,t),zi(n,m.prev,m.next),zi(n,m,f===null?n.effect.first:f.next),zi(n,f,m),f=m;continue}for(h=[],p=[];l!==null&&l!==m;)(c??=new Set).add(l),p.push(l),l=Ga(l.next);if(l===null)continue}(m.f&Jn)===0&&h.push(m),f=m,l=Ga(m.next)}if(n.outrogroups!==null){for(const L of n.outrogroups)L.pending.size===0&&(Tu(n,ac(L.done)),n.outrogroups?.delete(L));n.outrogroups.size===0&&(n.outrogroups=null)}if(l!==null||c!==void 0){var g=[];if(c!==void 0)for(m of c)(m.f&zn)===0&&g.push(m);for(;l!==null;)(l.f&zn)===0&&l!==n.fallback&&g.push(l),l=Ga(l.next);var E=g.length;if(E>0){var z=(i&xp)!==0&&a===0?t:null;if(s){for(_=0;_<E;_+=1){var C=g[_].nodes?.a;C?.measure(),C?.capture_size()}for(_=0;_<E;_+=1)g[_].nodes?.a?.set_position();for(_=0;_<E;_+=1)g[_].nodes?.a?.set_transform()}U_(n,g,z)}}s&&mo(()=>{if(d!==void 0)for(m of d)m.nodes?.a?.apply()})}function z_(n,e,t,i,r,s,a,o){var l=(a&Qv)!==0?(a&t0)===0?G0(t,!1,!1):Gl(t):null,c=(a&jv)!==0?Gl(r):null;return{v:l,i:c,e:jr(()=>(s(e,l??t,c??r,o),()=>{n.delete(i)}))}}function no(n,e,t){if(n.nodes)for(var i=n.nodes.start,r=n.nodes.end,s=e&&(e.f&Jn)===0?e.nodes.start:t;i!==null;){var a=Do(i);if(cc(s,i),i===r)return;i=a}}function zi(n,e,t){e===null?n.effect.first=t:e.next=t,t===null?n.effect.last=e:t.prev=e}function k_(n,e,t){var i=new Vf(n);Uo(()=>{var r=e()??null;i.ensure(r,r&&(s=>t(s,r)))},ns)}const B_=()=>performance.now(),br={tick:n=>requestAnimationFrame(n),now:()=>B_(),tasks:new Set};function hm(){const n=br.now();br.tasks.forEach(e=>{e.c(n)||(br.tasks.delete(e),e.f())}),br.tasks.size!==0&&br.tick(hm)}function G_(n){let e;return br.tasks.size===0&&br.tick(hm),{promise:new Promise(t=>{br.tasks.add(e={c:n,f:t})}),abort(){br.tasks.delete(e)}}}function Vo(n,e){Of(()=>{n.dispatchEvent(new CustomEvent(e))})}function H_(n){if(n==="float")return"cssFloat";if(n==="offset")return"cssOffset";if(n.startsWith("--"))return n;const e=n.split("-");return e.length===1?e[0]:e[0]+e.slice(1).map(t=>t[0].toUpperCase()+t.slice(1)).join("")}function Pc(n){const e={},t=n.split(";");for(const i of t){const[r,s]=i.split(":");if(!r||s===void 0)break;const a=H_(r.trim());e[a]=s.trim()}return e}const V_=n=>n;function Ci(n,e,t,i){var r=(n&o0)!==0,s=(n&l0)!==0,a=r&&s,o=(n&c0)!==0,l=a?"both":r?"in":"out",c,f=e.inert,d=e.style.overflow,h,p;function v(){return Of(()=>c??=t()(e,i?.()??{},{direction:l}))}var x={is_global:o,in(){if(e.inert=f,!r){p?.abort(),p?.reset?.();return}s||h?.abort(),h=Au(e,v(),p,1,()=>{Vo(e,"introstart")},()=>{Vo(e,"introend"),h?.abort(),h=c=void 0,e.style.overflow=d})},out(w){if(!s){w?.(),c=void 0;return}e.inert=!0,p=Au(e,v(),h,0,()=>{Vo(e,"outrostart")},()=>{Vo(e,"outroend"),w?.()})},stop:()=>{h?.abort(),p?.abort()}},m=Ot;if((m.nodes.t??=[]).push(x),r&&Eu){var _=o;if(!_){for(var y=m.parent;y&&(y.f&ns)!==0;)for(;(y=y.parent)&&(y.f&Ai)===0;);_=!y||(y.f&Nr)!==0}_&&Df(()=>{$n(()=>x.in())})}}function Au(n,e,t,i,r,s){var a=i===1,o=!1;if(Xv(e)){var l;return mo(()=>{if(!o){var y=e({direction:a?"in":"out"});l=Au(n,y,t,i,r,s)}}),{abort:()=>{o=!0,l?.abort()},deactivate:()=>l?.deactivate(),reset:()=>l?.reset(),t:()=>l?.t()??1-i}}t?.deactivate();const{delay:c=0,duration:f=0,css:d,tick:h,easing:p=V_}=e??{};var v,x=()=>1-i;function m(){x=()=>i,h?.(i,1-i),s()}function _(){r();var y=t?.t()??1-i;t?.abort();var w=i-y,S=f*Math.abs(w);if(!S){if(d&&!a){var A=Pc(d(i,1-i));v=n.animate([A],{duration:0,fill:"forwards"})}m();return}var T=[],g=!1;if(d)for(var E=Math.ceil(S/16.666666666666668),z=0;z<=E;z+=1){var C=y+w*p(z/E),L=Pc(d(C,1-C));T.push(L),g||=L.overflow==="hidden"}g&&(n.style.overflow="hidden"),x=()=>{var k=v.currentTime;return y+w*p(k/S)},h&&G_(()=>{if(v.playState!=="running")return!1;var k=x();return h(k,1-k),!0}),v=n.animate(T,{duration:S,fill:"forwards"}),v.onfinish=m}return!f&&!c?_():mo(()=>{if(!o){var y=[];if(a&&t===void 0&&(h&&h(0,1),d)){var w=Pc(d(0,1));y.push(w,w)}v=n.animate(y,{duration:c,fill:"forwards"}),v.onfinish=()=>{v.cancel(),_()}}}),{abort:()=>{o=!0,v&&(v.cancel(),v.effect=null,v.onfinish=Ls)},deactivate:()=>{s=Ls},reset:()=>{i===0&&h?.(1,0)},t:()=>x()}}function an(n,e,t){Df(()=>{var i=$n(()=>e(n,t?.())||{});if(t&&i?.update){var r=!1,s={};Vp(()=>{var a=t();cm(a),r&&bp(s,a)&&(s=a,i.update(a))}),r=!0}if(i?.destroy)return()=>i.destroy()})}function it(n,e,t,i,r,s){var a=n[hu];if(a!==t||a===void 0||Cf){var o=N_(t,i,s);o==null?Nf(n,"class"):e?n.className=o:Dp(n,"class",o),n[hu]=t}else if(s&&r!==s)for(var l in s){var c=!!s[l];(r==null||c!==!!r[l])&&t_(n,l,c)}return s}function _t(n,e,t,i){var r=n[pu];if(r!==e||Cf){var s=D_(e);s==null?Nf(n,"style"):e_(n,s),n[pu]=e}return i}const W_=Symbol("is custom element"),X_=Symbol("is html");function Bt(n,e,t,i){var r=q_(n),s=r[e];s!==(r[e]=t)&&(t==null?Nf(n,e):typeof t!="string"&&Y_(n).has(e)?n[e]=t:Dp(n,e,t))}function q_(n){return n[gp]??={[W_]:Up(n).includes("-"),[X_]:n.namespaceURI===u0}}var Xd=new Map;function Y_(n){var e=K0(n,"is"),t=e||Up(n),i=Xd.get(t);if(i)return i;i=new Set,(!customElements||!(e||t.includes("-"))||customElements.get(e||t.toLowerCase()))&&Xd.set(t,i);for(var r,s=n,a=Element.prototype;a!==s;){r=mp(s);for(var o in r)r[o].set&&o!=="innerHTML"&&o!=="textContent"&&o!=="innerText"&&i.add(o);s=Af(s)}return i}function Lc(n,e){return n===e||n?.[Rs]===e}function Gt(n=Pf(),e,t,i){var r=rn.r,s=Ot;return Df(()=>{var a,o;return Vp(()=>{a=o,o=i?.()||[],$n(()=>{Lc(t(...o),n)||(e(n,...o),a&&Lc(t(...a),n)&&e(null,...a))})}),()=>{let l=s;for(;l!==r&&l.parent!==null&&l.parent.f&po;)l=l.parent;const c=()=>{o&&Lc(t(...o),n)&&e(null,...o)},f=l.teardown;l.teardown=()=>{c(),f?.()}}}),n}function pm(n=!1){const e=rn,t=e.l.u;if(!t)return;let i=()=>cm(e.s);if(n){let r=0,s={};const a=ma(()=>{let o=!1;const l=e.s;for(const c in l)l[c]!==s[c]&&(s[c]=l[c],o=!0);return o&&r++,r});i=()=>u(a)}t.b.length&&Hp(()=>{qd(e,i),du(t.b)}),Tn(()=>{const r=$n(()=>t.m.map(qv));return()=>{for(const s of r)typeof s=="function"&&s()}}),t.a.length&&Tn(()=>{qd(e,i),du(t.a)})}function qd(n,e){if(n.l.s)for(const t of n.l.s)u(t);e()}let Wo=!1;function Z_(n){var e=Wo;try{return Wo=!1,[n(),Wo]}finally{Wo=e}}function xt(n,e,t,i){var r=!Pa||(t&i0)!==0,s=(t&s0)!==0,a=(t&a0)!==0,o=i,l=!0,c=void 0,f=()=>a&&r?(c??=ma(i),u(c)):(l&&(l=!1,o=a?$n(i):i),o);let d;if(s){var h=Rs in n||$v in n;d=Zr(n,e)?.set??(h&&e in n?w=>n[e]=w:void 0)}var p,v=!1;s?[p,v]=Z_(()=>n[e]):p=n[e],p===void 0&&i!==void 0&&(p=f(),d&&(r&&x0(),d(p)));var x;if(r?x=()=>{var w=n[e];return w===void 0?f():(l=!0,w)}:x=()=>{var w=n[e];return w!==void 0&&(o=void 0),w===void 0?o:w},r&&(t&r0)===0)return x;if(d){var m=n.$$legacy;return(function(w,S){return arguments.length>0?((!r||!S||m||v)&&d(S?x():w),w):x()})}var _=((t&n0)!==0?ma:Lf)(x);s&&u(_);var y=Ot;return(function(w,S){if(arguments.length>0){const A=S?u(_):r&&s?di(w):w;return ke(_,A),o!==void 0&&(o=A),w}return(y.f&Mn)!==0?_.v:u(_)})}function Ia(n){rn===null&&h0(),Pa&&rn.l!==null?J_(rn).m.push(n):Tn(()=>{const e=$n(n);if(typeof e=="function")return e})}function J_(n){var e=n.l;return e.u??={a:[],b:[],m:[]}}H0();const K_="5";typeof window<"u"&&((globalThis.__svelte??={}).v??=new Set).add(K_);var $_=ht('<rect x="4" y="4" width="6.5" height="6.5" rx="1.6"></rect><rect x="13.5" y="4" width="6.5" height="6.5" rx="1.6"></rect><rect x="4" y="13.5" width="6.5" height="6.5" rx="1.6"></rect><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1.6"></rect>',1),Q_=ht('<circle cx="11" cy="11" r="7"></circle><path d="m20 20-3.5-3.5"></path>',1),j_=ht('<path d="M6 6l12 12M18 6 6 18"></path>'),eg=ht('<rect x="2.5" y="6.5" width="19" height="11" rx="2"></rect><circle cx="12" cy="12" r="2.5"></circle><path d="M6 9.5v5M18 9.5v5"></path>',1),tg=ht('<path d="M3.5 9.5 12 4.5l8.5 5M5 10v7M9.5 10v7M14.5 10v7M19 10v7M3.5 19.5h17"></path>'),ng=ht('<rect x="2.5" y="6.5" width="19" height="11" rx="2"></rect><path d="M8 15c1.8-.9 2.4-3.6 4.6-4 1.5-.3 2.4.5 2.8 1.4"></path><path d="M6.5 9.5h.01M17.5 14.5h.01"></path>',1),ig=ht('<path d="M5 12h14M13.5 6.5 19 12l-5.5 5.5"></path>'),rg=ht('<path d="m5 12.5 4.5 4.5L19 7.5"></path>'),sg=ht('<rect x="5" y="10.5" width="14" height="10" rx="2"></rect><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5"></path>',1),ag=ht('<circle cx="12" cy="12" r="8.5"></circle><path d="M12 7.5V12l3 2"></path>',1),og=ht('<path d="m12 3.5 8.5 4.5-8.5 4.5L3.5 8z"></path><path d="m3.5 12 8.5 4.5 8.5-4.5M3.5 16l8.5 4.5 8.5-4.5"></path>',1),lg=ht('<path d="m6 9 6 6 6-6"></path>'),cg=ht('<path d="M12 5v14M5 12h14"></path>'),ug=ht('<path d="M5 12h14"></path>'),fg=ht('<circle cx="12" cy="12" r="8.5"></circle><path d="M12 11v5M12 8h.01"></path>',1),dg=ht('<path d="M14.5 6.5a4 4 0 0 0-5.3 5L3.5 17.2a1.8 1.8 0 0 0 2.5 2.5l5.8-5.7a4 4 0 0 0 5-5.3l-2.4 2.4-2.2-.5-.5-2.2z"></path>'),hg=ht('<path d="M13.5 9.5 5 18a1.8 1.8 0 0 0 2.5 2.5L16 12"></path><path d="M9.5 5.5c2.5-2 6-2 8.5.5l2.5 2.5-4 4-2.5-2.5-1.5.2-1.3-1.3.2-1.4z"></path>',1),pg=ht('<path d="M12 19.5S4 15 4 9.3A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 8 2.3c0 5.7-8 10.2-8 10.2z"></path>'),mg=ht('<rect x="4" y="4" width="16" height="16" rx="3"></rect><path d="M12 8.5v7M8.5 12h7"></path>',1),vg=ht('<path d="M3.5 7.5h16l1 3h-8.3l-.9 2.4a2 2 0 0 1-1.9 1.3H8.3L7.2 18.5H4l1.4-6L3.5 10.3z"></path><path d="M10.2 10.5v1.6"></path>',1),_g=ht('<path d="M7 3.5v6.5a2 2 0 0 0 4 0V3.5M9 12v8.5M9 3.5v5"></path><path d="M16.5 20.5v-7M16.5 13.5c-1.5 0-2-1.8-2-4.5s.8-5.5 2-5.5 2 2.8 2 5.5-.5 4.5-2 4.5z"></path>',1),gg=ht('<path d="M9.5 3.5h5M10.5 3.5v6L5.2 18a1.7 1.7 0 0 0 1.5 2.5h10.6a1.7 1.7 0 0 0 1.5-2.5l-5.3-8.5v-6"></path><path d="M7.8 14.5h8.4"></path>',1),xg=ht('<path d="m8.5 4-5 3 2 4 2-1v10h9V10l2 1 2-4-5-3a3.5 3.5 0 0 1-7 0z"></path>'),Mg=ht('<path d="M7 4.5h10l3.5 5L12 20 3.5 9.5z"></path><path d="M3.5 9.5h17M9.5 9.5 12 20l2.5-10.5-2-5"></path>',1),yg=ht('<path d="M4 16.5v-4l2-5.5h12l2 5.5v4zM4 12.5h16"></path><path d="M6 16.5v2M18 16.5v2M7.5 14.5h.01M16.5 14.5h.01"></path>',1),Sg=ht('<circle cx="8" cy="15" r="4"></circle><path d="m11 12 8.5-8.5M16 7l2.5 2.5"></path>',1),bg=ht('<path d="m12 3.8 2.5 5.1 5.6.8-4 3.9.9 5.6-5-2.6-5 2.6.9-5.6-4-3.9 5.6-.8z"></path>'),wg=ht('<path d="M4 11 12 4.5 20 11M6 9.5V19h12V9.5"></path><path d="M10 19v-5h4v5"></path>',1),Eg=ht('<circle cx="9" cy="8.5" r="3"></circle><path d="M3.5 19c.3-3.2 2.4-5 5.5-5s5.2 1.8 5.5 5"></path><path d="M15.5 5.8a3 3 0 0 1 0 5.4M17 14.3c2 .6 3.2 2.200 3.500 4.700"></path>',1),Yd=ht('<path d="m12 3 8.5 4.5v9L12 21l-8.5-4.5v-9z"></path><path d="m3.5 7.5 8.5 4.5 8.5-4.5M12 12v9"></path>',1),Tg=ht('<path d="M5 8.5h14l1 11.5H4z"></path><path d="M8.5 11V7a3.5 3.5 0 0 1 7 0v4"></path>',1),Ag=ht('<rect x="3.5" y="4" width="17" height="15" rx="2"></rect><circle cx="12" cy="11.5" r="3.5"></circle><path d="M12 8v1.5M12 13.5V15M8.5 11.5H10M14 11.5h1.5M6.5 19v1.5M17.5 19v1.5"></path>',1),Rg=ht('<path d="M12 3.5 5 6v5.5c0 4.5 3 7.5 7 9 4-1.5 7-4.5 7-9V6z"></path>'),Cg=ht('<path d="M12 19V5.5M6.5 11 12 5.5l5.5 5.5"></path>'),Pg=ht('<path d="M4.5 11V9.5a3 3 0 0 1 3-3h11M15.5 3.5l3 3-3 3M19.5 13v1.5a3 3 0 0 1-3 3h-11M8.5 20.5l-3-3 3-3"></path>'),Lg=ht('<rect x="3" y="7" width="18" height="11" rx="4"></rect><path d="M8 10.5v4M6 12.5h4M15 11.5h.01M17.5 13.5h.01"></path>',1),Ig=ht('<rect x="6.5" y="6.5" width="11" height="11" rx="2"></rect>'),Ng=ht('<rect x="4" y="9" width="16" height="11" rx="1.6"></rect><path d="M3 9h18M12 9v11M12 9C9.5 9 7 8 7 5.9 7 4.7 7.9 4 9 4c1.800 0 3 2.400 3 5zM12 9c2.500 0 5-1 5-3.100C17 4.700 16.100 4 15 4c-1.800 0-3 2.400-3 5z"></path>',1),Dg=ht('<circle cx="12" cy="12" r="8.5"></circle><circle cx="12" cy="12" r="5"></circle><path d="M12 10v4"></path>',1),Ug=ht('<path d="M3.5 7.5h17V11a1.500 1.500 0 0 0 0 3v3.500h-17V14a1.500 1.500 0 0 0 0-3z"></path><path d="M14.500 7.500v10" stroke-dasharray="2 2"></path>',1),Fg=ht('<circle cx="12" cy="12" r="8.5"></circle><circle cx="12" cy="12" r="1.8"></circle><path d="M12 3.5v6.700M12 13.800v6.700M3.500 12h6.700M13.800 12h6.700M6 6l4.700 4.700M13.300 13.300 18 18M18 6l-4.700 4.700M10.700 13.300 6 18"></path>',1),Og=ht('<rect x="8" y="4" width="11" height="15" rx="1.8"></rect><path d="M5.500 7.500 5 18.500a1.800 1.800 0 0 0 1.700 2h8"></path>',1),zg=ht('<path d="M8.500 9a3.500 3.500 0 1 1 5 3.200c-1 .5-1.500 1.200-1.500 2.300M12 18h.01"></path>'),kg=ht('<path d="M12 4 3 19.5h18z"></path><path d="M12 10v4.5M12 17h.01"></path>',1),Bg=ht('<svg class="icon svelte-13so817" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><!></svg>');function vi(n,e){let t=xt(e,"size",3,null);var i=Bg(),r=J(i);{var s=b=>{var N=$_();Z(b,N)},a=b=>{var N=Q_();Z(b,N)},o=b=>{var N=j_();Z(b,N)},l=b=>{var N=eg();Z(b,N)},c=b=>{var N=tg();Z(b,N)},f=b=>{var N=ng();Z(b,N)},d=b=>{var N=ig();Z(b,N)},h=b=>{var N=rg();Z(b,N)},p=b=>{var N=sg();Z(b,N)},v=b=>{var N=ag();Z(b,N)},x=b=>{var N=og();Z(b,N)},m=b=>{var N=lg();Z(b,N)},_=b=>{var N=cg();Z(b,N)},y=b=>{var N=ug();Z(b,N)},w=b=>{var N=fg();Z(b,N)},S=b=>{var N=dg();Z(b,N)},A=b=>{var N=hg();Z(b,N)},T=b=>{var N=pg();Z(b,N)},g=b=>{var N=mg();Z(b,N)},E=b=>{var N=vg();Z(b,N)},z=b=>{var N=_g();Z(b,N)},C=b=>{var N=gg();Z(b,N)},L=b=>{var N=xg();Z(b,N)},k=b=>{var N=Mg();Z(b,N)},U=b=>{var N=yg();Z(b,N)},F=b=>{var N=Sg();Z(b,N)},O=b=>{var N=bg();Z(b,N)},K=b=>{var N=wg();Z(b,N)},W=b=>{var N=Eg();Z(b,N)},oe=b=>{var N=Yd();Z(b,N)},$=b=>{var N=Tg();Z(b,N)},re=b=>{var N=Ag();Z(b,N)},ve=b=>{var N=Rg();Z(b,N)},Ie=b=>{var N=Cg();Z(b,N)},Se=b=>{var N=Pg();Z(b,N)},B=b=>{var N=Lg();Z(b,N)},le=b=>{var N=Ig();Z(b,N)},he=b=>{var N=Ng();Z(b,N)},Me=b=>{var N=Dg();Z(b,N)},H=b=>{var N=Ug();Z(b,N)},ee=b=>{var N=Fg();Z(b,N)},X=b=>{var N=Og();Z(b,N)},ne=b=>{var N=zg();Z(b,N)},q=b=>{var N=kg();Z(b,N)},Q=b=>{var N=Yd();Z(b,N)};Ze(r,b=>{e.name==="grid"?b(s):e.name==="search"?b(a,1):e.name==="x"?b(o,2):e.name==="cash"?b(l,3):e.name==="bank"?b(c,4):e.name==="dirty"?b(f,5):e.name==="arrow"?b(d,6):e.name==="check"?b(h,7):e.name==="lock"?b(p,8):e.name==="clock"?b(v,9):e.name==="stack"?b(x,10):e.name==="chev-down"?b(m,11):e.name==="plus"?b(_,12):e.name==="minus"?b(y,13):e.name==="info"?b(w,14):e.name==="wrench"?b(S,15):e.name==="hammer"?b(A,16):e.name==="heart"?b(T,17):e.name==="medical"?b(g,18):e.name==="pistol"?b(E,19):e.name==="food"?b(z,20):e.name==="flask"?b(C,21):e.name==="shirt"?b(L,22):e.name==="gem"?b(k,23):e.name==="car"?b(U,24):e.name==="key"?b(F,25):e.name==="star"?b(O,26):e.name==="home"?b(K,27):e.name==="users"?b(W,28):e.name==="box"?b(oe,29):e.name==="bag"?b($,30):e.name==="vault"?b(re,31):e.name==="shield"?b(ve,32):e.name==="up"?b(Ie,33):e.name==="repeat"?b(Se,34):e.name==="game"?b(B,35):e.name==="stop"?b(le,36):e.name==="gift"?b(he,37):e.name==="coin"?b(Me,38):e.name==="ticket"?b(H,39):e.name==="wheel"?b(ee,40):e.name==="cards"?b(X,41):e.name==="question"?b(ne,42):e.name==="alert"?b(q,43):b(Q,-1)})}He(()=>_t(i,t()?`width:calc(${t()} * var(--u));height:calc(${t()} * var(--u))`:"")),Z(n,i)}var Gg=Pe('<img alt="" draggable="false"/>'),Hg=Pe('<span class="svelte-hr476q"> </span>'),Vg=Pe('<div class="ph svelte-hr476q"><!></div>'),Wg=Pe('<div class="pic svelte-hr476q"><!></div>');function mm(n,e){Rt(e,!0);let t=xt(e,"src",3,null),i=xt(e,"srcs",3,null),r=xt(e,"label",3,""),s=xt(e,"glyph",3,null),a=xt(e,"fit",3,"contain"),o=xt(e,"eager",3,!1);const l=_e(()=>(i()&&i().length?i():t()?[t()]:[]).filter(Boolean)),c=_e(()=>u(l).join("|")),f=_e(()=>(Array.from(String(r()||"").trim())[0]||"?").toUpperCase());let d=st(0),h=st(!1);Hp(()=>{u(c),ke(d,0),ke(h,!1)});const p=_e(()=>u(l)[u(d)]);function v(){ke(h,!1),ke(d,u(d)+1)}function x(S){S.complete&&S.naturalWidth>0&&ke(h,!0)}var m=Wg(),_=J(m);{var y=S=>{var A=Yt(),T=Mt(A);dc(T,()=>u(p),g=>{var E=Gg();let z;an(E,C=>x?.(C)),He(()=>{Bt(E,"src",u(p)),Bt(E,"loading",o()?"eager":"lazy"),Bt(E,"decoding",o()?"sync":"async"),_t(E,`object-fit:${a()??""}`),z=it(E,1,"svelte-hr476q",null,z,{loaded:u(h)})}),An("load",E,()=>ke(h,!0)),An("error",E,v),Z(g,E)}),Z(S,A)},w=S=>{var A=Vg(),T=J(A);{var g=z=>{vi(z,{get name(){return s()}})},E=z=>{var C=Hg(),L=Xe(C,!0);He(()=>We(L,u(f))),Z(z,C)};Ze(T,z=>{s()?z(g):z(E,-1)})}Z(S,A)};Ze(_,S=>{u(p)?S(y):S(w,-1)})}Z(n,m),Ct()}const Ts=typeof window.GetParentResourceName=="function",Xg=Ts?window.GetParentResourceName():"raven_itemset";async function Oi(n,e={}){if(!Ts)return{ok:!0};try{return await(await fetch(`https://${Xg}/${n}`,{method:"POST",headers:{"Content-Type":"application/json; charset=UTF-8"},body:JSON.stringify(e)})).json()}catch{return{ok:!1}}}function qg(n){const e=t=>{t.data&&typeof t.data.action=="string"&&n(t.data)};return window.addEventListener("message",e),()=>window.removeEventListener("message",e)}let Yg=0;const Na=n=>(e,t,i={})=>({id:++Yg,kind:n,name:e,label:t,count:1,rarity:1,chance:1,...i}),mt=Na("item"),Vt=(n,e={})=>Na("account")("money","Cash",{count:n,...e}),pr=Na("weapon"),gi=Na("vehicle"),Ha=(n="Nothing",e={})=>Na("nothing")("nothing",n,e),vs=n=>[{id:"account:money",kind:"account",name:"money",label:"Cash",count:n}],mr=(n,e)=>[{id:`item:${n}`,kind:"item",name:n,label:e,count:1}],vr=n=>[{id:"custom:points",kind:"custom",name:"points",label:"Points",count:n}],Ii=n=>[{id:"custom:donate",kind:"custom",name:"donate",label:"Donate",count:n}],Zg={kind:"random",most:10,skip:!0,always:[],limits:[],cost:[]},io={reel:{title:"Street case",set:{name:"street_case",label:"Street case",description:"A legendary prize after 40 at the latest",style:"reel",icon:"box",cost:mr("street_case","Street case"),prizes:[mt("bread","Bread",{count:3,chance:40}),mt("bandage","Bandage",{count:2,chance:30}),mt("fixkit","Repair kit",{rarity:2,chance:18}),Vt(3e3,{most:8e3,rarity:3,chance:9}),pr("WEAPON_PISTOL","Pistol",{ammo:50,rarity:4,chance:2}),gi("sultan","Sultan",{rarity:4,chance:1})]},state:{points:27},held:{"item:street_case":14},targets:[4,5],after:40},slot:{title:"Lucky slots",set:{name:"lucky_slots",label:"Lucky slots",style:"slot",icon:"game",slot:{reels:3,rows:3},cost:vs(500),prizes:[Ha("Nothing",{chance:70}),Vt(1e3,{chance:20}),Vt(2500,{rarity:2,chance:7}),Vt(1e4,{rarity:3,chance:2.5}),Vt(1e5,{rarity:5,chance:.5})]},held:{"account:money":18450}},capsule:{title:"Gachapon",tabs:[{index:1,label:"Street series"},{index:2,label:"Crown series"}],set:{name:"gacha_street",label:"Street series",style:"capsule",icon:"coin",cost:vs(1e3),prizes:[mt("bread","Bread",{count:2,chance:35}),mt("water","Water",{count:2,chance:35}),mt("bandage","Bandage",{rarity:2,chance:20}),mt("medikit","First aid kit",{rarity:3,chance:8}),gi("bmx","BMX",{rarity:4,chance:1}),gi("sanchez","Sanchez",{rarity:4,chance:1})]},state:{points:41},held:{"account:money":18450},targets:[4,5],after:60,choose:!0},crown:{title:"Gachapon",tabs:[{index:1,label:"Street series"},{index:2,label:"Crown series"}],tab:2,set:{name:"gacha_crown",label:"Crown series",style:"capsule",icon:"coin",ways:[vs(5e3),Ii(25),vr(60)],prizes:[mt("bandage","Bandage",{count:3,chance:60}),mt("fixkit","Repair kit",{count:2,rarity:2,chance:35}),Vt(25e3,{rarity:3,chance:4.9}),gi("adder","Adder",{rarity:5,chance:.1,stock:1})]},held:{"account:money":18450,"custom:donate":120,"custom:points":45}},wheel:{title:"Wheel of fortune",set:{name:"fortune_wheel",label:"Wheel of fortune",style:"wheel",icon:"wheel",most:1,limits:[{count:1,per:"player"}],prizes:[Ha("Not today",{chance:25}),Vt(500,{chance:25}),mt("bread","Bread",{count:10,chance:20}),Vt(2e3,{rarity:2,chance:15}),mt("medikit","First aid kit",{count:2,rarity:2,chance:10}),Vt(2e4,{rarity:3,chance:4}),gi("sultan","Sultan",{rarity:4,chance:1})]},state:{limits:[{used:0,left:0}]}},cards:{title:"Tarot deck",set:{name:"tarot_deck",label:"Tarot deck",description:"Three cards, never the same twice",style:"cards",icon:"cards",rolls:3,cost:mr("tarot_deck","Tarot deck"),prizes:[mt("bread","Bread",{count:5,chance:30}),mt("water","Water",{count:5,chance:30}),mt("bandage","Bandage",{count:5,chance:20}),Na("list")("tools","Tools",{rarity:2,chance:14}),Vt(1e4,{rarity:3,chance:6})]},held:{"item:tarot_deck":3}},scratch:{title:"Scratch ticket",set:{name:"scratch_ticket",label:"Scratch ticket",description:"Scratch the silver off",style:"scratch",icon:"ticket",cost:mr("scratch_ticket","Scratch ticket"),prizes:[Ha("No luck",{chance:60}),Vt(500,{chance:28}),Vt(2500,{rarity:2,chance:10}),Vt(5e4,{rarity:3,chance:1.9}),Vt(5e5,{rarity:5,chance:.1})]},held:{"item:scratch_ticket":5}},sticks:{title:"Fortune sticks",set:{name:"fortune_sticks",label:"Fortune sticks",description:"Shake the cup and read what falls out",style:"sticks",icon:"star",cost:vs(200),prizes:[Ha("Wait for a better day",{chance:40}),mt("water","A calm day",{count:3,chance:30}),Vt(800,{label:"Money finds you",rarity:2,chance:25}),Vt(7777,{label:"Great fortune",rarity:3,chance:5})]},held:{"account:money":18450}},board:{title:"Ticket board",set:{name:"ticket_board",label:"Ticket board",description:"Every ticket is there only once",style:"board",icon:"ticket",pool:!0,cost:vs(1500),last:Vt(25e3,{rarity:4}),prizes:[mt("bread","Bread",{count:5,chance:58,stock:60,left:39}),mt("bandage","Bandage",{count:5,rarity:2,chance:27,stock:25,left:18}),Vt(1e4,{rarity:3,chance:12,stock:12,left:8}),gi("sultan","Sultan",{rarity:4,chance:3,stock:3,left:2})]},held:{"account:money":18450}},box:{title:"Starter box",set:{name:"starter_box",label:"Starter box",description:"Everything a new citizen needs",kind:"all",style:"box",icon:"gift",most:5,cost:mr("starter_box","Starter box"),prizes:[mt("bread","Bread",{count:5,chance:100}),mt("water","Water",{count:5,chance:100}),Vt(2500,{chance:100}),mt("bandage","Bandage",{count:3,rarity:2,chance:100}),mt("medikit","First aid kit",{rarity:3,chance:25})]},held:{"item:starter_box":2}},choose:{title:"Weapon crate",set:{name:"weapon_crate",label:"Weapon crate",description:"Take one of these",kind:"pick",pick:1,style:"choose",icon:"shield",most:1,cost:mr("weapon_crate","Weapon crate"),prizes:[pr("WEAPON_BAT","Baseball Bat"),pr("WEAPON_KNIFE","Knife",{rarity:2,chance:0,owned:!0}),pr("WEAPON_PISTOL","Pistol",{ammo:24,rarity:4})]},held:{"item:weapon_crate":1}},lootbox:{title:"Supply box",set:{name:"supply_box",label:"Supply box",description:"Four things in every box",style:"lootbox",icon:"box",rolls:4,cost:mr("supply_box","Supply box"),prizes:[mt("bread","Bread",{count:5,chance:38}),mt("water","Water",{count:5,chance:30}),Vt(5e3,{rarity:2,chance:18}),mt("medikit","First aid kit",{rarity:3,chance:11}),pr("WEAPON_PISTOL","Pistol",{ammo:50,rarity:4,chance:3})]},state:{points:12},held:{"item:supply_box":6},targets:[4],after:30},gate:{title:"The old gate",set:{name:"old_gate",label:"The old gate",description:"Whatever is behind it is yours",style:"gate",icon:"key",cost:mr("gate_key","Gate key"),prizes:[mt("bandage","Bandage",{count:5,chance:40}),mt("fixkit","Repair kit",{count:2,chance:26}),Vt(1e4,{rarity:2,chance:20}),mt("medikit","First aid kit",{count:3,rarity:3,chance:9}),gi("sanchez","Sanchez",{rarity:4,chance:4}),gi("adder","Adder",{rarity:5,chance:1,stock:1})]},state:{points:33},held:{"item:gate_key":3},targets:[4,5],after:50},coin:{title:"Heads or tails",set:{name:"coin_toss",label:"Heads or tails",description:"Call the side before it lands",style:"coin",icon:"coin",most:5,cost:vs(1e3),prizes:[Ha("The other side",{chance:55}),Vt(2e3,{chance:40}),Vt(1e4,{rarity:3,chance:5})]},held:{"account:money":18450}},everything:{title:"Newcomer set",set:{name:"newcomer_set",label:"Newcomer set",description:"Everything for the first days in the city",kind:"all",style:"panel",icon:"gift",most:5,cost:mr("newcomer_set","Newcomer set"),prizes:[mt("bread","Bread",{count:5,chance:100,description:"Fills you up"}),mt("water","Water",{count:5,chance:100,description:"Against thirst"}),Vt(2500,{chance:100}),mt("bandage","Bandage",{count:3,chance:100,description:"Stops a wound from bleeding"}),mt("medikit","First aid kit",{rarity:3,chance:100}),gi("bmx","BMX",{rarity:2,chance:100})]},held:{"item:newcomer_set":2}},one:{title:"Tool choice",set:{name:"tool_choice",label:"Tool choice",description:"Take the one you need",kind:"pick",pick:1,style:"panel",icon:"wrench",cost:mr("tool_choice","Tool choice"),prizes:[mt("fixkit","Repair kit",{count:2,most:4,rarity:2,description:"Gets a car going again"}),mt("medikit","First aid kit",{count:1,most:3,rarity:3,description:"Heals you completely"}),mt("bandage","Bandage",{count:10,description:"Stops a wound from bleeding"}),pr("WEAPON_BAT","Baseball Bat",{rarity:2,chance:0,owned:!0})]},held:{"item:tool_choice":3}},surprise:{title:"Surprise bag",set:{name:"surprise_bag",label:"Surprise bag",kind:"random",style:"panel",icon:"question",ways:[vs(1e3),Ii(5)],prizes:[mt("bread","Bread",{count:3,chance:34}),mt("water","Water",{count:3,chance:30}),mt("bandage","Bandage",{count:2,chance:16}),mt("fixkit","Repair kit",{rarity:2,chance:10}),Vt(3e3,{rarity:2,chance:5}),mt("medikit","First aid kit",{rarity:3,chance:3}),pr("WEAPON_PISTOL","Pistol",{rarity:4,chance:1.5}),gi("sultan","Sultan",{rarity:4,chance:.5})]},held:{"account:money":18450,"custom:donate":12}},shop:{title:"Point exchange",set:{name:"point_shop",label:"Point exchange",description:"Trade the points of what you had already",kind:"pick",pick:1,style:"shop",icon:"gem",rotate:{every:"week"},purse:[...vr(1),...Ii(1)],prizes:[mt("bandage","Bandage",{count:3,fixed:!0,ways:[vr(20)]}),mt("fixkit","Repair kit",{rarity:2,fixed:!0,ways:[vr(40)]}),mt("water","Water",{count:10,fixed:!0,ways:[vr(15)]}),mt("medikit","First aid kit",{count:2,rarity:2,ways:[vr(60),Ii(15)],description:"Heals you completely"}),Vt(1e4,{rarity:3,uses:2,ways:[vr(100)]}),gi("sanchez","Sanchez",{rarity:4,once:!0,chance:0,owned:!0,ways:[vr(900)]}),mt("medikit","Holiday kit",{count:10,rarity:5,timed:!0,ends:19e4,uses:1,ways:[vr(120)],description:"Ten kits, one time only"})]},state:{over:284e3},held:{"custom:points":320,"custom:donate":120}},market:{title:"Black market",set:{name:"black_market",label:"Black market",description:"Six offers only you can see",kind:"pick",pick:1,style:"market",icon:"question",rotate:{every:"week",personal:!0},purse:Ii(1),prizes:[mt("medikit","First aid kit",{count:5,rarity:2,off:25,uses:1,ways:[Ii(140)]}),pr("WEAPON_KNIFE","Knife",{rarity:3,off:42,uses:1,ways:[Ii(220)]}),Vt(25e3,{rarity:3,off:15,uses:0,chance:0,ways:[Ii(260)]}),pr("WEAPON_PISTOL","Pistol",{rarity:4,off:33,uses:1,ways:[Ii(800)]}),mt("fixkit","Repair kit",{count:5,rarity:2,off:50,uses:1,ways:[Ii(180)]}),gi("adder","Adder",{rarity:5,off:18,uses:1,ways:[Ii(9e3)]})]},state:{over:97e3,term:1},held:{"custom:donate":640}},again:{title:"Supply box",like:"lootbox",dup:!0,state:{points:12,again:[]}},waiting:{title:"Street case",like:"reel",state:{waiting:3,points:27}}},Jg=[{name:"common",label:"Common",color:"#8b93a7"},{name:"rare",label:"Rare",color:"#3d9bff"},{name:"epic",label:"Epic",color:"#a76bff"},{name:"legendary",label:"Legendary",color:"#ffb340"},{name:"mythic",label:"Mythic",color:"#3fe0c5"}],Kg=Object.keys(io);function $g(n,e=0){const t={...io[n].like?io[io[n].like]:{},...io[n]},i={...Zg,...t.set},r=Array.from({length:e},(s,a)=>mt(`thing_${a}`,`Thing ${a+1}`,{count:a+1,rarity:1+a%4,chance:4}));return i.kind==="pick"?i.always=[...i.always,...r]:i.prizes=[...i.prizes,...r],e&&(i.many=!0),i.ways??=[i.cost],t.targets&&(i.guarantee={after:t.after,choose:t.choose,targets:t.targets.map(s=>i.prizes[s].id)}),JSON.parse(JSON.stringify({action:"open",set:i,title:t.title,tabs:t.tabs??[],tab:t.tab??1,held:t.held??{},state:{left:i.prizes.filter(s=>s.stock).map(s=>[s.id,s.left??s.stock]),chances:i.prizes.filter(s=>s.chance>0).map(s=>[s.id,s.chance]),owned:i.prizes.filter(s=>s.owned).map(s=>s.id),limits:[],closed:[],uses:i.prizes.filter(s=>s.uses!=null).map(s=>[s.id,s.uses]),off:i.prizes.filter(s=>s.off).map(s=>[s.id,s.off]),ends:i.prizes.filter(s=>s.ends).map(s=>[s.id,s.ends]),...t.state},dup:t.dup,options:{speed:1,each:!1,showOnly:!1},rarities:Jg,big:"legendary",images:"",vehicles:"",icons:{money:"cash",bank:"bank",black_money:"dirty"},customs:{points:{icon:"gem"},donate:{icon:"star"}}}))}function Qg(n,e,t,i){const{set:r,state:s}=n,a=new Map(s.chances),o=()=>{if(i)return r.prizes.find(d=>d.rarity>=i)??r.prizes[0];let f=Math.random()*[...a.values()].reduce((d,h)=>d+h,0);return r.prizes.find(d=>(f-=a.get(d.id)??0)<0)??r.prizes[0]},l=[];for(let f=0;f<e;f++)if(r.kind==="all")l.push(...r.prizes.filter(d=>Math.random()*100<d.chance));else if(r.kind==="pick")l.push(...t.map(d=>r.prizes[d-1]));else if(r.many)l.push(...r.prizes);else for(let d=0;d<(r.rolls??1);d++)l.push(o());l.push(...r.always);const c={...s,points:s.points==null?void 0:(s.points+e)%r.guarantee.after};return c.left=s.left.map(([f,d])=>[f,Math.max(0,d-l.filter(h=>h.id===f).length)]),s.limits.length&&(c.limits=[{used:1,left:36120}]),{action:"drawn",results:l.map((f,d)=>({top:f.id,prize:f,count:n.dup&&d%2?40:f.count,points:n.dup&&d%2?"Points":void 0})),state:c}}const jg={close:"Close",go:{box:"Open",reel:"Open",choose:"Take it",panel:"Open",shop:"Exchange",market:"Buy",cards:"Deal the cards",scratch:"Get a card",slot:"Spin",capsule:"Insert and turn",wheel:"Spin the wheel",sticks:"Shake",board:"Draw a ticket",lootbox:"Open",gate:"Open the gate",coin:"Toss"},credit:"Credit",bet:"Bet",win:"Win",heads:"Heads",tails:"Tails",call:"Your call",again:"Again",skip:"Skip",done:"Done",choose:"Choose %s",chosen:"%s of %s chosen",always:"Always",once:"One per player",again_worth:"You have this, again it is %s %s",again_got:"You had it already",pay:"Pay with",kinds:{all:"You get everything",pick:"Choose %s",random:"One of these",randoms:"%s of these"},off:"%s%% off",shelf:{hour:"This hour",day:"Today",week:"This week",month:"This month",now:"Right now",timed:"For a short time",fixed:"Always here"},ends:"%s left",changes:"New in %s",bought:"Bought",buys:"%s more",market_hint:"Turn a card over to see your offer",price:"Price",free:"Free",have:"You have %s",missing:"%s missing",amount:"Amount",max:"Max",guarantee:"Guaranteed in %s",guarantee_next:"The next one is guaranteed",guarantee_of:"%s of %s",lock_pick:"Choose the prize you want from the guarantee",locked:"Your guaranteed prize",lock:"Lock this one",only_one:"The only one on the server",left:"%s left",gone:"Gone",left_total:"%s of %s left",last:"Last one",last_prize:"The last ticket also gets",guaranteed:"Guaranteed",limit_left:"%s of %s left",limit_again:"Again in %s",limit_over:"Used up",owned:"You have this",unknown:"Unknown",nothing:"Nothing",nothing_title:"Not this time",you_got:"You got",waiting:"%s things wait for you",waiting_hint:"Make room, then take them",take_waiting:"Take them",flip_one:"Choose a card",flip_rest:"Turn over all of them",scratch_hint:"Scratch here",ticket_hint:"Choose a ticket",sold_out:"Nothing left",rounds:"Ammo %s",idle_soon:"Closes in %s seconds",d:"d",h:"h",m:"m",s:"s"},vm=new Intl.NumberFormat("en-US");function As(n){return vm.format(Math.floor(Number(n)||0))}function Rr(n){n=Math.floor(Number(n)||0);const e=Math.abs(n);if(e<1e5)return vm.format(n);const[t,i]=e<1e6?[1e3,"K"]:e<1e9?[1e6,"M"]:[1e9,"B"];return`${n<0?"-":""}${(Math.floor(e/t*10)/10).toFixed(1).replace(/\.0$/,"")}${i}`}function _m(n){return n=Number(n)||0,n>0&&n<.01?"<0.01%":`${Number(n.toFixed(n>=10?1:2))}%`}function Qt(n,...e){let t=0;return String(n??"").replace(/%[sd]/g,()=>String(e[t++]??""))}function Xl(n,e={}){n=Math.max(0,Math.ceil(n));const t=(a,o)=>`${a}${e[o]??o}`,i=Math.floor(n/86400),r=Math.floor(n%86400/3600),s=Math.floor(n%3600/60);return i>0?`${t(i,"d")} ${t(r,"h")}`:r>0?`${t(r,"h")} ${t(s,"m")}`:s>0?`${t(s,"m")} ${t(n%60,"s")}`:t(n,"s")}function Wt(n){return Array.isArray(n)?n:[]}function ex(n,e,t){const i=String((n.kind==="vehicle"?t:e)||"").replace(/\/+$/,""),r=n.image?[/[/:]/.test(n.image)?n.image:`${i}/${n.image}`]:[];return n.kind==="nothing"||n.kind==="list"||!n.name?r:[...r,`${i}/${n.name}.png`]}function tx(n,e,t){return n.kind==="account"?e?.[n.name]??"cash":n.kind==="custom"?t?.[n.name]?.icon??"star":n.kind==="vehicle"?"car":n.kind==="list"?"gift":n.kind==="nothing"?"x":null}function Da(n,e=n.count,t=null){if(["nothing","vehicle","weapon","list"].includes(n.kind))return"";const i=t>e?`${Rr(e)}-${Rr(t)}`:Rr(e);return n.kind==="account"?`$${i}`:e>1||t>e?`x${i}`:""}function Cr(n){return new Map(Wt(n).map(([e,t])=>[e,t]))}function xa(n,e){return Wt(n)[(Number(e)||1)-1]??{name:"common",label:"",color:"#8b93a7"}}function nx(n,e){const t=Wt(n).findIndex(i=>i.name===e);return t<0?1:t+1}function rs(n){return(n.prize.kind==="nothing"?0:n.prize.rarity??1)+(n.last?.5:0)}function ql(n){return Wt(n).reduce((e,t)=>!e||rs(t)>rs(e)?t:e,null)}function Ma(n){const e=new Map;for(const t of Wt(n)){const{kind:i,name:r,label:s}=t.prize,a=!t.points&&(i==="vehicle"||i==="weapon"||i==="nothing"),o=`${i}:${r}:${s}:${t.points??""}`,l=e.get(o);l?(a?l.times+=1:l.count+=t.count,l.guaranteed=l.guaranteed||t.guaranteed,l.last=l.last||t.last):e.set(o,{...t,times:1})}return[...e.values()].sort((t,i)=>rs(i)-rs(t))}function Ru(n,e){if(!n?.pool)return null;const t=Cr(e?.left),i=Wt(n.prizes);return{left:i.reduce((r,s)=>r+(t.get(s.id)??0),0),of:i.reduce((r,s)=>r+(s.stock??0),0)}}function Wf(n,e,t=0){return Wt(n?.limits).map((i,r)=>{const s=Wt(e?.limits)[r];if(!s)return null;const a=s.left>0&&s.left-t<=0,o=Math.max(0,i.count-(a?0:s.used));return{count:i.count,per:i.per,left:o,wait:o===0&&s.left>0?s.left-t:0,over:o===0&&!(s.left>0)}}).filter(Boolean).sort((i,r)=>i.left-r.left||r.over-i.over||r.wait-i.wait)}function hc(n,e){return Wt(n).reduce((t,i)=>Math.min(t,Math.floor((e?.[i.id]??0)/i.count)),1/0)}const gm=(n,e=0)=>Math.ceil(n*(100-e)/100);function Xf(n,e=[]){return Math.max(1,Wt(n?.ways).length,...e.map(t=>Wt(n.prizes[t-1]?.ways).length))}function ya(n,e=[],t=1,i=new Map){const r=new Map,s=(a,o)=>{const l=Wt(a),c=l.length===0?[]:l[l.length===1?0:t-1];if(!c)return!1;for(const f of c){const d=gm(f.count,o),h=r.get(f.id);h?h.count+=d:r.set(f.id,{...f,count:d})}return!0};if(!s(n?.ways,0)||t>Xf(n,e))return null;for(const a of e)if(!s(n.prizes[a-1]?.ways,i.get(n.prizes[a-1]?.id)))return null;return[...r.values()]}function xm(n,e,t,i,r){const a=Array.from({length:Xf(n,t)},(o,l)=>l+1).filter(o=>ya(n,t,o,i));return a.includes(r)?r:a.find(o=>hc(ya(n,t,o,i),e)>=1)??a[0]??1}function ix(n,e,t){const i=Cr(e?.uses),r=Cr(e?.left);return Math.min(1/0,...t.map(s=>{const a=n.prizes[s-1];return Math.min(i.get(a?.id)??1/0,r.get(a?.id)??1/0,a?.once?1:1/0)}))}function rx(n,e,t,i=0,r=ya(n),s=[]){if(!n)return 0;if(e?.free!=null)return Math.min(n.most,e.free);const a=Wf(n,e,i)[0],o=Ru(n,e);return Math.max(0,Math.min(n.most,hc(r,t),ix(n,e,s),a?a.left:1/0,o?o.left:1/0))}function sx(n,e,t,i,r=0,s=ya(n,i)){if(e?.waiting>0)return{kind:"waiting"};if(Wt(e?.chances).length===0)return{kind:"sold_out"};const a=Cr(e.chances),o=n.kind==="pick"?i.find(l=>!a.has(n.prizes[l-1]?.id)):void 0;if(o)return{kind:"gone",place:o};if(e?.free!=null){if(e.free<1)return{kind:"done"}}else{const l=Wf(n,e,r)[0];if(l?.over)return{kind:"limit_over"};if(l?.left===0)return{kind:"limit_again",wait:l.wait};if(hc(s,t)<1)return{kind:"missing"}}return n.kind==="pick"&&i.length!==n.pick?{kind:"pick"}:{kind:"ready"}}function ax(n,e){const t=n?.guarantee;if(!t)return null;const i=Math.min(t.after-1,Number(e?.points)||0);return{points:i,after:t.after,left:t.after-i,next:i>=t.after-1,choose:t.choose===!0}}function yo(n,e,t=Math.random){const i=Wt(n).filter(o=>(e.get(o.id)??0)>0),r=i.length>0?i:Wt(n),s=r.map(o=>Math.max(4,e.get(o.id)??1));let a=t()*s.reduce((o,l)=>o+l,0);for(let o=0;o<r.length;o++)if(a-=s[o],a<0)return r[o];return r[r.length-1]}function Zd(n,e,t,{lead:i=[],length:r=44,tail:s=5}={},a=Math.random){const o=[...i];for(;o.length<r;)o.push(yo(n,e,a));o.push(t);for(let l=0;l<s;l++)o.push(yo(n,e,a));return{strip:o,at:r}}function ox(n,e,t,i=Math.random){if(e&&e.kind!=="nothing")return Array.from({length:t},()=>e);const r=Wt(n).filter(l=>l.kind!=="nothing"),s=Wt(n).find(l=>l.kind==="nothing")??e,a=r.length>1?r:[...r,s].filter(Boolean);if(a.length===0)return Array.from({length:t},()=>e);const o=Array.from({length:t},()=>a[Math.min(a.length-1,Math.floor(i()*a.length))]);return a.length>1&&o.every(l=>l.id===o[0].id)&&(o[t-1]=a[(a.indexOf(o[0])+1)%a.length]),o}function lx(n,e,t=48){const i=Math.max(2,Math.ceil(16/n))*n+e;if(i<=t)return Array.from({length:i+1},(s,a)=>a%n);const r=Math.min(t,n);return Array.from({length:r+1},(s,a)=>((e-r+a)%n+n)%n)}function cx(n,e=8){const t=Wt(n),i=[...t];for(;t.length>0&&i.length<e;)i.push(...t);return i}function ux(n,e,t,i=[]){const r=Math.min(t,Math.max(1,n)),s=f=>(f*7919+13)%104729%251,a=Array.from({length:r},(f,d)=>d).sort((f,d)=>s(f)-s(d)||f-d),o=e>0?Math.min(r-1,Math.round((n-e)/n*r)):r,l=i.filter(f=>f<r),c=new Set([...l,...a.filter(f=>!l.includes(f))].slice(0,o));return Array.from({length:r},(f,d)=>c.has(d))}const Y=di({shown:!1,visible:!1,closing:!1,set:null,state:{left:[],chances:[],owned:[],limits:[]},held:{},title:"",tabs:[],tab:0,options:{speed:1,each:!1,showOnly:!1},idle:null,time:null,since:0,clock:0,phase:"rest",results:[],picks:[],holding:!1,message:null,locale:Ts?{}:{...jg},rarities:[],big:"legendary",images:"",vehicles:"",icons:{},customs:{}});let Cu=0,fx=0;function rt(n){return Y.locale[n]??n}function Ua(){return Math.max(0,Y.clock-Y.since)}function Pu(){Y.clock=Date.now()/1e3}function es(){return Cr(Y.state.chances)}function _n(n){const e=n?.kind==="nothing"?"#5a6072":xa(Y.rarities,n?.rarity).color;return CSS.supports("color",e)?e:"#8b93a7"}function Wi(n){return n?.kind!=="nothing"&&(n?.rarity??1)>=nx(Y.rarities,Y.big)}function Lu(n){Y.state=n,Pu(),Y.since=Y.clock}function dx(n){for(const e of["set","title","tab","images","vehicles","big"])Y[e]=n[e];Y.held=n.held??{},Y.tabs=n.tabs??[],Y.options=n.options??{},Y.idle=n.idle??null,Y.time=n.time??null,Y.icons=n.icons??{},Y.customs=n.customs??{},Y.rarities=n.rarities??[],Y.set.kind!=="pick"&&n.state.closed?.length&&(Y.set.prizes=Y.set.prizes.filter(e=>!n.state.closed.includes(e.id))),n.locale&&(Y.locale=n.locale),Y.phase="rest",Y.results=[],Y.picks=[],Y.holding=!1,Y.message=null,Lu(n.state)}function Ic(n,e="info"){clearTimeout(Cu),Y.message={text:n,kind:e,serial:++fx},Cu=setTimeout(()=>Y.message=null,6e3)}function hx(n){clearTimeout(Cu),Y.message={text:Qt(rt("idle_soon"),n),kind:"warning",idle:!0,serial:0}}function px(){Y.message?.idle&&(Y.message=null)}var mx=Pe("<span><!></span>");function en(n,e){Rt(e,!0);let t=xt(e,"size",3,60),i=xt(e,"tone",3,null),r=xt(e,"hidden",3,!1);var s=mx();let a;var o=J(s);{var l=f=>{vi(f,{name:"question"})},c=f=>{{let d=_e(()=>ex(e.prize,Y.images,Y.vehicles)),h=_e(()=>tx(e.prize,Y.icons,Y.customs));mm(f,{eager:!0,get srcs(){return u(d)},get label(){return e.prize.label},get glyph(){return u(h)}})}};Ze(o,f=>{r()?f(l):f(c,-1)})}He(()=>{a=it(s,1,"thing svelte-1kpwvv9",null,a,{small:t()<60}),_t(s,`--s:${t()??""};--ink:${i()??"var(--muted)"??""}`)}),Z(n,s),Ct()}E0();const Kt=di({count:1,way:0,own:!1}),ji={buy(){},skip(){},release(){},done(){},take(){},lock(){},tab(){},close(){}},jt=()=>Y.phase==="asking"||Y.phase==="playing",vn=()=>Y.phase==="won",Fo=()=>Cr(Y.state.off),qf=()=>xm(Y.set,Y.held,Y.picks,Fo(),Kt.way);function vx(){if(Y.set.kind==="pick"&&Y.picks.length===0)return;const n=xm(Y.set,Y.held,Y.picks,Fo(),Kt.own?Kt.way:0);n!==Kt.way&&(Kt.own=!1),Kt.way=n}const pc=()=>ya(Y.set,Y.picks,qf(),Fo())??[],Iu=()=>rx(Y.set,Y.state,Y.held,Ua(),pc(),Y.picks),yn=()=>Y.set.hidePrizes===!0,Xi=()=>vn()?Ma(Y.results):[],Fa=()=>vn()&&Y.results.length>1,zs=()=>Y.options.showOnly===!0,_x=(n,e)=>`${n.kind==="account"?"$":""}${e}`,Mm=(n,e)=>n.kind==="account"?`$${Rr(e)}`:n.kind==="custom"?`${Rr(e)} ${n.label}`:`${n.label}${e>1?` x${Rr(e)}`:""}`,gx=(n,e=0)=>({id:n.id,thing:n,count:gm(n.count,e),was:e>0?n.count:0});function Rn(){const{set:n}=Y,e=es(),t=Cr(Y.state.left),i=new Set(Wt(Y.state.owned)),r=new Set(Wt(Y.state.closed)),s=new Map(Wt(Y.state.again).map(([v,x,m])=>[v,{count:x,label:m}])),a=Cr(Y.state.uses),o=Cr(Y.state.ends),l=Fo(),c=new Set(n.guarantee?.choose?Wt(n.guarantee.targets):[]),f=new Map(n.prizes.map((v,x)=>[v.id,x+1])),d=n.prizes.filter(v=>!r.has(v.id)).sort((v,x)=>rs({prize:x})-rs({prize:v})),h=v=>{const x=i.has(v.id),m=a.get(v.id),_=n.kind==="pick"&&(x||m===0),y=t.get(v.id)===0;let w=xa(Y.rarities,v.rarity).label;v.kind==="nothing"?w="":y?w=rt("gone"):v.stock===1?w=rt("only_one"):_?w=rt(x?"owned":"bought"):s.has(v.id)?w=Qt(rt("again_worth"),s.get(v.id).count,s.get(v.id).label):x?w=rt("owned"):m!=null?w=Qt(rt("buys"),m):v.stock&&!n.pool&&(w=Qt(rt("left"),t.get(v.id)??v.stock));const S=e.get(v.id),A=!n.hideChances&&S!==void 0&&!(n.kind==="all"&&S===100)&&n.kind!=="pick";return{id:v.id,prize:v,gone:y,note:w,tone:_n(v),amount:Da(v,v.count,v.most),chance:A?_m(S):"",left:t.get(v.id),stock:v.stock,target:c.has(v.id),locked:Y.state.lock===v.id,owned:x,bought:_,place:f.get(v.id),can:e.has(v.id),off:l.get(v.id)??0,ends:o.has(v.id)?Math.max(0,o.get(v.id)-Ua()):null,prices:Wt(v.ways).map(T=>T.map(g=>gx(g,l.get(v.id))))}},p=(v,x,m)=>({...h(v),id:`${m}:${v.id}`,note:x,chance:"",target:!1,kind:m});return[...d.map(h),...Wt(n.always).map(v=>p(v,rt("always"),"always")),...n.last?[p(n.last,rt("last_prize"),"last")]:[]]}const ym=n=>n.map(e=>{const t=Y.held[e.id]??0,i=e.count*Kt.count;return{id:e.id,thing:e,text:Mm(e,i),held:_x(e,As(t)),lacking:t<i}});function Yf(){return Y.state.free!=null||zs()?[]:ym(pc())}function Yl(){if(Y.state.free!=null||zs())return[];const n=qf();return Array.from({length:Xf(Y.set,Y.picks)},(e,t)=>t+1).map(e=>({id:e,bill:ya(Y.set,Y.picks,e,Fo())})).filter(e=>e.bill).map(e=>({id:e.id,on:e.id===n,prices:ym(e.bill),lacking:hc(e.bill,Y.held)<Kt.count}))}function Sm(){return sx(Y.set,Y.state,Y.held,Y.picks,Ua(),pc())}const xx=()=>Wt(Y.set.purse).map(n=>({...n,held:As(Y.held[n.id]??0)})),bm=()=>Y.state.over>0?Math.max(0,Y.state.over-Ua()):null;function Mx(){const n=[Y.state.over,...Wt(Y.state.ends).map(([,e])=>e)].filter(e=>e>0);return n.length>0&&Math.min(...n)+1<Ua()}function yx(){const{set:n}=Y,e=rt("kinds");return n.kind==="pick"?Qt(e.pick,n.pick):n.kind==="random"&&n.rolls>1?Qt(e.randoms,n.rolls):e[n.kind]??""}function Zf(n){jt()||(vn()&&(Y.phase="rest"),Kt.count=1,Y.picks.includes(n)?Y.picks=Y.picks.filter(e=>e!==n):Y.set.pick===1?Y.picks=[n]:Y.picks.length<Y.set.pick&&(Y.picks=[...Y.picks,n]))}function Zl(){const{set:n}=Y,e=Sm();if(e.kind==="missing"){const t=pc().find(i=>(Y.held[i.id]??0)<i.count);return t?Qt(rt("missing"),Mm(t,t.count-(Y.held[t.id]??0))):""}return e.kind==="gone"?Rn().find(t=>t.place===e.place)?.note??rt("gone"):e.kind==="limit_again"?Qt(rt("limit_again"),Xl(e.wait,Y.locale)):e.kind==="pick"?n.pick>1?Qt(rt("chosen"),Y.picks.length,n.pick):Qt(rt("choose"),n.pick):e.kind==="limit_over"||e.kind==="sold_out"?rt(e.kind):null}function wm(){const{set:n}=Y,e={key:"done",label:rt("done"),run:()=>ji.done()};if(jt())return Y.holding&&n.style==="cards"?[{key:"release",label:rt("flip_rest"),run:()=>ji.release()}]:[{key:"skip",label:rt("skip"),off:!n.skip||Y.phase==="asking",run:()=>ji.skip()}];if(Y.state.waiting>0)return[...vn()?[e]:[],{key:"take",label:rt("take_waiting"),main:!0,run:()=>ji.take()}];if(zs())return[{...e,main:!0,off:!vn()}];const t=Zl(),i={key:"go",label:t??(vn()?rt("again"):Y.locale.go?.[n.style==="panel"&&n.kind==="pick"?"choose":n.style]??n.label),times:!t&&Kt.count>1?Kt.count:0,main:!0,off:Sm().kind!=="ready",run:()=>ji.buy()};return vn()?[e,i]:[i]}function Sx(){const n=wm().find(e=>e.main);n&&!n.off&&n.run()}function bx(){if(Y.message)return Y.message;if(Y.state.waiting>0&&!jt())return{text:`${Qt(rt("waiting"),Y.state.waiting)}. ${rt("waiting_hint")}`,kind:"warning"};const n=Y.state.free!=null?null:Wf(Y.set,Y.state,Ua())[0];return Y.state.free>0?{text:Qt(rt("left"),Y.state.free),kind:"info"}:{text:n&&!jt()&&!Zl()?Qt(rt("limit_left"),n.left,n.count):"",kind:"info"}}function Ur(n){const{prize:e}=n,t=e.kind==="nothing";return n.points?{blank:t,title:e.label,amount:`+${Rr(n.count)} ${n.points}`,rank:rt("again_got"),tone:_n(e),points:!0}:{blank:t,title:t?rt("nothing_title"):e.label,amount:t?e.label===rt("nothing_title")?"":e.label:n.times>1?`x${n.times}`:Da(e,n.count)||(e.ammo?Qt(rt("rounds"),e.ammo):""),rank:t?"":n.last?rt("last"):n.guaranteed?rt("guaranteed"):xa(Y.rarities,e.rarity).label,tone:_n(e)}}function wx(){const n=ax(Y.set,Y.state);return n?{...n,text:n.next?rt("guarantee_next"):Qt(rt("guarantee"),n.left),of:Qt(rt("guarantee_of"),n.points,n.after),ask:n.choose&&!Y.state.lock?rt("lock_pick"):""}:null}var Ex=Pe('<button type="button" class="shut svelte-158zd98"><kbd class="svelte-158zd98">ESC</kbd><!></button>');function jn(n,e){Rt(e,!1),pm();var t=Ex(),i=D(J(t));vi(i,{name:"x",size:14}),He(r=>Bt(t,"aria-label",r),[()=>rt("close")]),sn("click",t,()=>ji.close()),Z(n,t),Ct()}Ln(["click"]);var Tx=Pe('<button type="button" role="radio"><span class="arts svelte-1nqpck3"></span> <span class="text svelte-1nqpck3"><b> </b><small class="svelte-1nqpck3"> </small></span></button>'),Ax=Pe('<div role="radiogroup"></div>'),Rx=Pe('<span><!> <span class="text svelte-1nqpck3"><b> </b><small class="svelte-1nqpck3"> </small></span></span>'),Cx=Pe('<b class="svelte-1nqpck3"> </b>'),Px=Pe('<div class="cost svelte-1nqpck3"></div>');function ei(n,e){Rt(e,!0);let t=xt(e,"size",3,48),i=xt(e,"column",3,!1);const r=_e(Yl),s=_e(Yf);var a=Yt(),o=Mt(a);{var l=d=>{var h=Ax();let p;ft(h,21,()=>u(r),v=>v.id,(v,x)=>{var m=Tx();let _;var y=J(m);ft(y,21,()=>u(x).prices,z=>z.id,(z,C)=>{{let L=_e(()=>u(r).length>2?26:34);en(z,{get prize(){return u(C).thing},get size(){return u(L)}})}});var w=D(y,2),S=J(w);let A;var T=Xe(S,!0),g=D(S),E=Xe(g,!0);He((z,C,L)=>{Bt(m,"aria-checked",u(x).on),m.disabled=z,_=it(m,1,"svelte-1nqpck3",null,_,{on:u(x).on,lacking:u(x).lacking}),A=it(S,1,"svelte-1nqpck3",null,A,{money:u(x).prices.length===1&&u(x).prices[0].thing.kind==="account"}),We(T,C),We(E,L)},[()=>jt(),()=>u(x).prices.map(z=>z.text).join(" + "),()=>Qt(rt("have"),u(x).prices.map(z=>z.held).join(" / "))]),sn("click",m,()=>Object.assign(Kt,{way:u(x).id,own:!0})),Z(v,m)}),He(v=>{p=it(h,1,"ways svelte-1nqpck3",null,p,{column:i()}),Bt(h,"aria-label",v)},[()=>rt("pay")]),Z(d,h)},c=d=>{var h=Px();ft(h,21,()=>u(s),p=>p.id,(p,v)=>{var x=Rx();let m;var _=J(x);en(_,{get prize(){return u(v).thing},get size(){return t()}});var y=D(_,2),w=J(y);let S;var A=Xe(w,!0),T=D(w),g=Xe(T,!0);He(E=>{m=it(x,1,"one svelte-1nqpck3",null,m,{lacking:u(v).lacking}),S=it(w,1,"svelte-1nqpck3",null,S,{money:u(v).thing.kind==="account"}),We(A,u(v).text),We(g,E)},[()=>Qt(rt("have"),u(v).held)]),Z(p,x)},p=>{var v=Cx(),x=Xe(v,!0);He(m=>We(x,m),[()=>rt("free")]),Z(p,v)}),Z(d,h)},f=_e(()=>!zs());Ze(o,d=>{u(r).length>1?d(l):u(f)&&d(c,1)})}Z(n,a),Ct()}Ln(["click"]);var Lx=Pe('<div><button type="button" aria-label="Less"><!></button> <div class="digits svelte-9crcip"><span class="t-digit-group"></span></div> <button type="button" aria-label="More"><!></button> <button type="button"> </button></div>');function Ix(n,e){Rt(e,!0);let t=xt(e,"value",15,1),i=xt(e,"min",3,1),r=xt(e,"max",3,1),s=xt(e,"disabled",3,!1),a=xt(e,"maxLabel",3,"Max"),o=xt(e,"format",3,C=>String(C)),l,c=null;function f(C){return C=Math.floor(Number(C)),Number.isFinite(C)||(C=i()),Math.min(Math.max(r(),i()),Math.max(i(),C))}function d(C,L){t(f(t()+C*(L.shiftKey?10:1)))}function h(C){let L=0;for(;L<c.length&&L<C.length&&c[L]===C[L];)L++;l.classList.remove("is-animating"),l.replaceChildren(),[...C].forEach((k,U)=>{const F=document.createElement("span");if(F.className="t-digit",F.textContent=k,U<L||!/\d/.test(k)){F.dataset.same="",l.appendChild(F);return}const O=document.createElement("span");O.className="t-digit-slot";const K=C.length-1-U;K===1?O.dataset.stagger="1":K===0&&(O.dataset.stagger="2");const W=c[c.length-(C.length-U)];if(W&&/\d/.test(W)){const oe=document.createElement("span");oe.className="t-digit-old",oe.setAttribute("aria-hidden","true"),oe.textContent=W,O.appendChild(oe)}O.appendChild(F),l.appendChild(O)}),c=C,l.offsetHeight,l.classList.add("is-animating")}Tn(()=>{const C=o()(t());if(l){if(c===null){l.textContent=C,c=C;return}C!==c&&h(C)}});var p=Lx();let v;var x=J(p);let m;var _=J(x);vi(_,{name:"minus",size:15});var y=D(x,2),w=J(y);Gt(w,C=>l=C,()=>l);var S=D(y,2);let A;var T=J(S);vi(T,{name:"plus",size:15});var g=D(S,2);let E;var z=Xe(g,!0);He(()=>{v=it(p,1,"stepper svelte-9crcip",null,v,{off:s()}),m=it(x,1,"step svelte-9crcip",null,m,{dim:s()||t()<=i()}),x.disabled=s()||t()<=i(),A=it(S,1,"step svelte-9crcip",null,A,{dim:s()||t()>=r()}),S.disabled=s()||t()>=r(),E=it(g,1,"max svelte-9crcip",null,E,{on:!s()&&t()>=r()&&r()>i()}),g.disabled=s()||r()<=i(),We(z,a())}),sn("click",x,C=>d(-1,C)),sn("click",S,C=>d(1,C)),sn("click",g,()=>t(f(r()))),Z(n,p),Ct()}Ln(["click"]);var Nx=Pe('<div class="count"><!></div>');function ai(n,e){Rt(e,!0);let t=xt(e,"width",3,190);const i=_e(()=>Math.max(1,Iu())),r=_e(()=>Y.set.most>1&&!zs()&&!(Y.state.waiting>0));Tn(()=>{!jt()&&Kt.count>u(i)&&(Kt.count=u(i))});var s=Yt(),a=Mt(s);{var o=l=>{var c=Nx(),f=J(c);{let d=_e(()=>jt()||Iu()<1),h=_e(()=>rt("max"));Ix(f,{min:1,get max(){return u(i)},get disabled(){return u(d)},get maxLabel(){return u(h)},get format(){return As},get value(){return Kt.count},set value(p){Kt.count=p}})}He(()=>_t(c,`width:calc(${t()??""} * var(--u))`)),Z(l,c)};Ze(a,l=>{u(r)&&l(o)})}Z(n,s),Ct()}var Dx=Pe('<em class="svelte-170opcq"> </em>'),Ux=Pe('<button type="button"> <!></button>'),Fx=Pe('<div class="go svelte-170opcq"></div>');function Bn(n,e){Rt(e,!0);let t=xt(e,"size",3,48),i=xt(e,"wide",3,220);var r=Fx();ft(r,21,wm,s=>s.key,(s,a)=>{var o=Ux();let l;var c=J(o),f=D(c);{var d=h=>{var p=Dx(),v=Xe(p);He(()=>We(v,`x${u(a).times??""}`)),Z(h,p)};Ze(f,h=>{u(a).times&&h(d)})}He(()=>{o.disabled=u(a).off,l=it(o,1,"svelte-170opcq",null,l,{main:u(a).main}),We(c,u(a).label)}),sn("click",o,function(...h){u(a).run?.apply(this,h)}),Z(s,o)}),He(()=>_t(r,`--s:${t()??""};--w:${i()??""}`)),Z(n,r),Ct()}Ln(["click"]);var Ox=Pe('<img alt="" class="svelte-1hwge53"/>');function Oo(n,e){Rt(e,!0);let t=xt(e,"icon",3,"box"),i=xt(e,"size",3,14);const r=_e(()=>/[/.:]/.test(t()));var s=Yt(),a=Mt(s);{var o=c=>{var f=Ox();He(()=>{Bt(f,"src",t()),_t(f,`width:calc(${i()??""} * var(--u));height:calc(${i()??""} * var(--u))`)}),Z(c,f)},l=c=>{vi(c,{get name(){return t()},get size(){return i()}})};Ze(a,c=>{u(r)?c(o):c(l,-1)})}Z(n,s),Ct()}var zx=Pe('<small class="svelte-16dqocm"> </small>'),kx=Pe('<div><span class="ic svelte-16dqocm"><!></span> <span class="names svelte-16dqocm"><b class="svelte-16dqocm"> </b><!></span></div>');function oi(n,e){Rt(e,!0);let t=xt(e,"center",3,!1),i=xt(e,"about",3,!0);var r=kx();let s;var a=J(r),o=J(a);{let p=_e(()=>e.set.icon??"gift");Oo(o,{get icon(){return u(p)},size:21})}var l=D(a,2),c=J(l),f=Xe(c,!0),d=D(c);{var h=p=>{var v=zx(),x=Xe(v,!0);He(()=>We(x,e.set.description)),Z(p,v)};Ze(d,p=>{i()&&e.set.description&&p(h)})}He(()=>{s=it(r,1,"head svelte-16dqocm",null,s,{center:t()}),We(f,Y.title||e.set.label)}),Z(n,r),Ct()}var Bx=Pe('<button type="button"><!></button>');function ks(n,e){Rt(e,!0);let t=xt(e,"size",3,26);var i=Yt(),r=Mt(i);{var s=a=>{var o=Bx();let l;var c=J(o);{let f=_e(()=>t()*.54);vi(c,{name:"lock",get size(){return u(f)}})}He((f,d,h)=>{l=it(o,1,"lock svelte-9k71l5",null,l,{on:e.g.locked}),o.disabled=f,_t(o,`--s:${t()??""}`),Bt(o,"aria-pressed",e.g.locked),Bt(o,"aria-label",d),Bt(o,"title",h)},[()=>jt(),()=>rt(e.g.locked?"locked":"lock"),()=>rt(e.g.locked?"locked":"lock")]),sn("click",o,()=>ji.lock(e.g.prize.id)),Z(a,o)};Ze(r,a=>{e.g.target&&a(s)})}Z(n,i),Ct()}Ln(["click"]);var Gx=Pe("<span> </span>"),Hx=Pe('<small class="svelte-1k7rhxy"> </small>'),Vx=Pe('<div><span class="aura svelte-1k7rhxy"></span> <span class="art svelte-1k7rhxy"><!></span> <b class="svelte-1k7rhxy"> </b> <!> <!></div>');function Qn(n,e){Rt(e,!0);let t=xt(e,"size",3,150);const i=_e(()=>Ur(e.row)),r=_e(()=>!u(i).blank&&(e.row.prize.rarity??1)>1);var s=Vx();let a;var o=D(J(s),2),l=J(o);{let x=_e(()=>t()*.62);en(l,{get prize(){return e.row.prize},get size(){return u(x)}})}var c=D(o,2),f=Xe(c,!0),d=D(c,2);{var h=x=>{var m=Gx();let _;var y=Xe(m,!0);He(()=>{_=it(m,1,"amount svelte-1k7rhxy",null,_,{money:e.row.prize.kind==="account"&&!u(i).points}),We(y,u(i).amount)}),Z(x,m)};Ze(d,x=>{u(i).amount&&x(h)})}var p=D(d,2);{var v=x=>{var m=Hx(),_=Xe(m,!0);He(()=>We(_,u(i).rank)),Z(x,m)};Ze(p,x=>{u(i).rank&&x(v)})}He(x=>{a=it(s,1,"loot air svelte-1k7rhxy",null,a,{rare:u(r),big:x,points:u(i).points}),_t(s,`--t:${t()??""};--rarity:${u(i).tone??""}`),We(f,u(i).title)},[()=>Wi(e.row.prize)]),Z(n,s),Ct()}var Wx=Pe('<small class="svelte-jpepbv"><!> </small>'),Xx=Pe('<div><p class="svelte-jpepbv"><b class="svelte-jpepbv"> </b><span class="svelte-jpepbv"> </span></p> <span class="line svelte-jpepbv"><i class="svelte-jpepbv"></i></span> <!></div>');function _i(n,e){Rt(e,!0);const t=_e(wx);var i=Yt(),r=Mt(i);{var s=a=>{var o=Xx();let l;var c=J(o),f=J(c),d=Xe(f,!0),h=D(f),p=Xe(h,!0),v=D(c,2),x=Xe(v),m=D(v,2);{var _=y=>{var w=Wx(),S=J(w);vi(S,{name:"lock",size:12});var A=D(S,1,!0);He(()=>We(A,u(t).ask)),Z(y,w)};Ze(m,y=>{u(t).ask&&y(_)})}He(()=>{l=it(o,1,"pledge svelte-jpepbv",null,l,{next:u(t).next}),We(d,u(t).text),We(p,u(t).of),_t(x,`transform:scaleX(${(u(t).points+(u(t).next?1:0))/u(t).after})`)}),Z(a,o)};Ze(r,a=>{u(t)&&a(s)})}Z(n,i),Ct()}function Pr(n,e,t,i){const r=(c,f)=>1-3*f+3*c,s=(c,f)=>3*f-6*c,a=c=>3*c,o=(c,f,d)=>((r(f,d)*c+s(f,d))*c+a(f))*c,l=(c,f,d)=>3*r(f,d)*c*c+2*s(f,d)*c+a(f);return c=>{if(c<=0)return 0;if(c>=1)return 1;let f=c;for(let d=0;d<8;d++){const h=o(f,n,t)-c;if(Math.abs(h)<1e-5)break;const p=l(f,n,t);if(Math.abs(p)<1e-6)break;f-=h/p}return f=Math.min(1,Math.max(0,f)),o(f,e,i)}}const mc=Pr(.22,1,.36,1),Sa=()=>typeof matchMedia=="function"&&matchMedia("(prefers-reduced-motion: reduce)").matches,qx=n=>n;function Fr(n,{leaves:e=!1}={}){return e&&Object.assign(n.style,{position:"absolute",left:"0",right:"0",top:"0",height:`${n.offsetHeight}px`,pointerEvents:"none"}),{duration:Sa()?0:e?90:180,easing:qx,css:t=>`opacity:${t}`}}function Jf(){return{duration:Sa()?0:150,easing:mc,css:(n,e)=>`opacity:${n};filter:blur(${2*e}px)`}}var Yx=Pe("<span> </span>"),Zx=Pe('<span role="status"><!></span>');function Gn(n,e){Rt(e,!0);const t=_e(bx),i=_e(()=>u(t).text.replace(/\d+/g,"0"));var r=Yt(),s=Mt(r);{var a=o=>{var l=Zx(),c=J(l);dc(c,()=>u(i),f=>{var d=Yx(),h=Xe(d,!0);He(()=>We(h,u(t).text)),Ci(1,d,()=>Fr),Z(f,d)}),He(()=>it(l,1,`say ${u(t).kind??""}`,"svelte-1x67raz")),Z(o,l)};Ze(s,o=>{u(t).text&&o(a)})}Z(n,r),Ct()}var Jx=Pe('<span class="t-subtle-number"></span>');function Kx(n,e){Rt(e,!0);let t=xt(e,"value",3,0),i=xt(e,"format",3,l=>Number(l).toLocaleString("en-US")),r,s=null,a="";Tn(()=>{const l=Number(t())||0,c=i()(l);if(!r)return;if(s===null){r.textContent=c,r.setAttribute("aria-label",c),s=l,a=c;return}if(c===a)return;const f=a,d=f.length===c.length;r.style.setProperty("--subtle-dir",l>=s?"1":"-1"),r.setAttribute("aria-label",c),r.classList.remove("is-animating"),r.replaceChildren(),[...c].forEach((h,p)=>{if(d&&f[p]===h){r.append(h);return}const v=document.createElement("span");if(v.className="t-subtle-slot",d){const m=document.createElement("span");m.className="t-subtle-old",m.setAttribute("aria-hidden","true"),m.textContent=f[p],v.appendChild(m)}const x=document.createElement("span");x.className="t-subtle-new",x.textContent=h,v.appendChild(x),r.appendChild(v)}),s=l,a=c,r.offsetHeight,r.classList.add("is-animating")});var o=Jx();Gt(o,l=>r=l,()=>r),Z(n,o),Ct()}var $x=Pe("<span></span>"),Qx=Pe('<span class="count svelte-1lde95s"><!></span>'),jx=Pe('<button type="button" class="t-tab svelte-1lde95s" role="tab"><!> <!> <span> </span> <!></button>'),e1=Pe('<div class="t-tabs seg svelte-1lde95s" role="tablist"><span class="t-tabs-pill"></span> <!></div>');function t1(n,e){Rt(e,!0);let t=xt(e,"items",19,()=>[]),i,r,s=!1;function a(f){if(!i||!r)return;const d=i.querySelector('.t-tab[aria-selected="true"]')||i.querySelector(".t-tab");if(d)if(f)r.style.transform=`translateX(${d.offsetLeft}px)`,r.style.width=`${d.offsetWidth}px`;else{const h=r.style.transition;r.style.transition="none",r.style.transform=`translateX(${d.offsetLeft}px)`,r.style.width=`${d.offsetWidth}px`,r.offsetWidth,r.style.transition=h}}Tn(()=>{e.value,t().length,a(s),s=!0}),Tn(()=>{if(!i)return;const f=new ResizeObserver(()=>a(s));return f.observe(i),document.fonts?.ready.then(()=>a(!1)),()=>f.disconnect()});var o=e1(),l=J(o);Gt(l,f=>r=f,()=>r);var c=D(l,2);ft(c,17,t,f=>f.name,(f,d)=>{var h=jx(),p=J(h);{var v=A=>{Oo(A,{get icon(){return u(d).icon},size:14})};Ze(p,A=>{u(d).icon&&A(v)})}var x=D(p,2);{var m=A=>{var T=$x();He(()=>it(T,1,`dot ${u(d).dot??""}`,"svelte-1lde95s")),Z(A,T)};Ze(x,A=>{u(d).dot&&A(m)})}var _=D(x,2),y=Xe(_,!0),w=D(_,2);{var S=A=>{var T=Qx(),g=J(T);Kx(g,{get value(){return u(d).count},format:E=>String(E)}),Z(A,T)};Ze(w,A=>{u(d).count!=null&&A(S)})}He(()=>{Bt(h,"aria-selected",e.value===u(d).name?"true":"false"),We(y,u(d).label)}),sn("click",h,()=>e.value!==u(d).name&&e.onchange(u(d).name)),Z(f,h)}),Gt(o,f=>i=f,()=>i),Z(n,o),Ct()}Ln(["click"]);function ur(n){const e=()=>{n.dataset.more=String(n.scrollHeight-n.clientHeight-n.scrollTop>4)},t=new ResizeObserver(e),i=()=>{t.disconnect(),t.observe(n);for(const s of n.children)t.observe(s);e()},r=new MutationObserver(i);return r.observe(n,{childList:!0}),n.addEventListener("scroll",e,{passive:!0}),i(),{destroy(){t.disconnect(),r.disconnect(),n.removeEventListener("scroll",e)}}}function ss(n){const e=t=>{n.scrollWidth<=n.clientWidth||t.deltaX!==0||(t.preventDefault(),n.scrollLeft+=t.deltaY)};return n.addEventListener("wheel",e,{passive:!1}),{destroy:()=>n.removeEventListener("wheel",e)}}var n1=Pe('<div class="tabs svelte-1ubhdxk"><!></div>');function Hn(n,e){Rt(e,!0);const t=_e(()=>Y.tabs.map(a=>({name:a.index,label:a.label,icon:a.icon})));var i=Yt(),r=Mt(i);{var s=a=>{var o=n1(),l=J(o);t1(l,{get items(){return u(t)},get value(){return Y.tab},onchange:c=>ji.tab(c)}),an(o,c=>ss?.(c)),Z(a,o)};Ze(r,a=>{u(t).length>1&&a(s)})}Z(n,i),Ct()}var i1=Pe('<div class="haul svelte-1n792u2"></div>'),r1=Pe('<span class="left-of svelte-1n792u2"><b class="svelte-1n792u2"> </b><small class="svelte-1n792u2"> </small></span><span class="bar svelte-1n792u2"><i class="svelte-1n792u2"></i></span>',1),s1=Pe('<div><!> <span class="words svelte-1n792u2"><b class="svelte-1n792u2"> <i> </i></b><small class="svelte-1n792u2"> </small></span> <!> <!></div>'),a1=Pe('<button type="button"><span class="turn svelte-1n792u2"><span class="side front svelte-1n792u2"></span><span class="side back svelte-1n792u2"><!></span></span></button>'),o1=Pe('<div><div class="left svelte-1n792u2"><div class="air"><!></div> <!> <div class="ranks scroll svelte-1n792u2"><!></div> <!> <div class="pay svelte-1n792u2"><!><!></div> <!> <!></div> <div class="right svelte-1n792u2"><div class="count air svelte-1n792u2"><b class="svelte-1n792u2"> </b><span class="svelte-1n792u2"> </span><!></div> <div class="wall svelte-1n792u2"><div class="grid svelte-1n792u2"></div></div></div></div>');function l1(n,e){Rt(e,!0);const t=_e(Iu),i=_e(Rn),r=_e(Xi),s=100;let a=st([]),o=st([]),l=st(new Map),c=st(new Set),f=$n(()=>Ru(e.set,Y.state)?.left??0);const d=_e(()=>Ru(e.set,Y.state)??{left:0,of:1}),h=_e(()=>ux(u(d).of,u(d).left,s,u(a))),p=_e(()=>u(h).length>48?10:u(h).length>20?8:5),v=_e(()=>Y.phase==="rest"||Y.phase==="won");Tn(()=>{u(d).left>f&&ke(a,[]),f=u(d).left}),Tn(()=>{const H=Math.min(Kt.count,u(t)),ee=u(h).map((X,ne)=>X?-1:ne).filter(X=>X>=0);Y.phase==="rest"&&$n(()=>{const X=u(o).filter(q=>ee.includes(q)).slice(-H),ne=ee.filter(q=>!X.includes(q));for(;X.length<H&&ne.length>0;)X.push(ne.splice(Math.floor(Math.random()*ne.length),1)[0]);(X.length!==u(o).length||X.some((q,Q)=>q!==u(o)[Q]))&&ke(o,X)})});function x(H){if(!(Y.phase!=="rest"||u(h)[H]||u(t)<1||zs())){if(u(o).includes(H)){if(u(o).length===1)return;ke(o,u(o).filter(ee=>ee!==H))}else ke(o,Kt.count<u(t)&&Kt.count>1?[...u(o),H]:[...u(o).slice(1),H]);Kt.count=Math.max(1,u(o).length)}}async function m({results:H,run:ee,sound:X}){const ne=H.filter(b=>!b.last),q=u(h).map((b,N)=>b?-1:N).filter(b=>b>=0&&!u(o).includes(b));let Q=u(o).filter(b=>!u(h)[b]);for(;Q.length<ne.length&&q.length>0;)Q=[...Q,q.splice(Math.floor(Math.random()*q.length),1)[0]];Q=Q.slice(0,ne.length),ke(o,Q),ke(l,new Map(Q.map((b,N)=>[b,ne[N]]))),await ee.wait(200);for(const b of Q)ke(c,new Set([...u(c),b])),X("flip"),await ee.wait(Q.length>5?130:260);await ee.wait(900),ke(a,[...u(a),...Q])}Tn(()=>{u(v)&&(ke(l,new Map),ke(c,new Set))});var _={play:m},y=o1();let w;var S=J(y),A=J(S),T=J(A);oi(T,{get set(){return e.set}});var g=D(A,2);Hn(g,{});var E=D(g,2),z=J(E);{var C=H=>{var ee=i1();ft(ee,21,()=>u(r),$t,(X,ne)=>{{let q=_e(()=>u(r).length>6?98:134);Qn(X,{get row(){return u(ne)},get size(){return u(q)}})}}),Z(H,ee)},L=H=>{var ee=Yt(),X=Mt(ee);ft(X,17,()=>u(i),ne=>ne.id,(ne,q)=>{var Q=s1();let b;var N=J(Q);en(N,{get prize(){return u(q).prize},size:62});var ae=D(N,2),Ee=J(ae),ye=J(Ee),Ne=D(ye);let xe;var de=Xe(Ne,!0),ie=D(Ee),se=Xe(ie,!0),I=D(ae,2);ks(I,{get g(){return u(q)}});var Ae=D(I,2);{var we=Re=>{var fe=r1(),Je=Mt(fe),qe=J(Je),Ke=Xe(qe,!0),R=D(qe),M=Xe(R),V=D(Je),ce=Xe(V);He((me,Ue)=>{We(Ke,me),We(M,`/ ${Ue??""}`),_t(ce,`transform:scaleX(${(u(q).left??0)/u(q).stock})`)},[()=>As(u(q).left??0),()=>As(u(q).stock)]),Z(Re,fe)};Ze(Ae,Re=>{!u(q).kind&&u(q).stock&&Re(we)})}He(Re=>{b=it(Q,1,"rank pane svelte-1n792u2",null,b,{gone:u(q).gone}),_t(Q,`--own:${u(q).tone??""}`),We(ye,`${u(q).prize.label??""} `),xe=it(Ne,1,"svelte-1n792u2",null,xe,{money:u(q).prize.kind==="account"}),We(de,u(q).amount),We(se,Re)},[()=>u(q).kind?u(q).note:u(q).gone?rt("gone"):u(q).note]),Z(ne,Q)}),Z(H,ee)},k=_e(()=>!yn());Ze(z,H=>{u(r).length>0?H(C):u(k)&&H(L,1)})}an(E,H=>ur?.(H));var U=D(E,2);_i(U,{});var F=D(U,2),O=J(F);ei(O,{});var K=D(O);ai(K,{});var W=D(F,2);Gn(W,{});var oe=D(W,2);Bn(oe,{size:54,wide:200});var $=D(S,2),re=J($),ve=J(re),Ie=Xe(ve,!0),Se=D(ve),B=Xe(Se,!0),le=D(Se);jn(le,{});var he=D(re,2),Me=J(he);return ft(Me,21,()=>u(h),$t,(H,ee,X)=>{const ne=_e(()=>u(l).get(X));var q=a1();let Q;var b=J(q),N=J(b);N.textContent=X+1;var ae=D(N),Ee=J(ae);{var ye=xe=>{{let de=_e(()=>u(p)>8?46:64);en(xe,{get prize(){return u(ne).prize},get size(){return u(de)}})}},Ne=_e(()=>u(ne)&&u(c).has(X));Ze(Ee,xe=>{u(Ne)&&xe(ye)})}He((xe,de,ie,se,I)=>{Q=it(q,1,"ticket svelte-1n792u2",null,Q,{gone:u(ee),on:xe,turned:de}),q.disabled=u(ee)||Y.phase!=="rest",_t(q,`--tone:${ie??""};--n:${se??""}`),Bt(q,"aria-label",I)},[()=>u(o).includes(X)&&!u(ee),()=>u(c).has(X),()=>u(ne)?_n(u(ne).prize):"var(--accent)",()=>X%u(p)+Math.floor(X/u(p)),()=>String(X+1)]),sn("click",q,()=>x(X)),Z(H,q)}),He((H,ee,X)=>{w=it(y,1,"board dim svelte-1n792u2",null,w,{live:Y.phase==="rest"}),We(Ie,H),We(B,ee),_t(Me,`--cols:${u(p)??""};--rows:${X??""}`)},[()=>Qt(rt("left_total"),As(u(d).left),As(u(d).of)),()=>rt("ticket_hint"),()=>Math.ceil(u(h).length/u(p))]),Z(n,y),Ct(_)}Ln(["click"]);var c1=Pe('<div class="note svelte-1ctu6qg"> </div>'),u1=Pe('<span class="lock svelte-1ctu6qg"><!></span>'),f1=Pe('<div><div class="top svelte-1ctu6qg"><span> </span><b> </b></div> <div class="art svelte-1ctu6qg"><!></div> <div class="label svelte-1ctu6qg"> </div> <!> <!></div>');function as(n,e){Rt(e,!0);let t=xt(e,"amount",3,""),i=xt(e,"corner",3,""),r=xt(e,"note",3,""),s=xt(e,"label",19,()=>e.prize.label),a=xt(e,"size",3,104),o=xt(e,"tall",3,1),l=xt(e,"gone",3,!1),c=xt(e,"hidden",3,!1),f=xt(e,"lock",3,null),d=xt(e,"plain",3,!1);const h=_e(()=>String(t()).length>6),p=_e(()=>r()||(u(h)?i():"")),v=_e(()=>!c()&&e.prize.kind!=="nothing"&&(e.prize.rarity??1)>1);var x=f1();let m;var _=J(x),y=J(_),w=Xe(y,!0),S=D(y);let A;var T=Xe(S,!0),g=D(_,2),E=J(g);{let O=_e(()=>a()*(o()>1.1?.56:u(p)&&!c()?.46:.5));en(E,{get prize(){return e.prize},get hidden(){return c()},get size(){return u(O)}})}var z=D(g,2),C=Xe(z,!0),L=D(z,2);{var k=O=>{var K=c1(),W=Xe(K,!0);He(()=>We(W,u(p))),Z(O,K)};Ze(L,O=>{u(p)&&!c()&&O(k)})}var U=D(L,2);{var F=O=>{var K=u1(),W=J(K);{let oe=_e(()=>Math.max(20,a()*.19));ks(W,{get g(){return f()},get size(){return u(oe)}})}Z(O,K)};Ze(U,O=>{f()&&O(F)})}He((O,K)=>{m=it(x,1,"tile svelte-1ctu6qg",null,m,{rare:u(v),gone:l(),plain:d()}),_t(x,`--t:${a()??""};--k:${o()??""};--rarity:${O??""}`),We(w,c()||u(h)?"":i()),A=it(S,1,"svelte-1ctu6qg",null,A,{money:e.prize.kind==="account"}),We(T,c()?"":t()),We(C,K)},[()=>_n(e.prize),()=>c()?rt("unknown"):s()]),Z(n,x),Ct()}const Kf="cubic-bezier(0.22, 1, 0.36, 1)",$f="cubic-bezier(0.12, 0.6, 0.14, 1)",Qf="cubic-bezier(0.45, 0, 0.55, 1)";function d1(n=1){const e=new Set,t=new Set,i=new Set,r=new Set;let s=Sa();const a=Math.max(.1,Number(n)||1);function o(p,v,{duration:x=250,easing:m=Kf,delay:_=0,onframe:y}={}){if(!p)return Promise.resolve();const w=p.animate(v,{duration:s?0:x/a,delay:s?0:_/a,easing:m,fill:"both"});e.add(w);let S=0;const A=()=>{y(p),S=requestAnimationFrame(A)};return y&&!s&&(S=requestAnimationFrame(A)),w.finished.catch(()=>{}).then(()=>{cancelAnimationFrame(S),e.delete(w),p.isConnected&&(w.commitStyles(),w.cancel())})}function l(p,{duration:v=600,ease:x=mc,delay:m=0}={}){return s?Promise.resolve(p(1)):new Promise(_=>{const y=performance.now()+m/a,w={finish(){cancelAnimationFrame(w.frame),r.delete(w),p(1),_()}},S=A=>{const T=(A-y)/(v/a);if(T>=1)return w.finish();T>=0&&p(x(T)),w.frame=requestAnimationFrame(S)};w.frame=requestAnimationFrame(S),r.add(w)})}function c(p){return s?Promise.resolve():new Promise(v=>{const x={resolve:v};x.id=setTimeout(()=>{t.delete(x),v()},p/a),t.add(x)})}function f(){return s?Promise.resolve():new Promise(p=>i.add(p))}function d(){for(const p of i)p();i.clear()}function h(){s=!0;for(const p of e)p.finish();for(const p of[...r])p.finish();for(const p of t)clearTimeout(p.id),p.resolve();t.clear(),d()}return{move:o,tween:l,wait:c,hold:f,release:d,skip:h}}function Em(n,e=70){let t=null,i=0;return r=>{if(r===t)return;const s=t===null;t=r;const a=performance.now();s||a-i<e||(i=a,n("tick"))}}function Tm(n){return new DOMMatrix(getComputedStyle(n).transform)}var h1=Pe('<img alt="" draggable="false" class="svelte-16d2egp"/>'),p1=ht('<svg viewBox="0 0 400 380" aria-hidden="true" class="svelte-16d2egp"><defs><linearGradient id="bx-side" x1="0" x2="1"><stop offset="0" stop-color="#1c2436"></stop><stop offset="0.42" stop-color="#303c57"></stop><stop offset="1" stop-color="#121826"></stop></linearGradient><linearGradient id="bx-lid" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#46557a"></stop><stop offset="1" stop-color="#26304a"></stop></linearGradient><linearGradient id="bx-band" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4fcaff"></stop><stop offset="1" stop-color="#0788c6"></stop></linearGradient></defs><path d="M64 168h272l-14 170a16 16 0 0 1-16 14H94a16 16 0 0 1-16-14z" fill="url(#bx-side)"></path><path d="M64 168h272l-2 22H66z" fill="#000" opacity="0.4"></path><path d="M178 168h44v184h-44z" fill="url(#bx-band)"></path><path d="M178 168h44v22h-44z" fill="#000" opacity="0.35"></path><g class="lid svelte-16d2egp"><rect x="48" y="112" width="304" height="60" rx="10" fill="url(#bx-lid)"></rect><rect x="58" y="112" width="284" height="2" fill="#fff" opacity="0.3"></rect><rect x="174" y="112" width="52" height="60" fill="url(#bx-band)"></rect><path d="M200 112c-20-52-76-66-88-40-10 24 34 40 88 40zM200 112c20-52 76-66 88-40 10 24-34 40-88 40z" fill="none" stroke="#0aaffb" stroke-width="13" stroke-linejoin="round"></path><circle cx="200" cy="108" r="13" fill="#7fd8ff"></circle></g></svg>'),m1=Pe('<span class="glow svelte-16d2egp"></span>'),v1=Pe('<div role="presentation"><!> <!></div>'),_1=Pe('<div role="presentation"><div class="heart svelte-16d2egp"><span class="light svelte-16d2egp"></span> <div class="whole svelte-16d2egp"><!></div> <!></div> <div class="low air svelte-16d2egp"><!> <!> <!> <!> <!> <!> <!></div> <div class="say air svelte-16d2egp"><!></div></div>');function g1(n,e){Rt(e,!0);let t=st(void 0),i=st(void 0),r=st(void 0),s=st("var(--accent)"),a=st(!1),o=st(0),l=st(null),c=null;const f=_e(Rn),d=_e(Xi),h=_e(()=>vn()?u(d).map((Se,B)=>({id:`w${B}`,prize:Se.prize,row:Se,big:Wi(Se.prize),tone:_n(Se.prize)})):yn()?[]:u(f)),p=_e(()=>360/Math.max(1,u(h).length)),v=_e(()=>vn()&&u(h).length<=5);function x(Se){if(u(v)){const he=(Se-(u(h).length-1)/2)*232,Me=-262+Math.abs(Se-(u(h).length-1)/2)**2*26;return`--x:${he};--y:${Me};--k:1;--dim:1;z-index:5`}const B=(Se*u(p)+u(o))*Math.PI/180,le=(Math.cos(B)+1)/2;return`--x:${(Math.sin(B)*640).toFixed(1)};--y:${(-330+le*500).toFixed(1)};--k:${(.72+le*.28).toFixed(3)};--dim:${(.78+le*.22).toFixed(3)};z-index:${le>.5?6:1}`}Ia(()=>{let Se=0,B=performance.now();const le=he=>{const Me=Math.min(60,he-B);B=he,!c&&u(l)===null&&!u(v)&&!Sa()&&ke(o,(u(o)+Me*(u(a)?.05:.009))%360),Se=requestAnimationFrame(le)};return Se=requestAnimationFrame(le),()=>cancelAnimationFrame(Se)});function m(Se){c&&ke(o,c.turn+(Se.clientX-c.x)/window.innerWidth*170)}async function _({row:Se,run:B,sound:le}){ke(s,_n(Se.prize),!0),u(t).style.transform="",u(i)&&(u(i).style.transform=""),u(r).style.opacity="0",ke(a,!0);for(let he=0;he<2;he++)le("tick"),await B.move(u(t),[{transform:"rotate(0deg)"},{transform:"rotate(-2.5deg)"},{transform:"rotate(2.5deg)"},{transform:"rotate(0deg)"}],{duration:420,easing:Qf});le("flip"),B.move(u(r),[{opacity:0,transform:"scaleY(0.2)"},{opacity:.75,transform:"scaleY(1)"}],{duration:750}),await B.move(u(i),[{transform:"translate(0px, 0px) rotate(0deg)"},{transform:"translate(180px, 120px) rotate(38deg)"}],{duration:640,easing:Kf}),ke(a,!1)}function y(){u(i)&&(u(i).style.transform=""),u(r).style.opacity="0",ke(s,"var(--accent)")}var w={play:_,reset:y},S=_1();An("pointermove",$i,m),An("pointerup",$i,()=>c=null);let A;var T=J(S),g=J(T);Gt(g,Se=>ke(r,Se),()=>u(r));var E=D(g,2),z=J(E);{var C=Se=>{var B=h1();He(()=>Bt(B,"src",e.set.image)),Z(Se,B)},L=Se=>{var B=p1(),le=D(J(B),5);Gt(le,he=>ke(i,he),()=>u(i)),Z(Se,B)};Ze(z,Se=>{e.set.image?Se(C):Se(L,-1)})}Gt(E,Se=>ke(t,Se),()=>u(t));var k=D(E,2);ft(k,19,()=>u(h),Se=>Se.id,(Se,B,le)=>{var he=v1();let Me;var H=J(he);{var ee=Q=>{var b=m1();Z(Q,b)};Ze(H,Q=>{u(B).big&&Q(ee)})}var X=D(H,2);{var ne=Q=>{{let b=_e(()=>u(v)?200:160);Qn(Q,{get row(){return u(B).row},get size(){return u(b)}})}},q=Q=>{as(Q,{get prize(){return u(B).prize},size:160,tall:1.12,get amount(){return u(B).amount},get corner(){return u(B).chance},get note(){return u(B).note},get gone(){return u(B).gone},get lock(){return u(B)}})};Ze(X,Q=>{u(B).row?Q(ne):Q(q,-1)})}He(Q=>{Me=it(he,1,"float svelte-16d2egp",null,Me,{big:u(B).big}),_t(he,`${Q??""};--own:${u(B).tone??""}`)},[()=>x(u(le))]),An("pointerenter",he,()=>ke(l,u(B).id,!0)),An("pointerleave",he,()=>ke(l,null)),Z(Se,he)});var U=D(T,2),F=J(U);oi(F,{get set(){return e.set}});var O=D(F,2);Hn(O,{});var K=D(O,2);ei(K,{});var W=D(K,2);ai(W,{});var oe=D(W,2);_i(oe,{});var $=D(oe,2);Bn($,{size:52,wide:190});var re=D($,2);jn(re,{});var ve=D(U,2),Ie=J(ve);return Gn(Ie,{}),He(()=>{A=it(S,1,"box svelte-16d2egp",null,A,{open:u(a),few:u(v)}),_t(S,`--tone:${u(s)??""}`)}),sn("pointerdown",S,Se=>c={x:Se.clientX,turn:u(o)}),An("wheel",S,Se=>ke(o,u(o)+Se.deltaY*.06)),Z(n,S),Ct(w)}Ln(["pointerdown"]);/**
 * @license
 * Copyright 2010-2026 Three.js Authors
 * SPDX-License-Identifier: MIT
 */const jf="188",x1=0,Jd=1,M1=2,Rl=1,y1=2,ro=3,Ns=0,Kn=1,ni=2,fa=0,uo=1,Kd=2,$d=3,Qd=4,Am=5,Ss=100,S1=101,b1=102,w1=103,E1=104,Rm=200,Nu=201,T1=202,A1=203,ed=204,Cm=205,R1=206,C1=207,P1=208,L1=209,I1=210,N1=211,D1=212,U1=213,F1=214,Du=0,Uu=1,Fu=2,So=3,Ou=4,zu=5,ku=6,Bu=7,td=0,O1=1,z1=2,Lr=0,Pm=1,Lm=2,Im=3,nd=4,Nm=5,Dm=6,Um=7,Fm=300,os=301,Ds=302,Cl=303,Pl=304,Gu=1e3,Tr=1001,Hu=1002,ln=1003,Nc=1004,jd=1005,ii=1006,k1=1007,ba=1008,hi=1009,Om=1010,zm=1011,bo=1012,id=1013,fr=1014,bi=1015,dr=1016,rd=1017,sd=1018,wa=1020,km=35902,Bm=35899,Gm=1021,Hm=1022,tr=1023,Or=1026,wr=1027,ad=1028,od=1029,Us=1030,ld=1031,cd=1033,Ll=33776,Il=33777,Nl=33778,Dl=33779,Vu=35840,Wu=35841,Xu=35842,qu=35843,Yu=36196,Zu=37492,Ju=37496,Ku=37488,$u=37489,Jl=37490,Qu=37491,ju=37808,ef=37809,tf=37810,nf=37811,rf=37812,sf=37813,af=37814,of=37815,lf=37816,cf=37817,uf=37818,ff=37819,df=37820,hf=37821,pf=36492,mf=36494,vf=36495,_f=36283,gf=36284,Kl=36285,xf=36286,B1=3200,$l=0,G1=1,Jr="",ui="srgb",Ql="srgb-linear",jl="linear",kt="srgb",Dc=7680,H1=519,V1=512,W1=513,X1=514,Vm=515,q1=516,Y1=517,Wm=518,Xm=519,qm=35044,eh="300 es",Gi=2e3,wo=2001;function Z1(n){for(let e=n.length-1;e>=0;--e)if(n[e]>=65535)return!0;return!1}function ec(n){return document.createElementNS("http://www.w3.org/1999/xhtml",n)}function J1(){const n=ec("canvas");return n.style.display="block",n}const th={};function tc(...n){const e="THREE."+n.shift();console.log(e,...n)}function Ym(n){const e=n[0];if(typeof e=="string"&&e.startsWith("TSL:")){const t=n[1];t&&t.isStackTrace?n[0]+=" "+t.getLocation():n[1]='Stack trace not available. Enable "THREE.Node.captureStackTrace" to capture stack traces.'}return n}function vt(...n){n=Ym(n);const e="THREE."+n.shift();{const t=n[0];t&&t.isStackTrace?console.warn(t.getError(e)):console.warn(e,...n)}}function Dt(...n){n=Ym(n);const e="THREE."+n.shift();{const t=n[0];t&&t.isStackTrace?console.error(t.getError(e)):console.error(e,...n)}}function Ar(...n){const e=n.join(" ");e in th||(th[e]=!0,vt(...n))}function K1(n,e,t){return new Promise(function(i,r){function s(){switch(n.clientWaitSync(e,n.SYNC_FLUSH_COMMANDS_BIT,0)){case n.WAIT_FAILED:r();break;case n.TIMEOUT_EXPIRED:setTimeout(s,t);break;default:i()}}setTimeout(s,t)})}const $1={[Du]:Du,[Fu]:ku,[Ou]:Ou,[So]:zu,[Uu]:Uu,[ku]:Fu,[Bu]:Bu,[zu]:So};class Bs{addEventListener(e,t){this._listeners===void 0&&(this._listeners={});const i=this._listeners;i[e]===void 0&&(i[e]=[]),i[e].indexOf(t)===-1&&i[e].push(t)}hasEventListener(e,t){const i=this._listeners;return i===void 0?!1:i[e]!==void 0&&i[e].indexOf(t)!==-1}removeEventListener(e,t){const i=this._listeners;if(i===void 0)return;const r=i[e];if(r!==void 0){const s=r.indexOf(t);s!==-1&&r.splice(s,1)}}dispatchEvent(e){const t=this._listeners;if(t===void 0)return;const i=t[e.type];if(i!==void 0){e.target=this;const r=i.slice(0);for(let s=0,a=r.length;s<a;s++)r[s].call(this,e);e.target=null}}}const Dn=["00","01","02","03","04","05","06","07","08","09","0a","0b","0c","0d","0e","0f","10","11","12","13","14","15","16","17","18","19","1a","1b","1c","1d","1e","1f","20","21","22","23","24","25","26","27","28","29","2a","2b","2c","2d","2e","2f","30","31","32","33","34","35","36","37","38","39","3a","3b","3c","3d","3e","3f","40","41","42","43","44","45","46","47","48","49","4a","4b","4c","4d","4e","4f","50","51","52","53","54","55","56","57","58","59","5a","5b","5c","5d","5e","5f","60","61","62","63","64","65","66","67","68","69","6a","6b","6c","6d","6e","6f","70","71","72","73","74","75","76","77","78","79","7a","7b","7c","7d","7e","7f","80","81","82","83","84","85","86","87","88","89","8a","8b","8c","8d","8e","8f","90","91","92","93","94","95","96","97","98","99","9a","9b","9c","9d","9e","9f","a0","a1","a2","a3","a4","a5","a6","a7","a8","a9","aa","ab","ac","ad","ae","af","b0","b1","b2","b3","b4","b5","b6","b7","b8","b9","ba","bb","bc","bd","be","bf","c0","c1","c2","c3","c4","c5","c6","c7","c8","c9","ca","cb","cc","cd","ce","cf","d0","d1","d2","d3","d4","d5","d6","d7","d8","d9","da","db","dc","dd","de","df","e0","e1","e2","e3","e4","e5","e6","e7","e8","e9","ea","eb","ec","ed","ee","ef","f0","f1","f2","f3","f4","f5","f6","f7","f8","f9","fa","fb","fc","fd","fe","ff"],Uc=Math.PI/180,nc=180/Math.PI;function cs(){const n=Math.random()*4294967295|0,e=Math.random()*4294967295|0,t=Math.random()*4294967295|0,i=Math.random()*4294967295|0;return(Dn[n&255]+Dn[n>>8&255]+Dn[n>>16&255]+Dn[n>>24&255]+"-"+Dn[e&255]+Dn[e>>8&255]+"-"+Dn[e>>16&15|64]+Dn[e>>24&255]+"-"+Dn[t&63|128]+Dn[t>>8&255]+"-"+Dn[t>>16&255]+Dn[t>>24&255]+Dn[i&255]+Dn[i>>8&255]+Dn[i>>16&255]+Dn[i>>24&255]).toLowerCase()}function At(n,e,t){return Math.max(e,Math.min(t,n))}function Q1(n,e){return(n%e+e)%e}function Fc(n,e,t){return(1-t)*n+t*e}function Mf(n){return Math.pow(2,Math.floor(Math.log2(n)))}function vc(n){switch(n.constructor){case Uint32Array:return 4294967295;case Uint16Array:return 65535;case Uint8Array:case Uint8ClampedArray:return 255;case Int32Array:return 2147483647;case Int16Array:return 32767;case Int8Array:return 127;default:return}}function Zm(n,e){if(e.constructor===Float32Array||typeof Float16Array<"u"&&e.constructor===Float16Array)return n;const t=vc(e);if(t===void 0)throw new Error("THREE.MathUtils: Invalid component type.");return Math.max(n/t,-1)}function Jm(n,e){if(e.constructor===Float32Array||typeof Float16Array<"u"&&e.constructor===Float16Array)return n;const t=vc(e);if(t===void 0)throw new Error("THREE.MathUtils: Invalid component type.");return Math.round(n*t)}class Ye{static{this.prototype.isVector2=!0}constructor(e=0,t=0){this.x=e,this.y=t}get width(){return this.x}set width(e){this.x=e}get height(){return this.y}set height(e){this.y=e}set(e,t){return this.x=e,this.y=t,this}setScalar(e){return this.x=e,this.y=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;default:throw new Error("THREE.Vector2: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;default:throw new Error("THREE.Vector2: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y)}copy(e){return this.x=e.x,this.y=e.y,this}add(e){return this.x+=e.x,this.y+=e.y,this}addScalar(e){return this.x+=e,this.y+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this}subScalar(e){return this.x-=e,this.y-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this}multiply(e){return this.x*=e.x,this.y*=e.y,this}multiplyScalar(e){return this.x*=e,this.y*=e,this}divide(e){return this.x/=e.x,this.y/=e.y,this}divideScalar(e){return this.multiplyScalar(1/e)}applyMatrix3(e){const t=this.x,i=this.y,r=e.elements;return this.x=r[0]*t+r[3]*i+r[6],this.y=r[1]*t+r[4]*i+r[7],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this}clamp(e,t){return this.x=At(this.x,e.x,t.x),this.y=At(this.y,e.y,t.y),this}clampScalar(e,t){return this.x=At(this.x,e,t),this.y=At(this.y,e,t),this}clampLength(e,t){const i=this.length();return this.divideScalar(i||1).multiplyScalar(At(i,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this}negate(){return this.x=-this.x,this.y=-this.y,this}dot(e){return this.x*e.x+this.y*e.y}cross(e){return this.x*e.y-this.y*e.x}lengthSq(){return this.x*this.x+this.y*this.y}length(){return Math.sqrt(this.x*this.x+this.y*this.y)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)}normalize(){return this.divideScalar(this.length()||1)}angle(){return Math.atan2(-this.y,-this.x)+Math.PI}angleTo(e){const t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;const i=this.dot(e)/t;return Math.acos(At(i,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){const t=this.x-e.x,i=this.y-e.y;return t*t+i*i}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this}lerpVectors(e,t,i){return this.x=e.x+(t.x-e.x)*i,this.y=e.y+(t.y-e.y)*i,this}equals(e){return e.x===this.x&&e.y===this.y}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this}rotateAround(e,t){const i=Math.cos(t),r=Math.sin(t),s=this.x-e.x,a=this.y-e.y;return this.x=s*i-a*r+e.x,this.y=s*r+a*i+e.y,this}random(){return this.x=Math.random(),this.y=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y}}class ls{constructor(e=0,t=0,i=0,r=1){this.isQuaternion=!0,this._x=e,this._y=t,this._z=i,this._w=r}static slerpFlat(e,t,i,r,s,a,o){let l=i[r+0],c=i[r+1],f=i[r+2],d=i[r+3],h=s[a+0],p=s[a+1],v=s[a+2],x=s[a+3];if(d!==x||l!==h||c!==p||f!==v){let m=l*h+c*p+f*v+d*x;m<0&&(h=-h,p=-p,v=-v,x=-x,m=-m);let _=1-o;if(m<.9995){const y=Math.acos(m),w=Math.sin(y);_=Math.sin(_*y)/w,o=Math.sin(o*y)/w,l=l*_+h*o,c=c*_+p*o,f=f*_+v*o,d=d*_+x*o}else{l=l*_+h*o,c=c*_+p*o,f=f*_+v*o,d=d*_+x*o;const y=1/Math.sqrt(l*l+c*c+f*f+d*d);l*=y,c*=y,f*=y,d*=y}}e[t]=l,e[t+1]=c,e[t+2]=f,e[t+3]=d}static multiplyQuaternionsFlat(e,t,i,r,s,a){const o=i[r],l=i[r+1],c=i[r+2],f=i[r+3],d=s[a],h=s[a+1],p=s[a+2],v=s[a+3];return e[t]=o*v+f*d+l*p-c*h,e[t+1]=l*v+f*h+c*d-o*p,e[t+2]=c*v+f*p+o*h-l*d,e[t+3]=f*v-o*d-l*h-c*p,e}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get w(){return this._w}set w(e){this._w=e,this._onChangeCallback()}set(e,t,i,r){return this._x=e,this._y=t,this._z=i,this._w=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._w)}copy(e){return this._x=e.x,this._y=e.y,this._z=e.z,this._w=e.w,this._onChangeCallback(),this}setFromEuler(e,t=!0){const i=e._x,r=e._y,s=e._z,a=e._order,o=Math.cos,l=Math.sin,c=o(i/2),f=o(r/2),d=o(s/2),h=l(i/2),p=l(r/2),v=l(s/2);switch(a){case"XYZ":this._x=h*f*d+c*p*v,this._y=c*p*d-h*f*v,this._z=c*f*v+h*p*d,this._w=c*f*d-h*p*v;break;case"YXZ":this._x=h*f*d+c*p*v,this._y=c*p*d-h*f*v,this._z=c*f*v-h*p*d,this._w=c*f*d+h*p*v;break;case"ZXY":this._x=h*f*d-c*p*v,this._y=c*p*d+h*f*v,this._z=c*f*v+h*p*d,this._w=c*f*d-h*p*v;break;case"ZYX":this._x=h*f*d-c*p*v,this._y=c*p*d+h*f*v,this._z=c*f*v-h*p*d,this._w=c*f*d+h*p*v;break;case"YZX":this._x=h*f*d+c*p*v,this._y=c*p*d+h*f*v,this._z=c*f*v-h*p*d,this._w=c*f*d-h*p*v;break;case"XZY":this._x=h*f*d-c*p*v,this._y=c*p*d-h*f*v,this._z=c*f*v+h*p*d,this._w=c*f*d+h*p*v;break;default:vt("Quaternion: .setFromEuler() encountered an unknown order: "+a)}return t===!0&&this._onChangeCallback(),this}setFromAxisAngle(e,t){const i=t/2,r=Math.sin(i);return this._x=e.x*r,this._y=e.y*r,this._z=e.z*r,this._w=Math.cos(i),this._onChangeCallback(),this}setFromRotationMatrix(e){const t=e.elements,i=t[0],r=t[4],s=t[8],a=t[1],o=t[5],l=t[9],c=t[2],f=t[6],d=t[10],h=i+o+d;if(h>0){const p=.5/Math.sqrt(h+1);this._w=.25/p,this._x=(f-l)*p,this._y=(s-c)*p,this._z=(a-r)*p}else if(i>o&&i>d){const p=2*Math.sqrt(1+i-o-d);this._w=(f-l)/p,this._x=.25*p,this._y=(r+a)/p,this._z=(s+c)/p}else if(o>d){const p=2*Math.sqrt(1+o-i-d);this._w=(s-c)/p,this._x=(r+a)/p,this._y=.25*p,this._z=(l+f)/p}else{const p=2*Math.sqrt(1+d-i-o);this._w=(a-r)/p,this._x=(s+c)/p,this._y=(l+f)/p,this._z=.25*p}return this._onChangeCallback(),this}setFromUnitVectors(e,t){let i=e.dot(t)+1;return i<1e-8?(i=0,Math.abs(e.x)>Math.abs(e.z)?(this._x=-e.y,this._y=e.x,this._z=0,this._w=i):(this._x=0,this._y=-e.z,this._z=e.y,this._w=i)):(this._x=e.y*t.z-e.z*t.y,this._y=e.z*t.x-e.x*t.z,this._z=e.x*t.y-e.y*t.x,this._w=i),this.normalize()}angleTo(e){return 2*Math.acos(Math.abs(At(this.dot(e),-1,1)))}rotateTowards(e,t){const i=this.angleTo(e);if(i===0)return this;const r=Math.min(1,t/i);return this.slerp(e,r),this}identity(){return this.set(0,0,0,1)}invert(){return this.conjugate()}conjugate(){return this._x*=-1,this._y*=-1,this._z*=-1,this._onChangeCallback(),this}dot(e){return this._x*e._x+this._y*e._y+this._z*e._z+this._w*e._w}lengthSq(){return this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w}length(){return Math.sqrt(this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w)}normalize(){let e=this.length();return e===0?(this._x=0,this._y=0,this._z=0,this._w=1):(e=1/e,this._x=this._x*e,this._y=this._y*e,this._z=this._z*e,this._w=this._w*e),this._onChangeCallback(),this}multiply(e){return this.multiplyQuaternions(this,e)}premultiply(e){return this.multiplyQuaternions(e,this)}multiplyQuaternions(e,t){const i=e._x,r=e._y,s=e._z,a=e._w,o=t._x,l=t._y,c=t._z,f=t._w;return this._x=i*f+a*o+r*c-s*l,this._y=r*f+a*l+s*o-i*c,this._z=s*f+a*c+i*l-r*o,this._w=a*f-i*o-r*l-s*c,this._onChangeCallback(),this}slerp(e,t){let i=e._x,r=e._y,s=e._z,a=e._w,o=this.dot(e);o<0&&(i=-i,r=-r,s=-s,a=-a,o=-o);let l=1-t;if(o<.9995){const c=Math.acos(o),f=Math.sin(c);l=Math.sin(l*c)/f,t=Math.sin(t*c)/f,this._x=this._x*l+i*t,this._y=this._y*l+r*t,this._z=this._z*l+s*t,this._w=this._w*l+a*t,this._onChangeCallback()}else this._x=this._x*l+i*t,this._y=this._y*l+r*t,this._z=this._z*l+s*t,this._w=this._w*l+a*t,this.normalize();return this}slerpQuaternions(e,t,i){return this.copy(e).slerp(t,i)}random(){const e=2*Math.PI*Math.random(),t=2*Math.PI*Math.random(),i=Math.random(),r=Math.sqrt(1-i),s=Math.sqrt(i);return this.set(r*Math.sin(e),r*Math.cos(e),s*Math.sin(t),s*Math.cos(t))}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._w===this._w}fromArray(e,t=0){return this._x=e[t],this._y=e[t+1],this._z=e[t+2],this._w=e[t+3],this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._w,e}fromBufferAttribute(e,t){return this._x=e.getX(t),this._y=e.getY(t),this._z=e.getZ(t),this._w=e.getW(t),this._onChangeCallback(),this}toJSON(){return this.toArray()}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._w}}class te{static{this.prototype.isVector3=!0}constructor(e=0,t=0,i=0){this.x=e,this.y=t,this.z=i}set(e,t,i){return i===void 0&&(i=this.z),this.x=e,this.y=t,this.z=i,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;default:throw new Error("THREE.Vector3: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;default:throw new Error("THREE.Vector3: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this}multiplyVectors(e,t){return this.x=e.x*t.x,this.y=e.y*t.y,this.z=e.z*t.z,this}applyEuler(e){return this.applyQuaternion(nh.setFromEuler(e))}applyAxisAngle(e,t){return this.applyQuaternion(nh.setFromAxisAngle(e,t))}applyMatrix3(e){const t=this.x,i=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[3]*i+s[6]*r,this.y=s[1]*t+s[4]*i+s[7]*r,this.z=s[2]*t+s[5]*i+s[8]*r,this}applyNormalMatrix(e){return this.applyMatrix3(e).normalize()}applyMatrix4(e){const t=this.x,i=this.y,r=this.z,s=e.elements,a=1/(s[3]*t+s[7]*i+s[11]*r+s[15]);return this.x=(s[0]*t+s[4]*i+s[8]*r+s[12])*a,this.y=(s[1]*t+s[5]*i+s[9]*r+s[13])*a,this.z=(s[2]*t+s[6]*i+s[10]*r+s[14])*a,this}applyQuaternion(e){const t=this.x,i=this.y,r=this.z,s=e.x,a=e.y,o=e.z,l=e.w,c=2*(a*r-o*i),f=2*(o*t-s*r),d=2*(s*i-a*t);return this.x=t+l*c+a*d-o*f,this.y=i+l*f+o*c-s*d,this.z=r+l*d+s*f-a*c,this}project(e){return this.applyMatrix4(e.matrixWorldInverse).applyMatrix4(e.projectionMatrix)}unproject(e){return this.applyMatrix4(e.projectionMatrixInverse).applyMatrix4(e.matrixWorld)}transformDirection(e){const t=this.x,i=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[4]*i+s[8]*r,this.y=s[1]*t+s[5]*i+s[9]*r,this.z=s[2]*t+s[6]*i+s[10]*r,this.normalize()}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this}divideScalar(e){return this.multiplyScalar(1/e)}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this}clamp(e,t){return this.x=At(this.x,e.x,t.x),this.y=At(this.y,e.y,t.y),this.z=At(this.z,e.z,t.z),this}clampScalar(e,t){return this.x=At(this.x,e,t),this.y=At(this.y,e,t),this.z=At(this.z,e,t),this}clampLength(e,t){const i=this.length();return this.divideScalar(i||1).multiplyScalar(At(i,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this}lerpVectors(e,t,i){return this.x=e.x+(t.x-e.x)*i,this.y=e.y+(t.y-e.y)*i,this.z=e.z+(t.z-e.z)*i,this}cross(e){return this.crossVectors(this,e)}crossVectors(e,t){const i=e.x,r=e.y,s=e.z,a=t.x,o=t.y,l=t.z;return this.x=r*l-s*o,this.y=s*a-i*l,this.z=i*o-r*a,this}projectOnVector(e){const t=e.lengthSq();if(t===0)return this.set(0,0,0);const i=e.dot(this)/t;return this.copy(e).multiplyScalar(i)}projectOnPlane(e){return Oc.copy(this).projectOnVector(e),this.sub(Oc)}reflect(e){return this.sub(Oc.copy(e).multiplyScalar(2*this.dot(e)))}angleTo(e){const t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;const i=this.dot(e)/t;return Math.acos(At(i,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){const t=this.x-e.x,i=this.y-e.y,r=this.z-e.z;return t*t+i*i+r*r}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)+Math.abs(this.z-e.z)}setFromSpherical(e){return this.setFromSphericalCoords(e.radius,e.phi,e.theta)}setFromSphericalCoords(e,t,i){const r=Math.sin(t)*e;return this.x=r*Math.sin(i),this.y=Math.cos(t)*e,this.z=r*Math.cos(i),this}setFromCylindrical(e){return this.setFromCylindricalCoords(e.radius,e.theta,e.y)}setFromCylindricalCoords(e,t,i){return this.x=e*Math.sin(t),this.y=i,this.z=e*Math.cos(t),this}setFromMatrixPosition(e){const t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this}setFromMatrixScale(e){const t=this.setFromMatrixColumn(e,0).length(),i=this.setFromMatrixColumn(e,1).length(),r=this.setFromMatrixColumn(e,2).length();return this.x=t,this.y=i,this.z=r,this}setFromMatrixColumn(e,t){return this.fromArray(e.elements,t*4)}setFromMatrix3Column(e,t){return this.fromArray(e.elements,t*3)}setFromEuler(e){return this.x=e._x,this.y=e._y,this.z=e._z,this}setFromColor(e){return this.x=e.r,this.y=e.g,this.z=e.b,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this}randomDirection(){const e=Math.random()*Math.PI*2,t=Math.random()*2-1,i=Math.sqrt(1-t*t);return this.x=i*Math.cos(e),this.y=t,this.z=i*Math.sin(e),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z}}const Oc=new te,nh=new ls;class gt{static{this.prototype.isMatrix3=!0}constructor(e,t,i,r,s,a,o,l,c){this.elements=[1,0,0,0,1,0,0,0,1],e!==void 0&&this.set(e,t,i,r,s,a,o,l,c)}set(e,t,i,r,s,a,o,l,c){const f=this.elements;return f[0]=e,f[1]=r,f[2]=o,f[3]=t,f[4]=s,f[5]=l,f[6]=i,f[7]=a,f[8]=c,this}identity(){return this.set(1,0,0,0,1,0,0,0,1),this}copy(e){const t=this.elements,i=e.elements;return t[0]=i[0],t[1]=i[1],t[2]=i[2],t[3]=i[3],t[4]=i[4],t[5]=i[5],t[6]=i[6],t[7]=i[7],t[8]=i[8],this}extractBasis(e,t,i){return e.setFromMatrix3Column(this,0),t.setFromMatrix3Column(this,1),i.setFromMatrix3Column(this,2),this}setFromMatrix4(e){const t=e.elements;return this.set(t[0],t[4],t[8],t[1],t[5],t[9],t[2],t[6],t[10]),this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){const i=e.elements,r=t.elements,s=this.elements,a=i[0],o=i[3],l=i[6],c=i[1],f=i[4],d=i[7],h=i[2],p=i[5],v=i[8],x=r[0],m=r[3],_=r[6],y=r[1],w=r[4],S=r[7],A=r[2],T=r[5],g=r[8];return s[0]=a*x+o*y+l*A,s[3]=a*m+o*w+l*T,s[6]=a*_+o*S+l*g,s[1]=c*x+f*y+d*A,s[4]=c*m+f*w+d*T,s[7]=c*_+f*S+d*g,s[2]=h*x+p*y+v*A,s[5]=h*m+p*w+v*T,s[8]=h*_+p*S+v*g,this}multiplyScalar(e){const t=this.elements;return t[0]*=e,t[3]*=e,t[6]*=e,t[1]*=e,t[4]*=e,t[7]*=e,t[2]*=e,t[5]*=e,t[8]*=e,this}determinant(){const e=this.elements,t=e[0],i=e[1],r=e[2],s=e[3],a=e[4],o=e[5],l=e[6],c=e[7],f=e[8];return t*a*f-t*o*c-i*s*f+i*o*l+r*s*c-r*a*l}invert(){const e=this.elements,t=e[0],i=e[1],r=e[2],s=e[3],a=e[4],o=e[5],l=e[6],c=e[7],f=e[8],d=f*a-o*c,h=o*l-f*s,p=c*s-a*l,v=t*d+i*h+r*p;if(v===0)return this.set(0,0,0,0,0,0,0,0,0);const x=1/v;return e[0]=d*x,e[1]=(r*c-f*i)*x,e[2]=(o*i-r*a)*x,e[3]=h*x,e[4]=(f*t-r*l)*x,e[5]=(r*s-o*t)*x,e[6]=p*x,e[7]=(i*l-c*t)*x,e[8]=(a*t-i*s)*x,this}transpose(){let e;const t=this.elements;return e=t[1],t[1]=t[3],t[3]=e,e=t[2],t[2]=t[6],t[6]=e,e=t[5],t[5]=t[7],t[7]=e,this}getNormalMatrix(e){return this.setFromMatrix4(e).invert().transpose()}transposeIntoArray(e){const t=this.elements;return e[0]=t[0],e[1]=t[3],e[2]=t[6],e[3]=t[1],e[4]=t[4],e[5]=t[7],e[6]=t[2],e[7]=t[5],e[8]=t[8],this}setUvTransform(e,t,i,r,s,a,o){const l=Math.cos(s),c=Math.sin(s);return this.set(i*l,i*c,-i*(l*a+c*o)+a+e,-r*c,r*l,-r*(-c*a+l*o)+o+t,0,0,1),this}scale(e,t){return Ar("Matrix3: .scale() is deprecated. Use .makeScale() instead."),this.premultiply(zc.makeScale(e,t)),this}rotate(e){return Ar("Matrix3: .rotate() is deprecated. Use .makeRotation() instead."),this.premultiply(zc.makeRotation(-e)),this}translate(e,t){return Ar("Matrix3: .translate() is deprecated. Use .makeTranslation() instead."),this.premultiply(zc.makeTranslation(e,t)),this}makeTranslation(e,t){return e.isVector2?this.set(1,0,e.x,0,1,e.y,0,0,1):this.set(1,0,e,0,1,t,0,0,1),this}makeRotation(e){const t=Math.cos(e),i=Math.sin(e);return this.set(t,-i,0,i,t,0,0,0,1),this}makeScale(e,t){return this.set(e,0,0,0,t,0,0,0,1),this}equals(e){const t=this.elements,i=e.elements;for(let r=0;r<9;r++)if(t[r]!==i[r])return!1;return!0}fromArray(e,t=0){for(let i=0;i<9;i++)this.elements[i]=e[i+t];return this}toArray(e=[],t=0){const i=this.elements;return e[t]=i[0],e[t+1]=i[1],e[t+2]=i[2],e[t+3]=i[3],e[t+4]=i[4],e[t+5]=i[5],e[t+6]=i[6],e[t+7]=i[7],e[t+8]=i[8],e}clone(){return new this.constructor().fromArray(this.elements)}}const zc=new gt,ih=new gt().set(.4123908,.3575843,.1804808,.212639,.7151687,.0721923,.0193308,.1191948,.9505322),rh=new gt().set(3.2409699,-1.5373832,-.4986108,-.9692436,1.8759675,.0415551,.0556301,-.203977,1.0569715);function j1(){const n={enabled:!0,workingColorSpace:Ql,spaces:{},convert:function(r,s,a){return this.enabled===!1||s===a||!s||!a||(this.spaces[s].transfer===kt&&(r.r=Ir(r.r),r.g=Ir(r.g),r.b=Ir(r.b)),this.spaces[s].primaries!==this.spaces[a].primaries&&(r.applyMatrix3(this.spaces[s].toXYZ),r.applyMatrix3(this.spaces[a].fromXYZ)),this.spaces[a].transfer===kt&&(r.r=da(r.r),r.g=da(r.g),r.b=da(r.b))),r},workingToColorSpace:function(r,s){return this.convert(r,this.workingColorSpace,s)},colorSpaceToWorking:function(r,s){return this.convert(r,s,this.workingColorSpace)},getPrimaries:function(r){return this.spaces[r].primaries},getTransfer:function(r){return r===Jr?jl:this.spaces[r].transfer},getToneMappingMode:function(r){return this.spaces[r].outputColorSpaceConfig.toneMappingMode||"standard"},getLuminanceCoefficients:function(r,s=this.workingColorSpace){return r.fromArray(this.spaces[s].luminanceCoefficients)},define:function(r){Object.assign(this.spaces,r)},_getMatrix:function(r,s,a){return r.copy(this.spaces[a].fromXYZ).multiply(this.spaces[s].toXYZ)},_getDrawingBufferColorSpace:function(r){return this.spaces[r].outputColorSpaceConfig.drawingBufferColorSpace},_getUnpackColorSpace:function(r=this.workingColorSpace){return this.spaces[r].workingColorSpaceConfig.unpackColorSpace}},e=[.64,.33,.3,.6,.15,.06],t=[.2126,.7152,.0722],i=[.3127,.329];return n.define({[Ql]:{primaries:e,whitePoint:i,transfer:jl,toXYZ:ih,fromXYZ:rh,luminanceCoefficients:t,workingColorSpaceConfig:{unpackColorSpace:ui},outputColorSpaceConfig:{drawingBufferColorSpace:ui}},[ui]:{primaries:e,whitePoint:i,transfer:kt,toXYZ:ih,fromXYZ:rh,luminanceCoefficients:t,outputColorSpaceConfig:{drawingBufferColorSpace:ui}}}),n}const Lt=j1();function Ir(n){return n<.04045?n*.0773993808:Math.pow(n*.9478672986+.0521327014,2.4)}function da(n){return n<.0031308?n*12.92:1.055*Math.pow(n,.41666)-.055}let Hs;class eM{static getDataURL(e,t="image/png"){if(/^data:/i.test(e.src)||typeof HTMLCanvasElement>"u")return e.src;let i;if(e instanceof HTMLCanvasElement)i=e;else{Hs===void 0&&(Hs=ec("canvas")),Hs.width=e.width,Hs.height=e.height;const r=Hs.getContext("2d");e instanceof ImageData?r.putImageData(e,0,0):r.drawImage(e,0,0,e.width,e.height),i=Hs}return i.toDataURL(t)}static sRGBToLinear(e){if(typeof HTMLImageElement<"u"&&e instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&e instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&e instanceof ImageBitmap){const t=ec("canvas");t.width=e.width,t.height=e.height;const i=t.getContext("2d");i.drawImage(e,0,0,e.width,e.height);const r=i.getImageData(0,0,e.width,e.height),s=r.data;for(let a=0;a<s.length;a++)s[a]=Ir(s[a]/255)*255;return i.putImageData(r,0,0),t}else if(e.data){const t=e.data.slice(0);for(let i=0;i<t.length;i++)t instanceof Uint8Array||t instanceof Uint8ClampedArray?t[i]=Math.floor(Ir(t[i]/255)*255):t[i]=Ir(t[i]);return{data:t,width:e.width,height:e.height}}else return vt("ImageUtils.sRGBToLinear(): Unsupported image type. No color space conversion applied."),e}}let tM=0;class ud{constructor(e=null){this.isTextureSource=!0,Object.defineProperty(this,"id",{value:tM++}),this.uuid=cs(),this.data=e,this.dataReady=!0,this.version=0}getSize(e){const t=this.data;return typeof HTMLVideoElement<"u"&&t instanceof HTMLVideoElement?e.set(t.videoWidth,t.videoHeight,0):typeof VideoFrame<"u"&&t instanceof VideoFrame?e.set(t.displayWidth,t.displayHeight,0):t!==null?e.set(t.width||0,t.height||0,t.depth||0):e.set(0,0,0),e}set needsUpdate(e){e===!0&&this.version++}toJSON(e){const t=e===void 0||typeof e=="string";if(!t&&e.images[this.uuid]!==void 0)return e.images[this.uuid];const i={uuid:this.uuid,url:""},r=this.data;if(r!==null){let s;if(Array.isArray(r)){s=[];for(let a=0,o=r.length;a<o;a++)r[a].isDataTexture?s.push(kc(r[a].image)):s.push(kc(r[a]))}else s=kc(r);i.url=s}return t||(e.images[this.uuid]=i),i}}function kc(n){return typeof HTMLImageElement<"u"&&n instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&n instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&n instanceof ImageBitmap?eM.getDataURL(n):n.data?{data:Array.from(n.data),width:n.width,height:n.height,type:n.data.constructor.name}:(vt("Texture: Unable to serialize Texture."),{})}let nM=0;const Bc=new te;class kn extends Bs{constructor(e=kn.DEFAULT_IMAGE,t=kn.DEFAULT_MAPPING,i=Tr,r=Tr,s=ii,a=ba,o=tr,l=hi,c=kn.DEFAULT_ANISOTROPY,f=Jr){super(),this.isTexture=!0,Object.defineProperty(this,"id",{value:nM++}),this.uuid=cs(),this.name="",this.source=new ud(e),this.mipmaps=[],this.mapping=t,this.channel=0,this.wrapS=i,this.wrapT=r,this.magFilter=s,this.minFilter=a,this.anisotropy=c,this.format=o,this.internalFormat=null,this.type=l,this.offset=new Ye(0,0),this.repeat=new Ye(1,1),this.center=new Ye(0,0),this.rotation=0,this.matrixAutoUpdate=!0,this.matrix=new gt,this.generateMipmaps=!0,this.mipmapsAutoUpdate=!0,this.premultiplyAlpha=!1,this.flipY=!0,this.unpackAlignment=4,this.colorSpace=f,this.userData={},this.updateRanges=[],this.version=0,this.onUpdate=null,this.renderTarget=null,this.isRenderTargetTexture=!1,this.isArrayTexture=!!(e&&e.depth&&e.depth>1),this.pmremVersion=0,this.isPMREMTexture=!1,this.normalized=!1}get width(){return this.source.getSize(Bc).x}get height(){return this.source.getSize(Bc).y}get depth(){return this.source.getSize(Bc).z}get image(){return this.source.data}set image(e){this.source.data=e}updateMatrix(){this.matrix.setUvTransform(this.offset.x,this.offset.y,this.repeat.x,this.repeat.y,this.rotation,this.center.x,this.center.y)}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}clone(){return new this.constructor().copy(this)}copy(e){return this.name=e.name,this.source=e.source,this.mipmaps=e.mipmaps.slice(0),this.mapping=e.mapping,this.channel=e.channel,this.wrapS=e.wrapS,this.wrapT=e.wrapT,this.magFilter=e.magFilter,this.minFilter=e.minFilter,this.anisotropy=e.anisotropy,this.format=e.format,this.internalFormat=e.internalFormat,this.type=e.type,this.normalized=e.normalized,this.offset.copy(e.offset),this.repeat.copy(e.repeat),this.center.copy(e.center),this.rotation=e.rotation,this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrix.copy(e.matrix),this.generateMipmaps=e.generateMipmaps,this.mipmapsAutoUpdate=e.mipmapsAutoUpdate,this.premultiplyAlpha=e.premultiplyAlpha,this.flipY=e.flipY,this.unpackAlignment=e.unpackAlignment,this.colorSpace=e.colorSpace,this.renderTarget=e.renderTarget,this.isRenderTargetTexture=e.isRenderTargetTexture,this.isPMREMTexture=e.isPMREMTexture,this.isArrayTexture=e.isArrayTexture,this.userData=JSON.parse(JSON.stringify(e.userData)),this.needsUpdate=!0,this}setValues(e){for(const t in e){const i=e[t];if(i===void 0){vt(`Texture.setValues(): parameter '${t}' has value of undefined.`);continue}const r=this[t];if(r===void 0){vt(`Texture.setValues(): property '${t}' does not exist.`);continue}r&&i&&r.isVector2&&i.isVector2||r&&i&&r.isVector3&&i.isVector3||r&&i&&r.isMatrix3&&i.isMatrix3?r.copy(i):this[t]=i}}toJSON(e){const t=e===void 0||typeof e=="string";if(!t&&e.textures[this.uuid]!==void 0)return e.textures[this.uuid];const i={metadata:{version:4.7,type:"Texture",generator:"Texture.toJSON"},uuid:this.uuid,name:this.name,image:this.source.toJSON(e).uuid,mapping:this.mapping,channel:this.channel,repeat:[this.repeat.x,this.repeat.y],offset:[this.offset.x,this.offset.y],center:[this.center.x,this.center.y],rotation:this.rotation,wrap:[this.wrapS,this.wrapT],format:this.format,internalFormat:this.internalFormat,type:this.type,normalized:this.normalized,colorSpace:this.colorSpace,minFilter:this.minFilter,magFilter:this.magFilter,anisotropy:this.anisotropy,flipY:this.flipY,generateMipmaps:this.generateMipmaps,mipmapsAutoUpdate:this.mipmapsAutoUpdate,premultiplyAlpha:this.premultiplyAlpha,unpackAlignment:this.unpackAlignment};return Object.keys(this.userData).length>0&&(i.userData=this.userData),t||(e.textures[this.uuid]=i),i}dispose(){this.dispatchEvent({type:"dispose"})}transformUv(e){if(this.mapping!==Fm)return e;if(e.applyMatrix3(this.matrix),e.x<0||e.x>1)switch(this.wrapS){case Gu:e.x=e.x-Math.floor(e.x);break;case Tr:e.x=e.x<0?0:1;break;case Hu:Math.abs(Math.floor(e.x)%2)===1?e.x=Math.ceil(e.x)-e.x:e.x=e.x-Math.floor(e.x);break}if(e.y<0||e.y>1)switch(this.wrapT){case Gu:e.y=e.y-Math.floor(e.y);break;case Tr:e.y=e.y<0?0:1;break;case Hu:Math.abs(Math.floor(e.y)%2)===1?e.y=Math.ceil(e.y)-e.y:e.y=e.y-Math.floor(e.y);break}return this.flipY&&(e.y=1-e.y),e}set needsUpdate(e){e===!0&&(this.version++,this.source.needsUpdate=!0)}set needsPMREMUpdate(e){e===!0&&this.pmremVersion++}}kn.DEFAULT_IMAGE=null;kn.DEFAULT_MAPPING=Fm;kn.DEFAULT_ANISOTROPY=1;class tn{static{this.prototype.isVector4=!0}constructor(e=0,t=0,i=0,r=1){this.x=e,this.y=t,this.z=i,this.w=r}get width(){return this.z}set width(e){this.z=e}get height(){return this.w}set height(e){this.w=e}set(e,t,i,r){return this.x=e,this.y=t,this.z=i,this.w=r,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this.w=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setW(e){return this.w=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;case 3:this.w=t;break;default:throw new Error("THREE.Vector4: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;case 3:return this.w;default:throw new Error("THREE.Vector4: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z,this.w)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this.w=e.w!==void 0?e.w:1,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this.w+=e.w,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this.w+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this.w=e.w+t.w,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this.w+=e.w*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this.w-=e.w,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this.w-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this.w=e.w-t.w,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this.w*=e.w,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this.w*=e,this}applyMatrix4(e){const t=this.x,i=this.y,r=this.z,s=this.w,a=e.elements;return this.x=a[0]*t+a[4]*i+a[8]*r+a[12]*s,this.y=a[1]*t+a[5]*i+a[9]*r+a[13]*s,this.z=a[2]*t+a[6]*i+a[10]*r+a[14]*s,this.w=a[3]*t+a[7]*i+a[11]*r+a[15]*s,this}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this.w/=e.w,this}divideScalar(e){return this.multiplyScalar(1/e)}setAxisAngleFromQuaternion(e){const t=At(e.w,-1,1);this.w=2*Math.acos(t);const i=Math.sqrt(1-t*t);return i<1e-4?(this.x=1,this.y=0,this.z=0):(this.x=e.x/i,this.y=e.y/i,this.z=e.z/i),this}setAxisAngleFromRotationMatrix(e){let t,i,r,s;const l=e.elements,c=l[0],f=l[4],d=l[8],h=l[1],p=l[5],v=l[9],x=l[2],m=l[6],_=l[10];if(Math.abs(f-h)<.01&&Math.abs(d-x)<.01&&Math.abs(v-m)<.01){if(Math.abs(f+h)<.1&&Math.abs(d+x)<.1&&Math.abs(v+m)<.1&&Math.abs(c+p+_-3)<.1)return this.set(1,0,0,0),this;t=Math.PI;const w=(c+1)/2,S=(p+1)/2,A=(_+1)/2,T=(f+h)/4,g=(d+x)/4,E=(v+m)/4;return w>S&&w>A?w<.01?(i=0,r=.707106781,s=.707106781):(i=Math.sqrt(w),r=T/i,s=g/i):S>A?S<.01?(i=.707106781,r=0,s=.707106781):(r=Math.sqrt(S),i=T/r,s=E/r):A<.01?(i=.707106781,r=.707106781,s=0):(s=Math.sqrt(A),i=g/s,r=E/s),this.set(i,r,s,t),this}let y=Math.sqrt((m-v)*(m-v)+(d-x)*(d-x)+(h-f)*(h-f));return Math.abs(y)<.001&&(y=1),this.x=(m-v)/y,this.y=(d-x)/y,this.z=(h-f)/y,this.w=Math.acos((c+p+_-1)/2),this}setFromMatrixPosition(e){const t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this.w=t[15],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this.w=Math.min(this.w,e.w),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this.w=Math.max(this.w,e.w),this}clamp(e,t){return this.x=At(this.x,e.x,t.x),this.y=At(this.y,e.y,t.y),this.z=At(this.z,e.z,t.z),this.w=At(this.w,e.w,t.w),this}clampScalar(e,t){return this.x=At(this.x,e,t),this.y=At(this.y,e,t),this.z=At(this.z,e,t),this.w=At(this.w,e,t),this}clampLength(e,t){const i=this.length();return this.divideScalar(i||1).multiplyScalar(At(i,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this.w=Math.floor(this.w),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this.w=Math.ceil(this.w),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this.w=Math.round(this.w),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this.w=Math.trunc(this.w),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this.w=-this.w,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z+this.w*e.w}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)+Math.abs(this.w)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this.w+=(e.w-this.w)*t,this}lerpVectors(e,t,i){return this.x=e.x+(t.x-e.x)*i,this.y=e.y+(t.y-e.y)*i,this.z=e.z+(t.z-e.z)*i,this.w=e.w+(t.w-e.w)*i,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z&&e.w===this.w}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this.w=e[t+3],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e[t+3]=this.w,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this.w=e.getW(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this.w=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z,yield this.w}}class iM extends Bs{constructor(e=1,t=1,i={}){super(),i=Object.assign({generateMipmaps:!1,internalFormat:null,minFilter:ii,depthBuffer:!0,stencilBuffer:!1,resolveColorBuffer:!0,resolveDepthBuffer:!0,resolveStencilBuffer:!0,storeMultisampledColorBuffer:!0,storeMultisampledDepthBuffer:!0,storeMultisampledStencilBuffer:!0,depthTexture:null,samples:0,count:1,depth:1,multiview:!1,useArrayDepthTexture:!1},i),this.isRenderTarget=!0,this.width=e,this.height=t,this.depth=i.depth,this.scissor=new tn(0,0,e,t),this.scissorTest=!1,this.viewport=new tn(0,0,e,t),this.textures=[];const r=i.count;for(let s=0;s<r;s++)this.textures[s]=new kn({width:e,height:t,depth:i.depth}),this.textures[s].isRenderTargetTexture=!0,this.textures[s].renderTarget=this;this._setTextureOptions(i),this.depthBuffer=i.depthBuffer,this.stencilBuffer=i.stencilBuffer,this.resolveColorBuffer=i.resolveColorBuffer,this.resolveDepthBuffer=i.resolveDepthBuffer,this.resolveStencilBuffer=i.resolveStencilBuffer,this.storeMultisampledColorBuffer=i.storeMultisampledColorBuffer,this.storeMultisampledDepthBuffer=i.storeMultisampledDepthBuffer,this.storeMultisampledStencilBuffer=i.storeMultisampledStencilBuffer,this._depthTexture=null,this.depthTexture=i.depthTexture,this.samples=i.samples,this.multiview=i.multiview,this.useArrayDepthTexture=i.useArrayDepthTexture}_setTextureOptions(e={}){const t={minFilter:ii,generateMipmaps:!1,flipY:!1,internalFormat:null};e.mapping!==void 0&&(t.mapping=e.mapping),e.wrapS!==void 0&&(t.wrapS=e.wrapS),e.wrapT!==void 0&&(t.wrapT=e.wrapT),e.wrapR!==void 0&&(t.wrapR=e.wrapR),e.magFilter!==void 0&&(t.magFilter=e.magFilter),e.minFilter!==void 0&&(t.minFilter=e.minFilter),e.format!==void 0&&(t.format=e.format),e.type!==void 0&&(t.type=e.type),e.anisotropy!==void 0&&(t.anisotropy=e.anisotropy),e.colorSpace!==void 0&&(t.colorSpace=e.colorSpace),e.flipY!==void 0&&(t.flipY=e.flipY),e.generateMipmaps!==void 0&&(t.generateMipmaps=e.generateMipmaps),e.mipmapsAutoUpdate!==void 0&&(t.mipmapsAutoUpdate=e.mipmapsAutoUpdate),e.internalFormat!==void 0&&(t.internalFormat=e.internalFormat);for(let i=0;i<this.textures.length;i++)this.textures[i].setValues(t)}get texture(){return this.textures[0]}set texture(e){this.textures[0]=e}set depthTexture(e){this._depthTexture!==null&&this._depthTexture.renderTarget===this&&(this._depthTexture.renderTarget=null),e!==null&&e.renderTarget===null&&(e.renderTarget=this),this._depthTexture=e}get depthTexture(){return this._depthTexture}setSize(e,t,i=1){if(this.width!==e||this.height!==t||this.depth!==i){this.width=e,this.height=t,this.depth=i;for(let s=0,a=this.textures.length;s<a;s++){const o=this.textures[s],l=o.images?o.images[0]:o.image;l.width=e,l.height=t,l.depth=i,o.isData3DTexture!==!0&&(o.isArrayTexture=l.depth>1)}const r=this._depthTexture;this.textures.length===0&&r!==null&&r.renderTarget===this&&(r.image.width=e,r.image.height=t,r.image.depth=i),this.dispose()}this.viewport.set(0,0,e,t),this.scissor.set(0,0,e,t)}clone(){return new this.constructor().copy(this)}copy(e){this.width=e.width,this.height=e.height,this.depth=e.depth,this.scissor.copy(e.scissor),this.scissorTest=e.scissorTest,this.viewport.copy(e.viewport),this.textures.length=0;for(let t=0,i=e.textures.length;t<i;t++){this.textures[t]=e.textures[t].clone(),this.textures[t].isRenderTargetTexture=!0,this.textures[t].renderTarget=this;const r=Object.assign({},e.textures[t].image);this.textures[t].source=new ud(r)}if(this.depthBuffer=e.depthBuffer,this.stencilBuffer=e.stencilBuffer,this.resolveColorBuffer=e.resolveColorBuffer,this.resolveDepthBuffer=e.resolveDepthBuffer,this.resolveStencilBuffer=e.resolveStencilBuffer,this.storeMultisampledColorBuffer=e.storeMultisampledColorBuffer,this.storeMultisampledDepthBuffer=e.storeMultisampledDepthBuffer,this.storeMultisampledStencilBuffer=e.storeMultisampledStencilBuffer,e.depthTexture!==null)if(e.depthTexture.renderTarget===e){const t=e.depthTexture.clone();t.renderTarget=null,this.depthTexture=t}else this.depthTexture=e.depthTexture;else this.depthTexture=null;return this.samples=e.samples,this.multiview=e.multiview,this.useArrayDepthTexture=e.useArrayDepthTexture,this}dispose(){this.dispatchEvent({type:"dispose"})}}class rr extends iM{constructor(e=1,t=1,i={}){super(e,t,i),this.isWebGLRenderTarget=!0}}class Km extends kn{constructor(e=null,t=1,i=1,r=1){super(null),this.isDataArrayTexture=!0,this.image={data:e,width:t,height:i,depth:r},this.magFilter=ln,this.minFilter=ln,this.wrapR=Tr,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1,this.layerUpdates=new Set}copy(e){return super.copy(e),this.wrapR=e.wrapR,this}addLayerUpdate(e){this.layerUpdates.add(e)}clearLayerUpdates(){this.layerUpdates.clear()}}class rM extends kn{constructor(e=null,t=1,i=1,r=1){super(null),this.isData3DTexture=!0,this.image={data:e,width:t,height:i,depth:r},this.magFilter=ln,this.minFilter=ln,this.wrapR=Tr,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}copy(e){return super.copy(e),this.wrapR=e.wrapR,this}}class zt{static{this.prototype.isMatrix4=!0}constructor(e,t,i,r,s,a,o,l,c,f,d,h,p,v,x,m){this.elements=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],e!==void 0&&this.set(e,t,i,r,s,a,o,l,c,f,d,h,p,v,x,m)}set(e,t,i,r,s,a,o,l,c,f,d,h,p,v,x,m){const _=this.elements;return _[0]=e,_[4]=t,_[8]=i,_[12]=r,_[1]=s,_[5]=a,_[9]=o,_[13]=l,_[2]=c,_[6]=f,_[10]=d,_[14]=h,_[3]=p,_[7]=v,_[11]=x,_[15]=m,this}identity(){return this.set(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1),this}clone(){return new zt().fromArray(this.elements)}copy(e){const t=this.elements,i=e.elements;return t[0]=i[0],t[1]=i[1],t[2]=i[2],t[3]=i[3],t[4]=i[4],t[5]=i[5],t[6]=i[6],t[7]=i[7],t[8]=i[8],t[9]=i[9],t[10]=i[10],t[11]=i[11],t[12]=i[12],t[13]=i[13],t[14]=i[14],t[15]=i[15],this}copyPosition(e){const t=this.elements,i=e.elements;return t[12]=i[12],t[13]=i[13],t[14]=i[14],this}setFromMatrix3(e){const t=e.elements;return this.set(t[0],t[3],t[6],0,t[1],t[4],t[7],0,t[2],t[5],t[8],0,0,0,0,1),this}extractBasis(e,t,i){return this.determinantAffine()===0?(e.set(1,0,0),t.set(0,1,0),i.set(0,0,1),this):(e.setFromMatrixColumn(this,0),t.setFromMatrixColumn(this,1),i.setFromMatrixColumn(this,2),this)}makeBasis(e,t,i){return this.set(e.x,t.x,i.x,0,e.y,t.y,i.y,0,e.z,t.z,i.z,0,0,0,0,1),this}extractRotation(e){if(e.determinantAffine()===0)return this.identity();const t=this.elements,i=e.elements,r=1/Vs.setFromMatrixColumn(e,0).length(),s=1/Vs.setFromMatrixColumn(e,1).length(),a=1/Vs.setFromMatrixColumn(e,2).length();return t[0]=i[0]*r,t[1]=i[1]*r,t[2]=i[2]*r,t[3]=0,t[4]=i[4]*s,t[5]=i[5]*s,t[6]=i[6]*s,t[7]=0,t[8]=i[8]*a,t[9]=i[9]*a,t[10]=i[10]*a,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromEuler(e){const t=this.elements,i=e.x,r=e.y,s=e.z,a=Math.cos(i),o=Math.sin(i),l=Math.cos(r),c=Math.sin(r),f=Math.cos(s),d=Math.sin(s);if(e.order==="XYZ"){const h=a*f,p=a*d,v=o*f,x=o*d;t[0]=l*f,t[4]=-l*d,t[8]=c,t[1]=p+v*c,t[5]=h-x*c,t[9]=-o*l,t[2]=x-h*c,t[6]=v+p*c,t[10]=a*l}else if(e.order==="YXZ"){const h=l*f,p=l*d,v=c*f,x=c*d;t[0]=h+x*o,t[4]=v*o-p,t[8]=a*c,t[1]=a*d,t[5]=a*f,t[9]=-o,t[2]=p*o-v,t[6]=x+h*o,t[10]=a*l}else if(e.order==="ZXY"){const h=l*f,p=l*d,v=c*f,x=c*d;t[0]=h-x*o,t[4]=-a*d,t[8]=v+p*o,t[1]=p+v*o,t[5]=a*f,t[9]=x-h*o,t[2]=-a*c,t[6]=o,t[10]=a*l}else if(e.order==="ZYX"){const h=a*f,p=a*d,v=o*f,x=o*d;t[0]=l*f,t[4]=v*c-p,t[8]=h*c+x,t[1]=l*d,t[5]=x*c+h,t[9]=p*c-v,t[2]=-c,t[6]=o*l,t[10]=a*l}else if(e.order==="YZX"){const h=a*l,p=a*c,v=o*l,x=o*c;t[0]=l*f,t[4]=x-h*d,t[8]=v*d+p,t[1]=d,t[5]=a*f,t[9]=-o*f,t[2]=-c*f,t[6]=p*d+v,t[10]=h-x*d}else if(e.order==="XZY"){const h=a*l,p=a*c,v=o*l,x=o*c;t[0]=l*f,t[4]=-d,t[8]=c*f,t[1]=h*d+x,t[5]=a*f,t[9]=p*d-v,t[2]=v*d-p,t[6]=o*f,t[10]=x*d+h}return t[3]=0,t[7]=0,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromQuaternion(e){return this.compose(sM,e,aM)}lookAt(e,t,i){const r=this.elements;return li.subVectors(e,t),li.lengthSq()===0&&(li.z=1),li.normalize(),Hr.crossVectors(i,li),Hr.lengthSq()===0&&(Math.abs(i.z)===1?li.x+=1e-4:li.z+=1e-4,li.normalize(),Hr.crossVectors(i,li)),Hr.normalize(),Xo.crossVectors(li,Hr),r[0]=Hr.x,r[4]=Xo.x,r[8]=li.x,r[1]=Hr.y,r[5]=Xo.y,r[9]=li.y,r[2]=Hr.z,r[6]=Xo.z,r[10]=li.z,this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){const i=e.elements,r=t.elements,s=this.elements,a=i[0],o=i[4],l=i[8],c=i[12],f=i[1],d=i[5],h=i[9],p=i[13],v=i[2],x=i[6],m=i[10],_=i[14],y=i[3],w=i[7],S=i[11],A=i[15],T=r[0],g=r[4],E=r[8],z=r[12],C=r[1],L=r[5],k=r[9],U=r[13],F=r[2],O=r[6],K=r[10],W=r[14],oe=r[3],$=r[7],re=r[11],ve=r[15];return s[0]=a*T+o*C+l*F+c*oe,s[4]=a*g+o*L+l*O+c*$,s[8]=a*E+o*k+l*K+c*re,s[12]=a*z+o*U+l*W+c*ve,s[1]=f*T+d*C+h*F+p*oe,s[5]=f*g+d*L+h*O+p*$,s[9]=f*E+d*k+h*K+p*re,s[13]=f*z+d*U+h*W+p*ve,s[2]=v*T+x*C+m*F+_*oe,s[6]=v*g+x*L+m*O+_*$,s[10]=v*E+x*k+m*K+_*re,s[14]=v*z+x*U+m*W+_*ve,s[3]=y*T+w*C+S*F+A*oe,s[7]=y*g+w*L+S*O+A*$,s[11]=y*E+w*k+S*K+A*re,s[15]=y*z+w*U+S*W+A*ve,this}multiplyScalar(e){const t=this.elements;return t[0]*=e,t[4]*=e,t[8]*=e,t[12]*=e,t[1]*=e,t[5]*=e,t[9]*=e,t[13]*=e,t[2]*=e,t[6]*=e,t[10]*=e,t[14]*=e,t[3]*=e,t[7]*=e,t[11]*=e,t[15]*=e,this}determinant(){const e=this.elements,t=e[0],i=e[4],r=e[8],s=e[12],a=e[1],o=e[5],l=e[9],c=e[13],f=e[2],d=e[6],h=e[10],p=e[14],v=e[3],x=e[7],m=e[11],_=e[15],y=l*p-c*h,w=o*p-c*d,S=o*h-l*d,A=a*p-c*f,T=a*h-l*f,g=a*d-o*f;return t*(x*y-m*w+_*S)-i*(v*y-m*A+_*T)+r*(v*w-x*A+_*g)-s*(v*S-x*T+m*g)}determinantAffine(){const e=this.elements,t=e[0],i=e[4],r=e[8],s=e[1],a=e[5],o=e[9],l=e[2],c=e[6],f=e[10];return t*(a*f-o*c)-i*(s*f-o*l)+r*(s*c-a*l)}transpose(){const e=this.elements;let t;return t=e[1],e[1]=e[4],e[4]=t,t=e[2],e[2]=e[8],e[8]=t,t=e[6],e[6]=e[9],e[9]=t,t=e[3],e[3]=e[12],e[12]=t,t=e[7],e[7]=e[13],e[13]=t,t=e[11],e[11]=e[14],e[14]=t,this}setPosition(e,t,i){const r=this.elements;return e.isVector3?(r[12]=e.x,r[13]=e.y,r[14]=e.z):(r[12]=e,r[13]=t,r[14]=i),this}invert(){const e=this.elements,t=e[0],i=e[1],r=e[2],s=e[3],a=e[4],o=e[5],l=e[6],c=e[7],f=e[8],d=e[9],h=e[10],p=e[11],v=e[12],x=e[13],m=e[14],_=e[15],y=t*o-i*a,w=t*l-r*a,S=t*c-s*a,A=i*l-r*o,T=i*c-s*o,g=r*c-s*l,E=f*x-d*v,z=f*m-h*v,C=f*_-p*v,L=d*m-h*x,k=d*_-p*x,U=h*_-p*m,F=y*U-w*k+S*L+A*C-T*z+g*E;if(F===0)return this.set(0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0);const O=1/F;return e[0]=(o*U-l*k+c*L)*O,e[1]=(r*k-i*U-s*L)*O,e[2]=(x*g-m*T+_*A)*O,e[3]=(h*T-d*g-p*A)*O,e[4]=(l*C-a*U-c*z)*O,e[5]=(t*U-r*C+s*z)*O,e[6]=(m*S-v*g-_*w)*O,e[7]=(f*g-h*S+p*w)*O,e[8]=(a*k-o*C+c*E)*O,e[9]=(i*C-t*k-s*E)*O,e[10]=(v*T-x*S+_*y)*O,e[11]=(d*S-f*T-p*y)*O,e[12]=(o*z-a*L-l*E)*O,e[13]=(t*L-i*z+r*E)*O,e[14]=(x*w-v*A-m*y)*O,e[15]=(f*A-d*w+h*y)*O,this}scale(e){const t=this.elements,i=e.x,r=e.y,s=e.z;return t[0]*=i,t[4]*=r,t[8]*=s,t[1]*=i,t[5]*=r,t[9]*=s,t[2]*=i,t[6]*=r,t[10]*=s,t[3]*=i,t[7]*=r,t[11]*=s,this}getMaxScaleOnAxis(){const e=this.elements,t=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],i=e[4]*e[4]+e[5]*e[5]+e[6]*e[6],r=e[8]*e[8]+e[9]*e[9]+e[10]*e[10];return Math.sqrt(Math.max(t,i,r))}makeTranslation(e,t,i){return e.isVector3?this.set(1,0,0,e.x,0,1,0,e.y,0,0,1,e.z,0,0,0,1):this.set(1,0,0,e,0,1,0,t,0,0,1,i,0,0,0,1),this}makeRotationX(e){const t=Math.cos(e),i=Math.sin(e);return this.set(1,0,0,0,0,t,-i,0,0,i,t,0,0,0,0,1),this}makeRotationY(e){const t=Math.cos(e),i=Math.sin(e);return this.set(t,0,i,0,0,1,0,0,-i,0,t,0,0,0,0,1),this}makeRotationZ(e){const t=Math.cos(e),i=Math.sin(e);return this.set(t,-i,0,0,i,t,0,0,0,0,1,0,0,0,0,1),this}makeRotationAxis(e,t){const i=Math.cos(t),r=Math.sin(t),s=1-i,a=e.x,o=e.y,l=e.z,c=s*a,f=s*o;return this.set(c*a+i,c*o-r*l,c*l+r*o,0,c*o+r*l,f*o+i,f*l-r*a,0,c*l-r*o,f*l+r*a,s*l*l+i,0,0,0,0,1),this}makeScale(e,t,i){return this.set(e,0,0,0,0,t,0,0,0,0,i,0,0,0,0,1),this}makeShear(e,t,i,r,s,a){return this.set(1,i,s,0,e,1,a,0,t,r,1,0,0,0,0,1),this}compose(e,t,i){const r=this.elements,s=t._x,a=t._y,o=t._z,l=t._w,c=s+s,f=a+a,d=o+o,h=s*c,p=s*f,v=s*d,x=a*f,m=a*d,_=o*d,y=l*c,w=l*f,S=l*d,A=i.x,T=i.y,g=i.z;return r[0]=(1-(x+_))*A,r[1]=(p+S)*A,r[2]=(v-w)*A,r[3]=0,r[4]=(p-S)*T,r[5]=(1-(h+_))*T,r[6]=(m+y)*T,r[7]=0,r[8]=(v+w)*g,r[9]=(m-y)*g,r[10]=(1-(h+x))*g,r[11]=0,r[12]=e.x,r[13]=e.y,r[14]=e.z,r[15]=1,this}decompose(e,t,i){const r=this.elements;e.x=r[12],e.y=r[13],e.z=r[14];const s=this.determinantAffine();if(s===0)return i.set(1,1,1),t.identity(),this;let a=Vs.set(r[0],r[1],r[2]).length();const o=Vs.set(r[4],r[5],r[6]).length(),l=Vs.set(r[8],r[9],r[10]).length();s<0&&(a=-a),Ni.copy(this);const c=1/a,f=1/o,d=1/l;return Ni.elements[0]*=c,Ni.elements[1]*=c,Ni.elements[2]*=c,Ni.elements[4]*=f,Ni.elements[5]*=f,Ni.elements[6]*=f,Ni.elements[8]*=d,Ni.elements[9]*=d,Ni.elements[10]*=d,t.setFromRotationMatrix(Ni),i.x=a,i.y=o,i.z=l,this}makePerspective(e,t,i,r,s,a,o=Gi,l=!1){const c=this.elements,f=2*s/(t-e),d=2*s/(i-r),h=(t+e)/(t-e),p=(i+r)/(i-r);let v,x;if(l)v=s/(a-s),x=a*s/(a-s);else if(o===Gi)v=-(a+s)/(a-s),x=-2*a*s/(a-s);else if(o===wo)v=-a/(a-s),x=-a*s/(a-s);else throw new Error("THREE.Matrix4.makePerspective(): Invalid coordinate system: "+o);return c[0]=f,c[4]=0,c[8]=h,c[12]=0,c[1]=0,c[5]=d,c[9]=p,c[13]=0,c[2]=0,c[6]=0,c[10]=v,c[14]=x,c[3]=0,c[7]=0,c[11]=-1,c[15]=0,this}makeOrthographic(e,t,i,r,s,a,o=Gi,l=!1){const c=this.elements,f=2/(t-e),d=2/(i-r),h=-(t+e)/(t-e),p=-(i+r)/(i-r);let v,x;if(l)v=1/(a-s),x=a/(a-s);else if(o===Gi)v=-2/(a-s),x=-(a+s)/(a-s);else if(o===wo)v=-1/(a-s),x=-s/(a-s);else throw new Error("THREE.Matrix4.makeOrthographic(): Invalid coordinate system: "+o);return c[0]=f,c[4]=0,c[8]=0,c[12]=h,c[1]=0,c[5]=d,c[9]=0,c[13]=p,c[2]=0,c[6]=0,c[10]=v,c[14]=x,c[3]=0,c[7]=0,c[11]=0,c[15]=1,this}equals(e){const t=this.elements,i=e.elements;for(let r=0;r<16;r++)if(t[r]!==i[r])return!1;return!0}fromArray(e,t=0){for(let i=0;i<16;i++)this.elements[i]=e[i+t];return this}toArray(e=[],t=0){const i=this.elements;return e[t]=i[0],e[t+1]=i[1],e[t+2]=i[2],e[t+3]=i[3],e[t+4]=i[4],e[t+5]=i[5],e[t+6]=i[6],e[t+7]=i[7],e[t+8]=i[8],e[t+9]=i[9],e[t+10]=i[10],e[t+11]=i[11],e[t+12]=i[12],e[t+13]=i[13],e[t+14]=i[14],e[t+15]=i[15],e}}const Vs=new te,Ni=new zt,sM=new te(0,0,0),aM=new te(1,1,1),Hr=new te,Xo=new te,li=new te,sh=new zt,ah=new ls;class zr{constructor(e=0,t=0,i=0,r=zr.DEFAULT_ORDER){this.isEuler=!0,this._x=e,this._y=t,this._z=i,this._order=r}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get order(){return this._order}set order(e){this._order=e,this._onChangeCallback()}set(e,t,i,r=this._order){return this._x=e,this._y=t,this._z=i,this._order=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._order)}copy(e){return this._x=e._x,this._y=e._y,this._z=e._z,this._order=e._order,this._onChangeCallback(),this}setFromRotationMatrix(e,t=this._order,i=!0){const r=e.elements,s=r[0],a=r[4],o=r[8],l=r[1],c=r[5],f=r[9],d=r[2],h=r[6],p=r[10];switch(t){case"XYZ":this._y=Math.asin(At(o,-1,1)),Math.abs(o)<.9999999?(this._x=Math.atan2(-f,p),this._z=Math.atan2(-a,s)):(this._x=Math.atan2(h,c),this._z=0);break;case"YXZ":this._x=Math.asin(-At(f,-1,1)),Math.abs(f)<.9999999?(this._y=Math.atan2(o,p),this._z=Math.atan2(l,c)):(this._y=Math.atan2(-d,s),this._z=0);break;case"ZXY":this._x=Math.asin(At(h,-1,1)),Math.abs(h)<.9999999?(this._y=Math.atan2(-d,p),this._z=Math.atan2(-a,c)):(this._y=0,this._z=Math.atan2(l,s));break;case"ZYX":this._y=Math.asin(-At(d,-1,1)),Math.abs(d)<.9999999?(this._x=Math.atan2(h,p),this._z=Math.atan2(l,s)):(this._x=0,this._z=Math.atan2(-a,c));break;case"YZX":this._z=Math.asin(At(l,-1,1)),Math.abs(l)<.9999999?(this._x=Math.atan2(-f,c),this._y=Math.atan2(-d,s)):(this._x=0,this._y=Math.atan2(o,p));break;case"XZY":this._z=Math.asin(-At(a,-1,1)),Math.abs(a)<.9999999?(this._x=Math.atan2(h,c),this._y=Math.atan2(o,s)):(this._x=Math.atan2(-f,p),this._y=0);break;default:vt("Euler: .setFromRotationMatrix() encountered an unknown order: "+t)}return this._order=t,i===!0&&this._onChangeCallback(),this}setFromQuaternion(e,t,i){return sh.makeRotationFromQuaternion(e),this.setFromRotationMatrix(sh,t,i)}setFromVector3(e,t=this._order){return this.set(e.x,e.y,e.z,t)}reorder(e){return ah.setFromEuler(this),this.setFromQuaternion(ah,e)}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._order===this._order}fromArray(e){return this._x=e[0],this._y=e[1],this._z=e[2],e[3]!==void 0&&(this._order=e[3]),this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._order,e}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._order}}zr.DEFAULT_ORDER="XYZ";class $m{constructor(){this.mask=1}set(e){this.mask=(1<<e|0)>>>0}enable(e){this.mask|=1<<e|0}enableAll(){this.mask=-1}toggle(e){this.mask^=1<<e|0}disable(e){this.mask&=~(1<<e|0)}disableAll(){this.mask=0}test(e){return(this.mask&e.mask)!==0}isEnabled(e){return(this.mask&(1<<e|0))!==0}}let oM=0;const oh=new te,Ws=new ls,_r=new zt,qo=new te,Va=new te,lM=new te,cM=new ls,lh=new te(1,0,0),ch=new te(0,1,0),uh=new te(0,0,1),fh={type:"added"},uM={type:"removed"},Xs={type:"childadded",child:null},Gc={type:"childremoved",child:null};let Hc=!0,Vc=!0;class gn extends Bs{constructor(){super(),this.isObject3D=!0,Object.defineProperty(this,"id",{value:oM++}),this.uuid=cs(),this.name="",this.type="Object3D",this.parent=null,this.children=[],this.up=gn.DEFAULT_UP.clone();const e=new te,t=new zr,i=new ls,r=new te(1,1,1);function s(){i.setFromEuler(t,!1)}function a(){t.setFromQuaternion(i,void 0,!1)}t._onChange(s),i._onChange(a),Object.defineProperties(this,{position:{configurable:!0,enumerable:!0,value:e},rotation:{configurable:!0,enumerable:!0,value:t},quaternion:{configurable:!0,enumerable:!0,value:i},scale:{configurable:!0,enumerable:!0,value:r},modelViewMatrix:{value:new zt},normalMatrix:{value:new gt}}),this.matrix=new zt,this.matrixWorld=new zt,this.matrixAutoUpdate=Hc,this.matrixWorldAutoUpdate=Vc,this.matrixWorldNeedsUpdate=!1,this.layers=new $m,this.visible=!0,this.castShadow=!1,this.receiveShadow=!1,this.frustumCulled=!0,this.renderOrder=0,this.animations=[],this.customDepthMaterial=void 0,this.customDistanceMaterial=void 0,this.static=!1,this.userData={},this.pivot=null}onBeforeShadow(){}onAfterShadow(){}onBeforeRender(){}onAfterRender(){}applyMatrix4(e){this.matrixAutoUpdate&&this.updateMatrix(),this.matrix.premultiply(e),this.matrix.decompose(this.position,this.quaternion,this.scale),this.pivot!==null&&this.position.copy(this.pivot).applyMatrix4(this.matrix).sub(this.pivot)}applyQuaternion(e){return this.quaternion.premultiply(e),this}setRotationFromAxisAngle(e,t){this.quaternion.setFromAxisAngle(e,t)}setRotationFromEuler(e){this.quaternion.setFromEuler(e,!0)}setRotationFromMatrix(e){this.quaternion.setFromRotationMatrix(e)}setRotationFromQuaternion(e){this.quaternion.copy(e)}rotateOnAxis(e,t){return Ws.setFromAxisAngle(e,t),this.quaternion.multiply(Ws),this}rotateOnWorldAxis(e,t){return Ws.setFromAxisAngle(e,t),this.quaternion.premultiply(Ws),this}rotateX(e){return this.rotateOnAxis(lh,e)}rotateY(e){return this.rotateOnAxis(ch,e)}rotateZ(e){return this.rotateOnAxis(uh,e)}translateOnAxis(e,t){return oh.copy(e).applyQuaternion(this.quaternion),this.position.add(oh.multiplyScalar(t)),this}translateX(e){return this.translateOnAxis(lh,e)}translateY(e){return this.translateOnAxis(ch,e)}translateZ(e){return this.translateOnAxis(uh,e)}localToWorld(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(this.matrixWorld)}worldToLocal(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(_r.copy(this.matrixWorld).invert())}lookAt(e,t,i){e.isVector3?qo.copy(e):qo.set(e,t,i);const r=this.parent;this.updateWorldMatrix(!0,!1),Va.setFromMatrixPosition(this.matrixWorld),this.isCamera||this.isLight?_r.lookAt(Va,qo,this.up):_r.lookAt(qo,Va,this.up),this.quaternion.setFromRotationMatrix(_r),r&&(_r.extractRotation(r.matrixWorld),Ws.setFromRotationMatrix(_r),this.quaternion.premultiply(Ws.invert()))}add(e){if(arguments.length>1){for(let t=0;t<arguments.length;t++)this.add(arguments[t]);return this}return e===this?(Dt("Object3D.add: object can't be added as a child of itself.",e),this):(e&&e.isObject3D?(e.removeFromParent(),e.parent=this,this.children.push(e),e.dispatchEvent(fh),Xs.child=e,this.dispatchEvent(Xs),Xs.child=null):Dt("Object3D.add: object not an instance of THREE.Object3D.",e),this)}remove(e){if(arguments.length>1){for(let i=0;i<arguments.length;i++)this.remove(arguments[i]);return this}const t=this.children.indexOf(e);return t!==-1&&(e.parent=null,this.children.splice(t,1),e.dispatchEvent(uM),Gc.child=e,this.dispatchEvent(Gc),Gc.child=null),this}removeFromParent(){const e=this.parent;return e!==null&&e.remove(this),this}clear(){return this.remove(...this.children)}attach(e){return this.updateWorldMatrix(!0,!1),_r.copy(this.matrixWorld).invert(),e.parent!==null&&(e.parent.updateWorldMatrix(!0,!1),_r.multiply(e.parent.matrixWorld)),e.applyMatrix4(_r),e.removeFromParent(),e.parent=this,this.children.push(e),e.updateWorldMatrix(!1,!0),e.dispatchEvent(fh),Xs.child=e,this.dispatchEvent(Xs),Xs.child=null,this}getObjectById(e){return this.getObjectByProperty("id",e)}getObjectByName(e){return this.getObjectByProperty("name",e)}getObjectByProperty(e,t){if(this[e]===t)return this;for(let i=0,r=this.children.length;i<r;i++){const a=this.children[i].getObjectByProperty(e,t);if(a!==void 0)return a}}getObjectsByProperty(e,t,i=[]){this[e]===t&&i.push(this);const r=this.children;for(let s=0,a=r.length;s<a;s++)r[s].getObjectsByProperty(e,t,i);return i}getWorldPosition(e){return this.updateWorldMatrix(!0,!1),e.setFromMatrixPosition(this.matrixWorld)}getWorldQuaternion(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(Va,e,lM),e}getWorldScale(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(Va,cM,e),e}getWorldDirection(e){this.updateWorldMatrix(!0,!1);const t=this.matrixWorld.elements;return e.set(t[8],t[9],t[10]).normalize()}raycast(){}intersectsFrustum(){return!0}traverse(e){e(this);const t=this.children;for(let i=0,r=t.length;i<r;i++)t[i].traverse(e)}traverseVisible(e){if(this.visible===!1)return;e(this);const t=this.children;for(let i=0,r=t.length;i<r;i++)t[i].traverseVisible(e)}traverseAncestors(e){const t=this.parent;t!==null&&(e(t),t.traverseAncestors(e))}updateMatrix(){this.matrix.compose(this.position,this.quaternion,this.scale);const e=this.pivot;if(e!==null){const t=e.x,i=e.y,r=e.z,s=this.matrix.elements;s[12]+=t-s[0]*t-s[4]*i-s[8]*r,s[13]+=i-s[1]*t-s[5]*i-s[9]*r,s[14]+=r-s[2]*t-s[6]*i-s[10]*r}this.matrixWorldNeedsUpdate=!0}updateMatrixWorld(e){this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||e)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,e=!0);const t=this.children;for(let i=0,r=t.length;i<r;i++)t[i].updateMatrixWorld(e)}updateWorldMatrix(e,t,i=!1){const r=this.parent;if(e===!0&&r!==null&&r.updateWorldMatrix(!0,!1)===!0&&(i=!0),this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||i)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,i=!0),t===!0){const s=this.children;for(let a=0,o=s.length;a<o;a++)s[a].updateWorldMatrix(!1,!0,i)}return i}toJSON(e){const t=e===void 0||typeof e=="string",i={};t&&(e={geometries:{},materials:{},textures:{},images:{},shapes:{},skeletons:{},animations:{},nodes:{}},i.metadata={version:4.7,type:"Object",generator:"Object3D.toJSON"});const r={};r.uuid=this.uuid,r.type=this.type,r.name=this.name,r.castShadow=this.castShadow,r.receiveShadow=this.receiveShadow,r.visible=this.visible,r.frustumCulled=this.frustumCulled,r.renderOrder=this.renderOrder,r.static=this.static,r.matrixAutoUpdate=this.matrixAutoUpdate,r.matrixWorldAutoUpdate=this.matrixWorldAutoUpdate,Object.keys(this.userData).length>0&&(r.userData=this.userData),r.layers=this.layers.mask,r.matrix=this.matrix.toArray(),r.up=this.up.toArray(),this.pivot!==null&&(r.pivot=this.pivot.toArray()),this.morphTargetDictionary!==void 0&&(r.morphTargetDictionary=Object.assign({},this.morphTargetDictionary)),this.morphTargetInfluences!==void 0&&(r.morphTargetInfluences=this.morphTargetInfluences.slice()),this.isMesh&&(r.count=this.count),this.isInstancedMesh&&(r.type="InstancedMesh",r.instanceMatrix=this.instanceMatrix.toJSON(),this.instanceColor!==null&&(r.instanceColor=this.instanceColor.toJSON()),this.morphTexture!==null&&(r.morphTexture=this.morphTexture.toJSON(e))),this.isBatchedMesh&&(r.type="BatchedMesh",r.perObjectFrustumCulled=this.perObjectFrustumCulled,r.sortObjects=this.sortObjects,r.drawRanges=this._drawRanges,r.reservedRanges=this._reservedRanges,r.geometryInfo=this._geometryInfo.map(o=>({...o,boundingBox:o.boundingBox?o.boundingBox.toJSON():void 0,boundingSphere:o.boundingSphere?o.boundingSphere.toJSON():void 0})),r.instanceInfo=this._instanceInfo.map(o=>({...o})),r.availableInstanceIds=this._availableInstanceIds.slice(),r.availableGeometryIds=this._availableGeometryIds.slice(),r.nextIndexStart=this._nextIndexStart,r.nextVertexStart=this._nextVertexStart,r.geometryCount=this._geometryCount,r.maxInstanceCount=this._maxInstanceCount,r.maxVertexCount=this._maxVertexCount,r.maxIndexCount=this._maxIndexCount,r.geometryInitialized=this._geometryInitialized,r.matricesTexture=this._matricesTexture.toJSON(e),r.indirectTexture=this._indirectTexture.toJSON(e),this._colorsTexture!==null&&(r.colorsTexture=this._colorsTexture.toJSON(e)),this.boundingSphere!==null&&(r.boundingSphere=this.boundingSphere.toJSON()),this.boundingBox!==null&&(r.boundingBox=this.boundingBox.toJSON()));function s(o,l){return o[l.uuid]===void 0&&(o[l.uuid]=l.toJSON(e)),l.uuid}if(this.isScene)this.background&&(this.background.isColor?r.background=this.background.toJSON():this.background.isTexture&&(r.background=this.background.toJSON(e).uuid)),this.environment&&this.environment.isTexture&&this.environment.isRenderTargetTexture!==!0&&(r.environment=this.environment.toJSON(e).uuid);else if(this.isMesh||this.isLine||this.isPoints){r.geometry=s(e.geometries,this.geometry);const o=this.geometry.parameters;if(o!==void 0&&o.shapes!==void 0){const l=o.shapes;if(Array.isArray(l))for(let c=0,f=l.length;c<f;c++){const d=l[c];s(e.shapes,d)}else s(e.shapes,l)}}if(this.isSkinnedMesh&&(r.bindMode=this.bindMode,r.bindMatrix=this.bindMatrix.toArray(),this.skeleton!==void 0&&(s(e.skeletons,this.skeleton),r.skeleton=this.skeleton.uuid)),this.material!==void 0)if(Array.isArray(this.material)){const o=[];for(let l=0,c=this.material.length;l<c;l++)o.push(s(e.materials,this.material[l]));r.material=o}else r.material=s(e.materials,this.material);if(this.children.length>0){r.children=[];for(let o=0;o<this.children.length;o++)r.children.push(this.children[o].toJSON(e).object)}if(this.animations.length>0){r.animations=[];for(let o=0;o<this.animations.length;o++){const l=this.animations[o];r.animations.push(s(e.animations,l))}}if(t){const o=a(e.geometries),l=a(e.materials),c=a(e.textures),f=a(e.images),d=a(e.shapes),h=a(e.skeletons),p=a(e.animations),v=a(e.nodes);o.length>0&&(i.geometries=o),l.length>0&&(i.materials=l),c.length>0&&(i.textures=c),f.length>0&&(i.images=f),d.length>0&&(i.shapes=d),h.length>0&&(i.skeletons=h),p.length>0&&(i.animations=p),v.length>0&&(i.nodes=v)}return i.object=r,i;function a(o){const l=[];for(const c in o){const f=o[c];delete f.metadata,l.push(f)}return l}}clone(e){return new this.constructor().copy(this,e)}copy(e,t=!0){if(this.name=e.name,this.up.copy(e.up),this.position.copy(e.position),this.rotation.order=e.rotation.order,this.quaternion.copy(e.quaternion),this.scale.copy(e.scale),this.pivot=e.pivot!==null?e.pivot.clone():null,this.matrix.copy(e.matrix),this.matrixWorld.copy(e.matrixWorld),this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrixWorldAutoUpdate=e.matrixWorldAutoUpdate,this.matrixWorldNeedsUpdate=e.matrixWorldNeedsUpdate,this.layers.mask=e.layers.mask,this.visible=e.visible,this.castShadow=e.castShadow,this.receiveShadow=e.receiveShadow,this.frustumCulled=e.frustumCulled,this.renderOrder=e.renderOrder,this.static=e.static,this.animations=e.animations.slice(),this.userData=JSON.parse(JSON.stringify(e.userData)),t===!0)for(let i=0;i<e.children.length;i++){const r=e.children[i];this.add(r.clone())}return this}dispose(){this.dispatchEvent({type:"dispose"})}static get DEFAULT_MATRIX_AUTO_UPDATE(){return Ar('Object3D: "DEFAULT_MATRIX_AUTO_UPDATE" has been deprecated. Set "matrixAutoUpdate" per object instead.'),Hc}static set DEFAULT_MATRIX_AUTO_UPDATE(e){Ar('Object3D: "DEFAULT_MATRIX_AUTO_UPDATE" has been deprecated. Set "matrixAutoUpdate" per object instead.'),Hc=e}static get DEFAULT_MATRIX_WORLD_AUTO_UPDATE(){return Ar('Object3D: "DEFAULT_MATRIX_WORLD_AUTO_UPDATE" has been deprecated. Set "matrixWorldAutoUpdate" per object instead.'),Vc}static set DEFAULT_MATRIX_WORLD_AUTO_UPDATE(e){Ar('Object3D: "DEFAULT_MATRIX_WORLD_AUTO_UPDATE" has been deprecated. Set "matrixWorldAutoUpdate" per object instead.'),Vc=e}}gn.DEFAULT_UP=new te(0,1,0);class so extends gn{constructor(){super(),this.isGroup=!0,this.type="Group"}}const fM={type:"move"};class Wc{constructor(){this._targetRay=null,this._grip=null,this._hand=null}getHandSpace(){return this._hand===null&&(this._hand=new so,this._hand.matrixAutoUpdate=!1,this._hand.visible=!1,this._hand.joints={},this._hand.inputState={pinching:!1}),this._hand}getTargetRaySpace(){return this._targetRay===null&&(this._targetRay=new so,this._targetRay.matrixAutoUpdate=!1,this._targetRay.visible=!1,this._targetRay.hasLinearVelocity=!1,this._targetRay.linearVelocity=new te,this._targetRay.hasAngularVelocity=!1,this._targetRay.angularVelocity=new te),this._targetRay}getGripSpace(){return this._grip===null&&(this._grip=new so,this._grip.matrixAutoUpdate=!1,this._grip.visible=!1,this._grip.hasLinearVelocity=!1,this._grip.linearVelocity=new te,this._grip.hasAngularVelocity=!1,this._grip.angularVelocity=new te,this._grip.eventsEnabled=!1),this._grip}dispatchEvent(e){return this._targetRay!==null&&this._targetRay.dispatchEvent(e),this._grip!==null&&this._grip.dispatchEvent(e),this._hand!==null&&this._hand.dispatchEvent(e),this}connect(e){if(e&&e.hand){const t=this._hand;if(t)for(const i of e.hand.values())this._getHandJoint(t,i)}return this.dispatchEvent({type:"connected",data:e}),this}disconnect(e){return this.dispatchEvent({type:"disconnected",data:e}),this._targetRay!==null&&(this._targetRay.visible=!1),this._grip!==null&&(this._grip.visible=!1),this._hand!==null&&(this._hand.visible=!1),this}update(e,t,i){let r=null,s=null,a=null;const o=this._targetRay,l=this._grip,c=this._hand;if(e&&t.session.visibilityState!=="visible-blurred"){if(c&&e.hand){a=!0;for(const x of e.hand.values()){const m=t.getJointPose(x,i),_=this._getHandJoint(c,x);m!==null&&(_.matrix.fromArray(m.transform.matrix),_.matrix.decompose(_.position,_.quaternion,_.scale),_.matrixWorldNeedsUpdate=!0,_.jointRadius=m.radius),_.visible=m!==null}const f=c.joints["index-finger-tip"],d=c.joints["thumb-tip"],h=f.position.distanceTo(d.position),p=.02,v=.005;c.inputState.pinching&&h>p+v?(c.inputState.pinching=!1,this.dispatchEvent({type:"pinchend",handedness:e.handedness,target:this})):!c.inputState.pinching&&h<=p-v&&(c.inputState.pinching=!0,this.dispatchEvent({type:"pinchstart",handedness:e.handedness,target:this}))}else l!==null&&e.gripSpace&&(s=t.getPose(e.gripSpace,i),s!==null&&(l.matrix.fromArray(s.transform.matrix),l.matrix.decompose(l.position,l.quaternion,l.scale),l.matrixWorldNeedsUpdate=!0,s.linearVelocity?(l.hasLinearVelocity=!0,l.linearVelocity.copy(s.linearVelocity)):l.hasLinearVelocity=!1,s.angularVelocity?(l.hasAngularVelocity=!0,l.angularVelocity.copy(s.angularVelocity)):l.hasAngularVelocity=!1,l.eventsEnabled&&l.dispatchEvent({type:"gripUpdated",data:e,target:this})));o!==null&&(r=t.getPose(e.targetRaySpace,i),r===null&&s!==null&&(r=s),r!==null&&(o.matrix.fromArray(r.transform.matrix),o.matrix.decompose(o.position,o.quaternion,o.scale),o.matrixWorldNeedsUpdate=!0,r.linearVelocity?(o.hasLinearVelocity=!0,o.linearVelocity.copy(r.linearVelocity)):o.hasLinearVelocity=!1,r.angularVelocity?(o.hasAngularVelocity=!0,o.angularVelocity.copy(r.angularVelocity)):o.hasAngularVelocity=!1,this.dispatchEvent(fM)))}return o!==null&&(o.visible=r!==null),l!==null&&(l.visible=s!==null),c!==null&&(c.visible=a!==null),this}_getHandJoint(e,t){if(e.joints[t.jointName]===void 0){const i=new so;i.matrixAutoUpdate=!1,i.visible=!1,e.joints[t.jointName]=i,e.add(i)}return e.joints[t.jointName]}}const Qm={aliceblue:15792383,antiquewhite:16444375,aqua:65535,aquamarine:8388564,azure:15794175,beige:16119260,bisque:16770244,black:0,blanchedalmond:16772045,blue:255,blueviolet:9055202,brown:10824234,burlywood:14596231,cadetblue:6266528,chartreuse:8388352,chocolate:13789470,coral:16744272,cornflowerblue:6591981,cornsilk:16775388,crimson:14423100,cyan:65535,darkblue:139,darkcyan:35723,darkgoldenrod:12092939,darkgray:11119017,darkgreen:25600,darkgrey:11119017,darkkhaki:12433259,darkmagenta:9109643,darkolivegreen:5597999,darkorange:16747520,darkorchid:10040012,darkred:9109504,darksalmon:15308410,darkseagreen:9419919,darkslateblue:4734347,darkslategray:3100495,darkslategrey:3100495,darkturquoise:52945,darkviolet:9699539,deeppink:16716947,deepskyblue:49151,dimgray:6908265,dimgrey:6908265,dodgerblue:2003199,firebrick:11674146,floralwhite:16775920,forestgreen:2263842,fuchsia:16711935,gainsboro:14474460,ghostwhite:16316671,gold:16766720,goldenrod:14329120,gray:8421504,green:32768,greenyellow:11403055,grey:8421504,honeydew:15794160,hotpink:16738740,indianred:13458524,indigo:4915330,ivory:16777200,khaki:15787660,lavender:15132410,lavenderblush:16773365,lawngreen:8190976,lemonchiffon:16775885,lightblue:11393254,lightcoral:15761536,lightcyan:14745599,lightgoldenrodyellow:16448210,lightgray:13882323,lightgreen:9498256,lightgrey:13882323,lightpink:16758465,lightsalmon:16752762,lightseagreen:2142890,lightskyblue:8900346,lightslategray:7833753,lightslategrey:7833753,lightsteelblue:11584734,lightyellow:16777184,lime:65280,limegreen:3329330,linen:16445670,magenta:16711935,maroon:8388608,mediumaquamarine:6737322,mediumblue:205,mediumorchid:12211667,mediumpurple:9662683,mediumseagreen:3978097,mediumslateblue:8087790,mediumspringgreen:64154,mediumturquoise:4772300,mediumvioletred:13047173,midnightblue:1644912,mintcream:16121850,mistyrose:16770273,moccasin:16770229,navajowhite:16768685,navy:128,oldlace:16643558,olive:8421376,olivedrab:7048739,orange:16753920,orangered:16729344,orchid:14315734,palegoldenrod:15657130,palegreen:10025880,paleturquoise:11529966,palevioletred:14381203,papayawhip:16773077,peachpuff:16767673,peru:13468991,pink:16761035,plum:14524637,powderblue:11591910,purple:8388736,rebeccapurple:6697881,red:16711680,rosybrown:12357519,royalblue:4286945,saddlebrown:9127187,salmon:16416882,sandybrown:16032864,seagreen:3050327,seashell:16774638,sienna:10506797,silver:12632256,skyblue:8900331,slateblue:6970061,slategray:7372944,slategrey:7372944,snow:16775930,springgreen:65407,steelblue:4620980,tan:13808780,teal:32896,thistle:14204888,tomato:16737095,turquoise:4251856,violet:15631086,wheat:16113331,white:16777215,whitesmoke:16119285,yellow:16776960,yellowgreen:10145074},Di={h:0,s:0,l:0},_s={h:0,s:0,l:0};function Xc(n,e,t){return t<0&&(t+=1),t>1&&(t-=1),t<1/6?n+(e-n)*6*t:t<1/2?e:t<2/3?n+(e-n)*6*(2/3-t):n}class wt{constructor(e,t,i){return this.isColor=!0,this.r=1,this.g=1,this.b=1,this.set(e,t,i)}set(e,t,i){if(t===void 0&&i===void 0){const r=e;r&&r.isColor?this.copy(r):typeof r=="number"?this.setHex(r):typeof r=="string"&&this.setStyle(r)}else this.setRGB(e,t,i);return this}setScalar(e){return this.r=e,this.g=e,this.b=e,this}setHex(e,t=ui){return e=Math.floor(e),this.r=(e>>16&255)/255,this.g=(e>>8&255)/255,this.b=(e&255)/255,Lt.colorSpaceToWorking(this,t),this}setRGB(e,t,i,r=Lt.workingColorSpace){return this.r=e,this.g=t,this.b=i,Lt.colorSpaceToWorking(this,r),this}setHSL(e,t,i,r=Lt.workingColorSpace){if(e=Q1(e,1),t=At(t,0,1),i=At(i,0,1),t===0)this.r=this.g=this.b=i;else{const s=i<=.5?i*(1+t):i+t-i*t,a=2*i-s;this.r=Xc(a,s,e+1/3),this.g=Xc(a,s,e),this.b=Xc(a,s,e-1/3)}return Lt.colorSpaceToWorking(this,r),this}setStyle(e,t=ui){function i(s){s!==void 0&&parseFloat(s)<1&&vt("Color: Alpha component of "+e+" will be ignored.")}let r;if(r=/^(\w+)\(([^\)]*)\)/.exec(e)){let s;const a=r[1],o=r[2];switch(a){case"rgb":case"rgba":if(s=/^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return i(s[4]),this.setRGB(Math.min(255,parseInt(s[1],10))/255,Math.min(255,parseInt(s[2],10))/255,Math.min(255,parseInt(s[3],10))/255,t);if(s=/^\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return i(s[4]),this.setRGB(Math.min(100,parseFloat(s[1]))/100,Math.min(100,parseFloat(s[2]))/100,Math.min(100,parseFloat(s[3]))/100,t);break;case"hsl":case"hsla":if(s=/^\s*([+-]?(?:\d+(?:\.\d+)?|\.\d+))\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return i(s[4]),this.setHSL(parseFloat(s[1])/360,parseFloat(s[2])/100,parseFloat(s[3])/100,t);break;default:vt("Color: Unknown color model "+e)}}else if(r=/^\#([A-Fa-f\d]+)$/.exec(e)){const s=r[1],a=s.length;if(a===3)return this.setRGB(parseInt(s.charAt(0),16)/15,parseInt(s.charAt(1),16)/15,parseInt(s.charAt(2),16)/15,t);if(a===6)return this.setHex(parseInt(s,16),t);vt("Color: Invalid hex color "+e)}else if(e&&e.length>0)return this.setColorName(e,t);return this}setColorName(e,t=ui){const i=Qm[e.toLowerCase()];return i!==void 0?this.setHex(i,t):vt("Color: Unknown color "+e),this}clone(){return new this.constructor(this.r,this.g,this.b)}copy(e){return this.r=e.r,this.g=e.g,this.b=e.b,this}copySRGBToLinear(e){return this.r=Ir(e.r),this.g=Ir(e.g),this.b=Ir(e.b),this}copyLinearToSRGB(e){return this.r=da(e.r),this.g=da(e.g),this.b=da(e.b),this}convertSRGBToLinear(){return this.copySRGBToLinear(this),this}convertLinearToSRGB(){return this.copyLinearToSRGB(this),this}getHex(e=ui){return Lt.workingToColorSpace(Un.copy(this),e),Math.round(At(Un.r*255,0,255))*65536+Math.round(At(Un.g*255,0,255))*256+Math.round(At(Un.b*255,0,255))}getHexString(e=ui){return("000000"+this.getHex(e).toString(16)).slice(-6)}getHSL(e,t=Lt.workingColorSpace){Lt.workingToColorSpace(Un.copy(this),t);const i=Un.r,r=Un.g,s=Un.b,a=Math.max(i,r,s),o=Math.min(i,r,s);let l,c;const f=(o+a)/2;if(o===a)l=0,c=0;else{const d=a-o;switch(c=f<=.5?d/(a+o):d/(2-a-o),a){case i:l=(r-s)/d+(r<s?6:0);break;case r:l=(s-i)/d+2;break;case s:l=(i-r)/d+4;break}l/=6}return e.h=l,e.s=c,e.l=f,e}getRGB(e,t=Lt.workingColorSpace){return Lt.workingToColorSpace(Un.copy(this),t),e.r=Un.r,e.g=Un.g,e.b=Un.b,e}getStyle(e=ui){Lt.workingToColorSpace(Un.copy(this),e);const t=Un.r,i=Un.g,r=Un.b;return e!==ui?`color(${e} ${t.toFixed(3)} ${i.toFixed(3)} ${r.toFixed(3)})`:`rgb(${Math.round(t*255)},${Math.round(i*255)},${Math.round(r*255)})`}offsetHSL(e,t,i){return this.getHSL(Di),this.setHSL(Di.h+e,Di.s+t,Di.l+i)}add(e){return this.r+=e.r,this.g+=e.g,this.b+=e.b,this}addColors(e,t){return this.r=e.r+t.r,this.g=e.g+t.g,this.b=e.b+t.b,this}addScalar(e){return this.r+=e,this.g+=e,this.b+=e,this}sub(e){return this.r=Math.max(0,this.r-e.r),this.g=Math.max(0,this.g-e.g),this.b=Math.max(0,this.b-e.b),this}multiply(e){return this.r*=e.r,this.g*=e.g,this.b*=e.b,this}multiplyScalar(e){return this.r*=e,this.g*=e,this.b*=e,this}lerp(e,t){return this.r+=(e.r-this.r)*t,this.g+=(e.g-this.g)*t,this.b+=(e.b-this.b)*t,this}lerpColors(e,t,i){return this.r=e.r+(t.r-e.r)*i,this.g=e.g+(t.g-e.g)*i,this.b=e.b+(t.b-e.b)*i,this}lerpHSL(e,t){this.getHSL(Di),e.getHSL(_s),Di.s===0&&(Di.h=_s.h),_s.s===0&&(_s.h=Di.h);const i=Fc(Di.h,_s.h,t),r=Fc(Di.s,_s.s,t),s=Fc(Di.l,_s.l,t);return this.setHSL(i,r,s),this}setFromVector3(e){return this.r=e.x,this.g=e.y,this.b=e.z,this}applyMatrix3(e){const t=this.r,i=this.g,r=this.b,s=e.elements;return this.r=s[0]*t+s[3]*i+s[6]*r,this.g=s[1]*t+s[4]*i+s[7]*r,this.b=s[2]*t+s[5]*i+s[8]*r,this}equals(e){return e.r===this.r&&e.g===this.g&&e.b===this.b}fromArray(e,t=0){return this.r=e[t],this.g=e[t+1],this.b=e[t+2],this}toArray(e=[],t=0){return e[t]=this.r,e[t+1]=this.g,e[t+2]=this.b,e}fromBufferAttribute(e,t){return this.r=e.getX(t),this.g=e.getY(t),this.b=e.getZ(t),this}toJSON(){return this.getHex()}*[Symbol.iterator](){yield this.r,yield this.g,yield this.b}}const Un=new wt;wt.NAMES=Qm;class jm extends gn{constructor(){super(),this.isScene=!0,this.type="Scene",this.background=null,this.environment=null,this.fog=null,this.backgroundBlurriness=0,this.backgroundIntensity=1,this.backgroundRotation=new zr,this.environmentIntensity=1,this.environmentRotation=new zr,this.overrideMaterial=null,typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}copy(e,t){return super.copy(e,t),this.background=e.background!==null?e.background.clone():null,this.environment=e.environment!==null?e.environment.clone():null,this.fog=e.fog!==null?e.fog.clone():null,this.backgroundBlurriness=e.backgroundBlurriness,this.backgroundIntensity=e.backgroundIntensity,this.backgroundRotation.copy(e.backgroundRotation),this.environmentIntensity=e.environmentIntensity,this.environmentRotation.copy(e.environmentRotation),this.overrideMaterial=e.overrideMaterial!==null?e.overrideMaterial.clone():null,this.matrixAutoUpdate=e.matrixAutoUpdate,this}toJSON(e){const t=super.toJSON(e);return this.fog!==null&&(t.object.fog=this.fog.toJSON()),t.object.backgroundBlurriness=this.backgroundBlurriness,t.object.backgroundIntensity=this.backgroundIntensity,t.object.backgroundRotation=this.backgroundRotation.toArray(),t.object.environmentIntensity=this.environmentIntensity,t.object.environmentRotation=this.environmentRotation.toArray(),t}}const Ui=new te,gr=new te,qc=new te,xr=new te,qs=new te,Ys=new te,dh=new te,Yc=new te,Zc=new te,Jc=new te,Kc=new tn,$c=new tn,Qc=new tn;class Er{constructor(e=new te,t=new te,i=new te){this.a=e,this.b=t,this.c=i}static getNormal(e,t,i,r){r.subVectors(i,t),Ui.subVectors(e,t),r.cross(Ui);const s=r.lengthSq();return s>0?r.multiplyScalar(1/Math.sqrt(s)):r.set(0,0,0)}static getBarycoord(e,t,i,r,s){Ui.subVectors(r,t),gr.subVectors(i,t),qc.subVectors(e,t);const a=Ui.dot(Ui),o=Ui.dot(gr),l=Ui.dot(qc),c=gr.dot(gr),f=gr.dot(qc),d=a*c-o*o;if(d===0)return s.set(0,0,0),null;const h=1/d,p=(c*l-o*f)*h,v=(a*f-o*l)*h;return s.set(1-p-v,v,p)}static containsPoint(e,t,i,r){return this.getBarycoord(e,t,i,r,xr)===null?!1:xr.x>=0&&xr.y>=0&&xr.x+xr.y<=1}static getInterpolation(e,t,i,r,s,a,o,l){return this.getBarycoord(e,t,i,r,xr)===null?(l.x=0,l.y=0,"z"in l&&(l.z=0),"w"in l&&(l.w=0),null):(l.setScalar(0),l.addScaledVector(s,xr.x),l.addScaledVector(a,xr.y),l.addScaledVector(o,xr.z),l)}static getInterpolatedAttribute(e,t,i,r,s,a){return Kc.setScalar(0),$c.setScalar(0),Qc.setScalar(0),Kc.fromBufferAttribute(e,t),$c.fromBufferAttribute(e,i),Qc.fromBufferAttribute(e,r),a.setScalar(0),a.addScaledVector(Kc,s.x),a.addScaledVector($c,s.y),a.addScaledVector(Qc,s.z),a}static isFrontFacing(e,t,i,r){return Ui.subVectors(i,t),gr.subVectors(e,t),Ui.cross(gr).dot(r)<0}set(e,t,i){return this.a.copy(e),this.b.copy(t),this.c.copy(i),this}setFromPointsAndIndices(e,t,i,r){return this.a.copy(e[t]),this.b.copy(e[i]),this.c.copy(e[r]),this}setFromAttributeAndIndices(e,t,i,r){return this.a.fromBufferAttribute(e,t),this.b.fromBufferAttribute(e,i),this.c.fromBufferAttribute(e,r),this}clone(){return new this.constructor().copy(this)}copy(e){return this.a.copy(e.a),this.b.copy(e.b),this.c.copy(e.c),this}getArea(){return Ui.subVectors(this.c,this.b),gr.subVectors(this.a,this.b),Ui.cross(gr).length()*.5}getMidpoint(e){return e.addVectors(this.a,this.b).add(this.c).multiplyScalar(1/3)}getNormal(e){return Er.getNormal(this.a,this.b,this.c,e)}getPlane(e){return e.setFromCoplanarPoints(this.a,this.b,this.c)}getBarycoord(e,t){return Er.getBarycoord(e,this.a,this.b,this.c,t)}getInterpolation(e,t,i,r,s){return Er.getInterpolation(e,this.a,this.b,this.c,t,i,r,s)}containsPoint(e){return Er.containsPoint(e,this.a,this.b,this.c)}isFrontFacing(e){return Er.isFrontFacing(this.a,this.b,this.c,e)}intersectsBox(e){return e.intersectsTriangle(this)}closestPointToPoint(e,t){const i=this.a,r=this.b,s=this.c;let a,o;qs.subVectors(r,i),Ys.subVectors(s,i),Yc.subVectors(e,i);const l=qs.dot(Yc),c=Ys.dot(Yc);if(l<=0&&c<=0)return t.copy(i);Zc.subVectors(e,r);const f=qs.dot(Zc),d=Ys.dot(Zc);if(f>=0&&d<=f)return t.copy(r);const h=l*d-f*c;if(h<=0&&l>=0&&f<=0&&l-f>0)return a=l/(l-f),t.copy(i).addScaledVector(qs,a);Jc.subVectors(e,s);const p=qs.dot(Jc),v=Ys.dot(Jc);if(v>=0&&p<=v)return t.copy(s);const x=p*c-l*v;if(x<=0&&c>=0&&v<=0)return o=c/(c-v),t.copy(i).addScaledVector(Ys,o);const m=f*v-p*d;if(m<=0&&d-f>=0&&p-v>=0)return dh.subVectors(s,r),o=(d-f)/(d-f+(p-v)),t.copy(r).addScaledVector(dh,o);const _=1/(m+x+h);return a=x*_,o=h*_,t.copy(i).addScaledVector(qs,a).addScaledVector(Ys,o)}equals(e){return e.a.equals(this.a)&&e.b.equals(this.b)&&e.c.equals(this.c)}}class us{constructor(e=new te(1/0,1/0,1/0),t=new te(-1/0,-1/0,-1/0)){this.isBox3=!0,this.min=e,this.max=t}set(e,t){return this.min.copy(e),this.max.copy(t),this}setFromArray(e){this.makeEmpty();for(let t=0,i=e.length;t<i;t+=3)this.expandByPoint(Fi.fromArray(e,t));return this}setFromBufferAttribute(e){this.makeEmpty();for(let t=0,i=e.count;t<i;t++)this.expandByPoint(Fi.fromBufferAttribute(e,t));return this}setFromPoints(e){this.makeEmpty();for(let t=0,i=e.length;t<i;t++)this.expandByPoint(e[t]);return this}setFromCenterAndSize(e,t){const i=Fi.copy(t).multiplyScalar(.5);return this.min.copy(e).sub(i),this.max.copy(e).add(i),this}setFromObject(e,t=!1){return this.makeEmpty(),this.expandByObject(e,t)}clone(){return new this.constructor().copy(this)}copy(e){return this.min.copy(e.min),this.max.copy(e.max),this}makeEmpty(){return this.min.x=this.min.y=this.min.z=1/0,this.max.x=this.max.y=this.max.z=-1/0,this}isEmpty(){return this.max.x<this.min.x||this.max.y<this.min.y||this.max.z<this.min.z}getCenter(e){return this.isEmpty()?e.set(0,0,0):e.addVectors(this.min,this.max).multiplyScalar(.5)}getSize(e){return this.isEmpty()?e.set(0,0,0):e.subVectors(this.max,this.min)}expandByPoint(e){return this.min.min(e),this.max.max(e),this}expandByVector(e){return this.min.sub(e),this.max.add(e),this}expandByScalar(e){return this.min.addScalar(-e),this.max.addScalar(e),this}expandByObject(e,t=!1){e.updateWorldMatrix(!1,!1);const i=e.geometry;if(i!==void 0){const s=i.getAttribute("position");if(t===!0&&s!==void 0&&e.isInstancedMesh!==!0&&e.isBatchedMesh!==!0)for(let a=0,o=s.count;a<o;a++)e.isMesh===!0?e.getVertexPosition(a,Fi):Fi.fromBufferAttribute(s,a),Fi.applyMatrix4(e.matrixWorld),this.expandByPoint(Fi);else e.boundingBox!==void 0?(e.boundingBox===null&&e.computeBoundingBox(),Yo.copy(e.boundingBox)):(i.boundingBox===null&&i.computeBoundingBox(),Yo.copy(i.boundingBox)),Yo.applyMatrix4(e.matrixWorld),this.union(Yo)}const r=e.children;for(let s=0,a=r.length;s<a;s++)this.expandByObject(r[s],t);return this}containsPoint(e){return e.x>=this.min.x&&e.x<=this.max.x&&e.y>=this.min.y&&e.y<=this.max.y&&e.z>=this.min.z&&e.z<=this.max.z}containsBox(e){return this.min.x<=e.min.x&&e.max.x<=this.max.x&&this.min.y<=e.min.y&&e.max.y<=this.max.y&&this.min.z<=e.min.z&&e.max.z<=this.max.z}getParameter(e,t){return t.set((e.x-this.min.x)/(this.max.x-this.min.x),(e.y-this.min.y)/(this.max.y-this.min.y),(e.z-this.min.z)/(this.max.z-this.min.z))}intersectsBox(e){return e.max.x>=this.min.x&&e.min.x<=this.max.x&&e.max.y>=this.min.y&&e.min.y<=this.max.y&&e.max.z>=this.min.z&&e.min.z<=this.max.z}intersectsSphere(e){return e.isEmpty()?!1:(this.clampPoint(e.center,Fi),Fi.distanceToSquared(e.center)<=e.radius*e.radius)}intersectsPlane(e){let t,i;return e.normal.x>0?(t=e.normal.x*this.min.x,i=e.normal.x*this.max.x):(t=e.normal.x*this.max.x,i=e.normal.x*this.min.x),e.normal.y>0?(t+=e.normal.y*this.min.y,i+=e.normal.y*this.max.y):(t+=e.normal.y*this.max.y,i+=e.normal.y*this.min.y),e.normal.z>0?(t+=e.normal.z*this.min.z,i+=e.normal.z*this.max.z):(t+=e.normal.z*this.max.z,i+=e.normal.z*this.min.z),t<=-e.constant&&i>=-e.constant}intersectsTriangle(e){if(this.isEmpty()||(this.getCenter(Wa),Zo.subVectors(this.max,Wa),Zs.subVectors(e.a,Wa),Js.subVectors(e.b,Wa),Ks.subVectors(e.c,Wa),!jc(dM,Zs,Js,Ks,Zo)))return!1;Vr.subVectors(Js,Zs),Wr.subVectors(Ks,Js),gs.subVectors(Zs,Ks);let t=[0,-Vr.z,Vr.y,0,-Wr.z,Wr.y,0,-gs.z,gs.y,Vr.z,0,-Vr.x,Wr.z,0,-Wr.x,gs.z,0,-gs.x,-Vr.y,Vr.x,0,-Wr.y,Wr.x,0,-gs.y,gs.x,0];return jc(t,Zs,Js,Ks,Zo)?(Jo.crossVectors(Vr,Wr),t=[Jo.x,Jo.y,Jo.z],jc(t,Zs,Js,Ks,Zo)):!1}clampPoint(e,t){return t.copy(e).clamp(this.min,this.max)}distanceToPoint(e){return this.clampPoint(e,Fi).distanceTo(e)}getBoundingSphere(e){return this.isEmpty()?e.makeEmpty():(this.getCenter(e.center),e.radius=this.getSize(Fi).length()*.5),e}intersect(e){return this.min.max(e.min),this.max.min(e.max),this.isEmpty()&&this.makeEmpty(),this}union(e){return this.min.min(e.min),this.max.max(e.max),this}applyMatrix4(e){return this.isEmpty()?this:(Mr[0].set(this.min.x,this.min.y,this.min.z).applyMatrix4(e),Mr[1].set(this.min.x,this.min.y,this.max.z).applyMatrix4(e),Mr[2].set(this.min.x,this.max.y,this.min.z).applyMatrix4(e),Mr[3].set(this.min.x,this.max.y,this.max.z).applyMatrix4(e),Mr[4].set(this.max.x,this.min.y,this.min.z).applyMatrix4(e),Mr[5].set(this.max.x,this.min.y,this.max.z).applyMatrix4(e),Mr[6].set(this.max.x,this.max.y,this.min.z).applyMatrix4(e),Mr[7].set(this.max.x,this.max.y,this.max.z).applyMatrix4(e),this.setFromPoints(Mr),this)}translate(e){return this.min.add(e),this.max.add(e),this}equals(e){return e.min.equals(this.min)&&e.max.equals(this.max)}toJSON(){return{min:this.min.toArray(),max:this.max.toArray()}}fromJSON(e){return this.min.fromArray(e.min),this.max.fromArray(e.max),this}}const Mr=[new te,new te,new te,new te,new te,new te,new te,new te],Fi=new te,Yo=new us,Zs=new te,Js=new te,Ks=new te,Vr=new te,Wr=new te,gs=new te,Wa=new te,Zo=new te,Jo=new te,xs=new te,dM=[1,0,0,0,1,0,0,0,1];function jc(n,e,t,i,r){for(let s=0,a=n.length-3;s<=a;s+=3){xs.fromArray(n,s);const o=r.x*Math.abs(xs.x)+r.y*Math.abs(xs.y)+r.z*Math.abs(xs.z),l=e.dot(xs),c=t.dot(xs),f=i.dot(xs);if(Math.max(-Math.max(l,c,f),Math.min(l,c,f))>o)return!1}return!0}const hn=new te,Ko=new Ye;let hM=0;class sr extends Bs{constructor(e,t,i=!1){if(super(),Array.isArray(e))throw new TypeError("THREE.BufferAttribute: array should be a Typed Array.");this.isBufferAttribute=!0,Object.defineProperty(this,"id",{value:hM++}),this.name="",this.array=e,this.itemSize=t,this.count=e!==void 0?e.length/t:0,this.normalized=i,this.usage=qm,this.updateRanges=[],this.gpuType=bi,this.version=0,this._normalizationScale=e!==void 0?vc(e):void 0}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.name=e.name,this.array=new e.array.constructor(e.array),this.itemSize=e.itemSize,this.count=e.count,this.normalized=e.normalized,this.usage=e.usage,this.gpuType=e.gpuType,this._normalizationScale=e._normalizationScale,this}copyAt(e,t,i){e*=this.itemSize,i*=t.itemSize;for(let r=0,s=this.itemSize;r<s;r++)this.array[e+r]=t.array[i+r];return this}copyArray(e){return this.array.set(e),this}applyMatrix3(e){if(this.itemSize===2)for(let t=0,i=this.count;t<i;t++)Ko.fromBufferAttribute(this,t),Ko.applyMatrix3(e),this.setXY(t,Ko.x,Ko.y);else if(this.itemSize===3)for(let t=0,i=this.count;t<i;t++)hn.fromBufferAttribute(this,t),hn.applyMatrix3(e),this.setXYZ(t,hn.x,hn.y,hn.z);return this}applyMatrix4(e){for(let t=0,i=this.count;t<i;t++)hn.fromBufferAttribute(this,t),hn.applyMatrix4(e),this.setXYZ(t,hn.x,hn.y,hn.z);return this}applyNormalMatrix(e){for(let t=0,i=this.count;t<i;t++)hn.fromBufferAttribute(this,t),hn.applyNormalMatrix(e),this.setXYZ(t,hn.x,hn.y,hn.z);return this}transformDirection(e){for(let t=0,i=this.count;t<i;t++)hn.fromBufferAttribute(this,t),hn.transformDirection(e),this.setXYZ(t,hn.x,hn.y,hn.z);return this}set(e,t=0){return this.array.set(e,t),this}getComponent(e,t){let i=this.array[e*this.itemSize+t];return this.normalized&&(i=this._denormalize(i)),i}setComponent(e,t,i){return this.normalized&&(i=this._normalize(i)),this.array[e*this.itemSize+t]=i,this}getX(e){let t=this.array[e*this.itemSize];return this.normalized&&(t=this._denormalize(t)),t}setX(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize]=t,this}getY(e){let t=this.array[e*this.itemSize+1];return this.normalized&&(t=this._denormalize(t)),t}setY(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize+1]=t,this}getZ(e){let t=this.array[e*this.itemSize+2];return this.normalized&&(t=this._denormalize(t)),t}setZ(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize+2]=t,this}getW(e){let t=this.array[e*this.itemSize+3];return this.normalized&&(t=this._denormalize(t)),t}setW(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize+3]=t,this}setXY(e,t,i){return e*=this.itemSize,this.normalized&&(t=this._normalize(t),i=this._normalize(i)),this.array[e+0]=t,this.array[e+1]=i,this}setXYZ(e,t,i,r){return e*=this.itemSize,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r)),this.array[e+0]=t,this.array[e+1]=i,this.array[e+2]=r,this}setXYZW(e,t,i,r,s){return e*=this.itemSize,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r),s=this._normalize(s)),this.array[e+0]=t,this.array[e+1]=i,this.array[e+2]=r,this.array[e+3]=s,this}onUpload(e){return this.onUploadCallback=e,this}clone(){return new this.constructor(this.array,this.itemSize).copy(this)}toJSON(){const e={itemSize:this.itemSize,type:this.array.constructor.name,array:Array.from(this.array),normalized:this.normalized};return e.name=this.name,e.usage=this.usage,e.gpuType=this.gpuType,e}dispose(){this.dispatchEvent({type:"dispose"})}_denormalize(e){const t=this._normalizationScale;return t!==void 0?Math.max(e/t,-1):Zm(e,this.array)}_normalize(e){const t=this._normalizationScale;return t!==void 0?Math.round(e*t):Jm(e,this.array)}}class ev extends sr{constructor(e,t,i){super(new Uint16Array(e),t,i)}}class tv extends sr{constructor(e,t,i){super(new Uint32Array(e),t,i)}}class Zt extends sr{constructor(e,t,i){super(new Float32Array(e),t,i)}}const pM=new us,Xa=new te,eu=new te;class Oa{constructor(e=new te,t=-1){this.isSphere=!0,this.center=e,this.radius=t}set(e,t){return this.center.copy(e),this.radius=t,this}setFromPoints(e,t){const i=this.center;t!==void 0?i.copy(t):pM.setFromPoints(e).getCenter(i);let r=0;for(let s=0,a=e.length;s<a;s++)r=Math.max(r,i.distanceToSquared(e[s]));return this.radius=Math.sqrt(r),this}copy(e){return this.center.copy(e.center),this.radius=e.radius,this}isEmpty(){return this.radius<0}makeEmpty(){return this.center.set(0,0,0),this.radius=-1,this}containsPoint(e){return this.radius>=0&&e.distanceToSquared(this.center)<=this.radius*this.radius}distanceToPoint(e){return e.distanceTo(this.center)-this.radius}intersectsSphere(e){if(this.isEmpty()||e.isEmpty())return!1;const t=this.radius+e.radius;return e.center.distanceToSquared(this.center)<=t*t}intersectsBox(e){return e.intersectsSphere(this)}intersectsPlane(e){return Math.abs(e.distanceToPoint(this.center))<=this.radius}clampPoint(e,t){const i=this.center.distanceToSquared(e);return t.copy(e),i>this.radius*this.radius&&(t.sub(this.center).normalize(),t.multiplyScalar(this.radius).add(this.center)),t}getBoundingBox(e){return this.isEmpty()?(e.makeEmpty(),e):(e.set(this.center,this.center),e.expandByScalar(this.radius),e)}applyMatrix4(e){return this.center.applyMatrix4(e),this.radius=this.radius*e.getMaxScaleOnAxis(),this}translate(e){return this.center.add(e),this}expandByPoint(e){if(this.isEmpty())return this.center.copy(e),this.radius=0,this;Xa.subVectors(e,this.center);const t=Xa.lengthSq();if(t>this.radius*this.radius){const i=Math.sqrt(t),r=(i-this.radius)*.5;this.center.addScaledVector(Xa,r/i),this.radius+=r}return this}union(e){return e.isEmpty()?this:this.isEmpty()?(this.copy(e),this):(this.center.equals(e.center)===!0?this.radius=Math.max(this.radius,e.radius):(eu.subVectors(e.center,this.center).setLength(e.radius),this.expandByPoint(Xa.copy(e.center).add(eu)),this.expandByPoint(Xa.copy(e.center).sub(eu))),this)}equals(e){return e.center.equals(this.center)&&e.radius===this.radius}clone(){return new this.constructor().copy(this)}toJSON(){return{radius:this.radius,center:this.center.toArray()}}fromJSON(e){return this.radius=e.radius,this.center.fromArray(e.center),this}}let mM=0;const xi=new zt,tu=new gn,$s=new te,ci=new us,qa=new us,Yi=new te,$o=new te,Qo=new te;class Vn extends Bs{constructor(){super(),this.isBufferGeometry=!0,Object.defineProperty(this,"id",{value:mM++}),this.uuid=cs(),this.name="",this.type="BufferGeometry",this.index=null,this.indirect=null,this.indirectOffset=0,this.attributes={},this.morphAttributes={},this.morphTargetsRelative=!1,this.groups=[],this.boundingBox=null,this.boundingSphere=null,this.drawRange={start:0,count:1/0},this.userData={},this._transformed=!1}getIndex(){return this.index}setIndex(e){return Array.isArray(e)?this.index=new(Z1(e)?tv:ev)(e,1):this.index=e,this}setIndirect(e,t=0){return this.indirect=e,this.indirectOffset=t,this}getIndirect(){return this.indirect}getAttribute(e){return this.attributes[e]}setAttribute(e,t){return this.attributes[e]=t,this}deleteAttribute(e){return delete this.attributes[e],this}hasAttribute(e){return this.attributes[e]!==void 0}addGroup(e,t,i=0){this.groups.push({start:e,count:t,materialIndex:i})}clearGroups(){this.groups=[]}setDrawRange(e,t){this.drawRange.start=e,this.drawRange.count=t}applyMatrix4(e){const t=this.attributes.position;t!==void 0&&(t.applyMatrix4(e),t.needsUpdate=!0);const i=this.attributes.normal;if(i!==void 0){const s=new gt().getNormalMatrix(e);i.applyNormalMatrix(s),i.needsUpdate=!0}const r=this.attributes.tangent;return r!==void 0&&(r.transformDirection(e),r.needsUpdate=!0),this.boundingBox!==null&&this.computeBoundingBox(),this.boundingSphere!==null&&this.computeBoundingSphere(),this._transformed=!0,this}applyQuaternion(e){return xi.makeRotationFromQuaternion(e),this.applyMatrix4(xi),this}rotateX(e){return xi.makeRotationX(e),this.applyMatrix4(xi),this}rotateY(e){return xi.makeRotationY(e),this.applyMatrix4(xi),this}rotateZ(e){return xi.makeRotationZ(e),this.applyMatrix4(xi),this}translate(e,t,i){return xi.makeTranslation(e,t,i),this.applyMatrix4(xi),this}scale(e,t,i){return xi.makeScale(e,t,i),this.applyMatrix4(xi),this}lookAt(e){return tu.lookAt(e),tu.updateMatrix(),this.applyMatrix4(tu.matrix),this}center(){return this.computeBoundingBox(),this.boundingBox.getCenter($s).negate(),this.translate($s.x,$s.y,$s.z),this}setFromPoints(e){const t=this.getAttribute("position");if(t===void 0){const i=[];for(let r=0,s=e.length;r<s;r++){const a=e[r];i.push(a.x,a.y,a.z||0)}this.setAttribute("position",new Zt(i,3))}else{const i=Math.min(e.length,t.count);for(let r=0;r<i;r++){const s=e[r];t.setXYZ(r,s.x,s.y,s.z||0)}e.length>t.count&&vt("BufferGeometry: Buffer size too small for points data. Use .dispose() and create a new geometry."),t.needsUpdate=!0}return this}computeBoundingBox(){this.boundingBox===null&&(this.boundingBox=new us);const e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute){Dt("BufferGeometry.computeBoundingBox(): GLBufferAttribute requires a manual bounding box.",this),this.boundingBox.set(new te(-1/0,-1/0,-1/0),new te(1/0,1/0,1/0));return}if(e!==void 0){if(this.boundingBox.setFromBufferAttribute(e),t)for(let i=0,r=t.length;i<r;i++){const s=t[i];ci.setFromBufferAttribute(s),this.morphTargetsRelative?($o.addVectors(this.boundingBox.min,ci.min),Qo.addVectors(this.boundingBox.max,ci.max),this.boundingBox.expandByPoint($o),this.boundingBox.expandByPoint(Qo)):(this.boundingBox.expandByPoint(ci.min),this.boundingBox.expandByPoint(ci.max))}}else this.boundingBox.makeEmpty();(isNaN(this.boundingBox.min.x)||isNaN(this.boundingBox.min.y)||isNaN(this.boundingBox.min.z))&&Dt('BufferGeometry.computeBoundingBox(): Computed min/max have NaN values. The "position" attribute is likely to have NaN values.',this)}computeBoundingSphere(){this.boundingSphere===null&&(this.boundingSphere=new Oa);const e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute){Dt("BufferGeometry.computeBoundingSphere(): GLBufferAttribute requires a manual bounding sphere.",this),this.boundingSphere.set(new te,1/0);return}if(e){const i=this.boundingSphere.center;if(ci.setFromBufferAttribute(e),t)for(let s=0,a=t.length;s<a;s++){const o=t[s];qa.setFromBufferAttribute(o),this.morphTargetsRelative?($o.addVectors(ci.min,qa.min),Qo.addVectors(ci.max,qa.max),ci.expandByPoint($o),ci.expandByPoint(Qo)):(ci.expandByPoint(qa.min),ci.expandByPoint(qa.max))}ci.getCenter(i);let r=0;for(let s=0,a=e.count;s<a;s++)Yi.fromBufferAttribute(e,s),r=Math.max(r,i.distanceToSquared(Yi));if(t)for(let s=0,a=t.length;s<a;s++){const o=t[s],l=this.morphTargetsRelative;for(let c=0,f=o.count;c<f;c++)Yi.fromBufferAttribute(o,c),l&&($s.fromBufferAttribute(e,c),Yi.add($s)),r=Math.max(r,i.distanceToSquared(Yi))}this.boundingSphere.radius=Math.sqrt(r),isNaN(this.boundingSphere.radius)&&Dt('BufferGeometry.computeBoundingSphere(): Computed radius is NaN. The "position" attribute is likely to have NaN values.',this)}}computeTangents(){const e=this.index,t=this.attributes;if(e===null||t.position===void 0||t.normal===void 0||t.uv===void 0){Dt("BufferGeometry: .computeTangents() failed. Missing required attributes (index, position, normal or uv)");return}const i=t.position,r=t.normal,s=t.uv;let a=this.getAttribute("tangent");(a===void 0||a.count!==i.count)&&(a=new sr(new Float32Array(4*i.count),4),this.setAttribute("tangent",a));const o=[],l=[],c=new Uint8Array(i.count);for(let z=0;z<i.count;z++)o[z]=new te,l[z]=new te;const f=new te,d=new te,h=new te,p=new Ye,v=new Ye,x=new Ye,m=new te,_=new te;function y(z,C,L){c[z]=c[C]=c[L]=1,f.fromBufferAttribute(i,z),d.fromBufferAttribute(i,C),h.fromBufferAttribute(i,L),p.fromBufferAttribute(s,z),v.fromBufferAttribute(s,C),x.fromBufferAttribute(s,L),d.sub(f),h.sub(f),v.sub(p),x.sub(p);const k=1/(v.x*x.y-x.x*v.y);isFinite(k)&&(m.copy(d).multiplyScalar(x.y).addScaledVector(h,-v.y).multiplyScalar(k),_.copy(h).multiplyScalar(v.x).addScaledVector(d,-x.x).multiplyScalar(k),o[z].add(m),o[C].add(m),o[L].add(m),l[z].add(_),l[C].add(_),l[L].add(_))}let w=this.groups;w.length===0&&(w=[{start:0,count:e.count}]);for(let z=0,C=w.length;z<C;++z){const L=w[z],k=L.start,U=L.count;for(let F=k,O=Math.min(e.count,k+U);F<O;F+=3)y(e.getX(F+0),e.getX(F+1),e.getX(F+2))}const S=new te,A=new te,T=new te,g=new te;function E(z){T.fromBufferAttribute(r,z),g.copy(T);const C=o[z];S.copy(C),S.sub(T.multiplyScalar(T.dot(C))).normalize(),S.lengthSq()===0&&(Math.abs(g.x)<.9?S.set(1,0,0):S.set(0,1,0),S.crossVectors(g,S).normalize()),A.crossVectors(g,C);const k=A.dot(l[z])<0?-1:1;a.setXYZW(z,S.x,S.y,S.z,k)}for(let z=0,C=i.count;z<C;++z)c[z]&&E(z);this._transformed=!0}computeVertexNormals(){const e=this.index,t=this.getAttribute("position");if(t!==void 0){let i=this.getAttribute("normal");if(i===void 0||i.count!==t.count)i=new sr(new Float32Array(t.count*3),3),this.setAttribute("normal",i);else for(let h=0,p=i.count;h<p;h++)i.setXYZ(h,0,0,0);const r=new te,s=new te,a=new te,o=new te,l=new te,c=new te,f=new te,d=new te;if(e)for(let h=0,p=e.count;h<p;h+=3){const v=e.getX(h+0),x=e.getX(h+1),m=e.getX(h+2);r.fromBufferAttribute(t,v),s.fromBufferAttribute(t,x),a.fromBufferAttribute(t,m),f.subVectors(a,s),d.subVectors(r,s),f.cross(d),o.fromBufferAttribute(i,v),l.fromBufferAttribute(i,x),c.fromBufferAttribute(i,m),o.add(f),l.add(f),c.add(f),i.setXYZ(v,o.x,o.y,o.z),i.setXYZ(x,l.x,l.y,l.z),i.setXYZ(m,c.x,c.y,c.z)}else for(let h=0,p=t.count;h<p;h+=3)r.fromBufferAttribute(t,h+0),s.fromBufferAttribute(t,h+1),a.fromBufferAttribute(t,h+2),f.subVectors(a,s),d.subVectors(r,s),f.cross(d),i.setXYZ(h+0,f.x,f.y,f.z),i.setXYZ(h+1,f.x,f.y,f.z),i.setXYZ(h+2,f.x,f.y,f.z);this.normalizeNormals(),i.needsUpdate=!0}}normalizeNormals(){const e=this.attributes.normal;for(let t=0,i=e.count;t<i;t++)Yi.fromBufferAttribute(e,t),Yi.normalize(),e.setXYZ(t,Yi.x,Yi.y,Yi.z)}toNonIndexed(){function e(o,l){const c=o.array,f=o.itemSize,d=o.normalized,h=new c.constructor(l.length*f);let p=0,v=0;for(let x=0,m=l.length;x<m;x++){o.isInterleavedBufferAttribute?p=l[x]*o.data.stride+o.offset:p=l[x]*f;for(let _=0;_<f;_++)h[v++]=c[p++]}return new sr(h,f,d)}if(this.index===null)return vt("BufferGeometry.toNonIndexed(): BufferGeometry is already non-indexed."),this;const t=new Vn,i=this.index.array,r=this.attributes;for(const o in r){const l=r[o],c=e(l,i);t.setAttribute(o,c)}const s=this.morphAttributes;for(const o in s){const l=[],c=s[o];for(let f=0,d=c.length;f<d;f++){const h=c[f],p=e(h,i);l.push(p)}t.morphAttributes[o]=l}t.morphTargetsRelative=this.morphTargetsRelative;const a=this.groups;for(let o=0,l=a.length;o<l;o++){const c=a[o];t.addGroup(c.start,c.count,c.materialIndex)}return t}toJSON(){const e={metadata:{version:4.7,type:"BufferGeometry",generator:"BufferGeometry.toJSON"}};if(e.uuid=this.uuid,e.type=this.parameters!==void 0&&this._transformed===!0?"BufferGeometry":this.type,e.name=this.name,Object.keys(this.userData).length>0&&(e.userData=this.userData),this.parameters!==void 0&&this._transformed!==!0){const l=this.parameters;for(const c in l)l[c]!==void 0&&(e[c]=l[c]);return e}e.data={attributes:{}};const t=this.index;t!==null&&(e.data.index={type:t.array.constructor.name,array:Array.prototype.slice.call(t.array)});const i=this.attributes;for(const l in i){const c=i[l];e.data.attributes[l]=c.toJSON(e.data)}const r={};let s=!1;for(const l in this.morphAttributes){const c=this.morphAttributes[l],f=[];for(let d=0,h=c.length;d<h;d++){const p=c[d];f.push(p.toJSON(e.data))}f.length>0&&(r[l]=f,s=!0)}s&&(e.data.morphAttributes=r,e.data.morphTargetsRelative=this.morphTargetsRelative);const a=this.groups;a.length>0&&(e.data.groups=JSON.parse(JSON.stringify(a)));const o=this.boundingSphere;return o!==null&&(e.data.boundingSphere=o.toJSON()),e}clone(){return new this.constructor().copy(this)}copy(e){this.index=null,this.attributes={},this.morphAttributes={},this.groups=[],this.boundingBox=null,this.boundingSphere=null;const t={};this.name=e.name;const i=e.index;i!==null&&this.setIndex(i.clone());const r=e.attributes;for(const c in r){const f=r[c];this.setAttribute(c,f.clone(t))}const s=e.morphAttributes;for(const c in s){const f=[],d=s[c];for(let h=0,p=d.length;h<p;h++)f.push(d[h].clone(t));this.morphAttributes[c]=f}this.morphTargetsRelative=e.morphTargetsRelative;const a=e.groups;for(let c=0,f=a.length;c<f;c++){const d=a[c];this.addGroup(d.start,d.count,d.materialIndex)}const o=e.boundingBox;o!==null&&(this.boundingBox=o.clone());const l=e.boundingSphere;return l!==null&&(this.boundingSphere=l.clone()),this.drawRange.start=e.drawRange.start,this.drawRange.count=e.drawRange.count,this.userData=e.userData,this._transformed=e._transformed,this}dispose(){this.dispatchEvent({type:"dispose"})}}class vM{constructor(e,t){this.isInterleavedBuffer=!0,this.array=e,this.stride=t,this.count=e!==void 0?e.length/t:0,this.usage=qm,this.updateRanges=[],this.version=0,this.uuid=cs()}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.array=new e.array.constructor(e.array),this.count=e.count,this.stride=e.stride,this.usage=e.usage,this}copyAt(e,t,i){e*=this.stride,i*=t.stride;for(let r=0,s=this.stride;r<s;r++)this.array[e+r]=t.array[i+r];return this}set(e,t=0){return this.array.set(e,t),this}clone(e){e.arrayBuffers===void 0&&(e.arrayBuffers={});const t=hh(this.array);e.arrayBuffers[t]===void 0&&(e.arrayBuffers[t]=this.array.slice(0).buffer);const i=new this.array.constructor(e.arrayBuffers[t]),r=new this.constructor(i,this.stride);return r.setUsage(this.usage),r}onUpload(e){return this.onUploadCallback=e,this}toJSON(e){e.arrayBuffers===void 0&&(e.arrayBuffers={});const t=hh(this.array);e.arrayBuffers[t]===void 0&&(e.arrayBuffers[t]=Array.from(new Uint32Array(this.array.slice(0).buffer)));const i={uuid:this.uuid,buffer:t,type:this.array.constructor.name,stride:this.stride};return i.usage=this.usage,i}}function hh(n){return n.buffer._uuid===void 0&&(n.buffer._uuid=cs()),n.byteOffset===0&&n.byteLength===n.buffer.byteLength?n.buffer._uuid:n.buffer._uuid+":"+n.byteOffset+":"+n.byteLength}const Xn=new te;class ic{constructor(e,t,i,r=!1){this.isInterleavedBufferAttribute=!0,this.name="",this.data=e,this.itemSize=t,this.offset=i,this.normalized=r,this._normalizationScale=e!==void 0?vc(e.array):void 0}get count(){return this.data.count}get array(){return this.data.array}set needsUpdate(e){this.data.needsUpdate=e}applyMatrix4(e){for(let t=0,i=this.data.count;t<i;t++)Xn.fromBufferAttribute(this,t),Xn.applyMatrix4(e),this.setXYZ(t,Xn.x,Xn.y,Xn.z);return this}applyNormalMatrix(e){for(let t=0,i=this.count;t<i;t++)Xn.fromBufferAttribute(this,t),Xn.applyNormalMatrix(e),this.setXYZ(t,Xn.x,Xn.y,Xn.z);return this}transformDirection(e){for(let t=0,i=this.count;t<i;t++)Xn.fromBufferAttribute(this,t),Xn.transformDirection(e),this.setXYZ(t,Xn.x,Xn.y,Xn.z);return this}getComponent(e,t){let i=this.array[e*this.data.stride+this.offset+t];return this.normalized&&(i=this._denormalize(i)),i}setComponent(e,t,i){return this.normalized&&(i=this._normalize(i)),this.data.array[e*this.data.stride+this.offset+t]=i,this}setX(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset]=t,this}setY(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset+1]=t,this}setZ(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset+2]=t,this}setW(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset+3]=t,this}getX(e){let t=this.data.array[e*this.data.stride+this.offset];return this.normalized&&(t=this._denormalize(t)),t}getY(e){let t=this.data.array[e*this.data.stride+this.offset+1];return this.normalized&&(t=this._denormalize(t)),t}getZ(e){let t=this.data.array[e*this.data.stride+this.offset+2];return this.normalized&&(t=this._denormalize(t)),t}getW(e){let t=this.data.array[e*this.data.stride+this.offset+3];return this.normalized&&(t=this._denormalize(t)),t}setXY(e,t,i){return e=e*this.data.stride+this.offset,this.normalized&&(t=this._normalize(t),i=this._normalize(i)),this.data.array[e+0]=t,this.data.array[e+1]=i,this}setXYZ(e,t,i,r){return e=e*this.data.stride+this.offset,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r)),this.data.array[e+0]=t,this.data.array[e+1]=i,this.data.array[e+2]=r,this}setXYZW(e,t,i,r,s){return e=e*this.data.stride+this.offset,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r),s=this._normalize(s)),this.data.array[e+0]=t,this.data.array[e+1]=i,this.data.array[e+2]=r,this.data.array[e+3]=s,this}clone(e){if(e===void 0){tc("InterleavedBufferAttribute.clone(): Cloning an interleaved buffer attribute will de-interleave buffer data.");const t=[];for(let i=0;i<this.count;i++){const r=i*this.data.stride+this.offset;for(let s=0;s<this.itemSize;s++)t.push(this.data.array[r+s])}return new sr(new this.array.constructor(t),this.itemSize,this.normalized)}else return e.interleavedBuffers===void 0&&(e.interleavedBuffers={}),e.interleavedBuffers[this.data.uuid]===void 0&&(e.interleavedBuffers[this.data.uuid]=this.data.clone(e)),new ic(e.interleavedBuffers[this.data.uuid],this.itemSize,this.offset,this.normalized)}toJSON(e){if(e===void 0){tc("InterleavedBufferAttribute.toJSON(): Serializing an interleaved buffer attribute will de-interleave buffer data.");const t=[];for(let i=0;i<this.count;i++){const r=i*this.data.stride+this.offset;for(let s=0;s<this.itemSize;s++)t.push(this.data.array[r+s])}return{itemSize:this.itemSize,type:this.array.constructor.name,array:t,normalized:this.normalized}}else return e.interleavedBuffers===void 0&&(e.interleavedBuffers={}),e.interleavedBuffers[this.data.uuid]===void 0&&(e.interleavedBuffers[this.data.uuid]=this.data.toJSON(e)),{isInterleavedBufferAttribute:!0,itemSize:this.itemSize,data:this.data.uuid,offset:this.offset,normalized:this.normalized}}_denormalize(e){const t=this._normalizationScale;return t!==void 0?Math.max(e/t,-1):Zm(e,this.data.array)}_normalize(e){const t=this._normalizationScale;return t!==void 0?Math.round(e*t):Jm(e,this.data.array)}}const nu=new te,_M=new te,gM=new gt;class Yr{constructor(e=new te(1,0,0),t=0){this.isPlane=!0,this.normal=e,this.constant=t}set(e,t){return this.normal.copy(e),this.constant=t,this}setComponents(e,t,i,r){return this.normal.set(e,t,i),this.constant=r,this}setFromNormalAndCoplanarPoint(e,t){return this.normal.copy(e),this.constant=-t.dot(this.normal),this}setFromCoplanarPoints(e,t,i){const r=nu.subVectors(i,t).cross(_M.subVectors(e,t)).normalize();return this.setFromNormalAndCoplanarPoint(r,e),this}copy(e){return this.normal.copy(e.normal),this.constant=e.constant,this}normalize(){const e=1/this.normal.length();return this.normal.multiplyScalar(e),this.constant*=e,this}negate(){return this.constant*=-1,this.normal.negate(),this}distanceToPoint(e){return this.normal.dot(e)+this.constant}distanceToSphere(e){return this.distanceToPoint(e.center)-e.radius}projectPoint(e,t){return t.copy(e).addScaledVector(this.normal,-this.distanceToPoint(e))}intersectLine(e,t,i=!0){const r=e.delta(nu),s=this.normal.dot(r);if(s===0)return this.distanceToPoint(e.start)===0?t.copy(e.start):null;const a=-(e.start.dot(this.normal)+this.constant)/s;return i===!0&&(a<0||a>1)?null:t.copy(e.start).addScaledVector(r,a)}intersectsLine(e){const t=this.distanceToPoint(e.start),i=this.distanceToPoint(e.end);return t<0&&i>0||i<0&&t>0}intersectsBox(e){return e.intersectsPlane(this)}intersectsSphere(e){return e.intersectsPlane(this)}coplanarPoint(e){return e.copy(this.normal).multiplyScalar(-this.constant)}applyMatrix4(e,t){const i=t||gM.getNormalMatrix(e),r=this.coplanarPoint(nu).applyMatrix4(e),s=this.normal.applyMatrix3(i).normalize();return this.constant=-r.dot(s),this}translate(e){return this.constant-=e.dot(this.normal),this}equals(e){return e.normal.equals(this.normal)&&e.constant===this.constant}clone(){return new this.constructor().copy(this)}toJSON(){return{normal:this.normal.toArray(),constant:this.constant}}fromJSON(e){return this.normal.fromArray(e.normal),this.constant=e.constant,this}}let xM=0;class fs extends Bs{constructor(){super(),this.isMaterial=!0,Object.defineProperty(this,"id",{value:xM++}),this.uuid=cs(),this.name="",this.type="Material",this.blending=uo,this.side=Ns,this.vertexColors=!1,this.opacity=1,this.transparent=!1,this.alphaHash=!1,this.blendSrc=ed,this.blendDst=Cm,this.blendEquation=Ss,this.blendSrcAlpha=null,this.blendDstAlpha=null,this.blendEquationAlpha=null,this.blendColor=new wt(0,0,0),this.blendAlpha=0,this.depthFunc=So,this.depthTest=!0,this.depthWrite=!0,this.stencilWriteMask=255,this.stencilFunc=H1,this.stencilRef=0,this.stencilFuncMask=255,this.stencilFail=Dc,this.stencilZFail=Dc,this.stencilZPass=Dc,this.stencilWrite=!1,this.clippingPlanes=null,this.clipIntersection=!1,this.clipShadows=!1,this.shadowSide=null,this.colorWrite=!0,this.precision=null,this.polygonOffset=!1,this.polygonOffsetFactor=0,this.polygonOffsetUnits=0,this.dithering=!1,this.alphaToCoverage=!1,this.premultipliedAlpha=!1,this.forceSinglePass=!1,this.allowOverride=!0,this.visible=!0,this.toneMapped=!0,this.userData={},this.version=0,this._alphaTest=0}get alphaTest(){return this._alphaTest}set alphaTest(e){this._alphaTest>0!=e>0&&this.version++,this._alphaTest=e}onBeforeRender(){}onBeforeCompile(){}customProgramCacheKey(){return this.onBeforeCompile.toString()}setValues(e){if(e!==void 0)for(const t in e){const i=e[t];if(i===void 0){vt(`Material: parameter '${t}' has value of undefined.`);continue}const r=this[t];if(r===void 0){vt(`Material: '${t}' is not a property of THREE.${this.type}.`);continue}r&&r.isColor?r.set(i):r&&r.isVector2&&i&&i.isVector2||r&&r.isEuler&&i&&i.isEuler||r&&r.isVector3&&i&&i.isVector3?r.copy(i):this[t]=i}}toJSON(e){const t=e===void 0||typeof e=="string";t&&(e={textures:{},images:{}});const i={metadata:{version:4.7,type:"Material",generator:"Material.toJSON"}};i.uuid=this.uuid,i.type=this.type,i.blending=this.blending,i.side=this.side,i.shadowSide=this.shadowSide,i.vertexColors=this.vertexColors,i.opacity=this.opacity,i.transparent=this.transparent,i.blendSrc=this.blendSrc,i.blendDst=this.blendDst,i.blendEquation=this.blendEquation,i.blendSrcAlpha=this.blendSrcAlpha,i.blendDstAlpha=this.blendDstAlpha,i.blendEquationAlpha=this.blendEquationAlpha,i.blendColor=this.blendColor.getHex(),i.blendAlpha=this.blendAlpha,i.depthFunc=this.depthFunc,i.depthTest=this.depthTest,i.depthWrite=this.depthWrite,i.colorWrite=this.colorWrite,i.clipIntersection=this.clipIntersection,i.clipShadows=this.clipShadows,i.stencilWriteMask=this.stencilWriteMask,i.stencilFunc=this.stencilFunc,i.stencilRef=this.stencilRef,i.stencilFuncMask=this.stencilFuncMask,i.stencilFail=this.stencilFail,i.stencilZFail=this.stencilZFail,i.stencilZPass=this.stencilZPass,i.stencilWrite=this.stencilWrite,i.polygonOffset=this.polygonOffset,i.polygonOffsetFactor=this.polygonOffsetFactor,i.polygonOffsetUnits=this.polygonOffsetUnits,i.dithering=this.dithering,i.alphaTest=this.alphaTest,i.alphaHash=this.alphaHash,i.alphaToCoverage=this.alphaToCoverage,i.premultipliedAlpha=this.premultipliedAlpha,i.forceSinglePass=this.forceSinglePass,i.allowOverride=this.allowOverride,i.visible=this.visible,i.toneMapped=this.toneMapped,i.name=this.name,this.color&&this.color.isColor&&(i.color=this.color.getHex()),this.roughness!==void 0&&(i.roughness=this.roughness),this.metalness!==void 0&&(i.metalness=this.metalness),this.sheen!==void 0&&(i.sheen=this.sheen),this.sheenColor&&this.sheenColor.isColor&&(i.sheenColor=this.sheenColor.getHex()),this.sheenRoughness!==void 0&&(i.sheenRoughness=this.sheenRoughness),this.emissive&&this.emissive.isColor&&(i.emissive=this.emissive.getHex()),this.emissiveIntensity!==void 0&&(i.emissiveIntensity=this.emissiveIntensity),this.specular&&this.specular.isColor&&(i.specular=this.specular.getHex()),this.specularIntensity!==void 0&&(i.specularIntensity=this.specularIntensity),this.specularColor&&this.specularColor.isColor&&(i.specularColor=this.specularColor.getHex()),this.shininess!==void 0&&(i.shininess=this.shininess),this.clearcoat!==void 0&&(i.clearcoat=this.clearcoat),this.clearcoatRoughness!==void 0&&(i.clearcoatRoughness=this.clearcoatRoughness),this.diffuseRoughness!==void 0&&(i.diffuseRoughness=this.diffuseRoughness),this.diffuseRoughnessMap&&this.diffuseRoughnessMap.isTexture&&(i.diffuseRoughnessMap=this.diffuseRoughnessMap.toJSON(e).uuid),this.clearcoatMap&&this.clearcoatMap.isTexture&&(i.clearcoatMap=this.clearcoatMap.toJSON(e).uuid),this.clearcoatRoughnessMap&&this.clearcoatRoughnessMap.isTexture&&(i.clearcoatRoughnessMap=this.clearcoatRoughnessMap.toJSON(e).uuid),this.clearcoatNormalMap&&this.clearcoatNormalMap.isTexture&&(i.clearcoatNormalMap=this.clearcoatNormalMap.toJSON(e).uuid,i.clearcoatNormalScale=this.clearcoatNormalScale.toArray()),this.sheenColorMap&&this.sheenColorMap.isTexture&&(i.sheenColorMap=this.sheenColorMap.toJSON(e).uuid),this.sheenRoughnessMap&&this.sheenRoughnessMap.isTexture&&(i.sheenRoughnessMap=this.sheenRoughnessMap.toJSON(e).uuid),this.dispersion!==void 0&&(i.dispersion=this.dispersion),this.retroreflectivity!==void 0&&(i.retroreflectivity=this.retroreflectivity),this.iridescence!==void 0&&(i.iridescence=this.iridescence),this.iridescenceIOR!==void 0&&(i.iridescenceIOR=this.iridescenceIOR),this.iridescenceThicknessMinimum!==void 0&&(i.iridescenceThicknessMinimum=this.iridescenceThicknessMinimum),this.iridescenceThicknessMaximum!==void 0&&(i.iridescenceThicknessMaximum=this.iridescenceThicknessMaximum),this.iridescenceMap&&this.iridescenceMap.isTexture&&(i.iridescenceMap=this.iridescenceMap.toJSON(e).uuid),this.iridescenceThicknessMap&&this.iridescenceThicknessMap.isTexture&&(i.iridescenceThicknessMap=this.iridescenceThicknessMap.toJSON(e).uuid),this.anisotropy!==void 0&&(i.anisotropy=this.anisotropy),this.anisotropyRotation!==void 0&&(i.anisotropyRotation=this.anisotropyRotation),this.anisotropyMap&&this.anisotropyMap.isTexture&&(i.anisotropyMap=this.anisotropyMap.toJSON(e).uuid),this.map&&this.map.isTexture&&(i.map=this.map.toJSON(e).uuid),this.matcap&&this.matcap.isTexture&&(i.matcap=this.matcap.toJSON(e).uuid),this.alphaMap&&this.alphaMap.isTexture&&(i.alphaMap=this.alphaMap.toJSON(e).uuid),this.lightMap&&this.lightMap.isTexture&&(i.lightMap=this.lightMap.toJSON(e).uuid,i.lightMapIntensity=this.lightMapIntensity),this.aoMap&&this.aoMap.isTexture&&(i.aoMap=this.aoMap.toJSON(e).uuid,i.aoMapIntensity=this.aoMapIntensity),this.bumpMap&&this.bumpMap.isTexture&&(i.bumpMap=this.bumpMap.toJSON(e).uuid,i.bumpScale=this.bumpScale),this.normalMap&&this.normalMap.isTexture&&(i.normalMap=this.normalMap.toJSON(e).uuid,i.normalMapType=this.normalMapType,i.normalScale=this.normalScale.toArray()),this.displacementMap&&this.displacementMap.isTexture&&(i.displacementMap=this.displacementMap.toJSON(e).uuid,i.displacementScale=this.displacementScale,i.displacementBias=this.displacementBias),this.roughnessMap&&this.roughnessMap.isTexture&&(i.roughnessMap=this.roughnessMap.toJSON(e).uuid),this.metalnessMap&&this.metalnessMap.isTexture&&(i.metalnessMap=this.metalnessMap.toJSON(e).uuid),this.emissiveMap&&this.emissiveMap.isTexture&&(i.emissiveMap=this.emissiveMap.toJSON(e).uuid),this.specularMap&&this.specularMap.isTexture&&(i.specularMap=this.specularMap.toJSON(e).uuid),this.specularIntensityMap&&this.specularIntensityMap.isTexture&&(i.specularIntensityMap=this.specularIntensityMap.toJSON(e).uuid),this.specularColorMap&&this.specularColorMap.isTexture&&(i.specularColorMap=this.specularColorMap.toJSON(e).uuid),this.envMap&&this.envMap.isTexture&&(i.envMap=this.envMap.toJSON(e).uuid,this.combine!==void 0&&(i.combine=this.combine)),this.envMapRotation!==void 0&&(i.envMapRotation=this.envMapRotation.toArray()),this.envMapIntensity!==void 0&&(i.envMapIntensity=this.envMapIntensity),this.reflectivity!==void 0&&(i.reflectivity=this.reflectivity),this.refractionRatio!==void 0&&(i.refractionRatio=this.refractionRatio),this.gradientMap&&this.gradientMap.isTexture&&(i.gradientMap=this.gradientMap.toJSON(e).uuid),this.transmission!==void 0&&(i.transmission=this.transmission),this.transmissionMap&&this.transmissionMap.isTexture&&(i.transmissionMap=this.transmissionMap.toJSON(e).uuid),this.thickness!==void 0&&(i.thickness=this.thickness),this.thicknessMap&&this.thicknessMap.isTexture&&(i.thicknessMap=this.thicknessMap.toJSON(e).uuid),this.attenuationDistance!==void 0&&(i.attenuationDistance=this.attenuationDistance),this.attenuationColor!==void 0&&(i.attenuationColor=this.attenuationColor.getHex()),this.size!==void 0&&(i.size=this.size),this.sizeAttenuation!==void 0&&(i.sizeAttenuation=this.sizeAttenuation),Array.isArray(this.clippingPlanes)&&this.clippingPlanes.length>0&&(i.clippingPlanes=this.clippingPlanes.map(s=>s.toJSON())),this.rotation!==void 0&&(i.rotation=this.rotation),this.depthPacking!==void 0&&(i.depthPacking=this.depthPacking),this.linewidth!==void 0&&(i.linewidth=this.linewidth),this.linecap!==void 0&&(i.linecap=this.linecap),this.linejoin!==void 0&&(i.linejoin=this.linejoin),this.dashSize!==void 0&&(i.dashSize=this.dashSize),this.gapSize!==void 0&&(i.gapSize=this.gapSize),this.scale!==void 0&&(i.scale=this.scale),this.wireframe!==void 0&&(i.wireframe=this.wireframe),this.wireframeLinewidth!==void 0&&(i.wireframeLinewidth=this.wireframeLinewidth),this.wireframeLinecap!==void 0&&(i.wireframeLinecap=this.wireframeLinecap),this.wireframeLinejoin!==void 0&&(i.wireframeLinejoin=this.wireframeLinejoin),this.flatShading!==void 0&&(i.flatShading=this.flatShading),this.fog!==void 0&&(i.fog=this.fog),Object.keys(this.userData).length>0&&(i.userData=this.userData);function r(s){const a=[];for(const o in s){const l=s[o];delete l.metadata,a.push(l)}return a}if(t){const s=r(e.textures),a=r(e.images);s.length>0&&(i.textures=s),a.length>0&&(i.images=a)}return i}fromJSON(e,t){if(e.uuid!==void 0&&(this.uuid=e.uuid),e.name!==void 0&&(this.name=e.name),e.color!==void 0&&this.color!==void 0&&this.color.setHex(e.color),e.roughness!==void 0&&(this.roughness=e.roughness),e.metalness!==void 0&&(this.metalness=e.metalness),e.sheen!==void 0&&(this.sheen=e.sheen),e.sheenColor!==void 0&&(this.sheenColor=new wt().setHex(e.sheenColor)),e.sheenRoughness!==void 0&&(this.sheenRoughness=e.sheenRoughness),e.emissive!==void 0&&this.emissive!==void 0&&this.emissive.setHex(e.emissive),e.specular!==void 0&&this.specular!==void 0&&this.specular.setHex(e.specular),e.specularIntensity!==void 0&&(this.specularIntensity=e.specularIntensity),e.specularColor!==void 0&&this.specularColor!==void 0&&this.specularColor.setHex(e.specularColor),e.shininess!==void 0&&(this.shininess=e.shininess),e.clearcoat!==void 0&&(this.clearcoat=e.clearcoat),e.clearcoatRoughness!==void 0&&(this.clearcoatRoughness=e.clearcoatRoughness),e.diffuseRoughness!==void 0&&(this.diffuseRoughness=e.diffuseRoughness),e.dispersion!==void 0&&(this.dispersion=e.dispersion),e.retroreflectivity!==void 0&&(this.retroreflectivity=e.retroreflectivity),e.iridescence!==void 0&&(this.iridescence=e.iridescence),e.iridescenceIOR!==void 0&&(this.iridescenceIOR=e.iridescenceIOR),e.iridescenceThicknessMinimum!==void 0&&(this.iridescenceThicknessMinimum=e.iridescenceThicknessMinimum),e.iridescenceThicknessMaximum!==void 0&&(this.iridescenceThicknessMaximum=e.iridescenceThicknessMaximum),e.iridescenceThicknessRange!==void 0&&(this.iridescenceThicknessMinimum=e.iridescenceThicknessRange[0],this.iridescenceThicknessMaximum=e.iridescenceThicknessRange[1]),e.transmission!==void 0&&(this.transmission=e.transmission),e.thickness!==void 0&&(this.thickness=e.thickness),e.attenuationDistance!==void 0&&(this.attenuationDistance=e.attenuationDistance===null?1/0:e.attenuationDistance),e.attenuationColor!==void 0&&this.attenuationColor!==void 0&&this.attenuationColor.setHex(e.attenuationColor),e.anisotropy!==void 0&&(this.anisotropy=e.anisotropy),e.anisotropyRotation!==void 0&&(this.anisotropyRotation=e.anisotropyRotation),e.fog!==void 0&&(this.fog=e.fog),e.flatShading!==void 0&&(this.flatShading=e.flatShading),e.blending!==void 0&&(this.blending=e.blending),e.combine!==void 0&&(this.combine=e.combine),e.side!==void 0&&(this.side=e.side),e.shadowSide!==void 0&&(this.shadowSide=e.shadowSide),e.opacity!==void 0&&(this.opacity=e.opacity),e.transparent!==void 0&&(this.transparent=e.transparent),e.alphaTest!==void 0&&(this.alphaTest=e.alphaTest),e.alphaHash!==void 0&&(this.alphaHash=e.alphaHash),e.depthFunc!==void 0&&(this.depthFunc=e.depthFunc),e.depthTest!==void 0&&(this.depthTest=e.depthTest),e.depthWrite!==void 0&&(this.depthWrite=e.depthWrite),e.colorWrite!==void 0&&(this.colorWrite=e.colorWrite),e.clippingPlanes!==void 0&&(this.clippingPlanes=e.clippingPlanes.map(i=>new Yr().fromJSON(i))),e.clipIntersection!==void 0&&(this.clipIntersection=e.clipIntersection),e.clipShadows!==void 0&&(this.clipShadows=e.clipShadows),e.depthPacking!==void 0&&(this.depthPacking=e.depthPacking),e.blendSrc!==void 0&&(this.blendSrc=e.blendSrc),e.blendDst!==void 0&&(this.blendDst=e.blendDst),e.blendEquation!==void 0&&(this.blendEquation=e.blendEquation),e.blendSrcAlpha!==void 0&&(this.blendSrcAlpha=e.blendSrcAlpha),e.blendDstAlpha!==void 0&&(this.blendDstAlpha=e.blendDstAlpha),e.blendEquationAlpha!==void 0&&(this.blendEquationAlpha=e.blendEquationAlpha),e.blendColor!==void 0&&this.blendColor!==void 0&&this.blendColor.setHex(e.blendColor),e.blendAlpha!==void 0&&(this.blendAlpha=e.blendAlpha),e.stencilWriteMask!==void 0&&(this.stencilWriteMask=e.stencilWriteMask),e.stencilFunc!==void 0&&(this.stencilFunc=e.stencilFunc),e.stencilRef!==void 0&&(this.stencilRef=e.stencilRef),e.stencilFuncMask!==void 0&&(this.stencilFuncMask=e.stencilFuncMask),e.stencilFail!==void 0&&(this.stencilFail=e.stencilFail),e.stencilZFail!==void 0&&(this.stencilZFail=e.stencilZFail),e.stencilZPass!==void 0&&(this.stencilZPass=e.stencilZPass),e.stencilWrite!==void 0&&(this.stencilWrite=e.stencilWrite),e.wireframe!==void 0&&(this.wireframe=e.wireframe),e.wireframeLinewidth!==void 0&&(this.wireframeLinewidth=e.wireframeLinewidth),e.wireframeLinecap!==void 0&&(this.wireframeLinecap=e.wireframeLinecap),e.wireframeLinejoin!==void 0&&(this.wireframeLinejoin=e.wireframeLinejoin),e.rotation!==void 0&&(this.rotation=e.rotation),e.linewidth!==void 0&&(this.linewidth=e.linewidth),e.linecap!==void 0&&(this.linecap=e.linecap),e.linejoin!==void 0&&(this.linejoin=e.linejoin),e.dashSize!==void 0&&(this.dashSize=e.dashSize),e.gapSize!==void 0&&(this.gapSize=e.gapSize),e.scale!==void 0&&(this.scale=e.scale),e.polygonOffset!==void 0&&(this.polygonOffset=e.polygonOffset),e.polygonOffsetFactor!==void 0&&(this.polygonOffsetFactor=e.polygonOffsetFactor),e.polygonOffsetUnits!==void 0&&(this.polygonOffsetUnits=e.polygonOffsetUnits),e.dithering!==void 0&&(this.dithering=e.dithering),e.alphaToCoverage!==void 0&&(this.alphaToCoverage=e.alphaToCoverage),e.premultipliedAlpha!==void 0&&(this.premultipliedAlpha=e.premultipliedAlpha),e.forceSinglePass!==void 0&&(this.forceSinglePass=e.forceSinglePass),e.allowOverride!==void 0&&(this.allowOverride=e.allowOverride),e.visible!==void 0&&(this.visible=e.visible),e.toneMapped!==void 0&&(this.toneMapped=e.toneMapped),e.userData!==void 0&&(this.userData=e.userData),e.vertexColors!==void 0&&(typeof e.vertexColors=="number"?this.vertexColors=e.vertexColors>0:this.vertexColors=e.vertexColors),e.size!==void 0&&(this.size=e.size),e.sizeAttenuation!==void 0&&(this.sizeAttenuation=e.sizeAttenuation),e.map!==void 0&&(this.map=t[e.map]||null),e.matcap!==void 0&&(this.matcap=t[e.matcap]||null),e.alphaMap!==void 0&&(this.alphaMap=t[e.alphaMap]||null),e.bumpMap!==void 0&&(this.bumpMap=t[e.bumpMap]||null),e.bumpScale!==void 0&&(this.bumpScale=e.bumpScale),e.normalMap!==void 0&&(this.normalMap=t[e.normalMap]||null),e.normalMapType!==void 0&&(this.normalMapType=e.normalMapType),e.normalScale!==void 0){let i=e.normalScale;Array.isArray(i)===!1&&(i=[i,i]),this.normalScale=new Ye().fromArray(i)}return e.displacementMap!==void 0&&(this.displacementMap=t[e.displacementMap]||null),e.displacementScale!==void 0&&(this.displacementScale=e.displacementScale),e.displacementBias!==void 0&&(this.displacementBias=e.displacementBias),e.roughnessMap!==void 0&&(this.roughnessMap=t[e.roughnessMap]||null),e.metalnessMap!==void 0&&(this.metalnessMap=t[e.metalnessMap]||null),e.emissiveMap!==void 0&&(this.emissiveMap=t[e.emissiveMap]||null),e.emissiveIntensity!==void 0&&(this.emissiveIntensity=e.emissiveIntensity),e.specularMap!==void 0&&(this.specularMap=t[e.specularMap]||null),e.specularIntensityMap!==void 0&&(this.specularIntensityMap=t[e.specularIntensityMap]||null),e.specularColorMap!==void 0&&(this.specularColorMap=t[e.specularColorMap]||null),e.envMap!==void 0&&(this.envMap=t[e.envMap]||null),e.envMapRotation!==void 0&&this.envMapRotation.fromArray(e.envMapRotation),e.envMapIntensity!==void 0&&(this.envMapIntensity=e.envMapIntensity),e.reflectivity!==void 0&&(this.reflectivity=e.reflectivity),e.refractionRatio!==void 0&&(this.refractionRatio=e.refractionRatio),e.lightMap!==void 0&&(this.lightMap=t[e.lightMap]||null),e.lightMapIntensity!==void 0&&(this.lightMapIntensity=e.lightMapIntensity),e.aoMap!==void 0&&(this.aoMap=t[e.aoMap]||null),e.aoMapIntensity!==void 0&&(this.aoMapIntensity=e.aoMapIntensity),e.gradientMap!==void 0&&(this.gradientMap=t[e.gradientMap]||null),e.clearcoatMap!==void 0&&(this.clearcoatMap=t[e.clearcoatMap]||null),e.clearcoatRoughnessMap!==void 0&&(this.clearcoatRoughnessMap=t[e.clearcoatRoughnessMap]||null),e.clearcoatNormalMap!==void 0&&(this.clearcoatNormalMap=t[e.clearcoatNormalMap]||null),e.clearcoatNormalScale!==void 0&&(this.clearcoatNormalScale=new Ye().fromArray(e.clearcoatNormalScale)),e.diffuseRoughnessMap!==void 0&&(this.diffuseRoughnessMap=t[e.diffuseRoughnessMap]||null),e.iridescenceMap!==void 0&&(this.iridescenceMap=t[e.iridescenceMap]||null),e.iridescenceThicknessMap!==void 0&&(this.iridescenceThicknessMap=t[e.iridescenceThicknessMap]||null),e.transmissionMap!==void 0&&(this.transmissionMap=t[e.transmissionMap]||null),e.thicknessMap!==void 0&&(this.thicknessMap=t[e.thicknessMap]||null),e.anisotropyMap!==void 0&&(this.anisotropyMap=t[e.anisotropyMap]||null),e.sheenColorMap!==void 0&&(this.sheenColorMap=t[e.sheenColorMap]||null),e.sheenRoughnessMap!==void 0&&(this.sheenRoughnessMap=t[e.sheenRoughnessMap]||null),this}clone(){return new this.constructor().copy(this)}copy(e){this.name=e.name,this.blending=e.blending,this.side=e.side,this.vertexColors=e.vertexColors,this.opacity=e.opacity,this.transparent=e.transparent,this.blendSrc=e.blendSrc,this.blendDst=e.blendDst,this.blendEquation=e.blendEquation,this.blendSrcAlpha=e.blendSrcAlpha,this.blendDstAlpha=e.blendDstAlpha,this.blendEquationAlpha=e.blendEquationAlpha,this.blendColor.copy(e.blendColor),this.blendAlpha=e.blendAlpha,this.depthFunc=e.depthFunc,this.depthTest=e.depthTest,this.depthWrite=e.depthWrite,this.stencilWriteMask=e.stencilWriteMask,this.stencilFunc=e.stencilFunc,this.stencilRef=e.stencilRef,this.stencilFuncMask=e.stencilFuncMask,this.stencilFail=e.stencilFail,this.stencilZFail=e.stencilZFail,this.stencilZPass=e.stencilZPass,this.stencilWrite=e.stencilWrite;const t=e.clippingPlanes;let i=null;if(t!==null){const r=t.length;i=new Array(r);for(let s=0;s!==r;++s)i[s]=t[s].clone()}return this.clippingPlanes=i,this.clipIntersection=e.clipIntersection,this.clipShadows=e.clipShadows,this.shadowSide=e.shadowSide,this.colorWrite=e.colorWrite,this.precision=e.precision,this.polygonOffset=e.polygonOffset,this.polygonOffsetFactor=e.polygonOffsetFactor,this.polygonOffsetUnits=e.polygonOffsetUnits,this.dithering=e.dithering,this.alphaTest=e.alphaTest,this.alphaHash=e.alphaHash,this.alphaToCoverage=e.alphaToCoverage,this.premultipliedAlpha=e.premultipliedAlpha,this.forceSinglePass=e.forceSinglePass,this.allowOverride=e.allowOverride,this.visible=e.visible,this.toneMapped=e.toneMapped,this.userData=JSON.parse(JSON.stringify(e.userData)),this}dispose(){this.dispatchEvent({type:"dispose"})}set needsUpdate(e){e===!0&&this.version++}}class nv extends fs{constructor(e){super(),this.isSpriteMaterial=!0,this.type="SpriteMaterial",this.color=new wt(16777215),this.map=null,this.alphaMap=null,this.rotation=0,this.sizeAttenuation=!0,this.transparent=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.rotation=e.rotation,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}}let Qs;const Ya=new te,js=new te,ea=new te,ta=new Ye,Za=new Ye,iv=new zt,jo=new te,Ja=new te,el=new te,ph=new Ye,iu=new Ye,mh=new Ye;class MM extends gn{constructor(e=new nv){if(super(),this.isSprite=!0,this.type="Sprite",Qs===void 0){Qs=new Vn;const t=new Float32Array([-.5,-.5,0,0,0,.5,-.5,0,1,0,.5,.5,0,1,1,-.5,.5,0,0,1]),i=new vM(t,5);Qs.setIndex([0,1,2,0,2,3]),Qs.setAttribute("position",new ic(i,3,0,!1)),Qs.setAttribute("uv",new ic(i,2,3,!1))}this.geometry=Qs,this.material=e,this.center=new Ye(.5,.5),this.count=1}intersectsFrustum(e){return e.intersectsSprite(this)}raycast(e,t){e.camera===null&&Dt('Sprite: "Raycaster.camera" needs to be set in order to raycast against sprites.'),js.setFromMatrixScale(this.matrixWorld),iv.copy(e.camera.matrixWorld),this.modelViewMatrix.multiplyMatrices(e.camera.matrixWorldInverse,this.matrixWorld),ea.setFromMatrixPosition(this.modelViewMatrix),e.camera.isPerspectiveCamera&&this.material.sizeAttenuation===!1&&js.multiplyScalar(-ea.z);const i=this.material.rotation;let r,s;i!==0&&(s=Math.cos(i),r=Math.sin(i));const a=this.center;tl(jo.set(-.5,-.5,0),ea,a,js,r,s),tl(Ja.set(.5,-.5,0),ea,a,js,r,s),tl(el.set(.5,.5,0),ea,a,js,r,s),ph.set(0,0),iu.set(1,0),mh.set(1,1);let o=e.ray.intersectTriangle(jo,Ja,el,!1,Ya);if(o===null&&(tl(Ja.set(-.5,.5,0),ea,a,js,r,s),iu.set(0,1),o=e.ray.intersectTriangle(jo,el,Ja,!1,Ya),o===null))return;const l=e.ray.origin.distanceTo(Ya);l<e.near||l>e.far||t.push({distance:l,point:Ya.clone(),uv:Er.getInterpolation(Ya,jo,Ja,el,ph,iu,mh,new Ye),face:null,object:this})}copy(e,t){return super.copy(e,t),e.center!==void 0&&this.center.copy(e.center),this.material=e.material,this.count=e.count,this}toJSON(e){const t=super.toJSON(e);return t.object.center=this.center.toArray(),t.object.count=this.count,t}}function tl(n,e,t,i,r,s){ta.subVectors(n,t).addScalar(.5).multiply(i),r!==void 0?(Za.x=s*ta.x-r*ta.y,Za.y=r*ta.x+s*ta.y):Za.copy(ta),n.copy(e),n.x+=Za.x,n.y+=Za.y,n.applyMatrix4(iv)}const yr=new te,ru=new te,nl=new te,il=new te;class rv{constructor(e=new te,t=new te(0,0,-1)){this.origin=e,this.direction=t}set(e,t){return this.origin.copy(e),this.direction.copy(t),this}copy(e){return this.origin.copy(e.origin),this.direction.copy(e.direction),this}at(e,t){return t.copy(this.origin).addScaledVector(this.direction,e)}lookAt(e){return this.direction.copy(e).sub(this.origin).normalize(),this}recast(e){return this.origin.copy(this.at(e,yr)),this}closestPointToPoint(e,t){t.subVectors(e,this.origin);const i=t.dot(this.direction);return i<0?t.copy(this.origin):t.copy(this.origin).addScaledVector(this.direction,i)}distanceToPoint(e){return Math.sqrt(this.distanceSqToPoint(e))}distanceSqToPoint(e){const t=yr.subVectors(e,this.origin).dot(this.direction);return t<0?this.origin.distanceToSquared(e):(yr.copy(this.origin).addScaledVector(this.direction,t),yr.distanceToSquared(e))}distanceSqToSegment(e,t,i,r){ru.copy(e).add(t).multiplyScalar(.5),nl.copy(t).sub(e).normalize(),il.copy(this.origin).sub(ru);const s=e.distanceTo(t)*.5,a=-this.direction.dot(nl),o=il.dot(this.direction),l=-il.dot(nl),c=il.lengthSq(),f=Math.abs(1-a*a);let d,h,p,v;if(f>0)if(d=a*l-o,h=a*o-l,v=s*f,d>=0)if(h>=-v)if(h<=v){const x=1/f;d*=x,h*=x,p=d*(d+a*h+2*o)+h*(a*d+h+2*l)+c}else h=s,d=Math.max(0,-(a*h+o)),p=-d*d+h*(h+2*l)+c;else h=-s,d=Math.max(0,-(a*h+o)),p=-d*d+h*(h+2*l)+c;else h<=-v?(d=Math.max(0,-(-a*s+o)),h=d>0?-s:Math.min(Math.max(-s,-l),s),p=-d*d+h*(h+2*l)+c):h<=v?(d=0,h=Math.min(Math.max(-s,-l),s),p=h*(h+2*l)+c):(d=Math.max(0,-(a*s+o)),h=d>0?s:Math.min(Math.max(-s,-l),s),p=-d*d+h*(h+2*l)+c);else h=a>0?-s:s,d=Math.max(0,-(a*h+o)),p=-d*d+h*(h+2*l)+c;return i&&i.copy(this.origin).addScaledVector(this.direction,d),r&&r.copy(ru).addScaledVector(nl,h),p}intersectSphere(e,t){if(e.radius<0)return null;yr.subVectors(e.center,this.origin);const i=yr.dot(this.direction),r=yr.dot(yr)-i*i,s=e.radius*e.radius;if(r>s)return null;const a=Math.sqrt(s-r),o=i-a,l=i+a;return l<0?null:o<0?this.at(l,t):this.at(o,t)}intersectsSphere(e){return e.radius<0?!1:this.distanceSqToPoint(e.center)<=e.radius*e.radius}distanceToPlane(e){const t=e.normal.dot(this.direction);if(t===0)return e.distanceToPoint(this.origin)===0?0:null;const i=-(this.origin.dot(e.normal)+e.constant)/t;return i>=0?i:null}intersectPlane(e,t){const i=this.distanceToPlane(e);return i===null?null:this.at(i,t)}intersectsPlane(e){const t=e.distanceToPoint(this.origin);return t===0||e.normal.dot(this.direction)*t<0}intersectBox(e,t){let i,r,s,a,o,l;const c=1/this.direction.x,f=1/this.direction.y,d=1/this.direction.z,h=this.origin;return c>=0?(i=(e.min.x-h.x)*c,r=(e.max.x-h.x)*c):(i=(e.max.x-h.x)*c,r=(e.min.x-h.x)*c),f>=0?(s=(e.min.y-h.y)*f,a=(e.max.y-h.y)*f):(s=(e.max.y-h.y)*f,a=(e.min.y-h.y)*f),i>a||s>r||((s>i||isNaN(i))&&(i=s),(a<r||isNaN(r))&&(r=a),d>=0?(o=(e.min.z-h.z)*d,l=(e.max.z-h.z)*d):(o=(e.max.z-h.z)*d,l=(e.min.z-h.z)*d),i>l||o>r)||((o>i||i!==i)&&(i=o),(l<r||r!==r)&&(r=l),r<0)?null:this.at(i>=0?i:r,t)}intersectsBox(e){return this.intersectBox(e,yr)!==null}intersectTriangle(e,t,i,r,s){const a=this.origin,o=this.direction,l=o.x,c=o.y,f=o.z,d=e.x-a.x,h=e.y-a.y,p=e.z-a.z,v=t.x-a.x,x=t.y-a.y,m=t.z-a.z,_=i.x-a.x,y=i.y-a.y,w=i.z-a.z,S=Math.abs(l),A=Math.abs(c),T=Math.abs(f);let g,E,z,C,L,k,U,F,O,K,W,oe;if(S>=A&&S>=T?(z=l,k=d,O=v,oe=_,l>=0?(g=c,E=f,C=h,L=p,U=x,F=m,K=y,W=w):(g=f,E=c,C=p,L=h,U=m,F=x,K=w,W=y)):A>=T?(z=c,k=h,O=x,oe=y,c>=0?(g=f,E=l,C=p,L=d,U=m,F=v,K=w,W=_):(g=l,E=f,C=d,L=p,U=v,F=m,K=_,W=w)):(z=f,k=p,O=m,oe=w,f>=0?(g=l,E=c,C=d,L=h,U=v,F=x,K=_,W=y):(g=c,E=l,C=h,L=d,U=x,F=v,K=y,W=_)),z===0)return null;const $=g/z,re=E/z,ve=1/z,Ie=C-$*k,Se=L-re*k,B=U-$*O,le=F-re*O,he=K-$*oe,Me=W-re*oe,H=he*le-Me*B,ee=Ie*Me-Se*he,X=B*Se-le*Ie;if(r){if(H<0||ee<0||X<0)return null}else if((H<0||ee<0||X<0)&&(H>0||ee>0||X>0))return null;const ne=H+ee+X;if(ne===0)return null;const q=ve*(H*k+ee*O+X*oe);return(ne>0?q<0:q>0)?null:this.at(q/ne,s)}applyMatrix4(e){return this.origin.applyMatrix4(e),this.direction.transformDirection(e),this}equals(e){return e.origin.equals(this.origin)&&e.direction.equals(this.direction)}clone(){return new this.constructor().copy(this)}}class ki extends fs{constructor(e){super(),this.isMeshBasicMaterial=!0,this.type="MeshBasicMaterial",this.color=new wt(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new zr,this.combine=td,this.reflectivity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.fog=e.fog,this}}const vh=new zt,Ms=new rv,rl=new Oa,_h=new te,sl=new te,al=new te,ol=new te,gh=new te,xh=new te,Mh=new te,ll=new Ye,cl=new Ye,ul=new Ye,su=new tn,fl=new tn,yh=new te,dl=new te;class Cn extends gn{constructor(e=new Vn,t=new ki){super(),this.isMesh=!0,this.type="Mesh",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.count=1,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0?this.morphTargetInfluences=e.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,e.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this.count=e.count,this}updateMorphTargets(){const t=this.geometry.morphAttributes,i=Object.keys(t);if(i.length>0){const r=t[i[0]];if(r!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let s=0,a=r.length;s<a;s++){const o=r[s].name||String(s);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=s}}}}getVertexPosition(e,t){return this.getVertexAttribute("position",e,t)}getVertexAttribute(e,t,i){const r=this.geometry,s=r.attributes[e],a=r.morphAttributes[e],o=r.morphTargetsRelative;i.fromBufferAttribute(s,t);const l=this.morphTargetInfluences;if(a&&l){fl.setScalar(0);for(let c=0,f=a.length;c<f;c++){const d=l[c];d!==0&&(su.fromBufferAttribute(a[c],t),o?fl.addScaledVector(su,d):fl.addScaledVector(su.sub(i),d))}i.add(fl)}return i}intersectsFrustum(e){return e.intersectsObject(this)}raycast(e,t){const i=this.geometry,r=this.material,s=this.matrixWorld;r!==void 0&&(i.boundingSphere===null&&i.computeBoundingSphere(),rl.copy(i.boundingSphere),rl.applyMatrix4(s),Ms.copy(e.ray).recast(e.near),!(rl.containsPoint(Ms.origin)===!1&&(Ms.intersectSphere(rl,_h)===null||Ms.origin.distanceToSquared(_h)>(e.far-e.near)**2))&&(vh.copy(s).invert(),Ms.copy(e.ray).applyMatrix4(vh),!(i.boundingBox!==null&&Ms.intersectsBox(i.boundingBox)===!1)&&this._computeIntersections(e,t,Ms)))}_computeIntersections(e,t,i){let r;const s=this.geometry,a=this.material,o=s.index,l=s.attributes.position,c=s.attributes.uv,f=s.attributes.uv1,d=s.attributes.normal,h=s.groups,p=s.drawRange;if(o!==null)if(Array.isArray(a))for(let v=0,x=h.length;v<x;v++){const m=h[v],_=a[m.materialIndex],y=Math.max(m.start,p.start),w=Math.min(o.count,Math.min(m.start+m.count,p.start+p.count));for(let S=y,A=w;S<A;S+=3){const T=o.getX(S),g=o.getX(S+1),E=o.getX(S+2);r=hl(this,_,e,i,c,f,d,T,g,E),r&&(r.faceIndex=Math.floor(S/3),r.face.materialIndex=m.materialIndex,t.push(r))}}else{const v=Math.max(0,p.start),x=Math.min(o.count,p.start+p.count);for(let m=v,_=x;m<_;m+=3){const y=o.getX(m),w=o.getX(m+1),S=o.getX(m+2);r=hl(this,a,e,i,c,f,d,y,w,S),r&&(r.faceIndex=Math.floor(m/3),t.push(r))}}else if(l!==void 0)if(Array.isArray(a))for(let v=0,x=h.length;v<x;v++){const m=h[v],_=a[m.materialIndex],y=Math.max(m.start,p.start),w=Math.min(l.count,Math.min(m.start+m.count,p.start+p.count));for(let S=y,A=w;S<A;S+=3){const T=S,g=S+1,E=S+2;r=hl(this,_,e,i,c,f,d,T,g,E),r&&(r.faceIndex=Math.floor(S/3),r.face.materialIndex=m.materialIndex,t.push(r))}}else{const v=Math.max(0,p.start),x=Math.min(l.count,p.start+p.count);for(let m=v,_=x;m<_;m+=3){const y=m,w=m+1,S=m+2;r=hl(this,a,e,i,c,f,d,y,w,S),r&&(r.faceIndex=Math.floor(m/3),t.push(r))}}}}function yM(n,e,t,i,r,s,a,o){let l;if(e.side===Kn?l=i.intersectTriangle(a,s,r,!0,o):l=i.intersectTriangle(r,s,a,e.side===Ns,o),l===null)return null;dl.copy(o),dl.applyMatrix4(n.matrixWorld);const c=t.ray.origin.distanceTo(dl);return c<t.near||c>t.far?null:{distance:c,point:dl.clone(),object:n}}function hl(n,e,t,i,r,s,a,o,l,c){n.getVertexAttribute("position",o,sl),n.getVertexAttribute("position",l,al),n.getVertexAttribute("position",c,ol);const f=yM(n,e,t,i,sl,al,ol,yh);if(f){const d=new te;Er.getBarycoord(yh,sl,al,ol,d),r&&(n.getVertexAttribute("uv",o,ll),n.getVertexAttribute("uv",l,cl),n.getVertexAttribute("uv",c,ul),f.uv=new Ye().addScaledVector(ll,d.x).addScaledVector(cl,d.y).addScaledVector(ul,d.z)),s&&(n.getVertexAttribute("uv1",o,ll),n.getVertexAttribute("uv1",l,cl),n.getVertexAttribute("uv1",c,ul),f.uv1=new Ye().addScaledVector(ll,d.x).addScaledVector(cl,d.y).addScaledVector(ul,d.z)),a&&(n.getVertexAttribute("normal",o,gh),n.getVertexAttribute("normal",l,xh),n.getVertexAttribute("normal",c,Mh),f.normal=new te().addScaledVector(gh,d.x).addScaledVector(xh,d.y).addScaledVector(Mh,d.z),f.normal.dot(i.direction)>0&&f.normal.multiplyScalar(-1));const h={a:o,b:l,c,normal:new te,materialIndex:0};Er.getNormal(sl,al,ol,h.normal),f.face=h,f.barycoord=d}return f}class sv extends kn{constructor(e=null,t=1,i=1,r,s,a,o,l,c=ln,f=ln,d,h){super(null,a,o,l,c,f,r,s,d,h),this.isDataTexture=!0,this.image={data:e,width:t,height:i},this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}}class Sh extends sr{constructor(e,t,i,r=1){super(e,t,i),this.isInstancedBufferAttribute=!0,this.meshPerAttribute=r}copy(e){return super.copy(e),this.meshPerAttribute=e.meshPerAttribute,this}toJSON(){const e=super.toJSON();return e.meshPerAttribute=this.meshPerAttribute,e.isInstancedBufferAttribute=!0,e}}const na=new zt,bh=new zt,pl=[],wh=new us,SM=new zt,Ka=new Cn,$a=new Oa;class av extends Cn{constructor(e,t,i){super(e,t),this.isInstancedMesh=!0,this.instanceMatrix=new Sh(new Float32Array(i*16),16),this.instanceColor=null,this.morphTexture=null,this.previousMorphTexture=null,this.count=i,this.boundingBox=null,this.boundingSphere=null;for(let r=0;r<i;r++)this.setMatrixAt(r,SM)}computeBoundingBox(){const e=this.geometry,t=this.count;this.boundingBox===null&&(this.boundingBox=new us),e.boundingBox===null&&e.computeBoundingBox(),this.boundingBox.makeEmpty();for(let i=0;i<t;i++)this.getMatrixAt(i,na),wh.copy(e.boundingBox).applyMatrix4(na),this.boundingBox.union(wh)}computeBoundingSphere(){const e=this.geometry,t=this.count;this.boundingSphere===null&&(this.boundingSphere=new Oa),e.boundingSphere===null&&e.computeBoundingSphere(),this.boundingSphere.makeEmpty();for(let i=0;i<t;i++)this.getMatrixAt(i,na),$a.copy(e.boundingSphere).applyMatrix4(na),this.boundingSphere.union($a)}copy(e,t){return super.copy(e,t),this.instanceMatrix.copy(e.instanceMatrix),this.morphTexture=e.morphTexture!==null?e.morphTexture.clone():null,this.instanceColor=e.instanceColor!==null?e.instanceColor.clone():null,this.count=e.count,this.boundingBox=e.boundingBox!==null?e.boundingBox.clone():null,this.boundingSphere=e.boundingSphere!==null?e.boundingSphere.clone():null,this}getColorAt(e,t){return this.instanceColor===null?t.setRGB(1,1,1):t.fromArray(this.instanceColor.array,e*3)}getMatrixAt(e,t){return t.fromArray(this.instanceMatrix.array,e*16)}getMorphAt(e,t){const i=t.morphTargetInfluences,r=this.morphTexture.source.data.data,s=i.length+1,a=e*s+1;for(let o=0;o<i.length;o++)i[o]=r[a+o]}raycast(e,t){const i=this.matrixWorld,r=this.count;if(Ka.geometry=this.geometry,Ka.material=this.material,Ka.material!==void 0&&(this.boundingSphere===null&&this.computeBoundingSphere(),$a.copy(this.boundingSphere),$a.applyMatrix4(i),e.ray.intersectsSphere($a)!==!1))for(let s=0;s<r;s++){this.getMatrixAt(s,na),bh.multiplyMatrices(i,na),Ka.matrixWorld=bh,Ka.raycast(e,pl);for(let a=0,o=pl.length;a<o;a++){const l=pl[a];l.instanceId=s,l.object=this,t.push(l)}pl.length=0}}setColorAt(e,t){return this.instanceColor===null&&(this.instanceColor=new Sh(new Float32Array(this.instanceMatrix.count*3).fill(1),3)),t.toArray(this.instanceColor.array,e*3),this}setMatrixAt(e,t){return t.toArray(this.instanceMatrix.array,e*16),this}setMorphAt(e,t){const i=t.morphTargetInfluences,r=i.length+1;this.morphTexture===null&&(this.morphTexture=new sv(new Float32Array(r*this.count),r,this.count,ad,bi));const s=this.morphTexture.source.data.data;let a=0;for(let c=0;c<i.length;c++)a+=i[c];const o=this.geometry.morphTargetsRelative?1:1-a,l=r*e;return s[l]=o,s.set(i,l+1),this}updateMorphTargets(){}dispose(){super.dispose(),this.instanceMatrix.dispose(),this.instanceColor!==null&&this.instanceColor.dispose(),this.morphTexture!==null&&(this.morphTexture.dispose(),this.morphTexture=null),this.previousMorphTexture!==null&&(this.previousMorphTexture.dispose(),this.previousMorphTexture=null)}}const ys=new Oa,bM=new Ye(.5,.5),ml=new te;class Eo{constructor(e=new Yr,t=new Yr,i=new Yr,r=new Yr,s=new Yr,a=new Yr){this.planes=[e,t,i,r,s,a]}set(e,t,i,r,s,a){const o=this.planes;return o[0].copy(e),o[1].copy(t),o[2].copy(i),o[3].copy(r),o[4].copy(s),o[5].copy(a),this}copy(e){const t=this.planes;for(let i=0;i<6;i++)t[i].copy(e.planes[i]);return this}setFromProjectionMatrix(e,t=Gi,i=!1){const r=this.planes,s=e.elements,a=s[0],o=s[1],l=s[2],c=s[3],f=s[4],d=s[5],h=s[6],p=s[7],v=s[8],x=s[9],m=s[10],_=s[11],y=s[12],w=s[13],S=s[14],A=s[15];if(r[0].setComponents(c-a,p-f,_-v,A-y).normalize(),r[1].setComponents(c+a,p+f,_+v,A+y).normalize(),r[2].setComponents(c+o,p+d,_+x,A+w).normalize(),r[3].setComponents(c-o,p-d,_-x,A-w).normalize(),i)r[4].setComponents(l,h,m,S).normalize(),r[5].setComponents(c-l,p-h,_-m,A-S).normalize();else if(r[4].setComponents(c-l,p-h,_-m,A-S).normalize(),t===Gi)r[5].setComponents(c+l,p+h,_+m,A+S).normalize();else if(t===wo)r[5].setComponents(l,h,m,S).normalize();else throw new Error("THREE.Frustum.setFromProjectionMatrix(): Invalid coordinate system: "+t);return this}intersectsObject(e){if(e.boundingSphere!==void 0)e.boundingSphere===null&&e.computeBoundingSphere(),ys.copy(e.boundingSphere).applyMatrix4(e.matrixWorld);else{const t=e.geometry;t.boundingSphere===null&&t.computeBoundingSphere(),ys.copy(t.boundingSphere).applyMatrix4(e.matrixWorld)}return this.intersectsSphere(ys)}intersectsSprite(e){ys.center.set(0,0,0);const t=bM.distanceTo(e.center);return ys.radius=.7071067811865476+t,ys.applyMatrix4(e.matrixWorld),this.intersectsSphere(ys)}intersectsSphere(e){const t=this.planes,i=e.center,r=-e.radius;for(let s=0;s<6;s++)if(t[s].distanceToPoint(i)<r)return!1;return!0}intersectsBox(e){const t=this.planes;for(let i=0;i<6;i++){const r=t[i];if(ml.x=r.normal.x>0?e.max.x:e.min.x,ml.y=r.normal.y>0?e.max.y:e.min.y,ml.z=r.normal.z>0?e.max.z:e.min.z,r.distanceToPoint(ml)<0)return!1}return!0}containsPoint(e){const t=this.planes;for(let i=0;i<6;i++)if(t[i].distanceToPoint(e)<0)return!1;return!0}clone(){return new this.constructor().copy(this)}}const Eh=new zt;class fd{constructor(){this.coordinateSystem=Gi,this._frustums=[],this._count=0}setFromArrayCamera(e){const t=e.cameras,i=this._frustums;for(let r=0;r<t.length;r++){const s=t[r];Eh.multiplyMatrices(s.projectionMatrix,s.matrixWorldInverse),i[r]===void 0&&(i[r]=new Eo),i[r].setFromProjectionMatrix(Eh,s.coordinateSystem,s.reversedDepth)}return this._count=t.length,this}getFrustum(e){return this._frustums[e]}intersectsObject(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsObject(e))return!0;return!1}intersectsSprite(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsSprite(e))return!0;return!1}intersectsSphere(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsSphere(e))return!0;return!1}intersectsBox(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsBox(e))return!0;return!1}containsPoint(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].containsPoint(e))return!0;return!1}copy(e){this.coordinateSystem=e.coordinateSystem;const t=this._frustums,i=e._frustums;for(let r=0;r<e._count;r++)t[r]===void 0&&(t[r]=new Eo),t[r].copy(i[r]);return this._count=e._count,this}clone(){return new fd().copy(this)}}class ov extends fs{constructor(e){super(),this.isPointsMaterial=!0,this.type="PointsMaterial",this.color=new wt(16777215),this.map=null,this.alphaMap=null,this.size=1,this.sizeAttenuation=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.size=e.size,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}}const Th=new zt,yf=new rv,vl=new Oa,_l=new te;class wM extends gn{constructor(e=new Vn,t=new ov){super(),this.isPoints=!0,this.type="Points",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0?this.morphTargetInfluences=e.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,e.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}intersectsFrustum(e){return e.intersectsObject(this)}raycast(e,t){const i=this.geometry,r=this.matrixWorld,s=e.params.Points.threshold,a=i.drawRange;if(i.boundingSphere===null&&i.computeBoundingSphere(),vl.copy(i.boundingSphere),vl.applyMatrix4(r),vl.radius+=s,e.ray.intersectsSphere(vl)===!1)return;Th.copy(r).invert(),yf.copy(e.ray).applyMatrix4(Th);const o=s/r.getMaxScaleOnAxis(),l=o*o,c=i.index,d=i.attributes.position;if(c!==null){const h=Math.max(0,a.start),p=Math.min(c.count,a.start+a.count);for(let v=h,x=p;v<x;v++){const m=c.getX(v);_l.fromBufferAttribute(d,m),Ah(_l,m,l,r,e,t,this)}}else{const h=Math.max(0,a.start),p=Math.min(d.count,a.start+a.count);for(let v=h,x=p;v<x;v++)_l.fromBufferAttribute(d,v),Ah(_l,v,l,r,e,t,this)}}updateMorphTargets(){const t=this.geometry.morphAttributes,i=Object.keys(t);if(i.length>0){const r=t[i[0]];if(r!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let s=0,a=r.length;s<a;s++){const o=r[s].name||String(s);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=s}}}}}function Ah(n,e,t,i,r,s,a){const o=yf.distanceSqToPoint(n);if(o<t){const l=new te;yf.closestPointToPoint(n,l),l.applyMatrix4(i);const c=r.ray.origin.distanceTo(l);if(c<r.near||c>r.far)return;s.push({distance:c,distanceToRay:Math.sqrt(o),point:l,index:e,face:null,faceIndex:null,barycoord:null,object:a})}}class lv extends kn{constructor(e=[],t=os,i,r,s,a,o,l,c,f){super(e,t,i,r,s,a,o,l,c,f),this.isCubeTexture=!0,this.flipY=!1}get images(){return this.image}set images(e){this.image=e}}class dd extends kn{constructor(e,t,i,r,s,a,o,l,c){super(e,t,i,r,s,a,o,l,c),this.isCanvasTexture=!0,this.needsUpdate=!0}}class Ea extends kn{constructor(e,t,i=fr,r,s,a,o=ln,l=ln,c,f=Or,d=1){if(f!==Or&&f!==wr)throw new Error("THREE.DepthTexture: format must be either THREE.DepthFormat or THREE.DepthStencilFormat");const h={width:e,height:t,depth:d};super(h,r,s,a,o,l,f,i,c),this.isDepthTexture=!0,this.flipY=!1,this.generateMipmaps=!1,this.compareFunction=null}copy(e){return super.copy(e),this.source=new ud(Object.assign({},e.image)),this.compareFunction=e.compareFunction,this}toJSON(e){const t=super.toJSON(e);return t.compareFunction=this.compareFunction,t}}class cv extends Ea{constructor(e,t=fr,i=os,r,s,a=ln,o=ln,l,c=Or){const f={width:e,height:e,depth:1},d=[f,f,f,f,f,f];super(e,e,t,i,r,s,a,o,l,c),this.image=d,this.isCubeDepthTexture=!0,this.isCubeTexture=!0}get images(){return this.image}set images(e){this.image=e}}class uv extends kn{constructor(e=null){super(),this.sourceTexture=e,this.isExternalTexture=!0}copy(e){return super.copy(e),this.sourceTexture=e.sourceTexture,this}}class Zn extends Vn{constructor(e=1,t=1,i=1,r=1,s=1,a=1){super(),this.type="BoxGeometry",this.parameters={width:e,height:t,depth:i,widthSegments:r,heightSegments:s,depthSegments:a};const o=this;r=Math.floor(r),s=Math.floor(s),a=Math.floor(a);const l=[],c=[],f=[],d=[];let h=0,p=0;v("z","y","x",-1,-1,i,t,e,a,s,0),v("z","y","x",1,-1,i,t,-e,a,s,1),v("x","z","y",1,1,e,i,t,r,a,2),v("x","z","y",1,-1,e,i,-t,r,a,3),v("x","y","z",1,-1,e,t,i,r,s,4),v("x","y","z",-1,-1,e,t,-i,r,s,5),this.setIndex(l),this.setAttribute("position",new Zt(c,3)),this.setAttribute("normal",new Zt(f,3)),this.setAttribute("uv",new Zt(d,2));function v(x,m,_,y,w,S,A,T,g,E,z){const C=S/g,L=A/E,k=S/2,U=A/2,F=T/2,O=g+1,K=E+1;let W=0,oe=0;const $=new te;for(let re=0;re<K;re++){const ve=re*L-U;for(let Ie=0;Ie<O;Ie++){const Se=Ie*C-k;$[x]=Se*y,$[m]=ve*w,$[_]=F,c.push($.x,$.y,$.z),$[x]=0,$[m]=0,$[_]=T>0?1:-1,f.push($.x,$.y,$.z),d.push(Ie/g),d.push(1-re/E),W+=1}}for(let re=0;re<E;re++)for(let ve=0;ve<g;ve++){const Ie=h+ve+O*re,Se=h+ve+O*(re+1),B=h+(ve+1)+O*(re+1),le=h+(ve+1)+O*re;l.push(Ie,Se,le),l.push(Se,B,le),oe+=6}o.addGroup(p,oe,z),p+=oe,h+=W}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new Zn(e.width,e.height,e.depth,e.widthSegments,e.heightSegments,e.depthSegments)}}class _c extends Vn{constructor(e=1,t=32,i=0,r=Math.PI*2){super(),this.type="CircleGeometry",this.parameters={radius:e,segments:t,thetaStart:i,thetaLength:r},t=Math.max(3,t);const s=[],a=[],o=[],l=[],c=new te,f=new Ye;a.push(0,0,0),o.push(0,0,1),l.push(.5,.5);for(let d=0,h=3;d<=t;d++,h+=3){const p=i+d/t*r;c.x=e*Math.cos(p),c.y=e*Math.sin(p),a.push(c.x,c.y,c.z),o.push(0,0,1),f.x=(a[h]/e+1)/2,f.y=(a[h+1]/e+1)/2,l.push(f.x,f.y)}for(let d=1;d<=t;d++)s.push(d,d+1,0);this.setIndex(s),this.setAttribute("position",new Zt(a,3)),this.setAttribute("normal",new Zt(o,3)),this.setAttribute("uv",new Zt(l,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new _c(e.radius,e.segments,e.thetaStart,e.thetaLength)}}class cn extends Vn{constructor(e=1,t=1,i=1,r=32,s=1,a=!1,o=0,l=Math.PI*2){super(),this.type="CylinderGeometry",this.parameters={radiusTop:e,radiusBottom:t,height:i,radialSegments:r,heightSegments:s,openEnded:a,thetaStart:o,thetaLength:l};const c=this;r=Math.floor(r),s=Math.floor(s);const f=[],d=[],h=[],p=[];let v=0;const x=[],m=i/2;let _=0;y(),a===!1&&(e>0&&w(!0),t>0&&w(!1)),this.setIndex(f),this.setAttribute("position",new Zt(d,3)),this.setAttribute("normal",new Zt(h,3)),this.setAttribute("uv",new Zt(p,2));function y(){const S=new te,A=new te;let T=0;const g=(t-e)/i;for(let E=0;E<=s;E++){const z=[],C=E/s,L=C*(t-e)+e;for(let k=0;k<=r;k++){const U=k/r,F=U*l+o,O=Math.sin(F),K=Math.cos(F);A.x=L*O,A.y=-C*i+m,A.z=L*K,d.push(A.x,A.y,A.z),S.set(O,g,K).normalize(),h.push(S.x,S.y,S.z),p.push(U,1-C),z.push(v++)}x.push(z)}for(let E=0;E<r;E++)for(let z=0;z<s;z++){const C=x[z][E],L=x[z+1][E],k=x[z+1][E+1],U=x[z][E+1];(e>0||z!==0)&&(f.push(C,L,U),T+=3),(t>0||z!==s-1)&&(f.push(L,k,U),T+=3)}c.addGroup(_,T,0),_+=T}function w(S){const A=v,T=new Ye,g=new te;let E=0;const z=S===!0?e:t,C=S===!0?1:-1;for(let k=1;k<=r;k++)d.push(0,m*C,0),h.push(0,C,0),p.push(.5,.5),v++;const L=v;for(let k=0;k<=r;k++){const F=k/r*l+o,O=Math.cos(F),K=Math.sin(F);g.x=z*K,g.y=m*C,g.z=z*O,d.push(g.x,g.y,g.z),h.push(0,C,0),T.x=O*.5+.5,T.y=K*.5*C+.5,p.push(T.x,T.y),v++}for(let k=0;k<r;k++){const U=A+k,F=L+k;S===!0?f.push(F,F+1,U):f.push(F+1,F,U),E+=3}c.addGroup(_,E,S===!0?1:2),_+=E}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new cn(e.radiusTop,e.radiusBottom,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}}class hr{constructor(){this.type="Curve",this.arcLengthDivisions=200,this.needsUpdate=!1,this.cacheArcLengths=null}getPoint(){vt("Curve: .getPoint() not implemented.")}getPointAt(e,t){const i=this.getUtoTmapping(e);return this.getPoint(i,t)}getPoints(e=5){const t=[];for(let i=0;i<=e;i++)t.push(this.getPoint(i/e));return t}getSpacedPoints(e=5){const t=[];for(let i=0;i<=e;i++)t.push(this.getPointAt(i/e));return t}getLength(){const e=this.getLengths();return e[e.length-1]}getLengths(e=this.arcLengthDivisions){if(this.cacheArcLengths&&this.cacheArcLengths.length===e+1&&!this.needsUpdate)return this.cacheArcLengths;this.needsUpdate=!1;const t=[];let i,r=this.getPoint(0),s=0;t.push(0);for(let a=1;a<=e;a++)i=this.getPoint(a/e),s+=i.distanceTo(r),t.push(s),r=i;return this.cacheArcLengths=t,t}updateArcLengths(){this.needsUpdate=!0,this.getLengths()}getUtoTmapping(e,t=null){const i=this.getLengths();let r=0;const s=i.length;let a;t?a=t:a=e*i[s-1];let o=0,l=s-1,c;for(;o<=l;)if(r=Math.floor(o+(l-o)/2),c=i[r]-a,c<0)o=r+1;else if(c>0)l=r-1;else{l=r;break}if(r=l,i[r]===a)return r/(s-1);const f=i[r],h=i[r+1]-f,p=(a-f)/h;return(r+p)/(s-1)}getTangent(e,t){let r=e-1e-4,s=e+1e-4;r<0&&(r=0),s>1&&(s=1);const a=this.getPoint(r),o=this.getPoint(s),l=t||(a.isVector2?new Ye:new te);return l.copy(o).sub(a).normalize(),l}getTangentAt(e,t){const i=this.getUtoTmapping(e);return this.getTangent(i,t)}computeFrenetFrames(e,t=!1){const i=new te,r=[],s=[],a=[],o=new te,l=new zt;for(let p=0;p<=e;p++){const v=p/e;r[p]=this.getTangentAt(v,new te)}s[0]=new te,a[0]=new te;let c=Number.MAX_VALUE;const f=Math.abs(r[0].x),d=Math.abs(r[0].y),h=Math.abs(r[0].z);f<=c&&(c=f,i.set(1,0,0)),d<=c&&(c=d,i.set(0,1,0)),h<=c&&i.set(0,0,1),o.crossVectors(r[0],i).normalize(),s[0].crossVectors(r[0],o),a[0].crossVectors(r[0],s[0]);for(let p=1;p<=e;p++){if(s[p]=s[p-1].clone(),a[p]=a[p-1].clone(),o.crossVectors(r[p-1],r[p]),o.length()>Number.EPSILON){o.normalize();const v=Math.acos(At(r[p-1].dot(r[p]),-1,1));s[p].applyMatrix4(l.makeRotationAxis(o,v))}a[p].crossVectors(r[p],s[p])}if(t===!0){let p=Math.acos(At(s[0].dot(s[e]),-1,1));p/=e,r[0].dot(o.crossVectors(s[0],s[e]))>0&&(p=-p);for(let v=1;v<=e;v++)s[v].applyMatrix4(l.makeRotationAxis(r[v],p*v)),a[v].crossVectors(r[v],s[v])}return{tangents:r,normals:s,binormals:a}}clone(){return new this.constructor().copy(this)}copy(e){return this.arcLengthDivisions=e.arcLengthDivisions,this.cacheArcLengths=null,this}toJSON(){const e={metadata:{version:4.7,type:"Curve",generator:"Curve.toJSON"}};return e.arcLengthDivisions=this.arcLengthDivisions,e.type=this.type,e}fromJSON(e){return this.arcLengthDivisions=e.arcLengthDivisions,this.cacheArcLengths=null,this}}class hd extends hr{constructor(e=0,t=0,i=1,r=1,s=0,a=Math.PI*2,o=!1,l=0){super(),this.isEllipseCurve=!0,this.type="EllipseCurve",this.aX=e,this.aY=t,this.xRadius=i,this.yRadius=r,this.aStartAngle=s,this.aEndAngle=a,this.aClockwise=o,this.aRotation=l}getPoint(e,t=new Ye){const i=t,r=Math.PI*2;let s=this.aEndAngle-this.aStartAngle;const a=Math.abs(s)<Number.EPSILON;for(;s<0;)s+=r;for(;s>r;)s-=r;s<Number.EPSILON&&(a?s=0:s=r),this.aClockwise===!0&&!a&&(s===r?s=-r:s=s-r);const o=this.aStartAngle+e*s;let l=this.aX+this.xRadius*Math.cos(o),c=this.aY+this.yRadius*Math.sin(o);if(this.aRotation!==0){const f=Math.cos(this.aRotation),d=Math.sin(this.aRotation),h=l-this.aX,p=c-this.aY;l=h*f-p*d+this.aX,c=h*d+p*f+this.aY}return i.set(l,c)}copy(e){return super.copy(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}toJSON(){const e=super.toJSON();return e.aX=this.aX,e.aY=this.aY,e.xRadius=this.xRadius,e.yRadius=this.yRadius,e.aStartAngle=this.aStartAngle,e.aEndAngle=this.aEndAngle,e.aClockwise=this.aClockwise,e.aRotation=this.aRotation,e}fromJSON(e){return super.fromJSON(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}}class EM extends hd{constructor(e,t,i,r,s,a){super(e,t,i,i,r,s,a),this.isArcCurve=!0,this.type="ArcCurve"}}function pd(){let n=0,e=0,t=0,i=0;function r(s,a,o,l){n=s,e=o,t=-3*s+3*a-2*o-l,i=2*s-2*a+o+l}return{initCatmullRom:function(s,a,o,l,c){r(a,o,c*(o-s),c*(l-a))},initNonuniformCatmullRom:function(s,a,o,l,c,f,d){let h=(a-s)/c-(o-s)/(c+f)+(o-a)/f,p=(o-a)/f-(l-a)/(f+d)+(l-o)/d;h*=f,p*=f,r(a,o,h,p)},calc:function(s){const a=s*s,o=a*s;return n+e*s+t*a+i*o}}}const Rh=new te,Ch=new te,au=new pd,ou=new pd,lu=new pd;class TM extends hr{constructor(e=[],t=!1,i="centripetal",r=.5){super(),this.isCatmullRomCurve3=!0,this.type="CatmullRomCurve3",this.points=e,this.closed=t,this.curveType=i,this.tension=r}getPoint(e,t=new te){const i=t,r=this.points,s=r.length,a=(s-(this.closed?0:1))*e;let o=Math.floor(a),l=a-o;this.closed?o+=o>0?0:(Math.floor(Math.abs(o)/s)+1)*s:l===0&&o===s-1&&(o=s-2,l=1);let c,f;this.closed||o>0?c=r[(o-1)%s]:(Ch.subVectors(r[0],r[1]).add(r[0]),c=Ch);const d=r[o%s],h=r[(o+1)%s];if(this.closed||o+2<s?f=r[(o+2)%s]:(Rh.subVectors(r[s-1],r[s-2]).add(r[s-1]),f=Rh),this.curveType==="centripetal"||this.curveType==="chordal"){const p=this.curveType==="chordal"?.5:.25;let v=Math.pow(c.distanceToSquared(d),p),x=Math.pow(d.distanceToSquared(h),p),m=Math.pow(h.distanceToSquared(f),p);x<1e-4&&(x=1),v<1e-4&&(v=x),m<1e-4&&(m=x),au.initNonuniformCatmullRom(c.x,d.x,h.x,f.x,v,x,m),ou.initNonuniformCatmullRom(c.y,d.y,h.y,f.y,v,x,m),lu.initNonuniformCatmullRom(c.z,d.z,h.z,f.z,v,x,m)}else this.curveType==="catmullrom"&&(au.initCatmullRom(c.x,d.x,h.x,f.x,this.tension),ou.initCatmullRom(c.y,d.y,h.y,f.y,this.tension),lu.initCatmullRom(c.z,d.z,h.z,f.z,this.tension));return i.set(au.calc(l),ou.calc(l),lu.calc(l)),i}copy(e){super.copy(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(r.clone())}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}toJSON(){const e=super.toJSON();e.points=[];for(let t=0,i=this.points.length;t<i;t++){const r=this.points[t];e.points.push(r.toArray())}return e.closed=this.closed,e.curveType=this.curveType,e.tension=this.tension,e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(new te().fromArray(r))}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}}function Ph(n,e,t,i,r){const s=(i-e)*.5,a=(r-t)*.5,o=n*n,l=n*o;return(2*t-2*i+s+a)*l+(-3*t+3*i-2*s-a)*o+s*n+t}function AM(n,e){const t=1-n;return t*t*e}function RM(n,e){return 2*(1-n)*n*e}function CM(n,e){return n*n*e}function fo(n,e,t,i){return AM(n,e)+RM(n,t)+CM(n,i)}function PM(n,e){const t=1-n;return t*t*t*e}function LM(n,e){const t=1-n;return 3*t*t*n*e}function IM(n,e){return 3*(1-n)*n*n*e}function NM(n,e){return n*n*n*e}function ho(n,e,t,i,r){return PM(n,e)+LM(n,t)+IM(n,i)+NM(n,r)}class fv extends hr{constructor(e=new Ye,t=new Ye,i=new Ye,r=new Ye){super(),this.isCubicBezierCurve=!0,this.type="CubicBezierCurve",this.v0=e,this.v1=t,this.v2=i,this.v3=r}getPoint(e,t=new Ye){const i=t,r=this.v0,s=this.v1,a=this.v2,o=this.v3;return i.set(ho(e,r.x,s.x,a.x,o.x),ho(e,r.y,s.y,a.y,o.y)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}}class DM extends hr{constructor(e=new te,t=new te,i=new te,r=new te){super(),this.isCubicBezierCurve3=!0,this.type="CubicBezierCurve3",this.v0=e,this.v1=t,this.v2=i,this.v3=r}getPoint(e,t=new te){const i=t,r=this.v0,s=this.v1,a=this.v2,o=this.v3;return i.set(ho(e,r.x,s.x,a.x,o.x),ho(e,r.y,s.y,a.y,o.y),ho(e,r.z,s.z,a.z,o.z)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}}class dv extends hr{constructor(e=new Ye,t=new Ye){super(),this.isLineCurve=!0,this.type="LineCurve",this.v1=e,this.v2=t}getPoint(e,t=new Ye){const i=t;return e===1?i.copy(this.v2):(i.copy(this.v2).sub(this.v1),i.multiplyScalar(e).add(this.v1)),i}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new Ye){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class UM extends hr{constructor(e=new te,t=new te){super(),this.isLineCurve3=!0,this.type="LineCurve3",this.v1=e,this.v2=t}getPoint(e,t=new te){const i=t;return e===1?i.copy(this.v2):(i.copy(this.v2).sub(this.v1),i.multiplyScalar(e).add(this.v1)),i}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new te){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class hv extends hr{constructor(e=new Ye,t=new Ye,i=new Ye){super(),this.isQuadraticBezierCurve=!0,this.type="QuadraticBezierCurve",this.v0=e,this.v1=t,this.v2=i}getPoint(e,t=new Ye){const i=t,r=this.v0,s=this.v1,a=this.v2;return i.set(fo(e,r.x,s.x,a.x),fo(e,r.y,s.y,a.y)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class FM extends hr{constructor(e=new te,t=new te,i=new te){super(),this.isQuadraticBezierCurve3=!0,this.type="QuadraticBezierCurve3",this.v0=e,this.v1=t,this.v2=i}getPoint(e,t=new te){const i=t,r=this.v0,s=this.v1,a=this.v2;return i.set(fo(e,r.x,s.x,a.x),fo(e,r.y,s.y,a.y),fo(e,r.z,s.z,a.z)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class pv extends hr{constructor(e=[]){super(),this.isSplineCurve=!0,this.type="SplineCurve",this.points=e}getPoint(e,t=new Ye){const i=t,r=this.points,s=(r.length-1)*e,a=Math.floor(s),o=s-a,l=r[a===0?a:a-1],c=r[a],f=r[a>r.length-2?r.length-1:a+1],d=r[a>r.length-3?r.length-1:a+2];return i.set(Ph(o,l.x,c.x,f.x,d.x),Ph(o,l.y,c.y,f.y,d.y)),i}copy(e){super.copy(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(r.clone())}return this}toJSON(){const e=super.toJSON();e.points=[];for(let t=0,i=this.points.length;t<i;t++){const r=this.points[t];e.points.push(r.toArray())}return e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(new Ye().fromArray(r))}return this}}var Sf=Object.freeze({__proto__:null,ArcCurve:EM,CatmullRomCurve3:TM,CubicBezierCurve:fv,CubicBezierCurve3:DM,EllipseCurve:hd,LineCurve:dv,LineCurve3:UM,QuadraticBezierCurve:hv,QuadraticBezierCurve3:FM,SplineCurve:pv});class OM extends hr{constructor(){super(),this.type="CurvePath",this.curves=[],this.autoClose=!1,this.cacheLengths=null}add(e){this.curves.push(e)}closePath(){const e=this.curves[0].getPoint(0),t=this.curves[this.curves.length-1].getPoint(1);if(!e.equals(t)){const i=e.isVector2===!0?"LineCurve":"LineCurve3";this.curves.push(new Sf[i](t,e))}return this}getPoint(e,t){const i=e*this.getLength(),r=this.getCurveLengths();let s=0;for(;s<r.length;){if(r[s]>=i){const a=r[s]-i,o=this.curves[s],l=o.getLength(),c=l===0?0:1-a/l;return o.getPointAt(c,t)}s++}return null}getLength(){const e=this.getCurveLengths();return e[e.length-1]}updateArcLengths(){this.needsUpdate=!0,this.cacheLengths=null,this.getCurveLengths()}getCurveLengths(){if(this.cacheLengths&&this.cacheLengths.length===this.curves.length)return this.cacheLengths;const e=[];let t=0;for(let i=0,r=this.curves.length;i<r;i++)t+=this.curves[i].getLength(),e.push(t);return this.cacheLengths=e,e}getSpacedPoints(e=40){const t=[];for(let i=0;i<=e;i++)t.push(this.getPoint(i/e));return this.autoClose&&t.push(t[0]),t}getPoints(e=12){const t=[];let i;for(let r=0,s=this.curves;r<s.length;r++){const a=s[r],o=a.isEllipseCurve?e*2:a.isLineCurve||a.isLineCurve3?1:a.isSplineCurve?e*a.points.length:e,l=a.getPoints(o);for(let c=0;c<l.length;c++){const f=l[c];i&&i.equals(f)||(t.push(f),i=f)}}return this.autoClose&&t.length>1&&!t[t.length-1].equals(t[0])&&t.push(t[0]),t}copy(e){super.copy(e),this.curves=[];for(let t=0,i=e.curves.length;t<i;t++){const r=e.curves[t];this.curves.push(r.clone())}return this.autoClose=e.autoClose,this.cacheLengths=null,this}toJSON(){const e=super.toJSON();e.autoClose=this.autoClose,e.curves=[];for(let t=0,i=this.curves.length;t<i;t++){const r=this.curves[t];e.curves.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.autoClose=e.autoClose,this.curves=[];for(let t=0,i=e.curves.length;t<i;t++){const r=e.curves[t];this.curves.push(new Sf[r.type]().fromJSON(r))}return this.cacheLengths=null,this}}class Lh extends OM{constructor(e){super(),this.type="Path",this.currentPoint=new Ye,e&&this.setFromPoints(e)}setFromPoints(e){this.moveTo(e[0].x,e[0].y);for(let t=1,i=e.length;t<i;t++)this.lineTo(e[t].x,e[t].y);return this}moveTo(e,t){return this.currentPoint.set(e,t),this}lineTo(e,t){const i=new dv(this.currentPoint.clone(),new Ye(e,t));return this.curves.push(i),this.currentPoint.set(e,t),this}quadraticCurveTo(e,t,i,r){const s=new hv(this.currentPoint.clone(),new Ye(e,t),new Ye(i,r));return this.curves.push(s),this.currentPoint.set(i,r),this}bezierCurveTo(e,t,i,r,s,a){const o=new fv(this.currentPoint.clone(),new Ye(e,t),new Ye(i,r),new Ye(s,a));return this.curves.push(o),this.currentPoint.set(s,a),this}splineThru(e){const t=[this.currentPoint.clone()].concat(e),i=new pv(t);return this.curves.push(i),this.currentPoint.copy(e[e.length-1]),this}arc(e,t,i,r,s,a){const o=this.currentPoint.x,l=this.currentPoint.y;return this.absarc(e+o,t+l,i,r,s,a),this}absarc(e,t,i,r,s,a){return this.absellipse(e,t,i,i,r,s,a),this}ellipse(e,t,i,r,s,a,o,l){const c=this.currentPoint.x,f=this.currentPoint.y;return this.absellipse(e+c,t+f,i,r,s,a,o,l),this}absellipse(e,t,i,r,s,a,o,l){const c=new hd(e,t,i,r,s,a,o,l);if(this.curves.length>0){const d=c.getPoint(0);d.equals(this.currentPoint)||this.lineTo(d.x,d.y)}this.curves.push(c);const f=c.getPoint(1);return this.currentPoint.copy(f),this}copy(e){return super.copy(e),this.currentPoint.copy(e.currentPoint),this}toJSON(){const e=super.toJSON();return e.currentPoint=this.currentPoint.toArray(),e}fromJSON(e){return super.fromJSON(e),this.currentPoint.fromArray(e.currentPoint),this}}class bf extends Lh{constructor(e){super(e),this.uuid=cs(),this.type="Shape",this.holes=[]}getPointsHoles(e){const t=[];for(let i=0,r=this.holes.length;i<r;i++)t[i]=this.holes[i].getPoints(e);return t}extractPoints(e){return{shape:this.getPoints(e),holes:this.getPointsHoles(e)}}copy(e){super.copy(e),this.holes=[];for(let t=0,i=e.holes.length;t<i;t++){const r=e.holes[t];this.holes.push(r.clone())}return this}toJSON(){const e=super.toJSON();e.uuid=this.uuid,e.holes=[];for(let t=0,i=this.holes.length;t<i;t++){const r=this.holes[t];e.holes.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.uuid=e.uuid,this.holes=[];for(let t=0,i=e.holes.length;t<i;t++){const r=e.holes[t];this.holes.push(new Lh().fromJSON(r))}return this}}function zM(n,e,t=2){const i=e&&e.length,r=i?e[0]*t:n.length;let s=mv(n,0,r,t,!0);const a=[];if(!s||s.next===s.prev)return a;let o,l,c;if(i&&(s=VM(n,e,s,t)),n.length>80*t){o=n[0],l=n[1];let f=o,d=l;for(let h=t;h<r;h+=t){const p=n[h],v=n[h+1];p<o&&(o=p),v<l&&(l=v),p>f&&(f=p),v>d&&(d=v)}c=Math.max(f-o,d-l),c=c!==0?32767/c:0}return To(s,a,t,o,l,c,0),a}function mv(n,e,t,i,r){let s;if(r===ey(n,e,t,i)>0)for(let a=e;a<t;a+=i)s=Ih(a/i|0,n[a],n[a+1],s);else for(let a=t-i;a>=e;a-=i)s=Ih(a/i|0,n[a],n[a+1],s);return s&&Ta(s,s.next)&&(Ro(s),s=s.next),s}function Fs(n,e){if(!n)return n;e||(e=n);let t=n,i;do if(i=!1,!t.steiner&&(Ta(t,t.next)||nn(t.prev,t,t.next)===0)){if(Ro(t),t=e=t.prev,t===t.next)break;i=!0}else t=t.next;while(i||t!==e);return e}function To(n,e,t,i,r,s,a){if(!n)return;!a&&s&&ZM(n,i,r,s);let o=n;for(;n.prev!==n.next;){const l=n.prev,c=n.next;if(s?BM(n,i,r,s):kM(n)){e.push(l.i,n.i,c.i),Ro(n),n=c.next,o=c.next;continue}if(n=c,n===o){a?a===1?(n=GM(Fs(n),e),To(n,e,t,i,r,s,2)):a===2&&HM(n,e,t,i,r,s):To(Fs(n),e,t,i,r,s,1);break}}}function kM(n){const e=n.prev,t=n,i=n.next;if(nn(e,t,i)>=0)return!1;const r=e.x,s=t.x,a=i.x,o=e.y,l=t.y,c=i.y,f=Math.min(r,s,a),d=Math.min(o,l,c),h=Math.max(r,s,a),p=Math.max(o,l,c);let v=i.next;for(;v!==e;){if(v.x>=f&&v.x<=h&&v.y>=d&&v.y<=p&&ao(r,o,s,l,a,c,v.x,v.y)&&nn(v.prev,v,v.next)>=0)return!1;v=v.next}return!0}function BM(n,e,t,i){const r=n.prev,s=n,a=n.next;if(nn(r,s,a)>=0)return!1;const o=r.x,l=s.x,c=a.x,f=r.y,d=s.y,h=a.y,p=Math.min(o,l,c),v=Math.min(f,d,h),x=Math.max(o,l,c),m=Math.max(f,d,h),_=wf(p,v,e,t,i),y=wf(x,m,e,t,i);let w=n.prevZ,S=n.nextZ;for(;w&&w.z>=_&&S&&S.z<=y;){if(w.x>=p&&w.x<=x&&w.y>=v&&w.y<=m&&w!==r&&w!==a&&ao(o,f,l,d,c,h,w.x,w.y)&&nn(w.prev,w,w.next)>=0||(w=w.prevZ,S.x>=p&&S.x<=x&&S.y>=v&&S.y<=m&&S!==r&&S!==a&&ao(o,f,l,d,c,h,S.x,S.y)&&nn(S.prev,S,S.next)>=0))return!1;S=S.nextZ}for(;w&&w.z>=_;){if(w.x>=p&&w.x<=x&&w.y>=v&&w.y<=m&&w!==r&&w!==a&&ao(o,f,l,d,c,h,w.x,w.y)&&nn(w.prev,w,w.next)>=0)return!1;w=w.prevZ}for(;S&&S.z<=y;){if(S.x>=p&&S.x<=x&&S.y>=v&&S.y<=m&&S!==r&&S!==a&&ao(o,f,l,d,c,h,S.x,S.y)&&nn(S.prev,S,S.next)>=0)return!1;S=S.nextZ}return!0}function GM(n,e){let t=n;do{const i=t.prev,r=t.next.next;!Ta(i,r)&&_v(i,t,t.next,r)&&Ao(i,r)&&Ao(r,i)&&(e.push(i.i,t.i,r.i),Ro(t),Ro(t.next),t=n=r),t=t.next}while(t!==n);return Fs(t)}function HM(n,e,t,i,r,s){let a=n;do{let o=a.next.next;for(;o!==a.prev;){if(a.i!==o.i&&$M(a,o)){let l=gv(a,o);a=Fs(a,a.next),l=Fs(l,l.next),To(a,e,t,i,r,s,0),To(l,e,t,i,r,s,0);return}o=o.next}a=a.next}while(a!==n)}function VM(n,e,t,i){const r=[];for(let s=0,a=e.length;s<a;s++){const o=e[s]*i,l=s<a-1?e[s+1]*i:n.length,c=mv(n,o,l,i,!1);c===c.next&&(c.steiner=!0),r.push(KM(c))}r.sort(WM);for(let s=0;s<r.length;s++)t=XM(r[s],t);return t}function WM(n,e){let t=n.x-e.x;if(t===0&&(t=n.y-e.y,t===0)){const i=(n.next.y-n.y)/(n.next.x-n.x),r=(e.next.y-e.y)/(e.next.x-e.x);t=i-r}return t}function XM(n,e){const t=qM(n,e);if(!t)return e;const i=gv(t,n);return Fs(i,i.next),Fs(t,t.next)}function qM(n,e){let t=e;const i=n.x,r=n.y;let s=-1/0,a;if(Ta(n,t))return t;do{if(Ta(n,t.next))return t.next;if(r<=t.y&&r>=t.next.y&&t.next.y!==t.y){const d=t.x+(r-t.y)*(t.next.x-t.x)/(t.next.y-t.y);if(d<=i&&d>s&&(s=d,a=t.x<t.next.x?t:t.next,d===i))return a}t=t.next}while(t!==e);if(!a)return null;const o=a,l=a.x,c=a.y;let f=1/0;t=a;do{if(i>=t.x&&t.x>=l&&i!==t.x&&vv(r<c?i:s,r,l,c,r<c?s:i,r,t.x,t.y)){const d=Math.abs(r-t.y)/(i-t.x);Ao(t,n)&&(d<f||d===f&&(t.x>a.x||t.x===a.x&&YM(a,t)))&&(a=t,f=d)}t=t.next}while(t!==o);return a}function YM(n,e){return nn(n.prev,n,e.prev)<0&&nn(e.next,n,n.next)<0}function ZM(n,e,t,i){let r=n;do r.z===0&&(r.z=wf(r.x,r.y,e,t,i)),r.prevZ=r.prev,r.nextZ=r.next,r=r.next;while(r!==n);r.prevZ.nextZ=null,r.prevZ=null,JM(r)}function JM(n){let e,t=1;do{let i=n,r;n=null;let s=null;for(e=0;i;){e++;let a=i,o=0;for(let c=0;c<t&&(o++,a=a.nextZ,!!a);c++);let l=t;for(;o>0||l>0&&a;)o!==0&&(l===0||!a||i.z<=a.z)?(r=i,i=i.nextZ,o--):(r=a,a=a.nextZ,l--),s?s.nextZ=r:n=r,r.prevZ=s,s=r;i=a}s.nextZ=null,t*=2}while(e>1);return n}function wf(n,e,t,i,r){return n=(n-t)*r|0,e=(e-i)*r|0,n=(n|n<<8)&16711935,n=(n|n<<4)&252645135,n=(n|n<<2)&858993459,n=(n|n<<1)&1431655765,e=(e|e<<8)&16711935,e=(e|e<<4)&252645135,e=(e|e<<2)&858993459,e=(e|e<<1)&1431655765,n|e<<1}function KM(n){let e=n,t=n;do(e.x<t.x||e.x===t.x&&e.y<t.y)&&(t=e),e=e.next;while(e!==n);return t}function vv(n,e,t,i,r,s,a,o){return(r-a)*(e-o)>=(n-a)*(s-o)&&(n-a)*(i-o)>=(t-a)*(e-o)&&(t-a)*(s-o)>=(r-a)*(i-o)}function ao(n,e,t,i,r,s,a,o){return!(n===a&&e===o)&&vv(n,e,t,i,r,s,a,o)}function $M(n,e){return n.next.i!==e.i&&n.prev.i!==e.i&&!QM(n,e)&&(Ao(n,e)&&Ao(e,n)&&jM(n,e)&&(nn(n.prev,n,e.prev)||nn(n,e.prev,e))||Ta(n,e)&&nn(n.prev,n,n.next)>0&&nn(e.prev,e,e.next)>0)}function nn(n,e,t){return(e.y-n.y)*(t.x-e.x)-(e.x-n.x)*(t.y-e.y)}function Ta(n,e){return n.x===e.x&&n.y===e.y}function _v(n,e,t,i){const r=xl(nn(n,e,t)),s=xl(nn(n,e,i)),a=xl(nn(t,i,n)),o=xl(nn(t,i,e));return!!(r!==s&&a!==o||r===0&&gl(n,t,e)||s===0&&gl(n,i,e)||a===0&&gl(t,n,i)||o===0&&gl(t,e,i))}function gl(n,e,t){return e.x<=Math.max(n.x,t.x)&&e.x>=Math.min(n.x,t.x)&&e.y<=Math.max(n.y,t.y)&&e.y>=Math.min(n.y,t.y)}function xl(n){return n>0?1:n<0?-1:0}function QM(n,e){let t=n;do{if(t.i!==n.i&&t.next.i!==n.i&&t.i!==e.i&&t.next.i!==e.i&&_v(t,t.next,n,e))return!0;t=t.next}while(t!==n);return!1}function Ao(n,e){return nn(n.prev,n,n.next)<0?nn(n,e,n.next)>=0&&nn(n,n.prev,e)>=0:nn(n,e,n.prev)<0||nn(n,n.next,e)<0}function jM(n,e){let t=n,i=!1;const r=(n.x+e.x)/2,s=(n.y+e.y)/2;do t.y>s!=t.next.y>s&&t.next.y!==t.y&&r<(t.next.x-t.x)*(s-t.y)/(t.next.y-t.y)+t.x&&(i=!i),t=t.next;while(t!==n);return i}function gv(n,e){const t=Ef(n.i,n.x,n.y),i=Ef(e.i,e.x,e.y),r=n.next,s=e.prev;return n.next=e,e.prev=n,t.next=r,r.prev=t,i.next=t,t.prev=i,s.next=i,i.prev=s,i}function Ih(n,e,t,i){const r=Ef(n,e,t);return i?(r.next=i.next,r.prev=i,i.next.prev=r,i.next=r):(r.prev=r,r.next=r),r}function Ro(n){n.next.prev=n.prev,n.prev.next=n.next,n.prevZ&&(n.prevZ.nextZ=n.nextZ),n.nextZ&&(n.nextZ.prevZ=n.prevZ)}function Ef(n,e,t){return{i:n,x:e,y:t,prev:null,next:null,z:0,prevZ:null,nextZ:null,steiner:!1}}function ey(n,e,t,i){let r=0;for(let s=e,a=t-i;s<t;s+=i)r+=(n[a]-n[s])*(n[s+1]+n[a+1]),a=s;return r}class ty{static triangulate(e,t,i=2){return zM(e,t,i)}}class oa{static area(e){const t=e.length;let i=0;for(let r=t-1,s=0;s<t;r=s++)i+=e[r].x*e[s].y-e[s].x*e[r].y;return i*.5}static isClockWise(e){return oa.area(e)<0}static triangulateShape(e,t){const i=[],r=[],s=[];Nh(e),Dh(i,e);let a=e.length;t.forEach(Nh);for(let l=0;l<t.length;l++)r.push(a),a+=t[l].length,Dh(i,t[l]);const o=ty.triangulate(i,r);for(let l=0;l<o.length;l+=3)s.push(o.slice(l,l+3));return s}}function Nh(n){const e=n.length;e>2&&n[e-1].equals(n[0])&&n.pop()}function Dh(n,e){for(let t=0;t<e.length;t++)n.push(e[t].x),n.push(e[t].y)}class rc extends Vn{constructor(e=new bf([new Ye(.5,.5),new Ye(-.5,.5),new Ye(-.5,-.5),new Ye(.5,-.5)]),t={}){super(),this.type="ExtrudeGeometry",this.parameters={shapes:e,options:t},e=Array.isArray(e)?e:[e];const i=this,r=[],s=[];for(let o=0,l=e.length;o<l;o++){const c=e[o];a(c)}this.setAttribute("position",new Zt(r,3)),this.setAttribute("uv",new Zt(s,2)),this.computeVertexNormals();function a(o){const l=[],c=t.curveSegments!==void 0?t.curveSegments:12,f=t.steps!==void 0?t.steps:1,d=t.depth!==void 0?t.depth:1;let h=t.bevelEnabled!==void 0?t.bevelEnabled:!0,p=t.bevelThickness!==void 0?t.bevelThickness:.2,v=t.bevelSize!==void 0?t.bevelSize:p-.1,x=t.bevelOffset!==void 0?t.bevelOffset:0,m=t.bevelSegments!==void 0?t.bevelSegments:3;const _=t.extrudePath,y=t.UVGenerator!==void 0?t.UVGenerator:ny;let w,S=!1,A,T,g,E;if(_){w=_.getSpacedPoints(f),S=!0,h=!1;const b=_.isCatmullRomCurve3?_.closed:!1;A=_.computeFrenetFrames(f,b),T=new te,g=new te,E=new te}h||(m=0,p=0,v=0,x=0);const z=o.extractPoints(c);let C=z.shape;const L=z.holes;!oa.isClockWise(C)&&(C=C.reverse());for(let b=0,N=L.length;b<N;b++){const ae=L[b];oa.isClockWise(ae)&&(L[b]=ae.reverse())}function U(b){const ae=10000000000000001e-36;let Ee=b[0];for(let ye=1;ye<=b.length;ye++){const Ne=ye%b.length,xe=b[Ne],de=xe.x-Ee.x,ie=xe.y-Ee.y,se=de*de+ie*ie,I=Math.max(Math.abs(xe.x),Math.abs(xe.y),Math.abs(Ee.x),Math.abs(Ee.y)),Ae=ae*I*I;if(se<=Ae){b.splice(Ne,1),ye--;continue}Ee=xe}}U(C),L.forEach(U);const F=L.length,O=C;for(let b=0;b<F;b++){const N=L[b];C=C.concat(N)}function K(b,N,ae){return N||Dt("ExtrudeGeometry: vec does not exist"),b.clone().addScaledVector(N,ae)}const W=C.length;function oe(b,N,ae){let Ee,ye,Ne;const xe=b.x-N.x,de=b.y-N.y,ie=ae.x-b.x,se=ae.y-b.y,I=xe*xe+de*de,Ae=xe*se-de*ie;if(Math.abs(Ae)>Number.EPSILON){const we=Math.sqrt(I),Re=Math.sqrt(ie*ie+se*se),fe=N.x-de/we,Je=N.y+xe/we,qe=ae.x-se/Re,Ke=ae.y+ie/Re,R=((qe-fe)*se-(Ke-Je)*ie)/(xe*se-de*ie);Ee=fe+xe*R-b.x,ye=Je+de*R-b.y;const M=Ee*Ee+ye*ye;if(M<=2)return new Ye(Ee,ye);Ne=Math.sqrt(M/2)}else{let we=!1;xe>Number.EPSILON?ie>Number.EPSILON&&(we=!0):xe<-Number.EPSILON?ie<-Number.EPSILON&&(we=!0):Math.sign(de)===Math.sign(se)&&(we=!0),we?(Ee=-de,ye=xe,Ne=Math.sqrt(I)):(Ee=xe,ye=de,Ne=Math.sqrt(I/2))}return new Ye(Ee/Ne,ye/Ne)}const $=[];for(let b=0,N=O.length,ae=N-1,Ee=b+1;b<N;b++,ae++,Ee++)ae===N&&(ae=0),Ee===N&&(Ee=0),$[b]=oe(O[b],O[ae],O[Ee]);const re=[];let ve,Ie=$.concat();for(let b=0,N=F;b<N;b++){const ae=L[b];ve=[];for(let Ee=0,ye=ae.length,Ne=ye-1,xe=Ee+1;Ee<ye;Ee++,Ne++,xe++)Ne===ye&&(Ne=0),xe===ye&&(xe=0),ve[Ee]=oe(ae[Ee],ae[Ne],ae[xe]);re.push(ve),Ie=Ie.concat(ve)}let Se;if(m===0)Se=oa.triangulateShape(O,L);else{const b=[],N=[];for(let ae=0;ae<m;ae++){const Ee=ae/m,ye=p*Math.cos(Ee*Math.PI/2),Ne=v*Math.sin(Ee*Math.PI/2)+x;for(let xe=0,de=O.length;xe<de;xe++){const ie=K(O[xe],$[xe],Ne);ee(ie.x,ie.y,-ye),Ee===0&&b.push(ie)}for(let xe=0,de=F;xe<de;xe++){const ie=L[xe];ve=re[xe];const se=[];for(let I=0,Ae=ie.length;I<Ae;I++){const we=K(ie[I],ve[I],Ne);ee(we.x,we.y,-ye),Ee===0&&se.push(we)}Ee===0&&N.push(se)}}Se=oa.triangulateShape(b,N)}const B=Se.length,le=v+x;for(let b=0;b<W;b++){const N=h?K(C[b],Ie[b],le):C[b];S?(g.copy(A.normals[0]).multiplyScalar(N.x),T.copy(A.binormals[0]).multiplyScalar(N.y),E.copy(w[0]).add(g).add(T),ee(E.x,E.y,E.z)):ee(N.x,N.y,0)}for(let b=1;b<=f;b++)for(let N=0;N<W;N++){const ae=h?K(C[N],Ie[N],le):C[N];S?(g.copy(A.normals[b]).multiplyScalar(ae.x),T.copy(A.binormals[b]).multiplyScalar(ae.y),E.copy(w[b]).add(g).add(T),ee(E.x,E.y,E.z)):ee(ae.x,ae.y,d/f*b)}for(let b=m-1;b>=0;b--){const N=b/m,ae=p*Math.cos(N*Math.PI/2),Ee=v*Math.sin(N*Math.PI/2)+x;for(let ye=0,Ne=O.length;ye<Ne;ye++){const xe=K(O[ye],$[ye],Ee);ee(xe.x,xe.y,d+ae)}for(let ye=0,Ne=L.length;ye<Ne;ye++){const xe=L[ye];ve=re[ye];for(let de=0,ie=xe.length;de<ie;de++){const se=K(xe[de],ve[de],Ee);S?ee(se.x,se.y+w[f-1].y,w[f-1].x+ae):ee(se.x,se.y,d+ae)}}}he(),Me();function he(){const b=r.length/3;if(h){let N=0,ae=W*N;for(let Ee=0;Ee<B;Ee++){const ye=Se[Ee];X(ye[2]+ae,ye[1]+ae,ye[0]+ae)}N=f+m*2,ae=W*N;for(let Ee=0;Ee<B;Ee++){const ye=Se[Ee];X(ye[0]+ae,ye[1]+ae,ye[2]+ae)}}else{for(let N=0;N<B;N++){const ae=Se[N];X(ae[2],ae[1],ae[0])}for(let N=0;N<B;N++){const ae=Se[N];X(ae[0]+W*f,ae[1]+W*f,ae[2]+W*f)}}i.addGroup(b,r.length/3-b,0)}function Me(){const b=r.length/3;let N=0;H(O,N),N+=O.length;for(let ae=0,Ee=L.length;ae<Ee;ae++){const ye=L[ae];H(ye,N),N+=ye.length}i.addGroup(b,r.length/3-b,1)}function H(b,N){let ae=b.length;for(;--ae>=0;){const Ee=ae;let ye=ae-1;ye<0&&(ye=b.length-1);for(let Ne=0,xe=f+m*2;Ne<xe;Ne++){const de=W*Ne,ie=W*(Ne+1),se=N+Ee+de,I=N+ye+de,Ae=N+ye+ie,we=N+Ee+ie;ne(se,I,Ae,we)}}}function ee(b,N,ae){l.push(b),l.push(N),l.push(ae)}function X(b,N,ae){q(b),q(N),q(ae);const Ee=r.length/3,ye=y.generateTopUV(i,r,Ee-3,Ee-2,Ee-1);Q(ye[0]),Q(ye[1]),Q(ye[2])}function ne(b,N,ae,Ee){q(b),q(N),q(Ee),q(N),q(ae),q(Ee);const ye=r.length/3,Ne=y.generateSideWallUV(i,r,ye-6,ye-3,ye-2,ye-1);Q(Ne[0]),Q(Ne[1]),Q(Ne[3]),Q(Ne[1]),Q(Ne[2]),Q(Ne[3])}function q(b){r.push(l[b*3+0]),r.push(l[b*3+1]),r.push(l[b*3+2])}function Q(b){s.push(b.x),s.push(b.y)}}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){const e=super.toJSON(),t=this.parameters.shapes,i=this.parameters.options;return iy(t,i,e)}static fromJSON(e,t){const i=[];for(let s=0,a=e.shapes.length;s<a;s++){const o=t[e.shapes[s]];i.push(o)}const r=e.options.extrudePath;return r!==void 0&&(e.options.extrudePath=new Sf[r.type]().fromJSON(r)),new rc(i,e.options)}}const ny={generateTopUV:function(n,e,t,i,r){const s=e[t*3],a=e[t*3+1],o=e[i*3],l=e[i*3+1],c=e[r*3],f=e[r*3+1];return[new Ye(s,a),new Ye(o,l),new Ye(c,f)]},generateSideWallUV:function(n,e,t,i,r,s){const a=e[t*3],o=e[t*3+1],l=e[t*3+2],c=e[i*3],f=e[i*3+1],d=e[i*3+2],h=e[r*3],p=e[r*3+1],v=e[r*3+2],x=e[s*3],m=e[s*3+1],_=e[s*3+2];return Math.abs(o-f)<Math.abs(a-c)?[new Ye(a,1-l),new Ye(c,1-d),new Ye(h,1-v),new Ye(x,1-_)]:[new Ye(o,1-l),new Ye(f,1-d),new Ye(p,1-v),new Ye(m,1-_)]}};function iy(n,e,t){if(t.shapes=[],Array.isArray(n))for(let i=0,r=n.length;i<r;i++){const s=n[i];t.shapes.push(s.uuid)}else t.shapes.push(n.uuid);return t.options=Object.assign({},e),e.extrudePath!==void 0&&(t.options.extrudePath=e.extrudePath.toJSON()),t}class ts extends Vn{constructor(e=1,t=1,i=1,r=1){super(),this.type="PlaneGeometry",this.parameters={width:e,height:t,widthSegments:i,heightSegments:r};const s=e/2,a=t/2,o=Math.floor(i),l=Math.floor(r),c=o+1,f=l+1,d=e/o,h=t/l,p=[],v=[],x=[],m=[];for(let _=0;_<f;_++){const y=_*h-a;for(let w=0;w<c;w++){const S=w*d-s;v.push(S,-y,0),x.push(0,0,1),m.push(w/o),m.push(1-_/l)}}for(let _=0;_<l;_++)for(let y=0;y<o;y++){const w=y+c*_,S=y+c*(_+1),A=y+1+c*(_+1),T=y+1+c*_;p.push(w,S,T),p.push(S,A,T)}this.setIndex(p),this.setAttribute("position",new Zt(v,3)),this.setAttribute("normal",new Zt(x,3)),this.setAttribute("uv",new Zt(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new ts(e.width,e.height,e.widthSegments,e.heightSegments)}}class Co extends Vn{constructor(e=.5,t=1,i=32,r=1,s=0,a=Math.PI*2){super(),this.type="RingGeometry",this.parameters={innerRadius:e,outerRadius:t,thetaSegments:i,phiSegments:r,thetaStart:s,thetaLength:a},i=Math.max(3,i),r=Math.max(1,r);const o=[],l=[],c=[],f=[];let d=e;const h=(t-e)/r,p=new te,v=new Ye;for(let x=0;x<=r;x++){for(let m=0;m<=i;m++){const _=s+m/i*a;p.x=d*Math.cos(_),p.y=d*Math.sin(_),l.push(p.x,p.y,p.z),c.push(0,0,1),v.x=(p.x/t+1)/2,v.y=(p.y/t+1)/2,f.push(v.x,v.y)}d+=h}for(let x=0;x<r;x++){const m=x*(i+1);for(let _=0;_<i;_++){const y=_+m,w=y,S=y+i+1,A=y+i+2,T=y+1;o.push(w,S,T),o.push(S,A,T)}}this.setIndex(o),this.setAttribute("position",new Zt(l,3)),this.setAttribute("normal",new Zt(c,3)),this.setAttribute("uv",new Zt(f,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new Co(e.innerRadius,e.outerRadius,e.thetaSegments,e.phiSegments,e.thetaStart,e.thetaLength)}}class ha extends Vn{constructor(e=1,t=32,i=16,r=0,s=Math.PI*2,a=0,o=Math.PI){super(),this.type="SphereGeometry",this.parameters={radius:e,widthSegments:t,heightSegments:i,phiStart:r,phiLength:s,thetaStart:a,thetaLength:o},t=Math.max(3,Math.floor(t)),i=Math.max(2,Math.floor(i));const l=Math.min(a+o,Math.PI);let c=0;const f=[],d=new te,h=new te,p=[],v=[],x=[],m=[];for(let _=0;_<=i;_++){const y=[],w=_/i,S=a+w*o,A=e*Math.cos(S),T=Math.sqrt(e*e-A*A);let g=0;_===0&&a===0?g=.5/t:_===i&&l===Math.PI&&(g=-.5/t);for(let E=0;E<=t;E++){const z=E/t,C=r+z*s;d.x=-T*Math.cos(C),d.y=A,d.z=T*Math.sin(C),v.push(d.x,d.y,d.z),h.copy(d).normalize(),x.push(h.x,h.y,h.z),m.push(z+g,1-w),y.push(c++)}f.push(y)}for(let _=0;_<i;_++)for(let y=0;y<t;y++){const w=f[_][y+1],S=f[_][y],A=f[_+1][y],T=f[_+1][y+1];(_!==0||a>0)&&p.push(w,S,T),(_!==i-1||l<Math.PI)&&p.push(S,A,T)}this.setIndex(p),this.setAttribute("position",new Zt(v,3)),this.setAttribute("normal",new Zt(x,3)),this.setAttribute("uv",new Zt(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new ha(e.radius,e.widthSegments,e.heightSegments,e.phiStart,e.phiLength,e.thetaStart,e.thetaLength)}}class Os extends Vn{constructor(e=1,t=.4,i=12,r=48,s=Math.PI*2,a=0,o=Math.PI*2){super(),this.type="TorusGeometry",this.parameters={radius:e,tube:t,radialSegments:i,tubularSegments:r,arc:s,thetaStart:a,thetaLength:o},i=Math.floor(i),r=Math.floor(r);const l=[],c=[],f=[],d=[],h=new te,p=new te,v=new te;for(let x=0;x<=i;x++){const m=a+x/i*o;for(let _=0;_<=r;_++){const y=_/r*s;p.x=(e+t*Math.cos(m))*Math.cos(y),p.y=(e+t*Math.cos(m))*Math.sin(y),p.z=t*Math.sin(m),c.push(p.x,p.y,p.z),h.x=e*Math.cos(y),h.y=e*Math.sin(y),v.subVectors(p,h).normalize(),f.push(v.x,v.y,v.z),d.push(_/r),d.push(x/i)}}for(let x=1;x<=i;x++)for(let m=1;m<=r;m++){const _=(r+1)*x+m-1,y=(r+1)*(x-1)+m-1,w=(r+1)*(x-1)+m,S=(r+1)*x+m;l.push(_,y,S),l.push(y,w,S)}this.setIndex(l),this.setAttribute("position",new Zt(c,3)),this.setAttribute("normal",new Zt(f,3)),this.setAttribute("uv",new Zt(d,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new Os(e.radius,e.tube,e.radialSegments,e.tubularSegments,e.arc,e.thetaStart,e.thetaLength)}}function Aa(n){const e={};for(const t in n){e[t]={};for(const i in n[t]){const r=n[t][i];if(Uh(r))r.isRenderTargetTexture?(vt("UniformsUtils: Textures of render targets cannot be cloned via cloneUniforms() or mergeUniforms()."),e[t][i]=null):e[t][i]=r.clone();else if(Array.isArray(r))if(Uh(r[0])){const s=[];for(let a=0,o=r.length;a<o;a++)s[a]=r[a].clone();e[t][i]=s}else e[t][i]=r.slice();else e[t][i]=r}}return e}function qn(n){const e={};for(let t=0;t<n.length;t++){const i=Aa(n[t]);for(const r in i)e[r]=i[r]}return e}function Uh(n){return n&&(n.isColor||n.isMatrix3||n.isMatrix4||n.isVector2||n.isVector3||n.isVector4||n.isTexture||n.isQuaternion)}function ry(n){const e=[];for(let t=0;t<n.length;t++)e.push(n[t].clone());return e}function xv(n){const e=n.getRenderTarget();return e===null?n.outputColorSpace:e.isXRRenderTarget===!0?e.texture.colorSpace:Lt.workingColorSpace}const sy={clone:Aa,merge:qn};var ay=`void main() {
	gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
}`,oy=`void main() {
	gl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );
}`;class Hi extends fs{constructor(e){super(),this.isShaderMaterial=!0,this.type="ShaderMaterial",this.defines={},this.uniforms={},this.uniformsGroups=[],this.vertexShader=ay,this.fragmentShader=oy,this.linewidth=1,this.wireframe=!1,this.wireframeLinewidth=1,this.fog=!1,this.lights=!1,this.clipping=!1,this.forceSinglePass=!0,this.extensions={clipCullDistance:!1,multiDraw:!1},this.defaultAttributeValues={color:[1,1,1],uv:[0,0],uv1:[0,0]},this.index0AttributeName=void 0,this.uniformsNeedUpdate=!1,this.glslVersion=null,e!==void 0&&this.setValues(e)}copy(e){return super.copy(e),this.fragmentShader=e.fragmentShader,this.vertexShader=e.vertexShader,this.uniforms=Aa(e.uniforms),this.uniformsGroups=ry(e.uniformsGroups),this.defines=Object.assign({},e.defines),this.linewidth=e.linewidth,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.fog=e.fog,this.lights=e.lights,this.clipping=e.clipping,this.extensions=Object.assign({},e.extensions),this.glslVersion=e.glslVersion,this.defaultAttributeValues=Object.assign({},e.defaultAttributeValues),this.index0AttributeName=e.index0AttributeName,this.uniformsNeedUpdate=e.uniformsNeedUpdate,this}toJSON(e){const t=super.toJSON(e);t.glslVersion=this.glslVersion,t.uniforms={};for(const r in this.uniforms){const a=this.uniforms[r].value;a&&a.isTexture?t.uniforms[r]={type:"t",value:a.toJSON(e).uuid}:a&&a.isColor?t.uniforms[r]={type:"c",value:a.getHex()}:a&&a.isVector2?t.uniforms[r]={type:"v2",value:a.toArray()}:a&&a.isVector3?t.uniforms[r]={type:"v3",value:a.toArray()}:a&&a.isVector4?t.uniforms[r]={type:"v4",value:a.toArray()}:a&&a.isMatrix3?t.uniforms[r]={type:"m3",value:a.toArray()}:a&&a.isMatrix4?t.uniforms[r]={type:"m4",value:a.toArray()}:t.uniforms[r]={value:a}}Object.keys(this.defines).length>0&&(t.defines=this.defines),t.vertexShader=this.vertexShader,t.fragmentShader=this.fragmentShader,t.lights=this.lights,t.clipping=this.clipping;const i={};for(const r in this.extensions)this.extensions[r]===!0&&(i[r]=!0);return Object.keys(i).length>0&&(t.extensions=i),t}fromJSON(e,t){if(super.fromJSON(e,t),e.uniforms!==void 0)for(const i in e.uniforms){const r=e.uniforms[i];switch(this.uniforms[i]={},r.type){case"t":this.uniforms[i].value=t[r.value]||null;break;case"c":this.uniforms[i].value=new wt().setHex(r.value);break;case"v2":this.uniforms[i].value=new Ye().fromArray(r.value);break;case"v3":this.uniforms[i].value=new te().fromArray(r.value);break;case"v4":this.uniforms[i].value=new tn().fromArray(r.value);break;case"m3":this.uniforms[i].value=new gt().fromArray(r.value);break;case"m4":this.uniforms[i].value=new zt().fromArray(r.value);break;default:this.uniforms[i].value=r.value}}if(e.defines!==void 0&&(this.defines=e.defines),e.vertexShader!==void 0&&(this.vertexShader=e.vertexShader),e.fragmentShader!==void 0&&(this.fragmentShader=e.fragmentShader),e.glslVersion!==void 0&&(this.glslVersion=e.glslVersion),e.extensions!==void 0)for(const i in e.extensions)this.extensions[i]=e.extensions[i];return e.lights!==void 0&&(this.lights=e.lights),e.clipping!==void 0&&(this.clipping=e.clipping),this}}class ly extends Hi{constructor(e){super(e),this.isRawShaderMaterial=!0,this.type="RawShaderMaterial"}}class Po extends fs{constructor(e){super(),this.isMeshStandardMaterial=!0,this.type="MeshStandardMaterial",this.defines={STANDARD:""},this.color=new wt(16777215),this.roughness=1,this.metalness=0,this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new wt(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=$l,this.normalScale=new Ye(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.roughnessMap=null,this.metalnessMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new zr,this.envMapIntensity=1,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.defines={STANDARD:""},this.color.copy(e.color),this.roughness=e.roughness,this.metalness=e.metalness,this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.roughnessMap=e.roughnessMap,this.metalnessMap=e.metalnessMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.envMapIntensity=e.envMapIntensity,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.flatShading=e.flatShading,this.fog=e.fog,this}}class cy extends fs{constructor(e){super(),this.isMeshLambertMaterial=!0,this.type="MeshLambertMaterial",this.color=new wt(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new wt(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=$l,this.normalScale=new Ye(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new zr,this.combine=td,this.reflectivity=1,this.envMapIntensity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.envMapIntensity=e.envMapIntensity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.flatShading=e.flatShading,this.fog=e.fog,this}}class uy extends fs{constructor(e){super(),this.isMeshDepthMaterial=!0,this.type="MeshDepthMaterial",this.depthPacking=B1,this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.wireframe=!1,this.wireframeLinewidth=1,this.setValues(e)}copy(e){return super.copy(e),this.depthPacking=e.depthPacking,this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this}}class fy extends fs{constructor(e){super(),this.isMeshDistanceMaterial=!0,this.type="MeshDistanceMaterial",this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.setValues(e)}copy(e){return super.copy(e),this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this}}class md extends gn{static registerNode(e){this.prototype._lightNode=e}constructor(e,t=1){super(),this.isLight=!0,this.type="Light",this.color=new wt(e),this.intensity=t}copy(e,t){return super.copy(e,t),this.color.copy(e.color),this.intensity=e.intensity,this}toJSON(e){const t=super.toJSON(e);return t.object.color=this.color.getHex(),t.object.intensity=this.intensity,t}}const cu=new zt,Fh=new te,Oh=new te;class vd{constructor(e){this.camera=e,this.intensity=1,this.bias=0,this.biasNode=null,this.filterNode=null,this.shadowNode=null,this.normalBias=0,this.radius=1,this.blurSamples=8,this.mapSize=new Ye(512,512),this.mapType=hi,this.map=null,this.mapPass=null,this.matrix=new zt,this.autoUpdate=!0,this.needsUpdate=!1,this._frustum=new Eo,this._frameExtents=new Ye(1,1),this._viewportCount=1,this._viewports=[new tn(0,0,1,1)]}getViewportCount(){return this._viewportCount}getCamera(){return this.camera}getFrustum(){return this._frustum}updateMatrices(e){const t=this.camera;Fh.setFromMatrixPosition(e.matrixWorld),t.position.copy(Fh),Oh.setFromMatrixPosition(e.target.matrixWorld),t.lookAt(Oh),t.updateMatrixWorld(),this._updateMatrix(t,this.matrix,this._frustum)}_updateMatrix(e,t,i,r){cu.multiplyMatrices(e.projectionMatrix,e.matrixWorldInverse),i.setFromProjectionMatrix(cu,e.coordinateSystem,e.reversedDepth);const s=this._frameExtents,a=r?r.z/s.x:1,o=r?r.w/s.y:1,l=r?r.x/s.x:0,c=r?r.y/s.y:0;e.coordinateSystem===wo||e.reversedDepth?t.set(.5*a,0,0,.5*a+l,0,.5*o,0,.5*o+c,0,0,1,0,0,0,0,1):t.set(.5*a,0,0,.5*a+l,0,.5*o,0,.5*o+c,0,0,.5,.5,0,0,0,1),t.multiply(cu)}getViewport(e){return this._viewports[e]}getFrameExtents(){return this._frameExtents}dispose(){this.map&&this.map.dispose(),this.mapPass&&this.mapPass.dispose()}copy(e){return this.camera=e.camera.clone(),this.intensity=e.intensity,this.bias=e.bias,this.radius=e.radius,this.autoUpdate=e.autoUpdate,this.needsUpdate=e.needsUpdate,this.normalBias=e.normalBias,this.blurSamples=e.blurSamples,this.mapSize.copy(e.mapSize),this.mapType=e.mapType,this.biasNode=e.biasNode,this.filterNode=e.filterNode,this}clone(){return new this.constructor().copy(this)}toJSON(){const e={};return e.intensity=this.intensity,e.bias=this.bias,e.normalBias=this.normalBias,e.radius=this.radius,e.autoUpdate=this.autoUpdate,e.blurSamples=this.blurSamples,e.mapSize=this.mapSize.toArray(),e.mapType=this.mapType,e.camera=this.camera.toJSON(!1).object,delete e.camera.matrix,e}}const Ml=new te,yl=new ls,Zi=new te;class Mv extends gn{constructor(){super(),this.isCamera=!0,this.type="Camera",this.matrixWorldInverse=new zt,this.projectionMatrix=new zt,this.projectionMatrixInverse=new zt,this.coordinateSystem=Gi,this._reversedDepth=!1}get reversedDepth(){return this._reversedDepth}copy(e,t){return super.copy(e,t),this.matrixWorldInverse.copy(e.matrixWorldInverse),this.projectionMatrix.copy(e.projectionMatrix),this.projectionMatrixInverse.copy(e.projectionMatrixInverse),this.coordinateSystem=e.coordinateSystem,this}getWorldDirection(e){return super.getWorldDirection(e).negate()}updateMatrixWorld(e){super.updateMatrixWorld(e),this.matrixWorld.decompose(Ml,yl,Zi),Zi.x===1&&Zi.y===1&&Zi.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(Ml,yl,Zi.set(1,1,1)).invert()}updateWorldMatrix(e,t,i=!1){const r=super.updateWorldMatrix(e,t,i);return this.matrixWorld.decompose(Ml,yl,Zi),Zi.x===1&&Zi.y===1&&Zi.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(Ml,yl,Zi.set(1,1,1)).invert(),r}clone(){return new this.constructor().copy(this)}}const Xr=new te,zh=new Ye,kh=new Ye;class fi extends Mv{constructor(e=50,t=1,i=.1,r=2e3){super(),this.isPerspectiveCamera=!0,this.type="PerspectiveCamera",this.fov=e,this.zoom=1,this.near=i,this.far=r,this.focus=10,this.aspect=t,this.view=null,this.filmGauge=35,this.filmOffset=0,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.fov=e.fov,this.zoom=e.zoom,this.near=e.near,this.far=e.far,this.focus=e.focus,this.aspect=e.aspect,this.view=e.view===null?null:Object.assign({},e.view),this.filmGauge=e.filmGauge,this.filmOffset=e.filmOffset,this}setFocalLength(e){const t=.5*this.getFilmHeight()/e;this.fov=nc*2*Math.atan(t),this.updateProjectionMatrix()}getFocalLength(){const e=Math.tan(Uc*.5*this.fov);return .5*this.getFilmHeight()/e}getEffectiveFOV(){return nc*2*Math.atan(Math.tan(Uc*.5*this.fov)/this.zoom)}getFilmWidth(){return this.filmGauge*Math.min(this.aspect,1)}getFilmHeight(){return this.filmGauge/Math.max(this.aspect,1)}getViewBounds(e,t,i){Xr.set(-1,-1,.5).applyMatrix4(this.projectionMatrixInverse),t.set(Xr.x,Xr.y).multiplyScalar(-e/Xr.z),Xr.set(1,1,.5).applyMatrix4(this.projectionMatrixInverse),i.set(Xr.x,Xr.y).multiplyScalar(-e/Xr.z)}getViewSize(e,t){return this.getViewBounds(e,zh,kh),t.subVectors(kh,zh)}setViewOffset(e,t,i,r,s,a){this.aspect=e/t,this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=i,this.view.offsetY=r,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){const e=this.near;let t=e*Math.tan(Uc*.5*this.fov)/this.zoom,i=2*t,r=this.aspect*i,s=-.5*r;const a=this.view;if(this.view!==null&&this.view.enabled){const l=a.fullWidth,c=a.fullHeight;s+=a.offsetX*r/l,t-=a.offsetY*i/c,r*=a.width/l,i*=a.height/c}const o=this.filmOffset;o!==0&&(s+=e*o/this.getFilmWidth()),this.projectionMatrix.makePerspective(s,s+r,t,t-i,e,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){const t=super.toJSON(e);return t.object.fov=this.fov,t.object.zoom=this.zoom,t.object.near=this.near,t.object.far=this.far,t.object.focus=this.focus,t.object.aspect=this.aspect,this.view!==null&&(t.object.view=Object.assign({},this.view)),t.object.filmGauge=this.filmGauge,t.object.filmOffset=this.filmOffset,t}}class dy extends vd{constructor(){super(new fi(50,1,.5,500)),this.isSpotLightShadow=!0,this.focus=1,this.aspect=1}updateMatrices(e){const t=this.camera,i=nc*2*e.angle*this.focus,r=this.mapSize.width/this.mapSize.height*this.aspect,s=e.distance||t.far;(i!==t.fov||r!==t.aspect||s!==t.far)&&(t.fov=i,t.aspect=r,t.far=s,t.updateProjectionMatrix()),super.updateMatrices(e)}copy(e){return super.copy(e),this.focus=e.focus,this.aspect=e.aspect,this}toJSON(){const e=super.toJSON();return e.focus=this.focus,e.aspect=this.aspect,e}}class hy extends md{constructor(e,t,i=0,r=Math.PI/3,s=0,a=2){super(e,t),this.isSpotLight=!0,this.type="SpotLight",this.position.copy(gn.DEFAULT_UP),this.updateMatrix(),this.target=new gn,this.distance=i,this.angle=r,this.penumbra=s,this.decay=a,this.map=null,this.shadow=new dy}get power(){return this.intensity*Math.PI}set power(e){this.intensity=e/Math.PI}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.distance=e.distance,this.angle=e.angle,this.penumbra=e.penumbra,this.decay=e.decay,this.target=e.target.clone(),this.map=e.map,this.shadow=e.shadow.clone(),this}toJSON(e){const t=super.toJSON(e);return t.object.distance=this.distance,t.object.angle=this.angle,t.object.decay=this.decay,t.object.penumbra=this.penumbra,t.object.target=this.target.uuid,this.map&&this.map.isTexture&&(t.object.map=this.map.toJSON(e).uuid),t.object.shadow=this.shadow.toJSON(),t}}class py extends vd{constructor(){super(new fi(90,1,.5,500)),this.isPointLightShadow=!0}}class yv extends md{constructor(e,t,i=0,r=2){super(e,t),this.isPointLight=!0,this.type="PointLight",this.distance=i,this.decay=r,this.shadow=new py}get power(){return this.intensity*4*Math.PI}set power(e){this.intensity=e/(4*Math.PI)}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.distance=e.distance,this.decay=e.decay,this.shadow=e.shadow.clone(),this}toJSON(e){const t=super.toJSON(e);return t.object.distance=this.distance,t.object.decay=this.decay,t.object.shadow=this.shadow.toJSON(),t}}class Sv extends Mv{constructor(e=-1,t=1,i=1,r=-1,s=.1,a=2e3){super(),this.isOrthographicCamera=!0,this.type="OrthographicCamera",this.zoom=1,this.view=null,this.left=e,this.right=t,this.top=i,this.bottom=r,this.near=s,this.far=a,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.left=e.left,this.right=e.right,this.top=e.top,this.bottom=e.bottom,this.near=e.near,this.far=e.far,this.zoom=e.zoom,this.view=e.view===null?null:Object.assign({},e.view),this}setViewOffset(e,t,i,r,s,a){this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=i,this.view.offsetY=r,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){const e=(this.right-this.left)/(2*this.zoom),t=(this.top-this.bottom)/(2*this.zoom),i=(this.right+this.left)/2,r=(this.top+this.bottom)/2;let s=i-e,a=i+e,o=r+t,l=r-t;if(this.view!==null&&this.view.enabled){const c=(this.right-this.left)/this.view.fullWidth/this.zoom,f=(this.top-this.bottom)/this.view.fullHeight/this.zoom;s+=c*this.view.offsetX,a=s+c*this.view.width,o-=f*this.view.offsetY,l=o-f*this.view.height}this.projectionMatrix.makeOrthographic(s,a,o,l,this.near,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){const t=super.toJSON(e);return t.object.zoom=this.zoom,t.object.left=this.left,t.object.right=this.right,t.object.top=this.top,t.object.bottom=this.bottom,t.object.near=this.near,t.object.far=this.far,this.view!==null&&(t.object.view=Object.assign({},this.view)),t}}class my extends vd{constructor(){super(new Sv(-5,5,5,-5,.5,500)),this.isDirectionalLightShadow=!0}}class Ra extends md{constructor(e,t){super(e,t),this.isDirectionalLight=!0,this.type="DirectionalLight",this.position.copy(gn.DEFAULT_UP),this.updateMatrix(),this.target=new gn,this.shadow=new my}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.target=e.target.clone(),this.shadow=e.shadow.clone(),this}toJSON(e){const t=super.toJSON(e);return t.object.shadow=this.shadow.toJSON(),t.object.target=this.target.uuid,t}}const ia=-90,ra=1;class _d extends gn{constructor(e,t,i){super(),this.type="CubeCamera",this.renderTarget=i,this.coordinateSystem=null,this.activeMipmapLevel=0;const r=new fi(ia,ra,e,t);r.layers=this.layers,this.add(r);const s=new fi(ia,ra,e,t);s.layers=this.layers,this.add(s);const a=new fi(ia,ra,e,t);a.layers=this.layers,this.add(a);const o=new fi(ia,ra,e,t);o.layers=this.layers,this.add(o);const l=new fi(ia,ra,e,t);l.layers=this.layers,this.add(l);const c=new fi(ia,ra,e,t);c.layers=this.layers,this.add(c)}updateCoordinateSystem(){const e=this.coordinateSystem,t=this.children.concat(),[i,r,s,a,o,l]=t;for(const c of t)this.remove(c);if(e===Gi)i.up.set(0,1,0),i.lookAt(1,0,0),r.up.set(0,1,0),r.lookAt(-1,0,0),s.up.set(0,0,-1),s.lookAt(0,1,0),a.up.set(0,0,1),a.lookAt(0,-1,0),o.up.set(0,1,0),o.lookAt(0,0,1),l.up.set(0,1,0),l.lookAt(0,0,-1);else if(e===wo)i.up.set(0,-1,0),i.lookAt(-1,0,0),r.up.set(0,-1,0),r.lookAt(1,0,0),s.up.set(0,0,1),s.lookAt(0,1,0),a.up.set(0,0,-1),a.lookAt(0,-1,0),o.up.set(0,-1,0),o.lookAt(0,0,1),l.up.set(0,-1,0),l.lookAt(0,0,-1);else throw new Error("THREE.CubeCamera.updateCoordinateSystem(): Invalid coordinate system: "+e);for(const c of t)this.add(c),c.updateMatrixWorld()}update(e,t){this.parent===null&&this.updateMatrixWorld();const{renderTarget:i,activeMipmapLevel:r}=this;this.coordinateSystem!==e.coordinateSystem&&(this.coordinateSystem=e.coordinateSystem,this.updateCoordinateSystem());const[s,a,o,l,c,f]=this.children,d=e.getRenderTarget(),h=e.getActiveCubeFace(),p=e.getActiveMipmapLevel(),v=e.xr.enabled;e.xr.enabled=!1;const x=i.texture.mipmapsAutoUpdate;i.texture.mipmapsAutoUpdate=!1;let m=!1;e.isWebGLRenderer===!0?m=e.state.buffers.depth.getReversed():m=e.reversedDepthBuffer,e.setRenderTarget(i,0,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,s),e.setRenderTarget(i,1,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,a),e.setRenderTarget(i,2,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,o),e.setRenderTarget(i,3,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,l),e.setRenderTarget(i,4,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,c),i.texture.mipmapsAutoUpdate=x,e.setRenderTarget(i,5,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,f),e.setRenderTarget(d,h,p),e.xr.enabled=v,i.texture.needsPMREMUpdate=!0}}class vy extends fi{constructor(e=[]){super(),this.isArrayCamera=!0,this.isMultiViewCamera=!1,this.cameras=e,this.perCameraFrustumCulled=!1}}function Bh(n,e,t,i){const r=_y(i);switch(t){case Gm:return n*e;case ad:return n*e/r.components*r.byteLength;case od:return n*e/r.components*r.byteLength;case Us:return n*e*2/r.components*r.byteLength;case ld:return n*e*2/r.components*r.byteLength;case Hm:return n*e*3/r.components*r.byteLength;case tr:return n*e*4/r.components*r.byteLength;case cd:return n*e*4/r.components*r.byteLength;case Ll:case Il:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*8;case Nl:case Dl:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*16;case Wu:case qu:return Math.max(n,16)*Math.max(e,8)/4;case Vu:case Xu:return Math.max(n,8)*Math.max(e,8)/2;case Yu:case Zu:case Ku:case $u:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*8;case Ju:case Jl:case Qu:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*16;case ju:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*16;case ef:return Math.floor((n+4)/5)*Math.floor((e+3)/4)*16;case tf:return Math.floor((n+4)/5)*Math.floor((e+4)/5)*16;case nf:return Math.floor((n+5)/6)*Math.floor((e+4)/5)*16;case rf:return Math.floor((n+5)/6)*Math.floor((e+5)/6)*16;case sf:return Math.floor((n+7)/8)*Math.floor((e+4)/5)*16;case af:return Math.floor((n+7)/8)*Math.floor((e+5)/6)*16;case of:return Math.floor((n+7)/8)*Math.floor((e+7)/8)*16;case lf:return Math.floor((n+9)/10)*Math.floor((e+4)/5)*16;case cf:return Math.floor((n+9)/10)*Math.floor((e+5)/6)*16;case uf:return Math.floor((n+9)/10)*Math.floor((e+7)/8)*16;case ff:return Math.floor((n+9)/10)*Math.floor((e+9)/10)*16;case df:return Math.floor((n+11)/12)*Math.floor((e+9)/10)*16;case hf:return Math.floor((n+11)/12)*Math.floor((e+11)/12)*16;case pf:case mf:case vf:return Math.ceil(n/4)*Math.ceil(e/4)*16;case _f:case gf:return Math.ceil(n/4)*Math.ceil(e/4)*8;case Kl:case xf:return Math.ceil(n/4)*Math.ceil(e/4)*16}throw new Error(`Unable to determine texture byte length for ${t} format.`)}function _y(n){switch(n){case hi:case Om:return{byteLength:1,components:1};case bo:case zm:case dr:return{byteLength:2,components:1};case rd:case sd:return{byteLength:2,components:4};case fr:case id:case bi:return{byteLength:4,components:1};case km:case Bm:return{byteLength:4,components:3}}throw new Error(`THREE.TextureUtils: Unknown texture type ${n}.`)}typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("register",{detail:{revision:jf}}));typeof window<"u"&&(window.__THREE__?vt("WARNING: Multiple instances of Three.js being imported."):window.__THREE__=jf);/**
 * @license
 * Copyright 2010-2026 Three.js Authors
 * SPDX-License-Identifier: MIT
 */function bv(){let n=null,e=!1,t=null,i=null;function r(s,a){i=n.requestAnimationFrame(r),t(s,a)}return{start:function(){e!==!0&&t!==null&&n!==null&&(i=n.requestAnimationFrame(r),e=!0)},stop:function(){n!==null&&n.cancelAnimationFrame(i),e=!1},setAnimationLoop:function(s){t=s},setContext:function(s){n=s}}}function gy(n){const e=new WeakMap;function t(l,c){const f=l.array,d=l.usage,h=f.byteLength,p=n.createBuffer();n.bindBuffer(c,p),n.bufferData(c,f,d),l.onUploadCallback();let v;if(f instanceof Float32Array)v=n.FLOAT;else if(typeof Float16Array<"u"&&f instanceof Float16Array)v=n.HALF_FLOAT;else if(f instanceof Uint16Array)v=n.UNSIGNED_SHORT;else if(f instanceof Int16Array)v=n.SHORT;else if(f instanceof Uint32Array)v=n.UNSIGNED_INT;else if(f instanceof Int32Array)v=n.INT;else if(f instanceof Int8Array)v=n.BYTE;else if(f instanceof Uint8Array)v=n.UNSIGNED_BYTE;else if(f instanceof Uint8ClampedArray)v=n.UNSIGNED_BYTE;else throw new Error("THREE.WebGLAttributes: Unsupported buffer data format: "+f);return{buffer:p,type:v,bytesPerElement:f.BYTES_PER_ELEMENT,version:l.version,size:h}}function i(l,c,f){const d=c.array,h=c.updateRanges;if(n.bindBuffer(f,l),h.length===0)n.bufferSubData(f,0,d);else{h.sort(r);let p=0;for(let v=1;v<h.length;v++){const x=h[p],m=h[v];m.start<=x.start+x.count+1?x.count=Math.max(x.count,m.start+m.count-x.start):(++p,h[p]=m)}h.length=p+1;for(let v=0,x=h.length;v<x;v++){const m=h[v];n.bufferSubData(f,m.start*d.BYTES_PER_ELEMENT,d,m.start,m.count)}c.clearUpdateRanges()}c.onUploadCallback()}function r(l,c){return l.start-c.start}function s(l){return l.isInterleavedBufferAttribute&&(l=l.data),e.get(l)}function a(l){l.isInterleavedBufferAttribute&&(l=l.data);const c=e.get(l);c&&(n.deleteBuffer(c.buffer),e.delete(l))}function o(l,c){if(l.isInterleavedBufferAttribute&&(l=l.data),l.isGLBufferAttribute){const d=e.get(l);(!d||d.version<l.version)&&e.set(l,{buffer:l.buffer,type:l.type,bytesPerElement:l.elementSize,version:l.version});return}const f=e.get(l);if(f===void 0)e.set(l,t(l,c));else if(f.version<l.version){if(f.size!==l.array.byteLength)throw new Error("THREE.WebGLAttributes: The size of the buffer attribute's array buffer does not match the original size. Resizing buffer attributes is not supported.");i(f.buffer,l,c),f.version=l.version}}return{get:s,remove:a,update:o}}var xy=`#ifdef USE_ALPHAHASH
	if ( diffuseColor.a < getAlphaHashThreshold( vPosition ) ) discard;
#endif`,My=`#ifdef USE_ALPHAHASH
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
#endif`,yy=`#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, vAlphaMapUv ).g;
#endif`,Sy=`#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,by=`#ifdef USE_ALPHATEST
	#ifdef ALPHA_TO_COVERAGE
	diffuseColor.a = smoothstep( alphaTest, alphaTest + fwidth( diffuseColor.a ), diffuseColor.a );
	if ( diffuseColor.a == 0.0 ) discard;
	#else
	if ( diffuseColor.a < alphaTest ) discard;
	#endif
#endif`,wy=`#ifdef USE_ALPHATEST
	uniform float alphaTest;
#endif`,Ey=`#ifdef USE_AOMAP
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
#endif`,Ty=`#ifdef USE_AOMAP
	uniform sampler2D aoMap;
	uniform float aoMapIntensity;
#endif`,Ay=`#ifdef USE_BATCHING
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
#endif`,Ry=`#ifdef USE_BATCHING
	mat4 batchingMatrix = getBatchingMatrix( getIndirectIndex( gl_DrawID ) );
#endif`,Cy=`vec3 transformed = vec3( position );
#ifdef USE_ALPHAHASH
	vPosition = vec3( position );
#endif`,Py=`vec3 objectNormal = vec3( normal );
#ifdef USE_TANGENT
	vec3 objectTangent = vec3( tangent.xyz );
#endif`,Ly=`float G_BlinnPhong_Implicit( ) {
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
} // validated`,Iy=`#ifdef USE_IRIDESCENCE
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
#endif`,Ny=`#ifdef USE_BUMPMAP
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
#endif`,Dy=`#if NUM_CLIPPING_PLANES > 0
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
#endif`,Uy=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
	uniform vec4 clippingPlanes[ NUM_CLIPPING_PLANES ];
#endif`,Fy=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
#endif`,Oy=`#if NUM_CLIPPING_PLANES > 0
	vClipPosition = - mvPosition.xyz;
#endif`,zy=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	diffuseColor *= vColor;
#endif`,ky=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	varying vec4 vColor;
#endif`,By=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	varying vec4 vColor;
#endif`,Gy=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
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
#endif`,Hy=`#define PI 3.141592653589793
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
} // validated`,Vy=`vec3 transformedNormal = objectNormal;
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
#endif`,Wy=`#ifdef USE_DISPLACEMENTMAP
	uniform sampler2D displacementMap;
	uniform float displacementScale;
	uniform float displacementBias;
#endif`,Xy=`#ifdef USE_DISPLACEMENTMAP
	transformed += normalize( objectNormal ) * ( texture2D( displacementMap, vDisplacementMapUv ).x * displacementScale + displacementBias );
#endif`,qy=`#ifdef USE_EMISSIVEMAP
	vec4 emissiveColor = texture2D( emissiveMap, vEmissiveMapUv );
	#ifdef DECODE_VIDEO_TEXTURE_EMISSIVE
		emissiveColor = sRGBTransferEOTF( emissiveColor );
	#endif
	totalEmissiveRadiance *= emissiveColor.rgb;
#endif`,Yy=`#ifdef USE_EMISSIVEMAP
	uniform sampler2D emissiveMap;
#endif`,Zy="gl_FragColor = linearToOutputTexel( gl_FragColor );",Jy=`vec4 LinearTransferOETF( in vec4 value ) {
	return value;
}
vec4 sRGBTransferEOTF( in vec4 value ) {
	return vec4( mix( pow( value.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), value.rgb * 0.0773993808, vec3( lessThanEqual( value.rgb, vec3( 0.04045 ) ) ) ), value.a );
}
vec4 sRGBTransferOETF( in vec4 value ) {
	return vec4( mix( pow( value.rgb, vec3( 0.41666 ) ) * 1.055 - vec3( 0.055 ), value.rgb * 12.92, vec3( lessThanEqual( value.rgb, vec3( 0.0031308 ) ) ) ), value.a );
}`,Ky=`#ifdef USE_ENVMAP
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
#endif`,$y=`#ifdef USE_ENVMAP
	uniform float envMapIntensity;
	uniform mat3 envMapRotation;
	uniform samplerCube envMap;
	#ifdef ENVMAP_TYPE_PMREM
		float roughnessToMip( const in float roughness ) {
			float r = clamp( roughness, 0.0, 1.0 );
			return ENVMAP_MAX_LOD * r * ( 2.0 - r );
		}
	#endif
#endif`,Qy=`#ifdef USE_ENVMAP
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
#endif`,jy=`#ifdef USE_ENVMAP
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		
		varying vec3 vWorldPosition;
	#else
		varying vec3 vReflect;
		uniform float refractionRatio;
	#endif
#endif`,eS=`#ifdef USE_ENVMAP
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
#endif`,tS=`#ifdef USE_FOG
	vFogDepth = - mvPosition.z;
#endif`,nS=`#ifdef USE_FOG
	varying float vFogDepth;
#endif`,iS=`#ifdef USE_FOG
	#ifdef FOG_EXP2
		float fogFactor = 1.0 - exp( - fogDensity * fogDensity * vFogDepth * vFogDepth );
	#else
		float fogFactor = smoothstep( fogNear, fogFar, vFogDepth );
	#endif
	gl_FragColor.rgb = mix( gl_FragColor.rgb, fogColor, fogFactor );
#endif`,rS=`#ifdef USE_FOG
	uniform vec3 fogColor;
	varying float vFogDepth;
	#ifdef FOG_EXP2
		uniform float fogDensity;
	#else
		uniform float fogNear;
		uniform float fogFar;
	#endif
#endif`,sS=`#ifdef USE_GRADIENTMAP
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
}`,aS=`#ifdef USE_LIGHTMAP
	uniform sampler2D lightMap;
	uniform float lightMapIntensity;
#endif`,oS=`LambertMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularStrength = specularStrength;`,lS=`varying vec3 vViewPosition;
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
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Lambert`,cS=`uniform bool receiveShadow;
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
#include <lightprobes_pars_fragment>`,uS=`#ifdef USE_ANISOTROPY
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
#endif`,fS=`ToonMaterial material;
material.diffuseColor = diffuseColor.rgb;`,dS=`varying vec3 vViewPosition;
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
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Toon`,hS=`BlinnPhongMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularColor = specular;
material.specularShininess = shininess;
material.specularStrength = specularStrength;`,pS=`varying vec3 vViewPosition;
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
#define RE_IndirectDiffuse		RE_IndirectDiffuse_BlinnPhong`,mS=`PhysicalMaterial material;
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
#endif`,vS=`uniform sampler2D dfgLUT;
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
}`,_S=`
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
#endif`,gS=`#if defined( RE_IndirectDiffuse )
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
#endif`,xS=`#if defined( RE_IndirectDiffuse )
	RE_IndirectDiffuse( irradiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif
#if defined( RE_IndirectSpecular )
	RE_IndirectSpecular( radiance, clearcoatRadiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif`,MS=`#if NUM_LIGHT_PROBE_GRIDS > 0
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
#endif`,yS=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	gl_FragDepth = vIsPerspective == 0.0 ? gl_FragCoord.z : log2( vFragDepth ) * logDepthBufFC * 0.5;
#endif`,SS=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	uniform float logDepthBufFC;
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,bS=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,wS=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	vFragDepth = 1.0 + gl_Position.w;
	vIsPerspective = float( isPerspectiveMatrix( projectionMatrix ) );
#endif`,ES=`#ifdef USE_MAP
	vec4 sampledDiffuseColor = texture2D( map, vMapUv );
	#ifdef DECODE_VIDEO_TEXTURE
		sampledDiffuseColor = sRGBTransferEOTF( sampledDiffuseColor );
	#endif
	diffuseColor *= sampledDiffuseColor;
#endif`,TS=`#ifdef USE_MAP
	uniform sampler2D map;
#endif`,AS=`#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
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
#endif`,RS=`#if defined( USE_POINTS_UV )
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
#endif`,CS=`float metalnessFactor = metalness;
#ifdef USE_METALNESSMAP
	vec4 texelMetalness = texture2D( metalnessMap, vMetalnessMapUv );
	metalnessFactor *= texelMetalness.b;
#endif`,PS=`#ifdef USE_METALNESSMAP
	uniform sampler2D metalnessMap;
#endif`,LS=`#ifdef USE_INSTANCING_MORPH
	float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	float morphTargetBaseInfluence = texelFetch( morphTexture, ivec2( 0, gl_InstanceID ), 0 ).r;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		morphTargetInfluences[i] =  texelFetch( morphTexture, ivec2( i + 1, gl_InstanceID ), 0 ).r;
	}
#endif`,IS=`#if defined( USE_MORPHCOLORS )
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
#endif`,NS=`#ifdef USE_MORPHNORMALS
	objectNormal *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) objectNormal += getMorph( gl_VertexID, i, 1 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,DS=`#ifdef USE_MORPHTARGETS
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
#endif`,US=`#ifdef USE_MORPHTARGETS
	transformed *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) transformed += getMorph( gl_VertexID, i, 0 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,FS=`float faceDirection = gl_FrontFacing ? 1.0 : - 1.0;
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
vec3 nonPerturbedNormal = normal;`,OS=`#ifdef USE_NORMALMAP_OBJECTSPACE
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
#endif`,zS=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,kS=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,BS=`#ifndef FLAT_SHADED
	vNormal = normalize( transformedNormal );
	#ifdef USE_TANGENT
		vTangent = normalize( transformedTangent );
		vBitangent = normalize( cross( vNormal, vTangent ) * tangent.w );
		#ifdef FLIP_SIDED
			vBitangent = - vBitangent;
		#endif
	#endif
#endif`,GS=`#ifdef USE_NORMALMAP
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
#endif`,HS=`#ifdef USE_CLEARCOAT
	vec3 clearcoatNormal = nonPerturbedNormal;
#endif`,VS=`#ifdef USE_CLEARCOAT_NORMALMAP
	vec3 clearcoatMapN = texture2D( clearcoatNormalMap, vClearcoatNormalMapUv ).xyz * 2.0 - 1.0;
	clearcoatMapN.xy *= clearcoatNormalScale;
	clearcoatNormal = normalize( tbn2 * clearcoatMapN );
#endif`,WS=`#ifdef USE_CLEARCOATMAP
	uniform sampler2D clearcoatMap;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform sampler2D clearcoatNormalMap;
	uniform vec2 clearcoatNormalScale;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform sampler2D clearcoatRoughnessMap;
#endif`,XS=`#ifdef USE_IRIDESCENCEMAP
	uniform sampler2D iridescenceMap;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform sampler2D iridescenceThicknessMap;
#endif`,qS=`#ifdef OPAQUE
diffuseColor.a = 1.0;
#endif
#ifdef USE_TRANSMISSION
diffuseColor.a *= material.transmissionAlpha;
#endif
gl_FragColor = vec4( outgoingLight, diffuseColor.a );`,YS=`vec3 packNormalToRGB( const in vec3 normal ) {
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
}`,ZS=`#ifdef PREMULTIPLIED_ALPHA
	gl_FragColor.rgb *= gl_FragColor.a;
#endif`,JS=`vec4 mvPosition = vec4( transformed, 1.0 );
#ifdef USE_BATCHING
	mvPosition = batchingMatrix * mvPosition;
#endif
#ifdef USE_INSTANCING
	mvPosition = instanceMatrix * mvPosition;
#endif
mvPosition = modelViewMatrix * mvPosition;
gl_Position = projectionMatrix * mvPosition;`,KS=`#ifdef DITHERING
	gl_FragColor.rgb = dithering( gl_FragColor.rgb );
#endif`,$S=`#ifdef DITHERING
	vec3 dithering( vec3 color ) {
		float grid_position = rand( gl_FragCoord.xy );
		vec3 dither_shift_RGB = vec3( 0.25 / 255.0, -0.25 / 255.0, 0.25 / 255.0 );
		dither_shift_RGB = mix( 2.0 * dither_shift_RGB, -2.0 * dither_shift_RGB, grid_position );
		return color + dither_shift_RGB;
	}
#endif`,QS=`float roughnessFactor = roughness;
#ifdef USE_ROUGHNESSMAP
	vec4 texelRoughness = texture2D( roughnessMap, vRoughnessMapUv );
	roughnessFactor *= texelRoughness.g;
#endif`,jS=`#ifdef USE_ROUGHNESSMAP
	uniform sampler2D roughnessMap;
#endif`,eb=`#if NUM_SPOT_LIGHT_COORDS > 0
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
#endif`,tb=`#if NUM_SPOT_LIGHT_COORDS > 0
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
#endif`,nb=`#if ( defined( USE_SHADOWMAP ) && ( NUM_DIR_LIGHT_SHADOWS > 0 || NUM_SUN_LIGHT_SHADOWS > 0 || NUM_POINT_LIGHT_SHADOWS > 0 ) ) || ( NUM_SPOT_LIGHT_COORDS > 0 )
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
#endif`,ib=`float getShadowMask() {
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
}`,rb=`#ifdef USE_SKINNING
	mat4 boneMatX = getBoneMatrix( skinIndex.x );
	mat4 boneMatY = getBoneMatrix( skinIndex.y );
	mat4 boneMatZ = getBoneMatrix( skinIndex.z );
	mat4 boneMatW = getBoneMatrix( skinIndex.w );
#endif`,sb=`#ifdef USE_SKINNING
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
#endif`,ab=`#ifdef USE_SKINNING
	vec4 skinVertex = bindMatrix * vec4( transformed, 1.0 );
	vec4 skinned = vec4( 0.0 );
	skinned += boneMatX * skinVertex * skinWeight.x;
	skinned += boneMatY * skinVertex * skinWeight.y;
	skinned += boneMatZ * skinVertex * skinWeight.z;
	skinned += boneMatW * skinVertex * skinWeight.w;
	transformed = ( bindMatrixInverse * skinned ).xyz;
#endif`,ob=`#ifdef USE_SKINNING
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
#endif`,lb=`float specularStrength;
#ifdef USE_SPECULARMAP
	vec4 texelSpecular = texture2D( specularMap, vSpecularMapUv );
	specularStrength = texelSpecular.r;
#else
	specularStrength = 1.0;
#endif`,cb=`#ifdef USE_SPECULARMAP
	uniform sampler2D specularMap;
#endif`,ub=`#if defined( TONE_MAPPING )
	gl_FragColor.rgb = toneMapping( gl_FragColor.rgb );
#endif`,fb=`#ifndef saturate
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
vec3 CustomToneMapping( vec3 color ) { return color; }`,db=`#ifdef USE_TRANSMISSION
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
#endif`,hb=`#ifdef USE_TRANSMISSION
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
#endif`,pb=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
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
#endif`,mb=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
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
#endif`,vb=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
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
#endif`,_b=`#if defined( USE_ENVMAP ) || defined( DISTANCE ) || defined ( USE_SHADOWMAP ) || defined ( USE_TRANSMISSION ) || NUM_SPOT_LIGHT_COORDS > 0
	vec4 worldPosition = vec4( transformed, 1.0 );
	#ifdef USE_BATCHING
		worldPosition = batchingMatrix * worldPosition;
	#endif
	#ifdef USE_INSTANCING
		worldPosition = instanceMatrix * worldPosition;
	#endif
	worldPosition = modelMatrix * worldPosition;
#endif`;const gb=`varying vec2 vUv;
uniform mat3 uvTransform;
void main() {
	vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	gl_Position = vec4( position.xy, 1.0, 1.0 );
}`,xb=`uniform sampler2D t2D;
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
}`,Mb=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,yb=`uniform float backgroundBlurriness;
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
}`,Sb=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,bb=`uniform samplerCube tCube;
uniform float tFlip;
uniform float opacity;
varying vec3 vWorldDirection;
void main() {
	vec4 texColor = textureCube( tCube, vec3( tFlip * vWorldDirection.x, vWorldDirection.yz ) );
	gl_FragColor = texColor;
	gl_FragColor.a *= opacity;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,wb=`#include <common>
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
}`,Eb=`#if DEPTH_PACKING == 3200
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
}`,Tb=`#define DISTANCE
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
}`,Ab=`#define DISTANCE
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
}`,Rb=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
}`,Cb=`uniform sampler2D tEquirect;
varying vec3 vWorldDirection;
#include <common>
void main() {
	vec3 direction = normalize( vWorldDirection );
	vec2 sampleUV = equirectUv( direction );
	gl_FragColor = texture2D( tEquirect, sampleUV );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,Pb=`uniform float scale;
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
}`,Lb=`uniform vec3 diffuse;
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
}`,Ib=`#include <common>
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
}`,Nb=`uniform vec3 diffuse;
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
}`,Db=`#define LAMBERT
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
}`,Ub=`#define LAMBERT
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
}`,Fb=`#define MATCAP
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
}`,Ob=`#define MATCAP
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
}`,zb=`#define NORMAL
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
}`,kb=`#define NORMAL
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
}`,Bb=`#define PHONG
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
}`,Gb=`#define PHONG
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
}`,Hb=`#define STANDARD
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
}`,Vb=`#define STANDARD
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
}`,Wb=`#define TOON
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
}`,Xb=`#define TOON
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
}`,qb=`uniform float size;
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
}`,Yb=`uniform vec3 diffuse;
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
}`,Zb=`#include <common>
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
}`,Jb=`uniform vec3 color;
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
}`,Kb=`uniform float rotation;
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
}`,$b=`uniform vec3 diffuse;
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
}`,bt={alphahash_fragment:xy,alphahash_pars_fragment:My,alphamap_fragment:yy,alphamap_pars_fragment:Sy,alphatest_fragment:by,alphatest_pars_fragment:wy,aomap_fragment:Ey,aomap_pars_fragment:Ty,batching_pars_vertex:Ay,batching_vertex:Ry,begin_vertex:Cy,beginnormal_vertex:Py,bsdfs:Ly,iridescence_fragment:Iy,bumpmap_pars_fragment:Ny,clipping_planes_fragment:Dy,clipping_planes_pars_fragment:Uy,clipping_planes_pars_vertex:Fy,clipping_planes_vertex:Oy,color_fragment:zy,color_pars_fragment:ky,color_pars_vertex:By,color_vertex:Gy,common:Hy,defaultnormal_vertex:Vy,displacementmap_pars_vertex:Wy,displacementmap_vertex:Xy,emissivemap_fragment:qy,emissivemap_pars_fragment:Yy,colorspace_fragment:Zy,colorspace_pars_fragment:Jy,envmap_fragment:Ky,envmap_common_pars_fragment:$y,envmap_pars_fragment:Qy,envmap_pars_vertex:jy,envmap_physical_pars_fragment:uS,envmap_vertex:eS,fog_vertex:tS,fog_pars_vertex:nS,fog_fragment:iS,fog_pars_fragment:rS,gradientmap_pars_fragment:sS,lightmap_pars_fragment:aS,lights_lambert_fragment:oS,lights_lambert_pars_fragment:lS,lights_pars_begin:cS,lights_toon_fragment:fS,lights_toon_pars_fragment:dS,lights_phong_fragment:hS,lights_phong_pars_fragment:pS,lights_physical_fragment:mS,lights_physical_pars_fragment:vS,lights_fragment_begin:_S,lights_fragment_maps:gS,lights_fragment_end:xS,lightprobes_pars_fragment:MS,logdepthbuf_fragment:yS,logdepthbuf_pars_fragment:SS,logdepthbuf_pars_vertex:bS,logdepthbuf_vertex:wS,map_fragment:ES,map_pars_fragment:TS,map_particle_fragment:AS,map_particle_pars_fragment:RS,metalnessmap_fragment:CS,metalnessmap_pars_fragment:PS,morphinstance_vertex:LS,morphcolor_vertex:IS,morphnormal_vertex:NS,morphtarget_pars_vertex:DS,morphtarget_vertex:US,normal_fragment_begin:FS,normal_fragment_maps:OS,normal_pars_fragment:zS,normal_pars_vertex:kS,normal_vertex:BS,normalmap_pars_fragment:GS,clearcoat_normal_fragment_begin:HS,clearcoat_normal_fragment_maps:VS,clearcoat_pars_fragment:WS,iridescence_pars_fragment:XS,opaque_fragment:qS,packing:YS,premultiplied_alpha_fragment:ZS,project_vertex:JS,dithering_fragment:KS,dithering_pars_fragment:$S,roughnessmap_fragment:QS,roughnessmap_pars_fragment:jS,shadowmap_pars_fragment:eb,shadowmap_pars_vertex:tb,shadowmap_vertex:nb,shadowmask_pars_fragment:ib,skinbase_vertex:rb,skinning_pars_vertex:sb,skinning_vertex:ab,skinnormal_vertex:ob,specularmap_fragment:lb,specularmap_pars_fragment:cb,tonemapping_fragment:ub,tonemapping_pars_fragment:fb,transmission_fragment:db,transmission_pars_fragment:hb,uv_pars_fragment:pb,uv_pars_vertex:mb,uv_vertex:vb,worldpos_vertex:_b,background_vert:gb,background_frag:xb,backgroundCube_vert:Mb,backgroundCube_frag:yb,cube_vert:Sb,cube_frag:bb,depth_vert:wb,depth_frag:Eb,distance_vert:Tb,distance_frag:Ab,equirect_vert:Rb,equirect_frag:Cb,linedashed_vert:Pb,linedashed_frag:Lb,meshbasic_vert:Ib,meshbasic_frag:Nb,meshlambert_vert:Db,meshlambert_frag:Ub,meshmatcap_vert:Fb,meshmatcap_frag:Ob,meshnormal_vert:zb,meshnormal_frag:kb,meshphong_vert:Bb,meshphong_frag:Gb,meshphysical_vert:Hb,meshphysical_frag:Vb,meshtoon_vert:Wb,meshtoon_frag:Xb,points_vert:qb,points_frag:Yb,shadow_vert:Zb,shadow_frag:Jb,sprite_vert:Kb,sprite_frag:$b};class gd extends rr{constructor(e=1,t={}){super(e,e,t),this.isWebGLCubeRenderTarget=!0;const i={width:e,height:e,depth:1},r=[i,i,i,i,i,i];this.texture=new lv(r),this._setTextureOptions(t),this.texture.isRenderTargetTexture=!0}fromEquirectangularTexture(e,t){this.texture.type=t.type,this.texture.colorSpace=t.colorSpace,this.texture.generateMipmaps=t.generateMipmaps,this.texture.minFilter=t.minFilter,this.texture.magFilter=t.magFilter;const i={uniforms:{tEquirect:{value:null}},vertexShader:`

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
			`},r=new Zn(5,5,5),s=new Hi({name:"CubemapFromEquirect",uniforms:Aa(i.uniforms),vertexShader:i.vertexShader,fragmentShader:i.fragmentShader,side:Kn,blending:fa});s.uniforms.tEquirect.value=t;const a=new Cn(r,s),o=t.minFilter;return t.minFilter===ba&&(t.minFilter=ii),new _d(1,10,this).update(e,a),t.minFilter=o,a.geometry.dispose(),a.material.dispose(),this}clear(e,t=!0,i=!0,r=!0){const s=e.getRenderTarget();for(let a=0;a<6;a++)e.setRenderTarget(this,a),e.clear(t,i,r);e.setRenderTarget(s)}}class wv{constructor(e,t){this._renderer=e,this._name=t,this._cubeCamera=new _d(1,10,null),this._boxMesh=new Cn(new Zn(5,5,5),null),this._cubemapMaterial=null,this._equirectMaterial=null}fromTexture(e,t){let i;return e.mapping===os||e.mapping===Ds?(this._cubemapMaterial===null&&(this._cubemapMaterial=Hh(this._name)),i=this._cubemapMaterial,i.uniforms.flipEnvMap.value=e.isRenderTargetTexture===!1?-1:1):(this._equirectMaterial===null&&(this._equirectMaterial=Gh(this._name)),i=this._equirectMaterial),i.uniforms.envMap.value=e,this.render(t,0,i),t}render(e,t,i){const r=this._boxMesh,s=this._cubeCamera;r.material=i,s.renderTarget=e,s.activeMipmapLevel=t;const a=e.width>>t;e.viewport.set(0,0,a,a),s.update(this._renderer,r),e.viewport.set(0,0,e.width,e.height)}compileCubemapShader(){this._cubemapMaterial===null&&(this._cubemapMaterial=Hh(this._name),this._compileMaterial(this._cubemapMaterial))}compileEquirectangularShader(){this._equirectMaterial===null&&(this._equirectMaterial=Gh(this._name),this._compileMaterial(this._equirectMaterial))}dispose(){this._cubemapMaterial!==null&&this._cubemapMaterial.dispose(),this._equirectMaterial!==null&&this._equirectMaterial.dispose(),this._boxMesh.geometry.dispose()}_compileMaterial(e){this._boxMesh.material=e,this._renderer.compile(this._boxMesh,this._cubeCamera.children[0])}}function sc(n,e,t){return new gd(n,{minFilter:ba,generateMipmaps:e,type:dr,colorSpace:Ql,depthBuffer:t})}function za(n,e,t){return new Hi({name:n,uniforms:e,vertexShader:bt.cube_vert,fragmentShader:t,side:Kn,blending:fa,depthTest:!1,depthWrite:!1})}function Gh(n){return za(n+"EquirectangularToCubemap",{envMap:{value:null}},`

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
	`)}function Hh(n){return za(n+"CubemapToCubemap",{envMap:{value:null},flipEnvMap:{value:-1}},`

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float flipEnvMap;

		void main() {

			gl_FragColor = vec4( textureLod( envMap, vec3( flipEnvMap * vWorldDirection.x, vWorldDirection.yz ), 0.0 ).rgb, 1.0 );

		}
	`)}const Qb=256,Vh=256,jb=512;class ew{constructor(e){this._cubeMapGenerator=new wv(e,"BackgroundBlur"),this._sourceTarget=null,this._blurMaterial=null}fromTexture(e,t,i=null){const r=t*9-1,s=(r<0?Math.max(r+1,0):Math.pow(2,r))/64,a=Math.min(Math.max(Mf(6/s),16),Qb),o=Math.min(2*a,Vh),l=2/o,c=2/a,f=Math.max(Math.sqrt(Math.max(s*s-c*c/3-l*l/6,0)),.25*c);i!==null&&i.width!==a&&(i.dispose(),i=null),i===null&&(i=sc(a,!1,!1),i.texture.minFilter=ii);const d=this._getSourceTarget(e);this._blurMaterial===null&&(this._blurMaterial=tw());const h=this._blurMaterial.uniforms;return h.envMap.value=d.texture,h.falloff.value=-.5/(f*f),h.level.value=Math.log2(d.width/o),h.sourceSize.value=o,h.radius.value=a>16?Math.ceil(4*f/l):0,this._cubeMapGenerator.render(i,0,this._blurMaterial),i}dispose(){this._sourceTarget!==null&&this._sourceTarget.dispose(),this._blurMaterial!==null&&this._blurMaterial.dispose(),this._cubeMapGenerator.dispose()}_getSourceTarget(e){const t=e.image,r=e.mapping===os||e.mapping===Ds?t[0].width||t[0].image.width:t.width/8,s=Math.min(Math.max(Mf(r),Vh),jb);return this._sourceTarget!==null&&this._sourceTarget.width!==s&&(this._sourceTarget.dispose(),this._sourceTarget=null),this._sourceTarget===null&&(this._sourceTarget=sc(s,!0,!1)),this._cubeMapGenerator.fromTexture(e,this._sourceTarget),this._sourceTarget}}function tw(){return za("BackgroundBlur",{envMap:{value:null},falloff:{value:0},level:{value:0},sourceSize:{value:0},radius:{value:0}},`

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
	`)}const et={common:{diffuse:{value:new wt(16777215)},opacity:{value:1},map:{value:null},mapTransform:{value:new gt},alphaMap:{value:null},alphaMapTransform:{value:new gt},alphaTest:{value:0}},specularmap:{specularMap:{value:null},specularMapTransform:{value:new gt}},envmap:{envMap:{value:null},envMapRotation:{value:new gt},reflectivity:{value:1},ior:{value:1.5},refractionRatio:{value:.98},dfgLUT:{value:null}},aomap:{aoMap:{value:null},aoMapIntensity:{value:1},aoMapTransform:{value:new gt}},lightmap:{lightMap:{value:null},lightMapIntensity:{value:1},lightMapTransform:{value:new gt}},bumpmap:{bumpMap:{value:null},bumpMapTransform:{value:new gt},bumpScale:{value:1}},normalmap:{normalMap:{value:null},normalMapTransform:{value:new gt},normalScale:{value:new Ye(1,1)}},displacementmap:{displacementMap:{value:null},displacementMapTransform:{value:new gt},displacementScale:{value:1},displacementBias:{value:0}},emissivemap:{emissiveMap:{value:null},emissiveMapTransform:{value:new gt}},metalnessmap:{metalnessMap:{value:null},metalnessMapTransform:{value:new gt}},roughnessmap:{roughnessMap:{value:null},roughnessMapTransform:{value:new gt}},gradientmap:{gradientMap:{value:null}},fog:{fogDensity:{value:25e-5},fogNear:{value:1},fogFar:{value:2e3},fogColor:{value:new wt(16777215)}},lights:{ambientLightColor:{value:[]},sunLights:{value:[],properties:{direction:{},color:{}}},sunLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},sunShadowMatrix:{value:[]},sunShadowCascade:{value:[]},directionalLights:{value:[],properties:{direction:{},color:{}}},directionalLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},directionalShadowMatrix:{value:[]},spotLights:{value:[],properties:{color:{},position:{},direction:{},distance:{},coneCos:{},penumbraCos:{},decay:{}}},spotLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},spotLightMap:{value:[]},spotLightMatrix:{value:[]},pointLights:{value:[],properties:{color:{},position:{},decay:{},distance:{}}},pointLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{},shadowCameraNear:{},shadowCameraFar:{}}},pointShadowMatrix:{value:[]},hemisphereLights:{value:[],properties:{direction:{},skyColor:{},groundColor:{}}},rectAreaLights:{value:[],properties:{color:{},position:{},width:{},height:{}}},ltc_1:{value:null},ltc_2:{value:null},probesSH:{value:[]},probesMin:{value:[]},probesMax:{value:[]},probesResolution:{value:[]},probesIntensity:{value:[]}},points:{diffuse:{value:new wt(16777215)},opacity:{value:1},size:{value:1},scale:{value:1},map:{value:null},alphaMap:{value:null},alphaMapTransform:{value:new gt},alphaTest:{value:0},uvTransform:{value:new gt}},sprite:{diffuse:{value:new wt(16777215)},opacity:{value:1},center:{value:new Ye(.5,.5)},rotation:{value:0},map:{value:null},mapTransform:{value:new gt},alphaMap:{value:null},alphaMapTransform:{value:new gt},alphaTest:{value:0}}},Ki={basic:{uniforms:qn([et.common,et.specularmap,et.envmap,et.aomap,et.lightmap,et.fog]),vertexShader:bt.meshbasic_vert,fragmentShader:bt.meshbasic_frag},lambert:{uniforms:qn([et.common,et.specularmap,et.envmap,et.aomap,et.lightmap,et.emissivemap,et.bumpmap,et.normalmap,et.displacementmap,et.fog,et.lights,{emissive:{value:new wt(0)},envMapIntensity:{value:1}}]),vertexShader:bt.meshlambert_vert,fragmentShader:bt.meshlambert_frag},phong:{uniforms:qn([et.common,et.specularmap,et.envmap,et.aomap,et.lightmap,et.emissivemap,et.bumpmap,et.normalmap,et.displacementmap,et.fog,et.lights,{emissive:{value:new wt(0)},specular:{value:new wt(1118481)},shininess:{value:30},envMapIntensity:{value:1}}]),vertexShader:bt.meshphong_vert,fragmentShader:bt.meshphong_frag},standard:{uniforms:qn([et.common,et.envmap,et.aomap,et.lightmap,et.emissivemap,et.bumpmap,et.normalmap,et.displacementmap,et.roughnessmap,et.metalnessmap,et.fog,et.lights,{emissive:{value:new wt(0)},roughness:{value:1},metalness:{value:0},envMapIntensity:{value:1}}]),vertexShader:bt.meshphysical_vert,fragmentShader:bt.meshphysical_frag},toon:{uniforms:qn([et.common,et.aomap,et.lightmap,et.emissivemap,et.bumpmap,et.normalmap,et.displacementmap,et.gradientmap,et.fog,et.lights,{emissive:{value:new wt(0)}}]),vertexShader:bt.meshtoon_vert,fragmentShader:bt.meshtoon_frag},matcap:{uniforms:qn([et.common,et.bumpmap,et.normalmap,et.displacementmap,et.fog,{matcap:{value:null}}]),vertexShader:bt.meshmatcap_vert,fragmentShader:bt.meshmatcap_frag},points:{uniforms:qn([et.points,et.fog]),vertexShader:bt.points_vert,fragmentShader:bt.points_frag},dashed:{uniforms:qn([et.common,et.fog,{scale:{value:1},dashSize:{value:1},totalSize:{value:2}}]),vertexShader:bt.linedashed_vert,fragmentShader:bt.linedashed_frag},depth:{uniforms:qn([et.common,et.displacementmap]),vertexShader:bt.depth_vert,fragmentShader:bt.depth_frag},normal:{uniforms:qn([et.common,et.bumpmap,et.normalmap,et.displacementmap,{opacity:{value:1}}]),vertexShader:bt.meshnormal_vert,fragmentShader:bt.meshnormal_frag},sprite:{uniforms:qn([et.sprite,et.fog]),vertexShader:bt.sprite_vert,fragmentShader:bt.sprite_frag},background:{uniforms:{uvTransform:{value:new gt},t2D:{value:null},backgroundIntensity:{value:1}},vertexShader:bt.background_vert,fragmentShader:bt.background_frag},backgroundCube:{uniforms:{envMap:{value:null},backgroundBlurriness:{value:0},backgroundIntensity:{value:1},backgroundRotation:{value:new gt}},vertexShader:bt.backgroundCube_vert,fragmentShader:bt.backgroundCube_frag},cube:{uniforms:{tCube:{value:null},tFlip:{value:-1},opacity:{value:1}},vertexShader:bt.cube_vert,fragmentShader:bt.cube_frag},equirect:{uniforms:{tEquirect:{value:null}},vertexShader:bt.equirect_vert,fragmentShader:bt.equirect_frag},distance:{uniforms:qn([et.common,et.displacementmap,{referencePosition:{value:new te},nearDistance:{value:1},farDistance:{value:1e3}}]),vertexShader:bt.distance_vert,fragmentShader:bt.distance_frag},shadow:{uniforms:qn([et.lights,et.fog,{color:{value:new wt(0)},opacity:{value:1}}]),vertexShader:bt.shadow_vert,fragmentShader:bt.shadow_frag}};Ki.physical={uniforms:qn([Ki.standard.uniforms,{clearcoat:{value:0},clearcoatMap:{value:null},clearcoatMapTransform:{value:new gt},clearcoatNormalMap:{value:null},clearcoatNormalMapTransform:{value:new gt},clearcoatNormalScale:{value:new Ye(1,1)},clearcoatRoughness:{value:0},clearcoatRoughnessMap:{value:null},clearcoatRoughnessMapTransform:{value:new gt},diffuseRoughness:{value:0},diffuseRoughnessMap:{value:null},diffuseRoughnessMapTransform:{value:new gt},dispersion:{value:0},retroreflectivity:{value:0},iridescence:{value:0},iridescenceMap:{value:null},iridescenceMapTransform:{value:new gt},iridescenceIOR:{value:1.3},iridescenceThicknessMinimum:{value:100},iridescenceThicknessMaximum:{value:400},iridescenceThicknessMap:{value:null},iridescenceThicknessMapTransform:{value:new gt},sheen:{value:0},sheenColor:{value:new wt(0)},sheenColorMap:{value:null},sheenColorMapTransform:{value:new gt},sheenRoughness:{value:1},sheenRoughnessMap:{value:null},sheenRoughnessMapTransform:{value:new gt},transmission:{value:0},transmissionMap:{value:null},transmissionMapTransform:{value:new gt},transmissionSamplerSize:{value:new Ye},transmissionSamplerMap:{value:null},thickness:{value:0},thicknessMap:{value:null},thicknessMapTransform:{value:new gt},attenuationDistance:{value:0},attenuationColor:{value:new wt(0)},specularColor:{value:new wt(1,1,1)},specularColorMap:{value:null},specularColorMapTransform:{value:new gt},specularIntensity:{value:1},specularIntensityMap:{value:null},specularIntensityMapTransform:{value:new gt},anisotropyVector:{value:new Ye},anisotropyMap:{value:null},anisotropyMapTransform:{value:new gt}}]),vertexShader:bt.meshphysical_vert,fragmentShader:bt.meshphysical_frag};const Sl={r:0,b:0,g:0},nw=new zt,Ev=new gt;Ev.set(-1,0,0,0,1,0,0,0,1);function iw(n,e,t,i,r,s){const a=new wt(0);let o=r===!0?0:1,l,c,f=null,d=0,h=null,p=new WeakMap,v=null;function x(A){let T=A.isScene===!0?A.background:null;if(T&&T.isTexture){const g=T.mapping;(g===os||g===Ds||g===Cl||g===Pl)&&A.backgroundBlurriness>0&&T.isPMREMTexture===!1?T=m(A):T=e.get(T)}return T}function m(A){const T=A.background;let g=p.get(A);g===void 0&&(g={texture:null,version:0,blurriness:0,renderTarget:null,onTextureDispose:function(){g.texture.removeEventListener("dispose",g.onTextureDispose),g.texture=null,g.renderTarget.dispose(),g.renderTarget=null}},p.set(A,g));const E=A.backgroundBlurriness;if(g.texture!==T||g.version!==T.pmremVersion||g.blurriness!==E){const z=T.image;if(!(z&&(T.isCubeTexture===!0?z.length===6&&z.includes(void 0)===!1:z.height>0)))return null;v===null&&(v=new ew(n)),g.renderTarget=v.fromTexture(T,E,g.renderTarget),g.texture!==T&&(g.texture!==null&&g.texture.removeEventListener("dispose",g.onTextureDispose),T.addEventListener("dispose",g.onTextureDispose),g.texture=T),g.version=T.pmremVersion,g.blurriness=E}return g.renderTarget.texture}function _(A){let T=!1;const g=x(A);g===null?w(a,o):g&&g.isColor&&(w(g,1),T=!0);const E=n.xr.getEnvironmentBlendMode();E==="additive"?t.buffers.color.setClear(0,0,0,1,s):E==="alpha-blend"&&t.buffers.color.setClear(0,0,0,0,s),(n.autoClear||T)&&(t.buffers.depth.setTest(!0),t.buffers.depth.setMask(!0),t.buffers.color.setMask(!0),n.clear(n.autoClearColor,n.autoClearDepth,n.autoClearStencil))}function y(A,T){const g=x(T);g&&g.isCubeTexture?(c===void 0&&(c=new Cn(new Zn(1,1,1),new Hi({name:"BackgroundCubeMaterial",uniforms:Aa(Ki.backgroundCube.uniforms),vertexShader:Ki.backgroundCube.vertexShader,fragmentShader:Ki.backgroundCube.fragmentShader,side:Kn,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),c.geometry.deleteAttribute("normal"),c.geometry.deleteAttribute("uv"),c.onBeforeRender=function(E,z,C){this.matrixWorld.copyPosition(C.matrixWorld)},Object.defineProperty(c.material,"envMap",{get:function(){return this.uniforms.envMap.value}}),i.update(c)),c.material.uniforms.envMap.value=g,c.material.uniforms.backgroundBlurriness.value=T.backgroundBlurriness,c.material.uniforms.backgroundIntensity.value=T.backgroundIntensity,c.material.uniforms.backgroundRotation.value.setFromMatrix4(nw.makeRotationFromEuler(T.backgroundRotation)).transpose(),g.isRenderTargetTexture===!1&&c.material.uniforms.backgroundRotation.value.premultiply(Ev),c.material.toneMapped=Lt.getTransfer(g.colorSpace)!==kt,(f!==g||d!==g.version||h!==n.toneMapping)&&(c.material.needsUpdate=!0,f=g,d=g.version,h=n.toneMapping),c.layers.enableAll(),A.unshift(c,c.geometry,c.material,0,0,null)):g&&g.isTexture&&(l===void 0&&(l=new Cn(new ts(2,2),new Hi({name:"BackgroundMaterial",uniforms:Aa(Ki.background.uniforms),vertexShader:Ki.background.vertexShader,fragmentShader:Ki.background.fragmentShader,side:Ns,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),l.geometry.deleteAttribute("normal"),Object.defineProperty(l.material,"map",{get:function(){return this.uniforms.t2D.value}}),i.update(l)),l.material.uniforms.t2D.value=g,l.material.uniforms.backgroundIntensity.value=T.backgroundIntensity,l.material.toneMapped=Lt.getTransfer(g.colorSpace)!==kt,g.matrixAutoUpdate===!0&&g.updateMatrix(),l.material.uniforms.uvTransform.value.copy(g.matrix),(f!==g||d!==g.version||h!==n.toneMapping)&&(l.material.needsUpdate=!0,f=g,d=g.version,h=n.toneMapping),l.layers.enableAll(),A.unshift(l,l.geometry,l.material,0,0,null))}function w(A,T){A.getRGB(Sl,xv(n)),t.buffers.color.setClear(Sl.r,Sl.g,Sl.b,T,s)}function S(){c!==void 0&&(c.geometry.dispose(),c.material.dispose(),c=void 0),l!==void 0&&(l.geometry.dispose(),l.material.dispose(),l=void 0),p=new WeakMap,v!==null&&(v.dispose(),v=null)}return{getClearColor:function(){return a},setClearColor:function(A,T=1){a.set(A),o=T,w(a,o)},getClearAlpha:function(){return o},setClearAlpha:function(A){o=A,w(a,o)},render:_,addToRenderList:y,dispose:S}}function rw(n,e){const t=n.getParameter(n.MAX_VERTEX_ATTRIBS),i={},r=h(null);let s=r,a=!1;function o(L,k,U,F,O){let K=!1;const W=d(L,F,U,k);s!==W&&(s=W,c(s.object)),K=p(L,F,U,O),K&&v(L,F,U,O),O!==null&&e.update(O,n.ELEMENT_ARRAY_BUFFER),(K||a)&&(a=!1,S(L,k,U,F),O!==null&&n.bindBuffer(n.ELEMENT_ARRAY_BUFFER,e.get(O).buffer))}function l(){return n.createVertexArray()}function c(L){return n.bindVertexArray(L)}function f(L){return n.deleteVertexArray(L)}function d(L,k,U,F){const O=F.wireframe===!0;let K=i[k.id];K===void 0&&(K={},i[k.id]=K);const W=L.isInstancedMesh===!0?L.id:0;let oe=K[W];oe===void 0&&(oe={},K[W]=oe);let $=oe[U.id];$===void 0&&($={},oe[U.id]=$);let re=$[O];return re===void 0&&(re=h(l()),$[O]=re),re}function h(L){const k=[],U=[],F=[];for(let O=0;O<t;O++)k[O]=0,U[O]=0,F[O]=0;return{geometry:null,program:null,wireframe:!1,newAttributes:k,enabledAttributes:U,attributeDivisors:F,object:L,attributes:{},index:null}}function p(L,k,U,F){const O=s.attributes,K=k.attributes;let W=0;const oe=U.getAttributes();for(const $ in oe)if(oe[$].location>=0){const ve=O[$];let Ie=K[$];if(Ie===void 0&&($==="instanceMatrix"&&L.instanceMatrix&&(Ie=L.instanceMatrix),$==="instanceColor"&&L.instanceColor&&(Ie=L.instanceColor)),ve===void 0||ve.attribute!==Ie||Ie&&ve.data!==Ie.data)return!0;W++}return s.attributesNum!==W||s.index!==F}function v(L,k,U,F){const O={},K=k.attributes;let W=0;const oe=U.getAttributes();for(const $ in oe)if(oe[$].location>=0){let ve=K[$];ve===void 0&&($==="instanceMatrix"&&L.instanceMatrix&&(ve=L.instanceMatrix),$==="instanceColor"&&L.instanceColor&&(ve=L.instanceColor));const Ie={};Ie.attribute=ve,ve&&ve.data&&(Ie.data=ve.data),O[$]=Ie,W++}s.attributes=O,s.attributesNum=W,s.index=F}function x(){const L=s.newAttributes;for(let k=0,U=L.length;k<U;k++)L[k]=0}function m(L){_(L,0)}function _(L,k){const U=s.newAttributes,F=s.enabledAttributes,O=s.attributeDivisors;U[L]=1,F[L]===0&&(n.enableVertexAttribArray(L),F[L]=1),O[L]!==k&&(n.vertexAttribDivisor(L,k),O[L]=k)}function y(){const L=s.newAttributes,k=s.enabledAttributes;for(let U=0,F=k.length;U<F;U++)k[U]!==L[U]&&(n.disableVertexAttribArray(U),k[U]=0)}function w(L,k,U,F,O,K,W){W===!0?n.vertexAttribIPointer(L,k,U,O,K):n.vertexAttribPointer(L,k,U,F,O,K)}function S(L,k,U,F){x();const O=F.attributes,K=U.getAttributes(),W=k.defaultAttributeValues;for(const oe in K){const $=K[oe];if($.location>=0){let re=O[oe];if(re===void 0&&(oe==="instanceMatrix"&&L.instanceMatrix&&(re=L.instanceMatrix),oe==="instanceColor"&&L.instanceColor&&(re=L.instanceColor)),re!==void 0){const ve=re.normalized,Ie=re.itemSize,Se=e.get(re);if(Se===void 0)continue;const B=Se.buffer,le=Se.type,he=Se.bytesPerElement,Me=le===n.INT||le===n.UNSIGNED_INT||re.gpuType===id;if(re.isInterleavedBufferAttribute){const H=re.data,ee=H.isInterleavedBuffer===!0?H.stride:H.itemSize,X=re.offset;if(H.isInstancedInterleavedBuffer||H.isInstancedBufferAttribute){for(let ne=0;ne<$.locationSize;ne++)_($.location+ne,H.meshPerAttribute);L.isInstancedMesh!==!0&&F._maxInstanceCount===void 0&&(F._maxInstanceCount=H.meshPerAttribute*H.count)}else for(let ne=0;ne<$.locationSize;ne++)m($.location+ne);n.bindBuffer(n.ARRAY_BUFFER,B);for(let ne=0;ne<$.locationSize;ne++)w($.location+ne,Ie/$.locationSize,le,ve,ee*he,(X+Ie/$.locationSize*ne)*he,Me)}else{if(re.isInstancedBufferAttribute){for(let H=0;H<$.locationSize;H++)_($.location+H,re.meshPerAttribute);L.isInstancedMesh!==!0&&F._maxInstanceCount===void 0&&(F._maxInstanceCount=re.meshPerAttribute*re.count)}else for(let H=0;H<$.locationSize;H++)m($.location+H);n.bindBuffer(n.ARRAY_BUFFER,B);for(let H=0;H<$.locationSize;H++)w($.location+H,Ie/$.locationSize,le,ve,Ie*he,Ie/$.locationSize*H*he,Me)}}else if(W!==void 0){const ve=W[oe];if(ve!==void 0)switch(ve.length){case 2:n.vertexAttrib2fv($.location,ve);break;case 3:n.vertexAttrib3fv($.location,ve);break;case 4:n.vertexAttrib4fv($.location,ve);break;default:n.vertexAttrib1fv($.location,ve)}}}}y()}function A(){z();for(const L in i){const k=i[L];for(const U in k){const F=k[U];for(const O in F){const K=F[O];for(const W in K)f(K[W].object),delete K[W];delete F[O]}}delete i[L]}}function T(L){if(i[L.id]===void 0)return;const k=i[L.id];for(const U in k){const F=k[U];for(const O in F){const K=F[O];for(const W in K)f(K[W].object),delete K[W];delete F[O]}}delete i[L.id]}function g(L){for(const k in i){const U=i[k];for(const F in U){const O=U[F];if(O[L.id]===void 0)continue;const K=O[L.id];for(const W in K)f(K[W].object),delete K[W];delete O[L.id]}}}function E(L){for(const k in i){const U=i[k],F=L.isInstancedMesh===!0?L.id:0,O=U[F];if(O!==void 0){for(const K in O){const W=O[K];for(const oe in W)f(W[oe].object),delete W[oe];delete O[K]}delete U[F],Object.keys(U).length===0&&delete i[k]}}}function z(){C(),a=!0,s!==r&&(s=r,c(s.object))}function C(){r.geometry=null,r.program=null,r.wireframe=!1}return{setup:o,reset:z,resetDefaultState:C,dispose:A,releaseStatesOfGeometry:T,releaseStatesOfObject:E,releaseStatesOfProgram:g,initAttributes:x,enableAttribute:m,disableUnusedAttributes:y}}function sw(n,e,t){let i;function r(l){i=l}function s(l,c){n.drawArrays(i,l,c),t.update(c,i,1)}function a(l,c,f){f!==0&&(n.drawArraysInstanced(i,l,c,f),t.update(c,i,f))}function o(l,c,f){if(f===0)return;e.get("WEBGL_multi_draw").multiDrawArraysWEBGL(i,l,0,c,0,f);let h=0;for(let p=0;p<f;p++)h+=c[p];t.update(h,i,1)}this.setMode=r,this.render=s,this.renderInstances=a,this.renderMultiDraw=o}function aw(n,e,t,i){let r;function s(){if(r!==void 0)return r;if(e.has("EXT_texture_filter_anisotropic")===!0){const g=e.get("EXT_texture_filter_anisotropic");r=n.getParameter(g.MAX_TEXTURE_MAX_ANISOTROPY_EXT)}else r=0;return r}function a(g){return!(g!==tr&&i.convert(g)!==n.getParameter(n.IMPLEMENTATION_COLOR_READ_FORMAT))}function o(g){const E=g===dr&&(e.has("EXT_color_buffer_half_float")||e.has("EXT_color_buffer_float"));return!(g!==hi&&g!==bi&&!E&&i.convert(g)!==n.getParameter(n.IMPLEMENTATION_COLOR_READ_TYPE))}function l(g){if(g==="highp"){if(n.getShaderPrecisionFormat(n.VERTEX_SHADER,n.HIGH_FLOAT).precision>0&&n.getShaderPrecisionFormat(n.FRAGMENT_SHADER,n.HIGH_FLOAT).precision>0)return"highp";g="mediump"}return g==="mediump"&&n.getShaderPrecisionFormat(n.VERTEX_SHADER,n.MEDIUM_FLOAT).precision>0&&n.getShaderPrecisionFormat(n.FRAGMENT_SHADER,n.MEDIUM_FLOAT).precision>0?"mediump":"lowp"}let c=t.precision!==void 0?t.precision:"highp";const f=l(c);f!==c&&(vt("WebGLRenderer:",c,"not supported, using",f,"instead."),c=f);const d=t.reversedDepthBuffer===!0&&e.has("EXT_clip_control"),h=t.logarithmicDepthBuffer===!0&&d===!1;t.reversedDepthBuffer===!0&&d===!1&&vt("WebGLRenderer: Unable to use reversed depth buffer due to missing EXT_clip_control extension. Fallback to default depth buffer."),t.logarithmicDepthBuffer===!0&&d===!0&&vt("WebGLRenderer: Logarithmic depth buffer is ignored when reversed depth buffer is enabled.");const p=n.getParameter(n.MAX_TEXTURE_IMAGE_UNITS),v=n.getParameter(n.MAX_VERTEX_TEXTURE_IMAGE_UNITS),x=n.getParameter(n.MAX_TEXTURE_SIZE),m=n.getParameter(n.MAX_CUBE_MAP_TEXTURE_SIZE),_=n.getParameter(n.MAX_VERTEX_ATTRIBS),y=n.getParameter(n.MAX_VERTEX_UNIFORM_VECTORS),w=n.getParameter(n.MAX_VARYING_VECTORS),S=n.getParameter(n.MAX_FRAGMENT_UNIFORM_VECTORS),A=n.getParameter(n.MAX_SAMPLES),T=n.getParameter(n.SAMPLES);return{isWebGL2:!0,getMaxAnisotropy:s,getMaxPrecision:l,textureFormatReadable:a,textureTypeReadable:o,precision:c,logarithmicDepthBuffer:h,reversedDepthBuffer:d,maxTextures:p,maxVertexTextures:v,maxTextureSize:x,maxCubemapSize:m,maxAttributes:_,maxVertexUniforms:y,maxVaryings:w,maxFragmentUniforms:S,maxSamples:A,samples:T}}function ow(n){const e=this;let t=null,i=0,r=!1,s=!1;const a=new Yr,o=new gt,l={value:null,needsUpdate:!1};this.uniform=l,this.numPlanes=0,this.numIntersection=0,this.init=function(d,h){const p=d.length!==0||h||i!==0||r;return r=h,i=d.length,p},this.beginShadows=function(){s=!0,f(null)},this.endShadows=function(){s=!1},this.setGlobalState=function(d,h){t=f(d,h,0)},this.setState=function(d,h,p){const v=d.clippingPlanes,x=d.clipIntersection,m=d.clipShadows,_=n.get(d);if(!r||v===null||v.length===0||s&&!m)s?f(null):c();else{const y=s?0:i,w=y*4;let S=_.clippingState||null;l.value=S,S=f(v,h,w,p);for(let A=0;A!==w;++A)S[A]=t[A];_.clippingState=S,this.numIntersection=x?this.numPlanes:0,this.numPlanes+=y}};function c(){l.value!==t&&(l.value=t,l.needsUpdate=i>0),e.numPlanes=i,e.numIntersection=0}function f(d,h,p,v){const x=d!==null?d.length:0;let m=null;if(x!==0){if(m=l.value,v!==!0||m===null){const _=p+x*4,y=h.matrixWorldInverse;o.getNormalMatrix(y),(m===null||m.length<_)&&(m=new Float32Array(_));for(let w=0,S=p;w!==x;++w,S+=4)a.copy(d[w]).applyMatrix4(y,o),a.normal.toArray(m,S),m[S+3]=a.constant}l.value=m,l.needsUpdate=!0}return e.numPlanes=x,e.numIntersection=0,m}}const Wh=256,lw=3,cw=20,Tv=256,Av=16,uw=3,fw=new te,dw=new wt;class Lo{constructor(e){this._renderer=e,this._cubeSize=0,this._sourceTarget=null,this._cubeMapGenerator=new wv(e,"PMREM"),this._blurMaterial=null,this._ggxMaterial=null,this._integrationMaterial=null}fromScene(e,t=0,i=.1,r=100,s={}){const{size:a=256,position:o=fw}=s,l=this._renderer;this._setSize(a);const c=this._allocateTarget(),f=this._getSourceTarget(!0);t>0&&(f.texture.mipmapsAutoUpdate=!1);const d=l.autoClear,h=l.autoClearColor,p=l.autoClearDepth,v=l.autoClearStencil,x=e.background;l.autoClear=!0,l.autoClearColor=!0,l.autoClearDepth=!0,l.autoClearStencil=!0,x===null&&(e.background=l.getClearColor(dw));const m=new _d(i,r,f);return m.position.copy(o),m.update(l,e),l.autoClear=d,l.autoClearColor=h,l.autoClearDepth=p,l.autoClearStencil=v,e.background=x,t>0&&(f.texture.mipmapsAutoUpdate=!0,this._blur(c,t)),this._applyPMREM(c),c}fromEquirectangular(e,t=null){return this._fromTexture(e,t)}fromCubemap(e,t=null){return this._fromTexture(e,t)}compileCubemapShader(){this._cubeMapGenerator.compileCubemapShader()}compileEquirectangularShader(){this._cubeMapGenerator.compileEquirectangularShader()}dispose(){this._sourceTarget!==null&&this._sourceTarget.dispose(),this._blurMaterial!==null&&this._blurMaterial.dispose(),this._ggxMaterial!==null&&this._ggxMaterial.dispose(),this._integrationMaterial!==null&&this._integrationMaterial.dispose(),this._cubeMapGenerator.dispose()}static lodToRoughness(e,t){return t>0?1-Math.sqrt(1-e/t):0}_setSize(e){this._cubeSize=Math.max(Wh,Mf(e))}_fromTexture(e,t){e.mapping===os||e.mapping===Ds?this._setSize(e.image.length===0?Wh:e.image[0].width||e.image[0].image.width):this._setSize(e.image.width/4);const i=t||this._allocateTarget();return this._cubeMapGenerator.fromTexture(e,this._getSourceTarget()),this._applyPMREM(i),i}_allocateTarget(){const e=this._cubeSize,t=sc(e,!1,!1),i=Math.log2(e)-lw;for(let r=0;r<=i;r++)t.texture.mipmaps.push({width:e>>r,height:e>>r});return t.texture.name="PMREM",t.texture.isPMREMTexture=!0,t}_getSourceTarget(e=!1){const t=this._cubeSize,i=this._sourceTarget;return(i===null||i.width!==t||e&&i.depthBuffer===!1)&&(i!==null&&i.dispose(),this._sourceTarget=sc(t,!0,e)),this._sourceTarget}_applyPMREM(e){this._ggxMaterial===null&&(this._ggxMaterial=hw(),this._integrationMaterial=pw());const t=this._cubeSize,i=e.texture.mipmaps.length-1,r=this._ggxMaterial.uniforms;r.envMap.value=this._sourceTarget.texture;const s=this._integrationMaterial.uniforms;s.envMap.value=this._sourceTarget.texture,s.sourceLod.value=Math.log2(t/Av);for(let a=0;a<=i;a++){const o=Lo.lodToRoughness(a,i);if(a>i-uw)s.roughness.value=o,this._cubeMapGenerator.render(e,a,this._integrationMaterial);else{const l=o>0?Math.log2(t)+.5*Math.log2(6/(Tv*Math.pow(o,4)))+.5:0;r.roughness.value=o,r.lodBias.value=l,this._cubeMapGenerator.render(e,a,this._ggxMaterial)}}}_blur(e,t){this._blurMaterial===null&&(this._blurMaterial=mw());const i=this._blurMaterial,r=i.uniforms,s=this._sourceTarget;r.sigma.value=Math.min(t,Math.PI)/Math.SQRT2,r.envMap.value=s.texture,this._cubeMapGenerator.render(e,0,i),r.envMap.value=e.texture,this._cubeMapGenerator.render(s,0,i)}}function hw(){return za("PMREMGGXConvolution",{envMap:{value:null},roughness:{value:0},lodBias:{value:0}},`

		#define GGX_SAMPLES ${Tv}u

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
	`)}function pw(){return za("PMREMGGXIntegration",{envMap:{value:null},roughness:{value:0},sourceLod:{value:0},sourceSize:{value:Av}},`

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
	`)}function mw(){return za("PMREMSphericalGaussianBlur",{envMap:{value:null},sigma:{value:0}},`

		#define SAMPLES ${cw}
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
	`)}function vw(n){let e=new WeakMap,t=new WeakMap,i=null;function r(h,p=!1){return h==null?null:p?a(h):s(h)}function s(h){if(h&&h.isTexture){const p=h.mapping;if(p===Cl||p===Pl)if(e.has(h)){const v=e.get(h).texture;return o(v,h.mapping)}else{const v=h.image;if(v&&v.height>0){const x=new gd(v.height);return x.fromEquirectangularTexture(n,h),e.set(h,x),h.addEventListener("dispose",c),o(x.texture,h.mapping)}else return null}}return h}function a(h){if(h&&h.isTexture&&h.isPMREMTexture!==!0){const p=h.mapping,v=p===Cl||p===Pl,x=p===os||p===Ds;if(v||x){let m=t.get(h);const _=m!==void 0?m.texture.pmremVersion:0;if(h.isRenderTargetTexture&&h.pmremVersion!==_)return i===null&&(i=new Lo(n)),m=v?i.fromEquirectangular(h,m):i.fromCubemap(h,m),m.texture.pmremVersion=h.pmremVersion,t.set(h,m),m.texture;if(m!==void 0)return m.texture;{const y=h.image;return v&&y&&y.height>0||x&&y&&l(y)?(i===null&&(i=new Lo(n)),m=v?i.fromEquirectangular(h):i.fromCubemap(h),m.texture.pmremVersion=h.pmremVersion,t.set(h,m),h.addEventListener("dispose",f),m.texture):null}}}return h}function o(h,p){return p===Cl?h.mapping=os:p===Pl&&(h.mapping=Ds),h}function l(h){let p=0;const v=6;for(let x=0;x<v;x++)h[x]!==void 0&&p++;return p===v}function c(h){const p=h.target;p.removeEventListener("dispose",c);const v=e.get(p);v!==void 0&&(e.delete(p),v.dispose())}function f(h){const p=h.target;p.removeEventListener("dispose",f);const v=t.get(p);v!==void 0&&(t.delete(p),v.dispose())}function d(){e=new WeakMap,t=new WeakMap,i!==null&&(i.dispose(),i=null)}return{get:r,dispose:d}}function _w(n){const e={};function t(i){if(e[i]!==void 0)return e[i];const r=n.getExtension(i);return e[i]=r,r}return{has:function(i){return t(i)!==null},init:function(){t("EXT_color_buffer_float"),t("WEBGL_clip_cull_distance"),t("OES_texture_float_linear"),t("EXT_color_buffer_half_float"),t("WEBGL_multisampled_render_to_texture"),t("WEBGL_render_shared_exponent")},get:function(i){const r=t(i);return r===null&&Ar("WebGLRenderer: "+i+" extension not supported."),r}}}function gw(n,e,t,i){const r={},s=new WeakMap,a=new FinalizationRegistry(v=>delete r[v]);function o(v){l(v.target)}function l(v){v.index!==null&&e.remove(v.index);for(const m in v.attributes)e.remove(v.attributes[m]);v.removeEventListener("dispose",o),delete r[v.id],a.unregister(v);const x=s.get(v);x&&(e.remove(x),s.delete(v)),i.releaseStatesOfGeometry(v),v.isInstancedBufferGeometry===!0&&delete v._maxInstanceCount,t.memory.geometries--}function c(v,x){return r[x.id]!==void 0||(x.addEventListener("dispose",o),r[x.id]=new WeakRef(x),a.register(x,x.id,x),t.memory.geometries++),x}function f(v){const x=v.attributes;for(const m in x)e.update(x[m],n.ARRAY_BUFFER)}function d(v){const x=v.index,m=v.attributes.position;let _=0;if(m===void 0)return;const y=x!==null?x.count:m.count-1,w=m.count>=65535?tv:ev,S=new w(Math.ceil(y/3)*6,1),A=S.array;if(x!==null){const g=x.array;_=x.version;for(let E=0,z=0;E<y;E+=3){const C=g[E+0],L=g[E+1],k=g[E+2];A[z++]=C,A[z++]=L,A[z++]=L,A[z++]=k,A[z++]=k,A[z++]=C}}else{_=m.version;for(let g=0,E=0;g<y;g+=3){const z=g+0,C=g+1,L=g+2;A[E++]=z,A[E++]=C,A[E++]=C,A[E++]=L,A[E++]=L,A[E++]=z}}S.version=_;const T=s.get(v);T&&e.remove(T),s.set(v,S)}function h(v){const x=s.get(v);if(x){const m=v.index;m!==null&&x.version<m.version&&d(v)}else d(v);return s.get(v)}function p(){for(const v in r){const x=r[v].deref();x!==void 0&&l(x)}}return{get:c,update:f,getWireframeAttribute:h,dispose:p}}function xw(n,e,t){let i;function r(d){i=d}let s,a;function o(d){s=d.type,a=d.bytesPerElement}function l(d,h){n.drawElements(i,h,s,d*a),t.update(h,i,1)}function c(d,h,p){p!==0&&(n.drawElementsInstanced(i,h,s,d*a,p),t.update(h,i,p))}function f(d,h,p){if(p===0)return;e.get("WEBGL_multi_draw").multiDrawElementsWEBGL(i,h,0,s,d,0,p);let x=0;for(let m=0;m<p;m++)x+=h[m];t.update(x,i,1)}this.setMode=r,this.setIndex=o,this.render=l,this.renderInstances=c,this.renderMultiDraw=f}function Mw(n){const e={geometries:0,textures:0},t={frame:0,calls:0,triangles:0,points:0,lines:0};function i(s,a,o){switch(t.calls++,a){case n.TRIANGLES:t.triangles+=o*(s/3);break;case n.LINES:t.lines+=o*(s/2);break;case n.LINE_STRIP:t.lines+=o*(s-1);break;case n.LINE_LOOP:t.lines+=o*s;break;case n.POINTS:t.points+=o*s;break;default:Dt("WebGLInfo: Unknown draw mode:",a);break}}function r(){t.calls=0,t.triangles=0,t.points=0,t.lines=0}return{memory:e,render:t,programs:null,autoReset:!0,reset:r,update:i}}function yw(n,e,t){const i=new WeakMap,r=new tn;function s(a,o,l){const c=a.morphTargetInfluences,f=o.morphAttributes.position||o.morphAttributes.normal||o.morphAttributes.color,d=f!==void 0?f.length:0;let h=i.get(o);if(h===void 0||h.count!==d){let C=function(){E.dispose(),i.delete(o),o.removeEventListener("dispose",C)};var p=C;h!==void 0&&h.texture.dispose();const v=o.morphAttributes.position!==void 0,x=o.morphAttributes.normal!==void 0,m=o.morphAttributes.color!==void 0,_=o.morphAttributes.position||[],y=o.morphAttributes.normal||[],w=o.morphAttributes.color||[];let S=0;v===!0&&(S=1),x===!0&&(S=2),m===!0&&(S=3);let A=o.attributes.position.count*S,T=1;A>e.maxTextureSize&&(T=Math.ceil(A/e.maxTextureSize),A=e.maxTextureSize);const g=new Float32Array(A*T*4*d),E=new Km(g,A,T,d);E.type=bi,E.needsUpdate=!0;const z=S*4;for(let L=0;L<d;L++){const k=_[L],U=y[L],F=w[L],O=A*T*4*L;for(let K=0;K<k.count;K++){const W=K*z;v===!0&&(r.fromBufferAttribute(k,K),g[O+W+0]=r.x,g[O+W+1]=r.y,g[O+W+2]=r.z,g[O+W+3]=0),x===!0&&(r.fromBufferAttribute(U,K),g[O+W+4]=r.x,g[O+W+5]=r.y,g[O+W+6]=r.z,g[O+W+7]=0),m===!0&&(r.fromBufferAttribute(F,K),g[O+W+8]=r.x,g[O+W+9]=r.y,g[O+W+10]=r.z,g[O+W+11]=F.itemSize===4?r.w:1)}}h={count:d,texture:E,size:new Ye(A,T)},i.set(o,h),o.addEventListener("dispose",C)}if(a.isInstancedMesh===!0&&a.morphTexture!==null)l.getUniforms().setValue(n,"morphTexture",a.morphTexture,t);else{let v=0;for(let m=0;m<c.length;m++)v+=c[m];const x=o.morphTargetsRelative?1:1-v;l.getUniforms().setValue(n,"morphTargetBaseInfluence",x),l.getUniforms().setValue(n,"morphTargetInfluences",c)}l.getUniforms().setValue(n,"morphTargetsTexture",h.texture,t),l.getUniforms().setValue(n,"morphTargetsTextureSize",h.size)}return{update:s}}function Sw(n,e,t,i,r){let s=new WeakMap;function a(c){const f=r.render.frame,d=c.geometry,h=e.get(c,d);if(s.get(h)!==f&&(e.update(h),s.set(h,f)),c.isInstancedMesh&&(c.hasEventListener("dispose",l)===!1&&c.addEventListener("dispose",l),s.get(c)!==f&&(t.update(c.instanceMatrix,n.ARRAY_BUFFER),c.instanceColor!==null&&t.update(c.instanceColor,n.ARRAY_BUFFER),s.set(c,f))),c.isSkinnedMesh){const p=c.skeleton;s.get(p)!==f&&(p.update(),s.set(p,f))}return h}function o(){s=new WeakMap}function l(c){const f=c.target;f.removeEventListener("dispose",l),i.releaseStatesOfObject(f),t.remove(f.instanceMatrix),f.instanceColor!==null&&t.remove(f.instanceColor)}return{update:a,dispose:o}}const bw={[Pm]:"LINEAR_TONE_MAPPING",[Lm]:"REINHARD_TONE_MAPPING",[Im]:"CINEON_TONE_MAPPING",[nd]:"ACES_FILMIC_TONE_MAPPING",[Dm]:"AGX_TONE_MAPPING",[Um]:"NEUTRAL_TONE_MAPPING",[Nm]:"CUSTOM_TONE_MAPPING"};function ww(n,e,t,i,r,s){const a=new rr(e,t,{type:n,depthBuffer:r,stencilBuffer:s,samples:i?4:0,storeMultisampledDepthBuffer:!1,storeMultisampledStencilBuffer:!1,resolveDepthBuffer:!1,resolveStencilBuffer:!1});let o=null,l=null,c=null;const f=new Vn;f.setAttribute("position",new Zt([-1,3,0,-1,-1,0,3,-1,0],3)),f.setAttribute("uv",new Zt([0,2,0,0,2,0],2));const d=new ly({uniforms:{tDiffuse:{value:null}},vertexShader:`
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
			}`,depthTest:!1,depthWrite:!1}),h=new Cn(f,d),p=new Sv(-1,1,1,-1,0,1);let v=null,x=null,m=!1,_,y=null,w=[],S=!1,A=performance.now();this.setSize=function(T,g){a.setSize(T,g),o!==null&&o.setSize(T,g),l!==null&&l.setSize(T,g);for(let E=0;E<w.length;E++){const z=w[E];z.setSize&&z.setSize(T,g)}},this.setEffects=function(T){w=T,S=w.length>0&&w[0].isRenderPass===!0;const g=a.width,E=a.height;w.length>0&&o===null&&(o=new rr(g,E,{type:dr,depthBuffer:!1,stencilBuffer:!1}),l=new rr(g,E,{type:dr,depthBuffer:!1,stencilBuffer:!1}));const z=r===!0&&w.some(C=>C.needsDepthTexture===!0);z!==(a.depthTexture!==null)&&(z===!0&&c===null&&(c=new Ea(g,E),s===!0&&(c.format=wr,c.type=wa)),a.dispose(),a.depthTexture=z?c:null,a.resolveDepthBuffer=z,a.storeMultisampledDepthBuffer=z);for(let C=0;C<w.length;C++){const L=w[C];L.setSize&&L.setSize(g,E),z&&L.needsDepthTexture===!0&&L.setDepthTexture&&L.setDepthTexture(c)}},this.begin=function(T,g){if(m||T.toneMapping===Lr&&w.length===0)return!1;if(y=g,g!==null){const E=g.width,z=g.height;(a.width!==E||a.height!==z)&&this.setSize(E,z)}return S===!1&&T.setRenderTarget(a),_=T.toneMapping,T.toneMapping=Lr,!0},this.hasRenderPass=function(){return S},this.end=function(T){T.toneMapping=_,m=!0;const g=performance.now(),E=(g-A)/1e3;A=g;let z=a,C=o;for(let L=0;L<w.length;L++){const k=w[L];k.enabled!==!1&&(k.render(T,C,z,E),k.needsSwap!==!1&&(z=C,C=C===o?l:o))}if(v!==T.outputColorSpace||x!==T.toneMapping){v=T.outputColorSpace,x=T.toneMapping,d.defines={},Lt.getTransfer(v)===kt&&(d.defines.SRGB_TRANSFER="");const L=bw[x];L&&(d.defines[L]=""),d.needsUpdate=!0}d.uniforms.tDiffuse.value=z.texture,T.setRenderTarget(y),T.render(h,p),y=null,m=!1},this.isCompositing=function(){return m},this.dispose=function(){a.dispose(),o!==null&&o.dispose(),l!==null&&l.dispose(),c!==null&&c.dispose(),f.dispose(),d.dispose()}}const Rv=new kn,Cv=new Ea(1,1),Pv=new cv(1),Lv=new Km,Iv=new rM,Nv=new lv,Xh=[],qh=[],Yh=new Float32Array(16),Zh=new Float32Array(9),Jh=new Float32Array(4);function ka(n,e,t){const i=n[0];if(i<=0||i>0)return n;const r=e*t;let s=Xh[r];if(s===void 0&&(s=new Float32Array(r),Xh[r]=s),e!==0){i.toArray(s,0);for(let a=1,o=0;a!==e;++a)o+=t,n[a].toArray(s,o)}return s}function Sn(n,e){if(n.length!==e.length)return!1;for(let t=0,i=n.length;t<i;t++)if(n[t]!==e[t])return!1;return!0}function bn(n,e){for(let t=0,i=e.length;t<i;t++)n[t]=e[t]}function gc(n,e){let t=qh[e];t===void 0&&(t=new Int32Array(e),qh[e]=t);for(let i=0;i!==e;++i)t[i]=n.allocateTextureUnit();return t}function Ew(n,e){const t=this.cache;t[0]!==e&&(n.uniform1f(this.addr,e),t[0]=e)}function Tw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(n.uniform2f(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(Sn(t,e))return;n.uniform2fv(this.addr,e),bn(t,e)}}function Aw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(n.uniform3f(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else if(e.r!==void 0)(t[0]!==e.r||t[1]!==e.g||t[2]!==e.b)&&(n.uniform3f(this.addr,e.r,e.g,e.b),t[0]=e.r,t[1]=e.g,t[2]=e.b);else{if(Sn(t,e))return;n.uniform3fv(this.addr,e),bn(t,e)}}function Rw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(n.uniform4f(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(Sn(t,e))return;n.uniform4fv(this.addr,e),bn(t,e)}}function Cw(n,e){const t=this.cache,i=e.elements;if(i===void 0){if(Sn(t,e))return;n.uniformMatrix2fv(this.addr,!1,e),bn(t,e)}else{if(Sn(t,i))return;Jh.set(i),n.uniformMatrix2fv(this.addr,!1,Jh),bn(t,i)}}function Pw(n,e){const t=this.cache,i=e.elements;if(i===void 0){if(Sn(t,e))return;n.uniformMatrix3fv(this.addr,!1,e),bn(t,e)}else{if(Sn(t,i))return;Zh.set(i),n.uniformMatrix3fv(this.addr,!1,Zh),bn(t,i)}}function Lw(n,e){const t=this.cache,i=e.elements;if(i===void 0){if(Sn(t,e))return;n.uniformMatrix4fv(this.addr,!1,e),bn(t,e)}else{if(Sn(t,i))return;Yh.set(i),n.uniformMatrix4fv(this.addr,!1,Yh),bn(t,i)}}function Iw(n,e){const t=this.cache;e=Number(e),t[0]!==e&&(n.uniform1i(this.addr,e),t[0]=e)}function Nw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(n.uniform2i(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(Sn(t,e))return;n.uniform2iv(this.addr,e),bn(t,e)}}function Dw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(n.uniform3i(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(Sn(t,e))return;n.uniform3iv(this.addr,e),bn(t,e)}}function Uw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(n.uniform4i(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(Sn(t,e))return;n.uniform4iv(this.addr,e),bn(t,e)}}function Fw(n,e){const t=this.cache;t[0]!==e&&(n.uniform1ui(this.addr,e),t[0]=e)}function Ow(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(n.uniform2ui(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(Sn(t,e))return;n.uniform2uiv(this.addr,e),bn(t,e)}}function zw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(n.uniform3ui(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(Sn(t,e))return;n.uniform3uiv(this.addr,e),bn(t,e)}}function kw(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(n.uniform4ui(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(Sn(t,e))return;n.uniform4uiv(this.addr,e),bn(t,e)}}function xc(n){return n.version===0&&(n.compareFunction=Xm,n.needsUpdate=!0),n}function Bw(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r);let s;this.type===n.SAMPLER_2D_SHADOW?s=xc(Cv):s=Rv,t.setTexture2D(e||s,r)}function Gw(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r),t.setTexture3D(e||Iv,r)}function Hw(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r);let s;this.type===n.SAMPLER_CUBE_SHADOW?s=xc(Pv):s=Nv,t.setTextureCube(e||s,r)}function Vw(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r),t.setTexture2DArray(e||Lv,r)}function Ww(n){switch(n){case 5126:return Ew;case 35664:return Tw;case 35665:return Aw;case 35666:return Rw;case 35674:return Cw;case 35675:return Pw;case 35676:return Lw;case 5124:case 35670:return Iw;case 35667:case 35671:return Nw;case 35668:case 35672:return Dw;case 35669:case 35673:return Uw;case 5125:return Fw;case 36294:return Ow;case 36295:return zw;case 36296:return kw;case 35678:case 36198:case 36298:case 36306:case 35682:return Bw;case 35679:case 36299:case 36307:return Gw;case 35680:case 36300:case 36308:case 36293:return Hw;case 36289:case 36303:case 36311:case 36292:return Vw}}function Xw(n,e){n.uniform1fv(this.addr,e)}function qw(n,e){const t=ka(e,this.size,2);n.uniform2fv(this.addr,t)}function Yw(n,e){const t=ka(e,this.size,3);n.uniform3fv(this.addr,t)}function Zw(n,e){const t=ka(e,this.size,4);n.uniform4fv(this.addr,t)}function Jw(n,e){const t=ka(e,this.size,4);n.uniformMatrix2fv(this.addr,!1,t)}function Kw(n,e){const t=ka(e,this.size,9);n.uniformMatrix3fv(this.addr,!1,t)}function $w(n,e){const t=ka(e,this.size,16);n.uniformMatrix4fv(this.addr,!1,t)}function Qw(n,e){n.uniform1iv(this.addr,e)}function jw(n,e){n.uniform2iv(this.addr,e)}function eE(n,e){n.uniform3iv(this.addr,e)}function tE(n,e){n.uniform4iv(this.addr,e)}function nE(n,e){n.uniform1uiv(this.addr,e)}function iE(n,e){n.uniform2uiv(this.addr,e)}function rE(n,e){n.uniform3uiv(this.addr,e)}function sE(n,e){n.uniform4uiv(this.addr,e)}function aE(n,e,t){const i=this.cache,r=e.length,s=gc(t,r);Sn(i,s)||(n.uniform1iv(this.addr,s),bn(i,s));let a;this.type===n.SAMPLER_2D_SHADOW?a=xc(Cv):a=Rv;for(let o=0;o!==r;++o)t.setTexture2D(e[o]||a,s[o])}function oE(n,e,t){const i=this.cache,r=e.length,s=gc(t,r);Sn(i,s)||(n.uniform1iv(this.addr,s),bn(i,s));for(let a=0;a!==r;++a)t.setTexture3D(e[a]||Iv,s[a])}function lE(n,e,t){const i=this.cache,r=e.length,s=gc(t,r);Sn(i,s)||(n.uniform1iv(this.addr,s),bn(i,s));let a;this.type===n.SAMPLER_CUBE_SHADOW?a=xc(Pv):a=Nv;for(let o=0;o!==r;++o)t.setTextureCube(e[o]||a,s[o])}function cE(n,e,t){const i=this.cache,r=e.length,s=gc(t,r);Sn(i,s)||(n.uniform1iv(this.addr,s),bn(i,s));for(let a=0;a!==r;++a)t.setTexture2DArray(e[a]||Lv,s[a])}function uE(n){switch(n){case 5126:return Xw;case 35664:return qw;case 35665:return Yw;case 35666:return Zw;case 35674:return Jw;case 35675:return Kw;case 35676:return $w;case 5124:case 35670:return Qw;case 35667:case 35671:return jw;case 35668:case 35672:return eE;case 35669:case 35673:return tE;case 5125:return nE;case 36294:return iE;case 36295:return rE;case 36296:return sE;case 35678:case 36198:case 36298:case 36306:case 35682:return aE;case 35679:case 36299:case 36307:return oE;case 35680:case 36300:case 36308:case 36293:return lE;case 36289:case 36303:case 36311:case 36292:return cE}}class fE{constructor(e,t,i){this.id=e,this.addr=i,this.cache=[],this.type=t.type,this.setValue=Ww(t.type)}}class dE{constructor(e,t,i){this.id=e,this.addr=i,this.cache=[],this.type=t.type,this.size=t.size,this.setValue=uE(t.type)}}class hE{constructor(e){this.id=e,this.seq=[],this.map={}}setValue(e,t,i){const r=this.seq;for(let s=0,a=r.length;s!==a;++s){const o=r[s];o.setValue(e,t[o.id],i)}}}const uu=/(\w+)(\])?(\[|\.)?/g;function Kh(n,e){n.seq.push(e),n.map[e.id]=e}function pE(n,e,t){const i=n.name,r=i.length;for(uu.lastIndex=0;;){const s=uu.exec(i),a=uu.lastIndex;let o=s[1];const l=s[2]==="]",c=s[3];if(l&&(o=o|0),c===void 0||c==="["&&a+2===r){Kh(t,c===void 0?new fE(o,n,e):new dE(o,n,e));break}else{let d=t.map[o];d===void 0&&(d=new hE(o),Kh(t,d)),t=d}}}class Ul{constructor(e,t){this.seq=[],this.map={};const i=e.getProgramParameter(t,e.ACTIVE_UNIFORMS);for(let a=0;a<i;++a){const o=e.getActiveUniform(t,a),l=e.getUniformLocation(t,o.name);pE(o,l,this)}const r=[],s=[];for(const a of this.seq)a.type===e.SAMPLER_2D_SHADOW||a.type===e.SAMPLER_CUBE_SHADOW||a.type===e.SAMPLER_2D_ARRAY_SHADOW?r.push(a):s.push(a);r.length>0&&(this.seq=r.concat(s))}setValue(e,t,i,r){const s=this.map[t];s!==void 0&&s.setValue(e,i,r)}setOptional(e,t,i){const r=t[i];r!==void 0&&this.setValue(e,i,r)}static upload(e,t,i,r){for(let s=0,a=t.length;s!==a;++s){const o=t[s],l=i[o.id];l.needsUpdate!==!1&&o.setValue(e,l.value,r)}}static seqWithValue(e,t){const i=[];for(let r=0,s=e.length;r!==s;++r){const a=e[r];a.id in t&&i.push(a)}return i}}function $h(n,e,t){const i=n.createShader(e);return n.shaderSource(i,t),n.compileShader(i),i}const mE=37297;let vE=0;function _E(n,e){const t=n.split(`
`),i=[],r=Math.max(e-6,0),s=Math.min(e+6,t.length);for(let a=r;a<s;a++){const o=a+1;i.push(`${o===e?">":" "} ${o}: ${t[a]}`)}return i.join(`
`)}const Qh=new gt;function gE(n){Lt._getMatrix(Qh,Lt.workingColorSpace,n);const e=`mat3( ${Qh.elements.map(t=>t.toFixed(4))} )`;switch(Lt.getTransfer(n)){case jl:return[e,"LinearTransferOETF"];case kt:return[e,"sRGBTransferOETF"];default:return vt("WebGLProgram: Unsupported color space: ",n),[e,"LinearTransferOETF"]}}function jh(n,e,t){const i=n.getShaderParameter(e,n.COMPILE_STATUS),s=(n.getShaderInfoLog(e)||"").trim();if(i&&s==="")return"";const a=/ERROR: 0:(\d+)/.exec(s);if(a){const o=parseInt(a[1]);return t.toUpperCase()+`

`+s+`

`+_E(n.getShaderSource(e),o)}else return s}function xE(n,e){const t=gE(e);return[`vec4 ${n}( vec4 value ) {`,`	return ${t[1]}( vec4( ${t[0]} * value.rgb, value.a ) );`,"}"].join(`
`)}const ME={[Pm]:"Linear",[Lm]:"Reinhard",[Im]:"Cineon",[nd]:"ACESFilmic",[Dm]:"AgX",[Um]:"Neutral",[Nm]:"Custom"};function yE(n,e){const t=ME[e];return t===void 0?(vt("WebGLProgram: Unsupported toneMapping:",e),"vec3 "+n+"( vec3 color ) { return LinearToneMapping( color ); }"):"vec3 "+n+"( vec3 color ) { return "+t+"ToneMapping( color ); }"}const bl=new te;function SE(){Lt.getLuminanceCoefficients(bl);const n=bl.x.toFixed(4),e=bl.y.toFixed(4),t=bl.z.toFixed(4);return["float luminance( const in vec3 rgb ) {",`	const vec3 weights = vec3( ${n}, ${e}, ${t} );`,"	return dot( weights, rgb );","}"].join(`
`)}function bE(n){return[n.extensionClipCullDistance?"#extension GL_ANGLE_clip_cull_distance : require":"",n.extensionMultiDraw?"#extension GL_ANGLE_multi_draw : require":""].filter(oo).join(`
`)}function wE(n){const e=[];for(const t in n){const i=n[t];i!==!1&&e.push("#define "+t+" "+i)}return e.join(`
`)}function EE(n,e){const t={},i=n.getProgramParameter(e,n.ACTIVE_ATTRIBUTES);for(let r=0;r<i;r++){const s=n.getActiveAttrib(e,r),a=s.name;let o=1;s.type===n.FLOAT_MAT2&&(o=2),s.type===n.FLOAT_MAT3&&(o=3),s.type===n.FLOAT_MAT4&&(o=4),t[a]={type:s.type,location:n.getAttribLocation(e,a),locationSize:o}}return t}function oo(n){return n!==""}function ep(n,e){const t=e.numSpotLightShadows+e.numSpotLightMaps-e.numSpotLightShadowsWithMaps;return n.replace(/NUM_SUN_LIGHTS/g,e.numSunLights).replace(/NUM_DIR_LIGHTS/g,e.numDirLights).replace(/NUM_SPOT_LIGHTS/g,e.numSpotLights).replace(/NUM_SPOT_LIGHT_MAPS/g,e.numSpotLightMaps).replace(/NUM_SPOT_LIGHT_COORDS/g,t).replace(/NUM_RECT_AREA_LIGHTS/g,e.numRectAreaLights).replace(/NUM_POINT_LIGHTS/g,e.numPointLights).replace(/NUM_HEMI_LIGHTS/g,e.numHemiLights).replace(/NUM_SUN_LIGHT_SHADOWS/g,e.numSunLightShadows).replace(/NUM_DIR_LIGHT_SHADOWS/g,e.numDirLightShadows).replace(/NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS/g,e.numSpotLightShadowsWithMaps).replace(/NUM_SPOT_LIGHT_SHADOWS/g,e.numSpotLightShadows).replace(/NUM_POINT_LIGHT_SHADOWS/g,e.numPointLightShadows).replace(/NUM_LIGHT_PROBE_GRIDS/g,e.numLightProbeGrids)}function tp(n,e){return n.replace(/NUM_CLIPPING_PLANES/g,e.numClippingPlanes).replace(/UNION_CLIPPING_PLANES/g,e.numClippingPlanes-e.numClipIntersection)}const TE=/^[ \t]*#include +<([\w\d./]+)>/gm;function Tf(n){return n.replace(TE,AE)}function AE(n,e){const t=bt[e];if(t===void 0)throw new Error("THREE.WebGLProgram: Can not resolve #include <"+e+">");return Tf(t)}const RE=/#pragma unroll_loop_start\s+for\s*\(\s*int\s+i\s*=\s*(\d+)\s*;\s*i\s*<\s*(\d+)\s*;\s*i\s*\+\+\s*\)\s*{([\s\S]+?)}\s+#pragma unroll_loop_end/g;function np(n){return n.replace(RE,CE)}function CE(n,e,t,i){let r="";for(let s=parseInt(e);s<parseInt(t);s++)r+=i.replace(/\[\s*i\s*\]/g,"[ "+s+" ]").replace(/UNROLLED_LOOP_INDEX/g,s);return r}function ip(n){let e=`precision ${n.precision} float;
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
#define LOW_PRECISION`),e}const PE={[Rl]:"SHADOWMAP_TYPE_PCF",[ro]:"SHADOWMAP_TYPE_VSM"};function LE(n){return PE[n.shadowMapType]||"SHADOWMAP_TYPE_BASIC"}const IE={[Ds]:"ENVMAP_MODE_REFRACTION"};function NE(n){return n.envMap===!1?"ENVMAP_MODE_REFLECTION":IE[n.envMapMode]||"ENVMAP_MODE_REFLECTION"}const DE={[td]:"ENVMAP_BLENDING_MULTIPLY",[O1]:"ENVMAP_BLENDING_MIX",[z1]:"ENVMAP_BLENDING_ADD"};function UE(n){return n.envMap===!1?"ENVMAP_BLENDING_NONE":DE[n.combine]||"ENVMAP_BLENDING_NONE"}function FE(n,e,t,i){const r=n.getContext(),s=t.defines;let a=t.vertexShader,o=t.fragmentShader;const l=LE(t),c=t.envMapPMREM===!0?"ENVMAP_TYPE_PMREM":"ENVMAP_TYPE_CUBE",f=NE(t),d=UE(t),h=bE(t),p=wE(s),v=r.createProgram();let x,m,_=t.glslVersion?"#version "+t.glslVersion+`
`:"";t.isRawShaderMaterial?(x=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,p].filter(oo).join(`
`),x.length>0&&(x+=`
`),m=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,p].filter(oo).join(`
`),m.length>0&&(m+=`
`)):(x=[ip(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,p,t.extensionClipCullDistance?"#define USE_CLIP_DISTANCE":"",t.batching?"#define USE_BATCHING":"",t.batchingColor?"#define USE_BATCHING_COLOR":"",t.instancing?"#define USE_INSTANCING":"",t.instancingColor?"#define USE_INSTANCING_COLOR":"",t.instancingMorph?"#define USE_INSTANCING_MORPH":"",t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.map?"#define USE_MAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+f:"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.displacementMap?"#define USE_DISPLACEMENTMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.diffuseRoughnessMap?"#define USE_DIFFUSE_ROUGHNESSMAP":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.mapUv?"#define MAP_UV "+t.mapUv:"",t.alphaMapUv?"#define ALPHAMAP_UV "+t.alphaMapUv:"",t.lightMapUv?"#define LIGHTMAP_UV "+t.lightMapUv:"",t.aoMapUv?"#define AOMAP_UV "+t.aoMapUv:"",t.emissiveMapUv?"#define EMISSIVEMAP_UV "+t.emissiveMapUv:"",t.bumpMapUv?"#define BUMPMAP_UV "+t.bumpMapUv:"",t.normalMapUv?"#define NORMALMAP_UV "+t.normalMapUv:"",t.displacementMapUv?"#define DISPLACEMENTMAP_UV "+t.displacementMapUv:"",t.metalnessMapUv?"#define METALNESSMAP_UV "+t.metalnessMapUv:"",t.roughnessMapUv?"#define ROUGHNESSMAP_UV "+t.roughnessMapUv:"",t.anisotropyMapUv?"#define ANISOTROPYMAP_UV "+t.anisotropyMapUv:"",t.clearcoatMapUv?"#define CLEARCOATMAP_UV "+t.clearcoatMapUv:"",t.clearcoatNormalMapUv?"#define CLEARCOAT_NORMALMAP_UV "+t.clearcoatNormalMapUv:"",t.clearcoatRoughnessMapUv?"#define CLEARCOAT_ROUGHNESSMAP_UV "+t.clearcoatRoughnessMapUv:"",t.diffuseRoughnessMapUv?"#define DIFFUSE_ROUGHNESSMAP_UV "+t.diffuseRoughnessMapUv:"",t.iridescenceMapUv?"#define IRIDESCENCEMAP_UV "+t.iridescenceMapUv:"",t.iridescenceThicknessMapUv?"#define IRIDESCENCE_THICKNESSMAP_UV "+t.iridescenceThicknessMapUv:"",t.sheenColorMapUv?"#define SHEEN_COLORMAP_UV "+t.sheenColorMapUv:"",t.sheenRoughnessMapUv?"#define SHEEN_ROUGHNESSMAP_UV "+t.sheenRoughnessMapUv:"",t.specularMapUv?"#define SPECULARMAP_UV "+t.specularMapUv:"",t.specularColorMapUv?"#define SPECULAR_COLORMAP_UV "+t.specularColorMapUv:"",t.specularIntensityMapUv?"#define SPECULAR_INTENSITYMAP_UV "+t.specularIntensityMapUv:"",t.transmissionMapUv?"#define TRANSMISSIONMAP_UV "+t.transmissionMapUv:"",t.thicknessMapUv?"#define THICKNESSMAP_UV "+t.thicknessMapUv:"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexNormals?"#define HAS_NORMAL":"",t.vertexColors?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.flatShading?"#define FLAT_SHADED":"",t.skinning?"#define USE_SKINNING":"",t.morphTargets?"#define USE_MORPHTARGETS":"",t.morphNormals&&t.flatShading===!1?"#define USE_MORPHNORMALS":"",t.morphColors?"#define USE_MORPHCOLORS":"",t.morphTargetsCount>0?"#define MORPHTARGETS_TEXTURE_STRIDE "+t.morphTextureStride:"",t.morphTargetsCount>0?"#define MORPHTARGETS_COUNT "+t.morphTargetsCount:"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+l:"",t.sizeAttenuation?"#define USE_SIZEATTENUATION":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 modelMatrix;","uniform mat4 modelViewMatrix;","uniform mat4 projectionMatrix;","uniform mat4 viewMatrix;","uniform mat3 normalMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;","#ifdef USE_INSTANCING","	attribute mat4 instanceMatrix;","#endif","#ifdef USE_INSTANCING_COLOR","	attribute vec3 instanceColor;","#endif","#ifdef USE_INSTANCING_MORPH","	uniform sampler2D morphTexture;","#endif","attribute vec3 position;","attribute vec3 normal;","attribute vec2 uv;","#ifdef USE_UV1","	attribute vec2 uv1;","#endif","#ifdef USE_UV2","	attribute vec2 uv2;","#endif","#ifdef USE_UV3","	attribute vec2 uv3;","#endif","#ifdef USE_TANGENT","	attribute vec4 tangent;","#endif","#if defined( USE_COLOR_ALPHA )","	attribute vec4 color;","#elif defined( USE_COLOR )","	attribute vec3 color;","#endif","#ifdef USE_SKINNING","	attribute vec4 skinIndex;","	attribute vec4 skinWeight;","#endif",`
`].filter(oo).join(`
`),m=[ip(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,p,t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.alphaToCoverage?"#define ALPHA_TO_COVERAGE":"",t.map?"#define USE_MAP":"",t.matcap?"#define USE_MATCAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+c:"",t.envMap?"#define "+f:"",t.envMap?"#define "+d:"",t.envMapPMREM?"#define ENVMAP_MAX_LOD "+t.envMapMaxLod+".0":"",t.envMapPMREM?"#define ENVMAP_SIZE "+t.envMapSize+".0":"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.packedNormalMap?"#define USE_PACKED_NORMALMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoat?"#define USE_CLEARCOAT":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.diffuseRoughness?"#define USE_DIFFUSE_ROUGHNESS":"",t.diffuseRoughnessMap?"#define USE_DIFFUSE_ROUGHNESSMAP":"",t.dispersion?"#define USE_DISPERSION":"",t.retroreflection?"#define USE_RETROREFLECTION":"",t.iridescence?"#define USE_IRIDESCENCE":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaTest?"#define USE_ALPHATEST":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.sheen?"#define USE_SHEEN":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors||t.instancingColor?"#define USE_COLOR":"",t.vertexAlphas||t.batchingColor?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.gradientMap?"#define USE_GRADIENTMAP":"",t.flatShading?"#define FLAT_SHADED":"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+l:"",t.premultipliedAlpha?"#define PREMULTIPLIED_ALPHA":"",t.decodeVideoTexture?"#define DECODE_VIDEO_TEXTURE":"",t.decodeVideoTextureEmissive?"#define DECODE_VIDEO_TEXTURE_EMISSIVE":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 viewMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;",t.toneMapping!==Lr?"#define TONE_MAPPING":"",t.toneMapping!==Lr?bt.tonemapping_pars_fragment:"",t.toneMapping!==Lr?yE("toneMapping",t.toneMapping):"",t.dithering?"#define DITHERING":"",t.opaque?"#define OPAQUE":"",bt.colorspace_pars_fragment,xE("linearToOutputTexel",t.outputColorSpace),SE(),t.useDepthPacking?"#define DEPTH_PACKING "+t.depthPacking:"",`
`].filter(oo).join(`
`)),a=Tf(a),a=ep(a,t),a=tp(a,t),o=Tf(o),o=ep(o,t),o=tp(o,t),a=np(a),o=np(o),t.isRawShaderMaterial!==!0&&(_=`#version 300 es
`,x=[h,"#define attribute in","#define varying out","#define texture2D texture"].join(`
`)+`
`+x,m=["#define varying in",t.glslVersion===eh?"":"layout(location = 0) out highp vec4 pc_fragColor;",t.glslVersion===eh?"":"#define gl_FragColor pc_fragColor","#define gl_FragDepthEXT gl_FragDepth","#define texture2D texture","#define textureCube texture","#define texture2DProj textureProj","#define texture2DLodEXT textureLod","#define texture2DProjLodEXT textureProjLod","#define textureCubeLodEXT textureLod","#define texture2DGradEXT textureGrad","#define texture2DProjGradEXT textureProjGrad","#define textureCubeGradEXT textureGrad"].join(`
`)+`
`+m);const y=_+x+a,w=_+m+o,S=$h(r,r.VERTEX_SHADER,y),A=$h(r,r.FRAGMENT_SHADER,w);r.attachShader(v,S),r.attachShader(v,A),t.index0AttributeName!==void 0?r.bindAttribLocation(v,0,t.index0AttributeName):t.hasPositionAttribute===!0&&r.bindAttribLocation(v,0,"position"),r.linkProgram(v);function T(C){if(n.debug.checkShaderErrors){const L=r.getProgramInfoLog(v)||"",k=r.getShaderInfoLog(S)||"",U=r.getShaderInfoLog(A)||"",F=L.trim(),O=k.trim(),K=U.trim();let W=!0,oe=!0;if(r.getProgramParameter(v,r.LINK_STATUS)===!1)if(W=!1,typeof n.debug.onShaderError=="function")n.debug.onShaderError(r,v,S,A);else{const $=jh(r,S,"vertex"),re=jh(r,A,"fragment");Dt("WebGLProgram: Shader Error "+r.getError()+" - VALIDATE_STATUS "+r.getProgramParameter(v,r.VALIDATE_STATUS)+`

Material Name: `+C.name+`
Material Type: `+C.type+`

Program Info Log: `+F+`
`+$+`
`+re)}else F!==""?vt("WebGLProgram: Program Info Log:",F):(O===""||K==="")&&(oe=!1);oe&&(C.diagnostics={runnable:W,programLog:F,vertexShader:{log:O,prefix:x},fragmentShader:{log:K,prefix:m}})}r.deleteShader(S),r.deleteShader(A),g=new Ul(r,v),E=EE(r,v)}let g;this.getUniforms=function(){return g===void 0&&T(this),g};let E;this.getAttributes=function(){return E===void 0&&T(this),E};let z=t.rendererExtensionParallelShaderCompile===!1;return this.isReady=function(){return z===!1&&(z=r.getProgramParameter(v,mE)),z},this.destroy=function(){i.releaseStatesOfProgram(this),r.deleteProgram(v),this.program=void 0},this.type=t.shaderType,this.name=t.shaderName,this.id=vE++,this.cacheKey=e,this.usedTimes=1,this.program=v,this.vertexShader=S,this.fragmentShader=A,this}let OE=0;class zE{constructor(){this.shaderCache=new Map,this.materialCache=new Map}update(e,t,i){const r=this._getShaderCacheForMaterial(e);return r.has(t)===!1&&(r.add(t),t.usedTimes++),r.has(i)===!1&&(r.add(i),i.usedTimes++),this}remove(e){const t=this.materialCache.get(e);for(const i of t)i.usedTimes--,i.usedTimes===0&&this.shaderCache.delete(i.code);return this.materialCache.delete(e),this}getVertexShaderStage(e){return this._getShaderStage(e.vertexShader)}getFragmentShaderStage(e){return this._getShaderStage(e.fragmentShader)}dispose(){this.shaderCache.clear(),this.materialCache.clear()}_getShaderCacheForMaterial(e){const t=this.materialCache;let i=t.get(e);return i===void 0&&(i=new Set,t.set(e,i)),i}_getShaderStage(e){const t=this.shaderCache;let i=t.get(e);return i===void 0&&(i=new kE(e),t.set(e,i)),i}}class kE{constructor(e){this.id=OE++,this.code=e,this.usedTimes=0}}function BE(n){return n===Us||n===Jl||n===Kl}function GE(n,e,t,i,r,s){const a=new $m,o=new zE,l=new Set,c=[],f=new Map,d=i.logarithmicDepthBuffer,h={MeshDepthMaterial:"depth",MeshDistanceMaterial:"distance",MeshNormalMaterial:"normal",MeshBasicMaterial:"basic",MeshLambertMaterial:"lambert",MeshPhongMaterial:"phong",MeshToonMaterial:"toon",MeshStandardMaterial:"physical",MeshPhysicalMaterial:"physical",MeshMatcapMaterial:"matcap",LineBasicMaterial:"basic",LineDashedMaterial:"dashed",PointsMaterial:"points",ShadowMaterial:"shadow",SpriteMaterial:"sprite"};function p(g){return l.add(g),g===0?"uv":`uv${g}`}function v(g,E,z,C,L,k){const U=C.fog,F=L.geometry,O=g.isMeshStandardMaterial||g.isMeshLambertMaterial||g.isMeshPhongMaterial?C.environment:null,K=g.isMeshStandardMaterial||g.isMeshLambertMaterial&&!g.envMap||g.isMeshPhongMaterial&&!g.envMap,W=e.get(g.envMap||O,K),oe=h[g.type];let $=i.precision;g.precision!==null&&($=i.getMaxPrecision(g.precision),$!==g.precision&&vt("WebGLProgram.getParameters:",g.precision,"not supported, using",$,"instead."));const re=F.morphAttributes.position||F.morphAttributes.normal||F.morphAttributes.color,ve=re!==void 0?re.length:0;let Ie=0;F.morphAttributes.position!==void 0&&(Ie=1),F.morphAttributes.normal!==void 0&&(Ie=2),F.morphAttributes.color!==void 0&&(Ie=3);let Se,B,le,he;if(oe){const je=Ki[oe];Se=je.vertexShader,B=je.fragmentShader}else{Se=g.vertexShader,B=g.fragmentShader;const je=o.getVertexShaderStage(g),St=o.getFragmentShaderStage(g);o.update(g,je,St),le=je.id,he=St.id}const Me=n.getRenderTarget(),H=n.state.buffers.depth.getReversed(),ee=L.isInstancedMesh===!0,X=L.isBatchedMesh===!0,ne=!!g.map,q=!!g.matcap,Q=!!W,b=Q&&W.isPMREMTexture===!0,N=!!g.aoMap,ae=!!g.lightMap,Ee=!!g.bumpMap&&g.wireframe===!1,ye=!!g.normalMap,Ne=!!g.displacementMap,xe=!!g.emissiveMap,de=!!g.metalnessMap,ie=!!g.roughnessMap,se=g.anisotropy>0,I=g.clearcoat>0,Ae=g.diffuseRoughness>0,we=g.dispersion>0,Re=g.retroreflectivity>0,fe=g.iridescence>0,Je=g.sheen>0,qe=g.transmission>0,Ke=se&&!!g.anisotropyMap,R=I&&!!g.clearcoatMap,M=I&&!!g.clearcoatNormalMap,V=I&&!!g.clearcoatRoughnessMap,ce=Ae&&!!g.diffuseRoughnessMap,me=fe&&!!g.iridescenceMap,Ue=fe&&!!g.iridescenceThicknessMap,Oe=Je&&!!g.sheenColorMap,Te=Je&&!!g.sheenRoughnessMap,ue=!!g.specularMap,Fe=!!g.specularColorMap,De=!!g.specularIntensityMap,G=qe&&!!g.transmissionMap,be=qe&&!!g.thicknessMap,Be=!!g.gradientMap,Ve=!!g.alphaMap,Le=g.alphaTest>0,ze=!!g.alphaHash,tt=!!g.extensions;let Ge=Lr;g.toneMapped&&(Me===null||Me.isXRRenderTarget===!0)&&(Ge=n.toneMapping);const yt=b?W.isCompressedCubeTexture?W.image[0].mipmaps:W.mipmaps:null,ut={shaderID:oe,shaderType:g.type,shaderName:g.name,vertexShader:Se,fragmentShader:B,defines:g.defines,customVertexShaderID:le,customFragmentShaderID:he,isRawShaderMaterial:g.isRawShaderMaterial===!0,glslVersion:g.glslVersion,precision:$,batching:X,batchingColor:X&&L._colorsTexture!==null,instancing:ee,instancingColor:ee&&L.instanceColor!==null,instancingMorph:ee&&L.morphTexture!==null,outputColorSpace:Me===null?n.outputColorSpace:Me.isXRRenderTarget===!0?Me.texture.colorSpace:Lt.workingColorSpace,alphaToCoverage:!!g.alphaToCoverage,map:ne,matcap:q,envMap:Q,envMapMode:Q&&W.mapping,envMapPMREM:b,envMapMaxLod:b?yt.length-1:null,envMapSize:b?yt[0].width:null,aoMap:N,lightMap:ae,bumpMap:Ee,normalMap:ye,displacementMap:Ne,emissiveMap:xe,normalMapObjectSpace:ye&&g.normalMapType===G1,normalMapTangentSpace:ye&&g.normalMapType===$l,packedNormalMap:ye&&g.normalMapType===$l&&BE(g.normalMap.format),metalnessMap:de,roughnessMap:ie,anisotropy:se,anisotropyMap:Ke,clearcoat:I,clearcoatMap:R,clearcoatNormalMap:M,clearcoatRoughnessMap:V,diffuseRoughness:Ae,diffuseRoughnessMap:ce,dispersion:we,retroreflection:Re,iridescence:fe,iridescenceMap:me,iridescenceThicknessMap:Ue,sheen:Je,sheenColorMap:Oe,sheenRoughnessMap:Te,specularMap:ue,specularColorMap:Fe,specularIntensityMap:De,transmission:qe,transmissionMap:G,thicknessMap:be,gradientMap:Be,opaque:g.transparent===!1&&g.blending===uo&&g.alphaToCoverage===!1,alphaMap:Ve,alphaTest:Le,alphaHash:ze,combine:g.combine,mapUv:ne&&p(g.map.channel),aoMapUv:N&&p(g.aoMap.channel),lightMapUv:ae&&p(g.lightMap.channel),bumpMapUv:Ee&&p(g.bumpMap.channel),normalMapUv:ye&&p(g.normalMap.channel),displacementMapUv:Ne&&p(g.displacementMap.channel),emissiveMapUv:xe&&p(g.emissiveMap.channel),metalnessMapUv:de&&p(g.metalnessMap.channel),roughnessMapUv:ie&&p(g.roughnessMap.channel),anisotropyMapUv:Ke&&p(g.anisotropyMap.channel),clearcoatMapUv:R&&p(g.clearcoatMap.channel),clearcoatNormalMapUv:M&&p(g.clearcoatNormalMap.channel),clearcoatRoughnessMapUv:V&&p(g.clearcoatRoughnessMap.channel),diffuseRoughnessMapUv:ce&&p(g.diffuseRoughnessMap.channel),iridescenceMapUv:me&&p(g.iridescenceMap.channel),iridescenceThicknessMapUv:Ue&&p(g.iridescenceThicknessMap.channel),sheenColorMapUv:Oe&&p(g.sheenColorMap.channel),sheenRoughnessMapUv:Te&&p(g.sheenRoughnessMap.channel),specularMapUv:ue&&p(g.specularMap.channel),specularColorMapUv:Fe&&p(g.specularColorMap.channel),specularIntensityMapUv:De&&p(g.specularIntensityMap.channel),transmissionMapUv:G&&p(g.transmissionMap.channel),thicknessMapUv:be&&p(g.thicknessMap.channel),alphaMapUv:Ve&&p(g.alphaMap.channel),vertexTangents:!!F.attributes.tangent&&(ye||se),vertexNormals:!!F.attributes.normal,vertexColors:g.vertexColors,vertexAlphas:g.vertexColors===!0&&!!F.attributes.color&&F.attributes.color.itemSize===4,pointsUvs:L.isPoints===!0&&!!F.attributes.uv&&(ne||Ve),fog:!!U,useFog:g.fog===!0,fogExp2:!!U&&U.isFogExp2,flatShading:g.wireframe===!1&&(g.flatShading===!0||F.attributes.normal===void 0&&ye===!1&&(g.isMeshLambertMaterial||g.isMeshPhongMaterial||g.isMeshStandardMaterial||g.isMeshPhysicalMaterial)),sizeAttenuation:g.sizeAttenuation===!0,logarithmicDepthBuffer:d,reversedDepthBuffer:H,skinning:L.isSkinnedMesh===!0,hasPositionAttribute:F.attributes.position!==void 0,morphTargets:F.morphAttributes.position!==void 0,morphNormals:F.morphAttributes.normal!==void 0,morphColors:F.morphAttributes.color!==void 0,morphTargetsCount:ve,morphTextureStride:Ie,numSunLights:E.sun.length,numDirLights:E.directional.length,numPointLights:E.point.length,numSpotLights:E.spot.length,numSpotLightMaps:E.spotLightMap.length,numRectAreaLights:E.rectArea.length,numHemiLights:E.hemi.length,numSunLightShadows:E.sunShadowMap.length,numDirLightShadows:E.directionalShadowMap.length,numPointLightShadows:E.pointShadowMap.length,numSpotLightShadows:E.spotShadowMap.length,numSpotLightShadowsWithMaps:E.numSpotLightShadowsWithMaps,numLightProbeGrids:k.filter(je=>je.texture!==null).length,numClippingPlanes:s.numPlanes,numClipIntersection:s.numIntersection,dithering:g.dithering,shadowMapEnabled:n.shadowMap.enabled&&z.length>0,shadowMapType:n.shadowMap.type,toneMapping:Ge,decodeVideoTexture:ne&&g.map.isVideoTexture===!0&&Lt.getTransfer(g.map.colorSpace)===kt,decodeVideoTextureEmissive:xe&&g.emissiveMap.isVideoTexture===!0&&Lt.getTransfer(g.emissiveMap.colorSpace)===kt,premultipliedAlpha:g.premultipliedAlpha,doubleSided:g.side===ni,flipSided:g.side===Kn,useDepthPacking:g.depthPacking>=0,depthPacking:g.depthPacking||0,index0AttributeName:g.index0AttributeName,extensionClipCullDistance:tt&&g.extensions.clipCullDistance===!0&&t.has("WEBGL_clip_cull_distance"),extensionMultiDraw:(tt&&g.extensions.multiDraw===!0||X)&&t.has("WEBGL_multi_draw"),rendererExtensionParallelShaderCompile:t.has("KHR_parallel_shader_compile"),customProgramCacheKey:g.customProgramCacheKey()};return ut.vertexUv1s=l.has(1),ut.vertexUv2s=l.has(2),ut.vertexUv3s=l.has(3),l.clear(),ut}function x(g){const E=[];if(g.shaderID?E.push(g.shaderID):(E.push(g.customVertexShaderID),E.push(g.customFragmentShaderID)),g.defines!==void 0)for(const z in g.defines)E.push(z),E.push(g.defines[z]);return g.isRawShaderMaterial===!1&&(m(E,g),_(E,g)),E.push(g.customProgramCacheKey),E.join()}function m(g,E){g.push(E.precision),g.push(E.outputColorSpace),g.push(E.envMapMode),g.push(E.envMapPMREM),g.push(E.envMapMaxLod),g.push(E.envMapSize),g.push(E.mapUv),g.push(E.alphaMapUv),g.push(E.lightMapUv),g.push(E.aoMapUv),g.push(E.bumpMapUv),g.push(E.normalMapUv),g.push(E.displacementMapUv),g.push(E.emissiveMapUv),g.push(E.metalnessMapUv),g.push(E.roughnessMapUv),g.push(E.anisotropyMapUv),g.push(E.clearcoatMapUv),g.push(E.clearcoatNormalMapUv),g.push(E.clearcoatRoughnessMapUv),g.push(E.diffuseRoughnessMapUv),g.push(E.iridescenceMapUv),g.push(E.iridescenceThicknessMapUv),g.push(E.sheenColorMapUv),g.push(E.sheenRoughnessMapUv),g.push(E.specularMapUv),g.push(E.specularColorMapUv),g.push(E.specularIntensityMapUv),g.push(E.transmissionMapUv),g.push(E.thicknessMapUv),g.push(E.combine),g.push(E.fogExp2),g.push(E.sizeAttenuation),g.push(E.morphTargetsCount),g.push(E.numSunLights),g.push(E.numDirLights),g.push(E.numPointLights),g.push(E.numSpotLights),g.push(E.numSpotLightMaps),g.push(E.numHemiLights),g.push(E.numRectAreaLights),g.push(E.numSunLightShadows),g.push(E.numDirLightShadows),g.push(E.numPointLightShadows),g.push(E.numSpotLightShadows),g.push(E.numSpotLightShadowsWithMaps),g.push(E.numLightProbeGrids),g.push(E.shadowMapType),g.push(E.toneMapping),g.push(E.numClippingPlanes),g.push(E.numClipIntersection),g.push(E.depthPacking)}function _(g,E){a.disableAll(),E.instancing&&a.enable(0),E.instancingColor&&a.enable(1),E.instancingMorph&&a.enable(2),E.matcap&&a.enable(3),E.envMap&&a.enable(4),E.normalMapObjectSpace&&a.enable(5),E.normalMapTangentSpace&&a.enable(6),E.clearcoat&&a.enable(7),E.iridescence&&a.enable(8),E.alphaTest&&a.enable(9),E.vertexColors&&a.enable(10),E.vertexAlphas&&a.enable(11),E.vertexUv1s&&a.enable(12),E.vertexUv2s&&a.enable(13),E.vertexUv3s&&a.enable(14),E.vertexTangents&&a.enable(15),E.anisotropy&&a.enable(16),E.alphaHash&&a.enable(17),E.batching&&a.enable(18),E.dispersion&&a.enable(19),E.retroreflection&&a.enable(24),E.diffuseRoughness&&a.enable(25),E.batchingColor&&a.enable(20),E.gradientMap&&a.enable(21),E.packedNormalMap&&a.enable(22),E.vertexNormals&&a.enable(23),g.push(a.mask),a.disableAll(),E.fog&&a.enable(0),E.useFog&&a.enable(1),E.flatShading&&a.enable(2),E.logarithmicDepthBuffer&&a.enable(3),E.reversedDepthBuffer&&a.enable(4),E.skinning&&a.enable(5),E.morphTargets&&a.enable(6),E.morphNormals&&a.enable(7),E.morphColors&&a.enable(8),E.premultipliedAlpha&&a.enable(9),E.shadowMapEnabled&&a.enable(10),E.doubleSided&&a.enable(11),E.flipSided&&a.enable(12),E.useDepthPacking&&a.enable(13),E.dithering&&a.enable(14),E.transmission&&a.enable(15),E.sheen&&a.enable(16),E.opaque&&a.enable(17),E.pointsUvs&&a.enable(18),E.decodeVideoTexture&&a.enable(19),E.decodeVideoTextureEmissive&&a.enable(20),E.alphaToCoverage&&a.enable(21),E.numLightProbeGrids>0&&a.enable(22),E.hasPositionAttribute&&a.enable(23),g.push(a.mask)}function y(g){const E=h[g.type];let z;if(E){const C=Ki[E];z=sy.clone(C.uniforms)}else z=g.uniforms;return z}function w(g,E){let z=f.get(E);return z!==void 0?++z.usedTimes:(z=new FE(n,E,g,r),c.push(z),f.set(E,z)),z}function S(g){if(--g.usedTimes===0){const E=c.indexOf(g);c[E]=c[c.length-1],c.pop(),f.delete(g.cacheKey),g.destroy()}}function A(g){o.remove(g)}function T(){o.dispose()}return{getParameters:v,getProgramCacheKey:x,getUniforms:y,acquireProgram:w,releaseProgram:S,releaseShaderCache:A,programs:c,dispose:T}}function HE(){let n=new WeakMap;function e(a){return n.has(a)}function t(a){let o=n.get(a);return o===void 0&&(o={},n.set(a,o)),o}function i(a){n.delete(a)}function r(a,o,l){n.get(a)[o]=l}function s(){n=new WeakMap}return{has:e,get:t,remove:i,update:r,dispose:s}}function VE(n,e){return n.groupOrder!==e.groupOrder?n.groupOrder-e.groupOrder:n.renderOrder!==e.renderOrder?n.renderOrder-e.renderOrder:n.material.id!==e.material.id?n.material.id-e.material.id:n.materialVariant!==e.materialVariant?n.materialVariant-e.materialVariant:n.z!==e.z?n.z-e.z:n.id-e.id}function rp(n,e){return n.groupOrder!==e.groupOrder?n.groupOrder-e.groupOrder:n.renderOrder!==e.renderOrder?n.renderOrder-e.renderOrder:n.z!==e.z?e.z-n.z:n.id-e.id}function sp(){const n=[];let e=0;const t=[],i=[],r=[];function s(){e=0,t.length=0,i.length=0,r.length=0}function a(h){let p=0;return h.isInstancedMesh&&(p+=2),h.isSkinnedMesh&&(p+=1),p}function o(h,p,v,x,m,_){let y=n[e];return y===void 0?(y={id:h.id,object:h,geometry:p,material:v,materialVariant:a(h),groupOrder:x,renderOrder:h.renderOrder,z:m,group:_},n[e]=y):(y.id=h.id,y.object=h,y.geometry=p,y.material=v,y.materialVariant=a(h),y.groupOrder=x,y.renderOrder=h.renderOrder,y.z=m,y.group=_),e++,y}function l(h,p,v,x,m,_,y){y.reversedDepth===!0&&(m=-m);const w=o(h,p,v,x,m,_);v.transmission>0?i.push(w):v.transparent===!0?r.push(w):t.push(w)}function c(h,p,v,x,m,_){const y=o(h,p,v,x,m,_);v.transmission>0?i.unshift(y):v.transparent===!0?r.unshift(y):t.unshift(y)}function f(h,p){t.length>1&&t.sort(h||VE),i.length>1&&i.sort(p||rp),r.length>1&&r.sort(p||rp)}function d(){for(let h=e,p=n.length;h<p;h++){const v=n[h];if(v.id===null)break;v.id=null,v.object=null,v.geometry=null,v.material=null,v.group=null}}return{opaque:t,transmissive:i,transparent:r,init:s,push:l,unshift:c,finish:d,sort:f}}function WE(){let n=new WeakMap;function e(i,r){const s=n.get(i);let a;return s===void 0?(a=new sp,n.set(i,[a])):r>=s.length?(a=new sp,s.push(a)):a=s[r],a}function t(){n=new WeakMap}return{get:e,dispose:t}}function XE(){const n={};return{get:function(e){if(n[e.id]!==void 0)return n[e.id];let t;switch(e.type){case"SunLight":case"DirectionalLight":t={direction:new te,color:new wt};break;case"SpotLight":t={position:new te,direction:new te,color:new wt,distance:0,coneCos:0,penumbraCos:0,decay:0};break;case"PointLight":t={position:new te,color:new wt,distance:0,decay:0};break;case"HemisphereLight":t={direction:new te,skyColor:new wt,groundColor:new wt};break;case"RectAreaLight":t={color:new wt,position:new te,halfWidth:new te,halfHeight:new te};break}return n[e.id]=t,t}}}function qE(){const n={};return{get:function(e){if(n[e.id]!==void 0)return n[e.id];let t;switch(e.type){case"SunLight":case"DirectionalLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Ye};break;case"SpotLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Ye};break;case"PointLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Ye,shadowCameraNear:1,shadowCameraFar:1e3};break}return n[e.id]=t,t}}}let YE=0;function ZE(n,e){return(e.castShadow?2:0)-(n.castShadow?2:0)+(e.map?1:0)-(n.map?1:0)}function JE(n){const e=new XE,t=qE(),i={version:0,hash:{sunLength:-1,directionalLength:-1,pointLength:-1,spotLength:-1,rectAreaLength:-1,hemiLength:-1,numSunShadows:-1,numDirectionalShadows:-1,numPointShadows:-1,numSpotShadows:-1,numSpotMaps:-1},ambient:[0,0,0],sun:[],sunShadow:[],sunShadowMap:[],sunShadowMatrix:[],sunShadowCascade:[],directional:[],directionalShadow:[],directionalShadowMap:[],directionalShadowMatrix:[],spot:[],spotLightMap:[],spotShadow:[],spotShadowMap:[],spotLightMatrix:[],rectArea:[],rectAreaLTC1:null,rectAreaLTC2:null,point:[],pointShadow:[],pointShadowMap:[],pointShadowMatrix:[],hemi:[],numSpotLightShadowsWithMaps:0},r=new te,s=new zt,a=new zt;function o(c){let f=0,d=0,h=0,p=0,v=0,x=0,m=0,_=0,y=0,w=0,S=0,A=0,T=0,g=0,E=0,z=0;c.sort(ZE);for(let L=0,k=c.length;L<k;L++){const U=c[L],F=U.color,O=U.intensity,K=U.distance;let W=null;if(U.shadow&&U.shadow.map&&(U.shadow.map.texture.format===Us?W=U.shadow.map.texture:W=U.shadow.map.depthTexture||U.shadow.map.texture),U.isAmbientLight)f+=F.r*O,d+=F.g*O,h+=F.b*O;else if(U.isSunLight){const oe=e.get(U);if(oe.color.copy(U.color).multiplyScalar(U.intensity),U.castShadow){const $=U.shadow,re=t.get(U);re.shadowIntensity=$.intensity,re.shadowBias=$.bias,re.shadowNormalBias=$.normalBias,re.shadowRadius=$.radius,re.shadowMapSize.copy($.mapSize).multiply($.getFrameExtents()),i.sunShadow[v]=re,i.sunShadowMap[v]=W;const ve=$.getViewportCount();for(let Ie=0;Ie<ve;Ie++)i.sunShadowMatrix[x+Ie]=$.getMatrix(Ie),i.sunShadowCascade[x+Ie]=$._cascadeData[Ie];x+=ve,v++}i.sun[p]=oe,p++}else if(U.isDirectionalLight){const oe=e.get(U);if(oe.color.copy(U.color).multiplyScalar(U.intensity),U.castShadow){const $=U.shadow,re=t.get(U);re.shadowIntensity=$.intensity,re.shadowBias=$.bias,re.shadowNormalBias=$.normalBias,re.shadowRadius=$.radius,re.shadowMapSize=$.mapSize,i.directionalShadow[m]=re,i.directionalShadowMap[m]=W,i.directionalShadowMatrix[m]=U.shadow.matrix,A++}i.directional[m]=oe,m++}else if(U.isSpotLight){const oe=e.get(U);oe.position.setFromMatrixPosition(U.matrixWorld),oe.color.copy(F).multiplyScalar(O),oe.distance=K,oe.coneCos=Math.cos(U.angle),oe.penumbraCos=Math.cos(U.angle*(1-U.penumbra)),oe.decay=U.decay,i.spot[y]=oe;const $=U.shadow;if(U.map&&(i.spotLightMap[E]=U.map,E++,$.updateMatrices(U),U.castShadow&&z++),i.spotLightMatrix[y]=$.matrix,U.castShadow){const re=t.get(U);re.shadowIntensity=$.intensity,re.shadowBias=$.bias,re.shadowNormalBias=$.normalBias,re.shadowRadius=$.radius,re.shadowMapSize=$.mapSize,i.spotShadow[y]=re,i.spotShadowMap[y]=W,g++}y++}else if(U.isRectAreaLight){const oe=e.get(U);oe.color.copy(F).multiplyScalar(O),oe.halfWidth.set(U.width*.5,0,0),oe.halfHeight.set(0,U.height*.5,0),i.rectArea[w]=oe,w++}else if(U.isPointLight){const oe=e.get(U);if(oe.color.copy(U.color).multiplyScalar(U.intensity),oe.distance=U.distance,oe.decay=U.decay,U.castShadow){const $=U.shadow,re=t.get(U);re.shadowIntensity=$.intensity,re.shadowBias=$.bias,re.shadowNormalBias=$.normalBias,re.shadowRadius=$.radius,re.shadowMapSize=$.mapSize,re.shadowCameraNear=$.camera.near,re.shadowCameraFar=$.camera.far,i.pointShadow[_]=re,i.pointShadowMap[_]=W,i.pointShadowMatrix[_]=U.shadow.matrix,T++}i.point[_]=oe,_++}else if(U.isHemisphereLight){const oe=e.get(U);oe.skyColor.copy(U.color).multiplyScalar(O),oe.groundColor.copy(U.groundColor).multiplyScalar(O),i.hemi[S]=oe,S++}}w>0&&(n.has("OES_texture_float_linear")===!0?(i.rectAreaLTC1=et.LTC_FLOAT_1,i.rectAreaLTC2=et.LTC_FLOAT_2):(i.rectAreaLTC1=et.LTC_HALF_1,i.rectAreaLTC2=et.LTC_HALF_2)),i.ambient[0]=f,i.ambient[1]=d,i.ambient[2]=h;const C=i.hash;(C.sunLength!==p||C.directionalLength!==m||C.pointLength!==_||C.spotLength!==y||C.rectAreaLength!==w||C.hemiLength!==S||C.numSunShadows!==v||C.numDirectionalShadows!==A||C.numPointShadows!==T||C.numSpotShadows!==g||C.numSpotMaps!==E)&&(i.sun.length=p,i.directional.length=m,i.spot.length=y,i.rectArea.length=w,i.point.length=_,i.hemi.length=S,i.sunShadow.length=v,i.sunShadowMap.length=v,i.sunShadowMatrix.length=x,i.sunShadowCascade.length=x,i.directionalShadow.length=A,i.directionalShadowMap.length=A,i.directionalShadowMatrix.length=A,i.pointShadow.length=T,i.pointShadowMap.length=T,i.pointShadowMatrix.length=T,i.spotShadow.length=g,i.spotShadowMap.length=g,i.spotLightMatrix.length=g+E-z,i.spotLightMap.length=E,i.numSpotLightShadowsWithMaps=z,C.sunLength=p,C.directionalLength=m,C.pointLength=_,C.spotLength=y,C.rectAreaLength=w,C.hemiLength=S,C.numSunShadows=v,C.numDirectionalShadows=A,C.numPointShadows=T,C.numSpotShadows=g,C.numSpotMaps=E,i.version=YE++)}function l(c,f){let d=0,h=0,p=0,v=0,x=0,m=0;const _=f.matrixWorldInverse;for(let y=0,w=c.length;y<w;y++){const S=c[y];if(S.isSunLight){const A=i.sun[d];A.direction.setFromMatrixPosition(S.matrixWorld),A.direction.transformDirection(_),d++}else if(S.isDirectionalLight){const A=i.directional[h];A.direction.setFromMatrixPosition(S.matrixWorld),r.setFromMatrixPosition(S.target.matrixWorld),A.direction.sub(r),A.direction.transformDirection(_),h++}else if(S.isSpotLight){const A=i.spot[v];A.position.setFromMatrixPosition(S.matrixWorld),A.position.applyMatrix4(_),A.direction.setFromMatrixPosition(S.matrixWorld),r.setFromMatrixPosition(S.target.matrixWorld),A.direction.sub(r),A.direction.transformDirection(_),v++}else if(S.isRectAreaLight){const A=i.rectArea[x];A.position.setFromMatrixPosition(S.matrixWorld),A.position.applyMatrix4(_),a.identity(),s.copy(S.matrixWorld),s.premultiply(_),a.extractRotation(s),A.halfWidth.set(S.width*.5,0,0),A.halfHeight.set(0,S.height*.5,0),A.halfWidth.applyMatrix4(a),A.halfHeight.applyMatrix4(a),x++}else if(S.isPointLight){const A=i.point[p];A.position.setFromMatrixPosition(S.matrixWorld),A.position.applyMatrix4(_),p++}else if(S.isHemisphereLight){const A=i.hemi[m];A.direction.setFromMatrixPosition(S.matrixWorld),A.direction.transformDirection(_),m++}}}return{setup:o,setupView:l,state:i}}function ap(n){const e=new JE(n),t=[],i=[],r=[];function s(d){f.camera=d,t.length=0,i.length=0,r.length=0}function a(d){d.isLightProbeGrid?r.push(d):t.push(d)}function o(d){i.push(d)}function l(){e.setup(t),r.sort((d,h)=>d.priority-h.priority||d.id-h.id)}function c(d){e.setupView(t,d)}const f={lightsArray:t,shadowsArray:i,lightProbeGridArray:r,camera:null,lights:e,transmissionRenderTarget:{},textureUnits:0};return{init:s,state:f,setupLights:l,setupLightsView:c,pushLight:a,pushShadow:o}}function KE(n){let e=new WeakMap;function t(r,s=0){const a=e.get(r);let o;return a===void 0?(o=new ap(n),e.set(r,[o])):s>=a.length?(o=new ap(n),a.push(o)):o=a[s],o}function i(){e=new WeakMap}return{get:t,dispose:i}}const $E=`void main() {
	gl_Position = vec4( position, 1.0 );
}`,QE=`uniform sampler2D shadow_pass;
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
}`,jE=[new te(1,0,0),new te(-1,0,0),new te(0,1,0),new te(0,-1,0),new te(0,0,1),new te(0,0,-1)],e2=[new te(0,-1,0),new te(0,-1,0),new te(0,0,1),new te(0,0,-1),new te(0,-1,0),new te(0,-1,0)],op=new zt,Qa=new te,fu=new te;function t2(n,e,t){let i=new Eo;const r=new Ye,s=new Ye,a=new tn,o=new uy,l=new fy,c={},f=t.maxTextureSize,d={[Ns]:Kn,[Kn]:Ns,[ni]:ni},h=new Hi({defines:{VSM_SAMPLES:8},uniforms:{shadow_pass:{value:null},resolution:{value:new Ye},radius:{value:4}},vertexShader:$E,fragmentShader:QE}),p=h.clone();p.defines.HORIZONTAL_PASS=1;const v=new Vn;v.setAttribute("position",new sr(new Float32Array([-1,-1,.5,3,-1,.5,-1,3,.5]),3));const x=new Cn(v,h),m=this;this.enabled=!1,this.autoUpdate=!0,this.needsUpdate=!1,this.type=Rl;let _=this.type;this.render=function(T,g,E){if(m.enabled===!1||m.autoUpdate===!1&&m.needsUpdate===!1||T.length===0)return;this.type===y1&&(vt("WebGLShadowMap: PCFSoftShadowMap has been removed. Using PCFShadowMap instead."),this.type=Rl);const z=n.getRenderTarget(),C=n.getActiveCubeFace(),L=n.getActiveMipmapLevel(),k=n.state;k.setBlending(fa),k.buffers.depth.getReversed()===!0?k.buffers.color.setClear(0,0,0,0):k.buffers.color.setClear(1,1,1,1),k.buffers.depth.setTest(!0),k.setScissorTest(!1);const U=_!==this.type;U&&g.traverse(function(F){F.material&&(Array.isArray(F.material)?F.material.forEach(O=>O.needsUpdate=!0):F.material.needsUpdate=!0)});for(let F=0,O=T.length;F<O;F++){const K=T[F],W=K.shadow;if(W===void 0){vt("WebGLShadowMap:",K,"has no shadow.");continue}if(W.autoUpdate===!1&&W.needsUpdate===!1)continue;r.copy(W.mapSize);const oe=W.getFrameExtents();r.multiply(oe),s.copy(W.mapSize),(r.x>f||r.y>f)&&(r.x>f&&(s.x=Math.floor(f/oe.x),r.x=s.x*oe.x,W.mapSize.x=s.x),r.y>f&&(s.y=Math.floor(f/oe.y),r.y=s.y*oe.y,W.mapSize.y=s.y));const $=n.state.buffers.depth.getReversed();if(W.camera._reversedDepth=$,W.map===null||U===!0){if(W.map!==null&&(W.map.depthTexture!==null&&(W.map.depthTexture.dispose(),W.map.depthTexture=null),W.map.dispose()),this.type===ro){if(K.isPointLight){vt("WebGLShadowMap: VSM shadow maps are not supported for PointLights. Use PCF or BasicShadowMap instead.");continue}W.map=new rr(r.x,r.y,{format:Us,type:dr,minFilter:ii,magFilter:ii,generateMipmaps:!1}),W.map.texture.name=K.name+".shadowMap",W.map.depthTexture=new Ea(r.x,r.y,bi),W.map.depthTexture.name=K.name+".shadowMapDepth",W.map.depthTexture.format=Or,W.map.depthTexture.compareFunction=null,W.map.depthTexture.minFilter=ln,W.map.depthTexture.magFilter=ln}else K.isPointLight?(W.map=new gd(r.x),W.map.depthTexture=new cv(r.x,fr)):(W.map=new rr(r.x,r.y),W.map.depthTexture=new Ea(r.x,r.y,fr)),W.map.depthTexture.name=K.name+".shadowMap",W.map.depthTexture.format=Or,this.type===Rl?(W.map.depthTexture.compareFunction=$?Wm:Vm,W.map.depthTexture.minFilter=ii,W.map.depthTexture.magFilter=ii):(W.map.depthTexture.compareFunction=null,W.map.depthTexture.minFilter=ln,W.map.depthTexture.magFilter=ln);W.camera.updateProjectionMatrix()}W.map.isWebGLCubeRenderTarget!==!0&&(W.map.width!==r.x||W.map.height!==r.y)&&W.map.setSize(r.x,r.y);const re=W.map.isWebGLCubeRenderTarget?6:W.getViewportCount();K.isPointLight!==!0&&W.updateMatrices(K,E);const ve=(W.camera.layers.mask&4294967294)!==0?W.camera.layers:E.layers;for(let Ie=0;Ie<re;Ie++){const Se=W.getCamera(Ie);if(K.isPointLight){const B=W.camera,le=W.matrix,he=K.distance||B.far;he!==B.far&&(B.far=he,B.updateProjectionMatrix()),Qa.setFromMatrixPosition(K.matrixWorld),B.position.copy(Qa),fu.copy(B.position),fu.add(jE[Ie]),B.up.copy(e2[Ie]),B.lookAt(fu),B.updateMatrixWorld(),le.makeTranslation(-Qa.x,-Qa.y,-Qa.z),op.multiplyMatrices(B.projectionMatrix,B.matrixWorldInverse),W._frustum.setFromProjectionMatrix(op,B.coordinateSystem,B.reversedDepth)}if(W.map.isWebGLCubeRenderTarget)n.setRenderTarget(W.map,Ie),n.clear();else{Ie===0&&(n.setRenderTarget(W.map),n.clear());const B=W.getViewport(Ie);a.set(s.x*B.x,s.y*B.y,s.x*B.z,s.y*B.w),k.viewport(a)}i=W.getFrustum(Ie),S(g,E,Se,K,ve,this.type)}W.isPointLightShadow!==!0&&this.type===ro&&y(W,E),W.needsUpdate=!1}_=this.type,m.needsUpdate=!1,n.setRenderTarget(z,C,L)};function y(T,g){const E=e.update(x);h.defines.VSM_SAMPLES!==T.blurSamples&&(h.defines.VSM_SAMPLES=T.blurSamples,p.defines.VSM_SAMPLES=T.blurSamples,h.needsUpdate=!0,p.needsUpdate=!0),T.mapPass===null?T.mapPass=new rr(r.x,r.y,{format:Us,type:dr}):(T.mapPass.width!==T.map.width||T.mapPass.height!==T.map.height)&&T.mapPass.setSize(T.map.width,T.map.height),h.uniforms.shadow_pass.value=T.map.depthTexture,h.uniforms.resolution.value.set(T.map.width,T.map.height),h.uniforms.radius.value=T.radius,n.setRenderTarget(T.mapPass),n.clear(),n.renderBufferDirect(g,null,E,h,x,null),p.uniforms.shadow_pass.value=T.mapPass.texture,p.uniforms.resolution.value.set(T.map.width,T.map.height),p.uniforms.radius.value=T.radius,n.setRenderTarget(T.map),n.clear(),n.renderBufferDirect(g,null,E,p,x,null)}function w(T,g,E,z){let C=null;const L=E.isPointLight===!0?T.customDistanceMaterial:T.customDepthMaterial;if(L!==void 0)C=L;else if(C=E.isPointLight===!0?l:o,n.localClippingEnabled&&g.clipShadows===!0&&Array.isArray(g.clippingPlanes)&&g.clippingPlanes.length!==0||g.displacementMap&&g.displacementScale!==0||g.alphaMap&&g.alphaTest>0||g.map&&g.alphaTest>0||g.alphaToCoverage===!0){const k=C.uuid,U=g.uuid;let F=c[k];F===void 0&&(F={},c[k]=F);let O=F[U];O===void 0&&(O=C.clone(),F[U]=O,g.addEventListener("dispose",A)),C=O}if(C.visible=g.visible,C.wireframe=g.wireframe,z===ro?C.side=g.shadowSide!==null?g.shadowSide:g.side:C.side=g.shadowSide!==null?g.shadowSide:d[g.side],C.alphaMap=g.alphaMap,C.alphaTest=g.alphaToCoverage===!0?.5:g.alphaTest,C.map=g.map,C.clipShadows=g.clipShadows,C.clippingPlanes=g.clippingPlanes,C.clipIntersection=g.clipIntersection,C.displacementMap=g.displacementMap,C.displacementScale=g.displacementScale,C.displacementBias=g.displacementBias,C.wireframeLinewidth=g.wireframeLinewidth,C.linewidth=g.linewidth,E.isPointLight===!0&&C.isMeshDistanceMaterial===!0){const k=n.properties.get(C);k.light=E}return C}function S(T,g,E,z,C,L){if(T.visible===!1)return;if(T.layers.test(C)&&(T.isMesh||T.isLine||T.isPoints)&&(T.castShadow||T.receiveShadow&&L===ro)&&(!T.frustumCulled||T.intersectsFrustum(i))){T.modelViewMatrix.multiplyMatrices(E.matrixWorldInverse,T.matrixWorld);const F=e.update(T),O=T.material;if(Array.isArray(O)){const K=F.groups;for(let W=0,oe=K.length;W<oe;W++){const $=K[W],re=O[$.materialIndex];if(re&&re.visible){const ve=w(T,re,z,L);T.onBeforeShadow(n,T,g,E,F,ve,$),n.renderBufferDirect(E,null,F,ve,T,$),T.onAfterShadow(n,T,g,E,F,ve,$)}}}else if(O.visible){const K=w(T,O,z,L);T.onBeforeShadow(n,T,g,E,F,K,null),n.renderBufferDirect(E,null,F,K,T,null),T.onAfterShadow(n,T,g,E,F,K,null)}}const U=T.children;for(let F=0,O=U.length;F<O;F++)S(U[F],g,E,z,C,L)}function A(T){T.target.removeEventListener("dispose",A);for(const E in c){const z=c[E],C=T.target.uuid;C in z&&(z[C].dispose(),delete z[C])}}}function n2(n,e){function t(){let G=!1;const be=new tn;let Be=null;const Ve=new tn(0,0,0,0);return{setMask:function(Le){Be!==Le&&!G&&(n.colorMask(Le,Le,Le,Le),Be=Le)},setLocked:function(Le){G=Le},setClear:function(Le,ze,tt,Ge,yt){yt===!0&&(Le*=Ge,ze*=Ge,tt*=Ge),be.set(Le,ze,tt,Ge),Ve.equals(be)===!1&&(n.clearColor(Le,ze,tt,Ge),Ve.copy(be))},reset:function(){G=!1,Be=null,Ve.set(-1,0,0,0)}}}function i(){let G=!1,be=!1,Be=null,Ve=null,Le=null;return{setReversed:function(ze){if(be!==ze){const tt=e.get("EXT_clip_control");ze?tt.clipControlEXT(tt.LOWER_LEFT_EXT,tt.ZERO_TO_ONE_EXT):tt.clipControlEXT(tt.LOWER_LEFT_EXT,tt.NEGATIVE_ONE_TO_ONE_EXT),be=ze;const Ge=Le;Le=null,this.setClear(Ge)}},getReversed:function(){return be},setTest:function(ze){ze?H(n.DEPTH_TEST):ee(n.DEPTH_TEST)},setMask:function(ze){Be!==ze&&!G&&(n.depthMask(ze),Be=ze)},setFunc:function(ze){if(be&&(ze=$1[ze]),Ve!==ze){switch(ze){case Du:n.depthFunc(n.NEVER);break;case Uu:n.depthFunc(n.ALWAYS);break;case Fu:n.depthFunc(n.LESS);break;case So:n.depthFunc(n.LEQUAL);break;case Ou:n.depthFunc(n.EQUAL);break;case zu:n.depthFunc(n.GEQUAL);break;case ku:n.depthFunc(n.GREATER);break;case Bu:n.depthFunc(n.NOTEQUAL);break;default:n.depthFunc(n.LEQUAL)}Ve=ze}},setLocked:function(ze){G=ze},setClear:function(ze){Le!==ze&&(Le=ze,be&&(ze=1-ze),n.clearDepth(ze))},reset:function(){G=!1,Be=null,Ve=null,Le=null,be=!1}}}function r(){let G=!1,be=null,Be=null,Ve=null,Le=null,ze=null,tt=null,Ge=null,yt=null;return{setTest:function(ut){G||(ut?H(n.STENCIL_TEST):ee(n.STENCIL_TEST))},setMask:function(ut){be!==ut&&!G&&(n.stencilMask(ut),be=ut)},setFunc:function(ut,je,St){(Be!==ut||Ve!==je||Le!==St)&&(n.stencilFunc(ut,je,St),Be=ut,Ve=je,Le=St)},setOp:function(ut,je,St){(ze!==ut||tt!==je||Ge!==St)&&(n.stencilOp(ut,je,St),ze=ut,tt=je,Ge=St)},setLocked:function(ut){G=ut},setClear:function(ut){yt!==ut&&(n.clearStencil(ut),yt=ut)},reset:function(){G=!1,be=null,Be=null,Ve=null,Le=null,ze=null,tt=null,Ge=null,yt=null}}}const s=new t,a=new i,o=new r;let l={};const c=new WeakMap;let f={},d={},h={},p=new WeakMap,v=[],x=null,m=!1,_=null,y=null,w=null,S=null,A=null,T=null,g=null,E=new wt(0,0,0),z=0,C=!1,L=null,k=null,U=null,F=null,O=null;const K=n.getParameter(n.MAX_COMBINED_TEXTURE_IMAGE_UNITS);let W=!1,oe=0;const $=n.getParameter(n.VERSION);$.indexOf("WebGL")!==-1?(oe=parseFloat(/^WebGL (\d)/.exec($)[1]),W=oe>=1):$.indexOf("OpenGL ES")!==-1&&(oe=parseFloat(/^OpenGL ES (\d)/.exec($)[1]),W=oe>=2);let re=null,ve={};const Ie=n.getParameter(n.SCISSOR_BOX),Se=n.getParameter(n.VIEWPORT),B=new tn().fromArray(Ie),le=new tn().fromArray(Se);function he(G,be,Be,Ve){const Le=new Uint8Array(4),ze=n.createTexture();n.bindTexture(G,ze),n.texParameteri(G,n.TEXTURE_MIN_FILTER,n.NEAREST),n.texParameteri(G,n.TEXTURE_MAG_FILTER,n.NEAREST);for(let tt=0;tt<Be;tt++)G===n.TEXTURE_3D||G===n.TEXTURE_2D_ARRAY?n.texImage3D(be,0,n.RGBA,1,1,Ve,0,n.RGBA,n.UNSIGNED_BYTE,Le):n.texImage2D(be+tt,0,n.RGBA,1,1,0,n.RGBA,n.UNSIGNED_BYTE,Le);return ze}const Me={};Me[n.TEXTURE_2D]=he(n.TEXTURE_2D,n.TEXTURE_2D,1),Me[n.TEXTURE_CUBE_MAP]=he(n.TEXTURE_CUBE_MAP,n.TEXTURE_CUBE_MAP_POSITIVE_X,6),Me[n.TEXTURE_2D_ARRAY]=he(n.TEXTURE_2D_ARRAY,n.TEXTURE_2D_ARRAY,1,1),Me[n.TEXTURE_3D]=he(n.TEXTURE_3D,n.TEXTURE_3D,1,1),s.setClear(0,0,0,1),a.setClear(1),o.setClear(0),H(n.DEPTH_TEST),a.setFunc(So),ye(!1),Ne(Jd),H(n.CULL_FACE),ae(fa);function H(G){f[G]!==!0&&(n.enable(G),f[G]=!0)}function ee(G){f[G]!==!1&&(n.disable(G),f[G]=!1)}function X(G,be){return G===n.FRAMEBUFFER?h[n.DRAW_FRAMEBUFFER]===be&&h[n.READ_FRAMEBUFFER]===be?!1:(n.bindFramebuffer(n.FRAMEBUFFER,be),h[n.DRAW_FRAMEBUFFER]=be,h[n.READ_FRAMEBUFFER]=be,!0):h[G]===be?!1:(n.bindFramebuffer(G,be),h[G]=be,!0)}function ne(G){return G===n.FRAMEBUFFER&&(G=n.DRAW_FRAMEBUFFER),h[G]||null}function q(G,be){let Be=v,Ve=!1;if(G){Be=p.get(be),Be===void 0&&(Be=[],p.set(be,Be));const Le=G.textures;if(Be.length!==Le.length||Be[0]!==n.COLOR_ATTACHMENT0){for(let ze=0,tt=Le.length;ze<tt;ze++)Be[ze]=n.COLOR_ATTACHMENT0+ze;Be.length=Le.length,Ve=!0}}else Be[0]!==n.BACK&&(Be[0]=n.BACK,Ve=!0);Ve&&n.drawBuffers(Be)}function Q(G){return x!==G?(n.useProgram(G),x=G,!0):!1}const b={[Ss]:n.FUNC_ADD,[S1]:n.FUNC_SUBTRACT,[b1]:n.FUNC_REVERSE_SUBTRACT};b[w1]=n.MIN,b[E1]=n.MAX;const N={[Rm]:n.ZERO,[Nu]:n.ONE,[T1]:n.SRC_COLOR,[ed]:n.SRC_ALPHA,[I1]:n.SRC_ALPHA_SATURATE,[P1]:n.DST_COLOR,[R1]:n.DST_ALPHA,[A1]:n.ONE_MINUS_SRC_COLOR,[Cm]:n.ONE_MINUS_SRC_ALPHA,[L1]:n.ONE_MINUS_DST_COLOR,[C1]:n.ONE_MINUS_DST_ALPHA,[N1]:n.CONSTANT_COLOR,[D1]:n.ONE_MINUS_CONSTANT_COLOR,[U1]:n.CONSTANT_ALPHA,[F1]:n.ONE_MINUS_CONSTANT_ALPHA};function ae(G,be,Be,Ve,Le,ze,tt,Ge,yt,ut){if(G===fa){m===!0&&(ee(n.BLEND),m=!1);return}if(m===!1&&(H(n.BLEND),m=!0),G!==Am){if(G!==_||ut!==C){if((y!==Ss||A!==Ss)&&(n.blendEquation(n.FUNC_ADD),y=Ss,A=Ss),ut)switch(G){case uo:n.blendFuncSeparate(n.ONE,n.ONE_MINUS_SRC_ALPHA,n.ONE,n.ONE_MINUS_SRC_ALPHA);break;case Kd:n.blendFunc(n.ONE,n.ONE);break;case $d:n.blendFuncSeparate(n.ZERO,n.ONE_MINUS_SRC_COLOR,n.ZERO,n.ONE);break;case Qd:n.blendFuncSeparate(n.DST_COLOR,n.ONE_MINUS_SRC_ALPHA,n.ZERO,n.ONE);break;default:Dt("WebGLState: Invalid blending: ",G);break}else switch(G){case uo:n.blendFuncSeparate(n.SRC_ALPHA,n.ONE_MINUS_SRC_ALPHA,n.ONE,n.ONE_MINUS_SRC_ALPHA);break;case Kd:n.blendFuncSeparate(n.SRC_ALPHA,n.ONE,n.ONE,n.ONE);break;case $d:Dt("WebGLState: SubtractiveBlending requires material.premultipliedAlpha = true");break;case Qd:Dt("WebGLState: MultiplyBlending requires material.premultipliedAlpha = true");break;default:Dt("WebGLState: Invalid blending: ",G);break}w=null,S=null,T=null,g=null,E.set(0,0,0),z=0,_=G,C=ut}return}Le=Le||be,ze=ze||Be,tt=tt||Ve,(be!==y||Le!==A)&&(n.blendEquationSeparate(b[be],b[Le]),y=be,A=Le),(Be!==w||Ve!==S||ze!==T||tt!==g)&&(n.blendFuncSeparate(N[Be],N[Ve],N[ze],N[tt]),w=Be,S=Ve,T=ze,g=tt),(Ge.equals(E)===!1||yt!==z)&&(n.blendColor(Ge.r,Ge.g,Ge.b,yt),E.copy(Ge),z=yt),_=G,C=!1}function Ee(G,be){G.side===ni?ee(n.CULL_FACE):H(n.CULL_FACE);let Be=G.side===Kn;be&&(Be=!Be),ye(Be),G.blending===uo&&G.transparent===!1?ae(fa):ae(G.blending,G.blendEquation,G.blendSrc,G.blendDst,G.blendEquationAlpha,G.blendSrcAlpha,G.blendDstAlpha,G.blendColor,G.blendAlpha,G.premultipliedAlpha),a.setFunc(G.depthFunc),a.setTest(G.depthTest),a.setMask(G.depthWrite),s.setMask(G.colorWrite);const Ve=G.stencilWrite;o.setTest(Ve),Ve&&(o.setMask(G.stencilWriteMask),o.setFunc(G.stencilFunc,G.stencilRef,G.stencilFuncMask),o.setOp(G.stencilFail,G.stencilZFail,G.stencilZPass)),de(G.polygonOffset,G.polygonOffsetFactor,G.polygonOffsetUnits),G.alphaToCoverage===!0?H(n.SAMPLE_ALPHA_TO_COVERAGE):ee(n.SAMPLE_ALPHA_TO_COVERAGE)}function ye(G){L!==G&&(G?n.frontFace(n.CW):n.frontFace(n.CCW),L=G)}function Ne(G){G!==x1?(H(n.CULL_FACE),G!==k&&(G===Jd?n.cullFace(n.BACK):G===M1?n.cullFace(n.FRONT):n.cullFace(n.FRONT_AND_BACK))):ee(n.CULL_FACE),k=G}function xe(G){G!==U&&(W&&n.lineWidth(G),U=G)}function de(G,be,Be){G?(H(n.POLYGON_OFFSET_FILL),(F!==be||O!==Be)&&(F=be,O=Be,a.getReversed()&&(be=-be,Be=-Be),n.polygonOffset(be,Be))):ee(n.POLYGON_OFFSET_FILL)}function ie(G){G?H(n.SCISSOR_TEST):ee(n.SCISSOR_TEST)}function se(G){G===void 0&&(G=n.TEXTURE0+K-1),re!==G&&(n.activeTexture(G),re=G)}function I(G,be,Be){Be===void 0&&(re===null?Be=n.TEXTURE0+K-1:Be=re);let Ve=ve[Be];Ve===void 0&&(Ve={type:void 0,texture:void 0},ve[Be]=Ve),(Ve.type!==G||Ve.texture!==be)&&(re!==Be&&(n.activeTexture(Be),re=Be),n.bindTexture(G,be||Me[G]),Ve.type=G,Ve.texture=be)}function Ae(){const G=ve[re];G!==void 0&&G.type!==void 0&&(n.bindTexture(G.type,null),G.type=void 0,G.texture=void 0)}function we(){try{n.compressedTexImage2D(...arguments)}catch(G){Dt("WebGLState:",G)}}function Re(){try{n.compressedTexImage3D(...arguments)}catch(G){Dt("WebGLState:",G)}}function fe(){try{n.texSubImage2D(...arguments)}catch(G){Dt("WebGLState:",G)}}function Je(){try{n.texSubImage3D(...arguments)}catch(G){Dt("WebGLState:",G)}}function qe(){try{n.compressedTexSubImage2D(...arguments)}catch(G){Dt("WebGLState:",G)}}function Ke(){try{n.compressedTexSubImage3D(...arguments)}catch(G){Dt("WebGLState:",G)}}function R(){try{n.texStorage2D(...arguments)}catch(G){Dt("WebGLState:",G)}}function M(){try{n.texStorage3D(...arguments)}catch(G){Dt("WebGLState:",G)}}function V(){try{n.texImage2D(...arguments)}catch(G){Dt("WebGLState:",G)}}function ce(){try{n.texImage3D(...arguments)}catch(G){Dt("WebGLState:",G)}}function me(G){return d[G]!==void 0?d[G]:n.getParameter(G)}function Ue(G,be){d[G]!==be&&(n.pixelStorei(G,be),d[G]=be)}function Oe(G){B.equals(G)===!1&&(n.scissor(G.x,G.y,G.z,G.w),B.copy(G))}function Te(G){le.equals(G)===!1&&(n.viewport(G.x,G.y,G.z,G.w),le.copy(G))}function ue(G,be){let Be=c.get(be);Be===void 0&&(Be=new WeakMap,c.set(be,Be));let Ve=Be.get(G);Ve===void 0&&(Ve=n.getUniformBlockIndex(be,G.name),n.uniformBlockBinding(be,Ve,Ve),Be.set(G,Ve))}function Fe(G,be,Be){const Le=c.get(be).get(G);l[Le]!==Be&&(n.bindBufferBase(n.UNIFORM_BUFFER,Le,Be),l[Le]=Be)}function De(){n.disable(n.BLEND),n.disable(n.CULL_FACE),n.disable(n.DEPTH_TEST),n.disable(n.POLYGON_OFFSET_FILL),n.disable(n.SCISSOR_TEST),n.disable(n.STENCIL_TEST),n.disable(n.SAMPLE_ALPHA_TO_COVERAGE),n.blendEquation(n.FUNC_ADD),n.blendFunc(n.ONE,n.ZERO),n.blendFuncSeparate(n.ONE,n.ZERO,n.ONE,n.ZERO),n.blendColor(0,0,0,0),n.colorMask(!0,!0,!0,!0),n.clearColor(0,0,0,0),n.depthMask(!0),n.depthFunc(n.LESS),a.setReversed(!1),n.clearDepth(1),n.stencilMask(4294967295),n.stencilFunc(n.ALWAYS,0,4294967295),n.stencilOp(n.KEEP,n.KEEP,n.KEEP),n.clearStencil(0),n.cullFace(n.BACK),n.frontFace(n.CCW),n.polygonOffset(0,0),n.activeTexture(n.TEXTURE0),n.bindFramebuffer(n.FRAMEBUFFER,null),n.bindFramebuffer(n.DRAW_FRAMEBUFFER,null),n.bindFramebuffer(n.READ_FRAMEBUFFER,null),n.useProgram(null),n.lineWidth(1),n.scissor(0,0,n.canvas.width,n.canvas.height),n.viewport(0,0,n.canvas.width,n.canvas.height),n.pixelStorei(n.PACK_ALIGNMENT,4),n.pixelStorei(n.UNPACK_ALIGNMENT,4),n.pixelStorei(n.UNPACK_FLIP_Y_WEBGL,!1),n.pixelStorei(n.UNPACK_PREMULTIPLY_ALPHA_WEBGL,!1),n.pixelStorei(n.UNPACK_COLORSPACE_CONVERSION_WEBGL,n.BROWSER_DEFAULT_WEBGL),n.pixelStorei(n.PACK_ROW_LENGTH,0),n.pixelStorei(n.PACK_SKIP_PIXELS,0),n.pixelStorei(n.PACK_SKIP_ROWS,0),n.pixelStorei(n.UNPACK_ROW_LENGTH,0),n.pixelStorei(n.UNPACK_IMAGE_HEIGHT,0),n.pixelStorei(n.UNPACK_SKIP_PIXELS,0),n.pixelStorei(n.UNPACK_SKIP_ROWS,0),n.pixelStorei(n.UNPACK_SKIP_IMAGES,0),f={},d={},re=null,ve={},h={},l={},p=new WeakMap,v=[],x=null,m=!1,_=null,y=null,w=null,S=null,A=null,T=null,g=null,E=new wt(0,0,0),z=0,C=!1,L=null,k=null,U=null,F=null,O=null,B.set(0,0,n.canvas.width,n.canvas.height),le.set(0,0,n.canvas.width,n.canvas.height),s.reset(),a.reset(),o.reset()}return{buffers:{color:s,depth:a,stencil:o},enable:H,disable:ee,bindFramebuffer:X,getBoundFramebuffer:ne,drawBuffers:q,useProgram:Q,setBlending:ae,setMaterial:Ee,setFlipSided:ye,setCullFace:Ne,setLineWidth:xe,setPolygonOffset:de,setScissorTest:ie,activeTexture:se,bindTexture:I,unbindTexture:Ae,compressedTexImage2D:we,compressedTexImage3D:Re,texImage2D:V,texImage3D:ce,pixelStorei:Ue,getParameter:me,updateUBOMapping:ue,uniformBlockBinding:Fe,texStorage2D:R,texStorage3D:M,texSubImage2D:fe,texSubImage3D:Je,compressedTexSubImage2D:qe,compressedTexSubImage3D:Ke,scissor:Oe,viewport:Te,reset:De}}function i2(n,e,t,i,r,s,a){const o=e.has("WEBGL_multisampled_render_to_texture")?e.get("WEBGL_multisampled_render_to_texture"):null,l=typeof navigator>"u"?!1:/OculusBrowser/g.test(navigator.userAgent),c=new Ye,f=new WeakMap,d=new Set;let h;const p=new WeakMap,v=new Set,x=new FinalizationRegistry(R=>v.delete(R));let m=!1;try{m=typeof OffscreenCanvas<"u"&&new OffscreenCanvas(1,1).getContext("2d")!==null}catch{}function _(R,M){return m?new OffscreenCanvas(R,M):ec("canvas")}function y(R,M,V){let ce=1;const me=Ke(R);if((me.width>V||me.height>V)&&(ce=V/Math.max(me.width,me.height)),ce<1)if(typeof HTMLImageElement<"u"&&R instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&R instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&R instanceof ImageBitmap||typeof VideoFrame<"u"&&R instanceof VideoFrame){const Ue=Math.floor(ce*me.width),Oe=Math.floor(ce*me.height);h===void 0&&(h=_(Ue,Oe));const Te=M?_(Ue,Oe):h;return Te.width=Ue,Te.height=Oe,Te.getContext("2d").drawImage(R,0,0,Ue,Oe),vt("WebGLRenderer: Texture has been resized from ("+me.width+"x"+me.height+") to ("+Ue+"x"+Oe+")."),Te}else return"data"in R&&vt("WebGLRenderer: Image in DataTexture is too big ("+me.width+"x"+me.height+")."),R;return R}function w(R){return R.type===bi&&(e.has("OES_texture_float_linear")===!1||e.has("EXT_color_buffer_float")===!1)?!1:R.generateMipmaps}function S(R){n.generateMipmap(R)}function A(R){return R.isWebGLCubeRenderTarget?n.TEXTURE_CUBE_MAP:R.isWebGL3DRenderTarget?n.TEXTURE_3D:R.isWebGLArrayRenderTarget||R.isCompressedArrayTexture?n.TEXTURE_2D_ARRAY:n.TEXTURE_2D}function T(R,M,V,ce,me,Ue=!1){if(R!==null){if(n[R]!==void 0)return n[R];vt("WebGLRenderer: Attempt to use non-existing WebGL internal format '"+R+"'")}let Oe;ce&&(Oe=e.get("EXT_texture_norm16"),Oe||vt("WebGLRenderer: Unable to use normalized textures without EXT_texture_norm16 extension"));let Te=M;if(M===n.RED&&(V===n.FLOAT&&(Te=n.R32F),V===n.HALF_FLOAT&&(Te=n.R16F),V===n.UNSIGNED_BYTE&&(Te=n.R8),V===n.UNSIGNED_SHORT&&Oe&&(Te=Oe.R16_EXT),V===n.SHORT&&Oe&&(Te=Oe.R16_SNORM_EXT)),M===n.RED_INTEGER&&(V===n.UNSIGNED_BYTE&&(Te=n.R8UI),V===n.UNSIGNED_SHORT&&(Te=n.R16UI),V===n.UNSIGNED_INT&&(Te=n.R32UI),V===n.BYTE&&(Te=n.R8I),V===n.SHORT&&(Te=n.R16I),V===n.INT&&(Te=n.R32I)),M===n.RG&&(V===n.FLOAT&&(Te=n.RG32F),V===n.HALF_FLOAT&&(Te=n.RG16F),V===n.UNSIGNED_BYTE&&(Te=n.RG8),V===n.UNSIGNED_SHORT&&Oe&&(Te=Oe.RG16_EXT),V===n.SHORT&&Oe&&(Te=Oe.RG16_SNORM_EXT)),M===n.RG_INTEGER&&(V===n.UNSIGNED_BYTE&&(Te=n.RG8UI),V===n.UNSIGNED_SHORT&&(Te=n.RG16UI),V===n.UNSIGNED_INT&&(Te=n.RG32UI),V===n.BYTE&&(Te=n.RG8I),V===n.SHORT&&(Te=n.RG16I),V===n.INT&&(Te=n.RG32I)),M===n.RGB_INTEGER&&(V===n.UNSIGNED_BYTE&&(Te=n.RGB8UI),V===n.UNSIGNED_SHORT&&(Te=n.RGB16UI),V===n.UNSIGNED_INT&&(Te=n.RGB32UI),V===n.BYTE&&(Te=n.RGB8I),V===n.SHORT&&(Te=n.RGB16I),V===n.INT&&(Te=n.RGB32I)),M===n.RGBA_INTEGER&&(V===n.UNSIGNED_BYTE&&(Te=n.RGBA8UI),V===n.UNSIGNED_SHORT&&(Te=n.RGBA16UI),V===n.UNSIGNED_INT&&(Te=n.RGBA32UI),V===n.BYTE&&(Te=n.RGBA8I),V===n.SHORT&&(Te=n.RGBA16I),V===n.INT&&(Te=n.RGBA32I)),M===n.RGB&&(V===n.UNSIGNED_SHORT&&Oe&&(Te=Oe.RGB16_EXT),V===n.SHORT&&Oe&&(Te=Oe.RGB16_SNORM_EXT),V===n.UNSIGNED_INT_5_9_9_9_REV&&(Te=n.RGB9_E5),V===n.UNSIGNED_INT_10F_11F_11F_REV&&(Te=n.R11F_G11F_B10F)),M===n.RGBA){const ue=Ue?jl:Lt.getTransfer(me);V===n.FLOAT&&(Te=n.RGBA32F),V===n.HALF_FLOAT&&(Te=n.RGBA16F),V===n.UNSIGNED_BYTE&&(Te=ue===kt?n.SRGB8_ALPHA8:n.RGBA8),V===n.UNSIGNED_SHORT&&Oe&&(Te=Oe.RGBA16_EXT),V===n.SHORT&&Oe&&(Te=Oe.RGBA16_SNORM_EXT),V===n.UNSIGNED_SHORT_4_4_4_4&&(Te=n.RGBA4),V===n.UNSIGNED_SHORT_5_5_5_1&&(Te=n.RGB5_A1)}return(Te===n.R16F||Te===n.R32F||Te===n.RG16F||Te===n.RG32F||Te===n.RGBA16F||Te===n.RGBA32F)&&e.get("EXT_color_buffer_float"),Te}function g(R,M){let V;return R?M===null||M===fr||M===wa?V=n.DEPTH24_STENCIL8:M===bi?V=n.DEPTH32F_STENCIL8:M===bo&&(V=n.DEPTH24_STENCIL8,vt("DepthTexture: 16 bit depth attachment is not supported with stencil. Using 24-bit attachment.")):M===null||M===fr||M===wa?V=n.DEPTH_COMPONENT24:M===bi?V=n.DEPTH_COMPONENT32F:M===bo&&(V=n.DEPTH_COMPONENT16),V}function E(R,M){return w(R)===!0||R.isFramebufferTexture&&R.minFilter!==ln&&R.minFilter!==ii?Math.log2(Math.max(M.width,M.height))+1:R.mipmaps.length>0?R.mipmaps.length:R.isCompressedTexture&&Array.isArray(R.image)?M.mipmaps.length:1}function z(R){const M=new WeakRef(R);i.get(R).__ref=M,v.add(M),x.register(R,M,M)}function C(R){const M=i.get(R).__ref;M!==void 0&&(v.delete(M),x.unregister(M))}function L(R){U(R.target)}function k(R){F(R.target)}function U(R){R.removeEventListener("dispose",L),C(R),K(R),R.isVideoTexture&&f.delete(R),R.isHTMLTexture&&d.delete(R)}function F(R){R.removeEventListener("dispose",k),C(R),oe(R)}function O(){for(const R of v){const M=R.deref();M!==void 0&&(M.isRenderTarget===!0?F(M):U(M))}v.clear(),d.clear()}function K(R){const M=i.get(R);if(M.__webglInit===void 0)return;const V=R.source,ce=p.get(V);if(ce){const me=ce[M.__cacheKey];me.usedTimes--,me.usedTimes===0&&W(R),Object.keys(ce).length===0&&p.delete(V)}i.remove(R)}function W(R){const M=i.get(R);n.deleteTexture(M.__webglTexture);const V=R.source,ce=p.get(V);delete ce[M.__cacheKey],a.memory.textures--}function oe(R){const M=i.get(R);M.__depthDisposeCallback&&M.__depthDisposeCallback();const V=R.depthTexture;if(V&&V.renderTarget===R&&U(V),R.isWebGLCubeRenderTarget)for(let me=0;me<6;me++){if(Array.isArray(M.__webglFramebuffer[me]))for(let Ue=0;Ue<M.__webglFramebuffer[me].length;Ue++)n.deleteFramebuffer(M.__webglFramebuffer[me][Ue]);else n.deleteFramebuffer(M.__webglFramebuffer[me]);M.__webglDepthbuffer&&n.deleteRenderbuffer(M.__webglDepthbuffer[me])}else{if(Array.isArray(M.__webglFramebuffer))for(let me=0;me<M.__webglFramebuffer.length;me++)n.deleteFramebuffer(M.__webglFramebuffer[me]);else n.deleteFramebuffer(M.__webglFramebuffer);if(M.__webglDepthbuffer&&n.deleteRenderbuffer(M.__webglDepthbuffer),M.__webglMultisampledFramebuffer&&n.deleteFramebuffer(M.__webglMultisampledFramebuffer),M.__webglColorRenderbuffer)for(let me=0;me<M.__webglColorRenderbuffer.length;me++)M.__webglColorRenderbuffer[me]&&n.deleteRenderbuffer(M.__webglColorRenderbuffer[me]);M.__webglDepthRenderbuffer&&n.deleteRenderbuffer(M.__webglDepthRenderbuffer)}const ce=R.textures;for(let me=0,Ue=ce.length;me<Ue;me++){const Oe=i.get(ce[me]);Oe.__webglTexture&&(n.deleteTexture(Oe.__webglTexture),a.memory.textures--),i.remove(ce[me])}i.remove(R)}let $=0;function re(){$=0}function ve(){return $}function Ie(R){$=R}function Se(){const R=$;return R>=r.maxTextures&&vt("WebGLTextures: Trying to use "+(R+1)+" texture units while this GPU supports only "+r.maxTextures),$+=1,R}function B(R){const M=[];return M.push(R.wrapS),M.push(R.wrapT),M.push(R.wrapR||0),M.push(R.magFilter),M.push(R.minFilter),M.push(R.anisotropy),M.push(R.internalFormat),M.push(R.format),M.push(R.type),M.push(R.generateMipmaps),M.push(R.mipmapsAutoUpdate),M.push(R.premultiplyAlpha),M.push(R.flipY),M.push(R.unpackAlignment),M.push(R.colorSpace),M.join()}function le(R,M){const V=i.get(R);if(R.isVideoTexture&&Je(R),R.isRenderTargetTexture===!1&&R.isExternalTexture!==!0&&R.version>0&&V.__version!==R.version){const ce=R.image;if(ce===null)vt("WebGLRenderer: Texture marked for update but no image data found.");else if(ce.complete===!1)vt("WebGLRenderer: Texture marked for update but image is incomplete");else{ae(V,R,M);return}}else R.isExternalTexture&&(V.__webglTexture=R.sourceTexture?R.sourceTexture:null);t.bindTexture(n.TEXTURE_2D,V.__webglTexture,n.TEXTURE0+M)}function he(R,M){const V=i.get(R);if(R.isRenderTargetTexture===!1&&R.version>0&&V.__version!==R.version){ae(V,R,M);return}else R.isExternalTexture&&(V.__webglTexture=R.sourceTexture?R.sourceTexture:null);t.bindTexture(n.TEXTURE_2D_ARRAY,V.__webglTexture,n.TEXTURE0+M)}function Me(R,M){const V=i.get(R);if(R.isRenderTargetTexture===!1&&R.version>0&&V.__version!==R.version){ae(V,R,M);return}t.bindTexture(n.TEXTURE_3D,V.__webglTexture,n.TEXTURE0+M)}function H(R,M){const V=i.get(R);if(R.version>0&&V.__version!==R.version){Ee(V,R,M);return}t.bindTexture(n.TEXTURE_CUBE_MAP,V.__webglTexture,n.TEXTURE0+M)}const ee={[Gu]:n.REPEAT,[Tr]:n.CLAMP_TO_EDGE,[Hu]:n.MIRRORED_REPEAT},X={[ln]:n.NEAREST,[Nc]:n.NEAREST_MIPMAP_NEAREST,[jd]:n.NEAREST_MIPMAP_LINEAR,[ii]:n.LINEAR,[k1]:n.LINEAR_MIPMAP_NEAREST,[ba]:n.LINEAR_MIPMAP_LINEAR},ne={[V1]:n.NEVER,[Xm]:n.ALWAYS,[W1]:n.LESS,[Vm]:n.LEQUAL,[X1]:n.EQUAL,[Wm]:n.GEQUAL,[q1]:n.GREATER,[Y1]:n.NOTEQUAL};function q(R,M){let V=M.magFilter,ce=M.minFilter;if(M.type===bi&&M.format!==Or&&M.format!==wr&&e.has("OES_texture_float_linear")===!1&&((V!==ln||ce!==ln&&ce!==Nc)&&Ar("WebGLRenderer: Unable to use linear filtering with floating point textures. OES_texture_float_linear not supported on this device. Falling back to nearest filtering."),V=ln,ce=ce!==ln&&ce!==ii&&M.mipmaps.length>0?Nc:ln),n.texParameteri(R,n.TEXTURE_WRAP_S,ee[M.wrapS]),n.texParameteri(R,n.TEXTURE_WRAP_T,ee[M.wrapT]),(R===n.TEXTURE_3D||R===n.TEXTURE_2D_ARRAY)&&n.texParameteri(R,n.TEXTURE_WRAP_R,ee[M.wrapR]),n.texParameteri(R,n.TEXTURE_MAG_FILTER,X[V]),n.texParameteri(R,n.TEXTURE_MIN_FILTER,X[ce]),M.compareFunction&&(n.texParameteri(R,n.TEXTURE_COMPARE_MODE,n.COMPARE_REF_TO_TEXTURE),n.texParameteri(R,n.TEXTURE_COMPARE_FUNC,ne[M.compareFunction])),e.has("EXT_texture_filter_anisotropic")===!0){if(M.magFilter===ln||M.minFilter!==jd&&M.minFilter!==ba||M.type===bi&&e.has("OES_texture_float_linear")===!1)return;if(M.anisotropy>1||i.get(M).__currentAnisotropy){const me=e.get("EXT_texture_filter_anisotropic");n.texParameterf(R,me.TEXTURE_MAX_ANISOTROPY_EXT,Math.min(M.anisotropy,r.getMaxAnisotropy())),i.get(M).__currentAnisotropy=M.anisotropy}}}function Q(R,M){let V=!1;R.__webglInit===void 0&&(R.__webglInit=!0,M.addEventListener("dispose",L),z(M));const ce=M.source;let me=p.get(ce);me===void 0&&(me={},p.set(ce,me));const Ue=B(M);if(Ue!==R.__cacheKey){me[Ue]===void 0&&(me[Ue]={texture:n.createTexture(),usedTimes:0},a.memory.textures++,V=!0),me[Ue].usedTimes++;const Oe=me[R.__cacheKey];Oe!==void 0&&(me[R.__cacheKey].usedTimes--,Oe.usedTimes===0&&W(M)),R.__cacheKey=Ue,R.__webglTexture=me[Ue].texture}return V}function b(R,M,V){return Math.floor(Math.floor(R/V)/M)}function N(R,M,V,ce){const Ue=R.updateRanges;if(Ue.length===0)t.texSubImage2D(n.TEXTURE_2D,0,0,0,M.width,M.height,V,ce,M.data);else{Ue.sort((De,G)=>De.start-G.start);let Oe=0;for(let De=1;De<Ue.length;De++){const G=Ue[Oe],be=Ue[De],Be=G.start+G.count,Ve=b(be.start,M.width,4),Le=b(G.start,M.width,4);be.start<=Be+1&&Ve===Le&&b(be.start+be.count-1,M.width,4)===Ve?G.count=Math.max(G.count,be.start+be.count-G.start):(++Oe,Ue[Oe]=be)}Ue.length=Oe+1;const Te=t.getParameter(n.UNPACK_ROW_LENGTH),ue=t.getParameter(n.UNPACK_SKIP_PIXELS),Fe=t.getParameter(n.UNPACK_SKIP_ROWS);t.pixelStorei(n.UNPACK_ROW_LENGTH,M.width);for(let De=0,G=Ue.length;De<G;De++){const be=Ue[De],Be=Math.floor(be.start/4),Ve=Math.ceil(be.count/4),Le=Be%M.width,ze=Math.floor(Be/M.width),tt=Ve,Ge=1;t.pixelStorei(n.UNPACK_SKIP_PIXELS,Le),t.pixelStorei(n.UNPACK_SKIP_ROWS,ze),t.texSubImage2D(n.TEXTURE_2D,0,Le,ze,tt,Ge,V,ce,M.data)}R.clearUpdateRanges(),t.pixelStorei(n.UNPACK_ROW_LENGTH,Te),t.pixelStorei(n.UNPACK_SKIP_PIXELS,ue),t.pixelStorei(n.UNPACK_SKIP_ROWS,Fe)}}function ae(R,M,V){let ce=n.TEXTURE_2D;(M.isDataArrayTexture||M.isCompressedArrayTexture)&&(ce=n.TEXTURE_2D_ARRAY),M.isData3DTexture&&(ce=n.TEXTURE_3D);const me=Q(R,M),Ue=M.source;t.bindTexture(ce,R.__webglTexture,n.TEXTURE0+V);const Oe=i.get(Ue);if(Ue.version!==Oe.__version||me===!0){if(t.activeTexture(n.TEXTURE0+V),(typeof ImageBitmap<"u"&&M.image instanceof ImageBitmap)===!1){const Ge=Lt.getPrimaries(Lt.workingColorSpace),yt=M.colorSpace===Jr?null:Lt.getPrimaries(M.colorSpace),ut=M.colorSpace===Jr||Ge===yt?n.NONE:n.BROWSER_DEFAULT_WEBGL;t.pixelStorei(n.UNPACK_FLIP_Y_WEBGL,M.flipY),t.pixelStorei(n.UNPACK_PREMULTIPLY_ALPHA_WEBGL,M.premultiplyAlpha),t.pixelStorei(n.UNPACK_COLORSPACE_CONVERSION_WEBGL,ut)}t.pixelStorei(n.UNPACK_ALIGNMENT,M.unpackAlignment);let ue=y(M.image,!1,r.maxTextureSize);ue=qe(M,ue);const Fe=s.convert(M.format,M.colorSpace),De=s.convert(M.type);let G=T(M.internalFormat,Fe,De,M.normalized,M.colorSpace,M.isVideoTexture);q(ce,M);let be;const Be=M.mipmaps,Ve=M.isVideoTexture!==!0,Le=Oe.__version===void 0||me===!0,ze=Ue.dataReady,tt=E(M,ue);if(M.isDepthTexture)G=g(M.format===wr,M.type),Le&&(Ve?t.texStorage2D(n.TEXTURE_2D,1,G,ue.width,ue.height):t.texImage2D(n.TEXTURE_2D,0,G,ue.width,ue.height,0,Fe,De,null));else if(M.isDataTexture)if(Be.length>0){Ve&&Le&&t.texStorage2D(n.TEXTURE_2D,tt,G,Be[0].width,Be[0].height);for(let Ge=0,yt=Be.length;Ge<yt;Ge++)be=Be[Ge],Ve?ze&&t.texSubImage2D(n.TEXTURE_2D,Ge,0,0,be.width,be.height,Fe,De,be.data):t.texImage2D(n.TEXTURE_2D,Ge,G,be.width,be.height,0,Fe,De,be.data);M.generateMipmaps=!1}else Ve?(Le&&t.texStorage2D(n.TEXTURE_2D,tt,G,ue.width,ue.height),ze&&N(M,ue,Fe,De)):t.texImage2D(n.TEXTURE_2D,0,G,ue.width,ue.height,0,Fe,De,ue.data);else if(M.isCompressedTexture)if(M.isCompressedArrayTexture){Ve&&Le&&t.texStorage3D(n.TEXTURE_2D_ARRAY,tt,G,Be[0].width,Be[0].height,ue.depth);for(let Ge=0,yt=Be.length;Ge<yt;Ge++)if(be=Be[Ge],M.format!==tr)if(Fe!==null)if(Ve){if(ze)if(M.layerUpdates.size>0){const ut=Bh(be.width,be.height,M.format,M.type);for(const je of M.layerUpdates){const St=be.data.subarray(je*ut/be.data.BYTES_PER_ELEMENT,(je+1)*ut/be.data.BYTES_PER_ELEMENT);t.compressedTexSubImage3D(n.TEXTURE_2D_ARRAY,Ge,0,0,je,be.width,be.height,1,Fe,St)}}else t.compressedTexSubImage3D(n.TEXTURE_2D_ARRAY,Ge,0,0,0,be.width,be.height,ue.depth,Fe,be.data)}else t.compressedTexImage3D(n.TEXTURE_2D_ARRAY,Ge,G,be.width,be.height,ue.depth,0,be.data,0,0);else vt("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()");else Ve?ze&&t.texSubImage3D(n.TEXTURE_2D_ARRAY,Ge,0,0,0,be.width,be.height,ue.depth,Fe,De,be.data):t.texImage3D(n.TEXTURE_2D_ARRAY,Ge,G,be.width,be.height,ue.depth,0,Fe,De,be.data);M.layerUpdates.size>0&&M.clearLayerUpdates()}else{Ve&&Le&&t.texStorage2D(n.TEXTURE_2D,tt,G,Be[0].width,Be[0].height);for(let Ge=0,yt=Be.length;Ge<yt;Ge++)be=Be[Ge],M.format!==tr?Fe!==null?Ve?ze&&t.compressedTexSubImage2D(n.TEXTURE_2D,Ge,0,0,be.width,be.height,Fe,be.data):t.compressedTexImage2D(n.TEXTURE_2D,Ge,G,be.width,be.height,0,be.data):vt("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()"):Ve?ze&&t.texSubImage2D(n.TEXTURE_2D,Ge,0,0,be.width,be.height,Fe,De,be.data):t.texImage2D(n.TEXTURE_2D,Ge,G,be.width,be.height,0,Fe,De,be.data)}else if(M.isDataArrayTexture)if(Ve){if(Le&&t.texStorage3D(n.TEXTURE_2D_ARRAY,tt,G,ue.width,ue.height,ue.depth),ze)if(M.layerUpdates.size>0){const Ge=Bh(ue.width,ue.height,M.format,M.type);for(const yt of M.layerUpdates){const ut=ue.data.subarray(yt*Ge/ue.data.BYTES_PER_ELEMENT,(yt+1)*Ge/ue.data.BYTES_PER_ELEMENT);t.texSubImage3D(n.TEXTURE_2D_ARRAY,0,0,0,yt,ue.width,ue.height,1,Fe,De,ut)}M.clearLayerUpdates()}else t.texSubImage3D(n.TEXTURE_2D_ARRAY,0,0,0,0,ue.width,ue.height,ue.depth,Fe,De,ue.data)}else t.texImage3D(n.TEXTURE_2D_ARRAY,0,G,ue.width,ue.height,ue.depth,0,Fe,De,ue.data);else if(M.isData3DTexture)Ve?(Le&&t.texStorage3D(n.TEXTURE_3D,tt,G,ue.width,ue.height,ue.depth),ze&&t.texSubImage3D(n.TEXTURE_3D,0,0,0,0,ue.width,ue.height,ue.depth,Fe,De,ue.data)):t.texImage3D(n.TEXTURE_3D,0,G,ue.width,ue.height,ue.depth,0,Fe,De,ue.data);else if(M.isFramebufferTexture){if(Le)if(Ve)t.texStorage2D(n.TEXTURE_2D,tt,G,ue.width,ue.height);else{let Ge=ue.width,yt=ue.height;for(let ut=0;ut<tt;ut++)t.texImage2D(n.TEXTURE_2D,ut,G,Ge,yt,0,Fe,De,null),Ge>>=1,yt>>=1}}else if(M.isHTMLTexture){if(typeof n.texElementSubImage2D=="function"){const Ge=n.canvas;if(Ge.getAttribute("content")!=="drawable"&&Ge.setAttribute("content","drawable"),ue.hasAttribute("drawable")||ue.setAttribute("drawable",""),ue.parentNode!==Ge){Ge.appendChild(ue),d.add(M),Ge.onpaint=St=>{const dn=St.changedElements;for(const Pi of d)dn.includes(Pi.image)&&(Pi.needsUpdate=!0)},Ge.requestPaint();return}let yt;try{yt=Ge.getElementImageDefaultSize(ue)}catch(St){if(St.name!=="InvalidStateError")throw St;Ge.requestPaint();return}const ut=Math.ceil(yt.width),je=Math.ceil(yt.height);if(ut===0||je===0)return;(Le||R.__width!==ut||R.__height!==je)&&(t.texImage2D(n.TEXTURE_2D,0,n.RGBA8,ut,je,0,n.RGBA,n.UNSIGNED_BYTE,null),R.__width=ut,R.__height=je),n.texElementSubImage2D(n.TEXTURE_2D,0,0,0,ue,{width:ut,height:je}),n.texParameteri(n.TEXTURE_2D,n.TEXTURE_MIN_FILTER,n.LINEAR),n.texParameteri(n.TEXTURE_2D,n.TEXTURE_WRAP_S,n.CLAMP_TO_EDGE),n.texParameteri(n.TEXTURE_2D,n.TEXTURE_WRAP_T,n.CLAMP_TO_EDGE)}}else if(Be.length>0){if(Ve&&Le){const Ge=Ke(Be[0]);t.texStorage2D(n.TEXTURE_2D,tt,G,Ge.width,Ge.height)}for(let Ge=0,yt=Be.length;Ge<yt;Ge++)be=Be[Ge],Ve?ze&&t.texSubImage2D(n.TEXTURE_2D,Ge,0,0,Fe,De,be):t.texImage2D(n.TEXTURE_2D,Ge,G,Fe,De,be);M.generateMipmaps=!1}else if(Ve){if(Le){const Ge=Ke(ue);t.texStorage2D(n.TEXTURE_2D,tt,G,Ge.width,Ge.height)}ze&&t.texSubImage2D(n.TEXTURE_2D,0,0,0,Fe,De,ue)}else t.texImage2D(n.TEXTURE_2D,0,G,Fe,De,ue);w(M)&&M.mipmapsAutoUpdate===!0&&S(ce),Oe.__version=Ue.version,M.onUpdate&&M.onUpdate(M)}R.__version=M.version}function Ee(R,M,V){if(M.image.length!==6)return;const ce=Q(R,M),me=M.source;t.bindTexture(n.TEXTURE_CUBE_MAP,R.__webglTexture,n.TEXTURE0+V);const Ue=i.get(me);if(me.version!==Ue.__version||ce===!0){t.activeTexture(n.TEXTURE0+V);const Oe=Lt.getPrimaries(Lt.workingColorSpace),Te=M.colorSpace===Jr?null:Lt.getPrimaries(M.colorSpace),ue=M.colorSpace===Jr||Oe===Te?n.NONE:n.BROWSER_DEFAULT_WEBGL;t.pixelStorei(n.UNPACK_FLIP_Y_WEBGL,M.flipY),t.pixelStorei(n.UNPACK_PREMULTIPLY_ALPHA_WEBGL,M.premultiplyAlpha),t.pixelStorei(n.UNPACK_ALIGNMENT,M.unpackAlignment),t.pixelStorei(n.UNPACK_COLORSPACE_CONVERSION_WEBGL,ue);const Fe=M.isCompressedTexture||M.image[0].isCompressedTexture,De=M.image[0]&&M.image[0].isDataTexture,G=[];for(let je=0;je<6;je++)!Fe&&!De?G[je]=y(M.image[je],!0,r.maxCubemapSize):G[je]=De?M.image[je].image:M.image[je],G[je]=qe(M,G[je]);const be=G[0],Be=s.convert(M.format,M.colorSpace),Ve=s.convert(M.type);let Le=T(M.internalFormat,Be,Ve,M.normalized,M.colorSpace);const ze=M.isVideoTexture!==!0,tt=Ue.__version===void 0||ce===!0,Ge=me.dataReady;let yt=E(M,be);q(n.TEXTURE_CUBE_MAP,M);let ut;if(M.isDepthTexture){if(Le=g(M.format===wr,M.type),tt)if(ze)t.texStorage2D(n.TEXTURE_CUBE_MAP,1,Le,be.width,be.height);else for(let je=0;je<6;je++)t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,0,Le,be.width,be.height,0,Be,Ve,null)}else if(Fe){ze&&tt&&t.texStorage2D(n.TEXTURE_CUBE_MAP,yt,Le,be.width,be.height);for(let je=0;je<6;je++){ut=G[je].mipmaps;for(let St=0;St<ut.length;St++){const dn=ut[St];M.format!==tr?Be!==null?ze?Ge&&t.compressedTexSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,St,0,0,dn.width,dn.height,Be,dn.data):t.compressedTexImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,St,Le,dn.width,dn.height,0,dn.data):vt("WebGLRenderer: Attempt to load unsupported compressed texture format in .setTextureCube()"):ze?Ge&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,St,0,0,dn.width,dn.height,Be,Ve,dn.data):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,St,Le,dn.width,dn.height,0,Be,Ve,dn.data)}}}else{if(ut=M.mipmaps,ze&&tt){ut.length>0&&yt++;const je=Ke(G[0]);t.texStorage2D(n.TEXTURE_CUBE_MAP,yt,Le,je.width,je.height)}for(let je=0;je<6;je++)if(De){ze?Ge&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,0,0,0,G[je].width,G[je].height,Be,Ve,G[je].data):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,0,Le,G[je].width,G[je].height,0,Be,Ve,G[je].data);for(let St=0;St<ut.length;St++){const Pi=ut[St].image[je].image;ze?Ge&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,St+1,0,0,Pi.width,Pi.height,Be,Ve,Pi.data):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,St+1,Le,Pi.width,Pi.height,0,Be,Ve,Pi.data)}}else{ze?Ge&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,0,0,0,Be,Ve,G[je]):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,0,Le,Be,Ve,G[je]);for(let St=0;St<ut.length;St++){const dn=ut[St];ze?Ge&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,St+1,0,0,Be,Ve,dn.image[je]):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+je,St+1,Le,Be,Ve,dn.image[je])}}}w(M)&&M.mipmapsAutoUpdate===!0&&S(n.TEXTURE_CUBE_MAP),Ue.__version=me.version,M.onUpdate&&M.onUpdate(M)}R.__version=M.version}function ye(R,M,V,ce,me,Ue){const Oe=s.convert(V.format,V.colorSpace),Te=s.convert(V.type),ue=T(V.internalFormat,Oe,Te,V.normalized,V.colorSpace),Fe=i.get(M),De=i.get(V);if(De.__renderTarget=M,!Fe.__hasExternalTextures){const G=Math.max(1,M.width>>Ue),be=Math.max(1,M.height>>Ue);me===n.TEXTURE_3D||me===n.TEXTURE_2D_ARRAY?t.texImage3D(me,Ue,ue,G,be,M.depth,0,Oe,Te,null):t.texImage2D(me,Ue,ue,G,be,0,Oe,Te,null)}t.bindFramebuffer(n.FRAMEBUFFER,R),fe(M)?o.framebufferTexture2DMultisampleEXT(n.FRAMEBUFFER,ce,me,De.__webglTexture,0,Re(M)):(me===n.TEXTURE_2D||me>=n.TEXTURE_CUBE_MAP_POSITIVE_X&&me<=n.TEXTURE_CUBE_MAP_NEGATIVE_Z)&&n.framebufferTexture2D(n.FRAMEBUFFER,ce,me,De.__webglTexture,Ue),t.bindFramebuffer(n.FRAMEBUFFER,null)}function Ne(R,M,V){if(n.bindRenderbuffer(n.RENDERBUFFER,R),M.depthBuffer){const ce=M.depthTexture,me=ce&&ce.isDepthTexture?ce.type:null,Ue=g(M.stencilBuffer,me),Oe=M.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT;fe(M)?o.renderbufferStorageMultisampleEXT(n.RENDERBUFFER,Re(M),Ue,M.width,M.height):V?n.renderbufferStorageMultisample(n.RENDERBUFFER,Re(M),Ue,M.width,M.height):n.renderbufferStorage(n.RENDERBUFFER,Ue,M.width,M.height),n.framebufferRenderbuffer(n.FRAMEBUFFER,Oe,n.RENDERBUFFER,R)}else{const ce=M.textures;for(let me=0;me<ce.length;me++){const Ue=ce[me],Oe=s.convert(Ue.format,Ue.colorSpace),Te=s.convert(Ue.type),ue=T(Ue.internalFormat,Oe,Te,Ue.normalized,Ue.colorSpace);fe(M)?o.renderbufferStorageMultisampleEXT(n.RENDERBUFFER,Re(M),ue,M.width,M.height):V?n.renderbufferStorageMultisample(n.RENDERBUFFER,Re(M),ue,M.width,M.height):n.renderbufferStorage(n.RENDERBUFFER,ue,M.width,M.height)}}n.bindRenderbuffer(n.RENDERBUFFER,null)}function xe(R,M,V){const ce=M.isWebGLCubeRenderTarget===!0;if(t.bindFramebuffer(n.FRAMEBUFFER,R),!(M.depthTexture&&M.depthTexture.isDepthTexture))throw new Error("THREE.WebGLTextures: renderTarget.depthTexture must be an instance of THREE.DepthTexture.");const me=i.get(M.depthTexture);me.__renderTarget=M;const Ue=ce?M.depthTexture.image[0]:M.depthTexture.image;(!me.__webglTexture||Ue.width!==M.width||Ue.height!==M.height)&&(Ue.width=M.width,Ue.height=M.height,M.depthTexture.needsUpdate=!0),ce?H(M.depthTexture,0):le(M.depthTexture,0);const Oe=me.__webglTexture,Te=Re(M),ue=ce?n.TEXTURE_CUBE_MAP_POSITIVE_X+V:n.TEXTURE_2D,Fe=M.depthTexture.format===wr?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT;if(M.depthTexture.format===Or)fe(M)?o.framebufferTexture2DMultisampleEXT(n.FRAMEBUFFER,Fe,ue,Oe,0,Te):n.framebufferTexture2D(n.FRAMEBUFFER,Fe,ue,Oe,0);else if(M.depthTexture.format===wr)fe(M)?o.framebufferTexture2DMultisampleEXT(n.FRAMEBUFFER,Fe,ue,Oe,0,Te):n.framebufferTexture2D(n.FRAMEBUFFER,Fe,ue,Oe,0);else throw new Error("THREE.WebGLTextures: Unknown depthTexture format.")}function de(R){const M=i.get(R),V=R.isWebGLCubeRenderTarget===!0;if(M.__boundDepthTexture!==R.depthTexture){const ce=R.depthTexture;if(M.__depthDisposeCallback&&M.__depthDisposeCallback(),ce){const me=()=>{delete M.__boundDepthTexture,delete M.__depthDisposeCallback,ce.removeEventListener("dispose",me)};ce.addEventListener("dispose",me),M.__depthDisposeCallback=me}M.__boundDepthTexture=ce}if(R.depthTexture&&!M.__autoAllocateDepthBuffer)if(V)for(let ce=0;ce<6;ce++)xe(M.__webglFramebuffer[ce],R,ce);else R.texture.mipmaps.length>0?xe(M.__webglFramebuffer[0],R,0):xe(M.__webglFramebuffer,R,0);else if(V){M.__webglDepthbuffer=[];for(let ce=0;ce<6;ce++)if(t.bindFramebuffer(n.FRAMEBUFFER,M.__webglFramebuffer[ce]),M.__webglDepthbuffer[ce]===void 0)M.__webglDepthbuffer[ce]=n.createRenderbuffer(),Ne(M.__webglDepthbuffer[ce],R,!1);else{const me=R.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT,Ue=M.__webglDepthbuffer[ce];n.bindRenderbuffer(n.RENDERBUFFER,Ue),n.framebufferRenderbuffer(n.FRAMEBUFFER,me,n.RENDERBUFFER,Ue)}}else if(R.texture.mipmaps.length>0?t.bindFramebuffer(n.FRAMEBUFFER,M.__webglFramebuffer[0]):t.bindFramebuffer(n.FRAMEBUFFER,M.__webglFramebuffer),M.__webglDepthbuffer===void 0)M.__webglDepthbuffer=n.createRenderbuffer(),Ne(M.__webglDepthbuffer,R,!1);else{const me=R.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT,Ue=M.__webglDepthbuffer;n.bindRenderbuffer(n.RENDERBUFFER,Ue),n.framebufferRenderbuffer(n.FRAMEBUFFER,me,n.RENDERBUFFER,Ue)}t.bindFramebuffer(n.FRAMEBUFFER,null)}function ie(R,M,V){const ce=i.get(R);M!==void 0&&ye(ce.__webglFramebuffer,R,R.texture,n.COLOR_ATTACHMENT0,n.TEXTURE_2D,0),V!==void 0&&de(R)}function se(R){const M=R.texture,V=i.get(R),ce=i.get(M);R.addEventListener("dispose",k),z(R);const me=R.textures,Ue=R.isWebGLCubeRenderTarget===!0,Oe=me.length>1;if(Oe||(ce.__webglTexture===void 0&&(ce.__webglTexture=n.createTexture()),ce.__version=M.version,a.memory.textures++),Ue){V.__webglFramebuffer=[];for(let Te=0;Te<6;Te++)if(M.mipmaps.length>0){V.__webglFramebuffer[Te]=[];for(let ue=0;ue<M.mipmaps.length;ue++)V.__webglFramebuffer[Te][ue]=n.createFramebuffer()}else V.__webglFramebuffer[Te]=n.createFramebuffer()}else{if(M.mipmaps.length>0){V.__webglFramebuffer=[];for(let Te=0;Te<M.mipmaps.length;Te++)V.__webglFramebuffer[Te]=n.createFramebuffer()}else V.__webglFramebuffer=n.createFramebuffer();if(Oe)for(let Te=0,ue=me.length;Te<ue;Te++){const Fe=i.get(me[Te]);Fe.__webglTexture===void 0&&(Fe.__webglTexture=n.createTexture(),a.memory.textures++)}if(R.samples>0&&fe(R)===!1){V.__webglMultisampledFramebuffer=n.createFramebuffer(),V.__webglColorRenderbuffer=[],t.bindFramebuffer(n.FRAMEBUFFER,V.__webglMultisampledFramebuffer);for(let Te=0;Te<me.length;Te++){const ue=me[Te];V.__webglColorRenderbuffer[Te]=n.createRenderbuffer(),n.bindRenderbuffer(n.RENDERBUFFER,V.__webglColorRenderbuffer[Te]);const Fe=s.convert(ue.format,ue.colorSpace),De=s.convert(ue.type),G=T(ue.internalFormat,Fe,De,ue.normalized,ue.colorSpace,R.isXRRenderTarget===!0),be=Re(R);n.renderbufferStorageMultisample(n.RENDERBUFFER,be,G,R.width,R.height),n.framebufferRenderbuffer(n.FRAMEBUFFER,n.COLOR_ATTACHMENT0+Te,n.RENDERBUFFER,V.__webglColorRenderbuffer[Te])}n.bindRenderbuffer(n.RENDERBUFFER,null),R.depthBuffer&&(V.__webglDepthRenderbuffer=n.createRenderbuffer(),Ne(V.__webglDepthRenderbuffer,R,!0)),t.bindFramebuffer(n.FRAMEBUFFER,null)}}if(Ue){t.bindTexture(n.TEXTURE_CUBE_MAP,ce.__webglTexture),q(n.TEXTURE_CUBE_MAP,M);for(let Te=0;Te<6;Te++)if(M.mipmaps.length>0)for(let ue=0;ue<M.mipmaps.length;ue++)ye(V.__webglFramebuffer[Te][ue],R,M,n.COLOR_ATTACHMENT0,n.TEXTURE_CUBE_MAP_POSITIVE_X+Te,ue);else ye(V.__webglFramebuffer[Te],R,M,n.COLOR_ATTACHMENT0,n.TEXTURE_CUBE_MAP_POSITIVE_X+Te,0);w(M)?S(n.TEXTURE_CUBE_MAP):M.mipmaps.length>0&&n.texParameteri(n.TEXTURE_CUBE_MAP,n.TEXTURE_MAX_LEVEL,M.mipmaps.length-1),t.unbindTexture()}else if(Oe){for(let Te=0,ue=me.length;Te<ue;Te++){const Fe=me[Te],De=i.get(Fe);let G=n.TEXTURE_2D;(R.isWebGL3DRenderTarget||R.isWebGLArrayRenderTarget)&&(G=R.isWebGL3DRenderTarget?n.TEXTURE_3D:n.TEXTURE_2D_ARRAY),t.bindTexture(G,De.__webglTexture),q(G,Fe),ye(V.__webglFramebuffer,R,Fe,n.COLOR_ATTACHMENT0+Te,G,0),w(Fe)&&S(G)}t.unbindTexture()}else{let Te=n.TEXTURE_2D;if((R.isWebGL3DRenderTarget||R.isWebGLArrayRenderTarget)&&(Te=R.isWebGL3DRenderTarget?n.TEXTURE_3D:n.TEXTURE_2D_ARRAY),t.bindTexture(Te,ce.__webglTexture),q(Te,M),M.mipmaps.length>0)for(let ue=0;ue<M.mipmaps.length;ue++)ye(V.__webglFramebuffer[ue],R,M,n.COLOR_ATTACHMENT0,Te,ue);else ye(V.__webglFramebuffer,R,M,n.COLOR_ATTACHMENT0,Te,0);w(M)?S(Te):M.mipmaps.length>0&&n.texParameteri(Te,n.TEXTURE_MAX_LEVEL,M.mipmaps.length-1),t.unbindTexture()}R.depthBuffer&&de(R)}function I(R){const M=R.textures;for(let V=0,ce=M.length;V<ce;V++){const me=M[V];if(w(me)&&me.mipmapsAutoUpdate===!0){const Ue=A(R),Oe=i.get(me).__webglTexture;t.bindTexture(Ue,Oe),S(Ue),t.unbindTexture()}}}const Ae=[];function we(R){if(R.samples>0){if(fe(R)===!1){const M=R.textures,V=R.width,ce=R.height;let me=n.COLOR_BUFFER_BIT;const Ue=R.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT,Oe=i.get(R),Te=M.length>1;if(Te)for(let Fe=0;Fe<M.length;Fe++)t.bindFramebuffer(n.FRAMEBUFFER,Oe.__webglMultisampledFramebuffer),n.framebufferRenderbuffer(n.FRAMEBUFFER,n.COLOR_ATTACHMENT0+Fe,n.RENDERBUFFER,null),t.bindFramebuffer(n.FRAMEBUFFER,Oe.__webglFramebuffer),n.framebufferTexture2D(n.DRAW_FRAMEBUFFER,n.COLOR_ATTACHMENT0+Fe,n.TEXTURE_2D,null,0);t.bindFramebuffer(n.READ_FRAMEBUFFER,Oe.__webglMultisampledFramebuffer),R.texture.mipmaps.length>0?t.bindFramebuffer(n.DRAW_FRAMEBUFFER,Oe.__webglFramebuffer[0]):t.bindFramebuffer(n.DRAW_FRAMEBUFFER,Oe.__webglFramebuffer);for(let Fe=0;Fe<M.length;Fe++){if(R.resolveDepthBuffer&&(R.depthBuffer&&(me|=n.DEPTH_BUFFER_BIT),R.stencilBuffer&&R.resolveStencilBuffer&&(me|=n.STENCIL_BUFFER_BIT)),Te){n.framebufferRenderbuffer(n.READ_FRAMEBUFFER,n.COLOR_ATTACHMENT0,n.RENDERBUFFER,Oe.__webglColorRenderbuffer[Fe]);const De=i.get(M[Fe]).__webglTexture;n.framebufferTexture2D(n.DRAW_FRAMEBUFFER,n.COLOR_ATTACHMENT0,n.TEXTURE_2D,De,0)}n.blitFramebuffer(0,0,V,ce,0,0,V,ce,me,n.NEAREST),l===!0&&(Ae.length=0,Ae.push(n.COLOR_ATTACHMENT0+Fe),R.depthBuffer&&R.storeMultisampledDepthBuffer===!1&&Ae.push(Ue),n.invalidateFramebuffer(n.READ_FRAMEBUFFER,Ae))}if(t.bindFramebuffer(n.READ_FRAMEBUFFER,null),t.bindFramebuffer(n.DRAW_FRAMEBUFFER,null),Te)for(let Fe=0;Fe<M.length;Fe++){t.bindFramebuffer(n.FRAMEBUFFER,Oe.__webglMultisampledFramebuffer),n.framebufferRenderbuffer(n.FRAMEBUFFER,n.COLOR_ATTACHMENT0+Fe,n.RENDERBUFFER,Oe.__webglColorRenderbuffer[Fe]);const De=i.get(M[Fe]).__webglTexture;t.bindFramebuffer(n.FRAMEBUFFER,Oe.__webglFramebuffer),n.framebufferTexture2D(n.DRAW_FRAMEBUFFER,n.COLOR_ATTACHMENT0+Fe,n.TEXTURE_2D,De,0)}t.bindFramebuffer(n.DRAW_FRAMEBUFFER,Oe.__webglMultisampledFramebuffer)}else if(R.depthBuffer&&R.storeMultisampledDepthBuffer===!1&&l){const M=R.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT;n.invalidateFramebuffer(n.DRAW_FRAMEBUFFER,[M])}}}function Re(R){return Math.min(r.maxSamples,R.samples)}function fe(R){const M=i.get(R);return R.samples>0&&e.has("WEBGL_multisampled_render_to_texture")===!0&&M.__useRenderToTexture!==!1}function Je(R){const M=a.render.frame;f.get(R)!==M&&(f.set(R,M),R.update())}function qe(R,M){const V=R.colorSpace,ce=R.format,me=R.type;return R.isCompressedTexture===!0||R.isVideoTexture===!0||V!==Ql&&V!==Jr&&(Lt.getTransfer(V)===kt?(ce!==tr||me!==hi)&&vt("WebGLTextures: sRGB encoded textures have to use RGBAFormat and UnsignedByteType."):Dt("WebGLTextures: Unsupported texture color space:",V)),M}function Ke(R){return typeof HTMLImageElement<"u"&&R instanceof HTMLImageElement?(c.width=R.naturalWidth||R.width,c.height=R.naturalHeight||R.height):typeof VideoFrame<"u"&&R instanceof VideoFrame?(c.width=R.displayWidth,c.height=R.displayHeight):(c.width=R.width,c.height=R.height),c}this.allocateTextureUnit=Se,this.resetTextureUnits=re,this.getTextureUnits=ve,this.setTextureUnits=Ie,this.setTexture2D=le,this.setTexture2DArray=he,this.setTexture3D=Me,this.setTextureCube=H,this.rebindTextures=ie,this.setupRenderTarget=se,this.updateRenderTargetMipmap=I,this.updateMultisampleRenderTarget=we,this.setupDepthRenderbuffer=de,this.setupFrameBufferTexture=ye,this.useMultisampledRTT=fe,this.dispose=O}function r2(n,e){function t(i,r=Jr){let s;const a=Lt.getTransfer(r);if(i===hi)return n.UNSIGNED_BYTE;if(i===rd)return n.UNSIGNED_SHORT_4_4_4_4;if(i===sd)return n.UNSIGNED_SHORT_5_5_5_1;if(i===km)return n.UNSIGNED_INT_5_9_9_9_REV;if(i===Bm)return n.UNSIGNED_INT_10F_11F_11F_REV;if(i===Om)return n.BYTE;if(i===zm)return n.SHORT;if(i===bo)return n.UNSIGNED_SHORT;if(i===id)return n.INT;if(i===fr)return n.UNSIGNED_INT;if(i===bi)return n.FLOAT;if(i===dr)return n.HALF_FLOAT;if(i===Gm)return n.ALPHA;if(i===Hm)return n.RGB;if(i===tr)return n.RGBA;if(i===Or)return n.DEPTH_COMPONENT;if(i===wr)return n.DEPTH_STENCIL;if(i===ad)return n.RED;if(i===od)return n.RED_INTEGER;if(i===Us)return n.RG;if(i===ld)return n.RG_INTEGER;if(i===cd)return n.RGBA_INTEGER;if(i===Ll||i===Il||i===Nl||i===Dl)if(a===kt)if(s=e.get("WEBGL_compressed_texture_s3tc_srgb"),s!==null){if(i===Ll)return s.COMPRESSED_SRGB_S3TC_DXT1_EXT;if(i===Il)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT1_EXT;if(i===Nl)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT3_EXT;if(i===Dl)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT5_EXT}else return null;else if(s=e.get("WEBGL_compressed_texture_s3tc"),s!==null){if(i===Ll)return s.COMPRESSED_RGB_S3TC_DXT1_EXT;if(i===Il)return s.COMPRESSED_RGBA_S3TC_DXT1_EXT;if(i===Nl)return s.COMPRESSED_RGBA_S3TC_DXT3_EXT;if(i===Dl)return s.COMPRESSED_RGBA_S3TC_DXT5_EXT}else return null;if(i===Vu||i===Wu||i===Xu||i===qu)if(s=e.get("WEBGL_compressed_texture_pvrtc"),s!==null){if(i===Vu)return s.COMPRESSED_RGB_PVRTC_4BPPV1_IMG;if(i===Wu)return s.COMPRESSED_RGB_PVRTC_2BPPV1_IMG;if(i===Xu)return s.COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;if(i===qu)return s.COMPRESSED_RGBA_PVRTC_2BPPV1_IMG}else return null;if(i===Yu||i===Zu||i===Ju||i===Ku||i===$u||i===Jl||i===Qu)if(s=e.get("WEBGL_compressed_texture_etc"),s!==null){if(i===Yu||i===Zu)return a===kt?s.COMPRESSED_SRGB8_ETC2:s.COMPRESSED_RGB8_ETC2;if(i===Ju)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ETC2_EAC:s.COMPRESSED_RGBA8_ETC2_EAC;if(i===Ku)return s.COMPRESSED_R11_EAC;if(i===$u)return s.COMPRESSED_SIGNED_R11_EAC;if(i===Jl)return s.COMPRESSED_RG11_EAC;if(i===Qu)return s.COMPRESSED_SIGNED_RG11_EAC}else return null;if(i===ju||i===ef||i===tf||i===nf||i===rf||i===sf||i===af||i===of||i===lf||i===cf||i===uf||i===ff||i===df||i===hf)if(s=e.get("WEBGL_compressed_texture_astc"),s!==null){if(i===ju)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_4x4_KHR:s.COMPRESSED_RGBA_ASTC_4x4_KHR;if(i===ef)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_5x4_KHR:s.COMPRESSED_RGBA_ASTC_5x4_KHR;if(i===tf)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_5x5_KHR:s.COMPRESSED_RGBA_ASTC_5x5_KHR;if(i===nf)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_6x5_KHR:s.COMPRESSED_RGBA_ASTC_6x5_KHR;if(i===rf)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_6x6_KHR:s.COMPRESSED_RGBA_ASTC_6x6_KHR;if(i===sf)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x5_KHR:s.COMPRESSED_RGBA_ASTC_8x5_KHR;if(i===af)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x6_KHR:s.COMPRESSED_RGBA_ASTC_8x6_KHR;if(i===of)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x8_KHR:s.COMPRESSED_RGBA_ASTC_8x8_KHR;if(i===lf)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x5_KHR:s.COMPRESSED_RGBA_ASTC_10x5_KHR;if(i===cf)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x6_KHR:s.COMPRESSED_RGBA_ASTC_10x6_KHR;if(i===uf)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x8_KHR:s.COMPRESSED_RGBA_ASTC_10x8_KHR;if(i===ff)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x10_KHR:s.COMPRESSED_RGBA_ASTC_10x10_KHR;if(i===df)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_12x10_KHR:s.COMPRESSED_RGBA_ASTC_12x10_KHR;if(i===hf)return a===kt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_12x12_KHR:s.COMPRESSED_RGBA_ASTC_12x12_KHR}else return null;if(i===pf||i===mf||i===vf)if(s=e.get("EXT_texture_compression_bptc"),s!==null){if(i===pf)return a===kt?s.COMPRESSED_SRGB_ALPHA_BPTC_UNORM_EXT:s.COMPRESSED_RGBA_BPTC_UNORM_EXT;if(i===mf)return s.COMPRESSED_RGB_BPTC_SIGNED_FLOAT_EXT;if(i===vf)return s.COMPRESSED_RGB_BPTC_UNSIGNED_FLOAT_EXT}else return null;if(i===_f||i===gf||i===Kl||i===xf)if(s=e.get("EXT_texture_compression_rgtc"),s!==null){if(i===_f)return s.COMPRESSED_RED_RGTC1_EXT;if(i===gf)return s.COMPRESSED_SIGNED_RED_RGTC1_EXT;if(i===Kl)return s.COMPRESSED_RED_GREEN_RGTC2_EXT;if(i===xf)return s.COMPRESSED_SIGNED_RED_GREEN_RGTC2_EXT}else return null;return i===wa?n.UNSIGNED_INT_24_8:n[i]!==void 0?n[i]:null}return{convert:t}}const s2=`
void main() {

	gl_Position = vec4( position, 1.0 );

}`,a2=`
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

}`;class o2{constructor(){this.texture=null,this.mesh=null,this.depthNear=0,this.depthFar=0}init(e,t){if(this.texture===null){const i=new uv(e.texture);(e.depthNear!==t.depthNear||e.depthFar!==t.depthFar)&&(this.depthNear=e.depthNear,this.depthFar=e.depthFar),this.texture=i}}getMesh(e){if(this.texture!==null&&this.mesh===null){const t=e.cameras[0].viewport,i=new Hi({vertexShader:s2,fragmentShader:a2,uniforms:{depthColor:{value:this.texture},depthWidth:{value:t.z},depthHeight:{value:t.w}}});this.mesh=new Cn(new ts(20,20),i)}return this.mesh}reset(){this.texture=null,this.mesh=null}getDepthTexture(){return this.texture}}class l2 extends Bs{constructor(e,t){super();const i=this;let r=null,s=1,a=null,o="local-floor",l=1,c=null,f=null,d=null,h=null,p=null,v=null;const x=typeof XRWebGLBinding<"u",m=new o2,_={},y=t.getContextAttributes();let w=null,S=null;const A=[],T=[],g=new Ye;let E=null,z=null;const C=new fi;C.viewport=new tn;const L=new fi;L.viewport=new tn;const k=[C,L],U=new vy;let F=null,O=null;this.cameraAutoUpdate=!0,this.enabled=!1,this.isPresenting=!1,this.getController=function(B){let le=A[B];return le===void 0&&(le=new Wc,A[B]=le),le.getTargetRaySpace()},this.getControllerGrip=function(B){let le=A[B];return le===void 0&&(le=new Wc,A[B]=le),le.getGripSpace()},this.getHand=function(B){let le=A[B];return le===void 0&&(le=new Wc,A[B]=le),le.getHandSpace()};function K(B){const le=T.indexOf(B.inputSource);if(le===-1)return;const he=A[le];he!==void 0&&(he.update(B.inputSource,B.frame,c||a),he.dispatchEvent({type:B.type,data:B.inputSource}))}function W(){r.removeEventListener("select",K),r.removeEventListener("selectstart",K),r.removeEventListener("selectend",K),r.removeEventListener("squeeze",K),r.removeEventListener("squeezestart",K),r.removeEventListener("squeezeend",K),r.removeEventListener("end",W),r.removeEventListener("inputsourceschange",oe);for(let B=0;B<A.length;B++){const le=T[B];le!==null&&(T[B]=null,A[B].disconnect(le))}F=null,O=null,m.reset();for(const B in _)delete _[B];if(e.setRenderTarget(w),p=null,h=null,d=null,r=null,S=null,Se.stop(),i.isPresenting=!1,e.setPixelRatio(E),e.setSize(g.width,g.height,!1),z!==null){const B=z.camera;B.fov=z.fov,B.zoom=z.zoom,B.updateProjectionMatrix(),z=null}i.dispatchEvent({type:"sessionend"})}this.setFramebufferScaleFactor=function(B){s=B,i.isPresenting===!0&&vt("WebXRManager: Cannot change framebuffer scale while presenting.")},this.setReferenceSpaceType=function(B){o=B,i.isPresenting===!0&&vt("WebXRManager: Cannot change reference space type while presenting.")},this.getReferenceSpace=function(){return c||a},this.setReferenceSpace=function(B){c=B},this.getBaseLayer=function(){return h!==null?h:p},this.getBinding=function(){return d===null&&x&&(d=new XRWebGLBinding(r,t)),d},this.getFrame=function(){return v},this.getSession=function(){return r},this.setSession=async function(B){if(r=B,r!==null){if(w=e.getRenderTarget(),r.addEventListener("select",K),r.addEventListener("selectstart",K),r.addEventListener("selectend",K),r.addEventListener("squeeze",K),r.addEventListener("squeezestart",K),r.addEventListener("squeezeend",K),r.addEventListener("end",W),r.addEventListener("inputsourceschange",oe),y.xrCompatible!==!0&&await t.makeXRCompatible(),E=e.getPixelRatio(),e.getSize(g),x&&"createProjectionLayer"in XRWebGLBinding.prototype){let he=null,Me=null,H=null;y.depth&&(H=y.stencil?t.DEPTH24_STENCIL8:t.DEPTH_COMPONENT24,he=y.stencil?wr:Or,Me=y.stencil?wa:fr);const ee={colorFormat:t.RGBA8,depthFormat:H,scaleFactor:s};d=this.getBinding(),h=d.createProjectionLayer(ee),r.updateRenderState({layers:[h]}),e.setPixelRatio(1),e.setSize(h.textureWidth,h.textureHeight,!1),S=new rr(h.textureWidth,h.textureHeight,{format:tr,type:hi,depthTexture:new Ea(h.textureWidth,h.textureHeight,Me,void 0,void 0,void 0,void 0,void 0,void 0,he),stencilBuffer:y.stencil,colorSpace:e.outputColorSpace,samples:y.antialias?4:0,resolveDepthBuffer:h.ignoreDepthValues===!1,resolveStencilBuffer:h.ignoreDepthValues===!1,storeMultisampledDepthBuffer:h.ignoreDepthValues===!1,storeMultisampledStencilBuffer:h.ignoreDepthValues===!1})}else{const he={antialias:y.antialias,alpha:!0,depth:y.depth,stencil:y.stencil,framebufferScaleFactor:s};p=new XRWebGLLayer(r,t,he),r.updateRenderState({baseLayer:p}),e.setPixelRatio(1),e.setSize(p.framebufferWidth,p.framebufferHeight,!1),S=new rr(p.framebufferWidth,p.framebufferHeight,{format:tr,type:hi,colorSpace:e.outputColorSpace,stencilBuffer:y.stencil,resolveDepthBuffer:p.ignoreDepthValues===!1,resolveStencilBuffer:p.ignoreDepthValues===!1,storeMultisampledDepthBuffer:p.ignoreDepthValues===!1,storeMultisampledStencilBuffer:p.ignoreDepthValues===!1})}S.isXRRenderTarget=!0,this.setFoveation(l),c=null,a=await r.requestReferenceSpace(o),Se.setContext(r),Se.start(),i.isPresenting=!0,i.dispatchEvent({type:"sessionstart"})}},this.getEnvironmentBlendMode=function(){if(r!==null)return r.environmentBlendMode},this.getDepthTexture=function(){return m.getDepthTexture()};function oe(B){for(let le=0;le<B.removed.length;le++){const he=B.removed[le],Me=T.indexOf(he);Me>=0&&(T[Me]=null,A[Me].disconnect(he))}for(let le=0;le<B.added.length;le++){const he=B.added[le];let Me=T.indexOf(he);if(Me===-1){for(let ee=0;ee<A.length;ee++)if(ee>=T.length){T.push(he),Me=ee;break}else if(T[ee]===null){T[ee]=he,Me=ee;break}if(Me===-1)break}const H=A[Me];H&&H.connect(he)}}function $(B,le){le===null?B.matrixWorld.copy(B.matrix):B.matrixWorld.multiplyMatrices(le.matrixWorld,B.matrix),B.matrixWorldInverse.copy(B.matrixWorld).invert()}this.updateCamera=function(B){if(r===null)return;let le=B.near,he=B.far;m.texture!==null&&(m.depthNear>0&&(le=m.depthNear),m.depthFar>0&&(he=m.depthFar)),U.near=L.near=C.near=le,U.far=L.far=C.far=he,(F!==U.near||O!==U.far)&&(r.updateRenderState({depthNear:U.near,depthFar:U.far}),F=U.near,O=U.far),U.layers.mask=B.layers.mask|6,C.layers.mask=U.layers.mask&-5,L.layers.mask=U.layers.mask&-3;const Me=B.parent,H=U.cameras;$(U,Me);for(let ee=0;ee<H.length;ee++)$(H[ee],Me);U.projectionMatrix.copy(C.projectionMatrix),U.projectionMatrixInverse.copy(C.projectionMatrixInverse),z===null&&B.isPerspectiveCamera&&(z={camera:B,fov:B.fov,zoom:B.zoom}),re(B,U,Me)};function re(B,le,he){he===null?B.matrix.copy(le.matrixWorld):(B.matrix.copy(he.matrixWorld),B.matrix.invert(),B.matrix.multiply(le.matrixWorld)),B.matrix.decompose(B.position,B.quaternion,B.scale),B.updateMatrixWorld(!0),B.projectionMatrix.copy(le.projectionMatrix),B.projectionMatrixInverse.copy(le.projectionMatrixInverse),B.isPerspectiveCamera&&(B.fov=nc*2*Math.atan(1/B.projectionMatrix.elements[5]),B.zoom=1)}this.getCamera=function(){return U},this.getFoveation=function(){if(!(h===null&&p===null))return l},this.setFoveation=function(B){l=B,h!==null&&(h.fixedFoveation=B),p!==null&&p.fixedFoveation!==void 0&&(p.fixedFoveation=B)},this.hasDepthSensing=function(){return m.texture!==null},this.getDepthSensingMesh=function(){return m.getMesh(U)},this.getCameraTexture=function(B){return _[B]};let ve=null;function Ie(B,le){if(f=le.getViewerPose(c||a),v=le,f!==null){const he=f.views;p!==null&&(e.setRenderTargetFramebuffer(S,p.framebuffer),e.setRenderTarget(S));let Me=!1;he.length!==U.cameras.length&&(U.cameras.length=0,Me=!0);for(let ne=0;ne<he.length;ne++){const q=he[ne];let Q=null;if(p!==null)Q=p.getViewport(q);else{const N=d.getViewSubImage(h,q);Q=N.viewport,ne===0&&(e.setRenderTargetTextures(S,N.colorTexture,N.depthStencilTexture),e.setRenderTarget(S))}let b=k[ne];b===void 0&&(b=new fi,b.layers.enable(ne),b.viewport=new tn,k[ne]=b),b.matrix.fromArray(q.transform.matrix),b.matrix.decompose(b.position,b.quaternion,b.scale),b.projectionMatrix.fromArray(q.projectionMatrix),b.projectionMatrixInverse.copy(b.projectionMatrix).invert(),b.viewport.set(Q.x,Q.y,Q.width,Q.height),ne===0&&(U.matrix.copy(b.matrix),U.matrix.decompose(U.position,U.quaternion,U.scale)),Me===!0&&U.cameras.push(b)}const H=r.enabledFeatures;if(H&&H.includes("depth-sensing")&&r.depthUsage=="gpu-optimized"&&x){d=i.getBinding();const ne=d.getDepthInformation(he[0]);ne&&ne.isValid&&ne.texture&&m.init(ne,r.renderState)}if(H&&H.includes("camera-access")&&x){e.state.unbindTexture(),d=i.getBinding();for(let ne=0;ne<he.length;ne++){const q=he[ne].camera;if(q){let Q=_[q];Q||(Q=new uv,_[q]=Q);const b=d.getCameraImage(q);Q.sourceTexture=b}}}}for(let he=0;he<A.length;he++){const Me=T[he],H=A[he];Me!==null&&H!==void 0&&H.update(Me,le,c||a)}ve&&ve(B,le),le.detectedPlanes&&i.dispatchEvent({type:"planesdetected",data:le}),v=null}const Se=new bv;Se.setAnimationLoop(Ie),this.setAnimationLoop=function(B){ve=B},this.dispose=function(){}}}const c2=new zt,Dv=new gt;Dv.set(-1,0,0,0,1,0,0,0,1);function u2(n,e){function t(m,_){m.matrixAutoUpdate===!0&&m.updateMatrix(),_.value.copy(m.matrix)}function i(m,_){_.color.getRGB(m.fogColor.value,xv(n)),_.isFog?(m.fogNear.value=_.near,m.fogFar.value=_.far):_.isFogExp2&&(m.fogDensity.value=_.density)}function r(m,_,y,w,S){_.isNodeMaterial?_.uniformsNeedUpdate=!1:_.isMeshBasicMaterial?s(m,_):_.isMeshLambertMaterial?(s(m,_),_.envMap&&(m.envMapIntensity.value=_.envMapIntensity)):_.isMeshToonMaterial?(s(m,_),d(m,_)):_.isMeshPhongMaterial?(s(m,_),f(m,_),_.envMap&&(m.envMapIntensity.value=_.envMapIntensity)):_.isMeshStandardMaterial?(s(m,_),h(m,_),_.isMeshPhysicalMaterial&&p(m,_,S)):_.isMeshMatcapMaterial?(s(m,_),v(m,_)):_.isMeshDepthMaterial?s(m,_):_.isMeshDistanceMaterial?(s(m,_),x(m,_)):_.isMeshNormalMaterial?s(m,_):_.isLineBasicMaterial?(a(m,_),_.isLineDashedMaterial&&o(m,_)):_.isPointsMaterial?l(m,_,y,w):_.isSpriteMaterial?c(m,_):_.isShadowMaterial?(m.color.value.copy(_.color),m.opacity.value=_.opacity):_.isShaderMaterial&&(_.uniformsNeedUpdate=!1)}function s(m,_){m.opacity.value=_.opacity,_.color&&m.diffuse.value.copy(_.color),_.emissive&&m.emissive.value.copy(_.emissive).multiplyScalar(_.emissiveIntensity),_.map&&(m.map.value=_.map,t(_.map,m.mapTransform)),_.alphaMap&&(m.alphaMap.value=_.alphaMap,t(_.alphaMap,m.alphaMapTransform)),_.bumpMap&&(m.bumpMap.value=_.bumpMap,t(_.bumpMap,m.bumpMapTransform),m.bumpScale.value=_.bumpScale,_.side===Kn&&(m.bumpScale.value*=-1)),_.normalMap&&(m.normalMap.value=_.normalMap,t(_.normalMap,m.normalMapTransform),m.normalScale.value.copy(_.normalScale),_.side===Kn&&m.normalScale.value.negate()),_.displacementMap&&(m.displacementMap.value=_.displacementMap,t(_.displacementMap,m.displacementMapTransform),m.displacementScale.value=_.displacementScale,m.displacementBias.value=_.displacementBias),_.emissiveMap&&(m.emissiveMap.value=_.emissiveMap,t(_.emissiveMap,m.emissiveMapTransform)),_.specularMap&&(m.specularMap.value=_.specularMap,t(_.specularMap,m.specularMapTransform)),_.alphaTest>0&&(m.alphaTest.value=_.alphaTest);const y=e.get(_),w=y.envMap,S=y.envMapRotation;w&&(m.envMap.value=w,m.envMapRotation.value.setFromMatrix4(c2.makeRotationFromEuler(S)).transpose(),w.isCubeTexture&&w.isRenderTargetTexture===!1&&m.envMapRotation.value.premultiply(Dv),m.reflectivity.value=_.reflectivity,m.ior.value=_.ior,m.refractionRatio.value=_.refractionRatio),_.lightMap&&(m.lightMap.value=_.lightMap,m.lightMapIntensity.value=_.lightMapIntensity,t(_.lightMap,m.lightMapTransform)),_.aoMap&&(m.aoMap.value=_.aoMap,m.aoMapIntensity.value=_.aoMapIntensity,t(_.aoMap,m.aoMapTransform))}function a(m,_){m.diffuse.value.copy(_.color),m.opacity.value=_.opacity,_.map&&(m.map.value=_.map,t(_.map,m.mapTransform))}function o(m,_){m.dashSize.value=_.dashSize,m.totalSize.value=_.dashSize+_.gapSize,m.scale.value=_.scale}function l(m,_,y,w){m.diffuse.value.copy(_.color),m.opacity.value=_.opacity,m.size.value=_.size*y,m.scale.value=w*.5,_.map&&(m.map.value=_.map,t(_.map,m.uvTransform)),_.alphaMap&&(m.alphaMap.value=_.alphaMap,t(_.alphaMap,m.alphaMapTransform)),_.alphaTest>0&&(m.alphaTest.value=_.alphaTest)}function c(m,_){m.diffuse.value.copy(_.color),m.opacity.value=_.opacity,m.rotation.value=_.rotation,_.map&&(m.map.value=_.map,t(_.map,m.mapTransform)),_.alphaMap&&(m.alphaMap.value=_.alphaMap,t(_.alphaMap,m.alphaMapTransform)),_.alphaTest>0&&(m.alphaTest.value=_.alphaTest)}function f(m,_){m.specular.value.copy(_.specular),m.shininess.value=Math.max(_.shininess,1e-4)}function d(m,_){_.gradientMap&&(m.gradientMap.value=_.gradientMap)}function h(m,_){m.metalness.value=_.metalness,_.metalnessMap&&(m.metalnessMap.value=_.metalnessMap,t(_.metalnessMap,m.metalnessMapTransform)),m.roughness.value=_.roughness,_.roughnessMap&&(m.roughnessMap.value=_.roughnessMap,t(_.roughnessMap,m.roughnessMapTransform)),_.envMap&&(m.envMapIntensity.value=_.envMapIntensity)}function p(m,_,y){m.ior.value=_.ior,_.diffuseRoughness>0&&(m.diffuseRoughness.value=_.diffuseRoughness,_.diffuseRoughnessMap&&(m.diffuseRoughnessMap.value=_.diffuseRoughnessMap,t(_.diffuseRoughnessMap,m.diffuseRoughnessMapTransform))),_.sheen>0&&(m.sheenColor.value.copy(_.sheenColor).multiplyScalar(_.sheen),m.sheenRoughness.value=_.sheenRoughness,_.sheenColorMap&&(m.sheenColorMap.value=_.sheenColorMap,t(_.sheenColorMap,m.sheenColorMapTransform)),_.sheenRoughnessMap&&(m.sheenRoughnessMap.value=_.sheenRoughnessMap,t(_.sheenRoughnessMap,m.sheenRoughnessMapTransform))),_.clearcoat>0&&(m.clearcoat.value=_.clearcoat,m.clearcoatRoughness.value=_.clearcoatRoughness,_.clearcoatMap&&(m.clearcoatMap.value=_.clearcoatMap,t(_.clearcoatMap,m.clearcoatMapTransform)),_.clearcoatRoughnessMap&&(m.clearcoatRoughnessMap.value=_.clearcoatRoughnessMap,t(_.clearcoatRoughnessMap,m.clearcoatRoughnessMapTransform)),_.clearcoatNormalMap&&(m.clearcoatNormalMap.value=_.clearcoatNormalMap,t(_.clearcoatNormalMap,m.clearcoatNormalMapTransform),m.clearcoatNormalScale.value.copy(_.clearcoatNormalScale),_.side===Kn&&m.clearcoatNormalScale.value.negate())),_.dispersion>0&&(m.dispersion.value=_.dispersion),_.retroreflectivity>0&&(m.retroreflectivity.value=_.retroreflectivity),_.iridescence>0&&(m.iridescence.value=_.iridescence,m.iridescenceIOR.value=_.iridescenceIOR,m.iridescenceThicknessMinimum.value=_.iridescenceThicknessMinimum,m.iridescenceThicknessMaximum.value=_.iridescenceThicknessMaximum,_.iridescenceMap&&(m.iridescenceMap.value=_.iridescenceMap,t(_.iridescenceMap,m.iridescenceMapTransform)),_.iridescenceThicknessMap&&(m.iridescenceThicknessMap.value=_.iridescenceThicknessMap,t(_.iridescenceThicknessMap,m.iridescenceThicknessMapTransform))),_.transmission>0&&(m.transmission.value=_.transmission,m.transmissionSamplerMap.value=y.texture,m.transmissionSamplerSize.value.set(y.width,y.height),_.transmissionMap&&(m.transmissionMap.value=_.transmissionMap,t(_.transmissionMap,m.transmissionMapTransform)),m.thickness.value=_.thickness,_.thicknessMap&&(m.thicknessMap.value=_.thicknessMap,t(_.thicknessMap,m.thicknessMapTransform)),m.attenuationDistance.value=_.attenuationDistance,m.attenuationColor.value.copy(_.attenuationColor)),_.anisotropy>0&&(m.anisotropyVector.value.set(_.anisotropy*Math.cos(_.anisotropyRotation),_.anisotropy*Math.sin(_.anisotropyRotation)),_.anisotropyMap&&(m.anisotropyMap.value=_.anisotropyMap,t(_.anisotropyMap,m.anisotropyMapTransform))),m.specularIntensity.value=_.specularIntensity,m.specularColor.value.copy(_.specularColor),_.specularColorMap&&(m.specularColorMap.value=_.specularColorMap,t(_.specularColorMap,m.specularColorMapTransform)),_.specularIntensityMap&&(m.specularIntensityMap.value=_.specularIntensityMap,t(_.specularIntensityMap,m.specularIntensityMapTransform))}function v(m,_){_.matcap&&(m.matcap.value=_.matcap)}function x(m,_){const y=e.get(_).light;m.referencePosition.value.setFromMatrixPosition(y.matrixWorld),m.nearDistance.value=y.shadow.camera.near,m.farDistance.value=y.shadow.camera.far}return{refreshFogUniforms:i,refreshMaterialUniforms:r}}function f2(n,e,t,i){let r={},s={};function a(y,w){const S=w.program;i.uniformBlockBinding(y,S,r[y.id])}function o(y,w){let S=r[y.id];S===void 0&&(v(y),S=l(y),r[y.id]=S,y.addEventListener("dispose",m));const A=w.program;i.updateUBOMapping(y,A);const T=e.render.frame;s[y.id]!==T&&(c(y),s[y.id]=T)}function l(y){const w=n.createBuffer(),S=y.__size,A=y.usage;return n.bindBuffer(n.UNIFORM_BUFFER,w),n.bufferData(n.UNIFORM_BUFFER,S,A),n.bindBuffer(n.UNIFORM_BUFFER,null),w}function c(y){const w=r[y.id],S=y.uniforms,A=y.__cache;n.bindBuffer(n.UNIFORM_BUFFER,w);for(let T=0,g=S.length;T<g;T++){const E=S[T];if(Array.isArray(E))for(let z=0,C=E.length;z<C;z++)f(E[z],T,z,A);else f(E,T,0,A)}n.bindBuffer(n.UNIFORM_BUFFER,null)}function f(y,w,S,A){if(h(y,w,S,A)===!0){const T=y.__offset,g=y.value;if(Array.isArray(g)){let E=0;for(let z=0;z<g.length;z++){const C=g[z],L=x(C,!0);d(C,y.__data,E),E+=L.storage/Float32Array.BYTES_PER_ELEMENT}}else d(g,y.__data,0);n.bufferSubData(n.UNIFORM_BUFFER,T,y.__data)}}function d(y,w,S){typeof y=="number"||typeof y=="boolean"?w[S]=y:y.isMatrix3?(w[S]=y.elements[0],w[S+1]=y.elements[1],w[S+2]=y.elements[2],w[S+3]=0,w[S+4]=y.elements[3],w[S+5]=y.elements[4],w[S+6]=y.elements[5],w[S+7]=0,w[S+8]=y.elements[6],w[S+9]=y.elements[7],w[S+10]=y.elements[8],w[S+11]=0):ArrayBuffer.isView(y)?w.set(y.subarray(0,w.length-S),S):y.toArray(w,S)}function h(y,w,S,A){const T=y.value,g=w+"_"+S;if(Array.isArray(T)){A[g]===void 0&&(A[g]=[]);const E=A[g];let z=!1;for(let C=0;C<T.length;C++)p(T[C],E,C)===!0&&(z=!0);return z}return p(T,A,g)}function p(y,w,S){if(w[S]===void 0)return typeof y=="number"||typeof y=="boolean"?w[S]=y:ArrayBuffer.isView(y)?w[S]=y.slice():w[S]=y.clone(),!0;{const A=w[S];if(typeof y=="number"||typeof y=="boolean"){if(A!==y)return w[S]=y,!0}else{if(ArrayBuffer.isView(y))return!0;if(A.equals(y)===!1)return A.copy(y),!0}}return!1}function v(y){const w=y.uniforms;let S=0;const A=16;for(let g=0,E=w.length;g<E;g++){const z=Array.isArray(w[g])?w[g]:[w[g]];for(let C=0,L=z.length;C<L;C++){const k=z[C],U=Array.isArray(k.value)?k.value:[k.value],F=Array.isArray(w[g])||Array.isArray(k.value);let O=S;for(let W=0,oe=U.length;W<oe;W++){const $=U[W],re=x($,F),ve=S%A,Ie=ve%re.boundary,Se=ve+Ie;S+=Ie,Se!==0&&A-Se<re.storage&&(S+=A-Se),W===0&&(O=S),S+=re.storage}const K=k.type==="int"?Int32Array:k.type==="uint"?Uint32Array:Float32Array;k.__data=new K((S-O)/Float32Array.BYTES_PER_ELEMENT),k.__offset=O}}const T=S%A;return T>0&&(S+=A-T),y.__size=S,y.__cache={},this}function x(y,w){const S={boundary:0,storage:0};return typeof y=="number"||typeof y=="boolean"?(S.boundary=4,S.storage=4):y.isVector2?(S.boundary=8,S.storage=8):y.isVector3||y.isColor?(S.boundary=16,S.storage=12):y.isVector4?(S.boundary=16,S.storage=16):y.isMatrix3?(S.boundary=16,S.storage=48):y.isMatrix4?(S.boundary=16,S.storage=64):y.isTexture?vt("WebGLRenderer: Texture samplers can not be part of an uniforms group."):ArrayBuffer.isView(y)?(S.boundary=16,S.storage=y.byteLength):vt("WebGLRenderer: Unsupported uniform value type.",y),w===!0&&(S.boundary=16,S.storage=Math.ceil(S.storage/16)*16),S}function m(y){const w=y.target;w.removeEventListener("dispose",m),n.deleteBuffer(r[w.id]),delete r[w.id],delete s[w.id]}function _(){for(const y in r)n.deleteBuffer(r[y]);r={},s={}}return{bind:a,update:o,dispose:_}}const d2=new Uint16Array([12469,15057,12620,14925,13266,14620,13807,14376,14323,13990,14545,13625,14713,13328,14840,12882,14931,12528,14996,12233,15039,11829,15066,11525,15080,11295,15085,10976,15082,10705,15073,10495,13880,14564,13898,14542,13977,14430,14158,14124,14393,13732,14556,13410,14702,12996,14814,12596,14891,12291,14937,11834,14957,11489,14958,11194,14943,10803,14921,10506,14893,10278,14858,9960,14484,14039,14487,14025,14499,13941,14524,13740,14574,13468,14654,13106,14743,12678,14818,12344,14867,11893,14889,11509,14893,11180,14881,10751,14852,10428,14812,10128,14765,9754,14712,9466,14764,13480,14764,13475,14766,13440,14766,13347,14769,13070,14786,12713,14816,12387,14844,11957,14860,11549,14868,11215,14855,10751,14825,10403,14782,10044,14729,9651,14666,9352,14599,9029,14967,12835,14966,12831,14963,12804,14954,12723,14936,12564,14917,12347,14900,11958,14886,11569,14878,11247,14859,10765,14828,10401,14784,10011,14727,9600,14660,9289,14586,8893,14508,8533,15111,12234,15110,12234,15104,12216,15092,12156,15067,12010,15028,11776,14981,11500,14942,11205,14902,10752,14861,10393,14812,9991,14752,9570,14682,9252,14603,8808,14519,8445,14431,8145,15209,11449,15208,11451,15202,11451,15190,11438,15163,11384,15117,11274,15055,10979,14994,10648,14932,10343,14871,9936,14803,9532,14729,9218,14645,8742,14556,8381,14461,8020,14365,7603,15273,10603,15272,10607,15267,10619,15256,10631,15231,10614,15182,10535,15118,10389,15042,10167,14963,9787,14883,9447,14800,9115,14710,8665,14615,8318,14514,7911,14411,7507,14279,7198,15314,9675,15313,9683,15309,9712,15298,9759,15277,9797,15229,9773,15166,9668,15084,9487,14995,9274,14898,8910,14800,8539,14697,8234,14590,7790,14479,7409,14367,7067,14178,6621,15337,8619,15337,8631,15333,8677,15325,8769,15305,8871,15264,8940,15202,8909,15119,8775,15022,8565,14916,8328,14804,8009,14688,7614,14569,7287,14448,6888,14321,6483,14088,6171,15350,7402,15350,7419,15347,7480,15340,7613,15322,7804,15287,7973,15229,8057,15148,8012,15046,7846,14933,7611,14810,7357,14682,7069,14552,6656,14421,6316,14251,5948,14007,5528,15356,5942,15356,5977,15353,6119,15348,6294,15332,6551,15302,6824,15249,7044,15171,7122,15070,7050,14949,6861,14818,6611,14679,6349,14538,6067,14398,5651,14189,5311,13935,4958,15359,4123,15359,4153,15356,4296,15353,4646,15338,5160,15311,5508,15263,5829,15188,6042,15088,6094,14966,6001,14826,5796,14678,5543,14527,5287,14377,4985,14133,4586,13869,4257,15360,1563,15360,1642,15358,2076,15354,2636,15341,3350,15317,4019,15273,4429,15203,4732,15105,4911,14981,4932,14836,4818,14679,4621,14517,4386,14359,4156,14083,3795,13808,3437,15360,122,15360,137,15358,285,15355,636,15344,1274,15322,2177,15281,2765,15215,3223,15120,3451,14995,3569,14846,3567,14681,3466,14511,3305,14344,3121,14037,2800,13753,2467,15360,0,15360,1,15359,21,15355,89,15346,253,15325,479,15287,796,15225,1148,15133,1492,15008,1749,14856,1882,14685,1886,14506,1783,14324,1608,13996,1398,13702,1183]);let Ji=null;function h2(){return Ji===null&&(Ji=new sv(d2,16,16,Us,dr),Ji.name="DFG_LUT",Ji.minFilter=ii,Ji.magFilter=ii,Ji.wrapS=Tr,Ji.wrapT=Tr,Ji.generateMipmaps=!1,Ji.needsUpdate=!0),Ji}class p2{constructor(e={}){const{canvas:t=J1(),context:i=null,depth:r=!0,stencil:s=!1,alpha:a=!1,antialias:o=!1,premultipliedAlpha:l=!0,preserveDrawingBuffer:c=!1,powerPreference:f="default",failIfMajorPerformanceCaveat:d=!1,reversedDepthBuffer:h=!1,outputBufferType:p=hi}=e;this.isWebGLRenderer=!0;let v;if(i!==null){if(typeof WebGLRenderingContext<"u"&&i instanceof WebGLRenderingContext)throw new Error("THREE.WebGLRenderer: WebGL 1 is not supported since r163.");v=i.getContextAttributes().alpha}else v=a;const x=p,m=new Set([cd,ld,od]),_=new Set([hi,fr,bo,wa,rd,sd]),y=new Uint32Array(4),w=new Int32Array(4),S={textures:[],min:[],max:[],resolution:[],intensity:[]};let A=null,T=null;const g=[],E=[];let z=null;this.domElement=t,this.debug={checkShaderErrors:!0,diagnostics:{keywords:!1},onShaderError:null},this.autoClear=!0,this.autoClearColor=!0,this.autoClearDepth=!0,this.autoClearStencil=!0,this.sortObjects=!0,this.clippingPlanes=[],this.localClippingEnabled=!1,this.toneMapping=Lr,this.toneMappingExposure=1,this.transmissionResolutionScale=1;const C=this;let L=!1,k=null,U=null,F=null,O=null;this._outputColorSpace=ui;let K=0,W=0,oe=null,$=-1,re=null;const ve=new tn,Ie=new tn;let Se=null;const B=new wt(0);let le=0,he=t.width,Me=t.height,H=1,ee=null,X=null;const ne=new tn(0,0,he,Me),q=new tn(0,0,he,Me);let Q=!1;const b=new Eo,N=new fd;let ae=!1,Ee=!1;const ye=new zt,Ne=new te,xe=new tn,de={background:null,fog:null,environment:null,overrideMaterial:null,isScene:!0};let ie=!1;function se(){return oe===null?H:1}let I=i;function Ae(P,j){return t.getContext(P,j)}let we,Re,fe,Je,qe,Ke,R,M,V,ce,me,Ue,Oe,Te,ue,Fe,De,G,be,Be,Ve,Le,ze;try{const P={alpha:!0,depth:r,stencil:s,antialias:o,premultipliedAlpha:l,preserveDrawingBuffer:c,powerPreference:f,failIfMajorPerformanceCaveat:d};if("setAttribute"in t&&t.setAttribute("data-engine",`three.js r${jf}`),t.addEventListener("webglcontextlost",yt,!1),t.addEventListener("webglcontextrestored",ut,!1),t.addEventListener("webglcontextcreationerror",je,!1),I===null){const j="webgl2";if(I=Ae(j,P),I===null)throw Ae(j)?new Error("THREE.WebGLRenderer: Error creating WebGL context with your selected attributes."):new Error("THREE.WebGLRenderer: Error creating WebGL context.")}tt()}catch(P){throw t.removeEventListener("webglcontextlost",yt,!1),t.removeEventListener("webglcontextrestored",ut,!1),t.removeEventListener("webglcontextcreationerror",je,!1),Dt("WebGLRenderer: "+P.message),P}function tt(){we=new _w(I),we.init(),Ve=new r2(I,we),Re=new aw(I,we,e,Ve),fe=new n2(I,we),Re.reversedDepthBuffer&&h&&fe.buffers.depth.setReversed(!0),U=I.createFramebuffer(),F=I.createFramebuffer(),O=I.createFramebuffer(),Je=new Mw(I),qe=new HE,Ke=new i2(I,we,fe,qe,Re,Ve,Je),R=new vw(C),M=new gy(I),Le=new rw(I,M),V=new gw(I,M,Je,Le),ce=new Sw(I,V,M,Le,Je),G=new yw(I,Re,Ke),ue=new ow(qe),me=new GE(C,R,we,Re,Le,ue),Ue=new u2(C,qe),Oe=new WE,Te=new KE(we),De=new iw(C,R,fe,ce,v,l),Fe=new t2(C,ce,Re),ze=new f2(I,Je,Re,fe),be=new sw(I,we,Je),Be=new xw(I,we,Je),Je.programs=me.programs,C.capabilities=Re,C.extensions=we,C.properties=qe,C.renderLists=Oe,C.shadowMap=Fe,C.state=fe,C.info=Je}x!==hi&&(z=new ww(x,t.width,t.height,o,r,s));const Ge=new l2(C,I);this.xr=Ge,this.getContext=function(){return I},this.getContextAttributes=function(){return I.getContextAttributes()},this.forceContextLoss=function(){const P=we.get("WEBGL_lose_context");P&&P.loseContext()},this.forceContextRestore=function(){const P=we.get("WEBGL_lose_context");P&&P.restoreContext()},this.getPixelRatio=function(){return H},this.setPixelRatio=function(P){P===void 0||P===H||(H=P,this.setSize(he,Me,!1))},this.getSize=function(P){return P.set(he,Me)},this.setSize=function(P,j,Ce=!0){if(Ge.isPresenting){vt("WebGLRenderer: Can't change size while VR device is presenting.");return}he=P,Me=j,t.width=Math.floor(P*H),t.height=Math.floor(j*H),Ce===!0&&(t.style.width=P+"px",t.style.height=j+"px"),z!==null&&z.setSize(t.width,t.height),this.setViewport(0,0,P,j)},this.getDrawingBufferSize=function(P){return P.set(he*H,Me*H).floor()},this.setDrawingBufferSize=function(P,j,Ce){he=P,Me=j,H=Ce,t.width=Math.floor(P*Ce),t.height=Math.floor(j*Ce),z!==null&&z.setSize(t.width,t.height),this.setViewport(0,0,P,j)},this.setEffects=function(P){if(x===hi){Dt("WebGLRenderer: setEffects() requires outputBufferType set to HalfFloatType or FloatType.");return}if(P){for(let j=0;j<P.length;j++)if(P[j].isOutputPass===!0){vt("WebGLRenderer: OutputPass is not needed in setEffects(). Tone mapping and color space conversion are applied automatically.");break}}z.setEffects(P||[])},this.getCurrentViewport=function(P){return P.copy(ve)},this.getViewport=function(P){return P.copy(ne)},this.setViewport=function(P,j,Ce,pe){P.isVector4?ne.set(P.x,P.y,P.z,P.w):ne.set(P,j,Ce,pe),fe.viewport(ve.copy(ne).multiplyScalar(se()).round())},this.getScissor=function(P){return P.copy(q)},this.setScissor=function(P,j,Ce,pe){P.isVector4?q.set(P.x,P.y,P.z,P.w):q.set(P,j,Ce,pe),fe.scissor(Ie.copy(q).multiplyScalar(se()).round())},this.getScissorTest=function(){return Q},this.setScissorTest=function(P){fe.setScissorTest(Q=P)},this.setOpaqueSort=function(P){ee=P},this.setTransparentSort=function(P){X=P},this.getClearColor=function(P){return P.copy(De.getClearColor())},this.setClearColor=function(){De.setClearColor(...arguments)},this.getClearAlpha=function(){return De.getClearAlpha()},this.setClearAlpha=function(){De.setClearAlpha(...arguments)},this.clear=function(P=!0,j=!0,Ce=!0){let pe=0;if(P){let ge=!1;if(oe!==null){const $e=oe.texture.format;ge=m.has($e)}if(ge){const $e=oe.texture.type,ot=_.has($e),Qe=De.getClearColor(),nt=De.getClearAlpha(),dt=Qe.r,pt=Qe.g,Pt=Qe.b;ot?(y[0]=dt,y[1]=pt,y[2]=Pt,y[3]=nt,I.clearBufferuiv(I.COLOR,0,y)):(w[0]=dt,w[1]=pt,w[2]=Pt,w[3]=nt,I.clearBufferiv(I.COLOR,0,w))}else pe|=I.COLOR_BUFFER_BIT}j&&(pe|=I.DEPTH_BUFFER_BIT,this.state.buffers.depth.setMask(!0)),Ce&&(pe|=I.STENCIL_BUFFER_BIT,this.state.buffers.stencil.setMask(4294967295)),pe!==0&&I.clear(pe)},this.clearColor=function(){this.clear(!0,!1,!1)},this.clearDepth=function(){this.clear(!1,!0,!1)},this.clearStencil=function(){this.clear(!1,!1,!0)},this.setNodesHandler=function(P){P.setRenderer(this),k=P},this.dispose=function(){t.removeEventListener("webglcontextlost",yt,!1),t.removeEventListener("webglcontextrestored",ut,!1),t.removeEventListener("webglcontextcreationerror",je,!1),z!==null&&z.dispose(),De.dispose(),Oe.dispose(),Te.dispose(),Ke.dispose(),qe.dispose(),R.dispose(),ce.dispose(),V.dispose(),Le.dispose(),ze.dispose(),me.dispose(),Ge.dispose(),Ge.removeEventListener("sessionstart",Md),Ge.removeEventListener("sessionend",yd),ds.stop()};function yt(P){P.preventDefault(),tc("WebGLRenderer: Context Lost."),L=!0}function ut(){tc("WebGLRenderer: Context Restored."),L=!1;const P=Je.autoReset,j=Fe.enabled,Ce=Fe.autoUpdate,pe=Fe.needsUpdate,ge=Fe.type;tt(),Je.autoReset=P,Fe.enabled=j,Fe.autoUpdate=Ce,Fe.needsUpdate=pe,Fe.type=ge}function je(P){Dt("WebGLRenderer: A WebGL context could not be created. Reason: ",P.statusMessage)}function St(P){const j=P.target;j.removeEventListener("dispose",St),dn(j)}function dn(P){Pi(P),qe.remove(P)}function Pi(P){const j=qe.get(P).programs;j!==void 0&&(j.forEach(function(Ce){me.releaseProgram(Ce)}),(P.isShaderMaterial||P.isNodeMaterial)&&me.releaseShaderCache(P))}this.renderBufferDirect=function(P,j,Ce,pe,ge,$e){j===null&&(j=de);const ot=ge.isMesh&&ge.matrixWorld.determinantAffine()<0,Qe=kv(P,j,Ce,pe,ge);fe.setMaterial(pe,ot);let nt=Ce.index,dt=1;if(pe.wireframe===!0){if(nt=V.getWireframeAttribute(Ce),nt===void 0)return;dt=2}const pt=Ce.drawRange,Pt=Ce.attributes.position;let ct=pt.start*dt,Et=(pt.start+pt.count)*dt;$e!==null&&(ct=Math.max(ct,$e.start*dt),Et=Math.min(Et,($e.start+$e.count)*dt)),nt!==null?(ct=Math.max(ct,0),Et=Math.min(Et,nt.count)):Pt!=null&&(ct=Math.max(ct,0),Et=Math.min(Et,Pt.count));const on=Et-ct;if(on<0||on===1/0)return;Le.setup(ge,pe,Qe,Ce,nt);let qt,Ht=be;if(nt!==null&&(qt=M.get(nt),Ht=Be,Ht.setIndex(qt)),ge.isMesh)pe.wireframe===!0?(fe.setLineWidth(pe.wireframeLinewidth*se()),Ht.setMode(I.LINES)):Ht.setMode(I.TRIANGLES);else if(ge.isLine){let In=pe.linewidth;In===void 0&&(In=1),fe.setLineWidth(In*se()),ge.isLineSegments?Ht.setMode(I.LINES):ge.isLineLoop?Ht.setMode(I.LINE_LOOP):Ht.setMode(I.LINE_STRIP)}else ge.isPoints?Ht.setMode(I.POINTS):ge.isSprite&&Ht.setMode(I.TRIANGLES);if(ge.isBatchedMesh)if(we.get("WEBGL_multi_draw"))Ht.renderMultiDraw(ge._multiDrawStarts,ge._multiDrawCounts,ge._multiDrawCount);else{const In=ge._multiDrawStarts,lt=ge._multiDrawCounts,Wn=ge._multiDrawCount,Ft=nt?M.get(nt).bytesPerElement:1,hs=qe.get(pe).currentProgram.getUniforms();for(let Nn=0;Nn<Wn;Nn++)hs.setValue(I,"_gl_DrawID",Nn),Ht.render(In[Nn]/Ft,lt[Nn])}else if(ge.isInstancedMesh)Ht.renderInstances(ct,on,ge.count);else if(Ce.isInstancedBufferGeometry){const In=Ce._maxInstanceCount!==void 0?Ce._maxInstanceCount:1/0,lt=Math.min(Ce.instanceCount,In);Ht.renderInstances(ct,on,lt)}else Ht.render(ct,on)};function xd(P,j,Ce,pe){k!==null&&P.isNodeMaterial&&k.setObject(pe,P),ae===!0&&ue.setState(P,Ce,!1),P.transparent===!0&&P.side===ni&&P.forceSinglePass===!1?(P.side=Kn,P.needsUpdate=!0,Ba(P,j,pe),P.side=Ns,P.needsUpdate=!0,Ba(P,j,pe),P.side=ni):Ba(P,j,pe)}this.compile=function(P,j,Ce=null){Ce===null&&(Ce=P),k!==null&&k.renderStart(P,j,Ce),T=Te.get(Ce),T.init(j),E.push(T),Ce.traverseVisible(function(ge){ge.isLight&&ge.layers.test(j.layers)&&(T.pushLight(ge),ge.castShadow&&T.pushShadow(ge))}),P!==Ce&&P.traverseVisible(function(ge){ge.isLight&&ge.layers.test(j.layers)&&(T.pushLight(ge),ge.castShadow&&T.pushShadow(ge))}),T.setupLights(),k!==null&&k.updateLights(T.state.lightsArray),Ee=this.localClippingEnabled,ae=ue.init(this.clippingPlanes,Ee),ae===!0&&ue.setGlobalState(this.clippingPlanes,j),k!==null&&Fe.render(T.state.shadowsArray,Ce,j);const pe=new Set;return P.traverse(function(ge){if(!(ge.isMesh||ge.isPoints||ge.isLine||ge.isSprite))return;const $e=ge.material;if($e)if(Array.isArray($e))for(let ot=0;ot<$e.length;ot++){const Qe=$e[ot];xd(Qe,Ce,j,ge),pe.add(Qe)}else xd($e,Ce,j,ge),pe.add($e)}),T=E.pop(),k!==null&&k.renderEnd(),pe},this.compileAsync=function(P,j,Ce=null){const pe=this.compile(P,j,Ce);return new Promise(ge=>{function $e(){if(pe.forEach(function(ot){const nt=qe.get(ot).currentProgram;(nt===void 0||nt.isReady())&&pe.delete(ot)}),pe.size===0){ge(P);return}setTimeout($e,10)}we.get("KHR_parallel_shader_compile")!==null?$e():setTimeout($e,10)})};let Sc=null;function Ov(P){Sc&&Sc(P)}function Md(){ds.stop()}function yd(){ds.start()}const ds=new bv;ds.setAnimationLoop(Ov),typeof self<"u"&&ds.setContext(self),this.setAnimationLoop=function(P){Sc=P,Ge.setAnimationLoop(P),P===null?ds.stop():ds.start()},Ge.addEventListener("sessionstart",Md),Ge.addEventListener("sessionend",yd),this.render=function(P,j){if(j!==void 0&&j.isCamera!==!0){Dt("WebGLRenderer.render: camera is not an instance of THREE.Camera.");return}if(L===!0)return;k!==null&&k.renderStart(P,j);const Ce=Ge.enabled===!0&&Ge.isPresenting===!0,pe=z!==null&&(oe===null||Ce)&&z.begin(C,oe);if(P.matrixWorldAutoUpdate===!0&&P.updateMatrixWorld(),j.parent===null&&j.matrixWorldAutoUpdate===!0&&j.updateMatrixWorld(),Ge.enabled===!0&&Ge.isPresenting===!0&&(z===null||z.isCompositing()===!1)&&(Ge.cameraAutoUpdate===!0&&Ge.updateCamera(j),j=Ge.getCamera()),P.isScene===!0&&P.onBeforeRender(C,P,j,oe),T=Te.get(P,E.length),T.init(j),T.state.textureUnits=Ke.getTextureUnits(),E.push(T),ye.multiplyMatrices(j.projectionMatrix,j.matrixWorldInverse),j.isArrayCamera?N.setFromArrayCamera(j):b.setFromProjectionMatrix(ye,Gi,j.reversedDepth),Ee=this.localClippingEnabled,ae=ue.init(this.clippingPlanes,Ee),A=Oe.get(P,g.length),A.init(),g.push(A),this.info.render.frame++,Ge.enabled===!0&&Ge.isPresenting===!0){const ot=C.xr.getDepthSensingMesh();ot!==null&&bc(ot,j,-1/0,C.sortObjects)}bc(P,j,0,C.sortObjects),A.finish(),k!==null&&k.updateLights(T.state.lightsArray),C.sortObjects===!0&&A.sort(ee,X),ie=Ge.enabled===!1||Ge.isPresenting===!1||Ge.hasDepthSensing()===!1,ie&&De.addToRenderList(A,P),this.info.autoReset===!0&&this.info.reset(),ae===!0&&ue.beginShadows();const ge=T.state.shadowsArray;if(Fe.render(ge,P,j),ae===!0&&ue.endShadows(),(pe&&z.hasRenderPass())===!1){const ot=A.opaque,Qe=A.transmissive;if(T.setupLights(),j.isArrayCamera){const nt=j.cameras;if(Qe.length>0)for(let dt=0,pt=nt.length;dt<pt;dt++){const Pt=nt[dt];bd(ot,Qe,P,Pt)}ie&&De.render(P);for(let dt=0,pt=nt.length;dt<pt;dt++){const Pt=nt[dt];Sd(A,P,Pt,Pt.viewport)}}else Qe.length>0&&bd(ot,Qe,P,j),ie&&De.render(P),Sd(A,P,j)}oe!==null&&W===0&&(Ke.updateMultisampleRenderTarget(oe),Ke.updateRenderTargetMipmap(oe)),pe&&z.end(C),P.isScene===!0&&P.onAfterRender(C,P,j),Le.resetDefaultState(),$=-1,re=null,E.pop(),E.length>0?(T=E[E.length-1],Ke.setTextureUnits(T.state.textureUnits),ae===!0&&ue.setGlobalState(C.clippingPlanes,T.state.camera)):T=null,g.pop(),g.length>0?A=g[g.length-1]:A=null,k!==null&&k.renderEnd()};function bc(P,j,Ce,pe){if(P.visible===!1)return;if(P.layers.test(j.layers)){if(P.isGroup)Ce=P.renderOrder;else if(P.isLOD)P.autoUpdate===!0&&P.update(j);else if(P.isLight)T.pushLight(P),P.castShadow&&T.pushShadow(P);else if(P.isSprite){const ot=j.isArrayCamera?N:b;if(!P.frustumCulled||P.intersectsFrustum(ot)){pe&&xe.setFromMatrixPosition(P.matrixWorld).applyMatrix4(ye);const Qe=ce.update(P),nt=P.material;nt.visible&&A.push(P,Qe,nt,Ce,xe.z,null,j)}}else if(P.isMesh||P.isLine||P.isPoints){const ot=j.isArrayCamera?N:b;if(!P.frustumCulled||P.intersectsFrustum(ot)){const Qe=ce.update(P),nt=P.material;if(pe&&(P.boundingSphere!==void 0?(P.boundingSphere===null&&P.computeBoundingSphere(),xe.copy(P.boundingSphere.center)):(Qe.boundingSphere===null&&Qe.computeBoundingSphere(),xe.copy(Qe.boundingSphere.center)),xe.applyMatrix4(P.matrixWorld).applyMatrix4(ye)),Array.isArray(nt)){const dt=Qe.groups;for(let pt=0,Pt=dt.length;pt<Pt;pt++){const ct=dt[pt],Et=nt[ct.materialIndex];Et&&Et.visible&&A.push(P,Qe,Et,Ce,xe.z,ct,j)}}else nt.visible&&A.push(P,Qe,nt,Ce,xe.z,null,j)}}}const $e=P.children;for(let ot=0,Qe=$e.length;ot<Qe;ot++)bc($e[ot],j,Ce,pe)}function Sd(P,j,Ce,pe){const{opaque:ge,transmissive:$e,transparent:ot}=P;T.setupLightsView(Ce),ae===!0&&ue.setGlobalState(C.clippingPlanes,Ce),pe&&fe.viewport(ve.copy(pe)),ge.length>0&&zo(ge,j,Ce),$e.length>0&&zo($e,j,Ce),ot.length>0&&zo(ot,j,Ce),fe.buffers.depth.setTest(!0),fe.buffers.depth.setMask(!0),fe.buffers.color.setMask(!0),fe.setPolygonOffset(!1)}function bd(P,j,Ce,pe){if((Ce.isScene===!0?Ce.overrideMaterial:null)!==null)return;if(T.state.transmissionRenderTarget[pe.id]===void 0){const ct=we.has("EXT_color_buffer_half_float")||we.has("EXT_color_buffer_float");T.state.transmissionRenderTarget[pe.id]=new rr(1,1,{generateMipmaps:!0,type:ct?dr:hi,minFilter:ba,samples:Math.max(4,Re.samples),stencilBuffer:s,resolveDepthBuffer:!1,resolveStencilBuffer:!1,storeMultisampledDepthBuffer:!1,storeMultisampledStencilBuffer:!1,colorSpace:Lt.workingColorSpace})}const $e=T.state.transmissionRenderTarget[pe.id],ot=pe.viewport||ve;$e.setSize(ot.z*C.transmissionResolutionScale,ot.w*C.transmissionResolutionScale);const Qe=C.getRenderTarget(),nt=C.getActiveCubeFace(),dt=C.getActiveMipmapLevel();C.setRenderTarget($e),C.getClearColor(B),le=C.getClearAlpha(),le<1&&C.setClearColor(16777215,.5),C.clear(),ie&&De.render(Ce);const pt=C.toneMapping;C.toneMapping=Lr;const Pt=pe.viewport;if(pe.viewport!==void 0&&(pe.viewport=void 0),T.setupLightsView(pe),ae===!0&&ue.setGlobalState(C.clippingPlanes,pe),zo(P,Ce,pe),Ke.updateMultisampleRenderTarget($e),Ke.updateRenderTargetMipmap($e),we.has("WEBGL_multisampled_render_to_texture")===!1){let ct=!1;for(let Et=0,on=j.length;Et<on;Et++){const qt=j[Et],{object:Ht,geometry:In,material:lt,group:Wn}=qt;if(lt.side===ni&&Ht.layers.test(pe.layers)){const Ft=lt.side;lt.side=Kn,lt.needsUpdate=!0,wd(Ht,Ce,pe,In,lt,Wn),lt.side=Ft,lt.needsUpdate=!0,ct=!0}}ct===!0&&(Ke.updateMultisampleRenderTarget($e),Ke.updateRenderTargetMipmap($e))}C.setRenderTarget(Qe,nt,dt),C.setClearColor(B,le),Pt!==void 0&&(pe.viewport=Pt),C.toneMapping=pt}function zo(P,j,Ce){const pe=j.isScene===!0?j.overrideMaterial:null;for(let ge=0,$e=P.length;ge<$e;ge++){const ot=P[ge],{object:Qe,geometry:nt,group:dt}=ot;let pt=ot.material;pt.allowOverride===!0&&pe!==null&&(pt=pe),Qe.layers.test(Ce.layers)&&wd(Qe,j,Ce,nt,pt,dt)}}function wd(P,j,Ce,pe,ge,$e){k!==null&&ge.isNodeMaterial&&k.setObject(P,ge),P.onBeforeRender(C,j,Ce,pe,ge,$e),P.modelViewMatrix.multiplyMatrices(Ce.matrixWorldInverse,P.matrixWorld),P.normalMatrix.getNormalMatrix(P.modelViewMatrix),ge.onBeforeRender(C,j,Ce,pe,P,$e),ge.transparent===!0&&ge.side===ni&&ge.forceSinglePass===!1?(ge.side=Kn,ge.needsUpdate=!0,C.renderBufferDirect(Ce,j,pe,ge,P,$e),ge.side=Ns,ge.needsUpdate=!0,C.renderBufferDirect(Ce,j,pe,ge,P,$e),ge.side=ni):C.renderBufferDirect(Ce,j,pe,ge,P,$e),P.onAfterRender(C,j,Ce,pe,ge,$e)}function Ed(P){let j=0;for(const Ce of P)Ce.texture!==null&&j++;return j}function Ba(P,j,Ce){j.isScene!==!0&&(j=de);const pe=qe.get(P),ge=T.state.lights,$e=T.state.shadowsArray,ot=ge.state.version,Qe=me.getParameters(P,ge.state,$e,j,Ce,T.state.lightProbeGridArray),nt=me.getProgramCacheKey(Qe);let dt=pe.programs;pe.environment=P.isMeshStandardMaterial||P.isMeshLambertMaterial||P.isMeshPhongMaterial?j.environment:null,pe.fog=j.fog;const pt=P.isMeshStandardMaterial||P.isMeshLambertMaterial&&!P.envMap||P.isMeshPhongMaterial&&!P.envMap;pe.envMap=R.get(P.envMap||pe.environment,pt),pe.envMapRotation=pe.environment!==null&&P.envMap===null?j.environmentRotation:P.envMapRotation,dt===void 0&&(P.addEventListener("dispose",St),dt=new Map,pe.programs=dt,pe.programVariants=new Map);let Pt=dt.get(nt);if(Pt!==void 0){if(pe.currentProgram===Pt&&pe.lightsStateVersion===ot)return Ad(P,Qe),Pt}else Qe.uniforms=me.getUniforms(P),k!==null&&P.isNodeMaterial&&k.build(P,Ce,Qe),P.onBeforeCompile(Qe,C),Pt=me.acquireProgram(Qe,nt),dt.set(nt,Pt),pe.uniforms=Qe.uniforms;const ct=pe.uniforms;return(!P.isShaderMaterial&&!P.isRawShaderMaterial||P.clipping===!0)&&(ct.clippingPlanes=ue.uniform),Ad(P,Qe),pe.needsLights=Gv(P),pe.lightsStateVersion=ot,pe.needsLights&&(ct.ambientLightColor.value=ge.state.ambient,ct.sunLights.value=ge.state.sun,ct.sunLightShadows.value=ge.state.sunShadow,ct.directionalLights.value=ge.state.directional,ct.directionalLightShadows.value=ge.state.directionalShadow,ct.spotLights.value=ge.state.spot,ct.spotLightShadows.value=ge.state.spotShadow,ct.rectAreaLights.value=ge.state.rectArea,ct.ltc_1.value=ge.state.rectAreaLTC1,ct.ltc_2.value=ge.state.rectAreaLTC2,ct.pointLights.value=ge.state.point,ct.pointLightShadows.value=ge.state.pointShadow,ct.hemisphereLights.value=ge.state.hemi,ct.sunShadowMatrix.value=ge.state.sunShadowMatrix,ct.sunShadowCascade.value=ge.state.sunShadowCascade,ct.directionalShadowMatrix.value=ge.state.directionalShadowMatrix,ct.spotLightMatrix.value=ge.state.spotLightMatrix,ct.spotLightMap.value=ge.state.spotLightMap,ct.pointShadowMatrix.value=ge.state.pointShadowMatrix),pe.numLightProbeGrids=Ed(T.state.lightProbeGridArray),pe.currentProgram=Pt,pe.uniformsList=null,Pt}function zv(P,j,Ce,pe,ge){const $e=qe.get(P),ot=$e.currentProgram.id+","+pe+","+ge;let Qe=$e.programVariants.get(ot);return Qe===void 0?(Qe=Ba(P,j,Ce),$e.programVariants.set(ot,Qe)):($e.currentProgram=Qe,$e.uniformsList=null,$e.outputColorSpace=pe,$e.toneMapping=ge),Qe}function Td(P){if(P.uniformsList===null){const j=P.currentProgram.getUniforms();P.uniformsList=Ul.seqWithValue(j.seq,P.uniforms)}return P.uniformsList}function Ad(P,j){const Ce=qe.get(P);Ce.outputColorSpace=j.outputColorSpace,Ce.batching=j.batching,Ce.batchingColor=j.batchingColor,Ce.instancing=j.instancing,Ce.instancingColor=j.instancingColor,Ce.instancingMorph=j.instancingMorph,Ce.skinning=j.skinning,Ce.morphTargets=j.morphTargets,Ce.morphNormals=j.morphNormals,Ce.morphColors=j.morphColors,Ce.morphTargetsCount=j.morphTargetsCount,Ce.numClippingPlanes=j.numClippingPlanes,Ce.numIntersection=j.numClipIntersection,Ce.vertexAlphas=j.vertexAlphas,Ce.vertexTangents=j.vertexTangents,Ce.toneMapping=j.toneMapping}function kv(P,j,Ce,pe,ge){j.isScene!==!0&&(j=de),Ke.resetTextureUnits();const $e=j.fog,ot=pe.isMeshStandardMaterial||pe.isMeshLambertMaterial||pe.isMeshPhongMaterial?j.environment:null,Qe=oe===null?C.outputColorSpace:oe.isXRRenderTarget===!0?oe.texture.colorSpace:Lt.workingColorSpace,nt=pe.isMeshStandardMaterial||pe.isMeshLambertMaterial&&!pe.envMap||pe.isMeshPhongMaterial&&!pe.envMap,dt=R.get(pe.envMap||ot,nt),pt=pe.vertexColors===!0&&!!Ce.attributes.color&&Ce.attributes.color.itemSize===4,Pt=!!Ce.attributes.tangent&&(!!pe.normalMap||pe.anisotropy>0),ct=!!Ce.morphAttributes.position,Et=!!Ce.morphAttributes.normal,on=!!Ce.morphAttributes.color;let qt=Lr;pe.toneMapped&&(oe===null||oe.isXRRenderTarget===!0)&&(qt=C.toneMapping);const Ht=Ce.morphAttributes.position||Ce.morphAttributes.normal||Ce.morphAttributes.color,In=Ht!==void 0?Ht.length:0,lt=qe.get(pe),Wn=T.state.lights;if(ae===!0&&(Ee===!0||P!==re)){const Jt=P===re&&pe.id===$;ue.setState(pe,P,Jt)}let Ft=!1,hs=!1;pe.version===lt.__version?lt.needsLights&&lt.lightsStateVersion!==Wn.state.version||ge.isBatchedMesh&&lt.batching===!1||!ge.isBatchedMesh&&lt.batching===!0||ge.isBatchedMesh&&lt.batchingColor===!0&&ge._colorsTexture===null||ge.isBatchedMesh&&lt.batchingColor===!1&&ge._colorsTexture!==null||ge.isInstancedMesh&&lt.instancing===!1||!ge.isInstancedMesh&&lt.instancing===!0||ge.isSkinnedMesh&&lt.skinning===!1||!ge.isSkinnedMesh&&lt.skinning===!0||ge.isInstancedMesh&&lt.instancingColor===!0&&ge.instanceColor===null||ge.isInstancedMesh&&lt.instancingColor===!1&&ge.instanceColor!==null||ge.isInstancedMesh&&lt.instancingMorph===!0&&ge.morphTexture===null||ge.isInstancedMesh&&lt.instancingMorph===!1&&ge.morphTexture!==null||lt.envMap!==dt||pe.fog===!0&&lt.fog!==$e||lt.numClippingPlanes!==void 0&&(lt.numClippingPlanes!==ue.numPlanes||lt.numIntersection!==ue.numIntersection)||lt.vertexAlphas!==pt||lt.vertexTangents!==Pt||lt.morphTargets!==ct||lt.morphNormals!==Et||lt.morphColors!==on||lt.morphTargetsCount!==In||lt.numLightProbeGrids!==Ed(T.state.lightProbeGridArray)?Ft=!0:(lt.outputColorSpace!==Qe||lt.toneMapping!==qt)&&(hs=!0):(Ft=!0,lt.__version=pe.version);let Nn=lt.currentProgram;(Ft===!0||hs===!0)&&(Nn=hs===!0?zv(pe,j,ge,Qe,qt):Ba(pe,j,ge),k&&pe.isNodeMaterial&&k.onUpdateProgram(pe,Nn,lt));let ko=!1,Gr=!1,ps=!1;const Nt=Nn.getUniforms(),wn=lt.uniforms;if(fe.useProgram(Nn.program)&&(ko=!0,Gr=!0,ps=!0),pe.id!==$&&($=pe.id,Gr=!0),ko||re!==P){fe.buffers.depth.getReversed()&&P.reversedDepth!==!0&&(P._reversedDepth=!0,P.updateProjectionMatrix()),Nt.setValue(I,"projectionMatrix",P.projectionMatrix),Nt.setValue(I,"viewMatrix",P.matrixWorldInverse);const xn=Nt.map.cameraPosition;xn!==void 0&&xn.setValue(I,Ne.setFromMatrixPosition(P.matrixWorld)),Re.logarithmicDepthBuffer&&Nt.setValue(I,"logDepthBufFC",2/(Math.log(P.far+1)/Math.LN2)),(pe.isMeshPhongMaterial||pe.isMeshToonMaterial||pe.isMeshLambertMaterial||pe.isMeshBasicMaterial||pe.isMeshStandardMaterial||pe.isShaderMaterial)&&Nt.setValue(I,"isOrthographic",P.isOrthographicCamera===!0),re!==P&&(re=P,Gr=!0,ps=!0)}if(lt.needsLights&&(Wn.state.sunShadowMap.length>0&&Nt.setValue(I,"sunShadowMap",Wn.state.sunShadowMap,Ke),Wn.state.directionalShadowMap.length>0&&Nt.setValue(I,"directionalShadowMap",Wn.state.directionalShadowMap,Ke),Wn.state.spotShadowMap.length>0&&Nt.setValue(I,"spotShadowMap",Wn.state.spotShadowMap,Ke),Wn.state.pointShadowMap.length>0&&Nt.setValue(I,"pointShadowMap",Wn.state.pointShadowMap,Ke)),ge.isSkinnedMesh){Nt.setOptional(I,ge,"bindMatrix"),Nt.setOptional(I,ge,"bindMatrixInverse");const Jt=ge.skeleton;Jt&&(Jt.boneTexture===null&&Jt.computeBoneTexture(),Nt.setValue(I,"boneTexture",Jt.boneTexture,Ke))}ge.isBatchedMesh&&(Nt.setOptional(I,ge,"batchingTexture"),Nt.setValue(I,"batchingTexture",ge._matricesTexture,Ke),Nt.setOptional(I,ge,"batchingIdTexture"),Nt.setValue(I,"batchingIdTexture",ge._indirectTexture,Ke),Nt.setOptional(I,ge,"batchingColorTexture"),ge._colorsTexture!==null&&Nt.setValue(I,"batchingColorTexture",ge._colorsTexture,Ke));const Li=Ce.morphAttributes;if((Li.position!==void 0||Li.normal!==void 0||Li.color!==void 0)&&G.update(ge,Ce,Nn),(Gr||lt.receiveShadow!==ge.receiveShadow)&&(lt.receiveShadow=ge.receiveShadow,Nt.setValue(I,"receiveShadow",ge.receiveShadow)),(pe.isMeshStandardMaterial||pe.isMeshLambertMaterial||pe.isMeshPhongMaterial)&&pe.envMap===null&&j.environment!==null&&(wn.envMapIntensity.value=j.environmentIntensity),wn.dfgLUT!==void 0&&(wn.dfgLUT.value=h2()),Gr){if(Nt.setValue(I,"toneMappingExposure",C.toneMappingExposure),lt.needsLights&&Bv(wn,ps),$e&&pe.fog===!0&&Ue.refreshFogUniforms(wn,$e),Ue.refreshMaterialUniforms(wn,pe,H,Me,T.state.transmissionRenderTarget[P.id]),lt.needsLights&&lt.numLightProbeGrids>0){const Jt=S;let xn=0;for(const qi of T.state.lightProbeGridArray)qi.texture!==null&&(Jt.textures[xn]=qi.texture,Jt.min[xn]=qi.boundingBox.min,Jt.max[xn]=qi.boundingBox.max,Jt.resolution[xn]=qi.resolution,Jt.intensity[xn]=qi.intensity,xn++);for(const qi in Jt)Jt[qi].length=xn;wn.probesSH.value=Jt.textures,wn.probesMin.value=Jt.min,wn.probesMax.value=Jt.max,wn.probesResolution.value=Jt.resolution,wn.probesIntensity.value=Jt.intensity}Ul.upload(I,Td(lt),wn,Ke)}if(pe.isShaderMaterial&&pe.uniformsNeedUpdate===!0&&(Ul.upload(I,Td(lt),wn,Ke),pe.uniformsNeedUpdate=!1),pe.isSpriteMaterial&&Nt.setValue(I,"center",ge.center),Nt.setValue(I,"modelViewMatrix",ge.modelViewMatrix),Nt.setValue(I,"normalMatrix",ge.normalMatrix),Nt.setValue(I,"modelMatrix",ge.matrixWorld),pe.uniformsGroups!==void 0){const Jt=pe.uniformsGroups;for(let xn=0,qi=Jt.length;xn<qi;xn++){const Cd=Jt[xn];ze.update(Cd,Nn),ze.bind(Cd,Nn)}}return Nn}function Bv(P,j){P.ambientLightColor.needsUpdate=j,P.sunLights.needsUpdate=j,P.sunLightShadows.needsUpdate=j,P.directionalLights.needsUpdate=j,P.directionalLightShadows.needsUpdate=j,P.pointLights.needsUpdate=j,P.pointLightShadows.needsUpdate=j,P.spotLights.needsUpdate=j,P.spotLightShadows.needsUpdate=j,P.rectAreaLights.needsUpdate=j,P.hemisphereLights.needsUpdate=j}function Gv(P){return P.isMeshLambertMaterial||P.isMeshToonMaterial||P.isMeshPhongMaterial||P.isMeshStandardMaterial||P.isShadowMaterial||P.isShaderMaterial&&P.lights===!0}this.getActiveCubeFace=function(){return K},this.getActiveMipmapLevel=function(){return W},this.getRenderTarget=function(){return oe},this.setRenderTargetTextures=function(P,j,Ce){const pe=qe.get(P);pe.__autoAllocateDepthBuffer=P.resolveDepthBuffer===!1,pe.__autoAllocateDepthBuffer===!1&&(pe.__useRenderToTexture=!1),qe.get(P.texture).__webglTexture=j,qe.get(P.depthTexture).__webglTexture=pe.__autoAllocateDepthBuffer?void 0:Ce,pe.__hasExternalTextures=!0},this.setRenderTargetFramebuffer=function(P,j){const Ce=qe.get(P);Ce.__webglFramebuffer=j,Ce.__useDefaultFramebuffer=j===void 0},this.setRenderTarget=function(P,j=0,Ce=0){oe=P,K=j,W=Ce;let pe=null,ge=!1,$e=!1;if(P){const Qe=qe.get(P);if(Qe.__useDefaultFramebuffer!==void 0){fe.bindFramebuffer(I.FRAMEBUFFER,Qe.__webglFramebuffer),ve.copy(P.viewport),Ie.copy(P.scissor),Se=P.scissorTest,fe.viewport(ve),fe.scissor(Ie),fe.setScissorTest(Se),$=-1;return}else if(Qe.__webglFramebuffer===void 0)Ke.setupRenderTarget(P);else if(Qe.__hasExternalTextures)Ke.rebindTextures(P,qe.get(P.texture).__webglTexture,qe.get(P.depthTexture).__webglTexture);else if(P.depthBuffer){const pt=P.depthTexture;if(Qe.__boundDepthTexture!==pt){if(pt!==null&&qe.has(pt)&&(P.width!==pt.image.width||P.height!==pt.image.height))throw new Error("THREE.WebGLRenderer: Attached DepthTexture is initialized to the incorrect size.");Ke.setupDepthRenderbuffer(P)}}const nt=P.texture;(nt.isData3DTexture||nt.isDataArrayTexture||nt.isCompressedArrayTexture)&&($e=!0);const dt=qe.get(P).__webglFramebuffer;P.isWebGLCubeRenderTarget?(Array.isArray(dt[j])?pe=dt[j][Ce]:pe=dt[j],ge=!0):P.samples>0&&Ke.useMultisampledRTT(P)===!1?pe=qe.get(P).__webglMultisampledFramebuffer:Array.isArray(dt)?pe=dt[Ce]:pe=dt,ve.copy(P.viewport),Ie.copy(P.scissor),Se=P.scissorTest}else ve.copy(ne).multiplyScalar(H).round(),Ie.copy(q).multiplyScalar(H).round(),Se=Q;if(Ce!==0&&(pe=U),fe.bindFramebuffer(I.FRAMEBUFFER,pe)&&fe.drawBuffers(P,pe),fe.viewport(ve),fe.scissor(Ie),fe.setScissorTest(Se),ge){const Qe=qe.get(P.texture);I.framebufferTexture2D(I.FRAMEBUFFER,I.COLOR_ATTACHMENT0,I.TEXTURE_CUBE_MAP_POSITIVE_X+j,Qe.__webglTexture,Ce)}else if($e){const Qe=j;for(let nt=0;nt<P.textures.length;nt++){const dt=qe.get(P.textures[nt]);I.framebufferTextureLayer(I.FRAMEBUFFER,I.COLOR_ATTACHMENT0+nt,dt.__webglTexture,Ce,Qe)}}else if(P!==null&&Ce!==0){const Qe=qe.get(P.texture);I.framebufferTexture2D(I.FRAMEBUFFER,I.COLOR_ATTACHMENT0,I.TEXTURE_2D,Qe.__webglTexture,Ce)}$=-1};function Rd(P){const j=qe.get(P);return(j.__readFormat!==P.format||j.__readType!==P.type)&&(j.__readFormat=P.format,j.__readType=P.type,j.__formatReadable=Re.textureFormatReadable(P.format),j.__typeReadable=Re.textureTypeReadable(P.type)),j}this.readRenderTargetPixels=function(P,j,Ce,pe,ge,$e,ot,Qe=0){if(!(P&&P.isWebGLRenderTarget)){Dt("WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");return}let nt=qe.get(P).__webglFramebuffer;if(P.isWebGLCubeRenderTarget&&ot!==void 0&&(nt=nt[ot]),Array.isArray(nt)&&(nt=nt[0]),nt){const dt=fe.getBoundFramebuffer(I.READ_FRAMEBUFFER);fe.bindFramebuffer(I.READ_FRAMEBUFFER,nt);try{const pt=P.textures[Qe],Pt=pt.format,ct=pt.type;P.textures.length>1&&I.readBuffer(I.COLOR_ATTACHMENT0+Qe);const Et=Rd(pt);if(Et.__formatReadable===!1){Dt("WebGLRenderer.readRenderTargetPixels: renderTarget is not in RGBA or implementation defined format.");return}if(Et.__typeReadable===!1){Dt("WebGLRenderer.readRenderTargetPixels: renderTarget is not in UnsignedByteType or implementation defined type.");return}j>=0&&j<=P.width-pe&&Ce>=0&&Ce<=P.height-ge&&I.readPixels(j,Ce,pe,ge,Ve.convert(Pt),Ve.convert(ct),$e)}finally{fe.bindFramebuffer(I.READ_FRAMEBUFFER,dt)}}},this.readRenderTargetPixelsAsync=async function(P,j,Ce,pe,ge,$e,ot,Qe=0){if(!(P&&P.isWebGLRenderTarget))throw new Error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let nt=qe.get(P).__webglFramebuffer;if(P.isWebGLCubeRenderTarget&&ot!==void 0&&(nt=nt[ot]),Array.isArray(nt)&&(nt=nt[0]),nt)if(j>=0&&j<=P.width-pe&&Ce>=0&&Ce<=P.height-ge){const dt=fe.getBoundFramebuffer(I.READ_FRAMEBUFFER);fe.bindFramebuffer(I.READ_FRAMEBUFFER,nt);const pt=P.textures[Qe],Pt=pt.format,ct=pt.type;P.textures.length>1&&I.readBuffer(I.COLOR_ATTACHMENT0+Qe);const Et=Rd(pt);if(Et.__formatReadable===!1)throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in RGBA or implementation defined format.");if(Et.__typeReadable===!1)throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in UnsignedByteType or implementation defined type.");const on=I.createBuffer();I.bindBuffer(I.PIXEL_PACK_BUFFER,on),I.bufferData(I.PIXEL_PACK_BUFFER,$e.byteLength,I.STREAM_READ),I.readPixels(j,Ce,pe,ge,Ve.convert(Pt),Ve.convert(ct),0),I.bindBuffer(I.PIXEL_PACK_BUFFER,null),fe.bindFramebuffer(I.READ_FRAMEBUFFER,dt);const qt=I.fenceSync(I.SYNC_GPU_COMMANDS_COMPLETE,0);return I.flush(),await K1(I,qt,4),I.bindBuffer(I.PIXEL_PACK_BUFFER,on),I.getBufferSubData(I.PIXEL_PACK_BUFFER,0,$e),I.bindBuffer(I.PIXEL_PACK_BUFFER,null),I.deleteBuffer(on),I.deleteSync(qt),$e}else throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: requested read bounds are out of range.")},this.copyFramebufferToTexture=function(P,j=null,Ce=0){const pe=Math.pow(2,-Ce),ge=Math.floor(P.image.width*pe),$e=Math.floor(P.image.height*pe),ot=j!==null?j.x:0,Qe=j!==null?j.y:0;Ke.setTexture2D(P,0),fe.activeTexture(I.TEXTURE0),I.copyTexSubImage2D(I.TEXTURE_2D,Ce,0,0,ot,Qe,ge,$e),fe.unbindTexture()},this.copyTextureToTexture=function(P,j,Ce=null,pe=null,ge=0,$e=0){let ot,Qe,nt,dt,pt,Pt,ct,Et,on;const qt=P.isCompressedTexture?P.mipmaps[$e]:P.image;if(Ce!==null)ot=Ce.max.x-Ce.min.x,Qe=Ce.max.y-Ce.min.y,nt=Ce.isBox3?Ce.max.z-Ce.min.z:1,dt=Ce.min.x,pt=Ce.min.y,Pt=Ce.isBox3?Ce.min.z:0;else{const Nt=Math.pow(2,-ge);ot=Math.floor(P.width*Nt),Qe=Math.floor(P.height*Nt),P.isDataArrayTexture?nt=qt.depth:P.isData3DTexture?nt=Math.floor(qt.depth*Nt):nt=1,dt=0,pt=0,Pt=0}pe!==null?(ct=pe.x,Et=pe.y,on=pe.z):(ct=0,Et=0,on=0);const Ht=Ve.convert(j.format),In=Ve.convert(j.type);let lt;j.isData3DTexture?(Ke.setTexture3D(j,0),lt=I.TEXTURE_3D):j.isDataArrayTexture||j.isCompressedArrayTexture?(Ke.setTexture2DArray(j,0),lt=I.TEXTURE_2D_ARRAY):(Ke.setTexture2D(j,0),lt=I.TEXTURE_2D),fe.activeTexture(I.TEXTURE0),fe.pixelStorei(I.UNPACK_FLIP_Y_WEBGL,j.flipY),fe.pixelStorei(I.UNPACK_PREMULTIPLY_ALPHA_WEBGL,j.premultiplyAlpha),fe.pixelStorei(I.UNPACK_ALIGNMENT,j.unpackAlignment);const Wn=fe.getParameter(I.UNPACK_ROW_LENGTH),Ft=fe.getParameter(I.UNPACK_IMAGE_HEIGHT),hs=fe.getParameter(I.UNPACK_SKIP_PIXELS),Nn=fe.getParameter(I.UNPACK_SKIP_ROWS),ko=fe.getParameter(I.UNPACK_SKIP_IMAGES);fe.pixelStorei(I.UNPACK_ROW_LENGTH,qt.width),fe.pixelStorei(I.UNPACK_IMAGE_HEIGHT,qt.height),fe.pixelStorei(I.UNPACK_SKIP_PIXELS,dt),fe.pixelStorei(I.UNPACK_SKIP_ROWS,pt),fe.pixelStorei(I.UNPACK_SKIP_IMAGES,Pt);const Gr=P.isDataArrayTexture||P.isData3DTexture,ps=j.isDataArrayTexture||j.isData3DTexture;if(P.isDepthTexture){const Nt=qe.get(P),wn=qe.get(j),Li=qe.get(Nt.__renderTarget),Jt=qe.get(wn.__renderTarget);fe.bindFramebuffer(I.READ_FRAMEBUFFER,Li.__webglFramebuffer),fe.bindFramebuffer(I.DRAW_FRAMEBUFFER,Jt.__webglFramebuffer);for(let xn=0;xn<nt;xn++)Gr&&(I.framebufferTextureLayer(I.READ_FRAMEBUFFER,I.COLOR_ATTACHMENT0,qe.get(P).__webglTexture,ge,Pt+xn),I.framebufferTextureLayer(I.DRAW_FRAMEBUFFER,I.COLOR_ATTACHMENT0,qe.get(j).__webglTexture,$e,on+xn)),I.blitFramebuffer(dt,pt,dt+ot,pt+Qe,ct,Et,ct+ot,Et+Qe,I.DEPTH_BUFFER_BIT,I.NEAREST);fe.bindFramebuffer(I.READ_FRAMEBUFFER,null),fe.bindFramebuffer(I.DRAW_FRAMEBUFFER,null)}else if(ge!==0||P.isRenderTargetTexture||qe.has(P)){const Nt=qe.get(P),wn=qe.get(j);fe.bindFramebuffer(I.READ_FRAMEBUFFER,F),fe.bindFramebuffer(I.DRAW_FRAMEBUFFER,O);for(let Li=0;Li<nt;Li++)Gr?I.framebufferTextureLayer(I.READ_FRAMEBUFFER,I.COLOR_ATTACHMENT0,Nt.__webglTexture,ge,Pt+Li):I.framebufferTexture2D(I.READ_FRAMEBUFFER,I.COLOR_ATTACHMENT0,I.TEXTURE_2D,Nt.__webglTexture,ge),ps?I.framebufferTextureLayer(I.DRAW_FRAMEBUFFER,I.COLOR_ATTACHMENT0,wn.__webglTexture,$e,on+Li):I.framebufferTexture2D(I.DRAW_FRAMEBUFFER,I.COLOR_ATTACHMENT0,I.TEXTURE_2D,wn.__webglTexture,$e),ge!==0?I.blitFramebuffer(dt,pt,dt+ot,pt+Qe,ct,Et,ct+ot,Et+Qe,I.COLOR_BUFFER_BIT,I.NEAREST):ps?I.copyTexSubImage3D(lt,$e,ct,Et,on+Li,dt,pt,ot,Qe):I.copyTexSubImage2D(lt,$e,ct,Et,dt,pt,ot,Qe);fe.bindFramebuffer(I.READ_FRAMEBUFFER,null),fe.bindFramebuffer(I.DRAW_FRAMEBUFFER,null)}else ps?P.isDataTexture||P.isData3DTexture?I.texSubImage3D(lt,$e,ct,Et,on,ot,Qe,nt,Ht,In,qt.data):j.isCompressedArrayTexture?I.compressedTexSubImage3D(lt,$e,ct,Et,on,qt.width,qt.height,nt,Ht,qt.data):I.texSubImage3D(lt,$e,ct,Et,on,ot,Qe,nt,Ht,In,qt):P.isDataTexture?I.texSubImage2D(I.TEXTURE_2D,$e,ct,Et,ot,Qe,Ht,In,qt.data):P.isCompressedTexture?I.compressedTexSubImage2D(I.TEXTURE_2D,$e,ct,Et,qt.width,qt.height,Ht,qt.data):I.texSubImage2D(I.TEXTURE_2D,$e,ct,Et,ot,Qe,Ht,In,qt);fe.pixelStorei(I.UNPACK_ROW_LENGTH,Wn),fe.pixelStorei(I.UNPACK_IMAGE_HEIGHT,Ft),fe.pixelStorei(I.UNPACK_SKIP_PIXELS,hs),fe.pixelStorei(I.UNPACK_SKIP_ROWS,Nn),fe.pixelStorei(I.UNPACK_SKIP_IMAGES,ko),$e===0&&j.generateMipmaps===!0&&j.mipmapsAutoUpdate===!0&&I.generateMipmap(lt),fe.unbindTexture()},this.initRenderTarget=function(P){qe.get(P).__webglFramebuffer===void 0&&Ke.setupRenderTarget(P)},this.initTexture=function(P){P.isCubeTexture?Ke.setTextureCube(P,0):P.isData3DTexture?Ke.setTexture3D(P,0):P.isDataArrayTexture||P.isCompressedArrayTexture?Ke.setTexture2DArray(P,0):Ke.setTexture2D(P,0),fe.unbindTexture()},this.resetState=function(){K=0,W=0,oe=null,fe.reset(),Le.reset()},typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}get coordinateSystem(){return Gi}get outputColorSpace(){return this._outputColorSpace}set outputColorSpace(e){this._outputColorSpace=e;const t=this.getContext();t.drawingBufferColorSpace=Lt._getDrawingBufferColorSpace(e),t.unpackColorSpace=Lt._getUnpackColorSpace()}}const ja=new te;function Mi(n,e,t,i,r,s){const a=2*Math.PI*r/4,o=Math.max(s-2*r,0),l=Math.PI/4;ja.copy(e),ja[i]=0,ja.normalize();const c=.5*a/(a+o),f=1-ja.angleTo(n)/l;return Math.sign(ja[t])===1?f*c:o/(a+o)+c+c*(1-f)}class mn extends Zn{constructor(e=1,t=1,i=1,r=2,s=.1){const a=r*2+1;if(s=Math.min(e/2,t/2,i/2,s),super(1,1,1,a,a,a),this.type="RoundedBoxGeometry",this.parameters={width:e,height:t,depth:i,segments:r,radius:s},a===1)return;const o=this.toNonIndexed();this.index=null,this.attributes.position=o.attributes.position,this.attributes.normal=o.attributes.normal,this.attributes.uv=o.attributes.uv;const l=new te,c=new te,f=new te(e,t,i).divideScalar(2).subScalar(s),d=this.attributes.position.array,h=this.attributes.normal.array,p=this.attributes.uv.array,v=d.length/6,x=new te,m=.5/a;for(let _=0,y=0;_<d.length;_+=3,y+=2)switch(l.fromArray(d,_),c.copy(l),c.x-=Math.sign(c.x)*m,c.y-=Math.sign(c.y)*m,c.z-=Math.sign(c.z)*m,c.normalize(),d[_+0]=f.x*Math.sign(l.x)+c.x*s,d[_+1]=f.y*Math.sign(l.y)+c.y*s,d[_+2]=f.z*Math.sign(l.z)+c.z*s,h[_+0]=c.x,h[_+1]=c.y,h[_+2]=c.z,Math.floor(_/v)){case 0:x.set(1,0,0),p[y+0]=Mi(x,c,"z","y",s,i),p[y+1]=1-Mi(x,c,"y","z",s,t);break;case 1:x.set(-1,0,0),p[y+0]=1-Mi(x,c,"z","y",s,i),p[y+1]=1-Mi(x,c,"y","z",s,t);break;case 2:x.set(0,1,0),p[y+0]=1-Mi(x,c,"x","z",s,e),p[y+1]=Mi(x,c,"z","x",s,i);break;case 3:x.set(0,-1,0),p[y+0]=1-Mi(x,c,"x","z",s,e),p[y+1]=1-Mi(x,c,"z","x",s,i);break;case 4:x.set(0,0,1),p[y+0]=1-Mi(x,c,"x","y",s,e),p[y+1]=1-Mi(x,c,"y","x",s,t);break;case 5:x.set(0,0,-1),p[y+0]=Mi(x,c,"x","y",s,e),p[y+1]=1-Mi(x,c,"y","x",s,t);break}}static fromJSON(e){return new mn(e.width,e.height,e.depth,e.segments,e.radius)}}class m2 extends jm{constructor(){super(),this.name="RoomEnvironment",this.position.y=-3.5;const e=new Zn;e.deleteAttribute("uv");const t=new Po({side:Kn}),i=new Po,r=new yv(16777215,900,28,2);r.position.set(.418,16.199,.3),this.add(r);const s=new Cn(e,t);s.position.set(-.757,13.219,.717),s.scale.set(31.713,28.305,28.591),this.add(s);const a=new av(e,i,6),o=new gn;o.position.set(-10.906,2.009,1.846),o.rotation.set(0,-.195,0),o.scale.set(2.328,7.905,4.651),o.updateMatrix(),a.setMatrixAt(0,o.matrix),o.position.set(-5.607,-.754,-.758),o.rotation.set(0,.994,0),o.scale.set(1.97,1.534,3.955),o.updateMatrix(),a.setMatrixAt(1,o.matrix),o.position.set(6.167,.857,7.803),o.rotation.set(0,.561,0),o.scale.set(3.927,6.285,3.687),o.updateMatrix(),a.setMatrixAt(2,o.matrix),o.position.set(-2.017,.018,6.124),o.rotation.set(0,.333,0),o.scale.set(2.002,4.566,2.064),o.updateMatrix(),a.setMatrixAt(3,o.matrix),o.position.set(2.291,-.756,-2.621),o.rotation.set(0,-.286,0),o.scale.set(1.546,1.552,1.496),o.updateMatrix(),a.setMatrixAt(4,o.matrix),o.position.set(-2.193,-.369,-5.547),o.rotation.set(0,.516,0),o.scale.set(3.875,3.487,2.986),o.updateMatrix(),a.setMatrixAt(5,o.matrix),this.add(a);const l=new Cn(e,sa(50));l.position.set(-16.116,14.37,8.208),l.scale.set(.1,2.428,2.739),this.add(l);const c=new Cn(e,sa(50));c.position.set(-16.109,18.021,-8.207),c.scale.set(.1,2.425,2.751),this.add(c);const f=new Cn(e,sa(17));f.position.set(14.904,12.198,-1.832),f.scale.set(.15,4.265,6.331),this.add(f);const d=new Cn(e,sa(43));d.position.set(-.462,8.89,14.52),d.scale.set(4.38,5.441,.088),this.add(d);const h=new Cn(e,sa(20));h.position.set(3.235,11.486,-12.541),h.scale.set(2.5,2,.1),this.add(h);const p=new Cn(e,sa(100));p.position.set(0,20,0),p.scale.set(1,.1,1),this.add(p)}dispose(){super.dispose();const e=new Set;this.traverse(t=>{t.isMesh&&(e.add(t.geometry),e.add(t.material))});for(const t of e)t.dispose()}}function sa(n){return new cy({color:0,emissive:16777215,emissiveIntensity:n})}let la=null;function Uv(){if(la)return la;const n=document.createElement("canvas");n.width=n.height=128;const e=n.getContext("2d"),t=e.createRadialGradient(64,64,0,64,64,64);for(const[i,r]of[[0,1],[.2,.62],[.5,.18],[1,0]])t.addColorStop(i,`rgba(255,255,255,${r})`);return e.fillStyle=t,e.fillRect(0,0,128,128),la=new dd(n),la}const er={transparent:!0,depthWrite:!1,toneMapped:!1,blending:Am,blendEquation:Ss,blendSrc:ed,blendDst:Nu,blendSrcAlpha:Rm,blendDstAlpha:Nu};function Ps(n,e,t=1){const i=new MM(new nv({...er,map:Uv(),color:n,opacity:t}));return i.scale.setScalar(e),i}function ar(n){const e=document.createElement("span");e.style.color=n,document.body.appendChild(e);const t=getComputedStyle(e).color.match(/[\d.]+/g)??[255,255,255];return e.remove(),new wt().setRGB(t[0]/255,t[1]/255,t[2]/255,ui)}function Mc(n,{fov:e=30,at:t=[0,1.2,8],look:i=[0,.6,0],bright:r=1}={}){const s=new p2({canvas:n,alpha:!0,antialias:!0});s.toneMapping=nd,s.toneMappingExposure=r;const a=new jm,o=new fi(e,1,.1,80),l=new Lo(s),c=l.fromScene(new m2,.03);a.environment=c.texture,l.dispose();const f=new te(...t),d=new te(...i),h={x:0,y:0,wantX:0,wantY:0},p={size:0},v=new Map,x=new Set,m=new te,_=f.distanceTo(d);let y=0,w=performance.now(),S=1,A=1;function T(){S=n.clientWidth||window.innerWidth,A=n.clientHeight||window.innerHeight,s.setPixelRatio(Math.min(1.5,window.devicePixelRatio||1)),s.setSize(S,A,!1),o.aspect=S/A,o.fov=S/A<1.6?Math.atan(Math.tan(e*Math.PI/360)*1.6/(S/A))*360/Math.PI:e,o.updateProjectionMatrix()}function g(k){h.wantX=(k.clientX/window.innerWidth-.5)*2,h.wantY=(k.clientY/window.innerHeight-.5)*2}function E(k){const U=Math.min(.05,(k-w)/1e3);w=k;for(const O of x)O(U,k/1e3);const F=1-Math.exp(-U*4);Sa()||(h.x+=(h.wantX-h.x)*F,h.y+=(h.wantY-h.y)*F),o.position.set(f.x+h.x*.28+(Math.random()-.5)*p.size,f.y-h.y*.14+(Math.random()-.5)*p.size,f.z),o.lookAt(d),s.render(a,o);for(const[O,K]of v){K.object.getWorldPosition(m);const W=m.distanceTo(o.position);m.project(o);const oe=_/W*K.object.scale.x*K.size;O.style.transform=`translate3d(${(m.x+1)/2*S}px, ${(1-m.y)/2*A}px, 0) translate(-50%, -50%) scale(${oe.toFixed(4)})`}y=requestAnimationFrame(E)}function z(k,{from:U=[0,0,0],count:F=160,speed:O=5,up:K=3,fall:W=7,size:oe=.16,life:$=1.5,spread:re=1}={}){if(Sa())return;const ve=new Float32Array(F*3),Ie=Array.from({length:F},(H,ee)=>{ve.set(U,ee*3);const X=Math.random()*Math.PI*2,ne=Math.pow(Math.random(),.6)*O;return[Math.cos(X)*ne*re,K*(.35+Math.random()),Math.sin(X)*ne*re]}),Se=new Vn;Se.setAttribute("position",new sr(ve,3));const B=new ov({...er,map:Uv(),color:k,size:oe}),le=new wM(Se,B);le.frustumCulled=!1,a.add(le);let he=0;const Me=H=>{he+=H;for(let ee=0;ee<F;ee++){const X=Ie[ee],ne=Math.exp(-H*1.6);X[0]*=ne,X[2]*=ne,X[1]-=W*H;for(let q=0;q<3;q++)ve[ee*3+q]+=X[q]*H}Se.attributes.position.needsUpdate=!0,B.opacity=Math.max(0,1-he/$),!(he<$)&&(x.delete(Me),a.remove(le),Se.dispose(),B.dispose())};x.add(Me)}function C(k,{object:U,size:F=1}){return v.set(k,{object:U,size:F}),{update:O=>v.set(k,{size:1,...O}),destroy:()=>v.delete(k)}}function L(){cancelAnimationFrame(y),window.removeEventListener("resize",T),window.removeEventListener("pointermove",g),a.traverse(k=>{k.geometry?.dispose();for(const U of[k.material].flat())if(U){for(const F of Object.values(U))F?.isTexture&&F!==la&&F.dispose();U.dispose()}}),c.dispose(),s.dispose(),s.forceContextLoss(),la=null}return window.addEventListener("resize",T),window.addEventListener("pointermove",g),T(),y=requestAnimationFrame(E),{scene:a,camera:o,eye:f,aim:d,shake:p,burst:z,pin:C,drop:L,each:k=>x.add(k)}}function On(n,{metal:e=0,rough:t=.5,...i}={}){return new Po({color:n,metalness:e,roughness:t,...i})}function at(n,e,t,i=[0,0,0],r=[0,0,0]){const s=new Cn(e,t);return s.position.set(...i),s.rotation.set(...r),n.add(s),s}function Fn(n,e=[0,0,0],t=[0,0,0]){const i=new so;return i.position.set(...e),i.rotation.set(...t),n.add(i),i}const Tt=(n,e,t)=>n+(e-n)*t;var v2=Pe('<div class="pinned"><!></div>'),_2=Pe('<button type="button" class="pinned turn svelte-6jd7s7"></button> <!>',1),g2=Pe("<span><!></span>"),x2=Pe('<div class="capsule svelte-6jd7s7"><canvas class="depth"></canvas> <!> <div class="card svelte-6jd7s7"><div class="top air svelte-6jd7s7"><!><!></div> <!> <div class="line scroll svelte-6jd7s7"><!></div> <div class="air"><!></div> <div class="top air svelte-6jd7s7"><!><!></div> <!> <div class="say air svelte-6jd7s7"><!></div></div></div>');function M2(n,e){Rt(e,!0);const t=Pr(.45,0,.55,1),i=Pr(.3,.2,.3,1),r=.31,s=1.42,a=-2.5,o=-1.18,l=[.02,-.98,1.05];let c=st(void 0),f=st(void 0),d=st(null),h=st(null),p,v,x,m,_,y,w,S,A,T=0;const g=_e(Rn),E=_e(Xi);function z(ie,se){const I=Fn(ie),Ae=On(se,{rough:.28,metal:.05}),we=at(I,S,Ae);we.rotation.x=Math.PI;const Re=at(I,S,w),fe=at(I,new Os(r,.018,8,40),Ae,[0,0,0],[Math.PI/2,0,0]);return{ball:I,low:we,top:Re,belt:fe,paint:Ae}}function C(ie,se=0){for(let I=0;I<ie;I++){for(const Ae of A)se?(Ae.way.y-=5*se,Ae.at.addScaledVector(Ae.way,se),Ae.way.multiplyScalar(1-se*1.4)):Ae.at.y-=.02;for(let Ae=0;Ae<A.length;Ae++){for(let Je=Ae+1;Je<A.length;Je++){const qe=A[Ae].at.clone().sub(A[Je].at),Ke=qe.length()||.001;Ke>=r*2||(qe.multiplyScalar((r*2-Ke)/Ke/2),A[Ae].at.add(qe),A[Je].at.sub(qe),se&&(A[Ae].way.addScaledVector(qe,3),A[Je].way.addScaledVector(qe,-3)))}const{at:we,way:Re}=A[Ae],fe=s-r-.04;if(we.length()>fe){const Je=we.clone().normalize();we.copy(Je).multiplyScalar(fe);const qe=Re.dot(Je);qe>0&&Re.addScaledVector(Je,-qe*1.35)}we.y<-.72&&(we.y=-.72,Re.y=Math.abs(Re.y)*.3)}}for(const I of A)I.body.ball.position.copy(I.at)}Ia(()=>{const ie=Mc(u(c),{fov:28,at:[0,1.9,15],look:[0,1.25,0],bright:.95}),{scene:se}=ie;y=ar(getComputedStyle(u(c)).getPropertyValue("--accent")||"#0aaffb"),se.environmentIntensity=.55;const I=new Ra("#ffffff",1.5);I.position.set(4,7,7);const Ae=new Ra(y,2.6);Ae.position.set(-6,4,-4),se.add(I,Ae),S=new ha(r,32,16,0,Math.PI*2,0,Math.PI/2),w=new Po({color:"#cfe2f7",roughness:.08,metalness:.1,transparent:!0,opacity:.26,side:ni,depthWrite:!1});const we=On("#222b3f",{rough:.34,metal:.35}),Re=On("#0e131e",{rough:.45,metal:.4}),fe=On("#9aabcb",{rough:.22,metal:1}),Je=On(y,{rough:.32,metal:.15});p=Fn(se,[a,0,0]),at(p,new mn(2.5,2.3,2.1,8,.36),we,[0,-.05,0]),at(p,new mn(2.62,.3,2.22,6,.14),Je,[0,1.08,0]),at(p,new mn(2.62,.28,2.22,6,.13),Je,[0,-1.18,0]);for(const R of[-.92,.92])for(const M of[-.7,.7])at(p,new cn(.16,.2,.2,24),Re,[R,-1.4,M]);at(p,new mn(1.24,.74,.2,6,.1),Re,[0,-.66,1]),m=Fn(p,[0,-.36,1.12]),at(m,new mn(1.04,.56,.05,4,.025),w,[0,-.29,0]),x=Fn(p,[0,.36,1.06]),at(x,new cn(.46,.5,.12,48),fe,[0,0,0],[Math.PI/2,0,0]),at(x,new cn(.37,.37,.16,48),we,[0,0,.06],[Math.PI/2,0,0]),at(x,new mn(.2,.78,.24,6,.09),Je,[0,0,.2]),ke(f,x,!0),v=Fn(p,[0,2.42,0]);const qe=new Po({color:"#dceaff",roughness:.04,metalness:.2,transparent:!0,opacity:.17,depthWrite:!1}),Ke=at(v,new ha(s,64,40),qe);return Ke.renderOrder=5,at(v,new cn(.62,.86,.2,48),Je,[0,1.36,0]),at(v,new ha(.2,32,20),fe,[0,1.56,0]),at(v,new cn(1.18,1.24,.14,56),fe,[0,-1.18,0]),A=Array.from({length:24},(R,M)=>{const V=yn()?y:ar(_n(yo(e.set.prizes,es()))),ce={body:z(v,V),at:new te(Math.sin(M*2.4)*.8,-.6+M%8*.2,Math.cos(M*2.4)*.8),way:new te};return ce.body.ball.rotation.set(M*1.7,M*2.3,M),ce}),C(160),_=Ps(y,9,.3),_.position.set(a,1.6,-2.4),se.add(_),ie.each((R,M)=>{if(p.rotation.y=.2+Math.sin(M*.6)*.05,!(T<=0)){T-=R,C(1,R);for(const V of A)V.body.ball.rotation.x+=V.way.z*R*2,V.body.ball.rotation.z-=V.way.x*R*2}}),ke(d,ie),()=>ie.drop()});function L(ie){T=1.6;for(const{way:se}of A)se.set((Math.random()-.5)*ie,Math.random()*ie*1.1,(Math.random()-.5)*ie)}let k=null,U=0;function F(ie){U=ie,p.position.x=a-ie*1.1,p.position.z=-ie*3}function O(){ke(h,null),k&&(u(d).scene.remove(k.ball),k.paint.dispose(),k=null)}async function K({row:ie,run:se,sound:I}){O(),U&&await se.tween(De=>F(1-De),{duration:360});const Ae=ar(_n(ie.prize)),we=Wi(ie.prize),Re=x.rotation.z;for(let De=0;De<2;De++)I("tick"),L(we?5.4:4),await se.tween(G=>{x.rotation.z=Re-Math.PI*(De+G),p.position.x=a+Math.sin(G*Math.PI*6)*(1-G)*.035},{duration:560,ease:t});const fe=z(u(d).scene,Ae);k=fe;const{ball:Je}=fe,qe=p.localToWorld(new te(0,-.6,.72)),Ke=p.localToWorld(new te(...l).setZ(1.95)),R=new te(a+1.55,o,2.7),M=new te(a+1.35,.95,4);I("flip"),se.tween(De=>m.rotation.x=-Math.sin(De*Math.PI)*1.1,{duration:620,ease:t}),await se.tween(De=>{Je.position.lerpVectors(qe,Ke,De),Je.position.y-=Math.sin(De*Math.PI)*.06,Je.rotation.x=De*5},{duration:620,ease:t});const V=R.clone().sub(Ke).setY(0),ce=new te(V.z,0,-V.x).normalize(),me=Je.quaternion.clone(),Ue=new ls,Oe=V.length()/r;await se.tween(De=>{Je.position.lerpVectors(Ke,R,De),Je.position.y=Tt(Ke.y,o,Math.min(1,De*4)**2),Je.quaternion.copy(Ue.setFromAxisAngle(ce,Oe*De)).multiply(me)},{duration:1150,ease:i});const Te=Je.quaternion.clone(),ue=new ls;await se.tween(De=>{Je.position.lerpVectors(R,M,De),Je.quaternion.slerpQuaternions(Te,ue,De),Je.scale.setScalar(Tt(1,2.1,De)),F(De),_.material.opacity=Tt(.3,.12,De)},{duration:760});for(let De=0;De<(we?3:1);De++)await se.tween(G=>Je.rotation.z=Math.sin(G*Math.PI*4)*(1-G)*.24,{duration:330,ease:G=>G});const Fe=new gn;Fe.position.copy(M),Fe.scale.setScalar(.001),ke(h,{object:Fe,row:ie}),await cr(),I("flip"),_.material.color.copy(Ae),u(d).burst(Ae,{from:M.toArray(),count:we?300:110,speed:we?4:2.6,up:we?4:2.6,size:we?.13:.09,life:1.5}),fe.paint.transparent=!0,await se.tween(De=>{fe.top.position.y=De*.62,fe.top.rotation.z=De*.5,fe.low.position.y=fe.belt.position.y=-De*.5,fe.paint.opacity=1-De*.75,_.material.opacity=Math.sin(De*Math.PI*.75)*.9,Fe.scale.setScalar(Math.max(.001,De*.92))},{duration:700}),await se.wait(200)}function W(){O(),F(0),_.material.color.copy(y),_.material.opacity=.3}var oe={play:K,reset:W},$=x2(),re=J($);Gt(re,ie=>ke(c,ie),()=>u(c));var ve=D(re,2);{var Ie=ie=>{var se=_2(),I=Mt(se);an(I,(Re,fe)=>u(d).pin?.(Re,fe),()=>({object:u(f)}));var Ae=D(I,2);{var we=Re=>{var fe=v2(),Je=J(fe);Qn(Je,{get row(){return u(h).row},size:210}),an(fe,(qe,Ke)=>u(d).pin?.(qe,Ke),()=>({object:u(h).object})),Z(Re,fe)};Ze(Ae,Re=>{u(h)&&Re(we)})}He(Re=>{I.disabled=Re,Bt(I,"aria-label",e.set.label)},[()=>jt()]),sn("click",I,function(...Re){Sx?.apply(this,Re)}),Z(ie,se)};Ze(ve,ie=>{u(d)&&ie(Ie)})}var Se=D(ve,2),B=J(Se),le=J(B);oi(le,{get set(){return e.set}});var he=D(le);jn(he,{});var Me=D(B,2);Hn(Me,{});var H=D(Me,2),ee=J(H);{var X=ie=>{var se=Yt(),I=Mt(se);ft(I,17,()=>u(E),$t,(Ae,we)=>{var Re=g2(),fe=J(Re);Qn(fe,{get row(){return u(we)},size:132}),Ci(1,Re,()=>Jf),Z(Ae,Re)}),Z(ie,se)},ne=_e(()=>Fa()),q=ie=>{var se=Yt(),I=Mt(se);ft(I,17,()=>u(g),Ae=>Ae.id,(Ae,we)=>{{let Re=_e(()=>u(we).gone||!u(we).chance?u(we).note:"");as(Ae,{get prize(){return u(we).prize},size:132,get amount(){return u(we).amount},get corner(){return u(we).chance},get note(){return u(Re)},get gone(){return u(we).gone},get lock(){return u(we)}})}}),Z(ie,se)},Q=_e(()=>!yn());Ze(ee,ie=>{u(ne)?ie(X):u(Q)&&ie(q,1)})}an(H,ie=>ur?.(ie));var b=D(H,2),N=J(b);_i(N,{});var ae=D(b,2),Ee=J(ae);ei(Ee,{});var ye=D(Ee);ai(ye,{});var Ne=D(ae,2);Bn(Ne,{size:60,wide:260});var xe=D(Ne,2),de=J(xe);return Gn(de,{}),Z(n,$),Ct(oe)}Ln(["click"]);var y2=Pe('<span class="back svelte-o627cz"><span class="ring svelte-o627cz"><!></span></span>'),S2=Pe('<span class="leaf svelte-o627cz"><!></span>'),b2=Pe('<span class="shine svelte-o627cz"></span> <!> <b class="svelte-o627cz"> </b><span> </span><small class="svelte-o627cz"> </small>',1),w2=Pe('<button type="button"><span></span> <span class="turn svelte-o627cz"><span class="side svelte-o627cz"><!></span> <span class="side face svelte-o627cz"><!></span></span></button>'),E2=Pe('<div class="spread svelte-o627cz"></div>'),T2=Pe('<div class="more scroll svelte-o627cz"></div>'),A2=Pe('<li><!><span class="svelte-o627cz"><b class="svelte-o627cz"> </b><small class="svelte-o627cz"> </small></span><!></li>'),R2=Pe('<ul class="scroll svelte-o627cz"></ul>'),C2=Pe("<span> </span>"),P2=Pe("<!><!>",1),L2=Pe('<div><div class="fan svelte-o627cz"></div> <!> <div class="book air svelte-o627cz"><!> <!> <!> <!></div> <div class="deal air svelte-o627cz"><!> <!> <div class="svelte-o627cz"><!><!></div></div> <div class="esc svelte-o627cz"><!></div></div>');function I2(n,e){Rt(e,!0);const t=(X,ne=Ls)=>{var q=y2(),Q=J(q),b=J(Q);{let N=_e(()=>e.set.icon??"cards");Oo(b,{get icon(){return u(N)},get size(){return ne()}})}Z(X,q)},i=10,r=[-4,-3,-2,-1,0,1,2,3,4];let s=st([]),a=st(di([])),o=di([]),l=st(void 0),c=st(!1),f=null;const d=_e(Rn),h=_e(Xi),p=_e(()=>u(s).length>5?Math.ceil(u(s).length/2):Math.max(1,u(s).length)),v=_e(()=>u(s).length>5?158:u(s).length>3?206:252);async function x({results:X,run:ne,sound:q}){f={run:ne,sound:q},ke(c,!1),ke(a,[],!0);const Q=new Set([...X].sort((N,ae)=>rs(ae)-rs(N)).slice(0,i));ke(s,X.filter(N=>Q.has(N))),await cr();const b=u(l).getBoundingClientRect();await Promise.all(o.slice(0,u(s).length).map((N,ae)=>{const Ee=N.getBoundingClientRect(),ye=b.left+b.width/2-Ee.left-Ee.width/2,Ne=b.top+b.height/2-Ee.top-Ee.height/2;return ne.move(N,[{transform:`translate(${ye}px, ${Ne}px) rotate(${(ae-u(s).length/2)*9}deg) scale(0.8)`,opacity:0},{opacity:1,offset:.15},{transform:"translate(0px, 0px) rotate(0deg) scale(1)",opacity:1}],{duration:640,delay:ae*90})})),ke(c,!0),Y.holding=!0,await ne.hold(),Y.holding=!1,ke(c,!1);for(let N=0;N<u(s).length;N++)u(a)[N]||(u(a)[N]=!0,q("flip"),await ne.wait(110));await ne.wait(520)}function m(){ke(s,[]),ke(a,[],!0)}function _(X){!u(c)||u(a)[X]||(u(a)[X]=!0,f.sound("flip"),u(s).every((ne,q)=>u(a)[q])&&f.run.release())}function y(X){const ne=X.currentTarget.getBoundingClientRect();X.currentTarget.style.setProperty("--ry",`${((X.clientX-ne.left)/ne.width-.5)*22}deg`),X.currentTarget.style.setProperty("--rx",`${((X.clientY-ne.top)/ne.height-.5)*-18}deg`)}function w(X){X.currentTarget.style.setProperty("--ry","0deg"),X.currentTarget.style.setProperty("--rx","0deg")}var S={play:x,reset:m},A=L2();let T;var g=J(A);ft(g,20,()=>r,X=>X,(X,ne)=>{var q=S2(),Q=J(q);t(Q,()=>44),He(()=>_t(q,`--i:${ne??""}`)),Z(X,q)}),Gt(g,X=>ke(l,X),()=>u(l));var E=D(g,2);{var z=X=>{var ne=E2();ft(ne,21,()=>u(s),$t,(q,Q,b)=>{const N=_e(()=>Ur(u(Q)));var ae=w2();let Ee;var ye=J(ae);let Ne;var xe=D(ye,2),de=J(xe),ie=J(de);t(ie,()=>u(v)*.2);var se=D(de,2),I=J(se);{var Ae=we=>{var Re=b2(),fe=D(Mt(Re),2);{let me=_e(()=>u(v)*.56);en(fe,{get prize(){return u(Q).prize},get size(){return u(me)}})}var Je=D(fe,2),qe=Xe(Je,!0),Ke=D(Je);let R;var M=Xe(Ke,!0),V=D(Ke),ce=Xe(V,!0);He(()=>{We(qe,u(N).title),R=it(Ke,1,"svelte-o627cz",null,R,{money:u(Q).prize.kind==="account"}),We(M,u(N).amount),We(ce,u(N).rank)}),Z(we,Re)};Ze(I,we=>{u(a)[b]&&we(Ae)})}Gt(ae,(we,Re)=>o[Re]=we,we=>o?.[we],()=>[b]),He((we,Re,fe)=>{Ee=it(ae,1,"place svelte-o627cz",null,Ee,{open:u(a)[b],ready:u(c)}),_t(ae,`--tone:${we??""}`),Bt(ae,"aria-label",Re),Ne=it(ye,1,"halo svelte-o627cz",null,Ne,{big:fe})},[()=>_n(u(Q).prize),()=>u(a)[b]?u(Q).prize.label:rt("flip_one"),()=>Wi(u(Q).prize)]),sn("click",ae,()=>_(b)),sn("pointermove",ae,y),An("pointerleave",ae,w),Z(q,ae)}),He(()=>_t(ne,`--cols:${u(p)??""}`)),Z(X,ne)};Ze(E,X=>{u(s).length>0&&X(z)})}var C=D(E,2),L=J(C);oi(L,{get set(){return e.set}});var k=D(L,2);Hn(k,{});var U=D(k,2);{var F=X=>{var ne=T2();ft(ne,21,()=>u(h),$t,(q,Q)=>{Qn(q,{get row(){return u(Q)},size:92})}),an(ne,q=>ur?.(q)),Z(X,ne)},O=_e(()=>Fa()&&Y.results.length>i),K=X=>{var ne=R2();ft(ne,21,()=>u(d),q=>q.id,(q,Q)=>{var b=A2();let N;var ae=J(b);en(ae,{get prize(){return u(Q).prize},size:40});var Ee=D(ae),ye=J(Ee),Ne=Xe(ye),xe=D(ye),de=Xe(xe,!0),ie=D(Ee);ks(ie,{get g(){return u(Q)}}),He(se=>{_t(b,`--own:${u(Q).tone??""}`),N=it(b,1,"svelte-o627cz",null,N,{gone:u(Q).gone}),We(Ne,`${u(Q).prize.label??""} ${u(Q).amount??""}`),We(de,se)},[()=>u(Q).gone?u(Q).note:[u(Q).note,u(Q).chance].filter(Boolean).join(" ")]),Z(q,b)}),an(ne,q=>ur?.(q)),Z(X,ne)},W=_e(()=>!yn());Ze(U,X=>{u(O)?X(F):u(W)&&X(K,1)})}var oe=D(U,2);_i(oe,{});var $=D(C,2),re=J($);Gn(re,{});var ve=D(re,2);{var Ie=X=>{var ne=C2(),q=Xe(ne,!0);He(Q=>We(q,Q),[()=>rt("flip_one")]),Z(X,ne)};Ze(ve,X=>{u(c)&&X(Ie)})}var Se=D(ve,2),B=J(Se);{var le=X=>{var ne=P2(),q=Mt(ne);ei(q,{});var Q=D(q);ai(Q,{}),Z(X,ne)},he=_e(()=>!jt());Ze(B,X=>{u(he)&&X(le)})}var Me=D(B);Bn(Me,{size:54,wide:230});var H=D($,2),ee=J(H);return jn(ee,{}),He(()=>{T=it(A,1,"cards svelte-o627cz",null,T,{dealt:u(s).length>0}),_t(A,`--size:${u(v)??""}`)}),Z(n,A),Ct(S)}Ln(["click","pointermove"]);var N2=Pe('<s class="svelte-4vazut"> </s>'),D2=Pe('<!><!><b class="svelte-4vazut"> </b>',1),U2=Pe('<b class="svelte-4vazut"> </b>'),F2=Pe('<span class="way svelte-4vazut"></span>'),O2=Pe('<span class="prices svelte-4vazut"></span>');function yc(n,e){Rt(e,!0);let t=xt(e,"size",3,24),i=xt(e,"all",3,!0);const r=_e(()=>i()?e.prices:e.prices.slice(0,1)),s=(o,l)=>o.thing.kind==="account"?`$${Rr(l)}`:o.thing.kind==="item"&&l<2?o.thing.label:Rr(l);var a=O2();ft(a,21,()=>u(r),$t,(o,l)=>{var c=F2();ft(c,21,()=>u(l),f=>f.id,(f,d)=>{var h=D2(),p=Mt(h);en(p,{get prize(){return u(d).thing},get size(){return t()},tone:"var(--accent)"});var v=D(p);{var x=y=>{var w=N2(),S=Xe(w,!0);He(A=>We(S,A),[()=>s(u(d),u(d).was)]),Z(y,w)};Ze(v,y=>{u(d).was&&y(x)})}var m=D(v),_=Xe(m,!0);He(y=>We(_,y),[()=>s(u(d),u(d).count)]),Z(f,h)},f=>{var d=U2(),h=Xe(d,!0);He(p=>We(h,p),[()=>rt("free")]),Z(f,d)}),Z(o,c)}),He(()=>_t(a,`--s:${t()??""}`)),Z(n,a),Ct()}var z2=Pe('<button type="button"><span class="beam svelte-1rivhm3"></span> <span class="art svelte-1rivhm3"><!></span> <span class="words air svelte-1rivhm3"><small class="svelte-1rivhm3"> </small> <b class="svelte-1rivhm3"> </b> <span class="svelte-1rivhm3"> </span> <!></span> <span class="tick svelte-1rivhm3"><!></span></button>'),k2=Pe("<span><!></span>"),B2=Pe('<div class="extra svelte-1rivhm3"></div>'),G2=Pe('<b class="svelte-1rivhm3"> </b>'),H2=Pe('<div><div class="columns svelte-1rivhm3"></div> <div class="top air svelte-1rivhm3"><!><!><!><!></div> <!> <div class="low air svelte-1rivhm3"><!><!></div></div>');function V2(n,e){Rt(e,!0);const t=_e(es),i=_e(()=>Rn().filter(L=>L.place&&!L.kind).sort((L,k)=>L.place-k.place)),r=_e(()=>jt()||vn()),s=_e(()=>Y.picks.map(L=>e.set.prizes[L-1]?.id)),a=_e(()=>vn()?Ma(Y.results.filter(L=>!u(s).includes(L.top))):[]),o=L=>vn()?Ma(Y.results.filter(k=>k.top===L))[0]:null;function l(L){jt()||(vn()&&(Y.phase="rest"),Y.picks.includes(L)?Y.picks=Y.picks.filter(k=>k!==L):Y.picks=e.set.pick===1?[L]:Y.picks.length<e.set.pick?[...Y.picks,L]:Y.picks)}async function c({run:L,sound:k}){k("flip"),await L.wait(700)}var f={play:c},d=H2();let h;var p=J(d);ft(p,23,()=>u(i),L=>L.id,(L,k,U)=>{const F=_e(()=>u(k).prize),O=_e(()=>Y.picks.includes(u(k).place)),K=_e(()=>u(O)?o(u(F).id):null),W=_e(()=>u(K)?Ur(u(K)):null);var oe=z2();let $;var re=D(J(oe),2),ve=J(re);{let b=_e(()=>u(K)?.prize??u(F)),N=_e(()=>u(i).length>5?170:280);en(ve,{get prize(){return u(b)},get size(){return u(N)}})}var Ie=D(re,2),Se=J(Ie),B=Xe(Se,!0),le=D(Se,2),he=Xe(le,!0),Me=D(le,2),H=Xe(Me,!0),ee=D(Me,2);{var X=b=>{yc(b,{get prices(){return u(k).prices},size:26})};Ze(ee,b=>{u(k).prices.length>0&&!u(W)&&b(X)})}var ne=D(Ie,2),q=J(ne);{var Q=b=>{vi(b,{name:"check",size:20})};Ze(q,b=>{u(O)&&b(Q)})}He((b,N,ae)=>{$=it(oe,1,"column svelte-1rivhm3",null,$,{on:u(O)}),oe.disabled=b,Bt(oe,"aria-pressed",u(O)),_t(oe,`--own:${N??""};--i:${u(U)??""}`),We(B,u(k).note),We(he,u(W)?.title??u(F).label),We(H,ae)},[()=>!u(t).has(u(F).id)&&!u(O),()=>_n(u(F)),()=>u(W)?u(W).amount:Da(u(F),u(F).count,u(F).most)||(u(F).ammo?Qt(rt("rounds"),u(F).ammo):"")]),sn("click",oe,()=>l(u(k).place)),Z(L,oe)}),an(p,L=>ss?.(L));var v=D(p,2),x=J(v);oi(x,{get set(){return e.set}});var m=D(x);Hn(m,{});var _=D(m);ei(_,{});var y=D(_);jn(y,{});var w=D(v,2);{var S=L=>{var k=B2();ft(k,21,()=>u(a),$t,(U,F,O)=>{var K=k2(),W=J(K);Qn(W,{get row(){return u(F)},size:112}),Ci(1,K,()=>Fr,()=>({delay:O*30})),Z(U,K)}),Z(L,k)};Ze(w,L=>{u(a).length>0&&L(S)})}var A=D(w,2),T=J(A);Gn(T,{});var g=D(T);{var E=L=>{Bn(L,{size:60,wide:280})},z=_e(()=>Y.picks.length>0||!Zl()),C=L=>{var k=G2(),U=Xe(k,!0);He(F=>We(U,F),[()=>Zl()]),Z(L,k)};Ze(g,L=>{u(z)?L(E):L(C,-1)})}return He(()=>{h=it(d,1,"choose svelte-1rivhm3",null,h,{some:Y.picks.length>0,locked:u(r)}),_t(d,`--n:${u(i).length??""}`)}),Z(n,d),Ct(f)}Ln(["click"]);var W2=Pe('<button type="button"><b class="svelte-1qkvodv"> </b><small class="svelte-1qkvodv"> </small></button>'),X2=Pe("<span><!></span>"),q2=Pe('<div><canvas class="depth"></canvas> <!> <div class="name air svelte-1qkvodv"><!><!></div> <div class="row svelte-1qkvodv"><!></div> <div class="foot air svelte-1qkvodv"><!><!><!><!></div> <div class="say air svelte-1qkvodv"><!></div> <div class="esc svelte-1qkvodv"><!></div></div>');function Y2(n,e){Rt(e,!0);const t=Pr(.45,0,.55,1),i=1.75;let r=st(void 0),s=st("heads"),a=st(null),o,l,c,f,d,h,p=0,v=1;const x=_e(()=>Rn().filter(H=>H.prize.kind!=="nothing")),m=_e(Xi);function _(H){const ee=document.createElement("canvas");ee.width=ee.height=512;const X=ee.getContext("2d");X.fillStyle="#666",X.fillRect(0,0,512,512),X.translate(256,256),X.strokeStyle=X.fillStyle="#fff",X.lineWidth=12,X.beginPath(),X.arc(0,0,226,0,Math.PI*2),X.stroke();for(let q=0;q<60;q++)X.save(),X.rotate(q*Math.PI/30),X.fillRect(-2.5,-212,5,q%5?10:24),X.restore();if(H==="heads"){X.beginPath(),X.moveTo(-104,74);for(const[q,Q]of[[-124,-66],[-58,-6],[0,-112],[58,-6],[124,-66],[104,74]])X.lineTo(q,Q);X.closePath(),X.fill(),X.fillRect(-104,92,208,22);for(const[q,Q]of[[-124,-84],[0,-132],[124,-84]])X.beginPath(),X.arc(q,Q,15,0,Math.PI*2),X.fill()}else{for(const q of[-1,1])for(let Q=0;Q<5;Q++)X.beginPath(),X.moveTo(q*8,-40+Q*26),X.quadraticCurveTo(q*(100-Q*6),-66+Q*20,q*(156-Q*24),-124+Q*46),X.quadraticCurveTo(q*(110-Q*10),-20+Q*26,q*8,-18+Q*26),X.fill();X.beginPath(),X.moveTo(0,-118),X.lineTo(24,-70),X.lineTo(12,120),X.lineTo(-12,120),X.lineTo(-24,-70),X.fill()}const ne=new dd(ee);return ne.center.set(.5,.5),ne.anisotropy=8,ne}Ia(()=>{const H=Mc(u(r),{fov:30,at:[0,1.5,13.5],look:[0,1.12,0],bright:1.1}),{scene:ee}=H;h=ar(getComputedStyle(u(r)).getPropertyValue("--accent")||"#0aaffb");const X=new Ra("#ffffff",3);X.position.set(3,5,7);const ne=new Ra(h,5);ne.position.set(-6,2,-3),ee.add(X,ne),f=Ps(h,9,.34),f.position.set(0,i,-1.6),ee.add(f),l=Fn(ee,[0,i,0]);const q=On("#6f7e9c",{rough:.24,metal:1}),Q=On("#1a2232",{rough:.4,metal:.8});c=new ki({color:h,toneMapped:!1});const b=at(l,new cn(1.5,1.5,.24,96,1,!0),Q);b.rotation.x=Math.PI/2,at(l,new Os(1.5,.018,8,96),c);for(const N of[1,-1]){at(l,new Os(1.46,.06,14,96),q,[0,0,N*.12]);const ae=_(N>0?"heads":"tails"),Ee=at(l,new _c(1.45,96),On("#8c9cbb",{rough:.3,metal:1,map:ae,bumpMap:ae,bumpScale:7}),[0,0,N*.12]);N<0&&Ee.rotation.set(Math.PI,0,0)}return d=at(ee,new Co(.95,1,80),new ki({...er,color:h,opacity:0,side:ni}),[0,i,-.3]),H.each((N,ae)=>{l.rotation.y=Math.sin(ae*.8)*.42*v,l.position.y+=(i+Math.sin(ae*1.4)*.06-l.position.y)*v*Math.min(1,N*6)}),o=H,()=>H.drop()});const y=H=>H==="heads"?0:Math.PI;async function w(H){if(jt()||u(s)===H)return;ke(a,null),ke(s,H,!0);const ee=p,X=Math.ceil((ee-y(H))/(Math.PI*2))*Math.PI*2+y(H),ne=performance.now(),q=Q=>{if(jt()||u(s)!==H)return;const b=Math.min(1,(Q-ne)/520);l.rotation.x=p=Tt(ee,X,t(b)),b<1&&requestAnimationFrame(q)};requestAnimationFrame(q)}async function S({row:H,run:ee,sound:X}){ke(a,null);const ne=H.prize.kind!=="nothing",q=ne===(u(s)==="heads")?"heads":"tails",Q=ar(_n(H.prize)),b=Wi(H.prize),{eye:N,aim:ae,shake:Ee}=o,ye=p%(Math.PI*2),Ne=Math.PI*2*(b?11:8)+y(q);v=0,c.color.copy(h),f.material.color.copy(h),l.scale.setScalar(1),await ee.tween(xe=>l.position.y=i-xe*.4,{duration:260,ease:t}),X("flip"),o.burst(h,{from:[0,i-1,0],count:60,speed:3,up:2.4,size:.1,life:.9}),await ee.tween(xe=>{const de=4*xe*(1-xe);l.position.y=i-.4*(1-xe)+de*2.8,l.position.z=de*1.6,l.rotation.x=p=Tt(ye,Ne,xe),l.rotation.y=Math.sin(xe*Math.PI)*.35,ae.y=1.12+de*1.9,N.z=13.5+de*2,f.material.opacity=.34*(1-de*.7)},{duration:b?2100:1600,ease:xe=>xe}),X("tick"),p=y(q),l.rotation.x=p,ke(a,q,!0),ne&&(c.color.copy(Q),f.material.color.copy(Q),d.material.color.copy(Q),o.burst(Q,{from:[0,i,.4],count:b?320:130,speed:b?6:4,up:b?5:3.4,size:b?.19:.13,life:1.6}),ee.tween(xe=>{d.scale.setScalar(1.5+xe*4),d.material.opacity=(1-xe)*.9},{duration:800})),ee.tween(xe=>Ee.size=(b?.12:.05)*(1-xe),{duration:420}),await ee.tween(xe=>{const de=Math.sin(xe*Math.PI)*.16;l.scale.setScalar(1+de),l.rotation.x=p+Math.sin(xe*Math.PI*3)*(1-xe)*.2,f.material.opacity=ne?Tt(1,.55,xe):Tt(.1,.2,xe)},{duration:620,ease:t}),v=.4,await ee.wait(ne?260:420)}function A(){ke(a,null),v=1,c.color.copy(h),f.material.color.copy(h),f.material.opacity=.34}var T={play:S,reset:A},g=q2();let E;var z=J(g);Gt(z,H=>ke(r,H),()=>u(r));var C=D(z,2);ft(C,16,()=>["heads","tails"],H=>H,(H,ee)=>{var X=W2();let ne;var q=J(X),Q=Xe(q,!0),b=D(q),N=Xe(b,!0);He((ae,Ee,ye)=>{ne=it(X,1,`call ${ee??""}`,"svelte-1qkvodv",ne,{on:u(s)===ee,hit:u(a)===ee}),X.disabled=ae,Bt(X,"aria-pressed",u(s)===ee),We(Q,Ee),We(N,ye)},[()=>jt(),()=>rt(ee),()=>u(s)===ee?rt("call"):""]),sn("click",X,()=>w(ee)),Z(H,X)});var L=D(C,2),k=J(L);oi(k,{get set(){return e.set},center:!0});var U=D(k);Hn(U,{});var F=D(L,2),O=J(F);{var K=H=>{var ee=Yt(),X=Mt(ee);ft(X,17,()=>u(m),$t,(ne,q)=>{var Q=X2(),b=J(Q);Qn(b,{get row(){return u(q)},size:132}),Ci(1,Q,()=>Jf),Z(ne,Q)}),Z(H,ee)},W=H=>{var ee=Yt(),X=Mt(ee);ft(X,17,()=>u(x),ne=>ne.id,(ne,q)=>{{let Q=_e(()=>u(q).gone||!u(q).chance?u(q).note:"");as(ne,{get prize(){return u(q).prize},size:132,get amount(){return u(q).amount},get corner(){return u(q).chance},get note(){return u(Q)},get gone(){return u(q).gone},get lock(){return u(q)}})}}),Z(H,ee)},oe=_e(()=>!yn());Ze(O,H=>{u(m).length>0?H(K):u(oe)&&H(W,1)})}an(F,H=>ss?.(H));var $=D(F,2),re=J($);_i(re,{});var ve=D(re);ei(ve,{});var Ie=D(ve);ai(Ie,{});var Se=D(Ie);Bn(Se,{size:58,wide:240});var B=D($,2),le=J(B);Gn(le,{});var he=D(B,2),Me=J(he);return jn(Me,{}),He(()=>E=it(g,1,"coin svelte-1qkvodv",null,E,{done:u(a)})),Z(n,g),Ct(T)}Ln(["click"]);const lp=(n,e=Ls)=>{{let t=_e(()=>e().gone||!e().chance?e().note:"");as(n,{get prize(){return e().prize},size:138,get amount(){return e().amount},get corner(){return e().chance},get note(){return u(t)},get gone(){return e().gone},get lock(){return e()}})}};var Z2=Pe('<div class="pinned"><!></div>'),J2=Pe('<div class="side left scroll svelte-ky4l85"></div> <div class="side right scroll svelte-ky4l85"></div>',1),K2=Pe("<span><!></span>"),$2=Pe('<div class="rest svelte-ky4l85"></div>'),Q2=Pe('<div><canvas class="depth"></canvas> <!> <!> <div class="name air svelte-ky4l85"><!><!></div> <!> <div class="foot air svelte-ky4l85"><div class="svelte-ky4l85"><!><!></div> <!> <div class="svelte-ky4l85"><!><!></div></div> <div class="esc svelte-ky4l85"><!></div></div>');function j2(n,e){Rt(e,!0);const t=8,i=2,r=5.2,s=Pr(.45,0,.55,1),a=Pr(.6,0,.2,1);let o=st(void 0),l=st(null),c=st([]),f=st([]);const d=_e(Rn),h=_e(()=>Math.ceil(u(d).length/2));let p,v,x,m,_,y,w,S,A,T,g=0,E=0;function z(){const ie=document.createElement("canvas");ie.width=ie.height=512;const se=ie.getContext("2d");se.fillStyle="#808080",se.fillRect(0,0,512,512),se.translate(256,256),se.strokeStyle="#fff",se.lineWidth=9;for(const I of[236,206,96])se.beginPath(),se.arc(0,0,I,0,Math.PI*2),se.stroke();for(let I=0;I<24;I++)se.save(),se.rotate(I*Math.PI/12),se.beginPath(),se.moveTo(-11,-196),se.lineTo(0,-132),se.lineTo(11,-196),se.stroke(),se.restore();for(let I=0;I<8;I++)se.save(),se.rotate(I*Math.PI/4),se.beginPath(),se.moveTo(0,-20),se.bezierCurveTo(44,-52,30,-84,0,-96),se.bezierCurveTo(-30,-84,-44,-52,0,-20),se.stroke(),se.restore();return new dd(ie)}Ia(()=>{const ie=Mc(u(o),{fov:34,at:[0,2.2,14.8],look:[0,2.05,0],bright:.95}),{scene:se}=ie;se.environmentIntensity=.46,S=ar(getComputedStyle(u(o)).getPropertyValue("--accent")||"#0aaffb"),T=new ki({color:S,toneMapped:!1});const I=On("#1c2436",{rough:.42,metal:.5}),Ae=On("#0c1019",{rough:.5,metal:.4}),we=On("#141a28",{rough:.7,metal:.3}),Re=On("#5f6e8c",{rough:.28,metal:1}),fe=new hy("#dfeaff",230,26,.62,.8);fe.position.set(0,8.5,9),fe.target.position.set(0,2.2,0),se.add(fe,fe.target);for(const R of[-1,1]){at(se,new mn(.74,r+1.1,.78,3,.05),I,[R*(i+.4),r/2+.05,0]),at(se,new mn(1.02,.4,1.1,3,.05),Re,[R*(i+.4),-.2,0]),at(se,new Zn(.07,r-.5,.03),T,[R*(i+.4),r/2-.05,.4]);const M=Ps(S,1.5,.5);M.position.set(R*(i+.4),r-.1,.5),se.add(M)}at(se,new Zn(i*2+.2,.16,.9),we,[0,-.24,0]),at(se,new mn(i*2+2.6,.62,.9,3,.06),I,[0,r+.34,.2]),at(se,new mn(i*2+2.8,.1,1,2,.03),Re,[0,r+.02,.2]),at(se,new mn(i*2+3.2,.12,1.1,2,.03),Re,[0,r+.68,.2]);const Je=new ha(.075,18,12);p=[-1,1].map(R=>{const M=Fn(se,[R*i,0,0]),V=-R;at(M,new Zn(i-.012,r,.24),I,[V*i/2,r/2-.1,0]);for(const Oe of[.09,i-.07])at(M,new Zn(.11,r,.32),Re,[V*Oe,r/2-.1,0]);for(const Oe of[.02,1.35,r-1.55,r-.24])at(M,new Zn(i,.12,.31),Re,[V*i/2,Oe,0]);at(M,new Zn(i-.42,.9,.28),Ae,[V*i/2,.69,0]),at(M,new Zn(i-.42,.92,.28),Ae,[V*i/2,r-.9,0]);const ce=new av(Je,Re,30),me=new zt;let Ue=0;for(const Oe of[.42,.95,r-1.18,r-.62])for(let Te=0;Te<5;Te++)ce.setMatrixAt(Ue++,me.makeTranslation(V*(.36+Te*.32),Oe,.15));for(let Oe=0;Oe<10;Oe++)ce.setMatrixAt(Ue++,me.makeTranslation(V*(.36+Oe%2*.3),1.72+Math.floor(Oe/2)*.42,.13));return M.add(ce),M});const qe=z();v=Fn(se,[0,r/2+.02,.24]);const Ke=On("#7788a8",{rough:.28,metal:1,bumpMap:qe,bumpScale:5});return x=[0,1].map(R=>{const M=new cn(1.02,1.08,.16,48,1,!1,R*Math.PI,Math.PI);return M.rotateX(Math.PI/2),at(v,M,Ke)}),m=at(se,new ts(.5,r),new Hi({...er,uniforms:{tone:{value:S.clone()},power:{value:0}},vertexShader:"varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:"varying vec2 p; uniform vec3 tone; uniform float power; void main(){ float x = abs(p.x - 0.5) * 2.0; float y = smoothstep(0.0, 0.08, p.y) * smoothstep(1.0, 0.92, p.y); gl_FragColor = vec4(mix(tone, vec3(1.0), pow(1.0 - x, 12.0)), power * y * pow(1.0 - x, 3.0)); }"}),[0,r/2-.1,.42]),_=at(se,new ts(i*2,r),new Hi({fog:!1,uniforms:{tone:{value:S.clone()},power:{value:0},time:{value:0}},vertexShader:"varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:`varying vec2 p; uniform vec3 tone; uniform float power; uniform float time;
        void main(){ vec2 c = (p - vec2(0.5, 0.46)) * vec2(1.0, 1.3); float r = length(c); float a = atan(c.y, c.x);
        float rays = 0.72 + 0.28 * sin(a * 14.0 + time * 0.6) * sin(a * 5.0 - time * 0.4);
        vec3 hot = mix(tone * 0.55, vec3(1.0, 0.98, 0.93), smoothstep(0.5, 0.02, r));
        gl_FragColor = vec4(hot * rays * power, 1.0); }`}),[0,r/2-.1,-.22]),y=Ps(S,11,0),y.position.set(0,r/2,.2),w=new yv(S,0,18,1.4),w.position.set(0,2.4,1),A=at(se,new ts(6.4,8),new Hi({...er,uniforms:{tone:{value:S.clone()},power:{value:0}},vertexShader:"varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:"varying vec2 p; uniform vec3 tone; uniform float power; void main(){ float w = 0.24 + (1.0 - p.y) * 0.26; float x = smoothstep(w, w * 0.35, abs(p.x - 0.5)); gl_FragColor = vec4(tone, power * x * pow(p.y, 1.6)); }"}),[0,-.09,4],[-Math.PI/2,0,0]),se.add(y,w),ie.each((R,M)=>_.material.uniforms.time.value=M),ke(l,ie),()=>ie.drop()});function C(ie){T.color.copy(ie);for(const se of[m,_,A])se.material.uniforms.tone.value.copy(ie);y.material.color.copy(ie),w.color.copy(ie)}function L(ie){g=ie,p[0].rotation.y=-ie*1.86,p[1].rotation.y=ie*1.86}function k(ie){_.material.uniforms.power.value=ie,A.material.uniforms.power.value=ie*.55,y.material.opacity=ie*.62,w.intensity=ie*34}function U(){for(const ie of x)v.add(ie),ie.position.set(0,0,0),ie.rotation.set(0,0,0);v.rotation.z=E=0}async function F(ie){if(g===0)return;const se=_.material.uniforms.power.value;await ie.tween(I=>{L(Tt(1,0,I)),k(se*(1-I));for(const Ae of u(c))Ae.object.scale.setScalar(Math.max(.001,Ae.size*(1-Math.min(1,I*2.4))))},{duration:620,ease:s}),ke(c,[]),ke(f,[]),U()}function O(ie){const se=ie>5?1.4:1.9;return Array.from({length:ie},(I,Ae)=>{const we=Ae-(ie-1)/2;return[we*se,2.55-Math.abs(we)*.09,3.4-Math.abs(we)*.22]})}async function K({results:ie,run:se,sound:I}){await F(se);const Ae=ql(ie),we=ar(_n(Ae.prize)).lerp(S,Ae.prize.kind==="nothing"||(Ae.prize.rarity??1)<2?.8:.1),Re=Wi(Ae.prize),{eye:fe,shake:Je}=u(l);C(S);for(let M=0;M<2;M++){I("tick");const V=E;await se.tween(ce=>v.rotation.z=E=Tt(V,(M+1)*(Math.PI/2),ce),{duration:620,ease:a}),u(l).burst(S,{from:[0,r/2,.5],count:18,speed:1.6,up:1.4,size:.06,life:.7})}C(we);for(const M of x){const V=new us().setFromObject(M).getCenter(new te).x<0?0:1;p[V].attach(M)}I("flip"),se.tween(M=>fe.z=Tt(14.8,12.6,M),{duration:1500,ease:s}),await se.tween(M=>{m.material.uniforms.power.value=M*1.5,m.scale.x=1+M*2,L(M*.018),Je.size=M*(Re?.05:.025)},{duration:Re?900:520,ease:s});const qe=Ma(ie);ke(f,qe.slice(t));const Ke=O(Math.min(t,qe.length));ke(c,qe.slice(0,t).map((M,V)=>{const ce=new gn;return ce.position.set(0,2.3,-.1),ce.scale.setScalar(.001),{id:V,object:ce,seat:Ke[V],size:Ke.length>5?.72:Ke.length===1?1.3:.96,row:M}})),await cr();const R=se.tween(M=>{L(Tt(.018,1,M)),k(M*(Re?1.5:1.15)),m.material.uniforms.power.value=1.5*Math.max(0,1-M*3),Je.size=(Re?.07:.03)*(1-M)},{duration:1500,ease:a});await se.wait(560),u(l).burst(we,{from:[0,2.2,0],count:Re?380:200,speed:4,up:2.6,fall:1.4,size:Re?.14:.1,life:2.4}),I("tick"),se.tween(M=>fe.z=Tt(12.6,14.8,M),{duration:1100}),await Promise.all([R,...u(c).map((M,V)=>se.tween(ce=>{const[me,Ue,Oe]=M.seat;M.object.position.set(me*ce,Tt(2.1,Ue,ce)+Math.sin(ce*Math.PI)*.35,Tt(-.1,Oe,ce)),M.object.scale.setScalar(Math.max(.001,M.size*Math.min(1,ce*1.05)))},{duration:1e3,delay:V*120,ease:mc}))]),await se.wait(200)}function W(){L(0),k(0),m.material.uniforms.power.value=0,ke(c,[]),ke(f,[]),U(),C(S)}var oe={play:K,reset:W},$=Q2();let re;var ve=J($);Gt(ve,ie=>ke(o,ie),()=>u(o));var Ie=D(ve,2);{var Se=ie=>{var se=Yt(),I=Mt(se);ft(I,17,()=>u(c),Ae=>Ae.id,(Ae,we)=>{var Re=Z2(),fe=J(Re);Qn(fe,{get row(){return u(we).row},size:196}),an(Re,(Je,qe)=>u(l).pin?.(Je,qe),()=>({object:u(we).object})),Z(Ae,Re)}),Z(ie,se)};Ze(Ie,ie=>{u(l)&&ie(Se)})}var B=D(Ie,2);{var le=ie=>{var se=J2(),I=Mt(se);ft(I,21,()=>u(d).slice(0,u(h)),we=>we.id,(we,Re)=>{lp(we,()=>u(Re))}),an(I,we=>ur?.(we));var Ae=D(I,2);ft(Ae,21,()=>u(d).slice(u(h)),we=>we.id,(we,Re)=>{lp(we,()=>u(Re))}),an(Ae,we=>ur?.(we)),Z(ie,se)},he=_e(()=>!yn());Ze(B,ie=>{u(he)&&ie(le)})}var Me=D(B,2),H=J(Me);oi(H,{get set(){return e.set}});var ee=D(H);Hn(ee,{});var X=D(Me,2);{var ne=ie=>{var se=$2();ft(se,21,()=>u(f),$t,(I,Ae,we)=>{var Re=K2(),fe=J(Re);Qn(fe,{get row(){return u(Ae)},size:92}),Ci(1,Re,()=>Fr,()=>({delay:we*30})),Z(I,Re)}),Z(ie,se)};Ze(X,ie=>{u(f).length>0&&ie(ne)})}var q=D(X,2),Q=J(q),b=J(Q);ei(b,{});var N=D(b);ai(N,{});var ae=D(Q,2);Bn(ae,{size:62,wide:300});var Ee=D(ae,2),ye=J(Ee);_i(ye,{});var Ne=D(ye);Gn(Ne,{});var xe=D(q,2),de=J(xe);return jn(de,{}),He(()=>re=it($,1,"gate svelte-ky4l85",null,re,{won:u(c).length>0})),Z(n,$),Ct(oe)}var eT=Pe("<div><!></div>"),tT=Pe("<span><!></span>"),nT=Pe('<div class="rest svelte-18o5rkb"></div>'),iT=Pe('<div class="line scroll svelte-18o5rkb"></div>'),rT=Pe('<div><canvas class="depth"></canvas> <!> <!> <div class="name air svelte-18o5rkb"><!><!><!></div> <!> <div class="pay air svelte-18o5rkb"><!><!></div> <div class="deal air svelte-18o5rkb"><!><!></div> <div class="esc svelte-18o5rkb"><!></div></div>');function sT(n,e){Rt(e,!0);const t=4,i=10.5,r=2.7,s=1.05,a=.35,o=.5,l=-.42,c=1.2,f=c*Math.cos(Math.PI/6),d=new wt,h=Pr(.45,0,.55,1),p=Pr(.2,.5,.6,1),v=Pr(.5,0,.9,.6);let x=st(void 0),m=st([]),_=st([]),y=st(null),w=st(!1);const S=_e(Rn);let A,T,g,E,z,C,L,k,U,F,O,K=1,W=0,oe=0,$=0;Ia(()=>{const R=Mc(u(x),{fov:28,at:[0,r,i],look:[0,s,0],bright:1.05}),{scene:M}=R;U=ar(getComputedStyle(u(x)).getPropertyValue("--accent")||"#0aaffb");const V=On("#273147",{rough:.36,metal:.55}),ce=On("#0b0f18",{rough:.42,metal:.7}),me=On("#6d7c99",{rough:.24,metal:1});L=new ki({color:U,toneMapped:!1});const Ue=new Ra("#ffffff",2.4);Ue.position.set(4,7,6);const Oe=new Ra(U,3);Oe.position.set(-5,3,-5),M.add(Ue,Oe),A=Fn(M,[0,.35,0]),T=Fn(A),at(T,new cn(c,c*.86,1.2,6),ce,[0,0,0]),at(T,new cn(c*1.045,c*1.045,.05,6),L,[0,.42,0]),at(T,new cn(c*.95,c*.95,.05,6),L,[0,-.44,0]),at(T,new cn(c*.93,c*.78,.14,6),me,[0,-.66,0]),at(T,new cn(c*1.1,c*1.06,.17,6),V,[0,.55,0]),g=at(T,new cn(c*.94,c*.94,.02,6),new ki({color:U,toneMapped:!1}),[0,.642,0]),k=[];for(let ue=0;ue<6;ue++){const Fe=Fn(T,[0,0,0],[0,(ue+.5)*Math.PI/3,0]),De=Fn(Fe,[0,-.02,f*.955],[.12,0,0]);at(De,new mn(.86,.62,.14,3,.05),V,[0,0,.02]),at(De,new mn(.42,.1,.06,2,.02),ce,[0,.13,.09]),at(De,new Zn(.3,.028,.03),L,[0,.13,.115]),at(De,new mn(.1,.1,.05,2,.02),me,[-.31,-.2,.08]),at(De,new mn(.1,.1,.05,2,.02),me,[.31,-.2,.08]);const G=Fn(T,[0,0,0],[0,ue*Math.PI/3,0]);at(G,new mn(.2,1.22,.2,3,.05),me,[0,-.02,c*.955],[.13,0,0]),at(G,new mn(.26,.34,.26,3,.07),V,[0,-.52,c*.9],[.13,0,0]);const be=Fn(Fe,[0,.645,f*1.06]),Be=new bf,Ve=c*.52;Be.moveTo(-Ve,.02),Be.lineTo(Ve,.02),Be.lineTo(.035,f*1.02),Be.lineTo(-.035,f*1.02);const Le=new rc(Be,{depth:.13,bevelEnabled:!0,bevelSize:.028,bevelThickness:.03,bevelSegments:3});Le.rotateX(-Math.PI/2),at(be,Le,V,[0,.03,0]);const ze=new bf;ze.moveTo(-Ve*.56,.16),ze.lineTo(Ve*.56,.16),ze.lineTo(0,f*.72);const tt=new rc(ze,{depth:.03,bevelEnabled:!1});tt.rotateX(-Math.PI/2),at(be,tt,ue%2?ce:L,[0,.185,0]),be.userData.home=be.position.clone(),k.push(be)}z=Ps(U,7,.4),z.position.set(0,.6,-1.4),M.add(z);const Te=()=>new Hi({...er,side:ni,uniforms:{tone:{value:U.clone()},power:{value:0}},vertexShader:"varying float h; varying float edge; void main(){ h = uv.y; vec4 at = modelViewMatrix * vec4(position, 1.0); edge = abs(dot(normalize(normalMatrix * normal), normalize(-at.xyz))); gl_Position = projectionMatrix * at; }",fragmentShader:"varying float h; varying float edge; uniform vec3 tone; uniform float power; void main(){ gl_FragColor = vec4(tone, power * pow(1.0 - h, 1.8) * pow(edge, 2.2) * 0.8); }"});return E=at(M,new cn(2.6,c*.8,7,40,1,!0),Te(),[0,4.5,0]),F=Array.from({length:t},()=>{const ue=Fn(M);ue.visible=!1;const Fe=new ki({color:U,toneMapped:!1});at(ue,new cn(.74,.8,.12,64),ce,[0,-.24,0]),at(ue,new Os(.735,.014,8,96),Fe,[0,-.172,0],[Math.PI/2,0,0]),at(ue,new cn(.6,.66,.3,64),V,[0,-.03,0]);for(let Ve=0;Ve<12;Ve++){const Le=Fn(ue,[0,-.03,0],[0,Ve*Math.PI/6,0]);at(Le,new mn(.05,.22,.03,2,.012),Ve%2?me:ce,[0,0,.635],[-.2,0,0])}at(ue,new cn(.66,.62,.07,64),me,[0,.155,0]),at(ue,new cn(.56,.56,.03,64),ce,[0,.2,0]),at(ue,new Os(.5,.012,8,96),Fe,[0,.222,0],[Math.PI/2,0,0]);const De=at(ue,new _c(.42,64),new ki({...er,map:Ps("#fff",1).material.map,color:U}),[0,.225,0],[-Math.PI/2,0,0]),G=at(ue,new ts(3.4,3.4),new ki({...er,map:De.material.map,color:U,opacity:.3}),[0,-.3,0],[-Math.PI/2,0,0]),be=at(ue,new Co(.8,.83,96),new ki({...er,color:U,opacity:0,side:ni}),[0,-.29,0],[-Math.PI/2,0,0]),Be=at(ue,new cn(.85,.42,3.4,32,1,!0),Te(),[0,1.96,0]);return{node:ue,ray:Be,ripple:be,tint:Ve=>[Fe,De.material,G.material,be.material].forEach(Le=>Le.color.copy(Ve))}}),O=Array.from({length:t},()=>{const ue=Ps("#ffffff",1,1);return ue.visible=!1,M.add(ue),ue}),C=at(M,new Co(.94,1,72),new ki({...er,color:U,opacity:0,side:ni}),[0,.9,0],[-Math.PI/2,0,0]),R.each((ue,Fe)=>{if(A.rotation.y+=ue*.32*K,K===1&&(A.position.y=a+Math.sin(Fe*1.3)*.05),!u(w)||(u(m).forEach((G,be)=>{G.object.position.y=G.top+.96+Math.sin(Fe*1.5+be*1.4)*.035,F[be].ripple.scale.setScalar(1+(Fe*.4+be*.27)%1*.55),F[be].ripple.material.opacity=(1-(Fe*.4+be*.27)%1)*(G.big?.8:.4)}),oe+=ue,oe<.45))return;oe=0;const De=u(m)[$=($+1)%u(m).length];R.burst(De.color,{from:[De.seat[0],De.top,De.seat[2]],count:De.big?16:7,speed:.75,up:.7,fall:-.5,size:.055,life:1.9})}),ke(y,R),()=>R.drop()});function re(R){for(const M of[L,g.material,z.material,C.material])M.color.copy(R);E.material.uniforms.tone.value.copy(R)}function ve(R){W=R,k.forEach(M=>{M.visible=!0,M.position.copy(M.userData.home),M.rotation.set(R*2.05,0,0)})}function Ie(R){W=1,k.forEach((M,V)=>{const{home:ce}=M.userData;M.position.set(Math.sin(V*2.1)*R*1.2,ce.y+R*(9+V%3*1.4),ce.z+R*(1.6+V%2)),M.rotation.set(R*(7+V),R*(V-2.5),R*(V%2?3:-4)),M.visible=R<1})}function Se(R){return Array.from({length:R},(M,V)=>{const ce=V-(R-1)/2;return[ce*1.72,l,1.5-Math.abs(ce)*.42]})}function B(){ke(m,[]),ke(_,[]);for(const R of F)R.node.visible=!1;for(const R of O)R.visible=!1}async function le(R){if(W===0&&u(m).length===0)return;ke(w,!1);const M=u(y).aim.y;ve(0),re(U),A.position.y=a,A.visible=!0,await R.tween(V=>{A.scale.setScalar(Math.max(.001,V)),u(y).aim.y=Tt(M,s,V),E.material.uniforms.power.value*=1-V;for(const ce of F)ce.node.position.y=Tt(l,l-3,V);for(const ce of u(m))ce.object.scale.setScalar(Math.max(.001,1.3-V*2))},{duration:420}),B()}async function he(R,M,V,ce){const me=F[ce],Ue=O[ce],[Oe,Te,ue]=V.seat,Fe=Te+.42;await R.tween(De=>{Ue.position.set(Oe,Tt(9.5,Fe,De),ue),Ue.scale.set(.8,Tt(3.4,.9,De),1)},{duration:520,delay:ce*210,ease:v}),Ue.visible=!1,M(V.big?"rare":"tick"),u(y).burst(V.color,{from:[Oe,Fe,ue],count:V.big?190:70,speed:V.big?3.4:2,up:V.big?5:2.6,size:V.big?.14:.1,life:1.2}),u(y).shake.size=V.big?.1:.035,R.tween(De=>u(y).shake.size=(V.big?.1:.035)*(1-De),{duration:320}),await R.tween(De=>{me.tint(d.copy(U).lerp(V.color,De)),me.ray.material.uniforms.tone.value.copy(V.color),me.ray.material.uniforms.power.value=Tt(2.2,V.big?1:.42,De),V.object.scale.setScalar(Math.max(.001,De*1.3)),V.object.position.y=Fe+Tt(.4,.96,De)},{duration:460})}async function Me({results:R,run:M,sound:V}){await le(M);const ce=ql(R),me=ar(_n(ce.prize)),Ue=Wi(ce.prize),{eye:Oe,aim:Te,shake:ue}=u(y),Fe=Ue?5:3;K=0,M.tween(Le=>Oe.z=Tt(i,8.4,Le),{duration:Fe*330,ease:h});for(let Le=0;Le<Fe;Le++){const ze=(Le+1)/Fe;V("tick"),await M.tween(tt=>{const Ge=Math.sin(tt*Math.PI*4)*(1-tt);A.rotation.z=Ge*.1*ze,A.rotation.x=Math.cos(tt*Math.PI*5)*(1-tt)*.05*ze,A.position.y=a+Math.sin(tt*Math.PI)*.22*ze,ve(Math.abs(Ge)*.07*ze),z.material.opacity=.4+ze*.35,L.color.copy(U).lerp(me,ze*tt)},{duration:330,ease:tt=>tt})}A.rotation.x=A.rotation.z=0,await M.tween(Le=>A.scale.set(1+Le*.07,1-Le*.17,1+Le*.07),{duration:170,ease:h}),re(me),V("flip");const De=R.length<=t?R.map(Le=>({...Le,times:1})):Ma(R),G=De.slice(0,t),be=Se(G.length),Ve=G.map((Le,ze)=>ze%2?G.length-1-(ze>>1):ze>>1).map((Le,ze)=>{const tt=G[Le],Ge=new gn;return Ge.position.set(be[ze][0],be[ze][1]+.8,be[ze][2]),Ge.scale.setScalar(.001),{id:ze,object:Ge,top:be[ze][1]+.42,seat:be[ze],row:tt,tone:_n(tt.prize),color:ar(_n(tt.prize)),big:Wi(tt.prize)}});Ve.forEach((Le,ze)=>{O[ze].visible=!0,O[ze].material.color.copy(Le.color),F[ze].node.position.set(Le.seat[0],l-3,Le.seat[2]),F[ze].tint(U),F[ze].ripple.material.opacity=0,F[ze].ray.material.uniforms.power.value=0,F[ze].node.visible=!0}),u(y).burst(me,{from:[0,1,0],count:Ue?340:190,speed:Ue?5:3.6,up:Ue?12:10,size:Ue?.2:.15,life:1.6}),u(y).burst("#ffffff",{from:[0,1,0],count:60,speed:2.4,up:13,size:.1,life:1}),ue.size=Ue?.12:.07,M.tween(Le=>ue.size=(Ue?.12:.07)*(1-Le),{duration:520}),M.tween(Le=>{C.scale.setScalar(1+Le*7),C.material.opacity=(1-Le)*.9},{duration:760}),M.tween(Ie,{duration:1150,ease:p}),M.tween(Le=>{A.scale.set(Tt(1.07,1,Le),Tt(.83,1,Le),Tt(1.07,1,Le))},{duration:260}),M.tween(Le=>{z.material.opacity=Tt(1,.55,Le),E.material.uniforms.power.value=Tt(Ue?1.9:1.4,.7,Le)},{duration:900}),M.tween(Le=>{A.scale.set(1-Le*.999,1+Le*1.6,1-Le*.999),!(Le<1)&&(A.visible=!1,u(y).burst(me,{from:[0,.6,0],count:120,speed:3,up:3,size:.12,life:1}))},{duration:420,delay:420,ease:h}),await Promise.all([M.tween(Le=>{Te.y=Tt(s,6.4,Le),Oe.y=Tt(r,1.5,Le),Oe.z=Tt(8.4,11.5,Le)},{duration:820,delay:110,ease:h}),...Ve.map((Le,ze)=>M.tween(tt=>{const Ge=ze-(Ve.length-1)/2;O[ze].position.set(Ge*.95*tt,Tt(.9,7.6+ze%2*.7,tt),.4*tt),O[ze].scale.set(Tt(.4,Le.big?2:1.3,tt),Tt(3.6,Le.big?2:1.3,tt),1)},{duration:900,delay:ze*80,ease:mc}))]),ke(m,Ve),ke(_,[]),await cr(),await M.wait(Ue?420:160),M.tween(Le=>{F.forEach((ze,tt)=>ze.node.position.y=Tt(l-3,l,Math.min(1,Le*1.12-tt*.03))),E.material.uniforms.power.value=Tt(.7,0,Le),z.material.opacity=Tt(.55,.3,Le)},{duration:620}),M.tween(Le=>{Te.y=Tt(6.4,o,Le),Oe.y=Tt(1.5,r,Le),Oe.z=Tt(11.5,i,Le)},{duration:760,ease:h}),await M.wait(280),await Promise.all(Ve.map((Le,ze)=>he(M,V,Le,ze))),ke(_,De.slice(t)),ke(w,!0),await M.wait(200)}function H(){B(),ve(0),ke(w,!1),K=1,A.visible=!0,A.scale.setScalar(1),A.position.set(0,a,0),u(y).eye.set(0,r,i),u(y).aim.y=s,E.material.uniforms.power.value=0,z.material.opacity=.4,re(U)}var ee={play:Me,reset:H},X=rT();let ne;var q=J(X);Gt(q,R=>ke(x,R),()=>u(x));var Q=D(q,2);{var b=R=>{var M=Yt(),V=Mt(M);ft(V,17,()=>u(m),ce=>ce.id,(ce,me)=>{var Ue=eT();let Oe;var Te=J(Ue);Qn(Te,{get row(){return u(me).row},size:188}),an(Ue,(ue,Fe)=>u(y).pin?.(ue,Fe),()=>({object:u(me).object})),He(()=>{Oe=it(Ue,1,"pinned svelte-18o5rkb",null,Oe,{big:u(me).big,lit:u(w)}),_t(Ue,`--own:${u(me).tone??""}`)}),Z(ce,Ue)}),Z(R,M)};Ze(Q,R=>{u(y)&&R(b)})}var N=D(Q,2);{var ae=R=>{var M=nT();ft(M,21,()=>u(_),$t,(V,ce,me)=>{var Ue=tT(),Oe=J(Ue);Qn(Oe,{get row(){return u(ce)},size:92}),Ci(1,Ue,()=>Fr,()=>({delay:me*30})),Z(V,Ue)}),Z(R,M)};Ze(N,R=>{u(_).length>0&&R(ae)})}var Ee=D(N,2),ye=J(Ee);Hn(ye,{});var Ne=D(ye);oi(Ne,{get set(){return e.set}});var xe=D(Ne);_i(xe,{});var de=D(Ee,2);{var ie=R=>{var M=iT();ft(M,21,()=>u(S),V=>V.id,(V,ce)=>{{let me=_e(()=>u(ce).gone||!u(ce).chance?u(ce).note:"");as(V,{get prize(){return u(ce).prize},size:122,get amount(){return u(ce).amount},get corner(){return u(ce).chance},get note(){return u(me)},get gone(){return u(ce).gone},get lock(){return u(ce)}})}}),an(M,V=>ur?.(V)),Z(R,M)},se=_e(()=>!yn()&&!jt()&&u(m).length===0);Ze(de,R=>{u(se)&&R(ie)})}var I=D(de,2),Ae=J(I);ei(Ae,{});var we=D(Ae);ai(we,{});var Re=D(I,2),fe=J(Re);Gn(fe,{});var Je=D(fe);Bn(Je,{size:62,wide:290});var qe=D(Re,2),Ke=J(qe);return jn(Ke,{}),He(()=>ne=it(X,1,"lootbox svelte-18o5rkb",null,ne,{won:u(m).length>0})),Z(n,X),Ct(ee)}var aT=Pe('<span class="purse svelte-1he8ozz"><!><b class="svelte-1he8ozz"> </b><span> </span></span>');function Fv(n,e){Rt(e,!1),pm();var t=Yt(),i=Mt(t);ft(i,1,xx,r=>r.id,(r,s)=>{var a=aT(),o=J(a);en(o,{get prize(){return u(s)},size:40,tone:"var(--accent)"});var l=D(o),c=Xe(l,!0),f=D(l),d=Xe(f,!0);He(()=>{We(c,u(s).held),We(d,u(s).label)}),Z(r,a)}),Z(n,t),Ct()}const cp=new Map;var oT=Pe('<small class="svelte-1m3gdzq"> </small>'),lT=Pe('<span class="less svelte-1m3gdzq"><!></span> <span class="art svelte-1m3gdzq"><!></span> <span class="words svelte-1m3gdzq"><small class="svelte-1m3gdzq"> </small> <b class="svelte-1m3gdzq"> </b> <span> </span></span> <span class="foot svelte-1m3gdzq"><!></span>',1),cT=Pe('<button type="button"><span class="turn svelte-1m3gdzq"><span class="side back svelte-1m3gdzq"><span class="sign svelte-1m3gdzq"><!></span></span> <span class="side face svelte-1m3gdzq"><!></span></span></button>'),uT=Pe("<!> ",1),fT=Pe("<!> <!>",1),dT=Pe('<b class="svelte-1m3gdzq"> </b>'),hT=Pe('<div class="market svelte-1m3gdzq"><div class="top air svelte-1m3gdzq"><span class="title svelte-1m3gdzq"><b class="svelte-1m3gdzq"> </b><!></span> <!> <!> <!></div> <div class="row svelte-1m3gdzq"></div> <div class="low air svelte-1m3gdzq"><span class="clock svelte-1m3gdzq"><!></span> <div class="deal svelte-1m3gdzq"><!> <!></div></div></div>');function pT(n,e){Rt(e,!0);const t=$n(()=>`${e.set.name}:${Y.state.term}`);let i=st(di($n(()=>new URLSearchParams(location.search).has("turned")?e.set.prizes.map(F=>F.id):[...cp.get(t)??[]])));const r=_e(()=>Rn().sort((F,O)=>F.place-O.place)),s=_e(()=>u(r).every(F=>u(i).includes(F.id))),a=_e(bm);Tn(()=>{cp.set(t,[...u(i)])});function o(F){jt()||(u(i).includes(F.id)?F.can&&Zf(F.place):(ke(i,[...u(i),F.id],!0),Oi("sound",{name:Wi(F.prize)?"rare":"flip"})))}async function l({run:F,sound:O}){O("flip"),await F.wait(500)}var c={play:l},f=hT(),d=J(f),h=J(d),p=J(h),v=Xe(p,!0),x=D(p);{var m=F=>{var O=oT(),K=Xe(O,!0);He(()=>We(K,e.set.description)),Z(F,O)};Ze(x,F=>{e.set.description&&F(m)})}var _=D(h,2);Hn(_,{});var y=D(_,2);Fv(y,{});var w=D(y,2);jn(w,{});var S=D(d,2);ft(S,23,()=>u(r),F=>F.id,(F,O,K)=>{const W=_e(()=>u(i).includes(u(O).id));var oe=cT();let $;var re=J(oe),ve=J(re),Ie=J(ve),Se=J(Ie);{let Me=_e(()=>e.set.icon??"question");Oo(Se,{get icon(){return u(Me)},size:58})}var B=D(ve,2),le=J(B);{var he=Me=>{var H=lT(),ee=Mt(H),X=J(ee);{var ne=we=>{var Re=wu();He(()=>We(Re,`-${u(O).off??""}%`)),Z(we,Re)};Ze(X,we=>{u(O).off&&we(ne)})}var q=D(ee,2),Q=J(q);en(Q,{get prize(){return u(O).prize},size:186});var b=D(q,2),N=J(b),ae=Xe(N,!0),Ee=D(N,2),ye=Xe(Ee,!0),Ne=D(Ee,2);let xe;var de=Xe(Ne,!0),ie=D(b,2),se=J(ie);{var I=we=>{yc(we,{get prices(){return u(O).prices},size:30})},Ae=we=>{var Re=wu();He(()=>We(Re,u(O).note)),Z(we,Re)};Ze(se,we=>{u(O).can?we(I):we(Ae,-1)})}He(we=>{We(ae,we),We(ye,u(O).prize.label),xe=it(Ne,1,"svelte-1m3gdzq",null,xe,{money:u(O).prize.kind==="account"}),We(de,u(O).amount)},[()=>xa(Y.rarities,u(O).prize.rarity).label]),Z(Me,H)};Ze(le,Me=>{u(W)&&Me(he)})}He((Me,H,ee)=>{_t(oe,`--i:${u(K)??""};--own:${u(O).tone??""}`),Bt(oe,"aria-label",Me),$=it(oe,1,"svelte-1m3gdzq",null,$,{open:u(W),on:H,off:!u(O).can,big:ee})},[()=>u(W)?u(O).prize.label:rt("market_hint"),()=>Y.picks.includes(u(O).place),()=>Wi(u(O).prize)]),sn("click",oe,()=>o(u(O))),Z(F,oe)}),an(S,F=>ss?.(F));var A=D(S,2),T=J(A),g=J(T);{var E=F=>{var O=uT(),K=Mt(O);vi(K,{name:"clock",size:20});var W=D(K,1,!0);He(oe=>We(W,oe),[()=>Qt(rt("changes"),Xl(u(a),Y.locale))]),Z(F,O)};Ze(g,F=>{u(a)!=null&&F(E)})}var z=D(T,2),C=J(z);{var L=F=>{var O=fT(),K=Mt(O);{var W=re=>{ei(re,{})},oe=_e(()=>Yl().length>1);Ze(K,re=>{u(oe)&&re(W)})}var $=D(K,2);Bn($,{size:60,wide:290}),Z(F,O)},k=F=>{var O=dT(),K=Xe(O,!0);He(W=>We(K,W),[()=>rt("market_hint")]),Z(F,O)};Ze(C,F=>{u(s)&&Y.picks.length>0?F(L):u(s)||F(k,1)})}var U=D(C,2);return Gn(U,{}),He(()=>{_t(f,`--n:${u(r).length??""}`),We(v,Y.title||e.set.label)}),Z(n,f),Ct(c)}Ln(["click"]);var mT=Pe("<small> </small>"),vT=Pe('<span class="svelte-u77tb4"><!></span>'),_T=Pe('<span class="secret svelte-u77tb4"><!><span> </span></span>'),gT=Pe('<button type="button"><span class="mark svelte-u77tb4"></span> <!> <span class="what svelte-u77tb4"><b class="svelte-u77tb4"> </b><small class="svelte-u77tb4"> </small></span> <span class="right svelte-u77tb4"><b> </b><!></span></button>'),xT=Pe('<i class="svelte-u77tb4"><!></i>'),MT=Pe('<div role="presentation"><span class="lamp svelte-u77tb4"></span> <!> <b class="svelte-u77tb4"> </b> <span class="svelte-u77tb4"><em> </em><small class="svelte-u77tb4"> </small></span> <!></div>'),yT=Pe('<b class="svelte-u77tb4"> </b> ',1),ST=Pe('<p class="tell svelte-u77tb4"><!></p>'),bT=Pe('<div class="pay svelte-u77tb4"><!><!></div>'),wT=Pe('<button type="button" class="shut svelte-u77tb4"> </button>'),ET=Pe('<div class="panel dim svelte-u77tb4"><section><header class="svelte-u77tb4"><span class="box svelte-u77tb4"><!></span> <span class="names svelte-u77tb4"><b class="svelte-u77tb4"> </b> <span> </span> <!></span></header> <!> <div><!></div> <!> <!> <!> <footer class="svelte-u77tb4"><!><!></footer></section> <div class="say air svelte-u77tb4"><!></div></div>');function up(n,e){Rt(e,!0);let t=st(void 0),i=st(void 0),r=st(0),s=st(-1),a=st(0),o=st(null);const l=_e(()=>e.set.kind==="pick"?Rn().sort((de,ie)=>de.place-ie.place):Rn()),c=_e(Xi),f=_e(Yf),d=_e(()=>Yl().length<2&&u(f).length===1&&u(f)[0].thing.kind==="item"&&u(f)[0].thing.label===e.set.label?u(f)[0]:null),h=_e(()=>u(l).find(de=>de.id===u(o))??u(l).find(de=>Y.picks.includes(de.place))),p=_e(()=>!yn()&&u(l).some(de=>de.prize.description)),v=_e(()=>u(c).length>6?98:u(c).length>1?128:200),x=_e(()=>e.set.image?[e.set.image]:[]);async function m({row:de,results:ie,run:se,sound:I}){if(ke(r,u(t).offsetHeight,!0),ke(a,0),se.move(u(i),[{transform:"rotate(0deg)"},{transform:"rotate(-6deg)"},{transform:"rotate(6deg)"},{transform:"rotate(0deg)"}],{duration:420,easing:Qf}),e.set.kind==="all")for(let Ae=0;Ae<u(l).length;Ae++)ke(a,Ae+1),I("tick"),await se.wait(Math.max(50,420/u(l).length));else if(e.set.kind==="random"&&!yn()&&u(l).length>1){const Ae=u(l).map((fe,Je)=>fe.kind?-1:Je).filter(fe=>fe>=0),we=[de,...ie].map(fe=>Ae.findIndex(Je=>u(l)[Je].id===fe.top)).find(fe=>fe>=0)??0,Re=lx(Ae.length,we);for(let fe=0;fe<Re.length;fe++)ke(s,Ae[Re[fe]],!0),I("tick"),await se.wait(50+300*Math.pow(fe/(Re.length-1),5));I("flip"),await se.wait(420)}else await se.wait(420)}function _(){ke(s,-1),ke(a,0),ke(r,0)}var y={play:m,reset:_},w=ET(),S=J(w);let A;var T=J(S),g=J(T),E=J(g);{var z=de=>{mm(de,{get srcs(){return u(x)},eager:!0})},C=de=>{en(de,{get prize(){return u(d).thing},size:76})},L=de=>{{let ie=_e(()=>e.set.icon??"gift");Oo(de,{get icon(){return u(ie)},size:34})}};Ze(E,de=>{u(x).length?de(z):u(d)?de(C,1):de(L,-1)})}Gt(g,de=>ke(i,de),()=>u(i));var k=D(g,2),U=J(k),F=Xe(U,!0),O=D(U,2),K=Xe(O,!0),W=D(O,2);{var oe=de=>{var ie=mT();let se;var I=Xe(ie,!0);He(Ae=>{se=it(ie,1,"svelte-u77tb4",null,se,{lacking:u(d).lacking}),We(I,Ae)},[()=>Qt(rt("have"),u(d).held)]),Z(de,ie)};Ze(W,de=>{u(d)&&de(oe)})}var $=D(T,2);Hn($,{});var re=D($,2);let ve;var Ie=J(re);{var Se=de=>{var ie=Yt(),se=Mt(ie);ft(se,17,()=>u(c),$t,(I,Ae,we)=>{var Re=vT(),fe=J(Re);Qn(fe,{get row(){return u(Ae)},get size(){return u(v)}}),Ci(1,Re,()=>Fr,()=>({delay:we*30})),Z(I,Re)}),Z(de,ie)},B=_e(()=>vn()),le=de=>{var ie=_T(),se=J(ie);vi(se,{name:"question",size:96});var I=D(se),Ae=Xe(I,!0);He(we=>We(Ae,we),[()=>rt("unknown")]),Z(de,ie)},he=_e(()=>yn()),Me=de=>{var ie=Yt(),se=Mt(ie);ft(se,17,()=>u(l),I=>I.id,(I,Ae)=>{const we=_e(()=>Y.picks.includes(u(Ae).place));var Re=gT();let fe;var Je=D(J(Re),2);en(Je,{get prize(){return u(Ae).prize},size:52});var qe=D(Je,2),Ke=J(qe),R=Xe(Ke,!0),M=D(Ke),V=Xe(M,!0),ce=D(qe,2),me=J(ce);let Ue;var Oe=Xe(me,!0),Te=D(me);{var ue=Fe=>{yc(Fe,{get prices(){return u(Ae).prices},size:22})};Ze(Te,Fe=>{u(Ae).prices.length&&Fe(ue)})}He(Fe=>{fe=it(Re,1,"row svelte-u77tb4",null,fe,{on:u(we)}),Bt(Re,"aria-pressed",u(we)),Re.disabled=Fe,_t(Re,`--own:${u(Ae).tone??""}`),We(R,u(Ae).prize.label),We(V,u(Ae).note),Ue=it(me,1,"svelte-u77tb4",null,Ue,{money:u(Ae).prize.kind==="account"}),We(Oe,u(Ae).amount)},[()=>!u(Ae).can||jt()]),sn("click",Re,()=>Zf(u(Ae).place)),An("pointerenter",Re,()=>ke(o,u(Ae).id,!0)),An("pointerleave",Re,()=>ke(o,null)),Z(I,Re)}),Z(de,ie)},H=de=>{var ie=Yt(),se=Mt(ie);ft(se,19,()=>u(l),I=>I.id,(I,Ae,we)=>{var Re=MT();let fe;var Je=D(J(Re),2);en(Je,{get prize(){return u(Ae).prize},size:66});var qe=D(Je,2),Ke=Xe(qe,!0),R=D(qe,2),M=J(R);let V;var ce=Xe(M,!0),me=D(M),Ue=Xe(me,!0),Oe=D(R,2);{var Te=ue=>{var Fe=xT(),De=J(Fe);ks(De,{get g(){return u(Ae)},size:24}),Z(ue,Fe)};Ze(Oe,ue=>{u(Ae).target&&ue(Te)})}He(()=>{fe=it(Re,1,"cell svelte-u77tb4",null,fe,{lit:u(s)===u(we),got:u(we)<u(a),gone:u(Ae).gone}),_t(Re,`--own:${u(Ae).tone??""}`),We(Ke,u(Ae).prize.label),V=it(M,1,"svelte-u77tb4",null,V,{money:u(Ae).prize.kind==="account"}),We(ce,u(Ae).amount),We(Ue,u(Ae).gone?u(Ae).note:u(Ae).chance||(u(Ae).kind?u(Ae).note:""))}),An("pointerenter",Re,()=>ke(o,u(Ae).id,!0)),An("pointerleave",Re,()=>ke(o,null)),Z(I,Re)}),Z(de,ie)};Ze(Ie,de=>{u(B)?de(Se):u(he)?de(le,1):e.set.kind==="pick"?de(Me,2):de(H,-1)})}Gt(re,de=>ke(t,de),()=>u(t)),an(re,de=>ur?.(de));var ee=D(re,2);{var X=de=>{var ie=ST(),se=J(ie);{var I=Re=>{var fe=yT(),Je=Mt(fe),qe=Xe(Je,!0),Ke=D(Je);He(()=>{We(qe,u(h).prize.label),We(Ke,` ${u(h).prize.description??u(h).note??""}`)}),Z(Re,fe)},Ae=_e(()=>u(h)&&!vn()),we=Re=>{var fe=wu();He(()=>We(fe,e.set.description)),Z(Re,fe)};Ze(se,Re=>{u(Ae)?Re(I):e.set.description&&Re(we,1)})}Z(de,ie)};Ze(ee,de=>{u(p)&&de(X)})}var ne=D(ee,2);_i(ne,{});var q=D(ne,2);{var Q=de=>{var ie=bT(),se=J(ie);{var I=we=>{{let Re=_e(()=>Yl().length>2);ei(we,{get column(){return u(Re)}})}};Ze(se,we=>{u(d)||we(I)})}var Ae=D(se);ai(Ae,{}),Z(de,ie)};Ze(q,de=>{(!u(d)||e.set.most>1)&&de(Q)})}var b=D(q,2),N=J(b);{var ae=de=>{var ie=wT(),se=Xe(ie,!0);He(I=>We(se,I),[()=>rt("close")]),sn("click",ie,()=>ji.close()),Z(de,ie)},Ee=_e(()=>!vn());Ze(N,de=>{u(Ee)&&de(ae)})}var ye=D(N);Bn(ye,{size:48,wide:0});var Ne=D(S,2),xe=J(Ne);return Gn(xe,{}),He((de,ie,se)=>{A=it(S,1,"glass svelte-u77tb4",null,A,{busy:de}),We(F,Y.title||e.set.label),We(K,ie),ve=it(re,1,`body scroll ${e.set.kind??""}`,"svelte-u77tb4",ve,{won:se}),_t(re,u(r)?`height:${u(r)}px`:"")},[()=>jt(),()=>yx(),()=>vn()]),Z(n,w),Ct(y)}Ln(["click"]);var TT=Pe("<div><!></div>"),fp=Pe("<span><!></span>"),AT=Pe('<div><div class="top air svelte-4m175e"><!><!></div> <div class="esc svelte-4m175e"><!></div> <div class="band svelte-4m175e"><div class="track svelte-4m175e"></div> <span class="mark svelte-4m175e"></span></div> <div class="shelf svelte-4m175e"><!></div> <div class="deal air svelte-4m175e"><!><!><!><!></div> <div class="say air svelte-4m175e"><!></div></div>');function RT(n,e){Rt(e,!0);const t=8;let i=st(void 0),r=st($n(()=>Zd(e.set.prizes,es(),yo(e.set.prizes,es()),{length:t,tail:t}).strip)),s=st(t),a=st(null);const o=_e(Rn),l=_e(Xi),c=$=>`translate3d(calc(${-$} * var(--step)), 0, 0)`;async function f({row:$,run:re,sound:ve}){ke(a,null);const Ie=u(r).slice(u(s)-t,u(s)+t+1),Se=Zd(e.set.prizes,es(),{...$.prize,count:$.count,most:void 0},{lead:Ie,length:Ie.length+40,tail:t});ke(r,Se.strip),ke(s,t),await cr();const B=u(i).scrollWidth/u(r).length,le=Se.at+(Math.random()-.5)*.7,he=Em(ve);await re.move(u(i),[{transform:c(t)},{transform:c(le)}],{duration:5600,easing:$f,onframe:Me=>he(Math.round(-Tm(Me).m41/B))}),await re.move(u(i),[{transform:c(le)},{transform:c(Se.at)}],{duration:300}),ke(s,Se.at,!0),ke(a,$),await re.wait(250)}function d(){ke(a,null)}var h={play:f,reset:d},p=AT();let v;var x=J(p),m=J(x);oi(m,{get set(){return e.set},center:!0});var _=D(m);Hn(_,{});var y=D(x,2),w=J(y);jn(w,{});var S=D(y,2),A=J(S);_t(A,"--at:8"),ft(A,21,()=>u(r),$t,($,re,ve)=>{var Ie=TT();let Se;var B=J(Ie);{let le=_e(()=>Da(u(re),u(re).count,u(re).most)),he=_e(()=>yn()&&!(u(a)&&ve===u(s)));as(B,{get prize(){return u(re)},size:184,tall:1.14,get amount(){return u(le)},get hidden(){return u(he)},plain:!0})}He(()=>Se=it(Ie,1,"card svelte-4m175e",null,Se,{on:u(a)&&ve===u(s)})),Z($,Ie)}),Gt(A,$=>ke(i,$),()=>u(i));var T=D(S,2),g=J(T);{var E=$=>{var re=Yt(),ve=Mt(re);ft(ve,17,()=>u(l),$t,(Ie,Se,B)=>{var le=fp(),he=J(le);Qn(he,{get row(){return u(Se)},size:108}),Ci(1,le,()=>Fr,()=>({delay:B*30})),Z(Ie,le)}),Z($,re)},z=_e(()=>Fa()),C=$=>{var re=Yt(),ve=Mt(re);ft(ve,17,()=>u(o),Ie=>Ie.id,(Ie,Se)=>{var B=fp(),le=J(B);{let he=_e(()=>u(Se).gone||!u(Se).chance?u(Se).note:"");as(le,{get prize(){return u(Se).prize},size:108,get amount(){return u(Se).amount},get corner(){return u(Se).chance},get note(){return u(he)},get gone(){return u(Se).gone},get lock(){return u(Se)}})}Ci(1,B,()=>Fr),Z(Ie,B)}),Z($,re)},L=_e(()=>!yn());Ze(g,$=>{u(z)?$(E):u(L)&&$(C,1)})}an(T,$=>ss?.($));var k=D(T,2),U=J(k);_i(U,{});var F=D(U);ei(F,{});var O=D(F);ai(O,{});var K=D(O);Bn(K,{size:52,wide:250});var W=D(k,2),oe=J(W);return Gn(oe,{}),He($=>{v=it(p,1,"reel svelte-4m175e",null,v,{hit:u(a)}),_t(p,`--tone:${$??""}`)},[()=>u(a)?_n(u(a).prize):"var(--accent)"]),Z(n,p),Ct(h)}var CT=Pe('<div class="prize svelte-mnktss"><!> <span class="svelte-mnktss"><b> </b><small class="svelte-mnktss"> </small><em class="svelte-mnktss"> </em></span></div>'),PT=Pe('<li class="svelte-mnktss"><!><b class="svelte-mnktss"> </b><span class="svelte-mnktss"> </span></li>'),LT=Pe('<li><!><b> </b><span class="svelte-mnktss"> </span><!></li>'),IT=Pe('<div class="scratch svelte-mnktss"><div class="ticket svelte-mnktss"><div class="sheet svelte-mnktss"><div><!> <canvas></canvas></div></div> <div class="stub svelte-mnktss"><div class="row svelte-mnktss"><!><!></div> <!> <ul class="scroll svelte-mnktss"><!></ul> <!> <div class="row svelte-mnktss"><!><!></div> <!> <!></div></div></div>');function NT(n,e){Rt(e,!0);const t=18,i=9,r=.48;let s=st(void 0),a=st(void 0),o=st(null),l=st(!1),c=st(!1),f=null,d=new Set,h=null;const p=_e(()=>u(o)?Ur(u(o)):null),v=_e(()=>Rn().filter(q=>q.prize.kind!=="nothing")),x=_e(Xi);function m(){const q=window.devicePixelRatio||1,Q=u(a).width=Math.round(u(a).clientWidth*q),b=u(a).height=Math.round(u(a).clientHeight*q),N=u(a).getContext("2d"),ae=N.createLinearGradient(0,0,Q,b);for(const[Ee,ye]of[[0,"#2c374d"],[.28,"#55647f"],[.5,"#33405a"],[.76,"#62728f"],[1,"#2a3549"]])ae.addColorStop(Ee,ye);N.globalCompositeOperation="source-over",N.fillStyle=ae,N.fillRect(0,0,Q,b),N.strokeStyle="rgba(255, 255, 255, 0.07)",N.lineWidth=Math.max(1,b/120);for(let Ee=-b;Ee<Q;Ee+=b/9)N.beginPath(),N.moveTo(Ee,b),N.lineTo(Ee+b,0),N.stroke();N.fillStyle="#e8eef8",N.font=`600 ${Math.round(b/11)}px "Bai Jamjuree", "Noto Sans Thai", sans-serif`,N.textAlign="center",N.textBaseline="middle",N.fillText(rt("scratch_hint"),Q/2,b/2)}Ia(()=>{m(),document.fonts?.ready.then(()=>u(a)&&!u(o)&&m())});function _(q){const Q=u(a).getBoundingClientRect();return{x:(q.clientX-Q.left)/Q.width,y:(q.clientY-Q.top)/Q.height}}function y(q){if(!u(c))return;const{x:Q,y:b}=_(q),N=u(a).getContext("2d"),{width:ae,height:Ee}=u(a),ye=f??{x:Q,y:b};N.globalCompositeOperation="destination-out",N.lineCap="round",N.lineWidth=Ee*.24,N.beginPath(),N.moveTo(ye.x*ae,ye.y*Ee),N.lineTo(Q*ae+.01,b*Ee),N.stroke();const Ne=Math.ceil(Math.hypot((Q-ye.x)*t,(b-ye.y)*i))||1;for(let xe=0;xe<=Ne;xe++){const de=Math.floor((ye.x+(Q-ye.x)*xe/Ne)*t),ie=Math.floor((ye.y+(b-ye.y)*xe/Ne)*i);for(const se of[-1,0,1])de>=0&&de<t&&ie+se>=0&&ie+se<i&&d.add(de+(ie+se)*t)}f={x:Q,y:b},d.size>=t*i*r&&h.run.release()}async function w({row:q,run:Q,sound:b}){h={run:Q},u(o)&&await Q.move(u(s),[{transform:"translate(0px, 0px) rotate(0deg)",opacity:1},{transform:"translate(-160px, 60px) rotate(-9deg)",opacity:0}],{duration:260}),ke(o,q),ke(l,!1),d=new Set,f=null,await cr(),m(),b("flip"),await Q.move(u(s),[{transform:"translate(180px, 40px) rotate(8deg)",opacity:0},{transform:"translate(0px, 0px) rotate(0deg)",opacity:1}],{duration:460}),ke(c,!0),Y.holding=!0,await Q.hold(),Y.holding=!1,ke(c,!1),ke(l,!0),await Q.wait(350)}async function S(){ke(o,null),ke(l,!1),await cr(),m()}var A={play:w,reset:S},T=IT();An("pointerup",$i,()=>f=null);var g=J(T),E=J(g),z=J(E);let C;var L=J(z);{var k=q=>{var Q=CT(),b=J(Q);en(b,{get prize(){return u(o).prize},size:210});var N=D(b,2),ae=J(N);let Ee;var ye=Xe(ae,!0),Ne=D(ae),xe=Xe(Ne,!0),de=D(Ne),ie=Xe(de,!0);He(()=>{Ee=it(ae,1,"svelte-mnktss",null,Ee,{money:u(o).prize.kind==="account"}),We(ye,u(p).amount||u(p).title),We(xe,u(p).blank?u(p).title:u(o).prize.label),We(ie,u(p).rank)}),Z(q,Q)};Ze(L,q=>{u(o)&&q(k)})}var U=D(L,2);let F;Gt(U,q=>ke(a,q),()=>u(a)),Gt(E,q=>ke(s,q),()=>u(s));var O=D(E,2),K=J(O),W=J(K);oi(W,{get set(){return e.set},about:!1});var oe=D(W);jn(oe,{});var $=D(K,2);Hn($,{});var re=D($,2),ve=J(re);{var Ie=q=>{var Q=Yt(),b=Mt(Q);ft(b,17,()=>u(x),$t,(N,ae)=>{const Ee=_e(()=>Ur(u(ae)));var ye=PT(),Ne=J(ye);en(Ne,{get prize(){return u(ae).prize},size:34});var xe=D(Ne),de=Xe(xe,!0),ie=D(xe),se=Xe(ie,!0);He(()=>{_t(ye,`--own:${u(Ee).tone??""}`),We(de,u(Ee).blank?u(Ee).title:u(ae).prize.label),We(se,u(ae).times>1?`x${u(ae).times}`:u(Ee).amount)}),Z(N,ye)}),Z(q,Q)},Se=_e(()=>Fa()),B=q=>{var Q=Yt(),b=Mt(Q);ft(b,17,()=>u(v),N=>N.id,(N,ae)=>{var Ee=LT();let ye;var Ne=J(Ee);en(Ne,{get prize(){return u(ae).prize},size:34});var xe=D(Ne);let de;var ie=Xe(xe,!0),se=D(xe),I=Xe(se,!0),Ae=D(se);ks(Ae,{get g(){return u(ae)},size:24}),He(()=>{_t(Ee,`--own:${u(ae).tone??""}`),ye=it(Ee,1,"svelte-mnktss",null,ye,{gone:u(ae).gone}),de=it(xe,1,"svelte-mnktss",null,de,{money:u(ae).prize.kind==="account"}),We(ie,u(ae).prize.kind==="account"?u(ae).amount:`${u(ae).prize.label} ${u(ae).amount}`),We(I,u(ae).gone?u(ae).note:u(ae).chance||u(ae).note)}),Z(N,Ee)}),Z(q,Q)},le=_e(()=>!yn());Ze(ve,q=>{u(Se)?q(Ie):u(le)&&q(B,1)})}an(re,q=>ur?.(q));var he=D(re,2);_i(he,{});var Me=D(he,2),H=J(Me);ei(H,{});var ee=D(H);ai(ee,{width:176});var X=D(Me,2);Gn(X,{});var ne=D(X,2);return Bn(ne,{size:54,wide:180}),He(()=>{C=it(z,1,"field svelte-mnktss",null,C,{clear:u(l)}),_t(z,`--own:${u(p)?.tone??"transparent"??""}`),F=it(U,1,"svelte-mnktss",null,F,{ready:u(c)})}),sn("pointerdown",U,y),sn("pointermove",U,q=>q.buttons&&y(q)),Z(n,T),Ct(A)}Ln(["pointerdown","pointermove"]);var DT=Pe('<small class="svelte-1xnu64i"><!> </small>'),UT=Pe("<em> </em>"),FT=Pe('<small class="svelte-1xnu64i"> </small>'),OT=Pe('<small class="ends svelte-1xnu64i"> </small>'),zT=Pe('<span class="less svelte-1xnu64i"> </span>'),kT=Pe('<button type="button"><span class="light svelte-1xnu64i"></span> <span class="stand svelte-1xnu64i"><!><!></span> <span class="tag svelte-1xnu64i"><b class="svelte-1xnu64i"> </b> <!> <!></span> <!></button>'),BT=Pe('<span class="blank svelte-1xnu64i"><span class="tag svelte-1xnu64i"></span></span>'),GT=Pe('<section class="svelte-1xnu64i"><h3 class="air svelte-1xnu64i"> <!></h3> <div class="board svelte-1xnu64i"><!> <!></div></section>'),HT=Pe('<span class="note svelte-1xnu64i"> </span>'),VT=Pe('<div class="show svelte-1xnu64i"><span class="halo svelte-1xnu64i"></span> <div class="hero svelte-1xnu64i"><!></div> <small class="rank svelte-1xnu64i"> </small> <b class="svelte-1xnu64i"> </b> <p class="svelte-1xnu64i"> </p> <!></div>'),WT=Pe("<!> <!> <!>",1),XT=Pe('<div class="show empty svelte-1xnu64i"><!><p class="svelte-1xnu64i"> </p></div>'),qT=Pe('<div class="shop svelte-1xnu64i"><div class="top air svelte-1xnu64i"><!><!><!><!></div> <div class="shelves scroll svelte-1xnu64i"></div> <aside class="air svelte-1xnu64i"><!> <!> <div class="say svelte-1xnu64i"><!></div></aside></div>');function YT(n,e){Rt(e,!0);let t=st(void 0);const i=_e(()=>Rn().sort((C,L)=>C.place-L.place)),r=_e(()=>rt("shelf")),s=_e(()=>[{key:"turn",label:u(r)[e.set.rotate?.every]??u(r).now,clock:e.set.rotate?bm():null,things:e.set.rotate?u(i).filter(C=>!C.prize.fixed&&!C.prize.timed):[]},{key:"timed",label:u(r).timed,clock:null,things:u(i).filter(C=>C.prize.timed)},{key:"fixed",label:u(r).fixed,clock:null,things:u(i).filter(C=>!C.prize.timed&&(C.prize.fixed||!e.set.rotate))}].filter(C=>C.things.length>0)),a=4,o=C=>Array.from({length:(a-C%a)%a}),l=_e(()=>u(i).find(C=>Y.picks.includes(C.place)));let c=null;Tn(()=>{if(Y.picks.length>0)c=Y.picks[0];else if(Y.phase==="rest"){const C=u(i).find(L=>L.place===c)??u(i).find(L=>L.can);C&&(Y.picks=[C.place])}});async function f({run:C,sound:L}){L("flip"),await C.move(u(t),[{transform:"translateY(0px) scale(1)"},{transform:"translateY(-18px) scale(1.14)",offset:.45},{transform:"translateY(0px) scale(1)"}],{duration:620,easing:Kf})}var d={play:f},h=qT(),p=J(h),v=J(p);oi(v,{get set(){return e.set}});var x=D(v);Hn(x,{});var m=D(x);Fv(m,{});var _=D(m);jn(_,{});var y=D(p,2);ft(y,21,()=>u(s),C=>C.key,(C,L)=>{var k=GT(),U=J(k),F=J(U),O=D(F);{var K=re=>{var ve=DT(),Ie=J(ve);vi(Ie,{name:"clock",size:15});var Se=D(Ie,1,!0);He(B=>We(Se,B),[()=>Qt(rt("changes"),Xl(u(L).clock,Y.locale))]),Z(re,ve)};Ze(O,re=>{u(L).clock!=null&&re(K)})}var W=D(U,2),oe=J(W);ft(oe,17,()=>u(L).things,re=>re.id,(re,ve)=>{const Ie=_e(()=>Y.picks.includes(u(ve).place));var Se=kT();let B;var le=D(J(Se),2),he=J(le);en(he,{get prize(){return u(ve).prize},size:118});var Me=D(he);{var H=Ne=>{var xe=UT();let de;var ie=Xe(xe,!0);He(()=>{de=it(xe,1,"svelte-1xnu64i",null,de,{money:u(ve).prize.kind==="account"}),We(ie,u(ve).amount)}),Z(Ne,xe)};Ze(Me,Ne=>{u(ve).amount&&Ne(H)})}var ee=D(le,2),X=J(ee),ne=Xe(X,!0),q=D(X,2);{var Q=Ne=>{yc(Ne,{get prices(){return u(ve).prices},size:23})},b=Ne=>{var xe=FT(),de=Xe(xe,!0);He(()=>We(de,u(ve).note)),Z(Ne,xe)};Ze(q,Ne=>{u(ve).can?Ne(Q):Ne(b,-1)})}var N=D(q,2);{var ae=Ne=>{var xe=OT(),de=Xe(xe,!0);He(ie=>We(de,ie),[()=>Qt(rt("ends"),Xl(u(ve).ends,Y.locale))]),Z(Ne,xe)};Ze(N,Ne=>{u(ve).ends!=null&&Ne(ae)})}var Ee=D(ee,2);{var ye=Ne=>{var xe=zT(),de=Xe(xe);He(()=>We(de,`-${u(ve).off??""}%`)),Z(Ne,xe)};Ze(Ee,Ne=>{u(ve).off&&Ne(ye)})}He(Ne=>{Bt(Se,"aria-pressed",u(Ie)),Se.disabled=Ne,_t(Se,`--own:${u(ve).tone??""}`),B=it(Se,1,"svelte-1xnu64i",null,B,{on:u(Ie),off:!u(ve).can}),We(ne,u(ve).prize.label)},[()=>jt()]),sn("click",Se,()=>Zf(u(ve).place)),Z(re,Se)});var $=D(oe,2);ft($,17,()=>o(u(L).things.length),$t,(re,ve)=>{var Ie=BT();Z(re,Ie)}),He(()=>We(F,u(L).label)),Z(C,k)}),an(y,C=>ur?.(C));var w=D(y,2),S=J(w);{var A=C=>{var L=WT(),k=Mt(L);dc(k,()=>u(l).id,O=>{var K=VT(),W=D(J(K),2),oe=J(W);en(oe,{get prize(){return u(l).prize},size:290}),Gt(W,H=>ke(t,H),()=>u(t));var $=D(W,2),re=Xe($,!0),ve=D($,2),Ie=Xe(ve),Se=D(ve,2),B=Xe(Se,!0),le=D(Se,2);{var he=H=>{var ee=HT(),X=Xe(ee,!0);He(()=>We(X,u(l).note)),Z(H,ee)},Me=_e(()=>u(l).note&&u(l).note!==xa(Y.rarities,u(l).prize.rarity).label);Ze(le,H=>{u(Me)&&H(he)})}He(H=>{_t(K,`--own:${u(l).tone??""}`),We(re,H),We(Ie,`${u(l).prize.label??""} ${u(l).amount??""}`),We(B,u(l).prize.description??"")},[()=>xa(Y.rarities,u(l).prize.rarity).label]),Ci(1,K,()=>Fr),Z(O,K)});var U=D(k,2);ei(U,{column:!0});var F=D(U,2);ai(F,{width:260}),Z(C,L)},T=C=>{var L=XT(),k=J(L);vi(k,{name:"bag",size:64});var U=D(k),F=Xe(U,!0);He(()=>We(F,e.set.description??"")),Z(C,L)};Ze(S,C=>{u(l)?C(A):C(T,-1)})}var g=D(S,2);Bn(g,{size:58,wide:260});var E=D(g,2),z=J(E);return Gn(z,{}),Z(n,h),Ct(d)}Ln(["click"]);var ZT=Pe('<span><i class="svelte-1v2k81m"></i> <span class="svelte-1v2k81m"><b class="svelte-1v2k81m"> </b><small class="svelte-1v2k81m"> </small></span> <!></span>'),JT=Pe("<div><!> <b> </b></div>"),KT=Pe('<div class="drum svelte-1v2k81m"><div class="track svelte-1v2k81m"></div></div>'),$T=Pe('<span class="svelte-1v2k81m"><small class="svelte-1v2k81m"> </small><b> </b></span> <span class="svelte-1v2k81m"><small class="svelte-1v2k81m"> </small><b> </b></span>',1),QT=Pe('<div><div class="unit svelte-1v2k81m"><div class="cap svelte-1v2k81m"><!><!><!></div> <div class="pays svelte-1v2k81m"><!></div> <div class="windows svelte-1v2k81m"><!> <span class="payline svelte-1v2k81m"></span> <div class="arm svelte-1v2k81m"><span class="lever svelte-1v2k81m"><i class="svelte-1v2k81m"></i></span><span class="socket svelte-1v2k81m"></span></div></div> <div class="meters svelte-1v2k81m"><!> <span><small class="svelte-1v2k81m"> </small><b class="svelte-1v2k81m"> </b></span></div> <div class="desk svelte-1v2k81m"><!><div class="note svelte-1v2k81m"><!><!></div><!></div></div></div>');function jT(n,e){Rt(e,!0);const t=$n(()=>e.set.slot?.reels??3),i=$n(()=>e.set.slot?.rows??1),r=()=>yo(e.set.prizes,es()),s=b=>Array.from({length:b},r);let a=st(Array.from({length:t},()=>s(i))),o=di([]),l=st(void 0),c=st(null);const f=_e(()=>Rn().filter(b=>b.prize.kind!=="nothing")),d=_e(Xi),h=_e(()=>u(d).length?Ur(u(d)[0]):null),p=_e(()=>Yf()[0]);async function v({row:b,run:N,sound:ae}){ke(c,null);const Ee={...b.prize,count:b.count,most:void 0},Ne=ox(e.set.prizes,Ee,t).map(xe=>i===3?[r(),xe,r()]:[xe]);ke(a,u(a).map((xe,de)=>[...Ne[de],...s(16+de*8),...xe.slice(0,i)])),N.move(u(l),[{transform:"scaleY(1)"},{transform:"scaleY(-0.72)"},{transform:"scaleY(1)"}],{duration:700}),await cr(),await Promise.all(o.map(async(xe,de)=>{await N.move(xe,[{transform:`translate3d(0, calc(${i-u(a)[de].length} * var(--cell)), 0)`},{transform:"translate3d(0, 0, 0)"}],{duration:1700+de*620,easing:$f}),ae("tick")})),ke(a,Ne),b.prize.kind!=="nothing"&&ke(c,Ee),await N.wait(u(c)?650:350)}function x(){ke(c,null)}var m={play:v,reset:x},_=QT();let y;var w=J(_),S=J(w),A=J(S);oi(A,{get set(){return e.set}});var T=D(A);Hn(T,{});var g=D(T);jn(g,{});var E=D(S,2),z=J(E);{var C=b=>{var N=Yt(),ae=Mt(N);ft(ae,17,()=>u(d),$t,(Ee,ye)=>{Qn(Ee,{get row(){return u(ye)},size:92})}),Z(b,N)},L=_e(()=>Fa()),k=b=>{var N=Yt(),ae=Mt(N);ft(ae,17,()=>u(f),Ee=>Ee.id,(Ee,ye)=>{var Ne=ZT();let xe;var de=J(Ne);ft(de,21,()=>Array(t),$t,(fe,Je)=>{en(fe,{get prize(){return u(ye).prize},size:27})});var ie=D(de,2),se=J(ie),I=Xe(se,!0),Ae=D(se),we=Xe(Ae,!0),Re=D(ie,2);ks(Re,{get g(){return u(ye)},size:22}),He(()=>{xe=it(Ne,1,"pay svelte-1v2k81m",null,xe,{gone:u(ye).gone}),_t(Ne,`--own:${u(ye).tone??""}`),We(I,u(ye).amount||u(ye).prize.label),We(we,u(ye).gone?u(ye).note:u(ye).chance||u(ye).note)}),Z(Ee,Ne)}),Z(b,N)},U=_e(()=>!yn());Ze(z,b=>{u(L)?b(C):u(U)&&b(k,1)})}an(E,b=>ss?.(b));var F=D(E,2),O=J(F);ft(O,17,()=>u(a),$t,(b,N,ae)=>{var Ee=KT(),ye=J(Ee);ft(ye,21,()=>u(N),$t,(Ne,xe,de)=>{var ie=JT();let se;var I=J(ie);{let fe=_e(()=>i===3?84:150),Je=_e(()=>yn()&&!vn());en(I,{get prize(){return u(xe)},get size(){return u(fe)},get hidden(){return u(Je)}})}var Ae=D(I,2);let we;var Re=Xe(Ae,!0);He(fe=>{se=it(ie,1,"cell svelte-1v2k81m",null,se,{line:de===(i===3?1:0)}),we=it(Ae,1,"svelte-1v2k81m",null,we,{money:u(xe).kind==="account"}),We(Re,fe)},[()=>yn()&&!vn()?"":Da(u(xe),u(xe).count,u(xe).most)||(u(xe).kind==="nothing"?"":u(xe).label)]),Z(Ne,ie)}),Gt(ye,(Ne,xe)=>o[xe]=Ne,Ne=>o?.[Ne],()=>[ae]),Z(b,Ee)});var K=D(O,4),W=J(K);Gt(W,b=>ke(l,b),()=>u(l));var oe=D(F,2),$=J(oe);{var re=b=>{var N=$T(),ae=Mt(N),Ee=J(ae),ye=Xe(Ee,!0),Ne=D(Ee);let xe;var de=Xe(Ne,!0),ie=D(ae,2),se=J(ie),I=Xe(se,!0),Ae=D(se);let we;var Re=Xe(Ae,!0);He((fe,Je,qe,Ke)=>{We(ye,fe),xe=it(Ne,1,"svelte-1v2k81m",null,xe,{money:u(p)?.thing.kind==="account",lacking:u(p)?.lacking}),We(de,Je),We(I,qe),we=it(Ae,1,"svelte-1v2k81m",null,we,{money:u(p)?.thing.kind==="account"}),We(Re,Ke)},[()=>rt("credit"),()=>u(p)?u(p).held:rt("free"),()=>rt("bet"),()=>u(p)?u(p).amount||u(p).label:rt("free")]),Z(b,N)},ve=_e(()=>!zs());Ze($,b=>{u(ve)&&b(re)})}var Ie=D($,2);let Se;var B=J(Ie),le=Xe(B,!0),he=D(B),Me=Xe(he,!0),H=D(oe,2),ee=J(H);ai(ee,{});var X=D(ee),ne=J(X);Gn(ne,{});var q=D(ne);_i(q,{});var Q=D(X);return Bn(Q,{size:58,wide:200}),He((b,N)=>{y=it(_,1,`slot rows-${i??""}`,"svelte-1v2k81m",y,{hit:u(c)}),_t(_,`--reels:${t??""};--tone:${b??""}`),Se=it(Ie,1,"win svelte-1v2k81m",null,Se,{lit:u(h)&&!u(h).blank}),_t(Ie,`--own:${u(h)?.tone??""}`),We(le,N),We(Me,u(h)?u(h).blank?u(h).title:u(h).amount||u(h).title:"")},[()=>u(c)?_n(u(c)):"var(--accent)",()=>rt("win")]),Z(n,_),Ct(m)}var eA=Pe('<div class="tag svelte-16m8ovr"><!></div>'),tA=Pe('<div class="side left svelte-16m8ovr"></div> <div class="side right svelte-16m8ovr"></div>',1),nA=ht('<g><rect x="193" y="82" width="14" height="250" rx="4" fill="url(#st-wood)"></rect><rect x="193" y="82" width="14" height="34" rx="4" fill="var(--accent)"></rect></g>'),iA=ht('<rect x="193" width="14" height="230" rx="4" fill="url(#st-wood)"></rect><rect x="193" width="14" height="22" rx="4" fill="#2a3448"></rect>',1),rA=ht("<g><!></g>"),sA=Pe('<small class="svelte-16m8ovr"> </small>'),aA=Pe('<section><!> <h2 class="svelte-16m8ovr"> </h2> <b> </b> <!></section>'),oA=Pe('<p class="svelte-16m8ovr"> </p>'),lA=Pe('<div><!> <div class="title air svelte-16m8ovr"><!><!></div> <svg viewBox="0 0 400 480" aria-hidden="true" class="svelte-16m8ovr"><defs><linearGradient id="st-cup" x1="0" x2="1"><stop offset="0" stop-color="#0a0d14"></stop><stop offset="0.26" stop-color="#36435e"></stop><stop offset="0.6" stop-color="#1a2131"></stop><stop offset="1" stop-color="#07090e"></stop></linearGradient><linearGradient id="st-edge" x1="0" x2="1"><stop offset="0" stop-color="#033450"></stop><stop offset="0.3" stop-color="#8fdcff"></stop><stop offset="0.6" stop-color="#0aaffb"></stop><stop offset="1" stop-color="#02283e"></stop></linearGradient><linearGradient id="st-wood" x1="0" x2="1"><stop offset="0" stop-color="#77839b"></stop><stop offset="0.45" stop-color="#e6ebf4"></stop><stop offset="1" stop-color="#6b768d"></stop></linearGradient></defs><g class="cup svelte-16m8ovr"><ellipse cx="200" cy="236" rx="74" ry="15" fill="#04060a"></ellipse><!><path d="M126 236c0 9 33 16 74 16s74-7 74-16l-8 208c0 11-29 19-66 19s-66-8-66-19z" fill="url(#st-cup)"></path><path d="M126 236c0 9 33 16 74 16s74-7 74-16l-.4 7c-3 9-34 15-73.600 15s-70.600-6-73.600-15z" fill="url(#st-edge)"></path><path d="M133.300 420c8 8 34 14 66.700 14s58.700-6 66.700-14l-.3 6c-8 8-34 14-66.400 14s-58.400-6-66.400-14z" fill="url(#st-edge)"></path></g></svg> <div class="hang svelte-16m8ovr"><div class="slip svelte-16m8ovr"><!> <!></div></div> <div class="give air svelte-16m8ovr"><!><!><!></div> <div class="keys air svelte-16m8ovr"><!><!></div> <div class="esc svelte-16m8ovr"><!></div></div>');function cA(n,e){Rt(e,!0);const t=(Me,H=Ls,ee=Ls)=>{var X=eA(),ne=J(X);{let q=_e(()=>H().gone||!H().chance?H().note:"");as(ne,{get prize(){return H().prize},size:150,tall:1.16,get amount(){return H().amount},get corner(){return H().chance},get note(){return u(q)},get gone(){return H().gone},get lock(){return H()}})}He(()=>_t(X,`--drop:${s[ee()%s.length]??""};--wait:${ee()*45}ms;--sway:${4+ee()%3}s`)),Z(Me,X)},i=[-15,-11,-7.5,-4,-.5,3,6.5,10.5,14.5],r=[18,4,26,10,0,22,8,28,14],s=[26,84,8,62,40,96,18];let a=st(void 0),o=st(void 0),l=st(void 0),c=st(null);const f=_e(Rn),d=_e(()=>Math.ceil(u(f).length/2)),h=_e(Xi),p=_e(()=>Fa()?u(h).slice(0,3):u(c)?[u(c)]:[]),v=_e(()=>u(h).length>3?u(h).slice(3):[]);async function x({row:Me,run:H,sound:ee}){u(c)&&await H.move(u(l),[{opacity:1,transform:"translateY(0px)"},{opacity:0,transform:"translateY(-60px)"}],{duration:220}),ke(c,null),u(o).style.transform="",u(o).style.opacity="1";for(let X=0;X<3;X++)ee("tick"),await H.move(u(a),[{transform:"rotate(0deg)"},{transform:"rotate(-10deg)"},{transform:"rotate(9deg)"},{transform:"rotate(0deg)"}],{duration:520,easing:Qf});await H.move(u(o),[{transform:"translateY(0px)"},{transform:"translateY(-150px)"}],{duration:560}),ee("flip"),ke(c,Me),await Promise.all([H.move(u(o),[{transform:"translateY(-150px)",opacity:1},{transform:"translateY(-260px)",opacity:0}],{duration:320}),H.move(u(l),[{opacity:1,transform:"translateY(-105%)"},{opacity:1,transform:"translateY(0px)"}],{duration:900})])}async function m(){ke(c,null),u(l).style.opacity="0",u(o).style.transform="",u(o).style.opacity="1"}var _={play:x,reset:m},y=lA();let w;var S=J(y);{var A=Me=>{var H=tA(),ee=Mt(H);ft(ee,23,()=>u(f).slice(0,u(d)),ne=>ne.id,(ne,q,Q)=>{t(ne,()=>u(q),()=>u(Q))}),an(ee,ne=>ss?.(ne));var X=D(ee,2);ft(X,23,()=>u(f).slice(u(d)),ne=>ne.id,(ne,q,Q)=>{t(ne,()=>u(q),()=>u(Q)+3)}),an(X,ne=>ss?.(ne)),Z(Me,H)},T=_e(()=>!yn());Ze(S,Me=>{u(T)&&Me(A)})}var g=D(S,2),E=J(g);oi(E,{get set(){return e.set},center:!0});var z=D(E);Hn(z,{});var C=D(g,2),L=D(J(C)),k=D(J(L));ft(k,17,()=>i,$t,(Me,H,ee)=>{var X=rA(),ne=J(X);{var q=b=>{var N=nA();Gt(N,ae=>ke(o,ae),()=>u(o)),Z(b,N)},Q=b=>{var N=iA(),ae=Mt(N),Ee=D(ae);He(()=>{Bt(ae,"y",96+r[ee]),Bt(Ee,"y",96+r[ee])}),Z(b,N)};Ze(ne,b=>{ee===4?b(q):b(Q,-1)})}He(()=>Bt(X,"transform",`rotate(${u(H)??""} 200 440)`)),Z(Me,X)}),Gt(L,Me=>ke(a,Me),()=>u(a));var U=D(C,2),F=J(U),O=J(F);ft(O,17,()=>u(p),$t,(Me,H)=>{const ee=_e(()=>Ur(u(H)));var X=aA();let ne;var q=J(X);{var Q=de=>{{let ie=_e(()=>u(p).length>1?88:190);en(de,{get prize(){return u(H).prize},get size(){return u(ie)}})}};Ze(q,de=>{u(ee).blank||de(Q)})}var b=D(q,2),N=Xe(b,!0),ae=D(b,2);let Ee;var ye=Xe(ae,!0),Ne=D(ae,2);{var xe=de=>{var ie=sA(),se=Xe(ie,!0);He(()=>We(se,u(ee).rank)),Z(de,ie)};Ze(Ne,de=>{u(p).length===1&&de(xe)})}He(()=>{_t(X,`--own:${u(ee).tone??""}`),ne=it(X,1,"svelte-16m8ovr",null,ne,{tight:u(p).length>1}),We(N,u(ee).blank?u(H).prize.label:u(ee).title),Ee=it(ae,1,"svelte-16m8ovr",null,Ee,{money:u(H).prize.kind==="account"}),We(ye,u(ee).blank?u(ee).title:u(ee).amount)}),Z(Me,X)});var K=D(O,2);{var W=Me=>{var H=oA(),ee=Xe(H,!0);He(X=>We(ee,X),[()=>u(v).map(X=>{const ne=Ur(X);return`${ne.title} ${ne.amount}`}).join(", ")]),Z(Me,H)};Ze(K,Me=>{u(v).length&&Me(W)})}Gt(F,Me=>ke(l,Me),()=>u(l));var oe=D(U,2),$=J(oe);_i($,{});var re=D($);ei(re,{});var ve=D(re);ai(ve,{});var Ie=D(oe,2),Se=J(Ie);Bn(Se,{size:58,wide:170});var B=D(Se);Gn(B,{});var le=D(Ie,2),he=J(le);return jn(he,{}),He(()=>w=it(y,1,"sticks svelte-16m8ovr",null,w,{read:!!u(c)})),Z(n,y),Ct(_)}var uA=ht('<g><path></path><path class="lit svelte-1jl7njn"></path><path fill="var(--own)"></path></g>'),fA=ht('<line y1="-20" y2="-100" stroke="rgba(255,255,255,0.13)" stroke-width="0.2"></line>'),dA=Pe('<small class="svelte-1jl7njn"> </small>'),hA=Pe("<b> </b> <!> <!>",1),pA=Pe("<div><!> <!></div>"),mA=Pe('<div class="loot svelte-1jl7njn"></div>'),vA=Pe('<div><span class="glow svelte-1jl7njn"></span> <div class="round svelte-1jl7njn"><div class="disc svelte-1jl7njn"><svg viewBox="-100 -100 200 200" aria-hidden="true" class="svelte-1jl7njn"><!><!></svg> <!></div></div> <span class="pin svelte-1jl7njn"></span> <div class="hub glass svelte-1jl7njn"><!><!><!></div> <div class="top air svelte-1jl7njn"><!><!></div> <div class="esc svelte-1jl7njn"><!></div> <div class="count air svelte-1jl7njn"><!><!></div> <!></div>');function _A(n,e){Rt(e,!0);const t=_e(()=>cx(e.set.prizes,10)),i=_e(()=>360/u(t).length),r=_e(()=>Math.max(44,Math.min(104,Math.PI*2*560/u(t).length-34))),s=_e(es),a=_e(()=>new Map(Rn().map(le=>[le.prize.id,le]))),o=_e(()=>yn()&&!vn()),l=_e(Xi),c=_e(()=>u(l).length>0&&!(u(l).length===1&&u(l)[0].prize.kind==="nothing"));let f=st(void 0),d=st(void 0),h=0,p=st(-1);function v(le,he=0,Me=100){const H=(q,Q)=>`${(Q*Math.sin(q*Math.PI/180)).toFixed(3)} ${(-Q*Math.cos(q*Math.PI/180)).toFixed(3)}`,ee=le*u(i),X=ee+u(i),ne=u(i)>180?1:0;return`M${H(ee,he)}L${H(ee,Me)}A${Me} ${Me} 0 ${ne} 1 ${H(X,Me)}L${H(X,he)}A${he} ${he} 0 ${ne} 0 ${H(ee,he)}z`}async function x({row:le,run:he,sound:Me}){ke(p,-1);const H=u(t).map((Q,b)=>Q.id===le.top?b:-1).filter(Q=>Q>=0),ee=H[Math.floor(Math.random()*H.length)]??0,X=-(ee+.5)*u(i)+(Math.random()-.5)*u(i)*.7,ne=h+360*6+((X-h)%360+360)%360,q=Em(Q=>{Me(Q),u(d)?.animate([{transform:"rotate(-13deg)"},{transform:"rotate(0deg)"}],{duration:130,easing:"ease-out"})});await he.move(u(f),[{transform:`rotate(${h}deg)`},{transform:`rotate(${ne}deg)`}],{duration:6400,easing:$f,onframe:Q=>{const b=Tm(Q);q(Math.floor((Math.atan2(b.b,b.a)*180/Math.PI+360)/u(i)))}}),h=ne%360,u(f).style.transform=`rotate(${h}deg)`,ke(p,ee,!0),await he.wait(700)}function m(){ke(p,-1)}var _={play:x,reset:m},y=vA();let w;var S=D(J(y),2),A=J(S),T=J(A),g=J(T);ft(g,17,()=>u(t),$t,(le,he,Me)=>{var H=uA();let ee;var X=J(H);Bt(X,"fill",Me%2?"#0c1018":"#151b29");var ne=D(X),q=D(ne);He((Q,b,N,ae)=>{ee=it(H,0,"part svelte-1jl7njn",null,ee,{on:Me===u(p)}),_t(H,`--own:${Q??""}`),Bt(X,"d",b),Bt(ne,"d",N),Bt(q,"d",ae)},[()=>u(o)?"#39445b":_n(u(he)),()=>v(Me,20,97.4),()=>v(Me,20,97.4),()=>v(Me,97.4,100)]),Z(le,H)});var E=D(g);ft(E,17,()=>u(t),$t,(le,he,Me)=>{var H=fA();He(()=>Bt(H,"transform",`rotate(${Me*u(i)})`)),Z(le,H)});var z=D(T,2);ft(z,17,()=>u(t),$t,(le,he,Me)=>{var H=pA();let ee;var X=J(H);en(X,{get prize(){return u(he)},get size(){return u(r)},get hidden(){return u(o)}});var ne=D(X,2);{var q=Q=>{var b=hA(),N=Mt(b);let ae;var Ee=Xe(N,!0),ye=D(N,2);{var Ne=I=>{var Ae=dA(),we=Xe(Ae,!0);He(Re=>We(we,Re),[()=>_m(u(s).get(u(he).id))]),Z(I,Ae)},xe=_e(()=>!e.set.hideChances&&u(s).has(u(he).id));Ze(ye,I=>{u(xe)&&I(Ne)})}var de=D(ye,2);{var ie=I=>{{let Ae=_e(()=>u(a).get(u(he).id));ks(I,{get g(){return u(Ae)}})}},se=_e(()=>u(a).get(u(he).id));Ze(de,I=>{u(se)&&I(ie)})}He(I=>{ae=it(N,1,"svelte-1jl7njn",null,ae,{money:u(he).kind==="account"}),We(Ee,I)},[()=>Da(u(he),u(he).count,u(he).most)||u(he).label]),Z(Q,b)};Ze(ne,Q=>{u(o)||Q(q)})}He(()=>{ee=it(H,1,"spoke svelte-1jl7njn",null,ee,{on:Me===u(p)}),_t(H,`transform:rotate(${(Me+.5)*u(i)}deg)`)}),Z(le,H)}),Gt(A,le=>ke(f,le),()=>u(f));var C=D(S,2);Gt(C,le=>ke(d,le),()=>u(d));var L=D(C,2),k=J(L);ei(k,{size:34});var U=D(k);Bn(U,{size:56,wide:150});var F=D(U);Gn(F,{});var O=D(L,2),K=J(O);oi(K,{get set(){return e.set},center:!0});var W=D(K);Hn(W,{});var oe=D(O,2),$=J(oe);jn($,{});var re=D(oe,2),ve=J(re);ai(ve,{});var Ie=D(ve);_i(Ie,{});var Se=D(re,2);{var B=le=>{var he=mA();ft(he,21,()=>u(l),$t,(Me,H)=>{{let ee=_e(()=>u(l).length>7?104:u(l).length>4?132:176);Qn(Me,{get row(){return u(H)},get size(){return u(ee)}})}}),Ci(3,he,()=>Jf),Z(le,he)};Ze(Se,le=>{u(c)&&le(B)})}return He(le=>{w=it(y,1,"wheel svelte-1jl7njn",null,w,{hit:u(p)>=0,told:u(c)}),_t(y,`--size:${u(r)??""};--tone:${le??""}`)},[()=>u(p)>=0?_n(u(t)[u(p)]):"var(--accent)"]),Z(n,y),Ct(_)}let eo=null;function gA(){if(eo!==null)return eo;try{const n=document.createElement("canvas").getContext("webgl2");eo=!!n,n?.getExtension("WEBGL_lose_context")?.loseContext()}catch{eo=!1}return eo}const wl={accent:"--accent",success:"--ok",warning:"--warn",danger:"--red",text:"--text",panel:"--glass-panel",window:"--frame",backdrop:"--scrim"};function xA(n){const e=document.createElement("span");e.style.color=n,document.body.appendChild(e);const t=getComputedStyle(e).color.match(/[\d.]+/g);return e.remove(),t?t.slice(0,3).join(", "):null}function MA(n){if(!n||typeof n!="object")return;const e=document.documentElement.style;for(const i of["--ui-scale","--accent-rgb","--red-rgb",...Object.values(wl)])e.removeProperty(i);const t=Number(n.scale);t>0&&e.setProperty("--ui-scale",String(Math.min(2,Math.max(.5,t))));for(const[i,r]of Object.entries(n.colors||{}))if(!(!wl[i]||typeof r!="string"||!CSS.supports("color",r))&&(e.setProperty(wl[i],r),i==="accent"||i==="danger")){const s=xA(r);s&&e.setProperty(`${wl[i]}-rgb`,s)}}var yA=Pe("<div><!></div>"),SA=Pe('<button type="button"> </button>'),bA=Pe('<div class="devbar"><!> <button type="button">text</button></div>'),wA=Pe("<!> <!>",1);function EA(n,e){Rt(e,!0);const t={reel:RT,slot:jT,capsule:M2,wheel:_A,cards:I2,scratch:NT,sticks:cA,board:l1,box:g1,choose:V2,lootbox:sT,gate:j2,coin:Y2,panel:up,shop:YT,market:pT},i=["shop","market"],r=["lootbox","gate","coin","capsule"];let s=st(void 0),a=st(void 0),o=st(0),l=null,c=0,f=0,d=null,h=null;const p=_e(()=>Y.set),v=_e(()=>(!r.includes(u(p)?.style)||gA())&&t[u(p)?.style]||up),x=B=>Oi("sound",{name:B});Tn(()=>{if(!Y.shown)return;Pu();const B=setInterval(Pu,1e3);return()=>clearInterval(B)}),Tn(()=>{Y.set,Y.picks.join(),Y.set&&$n(vx)});async function m(){clearTimeout(f),Y.closing=!1,Y.shown=!0,await cr(),u(a)?.offsetWidth,Y.visible=!0}function _(B=!0,le=""){!Y.shown||Y.closing||(B&&Oi("close",{why:le}),c+=1,l?.skip(),clearTimeout(f),Y.closing=!0,Y.visible=!1,f=setTimeout(()=>{Y.closing=!1,Y.shown=!1},150))}let y=0,w=0,S=0,A=!1;function T(){y=performance.now(),A||px()}Tn(()=>{const B=Number(Y.idle)||1/0,le=Number(Y.time)||1/0;if(Math.min(B,le)===1/0||!Y.visible)return;if(jt()&&!Y.holding){const Me=performance.now();return()=>S+=performance.now()-Me}y=performance.now();const he=setInterval(()=>{const Me=performance.now(),H=Math.ceil(B-(Me-y)/1e3),ee=Math.ceil(le-(Me-w-S)/1e3),X=Math.min(H,ee);A=ee<=Math.min(10,le/2),X<=0?_(!0,ee<=0?"time":"idle"):(A||H<=Math.min(10,B/2))&&hx(X)},500);return()=>clearInterval(he)});function g(B){const le=!Y.shown||Y.closing;c+=1,l?.skip(),MA(B.look),dx(B),Kt.count=1,Kt.way=0,Kt.own=!1,ke(o,u(o)+1),A=!1,le&&(w=performance.now(),S=0,x("open")),m()}async function E(){if(jt())return;Y.phase="asking",Y.message=null;const B={count:Kt.count,picks:[...Y.picks],way:qf()};if(!Ts)return setTimeout(()=>F(Qg(d,B.count,B.picks,d.rank)),80);!(await Oi("open",B))?.ok&&Y.phase==="asking"&&(Y.phase="rest")}async function z(B){const le=Wt(B.results),he=ql(le);if(h=null,!Y.shown)return Oi("seen");if(!he)return Lu(B.state),Y.phase="rest",Ic(rt("nothing_title")),Oi("seen");await cr();const Me=++c;l?.skip(),l=d1(Y.options.speed),Y.results=le,Y.phase="playing",Y.message=null;const H=["reel","slot","capsule","wheel","scratch","sticks","coin"].includes(u(p).style),ee=le.filter(q=>u(p).prizes.some(Q=>Q.id===q.top)),X=H&&ee.length?ee:le;for(const q of H&&Y.options.each?X:[ql(X)]){try{await u(s)?.play({row:q,results:le,run:l,sound:x})}catch(Q){console.error(Q)}if(Me!==c)return}if(Y.holding=!1,d&&(d.state=B.state),Lu(B.state),h!==null&&(Y.state.waiting=h),Y.phase="won",x(he.prize.kind==="nothing"?"nothing":Wi(he.prize)?"rare":"won"),Oi("seen"),!i.includes(u(p).style)||Y.options.showOnly)return;const ne=Ma(le).map(Ur).map(q=>[q.title,q.amount].filter(Boolean).join(" "));L(),Ic(`${rt("you_got")} ${ne.join(", ")}`,"success")}let C=null;Tn(()=>{!Y.visible||Y.phase!=="rest"||!Mx()||C===Y.state||(C=Y.state,Oi("again"))});function L(){if(Y.options.showOnly)return _();Y.phase="rest",Y.results=[],Y.picks=[],Y.message=null,u(s)?.reset?.()}function k(B){jt()||(Y.state.lock=B,Oi("lock",{id:B}))}function U(B){jt()||(Ts?Oi("tab",{index:B}):W(B===2?"crown":"capsule"))}Object.assign(ji,{buy:E,skip:()=>l?.skip(),release:()=>l?.release(),done:L,take:()=>Oi("take"),lock:k,tab:U,close:()=>_()});function F(B){switch(B.action){case"open":return g(B);case"close":return _(!1);case"drawn":return z(B);case"held":return void(Y.held=B.held);case"waiting":return void(Y.state.waiting=h=B.count);case"refused":return void(Y.phase==="asking"&&(Y.phase="rest"));case"text":return Ic(B.text,B.kind)}}Tn(()=>qg(F));function O(B){B.key==="Escape"&&Y.shown&&_()}const K=new URLSearchParams(location.search);function W(B){d=$g(B,Number(K.get("many"))||0),d.rank=Number(K.get("rank"))||0,K.get("speed")&&(d.options.speed=Number(K.get("speed"))),K.has("pics")&&(d.images=d.vehicles=K.get("pics")),K.has("hide")&&(d.set.hidePrizes=!0),K.has("only")&&(d.options.showOnly=!0),K.has("each")&&(d.options.each=!0),g(d)}Ts||(W(K.get("set")||"reel"),K.has("play")&&setTimeout(()=>{Kt.count=Math.max(1,Number(K.get("play"))),u(p).kind==="pick"&&(Y.picks=[3]),E()},500));var oe=wA();An("keydown",$i,O),An("keydown",$i,T,!0),An("pointermove",$i,T),An("pointerdown",$i,T),An("wheel",$i,T);var $=Mt(oe);{var re=B=>{var le=Yt(),he=Mt(le);dc(he,()=>u(o),Me=>{var H=yA();let ee;var X=J(H);k_(X,()=>u(v),(ne,q)=>{Gt(q(ne,{get set(){return u(p)}}),Q=>ke(s,Q,!0),()=>u(s))}),Gt(H,ne=>ke(a,ne),()=>u(a)),He(()=>ee=it(H,1,`world w-${u(p).style??""} ${u(p).theme?`theme-${u(p).theme}`:""}`,null,ee,{"is-open":Y.visible,"is-closing":Y.closing})),Ci(1,H,()=>Fr),Z(Me,H)}),Z(B,le)};Ze($,B=>{Y.shown&&u(p)&&B(re)})}var ve=D($,2);{var Ie=B=>{var le=bA(),he=J(le);ft(he,16,()=>Kg,H=>H,(H,ee)=>{var X=SA(),ne=Xe(X,!0);He(()=>We(ne,ee)),sn("click",X,()=>W(ee)),Z(H,X)});var Me=D(he,2);sn("click",Me,()=>F({action:"text",text:"You need $200 more in Cash",kind:"error"})),Z(B,le)},Se=_e(()=>!Ts&&!K.has("bare"));Ze(ve,B=>{u(Se)&&B(Ie)})}Z(n,oe),Ct()}Ln(["click"]);R_(EA,{target:document.getElementById("app")});
