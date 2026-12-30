(function(){const e=document.createElement("link").relList;if(e&&e.supports&&e.supports("modulepreload"))return;for(const r of document.querySelectorAll('link[rel="modulepreload"]'))i(r);new MutationObserver(r=>{for(const s of r)if(s.type==="childList")for(const a of s.addedNodes)a.tagName==="LINK"&&a.rel==="modulepreload"&&i(a)}).observe(document,{childList:!0,subtree:!0});function t(r){const s={};return r.integrity&&(s.integrity=r.integrity),r.referrerPolicy&&(s.referrerPolicy=r.referrerPolicy),r.crossOrigin==="use-credentials"?s.credentials="include":r.crossOrigin==="anonymous"?s.credentials="omit":s.credentials="same-origin",s}function i(r){if(r.ep)return;r.ep=!0;const s=t(r);fetch(r.href,s)}})();const rm=!1;var sm=Array.isArray,eg=Array.prototype.indexOf,Xa=Array.prototype.includes,Tc=Array.from,am=Object.defineProperty,ls=Object.getOwnPropertyDescriptor,om=Object.getOwnPropertyDescriptors,tg=Object.prototype,ng=Array.prototype,td=Object.getPrototypeOf,ch=Object.isExtensible;function ig(n){return typeof n=="function"}const Ws=()=>{};function rg(n){return n()}function Fu(n){for(var e=0;e<n.length;e++)n[e]()}function sg(){var n,e,t=new Promise((i,r)=>{n=i,e=r});return{promise:t,resolve:n,reject:e}}const kt=2,Xs=4,Ac=8,ag=1<<24,Ui=16,pi=32,Ni=64,lm=128,nd=256,Dn=512,Ii=1024,Pn=2048,Pi=4096,Wn=8192,En=16384,Gr=32768,Co=1<<25,vs=65536,nc=1<<17,og=1<<18,Ko=1<<19,ni=1<<25,La=1<<21,us=1<<22,wi=1<<23,lg=1<<27,Oi=1<<26,Bs=Symbol("$state"),cm=Symbol("component"),cg=Symbol("legacy props"),um=Symbol("attributes"),zu=Symbol("class"),Bu=Symbol("style"),Gu=Symbol("text"),Vl=Symbol("form reset"),UC=Symbol("hmr anchor"),ug=1,fg=2,fm=4,dg=8,hg=16,pg=1,mg=2,vg=4,gg=8,_g=16,xg=1,yg=2,Mg=4,dm=1,hm={},jn=Symbol("uninitialized"),Sg="http://www.w3.org/1999/xhtml";function bg(){console.warn("https://svelte.dev/e/derived_inert")}function wg(){console.warn("https://svelte.dev/e/svelte_boundary_reset_noop")}function pm(n){return n===this.v}function mm(n,e){return n!=n?e==e:n!==e||n!==null&&typeof n=="object"||typeof n=="function"}function vm(n){return!mm(n,this.v)}function Eg(n){throw new Error("https://svelte.dev/e/lifecycle_outside_component")}function Tg(n,e,t){throw new Error("https://svelte.dev/e/each_key_duplicate")}function Ag(n){throw new Error("https://svelte.dev/e/effect_in_teardown")}function Rg(){throw new Error("https://svelte.dev/e/effect_in_unowned_derived")}function Cg(n){throw new Error("https://svelte.dev/e/effect_orphan")}function Pg(){throw new Error("https://svelte.dev/e/effect_update_depth_exceeded")}function gm(){throw new Error("https://svelte.dev/e/invalid_bundler_config")}function Lg(n){throw new Error("https://svelte.dev/e/props_invalid_value")}function Ng(){throw new Error("https://svelte.dev/e/state_descriptors_fixed")}function Ig(){throw new Error("https://svelte.dev/e/state_prototype_fixed")}function Dg(){throw new Error("https://svelte.dev/e/state_unsafe_mutation")}function Ug(){throw new Error("https://svelte.dev/e/svelte_boundary_reset_onerror")}let _m=!1,qa=!1,Og=!1,id=!1;function kg(){qa=!0}let ks=[];function xm(){var n=ks;ks=[],Fu(n)}function Po(n){if(ks.length===0&&!wo){var e=ks;queueMicrotask(()=>{e===ks&&xm()})}ks.push(n)}function Fg(){for(;ks.length>0;)xm()}const zg=-7169;function fi(n,e){n.f=n.f&zg|e}function Qo(n){(n.f&Dn)!==0||n.edges===null?fi(n,Ii):fi(n,Pi)}let fn=null;function ic(n){fn=n}function yt(n,e=!1,t){fn={p:fn,i:!1,c:null,e:null,s:n,x:null,r:qt,l:qa&&!e?{s:null,u:null,$:[]}:null}}function Mt(n){var e=fn,t=e.e;if(t!==null){e.e=null;for(var i of t)Dm(i)}return n!==void 0&&(e.x=n),e.i=!0,fn=e.p,rd(n)}function rd(n={}){return am(n,cm,{value:!0}),n}function Ya(){return!qa||fn!==null&&fn.l===null}let ym=null;function Bg(n,e,t,i){var r=e.map(Ya()?Na:sd);{i(r);return}}function Gg(n){for(;n.merged!==null;)n=n.merged;return n}function Na(n){var e=kt|Pn;return qt!==null&&(qt.f|=Ko),{ctx:fn,deps:null,dv:null,edges:null,effects:null,equals:pm,f:e,fn:n,reactions:null,rv:0,v:jn,wv:0,parent:qt,ac:null}}const uh=Symbol("obsolete");function oe(n){const e=Na(n);return Hm(e),e}function sd(n){const e=Na(n);return e.equals=vm,e}function Hg(n){var e=n.effects;if(e!==null){n.effects=null;for(var t=0;t<e.length;t+=1)Ki(e[t])}}function Rc(n){var e=qt,t=n.parent;if(!Kr&&t!==null&&n.v!==jn&&(t.f&(En|Wn))!==0)return bg(),Qo(n),n.v;gs(t);try{return Hg(n),qm(n)}finally{gs(e)}}function Lo(n){var e=n;if(md(e)){var t=si?.records,i=t?.get(e);i!==void 0&&lc(i.deps,i.dv)?(t.delete(e),Zm(e,i)):Rc(e)}}function rc(n){var e=Fs,t=e.get(n);if(t!==void 0||Di!==null&&(n.f&Dn)===0&&(t=w_(n),t!==void 0))return t;var i=Uo,r=si,s=$t.get(n),a=s??n,o=s===void 0?(n.f&Oi)!==0:s.assigned,l=r.get_record(n);return o&&!pd((l??n).deps,a.wv)?t=a:l!==void 0&&lc(l.deps,l.dv)?t=l:s===void 0&&!o&&n.dv!==null&&lc(n.deps,n.dv)?t=n:(Rc(n),t=r.records?.get(n)??n),(n.f&Dn)!==0?e.set(n,t):Di!==null&&E_(n,t,i),t}function Vg(n){if(n.effects!==null)for(const e of n.effects)(e.teardown||(e.f&lg)!==0)&&(e.teardown?.(),e.fn!==null&&(e.teardown=Ws),vd(e),ud(e))}function Mm(n){if(n.effects!==null)for(const e of n.effects)e.teardown&&e.fn!==null&&Oo(e)}let ds=null,ia=null,on=null,rl=null,mn=null;function Hu(n){mn=n}function sc(n){var e=mn={reverted_values:new Map(mn?.reverted_values),derived_cache:new Map,parent:mn};for(const[t,i]of n??[])e.reverted_values.set(t,i);return e}function Sm(n){for(var e=mn;e!==null;e=e.parent)e.reverted_values.delete(n),e.derived_cache.clear()}let $t=null,Fs=null,si=null,Vu=null;var Vc=new Set;let wo=!1,Eo=null,Wl=null;var fh=0,Ps=null,Wc=0;let Wg=1,Xc=null,dh=0;const Wu=[],ac=[];function Xg(n){for(let e=ac.length-1;e>=0;e--)n.wv>=ac[e]&&Wu[e].push(n)}class gr{id=Wg++;started=!1;linked=!0;prev=null;next=null;async_deriveds=new Map;current=new Map;previous=new Map;records=null;folded=[];#t=null;#o=null;#e=new Map;#i=[];#r=null;#s=new Map;#n=[];#a=new Set;#c=new Set;is_fork=!1;merged=null;merge_requests=new Set;#E=!1;#u=!1;constructor(){ia===null?ds=ia=this:(ia.next=this,this.prev=ia),ia=this}#p(){return!1}#d(e){return this.#a.has(e)||(e.f&ni)!==0&&!this.#c.has(e)}is_skipped(e){for(var t=e;t!==null;t=t.parent)if(this.#d(t))return!0;return!1}is_blocked_by(e,t=null){return!1}is_boundary_ready(e){return!0}skip_effect(e){this.#a.add(e),this.#c.delete(e)}unskip_effect(e){(this.#a.delete(e)||!this.#c.has(e)&&((e.f&ni)!==0||this.folded.some(t=>t.#a.has(e))))&&this.revalidate_branch(e),this.#c.add(e)}get has_skipped_branches(){return this.#a.size>0}unskip_new_effect(e){this.#c.add(e)}revalidate_branch(e){for(var t=e.first;t!==null;t=t.next){var i=t.f;(i&(En|Wn))===0&&!this.#d(t)&&((i&(pi|Ni|nc))===0&&t.fn!==null&&this.schedule(t,Pi),this.revalidate_branch(t))}}#m(e){var t=[];for(const a of this.#n)if(!((a.f&(En|Wn))!==0||(a.f&(Pn|Pi))===0)){for(var i=a,r=!1;i.parent!==null;){i=i.parent;var s=i.f;if((s&(Ni|pi))!==0){if(i.wv===e){r=!0;break}i.wv=e}}r||t.push(i)}return this.#n=[],t}#f(){for(var e=this;e!==null;)e=e.#y()}#y(){if(on=rl=this,this.#i.length>0){for(const M of this.#i){var e=this.#e.get(M)??0;e<=1?this.#e.delete(M):this.#e.set(M,e-1)}this.#i.length=0}if(mn?.derived_cache.clear(),this.started=!0,Xc=this.id,this.#s.size>0){for(const[M,T]of this.#s)this.#x(M,T);this.#s.clear()}this.activate();for(var t=Eo=[],i=[],r=Wl=[],s=dh+1;this.#n.length>0;){fh++>1e3&&(this.#h(),Zg());var a=++dh,o=this.#m(a);Wu.push(o),ac.push(a);try{for(let M=0;M<o.length;M++){var l=o[M];(l.f&En)===0&&this.#g(l,t,i,a)}}catch(M){const T=this.#p();if(T)this.#l(i),this.#l(t),this.#l(this.#n),this.#l(r);else{for(const S of this.#n)fi(S,Ii);for(const S of r)fi(S,Ii)}this.#n=[];for(const S of o)Xu(S,0);throw T||this.discard(),M}finally{Wu.pop(),ac.pop()}if(this.#n.length>0){for(const M of i)this.#n.push(M);for(const M of t)this.#n.push(M);i.length=0,t.length=0}}if(on=null,r.length>0){var u=gr.ensure();for(const M of r)(M.f&Ii)===0&&u.schedule(M,Pi)}if(Eo=null,Wl=null,this.merge_requests.size>0){const M=Array.from(this.merge_requests,Gg).filter(T=>T!==this&&T.linked&&!T.is_fork).sort((T,S)=>T.id-S.id);if(this.merge_requests.clear(),M.length>0){this.#l(i),this.#l(t);for(var f=this,d=M.length;d--;){var h=M[d];h!==f&&(h.#S(f),f=h)}return f}}if(this.#p()){this.#l(i),this.#l(t);for(const M of this.#a)Xu(M,s);return r.length>0?on:null}const p=this.#M();if(p)return this.#l(i),this.#l(t),p.#S(this),p;this.#w(!0),this.#b(this.#t);var g=sl,x=Ta;try{sl=!0;var m=hh(i);hh(t,m)}finally{sl=g,Ta=x}this.#r?.resolve();var _=on;if(this.#e.size===0&&(this.#n.length===0||_!==null)&&this.#h(),_!==null&&mn!==null)for(const[M,T]of mn.reverted_values)_.previous.get(M)?.wv!==T.wv&&mn.reverted_values.delete(M);return _}#v(e){}#g(e,t,i,r){e.wv=r-1;for(var s=e.first;s!==null;){var a=s.f,o=(a&(pi|Ni))!==0,l=o&&s.wv<r,u=l||(a&(Wn|nc))!==0||this.#d(s);if(!u&&s.fn!==null){o?(a&Ni)!==0&&(s.wv=r-1):(a&Xs)!==0?t.push(s):md(s)&&Oo(s);var f=s.first;if(f!==null){s=f;continue}}for(;s!==null;){var d=s.next;if(d!==null){s=d;break}s=s.parent}}}#M(){for(var e=this.prev;e!==null;e=e.prev)if(!e.is_fork&&this.#T(e))return e;return null}#T(e){for(const t of this.current.keys())if(e.current.has(t))return!0;return!1}#S(e){for(const i of e.merge_requests)this.merge_requests.add(i);e.merge_requests.clear();for(const[i,r]of e.current){if(!this.previous.has(i)){const s=e.previous.get(i);s&&this.previous.set(i,s)}this.current.set(i,r)}for(const[i,r]of e.async_deriveds){const s=this.async_deriveds.get(i);s&&s!==r&&r.promise.then(s.resolve,s.reject),this.async_deriveds.set(i,r)}for(const[i,r]of e.records??[])(i.f&Ui)===0&&(this.records?.get(i),(this.records??=new Map).set(i,r),e.records?.delete(i));if(e.async_deriveds.clear(),e.#e.size>0){for(const[i,r]of e.#e)this.#e.set(i,(this.#e.get(i)??0)+r);e.#e.clear()}if(e.#i.length>0){for(const i of e.#i)this.#i.push(i);e.#i.length=0}if(e.#s.size>0){for(const[i,r]of e.#s)this.#_(i,r);e.#s.clear()}const t=()=>e.discard();this.oncommit(t),this.ondiscard(t),e.merged=this,e.#h()}#_(e,t){(t===Pn||this.#s.get(e)!==Pn)&&this.#s.set(e,t)}#l(e){for(var t=0;t<e.length;t+=1){var i=e[t],r=i.f&(Pn|Pi);r!==0&&(this.#_(i,i.dv===null?Pi:r),fi(i,Ii))}}capture(e,t,i,r=!1,s=null){var a=this.previous.get(e),o=Qg(this,e);a===void 0&&(a=o?.previous.get(e),a===void 0&&(e.v!==jn||(e.f&(kt|us))===0)&&(a={v:e.v,wv:e.wv,e:(e.f&wi)!==0,assigned:(e.f&Oi)!==0}),a!==void 0&&this.previous.set(e,a)),Kr?Sm(e):a!==void 0&&(mn?.reverted_values.set(e,a),mn?.derived_cache.clear());var l={v:t,wv:i?e.wv:hd(),e:r,assigned:(e.f&kt)!==0,async:(e.f&us)!==0};this.current.set(e,l),sl&&(Ta??=new Set).add(e),$t?.set(e,l),i&&dd(),Fs?.delete(e),!this.is_fork&&o!==null&&o.previous.set(e,l),!this.is_fork&&!i&&o===null&&$g(e,l),i||(Ps=null,Wc=0,this.mark(e,Pn,s),Ps=null)}deactivate(){on=rl=$t=Fs=si=null}flush(){var e=sc(this.previous);try{if(this.#f(),Vc.size>0)for(const t of Vc)Vc.delete(t),t.linked&&!t.#u&&t.#f()}finally{fh=0,Vu=null,Eo=null,Wl=null,mn=e.parent,this.deactivate()}}discard(){this.#b(this.#o);for(const e of this.async_deriveds.values())e.reject(uh);this.#h(),this.#r?.resolve()}#A(){}commit_writes(){}increment(e){}decrement(e){}oncommit(e){(this.#t??=new Map).set(e,fs?.size?fs:null)}ondiscard(e){(this.#o??=new Map).set(e,fs?.size?fs:null)}#b(e){e===null||e.size===0||(Un(()=>{for(const[i,r]of e){if(r===null){i(this);continue}var t=sc();for(const[s,a]of r)t.reverted_values.has(s)&&t.reverted_values.set(s,a);try{i(this)}finally{mn=t.parent}}}),e.clear())}settled(){return(this.#r??=sg()).promise}static ensure(){if(on===null){const e=on=new gr;rl===null&&!wo&&Po(()=>{e.started||e.flush()})}return on}activate(){on=this,si=this,Xc!==this.id&&(Xc=null);{$t=Fs=null;return}}get_record(e){for(var t=this.records?.get(e),i=this.folded.length;t===void 0&&i--;)t=this.folded[i].records?.get(e);return t}mark(e,t,i=null){var r=e.reactions;if(r!==null){var s=Ya(),a=r.length;if(Wc+=a,Wc>1e5&&Ps===null&&(Ps=new Set),Ps!==null){if(Ps.has(e))return;Ps.add(e)}for(var o=0;o<a;o++){var l=r[o],u=l.f;if(!(!s&&l===qt)){var f=(u&Pn)===0;if((u&kt)!==0){f&&fi(l,t);var d=l;Fs?.delete(d),this.mark(d,Pi,i)}else if(f){var h=l;(u&Ui)!==0&&Cr!==null&&(fi(h,t),Cr.add(h)),i!==null?(fi(h,t),i.push(h)):this.schedule(h,t)}}}}}schedule(e,t){if(Vu=e,rl===this||!this.started&&!this.is_fork&&e===Bt){this.#x(e,t);return}if(!this.started&&!this.is_fork&&this.prev===null&&this.next===null&&si===null){this.#x(e,t);return}(e.f&La)===0&&(t=Pi),this.#_(e,t)}#x(e,t){(e.f&Pn)===0&&fi(e,t),this.#n.push(e)}#w(e=!1){var t=this.records;if(t!==null){this.records=null;for(const[r,s]of t)if((r.f&(kt|En))===0){var i=(r.f&us)!==0&&xh(s)&&!xh(r);if(e&&!i&&(Zm(r,s),(r.f&us)!==0))for(let a=ds;a!==null;a=a.next)a!==this&&!a.records?.has(r)&&a.async_deriveds.get(r)?.reject(uh);P_(r)}}}#R(){}#h(){if(this.linked){var e=this.prev,t=this.next;e===null?ds=t:e.next=t,t===null?ia=e:t.prev=e,this.linked=!1,this.#w()}}}let qg=null;function Yg(n){return Jg(n)}function Jg(n){var e=wo,t=si!==on?si:null;wo=!0;try{for(var i;;){if(Fg(),on===null)return i;on.flush()}}finally{wo=e,si=t}}function Zg(){try{Pg()}catch(n){Pc(n,Vu)}}var sl=!1,Ta=null;let Cr=null,fs=null;function Kg(n){if((n.f&(Xs|Gr))!==Xs)return!1;for(var e=n.b;e!==null;e=e.parent)if(e.is_pending)return e.defer_effect(n),!0;return!1}function hh(n,e=null){var t=n.length;if(t===0)return e;for(var i=0;i<t;){var r=n[i++];if((r.f&(En|Wn))===0&&!on?.is_skipped(r)&&!Kg(r)&&md(r)){Cr=new Set;var s=Do;if(Oo(r),r.edges===null&&r.first===null&&r.nodes===null&&r.teardown===null&&r.ac===null&&fd(r),Cr?.size>0){var a=mn;e!==null&&sc(e);var o=fs;fs=new Map(e);try{for(const u of Cr){if((u.f&(En|Wn))!==0||on?.is_skipped(u))continue;const f=[u];let d=u.parent;for(;d!==null;)Cr.has(d)&&(Cr.delete(d),f.push(d)),d=d.parent;for(let h=f.length-1;h>=0;h--){const p=f[h];(p.f&(En|Wn))!==0||on?.is_skipped(p)||Oo(p)}}}finally{fs=o,Cr?.clear(),mn=a}}if(Do!==s&&on!==null&&Ta!==null)for(const u of Ta){var l=on.current.get(u);l!==void 0&&l.wv>s&&(e??=new Map).set(u,l)}}Ta?.clear()}return Cr=null,e}function Qg(n,e){for(var t=n.next;t!==null&&(t.is_fork||!t.current.has(e));)t=t.next;return t}function $g(n,e){dd(),n.v=e.v,n.wv=e.wv,n.f=e.e?n.f|wi:n.f&~wi,(n.f&kt)!==0&&(n.f|=Oi,Qo(n))}function Xu(n,e){if(!(e!==0&&(n.f&pi)!==0&&n.wv<e)){fi(n,Ii);for(var t=n.first;t!==null;)Xu(t,e),t=t.next}}function No(n,e){var t={f:0,v:n,reactions:null,equals:pm,rv:0,wv:0};return t}function tt(n,e){const t=No(n);return Hm(t),t}function jg(n,e=!1,t=!0){const i=No(n);return e||(i.equals=vm),qa&&t&&fn!==null&&fn.l!==null&&(fn.l.s??=[]).push(i),i}function Xl(n){Bt!==null&&(!Yi||(Bt.f&nc)!==0)&&Ya()&&(Bt.f&(kt|Ui|us|nc))!==0&&(dr===null||!dr.has(n))&&Dg()}function Fe(n,e,t=!1){return Xl(n),as(n,e,t)}function as(n,e,t=!1){let i=t?ii(e):e;return qu(n,i,Wl)}function qu(n,e,t=null){var i=n.equals(e)&&(n.f&wi)===0,r=$t?.get(n);if(!i||r!==void 0&&(r.e||!n.equals.call(r,e))){var s=gr.ensure();(n.f&(kt|Pn|Oi))===(kt|Pn)&&Rc(n),s.capture(n,e,i,!1,t),Ya()&&qt!==null&&(qt.f&Ii)!==0&&(qt.f&(pi|Ni))===0&&(Ci===null?S_([n]):Ci.push(n))}else Kr&&Sm(n);return e}function ph(n){as(n,n.v+1)}function qc(n){return($t?.get(n)??n).v}function mh(n){var e=Kr&&n.wv<=Nc?mn?.reverted_values.get(n):void 0;return(e??$t?.get(n)??n).v}function ii(n){if(typeof n!="object"||n===null||Bs in n||cm in n)return n;const e=td(n);if(e!==tg&&e!==ng)return n;var t=new Map,i=sm(n),r=tt(0),s=Gs,a=l=>{if(Gs===s)return l();var u=Bt,f=Gs;_r(null),_h(s);var d=l();return _r(u),_h(f),d};i&&t.set("length",tt(n.length));var o=(l,u)=>a(()=>{var f=u?.writable?u.value:jn,d=tt(f);try{d.v=ii(f)}catch{}return d});return new Proxy(n,{defineProperty(l,u,f){(!("value"in f)||f.configurable===!1||f.enumerable===!1||f.writable===!1)&&Ng(),Xl(r);var d=t.get(u);return d===void 0?a(()=>{var h=tt(f.value);return t.set(u,h),h}):as(d,f.value,!0),!0},deleteProperty(l,u){Xl(r);var f=t.get(u);return f===void 0&&u in l&&(f=o(u,ls(l,u)),t.set(u,f)),f!==void 0&&(as(f,jn),ph(r)),!0},get(l,u,f){if(u===Bs)return n;var d=t.get(u),h=u in l;if(d===void 0&&(!h||ls(l,u)?.writable)&&(d=a(()=>{var g=ii(h?l[u]:jn),x=tt(g);return x}),t.set(u,d)),d!==void 0){var p=c(d);return p===jn?void 0:p}return Reflect.get(l,u,f)},getOwnPropertyDescriptor(l,u){this.has?.(l,u);var f=Reflect.getOwnPropertyDescriptor(l,u),d=t.get(u);if(d!==void 0){var h=c(d);if(h===jn)return;if(f&&"value"in f)f.value=h;else return{enumerable:!0,configurable:!0,value:h,writable:!0}}return f},has(l,u){if(u===Bs)return!0;var f=t.get(u),d=f===void 0&&Reflect.has(l,u);if(f!==void 0||(qt!==null||Bt!==null)&&(!d||ls(l,u)?.writable)){f===void 0&&(f=a(()=>{var p=d?ii(l[u]):jn,g=tt(p);return g}),t.set(u,f));var h=c(f);return h!==jn}return d},set(l,u,f,d){Xl(r);var h=t.get(u),p=u in l;if(i&&u==="length")for(var g=f;g<qc(h);g+=1){var x=t.get(g+"");x===void 0&&g in l&&(x=o(g+"",ls(l,g)),t.set(g+"",x)),x!==void 0&&as(x,jn)}var m=ls(l,u);if(h===void 0)(!p||m?.writable)&&(h=o(u,m),as(h,ii(f)),t.set(u,h));else{p=qc(h)!==jn;var _=a(()=>ii(f));as(h,_)}if(m?.set&&m.set.call(d,f),!p){if(i&&typeof u=="string"){var M=t.get("length"),T=Number(u);Number.isInteger(T)&&T>=qc(M)&&as(M,T+1)}ph(r)}return!0},ownKeys(l){c(r);var u=Reflect.ownKeys(l).filter(h=>{var p=t.get(h);return p===void 0||mh(p)!==jn});for(var[f,d]of t)mh(d)!==jn&&!(f in l)&&u.push(f);return u},setPrototypeOf(){Ig()}})}var qi,bm=gm,wm=gm;function e_(){if(qi===void 0){qi=window;var n=Element.prototype,e=Node.prototype,t=Text.prototype;bm=ls(e,"firstChild").get,wm=ls(e,"nextSibling").get,ch(n)&&(n[zu]=void 0,n[um]=null,n[Bu]=void 0,n.__e=void 0),ch(t)&&(t[Gu]=void 0)}}function t_(n){return document.createTextNode(n)}function Ia(){return document.createTextNode("")}function or(n){return bm.call(n)}function $o(n){return wm.call(n)}function G(n,e){return or(n)}function ht(n,e=!1){{var t=or(n);return s_(t)&&Pm(t)===""?$o(t):t}}function Te(n,e=!1){return or(n)}function L(n,e=1,t=!1){let i=n;for(;e--;)i=$o(i);return i}function n_(n){n.textContent=""}function Em(){if(fs===null)return!1;var n=qt.f;return(n&Gr)!==0}function i_(n,e,t){return t?document.createElement(n,{is:t}):document.createElement(n)}function Io(){return document.createDocumentFragment()}function r_(n=""){return document.createComment(n)}function Tm(n,e,t=""){if(e.startsWith("xlink:")){n.setAttributeNS("http://www.w3.org/1999/xlink",e,t);return}return n.setAttribute(e,t)}function s_(n){return n instanceof Comment}function Am(n){return n.nodeName}function ad(n){return n.lastChild}function Rm(n){return n.parentNode}function Hr(n,e){return n.appendChild(e)}function Cc(n,e){n.before(e)}function Cm(n){n.remove()}function a_(n,e){return n.removeChild(e)}function o_(n,e){n.nodeValue=e}function Pm(n){return n.nodeValue}function l_(n,e){return n.getAttribute(e)}function od(n,e){n.removeAttribute(e)}function c_(n,e){n.innerHTML=e}function Lm(n,e){return document.importNode(n,e)}function Nm(n,e,t,i){n.addEventListener(e,t,i)}function u_(n,e,t,i){n.removeEventListener(e,t,i)}function f_(n,e){n.style.cssText=e}function d_(n,e,t){n.classList.toggle(e,t)}function h_(n){var e=qt;if(e===null)return n;if((e.f&Gr)===0&&(e.f&Xs)===0)throw n;Pc(n,e)}function Pc(n,e){if(n===hm)throw n;if(!(e!==null&&(e.f&En)!==0)){for(;e!==null;){if((e.f&lm)!==0&&(e.f&(En|Co))===0){if((e.f&Gr)===0)throw n;try{e.b.error(n);return}catch(t){n=t}}e=e.parent}throw n}}function Im(n){qt===null&&(Bt===null&&Cg(),Rg()),Kr&&Ag()}function p_(n,e){var t=e.last;t===null?e.last=e.first=n:(t.next=n,n.prev=t,e.last=n)}function Zr(n,e){var t=qt;t!==null&&(t.f&Wn)!==0&&(n|=Wn);var i={ctx:fn,deps:null,dv:null,edges:null,nodes:null,f:n|Pn|Dn,first:null,fn:e,last:null,next:null,parent:t,b:t&&t.b,prev:null,teardown:null,wv:0,ac:null,r:ym},r=i;if((n&Xs)!==0)Eo!==null?Eo.push(i):gr.ensure().schedule(i,Pn);else if(e!==null){try{Oo(i)}catch(a){throw Ki(i),a}r.edges===null&&r.teardown===null&&r.nodes===null&&r.first===r.last&&(r.f&Ko)===0&&(r=r.first,(n&Ui)!==0&&(n&vs)!==0&&r!==null&&(r.f|=vs))}if(r!==null&&(r.parent=t,t!==null&&p_(r,t),Bt!==null&&(Bt.f&kt)!==0&&(n&Ni)===0)){var s=Bt;(s.effects??=[]).push(r)}return i}function m_(){return Bt!==null&&!Yi}function v_(n){const e=Zr(Ac,null);return fi(e,Ii),e.teardown=n,e}function Mn(n){Im();var e=qt.f,t=!Bt&&(e&pi)!==0&&fn!==null&&!fn.i;if(t){var i=fn;(i.e??=[]).push(n)}else return Dm(n)}function Dm(n){return Zr(Xs,n)}function Um(n){return Im(),Zr(Ac,n)}function g_(n){gr.ensure();const e=Zr(Ni|Ko,n);return(t={})=>new Promise(i=>{t.outro?Da(e,()=>{Ki(e),i(void 0)}):(Ki(e),i(void 0))})}function ld(n){return Zr(Xs,n)}function cd(n,e=0){return Zr(Ac|e,n)}function _e(n,e=[],t=[],i=[]){Bg(i,e,t,r=>{Zr(Ac,()=>{n(...r.map(c))})})}function jo(n,e=0){var t=Zr(Ui|e,n);return t}function hs(n){return Zr(pi|Ko,n)}function Om(n){var e=n.teardown;if(e!==null){n.teardown=null;const t=Kr,i=Nc,r=mn,s=Bt;gh(!0),_r(null);try{e.call(null)}catch(a){Pc(a,n.parent)}finally{gh(t,i),Hu(r),_r(s)}}}function ud(n,e=!1){var t=n.first;for(n.first=n.last=null;t!==null;){var i=t.next;(t.f&Ni)!==0?km(t):Ki(t,e),t=i}}function __(n){for(var e=n.first;e!==null;){var t=e.next;(e.f&Ni)!==0?(fd(e),km(e)):(e.f&pi)===0&&Ki(e),e=t}}function km(n){n.parent=n.prev=n.next=null,Xg(n)}function Ki(n,e=!0){var t=!1;try{(e||(n.f&og)!==0)&&n.nodes!==null&&n.nodes.end!==null&&(x_(n.nodes.start,n.nodes.end),t=!0),n.f|=Co,ud(n,e&&!t),vd(n);var i=n.nodes&&n.nodes.t;if(i!==null)for(const s of i)s.stop();Om(n)}finally{}n.f^=Co,n.f|=En;var r=n.parent;r!==null&&r.first!==null&&fd(n),n.next=n.prev=n.teardown=n.ctx=n.deps=n.dv=n.edges=n.fn=n.nodes=n.ac=n.b=n.r=null}function x_(n,e){for(;n!==null;){var t=n===e?null:$o(n);Cm(n),n=t}}function fd(n){var e=n.parent,t=n.prev,i=n.next;t!==null&&(t.next=i),i!==null&&(i.prev=t),e!==null&&(e.first===n&&(e.first=i),e.last===n&&(e.last=t))}function Da(n,e,t=!0){var i=[];n.f|=nd,Fm(n,i,!0);var r=()=>{t&&Ki(n),e&&e()},s=i.length;if(s>0){var a=mn,o=()=>{if(!--s){var u=mn;try{a&&(a.derived_cache.clear(),Hu(a)),r()}finally{a&&Hu(u)}}};for(var l of i)l.out(o)}else r()}function Fm(n,e,t){if((n.f&Wn)===0){n.f^=Wn;var i=n.nodes&&n.nodes.t;if(i!==null)for(const o of i)(o.is_global||t)&&e.push(o);for(var r=n.first;r!==null;){var s=r.next;if((r.f&Ni)===0){var a=(r.f&vs)!==0||(r.f&pi)!==0&&(n.f&Ui)!==0;Fm(r,e,a?t:!1)}r=s}}}function oc(n){n.f&=~nd,zm(n,!0)}function zm(n,e){if((n.f&nd)===0&&(n.f&Wn)!==0){n.f^=Wn;var t=_m;((n.f&Ii)===0||t)&&gr.ensure().schedule(n,Pi);for(var i=n.first;i!==null;){var r=i.next,s=(i.f&vs)!==0||(i.f&pi)!==0;zm(i,s?e:!1),i=r}var a=n.nodes&&n.nodes.t;if(a!==null)for(const o of a)(o.is_global||e)&&o.in()}}function Bm(n,e){if(n.nodes)try{for(var t=n.nodes.start,i=n.nodes.end;t!==null;){var r=t===i?null:$o(t);Hr(e,t),t=r}}finally{}}let vh=!1;function y_(){vh||(vh=!0,Nm(document,"reset",n=>{Promise.resolve().then(()=>{if(!n.defaultPrevented)for(const e of n.target.elements)e[Vl]?.()})},{capture:!0}))}function Lc(n){var e=Bt,t=qt;_r(null),gs(null);try{return n()}finally{_r(e),gs(t)}}function M_(n,e,t,i=t){n.addEventListener(e,()=>Lc(t));const r=n[Vl];r?n[Vl]=()=>{r(),i(!0)}:n[Vl]=()=>i(!0),y_()}let Kr=!1,Nc=0;function gh(n,e=Do){Kr=n,Nc=e}let Gm={v:void 0,wv:0,e:!1,assigned:!1},Bt=null,Yi=!1;function _r(n){Bt=n}let qt=null;function gs(n){qt=n}let dr=null;function Hm(n){Bt!==null&&((Bt.f&La)!==0||(Bt.f&kt)!==0)&&(dr??=new Set).add(n)}let vn=null,bi=0,Aa=null,Ci=null;function S_(n){Ci=n}let Do=1,zs=0,Gs=zs;function _h(n){Gs=n}let hr=0,Di=null,Uo=0;function dd(){hr!==0&&(Di?.clear(),Uo++)}function b_(){hr=0,Di=null}function w_(n){if(Di!==null){var e=Di.get(n);if(e&&e.entry.wv===e.wv)return e.entry}}function E_(n,e,t){Di!==null&&t===Uo&&Di.set(n,{entry:e,wv:e.wv})}function hd(n=!1){return n||dd(),++Do}function Vm(n){return $t===null?(Lo(n),n.wv):(n.f&kt)!==0?rc(n).wv:($t.get(n)??n).wv}function lc(n,e){if(n!==null){hr!==0&&$t!==null&&(hr+=e.length,hr>1e5&&(Di??=new Map));for(var t=0;t<e.length;t++)if(Vm(n[t])!==e[t])return!1}return!0}function pd(n,e,t=null){if(n!==null)for(var i=0;i<n.length;i++){var r=n[i];if((r.f&kt)===0){if(Vm(r)>e)return!0;continue}var s=r;if($t===null?Lo(r):s=rc(r),s.wv>e){var a=s===r?(r.f&Oi)!==0:!("dv"in s);if(a)return!0;if(t===null)t=new Set;else if(t.has(s))continue;if(pd(s.deps,e,t))return!0;t.add(s)}}return!1}function Wm(n){return(n.f&(Ui|us))!==0&&si?.get_record(n)||n}function md(n){var e=n.f;if((e&(Pn|Pi))===0)return!1;if((e&Oi)!==0){if(pd(n.deps,n.wv))return!0}else{if((e&Pn)!==0)return!0;var t=Wm(n),i=t.deps,r=t.dv;if(r===null)return!0;if($t===null){var s=hr!==0,a=Uo;if(s&&(hr+=r.length,hr>1e5&&(Di??=new Map,(e&Dn)===0&&Di.get(n)===null)))return!1;for(var o=0,l=r.length;o<l;o++){var u=i[o];if(Lo(u),u.wv!==r[o])return!0}s&&(e&(Dn|kt))===kt&&a===Uo&&Di?.set(n,null)}else if(!lc(i,r))return!0}return(e&Dn)!==0&&fi(n,Ii),!1}function Xm(n,e,t){var i=n.reactions;if(i!==null&&!(dr!==null&&dr.has(n)))for(var r=t===void 0?Pn:Pi,s=0;s<i.length;s++){var a=i[s];if((a.f&kt)!==0){var o=a;if(t??=new Set,t.has(o))continue;t.add(o),Xm(o,e,t)}else e===a&&gr.ensure().schedule(e,r)}}let Sa=null;function xh({deps:n,dv:e}){return e===null||e.some((t,i)=>n[i].wv!==t)}function T_(n){return(n&us)===0&&(n&(Ui|Gr))!==(Ui|Gr)?!1:si!==null&&si===on}function qm(n){var e=vn,t=bi,i=Aa,r=Ci,s=Bt,a=dr,o=fn,l=Yi,u=Gs,f=n.f;vn=null,bi=0,Aa=null,Ci=null,Bt=(f&(pi|Ni))===0?n:null,dr=null,ic(n.ctx),Yi=!1,Gs=++zs;var d=Sa;Sa=null;try{n.f|=La;var h=n.fn,p=h();if(n.f|=Gr,yh(n,f,p,!1),Ya()&&Ci!==null&&!Yi&&(vn!==null||bi>0)&&(n.f&(kt|Pi|Pn))===0)for(var g=0;g<Ci.length;g++)Xm(Ci[g],n);if(s!==null&&s!==n){if(zs++,s.deps!==null)for(let m=0;m<t;m+=1)s.deps[m].rv=zs;if(e!==null)for(const m of e)m.rv=zs;Ci!==null&&(r===null?r=Ci:r.push(...Ci))}return p}catch(m){var x=m;try{x=h_(m)}finally{yh(n,f,x,x===m)}return x}finally{Sa?.signal,n.f^=La,vn=e,bi=t,Aa=i,Ci=r,Bt=s,dr=a,ic(o),Yi=l,Gs=u,Sa=d}}function yh(n,e,t,i){var r=n.deps,s=bi+(vn===null?0:vn.length),a=n.dv;if((n.f&En)===0){if((e&kt)!==0&&Kr){for(var o=0,l=0;l<s;l++){var u=l<bi?r[l]:vn[l-bi];o=Math.max(o,ev(u))}Gm={v:t,wv:o,e:i,assigned:(e&Oi)!==0};return}if((e&kt)!==0&&$t===null&&ds!==null&&ds.next!==null&&Jm(n,e),vn===null&&$t===null&&a!==null&&s===r?.length&&n.edges===r&&(e&(Ui|us))===0){for(var f=0;f<s;f++)a[f]=r[f].wv;a.length!==s&&(a.length=s),(e&kt)!==0&&Ym(n,t,i);return}A_(n,e,s,t,i)}}function Ym(n,e,t){var i=n.f&~Oi;(t||(i&wi)!==0||!n.equals(e))&&(n.v=e,n.wv=hd(!0),i=t?i|wi:i&~wi),n.f=i,Qo(n)}function A_(n,e,t,i,r){var s=T_(e);if($t!==null&&(e&kt)!==0){var a=$t.get(n);a!==void 0&&a.wv!==n.wv&&(s=!0)}var o=n.deps,l=o;(vn!==null||bi!==o?.length)&&(l=bi===0?vn:o.slice(0,bi).concat(vn??[]));for(var u=!s&&$t===null&&n.dv!==null?n.dv:[],f=0;f<t;f++){var d=l[f];u[f]=R_(d),$t!==null&&(e&kt)!==0&&(u[f]!==d.wv||(d.f&(kt|Ii))===kt)&&(s=!0)}u.length!==t&&(u.length=t),!s&&$t!==null&&(e&kt)!==0&&Jm(n,e);var h=s||Km(n),p=m_()&&(n.f&Dn)!==0,g=n.edges;if(s&&g!==null){if(vn!==null){n.edges=g=g.slice();for(d of vn)Xa.call(g,d)||(g.push(d),p&&(d.reactions??=[]).push(n))}}else if(!h&&g===o){if(g!==null)for(f=bi;f<g.length;f++)cc(n,g[f]);if(p&&vn!==null)for(d of vn)(d.reactions??=[]).push(n);n.edges=l}else{var x=new Set(l);if(h)for(var m=ds;m!==null;m=m.next)for(d of m.records?.get(n)?.deps??[])x.add(d);var _=h?Array.from(x):l;for(d of g??[])x.delete(d)||cc(n,d);if(p)for(d of x)(d.reactions??=[]).push(n);n.edges=_}if(s){var M=si;(M.records??=new Map).set(n,(e&kt)!==0?{deps:l,dv:u,v:i,e:r,wv:C_(n,M,i,r),ac:Sa}:{deps:l,dv:u,ac:Sa})}else n.deps=l,n.dv=u,(e&kt)!==0&&(Ym(n,i,r),si?.records?.delete(n))}function Jm(n,e){var t=n.dv;if(!(t===null||t.length===0||(e&Oi)!==0))for(var i,r=ds;r!==null;r=r.next)r!==si&&!r.records?.has(n)&&(i??={deps:n.deps,dv:t.slice(),v:n.v,wv:n.wv,e:(e&wi)!==0},(r.records??=new Map).set(n,i))}function R_(n){if($t===null)return n.wv;if((n.f&kt)!==0){var e=Fs,t=e.get(n);return t!==void 0?t.wv:Aa?.get(n)??-1}return($t.get(n)??n).wv}function C_(n,e,t,i){if(!i){var r=e.get_record(n);if(r!==void 0&&!r.e&&n.equals.call(r,t))return r.wv;if((n.f&wi)===0&&n.equals(t))return n.wv}return hd(!0)}function Zm(n,e){if(n.deps=e.deps,n.dv=(n.f&kt)!==0?e.dv.slice():e.dv,(n.f&kt)!==0){var t=n;t.v=e.v,t.wv=e.wv,t.f=(e.e?t.f|wi:t.f&~wi)&~Oi,Qo(t)}n.ac=e.ac??null,e.ac=null}function Km(n){for(var e=ds;e!==null;e=e.next)if(e.records?.has(n))return!0;return!1}function P_(n){var e=n.edges,t=n.deps;if(!(e===t||Km(n))){for(var i of e)(t===null||!Xa.call(t,i))&&cc(n,i);n.edges=t}}function Qm(n,e){var t=n.reactions??=[];Xa.call(t,e)||t.push(e)}function cc(n,e){let t=e.reactions;if(t!==null){var i=eg.call(t,n);if(i!==-1){var r=t.length-1;r===0?t=e.reactions=null:(t[i]=t[r],t.pop())}}if(t===null&&(e.f&kt)!==0&&(vn===null||!Xa.call(vn,e))){var s=e;(s.f&Dn)!==0&&(s.f^=Dn,Fs?.delete(s)),s.v!==jn&&Qo(s),Vg(s),vd(s)}}function vd(n){var e=n.edges;if(e!==null)for(var t=0;t<e.length;t++)cc(n,e[t])}function Oo(n){var e=n.f;if((e&En)===0){fi(n,Ii);var t=qt;qt=n;try{if((e&(Ui|ag))!==0?__(n):ud(n),Om(n),(n.f&En)!==0)return;var i=qm(n);n.teardown=typeof i=="function"?i:null,(e&(pi|Ni))===0&&(n.wv=Do);var r;rm&&Og&&(n.f&Pn)!==0&&n.edges}finally{qt=t}}}async function Qi(){await Promise.resolve(),Yg()}function c(n){var e=n.f,t=(e&kt)!==0,i=!1,r=null;if(Bt!==null&&!Yi){var s=qt!==null&&(qt.f&En)!==0;if(!s&&(dr===null||!dr.has(n))){i=t&&(n.f&Dn)===0&&(Bt.f&Dn)!==0;var a=Bt.deps;if((Bt.f&La)!==0)n.rv<zs&&(n.rv=zs,vn===null&&a!==null&&a[bi]===n?bi++:vn===null?vn=[n]:vn.push(n));else{r=Bt;var o=Bt.edges;(o===null||!Xa.call(o,n))&&(Bt.edges=o===null?[n]:[...o,n]),Qm(n,Bt)}}}if(Kr){var l=jm(n);if(l!==void 0){if(l.e)throw l.v;return l.v}}var u;if(t){var f=n,d=(f.f&Gr)===0;if(i&&(f.f|=Dn),(e&Dn)===0&&!d&&hr===0){hr=1;try{$t===null?Lo(f):u=rc(f)}finally{b_()}}else $t===null?Lo(f):u=rc(f);if(u!==void 0&&(f.f&Dn)===0&&Bt!==null&&!Yi&&(Bt.f&La)!==0){var h=(Aa??=new Map).get(f);Aa.set(f,h===void 0||h===u.wv?u.wv:-1)}i&&!d&&(Mm(f),$m(f))}else $t!==null&&(u=$t.get(n));if(r!==null&&L_(r,n,u===void 0?n.wv:u.wv),u!==void 0&&u!==n){if(u.e)throw u.v;return u.v}if((n.f&wi)!==0)throw n.v;return n.v}function L_(n,e,t){var i=Wm(n),r=i.deps;i.dv!==null&&(r===null||!Xa.call(r,e))&&(i.deps=r===null?[e]:[...r,e],i.dv.push(t))}function $m(n){if(n.f|=Dn,n.edges!==null)for(const e of n.edges)Qm(e,n),(e.f&kt)!==0&&(e.f&Dn)===0&&(Mm(e),$m(e))}function jm(n){var e=n.wv>Nc?void 0:mn?.reverted_values.get(n);if((n.f&kt)===0)return e;var t=n,i=(mn??sc()).derived_cache,r=i.get(t);if(r!==void 0)return r;var s=e??$t?.get(t),a=s===void 0?(t.f&Oi)!==0:s.assigned,o=s===void 0&&!a?t.dv:null,l=t.deps??[],u=a||o!==null,f=o?.length??l.length;s??={v:t.v,wv:t.wv,e:(t.f&wi)!==0,assigned:(t.f&Oi)!==0};for(var d=0;u&&d<f;d++){var h=ev(l[d]);u=o===null?h<=s.wv:h===o[d]}return u?r=s:(Rc(t),r=Gm,s.wv<r.wv&&!s.e&&!r.e&&t.equals.call(s,r.v)&&(r.wv=s.wv)),i.set(t,r),r}function ev(n){return(jm(n)??$t?.get(n)??n).wv}function Un(n){var e=Yi;try{return Yi=!0,n()}finally{Yi=e}}function tv(n){if(!(typeof n!="object"||!n||n instanceof EventTarget)){if(Bs in n)Yu(n);else if(!Array.isArray(n))for(let e in n){const t=n[e];typeof t=="object"&&t&&Bs in t&&Yu(t)}}}function Yu(n,e=new Set){if(typeof n=="object"&&n!==null&&!(n instanceof EventTarget)&&!e.has(n)){e.add(n),n instanceof Date&&n.getTime();for(let i in n)try{Yu(n[i],e)}catch{}const t=td(n);if(t!==Object.prototype&&t!==Array.prototype&&t!==Map.prototype&&t!==Set.prototype&&t!==Date.prototype){const i=om(t);for(let r in i){const s=i[r].get;if(s)try{s.call(n)}catch{}}}}}const N_=["touchstart","touchmove"];function I_(n){return N_.includes(n)}const go=Symbol("events"),ql=Symbol("propagation stopped at"),nv=new Set,Ju=new Set;function D_(n,e,t,i={}){function r(...s){var a=s[0];if(i.capture||Zu.call(e,a),i.capture||a[ql]!==e)return Lc(()=>t?.call(this,a))}return Nm(e,n,r,i),r}function tn(n,e,t,i,r){var s={capture:i,passive:r},a=D_(n,e,t,s);(e===document.body||e===window||e===document||e instanceof HTMLMediaElement)&&v_(()=>{u_(e,n,a,s)})}function Ct(n,e,t){(e[go]??={})[n]=t}function an(n){for(var e=0;e<n.length;e++)nv.add(n[e]);for(var t of Ju)t(n)}const al=new Map;function U_(n){var e=new Set,t=i=>{for(var r=0;r<i.length;r++){var s=i[r];if(!e.has(s)){e.add(s);var a=I_(s);for(const u of[n,document]){var o=al.get(u);o===void 0&&(o=new Map,al.set(u,o));var l=o.get(s);l===void 0?(u.addEventListener(s,Zu,{passive:a}),o.set(s,1)):o.set(s,l+1)}}}};return t(Tc(nv)),Ju.add(t),()=>{for(var i of e)for(const a of[n,document]){var r=al.get(a),s=r.get(i);--s==0?(a.removeEventListener(i,Zu),r.delete(i),r.size===0&&al.delete(a)):r.set(i,s)}Ju.delete(t)}}let Yc=null,Jc=!1;function Zu(n){var e=this,t=n.cancelBubble;if(!(t&&n[ql]===e)){t||delete n[ql];var i=e.ownerDocument,r=n.type,s=n.composedPath?.()||[],a=s[0]||n.target;Yc=n,Jc||(Jc=!0,setTimeout(()=>{Jc=!1,Yc=null}));var o=0,l=Yc===n&&n[go];if(l){var u=s.indexOf(l);if(u!==-1&&(e===document||e===window)){n[go]=e;return}var f=s.indexOf(e);if(f===-1)return;u<=f&&(o=u)}if(a=s[o]||n.target,a!==e){am(n,"currentTarget",{configurable:!0,get(){return a||i}});var d=Bt,h=qt;_r(null),gs(null);try{for(var p,g=[];a!==null&&a!==e;){try{var x=a[go]?.[r];x!=null&&(!a.disabled||n.target===a)&&x.call(a,n)}catch(m){p?g.push(m):p=m}if(n.cancelBubble){t||(n[ql]=e);break}o++,a=o<s.length?s[o]:null}if(p){for(let m of g)queueMicrotask(()=>{throw m});throw p}}finally{a=null,n[go]=e,delete n.currentTarget,_r(d),gs(h)}}}}const O_=globalThis?.window?.trustedTypes&&globalThis.window.trustedTypes.createPolicy("svelte-trusted-html",{createHTML:n=>n});function k_(n){return O_?.createHTML(n)??n}function iv(n){var e=i_("template");return c_(e,k_(n.replaceAll("<!>","<!---->"))),e.content}function Ua(n,e){var t=qt;t.nodes===null&&(t.nodes={start:n,end:e,a:null,t:null})}function ce(n,e){var t=(e&dm)!==0,i,r=!n.startsWith("<!>");return()=>{i===void 0&&(i=iv(r?n:"<!>"+n),t||(i=or(i)));var s=Lm(i,!0);if(t){var a=or(s),o=ad(s);Ua(a,o)}else Ua(s,s);return s}}function F_(n,e,t="svg"){var i=!n.startsWith("<!>"),r=(e&dm)!==0,s=`<${t}>${i?n:"<!>"+n}</${t}>`,a;return()=>{if(!a){var o=iv(s),l=or(o);if(r)for(a=Io();or(l);)Hr(a,or(l));else a=or(l)}var u=Lm(a,!0);if(r){var f=or(u),d=ad(u);Ua(f,d)}else Ua(u,u);return u}}function pt(n,e){return F_(n,e,"svg")}function qs(n=""){{var e=t_(n+"");return Ua(e,e),e}}function Ht(){var n=Io(),e=r_(""),t=Ia();return Hr(n,e),Hr(n,t),Ua(e,t),n}function z(n,e){n!==null&&Cc(n,e)}var z_=vs|Ko;class B_{parent;is_pending=!1;transform_error;#t;#o=null;#e;#i;#r;#s=null;#n=null;#a=null;#c=null;local_pending_count=0;#E=!1;#u=[];effect_pending=null;effect_pending_subscriber=null;constructor(e,t,i,r){this.#t=e,this.#e=t,this.#i=s=>{var a=qt;a.b=this,a.f|=lm,i(s)},this.parent=qt.b,this.transform_error=r??this.parent?.transform_error??(s=>s),this.#r=jo(()=>{this.#v()},z_)}#p(){try{this.#s=hs(()=>this.#i(this.#t))}catch(e){this.error(e)}}#d(e){const t=this.#e.failed,{reset:i,invoke_onerror:r}=this.#m(e);Po(r),t&&(this.#a=hs(()=>{t(this.#t,()=>e,()=>i)}))}#m(e){var t=!1,i=!1;const r=()=>{if(!this.#f()){if(t){wg();return}t=!0,i&&Ug(),this.#a!==null&&Da(this.#a,()=>{this.#a=null}),this.#g(()=>{this.#v()})}};return{reset:r,invoke_onerror:()=>{if(!this.#f())try{i=!0,this.#e.onerror?.(e,r),i=!1}catch(a){Pc(a,this.#r&&this.#r.parent)}}}}#f(){return(this.#r.f&(En|Co))!==0}#y(){this.#e.pending}#v(){try{this.local_pending_count=0,this.#s=hs(()=>{this.#i(this.#t)});const i=_m?this.#e.pending:void 0;var e=gr.ensure(),t;i&&this.is_ready(e)}catch(i){this.error(i)}}defer_effect(e){this.#u.push(e)}#g(e){var t=qt,i=Bt,r=fn;gs(this.#r),_r(this.#r),ic(this.#r.ctx);try{return gr.ensure(),e()}finally{gs(t),_r(i),ic(r)}}is_ready(e){return e.is_boundary_ready(this.#s)}reveal(){if(this.is_pending=!1,this.#n&&Da(this.#n,()=>{this.#n=null}),this.#c)try{Cc(this.#t,this.#c),this.#c=null}finally{}}queue_effects(e){for(const t of this.#u)fi(t,Pn),e.push(t);this.#u.length=0}update_effect_pending(e){}error(e){throw e}#M(e){}}let Ku=!0;function me(n,e){var t=e==null?"":typeof e=="object"?`${e}`:e;t!==(n[Gu]??=Pm(n))&&(n[Gu]=t,o_(n,`${t}`))}function G_(n,e){return H_(n,e)}function H_(n,e){return V_(n,e)}function V_(n,{target:e,anchor:t,props:i={},events:r,context:s,intro:a=!0,transformError:o,renderer:l}){var u=void 0,f=g_(()=>{var d=t??Hr(e,Ia());new B_(d,{pending:()=>{}},p=>{yt({});var g=fn;s&&(g.c=s),r&&(i.$$events=r),Ku=a,u=n(p,i)||rd(),Ku=!0,Mt()},o);var h=l?null:U_(e);return()=>{if(h?.(),d!==t){var p=Rm(d);p&&a_(p,d)}}});return W_.set(u,f),u}let W_=new WeakMap;class gd{anchor;#t=new Map;#o=new Map;#e=new Map;#i=new Set;#r=!0;#s=null;constructor(e,t=!0){this.anchor=e,this.#r=t,this.#s=ym}#n=e=>{if(this.#t.has(e))try{var t=this.#t.get(e),i=this.#o.get(t);if(i)oc(i),this.#i.delete(t);else{var r=this.#e.get(t);r&&(oc(r.effect),this.#o.set(t,r.effect),this.#e.delete(t),Cm(ad(r.fragment)),Cc(this.anchor,r.fragment),i=r.effect,i.f&=~ni)}this.#a(e);for(const[s,a]of this.#o){if(s===t||this.#i.has(s))continue;const o=()=>{if(Array.from(this.#t.values()).includes(s)){var u=Io();Bm(a,u),Hr(u,Ia()),this.#e.set(s,{effect:a,fragment:u})}else Ki(a);this.#i.delete(s),this.#o.delete(s)};this.#r||!i?(this.#i.add(s),Da(a,o,!1)):o()}}finally{}};#a=e=>{for(const i of this.#t.keys())(i===e||!i.linked)&&this.#t.delete(i);const t=Array.from(this.#t.values());for(const[i,r]of this.#e)t.includes(i)||(Ki(r.effect),this.#e.delete(i))};ensure(e,t){var i=on,r=Em();if(t&&!this.#o.has(e)&&!this.#e.has(e))if(r){var s=Io(),a=Ia();Hr(s,a);var o=hs(()=>t(a));o.f|=ni,i.unskip_new_effect(o),this.#e.set(e,{effect:o,fragment:s})}else this.#o.set(e,hs(()=>t(this.anchor)));if(this.#t.set(i,e),r){for(const[u,f]of this.#o)u===e?i.unskip_effect(f):i.skip_effect(f);for(const[u,f]of this.#e)u===e?i.unskip_effect(f.effect):i.skip_effect(f.effect);i.oncommit(this.#n),i.ondiscard(this.#a)}else if(this.#n(i),i!==null&&i.has_skipped_branches){var l=this.#o.get(e);l!==void 0&&i.unskip_effect(l)}}}function ke(n,e,t=!1){var i=new gd(n),r=t?vs:0;function s(a,o){i.ensure(a,o)}jo(()=>{var a=!1;e((o,l=0)=>{a=!0,s(l,o)}),a||s(-1,null)},r)}const X_=Symbol("NaN");function Ys(n,e,t){var i=new gd(n),r=!Ya();jo(()=>{var s=e();s!==s&&(s=X_),r&&s!==null&&typeof s=="object"&&(s={}),i.ensure(s,t)})}function rv(n){var e,t,i="";if(typeof n=="string"||typeof n=="number")i+=n;else if(typeof n=="object")if(Array.isArray(n)){var r=n.length;for(e=0;e<r;e++)n[e]&&(t=rv(n[e]))&&(i&&(i+=" "),i+=t)}else for(t in n)n[t]&&(i&&(i+=" "),i+=t);return i}function q_(){for(var n,e,t=0,i="",r=arguments.length;t<r;t++)(n=arguments[t])&&(e=rv(n))&&(i&&(i+=" "),i+=e);return i}function sv(n){return typeof n=="object"?q_(n):n??""}const Mh=[...` 	
\r\f \v\uFEFF`];function Y_(n,e,t){var i=n==null?"":""+n;if(e&&(i=i?i+" "+e:e),t){for(var r of Object.keys(t))if(t[r])i=i?i+" "+r:r;else if(i.length)for(var s=r.length,a=0;(a=i.indexOf(r,a))>=0;){var o=a+s;(a===0||Mh.includes(i[a-1]))&&(o===i.length||Mh.includes(i[o]))?i=(a===0?"":i.substring(0,a))+i.substring(o+1):a=o}}return i===""?null:i}function J_(n,e){return n==null?null:String(n)}function Zt(n,e){return e}function Z_(n,e,t){for(var i=[],r=e.length,s,a=0;a<r;a++){let f=e[a];Da(f,()=>{if(s){if(s.pending.delete(f),s.done.add(f),s.pending.size===0){var d=n.outrogroups;Qu(n,Tc(s.done)),d.delete(s),d.size===0&&(n.outrogroups=null)}}else i.push(f)},!1)}if(i.length===r){var o=t!==null&&n.pending.size===0;if(o){var l=t,u=Rm(l);n_(u),Hr(u,l),n.items.clear()}Qu(n,e,!o)}else{s={pending:new Set(e),done:new Set(i)};for(const f of i)s.pending.delete(f);(n.outrogroups??=new Set).add(s)}}function av(n){var e=new Set;for(const t of n.pending.values())for(const i of t)e.add(n.items.get(i).e);return e}function Qu(n,e,t=!0){for(var i=n.pending.size>0?av(n):void 0,r=0;r<e.length;r++){var s=e[r];if(i?.has(s)){s.f|=ni;const a=Io();Bm(s,a),s!==n.effect.last&&(Wi(n,s.prev,s.next),Wi(n,n.effect.last,s),Wi(n,s,null))}else Ki(e[r],t)}}function K_(n,e){if(n.outrogroups!==null){for(const t of n.outrogroups)if(t.pending.has(e)||t.done.has(e))return!0}return!1}var Sh=new WeakMap,bh={};function wh(){var n=Sh.get(bh);if(n)return n;var e=Ia();return Sh.set(bh,e),e}function st(n,e,t,i,r,s=null){var a=n,o=new Map,l=(e&fm)!==0;if(l){var u=n;a=Hr(u,Ia())}var f=null,d=sd(()=>{var T=t();return sm(T)?T:T==null?[]:Tc(T)}),h=new Map,p=!0;function g(T){if((M.effect.f&En)===0){try{M.pending.delete(T);var S=c(d);M.fallback=f,Q_(M,S,a,e,i),f!==null&&(S.length===0?(f.f&ni)===0?oc(f):(f.f^=ni,_o(f,null,a)):Da(f,()=>{f=null}))}finally{}m()}}function x(T){M.pending.delete(T),(M.effect.f&En)===0&&m()}function m(){for(var T,S=M.effect.last;S!==null;){var R=S.prev;if((S.f&pi)!==0&&S!==f){if((S.f&ni)===0)break;T??=av(M),!T.has(S)&&!K_(M,S)&&Ki(S)}S=R}}var _=jo(()=>{for(var T=c(d),S=T.length,R=new Set,E=on,v=Em(),y=0;y<S;y+=1){var C=T[y],w=i(C,y),A=p?null:o.get(w);A?(A.v&&qu(A.v,C),A.i&&qu(A.i,y),v&&E.unskip_effect(A.e)):(A=$_(o,p?a:wh(),C,w,y,r,e,t),p||(A.e.f|=ni,v&&E.unskip_new_effect(A.e)),o.set(w,A)),R.add(w)}if(S===0&&s&&!f&&(p?f=hs(()=>s(a)):(f=hs(()=>s(wh())),f.f|=ni,v&&E.unskip_new_effect(f))),v&&f!==null&&(S===0?E.unskip_effect(f):E.skip_effect(f)),S>R.size&&Tg(),!p){if(h.set(E,R),v){for(const[P,N]of o)R.has(P)||E.skip_effect(N.e);E.oncommit(g),E.ondiscard(x)}else if(g(E),E!==null&&E.has_skipped_branches){for(const P of R){var U=o.get(P);U!==void 0&&E.unskip_effect(U.e)}S===0&&f!==null&&E.unskip_effect(f)}}c(d)}),M={effect:_,flags:e,items:o,pending:h,outrogroups:null,fallback:f};p=!1}function no(n){for(;n!==null&&(n.f&pi)===0;)n=n.next;return n}function Q_(n,e,t,i,r){var s=(i&dg)!==0,a=e.length,o=n.items,l=no(n.effect.first),u,f=null,d,h=[],p=[],g,x,m,_;if(s)for(_=0;_<a;_+=1)g=e[_],x=r(g,_),m=o.get(x).e,(m.f&ni)===0&&(m.nodes?.a?.measure(),(d??=new Set).add(m));for(_=0;_<a;_+=1){if(g=e[_],x=r(g,_),m=o.get(x).e,n.outrogroups!==null)for(const A of n.outrogroups)A.pending.delete(m),A.done.delete(m);if((m.f&Wn)!==0&&(oc(m),s&&(m.nodes?.a?.unfix(),(d??=new Set).delete(m))),(m.f&ni)!==0)if(m.f^=ni,m===l)_o(m,null,t);else{var M=f?f.next:l;m===n.effect.last&&(n.effect.last=m.prev),m.prev&&(m.prev.next=m.next),m.next&&(m.next.prev=m.prev),Wi(n,f,m),Wi(n,m,M),_o(m,M,t),f=m,h=[],p=[],l=no(f.next);continue}if(m!==l){if(u!==void 0&&u.has(m)){if(h.length<p.length){var T=p[0],S;f=T.prev;var R=h[0],E=h[h.length-1];for(S=0;S<h.length;S+=1)_o(h[S],T,t);for(S=0;S<p.length;S+=1)u.delete(p[S]);Wi(n,R.prev,E.next),Wi(n,f,R),Wi(n,E,T),l=T,f=E,_-=1,h=[],p=[]}else u.delete(m),_o(m,l,t),Wi(n,m.prev,m.next),Wi(n,m,f===null?n.effect.first:f.next),Wi(n,f,m),f=m;continue}for(h=[],p=[];l!==null&&l!==m;)(u??=new Set).add(l),p.push(l),l=no(l.next);if(l===null)continue}(m.f&ni)===0&&h.push(m),f=m,l=no(m.next)}if(n.outrogroups!==null){for(const A of n.outrogroups)A.pending.size===0&&(Qu(n,Tc(A.done)),n.outrogroups?.delete(A));n.outrogroups.size===0&&(n.outrogroups=null)}if(l!==null||u!==void 0){var v=[];if(u!==void 0)for(m of u)(m.f&Wn)===0&&v.push(m);for(;l!==null;)(l.f&Wn)===0&&l!==n.fallback&&v.push(l),l=no(l.next);var y=v.length;if(y>0){var C=(i&fm)!==0&&a===0?t:null;if(s){for(_=0;_<y;_+=1){var w=v[_].nodes?.a;w?.measure(),w?.capture_size()}for(_=0;_<y;_+=1)v[_].nodes?.a?.set_position();for(_=0;_<y;_+=1)v[_].nodes?.a?.set_transform()}Z_(n,v,C)}}s&&Po(()=>{if(d!==void 0)for(m of d)m.nodes?.a?.apply()})}function $_(n,e,t,i,r,s,a,o){var l=(a&ug)!==0?(a&hg)===0?jg(t,!1,!1):No(t):null,u=(a&fg)!==0?No(r):null;return{v:l,i:u,e:hs(()=>(s(e,l??t,u??r,o),()=>{n.delete(i)}))}}function _o(n,e,t){if(n.nodes)for(var i=n.nodes.start,r=n.nodes.end,s=e&&(e.f&ni)===0?e.nodes.start:t;i!==null;){var a=$o(i);if(Cc(s,i),i===r)return;i=a}}function Wi(n,e,t){e===null?n.effect.first=t:e.next=t,t===null?n.effect.last=e:t.prev=e}function j_(n,e,t){var i=new gd(n);jo(()=>{var r=e()??null;i.ensure(r,r&&(s=>t(s,r)))},vs)}const e1=()=>performance.now(),Pr={tick:n=>requestAnimationFrame(n),now:()=>e1(),tasks:new Set};function ov(){const n=Pr.now();Pr.tasks.forEach(e=>{e.c(n)||(Pr.tasks.delete(e),e.f())}),Pr.tasks.size!==0&&Pr.tick(ov)}function t1(n){let e;return Pr.tasks.size===0&&Pr.tick(ov),{promise:new Promise(t=>{Pr.tasks.add(e={c:n,f:t})}),abort(){Pr.tasks.delete(e)}}}function ol(n,e){Lc(()=>{n.dispatchEvent(new CustomEvent(e))})}function n1(n){if(n==="float")return"cssFloat";if(n==="offset")return"cssOffset";if(n.startsWith("--"))return n;const e=n.split("-");return e.length===1?e[0]:e[0]+e.slice(1).map(t=>t[0].toUpperCase()+t.slice(1)).join("")}function Zc(n){const e={},t=n.split(";");for(const i of t){const[r,s]=i.split(":");if(!r||s===void 0)break;const a=n1(r.trim());e[a]=s.trim()}return e}const i1=n=>n;function oi(n,e,t,i){var r=(n&xg)!==0,s=(n&yg)!==0,a=r&&s,o=(n&Mg)!==0,l=a?"both":r?"in":"out",u,f=e.inert,d=e.style.overflow,h,p;function g(){return Lc(()=>u??=t()(e,i?.()??{},{direction:l}))}var x={is_global:o,in(){if(e.inert=f,!r){p?.abort(),p?.reset?.();return}s||h?.abort(),h=$u(e,g(),p,1,()=>{ol(e,"introstart")},()=>{ol(e,"introend"),h?.abort(),h=u=void 0,e.style.overflow=d})},out(T){if(!s){T?.(),u=void 0;return}e.inert=!0,p=$u(e,g(),h,0,()=>{ol(e,"outrostart")},()=>{ol(e,"outroend"),T?.()})},stop:()=>{h?.abort(),p?.abort()}},m=qt;if((m.nodes.t??=[]).push(x),r&&Ku){var _=o;if(!_){for(var M=m.parent;M&&(M.f&vs)!==0;)for(;(M=M.parent)&&(M.f&Ui)===0;);_=!M||(M.f&Gr)!==0}_&&ld(()=>{Un(()=>x.in())})}}function $u(n,e,t,i,r,s){var a=i===1,o=!1;if(ig(e)){var l;return Po(()=>{if(!o){var M=e({direction:a?"in":"out"});l=$u(n,M,t,i,r,s)}}),{abort:()=>{o=!0,l?.abort()},deactivate:()=>l?.deactivate(),reset:()=>l?.reset(),t:()=>l?.t()??1-i}}t?.deactivate();const{delay:u=0,duration:f=0,css:d,tick:h,easing:p=i1}=e??{};var g,x=()=>1-i;function m(){x=()=>i,h?.(i,1-i),s()}function _(){r();var M=t?.t()??1-i;t?.abort();var T=i-M,S=f*Math.abs(T);if(!S){if(d&&!a){var R=Zc(d(i,1-i));g=n.animate([R],{duration:0,fill:"forwards"})}m();return}var E=[],v=!1;if(d)for(var y=Math.ceil(S/16.666666666666668),C=0;C<=y;C+=1){var w=M+T*p(C/y),A=Zc(d(w,1-w));E.push(A),v||=A.overflow==="hidden"}v&&(n.style.overflow="hidden"),x=()=>{var U=g.currentTime;return M+T*p(U/S)},h&&t1(()=>{if(g.playState!=="running")return!1;var U=x();return h(U,1-U),!0}),g=n.animate(E,{duration:S,fill:"forwards"}),g.onfinish=m}return!f&&!u?_():Po(()=>{if(!o){var M=[];if(a&&t===void 0&&(h&&h(0,1),d)){var T=Zc(d(0,1));M.push(T,T)}g=n.animate(M,{duration:u,fill:"forwards"}),g.onfinish=()=>{g.cancel(),_()}}}),{abort:()=>{o=!0,g&&(g.cancel(),g.effect=null,g.onfinish=Ws)},deactivate:()=>{s=Ws},reset:()=>{i===0&&h?.(1,0)},t:()=>x()}}function jt(n,e,t){ld(()=>{var i=Un(()=>e(n,t?.())||{});if(t&&i?.update){var r=!1,s={};cd(()=>{var a=t();tv(a),r&&mm(s,a)&&(s=a,i.update(a))}),r=!0}if(i?.destroy)return()=>i.destroy()})}function Ke(n,e,t,i,r,s){var a=n[zu];if(a!==t||a===void 0||id){var o=Y_(t,i,s);o==null?od(n,"class"):e?n.className=o:Tm(n,"class",o),n[zu]=t}else if(s&&r!==s)for(var l in s){var u=!!s[l];(r==null||u!==!!r[l])&&d_(n,l,u)}return s}function _t(n,e,t,i){var r=n[Bu];if(r!==e||id){var s=J_(e);s==null?od(n,"style"):f_(n,s),n[Bu]=e}return i}const r1=Symbol("is custom element"),s1=Symbol("is html");function xt(n,e,t,i){var r=a1(n),s=r[e];s!==(r[e]=t)&&(t==null?od(n,e):typeof t!="string"&&o1(n).has(e)?n[e]=t:Tm(n,e,t))}function a1(n){return n[um]??={[r1]:Am(n).includes("-"),[s1]:n.namespaceURI===Sg}}var Eh=new Map;function o1(n){var e=l_(n,"is"),t=e||Am(n),i=Eh.get(t);if(i)return i;i=new Set,(!customElements||!(e||t.includes("-"))||customElements.get(e||t.toLowerCase()))&&Eh.set(t,i);for(var r,s=n,a=Element.prototype;a!==s;){r=om(s);for(var o in r)r[o].set&&o!=="innerHTML"&&o!=="textContent"&&o!=="innerText"&&i.add(o);s=td(s)}return i}function lv(n,e,t=e){var i=new WeakSet;M_(n,"input",async r=>{var s=r?n.defaultValue:n.value;if(s=Kc(n)?Qc(s):s,t(s),on!==null&&i.add(on),await Qi(),s!==(s=e())){var a=n.selectionStart,o=n.selectionEnd,l=n.value.length;if(n.value=s??"",o!==null){var u=n.value.length;a===o&&o===l&&u>l?(n.selectionStart=u,n.selectionEnd=u):(n.selectionStart=a,n.selectionEnd=Math.min(o,u))}}}),Un(e)==null&&n.value&&(t(Kc(n)?Qc(n.value):n.value),on!==null&&i.add(on)),cd(()=>{var r=e();n===document.activeElement&&i.has(si)||Kc(n)&&r===Qc(n.value)||n.type==="date"&&!r&&!n.value||r!==n.value&&(n.value=r??"")})}function Kc(n){var e=n.type;return e==="number"||e==="range"}function Qc(n){return n===""?null:+n}function $c(n,e){return n===e||n?.[Bs]===e}function Kt(n=rd(),e,t,i){var r=fn.r,s=qt;return ld(()=>{var a,o;return cd(()=>{a=o,o=i?.()||[],Un(()=>{$c(t(...o),n)||(e(n,...o),a&&$c(t(...a),n)&&e(null,...a))})}),()=>{let l=s;for(;l!==r&&l.parent!==null&&l.parent.f&Co;)l=l.parent;const u=()=>{o&&$c(t(...o),n)&&e(null,...o)},f=l.teardown;l.teardown=()=>{u(),f?.()}}}),n}function _d(n=!1){const e=fn,t=e.l.u;if(!t)return;let i=()=>tv(e.s);if(n){let r=0,s={};const a=Na(()=>{let o=!1;const l=e.s;for(const u in l)l[u]!==s[u]&&(s[u]=l[u],o=!0);return o&&r++,r});i=()=>c(a)}t.b.length&&Um(()=>{Th(e,i),Fu(t.b)}),Mn(()=>{const r=Un(()=>t.m.map(rg));return()=>{for(const s of r)typeof s=="function"&&s()}}),t.a.length&&Mn(()=>{Th(e,i),Fu(t.a)})}function Th(n,e){if(n.l.s)for(const t of n.l.s)c(t);e()}function l1(n){var e=No(0);return function(){return arguments.length===1?(Fe(e,c(e)+1),arguments[0]):(c(e),n())}}let ll=!1;function c1(n){var e=ll;try{return ll=!1,[n(),ll]}finally{ll=e}}function vt(n,e,t,i){var r=!qa||(t&mg)!==0,s=(t&gg)!==0,a=(t&_g)!==0,o=i,l=!0,u=void 0,f=()=>a&&r?(u??=Na(i),c(u)):(l&&(l=!1,o=a?Un(i):i),o);let d;if(s){var h=Bs in n||cg in n;d=ls(n,e)?.set??(h&&e in n?T=>n[e]=T:void 0)}var p,g=!1;s?[p,g]=c1(()=>n[e]):p=n[e],p===void 0&&i!==void 0&&(p=f(),d&&(r&&Lg(),d(p)));var x;if(r?x=()=>{var T=n[e];return T===void 0?f():(l=!0,T)}:x=()=>{var T=n[e];return T!==void 0&&(o=void 0),T===void 0?o:T},r&&(t&vg)===0)return x;if(d){var m=n.$$legacy;return(function(T,S){return arguments.length>0?((!r||!S||m||g)&&d(S?x():T),T):x()})}var _=((t&pg)!==0?Na:sd)(x);s&&c(_);var M=qt;return(function(T,S){if(arguments.length>0){const R=S?c(_):r&&s?ii(T):T;return Fe(_,R),o!==void 0&&(o=R),T}return(M.f&En)!==0?_.v:c(_)})}function Ja(n){fn===null&&Eg(),qa&&fn.l!==null?u1(fn).m.push(n):Mn(()=>{const e=Un(n);if(typeof e=="function")return e})}function u1(n){var e=n.l;return e.u??={a:[],b:[],m:[]}}e_();const f1="5";typeof window<"u"&&((globalThis.__svelte??={}).v??=new Set).add(f1);var d1=pt('<rect x="4" y="4" width="6.5" height="6.5" rx="1.6"></rect><rect x="13.5" y="4" width="6.5" height="6.5" rx="1.6"></rect><rect x="4" y="13.5" width="6.5" height="6.5" rx="1.6"></rect><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1.6"></rect>',1),h1=pt('<rect x="4" y="4" width="16" height="16" rx="3.5"></rect><path d="M8.6 8.6h.01M15.4 8.6h.01M12 12h.01M8.6 15.4h.01M15.4 15.4h.01" stroke-width="2.6"></path>',1),p1=pt('<path d="M12.6 3.8H20v7.4l-8.9 8.9a1.6 1.6 0 0 1-2.3 0l-5.1-5.1a1.6 1.6 0 0 1 0-2.3z"></path><circle cx="16" cy="7.9" r="1.2"></circle>',1),m1=pt('<rect x="4" y="4" width="6" height="6" rx="1.2"></rect><rect x="14" y="4" width="6" height="6" rx="1.2"></rect><rect x="4" y="14" width="6" height="6" rx="1.2"></rect><path d="M14 14h2.6v2.6M20 14v.01M14 20h2.6M20 17.4V20"></path>',1),v1=pt('<path d="M18 8V6.4A1.9 1.9 0 0 0 15.6 4.6L5 7.2A2 2 0 0 0 3.5 9.1V17.5a2 2 0 0 0 2 2h13a2 2 0 0 0 2-2V10a2 2 0 0 0-2-2H5"></path><path d="M16.4 13.8h.01" stroke-width="2.6"></path>',1),g1=pt('<circle cx="12" cy="12" r="8.5"></circle><path d="M3.5 12h17M12 3.5c2.4 2.4 3.6 5.2 3.6 8.5s-1.2 6.1-3.6 8.5c-2.4-2.4-3.6-5.2-3.6-8.5s1.2-6.1 3.6-8.5z"></path>',1),_1=pt('<circle cx="11" cy="11" r="7"></circle><path d="m20 20-3.5-3.5"></path>',1),x1=pt('<path d="M6 6l12 12M18 6 6 18"></path>'),y1=pt('<rect x="2.5" y="6.5" width="19" height="11" rx="2"></rect><circle cx="12" cy="12" r="2.5"></circle><path d="M6 9.5v5M18 9.5v5"></path>',1),M1=pt('<path d="M3.5 9.5 12 4.5l8.5 5M5 10v7M9.5 10v7M14.5 10v7M19 10v7M3.5 19.5h17"></path>'),S1=pt('<rect x="2.5" y="6.5" width="19" height="11" rx="2"></rect><path d="M8 15c1.8-.9 2.4-3.6 4.6-4 1.5-.3 2.4.5 2.8 1.4"></path><path d="M6.5 9.5h.01M17.5 14.5h.01"></path>',1),b1=pt('<path d="M5 12h14M13.5 6.5 19 12l-5.5 5.5"></path>'),w1=pt('<path d="m5 12.5 4.5 4.5L19 7.5"></path>'),E1=pt('<rect x="5" y="10.5" width="14" height="10" rx="2"></rect><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5"></path>',1),T1=pt('<circle cx="12" cy="12" r="8.5"></circle><path d="M12 7.5V12l3 2"></path>',1),A1=pt('<path d="m12 3.5 8.5 4.5-8.5 4.5L3.5 8z"></path><path d="m3.5 12 8.5 4.5 8.5-4.5M3.5 16l8.5 4.5 8.5-4.5"></path>',1),R1=pt('<path d="m6 9 6 6 6-6"></path>'),C1=pt('<path d="M12 5v14M5 12h14"></path>'),P1=pt('<path d="M5 12h14"></path>'),L1=pt('<circle cx="12" cy="12" r="8.5"></circle><path d="M12 11v5M12 8h.01"></path>',1),N1=pt('<path d="M14.5 6.5a4 4 0 0 0-5.3 5L3.5 17.2a1.8 1.8 0 0 0 2.5 2.5l5.8-5.7a4 4 0 0 0 5-5.3l-2.4 2.4-2.2-.5-.5-2.2z"></path>'),I1=pt('<path d="M13.5 9.5 5 18a1.8 1.8 0 0 0 2.5 2.5L16 12"></path><path d="M9.5 5.5c2.5-2 6-2 8.5.5l2.5 2.5-4 4-2.5-2.5-1.5.2-1.3-1.3.2-1.4z"></path>',1),D1=pt('<path d="M12 19.5S4 15 4 9.3A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 8 2.3c0 5.7-8 10.2-8 10.2z"></path>'),U1=pt('<rect x="4" y="4" width="16" height="16" rx="3"></rect><path d="M12 8.5v7M8.5 12h7"></path>',1),O1=pt('<path d="M3.5 7.5h16l1 3h-8.3l-.9 2.4a2 2 0 0 1-1.9 1.3H8.3L7.2 18.5H4l1.4-6L3.5 10.3z"></path><path d="M10.2 10.5v1.6"></path>',1),k1=pt('<path d="M7 3.5v6.5a2 2 0 0 0 4 0V3.5M9 12v8.5M9 3.5v5"></path><path d="M16.5 20.5v-7M16.5 13.5c-1.5 0-2-1.8-2-4.5s.8-5.5 2-5.5 2 2.8 2 5.5-.5 4.5-2 4.5z"></path>',1),F1=pt('<path d="M9.5 3.5h5M10.5 3.5v6L5.2 18a1.7 1.7 0 0 0 1.5 2.5h10.6a1.7 1.7 0 0 0 1.5-2.5l-5.3-8.5v-6"></path><path d="M7.8 14.5h8.4"></path>',1),z1=pt('<path d="m8.5 4-5 3 2 4 2-1v10h9V10l2 1 2-4-5-3a3.5 3.5 0 0 1-7 0z"></path>'),B1=pt('<path d="M7 4.5h10l3.5 5L12 20 3.5 9.5z"></path><path d="M3.5 9.5h17M9.5 9.5 12 20l2.5-10.5-2-5"></path>',1),G1=pt('<path d="M4 16.5v-4l2-5.5h12l2 5.5v4zM4 12.5h16"></path><path d="M6 16.5v2M18 16.5v2M7.5 14.5h.01M16.5 14.5h.01"></path>',1),H1=pt('<circle cx="8" cy="15" r="4"></circle><path d="m11 12 8.5-8.5M16 7l2.5 2.5"></path>',1),V1=pt('<path d="m12 3.8 2.5 5.1 5.6.8-4 3.9.9 5.6-5-2.6-5 2.6.9-5.6-4-3.9 5.6-.8z"></path>'),W1=pt('<path d="M4 11 12 4.5 20 11M6 9.5V19h12V9.5"></path><path d="M10 19v-5h4v5"></path>',1),X1=pt('<circle cx="9" cy="8.5" r="3"></circle><path d="M3.5 19c.3-3.2 2.4-5 5.5-5s5.2 1.8 5.5 5"></path><path d="M15.5 5.8a3 3 0 0 1 0 5.4M17 14.3c2 .6 3.2 2.200 3.500 4.700"></path>',1),Ah=pt('<path d="m12 3 8.5 4.5v9L12 21l-8.5-4.5v-9z"></path><path d="m3.5 7.5 8.5 4.5 8.5-4.5M12 12v9"></path>',1),q1=pt('<path d="M5 8.5h14l1 11.5H4z"></path><path d="M8.5 11V7a3.5 3.5 0 0 1 7 0v4"></path>',1),Y1=pt('<rect x="3.5" y="4" width="17" height="15" rx="2"></rect><circle cx="12" cy="11.5" r="3.5"></circle><path d="M12 8v1.5M12 13.5V15M8.5 11.5H10M14 11.5h1.5M6.5 19v1.5M17.5 19v1.5"></path>',1),J1=pt('<path d="M12 3.5 5 6v5.5c0 4.5 3 7.5 7 9 4-1.5 7-4.5 7-9V6z"></path>'),Z1=pt('<path d="M12 19V5.5M6.5 11 12 5.5l5.5 5.5"></path>'),K1=pt('<path d="M4.5 11V9.5a3 3 0 0 1 3-3h11M15.5 3.5l3 3-3 3M19.5 13v1.5a3 3 0 0 1-3 3h-11M8.5 20.5l-3-3 3-3"></path>'),Q1=pt('<rect x="3" y="7" width="18" height="11" rx="4"></rect><path d="M8 10.5v4M6 12.5h4M15 11.5h.01M17.5 13.5h.01"></path>',1),$1=pt('<rect x="6.5" y="6.5" width="11" height="11" rx="2"></rect>'),j1=pt('<rect x="4" y="9" width="16" height="11" rx="1.6"></rect><path d="M3 9h18M12 9v11M12 9C9.5 9 7 8 7 5.9 7 4.7 7.9 4 9 4c1.800 0 3 2.400 3 5zM12 9c2.500 0 5-1 5-3.100C17 4.700 16.100 4 15 4c-1.800 0-3 2.400-3 5z"></path>',1),ex=pt('<circle cx="12" cy="12" r="8.5"></circle><circle cx="12" cy="12" r="5"></circle><path d="M12 10v4"></path>',1),tx=pt('<path d="M3.5 7.5h17V11a1.500 1.500 0 0 0 0 3v3.500h-17V14a1.500 1.500 0 0 0 0-3z"></path><path d="M14.500 7.500v10" stroke-dasharray="2 2"></path>',1),nx=pt('<circle cx="12" cy="12" r="8.5"></circle><circle cx="12" cy="12" r="1.8"></circle><path d="M12 3.5v6.700M12 13.800v6.700M3.500 12h6.700M13.800 12h6.700M6 6l4.700 4.700M13.300 13.300 18 18M18 6l-4.700 4.700M10.700 13.300 6 18"></path>',1),ix=pt('<rect x="8" y="4" width="11" height="15" rx="1.8"></rect><path d="M5.500 7.500 5 18.500a1.800 1.800 0 0 0 1.700 2h8"></path>',1),rx=pt('<path d="M8.500 9a3.500 3.500 0 1 1 5 3.200c-1 .5-1.500 1.200-1.500 2.300M12 18h.01"></path>'),sx=pt('<path d="M12 4 3 19.5h18z"></path><path d="M12 10v4.5M12 17h.01"></path>',1),ax=pt('<svg class="icon svelte-13so817" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><!></svg>');function Ln(n,e){let t=vt(e,"size",3,null);var i=ax(),r=G(i);{var s=H=>{var X=d1();z(H,X)},a=H=>{var X=h1();z(H,X)},o=H=>{var X=p1();z(H,X)},l=H=>{var X=m1();z(H,X)},u=H=>{var X=v1();z(H,X)},f=H=>{var X=g1();z(H,X)},d=H=>{var X=_1();z(H,X)},h=H=>{var X=x1();z(H,X)},p=H=>{var X=y1();z(H,X)},g=H=>{var X=M1();z(H,X)},x=H=>{var X=S1();z(H,X)},m=H=>{var X=b1();z(H,X)},_=H=>{var X=w1();z(H,X)},M=H=>{var X=E1();z(H,X)},T=H=>{var X=T1();z(H,X)},S=H=>{var X=A1();z(H,X)},R=H=>{var X=R1();z(H,X)},E=H=>{var X=C1();z(H,X)},v=H=>{var X=P1();z(H,X)},y=H=>{var X=L1();z(H,X)},C=H=>{var X=N1();z(H,X)},w=H=>{var X=I1();z(H,X)},A=H=>{var X=D1();z(H,X)},U=H=>{var X=U1();z(H,X)},P=H=>{var X=O1();z(H,X)},N=H=>{var X=k1();z(H,X)},k=H=>{var X=F1();z(H,X)},W=H=>{var X=z1();z(H,X)},B=H=>{var X=B1();z(H,X)},ne=H=>{var X=G1();z(H,X)},K=H=>{var X=H1();z(H,X)},j=H=>{var X=V1();z(H,X)},de=H=>{var X=W1();z(H,X)},xe=H=>{var X=X1();z(H,X)},pe=H=>{var X=Ah();z(H,X)},ee=H=>{var X=q1();z(H,X)},ve=H=>{var X=Y1();z(H,X)},Me=H=>{var X=J1();z(H,X)},re=H=>{var X=Z1();z(H,X)},V=H=>{var X=K1();z(H,X)},se=H=>{var X=Q1();z(H,X)},Q=H=>{var X=$1();z(H,X)},ae=H=>{var X=j1();z(H,X)},Y=H=>{var X=ex();z(H,X)},te=H=>{var X=tx();z(H,X)},O=H=>{var X=nx();z(H,X)},q=H=>{var X=ix();z(H,X)},ie=H=>{var X=rx();z(H,X)},Se=H=>{var X=sx();z(H,X)},ye=H=>{var X=Ah();z(H,X)};ke(r,H=>{e.name==="grid"?H(s):e.name==="dice"?H(a,1):e.name==="tag"?H(o,2):e.name==="qr"?H(l,3):e.name==="wallet"?H(u,4):e.name==="globe"?H(f,5):e.name==="search"?H(d,6):e.name==="x"?H(h,7):e.name==="cash"?H(p,8):e.name==="bank"?H(g,9):e.name==="dirty"?H(x,10):e.name==="arrow"?H(m,11):e.name==="check"?H(_,12):e.name==="lock"?H(M,13):e.name==="clock"?H(T,14):e.name==="stack"?H(S,15):e.name==="chev-down"?H(R,16):e.name==="plus"?H(E,17):e.name==="minus"?H(v,18):e.name==="info"?H(y,19):e.name==="wrench"?H(C,20):e.name==="hammer"?H(w,21):e.name==="heart"?H(A,22):e.name==="medical"?H(U,23):e.name==="pistol"?H(P,24):e.name==="food"?H(N,25):e.name==="flask"?H(k,26):e.name==="shirt"?H(W,27):e.name==="gem"?H(B,28):e.name==="car"?H(ne,29):e.name==="key"?H(K,30):e.name==="star"?H(j,31):e.name==="home"?H(de,32):e.name==="users"?H(xe,33):e.name==="box"?H(pe,34):e.name==="bag"?H(ee,35):e.name==="vault"?H(ve,36):e.name==="shield"?H(Me,37):e.name==="up"?H(re,38):e.name==="repeat"?H(V,39):e.name==="game"?H(se,40):e.name==="stop"?H(Q,41):e.name==="gift"?H(ae,42):e.name==="coin"?H(Y,43):e.name==="ticket"?H(te,44):e.name==="wheel"?H(O,45):e.name==="cards"?H(q,46):e.name==="question"?H(ie,47):e.name==="alert"?H(Se,48):H(ye,-1)})}_e(()=>_t(i,t()?`width:calc(${t()} * var(--u));height:calc(${t()} * var(--u))`:"")),z(n,i)}var ox=ce('<img alt="" draggable="false"/>'),lx=ce('<span class="svelte-hr476q"> </span>'),cx=ce('<div class="ph svelte-hr476q"><!></div>'),ux=ce('<div class="pic svelte-hr476q"><!></div>');function cv(n,e){yt(e,!0);let t=vt(e,"src",3,null),i=vt(e,"srcs",3,null),r=vt(e,"label",3,""),s=vt(e,"glyph",3,null),a=vt(e,"fit",3,"contain"),o=vt(e,"eager",3,!1);const l=oe(()=>(i()&&i().length?i():t()?[t()]:[]).filter(Boolean)),u=oe(()=>c(l).join("|")),f=oe(()=>(Array.from(String(r()||"").trim())[0]||"?").toUpperCase());let d=tt(0),h=tt(!1);Um(()=>{c(u),Fe(d,0),Fe(h,!1)});const p=oe(()=>c(l)[c(d)]);function g(){Fe(h,!1),Fe(d,c(d)+1)}function x(S){S.complete&&S.naturalWidth>0&&Fe(h,!0)}var m=ux(),_=G(m);{var M=S=>{var R=Ht(),E=ht(R);Ys(E,()=>c(p),v=>{var y=ox();let C;jt(y,w=>x?.(w)),_e(()=>{xt(y,"src",c(p)),xt(y,"loading",o()?"eager":"lazy"),xt(y,"decoding",o()?"sync":"async"),_t(y,`object-fit:${a()??""}`),C=Ke(y,1,"svelte-hr476q",null,C,{loaded:c(h)})}),tn("load",y,()=>Fe(h,!0)),tn("error",y,g),z(v,y)}),z(S,R)},T=S=>{var R=cx(),E=G(R);{var v=C=>{Ln(C,{get name(){return s()}})},y=C=>{var w=lx(),A=Te(w,!0);_e(()=>me(A,c(f))),z(C,w)};ke(E,C=>{s()?C(v):C(y,-1)})}z(S,R)};ke(_,S=>{c(p)?S(M):S(T,-1)})}z(n,m),Mt()}const lr=typeof window.GetParentResourceName=="function",fx=lr?window.GetParentResourceName():"raven_gameshop";async function Gn(n,e={}){if(!lr)return{ok:!0};try{return await(await fetch(`https://${fx}/${n}`,{method:"POST",headers:{"Content-Type":"application/json; charset=UTF-8"},body:JSON.stringify(e)})).json()}catch{return{ok:!1}}}function dx(n){const e=t=>{t.data&&typeof t.data.action=="string"&&n(t.data)};return window.addEventListener("message",e),()=>window.removeEventListener("message",e)}let hx=0;const Vr=n=>(e,t,i={})=>({id:++hx,kind:n,name:e,label:t,count:1,rarity:1,chance:1,...i}),St=Vr("item"),Xt=(n,e={})=>Vr("account")("money","Cash",{count:n,...e}),rr=Vr("weapon"),Ti=Vr("vehicle"),io=(n="Nothing",e={})=>Vr("nothing")("nothing",n,e),rs=n=>[{id:"account:money",kind:"account",name:"money",label:"Cash",count:n}],Sr=(n,e)=>[{id:`item:${n}`,kind:"item",name:n,label:e,count:1}],sr=n=>[{id:"custom:points",kind:"custom",name:"points",label:"Points",count:n}],ei=n=>[{id:"custom:donate",kind:"custom",name:"donate",label:"Donate",count:n}],uv={kind:"random",most:10,skip:!0,always:[],limits:[],cost:[]},ba={reel:{title:"Street case",set:{name:"street_case",label:"Street case",description:"A legendary prize after 40 at the latest",style:"reel",icon:"box",cost:Sr("street_case","Street case"),prizes:[St("bread","Bread",{count:3,chance:40}),St("bandage","Bandage",{count:2,chance:30}),St("fixkit","Repair kit",{rarity:2,chance:18}),Xt(3e3,{most:8e3,rarity:3,chance:9}),rr("WEAPON_PISTOL","Pistol",{ammo:50,rarity:4,chance:2}),Ti("sultan","Sultan",{rarity:4,chance:1})]},state:{points:27},held:{"item:street_case":14},targets:[4,5],after:40},slot:{title:"Lucky slots",set:{name:"lucky_slots",label:"Lucky slots",style:"slot",icon:"game",slot:{reels:3,rows:3},cost:rs(500),prizes:[io("Nothing",{chance:70}),Xt(1e3,{chance:20}),Xt(2500,{rarity:2,chance:7}),Xt(1e4,{rarity:3,chance:2.5}),Xt(1e5,{rarity:5,chance:.5})]},held:{"account:money":18450}},capsule:{title:"Gachapon",tabs:[{index:1,label:"Street series"},{index:2,label:"Crown series"}],set:{name:"gacha_street",label:"Street series",style:"capsule",icon:"coin",cost:rs(1e3),prizes:[St("bread","Bread",{count:2,chance:35}),St("water","Water",{count:2,chance:35}),St("bandage","Bandage",{rarity:2,chance:20}),St("medikit","First aid kit",{rarity:3,chance:8}),Ti("bmx","BMX",{rarity:4,chance:1}),Ti("sanchez","Sanchez",{rarity:4,chance:1})]},state:{points:41},held:{"account:money":18450},targets:[4,5],after:60,choose:!0},crown:{title:"Gachapon",tabs:[{index:1,label:"Street series"},{index:2,label:"Crown series"}],tab:2,set:{name:"gacha_crown",label:"Crown series",style:"capsule",icon:"coin",ways:[rs(5e3),ei(25),sr(60)],prizes:[St("bandage","Bandage",{count:3,chance:60}),St("fixkit","Repair kit",{count:2,rarity:2,chance:35}),Xt(25e3,{rarity:3,chance:4.9}),Ti("adder","Adder",{rarity:5,chance:.1,stock:1})]},held:{"account:money":18450,"custom:donate":120,"custom:points":45}},wheel:{title:"Wheel of fortune",set:{name:"fortune_wheel",label:"Wheel of fortune",style:"wheel",icon:"wheel",most:1,limits:[{count:1,per:"player"}],prizes:[io("Not today",{chance:25}),Xt(500,{chance:25}),St("bread","Bread",{count:10,chance:20}),Xt(2e3,{rarity:2,chance:15}),St("medikit","First aid kit",{count:2,rarity:2,chance:10}),Xt(2e4,{rarity:3,chance:4}),Ti("sultan","Sultan",{rarity:4,chance:1})]},state:{limits:[{used:0,left:0}]}},cards:{title:"Tarot deck",set:{name:"tarot_deck",label:"Tarot deck",description:"Three cards, never the same twice",style:"cards",icon:"cards",rolls:3,cost:Sr("tarot_deck","Tarot deck"),prizes:[St("bread","Bread",{count:5,chance:30}),St("water","Water",{count:5,chance:30}),St("bandage","Bandage",{count:5,chance:20}),Vr("list")("tools","Tools",{rarity:2,chance:14}),Xt(1e4,{rarity:3,chance:6})]},held:{"item:tarot_deck":3}},scratch:{title:"Scratch ticket",set:{name:"scratch_ticket",label:"Scratch ticket",description:"Scratch the silver off",style:"scratch",icon:"ticket",cost:Sr("scratch_ticket","Scratch ticket"),prizes:[io("No luck",{chance:60}),Xt(500,{chance:28}),Xt(2500,{rarity:2,chance:10}),Xt(5e4,{rarity:3,chance:1.9}),Xt(5e5,{rarity:5,chance:.1})]},held:{"item:scratch_ticket":5}},sticks:{title:"Fortune sticks",set:{name:"fortune_sticks",label:"Fortune sticks",description:"Shake the cup and read what falls out",style:"sticks",icon:"star",cost:rs(200),prizes:[io("Wait for a better day",{chance:40}),St("water","A calm day",{count:3,chance:30}),Xt(800,{label:"Money finds you",rarity:2,chance:25}),Xt(7777,{label:"Great fortune",rarity:3,chance:5})]},held:{"account:money":18450}},board:{title:"Ticket board",set:{name:"ticket_board",label:"Ticket board",description:"Every ticket is there only once",style:"board",icon:"ticket",pool:!0,cost:rs(1500),last:Xt(25e3,{rarity:4}),prizes:[St("bread","Bread",{count:5,chance:58,stock:60,left:39}),St("bandage","Bandage",{count:5,rarity:2,chance:27,stock:25,left:18}),Xt(1e4,{rarity:3,chance:12,stock:12,left:8}),Ti("sultan","Sultan",{rarity:4,chance:3,stock:3,left:2})]},held:{"account:money":18450}},box:{title:"Starter box",set:{name:"starter_box",label:"Starter box",description:"Everything a new citizen needs",kind:"all",style:"box",icon:"gift",most:5,cost:Sr("starter_box","Starter box"),prizes:[St("bread","Bread",{count:5,chance:100}),St("water","Water",{count:5,chance:100}),Xt(2500,{chance:100}),St("bandage","Bandage",{count:3,rarity:2,chance:100}),St("medikit","First aid kit",{rarity:3,chance:25})]},held:{"item:starter_box":2}},choose:{title:"Weapon crate",set:{name:"weapon_crate",label:"Weapon crate",description:"Take one of these",kind:"pick",pick:1,style:"choose",icon:"shield",most:1,cost:Sr("weapon_crate","Weapon crate"),prizes:[rr("WEAPON_BAT","Baseball Bat"),rr("WEAPON_KNIFE","Knife",{rarity:2,chance:0,owned:!0}),rr("WEAPON_PISTOL","Pistol",{ammo:24,rarity:4})]},held:{"item:weapon_crate":1}},lootbox:{title:"Supply box",set:{name:"supply_box",label:"Supply box",description:"Four things in every box",style:"lootbox",icon:"box",rolls:4,cost:Sr("supply_box","Supply box"),prizes:[St("bread","Bread",{count:5,chance:38}),St("water","Water",{count:5,chance:30}),Xt(5e3,{rarity:2,chance:18}),St("medikit","First aid kit",{rarity:3,chance:11}),rr("WEAPON_PISTOL","Pistol",{ammo:50,rarity:4,chance:3})]},state:{points:12},held:{"item:supply_box":6},targets:[4],after:30},gate:{title:"The old gate",set:{name:"old_gate",label:"The old gate",description:"Whatever is behind it is yours",style:"gate",icon:"key",cost:Sr("gate_key","Gate key"),prizes:[St("bandage","Bandage",{count:5,chance:40}),St("fixkit","Repair kit",{count:2,chance:26}),Xt(1e4,{rarity:2,chance:20}),St("medikit","First aid kit",{count:3,rarity:3,chance:9}),Ti("sanchez","Sanchez",{rarity:4,chance:4}),Ti("adder","Adder",{rarity:5,chance:1,stock:1})]},state:{points:33},held:{"item:gate_key":3},targets:[4,5],after:50},coin:{title:"Heads or tails",set:{name:"coin_toss",label:"Heads or tails",description:"Call the side before it lands",style:"coin",icon:"coin",most:5,cost:rs(1e3),prizes:[io("The other side",{chance:55}),Xt(2e3,{chance:40}),Xt(1e4,{rarity:3,chance:5})]},held:{"account:money":18450}},everything:{title:"Newcomer set",set:{name:"newcomer_set",label:"Newcomer set",description:"Everything for the first days in the city",kind:"all",style:"panel",icon:"gift",most:5,cost:Sr("newcomer_set","Newcomer set"),prizes:[St("bread","Bread",{count:5,chance:100,description:"Fills you up"}),St("water","Water",{count:5,chance:100,description:"Against thirst"}),Xt(2500,{chance:100}),St("bandage","Bandage",{count:3,chance:100,description:"Stops a wound from bleeding"}),St("medikit","First aid kit",{rarity:3,chance:100}),Ti("bmx","BMX",{rarity:2,chance:100})]},held:{"item:newcomer_set":2}},one:{title:"Tool choice",set:{name:"tool_choice",label:"Tool choice",description:"Take the one you need",kind:"pick",pick:1,style:"panel",icon:"wrench",cost:Sr("tool_choice","Tool choice"),prizes:[St("fixkit","Repair kit",{count:2,most:4,rarity:2,description:"Gets a car going again"}),St("medikit","First aid kit",{count:1,most:3,rarity:3,description:"Heals you completely"}),St("bandage","Bandage",{count:10,description:"Stops a wound from bleeding"}),rr("WEAPON_BAT","Baseball Bat",{rarity:2,chance:0,owned:!0})]},held:{"item:tool_choice":3}},surprise:{title:"Surprise bag",set:{name:"surprise_bag",label:"Surprise bag",kind:"random",style:"panel",icon:"question",ways:[rs(1e3),ei(5)],prizes:[St("bread","Bread",{count:3,chance:34}),St("water","Water",{count:3,chance:30}),St("bandage","Bandage",{count:2,chance:16}),St("fixkit","Repair kit",{rarity:2,chance:10}),Xt(3e3,{rarity:2,chance:5}),St("medikit","First aid kit",{rarity:3,chance:3}),rr("WEAPON_PISTOL","Pistol",{rarity:4,chance:1.5}),Ti("sultan","Sultan",{rarity:4,chance:.5})]},held:{"account:money":18450,"custom:donate":12}},shop:{title:"Point exchange",set:{name:"point_shop",label:"Point exchange",description:"Trade the points of what you had already",kind:"pick",pick:1,style:"shop",icon:"gem",rotate:{every:"week"},purse:[...sr(1),...ei(1)],prizes:[St("bandage","Bandage",{count:3,fixed:!0,ways:[sr(20)]}),St("fixkit","Repair kit",{rarity:2,fixed:!0,ways:[sr(40)]}),St("water","Water",{count:10,fixed:!0,ways:[sr(15)]}),St("medikit","First aid kit",{count:2,rarity:2,ways:[sr(60),ei(15)],description:"Heals you completely"}),Xt(1e4,{rarity:3,uses:2,ways:[sr(100)]}),Ti("sanchez","Sanchez",{rarity:4,once:!0,chance:0,owned:!0,ways:[sr(900)]}),St("medikit","Holiday kit",{count:10,rarity:5,timed:!0,ends:19e4,uses:1,ways:[sr(120)],description:"Ten kits, one time only"})]},state:{over:284e3},held:{"custom:points":320,"custom:donate":120}},market:{title:"Black market",set:{name:"black_market",label:"Black market",description:"Six offers only you can see",kind:"pick",pick:1,style:"market",icon:"question",rotate:{every:"week",personal:!0},purse:ei(1),prizes:[St("medikit","First aid kit",{count:5,rarity:2,off:25,uses:1,ways:[ei(140)]}),rr("WEAPON_KNIFE","Knife",{rarity:3,off:42,uses:1,ways:[ei(220)]}),Xt(25e3,{rarity:3,off:15,uses:0,chance:0,ways:[ei(260)]}),rr("WEAPON_PISTOL","Pistol",{rarity:4,off:33,uses:1,ways:[ei(800)]}),St("fixkit","Repair kit",{count:5,rarity:2,off:50,uses:1,ways:[ei(180)]}),Ti("adder","Adder",{rarity:5,off:18,uses:1,ways:[ei(9e3)]})]},state:{over:97e3,term:1},held:{"custom:donate":640}},again:{title:"Supply box",like:"lootbox",dup:!0,state:{points:12,again:[]}},waiting:{title:"Street case",like:"reel",state:{waiting:3,points:27}}},fv=[{name:"common",label:"Common",color:"#8b93a7"},{name:"rare",label:"Rare",color:"#3d9bff"},{name:"epic",label:"Epic",color:"#a76bff"},{name:"legendary",label:"Legendary",color:"#ffb340"},{name:"mythic",label:"Mythic",color:"#3fe0c5"}],px=Object.keys(ba);function mx(n,e=0){const t={...ba[n].like?ba[ba[n].like]:{},...ba[n]},i={...uv,...t.set},r=Array.from({length:e},(s,a)=>St(`thing_${a}`,`Thing ${a+1}`,{count:a+1,rarity:1+a%4,chance:4}));return i.kind==="pick"?i.always=[...i.always,...r]:i.prizes=[...i.prizes,...r],e&&(i.many=!0),i.ways??=[i.cost],t.targets&&(i.guarantee={after:t.after,choose:t.choose,targets:t.targets.map(s=>i.prizes[s].id)}),JSON.parse(JSON.stringify({action:"open",set:i,title:t.title,tabs:t.tabs??[],tab:t.tab??1,held:t.held??{},state:{left:i.prizes.filter(s=>s.stock).map(s=>[s.id,s.left??s.stock]),chances:i.prizes.filter(s=>s.chance>0).map(s=>[s.id,s.chance]),owned:i.prizes.filter(s=>s.owned).map(s=>s.id),limits:[],closed:[],uses:i.prizes.filter(s=>s.uses!=null).map(s=>[s.id,s.uses]),off:i.prizes.filter(s=>s.off).map(s=>[s.id,s.off]),ends:i.prizes.filter(s=>s.ends).map(s=>[s.id,s.ends]),...t.state},dup:t.dup,options:{speed:1,each:!1,showOnly:!1},rarities:fv,big:"legendary",images:"",vehicles:"",icons:{money:"cash",bank:"bank",black_money:"dirty"},customs:{points:{icon:"gem"},donate:{icon:"star"}}}))}function vx(n,e,t,i){const{set:r,state:s}=n,a=new Map(s.chances),o=()=>{if(i)return r.prizes.find(d=>d.rarity>=i)??r.prizes[0];let f=Math.random()*[...a.values()].reduce((d,h)=>d+h,0);return r.prizes.find(d=>(f-=a.get(d.id)??0)<0)??r.prizes[0]},l=[];for(let f=0;f<e;f++)if(r.kind==="all")l.push(...r.prizes.filter(d=>Math.random()*100<d.chance));else if(r.kind==="pick")l.push(...t.map(d=>r.prizes[d-1]));else if(r.many)l.push(...r.prizes);else for(let d=0;d<(r.rolls??1);d++)l.push(o());l.push(...r.always);const u={...s,points:s.points==null?void 0:(s.points+e)%r.guarantee.after};return u.left=s.left.map(([f,d])=>[f,Math.max(0,d-l.filter(h=>h.id===f).length)]),s.limits.length&&(u.limits=[{used:1,left:36120}]),{action:"drawn",results:l.map((f,d)=>({top:f.id,prize:f,count:n.dup&&d%2?40:f.count,points:n.dup&&d%2?"Points":void 0})),state:u}}const dv={close:"Close",go:{box:"Open",reel:"Open",choose:"Take it",panel:"Open",shop:"Exchange",market:"Buy",cards:"Deal the cards",scratch:"Get a card",slot:"Spin",capsule:"Insert and turn",wheel:"Spin the wheel",sticks:"Shake",board:"Draw a ticket",lootbox:"Open",gate:"Open the gate",coin:"Toss"},credit:"Credit",bet:"Bet",win:"Win",heads:"Heads",tails:"Tails",call:"Your call",again:"Again",skip:"Skip",done:"Done",choose:"Choose %s",chosen:"%s of %s chosen",always:"Always",once:"One per player",again_worth:"You have this, again it is %s %s",again_got:"You had it already",pay:"Pay with",kinds:{all:"You get everything",pick:"Choose %s",random:"One of these",randoms:"%s of these"},off:"%s%% off",shelf:{hour:"This hour",day:"Today",week:"This week",month:"This month",now:"Right now",timed:"For a short time",fixed:"Always here"},ends:"%s left",changes:"New in %s",bought:"Bought",buys:"%s more",market_hint:"Turn a card over to see your offer",price:"Price",free:"Free",have:"You have %s",missing:"%s missing",amount:"Amount",max:"Max",guarantee:"Guaranteed in %s",guarantee_next:"The next one is guaranteed",guarantee_of:"%s of %s",lock_pick:"Choose the prize you want from the guarantee",locked:"Your guaranteed prize",lock:"Lock this one",only_one:"The only one on the server",left:"%s left",gone:"Gone",left_total:"%s of %s left",last:"Last one",last_prize:"The last ticket also gets",guaranteed:"Guaranteed",limit_left:"%s of %s left",limit_again:"Again in %s",limit_over:"Used up",owned:"You have this",unknown:"Unknown",nothing:"Nothing",nothing_title:"Not this time",you_got:"You got",waiting:"%s things wait for you",waiting_hint:"Make room, then take them",take_waiting:"Take them",flip_one:"Choose a card",flip_rest:"Turn over all of them",scratch_hint:"Scratch here",ticket_hint:"Choose a ticket",sold_out:"Nothing left",rounds:"Ammo %s",idle_soon:"Closes in %s seconds",d:"d",h:"h",m:"m",s:"s",shop:{front:"Home",topup:"Top up",history:"History",all:"Show all",packages:"Packages",look:"Have a look",closed:"Closed right now",opens:"Opens in %s",owned:"You have %s",empty:"Nothing is sold here right now",bonus:"bonus",left:"%s left",again:"Again in %s",bought:"Bought",own:"Your own amount",own_range:"%s to %s",get:"You get",with_bonus:"%s of it is a bonus",choose_first:"Choose a package or type an amount.",way:"Pay with",way_amount:"This way to pay does not take that amount",no_way:"There is no way to pay right now.",pay:"Pay %s",pay_none:"Pay",to_web:"Open the web shop",link_open:"The page opens outside of the game",brings:"Brings %s points",copy:"Copy",copied:"Copied",step_scan:"Scan the code with the app of your bank and send the exact amount.",step_send:"Send the exact amount to this account.",step_slip:"Hand in the slip here.",gift_1:"Make a gift link over %s for one person in the wallet app.",gift_2:"Hand in the link here.",drop:"Choose the picture of the slip",drop_hint:"Or paste it with Ctrl+V. Only its QR code is read, the picture stays with you.",reading:"Reading the picture",checking:"Checking",no_code:"There is no QR code of a slip in this picture. Try the whole picture from the app of your bank.",slip_field:"Or a link to the picture",gift_field:"The gift link",hand_in:"Hand in",time:"%s to pay",time_over:"Time is over. Do not send money any more, a slip from before still counts.",cancel:"Cancel the order",paid:"Paid",paid_hint:"Thank you. Everything is yours now.",back:"Back to the shop",tops:"Top ups",opens_tab:"Boxes",loading:"One moment",no_tops:"You did not top up yet.",no_opens:"You did not open anything yet.",status:["Not paid yet","Being checked","Paid","The staff looks at it","Refused","Cancelled"]}},br=(n,e,t={})=>{const i=ba[e],r={...uv,...i.set},s=[...r.prizes].filter(a=>a.kind!=="nothing").sort((a,o)=>o.rarity-a.rarity).slice(0,4);return{index:n,name:r.name,label:r.label,description:r.description,kind:r.kind,style:e,icon:r.icon,ways:r.ways??[r.cost],rotate:r.rotate?.every,best:s,...t}};function gx(n){const e=(t,i,r,s={})=>({index:t,name:i,label:i,price:r*100,points:r,gives:[],...s});return JSON.parse(JSON.stringify({action:"store",locale:dv,rarities:fv,big:"legendary",images:"",vehicles:"",icons:{money:"cash",bank:"bank",black_money:"dirty"},held:{},customs:{points:{icon:"gem",label:"Points"},donate:{icon:"star",label:"Donate"},box_surprise_box:{icon:"gift",label:"Surprise box"}},store:{label:"Game shop",purse:["donate","points"],featured:[1,5],sections:[{name:"boxes",label:"Boxes",icon:"gift",sets:[1,2,3,4]},{name:"luck",label:"Luck",icon:"dice",sets:[7,8,9]},{name:"market",label:"Market",icon:"tag",sets:[5,6]}],sets:[br(1,"lootbox",{label:"Surprise box",description:"Kept in the shop, not in your bag",token:"box_surprise_box",ways:[ei(30),sr(80)]}),br(2,"crown",{ways:[ei(10)]}),br(3,"capsule",{ways:[rs(500)]}),br(4,"gate",{ways:[ei(45)]}),br(5,"market",{best:[]}),br(6,"shop"),br(7,"coin"),br(8,"wheel"),br(9,"scratch")],promotions:[{index:1,name:"holidays",label:"Holiday bonus",description:"20 percent more points on every top up",color:"#ffb340",go:"topup",bonus:20},{index:2,name:"night",label:"Black market",description:"New offers every week, turn a card to see yours",go:"black_market"}],topup:{custom:"donate",symbol:"฿",rate:1,own:{least:2e3,most:5e5,quick:[5e3,1e4,3e4,5e4,1e5]},minutes:30},packages:[e(1,"Handful of points",100),e(2,"Bag of points",300,{points:330}),e(3,"Case of points",500,{points:575,tag:"Popular"}),e(4,"Vault of points",1e3,{points:1200,tag:"Best value"}),e(5,"Starter pack",59,{points:50,description:"Once for every player",gives:[Vr("custom")("box_surprise_box","Surprise box",{count:3}),Xt(1e4)]}),e(6,"Holiday pack",199,{points:220,color:"#ffb340",description:"Only during the holidays",gives:[Vr("custom")("box_surprise_box","Surprise box",{count:10})]})],channels:[{index:1,name:"promptpay",kind:"promptpay",label:"PromptPay QR",icon:"qr",account:"0800000000",holder:"Your Name",slip:!0},{index:2,name:"bank",kind:"bank",label:"Bank transfer",icon:"bank",bank:"Your bank",account:"000-0-00000-0",holder:"Your Name",slip:!0},{index:3,name:"wallet",kind:"wallet",label:"TrueMoney Wallet",icon:"wallet",account:"0800000000",holder:"Your Name",slip:!0},{index:4,name:"voucher",kind:"voucher",label:"TrueMoney gift link",icon:"gift"},{index:5,name:"web",kind:"link",label:"Web shop",icon:"globe",url:"https://example.tebex.io"}]},numbers:{customs:{donate:640,points:320,box_surprise_box:3},promos:[1,1036800,2,0],sets:[3,5400],channels:[1,2,3,4,5],bonus:20,packages:[1,1e4,100,120,-1,0,2,3e4,330,66,-1,0,3,5e4,575,115,-1,0,4,1e5,1200,240,-1,0,5,5900,50,10,1,0,6,19900,220,44,2,1036800]},order:n?{id:12,package:n===1?6:0,channel:n,amount:19900,points:264,status:1,seconds:1694,code:n===1?"00020101021229370016A000000677010111011300668000000005802TH53037645406199.006304A1F6":void 0}:null}))}function _x(n){const e=Math.floor(Date.now()/1e3),t=n===1?[["Holiday pack","PromptPay QR",19900,264,4,900],["Case of points","PromptPay QR",5e4,690,3,86400],[void 0,"TrueMoney gift link",5e3,60,3,19e4],["Bag of points","Bank transfer",3e4,396,6,4e5],["Handful of points","Bank transfer",1e4,200,5,7e5]].map(([i,r,s,a,o,l],u)=>({id:31-u,label:i,channel:r,amount:s,points:a,status:o,at:e-l})):[{label:"Surprise box",count:1,paid:[Vr("custom")("box_surprise_box","Surprise box")],got:[St("bandage","Bandage",{count:4}),St("fixkit","Repair kit"),Xt(3e3),St("medikit","First aid kit",{count:2})],at:e-300},{label:"Lucky slots",count:5,paid:[Xt(5e3)],got:[Xt(2500)],at:e-9e3},{label:"Black market",count:1,paid:ei(800),got:[rr("WEAPON_PISTOL","Pistol")],at:e-9e4}];return{action:"history",kind:n,rows:t}}const hv=new Intl.NumberFormat("en-US");function ri(n){return hv.format(Math.floor(Number(n)||0))}function Or(n){n=Math.floor(Number(n)||0);const e=Math.abs(n);if(e<1e5)return hv.format(n);const[t,i]=e<1e6?[1e3,"K"]:e<1e9?[1e6,"M"]:[1e9,"B"];return`${n<0?"-":""}${(Math.floor(e/t*10)/10).toFixed(1).replace(/\.0$/,"")}${i}`}function pv(n){return n=Number(n)||0,n>0&&n<.01?"<0.01%":`${Number(n.toFixed(n>=10?1:2))}%`}function Ut(n,...e){let t=0;return String(n??"").replace(/%[sd]/g,()=>String(e[t++]??""))}function Wr(n,e={}){n=Math.max(0,Math.ceil(n));const t=(a,o)=>`${a}${e[o]??o}`,i=Math.floor(n/86400),r=Math.floor(n%86400/3600),s=Math.floor(n%3600/60);return i>0?`${t(i,"d")} ${t(r,"h")}`:r>0?`${t(r,"h")} ${t(s,"m")}`:s>0?`${t(s,"m")} ${t(n%60,"s")}`:t(n,"s")}const mv=(n,e)=>e&&n?.[e]||null;function xx(n,e,t=!1){const i=mv(n,e);return i&&!(t&&i.base===e)?i:null}const yx=(n,e)=>mv(n,e)?.pictures||[e];function Mx(n){if(typeof GetParentResourceName!="function")return;const e=()=>fetch(`https://${GetParentResourceName()}/itemPieces`,{method:"POST",body:"{}"}).then(t=>t.json()).then(t=>n(t||{})).catch(()=>{});window.addEventListener("message",t=>t.data?.action==="itemPieces"&&e()),e()}function Gt(n){return Array.isArray(n)?n:[]}function vv(n,e,t,i){const r=String((n.kind==="vehicle"?t:e)||"").replace(/\/+$/,""),s=n.image?[/[/:]/.test(n.image)?n.image:`${r}/${n.image}`]:[];if(n.kind==="nothing"||n.kind==="list"||!n.name)return s;const a=n.kind==="item"?yx(i,n.name):[n.name];return[...s,...a.map(o=>`${r}/${o}.png`)]}function Sx(n,e,t){return n.kind==="account"?e?.[n.name]??"cash":n.kind==="custom"?t?.[n.name]?.icon??"star":n.kind==="vehicle"?"car":n.kind==="list"?"gift":n.kind==="nothing"?"x":null}function Xr(n,e=n.count,t=null){if(["nothing","vehicle","weapon","list"].includes(n.kind))return"";const i=t>e?`${Or(e)}-${Or(t)}`:Or(e);return n.kind==="account"?`$${i}`:e>1||t>e?`x${i}`:""}function kr(n){return new Map(Gt(n).map(([e,t])=>[e,t]))}function Oa(n,e){return Gt(n)[(Number(e)||1)-1]??{name:"common",label:"",color:"#8b93a7"}}function bx(n,e){const t=Gt(n).findIndex(i=>i.name===e);return t<0?1:t+1}function _s(n){return(n.prize.kind==="nothing"?0:n.prize.rarity??1)+(n.last?.5:0)}function uc(n){return Gt(n).reduce((e,t)=>!e||_s(t)>_s(e)?t:e,null)}function ka(n){const e=new Map;for(const t of Gt(n)){const{kind:i,name:r,label:s}=t.prize,a=!t.points&&(i==="vehicle"||i==="weapon"||i==="nothing"),o=`${i}:${r}:${s}:${t.points??""}`,l=e.get(o);l?(a?l.times+=1:l.count+=t.count,l.guaranteed=l.guaranteed||t.guaranteed,l.last=l.last||t.last):e.set(o,{...t,times:1})}return[...e.values()].sort((t,i)=>_s(i)-_s(t))}function ju(n,e){if(!n?.pool)return null;const t=kr(e?.left),i=Gt(n.prizes);return{left:i.reduce((r,s)=>r+(t.get(s.id)??0),0),of:i.reduce((r,s)=>r+(s.stock??0),0)}}function xd(n,e,t=0){return Gt(n?.limits).map((i,r)=>{const s=Gt(e?.limits)[r];if(!s)return null;const a=s.left>0&&s.left-t<=0,o=Math.max(0,i.count-(a?0:s.used));return{count:i.count,per:i.per,left:o,wait:o===0&&s.left>0?s.left-t:0,over:o===0&&!(s.left>0)}}).filter(Boolean).sort((i,r)=>i.left-r.left||r.over-i.over||r.wait-i.wait)}function Ic(n,e){return Gt(n).reduce((t,i)=>Math.min(t,Math.floor((e?.[i.id]??0)/i.count)),1/0)}const gv=(n,e=0)=>Math.ceil(n*(100-e)/100);function yd(n,e=[]){return Math.max(1,Gt(n?.ways).length,...e.map(t=>Gt(n.prizes[t-1]?.ways).length))}function Fa(n,e=[],t=1,i=new Map){const r=new Map,s=(a,o)=>{const l=Gt(a),u=l.length===0?[]:l[l.length===1?0:t-1];if(!u)return!1;for(const f of u){const d=gv(f.count,o),h=r.get(f.id);h?h.count+=d:r.set(f.id,{...f,count:d})}return!0};if(!s(n?.ways,0)||t>yd(n,e))return null;for(const a of e)if(!s(n.prizes[a-1]?.ways,i.get(n.prizes[a-1]?.id)))return null;return[...r.values()]}function _v(n,e,t,i,r){const a=Array.from({length:yd(n,t)},(o,l)=>l+1).filter(o=>Fa(n,t,o,i));return a.includes(r)?r:a.find(o=>Ic(Fa(n,t,o,i),e)>=1)??a[0]??1}function wx(n,e,t){const i=kr(e?.uses),r=kr(e?.left);return Math.min(1/0,...t.map(s=>{const a=n.prizes[s-1];return Math.min(i.get(a?.id)??1/0,r.get(a?.id)??1/0,a?.once?1:1/0)}))}function Ex(n,e,t,i=0,r=Fa(n),s=[]){if(!n)return 0;if(e?.free!=null)return Math.min(n.most,e.free);const a=xd(n,e,i)[0],o=ju(n,e);return Math.max(0,Math.min(n.most,Ic(r,t),wx(n,e,s),a?a.left:1/0,o?o.left:1/0))}function Tx(n,e,t,i,r=0,s=Fa(n,i)){if(e?.waiting>0)return{kind:"waiting"};if(Gt(e?.chances).length===0)return{kind:"sold_out"};const a=kr(e.chances),o=n.kind==="pick"?i.find(l=>!a.has(n.prizes[l-1]?.id)):void 0;if(o)return{kind:"gone",place:o};if(e?.free!=null){if(e.free<1)return{kind:"done"}}else{const l=xd(n,e,r)[0];if(l?.over)return{kind:"limit_over"};if(l?.left===0)return{kind:"limit_again",wait:l.wait};if(Ic(s,t)<1)return{kind:"missing"}}return n.kind==="pick"&&i.length!==n.pick?{kind:"pick"}:{kind:"ready"}}function Ax(n,e){const t=n?.guarantee;if(!t)return null;const i=Math.min(t.after-1,Number(e?.points)||0);return{points:i,after:t.after,left:t.after-i,next:i>=t.after-1,choose:t.choose===!0}}function ko(n,e,t=Math.random){const i=Gt(n).filter(o=>(e.get(o.id)??0)>0),r=i.length>0?i:Gt(n),s=r.map(o=>Math.max(4,e.get(o.id)??1));let a=t()*s.reduce((o,l)=>o+l,0);for(let o=0;o<r.length;o++)if(a-=s[o],a<0)return r[o];return r[r.length-1]}function Rh(n,e,t,{lead:i=[],length:r=44,tail:s=5}={},a=Math.random){const o=[...i];for(;o.length<r;)o.push(ko(n,e,a));o.push(t);for(let l=0;l<s;l++)o.push(ko(n,e,a));return{strip:o,at:r}}function Rx(n,e,t,i=Math.random){if(e&&e.kind!=="nothing")return Array.from({length:t},()=>e);const r=Gt(n).filter(l=>l.kind!=="nothing"),s=Gt(n).find(l=>l.kind==="nothing")??e,a=r.length>1?r:[...r,s].filter(Boolean);if(a.length===0)return Array.from({length:t},()=>e);const o=Array.from({length:t},()=>a[Math.min(a.length-1,Math.floor(i()*a.length))]);return a.length>1&&o.every(l=>l.id===o[0].id)&&(o[t-1]=a[(a.indexOf(o[0])+1)%a.length]),o}function Cx(n,e,t=48){const i=Math.max(2,Math.ceil(16/n))*n+e;if(i<=t)return Array.from({length:i+1},(s,a)=>a%n);const r=Math.min(t,n);return Array.from({length:r+1},(s,a)=>((e-r+a)%n+n)%n)}function Px(n,e=8){const t=Gt(n),i=[...t];for(;t.length>0&&i.length<e;)i.push(...t);return i}function Lx(n,e,t,i=[]){const r=Math.min(t,Math.max(1,n)),s=f=>(f*7919+13)%104729%251,a=Array.from({length:r},(f,d)=>d).sort((f,d)=>s(f)-s(d)||f-d),o=e>0?Math.min(r-1,Math.round((n-e)/n*r)):r,l=i.filter(f=>f<r),u=new Set([...l,...a.filter(f=>!l.includes(f))].slice(0,o));return Array.from({length:r},(f,d)=>u.has(d))}const Z=ii({shown:!1,visible:!1,closing:!1,set:null,state:{left:[],chances:[],owned:[],limits:[]},held:{},title:"",tabs:[],tab:0,options:{speed:1,each:!1,showOnly:!1},idle:null,time:null,since:0,clock:0,phase:"rest",results:[],picks:[],holding:!1,message:null,locale:lr?{}:{...dv},rarities:[],big:"legendary",images:"",vehicles:"",icons:{},customs:{}});let ef=0,Nx=0;function ot(n){return Z.locale[n]??n}function Za(){return Math.max(0,Z.clock-Z.since)}function Fo(){Z.clock=Date.now()/1e3}function ps(){return kr(Z.state.chances)}function gn(n){const e=n?.kind==="nothing"?"#5a6072":Oa(Z.rarities,n?.rarity).color;return CSS.supports("color",e)?e:"#8b93a7"}function $i(n){return n?.kind!=="nothing"&&(n?.rarity??1)>=bx(Z.rarities,Z.big)}function tf(n){Z.state=n,Fo(),Z.since=Z.clock}function Ix(n){for(const e of["set","title","tab","images","vehicles","big"])Z[e]=n[e];Z.held=n.held??{},Z.tabs=n.tabs??[],Z.options=n.options??{},Z.idle=n.idle??null,Z.time=n.time??null,Z.icons=n.icons??{},Z.customs=n.customs??{},Z.rarities=n.rarities??[],Z.set.kind!=="pick"&&n.state.closed?.length&&(Z.set.prizes=Z.set.prizes.filter(e=>!n.state.closed.includes(e.id))),n.locale&&(Z.locale=n.locale),Z.phase="rest",Z.results=[],Z.picks=[],Z.holding=!1,Z.message=null,tf(n.state)}function jc(n,e="info"){clearTimeout(ef),Z.message={text:n,kind:e,serial:++Nx},ef=setTimeout(()=>Z.message=null,6e3)}function Dx(n){clearTimeout(ef),Z.message={text:Ut(ot("idle_soon"),n),kind:"warning",idle:!0,serial:0}}function Ux(){Z.message?.idle&&(Z.message=null)}var Ox=ce('<b class="svelte-127k11x"> </b>'),kx=ce('<span><i class="track svelte-127k11x"><i class="fill svelte-127k11x"></i></i> <!></span>');function Fx(n,e){yt(e,!0);let t=vt(e,"number",3,!1),i=vt(e,"over",3,!1);const r=oe(()=>Math.max(0,Math.min(1,e.piece.left/(e.piece.max||1))));var s=kx();let a;var o=G(s),l=Te(o),u=L(o,2);{var f=d=>{var h=Ox(),p=Te(h,!0);_e(()=>me(p,e.piece.left)),z(d,h)};ke(u,d=>{t()&&d(f)})}_e(()=>{a=Ke(s,1,"uses svelte-127k11x",null,a,{over:i()}),_t(l,`transform: translateX(${(c(r)-1)*100}%)`)}),z(n,s),Mt()}class zx{#t=tt({});get pieces(){return c(this.#t)}set pieces(e){Fe(this.#t,e)}}const nf=new zx;Mx(n=>nf.pieces=n);var Bx=ce("<!> <!>",1),Gx=ce("<span><!></span>");function Vt(n,e){yt(e,!0);let t=vt(e,"size",3,60),i=vt(e,"tone",3,null),r=vt(e,"hidden",3,!1),s=vt(e,"price",3,!1);const a=oe(()=>e.prize?.kind==="item"?xx(nf.pieces,e.prize.name,s()):null);var o=Gx();let l;var u=G(o);{var f=h=>{Ln(h,{name:"question"})},d=h=>{var p=Bx(),g=ht(p);{let _=oe(()=>vv(e.prize,Z.images,Z.vehicles,nf.pieces)),M=oe(()=>Sx(e.prize,Z.icons,Z.customs));cv(g,{eager:!0,get srcs(){return c(_)},get label(){return e.prize.label},get glyph(){return c(M)}})}var x=L(g,2);{var m=_=>{Fx(_,{get piece(){return c(a)},over:!0})};ke(x,_=>{c(a)&&_(m)})}z(h,p)};ke(u,h=>{r()?h(f):h(d,-1)})}_e(()=>{l=Ke(o,1,"thing svelte-1kpwvv9",null,l,{small:t()<60}),_t(o,`--s:${t()??""};--ink:${i()??"var(--muted)"??""}`)}),z(n,o),Mt()}kg();const sn=ii({count:1,way:0,own:!1}),cr={buy(){},skip(){},release(){},done(){},take(){},lock(){},tab(){},close(){}},ln=()=>Z.phase==="asking"||Z.phase==="playing",Sn=()=>Z.phase==="won",el=()=>kr(Z.state.off),Md=()=>_v(Z.set,Z.held,Z.picks,el(),sn.way);function Hx(){if(Z.set.kind==="pick"&&Z.picks.length===0)return;const n=_v(Z.set,Z.held,Z.picks,el(),sn.own?sn.way:0);n!==sn.way&&(sn.own=!1),sn.way=n}const Dc=()=>Fa(Z.set,Z.picks,Md(),el())??[],rf=()=>Ex(Z.set,Z.state,Z.held,Za(),Dc(),Z.picks),Tn=()=>Z.set.hidePrizes===!0,ji=()=>Sn()?ka(Z.results):[],Ka=()=>Sn()&&Z.results.length>1,ea=()=>Z.options.showOnly===!0,Vx=(n,e)=>`${n.kind==="account"?"$":""}${e}`,fc=(n,e)=>n.kind==="account"?`$${Or(e)}`:n.kind==="custom"?`${Or(e)} ${n.label}`:`${n.label}${e>1?` x${Or(e)}`:""}`,Wx=(n,e=0)=>({id:n.id,thing:n,count:gv(n.count,e),was:e>0?n.count:0});function Nn(){const{set:n}=Z,e=ps(),t=kr(Z.state.left),i=new Set(Gt(Z.state.owned)),r=new Set(Gt(Z.state.closed)),s=new Map(Gt(Z.state.again).map(([g,x,m])=>[g,{count:x,label:m}])),a=kr(Z.state.uses),o=kr(Z.state.ends),l=el(),u=new Set(n.guarantee?.choose?Gt(n.guarantee.targets):[]),f=new Map(n.prizes.map((g,x)=>[g.id,x+1])),d=n.prizes.filter(g=>!r.has(g.id)).sort((g,x)=>_s({prize:x})-_s({prize:g})),h=g=>{const x=i.has(g.id),m=a.get(g.id),_=n.kind==="pick"&&(x||m===0),M=t.get(g.id)===0;let T=Oa(Z.rarities,g.rarity).label;g.kind==="nothing"?T="":M?T=ot("gone"):g.stock===1?T=ot("only_one"):_?T=ot(x?"owned":"bought"):s.has(g.id)?T=Ut(ot("again_worth"),s.get(g.id).count,s.get(g.id).label):x?T=ot("owned"):m!=null?T=Ut(ot("buys"),m):g.stock&&!n.pool&&(T=Ut(ot("left"),t.get(g.id)??g.stock));const S=e.get(g.id),R=!n.hideChances&&S!==void 0&&!(n.kind==="all"&&S===100)&&n.kind!=="pick";return{id:g.id,prize:g,gone:M,note:T,tone:gn(g),amount:Xr(g,g.count,g.most),chance:R?pv(S):"",left:t.get(g.id),stock:g.stock,target:u.has(g.id),locked:Z.state.lock===g.id,owned:x,bought:_,place:f.get(g.id),can:e.has(g.id),off:l.get(g.id)??0,ends:o.has(g.id)?Math.max(0,o.get(g.id)-Za()):null,prices:Gt(g.ways).map(E=>E.map(v=>Wx(v,l.get(g.id))))}},p=(g,x,m)=>({...h(g),id:`${m}:${g.id}`,note:x,chance:"",target:!1,kind:m});return[...d.map(h),...Gt(n.always).map(g=>p(g,ot("always"),"always")),...n.last?[p(n.last,ot("last_prize"),"last")]:[]]}const xv=n=>n.map(e=>{const t=Z.held[e.id]??0,i=e.count*sn.count;return{id:e.id,thing:e,text:fc(e,i),held:Vx(e,ri(t)),lacking:t<i}});function Sd(){return Z.state.free!=null||ea()?[]:xv(Dc())}function dc(){if(Z.state.free!=null||ea())return[];const n=Md();return Array.from({length:yd(Z.set,Z.picks)},(e,t)=>t+1).map(e=>({id:e,bill:Fa(Z.set,Z.picks,e,el())})).filter(e=>e.bill).map(e=>({id:e.id,on:e.id===n,prices:xv(e.bill),lacking:Ic(e.bill,Z.held)<sn.count}))}function yv(){return Tx(Z.set,Z.state,Z.held,Z.picks,Za(),Dc())}const Xx=()=>Gt(Z.set.purse).map(n=>({...n,held:ri(Z.held[n.id]??0)})),Mv=()=>Z.state.over>0?Math.max(0,Z.state.over-Za()):null;function qx(){const n=[Z.state.over,...Gt(Z.state.ends).map(([,e])=>e)].filter(e=>e>0);return n.length>0&&Math.min(...n)+1<Za()}function Yx(){const{set:n}=Z,e=ot("kinds");return n.kind==="pick"?Ut(e.pick,n.pick):n.kind==="random"&&n.rolls>1?Ut(e.randoms,n.rolls):e[n.kind]??""}function bd(n){ln()||(Sn()&&(Z.phase="rest"),sn.count=1,Z.picks.includes(n)?Z.picks=Z.picks.filter(e=>e!==n):Z.set.pick===1?Z.picks=[n]:Z.picks.length<Z.set.pick&&(Z.picks=[...Z.picks,n]))}function hc(){const{set:n}=Z,e=yv();if(e.kind==="missing"){const t=Dc().find(i=>(Z.held[i.id]??0)<i.count);return t?Ut(ot("missing"),fc(t,t.count-(Z.held[t.id]??0))):""}return e.kind==="gone"?Nn().find(t=>t.place===e.place)?.note??ot("gone"):e.kind==="limit_again"?Ut(ot("limit_again"),Wr(e.wait,Z.locale)):e.kind==="pick"?n.pick>1?Ut(ot("chosen"),Z.picks.length,n.pick):Ut(ot("choose"),n.pick):e.kind==="limit_over"||e.kind==="sold_out"?ot(e.kind):null}function Sv(){const{set:n}=Z,e={key:"done",label:ot("done"),run:()=>cr.done()};if(ln())return Z.holding&&n.style==="cards"?[{key:"release",label:ot("flip_rest"),run:()=>cr.release()}]:[{key:"skip",label:ot("skip"),off:!n.skip||Z.phase==="asking",run:()=>cr.skip()}];if(Z.state.waiting>0)return[...Sn()?[e]:[],{key:"take",label:ot("take_waiting"),main:!0,run:()=>cr.take()}];if(ea())return[{...e,main:!0,off:!Sn()}];const t=hc(),i={key:"go",label:t??(Sn()?ot("again"):Z.locale.go?.[n.style==="panel"&&n.kind==="pick"?"choose":n.style]??n.label),times:!t&&sn.count>1?sn.count:0,main:!0,off:yv().kind!=="ready",run:()=>cr.buy()};return Sn()?[e,i]:[i]}function Jx(){const n=Sv().find(e=>e.main);n&&!n.off&&n.run()}function Zx(){if(Z.message)return Z.message;if(Z.state.waiting>0&&!ln())return{text:`${Ut(ot("waiting"),Z.state.waiting)}. ${ot("waiting_hint")}`,kind:"warning"};const n=Z.state.free!=null?null:xd(Z.set,Z.state,Za())[0];return Z.state.free>0?{text:Ut(ot("left"),Z.state.free),kind:"info"}:{text:n&&!ln()&&!hc()?Ut(ot("limit_left"),n.left,n.count):"",kind:"info"}}function qr(n){const{prize:e}=n,t=e.kind==="nothing";return n.points?{blank:t,title:e.label,amount:`+${Or(n.count)} ${n.points}`,rank:ot("again_got"),tone:gn(e),points:!0}:{blank:t,title:t?ot("nothing_title"):e.label,amount:t?e.label===ot("nothing_title")?"":e.label:n.times>1?`x${n.times}`:Xr(e,n.count)||(e.ammo?Ut(ot("rounds"),e.ammo):""),rank:t?"":n.last?ot("last"):n.guaranteed?ot("guaranteed"):Oa(Z.rarities,e.rarity).label,tone:gn(e)}}function Kx(){const n=Ax(Z.set,Z.state);return n?{...n,text:n.next?ot("guarantee_next"):Ut(ot("guarantee"),n.left),of:Ut(ot("guarantee_of"),n.points,n.after),ask:n.choose&&!Z.state.lock?ot("lock_pick"):""}:null}var Qx=ce('<button type="button" class="r-pill shut svelte-158zd98"><kbd class="svelte-158zd98">ESC</kbd><!></button>');function ci(n,e){yt(e,!1),_d();var t=Qx(),i=L(G(t));Ln(i,{name:"x",size:15}),_e(r=>xt(t,"aria-label",r),[()=>ot("close")]),Ct("click",t,()=>cr.close()),z(n,t),Mt()}an(["click"]);var $x=ce('<button type="button" role="radio"><span class="arts svelte-1nqpck3"></span> <span class="text svelte-1nqpck3"><b> </b><small class="svelte-1nqpck3"> </small></span></button>'),jx=ce('<div role="radiogroup"></div>'),ey=ce('<span><!> <span class="text svelte-1nqpck3"><b> </b><small class="svelte-1nqpck3"> </small></span></span>'),ty=ce('<b class="svelte-1nqpck3"> </b>'),ny=ce('<div class="cost svelte-1nqpck3"></div>');function ui(n,e){yt(e,!0);let t=vt(e,"size",3,48),i=vt(e,"column",3,!1);const r=oe(dc),s=oe(Sd);var a=Ht(),o=ht(a);{var l=d=>{var h=jx();let p;st(h,21,()=>c(r),g=>g.id,(g,x)=>{var m=$x();let _;var M=G(m);st(M,21,()=>c(x).prices,C=>C.id,(C,w)=>{{let A=oe(()=>c(r).length>2?26:34);Vt(C,{get prize(){return c(w).thing},get size(){return c(A)},price:!0})}});var T=L(M,2),S=G(T);let R;var E=Te(S,!0),v=L(S),y=Te(v,!0);_e((C,w,A)=>{xt(m,"aria-checked",c(x).on),m.disabled=C,_=Ke(m,1,"svelte-1nqpck3",null,_,{on:c(x).on,lacking:c(x).lacking}),R=Ke(S,1,"svelte-1nqpck3",null,R,{money:c(x).prices.length===1&&c(x).prices[0].thing.kind==="account"}),me(E,w),me(y,A)},[()=>ln(),()=>c(x).prices.map(C=>C.text).join(" + "),()=>Ut(ot("have"),c(x).prices.map(C=>C.held).join(" / "))]),Ct("click",m,()=>Object.assign(sn,{way:c(x).id,own:!0})),z(g,m)}),_e(g=>{p=Ke(h,1,"ways svelte-1nqpck3",null,p,{column:i()}),xt(h,"aria-label",g)},[()=>ot("pay")]),z(d,h)},u=d=>{var h=ny();st(h,21,()=>c(s),p=>p.id,(p,g)=>{var x=ey();let m;var _=G(x);Vt(_,{get prize(){return c(g).thing},get size(){return t()},price:!0});var M=L(_,2),T=G(M);let S;var R=Te(T,!0),E=L(T),v=Te(E,!0);_e(y=>{m=Ke(x,1,"one svelte-1nqpck3",null,m,{lacking:c(g).lacking}),S=Ke(T,1,"svelte-1nqpck3",null,S,{money:c(g).thing.kind==="account"}),me(R,c(g).text),me(v,y)},[()=>Ut(ot("have"),c(g).held)]),z(p,x)},p=>{var g=ty(),x=Te(g,!0);_e(m=>me(x,m),[()=>ot("free")]),z(p,g)}),z(d,h)},f=oe(()=>!ea());ke(o,d=>{c(r).length>1?d(l):c(f)&&d(u,1)})}z(n,a),Mt()}an(["click"]);var iy=ce('<div><button type="button" aria-label="Less"><!></button> <div class="digits svelte-9crcip"><span class="t-digit-group"></span></div> <button type="button" aria-label="More"><!></button> <button type="button"> </button></div>');function ry(n,e){yt(e,!0);let t=vt(e,"value",15,1),i=vt(e,"min",3,1),r=vt(e,"max",3,1),s=vt(e,"disabled",3,!1),a=vt(e,"maxLabel",3,"Max"),o=vt(e,"format",3,w=>String(w)),l,u=null;function f(w){return w=Math.floor(Number(w)),Number.isFinite(w)||(w=i()),Math.min(Math.max(r(),i()),Math.max(i(),w))}function d(w,A){t(f(t()+w*(A.shiftKey?10:1)))}function h(w){let A=0;for(;A<u.length&&A<w.length&&u[A]===w[A];)A++;l.classList.remove("is-animating"),l.replaceChildren(),[...w].forEach((U,P)=>{const N=document.createElement("span");if(N.className="t-digit",N.textContent=U,P<A||!/\d/.test(U)){N.dataset.same="",l.appendChild(N);return}const k=document.createElement("span");k.className="t-digit-slot";const W=w.length-1-P;W===1?k.dataset.stagger="1":W===0&&(k.dataset.stagger="2");const B=u[u.length-(w.length-P)];if(B&&/\d/.test(B)){const ne=document.createElement("span");ne.className="t-digit-old",ne.setAttribute("aria-hidden","true"),ne.textContent=B,k.appendChild(ne)}k.appendChild(N),l.appendChild(k)}),u=w,l.offsetHeight,l.classList.add("is-animating")}Mn(()=>{const w=o()(t());if(l){if(u===null){l.textContent=w,u=w;return}w!==u&&h(w)}});var p=iy();let g;var x=G(p);let m;var _=G(x);Ln(_,{name:"minus",size:15});var M=L(x,2),T=G(M);Kt(T,w=>l=w,()=>l);var S=L(M,2);let R;var E=G(S);Ln(E,{name:"plus",size:15});var v=L(S,2);let y;var C=Te(v,!0);_e(()=>{g=Ke(p,1,"stepper svelte-9crcip",null,g,{off:s()}),m=Ke(x,1,"step r-knob svelte-9crcip",null,m,{dim:s()||t()<=i()}),x.disabled=s()||t()<=i(),R=Ke(S,1,"step r-knob svelte-9crcip",null,R,{dim:s()||t()>=r()}),S.disabled=s()||t()>=r(),y=Ke(v,1,"max svelte-9crcip",null,y,{on:!s()&&t()>=r()&&r()>i()}),v.disabled=s()||r()<=i(),me(C,a())}),Ct("click",x,w=>d(-1,w)),Ct("click",S,w=>d(1,w)),Ct("click",v,()=>t(f(r()))),z(n,p),Mt()}an(["click"]);var sy=ce('<div class="count"><!></div>');function vi(n,e){yt(e,!0);let t=vt(e,"width",3,190);const i=oe(()=>Math.max(1,rf())),r=oe(()=>Z.set.most>1&&!ea()&&!(Z.state.waiting>0));Mn(()=>{!ln()&&sn.count>c(i)&&(sn.count=c(i))});var s=Ht(),a=ht(s);{var o=l=>{var u=sy(),f=G(u);{let d=oe(()=>ln()||rf()<1),h=oe(()=>ot("max"));ry(f,{min:1,get max(){return c(i)},get disabled(){return c(d)},get maxLabel(){return c(h)},get format(){return ri},get value(){return sn.count},set value(p){sn.count=p}})}_e(()=>_t(u,`width:calc(${t()??""} * var(--u))`)),z(l,u)};ke(a,l=>{c(r)&&l(o)})}z(n,s),Mt()}var ay=ce('<em class="svelte-170opcq"> </em>'),oy=ce('<button type="button"> <!></button>'),ly=ce('<div class="go svelte-170opcq"></div>');function qn(n,e){yt(e,!0);let t=vt(e,"size",3,48),i=vt(e,"wide",3,220);var r=ly();st(r,21,Sv,s=>s.key,(s,a)=>{var o=oy(),l=G(o),u=L(l);{var f=d=>{var h=ay(),p=Te(h);_e(()=>me(p,`x${c(a).times??""}`)),z(d,h)};ke(u,d=>{c(a).times&&d(f)})}_e(()=>{Ke(o,1,sv(c(a).main?"main r-go":"r-pill"),"svelte-170opcq"),o.disabled=c(a).off,me(l,c(a).label)}),Ct("click",o,function(...d){c(a).run?.apply(this,d)}),z(s,o)}),_e(()=>_t(r,`--s:${t()??""};--w:${i()??""}`)),z(n,r),Mt()}an(["click"]);var cy=ce('<img alt="" class="svelte-1hwge53"/>');function bs(n,e){yt(e,!0);let t=vt(e,"icon",3,"box"),i=vt(e,"size",3,14);const r=oe(()=>/[/.:]/.test(t()));var s=Ht(),a=ht(s);{var o=u=>{var f=cy();_e(()=>{xt(f,"src",t()),_t(f,`width:calc(${i()??""} * var(--u));height:calc(${i()??""} * var(--u))`)}),z(u,f)},l=u=>{Ln(u,{get name(){return t()},get size(){return i()}})};ke(a,u=>{c(r)?u(o):u(l,-1)})}z(n,s),Mt()}var uy=ce('<small class="svelte-16dqocm"> </small>'),fy=ce('<div><span class="ic r-disc" style="--size:42"><!></span> <span class="names svelte-16dqocm"><b class="svelte-16dqocm"> </b><!></span></div>');function gi(n,e){yt(e,!0);let t=vt(e,"center",3,!1),i=vt(e,"about",3,!0);var r=fy();let s;var a=G(r),o=G(a);{let p=oe(()=>e.set.icon??"gift");bs(o,{get icon(){return c(p)},size:21})}var l=L(a,2),u=G(l),f=Te(u,!0),d=L(u);{var h=p=>{var g=uy(),x=Te(g,!0);_e(()=>me(x,e.set.description)),z(p,g)};ke(d,p=>{i()&&e.set.description&&p(h)})}_e(()=>{s=Ke(r,1,"head svelte-16dqocm",null,s,{center:t()}),me(f,Z.title||e.set.label)}),z(n,r),Mt()}var dy=ce('<button type="button"><!></button>');function ta(n,e){yt(e,!0);let t=vt(e,"size",3,26);var i=Ht(),r=ht(i);{var s=a=>{var o=dy();let l;var u=G(o);{let f=oe(()=>t()*.54);Ln(u,{name:"lock",get size(){return c(f)}})}_e((f,d,h)=>{l=Ke(o,1,"lock svelte-9k71l5",null,l,{on:e.g.locked}),o.disabled=f,_t(o,`--s:${t()??""}`),xt(o,"aria-pressed",e.g.locked),xt(o,"aria-label",d),xt(o,"title",h)},[()=>ln(),()=>ot(e.g.locked?"locked":"lock"),()=>ot(e.g.locked?"locked":"lock")]),Ct("click",o,()=>cr.lock(e.g.prize.id)),z(a,o)};ke(r,a=>{e.g.target&&a(s)})}z(n,i),Mt()}an(["click"]);var hy=ce("<span> </span>"),py=ce('<small class="svelte-1k7rhxy"> </small>'),my=ce('<div><span class="aura svelte-1k7rhxy"></span> <span class="art svelte-1k7rhxy"><!></span> <b class="svelte-1k7rhxy"> </b> <!> <!></div>');function li(n,e){yt(e,!0);let t=vt(e,"size",3,150);const i=oe(()=>qr(e.row)),r=oe(()=>!c(i).blank&&(e.row.prize.rarity??1)>1);var s=my();let a;var o=L(G(s),2),l=G(o);{let x=oe(()=>t()*.62);Vt(l,{get prize(){return e.row.prize},get size(){return c(x)}})}var u=L(o,2),f=Te(u,!0),d=L(u,2);{var h=x=>{var m=hy();let _;var M=Te(m,!0);_e(()=>{_=Ke(m,1,"amount svelte-1k7rhxy",null,_,{money:e.row.prize.kind==="account"&&!c(i).points}),me(M,c(i).amount)}),z(x,m)};ke(d,x=>{c(i).amount&&x(h)})}var p=L(d,2);{var g=x=>{var m=py(),_=Te(m,!0);_e(()=>me(_,c(i).rank)),z(x,m)};ke(p,x=>{c(i).rank&&x(g)})}_e(x=>{a=Ke(s,1,"loot air svelte-1k7rhxy",null,a,{rare:c(r),big:x,points:c(i).points}),_t(s,`--t:${t()??""};--rarity:${c(i).tone??""}`),me(f,c(i).title)},[()=>$i(e.row.prize)]),z(n,s),Mt()}var vy=ce('<small class="svelte-jpepbv"><!> </small>'),gy=ce('<div><p class="svelte-jpepbv"><b class="svelte-jpepbv"> </b><span class="svelte-jpepbv"> </span></p> <span class="line r-bar svelte-jpepbv"><i></i></span> <!></div>');function Ei(n,e){yt(e,!0);const t=oe(Kx);var i=Ht(),r=ht(i);{var s=a=>{var o=gy();let l;var u=G(o),f=G(u),d=Te(f,!0),h=L(f),p=Te(h,!0),g=L(u,2),x=Te(g),m=L(g,2);{var _=M=>{var T=vy(),S=G(T);Ln(S,{name:"lock",size:12});var R=L(S,1,!0);_e(()=>me(R,c(t).ask)),z(M,T)};ke(m,M=>{c(t).ask&&M(_)})}_e(()=>{l=Ke(o,1,"pledge svelte-jpepbv",null,l,{next:c(t).next}),me(d,c(t).text),me(p,c(t).of),_t(x,`transform:translateX(${(c(t).points+(c(t).next?1:0))/c(t).after*100-100}%)`)}),z(a,o)};ke(r,a=>{c(t)&&a(s)})}z(n,i),Mt()}function Fr(n,e,t,i){const r=(u,f)=>1-3*f+3*u,s=(u,f)=>3*f-6*u,a=u=>3*u,o=(u,f,d)=>((r(f,d)*u+s(f,d))*u+a(f))*u,l=(u,f,d)=>3*r(f,d)*u*u+2*s(f,d)*u+a(f);return u=>{if(u<=0)return 0;if(u>=1)return 1;let f=u;for(let d=0;d<8;d++){const h=o(f,n,t)-u;if(Math.abs(h)<1e-5)break;const p=l(f,n,t);if(Math.abs(p)<1e-6)break;f-=h/p}return f=Math.min(1,Math.max(0,f)),o(f,e,i)}}const Uc=Fr(.22,1,.36,1),Js=()=>typeof matchMedia=="function"&&matchMedia("(prefers-reduced-motion: reduce)").matches,_y=n=>n;function ki(n,{leaves:e=!1}={}){return e&&Object.assign(n.style,{position:"absolute",left:"0",right:"0",top:"0",height:`${n.offsetHeight}px`,pointerEvents:"none"}),{duration:Js()?0:e?90:180,easing:_y,css:t=>`opacity:${t}`}}function wd(){return{duration:Js()?0:150,easing:Uc,css:(n,e)=>`opacity:${n};filter:blur(${2*e}px)`}}var xy=ce("<span> </span>"),yy=ce('<span role="status"><!></span>');function Yn(n,e){yt(e,!0);const t=oe(Zx),i=oe(()=>c(t).text.replace(/\d+/g,"0"));var r=Ht(),s=ht(r);{var a=o=>{var l=yy(),u=G(l);Ys(u,()=>c(i),f=>{var d=xy(),h=Te(d,!0);_e(()=>me(h,c(t).text)),oi(1,d,()=>ki),z(f,d)}),_e(()=>Ke(l,1,`say ${c(t).kind??""}`,"svelte-1x67raz")),z(o,l)};ke(s,o=>{c(t).text&&o(a)})}z(n,r),Mt()}var My=ce('<span class="t-subtle-number"></span>');function bv(n,e){yt(e,!0);let t=vt(e,"value",3,0),i=vt(e,"format",3,l=>Number(l).toLocaleString("en-US")),r,s=null,a="";Mn(()=>{const l=Number(t())||0,u=i()(l);if(!r)return;if(s===null){r.textContent=u,r.setAttribute("aria-label",u),s=l,a=u;return}if(u===a)return;const f=a,d=f.length===u.length;r.style.setProperty("--subtle-dir",l>=s?"1":"-1"),r.setAttribute("aria-label",u),r.classList.remove("is-animating"),r.replaceChildren(),[...u].forEach((h,p)=>{if(d&&f[p]===h){r.append(h);return}const g=document.createElement("span");if(g.className="t-subtle-slot",d){const m=document.createElement("span");m.className="t-subtle-old",m.setAttribute("aria-hidden","true"),m.textContent=f[p],g.appendChild(m)}const x=document.createElement("span");x.className="t-subtle-new",x.textContent=h,g.appendChild(x),r.appendChild(g)}),s=l,a=u,r.offsetHeight,r.classList.add("is-animating")});var o=My();Kt(o,l=>r=l,()=>r),z(n,o),Mt()}var Sy=ce("<span></span>"),by=ce('<span class="count svelte-1lde95s"><!></span>'),wy=ce('<button type="button" class="t-tab svelte-1lde95s" role="tab"><!> <!> <span> </span> <!></button>'),Ey=ce('<div class="t-tabs r-tabs seg svelte-1lde95s" role="tablist"><span class="t-tabs-pill"></span> <!></div>');function wv(n,e){yt(e,!0);let t=vt(e,"items",19,()=>[]),i,r,s=!1;function a(f){if(!i||!r)return;const d=i.querySelector('.t-tab[aria-selected="true"]')||i.querySelector(".t-tab");if(d)if(f)r.style.transform=`translateX(${d.offsetLeft}px)`,r.style.width=`${d.offsetWidth}px`;else{const h=r.style.transition;r.style.transition="none",r.style.transform=`translateX(${d.offsetLeft}px)`,r.style.width=`${d.offsetWidth}px`,r.offsetWidth,r.style.transition=h}}Mn(()=>{e.value,t().length,a(s),s=!0}),Mn(()=>{if(!i)return;const f=new ResizeObserver(()=>a(s));return f.observe(i),document.fonts?.ready.then(()=>a(!1)),()=>f.disconnect()});var o=Ey(),l=G(o);Kt(l,f=>r=f,()=>r);var u=L(l,2);st(u,17,t,f=>f.name,(f,d)=>{var h=wy(),p=G(h);{var g=R=>{bs(R,{get icon(){return c(d).icon},size:14})};ke(p,R=>{c(d).icon&&R(g)})}var x=L(p,2);{var m=R=>{var E=Sy();_e(()=>Ke(E,1,`dot ${c(d).dot??""}`,"svelte-1lde95s")),z(R,E)};ke(x,R=>{c(d).dot&&R(m)})}var _=L(x,2),M=Te(_,!0),T=L(_,2);{var S=R=>{var E=by(),v=G(E);bv(v,{get value(){return c(d).count},format:y=>String(y)}),z(R,E)};ke(T,R=>{c(d).count!=null&&R(S)})}_e(()=>{xt(h,"aria-selected",e.value===c(d).name?"true":"false"),me(M,c(d).label)}),Ct("click",h,()=>e.value!==c(d).name&&e.onchange(c(d).name)),z(f,h)}),Kt(o,f=>i=f,()=>i),z(n,o),Mt()}an(["click"]);function mi(n){const e=()=>{n.dataset.more=String(n.scrollHeight-n.clientHeight-n.scrollTop>4)},t=new ResizeObserver(e),i=()=>{t.disconnect(),t.observe(n);for(const s of n.children)t.observe(s);e()},r=new MutationObserver(i);return r.observe(n,{childList:!0}),n.addEventListener("scroll",e,{passive:!0}),i(),{destroy(){t.disconnect(),r.disconnect(),n.removeEventListener("scroll",e)}}}function xs(n){const e=t=>{n.scrollWidth<=n.clientWidth||t.deltaX!==0||(t.preventDefault(),n.scrollLeft+=t.deltaY)};return n.addEventListener("wheel",e,{passive:!1}),{destroy:()=>n.removeEventListener("wheel",e)}}var Ty=ce('<div class="tabs svelte-1ubhdxk"><!></div>');function Jn(n,e){yt(e,!0);const t=oe(()=>Z.tabs.map(a=>({name:a.index,label:a.label,icon:a.icon})));var i=Ht(),r=ht(i);{var s=a=>{var o=Ty(),l=G(o);wv(l,{get items(){return c(t)},get value(){return Z.tab},onchange:u=>cr.tab(u)}),jt(o,u=>xs?.(u)),z(a,o)};ke(r,a=>{c(t).length>1&&a(s)})}z(n,i),Mt()}var Ay=ce('<div class="haul svelte-1n792u2"></div>'),Ry=ce('<span class="left-of svelte-1n792u2"><b class="svelte-1n792u2"> </b><small class="svelte-1n792u2"> </small></span><span class="bar svelte-1n792u2"><i class="svelte-1n792u2"></i></span>',1),Cy=ce('<div><!> <span class="words svelte-1n792u2"><b class="svelte-1n792u2"> <i> </i></b><small class="svelte-1n792u2"> </small></span> <!> <!></div>'),Py=ce('<button type="button"><span class="turn svelte-1n792u2"><span class="side front svelte-1n792u2"></span><span class="side back svelte-1n792u2"><!></span></span></button>'),Ly=ce('<div><div class="left svelte-1n792u2"><div class="air"><!></div> <!> <div class="ranks scroll svelte-1n792u2"><!></div> <!> <div class="pay svelte-1n792u2"><!><!></div> <!> <!></div> <div class="right svelte-1n792u2"><div class="count air svelte-1n792u2"><b class="svelte-1n792u2"> </b><span class="svelte-1n792u2"> </span><!></div> <div class="wall svelte-1n792u2"><div class="grid svelte-1n792u2"></div></div></div></div>');function Ny(n,e){yt(e,!0);const t=oe(rf),i=oe(Nn),r=oe(ji),s=100;let a=tt([]),o=tt([]),l=tt(new Map),u=tt(new Set),f=Un(()=>ju(e.set,Z.state)?.left??0);const d=oe(()=>ju(e.set,Z.state)??{left:0,of:1}),h=oe(()=>Lx(c(d).of,c(d).left,s,c(a))),p=oe(()=>c(h).length>48?10:c(h).length>20?8:5),g=oe(()=>Z.phase==="rest"||Z.phase==="won");Mn(()=>{c(d).left>f&&Fe(a,[]),f=c(d).left}),Mn(()=>{const V=Math.min(sn.count,c(t)),se=c(h).map((Q,ae)=>Q?-1:ae).filter(Q=>Q>=0);Z.phase==="rest"&&Un(()=>{const Q=c(o).filter(Y=>se.includes(Y)).slice(-V),ae=se.filter(Y=>!Q.includes(Y));for(;Q.length<V&&ae.length>0;)Q.push(ae.splice(Math.floor(Math.random()*ae.length),1)[0]);(Q.length!==c(o).length||Q.some((Y,te)=>Y!==c(o)[te]))&&Fe(o,Q)})});function x(V){if(!(Z.phase!=="rest"||c(h)[V]||c(t)<1||ea())){if(c(o).includes(V)){if(c(o).length===1)return;Fe(o,c(o).filter(se=>se!==V))}else Fe(o,sn.count<c(t)&&sn.count>1?[...c(o),V]:[...c(o).slice(1),V]);sn.count=Math.max(1,c(o).length)}}async function m({results:V,run:se,sound:Q}){const ae=V.filter(O=>!O.last),Y=c(h).map((O,q)=>O?-1:q).filter(O=>O>=0&&!c(o).includes(O));let te=c(o).filter(O=>!c(h)[O]);for(;te.length<ae.length&&Y.length>0;)te=[...te,Y.splice(Math.floor(Math.random()*Y.length),1)[0]];te=te.slice(0,ae.length),Fe(o,te),Fe(l,new Map(te.map((O,q)=>[O,ae[q]]))),await se.wait(200);for(const O of te)Fe(u,new Set([...c(u),O])),Q("flip"),await se.wait(te.length>5?130:260);await se.wait(900),Fe(a,[...c(a),...te])}Mn(()=>{c(g)&&(Fe(l,new Map),Fe(u,new Set))});var _={play:m},M=Ly();let T;var S=G(M),R=G(S),E=G(R);gi(E,{get set(){return e.set}});var v=L(R,2);Jn(v,{});var y=L(v,2),C=G(y);{var w=V=>{var se=Ay();st(se,21,()=>c(r),Zt,(Q,ae)=>{{let Y=oe(()=>c(r).length>6?98:134);li(Q,{get row(){return c(ae)},get size(){return c(Y)}})}}),z(V,se)},A=V=>{var se=Ht(),Q=ht(se);st(Q,17,()=>c(i),ae=>ae.id,(ae,Y)=>{var te=Cy();let O;var q=G(te);Vt(q,{get prize(){return c(Y).prize},size:62});var ie=L(q,2),Se=G(ie),ye=G(Se),H=L(ye);let X;var ge=Te(H,!0),le=L(Se),ue=Te(le,!0),F=L(ie,2);ta(F,{get g(){return c(Y)}});var Ne=L(F,2);{var Pe=Ie=>{var be=Ry(),Qe=ht(be),Je=G(Qe),$e=Te(Je,!0),I=L(Je),b=Te(I),$=L(Qe),we=Te($);_e((Re,Be)=>{me($e,Re),me(b,`/ ${Be??""}`),_t(we,`transform:scaleX(${(c(Y).left??0)/c(Y).stock})`)},[()=>ri(c(Y).left??0),()=>ri(c(Y).stock)]),z(Ie,be)};ke(Ne,Ie=>{!c(Y).kind&&c(Y).stock&&Ie(Pe)})}_e(Ie=>{O=Ke(te,1,"rank r-well svelte-1n792u2",null,O,{gone:c(Y).gone}),_t(te,`--own:${c(Y).tone??""}`),me(ye,`${c(Y).prize.label??""} `),X=Ke(H,1,"svelte-1n792u2",null,X,{money:c(Y).prize.kind==="account"}),me(ge,c(Y).amount),me(ue,Ie)},[()=>c(Y).kind?c(Y).note:c(Y).gone?ot("gone"):c(Y).note]),z(ae,te)}),z(V,se)},U=oe(()=>!Tn());ke(C,V=>{c(r).length>0?V(w):c(U)&&V(A,1)})}jt(y,V=>mi?.(V));var P=L(y,2);Ei(P,{});var N=L(P,2),k=G(N);ui(k,{});var W=L(k);vi(W,{});var B=L(N,2);Yn(B,{});var ne=L(B,2);qn(ne,{size:54,wide:200});var K=L(S,2),j=G(K),de=G(j),xe=Te(de,!0),pe=L(de),ee=Te(pe,!0),ve=L(pe);ci(ve,{});var Me=L(j,2),re=G(Me);return st(re,21,()=>c(h),Zt,(V,se,Q)=>{const ae=oe(()=>c(l).get(Q));var Y=Py();let te;var O=G(Y),q=G(O);q.textContent=Q+1;var ie=L(q),Se=G(ie);{var ye=X=>{{let ge=oe(()=>c(p)>8?46:64);Vt(X,{get prize(){return c(ae).prize},get size(){return c(ge)}})}},H=oe(()=>c(ae)&&c(u).has(Q));ke(Se,X=>{c(H)&&X(ye)})}_e((X,ge,le,ue,F)=>{te=Ke(Y,1,"ticket svelte-1n792u2",null,te,{gone:c(se),on:X,turned:ge}),Y.disabled=c(se)||Z.phase!=="rest",_t(Y,`--tone:${le??""};--n:${ue??""}`),xt(Y,"aria-label",F)},[()=>c(o).includes(Q)&&!c(se),()=>c(u).has(Q),()=>c(ae)?gn(c(ae).prize):"var(--accent)",()=>Q%c(p)+Math.floor(Q/c(p)),()=>String(Q+1)]),Ct("click",Y,()=>x(Q)),z(V,Y)}),_e((V,se,Q)=>{T=Ke(M,1,"board dim svelte-1n792u2",null,T,{live:Z.phase==="rest"}),me(xe,V),me(ee,se),_t(re,`--cols:${c(p)??""};--rows:${Q??""}`)},[()=>Ut(ot("left_total"),ri(c(d).left),ri(c(d).of)),()=>ot("ticket_hint"),()=>Math.ceil(c(h).length/c(p))]),z(n,M),Mt(_)}an(["click"]);var Iy=ce('<div class="note svelte-1ctu6qg"> </div>'),Dy=ce('<span class="lock svelte-1ctu6qg"><!></span>'),Uy=ce('<div><div class="top svelte-1ctu6qg"><span> </span><b> </b></div> <div class="art svelte-1ctu6qg"><i class="ground r-floor svelte-1ctu6qg"></i><!></div> <div class="label svelte-1ctu6qg"> </div> <!> <!></div>');function ys(n,e){yt(e,!0);let t=vt(e,"amount",3,""),i=vt(e,"corner",3,""),r=vt(e,"note",3,""),s=vt(e,"label",19,()=>e.prize.label),a=vt(e,"size",3,104),o=vt(e,"tall",3,1),l=vt(e,"gone",3,!1),u=vt(e,"hidden",3,!1),f=vt(e,"lock",3,null),d=vt(e,"plain",3,!1);const h=oe(()=>String(t()).length>6),p=oe(()=>r()||(c(h)?i():"")),g=oe(()=>!u()&&e.prize.kind!=="nothing"&&(e.prize.rarity??1)>1);var x=Uy();let m;var _=G(x),M=G(_),T=Te(M,!0),S=L(M);let R;var E=Te(S,!0),v=L(_,2),y=L(G(v));{let k=oe(()=>a()*(o()>1.1?.56:c(p)&&!u()?.46:.5));Vt(y,{get prize(){return e.prize},get hidden(){return u()},get size(){return c(k)}})}var C=L(v,2),w=Te(C,!0),A=L(C,2);{var U=k=>{var W=Iy(),B=Te(W,!0);_e(()=>me(B,c(p))),z(k,W)};ke(A,k=>{c(p)&&!u()&&k(U)})}var P=L(A,2);{var N=k=>{var W=Dy(),B=G(W);{let ne=oe(()=>Math.max(20,a()*.19));ta(B,{get g(){return f()},get size(){return c(ne)}})}z(k,W)};ke(P,k=>{f()&&k(N)})}_e((k,W)=>{m=Ke(x,1,"tile svelte-1ctu6qg",null,m,{rare:c(g),gone:l(),plain:d()}),_t(x,`--t:${a()??""};--k:${o()??""};--rarity:${k??""}`),me(T,u()||c(h)?"":i()),R=Ke(S,1,"svelte-1ctu6qg",null,R,{money:e.prize.kind==="account"}),me(E,u()?"":t()),me(w,W)},[()=>gn(e.prize),()=>u()?ot("unknown"):s()]),z(n,x),Mt()}const Ed="cubic-bezier(0.22, 1, 0.36, 1)",Td="cubic-bezier(0.12, 0.6, 0.14, 1)",Ad="cubic-bezier(0.45, 0, 0.55, 1)";function Oy(n=1){const e=new Set,t=new Set,i=new Set,r=new Set;let s=Js();const a=Math.max(.1,Number(n)||1);function o(p,g,{duration:x=250,easing:m=Ed,delay:_=0,onframe:M}={}){if(!p)return Promise.resolve();const T=p.animate(g,{duration:s?0:x/a,delay:s?0:_/a,easing:m,fill:"both"});e.add(T);let S=0;const R=()=>{M(p),S=requestAnimationFrame(R)};return M&&!s&&(S=requestAnimationFrame(R)),T.finished.catch(()=>{}).then(()=>{cancelAnimationFrame(S),e.delete(T),p.isConnected&&(T.commitStyles(),T.cancel())})}function l(p,{duration:g=600,ease:x=Uc,delay:m=0}={}){return s?Promise.resolve(p(1)):new Promise(_=>{const M=performance.now()+m/a,T={finish(){cancelAnimationFrame(T.frame),r.delete(T),p(1),_()}},S=R=>{const E=(R-M)/(g/a);if(E>=1)return T.finish();E>=0&&p(x(E)),T.frame=requestAnimationFrame(S)};T.frame=requestAnimationFrame(S),r.add(T)})}function u(p){return s?Promise.resolve():new Promise(g=>{const x={resolve:g};x.id=setTimeout(()=>{t.delete(x),g()},p/a),t.add(x)})}function f(){return s?Promise.resolve():new Promise(p=>i.add(p))}function d(){for(const p of i)p();i.clear()}function h(){s=!0;for(const p of e)p.finish();for(const p of[...r])p.finish();for(const p of t)clearTimeout(p.id),p.resolve();t.clear(),d()}return{move:o,tween:l,wait:u,hold:f,release:d,skip:h}}function Ev(n,e=70){let t=null,i=0;return r=>{if(r===t)return;const s=t===null;t=r;const a=performance.now();s||a-i<e||(i=a,n("tick"))}}function Tv(n){return new DOMMatrix(getComputedStyle(n).transform)}var ky=ce('<img alt="" draggable="false" class="svelte-16d2egp"/>'),Fy=pt('<svg viewBox="0 0 400 380" aria-hidden="true" class="svelte-16d2egp"><defs><linearGradient id="bx-side" x1="0" x2="1"><stop offset="0" stop-color="#1c2436"></stop><stop offset="0.42" stop-color="#303c57"></stop><stop offset="1" stop-color="#121826"></stop></linearGradient><linearGradient id="bx-lid" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#46557a"></stop><stop offset="1" stop-color="#26304a"></stop></linearGradient><linearGradient id="bx-band" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4fcaff"></stop><stop offset="1" stop-color="#0788c6"></stop></linearGradient></defs><path d="M64 168h272l-14 170a16 16 0 0 1-16 14H94a16 16 0 0 1-16-14z" fill="url(#bx-side)"></path><path d="M64 168h272l-2 22H66z" fill="#000" opacity="0.4"></path><path d="M178 168h44v184h-44z" fill="url(#bx-band)"></path><path d="M178 168h44v22h-44z" fill="#000" opacity="0.35"></path><g class="lid svelte-16d2egp"><rect x="48" y="112" width="304" height="60" rx="10" fill="url(#bx-lid)"></rect><rect x="58" y="112" width="284" height="2" fill="#fff" opacity="0.3"></rect><rect x="174" y="112" width="52" height="60" fill="url(#bx-band)"></rect><path d="M200 112c-20-52-76-66-88-40-10 24 34 40 88 40zM200 112c20-52 76-66 88-40 10 24-34 40-88 40z" fill="none" stroke="#0aaffb" stroke-width="13" stroke-linejoin="round"></path><circle cx="200" cy="108" r="13" fill="#7fd8ff"></circle></g></svg>'),zy=ce('<span class="glow svelte-16d2egp"></span>'),By=ce('<div role="presentation"><!> <!></div>'),Gy=ce('<div role="presentation"><div class="heart svelte-16d2egp"><span class="light svelte-16d2egp"></span> <div class="whole svelte-16d2egp"><!></div> <!></div> <div class="low air svelte-16d2egp"><!> <!> <!> <!> <!> <!> <!></div> <div class="say air svelte-16d2egp"><!></div></div>');function Hy(n,e){yt(e,!0);let t=tt(void 0),i=tt(void 0),r=tt(void 0),s=tt("var(--accent)"),a=tt(!1),o=tt(0),l=tt(null),u=null;const f=oe(Nn),d=oe(ji),h=oe(()=>Sn()?c(d).map((pe,ee)=>({id:`w${ee}`,prize:pe.prize,row:pe,big:$i(pe.prize),tone:gn(pe.prize)})):Tn()?[]:c(f)),p=oe(()=>360/Math.max(1,c(h).length)),g=oe(()=>Sn()&&c(h).length<=5);function x(pe){if(c(g)){const Me=(pe-(c(h).length-1)/2)*232,re=-262+Math.abs(pe-(c(h).length-1)/2)**2*26;return`--x:${Me};--y:${re};--k:1;--dim:1;z-index:5`}const ee=(pe*c(p)+c(o))*Math.PI/180,ve=(Math.cos(ee)+1)/2;return`--x:${(Math.sin(ee)*640).toFixed(1)};--y:${(-330+ve*500).toFixed(1)};--k:${(.72+ve*.28).toFixed(3)};--dim:${(.78+ve*.22).toFixed(3)};z-index:${ve>.5?6:1}`}Ja(()=>{let pe=0,ee=performance.now();const ve=Me=>{const re=Math.min(60,Me-ee);ee=Me,!u&&c(l)===null&&!c(g)&&!Js()&&Fe(o,(c(o)+re*(c(a)?.05:.009))%360),pe=requestAnimationFrame(ve)};return pe=requestAnimationFrame(ve),()=>cancelAnimationFrame(pe)});function m(pe){u&&Fe(o,u.turn+(pe.clientX-u.x)/window.innerWidth*170)}async function _({row:pe,run:ee,sound:ve}){Fe(s,gn(pe.prize),!0),c(t).style.transform="",c(i)&&(c(i).style.transform=""),c(r).style.opacity="0",Fe(a,!0);for(let Me=0;Me<2;Me++)ve("tick"),await ee.move(c(t),[{transform:"rotate(0deg)"},{transform:"rotate(-2.5deg)"},{transform:"rotate(2.5deg)"},{transform:"rotate(0deg)"}],{duration:420,easing:Ad});ve("flip"),ee.move(c(r),[{opacity:0,transform:"scaleY(0.2)"},{opacity:.75,transform:"scaleY(1)"}],{duration:750}),await ee.move(c(i),[{transform:"translate(0px, 0px) rotate(0deg)"},{transform:"translate(180px, 120px) rotate(38deg)"}],{duration:640,easing:Ed}),Fe(a,!1)}function M(){c(i)&&(c(i).style.transform=""),c(r).style.opacity="0",Fe(s,"var(--accent)")}var T={play:_,reset:M},S=Gy();tn("pointermove",qi,m),tn("pointerup",qi,()=>u=null);let R;var E=G(S),v=G(E);Kt(v,pe=>Fe(r,pe),()=>c(r));var y=L(v,2),C=G(y);{var w=pe=>{var ee=ky();_e(()=>xt(ee,"src",e.set.image)),z(pe,ee)},A=pe=>{var ee=Fy(),ve=L(G(ee),5);Kt(ve,Me=>Fe(i,Me),()=>c(i)),z(pe,ee)};ke(C,pe=>{e.set.image?pe(w):pe(A,-1)})}Kt(y,pe=>Fe(t,pe),()=>c(t));var U=L(y,2);st(U,19,()=>c(h),pe=>pe.id,(pe,ee,ve)=>{var Me=By();let re;var V=G(Me);{var se=te=>{var O=zy();z(te,O)};ke(V,te=>{c(ee).big&&te(se)})}var Q=L(V,2);{var ae=te=>{{let O=oe(()=>c(g)?200:160);li(te,{get row(){return c(ee).row},get size(){return c(O)}})}},Y=te=>{ys(te,{get prize(){return c(ee).prize},size:160,tall:1.12,get amount(){return c(ee).amount},get corner(){return c(ee).chance},get note(){return c(ee).note},get gone(){return c(ee).gone},get lock(){return c(ee)}})};ke(Q,te=>{c(ee).row?te(ae):te(Y,-1)})}_e(te=>{re=Ke(Me,1,"float svelte-16d2egp",null,re,{big:c(ee).big}),_t(Me,`${te??""};--own:${c(ee).tone??""}`)},[()=>x(c(ve))]),tn("pointerenter",Me,()=>Fe(l,c(ee).id,!0)),tn("pointerleave",Me,()=>Fe(l,null)),z(pe,Me)});var P=L(E,2),N=G(P);gi(N,{get set(){return e.set}});var k=L(N,2);Jn(k,{});var W=L(k,2);ui(W,{});var B=L(W,2);vi(B,{});var ne=L(B,2);Ei(ne,{});var K=L(ne,2);qn(K,{size:52,wide:190});var j=L(K,2);ci(j,{});var de=L(P,2),xe=G(de);return Yn(xe,{}),_e(()=>{R=Ke(S,1,"box svelte-16d2egp",null,R,{open:c(a),few:c(g)}),_t(S,`--tone:${c(s)??""}`)}),Ct("pointerdown",S,pe=>u={x:pe.clientX,turn:c(o)}),tn("wheel",S,pe=>Fe(o,c(o)+pe.deltaY*.06)),z(n,S),Mt(T)}an(["pointerdown"]);/**
 * @license
 * Copyright 2010-2026 Three.js Authors
 * SPDX-License-Identifier: MIT
 */const Rd="188",Vy=0,Ch=1,Wy=2,Yl=1,Xy=2,xo=3,Zs=0,ai=1,di=2,Ra=0,To=1,Ph=2,Lh=3,Nh=4,Av=5,Os=100,qy=101,Yy=102,Jy=103,Zy=104,Rv=200,sf=201,Ky=202,Qy=203,Cd=204,Cv=205,$y=206,jy=207,eM=208,tM=209,nM=210,iM=211,rM=212,sM=213,aM=214,af=0,of=1,lf=2,zo=3,cf=4,uf=5,ff=6,df=7,Pd=0,oM=1,lM=2,zr=0,Pv=1,Lv=2,Nv=3,Ld=4,Iv=5,Dv=6,Uv=7,Ov=300,Ms=301,Ks=302,Jl=303,Zl=304,hf=1e3,Ir=1001,pf=1002,hn=1003,eu=1004,Ih=1005,hi=1006,cM=1007,za=1008,Si=1009,kv=1010,Fv=1011,Bo=1012,Nd=1013,xr=1014,Li=1015,yr=1016,Id=1017,Dd=1018,Ba=1020,zv=35902,Bv=35899,Gv=1021,Hv=1022,fr=1023,Yr=1026,Lr=1027,Ud=1028,Od=1029,Qs=1030,kd=1031,Fd=1033,Kl=33776,Ql=33777,$l=33778,jl=33779,mf=35840,vf=35841,gf=35842,_f=35843,xf=36196,yf=37492,Mf=37496,Sf=37488,bf=37489,pc=37490,wf=37491,Ef=37808,Tf=37809,Af=37810,Rf=37811,Cf=37812,Pf=37813,Lf=37814,Nf=37815,If=37816,Df=37817,Uf=37818,Of=37819,kf=37820,Ff=37821,zf=36492,Bf=36494,Gf=36495,Hf=36283,Vf=36284,mc=36285,Wf=36286,uM=3200,vc=0,fM=1,cs="",yi="srgb",gc="srgb-linear",_c="linear",Jt="srgb",tu=7680,dM=519,hM=512,pM=513,mM=514,Vv=515,vM=516,gM=517,Wv=518,Xv=519,qv=35044,Dh="300 es",Ji=2e3,Go=2001;function _M(n){for(let e=n.length-1;e>=0;--e)if(n[e]>=65535)return!0;return!1}function xc(n){return document.createElementNS("http://www.w3.org/1999/xhtml",n)}function xM(){const n=xc("canvas");return n.style.display="block",n}const Uh={};function yc(...n){const e="THREE."+n.shift();console.log(e,...n)}function Yv(n){const e=n[0];if(typeof e=="string"&&e.startsWith("TSL:")){const t=n[1];t&&t.isStackTrace?n[0]+=" "+t.getLocation():n[1]='Stack trace not available. Enable "THREE.Node.captureStackTrace" to capture stack traces.'}return n}function wt(...n){n=Yv(n);const e="THREE."+n.shift();{const t=n[0];t&&t.isStackTrace?console.warn(t.getError(e)):console.warn(e,...n)}}function zt(...n){n=Yv(n);const e="THREE."+n.shift();{const t=n[0];t&&t.isStackTrace?console.error(t.getError(e)):console.error(e,...n)}}function Dr(...n){const e=n.join(" ");e in Uh||(Uh[e]=!0,wt(...n))}function yM(n,e,t){return new Promise(function(i,r){function s(){switch(n.clientWaitSync(e,n.SYNC_FLUSH_COMMANDS_BIT,0)){case n.WAIT_FAILED:r();break;case n.TIMEOUT_EXPIRED:setTimeout(s,t);break;default:i()}}setTimeout(s,t)})}const MM={[af]:af,[lf]:ff,[cf]:cf,[zo]:uf,[of]:of,[ff]:lf,[df]:df,[uf]:zo};class na{addEventListener(e,t){this._listeners===void 0&&(this._listeners={});const i=this._listeners;i[e]===void 0&&(i[e]=[]),i[e].indexOf(t)===-1&&i[e].push(t)}hasEventListener(e,t){const i=this._listeners;return i===void 0?!1:i[e]!==void 0&&i[e].indexOf(t)!==-1}removeEventListener(e,t){const i=this._listeners;if(i===void 0)return;const r=i[e];if(r!==void 0){const s=r.indexOf(t);s!==-1&&r.splice(s,1)}}dispatchEvent(e){const t=this._listeners;if(t===void 0)return;const i=t[e.type];if(i!==void 0){e.target=this;const r=i.slice(0);for(let s=0,a=r.length;s<a;s++)r[s].call(this,e);e.target=null}}}const Fn=["00","01","02","03","04","05","06","07","08","09","0a","0b","0c","0d","0e","0f","10","11","12","13","14","15","16","17","18","19","1a","1b","1c","1d","1e","1f","20","21","22","23","24","25","26","27","28","29","2a","2b","2c","2d","2e","2f","30","31","32","33","34","35","36","37","38","39","3a","3b","3c","3d","3e","3f","40","41","42","43","44","45","46","47","48","49","4a","4b","4c","4d","4e","4f","50","51","52","53","54","55","56","57","58","59","5a","5b","5c","5d","5e","5f","60","61","62","63","64","65","66","67","68","69","6a","6b","6c","6d","6e","6f","70","71","72","73","74","75","76","77","78","79","7a","7b","7c","7d","7e","7f","80","81","82","83","84","85","86","87","88","89","8a","8b","8c","8d","8e","8f","90","91","92","93","94","95","96","97","98","99","9a","9b","9c","9d","9e","9f","a0","a1","a2","a3","a4","a5","a6","a7","a8","a9","aa","ab","ac","ad","ae","af","b0","b1","b2","b3","b4","b5","b6","b7","b8","b9","ba","bb","bc","bd","be","bf","c0","c1","c2","c3","c4","c5","c6","c7","c8","c9","ca","cb","cc","cd","ce","cf","d0","d1","d2","d3","d4","d5","d6","d7","d8","d9","da","db","dc","dd","de","df","e0","e1","e2","e3","e4","e5","e6","e7","e8","e9","ea","eb","ec","ed","ee","ef","f0","f1","f2","f3","f4","f5","f6","f7","f8","f9","fa","fb","fc","fd","fe","ff"],nu=Math.PI/180,Mc=180/Math.PI;function ws(){const n=Math.random()*4294967295|0,e=Math.random()*4294967295|0,t=Math.random()*4294967295|0,i=Math.random()*4294967295|0;return(Fn[n&255]+Fn[n>>8&255]+Fn[n>>16&255]+Fn[n>>24&255]+"-"+Fn[e&255]+Fn[e>>8&255]+"-"+Fn[e>>16&15|64]+Fn[e>>24&255]+"-"+Fn[t&63|128]+Fn[t>>8&255]+"-"+Fn[t>>16&255]+Fn[t>>24&255]+Fn[i&255]+Fn[i>>8&255]+Fn[i>>16&255]+Fn[i>>24&255]).toLowerCase()}function It(n,e,t){return Math.max(e,Math.min(t,n))}function SM(n,e){return(n%e+e)%e}function iu(n,e,t){return(1-t)*n+t*e}function Xf(n){return Math.pow(2,Math.floor(Math.log2(n)))}function Oc(n){switch(n.constructor){case Uint32Array:return 4294967295;case Uint16Array:return 65535;case Uint8Array:case Uint8ClampedArray:return 255;case Int32Array:return 2147483647;case Int16Array:return 32767;case Int8Array:return 127;default:return}}function Jv(n,e){if(e.constructor===Float32Array||typeof Float16Array<"u"&&e.constructor===Float16Array)return n;const t=Oc(e);if(t===void 0)throw new Error("THREE.MathUtils: Invalid component type.");return Math.max(n/t,-1)}function Zv(n,e){if(e.constructor===Float32Array||typeof Float16Array<"u"&&e.constructor===Float16Array)return n;const t=Oc(e);if(t===void 0)throw new Error("THREE.MathUtils: Invalid component type.");return Math.round(n*t)}class Ze{static{this.prototype.isVector2=!0}constructor(e=0,t=0){this.x=e,this.y=t}get width(){return this.x}set width(e){this.x=e}get height(){return this.y}set height(e){this.y=e}set(e,t){return this.x=e,this.y=t,this}setScalar(e){return this.x=e,this.y=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;default:throw new Error("THREE.Vector2: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;default:throw new Error("THREE.Vector2: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y)}copy(e){return this.x=e.x,this.y=e.y,this}add(e){return this.x+=e.x,this.y+=e.y,this}addScalar(e){return this.x+=e,this.y+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this}subScalar(e){return this.x-=e,this.y-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this}multiply(e){return this.x*=e.x,this.y*=e.y,this}multiplyScalar(e){return this.x*=e,this.y*=e,this}divide(e){return this.x/=e.x,this.y/=e.y,this}divideScalar(e){return this.multiplyScalar(1/e)}applyMatrix3(e){const t=this.x,i=this.y,r=e.elements;return this.x=r[0]*t+r[3]*i+r[6],this.y=r[1]*t+r[4]*i+r[7],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this}clamp(e,t){return this.x=It(this.x,e.x,t.x),this.y=It(this.y,e.y,t.y),this}clampScalar(e,t){return this.x=It(this.x,e,t),this.y=It(this.y,e,t),this}clampLength(e,t){const i=this.length();return this.divideScalar(i||1).multiplyScalar(It(i,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this}negate(){return this.x=-this.x,this.y=-this.y,this}dot(e){return this.x*e.x+this.y*e.y}cross(e){return this.x*e.y-this.y*e.x}lengthSq(){return this.x*this.x+this.y*this.y}length(){return Math.sqrt(this.x*this.x+this.y*this.y)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)}normalize(){return this.divideScalar(this.length()||1)}angle(){return Math.atan2(-this.y,-this.x)+Math.PI}angleTo(e){const t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;const i=this.dot(e)/t;return Math.acos(It(i,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){const t=this.x-e.x,i=this.y-e.y;return t*t+i*i}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this}lerpVectors(e,t,i){return this.x=e.x+(t.x-e.x)*i,this.y=e.y+(t.y-e.y)*i,this}equals(e){return e.x===this.x&&e.y===this.y}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this}rotateAround(e,t){const i=Math.cos(t),r=Math.sin(t),s=this.x-e.x,a=this.y-e.y;return this.x=s*i-a*r+e.x,this.y=s*r+a*i+e.y,this}random(){return this.x=Math.random(),this.y=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y}}class Ss{constructor(e=0,t=0,i=0,r=1){this.isQuaternion=!0,this._x=e,this._y=t,this._z=i,this._w=r}static slerpFlat(e,t,i,r,s,a,o){let l=i[r+0],u=i[r+1],f=i[r+2],d=i[r+3],h=s[a+0],p=s[a+1],g=s[a+2],x=s[a+3];if(d!==x||l!==h||u!==p||f!==g){let m=l*h+u*p+f*g+d*x;m<0&&(h=-h,p=-p,g=-g,x=-x,m=-m);let _=1-o;if(m<.9995){const M=Math.acos(m),T=Math.sin(M);_=Math.sin(_*M)/T,o=Math.sin(o*M)/T,l=l*_+h*o,u=u*_+p*o,f=f*_+g*o,d=d*_+x*o}else{l=l*_+h*o,u=u*_+p*o,f=f*_+g*o,d=d*_+x*o;const M=1/Math.sqrt(l*l+u*u+f*f+d*d);l*=M,u*=M,f*=M,d*=M}}e[t]=l,e[t+1]=u,e[t+2]=f,e[t+3]=d}static multiplyQuaternionsFlat(e,t,i,r,s,a){const o=i[r],l=i[r+1],u=i[r+2],f=i[r+3],d=s[a],h=s[a+1],p=s[a+2],g=s[a+3];return e[t]=o*g+f*d+l*p-u*h,e[t+1]=l*g+f*h+u*d-o*p,e[t+2]=u*g+f*p+o*h-l*d,e[t+3]=f*g-o*d-l*h-u*p,e}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get w(){return this._w}set w(e){this._w=e,this._onChangeCallback()}set(e,t,i,r){return this._x=e,this._y=t,this._z=i,this._w=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._w)}copy(e){return this._x=e.x,this._y=e.y,this._z=e.z,this._w=e.w,this._onChangeCallback(),this}setFromEuler(e,t=!0){const i=e._x,r=e._y,s=e._z,a=e._order,o=Math.cos,l=Math.sin,u=o(i/2),f=o(r/2),d=o(s/2),h=l(i/2),p=l(r/2),g=l(s/2);switch(a){case"XYZ":this._x=h*f*d+u*p*g,this._y=u*p*d-h*f*g,this._z=u*f*g+h*p*d,this._w=u*f*d-h*p*g;break;case"YXZ":this._x=h*f*d+u*p*g,this._y=u*p*d-h*f*g,this._z=u*f*g-h*p*d,this._w=u*f*d+h*p*g;break;case"ZXY":this._x=h*f*d-u*p*g,this._y=u*p*d+h*f*g,this._z=u*f*g+h*p*d,this._w=u*f*d-h*p*g;break;case"ZYX":this._x=h*f*d-u*p*g,this._y=u*p*d+h*f*g,this._z=u*f*g-h*p*d,this._w=u*f*d+h*p*g;break;case"YZX":this._x=h*f*d+u*p*g,this._y=u*p*d+h*f*g,this._z=u*f*g-h*p*d,this._w=u*f*d-h*p*g;break;case"XZY":this._x=h*f*d-u*p*g,this._y=u*p*d-h*f*g,this._z=u*f*g+h*p*d,this._w=u*f*d+h*p*g;break;default:wt("Quaternion: .setFromEuler() encountered an unknown order: "+a)}return t===!0&&this._onChangeCallback(),this}setFromAxisAngle(e,t){const i=t/2,r=Math.sin(i);return this._x=e.x*r,this._y=e.y*r,this._z=e.z*r,this._w=Math.cos(i),this._onChangeCallback(),this}setFromRotationMatrix(e){const t=e.elements,i=t[0],r=t[4],s=t[8],a=t[1],o=t[5],l=t[9],u=t[2],f=t[6],d=t[10],h=i+o+d;if(h>0){const p=.5/Math.sqrt(h+1);this._w=.25/p,this._x=(f-l)*p,this._y=(s-u)*p,this._z=(a-r)*p}else if(i>o&&i>d){const p=2*Math.sqrt(1+i-o-d);this._w=(f-l)/p,this._x=.25*p,this._y=(r+a)/p,this._z=(s+u)/p}else if(o>d){const p=2*Math.sqrt(1+o-i-d);this._w=(s-u)/p,this._x=(r+a)/p,this._y=.25*p,this._z=(l+f)/p}else{const p=2*Math.sqrt(1+d-i-o);this._w=(a-r)/p,this._x=(s+u)/p,this._y=(l+f)/p,this._z=.25*p}return this._onChangeCallback(),this}setFromUnitVectors(e,t){let i=e.dot(t)+1;return i<1e-8?(i=0,Math.abs(e.x)>Math.abs(e.z)?(this._x=-e.y,this._y=e.x,this._z=0,this._w=i):(this._x=0,this._y=-e.z,this._z=e.y,this._w=i)):(this._x=e.y*t.z-e.z*t.y,this._y=e.z*t.x-e.x*t.z,this._z=e.x*t.y-e.y*t.x,this._w=i),this.normalize()}angleTo(e){return 2*Math.acos(Math.abs(It(this.dot(e),-1,1)))}rotateTowards(e,t){const i=this.angleTo(e);if(i===0)return this;const r=Math.min(1,t/i);return this.slerp(e,r),this}identity(){return this.set(0,0,0,1)}invert(){return this.conjugate()}conjugate(){return this._x*=-1,this._y*=-1,this._z*=-1,this._onChangeCallback(),this}dot(e){return this._x*e._x+this._y*e._y+this._z*e._z+this._w*e._w}lengthSq(){return this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w}length(){return Math.sqrt(this._x*this._x+this._y*this._y+this._z*this._z+this._w*this._w)}normalize(){let e=this.length();return e===0?(this._x=0,this._y=0,this._z=0,this._w=1):(e=1/e,this._x=this._x*e,this._y=this._y*e,this._z=this._z*e,this._w=this._w*e),this._onChangeCallback(),this}multiply(e){return this.multiplyQuaternions(this,e)}premultiply(e){return this.multiplyQuaternions(e,this)}multiplyQuaternions(e,t){const i=e._x,r=e._y,s=e._z,a=e._w,o=t._x,l=t._y,u=t._z,f=t._w;return this._x=i*f+a*o+r*u-s*l,this._y=r*f+a*l+s*o-i*u,this._z=s*f+a*u+i*l-r*o,this._w=a*f-i*o-r*l-s*u,this._onChangeCallback(),this}slerp(e,t){let i=e._x,r=e._y,s=e._z,a=e._w,o=this.dot(e);o<0&&(i=-i,r=-r,s=-s,a=-a,o=-o);let l=1-t;if(o<.9995){const u=Math.acos(o),f=Math.sin(u);l=Math.sin(l*u)/f,t=Math.sin(t*u)/f,this._x=this._x*l+i*t,this._y=this._y*l+r*t,this._z=this._z*l+s*t,this._w=this._w*l+a*t,this._onChangeCallback()}else this._x=this._x*l+i*t,this._y=this._y*l+r*t,this._z=this._z*l+s*t,this._w=this._w*l+a*t,this.normalize();return this}slerpQuaternions(e,t,i){return this.copy(e).slerp(t,i)}random(){const e=2*Math.PI*Math.random(),t=2*Math.PI*Math.random(),i=Math.random(),r=Math.sqrt(1-i),s=Math.sqrt(i);return this.set(r*Math.sin(e),r*Math.cos(e),s*Math.sin(t),s*Math.cos(t))}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._w===this._w}fromArray(e,t=0){return this._x=e[t],this._y=e[t+1],this._z=e[t+2],this._w=e[t+3],this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._w,e}fromBufferAttribute(e,t){return this._x=e.getX(t),this._y=e.getY(t),this._z=e.getZ(t),this._w=e.getW(t),this._onChangeCallback(),this}toJSON(){return this.toArray()}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._w}}class he{static{this.prototype.isVector3=!0}constructor(e=0,t=0,i=0){this.x=e,this.y=t,this.z=i}set(e,t,i){return i===void 0&&(i=this.z),this.x=e,this.y=t,this.z=i,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;default:throw new Error("THREE.Vector3: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;default:throw new Error("THREE.Vector3: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this}multiplyVectors(e,t){return this.x=e.x*t.x,this.y=e.y*t.y,this.z=e.z*t.z,this}applyEuler(e){return this.applyQuaternion(Oh.setFromEuler(e))}applyAxisAngle(e,t){return this.applyQuaternion(Oh.setFromAxisAngle(e,t))}applyMatrix3(e){const t=this.x,i=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[3]*i+s[6]*r,this.y=s[1]*t+s[4]*i+s[7]*r,this.z=s[2]*t+s[5]*i+s[8]*r,this}applyNormalMatrix(e){return this.applyMatrix3(e).normalize()}applyMatrix4(e){const t=this.x,i=this.y,r=this.z,s=e.elements,a=1/(s[3]*t+s[7]*i+s[11]*r+s[15]);return this.x=(s[0]*t+s[4]*i+s[8]*r+s[12])*a,this.y=(s[1]*t+s[5]*i+s[9]*r+s[13])*a,this.z=(s[2]*t+s[6]*i+s[10]*r+s[14])*a,this}applyQuaternion(e){const t=this.x,i=this.y,r=this.z,s=e.x,a=e.y,o=e.z,l=e.w,u=2*(a*r-o*i),f=2*(o*t-s*r),d=2*(s*i-a*t);return this.x=t+l*u+a*d-o*f,this.y=i+l*f+o*u-s*d,this.z=r+l*d+s*f-a*u,this}project(e){return this.applyMatrix4(e.matrixWorldInverse).applyMatrix4(e.projectionMatrix)}unproject(e){return this.applyMatrix4(e.projectionMatrixInverse).applyMatrix4(e.matrixWorld)}transformDirection(e){const t=this.x,i=this.y,r=this.z,s=e.elements;return this.x=s[0]*t+s[4]*i+s[8]*r,this.y=s[1]*t+s[5]*i+s[9]*r,this.z=s[2]*t+s[6]*i+s[10]*r,this.normalize()}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this}divideScalar(e){return this.multiplyScalar(1/e)}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this}clamp(e,t){return this.x=It(this.x,e.x,t.x),this.y=It(this.y,e.y,t.y),this.z=It(this.z,e.z,t.z),this}clampScalar(e,t){return this.x=It(this.x,e,t),this.y=It(this.y,e,t),this.z=It(this.z,e,t),this}clampLength(e,t){const i=this.length();return this.divideScalar(i||1).multiplyScalar(It(i,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this}lerpVectors(e,t,i){return this.x=e.x+(t.x-e.x)*i,this.y=e.y+(t.y-e.y)*i,this.z=e.z+(t.z-e.z)*i,this}cross(e){return this.crossVectors(this,e)}crossVectors(e,t){const i=e.x,r=e.y,s=e.z,a=t.x,o=t.y,l=t.z;return this.x=r*l-s*o,this.y=s*a-i*l,this.z=i*o-r*a,this}projectOnVector(e){const t=e.lengthSq();if(t===0)return this.set(0,0,0);const i=e.dot(this)/t;return this.copy(e).multiplyScalar(i)}projectOnPlane(e){return ru.copy(this).projectOnVector(e),this.sub(ru)}reflect(e){return this.sub(ru.copy(e).multiplyScalar(2*this.dot(e)))}angleTo(e){const t=Math.sqrt(this.lengthSq()*e.lengthSq());if(t===0)return Math.PI/2;const i=this.dot(e)/t;return Math.acos(It(i,-1,1))}distanceTo(e){return Math.sqrt(this.distanceToSquared(e))}distanceToSquared(e){const t=this.x-e.x,i=this.y-e.y,r=this.z-e.z;return t*t+i*i+r*r}manhattanDistanceTo(e){return Math.abs(this.x-e.x)+Math.abs(this.y-e.y)+Math.abs(this.z-e.z)}setFromSpherical(e){return this.setFromSphericalCoords(e.radius,e.phi,e.theta)}setFromSphericalCoords(e,t,i){const r=Math.sin(t)*e;return this.x=r*Math.sin(i),this.y=Math.cos(t)*e,this.z=r*Math.cos(i),this}setFromCylindrical(e){return this.setFromCylindricalCoords(e.radius,e.theta,e.y)}setFromCylindricalCoords(e,t,i){return this.x=e*Math.sin(t),this.y=i,this.z=e*Math.cos(t),this}setFromMatrixPosition(e){const t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this}setFromMatrixScale(e){const t=this.setFromMatrixColumn(e,0).length(),i=this.setFromMatrixColumn(e,1).length(),r=this.setFromMatrixColumn(e,2).length();return this.x=t,this.y=i,this.z=r,this}setFromMatrixColumn(e,t){return this.fromArray(e.elements,t*4)}setFromMatrix3Column(e,t){return this.fromArray(e.elements,t*3)}setFromEuler(e){return this.x=e._x,this.y=e._y,this.z=e._z,this}setFromColor(e){return this.x=e.r,this.y=e.g,this.z=e.b,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this}randomDirection(){const e=Math.random()*Math.PI*2,t=Math.random()*2-1,i=Math.sqrt(1-t*t);return this.x=i*Math.cos(e),this.y=t,this.z=i*Math.sin(e),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z}}const ru=new he,Oh=new Ss;class Et{static{this.prototype.isMatrix3=!0}constructor(e,t,i,r,s,a,o,l,u){this.elements=[1,0,0,0,1,0,0,0,1],e!==void 0&&this.set(e,t,i,r,s,a,o,l,u)}set(e,t,i,r,s,a,o,l,u){const f=this.elements;return f[0]=e,f[1]=r,f[2]=o,f[3]=t,f[4]=s,f[5]=l,f[6]=i,f[7]=a,f[8]=u,this}identity(){return this.set(1,0,0,0,1,0,0,0,1),this}copy(e){const t=this.elements,i=e.elements;return t[0]=i[0],t[1]=i[1],t[2]=i[2],t[3]=i[3],t[4]=i[4],t[5]=i[5],t[6]=i[6],t[7]=i[7],t[8]=i[8],this}extractBasis(e,t,i){return e.setFromMatrix3Column(this,0),t.setFromMatrix3Column(this,1),i.setFromMatrix3Column(this,2),this}setFromMatrix4(e){const t=e.elements;return this.set(t[0],t[4],t[8],t[1],t[5],t[9],t[2],t[6],t[10]),this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){const i=e.elements,r=t.elements,s=this.elements,a=i[0],o=i[3],l=i[6],u=i[1],f=i[4],d=i[7],h=i[2],p=i[5],g=i[8],x=r[0],m=r[3],_=r[6],M=r[1],T=r[4],S=r[7],R=r[2],E=r[5],v=r[8];return s[0]=a*x+o*M+l*R,s[3]=a*m+o*T+l*E,s[6]=a*_+o*S+l*v,s[1]=u*x+f*M+d*R,s[4]=u*m+f*T+d*E,s[7]=u*_+f*S+d*v,s[2]=h*x+p*M+g*R,s[5]=h*m+p*T+g*E,s[8]=h*_+p*S+g*v,this}multiplyScalar(e){const t=this.elements;return t[0]*=e,t[3]*=e,t[6]*=e,t[1]*=e,t[4]*=e,t[7]*=e,t[2]*=e,t[5]*=e,t[8]*=e,this}determinant(){const e=this.elements,t=e[0],i=e[1],r=e[2],s=e[3],a=e[4],o=e[5],l=e[6],u=e[7],f=e[8];return t*a*f-t*o*u-i*s*f+i*o*l+r*s*u-r*a*l}invert(){const e=this.elements,t=e[0],i=e[1],r=e[2],s=e[3],a=e[4],o=e[5],l=e[6],u=e[7],f=e[8],d=f*a-o*u,h=o*l-f*s,p=u*s-a*l,g=t*d+i*h+r*p;if(g===0)return this.set(0,0,0,0,0,0,0,0,0);const x=1/g;return e[0]=d*x,e[1]=(r*u-f*i)*x,e[2]=(o*i-r*a)*x,e[3]=h*x,e[4]=(f*t-r*l)*x,e[5]=(r*s-o*t)*x,e[6]=p*x,e[7]=(i*l-u*t)*x,e[8]=(a*t-i*s)*x,this}transpose(){let e;const t=this.elements;return e=t[1],t[1]=t[3],t[3]=e,e=t[2],t[2]=t[6],t[6]=e,e=t[5],t[5]=t[7],t[7]=e,this}getNormalMatrix(e){return this.setFromMatrix4(e).invert().transpose()}transposeIntoArray(e){const t=this.elements;return e[0]=t[0],e[1]=t[3],e[2]=t[6],e[3]=t[1],e[4]=t[4],e[5]=t[7],e[6]=t[2],e[7]=t[5],e[8]=t[8],this}setUvTransform(e,t,i,r,s,a,o){const l=Math.cos(s),u=Math.sin(s);return this.set(i*l,i*u,-i*(l*a+u*o)+a+e,-r*u,r*l,-r*(-u*a+l*o)+o+t,0,0,1),this}scale(e,t){return Dr("Matrix3: .scale() is deprecated. Use .makeScale() instead."),this.premultiply(su.makeScale(e,t)),this}rotate(e){return Dr("Matrix3: .rotate() is deprecated. Use .makeRotation() instead."),this.premultiply(su.makeRotation(-e)),this}translate(e,t){return Dr("Matrix3: .translate() is deprecated. Use .makeTranslation() instead."),this.premultiply(su.makeTranslation(e,t)),this}makeTranslation(e,t){return e.isVector2?this.set(1,0,e.x,0,1,e.y,0,0,1):this.set(1,0,e,0,1,t,0,0,1),this}makeRotation(e){const t=Math.cos(e),i=Math.sin(e);return this.set(t,-i,0,i,t,0,0,0,1),this}makeScale(e,t){return this.set(e,0,0,0,t,0,0,0,1),this}equals(e){const t=this.elements,i=e.elements;for(let r=0;r<9;r++)if(t[r]!==i[r])return!1;return!0}fromArray(e,t=0){for(let i=0;i<9;i++)this.elements[i]=e[i+t];return this}toArray(e=[],t=0){const i=this.elements;return e[t]=i[0],e[t+1]=i[1],e[t+2]=i[2],e[t+3]=i[3],e[t+4]=i[4],e[t+5]=i[5],e[t+6]=i[6],e[t+7]=i[7],e[t+8]=i[8],e}clone(){return new this.constructor().fromArray(this.elements)}}const su=new Et,kh=new Et().set(.4123908,.3575843,.1804808,.212639,.7151687,.0721923,.0193308,.1191948,.9505322),Fh=new Et().set(3.2409699,-1.5373832,-.4986108,-.9692436,1.8759675,.0415551,.0556301,-.203977,1.0569715);function bM(){const n={enabled:!0,workingColorSpace:gc,spaces:{},convert:function(r,s,a){return this.enabled===!1||s===a||!s||!a||(this.spaces[s].transfer===Jt&&(r.r=Br(r.r),r.g=Br(r.g),r.b=Br(r.b)),this.spaces[s].primaries!==this.spaces[a].primaries&&(r.applyMatrix3(this.spaces[s].toXYZ),r.applyMatrix3(this.spaces[a].fromXYZ)),this.spaces[a].transfer===Jt&&(r.r=Ca(r.r),r.g=Ca(r.g),r.b=Ca(r.b))),r},workingToColorSpace:function(r,s){return this.convert(r,this.workingColorSpace,s)},colorSpaceToWorking:function(r,s){return this.convert(r,s,this.workingColorSpace)},getPrimaries:function(r){return this.spaces[r].primaries},getTransfer:function(r){return r===cs?_c:this.spaces[r].transfer},getToneMappingMode:function(r){return this.spaces[r].outputColorSpaceConfig.toneMappingMode||"standard"},getLuminanceCoefficients:function(r,s=this.workingColorSpace){return r.fromArray(this.spaces[s].luminanceCoefficients)},define:function(r){Object.assign(this.spaces,r)},_getMatrix:function(r,s,a){return r.copy(this.spaces[a].fromXYZ).multiply(this.spaces[s].toXYZ)},_getDrawingBufferColorSpace:function(r){return this.spaces[r].outputColorSpaceConfig.drawingBufferColorSpace},_getUnpackColorSpace:function(r=this.workingColorSpace){return this.spaces[r].workingColorSpaceConfig.unpackColorSpace}},e=[.64,.33,.3,.6,.15,.06],t=[.2126,.7152,.0722],i=[.3127,.329];return n.define({[gc]:{primaries:e,whitePoint:i,transfer:_c,toXYZ:kh,fromXYZ:Fh,luminanceCoefficients:t,workingColorSpaceConfig:{unpackColorSpace:yi},outputColorSpaceConfig:{drawingBufferColorSpace:yi}},[yi]:{primaries:e,whitePoint:i,transfer:Jt,toXYZ:kh,fromXYZ:Fh,luminanceCoefficients:t,outputColorSpaceConfig:{drawingBufferColorSpace:yi}}}),n}const Ot=bM();function Br(n){return n<.04045?n*.0773993808:Math.pow(n*.9478672986+.0521327014,2.4)}function Ca(n){return n<.0031308?n*12.92:1.055*Math.pow(n,.41666)-.055}let ra;class wM{static getDataURL(e,t="image/png"){if(/^data:/i.test(e.src)||typeof HTMLCanvasElement>"u")return e.src;let i;if(e instanceof HTMLCanvasElement)i=e;else{ra===void 0&&(ra=xc("canvas")),ra.width=e.width,ra.height=e.height;const r=ra.getContext("2d");e instanceof ImageData?r.putImageData(e,0,0):r.drawImage(e,0,0,e.width,e.height),i=ra}return i.toDataURL(t)}static sRGBToLinear(e){if(typeof HTMLImageElement<"u"&&e instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&e instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&e instanceof ImageBitmap){const t=xc("canvas");t.width=e.width,t.height=e.height;const i=t.getContext("2d");i.drawImage(e,0,0,e.width,e.height);const r=i.getImageData(0,0,e.width,e.height),s=r.data;for(let a=0;a<s.length;a++)s[a]=Br(s[a]/255)*255;return i.putImageData(r,0,0),t}else if(e.data){const t=e.data.slice(0);for(let i=0;i<t.length;i++)t instanceof Uint8Array||t instanceof Uint8ClampedArray?t[i]=Math.floor(Br(t[i]/255)*255):t[i]=Br(t[i]);return{data:t,width:e.width,height:e.height}}else return wt("ImageUtils.sRGBToLinear(): Unsupported image type. No color space conversion applied."),e}}let EM=0;class zd{constructor(e=null){this.isTextureSource=!0,Object.defineProperty(this,"id",{value:EM++}),this.uuid=ws(),this.data=e,this.dataReady=!0,this.version=0}getSize(e){const t=this.data;return typeof HTMLVideoElement<"u"&&t instanceof HTMLVideoElement?e.set(t.videoWidth,t.videoHeight,0):typeof VideoFrame<"u"&&t instanceof VideoFrame?e.set(t.displayWidth,t.displayHeight,0):t!==null?e.set(t.width||0,t.height||0,t.depth||0):e.set(0,0,0),e}set needsUpdate(e){e===!0&&this.version++}toJSON(e){const t=e===void 0||typeof e=="string";if(!t&&e.images[this.uuid]!==void 0)return e.images[this.uuid];const i={uuid:this.uuid,url:""},r=this.data;if(r!==null){let s;if(Array.isArray(r)){s=[];for(let a=0,o=r.length;a<o;a++)r[a].isDataTexture?s.push(au(r[a].image)):s.push(au(r[a]))}else s=au(r);i.url=s}return t||(e.images[this.uuid]=i),i}}function au(n){return typeof HTMLImageElement<"u"&&n instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&n instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&n instanceof ImageBitmap?wM.getDataURL(n):n.data?{data:Array.from(n.data),width:n.width,height:n.height,type:n.data.constructor.name}:(wt("Texture: Unable to serialize Texture."),{})}let TM=0;const ou=new he;class Xn extends na{constructor(e=Xn.DEFAULT_IMAGE,t=Xn.DEFAULT_MAPPING,i=Ir,r=Ir,s=hi,a=za,o=fr,l=Si,u=Xn.DEFAULT_ANISOTROPY,f=cs){super(),this.isTexture=!0,Object.defineProperty(this,"id",{value:TM++}),this.uuid=ws(),this.name="",this.source=new zd(e),this.mipmaps=[],this.mapping=t,this.channel=0,this.wrapS=i,this.wrapT=r,this.magFilter=s,this.minFilter=a,this.anisotropy=u,this.format=o,this.internalFormat=null,this.type=l,this.offset=new Ze(0,0),this.repeat=new Ze(1,1),this.center=new Ze(0,0),this.rotation=0,this.matrixAutoUpdate=!0,this.matrix=new Et,this.generateMipmaps=!0,this.mipmapsAutoUpdate=!0,this.premultiplyAlpha=!1,this.flipY=!0,this.unpackAlignment=4,this.colorSpace=f,this.userData={},this.updateRanges=[],this.version=0,this.onUpdate=null,this.renderTarget=null,this.isRenderTargetTexture=!1,this.isArrayTexture=!!(e&&e.depth&&e.depth>1),this.pmremVersion=0,this.isPMREMTexture=!1,this.normalized=!1}get width(){return this.source.getSize(ou).x}get height(){return this.source.getSize(ou).y}get depth(){return this.source.getSize(ou).z}get image(){return this.source.data}set image(e){this.source.data=e}updateMatrix(){this.matrix.setUvTransform(this.offset.x,this.offset.y,this.repeat.x,this.repeat.y,this.rotation,this.center.x,this.center.y)}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}clone(){return new this.constructor().copy(this)}copy(e){return this.name=e.name,this.source=e.source,this.mipmaps=e.mipmaps.slice(0),this.mapping=e.mapping,this.channel=e.channel,this.wrapS=e.wrapS,this.wrapT=e.wrapT,this.magFilter=e.magFilter,this.minFilter=e.minFilter,this.anisotropy=e.anisotropy,this.format=e.format,this.internalFormat=e.internalFormat,this.type=e.type,this.normalized=e.normalized,this.offset.copy(e.offset),this.repeat.copy(e.repeat),this.center.copy(e.center),this.rotation=e.rotation,this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrix.copy(e.matrix),this.generateMipmaps=e.generateMipmaps,this.mipmapsAutoUpdate=e.mipmapsAutoUpdate,this.premultiplyAlpha=e.premultiplyAlpha,this.flipY=e.flipY,this.unpackAlignment=e.unpackAlignment,this.colorSpace=e.colorSpace,this.renderTarget=e.renderTarget,this.isRenderTargetTexture=e.isRenderTargetTexture,this.isPMREMTexture=e.isPMREMTexture,this.isArrayTexture=e.isArrayTexture,this.userData=JSON.parse(JSON.stringify(e.userData)),this.needsUpdate=!0,this}setValues(e){for(const t in e){const i=e[t];if(i===void 0){wt(`Texture.setValues(): parameter '${t}' has value of undefined.`);continue}const r=this[t];if(r===void 0){wt(`Texture.setValues(): property '${t}' does not exist.`);continue}r&&i&&r.isVector2&&i.isVector2||r&&i&&r.isVector3&&i.isVector3||r&&i&&r.isMatrix3&&i.isMatrix3?r.copy(i):this[t]=i}}toJSON(e){const t=e===void 0||typeof e=="string";if(!t&&e.textures[this.uuid]!==void 0)return e.textures[this.uuid];const i={metadata:{version:4.7,type:"Texture",generator:"Texture.toJSON"},uuid:this.uuid,name:this.name,image:this.source.toJSON(e).uuid,mapping:this.mapping,channel:this.channel,repeat:[this.repeat.x,this.repeat.y],offset:[this.offset.x,this.offset.y],center:[this.center.x,this.center.y],rotation:this.rotation,wrap:[this.wrapS,this.wrapT],format:this.format,internalFormat:this.internalFormat,type:this.type,normalized:this.normalized,colorSpace:this.colorSpace,minFilter:this.minFilter,magFilter:this.magFilter,anisotropy:this.anisotropy,flipY:this.flipY,generateMipmaps:this.generateMipmaps,mipmapsAutoUpdate:this.mipmapsAutoUpdate,premultiplyAlpha:this.premultiplyAlpha,unpackAlignment:this.unpackAlignment};return Object.keys(this.userData).length>0&&(i.userData=this.userData),t||(e.textures[this.uuid]=i),i}dispose(){this.dispatchEvent({type:"dispose"})}transformUv(e){if(this.mapping!==Ov)return e;if(e.applyMatrix3(this.matrix),e.x<0||e.x>1)switch(this.wrapS){case hf:e.x=e.x-Math.floor(e.x);break;case Ir:e.x=e.x<0?0:1;break;case pf:Math.abs(Math.floor(e.x)%2)===1?e.x=Math.ceil(e.x)-e.x:e.x=e.x-Math.floor(e.x);break}if(e.y<0||e.y>1)switch(this.wrapT){case hf:e.y=e.y-Math.floor(e.y);break;case Ir:e.y=e.y<0?0:1;break;case pf:Math.abs(Math.floor(e.y)%2)===1?e.y=Math.ceil(e.y)-e.y:e.y=e.y-Math.floor(e.y);break}return this.flipY&&(e.y=1-e.y),e}set needsUpdate(e){e===!0&&(this.version++,this.source.needsUpdate=!0)}set needsPMREMUpdate(e){e===!0&&this.pmremVersion++}}Xn.DEFAULT_IMAGE=null;Xn.DEFAULT_MAPPING=Ov;Xn.DEFAULT_ANISOTROPY=1;class cn{static{this.prototype.isVector4=!0}constructor(e=0,t=0,i=0,r=1){this.x=e,this.y=t,this.z=i,this.w=r}get width(){return this.z}set width(e){this.z=e}get height(){return this.w}set height(e){this.w=e}set(e,t,i,r){return this.x=e,this.y=t,this.z=i,this.w=r,this}setScalar(e){return this.x=e,this.y=e,this.z=e,this.w=e,this}setX(e){return this.x=e,this}setY(e){return this.y=e,this}setZ(e){return this.z=e,this}setW(e){return this.w=e,this}setComponent(e,t){switch(e){case 0:this.x=t;break;case 1:this.y=t;break;case 2:this.z=t;break;case 3:this.w=t;break;default:throw new Error("THREE.Vector4: index is out of range: "+e)}return this}getComponent(e){switch(e){case 0:return this.x;case 1:return this.y;case 2:return this.z;case 3:return this.w;default:throw new Error("THREE.Vector4: index is out of range: "+e)}}clone(){return new this.constructor(this.x,this.y,this.z,this.w)}copy(e){return this.x=e.x,this.y=e.y,this.z=e.z,this.w=e.w!==void 0?e.w:1,this}add(e){return this.x+=e.x,this.y+=e.y,this.z+=e.z,this.w+=e.w,this}addScalar(e){return this.x+=e,this.y+=e,this.z+=e,this.w+=e,this}addVectors(e,t){return this.x=e.x+t.x,this.y=e.y+t.y,this.z=e.z+t.z,this.w=e.w+t.w,this}addScaledVector(e,t){return this.x+=e.x*t,this.y+=e.y*t,this.z+=e.z*t,this.w+=e.w*t,this}sub(e){return this.x-=e.x,this.y-=e.y,this.z-=e.z,this.w-=e.w,this}subScalar(e){return this.x-=e,this.y-=e,this.z-=e,this.w-=e,this}subVectors(e,t){return this.x=e.x-t.x,this.y=e.y-t.y,this.z=e.z-t.z,this.w=e.w-t.w,this}multiply(e){return this.x*=e.x,this.y*=e.y,this.z*=e.z,this.w*=e.w,this}multiplyScalar(e){return this.x*=e,this.y*=e,this.z*=e,this.w*=e,this}applyMatrix4(e){const t=this.x,i=this.y,r=this.z,s=this.w,a=e.elements;return this.x=a[0]*t+a[4]*i+a[8]*r+a[12]*s,this.y=a[1]*t+a[5]*i+a[9]*r+a[13]*s,this.z=a[2]*t+a[6]*i+a[10]*r+a[14]*s,this.w=a[3]*t+a[7]*i+a[11]*r+a[15]*s,this}divide(e){return this.x/=e.x,this.y/=e.y,this.z/=e.z,this.w/=e.w,this}divideScalar(e){return this.multiplyScalar(1/e)}setAxisAngleFromQuaternion(e){const t=It(e.w,-1,1);this.w=2*Math.acos(t);const i=Math.sqrt(1-t*t);return i<1e-4?(this.x=1,this.y=0,this.z=0):(this.x=e.x/i,this.y=e.y/i,this.z=e.z/i),this}setAxisAngleFromRotationMatrix(e){let t,i,r,s;const l=e.elements,u=l[0],f=l[4],d=l[8],h=l[1],p=l[5],g=l[9],x=l[2],m=l[6],_=l[10];if(Math.abs(f-h)<.01&&Math.abs(d-x)<.01&&Math.abs(g-m)<.01){if(Math.abs(f+h)<.1&&Math.abs(d+x)<.1&&Math.abs(g+m)<.1&&Math.abs(u+p+_-3)<.1)return this.set(1,0,0,0),this;t=Math.PI;const T=(u+1)/2,S=(p+1)/2,R=(_+1)/2,E=(f+h)/4,v=(d+x)/4,y=(g+m)/4;return T>S&&T>R?T<.01?(i=0,r=.707106781,s=.707106781):(i=Math.sqrt(T),r=E/i,s=v/i):S>R?S<.01?(i=.707106781,r=0,s=.707106781):(r=Math.sqrt(S),i=E/r,s=y/r):R<.01?(i=.707106781,r=.707106781,s=0):(s=Math.sqrt(R),i=v/s,r=y/s),this.set(i,r,s,t),this}let M=Math.sqrt((m-g)*(m-g)+(d-x)*(d-x)+(h-f)*(h-f));return Math.abs(M)<.001&&(M=1),this.x=(m-g)/M,this.y=(d-x)/M,this.z=(h-f)/M,this.w=Math.acos((u+p+_-1)/2),this}setFromMatrixPosition(e){const t=e.elements;return this.x=t[12],this.y=t[13],this.z=t[14],this.w=t[15],this}min(e){return this.x=Math.min(this.x,e.x),this.y=Math.min(this.y,e.y),this.z=Math.min(this.z,e.z),this.w=Math.min(this.w,e.w),this}max(e){return this.x=Math.max(this.x,e.x),this.y=Math.max(this.y,e.y),this.z=Math.max(this.z,e.z),this.w=Math.max(this.w,e.w),this}clamp(e,t){return this.x=It(this.x,e.x,t.x),this.y=It(this.y,e.y,t.y),this.z=It(this.z,e.z,t.z),this.w=It(this.w,e.w,t.w),this}clampScalar(e,t){return this.x=It(this.x,e,t),this.y=It(this.y,e,t),this.z=It(this.z,e,t),this.w=It(this.w,e,t),this}clampLength(e,t){const i=this.length();return this.divideScalar(i||1).multiplyScalar(It(i,e,t))}floor(){return this.x=Math.floor(this.x),this.y=Math.floor(this.y),this.z=Math.floor(this.z),this.w=Math.floor(this.w),this}ceil(){return this.x=Math.ceil(this.x),this.y=Math.ceil(this.y),this.z=Math.ceil(this.z),this.w=Math.ceil(this.w),this}round(){return this.x=Math.round(this.x),this.y=Math.round(this.y),this.z=Math.round(this.z),this.w=Math.round(this.w),this}roundToZero(){return this.x=Math.trunc(this.x),this.y=Math.trunc(this.y),this.z=Math.trunc(this.z),this.w=Math.trunc(this.w),this}negate(){return this.x=-this.x,this.y=-this.y,this.z=-this.z,this.w=-this.w,this}dot(e){return this.x*e.x+this.y*e.y+this.z*e.z+this.w*e.w}lengthSq(){return this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w}length(){return Math.sqrt(this.x*this.x+this.y*this.y+this.z*this.z+this.w*this.w)}manhattanLength(){return Math.abs(this.x)+Math.abs(this.y)+Math.abs(this.z)+Math.abs(this.w)}normalize(){return this.divideScalar(this.length()||1)}setLength(e){return this.normalize().multiplyScalar(e)}lerp(e,t){return this.x+=(e.x-this.x)*t,this.y+=(e.y-this.y)*t,this.z+=(e.z-this.z)*t,this.w+=(e.w-this.w)*t,this}lerpVectors(e,t,i){return this.x=e.x+(t.x-e.x)*i,this.y=e.y+(t.y-e.y)*i,this.z=e.z+(t.z-e.z)*i,this.w=e.w+(t.w-e.w)*i,this}equals(e){return e.x===this.x&&e.y===this.y&&e.z===this.z&&e.w===this.w}fromArray(e,t=0){return this.x=e[t],this.y=e[t+1],this.z=e[t+2],this.w=e[t+3],this}toArray(e=[],t=0){return e[t]=this.x,e[t+1]=this.y,e[t+2]=this.z,e[t+3]=this.w,e}fromBufferAttribute(e,t){return this.x=e.getX(t),this.y=e.getY(t),this.z=e.getZ(t),this.w=e.getW(t),this}random(){return this.x=Math.random(),this.y=Math.random(),this.z=Math.random(),this.w=Math.random(),this}*[Symbol.iterator](){yield this.x,yield this.y,yield this.z,yield this.w}}class AM extends na{constructor(e=1,t=1,i={}){super(),i=Object.assign({generateMipmaps:!1,internalFormat:null,minFilter:hi,depthBuffer:!0,stencilBuffer:!1,resolveColorBuffer:!0,resolveDepthBuffer:!0,resolveStencilBuffer:!0,storeMultisampledColorBuffer:!0,storeMultisampledDepthBuffer:!0,storeMultisampledStencilBuffer:!0,depthTexture:null,samples:0,count:1,depth:1,multiview:!1,useArrayDepthTexture:!1},i),this.isRenderTarget=!0,this.width=e,this.height=t,this.depth=i.depth,this.scissor=new cn(0,0,e,t),this.scissorTest=!1,this.viewport=new cn(0,0,e,t),this.textures=[];const r=i.count;for(let s=0;s<r;s++)this.textures[s]=new Xn({width:e,height:t,depth:i.depth}),this.textures[s].isRenderTargetTexture=!0,this.textures[s].renderTarget=this;this._setTextureOptions(i),this.depthBuffer=i.depthBuffer,this.stencilBuffer=i.stencilBuffer,this.resolveColorBuffer=i.resolveColorBuffer,this.resolveDepthBuffer=i.resolveDepthBuffer,this.resolveStencilBuffer=i.resolveStencilBuffer,this.storeMultisampledColorBuffer=i.storeMultisampledColorBuffer,this.storeMultisampledDepthBuffer=i.storeMultisampledDepthBuffer,this.storeMultisampledStencilBuffer=i.storeMultisampledStencilBuffer,this._depthTexture=null,this.depthTexture=i.depthTexture,this.samples=i.samples,this.multiview=i.multiview,this.useArrayDepthTexture=i.useArrayDepthTexture}_setTextureOptions(e={}){const t={minFilter:hi,generateMipmaps:!1,flipY:!1,internalFormat:null};e.mapping!==void 0&&(t.mapping=e.mapping),e.wrapS!==void 0&&(t.wrapS=e.wrapS),e.wrapT!==void 0&&(t.wrapT=e.wrapT),e.wrapR!==void 0&&(t.wrapR=e.wrapR),e.magFilter!==void 0&&(t.magFilter=e.magFilter),e.minFilter!==void 0&&(t.minFilter=e.minFilter),e.format!==void 0&&(t.format=e.format),e.type!==void 0&&(t.type=e.type),e.anisotropy!==void 0&&(t.anisotropy=e.anisotropy),e.colorSpace!==void 0&&(t.colorSpace=e.colorSpace),e.flipY!==void 0&&(t.flipY=e.flipY),e.generateMipmaps!==void 0&&(t.generateMipmaps=e.generateMipmaps),e.mipmapsAutoUpdate!==void 0&&(t.mipmapsAutoUpdate=e.mipmapsAutoUpdate),e.internalFormat!==void 0&&(t.internalFormat=e.internalFormat);for(let i=0;i<this.textures.length;i++)this.textures[i].setValues(t)}get texture(){return this.textures[0]}set texture(e){this.textures[0]=e}set depthTexture(e){this._depthTexture!==null&&this._depthTexture.renderTarget===this&&(this._depthTexture.renderTarget=null),e!==null&&e.renderTarget===null&&(e.renderTarget=this),this._depthTexture=e}get depthTexture(){return this._depthTexture}setSize(e,t,i=1){if(this.width!==e||this.height!==t||this.depth!==i){this.width=e,this.height=t,this.depth=i;for(let s=0,a=this.textures.length;s<a;s++){const o=this.textures[s],l=o.images?o.images[0]:o.image;l.width=e,l.height=t,l.depth=i,o.isData3DTexture!==!0&&(o.isArrayTexture=l.depth>1)}const r=this._depthTexture;this.textures.length===0&&r!==null&&r.renderTarget===this&&(r.image.width=e,r.image.height=t,r.image.depth=i),this.dispose()}this.viewport.set(0,0,e,t),this.scissor.set(0,0,e,t)}clone(){return new this.constructor().copy(this)}copy(e){this.width=e.width,this.height=e.height,this.depth=e.depth,this.scissor.copy(e.scissor),this.scissorTest=e.scissorTest,this.viewport.copy(e.viewport),this.textures.length=0;for(let t=0,i=e.textures.length;t<i;t++){this.textures[t]=e.textures[t].clone(),this.textures[t].isRenderTargetTexture=!0,this.textures[t].renderTarget=this;const r=Object.assign({},e.textures[t].image);this.textures[t].source=new zd(r)}if(this.depthBuffer=e.depthBuffer,this.stencilBuffer=e.stencilBuffer,this.resolveColorBuffer=e.resolveColorBuffer,this.resolveDepthBuffer=e.resolveDepthBuffer,this.resolveStencilBuffer=e.resolveStencilBuffer,this.storeMultisampledColorBuffer=e.storeMultisampledColorBuffer,this.storeMultisampledDepthBuffer=e.storeMultisampledDepthBuffer,this.storeMultisampledStencilBuffer=e.storeMultisampledStencilBuffer,e.depthTexture!==null)if(e.depthTexture.renderTarget===e){const t=e.depthTexture.clone();t.renderTarget=null,this.depthTexture=t}else this.depthTexture=e.depthTexture;else this.depthTexture=null;return this.samples=e.samples,this.multiview=e.multiview,this.useArrayDepthTexture=e.useArrayDepthTexture,this}dispose(){this.dispatchEvent({type:"dispose"})}}class pr extends AM{constructor(e=1,t=1,i={}){super(e,t,i),this.isWebGLRenderTarget=!0}}class Kv extends Xn{constructor(e=null,t=1,i=1,r=1){super(null),this.isDataArrayTexture=!0,this.image={data:e,width:t,height:i,depth:r},this.magFilter=hn,this.minFilter=hn,this.wrapR=Ir,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1,this.layerUpdates=new Set}copy(e){return super.copy(e),this.wrapR=e.wrapR,this}addLayerUpdate(e){this.layerUpdates.add(e)}clearLayerUpdates(){this.layerUpdates.clear()}}class RM extends Xn{constructor(e=null,t=1,i=1,r=1){super(null),this.isData3DTexture=!0,this.image={data:e,width:t,height:i,depth:r},this.magFilter=hn,this.minFilter=hn,this.wrapR=Ir,this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}copy(e){return super.copy(e),this.wrapR=e.wrapR,this}}class Yt{static{this.prototype.isMatrix4=!0}constructor(e,t,i,r,s,a,o,l,u,f,d,h,p,g,x,m){this.elements=[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1],e!==void 0&&this.set(e,t,i,r,s,a,o,l,u,f,d,h,p,g,x,m)}set(e,t,i,r,s,a,o,l,u,f,d,h,p,g,x,m){const _=this.elements;return _[0]=e,_[4]=t,_[8]=i,_[12]=r,_[1]=s,_[5]=a,_[9]=o,_[13]=l,_[2]=u,_[6]=f,_[10]=d,_[14]=h,_[3]=p,_[7]=g,_[11]=x,_[15]=m,this}identity(){return this.set(1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1),this}clone(){return new Yt().fromArray(this.elements)}copy(e){const t=this.elements,i=e.elements;return t[0]=i[0],t[1]=i[1],t[2]=i[2],t[3]=i[3],t[4]=i[4],t[5]=i[5],t[6]=i[6],t[7]=i[7],t[8]=i[8],t[9]=i[9],t[10]=i[10],t[11]=i[11],t[12]=i[12],t[13]=i[13],t[14]=i[14],t[15]=i[15],this}copyPosition(e){const t=this.elements,i=e.elements;return t[12]=i[12],t[13]=i[13],t[14]=i[14],this}setFromMatrix3(e){const t=e.elements;return this.set(t[0],t[3],t[6],0,t[1],t[4],t[7],0,t[2],t[5],t[8],0,0,0,0,1),this}extractBasis(e,t,i){return this.determinantAffine()===0?(e.set(1,0,0),t.set(0,1,0),i.set(0,0,1),this):(e.setFromMatrixColumn(this,0),t.setFromMatrixColumn(this,1),i.setFromMatrixColumn(this,2),this)}makeBasis(e,t,i){return this.set(e.x,t.x,i.x,0,e.y,t.y,i.y,0,e.z,t.z,i.z,0,0,0,0,1),this}extractRotation(e){if(e.determinantAffine()===0)return this.identity();const t=this.elements,i=e.elements,r=1/sa.setFromMatrixColumn(e,0).length(),s=1/sa.setFromMatrixColumn(e,1).length(),a=1/sa.setFromMatrixColumn(e,2).length();return t[0]=i[0]*r,t[1]=i[1]*r,t[2]=i[2]*r,t[3]=0,t[4]=i[4]*s,t[5]=i[5]*s,t[6]=i[6]*s,t[7]=0,t[8]=i[8]*a,t[9]=i[9]*a,t[10]=i[10]*a,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromEuler(e){const t=this.elements,i=e.x,r=e.y,s=e.z,a=Math.cos(i),o=Math.sin(i),l=Math.cos(r),u=Math.sin(r),f=Math.cos(s),d=Math.sin(s);if(e.order==="XYZ"){const h=a*f,p=a*d,g=o*f,x=o*d;t[0]=l*f,t[4]=-l*d,t[8]=u,t[1]=p+g*u,t[5]=h-x*u,t[9]=-o*l,t[2]=x-h*u,t[6]=g+p*u,t[10]=a*l}else if(e.order==="YXZ"){const h=l*f,p=l*d,g=u*f,x=u*d;t[0]=h+x*o,t[4]=g*o-p,t[8]=a*u,t[1]=a*d,t[5]=a*f,t[9]=-o,t[2]=p*o-g,t[6]=x+h*o,t[10]=a*l}else if(e.order==="ZXY"){const h=l*f,p=l*d,g=u*f,x=u*d;t[0]=h-x*o,t[4]=-a*d,t[8]=g+p*o,t[1]=p+g*o,t[5]=a*f,t[9]=x-h*o,t[2]=-a*u,t[6]=o,t[10]=a*l}else if(e.order==="ZYX"){const h=a*f,p=a*d,g=o*f,x=o*d;t[0]=l*f,t[4]=g*u-p,t[8]=h*u+x,t[1]=l*d,t[5]=x*u+h,t[9]=p*u-g,t[2]=-u,t[6]=o*l,t[10]=a*l}else if(e.order==="YZX"){const h=a*l,p=a*u,g=o*l,x=o*u;t[0]=l*f,t[4]=x-h*d,t[8]=g*d+p,t[1]=d,t[5]=a*f,t[9]=-o*f,t[2]=-u*f,t[6]=p*d+g,t[10]=h-x*d}else if(e.order==="XZY"){const h=a*l,p=a*u,g=o*l,x=o*u;t[0]=l*f,t[4]=-d,t[8]=u*f,t[1]=h*d+x,t[5]=a*f,t[9]=p*d-g,t[2]=g*d-p,t[6]=o*f,t[10]=x*d+h}return t[3]=0,t[7]=0,t[11]=0,t[12]=0,t[13]=0,t[14]=0,t[15]=1,this}makeRotationFromQuaternion(e){return this.compose(CM,e,PM)}lookAt(e,t,i){const r=this.elements;return _i.subVectors(e,t),_i.lengthSq()===0&&(_i.z=1),_i.normalize(),$r.crossVectors(i,_i),$r.lengthSq()===0&&(Math.abs(i.z)===1?_i.x+=1e-4:_i.z+=1e-4,_i.normalize(),$r.crossVectors(i,_i)),$r.normalize(),cl.crossVectors(_i,$r),r[0]=$r.x,r[4]=cl.x,r[8]=_i.x,r[1]=$r.y,r[5]=cl.y,r[9]=_i.y,r[2]=$r.z,r[6]=cl.z,r[10]=_i.z,this}multiply(e){return this.multiplyMatrices(this,e)}premultiply(e){return this.multiplyMatrices(e,this)}multiplyMatrices(e,t){const i=e.elements,r=t.elements,s=this.elements,a=i[0],o=i[4],l=i[8],u=i[12],f=i[1],d=i[5],h=i[9],p=i[13],g=i[2],x=i[6],m=i[10],_=i[14],M=i[3],T=i[7],S=i[11],R=i[15],E=r[0],v=r[4],y=r[8],C=r[12],w=r[1],A=r[5],U=r[9],P=r[13],N=r[2],k=r[6],W=r[10],B=r[14],ne=r[3],K=r[7],j=r[11],de=r[15];return s[0]=a*E+o*w+l*N+u*ne,s[4]=a*v+o*A+l*k+u*K,s[8]=a*y+o*U+l*W+u*j,s[12]=a*C+o*P+l*B+u*de,s[1]=f*E+d*w+h*N+p*ne,s[5]=f*v+d*A+h*k+p*K,s[9]=f*y+d*U+h*W+p*j,s[13]=f*C+d*P+h*B+p*de,s[2]=g*E+x*w+m*N+_*ne,s[6]=g*v+x*A+m*k+_*K,s[10]=g*y+x*U+m*W+_*j,s[14]=g*C+x*P+m*B+_*de,s[3]=M*E+T*w+S*N+R*ne,s[7]=M*v+T*A+S*k+R*K,s[11]=M*y+T*U+S*W+R*j,s[15]=M*C+T*P+S*B+R*de,this}multiplyScalar(e){const t=this.elements;return t[0]*=e,t[4]*=e,t[8]*=e,t[12]*=e,t[1]*=e,t[5]*=e,t[9]*=e,t[13]*=e,t[2]*=e,t[6]*=e,t[10]*=e,t[14]*=e,t[3]*=e,t[7]*=e,t[11]*=e,t[15]*=e,this}determinant(){const e=this.elements,t=e[0],i=e[4],r=e[8],s=e[12],a=e[1],o=e[5],l=e[9],u=e[13],f=e[2],d=e[6],h=e[10],p=e[14],g=e[3],x=e[7],m=e[11],_=e[15],M=l*p-u*h,T=o*p-u*d,S=o*h-l*d,R=a*p-u*f,E=a*h-l*f,v=a*d-o*f;return t*(x*M-m*T+_*S)-i*(g*M-m*R+_*E)+r*(g*T-x*R+_*v)-s*(g*S-x*E+m*v)}determinantAffine(){const e=this.elements,t=e[0],i=e[4],r=e[8],s=e[1],a=e[5],o=e[9],l=e[2],u=e[6],f=e[10];return t*(a*f-o*u)-i*(s*f-o*l)+r*(s*u-a*l)}transpose(){const e=this.elements;let t;return t=e[1],e[1]=e[4],e[4]=t,t=e[2],e[2]=e[8],e[8]=t,t=e[6],e[6]=e[9],e[9]=t,t=e[3],e[3]=e[12],e[12]=t,t=e[7],e[7]=e[13],e[13]=t,t=e[11],e[11]=e[14],e[14]=t,this}setPosition(e,t,i){const r=this.elements;return e.isVector3?(r[12]=e.x,r[13]=e.y,r[14]=e.z):(r[12]=e,r[13]=t,r[14]=i),this}invert(){const e=this.elements,t=e[0],i=e[1],r=e[2],s=e[3],a=e[4],o=e[5],l=e[6],u=e[7],f=e[8],d=e[9],h=e[10],p=e[11],g=e[12],x=e[13],m=e[14],_=e[15],M=t*o-i*a,T=t*l-r*a,S=t*u-s*a,R=i*l-r*o,E=i*u-s*o,v=r*u-s*l,y=f*x-d*g,C=f*m-h*g,w=f*_-p*g,A=d*m-h*x,U=d*_-p*x,P=h*_-p*m,N=M*P-T*U+S*A+R*w-E*C+v*y;if(N===0)return this.set(0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0);const k=1/N;return e[0]=(o*P-l*U+u*A)*k,e[1]=(r*U-i*P-s*A)*k,e[2]=(x*v-m*E+_*R)*k,e[3]=(h*E-d*v-p*R)*k,e[4]=(l*w-a*P-u*C)*k,e[5]=(t*P-r*w+s*C)*k,e[6]=(m*S-g*v-_*T)*k,e[7]=(f*v-h*S+p*T)*k,e[8]=(a*U-o*w+u*y)*k,e[9]=(i*w-t*U-s*y)*k,e[10]=(g*E-x*S+_*M)*k,e[11]=(d*S-f*E-p*M)*k,e[12]=(o*C-a*A-l*y)*k,e[13]=(t*A-i*C+r*y)*k,e[14]=(x*T-g*R-m*M)*k,e[15]=(f*R-d*T+h*M)*k,this}scale(e){const t=this.elements,i=e.x,r=e.y,s=e.z;return t[0]*=i,t[4]*=r,t[8]*=s,t[1]*=i,t[5]*=r,t[9]*=s,t[2]*=i,t[6]*=r,t[10]*=s,t[3]*=i,t[7]*=r,t[11]*=s,this}getMaxScaleOnAxis(){const e=this.elements,t=e[0]*e[0]+e[1]*e[1]+e[2]*e[2],i=e[4]*e[4]+e[5]*e[5]+e[6]*e[6],r=e[8]*e[8]+e[9]*e[9]+e[10]*e[10];return Math.sqrt(Math.max(t,i,r))}makeTranslation(e,t,i){return e.isVector3?this.set(1,0,0,e.x,0,1,0,e.y,0,0,1,e.z,0,0,0,1):this.set(1,0,0,e,0,1,0,t,0,0,1,i,0,0,0,1),this}makeRotationX(e){const t=Math.cos(e),i=Math.sin(e);return this.set(1,0,0,0,0,t,-i,0,0,i,t,0,0,0,0,1),this}makeRotationY(e){const t=Math.cos(e),i=Math.sin(e);return this.set(t,0,i,0,0,1,0,0,-i,0,t,0,0,0,0,1),this}makeRotationZ(e){const t=Math.cos(e),i=Math.sin(e);return this.set(t,-i,0,0,i,t,0,0,0,0,1,0,0,0,0,1),this}makeRotationAxis(e,t){const i=Math.cos(t),r=Math.sin(t),s=1-i,a=e.x,o=e.y,l=e.z,u=s*a,f=s*o;return this.set(u*a+i,u*o-r*l,u*l+r*o,0,u*o+r*l,f*o+i,f*l-r*a,0,u*l-r*o,f*l+r*a,s*l*l+i,0,0,0,0,1),this}makeScale(e,t,i){return this.set(e,0,0,0,0,t,0,0,0,0,i,0,0,0,0,1),this}makeShear(e,t,i,r,s,a){return this.set(1,i,s,0,e,1,a,0,t,r,1,0,0,0,0,1),this}compose(e,t,i){const r=this.elements,s=t._x,a=t._y,o=t._z,l=t._w,u=s+s,f=a+a,d=o+o,h=s*u,p=s*f,g=s*d,x=a*f,m=a*d,_=o*d,M=l*u,T=l*f,S=l*d,R=i.x,E=i.y,v=i.z;return r[0]=(1-(x+_))*R,r[1]=(p+S)*R,r[2]=(g-T)*R,r[3]=0,r[4]=(p-S)*E,r[5]=(1-(h+_))*E,r[6]=(m+M)*E,r[7]=0,r[8]=(g+T)*v,r[9]=(m-M)*v,r[10]=(1-(h+x))*v,r[11]=0,r[12]=e.x,r[13]=e.y,r[14]=e.z,r[15]=1,this}decompose(e,t,i){const r=this.elements;e.x=r[12],e.y=r[13],e.z=r[14];const s=this.determinantAffine();if(s===0)return i.set(1,1,1),t.identity(),this;let a=sa.set(r[0],r[1],r[2]).length();const o=sa.set(r[4],r[5],r[6]).length(),l=sa.set(r[8],r[9],r[10]).length();s<0&&(a=-a),Bi.copy(this);const u=1/a,f=1/o,d=1/l;return Bi.elements[0]*=u,Bi.elements[1]*=u,Bi.elements[2]*=u,Bi.elements[4]*=f,Bi.elements[5]*=f,Bi.elements[6]*=f,Bi.elements[8]*=d,Bi.elements[9]*=d,Bi.elements[10]*=d,t.setFromRotationMatrix(Bi),i.x=a,i.y=o,i.z=l,this}makePerspective(e,t,i,r,s,a,o=Ji,l=!1){const u=this.elements,f=2*s/(t-e),d=2*s/(i-r),h=(t+e)/(t-e),p=(i+r)/(i-r);let g,x;if(l)g=s/(a-s),x=a*s/(a-s);else if(o===Ji)g=-(a+s)/(a-s),x=-2*a*s/(a-s);else if(o===Go)g=-a/(a-s),x=-a*s/(a-s);else throw new Error("THREE.Matrix4.makePerspective(): Invalid coordinate system: "+o);return u[0]=f,u[4]=0,u[8]=h,u[12]=0,u[1]=0,u[5]=d,u[9]=p,u[13]=0,u[2]=0,u[6]=0,u[10]=g,u[14]=x,u[3]=0,u[7]=0,u[11]=-1,u[15]=0,this}makeOrthographic(e,t,i,r,s,a,o=Ji,l=!1){const u=this.elements,f=2/(t-e),d=2/(i-r),h=-(t+e)/(t-e),p=-(i+r)/(i-r);let g,x;if(l)g=1/(a-s),x=a/(a-s);else if(o===Ji)g=-2/(a-s),x=-(a+s)/(a-s);else if(o===Go)g=-1/(a-s),x=-s/(a-s);else throw new Error("THREE.Matrix4.makeOrthographic(): Invalid coordinate system: "+o);return u[0]=f,u[4]=0,u[8]=0,u[12]=h,u[1]=0,u[5]=d,u[9]=0,u[13]=p,u[2]=0,u[6]=0,u[10]=g,u[14]=x,u[3]=0,u[7]=0,u[11]=0,u[15]=1,this}equals(e){const t=this.elements,i=e.elements;for(let r=0;r<16;r++)if(t[r]!==i[r])return!1;return!0}fromArray(e,t=0){for(let i=0;i<16;i++)this.elements[i]=e[i+t];return this}toArray(e=[],t=0){const i=this.elements;return e[t]=i[0],e[t+1]=i[1],e[t+2]=i[2],e[t+3]=i[3],e[t+4]=i[4],e[t+5]=i[5],e[t+6]=i[6],e[t+7]=i[7],e[t+8]=i[8],e[t+9]=i[9],e[t+10]=i[10],e[t+11]=i[11],e[t+12]=i[12],e[t+13]=i[13],e[t+14]=i[14],e[t+15]=i[15],e}}const sa=new he,Bi=new Yt,CM=new he(0,0,0),PM=new he(1,1,1),$r=new he,cl=new he,_i=new he,zh=new Yt,Bh=new Ss;class Jr{constructor(e=0,t=0,i=0,r=Jr.DEFAULT_ORDER){this.isEuler=!0,this._x=e,this._y=t,this._z=i,this._order=r}get x(){return this._x}set x(e){this._x=e,this._onChangeCallback()}get y(){return this._y}set y(e){this._y=e,this._onChangeCallback()}get z(){return this._z}set z(e){this._z=e,this._onChangeCallback()}get order(){return this._order}set order(e){this._order=e,this._onChangeCallback()}set(e,t,i,r=this._order){return this._x=e,this._y=t,this._z=i,this._order=r,this._onChangeCallback(),this}clone(){return new this.constructor(this._x,this._y,this._z,this._order)}copy(e){return this._x=e._x,this._y=e._y,this._z=e._z,this._order=e._order,this._onChangeCallback(),this}setFromRotationMatrix(e,t=this._order,i=!0){const r=e.elements,s=r[0],a=r[4],o=r[8],l=r[1],u=r[5],f=r[9],d=r[2],h=r[6],p=r[10];switch(t){case"XYZ":this._y=Math.asin(It(o,-1,1)),Math.abs(o)<.9999999?(this._x=Math.atan2(-f,p),this._z=Math.atan2(-a,s)):(this._x=Math.atan2(h,u),this._z=0);break;case"YXZ":this._x=Math.asin(-It(f,-1,1)),Math.abs(f)<.9999999?(this._y=Math.atan2(o,p),this._z=Math.atan2(l,u)):(this._y=Math.atan2(-d,s),this._z=0);break;case"ZXY":this._x=Math.asin(It(h,-1,1)),Math.abs(h)<.9999999?(this._y=Math.atan2(-d,p),this._z=Math.atan2(-a,u)):(this._y=0,this._z=Math.atan2(l,s));break;case"ZYX":this._y=Math.asin(-It(d,-1,1)),Math.abs(d)<.9999999?(this._x=Math.atan2(h,p),this._z=Math.atan2(l,s)):(this._x=0,this._z=Math.atan2(-a,u));break;case"YZX":this._z=Math.asin(It(l,-1,1)),Math.abs(l)<.9999999?(this._x=Math.atan2(-f,u),this._y=Math.atan2(-d,s)):(this._x=0,this._y=Math.atan2(o,p));break;case"XZY":this._z=Math.asin(-It(a,-1,1)),Math.abs(a)<.9999999?(this._x=Math.atan2(h,u),this._y=Math.atan2(o,s)):(this._x=Math.atan2(-f,p),this._y=0);break;default:wt("Euler: .setFromRotationMatrix() encountered an unknown order: "+t)}return this._order=t,i===!0&&this._onChangeCallback(),this}setFromQuaternion(e,t,i){return zh.makeRotationFromQuaternion(e),this.setFromRotationMatrix(zh,t,i)}setFromVector3(e,t=this._order){return this.set(e.x,e.y,e.z,t)}reorder(e){return Bh.setFromEuler(this),this.setFromQuaternion(Bh,e)}equals(e){return e._x===this._x&&e._y===this._y&&e._z===this._z&&e._order===this._order}fromArray(e){return this._x=e[0],this._y=e[1],this._z=e[2],e[3]!==void 0&&(this._order=e[3]),this._onChangeCallback(),this}toArray(e=[],t=0){return e[t]=this._x,e[t+1]=this._y,e[t+2]=this._z,e[t+3]=this._order,e}_onChange(e){return this._onChangeCallback=e,this}_onChangeCallback(){}*[Symbol.iterator](){yield this._x,yield this._y,yield this._z,yield this._order}}Jr.DEFAULT_ORDER="XYZ";class Qv{constructor(){this.mask=1}set(e){this.mask=(1<<e|0)>>>0}enable(e){this.mask|=1<<e|0}enableAll(){this.mask=-1}toggle(e){this.mask^=1<<e|0}disable(e){this.mask&=~(1<<e|0)}disableAll(){this.mask=0}test(e){return(this.mask&e.mask)!==0}isEnabled(e){return(this.mask&(1<<e|0))!==0}}let LM=0;const Gh=new he,aa=new Ss,wr=new Yt,ul=new he,ro=new he,NM=new he,IM=new Ss,Hh=new he(1,0,0),Vh=new he(0,1,0),Wh=new he(0,0,1),Xh={type:"added"},DM={type:"removed"},oa={type:"childadded",child:null},lu={type:"childremoved",child:null};let cu=!0,uu=!0;class bn extends na{constructor(){super(),this.isObject3D=!0,Object.defineProperty(this,"id",{value:LM++}),this.uuid=ws(),this.name="",this.type="Object3D",this.parent=null,this.children=[],this.up=bn.DEFAULT_UP.clone();const e=new he,t=new Jr,i=new Ss,r=new he(1,1,1);function s(){i.setFromEuler(t,!1)}function a(){t.setFromQuaternion(i,void 0,!1)}t._onChange(s),i._onChange(a),Object.defineProperties(this,{position:{configurable:!0,enumerable:!0,value:e},rotation:{configurable:!0,enumerable:!0,value:t},quaternion:{configurable:!0,enumerable:!0,value:i},scale:{configurable:!0,enumerable:!0,value:r},modelViewMatrix:{value:new Yt},normalMatrix:{value:new Et}}),this.matrix=new Yt,this.matrixWorld=new Yt,this.matrixAutoUpdate=cu,this.matrixWorldAutoUpdate=uu,this.matrixWorldNeedsUpdate=!1,this.layers=new Qv,this.visible=!0,this.castShadow=!1,this.receiveShadow=!1,this.frustumCulled=!0,this.renderOrder=0,this.animations=[],this.customDepthMaterial=void 0,this.customDistanceMaterial=void 0,this.static=!1,this.userData={},this.pivot=null}onBeforeShadow(){}onAfterShadow(){}onBeforeRender(){}onAfterRender(){}applyMatrix4(e){this.matrixAutoUpdate&&this.updateMatrix(),this.matrix.premultiply(e),this.matrix.decompose(this.position,this.quaternion,this.scale),this.pivot!==null&&this.position.copy(this.pivot).applyMatrix4(this.matrix).sub(this.pivot)}applyQuaternion(e){return this.quaternion.premultiply(e),this}setRotationFromAxisAngle(e,t){this.quaternion.setFromAxisAngle(e,t)}setRotationFromEuler(e){this.quaternion.setFromEuler(e,!0)}setRotationFromMatrix(e){this.quaternion.setFromRotationMatrix(e)}setRotationFromQuaternion(e){this.quaternion.copy(e)}rotateOnAxis(e,t){return aa.setFromAxisAngle(e,t),this.quaternion.multiply(aa),this}rotateOnWorldAxis(e,t){return aa.setFromAxisAngle(e,t),this.quaternion.premultiply(aa),this}rotateX(e){return this.rotateOnAxis(Hh,e)}rotateY(e){return this.rotateOnAxis(Vh,e)}rotateZ(e){return this.rotateOnAxis(Wh,e)}translateOnAxis(e,t){return Gh.copy(e).applyQuaternion(this.quaternion),this.position.add(Gh.multiplyScalar(t)),this}translateX(e){return this.translateOnAxis(Hh,e)}translateY(e){return this.translateOnAxis(Vh,e)}translateZ(e){return this.translateOnAxis(Wh,e)}localToWorld(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(this.matrixWorld)}worldToLocal(e){return this.updateWorldMatrix(!0,!1),e.applyMatrix4(wr.copy(this.matrixWorld).invert())}lookAt(e,t,i){e.isVector3?ul.copy(e):ul.set(e,t,i);const r=this.parent;this.updateWorldMatrix(!0,!1),ro.setFromMatrixPosition(this.matrixWorld),this.isCamera||this.isLight?wr.lookAt(ro,ul,this.up):wr.lookAt(ul,ro,this.up),this.quaternion.setFromRotationMatrix(wr),r&&(wr.extractRotation(r.matrixWorld),aa.setFromRotationMatrix(wr),this.quaternion.premultiply(aa.invert()))}add(e){if(arguments.length>1){for(let t=0;t<arguments.length;t++)this.add(arguments[t]);return this}return e===this?(zt("Object3D.add: object can't be added as a child of itself.",e),this):(e&&e.isObject3D?(e.removeFromParent(),e.parent=this,this.children.push(e),e.dispatchEvent(Xh),oa.child=e,this.dispatchEvent(oa),oa.child=null):zt("Object3D.add: object not an instance of THREE.Object3D.",e),this)}remove(e){if(arguments.length>1){for(let i=0;i<arguments.length;i++)this.remove(arguments[i]);return this}const t=this.children.indexOf(e);return t!==-1&&(e.parent=null,this.children.splice(t,1),e.dispatchEvent(DM),lu.child=e,this.dispatchEvent(lu),lu.child=null),this}removeFromParent(){const e=this.parent;return e!==null&&e.remove(this),this}clear(){return this.remove(...this.children)}attach(e){return this.updateWorldMatrix(!0,!1),wr.copy(this.matrixWorld).invert(),e.parent!==null&&(e.parent.updateWorldMatrix(!0,!1),wr.multiply(e.parent.matrixWorld)),e.applyMatrix4(wr),e.removeFromParent(),e.parent=this,this.children.push(e),e.updateWorldMatrix(!1,!0),e.dispatchEvent(Xh),oa.child=e,this.dispatchEvent(oa),oa.child=null,this}getObjectById(e){return this.getObjectByProperty("id",e)}getObjectByName(e){return this.getObjectByProperty("name",e)}getObjectByProperty(e,t){if(this[e]===t)return this;for(let i=0,r=this.children.length;i<r;i++){const a=this.children[i].getObjectByProperty(e,t);if(a!==void 0)return a}}getObjectsByProperty(e,t,i=[]){this[e]===t&&i.push(this);const r=this.children;for(let s=0,a=r.length;s<a;s++)r[s].getObjectsByProperty(e,t,i);return i}getWorldPosition(e){return this.updateWorldMatrix(!0,!1),e.setFromMatrixPosition(this.matrixWorld)}getWorldQuaternion(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(ro,e,NM),e}getWorldScale(e){return this.updateWorldMatrix(!0,!1),this.matrixWorld.decompose(ro,IM,e),e}getWorldDirection(e){this.updateWorldMatrix(!0,!1);const t=this.matrixWorld.elements;return e.set(t[8],t[9],t[10]).normalize()}raycast(){}intersectsFrustum(){return!0}traverse(e){e(this);const t=this.children;for(let i=0,r=t.length;i<r;i++)t[i].traverse(e)}traverseVisible(e){if(this.visible===!1)return;e(this);const t=this.children;for(let i=0,r=t.length;i<r;i++)t[i].traverseVisible(e)}traverseAncestors(e){const t=this.parent;t!==null&&(e(t),t.traverseAncestors(e))}updateMatrix(){this.matrix.compose(this.position,this.quaternion,this.scale);const e=this.pivot;if(e!==null){const t=e.x,i=e.y,r=e.z,s=this.matrix.elements;s[12]+=t-s[0]*t-s[4]*i-s[8]*r,s[13]+=i-s[1]*t-s[5]*i-s[9]*r,s[14]+=r-s[2]*t-s[6]*i-s[10]*r}this.matrixWorldNeedsUpdate=!0}updateMatrixWorld(e){this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||e)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,e=!0);const t=this.children;for(let i=0,r=t.length;i<r;i++)t[i].updateMatrixWorld(e)}updateWorldMatrix(e,t,i=!1){const r=this.parent;if(e===!0&&r!==null&&r.updateWorldMatrix(!0,!1)===!0&&(i=!0),this.matrixAutoUpdate&&this.updateMatrix(),(this.matrixWorldNeedsUpdate||i)&&(this.matrixWorldAutoUpdate===!0&&(this.parent===null?this.matrixWorld.copy(this.matrix):this.matrixWorld.multiplyMatrices(this.parent.matrixWorld,this.matrix)),this.matrixWorldNeedsUpdate=!1,i=!0),t===!0){const s=this.children;for(let a=0,o=s.length;a<o;a++)s[a].updateWorldMatrix(!1,!0,i)}return i}toJSON(e){const t=e===void 0||typeof e=="string",i={};t&&(e={geometries:{},materials:{},textures:{},images:{},shapes:{},skeletons:{},animations:{},nodes:{}},i.metadata={version:4.7,type:"Object",generator:"Object3D.toJSON"});const r={};r.uuid=this.uuid,r.type=this.type,r.name=this.name,r.castShadow=this.castShadow,r.receiveShadow=this.receiveShadow,r.visible=this.visible,r.frustumCulled=this.frustumCulled,r.renderOrder=this.renderOrder,r.static=this.static,r.matrixAutoUpdate=this.matrixAutoUpdate,r.matrixWorldAutoUpdate=this.matrixWorldAutoUpdate,Object.keys(this.userData).length>0&&(r.userData=this.userData),r.layers=this.layers.mask,r.matrix=this.matrix.toArray(),r.up=this.up.toArray(),this.pivot!==null&&(r.pivot=this.pivot.toArray()),this.morphTargetDictionary!==void 0&&(r.morphTargetDictionary=Object.assign({},this.morphTargetDictionary)),this.morphTargetInfluences!==void 0&&(r.morphTargetInfluences=this.morphTargetInfluences.slice()),this.isMesh&&(r.count=this.count),this.isInstancedMesh&&(r.type="InstancedMesh",r.instanceMatrix=this.instanceMatrix.toJSON(),this.instanceColor!==null&&(r.instanceColor=this.instanceColor.toJSON()),this.morphTexture!==null&&(r.morphTexture=this.morphTexture.toJSON(e))),this.isBatchedMesh&&(r.type="BatchedMesh",r.perObjectFrustumCulled=this.perObjectFrustumCulled,r.sortObjects=this.sortObjects,r.drawRanges=this._drawRanges,r.reservedRanges=this._reservedRanges,r.geometryInfo=this._geometryInfo.map(o=>({...o,boundingBox:o.boundingBox?o.boundingBox.toJSON():void 0,boundingSphere:o.boundingSphere?o.boundingSphere.toJSON():void 0})),r.instanceInfo=this._instanceInfo.map(o=>({...o})),r.availableInstanceIds=this._availableInstanceIds.slice(),r.availableGeometryIds=this._availableGeometryIds.slice(),r.nextIndexStart=this._nextIndexStart,r.nextVertexStart=this._nextVertexStart,r.geometryCount=this._geometryCount,r.maxInstanceCount=this._maxInstanceCount,r.maxVertexCount=this._maxVertexCount,r.maxIndexCount=this._maxIndexCount,r.geometryInitialized=this._geometryInitialized,r.matricesTexture=this._matricesTexture.toJSON(e),r.indirectTexture=this._indirectTexture.toJSON(e),this._colorsTexture!==null&&(r.colorsTexture=this._colorsTexture.toJSON(e)),this.boundingSphere!==null&&(r.boundingSphere=this.boundingSphere.toJSON()),this.boundingBox!==null&&(r.boundingBox=this.boundingBox.toJSON()));function s(o,l){return o[l.uuid]===void 0&&(o[l.uuid]=l.toJSON(e)),l.uuid}if(this.isScene)this.background&&(this.background.isColor?r.background=this.background.toJSON():this.background.isTexture&&(r.background=this.background.toJSON(e).uuid)),this.environment&&this.environment.isTexture&&this.environment.isRenderTargetTexture!==!0&&(r.environment=this.environment.toJSON(e).uuid);else if(this.isMesh||this.isLine||this.isPoints){r.geometry=s(e.geometries,this.geometry);const o=this.geometry.parameters;if(o!==void 0&&o.shapes!==void 0){const l=o.shapes;if(Array.isArray(l))for(let u=0,f=l.length;u<f;u++){const d=l[u];s(e.shapes,d)}else s(e.shapes,l)}}if(this.isSkinnedMesh&&(r.bindMode=this.bindMode,r.bindMatrix=this.bindMatrix.toArray(),this.skeleton!==void 0&&(s(e.skeletons,this.skeleton),r.skeleton=this.skeleton.uuid)),this.material!==void 0)if(Array.isArray(this.material)){const o=[];for(let l=0,u=this.material.length;l<u;l++)o.push(s(e.materials,this.material[l]));r.material=o}else r.material=s(e.materials,this.material);if(this.children.length>0){r.children=[];for(let o=0;o<this.children.length;o++)r.children.push(this.children[o].toJSON(e).object)}if(this.animations.length>0){r.animations=[];for(let o=0;o<this.animations.length;o++){const l=this.animations[o];r.animations.push(s(e.animations,l))}}if(t){const o=a(e.geometries),l=a(e.materials),u=a(e.textures),f=a(e.images),d=a(e.shapes),h=a(e.skeletons),p=a(e.animations),g=a(e.nodes);o.length>0&&(i.geometries=o),l.length>0&&(i.materials=l),u.length>0&&(i.textures=u),f.length>0&&(i.images=f),d.length>0&&(i.shapes=d),h.length>0&&(i.skeletons=h),p.length>0&&(i.animations=p),g.length>0&&(i.nodes=g)}return i.object=r,i;function a(o){const l=[];for(const u in o){const f=o[u];delete f.metadata,l.push(f)}return l}}clone(e){return new this.constructor().copy(this,e)}copy(e,t=!0){if(this.name=e.name,this.up.copy(e.up),this.position.copy(e.position),this.rotation.order=e.rotation.order,this.quaternion.copy(e.quaternion),this.scale.copy(e.scale),this.pivot=e.pivot!==null?e.pivot.clone():null,this.matrix.copy(e.matrix),this.matrixWorld.copy(e.matrixWorld),this.matrixAutoUpdate=e.matrixAutoUpdate,this.matrixWorldAutoUpdate=e.matrixWorldAutoUpdate,this.matrixWorldNeedsUpdate=e.matrixWorldNeedsUpdate,this.layers.mask=e.layers.mask,this.visible=e.visible,this.castShadow=e.castShadow,this.receiveShadow=e.receiveShadow,this.frustumCulled=e.frustumCulled,this.renderOrder=e.renderOrder,this.static=e.static,this.animations=e.animations.slice(),this.userData=JSON.parse(JSON.stringify(e.userData)),t===!0)for(let i=0;i<e.children.length;i++){const r=e.children[i];this.add(r.clone())}return this}dispose(){this.dispatchEvent({type:"dispose"})}static get DEFAULT_MATRIX_AUTO_UPDATE(){return Dr('Object3D: "DEFAULT_MATRIX_AUTO_UPDATE" has been deprecated. Set "matrixAutoUpdate" per object instead.'),cu}static set DEFAULT_MATRIX_AUTO_UPDATE(e){Dr('Object3D: "DEFAULT_MATRIX_AUTO_UPDATE" has been deprecated. Set "matrixAutoUpdate" per object instead.'),cu=e}static get DEFAULT_MATRIX_WORLD_AUTO_UPDATE(){return Dr('Object3D: "DEFAULT_MATRIX_WORLD_AUTO_UPDATE" has been deprecated. Set "matrixWorldAutoUpdate" per object instead.'),uu}static set DEFAULT_MATRIX_WORLD_AUTO_UPDATE(e){Dr('Object3D: "DEFAULT_MATRIX_WORLD_AUTO_UPDATE" has been deprecated. Set "matrixWorldAutoUpdate" per object instead.'),uu=e}}bn.DEFAULT_UP=new he(0,1,0);class yo extends bn{constructor(){super(),this.isGroup=!0,this.type="Group"}}const UM={type:"move"};class fu{constructor(){this._targetRay=null,this._grip=null,this._hand=null}getHandSpace(){return this._hand===null&&(this._hand=new yo,this._hand.matrixAutoUpdate=!1,this._hand.visible=!1,this._hand.joints={},this._hand.inputState={pinching:!1}),this._hand}getTargetRaySpace(){return this._targetRay===null&&(this._targetRay=new yo,this._targetRay.matrixAutoUpdate=!1,this._targetRay.visible=!1,this._targetRay.hasLinearVelocity=!1,this._targetRay.linearVelocity=new he,this._targetRay.hasAngularVelocity=!1,this._targetRay.angularVelocity=new he),this._targetRay}getGripSpace(){return this._grip===null&&(this._grip=new yo,this._grip.matrixAutoUpdate=!1,this._grip.visible=!1,this._grip.hasLinearVelocity=!1,this._grip.linearVelocity=new he,this._grip.hasAngularVelocity=!1,this._grip.angularVelocity=new he,this._grip.eventsEnabled=!1),this._grip}dispatchEvent(e){return this._targetRay!==null&&this._targetRay.dispatchEvent(e),this._grip!==null&&this._grip.dispatchEvent(e),this._hand!==null&&this._hand.dispatchEvent(e),this}connect(e){if(e&&e.hand){const t=this._hand;if(t)for(const i of e.hand.values())this._getHandJoint(t,i)}return this.dispatchEvent({type:"connected",data:e}),this}disconnect(e){return this.dispatchEvent({type:"disconnected",data:e}),this._targetRay!==null&&(this._targetRay.visible=!1),this._grip!==null&&(this._grip.visible=!1),this._hand!==null&&(this._hand.visible=!1),this}update(e,t,i){let r=null,s=null,a=null;const o=this._targetRay,l=this._grip,u=this._hand;if(e&&t.session.visibilityState!=="visible-blurred"){if(u&&e.hand){a=!0;for(const x of e.hand.values()){const m=t.getJointPose(x,i),_=this._getHandJoint(u,x);m!==null&&(_.matrix.fromArray(m.transform.matrix),_.matrix.decompose(_.position,_.quaternion,_.scale),_.matrixWorldNeedsUpdate=!0,_.jointRadius=m.radius),_.visible=m!==null}const f=u.joints["index-finger-tip"],d=u.joints["thumb-tip"],h=f.position.distanceTo(d.position),p=.02,g=.005;u.inputState.pinching&&h>p+g?(u.inputState.pinching=!1,this.dispatchEvent({type:"pinchend",handedness:e.handedness,target:this})):!u.inputState.pinching&&h<=p-g&&(u.inputState.pinching=!0,this.dispatchEvent({type:"pinchstart",handedness:e.handedness,target:this}))}else l!==null&&e.gripSpace&&(s=t.getPose(e.gripSpace,i),s!==null&&(l.matrix.fromArray(s.transform.matrix),l.matrix.decompose(l.position,l.quaternion,l.scale),l.matrixWorldNeedsUpdate=!0,s.linearVelocity?(l.hasLinearVelocity=!0,l.linearVelocity.copy(s.linearVelocity)):l.hasLinearVelocity=!1,s.angularVelocity?(l.hasAngularVelocity=!0,l.angularVelocity.copy(s.angularVelocity)):l.hasAngularVelocity=!1,l.eventsEnabled&&l.dispatchEvent({type:"gripUpdated",data:e,target:this})));o!==null&&(r=t.getPose(e.targetRaySpace,i),r===null&&s!==null&&(r=s),r!==null&&(o.matrix.fromArray(r.transform.matrix),o.matrix.decompose(o.position,o.quaternion,o.scale),o.matrixWorldNeedsUpdate=!0,r.linearVelocity?(o.hasLinearVelocity=!0,o.linearVelocity.copy(r.linearVelocity)):o.hasLinearVelocity=!1,r.angularVelocity?(o.hasAngularVelocity=!0,o.angularVelocity.copy(r.angularVelocity)):o.hasAngularVelocity=!1,this.dispatchEvent(UM)))}return o!==null&&(o.visible=r!==null),l!==null&&(l.visible=s!==null),u!==null&&(u.visible=a!==null),this}_getHandJoint(e,t){if(e.joints[t.jointName]===void 0){const i=new yo;i.matrixAutoUpdate=!1,i.visible=!1,e.joints[t.jointName]=i,e.add(i)}return e.joints[t.jointName]}}const $v={aliceblue:15792383,antiquewhite:16444375,aqua:65535,aquamarine:8388564,azure:15794175,beige:16119260,bisque:16770244,black:0,blanchedalmond:16772045,blue:255,blueviolet:9055202,brown:10824234,burlywood:14596231,cadetblue:6266528,chartreuse:8388352,chocolate:13789470,coral:16744272,cornflowerblue:6591981,cornsilk:16775388,crimson:14423100,cyan:65535,darkblue:139,darkcyan:35723,darkgoldenrod:12092939,darkgray:11119017,darkgreen:25600,darkgrey:11119017,darkkhaki:12433259,darkmagenta:9109643,darkolivegreen:5597999,darkorange:16747520,darkorchid:10040012,darkred:9109504,darksalmon:15308410,darkseagreen:9419919,darkslateblue:4734347,darkslategray:3100495,darkslategrey:3100495,darkturquoise:52945,darkviolet:9699539,deeppink:16716947,deepskyblue:49151,dimgray:6908265,dimgrey:6908265,dodgerblue:2003199,firebrick:11674146,floralwhite:16775920,forestgreen:2263842,fuchsia:16711935,gainsboro:14474460,ghostwhite:16316671,gold:16766720,goldenrod:14329120,gray:8421504,green:32768,greenyellow:11403055,grey:8421504,honeydew:15794160,hotpink:16738740,indianred:13458524,indigo:4915330,ivory:16777200,khaki:15787660,lavender:15132410,lavenderblush:16773365,lawngreen:8190976,lemonchiffon:16775885,lightblue:11393254,lightcoral:15761536,lightcyan:14745599,lightgoldenrodyellow:16448210,lightgray:13882323,lightgreen:9498256,lightgrey:13882323,lightpink:16758465,lightsalmon:16752762,lightseagreen:2142890,lightskyblue:8900346,lightslategray:7833753,lightslategrey:7833753,lightsteelblue:11584734,lightyellow:16777184,lime:65280,limegreen:3329330,linen:16445670,magenta:16711935,maroon:8388608,mediumaquamarine:6737322,mediumblue:205,mediumorchid:12211667,mediumpurple:9662683,mediumseagreen:3978097,mediumslateblue:8087790,mediumspringgreen:64154,mediumturquoise:4772300,mediumvioletred:13047173,midnightblue:1644912,mintcream:16121850,mistyrose:16770273,moccasin:16770229,navajowhite:16768685,navy:128,oldlace:16643558,olive:8421376,olivedrab:7048739,orange:16753920,orangered:16729344,orchid:14315734,palegoldenrod:15657130,palegreen:10025880,paleturquoise:11529966,palevioletred:14381203,papayawhip:16773077,peachpuff:16767673,peru:13468991,pink:16761035,plum:14524637,powderblue:11591910,purple:8388736,rebeccapurple:6697881,red:16711680,rosybrown:12357519,royalblue:4286945,saddlebrown:9127187,salmon:16416882,sandybrown:16032864,seagreen:3050327,seashell:16774638,sienna:10506797,silver:12632256,skyblue:8900331,slateblue:6970061,slategray:7372944,slategrey:7372944,snow:16775930,springgreen:65407,steelblue:4620980,tan:13808780,teal:32896,thistle:14204888,tomato:16737095,turquoise:4251856,violet:15631086,wheat:16113331,white:16777215,whitesmoke:16119285,yellow:16776960,yellowgreen:10145074},Gi={h:0,s:0,l:0},Ls={h:0,s:0,l:0};function du(n,e,t){return t<0&&(t+=1),t>1&&(t-=1),t<1/6?n+(e-n)*6*t:t<1/2?e:t<2/3?n+(e-n)*6*(2/3-t):n}class Pt{constructor(e,t,i){return this.isColor=!0,this.r=1,this.g=1,this.b=1,this.set(e,t,i)}set(e,t,i){if(t===void 0&&i===void 0){const r=e;r&&r.isColor?this.copy(r):typeof r=="number"?this.setHex(r):typeof r=="string"&&this.setStyle(r)}else this.setRGB(e,t,i);return this}setScalar(e){return this.r=e,this.g=e,this.b=e,this}setHex(e,t=yi){return e=Math.floor(e),this.r=(e>>16&255)/255,this.g=(e>>8&255)/255,this.b=(e&255)/255,Ot.colorSpaceToWorking(this,t),this}setRGB(e,t,i,r=Ot.workingColorSpace){return this.r=e,this.g=t,this.b=i,Ot.colorSpaceToWorking(this,r),this}setHSL(e,t,i,r=Ot.workingColorSpace){if(e=SM(e,1),t=It(t,0,1),i=It(i,0,1),t===0)this.r=this.g=this.b=i;else{const s=i<=.5?i*(1+t):i+t-i*t,a=2*i-s;this.r=du(a,s,e+1/3),this.g=du(a,s,e),this.b=du(a,s,e-1/3)}return Ot.colorSpaceToWorking(this,r),this}setStyle(e,t=yi){function i(s){s!==void 0&&parseFloat(s)<1&&wt("Color: Alpha component of "+e+" will be ignored.")}let r;if(r=/^(\w+)\(([^\)]*)\)/.exec(e)){let s;const a=r[1],o=r[2];switch(a){case"rgb":case"rgba":if(s=/^\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return i(s[4]),this.setRGB(Math.min(255,parseInt(s[1],10))/255,Math.min(255,parseInt(s[2],10))/255,Math.min(255,parseInt(s[3],10))/255,t);if(s=/^\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return i(s[4]),this.setRGB(Math.min(100,parseFloat(s[1]))/100,Math.min(100,parseFloat(s[2]))/100,Math.min(100,parseFloat(s[3]))/100,t);break;case"hsl":case"hsla":if(s=/^\s*([+-]?(?:\d+(?:\.\d+)?|\.\d+))\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*,\s*(\d+(?:\.\d+)?|\.\d+)\%\s*(?:,\s*(\d+(?:\.\d+)?|\.\d+)\s*)?$/.exec(o))return i(s[4]),this.setHSL(parseFloat(s[1])/360,parseFloat(s[2])/100,parseFloat(s[3])/100,t);break;default:wt("Color: Unknown color model "+e)}}else if(r=/^\#([A-Fa-f\d]+)$/.exec(e)){const s=r[1],a=s.length;if(a===3)return this.setRGB(parseInt(s.charAt(0),16)/15,parseInt(s.charAt(1),16)/15,parseInt(s.charAt(2),16)/15,t);if(a===6)return this.setHex(parseInt(s,16),t);wt("Color: Invalid hex color "+e)}else if(e&&e.length>0)return this.setColorName(e,t);return this}setColorName(e,t=yi){const i=$v[e.toLowerCase()];return i!==void 0?this.setHex(i,t):wt("Color: Unknown color "+e),this}clone(){return new this.constructor(this.r,this.g,this.b)}copy(e){return this.r=e.r,this.g=e.g,this.b=e.b,this}copySRGBToLinear(e){return this.r=Br(e.r),this.g=Br(e.g),this.b=Br(e.b),this}copyLinearToSRGB(e){return this.r=Ca(e.r),this.g=Ca(e.g),this.b=Ca(e.b),this}convertSRGBToLinear(){return this.copySRGBToLinear(this),this}convertLinearToSRGB(){return this.copyLinearToSRGB(this),this}getHex(e=yi){return Ot.workingToColorSpace(zn.copy(this),e),Math.round(It(zn.r*255,0,255))*65536+Math.round(It(zn.g*255,0,255))*256+Math.round(It(zn.b*255,0,255))}getHexString(e=yi){return("000000"+this.getHex(e).toString(16)).slice(-6)}getHSL(e,t=Ot.workingColorSpace){Ot.workingToColorSpace(zn.copy(this),t);const i=zn.r,r=zn.g,s=zn.b,a=Math.max(i,r,s),o=Math.min(i,r,s);let l,u;const f=(o+a)/2;if(o===a)l=0,u=0;else{const d=a-o;switch(u=f<=.5?d/(a+o):d/(2-a-o),a){case i:l=(r-s)/d+(r<s?6:0);break;case r:l=(s-i)/d+2;break;case s:l=(i-r)/d+4;break}l/=6}return e.h=l,e.s=u,e.l=f,e}getRGB(e,t=Ot.workingColorSpace){return Ot.workingToColorSpace(zn.copy(this),t),e.r=zn.r,e.g=zn.g,e.b=zn.b,e}getStyle(e=yi){Ot.workingToColorSpace(zn.copy(this),e);const t=zn.r,i=zn.g,r=zn.b;return e!==yi?`color(${e} ${t.toFixed(3)} ${i.toFixed(3)} ${r.toFixed(3)})`:`rgb(${Math.round(t*255)},${Math.round(i*255)},${Math.round(r*255)})`}offsetHSL(e,t,i){return this.getHSL(Gi),this.setHSL(Gi.h+e,Gi.s+t,Gi.l+i)}add(e){return this.r+=e.r,this.g+=e.g,this.b+=e.b,this}addColors(e,t){return this.r=e.r+t.r,this.g=e.g+t.g,this.b=e.b+t.b,this}addScalar(e){return this.r+=e,this.g+=e,this.b+=e,this}sub(e){return this.r=Math.max(0,this.r-e.r),this.g=Math.max(0,this.g-e.g),this.b=Math.max(0,this.b-e.b),this}multiply(e){return this.r*=e.r,this.g*=e.g,this.b*=e.b,this}multiplyScalar(e){return this.r*=e,this.g*=e,this.b*=e,this}lerp(e,t){return this.r+=(e.r-this.r)*t,this.g+=(e.g-this.g)*t,this.b+=(e.b-this.b)*t,this}lerpColors(e,t,i){return this.r=e.r+(t.r-e.r)*i,this.g=e.g+(t.g-e.g)*i,this.b=e.b+(t.b-e.b)*i,this}lerpHSL(e,t){this.getHSL(Gi),e.getHSL(Ls),Gi.s===0&&(Gi.h=Ls.h),Ls.s===0&&(Ls.h=Gi.h);const i=iu(Gi.h,Ls.h,t),r=iu(Gi.s,Ls.s,t),s=iu(Gi.l,Ls.l,t);return this.setHSL(i,r,s),this}setFromVector3(e){return this.r=e.x,this.g=e.y,this.b=e.z,this}applyMatrix3(e){const t=this.r,i=this.g,r=this.b,s=e.elements;return this.r=s[0]*t+s[3]*i+s[6]*r,this.g=s[1]*t+s[4]*i+s[7]*r,this.b=s[2]*t+s[5]*i+s[8]*r,this}equals(e){return e.r===this.r&&e.g===this.g&&e.b===this.b}fromArray(e,t=0){return this.r=e[t],this.g=e[t+1],this.b=e[t+2],this}toArray(e=[],t=0){return e[t]=this.r,e[t+1]=this.g,e[t+2]=this.b,e}fromBufferAttribute(e,t){return this.r=e.getX(t),this.g=e.getY(t),this.b=e.getZ(t),this}toJSON(){return this.getHex()}*[Symbol.iterator](){yield this.r,yield this.g,yield this.b}}const zn=new Pt;Pt.NAMES=$v;class jv extends bn{constructor(){super(),this.isScene=!0,this.type="Scene",this.background=null,this.environment=null,this.fog=null,this.backgroundBlurriness=0,this.backgroundIntensity=1,this.backgroundRotation=new Jr,this.environmentIntensity=1,this.environmentRotation=new Jr,this.overrideMaterial=null,typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}copy(e,t){return super.copy(e,t),this.background=e.background!==null?e.background.clone():null,this.environment=e.environment!==null?e.environment.clone():null,this.fog=e.fog!==null?e.fog.clone():null,this.backgroundBlurriness=e.backgroundBlurriness,this.backgroundIntensity=e.backgroundIntensity,this.backgroundRotation.copy(e.backgroundRotation),this.environmentIntensity=e.environmentIntensity,this.environmentRotation.copy(e.environmentRotation),this.overrideMaterial=e.overrideMaterial!==null?e.overrideMaterial.clone():null,this.matrixAutoUpdate=e.matrixAutoUpdate,this}toJSON(e){const t=super.toJSON(e);return this.fog!==null&&(t.object.fog=this.fog.toJSON()),t.object.backgroundBlurriness=this.backgroundBlurriness,t.object.backgroundIntensity=this.backgroundIntensity,t.object.backgroundRotation=this.backgroundRotation.toArray(),t.object.environmentIntensity=this.environmentIntensity,t.object.environmentRotation=this.environmentRotation.toArray(),t}}const Hi=new he,Er=new he,hu=new he,Tr=new he,la=new he,ca=new he,qh=new he,pu=new he,mu=new he,vu=new he,gu=new cn,_u=new cn,xu=new cn;class Nr{constructor(e=new he,t=new he,i=new he){this.a=e,this.b=t,this.c=i}static getNormal(e,t,i,r){r.subVectors(i,t),Hi.subVectors(e,t),r.cross(Hi);const s=r.lengthSq();return s>0?r.multiplyScalar(1/Math.sqrt(s)):r.set(0,0,0)}static getBarycoord(e,t,i,r,s){Hi.subVectors(r,t),Er.subVectors(i,t),hu.subVectors(e,t);const a=Hi.dot(Hi),o=Hi.dot(Er),l=Hi.dot(hu),u=Er.dot(Er),f=Er.dot(hu),d=a*u-o*o;if(d===0)return s.set(0,0,0),null;const h=1/d,p=(u*l-o*f)*h,g=(a*f-o*l)*h;return s.set(1-p-g,g,p)}static containsPoint(e,t,i,r){return this.getBarycoord(e,t,i,r,Tr)===null?!1:Tr.x>=0&&Tr.y>=0&&Tr.x+Tr.y<=1}static getInterpolation(e,t,i,r,s,a,o,l){return this.getBarycoord(e,t,i,r,Tr)===null?(l.x=0,l.y=0,"z"in l&&(l.z=0),"w"in l&&(l.w=0),null):(l.setScalar(0),l.addScaledVector(s,Tr.x),l.addScaledVector(a,Tr.y),l.addScaledVector(o,Tr.z),l)}static getInterpolatedAttribute(e,t,i,r,s,a){return gu.setScalar(0),_u.setScalar(0),xu.setScalar(0),gu.fromBufferAttribute(e,t),_u.fromBufferAttribute(e,i),xu.fromBufferAttribute(e,r),a.setScalar(0),a.addScaledVector(gu,s.x),a.addScaledVector(_u,s.y),a.addScaledVector(xu,s.z),a}static isFrontFacing(e,t,i,r){return Hi.subVectors(i,t),Er.subVectors(e,t),Hi.cross(Er).dot(r)<0}set(e,t,i){return this.a.copy(e),this.b.copy(t),this.c.copy(i),this}setFromPointsAndIndices(e,t,i,r){return this.a.copy(e[t]),this.b.copy(e[i]),this.c.copy(e[r]),this}setFromAttributeAndIndices(e,t,i,r){return this.a.fromBufferAttribute(e,t),this.b.fromBufferAttribute(e,i),this.c.fromBufferAttribute(e,r),this}clone(){return new this.constructor().copy(this)}copy(e){return this.a.copy(e.a),this.b.copy(e.b),this.c.copy(e.c),this}getArea(){return Hi.subVectors(this.c,this.b),Er.subVectors(this.a,this.b),Hi.cross(Er).length()*.5}getMidpoint(e){return e.addVectors(this.a,this.b).add(this.c).multiplyScalar(1/3)}getNormal(e){return Nr.getNormal(this.a,this.b,this.c,e)}getPlane(e){return e.setFromCoplanarPoints(this.a,this.b,this.c)}getBarycoord(e,t){return Nr.getBarycoord(e,this.a,this.b,this.c,t)}getInterpolation(e,t,i,r,s){return Nr.getInterpolation(e,this.a,this.b,this.c,t,i,r,s)}containsPoint(e){return Nr.containsPoint(e,this.a,this.b,this.c)}isFrontFacing(e){return Nr.isFrontFacing(this.a,this.b,this.c,e)}intersectsBox(e){return e.intersectsTriangle(this)}closestPointToPoint(e,t){const i=this.a,r=this.b,s=this.c;let a,o;la.subVectors(r,i),ca.subVectors(s,i),pu.subVectors(e,i);const l=la.dot(pu),u=ca.dot(pu);if(l<=0&&u<=0)return t.copy(i);mu.subVectors(e,r);const f=la.dot(mu),d=ca.dot(mu);if(f>=0&&d<=f)return t.copy(r);const h=l*d-f*u;if(h<=0&&l>=0&&f<=0&&l-f>0)return a=l/(l-f),t.copy(i).addScaledVector(la,a);vu.subVectors(e,s);const p=la.dot(vu),g=ca.dot(vu);if(g>=0&&p<=g)return t.copy(s);const x=p*u-l*g;if(x<=0&&u>=0&&g<=0)return o=u/(u-g),t.copy(i).addScaledVector(ca,o);const m=f*g-p*d;if(m<=0&&d-f>=0&&p-g>=0)return qh.subVectors(s,r),o=(d-f)/(d-f+(p-g)),t.copy(r).addScaledVector(qh,o);const _=1/(m+x+h);return a=x*_,o=h*_,t.copy(i).addScaledVector(la,a).addScaledVector(ca,o)}equals(e){return e.a.equals(this.a)&&e.b.equals(this.b)&&e.c.equals(this.c)}}class Es{constructor(e=new he(1/0,1/0,1/0),t=new he(-1/0,-1/0,-1/0)){this.isBox3=!0,this.min=e,this.max=t}set(e,t){return this.min.copy(e),this.max.copy(t),this}setFromArray(e){this.makeEmpty();for(let t=0,i=e.length;t<i;t+=3)this.expandByPoint(Vi.fromArray(e,t));return this}setFromBufferAttribute(e){this.makeEmpty();for(let t=0,i=e.count;t<i;t++)this.expandByPoint(Vi.fromBufferAttribute(e,t));return this}setFromPoints(e){this.makeEmpty();for(let t=0,i=e.length;t<i;t++)this.expandByPoint(e[t]);return this}setFromCenterAndSize(e,t){const i=Vi.copy(t).multiplyScalar(.5);return this.min.copy(e).sub(i),this.max.copy(e).add(i),this}setFromObject(e,t=!1){return this.makeEmpty(),this.expandByObject(e,t)}clone(){return new this.constructor().copy(this)}copy(e){return this.min.copy(e.min),this.max.copy(e.max),this}makeEmpty(){return this.min.x=this.min.y=this.min.z=1/0,this.max.x=this.max.y=this.max.z=-1/0,this}isEmpty(){return this.max.x<this.min.x||this.max.y<this.min.y||this.max.z<this.min.z}getCenter(e){return this.isEmpty()?e.set(0,0,0):e.addVectors(this.min,this.max).multiplyScalar(.5)}getSize(e){return this.isEmpty()?e.set(0,0,0):e.subVectors(this.max,this.min)}expandByPoint(e){return this.min.min(e),this.max.max(e),this}expandByVector(e){return this.min.sub(e),this.max.add(e),this}expandByScalar(e){return this.min.addScalar(-e),this.max.addScalar(e),this}expandByObject(e,t=!1){e.updateWorldMatrix(!1,!1);const i=e.geometry;if(i!==void 0){const s=i.getAttribute("position");if(t===!0&&s!==void 0&&e.isInstancedMesh!==!0&&e.isBatchedMesh!==!0)for(let a=0,o=s.count;a<o;a++)e.isMesh===!0?e.getVertexPosition(a,Vi):Vi.fromBufferAttribute(s,a),Vi.applyMatrix4(e.matrixWorld),this.expandByPoint(Vi);else e.boundingBox!==void 0?(e.boundingBox===null&&e.computeBoundingBox(),fl.copy(e.boundingBox)):(i.boundingBox===null&&i.computeBoundingBox(),fl.copy(i.boundingBox)),fl.applyMatrix4(e.matrixWorld),this.union(fl)}const r=e.children;for(let s=0,a=r.length;s<a;s++)this.expandByObject(r[s],t);return this}containsPoint(e){return e.x>=this.min.x&&e.x<=this.max.x&&e.y>=this.min.y&&e.y<=this.max.y&&e.z>=this.min.z&&e.z<=this.max.z}containsBox(e){return this.min.x<=e.min.x&&e.max.x<=this.max.x&&this.min.y<=e.min.y&&e.max.y<=this.max.y&&this.min.z<=e.min.z&&e.max.z<=this.max.z}getParameter(e,t){return t.set((e.x-this.min.x)/(this.max.x-this.min.x),(e.y-this.min.y)/(this.max.y-this.min.y),(e.z-this.min.z)/(this.max.z-this.min.z))}intersectsBox(e){return e.max.x>=this.min.x&&e.min.x<=this.max.x&&e.max.y>=this.min.y&&e.min.y<=this.max.y&&e.max.z>=this.min.z&&e.min.z<=this.max.z}intersectsSphere(e){return e.isEmpty()?!1:(this.clampPoint(e.center,Vi),Vi.distanceToSquared(e.center)<=e.radius*e.radius)}intersectsPlane(e){let t,i;return e.normal.x>0?(t=e.normal.x*this.min.x,i=e.normal.x*this.max.x):(t=e.normal.x*this.max.x,i=e.normal.x*this.min.x),e.normal.y>0?(t+=e.normal.y*this.min.y,i+=e.normal.y*this.max.y):(t+=e.normal.y*this.max.y,i+=e.normal.y*this.min.y),e.normal.z>0?(t+=e.normal.z*this.min.z,i+=e.normal.z*this.max.z):(t+=e.normal.z*this.max.z,i+=e.normal.z*this.min.z),t<=-e.constant&&i>=-e.constant}intersectsTriangle(e){if(this.isEmpty()||(this.getCenter(so),dl.subVectors(this.max,so),ua.subVectors(e.a,so),fa.subVectors(e.b,so),da.subVectors(e.c,so),!yu(OM,ua,fa,da,dl)))return!1;jr.subVectors(fa,ua),es.subVectors(da,fa),Ns.subVectors(ua,da);let t=[0,-jr.z,jr.y,0,-es.z,es.y,0,-Ns.z,Ns.y,jr.z,0,-jr.x,es.z,0,-es.x,Ns.z,0,-Ns.x,-jr.y,jr.x,0,-es.y,es.x,0,-Ns.y,Ns.x,0];return yu(t,ua,fa,da,dl)?(hl.crossVectors(jr,es),t=[hl.x,hl.y,hl.z],yu(t,ua,fa,da,dl)):!1}clampPoint(e,t){return t.copy(e).clamp(this.min,this.max)}distanceToPoint(e){return this.clampPoint(e,Vi).distanceTo(e)}getBoundingSphere(e){return this.isEmpty()?e.makeEmpty():(this.getCenter(e.center),e.radius=this.getSize(Vi).length()*.5),e}intersect(e){return this.min.max(e.min),this.max.min(e.max),this.isEmpty()&&this.makeEmpty(),this}union(e){return this.min.min(e.min),this.max.max(e.max),this}applyMatrix4(e){return this.isEmpty()?this:(Ar[0].set(this.min.x,this.min.y,this.min.z).applyMatrix4(e),Ar[1].set(this.min.x,this.min.y,this.max.z).applyMatrix4(e),Ar[2].set(this.min.x,this.max.y,this.min.z).applyMatrix4(e),Ar[3].set(this.min.x,this.max.y,this.max.z).applyMatrix4(e),Ar[4].set(this.max.x,this.min.y,this.min.z).applyMatrix4(e),Ar[5].set(this.max.x,this.min.y,this.max.z).applyMatrix4(e),Ar[6].set(this.max.x,this.max.y,this.min.z).applyMatrix4(e),Ar[7].set(this.max.x,this.max.y,this.max.z).applyMatrix4(e),this.setFromPoints(Ar),this)}translate(e){return this.min.add(e),this.max.add(e),this}equals(e){return e.min.equals(this.min)&&e.max.equals(this.max)}toJSON(){return{min:this.min.toArray(),max:this.max.toArray()}}fromJSON(e){return this.min.fromArray(e.min),this.max.fromArray(e.max),this}}const Ar=[new he,new he,new he,new he,new he,new he,new he,new he],Vi=new he,fl=new Es,ua=new he,fa=new he,da=new he,jr=new he,es=new he,Ns=new he,so=new he,dl=new he,hl=new he,Is=new he,OM=[1,0,0,0,1,0,0,0,1];function yu(n,e,t,i,r){for(let s=0,a=n.length-3;s<=a;s+=3){Is.fromArray(n,s);const o=r.x*Math.abs(Is.x)+r.y*Math.abs(Is.y)+r.z*Math.abs(Is.z),l=e.dot(Is),u=t.dot(Is),f=i.dot(Is);if(Math.max(-Math.max(l,u,f),Math.min(l,u,f))>o)return!1}return!0}const xn=new he,pl=new Ze;let kM=0;class mr extends na{constructor(e,t,i=!1){if(super(),Array.isArray(e))throw new TypeError("THREE.BufferAttribute: array should be a Typed Array.");this.isBufferAttribute=!0,Object.defineProperty(this,"id",{value:kM++}),this.name="",this.array=e,this.itemSize=t,this.count=e!==void 0?e.length/t:0,this.normalized=i,this.usage=qv,this.updateRanges=[],this.gpuType=Li,this.version=0,this._normalizationScale=e!==void 0?Oc(e):void 0}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.name=e.name,this.array=new e.array.constructor(e.array),this.itemSize=e.itemSize,this.count=e.count,this.normalized=e.normalized,this.usage=e.usage,this.gpuType=e.gpuType,this._normalizationScale=e._normalizationScale,this}copyAt(e,t,i){e*=this.itemSize,i*=t.itemSize;for(let r=0,s=this.itemSize;r<s;r++)this.array[e+r]=t.array[i+r];return this}copyArray(e){return this.array.set(e),this}applyMatrix3(e){if(this.itemSize===2)for(let t=0,i=this.count;t<i;t++)pl.fromBufferAttribute(this,t),pl.applyMatrix3(e),this.setXY(t,pl.x,pl.y);else if(this.itemSize===3)for(let t=0,i=this.count;t<i;t++)xn.fromBufferAttribute(this,t),xn.applyMatrix3(e),this.setXYZ(t,xn.x,xn.y,xn.z);return this}applyMatrix4(e){for(let t=0,i=this.count;t<i;t++)xn.fromBufferAttribute(this,t),xn.applyMatrix4(e),this.setXYZ(t,xn.x,xn.y,xn.z);return this}applyNormalMatrix(e){for(let t=0,i=this.count;t<i;t++)xn.fromBufferAttribute(this,t),xn.applyNormalMatrix(e),this.setXYZ(t,xn.x,xn.y,xn.z);return this}transformDirection(e){for(let t=0,i=this.count;t<i;t++)xn.fromBufferAttribute(this,t),xn.transformDirection(e),this.setXYZ(t,xn.x,xn.y,xn.z);return this}set(e,t=0){return this.array.set(e,t),this}getComponent(e,t){let i=this.array[e*this.itemSize+t];return this.normalized&&(i=this._denormalize(i)),i}setComponent(e,t,i){return this.normalized&&(i=this._normalize(i)),this.array[e*this.itemSize+t]=i,this}getX(e){let t=this.array[e*this.itemSize];return this.normalized&&(t=this._denormalize(t)),t}setX(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize]=t,this}getY(e){let t=this.array[e*this.itemSize+1];return this.normalized&&(t=this._denormalize(t)),t}setY(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize+1]=t,this}getZ(e){let t=this.array[e*this.itemSize+2];return this.normalized&&(t=this._denormalize(t)),t}setZ(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize+2]=t,this}getW(e){let t=this.array[e*this.itemSize+3];return this.normalized&&(t=this._denormalize(t)),t}setW(e,t){return this.normalized&&(t=this._normalize(t)),this.array[e*this.itemSize+3]=t,this}setXY(e,t,i){return e*=this.itemSize,this.normalized&&(t=this._normalize(t),i=this._normalize(i)),this.array[e+0]=t,this.array[e+1]=i,this}setXYZ(e,t,i,r){return e*=this.itemSize,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r)),this.array[e+0]=t,this.array[e+1]=i,this.array[e+2]=r,this}setXYZW(e,t,i,r,s){return e*=this.itemSize,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r),s=this._normalize(s)),this.array[e+0]=t,this.array[e+1]=i,this.array[e+2]=r,this.array[e+3]=s,this}onUpload(e){return this.onUploadCallback=e,this}clone(){return new this.constructor(this.array,this.itemSize).copy(this)}toJSON(){const e={itemSize:this.itemSize,type:this.array.constructor.name,array:Array.from(this.array),normalized:this.normalized};return e.name=this.name,e.usage=this.usage,e.gpuType=this.gpuType,e}dispose(){this.dispatchEvent({type:"dispose"})}_denormalize(e){const t=this._normalizationScale;return t!==void 0?Math.max(e/t,-1):Jv(e,this.array)}_normalize(e){const t=this._normalizationScale;return t!==void 0?Math.round(e*t):Zv(e,this.array)}}class e0 extends mr{constructor(e,t,i){super(new Uint16Array(e),t,i)}}class t0 extends mr{constructor(e,t,i){super(new Uint32Array(e),t,i)}}class nn extends mr{constructor(e,t,i){super(new Float32Array(e),t,i)}}const FM=new Es,ao=new he,Mu=new he;class Qa{constructor(e=new he,t=-1){this.isSphere=!0,this.center=e,this.radius=t}set(e,t){return this.center.copy(e),this.radius=t,this}setFromPoints(e,t){const i=this.center;t!==void 0?i.copy(t):FM.setFromPoints(e).getCenter(i);let r=0;for(let s=0,a=e.length;s<a;s++)r=Math.max(r,i.distanceToSquared(e[s]));return this.radius=Math.sqrt(r),this}copy(e){return this.center.copy(e.center),this.radius=e.radius,this}isEmpty(){return this.radius<0}makeEmpty(){return this.center.set(0,0,0),this.radius=-1,this}containsPoint(e){return this.radius>=0&&e.distanceToSquared(this.center)<=this.radius*this.radius}distanceToPoint(e){return e.distanceTo(this.center)-this.radius}intersectsSphere(e){if(this.isEmpty()||e.isEmpty())return!1;const t=this.radius+e.radius;return e.center.distanceToSquared(this.center)<=t*t}intersectsBox(e){return e.intersectsSphere(this)}intersectsPlane(e){return Math.abs(e.distanceToPoint(this.center))<=this.radius}clampPoint(e,t){const i=this.center.distanceToSquared(e);return t.copy(e),i>this.radius*this.radius&&(t.sub(this.center).normalize(),t.multiplyScalar(this.radius).add(this.center)),t}getBoundingBox(e){return this.isEmpty()?(e.makeEmpty(),e):(e.set(this.center,this.center),e.expandByScalar(this.radius),e)}applyMatrix4(e){return this.center.applyMatrix4(e),this.radius=this.radius*e.getMaxScaleOnAxis(),this}translate(e){return this.center.add(e),this}expandByPoint(e){if(this.isEmpty())return this.center.copy(e),this.radius=0,this;ao.subVectors(e,this.center);const t=ao.lengthSq();if(t>this.radius*this.radius){const i=Math.sqrt(t),r=(i-this.radius)*.5;this.center.addScaledVector(ao,r/i),this.radius+=r}return this}union(e){return e.isEmpty()?this:this.isEmpty()?(this.copy(e),this):(this.center.equals(e.center)===!0?this.radius=Math.max(this.radius,e.radius):(Mu.subVectors(e.center,this.center).setLength(e.radius),this.expandByPoint(ao.copy(e.center).add(Mu)),this.expandByPoint(ao.copy(e.center).sub(Mu))),this)}equals(e){return e.center.equals(this.center)&&e.radius===this.radius}clone(){return new this.constructor().copy(this)}toJSON(){return{radius:this.radius,center:this.center.toArray()}}fromJSON(e){return this.radius=e.radius,this.center.fromArray(e.center),this}}let zM=0;const Ai=new Yt,Su=new bn,ha=new he,xi=new Es,oo=new Es,tr=new he,ml=new he,vl=new he;class Zn extends na{constructor(){super(),this.isBufferGeometry=!0,Object.defineProperty(this,"id",{value:zM++}),this.uuid=ws(),this.name="",this.type="BufferGeometry",this.index=null,this.indirect=null,this.indirectOffset=0,this.attributes={},this.morphAttributes={},this.morphTargetsRelative=!1,this.groups=[],this.boundingBox=null,this.boundingSphere=null,this.drawRange={start:0,count:1/0},this.userData={},this._transformed=!1}getIndex(){return this.index}setIndex(e){return Array.isArray(e)?this.index=new(_M(e)?t0:e0)(e,1):this.index=e,this}setIndirect(e,t=0){return this.indirect=e,this.indirectOffset=t,this}getIndirect(){return this.indirect}getAttribute(e){return this.attributes[e]}setAttribute(e,t){return this.attributes[e]=t,this}deleteAttribute(e){return delete this.attributes[e],this}hasAttribute(e){return this.attributes[e]!==void 0}addGroup(e,t,i=0){this.groups.push({start:e,count:t,materialIndex:i})}clearGroups(){this.groups=[]}setDrawRange(e,t){this.drawRange.start=e,this.drawRange.count=t}applyMatrix4(e){const t=this.attributes.position;t!==void 0&&(t.applyMatrix4(e),t.needsUpdate=!0);const i=this.attributes.normal;if(i!==void 0){const s=new Et().getNormalMatrix(e);i.applyNormalMatrix(s),i.needsUpdate=!0}const r=this.attributes.tangent;return r!==void 0&&(r.transformDirection(e),r.needsUpdate=!0),this.boundingBox!==null&&this.computeBoundingBox(),this.boundingSphere!==null&&this.computeBoundingSphere(),this._transformed=!0,this}applyQuaternion(e){return Ai.makeRotationFromQuaternion(e),this.applyMatrix4(Ai),this}rotateX(e){return Ai.makeRotationX(e),this.applyMatrix4(Ai),this}rotateY(e){return Ai.makeRotationY(e),this.applyMatrix4(Ai),this}rotateZ(e){return Ai.makeRotationZ(e),this.applyMatrix4(Ai),this}translate(e,t,i){return Ai.makeTranslation(e,t,i),this.applyMatrix4(Ai),this}scale(e,t,i){return Ai.makeScale(e,t,i),this.applyMatrix4(Ai),this}lookAt(e){return Su.lookAt(e),Su.updateMatrix(),this.applyMatrix4(Su.matrix),this}center(){return this.computeBoundingBox(),this.boundingBox.getCenter(ha).negate(),this.translate(ha.x,ha.y,ha.z),this}setFromPoints(e){const t=this.getAttribute("position");if(t===void 0){const i=[];for(let r=0,s=e.length;r<s;r++){const a=e[r];i.push(a.x,a.y,a.z||0)}this.setAttribute("position",new nn(i,3))}else{const i=Math.min(e.length,t.count);for(let r=0;r<i;r++){const s=e[r];t.setXYZ(r,s.x,s.y,s.z||0)}e.length>t.count&&wt("BufferGeometry: Buffer size too small for points data. Use .dispose() and create a new geometry."),t.needsUpdate=!0}return this}computeBoundingBox(){this.boundingBox===null&&(this.boundingBox=new Es);const e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute){zt("BufferGeometry.computeBoundingBox(): GLBufferAttribute requires a manual bounding box.",this),this.boundingBox.set(new he(-1/0,-1/0,-1/0),new he(1/0,1/0,1/0));return}if(e!==void 0){if(this.boundingBox.setFromBufferAttribute(e),t)for(let i=0,r=t.length;i<r;i++){const s=t[i];xi.setFromBufferAttribute(s),this.morphTargetsRelative?(ml.addVectors(this.boundingBox.min,xi.min),vl.addVectors(this.boundingBox.max,xi.max),this.boundingBox.expandByPoint(ml),this.boundingBox.expandByPoint(vl)):(this.boundingBox.expandByPoint(xi.min),this.boundingBox.expandByPoint(xi.max))}}else this.boundingBox.makeEmpty();(isNaN(this.boundingBox.min.x)||isNaN(this.boundingBox.min.y)||isNaN(this.boundingBox.min.z))&&zt('BufferGeometry.computeBoundingBox(): Computed min/max have NaN values. The "position" attribute is likely to have NaN values.',this)}computeBoundingSphere(){this.boundingSphere===null&&(this.boundingSphere=new Qa);const e=this.attributes.position,t=this.morphAttributes.position;if(e&&e.isGLBufferAttribute){zt("BufferGeometry.computeBoundingSphere(): GLBufferAttribute requires a manual bounding sphere.",this),this.boundingSphere.set(new he,1/0);return}if(e){const i=this.boundingSphere.center;if(xi.setFromBufferAttribute(e),t)for(let s=0,a=t.length;s<a;s++){const o=t[s];oo.setFromBufferAttribute(o),this.morphTargetsRelative?(ml.addVectors(xi.min,oo.min),vl.addVectors(xi.max,oo.max),xi.expandByPoint(ml),xi.expandByPoint(vl)):(xi.expandByPoint(oo.min),xi.expandByPoint(oo.max))}xi.getCenter(i);let r=0;for(let s=0,a=e.count;s<a;s++)tr.fromBufferAttribute(e,s),r=Math.max(r,i.distanceToSquared(tr));if(t)for(let s=0,a=t.length;s<a;s++){const o=t[s],l=this.morphTargetsRelative;for(let u=0,f=o.count;u<f;u++)tr.fromBufferAttribute(o,u),l&&(ha.fromBufferAttribute(e,u),tr.add(ha)),r=Math.max(r,i.distanceToSquared(tr))}this.boundingSphere.radius=Math.sqrt(r),isNaN(this.boundingSphere.radius)&&zt('BufferGeometry.computeBoundingSphere(): Computed radius is NaN. The "position" attribute is likely to have NaN values.',this)}}computeTangents(){const e=this.index,t=this.attributes;if(e===null||t.position===void 0||t.normal===void 0||t.uv===void 0){zt("BufferGeometry: .computeTangents() failed. Missing required attributes (index, position, normal or uv)");return}const i=t.position,r=t.normal,s=t.uv;let a=this.getAttribute("tangent");(a===void 0||a.count!==i.count)&&(a=new mr(new Float32Array(4*i.count),4),this.setAttribute("tangent",a));const o=[],l=[],u=new Uint8Array(i.count);for(let C=0;C<i.count;C++)o[C]=new he,l[C]=new he;const f=new he,d=new he,h=new he,p=new Ze,g=new Ze,x=new Ze,m=new he,_=new he;function M(C,w,A){u[C]=u[w]=u[A]=1,f.fromBufferAttribute(i,C),d.fromBufferAttribute(i,w),h.fromBufferAttribute(i,A),p.fromBufferAttribute(s,C),g.fromBufferAttribute(s,w),x.fromBufferAttribute(s,A),d.sub(f),h.sub(f),g.sub(p),x.sub(p);const U=1/(g.x*x.y-x.x*g.y);isFinite(U)&&(m.copy(d).multiplyScalar(x.y).addScaledVector(h,-g.y).multiplyScalar(U),_.copy(h).multiplyScalar(g.x).addScaledVector(d,-x.x).multiplyScalar(U),o[C].add(m),o[w].add(m),o[A].add(m),l[C].add(_),l[w].add(_),l[A].add(_))}let T=this.groups;T.length===0&&(T=[{start:0,count:e.count}]);for(let C=0,w=T.length;C<w;++C){const A=T[C],U=A.start,P=A.count;for(let N=U,k=Math.min(e.count,U+P);N<k;N+=3)M(e.getX(N+0),e.getX(N+1),e.getX(N+2))}const S=new he,R=new he,E=new he,v=new he;function y(C){E.fromBufferAttribute(r,C),v.copy(E);const w=o[C];S.copy(w),S.sub(E.multiplyScalar(E.dot(w))).normalize(),S.lengthSq()===0&&(Math.abs(v.x)<.9?S.set(1,0,0):S.set(0,1,0),S.crossVectors(v,S).normalize()),R.crossVectors(v,w);const U=R.dot(l[C])<0?-1:1;a.setXYZW(C,S.x,S.y,S.z,U)}for(let C=0,w=i.count;C<w;++C)u[C]&&y(C);this._transformed=!0}computeVertexNormals(){const e=this.index,t=this.getAttribute("position");if(t!==void 0){let i=this.getAttribute("normal");if(i===void 0||i.count!==t.count)i=new mr(new Float32Array(t.count*3),3),this.setAttribute("normal",i);else for(let h=0,p=i.count;h<p;h++)i.setXYZ(h,0,0,0);const r=new he,s=new he,a=new he,o=new he,l=new he,u=new he,f=new he,d=new he;if(e)for(let h=0,p=e.count;h<p;h+=3){const g=e.getX(h+0),x=e.getX(h+1),m=e.getX(h+2);r.fromBufferAttribute(t,g),s.fromBufferAttribute(t,x),a.fromBufferAttribute(t,m),f.subVectors(a,s),d.subVectors(r,s),f.cross(d),o.fromBufferAttribute(i,g),l.fromBufferAttribute(i,x),u.fromBufferAttribute(i,m),o.add(f),l.add(f),u.add(f),i.setXYZ(g,o.x,o.y,o.z),i.setXYZ(x,l.x,l.y,l.z),i.setXYZ(m,u.x,u.y,u.z)}else for(let h=0,p=t.count;h<p;h+=3)r.fromBufferAttribute(t,h+0),s.fromBufferAttribute(t,h+1),a.fromBufferAttribute(t,h+2),f.subVectors(a,s),d.subVectors(r,s),f.cross(d),i.setXYZ(h+0,f.x,f.y,f.z),i.setXYZ(h+1,f.x,f.y,f.z),i.setXYZ(h+2,f.x,f.y,f.z);this.normalizeNormals(),i.needsUpdate=!0}}normalizeNormals(){const e=this.attributes.normal;for(let t=0,i=e.count;t<i;t++)tr.fromBufferAttribute(e,t),tr.normalize(),e.setXYZ(t,tr.x,tr.y,tr.z)}toNonIndexed(){function e(o,l){const u=o.array,f=o.itemSize,d=o.normalized,h=new u.constructor(l.length*f);let p=0,g=0;for(let x=0,m=l.length;x<m;x++){o.isInterleavedBufferAttribute?p=l[x]*o.data.stride+o.offset:p=l[x]*f;for(let _=0;_<f;_++)h[g++]=u[p++]}return new mr(h,f,d)}if(this.index===null)return wt("BufferGeometry.toNonIndexed(): BufferGeometry is already non-indexed."),this;const t=new Zn,i=this.index.array,r=this.attributes;for(const o in r){const l=r[o],u=e(l,i);t.setAttribute(o,u)}const s=this.morphAttributes;for(const o in s){const l=[],u=s[o];for(let f=0,d=u.length;f<d;f++){const h=u[f],p=e(h,i);l.push(p)}t.morphAttributes[o]=l}t.morphTargetsRelative=this.morphTargetsRelative;const a=this.groups;for(let o=0,l=a.length;o<l;o++){const u=a[o];t.addGroup(u.start,u.count,u.materialIndex)}return t}toJSON(){const e={metadata:{version:4.7,type:"BufferGeometry",generator:"BufferGeometry.toJSON"}};if(e.uuid=this.uuid,e.type=this.parameters!==void 0&&this._transformed===!0?"BufferGeometry":this.type,e.name=this.name,Object.keys(this.userData).length>0&&(e.userData=this.userData),this.parameters!==void 0&&this._transformed!==!0){const l=this.parameters;for(const u in l)l[u]!==void 0&&(e[u]=l[u]);return e}e.data={attributes:{}};const t=this.index;t!==null&&(e.data.index={type:t.array.constructor.name,array:Array.prototype.slice.call(t.array)});const i=this.attributes;for(const l in i){const u=i[l];e.data.attributes[l]=u.toJSON(e.data)}const r={};let s=!1;for(const l in this.morphAttributes){const u=this.morphAttributes[l],f=[];for(let d=0,h=u.length;d<h;d++){const p=u[d];f.push(p.toJSON(e.data))}f.length>0&&(r[l]=f,s=!0)}s&&(e.data.morphAttributes=r,e.data.morphTargetsRelative=this.morphTargetsRelative);const a=this.groups;a.length>0&&(e.data.groups=JSON.parse(JSON.stringify(a)));const o=this.boundingSphere;return o!==null&&(e.data.boundingSphere=o.toJSON()),e}clone(){return new this.constructor().copy(this)}copy(e){this.index=null,this.attributes={},this.morphAttributes={},this.groups=[],this.boundingBox=null,this.boundingSphere=null;const t={};this.name=e.name;const i=e.index;i!==null&&this.setIndex(i.clone());const r=e.attributes;for(const u in r){const f=r[u];this.setAttribute(u,f.clone(t))}const s=e.morphAttributes;for(const u in s){const f=[],d=s[u];for(let h=0,p=d.length;h<p;h++)f.push(d[h].clone(t));this.morphAttributes[u]=f}this.morphTargetsRelative=e.morphTargetsRelative;const a=e.groups;for(let u=0,f=a.length;u<f;u++){const d=a[u];this.addGroup(d.start,d.count,d.materialIndex)}const o=e.boundingBox;o!==null&&(this.boundingBox=o.clone());const l=e.boundingSphere;return l!==null&&(this.boundingSphere=l.clone()),this.drawRange.start=e.drawRange.start,this.drawRange.count=e.drawRange.count,this.userData=e.userData,this._transformed=e._transformed,this}dispose(){this.dispatchEvent({type:"dispose"})}}class BM{constructor(e,t){this.isInterleavedBuffer=!0,this.array=e,this.stride=t,this.count=e!==void 0?e.length/t:0,this.usage=qv,this.updateRanges=[],this.version=0,this.uuid=ws()}onUploadCallback(){}set needsUpdate(e){e===!0&&this.version++}setUsage(e){return this.usage=e,this}addUpdateRange(e,t){this.updateRanges.push({start:e,count:t})}clearUpdateRanges(){this.updateRanges.length=0}copy(e){return this.array=new e.array.constructor(e.array),this.count=e.count,this.stride=e.stride,this.usage=e.usage,this}copyAt(e,t,i){e*=this.stride,i*=t.stride;for(let r=0,s=this.stride;r<s;r++)this.array[e+r]=t.array[i+r];return this}set(e,t=0){return this.array.set(e,t),this}clone(e){e.arrayBuffers===void 0&&(e.arrayBuffers={});const t=Yh(this.array);e.arrayBuffers[t]===void 0&&(e.arrayBuffers[t]=this.array.slice(0).buffer);const i=new this.array.constructor(e.arrayBuffers[t]),r=new this.constructor(i,this.stride);return r.setUsage(this.usage),r}onUpload(e){return this.onUploadCallback=e,this}toJSON(e){e.arrayBuffers===void 0&&(e.arrayBuffers={});const t=Yh(this.array);e.arrayBuffers[t]===void 0&&(e.arrayBuffers[t]=Array.from(new Uint32Array(this.array.slice(0).buffer)));const i={uuid:this.uuid,buffer:t,type:this.array.constructor.name,stride:this.stride};return i.usage=this.usage,i}}function Yh(n){return n.buffer._uuid===void 0&&(n.buffer._uuid=ws()),n.byteOffset===0&&n.byteLength===n.buffer.byteLength?n.buffer._uuid:n.buffer._uuid+":"+n.byteOffset+":"+n.byteLength}const Qn=new he;class Sc{constructor(e,t,i,r=!1){this.isInterleavedBufferAttribute=!0,this.name="",this.data=e,this.itemSize=t,this.offset=i,this.normalized=r,this._normalizationScale=e!==void 0?Oc(e.array):void 0}get count(){return this.data.count}get array(){return this.data.array}set needsUpdate(e){this.data.needsUpdate=e}applyMatrix4(e){for(let t=0,i=this.data.count;t<i;t++)Qn.fromBufferAttribute(this,t),Qn.applyMatrix4(e),this.setXYZ(t,Qn.x,Qn.y,Qn.z);return this}applyNormalMatrix(e){for(let t=0,i=this.count;t<i;t++)Qn.fromBufferAttribute(this,t),Qn.applyNormalMatrix(e),this.setXYZ(t,Qn.x,Qn.y,Qn.z);return this}transformDirection(e){for(let t=0,i=this.count;t<i;t++)Qn.fromBufferAttribute(this,t),Qn.transformDirection(e),this.setXYZ(t,Qn.x,Qn.y,Qn.z);return this}getComponent(e,t){let i=this.array[e*this.data.stride+this.offset+t];return this.normalized&&(i=this._denormalize(i)),i}setComponent(e,t,i){return this.normalized&&(i=this._normalize(i)),this.data.array[e*this.data.stride+this.offset+t]=i,this}setX(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset]=t,this}setY(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset+1]=t,this}setZ(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset+2]=t,this}setW(e,t){return this.normalized&&(t=this._normalize(t)),this.data.array[e*this.data.stride+this.offset+3]=t,this}getX(e){let t=this.data.array[e*this.data.stride+this.offset];return this.normalized&&(t=this._denormalize(t)),t}getY(e){let t=this.data.array[e*this.data.stride+this.offset+1];return this.normalized&&(t=this._denormalize(t)),t}getZ(e){let t=this.data.array[e*this.data.stride+this.offset+2];return this.normalized&&(t=this._denormalize(t)),t}getW(e){let t=this.data.array[e*this.data.stride+this.offset+3];return this.normalized&&(t=this._denormalize(t)),t}setXY(e,t,i){return e=e*this.data.stride+this.offset,this.normalized&&(t=this._normalize(t),i=this._normalize(i)),this.data.array[e+0]=t,this.data.array[e+1]=i,this}setXYZ(e,t,i,r){return e=e*this.data.stride+this.offset,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r)),this.data.array[e+0]=t,this.data.array[e+1]=i,this.data.array[e+2]=r,this}setXYZW(e,t,i,r,s){return e=e*this.data.stride+this.offset,this.normalized&&(t=this._normalize(t),i=this._normalize(i),r=this._normalize(r),s=this._normalize(s)),this.data.array[e+0]=t,this.data.array[e+1]=i,this.data.array[e+2]=r,this.data.array[e+3]=s,this}clone(e){if(e===void 0){yc("InterleavedBufferAttribute.clone(): Cloning an interleaved buffer attribute will de-interleave buffer data.");const t=[];for(let i=0;i<this.count;i++){const r=i*this.data.stride+this.offset;for(let s=0;s<this.itemSize;s++)t.push(this.data.array[r+s])}return new mr(new this.array.constructor(t),this.itemSize,this.normalized)}else return e.interleavedBuffers===void 0&&(e.interleavedBuffers={}),e.interleavedBuffers[this.data.uuid]===void 0&&(e.interleavedBuffers[this.data.uuid]=this.data.clone(e)),new Sc(e.interleavedBuffers[this.data.uuid],this.itemSize,this.offset,this.normalized)}toJSON(e){if(e===void 0){yc("InterleavedBufferAttribute.toJSON(): Serializing an interleaved buffer attribute will de-interleave buffer data.");const t=[];for(let i=0;i<this.count;i++){const r=i*this.data.stride+this.offset;for(let s=0;s<this.itemSize;s++)t.push(this.data.array[r+s])}return{itemSize:this.itemSize,type:this.array.constructor.name,array:t,normalized:this.normalized}}else return e.interleavedBuffers===void 0&&(e.interleavedBuffers={}),e.interleavedBuffers[this.data.uuid]===void 0&&(e.interleavedBuffers[this.data.uuid]=this.data.toJSON(e)),{isInterleavedBufferAttribute:!0,itemSize:this.itemSize,data:this.data.uuid,offset:this.offset,normalized:this.normalized}}_denormalize(e){const t=this._normalizationScale;return t!==void 0?Math.max(e/t,-1):Jv(e,this.data.array)}_normalize(e){const t=this._normalizationScale;return t!==void 0?Math.round(e*t):Zv(e,this.data.array)}}const bu=new he,GM=new he,HM=new Et;class os{constructor(e=new he(1,0,0),t=0){this.isPlane=!0,this.normal=e,this.constant=t}set(e,t){return this.normal.copy(e),this.constant=t,this}setComponents(e,t,i,r){return this.normal.set(e,t,i),this.constant=r,this}setFromNormalAndCoplanarPoint(e,t){return this.normal.copy(e),this.constant=-t.dot(this.normal),this}setFromCoplanarPoints(e,t,i){const r=bu.subVectors(i,t).cross(GM.subVectors(e,t)).normalize();return this.setFromNormalAndCoplanarPoint(r,e),this}copy(e){return this.normal.copy(e.normal),this.constant=e.constant,this}normalize(){const e=1/this.normal.length();return this.normal.multiplyScalar(e),this.constant*=e,this}negate(){return this.constant*=-1,this.normal.negate(),this}distanceToPoint(e){return this.normal.dot(e)+this.constant}distanceToSphere(e){return this.distanceToPoint(e.center)-e.radius}projectPoint(e,t){return t.copy(e).addScaledVector(this.normal,-this.distanceToPoint(e))}intersectLine(e,t,i=!0){const r=e.delta(bu),s=this.normal.dot(r);if(s===0)return this.distanceToPoint(e.start)===0?t.copy(e.start):null;const a=-(e.start.dot(this.normal)+this.constant)/s;return i===!0&&(a<0||a>1)?null:t.copy(e.start).addScaledVector(r,a)}intersectsLine(e){const t=this.distanceToPoint(e.start),i=this.distanceToPoint(e.end);return t<0&&i>0||i<0&&t>0}intersectsBox(e){return e.intersectsPlane(this)}intersectsSphere(e){return e.intersectsPlane(this)}coplanarPoint(e){return e.copy(this.normal).multiplyScalar(-this.constant)}applyMatrix4(e,t){const i=t||HM.getNormalMatrix(e),r=this.coplanarPoint(bu).applyMatrix4(e),s=this.normal.applyMatrix3(i).normalize();return this.constant=-r.dot(s),this}translate(e){return this.constant-=e.dot(this.normal),this}equals(e){return e.normal.equals(this.normal)&&e.constant===this.constant}clone(){return new this.constructor().copy(this)}toJSON(){return{normal:this.normal.toArray(),constant:this.constant}}fromJSON(e){return this.normal.fromArray(e.normal),this.constant=e.constant,this}}let VM=0;class Ts extends na{constructor(){super(),this.isMaterial=!0,Object.defineProperty(this,"id",{value:VM++}),this.uuid=ws(),this.name="",this.type="Material",this.blending=To,this.side=Zs,this.vertexColors=!1,this.opacity=1,this.transparent=!1,this.alphaHash=!1,this.blendSrc=Cd,this.blendDst=Cv,this.blendEquation=Os,this.blendSrcAlpha=null,this.blendDstAlpha=null,this.blendEquationAlpha=null,this.blendColor=new Pt(0,0,0),this.blendAlpha=0,this.depthFunc=zo,this.depthTest=!0,this.depthWrite=!0,this.stencilWriteMask=255,this.stencilFunc=dM,this.stencilRef=0,this.stencilFuncMask=255,this.stencilFail=tu,this.stencilZFail=tu,this.stencilZPass=tu,this.stencilWrite=!1,this.clippingPlanes=null,this.clipIntersection=!1,this.clipShadows=!1,this.shadowSide=null,this.colorWrite=!0,this.precision=null,this.polygonOffset=!1,this.polygonOffsetFactor=0,this.polygonOffsetUnits=0,this.dithering=!1,this.alphaToCoverage=!1,this.premultipliedAlpha=!1,this.forceSinglePass=!1,this.allowOverride=!0,this.visible=!0,this.toneMapped=!0,this.userData={},this.version=0,this._alphaTest=0}get alphaTest(){return this._alphaTest}set alphaTest(e){this._alphaTest>0!=e>0&&this.version++,this._alphaTest=e}onBeforeRender(){}onBeforeCompile(){}customProgramCacheKey(){return this.onBeforeCompile.toString()}setValues(e){if(e!==void 0)for(const t in e){const i=e[t];if(i===void 0){wt(`Material: parameter '${t}' has value of undefined.`);continue}const r=this[t];if(r===void 0){wt(`Material: '${t}' is not a property of THREE.${this.type}.`);continue}r&&r.isColor?r.set(i):r&&r.isVector2&&i&&i.isVector2||r&&r.isEuler&&i&&i.isEuler||r&&r.isVector3&&i&&i.isVector3?r.copy(i):this[t]=i}}toJSON(e){const t=e===void 0||typeof e=="string";t&&(e={textures:{},images:{}});const i={metadata:{version:4.7,type:"Material",generator:"Material.toJSON"}};i.uuid=this.uuid,i.type=this.type,i.blending=this.blending,i.side=this.side,i.shadowSide=this.shadowSide,i.vertexColors=this.vertexColors,i.opacity=this.opacity,i.transparent=this.transparent,i.blendSrc=this.blendSrc,i.blendDst=this.blendDst,i.blendEquation=this.blendEquation,i.blendSrcAlpha=this.blendSrcAlpha,i.blendDstAlpha=this.blendDstAlpha,i.blendEquationAlpha=this.blendEquationAlpha,i.blendColor=this.blendColor.getHex(),i.blendAlpha=this.blendAlpha,i.depthFunc=this.depthFunc,i.depthTest=this.depthTest,i.depthWrite=this.depthWrite,i.colorWrite=this.colorWrite,i.clipIntersection=this.clipIntersection,i.clipShadows=this.clipShadows,i.stencilWriteMask=this.stencilWriteMask,i.stencilFunc=this.stencilFunc,i.stencilRef=this.stencilRef,i.stencilFuncMask=this.stencilFuncMask,i.stencilFail=this.stencilFail,i.stencilZFail=this.stencilZFail,i.stencilZPass=this.stencilZPass,i.stencilWrite=this.stencilWrite,i.polygonOffset=this.polygonOffset,i.polygonOffsetFactor=this.polygonOffsetFactor,i.polygonOffsetUnits=this.polygonOffsetUnits,i.dithering=this.dithering,i.alphaTest=this.alphaTest,i.alphaHash=this.alphaHash,i.alphaToCoverage=this.alphaToCoverage,i.premultipliedAlpha=this.premultipliedAlpha,i.forceSinglePass=this.forceSinglePass,i.allowOverride=this.allowOverride,i.visible=this.visible,i.toneMapped=this.toneMapped,i.name=this.name,this.color&&this.color.isColor&&(i.color=this.color.getHex()),this.roughness!==void 0&&(i.roughness=this.roughness),this.metalness!==void 0&&(i.metalness=this.metalness),this.sheen!==void 0&&(i.sheen=this.sheen),this.sheenColor&&this.sheenColor.isColor&&(i.sheenColor=this.sheenColor.getHex()),this.sheenRoughness!==void 0&&(i.sheenRoughness=this.sheenRoughness),this.emissive&&this.emissive.isColor&&(i.emissive=this.emissive.getHex()),this.emissiveIntensity!==void 0&&(i.emissiveIntensity=this.emissiveIntensity),this.specular&&this.specular.isColor&&(i.specular=this.specular.getHex()),this.specularIntensity!==void 0&&(i.specularIntensity=this.specularIntensity),this.specularColor&&this.specularColor.isColor&&(i.specularColor=this.specularColor.getHex()),this.shininess!==void 0&&(i.shininess=this.shininess),this.clearcoat!==void 0&&(i.clearcoat=this.clearcoat),this.clearcoatRoughness!==void 0&&(i.clearcoatRoughness=this.clearcoatRoughness),this.diffuseRoughness!==void 0&&(i.diffuseRoughness=this.diffuseRoughness),this.diffuseRoughnessMap&&this.diffuseRoughnessMap.isTexture&&(i.diffuseRoughnessMap=this.diffuseRoughnessMap.toJSON(e).uuid),this.clearcoatMap&&this.clearcoatMap.isTexture&&(i.clearcoatMap=this.clearcoatMap.toJSON(e).uuid),this.clearcoatRoughnessMap&&this.clearcoatRoughnessMap.isTexture&&(i.clearcoatRoughnessMap=this.clearcoatRoughnessMap.toJSON(e).uuid),this.clearcoatNormalMap&&this.clearcoatNormalMap.isTexture&&(i.clearcoatNormalMap=this.clearcoatNormalMap.toJSON(e).uuid,i.clearcoatNormalScale=this.clearcoatNormalScale.toArray()),this.sheenColorMap&&this.sheenColorMap.isTexture&&(i.sheenColorMap=this.sheenColorMap.toJSON(e).uuid),this.sheenRoughnessMap&&this.sheenRoughnessMap.isTexture&&(i.sheenRoughnessMap=this.sheenRoughnessMap.toJSON(e).uuid),this.dispersion!==void 0&&(i.dispersion=this.dispersion),this.retroreflectivity!==void 0&&(i.retroreflectivity=this.retroreflectivity),this.iridescence!==void 0&&(i.iridescence=this.iridescence),this.iridescenceIOR!==void 0&&(i.iridescenceIOR=this.iridescenceIOR),this.iridescenceThicknessMinimum!==void 0&&(i.iridescenceThicknessMinimum=this.iridescenceThicknessMinimum),this.iridescenceThicknessMaximum!==void 0&&(i.iridescenceThicknessMaximum=this.iridescenceThicknessMaximum),this.iridescenceMap&&this.iridescenceMap.isTexture&&(i.iridescenceMap=this.iridescenceMap.toJSON(e).uuid),this.iridescenceThicknessMap&&this.iridescenceThicknessMap.isTexture&&(i.iridescenceThicknessMap=this.iridescenceThicknessMap.toJSON(e).uuid),this.anisotropy!==void 0&&(i.anisotropy=this.anisotropy),this.anisotropyRotation!==void 0&&(i.anisotropyRotation=this.anisotropyRotation),this.anisotropyMap&&this.anisotropyMap.isTexture&&(i.anisotropyMap=this.anisotropyMap.toJSON(e).uuid),this.map&&this.map.isTexture&&(i.map=this.map.toJSON(e).uuid),this.matcap&&this.matcap.isTexture&&(i.matcap=this.matcap.toJSON(e).uuid),this.alphaMap&&this.alphaMap.isTexture&&(i.alphaMap=this.alphaMap.toJSON(e).uuid),this.lightMap&&this.lightMap.isTexture&&(i.lightMap=this.lightMap.toJSON(e).uuid,i.lightMapIntensity=this.lightMapIntensity),this.aoMap&&this.aoMap.isTexture&&(i.aoMap=this.aoMap.toJSON(e).uuid,i.aoMapIntensity=this.aoMapIntensity),this.bumpMap&&this.bumpMap.isTexture&&(i.bumpMap=this.bumpMap.toJSON(e).uuid,i.bumpScale=this.bumpScale),this.normalMap&&this.normalMap.isTexture&&(i.normalMap=this.normalMap.toJSON(e).uuid,i.normalMapType=this.normalMapType,i.normalScale=this.normalScale.toArray()),this.displacementMap&&this.displacementMap.isTexture&&(i.displacementMap=this.displacementMap.toJSON(e).uuid,i.displacementScale=this.displacementScale,i.displacementBias=this.displacementBias),this.roughnessMap&&this.roughnessMap.isTexture&&(i.roughnessMap=this.roughnessMap.toJSON(e).uuid),this.metalnessMap&&this.metalnessMap.isTexture&&(i.metalnessMap=this.metalnessMap.toJSON(e).uuid),this.emissiveMap&&this.emissiveMap.isTexture&&(i.emissiveMap=this.emissiveMap.toJSON(e).uuid),this.specularMap&&this.specularMap.isTexture&&(i.specularMap=this.specularMap.toJSON(e).uuid),this.specularIntensityMap&&this.specularIntensityMap.isTexture&&(i.specularIntensityMap=this.specularIntensityMap.toJSON(e).uuid),this.specularColorMap&&this.specularColorMap.isTexture&&(i.specularColorMap=this.specularColorMap.toJSON(e).uuid),this.envMap&&this.envMap.isTexture&&(i.envMap=this.envMap.toJSON(e).uuid,this.combine!==void 0&&(i.combine=this.combine)),this.envMapRotation!==void 0&&(i.envMapRotation=this.envMapRotation.toArray()),this.envMapIntensity!==void 0&&(i.envMapIntensity=this.envMapIntensity),this.reflectivity!==void 0&&(i.reflectivity=this.reflectivity),this.refractionRatio!==void 0&&(i.refractionRatio=this.refractionRatio),this.gradientMap&&this.gradientMap.isTexture&&(i.gradientMap=this.gradientMap.toJSON(e).uuid),this.transmission!==void 0&&(i.transmission=this.transmission),this.transmissionMap&&this.transmissionMap.isTexture&&(i.transmissionMap=this.transmissionMap.toJSON(e).uuid),this.thickness!==void 0&&(i.thickness=this.thickness),this.thicknessMap&&this.thicknessMap.isTexture&&(i.thicknessMap=this.thicknessMap.toJSON(e).uuid),this.attenuationDistance!==void 0&&(i.attenuationDistance=this.attenuationDistance),this.attenuationColor!==void 0&&(i.attenuationColor=this.attenuationColor.getHex()),this.size!==void 0&&(i.size=this.size),this.sizeAttenuation!==void 0&&(i.sizeAttenuation=this.sizeAttenuation),Array.isArray(this.clippingPlanes)&&this.clippingPlanes.length>0&&(i.clippingPlanes=this.clippingPlanes.map(s=>s.toJSON())),this.rotation!==void 0&&(i.rotation=this.rotation),this.depthPacking!==void 0&&(i.depthPacking=this.depthPacking),this.linewidth!==void 0&&(i.linewidth=this.linewidth),this.linecap!==void 0&&(i.linecap=this.linecap),this.linejoin!==void 0&&(i.linejoin=this.linejoin),this.dashSize!==void 0&&(i.dashSize=this.dashSize),this.gapSize!==void 0&&(i.gapSize=this.gapSize),this.scale!==void 0&&(i.scale=this.scale),this.wireframe!==void 0&&(i.wireframe=this.wireframe),this.wireframeLinewidth!==void 0&&(i.wireframeLinewidth=this.wireframeLinewidth),this.wireframeLinecap!==void 0&&(i.wireframeLinecap=this.wireframeLinecap),this.wireframeLinejoin!==void 0&&(i.wireframeLinejoin=this.wireframeLinejoin),this.flatShading!==void 0&&(i.flatShading=this.flatShading),this.fog!==void 0&&(i.fog=this.fog),Object.keys(this.userData).length>0&&(i.userData=this.userData);function r(s){const a=[];for(const o in s){const l=s[o];delete l.metadata,a.push(l)}return a}if(t){const s=r(e.textures),a=r(e.images);s.length>0&&(i.textures=s),a.length>0&&(i.images=a)}return i}fromJSON(e,t){if(e.uuid!==void 0&&(this.uuid=e.uuid),e.name!==void 0&&(this.name=e.name),e.color!==void 0&&this.color!==void 0&&this.color.setHex(e.color),e.roughness!==void 0&&(this.roughness=e.roughness),e.metalness!==void 0&&(this.metalness=e.metalness),e.sheen!==void 0&&(this.sheen=e.sheen),e.sheenColor!==void 0&&(this.sheenColor=new Pt().setHex(e.sheenColor)),e.sheenRoughness!==void 0&&(this.sheenRoughness=e.sheenRoughness),e.emissive!==void 0&&this.emissive!==void 0&&this.emissive.setHex(e.emissive),e.specular!==void 0&&this.specular!==void 0&&this.specular.setHex(e.specular),e.specularIntensity!==void 0&&(this.specularIntensity=e.specularIntensity),e.specularColor!==void 0&&this.specularColor!==void 0&&this.specularColor.setHex(e.specularColor),e.shininess!==void 0&&(this.shininess=e.shininess),e.clearcoat!==void 0&&(this.clearcoat=e.clearcoat),e.clearcoatRoughness!==void 0&&(this.clearcoatRoughness=e.clearcoatRoughness),e.diffuseRoughness!==void 0&&(this.diffuseRoughness=e.diffuseRoughness),e.dispersion!==void 0&&(this.dispersion=e.dispersion),e.retroreflectivity!==void 0&&(this.retroreflectivity=e.retroreflectivity),e.iridescence!==void 0&&(this.iridescence=e.iridescence),e.iridescenceIOR!==void 0&&(this.iridescenceIOR=e.iridescenceIOR),e.iridescenceThicknessMinimum!==void 0&&(this.iridescenceThicknessMinimum=e.iridescenceThicknessMinimum),e.iridescenceThicknessMaximum!==void 0&&(this.iridescenceThicknessMaximum=e.iridescenceThicknessMaximum),e.iridescenceThicknessRange!==void 0&&(this.iridescenceThicknessMinimum=e.iridescenceThicknessRange[0],this.iridescenceThicknessMaximum=e.iridescenceThicknessRange[1]),e.transmission!==void 0&&(this.transmission=e.transmission),e.thickness!==void 0&&(this.thickness=e.thickness),e.attenuationDistance!==void 0&&(this.attenuationDistance=e.attenuationDistance===null?1/0:e.attenuationDistance),e.attenuationColor!==void 0&&this.attenuationColor!==void 0&&this.attenuationColor.setHex(e.attenuationColor),e.anisotropy!==void 0&&(this.anisotropy=e.anisotropy),e.anisotropyRotation!==void 0&&(this.anisotropyRotation=e.anisotropyRotation),e.fog!==void 0&&(this.fog=e.fog),e.flatShading!==void 0&&(this.flatShading=e.flatShading),e.blending!==void 0&&(this.blending=e.blending),e.combine!==void 0&&(this.combine=e.combine),e.side!==void 0&&(this.side=e.side),e.shadowSide!==void 0&&(this.shadowSide=e.shadowSide),e.opacity!==void 0&&(this.opacity=e.opacity),e.transparent!==void 0&&(this.transparent=e.transparent),e.alphaTest!==void 0&&(this.alphaTest=e.alphaTest),e.alphaHash!==void 0&&(this.alphaHash=e.alphaHash),e.depthFunc!==void 0&&(this.depthFunc=e.depthFunc),e.depthTest!==void 0&&(this.depthTest=e.depthTest),e.depthWrite!==void 0&&(this.depthWrite=e.depthWrite),e.colorWrite!==void 0&&(this.colorWrite=e.colorWrite),e.clippingPlanes!==void 0&&(this.clippingPlanes=e.clippingPlanes.map(i=>new os().fromJSON(i))),e.clipIntersection!==void 0&&(this.clipIntersection=e.clipIntersection),e.clipShadows!==void 0&&(this.clipShadows=e.clipShadows),e.depthPacking!==void 0&&(this.depthPacking=e.depthPacking),e.blendSrc!==void 0&&(this.blendSrc=e.blendSrc),e.blendDst!==void 0&&(this.blendDst=e.blendDst),e.blendEquation!==void 0&&(this.blendEquation=e.blendEquation),e.blendSrcAlpha!==void 0&&(this.blendSrcAlpha=e.blendSrcAlpha),e.blendDstAlpha!==void 0&&(this.blendDstAlpha=e.blendDstAlpha),e.blendEquationAlpha!==void 0&&(this.blendEquationAlpha=e.blendEquationAlpha),e.blendColor!==void 0&&this.blendColor!==void 0&&this.blendColor.setHex(e.blendColor),e.blendAlpha!==void 0&&(this.blendAlpha=e.blendAlpha),e.stencilWriteMask!==void 0&&(this.stencilWriteMask=e.stencilWriteMask),e.stencilFunc!==void 0&&(this.stencilFunc=e.stencilFunc),e.stencilRef!==void 0&&(this.stencilRef=e.stencilRef),e.stencilFuncMask!==void 0&&(this.stencilFuncMask=e.stencilFuncMask),e.stencilFail!==void 0&&(this.stencilFail=e.stencilFail),e.stencilZFail!==void 0&&(this.stencilZFail=e.stencilZFail),e.stencilZPass!==void 0&&(this.stencilZPass=e.stencilZPass),e.stencilWrite!==void 0&&(this.stencilWrite=e.stencilWrite),e.wireframe!==void 0&&(this.wireframe=e.wireframe),e.wireframeLinewidth!==void 0&&(this.wireframeLinewidth=e.wireframeLinewidth),e.wireframeLinecap!==void 0&&(this.wireframeLinecap=e.wireframeLinecap),e.wireframeLinejoin!==void 0&&(this.wireframeLinejoin=e.wireframeLinejoin),e.rotation!==void 0&&(this.rotation=e.rotation),e.linewidth!==void 0&&(this.linewidth=e.linewidth),e.linecap!==void 0&&(this.linecap=e.linecap),e.linejoin!==void 0&&(this.linejoin=e.linejoin),e.dashSize!==void 0&&(this.dashSize=e.dashSize),e.gapSize!==void 0&&(this.gapSize=e.gapSize),e.scale!==void 0&&(this.scale=e.scale),e.polygonOffset!==void 0&&(this.polygonOffset=e.polygonOffset),e.polygonOffsetFactor!==void 0&&(this.polygonOffsetFactor=e.polygonOffsetFactor),e.polygonOffsetUnits!==void 0&&(this.polygonOffsetUnits=e.polygonOffsetUnits),e.dithering!==void 0&&(this.dithering=e.dithering),e.alphaToCoverage!==void 0&&(this.alphaToCoverage=e.alphaToCoverage),e.premultipliedAlpha!==void 0&&(this.premultipliedAlpha=e.premultipliedAlpha),e.forceSinglePass!==void 0&&(this.forceSinglePass=e.forceSinglePass),e.allowOverride!==void 0&&(this.allowOverride=e.allowOverride),e.visible!==void 0&&(this.visible=e.visible),e.toneMapped!==void 0&&(this.toneMapped=e.toneMapped),e.userData!==void 0&&(this.userData=e.userData),e.vertexColors!==void 0&&(typeof e.vertexColors=="number"?this.vertexColors=e.vertexColors>0:this.vertexColors=e.vertexColors),e.size!==void 0&&(this.size=e.size),e.sizeAttenuation!==void 0&&(this.sizeAttenuation=e.sizeAttenuation),e.map!==void 0&&(this.map=t[e.map]||null),e.matcap!==void 0&&(this.matcap=t[e.matcap]||null),e.alphaMap!==void 0&&(this.alphaMap=t[e.alphaMap]||null),e.bumpMap!==void 0&&(this.bumpMap=t[e.bumpMap]||null),e.bumpScale!==void 0&&(this.bumpScale=e.bumpScale),e.normalMap!==void 0&&(this.normalMap=t[e.normalMap]||null),e.normalMapType!==void 0&&(this.normalMapType=e.normalMapType),e.normalScale!==void 0){let i=e.normalScale;Array.isArray(i)===!1&&(i=[i,i]),this.normalScale=new Ze().fromArray(i)}return e.displacementMap!==void 0&&(this.displacementMap=t[e.displacementMap]||null),e.displacementScale!==void 0&&(this.displacementScale=e.displacementScale),e.displacementBias!==void 0&&(this.displacementBias=e.displacementBias),e.roughnessMap!==void 0&&(this.roughnessMap=t[e.roughnessMap]||null),e.metalnessMap!==void 0&&(this.metalnessMap=t[e.metalnessMap]||null),e.emissiveMap!==void 0&&(this.emissiveMap=t[e.emissiveMap]||null),e.emissiveIntensity!==void 0&&(this.emissiveIntensity=e.emissiveIntensity),e.specularMap!==void 0&&(this.specularMap=t[e.specularMap]||null),e.specularIntensityMap!==void 0&&(this.specularIntensityMap=t[e.specularIntensityMap]||null),e.specularColorMap!==void 0&&(this.specularColorMap=t[e.specularColorMap]||null),e.envMap!==void 0&&(this.envMap=t[e.envMap]||null),e.envMapRotation!==void 0&&this.envMapRotation.fromArray(e.envMapRotation),e.envMapIntensity!==void 0&&(this.envMapIntensity=e.envMapIntensity),e.reflectivity!==void 0&&(this.reflectivity=e.reflectivity),e.refractionRatio!==void 0&&(this.refractionRatio=e.refractionRatio),e.lightMap!==void 0&&(this.lightMap=t[e.lightMap]||null),e.lightMapIntensity!==void 0&&(this.lightMapIntensity=e.lightMapIntensity),e.aoMap!==void 0&&(this.aoMap=t[e.aoMap]||null),e.aoMapIntensity!==void 0&&(this.aoMapIntensity=e.aoMapIntensity),e.gradientMap!==void 0&&(this.gradientMap=t[e.gradientMap]||null),e.clearcoatMap!==void 0&&(this.clearcoatMap=t[e.clearcoatMap]||null),e.clearcoatRoughnessMap!==void 0&&(this.clearcoatRoughnessMap=t[e.clearcoatRoughnessMap]||null),e.clearcoatNormalMap!==void 0&&(this.clearcoatNormalMap=t[e.clearcoatNormalMap]||null),e.clearcoatNormalScale!==void 0&&(this.clearcoatNormalScale=new Ze().fromArray(e.clearcoatNormalScale)),e.diffuseRoughnessMap!==void 0&&(this.diffuseRoughnessMap=t[e.diffuseRoughnessMap]||null),e.iridescenceMap!==void 0&&(this.iridescenceMap=t[e.iridescenceMap]||null),e.iridescenceThicknessMap!==void 0&&(this.iridescenceThicknessMap=t[e.iridescenceThicknessMap]||null),e.transmissionMap!==void 0&&(this.transmissionMap=t[e.transmissionMap]||null),e.thicknessMap!==void 0&&(this.thicknessMap=t[e.thicknessMap]||null),e.anisotropyMap!==void 0&&(this.anisotropyMap=t[e.anisotropyMap]||null),e.sheenColorMap!==void 0&&(this.sheenColorMap=t[e.sheenColorMap]||null),e.sheenRoughnessMap!==void 0&&(this.sheenRoughnessMap=t[e.sheenRoughnessMap]||null),this}clone(){return new this.constructor().copy(this)}copy(e){this.name=e.name,this.blending=e.blending,this.side=e.side,this.vertexColors=e.vertexColors,this.opacity=e.opacity,this.transparent=e.transparent,this.blendSrc=e.blendSrc,this.blendDst=e.blendDst,this.blendEquation=e.blendEquation,this.blendSrcAlpha=e.blendSrcAlpha,this.blendDstAlpha=e.blendDstAlpha,this.blendEquationAlpha=e.blendEquationAlpha,this.blendColor.copy(e.blendColor),this.blendAlpha=e.blendAlpha,this.depthFunc=e.depthFunc,this.depthTest=e.depthTest,this.depthWrite=e.depthWrite,this.stencilWriteMask=e.stencilWriteMask,this.stencilFunc=e.stencilFunc,this.stencilRef=e.stencilRef,this.stencilFuncMask=e.stencilFuncMask,this.stencilFail=e.stencilFail,this.stencilZFail=e.stencilZFail,this.stencilZPass=e.stencilZPass,this.stencilWrite=e.stencilWrite;const t=e.clippingPlanes;let i=null;if(t!==null){const r=t.length;i=new Array(r);for(let s=0;s!==r;++s)i[s]=t[s].clone()}return this.clippingPlanes=i,this.clipIntersection=e.clipIntersection,this.clipShadows=e.clipShadows,this.shadowSide=e.shadowSide,this.colorWrite=e.colorWrite,this.precision=e.precision,this.polygonOffset=e.polygonOffset,this.polygonOffsetFactor=e.polygonOffsetFactor,this.polygonOffsetUnits=e.polygonOffsetUnits,this.dithering=e.dithering,this.alphaTest=e.alphaTest,this.alphaHash=e.alphaHash,this.alphaToCoverage=e.alphaToCoverage,this.premultipliedAlpha=e.premultipliedAlpha,this.forceSinglePass=e.forceSinglePass,this.allowOverride=e.allowOverride,this.visible=e.visible,this.toneMapped=e.toneMapped,this.userData=JSON.parse(JSON.stringify(e.userData)),this}dispose(){this.dispatchEvent({type:"dispose"})}set needsUpdate(e){e===!0&&this.version++}}class n0 extends Ts{constructor(e){super(),this.isSpriteMaterial=!0,this.type="SpriteMaterial",this.color=new Pt(16777215),this.map=null,this.alphaMap=null,this.rotation=0,this.sizeAttenuation=!0,this.transparent=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.rotation=e.rotation,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}}let pa;const lo=new he,ma=new he,va=new he,ga=new Ze,co=new Ze,i0=new Yt,gl=new he,uo=new he,_l=new he,Jh=new Ze,wu=new Ze,Zh=new Ze;class WM extends bn{constructor(e=new n0){if(super(),this.isSprite=!0,this.type="Sprite",pa===void 0){pa=new Zn;const t=new Float32Array([-.5,-.5,0,0,0,.5,-.5,0,1,0,.5,.5,0,1,1,-.5,.5,0,0,1]),i=new BM(t,5);pa.setIndex([0,1,2,0,2,3]),pa.setAttribute("position",new Sc(i,3,0,!1)),pa.setAttribute("uv",new Sc(i,2,3,!1))}this.geometry=pa,this.material=e,this.center=new Ze(.5,.5),this.count=1}intersectsFrustum(e){return e.intersectsSprite(this)}raycast(e,t){e.camera===null&&zt('Sprite: "Raycaster.camera" needs to be set in order to raycast against sprites.'),ma.setFromMatrixScale(this.matrixWorld),i0.copy(e.camera.matrixWorld),this.modelViewMatrix.multiplyMatrices(e.camera.matrixWorldInverse,this.matrixWorld),va.setFromMatrixPosition(this.modelViewMatrix),e.camera.isPerspectiveCamera&&this.material.sizeAttenuation===!1&&ma.multiplyScalar(-va.z);const i=this.material.rotation;let r,s;i!==0&&(s=Math.cos(i),r=Math.sin(i));const a=this.center;xl(gl.set(-.5,-.5,0),va,a,ma,r,s),xl(uo.set(.5,-.5,0),va,a,ma,r,s),xl(_l.set(.5,.5,0),va,a,ma,r,s),Jh.set(0,0),wu.set(1,0),Zh.set(1,1);let o=e.ray.intersectTriangle(gl,uo,_l,!1,lo);if(o===null&&(xl(uo.set(-.5,.5,0),va,a,ma,r,s),wu.set(0,1),o=e.ray.intersectTriangle(gl,_l,uo,!1,lo),o===null))return;const l=e.ray.origin.distanceTo(lo);l<e.near||l>e.far||t.push({distance:l,point:lo.clone(),uv:Nr.getInterpolation(lo,gl,uo,_l,Jh,wu,Zh,new Ze),face:null,object:this})}copy(e,t){return super.copy(e,t),e.center!==void 0&&this.center.copy(e.center),this.material=e.material,this.count=e.count,this}toJSON(e){const t=super.toJSON(e);return t.object.center=this.center.toArray(),t.object.count=this.count,t}}function xl(n,e,t,i,r,s){ga.subVectors(n,t).addScalar(.5).multiply(i),r!==void 0?(co.x=s*ga.x-r*ga.y,co.y=r*ga.x+s*ga.y):co.copy(ga),n.copy(e),n.x+=co.x,n.y+=co.y,n.applyMatrix4(i0)}const Rr=new he,Eu=new he,yl=new he,Ml=new he;class r0{constructor(e=new he,t=new he(0,0,-1)){this.origin=e,this.direction=t}set(e,t){return this.origin.copy(e),this.direction.copy(t),this}copy(e){return this.origin.copy(e.origin),this.direction.copy(e.direction),this}at(e,t){return t.copy(this.origin).addScaledVector(this.direction,e)}lookAt(e){return this.direction.copy(e).sub(this.origin).normalize(),this}recast(e){return this.origin.copy(this.at(e,Rr)),this}closestPointToPoint(e,t){t.subVectors(e,this.origin);const i=t.dot(this.direction);return i<0?t.copy(this.origin):t.copy(this.origin).addScaledVector(this.direction,i)}distanceToPoint(e){return Math.sqrt(this.distanceSqToPoint(e))}distanceSqToPoint(e){const t=Rr.subVectors(e,this.origin).dot(this.direction);return t<0?this.origin.distanceToSquared(e):(Rr.copy(this.origin).addScaledVector(this.direction,t),Rr.distanceToSquared(e))}distanceSqToSegment(e,t,i,r){Eu.copy(e).add(t).multiplyScalar(.5),yl.copy(t).sub(e).normalize(),Ml.copy(this.origin).sub(Eu);const s=e.distanceTo(t)*.5,a=-this.direction.dot(yl),o=Ml.dot(this.direction),l=-Ml.dot(yl),u=Ml.lengthSq(),f=Math.abs(1-a*a);let d,h,p,g;if(f>0)if(d=a*l-o,h=a*o-l,g=s*f,d>=0)if(h>=-g)if(h<=g){const x=1/f;d*=x,h*=x,p=d*(d+a*h+2*o)+h*(a*d+h+2*l)+u}else h=s,d=Math.max(0,-(a*h+o)),p=-d*d+h*(h+2*l)+u;else h=-s,d=Math.max(0,-(a*h+o)),p=-d*d+h*(h+2*l)+u;else h<=-g?(d=Math.max(0,-(-a*s+o)),h=d>0?-s:Math.min(Math.max(-s,-l),s),p=-d*d+h*(h+2*l)+u):h<=g?(d=0,h=Math.min(Math.max(-s,-l),s),p=h*(h+2*l)+u):(d=Math.max(0,-(a*s+o)),h=d>0?s:Math.min(Math.max(-s,-l),s),p=-d*d+h*(h+2*l)+u);else h=a>0?-s:s,d=Math.max(0,-(a*h+o)),p=-d*d+h*(h+2*l)+u;return i&&i.copy(this.origin).addScaledVector(this.direction,d),r&&r.copy(Eu).addScaledVector(yl,h),p}intersectSphere(e,t){if(e.radius<0)return null;Rr.subVectors(e.center,this.origin);const i=Rr.dot(this.direction),r=Rr.dot(Rr)-i*i,s=e.radius*e.radius;if(r>s)return null;const a=Math.sqrt(s-r),o=i-a,l=i+a;return l<0?null:o<0?this.at(l,t):this.at(o,t)}intersectsSphere(e){return e.radius<0?!1:this.distanceSqToPoint(e.center)<=e.radius*e.radius}distanceToPlane(e){const t=e.normal.dot(this.direction);if(t===0)return e.distanceToPoint(this.origin)===0?0:null;const i=-(this.origin.dot(e.normal)+e.constant)/t;return i>=0?i:null}intersectPlane(e,t){const i=this.distanceToPlane(e);return i===null?null:this.at(i,t)}intersectsPlane(e){const t=e.distanceToPoint(this.origin);return t===0||e.normal.dot(this.direction)*t<0}intersectBox(e,t){let i,r,s,a,o,l;const u=1/this.direction.x,f=1/this.direction.y,d=1/this.direction.z,h=this.origin;return u>=0?(i=(e.min.x-h.x)*u,r=(e.max.x-h.x)*u):(i=(e.max.x-h.x)*u,r=(e.min.x-h.x)*u),f>=0?(s=(e.min.y-h.y)*f,a=(e.max.y-h.y)*f):(s=(e.max.y-h.y)*f,a=(e.min.y-h.y)*f),i>a||s>r||((s>i||isNaN(i))&&(i=s),(a<r||isNaN(r))&&(r=a),d>=0?(o=(e.min.z-h.z)*d,l=(e.max.z-h.z)*d):(o=(e.max.z-h.z)*d,l=(e.min.z-h.z)*d),i>l||o>r)||((o>i||i!==i)&&(i=o),(l<r||r!==r)&&(r=l),r<0)?null:this.at(i>=0?i:r,t)}intersectsBox(e){return this.intersectBox(e,Rr)!==null}intersectTriangle(e,t,i,r,s){const a=this.origin,o=this.direction,l=o.x,u=o.y,f=o.z,d=e.x-a.x,h=e.y-a.y,p=e.z-a.z,g=t.x-a.x,x=t.y-a.y,m=t.z-a.z,_=i.x-a.x,M=i.y-a.y,T=i.z-a.z,S=Math.abs(l),R=Math.abs(u),E=Math.abs(f);let v,y,C,w,A,U,P,N,k,W,B,ne;if(S>=R&&S>=E?(C=l,U=d,k=g,ne=_,l>=0?(v=u,y=f,w=h,A=p,P=x,N=m,W=M,B=T):(v=f,y=u,w=p,A=h,P=m,N=x,W=T,B=M)):R>=E?(C=u,U=h,k=x,ne=M,u>=0?(v=f,y=l,w=p,A=d,P=m,N=g,W=T,B=_):(v=l,y=f,w=d,A=p,P=g,N=m,W=_,B=T)):(C=f,U=p,k=m,ne=T,f>=0?(v=l,y=u,w=d,A=h,P=g,N=x,W=_,B=M):(v=u,y=l,w=h,A=d,P=x,N=g,W=M,B=_)),C===0)return null;const K=v/C,j=y/C,de=1/C,xe=w-K*U,pe=A-j*U,ee=P-K*k,ve=N-j*k,Me=W-K*ne,re=B-j*ne,V=Me*ve-re*ee,se=xe*re-pe*Me,Q=ee*pe-ve*xe;if(r){if(V<0||se<0||Q<0)return null}else if((V<0||se<0||Q<0)&&(V>0||se>0||Q>0))return null;const ae=V+se+Q;if(ae===0)return null;const Y=de*(V*U+se*k+Q*ne);return(ae>0?Y<0:Y>0)?null:this.at(Y/ae,s)}applyMatrix4(e){return this.origin.applyMatrix4(e),this.direction.transformDirection(e),this}equals(e){return e.origin.equals(this.origin)&&e.direction.equals(this.direction)}clone(){return new this.constructor().copy(this)}}class Xi extends Ts{constructor(e){super(),this.isMeshBasicMaterial=!0,this.type="MeshBasicMaterial",this.color=new Pt(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new Jr,this.combine=Pd,this.reflectivity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.fog=e.fog,this}}const Kh=new Yt,Ds=new r0,Sl=new Qa,Qh=new he,bl=new he,wl=new he,El=new he,$h=new he,jh=new he,ep=new he,Tl=new Ze,Al=new Ze,Rl=new Ze,Tu=new cn,Cl=new cn,tp=new he,Pl=new he;class In extends bn{constructor(e=new Zn,t=new Xi){super(),this.isMesh=!0,this.type="Mesh",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.count=1,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0?this.morphTargetInfluences=e.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,e.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this.count=e.count,this}updateMorphTargets(){const t=this.geometry.morphAttributes,i=Object.keys(t);if(i.length>0){const r=t[i[0]];if(r!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let s=0,a=r.length;s<a;s++){const o=r[s].name||String(s);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=s}}}}getVertexPosition(e,t){return this.getVertexAttribute("position",e,t)}getVertexAttribute(e,t,i){const r=this.geometry,s=r.attributes[e],a=r.morphAttributes[e],o=r.morphTargetsRelative;i.fromBufferAttribute(s,t);const l=this.morphTargetInfluences;if(a&&l){Cl.setScalar(0);for(let u=0,f=a.length;u<f;u++){const d=l[u];d!==0&&(Tu.fromBufferAttribute(a[u],t),o?Cl.addScaledVector(Tu,d):Cl.addScaledVector(Tu.sub(i),d))}i.add(Cl)}return i}intersectsFrustum(e){return e.intersectsObject(this)}raycast(e,t){const i=this.geometry,r=this.material,s=this.matrixWorld;r!==void 0&&(i.boundingSphere===null&&i.computeBoundingSphere(),Sl.copy(i.boundingSphere),Sl.applyMatrix4(s),Ds.copy(e.ray).recast(e.near),!(Sl.containsPoint(Ds.origin)===!1&&(Ds.intersectSphere(Sl,Qh)===null||Ds.origin.distanceToSquared(Qh)>(e.far-e.near)**2))&&(Kh.copy(s).invert(),Ds.copy(e.ray).applyMatrix4(Kh),!(i.boundingBox!==null&&Ds.intersectsBox(i.boundingBox)===!1)&&this._computeIntersections(e,t,Ds)))}_computeIntersections(e,t,i){let r;const s=this.geometry,a=this.material,o=s.index,l=s.attributes.position,u=s.attributes.uv,f=s.attributes.uv1,d=s.attributes.normal,h=s.groups,p=s.drawRange;if(o!==null)if(Array.isArray(a))for(let g=0,x=h.length;g<x;g++){const m=h[g],_=a[m.materialIndex],M=Math.max(m.start,p.start),T=Math.min(o.count,Math.min(m.start+m.count,p.start+p.count));for(let S=M,R=T;S<R;S+=3){const E=o.getX(S),v=o.getX(S+1),y=o.getX(S+2);r=Ll(this,_,e,i,u,f,d,E,v,y),r&&(r.faceIndex=Math.floor(S/3),r.face.materialIndex=m.materialIndex,t.push(r))}}else{const g=Math.max(0,p.start),x=Math.min(o.count,p.start+p.count);for(let m=g,_=x;m<_;m+=3){const M=o.getX(m),T=o.getX(m+1),S=o.getX(m+2);r=Ll(this,a,e,i,u,f,d,M,T,S),r&&(r.faceIndex=Math.floor(m/3),t.push(r))}}else if(l!==void 0)if(Array.isArray(a))for(let g=0,x=h.length;g<x;g++){const m=h[g],_=a[m.materialIndex],M=Math.max(m.start,p.start),T=Math.min(l.count,Math.min(m.start+m.count,p.start+p.count));for(let S=M,R=T;S<R;S+=3){const E=S,v=S+1,y=S+2;r=Ll(this,_,e,i,u,f,d,E,v,y),r&&(r.faceIndex=Math.floor(S/3),r.face.materialIndex=m.materialIndex,t.push(r))}}else{const g=Math.max(0,p.start),x=Math.min(l.count,p.start+p.count);for(let m=g,_=x;m<_;m+=3){const M=m,T=m+1,S=m+2;r=Ll(this,a,e,i,u,f,d,M,T,S),r&&(r.faceIndex=Math.floor(m/3),t.push(r))}}}}function XM(n,e,t,i,r,s,a,o){let l;if(e.side===ai?l=i.intersectTriangle(a,s,r,!0,o):l=i.intersectTriangle(r,s,a,e.side===Zs,o),l===null)return null;Pl.copy(o),Pl.applyMatrix4(n.matrixWorld);const u=t.ray.origin.distanceTo(Pl);return u<t.near||u>t.far?null:{distance:u,point:Pl.clone(),object:n}}function Ll(n,e,t,i,r,s,a,o,l,u){n.getVertexAttribute("position",o,bl),n.getVertexAttribute("position",l,wl),n.getVertexAttribute("position",u,El);const f=XM(n,e,t,i,bl,wl,El,tp);if(f){const d=new he;Nr.getBarycoord(tp,bl,wl,El,d),r&&(n.getVertexAttribute("uv",o,Tl),n.getVertexAttribute("uv",l,Al),n.getVertexAttribute("uv",u,Rl),f.uv=new Ze().addScaledVector(Tl,d.x).addScaledVector(Al,d.y).addScaledVector(Rl,d.z)),s&&(n.getVertexAttribute("uv1",o,Tl),n.getVertexAttribute("uv1",l,Al),n.getVertexAttribute("uv1",u,Rl),f.uv1=new Ze().addScaledVector(Tl,d.x).addScaledVector(Al,d.y).addScaledVector(Rl,d.z)),a&&(n.getVertexAttribute("normal",o,$h),n.getVertexAttribute("normal",l,jh),n.getVertexAttribute("normal",u,ep),f.normal=new he().addScaledVector($h,d.x).addScaledVector(jh,d.y).addScaledVector(ep,d.z),f.normal.dot(i.direction)>0&&f.normal.multiplyScalar(-1));const h={a:o,b:l,c:u,normal:new he,materialIndex:0};Nr.getNormal(bl,wl,El,h.normal),f.face=h,f.barycoord=d}return f}class s0 extends Xn{constructor(e=null,t=1,i=1,r,s,a,o,l,u=hn,f=hn,d,h){super(null,a,o,l,u,f,r,s,d,h),this.isDataTexture=!0,this.image={data:e,width:t,height:i},this.generateMipmaps=!1,this.flipY=!1,this.unpackAlignment=1}}class np extends mr{constructor(e,t,i,r=1){super(e,t,i),this.isInstancedBufferAttribute=!0,this.meshPerAttribute=r}copy(e){return super.copy(e),this.meshPerAttribute=e.meshPerAttribute,this}toJSON(){const e=super.toJSON();return e.meshPerAttribute=this.meshPerAttribute,e.isInstancedBufferAttribute=!0,e}}const _a=new Yt,ip=new Yt,Nl=[],rp=new Es,qM=new Yt,fo=new In,ho=new Qa;class a0 extends In{constructor(e,t,i){super(e,t),this.isInstancedMesh=!0,this.instanceMatrix=new np(new Float32Array(i*16),16),this.instanceColor=null,this.morphTexture=null,this.previousMorphTexture=null,this.count=i,this.boundingBox=null,this.boundingSphere=null;for(let r=0;r<i;r++)this.setMatrixAt(r,qM)}computeBoundingBox(){const e=this.geometry,t=this.count;this.boundingBox===null&&(this.boundingBox=new Es),e.boundingBox===null&&e.computeBoundingBox(),this.boundingBox.makeEmpty();for(let i=0;i<t;i++)this.getMatrixAt(i,_a),rp.copy(e.boundingBox).applyMatrix4(_a),this.boundingBox.union(rp)}computeBoundingSphere(){const e=this.geometry,t=this.count;this.boundingSphere===null&&(this.boundingSphere=new Qa),e.boundingSphere===null&&e.computeBoundingSphere(),this.boundingSphere.makeEmpty();for(let i=0;i<t;i++)this.getMatrixAt(i,_a),ho.copy(e.boundingSphere).applyMatrix4(_a),this.boundingSphere.union(ho)}copy(e,t){return super.copy(e,t),this.instanceMatrix.copy(e.instanceMatrix),this.morphTexture=e.morphTexture!==null?e.morphTexture.clone():null,this.instanceColor=e.instanceColor!==null?e.instanceColor.clone():null,this.count=e.count,this.boundingBox=e.boundingBox!==null?e.boundingBox.clone():null,this.boundingSphere=e.boundingSphere!==null?e.boundingSphere.clone():null,this}getColorAt(e,t){return this.instanceColor===null?t.setRGB(1,1,1):t.fromArray(this.instanceColor.array,e*3)}getMatrixAt(e,t){return t.fromArray(this.instanceMatrix.array,e*16)}getMorphAt(e,t){const i=t.morphTargetInfluences,r=this.morphTexture.source.data.data,s=i.length+1,a=e*s+1;for(let o=0;o<i.length;o++)i[o]=r[a+o]}raycast(e,t){const i=this.matrixWorld,r=this.count;if(fo.geometry=this.geometry,fo.material=this.material,fo.material!==void 0&&(this.boundingSphere===null&&this.computeBoundingSphere(),ho.copy(this.boundingSphere),ho.applyMatrix4(i),e.ray.intersectsSphere(ho)!==!1))for(let s=0;s<r;s++){this.getMatrixAt(s,_a),ip.multiplyMatrices(i,_a),fo.matrixWorld=ip,fo.raycast(e,Nl);for(let a=0,o=Nl.length;a<o;a++){const l=Nl[a];l.instanceId=s,l.object=this,t.push(l)}Nl.length=0}}setColorAt(e,t){return this.instanceColor===null&&(this.instanceColor=new np(new Float32Array(this.instanceMatrix.count*3).fill(1),3)),t.toArray(this.instanceColor.array,e*3),this}setMatrixAt(e,t){return t.toArray(this.instanceMatrix.array,e*16),this}setMorphAt(e,t){const i=t.morphTargetInfluences,r=i.length+1;this.morphTexture===null&&(this.morphTexture=new s0(new Float32Array(r*this.count),r,this.count,Ud,Li));const s=this.morphTexture.source.data.data;let a=0;for(let u=0;u<i.length;u++)a+=i[u];const o=this.geometry.morphTargetsRelative?1:1-a,l=r*e;return s[l]=o,s.set(i,l+1),this}updateMorphTargets(){}dispose(){super.dispose(),this.instanceMatrix.dispose(),this.instanceColor!==null&&this.instanceColor.dispose(),this.morphTexture!==null&&(this.morphTexture.dispose(),this.morphTexture=null),this.previousMorphTexture!==null&&(this.previousMorphTexture.dispose(),this.previousMorphTexture=null)}}const Us=new Qa,YM=new Ze(.5,.5),Il=new he;class Ho{constructor(e=new os,t=new os,i=new os,r=new os,s=new os,a=new os){this.planes=[e,t,i,r,s,a]}set(e,t,i,r,s,a){const o=this.planes;return o[0].copy(e),o[1].copy(t),o[2].copy(i),o[3].copy(r),o[4].copy(s),o[5].copy(a),this}copy(e){const t=this.planes;for(let i=0;i<6;i++)t[i].copy(e.planes[i]);return this}setFromProjectionMatrix(e,t=Ji,i=!1){const r=this.planes,s=e.elements,a=s[0],o=s[1],l=s[2],u=s[3],f=s[4],d=s[5],h=s[6],p=s[7],g=s[8],x=s[9],m=s[10],_=s[11],M=s[12],T=s[13],S=s[14],R=s[15];if(r[0].setComponents(u-a,p-f,_-g,R-M).normalize(),r[1].setComponents(u+a,p+f,_+g,R+M).normalize(),r[2].setComponents(u+o,p+d,_+x,R+T).normalize(),r[3].setComponents(u-o,p-d,_-x,R-T).normalize(),i)r[4].setComponents(l,h,m,S).normalize(),r[5].setComponents(u-l,p-h,_-m,R-S).normalize();else if(r[4].setComponents(u-l,p-h,_-m,R-S).normalize(),t===Ji)r[5].setComponents(u+l,p+h,_+m,R+S).normalize();else if(t===Go)r[5].setComponents(l,h,m,S).normalize();else throw new Error("THREE.Frustum.setFromProjectionMatrix(): Invalid coordinate system: "+t);return this}intersectsObject(e){if(e.boundingSphere!==void 0)e.boundingSphere===null&&e.computeBoundingSphere(),Us.copy(e.boundingSphere).applyMatrix4(e.matrixWorld);else{const t=e.geometry;t.boundingSphere===null&&t.computeBoundingSphere(),Us.copy(t.boundingSphere).applyMatrix4(e.matrixWorld)}return this.intersectsSphere(Us)}intersectsSprite(e){Us.center.set(0,0,0);const t=YM.distanceTo(e.center);return Us.radius=.7071067811865476+t,Us.applyMatrix4(e.matrixWorld),this.intersectsSphere(Us)}intersectsSphere(e){const t=this.planes,i=e.center,r=-e.radius;for(let s=0;s<6;s++)if(t[s].distanceToPoint(i)<r)return!1;return!0}intersectsBox(e){const t=this.planes;for(let i=0;i<6;i++){const r=t[i];if(Il.x=r.normal.x>0?e.max.x:e.min.x,Il.y=r.normal.y>0?e.max.y:e.min.y,Il.z=r.normal.z>0?e.max.z:e.min.z,r.distanceToPoint(Il)<0)return!1}return!0}containsPoint(e){const t=this.planes;for(let i=0;i<6;i++)if(t[i].distanceToPoint(e)<0)return!1;return!0}clone(){return new this.constructor().copy(this)}}const sp=new Yt;class Bd{constructor(){this.coordinateSystem=Ji,this._frustums=[],this._count=0}setFromArrayCamera(e){const t=e.cameras,i=this._frustums;for(let r=0;r<t.length;r++){const s=t[r];sp.multiplyMatrices(s.projectionMatrix,s.matrixWorldInverse),i[r]===void 0&&(i[r]=new Ho),i[r].setFromProjectionMatrix(sp,s.coordinateSystem,s.reversedDepth)}return this._count=t.length,this}getFrustum(e){return this._frustums[e]}intersectsObject(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsObject(e))return!0;return!1}intersectsSprite(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsSprite(e))return!0;return!1}intersectsSphere(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsSphere(e))return!0;return!1}intersectsBox(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].intersectsBox(e))return!0;return!1}containsPoint(e){const t=this._frustums;for(let i=0;i<this._count;i++)if(t[i].containsPoint(e))return!0;return!1}copy(e){this.coordinateSystem=e.coordinateSystem;const t=this._frustums,i=e._frustums;for(let r=0;r<e._count;r++)t[r]===void 0&&(t[r]=new Ho),t[r].copy(i[r]);return this._count=e._count,this}clone(){return new Bd().copy(this)}}class o0 extends Ts{constructor(e){super(),this.isPointsMaterial=!0,this.type="PointsMaterial",this.color=new Pt(16777215),this.map=null,this.alphaMap=null,this.size=1,this.sizeAttenuation=!0,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.alphaMap=e.alphaMap,this.size=e.size,this.sizeAttenuation=e.sizeAttenuation,this.fog=e.fog,this}}const ap=new Yt,qf=new r0,Dl=new Qa,Ul=new he;class JM extends bn{constructor(e=new Zn,t=new o0){super(),this.isPoints=!0,this.type="Points",this.geometry=e,this.material=t,this.morphTargetDictionary=void 0,this.morphTargetInfluences=void 0,this.updateMorphTargets()}copy(e,t){return super.copy(e,t),e.morphTargetInfluences!==void 0?this.morphTargetInfluences=e.morphTargetInfluences.slice():this.morphTargetInfluences=void 0,e.morphTargetDictionary!==void 0?this.morphTargetDictionary=Object.assign({},e.morphTargetDictionary):this.morphTargetDictionary=void 0,this.material=Array.isArray(e.material)?e.material.slice():e.material,this.geometry=e.geometry,this}intersectsFrustum(e){return e.intersectsObject(this)}raycast(e,t){const i=this.geometry,r=this.matrixWorld,s=e.params.Points.threshold,a=i.drawRange;if(i.boundingSphere===null&&i.computeBoundingSphere(),Dl.copy(i.boundingSphere),Dl.applyMatrix4(r),Dl.radius+=s,e.ray.intersectsSphere(Dl)===!1)return;ap.copy(r).invert(),qf.copy(e.ray).applyMatrix4(ap);const o=s/r.getMaxScaleOnAxis(),l=o*o,u=i.index,d=i.attributes.position;if(u!==null){const h=Math.max(0,a.start),p=Math.min(u.count,a.start+a.count);for(let g=h,x=p;g<x;g++){const m=u.getX(g);Ul.fromBufferAttribute(d,m),op(Ul,m,l,r,e,t,this)}}else{const h=Math.max(0,a.start),p=Math.min(d.count,a.start+a.count);for(let g=h,x=p;g<x;g++)Ul.fromBufferAttribute(d,g),op(Ul,g,l,r,e,t,this)}}updateMorphTargets(){const t=this.geometry.morphAttributes,i=Object.keys(t);if(i.length>0){const r=t[i[0]];if(r!==void 0){this.morphTargetInfluences=[],this.morphTargetDictionary={};for(let s=0,a=r.length;s<a;s++){const o=r[s].name||String(s);this.morphTargetInfluences.push(0),this.morphTargetDictionary[o]=s}}}}}function op(n,e,t,i,r,s,a){const o=qf.distanceSqToPoint(n);if(o<t){const l=new he;qf.closestPointToPoint(n,l),l.applyMatrix4(i);const u=r.ray.origin.distanceTo(l);if(u<r.near||u>r.far)return;s.push({distance:u,distanceToRay:Math.sqrt(o),point:l,index:e,face:null,faceIndex:null,barycoord:null,object:a})}}class l0 extends Xn{constructor(e=[],t=Ms,i,r,s,a,o,l,u,f){super(e,t,i,r,s,a,o,l,u,f),this.isCubeTexture=!0,this.flipY=!1}get images(){return this.image}set images(e){this.image=e}}class Gd extends Xn{constructor(e,t,i,r,s,a,o,l,u){super(e,t,i,r,s,a,o,l,u),this.isCanvasTexture=!0,this.needsUpdate=!0}}class Ga extends Xn{constructor(e,t,i=xr,r,s,a,o=hn,l=hn,u,f=Yr,d=1){if(f!==Yr&&f!==Lr)throw new Error("THREE.DepthTexture: format must be either THREE.DepthFormat or THREE.DepthStencilFormat");const h={width:e,height:t,depth:d};super(h,r,s,a,o,l,f,i,u),this.isDepthTexture=!0,this.flipY=!1,this.generateMipmaps=!1,this.compareFunction=null}copy(e){return super.copy(e),this.source=new zd(Object.assign({},e.image)),this.compareFunction=e.compareFunction,this}toJSON(e){const t=super.toJSON(e);return t.compareFunction=this.compareFunction,t}}class c0 extends Ga{constructor(e,t=xr,i=Ms,r,s,a=hn,o=hn,l,u=Yr){const f={width:e,height:e,depth:1},d=[f,f,f,f,f,f];super(e,e,t,i,r,s,a,o,l,u),this.image=d,this.isCubeDepthTexture=!0,this.isCubeTexture=!0}get images(){return this.image}set images(e){this.image=e}}class u0 extends Xn{constructor(e=null){super(),this.sourceTexture=e,this.isExternalTexture=!0}copy(e){return super.copy(e),this.sourceTexture=e.sourceTexture,this}}class ti extends Zn{constructor(e=1,t=1,i=1,r=1,s=1,a=1){super(),this.type="BoxGeometry",this.parameters={width:e,height:t,depth:i,widthSegments:r,heightSegments:s,depthSegments:a};const o=this;r=Math.floor(r),s=Math.floor(s),a=Math.floor(a);const l=[],u=[],f=[],d=[];let h=0,p=0;g("z","y","x",-1,-1,i,t,e,a,s,0),g("z","y","x",1,-1,i,t,-e,a,s,1),g("x","z","y",1,1,e,i,t,r,a,2),g("x","z","y",1,-1,e,i,-t,r,a,3),g("x","y","z",1,-1,e,t,i,r,s,4),g("x","y","z",-1,-1,e,t,-i,r,s,5),this.setIndex(l),this.setAttribute("position",new nn(u,3)),this.setAttribute("normal",new nn(f,3)),this.setAttribute("uv",new nn(d,2));function g(x,m,_,M,T,S,R,E,v,y,C){const w=S/v,A=R/y,U=S/2,P=R/2,N=E/2,k=v+1,W=y+1;let B=0,ne=0;const K=new he;for(let j=0;j<W;j++){const de=j*A-P;for(let xe=0;xe<k;xe++){const pe=xe*w-U;K[x]=pe*M,K[m]=de*T,K[_]=N,u.push(K.x,K.y,K.z),K[x]=0,K[m]=0,K[_]=E>0?1:-1,f.push(K.x,K.y,K.z),d.push(xe/v),d.push(1-j/y),B+=1}}for(let j=0;j<y;j++)for(let de=0;de<v;de++){const xe=h+de+k*j,pe=h+de+k*(j+1),ee=h+(de+1)+k*(j+1),ve=h+(de+1)+k*j;l.push(xe,pe,ve),l.push(pe,ee,ve),ne+=6}o.addGroup(p,ne,C),p+=ne,h+=B}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new ti(e.width,e.height,e.depth,e.widthSegments,e.heightSegments,e.depthSegments)}}class kc extends Zn{constructor(e=1,t=32,i=0,r=Math.PI*2){super(),this.type="CircleGeometry",this.parameters={radius:e,segments:t,thetaStart:i,thetaLength:r},t=Math.max(3,t);const s=[],a=[],o=[],l=[],u=new he,f=new Ze;a.push(0,0,0),o.push(0,0,1),l.push(.5,.5);for(let d=0,h=3;d<=t;d++,h+=3){const p=i+d/t*r;u.x=e*Math.cos(p),u.y=e*Math.sin(p),a.push(u.x,u.y,u.z),o.push(0,0,1),f.x=(a[h]/e+1)/2,f.y=(a[h+1]/e+1)/2,l.push(f.x,f.y)}for(let d=1;d<=t;d++)s.push(d,d+1,0);this.setIndex(s),this.setAttribute("position",new nn(a,3)),this.setAttribute("normal",new nn(o,3)),this.setAttribute("uv",new nn(l,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new kc(e.radius,e.segments,e.thetaStart,e.thetaLength)}}class pn extends Zn{constructor(e=1,t=1,i=1,r=32,s=1,a=!1,o=0,l=Math.PI*2){super(),this.type="CylinderGeometry",this.parameters={radiusTop:e,radiusBottom:t,height:i,radialSegments:r,heightSegments:s,openEnded:a,thetaStart:o,thetaLength:l};const u=this;r=Math.floor(r),s=Math.floor(s);const f=[],d=[],h=[],p=[];let g=0;const x=[],m=i/2;let _=0;M(),a===!1&&(e>0&&T(!0),t>0&&T(!1)),this.setIndex(f),this.setAttribute("position",new nn(d,3)),this.setAttribute("normal",new nn(h,3)),this.setAttribute("uv",new nn(p,2));function M(){const S=new he,R=new he;let E=0;const v=(t-e)/i;for(let y=0;y<=s;y++){const C=[],w=y/s,A=w*(t-e)+e;for(let U=0;U<=r;U++){const P=U/r,N=P*l+o,k=Math.sin(N),W=Math.cos(N);R.x=A*k,R.y=-w*i+m,R.z=A*W,d.push(R.x,R.y,R.z),S.set(k,v,W).normalize(),h.push(S.x,S.y,S.z),p.push(P,1-w),C.push(g++)}x.push(C)}for(let y=0;y<r;y++)for(let C=0;C<s;C++){const w=x[C][y],A=x[C+1][y],U=x[C+1][y+1],P=x[C][y+1];(e>0||C!==0)&&(f.push(w,A,P),E+=3),(t>0||C!==s-1)&&(f.push(A,U,P),E+=3)}u.addGroup(_,E,0),_+=E}function T(S){const R=g,E=new Ze,v=new he;let y=0;const C=S===!0?e:t,w=S===!0?1:-1;for(let U=1;U<=r;U++)d.push(0,m*w,0),h.push(0,w,0),p.push(.5,.5),g++;const A=g;for(let U=0;U<=r;U++){const N=U/r*l+o,k=Math.cos(N),W=Math.sin(N);v.x=C*W,v.y=m*w,v.z=C*k,d.push(v.x,v.y,v.z),h.push(0,w,0),E.x=k*.5+.5,E.y=W*.5*w+.5,p.push(E.x,E.y),g++}for(let U=0;U<r;U++){const P=R+U,N=A+U;S===!0?f.push(N,N+1,P):f.push(N+1,N,P),y+=3}u.addGroup(_,y,S===!0?1:2),_+=y}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new pn(e.radiusTop,e.radiusBottom,e.height,e.radialSegments,e.heightSegments,e.openEnded,e.thetaStart,e.thetaLength)}}class Mr{constructor(){this.type="Curve",this.arcLengthDivisions=200,this.needsUpdate=!1,this.cacheArcLengths=null}getPoint(){wt("Curve: .getPoint() not implemented.")}getPointAt(e,t){const i=this.getUtoTmapping(e);return this.getPoint(i,t)}getPoints(e=5){const t=[];for(let i=0;i<=e;i++)t.push(this.getPoint(i/e));return t}getSpacedPoints(e=5){const t=[];for(let i=0;i<=e;i++)t.push(this.getPointAt(i/e));return t}getLength(){const e=this.getLengths();return e[e.length-1]}getLengths(e=this.arcLengthDivisions){if(this.cacheArcLengths&&this.cacheArcLengths.length===e+1&&!this.needsUpdate)return this.cacheArcLengths;this.needsUpdate=!1;const t=[];let i,r=this.getPoint(0),s=0;t.push(0);for(let a=1;a<=e;a++)i=this.getPoint(a/e),s+=i.distanceTo(r),t.push(s),r=i;return this.cacheArcLengths=t,t}updateArcLengths(){this.needsUpdate=!0,this.getLengths()}getUtoTmapping(e,t=null){const i=this.getLengths();let r=0;const s=i.length;let a;t?a=t:a=e*i[s-1];let o=0,l=s-1,u;for(;o<=l;)if(r=Math.floor(o+(l-o)/2),u=i[r]-a,u<0)o=r+1;else if(u>0)l=r-1;else{l=r;break}if(r=l,i[r]===a)return r/(s-1);const f=i[r],h=i[r+1]-f,p=(a-f)/h;return(r+p)/(s-1)}getTangent(e,t){let r=e-1e-4,s=e+1e-4;r<0&&(r=0),s>1&&(s=1);const a=this.getPoint(r),o=this.getPoint(s),l=t||(a.isVector2?new Ze:new he);return l.copy(o).sub(a).normalize(),l}getTangentAt(e,t){const i=this.getUtoTmapping(e);return this.getTangent(i,t)}computeFrenetFrames(e,t=!1){const i=new he,r=[],s=[],a=[],o=new he,l=new Yt;for(let p=0;p<=e;p++){const g=p/e;r[p]=this.getTangentAt(g,new he)}s[0]=new he,a[0]=new he;let u=Number.MAX_VALUE;const f=Math.abs(r[0].x),d=Math.abs(r[0].y),h=Math.abs(r[0].z);f<=u&&(u=f,i.set(1,0,0)),d<=u&&(u=d,i.set(0,1,0)),h<=u&&i.set(0,0,1),o.crossVectors(r[0],i).normalize(),s[0].crossVectors(r[0],o),a[0].crossVectors(r[0],s[0]);for(let p=1;p<=e;p++){if(s[p]=s[p-1].clone(),a[p]=a[p-1].clone(),o.crossVectors(r[p-1],r[p]),o.length()>Number.EPSILON){o.normalize();const g=Math.acos(It(r[p-1].dot(r[p]),-1,1));s[p].applyMatrix4(l.makeRotationAxis(o,g))}a[p].crossVectors(r[p],s[p])}if(t===!0){let p=Math.acos(It(s[0].dot(s[e]),-1,1));p/=e,r[0].dot(o.crossVectors(s[0],s[e]))>0&&(p=-p);for(let g=1;g<=e;g++)s[g].applyMatrix4(l.makeRotationAxis(r[g],p*g)),a[g].crossVectors(r[g],s[g])}return{tangents:r,normals:s,binormals:a}}clone(){return new this.constructor().copy(this)}copy(e){return this.arcLengthDivisions=e.arcLengthDivisions,this.cacheArcLengths=null,this}toJSON(){const e={metadata:{version:4.7,type:"Curve",generator:"Curve.toJSON"}};return e.arcLengthDivisions=this.arcLengthDivisions,e.type=this.type,e}fromJSON(e){return this.arcLengthDivisions=e.arcLengthDivisions,this.cacheArcLengths=null,this}}class Hd extends Mr{constructor(e=0,t=0,i=1,r=1,s=0,a=Math.PI*2,o=!1,l=0){super(),this.isEllipseCurve=!0,this.type="EllipseCurve",this.aX=e,this.aY=t,this.xRadius=i,this.yRadius=r,this.aStartAngle=s,this.aEndAngle=a,this.aClockwise=o,this.aRotation=l}getPoint(e,t=new Ze){const i=t,r=Math.PI*2;let s=this.aEndAngle-this.aStartAngle;const a=Math.abs(s)<Number.EPSILON;for(;s<0;)s+=r;for(;s>r;)s-=r;s<Number.EPSILON&&(a?s=0:s=r),this.aClockwise===!0&&!a&&(s===r?s=-r:s=s-r);const o=this.aStartAngle+e*s;let l=this.aX+this.xRadius*Math.cos(o),u=this.aY+this.yRadius*Math.sin(o);if(this.aRotation!==0){const f=Math.cos(this.aRotation),d=Math.sin(this.aRotation),h=l-this.aX,p=u-this.aY;l=h*f-p*d+this.aX,u=h*d+p*f+this.aY}return i.set(l,u)}copy(e){return super.copy(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}toJSON(){const e=super.toJSON();return e.aX=this.aX,e.aY=this.aY,e.xRadius=this.xRadius,e.yRadius=this.yRadius,e.aStartAngle=this.aStartAngle,e.aEndAngle=this.aEndAngle,e.aClockwise=this.aClockwise,e.aRotation=this.aRotation,e}fromJSON(e){return super.fromJSON(e),this.aX=e.aX,this.aY=e.aY,this.xRadius=e.xRadius,this.yRadius=e.yRadius,this.aStartAngle=e.aStartAngle,this.aEndAngle=e.aEndAngle,this.aClockwise=e.aClockwise,this.aRotation=e.aRotation,this}}class ZM extends Hd{constructor(e,t,i,r,s,a){super(e,t,i,i,r,s,a),this.isArcCurve=!0,this.type="ArcCurve"}}function Vd(){let n=0,e=0,t=0,i=0;function r(s,a,o,l){n=s,e=o,t=-3*s+3*a-2*o-l,i=2*s-2*a+o+l}return{initCatmullRom:function(s,a,o,l,u){r(a,o,u*(o-s),u*(l-a))},initNonuniformCatmullRom:function(s,a,o,l,u,f,d){let h=(a-s)/u-(o-s)/(u+f)+(o-a)/f,p=(o-a)/f-(l-a)/(f+d)+(l-o)/d;h*=f,p*=f,r(a,o,h,p)},calc:function(s){const a=s*s,o=a*s;return n+e*s+t*a+i*o}}}const lp=new he,cp=new he,Au=new Vd,Ru=new Vd,Cu=new Vd;class KM extends Mr{constructor(e=[],t=!1,i="centripetal",r=.5){super(),this.isCatmullRomCurve3=!0,this.type="CatmullRomCurve3",this.points=e,this.closed=t,this.curveType=i,this.tension=r}getPoint(e,t=new he){const i=t,r=this.points,s=r.length,a=(s-(this.closed?0:1))*e;let o=Math.floor(a),l=a-o;this.closed?o+=o>0?0:(Math.floor(Math.abs(o)/s)+1)*s:l===0&&o===s-1&&(o=s-2,l=1);let u,f;this.closed||o>0?u=r[(o-1)%s]:(cp.subVectors(r[0],r[1]).add(r[0]),u=cp);const d=r[o%s],h=r[(o+1)%s];if(this.closed||o+2<s?f=r[(o+2)%s]:(lp.subVectors(r[s-1],r[s-2]).add(r[s-1]),f=lp),this.curveType==="centripetal"||this.curveType==="chordal"){const p=this.curveType==="chordal"?.5:.25;let g=Math.pow(u.distanceToSquared(d),p),x=Math.pow(d.distanceToSquared(h),p),m=Math.pow(h.distanceToSquared(f),p);x<1e-4&&(x=1),g<1e-4&&(g=x),m<1e-4&&(m=x),Au.initNonuniformCatmullRom(u.x,d.x,h.x,f.x,g,x,m),Ru.initNonuniformCatmullRom(u.y,d.y,h.y,f.y,g,x,m),Cu.initNonuniformCatmullRom(u.z,d.z,h.z,f.z,g,x,m)}else this.curveType==="catmullrom"&&(Au.initCatmullRom(u.x,d.x,h.x,f.x,this.tension),Ru.initCatmullRom(u.y,d.y,h.y,f.y,this.tension),Cu.initCatmullRom(u.z,d.z,h.z,f.z,this.tension));return i.set(Au.calc(l),Ru.calc(l),Cu.calc(l)),i}copy(e){super.copy(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(r.clone())}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}toJSON(){const e=super.toJSON();e.points=[];for(let t=0,i=this.points.length;t<i;t++){const r=this.points[t];e.points.push(r.toArray())}return e.closed=this.closed,e.curveType=this.curveType,e.tension=this.tension,e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(new he().fromArray(r))}return this.closed=e.closed,this.curveType=e.curveType,this.tension=e.tension,this}}function up(n,e,t,i,r){const s=(i-e)*.5,a=(r-t)*.5,o=n*n,l=n*o;return(2*t-2*i+s+a)*l+(-3*t+3*i-2*s-a)*o+s*n+t}function QM(n,e){const t=1-n;return t*t*e}function $M(n,e){return 2*(1-n)*n*e}function jM(n,e){return n*n*e}function Ao(n,e,t,i){return QM(n,e)+$M(n,t)+jM(n,i)}function eS(n,e){const t=1-n;return t*t*t*e}function tS(n,e){const t=1-n;return 3*t*t*n*e}function nS(n,e){return 3*(1-n)*n*n*e}function iS(n,e){return n*n*n*e}function Ro(n,e,t,i,r){return eS(n,e)+tS(n,t)+nS(n,i)+iS(n,r)}class f0 extends Mr{constructor(e=new Ze,t=new Ze,i=new Ze,r=new Ze){super(),this.isCubicBezierCurve=!0,this.type="CubicBezierCurve",this.v0=e,this.v1=t,this.v2=i,this.v3=r}getPoint(e,t=new Ze){const i=t,r=this.v0,s=this.v1,a=this.v2,o=this.v3;return i.set(Ro(e,r.x,s.x,a.x,o.x),Ro(e,r.y,s.y,a.y,o.y)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}}class rS extends Mr{constructor(e=new he,t=new he,i=new he,r=new he){super(),this.isCubicBezierCurve3=!0,this.type="CubicBezierCurve3",this.v0=e,this.v1=t,this.v2=i,this.v3=r}getPoint(e,t=new he){const i=t,r=this.v0,s=this.v1,a=this.v2,o=this.v3;return i.set(Ro(e,r.x,s.x,a.x,o.x),Ro(e,r.y,s.y,a.y,o.y),Ro(e,r.z,s.z,a.z,o.z)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this.v3.copy(e.v3),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e.v3=this.v3.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this.v3.fromArray(e.v3),this}}class d0 extends Mr{constructor(e=new Ze,t=new Ze){super(),this.isLineCurve=!0,this.type="LineCurve",this.v1=e,this.v2=t}getPoint(e,t=new Ze){const i=t;return e===1?i.copy(this.v2):(i.copy(this.v2).sub(this.v1),i.multiplyScalar(e).add(this.v1)),i}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new Ze){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class sS extends Mr{constructor(e=new he,t=new he){super(),this.isLineCurve3=!0,this.type="LineCurve3",this.v1=e,this.v2=t}getPoint(e,t=new he){const i=t;return e===1?i.copy(this.v2):(i.copy(this.v2).sub(this.v1),i.multiplyScalar(e).add(this.v1)),i}getPointAt(e,t){return this.getPoint(e,t)}getTangent(e,t=new he){return t.subVectors(this.v2,this.v1).normalize()}getTangentAt(e,t){return this.getTangent(e,t)}copy(e){return super.copy(e),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class h0 extends Mr{constructor(e=new Ze,t=new Ze,i=new Ze){super(),this.isQuadraticBezierCurve=!0,this.type="QuadraticBezierCurve",this.v0=e,this.v1=t,this.v2=i}getPoint(e,t=new Ze){const i=t,r=this.v0,s=this.v1,a=this.v2;return i.set(Ao(e,r.x,s.x,a.x),Ao(e,r.y,s.y,a.y)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class aS extends Mr{constructor(e=new he,t=new he,i=new he){super(),this.isQuadraticBezierCurve3=!0,this.type="QuadraticBezierCurve3",this.v0=e,this.v1=t,this.v2=i}getPoint(e,t=new he){const i=t,r=this.v0,s=this.v1,a=this.v2;return i.set(Ao(e,r.x,s.x,a.x),Ao(e,r.y,s.y,a.y),Ao(e,r.z,s.z,a.z)),i}copy(e){return super.copy(e),this.v0.copy(e.v0),this.v1.copy(e.v1),this.v2.copy(e.v2),this}toJSON(){const e=super.toJSON();return e.v0=this.v0.toArray(),e.v1=this.v1.toArray(),e.v2=this.v2.toArray(),e}fromJSON(e){return super.fromJSON(e),this.v0.fromArray(e.v0),this.v1.fromArray(e.v1),this.v2.fromArray(e.v2),this}}class p0 extends Mr{constructor(e=[]){super(),this.isSplineCurve=!0,this.type="SplineCurve",this.points=e}getPoint(e,t=new Ze){const i=t,r=this.points,s=(r.length-1)*e,a=Math.floor(s),o=s-a,l=r[a===0?a:a-1],u=r[a],f=r[a>r.length-2?r.length-1:a+1],d=r[a>r.length-3?r.length-1:a+2];return i.set(up(o,l.x,u.x,f.x,d.x),up(o,l.y,u.y,f.y,d.y)),i}copy(e){super.copy(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(r.clone())}return this}toJSON(){const e=super.toJSON();e.points=[];for(let t=0,i=this.points.length;t<i;t++){const r=this.points[t];e.points.push(r.toArray())}return e}fromJSON(e){super.fromJSON(e),this.points=[];for(let t=0,i=e.points.length;t<i;t++){const r=e.points[t];this.points.push(new Ze().fromArray(r))}return this}}var Yf=Object.freeze({__proto__:null,ArcCurve:ZM,CatmullRomCurve3:KM,CubicBezierCurve:f0,CubicBezierCurve3:rS,EllipseCurve:Hd,LineCurve:d0,LineCurve3:sS,QuadraticBezierCurve:h0,QuadraticBezierCurve3:aS,SplineCurve:p0});class oS extends Mr{constructor(){super(),this.type="CurvePath",this.curves=[],this.autoClose=!1,this.cacheLengths=null}add(e){this.curves.push(e)}closePath(){const e=this.curves[0].getPoint(0),t=this.curves[this.curves.length-1].getPoint(1);if(!e.equals(t)){const i=e.isVector2===!0?"LineCurve":"LineCurve3";this.curves.push(new Yf[i](t,e))}return this}getPoint(e,t){const i=e*this.getLength(),r=this.getCurveLengths();let s=0;for(;s<r.length;){if(r[s]>=i){const a=r[s]-i,o=this.curves[s],l=o.getLength(),u=l===0?0:1-a/l;return o.getPointAt(u,t)}s++}return null}getLength(){const e=this.getCurveLengths();return e[e.length-1]}updateArcLengths(){this.needsUpdate=!0,this.cacheLengths=null,this.getCurveLengths()}getCurveLengths(){if(this.cacheLengths&&this.cacheLengths.length===this.curves.length)return this.cacheLengths;const e=[];let t=0;for(let i=0,r=this.curves.length;i<r;i++)t+=this.curves[i].getLength(),e.push(t);return this.cacheLengths=e,e}getSpacedPoints(e=40){const t=[];for(let i=0;i<=e;i++)t.push(this.getPoint(i/e));return this.autoClose&&t.push(t[0]),t}getPoints(e=12){const t=[];let i;for(let r=0,s=this.curves;r<s.length;r++){const a=s[r],o=a.isEllipseCurve?e*2:a.isLineCurve||a.isLineCurve3?1:a.isSplineCurve?e*a.points.length:e,l=a.getPoints(o);for(let u=0;u<l.length;u++){const f=l[u];i&&i.equals(f)||(t.push(f),i=f)}}return this.autoClose&&t.length>1&&!t[t.length-1].equals(t[0])&&t.push(t[0]),t}copy(e){super.copy(e),this.curves=[];for(let t=0,i=e.curves.length;t<i;t++){const r=e.curves[t];this.curves.push(r.clone())}return this.autoClose=e.autoClose,this.cacheLengths=null,this}toJSON(){const e=super.toJSON();e.autoClose=this.autoClose,e.curves=[];for(let t=0,i=this.curves.length;t<i;t++){const r=this.curves[t];e.curves.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.autoClose=e.autoClose,this.curves=[];for(let t=0,i=e.curves.length;t<i;t++){const r=e.curves[t];this.curves.push(new Yf[r.type]().fromJSON(r))}return this.cacheLengths=null,this}}class fp extends oS{constructor(e){super(),this.type="Path",this.currentPoint=new Ze,e&&this.setFromPoints(e)}setFromPoints(e){this.moveTo(e[0].x,e[0].y);for(let t=1,i=e.length;t<i;t++)this.lineTo(e[t].x,e[t].y);return this}moveTo(e,t){return this.currentPoint.set(e,t),this}lineTo(e,t){const i=new d0(this.currentPoint.clone(),new Ze(e,t));return this.curves.push(i),this.currentPoint.set(e,t),this}quadraticCurveTo(e,t,i,r){const s=new h0(this.currentPoint.clone(),new Ze(e,t),new Ze(i,r));return this.curves.push(s),this.currentPoint.set(i,r),this}bezierCurveTo(e,t,i,r,s,a){const o=new f0(this.currentPoint.clone(),new Ze(e,t),new Ze(i,r),new Ze(s,a));return this.curves.push(o),this.currentPoint.set(s,a),this}splineThru(e){const t=[this.currentPoint.clone()].concat(e),i=new p0(t);return this.curves.push(i),this.currentPoint.copy(e[e.length-1]),this}arc(e,t,i,r,s,a){const o=this.currentPoint.x,l=this.currentPoint.y;return this.absarc(e+o,t+l,i,r,s,a),this}absarc(e,t,i,r,s,a){return this.absellipse(e,t,i,i,r,s,a),this}ellipse(e,t,i,r,s,a,o,l){const u=this.currentPoint.x,f=this.currentPoint.y;return this.absellipse(e+u,t+f,i,r,s,a,o,l),this}absellipse(e,t,i,r,s,a,o,l){const u=new Hd(e,t,i,r,s,a,o,l);if(this.curves.length>0){const d=u.getPoint(0);d.equals(this.currentPoint)||this.lineTo(d.x,d.y)}this.curves.push(u);const f=u.getPoint(1);return this.currentPoint.copy(f),this}copy(e){return super.copy(e),this.currentPoint.copy(e.currentPoint),this}toJSON(){const e=super.toJSON();return e.currentPoint=this.currentPoint.toArray(),e}fromJSON(e){return super.fromJSON(e),this.currentPoint.fromArray(e.currentPoint),this}}class Jf extends fp{constructor(e){super(e),this.uuid=ws(),this.type="Shape",this.holes=[]}getPointsHoles(e){const t=[];for(let i=0,r=this.holes.length;i<r;i++)t[i]=this.holes[i].getPoints(e);return t}extractPoints(e){return{shape:this.getPoints(e),holes:this.getPointsHoles(e)}}copy(e){super.copy(e),this.holes=[];for(let t=0,i=e.holes.length;t<i;t++){const r=e.holes[t];this.holes.push(r.clone())}return this}toJSON(){const e=super.toJSON();e.uuid=this.uuid,e.holes=[];for(let t=0,i=this.holes.length;t<i;t++){const r=this.holes[t];e.holes.push(r.toJSON())}return e}fromJSON(e){super.fromJSON(e),this.uuid=e.uuid,this.holes=[];for(let t=0,i=e.holes.length;t<i;t++){const r=e.holes[t];this.holes.push(new fp().fromJSON(r))}return this}}function lS(n,e,t=2){const i=e&&e.length,r=i?e[0]*t:n.length;let s=m0(n,0,r,t,!0);const a=[];if(!s||s.next===s.prev)return a;let o,l,u;if(i&&(s=hS(n,e,s,t)),n.length>80*t){o=n[0],l=n[1];let f=o,d=l;for(let h=t;h<r;h+=t){const p=n[h],g=n[h+1];p<o&&(o=p),g<l&&(l=g),p>f&&(f=p),g>d&&(d=g)}u=Math.max(f-o,d-l),u=u!==0?32767/u:0}return Vo(s,a,t,o,l,u,0),a}function m0(n,e,t,i,r){let s;if(r===wS(n,e,t,i)>0)for(let a=e;a<t;a+=i)s=dp(a/i|0,n[a],n[a+1],s);else for(let a=t-i;a>=e;a-=i)s=dp(a/i|0,n[a],n[a+1],s);return s&&Ha(s,s.next)&&(Xo(s),s=s.next),s}function $s(n,e){if(!n)return n;e||(e=n);let t=n,i;do if(i=!1,!t.steiner&&(Ha(t,t.next)||un(t.prev,t,t.next)===0)){if(Xo(t),t=e=t.prev,t===t.next)break;i=!0}else t=t.next;while(i||t!==e);return e}function Vo(n,e,t,i,r,s,a){if(!n)return;!a&&s&&_S(n,i,r,s);let o=n;for(;n.prev!==n.next;){const l=n.prev,u=n.next;if(s?uS(n,i,r,s):cS(n)){e.push(l.i,n.i,u.i),Xo(n),n=u.next,o=u.next;continue}if(n=u,n===o){a?a===1?(n=fS($s(n),e),Vo(n,e,t,i,r,s,2)):a===2&&dS(n,e,t,i,r,s):Vo($s(n),e,t,i,r,s,1);break}}}function cS(n){const e=n.prev,t=n,i=n.next;if(un(e,t,i)>=0)return!1;const r=e.x,s=t.x,a=i.x,o=e.y,l=t.y,u=i.y,f=Math.min(r,s,a),d=Math.min(o,l,u),h=Math.max(r,s,a),p=Math.max(o,l,u);let g=i.next;for(;g!==e;){if(g.x>=f&&g.x<=h&&g.y>=d&&g.y<=p&&Mo(r,o,s,l,a,u,g.x,g.y)&&un(g.prev,g,g.next)>=0)return!1;g=g.next}return!0}function uS(n,e,t,i){const r=n.prev,s=n,a=n.next;if(un(r,s,a)>=0)return!1;const o=r.x,l=s.x,u=a.x,f=r.y,d=s.y,h=a.y,p=Math.min(o,l,u),g=Math.min(f,d,h),x=Math.max(o,l,u),m=Math.max(f,d,h),_=Zf(p,g,e,t,i),M=Zf(x,m,e,t,i);let T=n.prevZ,S=n.nextZ;for(;T&&T.z>=_&&S&&S.z<=M;){if(T.x>=p&&T.x<=x&&T.y>=g&&T.y<=m&&T!==r&&T!==a&&Mo(o,f,l,d,u,h,T.x,T.y)&&un(T.prev,T,T.next)>=0||(T=T.prevZ,S.x>=p&&S.x<=x&&S.y>=g&&S.y<=m&&S!==r&&S!==a&&Mo(o,f,l,d,u,h,S.x,S.y)&&un(S.prev,S,S.next)>=0))return!1;S=S.nextZ}for(;T&&T.z>=_;){if(T.x>=p&&T.x<=x&&T.y>=g&&T.y<=m&&T!==r&&T!==a&&Mo(o,f,l,d,u,h,T.x,T.y)&&un(T.prev,T,T.next)>=0)return!1;T=T.prevZ}for(;S&&S.z<=M;){if(S.x>=p&&S.x<=x&&S.y>=g&&S.y<=m&&S!==r&&S!==a&&Mo(o,f,l,d,u,h,S.x,S.y)&&un(S.prev,S,S.next)>=0)return!1;S=S.nextZ}return!0}function fS(n,e){let t=n;do{const i=t.prev,r=t.next.next;!Ha(i,r)&&g0(i,t,t.next,r)&&Wo(i,r)&&Wo(r,i)&&(e.push(i.i,t.i,r.i),Xo(t),Xo(t.next),t=n=r),t=t.next}while(t!==n);return $s(t)}function dS(n,e,t,i,r,s){let a=n;do{let o=a.next.next;for(;o!==a.prev;){if(a.i!==o.i&&MS(a,o)){let l=_0(a,o);a=$s(a,a.next),l=$s(l,l.next),Vo(a,e,t,i,r,s,0),Vo(l,e,t,i,r,s,0);return}o=o.next}a=a.next}while(a!==n)}function hS(n,e,t,i){const r=[];for(let s=0,a=e.length;s<a;s++){const o=e[s]*i,l=s<a-1?e[s+1]*i:n.length,u=m0(n,o,l,i,!1);u===u.next&&(u.steiner=!0),r.push(yS(u))}r.sort(pS);for(let s=0;s<r.length;s++)t=mS(r[s],t);return t}function pS(n,e){let t=n.x-e.x;if(t===0&&(t=n.y-e.y,t===0)){const i=(n.next.y-n.y)/(n.next.x-n.x),r=(e.next.y-e.y)/(e.next.x-e.x);t=i-r}return t}function mS(n,e){const t=vS(n,e);if(!t)return e;const i=_0(t,n);return $s(i,i.next),$s(t,t.next)}function vS(n,e){let t=e;const i=n.x,r=n.y;let s=-1/0,a;if(Ha(n,t))return t;do{if(Ha(n,t.next))return t.next;if(r<=t.y&&r>=t.next.y&&t.next.y!==t.y){const d=t.x+(r-t.y)*(t.next.x-t.x)/(t.next.y-t.y);if(d<=i&&d>s&&(s=d,a=t.x<t.next.x?t:t.next,d===i))return a}t=t.next}while(t!==e);if(!a)return null;const o=a,l=a.x,u=a.y;let f=1/0;t=a;do{if(i>=t.x&&t.x>=l&&i!==t.x&&v0(r<u?i:s,r,l,u,r<u?s:i,r,t.x,t.y)){const d=Math.abs(r-t.y)/(i-t.x);Wo(t,n)&&(d<f||d===f&&(t.x>a.x||t.x===a.x&&gS(a,t)))&&(a=t,f=d)}t=t.next}while(t!==o);return a}function gS(n,e){return un(n.prev,n,e.prev)<0&&un(e.next,n,n.next)<0}function _S(n,e,t,i){let r=n;do r.z===0&&(r.z=Zf(r.x,r.y,e,t,i)),r.prevZ=r.prev,r.nextZ=r.next,r=r.next;while(r!==n);r.prevZ.nextZ=null,r.prevZ=null,xS(r)}function xS(n){let e,t=1;do{let i=n,r;n=null;let s=null;for(e=0;i;){e++;let a=i,o=0;for(let u=0;u<t&&(o++,a=a.nextZ,!!a);u++);let l=t;for(;o>0||l>0&&a;)o!==0&&(l===0||!a||i.z<=a.z)?(r=i,i=i.nextZ,o--):(r=a,a=a.nextZ,l--),s?s.nextZ=r:n=r,r.prevZ=s,s=r;i=a}s.nextZ=null,t*=2}while(e>1);return n}function Zf(n,e,t,i,r){return n=(n-t)*r|0,e=(e-i)*r|0,n=(n|n<<8)&16711935,n=(n|n<<4)&252645135,n=(n|n<<2)&858993459,n=(n|n<<1)&1431655765,e=(e|e<<8)&16711935,e=(e|e<<4)&252645135,e=(e|e<<2)&858993459,e=(e|e<<1)&1431655765,n|e<<1}function yS(n){let e=n,t=n;do(e.x<t.x||e.x===t.x&&e.y<t.y)&&(t=e),e=e.next;while(e!==n);return t}function v0(n,e,t,i,r,s,a,o){return(r-a)*(e-o)>=(n-a)*(s-o)&&(n-a)*(i-o)>=(t-a)*(e-o)&&(t-a)*(s-o)>=(r-a)*(i-o)}function Mo(n,e,t,i,r,s,a,o){return!(n===a&&e===o)&&v0(n,e,t,i,r,s,a,o)}function MS(n,e){return n.next.i!==e.i&&n.prev.i!==e.i&&!SS(n,e)&&(Wo(n,e)&&Wo(e,n)&&bS(n,e)&&(un(n.prev,n,e.prev)||un(n,e.prev,e))||Ha(n,e)&&un(n.prev,n,n.next)>0&&un(e.prev,e,e.next)>0)}function un(n,e,t){return(e.y-n.y)*(t.x-e.x)-(e.x-n.x)*(t.y-e.y)}function Ha(n,e){return n.x===e.x&&n.y===e.y}function g0(n,e,t,i){const r=kl(un(n,e,t)),s=kl(un(n,e,i)),a=kl(un(t,i,n)),o=kl(un(t,i,e));return!!(r!==s&&a!==o||r===0&&Ol(n,t,e)||s===0&&Ol(n,i,e)||a===0&&Ol(t,n,i)||o===0&&Ol(t,e,i))}function Ol(n,e,t){return e.x<=Math.max(n.x,t.x)&&e.x>=Math.min(n.x,t.x)&&e.y<=Math.max(n.y,t.y)&&e.y>=Math.min(n.y,t.y)}function kl(n){return n>0?1:n<0?-1:0}function SS(n,e){let t=n;do{if(t.i!==n.i&&t.next.i!==n.i&&t.i!==e.i&&t.next.i!==e.i&&g0(t,t.next,n,e))return!0;t=t.next}while(t!==n);return!1}function Wo(n,e){return un(n.prev,n,n.next)<0?un(n,e,n.next)>=0&&un(n,n.prev,e)>=0:un(n,e,n.prev)<0||un(n,n.next,e)<0}function bS(n,e){let t=n,i=!1;const r=(n.x+e.x)/2,s=(n.y+e.y)/2;do t.y>s!=t.next.y>s&&t.next.y!==t.y&&r<(t.next.x-t.x)*(s-t.y)/(t.next.y-t.y)+t.x&&(i=!i),t=t.next;while(t!==n);return i}function _0(n,e){const t=Kf(n.i,n.x,n.y),i=Kf(e.i,e.x,e.y),r=n.next,s=e.prev;return n.next=e,e.prev=n,t.next=r,r.prev=t,i.next=t,t.prev=i,s.next=i,i.prev=s,i}function dp(n,e,t,i){const r=Kf(n,e,t);return i?(r.next=i.next,r.prev=i,i.next.prev=r,i.next=r):(r.prev=r,r.next=r),r}function Xo(n){n.next.prev=n.prev,n.prev.next=n.next,n.prevZ&&(n.prevZ.nextZ=n.nextZ),n.nextZ&&(n.nextZ.prevZ=n.prevZ)}function Kf(n,e,t){return{i:n,x:e,y:t,prev:null,next:null,z:0,prevZ:null,nextZ:null,steiner:!1}}function wS(n,e,t,i){let r=0;for(let s=e,a=t-i;s<t;s+=i)r+=(n[a]-n[s])*(n[s+1]+n[a+1]),a=s;return r}class ES{static triangulate(e,t,i=2){return lS(e,t,i)}}class wa{static area(e){const t=e.length;let i=0;for(let r=t-1,s=0;s<t;r=s++)i+=e[r].x*e[s].y-e[s].x*e[r].y;return i*.5}static isClockWise(e){return wa.area(e)<0}static triangulateShape(e,t){const i=[],r=[],s=[];hp(e),pp(i,e);let a=e.length;t.forEach(hp);for(let l=0;l<t.length;l++)r.push(a),a+=t[l].length,pp(i,t[l]);const o=ES.triangulate(i,r);for(let l=0;l<o.length;l+=3)s.push(o.slice(l,l+3));return s}}function hp(n){const e=n.length;e>2&&n[e-1].equals(n[0])&&n.pop()}function pp(n,e){for(let t=0;t<e.length;t++)n.push(e[t].x),n.push(e[t].y)}class bc extends Zn{constructor(e=new Jf([new Ze(.5,.5),new Ze(-.5,.5),new Ze(-.5,-.5),new Ze(.5,-.5)]),t={}){super(),this.type="ExtrudeGeometry",this.parameters={shapes:e,options:t},e=Array.isArray(e)?e:[e];const i=this,r=[],s=[];for(let o=0,l=e.length;o<l;o++){const u=e[o];a(u)}this.setAttribute("position",new nn(r,3)),this.setAttribute("uv",new nn(s,2)),this.computeVertexNormals();function a(o){const l=[],u=t.curveSegments!==void 0?t.curveSegments:12,f=t.steps!==void 0?t.steps:1,d=t.depth!==void 0?t.depth:1;let h=t.bevelEnabled!==void 0?t.bevelEnabled:!0,p=t.bevelThickness!==void 0?t.bevelThickness:.2,g=t.bevelSize!==void 0?t.bevelSize:p-.1,x=t.bevelOffset!==void 0?t.bevelOffset:0,m=t.bevelSegments!==void 0?t.bevelSegments:3;const _=t.extrudePath,M=t.UVGenerator!==void 0?t.UVGenerator:TS;let T,S=!1,R,E,v,y;if(_){T=_.getSpacedPoints(f),S=!0,h=!1;const O=_.isCatmullRomCurve3?_.closed:!1;R=_.computeFrenetFrames(f,O),E=new he,v=new he,y=new he}h||(m=0,p=0,g=0,x=0);const C=o.extractPoints(u);let w=C.shape;const A=C.holes;!wa.isClockWise(w)&&(w=w.reverse());for(let O=0,q=A.length;O<q;O++){const ie=A[O];wa.isClockWise(ie)&&(A[O]=ie.reverse())}function P(O){const ie=10000000000000001e-36;let Se=O[0];for(let ye=1;ye<=O.length;ye++){const H=ye%O.length,X=O[H],ge=X.x-Se.x,le=X.y-Se.y,ue=ge*ge+le*le,F=Math.max(Math.abs(X.x),Math.abs(X.y),Math.abs(Se.x),Math.abs(Se.y)),Ne=ie*F*F;if(ue<=Ne){O.splice(H,1),ye--;continue}Se=X}}P(w),A.forEach(P);const N=A.length,k=w;for(let O=0;O<N;O++){const q=A[O];w=w.concat(q)}function W(O,q,ie){return q||zt("ExtrudeGeometry: vec does not exist"),O.clone().addScaledVector(q,ie)}const B=w.length;function ne(O,q,ie){let Se,ye,H;const X=O.x-q.x,ge=O.y-q.y,le=ie.x-O.x,ue=ie.y-O.y,F=X*X+ge*ge,Ne=X*ue-ge*le;if(Math.abs(Ne)>Number.EPSILON){const Pe=Math.sqrt(F),Ie=Math.sqrt(le*le+ue*ue),be=q.x-ge/Pe,Qe=q.y+X/Pe,Je=ie.x-ue/Ie,$e=ie.y+le/Ie,I=((Je-be)*ue-($e-Qe)*le)/(X*ue-ge*le);Se=be+X*I-O.x,ye=Qe+ge*I-O.y;const b=Se*Se+ye*ye;if(b<=2)return new Ze(Se,ye);H=Math.sqrt(b/2)}else{let Pe=!1;X>Number.EPSILON?le>Number.EPSILON&&(Pe=!0):X<-Number.EPSILON?le<-Number.EPSILON&&(Pe=!0):Math.sign(ge)===Math.sign(ue)&&(Pe=!0),Pe?(Se=-ge,ye=X,H=Math.sqrt(F)):(Se=X,ye=ge,H=Math.sqrt(F/2))}return new Ze(Se/H,ye/H)}const K=[];for(let O=0,q=k.length,ie=q-1,Se=O+1;O<q;O++,ie++,Se++)ie===q&&(ie=0),Se===q&&(Se=0),K[O]=ne(k[O],k[ie],k[Se]);const j=[];let de,xe=K.concat();for(let O=0,q=N;O<q;O++){const ie=A[O];de=[];for(let Se=0,ye=ie.length,H=ye-1,X=Se+1;Se<ye;Se++,H++,X++)H===ye&&(H=0),X===ye&&(X=0),de[Se]=ne(ie[Se],ie[H],ie[X]);j.push(de),xe=xe.concat(de)}let pe;if(m===0)pe=wa.triangulateShape(k,A);else{const O=[],q=[];for(let ie=0;ie<m;ie++){const Se=ie/m,ye=p*Math.cos(Se*Math.PI/2),H=g*Math.sin(Se*Math.PI/2)+x;for(let X=0,ge=k.length;X<ge;X++){const le=W(k[X],K[X],H);se(le.x,le.y,-ye),Se===0&&O.push(le)}for(let X=0,ge=N;X<ge;X++){const le=A[X];de=j[X];const ue=[];for(let F=0,Ne=le.length;F<Ne;F++){const Pe=W(le[F],de[F],H);se(Pe.x,Pe.y,-ye),Se===0&&ue.push(Pe)}Se===0&&q.push(ue)}}pe=wa.triangulateShape(O,q)}const ee=pe.length,ve=g+x;for(let O=0;O<B;O++){const q=h?W(w[O],xe[O],ve):w[O];S?(v.copy(R.normals[0]).multiplyScalar(q.x),E.copy(R.binormals[0]).multiplyScalar(q.y),y.copy(T[0]).add(v).add(E),se(y.x,y.y,y.z)):se(q.x,q.y,0)}for(let O=1;O<=f;O++)for(let q=0;q<B;q++){const ie=h?W(w[q],xe[q],ve):w[q];S?(v.copy(R.normals[O]).multiplyScalar(ie.x),E.copy(R.binormals[O]).multiplyScalar(ie.y),y.copy(T[O]).add(v).add(E),se(y.x,y.y,y.z)):se(ie.x,ie.y,d/f*O)}for(let O=m-1;O>=0;O--){const q=O/m,ie=p*Math.cos(q*Math.PI/2),Se=g*Math.sin(q*Math.PI/2)+x;for(let ye=0,H=k.length;ye<H;ye++){const X=W(k[ye],K[ye],Se);se(X.x,X.y,d+ie)}for(let ye=0,H=A.length;ye<H;ye++){const X=A[ye];de=j[ye];for(let ge=0,le=X.length;ge<le;ge++){const ue=W(X[ge],de[ge],Se);S?se(ue.x,ue.y+T[f-1].y,T[f-1].x+ie):se(ue.x,ue.y,d+ie)}}}Me(),re();function Me(){const O=r.length/3;if(h){let q=0,ie=B*q;for(let Se=0;Se<ee;Se++){const ye=pe[Se];Q(ye[2]+ie,ye[1]+ie,ye[0]+ie)}q=f+m*2,ie=B*q;for(let Se=0;Se<ee;Se++){const ye=pe[Se];Q(ye[0]+ie,ye[1]+ie,ye[2]+ie)}}else{for(let q=0;q<ee;q++){const ie=pe[q];Q(ie[2],ie[1],ie[0])}for(let q=0;q<ee;q++){const ie=pe[q];Q(ie[0]+B*f,ie[1]+B*f,ie[2]+B*f)}}i.addGroup(O,r.length/3-O,0)}function re(){const O=r.length/3;let q=0;V(k,q),q+=k.length;for(let ie=0,Se=A.length;ie<Se;ie++){const ye=A[ie];V(ye,q),q+=ye.length}i.addGroup(O,r.length/3-O,1)}function V(O,q){let ie=O.length;for(;--ie>=0;){const Se=ie;let ye=ie-1;ye<0&&(ye=O.length-1);for(let H=0,X=f+m*2;H<X;H++){const ge=B*H,le=B*(H+1),ue=q+Se+ge,F=q+ye+ge,Ne=q+ye+le,Pe=q+Se+le;ae(ue,F,Ne,Pe)}}}function se(O,q,ie){l.push(O),l.push(q),l.push(ie)}function Q(O,q,ie){Y(O),Y(q),Y(ie);const Se=r.length/3,ye=M.generateTopUV(i,r,Se-3,Se-2,Se-1);te(ye[0]),te(ye[1]),te(ye[2])}function ae(O,q,ie,Se){Y(O),Y(q),Y(Se),Y(q),Y(ie),Y(Se);const ye=r.length/3,H=M.generateSideWallUV(i,r,ye-6,ye-3,ye-2,ye-1);te(H[0]),te(H[1]),te(H[3]),te(H[1]),te(H[2]),te(H[3])}function Y(O){r.push(l[O*3+0]),r.push(l[O*3+1]),r.push(l[O*3+2])}function te(O){s.push(O.x),s.push(O.y)}}}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}toJSON(){const e=super.toJSON(),t=this.parameters.shapes,i=this.parameters.options;return AS(t,i,e)}static fromJSON(e,t){const i=[];for(let s=0,a=e.shapes.length;s<a;s++){const o=t[e.shapes[s]];i.push(o)}const r=e.options.extrudePath;return r!==void 0&&(e.options.extrudePath=new Yf[r.type]().fromJSON(r)),new bc(i,e.options)}}const TS={generateTopUV:function(n,e,t,i,r){const s=e[t*3],a=e[t*3+1],o=e[i*3],l=e[i*3+1],u=e[r*3],f=e[r*3+1];return[new Ze(s,a),new Ze(o,l),new Ze(u,f)]},generateSideWallUV:function(n,e,t,i,r,s){const a=e[t*3],o=e[t*3+1],l=e[t*3+2],u=e[i*3],f=e[i*3+1],d=e[i*3+2],h=e[r*3],p=e[r*3+1],g=e[r*3+2],x=e[s*3],m=e[s*3+1],_=e[s*3+2];return Math.abs(o-f)<Math.abs(a-u)?[new Ze(a,1-l),new Ze(u,1-d),new Ze(h,1-g),new Ze(x,1-_)]:[new Ze(o,1-l),new Ze(f,1-d),new Ze(p,1-g),new Ze(m,1-_)]}};function AS(n,e,t){if(t.shapes=[],Array.isArray(n))for(let i=0,r=n.length;i<r;i++){const s=n[i];t.shapes.push(s.uuid)}else t.shapes.push(n.uuid);return t.options=Object.assign({},e),e.extrudePath!==void 0&&(t.options.extrudePath=e.extrudePath.toJSON()),t}class ms extends Zn{constructor(e=1,t=1,i=1,r=1){super(),this.type="PlaneGeometry",this.parameters={width:e,height:t,widthSegments:i,heightSegments:r};const s=e/2,a=t/2,o=Math.floor(i),l=Math.floor(r),u=o+1,f=l+1,d=e/o,h=t/l,p=[],g=[],x=[],m=[];for(let _=0;_<f;_++){const M=_*h-a;for(let T=0;T<u;T++){const S=T*d-s;g.push(S,-M,0),x.push(0,0,1),m.push(T/o),m.push(1-_/l)}}for(let _=0;_<l;_++)for(let M=0;M<o;M++){const T=M+u*_,S=M+u*(_+1),R=M+1+u*(_+1),E=M+1+u*_;p.push(T,S,E),p.push(S,R,E)}this.setIndex(p),this.setAttribute("position",new nn(g,3)),this.setAttribute("normal",new nn(x,3)),this.setAttribute("uv",new nn(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new ms(e.width,e.height,e.widthSegments,e.heightSegments)}}class qo extends Zn{constructor(e=.5,t=1,i=32,r=1,s=0,a=Math.PI*2){super(),this.type="RingGeometry",this.parameters={innerRadius:e,outerRadius:t,thetaSegments:i,phiSegments:r,thetaStart:s,thetaLength:a},i=Math.max(3,i),r=Math.max(1,r);const o=[],l=[],u=[],f=[];let d=e;const h=(t-e)/r,p=new he,g=new Ze;for(let x=0;x<=r;x++){for(let m=0;m<=i;m++){const _=s+m/i*a;p.x=d*Math.cos(_),p.y=d*Math.sin(_),l.push(p.x,p.y,p.z),u.push(0,0,1),g.x=(p.x/t+1)/2,g.y=(p.y/t+1)/2,f.push(g.x,g.y)}d+=h}for(let x=0;x<r;x++){const m=x*(i+1);for(let _=0;_<i;_++){const M=_+m,T=M,S=M+i+1,R=M+i+2,E=M+1;o.push(T,S,E),o.push(S,R,E)}}this.setIndex(o),this.setAttribute("position",new nn(l,3)),this.setAttribute("normal",new nn(u,3)),this.setAttribute("uv",new nn(f,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new qo(e.innerRadius,e.outerRadius,e.thetaSegments,e.phiSegments,e.thetaStart,e.thetaLength)}}class Pa extends Zn{constructor(e=1,t=32,i=16,r=0,s=Math.PI*2,a=0,o=Math.PI){super(),this.type="SphereGeometry",this.parameters={radius:e,widthSegments:t,heightSegments:i,phiStart:r,phiLength:s,thetaStart:a,thetaLength:o},t=Math.max(3,Math.floor(t)),i=Math.max(2,Math.floor(i));const l=Math.min(a+o,Math.PI);let u=0;const f=[],d=new he,h=new he,p=[],g=[],x=[],m=[];for(let _=0;_<=i;_++){const M=[],T=_/i,S=a+T*o,R=e*Math.cos(S),E=Math.sqrt(e*e-R*R);let v=0;_===0&&a===0?v=.5/t:_===i&&l===Math.PI&&(v=-.5/t);for(let y=0;y<=t;y++){const C=y/t,w=r+C*s;d.x=-E*Math.cos(w),d.y=R,d.z=E*Math.sin(w),g.push(d.x,d.y,d.z),h.copy(d).normalize(),x.push(h.x,h.y,h.z),m.push(C+v,1-T),M.push(u++)}f.push(M)}for(let _=0;_<i;_++)for(let M=0;M<t;M++){const T=f[_][M+1],S=f[_][M],R=f[_+1][M],E=f[_+1][M+1];(_!==0||a>0)&&p.push(T,S,E),(_!==i-1||l<Math.PI)&&p.push(S,R,E)}this.setIndex(p),this.setAttribute("position",new nn(g,3)),this.setAttribute("normal",new nn(x,3)),this.setAttribute("uv",new nn(m,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new Pa(e.radius,e.widthSegments,e.heightSegments,e.phiStart,e.phiLength,e.thetaStart,e.thetaLength)}}class js extends Zn{constructor(e=1,t=.4,i=12,r=48,s=Math.PI*2,a=0,o=Math.PI*2){super(),this.type="TorusGeometry",this.parameters={radius:e,tube:t,radialSegments:i,tubularSegments:r,arc:s,thetaStart:a,thetaLength:o},i=Math.floor(i),r=Math.floor(r);const l=[],u=[],f=[],d=[],h=new he,p=new he,g=new he;for(let x=0;x<=i;x++){const m=a+x/i*o;for(let _=0;_<=r;_++){const M=_/r*s;p.x=(e+t*Math.cos(m))*Math.cos(M),p.y=(e+t*Math.cos(m))*Math.sin(M),p.z=t*Math.sin(m),u.push(p.x,p.y,p.z),h.x=e*Math.cos(M),h.y=e*Math.sin(M),g.subVectors(p,h).normalize(),f.push(g.x,g.y,g.z),d.push(_/r),d.push(x/i)}}for(let x=1;x<=i;x++)for(let m=1;m<=r;m++){const _=(r+1)*x+m-1,M=(r+1)*(x-1)+m-1,T=(r+1)*(x-1)+m,S=(r+1)*x+m;l.push(_,M,S),l.push(M,T,S)}this.setIndex(l),this.setAttribute("position",new nn(u,3)),this.setAttribute("normal",new nn(f,3)),this.setAttribute("uv",new nn(d,2))}copy(e){return super.copy(e),this.parameters=Object.assign({},e.parameters),this}static fromJSON(e){return new js(e.radius,e.tube,e.radialSegments,e.tubularSegments,e.arc,e.thetaStart,e.thetaLength)}}function Va(n){const e={};for(const t in n){e[t]={};for(const i in n[t]){const r=n[t][i];if(mp(r))r.isRenderTargetTexture?(wt("UniformsUtils: Textures of render targets cannot be cloned via cloneUniforms() or mergeUniforms()."),e[t][i]=null):e[t][i]=r.clone();else if(Array.isArray(r))if(mp(r[0])){const s=[];for(let a=0,o=r.length;a<o;a++)s[a]=r[a].clone();e[t][i]=s}else e[t][i]=r.slice();else e[t][i]=r}}return e}function $n(n){const e={};for(let t=0;t<n.length;t++){const i=Va(n[t]);for(const r in i)e[r]=i[r]}return e}function mp(n){return n&&(n.isColor||n.isMatrix3||n.isMatrix4||n.isVector2||n.isVector3||n.isVector4||n.isTexture||n.isQuaternion)}function RS(n){const e=[];for(let t=0;t<n.length;t++)e.push(n[t].clone());return e}function x0(n){const e=n.getRenderTarget();return e===null?n.outputColorSpace:e.isXRRenderTarget===!0?e.texture.colorSpace:Ot.workingColorSpace}const CS={clone:Va,merge:$n};var PS=`void main() {
	gl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );
}`,LS=`void main() {
	gl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );
}`;class Zi extends Ts{constructor(e){super(),this.isShaderMaterial=!0,this.type="ShaderMaterial",this.defines={},this.uniforms={},this.uniformsGroups=[],this.vertexShader=PS,this.fragmentShader=LS,this.linewidth=1,this.wireframe=!1,this.wireframeLinewidth=1,this.fog=!1,this.lights=!1,this.clipping=!1,this.forceSinglePass=!0,this.extensions={clipCullDistance:!1,multiDraw:!1},this.defaultAttributeValues={color:[1,1,1],uv:[0,0],uv1:[0,0]},this.index0AttributeName=void 0,this.uniformsNeedUpdate=!1,this.glslVersion=null,e!==void 0&&this.setValues(e)}copy(e){return super.copy(e),this.fragmentShader=e.fragmentShader,this.vertexShader=e.vertexShader,this.uniforms=Va(e.uniforms),this.uniformsGroups=RS(e.uniformsGroups),this.defines=Object.assign({},e.defines),this.linewidth=e.linewidth,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.fog=e.fog,this.lights=e.lights,this.clipping=e.clipping,this.extensions=Object.assign({},e.extensions),this.glslVersion=e.glslVersion,this.defaultAttributeValues=Object.assign({},e.defaultAttributeValues),this.index0AttributeName=e.index0AttributeName,this.uniformsNeedUpdate=e.uniformsNeedUpdate,this}toJSON(e){const t=super.toJSON(e);t.glslVersion=this.glslVersion,t.uniforms={};for(const r in this.uniforms){const a=this.uniforms[r].value;a&&a.isTexture?t.uniforms[r]={type:"t",value:a.toJSON(e).uuid}:a&&a.isColor?t.uniforms[r]={type:"c",value:a.getHex()}:a&&a.isVector2?t.uniforms[r]={type:"v2",value:a.toArray()}:a&&a.isVector3?t.uniforms[r]={type:"v3",value:a.toArray()}:a&&a.isVector4?t.uniforms[r]={type:"v4",value:a.toArray()}:a&&a.isMatrix3?t.uniforms[r]={type:"m3",value:a.toArray()}:a&&a.isMatrix4?t.uniforms[r]={type:"m4",value:a.toArray()}:t.uniforms[r]={value:a}}Object.keys(this.defines).length>0&&(t.defines=this.defines),t.vertexShader=this.vertexShader,t.fragmentShader=this.fragmentShader,t.lights=this.lights,t.clipping=this.clipping;const i={};for(const r in this.extensions)this.extensions[r]===!0&&(i[r]=!0);return Object.keys(i).length>0&&(t.extensions=i),t}fromJSON(e,t){if(super.fromJSON(e,t),e.uniforms!==void 0)for(const i in e.uniforms){const r=e.uniforms[i];switch(this.uniforms[i]={},r.type){case"t":this.uniforms[i].value=t[r.value]||null;break;case"c":this.uniforms[i].value=new Pt().setHex(r.value);break;case"v2":this.uniforms[i].value=new Ze().fromArray(r.value);break;case"v3":this.uniforms[i].value=new he().fromArray(r.value);break;case"v4":this.uniforms[i].value=new cn().fromArray(r.value);break;case"m3":this.uniforms[i].value=new Et().fromArray(r.value);break;case"m4":this.uniforms[i].value=new Yt().fromArray(r.value);break;default:this.uniforms[i].value=r.value}}if(e.defines!==void 0&&(this.defines=e.defines),e.vertexShader!==void 0&&(this.vertexShader=e.vertexShader),e.fragmentShader!==void 0&&(this.fragmentShader=e.fragmentShader),e.glslVersion!==void 0&&(this.glslVersion=e.glslVersion),e.extensions!==void 0)for(const i in e.extensions)this.extensions[i]=e.extensions[i];return e.lights!==void 0&&(this.lights=e.lights),e.clipping!==void 0&&(this.clipping=e.clipping),this}}class NS extends Zi{constructor(e){super(e),this.isRawShaderMaterial=!0,this.type="RawShaderMaterial"}}class Yo extends Ts{constructor(e){super(),this.isMeshStandardMaterial=!0,this.type="MeshStandardMaterial",this.defines={STANDARD:""},this.color=new Pt(16777215),this.roughness=1,this.metalness=0,this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new Pt(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=vc,this.normalScale=new Ze(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.roughnessMap=null,this.metalnessMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new Jr,this.envMapIntensity=1,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.defines={STANDARD:""},this.color.copy(e.color),this.roughness=e.roughness,this.metalness=e.metalness,this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.roughnessMap=e.roughnessMap,this.metalnessMap=e.metalnessMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.envMapIntensity=e.envMapIntensity,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.flatShading=e.flatShading,this.fog=e.fog,this}}class IS extends Ts{constructor(e){super(),this.isMeshLambertMaterial=!0,this.type="MeshLambertMaterial",this.color=new Pt(16777215),this.map=null,this.lightMap=null,this.lightMapIntensity=1,this.aoMap=null,this.aoMapIntensity=1,this.emissive=new Pt(0),this.emissiveIntensity=1,this.emissiveMap=null,this.bumpMap=null,this.bumpScale=1,this.normalMap=null,this.normalMapType=vc,this.normalScale=new Ze(1,1),this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.specularMap=null,this.alphaMap=null,this.envMap=null,this.envMapRotation=new Jr,this.combine=Pd,this.reflectivity=1,this.envMapIntensity=1,this.refractionRatio=.98,this.wireframe=!1,this.wireframeLinewidth=1,this.wireframeLinecap="round",this.wireframeLinejoin="round",this.flatShading=!1,this.fog=!0,this.setValues(e)}copy(e){return super.copy(e),this.color.copy(e.color),this.map=e.map,this.lightMap=e.lightMap,this.lightMapIntensity=e.lightMapIntensity,this.aoMap=e.aoMap,this.aoMapIntensity=e.aoMapIntensity,this.emissive.copy(e.emissive),this.emissiveMap=e.emissiveMap,this.emissiveIntensity=e.emissiveIntensity,this.bumpMap=e.bumpMap,this.bumpScale=e.bumpScale,this.normalMap=e.normalMap,this.normalMapType=e.normalMapType,this.normalScale.copy(e.normalScale),this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.specularMap=e.specularMap,this.alphaMap=e.alphaMap,this.envMap=e.envMap,this.envMapRotation.copy(e.envMapRotation),this.combine=e.combine,this.reflectivity=e.reflectivity,this.envMapIntensity=e.envMapIntensity,this.refractionRatio=e.refractionRatio,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this.wireframeLinecap=e.wireframeLinecap,this.wireframeLinejoin=e.wireframeLinejoin,this.flatShading=e.flatShading,this.fog=e.fog,this}}class DS extends Ts{constructor(e){super(),this.isMeshDepthMaterial=!0,this.type="MeshDepthMaterial",this.depthPacking=uM,this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.wireframe=!1,this.wireframeLinewidth=1,this.setValues(e)}copy(e){return super.copy(e),this.depthPacking=e.depthPacking,this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this.wireframe=e.wireframe,this.wireframeLinewidth=e.wireframeLinewidth,this}}class US extends Ts{constructor(e){super(),this.isMeshDistanceMaterial=!0,this.type="MeshDistanceMaterial",this.map=null,this.alphaMap=null,this.displacementMap=null,this.displacementScale=1,this.displacementBias=0,this.setValues(e)}copy(e){return super.copy(e),this.map=e.map,this.alphaMap=e.alphaMap,this.displacementMap=e.displacementMap,this.displacementScale=e.displacementScale,this.displacementBias=e.displacementBias,this}}class Wd extends bn{static registerNode(e){this.prototype._lightNode=e}constructor(e,t=1){super(),this.isLight=!0,this.type="Light",this.color=new Pt(e),this.intensity=t}copy(e,t){return super.copy(e,t),this.color.copy(e.color),this.intensity=e.intensity,this}toJSON(e){const t=super.toJSON(e);return t.object.color=this.color.getHex(),t.object.intensity=this.intensity,t}}const Pu=new Yt,vp=new he,gp=new he;class Xd{constructor(e){this.camera=e,this.intensity=1,this.bias=0,this.biasNode=null,this.filterNode=null,this.shadowNode=null,this.normalBias=0,this.radius=1,this.blurSamples=8,this.mapSize=new Ze(512,512),this.mapType=Si,this.map=null,this.mapPass=null,this.matrix=new Yt,this.autoUpdate=!0,this.needsUpdate=!1,this._frustum=new Ho,this._frameExtents=new Ze(1,1),this._viewportCount=1,this._viewports=[new cn(0,0,1,1)]}getViewportCount(){return this._viewportCount}getCamera(){return this.camera}getFrustum(){return this._frustum}updateMatrices(e){const t=this.camera;vp.setFromMatrixPosition(e.matrixWorld),t.position.copy(vp),gp.setFromMatrixPosition(e.target.matrixWorld),t.lookAt(gp),t.updateMatrixWorld(),this._updateMatrix(t,this.matrix,this._frustum)}_updateMatrix(e,t,i,r){Pu.multiplyMatrices(e.projectionMatrix,e.matrixWorldInverse),i.setFromProjectionMatrix(Pu,e.coordinateSystem,e.reversedDepth);const s=this._frameExtents,a=r?r.z/s.x:1,o=r?r.w/s.y:1,l=r?r.x/s.x:0,u=r?r.y/s.y:0;e.coordinateSystem===Go||e.reversedDepth?t.set(.5*a,0,0,.5*a+l,0,.5*o,0,.5*o+u,0,0,1,0,0,0,0,1):t.set(.5*a,0,0,.5*a+l,0,.5*o,0,.5*o+u,0,0,.5,.5,0,0,0,1),t.multiply(Pu)}getViewport(e){return this._viewports[e]}getFrameExtents(){return this._frameExtents}dispose(){this.map&&this.map.dispose(),this.mapPass&&this.mapPass.dispose()}copy(e){return this.camera=e.camera.clone(),this.intensity=e.intensity,this.bias=e.bias,this.radius=e.radius,this.autoUpdate=e.autoUpdate,this.needsUpdate=e.needsUpdate,this.normalBias=e.normalBias,this.blurSamples=e.blurSamples,this.mapSize.copy(e.mapSize),this.mapType=e.mapType,this.biasNode=e.biasNode,this.filterNode=e.filterNode,this}clone(){return new this.constructor().copy(this)}toJSON(){const e={};return e.intensity=this.intensity,e.bias=this.bias,e.normalBias=this.normalBias,e.radius=this.radius,e.autoUpdate=this.autoUpdate,e.blurSamples=this.blurSamples,e.mapSize=this.mapSize.toArray(),e.mapType=this.mapType,e.camera=this.camera.toJSON(!1).object,delete e.camera.matrix,e}}const Fl=new he,zl=new Ss,nr=new he;class y0 extends bn{constructor(){super(),this.isCamera=!0,this.type="Camera",this.matrixWorldInverse=new Yt,this.projectionMatrix=new Yt,this.projectionMatrixInverse=new Yt,this.coordinateSystem=Ji,this._reversedDepth=!1}get reversedDepth(){return this._reversedDepth}copy(e,t){return super.copy(e,t),this.matrixWorldInverse.copy(e.matrixWorldInverse),this.projectionMatrix.copy(e.projectionMatrix),this.projectionMatrixInverse.copy(e.projectionMatrixInverse),this.coordinateSystem=e.coordinateSystem,this}getWorldDirection(e){return super.getWorldDirection(e).negate()}updateMatrixWorld(e){super.updateMatrixWorld(e),this.matrixWorld.decompose(Fl,zl,nr),nr.x===1&&nr.y===1&&nr.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(Fl,zl,nr.set(1,1,1)).invert()}updateWorldMatrix(e,t,i=!1){const r=super.updateWorldMatrix(e,t,i);return this.matrixWorld.decompose(Fl,zl,nr),nr.x===1&&nr.y===1&&nr.z===1?this.matrixWorldInverse.copy(this.matrixWorld).invert():this.matrixWorldInverse.compose(Fl,zl,nr.set(1,1,1)).invert(),r}clone(){return new this.constructor().copy(this)}}const ts=new he,_p=new Ze,xp=new Ze;class Mi extends y0{constructor(e=50,t=1,i=.1,r=2e3){super(),this.isPerspectiveCamera=!0,this.type="PerspectiveCamera",this.fov=e,this.zoom=1,this.near=i,this.far=r,this.focus=10,this.aspect=t,this.view=null,this.filmGauge=35,this.filmOffset=0,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.fov=e.fov,this.zoom=e.zoom,this.near=e.near,this.far=e.far,this.focus=e.focus,this.aspect=e.aspect,this.view=e.view===null?null:Object.assign({},e.view),this.filmGauge=e.filmGauge,this.filmOffset=e.filmOffset,this}setFocalLength(e){const t=.5*this.getFilmHeight()/e;this.fov=Mc*2*Math.atan(t),this.updateProjectionMatrix()}getFocalLength(){const e=Math.tan(nu*.5*this.fov);return .5*this.getFilmHeight()/e}getEffectiveFOV(){return Mc*2*Math.atan(Math.tan(nu*.5*this.fov)/this.zoom)}getFilmWidth(){return this.filmGauge*Math.min(this.aspect,1)}getFilmHeight(){return this.filmGauge/Math.max(this.aspect,1)}getViewBounds(e,t,i){ts.set(-1,-1,.5).applyMatrix4(this.projectionMatrixInverse),t.set(ts.x,ts.y).multiplyScalar(-e/ts.z),ts.set(1,1,.5).applyMatrix4(this.projectionMatrixInverse),i.set(ts.x,ts.y).multiplyScalar(-e/ts.z)}getViewSize(e,t){return this.getViewBounds(e,_p,xp),t.subVectors(xp,_p)}setViewOffset(e,t,i,r,s,a){this.aspect=e/t,this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=i,this.view.offsetY=r,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){const e=this.near;let t=e*Math.tan(nu*.5*this.fov)/this.zoom,i=2*t,r=this.aspect*i,s=-.5*r;const a=this.view;if(this.view!==null&&this.view.enabled){const l=a.fullWidth,u=a.fullHeight;s+=a.offsetX*r/l,t-=a.offsetY*i/u,r*=a.width/l,i*=a.height/u}const o=this.filmOffset;o!==0&&(s+=e*o/this.getFilmWidth()),this.projectionMatrix.makePerspective(s,s+r,t,t-i,e,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){const t=super.toJSON(e);return t.object.fov=this.fov,t.object.zoom=this.zoom,t.object.near=this.near,t.object.far=this.far,t.object.focus=this.focus,t.object.aspect=this.aspect,this.view!==null&&(t.object.view=Object.assign({},this.view)),t.object.filmGauge=this.filmGauge,t.object.filmOffset=this.filmOffset,t}}class OS extends Xd{constructor(){super(new Mi(50,1,.5,500)),this.isSpotLightShadow=!0,this.focus=1,this.aspect=1}updateMatrices(e){const t=this.camera,i=Mc*2*e.angle*this.focus,r=this.mapSize.width/this.mapSize.height*this.aspect,s=e.distance||t.far;(i!==t.fov||r!==t.aspect||s!==t.far)&&(t.fov=i,t.aspect=r,t.far=s,t.updateProjectionMatrix()),super.updateMatrices(e)}copy(e){return super.copy(e),this.focus=e.focus,this.aspect=e.aspect,this}toJSON(){const e=super.toJSON();return e.focus=this.focus,e.aspect=this.aspect,e}}class kS extends Wd{constructor(e,t,i=0,r=Math.PI/3,s=0,a=2){super(e,t),this.isSpotLight=!0,this.type="SpotLight",this.position.copy(bn.DEFAULT_UP),this.updateMatrix(),this.target=new bn,this.distance=i,this.angle=r,this.penumbra=s,this.decay=a,this.map=null,this.shadow=new OS}get power(){return this.intensity*Math.PI}set power(e){this.intensity=e/Math.PI}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.distance=e.distance,this.angle=e.angle,this.penumbra=e.penumbra,this.decay=e.decay,this.target=e.target.clone(),this.map=e.map,this.shadow=e.shadow.clone(),this}toJSON(e){const t=super.toJSON(e);return t.object.distance=this.distance,t.object.angle=this.angle,t.object.decay=this.decay,t.object.penumbra=this.penumbra,t.object.target=this.target.uuid,this.map&&this.map.isTexture&&(t.object.map=this.map.toJSON(e).uuid),t.object.shadow=this.shadow.toJSON(),t}}class FS extends Xd{constructor(){super(new Mi(90,1,.5,500)),this.isPointLightShadow=!0}}class M0 extends Wd{constructor(e,t,i=0,r=2){super(e,t),this.isPointLight=!0,this.type="PointLight",this.distance=i,this.decay=r,this.shadow=new FS}get power(){return this.intensity*4*Math.PI}set power(e){this.intensity=e/(4*Math.PI)}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.distance=e.distance,this.decay=e.decay,this.shadow=e.shadow.clone(),this}toJSON(e){const t=super.toJSON(e);return t.object.distance=this.distance,t.object.decay=this.decay,t.object.shadow=this.shadow.toJSON(),t}}class S0 extends y0{constructor(e=-1,t=1,i=1,r=-1,s=.1,a=2e3){super(),this.isOrthographicCamera=!0,this.type="OrthographicCamera",this.zoom=1,this.view=null,this.left=e,this.right=t,this.top=i,this.bottom=r,this.near=s,this.far=a,this.updateProjectionMatrix()}copy(e,t){return super.copy(e,t),this.left=e.left,this.right=e.right,this.top=e.top,this.bottom=e.bottom,this.near=e.near,this.far=e.far,this.zoom=e.zoom,this.view=e.view===null?null:Object.assign({},e.view),this}setViewOffset(e,t,i,r,s,a){this.view===null&&(this.view={enabled:!0,fullWidth:1,fullHeight:1,offsetX:0,offsetY:0,width:1,height:1}),this.view.enabled=!0,this.view.fullWidth=e,this.view.fullHeight=t,this.view.offsetX=i,this.view.offsetY=r,this.view.width=s,this.view.height=a,this.updateProjectionMatrix()}clearViewOffset(){this.view!==null&&(this.view.enabled=!1),this.updateProjectionMatrix()}updateProjectionMatrix(){const e=(this.right-this.left)/(2*this.zoom),t=(this.top-this.bottom)/(2*this.zoom),i=(this.right+this.left)/2,r=(this.top+this.bottom)/2;let s=i-e,a=i+e,o=r+t,l=r-t;if(this.view!==null&&this.view.enabled){const u=(this.right-this.left)/this.view.fullWidth/this.zoom,f=(this.top-this.bottom)/this.view.fullHeight/this.zoom;s+=u*this.view.offsetX,a=s+u*this.view.width,o-=f*this.view.offsetY,l=o-f*this.view.height}this.projectionMatrix.makeOrthographic(s,a,o,l,this.near,this.far,this.coordinateSystem,this.reversedDepth),this.projectionMatrixInverse.copy(this.projectionMatrix).invert()}toJSON(e){const t=super.toJSON(e);return t.object.zoom=this.zoom,t.object.left=this.left,t.object.right=this.right,t.object.top=this.top,t.object.bottom=this.bottom,t.object.near=this.near,t.object.far=this.far,this.view!==null&&(t.object.view=Object.assign({},this.view)),t}}class zS extends Xd{constructor(){super(new S0(-5,5,5,-5,.5,500)),this.isDirectionalLightShadow=!0}}class Wa extends Wd{constructor(e,t){super(e,t),this.isDirectionalLight=!0,this.type="DirectionalLight",this.position.copy(bn.DEFAULT_UP),this.updateMatrix(),this.target=new bn,this.shadow=new zS}dispose(){super.dispose(),this.shadow.dispose()}copy(e,t){return super.copy(e,t),this.target=e.target.clone(),this.shadow=e.shadow.clone(),this}toJSON(e){const t=super.toJSON(e);return t.object.shadow=this.shadow.toJSON(),t.object.target=this.target.uuid,t}}const xa=-90,ya=1;class qd extends bn{constructor(e,t,i){super(),this.type="CubeCamera",this.renderTarget=i,this.coordinateSystem=null,this.activeMipmapLevel=0;const r=new Mi(xa,ya,e,t);r.layers=this.layers,this.add(r);const s=new Mi(xa,ya,e,t);s.layers=this.layers,this.add(s);const a=new Mi(xa,ya,e,t);a.layers=this.layers,this.add(a);const o=new Mi(xa,ya,e,t);o.layers=this.layers,this.add(o);const l=new Mi(xa,ya,e,t);l.layers=this.layers,this.add(l);const u=new Mi(xa,ya,e,t);u.layers=this.layers,this.add(u)}updateCoordinateSystem(){const e=this.coordinateSystem,t=this.children.concat(),[i,r,s,a,o,l]=t;for(const u of t)this.remove(u);if(e===Ji)i.up.set(0,1,0),i.lookAt(1,0,0),r.up.set(0,1,0),r.lookAt(-1,0,0),s.up.set(0,0,-1),s.lookAt(0,1,0),a.up.set(0,0,1),a.lookAt(0,-1,0),o.up.set(0,1,0),o.lookAt(0,0,1),l.up.set(0,1,0),l.lookAt(0,0,-1);else if(e===Go)i.up.set(0,-1,0),i.lookAt(-1,0,0),r.up.set(0,-1,0),r.lookAt(1,0,0),s.up.set(0,0,1),s.lookAt(0,1,0),a.up.set(0,0,-1),a.lookAt(0,-1,0),o.up.set(0,-1,0),o.lookAt(0,0,1),l.up.set(0,-1,0),l.lookAt(0,0,-1);else throw new Error("THREE.CubeCamera.updateCoordinateSystem(): Invalid coordinate system: "+e);for(const u of t)this.add(u),u.updateMatrixWorld()}update(e,t){this.parent===null&&this.updateMatrixWorld();const{renderTarget:i,activeMipmapLevel:r}=this;this.coordinateSystem!==e.coordinateSystem&&(this.coordinateSystem=e.coordinateSystem,this.updateCoordinateSystem());const[s,a,o,l,u,f]=this.children,d=e.getRenderTarget(),h=e.getActiveCubeFace(),p=e.getActiveMipmapLevel(),g=e.xr.enabled;e.xr.enabled=!1;const x=i.texture.mipmapsAutoUpdate;i.texture.mipmapsAutoUpdate=!1;let m=!1;e.isWebGLRenderer===!0?m=e.state.buffers.depth.getReversed():m=e.reversedDepthBuffer,e.setRenderTarget(i,0,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,s),e.setRenderTarget(i,1,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,a),e.setRenderTarget(i,2,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,o),e.setRenderTarget(i,3,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,l),e.setRenderTarget(i,4,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,u),i.texture.mipmapsAutoUpdate=x,e.setRenderTarget(i,5,r),m&&e.autoClear===!1&&e.clearDepth(),e.render(t,f),e.setRenderTarget(d,h,p),e.xr.enabled=g,i.texture.needsPMREMUpdate=!0}}class BS extends Mi{constructor(e=[]){super(),this.isArrayCamera=!0,this.isMultiViewCamera=!1,this.cameras=e,this.perCameraFrustumCulled=!1}}function yp(n,e,t,i){const r=GS(i);switch(t){case Gv:return n*e;case Ud:return n*e/r.components*r.byteLength;case Od:return n*e/r.components*r.byteLength;case Qs:return n*e*2/r.components*r.byteLength;case kd:return n*e*2/r.components*r.byteLength;case Hv:return n*e*3/r.components*r.byteLength;case fr:return n*e*4/r.components*r.byteLength;case Fd:return n*e*4/r.components*r.byteLength;case Kl:case Ql:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*8;case $l:case jl:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*16;case vf:case _f:return Math.max(n,16)*Math.max(e,8)/4;case mf:case gf:return Math.max(n,8)*Math.max(e,8)/2;case xf:case yf:case Sf:case bf:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*8;case Mf:case pc:case wf:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*16;case Ef:return Math.floor((n+3)/4)*Math.floor((e+3)/4)*16;case Tf:return Math.floor((n+4)/5)*Math.floor((e+3)/4)*16;case Af:return Math.floor((n+4)/5)*Math.floor((e+4)/5)*16;case Rf:return Math.floor((n+5)/6)*Math.floor((e+4)/5)*16;case Cf:return Math.floor((n+5)/6)*Math.floor((e+5)/6)*16;case Pf:return Math.floor((n+7)/8)*Math.floor((e+4)/5)*16;case Lf:return Math.floor((n+7)/8)*Math.floor((e+5)/6)*16;case Nf:return Math.floor((n+7)/8)*Math.floor((e+7)/8)*16;case If:return Math.floor((n+9)/10)*Math.floor((e+4)/5)*16;case Df:return Math.floor((n+9)/10)*Math.floor((e+5)/6)*16;case Uf:return Math.floor((n+9)/10)*Math.floor((e+7)/8)*16;case Of:return Math.floor((n+9)/10)*Math.floor((e+9)/10)*16;case kf:return Math.floor((n+11)/12)*Math.floor((e+9)/10)*16;case Ff:return Math.floor((n+11)/12)*Math.floor((e+11)/12)*16;case zf:case Bf:case Gf:return Math.ceil(n/4)*Math.ceil(e/4)*16;case Hf:case Vf:return Math.ceil(n/4)*Math.ceil(e/4)*8;case mc:case Wf:return Math.ceil(n/4)*Math.ceil(e/4)*16}throw new Error(`Unable to determine texture byte length for ${t} format.`)}function GS(n){switch(n){case Si:case kv:return{byteLength:1,components:1};case Bo:case Fv:case yr:return{byteLength:2,components:1};case Id:case Dd:return{byteLength:2,components:4};case xr:case Nd:case Li:return{byteLength:4,components:1};case zv:case Bv:return{byteLength:4,components:3}}throw new Error(`THREE.TextureUtils: Unknown texture type ${n}.`)}typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("register",{detail:{revision:Rd}}));typeof window<"u"&&(window.__THREE__?wt("WARNING: Multiple instances of Three.js being imported."):window.__THREE__=Rd);/**
 * @license
 * Copyright 2010-2026 Three.js Authors
 * SPDX-License-Identifier: MIT
 */function b0(){let n=null,e=!1,t=null,i=null;function r(s,a){i=n.requestAnimationFrame(r),t(s,a)}return{start:function(){e!==!0&&t!==null&&n!==null&&(i=n.requestAnimationFrame(r),e=!0)},stop:function(){n!==null&&n.cancelAnimationFrame(i),e=!1},setAnimationLoop:function(s){t=s},setContext:function(s){n=s}}}function HS(n){const e=new WeakMap;function t(l,u){const f=l.array,d=l.usage,h=f.byteLength,p=n.createBuffer();n.bindBuffer(u,p),n.bufferData(u,f,d),l.onUploadCallback();let g;if(f instanceof Float32Array)g=n.FLOAT;else if(typeof Float16Array<"u"&&f instanceof Float16Array)g=n.HALF_FLOAT;else if(f instanceof Uint16Array)g=n.UNSIGNED_SHORT;else if(f instanceof Int16Array)g=n.SHORT;else if(f instanceof Uint32Array)g=n.UNSIGNED_INT;else if(f instanceof Int32Array)g=n.INT;else if(f instanceof Int8Array)g=n.BYTE;else if(f instanceof Uint8Array)g=n.UNSIGNED_BYTE;else if(f instanceof Uint8ClampedArray)g=n.UNSIGNED_BYTE;else throw new Error("THREE.WebGLAttributes: Unsupported buffer data format: "+f);return{buffer:p,type:g,bytesPerElement:f.BYTES_PER_ELEMENT,version:l.version,size:h}}function i(l,u,f){const d=u.array,h=u.updateRanges;if(n.bindBuffer(f,l),h.length===0)n.bufferSubData(f,0,d);else{h.sort(r);let p=0;for(let g=1;g<h.length;g++){const x=h[p],m=h[g];m.start<=x.start+x.count+1?x.count=Math.max(x.count,m.start+m.count-x.start):(++p,h[p]=m)}h.length=p+1;for(let g=0,x=h.length;g<x;g++){const m=h[g];n.bufferSubData(f,m.start*d.BYTES_PER_ELEMENT,d,m.start,m.count)}u.clearUpdateRanges()}u.onUploadCallback()}function r(l,u){return l.start-u.start}function s(l){return l.isInterleavedBufferAttribute&&(l=l.data),e.get(l)}function a(l){l.isInterleavedBufferAttribute&&(l=l.data);const u=e.get(l);u&&(n.deleteBuffer(u.buffer),e.delete(l))}function o(l,u){if(l.isInterleavedBufferAttribute&&(l=l.data),l.isGLBufferAttribute){const d=e.get(l);(!d||d.version<l.version)&&e.set(l,{buffer:l.buffer,type:l.type,bytesPerElement:l.elementSize,version:l.version});return}const f=e.get(l);if(f===void 0)e.set(l,t(l,u));else if(f.version<l.version){if(f.size!==l.array.byteLength)throw new Error("THREE.WebGLAttributes: The size of the buffer attribute's array buffer does not match the original size. Resizing buffer attributes is not supported.");i(f.buffer,l,u),f.version=l.version}}return{get:s,remove:a,update:o}}var VS=`#ifdef USE_ALPHAHASH
	if ( diffuseColor.a < getAlphaHashThreshold( vPosition ) ) discard;
#endif`,WS=`#ifdef USE_ALPHAHASH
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
#endif`,XS=`#ifdef USE_ALPHAMAP
	diffuseColor.a *= texture2D( alphaMap, vAlphaMapUv ).g;
#endif`,qS=`#ifdef USE_ALPHAMAP
	uniform sampler2D alphaMap;
#endif`,YS=`#ifdef USE_ALPHATEST
	#ifdef ALPHA_TO_COVERAGE
	diffuseColor.a = smoothstep( alphaTest, alphaTest + fwidth( diffuseColor.a ), diffuseColor.a );
	if ( diffuseColor.a == 0.0 ) discard;
	#else
	if ( diffuseColor.a < alphaTest ) discard;
	#endif
#endif`,JS=`#ifdef USE_ALPHATEST
	uniform float alphaTest;
#endif`,ZS=`#ifdef USE_AOMAP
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
#endif`,KS=`#ifdef USE_AOMAP
	uniform sampler2D aoMap;
	uniform float aoMapIntensity;
#endif`,QS=`#ifdef USE_BATCHING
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
#endif`,$S=`#ifdef USE_BATCHING
	mat4 batchingMatrix = getBatchingMatrix( getIndirectIndex( gl_DrawID ) );
#endif`,jS=`vec3 transformed = vec3( position );
#ifdef USE_ALPHAHASH
	vPosition = vec3( position );
#endif`,eb=`vec3 objectNormal = vec3( normal );
#ifdef USE_TANGENT
	vec3 objectTangent = vec3( tangent.xyz );
#endif`,tb=`float G_BlinnPhong_Implicit( ) {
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
} // validated`,nb=`#ifdef USE_IRIDESCENCE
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
#endif`,ib=`#ifdef USE_BUMPMAP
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
#endif`,rb=`#if NUM_CLIPPING_PLANES > 0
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
#endif`,sb=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
	uniform vec4 clippingPlanes[ NUM_CLIPPING_PLANES ];
#endif`,ab=`#if NUM_CLIPPING_PLANES > 0
	varying vec3 vClipPosition;
#endif`,ob=`#if NUM_CLIPPING_PLANES > 0
	vClipPosition = - mvPosition.xyz;
#endif`,lb=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	diffuseColor *= vColor;
#endif`,cb=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA )
	varying vec4 vColor;
#endif`,ub=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
	varying vec4 vColor;
#endif`,fb=`#if defined( USE_COLOR ) || defined( USE_COLOR_ALPHA ) || defined( USE_INSTANCING_COLOR ) || defined( USE_BATCHING_COLOR )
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
#endif`,db=`#define PI 3.141592653589793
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
} // validated`,hb=`vec3 transformedNormal = objectNormal;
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
#endif`,pb=`#ifdef USE_DISPLACEMENTMAP
	uniform sampler2D displacementMap;
	uniform float displacementScale;
	uniform float displacementBias;
#endif`,mb=`#ifdef USE_DISPLACEMENTMAP
	transformed += normalize( objectNormal ) * ( texture2D( displacementMap, vDisplacementMapUv ).x * displacementScale + displacementBias );
#endif`,vb=`#ifdef USE_EMISSIVEMAP
	vec4 emissiveColor = texture2D( emissiveMap, vEmissiveMapUv );
	#ifdef DECODE_VIDEO_TEXTURE_EMISSIVE
		emissiveColor = sRGBTransferEOTF( emissiveColor );
	#endif
	totalEmissiveRadiance *= emissiveColor.rgb;
#endif`,gb=`#ifdef USE_EMISSIVEMAP
	uniform sampler2D emissiveMap;
#endif`,_b="gl_FragColor = linearToOutputTexel( gl_FragColor );",xb=`vec4 LinearTransferOETF( in vec4 value ) {
	return value;
}
vec4 sRGBTransferEOTF( in vec4 value ) {
	return vec4( mix( pow( value.rgb * 0.9478672986 + vec3( 0.0521327014 ), vec3( 2.4 ) ), value.rgb * 0.0773993808, vec3( lessThanEqual( value.rgb, vec3( 0.04045 ) ) ) ), value.a );
}
vec4 sRGBTransferOETF( in vec4 value ) {
	return vec4( mix( pow( value.rgb, vec3( 0.41666 ) ) * 1.055 - vec3( 0.055 ), value.rgb * 12.92, vec3( lessThanEqual( value.rgb, vec3( 0.0031308 ) ) ) ), value.a );
}`,yb=`#ifdef USE_ENVMAP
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
#endif`,Mb=`#ifdef USE_ENVMAP
	uniform float envMapIntensity;
	uniform mat3 envMapRotation;
	uniform samplerCube envMap;
	#ifdef ENVMAP_TYPE_PMREM
		float roughnessToMip( const in float roughness ) {
			float r = clamp( roughness, 0.0, 1.0 );
			return ENVMAP_MAX_LOD * r * ( 2.0 - r );
		}
	#endif
#endif`,Sb=`#ifdef USE_ENVMAP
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
#endif`,bb=`#ifdef USE_ENVMAP
	#if defined( USE_BUMPMAP ) || defined( USE_NORMALMAP ) || defined( PHONG ) || defined( LAMBERT )
		#define ENV_WORLDPOS
	#endif
	#ifdef ENV_WORLDPOS
		
		varying vec3 vWorldPosition;
	#else
		varying vec3 vReflect;
		uniform float refractionRatio;
	#endif
#endif`,wb=`#ifdef USE_ENVMAP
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
#endif`,Eb=`#ifdef USE_FOG
	vFogDepth = - mvPosition.z;
#endif`,Tb=`#ifdef USE_FOG
	varying float vFogDepth;
#endif`,Ab=`#ifdef USE_FOG
	#ifdef FOG_EXP2
		float fogFactor = 1.0 - exp( - fogDensity * fogDensity * vFogDepth * vFogDepth );
	#else
		float fogFactor = smoothstep( fogNear, fogFar, vFogDepth );
	#endif
	gl_FragColor.rgb = mix( gl_FragColor.rgb, fogColor, fogFactor );
#endif`,Rb=`#ifdef USE_FOG
	uniform vec3 fogColor;
	varying float vFogDepth;
	#ifdef FOG_EXP2
		uniform float fogDensity;
	#else
		uniform float fogNear;
		uniform float fogFar;
	#endif
#endif`,Cb=`#ifdef USE_GRADIENTMAP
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
}`,Pb=`#ifdef USE_LIGHTMAP
	uniform sampler2D lightMap;
	uniform float lightMapIntensity;
#endif`,Lb=`LambertMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularStrength = specularStrength;`,Nb=`varying vec3 vViewPosition;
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
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Lambert`,Ib=`uniform bool receiveShadow;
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
#include <lightprobes_pars_fragment>`,Db=`#ifdef USE_ANISOTROPY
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
#endif`,Ub=`ToonMaterial material;
material.diffuseColor = diffuseColor.rgb;`,Ob=`varying vec3 vViewPosition;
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
#define RE_IndirectDiffuse		RE_IndirectDiffuse_Toon`,kb=`BlinnPhongMaterial material;
material.diffuseColor = diffuseColor.rgb;
material.specularColor = specular;
material.specularShininess = shininess;
material.specularStrength = specularStrength;`,Fb=`varying vec3 vViewPosition;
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
#define RE_IndirectDiffuse		RE_IndirectDiffuse_BlinnPhong`,zb=`PhysicalMaterial material;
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
#endif`,Bb=`uniform sampler2D dfgLUT;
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
}`,Gb=`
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
#endif`,Hb=`#if defined( RE_IndirectDiffuse )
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
#endif`,Vb=`#if defined( RE_IndirectDiffuse )
	RE_IndirectDiffuse( irradiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif
#if defined( RE_IndirectSpecular )
	RE_IndirectSpecular( radiance, clearcoatRadiance, geometryPosition, geometryNormal, geometryViewDir, geometryClearcoatNormal, material, reflectedLight );
#endif`,Wb=`#if NUM_LIGHT_PROBE_GRIDS > 0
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
#endif`,Xb=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	gl_FragDepth = vIsPerspective == 0.0 ? gl_FragCoord.z : log2( vFragDepth ) * logDepthBufFC * 0.5;
#endif`,qb=`#if defined( USE_LOGARITHMIC_DEPTH_BUFFER )
	uniform float logDepthBufFC;
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,Yb=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	varying float vFragDepth;
	varying float vIsPerspective;
#endif`,Jb=`#ifdef USE_LOGARITHMIC_DEPTH_BUFFER
	vFragDepth = 1.0 + gl_Position.w;
	vIsPerspective = float( isPerspectiveMatrix( projectionMatrix ) );
#endif`,Zb=`#ifdef USE_MAP
	vec4 sampledDiffuseColor = texture2D( map, vMapUv );
	#ifdef DECODE_VIDEO_TEXTURE
		sampledDiffuseColor = sRGBTransferEOTF( sampledDiffuseColor );
	#endif
	diffuseColor *= sampledDiffuseColor;
#endif`,Kb=`#ifdef USE_MAP
	uniform sampler2D map;
#endif`,Qb=`#if defined( USE_MAP ) || defined( USE_ALPHAMAP )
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
#endif`,$b=`#if defined( USE_POINTS_UV )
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
#endif`,jb=`float metalnessFactor = metalness;
#ifdef USE_METALNESSMAP
	vec4 texelMetalness = texture2D( metalnessMap, vMetalnessMapUv );
	metalnessFactor *= texelMetalness.b;
#endif`,ew=`#ifdef USE_METALNESSMAP
	uniform sampler2D metalnessMap;
#endif`,tw=`#ifdef USE_INSTANCING_MORPH
	float morphTargetInfluences[ MORPHTARGETS_COUNT ];
	float morphTargetBaseInfluence = texelFetch( morphTexture, ivec2( 0, gl_InstanceID ), 0 ).r;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		morphTargetInfluences[i] =  texelFetch( morphTexture, ivec2( i + 1, gl_InstanceID ), 0 ).r;
	}
#endif`,nw=`#if defined( USE_MORPHCOLORS )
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
#endif`,iw=`#ifdef USE_MORPHNORMALS
	objectNormal *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) objectNormal += getMorph( gl_VertexID, i, 1 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,rw=`#ifdef USE_MORPHTARGETS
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
#endif`,sw=`#ifdef USE_MORPHTARGETS
	transformed *= morphTargetBaseInfluence;
	for ( int i = 0; i < MORPHTARGETS_COUNT; i ++ ) {
		if ( morphTargetInfluences[ i ] != 0.0 ) transformed += getMorph( gl_VertexID, i, 0 ).xyz * morphTargetInfluences[ i ];
	}
#endif`,aw=`float faceDirection = gl_FrontFacing ? 1.0 : - 1.0;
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
vec3 nonPerturbedNormal = normal;`,ow=`#ifdef USE_NORMALMAP_OBJECTSPACE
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
#endif`,lw=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,cw=`#ifndef FLAT_SHADED
	varying vec3 vNormal;
	#ifdef USE_TANGENT
		varying vec3 vTangent;
		varying vec3 vBitangent;
	#endif
#endif`,uw=`#ifndef FLAT_SHADED
	vNormal = normalize( transformedNormal );
	#ifdef USE_TANGENT
		vTangent = normalize( transformedTangent );
		vBitangent = normalize( cross( vNormal, vTangent ) * tangent.w );
		#ifdef FLIP_SIDED
			vBitangent = - vBitangent;
		#endif
	#endif
#endif`,fw=`#ifdef USE_NORMALMAP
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
#endif`,dw=`#ifdef USE_CLEARCOAT
	vec3 clearcoatNormal = nonPerturbedNormal;
#endif`,hw=`#ifdef USE_CLEARCOAT_NORMALMAP
	vec3 clearcoatMapN = texture2D( clearcoatNormalMap, vClearcoatNormalMapUv ).xyz * 2.0 - 1.0;
	clearcoatMapN.xy *= clearcoatNormalScale;
	clearcoatNormal = normalize( tbn2 * clearcoatMapN );
#endif`,pw=`#ifdef USE_CLEARCOATMAP
	uniform sampler2D clearcoatMap;
#endif
#ifdef USE_CLEARCOAT_NORMALMAP
	uniform sampler2D clearcoatNormalMap;
	uniform vec2 clearcoatNormalScale;
#endif
#ifdef USE_CLEARCOAT_ROUGHNESSMAP
	uniform sampler2D clearcoatRoughnessMap;
#endif`,mw=`#ifdef USE_IRIDESCENCEMAP
	uniform sampler2D iridescenceMap;
#endif
#ifdef USE_IRIDESCENCE_THICKNESSMAP
	uniform sampler2D iridescenceThicknessMap;
#endif`,vw=`#ifdef OPAQUE
diffuseColor.a = 1.0;
#endif
#ifdef USE_TRANSMISSION
diffuseColor.a *= material.transmissionAlpha;
#endif
gl_FragColor = vec4( outgoingLight, diffuseColor.a );`,gw=`vec3 packNormalToRGB( const in vec3 normal ) {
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
}`,_w=`#ifdef PREMULTIPLIED_ALPHA
	gl_FragColor.rgb *= gl_FragColor.a;
#endif`,xw=`vec4 mvPosition = vec4( transformed, 1.0 );
#ifdef USE_BATCHING
	mvPosition = batchingMatrix * mvPosition;
#endif
#ifdef USE_INSTANCING
	mvPosition = instanceMatrix * mvPosition;
#endif
mvPosition = modelViewMatrix * mvPosition;
gl_Position = projectionMatrix * mvPosition;`,yw=`#ifdef DITHERING
	gl_FragColor.rgb = dithering( gl_FragColor.rgb );
#endif`,Mw=`#ifdef DITHERING
	vec3 dithering( vec3 color ) {
		float grid_position = rand( gl_FragCoord.xy );
		vec3 dither_shift_RGB = vec3( 0.25 / 255.0, -0.25 / 255.0, 0.25 / 255.0 );
		dither_shift_RGB = mix( 2.0 * dither_shift_RGB, -2.0 * dither_shift_RGB, grid_position );
		return color + dither_shift_RGB;
	}
#endif`,Sw=`float roughnessFactor = roughness;
#ifdef USE_ROUGHNESSMAP
	vec4 texelRoughness = texture2D( roughnessMap, vRoughnessMapUv );
	roughnessFactor *= texelRoughness.g;
#endif`,bw=`#ifdef USE_ROUGHNESSMAP
	uniform sampler2D roughnessMap;
#endif`,ww=`#if NUM_SPOT_LIGHT_COORDS > 0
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
#endif`,Ew=`#if NUM_SPOT_LIGHT_COORDS > 0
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
#endif`,Tw=`#if ( defined( USE_SHADOWMAP ) && ( NUM_DIR_LIGHT_SHADOWS > 0 || NUM_SUN_LIGHT_SHADOWS > 0 || NUM_POINT_LIGHT_SHADOWS > 0 ) ) || ( NUM_SPOT_LIGHT_COORDS > 0 )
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
#endif`,Aw=`float getShadowMask() {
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
}`,Rw=`#ifdef USE_SKINNING
	mat4 boneMatX = getBoneMatrix( skinIndex.x );
	mat4 boneMatY = getBoneMatrix( skinIndex.y );
	mat4 boneMatZ = getBoneMatrix( skinIndex.z );
	mat4 boneMatW = getBoneMatrix( skinIndex.w );
#endif`,Cw=`#ifdef USE_SKINNING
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
#endif`,Pw=`#ifdef USE_SKINNING
	vec4 skinVertex = bindMatrix * vec4( transformed, 1.0 );
	vec4 skinned = vec4( 0.0 );
	skinned += boneMatX * skinVertex * skinWeight.x;
	skinned += boneMatY * skinVertex * skinWeight.y;
	skinned += boneMatZ * skinVertex * skinWeight.z;
	skinned += boneMatW * skinVertex * skinWeight.w;
	transformed = ( bindMatrixInverse * skinned ).xyz;
#endif`,Lw=`#ifdef USE_SKINNING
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
#endif`,Nw=`float specularStrength;
#ifdef USE_SPECULARMAP
	vec4 texelSpecular = texture2D( specularMap, vSpecularMapUv );
	specularStrength = texelSpecular.r;
#else
	specularStrength = 1.0;
#endif`,Iw=`#ifdef USE_SPECULARMAP
	uniform sampler2D specularMap;
#endif`,Dw=`#if defined( TONE_MAPPING )
	gl_FragColor.rgb = toneMapping( gl_FragColor.rgb );
#endif`,Uw=`#ifndef saturate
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
vec3 CustomToneMapping( vec3 color ) { return color; }`,Ow=`#ifdef USE_TRANSMISSION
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
#endif`,kw=`#ifdef USE_TRANSMISSION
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
#endif`,Fw=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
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
#endif`,zw=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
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
#endif`,Bw=`#if defined( USE_UV ) || defined( USE_ANISOTROPY )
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
#endif`,Gw=`#if defined( USE_ENVMAP ) || defined( DISTANCE ) || defined ( USE_SHADOWMAP ) || defined ( USE_TRANSMISSION ) || NUM_SPOT_LIGHT_COORDS > 0
	vec4 worldPosition = vec4( transformed, 1.0 );
	#ifdef USE_BATCHING
		worldPosition = batchingMatrix * worldPosition;
	#endif
	#ifdef USE_INSTANCING
		worldPosition = instanceMatrix * worldPosition;
	#endif
	worldPosition = modelMatrix * worldPosition;
#endif`;const Hw=`varying vec2 vUv;
uniform mat3 uvTransform;
void main() {
	vUv = ( uvTransform * vec3( uv, 1 ) ).xy;
	gl_Position = vec4( position.xy, 1.0, 1.0 );
}`,Vw=`uniform sampler2D t2D;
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
}`,Ww=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,Xw=`uniform float backgroundBlurriness;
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
}`,qw=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
	gl_Position.z = gl_Position.w;
}`,Yw=`uniform samplerCube tCube;
uniform float tFlip;
uniform float opacity;
varying vec3 vWorldDirection;
void main() {
	vec4 texColor = textureCube( tCube, vec3( tFlip * vWorldDirection.x, vWorldDirection.yz ) );
	gl_FragColor = texColor;
	gl_FragColor.a *= opacity;
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,Jw=`#include <common>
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
}`,Zw=`#if DEPTH_PACKING == 3200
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
}`,Kw=`#define DISTANCE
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
}`,Qw=`#define DISTANCE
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
}`,$w=`varying vec3 vWorldDirection;
#include <common>
void main() {
	vWorldDirection = transformDirection( position, modelMatrix );
	#include <begin_vertex>
	#include <project_vertex>
}`,jw=`uniform sampler2D tEquirect;
varying vec3 vWorldDirection;
#include <common>
void main() {
	vec3 direction = normalize( vWorldDirection );
	vec2 sampleUV = equirectUv( direction );
	gl_FragColor = texture2D( tEquirect, sampleUV );
	#include <tonemapping_fragment>
	#include <colorspace_fragment>
}`,e2=`uniform float scale;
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
}`,t2=`uniform vec3 diffuse;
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
}`,n2=`#include <common>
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
}`,i2=`uniform vec3 diffuse;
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
}`,r2=`#define LAMBERT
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
}`,s2=`#define LAMBERT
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
}`,a2=`#define MATCAP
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
}`,o2=`#define MATCAP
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
}`,l2=`#define NORMAL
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
}`,c2=`#define NORMAL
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
}`,u2=`#define PHONG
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
}`,f2=`#define PHONG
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
}`,d2=`#define STANDARD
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
}`,h2=`#define STANDARD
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
}`,p2=`#define TOON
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
}`,m2=`#define TOON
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
}`,v2=`uniform float size;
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
}`,g2=`uniform vec3 diffuse;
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
}`,_2=`#include <common>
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
}`,x2=`uniform vec3 color;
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
}`,y2=`uniform float rotation;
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
}`,M2=`uniform vec3 diffuse;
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
}`,Rt={alphahash_fragment:VS,alphahash_pars_fragment:WS,alphamap_fragment:XS,alphamap_pars_fragment:qS,alphatest_fragment:YS,alphatest_pars_fragment:JS,aomap_fragment:ZS,aomap_pars_fragment:KS,batching_pars_vertex:QS,batching_vertex:$S,begin_vertex:jS,beginnormal_vertex:eb,bsdfs:tb,iridescence_fragment:nb,bumpmap_pars_fragment:ib,clipping_planes_fragment:rb,clipping_planes_pars_fragment:sb,clipping_planes_pars_vertex:ab,clipping_planes_vertex:ob,color_fragment:lb,color_pars_fragment:cb,color_pars_vertex:ub,color_vertex:fb,common:db,defaultnormal_vertex:hb,displacementmap_pars_vertex:pb,displacementmap_vertex:mb,emissivemap_fragment:vb,emissivemap_pars_fragment:gb,colorspace_fragment:_b,colorspace_pars_fragment:xb,envmap_fragment:yb,envmap_common_pars_fragment:Mb,envmap_pars_fragment:Sb,envmap_pars_vertex:bb,envmap_physical_pars_fragment:Db,envmap_vertex:wb,fog_vertex:Eb,fog_pars_vertex:Tb,fog_fragment:Ab,fog_pars_fragment:Rb,gradientmap_pars_fragment:Cb,lightmap_pars_fragment:Pb,lights_lambert_fragment:Lb,lights_lambert_pars_fragment:Nb,lights_pars_begin:Ib,lights_toon_fragment:Ub,lights_toon_pars_fragment:Ob,lights_phong_fragment:kb,lights_phong_pars_fragment:Fb,lights_physical_fragment:zb,lights_physical_pars_fragment:Bb,lights_fragment_begin:Gb,lights_fragment_maps:Hb,lights_fragment_end:Vb,lightprobes_pars_fragment:Wb,logdepthbuf_fragment:Xb,logdepthbuf_pars_fragment:qb,logdepthbuf_pars_vertex:Yb,logdepthbuf_vertex:Jb,map_fragment:Zb,map_pars_fragment:Kb,map_particle_fragment:Qb,map_particle_pars_fragment:$b,metalnessmap_fragment:jb,metalnessmap_pars_fragment:ew,morphinstance_vertex:tw,morphcolor_vertex:nw,morphnormal_vertex:iw,morphtarget_pars_vertex:rw,morphtarget_vertex:sw,normal_fragment_begin:aw,normal_fragment_maps:ow,normal_pars_fragment:lw,normal_pars_vertex:cw,normal_vertex:uw,normalmap_pars_fragment:fw,clearcoat_normal_fragment_begin:dw,clearcoat_normal_fragment_maps:hw,clearcoat_pars_fragment:pw,iridescence_pars_fragment:mw,opaque_fragment:vw,packing:gw,premultiplied_alpha_fragment:_w,project_vertex:xw,dithering_fragment:yw,dithering_pars_fragment:Mw,roughnessmap_fragment:Sw,roughnessmap_pars_fragment:bw,shadowmap_pars_fragment:ww,shadowmap_pars_vertex:Ew,shadowmap_vertex:Tw,shadowmask_pars_fragment:Aw,skinbase_vertex:Rw,skinning_pars_vertex:Cw,skinning_vertex:Pw,skinnormal_vertex:Lw,specularmap_fragment:Nw,specularmap_pars_fragment:Iw,tonemapping_fragment:Dw,tonemapping_pars_fragment:Uw,transmission_fragment:Ow,transmission_pars_fragment:kw,uv_pars_fragment:Fw,uv_pars_vertex:zw,uv_vertex:Bw,worldpos_vertex:Gw,background_vert:Hw,background_frag:Vw,backgroundCube_vert:Ww,backgroundCube_frag:Xw,cube_vert:qw,cube_frag:Yw,depth_vert:Jw,depth_frag:Zw,distance_vert:Kw,distance_frag:Qw,equirect_vert:$w,equirect_frag:jw,linedashed_vert:e2,linedashed_frag:t2,meshbasic_vert:n2,meshbasic_frag:i2,meshlambert_vert:r2,meshlambert_frag:s2,meshmatcap_vert:a2,meshmatcap_frag:o2,meshnormal_vert:l2,meshnormal_frag:c2,meshphong_vert:u2,meshphong_frag:f2,meshphysical_vert:d2,meshphysical_frag:h2,meshtoon_vert:p2,meshtoon_frag:m2,points_vert:v2,points_frag:g2,shadow_vert:_2,shadow_frag:x2,sprite_vert:y2,sprite_frag:M2};class Yd extends pr{constructor(e=1,t={}){super(e,e,t),this.isWebGLCubeRenderTarget=!0;const i={width:e,height:e,depth:1},r=[i,i,i,i,i,i];this.texture=new l0(r),this._setTextureOptions(t),this.texture.isRenderTargetTexture=!0}fromEquirectangularTexture(e,t){this.texture.type=t.type,this.texture.colorSpace=t.colorSpace,this.texture.generateMipmaps=t.generateMipmaps,this.texture.minFilter=t.minFilter,this.texture.magFilter=t.magFilter;const i={uniforms:{tEquirect:{value:null}},vertexShader:`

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
			`},r=new ti(5,5,5),s=new Zi({name:"CubemapFromEquirect",uniforms:Va(i.uniforms),vertexShader:i.vertexShader,fragmentShader:i.fragmentShader,side:ai,blending:Ra});s.uniforms.tEquirect.value=t;const a=new In(r,s),o=t.minFilter;return t.minFilter===za&&(t.minFilter=hi),new qd(1,10,this).update(e,a),t.minFilter=o,a.geometry.dispose(),a.material.dispose(),this}clear(e,t=!0,i=!0,r=!0){const s=e.getRenderTarget();for(let a=0;a<6;a++)e.setRenderTarget(this,a),e.clear(t,i,r);e.setRenderTarget(s)}}class w0{constructor(e,t){this._renderer=e,this._name=t,this._cubeCamera=new qd(1,10,null),this._boxMesh=new In(new ti(5,5,5),null),this._cubemapMaterial=null,this._equirectMaterial=null}fromTexture(e,t){let i;return e.mapping===Ms||e.mapping===Ks?(this._cubemapMaterial===null&&(this._cubemapMaterial=Sp(this._name)),i=this._cubemapMaterial,i.uniforms.flipEnvMap.value=e.isRenderTargetTexture===!1?-1:1):(this._equirectMaterial===null&&(this._equirectMaterial=Mp(this._name)),i=this._equirectMaterial),i.uniforms.envMap.value=e,this.render(t,0,i),t}render(e,t,i){const r=this._boxMesh,s=this._cubeCamera;r.material=i,s.renderTarget=e,s.activeMipmapLevel=t;const a=e.width>>t;e.viewport.set(0,0,a,a),s.update(this._renderer,r),e.viewport.set(0,0,e.width,e.height)}compileCubemapShader(){this._cubemapMaterial===null&&(this._cubemapMaterial=Sp(this._name),this._compileMaterial(this._cubemapMaterial))}compileEquirectangularShader(){this._equirectMaterial===null&&(this._equirectMaterial=Mp(this._name),this._compileMaterial(this._equirectMaterial))}dispose(){this._cubemapMaterial!==null&&this._cubemapMaterial.dispose(),this._equirectMaterial!==null&&this._equirectMaterial.dispose(),this._boxMesh.geometry.dispose()}_compileMaterial(e){this._boxMesh.material=e,this._renderer.compile(this._boxMesh,this._cubeCamera.children[0])}}function wc(n,e,t){return new Yd(n,{minFilter:za,generateMipmaps:e,type:yr,colorSpace:gc,depthBuffer:t})}function $a(n,e,t){return new Zi({name:n,uniforms:e,vertexShader:Rt.cube_vert,fragmentShader:t,side:ai,blending:Ra,depthTest:!1,depthWrite:!1})}function Mp(n){return $a(n+"EquirectangularToCubemap",{envMap:{value:null}},`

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
	`)}function Sp(n){return $a(n+"CubemapToCubemap",{envMap:{value:null},flipEnvMap:{value:-1}},`

		varying vec3 vWorldDirection;

		uniform samplerCube envMap;
		uniform float flipEnvMap;

		void main() {

			gl_FragColor = vec4( textureLod( envMap, vec3( flipEnvMap * vWorldDirection.x, vWorldDirection.yz ), 0.0 ).rgb, 1.0 );

		}
	`)}const S2=256,bp=256,b2=512;class w2{constructor(e){this._cubeMapGenerator=new w0(e,"BackgroundBlur"),this._sourceTarget=null,this._blurMaterial=null}fromTexture(e,t,i=null){const r=t*9-1,s=(r<0?Math.max(r+1,0):Math.pow(2,r))/64,a=Math.min(Math.max(Xf(6/s),16),S2),o=Math.min(2*a,bp),l=2/o,u=2/a,f=Math.max(Math.sqrt(Math.max(s*s-u*u/3-l*l/6,0)),.25*u);i!==null&&i.width!==a&&(i.dispose(),i=null),i===null&&(i=wc(a,!1,!1),i.texture.minFilter=hi);const d=this._getSourceTarget(e);this._blurMaterial===null&&(this._blurMaterial=E2());const h=this._blurMaterial.uniforms;return h.envMap.value=d.texture,h.falloff.value=-.5/(f*f),h.level.value=Math.log2(d.width/o),h.sourceSize.value=o,h.radius.value=a>16?Math.ceil(4*f/l):0,this._cubeMapGenerator.render(i,0,this._blurMaterial),i}dispose(){this._sourceTarget!==null&&this._sourceTarget.dispose(),this._blurMaterial!==null&&this._blurMaterial.dispose(),this._cubeMapGenerator.dispose()}_getSourceTarget(e){const t=e.image,r=e.mapping===Ms||e.mapping===Ks?t[0].width||t[0].image.width:t.width/8,s=Math.min(Math.max(Xf(r),bp),b2);return this._sourceTarget!==null&&this._sourceTarget.width!==s&&(this._sourceTarget.dispose(),this._sourceTarget=null),this._sourceTarget===null&&(this._sourceTarget=wc(s,!0,!1)),this._cubeMapGenerator.fromTexture(e,this._sourceTarget),this._sourceTarget}}function E2(){return $a("BackgroundBlur",{envMap:{value:null},falloff:{value:0},level:{value:0},sourceSize:{value:0},radius:{value:0}},`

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
	`)}const it={common:{diffuse:{value:new Pt(16777215)},opacity:{value:1},map:{value:null},mapTransform:{value:new Et},alphaMap:{value:null},alphaMapTransform:{value:new Et},alphaTest:{value:0}},specularmap:{specularMap:{value:null},specularMapTransform:{value:new Et}},envmap:{envMap:{value:null},envMapRotation:{value:new Et},reflectivity:{value:1},ior:{value:1.5},refractionRatio:{value:.98},dfgLUT:{value:null}},aomap:{aoMap:{value:null},aoMapIntensity:{value:1},aoMapTransform:{value:new Et}},lightmap:{lightMap:{value:null},lightMapIntensity:{value:1},lightMapTransform:{value:new Et}},bumpmap:{bumpMap:{value:null},bumpMapTransform:{value:new Et},bumpScale:{value:1}},normalmap:{normalMap:{value:null},normalMapTransform:{value:new Et},normalScale:{value:new Ze(1,1)}},displacementmap:{displacementMap:{value:null},displacementMapTransform:{value:new Et},displacementScale:{value:1},displacementBias:{value:0}},emissivemap:{emissiveMap:{value:null},emissiveMapTransform:{value:new Et}},metalnessmap:{metalnessMap:{value:null},metalnessMapTransform:{value:new Et}},roughnessmap:{roughnessMap:{value:null},roughnessMapTransform:{value:new Et}},gradientmap:{gradientMap:{value:null}},fog:{fogDensity:{value:25e-5},fogNear:{value:1},fogFar:{value:2e3},fogColor:{value:new Pt(16777215)}},lights:{ambientLightColor:{value:[]},sunLights:{value:[],properties:{direction:{},color:{}}},sunLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},sunShadowMatrix:{value:[]},sunShadowCascade:{value:[]},directionalLights:{value:[],properties:{direction:{},color:{}}},directionalLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},directionalShadowMatrix:{value:[]},spotLights:{value:[],properties:{color:{},position:{},direction:{},distance:{},coneCos:{},penumbraCos:{},decay:{}}},spotLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{}}},spotLightMap:{value:[]},spotLightMatrix:{value:[]},pointLights:{value:[],properties:{color:{},position:{},decay:{},distance:{}}},pointLightShadows:{value:[],properties:{shadowIntensity:1,shadowBias:{},shadowNormalBias:{},shadowRadius:{},shadowMapSize:{},shadowCameraNear:{},shadowCameraFar:{}}},pointShadowMatrix:{value:[]},hemisphereLights:{value:[],properties:{direction:{},skyColor:{},groundColor:{}}},rectAreaLights:{value:[],properties:{color:{},position:{},width:{},height:{}}},ltc_1:{value:null},ltc_2:{value:null},probesSH:{value:[]},probesMin:{value:[]},probesMax:{value:[]},probesResolution:{value:[]},probesIntensity:{value:[]}},points:{diffuse:{value:new Pt(16777215)},opacity:{value:1},size:{value:1},scale:{value:1},map:{value:null},alphaMap:{value:null},alphaMapTransform:{value:new Et},alphaTest:{value:0},uvTransform:{value:new Et}},sprite:{diffuse:{value:new Pt(16777215)},opacity:{value:1},center:{value:new Ze(.5,.5)},rotation:{value:0},map:{value:null},mapTransform:{value:new Et},alphaMap:{value:null},alphaMapTransform:{value:new Et},alphaTest:{value:0}}},ar={basic:{uniforms:$n([it.common,it.specularmap,it.envmap,it.aomap,it.lightmap,it.fog]),vertexShader:Rt.meshbasic_vert,fragmentShader:Rt.meshbasic_frag},lambert:{uniforms:$n([it.common,it.specularmap,it.envmap,it.aomap,it.lightmap,it.emissivemap,it.bumpmap,it.normalmap,it.displacementmap,it.fog,it.lights,{emissive:{value:new Pt(0)},envMapIntensity:{value:1}}]),vertexShader:Rt.meshlambert_vert,fragmentShader:Rt.meshlambert_frag},phong:{uniforms:$n([it.common,it.specularmap,it.envmap,it.aomap,it.lightmap,it.emissivemap,it.bumpmap,it.normalmap,it.displacementmap,it.fog,it.lights,{emissive:{value:new Pt(0)},specular:{value:new Pt(1118481)},shininess:{value:30},envMapIntensity:{value:1}}]),vertexShader:Rt.meshphong_vert,fragmentShader:Rt.meshphong_frag},standard:{uniforms:$n([it.common,it.envmap,it.aomap,it.lightmap,it.emissivemap,it.bumpmap,it.normalmap,it.displacementmap,it.roughnessmap,it.metalnessmap,it.fog,it.lights,{emissive:{value:new Pt(0)},roughness:{value:1},metalness:{value:0},envMapIntensity:{value:1}}]),vertexShader:Rt.meshphysical_vert,fragmentShader:Rt.meshphysical_frag},toon:{uniforms:$n([it.common,it.aomap,it.lightmap,it.emissivemap,it.bumpmap,it.normalmap,it.displacementmap,it.gradientmap,it.fog,it.lights,{emissive:{value:new Pt(0)}}]),vertexShader:Rt.meshtoon_vert,fragmentShader:Rt.meshtoon_frag},matcap:{uniforms:$n([it.common,it.bumpmap,it.normalmap,it.displacementmap,it.fog,{matcap:{value:null}}]),vertexShader:Rt.meshmatcap_vert,fragmentShader:Rt.meshmatcap_frag},points:{uniforms:$n([it.points,it.fog]),vertexShader:Rt.points_vert,fragmentShader:Rt.points_frag},dashed:{uniforms:$n([it.common,it.fog,{scale:{value:1},dashSize:{value:1},totalSize:{value:2}}]),vertexShader:Rt.linedashed_vert,fragmentShader:Rt.linedashed_frag},depth:{uniforms:$n([it.common,it.displacementmap]),vertexShader:Rt.depth_vert,fragmentShader:Rt.depth_frag},normal:{uniforms:$n([it.common,it.bumpmap,it.normalmap,it.displacementmap,{opacity:{value:1}}]),vertexShader:Rt.meshnormal_vert,fragmentShader:Rt.meshnormal_frag},sprite:{uniforms:$n([it.sprite,it.fog]),vertexShader:Rt.sprite_vert,fragmentShader:Rt.sprite_frag},background:{uniforms:{uvTransform:{value:new Et},t2D:{value:null},backgroundIntensity:{value:1}},vertexShader:Rt.background_vert,fragmentShader:Rt.background_frag},backgroundCube:{uniforms:{envMap:{value:null},backgroundBlurriness:{value:0},backgroundIntensity:{value:1},backgroundRotation:{value:new Et}},vertexShader:Rt.backgroundCube_vert,fragmentShader:Rt.backgroundCube_frag},cube:{uniforms:{tCube:{value:null},tFlip:{value:-1},opacity:{value:1}},vertexShader:Rt.cube_vert,fragmentShader:Rt.cube_frag},equirect:{uniforms:{tEquirect:{value:null}},vertexShader:Rt.equirect_vert,fragmentShader:Rt.equirect_frag},distance:{uniforms:$n([it.common,it.displacementmap,{referencePosition:{value:new he},nearDistance:{value:1},farDistance:{value:1e3}}]),vertexShader:Rt.distance_vert,fragmentShader:Rt.distance_frag},shadow:{uniforms:$n([it.lights,it.fog,{color:{value:new Pt(0)},opacity:{value:1}}]),vertexShader:Rt.shadow_vert,fragmentShader:Rt.shadow_frag}};ar.physical={uniforms:$n([ar.standard.uniforms,{clearcoat:{value:0},clearcoatMap:{value:null},clearcoatMapTransform:{value:new Et},clearcoatNormalMap:{value:null},clearcoatNormalMapTransform:{value:new Et},clearcoatNormalScale:{value:new Ze(1,1)},clearcoatRoughness:{value:0},clearcoatRoughnessMap:{value:null},clearcoatRoughnessMapTransform:{value:new Et},diffuseRoughness:{value:0},diffuseRoughnessMap:{value:null},diffuseRoughnessMapTransform:{value:new Et},dispersion:{value:0},retroreflectivity:{value:0},iridescence:{value:0},iridescenceMap:{value:null},iridescenceMapTransform:{value:new Et},iridescenceIOR:{value:1.3},iridescenceThicknessMinimum:{value:100},iridescenceThicknessMaximum:{value:400},iridescenceThicknessMap:{value:null},iridescenceThicknessMapTransform:{value:new Et},sheen:{value:0},sheenColor:{value:new Pt(0)},sheenColorMap:{value:null},sheenColorMapTransform:{value:new Et},sheenRoughness:{value:1},sheenRoughnessMap:{value:null},sheenRoughnessMapTransform:{value:new Et},transmission:{value:0},transmissionMap:{value:null},transmissionMapTransform:{value:new Et},transmissionSamplerSize:{value:new Ze},transmissionSamplerMap:{value:null},thickness:{value:0},thicknessMap:{value:null},thicknessMapTransform:{value:new Et},attenuationDistance:{value:0},attenuationColor:{value:new Pt(0)},specularColor:{value:new Pt(1,1,1)},specularColorMap:{value:null},specularColorMapTransform:{value:new Et},specularIntensity:{value:1},specularIntensityMap:{value:null},specularIntensityMapTransform:{value:new Et},anisotropyVector:{value:new Ze},anisotropyMap:{value:null},anisotropyMapTransform:{value:new Et}}]),vertexShader:Rt.meshphysical_vert,fragmentShader:Rt.meshphysical_frag};const Bl={r:0,b:0,g:0},T2=new Yt,E0=new Et;E0.set(-1,0,0,0,1,0,0,0,1);function A2(n,e,t,i,r,s){const a=new Pt(0);let o=r===!0?0:1,l,u,f=null,d=0,h=null,p=new WeakMap,g=null;function x(R){let E=R.isScene===!0?R.background:null;if(E&&E.isTexture){const v=E.mapping;(v===Ms||v===Ks||v===Jl||v===Zl)&&R.backgroundBlurriness>0&&E.isPMREMTexture===!1?E=m(R):E=e.get(E)}return E}function m(R){const E=R.background;let v=p.get(R);v===void 0&&(v={texture:null,version:0,blurriness:0,renderTarget:null,onTextureDispose:function(){v.texture.removeEventListener("dispose",v.onTextureDispose),v.texture=null,v.renderTarget.dispose(),v.renderTarget=null}},p.set(R,v));const y=R.backgroundBlurriness;if(v.texture!==E||v.version!==E.pmremVersion||v.blurriness!==y){const C=E.image;if(!(C&&(E.isCubeTexture===!0?C.length===6&&C.includes(void 0)===!1:C.height>0)))return null;g===null&&(g=new w2(n)),v.renderTarget=g.fromTexture(E,y,v.renderTarget),v.texture!==E&&(v.texture!==null&&v.texture.removeEventListener("dispose",v.onTextureDispose),E.addEventListener("dispose",v.onTextureDispose),v.texture=E),v.version=E.pmremVersion,v.blurriness=y}return v.renderTarget.texture}function _(R){let E=!1;const v=x(R);v===null?T(a,o):v&&v.isColor&&(T(v,1),E=!0);const y=n.xr.getEnvironmentBlendMode();y==="additive"?t.buffers.color.setClear(0,0,0,1,s):y==="alpha-blend"&&t.buffers.color.setClear(0,0,0,0,s),(n.autoClear||E)&&(t.buffers.depth.setTest(!0),t.buffers.depth.setMask(!0),t.buffers.color.setMask(!0),n.clear(n.autoClearColor,n.autoClearDepth,n.autoClearStencil))}function M(R,E){const v=x(E);v&&v.isCubeTexture?(u===void 0&&(u=new In(new ti(1,1,1),new Zi({name:"BackgroundCubeMaterial",uniforms:Va(ar.backgroundCube.uniforms),vertexShader:ar.backgroundCube.vertexShader,fragmentShader:ar.backgroundCube.fragmentShader,side:ai,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),u.geometry.deleteAttribute("normal"),u.geometry.deleteAttribute("uv"),u.onBeforeRender=function(y,C,w){this.matrixWorld.copyPosition(w.matrixWorld)},Object.defineProperty(u.material,"envMap",{get:function(){return this.uniforms.envMap.value}}),i.update(u)),u.material.uniforms.envMap.value=v,u.material.uniforms.backgroundBlurriness.value=E.backgroundBlurriness,u.material.uniforms.backgroundIntensity.value=E.backgroundIntensity,u.material.uniforms.backgroundRotation.value.setFromMatrix4(T2.makeRotationFromEuler(E.backgroundRotation)).transpose(),v.isRenderTargetTexture===!1&&u.material.uniforms.backgroundRotation.value.premultiply(E0),u.material.toneMapped=Ot.getTransfer(v.colorSpace)!==Jt,(f!==v||d!==v.version||h!==n.toneMapping)&&(u.material.needsUpdate=!0,f=v,d=v.version,h=n.toneMapping),u.layers.enableAll(),R.unshift(u,u.geometry,u.material,0,0,null)):v&&v.isTexture&&(l===void 0&&(l=new In(new ms(2,2),new Zi({name:"BackgroundMaterial",uniforms:Va(ar.background.uniforms),vertexShader:ar.background.vertexShader,fragmentShader:ar.background.fragmentShader,side:Zs,depthTest:!1,depthWrite:!1,fog:!1,allowOverride:!1})),l.geometry.deleteAttribute("normal"),Object.defineProperty(l.material,"map",{get:function(){return this.uniforms.t2D.value}}),i.update(l)),l.material.uniforms.t2D.value=v,l.material.uniforms.backgroundIntensity.value=E.backgroundIntensity,l.material.toneMapped=Ot.getTransfer(v.colorSpace)!==Jt,v.matrixAutoUpdate===!0&&v.updateMatrix(),l.material.uniforms.uvTransform.value.copy(v.matrix),(f!==v||d!==v.version||h!==n.toneMapping)&&(l.material.needsUpdate=!0,f=v,d=v.version,h=n.toneMapping),l.layers.enableAll(),R.unshift(l,l.geometry,l.material,0,0,null))}function T(R,E){R.getRGB(Bl,x0(n)),t.buffers.color.setClear(Bl.r,Bl.g,Bl.b,E,s)}function S(){u!==void 0&&(u.geometry.dispose(),u.material.dispose(),u=void 0),l!==void 0&&(l.geometry.dispose(),l.material.dispose(),l=void 0),p=new WeakMap,g!==null&&(g.dispose(),g=null)}return{getClearColor:function(){return a},setClearColor:function(R,E=1){a.set(R),o=E,T(a,o)},getClearAlpha:function(){return o},setClearAlpha:function(R){o=R,T(a,o)},render:_,addToRenderList:M,dispose:S}}function R2(n,e){const t=n.getParameter(n.MAX_VERTEX_ATTRIBS),i={},r=h(null);let s=r,a=!1;function o(A,U,P,N,k){let W=!1;const B=d(A,N,P,U);s!==B&&(s=B,u(s.object)),W=p(A,N,P,k),W&&g(A,N,P,k),k!==null&&e.update(k,n.ELEMENT_ARRAY_BUFFER),(W||a)&&(a=!1,S(A,U,P,N),k!==null&&n.bindBuffer(n.ELEMENT_ARRAY_BUFFER,e.get(k).buffer))}function l(){return n.createVertexArray()}function u(A){return n.bindVertexArray(A)}function f(A){return n.deleteVertexArray(A)}function d(A,U,P,N){const k=N.wireframe===!0;let W=i[U.id];W===void 0&&(W={},i[U.id]=W);const B=A.isInstancedMesh===!0?A.id:0;let ne=W[B];ne===void 0&&(ne={},W[B]=ne);let K=ne[P.id];K===void 0&&(K={},ne[P.id]=K);let j=K[k];return j===void 0&&(j=h(l()),K[k]=j),j}function h(A){const U=[],P=[],N=[];for(let k=0;k<t;k++)U[k]=0,P[k]=0,N[k]=0;return{geometry:null,program:null,wireframe:!1,newAttributes:U,enabledAttributes:P,attributeDivisors:N,object:A,attributes:{},index:null}}function p(A,U,P,N){const k=s.attributes,W=U.attributes;let B=0;const ne=P.getAttributes();for(const K in ne)if(ne[K].location>=0){const de=k[K];let xe=W[K];if(xe===void 0&&(K==="instanceMatrix"&&A.instanceMatrix&&(xe=A.instanceMatrix),K==="instanceColor"&&A.instanceColor&&(xe=A.instanceColor)),de===void 0||de.attribute!==xe||xe&&de.data!==xe.data)return!0;B++}return s.attributesNum!==B||s.index!==N}function g(A,U,P,N){const k={},W=U.attributes;let B=0;const ne=P.getAttributes();for(const K in ne)if(ne[K].location>=0){let de=W[K];de===void 0&&(K==="instanceMatrix"&&A.instanceMatrix&&(de=A.instanceMatrix),K==="instanceColor"&&A.instanceColor&&(de=A.instanceColor));const xe={};xe.attribute=de,de&&de.data&&(xe.data=de.data),k[K]=xe,B++}s.attributes=k,s.attributesNum=B,s.index=N}function x(){const A=s.newAttributes;for(let U=0,P=A.length;U<P;U++)A[U]=0}function m(A){_(A,0)}function _(A,U){const P=s.newAttributes,N=s.enabledAttributes,k=s.attributeDivisors;P[A]=1,N[A]===0&&(n.enableVertexAttribArray(A),N[A]=1),k[A]!==U&&(n.vertexAttribDivisor(A,U),k[A]=U)}function M(){const A=s.newAttributes,U=s.enabledAttributes;for(let P=0,N=U.length;P<N;P++)U[P]!==A[P]&&(n.disableVertexAttribArray(P),U[P]=0)}function T(A,U,P,N,k,W,B){B===!0?n.vertexAttribIPointer(A,U,P,k,W):n.vertexAttribPointer(A,U,P,N,k,W)}function S(A,U,P,N){x();const k=N.attributes,W=P.getAttributes(),B=U.defaultAttributeValues;for(const ne in W){const K=W[ne];if(K.location>=0){let j=k[ne];if(j===void 0&&(ne==="instanceMatrix"&&A.instanceMatrix&&(j=A.instanceMatrix),ne==="instanceColor"&&A.instanceColor&&(j=A.instanceColor)),j!==void 0){const de=j.normalized,xe=j.itemSize,pe=e.get(j);if(pe===void 0)continue;const ee=pe.buffer,ve=pe.type,Me=pe.bytesPerElement,re=ve===n.INT||ve===n.UNSIGNED_INT||j.gpuType===Nd;if(j.isInterleavedBufferAttribute){const V=j.data,se=V.isInterleavedBuffer===!0?V.stride:V.itemSize,Q=j.offset;if(V.isInstancedInterleavedBuffer||V.isInstancedBufferAttribute){for(let ae=0;ae<K.locationSize;ae++)_(K.location+ae,V.meshPerAttribute);A.isInstancedMesh!==!0&&N._maxInstanceCount===void 0&&(N._maxInstanceCount=V.meshPerAttribute*V.count)}else for(let ae=0;ae<K.locationSize;ae++)m(K.location+ae);n.bindBuffer(n.ARRAY_BUFFER,ee);for(let ae=0;ae<K.locationSize;ae++)T(K.location+ae,xe/K.locationSize,ve,de,se*Me,(Q+xe/K.locationSize*ae)*Me,re)}else{if(j.isInstancedBufferAttribute){for(let V=0;V<K.locationSize;V++)_(K.location+V,j.meshPerAttribute);A.isInstancedMesh!==!0&&N._maxInstanceCount===void 0&&(N._maxInstanceCount=j.meshPerAttribute*j.count)}else for(let V=0;V<K.locationSize;V++)m(K.location+V);n.bindBuffer(n.ARRAY_BUFFER,ee);for(let V=0;V<K.locationSize;V++)T(K.location+V,xe/K.locationSize,ve,de,xe*Me,xe/K.locationSize*V*Me,re)}}else if(B!==void 0){const de=B[ne];if(de!==void 0)switch(de.length){case 2:n.vertexAttrib2fv(K.location,de);break;case 3:n.vertexAttrib3fv(K.location,de);break;case 4:n.vertexAttrib4fv(K.location,de);break;default:n.vertexAttrib1fv(K.location,de)}}}}M()}function R(){C();for(const A in i){const U=i[A];for(const P in U){const N=U[P];for(const k in N){const W=N[k];for(const B in W)f(W[B].object),delete W[B];delete N[k]}}delete i[A]}}function E(A){if(i[A.id]===void 0)return;const U=i[A.id];for(const P in U){const N=U[P];for(const k in N){const W=N[k];for(const B in W)f(W[B].object),delete W[B];delete N[k]}}delete i[A.id]}function v(A){for(const U in i){const P=i[U];for(const N in P){const k=P[N];if(k[A.id]===void 0)continue;const W=k[A.id];for(const B in W)f(W[B].object),delete W[B];delete k[A.id]}}}function y(A){for(const U in i){const P=i[U],N=A.isInstancedMesh===!0?A.id:0,k=P[N];if(k!==void 0){for(const W in k){const B=k[W];for(const ne in B)f(B[ne].object),delete B[ne];delete k[W]}delete P[N],Object.keys(P).length===0&&delete i[U]}}}function C(){w(),a=!0,s!==r&&(s=r,u(s.object))}function w(){r.geometry=null,r.program=null,r.wireframe=!1}return{setup:o,reset:C,resetDefaultState:w,dispose:R,releaseStatesOfGeometry:E,releaseStatesOfObject:y,releaseStatesOfProgram:v,initAttributes:x,enableAttribute:m,disableUnusedAttributes:M}}function C2(n,e,t){let i;function r(l){i=l}function s(l,u){n.drawArrays(i,l,u),t.update(u,i,1)}function a(l,u,f){f!==0&&(n.drawArraysInstanced(i,l,u,f),t.update(u,i,f))}function o(l,u,f){if(f===0)return;e.get("WEBGL_multi_draw").multiDrawArraysWEBGL(i,l,0,u,0,f);let h=0;for(let p=0;p<f;p++)h+=u[p];t.update(h,i,1)}this.setMode=r,this.render=s,this.renderInstances=a,this.renderMultiDraw=o}function P2(n,e,t,i){let r;function s(){if(r!==void 0)return r;if(e.has("EXT_texture_filter_anisotropic")===!0){const v=e.get("EXT_texture_filter_anisotropic");r=n.getParameter(v.MAX_TEXTURE_MAX_ANISOTROPY_EXT)}else r=0;return r}function a(v){return!(v!==fr&&i.convert(v)!==n.getParameter(n.IMPLEMENTATION_COLOR_READ_FORMAT))}function o(v){const y=v===yr&&(e.has("EXT_color_buffer_half_float")||e.has("EXT_color_buffer_float"));return!(v!==Si&&v!==Li&&!y&&i.convert(v)!==n.getParameter(n.IMPLEMENTATION_COLOR_READ_TYPE))}function l(v){if(v==="highp"){if(n.getShaderPrecisionFormat(n.VERTEX_SHADER,n.HIGH_FLOAT).precision>0&&n.getShaderPrecisionFormat(n.FRAGMENT_SHADER,n.HIGH_FLOAT).precision>0)return"highp";v="mediump"}return v==="mediump"&&n.getShaderPrecisionFormat(n.VERTEX_SHADER,n.MEDIUM_FLOAT).precision>0&&n.getShaderPrecisionFormat(n.FRAGMENT_SHADER,n.MEDIUM_FLOAT).precision>0?"mediump":"lowp"}let u=t.precision!==void 0?t.precision:"highp";const f=l(u);f!==u&&(wt("WebGLRenderer:",u,"not supported, using",f,"instead."),u=f);const d=t.reversedDepthBuffer===!0&&e.has("EXT_clip_control"),h=t.logarithmicDepthBuffer===!0&&d===!1;t.reversedDepthBuffer===!0&&d===!1&&wt("WebGLRenderer: Unable to use reversed depth buffer due to missing EXT_clip_control extension. Fallback to default depth buffer."),t.logarithmicDepthBuffer===!0&&d===!0&&wt("WebGLRenderer: Logarithmic depth buffer is ignored when reversed depth buffer is enabled.");const p=n.getParameter(n.MAX_TEXTURE_IMAGE_UNITS),g=n.getParameter(n.MAX_VERTEX_TEXTURE_IMAGE_UNITS),x=n.getParameter(n.MAX_TEXTURE_SIZE),m=n.getParameter(n.MAX_CUBE_MAP_TEXTURE_SIZE),_=n.getParameter(n.MAX_VERTEX_ATTRIBS),M=n.getParameter(n.MAX_VERTEX_UNIFORM_VECTORS),T=n.getParameter(n.MAX_VARYING_VECTORS),S=n.getParameter(n.MAX_FRAGMENT_UNIFORM_VECTORS),R=n.getParameter(n.MAX_SAMPLES),E=n.getParameter(n.SAMPLES);return{isWebGL2:!0,getMaxAnisotropy:s,getMaxPrecision:l,textureFormatReadable:a,textureTypeReadable:o,precision:u,logarithmicDepthBuffer:h,reversedDepthBuffer:d,maxTextures:p,maxVertexTextures:g,maxTextureSize:x,maxCubemapSize:m,maxAttributes:_,maxVertexUniforms:M,maxVaryings:T,maxFragmentUniforms:S,maxSamples:R,samples:E}}function L2(n){const e=this;let t=null,i=0,r=!1,s=!1;const a=new os,o=new Et,l={value:null,needsUpdate:!1};this.uniform=l,this.numPlanes=0,this.numIntersection=0,this.init=function(d,h){const p=d.length!==0||h||i!==0||r;return r=h,i=d.length,p},this.beginShadows=function(){s=!0,f(null)},this.endShadows=function(){s=!1},this.setGlobalState=function(d,h){t=f(d,h,0)},this.setState=function(d,h,p){const g=d.clippingPlanes,x=d.clipIntersection,m=d.clipShadows,_=n.get(d);if(!r||g===null||g.length===0||s&&!m)s?f(null):u();else{const M=s?0:i,T=M*4;let S=_.clippingState||null;l.value=S,S=f(g,h,T,p);for(let R=0;R!==T;++R)S[R]=t[R];_.clippingState=S,this.numIntersection=x?this.numPlanes:0,this.numPlanes+=M}};function u(){l.value!==t&&(l.value=t,l.needsUpdate=i>0),e.numPlanes=i,e.numIntersection=0}function f(d,h,p,g){const x=d!==null?d.length:0;let m=null;if(x!==0){if(m=l.value,g!==!0||m===null){const _=p+x*4,M=h.matrixWorldInverse;o.getNormalMatrix(M),(m===null||m.length<_)&&(m=new Float32Array(_));for(let T=0,S=p;T!==x;++T,S+=4)a.copy(d[T]).applyMatrix4(M,o),a.normal.toArray(m,S),m[S+3]=a.constant}l.value=m,l.needsUpdate=!0}return e.numPlanes=x,e.numIntersection=0,m}}const wp=256,N2=3,I2=20,T0=256,A0=16,D2=3,U2=new he,O2=new Pt;class Jo{constructor(e){this._renderer=e,this._cubeSize=0,this._sourceTarget=null,this._cubeMapGenerator=new w0(e,"PMREM"),this._blurMaterial=null,this._ggxMaterial=null,this._integrationMaterial=null}fromScene(e,t=0,i=.1,r=100,s={}){const{size:a=256,position:o=U2}=s,l=this._renderer;this._setSize(a);const u=this._allocateTarget(),f=this._getSourceTarget(!0);t>0&&(f.texture.mipmapsAutoUpdate=!1);const d=l.autoClear,h=l.autoClearColor,p=l.autoClearDepth,g=l.autoClearStencil,x=e.background;l.autoClear=!0,l.autoClearColor=!0,l.autoClearDepth=!0,l.autoClearStencil=!0,x===null&&(e.background=l.getClearColor(O2));const m=new qd(i,r,f);return m.position.copy(o),m.update(l,e),l.autoClear=d,l.autoClearColor=h,l.autoClearDepth=p,l.autoClearStencil=g,e.background=x,t>0&&(f.texture.mipmapsAutoUpdate=!0,this._blur(u,t)),this._applyPMREM(u),u}fromEquirectangular(e,t=null){return this._fromTexture(e,t)}fromCubemap(e,t=null){return this._fromTexture(e,t)}compileCubemapShader(){this._cubeMapGenerator.compileCubemapShader()}compileEquirectangularShader(){this._cubeMapGenerator.compileEquirectangularShader()}dispose(){this._sourceTarget!==null&&this._sourceTarget.dispose(),this._blurMaterial!==null&&this._blurMaterial.dispose(),this._ggxMaterial!==null&&this._ggxMaterial.dispose(),this._integrationMaterial!==null&&this._integrationMaterial.dispose(),this._cubeMapGenerator.dispose()}static lodToRoughness(e,t){return t>0?1-Math.sqrt(1-e/t):0}_setSize(e){this._cubeSize=Math.max(wp,Xf(e))}_fromTexture(e,t){e.mapping===Ms||e.mapping===Ks?this._setSize(e.image.length===0?wp:e.image[0].width||e.image[0].image.width):this._setSize(e.image.width/4);const i=t||this._allocateTarget();return this._cubeMapGenerator.fromTexture(e,this._getSourceTarget()),this._applyPMREM(i),i}_allocateTarget(){const e=this._cubeSize,t=wc(e,!1,!1),i=Math.log2(e)-N2;for(let r=0;r<=i;r++)t.texture.mipmaps.push({width:e>>r,height:e>>r});return t.texture.name="PMREM",t.texture.isPMREMTexture=!0,t}_getSourceTarget(e=!1){const t=this._cubeSize,i=this._sourceTarget;return(i===null||i.width!==t||e&&i.depthBuffer===!1)&&(i!==null&&i.dispose(),this._sourceTarget=wc(t,!0,e)),this._sourceTarget}_applyPMREM(e){this._ggxMaterial===null&&(this._ggxMaterial=k2(),this._integrationMaterial=F2());const t=this._cubeSize,i=e.texture.mipmaps.length-1,r=this._ggxMaterial.uniforms;r.envMap.value=this._sourceTarget.texture;const s=this._integrationMaterial.uniforms;s.envMap.value=this._sourceTarget.texture,s.sourceLod.value=Math.log2(t/A0);for(let a=0;a<=i;a++){const o=Jo.lodToRoughness(a,i);if(a>i-D2)s.roughness.value=o,this._cubeMapGenerator.render(e,a,this._integrationMaterial);else{const l=o>0?Math.log2(t)+.5*Math.log2(6/(T0*Math.pow(o,4)))+.5:0;r.roughness.value=o,r.lodBias.value=l,this._cubeMapGenerator.render(e,a,this._ggxMaterial)}}}_blur(e,t){this._blurMaterial===null&&(this._blurMaterial=z2());const i=this._blurMaterial,r=i.uniforms,s=this._sourceTarget;r.sigma.value=Math.min(t,Math.PI)/Math.SQRT2,r.envMap.value=s.texture,this._cubeMapGenerator.render(e,0,i),r.envMap.value=e.texture,this._cubeMapGenerator.render(s,0,i)}}function k2(){return $a("PMREMGGXConvolution",{envMap:{value:null},roughness:{value:0},lodBias:{value:0}},`

		#define GGX_SAMPLES ${T0}u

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
	`)}function F2(){return $a("PMREMGGXIntegration",{envMap:{value:null},roughness:{value:0},sourceLod:{value:0},sourceSize:{value:A0}},`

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
	`)}function z2(){return $a("PMREMSphericalGaussianBlur",{envMap:{value:null},sigma:{value:0}},`

		#define SAMPLES ${I2}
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
	`)}function B2(n){let e=new WeakMap,t=new WeakMap,i=null;function r(h,p=!1){return h==null?null:p?a(h):s(h)}function s(h){if(h&&h.isTexture){const p=h.mapping;if(p===Jl||p===Zl)if(e.has(h)){const g=e.get(h).texture;return o(g,h.mapping)}else{const g=h.image;if(g&&g.height>0){const x=new Yd(g.height);return x.fromEquirectangularTexture(n,h),e.set(h,x),h.addEventListener("dispose",u),o(x.texture,h.mapping)}else return null}}return h}function a(h){if(h&&h.isTexture&&h.isPMREMTexture!==!0){const p=h.mapping,g=p===Jl||p===Zl,x=p===Ms||p===Ks;if(g||x){let m=t.get(h);const _=m!==void 0?m.texture.pmremVersion:0;if(h.isRenderTargetTexture&&h.pmremVersion!==_)return i===null&&(i=new Jo(n)),m=g?i.fromEquirectangular(h,m):i.fromCubemap(h,m),m.texture.pmremVersion=h.pmremVersion,t.set(h,m),m.texture;if(m!==void 0)return m.texture;{const M=h.image;return g&&M&&M.height>0||x&&M&&l(M)?(i===null&&(i=new Jo(n)),m=g?i.fromEquirectangular(h):i.fromCubemap(h),m.texture.pmremVersion=h.pmremVersion,t.set(h,m),h.addEventListener("dispose",f),m.texture):null}}}return h}function o(h,p){return p===Jl?h.mapping=Ms:p===Zl&&(h.mapping=Ks),h}function l(h){let p=0;const g=6;for(let x=0;x<g;x++)h[x]!==void 0&&p++;return p===g}function u(h){const p=h.target;p.removeEventListener("dispose",u);const g=e.get(p);g!==void 0&&(e.delete(p),g.dispose())}function f(h){const p=h.target;p.removeEventListener("dispose",f);const g=t.get(p);g!==void 0&&(t.delete(p),g.dispose())}function d(){e=new WeakMap,t=new WeakMap,i!==null&&(i.dispose(),i=null)}return{get:r,dispose:d}}function G2(n){const e={};function t(i){if(e[i]!==void 0)return e[i];const r=n.getExtension(i);return e[i]=r,r}return{has:function(i){return t(i)!==null},init:function(){t("EXT_color_buffer_float"),t("WEBGL_clip_cull_distance"),t("OES_texture_float_linear"),t("EXT_color_buffer_half_float"),t("WEBGL_multisampled_render_to_texture"),t("WEBGL_render_shared_exponent")},get:function(i){const r=t(i);return r===null&&Dr("WebGLRenderer: "+i+" extension not supported."),r}}}function H2(n,e,t,i){const r={},s=new WeakMap,a=new FinalizationRegistry(g=>delete r[g]);function o(g){l(g.target)}function l(g){g.index!==null&&e.remove(g.index);for(const m in g.attributes)e.remove(g.attributes[m]);g.removeEventListener("dispose",o),delete r[g.id],a.unregister(g);const x=s.get(g);x&&(e.remove(x),s.delete(g)),i.releaseStatesOfGeometry(g),g.isInstancedBufferGeometry===!0&&delete g._maxInstanceCount,t.memory.geometries--}function u(g,x){return r[x.id]!==void 0||(x.addEventListener("dispose",o),r[x.id]=new WeakRef(x),a.register(x,x.id,x),t.memory.geometries++),x}function f(g){const x=g.attributes;for(const m in x)e.update(x[m],n.ARRAY_BUFFER)}function d(g){const x=g.index,m=g.attributes.position;let _=0;if(m===void 0)return;const M=x!==null?x.count:m.count-1,T=m.count>=65535?t0:e0,S=new T(Math.ceil(M/3)*6,1),R=S.array;if(x!==null){const v=x.array;_=x.version;for(let y=0,C=0;y<M;y+=3){const w=v[y+0],A=v[y+1],U=v[y+2];R[C++]=w,R[C++]=A,R[C++]=A,R[C++]=U,R[C++]=U,R[C++]=w}}else{_=m.version;for(let v=0,y=0;v<M;v+=3){const C=v+0,w=v+1,A=v+2;R[y++]=C,R[y++]=w,R[y++]=w,R[y++]=A,R[y++]=A,R[y++]=C}}S.version=_;const E=s.get(g);E&&e.remove(E),s.set(g,S)}function h(g){const x=s.get(g);if(x){const m=g.index;m!==null&&x.version<m.version&&d(g)}else d(g);return s.get(g)}function p(){for(const g in r){const x=r[g].deref();x!==void 0&&l(x)}}return{get:u,update:f,getWireframeAttribute:h,dispose:p}}function V2(n,e,t){let i;function r(d){i=d}let s,a;function o(d){s=d.type,a=d.bytesPerElement}function l(d,h){n.drawElements(i,h,s,d*a),t.update(h,i,1)}function u(d,h,p){p!==0&&(n.drawElementsInstanced(i,h,s,d*a,p),t.update(h,i,p))}function f(d,h,p){if(p===0)return;e.get("WEBGL_multi_draw").multiDrawElementsWEBGL(i,h,0,s,d,0,p);let x=0;for(let m=0;m<p;m++)x+=h[m];t.update(x,i,1)}this.setMode=r,this.setIndex=o,this.render=l,this.renderInstances=u,this.renderMultiDraw=f}function W2(n){const e={geometries:0,textures:0},t={frame:0,calls:0,triangles:0,points:0,lines:0};function i(s,a,o){switch(t.calls++,a){case n.TRIANGLES:t.triangles+=o*(s/3);break;case n.LINES:t.lines+=o*(s/2);break;case n.LINE_STRIP:t.lines+=o*(s-1);break;case n.LINE_LOOP:t.lines+=o*s;break;case n.POINTS:t.points+=o*s;break;default:zt("WebGLInfo: Unknown draw mode:",a);break}}function r(){t.calls=0,t.triangles=0,t.points=0,t.lines=0}return{memory:e,render:t,programs:null,autoReset:!0,reset:r,update:i}}function X2(n,e,t){const i=new WeakMap,r=new cn;function s(a,o,l){const u=a.morphTargetInfluences,f=o.morphAttributes.position||o.morphAttributes.normal||o.morphAttributes.color,d=f!==void 0?f.length:0;let h=i.get(o);if(h===void 0||h.count!==d){let C=function(){v.dispose(),i.delete(o),o.removeEventListener("dispose",C)};h!==void 0&&h.texture.dispose();const p=o.morphAttributes.position!==void 0,g=o.morphAttributes.normal!==void 0,x=o.morphAttributes.color!==void 0,m=o.morphAttributes.position||[],_=o.morphAttributes.normal||[],M=o.morphAttributes.color||[];let T=0;p===!0&&(T=1),g===!0&&(T=2),x===!0&&(T=3);let S=o.attributes.position.count*T,R=1;S>e.maxTextureSize&&(R=Math.ceil(S/e.maxTextureSize),S=e.maxTextureSize);const E=new Float32Array(S*R*4*d),v=new Kv(E,S,R,d);v.type=Li,v.needsUpdate=!0;const y=T*4;for(let w=0;w<d;w++){const A=m[w],U=_[w],P=M[w],N=S*R*4*w;for(let k=0;k<A.count;k++){const W=k*y;p===!0&&(r.fromBufferAttribute(A,k),E[N+W+0]=r.x,E[N+W+1]=r.y,E[N+W+2]=r.z,E[N+W+3]=0),g===!0&&(r.fromBufferAttribute(U,k),E[N+W+4]=r.x,E[N+W+5]=r.y,E[N+W+6]=r.z,E[N+W+7]=0),x===!0&&(r.fromBufferAttribute(P,k),E[N+W+8]=r.x,E[N+W+9]=r.y,E[N+W+10]=r.z,E[N+W+11]=P.itemSize===4?r.w:1)}}h={count:d,texture:v,size:new Ze(S,R)},i.set(o,h),o.addEventListener("dispose",C)}if(a.isInstancedMesh===!0&&a.morphTexture!==null)l.getUniforms().setValue(n,"morphTexture",a.morphTexture,t);else{let p=0;for(let x=0;x<u.length;x++)p+=u[x];const g=o.morphTargetsRelative?1:1-p;l.getUniforms().setValue(n,"morphTargetBaseInfluence",g),l.getUniforms().setValue(n,"morphTargetInfluences",u)}l.getUniforms().setValue(n,"morphTargetsTexture",h.texture,t),l.getUniforms().setValue(n,"morphTargetsTextureSize",h.size)}return{update:s}}function q2(n,e,t,i,r){let s=new WeakMap;function a(u){const f=r.render.frame,d=u.geometry,h=e.get(u,d);if(s.get(h)!==f&&(e.update(h),s.set(h,f)),u.isInstancedMesh&&(u.hasEventListener("dispose",l)===!1&&u.addEventListener("dispose",l),s.get(u)!==f&&(t.update(u.instanceMatrix,n.ARRAY_BUFFER),u.instanceColor!==null&&t.update(u.instanceColor,n.ARRAY_BUFFER),s.set(u,f))),u.isSkinnedMesh){const p=u.skeleton;s.get(p)!==f&&(p.update(),s.set(p,f))}return h}function o(){s=new WeakMap}function l(u){const f=u.target;f.removeEventListener("dispose",l),i.releaseStatesOfObject(f),t.remove(f.instanceMatrix),f.instanceColor!==null&&t.remove(f.instanceColor)}return{update:a,dispose:o}}const Y2={[Pv]:"LINEAR_TONE_MAPPING",[Lv]:"REINHARD_TONE_MAPPING",[Nv]:"CINEON_TONE_MAPPING",[Ld]:"ACES_FILMIC_TONE_MAPPING",[Dv]:"AGX_TONE_MAPPING",[Uv]:"NEUTRAL_TONE_MAPPING",[Iv]:"CUSTOM_TONE_MAPPING"};function J2(n,e,t,i,r,s){const a=new pr(e,t,{type:n,depthBuffer:r,stencilBuffer:s,samples:i?4:0,storeMultisampledDepthBuffer:!1,storeMultisampledStencilBuffer:!1,resolveDepthBuffer:!1,resolveStencilBuffer:!1});let o=null,l=null,u=null;const f=new Zn;f.setAttribute("position",new nn([-1,3,0,-1,-1,0,3,-1,0],3)),f.setAttribute("uv",new nn([0,2,0,0,2,0],2));const d=new NS({uniforms:{tDiffuse:{value:null}},vertexShader:`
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
			}`,depthTest:!1,depthWrite:!1}),h=new In(f,d),p=new S0(-1,1,1,-1,0,1);let g=null,x=null,m=!1,_,M=null,T=[],S=!1,R=performance.now();this.setSize=function(E,v){a.setSize(E,v),o!==null&&o.setSize(E,v),l!==null&&l.setSize(E,v);for(let y=0;y<T.length;y++){const C=T[y];C.setSize&&C.setSize(E,v)}},this.setEffects=function(E){T=E,S=T.length>0&&T[0].isRenderPass===!0;const v=a.width,y=a.height;T.length>0&&o===null&&(o=new pr(v,y,{type:yr,depthBuffer:!1,stencilBuffer:!1}),l=new pr(v,y,{type:yr,depthBuffer:!1,stencilBuffer:!1}));const C=r===!0&&T.some(w=>w.needsDepthTexture===!0);C!==(a.depthTexture!==null)&&(C===!0&&u===null&&(u=new Ga(v,y),s===!0&&(u.format=Lr,u.type=Ba)),a.dispose(),a.depthTexture=C?u:null,a.resolveDepthBuffer=C,a.storeMultisampledDepthBuffer=C);for(let w=0;w<T.length;w++){const A=T[w];A.setSize&&A.setSize(v,y),C&&A.needsDepthTexture===!0&&A.setDepthTexture&&A.setDepthTexture(u)}},this.begin=function(E,v){if(m||E.toneMapping===zr&&T.length===0)return!1;if(M=v,v!==null){const y=v.width,C=v.height;(a.width!==y||a.height!==C)&&this.setSize(y,C)}return S===!1&&E.setRenderTarget(a),_=E.toneMapping,E.toneMapping=zr,!0},this.hasRenderPass=function(){return S},this.end=function(E){E.toneMapping=_,m=!0;const v=performance.now(),y=(v-R)/1e3;R=v;let C=a,w=o;for(let A=0;A<T.length;A++){const U=T[A];U.enabled!==!1&&(U.render(E,w,C,y),U.needsSwap!==!1&&(C=w,w=w===o?l:o))}if(g!==E.outputColorSpace||x!==E.toneMapping){g=E.outputColorSpace,x=E.toneMapping,d.defines={},Ot.getTransfer(g)===Jt&&(d.defines.SRGB_TRANSFER="");const A=Y2[x];A&&(d.defines[A]=""),d.needsUpdate=!0}d.uniforms.tDiffuse.value=C.texture,E.setRenderTarget(M),E.render(h,p),M=null,m=!1},this.isCompositing=function(){return m},this.dispose=function(){a.dispose(),o!==null&&o.dispose(),l!==null&&l.dispose(),u!==null&&u.dispose(),f.dispose(),d.dispose()}}const R0=new Xn,C0=new Ga(1,1),P0=new c0(1),L0=new Kv,N0=new RM,I0=new l0,Ep=[],Tp=[],Ap=new Float32Array(16),Rp=new Float32Array(9),Cp=new Float32Array(4);function ja(n,e,t){const i=n[0];if(i<=0||i>0)return n;const r=e*t;let s=Ep[r];if(s===void 0&&(s=new Float32Array(r),Ep[r]=s),e!==0){i.toArray(s,0);for(let a=1,o=0;a!==e;++a)o+=t,n[a].toArray(s,o)}return s}function An(n,e){if(n.length!==e.length)return!1;for(let t=0,i=n.length;t<i;t++)if(n[t]!==e[t])return!1;return!0}function Rn(n,e){for(let t=0,i=e.length;t<i;t++)n[t]=e[t]}function Fc(n,e){let t=Tp[e];t===void 0&&(t=new Int32Array(e),Tp[e]=t);for(let i=0;i!==e;++i)t[i]=n.allocateTextureUnit();return t}function Z2(n,e){const t=this.cache;t[0]!==e&&(n.uniform1f(this.addr,e),t[0]=e)}function K2(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(n.uniform2f(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(An(t,e))return;n.uniform2fv(this.addr,e),Rn(t,e)}}function Q2(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(n.uniform3f(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else if(e.r!==void 0)(t[0]!==e.r||t[1]!==e.g||t[2]!==e.b)&&(n.uniform3f(this.addr,e.r,e.g,e.b),t[0]=e.r,t[1]=e.g,t[2]=e.b);else{if(An(t,e))return;n.uniform3fv(this.addr,e),Rn(t,e)}}function $2(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(n.uniform4f(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(An(t,e))return;n.uniform4fv(this.addr,e),Rn(t,e)}}function j2(n,e){const t=this.cache,i=e.elements;if(i===void 0){if(An(t,e))return;n.uniformMatrix2fv(this.addr,!1,e),Rn(t,e)}else{if(An(t,i))return;Cp.set(i),n.uniformMatrix2fv(this.addr,!1,Cp),Rn(t,i)}}function eE(n,e){const t=this.cache,i=e.elements;if(i===void 0){if(An(t,e))return;n.uniformMatrix3fv(this.addr,!1,e),Rn(t,e)}else{if(An(t,i))return;Rp.set(i),n.uniformMatrix3fv(this.addr,!1,Rp),Rn(t,i)}}function tE(n,e){const t=this.cache,i=e.elements;if(i===void 0){if(An(t,e))return;n.uniformMatrix4fv(this.addr,!1,e),Rn(t,e)}else{if(An(t,i))return;Ap.set(i),n.uniformMatrix4fv(this.addr,!1,Ap),Rn(t,i)}}function nE(n,e){const t=this.cache;e=Number(e),t[0]!==e&&(n.uniform1i(this.addr,e),t[0]=e)}function iE(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(n.uniform2i(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(An(t,e))return;n.uniform2iv(this.addr,e),Rn(t,e)}}function rE(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(n.uniform3i(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(An(t,e))return;n.uniform3iv(this.addr,e),Rn(t,e)}}function sE(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(n.uniform4i(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(An(t,e))return;n.uniform4iv(this.addr,e),Rn(t,e)}}function aE(n,e){const t=this.cache;t[0]!==e&&(n.uniform1ui(this.addr,e),t[0]=e)}function oE(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y)&&(n.uniform2ui(this.addr,e.x,e.y),t[0]=e.x,t[1]=e.y);else{if(An(t,e))return;n.uniform2uiv(this.addr,e),Rn(t,e)}}function lE(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z)&&(n.uniform3ui(this.addr,e.x,e.y,e.z),t[0]=e.x,t[1]=e.y,t[2]=e.z);else{if(An(t,e))return;n.uniform3uiv(this.addr,e),Rn(t,e)}}function cE(n,e){const t=this.cache;if(e.x!==void 0)(t[0]!==e.x||t[1]!==e.y||t[2]!==e.z||t[3]!==e.w)&&(n.uniform4ui(this.addr,e.x,e.y,e.z,e.w),t[0]=e.x,t[1]=e.y,t[2]=e.z,t[3]=e.w);else{if(An(t,e))return;n.uniform4uiv(this.addr,e),Rn(t,e)}}function zc(n){return n.version===0&&(n.compareFunction=Xv,n.needsUpdate=!0),n}function uE(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r);let s;this.type===n.SAMPLER_2D_SHADOW?s=zc(C0):s=R0,t.setTexture2D(e||s,r)}function fE(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r),t.setTexture3D(e||N0,r)}function dE(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r);let s;this.type===n.SAMPLER_CUBE_SHADOW?s=zc(P0):s=I0,t.setTextureCube(e||s,r)}function hE(n,e,t){const i=this.cache,r=t.allocateTextureUnit();i[0]!==r&&(n.uniform1i(this.addr,r),i[0]=r),t.setTexture2DArray(e||L0,r)}function pE(n){switch(n){case 5126:return Z2;case 35664:return K2;case 35665:return Q2;case 35666:return $2;case 35674:return j2;case 35675:return eE;case 35676:return tE;case 5124:case 35670:return nE;case 35667:case 35671:return iE;case 35668:case 35672:return rE;case 35669:case 35673:return sE;case 5125:return aE;case 36294:return oE;case 36295:return lE;case 36296:return cE;case 35678:case 36198:case 36298:case 36306:case 35682:return uE;case 35679:case 36299:case 36307:return fE;case 35680:case 36300:case 36308:case 36293:return dE;case 36289:case 36303:case 36311:case 36292:return hE}}function mE(n,e){n.uniform1fv(this.addr,e)}function vE(n,e){const t=ja(e,this.size,2);n.uniform2fv(this.addr,t)}function gE(n,e){const t=ja(e,this.size,3);n.uniform3fv(this.addr,t)}function _E(n,e){const t=ja(e,this.size,4);n.uniform4fv(this.addr,t)}function xE(n,e){const t=ja(e,this.size,4);n.uniformMatrix2fv(this.addr,!1,t)}function yE(n,e){const t=ja(e,this.size,9);n.uniformMatrix3fv(this.addr,!1,t)}function ME(n,e){const t=ja(e,this.size,16);n.uniformMatrix4fv(this.addr,!1,t)}function SE(n,e){n.uniform1iv(this.addr,e)}function bE(n,e){n.uniform2iv(this.addr,e)}function wE(n,e){n.uniform3iv(this.addr,e)}function EE(n,e){n.uniform4iv(this.addr,e)}function TE(n,e){n.uniform1uiv(this.addr,e)}function AE(n,e){n.uniform2uiv(this.addr,e)}function RE(n,e){n.uniform3uiv(this.addr,e)}function CE(n,e){n.uniform4uiv(this.addr,e)}function PE(n,e,t){const i=this.cache,r=e.length,s=Fc(t,r);An(i,s)||(n.uniform1iv(this.addr,s),Rn(i,s));let a;this.type===n.SAMPLER_2D_SHADOW?a=zc(C0):a=R0;for(let o=0;o!==r;++o)t.setTexture2D(e[o]||a,s[o])}function LE(n,e,t){const i=this.cache,r=e.length,s=Fc(t,r);An(i,s)||(n.uniform1iv(this.addr,s),Rn(i,s));for(let a=0;a!==r;++a)t.setTexture3D(e[a]||N0,s[a])}function NE(n,e,t){const i=this.cache,r=e.length,s=Fc(t,r);An(i,s)||(n.uniform1iv(this.addr,s),Rn(i,s));let a;this.type===n.SAMPLER_CUBE_SHADOW?a=zc(P0):a=I0;for(let o=0;o!==r;++o)t.setTextureCube(e[o]||a,s[o])}function IE(n,e,t){const i=this.cache,r=e.length,s=Fc(t,r);An(i,s)||(n.uniform1iv(this.addr,s),Rn(i,s));for(let a=0;a!==r;++a)t.setTexture2DArray(e[a]||L0,s[a])}function DE(n){switch(n){case 5126:return mE;case 35664:return vE;case 35665:return gE;case 35666:return _E;case 35674:return xE;case 35675:return yE;case 35676:return ME;case 5124:case 35670:return SE;case 35667:case 35671:return bE;case 35668:case 35672:return wE;case 35669:case 35673:return EE;case 5125:return TE;case 36294:return AE;case 36295:return RE;case 36296:return CE;case 35678:case 36198:case 36298:case 36306:case 35682:return PE;case 35679:case 36299:case 36307:return LE;case 35680:case 36300:case 36308:case 36293:return NE;case 36289:case 36303:case 36311:case 36292:return IE}}class UE{constructor(e,t,i){this.id=e,this.addr=i,this.cache=[],this.type=t.type,this.setValue=pE(t.type)}}class OE{constructor(e,t,i){this.id=e,this.addr=i,this.cache=[],this.type=t.type,this.size=t.size,this.setValue=DE(t.type)}}class kE{constructor(e){this.id=e,this.seq=[],this.map={}}setValue(e,t,i){const r=this.seq;for(let s=0,a=r.length;s!==a;++s){const o=r[s];o.setValue(e,t[o.id],i)}}}const Lu=/(\w+)(\])?(\[|\.)?/g;function Pp(n,e){n.seq.push(e),n.map[e.id]=e}function FE(n,e,t){const i=n.name,r=i.length;for(Lu.lastIndex=0;;){const s=Lu.exec(i),a=Lu.lastIndex;let o=s[1];const l=s[2]==="]",u=s[3];if(l&&(o=o|0),u===void 0||u==="["&&a+2===r){Pp(t,u===void 0?new UE(o,n,e):new OE(o,n,e));break}else{let d=t.map[o];d===void 0&&(d=new kE(o),Pp(t,d)),t=d}}}class ec{constructor(e,t){this.seq=[],this.map={};const i=e.getProgramParameter(t,e.ACTIVE_UNIFORMS);for(let a=0;a<i;++a){const o=e.getActiveUniform(t,a),l=e.getUniformLocation(t,o.name);FE(o,l,this)}const r=[],s=[];for(const a of this.seq)a.type===e.SAMPLER_2D_SHADOW||a.type===e.SAMPLER_CUBE_SHADOW||a.type===e.SAMPLER_2D_ARRAY_SHADOW?r.push(a):s.push(a);r.length>0&&(this.seq=r.concat(s))}setValue(e,t,i,r){const s=this.map[t];s!==void 0&&s.setValue(e,i,r)}setOptional(e,t,i){const r=t[i];r!==void 0&&this.setValue(e,i,r)}static upload(e,t,i,r){for(let s=0,a=t.length;s!==a;++s){const o=t[s],l=i[o.id];l.needsUpdate!==!1&&o.setValue(e,l.value,r)}}static seqWithValue(e,t){const i=[];for(let r=0,s=e.length;r!==s;++r){const a=e[r];a.id in t&&i.push(a)}return i}}function Lp(n,e,t){const i=n.createShader(e);return n.shaderSource(i,t),n.compileShader(i),i}const zE=37297;let BE=0;function GE(n,e){const t=n.split(`
`),i=[],r=Math.max(e-6,0),s=Math.min(e+6,t.length);for(let a=r;a<s;a++){const o=a+1;i.push(`${o===e?">":" "} ${o}: ${t[a]}`)}return i.join(`
`)}const Np=new Et;function HE(n){Ot._getMatrix(Np,Ot.workingColorSpace,n);const e=`mat3( ${Np.elements.map(t=>t.toFixed(4))} )`;switch(Ot.getTransfer(n)){case _c:return[e,"LinearTransferOETF"];case Jt:return[e,"sRGBTransferOETF"];default:return wt("WebGLProgram: Unsupported color space: ",n),[e,"LinearTransferOETF"]}}function Ip(n,e,t){const i=n.getShaderParameter(e,n.COMPILE_STATUS),s=(n.getShaderInfoLog(e)||"").trim();if(i&&s==="")return"";const a=/ERROR: 0:(\d+)/.exec(s);if(a){const o=parseInt(a[1]);return t.toUpperCase()+`

`+s+`

`+GE(n.getShaderSource(e),o)}else return s}function VE(n,e){const t=HE(e);return[`vec4 ${n}( vec4 value ) {`,`	return ${t[1]}( vec4( ${t[0]} * value.rgb, value.a ) );`,"}"].join(`
`)}const WE={[Pv]:"Linear",[Lv]:"Reinhard",[Nv]:"Cineon",[Ld]:"ACESFilmic",[Dv]:"AgX",[Uv]:"Neutral",[Iv]:"Custom"};function XE(n,e){const t=WE[e];return t===void 0?(wt("WebGLProgram: Unsupported toneMapping:",e),"vec3 "+n+"( vec3 color ) { return LinearToneMapping( color ); }"):"vec3 "+n+"( vec3 color ) { return "+t+"ToneMapping( color ); }"}const Gl=new he;function qE(){Ot.getLuminanceCoefficients(Gl);const n=Gl.x.toFixed(4),e=Gl.y.toFixed(4),t=Gl.z.toFixed(4);return["float luminance( const in vec3 rgb ) {",`	const vec3 weights = vec3( ${n}, ${e}, ${t} );`,"	return dot( weights, rgb );","}"].join(`
`)}function YE(n){return[n.extensionClipCullDistance?"#extension GL_ANGLE_clip_cull_distance : require":"",n.extensionMultiDraw?"#extension GL_ANGLE_multi_draw : require":""].filter(So).join(`
`)}function JE(n){const e=[];for(const t in n){const i=n[t];i!==!1&&e.push("#define "+t+" "+i)}return e.join(`
`)}function ZE(n,e){const t={},i=n.getProgramParameter(e,n.ACTIVE_ATTRIBUTES);for(let r=0;r<i;r++){const s=n.getActiveAttrib(e,r),a=s.name;let o=1;s.type===n.FLOAT_MAT2&&(o=2),s.type===n.FLOAT_MAT3&&(o=3),s.type===n.FLOAT_MAT4&&(o=4),t[a]={type:s.type,location:n.getAttribLocation(e,a),locationSize:o}}return t}function So(n){return n!==""}function Dp(n,e){const t=e.numSpotLightShadows+e.numSpotLightMaps-e.numSpotLightShadowsWithMaps;return n.replace(/NUM_SUN_LIGHTS/g,e.numSunLights).replace(/NUM_DIR_LIGHTS/g,e.numDirLights).replace(/NUM_SPOT_LIGHTS/g,e.numSpotLights).replace(/NUM_SPOT_LIGHT_MAPS/g,e.numSpotLightMaps).replace(/NUM_SPOT_LIGHT_COORDS/g,t).replace(/NUM_RECT_AREA_LIGHTS/g,e.numRectAreaLights).replace(/NUM_POINT_LIGHTS/g,e.numPointLights).replace(/NUM_HEMI_LIGHTS/g,e.numHemiLights).replace(/NUM_SUN_LIGHT_SHADOWS/g,e.numSunLightShadows).replace(/NUM_DIR_LIGHT_SHADOWS/g,e.numDirLightShadows).replace(/NUM_SPOT_LIGHT_SHADOWS_WITH_MAPS/g,e.numSpotLightShadowsWithMaps).replace(/NUM_SPOT_LIGHT_SHADOWS/g,e.numSpotLightShadows).replace(/NUM_POINT_LIGHT_SHADOWS/g,e.numPointLightShadows).replace(/NUM_LIGHT_PROBE_GRIDS/g,e.numLightProbeGrids)}function Up(n,e){return n.replace(/NUM_CLIPPING_PLANES/g,e.numClippingPlanes).replace(/UNION_CLIPPING_PLANES/g,e.numClippingPlanes-e.numClipIntersection)}const KE=/^[ \t]*#include +<([\w\d./]+)>/gm;function Qf(n){return n.replace(KE,QE)}function QE(n,e){const t=Rt[e];if(t===void 0)throw new Error("THREE.WebGLProgram: Can not resolve #include <"+e+">");return Qf(t)}const $E=/#pragma unroll_loop_start\s+for\s*\(\s*int\s+i\s*=\s*(\d+)\s*;\s*i\s*<\s*(\d+)\s*;\s*i\s*\+\+\s*\)\s*{([\s\S]+?)}\s+#pragma unroll_loop_end/g;function Op(n){return n.replace($E,jE)}function jE(n,e,t,i){let r="";for(let s=parseInt(e);s<parseInt(t);s++)r+=i.replace(/\[\s*i\s*\]/g,"[ "+s+" ]").replace(/UNROLLED_LOOP_INDEX/g,s);return r}function kp(n){let e=`precision ${n.precision} float;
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
#define LOW_PRECISION`),e}const eT={[Yl]:"SHADOWMAP_TYPE_PCF",[xo]:"SHADOWMAP_TYPE_VSM"};function tT(n){return eT[n.shadowMapType]||"SHADOWMAP_TYPE_BASIC"}const nT={[Ks]:"ENVMAP_MODE_REFRACTION"};function iT(n){return n.envMap===!1?"ENVMAP_MODE_REFLECTION":nT[n.envMapMode]||"ENVMAP_MODE_REFLECTION"}const rT={[Pd]:"ENVMAP_BLENDING_MULTIPLY",[oM]:"ENVMAP_BLENDING_MIX",[lM]:"ENVMAP_BLENDING_ADD"};function sT(n){return n.envMap===!1?"ENVMAP_BLENDING_NONE":rT[n.combine]||"ENVMAP_BLENDING_NONE"}function aT(n,e,t,i){const r=n.getContext(),s=t.defines;let a=t.vertexShader,o=t.fragmentShader;const l=tT(t),u=t.envMapPMREM===!0?"ENVMAP_TYPE_PMREM":"ENVMAP_TYPE_CUBE",f=iT(t),d=sT(t),h=YE(t),p=JE(s),g=r.createProgram();let x,m,_=t.glslVersion?"#version "+t.glslVersion+`
`:"";t.isRawShaderMaterial?(x=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,p].filter(So).join(`
`),x.length>0&&(x+=`
`),m=["#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,p].filter(So).join(`
`),m.length>0&&(m+=`
`)):(x=[kp(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,p,t.extensionClipCullDistance?"#define USE_CLIP_DISTANCE":"",t.batching?"#define USE_BATCHING":"",t.batchingColor?"#define USE_BATCHING_COLOR":"",t.instancing?"#define USE_INSTANCING":"",t.instancingColor?"#define USE_INSTANCING_COLOR":"",t.instancingMorph?"#define USE_INSTANCING_MORPH":"",t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.map?"#define USE_MAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+f:"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.displacementMap?"#define USE_DISPLACEMENTMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.diffuseRoughnessMap?"#define USE_DIFFUSE_ROUGHNESSMAP":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.mapUv?"#define MAP_UV "+t.mapUv:"",t.alphaMapUv?"#define ALPHAMAP_UV "+t.alphaMapUv:"",t.lightMapUv?"#define LIGHTMAP_UV "+t.lightMapUv:"",t.aoMapUv?"#define AOMAP_UV "+t.aoMapUv:"",t.emissiveMapUv?"#define EMISSIVEMAP_UV "+t.emissiveMapUv:"",t.bumpMapUv?"#define BUMPMAP_UV "+t.bumpMapUv:"",t.normalMapUv?"#define NORMALMAP_UV "+t.normalMapUv:"",t.displacementMapUv?"#define DISPLACEMENTMAP_UV "+t.displacementMapUv:"",t.metalnessMapUv?"#define METALNESSMAP_UV "+t.metalnessMapUv:"",t.roughnessMapUv?"#define ROUGHNESSMAP_UV "+t.roughnessMapUv:"",t.anisotropyMapUv?"#define ANISOTROPYMAP_UV "+t.anisotropyMapUv:"",t.clearcoatMapUv?"#define CLEARCOATMAP_UV "+t.clearcoatMapUv:"",t.clearcoatNormalMapUv?"#define CLEARCOAT_NORMALMAP_UV "+t.clearcoatNormalMapUv:"",t.clearcoatRoughnessMapUv?"#define CLEARCOAT_ROUGHNESSMAP_UV "+t.clearcoatRoughnessMapUv:"",t.diffuseRoughnessMapUv?"#define DIFFUSE_ROUGHNESSMAP_UV "+t.diffuseRoughnessMapUv:"",t.iridescenceMapUv?"#define IRIDESCENCEMAP_UV "+t.iridescenceMapUv:"",t.iridescenceThicknessMapUv?"#define IRIDESCENCE_THICKNESSMAP_UV "+t.iridescenceThicknessMapUv:"",t.sheenColorMapUv?"#define SHEEN_COLORMAP_UV "+t.sheenColorMapUv:"",t.sheenRoughnessMapUv?"#define SHEEN_ROUGHNESSMAP_UV "+t.sheenRoughnessMapUv:"",t.specularMapUv?"#define SPECULARMAP_UV "+t.specularMapUv:"",t.specularColorMapUv?"#define SPECULAR_COLORMAP_UV "+t.specularColorMapUv:"",t.specularIntensityMapUv?"#define SPECULAR_INTENSITYMAP_UV "+t.specularIntensityMapUv:"",t.transmissionMapUv?"#define TRANSMISSIONMAP_UV "+t.transmissionMapUv:"",t.thicknessMapUv?"#define THICKNESSMAP_UV "+t.thicknessMapUv:"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexNormals?"#define HAS_NORMAL":"",t.vertexColors?"#define USE_COLOR":"",t.vertexAlphas?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.flatShading?"#define FLAT_SHADED":"",t.skinning?"#define USE_SKINNING":"",t.morphTargets?"#define USE_MORPHTARGETS":"",t.morphNormals&&t.flatShading===!1?"#define USE_MORPHNORMALS":"",t.morphColors?"#define USE_MORPHCOLORS":"",t.morphTargetsCount>0?"#define MORPHTARGETS_TEXTURE_STRIDE "+t.morphTextureStride:"",t.morphTargetsCount>0?"#define MORPHTARGETS_COUNT "+t.morphTargetsCount:"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+l:"",t.sizeAttenuation?"#define USE_SIZEATTENUATION":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 modelMatrix;","uniform mat4 modelViewMatrix;","uniform mat4 projectionMatrix;","uniform mat4 viewMatrix;","uniform mat3 normalMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;","#ifdef USE_INSTANCING","	attribute mat4 instanceMatrix;","#endif","#ifdef USE_INSTANCING_COLOR","	attribute vec3 instanceColor;","#endif","#ifdef USE_INSTANCING_MORPH","	uniform sampler2D morphTexture;","#endif","attribute vec3 position;","attribute vec3 normal;","attribute vec2 uv;","#ifdef USE_UV1","	attribute vec2 uv1;","#endif","#ifdef USE_UV2","	attribute vec2 uv2;","#endif","#ifdef USE_UV3","	attribute vec2 uv3;","#endif","#ifdef USE_TANGENT","	attribute vec4 tangent;","#endif","#if defined( USE_COLOR_ALPHA )","	attribute vec4 color;","#elif defined( USE_COLOR )","	attribute vec3 color;","#endif","#ifdef USE_SKINNING","	attribute vec4 skinIndex;","	attribute vec4 skinWeight;","#endif",`
`].filter(So).join(`
`),m=[kp(t),"#define SHADER_TYPE "+t.shaderType,"#define SHADER_NAME "+t.shaderName,p,t.useFog&&t.fog?"#define USE_FOG":"",t.useFog&&t.fogExp2?"#define FOG_EXP2":"",t.alphaToCoverage?"#define ALPHA_TO_COVERAGE":"",t.map?"#define USE_MAP":"",t.matcap?"#define USE_MATCAP":"",t.envMap?"#define USE_ENVMAP":"",t.envMap?"#define "+u:"",t.envMap?"#define "+f:"",t.envMap?"#define "+d:"",t.envMapPMREM?"#define ENVMAP_MAX_LOD "+t.envMapMaxLod+".0":"",t.envMapPMREM?"#define ENVMAP_SIZE "+t.envMapSize+".0":"",t.lightMap?"#define USE_LIGHTMAP":"",t.aoMap?"#define USE_AOMAP":"",t.bumpMap?"#define USE_BUMPMAP":"",t.normalMap?"#define USE_NORMALMAP":"",t.normalMapObjectSpace?"#define USE_NORMALMAP_OBJECTSPACE":"",t.normalMapTangentSpace?"#define USE_NORMALMAP_TANGENTSPACE":"",t.packedNormalMap?"#define USE_PACKED_NORMALMAP":"",t.emissiveMap?"#define USE_EMISSIVEMAP":"",t.anisotropy?"#define USE_ANISOTROPY":"",t.anisotropyMap?"#define USE_ANISOTROPYMAP":"",t.clearcoat?"#define USE_CLEARCOAT":"",t.clearcoatMap?"#define USE_CLEARCOATMAP":"",t.clearcoatRoughnessMap?"#define USE_CLEARCOAT_ROUGHNESSMAP":"",t.clearcoatNormalMap?"#define USE_CLEARCOAT_NORMALMAP":"",t.diffuseRoughness?"#define USE_DIFFUSE_ROUGHNESS":"",t.diffuseRoughnessMap?"#define USE_DIFFUSE_ROUGHNESSMAP":"",t.dispersion?"#define USE_DISPERSION":"",t.retroreflection?"#define USE_RETROREFLECTION":"",t.iridescence?"#define USE_IRIDESCENCE":"",t.iridescenceMap?"#define USE_IRIDESCENCEMAP":"",t.iridescenceThicknessMap?"#define USE_IRIDESCENCE_THICKNESSMAP":"",t.specularMap?"#define USE_SPECULARMAP":"",t.specularColorMap?"#define USE_SPECULAR_COLORMAP":"",t.specularIntensityMap?"#define USE_SPECULAR_INTENSITYMAP":"",t.roughnessMap?"#define USE_ROUGHNESSMAP":"",t.metalnessMap?"#define USE_METALNESSMAP":"",t.alphaMap?"#define USE_ALPHAMAP":"",t.alphaTest?"#define USE_ALPHATEST":"",t.alphaHash?"#define USE_ALPHAHASH":"",t.sheen?"#define USE_SHEEN":"",t.sheenColorMap?"#define USE_SHEEN_COLORMAP":"",t.sheenRoughnessMap?"#define USE_SHEEN_ROUGHNESSMAP":"",t.transmission?"#define USE_TRANSMISSION":"",t.transmissionMap?"#define USE_TRANSMISSIONMAP":"",t.thicknessMap?"#define USE_THICKNESSMAP":"",t.vertexTangents&&t.flatShading===!1?"#define USE_TANGENT":"",t.vertexColors||t.instancingColor?"#define USE_COLOR":"",t.vertexAlphas||t.batchingColor?"#define USE_COLOR_ALPHA":"",t.vertexUv1s?"#define USE_UV1":"",t.vertexUv2s?"#define USE_UV2":"",t.vertexUv3s?"#define USE_UV3":"",t.pointsUvs?"#define USE_POINTS_UV":"",t.gradientMap?"#define USE_GRADIENTMAP":"",t.flatShading?"#define FLAT_SHADED":"",t.doubleSided?"#define DOUBLE_SIDED":"",t.flipSided?"#define FLIP_SIDED":"",t.shadowMapEnabled?"#define USE_SHADOWMAP":"",t.shadowMapEnabled?"#define "+l:"",t.premultipliedAlpha?"#define PREMULTIPLIED_ALPHA":"",t.decodeVideoTexture?"#define DECODE_VIDEO_TEXTURE":"",t.decodeVideoTextureEmissive?"#define DECODE_VIDEO_TEXTURE_EMISSIVE":"",t.logarithmicDepthBuffer?"#define USE_LOGARITHMIC_DEPTH_BUFFER":"",t.reversedDepthBuffer?"#define USE_REVERSED_DEPTH_BUFFER":"","uniform mat4 viewMatrix;","uniform vec3 cameraPosition;","uniform bool isOrthographic;",t.toneMapping!==zr?"#define TONE_MAPPING":"",t.toneMapping!==zr?Rt.tonemapping_pars_fragment:"",t.toneMapping!==zr?XE("toneMapping",t.toneMapping):"",t.dithering?"#define DITHERING":"",t.opaque?"#define OPAQUE":"",Rt.colorspace_pars_fragment,VE("linearToOutputTexel",t.outputColorSpace),qE(),t.useDepthPacking?"#define DEPTH_PACKING "+t.depthPacking:"",`
`].filter(So).join(`
`)),a=Qf(a),a=Dp(a,t),a=Up(a,t),o=Qf(o),o=Dp(o,t),o=Up(o,t),a=Op(a),o=Op(o),t.isRawShaderMaterial!==!0&&(_=`#version 300 es
`,x=[h,"#define attribute in","#define varying out","#define texture2D texture"].join(`
`)+`
`+x,m=["#define varying in",t.glslVersion===Dh?"":"layout(location = 0) out highp vec4 pc_fragColor;",t.glslVersion===Dh?"":"#define gl_FragColor pc_fragColor","#define gl_FragDepthEXT gl_FragDepth","#define texture2D texture","#define textureCube texture","#define texture2DProj textureProj","#define texture2DLodEXT textureLod","#define texture2DProjLodEXT textureProjLod","#define textureCubeLodEXT textureLod","#define texture2DGradEXT textureGrad","#define texture2DProjGradEXT textureProjGrad","#define textureCubeGradEXT textureGrad"].join(`
`)+`
`+m);const M=_+x+a,T=_+m+o,S=Lp(r,r.VERTEX_SHADER,M),R=Lp(r,r.FRAGMENT_SHADER,T);r.attachShader(g,S),r.attachShader(g,R),t.index0AttributeName!==void 0?r.bindAttribLocation(g,0,t.index0AttributeName):t.hasPositionAttribute===!0&&r.bindAttribLocation(g,0,"position"),r.linkProgram(g);function E(w){if(n.debug.checkShaderErrors){const A=r.getProgramInfoLog(g)||"",U=r.getShaderInfoLog(S)||"",P=r.getShaderInfoLog(R)||"",N=A.trim(),k=U.trim(),W=P.trim();let B=!0,ne=!0;if(r.getProgramParameter(g,r.LINK_STATUS)===!1)if(B=!1,typeof n.debug.onShaderError=="function")n.debug.onShaderError(r,g,S,R);else{const K=Ip(r,S,"vertex"),j=Ip(r,R,"fragment");zt("WebGLProgram: Shader Error "+r.getError()+" - VALIDATE_STATUS "+r.getProgramParameter(g,r.VALIDATE_STATUS)+`

Material Name: `+w.name+`
Material Type: `+w.type+`

Program Info Log: `+N+`
`+K+`
`+j)}else N!==""?wt("WebGLProgram: Program Info Log:",N):(k===""||W==="")&&(ne=!1);ne&&(w.diagnostics={runnable:B,programLog:N,vertexShader:{log:k,prefix:x},fragmentShader:{log:W,prefix:m}})}r.deleteShader(S),r.deleteShader(R),v=new ec(r,g),y=ZE(r,g)}let v;this.getUniforms=function(){return v===void 0&&E(this),v};let y;this.getAttributes=function(){return y===void 0&&E(this),y};let C=t.rendererExtensionParallelShaderCompile===!1;return this.isReady=function(){return C===!1&&(C=r.getProgramParameter(g,zE)),C},this.destroy=function(){i.releaseStatesOfProgram(this),r.deleteProgram(g),this.program=void 0},this.type=t.shaderType,this.name=t.shaderName,this.id=BE++,this.cacheKey=e,this.usedTimes=1,this.program=g,this.vertexShader=S,this.fragmentShader=R,this}let oT=0;class lT{constructor(){this.shaderCache=new Map,this.materialCache=new Map}update(e,t,i){const r=this._getShaderCacheForMaterial(e);return r.has(t)===!1&&(r.add(t),t.usedTimes++),r.has(i)===!1&&(r.add(i),i.usedTimes++),this}remove(e){const t=this.materialCache.get(e);for(const i of t)i.usedTimes--,i.usedTimes===0&&this.shaderCache.delete(i.code);return this.materialCache.delete(e),this}getVertexShaderStage(e){return this._getShaderStage(e.vertexShader)}getFragmentShaderStage(e){return this._getShaderStage(e.fragmentShader)}dispose(){this.shaderCache.clear(),this.materialCache.clear()}_getShaderCacheForMaterial(e){const t=this.materialCache;let i=t.get(e);return i===void 0&&(i=new Set,t.set(e,i)),i}_getShaderStage(e){const t=this.shaderCache;let i=t.get(e);return i===void 0&&(i=new cT(e),t.set(e,i)),i}}class cT{constructor(e){this.id=oT++,this.code=e,this.usedTimes=0}}function uT(n){return n===Qs||n===pc||n===mc}function fT(n,e,t,i,r,s){const a=new Qv,o=new lT,l=new Set,u=[],f=new Map,d=i.logarithmicDepthBuffer,h={MeshDepthMaterial:"depth",MeshDistanceMaterial:"distance",MeshNormalMaterial:"normal",MeshBasicMaterial:"basic",MeshLambertMaterial:"lambert",MeshPhongMaterial:"phong",MeshToonMaterial:"toon",MeshStandardMaterial:"physical",MeshPhysicalMaterial:"physical",MeshMatcapMaterial:"matcap",LineBasicMaterial:"basic",LineDashedMaterial:"dashed",PointsMaterial:"points",ShadowMaterial:"shadow",SpriteMaterial:"sprite"};function p(v){return l.add(v),v===0?"uv":`uv${v}`}function g(v,y,C,w,A,U){const P=w.fog,N=A.geometry,k=v.isMeshStandardMaterial||v.isMeshLambertMaterial||v.isMeshPhongMaterial?w.environment:null,W=v.isMeshStandardMaterial||v.isMeshLambertMaterial&&!v.envMap||v.isMeshPhongMaterial&&!v.envMap,B=e.get(v.envMap||k,W),ne=h[v.type];let K=i.precision;v.precision!==null&&(K=i.getMaxPrecision(v.precision),K!==v.precision&&wt("WebGLProgram.getParameters:",v.precision,"not supported, using",K,"instead."));const j=N.morphAttributes.position||N.morphAttributes.normal||N.morphAttributes.color,de=j!==void 0?j.length:0;let xe=0;N.morphAttributes.position!==void 0&&(xe=1),N.morphAttributes.normal!==void 0&&(xe=2),N.morphAttributes.color!==void 0&&(xe=3);let pe,ee,ve,Me;if(ne){const nt=ar[ne];pe=nt.vertexShader,ee=nt.fragmentShader}else{pe=v.vertexShader,ee=v.fragmentShader;const nt=o.getVertexShaderStage(v),At=o.getFragmentShaderStage(v);o.update(v,nt,At),ve=nt.id,Me=At.id}const re=n.getRenderTarget(),V=n.state.buffers.depth.getReversed(),se=A.isInstancedMesh===!0,Q=A.isBatchedMesh===!0,ae=!!v.map,Y=!!v.matcap,te=!!B,O=te&&B.isPMREMTexture===!0,q=!!v.aoMap,ie=!!v.lightMap,Se=!!v.bumpMap&&v.wireframe===!1,ye=!!v.normalMap,H=!!v.displacementMap,X=!!v.emissiveMap,ge=!!v.metalnessMap,le=!!v.roughnessMap,ue=v.anisotropy>0,F=v.clearcoat>0,Ne=v.diffuseRoughness>0,Pe=v.dispersion>0,Ie=v.retroreflectivity>0,be=v.iridescence>0,Qe=v.sheen>0,Je=v.transmission>0,$e=ue&&!!v.anisotropyMap,I=F&&!!v.clearcoatMap,b=F&&!!v.clearcoatNormalMap,$=F&&!!v.clearcoatRoughnessMap,we=Ne&&!!v.diffuseRoughnessMap,Re=be&&!!v.iridescenceMap,Be=be&&!!v.iridescenceThicknessMap,Ve=Qe&&!!v.sheenColorMap,De=Qe&&!!v.sheenRoughnessMap,Ee=!!v.specularMap,Ge=!!v.specularColorMap,ze=!!v.specularIntensityMap,J=Je&&!!v.transmissionMap,Le=Je&&!!v.thicknessMap,Xe=!!v.gradientMap,Ye=!!v.alphaMap,Oe=v.alphaTest>0,We=!!v.alphaHash,rt=!!v.extensions;let qe=zr;v.toneMapped&&(re===null||re.isXRRenderTarget===!0)&&(qe=n.toneMapping);const Tt=O?B.isCompressedCubeTexture?B.image[0].mipmaps:B.mipmaps:null,mt={shaderID:ne,shaderType:v.type,shaderName:v.name,vertexShader:pe,fragmentShader:ee,defines:v.defines,customVertexShaderID:ve,customFragmentShaderID:Me,isRawShaderMaterial:v.isRawShaderMaterial===!0,glslVersion:v.glslVersion,precision:K,batching:Q,batchingColor:Q&&A._colorsTexture!==null,instancing:se,instancingColor:se&&A.instanceColor!==null,instancingMorph:se&&A.morphTexture!==null,outputColorSpace:re===null?n.outputColorSpace:re.isXRRenderTarget===!0?re.texture.colorSpace:Ot.workingColorSpace,alphaToCoverage:!!v.alphaToCoverage,map:ae,matcap:Y,envMap:te,envMapMode:te&&B.mapping,envMapPMREM:O,envMapMaxLod:O?Tt.length-1:null,envMapSize:O?Tt[0].width:null,aoMap:q,lightMap:ie,bumpMap:Se,normalMap:ye,displacementMap:H,emissiveMap:X,normalMapObjectSpace:ye&&v.normalMapType===fM,normalMapTangentSpace:ye&&v.normalMapType===vc,packedNormalMap:ye&&v.normalMapType===vc&&uT(v.normalMap.format),metalnessMap:ge,roughnessMap:le,anisotropy:ue,anisotropyMap:$e,clearcoat:F,clearcoatMap:I,clearcoatNormalMap:b,clearcoatRoughnessMap:$,diffuseRoughness:Ne,diffuseRoughnessMap:we,dispersion:Pe,retroreflection:Ie,iridescence:be,iridescenceMap:Re,iridescenceThicknessMap:Be,sheen:Qe,sheenColorMap:Ve,sheenRoughnessMap:De,specularMap:Ee,specularColorMap:Ge,specularIntensityMap:ze,transmission:Je,transmissionMap:J,thicknessMap:Le,gradientMap:Xe,opaque:v.transparent===!1&&v.blending===To&&v.alphaToCoverage===!1,alphaMap:Ye,alphaTest:Oe,alphaHash:We,combine:v.combine,mapUv:ae&&p(v.map.channel),aoMapUv:q&&p(v.aoMap.channel),lightMapUv:ie&&p(v.lightMap.channel),bumpMapUv:Se&&p(v.bumpMap.channel),normalMapUv:ye&&p(v.normalMap.channel),displacementMapUv:H&&p(v.displacementMap.channel),emissiveMapUv:X&&p(v.emissiveMap.channel),metalnessMapUv:ge&&p(v.metalnessMap.channel),roughnessMapUv:le&&p(v.roughnessMap.channel),anisotropyMapUv:$e&&p(v.anisotropyMap.channel),clearcoatMapUv:I&&p(v.clearcoatMap.channel),clearcoatNormalMapUv:b&&p(v.clearcoatNormalMap.channel),clearcoatRoughnessMapUv:$&&p(v.clearcoatRoughnessMap.channel),diffuseRoughnessMapUv:we&&p(v.diffuseRoughnessMap.channel),iridescenceMapUv:Re&&p(v.iridescenceMap.channel),iridescenceThicknessMapUv:Be&&p(v.iridescenceThicknessMap.channel),sheenColorMapUv:Ve&&p(v.sheenColorMap.channel),sheenRoughnessMapUv:De&&p(v.sheenRoughnessMap.channel),specularMapUv:Ee&&p(v.specularMap.channel),specularColorMapUv:Ge&&p(v.specularColorMap.channel),specularIntensityMapUv:ze&&p(v.specularIntensityMap.channel),transmissionMapUv:J&&p(v.transmissionMap.channel),thicknessMapUv:Le&&p(v.thicknessMap.channel),alphaMapUv:Ye&&p(v.alphaMap.channel),vertexTangents:!!N.attributes.tangent&&(ye||ue),vertexNormals:!!N.attributes.normal,vertexColors:v.vertexColors,vertexAlphas:v.vertexColors===!0&&!!N.attributes.color&&N.attributes.color.itemSize===4,pointsUvs:A.isPoints===!0&&!!N.attributes.uv&&(ae||Ye),fog:!!P,useFog:v.fog===!0,fogExp2:!!P&&P.isFogExp2,flatShading:v.wireframe===!1&&(v.flatShading===!0||N.attributes.normal===void 0&&ye===!1&&(v.isMeshLambertMaterial||v.isMeshPhongMaterial||v.isMeshStandardMaterial||v.isMeshPhysicalMaterial)),sizeAttenuation:v.sizeAttenuation===!0,logarithmicDepthBuffer:d,reversedDepthBuffer:V,skinning:A.isSkinnedMesh===!0,hasPositionAttribute:N.attributes.position!==void 0,morphTargets:N.morphAttributes.position!==void 0,morphNormals:N.morphAttributes.normal!==void 0,morphColors:N.morphAttributes.color!==void 0,morphTargetsCount:de,morphTextureStride:xe,numSunLights:y.sun.length,numDirLights:y.directional.length,numPointLights:y.point.length,numSpotLights:y.spot.length,numSpotLightMaps:y.spotLightMap.length,numRectAreaLights:y.rectArea.length,numHemiLights:y.hemi.length,numSunLightShadows:y.sunShadowMap.length,numDirLightShadows:y.directionalShadowMap.length,numPointLightShadows:y.pointShadowMap.length,numSpotLightShadows:y.spotShadowMap.length,numSpotLightShadowsWithMaps:y.numSpotLightShadowsWithMaps,numLightProbeGrids:U.filter(nt=>nt.texture!==null).length,numClippingPlanes:s.numPlanes,numClipIntersection:s.numIntersection,dithering:v.dithering,shadowMapEnabled:n.shadowMap.enabled&&C.length>0,shadowMapType:n.shadowMap.type,toneMapping:qe,decodeVideoTexture:ae&&v.map.isVideoTexture===!0&&Ot.getTransfer(v.map.colorSpace)===Jt,decodeVideoTextureEmissive:X&&v.emissiveMap.isVideoTexture===!0&&Ot.getTransfer(v.emissiveMap.colorSpace)===Jt,premultipliedAlpha:v.premultipliedAlpha,doubleSided:v.side===di,flipSided:v.side===ai,useDepthPacking:v.depthPacking>=0,depthPacking:v.depthPacking||0,index0AttributeName:v.index0AttributeName,extensionClipCullDistance:rt&&v.extensions.clipCullDistance===!0&&t.has("WEBGL_clip_cull_distance"),extensionMultiDraw:(rt&&v.extensions.multiDraw===!0||Q)&&t.has("WEBGL_multi_draw"),rendererExtensionParallelShaderCompile:t.has("KHR_parallel_shader_compile"),customProgramCacheKey:v.customProgramCacheKey()};return mt.vertexUv1s=l.has(1),mt.vertexUv2s=l.has(2),mt.vertexUv3s=l.has(3),l.clear(),mt}function x(v){const y=[];if(v.shaderID?y.push(v.shaderID):(y.push(v.customVertexShaderID),y.push(v.customFragmentShaderID)),v.defines!==void 0)for(const C in v.defines)y.push(C),y.push(v.defines[C]);return v.isRawShaderMaterial===!1&&(m(y,v),_(y,v)),y.push(v.customProgramCacheKey),y.join()}function m(v,y){v.push(y.precision),v.push(y.outputColorSpace),v.push(y.envMapMode),v.push(y.envMapPMREM),v.push(y.envMapMaxLod),v.push(y.envMapSize),v.push(y.mapUv),v.push(y.alphaMapUv),v.push(y.lightMapUv),v.push(y.aoMapUv),v.push(y.bumpMapUv),v.push(y.normalMapUv),v.push(y.displacementMapUv),v.push(y.emissiveMapUv),v.push(y.metalnessMapUv),v.push(y.roughnessMapUv),v.push(y.anisotropyMapUv),v.push(y.clearcoatMapUv),v.push(y.clearcoatNormalMapUv),v.push(y.clearcoatRoughnessMapUv),v.push(y.diffuseRoughnessMapUv),v.push(y.iridescenceMapUv),v.push(y.iridescenceThicknessMapUv),v.push(y.sheenColorMapUv),v.push(y.sheenRoughnessMapUv),v.push(y.specularMapUv),v.push(y.specularColorMapUv),v.push(y.specularIntensityMapUv),v.push(y.transmissionMapUv),v.push(y.thicknessMapUv),v.push(y.combine),v.push(y.fogExp2),v.push(y.sizeAttenuation),v.push(y.morphTargetsCount),v.push(y.numSunLights),v.push(y.numDirLights),v.push(y.numPointLights),v.push(y.numSpotLights),v.push(y.numSpotLightMaps),v.push(y.numHemiLights),v.push(y.numRectAreaLights),v.push(y.numSunLightShadows),v.push(y.numDirLightShadows),v.push(y.numPointLightShadows),v.push(y.numSpotLightShadows),v.push(y.numSpotLightShadowsWithMaps),v.push(y.numLightProbeGrids),v.push(y.shadowMapType),v.push(y.toneMapping),v.push(y.numClippingPlanes),v.push(y.numClipIntersection),v.push(y.depthPacking)}function _(v,y){a.disableAll(),y.instancing&&a.enable(0),y.instancingColor&&a.enable(1),y.instancingMorph&&a.enable(2),y.matcap&&a.enable(3),y.envMap&&a.enable(4),y.normalMapObjectSpace&&a.enable(5),y.normalMapTangentSpace&&a.enable(6),y.clearcoat&&a.enable(7),y.iridescence&&a.enable(8),y.alphaTest&&a.enable(9),y.vertexColors&&a.enable(10),y.vertexAlphas&&a.enable(11),y.vertexUv1s&&a.enable(12),y.vertexUv2s&&a.enable(13),y.vertexUv3s&&a.enable(14),y.vertexTangents&&a.enable(15),y.anisotropy&&a.enable(16),y.alphaHash&&a.enable(17),y.batching&&a.enable(18),y.dispersion&&a.enable(19),y.retroreflection&&a.enable(24),y.diffuseRoughness&&a.enable(25),y.batchingColor&&a.enable(20),y.gradientMap&&a.enable(21),y.packedNormalMap&&a.enable(22),y.vertexNormals&&a.enable(23),v.push(a.mask),a.disableAll(),y.fog&&a.enable(0),y.useFog&&a.enable(1),y.flatShading&&a.enable(2),y.logarithmicDepthBuffer&&a.enable(3),y.reversedDepthBuffer&&a.enable(4),y.skinning&&a.enable(5),y.morphTargets&&a.enable(6),y.morphNormals&&a.enable(7),y.morphColors&&a.enable(8),y.premultipliedAlpha&&a.enable(9),y.shadowMapEnabled&&a.enable(10),y.doubleSided&&a.enable(11),y.flipSided&&a.enable(12),y.useDepthPacking&&a.enable(13),y.dithering&&a.enable(14),y.transmission&&a.enable(15),y.sheen&&a.enable(16),y.opaque&&a.enable(17),y.pointsUvs&&a.enable(18),y.decodeVideoTexture&&a.enable(19),y.decodeVideoTextureEmissive&&a.enable(20),y.alphaToCoverage&&a.enable(21),y.numLightProbeGrids>0&&a.enable(22),y.hasPositionAttribute&&a.enable(23),v.push(a.mask)}function M(v){const y=h[v.type];let C;if(y){const w=ar[y];C=CS.clone(w.uniforms)}else C=v.uniforms;return C}function T(v,y){let C=f.get(y);return C!==void 0?++C.usedTimes:(C=new aT(n,y,v,r),u.push(C),f.set(y,C)),C}function S(v){if(--v.usedTimes===0){const y=u.indexOf(v);u[y]=u[u.length-1],u.pop(),f.delete(v.cacheKey),v.destroy()}}function R(v){o.remove(v)}function E(){o.dispose()}return{getParameters:g,getProgramCacheKey:x,getUniforms:M,acquireProgram:T,releaseProgram:S,releaseShaderCache:R,programs:u,dispose:E}}function dT(){let n=new WeakMap;function e(a){return n.has(a)}function t(a){let o=n.get(a);return o===void 0&&(o={},n.set(a,o)),o}function i(a){n.delete(a)}function r(a,o,l){n.get(a)[o]=l}function s(){n=new WeakMap}return{has:e,get:t,remove:i,update:r,dispose:s}}function hT(n,e){return n.groupOrder!==e.groupOrder?n.groupOrder-e.groupOrder:n.renderOrder!==e.renderOrder?n.renderOrder-e.renderOrder:n.material.id!==e.material.id?n.material.id-e.material.id:n.materialVariant!==e.materialVariant?n.materialVariant-e.materialVariant:n.z!==e.z?n.z-e.z:n.id-e.id}function Fp(n,e){return n.groupOrder!==e.groupOrder?n.groupOrder-e.groupOrder:n.renderOrder!==e.renderOrder?n.renderOrder-e.renderOrder:n.z!==e.z?e.z-n.z:n.id-e.id}function zp(){const n=[];let e=0;const t=[],i=[],r=[];function s(){e=0,t.length=0,i.length=0,r.length=0}function a(h){let p=0;return h.isInstancedMesh&&(p+=2),h.isSkinnedMesh&&(p+=1),p}function o(h,p,g,x,m,_){let M=n[e];return M===void 0?(M={id:h.id,object:h,geometry:p,material:g,materialVariant:a(h),groupOrder:x,renderOrder:h.renderOrder,z:m,group:_},n[e]=M):(M.id=h.id,M.object=h,M.geometry=p,M.material=g,M.materialVariant=a(h),M.groupOrder=x,M.renderOrder=h.renderOrder,M.z=m,M.group=_),e++,M}function l(h,p,g,x,m,_,M){M.reversedDepth===!0&&(m=-m);const T=o(h,p,g,x,m,_);g.transmission>0?i.push(T):g.transparent===!0?r.push(T):t.push(T)}function u(h,p,g,x,m,_){const M=o(h,p,g,x,m,_);g.transmission>0?i.unshift(M):g.transparent===!0?r.unshift(M):t.unshift(M)}function f(h,p){t.length>1&&t.sort(h||hT),i.length>1&&i.sort(p||Fp),r.length>1&&r.sort(p||Fp)}function d(){for(let h=e,p=n.length;h<p;h++){const g=n[h];if(g.id===null)break;g.id=null,g.object=null,g.geometry=null,g.material=null,g.group=null}}return{opaque:t,transmissive:i,transparent:r,init:s,push:l,unshift:u,finish:d,sort:f}}function pT(){let n=new WeakMap;function e(i,r){const s=n.get(i);let a;return s===void 0?(a=new zp,n.set(i,[a])):r>=s.length?(a=new zp,s.push(a)):a=s[r],a}function t(){n=new WeakMap}return{get:e,dispose:t}}function mT(){const n={};return{get:function(e){if(n[e.id]!==void 0)return n[e.id];let t;switch(e.type){case"SunLight":case"DirectionalLight":t={direction:new he,color:new Pt};break;case"SpotLight":t={position:new he,direction:new he,color:new Pt,distance:0,coneCos:0,penumbraCos:0,decay:0};break;case"PointLight":t={position:new he,color:new Pt,distance:0,decay:0};break;case"HemisphereLight":t={direction:new he,skyColor:new Pt,groundColor:new Pt};break;case"RectAreaLight":t={color:new Pt,position:new he,halfWidth:new he,halfHeight:new he};break}return n[e.id]=t,t}}}function vT(){const n={};return{get:function(e){if(n[e.id]!==void 0)return n[e.id];let t;switch(e.type){case"SunLight":case"DirectionalLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Ze};break;case"SpotLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Ze};break;case"PointLight":t={shadowIntensity:1,shadowBias:0,shadowNormalBias:0,shadowRadius:1,shadowMapSize:new Ze,shadowCameraNear:1,shadowCameraFar:1e3};break}return n[e.id]=t,t}}}let gT=0;function _T(n,e){return(e.castShadow?2:0)-(n.castShadow?2:0)+(e.map?1:0)-(n.map?1:0)}function xT(n){const e=new mT,t=vT(),i={version:0,hash:{sunLength:-1,directionalLength:-1,pointLength:-1,spotLength:-1,rectAreaLength:-1,hemiLength:-1,numSunShadows:-1,numDirectionalShadows:-1,numPointShadows:-1,numSpotShadows:-1,numSpotMaps:-1},ambient:[0,0,0],sun:[],sunShadow:[],sunShadowMap:[],sunShadowMatrix:[],sunShadowCascade:[],directional:[],directionalShadow:[],directionalShadowMap:[],directionalShadowMatrix:[],spot:[],spotLightMap:[],spotShadow:[],spotShadowMap:[],spotLightMatrix:[],rectArea:[],rectAreaLTC1:null,rectAreaLTC2:null,point:[],pointShadow:[],pointShadowMap:[],pointShadowMatrix:[],hemi:[],numSpotLightShadowsWithMaps:0},r=new he,s=new Yt,a=new Yt;function o(u){let f=0,d=0,h=0,p=0,g=0,x=0,m=0,_=0,M=0,T=0,S=0,R=0,E=0,v=0,y=0,C=0;u.sort(_T);for(let A=0,U=u.length;A<U;A++){const P=u[A],N=P.color,k=P.intensity,W=P.distance;let B=null;if(P.shadow&&P.shadow.map&&(P.shadow.map.texture.format===Qs?B=P.shadow.map.texture:B=P.shadow.map.depthTexture||P.shadow.map.texture),P.isAmbientLight)f+=N.r*k,d+=N.g*k,h+=N.b*k;else if(P.isSunLight){const ne=e.get(P);if(ne.color.copy(P.color).multiplyScalar(P.intensity),P.castShadow){const K=P.shadow,j=t.get(P);j.shadowIntensity=K.intensity,j.shadowBias=K.bias,j.shadowNormalBias=K.normalBias,j.shadowRadius=K.radius,j.shadowMapSize.copy(K.mapSize).multiply(K.getFrameExtents()),i.sunShadow[g]=j,i.sunShadowMap[g]=B;const de=K.getViewportCount();for(let xe=0;xe<de;xe++)i.sunShadowMatrix[x+xe]=K.getMatrix(xe),i.sunShadowCascade[x+xe]=K._cascadeData[xe];x+=de,g++}i.sun[p]=ne,p++}else if(P.isDirectionalLight){const ne=e.get(P);if(ne.color.copy(P.color).multiplyScalar(P.intensity),P.castShadow){const K=P.shadow,j=t.get(P);j.shadowIntensity=K.intensity,j.shadowBias=K.bias,j.shadowNormalBias=K.normalBias,j.shadowRadius=K.radius,j.shadowMapSize=K.mapSize,i.directionalShadow[m]=j,i.directionalShadowMap[m]=B,i.directionalShadowMatrix[m]=P.shadow.matrix,R++}i.directional[m]=ne,m++}else if(P.isSpotLight){const ne=e.get(P);ne.position.setFromMatrixPosition(P.matrixWorld),ne.color.copy(N).multiplyScalar(k),ne.distance=W,ne.coneCos=Math.cos(P.angle),ne.penumbraCos=Math.cos(P.angle*(1-P.penumbra)),ne.decay=P.decay,i.spot[M]=ne;const K=P.shadow;if(P.map&&(i.spotLightMap[y]=P.map,y++,K.updateMatrices(P),P.castShadow&&C++),i.spotLightMatrix[M]=K.matrix,P.castShadow){const j=t.get(P);j.shadowIntensity=K.intensity,j.shadowBias=K.bias,j.shadowNormalBias=K.normalBias,j.shadowRadius=K.radius,j.shadowMapSize=K.mapSize,i.spotShadow[M]=j,i.spotShadowMap[M]=B,v++}M++}else if(P.isRectAreaLight){const ne=e.get(P);ne.color.copy(N).multiplyScalar(k),ne.halfWidth.set(P.width*.5,0,0),ne.halfHeight.set(0,P.height*.5,0),i.rectArea[T]=ne,T++}else if(P.isPointLight){const ne=e.get(P);if(ne.color.copy(P.color).multiplyScalar(P.intensity),ne.distance=P.distance,ne.decay=P.decay,P.castShadow){const K=P.shadow,j=t.get(P);j.shadowIntensity=K.intensity,j.shadowBias=K.bias,j.shadowNormalBias=K.normalBias,j.shadowRadius=K.radius,j.shadowMapSize=K.mapSize,j.shadowCameraNear=K.camera.near,j.shadowCameraFar=K.camera.far,i.pointShadow[_]=j,i.pointShadowMap[_]=B,i.pointShadowMatrix[_]=P.shadow.matrix,E++}i.point[_]=ne,_++}else if(P.isHemisphereLight){const ne=e.get(P);ne.skyColor.copy(P.color).multiplyScalar(k),ne.groundColor.copy(P.groundColor).multiplyScalar(k),i.hemi[S]=ne,S++}}T>0&&(n.has("OES_texture_float_linear")===!0?(i.rectAreaLTC1=it.LTC_FLOAT_1,i.rectAreaLTC2=it.LTC_FLOAT_2):(i.rectAreaLTC1=it.LTC_HALF_1,i.rectAreaLTC2=it.LTC_HALF_2)),i.ambient[0]=f,i.ambient[1]=d,i.ambient[2]=h;const w=i.hash;(w.sunLength!==p||w.directionalLength!==m||w.pointLength!==_||w.spotLength!==M||w.rectAreaLength!==T||w.hemiLength!==S||w.numSunShadows!==g||w.numDirectionalShadows!==R||w.numPointShadows!==E||w.numSpotShadows!==v||w.numSpotMaps!==y)&&(i.sun.length=p,i.directional.length=m,i.spot.length=M,i.rectArea.length=T,i.point.length=_,i.hemi.length=S,i.sunShadow.length=g,i.sunShadowMap.length=g,i.sunShadowMatrix.length=x,i.sunShadowCascade.length=x,i.directionalShadow.length=R,i.directionalShadowMap.length=R,i.directionalShadowMatrix.length=R,i.pointShadow.length=E,i.pointShadowMap.length=E,i.pointShadowMatrix.length=E,i.spotShadow.length=v,i.spotShadowMap.length=v,i.spotLightMatrix.length=v+y-C,i.spotLightMap.length=y,i.numSpotLightShadowsWithMaps=C,w.sunLength=p,w.directionalLength=m,w.pointLength=_,w.spotLength=M,w.rectAreaLength=T,w.hemiLength=S,w.numSunShadows=g,w.numDirectionalShadows=R,w.numPointShadows=E,w.numSpotShadows=v,w.numSpotMaps=y,i.version=gT++)}function l(u,f){let d=0,h=0,p=0,g=0,x=0,m=0;const _=f.matrixWorldInverse;for(let M=0,T=u.length;M<T;M++){const S=u[M];if(S.isSunLight){const R=i.sun[d];R.direction.setFromMatrixPosition(S.matrixWorld),R.direction.transformDirection(_),d++}else if(S.isDirectionalLight){const R=i.directional[h];R.direction.setFromMatrixPosition(S.matrixWorld),r.setFromMatrixPosition(S.target.matrixWorld),R.direction.sub(r),R.direction.transformDirection(_),h++}else if(S.isSpotLight){const R=i.spot[g];R.position.setFromMatrixPosition(S.matrixWorld),R.position.applyMatrix4(_),R.direction.setFromMatrixPosition(S.matrixWorld),r.setFromMatrixPosition(S.target.matrixWorld),R.direction.sub(r),R.direction.transformDirection(_),g++}else if(S.isRectAreaLight){const R=i.rectArea[x];R.position.setFromMatrixPosition(S.matrixWorld),R.position.applyMatrix4(_),a.identity(),s.copy(S.matrixWorld),s.premultiply(_),a.extractRotation(s),R.halfWidth.set(S.width*.5,0,0),R.halfHeight.set(0,S.height*.5,0),R.halfWidth.applyMatrix4(a),R.halfHeight.applyMatrix4(a),x++}else if(S.isPointLight){const R=i.point[p];R.position.setFromMatrixPosition(S.matrixWorld),R.position.applyMatrix4(_),p++}else if(S.isHemisphereLight){const R=i.hemi[m];R.direction.setFromMatrixPosition(S.matrixWorld),R.direction.transformDirection(_),m++}}}return{setup:o,setupView:l,state:i}}function Bp(n){const e=new xT(n),t=[],i=[],r=[];function s(d){f.camera=d,t.length=0,i.length=0,r.length=0}function a(d){d.isLightProbeGrid?r.push(d):t.push(d)}function o(d){i.push(d)}function l(){e.setup(t),r.sort((d,h)=>d.priority-h.priority||d.id-h.id)}function u(d){e.setupView(t,d)}const f={lightsArray:t,shadowsArray:i,lightProbeGridArray:r,camera:null,lights:e,transmissionRenderTarget:{},textureUnits:0};return{init:s,state:f,setupLights:l,setupLightsView:u,pushLight:a,pushShadow:o}}function yT(n){let e=new WeakMap;function t(r,s=0){const a=e.get(r);let o;return a===void 0?(o=new Bp(n),e.set(r,[o])):s>=a.length?(o=new Bp(n),a.push(o)):o=a[s],o}function i(){e=new WeakMap}return{get:t,dispose:i}}const MT=`void main() {
	gl_Position = vec4( position, 1.0 );
}`,ST=`uniform sampler2D shadow_pass;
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
}`,bT=[new he(1,0,0),new he(-1,0,0),new he(0,1,0),new he(0,-1,0),new he(0,0,1),new he(0,0,-1)],wT=[new he(0,-1,0),new he(0,-1,0),new he(0,0,1),new he(0,0,-1),new he(0,-1,0),new he(0,-1,0)],Gp=new Yt,po=new he,Nu=new he;function ET(n,e,t){let i=new Ho;const r=new Ze,s=new Ze,a=new cn,o=new DS,l=new US,u={},f=t.maxTextureSize,d={[Zs]:ai,[ai]:Zs,[di]:di},h=new Zi({defines:{VSM_SAMPLES:8},uniforms:{shadow_pass:{value:null},resolution:{value:new Ze},radius:{value:4}},vertexShader:MT,fragmentShader:ST}),p=h.clone();p.defines.HORIZONTAL_PASS=1;const g=new Zn;g.setAttribute("position",new mr(new Float32Array([-1,-1,.5,3,-1,.5,-1,3,.5]),3));const x=new In(g,h),m=this;this.enabled=!1,this.autoUpdate=!0,this.needsUpdate=!1,this.type=Yl;let _=this.type;this.render=function(E,v,y){if(m.enabled===!1||m.autoUpdate===!1&&m.needsUpdate===!1||E.length===0)return;this.type===Xy&&(wt("WebGLShadowMap: PCFSoftShadowMap has been removed. Using PCFShadowMap instead."),this.type=Yl);const C=n.getRenderTarget(),w=n.getActiveCubeFace(),A=n.getActiveMipmapLevel(),U=n.state;U.setBlending(Ra),U.buffers.depth.getReversed()===!0?U.buffers.color.setClear(0,0,0,0):U.buffers.color.setClear(1,1,1,1),U.buffers.depth.setTest(!0),U.setScissorTest(!1);const P=_!==this.type;P&&v.traverse(function(N){N.material&&(Array.isArray(N.material)?N.material.forEach(k=>k.needsUpdate=!0):N.material.needsUpdate=!0)});for(let N=0,k=E.length;N<k;N++){const W=E[N],B=W.shadow;if(B===void 0){wt("WebGLShadowMap:",W,"has no shadow.");continue}if(B.autoUpdate===!1&&B.needsUpdate===!1)continue;r.copy(B.mapSize);const ne=B.getFrameExtents();r.multiply(ne),s.copy(B.mapSize),(r.x>f||r.y>f)&&(r.x>f&&(s.x=Math.floor(f/ne.x),r.x=s.x*ne.x,B.mapSize.x=s.x),r.y>f&&(s.y=Math.floor(f/ne.y),r.y=s.y*ne.y,B.mapSize.y=s.y));const K=n.state.buffers.depth.getReversed();if(B.camera._reversedDepth=K,B.map===null||P===!0){if(B.map!==null&&(B.map.depthTexture!==null&&(B.map.depthTexture.dispose(),B.map.depthTexture=null),B.map.dispose()),this.type===xo){if(W.isPointLight){wt("WebGLShadowMap: VSM shadow maps are not supported for PointLights. Use PCF or BasicShadowMap instead.");continue}B.map=new pr(r.x,r.y,{format:Qs,type:yr,minFilter:hi,magFilter:hi,generateMipmaps:!1}),B.map.texture.name=W.name+".shadowMap",B.map.depthTexture=new Ga(r.x,r.y,Li),B.map.depthTexture.name=W.name+".shadowMapDepth",B.map.depthTexture.format=Yr,B.map.depthTexture.compareFunction=null,B.map.depthTexture.minFilter=hn,B.map.depthTexture.magFilter=hn}else W.isPointLight?(B.map=new Yd(r.x),B.map.depthTexture=new c0(r.x,xr)):(B.map=new pr(r.x,r.y),B.map.depthTexture=new Ga(r.x,r.y,xr)),B.map.depthTexture.name=W.name+".shadowMap",B.map.depthTexture.format=Yr,this.type===Yl?(B.map.depthTexture.compareFunction=K?Wv:Vv,B.map.depthTexture.minFilter=hi,B.map.depthTexture.magFilter=hi):(B.map.depthTexture.compareFunction=null,B.map.depthTexture.minFilter=hn,B.map.depthTexture.magFilter=hn);B.camera.updateProjectionMatrix()}B.map.isWebGLCubeRenderTarget!==!0&&(B.map.width!==r.x||B.map.height!==r.y)&&B.map.setSize(r.x,r.y);const j=B.map.isWebGLCubeRenderTarget?6:B.getViewportCount();W.isPointLight!==!0&&B.updateMatrices(W,y);const de=(B.camera.layers.mask&4294967294)!==0?B.camera.layers:y.layers;for(let xe=0;xe<j;xe++){const pe=B.getCamera(xe);if(W.isPointLight){const ee=B.camera,ve=B.matrix,Me=W.distance||ee.far;Me!==ee.far&&(ee.far=Me,ee.updateProjectionMatrix()),po.setFromMatrixPosition(W.matrixWorld),ee.position.copy(po),Nu.copy(ee.position),Nu.add(bT[xe]),ee.up.copy(wT[xe]),ee.lookAt(Nu),ee.updateMatrixWorld(),ve.makeTranslation(-po.x,-po.y,-po.z),Gp.multiplyMatrices(ee.projectionMatrix,ee.matrixWorldInverse),B._frustum.setFromProjectionMatrix(Gp,ee.coordinateSystem,ee.reversedDepth)}if(B.map.isWebGLCubeRenderTarget)n.setRenderTarget(B.map,xe),n.clear();else{xe===0&&(n.setRenderTarget(B.map),n.clear());const ee=B.getViewport(xe);a.set(s.x*ee.x,s.y*ee.y,s.x*ee.z,s.y*ee.w),U.viewport(a)}i=B.getFrustum(xe),S(v,y,pe,W,de,this.type)}B.isPointLightShadow!==!0&&this.type===xo&&M(B,y),B.needsUpdate=!1}_=this.type,m.needsUpdate=!1,n.setRenderTarget(C,w,A)};function M(E,v){const y=e.update(x);h.defines.VSM_SAMPLES!==E.blurSamples&&(h.defines.VSM_SAMPLES=E.blurSamples,p.defines.VSM_SAMPLES=E.blurSamples,h.needsUpdate=!0,p.needsUpdate=!0),E.mapPass===null?E.mapPass=new pr(r.x,r.y,{format:Qs,type:yr}):(E.mapPass.width!==E.map.width||E.mapPass.height!==E.map.height)&&E.mapPass.setSize(E.map.width,E.map.height),h.uniforms.shadow_pass.value=E.map.depthTexture,h.uniforms.resolution.value.set(E.map.width,E.map.height),h.uniforms.radius.value=E.radius,n.setRenderTarget(E.mapPass),n.clear(),n.renderBufferDirect(v,null,y,h,x,null),p.uniforms.shadow_pass.value=E.mapPass.texture,p.uniforms.resolution.value.set(E.map.width,E.map.height),p.uniforms.radius.value=E.radius,n.setRenderTarget(E.map),n.clear(),n.renderBufferDirect(v,null,y,p,x,null)}function T(E,v,y,C){let w=null;const A=y.isPointLight===!0?E.customDistanceMaterial:E.customDepthMaterial;if(A!==void 0)w=A;else if(w=y.isPointLight===!0?l:o,n.localClippingEnabled&&v.clipShadows===!0&&Array.isArray(v.clippingPlanes)&&v.clippingPlanes.length!==0||v.displacementMap&&v.displacementScale!==0||v.alphaMap&&v.alphaTest>0||v.map&&v.alphaTest>0||v.alphaToCoverage===!0){const U=w.uuid,P=v.uuid;let N=u[U];N===void 0&&(N={},u[U]=N);let k=N[P];k===void 0&&(k=w.clone(),N[P]=k,v.addEventListener("dispose",R)),w=k}if(w.visible=v.visible,w.wireframe=v.wireframe,C===xo?w.side=v.shadowSide!==null?v.shadowSide:v.side:w.side=v.shadowSide!==null?v.shadowSide:d[v.side],w.alphaMap=v.alphaMap,w.alphaTest=v.alphaToCoverage===!0?.5:v.alphaTest,w.map=v.map,w.clipShadows=v.clipShadows,w.clippingPlanes=v.clippingPlanes,w.clipIntersection=v.clipIntersection,w.displacementMap=v.displacementMap,w.displacementScale=v.displacementScale,w.displacementBias=v.displacementBias,w.wireframeLinewidth=v.wireframeLinewidth,w.linewidth=v.linewidth,y.isPointLight===!0&&w.isMeshDistanceMaterial===!0){const U=n.properties.get(w);U.light=y}return w}function S(E,v,y,C,w,A){if(E.visible===!1)return;if(E.layers.test(w)&&(E.isMesh||E.isLine||E.isPoints)&&(E.castShadow||E.receiveShadow&&A===xo)&&(!E.frustumCulled||E.intersectsFrustum(i))){E.modelViewMatrix.multiplyMatrices(y.matrixWorldInverse,E.matrixWorld);const N=e.update(E),k=E.material;if(Array.isArray(k)){const W=N.groups;for(let B=0,ne=W.length;B<ne;B++){const K=W[B],j=k[K.materialIndex];if(j&&j.visible){const de=T(E,j,C,A);E.onBeforeShadow(n,E,v,y,N,de,K),n.renderBufferDirect(y,null,N,de,E,K),E.onAfterShadow(n,E,v,y,N,de,K)}}}else if(k.visible){const W=T(E,k,C,A);E.onBeforeShadow(n,E,v,y,N,W,null),n.renderBufferDirect(y,null,N,W,E,null),E.onAfterShadow(n,E,v,y,N,W,null)}}const P=E.children;for(let N=0,k=P.length;N<k;N++)S(P[N],v,y,C,w,A)}function R(E){E.target.removeEventListener("dispose",R);for(const y in u){const C=u[y],w=E.target.uuid;w in C&&(C[w].dispose(),delete C[w])}}}function TT(n,e){function t(){let J=!1;const Le=new cn;let Xe=null;const Ye=new cn(0,0,0,0);return{setMask:function(Oe){Xe!==Oe&&!J&&(n.colorMask(Oe,Oe,Oe,Oe),Xe=Oe)},setLocked:function(Oe){J=Oe},setClear:function(Oe,We,rt,qe,Tt){Tt===!0&&(Oe*=qe,We*=qe,rt*=qe),Le.set(Oe,We,rt,qe),Ye.equals(Le)===!1&&(n.clearColor(Oe,We,rt,qe),Ye.copy(Le))},reset:function(){J=!1,Xe=null,Ye.set(-1,0,0,0)}}}function i(){let J=!1,Le=!1,Xe=null,Ye=null,Oe=null;return{setReversed:function(We){if(Le!==We){const rt=e.get("EXT_clip_control");We?rt.clipControlEXT(rt.LOWER_LEFT_EXT,rt.ZERO_TO_ONE_EXT):rt.clipControlEXT(rt.LOWER_LEFT_EXT,rt.NEGATIVE_ONE_TO_ONE_EXT),Le=We;const qe=Oe;Oe=null,this.setClear(qe)}},getReversed:function(){return Le},setTest:function(We){We?V(n.DEPTH_TEST):se(n.DEPTH_TEST)},setMask:function(We){Xe!==We&&!J&&(n.depthMask(We),Xe=We)},setFunc:function(We){if(Le&&(We=MM[We]),Ye!==We){switch(We){case af:n.depthFunc(n.NEVER);break;case of:n.depthFunc(n.ALWAYS);break;case lf:n.depthFunc(n.LESS);break;case zo:n.depthFunc(n.LEQUAL);break;case cf:n.depthFunc(n.EQUAL);break;case uf:n.depthFunc(n.GEQUAL);break;case ff:n.depthFunc(n.GREATER);break;case df:n.depthFunc(n.NOTEQUAL);break;default:n.depthFunc(n.LEQUAL)}Ye=We}},setLocked:function(We){J=We},setClear:function(We){Oe!==We&&(Oe=We,Le&&(We=1-We),n.clearDepth(We))},reset:function(){J=!1,Xe=null,Ye=null,Oe=null,Le=!1}}}function r(){let J=!1,Le=null,Xe=null,Ye=null,Oe=null,We=null,rt=null,qe=null,Tt=null;return{setTest:function(mt){J||(mt?V(n.STENCIL_TEST):se(n.STENCIL_TEST))},setMask:function(mt){Le!==mt&&!J&&(n.stencilMask(mt),Le=mt)},setFunc:function(mt,nt,At){(Xe!==mt||Ye!==nt||Oe!==At)&&(n.stencilFunc(mt,nt,At),Xe=mt,Ye=nt,Oe=At)},setOp:function(mt,nt,At){(We!==mt||rt!==nt||qe!==At)&&(n.stencilOp(mt,nt,At),We=mt,rt=nt,qe=At)},setLocked:function(mt){J=mt},setClear:function(mt){Tt!==mt&&(n.clearStencil(mt),Tt=mt)},reset:function(){J=!1,Le=null,Xe=null,Ye=null,Oe=null,We=null,rt=null,qe=null,Tt=null}}}const s=new t,a=new i,o=new r;let l={};const u=new WeakMap;let f={},d={},h={},p=new WeakMap,g=[],x=null,m=!1,_=null,M=null,T=null,S=null,R=null,E=null,v=null,y=new Pt(0,0,0),C=0,w=!1,A=null,U=null,P=null,N=null,k=null;const W=n.getParameter(n.MAX_COMBINED_TEXTURE_IMAGE_UNITS);let B=!1,ne=0;const K=n.getParameter(n.VERSION);K.indexOf("WebGL")!==-1?(ne=parseFloat(/^WebGL (\d)/.exec(K)[1]),B=ne>=1):K.indexOf("OpenGL ES")!==-1&&(ne=parseFloat(/^OpenGL ES (\d)/.exec(K)[1]),B=ne>=2);let j=null,de={};const xe=n.getParameter(n.SCISSOR_BOX),pe=n.getParameter(n.VIEWPORT),ee=new cn().fromArray(xe),ve=new cn().fromArray(pe);function Me(J,Le,Xe,Ye){const Oe=new Uint8Array(4),We=n.createTexture();n.bindTexture(J,We),n.texParameteri(J,n.TEXTURE_MIN_FILTER,n.NEAREST),n.texParameteri(J,n.TEXTURE_MAG_FILTER,n.NEAREST);for(let rt=0;rt<Xe;rt++)J===n.TEXTURE_3D||J===n.TEXTURE_2D_ARRAY?n.texImage3D(Le,0,n.RGBA,1,1,Ye,0,n.RGBA,n.UNSIGNED_BYTE,Oe):n.texImage2D(Le+rt,0,n.RGBA,1,1,0,n.RGBA,n.UNSIGNED_BYTE,Oe);return We}const re={};re[n.TEXTURE_2D]=Me(n.TEXTURE_2D,n.TEXTURE_2D,1),re[n.TEXTURE_CUBE_MAP]=Me(n.TEXTURE_CUBE_MAP,n.TEXTURE_CUBE_MAP_POSITIVE_X,6),re[n.TEXTURE_2D_ARRAY]=Me(n.TEXTURE_2D_ARRAY,n.TEXTURE_2D_ARRAY,1,1),re[n.TEXTURE_3D]=Me(n.TEXTURE_3D,n.TEXTURE_3D,1,1),s.setClear(0,0,0,1),a.setClear(1),o.setClear(0),V(n.DEPTH_TEST),a.setFunc(zo),ye(!1),H(Ch),V(n.CULL_FACE),ie(Ra);function V(J){f[J]!==!0&&(n.enable(J),f[J]=!0)}function se(J){f[J]!==!1&&(n.disable(J),f[J]=!1)}function Q(J,Le){return J===n.FRAMEBUFFER?h[n.DRAW_FRAMEBUFFER]===Le&&h[n.READ_FRAMEBUFFER]===Le?!1:(n.bindFramebuffer(n.FRAMEBUFFER,Le),h[n.DRAW_FRAMEBUFFER]=Le,h[n.READ_FRAMEBUFFER]=Le,!0):h[J]===Le?!1:(n.bindFramebuffer(J,Le),h[J]=Le,!0)}function ae(J){return J===n.FRAMEBUFFER&&(J=n.DRAW_FRAMEBUFFER),h[J]||null}function Y(J,Le){let Xe=g,Ye=!1;if(J){Xe=p.get(Le),Xe===void 0&&(Xe=[],p.set(Le,Xe));const Oe=J.textures;if(Xe.length!==Oe.length||Xe[0]!==n.COLOR_ATTACHMENT0){for(let We=0,rt=Oe.length;We<rt;We++)Xe[We]=n.COLOR_ATTACHMENT0+We;Xe.length=Oe.length,Ye=!0}}else Xe[0]!==n.BACK&&(Xe[0]=n.BACK,Ye=!0);Ye&&n.drawBuffers(Xe)}function te(J){return x!==J?(n.useProgram(J),x=J,!0):!1}const O={[Os]:n.FUNC_ADD,[qy]:n.FUNC_SUBTRACT,[Yy]:n.FUNC_REVERSE_SUBTRACT};O[Jy]=n.MIN,O[Zy]=n.MAX;const q={[Rv]:n.ZERO,[sf]:n.ONE,[Ky]:n.SRC_COLOR,[Cd]:n.SRC_ALPHA,[nM]:n.SRC_ALPHA_SATURATE,[eM]:n.DST_COLOR,[$y]:n.DST_ALPHA,[Qy]:n.ONE_MINUS_SRC_COLOR,[Cv]:n.ONE_MINUS_SRC_ALPHA,[tM]:n.ONE_MINUS_DST_COLOR,[jy]:n.ONE_MINUS_DST_ALPHA,[iM]:n.CONSTANT_COLOR,[rM]:n.ONE_MINUS_CONSTANT_COLOR,[sM]:n.CONSTANT_ALPHA,[aM]:n.ONE_MINUS_CONSTANT_ALPHA};function ie(J,Le,Xe,Ye,Oe,We,rt,qe,Tt,mt){if(J===Ra){m===!0&&(se(n.BLEND),m=!1);return}if(m===!1&&(V(n.BLEND),m=!0),J!==Av){if(J!==_||mt!==w){if((M!==Os||R!==Os)&&(n.blendEquation(n.FUNC_ADD),M=Os,R=Os),mt)switch(J){case To:n.blendFuncSeparate(n.ONE,n.ONE_MINUS_SRC_ALPHA,n.ONE,n.ONE_MINUS_SRC_ALPHA);break;case Ph:n.blendFunc(n.ONE,n.ONE);break;case Lh:n.blendFuncSeparate(n.ZERO,n.ONE_MINUS_SRC_COLOR,n.ZERO,n.ONE);break;case Nh:n.blendFuncSeparate(n.DST_COLOR,n.ONE_MINUS_SRC_ALPHA,n.ZERO,n.ONE);break;default:zt("WebGLState: Invalid blending: ",J);break}else switch(J){case To:n.blendFuncSeparate(n.SRC_ALPHA,n.ONE_MINUS_SRC_ALPHA,n.ONE,n.ONE_MINUS_SRC_ALPHA);break;case Ph:n.blendFuncSeparate(n.SRC_ALPHA,n.ONE,n.ONE,n.ONE);break;case Lh:zt("WebGLState: SubtractiveBlending requires material.premultipliedAlpha = true");break;case Nh:zt("WebGLState: MultiplyBlending requires material.premultipliedAlpha = true");break;default:zt("WebGLState: Invalid blending: ",J);break}T=null,S=null,E=null,v=null,y.set(0,0,0),C=0,_=J,w=mt}return}Oe=Oe||Le,We=We||Xe,rt=rt||Ye,(Le!==M||Oe!==R)&&(n.blendEquationSeparate(O[Le],O[Oe]),M=Le,R=Oe),(Xe!==T||Ye!==S||We!==E||rt!==v)&&(n.blendFuncSeparate(q[Xe],q[Ye],q[We],q[rt]),T=Xe,S=Ye,E=We,v=rt),(qe.equals(y)===!1||Tt!==C)&&(n.blendColor(qe.r,qe.g,qe.b,Tt),y.copy(qe),C=Tt),_=J,w=!1}function Se(J,Le){J.side===di?se(n.CULL_FACE):V(n.CULL_FACE);let Xe=J.side===ai;Le&&(Xe=!Xe),ye(Xe),J.blending===To&&J.transparent===!1?ie(Ra):ie(J.blending,J.blendEquation,J.blendSrc,J.blendDst,J.blendEquationAlpha,J.blendSrcAlpha,J.blendDstAlpha,J.blendColor,J.blendAlpha,J.premultipliedAlpha),a.setFunc(J.depthFunc),a.setTest(J.depthTest),a.setMask(J.depthWrite),s.setMask(J.colorWrite);const Ye=J.stencilWrite;o.setTest(Ye),Ye&&(o.setMask(J.stencilWriteMask),o.setFunc(J.stencilFunc,J.stencilRef,J.stencilFuncMask),o.setOp(J.stencilFail,J.stencilZFail,J.stencilZPass)),ge(J.polygonOffset,J.polygonOffsetFactor,J.polygonOffsetUnits),J.alphaToCoverage===!0?V(n.SAMPLE_ALPHA_TO_COVERAGE):se(n.SAMPLE_ALPHA_TO_COVERAGE)}function ye(J){A!==J&&(J?n.frontFace(n.CW):n.frontFace(n.CCW),A=J)}function H(J){J!==Vy?(V(n.CULL_FACE),J!==U&&(J===Ch?n.cullFace(n.BACK):J===Wy?n.cullFace(n.FRONT):n.cullFace(n.FRONT_AND_BACK))):se(n.CULL_FACE),U=J}function X(J){J!==P&&(B&&n.lineWidth(J),P=J)}function ge(J,Le,Xe){J?(V(n.POLYGON_OFFSET_FILL),(N!==Le||k!==Xe)&&(N=Le,k=Xe,a.getReversed()&&(Le=-Le,Xe=-Xe),n.polygonOffset(Le,Xe))):se(n.POLYGON_OFFSET_FILL)}function le(J){J?V(n.SCISSOR_TEST):se(n.SCISSOR_TEST)}function ue(J){J===void 0&&(J=n.TEXTURE0+W-1),j!==J&&(n.activeTexture(J),j=J)}function F(J,Le,Xe){Xe===void 0&&(j===null?Xe=n.TEXTURE0+W-1:Xe=j);let Ye=de[Xe];Ye===void 0&&(Ye={type:void 0,texture:void 0},de[Xe]=Ye),(Ye.type!==J||Ye.texture!==Le)&&(j!==Xe&&(n.activeTexture(Xe),j=Xe),n.bindTexture(J,Le||re[J]),Ye.type=J,Ye.texture=Le)}function Ne(){const J=de[j];J!==void 0&&J.type!==void 0&&(n.bindTexture(J.type,null),J.type=void 0,J.texture=void 0)}function Pe(){try{n.compressedTexImage2D(...arguments)}catch(J){zt("WebGLState:",J)}}function Ie(){try{n.compressedTexImage3D(...arguments)}catch(J){zt("WebGLState:",J)}}function be(){try{n.texSubImage2D(...arguments)}catch(J){zt("WebGLState:",J)}}function Qe(){try{n.texSubImage3D(...arguments)}catch(J){zt("WebGLState:",J)}}function Je(){try{n.compressedTexSubImage2D(...arguments)}catch(J){zt("WebGLState:",J)}}function $e(){try{n.compressedTexSubImage3D(...arguments)}catch(J){zt("WebGLState:",J)}}function I(){try{n.texStorage2D(...arguments)}catch(J){zt("WebGLState:",J)}}function b(){try{n.texStorage3D(...arguments)}catch(J){zt("WebGLState:",J)}}function $(){try{n.texImage2D(...arguments)}catch(J){zt("WebGLState:",J)}}function we(){try{n.texImage3D(...arguments)}catch(J){zt("WebGLState:",J)}}function Re(J){return d[J]!==void 0?d[J]:n.getParameter(J)}function Be(J,Le){d[J]!==Le&&(n.pixelStorei(J,Le),d[J]=Le)}function Ve(J){ee.equals(J)===!1&&(n.scissor(J.x,J.y,J.z,J.w),ee.copy(J))}function De(J){ve.equals(J)===!1&&(n.viewport(J.x,J.y,J.z,J.w),ve.copy(J))}function Ee(J,Le){let Xe=u.get(Le);Xe===void 0&&(Xe=new WeakMap,u.set(Le,Xe));let Ye=Xe.get(J);Ye===void 0&&(Ye=n.getUniformBlockIndex(Le,J.name),n.uniformBlockBinding(Le,Ye,Ye),Xe.set(J,Ye))}function Ge(J,Le,Xe){const Oe=u.get(Le).get(J);l[Oe]!==Xe&&(n.bindBufferBase(n.UNIFORM_BUFFER,Oe,Xe),l[Oe]=Xe)}function ze(){n.disable(n.BLEND),n.disable(n.CULL_FACE),n.disable(n.DEPTH_TEST),n.disable(n.POLYGON_OFFSET_FILL),n.disable(n.SCISSOR_TEST),n.disable(n.STENCIL_TEST),n.disable(n.SAMPLE_ALPHA_TO_COVERAGE),n.blendEquation(n.FUNC_ADD),n.blendFunc(n.ONE,n.ZERO),n.blendFuncSeparate(n.ONE,n.ZERO,n.ONE,n.ZERO),n.blendColor(0,0,0,0),n.colorMask(!0,!0,!0,!0),n.clearColor(0,0,0,0),n.depthMask(!0),n.depthFunc(n.LESS),a.setReversed(!1),n.clearDepth(1),n.stencilMask(4294967295),n.stencilFunc(n.ALWAYS,0,4294967295),n.stencilOp(n.KEEP,n.KEEP,n.KEEP),n.clearStencil(0),n.cullFace(n.BACK),n.frontFace(n.CCW),n.polygonOffset(0,0),n.activeTexture(n.TEXTURE0),n.bindFramebuffer(n.FRAMEBUFFER,null),n.bindFramebuffer(n.DRAW_FRAMEBUFFER,null),n.bindFramebuffer(n.READ_FRAMEBUFFER,null),n.useProgram(null),n.lineWidth(1),n.scissor(0,0,n.canvas.width,n.canvas.height),n.viewport(0,0,n.canvas.width,n.canvas.height),n.pixelStorei(n.PACK_ALIGNMENT,4),n.pixelStorei(n.UNPACK_ALIGNMENT,4),n.pixelStorei(n.UNPACK_FLIP_Y_WEBGL,!1),n.pixelStorei(n.UNPACK_PREMULTIPLY_ALPHA_WEBGL,!1),n.pixelStorei(n.UNPACK_COLORSPACE_CONVERSION_WEBGL,n.BROWSER_DEFAULT_WEBGL),n.pixelStorei(n.PACK_ROW_LENGTH,0),n.pixelStorei(n.PACK_SKIP_PIXELS,0),n.pixelStorei(n.PACK_SKIP_ROWS,0),n.pixelStorei(n.UNPACK_ROW_LENGTH,0),n.pixelStorei(n.UNPACK_IMAGE_HEIGHT,0),n.pixelStorei(n.UNPACK_SKIP_PIXELS,0),n.pixelStorei(n.UNPACK_SKIP_ROWS,0),n.pixelStorei(n.UNPACK_SKIP_IMAGES,0),f={},d={},j=null,de={},h={},l={},p=new WeakMap,g=[],x=null,m=!1,_=null,M=null,T=null,S=null,R=null,E=null,v=null,y=new Pt(0,0,0),C=0,w=!1,A=null,U=null,P=null,N=null,k=null,ee.set(0,0,n.canvas.width,n.canvas.height),ve.set(0,0,n.canvas.width,n.canvas.height),s.reset(),a.reset(),o.reset()}return{buffers:{color:s,depth:a,stencil:o},enable:V,disable:se,bindFramebuffer:Q,getBoundFramebuffer:ae,drawBuffers:Y,useProgram:te,setBlending:ie,setMaterial:Se,setFlipSided:ye,setCullFace:H,setLineWidth:X,setPolygonOffset:ge,setScissorTest:le,activeTexture:ue,bindTexture:F,unbindTexture:Ne,compressedTexImage2D:Pe,compressedTexImage3D:Ie,texImage2D:$,texImage3D:we,pixelStorei:Be,getParameter:Re,updateUBOMapping:Ee,uniformBlockBinding:Ge,texStorage2D:I,texStorage3D:b,texSubImage2D:be,texSubImage3D:Qe,compressedTexSubImage2D:Je,compressedTexSubImage3D:$e,scissor:Ve,viewport:De,reset:ze}}function AT(n,e,t,i,r,s,a){const o=e.has("WEBGL_multisampled_render_to_texture")?e.get("WEBGL_multisampled_render_to_texture"):null,l=typeof navigator>"u"?!1:/OculusBrowser/g.test(navigator.userAgent),u=new Ze,f=new WeakMap,d=new Set;let h;const p=new WeakMap,g=new Set,x=new FinalizationRegistry(I=>g.delete(I));let m=!1;try{m=typeof OffscreenCanvas<"u"&&new OffscreenCanvas(1,1).getContext("2d")!==null}catch{}function _(I,b){return m?new OffscreenCanvas(I,b):xc("canvas")}function M(I,b,$){let we=1;const Re=$e(I);if((Re.width>$||Re.height>$)&&(we=$/Math.max(Re.width,Re.height)),we<1)if(typeof HTMLImageElement<"u"&&I instanceof HTMLImageElement||typeof HTMLCanvasElement<"u"&&I instanceof HTMLCanvasElement||typeof ImageBitmap<"u"&&I instanceof ImageBitmap||typeof VideoFrame<"u"&&I instanceof VideoFrame){const Be=Math.floor(we*Re.width),Ve=Math.floor(we*Re.height);h===void 0&&(h=_(Be,Ve));const De=b?_(Be,Ve):h;return De.width=Be,De.height=Ve,De.getContext("2d").drawImage(I,0,0,Be,Ve),wt("WebGLRenderer: Texture has been resized from ("+Re.width+"x"+Re.height+") to ("+Be+"x"+Ve+")."),De}else return"data"in I&&wt("WebGLRenderer: Image in DataTexture is too big ("+Re.width+"x"+Re.height+")."),I;return I}function T(I){return I.type===Li&&(e.has("OES_texture_float_linear")===!1||e.has("EXT_color_buffer_float")===!1)?!1:I.generateMipmaps}function S(I){n.generateMipmap(I)}function R(I){return I.isWebGLCubeRenderTarget?n.TEXTURE_CUBE_MAP:I.isWebGL3DRenderTarget?n.TEXTURE_3D:I.isWebGLArrayRenderTarget||I.isCompressedArrayTexture?n.TEXTURE_2D_ARRAY:n.TEXTURE_2D}function E(I,b,$,we,Re,Be=!1){if(I!==null){if(n[I]!==void 0)return n[I];wt("WebGLRenderer: Attempt to use non-existing WebGL internal format '"+I+"'")}let Ve;we&&(Ve=e.get("EXT_texture_norm16"),Ve||wt("WebGLRenderer: Unable to use normalized textures without EXT_texture_norm16 extension"));let De=b;if(b===n.RED&&($===n.FLOAT&&(De=n.R32F),$===n.HALF_FLOAT&&(De=n.R16F),$===n.UNSIGNED_BYTE&&(De=n.R8),$===n.UNSIGNED_SHORT&&Ve&&(De=Ve.R16_EXT),$===n.SHORT&&Ve&&(De=Ve.R16_SNORM_EXT)),b===n.RED_INTEGER&&($===n.UNSIGNED_BYTE&&(De=n.R8UI),$===n.UNSIGNED_SHORT&&(De=n.R16UI),$===n.UNSIGNED_INT&&(De=n.R32UI),$===n.BYTE&&(De=n.R8I),$===n.SHORT&&(De=n.R16I),$===n.INT&&(De=n.R32I)),b===n.RG&&($===n.FLOAT&&(De=n.RG32F),$===n.HALF_FLOAT&&(De=n.RG16F),$===n.UNSIGNED_BYTE&&(De=n.RG8),$===n.UNSIGNED_SHORT&&Ve&&(De=Ve.RG16_EXT),$===n.SHORT&&Ve&&(De=Ve.RG16_SNORM_EXT)),b===n.RG_INTEGER&&($===n.UNSIGNED_BYTE&&(De=n.RG8UI),$===n.UNSIGNED_SHORT&&(De=n.RG16UI),$===n.UNSIGNED_INT&&(De=n.RG32UI),$===n.BYTE&&(De=n.RG8I),$===n.SHORT&&(De=n.RG16I),$===n.INT&&(De=n.RG32I)),b===n.RGB_INTEGER&&($===n.UNSIGNED_BYTE&&(De=n.RGB8UI),$===n.UNSIGNED_SHORT&&(De=n.RGB16UI),$===n.UNSIGNED_INT&&(De=n.RGB32UI),$===n.BYTE&&(De=n.RGB8I),$===n.SHORT&&(De=n.RGB16I),$===n.INT&&(De=n.RGB32I)),b===n.RGBA_INTEGER&&($===n.UNSIGNED_BYTE&&(De=n.RGBA8UI),$===n.UNSIGNED_SHORT&&(De=n.RGBA16UI),$===n.UNSIGNED_INT&&(De=n.RGBA32UI),$===n.BYTE&&(De=n.RGBA8I),$===n.SHORT&&(De=n.RGBA16I),$===n.INT&&(De=n.RGBA32I)),b===n.RGB&&($===n.UNSIGNED_SHORT&&Ve&&(De=Ve.RGB16_EXT),$===n.SHORT&&Ve&&(De=Ve.RGB16_SNORM_EXT),$===n.UNSIGNED_INT_5_9_9_9_REV&&(De=n.RGB9_E5),$===n.UNSIGNED_INT_10F_11F_11F_REV&&(De=n.R11F_G11F_B10F)),b===n.RGBA){const Ee=Be?_c:Ot.getTransfer(Re);$===n.FLOAT&&(De=n.RGBA32F),$===n.HALF_FLOAT&&(De=n.RGBA16F),$===n.UNSIGNED_BYTE&&(De=Ee===Jt?n.SRGB8_ALPHA8:n.RGBA8),$===n.UNSIGNED_SHORT&&Ve&&(De=Ve.RGBA16_EXT),$===n.SHORT&&Ve&&(De=Ve.RGBA16_SNORM_EXT),$===n.UNSIGNED_SHORT_4_4_4_4&&(De=n.RGBA4),$===n.UNSIGNED_SHORT_5_5_5_1&&(De=n.RGB5_A1)}return(De===n.R16F||De===n.R32F||De===n.RG16F||De===n.RG32F||De===n.RGBA16F||De===n.RGBA32F)&&e.get("EXT_color_buffer_float"),De}function v(I,b){let $;return I?b===null||b===xr||b===Ba?$=n.DEPTH24_STENCIL8:b===Li?$=n.DEPTH32F_STENCIL8:b===Bo&&($=n.DEPTH24_STENCIL8,wt("DepthTexture: 16 bit depth attachment is not supported with stencil. Using 24-bit attachment.")):b===null||b===xr||b===Ba?$=n.DEPTH_COMPONENT24:b===Li?$=n.DEPTH_COMPONENT32F:b===Bo&&($=n.DEPTH_COMPONENT16),$}function y(I,b){return T(I)===!0||I.isFramebufferTexture&&I.minFilter!==hn&&I.minFilter!==hi?Math.log2(Math.max(b.width,b.height))+1:I.mipmaps.length>0?I.mipmaps.length:I.isCompressedTexture&&Array.isArray(I.image)?b.mipmaps.length:1}function C(I){const b=new WeakRef(I);i.get(I).__ref=b,g.add(b),x.register(I,b,b)}function w(I){const b=i.get(I).__ref;b!==void 0&&(g.delete(b),x.unregister(b))}function A(I){P(I.target)}function U(I){N(I.target)}function P(I){I.removeEventListener("dispose",A),w(I),W(I),I.isVideoTexture&&f.delete(I),I.isHTMLTexture&&d.delete(I)}function N(I){I.removeEventListener("dispose",U),w(I),ne(I)}function k(){for(const I of g){const b=I.deref();b!==void 0&&(b.isRenderTarget===!0?N(b):P(b))}g.clear(),d.clear()}function W(I){const b=i.get(I);if(b.__webglInit===void 0)return;const $=I.source,we=p.get($);if(we){const Re=we[b.__cacheKey];Re.usedTimes--,Re.usedTimes===0&&B(I),Object.keys(we).length===0&&p.delete($)}i.remove(I)}function B(I){const b=i.get(I);n.deleteTexture(b.__webglTexture);const $=I.source,we=p.get($);delete we[b.__cacheKey],a.memory.textures--}function ne(I){const b=i.get(I);b.__depthDisposeCallback&&b.__depthDisposeCallback();const $=I.depthTexture;if($&&$.renderTarget===I&&P($),I.isWebGLCubeRenderTarget)for(let Re=0;Re<6;Re++){if(Array.isArray(b.__webglFramebuffer[Re]))for(let Be=0;Be<b.__webglFramebuffer[Re].length;Be++)n.deleteFramebuffer(b.__webglFramebuffer[Re][Be]);else n.deleteFramebuffer(b.__webglFramebuffer[Re]);b.__webglDepthbuffer&&n.deleteRenderbuffer(b.__webglDepthbuffer[Re])}else{if(Array.isArray(b.__webglFramebuffer))for(let Re=0;Re<b.__webglFramebuffer.length;Re++)n.deleteFramebuffer(b.__webglFramebuffer[Re]);else n.deleteFramebuffer(b.__webglFramebuffer);if(b.__webglDepthbuffer&&n.deleteRenderbuffer(b.__webglDepthbuffer),b.__webglMultisampledFramebuffer&&n.deleteFramebuffer(b.__webglMultisampledFramebuffer),b.__webglColorRenderbuffer)for(let Re=0;Re<b.__webglColorRenderbuffer.length;Re++)b.__webglColorRenderbuffer[Re]&&n.deleteRenderbuffer(b.__webglColorRenderbuffer[Re]);b.__webglDepthRenderbuffer&&n.deleteRenderbuffer(b.__webglDepthRenderbuffer)}const we=I.textures;for(let Re=0,Be=we.length;Re<Be;Re++){const Ve=i.get(we[Re]);Ve.__webglTexture&&(n.deleteTexture(Ve.__webglTexture),a.memory.textures--),i.remove(we[Re])}i.remove(I)}let K=0;function j(){K=0}function de(){return K}function xe(I){K=I}function pe(){const I=K;return I>=r.maxTextures&&wt("WebGLTextures: Trying to use "+(I+1)+" texture units while this GPU supports only "+r.maxTextures),K+=1,I}function ee(I){const b=[];return b.push(I.wrapS),b.push(I.wrapT),b.push(I.wrapR||0),b.push(I.magFilter),b.push(I.minFilter),b.push(I.anisotropy),b.push(I.internalFormat),b.push(I.format),b.push(I.type),b.push(I.generateMipmaps),b.push(I.mipmapsAutoUpdate),b.push(I.premultiplyAlpha),b.push(I.flipY),b.push(I.unpackAlignment),b.push(I.colorSpace),b.join()}function ve(I,b){const $=i.get(I);if(I.isVideoTexture&&Qe(I),I.isRenderTargetTexture===!1&&I.isExternalTexture!==!0&&I.version>0&&$.__version!==I.version){const we=I.image;if(we===null)wt("WebGLRenderer: Texture marked for update but no image data found.");else if(we.complete===!1)wt("WebGLRenderer: Texture marked for update but image is incomplete");else{ie($,I,b);return}}else I.isExternalTexture&&($.__webglTexture=I.sourceTexture?I.sourceTexture:null);t.bindTexture(n.TEXTURE_2D,$.__webglTexture,n.TEXTURE0+b)}function Me(I,b){const $=i.get(I);if(I.isRenderTargetTexture===!1&&I.version>0&&$.__version!==I.version){ie($,I,b);return}else I.isExternalTexture&&($.__webglTexture=I.sourceTexture?I.sourceTexture:null);t.bindTexture(n.TEXTURE_2D_ARRAY,$.__webglTexture,n.TEXTURE0+b)}function re(I,b){const $=i.get(I);if(I.isRenderTargetTexture===!1&&I.version>0&&$.__version!==I.version){ie($,I,b);return}t.bindTexture(n.TEXTURE_3D,$.__webglTexture,n.TEXTURE0+b)}function V(I,b){const $=i.get(I);if(I.version>0&&$.__version!==I.version){Se($,I,b);return}t.bindTexture(n.TEXTURE_CUBE_MAP,$.__webglTexture,n.TEXTURE0+b)}const se={[hf]:n.REPEAT,[Ir]:n.CLAMP_TO_EDGE,[pf]:n.MIRRORED_REPEAT},Q={[hn]:n.NEAREST,[eu]:n.NEAREST_MIPMAP_NEAREST,[Ih]:n.NEAREST_MIPMAP_LINEAR,[hi]:n.LINEAR,[cM]:n.LINEAR_MIPMAP_NEAREST,[za]:n.LINEAR_MIPMAP_LINEAR},ae={[hM]:n.NEVER,[Xv]:n.ALWAYS,[pM]:n.LESS,[Vv]:n.LEQUAL,[mM]:n.EQUAL,[Wv]:n.GEQUAL,[vM]:n.GREATER,[gM]:n.NOTEQUAL};function Y(I,b){let $=b.magFilter,we=b.minFilter;if(b.type===Li&&b.format!==Yr&&b.format!==Lr&&e.has("OES_texture_float_linear")===!1&&(($!==hn||we!==hn&&we!==eu)&&Dr("WebGLRenderer: Unable to use linear filtering with floating point textures. OES_texture_float_linear not supported on this device. Falling back to nearest filtering."),$=hn,we=we!==hn&&we!==hi&&b.mipmaps.length>0?eu:hn),n.texParameteri(I,n.TEXTURE_WRAP_S,se[b.wrapS]),n.texParameteri(I,n.TEXTURE_WRAP_T,se[b.wrapT]),(I===n.TEXTURE_3D||I===n.TEXTURE_2D_ARRAY)&&n.texParameteri(I,n.TEXTURE_WRAP_R,se[b.wrapR]),n.texParameteri(I,n.TEXTURE_MAG_FILTER,Q[$]),n.texParameteri(I,n.TEXTURE_MIN_FILTER,Q[we]),b.compareFunction&&(n.texParameteri(I,n.TEXTURE_COMPARE_MODE,n.COMPARE_REF_TO_TEXTURE),n.texParameteri(I,n.TEXTURE_COMPARE_FUNC,ae[b.compareFunction])),e.has("EXT_texture_filter_anisotropic")===!0){if(b.magFilter===hn||b.minFilter!==Ih&&b.minFilter!==za||b.type===Li&&e.has("OES_texture_float_linear")===!1)return;if(b.anisotropy>1||i.get(b).__currentAnisotropy){const Re=e.get("EXT_texture_filter_anisotropic");n.texParameterf(I,Re.TEXTURE_MAX_ANISOTROPY_EXT,Math.min(b.anisotropy,r.getMaxAnisotropy())),i.get(b).__currentAnisotropy=b.anisotropy}}}function te(I,b){let $=!1;I.__webglInit===void 0&&(I.__webglInit=!0,b.addEventListener("dispose",A),C(b));const we=b.source;let Re=p.get(we);Re===void 0&&(Re={},p.set(we,Re));const Be=ee(b);if(Be!==I.__cacheKey){Re[Be]===void 0&&(Re[Be]={texture:n.createTexture(),usedTimes:0},a.memory.textures++,$=!0),Re[Be].usedTimes++;const Ve=Re[I.__cacheKey];Ve!==void 0&&(Re[I.__cacheKey].usedTimes--,Ve.usedTimes===0&&B(b)),I.__cacheKey=Be,I.__webglTexture=Re[Be].texture}return $}function O(I,b,$){return Math.floor(Math.floor(I/$)/b)}function q(I,b,$,we){const Be=I.updateRanges;if(Be.length===0)t.texSubImage2D(n.TEXTURE_2D,0,0,0,b.width,b.height,$,we,b.data);else{Be.sort((ze,J)=>ze.start-J.start);let Ve=0;for(let ze=1;ze<Be.length;ze++){const J=Be[Ve],Le=Be[ze],Xe=J.start+J.count,Ye=O(Le.start,b.width,4),Oe=O(J.start,b.width,4);Le.start<=Xe+1&&Ye===Oe&&O(Le.start+Le.count-1,b.width,4)===Ye?J.count=Math.max(J.count,Le.start+Le.count-J.start):(++Ve,Be[Ve]=Le)}Be.length=Ve+1;const De=t.getParameter(n.UNPACK_ROW_LENGTH),Ee=t.getParameter(n.UNPACK_SKIP_PIXELS),Ge=t.getParameter(n.UNPACK_SKIP_ROWS);t.pixelStorei(n.UNPACK_ROW_LENGTH,b.width);for(let ze=0,J=Be.length;ze<J;ze++){const Le=Be[ze],Xe=Math.floor(Le.start/4),Ye=Math.ceil(Le.count/4),Oe=Xe%b.width,We=Math.floor(Xe/b.width),rt=Ye,qe=1;t.pixelStorei(n.UNPACK_SKIP_PIXELS,Oe),t.pixelStorei(n.UNPACK_SKIP_ROWS,We),t.texSubImage2D(n.TEXTURE_2D,0,Oe,We,rt,qe,$,we,b.data)}I.clearUpdateRanges(),t.pixelStorei(n.UNPACK_ROW_LENGTH,De),t.pixelStorei(n.UNPACK_SKIP_PIXELS,Ee),t.pixelStorei(n.UNPACK_SKIP_ROWS,Ge)}}function ie(I,b,$){let we=n.TEXTURE_2D;(b.isDataArrayTexture||b.isCompressedArrayTexture)&&(we=n.TEXTURE_2D_ARRAY),b.isData3DTexture&&(we=n.TEXTURE_3D);const Re=te(I,b),Be=b.source;t.bindTexture(we,I.__webglTexture,n.TEXTURE0+$);const Ve=i.get(Be);if(Be.version!==Ve.__version||Re===!0){if(t.activeTexture(n.TEXTURE0+$),(typeof ImageBitmap<"u"&&b.image instanceof ImageBitmap)===!1){const qe=Ot.getPrimaries(Ot.workingColorSpace),Tt=b.colorSpace===cs?null:Ot.getPrimaries(b.colorSpace),mt=b.colorSpace===cs||qe===Tt?n.NONE:n.BROWSER_DEFAULT_WEBGL;t.pixelStorei(n.UNPACK_FLIP_Y_WEBGL,b.flipY),t.pixelStorei(n.UNPACK_PREMULTIPLY_ALPHA_WEBGL,b.premultiplyAlpha),t.pixelStorei(n.UNPACK_COLORSPACE_CONVERSION_WEBGL,mt)}t.pixelStorei(n.UNPACK_ALIGNMENT,b.unpackAlignment);let Ee=M(b.image,!1,r.maxTextureSize);Ee=Je(b,Ee);const Ge=s.convert(b.format,b.colorSpace),ze=s.convert(b.type);let J=E(b.internalFormat,Ge,ze,b.normalized,b.colorSpace,b.isVideoTexture);Y(we,b);let Le;const Xe=b.mipmaps,Ye=b.isVideoTexture!==!0,Oe=Ve.__version===void 0||Re===!0,We=Be.dataReady,rt=y(b,Ee);if(b.isDepthTexture)J=v(b.format===Lr,b.type),Oe&&(Ye?t.texStorage2D(n.TEXTURE_2D,1,J,Ee.width,Ee.height):t.texImage2D(n.TEXTURE_2D,0,J,Ee.width,Ee.height,0,Ge,ze,null));else if(b.isDataTexture)if(Xe.length>0){Ye&&Oe&&t.texStorage2D(n.TEXTURE_2D,rt,J,Xe[0].width,Xe[0].height);for(let qe=0,Tt=Xe.length;qe<Tt;qe++)Le=Xe[qe],Ye?We&&t.texSubImage2D(n.TEXTURE_2D,qe,0,0,Le.width,Le.height,Ge,ze,Le.data):t.texImage2D(n.TEXTURE_2D,qe,J,Le.width,Le.height,0,Ge,ze,Le.data);b.generateMipmaps=!1}else Ye?(Oe&&t.texStorage2D(n.TEXTURE_2D,rt,J,Ee.width,Ee.height),We&&q(b,Ee,Ge,ze)):t.texImage2D(n.TEXTURE_2D,0,J,Ee.width,Ee.height,0,Ge,ze,Ee.data);else if(b.isCompressedTexture)if(b.isCompressedArrayTexture){Ye&&Oe&&t.texStorage3D(n.TEXTURE_2D_ARRAY,rt,J,Xe[0].width,Xe[0].height,Ee.depth);for(let qe=0,Tt=Xe.length;qe<Tt;qe++)if(Le=Xe[qe],b.format!==fr)if(Ge!==null)if(Ye){if(We)if(b.layerUpdates.size>0){const mt=yp(Le.width,Le.height,b.format,b.type);for(const nt of b.layerUpdates){const At=Le.data.subarray(nt*mt/Le.data.BYTES_PER_ELEMENT,(nt+1)*mt/Le.data.BYTES_PER_ELEMENT);t.compressedTexSubImage3D(n.TEXTURE_2D_ARRAY,qe,0,0,nt,Le.width,Le.height,1,Ge,At)}}else t.compressedTexSubImage3D(n.TEXTURE_2D_ARRAY,qe,0,0,0,Le.width,Le.height,Ee.depth,Ge,Le.data)}else t.compressedTexImage3D(n.TEXTURE_2D_ARRAY,qe,J,Le.width,Le.height,Ee.depth,0,Le.data,0,0);else wt("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()");else Ye?We&&t.texSubImage3D(n.TEXTURE_2D_ARRAY,qe,0,0,0,Le.width,Le.height,Ee.depth,Ge,ze,Le.data):t.texImage3D(n.TEXTURE_2D_ARRAY,qe,J,Le.width,Le.height,Ee.depth,0,Ge,ze,Le.data);b.layerUpdates.size>0&&b.clearLayerUpdates()}else{Ye&&Oe&&t.texStorage2D(n.TEXTURE_2D,rt,J,Xe[0].width,Xe[0].height);for(let qe=0,Tt=Xe.length;qe<Tt;qe++)Le=Xe[qe],b.format!==fr?Ge!==null?Ye?We&&t.compressedTexSubImage2D(n.TEXTURE_2D,qe,0,0,Le.width,Le.height,Ge,Le.data):t.compressedTexImage2D(n.TEXTURE_2D,qe,J,Le.width,Le.height,0,Le.data):wt("WebGLRenderer: Attempt to load unsupported compressed texture format in .uploadTexture()"):Ye?We&&t.texSubImage2D(n.TEXTURE_2D,qe,0,0,Le.width,Le.height,Ge,ze,Le.data):t.texImage2D(n.TEXTURE_2D,qe,J,Le.width,Le.height,0,Ge,ze,Le.data)}else if(b.isDataArrayTexture)if(Ye){if(Oe&&t.texStorage3D(n.TEXTURE_2D_ARRAY,rt,J,Ee.width,Ee.height,Ee.depth),We)if(b.layerUpdates.size>0){const qe=yp(Ee.width,Ee.height,b.format,b.type);for(const Tt of b.layerUpdates){const mt=Ee.data.subarray(Tt*qe/Ee.data.BYTES_PER_ELEMENT,(Tt+1)*qe/Ee.data.BYTES_PER_ELEMENT);t.texSubImage3D(n.TEXTURE_2D_ARRAY,0,0,0,Tt,Ee.width,Ee.height,1,Ge,ze,mt)}b.clearLayerUpdates()}else t.texSubImage3D(n.TEXTURE_2D_ARRAY,0,0,0,0,Ee.width,Ee.height,Ee.depth,Ge,ze,Ee.data)}else t.texImage3D(n.TEXTURE_2D_ARRAY,0,J,Ee.width,Ee.height,Ee.depth,0,Ge,ze,Ee.data);else if(b.isData3DTexture)Ye?(Oe&&t.texStorage3D(n.TEXTURE_3D,rt,J,Ee.width,Ee.height,Ee.depth),We&&t.texSubImage3D(n.TEXTURE_3D,0,0,0,0,Ee.width,Ee.height,Ee.depth,Ge,ze,Ee.data)):t.texImage3D(n.TEXTURE_3D,0,J,Ee.width,Ee.height,Ee.depth,0,Ge,ze,Ee.data);else if(b.isFramebufferTexture){if(Oe)if(Ye)t.texStorage2D(n.TEXTURE_2D,rt,J,Ee.width,Ee.height);else{let qe=Ee.width,Tt=Ee.height;for(let mt=0;mt<rt;mt++)t.texImage2D(n.TEXTURE_2D,mt,J,qe,Tt,0,Ge,ze,null),qe>>=1,Tt>>=1}}else if(b.isHTMLTexture){if(typeof n.texElementSubImage2D=="function"){const qe=n.canvas;if(qe.getAttribute("content")!=="drawable"&&qe.setAttribute("content","drawable"),Ee.hasAttribute("drawable")||Ee.setAttribute("drawable",""),Ee.parentNode!==qe){qe.appendChild(Ee),d.add(b),qe.onpaint=At=>{const _n=At.changedElements;for(const Fi of d)_n.includes(Fi.image)&&(Fi.needsUpdate=!0)},qe.requestPaint();return}let Tt;try{Tt=qe.getElementImageDefaultSize(Ee)}catch(At){if(At.name!=="InvalidStateError")throw At;qe.requestPaint();return}const mt=Math.ceil(Tt.width),nt=Math.ceil(Tt.height);if(mt===0||nt===0)return;(Oe||I.__width!==mt||I.__height!==nt)&&(t.texImage2D(n.TEXTURE_2D,0,n.RGBA8,mt,nt,0,n.RGBA,n.UNSIGNED_BYTE,null),I.__width=mt,I.__height=nt),n.texElementSubImage2D(n.TEXTURE_2D,0,0,0,Ee,{width:mt,height:nt}),n.texParameteri(n.TEXTURE_2D,n.TEXTURE_MIN_FILTER,n.LINEAR),n.texParameteri(n.TEXTURE_2D,n.TEXTURE_WRAP_S,n.CLAMP_TO_EDGE),n.texParameteri(n.TEXTURE_2D,n.TEXTURE_WRAP_T,n.CLAMP_TO_EDGE)}}else if(Xe.length>0){if(Ye&&Oe){const qe=$e(Xe[0]);t.texStorage2D(n.TEXTURE_2D,rt,J,qe.width,qe.height)}for(let qe=0,Tt=Xe.length;qe<Tt;qe++)Le=Xe[qe],Ye?We&&t.texSubImage2D(n.TEXTURE_2D,qe,0,0,Ge,ze,Le):t.texImage2D(n.TEXTURE_2D,qe,J,Ge,ze,Le);b.generateMipmaps=!1}else if(Ye){if(Oe){const qe=$e(Ee);t.texStorage2D(n.TEXTURE_2D,rt,J,qe.width,qe.height)}We&&t.texSubImage2D(n.TEXTURE_2D,0,0,0,Ge,ze,Ee)}else t.texImage2D(n.TEXTURE_2D,0,J,Ge,ze,Ee);T(b)&&b.mipmapsAutoUpdate===!0&&S(we),Ve.__version=Be.version,b.onUpdate&&b.onUpdate(b)}I.__version=b.version}function Se(I,b,$){if(b.image.length!==6)return;const we=te(I,b),Re=b.source;t.bindTexture(n.TEXTURE_CUBE_MAP,I.__webglTexture,n.TEXTURE0+$);const Be=i.get(Re);if(Re.version!==Be.__version||we===!0){t.activeTexture(n.TEXTURE0+$);const Ve=Ot.getPrimaries(Ot.workingColorSpace),De=b.colorSpace===cs?null:Ot.getPrimaries(b.colorSpace),Ee=b.colorSpace===cs||Ve===De?n.NONE:n.BROWSER_DEFAULT_WEBGL;t.pixelStorei(n.UNPACK_FLIP_Y_WEBGL,b.flipY),t.pixelStorei(n.UNPACK_PREMULTIPLY_ALPHA_WEBGL,b.premultiplyAlpha),t.pixelStorei(n.UNPACK_ALIGNMENT,b.unpackAlignment),t.pixelStorei(n.UNPACK_COLORSPACE_CONVERSION_WEBGL,Ee);const Ge=b.isCompressedTexture||b.image[0].isCompressedTexture,ze=b.image[0]&&b.image[0].isDataTexture,J=[];for(let nt=0;nt<6;nt++)!Ge&&!ze?J[nt]=M(b.image[nt],!0,r.maxCubemapSize):J[nt]=ze?b.image[nt].image:b.image[nt],J[nt]=Je(b,J[nt]);const Le=J[0],Xe=s.convert(b.format,b.colorSpace),Ye=s.convert(b.type);let Oe=E(b.internalFormat,Xe,Ye,b.normalized,b.colorSpace);const We=b.isVideoTexture!==!0,rt=Be.__version===void 0||we===!0,qe=Re.dataReady;let Tt=y(b,Le);Y(n.TEXTURE_CUBE_MAP,b);let mt;if(b.isDepthTexture){if(Oe=v(b.format===Lr,b.type),rt)if(We)t.texStorage2D(n.TEXTURE_CUBE_MAP,1,Oe,Le.width,Le.height);else for(let nt=0;nt<6;nt++)t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,0,Oe,Le.width,Le.height,0,Xe,Ye,null)}else if(Ge){We&&rt&&t.texStorage2D(n.TEXTURE_CUBE_MAP,Tt,Oe,Le.width,Le.height);for(let nt=0;nt<6;nt++){mt=J[nt].mipmaps;for(let At=0;At<mt.length;At++){const _n=mt[At];b.format!==fr?Xe!==null?We?qe&&t.compressedTexSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,At,0,0,_n.width,_n.height,Xe,_n.data):t.compressedTexImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,At,Oe,_n.width,_n.height,0,_n.data):wt("WebGLRenderer: Attempt to load unsupported compressed texture format in .setTextureCube()"):We?qe&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,At,0,0,_n.width,_n.height,Xe,Ye,_n.data):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,At,Oe,_n.width,_n.height,0,Xe,Ye,_n.data)}}}else{if(mt=b.mipmaps,We&&rt){mt.length>0&&Tt++;const nt=$e(J[0]);t.texStorage2D(n.TEXTURE_CUBE_MAP,Tt,Oe,nt.width,nt.height)}for(let nt=0;nt<6;nt++)if(ze){We?qe&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,0,0,0,J[nt].width,J[nt].height,Xe,Ye,J[nt].data):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,0,Oe,J[nt].width,J[nt].height,0,Xe,Ye,J[nt].data);for(let At=0;At<mt.length;At++){const Fi=mt[At].image[nt].image;We?qe&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,At+1,0,0,Fi.width,Fi.height,Xe,Ye,Fi.data):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,At+1,Oe,Fi.width,Fi.height,0,Xe,Ye,Fi.data)}}else{We?qe&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,0,0,0,Xe,Ye,J[nt]):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,0,Oe,Xe,Ye,J[nt]);for(let At=0;At<mt.length;At++){const _n=mt[At];We?qe&&t.texSubImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,At+1,0,0,Xe,Ye,_n.image[nt]):t.texImage2D(n.TEXTURE_CUBE_MAP_POSITIVE_X+nt,At+1,Oe,Xe,Ye,_n.image[nt])}}}T(b)&&b.mipmapsAutoUpdate===!0&&S(n.TEXTURE_CUBE_MAP),Be.__version=Re.version,b.onUpdate&&b.onUpdate(b)}I.__version=b.version}function ye(I,b,$,we,Re,Be){const Ve=s.convert($.format,$.colorSpace),De=s.convert($.type),Ee=E($.internalFormat,Ve,De,$.normalized,$.colorSpace),Ge=i.get(b),ze=i.get($);if(ze.__renderTarget=b,!Ge.__hasExternalTextures){const J=Math.max(1,b.width>>Be),Le=Math.max(1,b.height>>Be);Re===n.TEXTURE_3D||Re===n.TEXTURE_2D_ARRAY?t.texImage3D(Re,Be,Ee,J,Le,b.depth,0,Ve,De,null):t.texImage2D(Re,Be,Ee,J,Le,0,Ve,De,null)}t.bindFramebuffer(n.FRAMEBUFFER,I),be(b)?o.framebufferTexture2DMultisampleEXT(n.FRAMEBUFFER,we,Re,ze.__webglTexture,0,Ie(b)):(Re===n.TEXTURE_2D||Re>=n.TEXTURE_CUBE_MAP_POSITIVE_X&&Re<=n.TEXTURE_CUBE_MAP_NEGATIVE_Z)&&n.framebufferTexture2D(n.FRAMEBUFFER,we,Re,ze.__webglTexture,Be),t.bindFramebuffer(n.FRAMEBUFFER,null)}function H(I,b,$){if(n.bindRenderbuffer(n.RENDERBUFFER,I),b.depthBuffer){const we=b.depthTexture,Re=we&&we.isDepthTexture?we.type:null,Be=v(b.stencilBuffer,Re),Ve=b.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT;be(b)?o.renderbufferStorageMultisampleEXT(n.RENDERBUFFER,Ie(b),Be,b.width,b.height):$?n.renderbufferStorageMultisample(n.RENDERBUFFER,Ie(b),Be,b.width,b.height):n.renderbufferStorage(n.RENDERBUFFER,Be,b.width,b.height),n.framebufferRenderbuffer(n.FRAMEBUFFER,Ve,n.RENDERBUFFER,I)}else{const we=b.textures;for(let Re=0;Re<we.length;Re++){const Be=we[Re],Ve=s.convert(Be.format,Be.colorSpace),De=s.convert(Be.type),Ee=E(Be.internalFormat,Ve,De,Be.normalized,Be.colorSpace);be(b)?o.renderbufferStorageMultisampleEXT(n.RENDERBUFFER,Ie(b),Ee,b.width,b.height):$?n.renderbufferStorageMultisample(n.RENDERBUFFER,Ie(b),Ee,b.width,b.height):n.renderbufferStorage(n.RENDERBUFFER,Ee,b.width,b.height)}}n.bindRenderbuffer(n.RENDERBUFFER,null)}function X(I,b,$){const we=b.isWebGLCubeRenderTarget===!0;if(t.bindFramebuffer(n.FRAMEBUFFER,I),!(b.depthTexture&&b.depthTexture.isDepthTexture))throw new Error("THREE.WebGLTextures: renderTarget.depthTexture must be an instance of THREE.DepthTexture.");const Re=i.get(b.depthTexture);Re.__renderTarget=b;const Be=we?b.depthTexture.image[0]:b.depthTexture.image;(!Re.__webglTexture||Be.width!==b.width||Be.height!==b.height)&&(Be.width=b.width,Be.height=b.height,b.depthTexture.needsUpdate=!0),we?V(b.depthTexture,0):ve(b.depthTexture,0);const Ve=Re.__webglTexture,De=Ie(b),Ee=we?n.TEXTURE_CUBE_MAP_POSITIVE_X+$:n.TEXTURE_2D,Ge=b.depthTexture.format===Lr?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT;if(b.depthTexture.format===Yr)be(b)?o.framebufferTexture2DMultisampleEXT(n.FRAMEBUFFER,Ge,Ee,Ve,0,De):n.framebufferTexture2D(n.FRAMEBUFFER,Ge,Ee,Ve,0);else if(b.depthTexture.format===Lr)be(b)?o.framebufferTexture2DMultisampleEXT(n.FRAMEBUFFER,Ge,Ee,Ve,0,De):n.framebufferTexture2D(n.FRAMEBUFFER,Ge,Ee,Ve,0);else throw new Error("THREE.WebGLTextures: Unknown depthTexture format.")}function ge(I){const b=i.get(I),$=I.isWebGLCubeRenderTarget===!0;if(b.__boundDepthTexture!==I.depthTexture){const we=I.depthTexture;if(b.__depthDisposeCallback&&b.__depthDisposeCallback(),we){const Re=()=>{delete b.__boundDepthTexture,delete b.__depthDisposeCallback,we.removeEventListener("dispose",Re)};we.addEventListener("dispose",Re),b.__depthDisposeCallback=Re}b.__boundDepthTexture=we}if(I.depthTexture&&!b.__autoAllocateDepthBuffer)if($)for(let we=0;we<6;we++)X(b.__webglFramebuffer[we],I,we);else I.texture.mipmaps.length>0?X(b.__webglFramebuffer[0],I,0):X(b.__webglFramebuffer,I,0);else if($){b.__webglDepthbuffer=[];for(let we=0;we<6;we++)if(t.bindFramebuffer(n.FRAMEBUFFER,b.__webglFramebuffer[we]),b.__webglDepthbuffer[we]===void 0)b.__webglDepthbuffer[we]=n.createRenderbuffer(),H(b.__webglDepthbuffer[we],I,!1);else{const Re=I.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT,Be=b.__webglDepthbuffer[we];n.bindRenderbuffer(n.RENDERBUFFER,Be),n.framebufferRenderbuffer(n.FRAMEBUFFER,Re,n.RENDERBUFFER,Be)}}else if(I.texture.mipmaps.length>0?t.bindFramebuffer(n.FRAMEBUFFER,b.__webglFramebuffer[0]):t.bindFramebuffer(n.FRAMEBUFFER,b.__webglFramebuffer),b.__webglDepthbuffer===void 0)b.__webglDepthbuffer=n.createRenderbuffer(),H(b.__webglDepthbuffer,I,!1);else{const Re=I.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT,Be=b.__webglDepthbuffer;n.bindRenderbuffer(n.RENDERBUFFER,Be),n.framebufferRenderbuffer(n.FRAMEBUFFER,Re,n.RENDERBUFFER,Be)}t.bindFramebuffer(n.FRAMEBUFFER,null)}function le(I,b,$){const we=i.get(I);b!==void 0&&ye(we.__webglFramebuffer,I,I.texture,n.COLOR_ATTACHMENT0,n.TEXTURE_2D,0),$!==void 0&&ge(I)}function ue(I){const b=I.texture,$=i.get(I),we=i.get(b);I.addEventListener("dispose",U),C(I);const Re=I.textures,Be=I.isWebGLCubeRenderTarget===!0,Ve=Re.length>1;if(Ve||(we.__webglTexture===void 0&&(we.__webglTexture=n.createTexture()),we.__version=b.version,a.memory.textures++),Be){$.__webglFramebuffer=[];for(let De=0;De<6;De++)if(b.mipmaps.length>0){$.__webglFramebuffer[De]=[];for(let Ee=0;Ee<b.mipmaps.length;Ee++)$.__webglFramebuffer[De][Ee]=n.createFramebuffer()}else $.__webglFramebuffer[De]=n.createFramebuffer()}else{if(b.mipmaps.length>0){$.__webglFramebuffer=[];for(let De=0;De<b.mipmaps.length;De++)$.__webglFramebuffer[De]=n.createFramebuffer()}else $.__webglFramebuffer=n.createFramebuffer();if(Ve)for(let De=0,Ee=Re.length;De<Ee;De++){const Ge=i.get(Re[De]);Ge.__webglTexture===void 0&&(Ge.__webglTexture=n.createTexture(),a.memory.textures++)}if(I.samples>0&&be(I)===!1){$.__webglMultisampledFramebuffer=n.createFramebuffer(),$.__webglColorRenderbuffer=[],t.bindFramebuffer(n.FRAMEBUFFER,$.__webglMultisampledFramebuffer);for(let De=0;De<Re.length;De++){const Ee=Re[De];$.__webglColorRenderbuffer[De]=n.createRenderbuffer(),n.bindRenderbuffer(n.RENDERBUFFER,$.__webglColorRenderbuffer[De]);const Ge=s.convert(Ee.format,Ee.colorSpace),ze=s.convert(Ee.type),J=E(Ee.internalFormat,Ge,ze,Ee.normalized,Ee.colorSpace,I.isXRRenderTarget===!0),Le=Ie(I);n.renderbufferStorageMultisample(n.RENDERBUFFER,Le,J,I.width,I.height),n.framebufferRenderbuffer(n.FRAMEBUFFER,n.COLOR_ATTACHMENT0+De,n.RENDERBUFFER,$.__webglColorRenderbuffer[De])}n.bindRenderbuffer(n.RENDERBUFFER,null),I.depthBuffer&&($.__webglDepthRenderbuffer=n.createRenderbuffer(),H($.__webglDepthRenderbuffer,I,!0)),t.bindFramebuffer(n.FRAMEBUFFER,null)}}if(Be){t.bindTexture(n.TEXTURE_CUBE_MAP,we.__webglTexture),Y(n.TEXTURE_CUBE_MAP,b);for(let De=0;De<6;De++)if(b.mipmaps.length>0)for(let Ee=0;Ee<b.mipmaps.length;Ee++)ye($.__webglFramebuffer[De][Ee],I,b,n.COLOR_ATTACHMENT0,n.TEXTURE_CUBE_MAP_POSITIVE_X+De,Ee);else ye($.__webglFramebuffer[De],I,b,n.COLOR_ATTACHMENT0,n.TEXTURE_CUBE_MAP_POSITIVE_X+De,0);T(b)?S(n.TEXTURE_CUBE_MAP):b.mipmaps.length>0&&n.texParameteri(n.TEXTURE_CUBE_MAP,n.TEXTURE_MAX_LEVEL,b.mipmaps.length-1),t.unbindTexture()}else if(Ve){for(let De=0,Ee=Re.length;De<Ee;De++){const Ge=Re[De],ze=i.get(Ge);let J=n.TEXTURE_2D;(I.isWebGL3DRenderTarget||I.isWebGLArrayRenderTarget)&&(J=I.isWebGL3DRenderTarget?n.TEXTURE_3D:n.TEXTURE_2D_ARRAY),t.bindTexture(J,ze.__webglTexture),Y(J,Ge),ye($.__webglFramebuffer,I,Ge,n.COLOR_ATTACHMENT0+De,J,0),T(Ge)&&S(J)}t.unbindTexture()}else{let De=n.TEXTURE_2D;if((I.isWebGL3DRenderTarget||I.isWebGLArrayRenderTarget)&&(De=I.isWebGL3DRenderTarget?n.TEXTURE_3D:n.TEXTURE_2D_ARRAY),t.bindTexture(De,we.__webglTexture),Y(De,b),b.mipmaps.length>0)for(let Ee=0;Ee<b.mipmaps.length;Ee++)ye($.__webglFramebuffer[Ee],I,b,n.COLOR_ATTACHMENT0,De,Ee);else ye($.__webglFramebuffer,I,b,n.COLOR_ATTACHMENT0,De,0);T(b)?S(De):b.mipmaps.length>0&&n.texParameteri(De,n.TEXTURE_MAX_LEVEL,b.mipmaps.length-1),t.unbindTexture()}I.depthBuffer&&ge(I)}function F(I){const b=I.textures;for(let $=0,we=b.length;$<we;$++){const Re=b[$];if(T(Re)&&Re.mipmapsAutoUpdate===!0){const Be=R(I),Ve=i.get(Re).__webglTexture;t.bindTexture(Be,Ve),S(Be),t.unbindTexture()}}}const Ne=[];function Pe(I){if(I.samples>0){if(be(I)===!1){const b=I.textures,$=I.width,we=I.height;let Re=n.COLOR_BUFFER_BIT;const Be=I.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT,Ve=i.get(I),De=b.length>1;if(De)for(let Ge=0;Ge<b.length;Ge++)t.bindFramebuffer(n.FRAMEBUFFER,Ve.__webglMultisampledFramebuffer),n.framebufferRenderbuffer(n.FRAMEBUFFER,n.COLOR_ATTACHMENT0+Ge,n.RENDERBUFFER,null),t.bindFramebuffer(n.FRAMEBUFFER,Ve.__webglFramebuffer),n.framebufferTexture2D(n.DRAW_FRAMEBUFFER,n.COLOR_ATTACHMENT0+Ge,n.TEXTURE_2D,null,0);t.bindFramebuffer(n.READ_FRAMEBUFFER,Ve.__webglMultisampledFramebuffer),I.texture.mipmaps.length>0?t.bindFramebuffer(n.DRAW_FRAMEBUFFER,Ve.__webglFramebuffer[0]):t.bindFramebuffer(n.DRAW_FRAMEBUFFER,Ve.__webglFramebuffer);for(let Ge=0;Ge<b.length;Ge++){if(I.resolveDepthBuffer&&(I.depthBuffer&&(Re|=n.DEPTH_BUFFER_BIT),I.stencilBuffer&&I.resolveStencilBuffer&&(Re|=n.STENCIL_BUFFER_BIT)),De){n.framebufferRenderbuffer(n.READ_FRAMEBUFFER,n.COLOR_ATTACHMENT0,n.RENDERBUFFER,Ve.__webglColorRenderbuffer[Ge]);const ze=i.get(b[Ge]).__webglTexture;n.framebufferTexture2D(n.DRAW_FRAMEBUFFER,n.COLOR_ATTACHMENT0,n.TEXTURE_2D,ze,0)}n.blitFramebuffer(0,0,$,we,0,0,$,we,Re,n.NEAREST),l===!0&&(Ne.length=0,Ne.push(n.COLOR_ATTACHMENT0+Ge),I.depthBuffer&&I.storeMultisampledDepthBuffer===!1&&Ne.push(Be),n.invalidateFramebuffer(n.READ_FRAMEBUFFER,Ne))}if(t.bindFramebuffer(n.READ_FRAMEBUFFER,null),t.bindFramebuffer(n.DRAW_FRAMEBUFFER,null),De)for(let Ge=0;Ge<b.length;Ge++){t.bindFramebuffer(n.FRAMEBUFFER,Ve.__webglMultisampledFramebuffer),n.framebufferRenderbuffer(n.FRAMEBUFFER,n.COLOR_ATTACHMENT0+Ge,n.RENDERBUFFER,Ve.__webglColorRenderbuffer[Ge]);const ze=i.get(b[Ge]).__webglTexture;t.bindFramebuffer(n.FRAMEBUFFER,Ve.__webglFramebuffer),n.framebufferTexture2D(n.DRAW_FRAMEBUFFER,n.COLOR_ATTACHMENT0+Ge,n.TEXTURE_2D,ze,0)}t.bindFramebuffer(n.DRAW_FRAMEBUFFER,Ve.__webglMultisampledFramebuffer)}else if(I.depthBuffer&&I.storeMultisampledDepthBuffer===!1&&l){const b=I.stencilBuffer?n.DEPTH_STENCIL_ATTACHMENT:n.DEPTH_ATTACHMENT;n.invalidateFramebuffer(n.DRAW_FRAMEBUFFER,[b])}}}function Ie(I){return Math.min(r.maxSamples,I.samples)}function be(I){const b=i.get(I);return I.samples>0&&e.has("WEBGL_multisampled_render_to_texture")===!0&&b.__useRenderToTexture!==!1}function Qe(I){const b=a.render.frame;f.get(I)!==b&&(f.set(I,b),I.update())}function Je(I,b){const $=I.colorSpace,we=I.format,Re=I.type;return I.isCompressedTexture===!0||I.isVideoTexture===!0||$!==gc&&$!==cs&&(Ot.getTransfer($)===Jt?(we!==fr||Re!==Si)&&wt("WebGLTextures: sRGB encoded textures have to use RGBAFormat and UnsignedByteType."):zt("WebGLTextures: Unsupported texture color space:",$)),b}function $e(I){return typeof HTMLImageElement<"u"&&I instanceof HTMLImageElement?(u.width=I.naturalWidth||I.width,u.height=I.naturalHeight||I.height):typeof VideoFrame<"u"&&I instanceof VideoFrame?(u.width=I.displayWidth,u.height=I.displayHeight):(u.width=I.width,u.height=I.height),u}this.allocateTextureUnit=pe,this.resetTextureUnits=j,this.getTextureUnits=de,this.setTextureUnits=xe,this.setTexture2D=ve,this.setTexture2DArray=Me,this.setTexture3D=re,this.setTextureCube=V,this.rebindTextures=le,this.setupRenderTarget=ue,this.updateRenderTargetMipmap=F,this.updateMultisampleRenderTarget=Pe,this.setupDepthRenderbuffer=ge,this.setupFrameBufferTexture=ye,this.useMultisampledRTT=be,this.dispose=k}function RT(n,e){function t(i,r=cs){let s;const a=Ot.getTransfer(r);if(i===Si)return n.UNSIGNED_BYTE;if(i===Id)return n.UNSIGNED_SHORT_4_4_4_4;if(i===Dd)return n.UNSIGNED_SHORT_5_5_5_1;if(i===zv)return n.UNSIGNED_INT_5_9_9_9_REV;if(i===Bv)return n.UNSIGNED_INT_10F_11F_11F_REV;if(i===kv)return n.BYTE;if(i===Fv)return n.SHORT;if(i===Bo)return n.UNSIGNED_SHORT;if(i===Nd)return n.INT;if(i===xr)return n.UNSIGNED_INT;if(i===Li)return n.FLOAT;if(i===yr)return n.HALF_FLOAT;if(i===Gv)return n.ALPHA;if(i===Hv)return n.RGB;if(i===fr)return n.RGBA;if(i===Yr)return n.DEPTH_COMPONENT;if(i===Lr)return n.DEPTH_STENCIL;if(i===Ud)return n.RED;if(i===Od)return n.RED_INTEGER;if(i===Qs)return n.RG;if(i===kd)return n.RG_INTEGER;if(i===Fd)return n.RGBA_INTEGER;if(i===Kl||i===Ql||i===$l||i===jl)if(a===Jt)if(s=e.get("WEBGL_compressed_texture_s3tc_srgb"),s!==null){if(i===Kl)return s.COMPRESSED_SRGB_S3TC_DXT1_EXT;if(i===Ql)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT1_EXT;if(i===$l)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT3_EXT;if(i===jl)return s.COMPRESSED_SRGB_ALPHA_S3TC_DXT5_EXT}else return null;else if(s=e.get("WEBGL_compressed_texture_s3tc"),s!==null){if(i===Kl)return s.COMPRESSED_RGB_S3TC_DXT1_EXT;if(i===Ql)return s.COMPRESSED_RGBA_S3TC_DXT1_EXT;if(i===$l)return s.COMPRESSED_RGBA_S3TC_DXT3_EXT;if(i===jl)return s.COMPRESSED_RGBA_S3TC_DXT5_EXT}else return null;if(i===mf||i===vf||i===gf||i===_f)if(s=e.get("WEBGL_compressed_texture_pvrtc"),s!==null){if(i===mf)return s.COMPRESSED_RGB_PVRTC_4BPPV1_IMG;if(i===vf)return s.COMPRESSED_RGB_PVRTC_2BPPV1_IMG;if(i===gf)return s.COMPRESSED_RGBA_PVRTC_4BPPV1_IMG;if(i===_f)return s.COMPRESSED_RGBA_PVRTC_2BPPV1_IMG}else return null;if(i===xf||i===yf||i===Mf||i===Sf||i===bf||i===pc||i===wf)if(s=e.get("WEBGL_compressed_texture_etc"),s!==null){if(i===xf||i===yf)return a===Jt?s.COMPRESSED_SRGB8_ETC2:s.COMPRESSED_RGB8_ETC2;if(i===Mf)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ETC2_EAC:s.COMPRESSED_RGBA8_ETC2_EAC;if(i===Sf)return s.COMPRESSED_R11_EAC;if(i===bf)return s.COMPRESSED_SIGNED_R11_EAC;if(i===pc)return s.COMPRESSED_RG11_EAC;if(i===wf)return s.COMPRESSED_SIGNED_RG11_EAC}else return null;if(i===Ef||i===Tf||i===Af||i===Rf||i===Cf||i===Pf||i===Lf||i===Nf||i===If||i===Df||i===Uf||i===Of||i===kf||i===Ff)if(s=e.get("WEBGL_compressed_texture_astc"),s!==null){if(i===Ef)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_4x4_KHR:s.COMPRESSED_RGBA_ASTC_4x4_KHR;if(i===Tf)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_5x4_KHR:s.COMPRESSED_RGBA_ASTC_5x4_KHR;if(i===Af)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_5x5_KHR:s.COMPRESSED_RGBA_ASTC_5x5_KHR;if(i===Rf)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_6x5_KHR:s.COMPRESSED_RGBA_ASTC_6x5_KHR;if(i===Cf)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_6x6_KHR:s.COMPRESSED_RGBA_ASTC_6x6_KHR;if(i===Pf)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x5_KHR:s.COMPRESSED_RGBA_ASTC_8x5_KHR;if(i===Lf)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x6_KHR:s.COMPRESSED_RGBA_ASTC_8x6_KHR;if(i===Nf)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_8x8_KHR:s.COMPRESSED_RGBA_ASTC_8x8_KHR;if(i===If)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x5_KHR:s.COMPRESSED_RGBA_ASTC_10x5_KHR;if(i===Df)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x6_KHR:s.COMPRESSED_RGBA_ASTC_10x6_KHR;if(i===Uf)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x8_KHR:s.COMPRESSED_RGBA_ASTC_10x8_KHR;if(i===Of)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_10x10_KHR:s.COMPRESSED_RGBA_ASTC_10x10_KHR;if(i===kf)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_12x10_KHR:s.COMPRESSED_RGBA_ASTC_12x10_KHR;if(i===Ff)return a===Jt?s.COMPRESSED_SRGB8_ALPHA8_ASTC_12x12_KHR:s.COMPRESSED_RGBA_ASTC_12x12_KHR}else return null;if(i===zf||i===Bf||i===Gf)if(s=e.get("EXT_texture_compression_bptc"),s!==null){if(i===zf)return a===Jt?s.COMPRESSED_SRGB_ALPHA_BPTC_UNORM_EXT:s.COMPRESSED_RGBA_BPTC_UNORM_EXT;if(i===Bf)return s.COMPRESSED_RGB_BPTC_SIGNED_FLOAT_EXT;if(i===Gf)return s.COMPRESSED_RGB_BPTC_UNSIGNED_FLOAT_EXT}else return null;if(i===Hf||i===Vf||i===mc||i===Wf)if(s=e.get("EXT_texture_compression_rgtc"),s!==null){if(i===Hf)return s.COMPRESSED_RED_RGTC1_EXT;if(i===Vf)return s.COMPRESSED_SIGNED_RED_RGTC1_EXT;if(i===mc)return s.COMPRESSED_RED_GREEN_RGTC2_EXT;if(i===Wf)return s.COMPRESSED_SIGNED_RED_GREEN_RGTC2_EXT}else return null;return i===Ba?n.UNSIGNED_INT_24_8:n[i]!==void 0?n[i]:null}return{convert:t}}const CT=`
void main() {

	gl_Position = vec4( position, 1.0 );

}`,PT=`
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

}`;class LT{constructor(){this.texture=null,this.mesh=null,this.depthNear=0,this.depthFar=0}init(e,t){if(this.texture===null){const i=new u0(e.texture);(e.depthNear!==t.depthNear||e.depthFar!==t.depthFar)&&(this.depthNear=e.depthNear,this.depthFar=e.depthFar),this.texture=i}}getMesh(e){if(this.texture!==null&&this.mesh===null){const t=e.cameras[0].viewport,i=new Zi({vertexShader:CT,fragmentShader:PT,uniforms:{depthColor:{value:this.texture},depthWidth:{value:t.z},depthHeight:{value:t.w}}});this.mesh=new In(new ms(20,20),i)}return this.mesh}reset(){this.texture=null,this.mesh=null}getDepthTexture(){return this.texture}}class NT extends na{constructor(e,t){super();const i=this;let r=null,s=1,a=null,o="local-floor",l=1,u=null,f=null,d=null,h=null,p=null,g=null;const x=typeof XRWebGLBinding<"u",m=new LT,_={},M=t.getContextAttributes();let T=null,S=null;const R=[],E=[],v=new Ze;let y=null,C=null;const w=new Mi;w.viewport=new cn;const A=new Mi;A.viewport=new cn;const U=[w,A],P=new BS;let N=null,k=null;this.cameraAutoUpdate=!0,this.enabled=!1,this.isPresenting=!1,this.getController=function(ee){let ve=R[ee];return ve===void 0&&(ve=new fu,R[ee]=ve),ve.getTargetRaySpace()},this.getControllerGrip=function(ee){let ve=R[ee];return ve===void 0&&(ve=new fu,R[ee]=ve),ve.getGripSpace()},this.getHand=function(ee){let ve=R[ee];return ve===void 0&&(ve=new fu,R[ee]=ve),ve.getHandSpace()};function W(ee){const ve=E.indexOf(ee.inputSource);if(ve===-1)return;const Me=R[ve];Me!==void 0&&(Me.update(ee.inputSource,ee.frame,u||a),Me.dispatchEvent({type:ee.type,data:ee.inputSource}))}function B(){r.removeEventListener("select",W),r.removeEventListener("selectstart",W),r.removeEventListener("selectend",W),r.removeEventListener("squeeze",W),r.removeEventListener("squeezestart",W),r.removeEventListener("squeezeend",W),r.removeEventListener("end",B),r.removeEventListener("inputsourceschange",ne);for(let ee=0;ee<R.length;ee++){const ve=E[ee];ve!==null&&(E[ee]=null,R[ee].disconnect(ve))}N=null,k=null,m.reset();for(const ee in _)delete _[ee];if(e.setRenderTarget(T),p=null,h=null,d=null,r=null,S=null,pe.stop(),i.isPresenting=!1,e.setPixelRatio(y),e.setSize(v.width,v.height,!1),C!==null){const ee=C.camera;ee.fov=C.fov,ee.zoom=C.zoom,ee.updateProjectionMatrix(),C=null}i.dispatchEvent({type:"sessionend"})}this.setFramebufferScaleFactor=function(ee){s=ee,i.isPresenting===!0&&wt("WebXRManager: Cannot change framebuffer scale while presenting.")},this.setReferenceSpaceType=function(ee){o=ee,i.isPresenting===!0&&wt("WebXRManager: Cannot change reference space type while presenting.")},this.getReferenceSpace=function(){return u||a},this.setReferenceSpace=function(ee){u=ee},this.getBaseLayer=function(){return h!==null?h:p},this.getBinding=function(){return d===null&&x&&(d=new XRWebGLBinding(r,t)),d},this.getFrame=function(){return g},this.getSession=function(){return r},this.setSession=async function(ee){if(r=ee,r!==null){if(T=e.getRenderTarget(),r.addEventListener("select",W),r.addEventListener("selectstart",W),r.addEventListener("selectend",W),r.addEventListener("squeeze",W),r.addEventListener("squeezestart",W),r.addEventListener("squeezeend",W),r.addEventListener("end",B),r.addEventListener("inputsourceschange",ne),M.xrCompatible!==!0&&await t.makeXRCompatible(),y=e.getPixelRatio(),e.getSize(v),x&&"createProjectionLayer"in XRWebGLBinding.prototype){let Me=null,re=null,V=null;M.depth&&(V=M.stencil?t.DEPTH24_STENCIL8:t.DEPTH_COMPONENT24,Me=M.stencil?Lr:Yr,re=M.stencil?Ba:xr);const se={colorFormat:t.RGBA8,depthFormat:V,scaleFactor:s};d=this.getBinding(),h=d.createProjectionLayer(se),r.updateRenderState({layers:[h]}),e.setPixelRatio(1),e.setSize(h.textureWidth,h.textureHeight,!1),S=new pr(h.textureWidth,h.textureHeight,{format:fr,type:Si,depthTexture:new Ga(h.textureWidth,h.textureHeight,re,void 0,void 0,void 0,void 0,void 0,void 0,Me),stencilBuffer:M.stencil,colorSpace:e.outputColorSpace,samples:M.antialias?4:0,resolveDepthBuffer:h.ignoreDepthValues===!1,resolveStencilBuffer:h.ignoreDepthValues===!1,storeMultisampledDepthBuffer:h.ignoreDepthValues===!1,storeMultisampledStencilBuffer:h.ignoreDepthValues===!1})}else{const Me={antialias:M.antialias,alpha:!0,depth:M.depth,stencil:M.stencil,framebufferScaleFactor:s};p=new XRWebGLLayer(r,t,Me),r.updateRenderState({baseLayer:p}),e.setPixelRatio(1),e.setSize(p.framebufferWidth,p.framebufferHeight,!1),S=new pr(p.framebufferWidth,p.framebufferHeight,{format:fr,type:Si,colorSpace:e.outputColorSpace,stencilBuffer:M.stencil,resolveDepthBuffer:p.ignoreDepthValues===!1,resolveStencilBuffer:p.ignoreDepthValues===!1,storeMultisampledDepthBuffer:p.ignoreDepthValues===!1,storeMultisampledStencilBuffer:p.ignoreDepthValues===!1})}S.isXRRenderTarget=!0,this.setFoveation(l),u=null,a=await r.requestReferenceSpace(o),pe.setContext(r),pe.start(),i.isPresenting=!0,i.dispatchEvent({type:"sessionstart"})}},this.getEnvironmentBlendMode=function(){if(r!==null)return r.environmentBlendMode},this.getDepthTexture=function(){return m.getDepthTexture()};function ne(ee){for(let ve=0;ve<ee.removed.length;ve++){const Me=ee.removed[ve],re=E.indexOf(Me);re>=0&&(E[re]=null,R[re].disconnect(Me))}for(let ve=0;ve<ee.added.length;ve++){const Me=ee.added[ve];let re=E.indexOf(Me);if(re===-1){for(let se=0;se<R.length;se++)if(se>=E.length){E.push(Me),re=se;break}else if(E[se]===null){E[se]=Me,re=se;break}if(re===-1)break}const V=R[re];V&&V.connect(Me)}}function K(ee,ve){ve===null?ee.matrixWorld.copy(ee.matrix):ee.matrixWorld.multiplyMatrices(ve.matrixWorld,ee.matrix),ee.matrixWorldInverse.copy(ee.matrixWorld).invert()}this.updateCamera=function(ee){if(r===null)return;let ve=ee.near,Me=ee.far;m.texture!==null&&(m.depthNear>0&&(ve=m.depthNear),m.depthFar>0&&(Me=m.depthFar)),P.near=A.near=w.near=ve,P.far=A.far=w.far=Me,(N!==P.near||k!==P.far)&&(r.updateRenderState({depthNear:P.near,depthFar:P.far}),N=P.near,k=P.far),P.layers.mask=ee.layers.mask|6,w.layers.mask=P.layers.mask&-5,A.layers.mask=P.layers.mask&-3;const re=ee.parent,V=P.cameras;K(P,re);for(let se=0;se<V.length;se++)K(V[se],re);P.projectionMatrix.copy(w.projectionMatrix),P.projectionMatrixInverse.copy(w.projectionMatrixInverse),C===null&&ee.isPerspectiveCamera&&(C={camera:ee,fov:ee.fov,zoom:ee.zoom}),j(ee,P,re)};function j(ee,ve,Me){Me===null?ee.matrix.copy(ve.matrixWorld):(ee.matrix.copy(Me.matrixWorld),ee.matrix.invert(),ee.matrix.multiply(ve.matrixWorld)),ee.matrix.decompose(ee.position,ee.quaternion,ee.scale),ee.updateMatrixWorld(!0),ee.projectionMatrix.copy(ve.projectionMatrix),ee.projectionMatrixInverse.copy(ve.projectionMatrixInverse),ee.isPerspectiveCamera&&(ee.fov=Mc*2*Math.atan(1/ee.projectionMatrix.elements[5]),ee.zoom=1)}this.getCamera=function(){return P},this.getFoveation=function(){if(!(h===null&&p===null))return l},this.setFoveation=function(ee){l=ee,h!==null&&(h.fixedFoveation=ee),p!==null&&p.fixedFoveation!==void 0&&(p.fixedFoveation=ee)},this.hasDepthSensing=function(){return m.texture!==null},this.getDepthSensingMesh=function(){return m.getMesh(P)},this.getCameraTexture=function(ee){return _[ee]};let de=null;function xe(ee,ve){if(f=ve.getViewerPose(u||a),g=ve,f!==null){const Me=f.views;p!==null&&(e.setRenderTargetFramebuffer(S,p.framebuffer),e.setRenderTarget(S));let re=!1;Me.length!==P.cameras.length&&(P.cameras.length=0,re=!0);for(let ae=0;ae<Me.length;ae++){const Y=Me[ae];let te=null;if(p!==null)te=p.getViewport(Y);else{const q=d.getViewSubImage(h,Y);te=q.viewport,ae===0&&(e.setRenderTargetTextures(S,q.colorTexture,q.depthStencilTexture),e.setRenderTarget(S))}let O=U[ae];O===void 0&&(O=new Mi,O.layers.enable(ae),O.viewport=new cn,U[ae]=O),O.matrix.fromArray(Y.transform.matrix),O.matrix.decompose(O.position,O.quaternion,O.scale),O.projectionMatrix.fromArray(Y.projectionMatrix),O.projectionMatrixInverse.copy(O.projectionMatrix).invert(),O.viewport.set(te.x,te.y,te.width,te.height),ae===0&&(P.matrix.copy(O.matrix),P.matrix.decompose(P.position,P.quaternion,P.scale)),re===!0&&P.cameras.push(O)}const V=r.enabledFeatures;if(V&&V.includes("depth-sensing")&&r.depthUsage=="gpu-optimized"&&x){d=i.getBinding();const ae=d.getDepthInformation(Me[0]);ae&&ae.isValid&&ae.texture&&m.init(ae,r.renderState)}if(V&&V.includes("camera-access")&&x){e.state.unbindTexture(),d=i.getBinding();for(let ae=0;ae<Me.length;ae++){const Y=Me[ae].camera;if(Y){let te=_[Y];te||(te=new u0,_[Y]=te);const O=d.getCameraImage(Y);te.sourceTexture=O}}}}for(let Me=0;Me<R.length;Me++){const re=E[Me],V=R[Me];re!==null&&V!==void 0&&V.update(re,ve,u||a)}de&&de(ee,ve),ve.detectedPlanes&&i.dispatchEvent({type:"planesdetected",data:ve}),g=null}const pe=new b0;pe.setAnimationLoop(xe),this.setAnimationLoop=function(ee){de=ee},this.dispose=function(){}}}const IT=new Yt,D0=new Et;D0.set(-1,0,0,0,1,0,0,0,1);function DT(n,e){function t(m,_){m.matrixAutoUpdate===!0&&m.updateMatrix(),_.value.copy(m.matrix)}function i(m,_){_.color.getRGB(m.fogColor.value,x0(n)),_.isFog?(m.fogNear.value=_.near,m.fogFar.value=_.far):_.isFogExp2&&(m.fogDensity.value=_.density)}function r(m,_,M,T,S){_.isNodeMaterial?_.uniformsNeedUpdate=!1:_.isMeshBasicMaterial?s(m,_):_.isMeshLambertMaterial?(s(m,_),_.envMap&&(m.envMapIntensity.value=_.envMapIntensity)):_.isMeshToonMaterial?(s(m,_),d(m,_)):_.isMeshPhongMaterial?(s(m,_),f(m,_),_.envMap&&(m.envMapIntensity.value=_.envMapIntensity)):_.isMeshStandardMaterial?(s(m,_),h(m,_),_.isMeshPhysicalMaterial&&p(m,_,S)):_.isMeshMatcapMaterial?(s(m,_),g(m,_)):_.isMeshDepthMaterial?s(m,_):_.isMeshDistanceMaterial?(s(m,_),x(m,_)):_.isMeshNormalMaterial?s(m,_):_.isLineBasicMaterial?(a(m,_),_.isLineDashedMaterial&&o(m,_)):_.isPointsMaterial?l(m,_,M,T):_.isSpriteMaterial?u(m,_):_.isShadowMaterial?(m.color.value.copy(_.color),m.opacity.value=_.opacity):_.isShaderMaterial&&(_.uniformsNeedUpdate=!1)}function s(m,_){m.opacity.value=_.opacity,_.color&&m.diffuse.value.copy(_.color),_.emissive&&m.emissive.value.copy(_.emissive).multiplyScalar(_.emissiveIntensity),_.map&&(m.map.value=_.map,t(_.map,m.mapTransform)),_.alphaMap&&(m.alphaMap.value=_.alphaMap,t(_.alphaMap,m.alphaMapTransform)),_.bumpMap&&(m.bumpMap.value=_.bumpMap,t(_.bumpMap,m.bumpMapTransform),m.bumpScale.value=_.bumpScale,_.side===ai&&(m.bumpScale.value*=-1)),_.normalMap&&(m.normalMap.value=_.normalMap,t(_.normalMap,m.normalMapTransform),m.normalScale.value.copy(_.normalScale),_.side===ai&&m.normalScale.value.negate()),_.displacementMap&&(m.displacementMap.value=_.displacementMap,t(_.displacementMap,m.displacementMapTransform),m.displacementScale.value=_.displacementScale,m.displacementBias.value=_.displacementBias),_.emissiveMap&&(m.emissiveMap.value=_.emissiveMap,t(_.emissiveMap,m.emissiveMapTransform)),_.specularMap&&(m.specularMap.value=_.specularMap,t(_.specularMap,m.specularMapTransform)),_.alphaTest>0&&(m.alphaTest.value=_.alphaTest);const M=e.get(_),T=M.envMap,S=M.envMapRotation;T&&(m.envMap.value=T,m.envMapRotation.value.setFromMatrix4(IT.makeRotationFromEuler(S)).transpose(),T.isCubeTexture&&T.isRenderTargetTexture===!1&&m.envMapRotation.value.premultiply(D0),m.reflectivity.value=_.reflectivity,m.ior.value=_.ior,m.refractionRatio.value=_.refractionRatio),_.lightMap&&(m.lightMap.value=_.lightMap,m.lightMapIntensity.value=_.lightMapIntensity,t(_.lightMap,m.lightMapTransform)),_.aoMap&&(m.aoMap.value=_.aoMap,m.aoMapIntensity.value=_.aoMapIntensity,t(_.aoMap,m.aoMapTransform))}function a(m,_){m.diffuse.value.copy(_.color),m.opacity.value=_.opacity,_.map&&(m.map.value=_.map,t(_.map,m.mapTransform))}function o(m,_){m.dashSize.value=_.dashSize,m.totalSize.value=_.dashSize+_.gapSize,m.scale.value=_.scale}function l(m,_,M,T){m.diffuse.value.copy(_.color),m.opacity.value=_.opacity,m.size.value=_.size*M,m.scale.value=T*.5,_.map&&(m.map.value=_.map,t(_.map,m.uvTransform)),_.alphaMap&&(m.alphaMap.value=_.alphaMap,t(_.alphaMap,m.alphaMapTransform)),_.alphaTest>0&&(m.alphaTest.value=_.alphaTest)}function u(m,_){m.diffuse.value.copy(_.color),m.opacity.value=_.opacity,m.rotation.value=_.rotation,_.map&&(m.map.value=_.map,t(_.map,m.mapTransform)),_.alphaMap&&(m.alphaMap.value=_.alphaMap,t(_.alphaMap,m.alphaMapTransform)),_.alphaTest>0&&(m.alphaTest.value=_.alphaTest)}function f(m,_){m.specular.value.copy(_.specular),m.shininess.value=Math.max(_.shininess,1e-4)}function d(m,_){_.gradientMap&&(m.gradientMap.value=_.gradientMap)}function h(m,_){m.metalness.value=_.metalness,_.metalnessMap&&(m.metalnessMap.value=_.metalnessMap,t(_.metalnessMap,m.metalnessMapTransform)),m.roughness.value=_.roughness,_.roughnessMap&&(m.roughnessMap.value=_.roughnessMap,t(_.roughnessMap,m.roughnessMapTransform)),_.envMap&&(m.envMapIntensity.value=_.envMapIntensity)}function p(m,_,M){m.ior.value=_.ior,_.diffuseRoughness>0&&(m.diffuseRoughness.value=_.diffuseRoughness,_.diffuseRoughnessMap&&(m.diffuseRoughnessMap.value=_.diffuseRoughnessMap,t(_.diffuseRoughnessMap,m.diffuseRoughnessMapTransform))),_.sheen>0&&(m.sheenColor.value.copy(_.sheenColor).multiplyScalar(_.sheen),m.sheenRoughness.value=_.sheenRoughness,_.sheenColorMap&&(m.sheenColorMap.value=_.sheenColorMap,t(_.sheenColorMap,m.sheenColorMapTransform)),_.sheenRoughnessMap&&(m.sheenRoughnessMap.value=_.sheenRoughnessMap,t(_.sheenRoughnessMap,m.sheenRoughnessMapTransform))),_.clearcoat>0&&(m.clearcoat.value=_.clearcoat,m.clearcoatRoughness.value=_.clearcoatRoughness,_.clearcoatMap&&(m.clearcoatMap.value=_.clearcoatMap,t(_.clearcoatMap,m.clearcoatMapTransform)),_.clearcoatRoughnessMap&&(m.clearcoatRoughnessMap.value=_.clearcoatRoughnessMap,t(_.clearcoatRoughnessMap,m.clearcoatRoughnessMapTransform)),_.clearcoatNormalMap&&(m.clearcoatNormalMap.value=_.clearcoatNormalMap,t(_.clearcoatNormalMap,m.clearcoatNormalMapTransform),m.clearcoatNormalScale.value.copy(_.clearcoatNormalScale),_.side===ai&&m.clearcoatNormalScale.value.negate())),_.dispersion>0&&(m.dispersion.value=_.dispersion),_.retroreflectivity>0&&(m.retroreflectivity.value=_.retroreflectivity),_.iridescence>0&&(m.iridescence.value=_.iridescence,m.iridescenceIOR.value=_.iridescenceIOR,m.iridescenceThicknessMinimum.value=_.iridescenceThicknessMinimum,m.iridescenceThicknessMaximum.value=_.iridescenceThicknessMaximum,_.iridescenceMap&&(m.iridescenceMap.value=_.iridescenceMap,t(_.iridescenceMap,m.iridescenceMapTransform)),_.iridescenceThicknessMap&&(m.iridescenceThicknessMap.value=_.iridescenceThicknessMap,t(_.iridescenceThicknessMap,m.iridescenceThicknessMapTransform))),_.transmission>0&&(m.transmission.value=_.transmission,m.transmissionSamplerMap.value=M.texture,m.transmissionSamplerSize.value.set(M.width,M.height),_.transmissionMap&&(m.transmissionMap.value=_.transmissionMap,t(_.transmissionMap,m.transmissionMapTransform)),m.thickness.value=_.thickness,_.thicknessMap&&(m.thicknessMap.value=_.thicknessMap,t(_.thicknessMap,m.thicknessMapTransform)),m.attenuationDistance.value=_.attenuationDistance,m.attenuationColor.value.copy(_.attenuationColor)),_.anisotropy>0&&(m.anisotropyVector.value.set(_.anisotropy*Math.cos(_.anisotropyRotation),_.anisotropy*Math.sin(_.anisotropyRotation)),_.anisotropyMap&&(m.anisotropyMap.value=_.anisotropyMap,t(_.anisotropyMap,m.anisotropyMapTransform))),m.specularIntensity.value=_.specularIntensity,m.specularColor.value.copy(_.specularColor),_.specularColorMap&&(m.specularColorMap.value=_.specularColorMap,t(_.specularColorMap,m.specularColorMapTransform)),_.specularIntensityMap&&(m.specularIntensityMap.value=_.specularIntensityMap,t(_.specularIntensityMap,m.specularIntensityMapTransform))}function g(m,_){_.matcap&&(m.matcap.value=_.matcap)}function x(m,_){const M=e.get(_).light;m.referencePosition.value.setFromMatrixPosition(M.matrixWorld),m.nearDistance.value=M.shadow.camera.near,m.farDistance.value=M.shadow.camera.far}return{refreshFogUniforms:i,refreshMaterialUniforms:r}}function UT(n,e,t,i){let r={},s={};function a(M,T){const S=T.program;i.uniformBlockBinding(M,S,r[M.id])}function o(M,T){let S=r[M.id];S===void 0&&(g(M),S=l(M),r[M.id]=S,M.addEventListener("dispose",m));const R=T.program;i.updateUBOMapping(M,R);const E=e.render.frame;s[M.id]!==E&&(u(M),s[M.id]=E)}function l(M){const T=n.createBuffer(),S=M.__size,R=M.usage;return n.bindBuffer(n.UNIFORM_BUFFER,T),n.bufferData(n.UNIFORM_BUFFER,S,R),n.bindBuffer(n.UNIFORM_BUFFER,null),T}function u(M){const T=r[M.id],S=M.uniforms,R=M.__cache;n.bindBuffer(n.UNIFORM_BUFFER,T);for(let E=0,v=S.length;E<v;E++){const y=S[E];if(Array.isArray(y))for(let C=0,w=y.length;C<w;C++)f(y[C],E,C,R);else f(y,E,0,R)}n.bindBuffer(n.UNIFORM_BUFFER,null)}function f(M,T,S,R){if(h(M,T,S,R)===!0){const E=M.__offset,v=M.value;if(Array.isArray(v)){let y=0;for(let C=0;C<v.length;C++){const w=v[C],A=x(w,!0);d(w,M.__data,y),y+=A.storage/Float32Array.BYTES_PER_ELEMENT}}else d(v,M.__data,0);n.bufferSubData(n.UNIFORM_BUFFER,E,M.__data)}}function d(M,T,S){typeof M=="number"||typeof M=="boolean"?T[S]=M:M.isMatrix3?(T[S]=M.elements[0],T[S+1]=M.elements[1],T[S+2]=M.elements[2],T[S+3]=0,T[S+4]=M.elements[3],T[S+5]=M.elements[4],T[S+6]=M.elements[5],T[S+7]=0,T[S+8]=M.elements[6],T[S+9]=M.elements[7],T[S+10]=M.elements[8],T[S+11]=0):ArrayBuffer.isView(M)?T.set(M.subarray(0,T.length-S),S):M.toArray(T,S)}function h(M,T,S,R){const E=M.value,v=T+"_"+S;if(Array.isArray(E)){R[v]===void 0&&(R[v]=[]);const y=R[v];let C=!1;for(let w=0;w<E.length;w++)p(E[w],y,w)===!0&&(C=!0);return C}return p(E,R,v)}function p(M,T,S){if(T[S]===void 0)return typeof M=="number"||typeof M=="boolean"?T[S]=M:ArrayBuffer.isView(M)?T[S]=M.slice():T[S]=M.clone(),!0;{const R=T[S];if(typeof M=="number"||typeof M=="boolean"){if(R!==M)return T[S]=M,!0}else{if(ArrayBuffer.isView(M))return!0;if(R.equals(M)===!1)return R.copy(M),!0}}return!1}function g(M){const T=M.uniforms;let S=0;const R=16;for(let v=0,y=T.length;v<y;v++){const C=Array.isArray(T[v])?T[v]:[T[v]];for(let w=0,A=C.length;w<A;w++){const U=C[w],P=Array.isArray(U.value)?U.value:[U.value],N=Array.isArray(T[v])||Array.isArray(U.value);let k=S;for(let B=0,ne=P.length;B<ne;B++){const K=P[B],j=x(K,N),de=S%R,xe=de%j.boundary,pe=de+xe;S+=xe,pe!==0&&R-pe<j.storage&&(S+=R-pe),B===0&&(k=S),S+=j.storage}const W=U.type==="int"?Int32Array:U.type==="uint"?Uint32Array:Float32Array;U.__data=new W((S-k)/Float32Array.BYTES_PER_ELEMENT),U.__offset=k}}const E=S%R;return E>0&&(S+=R-E),M.__size=S,M.__cache={},this}function x(M,T){const S={boundary:0,storage:0};return typeof M=="number"||typeof M=="boolean"?(S.boundary=4,S.storage=4):M.isVector2?(S.boundary=8,S.storage=8):M.isVector3||M.isColor?(S.boundary=16,S.storage=12):M.isVector4?(S.boundary=16,S.storage=16):M.isMatrix3?(S.boundary=16,S.storage=48):M.isMatrix4?(S.boundary=16,S.storage=64):M.isTexture?wt("WebGLRenderer: Texture samplers can not be part of an uniforms group."):ArrayBuffer.isView(M)?(S.boundary=16,S.storage=M.byteLength):wt("WebGLRenderer: Unsupported uniform value type.",M),T===!0&&(S.boundary=16,S.storage=Math.ceil(S.storage/16)*16),S}function m(M){const T=M.target;T.removeEventListener("dispose",m),n.deleteBuffer(r[T.id]),delete r[T.id],delete s[T.id]}function _(){for(const M in r)n.deleteBuffer(r[M]);r={},s={}}return{bind:a,update:o,dispose:_}}const OT=new Uint16Array([12469,15057,12620,14925,13266,14620,13807,14376,14323,13990,14545,13625,14713,13328,14840,12882,14931,12528,14996,12233,15039,11829,15066,11525,15080,11295,15085,10976,15082,10705,15073,10495,13880,14564,13898,14542,13977,14430,14158,14124,14393,13732,14556,13410,14702,12996,14814,12596,14891,12291,14937,11834,14957,11489,14958,11194,14943,10803,14921,10506,14893,10278,14858,9960,14484,14039,14487,14025,14499,13941,14524,13740,14574,13468,14654,13106,14743,12678,14818,12344,14867,11893,14889,11509,14893,11180,14881,10751,14852,10428,14812,10128,14765,9754,14712,9466,14764,13480,14764,13475,14766,13440,14766,13347,14769,13070,14786,12713,14816,12387,14844,11957,14860,11549,14868,11215,14855,10751,14825,10403,14782,10044,14729,9651,14666,9352,14599,9029,14967,12835,14966,12831,14963,12804,14954,12723,14936,12564,14917,12347,14900,11958,14886,11569,14878,11247,14859,10765,14828,10401,14784,10011,14727,9600,14660,9289,14586,8893,14508,8533,15111,12234,15110,12234,15104,12216,15092,12156,15067,12010,15028,11776,14981,11500,14942,11205,14902,10752,14861,10393,14812,9991,14752,9570,14682,9252,14603,8808,14519,8445,14431,8145,15209,11449,15208,11451,15202,11451,15190,11438,15163,11384,15117,11274,15055,10979,14994,10648,14932,10343,14871,9936,14803,9532,14729,9218,14645,8742,14556,8381,14461,8020,14365,7603,15273,10603,15272,10607,15267,10619,15256,10631,15231,10614,15182,10535,15118,10389,15042,10167,14963,9787,14883,9447,14800,9115,14710,8665,14615,8318,14514,7911,14411,7507,14279,7198,15314,9675,15313,9683,15309,9712,15298,9759,15277,9797,15229,9773,15166,9668,15084,9487,14995,9274,14898,8910,14800,8539,14697,8234,14590,7790,14479,7409,14367,7067,14178,6621,15337,8619,15337,8631,15333,8677,15325,8769,15305,8871,15264,8940,15202,8909,15119,8775,15022,8565,14916,8328,14804,8009,14688,7614,14569,7287,14448,6888,14321,6483,14088,6171,15350,7402,15350,7419,15347,7480,15340,7613,15322,7804,15287,7973,15229,8057,15148,8012,15046,7846,14933,7611,14810,7357,14682,7069,14552,6656,14421,6316,14251,5948,14007,5528,15356,5942,15356,5977,15353,6119,15348,6294,15332,6551,15302,6824,15249,7044,15171,7122,15070,7050,14949,6861,14818,6611,14679,6349,14538,6067,14398,5651,14189,5311,13935,4958,15359,4123,15359,4153,15356,4296,15353,4646,15338,5160,15311,5508,15263,5829,15188,6042,15088,6094,14966,6001,14826,5796,14678,5543,14527,5287,14377,4985,14133,4586,13869,4257,15360,1563,15360,1642,15358,2076,15354,2636,15341,3350,15317,4019,15273,4429,15203,4732,15105,4911,14981,4932,14836,4818,14679,4621,14517,4386,14359,4156,14083,3795,13808,3437,15360,122,15360,137,15358,285,15355,636,15344,1274,15322,2177,15281,2765,15215,3223,15120,3451,14995,3569,14846,3567,14681,3466,14511,3305,14344,3121,14037,2800,13753,2467,15360,0,15360,1,15359,21,15355,89,15346,253,15325,479,15287,796,15225,1148,15133,1492,15008,1749,14856,1882,14685,1886,14506,1783,14324,1608,13996,1398,13702,1183]);let ir=null;function kT(){return ir===null&&(ir=new s0(OT,16,16,Qs,yr),ir.name="DFG_LUT",ir.minFilter=hi,ir.magFilter=hi,ir.wrapS=Ir,ir.wrapT=Ir,ir.generateMipmaps=!1,ir.needsUpdate=!0),ir}class FT{constructor(e={}){const{canvas:t=xM(),context:i=null,depth:r=!0,stencil:s=!1,alpha:a=!1,antialias:o=!1,premultipliedAlpha:l=!0,preserveDrawingBuffer:u=!1,powerPreference:f="default",failIfMajorPerformanceCaveat:d=!1,reversedDepthBuffer:h=!1,outputBufferType:p=Si}=e;this.isWebGLRenderer=!0;let g;if(i!==null){if(typeof WebGLRenderingContext<"u"&&i instanceof WebGLRenderingContext)throw new Error("THREE.WebGLRenderer: WebGL 1 is not supported since r163.");g=i.getContextAttributes().alpha}else g=a;const x=p,m=new Set([Fd,kd,Od]),_=new Set([Si,xr,Bo,Ba,Id,Dd]),M=new Uint32Array(4),T=new Int32Array(4),S={textures:[],min:[],max:[],resolution:[],intensity:[]};let R=null,E=null;const v=[],y=[];let C=null;this.domElement=t,this.debug={checkShaderErrors:!0,diagnostics:{keywords:!1},onShaderError:null},this.autoClear=!0,this.autoClearColor=!0,this.autoClearDepth=!0,this.autoClearStencil=!0,this.sortObjects=!0,this.clippingPlanes=[],this.localClippingEnabled=!1,this.toneMapping=zr,this.toneMappingExposure=1,this.transmissionResolutionScale=1;const w=this;let A=!1,U=null,P=null,N=null,k=null;this._outputColorSpace=yi;let W=0,B=0,ne=null,K=-1,j=null;const de=new cn,xe=new cn;let pe=null;const ee=new Pt(0);let ve=0,Me=t.width,re=t.height,V=1,se=null,Q=null;const ae=new cn(0,0,Me,re),Y=new cn(0,0,Me,re);let te=!1;const O=new Ho,q=new Bd;let ie=!1,Se=!1;const ye=new Yt,H=new he,X=new cn,ge={background:null,fog:null,environment:null,overrideMaterial:null,isScene:!0};let le=!1;function ue(){return ne===null?V:1}let F=i;function Ne(D,fe){return t.getContext(D,fe)}let Pe,Ie,be,Qe,Je,$e,I,b,$,we,Re,Be,Ve,De,Ee,Ge,ze,J,Le,Xe,Ye,Oe,We;try{const D={alpha:!0,depth:r,stencil:s,antialias:o,premultipliedAlpha:l,preserveDrawingBuffer:u,powerPreference:f,failIfMajorPerformanceCaveat:d};if("setAttribute"in t&&t.setAttribute("data-engine",`three.js r${Rd}`),t.addEventListener("webglcontextlost",Tt,!1),t.addEventListener("webglcontextrestored",mt,!1),t.addEventListener("webglcontextcreationerror",nt,!1),F===null){const fe="webgl2";if(F=Ne(fe,D),F===null)throw Ne(fe)?new Error("THREE.WebGLRenderer: Error creating WebGL context with your selected attributes."):new Error("THREE.WebGLRenderer: Error creating WebGL context.")}rt()}catch(D){throw t.removeEventListener("webglcontextlost",Tt,!1),t.removeEventListener("webglcontextrestored",mt,!1),t.removeEventListener("webglcontextcreationerror",nt,!1),zt("WebGLRenderer: "+D.message),D}function rt(){Pe=new G2(F),Pe.init(),Ye=new RT(F,Pe),Ie=new P2(F,Pe,e,Ye),be=new TT(F,Pe),Ie.reversedDepthBuffer&&h&&be.buffers.depth.setReversed(!0),P=F.createFramebuffer(),N=F.createFramebuffer(),k=F.createFramebuffer(),Qe=new W2(F),Je=new dT,$e=new AT(F,Pe,be,Je,Ie,Ye,Qe),I=new B2(w),b=new HS(F),Oe=new R2(F,b),$=new H2(F,b,Qe,Oe),we=new q2(F,$,b,Oe,Qe),J=new X2(F,Ie,$e),Ee=new L2(Je),Re=new fT(w,I,Pe,Ie,Oe,Ee),Be=new DT(w,Je),Ve=new pT,De=new yT(Pe),ze=new A2(w,I,be,we,g,l),Ge=new ET(w,we,Ie),We=new UT(F,Qe,Ie,be),Le=new C2(F,Pe,Qe),Xe=new V2(F,Pe,Qe),Qe.programs=Re.programs,w.capabilities=Ie,w.extensions=Pe,w.properties=Je,w.renderLists=Ve,w.shadowMap=Ge,w.state=be,w.info=Qe}x!==Si&&(C=new J2(x,t.width,t.height,o,r,s));const qe=new NT(w,F);this.xr=qe,this.getContext=function(){return F},this.getContextAttributes=function(){return F.getContextAttributes()},this.forceContextLoss=function(){const D=Pe.get("WEBGL_lose_context");D&&D.loseContext()},this.forceContextRestore=function(){const D=Pe.get("WEBGL_lose_context");D&&D.restoreContext()},this.getPixelRatio=function(){return V},this.setPixelRatio=function(D){D===void 0||D===V||(V=D,this.setSize(Me,re,!1))},this.getSize=function(D){return D.set(Me,re)},this.setSize=function(D,fe,Ue=!0){if(qe.isPresenting){wt("WebGLRenderer: Can't change size while VR device is presenting.");return}Me=D,re=fe,t.width=Math.floor(D*V),t.height=Math.floor(fe*V),Ue===!0&&(t.style.width=D+"px",t.style.height=fe+"px"),C!==null&&C.setSize(t.width,t.height),this.setViewport(0,0,D,fe)},this.getDrawingBufferSize=function(D){return D.set(Me*V,re*V).floor()},this.setDrawingBufferSize=function(D,fe,Ue){Me=D,re=fe,V=Ue,t.width=Math.floor(D*Ue),t.height=Math.floor(fe*Ue),C!==null&&C.setSize(t.width,t.height),this.setViewport(0,0,D,fe)},this.setEffects=function(D){if(x===Si){zt("WebGLRenderer: setEffects() requires outputBufferType set to HalfFloatType or FloatType.");return}if(D){for(let fe=0;fe<D.length;fe++)if(D[fe].isOutputPass===!0){wt("WebGLRenderer: OutputPass is not needed in setEffects(). Tone mapping and color space conversion are applied automatically.");break}}C.setEffects(D||[])},this.getCurrentViewport=function(D){return D.copy(de)},this.getViewport=function(D){return D.copy(ae)},this.setViewport=function(D,fe,Ue,Ae){D.isVector4?ae.set(D.x,D.y,D.z,D.w):ae.set(D,fe,Ue,Ae),be.viewport(de.copy(ae).multiplyScalar(ue()).round())},this.getScissor=function(D){return D.copy(Y)},this.setScissor=function(D,fe,Ue,Ae){D.isVector4?Y.set(D.x,D.y,D.z,D.w):Y.set(D,fe,Ue,Ae),be.scissor(xe.copy(Y).multiplyScalar(ue()).round())},this.getScissorTest=function(){return te},this.setScissorTest=function(D){be.setScissorTest(te=D)},this.setOpaqueSort=function(D){se=D},this.setTransparentSort=function(D){Q=D},this.getClearColor=function(D){return D.copy(ze.getClearColor())},this.setClearColor=function(){ze.setClearColor(...arguments)},this.getClearAlpha=function(){return ze.getClearAlpha()},this.setClearAlpha=function(){ze.setClearAlpha(...arguments)},this.clear=function(D=!0,fe=!0,Ue=!0){let Ae=0;if(D){let Ce=!1;if(ne!==null){const je=ne.texture.format;Ce=m.has(je)}if(Ce){const je=ne.texture.type,ct=_.has(je),et=ze.getClearColor(),at=ze.getClearAlpha(),gt=et.r,bt=et.g,Dt=et.b;ct?(M[0]=gt,M[1]=bt,M[2]=Dt,M[3]=at,F.clearBufferuiv(F.COLOR,0,M)):(T[0]=gt,T[1]=bt,T[2]=Dt,T[3]=at,F.clearBufferiv(F.COLOR,0,T))}else Ae|=F.COLOR_BUFFER_BIT}fe&&(Ae|=F.DEPTH_BUFFER_BIT,this.state.buffers.depth.setMask(!0)),Ue&&(Ae|=F.STENCIL_BUFFER_BIT,this.state.buffers.stencil.setMask(4294967295)),Ae!==0&&F.clear(Ae)},this.clearColor=function(){this.clear(!0,!1,!1)},this.clearDepth=function(){this.clear(!1,!0,!1)},this.clearStencil=function(){this.clear(!1,!1,!0)},this.setNodesHandler=function(D){D.setRenderer(this),U=D},this.dispose=function(){t.removeEventListener("webglcontextlost",Tt,!1),t.removeEventListener("webglcontextrestored",mt,!1),t.removeEventListener("webglcontextcreationerror",nt,!1),C!==null&&C.dispose(),ze.dispose(),Ve.dispose(),De.dispose(),$e.dispose(),Je.dispose(),I.dispose(),we.dispose(),$.dispose(),Oe.dispose(),We.dispose(),Re.dispose(),qe.dispose(),qe.removeEventListener("sessionstart",jd),qe.removeEventListener("sessionend",eh),As.stop()};function Tt(D){D.preventDefault(),yc("WebGLRenderer: Context Lost."),A=!0}function mt(){yc("WebGLRenderer: Context Restored."),A=!1;const D=Qe.autoReset,fe=Ge.enabled,Ue=Ge.autoUpdate,Ae=Ge.needsUpdate,Ce=Ge.type;rt(),Qe.autoReset=D,Ge.enabled=fe,Ge.autoUpdate=Ue,Ge.needsUpdate=Ae,Ge.type=Ce}function nt(D){zt("WebGLRenderer: A WebGL context could not be created. Reason: ",D.statusMessage)}function At(D){const fe=D.target;fe.removeEventListener("dispose",At),_n(fe)}function _n(D){Fi(D),Je.remove(D)}function Fi(D){const fe=Je.get(D).programs;fe!==void 0&&(fe.forEach(function(Ue){Re.releaseProgram(Ue)}),(D.isShaderMaterial||D.isNodeMaterial)&&Re.releaseShaderCache(D))}this.renderBufferDirect=function(D,fe,Ue,Ae,Ce,je){fe===null&&(fe=ge);const ct=Ce.isMesh&&Ce.matrixWorld.determinantAffine()<0,et=Q0(D,fe,Ue,Ae,Ce);be.setMaterial(Ae,ct);let at=Ue.index,gt=1;if(Ae.wireframe===!0){if(at=$.getWireframeAttribute(Ue),at===void 0)return;gt=2}const bt=Ue.drawRange,Dt=Ue.attributes.position;let dt=bt.start*gt,Lt=(bt.start+bt.count)*gt;je!==null&&(dt=Math.max(dt,je.start*gt),Lt=Math.min(Lt,(je.start+je.count)*gt)),at!==null?(dt=Math.max(dt,0),Lt=Math.min(Lt,at.count)):Dt!=null&&(dt=Math.max(dt,0),Lt=Math.min(Lt,Dt.count));const dn=Lt-dt;if(dn<0||dn===1/0)return;Oe.setup(Ce,Ae,et,Ue,at);let en,Qt=Le;if(at!==null&&(en=b.get(at),Qt=Xe,Qt.setIndex(en)),Ce.isMesh)Ae.wireframe===!0?(be.setLineWidth(Ae.wireframeLinewidth*ue()),Qt.setMode(F.LINES)):Qt.setMode(F.TRIANGLES);else if(Ce.isLine){let On=Ae.linewidth;On===void 0&&(On=1),be.setLineWidth(On*ue()),Ce.isLineSegments?Qt.setMode(F.LINES):Ce.isLineLoop?Qt.setMode(F.LINE_LOOP):Qt.setMode(F.LINE_STRIP)}else Ce.isPoints?Qt.setMode(F.POINTS):Ce.isSprite&&Qt.setMode(F.TRIANGLES);if(Ce.isBatchedMesh)if(Pe.get("WEBGL_multi_draw"))Qt.renderMultiDraw(Ce._multiDrawStarts,Ce._multiDrawCounts,Ce._multiDrawCount);else{const On=Ce._multiDrawStarts,ut=Ce._multiDrawCounts,Kn=Ce._multiDrawCount,Wt=at?b.get(at).bytesPerElement:1,Rs=Je.get(Ae).currentProgram.getUniforms();for(let kn=0;kn<Kn;kn++)Rs.setValue(F,"_gl_DrawID",kn),Qt.render(On[kn]/Wt,ut[kn])}else if(Ce.isInstancedMesh)Qt.renderInstances(dt,dn,Ce.count);else if(Ue.isInstancedBufferGeometry){const On=Ue._maxInstanceCount!==void 0?Ue._maxInstanceCount:1/0,ut=Math.min(Ue.instanceCount,On);Qt.renderInstances(dt,dn,ut)}else Qt.render(dt,dn)};function $d(D,fe,Ue,Ae){U!==null&&D.isNodeMaterial&&U.setObject(Ae,D),ie===!0&&Ee.setState(D,Ue,!1),D.transparent===!0&&D.side===di&&D.forceSinglePass===!1?(D.side=ai,D.needsUpdate=!0,to(D,fe,Ae),D.side=Zs,D.needsUpdate=!0,to(D,fe,Ae),D.side=di):to(D,fe,Ae)}this.compile=function(D,fe,Ue=null){Ue===null&&(Ue=D),U!==null&&U.renderStart(D,fe,Ue),E=De.get(Ue),E.init(fe),y.push(E),Ue.traverseVisible(function(Ce){Ce.isLight&&Ce.layers.test(fe.layers)&&(E.pushLight(Ce),Ce.castShadow&&E.pushShadow(Ce))}),D!==Ue&&D.traverseVisible(function(Ce){Ce.isLight&&Ce.layers.test(fe.layers)&&(E.pushLight(Ce),Ce.castShadow&&E.pushShadow(Ce))}),E.setupLights(),U!==null&&U.updateLights(E.state.lightsArray),Se=this.localClippingEnabled,ie=Ee.init(this.clippingPlanes,Se),ie===!0&&Ee.setGlobalState(this.clippingPlanes,fe),U!==null&&Ge.render(E.state.shadowsArray,Ue,fe);const Ae=new Set;return D.traverse(function(Ce){if(!(Ce.isMesh||Ce.isPoints||Ce.isLine||Ce.isSprite))return;const je=Ce.material;if(je)if(Array.isArray(je))for(let ct=0;ct<je.length;ct++){const et=je[ct];$d(et,Ue,fe,Ce),Ae.add(et)}else $d(je,Ue,fe,Ce),Ae.add(je)}),E=y.pop(),U!==null&&U.renderEnd(),Ae},this.compileAsync=function(D,fe,Ue=null){const Ae=this.compile(D,fe,Ue);return new Promise(Ce=>{function je(){if(Ae.forEach(function(ct){const at=Je.get(ct).currentProgram;(at===void 0||at.isReady())&&Ae.delete(ct)}),Ae.size===0){Ce(D);return}setTimeout(je,10)}Pe.get("KHR_parallel_shader_compile")!==null?je():setTimeout(je,10)})};let Gc=null;function Z0(D){Gc&&Gc(D)}function jd(){As.stop()}function eh(){As.start()}const As=new b0;As.setAnimationLoop(Z0),typeof self<"u"&&As.setContext(self),this.setAnimationLoop=function(D){Gc=D,qe.setAnimationLoop(D),D===null?As.stop():As.start()},qe.addEventListener("sessionstart",jd),qe.addEventListener("sessionend",eh),this.render=function(D,fe){if(fe!==void 0&&fe.isCamera!==!0){zt("WebGLRenderer.render: camera is not an instance of THREE.Camera.");return}if(A===!0)return;U!==null&&U.renderStart(D,fe);const Ue=qe.enabled===!0&&qe.isPresenting===!0,Ae=C!==null&&(ne===null||Ue)&&C.begin(w,ne);if(D.matrixWorldAutoUpdate===!0&&D.updateMatrixWorld(),fe.parent===null&&fe.matrixWorldAutoUpdate===!0&&fe.updateMatrixWorld(),qe.enabled===!0&&qe.isPresenting===!0&&(C===null||C.isCompositing()===!1)&&(qe.cameraAutoUpdate===!0&&qe.updateCamera(fe),fe=qe.getCamera()),D.isScene===!0&&D.onBeforeRender(w,D,fe,ne),E=De.get(D,y.length),E.init(fe),E.state.textureUnits=$e.getTextureUnits(),y.push(E),ye.multiplyMatrices(fe.projectionMatrix,fe.matrixWorldInverse),fe.isArrayCamera?q.setFromArrayCamera(fe):O.setFromProjectionMatrix(ye,Ji,fe.reversedDepth),Se=this.localClippingEnabled,ie=Ee.init(this.clippingPlanes,Se),R=Ve.get(D,v.length),R.init(),v.push(R),this.info.render.frame++,qe.enabled===!0&&qe.isPresenting===!0){const ct=w.xr.getDepthSensingMesh();ct!==null&&Hc(ct,fe,-1/0,w.sortObjects)}Hc(D,fe,0,w.sortObjects),R.finish(),U!==null&&U.updateLights(E.state.lightsArray),w.sortObjects===!0&&R.sort(se,Q),le=qe.enabled===!1||qe.isPresenting===!1||qe.hasDepthSensing()===!1,le&&ze.addToRenderList(R,D),this.info.autoReset===!0&&this.info.reset(),ie===!0&&Ee.beginShadows();const Ce=E.state.shadowsArray;if(Ge.render(Ce,D,fe),ie===!0&&Ee.endShadows(),(Ae&&C.hasRenderPass())===!1){const ct=R.opaque,et=R.transmissive;if(E.setupLights(),fe.isArrayCamera){const at=fe.cameras;if(et.length>0)for(let gt=0,bt=at.length;gt<bt;gt++){const Dt=at[gt];nh(ct,et,D,Dt)}le&&ze.render(D);for(let gt=0,bt=at.length;gt<bt;gt++){const Dt=at[gt];th(R,D,Dt,Dt.viewport)}}else et.length>0&&nh(ct,et,D,fe),le&&ze.render(D),th(R,D,fe)}ne!==null&&B===0&&($e.updateMultisampleRenderTarget(ne),$e.updateRenderTargetMipmap(ne)),Ae&&C.end(w),D.isScene===!0&&D.onAfterRender(w,D,fe),Oe.resetDefaultState(),K=-1,j=null,y.pop(),y.length>0?(E=y[y.length-1],$e.setTextureUnits(E.state.textureUnits),ie===!0&&Ee.setGlobalState(w.clippingPlanes,E.state.camera)):E=null,v.pop(),v.length>0?R=v[v.length-1]:R=null,U!==null&&U.renderEnd()};function Hc(D,fe,Ue,Ae){if(D.visible===!1)return;if(D.layers.test(fe.layers)){if(D.isGroup)Ue=D.renderOrder;else if(D.isLOD)D.autoUpdate===!0&&D.update(fe);else if(D.isLight)E.pushLight(D),D.castShadow&&E.pushShadow(D);else if(D.isSprite){const ct=fe.isArrayCamera?q:O;if(!D.frustumCulled||D.intersectsFrustum(ct)){Ae&&X.setFromMatrixPosition(D.matrixWorld).applyMatrix4(ye);const et=we.update(D),at=D.material;at.visible&&R.push(D,et,at,Ue,X.z,null,fe)}}else if(D.isMesh||D.isLine||D.isPoints){const ct=fe.isArrayCamera?q:O;if(!D.frustumCulled||D.intersectsFrustum(ct)){const et=we.update(D),at=D.material;if(Ae&&(D.boundingSphere!==void 0?(D.boundingSphere===null&&D.computeBoundingSphere(),X.copy(D.boundingSphere.center)):(et.boundingSphere===null&&et.computeBoundingSphere(),X.copy(et.boundingSphere.center)),X.applyMatrix4(D.matrixWorld).applyMatrix4(ye)),Array.isArray(at)){const gt=et.groups;for(let bt=0,Dt=gt.length;bt<Dt;bt++){const dt=gt[bt],Lt=at[dt.materialIndex];Lt&&Lt.visible&&R.push(D,et,Lt,Ue,X.z,dt,fe)}}else at.visible&&R.push(D,et,at,Ue,X.z,null,fe)}}}const je=D.children;for(let ct=0,et=je.length;ct<et;ct++)Hc(je[ct],fe,Ue,Ae)}function th(D,fe,Ue,Ae){const{opaque:Ce,transmissive:je,transparent:ct}=D;E.setupLightsView(Ue),ie===!0&&Ee.setGlobalState(w.clippingPlanes,Ue),Ae&&be.viewport(de.copy(Ae)),Ce.length>0&&nl(Ce,fe,Ue),je.length>0&&nl(je,fe,Ue),ct.length>0&&nl(ct,fe,Ue),be.buffers.depth.setTest(!0),be.buffers.depth.setMask(!0),be.buffers.color.setMask(!0),be.setPolygonOffset(!1)}function nh(D,fe,Ue,Ae){if((Ue.isScene===!0?Ue.overrideMaterial:null)!==null)return;if(E.state.transmissionRenderTarget[Ae.id]===void 0){const dt=Pe.has("EXT_color_buffer_half_float")||Pe.has("EXT_color_buffer_float");E.state.transmissionRenderTarget[Ae.id]=new pr(1,1,{generateMipmaps:!0,type:dt?yr:Si,minFilter:za,samples:Math.max(4,Ie.samples),stencilBuffer:s,resolveDepthBuffer:!1,resolveStencilBuffer:!1,storeMultisampledDepthBuffer:!1,storeMultisampledStencilBuffer:!1,colorSpace:Ot.workingColorSpace})}const je=E.state.transmissionRenderTarget[Ae.id],ct=Ae.viewport||de;je.setSize(ct.z*w.transmissionResolutionScale,ct.w*w.transmissionResolutionScale);const et=w.getRenderTarget(),at=w.getActiveCubeFace(),gt=w.getActiveMipmapLevel();w.setRenderTarget(je),w.getClearColor(ee),ve=w.getClearAlpha(),ve<1&&w.setClearColor(16777215,.5),w.clear(),le&&ze.render(Ue);const bt=w.toneMapping;w.toneMapping=zr;const Dt=Ae.viewport;if(Ae.viewport!==void 0&&(Ae.viewport=void 0),E.setupLightsView(Ae),ie===!0&&Ee.setGlobalState(w.clippingPlanes,Ae),nl(D,Ue,Ae),$e.updateMultisampleRenderTarget(je),$e.updateRenderTargetMipmap(je),Pe.has("WEBGL_multisampled_render_to_texture")===!1){let dt=!1;for(let Lt=0,dn=fe.length;Lt<dn;Lt++){const en=fe[Lt],{object:Qt,geometry:On,material:ut,group:Kn}=en;if(ut.side===di&&Qt.layers.test(Ae.layers)){const Wt=ut.side;ut.side=ai,ut.needsUpdate=!0,ih(Qt,Ue,Ae,On,ut,Kn),ut.side=Wt,ut.needsUpdate=!0,dt=!0}}dt===!0&&($e.updateMultisampleRenderTarget(je),$e.updateRenderTargetMipmap(je))}w.setRenderTarget(et,at,gt),w.setClearColor(ee,ve),Dt!==void 0&&(Ae.viewport=Dt),w.toneMapping=bt}function nl(D,fe,Ue){const Ae=fe.isScene===!0?fe.overrideMaterial:null;for(let Ce=0,je=D.length;Ce<je;Ce++){const ct=D[Ce],{object:et,geometry:at,group:gt}=ct;let bt=ct.material;bt.allowOverride===!0&&Ae!==null&&(bt=Ae),et.layers.test(Ue.layers)&&ih(et,fe,Ue,at,bt,gt)}}function ih(D,fe,Ue,Ae,Ce,je){U!==null&&Ce.isNodeMaterial&&U.setObject(D,Ce),D.onBeforeRender(w,fe,Ue,Ae,Ce,je),D.modelViewMatrix.multiplyMatrices(Ue.matrixWorldInverse,D.matrixWorld),D.normalMatrix.getNormalMatrix(D.modelViewMatrix),Ce.onBeforeRender(w,fe,Ue,Ae,D,je),Ce.transparent===!0&&Ce.side===di&&Ce.forceSinglePass===!1?(Ce.side=ai,Ce.needsUpdate=!0,w.renderBufferDirect(Ue,fe,Ae,Ce,D,je),Ce.side=Zs,Ce.needsUpdate=!0,w.renderBufferDirect(Ue,fe,Ae,Ce,D,je),Ce.side=di):w.renderBufferDirect(Ue,fe,Ae,Ce,D,je),D.onAfterRender(w,fe,Ue,Ae,Ce,je)}function rh(D){let fe=0;for(const Ue of D)Ue.texture!==null&&fe++;return fe}function to(D,fe,Ue){fe.isScene!==!0&&(fe=ge);const Ae=Je.get(D),Ce=E.state.lights,je=E.state.shadowsArray,ct=Ce.state.version,et=Re.getParameters(D,Ce.state,je,fe,Ue,E.state.lightProbeGridArray),at=Re.getProgramCacheKey(et);let gt=Ae.programs;Ae.environment=D.isMeshStandardMaterial||D.isMeshLambertMaterial||D.isMeshPhongMaterial?fe.environment:null,Ae.fog=fe.fog;const bt=D.isMeshStandardMaterial||D.isMeshLambertMaterial&&!D.envMap||D.isMeshPhongMaterial&&!D.envMap;Ae.envMap=I.get(D.envMap||Ae.environment,bt),Ae.envMapRotation=Ae.environment!==null&&D.envMap===null?fe.environmentRotation:D.envMapRotation,gt===void 0&&(D.addEventListener("dispose",At),gt=new Map,Ae.programs=gt,Ae.programVariants=new Map);let Dt=gt.get(at);if(Dt!==void 0){if(Ae.currentProgram===Dt&&Ae.lightsStateVersion===ct)return ah(D,et),Dt}else et.uniforms=Re.getUniforms(D),U!==null&&D.isNodeMaterial&&U.build(D,Ue,et),D.onBeforeCompile(et,w),Dt=Re.acquireProgram(et,at),gt.set(at,Dt),Ae.uniforms=et.uniforms;const dt=Ae.uniforms;return(!D.isShaderMaterial&&!D.isRawShaderMaterial||D.clipping===!0)&&(dt.clippingPlanes=Ee.uniform),ah(D,et),Ae.needsLights=j0(D),Ae.lightsStateVersion=ct,Ae.needsLights&&(dt.ambientLightColor.value=Ce.state.ambient,dt.sunLights.value=Ce.state.sun,dt.sunLightShadows.value=Ce.state.sunShadow,dt.directionalLights.value=Ce.state.directional,dt.directionalLightShadows.value=Ce.state.directionalShadow,dt.spotLights.value=Ce.state.spot,dt.spotLightShadows.value=Ce.state.spotShadow,dt.rectAreaLights.value=Ce.state.rectArea,dt.ltc_1.value=Ce.state.rectAreaLTC1,dt.ltc_2.value=Ce.state.rectAreaLTC2,dt.pointLights.value=Ce.state.point,dt.pointLightShadows.value=Ce.state.pointShadow,dt.hemisphereLights.value=Ce.state.hemi,dt.sunShadowMatrix.value=Ce.state.sunShadowMatrix,dt.sunShadowCascade.value=Ce.state.sunShadowCascade,dt.directionalShadowMatrix.value=Ce.state.directionalShadowMatrix,dt.spotLightMatrix.value=Ce.state.spotLightMatrix,dt.spotLightMap.value=Ce.state.spotLightMap,dt.pointShadowMatrix.value=Ce.state.pointShadowMatrix),Ae.numLightProbeGrids=rh(E.state.lightProbeGridArray),Ae.currentProgram=Dt,Ae.uniformsList=null,Dt}function K0(D,fe,Ue,Ae,Ce){const je=Je.get(D),ct=je.currentProgram.id+","+Ae+","+Ce;let et=je.programVariants.get(ct);return et===void 0?(et=to(D,fe,Ue),je.programVariants.set(ct,et)):(je.currentProgram=et,je.uniformsList=null,je.outputColorSpace=Ae,je.toneMapping=Ce),et}function sh(D){if(D.uniformsList===null){const fe=D.currentProgram.getUniforms();D.uniformsList=ec.seqWithValue(fe.seq,D.uniforms)}return D.uniformsList}function ah(D,fe){const Ue=Je.get(D);Ue.outputColorSpace=fe.outputColorSpace,Ue.batching=fe.batching,Ue.batchingColor=fe.batchingColor,Ue.instancing=fe.instancing,Ue.instancingColor=fe.instancingColor,Ue.instancingMorph=fe.instancingMorph,Ue.skinning=fe.skinning,Ue.morphTargets=fe.morphTargets,Ue.morphNormals=fe.morphNormals,Ue.morphColors=fe.morphColors,Ue.morphTargetsCount=fe.morphTargetsCount,Ue.numClippingPlanes=fe.numClippingPlanes,Ue.numIntersection=fe.numClipIntersection,Ue.vertexAlphas=fe.vertexAlphas,Ue.vertexTangents=fe.vertexTangents,Ue.toneMapping=fe.toneMapping}function Q0(D,fe,Ue,Ae,Ce){fe.isScene!==!0&&(fe=ge),$e.resetTextureUnits();const je=fe.fog,ct=Ae.isMeshStandardMaterial||Ae.isMeshLambertMaterial||Ae.isMeshPhongMaterial?fe.environment:null,et=ne===null?w.outputColorSpace:ne.isXRRenderTarget===!0?ne.texture.colorSpace:Ot.workingColorSpace,at=Ae.isMeshStandardMaterial||Ae.isMeshLambertMaterial&&!Ae.envMap||Ae.isMeshPhongMaterial&&!Ae.envMap,gt=I.get(Ae.envMap||ct,at),bt=Ae.vertexColors===!0&&!!Ue.attributes.color&&Ue.attributes.color.itemSize===4,Dt=!!Ue.attributes.tangent&&(!!Ae.normalMap||Ae.anisotropy>0),dt=!!Ue.morphAttributes.position,Lt=!!Ue.morphAttributes.normal,dn=!!Ue.morphAttributes.color;let en=zr;Ae.toneMapped&&(ne===null||ne.isXRRenderTarget===!0)&&(en=w.toneMapping);const Qt=Ue.morphAttributes.position||Ue.morphAttributes.normal||Ue.morphAttributes.color,On=Qt!==void 0?Qt.length:0,ut=Je.get(Ae),Kn=E.state.lights;if(ie===!0&&(Se===!0||D!==j)){const rn=D===j&&Ae.id===K;Ee.setState(Ae,D,rn)}let Wt=!1,Rs=!1;Ae.version===ut.__version?ut.needsLights&&ut.lightsStateVersion!==Kn.state.version||Ce.isBatchedMesh&&ut.batching===!1||!Ce.isBatchedMesh&&ut.batching===!0||Ce.isBatchedMesh&&ut.batchingColor===!0&&Ce._colorsTexture===null||Ce.isBatchedMesh&&ut.batchingColor===!1&&Ce._colorsTexture!==null||Ce.isInstancedMesh&&ut.instancing===!1||!Ce.isInstancedMesh&&ut.instancing===!0||Ce.isSkinnedMesh&&ut.skinning===!1||!Ce.isSkinnedMesh&&ut.skinning===!0||Ce.isInstancedMesh&&ut.instancingColor===!0&&Ce.instanceColor===null||Ce.isInstancedMesh&&ut.instancingColor===!1&&Ce.instanceColor!==null||Ce.isInstancedMesh&&ut.instancingMorph===!0&&Ce.morphTexture===null||Ce.isInstancedMesh&&ut.instancingMorph===!1&&Ce.morphTexture!==null||ut.envMap!==gt||Ae.fog===!0&&ut.fog!==je||ut.numClippingPlanes!==void 0&&(ut.numClippingPlanes!==Ee.numPlanes||ut.numIntersection!==Ee.numIntersection)||ut.vertexAlphas!==bt||ut.vertexTangents!==Dt||ut.morphTargets!==dt||ut.morphNormals!==Lt||ut.morphColors!==dn||ut.morphTargetsCount!==On||ut.numLightProbeGrids!==rh(E.state.lightProbeGridArray)?Wt=!0:(ut.outputColorSpace!==et||ut.toneMapping!==en)&&(Rs=!0):(Wt=!0,ut.__version=Ae.version);let kn=ut.currentProgram;(Wt===!0||Rs===!0)&&(kn=Rs===!0?K0(Ae,fe,Ce,et,en):to(Ae,fe,Ce),U&&Ae.isNodeMaterial&&U.onUpdateProgram(Ae,kn,ut));let il=!1,Qr=!1,Cs=!1;const Ft=kn.getUniforms(),Cn=ut.uniforms;if(be.useProgram(kn.program)&&(il=!0,Qr=!0,Cs=!0),Ae.id!==K&&(K=Ae.id,Qr=!0),il||j!==D){be.buffers.depth.getReversed()&&D.reversedDepth!==!0&&(D._reversedDepth=!0,D.updateProjectionMatrix()),Ft.setValue(F,"projectionMatrix",D.projectionMatrix),Ft.setValue(F,"viewMatrix",D.matrixWorldInverse);const wn=Ft.map.cameraPosition;wn!==void 0&&wn.setValue(F,H.setFromMatrixPosition(D.matrixWorld)),Ie.logarithmicDepthBuffer&&Ft.setValue(F,"logDepthBufFC",2/(Math.log(D.far+1)/Math.LN2)),(Ae.isMeshPhongMaterial||Ae.isMeshToonMaterial||Ae.isMeshLambertMaterial||Ae.isMeshBasicMaterial||Ae.isMeshStandardMaterial||Ae.isShaderMaterial)&&Ft.setValue(F,"isOrthographic",D.isOrthographicCamera===!0),j!==D&&(j=D,Qr=!0,Cs=!0)}if(ut.needsLights&&(Kn.state.sunShadowMap.length>0&&Ft.setValue(F,"sunShadowMap",Kn.state.sunShadowMap,$e),Kn.state.directionalShadowMap.length>0&&Ft.setValue(F,"directionalShadowMap",Kn.state.directionalShadowMap,$e),Kn.state.spotShadowMap.length>0&&Ft.setValue(F,"spotShadowMap",Kn.state.spotShadowMap,$e),Kn.state.pointShadowMap.length>0&&Ft.setValue(F,"pointShadowMap",Kn.state.pointShadowMap,$e)),Ce.isSkinnedMesh){Ft.setOptional(F,Ce,"bindMatrix"),Ft.setOptional(F,Ce,"bindMatrixInverse");const rn=Ce.skeleton;rn&&(rn.boneTexture===null&&rn.computeBoneTexture(),Ft.setValue(F,"boneTexture",rn.boneTexture,$e))}Ce.isBatchedMesh&&(Ft.setOptional(F,Ce,"batchingTexture"),Ft.setValue(F,"batchingTexture",Ce._matricesTexture,$e),Ft.setOptional(F,Ce,"batchingIdTexture"),Ft.setValue(F,"batchingIdTexture",Ce._indirectTexture,$e),Ft.setOptional(F,Ce,"batchingColorTexture"),Ce._colorsTexture!==null&&Ft.setValue(F,"batchingColorTexture",Ce._colorsTexture,$e));const zi=Ue.morphAttributes;if((zi.position!==void 0||zi.normal!==void 0||zi.color!==void 0)&&J.update(Ce,Ue,kn),(Qr||ut.receiveShadow!==Ce.receiveShadow)&&(ut.receiveShadow=Ce.receiveShadow,Ft.setValue(F,"receiveShadow",Ce.receiveShadow)),(Ae.isMeshStandardMaterial||Ae.isMeshLambertMaterial||Ae.isMeshPhongMaterial)&&Ae.envMap===null&&fe.environment!==null&&(Cn.envMapIntensity.value=fe.environmentIntensity),Cn.dfgLUT!==void 0&&(Cn.dfgLUT.value=kT()),Qr){if(Ft.setValue(F,"toneMappingExposure",w.toneMappingExposure),ut.needsLights&&$0(Cn,Cs),je&&Ae.fog===!0&&Be.refreshFogUniforms(Cn,je),Be.refreshMaterialUniforms(Cn,Ae,V,re,E.state.transmissionRenderTarget[D.id]),ut.needsLights&&ut.numLightProbeGrids>0){const rn=S;let wn=0;for(const er of E.state.lightProbeGridArray)er.texture!==null&&(rn.textures[wn]=er.texture,rn.min[wn]=er.boundingBox.min,rn.max[wn]=er.boundingBox.max,rn.resolution[wn]=er.resolution,rn.intensity[wn]=er.intensity,wn++);for(const er in rn)rn[er].length=wn;Cn.probesSH.value=rn.textures,Cn.probesMin.value=rn.min,Cn.probesMax.value=rn.max,Cn.probesResolution.value=rn.resolution,Cn.probesIntensity.value=rn.intensity}ec.upload(F,sh(ut),Cn,$e)}if(Ae.isShaderMaterial&&Ae.uniformsNeedUpdate===!0&&(ec.upload(F,sh(ut),Cn,$e),Ae.uniformsNeedUpdate=!1),Ae.isSpriteMaterial&&Ft.setValue(F,"center",Ce.center),Ft.setValue(F,"modelViewMatrix",Ce.modelViewMatrix),Ft.setValue(F,"normalMatrix",Ce.normalMatrix),Ft.setValue(F,"modelMatrix",Ce.matrixWorld),Ae.uniformsGroups!==void 0){const rn=Ae.uniformsGroups;for(let wn=0,er=rn.length;wn<er;wn++){const lh=rn[wn];We.update(lh,kn),We.bind(lh,kn)}}return kn}function $0(D,fe){D.ambientLightColor.needsUpdate=fe,D.sunLights.needsUpdate=fe,D.sunLightShadows.needsUpdate=fe,D.directionalLights.needsUpdate=fe,D.directionalLightShadows.needsUpdate=fe,D.pointLights.needsUpdate=fe,D.pointLightShadows.needsUpdate=fe,D.spotLights.needsUpdate=fe,D.spotLightShadows.needsUpdate=fe,D.rectAreaLights.needsUpdate=fe,D.hemisphereLights.needsUpdate=fe}function j0(D){return D.isMeshLambertMaterial||D.isMeshToonMaterial||D.isMeshPhongMaterial||D.isMeshStandardMaterial||D.isShadowMaterial||D.isShaderMaterial&&D.lights===!0}this.getActiveCubeFace=function(){return W},this.getActiveMipmapLevel=function(){return B},this.getRenderTarget=function(){return ne},this.setRenderTargetTextures=function(D,fe,Ue){const Ae=Je.get(D);Ae.__autoAllocateDepthBuffer=D.resolveDepthBuffer===!1,Ae.__autoAllocateDepthBuffer===!1&&(Ae.__useRenderToTexture=!1),Je.get(D.texture).__webglTexture=fe,Je.get(D.depthTexture).__webglTexture=Ae.__autoAllocateDepthBuffer?void 0:Ue,Ae.__hasExternalTextures=!0},this.setRenderTargetFramebuffer=function(D,fe){const Ue=Je.get(D);Ue.__webglFramebuffer=fe,Ue.__useDefaultFramebuffer=fe===void 0},this.setRenderTarget=function(D,fe=0,Ue=0){ne=D,W=fe,B=Ue;let Ae=null,Ce=!1,je=!1;if(D){const et=Je.get(D);if(et.__useDefaultFramebuffer!==void 0){be.bindFramebuffer(F.FRAMEBUFFER,et.__webglFramebuffer),de.copy(D.viewport),xe.copy(D.scissor),pe=D.scissorTest,be.viewport(de),be.scissor(xe),be.setScissorTest(pe),K=-1;return}else if(et.__webglFramebuffer===void 0)$e.setupRenderTarget(D);else if(et.__hasExternalTextures)$e.rebindTextures(D,Je.get(D.texture).__webglTexture,Je.get(D.depthTexture).__webglTexture);else if(D.depthBuffer){const bt=D.depthTexture;if(et.__boundDepthTexture!==bt){if(bt!==null&&Je.has(bt)&&(D.width!==bt.image.width||D.height!==bt.image.height))throw new Error("THREE.WebGLRenderer: Attached DepthTexture is initialized to the incorrect size.");$e.setupDepthRenderbuffer(D)}}const at=D.texture;(at.isData3DTexture||at.isDataArrayTexture||at.isCompressedArrayTexture)&&(je=!0);const gt=Je.get(D).__webglFramebuffer;D.isWebGLCubeRenderTarget?(Array.isArray(gt[fe])?Ae=gt[fe][Ue]:Ae=gt[fe],Ce=!0):D.samples>0&&$e.useMultisampledRTT(D)===!1?Ae=Je.get(D).__webglMultisampledFramebuffer:Array.isArray(gt)?Ae=gt[Ue]:Ae=gt,de.copy(D.viewport),xe.copy(D.scissor),pe=D.scissorTest}else de.copy(ae).multiplyScalar(V).round(),xe.copy(Y).multiplyScalar(V).round(),pe=te;if(Ue!==0&&(Ae=P),be.bindFramebuffer(F.FRAMEBUFFER,Ae)&&be.drawBuffers(D,Ae),be.viewport(de),be.scissor(xe),be.setScissorTest(pe),Ce){const et=Je.get(D.texture);F.framebufferTexture2D(F.FRAMEBUFFER,F.COLOR_ATTACHMENT0,F.TEXTURE_CUBE_MAP_POSITIVE_X+fe,et.__webglTexture,Ue)}else if(je){const et=fe;for(let at=0;at<D.textures.length;at++){const gt=Je.get(D.textures[at]);F.framebufferTextureLayer(F.FRAMEBUFFER,F.COLOR_ATTACHMENT0+at,gt.__webglTexture,Ue,et)}}else if(D!==null&&Ue!==0){const et=Je.get(D.texture);F.framebufferTexture2D(F.FRAMEBUFFER,F.COLOR_ATTACHMENT0,F.TEXTURE_2D,et.__webglTexture,Ue)}K=-1};function oh(D){const fe=Je.get(D);return(fe.__readFormat!==D.format||fe.__readType!==D.type)&&(fe.__readFormat=D.format,fe.__readType=D.type,fe.__formatReadable=Ie.textureFormatReadable(D.format),fe.__typeReadable=Ie.textureTypeReadable(D.type)),fe}this.readRenderTargetPixels=function(D,fe,Ue,Ae,Ce,je,ct,et=0){if(!(D&&D.isWebGLRenderTarget)){zt("WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");return}let at=Je.get(D).__webglFramebuffer;if(D.isWebGLCubeRenderTarget&&ct!==void 0&&(at=at[ct]),Array.isArray(at)&&(at=at[0]),at){const gt=be.getBoundFramebuffer(F.READ_FRAMEBUFFER);be.bindFramebuffer(F.READ_FRAMEBUFFER,at);try{const bt=D.textures[et],Dt=bt.format,dt=bt.type;D.textures.length>1&&F.readBuffer(F.COLOR_ATTACHMENT0+et);const Lt=oh(bt);if(Lt.__formatReadable===!1){zt("WebGLRenderer.readRenderTargetPixels: renderTarget is not in RGBA or implementation defined format.");return}if(Lt.__typeReadable===!1){zt("WebGLRenderer.readRenderTargetPixels: renderTarget is not in UnsignedByteType or implementation defined type.");return}fe>=0&&fe<=D.width-Ae&&Ue>=0&&Ue<=D.height-Ce&&F.readPixels(fe,Ue,Ae,Ce,Ye.convert(Dt),Ye.convert(dt),je)}finally{be.bindFramebuffer(F.READ_FRAMEBUFFER,gt)}}},this.readRenderTargetPixelsAsync=async function(D,fe,Ue,Ae,Ce,je,ct,et=0){if(!(D&&D.isWebGLRenderTarget))throw new Error("THREE.WebGLRenderer.readRenderTargetPixels: renderTarget is not THREE.WebGLRenderTarget.");let at=Je.get(D).__webglFramebuffer;if(D.isWebGLCubeRenderTarget&&ct!==void 0&&(at=at[ct]),Array.isArray(at)&&(at=at[0]),at)if(fe>=0&&fe<=D.width-Ae&&Ue>=0&&Ue<=D.height-Ce){const gt=be.getBoundFramebuffer(F.READ_FRAMEBUFFER);be.bindFramebuffer(F.READ_FRAMEBUFFER,at);const bt=D.textures[et],Dt=bt.format,dt=bt.type;D.textures.length>1&&F.readBuffer(F.COLOR_ATTACHMENT0+et);const Lt=oh(bt);if(Lt.__formatReadable===!1)throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in RGBA or implementation defined format.");if(Lt.__typeReadable===!1)throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: renderTarget is not in UnsignedByteType or implementation defined type.");const dn=F.createBuffer();F.bindBuffer(F.PIXEL_PACK_BUFFER,dn),F.bufferData(F.PIXEL_PACK_BUFFER,je.byteLength,F.STREAM_READ),F.readPixels(fe,Ue,Ae,Ce,Ye.convert(Dt),Ye.convert(dt),0),F.bindBuffer(F.PIXEL_PACK_BUFFER,null),be.bindFramebuffer(F.READ_FRAMEBUFFER,gt);const en=F.fenceSync(F.SYNC_GPU_COMMANDS_COMPLETE,0);return F.flush(),await yM(F,en,4),F.bindBuffer(F.PIXEL_PACK_BUFFER,dn),F.getBufferSubData(F.PIXEL_PACK_BUFFER,0,je),F.bindBuffer(F.PIXEL_PACK_BUFFER,null),F.deleteBuffer(dn),F.deleteSync(en),je}else throw new Error("THREE.WebGLRenderer.readRenderTargetPixelsAsync: requested read bounds are out of range.")},this.copyFramebufferToTexture=function(D,fe=null,Ue=0){const Ae=Math.pow(2,-Ue),Ce=Math.floor(D.image.width*Ae),je=Math.floor(D.image.height*Ae),ct=fe!==null?fe.x:0,et=fe!==null?fe.y:0;$e.setTexture2D(D,0),be.activeTexture(F.TEXTURE0),F.copyTexSubImage2D(F.TEXTURE_2D,Ue,0,0,ct,et,Ce,je),be.unbindTexture()},this.copyTextureToTexture=function(D,fe,Ue=null,Ae=null,Ce=0,je=0){let ct,et,at,gt,bt,Dt,dt,Lt,dn;const en=D.isCompressedTexture?D.mipmaps[je]:D.image;if(Ue!==null)ct=Ue.max.x-Ue.min.x,et=Ue.max.y-Ue.min.y,at=Ue.isBox3?Ue.max.z-Ue.min.z:1,gt=Ue.min.x,bt=Ue.min.y,Dt=Ue.isBox3?Ue.min.z:0;else{const Ft=Math.pow(2,-Ce);ct=Math.floor(D.width*Ft),et=Math.floor(D.height*Ft),D.isDataArrayTexture?at=en.depth:D.isData3DTexture?at=Math.floor(en.depth*Ft):at=1,gt=0,bt=0,Dt=0}Ae!==null?(dt=Ae.x,Lt=Ae.y,dn=Ae.z):(dt=0,Lt=0,dn=0);const Qt=Ye.convert(fe.format),On=Ye.convert(fe.type);let ut;fe.isData3DTexture?($e.setTexture3D(fe,0),ut=F.TEXTURE_3D):fe.isDataArrayTexture||fe.isCompressedArrayTexture?($e.setTexture2DArray(fe,0),ut=F.TEXTURE_2D_ARRAY):($e.setTexture2D(fe,0),ut=F.TEXTURE_2D),be.activeTexture(F.TEXTURE0),be.pixelStorei(F.UNPACK_FLIP_Y_WEBGL,fe.flipY),be.pixelStorei(F.UNPACK_PREMULTIPLY_ALPHA_WEBGL,fe.premultiplyAlpha),be.pixelStorei(F.UNPACK_ALIGNMENT,fe.unpackAlignment);const Kn=be.getParameter(F.UNPACK_ROW_LENGTH),Wt=be.getParameter(F.UNPACK_IMAGE_HEIGHT),Rs=be.getParameter(F.UNPACK_SKIP_PIXELS),kn=be.getParameter(F.UNPACK_SKIP_ROWS),il=be.getParameter(F.UNPACK_SKIP_IMAGES);be.pixelStorei(F.UNPACK_ROW_LENGTH,en.width),be.pixelStorei(F.UNPACK_IMAGE_HEIGHT,en.height),be.pixelStorei(F.UNPACK_SKIP_PIXELS,gt),be.pixelStorei(F.UNPACK_SKIP_ROWS,bt),be.pixelStorei(F.UNPACK_SKIP_IMAGES,Dt);const Qr=D.isDataArrayTexture||D.isData3DTexture,Cs=fe.isDataArrayTexture||fe.isData3DTexture;if(D.isDepthTexture){const Ft=Je.get(D),Cn=Je.get(fe),zi=Je.get(Ft.__renderTarget),rn=Je.get(Cn.__renderTarget);be.bindFramebuffer(F.READ_FRAMEBUFFER,zi.__webglFramebuffer),be.bindFramebuffer(F.DRAW_FRAMEBUFFER,rn.__webglFramebuffer);for(let wn=0;wn<at;wn++)Qr&&(F.framebufferTextureLayer(F.READ_FRAMEBUFFER,F.COLOR_ATTACHMENT0,Je.get(D).__webglTexture,Ce,Dt+wn),F.framebufferTextureLayer(F.DRAW_FRAMEBUFFER,F.COLOR_ATTACHMENT0,Je.get(fe).__webglTexture,je,dn+wn)),F.blitFramebuffer(gt,bt,gt+ct,bt+et,dt,Lt,dt+ct,Lt+et,F.DEPTH_BUFFER_BIT,F.NEAREST);be.bindFramebuffer(F.READ_FRAMEBUFFER,null),be.bindFramebuffer(F.DRAW_FRAMEBUFFER,null)}else if(Ce!==0||D.isRenderTargetTexture||Je.has(D)){const Ft=Je.get(D),Cn=Je.get(fe);be.bindFramebuffer(F.READ_FRAMEBUFFER,N),be.bindFramebuffer(F.DRAW_FRAMEBUFFER,k);for(let zi=0;zi<at;zi++)Qr?F.framebufferTextureLayer(F.READ_FRAMEBUFFER,F.COLOR_ATTACHMENT0,Ft.__webglTexture,Ce,Dt+zi):F.framebufferTexture2D(F.READ_FRAMEBUFFER,F.COLOR_ATTACHMENT0,F.TEXTURE_2D,Ft.__webglTexture,Ce),Cs?F.framebufferTextureLayer(F.DRAW_FRAMEBUFFER,F.COLOR_ATTACHMENT0,Cn.__webglTexture,je,dn+zi):F.framebufferTexture2D(F.DRAW_FRAMEBUFFER,F.COLOR_ATTACHMENT0,F.TEXTURE_2D,Cn.__webglTexture,je),Ce!==0?F.blitFramebuffer(gt,bt,gt+ct,bt+et,dt,Lt,dt+ct,Lt+et,F.COLOR_BUFFER_BIT,F.NEAREST):Cs?F.copyTexSubImage3D(ut,je,dt,Lt,dn+zi,gt,bt,ct,et):F.copyTexSubImage2D(ut,je,dt,Lt,gt,bt,ct,et);be.bindFramebuffer(F.READ_FRAMEBUFFER,null),be.bindFramebuffer(F.DRAW_FRAMEBUFFER,null)}else Cs?D.isDataTexture||D.isData3DTexture?F.texSubImage3D(ut,je,dt,Lt,dn,ct,et,at,Qt,On,en.data):fe.isCompressedArrayTexture?F.compressedTexSubImage3D(ut,je,dt,Lt,dn,en.width,en.height,at,Qt,en.data):F.texSubImage3D(ut,je,dt,Lt,dn,ct,et,at,Qt,On,en):D.isDataTexture?F.texSubImage2D(F.TEXTURE_2D,je,dt,Lt,ct,et,Qt,On,en.data):D.isCompressedTexture?F.compressedTexSubImage2D(F.TEXTURE_2D,je,dt,Lt,en.width,en.height,Qt,en.data):F.texSubImage2D(F.TEXTURE_2D,je,dt,Lt,ct,et,Qt,On,en);be.pixelStorei(F.UNPACK_ROW_LENGTH,Kn),be.pixelStorei(F.UNPACK_IMAGE_HEIGHT,Wt),be.pixelStorei(F.UNPACK_SKIP_PIXELS,Rs),be.pixelStorei(F.UNPACK_SKIP_ROWS,kn),be.pixelStorei(F.UNPACK_SKIP_IMAGES,il),je===0&&fe.generateMipmaps===!0&&fe.mipmapsAutoUpdate===!0&&F.generateMipmap(ut),be.unbindTexture()},this.initRenderTarget=function(D){Je.get(D).__webglFramebuffer===void 0&&$e.setupRenderTarget(D)},this.initTexture=function(D){D.isCubeTexture?$e.setTextureCube(D,0):D.isData3DTexture?$e.setTexture3D(D,0):D.isDataArrayTexture||D.isCompressedArrayTexture?$e.setTexture2DArray(D,0):$e.setTexture2D(D,0),be.unbindTexture()},this.resetState=function(){W=0,B=0,ne=null,be.reset(),Oe.reset()},typeof __THREE_DEVTOOLS__<"u"&&__THREE_DEVTOOLS__.dispatchEvent(new CustomEvent("observe",{detail:this}))}get coordinateSystem(){return Ji}get outputColorSpace(){return this._outputColorSpace}set outputColorSpace(e){this._outputColorSpace=e;const t=this.getContext();t.drawingBufferColorSpace=Ot._getDrawingBufferColorSpace(e),t.unpackColorSpace=Ot._getUnpackColorSpace()}}const mo=new he;function Ri(n,e,t,i,r,s){const a=2*Math.PI*r/4,o=Math.max(s-2*r,0),l=Math.PI/4;mo.copy(e),mo[i]=0,mo.normalize();const u=.5*a/(a+o),f=1-mo.angleTo(n)/l;return Math.sign(mo[t])===1?f*u:o/(a+o)+u+u*(1-f)}class yn extends ti{constructor(e=1,t=1,i=1,r=2,s=.1){const a=r*2+1;if(s=Math.min(e/2,t/2,i/2,s),super(1,1,1,a,a,a),this.type="RoundedBoxGeometry",this.parameters={width:e,height:t,depth:i,segments:r,radius:s},a===1)return;const o=this.toNonIndexed();this.index=null,this.attributes.position=o.attributes.position,this.attributes.normal=o.attributes.normal,this.attributes.uv=o.attributes.uv;const l=new he,u=new he,f=new he(e,t,i).divideScalar(2).subScalar(s),d=this.attributes.position.array,h=this.attributes.normal.array,p=this.attributes.uv.array,g=d.length/6,x=new he,m=.5/a;for(let _=0,M=0;_<d.length;_+=3,M+=2)switch(l.fromArray(d,_),u.copy(l),u.x-=Math.sign(u.x)*m,u.y-=Math.sign(u.y)*m,u.z-=Math.sign(u.z)*m,u.normalize(),d[_+0]=f.x*Math.sign(l.x)+u.x*s,d[_+1]=f.y*Math.sign(l.y)+u.y*s,d[_+2]=f.z*Math.sign(l.z)+u.z*s,h[_+0]=u.x,h[_+1]=u.y,h[_+2]=u.z,Math.floor(_/g)){case 0:x.set(1,0,0),p[M+0]=Ri(x,u,"z","y",s,i),p[M+1]=1-Ri(x,u,"y","z",s,t);break;case 1:x.set(-1,0,0),p[M+0]=1-Ri(x,u,"z","y",s,i),p[M+1]=1-Ri(x,u,"y","z",s,t);break;case 2:x.set(0,1,0),p[M+0]=1-Ri(x,u,"x","z",s,e),p[M+1]=Ri(x,u,"z","x",s,i);break;case 3:x.set(0,-1,0),p[M+0]=1-Ri(x,u,"x","z",s,e),p[M+1]=1-Ri(x,u,"z","x",s,i);break;case 4:x.set(0,0,1),p[M+0]=1-Ri(x,u,"x","y",s,e),p[M+1]=1-Ri(x,u,"y","x",s,t);break;case 5:x.set(0,0,-1),p[M+0]=Ri(x,u,"x","y",s,e),p[M+1]=1-Ri(x,u,"y","x",s,t);break}}static fromJSON(e){return new yn(e.width,e.height,e.depth,e.segments,e.radius)}}class zT extends jv{constructor(){super(),this.name="RoomEnvironment",this.position.y=-3.5;const e=new ti;e.deleteAttribute("uv");const t=new Yo({side:ai}),i=new Yo,r=new M0(16777215,900,28,2);r.position.set(.418,16.199,.3),this.add(r);const s=new In(e,t);s.position.set(-.757,13.219,.717),s.scale.set(31.713,28.305,28.591),this.add(s);const a=new a0(e,i,6),o=new bn;o.position.set(-10.906,2.009,1.846),o.rotation.set(0,-.195,0),o.scale.set(2.328,7.905,4.651),o.updateMatrix(),a.setMatrixAt(0,o.matrix),o.position.set(-5.607,-.754,-.758),o.rotation.set(0,.994,0),o.scale.set(1.97,1.534,3.955),o.updateMatrix(),a.setMatrixAt(1,o.matrix),o.position.set(6.167,.857,7.803),o.rotation.set(0,.561,0),o.scale.set(3.927,6.285,3.687),o.updateMatrix(),a.setMatrixAt(2,o.matrix),o.position.set(-2.017,.018,6.124),o.rotation.set(0,.333,0),o.scale.set(2.002,4.566,2.064),o.updateMatrix(),a.setMatrixAt(3,o.matrix),o.position.set(2.291,-.756,-2.621),o.rotation.set(0,-.286,0),o.scale.set(1.546,1.552,1.496),o.updateMatrix(),a.setMatrixAt(4,o.matrix),o.position.set(-2.193,-.369,-5.547),o.rotation.set(0,.516,0),o.scale.set(3.875,3.487,2.986),o.updateMatrix(),a.setMatrixAt(5,o.matrix),this.add(a);const l=new In(e,Ma(50));l.position.set(-16.116,14.37,8.208),l.scale.set(.1,2.428,2.739),this.add(l);const u=new In(e,Ma(50));u.position.set(-16.109,18.021,-8.207),u.scale.set(.1,2.425,2.751),this.add(u);const f=new In(e,Ma(17));f.position.set(14.904,12.198,-1.832),f.scale.set(.15,4.265,6.331),this.add(f);const d=new In(e,Ma(43));d.position.set(-.462,8.89,14.52),d.scale.set(4.38,5.441,.088),this.add(d);const h=new In(e,Ma(20));h.position.set(3.235,11.486,-12.541),h.scale.set(2.5,2,.1),this.add(h);const p=new In(e,Ma(100));p.position.set(0,20,0),p.scale.set(1,.1,1),this.add(p)}dispose(){super.dispose();const e=new Set;this.traverse(t=>{t.isMesh&&(e.add(t.geometry),e.add(t.material))});for(const t of e)t.dispose()}}function Ma(n){return new IS({color:0,emissive:16777215,emissiveIntensity:n})}let Ea=null;function U0(){if(Ea)return Ea;const n=document.createElement("canvas");n.width=n.height=128;const e=n.getContext("2d"),t=e.createRadialGradient(64,64,0,64,64,64);for(const[i,r]of[[0,1],[.2,.62],[.5,.18],[1,0]])t.addColorStop(i,`rgba(255,255,255,${r})`);return e.fillStyle=t,e.fillRect(0,0,128,128),Ea=new Gd(n),Ea}const ur={transparent:!0,depthWrite:!1,toneMapped:!1,blending:Av,blendEquation:Os,blendSrc:Cd,blendDst:sf,blendSrcAlpha:Rv,blendDstAlpha:sf};function Hs(n,e,t=1){const i=new WM(new n0({...ur,map:U0(),color:n,opacity:t}));return i.scale.setScalar(e),i}function vr(n){const e=document.createElement("span");e.style.color=n,document.body.appendChild(e);const t=getComputedStyle(e).color.match(/[\d.]+/g)??[255,255,255];return e.remove(),new Pt().setRGB(t[0]/255,t[1]/255,t[2]/255,yi)}function Bc(n,{fov:e=30,at:t=[0,1.2,8],look:i=[0,.6,0],bright:r=1}={}){const s=new FT({canvas:n,alpha:!0,antialias:!0});s.toneMapping=Ld,s.toneMappingExposure=r;const a=new jv,o=new Mi(e,1,.1,80),l=new Jo(s),u=l.fromScene(new zT,.03);a.environment=u.texture,l.dispose();const f=new he(...t),d=new he(...i),h={x:0,y:0,wantX:0,wantY:0},p={size:0},g=new Map,x=new Set,m=new he,_=f.distanceTo(d);let M=0,T=performance.now(),S=1,R=1;function E(){S=n.clientWidth||window.innerWidth,R=n.clientHeight||window.innerHeight,s.setPixelRatio(Math.min(1.5,window.devicePixelRatio||1)),s.setSize(S,R,!1),o.aspect=S/R,o.fov=S/R<1.6?Math.atan(Math.tan(e*Math.PI/360)*1.6/(S/R))*360/Math.PI:e,o.updateProjectionMatrix()}function v(U){h.wantX=(U.clientX/window.innerWidth-.5)*2,h.wantY=(U.clientY/window.innerHeight-.5)*2}function y(U){const P=Math.min(.05,(U-T)/1e3);T=U;for(const k of x)k(P,U/1e3);const N=1-Math.exp(-P*4);Js()||(h.x+=(h.wantX-h.x)*N,h.y+=(h.wantY-h.y)*N),o.position.set(f.x+h.x*.28+(Math.random()-.5)*p.size,f.y-h.y*.14+(Math.random()-.5)*p.size,f.z),o.lookAt(d),s.render(a,o);for(const[k,W]of g){W.object.getWorldPosition(m);const B=m.distanceTo(o.position);m.project(o);const ne=_/B*W.object.scale.x*W.size;k.style.transform=`translate3d(${(m.x+1)/2*S}px, ${(1-m.y)/2*R}px, 0) translate(-50%, -50%) scale(${ne.toFixed(4)})`}M=requestAnimationFrame(y)}function C(U,{from:P=[0,0,0],count:N=160,speed:k=5,up:W=3,fall:B=7,size:ne=.16,life:K=1.5,spread:j=1}={}){if(Js())return;const de=new Float32Array(N*3),xe=Array.from({length:N},(V,se)=>{de.set(P,se*3);const Q=Math.random()*Math.PI*2,ae=Math.pow(Math.random(),.6)*k;return[Math.cos(Q)*ae*j,W*(.35+Math.random()),Math.sin(Q)*ae*j]}),pe=new Zn;pe.setAttribute("position",new mr(de,3));const ee=new o0({...ur,map:U0(),color:U,size:ne}),ve=new JM(pe,ee);ve.frustumCulled=!1,a.add(ve);let Me=0;const re=V=>{Me+=V;for(let se=0;se<N;se++){const Q=xe[se],ae=Math.exp(-V*1.6);Q[0]*=ae,Q[2]*=ae,Q[1]-=B*V;for(let Y=0;Y<3;Y++)de[se*3+Y]+=Q[Y]*V}pe.attributes.position.needsUpdate=!0,ee.opacity=Math.max(0,1-Me/K),!(Me<K)&&(x.delete(re),a.remove(ve),pe.dispose(),ee.dispose())};x.add(re)}function w(U,{object:P,size:N=1}){return g.set(U,{object:P,size:N}),{update:k=>g.set(U,{size:1,...k}),destroy:()=>g.delete(U)}}function A(){cancelAnimationFrame(M),window.removeEventListener("resize",E),window.removeEventListener("pointermove",v),a.traverse(U=>{U.geometry?.dispose();for(const P of[U.material].flat())if(P){for(const N of Object.values(P))N?.isTexture&&N!==Ea&&N.dispose();P.dispose()}}),u.dispose(),s.dispose(),s.forceContextLoss(),Ea=null}return window.addEventListener("resize",E),window.addEventListener("pointermove",v),E(),M=requestAnimationFrame(y),{scene:a,camera:o,eye:f,aim:d,shake:p,burst:C,pin:w,drop:A,each:U=>x.add(U)}}function Vn(n,{metal:e=0,rough:t=.5,...i}={}){return new Yo({color:n,metalness:e,roughness:t,...i})}function lt(n,e,t,i=[0,0,0],r=[0,0,0]){const s=new In(e,t);return s.position.set(...i),s.rotation.set(...r),n.add(s),s}function Hn(n,e=[0,0,0],t=[0,0,0]){const i=new yo;return i.position.set(...e),i.rotation.set(...t),n.add(i),i}const Nt=(n,e,t)=>n+(e-n)*t;var BT=ce('<div class="pinned"><!></div>'),GT=ce('<button type="button" class="pinned turn svelte-6jd7s7"></button> <!>',1),HT=ce("<span><!></span>"),VT=ce('<div class="capsule svelte-6jd7s7"><canvas class="depth"></canvas> <!> <div class="card svelte-6jd7s7"><div class="top air svelte-6jd7s7"><!><!></div> <!> <div class="line scroll svelte-6jd7s7"><!></div> <div class="air"><!></div> <div class="top air svelte-6jd7s7"><!><!></div> <!> <div class="say air svelte-6jd7s7"><!></div></div></div>');function WT(n,e){yt(e,!0);const t=Fr(.45,0,.55,1),i=Fr(.3,.2,.3,1),r=.31,s=1.42,a=-2.5,o=-1.18,l=[.02,-.98,1.05];let u=tt(void 0),f=tt(void 0),d=tt(null),h=tt(null),p,g,x,m,_,M,T,S,R,E=0;const v=oe(Nn),y=oe(ji);function C(le,ue){const F=Hn(le),Ne=Vn(ue,{rough:.28,metal:.05}),Pe=lt(F,S,Ne);Pe.rotation.x=Math.PI;const Ie=lt(F,S,T),be=lt(F,new js(r,.018,8,40),Ne,[0,0,0],[Math.PI/2,0,0]);return{ball:F,low:Pe,top:Ie,belt:be,paint:Ne}}function w(le,ue=0){for(let F=0;F<le;F++){for(const Ne of R)ue?(Ne.way.y-=5*ue,Ne.at.addScaledVector(Ne.way,ue),Ne.way.multiplyScalar(1-ue*1.4)):Ne.at.y-=.02;for(let Ne=0;Ne<R.length;Ne++){for(let Qe=Ne+1;Qe<R.length;Qe++){const Je=R[Ne].at.clone().sub(R[Qe].at),$e=Je.length()||.001;$e>=r*2||(Je.multiplyScalar((r*2-$e)/$e/2),R[Ne].at.add(Je),R[Qe].at.sub(Je),ue&&(R[Ne].way.addScaledVector(Je,3),R[Qe].way.addScaledVector(Je,-3)))}const{at:Pe,way:Ie}=R[Ne],be=s-r-.04;if(Pe.length()>be){const Qe=Pe.clone().normalize();Pe.copy(Qe).multiplyScalar(be);const Je=Ie.dot(Qe);Je>0&&Ie.addScaledVector(Qe,-Je*1.35)}Pe.y<-.72&&(Pe.y=-.72,Ie.y=Math.abs(Ie.y)*.3)}}for(const F of R)F.body.ball.position.copy(F.at)}Ja(()=>{const le=Bc(c(u),{fov:28,at:[0,1.9,15],look:[0,1.25,0],bright:.95}),{scene:ue}=le;M=vr(getComputedStyle(c(u)).getPropertyValue("--accent")||"#0aaffb"),ue.environmentIntensity=.55;const F=new Wa("#ffffff",1.5);F.position.set(4,7,7);const Ne=new Wa(M,2.6);Ne.position.set(-6,4,-4),ue.add(F,Ne),S=new Pa(r,32,16,0,Math.PI*2,0,Math.PI/2),T=new Yo({color:"#cfe2f7",roughness:.08,metalness:.1,transparent:!0,opacity:.26,side:di,depthWrite:!1});const Pe=Vn("#222b3f",{rough:.34,metal:.35}),Ie=Vn("#0e131e",{rough:.45,metal:.4}),be=Vn("#9aabcb",{rough:.22,metal:1}),Qe=Vn(M,{rough:.32,metal:.15});p=Hn(ue,[a,0,0]),lt(p,new yn(2.5,2.3,2.1,8,.36),Pe,[0,-.05,0]),lt(p,new yn(2.62,.3,2.22,6,.14),Qe,[0,1.08,0]),lt(p,new yn(2.62,.28,2.22,6,.13),Qe,[0,-1.18,0]);for(const I of[-.92,.92])for(const b of[-.7,.7])lt(p,new pn(.16,.2,.2,24),Ie,[I,-1.4,b]);lt(p,new yn(1.24,.74,.2,6,.1),Ie,[0,-.66,1]),m=Hn(p,[0,-.36,1.12]),lt(m,new yn(1.04,.56,.05,4,.025),T,[0,-.29,0]),x=Hn(p,[0,.36,1.06]),lt(x,new pn(.46,.5,.12,48),be,[0,0,0],[Math.PI/2,0,0]),lt(x,new pn(.37,.37,.16,48),Pe,[0,0,.06],[Math.PI/2,0,0]),lt(x,new yn(.2,.78,.24,6,.09),Qe,[0,0,.2]),Fe(f,x,!0),g=Hn(p,[0,2.42,0]);const Je=new Yo({color:"#dceaff",roughness:.04,metalness:.2,transparent:!0,opacity:.17,depthWrite:!1}),$e=lt(g,new Pa(s,64,40),Je);return $e.renderOrder=5,lt(g,new pn(.62,.86,.2,48),Qe,[0,1.36,0]),lt(g,new Pa(.2,32,20),be,[0,1.56,0]),lt(g,new pn(1.18,1.24,.14,56),be,[0,-1.18,0]),R=Array.from({length:24},(I,b)=>{const $=Tn()?M:vr(gn(ko(e.set.prizes,ps()))),we={body:C(g,$),at:new he(Math.sin(b*2.4)*.8,-.6+b%8*.2,Math.cos(b*2.4)*.8),way:new he};return we.body.ball.rotation.set(b*1.7,b*2.3,b),we}),w(160),_=Hs(M,9,.3),_.position.set(a,1.6,-2.4),ue.add(_),le.each((I,b)=>{if(p.rotation.y=.2+Math.sin(b*.6)*.05,!(E<=0)){E-=I,w(1,I);for(const $ of R)$.body.ball.rotation.x+=$.way.z*I*2,$.body.ball.rotation.z-=$.way.x*I*2}}),Fe(d,le),()=>le.drop()});function A(le){E=1.6;for(const{way:ue}of R)ue.set((Math.random()-.5)*le,Math.random()*le*1.1,(Math.random()-.5)*le)}let U=null,P=0;function N(le){P=le,p.position.x=a-le*1.1,p.position.z=-le*3}function k(){Fe(h,null),U&&(c(d).scene.remove(U.ball),U.paint.dispose(),U=null)}async function W({row:le,run:ue,sound:F}){k(),P&&await ue.tween(ze=>N(1-ze),{duration:360});const Ne=vr(gn(le.prize)),Pe=$i(le.prize),Ie=x.rotation.z;for(let ze=0;ze<2;ze++)F("tick"),A(Pe?5.4:4),await ue.tween(J=>{x.rotation.z=Ie-Math.PI*(ze+J),p.position.x=a+Math.sin(J*Math.PI*6)*(1-J)*.035},{duration:560,ease:t});const be=C(c(d).scene,Ne);U=be;const{ball:Qe}=be,Je=p.localToWorld(new he(0,-.6,.72)),$e=p.localToWorld(new he(...l).setZ(1.95)),I=new he(a+1.55,o,2.7),b=new he(a+1.35,.95,4);F("flip"),ue.tween(ze=>m.rotation.x=-Math.sin(ze*Math.PI)*1.1,{duration:620,ease:t}),await ue.tween(ze=>{Qe.position.lerpVectors(Je,$e,ze),Qe.position.y-=Math.sin(ze*Math.PI)*.06,Qe.rotation.x=ze*5},{duration:620,ease:t});const $=I.clone().sub($e).setY(0),we=new he($.z,0,-$.x).normalize(),Re=Qe.quaternion.clone(),Be=new Ss,Ve=$.length()/r;await ue.tween(ze=>{Qe.position.lerpVectors($e,I,ze),Qe.position.y=Nt($e.y,o,Math.min(1,ze*4)**2),Qe.quaternion.copy(Be.setFromAxisAngle(we,Ve*ze)).multiply(Re)},{duration:1150,ease:i});const De=Qe.quaternion.clone(),Ee=new Ss;await ue.tween(ze=>{Qe.position.lerpVectors(I,b,ze),Qe.quaternion.slerpQuaternions(De,Ee,ze),Qe.scale.setScalar(Nt(1,2.1,ze)),N(ze),_.material.opacity=Nt(.3,.12,ze)},{duration:760});for(let ze=0;ze<(Pe?3:1);ze++)await ue.tween(J=>Qe.rotation.z=Math.sin(J*Math.PI*4)*(1-J)*.24,{duration:330,ease:J=>J});const Ge=new bn;Ge.position.copy(b),Ge.scale.setScalar(.001),Fe(h,{object:Ge,row:le}),await Qi(),F("flip"),_.material.color.copy(Ne),c(d).burst(Ne,{from:b.toArray(),count:Pe?300:110,speed:Pe?4:2.6,up:Pe?4:2.6,size:Pe?.13:.09,life:1.5}),be.paint.transparent=!0,await ue.tween(ze=>{be.top.position.y=ze*.62,be.top.rotation.z=ze*.5,be.low.position.y=be.belt.position.y=-ze*.5,be.paint.opacity=1-ze*.75,_.material.opacity=Math.sin(ze*Math.PI*.75)*.9,Ge.scale.setScalar(Math.max(.001,ze*.92))},{duration:700}),await ue.wait(200)}function B(){k(),N(0),_.material.color.copy(M),_.material.opacity=.3}var ne={play:W,reset:B},K=VT(),j=G(K);Kt(j,le=>Fe(u,le),()=>c(u));var de=L(j,2);{var xe=le=>{var ue=GT(),F=ht(ue);jt(F,(Ie,be)=>c(d).pin?.(Ie,be),()=>({object:c(f)}));var Ne=L(F,2);{var Pe=Ie=>{var be=BT(),Qe=G(be);li(Qe,{get row(){return c(h).row},size:210}),jt(be,(Je,$e)=>c(d).pin?.(Je,$e),()=>({object:c(h).object})),z(Ie,be)};ke(Ne,Ie=>{c(h)&&Ie(Pe)})}_e(Ie=>{F.disabled=Ie,xt(F,"aria-label",e.set.label)},[()=>ln()]),Ct("click",F,function(...Ie){Jx?.apply(this,Ie)}),z(le,ue)};ke(de,le=>{c(d)&&le(xe)})}var pe=L(de,2),ee=G(pe),ve=G(ee);gi(ve,{get set(){return e.set}});var Me=L(ve);ci(Me,{});var re=L(ee,2);Jn(re,{});var V=L(re,2),se=G(V);{var Q=le=>{var ue=Ht(),F=ht(ue);st(F,17,()=>c(y),Zt,(Ne,Pe)=>{var Ie=HT(),be=G(Ie);li(be,{get row(){return c(Pe)},size:132}),oi(1,Ie,()=>wd),z(Ne,Ie)}),z(le,ue)},ae=oe(()=>Ka()),Y=le=>{var ue=Ht(),F=ht(ue);st(F,17,()=>c(v),Ne=>Ne.id,(Ne,Pe)=>{{let Ie=oe(()=>c(Pe).gone||!c(Pe).chance?c(Pe).note:"");ys(Ne,{get prize(){return c(Pe).prize},size:132,get amount(){return c(Pe).amount},get corner(){return c(Pe).chance},get note(){return c(Ie)},get gone(){return c(Pe).gone},get lock(){return c(Pe)}})}}),z(le,ue)},te=oe(()=>!Tn());ke(se,le=>{c(ae)?le(Q):c(te)&&le(Y,1)})}jt(V,le=>mi?.(le));var O=L(V,2),q=G(O);Ei(q,{});var ie=L(O,2),Se=G(ie);ui(Se,{});var ye=L(Se);vi(ye,{});var H=L(ie,2);qn(H,{size:60,wide:260});var X=L(H,2),ge=G(X);return Yn(ge,{}),z(n,K),Mt(ne)}an(["click"]);var XT=ce('<span class="back svelte-o627cz"><span class="ring svelte-o627cz"><!></span></span>'),qT=ce('<span class="leaf svelte-o627cz"><!></span>'),YT=ce('<span class="shine svelte-o627cz"></span> <!> <b class="svelte-o627cz"> </b><span> </span><small class="svelte-o627cz"> </small>',1),JT=ce('<button type="button"><span></span> <span class="turn svelte-o627cz"><span class="side svelte-o627cz"><!></span> <span class="side face svelte-o627cz"><!></span></span></button>'),ZT=ce('<div class="spread svelte-o627cz"></div>'),KT=ce('<div class="more scroll svelte-o627cz"></div>'),QT=ce('<li><!><span class="svelte-o627cz"><b class="svelte-o627cz"> </b><small class="svelte-o627cz"> </small></span><!></li>'),$T=ce('<ul class="scroll svelte-o627cz"></ul>'),jT=ce("<span> </span>"),eA=ce("<!><!>",1),tA=ce('<div><div class="fan svelte-o627cz"></div> <!> <div class="book air svelte-o627cz"><!> <!> <!> <!></div> <div class="deal air svelte-o627cz"><!> <!> <div class="svelte-o627cz"><!><!></div></div> <div class="esc svelte-o627cz"><!></div></div>');function nA(n,e){yt(e,!0);const t=(Q,ae=Ws)=>{var Y=XT(),te=G(Y),O=G(te);{let q=oe(()=>e.set.icon??"cards");bs(O,{get icon(){return c(q)},get size(){return ae()}})}z(Q,Y)},i=10,r=[-4,-3,-2,-1,0,1,2,3,4];let s=tt([]),a=tt(ii([])),o=ii([]),l=tt(void 0),u=tt(!1),f=null;const d=oe(Nn),h=oe(ji),p=oe(()=>c(s).length>5?Math.ceil(c(s).length/2):Math.max(1,c(s).length)),g=oe(()=>c(s).length>5?158:c(s).length>3?206:252);async function x({results:Q,run:ae,sound:Y}){f={run:ae,sound:Y},Fe(u,!1),Fe(a,[],!0);const te=new Set([...Q].sort((q,ie)=>_s(ie)-_s(q)).slice(0,i));Fe(s,Q.filter(q=>te.has(q))),await Qi();const O=c(l).getBoundingClientRect();await Promise.all(o.slice(0,c(s).length).map((q,ie)=>{const Se=q.getBoundingClientRect(),ye=O.left+O.width/2-Se.left-Se.width/2,H=O.top+O.height/2-Se.top-Se.height/2;return ae.move(q,[{transform:`translate(${ye}px, ${H}px) rotate(${(ie-c(s).length/2)*9}deg) scale(0.8)`,opacity:0},{opacity:1,offset:.15},{transform:"translate(0px, 0px) rotate(0deg) scale(1)",opacity:1}],{duration:640,delay:ie*90})})),Fe(u,!0),Z.holding=!0,await ae.hold(),Z.holding=!1,Fe(u,!1);for(let q=0;q<c(s).length;q++)c(a)[q]||(c(a)[q]=!0,Y("flip"),await ae.wait(110));await ae.wait(520)}function m(){Fe(s,[]),Fe(a,[],!0)}function _(Q){!c(u)||c(a)[Q]||(c(a)[Q]=!0,f.sound("flip"),c(s).every((ae,Y)=>c(a)[Y])&&f.run.release())}function M(Q){const ae=Q.currentTarget.getBoundingClientRect();Q.currentTarget.style.setProperty("--ry",`${((Q.clientX-ae.left)/ae.width-.5)*22}deg`),Q.currentTarget.style.setProperty("--rx",`${((Q.clientY-ae.top)/ae.height-.5)*-18}deg`)}function T(Q){Q.currentTarget.style.setProperty("--ry","0deg"),Q.currentTarget.style.setProperty("--rx","0deg")}var S={play:x,reset:m},R=tA();let E;var v=G(R);st(v,20,()=>r,Q=>Q,(Q,ae)=>{var Y=qT(),te=G(Y);t(te,()=>44),_e(()=>_t(Y,`--i:${ae??""}`)),z(Q,Y)}),Kt(v,Q=>Fe(l,Q),()=>c(l));var y=L(v,2);{var C=Q=>{var ae=ZT();st(ae,21,()=>c(s),Zt,(Y,te,O)=>{const q=oe(()=>qr(c(te)));var ie=JT();let Se;var ye=G(ie);let H;var X=L(ye,2),ge=G(X),le=G(ge);t(le,()=>c(g)*.2);var ue=L(ge,2),F=G(ue);{var Ne=Pe=>{var Ie=YT(),be=L(ht(Ie),2);{let Re=oe(()=>c(g)*.56);Vt(be,{get prize(){return c(te).prize},get size(){return c(Re)}})}var Qe=L(be,2),Je=Te(Qe,!0),$e=L(Qe);let I;var b=Te($e,!0),$=L($e),we=Te($,!0);_e(()=>{me(Je,c(q).title),I=Ke($e,1,"svelte-o627cz",null,I,{money:c(te).prize.kind==="account"}),me(b,c(q).amount),me(we,c(q).rank)}),z(Pe,Ie)};ke(F,Pe=>{c(a)[O]&&Pe(Ne)})}Kt(ie,(Pe,Ie)=>o[Ie]=Pe,Pe=>o?.[Pe],()=>[O]),_e((Pe,Ie,be)=>{Se=Ke(ie,1,"place svelte-o627cz",null,Se,{open:c(a)[O],ready:c(u)}),_t(ie,`--tone:${Pe??""}`),xt(ie,"aria-label",Ie),H=Ke(ye,1,"halo svelte-o627cz",null,H,{big:be})},[()=>gn(c(te).prize),()=>c(a)[O]?c(te).prize.label:ot("flip_one"),()=>$i(c(te).prize)]),Ct("click",ie,()=>_(O)),Ct("pointermove",ie,M),tn("pointerleave",ie,T),z(Y,ie)}),_e(()=>_t(ae,`--cols:${c(p)??""}`)),z(Q,ae)};ke(y,Q=>{c(s).length>0&&Q(C)})}var w=L(y,2),A=G(w);gi(A,{get set(){return e.set}});var U=L(A,2);Jn(U,{});var P=L(U,2);{var N=Q=>{var ae=KT();st(ae,21,()=>c(h),Zt,(Y,te)=>{li(Y,{get row(){return c(te)},size:92})}),jt(ae,Y=>mi?.(Y)),z(Q,ae)},k=oe(()=>Ka()&&Z.results.length>i),W=Q=>{var ae=$T();st(ae,21,()=>c(d),Y=>Y.id,(Y,te)=>{var O=QT();let q;var ie=G(O);Vt(ie,{get prize(){return c(te).prize},size:40});var Se=L(ie),ye=G(Se),H=Te(ye),X=L(ye),ge=Te(X,!0),le=L(Se);ta(le,{get g(){return c(te)}}),_e(ue=>{_t(O,`--own:${c(te).tone??""}`),q=Ke(O,1,"svelte-o627cz",null,q,{gone:c(te).gone}),me(H,`${c(te).prize.label??""} ${c(te).amount??""}`),me(ge,ue)},[()=>c(te).gone?c(te).note:[c(te).note,c(te).chance].filter(Boolean).join(" ")]),z(Y,O)}),jt(ae,Y=>mi?.(Y)),z(Q,ae)},B=oe(()=>!Tn());ke(P,Q=>{c(k)?Q(N):c(B)&&Q(W,1)})}var ne=L(P,2);Ei(ne,{});var K=L(w,2),j=G(K);Yn(j,{});var de=L(j,2);{var xe=Q=>{var ae=jT(),Y=Te(ae,!0);_e(te=>me(Y,te),[()=>ot("flip_one")]),z(Q,ae)};ke(de,Q=>{c(u)&&Q(xe)})}var pe=L(de,2),ee=G(pe);{var ve=Q=>{var ae=eA(),Y=ht(ae);ui(Y,{});var te=L(Y);vi(te,{}),z(Q,ae)},Me=oe(()=>!ln());ke(ee,Q=>{c(Me)&&Q(ve)})}var re=L(ee);qn(re,{size:54,wide:230});var V=L(K,2),se=G(V);return ci(se,{}),_e(()=>{E=Ke(R,1,"cards svelte-o627cz",null,E,{dealt:c(s).length>0}),_t(R,`--size:${c(g)??""}`)}),z(n,R),Mt(S)}an(["click","pointermove"]);var iA=ce('<s class="svelte-4vazut"> </s>'),rA=ce('<!><!><b class="svelte-4vazut"> </b>',1),sA=ce('<b class="svelte-4vazut"> </b>'),aA=ce('<span class="way svelte-4vazut"></span>'),oA=ce('<span class="prices svelte-4vazut"></span>');function tl(n,e){yt(e,!0);let t=vt(e,"size",3,24),i=vt(e,"all",3,!0);const r=oe(()=>i()?e.prices:e.prices.slice(0,1)),s=(o,l)=>o.thing.kind==="account"?`$${Or(l)}`:o.thing.kind==="item"&&l<2?o.thing.label:Or(l);var a=oA();st(a,21,()=>c(r),Zt,(o,l)=>{var u=aA();st(u,21,()=>c(l),f=>f.id,(f,d)=>{var h=rA(),p=ht(h);Vt(p,{get prize(){return c(d).thing},get size(){return t()},tone:"var(--accent)",price:!0});var g=L(p);{var x=M=>{var T=iA(),S=Te(T,!0);_e(R=>me(S,R),[()=>s(c(d),c(d).was)]),z(M,T)};ke(g,M=>{c(d).was&&M(x)})}var m=L(g),_=Te(m,!0);_e(M=>me(_,M),[()=>s(c(d),c(d).count)]),z(f,h)},f=>{var d=sA(),h=Te(d,!0);_e(p=>me(h,p),[()=>ot("free")]),z(f,d)}),z(o,u)}),_e(()=>_t(a,`--s:${t()??""}`)),z(n,a),Mt()}var lA=ce('<button type="button"><span class="beam svelte-1rivhm3"></span> <span class="art svelte-1rivhm3"><!></span> <span class="words air svelte-1rivhm3"><small class="svelte-1rivhm3"> </small> <b class="svelte-1rivhm3"> </b> <span class="svelte-1rivhm3"> </span> <!></span> <span class="tick svelte-1rivhm3"><!></span></button>'),cA=ce("<span><!></span>"),uA=ce('<div class="extra svelte-1rivhm3"></div>'),fA=ce('<b class="svelte-1rivhm3"> </b>'),dA=ce('<div><div class="columns svelte-1rivhm3"></div> <div class="top air svelte-1rivhm3"><!><!><!><!></div> <!> <div class="low air svelte-1rivhm3"><!><!></div></div>');function hA(n,e){yt(e,!0);const t=oe(ps),i=oe(()=>Nn().filter(A=>A.place&&!A.kind).sort((A,U)=>A.place-U.place)),r=oe(()=>ln()||Sn()),s=oe(()=>Z.picks.map(A=>e.set.prizes[A-1]?.id)),a=oe(()=>Sn()?ka(Z.results.filter(A=>!c(s).includes(A.top))):[]),o=A=>Sn()?ka(Z.results.filter(U=>U.top===A))[0]:null;function l(A){ln()||(Sn()&&(Z.phase="rest"),Z.picks.includes(A)?Z.picks=Z.picks.filter(U=>U!==A):Z.picks=e.set.pick===1?[A]:Z.picks.length<e.set.pick?[...Z.picks,A]:Z.picks)}async function u({run:A,sound:U}){U("flip"),await A.wait(700)}var f={play:u},d=dA();let h;var p=G(d);st(p,23,()=>c(i),A=>A.id,(A,U,P)=>{const N=oe(()=>c(U).prize),k=oe(()=>Z.picks.includes(c(U).place)),W=oe(()=>c(k)?o(c(N).id):null),B=oe(()=>c(W)?qr(c(W)):null);var ne=lA();let K;var j=L(G(ne),2),de=G(j);{let O=oe(()=>c(W)?.prize??c(N)),q=oe(()=>c(i).length>5?170:280);Vt(de,{get prize(){return c(O)},get size(){return c(q)}})}var xe=L(j,2),pe=G(xe),ee=Te(pe,!0),ve=L(pe,2),Me=Te(ve,!0),re=L(ve,2),V=Te(re,!0),se=L(re,2);{var Q=O=>{tl(O,{get prices(){return c(U).prices},size:26})};ke(se,O=>{c(U).prices.length>0&&!c(B)&&O(Q)})}var ae=L(xe,2),Y=G(ae);{var te=O=>{Ln(O,{name:"check",size:20})};ke(Y,O=>{c(k)&&O(te)})}_e((O,q,ie)=>{K=Ke(ne,1,"column svelte-1rivhm3",null,K,{on:c(k)}),ne.disabled=O,xt(ne,"aria-pressed",c(k)),_t(ne,`--own:${q??""};--i:${c(P)??""}`),me(ee,c(U).note),me(Me,c(B)?.title??c(N).label),me(V,ie)},[()=>!c(t).has(c(N).id)&&!c(k),()=>gn(c(N)),()=>c(B)?c(B).amount:Xr(c(N),c(N).count,c(N).most)||(c(N).ammo?Ut(ot("rounds"),c(N).ammo):"")]),Ct("click",ne,()=>l(c(U).place)),z(A,ne)}),jt(p,A=>xs?.(A));var g=L(p,2),x=G(g);gi(x,{get set(){return e.set}});var m=L(x);Jn(m,{});var _=L(m);ui(_,{});var M=L(_);ci(M,{});var T=L(g,2);{var S=A=>{var U=uA();st(U,21,()=>c(a),Zt,(P,N,k)=>{var W=cA(),B=G(W);li(B,{get row(){return c(N)},size:112}),oi(1,W,()=>ki,()=>({delay:k*30})),z(P,W)}),z(A,U)};ke(T,A=>{c(a).length>0&&A(S)})}var R=L(T,2),E=G(R);Yn(E,{});var v=L(E);{var y=A=>{qn(A,{size:60,wide:280})},C=oe(()=>Z.picks.length>0||!hc()),w=A=>{var U=fA(),P=Te(U,!0);_e(N=>me(P,N),[()=>hc()]),z(A,U)};ke(v,A=>{c(C)?A(y):A(w,-1)})}return _e(()=>{h=Ke(d,1,"choose svelte-1rivhm3",null,h,{some:Z.picks.length>0,locked:c(r)}),_t(d,`--n:${c(i).length??""}`)}),z(n,d),Mt(f)}an(["click"]);var pA=ce('<button type="button"><b class="svelte-1qkvodv"> </b><small class="svelte-1qkvodv"> </small></button>'),mA=ce("<span><!></span>"),vA=ce('<div><canvas class="depth"></canvas> <!> <div class="name air svelte-1qkvodv"><!><!></div> <div class="row svelte-1qkvodv"><!></div> <div class="foot air svelte-1qkvodv"><!><!><!><!></div> <div class="say air svelte-1qkvodv"><!></div> <div class="esc svelte-1qkvodv"><!></div></div>');function gA(n,e){yt(e,!0);const t=Fr(.45,0,.55,1),i=1.75;let r=tt(void 0),s=tt("heads"),a=tt(null),o,l,u,f,d,h,p=0,g=1;const x=oe(()=>Nn().filter(V=>V.prize.kind!=="nothing")),m=oe(ji);function _(V){const se=document.createElement("canvas");se.width=se.height=512;const Q=se.getContext("2d");Q.fillStyle="#666",Q.fillRect(0,0,512,512),Q.translate(256,256),Q.strokeStyle=Q.fillStyle="#fff",Q.lineWidth=12,Q.beginPath(),Q.arc(0,0,226,0,Math.PI*2),Q.stroke();for(let Y=0;Y<60;Y++)Q.save(),Q.rotate(Y*Math.PI/30),Q.fillRect(-2.5,-212,5,Y%5?10:24),Q.restore();if(V==="heads"){Q.beginPath(),Q.moveTo(-104,74);for(const[Y,te]of[[-124,-66],[-58,-6],[0,-112],[58,-6],[124,-66],[104,74]])Q.lineTo(Y,te);Q.closePath(),Q.fill(),Q.fillRect(-104,92,208,22);for(const[Y,te]of[[-124,-84],[0,-132],[124,-84]])Q.beginPath(),Q.arc(Y,te,15,0,Math.PI*2),Q.fill()}else{for(const Y of[-1,1])for(let te=0;te<5;te++)Q.beginPath(),Q.moveTo(Y*8,-40+te*26),Q.quadraticCurveTo(Y*(100-te*6),-66+te*20,Y*(156-te*24),-124+te*46),Q.quadraticCurveTo(Y*(110-te*10),-20+te*26,Y*8,-18+te*26),Q.fill();Q.beginPath(),Q.moveTo(0,-118),Q.lineTo(24,-70),Q.lineTo(12,120),Q.lineTo(-12,120),Q.lineTo(-24,-70),Q.fill()}const ae=new Gd(se);return ae.center.set(.5,.5),ae.anisotropy=8,ae}Ja(()=>{const V=Bc(c(r),{fov:30,at:[0,1.5,13.5],look:[0,1.12,0],bright:1.1}),{scene:se}=V;h=vr(getComputedStyle(c(r)).getPropertyValue("--accent")||"#0aaffb");const Q=new Wa("#ffffff",3);Q.position.set(3,5,7);const ae=new Wa(h,5);ae.position.set(-6,2,-3),se.add(Q,ae),f=Hs(h,9,.34),f.position.set(0,i,-1.6),se.add(f),l=Hn(se,[0,i,0]);const Y=Vn("#6f7e9c",{rough:.24,metal:1}),te=Vn("#1a2232",{rough:.4,metal:.8});u=new Xi({color:h,toneMapped:!1});const O=lt(l,new pn(1.5,1.5,.24,96,1,!0),te);O.rotation.x=Math.PI/2,lt(l,new js(1.5,.018,8,96),u);for(const q of[1,-1]){lt(l,new js(1.46,.06,14,96),Y,[0,0,q*.12]);const ie=_(q>0?"heads":"tails"),Se=lt(l,new kc(1.45,96),Vn("#8c9cbb",{rough:.3,metal:1,map:ie,bumpMap:ie,bumpScale:7}),[0,0,q*.12]);q<0&&Se.rotation.set(Math.PI,0,0)}return d=lt(se,new qo(.95,1,80),new Xi({...ur,color:h,opacity:0,side:di}),[0,i,-.3]),V.each((q,ie)=>{l.rotation.y=Math.sin(ie*.8)*.42*g,l.position.y+=(i+Math.sin(ie*1.4)*.06-l.position.y)*g*Math.min(1,q*6)}),o=V,()=>V.drop()});const M=V=>V==="heads"?0:Math.PI;async function T(V){if(ln()||c(s)===V)return;Fe(a,null),Fe(s,V,!0);const se=p,Q=Math.ceil((se-M(V))/(Math.PI*2))*Math.PI*2+M(V),ae=performance.now(),Y=te=>{if(ln()||c(s)!==V)return;const O=Math.min(1,(te-ae)/520);l.rotation.x=p=Nt(se,Q,t(O)),O<1&&requestAnimationFrame(Y)};requestAnimationFrame(Y)}async function S({row:V,run:se,sound:Q}){Fe(a,null);const ae=V.prize.kind!=="nothing",Y=ae===(c(s)==="heads")?"heads":"tails",te=vr(gn(V.prize)),O=$i(V.prize),{eye:q,aim:ie,shake:Se}=o,ye=p%(Math.PI*2),H=Math.PI*2*(O?11:8)+M(Y);g=0,u.color.copy(h),f.material.color.copy(h),l.scale.setScalar(1),await se.tween(X=>l.position.y=i-X*.4,{duration:260,ease:t}),Q("flip"),o.burst(h,{from:[0,i-1,0],count:60,speed:3,up:2.4,size:.1,life:.9}),await se.tween(X=>{const ge=4*X*(1-X);l.position.y=i-.4*(1-X)+ge*2.8,l.position.z=ge*1.6,l.rotation.x=p=Nt(ye,H,X),l.rotation.y=Math.sin(X*Math.PI)*.35,ie.y=1.12+ge*1.9,q.z=13.5+ge*2,f.material.opacity=.34*(1-ge*.7)},{duration:O?2100:1600,ease:X=>X}),Q("tick"),p=M(Y),l.rotation.x=p,Fe(a,Y,!0),ae&&(u.color.copy(te),f.material.color.copy(te),d.material.color.copy(te),o.burst(te,{from:[0,i,.4],count:O?320:130,speed:O?6:4,up:O?5:3.4,size:O?.19:.13,life:1.6}),se.tween(X=>{d.scale.setScalar(1.5+X*4),d.material.opacity=(1-X)*.9},{duration:800})),se.tween(X=>Se.size=(O?.12:.05)*(1-X),{duration:420}),await se.tween(X=>{const ge=Math.sin(X*Math.PI)*.16;l.scale.setScalar(1+ge),l.rotation.x=p+Math.sin(X*Math.PI*3)*(1-X)*.2,f.material.opacity=ae?Nt(1,.55,X):Nt(.1,.2,X)},{duration:620,ease:t}),g=.4,await se.wait(ae?260:420)}function R(){Fe(a,null),g=1,u.color.copy(h),f.material.color.copy(h),f.material.opacity=.34}var E={play:S,reset:R},v=vA();let y;var C=G(v);Kt(C,V=>Fe(r,V),()=>c(r));var w=L(C,2);st(w,16,()=>["heads","tails"],V=>V,(V,se)=>{var Q=pA();let ae;var Y=G(Q),te=Te(Y,!0),O=L(Y),q=Te(O,!0);_e((ie,Se,ye)=>{ae=Ke(Q,1,`call ${se??""}`,"svelte-1qkvodv",ae,{on:c(s)===se,hit:c(a)===se}),Q.disabled=ie,xt(Q,"aria-pressed",c(s)===se),me(te,Se),me(q,ye)},[()=>ln(),()=>ot(se),()=>c(s)===se?ot("call"):""]),Ct("click",Q,()=>T(se)),z(V,Q)});var A=L(w,2),U=G(A);gi(U,{get set(){return e.set},center:!0});var P=L(U);Jn(P,{});var N=L(A,2),k=G(N);{var W=V=>{var se=Ht(),Q=ht(se);st(Q,17,()=>c(m),Zt,(ae,Y)=>{var te=mA(),O=G(te);li(O,{get row(){return c(Y)},size:132}),oi(1,te,()=>wd),z(ae,te)}),z(V,se)},B=V=>{var se=Ht(),Q=ht(se);st(Q,17,()=>c(x),ae=>ae.id,(ae,Y)=>{{let te=oe(()=>c(Y).gone||!c(Y).chance?c(Y).note:"");ys(ae,{get prize(){return c(Y).prize},size:132,get amount(){return c(Y).amount},get corner(){return c(Y).chance},get note(){return c(te)},get gone(){return c(Y).gone},get lock(){return c(Y)}})}}),z(V,se)},ne=oe(()=>!Tn());ke(k,V=>{c(m).length>0?V(W):c(ne)&&V(B,1)})}jt(N,V=>xs?.(V));var K=L(N,2),j=G(K);Ei(j,{});var de=L(j);ui(de,{});var xe=L(de);vi(xe,{});var pe=L(xe);qn(pe,{size:58,wide:240});var ee=L(K,2),ve=G(ee);Yn(ve,{});var Me=L(ee,2),re=G(Me);return ci(re,{}),_e(()=>y=Ke(v,1,"coin svelte-1qkvodv",null,y,{done:c(a)})),z(n,v),Mt(E)}an(["click"]);const Hp=(n,e=Ws)=>{{let t=oe(()=>e().gone||!e().chance?e().note:"");ys(n,{get prize(){return e().prize},size:138,get amount(){return e().amount},get corner(){return e().chance},get note(){return c(t)},get gone(){return e().gone},get lock(){return e()}})}};var _A=ce('<div class="pinned"><!></div>'),xA=ce('<div class="side left scroll svelte-ky4l85"></div> <div class="side right scroll svelte-ky4l85"></div>',1),yA=ce("<span><!></span>"),MA=ce('<div class="rest svelte-ky4l85"></div>'),SA=ce('<div><canvas class="depth"></canvas> <!> <!> <div class="name air svelte-ky4l85"><!><!></div> <!> <div class="foot air svelte-ky4l85"><div class="svelte-ky4l85"><!><!></div> <!> <div class="svelte-ky4l85"><!><!></div></div> <div class="esc svelte-ky4l85"><!></div></div>');function bA(n,e){yt(e,!0);const t=8,i=2,r=5.2,s=Fr(.45,0,.55,1),a=Fr(.6,0,.2,1);let o=tt(void 0),l=tt(null),u=tt([]),f=tt([]);const d=oe(Nn),h=oe(()=>Math.ceil(c(d).length/2));let p,g,x,m,_,M,T,S,R,E,v=0,y=0;function C(){const le=document.createElement("canvas");le.width=le.height=512;const ue=le.getContext("2d");ue.fillStyle="#808080",ue.fillRect(0,0,512,512),ue.translate(256,256),ue.strokeStyle="#fff",ue.lineWidth=9;for(const F of[236,206,96])ue.beginPath(),ue.arc(0,0,F,0,Math.PI*2),ue.stroke();for(let F=0;F<24;F++)ue.save(),ue.rotate(F*Math.PI/12),ue.beginPath(),ue.moveTo(-11,-196),ue.lineTo(0,-132),ue.lineTo(11,-196),ue.stroke(),ue.restore();for(let F=0;F<8;F++)ue.save(),ue.rotate(F*Math.PI/4),ue.beginPath(),ue.moveTo(0,-20),ue.bezierCurveTo(44,-52,30,-84,0,-96),ue.bezierCurveTo(-30,-84,-44,-52,0,-20),ue.stroke(),ue.restore();return new Gd(le)}Ja(()=>{const le=Bc(c(o),{fov:34,at:[0,2.2,14.8],look:[0,2.05,0],bright:.95}),{scene:ue}=le;ue.environmentIntensity=.46,S=vr(getComputedStyle(c(o)).getPropertyValue("--accent")||"#0aaffb"),E=new Xi({color:S,toneMapped:!1});const F=Vn("#1c2436",{rough:.42,metal:.5}),Ne=Vn("#0c1019",{rough:.5,metal:.4}),Pe=Vn("#141a28",{rough:.7,metal:.3}),Ie=Vn("#5f6e8c",{rough:.28,metal:1}),be=new kS("#dfeaff",230,26,.62,.8);be.position.set(0,8.5,9),be.target.position.set(0,2.2,0),ue.add(be,be.target);for(const I of[-1,1]){lt(ue,new yn(.74,r+1.1,.78,3,.05),F,[I*(i+.4),r/2+.05,0]),lt(ue,new yn(1.02,.4,1.1,3,.05),Ie,[I*(i+.4),-.2,0]),lt(ue,new ti(.07,r-.5,.03),E,[I*(i+.4),r/2-.05,.4]);const b=Hs(S,1.5,.5);b.position.set(I*(i+.4),r-.1,.5),ue.add(b)}lt(ue,new ti(i*2+.2,.16,.9),Pe,[0,-.24,0]),lt(ue,new yn(i*2+2.6,.62,.9,3,.06),F,[0,r+.34,.2]),lt(ue,new yn(i*2+2.8,.1,1,2,.03),Ie,[0,r+.02,.2]),lt(ue,new yn(i*2+3.2,.12,1.1,2,.03),Ie,[0,r+.68,.2]);const Qe=new Pa(.075,18,12);p=[-1,1].map(I=>{const b=Hn(ue,[I*i,0,0]),$=-I;lt(b,new ti(i-.012,r,.24),F,[$*i/2,r/2-.1,0]);for(const Ve of[.09,i-.07])lt(b,new ti(.11,r,.32),Ie,[$*Ve,r/2-.1,0]);for(const Ve of[.02,1.35,r-1.55,r-.24])lt(b,new ti(i,.12,.31),Ie,[$*i/2,Ve,0]);lt(b,new ti(i-.42,.9,.28),Ne,[$*i/2,.69,0]),lt(b,new ti(i-.42,.92,.28),Ne,[$*i/2,r-.9,0]);const we=new a0(Qe,Ie,30),Re=new Yt;let Be=0;for(const Ve of[.42,.95,r-1.18,r-.62])for(let De=0;De<5;De++)we.setMatrixAt(Be++,Re.makeTranslation($*(.36+De*.32),Ve,.15));for(let Ve=0;Ve<10;Ve++)we.setMatrixAt(Be++,Re.makeTranslation($*(.36+Ve%2*.3),1.72+Math.floor(Ve/2)*.42,.13));return b.add(we),b});const Je=C();g=Hn(ue,[0,r/2+.02,.24]);const $e=Vn("#7788a8",{rough:.28,metal:1,bumpMap:Je,bumpScale:5});return x=[0,1].map(I=>{const b=new pn(1.02,1.08,.16,48,1,!1,I*Math.PI,Math.PI);return b.rotateX(Math.PI/2),lt(g,b,$e)}),m=lt(ue,new ms(.5,r),new Zi({...ur,uniforms:{tone:{value:S.clone()},power:{value:0}},vertexShader:"varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:"varying vec2 p; uniform vec3 tone; uniform float power; void main(){ float x = abs(p.x - 0.5) * 2.0; float y = smoothstep(0.0, 0.08, p.y) * smoothstep(1.0, 0.92, p.y); gl_FragColor = vec4(mix(tone, vec3(1.0), pow(1.0 - x, 12.0)), power * y * pow(1.0 - x, 3.0)); }"}),[0,r/2-.1,.42]),_=lt(ue,new ms(i*2,r),new Zi({fog:!1,uniforms:{tone:{value:S.clone()},power:{value:0},time:{value:0}},vertexShader:"varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:`varying vec2 p; uniform vec3 tone; uniform float power; uniform float time;
        void main(){ vec2 c = (p - vec2(0.5, 0.46)) * vec2(1.0, 1.3); float r = length(c); float a = atan(c.y, c.x);
        float rays = 0.72 + 0.28 * sin(a * 14.0 + time * 0.6) * sin(a * 5.0 - time * 0.4);
        vec3 hot = mix(tone * 0.55, vec3(1.0, 0.98, 0.93), smoothstep(0.5, 0.02, r));
        gl_FragColor = vec4(hot * rays * power, 1.0); }`}),[0,r/2-.1,-.22]),M=Hs(S,11,0),M.position.set(0,r/2,.2),T=new M0(S,0,18,1.4),T.position.set(0,2.4,1),R=lt(ue,new ms(6.4,8),new Zi({...ur,uniforms:{tone:{value:S.clone()},power:{value:0}},vertexShader:"varying vec2 p; void main(){ p = uv; gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0); }",fragmentShader:"varying vec2 p; uniform vec3 tone; uniform float power; void main(){ float w = 0.24 + (1.0 - p.y) * 0.26; float x = smoothstep(w, w * 0.35, abs(p.x - 0.5)); gl_FragColor = vec4(tone, power * x * pow(p.y, 1.6)); }"}),[0,-.09,4],[-Math.PI/2,0,0]),ue.add(M,T),le.each((I,b)=>_.material.uniforms.time.value=b),Fe(l,le),()=>le.drop()});function w(le){E.color.copy(le);for(const ue of[m,_,R])ue.material.uniforms.tone.value.copy(le);M.material.color.copy(le),T.color.copy(le)}function A(le){v=le,p[0].rotation.y=-le*1.86,p[1].rotation.y=le*1.86}function U(le){_.material.uniforms.power.value=le,R.material.uniforms.power.value=le*.55,M.material.opacity=le*.62,T.intensity=le*34}function P(){for(const le of x)g.add(le),le.position.set(0,0,0),le.rotation.set(0,0,0);g.rotation.z=y=0}async function N(le){if(v===0)return;const ue=_.material.uniforms.power.value;await le.tween(F=>{A(Nt(1,0,F)),U(ue*(1-F));for(const Ne of c(u))Ne.object.scale.setScalar(Math.max(.001,Ne.size*(1-Math.min(1,F*2.4))))},{duration:620,ease:s}),Fe(u,[]),Fe(f,[]),P()}function k(le){const ue=le>5?1.4:1.9;return Array.from({length:le},(F,Ne)=>{const Pe=Ne-(le-1)/2;return[Pe*ue,2.55-Math.abs(Pe)*.09,3.4-Math.abs(Pe)*.22]})}async function W({results:le,run:ue,sound:F}){await N(ue);const Ne=uc(le),Pe=vr(gn(Ne.prize)).lerp(S,Ne.prize.kind==="nothing"||(Ne.prize.rarity??1)<2?.8:.1),Ie=$i(Ne.prize),{eye:be,shake:Qe}=c(l);w(S);for(let b=0;b<2;b++){F("tick");const $=y;await ue.tween(we=>g.rotation.z=y=Nt($,(b+1)*(Math.PI/2),we),{duration:620,ease:a}),c(l).burst(S,{from:[0,r/2,.5],count:18,speed:1.6,up:1.4,size:.06,life:.7})}w(Pe);for(const b of x){const $=new Es().setFromObject(b).getCenter(new he).x<0?0:1;p[$].attach(b)}F("flip"),ue.tween(b=>be.z=Nt(14.8,12.6,b),{duration:1500,ease:s}),await ue.tween(b=>{m.material.uniforms.power.value=b*1.5,m.scale.x=1+b*2,A(b*.018),Qe.size=b*(Ie?.05:.025)},{duration:Ie?900:520,ease:s});const Je=ka(le);Fe(f,Je.slice(t));const $e=k(Math.min(t,Je.length));Fe(u,Je.slice(0,t).map((b,$)=>{const we=new bn;return we.position.set(0,2.3,-.1),we.scale.setScalar(.001),{id:$,object:we,seat:$e[$],size:$e.length>5?.72:$e.length===1?1.3:.96,row:b}})),await Qi();const I=ue.tween(b=>{A(Nt(.018,1,b)),U(b*(Ie?1.5:1.15)),m.material.uniforms.power.value=1.5*Math.max(0,1-b*3),Qe.size=(Ie?.07:.03)*(1-b)},{duration:1500,ease:a});await ue.wait(560),c(l).burst(Pe,{from:[0,2.2,0],count:Ie?380:200,speed:4,up:2.6,fall:1.4,size:Ie?.14:.1,life:2.4}),F("tick"),ue.tween(b=>be.z=Nt(12.6,14.8,b),{duration:1100}),await Promise.all([I,...c(u).map((b,$)=>ue.tween(we=>{const[Re,Be,Ve]=b.seat;b.object.position.set(Re*we,Nt(2.1,Be,we)+Math.sin(we*Math.PI)*.35,Nt(-.1,Ve,we)),b.object.scale.setScalar(Math.max(.001,b.size*Math.min(1,we*1.05)))},{duration:1e3,delay:$*120,ease:Uc}))]),await ue.wait(200)}function B(){A(0),U(0),m.material.uniforms.power.value=0,Fe(u,[]),Fe(f,[]),P(),w(S)}var ne={play:W,reset:B},K=SA();let j;var de=G(K);Kt(de,le=>Fe(o,le),()=>c(o));var xe=L(de,2);{var pe=le=>{var ue=Ht(),F=ht(ue);st(F,17,()=>c(u),Ne=>Ne.id,(Ne,Pe)=>{var Ie=_A(),be=G(Ie);li(be,{get row(){return c(Pe).row},size:196}),jt(Ie,(Qe,Je)=>c(l).pin?.(Qe,Je),()=>({object:c(Pe).object})),z(Ne,Ie)}),z(le,ue)};ke(xe,le=>{c(l)&&le(pe)})}var ee=L(xe,2);{var ve=le=>{var ue=xA(),F=ht(ue);st(F,21,()=>c(d).slice(0,c(h)),Pe=>Pe.id,(Pe,Ie)=>{Hp(Pe,()=>c(Ie))}),jt(F,Pe=>mi?.(Pe));var Ne=L(F,2);st(Ne,21,()=>c(d).slice(c(h)),Pe=>Pe.id,(Pe,Ie)=>{Hp(Pe,()=>c(Ie))}),jt(Ne,Pe=>mi?.(Pe)),z(le,ue)},Me=oe(()=>!Tn());ke(ee,le=>{c(Me)&&le(ve)})}var re=L(ee,2),V=G(re);gi(V,{get set(){return e.set}});var se=L(V);Jn(se,{});var Q=L(re,2);{var ae=le=>{var ue=MA();st(ue,21,()=>c(f),Zt,(F,Ne,Pe)=>{var Ie=yA(),be=G(Ie);li(be,{get row(){return c(Ne)},size:92}),oi(1,Ie,()=>ki,()=>({delay:Pe*30})),z(F,Ie)}),z(le,ue)};ke(Q,le=>{c(f).length>0&&le(ae)})}var Y=L(Q,2),te=G(Y),O=G(te);ui(O,{});var q=L(O);vi(q,{});var ie=L(te,2);qn(ie,{size:62,wide:300});var Se=L(ie,2),ye=G(Se);Ei(ye,{});var H=L(ye);Yn(H,{});var X=L(Y,2),ge=G(X);return ci(ge,{}),_e(()=>j=Ke(K,1,"gate svelte-ky4l85",null,j,{won:c(u).length>0})),z(n,K),Mt(ne)}var wA=ce("<div><!></div>"),EA=ce("<span><!></span>"),TA=ce('<div class="rest svelte-18o5rkb"></div>'),AA=ce('<div class="line scroll svelte-18o5rkb"></div>'),RA=ce('<div><canvas class="depth"></canvas> <!> <!> <div class="name air svelte-18o5rkb"><!><!><!></div> <!> <div class="pay air svelte-18o5rkb"><!><!></div> <div class="deal air svelte-18o5rkb"><!><!></div> <div class="esc svelte-18o5rkb"><!></div></div>');function CA(n,e){yt(e,!0);const t=4,i=10.5,r=2.7,s=1.05,a=.35,o=.5,l=-.42,u=1.2,f=u*Math.cos(Math.PI/6),d=new Pt,h=Fr(.45,0,.55,1),p=Fr(.2,.5,.6,1),g=Fr(.5,0,.9,.6);let x=tt(void 0),m=tt([]),_=tt([]),M=tt(null),T=tt(!1);const S=oe(Nn);let R,E,v,y,C,w,A,U,P,N,k,W=1,B=0,ne=0,K=0;Ja(()=>{const I=Bc(c(x),{fov:28,at:[0,r,i],look:[0,s,0],bright:1.05}),{scene:b}=I;P=vr(getComputedStyle(c(x)).getPropertyValue("--accent")||"#0aaffb");const $=Vn("#273147",{rough:.36,metal:.55}),we=Vn("#0b0f18",{rough:.42,metal:.7}),Re=Vn("#6d7c99",{rough:.24,metal:1});A=new Xi({color:P,toneMapped:!1});const Be=new Wa("#ffffff",2.4);Be.position.set(4,7,6);const Ve=new Wa(P,3);Ve.position.set(-5,3,-5),b.add(Be,Ve),R=Hn(b,[0,.35,0]),E=Hn(R),lt(E,new pn(u,u*.86,1.2,6),we,[0,0,0]),lt(E,new pn(u*1.045,u*1.045,.05,6),A,[0,.42,0]),lt(E,new pn(u*.95,u*.95,.05,6),A,[0,-.44,0]),lt(E,new pn(u*.93,u*.78,.14,6),Re,[0,-.66,0]),lt(E,new pn(u*1.1,u*1.06,.17,6),$,[0,.55,0]),v=lt(E,new pn(u*.94,u*.94,.02,6),new Xi({color:P,toneMapped:!1}),[0,.642,0]),U=[];for(let Ee=0;Ee<6;Ee++){const Ge=Hn(E,[0,0,0],[0,(Ee+.5)*Math.PI/3,0]),ze=Hn(Ge,[0,-.02,f*.955],[.12,0,0]);lt(ze,new yn(.86,.62,.14,3,.05),$,[0,0,.02]),lt(ze,new yn(.42,.1,.06,2,.02),we,[0,.13,.09]),lt(ze,new ti(.3,.028,.03),A,[0,.13,.115]),lt(ze,new yn(.1,.1,.05,2,.02),Re,[-.31,-.2,.08]),lt(ze,new yn(.1,.1,.05,2,.02),Re,[.31,-.2,.08]);const J=Hn(E,[0,0,0],[0,Ee*Math.PI/3,0]);lt(J,new yn(.2,1.22,.2,3,.05),Re,[0,-.02,u*.955],[.13,0,0]),lt(J,new yn(.26,.34,.26,3,.07),$,[0,-.52,u*.9],[.13,0,0]);const Le=Hn(Ge,[0,.645,f*1.06]),Xe=new Jf,Ye=u*.52;Xe.moveTo(-Ye,.02),Xe.lineTo(Ye,.02),Xe.lineTo(.035,f*1.02),Xe.lineTo(-.035,f*1.02);const Oe=new bc(Xe,{depth:.13,bevelEnabled:!0,bevelSize:.028,bevelThickness:.03,bevelSegments:3});Oe.rotateX(-Math.PI/2),lt(Le,Oe,$,[0,.03,0]);const We=new Jf;We.moveTo(-Ye*.56,.16),We.lineTo(Ye*.56,.16),We.lineTo(0,f*.72);const rt=new bc(We,{depth:.03,bevelEnabled:!1});rt.rotateX(-Math.PI/2),lt(Le,rt,Ee%2?we:A,[0,.185,0]),Le.userData.home=Le.position.clone(),U.push(Le)}C=Hs(P,7,.4),C.position.set(0,.6,-1.4),b.add(C);const De=()=>new Zi({...ur,side:di,uniforms:{tone:{value:P.clone()},power:{value:0}},vertexShader:"varying float h; varying float edge; void main(){ h = uv.y; vec4 at = modelViewMatrix * vec4(position, 1.0); edge = abs(dot(normalize(normalMatrix * normal), normalize(-at.xyz))); gl_Position = projectionMatrix * at; }",fragmentShader:"varying float h; varying float edge; uniform vec3 tone; uniform float power; void main(){ gl_FragColor = vec4(tone, power * pow(1.0 - h, 1.8) * pow(edge, 2.2) * 0.8); }"});return y=lt(b,new pn(2.6,u*.8,7,40,1,!0),De(),[0,4.5,0]),N=Array.from({length:t},()=>{const Ee=Hn(b);Ee.visible=!1;const Ge=new Xi({color:P,toneMapped:!1});lt(Ee,new pn(.74,.8,.12,64),we,[0,-.24,0]),lt(Ee,new js(.735,.014,8,96),Ge,[0,-.172,0],[Math.PI/2,0,0]),lt(Ee,new pn(.6,.66,.3,64),$,[0,-.03,0]);for(let Ye=0;Ye<12;Ye++){const Oe=Hn(Ee,[0,-.03,0],[0,Ye*Math.PI/6,0]);lt(Oe,new yn(.05,.22,.03,2,.012),Ye%2?Re:we,[0,0,.635],[-.2,0,0])}lt(Ee,new pn(.66,.62,.07,64),Re,[0,.155,0]),lt(Ee,new pn(.56,.56,.03,64),we,[0,.2,0]),lt(Ee,new js(.5,.012,8,96),Ge,[0,.222,0],[Math.PI/2,0,0]);const ze=lt(Ee,new kc(.42,64),new Xi({...ur,map:Hs("#fff",1).material.map,color:P}),[0,.225,0],[-Math.PI/2,0,0]),J=lt(Ee,new ms(3.4,3.4),new Xi({...ur,map:ze.material.map,color:P,opacity:.3}),[0,-.3,0],[-Math.PI/2,0,0]),Le=lt(Ee,new qo(.8,.83,96),new Xi({...ur,color:P,opacity:0,side:di}),[0,-.29,0],[-Math.PI/2,0,0]),Xe=lt(Ee,new pn(.85,.42,3.4,32,1,!0),De(),[0,1.96,0]);return{node:Ee,ray:Xe,ripple:Le,tint:Ye=>[Ge,ze.material,J.material,Le.material].forEach(Oe=>Oe.color.copy(Ye))}}),k=Array.from({length:t},()=>{const Ee=Hs("#ffffff",1,1);return Ee.visible=!1,b.add(Ee),Ee}),w=lt(b,new qo(.94,1,72),new Xi({...ur,color:P,opacity:0,side:di}),[0,.9,0],[-Math.PI/2,0,0]),I.each((Ee,Ge)=>{if(R.rotation.y+=Ee*.32*W,W===1&&(R.position.y=a+Math.sin(Ge*1.3)*.05),!c(T)||(c(m).forEach((J,Le)=>{J.object.position.y=J.top+.96+Math.sin(Ge*1.5+Le*1.4)*.035,N[Le].ripple.scale.setScalar(1+(Ge*.4+Le*.27)%1*.55),N[Le].ripple.material.opacity=(1-(Ge*.4+Le*.27)%1)*(J.big?.8:.4)}),ne+=Ee,ne<.45))return;ne=0;const ze=c(m)[K=(K+1)%c(m).length];I.burst(ze.color,{from:[ze.seat[0],ze.top,ze.seat[2]],count:ze.big?16:7,speed:.75,up:.7,fall:-.5,size:.055,life:1.9})}),Fe(M,I),()=>I.drop()});function j(I){for(const b of[A,v.material,C.material,w.material])b.color.copy(I);y.material.uniforms.tone.value.copy(I)}function de(I){B=I,U.forEach(b=>{b.visible=!0,b.position.copy(b.userData.home),b.rotation.set(I*2.05,0,0)})}function xe(I){B=1,U.forEach((b,$)=>{const{home:we}=b.userData;b.position.set(Math.sin($*2.1)*I*1.2,we.y+I*(9+$%3*1.4),we.z+I*(1.6+$%2)),b.rotation.set(I*(7+$),I*($-2.5),I*($%2?3:-4)),b.visible=I<1})}function pe(I){return Array.from({length:I},(b,$)=>{const we=$-(I-1)/2;return[we*1.72,l,1.5-Math.abs(we)*.42]})}function ee(){Fe(m,[]),Fe(_,[]);for(const I of N)I.node.visible=!1;for(const I of k)I.visible=!1}async function ve(I){if(B===0&&c(m).length===0)return;Fe(T,!1);const b=c(M).aim.y;de(0),j(P),R.position.y=a,R.visible=!0,await I.tween($=>{R.scale.setScalar(Math.max(.001,$)),c(M).aim.y=Nt(b,s,$),y.material.uniforms.power.value*=1-$;for(const we of N)we.node.position.y=Nt(l,l-3,$);for(const we of c(m))we.object.scale.setScalar(Math.max(.001,1.3-$*2))},{duration:420}),ee()}async function Me(I,b,$,we){const Re=N[we],Be=k[we],[Ve,De,Ee]=$.seat,Ge=De+.42;await I.tween(ze=>{Be.position.set(Ve,Nt(9.5,Ge,ze),Ee),Be.scale.set(.8,Nt(3.4,.9,ze),1)},{duration:520,delay:we*210,ease:g}),Be.visible=!1,b($.big?"rare":"tick"),c(M).burst($.color,{from:[Ve,Ge,Ee],count:$.big?190:70,speed:$.big?3.4:2,up:$.big?5:2.6,size:$.big?.14:.1,life:1.2}),c(M).shake.size=$.big?.1:.035,I.tween(ze=>c(M).shake.size=($.big?.1:.035)*(1-ze),{duration:320}),await I.tween(ze=>{Re.tint(d.copy(P).lerp($.color,ze)),Re.ray.material.uniforms.tone.value.copy($.color),Re.ray.material.uniforms.power.value=Nt(2.2,$.big?1:.42,ze),$.object.scale.setScalar(Math.max(.001,ze*1.3)),$.object.position.y=Ge+Nt(.4,.96,ze)},{duration:460})}async function re({results:I,run:b,sound:$}){await ve(b);const we=uc(I),Re=vr(gn(we.prize)),Be=$i(we.prize),{eye:Ve,aim:De,shake:Ee}=c(M),Ge=Be?5:3;W=0,b.tween(Oe=>Ve.z=Nt(i,8.4,Oe),{duration:Ge*330,ease:h});for(let Oe=0;Oe<Ge;Oe++){const We=(Oe+1)/Ge;$("tick"),await b.tween(rt=>{const qe=Math.sin(rt*Math.PI*4)*(1-rt);R.rotation.z=qe*.1*We,R.rotation.x=Math.cos(rt*Math.PI*5)*(1-rt)*.05*We,R.position.y=a+Math.sin(rt*Math.PI)*.22*We,de(Math.abs(qe)*.07*We),C.material.opacity=.4+We*.35,A.color.copy(P).lerp(Re,We*rt)},{duration:330,ease:rt=>rt})}R.rotation.x=R.rotation.z=0,await b.tween(Oe=>R.scale.set(1+Oe*.07,1-Oe*.17,1+Oe*.07),{duration:170,ease:h}),j(Re),$("flip");const ze=I.length<=t?I.map(Oe=>({...Oe,times:1})):ka(I),J=ze.slice(0,t),Le=pe(J.length),Ye=J.map((Oe,We)=>We%2?J.length-1-(We>>1):We>>1).map((Oe,We)=>{const rt=J[Oe],qe=new bn;return qe.position.set(Le[We][0],Le[We][1]+.8,Le[We][2]),qe.scale.setScalar(.001),{id:We,object:qe,top:Le[We][1]+.42,seat:Le[We],row:rt,tone:gn(rt.prize),color:vr(gn(rt.prize)),big:$i(rt.prize)}});Ye.forEach((Oe,We)=>{k[We].visible=!0,k[We].material.color.copy(Oe.color),N[We].node.position.set(Oe.seat[0],l-3,Oe.seat[2]),N[We].tint(P),N[We].ripple.material.opacity=0,N[We].ray.material.uniforms.power.value=0,N[We].node.visible=!0}),c(M).burst(Re,{from:[0,1,0],count:Be?340:190,speed:Be?5:3.6,up:Be?12:10,size:Be?.2:.15,life:1.6}),c(M).burst("#ffffff",{from:[0,1,0],count:60,speed:2.4,up:13,size:.1,life:1}),Ee.size=Be?.12:.07,b.tween(Oe=>Ee.size=(Be?.12:.07)*(1-Oe),{duration:520}),b.tween(Oe=>{w.scale.setScalar(1+Oe*7),w.material.opacity=(1-Oe)*.9},{duration:760}),b.tween(xe,{duration:1150,ease:p}),b.tween(Oe=>{R.scale.set(Nt(1.07,1,Oe),Nt(.83,1,Oe),Nt(1.07,1,Oe))},{duration:260}),b.tween(Oe=>{C.material.opacity=Nt(1,.55,Oe),y.material.uniforms.power.value=Nt(Be?1.9:1.4,.7,Oe)},{duration:900}),b.tween(Oe=>{R.scale.set(1-Oe*.999,1+Oe*1.6,1-Oe*.999),!(Oe<1)&&(R.visible=!1,c(M).burst(Re,{from:[0,.6,0],count:120,speed:3,up:3,size:.12,life:1}))},{duration:420,delay:420,ease:h}),await Promise.all([b.tween(Oe=>{De.y=Nt(s,6.4,Oe),Ve.y=Nt(r,1.5,Oe),Ve.z=Nt(8.4,11.5,Oe)},{duration:820,delay:110,ease:h}),...Ye.map((Oe,We)=>b.tween(rt=>{const qe=We-(Ye.length-1)/2;k[We].position.set(qe*.95*rt,Nt(.9,7.6+We%2*.7,rt),.4*rt),k[We].scale.set(Nt(.4,Oe.big?2:1.3,rt),Nt(3.6,Oe.big?2:1.3,rt),1)},{duration:900,delay:We*80,ease:Uc}))]),Fe(m,Ye),Fe(_,[]),await Qi(),await b.wait(Be?420:160),b.tween(Oe=>{N.forEach((We,rt)=>We.node.position.y=Nt(l-3,l,Math.min(1,Oe*1.12-rt*.03))),y.material.uniforms.power.value=Nt(.7,0,Oe),C.material.opacity=Nt(.55,.3,Oe)},{duration:620}),b.tween(Oe=>{De.y=Nt(6.4,o,Oe),Ve.y=Nt(1.5,r,Oe),Ve.z=Nt(11.5,i,Oe)},{duration:760,ease:h}),await b.wait(280),await Promise.all(Ye.map((Oe,We)=>Me(b,$,Oe,We))),Fe(_,ze.slice(t)),Fe(T,!0),await b.wait(200)}function V(){ee(),de(0),Fe(T,!1),W=1,R.visible=!0,R.scale.setScalar(1),R.position.set(0,a,0),c(M).eye.set(0,r,i),c(M).aim.y=s,y.material.uniforms.power.value=0,C.material.opacity=.4,j(P)}var se={play:re,reset:V},Q=RA();let ae;var Y=G(Q);Kt(Y,I=>Fe(x,I),()=>c(x));var te=L(Y,2);{var O=I=>{var b=Ht(),$=ht(b);st($,17,()=>c(m),we=>we.id,(we,Re)=>{var Be=wA();let Ve;var De=G(Be);li(De,{get row(){return c(Re).row},size:188}),jt(Be,(Ee,Ge)=>c(M).pin?.(Ee,Ge),()=>({object:c(Re).object})),_e(()=>{Ve=Ke(Be,1,"pinned svelte-18o5rkb",null,Ve,{big:c(Re).big,lit:c(T)}),_t(Be,`--own:${c(Re).tone??""}`)}),z(we,Be)}),z(I,b)};ke(te,I=>{c(M)&&I(O)})}var q=L(te,2);{var ie=I=>{var b=TA();st(b,21,()=>c(_),Zt,($,we,Re)=>{var Be=EA(),Ve=G(Be);li(Ve,{get row(){return c(we)},size:92}),oi(1,Be,()=>ki,()=>({delay:Re*30})),z($,Be)}),z(I,b)};ke(q,I=>{c(_).length>0&&I(ie)})}var Se=L(q,2),ye=G(Se);Jn(ye,{});var H=L(ye);gi(H,{get set(){return e.set}});var X=L(H);Ei(X,{});var ge=L(Se,2);{var le=I=>{var b=AA();st(b,21,()=>c(S),$=>$.id,($,we)=>{{let Re=oe(()=>c(we).gone||!c(we).chance?c(we).note:"");ys($,{get prize(){return c(we).prize},size:122,get amount(){return c(we).amount},get corner(){return c(we).chance},get note(){return c(Re)},get gone(){return c(we).gone},get lock(){return c(we)}})}}),jt(b,$=>mi?.($)),z(I,b)},ue=oe(()=>!Tn()&&!ln()&&c(m).length===0);ke(ge,I=>{c(ue)&&I(le)})}var F=L(ge,2),Ne=G(F);ui(Ne,{});var Pe=L(Ne);vi(Pe,{});var Ie=L(F,2),be=G(Ie);Yn(be,{});var Qe=L(be);qn(Qe,{size:62,wide:290});var Je=L(Ie,2),$e=G(Je);return ci($e,{}),_e(()=>ae=Ke(Q,1,"lootbox svelte-18o5rkb",null,ae,{won:c(m).length>0})),z(n,Q),Mt(se)}var PA=ce('<span class="purse svelte-1he8ozz"><!><b class="svelte-1he8ozz"> </b><span> </span></span>');function O0(n,e){yt(e,!1),_d();var t=Ht(),i=ht(t);st(i,1,Xx,r=>r.id,(r,s)=>{var a=PA(),o=G(a);Vt(o,{get prize(){return c(s)},size:40,tone:"var(--accent)",price:!0});var l=L(o),u=Te(l,!0),f=L(l),d=Te(f,!0);_e(()=>{me(u,c(s).held),me(d,c(s).label)}),z(r,a)}),z(n,t),Mt()}const Vp=new Map;var LA=ce('<small class="svelte-1m3gdzq"> </small>'),NA=ce('<span class="less svelte-1m3gdzq"><!></span> <span class="art svelte-1m3gdzq"><!></span> <span class="words svelte-1m3gdzq"><small class="svelte-1m3gdzq"> </small> <b class="svelte-1m3gdzq"> </b> <span> </span></span> <span class="foot svelte-1m3gdzq"><!></span>',1),IA=ce('<button type="button"><span class="turn svelte-1m3gdzq"><span class="side back svelte-1m3gdzq"><span class="sign svelte-1m3gdzq"><!></span></span> <span class="side face svelte-1m3gdzq"><!></span></span></button>'),DA=ce("<!> ",1),UA=ce("<!> <!>",1),OA=ce('<b class="svelte-1m3gdzq"> </b>'),kA=ce('<div class="market svelte-1m3gdzq"><div class="top air svelte-1m3gdzq"><span class="title svelte-1m3gdzq"><b class="svelte-1m3gdzq"> </b><!></span> <!> <!> <!></div> <div class="row svelte-1m3gdzq"></div> <div class="low air svelte-1m3gdzq"><span class="clock svelte-1m3gdzq"><!></span> <div class="deal svelte-1m3gdzq"><!> <!></div></div></div>');function FA(n,e){yt(e,!0);const t=Un(()=>`${e.set.name}:${Z.state.term}`);let i=tt(ii(Un(()=>new URLSearchParams(location.search).has("turned")?e.set.prizes.map(N=>N.id):[...Vp.get(t)??[]])));const r=oe(()=>Nn().sort((N,k)=>N.place-k.place)),s=oe(()=>c(r).every(N=>c(i).includes(N.id))),a=oe(Mv);Mn(()=>{Vp.set(t,[...c(i)])});function o(N){ln()||(c(i).includes(N.id)?N.can&&bd(N.place):(Fe(i,[...c(i),N.id],!0),Gn("sound",{name:$i(N.prize)?"rare":"flip"})))}async function l({run:N,sound:k}){k("flip"),await N.wait(500)}var u={play:l},f=kA(),d=G(f),h=G(d),p=G(h),g=Te(p,!0),x=L(p);{var m=N=>{var k=LA(),W=Te(k,!0);_e(()=>me(W,e.set.description)),z(N,k)};ke(x,N=>{e.set.description&&N(m)})}var _=L(h,2);Jn(_,{});var M=L(_,2);O0(M,{});var T=L(M,2);ci(T,{});var S=L(d,2);st(S,23,()=>c(r),N=>N.id,(N,k,W)=>{const B=oe(()=>c(i).includes(c(k).id));var ne=IA();let K;var j=G(ne),de=G(j),xe=G(de),pe=G(xe);{let re=oe(()=>e.set.icon??"question");bs(pe,{get icon(){return c(re)},size:58})}var ee=L(de,2),ve=G(ee);{var Me=re=>{var V=NA(),se=ht(V),Q=G(se);{var ae=Pe=>{var Ie=qs();_e(()=>me(Ie,`-${c(k).off??""}%`)),z(Pe,Ie)};ke(Q,Pe=>{c(k).off&&Pe(ae)})}var Y=L(se,2),te=G(Y);Vt(te,{get prize(){return c(k).prize},size:186});var O=L(Y,2),q=G(O),ie=Te(q,!0),Se=L(q,2),ye=Te(Se,!0),H=L(Se,2);let X;var ge=Te(H,!0),le=L(O,2),ue=G(le);{var F=Pe=>{tl(Pe,{get prices(){return c(k).prices},size:30})},Ne=Pe=>{var Ie=qs();_e(()=>me(Ie,c(k).note)),z(Pe,Ie)};ke(ue,Pe=>{c(k).can?Pe(F):Pe(Ne,-1)})}_e(Pe=>{me(ie,Pe),me(ye,c(k).prize.label),X=Ke(H,1,"svelte-1m3gdzq",null,X,{money:c(k).prize.kind==="account"}),me(ge,c(k).amount)},[()=>Oa(Z.rarities,c(k).prize.rarity).label]),z(re,V)};ke(ve,re=>{c(B)&&re(Me)})}_e((re,V,se)=>{_t(ne,`--i:${c(W)??""};--own:${c(k).tone??""}`),xt(ne,"aria-label",re),K=Ke(ne,1,"svelte-1m3gdzq",null,K,{open:c(B),on:V,off:!c(k).can,big:se})},[()=>c(B)?c(k).prize.label:ot("market_hint"),()=>Z.picks.includes(c(k).place),()=>$i(c(k).prize)]),Ct("click",ne,()=>o(c(k))),z(N,ne)}),jt(S,N=>xs?.(N));var R=L(S,2),E=G(R),v=G(E);{var y=N=>{var k=DA(),W=ht(k);Ln(W,{name:"clock",size:20});var B=L(W,1,!0);_e(ne=>me(B,ne),[()=>Ut(ot("changes"),Wr(c(a),Z.locale))]),z(N,k)};ke(v,N=>{c(a)!=null&&N(y)})}var C=L(E,2),w=G(C);{var A=N=>{var k=UA(),W=ht(k);{var B=j=>{ui(j,{})},ne=oe(()=>dc().length>1);ke(W,j=>{c(ne)&&j(B)})}var K=L(W,2);qn(K,{size:60,wide:290}),z(N,k)},U=N=>{var k=OA(),W=Te(k,!0);_e(B=>me(W,B),[()=>ot("market_hint")]),z(N,k)};ke(w,N=>{c(s)&&Z.picks.length>0?N(A):c(s)||N(U,1)})}var P=L(w,2);return Yn(P,{}),_e(()=>{_t(f,`--n:${c(r).length??""}`),me(g,Z.title||e.set.label)}),z(n,f),Mt(u)}an(["click"]);var zA=ce("<small> </small>"),BA=ce('<span class="svelte-u77tb4"><!></span>'),GA=ce('<span class="secret svelte-u77tb4"><!><span> </span></span>'),HA=ce('<button type="button"><span class="mark svelte-u77tb4"></span> <!> <span class="what svelte-u77tb4"><b class="svelte-u77tb4"> </b><small class="svelte-u77tb4"> </small></span> <span class="right svelte-u77tb4"><b> </b><!></span></button>'),VA=ce('<i class="svelte-u77tb4"><!></i>'),WA=ce('<div role="presentation"><span class="lamp svelte-u77tb4"></span> <!> <b class="svelte-u77tb4"> </b> <span class="svelte-u77tb4"><em> </em><small class="svelte-u77tb4"> </small></span> <!></div>'),XA=ce('<b class="svelte-u77tb4"> </b> ',1),qA=ce('<p class="tell svelte-u77tb4"><!></p>'),YA=ce('<div class="pay svelte-u77tb4"><!><!></div>'),JA=ce('<button type="button" class="shut r-pill svelte-u77tb4"> </button>'),ZA=ce('<div class="panel dim svelte-u77tb4"><section><header class="svelte-u77tb4"><span class="box svelte-u77tb4"><!></span> <span class="names svelte-u77tb4"><b class="svelte-u77tb4"> </b> <span> </span> <!></span></header> <!> <div><!></div> <!> <!> <!> <footer class="svelte-u77tb4"><!><!></footer></section> <div class="say air svelte-u77tb4"><!></div></div>');function Wp(n,e){yt(e,!0);let t=tt(void 0),i=tt(void 0),r=tt(0),s=tt(-1),a=tt(0),o=tt(null);const l=oe(()=>e.set.kind==="pick"?Nn().sort((ge,le)=>ge.place-le.place):Nn()),u=oe(ji),f=oe(Sd),d=oe(()=>dc().length<2&&c(f).length===1&&c(f)[0].thing.kind==="item"&&c(f)[0].thing.label===e.set.label?c(f)[0]:null),h=oe(()=>c(l).find(ge=>ge.id===c(o))??c(l).find(ge=>Z.picks.includes(ge.place))),p=oe(()=>!Tn()&&c(l).some(ge=>ge.prize.description)),g=oe(()=>c(u).length>6?98:c(u).length>1?128:200),x=oe(()=>e.set.image?[e.set.image]:[]);async function m({row:ge,results:le,run:ue,sound:F}){if(Fe(r,c(t).offsetHeight,!0),Fe(a,0),ue.move(c(i),[{transform:"rotate(0deg)"},{transform:"rotate(-6deg)"},{transform:"rotate(6deg)"},{transform:"rotate(0deg)"}],{duration:420,easing:Ad}),e.set.kind==="all")for(let Ne=0;Ne<c(l).length;Ne++)Fe(a,Ne+1),F("tick"),await ue.wait(Math.max(50,420/c(l).length));else if(e.set.kind==="random"&&!Tn()&&c(l).length>1){const Ne=c(l).map((be,Qe)=>be.kind?-1:Qe).filter(be=>be>=0),Pe=[ge,...le].map(be=>Ne.findIndex(Qe=>c(l)[Qe].id===be.top)).find(be=>be>=0)??0,Ie=Cx(Ne.length,Pe);for(let be=0;be<Ie.length;be++)Fe(s,Ne[Ie[be]],!0),F("tick"),await ue.wait(50+300*Math.pow(be/(Ie.length-1),5));F("flip"),await ue.wait(420)}else await ue.wait(420)}function _(){Fe(s,-1),Fe(a,0),Fe(r,0)}var M={play:m,reset:_},T=ZA(),S=G(T);let R;var E=G(S),v=G(E),y=G(v);{var C=ge=>{cv(ge,{get srcs(){return c(x)},eager:!0})},w=ge=>{Vt(ge,{get prize(){return c(d).thing},size:76})},A=ge=>{{let le=oe(()=>e.set.icon??"gift");bs(ge,{get icon(){return c(le)},size:34})}};ke(y,ge=>{c(x).length?ge(C):c(d)?ge(w,1):ge(A,-1)})}Kt(v,ge=>Fe(i,ge),()=>c(i));var U=L(v,2),P=G(U),N=Te(P,!0),k=L(P,2),W=Te(k,!0),B=L(k,2);{var ne=ge=>{var le=zA();let ue;var F=Te(le,!0);_e(Ne=>{ue=Ke(le,1,"svelte-u77tb4",null,ue,{lacking:c(d).lacking}),me(F,Ne)},[()=>Ut(ot("have"),c(d).held)]),z(ge,le)};ke(B,ge=>{c(d)&&ge(ne)})}var K=L(E,2);Jn(K,{});var j=L(K,2);let de;var xe=G(j);{var pe=ge=>{var le=Ht(),ue=ht(le);st(ue,17,()=>c(u),Zt,(F,Ne,Pe)=>{var Ie=BA(),be=G(Ie);li(be,{get row(){return c(Ne)},get size(){return c(g)}}),oi(1,Ie,()=>ki,()=>({delay:Pe*30})),z(F,Ie)}),z(ge,le)},ee=oe(()=>Sn()),ve=ge=>{var le=GA(),ue=G(le);Ln(ue,{name:"question",size:96});var F=L(ue),Ne=Te(F,!0);_e(Pe=>me(Ne,Pe),[()=>ot("unknown")]),z(ge,le)},Me=oe(()=>Tn()),re=ge=>{var le=Ht(),ue=ht(le);st(ue,17,()=>c(l),F=>F.id,(F,Ne)=>{const Pe=oe(()=>Z.picks.includes(c(Ne).place));var Ie=HA();let be;var Qe=L(G(Ie),2);Vt(Qe,{get prize(){return c(Ne).prize},size:52});var Je=L(Qe,2),$e=G(Je),I=Te($e,!0),b=L($e),$=Te(b,!0),we=L(Je,2),Re=G(we);let Be;var Ve=Te(Re,!0),De=L(Re);{var Ee=Ge=>{tl(Ge,{get prices(){return c(Ne).prices},size:22})};ke(De,Ge=>{c(Ne).prices.length&&Ge(Ee)})}_e(Ge=>{be=Ke(Ie,1,"row svelte-u77tb4",null,be,{on:c(Pe)}),xt(Ie,"aria-pressed",c(Pe)),Ie.disabled=Ge,_t(Ie,`--own:${c(Ne).tone??""}`),me(I,c(Ne).prize.label),me($,c(Ne).note),Be=Ke(Re,1,"svelte-u77tb4",null,Be,{money:c(Ne).prize.kind==="account"}),me(Ve,c(Ne).amount)},[()=>!c(Ne).can||ln()]),Ct("click",Ie,()=>bd(c(Ne).place)),tn("pointerenter",Ie,()=>Fe(o,c(Ne).id,!0)),tn("pointerleave",Ie,()=>Fe(o,null)),z(F,Ie)}),z(ge,le)},V=ge=>{var le=Ht(),ue=ht(le);st(ue,19,()=>c(l),F=>F.id,(F,Ne,Pe)=>{var Ie=WA();let be;var Qe=L(G(Ie),2);Vt(Qe,{get prize(){return c(Ne).prize},size:66});var Je=L(Qe,2),$e=Te(Je,!0),I=L(Je,2),b=G(I);let $;var we=Te(b,!0),Re=L(b),Be=Te(Re,!0),Ve=L(I,2);{var De=Ee=>{var Ge=VA(),ze=G(Ge);ta(ze,{get g(){return c(Ne)},size:24}),z(Ee,Ge)};ke(Ve,Ee=>{c(Ne).target&&Ee(De)})}_e(()=>{be=Ke(Ie,1,"cell svelte-u77tb4",null,be,{lit:c(s)===c(Pe),got:c(Pe)<c(a),gone:c(Ne).gone}),_t(Ie,`--own:${c(Ne).tone??""}`),me($e,c(Ne).prize.label),$=Ke(b,1,"svelte-u77tb4",null,$,{money:c(Ne).prize.kind==="account"}),me(we,c(Ne).amount),me(Be,c(Ne).gone?c(Ne).note:c(Ne).chance||(c(Ne).kind?c(Ne).note:""))}),tn("pointerenter",Ie,()=>Fe(o,c(Ne).id,!0)),tn("pointerleave",Ie,()=>Fe(o,null)),z(F,Ie)}),z(ge,le)};ke(xe,ge=>{c(ee)?ge(pe):c(Me)?ge(ve,1):e.set.kind==="pick"?ge(re,2):ge(V,-1)})}Kt(j,ge=>Fe(t,ge),()=>c(t)),jt(j,ge=>mi?.(ge));var se=L(j,2);{var Q=ge=>{var le=qA(),ue=G(le);{var F=Ie=>{var be=XA(),Qe=ht(be),Je=Te(Qe,!0),$e=L(Qe);_e(()=>{me(Je,c(h).prize.label),me($e,` ${c(h).prize.description??c(h).note??""}`)}),z(Ie,be)},Ne=oe(()=>c(h)&&!Sn()),Pe=Ie=>{var be=qs();_e(()=>me(be,e.set.description)),z(Ie,be)};ke(ue,Ie=>{c(Ne)?Ie(F):e.set.description&&Ie(Pe,1)})}z(ge,le)};ke(se,ge=>{c(p)&&ge(Q)})}var ae=L(se,2);Ei(ae,{});var Y=L(ae,2);{var te=ge=>{var le=YA(),ue=G(le);{var F=Pe=>{{let Ie=oe(()=>dc().length>2);ui(Pe,{get column(){return c(Ie)}})}};ke(ue,Pe=>{c(d)||Pe(F)})}var Ne=L(ue);vi(Ne,{}),z(ge,le)};ke(Y,ge=>{(!c(d)||e.set.most>1)&&ge(te)})}var O=L(Y,2),q=G(O);{var ie=ge=>{var le=JA(),ue=Te(le,!0);_e(F=>me(ue,F),[()=>ot("close")]),Ct("click",le,()=>cr.close()),z(ge,le)},Se=oe(()=>!Sn());ke(q,ge=>{c(Se)&&ge(ie)})}var ye=L(q);qn(ye,{size:48,wide:0});var H=L(S,2),X=G(H);return Yn(X,{}),_e((ge,le,ue)=>{R=Ke(S,1,"r-win r-cap svelte-u77tb4",null,R,{busy:ge}),me(N,Z.title||e.set.label),me(W,le),de=Ke(j,1,`body scroll ${e.set.kind??""}`,"svelte-u77tb4",de,{won:ue}),_t(j,c(r)?`height:${c(r)}px`:"")},[()=>ln(),()=>Yx(),()=>Sn()]),z(n,T),Mt(M)}an(["click"]);var KA=ce("<div><!></div>"),Xp=ce("<span><!></span>"),QA=ce('<div><div class="top air svelte-4m175e"><!><!></div> <div class="esc svelte-4m175e"><!></div> <div class="band svelte-4m175e"><div class="track svelte-4m175e"></div> <span class="mark svelte-4m175e"></span></div> <div class="shelf svelte-4m175e"><!></div> <div class="deal air svelte-4m175e"><!><!><!><!></div> <div class="say air svelte-4m175e"><!></div></div>');function $A(n,e){yt(e,!0);const t=8;let i=tt(void 0),r=tt(Un(()=>Rh(e.set.prizes,ps(),ko(e.set.prizes,ps()),{length:t,tail:t}).strip)),s=tt(t),a=tt(null);const o=oe(Nn),l=oe(ji),u=K=>`translate3d(calc(${-K} * var(--step)), 0, 0)`;async function f({row:K,run:j,sound:de}){Fe(a,null);const xe=c(r).slice(c(s)-t,c(s)+t+1),pe=Rh(e.set.prizes,ps(),{...K.prize,count:K.count,most:void 0},{lead:xe,length:xe.length+40,tail:t});Fe(r,pe.strip),Fe(s,t),await Qi();const ee=c(i).scrollWidth/c(r).length,ve=pe.at+(Math.random()-.5)*.7,Me=Ev(de);await j.move(c(i),[{transform:u(t)},{transform:u(ve)}],{duration:5600,easing:Td,onframe:re=>Me(Math.round(-Tv(re).m41/ee))}),await j.move(c(i),[{transform:u(ve)},{transform:u(pe.at)}],{duration:300}),Fe(s,pe.at,!0),Fe(a,K),await j.wait(250)}function d(){Fe(a,null)}var h={play:f,reset:d},p=QA();let g;var x=G(p),m=G(x);gi(m,{get set(){return e.set},center:!0});var _=L(m);Jn(_,{});var M=L(x,2),T=G(M);ci(T,{});var S=L(M,2),R=G(S);_t(R,"--at:8"),st(R,21,()=>c(r),Zt,(K,j,de)=>{var xe=KA();let pe;var ee=G(xe);{let ve=oe(()=>Xr(c(j),c(j).count,c(j).most)),Me=oe(()=>Tn()&&!(c(a)&&de===c(s)));ys(ee,{get prize(){return c(j)},size:184,tall:1.14,get amount(){return c(ve)},get hidden(){return c(Me)},plain:!0})}_e(()=>pe=Ke(xe,1,"card svelte-4m175e",null,pe,{on:c(a)&&de===c(s)})),z(K,xe)}),Kt(R,K=>Fe(i,K),()=>c(i));var E=L(S,2),v=G(E);{var y=K=>{var j=Ht(),de=ht(j);st(de,17,()=>c(l),Zt,(xe,pe,ee)=>{var ve=Xp(),Me=G(ve);li(Me,{get row(){return c(pe)},size:108}),oi(1,ve,()=>ki,()=>({delay:ee*30})),z(xe,ve)}),z(K,j)},C=oe(()=>Ka()),w=K=>{var j=Ht(),de=ht(j);st(de,17,()=>c(o),xe=>xe.id,(xe,pe)=>{var ee=Xp(),ve=G(ee);{let Me=oe(()=>c(pe).gone||!c(pe).chance?c(pe).note:"");ys(ve,{get prize(){return c(pe).prize},size:108,get amount(){return c(pe).amount},get corner(){return c(pe).chance},get note(){return c(Me)},get gone(){return c(pe).gone},get lock(){return c(pe)}})}oi(1,ee,()=>ki),z(xe,ee)}),z(K,j)},A=oe(()=>!Tn());ke(v,K=>{c(C)?K(y):c(A)&&K(w,1)})}jt(E,K=>xs?.(K));var U=L(E,2),P=G(U);Ei(P,{});var N=L(P);ui(N,{});var k=L(N);vi(k,{});var W=L(k);qn(W,{size:52,wide:250});var B=L(U,2),ne=G(B);return Yn(ne,{}),_e(K=>{g=Ke(p,1,"reel svelte-4m175e",null,g,{hit:c(a)}),_t(p,`--tone:${K??""}`)},[()=>c(a)?gn(c(a).prize):"var(--accent)"]),z(n,p),Mt(h)}var jA=ce('<div class="prize svelte-mnktss"><!> <span class="svelte-mnktss"><b> </b><small class="svelte-mnktss"> </small><em class="svelte-mnktss"> </em></span></div>'),e3=ce('<li class="svelte-mnktss"><!><b class="svelte-mnktss"> </b><span class="svelte-mnktss"> </span></li>'),t3=ce('<li><!><b> </b><span class="svelte-mnktss"> </span><!></li>'),n3=ce('<div class="scratch svelte-mnktss"><div class="ticket svelte-mnktss"><div class="sheet svelte-mnktss"><div><!> <canvas></canvas></div></div> <div class="stub svelte-mnktss"><div class="row svelte-mnktss"><!><!></div> <!> <ul class="scroll svelte-mnktss"><!></ul> <!> <div class="row svelte-mnktss"><!><!></div> <!> <!></div></div></div>');function i3(n,e){yt(e,!0);const t=18,i=9,r=.48;let s=tt(void 0),a=tt(void 0),o=tt(null),l=tt(!1),u=tt(!1),f=null,d=new Set,h=null;const p=oe(()=>c(o)?qr(c(o)):null),g=oe(()=>Nn().filter(Y=>Y.prize.kind!=="nothing")),x=oe(ji);function m(){const Y=window.devicePixelRatio||1,te=c(a).width=Math.round(c(a).clientWidth*Y),O=c(a).height=Math.round(c(a).clientHeight*Y),q=c(a).getContext("2d"),ie=q.createLinearGradient(0,0,te,O);for(const[Se,ye]of[[0,"#2c374d"],[.28,"#55647f"],[.5,"#33405a"],[.76,"#62728f"],[1,"#2a3549"]])ie.addColorStop(Se,ye);q.globalCompositeOperation="source-over",q.fillStyle=ie,q.fillRect(0,0,te,O),q.strokeStyle="rgba(255, 255, 255, 0.07)",q.lineWidth=Math.max(1,O/120);for(let Se=-O;Se<te;Se+=O/9)q.beginPath(),q.moveTo(Se,O),q.lineTo(Se+O,0),q.stroke();q.fillStyle="#e8eef8",q.font=`600 ${Math.round(O/11)}px "Bai Jamjuree", "Noto Sans Thai", sans-serif`,q.textAlign="center",q.textBaseline="middle",q.fillText(ot("scratch_hint"),te/2,O/2)}Ja(()=>{m(),document.fonts?.ready.then(()=>c(a)&&!c(o)&&m())});function _(Y){const te=c(a).getBoundingClientRect();return{x:(Y.clientX-te.left)/te.width,y:(Y.clientY-te.top)/te.height}}function M(Y){if(!c(u))return;const{x:te,y:O}=_(Y),q=c(a).getContext("2d"),{width:ie,height:Se}=c(a),ye=f??{x:te,y:O};q.globalCompositeOperation="destination-out",q.lineCap="round",q.lineWidth=Se*.24,q.beginPath(),q.moveTo(ye.x*ie,ye.y*Se),q.lineTo(te*ie+.01,O*Se),q.stroke();const H=Math.ceil(Math.hypot((te-ye.x)*t,(O-ye.y)*i))||1;for(let X=0;X<=H;X++){const ge=Math.floor((ye.x+(te-ye.x)*X/H)*t),le=Math.floor((ye.y+(O-ye.y)*X/H)*i);for(const ue of[-1,0,1])ge>=0&&ge<t&&le+ue>=0&&le+ue<i&&d.add(ge+(le+ue)*t)}f={x:te,y:O},d.size>=t*i*r&&h.run.release()}async function T({row:Y,run:te,sound:O}){h={run:te},c(o)&&await te.move(c(s),[{transform:"translate(0px, 0px) rotate(0deg)",opacity:1},{transform:"translate(-160px, 60px) rotate(-9deg)",opacity:0}],{duration:260}),Fe(o,Y),Fe(l,!1),d=new Set,f=null,await Qi(),m(),O("flip"),await te.move(c(s),[{transform:"translate(180px, 40px) rotate(8deg)",opacity:0},{transform:"translate(0px, 0px) rotate(0deg)",opacity:1}],{duration:460}),Fe(u,!0),Z.holding=!0,await te.hold(),Z.holding=!1,Fe(u,!1),Fe(l,!0),await te.wait(350)}async function S(){Fe(o,null),Fe(l,!1),await Qi(),m()}var R={play:T,reset:S},E=n3();tn("pointerup",qi,()=>f=null);var v=G(E),y=G(v),C=G(y);let w;var A=G(C);{var U=Y=>{var te=jA(),O=G(te);Vt(O,{get prize(){return c(o).prize},size:210});var q=L(O,2),ie=G(q);let Se;var ye=Te(ie,!0),H=L(ie),X=Te(H,!0),ge=L(H),le=Te(ge,!0);_e(()=>{Se=Ke(ie,1,"svelte-mnktss",null,Se,{money:c(o).prize.kind==="account"}),me(ye,c(p).amount||c(p).title),me(X,c(p).blank?c(p).title:c(o).prize.label),me(le,c(p).rank)}),z(Y,te)};ke(A,Y=>{c(o)&&Y(U)})}var P=L(A,2);let N;Kt(P,Y=>Fe(a,Y),()=>c(a)),Kt(y,Y=>Fe(s,Y),()=>c(s));var k=L(y,2),W=G(k),B=G(W);gi(B,{get set(){return e.set},about:!1});var ne=L(B);ci(ne,{});var K=L(W,2);Jn(K,{});var j=L(K,2),de=G(j);{var xe=Y=>{var te=Ht(),O=ht(te);st(O,17,()=>c(x),Zt,(q,ie)=>{const Se=oe(()=>qr(c(ie)));var ye=e3(),H=G(ye);Vt(H,{get prize(){return c(ie).prize},size:34});var X=L(H),ge=Te(X,!0),le=L(X),ue=Te(le,!0);_e(()=>{_t(ye,`--own:${c(Se).tone??""}`),me(ge,c(Se).blank?c(Se).title:c(ie).prize.label),me(ue,c(ie).times>1?`x${c(ie).times}`:c(Se).amount)}),z(q,ye)}),z(Y,te)},pe=oe(()=>Ka()),ee=Y=>{var te=Ht(),O=ht(te);st(O,17,()=>c(g),q=>q.id,(q,ie)=>{var Se=t3();let ye;var H=G(Se);Vt(H,{get prize(){return c(ie).prize},size:34});var X=L(H);let ge;var le=Te(X,!0),ue=L(X),F=Te(ue,!0),Ne=L(ue);ta(Ne,{get g(){return c(ie)},size:24}),_e(()=>{_t(Se,`--own:${c(ie).tone??""}`),ye=Ke(Se,1,"svelte-mnktss",null,ye,{gone:c(ie).gone}),ge=Ke(X,1,"svelte-mnktss",null,ge,{money:c(ie).prize.kind==="account"}),me(le,c(ie).prize.kind==="account"?c(ie).amount:`${c(ie).prize.label} ${c(ie).amount}`),me(F,c(ie).gone?c(ie).note:c(ie).chance||c(ie).note)}),z(q,Se)}),z(Y,te)},ve=oe(()=>!Tn());ke(de,Y=>{c(pe)?Y(xe):c(ve)&&Y(ee,1)})}jt(j,Y=>mi?.(Y));var Me=L(j,2);Ei(Me,{});var re=L(Me,2),V=G(re);ui(V,{});var se=L(V);vi(se,{width:176});var Q=L(re,2);Yn(Q,{});var ae=L(Q,2);return qn(ae,{size:54,wide:180}),_e(()=>{w=Ke(C,1,"field svelte-mnktss",null,w,{clear:c(l)}),_t(C,`--own:${c(p)?.tone??"transparent"??""}`),N=Ke(P,1,"svelte-mnktss",null,N,{ready:c(u)})}),Ct("pointerdown",P,M),Ct("pointermove",P,Y=>Y.buttons&&M(Y)),z(n,E),Mt(R)}an(["pointerdown","pointermove"]);var r3=ce('<small class="svelte-1xnu64i"><!> </small>'),s3=ce("<em> </em>"),a3=ce('<small class="svelte-1xnu64i"> </small>'),o3=ce('<small class="ends svelte-1xnu64i"> </small>'),l3=ce('<span class="less svelte-1xnu64i"> </span>'),c3=ce('<button type="button"><span class="light svelte-1xnu64i"></span> <span class="stand svelte-1xnu64i"><!><!></span> <span class="tag svelte-1xnu64i"><b class="svelte-1xnu64i"> </b> <!> <!></span> <!></button>'),u3=ce('<span class="blank svelte-1xnu64i"><span class="tag svelte-1xnu64i"></span></span>'),f3=ce('<section class="svelte-1xnu64i"><h3 class="air svelte-1xnu64i"> <!></h3> <div class="board svelte-1xnu64i"><!> <!></div></section>'),d3=ce('<span class="note svelte-1xnu64i"> </span>'),h3=ce('<div class="show svelte-1xnu64i"><span class="halo svelte-1xnu64i"></span> <div class="hero svelte-1xnu64i"><!></div> <small class="rank svelte-1xnu64i"> </small> <b class="svelte-1xnu64i"> </b> <p class="svelte-1xnu64i"> </p> <!></div>'),p3=ce("<!> <!> <!>",1),m3=ce('<div class="show empty svelte-1xnu64i"><!><p class="svelte-1xnu64i"> </p></div>'),v3=ce('<div class="shop svelte-1xnu64i"><div class="top air svelte-1xnu64i"><!><!><!><!></div> <div class="shelves scroll svelte-1xnu64i"></div> <aside class="air svelte-1xnu64i"><!> <!> <div class="say svelte-1xnu64i"><!></div></aside></div>');function g3(n,e){yt(e,!0);let t=tt(void 0);const i=oe(()=>Nn().sort((w,A)=>w.place-A.place)),r=oe(()=>ot("shelf")),s=oe(()=>[{key:"turn",label:c(r)[e.set.rotate?.every]??c(r).now,clock:e.set.rotate?Mv():null,things:e.set.rotate?c(i).filter(w=>!w.prize.fixed&&!w.prize.timed):[]},{key:"timed",label:c(r).timed,clock:null,things:c(i).filter(w=>w.prize.timed)},{key:"fixed",label:c(r).fixed,clock:null,things:c(i).filter(w=>!w.prize.timed&&(w.prize.fixed||!e.set.rotate))}].filter(w=>w.things.length>0)),a=4,o=w=>Array.from({length:(a-w%a)%a}),l=oe(()=>c(i).find(w=>Z.picks.includes(w.place)));let u=null;Mn(()=>{if(Z.picks.length>0)u=Z.picks[0];else if(Z.phase==="rest"){const w=c(i).find(A=>A.place===u)??c(i).find(A=>A.can);w&&(Z.picks=[w.place])}});async function f({run:w,sound:A}){A("flip"),await w.move(c(t),[{transform:"translateY(0px) scale(1)"},{transform:"translateY(-18px) scale(1.14)",offset:.45},{transform:"translateY(0px) scale(1)"}],{duration:620,easing:Ed})}var d={play:f},h=v3(),p=G(h),g=G(p);gi(g,{get set(){return e.set}});var x=L(g);Jn(x,{});var m=L(x);O0(m,{});var _=L(m);ci(_,{});var M=L(p,2);st(M,21,()=>c(s),w=>w.key,(w,A)=>{var U=f3(),P=G(U),N=G(P),k=L(N);{var W=j=>{var de=r3(),xe=G(de);Ln(xe,{name:"clock",size:15});var pe=L(xe,1,!0);_e(ee=>me(pe,ee),[()=>Ut(ot("changes"),Wr(c(A).clock,Z.locale))]),z(j,de)};ke(k,j=>{c(A).clock!=null&&j(W)})}var B=L(P,2),ne=G(B);st(ne,17,()=>c(A).things,j=>j.id,(j,de)=>{const xe=oe(()=>Z.picks.includes(c(de).place));var pe=c3();let ee;var ve=L(G(pe),2),Me=G(ve);Vt(Me,{get prize(){return c(de).prize},size:118});var re=L(Me);{var V=H=>{var X=s3();let ge;var le=Te(X,!0);_e(()=>{ge=Ke(X,1,"svelte-1xnu64i",null,ge,{money:c(de).prize.kind==="account"}),me(le,c(de).amount)}),z(H,X)};ke(re,H=>{c(de).amount&&H(V)})}var se=L(ve,2),Q=G(se),ae=Te(Q,!0),Y=L(Q,2);{var te=H=>{tl(H,{get prices(){return c(de).prices},size:23})},O=H=>{var X=a3(),ge=Te(X,!0);_e(()=>me(ge,c(de).note)),z(H,X)};ke(Y,H=>{c(de).can?H(te):H(O,-1)})}var q=L(Y,2);{var ie=H=>{var X=o3(),ge=Te(X,!0);_e(le=>me(ge,le),[()=>Ut(ot("ends"),Wr(c(de).ends,Z.locale))]),z(H,X)};ke(q,H=>{c(de).ends!=null&&H(ie)})}var Se=L(se,2);{var ye=H=>{var X=l3(),ge=Te(X);_e(()=>me(ge,`-${c(de).off??""}%`)),z(H,X)};ke(Se,H=>{c(de).off&&H(ye)})}_e(H=>{xt(pe,"aria-pressed",c(xe)),pe.disabled=H,_t(pe,`--own:${c(de).tone??""}`),ee=Ke(pe,1,"svelte-1xnu64i",null,ee,{on:c(xe),off:!c(de).can}),me(ae,c(de).prize.label)},[()=>ln()]),Ct("click",pe,()=>bd(c(de).place)),z(j,pe)});var K=L(ne,2);st(K,17,()=>o(c(A).things.length),Zt,(j,de)=>{var xe=u3();z(j,xe)}),_e(()=>me(N,c(A).label)),z(w,U)}),jt(M,w=>mi?.(w));var T=L(M,2),S=G(T);{var R=w=>{var A=p3(),U=ht(A);Ys(U,()=>c(l).id,k=>{var W=h3(),B=L(G(W),2),ne=G(B);Vt(ne,{get prize(){return c(l).prize},size:290}),Kt(B,V=>Fe(t,V),()=>c(t));var K=L(B,2),j=Te(K,!0),de=L(K,2),xe=Te(de),pe=L(de,2),ee=Te(pe,!0),ve=L(pe,2);{var Me=V=>{var se=d3(),Q=Te(se,!0);_e(()=>me(Q,c(l).note)),z(V,se)},re=oe(()=>c(l).note&&c(l).note!==Oa(Z.rarities,c(l).prize.rarity).label);ke(ve,V=>{c(re)&&V(Me)})}_e(V=>{_t(W,`--own:${c(l).tone??""}`),me(j,V),me(xe,`${c(l).prize.label??""} ${c(l).amount??""}`),me(ee,c(l).prize.description??"")},[()=>Oa(Z.rarities,c(l).prize.rarity).label]),oi(1,W,()=>ki),z(k,W)});var P=L(U,2);ui(P,{column:!0});var N=L(P,2);vi(N,{width:260}),z(w,A)},E=w=>{var A=m3(),U=G(A);Ln(U,{name:"bag",size:64});var P=L(U),N=Te(P,!0);_e(()=>me(N,e.set.description??"")),z(w,A)};ke(S,w=>{c(l)?w(R):w(E,-1)})}var v=L(S,2);qn(v,{size:58,wide:260});var y=L(v,2),C=G(y);return Yn(C,{}),z(n,h),Mt(d)}an(["click"]);var _3=ce('<span><i class="svelte-1v2k81m"></i> <span class="svelte-1v2k81m"><b class="svelte-1v2k81m"> </b><small class="svelte-1v2k81m"> </small></span> <!></span>'),x3=ce("<div><!> <b> </b></div>"),y3=ce('<div class="drum svelte-1v2k81m"><div class="track svelte-1v2k81m"></div></div>'),M3=ce('<span class="svelte-1v2k81m"><small class="svelte-1v2k81m"> </small><b> </b></span> <span class="svelte-1v2k81m"><small class="svelte-1v2k81m"> </small><b> </b></span>',1),S3=ce('<div><div class="unit svelte-1v2k81m"><div class="cap svelte-1v2k81m"><!><!><!></div> <div class="pays svelte-1v2k81m"><!></div> <div class="windows svelte-1v2k81m"><!> <span class="payline svelte-1v2k81m"></span> <div class="arm svelte-1v2k81m"><span class="lever svelte-1v2k81m"><i class="svelte-1v2k81m"></i></span><span class="socket svelte-1v2k81m"></span></div></div> <div class="meters svelte-1v2k81m"><!> <span><small class="svelte-1v2k81m"> </small><b class="svelte-1v2k81m"> </b></span></div> <div class="desk svelte-1v2k81m"><!><div class="note svelte-1v2k81m"><!><!></div><!></div></div></div>');function b3(n,e){yt(e,!0);const t=Un(()=>e.set.slot?.reels??3),i=Un(()=>e.set.slot?.rows??1),r=()=>ko(e.set.prizes,ps()),s=O=>Array.from({length:O},r);let a=tt(Array.from({length:t},()=>s(i))),o=ii([]),l=tt(void 0),u=tt(null);const f=oe(()=>Nn().filter(O=>O.prize.kind!=="nothing")),d=oe(ji),h=oe(()=>c(d).length?qr(c(d)[0]):null),p=oe(()=>Sd()[0]);async function g({row:O,run:q,sound:ie}){Fe(u,null);const Se={...O.prize,count:O.count,most:void 0},H=Rx(e.set.prizes,Se,t).map(X=>i===3?[r(),X,r()]:[X]);Fe(a,c(a).map((X,ge)=>[...H[ge],...s(16+ge*8),...X.slice(0,i)])),q.move(c(l),[{transform:"scaleY(1)"},{transform:"scaleY(-0.72)"},{transform:"scaleY(1)"}],{duration:700}),await Qi(),await Promise.all(o.map(async(X,ge)=>{await q.move(X,[{transform:`translate3d(0, calc(${i-c(a)[ge].length} * var(--cell)), 0)`},{transform:"translate3d(0, 0, 0)"}],{duration:1700+ge*620,easing:Td}),ie("tick")})),Fe(a,H),O.prize.kind!=="nothing"&&Fe(u,Se),await q.wait(c(u)?650:350)}function x(){Fe(u,null)}var m={play:g,reset:x},_=S3();let M;var T=G(_),S=G(T),R=G(S);gi(R,{get set(){return e.set}});var E=L(R);Jn(E,{});var v=L(E);ci(v,{});var y=L(S,2),C=G(y);{var w=O=>{var q=Ht(),ie=ht(q);st(ie,17,()=>c(d),Zt,(Se,ye)=>{li(Se,{get row(){return c(ye)},size:92})}),z(O,q)},A=oe(()=>Ka()),U=O=>{var q=Ht(),ie=ht(q);st(ie,17,()=>c(f),Se=>Se.id,(Se,ye)=>{var H=_3();let X;var ge=G(H);st(ge,21,()=>Array(t),Zt,(be,Qe)=>{Vt(be,{get prize(){return c(ye).prize},size:27})});var le=L(ge,2),ue=G(le),F=Te(ue,!0),Ne=L(ue),Pe=Te(Ne,!0),Ie=L(le,2);ta(Ie,{get g(){return c(ye)},size:22}),_e(()=>{X=Ke(H,1,"pay svelte-1v2k81m",null,X,{gone:c(ye).gone}),_t(H,`--own:${c(ye).tone??""}`),me(F,c(ye).amount||c(ye).prize.label),me(Pe,c(ye).gone?c(ye).note:c(ye).chance||c(ye).note)}),z(Se,H)}),z(O,q)},P=oe(()=>!Tn());ke(C,O=>{c(A)?O(w):c(P)&&O(U,1)})}jt(y,O=>xs?.(O));var N=L(y,2),k=G(N);st(k,17,()=>c(a),Zt,(O,q,ie)=>{var Se=y3(),ye=G(Se);st(ye,21,()=>c(q),Zt,(H,X,ge)=>{var le=x3();let ue;var F=G(le);{let be=oe(()=>i===3?84:150),Qe=oe(()=>Tn()&&!Sn());Vt(F,{get prize(){return c(X)},get size(){return c(be)},get hidden(){return c(Qe)}})}var Ne=L(F,2);let Pe;var Ie=Te(Ne,!0);_e(be=>{ue=Ke(le,1,"cell svelte-1v2k81m",null,ue,{line:ge===(i===3?1:0)}),Pe=Ke(Ne,1,"svelte-1v2k81m",null,Pe,{money:c(X).kind==="account"}),me(Ie,be)},[()=>Tn()&&!Sn()?"":Xr(c(X),c(X).count,c(X).most)||(c(X).kind==="nothing"?"":c(X).label)]),z(H,le)}),Kt(ye,(H,X)=>o[X]=H,H=>o?.[H],()=>[ie]),z(O,Se)});var W=L(k,4),B=G(W);Kt(B,O=>Fe(l,O),()=>c(l));var ne=L(N,2),K=G(ne);{var j=O=>{var q=M3(),ie=ht(q),Se=G(ie),ye=Te(Se,!0),H=L(Se);let X;var ge=Te(H,!0),le=L(ie,2),ue=G(le),F=Te(ue,!0),Ne=L(ue);let Pe;var Ie=Te(Ne,!0);_e((be,Qe,Je,$e)=>{me(ye,be),X=Ke(H,1,"svelte-1v2k81m",null,X,{money:c(p)?.thing.kind==="account",lacking:c(p)?.lacking}),me(ge,Qe),me(F,Je),Pe=Ke(Ne,1,"svelte-1v2k81m",null,Pe,{money:c(p)?.thing.kind==="account"}),me(Ie,$e)},[()=>ot("credit"),()=>c(p)?c(p).held:ot("free"),()=>ot("bet"),()=>c(p)?c(p).amount||c(p).label:ot("free")]),z(O,q)},de=oe(()=>!ea());ke(K,O=>{c(de)&&O(j)})}var xe=L(K,2);let pe;var ee=G(xe),ve=Te(ee,!0),Me=L(ee),re=Te(Me,!0),V=L(ne,2),se=G(V);vi(se,{});var Q=L(se),ae=G(Q);Yn(ae,{});var Y=L(ae);Ei(Y,{});var te=L(Q);return qn(te,{size:58,wide:200}),_e((O,q)=>{M=Ke(_,1,`slot rows-${i??""}`,"svelte-1v2k81m",M,{hit:c(u)}),_t(_,`--reels:${t??""};--tone:${O??""}`),pe=Ke(xe,1,"win svelte-1v2k81m",null,pe,{lit:c(h)&&!c(h).blank}),_t(xe,`--own:${c(h)?.tone??""}`),me(ve,q),me(re,c(h)?c(h).blank?c(h).title:c(h).amount||c(h).title:"")},[()=>c(u)?gn(c(u)):"var(--accent)",()=>ot("win")]),z(n,_),Mt(m)}var w3=ce('<div class="tag svelte-16m8ovr"><!></div>'),E3=ce('<div class="side left svelte-16m8ovr"></div> <div class="side right svelte-16m8ovr"></div>',1),T3=pt('<g><rect x="193" y="82" width="14" height="250" rx="4" fill="url(#st-wood)"></rect><rect x="193" y="82" width="14" height="34" rx="4" fill="var(--accent)"></rect></g>'),A3=pt('<rect x="193" width="14" height="230" rx="4" fill="url(#st-wood)"></rect><rect x="193" width="14" height="22" rx="4" fill="#2a3448"></rect>',1),R3=pt("<g><!></g>"),C3=ce('<small class="svelte-16m8ovr"> </small>'),P3=ce('<section><!> <h2 class="svelte-16m8ovr"> </h2> <b> </b> <!></section>'),L3=ce('<p class="svelte-16m8ovr"> </p>'),N3=ce('<div><!> <div class="title air svelte-16m8ovr"><!><!></div> <svg viewBox="0 0 400 480" aria-hidden="true" class="svelte-16m8ovr"><defs><linearGradient id="st-cup" x1="0" x2="1"><stop offset="0" stop-color="#0a0d14"></stop><stop offset="0.26" stop-color="#36435e"></stop><stop offset="0.6" stop-color="#1a2131"></stop><stop offset="1" stop-color="#07090e"></stop></linearGradient><linearGradient id="st-edge" x1="0" x2="1"><stop offset="0" stop-color="#033450"></stop><stop offset="0.3" stop-color="#8fdcff"></stop><stop offset="0.6" stop-color="#0aaffb"></stop><stop offset="1" stop-color="#02283e"></stop></linearGradient><linearGradient id="st-wood" x1="0" x2="1"><stop offset="0" stop-color="#77839b"></stop><stop offset="0.45" stop-color="#e6ebf4"></stop><stop offset="1" stop-color="#6b768d"></stop></linearGradient></defs><g class="cup svelte-16m8ovr"><ellipse cx="200" cy="236" rx="74" ry="15" fill="#04060a"></ellipse><!><path d="M126 236c0 9 33 16 74 16s74-7 74-16l-8 208c0 11-29 19-66 19s-66-8-66-19z" fill="url(#st-cup)"></path><path d="M126 236c0 9 33 16 74 16s74-7 74-16l-.4 7c-3 9-34 15-73.600 15s-70.600-6-73.600-15z" fill="url(#st-edge)"></path><path d="M133.300 420c8 8 34 14 66.700 14s58.700-6 66.700-14l-.3 6c-8 8-34 14-66.400 14s-58.400-6-66.400-14z" fill="url(#st-edge)"></path></g></svg> <div class="hang svelte-16m8ovr"><div class="slip svelte-16m8ovr"><!> <!></div></div> <div class="give air svelte-16m8ovr"><!><!><!></div> <div class="keys air svelte-16m8ovr"><!><!></div> <div class="esc svelte-16m8ovr"><!></div></div>');function I3(n,e){yt(e,!0);const t=(re,V=Ws,se=Ws)=>{var Q=w3(),ae=G(Q);{let Y=oe(()=>V().gone||!V().chance?V().note:"");ys(ae,{get prize(){return V().prize},size:150,tall:1.16,get amount(){return V().amount},get corner(){return V().chance},get note(){return c(Y)},get gone(){return V().gone},get lock(){return V()}})}_e(()=>_t(Q,`--drop:${s[se()%s.length]??""};--wait:${se()*45}ms;--sway:${4+se()%3}s`)),z(re,Q)},i=[-15,-11,-7.5,-4,-.5,3,6.5,10.5,14.5],r=[18,4,26,10,0,22,8,28,14],s=[26,84,8,62,40,96,18];let a=tt(void 0),o=tt(void 0),l=tt(void 0),u=tt(null);const f=oe(Nn),d=oe(()=>Math.ceil(c(f).length/2)),h=oe(ji),p=oe(()=>Ka()?c(h).slice(0,3):c(u)?[c(u)]:[]),g=oe(()=>c(h).length>3?c(h).slice(3):[]);async function x({row:re,run:V,sound:se}){c(u)&&await V.move(c(l),[{opacity:1,transform:"translateY(0px)"},{opacity:0,transform:"translateY(-60px)"}],{duration:220}),Fe(u,null),c(o).style.transform="",c(o).style.opacity="1";for(let Q=0;Q<3;Q++)se("tick"),await V.move(c(a),[{transform:"rotate(0deg)"},{transform:"rotate(-10deg)"},{transform:"rotate(9deg)"},{transform:"rotate(0deg)"}],{duration:520,easing:Ad});await V.move(c(o),[{transform:"translateY(0px)"},{transform:"translateY(-150px)"}],{duration:560}),se("flip"),Fe(u,re),await Promise.all([V.move(c(o),[{transform:"translateY(-150px)",opacity:1},{transform:"translateY(-260px)",opacity:0}],{duration:320}),V.move(c(l),[{opacity:1,transform:"translateY(-105%)"},{opacity:1,transform:"translateY(0px)"}],{duration:900})])}async function m(){Fe(u,null),c(l).style.opacity="0",c(o).style.transform="",c(o).style.opacity="1"}var _={play:x,reset:m},M=N3();let T;var S=G(M);{var R=re=>{var V=E3(),se=ht(V);st(se,23,()=>c(f).slice(0,c(d)),ae=>ae.id,(ae,Y,te)=>{t(ae,()=>c(Y),()=>c(te))}),jt(se,ae=>xs?.(ae));var Q=L(se,2);st(Q,23,()=>c(f).slice(c(d)),ae=>ae.id,(ae,Y,te)=>{t(ae,()=>c(Y),()=>c(te)+3)}),jt(Q,ae=>xs?.(ae)),z(re,V)},E=oe(()=>!Tn());ke(S,re=>{c(E)&&re(R)})}var v=L(S,2),y=G(v);gi(y,{get set(){return e.set},center:!0});var C=L(y);Jn(C,{});var w=L(v,2),A=L(G(w)),U=L(G(A));st(U,17,()=>i,Zt,(re,V,se)=>{var Q=R3(),ae=G(Q);{var Y=O=>{var q=T3();Kt(q,ie=>Fe(o,ie),()=>c(o)),z(O,q)},te=O=>{var q=A3(),ie=ht(q),Se=L(ie);_e(()=>{xt(ie,"y",96+r[se]),xt(Se,"y",96+r[se])}),z(O,q)};ke(ae,O=>{se===4?O(Y):O(te,-1)})}_e(()=>xt(Q,"transform",`rotate(${c(V)??""} 200 440)`)),z(re,Q)}),Kt(A,re=>Fe(a,re),()=>c(a));var P=L(w,2),N=G(P),k=G(N);st(k,17,()=>c(p),Zt,(re,V)=>{const se=oe(()=>qr(c(V)));var Q=P3();let ae;var Y=G(Q);{var te=ge=>{{let le=oe(()=>c(p).length>1?88:190);Vt(ge,{get prize(){return c(V).prize},get size(){return c(le)}})}};ke(Y,ge=>{c(se).blank||ge(te)})}var O=L(Y,2),q=Te(O,!0),ie=L(O,2);let Se;var ye=Te(ie,!0),H=L(ie,2);{var X=ge=>{var le=C3(),ue=Te(le,!0);_e(()=>me(ue,c(se).rank)),z(ge,le)};ke(H,ge=>{c(p).length===1&&ge(X)})}_e(()=>{_t(Q,`--own:${c(se).tone??""}`),ae=Ke(Q,1,"svelte-16m8ovr",null,ae,{tight:c(p).length>1}),me(q,c(se).blank?c(V).prize.label:c(se).title),Se=Ke(ie,1,"svelte-16m8ovr",null,Se,{money:c(V).prize.kind==="account"}),me(ye,c(se).blank?c(se).title:c(se).amount)}),z(re,Q)});var W=L(k,2);{var B=re=>{var V=L3(),se=Te(V,!0);_e(Q=>me(se,Q),[()=>c(g).map(Q=>{const ae=qr(Q);return`${ae.title} ${ae.amount}`}).join(", ")]),z(re,V)};ke(W,re=>{c(g).length&&re(B)})}Kt(N,re=>Fe(l,re),()=>c(l));var ne=L(P,2),K=G(ne);Ei(K,{});var j=L(K);ui(j,{});var de=L(j);vi(de,{});var xe=L(ne,2),pe=G(xe);qn(pe,{size:58,wide:170});var ee=L(pe);Yn(ee,{});var ve=L(xe,2),Me=G(ve);return ci(Me,{}),_e(()=>T=Ke(M,1,"sticks svelte-16m8ovr",null,T,{read:!!c(u)})),z(n,M),Mt(_)}var D3=pt('<g><path></path><path class="lit svelte-1jl7njn"></path><path fill="var(--own)"></path></g>'),U3=pt('<line y1="-20" y2="-100" stroke="rgba(255,255,255,0.13)" stroke-width="0.2"></line>'),O3=ce('<small class="svelte-1jl7njn"> </small>'),k3=ce("<b> </b> <!> <!>",1),F3=ce("<div><!> <!></div>"),z3=ce('<div class="loot svelte-1jl7njn"></div>'),B3=ce('<div><span class="glow svelte-1jl7njn"></span> <div class="round svelte-1jl7njn"><div class="disc svelte-1jl7njn"><svg viewBox="-100 -100 200 200" aria-hidden="true" class="svelte-1jl7njn"><!><!></svg> <!></div></div> <span class="pin svelte-1jl7njn"></span> <div class="hub r-win svelte-1jl7njn"><!><!><!></div> <div class="top air svelte-1jl7njn"><!><!></div> <div class="esc svelte-1jl7njn"><!></div> <div class="count air svelte-1jl7njn"><!><!></div> <!></div>');function G3(n,e){yt(e,!0);const t=oe(()=>Px(e.set.prizes,10)),i=oe(()=>360/c(t).length),r=oe(()=>Math.max(44,Math.min(104,Math.PI*2*560/c(t).length-34))),s=oe(ps),a=oe(()=>new Map(Nn().map(ve=>[ve.prize.id,ve]))),o=oe(()=>Tn()&&!Sn()),l=oe(ji),u=oe(()=>c(l).length>0&&!(c(l).length===1&&c(l)[0].prize.kind==="nothing"));let f=tt(void 0),d=tt(void 0),h=0,p=tt(-1);function g(ve,Me=0,re=100){const V=(Y,te)=>`${(te*Math.sin(Y*Math.PI/180)).toFixed(3)} ${(-te*Math.cos(Y*Math.PI/180)).toFixed(3)}`,se=ve*c(i),Q=se+c(i),ae=c(i)>180?1:0;return`M${V(se,Me)}L${V(se,re)}A${re} ${re} 0 ${ae} 1 ${V(Q,re)}L${V(Q,Me)}A${Me} ${Me} 0 ${ae} 0 ${V(se,Me)}z`}async function x({row:ve,run:Me,sound:re}){Fe(p,-1);const V=c(t).map((te,O)=>te.id===ve.top?O:-1).filter(te=>te>=0),se=V[Math.floor(Math.random()*V.length)]??0,Q=-(se+.5)*c(i)+(Math.random()-.5)*c(i)*.7,ae=h+360*6+((Q-h)%360+360)%360,Y=Ev(te=>{re(te),c(d)?.animate([{transform:"rotate(-13deg)"},{transform:"rotate(0deg)"}],{duration:130,easing:"ease-out"})});await Me.move(c(f),[{transform:`rotate(${h}deg)`},{transform:`rotate(${ae}deg)`}],{duration:6400,easing:Td,onframe:te=>{const O=Tv(te);Y(Math.floor((Math.atan2(O.b,O.a)*180/Math.PI+360)/c(i)))}}),h=ae%360,c(f).style.transform=`rotate(${h}deg)`,Fe(p,se,!0),await Me.wait(700)}function m(){Fe(p,-1)}var _={play:x,reset:m},M=B3();let T;var S=L(G(M),2),R=G(S),E=G(R),v=G(E);st(v,17,()=>c(t),Zt,(ve,Me,re)=>{var V=D3();let se;var Q=G(V);xt(Q,"fill",re%2?"#0c1018":"#151b29");var ae=L(Q),Y=L(ae);_e((te,O,q,ie)=>{se=Ke(V,0,"part svelte-1jl7njn",null,se,{on:re===c(p)}),_t(V,`--own:${te??""}`),xt(Q,"d",O),xt(ae,"d",q),xt(Y,"d",ie)},[()=>c(o)?"#39445b":gn(c(Me)),()=>g(re,20,97.4),()=>g(re,20,97.4),()=>g(re,97.4,100)]),z(ve,V)});var y=L(v);st(y,17,()=>c(t),Zt,(ve,Me,re)=>{var V=U3();_e(()=>xt(V,"transform",`rotate(${re*c(i)})`)),z(ve,V)});var C=L(E,2);st(C,17,()=>c(t),Zt,(ve,Me,re)=>{var V=F3();let se;var Q=G(V);Vt(Q,{get prize(){return c(Me)},get size(){return c(r)},get hidden(){return c(o)}});var ae=L(Q,2);{var Y=te=>{var O=k3(),q=ht(O);let ie;var Se=Te(q,!0),ye=L(q,2);{var H=F=>{var Ne=O3(),Pe=Te(Ne,!0);_e(Ie=>me(Pe,Ie),[()=>pv(c(s).get(c(Me).id))]),z(F,Ne)},X=oe(()=>!e.set.hideChances&&c(s).has(c(Me).id));ke(ye,F=>{c(X)&&F(H)})}var ge=L(ye,2);{var le=F=>{{let Ne=oe(()=>c(a).get(c(Me).id));ta(F,{get g(){return c(Ne)}})}},ue=oe(()=>c(a).get(c(Me).id));ke(ge,F=>{c(ue)&&F(le)})}_e(F=>{ie=Ke(q,1,"svelte-1jl7njn",null,ie,{money:c(Me).kind==="account"}),me(Se,F)},[()=>Xr(c(Me),c(Me).count,c(Me).most)||c(Me).label]),z(te,O)};ke(ae,te=>{c(o)||te(Y)})}_e(()=>{se=Ke(V,1,"spoke svelte-1jl7njn",null,se,{on:re===c(p)}),_t(V,`transform:rotate(${(re+.5)*c(i)}deg)`)}),z(ve,V)}),Kt(R,ve=>Fe(f,ve),()=>c(f));var w=L(S,2);Kt(w,ve=>Fe(d,ve),()=>c(d));var A=L(w,2),U=G(A);ui(U,{size:34});var P=L(U);qn(P,{size:56,wide:150});var N=L(P);Yn(N,{});var k=L(A,2),W=G(k);gi(W,{get set(){return e.set},center:!0});var B=L(W);Jn(B,{});var ne=L(k,2),K=G(ne);ci(K,{});var j=L(ne,2),de=G(j);vi(de,{});var xe=L(de);Ei(xe,{});var pe=L(j,2);{var ee=ve=>{var Me=z3();st(Me,21,()=>c(l),Zt,(re,V)=>{{let se=oe(()=>c(l).length>7?104:c(l).length>4?132:176);li(re,{get row(){return c(V)},get size(){return c(se)}})}}),oi(3,Me,()=>wd),z(ve,Me)};ke(pe,ve=>{c(u)&&ve(ee)})}return _e(ve=>{T=Ke(M,1,"wheel svelte-1jl7njn",null,T,{hit:c(p)>=0,told:c(u)}),_t(M,`--size:${c(r)??""};--tone:${ve??""}`)},[()=>c(p)>=0?gn(c(t)[c(p)]):"var(--accent)"]),z(n,M),Mt(_)}let vo=null;function H3(){if(vo!==null)return vo;try{const n=document.createElement("canvas").getContext("webgl2");vo=!!n,n?.getExtension("WEBGL_lose_context")?.loseContext()}catch{vo=!1}return vo}const Iu={accent:"--accent",success:"--ok",warning:"--warn",danger:"--red",text:"--text",panel:"--glass-panel",window:"--frame",backdrop:"--scrim"},Du={accent:"--accent-rgb",danger:"--red-rgb",success:"--ok-rgb",warning:"--warn-rgb"};function k0(n){return`rgb(${n.split(",").map(e=>Math.round(Number(e)+(255-Number(e))*.56)).join(", ")})`}function F0(n){const e=document.createElement("span");e.style.color=n,document.body.appendChild(e);const t=getComputedStyle(e).color.match(/[\d.]+/g);return e.remove(),t?t.slice(0,3).join(", "):null}const Uu=new Map;function z0(n){if(!n)return"";if(!Uu.has(n)){const e=CSS.supports("color",n)&&F0(n);Uu.set(n,e?`--accent:${n};--accent-rgb:${e};--lit:${k0(e)}`:"")}return Uu.get(n)}function B0(n){if(!n||typeof n!="object")return;const e=document.documentElement.style;for(const i of["--ui-scale","--lit","--plate",...Object.values(Du),...Object.values(Iu)])e.removeProperty(i);const t=Number(n.scale);t>0&&e.setProperty("--ui-scale",String(Math.min(2,Math.max(.5,t))));for(const[i,r]of Object.entries(n.colors||{})){if(!Iu[i]||typeof r!="string"||!CSS.supports("color",r))continue;e.setProperty(Iu[i],r),i==="panel"&&e.setProperty("--plate",r);const s=Du[i]&&F0(r);s&&(e.setProperty(Du[i],s),i==="accent"&&e.setProperty("--lit",k0(s)))}}var V3=ce('<img alt="" class="svelte-1vg829w"/>'),W3=ce('<span class="l svelte-1vg829w"><!></span>'),X3=ce('<span class="r svelte-1vg829w"><!></span>'),q3=ce('<!> <!> <span class="m svelte-1vg829w"><!></span>',1),Y3=ce('<span class="card svelte-1vg829w"><!></span>'),J3=ce('<span class="art svelte-1vg829w"><span class="glow svelte-1vg829w"></span> <!></span>');function G0(n,e){yt(e,!0);let t=vt(e,"size",3,150);const i=oe(()=>e.set.best??[]),r=oe(()=>e.set.color??(c(i)[0]?gn(c(i)[0]):"var(--accent)")),s=oe(()=>e.set.image?vv({kind:"item",name:null,image:e.set.image},Z.images,Z.vehicles)[0]:null);var a=J3(),o=L(G(a),2);{var l=d=>{var h=V3();_e(()=>xt(h,"src",c(s))),z(d,h)},u=d=>{var h=q3(),p=ht(h);{var g=T=>{var S=W3(),R=G(S);{let E=oe(()=>t()*.56);Vt(R,{get prize(){return c(i)[1]},get size(){return c(E)}})}z(T,S)};ke(p,T=>{c(i)[1]&&T(g)})}var x=L(p,2);{var m=T=>{var S=X3(),R=G(S);{let E=oe(()=>t()*.56);Vt(R,{get prize(){return c(i)[2]},get size(){return c(E)}})}z(T,S)};ke(x,T=>{c(i)[2]&&T(m)})}var _=L(x,2),M=G(_);{let T=oe(()=>t()*.9);Vt(M,{get prize(){return c(i)[0]},get size(){return c(T)}})}z(d,h)},f=d=>{var h=Ht(),p=ht(h);st(p,16,()=>[-1,1,0],g=>g,(g,x)=>{var m=Y3(),_=G(m);{let M=oe(()=>e.set.icon??"gift"),T=oe(()=>t()*.24);bs(_,{get icon(){return c(M)},get size(){return c(T)}})}_e(()=>_t(m,`--k:${x??""}`)),z(g,m)}),z(d,h)};ke(o,d=>{c(s)?d(l):c(i).length>0?d(u,1):d(f,-1)})}_e(()=>_t(a,`--s:${t()??""};--own:${c(r)??""}`)),z(n,a),Mt()}var Z3=pt('<ellipse class="ring svelte-1rx4uu6" rx="19" ry="7"></ellipse><path class="star svelte-1rx4uu6" d="M0-11 3-3.6 11-3.4 4.8 1.6 6.8 9.2 0 4.8-6.8 9.2-4.8 1.6-11-3.4-3-3.6z"></path>',1),K3=pt('<g><path class="side svelte-1rx4uu6"></path><path class="rim svelte-1rx4uu6"></path><ellipse class="top svelte-1rx4uu6" rx="25" ry="9.5"></ellipse><!></g>'),Q3=pt('<svg aria-hidden="true" class="svelte-1rx4uu6"></svg>');function Jd(n,e){yt(e,!0);let t=vt(e,"level",3,1),i=vt(e,"size",3,150),r=vt(e,"color",3,null);const s=[[[100,1]],[[78,2],[126,1]],[[58,3],[104,5],[146,2]],[[40,4],[82,7],[124,5],[164,2]],[[24,4],[62,8],[102,10],[142,7],[178,3]]],a=["55 78 90 72","36 56 130 104","22 36 160 128","8 14 188 150","0 0 200 160"],o=oe(()=>s[Math.min(s.length,Math.max(1,t()))-1].map(([u,f],d)=>({x:u,count:f,y:128+d%2*12})).sort((u,f)=>u.y-f.y));var l=Q3();st(l,21,()=>c(o),Zt,(u,f)=>{var d=Ht(),h=ht(d);st(h,17,()=>({length:c(f).count}),Zt,(p,g,x)=>{const m=oe(()=>c(f).y-x*10);var _=K3(),M=G(_),T=L(M),S=L(T),R=L(S);{var E=v=>{var y=Z3(),C=ht(y),w=L(C);_e(()=>{xt(C,"cx",c(f).x),xt(C,"cy",c(m)),xt(w,"transform",`translate(${c(f).x??""} ${c(m)??""}) scale(1 .38)`)}),z(v,y)};ke(R,v=>{x===c(f).count-1&&v(E)})}_e(()=>{xt(M,"d",`M${c(f).x-25} ${c(m)??""}v8a25 9.5 0 0 0 50 0v-8z`),xt(T,"d",`M${c(f).x-25} ${c(m)+1.5}a25 9.5 0 0 0 50 0`),xt(S,"cx",c(f).x),xt(S,"cy",c(m))}),z(p,_)}),z(u,d)}),_e(u=>{xt(l,"viewBox",u),_t(l,`width:calc(${i()??""} * var(--u));height:calc(${i()*.8} * var(--u));${r()?`--coin:${r()}`:""}`)},[()=>a[Math.min(5,Math.max(1,t()))-1]]),z(n,l),Mt()}const He=ii({shown:!1,visible:!1,store:null,numbers:{},since:0,order:null,ordered:0,page:"front",pack:null,own:"",channel:null,asking:!1,paid:null,history:{1:null,2:null},message:null});let qp=0,H0=0,$3=0;const ft=n=>Z.locale.shop?.[n]??n,Zd=()=>Math.max(0,Z.clock-He.since);function Kd(n,e="info"){clearTimeout(qp),He.message={text:n,kind:e,serial:++$3},qp=setTimeout(()=>He.message=null,7e3)}function Ou(n,e,t){const i=[];for(let r=0;r<Gt(n).length;r+=e)i.push(t(n.slice(r,r+e)));return i}function V0(n){He.numbers={bonus:n.bonus??0,customs:Array.isArray(n.customs)?{}:n.customs??{},promos:new Map(Ou(n.promos,2,([e,t])=>[e,t])),sets:new Map(Ou(n.sets,2,([e,t])=>[e,t])),channels:Gt(n.channels),packages:new Map(Ou(n.packages,6,([e,t,i,r,s,a])=>[e,{price:t,points:i,bonus:r,left:s,seconds:a}]))},Fo(),He.since=Z.clock}function W0(n){He.order=n??null,Fo(),He.ordered=Z.clock}function Yp(n){const e=!He.shown;clearTimeout(H0);for(const t of["images","vehicles","big"])Z[t]=n[t];Z.icons=n.icons??{},Z.customs=n.customs??{},Z.rarities=n.rarities??[],n.locale&&(Z.locale=n.locale),Z.shown||B0(n.look),He.look=n.look,He.held=n.held??{},He.store=n.store,V0(n.numbers??{}),W0(n.order),He.asking=!1,e&&(He.page=He.order?"topup":"front",He.pack=null,He.channel=null,He.own="",He.paid=null,He.history={1:null,2:null},He.message=null,He.shown=!0,requestAnimationFrame(()=>requestAnimationFrame(()=>He.visible=He.shown)))}function $f(n=!0){He.shown&&(n&&Gn("leave"),He.visible=!1,H0=setTimeout(()=>He.shown=!1,160))}function Vs(n){He.page!==n&&(He.page=n,He.paid=null,Gn("sound",{name:"tick"}),n==="history"&&(He.history={1:null,2:null}))}function Jp(n){Gn("history",{kind:n})}const Ec=n=>He.store.sets.find(e=>e.index===n);function j3(n){if(!n)return null;if(n==="topup")return He.store.topup?{run:()=>Vs("topup"),label:ft("topup")}:null;const e=He.store.sections.find(i=>i.name===n);if(e)return{run:()=>Vs(e.name),label:e.label};const t=He.store.sets.find(i=>i.name===n);return t?{run:()=>Qd(t),label:ft("look"),set:t}:null}function Qd(n){X0(n)||(He.message=null,lr?Gn("visit",{index:n.index}):window.dispatchEvent(new CustomEvent("mock",{detail:n.style})))}function X0(n){return He.numbers.sets?.has(n.index)?{seconds:Math.max(0,He.numbers.sets.get(n.index)-Zd())}:null}const eR=()=>Gt(He.store?.promotions).filter(n=>He.numbers.promos.has(n.index)&&(n.go!=="topup"||He.store.topup)).map(n=>({...n,seconds:He.numbers.promos.get(n.index)?Math.max(0,He.numbers.promos.get(n.index)-Zd()):null})),jf=()=>Gt(He.store?.packages).filter(n=>He.numbers.packages.has(n.index)).map(n=>{const e=He.numbers.packages.get(n.index),t=e.seconds>0?Math.max(0,e.seconds-Zd()):null;return{...n,was:e.price<n.price?n.price:0,price:e.price,points:e.points,bonus:e.bonus,left:e.left<0?null:e.left,seconds:t}});function q0(n){const e=[...new Set(n.map(t=>t.points))].sort((t,i)=>t-i);return t=>e.length<2?3:1+Math.round(e.indexOf(t.points)*4/(e.length-1))}const tR=()=>Gt(He.store?.channels).filter(n=>He.numbers.channels.includes(n.index));function Ur(n){const t=(n/100).toLocaleString("en-US",{minimumFractionDigits:n%100?2:0,maximumFractionDigits:2});return`${He.store?.topup?.symbol??""}${t}`}function nR(){const n=He.store.topup?.own,e=String(He.own).trim();if(!n||!/^\d+(\.\d{1,2})?$/.test(e))return null;const t=Math.round(Number(e)*100);return t>=n.least&&t<=n.most?t:null}async function tc(n,e={}){if(He.asking)return;He.asking=!0,He.message=null,(await Gn(n,e))?.ok||(He.asking=!1)}function iR(n){typeof window.invokeNative=="function"?window.invokeNative("openUrl",n):lr||window.open(n,"_blank","noopener")}function rR(n){const e=document.createElement("textarea");e.value=n,e.style.position="fixed",e.style.opacity="0",document.body.appendChild(e),e.select();const t=document.execCommand("copy");return e.remove(),t}var sR=ce('<img alt="" class="svelte-1t2h2xw"/>'),aR=ce('<span class="beam svelte-1t2h2xw"></span> <span class="art svelte-1t2h2xw"><!></span>',1),oR=ce('<p class="svelte-1t2h2xw"> </p>'),lR=ce('<span class="clock svelte-1t2h2xw"><!> </span>'),cR=ce('<button type="button" class="lead r-go svelte-1t2h2xw"> </button>'),uR=ce('<div class="slide svelte-1t2h2xw"><!> <div class="words svelte-1t2h2xw"><h1 class="svelte-1t2h2xw"> </h1> <!> <!> <!></div></div>'),fR=ce('<button type="button"></button>'),dR=ce('<div class="dots svelte-1t2h2xw"></div>'),hR=ce('<div class="banner svelte-1t2h2xw" role="group"><!> <!></div>');function pR(n,e){yt(e,!0);const t=8e3;let i=tt(0),r=tt(!1);const s=oe(()=>{const f=eR().map(h=>({key:h.name,...h,to:j3(h.go)}));if(f.length>0)return f;const d=Ec(He.store.featured[0])??He.store.sets[0];return d?[{key:d.name,label:d.label,description:d.description,color:d.color,seconds:null,to:{run:()=>Qd(d),label:ft("look"),set:d}}]:[]}),a=oe(()=>c(s)[c(i)%Math.max(1,c(s).length)]);Mn(()=>{if(c(s).length<2||c(r)||Js())return;c(i);const f=setTimeout(()=>Fe(i,(c(i)+1)%c(s).length),t);return()=>clearTimeout(f)});var o=Ht(),l=ht(o);{var u=f=>{var d=hR(),h=G(d);Ys(h,()=>c(a).key,x=>{var m=uR(),_=G(m);{var M=P=>{var N=sR();_e(()=>xt(N,"src",c(a).image)),z(P,N)},T=P=>{var N=aR(),k=L(ht(N),2),W=G(k);{var B=K=>{G0(K,{get set(){return c(a).to.set},size:300})},ne=K=>{Jd(K,{level:5,size:430,get color(){return c(a).color}})};ke(W,K=>{c(a).to?.set?K(B):K(ne,-1)})}z(P,N)};ke(_,P=>{c(a).image?P(M):P(T,-1)})}var S=L(_,2),R=G(S),E=Te(R,!0),v=L(R,2);{var y=P=>{var N=oR(),k=Te(N,!0);_e(()=>me(k,c(a).description)),z(P,N)};ke(v,P=>{c(a).description&&P(y)})}var C=L(v,2);{var w=P=>{var N=lR(),k=G(N);Ln(k,{name:"clock",size:18});var W=L(k,1,!0);_e(B=>me(W,B),[()=>Ut(Z.locale.ends,Wr(c(a).seconds,Z.locale))]),z(P,N)};ke(C,P=>{c(a).seconds&&P(w)})}var A=L(C,2);{var U=P=>{var N=cR(),k=Te(N,!0);_e(()=>me(k,c(a).to.label)),Ct("click",N,function(...W){c(a).to.run?.apply(this,W)}),z(P,N)};ke(A,P=>{c(a).to&&P(U)})}_e(P=>{_t(m,P),me(E,c(a).label)},[()=>z0(c(a).color)]),oi(1,m,()=>ki),z(x,m)});var p=L(h,2);{var g=x=>{var m=dR();st(m,23,()=>c(s),_=>_.key,(_,M,T)=>{var S=fR();let R;_e(()=>{xt(S,"aria-label",c(M).label),R=Ke(S,1,"svelte-1t2h2xw",null,R,{on:c(T)===c(i)%c(s).length})}),Ct("click",S,()=>Fe(i,c(T),!0)),z(_,S)}),z(x,m)};ke(p,x=>{c(s).length>1&&x(g)})}tn("pointerenter",d,()=>Fe(r,!0)),tn("pointerleave",d,()=>Fe(r,!1)),z(f,d)};ke(l,f=>{c(a)&&f(u)})}z(n,o),Mt()}an(["click"]);var mR=ce('<span class="own svelte-jgbinm"> </span>'),vR=ce('<button type="button"><!> <span class="body svelte-jgbinm"><b class="svelte-jgbinm"> </b> <small class="svelte-jgbinm"> </small> <span class="foot svelte-jgbinm"><!></span></span> <!></button>');function ed(n,e){yt(e,!0);let t=vt(e,"size",3,150),i=vt(e,"wide",3,!1);const r=oe(()=>X0(e.set)),s=oe(()=>e.set.token?He.numbers.customs[e.set.token]??0:0),a=oe(()=>e.set.ways.filter(E=>!(e.set.token&&E.length===1&&E[0].name===e.set.token)).map(E=>E.map(v=>({id:v.id,thing:v,count:v.count,was:0}))));var o=vR();let l;var u=G(o);G0(u,{get set(){return e.set},get size(){return t()}});var f=L(u,2),d=G(f),h=Te(d,!0),p=L(d,2),g=Te(p,!0),x=L(p,2),m=G(x);{var _=E=>{var v=qs();_e(y=>me(v,y),[()=>c(r).seconds>0?Ut(ft("opens"),Wr(c(r).seconds,Z.locale)):ft("closed")]),z(E,v)},M=E=>{var v=qs();_e(()=>me(v,Z.locale.shelf?.[e.set.rotate]??"")),z(E,v)},T=E=>{tl(E,{get prices(){return c(a)},size:25})};ke(m,E=>{c(r)?E(_):e.set.kind==="pick"&&e.set.rotate?E(M,1):c(a).length&&E(T,2)})}var S=L(f,2);{var R=E=>{var v=mR(),y=Te(v,!0);_e(C=>me(y,C),[()=>Ut(ft("owned"),ri(c(s)))]),z(E,v)};ke(S,E=>{c(s)>0&&E(R)})}_e(()=>{l=Ke(o,1,"case r-card svelte-jgbinm",null,l,{wide:i(),shut:!!c(r)}),o.disabled=!!c(r),me(h,e.set.label),me(g,e.set.description??"")}),Ct("click",o,()=>Qd(e.set)),z(n,o),Mt()}an(["click"]);var gR=ce('<img alt="" class="svelte-zz26vh"/>'),_R=ce('<em class="svelte-zz26vh"> </em>'),xR=ce('<span class="with svelte-zz26vh"><!><!></span>'),yR=ce("<!> <!>",1),MR=ce('<i class="svelte-zz26vh"> </i>'),SR=ce('<s class="svelte-zz26vh"> </s>'),bR=ce("<small> </small>"),wR=ce('<span class="flag svelte-zz26vh"> </span>'),ER=ce('<button type="button"><span class="art svelte-zz26vh"><!></span> <span class="body svelte-zz26vh"><b class="svelte-zz26vh"> </b> <span class="points svelte-zz26vh"><!> <!></span> <span class="foot svelte-zz26vh"><strong class="svelte-zz26vh"> </strong><!><!></span></span> <!></button>');function Y0(n,e){yt(e,!0);let t=vt(e,"level",3,1),i=vt(e,"on",3,!1),r=vt(e,"art",3,122);const s=oe(()=>e.pack.left===0),a=oe(()=>c(s)?e.pack.seconds?Ut(ft("again"),Wr(e.pack.seconds,Z.locale)):ft("bought"):e.pack.seconds?Ut(Z.locale.ends,Wr(e.pack.seconds,Z.locale)):e.pack.left!=null?Ut(ft("left"),e.pack.left):"");var o=ER();let l;var u=G(o),f=G(u);{var d=N=>{var k=gR();_e(()=>xt(k,"src",e.pack.image)),z(N,k)},h=N=>{var k=yR(),W=ht(k);{var B=K=>{Jd(K,{get level(){return t()},get size(){return r()},get color(){return e.pack.color}})};ke(W,K=>{e.pack.points>0&&K(B)})}var ne=L(W,2);st(ne,17,()=>e.pack.gives.slice(0,2),K=>K.id,(K,j)=>{var de=xR(),xe=G(de);{let Me=oe(()=>e.pack.points>0?r()*.46:r()*.62);Vt(xe,{get prize(){return c(j)},get size(){return c(Me)},tone:"var(--accent)"})}var pe=L(xe);{var ee=Me=>{var re=_R(),V=Te(re,!0);_e(se=>me(V,se),[()=>Xr(c(j))]),z(Me,re)},ve=oe(()=>Xr(c(j)));ke(pe,Me=>{c(ve)&&Me(ee)})}z(K,de)}),z(N,k)};ke(f,N=>{e.pack.image?N(d):N(h,-1)})}var p=L(u,2),g=G(p),x=Te(g,!0),m=L(g,2),_=G(m);{var M=N=>{var k=qs();_e(W=>me(k,W),[()=>ri(e.pack.points)]),z(N,k)};ke(_,N=>{e.pack.points>0&&N(M)})}var T=L(_,2);{var S=N=>{var k=MR(),W=Te(k);_e((B,ne)=>me(W,`+${B??""} ${ne??""}`),[()=>ri(e.pack.bonus),()=>ft("bonus")]),z(N,k)};ke(T,N=>{e.pack.bonus>0&&N(S)})}var R=L(m,2),E=G(R),v=Te(E,!0),y=L(E);{var C=N=>{var k=SR(),W=Te(k,!0);_e(B=>me(W,B),[()=>Ur(e.pack.was)]),z(N,k)};ke(y,N=>{e.pack.was&&N(C)})}var w=L(y);{var A=N=>{var k=bR();let W;var B=Te(k,!0);_e(()=>{W=Ke(k,1,"svelte-zz26vh",null,W,{soon:!c(s)&&e.pack.seconds}),me(B,c(a))}),z(N,k)};ke(w,N=>{c(a)&&N(A)})}var U=L(p,2);{var P=N=>{var k=wR(),W=Te(k,!0);_e(()=>me(W,e.pack.tag)),z(N,k)};ke(U,N=>{e.pack.tag&&!c(s)&&N(P)})}_e((N,k)=>{l=Ke(o,1,"pack r-card svelte-zz26vh",null,l,{on:i(),over:c(s)}),o.disabled=c(s),xt(o,"aria-pressed",i()),_t(o,N),me(x,e.pack.label),me(v,k)},[()=>z0(e.pack.color),()=>Ur(e.pack.price)]),Ct("click",o,()=>e.onpick(e.pack)),z(n,o),Mt()}an(["click"]);var TR=ce('<div class="beside svelte-1qqh1al"></div>'),Zp=ce('<h2 class="svelte-1qqh1al"> <button type="button" class="svelte-1qqh1al"> </button></h2> <div class="row svelte-1qqh1al"></div>',1),AR=ce('<div><!> <!> <section class="svelte-1qqh1al"><!></section></div>');function RR(n,e){yt(e,!0);const t=oe(()=>jf().filter(m=>m.left!==0)),i=oe(()=>q0(jf())),r=oe(()=>He.store.featured.map(Ec).filter(Boolean).slice(0,2)),s=oe(()=>He.store.sections[0]);function a(m){He.pack=m.index,Vs("topup")}var o=AR();let l;var u=G(o);pR(u,{});var f=L(u,2);{var d=m=>{var _=TR();st(_,21,()=>c(r),M=>M.index,(M,T)=>{ed(M,{get set(){return c(T)},wide:!0,size:118})}),z(m,_)};ke(f,m=>{c(r).length>0&&m(d)})}var h=L(f,2),p=G(h);{var g=m=>{var _=Zp(),M=ht(_),T=G(M),S=L(T),R=Te(S,!0),E=L(M,2);st(E,21,()=>c(t).slice(0,5),v=>v.index,(v,y)=>{{let C=oe(()=>c(i)(c(y)));Y0(v,{get pack(){return c(y)},get level(){return c(C)},art:104,onpick:a})}}),_e((v,y)=>{me(T,v),me(R,y)},[()=>ft("packages"),()=>ft("all")]),Ct("click",S,()=>Vs("topup")),z(m,_)},x=m=>{var _=Zp(),M=ht(_),T=G(M),S=L(T),R=Te(S,!0),E=L(M,2);st(E,21,()=>c(s).sets.map(Ec).filter(Boolean).slice(0,4),v=>v.index,(v,y)=>{ed(v,{get set(){return c(y)},wide:!0,size:104})}),_e(v=>{me(T,c(s).label),me(R,v)},[()=>ft("all")]),Ct("click",S,()=>Vs(c(s).name)),z(m,_)};ke(p,m=>{c(t).length>0?m(g):c(s)&&m(x,1)})}_e(()=>l=Ke(o,1,"front svelte-1qqh1al",null,l,{alone:c(r).length===0})),z(n,o),Mt()}an(["click"]);var Kp=ce('<p class="svelte-thuz9m"> </p>'),CR=ce('<div class="row top svelte-thuz9m"><time class="svelte-thuz9m"> </time> <span class="what svelte-thuz9m"><b class="svelte-thuz9m"> </b><small class="svelte-thuz9m"> </small></span> <span class="sum svelte-thuz9m"> </span> <span class="got svelte-thuz9m"><!></span> <span> </span> <small class="id svelte-thuz9m"> </small></div>'),PR=ce('<span class="svelte-thuz9m"><!> </span>'),LR=ce('<span class="svelte-thuz9m"> </span>'),NR=ce('<div class="row open svelte-thuz9m"><time class="svelte-thuz9m"> </time> <span class="what svelte-thuz9m"><b class="svelte-thuz9m"> </b><small class="svelte-thuz9m"> </small></span> <span class="things svelte-thuz9m"><!> <!></span></div>'),IR=ce('<div class="history svelte-thuz9m"><!> <div class="rows scroll svelte-thuz9m"><!></div></div>');function DR(n,e){yt(e,!0);const t={3:"ok",4:"wait",5:"no"};let i=tt(ii(Un(()=>He.store.topup?1:2)));const r=oe(()=>[...He.store.topup?[{name:1,label:ft("tops")}]:[],{name:2,label:ft("opens_tab")}]),s=oe(()=>He.history[c(i)]),a=m=>Z.locale.shop?.status?.[m-1]??"",o=new Intl.DateTimeFormat("en-GB",{day:"2-digit",month:"short",hour:"2-digit",minute:"2-digit"});Mn(()=>{if(c(s)!==null)return;const m=c(i);Jp(m);const _=setInterval(()=>Jp(m),2500);return()=>clearInterval(_)});var l=IR(),u=G(l);wv(u,{get items(){return c(r)},get value(){return c(i)},onchange:m=>Fe(i,m,!0)});var f=L(u,2),d=G(f);{var h=m=>{var _=Kp(),M=Te(_,!0);_e(T=>me(M,T),[()=>ft("loading")]),z(m,_)},p=m=>{var _=Kp(),M=Te(_,!0);_e(T=>me(M,T),[()=>c(i)===1?ft("no_tops"):ft("no_opens")]),z(m,_)},g=m=>{var _=Ht(),M=ht(_);st(M,17,()=>c(s),T=>T.id,(T,S)=>{var R=CR(),E=G(R),v=Te(E,!0),y=L(E,2),C=G(y),w=Te(C,!0),A=L(C),U=Te(A,!0),P=L(y,2),N=Te(P,!0),k=L(P,2),W=G(k);{var B=xe=>{var pe=qs();_e(ee=>me(pe,`+${ee??""}`),[()=>ri(c(S).points)]),z(xe,pe)};ke(W,xe=>{c(S).status===3&&c(S).points>0&&xe(B)})}var ne=L(k,2),K=Te(ne,!0),j=L(ne,2),de=Te(j,!0);_e((xe,pe,ee,ve)=>{me(v,xe),me(w,pe),me(U,c(S).channel),me(N,ee),Ke(ne,1,`state ${t[c(S).status]??""??""}`,"svelte-thuz9m"),me(K,ve),me(de,c(S).id)},[()=>o.format(c(S).at*1e3),()=>c(S).label??ft("own"),()=>Ur(c(S).amount),()=>a(c(S).status)]),z(T,R)}),z(m,_)},x=m=>{var _=Ht(),M=ht(_);st(M,17,()=>c(s),Zt,(T,S)=>{var R=NR(),E=G(R),v=Te(E,!0),y=L(E,2),C=G(y),w=Te(C),A=L(C),U=Te(A,!0),P=L(y,2),N=G(P);st(N,17,()=>c(S).got.slice(0,6),Zt,(B,ne)=>{var K=PR(),j=G(K);Vt(j,{get prize(){return c(ne)},size:40,tone:"var(--accent)"});var de=L(j,1,!0);_e(xe=>me(de,xe),[()=>fc(c(ne),c(ne).count)]),z(B,K)});var k=L(N,2);{var W=B=>{var ne=LR(),K=Te(ne);_e(()=>me(K,`+${c(S).got.length-6}`)),z(B,ne)};ke(k,B=>{c(S).got.length>6&&B(W)})}_e((B,ne)=>{me(v,B),me(w,`${c(S).label??""}${c(S).count>1?` x${c(S).count}`:""}`),me(U,ne)},[()=>o.format(c(S).at*1e3),()=>c(S).paid.map(B=>fc(B,B.count)).join(", ")]),z(T,R)}),z(m,_)};ke(d,m=>{c(s)===null?m(h):c(s).length===0?m(p,1):c(i)===1?m(g,2):m(x,-1)})}jt(f,m=>mi?.(m)),z(n,l),Mt()}const eo=function(n,e){let r=n;const s=bo[e];let a=null,o=0,l=null;const u=[],f={},d=function(v,y){o=r*4+17,a=(function(C){const w=new Array(C);for(let A=0;A<C;A+=1){w[A]=new Array(C);for(let U=0;U<C;U+=1)w[A][U]=null}return w})(o),h(0,0),h(o-7,0),h(0,o-7),x(),g(),_(v,y),r>=7&&m(v),l==null&&(l=S(r,s,u)),M(l,y)},h=function(v,y){for(let C=-1;C<=7;C+=1)if(!(v+C<=-1||o<=v+C))for(let w=-1;w<=7;w+=1)y+w<=-1||o<=y+w||(0<=C&&C<=6&&(w==0||w==6)||0<=w&&w<=6&&(C==0||C==6)||2<=C&&C<=4&&2<=w&&w<=4?a[v+C][y+w]=!0:a[v+C][y+w]=!1)},p=function(){let v=0,y=0;for(let C=0;C<8;C+=1){d(!0,C);const w=is.getLostPoint(f);(C==0||v>w)&&(v=w,y=C)}return y},g=function(){for(let v=8;v<o-8;v+=1)a[v][6]==null&&(a[v][6]=v%2==0);for(let v=8;v<o-8;v+=1)a[6][v]==null&&(a[6][v]=v%2==0)},x=function(){const v=is.getPatternPosition(r);for(let y=0;y<v.length;y+=1)for(let C=0;C<v.length;C+=1){const w=v[y],A=v[C];if(a[w][A]==null)for(let U=-2;U<=2;U+=1)for(let P=-2;P<=2;P+=1)U==-2||U==2||P==-2||P==2||U==0&&P==0?a[w+U][A+P]=!0:a[w+U][A+P]=!1}},m=function(v){const y=is.getBCHTypeNumber(r);for(let C=0;C<18;C+=1){const w=!v&&(y>>C&1)==1;a[Math.floor(C/3)][C%3+o-8-3]=w}for(let C=0;C<18;C+=1){const w=!v&&(y>>C&1)==1;a[C%3+o-8-3][Math.floor(C/3)]=w}},_=function(v,y){const C=s<<3|y,w=is.getBCHTypeInfo(C);for(let A=0;A<15;A+=1){const U=!v&&(w>>A&1)==1;A<6?a[A][8]=U:A<8?a[A+1][8]=U:a[o-15+A][8]=U}for(let A=0;A<15;A+=1){const U=!v&&(w>>A&1)==1;A<8?a[8][o-A-1]=U:A<9?a[8][15-A-1+1]=U:a[8][15-A-1]=U}a[o-8][8]=!v},M=function(v,y){let C=-1,w=o-1,A=7,U=0;const P=is.getMaskFunction(y);for(let N=o-1;N>0;N-=2)for(N==6&&(N-=1);;){for(let k=0;k<2;k+=1)if(a[w][N-k]==null){let W=!1;U<v.length&&(W=(v[U]>>>A&1)==1),P(w,N-k)&&(W=!W),a[w][N-k]=W,A-=1,A==-1&&(U+=1,A=7)}if(w+=C,w<0||o<=w){w-=C,C=-C;break}}},T=function(v,y){let C=0,w=0,A=0;const U=new Array(y.length),P=new Array(y.length);for(let B=0;B<y.length;B+=1){const ne=y[B].dataCount,K=y[B].totalCount-ne;w=Math.max(w,ne),A=Math.max(A,K),U[B]=new Array(ne);for(let pe=0;pe<U[B].length;pe+=1)U[B][pe]=255&v.getBuffer()[pe+C];C+=ne;const j=is.getErrorCorrectPolynomial(K),xe=Zo(U[B],j.getLength()-1).mod(j);P[B]=new Array(j.getLength()-1);for(let pe=0;pe<P[B].length;pe+=1){const ee=pe+xe.getLength()-P[B].length;P[B][pe]=ee>=0?xe.getAt(ee):0}}let N=0;for(let B=0;B<y.length;B+=1)N+=y[B].totalCount;const k=new Array(N);let W=0;for(let B=0;B<w;B+=1)for(let ne=0;ne<y.length;ne+=1)B<U[ne].length&&(k[W]=U[ne][B],W+=1);for(let B=0;B<A;B+=1)for(let ne=0;ne<y.length;ne+=1)B<P[ne].length&&(k[W]=P[ne][B],W+=1);return k},S=function(v,y,C){const w=Qp.getRSBlocks(v,y),A=$p();for(let P=0;P<C.length;P+=1){const N=C[P];A.put(N.getMode(),4),A.put(N.getLength(),is.getLengthInBits(N.getMode(),v)),N.write(A)}let U=0;for(let P=0;P<w.length;P+=1)U+=w[P].dataCount;if(A.getLengthInBits()>U*8)throw"code length overflow. ("+A.getLengthInBits()+">"+U*8+")";for(A.getLengthInBits()+4<=U*8&&A.put(0,4);A.getLengthInBits()%8!=0;)A.putBit(!1);for(;!(A.getLengthInBits()>=U*8||(A.put(236,8),A.getLengthInBits()>=U*8));)A.put(17,8);return T(A,w)};f.addData=function(v,y){y=y||"Byte";let C=null;switch(y){case"Numeric":C=UR(v);break;case"Alphanumeric":C=OR(v);break;case"Byte":C=kR(v);break;case"Kanji":C=FR(v);break;default:throw"mode:"+y}u.push(C),l=null},f.isDark=function(v,y){if(v<0||o<=v||y<0||o<=y)throw v+","+y;return a[v][y]},f.getModuleCount=function(){return o},f.make=function(){if(r<1){let v=1;for(;v<40;v++){const y=Qp.getRSBlocks(v,s),C=$p();for(let A=0;A<u.length;A++){const U=u[A];C.put(U.getMode(),4),C.put(U.getLength(),is.getLengthInBits(U.getMode(),v)),U.write(C)}let w=0;for(let A=0;A<y.length;A++)w+=y[A].dataCount;if(C.getLengthInBits()<=w*8)break}r=v}d(!1,p())},f.createTableTag=function(v,y){v=v||2,y=typeof y>"u"?v*4:y;let C="";C+='<table style="',C+=" border-width: 0px; border-style: none;",C+=" border-collapse: collapse;",C+=" padding: 0px; margin: "+y+"px;",C+='">',C+="<tbody>";for(let w=0;w<f.getModuleCount();w+=1){C+="<tr>";for(let A=0;A<f.getModuleCount();A+=1)C+='<td style="',C+=" border-width: 0px; border-style: none;",C+=" border-collapse: collapse;",C+=" padding: 0px; margin: 0px;",C+=" width: "+v+"px;",C+=" height: "+v+"px;",C+=" background-color: ",C+=f.isDark(w,A)?"#000000":"#ffffff",C+=";",C+='"/>';C+="</tr>"}return C+="</tbody>",C+="</table>",C},f.createSvgTag=function(v,y,C,w){let A={};typeof arguments[0]=="object"&&(A=arguments[0],v=A.cellSize,y=A.margin,C=A.alt,w=A.title),v=v||2,y=typeof y>"u"?v*4:y,C=typeof C=="string"?{text:C}:C||{},C.text=C.text||null,C.id=C.text?C.id||"qrcode-description":null,w=typeof w=="string"?{text:w}:w||{},w.text=w.text||null,w.id=w.text?w.id||"qrcode-title":null;const U=f.getModuleCount()*v+y*2;let P,N,k,W,B="",ne;for(ne="l"+v+",0 0,"+v+" -"+v+",0 0,-"+v+"z ",B+='<svg version="1.1" xmlns="http://www.w3.org/2000/svg"',B+=A.scalable?"":' width="'+U+'px" height="'+U+'px"',B+=' viewBox="0 0 '+U+" "+U+'" ',B+=' preserveAspectRatio="xMinYMin meet"',B+=w.text||C.text?' role="img" aria-labelledby="'+R([w.id,C.id].join(" ").trim())+'"':"",B+=">",B+=w.text?'<title id="'+R(w.id)+'">'+R(w.text)+"</title>":"",B+=C.text?'<description id="'+R(C.id)+'">'+R(C.text)+"</description>":"",B+='<rect width="100%" height="100%" fill="white" cx="0" cy="0"/>',B+='<path d="',k=0;k<f.getModuleCount();k+=1)for(W=k*v+y,P=0;P<f.getModuleCount();P+=1)f.isDark(k,P)&&(N=P*v+y,B+="M"+N+","+W+ne);return B+='" stroke="transparent" fill="black"/>',B+="</svg>",B},f.createDataURL=function(v,y){v=v||2,y=typeof y>"u"?v*4:y;const C=f.getModuleCount()*v+y*2,w=y,A=C-y;return HR(C,C,function(U,P){if(w<=U&&U<A&&w<=P&&P<A){const N=Math.floor((U-w)/v),k=Math.floor((P-w)/v);return f.isDark(k,N)?0:1}else return 1})},f.createImgTag=function(v,y,C){v=v||2,y=typeof y>"u"?v*4:y;const w=f.getModuleCount()*v+y*2;let A="";return A+="<img",A+=' src="',A+=f.createDataURL(v,y),A+='"',A+=' width="',A+=w,A+='"',A+=' height="',A+=w,A+='"',C&&(A+=' alt="',A+=R(C),A+='"'),A+="/>",A};const R=function(v){let y="";for(let C=0;C<v.length;C+=1){const w=v.charAt(C);switch(w){case"<":y+="&lt;";break;case">":y+="&gt;";break;case"&":y+="&amp;";break;case'"':y+="&quot;";break;default:y+=w;break}}return y},E=function(v){v=typeof v>"u"?2:v;const C=f.getModuleCount()*1+v*2,w=v,A=C-v;let U,P,N,k,W;const B={"██":"█","█ ":"▀"," █":"▄","  ":" "},ne={"██":"▀","█ ":"▀"," █":" ","  ":" "};let K="";for(U=0;U<C;U+=2){for(N=Math.floor((U-w)/1),k=Math.floor((U+1-w)/1),P=0;P<C;P+=1)W="█",w<=P&&P<A&&w<=U&&U<A&&f.isDark(N,Math.floor((P-w)/1))&&(W=" "),w<=P&&P<A&&w<=U+1&&U+1<A&&f.isDark(k,Math.floor((P-w)/1))?W+=" ":W+="█",K+=v<1&&U+1>=A?ne[W]:B[W];K+=`
`}return C%2&&v>0?K.substring(0,K.length-C-1)+Array(C+1).join("▀"):K.substring(0,K.length-1)};return f.createASCII=function(v,y){if(v=v||1,v<2)return E(y);v-=1,y=typeof y>"u"?v*2:y;const C=f.getModuleCount()*v+y*2,w=y,A=C-y;let U,P,N,k;const W=Array(v+1).join("██"),B=Array(v+1).join("  ");let ne="",K="";for(U=0;U<C;U+=1){for(N=Math.floor((U-w)/v),K="",P=0;P<C;P+=1)k=1,w<=P&&P<A&&w<=U&&U<A&&f.isDark(N,Math.floor((P-w)/v))&&(k=0),K+=k?W:B;for(N=0;N<v;N+=1)ne+=K+`
`}return ne.substring(0,ne.length-1)},f.renderTo2dContext=function(v,y){y=y||2;const C=f.getModuleCount();for(let w=0;w<C;w++)for(let A=0;A<C;A++)v.fillStyle=f.isDark(w,A)?"black":"white",v.fillRect(A*y,w*y,y,y)},f};eo.stringToBytes=function(n){const e=[];for(let t=0;t<n.length;t+=1){const i=n.charCodeAt(t);e.push(i&255)}return e};eo.createStringToBytes=function(n,e){const t=(function(){const r=BR(n),s=function(){const l=r.read();if(l==-1)throw"eof";return l};let a=0;const o={};for(;;){const l=r.read();if(l==-1)break;const u=s(),f=s(),d=s(),h=String.fromCharCode(l<<8|u),p=f<<8|d;o[h]=p,a+=1}if(a!=e)throw a+" != "+e;return o})(),i=63;return function(r){const s=[];for(let a=0;a<r.length;a+=1){const o=r.charCodeAt(a);if(o<128)s.push(o);else{const l=t[r.charAt(a)];typeof l=="number"?(l&255)==l?s.push(l):(s.push(l>>>8),s.push(l&255)):s.push(i)}}return s}};const Bn={MODE_NUMBER:1,MODE_ALPHA_NUM:2,MODE_8BIT_BYTE:4,MODE_KANJI:8},bo={L:1,M:0,Q:3,H:2},ns={PATTERN000:0,PATTERN001:1,PATTERN010:2,PATTERN011:3,PATTERN100:4,PATTERN101:5,PATTERN110:6,PATTERN111:7},is=(function(){const n=[[],[6,18],[6,22],[6,26],[6,30],[6,34],[6,22,38],[6,24,42],[6,26,46],[6,28,50],[6,30,54],[6,32,58],[6,34,62],[6,26,46,66],[6,26,48,70],[6,26,50,74],[6,30,54,78],[6,30,56,82],[6,30,58,86],[6,34,62,90],[6,28,50,72,94],[6,26,50,74,98],[6,30,54,78,102],[6,28,54,80,106],[6,32,58,84,110],[6,30,58,86,114],[6,34,62,90,118],[6,26,50,74,98,122],[6,30,54,78,102,126],[6,26,52,78,104,130],[6,30,56,82,108,134],[6,34,60,86,112,138],[6,30,58,86,114,142],[6,34,62,90,118,146],[6,30,54,78,102,126,150],[6,24,50,76,102,128,154],[6,28,54,80,106,132,158],[6,32,58,84,110,136,162],[6,26,54,82,110,138,166],[6,30,58,86,114,142,170]],e=1335,t=7973,i=21522,r={},s=function(a){let o=0;for(;a!=0;)o+=1,a>>>=1;return o};return r.getBCHTypeInfo=function(a){let o=a<<10;for(;s(o)-s(e)>=0;)o^=e<<s(o)-s(e);return(a<<10|o)^i},r.getBCHTypeNumber=function(a){let o=a<<12;for(;s(o)-s(t)>=0;)o^=t<<s(o)-s(t);return a<<12|o},r.getPatternPosition=function(a){return n[a-1]},r.getMaskFunction=function(a){switch(a){case ns.PATTERN000:return function(o,l){return(o+l)%2==0};case ns.PATTERN001:return function(o,l){return o%2==0};case ns.PATTERN010:return function(o,l){return l%3==0};case ns.PATTERN011:return function(o,l){return(o+l)%3==0};case ns.PATTERN100:return function(o,l){return(Math.floor(o/2)+Math.floor(l/3))%2==0};case ns.PATTERN101:return function(o,l){return o*l%2+o*l%3==0};case ns.PATTERN110:return function(o,l){return(o*l%2+o*l%3)%2==0};case ns.PATTERN111:return function(o,l){return(o*l%3+(o+l)%2)%2==0};default:throw"bad maskPattern:"+a}},r.getErrorCorrectPolynomial=function(a){let o=Zo([1],0);for(let l=0;l<a;l+=1)o=o.multiply(Zo([1,ss.gexp(l)],0));return o},r.getLengthInBits=function(a,o){if(1<=o&&o<10)switch(a){case Bn.MODE_NUMBER:return 10;case Bn.MODE_ALPHA_NUM:return 9;case Bn.MODE_8BIT_BYTE:return 8;case Bn.MODE_KANJI:return 8;default:throw"mode:"+a}else if(o<27)switch(a){case Bn.MODE_NUMBER:return 12;case Bn.MODE_ALPHA_NUM:return 11;case Bn.MODE_8BIT_BYTE:return 16;case Bn.MODE_KANJI:return 10;default:throw"mode:"+a}else if(o<41)switch(a){case Bn.MODE_NUMBER:return 14;case Bn.MODE_ALPHA_NUM:return 13;case Bn.MODE_8BIT_BYTE:return 16;case Bn.MODE_KANJI:return 12;default:throw"mode:"+a}else throw"type:"+o},r.getLostPoint=function(a){const o=a.getModuleCount();let l=0;for(let d=0;d<o;d+=1)for(let h=0;h<o;h+=1){let p=0;const g=a.isDark(d,h);for(let x=-1;x<=1;x+=1)if(!(d+x<0||o<=d+x))for(let m=-1;m<=1;m+=1)h+m<0||o<=h+m||x==0&&m==0||g==a.isDark(d+x,h+m)&&(p+=1);p>5&&(l+=3+p-5)}for(let d=0;d<o-1;d+=1)for(let h=0;h<o-1;h+=1){let p=0;a.isDark(d,h)&&(p+=1),a.isDark(d+1,h)&&(p+=1),a.isDark(d,h+1)&&(p+=1),a.isDark(d+1,h+1)&&(p+=1),(p==0||p==4)&&(l+=3)}for(let d=0;d<o;d+=1)for(let h=0;h<o-6;h+=1)a.isDark(d,h)&&!a.isDark(d,h+1)&&a.isDark(d,h+2)&&a.isDark(d,h+3)&&a.isDark(d,h+4)&&!a.isDark(d,h+5)&&a.isDark(d,h+6)&&(l+=40);for(let d=0;d<o;d+=1)for(let h=0;h<o-6;h+=1)a.isDark(h,d)&&!a.isDark(h+1,d)&&a.isDark(h+2,d)&&a.isDark(h+3,d)&&a.isDark(h+4,d)&&!a.isDark(h+5,d)&&a.isDark(h+6,d)&&(l+=40);let u=0;for(let d=0;d<o;d+=1)for(let h=0;h<o;h+=1)a.isDark(h,d)&&(u+=1);const f=Math.abs(100*u/o/o-50)/5;return l+=f*10,l},r})(),ss=(function(){const n=new Array(256),e=new Array(256);for(let i=0;i<8;i+=1)n[i]=1<<i;for(let i=8;i<256;i+=1)n[i]=n[i-4]^n[i-5]^n[i-6]^n[i-8];for(let i=0;i<255;i+=1)e[n[i]]=i;const t={};return t.glog=function(i){if(i<1)throw"glog("+i+")";return e[i]},t.gexp=function(i){for(;i<0;)i+=255;for(;i>=256;)i-=255;return n[i]},t})(),Zo=function(n,e){if(typeof n.length>"u")throw n.length+"/"+e;const t=(function(){let r=0;for(;r<n.length&&n[r]==0;)r+=1;const s=new Array(n.length-r+e);for(let a=0;a<n.length-r;a+=1)s[a]=n[a+r];return s})(),i={};return i.getAt=function(r){return t[r]},i.getLength=function(){return t.length},i.multiply=function(r){const s=new Array(i.getLength()+r.getLength()-1);for(let a=0;a<i.getLength();a+=1)for(let o=0;o<r.getLength();o+=1)s[a+o]^=ss.gexp(ss.glog(i.getAt(a))+ss.glog(r.getAt(o)));return Zo(s,0)},i.mod=function(r){if(i.getLength()-r.getLength()<0)return i;const s=ss.glog(i.getAt(0))-ss.glog(r.getAt(0)),a=new Array(i.getLength());for(let o=0;o<i.getLength();o+=1)a[o]=i.getAt(o);for(let o=0;o<r.getLength();o+=1)a[o]^=ss.gexp(ss.glog(r.getAt(o))+s);return Zo(a,0).mod(r)},i},Qp=(function(){const n=[[1,26,19],[1,26,16],[1,26,13],[1,26,9],[1,44,34],[1,44,28],[1,44,22],[1,44,16],[1,70,55],[1,70,44],[2,35,17],[2,35,13],[1,100,80],[2,50,32],[2,50,24],[4,25,9],[1,134,108],[2,67,43],[2,33,15,2,34,16],[2,33,11,2,34,12],[2,86,68],[4,43,27],[4,43,19],[4,43,15],[2,98,78],[4,49,31],[2,32,14,4,33,15],[4,39,13,1,40,14],[2,121,97],[2,60,38,2,61,39],[4,40,18,2,41,19],[4,40,14,2,41,15],[2,146,116],[3,58,36,2,59,37],[4,36,16,4,37,17],[4,36,12,4,37,13],[2,86,68,2,87,69],[4,69,43,1,70,44],[6,43,19,2,44,20],[6,43,15,2,44,16],[4,101,81],[1,80,50,4,81,51],[4,50,22,4,51,23],[3,36,12,8,37,13],[2,116,92,2,117,93],[6,58,36,2,59,37],[4,46,20,6,47,21],[7,42,14,4,43,15],[4,133,107],[8,59,37,1,60,38],[8,44,20,4,45,21],[12,33,11,4,34,12],[3,145,115,1,146,116],[4,64,40,5,65,41],[11,36,16,5,37,17],[11,36,12,5,37,13],[5,109,87,1,110,88],[5,65,41,5,66,42],[5,54,24,7,55,25],[11,36,12,7,37,13],[5,122,98,1,123,99],[7,73,45,3,74,46],[15,43,19,2,44,20],[3,45,15,13,46,16],[1,135,107,5,136,108],[10,74,46,1,75,47],[1,50,22,15,51,23],[2,42,14,17,43,15],[5,150,120,1,151,121],[9,69,43,4,70,44],[17,50,22,1,51,23],[2,42,14,19,43,15],[3,141,113,4,142,114],[3,70,44,11,71,45],[17,47,21,4,48,22],[9,39,13,16,40,14],[3,135,107,5,136,108],[3,67,41,13,68,42],[15,54,24,5,55,25],[15,43,15,10,44,16],[4,144,116,4,145,117],[17,68,42],[17,50,22,6,51,23],[19,46,16,6,47,17],[2,139,111,7,140,112],[17,74,46],[7,54,24,16,55,25],[34,37,13],[4,151,121,5,152,122],[4,75,47,14,76,48],[11,54,24,14,55,25],[16,45,15,14,46,16],[6,147,117,4,148,118],[6,73,45,14,74,46],[11,54,24,16,55,25],[30,46,16,2,47,17],[8,132,106,4,133,107],[8,75,47,13,76,48],[7,54,24,22,55,25],[22,45,15,13,46,16],[10,142,114,2,143,115],[19,74,46,4,75,47],[28,50,22,6,51,23],[33,46,16,4,47,17],[8,152,122,4,153,123],[22,73,45,3,74,46],[8,53,23,26,54,24],[12,45,15,28,46,16],[3,147,117,10,148,118],[3,73,45,23,74,46],[4,54,24,31,55,25],[11,45,15,31,46,16],[7,146,116,7,147,117],[21,73,45,7,74,46],[1,53,23,37,54,24],[19,45,15,26,46,16],[5,145,115,10,146,116],[19,75,47,10,76,48],[15,54,24,25,55,25],[23,45,15,25,46,16],[13,145,115,3,146,116],[2,74,46,29,75,47],[42,54,24,1,55,25],[23,45,15,28,46,16],[17,145,115],[10,74,46,23,75,47],[10,54,24,35,55,25],[19,45,15,35,46,16],[17,145,115,1,146,116],[14,74,46,21,75,47],[29,54,24,19,55,25],[11,45,15,46,46,16],[13,145,115,6,146,116],[14,74,46,23,75,47],[44,54,24,7,55,25],[59,46,16,1,47,17],[12,151,121,7,152,122],[12,75,47,26,76,48],[39,54,24,14,55,25],[22,45,15,41,46,16],[6,151,121,14,152,122],[6,75,47,34,76,48],[46,54,24,10,55,25],[2,45,15,64,46,16],[17,152,122,4,153,123],[29,74,46,14,75,47],[49,54,24,10,55,25],[24,45,15,46,46,16],[4,152,122,18,153,123],[13,74,46,32,75,47],[48,54,24,14,55,25],[42,45,15,32,46,16],[20,147,117,4,148,118],[40,75,47,7,76,48],[43,54,24,22,55,25],[10,45,15,67,46,16],[19,148,118,6,149,119],[18,75,47,31,76,48],[34,54,24,34,55,25],[20,45,15,61,46,16]],e=function(r,s){const a={};return a.totalCount=r,a.dataCount=s,a},t={},i=function(r,s){switch(s){case bo.L:return n[(r-1)*4+0];case bo.M:return n[(r-1)*4+1];case bo.Q:return n[(r-1)*4+2];case bo.H:return n[(r-1)*4+3];default:return}};return t.getRSBlocks=function(r,s){const a=i(r,s);if(typeof a>"u")throw"bad rs block @ typeNumber:"+r+"/errorCorrectionLevel:"+s;const o=a.length/3,l=[];for(let u=0;u<o;u+=1){const f=a[u*3+0],d=a[u*3+1],h=a[u*3+2];for(let p=0;p<f;p+=1)l.push(e(d,h))}return l},t})(),$p=function(){const n=[];let e=0;const t={};return t.getBuffer=function(){return n},t.getAt=function(i){const r=Math.floor(i/8);return(n[r]>>>7-i%8&1)==1},t.put=function(i,r){for(let s=0;s<r;s+=1)t.putBit((i>>>r-s-1&1)==1)},t.getLengthInBits=function(){return e},t.putBit=function(i){const r=Math.floor(e/8);n.length<=r&&n.push(0),i&&(n[r]|=128>>>e%8),e+=1},t},UR=function(n){const e=Bn.MODE_NUMBER,t=n,i={};i.getMode=function(){return e},i.getLength=function(a){return t.length},i.write=function(a){const o=t;let l=0;for(;l+2<o.length;)a.put(r(o.substring(l,l+3)),10),l+=3;l<o.length&&(o.length-l==1?a.put(r(o.substring(l,l+1)),4):o.length-l==2&&a.put(r(o.substring(l,l+2)),7))};const r=function(a){let o=0;for(let l=0;l<a.length;l+=1)o=o*10+s(a.charAt(l));return o},s=function(a){if("0"<=a&&a<="9")return a.charCodeAt(0)-48;throw"illegal char :"+a};return i},OR=function(n){const e=Bn.MODE_ALPHA_NUM,t=n,i={};i.getMode=function(){return e},i.getLength=function(s){return t.length},i.write=function(s){const a=t;let o=0;for(;o+1<a.length;)s.put(r(a.charAt(o))*45+r(a.charAt(o+1)),11),o+=2;o<a.length&&s.put(r(a.charAt(o)),6)};const r=function(s){if("0"<=s&&s<="9")return s.charCodeAt(0)-48;if("A"<=s&&s<="Z")return s.charCodeAt(0)-65+10;switch(s){case" ":return 36;case"$":return 37;case"%":return 38;case"*":return 39;case"+":return 40;case"-":return 41;case".":return 42;case"/":return 43;case":":return 44;default:throw"illegal char :"+s}};return i},kR=function(n){const e=Bn.MODE_8BIT_BYTE,t=eo.stringToBytes(n),i={};return i.getMode=function(){return e},i.getLength=function(r){return t.length},i.write=function(r){for(let s=0;s<t.length;s+=1)r.put(t[s],8)},i},FR=function(n){const e=Bn.MODE_KANJI,t=eo.stringToBytes;(function(s,a){const o=t(s);if(o.length!=2||(o[0]<<8|o[1])!=a)throw"sjis not supported."})("友",38726);const i=t(n),r={};return r.getMode=function(){return e},r.getLength=function(s){return~~(i.length/2)},r.write=function(s){const a=i;let o=0;for(;o+1<a.length;){let l=(255&a[o])<<8|255&a[o+1];if(33088<=l&&l<=40956)l-=33088;else if(57408<=l&&l<=60351)l-=49472;else throw"illegal char at "+(o+1)+"/"+l;l=(l>>>8&255)*192+(l&255),s.put(l,13),o+=2}if(o<a.length)throw"illegal char at "+(o+1)},r},J0=function(){const n=[],e={};return e.writeByte=function(t){n.push(t&255)},e.writeShort=function(t){e.writeByte(t),e.writeByte(t>>>8)},e.writeBytes=function(t,i,r){i=i||0,r=r||t.length;for(let s=0;s<r;s+=1)e.writeByte(t[s+i])},e.writeString=function(t){for(let i=0;i<t.length;i+=1)e.writeByte(t.charCodeAt(i))},e.toByteArray=function(){return n},e.toString=function(){let t="";t+="[";for(let i=0;i<n.length;i+=1)i>0&&(t+=","),t+=n[i];return t+="]",t},e},zR=function(){let n=0,e=0,t=0,i="";const r={},s=function(o){i+=String.fromCharCode(a(o&63))},a=function(o){if(o<0)throw"n:"+o;if(o<26)return 65+o;if(o<52)return 97+(o-26);if(o<62)return 48+(o-52);if(o==62)return 43;if(o==63)return 47;throw"n:"+o};return r.writeByte=function(o){for(n=n<<8|o&255,e+=8,t+=1;e>=6;)s(n>>>e-6),e-=6},r.flush=function(){if(e>0&&(s(n<<6-e),n=0,e=0),t%3!=0){const o=3-t%3;for(let l=0;l<o;l+=1)i+="="}},r.toString=function(){return i},r},BR=function(n){const e=n;let t=0,i=0,r=0;const s={};s.read=function(){for(;r<8;){if(t>=e.length){if(r==0)return-1;throw"unexpected end of file./"+r}const l=e.charAt(t);if(t+=1,l=="=")return r=0,-1;if(l.match(/^\s$/))continue;i=i<<6|a(l.charCodeAt(0)),r+=6}const o=i>>>r-8&255;return r-=8,o};const a=function(o){if(65<=o&&o<=90)return o-65;if(97<=o&&o<=122)return o-97+26;if(48<=o&&o<=57)return o-48+52;if(o==43)return 62;if(o==47)return 63;throw"c:"+o};return s},GR=function(n,e){const t=n,i=e,r=new Array(n*e),s={};s.setPixel=function(u,f,d){r[f*t+u]=d},s.write=function(u){u.writeString("GIF87a"),u.writeShort(t),u.writeShort(i),u.writeByte(128),u.writeByte(0),u.writeByte(0),u.writeByte(0),u.writeByte(0),u.writeByte(0),u.writeByte(255),u.writeByte(255),u.writeByte(255),u.writeString(","),u.writeShort(0),u.writeShort(0),u.writeShort(t),u.writeShort(i),u.writeByte(0);const f=2,d=o(f);u.writeByte(f);let h=0;for(;d.length-h>255;)u.writeByte(255),u.writeBytes(d,h,255),h+=255;u.writeByte(d.length-h),u.writeBytes(d,h,d.length-h),u.writeByte(0),u.writeString(";")};const a=function(u){const f=u;let d=0,h=0;const p={};return p.write=function(g,x){if(g>>>x)throw"length over";for(;d+x>=8;)f.writeByte(255&(g<<d|h)),x-=8-d,g>>>=8-d,h=0,d=0;h=g<<d|h,d=d+x},p.flush=function(){d>0&&f.writeByte(h)},p},o=function(u){const f=1<<u,d=(1<<u)+1;let h=u+1;const p=l();for(let M=0;M<f;M+=1)p.add(String.fromCharCode(M));p.add(String.fromCharCode(f)),p.add(String.fromCharCode(d));const g=J0(),x=a(g);x.write(f,h);let m=0,_=String.fromCharCode(r[m]);for(m+=1;m<r.length;){const M=String.fromCharCode(r[m]);m+=1,p.contains(_+M)?_=_+M:(x.write(p.indexOf(_),h),p.size()<4095&&(p.size()==1<<h&&(h+=1),p.add(_+M)),_=M)}return x.write(p.indexOf(_),h),x.write(d,h),x.flush(),g.toByteArray()},l=function(){const u={};let f=0;const d={};return d.add=function(h){if(d.contains(h))throw"dup key:"+h;u[h]=f,f+=1},d.size=function(){return f},d.indexOf=function(h){return u[h]},d.contains=function(h){return typeof u[h]<"u"},d};return s},HR=function(n,e,t){const i=GR(n,e);for(let o=0;o<e;o+=1)for(let l=0;l<n;l+=1)i.setPixel(l,o,t(l,o));const r=J0();i.write(r);const s=zR(),a=r.toByteArray();for(let o=0;o<a.length;o+=1)s.writeByte(a[o]);return s.flush(),"data:image/gif;base64,"+s};eo.stringToBytes;var VR=pt('<svg shape-rendering="crispEdges" role="img" aria-label="QR" class="svelte-1b7a9kv"><rect x="-4" y="-4" fill="#fff"></rect><path fill="#05070c"></path></svg>');function WR(n,e){yt(e,!0);let t=vt(e,"size",3,320);const i=oe(()=>{const o=eo(0,"M");o.addData(e.text),o.make();const l=o.getModuleCount();let u="";for(let f=0;f<l;f++)for(let d=0;d<l;d++)o.isDark(f,d)&&(u+=`M${d} ${f}h1v1h-1z`);return{n:l,path:u}});var r=VR(),s=G(r),a=L(s);_e(()=>{xt(r,"viewBox",`-4 -4 ${c(i).n+8} ${c(i).n+8}`),_t(r,`width:calc(${t()??""} * var(--u));height:calc(${t()??""} * var(--u))`),xt(s,"width",c(i).n+8),xt(s,"height",c(i).n+8),xt(a,"d",c(i).path)}),z(n,r),Mt()}const XR="modulepreload",qR=function(n,e){return new URL(n,e).href},jp={},YR=function(e,t,i){let r=Promise.resolve();if(t&&t.length>0){let a=function(f){return Promise.all(f.map(d=>Promise.resolve(d).then(h=>({status:"fulfilled",value:h}),h=>({status:"rejected",reason:h}))))};const o=document.getElementsByTagName("link"),l=document.querySelector("meta[property=csp-nonce]"),u=l?.nonce||l?.getAttribute("nonce");r=a(t.map(f=>{if(f=qR(f,i),f in jp)return;jp[f]=!0;const d=f.endsWith(".css"),h=d?'[rel="stylesheet"]':"";if(!!i)for(let x=o.length-1;x>=0;x--){const m=o[x];if(m.href===f&&(!d||m.rel==="stylesheet"))return}else if(document.querySelector(`link[href="${f}"]${h}`))return;const g=document.createElement("link");if(g.rel=d?"stylesheet":XR,d||(g.as="script"),g.crossOrigin="",g.href=f,u&&g.setAttribute("nonce",u),document.head.appendChild(g),d)return new Promise((x,m)=>{g.addEventListener("load",x),g.addEventListener("error",()=>m(new Error(`Unable to preload CSS for ${f}`)))})}))}function s(a){const o=new Event("vite:preloadError",{cancelable:!0});if(o.payload=a,window.dispatchEvent(o),!o.defaultPrevented)throw a}return r.then(a=>{for(const o of a||[])o.status==="rejected"&&s(o.reason);return e().catch(s)})},JR=1500,ZR=12*1024*1024;function KR(n,e,t){const i=document.createElement("canvas");i.width=Math.max(1,Math.round(e.w*t)),i.height=Math.max(1,Math.round(e.h*t));const r=i.getContext("2d",{willReadFrequently:!0});return r.fillStyle="#fff",r.fillRect(0,0,i.width,i.height),r.drawImage(n,e.x,e.y,e.w,e.h,0,0,i.width,i.height),r.getImageData(0,0,i.width,i.height)}function QR(n,e){const t=n/2,i=e/3,r=[{x:0,y:0,w:n,h:e}];for(const s of[2,1,0])for(const a of[1,0])r.push({x:Math.max(0,a*t-t*.15),y:Math.max(0,s*i-i*.15),w:t*1.15,h:i*1.15});return r}async function $R(n){if(!n||!n.type.startsWith("image/")||n.size>ZR)return null;const[{default:e},t]=await Promise.all([YR(()=>import("./jsQR-BnGm8Ll0.js").then(i=>i.j),[],import.meta.url),createImageBitmap(n)]);try{for(const i of QR(t.width,t.height)){const{data:r,width:s,height:a}=KR(t,i,Math.min(2.5,JR/Math.max(i.w,i.h))),o=e(r,s,a,{inversionAttempts:"dontInvert"});if(o?.data)return o.data;await new Promise(l=>setTimeout(l))}}finally{t.close()}return null}function em(n){for(const e of n?.items??[])if(e.kind==="file"&&e.type.startsWith("image/"))return e.getAsFile();return[...n?.files??[]].find(e=>e.type.startsWith("image/"))??null}function jR(n,e){return n=String(n??"").trim(),n?e?3:/^https?:\/\//i.test(n)?2:1:0}var eC=ce('<img alt="" class="svelte-145nn22"/>'),tC=ce('<span class="sign svelte-145nn22"><!></span>'),tm=ce("<span> </span>"),nC=ce('<button type="button" class="number svelte-145nn22"><b class="svelte-145nn22"> </b><small class="svelte-145nn22"> </small></button>'),iC=ce("<!> <!> <!>",1),rC=ce('<span class="svelte-145nn22"> </span>'),nm=ce("<li> </li><li> </li>",1),sC=ce('<button type="button"><!> <b class="svelte-145nn22"> </b> <small class="svelte-145nn22"> </small></button> <input type="file" accept="image/*" hidden=""/>',1),aC=ce('<div class="order svelte-145nn22"><div class="pay svelte-145nn22"><!> <div class="to svelte-145nn22"><strong class="svelte-145nn22"> </strong> <!></div></div> <div class="side svelte-145nn22"><header class="svelte-145nn22"><h2 class="svelte-145nn22"> </h2> <!></header> <ol class="svelte-145nn22"><!></ol> <!> <form class="svelte-145nn22"><input type="text" autocomplete="off" spellcheck="false" maxlength="500" class="svelte-145nn22"/> <button type="submit" class="r-go svelte-145nn22"> </button></form> <footer class="svelte-145nn22"><span><!> </span> <button type="button" class="svelte-145nn22"> </button></footer></div></div>');function oC(n,e){yt(e,!0);const t=oe(()=>He.order),i=oe(()=>He.store.channels.find(O=>O.index===c(t).channel)??{}),r=oe(()=>He.store.packages.find(O=>O.index===c(t).package)),s=oe(()=>c(i).kind==="voucher"),a=oe(()=>c(t).seconds-Math.max(0,Z.clock-He.ordered));let o=tt(""),l=tt(!1),u=tt(!1),f=tt(!1),d=tt(void 0);async function h(O){if(!O||c(l)||He.asking||c(s))return;Fe(l,!0);let q=null;try{q=await $R(O)}catch(ie){console.error(ie)}if(Fe(l,!1),!q)return Kd(ft("no_code"),"error");tc("proof",{kind:1,text:q})}function p(){const O=jR(c(o),c(s));O&&tc("proof",{kind:O,text:c(o).trim()})}function g(O){const q=em(O.clipboardData);q&&(O.preventDefault(),h(q))}function x(){Fe(f,rR(c(i).account.replace(/[\s-]/g,"")),!0),setTimeout(()=>Fe(f,!1),1600)}var m=aC();tn("paste",qi,g);var _=G(m),M=G(_);{var T=O=>{WR(O,{get text(){return c(t).code},size:388})},S=O=>{var q=eC();_e(()=>xt(q,"src",c(i).image)),z(O,q)},R=O=>{var q=tC(),ie=G(q);{let Se=oe(()=>c(s)?"gift":c(i).kind==="wallet"?"wallet":"bank");Ln(ie,{get name(){return c(Se)},size:150})}z(O,q)};ke(M,O=>{c(t).code?O(T):c(i).image?O(S,1):O(R,-1)})}var E=L(M,2),v=G(E),y=Te(v,!0),C=L(v,2);{var w=O=>{var q=iC(),ie=ht(q);{var Se=le=>{var ue=tm(),F=Te(ue,!0);_e(()=>me(F,c(i).bank)),z(le,ue)};ke(ie,le=>{c(i).bank&&le(Se)})}var ye=L(ie,2);{var H=le=>{var ue=nC(),F=G(ue),Ne=Te(F,!0),Pe=L(F),Ie=Te(Pe,!0);_e(be=>{me(Ne,c(i).account),me(Ie,be)},[()=>c(f)?ft("copied"):ft("copy")]),Ct("click",ue,x),z(le,ue)};ke(ye,le=>{c(i).account&&!c(t).code&&le(H)})}var X=L(ye,2);{var ge=le=>{var ue=tm(),F=Te(ue,!0);_e(()=>me(F,c(i).holder)),z(le,ue)};ke(X,le=>{c(i).holder&&le(ge)})}z(O,q)};ke(C,O=>{c(s)||O(w)})}var A=L(_,2),U=G(A),P=G(U),N=Te(P,!0),k=L(P,2);{var W=O=>{var q=rC(),ie=Te(q,!0);_e(Se=>me(ie,Se),[()=>Ut(ft("brings"),ri(c(t).points))]),z(O,q)};ke(k,O=>{c(t).points>0&&O(W)})}var B=L(U,2),ne=G(B);{var K=O=>{var q=nm(),ie=ht(q),Se=Te(ie,!0),ye=L(ie),H=Te(ye,!0);_e((X,ge)=>{me(Se,X),me(H,ge)},[()=>Ut(ft("gift_1"),Ur(c(t).amount)),()=>ft("gift_2")]),z(O,q)},j=O=>{var q=nm(),ie=ht(q),Se=Te(ie,!0),ye=L(ie),H=Te(ye,!0);_e((X,ge)=>{me(Se,X),me(H,ge)},[()=>c(t).code?ft("step_scan"):ft("step_send"),()=>ft("step_slip")]),z(O,q)};ke(ne,O=>{c(s)?O(K):O(j,-1)})}var de=L(B,2);{var xe=O=>{var q=sC(),ie=ht(q);let Se;var ye=G(ie);Ln(ye,{name:"qr",size:38});var H=L(ye,2),X=Te(H,!0),ge=L(H,2),le=Te(ge,!0),ue=L(ie,2);Kt(ue,F=>Fe(d,F),()=>c(d)),_e((F,Ne)=>{Se=Ke(ie,1,"drop svelte-145nn22",null,Se,{over:c(u)}),ie.disabled=c(l)||He.asking,me(X,F),me(le,Ne)},[()=>c(l)?ft("reading"):He.asking?ft("checking"):ft("drop"),()=>ft("drop_hint")]),Ct("click",ie,()=>c(d).click()),tn("dragover",ie,F=>(F.preventDefault(),Fe(u,!0))),tn("dragleave",ie,()=>Fe(u,!1)),tn("drop",ie,F=>(F.preventDefault(),Fe(u,!1),h(em(F.dataTransfer)))),Ct("change",ue,()=>(h(c(d).files[0]),c(d).value="")),z(O,q)};ke(de,O=>{c(s)||O(xe)})}var pe=L(de,2),ee=G(pe),ve=L(ee,2),Me=Te(ve,!0),re=L(pe,2),V=G(re);let se;var Q=G(V);Ln(Q,{name:"clock",size:18});var ae=L(Q,1,!0),Y=L(V,2),te=Te(Y,!0);_e((O,q,ie,Se,ye,H,X,ge)=>{me(y,O),me(N,q),xt(ee,"placeholder",ie),xt(ee,"aria-label",Se),ve.disabled=ye,me(Me,H),se=Ke(V,1,"svelte-145nn22",null,se,{late:c(a)<=0}),me(ae,X),Y.disabled=He.asking||c(l),me(te,ge)},[()=>Ur(c(t).amount),()=>c(r)?.label??ft("own"),()=>c(s)?ft("gift_field"):ft("slip_field"),()=>c(s)?ft("gift_field"):ft("slip_field"),()=>He.asking||c(l)||!c(o).trim(),()=>He.asking?ft("checking"):ft("hand_in"),()=>c(a)>0?Ut(ft("time"),Wr(c(a),Z.locale)):ft("time_over"),()=>ft("cancel")]),tn("submit",pe,O=>(O.preventDefault(),p())),lv(ee,()=>c(o),O=>Fe(o,O)),Ct("click",Y,()=>tc("cancel")),z(n,m),Mt()}an(["click","change"]);var Hl=l1(()=>He),lC=ce('<div class="paid svelte-1pees8c" role="status"><!> <h2 class="svelte-1pees8c"> </h2> <p class="svelte-1pees8c"> </p> <button type="button" class="r-go svelte-1pees8c"> </button></div>');function cC(n,e){yt(e,!1),_d();var t=lC(),i=G(t);Jd(i,{level:5,size:420});var r=L(i,2),s=Te(r,!0),a=L(r,2),o=Te(a,!0),l=L(a,2),u=Te(l,!0);_e((f,d,h)=>{me(s,f),me(o,d),me(u,h)},[()=>Hl().paid.points>0?`+${ri(Hl().paid.points)}`:ft("paid"),()=>ft("paid_hint"),()=>ft("back")]),Ct("click",l,()=>(Hl(Hl().paid=null),Vs("front"))),z(n,t),Mt()}an(["click"]);var uC=ce('<p class="svelte-u3nur6"> </p>'),fC=ce('<div class="shelf scroll svelte-u3nur6"><div></div></div>');function dC(n,e){yt(e,!0);const t=oe(()=>e.section.sets.map(Ec).filter(Boolean));var i=fC(),r=G(i);let s;st(r,21,()=>c(t),a=>a.index,(a,o)=>{{let l=oe(()=>c(t).length<3?290:c(t).length<5?210:160);ed(a,{get set(){return c(o)},get size(){return c(l)}})}},a=>{var o=uC(),l=Te(o,!0);_e(u=>me(l,u),[()=>ft("empty")]),z(a,o)}),jt(i,a=>mi?.(a)),_e(a=>{s=Ke(r,1,"grid svelte-u3nur6",null,s,{few:c(t).length<5}),_t(r,`--n:${a??""}`)},[()=>Math.max(2,c(t).length)]),z(n,i),Mt()}var hC=ce('<button type="button" class="svelte-7m3iw8"> </button>'),pC=ce('<div><label for="own" class="svelte-7m3iw8"><b class="svelte-7m3iw8"> </b><small class="svelte-7m3iw8"> </small></label> <span class="field svelte-7m3iw8"><i class="svelte-7m3iw8"> </i><input id="own" inputmode="decimal" autocomplete="off" maxlength="9" class="svelte-7m3iw8"/></span> <span class="quick svelte-7m3iw8"></span></div>'),im=ce('<small class="svelte-7m3iw8"> </small>'),mC=ce('<li class="svelte-7m3iw8"><!><b class="svelte-7m3iw8"> </b><!></li>'),vC=ce('<li class="svelte-7m3iw8"><!><b class="svelte-7m3iw8"> </b><small class="svelte-7m3iw8"> </small></li>'),ku=ce('<p class="svelte-7m3iw8"> </p>'),gC=ce('<ul class="svelte-7m3iw8"><!> <!></ul> <!>',1),_C=ce('<em class="svelte-7m3iw8"> </em>'),xC=ce('<button type="button" role="radio"><!> <span class="svelte-7m3iw8"><b class="svelte-7m3iw8"> </b><!></span> <!></button>'),yC=ce('<p class="warn svelte-7m3iw8"> </p>'),MC=ce('<div class="topup svelte-7m3iw8"><div class="left scroll svelte-7m3iw8"><div class="grid svelte-7m3iw8"></div> <!></div> <aside class="svelte-7m3iw8"><div class="scroll in svelte-7m3iw8"><h3 class="svelte-7m3iw8"> </h3> <!> <h3 class="svelte-7m3iw8"> </h3> <div class="ways svelte-7m3iw8" role="radiogroup"></div></div> <!> <button type="button" class="pay r-go svelte-7m3iw8"> </button></aside></div>');function SC(n,e){yt(e,!0);const t={promptpay:"qr",bank:"bank",wallet:"wallet",voucher:"gift",link:"globe"},i=oe(jf),r=oe(()=>q0(c(i))),s=oe(tR),a=oe(()=>He.store.topup?.own),o=oe(()=>He.store.topup?.custom),l=oe(()=>He.pack?c(i).find(j=>j.index===He.pack&&j.left!==0):null),u=oe(()=>He.pack===0?nR():null),f=oe(()=>c(s).find(j=>j.index===He.channel)??c(s)[0]??null),d=oe(()=>c(f)?.bonus??0),h=oe(()=>c(l)?c(l).price:c(u)),p=oe(()=>c(l)?c(l).points:c(u)?Math.floor(c(u)*He.store.topup.rate/100):0),g=oe(()=>c(p)>0?(c(l)?c(l).bonus:Math.floor(c(p)*He.numbers.bonus/100))+Math.floor(c(p)*c(d)/100):0),x=oe(()=>!c(f)||!c(h)||c(f).kind==="link"||(c(f).least==null||c(h)>=c(f).least)&&(c(f).most==null||c(h)<=c(f).most));function m(){if(c(f).kind==="link")return iR(c(f).url),Kd(ft("link_open"));tc("buy",{package:c(l)?.index??0,amount:c(l)?null:c(u),channel:c(f).index})}var _=MC(),M=G(_),T=G(M);st(T,21,()=>c(i),j=>j.index,(j,de)=>{{let xe=oe(()=>c(r)(c(de))),pe=oe(()=>He.pack===c(de).index);Y0(j,{get pack(){return c(de)},get level(){return c(xe)},art:150,get on(){return c(pe)},onpick:ee=>He.pack=ee.index})}});var S=L(T,2);{var R=j=>{var de=pC();let xe;var pe=G(de),ee=G(pe),ve=Te(ee,!0),Me=L(ee),re=Te(Me,!0),V=L(pe,2),se=G(V),Q=Te(se,!0),ae=L(se),Y=L(V,2);st(Y,20,()=>c(a).quick??[],te=>te,(te,O)=>{var q=hC(),ie=Te(q,!0);_e(Se=>me(ie,Se),[()=>Ur(O)]),Ct("click",q,()=>(He.pack=0,He.own=String(O/100))),z(te,q)}),_e((te,O)=>{xe=Ke(de,1,"own svelte-7m3iw8",null,xe,{on:He.pack===0}),me(ve,te),me(re,O),me(Q,He.store.topup.symbol)},[()=>ft("own"),()=>Ut(ft("own_range"),Ur(c(a).least),Ur(c(a).most))]),tn("focus",ae,()=>He.pack=0),lv(ae,()=>He.own,te=>He.own=te),z(j,de)};ke(S,j=>{c(a)&&j(R)})}jt(M,j=>mi?.(j));var E=L(M,2),v=G(E),y=G(v),C=Te(y,!0),w=L(y,2);{var A=j=>{var de=gC(),xe=ht(de),pe=G(xe);{var ee=V=>{var se=mC(),Q=G(se);{let q=oe(()=>({kind:"custom",name:c(o),label:""}));Vt(Q,{get prize(){return c(q)},size:38,tone:"var(--accent)"})}var ae=L(Q),Y=Te(ae,!0),te=L(ae);{var O=q=>{var ie=im(),Se=Te(ie,!0);_e(ye=>me(Se,ye),[()=>Ut(ft("with_bonus"),ri(c(g)))]),z(q,ie)};ke(te,q=>{c(g)>0&&q(O)})}_e(q=>me(Y,q),[()=>ri(c(p)+c(g))]),z(V,se)};ke(pe,V=>{c(p)>0&&V(ee)})}var ve=L(pe,2);st(ve,17,()=>c(l)?.gives??[],V=>V.id,(V,se)=>{var Q=vC(),ae=G(Q);Vt(ae,{get prize(){return c(se)},size:38,tone:"var(--accent)"});var Y=L(ae),te=Te(Y,!0),O=L(Y),q=Te(O,!0);_e(ie=>{me(te,c(se).label),me(q,ie)},[()=>Xr(c(se))]),z(V,Q)});var Me=L(xe,2);{var re=V=>{var se=ku(),Q=Te(se,!0);_e(()=>me(Q,c(l).description)),z(V,se)};ke(Me,V=>{c(l)?.description&&V(re)})}z(j,de)},U=j=>{var de=ku(),xe=Te(de,!0);_e(pe=>me(xe,pe),[()=>ft("choose_first")]),z(j,de)};ke(w,j=>{c(h)?j(A):j(U,-1)})}var P=L(w,2),N=Te(P,!0),k=L(P,2);st(k,21,()=>c(s),j=>j.index,(j,de)=>{var xe=xC();let pe;var ee=G(xe);{let Y=oe(()=>c(de).icon??t[c(de).kind]);bs(ee,{get icon(){return c(Y)},size:24})}var ve=L(ee,2),Me=G(ve),re=Te(Me,!0),V=L(Me);{var se=Y=>{var te=im(),O=Te(te,!0);_e(()=>me(O,c(de).description)),z(Y,te)};ke(V,Y=>{c(de).description&&Y(se)})}var Q=L(ve,2);{var ae=Y=>{var te=_C(),O=Te(te);_e(()=>me(O,`+${c(de).bonus??""}%`)),z(Y,te)};ke(Q,Y=>{c(de).bonus&&Y(ae)})}_e(()=>{xt(xe,"aria-checked",c(f)===c(de)),pe=Ke(xe,1,"svelte-7m3iw8",null,pe,{on:c(f)===c(de)}),me(re,c(de).label)}),Ct("click",xe,()=>He.channel=c(de).index),z(j,xe)},j=>{var de=ku(),xe=Te(de,!0);_e(pe=>me(xe,pe),[()=>ft("no_way")]),z(j,de)}),jt(v,j=>mi?.(j));var W=L(v,2);{var B=j=>{var de=yC(),xe=Te(de,!0);_e(pe=>me(xe,pe),[()=>ft("way_amount")]),z(j,de)};ke(W,j=>{c(x)||j(B)})}var ne=L(W,2),K=Te(ne,!0);_e((j,de,xe,pe)=>{me(C,j),me(N,de),xt(k,"aria-label",xe),ne.disabled=!c(f)||He.asking||c(f).kind!=="link"&&!c(h)||!c(x),me(K,pe)},[()=>ft("get"),()=>ft("way"),()=>ft("way"),()=>c(f)?.kind==="link"?ft("to_web"):c(h)?Ut(ft("pay"),Ur(c(h))):ft("pay_none")]),Ct("click",ne,m),z(n,_),Mt()}an(["click"]);var bC=ce('<i class="svelte-1db60on"></i>'),wC=ce('<button type="button"><!><span> </span><!></button>'),EC=ce('<span class="svelte-1db60on"><!><b class="svelte-1db60on"><!></b><small class="svelte-1db60on"> </small></span>'),TC=ce('<div class="page svelte-1db60on"><!></div>'),AC=ce("<span> </span>"),RC=ce('<div><i class="r-shards"></i> <nav class="svelte-1db60on"><h1 class="svelte-1db60on"> </h1> <!> <div class="purse svelte-1db60on"></div></nav> <main class="svelte-1db60on"><!></main> <button type="button" class="r-pill shut svelte-1db60on"><kbd class="svelte-1db60on">ESC</kbd><!></button> <div class="say svelte-1db60on" role="status"><!></div></div>');function CC(n,e){yt(e,!0);const t=oe(()=>He.store),i=oe(()=>[{name:"front",label:ft("front"),icon:"home"},...c(t).sections,...c(t).topup?[{name:"topup",label:ft("topup"),icon:"wallet"}]:[],{name:"history",label:ft("history"),icon:"clock"}]),r=oe(()=>c(t).sections.find(S=>S.name===He.page)),s=oe(()=>He.page==="topup"?He.paid?"paid":He.order?"order":"topup":He.page);var a=RC();let o;var l=L(G(a),2),u=G(l),f=Te(u,!0),d=L(u,2);st(d,17,()=>c(i),S=>S.name,(S,R)=>{var E=wC();let v;var y=G(E);{let P=oe(()=>c(R).icon??"box");bs(y,{get icon(){return c(P)},size:24})}var C=L(y),w=Te(C,!0),A=L(C);{var U=P=>{var N=bC();z(P,N)};ke(A,P=>{c(R).name==="topup"&&He.order&&P(U)})}_e(()=>{xt(E,"aria-current",He.page===c(R).name?"page":void 0),v=Ke(E,1,"svelte-1db60on",null,v,{on:He.page===c(R).name}),me(w,c(R).label)}),Ct("click",E,()=>Vs(c(R).name)),z(S,E)});var h=L(d,2);st(h,20,()=>c(t).purse,S=>S,(S,R)=>{var E=EC(),v=G(E);{let U=oe(()=>({kind:"custom",name:R,label:""}));Vt(v,{get prize(){return c(U)},size:30,tone:"var(--accent)"})}var y=L(v),C=G(y);{let U=oe(()=>He.numbers.customs[R]??0);bv(C,{get value(){return c(U)}})}var w=L(y),A=Te(w,!0);_e(()=>me(A,Z.customs[R]?.label??R)),z(S,E)});var p=L(l,2),g=G(p);Ys(g,()=>c(s),S=>{var R=TC(),E=G(R);{var v=P=>{RR(P,{})},y=P=>{dC(P,{get section(){return c(r)}})},C=P=>{cC(P,{})},w=P=>{oC(P,{})},A=P=>{SC(P,{})},U=P=>{DR(P,{})};ke(E,P=>{c(s)==="front"?P(v):c(r)?P(y,1):c(s)==="paid"?P(C,2):c(s)==="order"?P(w,3):c(s)==="topup"?P(A,4):P(U,-1)})}oi(1,R,()=>ki),z(S,R)});var x=L(p,2),m=L(G(x));Ln(m,{name:"x",size:15});var _=L(x,2),M=G(_);{var T=S=>{var R=Ht(),E=ht(R);Ys(E,()=>He.message.serial,v=>{var y=AC(),C=Te(y,!0);_e(()=>{Ke(y,1,sv(He.message.kind),"svelte-1db60on"),me(C,He.message.text)}),oi(1,y,()=>ki),z(v,y)}),z(S,R)};ke(M,S=>{He.message&&S(T)})}_e(S=>{o=Ke(a,1,"store svelte-1db60on",null,o,{"is-open":He.visible,behind:Z.shown&&!Z.closing}),a.inert=Z.shown&&!Z.closing,me(f,c(t).label),xt(x,"aria-label",S)},[()=>ot("close")]),Ct("click",x,()=>$f()),z(n,a),Mt()}an(["click"]);var PC=ce("<div><!></div>"),LC=ce('<button type="button"> </button>'),NC=ce('<div class="devbar"><button type="button">store</button> <!> <button type="button">text</button></div>'),IC=ce("<!> <!> <!>",1);function DC(n,e){yt(e,!0);const t={reel:$A,slot:b3,capsule:WT,wheel:G3,cards:nA,scratch:i3,sticks:I3,board:Ny,box:Hy,choose:hA,lootbox:CA,gate:bA,coin:gA,panel:Wp,shop:g3,market:FA},i=["shop","market"],r=["lootbox","gate","coin","capsule"];let s=tt(void 0),a=tt(void 0),o=tt(0),l=null,u=0,f=0,d=null,h=null;const p=oe(()=>Z.set),g=oe(()=>(!r.includes(c(p)?.style)||H3())&&t[c(p)?.style]||Wp),x=re=>Gn("sound",{name:re});Mn(()=>{if(!Z.shown&&!He.shown)return;Fo();const re=setInterval(Fo,1e3);return()=>clearInterval(re)}),Mn(()=>{Z.set,Z.picks.join(),Z.set&&Un(Hx)});async function m(){clearTimeout(f),Z.closing=!1,Z.shown=!0,await Qi(),c(a)?.offsetWidth,Z.visible=!0}function _(re=!0,V=""){!Z.shown||Z.closing||(re&&Gn("close",{why:V}),u+=1,l?.skip(),clearTimeout(f),Z.closing=!0,Z.visible=!1,f=setTimeout(()=>{Z.closing=!1,Z.shown=!1},150))}let M=0,T=0,S=0,R=!1;function E(){M=performance.now(),R||Ux()}Mn(()=>{const re=Number(Z.idle)||1/0,V=Number(Z.time)||1/0;if(Math.min(re,V)===1/0||!Z.visible)return;if(ln()&&!Z.holding){const Q=performance.now();return()=>S+=performance.now()-Q}M=performance.now();const se=setInterval(()=>{const Q=performance.now(),ae=Math.ceil(re-(Q-M)/1e3),Y=Math.ceil(V-(Q-T-S)/1e3),te=Math.min(ae,Y);R=Y<=Math.min(10,V/2),te<=0?_(!0,Y<=0?"time":"idle"):(R||ae<=Math.min(10,re/2))&&Dx(te)},500);return()=>clearInterval(se)});function v(re){const V=!Z.shown||Z.closing;u+=1,l?.skip(),B0(re.look),Ix(re),sn.count=1,sn.way=0,sn.own=!1,Fe(o,c(o)+1),R=!1,V&&(T=performance.now(),S=0,x("open")),m()}async function y(){if(ln())return;Z.phase="asking",Z.message=null;const re={count:sn.count,picks:[...Z.picks],way:Md()};if(!lr)return setTimeout(()=>N(vx(d,re.count,re.picks,d.rank)),80);!(await Gn("open",re))?.ok&&Z.phase==="asking"&&(Z.phase="rest")}async function C(re){const V=Gt(re.results),se=uc(V);if(h=null,!Z.shown)return Gn("seen");if(!se)return tf(re.state),Z.phase="rest",jc(ot("nothing_title")),Gn("seen");await Qi();const Q=++u;l?.skip(),l=Oy(Z.options.speed),Z.results=V,Z.phase="playing",Z.message=null;const ae=["reel","slot","capsule","wheel","scratch","sticks","coin"].includes(c(p).style),Y=V.filter(q=>c(p).prizes.some(ie=>ie.id===q.top)),te=ae&&Y.length?Y:V;for(const q of ae&&Z.options.each?te:[uc(te)]){try{await c(s)?.play({row:q,results:V,run:l,sound:x})}catch(ie){console.error(ie)}if(Q!==u)return}if(Z.holding=!1,d&&(d.state=re.state),tf(re.state),h!==null&&(Z.state.waiting=h),Z.phase="won",x(se.prize.kind==="nothing"?"nothing":$i(se.prize)?"rare":"won"),Gn("seen"),!i.includes(c(p).style)||Z.options.showOnly)return;const O=ka(V).map(qr).map(q=>[q.title,q.amount].filter(Boolean).join(" "));A(),jc(`${ot("you_got")} ${O.join(", ")}`,"success")}let w=null;Mn(()=>{!Z.visible||Z.phase!=="rest"||!qx()||w===Z.state||(w=Z.state,Gn("again"))});function A(){if(Z.options.showOnly)return _();Z.phase="rest",Z.results=[],Z.picks=[],Z.message=null,c(s)?.reset?.()}function U(re){ln()||(Z.state.lock=re,Gn("lock",{id:re}))}function P(re){ln()||(lr?Gn("tab",{index:re}):B(re===2?"crown":"capsule"))}Object.assign(cr,{buy:y,skip:()=>l?.skip(),release:()=>l?.release(),done:A,take:()=>Gn("take"),lock:U,tab:P,close:()=>_()});function N(re){switch(re.action){case"store":return Yp(re);case"leave":return $f(!1);case"stocked":return V0(re.numbers),void(He.held=re.held??{});case"order":return He.asking=!1,W0(re.order);case"paid":return He.paid={points:re.points},He.page="topup",He.pack=null,x("rare");case"history":return void(He.history[re.kind]=re.rows);case"open":return v(re);case"close":return _(!1);case"drawn":return C(re);case"held":return void(Z.held=re.held);case"waiting":return void(Z.state.waiting=h=re.count);case"refused":return He.asking=!1,void(Z.phase==="asking"&&(Z.phase="rest"));case"text":return Z.shown&&!Z.closing?jc(re.text,re.kind):Kd(re.text,re.kind)}}Mn(()=>dx(N));function k(re){re.key==="Escape"&&(Z.shown&&!Z.closing?_():$f())}const W=new URLSearchParams(location.search);function B(re){d=mx(re,Number(W.get("many"))||0),d.rank=Number(W.get("rank"))||0,W.get("speed")&&(d.options.speed=Number(W.get("speed"))),W.has("pics")&&(d.images=d.vehicles=W.get("pics")),W.has("hide")&&(d.set.hidePrizes=!0),W.has("only")&&(d.options.showOnly=!0),W.has("each")&&(d.options.each=!0),v(d)}function ne(){const re=gx(Number(W.get("order")));W.has("pics")&&(re.images=re.vehicles=W.get("pics")),Yp(re),W.get("page")&&(He.page=W.get("page")),W.has("pack")&&(He.pack=Number(W.get("pack"))),W.has("paid")&&N({action:"paid",points:264});for(const V of[1,2])N(_x(V))}!lr&&W.has("store")?(ne(),window.addEventListener("mock",re=>B(re.detail))):lr||(B(W.get("set")||"reel"),W.has("play")&&setTimeout(()=>{sn.count=Math.max(1,Number(W.get("play"))),c(p).kind==="pick"&&(Z.picks=[3]),y()},500));var K=IC();tn("keydown",qi,k),tn("keydown",qi,E,!0),tn("pointermove",qi,E),tn("pointerdown",qi,E),tn("wheel",qi,E);var j=ht(K);{var de=re=>{CC(re,{})};ke(j,re=>{He.shown&&re(de)})}var xe=L(j,2);{var pe=re=>{var V=Ht(),se=ht(V);Ys(se,()=>c(o),Q=>{var ae=PC();let Y;var te=G(ae);j_(te,()=>c(g),(O,q)=>{Kt(q(O,{get set(){return c(p)}}),ie=>Fe(s,ie,!0),()=>c(s))}),Kt(ae,O=>Fe(a,O),()=>c(a)),_e(()=>Y=Ke(ae,1,`world w-${c(p).style??""} ${c(p).theme?`theme-${c(p).theme}`:""}`,null,Y,{"is-open":Z.visible,"is-closing":Z.closing})),oi(1,ae,()=>ki),z(Q,ae)}),z(re,V)};ke(xe,re=>{Z.shown&&c(p)&&re(pe)})}var ee=L(xe,2);{var ve=re=>{var V=NC(),se=G(V),Q=L(se,2);st(Q,16,()=>px,Y=>Y,(Y,te)=>{var O=LC(),q=Te(O,!0);_e(()=>me(q,te)),Ct("click",O,()=>B(te)),z(Y,O)});var ae=L(Q,2);Ct("click",se,ne),Ct("click",ae,()=>N({action:"text",text:"You need $200 more in Cash",kind:"error"})),z(re,V)},Me=oe(()=>!lr&&!W.has("bare"));ke(ee,re=>{c(Me)&&re(ve)})}z(n,K),Mt()}an(["click"]);G_(DC,{target:document.getElementById("app")});
