// Ask mutsu's browser build what a Raku program can reach without a
// kernel: files, standard input, processes, the clock, the environment.
//   node mutsu-probe.mjs DIR    (DIR holds mutsu.js and mutsu_bg.wasm,
//                                as wasm-pack writes them)
import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const dir = path.resolve(process.argv[2] ?? '.');
const m = await import(pathToFileURL(path.join(dir, 'mutsu.js')));
await m.default({ module_or_path: fs.readFileSync(path.join(dir, 'mutsu_bg.wasm')) });

const probes = {
  output: 'print "a"; note "to stderr"; say "b"',
  write: 'spurt "/tmp/x.txt", "hi"',
  read: 'say "/etc/hostname".IO.slurp',
  dir: 'say dir(".")',
  stdin: 'say $*IN.get // "no line"',
  prompt: 'say prompt("name? ")',
  run: 'say run("ls", :out).out.slurp.chars',
  shell: 'shell "ls"',
  sleep: 'sleep 3; say "slept"',
  env: 'say %*ENV<HOME> // "no HOME"',
  tty: 'say $*OUT.t',
  cwd: 'say $*CWD',
};
for (const [name, code] of Object.entries(probes)) {
  const t = Date.now();
  let out;
  try { out = m.evaluate(code); } catch (e) { out = 'trap: ' + e; }
  console.log(`${name.padEnd(7)} ${String(Date.now() - t).padStart(5)} ms  ${JSON.stringify(out)}`);
}
