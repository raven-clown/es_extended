import{dt as P}from"./index-B48SppiE.js";const f={light:1,contrast:1,colour:1,warm:0,fade:0},E=(e,n,t)=>Math.min(t,Math.max(n,e)),p=(e,n)=>({light:e.light*n.light,contrast:e.contrast*n.contrast,colour:e.colour*n.colour,warm:E(e.warm+n.warm,-1,1),fade:E(e.fade+n.fade,0,1)}),I=e=>Object.keys(f).every(n=>Math.abs(e[n]-f[n])<.005),S={upright:3/4,wide:16/9,square:1,screen:1080/2340};function X(e,n,t){const r=Math.min(e,n*t),a=r/t;return{x:(e-r)/2,y:(n-a)/2,w:r,h:a}}const L=({x:e,y:n,w:t,h:r})=>({x:1-n-r,y:e,w:r,h:t}),T=.12;function b(e,n,t,r,a=null){let{x:s,y:i,w:o,h:c}=e;if(!n)return{x:E(s+t,0,1-o),y:E(i+r,0,1-c),w:o,h:c};const l=s+o,u=i+c;if(n.includes("w")&&(s=E(s+t,0,l-T)),n.includes("n")&&(i=E(i+r,0,u-T)),o=n.includes("w")?l-s:n.includes("e")?E(o+t,T,1-s):o,c=n.includes("n")?u-i:n.includes("s")?E(c+r,T,1-i):c,!a)return{x:s,y:i,w:o,h:c};const h=n.includes("w")?l:1-s,m=n.includes("n")?u:1-i;return o=Math.min(n.length===1&&"ns".includes(n)?c*a:Math.max(o,c*a),h,m*a),c=o/a,{x:n.includes("w")?l-o:s,y:n.includes("n")?u-c:i,w:o,h:c}}function M(e,n,t,r){const a=Math.abs(r)*Math.PI/180,s=t.w*e,i=t.h*n,o=s*Math.cos(a)+i*Math.sin(a),c=s*Math.sin(a)+i*Math.cos(a),l=Math.min(1,e/o,n/c);return{x:E((t.x+t.w/2)*e,o*l/2,e-o*l/2),y:E((t.y+t.h/2)*n,c*l/2,n-c*l/2),w:s*l,h:i*l,angle:r}}const G=e=>e<1?e.toFixed(1).replace(/^0/,""):e.toFixed(1).replace(/\.0$/,""),q=(e,n)=>n.reduce((t,r)=>Math.abs(Math.log(r/e))<Math.abs(Math.log(t/e))?r:t,n[0]),F=(e,n,t)=>E(e*Math.exp(-n/900),t[0],t.at(-1));function N(e,n,t,r){const a=M(e,n,t,r),s=a.w/(t.w*e),i=(.5-t.x-t.w/2)*e*s,o=(.5-t.y-t.h/2)*n*s,c=r*Math.PI/180;return{x:a.x+i*Math.cos(c)+o*Math.sin(c),y:a.y-i*Math.sin(c)+o*Math.cos(c),w:e*s,h:n*s,angle:r}}const B=(e,n,t)=>t?{frame:{...e,x:1-e.x-e.w},angle:-n}:{frame:e,angle:n},v=`
attribute vec2 at;
uniform vec2 full, middle, part;
uniform float angle, mirror, quarter;
varying vec2 uv;
void main() {
  vec2 p = at * 0.5 * part * vec2(mirror, 1.0);
  p = vec2(p.x * cos(angle) - p.y * sin(angle), p.x * sin(angle) + p.y * cos(angle)) + middle - full * 0.5;
  vec2 q = p / full;
  if (quarter == 1.0) q = vec2(-q.y, q.x);
  else if (quarter == 2.0) q = -q;
  else if (quarter == 3.0) q = vec2(q.y, -q.x);
  uv = q + 0.5;
  gl_Position = vec4(at, 0.0, 1.0);
}`,g=`
precision mediump float;
varying vec2 uv;
uniform sampler2D picture;
uniform float light, contrast, colour, warm, fade;
void main() {
  if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
    gl_FragColor = vec4(0.02, 0.024, 0.035, 1.0);
    return;
  }
  vec3 c = texture2D(picture, uv).rgb * light;
  c = (c - 0.5) * contrast + 0.5;
  c = mix(vec3(dot(c, vec3(0.299, 0.587, 0.114))), c, colour);
  c += vec3(0.11, 0.02, -0.11) * warm;
  c = mix(c, c * 0.8 + 0.13, fade);
  gl_FragColor = vec4(clamp(c, 0.0, 1.0), 1.0);
}`;function y(e){const n=e.createProgram();for(const[t,r]of[[e.VERTEX_SHADER,v],[e.FRAGMENT_SHADER,g]]){const a=e.createShader(t);e.shaderSource(a,r),e.compileShader(a),e.attachShader(n,a)}return e.linkProgram(n),e.getProgramParameter(n,e.LINK_STATUS)?n:null}function D(e,n=null){const t=e.getContext("webgl",{alpha:!1,antialias:!1,depth:!1,stencil:!1,preserveDrawingBuffer:!1}),r=t&&y(t);if(!r)return null;t.useProgram(r),t.bindBuffer(t.ARRAY_BUFFER,t.createBuffer()),t.bufferData(t.ARRAY_BUFFER,new Float32Array([-1,-1,1,-1,-1,1,1,1]),t.STATIC_DRAW),t.enableVertexAttribArray(t.getAttribLocation(r,"at")),t.vertexAttribPointer(t.getAttribLocation(r,"at"),2,t.FLOAT,!1,0,0),t.bindTexture(t.TEXTURE_2D,t.createTexture());const a=n||!P&&window.phoneGame,s=()=>{t.pixelStorei(t.UNPACK_FLIP_Y_WEBGL,!0),t.texImage2D(t.TEXTURE_2D,0,t.RGBA,t.RGBA,t.UNSIGNED_BYTE,a)};a?s():t.texImage2D(t.TEXTURE_2D,0,t.RGBA,1,1,0,t.RGBA,t.UNSIGNED_BYTE,new Uint8Array([0,0,0,255])),t.texParameterf(t.TEXTURE_2D,t.TEXTURE_MIN_FILTER,a?t.LINEAR:t.NEAREST),t.texParameterf(t.TEXTURE_2D,t.TEXTURE_MAG_FILTER,a?t.LINEAR:t.NEAREST),t.texParameterf(t.TEXTURE_2D,t.TEXTURE_WRAP_S,t.CLAMP_TO_EDGE),t.texParameterf(t.TEXTURE_2D,t.TEXTURE_WRAP_T,t.CLAMP_TO_EDGE),a||(t.texParameterf(t.TEXTURE_2D,t.TEXTURE_WRAP_T,t.MIRRORED_REPEAT),t.texParameterf(t.TEXTURE_2D,t.TEXTURE_WRAP_T,t.REPEAT),t.texParameterf(t.TEXTURE_2D,t.TEXTURE_WRAP_T,t.CLAMP_TO_EDGE));const i={},o=(l,...u)=>t[`uniform${u.length}f`](i[l]||=t.getUniformLocation(r,l),...u),c=()=>a?{width:a.naturalWidth||a.width,height:a.naturalHeight||a.height}:{width:Math.round(window.innerWidth*devicePixelRatio),height:Math.round(window.innerHeight*devicePixelRatio)};return{size:c,draw({width:l,height:u,part:h,look:m=f,quarter:R=0,mirror:_=!1}){(e.width!==l||e.height!==u)&&Object.assign(e,{width:l,height:u}),a&&!n&&s();const d=c(),[A,x]=R%2?[d.height,d.width]:[d.width,d.height];t.viewport(0,0,l,u),o("full",A,x),o("middle",h.x,x-h.y),o("part",h.w,h.h),o("angle",(h.angle||0)*Math.PI/180),o("mirror",_?-1:1),o("quarter",R);for(const w of Object.keys(f))o(w,m[w]);t.drawArrays(t.TRIANGLE_STRIP,0,4)},end:()=>t.getExtension("WEBGL_lose_context")?.loseContext()}}function W(e,n,t){const r=document.createElement("canvas"),a=D(r,e);if(!a)return[];const{width:s,height:i}=a.size(),o=Math.min(s,i),c=n.map(l=>{a.draw({width:t,height:t,part:{x:s/2,y:i/2,w:o,h:o},look:l});const u=document.createElement("canvas");return Object.assign(u,{width:t,height:t}),u.getContext("2d").drawImage(r,0,0),u});return a.end(),c}function C(e){return new Promise(n=>{const t=new Image;t.crossOrigin="anonymous",t.onload=()=>n(t),t.onerror=()=>n(null),t.src=e})}export{f as P,S,M as a,X as b,p as c,F as d,D as g,I as i,C as l,B as m,q as n,b as p,W as s,L as t,N as w,G as z};
