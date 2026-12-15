import {vertexSource,meshVertex,fragmentSource} from '../runtime/render-core.js';
import {compileRecipe} from '../converter/portable.js';
export function webglBundle({item,source}){
 const mode=item.renderMode;
 return {item,vertex:mode==='mesh'?meshVertex:vertexSource,fragment:fragmentSource(source,mode),...(mode==='multipass'?{updateVertex:vertexSource,update:fragmentSource(source,mode,true)}:{})};
}
// Narrow port for the original Ion Vortex. Reject changes to the authored input.
export function ionHlsl(source){
 const lines=source.slice(0,source.indexOf('// Ion Vortex')).split('\n').filter(s=>/^(float h2|float noise2|float fb\(|vec2 uvp|vec3 tone)/.test(s));
 if(lines.length!==5||!source.includes('// Ion Vortex'))throw Error('Unexpected Ion Vortex dependencies');
 return `#define uResolution float2(1024.,1024.)
#define uTime (_Time.y * _Speed)
#define uQuality 1.0
float2 llRotate(float a,float2 p){return float2(cos(a)*p.x-sin(a)*p.y,sin(a)*p.x+cos(a)*p.y);}
`+ (lines.join('\n')+'\n'+source.slice(source.indexOf('// Ion Vortex')))
 .replace(/rot\(([^()]+)\)\*([a-z]+)/g,'llRotate($1,$2)')
 .replaceAll('vec','float').replaceAll('fract(','frac(').replaceAll('mix(','lerp(')
 .replaceAll('atan(','atan2(').replaceAll('dFdy(','ddy(').replaceAll('dFdx(','ddx(')
 .replaceAll('float3(1./2.2)','float3(1./2.2,1./2.2,1./2.2)')
 .replace(/\b(half|line|point|sample|linear|smooth|matrix|texture)\b/g,'ll_$1');
}
export function unityShader({item,source,recipe},speed=1){
 if(!Number.isFinite(speed)||speed<0||speed>4)throw Error('Invalid speed');
 const ion=item.id===1&&item.hash==='ec61ba0c3421eeb3a5505709fb81aa067e77fad03f5b6580501de253907d2472';
 if(!ion&&!recipe)throw Error('No portable program for this shader');
 const body=ion?ionHlsl(source):compileRecipe(recipe,'hlsl');
 const invoke=ion?'float4 c; mainImage(c,i.uv*uResolution); return c;':'return float4(llField(i.uv*2.0-1.0,_Time.y*_Speed),1.0);';
 return `Shader "Luminary/${String(item.uid).replace(/[^a-zA-Z0-9-]/g,'')}" {
 Properties { _Speed("Speed", Range(0,4)) = ${speed} }
 SubShader {
  Tags { "RenderPipeline"="UniversalPipeline" "RenderType"="Opaque" }
  Pass {
   Cull Off
   HLSLPROGRAM
   #pragma target 3.5
   #pragma vertex LLVert
   #pragma fragment LLFrag
   #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
   CBUFFER_START(UnityPerMaterial)
   float _Speed;
   CBUFFER_END
   struct LLInput { float4 pos:POSITION; float2 uv:TEXCOORD0; };
   struct LLOut { float4 pos:SV_POSITION; float2 uv:TEXCOORD0; };
   LLOut LLVert(LLInput v){LLOut o; o.pos=TransformObjectToHClip(v.pos.xyz);o.uv=v.uv;return o;}
   ${body}
   float4 LLFrag(LLOut i):SV_Target { ${invoke} }
   ENDHLSL
  }
 }
}`;
}
import {archive} from './archive.js';
export function unityArchive(asset,speed=1){
 const uid=asset.item.uid;
 if(!/^LL-SH-\d{5}$/.test(uid))throw Error('Invalid shader identifier');
 const key=uid.replaceAll('-',''),dir='Assets/Luminary/'+uid;
 const script=`using UnityEngine;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine.SceneManagement;
public static class Setup${key} {
 [MenuItem("Luminary/Build ${uid} Demo")]
 public static void Build(){
  string root="${dir}/";
  var shader=AssetDatabase.LoadAssetAtPath<Shader>(root+"${uid}.shader");
  if(!shader || ShaderUtil.ShaderHasError(shader))throw new System.Exception("Check URP and compiler diagnostics");
  var path=AssetDatabase.GenerateUniqueAssetPath(root+"Preview.mat");
  var material=new Material(shader);
  AssetDatabase.CreateAsset(material,path);
  var scene=EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Additive);
  var obj=GameObject.CreatePrimitive(PrimitiveType.Sphere);
  SceneManager.MoveGameObjectToScene(obj,scene);
  obj.GetComponent<Renderer>().sharedMaterial=material;
  PrefabUtility.SaveAsPrefabAsset(obj,AssetDatabase.GenerateUniqueAssetPath(root+"Preview.prefab"));
  var cam=new GameObject("Camera",typeof(Camera));
  SceneManager.MoveGameObjectToScene(cam,scene);
  cam.transform.position=new Vector3(0,0,-1.6f);
  EditorSceneManager.SaveScene(scene,AssetDatabase.GenerateUniqueAssetPath(root+"Preview.unity"));
  EditorSceneManager.CloseScene(scene,true);
  AssetDatabase.SaveAssets();
  Selection.activeObject=material;
 }
}`;
 return archive({[dir+'/'+uid+'.shader']:unityShader(asset,speed),[dir+'/Editor/Setup'+key+'.cs']:script,
 [dir+'/Parameters.json']:JSON.stringify({speed,uid,mode:'UV projection'}),
 'README.txt':'Experimental Unity URP export. Copy Assets into a URP project. After import run Luminary > Build '+uid+' Demo to generate material, prefab and scene. UV projection only. Not tested in Unity. No additional license is granted by this package.'});
}
