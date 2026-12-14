var e=`<h1 style="text-align:center">CONTRATO DE ARRENDAMIENTO DE VIVIENDA</h1>
<p style="text-align:right">En {{ciudad}}, a {{fecha_firma}}</p>

<h3>REUNIDOS</h3>
<p>De una parte, <strong>{{empresa_nombre}}</strong>, con CIF {{empresa_cif}} y domicilio en {{empresa_direccion}}, representada por {{empresa_representante}} (en adelante, el ARRENDADOR).</p>
<p>De otra parte, <strong>{{inquilino_nombre}}</strong>, con documento {{inquilino_doc}}, teléfono {{inquilino_telefono}} (en adelante, el ARRENDATARIO).</p>

<h3>EXPONEN</h3>
<p>Que el ARRENDADOR es titular del derecho de arrendamiento sobre el inmueble sito en <strong>{{inmueble_direccion}}</strong> ({{inmueble_zona}}) {{habitacion_nombre}}, y ambas partes acuerdan formalizar el presente contrato con arreglo a las siguientes</p>

<h3>CLÁUSULAS</h3>
<p><strong>PRIMERA. Objeto.</strong> El ARRENDADOR cede en arrendamiento al ARRENDATARIO el inmueble descrito, que será destinado a vivienda.</p>
<p><strong>SEGUNDA. Duración.</strong> El contrato tendrá una duración de {{duracion_meses}} meses, con inicio el {{fecha_entrada}} y fin el {{fecha_fin}}.</p>
<p><strong>TERCERA. Renta.</strong> La renta mensual se fija en {{importe_mensual}} € ({{importe_letras}}), a abonar antes del día {{dia_pago}} de cada mes.</p>
<p><strong>CUARTA. Fianza.</strong> El ARRENDATARIO entrega la cantidad de {{fianza}} € ({{fianza_letras}}) en concepto de fianza.</p>
<p><strong>QUINTA. Conservación.</strong> El ARRENDATARIO se obliga a conservar el inmueble y a devolverlo en el mismo estado en que lo recibe.</p>

<p style="margin-top:48px">Y en prueba de conformidad, ambas partes firman el presente contrato por duplicado.</p>
<table style="width:100%;margin-top:48px"><tr>
<td style="width:50%;text-align:center">_______________________<br/>EL ARRENDADOR</td>
<td style="width:50%;text-align:center">_______________________<br/>EL ARRENDATARIO<br/>{{inquilino_nombre}}</td>
</tr></table>`;function t(e,t={}){let r=String(e||``);return Object.prototype.hasOwnProperty.call(t,`logo_empresa`)&&(r=r.replace(n,(e,n,r,a)=>{let s=String(t.logo_empresa??``).replace(i,`left:${Number(n)||0}px;top:${Number(r)||0}px`);return a&&(s=s.replace(/width:\d+px;max-width:none/,`width:${o(a)}px;max-width:none`)),s})),r.replace(/\{\{\s*(\w+)\s*\}\}/g,(e,n)=>Object.prototype.hasOwnProperty.call(t,n)?t[n]??``:e)}var n=/\{\{\s*logo_empresa(?::(-?\d+),(-?\d+)(?:,(\d+))?)?\s*\}\}/g;function r(e=0,t=0,n=null){let r=Math.round(Number(e)||0)||0,i=Math.round(Number(t)||0)||0;return Number(n)>0?`{{logo_empresa:${r},${i},${o(n)}}}`:r||i?`{{logo_empresa:${r},${i}}}`:`{{logo_empresa}}`}var i=`left:0px;top:0px`,a={min:40,max:400,default:160};function o(e){let t=Math.round(Number(e));return Number.isFinite(t)&&t>0?Math.min(a.max,Math.max(a.min,t)):a.default}var s=/^data:image\/(png|jpe?g|webp);base64,([A-Za-z0-9+/]+={0,2})$/i;function c(e){let t=typeof e==`string`?e.match(s):null;return t?{type:t[1].toLowerCase().replace(`jpg`,`jpeg`),base64:t[2]}:null}function l(e,t,n=0,r=0){return c(e)?`<span data-contract-company-logo="true" style="position:relative;display:inline-block;width:0;height:0;overflow:visible;vertical-align:top;line-height:0"><img src="${e}" alt="Logo de la empresa" style="position:absolute;left:${Number(n)||0}px;top:${Number(r)||0}px;width:${o(t)}px;max-width:none;height:auto;z-index:1"></span>`:``}export{o as a,l as i,e as n,c as o,r,t as s,n as t};