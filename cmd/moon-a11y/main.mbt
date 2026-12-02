///|
extern "js" fn arguments() -> FixedArray[String] =
  #|() => process.argv.slice(2)

///|
extern "js" fn read_file(path : String) -> String? =
  #|(path) => { try { const fs = require('node:fs'); const fd = fs.openSync(path, 'r'); try { const stat = fs.fstatSync(fd); if (!stat.isFile() || stat.size > 524288) return undefined; const bytes = Buffer.alloc(524289); const n = fs.readSync(fd, bytes, 0, bytes.length, 0); if (n > 524288) return undefined; return new TextDecoder('utf-8', {fatal:true}).decode(bytes.subarray(0,n)); } finally { fs.closeSync(fd); } } catch (_) { return undefined; } }

///|
extern "js" fn write_file(path : String, text : String) -> Bool =
  #|(path, text) => { try { require('node:fs').writeFileSync(path, text, {encoding:'utf8', flag:'wx'}); return true; } catch (_) { return false; } }

///|
extern "js" fn exit(code : Int32) -> Unit =
  #|(code) => { process.exitCode = code; }

///|
fn main {
  exit(
    @cli.execute(
      arguments().iter().collect(),
      read=read_file,
      write=write_file,
      emit=println,
    ),
  )
}
