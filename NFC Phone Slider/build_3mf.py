"""Build nfc_slider_print.3mf: every part as its own object, on three plates.

  Plate 1: cradle (with its slider), two caps, desk stand  (part="print")
  Plate 2: two OontZ Angle 3 speaker brackets + crossbars   (part="print_oontz")
  Plate 3: wall mount, its hinged front frame, two knobs    (part="print_wall")

For the speaker or wall version, print plate 1 without the desk stand, plus
plate 2 or plate 3.

Positions come from the print_layout*() modules in nfc_slider_stand.scad
(their PLACE echo lines). The file is written in Bambu Studio's project
layout (meshes in 3D/Objects, plates in Metadata/model_settings.config) so
the plates come through; other slicers read the same file as plain 3MF
objects. Each part stays a separate object, so you can skip any of them.

    python build_3mf.py              # re-render the part STLs, then build
    python build_3mf.py --no-render  # reuse cradle/slider/cap/stand.stl

Extra -D overrides are passed through to OpenSCAD, for example:
    python build_3mf.py -D nfc_from_top=48 -D bed_x=220 -D bed_y=220
-o sets the output file name (default nfc_slider_print.3mf). With -o, the part
STLs are rendered to a temporary folder so the default STLs aren't replaced.
Stdlib only. Set OPENSCAD to point at the binary if it isn't found.
"""
import math
import os
import uuid
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "nfc_slider_stand.scad")
OUT = os.path.join(HERE, "nfc_slider_print.3mf")
PARTS = ["cradle", "stand", "cap", "oontz", "oontz_bar", "wall", "wall_frame", "knob"]
LABELS = {"oontz": "oontz bracket", "oontz_bar": "oontz crossbar", "wall": "wall mount", "wall_frame": "wall front frame", "knob": "thumb knob"}
LAYOUTS = ["print", "print_oontz", "print_wall"]          # one OpenSCAD layout per plate
BAMBU_APP = "BambuStudio-02.09.02.62"
PLATE_GAP = 0.2                             # Bambu Studio spaces plates 1.2 bed widths apart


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


def plate_origin(plate, n_plates, bed_x, bed_y):
    """Where Bambu Studio puts plate N (1-based) in its shared coordinates."""
    root = math.sqrt(n_plates)
    cols = round(root) + 1 if root > round(root) else round(root)
    col, row = (plate - 1) % cols, (plate - 1) // cols
    return col * bed_x * (1 + PLATE_GAP), -row * bed_y * (1 + PLATE_GAP)


def model_header(extra=""):
    return ('<?xml version="1.0" encoding="UTF-8"?>\n'
            '<model unit="millimeter" xml:lang="en-US" '
            'xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02" '
            'xmlns:BambuStudio="http://schemas.bambulab.com/package/2021" '
            'xmlns:p="http://schemas.microsoft.com/3dmanufacturing/production/2015/06" '
            'requiredextensions="p">\n' + extra)


def write_3mf(out, places, meshes, bed_x, bed_y):
    n_plates = max(p[4] for p in places)
    files, wrappers, items, rels, cfg_objects = {}, [], [], [], []
    plates = {i: [] for i in range(1, n_plates + 1)}
    count = {}
    for k, (name, x, y, rot, plate) in enumerate(places, start=1):
        count[name] = count.get(name, 0) + 1
        base = LABELS.get(name, name)
        label = base if sum(p[0] == name for p in places) == 1 else f"{base} {count[name]}"
        mesh_id, obj_id = 2 * k - 1, 2 * k
        path = f"3D/Objects/object_{k}.model"
        files[path] = (model_header(' <metadata name="BambuStudio:3mfVersion">1</metadata>\n') +
                       f' <resources>\n  <object id="{mesh_id}" p:UUID="{uuid.uuid4()}" type="model">'
                       f"{mesh_xml(*meshes[name])}</object>\n </resources>\n <build/>\n</model>\n")
        rels.append(f' <Relationship Target="/{path}" Id="rel-{k}" '
                    'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>')
        wrappers.append(f'  <object id="{obj_id}" p:UUID="{uuid.uuid4()}" type="model">\n'
                        f'   <components><component p:path="/{path}" objectid="{mesh_id}" '
                        f'p:UUID="{uuid.uuid4()}" transform="1 0 0 0 1 0 0 0 1 0 0 0"/></components>\n'
                        "  </object>")
        px, py = plate_origin(plate, n_plates, bed_x, bed_y)
        items.append(f'  <item objectid="{obj_id}" p:UUID="{uuid.uuid4()}" '
                     f'transform="{transform(x + px, y + py, rot)}" printable="1"/>')
        cfg_objects.append(f'  <object id="{obj_id}">\n'
                           f'    <metadata key="name" value="{label}"/>\n'
                           '    <metadata key="extruder" value="1"/>\n'
                           f'    <part id="{mesh_id}" subtype="normal_part">\n'
                           f'      <metadata key="name" value="{label}"/>\n'
                           '      <metadata key="matrix" value="1 0 0 0 0 1 0 0 0 0 1 0 0 0 0 1"/>\n'
                           "    </part>\n  </object>")
        plates[plate].append((obj_id, label))

    files["3D/3dmodel.model"] = (
        model_header(f' <metadata name="Application">{BAMBU_APP}</metadata>\n'
                     ' <metadata name="BambuStudio:3mfVersion">1</metadata>\n'
                     ' <metadata name="Title">NFC slider phone stand</metadata>\n') +
        " <resources>\n" + "\n".join(wrappers) + "\n </resources>\n"
        f' <build p:UUID="{uuid.uuid4()}">\n' + "\n".join(items) + "\n </build>\n</model>\n")
    files["3D/_rels/3dmodel.model.rels"] = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\n' +
        "\n".join(rels) + "\n</Relationships>\n")
    ident = 1000
    plate_xml = []
    for i, objs in plates.items():
        inst = []
        for o, _ in objs:
            ident += 1
            inst.append("    <model_instance>\n"
                        f'      <metadata key="object_id" value="{o}"/>\n'
                        '      <metadata key="instance_id" value="0"/>\n'
                        f'      <metadata key="identify_id" value="{ident}"/>\n'
                        "    </model_instance>")
        plate_xml.append("  <plate>\n"
                         f'    <metadata key="plater_id" value="{i}"/>\n'
                         '    <metadata key="plater_name" value=""/>\n'
                         '    <metadata key="locked" value="false"/>\n' +
                         "\n".join(inst) + "\n  </plate>")
    files["Metadata/model_settings.config"] = (
        '<?xml version="1.0" encoding="UTF-8"?>\n<config>\n' +
        "\n".join(cfg_objects) + "\n" + "\n".join(plate_xml) + "\n</config>\n")
    files["[Content_Types].xml"] = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">\n'
        ' <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>\n'
        ' <Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>\n'
        ' <Default Extension="png" ContentType="image/png"/>\n</Types>\n')
    files["_rels/.rels"] = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">\n'
        ' <Relationship Target="/3D/3dmodel.model" Id="rel-1" '
        'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>\n</Relationships>\n')
    # Printer/filament settings: Bambu Studio needs them to slice the plates.
    # Replace bambu_project_settings.config with one saved from your own printer.
    settings = os.path.join(HERE, "bambu_project_settings.config")
    if os.path.exists(settings):
        files["Metadata/project_settings.config"] = open(settings, encoding="utf-8").read()
    first = ["[Content_Types].xml", "_rels/.rels", "3D/3dmodel.model",
             "3D/_rels/3dmodel.model.rels", "Metadata/model_settings.config"]
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for name in first:
            z.writestr(name, files.pop(name))
        for name, data in files.items():
            z.writestr(name, data)
    return {i: [label for _, label in objs] for i, objs in plates.items()}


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

    log = ""
    with tempfile.TemporaryDirectory() as tmp:
        for layout in LAYOUTS:
            echo_file = os.path.join(tmp, f"{layout}.echo")   # echo export writes ECHO lines here
            run_scad(exe, defines, layout, echo_file)
            log += open(echo_file, encoding="utf-8").read()
    places = [(m[0], float(m[1]), float(m[2]), float(m[3]), int(m[4]))
              for m in re.findall(r'PLACE (\w+) (\S+) (\S+) (\S+) (\d+)"', log)]
    if not places:
        sys.exit("No PLACE lines in the OpenSCAD output:\n" + log)
    for line in log.splitlines():
        if "PRINT LAYOUT" in line:
            print(line)
    bed = re.search(r'on a (\S+) x (\S+) bed', log)
    bed_x, bed_y = float(bed[1]), float(bed[2])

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

    plates = write_3mf(out, places, meshes, bed_x, bed_y)
    for i, names in plates.items():
        print(f"plate {i}: " + ", ".join(names))
    print(f"wrote {out}")


if __name__ == "__main__":
    main()
