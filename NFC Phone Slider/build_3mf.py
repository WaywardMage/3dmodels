"""Build nfc_slider_print.3mf: every part as its own object, laid out on the plate.

Positions come from the print_layout() module in nfc_slider_stand.scad (its
PLACE echo lines), so the 3MF matches `part="print"`. Each part stays a
separate object, so you can delete or skip any of them in the slicer and
reprint only what you need.

    python build_3mf.py              # re-render the part STLs, then build
    python build_3mf.py --no-render  # reuse cradle/slider/cap/stand.stl

Extra -D overrides are passed through to OpenSCAD, for example:
    python build_3mf.py -D nfc_from_top=48 -D bed_x=220 -D bed_y=220
    python build_3mf.py -D 'band_anchor="hook"' -o nfc_slider_print_hooks.3mf
-o sets the output file name (default nfc_slider_print.3mf). With -o, the part
STLs are rendered to a temporary folder so the default STLs aren't replaced.
Stdlib only. Set OPENSCAD to point at the binary if it isn't found.
"""
import math
import os
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "nfc_slider_stand.scad")
OUT = os.path.join(HERE, "nfc_slider_print.3mf")
PARTS = ["cradle", "stand", "slider", "cap"]


def find_openscad():
    for c in [os.environ.get("OPENSCAD"), shutil.which("openscad"),
              r"C:\Program Files\OpenSCAD\openscad.com",
              r"C:\Program Files\OpenSCAD\openscad.exe",
              "/Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD"]:
        if c and os.path.exists(c):
            return c
    sys.exit("OpenSCAD not found; set the OPENSCAD environment variable")


def run_scad(exe, defines, part, out):
    cmd = [exe, "-D", f'part="{part}"', *defines, "-o", out, SCAD]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0 or "ERROR" in r.stderr:
        sys.exit(f"OpenSCAD failed for {part}:\n{r.stderr}")
    return r.stderr


def read_stl(path):
    """Return (vertices, triangles) with shared vertices merged."""
    data = open(path, "rb").read()
    if data[:5] == b"solid" and b"facet" in data[:400]:
        nums = re.findall(rb"vertex\s+(\S+)\s+(\S+)\s+(\S+)", data)
        pts = [tuple(float(v) for v in n) for n in nums]
    else:
        import struct
        n = struct.unpack("<I", data[80:84])[0]
        pts = []
        for i in range(n):
            o = 84 + i * 50 + 12
            for k in range(3):
                pts.append(struct.unpack("<3f", data[o + 12 * k:o + 12 * k + 12]))
    index, verts, tris = {}, [], []
    for i in range(0, len(pts), 3):
        tri = []
        for p in pts[i:i + 3]:
            key = tuple(round(c, 5) for c in p)
            if key not in index:
                index[key] = len(verts)
                verts.append(key)
            tri.append(index[key])
        if len(set(tri)) == 3:
            tris.append(tri)
    return verts, tris


def mesh_xml(verts, tris):
    v = "\n".join(f'<vertex x="{x:g}" y="{y:g}" z="{z:g}"/>' for x, y, z in verts)
    t = "\n".join(f'<triangle v1="{a}" v2="{b}" v3="{c}"/>' for a, b, c in tris)
    return f"<mesh><vertices>\n{v}\n</vertices><triangles>\n{t}\n</triangles></mesh>"


def transform(x, y, rot):
    c, s = math.cos(math.radians(rot)), math.sin(math.radians(rot))
    # 3MF uses row vectors: p' = p * M, so the rotation block is transposed
    m = [c, s, 0, -s, c, 0, 0, 0, 1, x, y, 0]
    return " ".join(f"{round(v, 6):g}" for v in m)


def main():
    args = sys.argv[1:]
    render = "--no-render" not in args
    defines, out = [], OUT
    for i, a in enumerate(args):
        if a == "-D":
            defines += ["-D", args[i + 1]]
        elif a == "-o":
            out = os.path.join(HERE, args[i + 1])
    exe = find_openscad()

    with tempfile.TemporaryDirectory() as tmp:
        echo_file = os.path.join(tmp, "layout.echo")   # echo export writes ECHO lines here
        log = run_scad(exe, defines, "print", echo_file)
        log += open(echo_file, encoding="utf-8").read()
    places = [(m[0], float(m[1]), float(m[2]), float(m[3]))
              for m in re.findall(r'PLACE (\w+) (\S+) (\S+) (\S+)"', log)]
    if not places:
        sys.exit("No PLACE lines in the OpenSCAD output:\n" + log)
    print(next(l for l in log.splitlines() if "PRINT LAYOUT" in l))

    variant = out != OUT
    if variant and not render:
        sys.exit("--no-render only works for the default output (it reuses the default STLs)")
    meshes = {}
    stl_dir = tempfile.mkdtemp() if variant else HERE
    for part in PARTS:
        stl = os.path.join(stl_dir, f"{part}.stl")
        if render:
            print(f"rendering {part}.stl ...")
            run_scad(exe, defines, part, stl)
        meshes[part] = read_stl(stl)
    if variant:
        shutil.rmtree(stl_dir, ignore_errors=True)

    objects, items, count = [], [], {}
    for oid, (name, x, y, rot) in enumerate(places, start=1):
        count[name] = count.get(name, 0) + 1
        label = name if sum(p[0] == name for p in places) == 1 else f"{name} {count[name]}"
        objects.append(f'<object id="{oid}" name="{label}" type="model">'
                       f"{mesh_xml(*meshes[name])}</object>")
        items.append(f'<item objectid="{oid}" transform="{transform(x, y, rot)}" printable="1"/>')

    model = ('<?xml version="1.0" encoding="UTF-8"?>\n'
             '<model unit="millimeter" xml:lang="en-US" '
             'xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">\n'
             '<metadata name="Title">NFC slider phone stand</metadata>\n'
             "<resources>\n" + "\n".join(objects) + "\n</resources>\n"
             "<build>\n" + "\n".join(items) + "\n</build>\n</model>\n")
    content_types = ('<?xml version="1.0" encoding="UTF-8"?>\n'
                     '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
                     '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
                     '<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>'
                     "</Types>")
    rels = ('<?xml version="1.0" encoding="UTF-8"?>\n'
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '<Relationship Target="/3D/3dmodel.model" Id="rel0" '
            'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>'
            "</Relationships>")
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", content_types)
        z.writestr("_rels/.rels", rels)
        z.writestr("3D/3dmodel.model", model)
    names = ", ".join(o.split('name="')[1].split('"')[0] for o in objects)
    print(f"wrote {out} ({len(objects)} objects: {names})")


if __name__ == "__main__":
    main()
