// Applies MOD_GML_DIR folders to the loaded data.win. File name = code entry name plus a suffix:
//   X.gml          replace (or create) X
//   X.append.gml   append to X
//   X.prepend.gml  prepend to X
//   X.patch        find/replace blocks:  <<<\nfind\n===\nreplace\n>>>  (exact text of the decompiled entry)
using System.IO;
using System.Text.RegularExpressions;
using UndertaleModLib.Compiler;

// Discover unique parent folders from MOD_GML_DIR.
var gmlDirs = Environment.GetEnvironmentVariable("MOD_GML_DIR").Split(';', StringSplitOptions.RemoveEmptyEntries);
var seenParents = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
var parentDirs = new List<string>();
foreach (var gd in gmlDirs)
{
    var pd = Path.GetDirectoryName(gd);
    if (!string.IsNullOrEmpty(pd) && seenParents.Add(pd)) parentDirs.Add(pd);
}

// New objects first (every parent folder's objects.txt: name sprite parent depth), so the code below can reference them.
foreach (var pd in parentDirs)
{
    var objFile = Path.Combine(pd, "objects.txt");
    if (!File.Exists(objFile)) continue;
    foreach (var line in File.ReadAllLines(objFile))
    {
        var f = line.Split(' ', StringSplitOptions.RemoveEmptyEntries);
        if (f.Length < 4 || f[0].StartsWith("#") || Data.GameObjects.ByName(f[0]) != null) continue;
        var o = new UndertaleGameObject();
        o.Name = Data.Strings.MakeString(f[0]);
        o.Sprite = f[1] == "-" ? null : Data.Sprites.ByName(f[1]) ?? throw new Exception("no sprite " + f[1]);
        o.ParentId = f[2] == "-" ? null : Data.GameObjects.ByName(f[2]) ?? throw new Exception("no parent " + f[2]);
        o.Depth = int.Parse(f[3]);
        o.Visible = true;
        Data.GameObjects.Add(o);
    }
}


// shd_noir: cold noir monochrome keeping true reds (blood, red neon, tail lights). Selective-red monochrome shader.
if (Data.Shaders.ByName("shd_noir") == null)
{
    var dsh = Data.Shaders.ByName("shd_desat");
    var nsh = new UndertaleShader();
    nsh.Name = Data.Strings.MakeString("shd_noir");
    nsh.Type = dsh.Type; nsh.Version = dsh.Version;
    nsh.GLSL_ES_Vertex = dsh.GLSL_ES_Vertex; nsh.GLSL_Vertex = dsh.GLSL_Vertex; nsh.HLSL9_Vertex = dsh.HLSL9_Vertex;
    foreach (var va in dsh.VertexShaderAttributes) { var na = new UndertaleShader.VertexShaderAttribute(); na.Name = va.Name; nsh.VertexShaderAttributes.Add(na); }
    var hOld = "float3 _lum = float3(0.29899999, 0.58700001, 0.114);\nfloat _gray = dot(_col.xyz, _lum);\n(gl_Color[0] = vec4(((_gray + _col.x) * 0.5), ((_gray + _col.y) * 0.5), ((_gray + _col.z) * 0.5), (_col.w * _v_vColour.w)));";
    var hNew = "float _gray = dot(_col.xyz, float3(0.299, 0.587, 0.114));\nfloat _red = saturate((((_col.x - max(_col.y, _col.z)) / max(_col.x, 0.05)) - 0.62) * 5.0);\nfloat3 _cold = float3(_gray * 0.9, _gray * 0.97, _gray * 1.1);\nfloat3 _o = lerp(_cold, _col.xyz, _red);\n(gl_Color[0] = vec4((_o.x * _v_vColour.x), (_o.y * _v_vColour.y), (_o.z * _v_vColour.z), (_col.w * _v_vColour.w)));";
    var hs = dsh.HLSL9_Fragment.Content.Replace("\r\n", "\n");
    if (!hs.Contains(hOld)) throw new Exception("shd_noir: shd_desat's HLSL9 body not found");
    nsh.HLSL9_Fragment = Data.Strings.MakeString(hs.Replace(hOld, hNew));
    var gOld = "gl_FragColor = vec4((gray + col.r) * 0.5, (gray + col.g) * 0.5, (gray + col.b) * 0.5, col.a * v_vColour.a);";
    var gNew = "float red = clamp((((col.r - max(col.g, col.b)) / max(col.r, 0.05)) - 0.62) * 5.0, 0.0, 1.0); vec3 o = mix(vec3(gray * 0.9, gray * 0.97, gray * 1.1), col.rgb, red); gl_FragColor = vec4(o * v_vColour.rgb, col.a * v_vColour.a);";
    nsh.GLSL_ES_Fragment = Data.Strings.MakeString(dsh.GLSL_ES_Fragment.Content.Replace(gOld, gNew));
    nsh.GLSL_Fragment = Data.Strings.MakeString(dsh.GLSL_Fragment.Content.Replace(gOld, gNew));
    Data.Shaders.Add(nsh);
    Console.WriteLine("shd_noir = shader " + Data.Shaders.IndexOf(nsh));
}


// Noir Remaster (shd_relief, shd_distort): pixel shaders from <parent>/shd/<name>_f.hlsl (+ .glsl), with shd_desat's
// vertex shader & attributes (v0 colour, v1 texcoord). Selective-red monochrome shader.
foreach (var rvName in new[] { "relief", "distort", "gi_relief" })
{
    if (Data.Shaders.ByName("shd_" + rvName) != null) continue;
    string rvFile = null;
    foreach (var pd in parentDirs) { var rvCand = Path.Combine(pd, "shd", rvName + "_f.hlsl"); if (File.Exists(rvCand)) { rvFile = rvCand; break; } }
    if (rvFile == null) throw new Exception("shd_" + rvName + ": " + rvName + "_f.hlsl not found in any parent shd/ folder");
    var rvDs = Data.Shaders.ByName("shd_desat");
    var rvSh = new UndertaleShader();
    rvSh.Name = Data.Strings.MakeString("shd_" + rvName);
    rvSh.Type = rvDs.Type; rvSh.Version = rvDs.Version;
    rvSh.GLSL_ES_Vertex = rvDs.GLSL_ES_Vertex; rvSh.GLSL_Vertex = rvDs.GLSL_Vertex; rvSh.HLSL9_Vertex = rvDs.HLSL9_Vertex;
    var rvGl = File.ReadAllText(Path.ChangeExtension(rvFile, ".glsl")).Replace("\r\n", "\n");
    rvSh.GLSL_ES_Fragment = Data.Strings.MakeString(rvGl);
    rvSh.GLSL_Fragment = Data.Strings.MakeString(rvGl);
    rvSh.HLSL9_Fragment = Data.Strings.MakeString(File.ReadAllText(rvFile).Replace("\r\n", "\n"));
    foreach (var va in rvDs.VertexShaderAttributes) { var na = new UndertaleShader.VertexShaderAttribute(); na.Name = va.Name; rvSh.VertexShaderAttributes.Add(na); }
    Data.Shaders.Add(rvSh);
    Console.WriteLine("shd_" + rvName + " = shader " + Data.Shaders.IndexOf(rvSh));
}

// Import code entries from all MOD_GML_DIR folders in order
var group = new CodeImportGroup(Data);
int n = 0;
foreach (var dir in gmlDirs)
{
    if (!Directory.Exists(dir)) continue;
    foreach (var f in Directory.GetFiles(dir))
    {
        var file = Path.GetFileName(f);
        var text = File.ReadAllText(f).Replace("\r\n", "\n");
        if (file.EndsWith(".append.gml")) group.QueueAppend(file[..^11], text);
        else if (file.EndsWith(".prepend.gml")) group.QueuePrepend(file[..^12], text);
        else if (file.EndsWith(".patch"))
        {
            var blocks = Regex.Matches(text, @"<<<\n(.*?)\n===\n(.*?)\n>>>", RegexOptions.Singleline);
            if (blocks.Count == 0) throw new Exception(file + ": no <<< === >>> blocks");
            foreach (Match m in blocks) group.QueueFindReplace(file[..^6], m.Groups[1].Value, m.Groups[2].Value);
        }
        else if (file.EndsWith(".gml")) group.QueueReplace(file[..^4], text);
        else continue;
        n++;
    }
}
var result = group.Import();
if (!result.Successful) throw new Exception(result.PrintAllErrors(false));
Console.WriteLine("Imported " + n + " mod files");
