"""Fusion 360 model generator for the Bora NGX offset gauge.

Run this file from Fusion 360: Utilities > Scripts and Add-Ins > Scripts.
It creates a new, unsaved design containing:
  * named user parameters matching the OpenSCAD model;
  * Bora Rail References, a shared construction sketch; and
  * Rigid Profile / Hinged Profile, separate downstream sketch branches; and
  * a segmented, loose-filament pivot hinge as two assembled components.

The two profiles are intentionally separate rather than conditionally hidden by
a boolean. Toggle their visibility in Fusion's Browser while developing the
two configurations. Re-run the script after changing the constants below to
regenerate the starting sketches.
"""

import adsk.core
import adsk.fusion
import traceback


# Values are millimetres and mirror bora_ngx_offset_gauge.scad.
PARAMETERS = [
    ('saw_gauge_tab', '28.575 mm', 'Saw offset from the rail right edge.'),
    ('saw_gauge_tab_thickness', '2 mm', 'C tab thickness.'),
    ('extrusion_length', '35 mm', 'Model depth along Z. The hinged model requires at least pivot_min_required_extrusion.'),
    ('t_track_depth', '6.75 mm', 'Rail top to T-track floor.'),
    ('rail_height', '15.55 mm', 'Rail top to table-side floor.'),
    ('track_center_to_right_edge', '8.2 mm', 'Track centreline to rail right edge.'),
    ('upper_lip_thickness', '1.25 mm', 'T-track retaining-lip thickness.'),
    ('a_width', '6 mm', 'T-track key width.'),
    ('a_height', '4.7 mm', 'T-track key height.'),
    ('a_corner_radius', '0.8 mm', 'T-track key corner radius.'),
    ('slot_mouth_width', '6 mm', 'B neck width through the T-track mouth.'),
    ('b_wall', '3 mm', 'B and C upright thickness.'),
    ('b_top_thickness', '3.5 mm', 'B top bridge thickness.'),
    ('use_hinge', '1', '1 = use Hinged Profile; 0 = use Rigid Profile.'),
    ('filament_diameter', '1.75 mm', 'Filament axle diameter.'),
    ('filament_hole_clearance', '0.45 mm', 'Radial clearance around the filament axle.'),
    ('pivot_outer_radius', '3.5 mm', 'Outside radius of each hinge ear.'),
    ('pivot_axial_clearance', '0.8 mm', 'Z gap between adjacent ears.'),
    ('pivot_fixed_ear_length', '5 mm', 'Z length of each outer fixed ear.'),
    ('pivot_min_moving_ear_length', '6 mm', 'Minimum Z length of centre moving ear.'),
    ('pivot_motion_clearance', '1 mm', 'In-profile clearance between fixed and moving parts.'),
    ('pivot_neck_clearance', '0.5 mm', 'A/B neck clearance to the moving ear.'),
    ('track_floor_z', 'rail_height - t_track_depth', 'Derived T-track floor height.'),
    ('rail_right_x', 'track_center_to_right_edge', 'Derived rail right-edge X location.'),
    ('neck_left_x', '-slot_mouth_width / 2', 'Derived left side of B neck.'),
    ('neck_right_x', 'neck_left_x + slot_mouth_width', 'Derived right side of B neck.'),
    ('neck_bottom_z', 'track_floor_z + 0.12 mm + a_height - 0.30 mm', 'Derived B neck bottom.'),
    ('pivot_left_tangent_x', 'neck_right_x + pivot_neck_clearance', 'Left tangent of hinge ear.'),
    ('pivot_x', 'pivot_left_tangent_x + pivot_outer_radius', 'Hinge axle X location.'),
    ('pivot_y', 'rail_height + pivot_outer_radius', 'Hinge axle Y location.'),
    ('pivot_hole_diameter', 'filament_diameter + 2 * filament_hole_clearance', 'Filament bore diameter.'),
    ('pivot_min_required_extrusion', '2 * pivot_fixed_ear_length + 2 * pivot_axial_clearance + pivot_min_moving_ear_length',
     'Minimum extrusion_length for the two fixed ears, two clearance gaps, and moving centre ear.'),
]

# These are the controls a MakerWorld user may safely edit.  The remaining
# parameters in PARAMETERS are derived coordinates / minimums and stay visible
# in Fusion's parameter table but are deliberately not exposed as Favorites.
MAKERWORLD_PARAMETERS = {
    'saw_gauge_tab', 'saw_gauge_tab_thickness', 'extrusion_length',
    't_track_depth', 'rail_height', 'track_center_to_right_edge',
    'upper_lip_thickness', 'a_width', 'a_height', 'a_corner_radius',
    'slot_mouth_width', 'b_wall', 'b_top_thickness', 'filament_diameter',
    'filament_hole_clearance', 'pivot_outer_radius',
    'pivot_axial_clearance', 'pivot_fixed_ear_length',
    'pivot_min_moving_ear_length', 'pivot_motion_clearance',
    'pivot_neck_clearance',
}


def mm(value):
    """Fusion API coordinates are centimetres; model dimensions are mm."""
    return value / 10.0


def point(x, y):
    return adsk.core.Point3D.create(mm(x), mm(y), 0)


def add_parameter(design, name, expression, comment):
    existing = design.userParameters.itemByName(name)
    if existing:
        existing.expression = expression
        existing.comment = comment
        parameter = existing
    else:
        parameter = design.userParameters.add(
            name,
            adsk.core.ValueInput.createByString(expression),
            # All controls here are lengths except the 0/1 configuration selector.
            'mm' if name != 'use_hinge' else '',
            comment,
        )
    parameter.isFavorite = name in MAKERWORLD_PARAMETERS
    return parameter


def add_rectangle(sketch, x, y, width, height, construction=False):
    lines = sketch.sketchCurves.sketchLines.addTwoPointRectangle(
        point(x, y), point(x + width, y + height)
    )
    for line in lines:
        line.isConstruction = construction
    return lines


def add_polyline(sketch, coordinates, construction=False):
    lines = sketch.sketchCurves.sketchLines
    first = lines.addByTwoPoints(point(*coordinates[0]), point(*coordinates[1]))
    first.isConstruction = construction
    created = [first]
    previous = first.endSketchPoint
    for coordinate in coordinates[2:]:
        line = lines.addByTwoPoints(previous, point(*coordinate))
        line.isConstruction = construction
        created.append(line)
        previous = line.endSketchPoint
    closing = lines.addByTwoPoints(previous, first.startSketchPoint)
    closing.isConstruction = construction
    created.append(closing)
    return created


def add_circle(sketch, x, y, radius, construction=False):
    circle = sketch.sketchCurves.sketchCircles.addByCenterRadius(point(x, y), mm(radius))
    circle.isConstruction = construction
    return circle


def constrain_point_to_expressions(sketch, sketch_point, x_expression, y_expression):
    """Drive a sketch point from the XY origin using named user parameters."""
    dimensions = sketch.sketchDimensions
    horizontal = dimensions.addDistanceDimension(
        sketch.originPoint, sketch_point,
        adsk.fusion.DimensionOrientations.HorizontalDimensionOrientation,
        point(0, 0), True
    )
    horizontal.parameter.expression = x_expression
    vertical = dimensions.addDistanceDimension(
        sketch.originPoint, sketch_point,
        adsk.fusion.DimensionOrientations.VerticalDimensionOrientation,
        point(0, 0), True
    )
    vertical.parameter.expression = y_expression


def add_parametric_polyline(sketch, coordinates):
    """Create one closed profile whose vertex coordinates are expressions.

    coordinates contains (numeric_x, numeric_y, x_expression, y_expression).
    Numeric values are only the initial placement; Fusion dimensions own the
    resulting geometry and therefore update after a MakerWorld parameter edit.
    """
    numeric = [(entry[0], entry[1]) for entry in coordinates]
    lines = add_polyline(sketch, numeric)
    for line, entry in zip(lines[:-1], coordinates):
        constrain_point_to_expressions(sketch, line.startSketchPoint, entry[2], entry[3])
    return lines


def add_parametric_circle(sketch, x, y, radius, x_expression, y_expression,
                          radius_expression):
    circle = add_circle(sketch, x, y, radius)
    constrain_point_to_expressions(sketch, circle.centerSketchPoint,
                                   x_expression, y_expression)
    radial = sketch.sketchDimensions.addRadialDimension(circle, point(x + radius, y))
    radial.parameter.expression = radius_expression
    return circle


def new_sketch(component, name):
    sketch = component.sketches.add(component.xYConstructionPlane)
    sketch.name = name
    sketch.isComputeDeferred = True
    return sketch


def finish_sketch(sketch):
    sketch.isComputeDeferred = False


def make_rail_references(component, v):
    sketch = new_sketch(component, 'Bora Rail References (construction)')
    # Shared table, T-track floor, rail top, right edge, and track centrelines.
    lines = sketch.sketchCurves.sketchLines
    for start, end in [
        ((-8, 0), (45, 0)),
        ((-8, v['track_floor']), (45, v['track_floor'])),
        ((-8, v['rail_height']), (45, v['rail_height'])),
        ((0, -3), (0, 28)),
        ((v['rail_right'], -3), (v['rail_right'], 28)),
    ]:
        line = lines.addByTwoPoints(point(*start), point(*end))
        line.isConstruction = True
    finish_sketch(sketch)
    return sketch


def make_base_profile(component, v):
    """Create the A/key and B neck once; both profile branches project it."""
    sketch = new_sketch(component, 'Base Profile (shared A + B neck)')
    shared = []
    shared.extend(add_rectangle(sketch, -v['a_width'] / 2, v['track_floor'] + 0.12,
                                v['a_width'], v['a_height']))
    shared.extend(add_rectangle(sketch, v['neck_left'], v['neck_bottom'], v['slot_width'],
                                v['rail_height'] + v['b_top'] - v['neck_bottom']))
    finish_sketch(sketch)
    return sketch, shared


def add_base_geometry(sketch, v):
    """Draw the shared A/key and neck geometry in a profile branch."""
    add_rectangle(sketch, -v['a_width'] / 2, v['track_floor'] + 0.12,
                  v['a_width'], v['a_height'])
    add_rectangle(sketch, v['neck_left'], v['neck_bottom'], v['slot_width'],
                  v['rail_height'] + v['b_top'] - v['neck_bottom'])


def project_base(sketch, shared_entities, v):
    """Create associative projection geometry from the shared Base Profile."""
    # project2 rejects same-plane sketches in some current Fusion builds.
    # The compatibility API accepts an ObjectCollection and still creates
    # linked projection geometry for this shared-base workflow.
    entities = adsk.core.ObjectCollection.create()
    for entity in shared_entities:
        entities.add(entity)
    try:
        sketch.project(entities)
    except RuntimeError:
        # Some current Fusion builds reject linked projection from another
        # sketch on the same plane. Keep the base sketch as the authoritative
        # construction reference and reproduce its parameter-driven geometry
        # in the two branches so generation is still reliable.
        add_base_geometry(sketch, v)


def make_rigid_profile(component, v, shared_entities):
    sketch = new_sketch(component, 'Rigid Profile (C fixed)')
    project_base(sketch, shared_entities, v)
    # Branch-specific rigid B bridge, upright, and C tab.
    add_rectangle(sketch, v['neck_left'], v['rail_height'],
                  v['rail_right'] + v['b_wall'] - v['neck_left'], v['b_top'])
    add_rectangle(sketch, v['rail_right'], 0, v['b_wall'],
                  v['rail_height'] + v['b_top'])
    add_rectangle(sketch, v['rail_right'], 0, v['tab'], v['tab_thickness'])
    finish_sketch(sketch)
    return sketch


def make_hinged_profile(component, v, shared_entities):
    sketch = new_sketch(component, 'Hinged Profile (C movable)')
    project_base(sketch, shared_entities, v)
    # Hinged branch starts from the shared A/B neck reference.
    add_rectangle(sketch, v['neck_left'], v['rail_height'],
                  v['hinged_bridge_end'] - v['neck_left'], v['b_top'])

    # The fixed outer-ear support overlaps the left side of the hinge circle.
    # It is present in the OpenSCAD fixed pivot sections and keeps A/B joined
    # to the hinge; the filament bore is cut from this region at the 3D stage.
    add_rectangle(sketch, v['neck_left'], v['rail_height'],
                  v['pivot_x'] + 1.0 - v['neck_left'], v['pivot_outer_radius'])

    # Pivot reference: outer ear and clearance bore.
    add_circle(sketch, v['pivot_x'], v['pivot_y'], v['pivot_outer_radius'])
    add_circle(sketch, v['pivot_x'], v['pivot_y'], v['pivot_hole_diameter'] / 2)

    # C branch. It remains a separate sketch region so it can become a moving
    # component after the Z ear sections are added in the next modelling step.
    add_rectangle(sketch, v['rail_right'], 0, v['b_wall'],
                  v['rail_height'] - v['motion_clearance'])
    add_rectangle(sketch, v['rail_right'], 0, v['tab'], v['tab_thickness'])
    add_rectangle(sketch, v['rail_right'], v['rail_height'] - v['motion_clearance'],
                  v['b_wall'], v['pivot_outer_radius'] + v['motion_clearance'])
    finish_sketch(sketch)
    return sketch


def plane_at(component, expression, name):
    """Create a parametric XY-offset plane; Fusion API lengths are in cm."""
    plane_input = component.constructionPlanes.createInput()
    plane_input.setByOffset(
        component.xYConstructionPlane,
        adsk.core.ValueInput.createByString(expression),
    )
    plane = component.constructionPlanes.add(plane_input)
    plane.name = name
    return plane


def profile_sketch(component, plane, name):
    sketch = component.sketches.add(plane)
    sketch.name = name
    return sketch


def extrude_profile(component, sketch, length_expression, operation, body_name):
    """Extrude the single profile in a dedicated helper sketch along +Z."""
    if sketch.profiles.count != 1:
        raise RuntimeError('{} must contain exactly one profile; found {}.'.format(
            sketch.name, sketch.profiles.count))
    extrudes = component.features.extrudeFeatures
    extrude_input = extrudes.createInput(sketch.profiles.item(0), operation)
    extent = adsk.fusion.DistanceExtentDefinition.create(
        adsk.core.ValueInput.createByString(length_expression)
    )
    extrude_input.setOneSideExtent(
        extent, adsk.fusion.ExtentDirections.PositiveExtentDirection
    )
    feature = extrudes.add(extrude_input)
    if feature.bodies.count:
        feature.bodies.item(0).name = body_name
    sketch.isVisible = False
    return feature


def outline_extrude(component, plane, name, coordinates, length_expression,
                    operation, body_name):
    sketch = profile_sketch(component, plane, name)
    add_polyline(sketch, coordinates)
    return extrude_profile(component, sketch, length_expression, operation, body_name)


def rectangle_extrude(component, plane, name, x, y, width, height,
                      length_expression, operation, body_name):
    sketch = profile_sketch(component, plane, name)
    add_rectangle(sketch, x, y, width, height)
    return extrude_profile(component, sketch, length_expression, operation, body_name)


def circle_extrude(component, plane, name, x, y, radius, length_expression,
                   operation, body_name):
    sketch = profile_sketch(component, plane, name)
    add_circle(sketch, x, y, radius)
    return extrude_profile(component, sketch, length_expression, operation, body_name)


def add_rigid_3d(root, v):
    """Create the no-hinge configuration as one full-depth printable body."""
    occurrence = root.occurrences.addNewComponent(adsk.core.Matrix3D.create())
    component = occurrence.component
    component.name = 'Rigid Gauge - A, B, and C'

    # This is the same end-on profile as Rigid Profile (C fixed), expressed as
    # a single closed outline so Fusion creates one printable solid body.
    outline = [
        (-v['a_width'] / 2, v['track_floor'] + 0.12),
        (v['a_width'] / 2, v['track_floor'] + 0.12),
        (v['a_width'] / 2, v['neck_bottom']),
        (v['neck_left'] + v['slot_width'], v['neck_bottom']),
        (v['neck_left'] + v['slot_width'], v['rail_height']),
        (v['rail_right'], v['rail_height']),
        (v['rail_right'], 0),
        (v['rail_right'] + v['tab'], 0),
        (v['rail_right'] + v['tab'], v['tab_thickness']),
        (v['rail_right'] + v['b_wall'], v['tab_thickness']),
        (v['rail_right'] + v['b_wall'], v['rail_height'] + v['b_top']),
        (v['neck_left'], v['rail_height'] + v['b_top']),
        (v['neck_left'], v['track_floor'] + 0.12),
    ]
    outline_extrude(
        component, component.xYConstructionPlane, 'Rigid printable profile', outline,
        'extrusion_length', adsk.fusion.FeatureOperations.NewBodyFeatureOperation,
        'Rigid Bora NGX offset gauge'
    )
    # The hinge is the default configuration. Keep the rigid alternative in
    # the Browser but out of the way until the user turns its light bulb on.
    try:
        occurrence.isLightBulbOn = False
    except AttributeError:
        pass
    return occurrence


def add_hinge_3d(root, v, design):
    """Create the printable hinge as fixed and movable assembly components.

    The overlap visible in the end-on sketch is deliberately resolved here:
    fixed support and ears occupy the outer Z bands; C's pivot link and ear
    occupy only the central Z band. The bands are separated by the axial gap.
    """
    identity = adsk.core.Matrix3D.create()
    fixed_occurrence = root.occurrences.addNewComponent(identity)
    moving_occurrence = root.occurrences.addNewComponent(adsk.core.Matrix3D.create())
    fixed = fixed_occurrence.component
    moving = moving_occurrence.component
    fixed.name = 'Hinged Gauge - Fixed A and B'
    moving.name = 'Hinged Gauge - Moving C'

    # Fixed A/key and neck: full print depth. This is the portion which rests
    # on / inside the Bora guide and must not rotate.
    base_outline = [
        (-v['a_width'] / 2, v['track_floor'] + 0.12),
        (v['a_width'] / 2, v['track_floor'] + 0.12),
        (v['a_width'] / 2, v['neck_bottom']),
        (v['neck_left'] + v['slot_width'], v['neck_bottom']),
        (v['neck_left'] + v['slot_width'], v['rail_height'] + v['b_top']),
        (v['neck_left'], v['rail_height'] + v['b_top']),
        (v['neck_left'], v['track_floor'] + 0.12),
    ]
    fixed_base = outline_extrude(
        fixed, fixed.xYConstructionPlane, 'Fixed A and B neck', base_outline,
        'extrusion_length', adsk.fusion.FeatureOperations.NewBodyFeatureOperation,
        'Fixed A and B neck'
    )

    # The outer fixed-ear/support sections are intentionally limited to both
    # ends of Z. They must never share Z material with the moving C pivot ear.
    for suffix, z_start in [('lower', '0 mm'),
                            ('upper', 'extrusion_length - pivot_fixed_ear_length')]:
        plane = fixed.xYConstructionPlane if z_start == '0 mm' else plane_at(
            fixed, z_start, 'Fixed ear {} Z plane'.format(suffix)
        )
        rectangle_extrude(
            fixed, plane, 'Fixed hinge support ({})'.format(suffix),
            v['neck_left'], v['rail_height'],
            v['pivot_x'] + 1.0 - v['neck_left'], v['pivot_outer_radius'],
            'pivot_fixed_ear_length', adsk.fusion.FeatureOperations.JoinFeatureOperation,
            'Fixed hinge support'
        )
        circle_extrude(
            fixed, plane, 'Fixed hinge outer ear ({})'.format(suffix),
            v['pivot_x'], v['pivot_y'], v['pivot_outer_radius'],
            'pivot_fixed_ear_length', adsk.fusion.FeatureOperations.JoinFeatureOperation,
            'Fixed hinge outer ear'
        )

    # Bore the loose 1.75 mm filament path through every fixed-ear section.
    circle_extrude(
        fixed, fixed.xYConstructionPlane, 'Fixed filament bore',
        v['pivot_x'], v['pivot_y'], v['pivot_hole_diameter'] / 2,
        'extrusion_length', adsk.fusion.FeatureOperations.CutFeatureOperation,
        'Fixed filament bore'
    )

    # C is full-depth only below the hinge. Its link to the pivot is a centre
    # Z segment, so it cannot block either outer fixed hinge ear.
    c_outline = [
        (v['rail_right'], 0),
        (v['rail_right'] + v['tab'], 0),
        (v['rail_right'] + v['tab'], v['tab_thickness']),
        (v['rail_right'] + v['b_wall'], v['tab_thickness']),
        (v['rail_right'] + v['b_wall'], v['rail_height'] - v['motion_clearance']),
        (v['rail_right'], v['rail_height'] - v['motion_clearance']),
    ]
    outline_extrude(
        moving, moving.xYConstructionPlane, 'Moving C below hinge', c_outline,
        'extrusion_length', adsk.fusion.FeatureOperations.NewBodyFeatureOperation,
        'Moving C tab and lower upright'
    )

    moving_plane = plane_at(
        moving, 'pivot_fixed_ear_length + pivot_axial_clearance',
        'Moving ear centre Z plane'
    )
    moving_length = (
        'extrusion_length - 2 * pivot_fixed_ear_length - 2 * pivot_axial_clearance'
    )
    rectangle_extrude(
        moving, moving_plane, 'Moving C pivot link',
        v['rail_right'], v['rail_height'] - v['motion_clearance'], v['b_wall'],
        v['pivot_outer_radius'] + v['motion_clearance'] + 0.10,
        moving_length, adsk.fusion.FeatureOperations.JoinFeatureOperation,
        'Moving C pivot link'
    )
    circle_extrude(
        moving, moving_plane, 'Moving hinge centre ear',
        v['pivot_x'], v['pivot_y'], v['pivot_outer_radius'],
        moving_length, adsk.fusion.FeatureOperations.JoinFeatureOperation,
        'Moving hinge centre ear'
    )
    circle_extrude(
        moving, moving_plane, 'Moving filament bore',
        v['pivot_x'], v['pivot_y'], v['pivot_hole_diameter'] / 2,
        moving_length, adsk.fusion.FeatureOperations.CutFeatureOperation,
        'Moving filament bore'
    )

    # Create a joint origin at the filament centre and an as-built revolute
    # joint. This preserves the printed position while allowing C to animate.
    axis_sketch = root.sketches.add(root.xYConstructionPlane)
    axis_sketch.name = 'Hinge Axis (filament centre)'
    axis_point = axis_sketch.sketchPoints.add(point(v['pivot_x'], v['pivot_y']))
    joint_geometry = adsk.fusion.JointGeometry.createByPoint(axis_point)
    # Fusion's joint selection order defines the positive rotation direction.
    # C is first and grounded A/B is second so positive motion folds C up and
    # over B; the inverse direction remains available as a negative angle.
    joint_input = root.asBuiltJoints.createInput(
        moving_occurrence, fixed_occurrence, joint_geometry
    )
    joint_input.setAsRevoluteJointMotion(
        adsk.fusion.JointDirections.ZAxisJointDirection
    )
    joint = root.asBuiltJoints.add(joint_input)
    joint.name = 'C filament-pivot revolute joint'
    fixed_occurrence.isGrounded = True

    # Make collision-aware motion the generated default. Limiting contact to
    # the two hinge components keeps the solver focused and avoids a fake
    # angle limit: C can rotate as far as the real modeled geometry permits.
    contact_set = design.contactSets.add([fixed_occurrence, moving_occurrence])
    contact_set.name = 'Hinge collision: fixed A/B against moving C'
    # Fusion requires the solver to be enabled before selecting its
    # contact-set mode (setting these in the reverse order raises an error).
    design.isContactAnalysisEnabled = True
    design.isContactSetAnalysis = True

    axis_sketch.isVisible = False
    return fixed_occurrence, moving_occurrence


def run(context):
    ui = None
    try:
        app = adsk.core.Application.get()
        ui = app.userInterface
        document = app.documents.add(adsk.core.DocumentTypes.FusionDesignDocumentType)
        design = adsk.fusion.Design.cast(app.activeProduct)
        design.designType = adsk.fusion.DesignTypes.ParametricDesignType
        root = design.rootComponent

        for name, expression, comment in PARAMETERS:
            add_parameter(design, name, expression, comment)

        # Numeric source values for generating this initial set of sketch curves.
        rail_height = 15.55
        t_track_depth = 6.75
        track_floor = rail_height - t_track_depth
        rail_right = 8.2
        slot_width = 6.0
        neck_left = -slot_width / 2
        neck_bottom = track_floor + 0.12 + 4.7 - 0.30
        pivot_outer_radius = 3.5
        pivot_neck_clearance = 0.5
        pivot_left = neck_left + slot_width + pivot_neck_clearance
        pivot_x = pivot_left + pivot_outer_radius
        values = {
            'a_width': 6.0, 'a_height': 4.7,
            'track_floor': track_floor, 'rail_height': rail_height,
            'rail_right': rail_right, 'slot_width': slot_width,
            'neck_left': neck_left, 'neck_bottom': neck_bottom,
            'b_wall': 3.0, 'b_top': 3.5,
            'tab': 28.575, 'tab_thickness': 2.0,
            'motion_clearance': 1.0,
            'pivot_x': pivot_x, 'pivot_y': rail_height + pivot_outer_radius,
            'pivot_outer_radius': pivot_outer_radius,
            'pivot_hole_diameter': 1.75 + 2 * 0.45,
            'hinged_bridge_end': pivot_left - 1.0,
        }

        make_rail_references(root, values)
        base, shared_entities = make_base_profile(root, values)
        rigid = make_rigid_profile(root, values, shared_entities)
        hinged = make_hinged_profile(root, values, shared_entities)
        rigid_occurrence = add_rigid_3d(root, values)
        fixed_occurrence, moving_occurrence = add_hinge_3d(root, values, design)
        base.isVisible = False
        rigid.isVisible = False
        hinged.isVisible = False

        ui.messageBox(
            'Created the Bora NGX Offset Gauge model.\n\n'
            'The Browser contains the original profile sketches plus:\n'
            '  • Rigid Gauge - A, B, and C (hidden by default)\n'
            '  • Hinged Gauge - Fixed A and B\n'
            '  • Hinged Gauge - Moving C\n'
            '  • C filament-pivot revolute joint\n\n'
            '  • Hinge collision contact set (enabled)\n\n'
            'Right-click the joint under Relationships and choose Animate Joint '
            'Relationships or Drive Joint to check C clearing the guide. Keep extrusion_length '
            'at or above pivot_min_required_extrusion.'
        )
    except:
        if ui:
            ui.messageBox('Failed to create Bora NGX Offset Gauge:\n{}'.format(traceback.format_exc()))
