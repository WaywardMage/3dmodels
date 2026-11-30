# Fusion 360 starting sketches

Run `bora_ngx_offset_gauge_fusion.py` from Fusion 360's **Utilities > Add-Ins
> Scripts and Add-Ins** panel. On the **Scripts** tab, click the **+** button
and select this folder (not Fusion's Create button):

`C:\dev\3dmodels\Bora JGX Saw Guide`

Choose **bora_ngx_offset_gauge_fusion** from the resulting list and click
**Run**. Its matching `.manifest` file lets Fusion identify the script. It
creates a new parametric Fusion design with the user-parameter table and three
XY-plane sketches:

- **Bora Rail References (construction)** — table level, rail top, T-track
  floor, track centreline, and rail right edge.
- **Base Profile (shared A + B neck)** — common A key and B neck geometry.
- **Rigid Profile (C fixed)** — linked Base Profile geometry plus the simple
  rigid B/C branch.
- **Hinged Profile (C movable)** — linked Base Profile geometry plus the
  pivot-specific B/C branch.

The script leaves the rigid profile visible and the hinged profile hidden.
Use the Browser's visibility toggles to work on one configuration at a time.
The Base Profile is hidden because each branch contains an associative projected
copy of its geometry; edit Base Profile once to update both branches.
Save the resulting design as an `.f3d` file before adding extrudes, components,
or joints.

Fusion user parameters are named after the OpenSCAD controls, including all
rail, A/B/C, extrusion, and hinge measurements. The first generated curves use
the matching defaults. If you change dimensions substantially before adding
feature constraints, rerun the generator in a new design to regenerate the
profiles.
