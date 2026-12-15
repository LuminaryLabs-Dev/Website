// UTF-8 store-only ZIP for small text packages. No platform-specific dependencies.
export function archive(files){
 const enc=new TextEncoder(),blocks=[],directory=[];
 let offset=0;
 function bytes(...fields){
  const out=[];
  for(let [number,length] of fields)for(let j=0;j<length;j++)out.push((number>>>(8*j))&255);
  return new Uint8Array(out);
 }
 for(const [path,value] of Object.entries(files)){
  if(!/^[\w./-]+$/.test(path)||path.startsWith('/')||path.includes('..'))throw Error('Invalid file name');
  const name=enc.encode(path),data=enc.encode(value);
  let crc=-1;
  for(const b of data){
   crc^=b;
   for(let i=0;i<8;i++)crc=(crc>>>1)^((crc&1)?0xedb88320:0);
  }
  const common=[[20,2],[2048,2],[0,2],[0,2],[33,2],[~crc,4],[data.length,4],[data.length,4],[name.length,2],[0,2]];
  const local=bytes([0x04034b50,4],...common);
  blocks.push(local,name,data);
  directory.push(bytes([0x02014b50,4],[20,2],...common,[0,2],[0,2],[0,2],[0,4],[offset,4]),name);
  offset+=local.length+name.length+data.length;
 }
 const n=directory.length/2;
 return new Blob([...blocks,...directory,bytes([0x06054b50,4],[0,4],[n,2],[n,2],[directory.reduce((s,b)=>s+b.length,0),4],[offset,4],[0,2])],{type:'application/zip'});
}
