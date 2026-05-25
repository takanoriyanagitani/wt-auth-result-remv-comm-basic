//@ts-expect-error
import { readFile } from "node:fs/promises";

(async () => {
  /** @type {string} */
  const wasm = "./rcom.wasm";

  const pbytes = readFile(wasm);
  const pwasm = pbytes.then(WebAssembly.instantiate);

  const { instance } = await pwasm;
  const { exports } = instance;
  const { rcom, memory } = exports;

  const hdr = `Authentication-Results: dummy-example.com;
    dkim=none (i am comment) i am after comment
    dkim=pass (i have nested comment (i am comment)) helo
    dkim=fail (i am comment) wrld
    dkim=policy ((()))
    dkim=neutral ()
    dkim=temperror (i am invalid comment
    dkim=permerror ()
  `;

  const buf = Buffer.from(hdr);
  const bsz = buf.length;
  const view = new Uint8Array(memory.buffer, 0, bsz);
  view.set(buf);

  const ostart = 131072;

  const optr = rcom(
    10,
    0,
    ostart,
  );

  const olen = optr < 0 ? null : optr - ostart;
  const oview = null === olen ? null : new Uint8Array(
    memory.buffer,
    ostart,
    olen,
  );

  if(null === oview) return;

  const dec = new TextDecoder();
  const decoded = dec.decode(oview);

  console.info(decoded);

})();
