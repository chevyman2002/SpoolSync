// ============================================================================
// SPOOLCENTRAL SIDECAR DRY-BUFFER (v1.0 - 14 mm SLIM, SUPPORT-FREE, MANIFOLD)
// ============================================================================
// Optional snap-on single-channel airtight filament buffer for MMU3 / ERCF /
// BoxTurtle / Tradrack multi-material printers. Keeps single-extruder and
// Bondtech INDX Nodes slim while adding only ~14 mm per MMU channel!
//
// Key Engineering Features:
//   - Collinear Straight-Through Top Auto-Feed (No Disassembly Needed!):
//     IN (rear-top, X = 220, Y = 178 mm) and OUT (front-top, X = 0, Y = 178 mm)
//     sit dead-straight across from each other along a flat top ceiling. Push
//     new filament into IN and it travels straight across into the wide 18 mm
//     conical funnel of the OUT PC4-M10 coupler without ever opening the lid!
//   - Smooth R = 68 mm Lower U-Loop Chamber (~500+ mm Capacity):
//     When the MMU3 retracts ~450 mm backward, filament naturally buckles down
//     into the wide-open 5.4 mm narrow U-chamber with zero kinks or tangles.
//   - Zero-Hole Attachment: Slides straight down onto the two exterior dovetail
//     rails on SpoolCentral-Node_v9.31.scad (or set mount_type = "standalone"
//     for keyhole shelf/wall mounting with unmodified v9.30 Nodes).
//   - Built-In 5 g Silica Packet Corner Pocket: Tucked cleanly into the unused
//     bottom-left corner outside the R = 68 mm U-sweep with 1.4 mm air vents.
//   - 1-Second Pop-Off Cover: Snap-fit side cover with 3 mm foam gasket groove
//     for instant access if a badly bent filament tip ever snags.
//
// Recommended Print Settings:
//   - Material: PLA or PETG | 0.20 mm layers | 3 perimeters | 15-20% infill
//   - Supports: NONE (prints flat on its wide 220 x 198 mm back face)
//   - Use 4 mm OD x 2.5 mm ID (or 3.0 mm ID) PTFE tubing + pass-through PC4-M10!
// ============================================================================

part       = "all";      // "all" | "body" | "lid"
mount_type = "dovetail"; // "dovetail" (slides onto Node v9.31) | "standalone" (flat back + keyholes)

// Overall slim sidecar envelope (fits flat on 250 x 210 mm Prusa bed!)
sc_l          = 220.0; // X: front-to-back along Node (maps to Node Y = 12..232 mm)
sc_h          = 198.0; // Y: bottom-to-top (sits on desk, clears Node lid skirt at Z = 218 mm)
sc_r_top      = 10.0;  // Tight top corner radius so IN & OUT ports punch cleanly through flat 8 mm walls
sc_r_bot      = 22.0;

back_t        = 4.8;   // Back plate thickness (holds 2.65 mm dovetail receiver + keeps 4.2 mm PTFE bore inside chamber)
chamber_d     = 5.4;   // Internal filament channel width (tangle-free for 1.75 mm filament)
lid_t         = 2.6;   // Snap-fit cover thickness

// Dovetail receiver matching SpoolCentral-Node_v9.31.scad rails (Y = 82 & 160 mm -> local X = 70 & 148 mm)
rail_x_positions = [70.0, 148.0];
rail_z_stop      = 183.5; // Stops cleanly on top of Node's 182 mm rail
dt_depth         = 2.65;  // 2.4 mm rail + 0.25 mm clearance
dt_neck_w        = 6.45;  // 6.0 mm neck + 0.45 mm easy slide clearance
dt_head_w        = 9.45;  // 9.0 mm head + 0.45 mm easy slide clearance

// Collinear straight-through PC4-M10 PTFE ports at Y = 178.0 mm
pc4_bore_d    = 9.4;
port_y        = 178.0; // Centered 12 mm below top outer edge (100% open into straight ceiling!)

// Foam gasket groove (same 3 mm foam cord as Node lid)
gasket_w      = 2.6;
gasket_depth  = 1.4;

$fn = 48;
eps = 0.05;

// 2D rounded rectangle with independent top & bottom corner radii
module asym_rounded_rect_2d(w, h, r_bot, r_top) {
    hull() {
        translate([r_bot, r_bot])         circle(r = r_bot);
        translate([w - r_bot, r_bot])     circle(r = r_bot);
        translate([r_top, h - r_top])     circle(r = r_top);
        translate([w - r_top, h - r_top]) circle(r = r_top);
    }
}

module sidecar_dovetail_slot(x_center) {
    // Open at bottom (Y = 0) so Sidecar slides straight down onto Node v9.31 rails
    translate([x_center, -eps, -eps])
        hull() {
            translate([-dt_neck_w/2, 0, 0]) cube([dt_neck_w, rail_z_stop + eps, 0.2]);
            translate([-dt_head_w/2, 0, dt_depth + eps - 0.2]) cube([dt_head_w, rail_z_stop + eps, 0.2]);
        }
}

module keyhole_slot(x_c, y_c) {
    translate([x_c, y_c, -eps]) {
        cylinder(d = 8.4, h = back_t + 1.0);
        hull() {
            translate([0, 0, 0]) cylinder(d = 4.4, h = back_t + 1.0);
            translate([0, 10.0, 0]) cylinder(d = 4.4, h = back_t + 1.0);
        }
    }
}

// ============================================================================
// 1. SIDECAR BUFFER BODY (Prints flat on Z = 0, zero supports)
// ============================================================================
module sidecar_body() {
    total_z  = back_t + chamber_d;
    ch_inset = 8.0;
    ch_w     = sc_l - 2 * ch_inset; // 204 mm (X = 8..212 mm)
    ch_h     = sc_h - 2 * ch_inset; // 182 mm (Y = 8..190 mm)
    ch_r_top = 4.0;                 // Sharp-enough top corners so ports at Y=178 open 100% cleanly!
    ch_r_bot = 68.0;                // Huge smooth R = 68 mm U-sweep at bottom for low-friction loop!

    difference() {
        union() {
            // Solid outer body shell
            linear_extrude(height = total_z)
                asym_rounded_rect_2d(sc_l, sc_h, sc_r_bot, sc_r_top);

            // Rear-top IN PC4-M10 boss (X = sc_l, Y = 178.0 mm, flat-bottomed on Z = 0 for zero overhang)
            intersection() {
                translate([sc_l - eps, port_y, back_t + chamber_d/2])
                    rotate([0, 90, 0])
                        cylinder(d = 15.0, h = 7.5 + eps);
                translate([sc_l - 1.0, port_y - 10.0, 0])
                    cube([10.0, 20.0, 16.0]);
            }

            // Front-top OUT PC4-M10 boss (X = 0, Y = 178.0 mm — collinear with IN, flat-bottomed on Z = 0)
            intersection() {
                translate([-7.5, port_y, back_t + chamber_d/2])
                    rotate([0, 90, 0])
                        cylinder(d = 15.0, h = 7.5 + eps);
                translate([-9.0, port_y - 10.0, 0])
                    cube([10.0, 20.0, 16.0]);
            }

            // 4 exterior snap-catch ridges for the pop-off side cover
            for (sx = [48.0, 146.0]) {
                translate([sx, -1.0, total_z - 2.2]) cube([18.0, 1.0 + eps, 1.4]);
                translate([sx, sc_h - eps, total_z - 2.2]) cube([18.0, 1.0 + eps, 1.4]);
            }
        }

        // Hollow out the straight-top / R=68mm U-bottom filament chamber (X = 8..212, Y = 8..190)
        translate([ch_inset, ch_inset, back_t])
            linear_extrude(height = chamber_d + 1.0)
                asym_rounded_rect_2d(ch_w, ch_h, ch_r_bot, ch_r_top);

        // Vented 5 g silica packet pocket tucked into the unused bottom-left corner outside R = 68 mm sweep
        difference() {
            translate([10.0, 10.0, back_t])
                linear_extrude(height = chamber_d + 1.0)
                    asym_rounded_rect_2d(36.0, 36.0, 12.0, 4.0);
            // Keep a smooth 2.4 mm separating baffle wall along the R = 68 mm U-curve
            translate([ch_inset, ch_inset, back_t - 0.5])
                linear_extrude(height = chamber_d + 2.0)
                    offset(r = 2.4)
                        asym_rounded_rect_2d(ch_w, ch_h, ch_r_bot, ch_r_top);
        }
        // 3 narrow 1.4 mm air-exchange vents through the baffle wall (1.75 mm filament can never enter)
        for (ang = [215, 225, 235]) {
            translate([ch_inset + ch_r_bot, ch_inset + ch_r_bot, back_t + 0.8])
                rotate([0, 0, ang])
                    translate([ch_r_bot - 1.5, -0.7, 0])
                        cube([6.0, 1.4, chamber_d]);
        }

        // Perimeter 3 mm foam gasket groove on top rim
        translate([2.2, 2.2, total_z - gasket_depth])
            linear_extrude(height = gasket_depth + 0.5)
                difference() {
                    asym_rounded_rect_2d(sc_l - 4.4, sc_h - 4.4, sc_r_bot - 2.2, sc_r_top - 2.2);
                    translate([gasket_w, gasket_w])
                        asym_rounded_rect_2d(sc_l - 4.4 - 2*gasket_w, sc_h - 4.4 - 2*gasket_w, sc_r_bot - 2.2 - gasket_w, sc_r_top - 2.2 - gasket_w);
                }

        // Rear-top IN PC4-M10 threaded bore (in exterior boss) + 4.4 mm through-bore 100% into chamber at X = 212
        translate([sc_l - 0.5, port_y, back_t + chamber_d/2])
            rotate([0, 90, 0])
                cylinder(d = pc4_bore_d, h = 9.0);
        translate([sc_l - ch_inset - 2.0, port_y, back_t + chamber_d/2])
            rotate([0, 90, 0])
                cylinder(d = 4.4, h = ch_inset + 4.0);
        // 2D flat-top/bottom entry flare inside chamber (stays cleanly within Z = back_t..total_z)
        translate([0, 0, back_t])
            linear_extrude(height = chamber_d + 1.0)
                polygon([
                    [sc_l - ch_inset - 0.5, port_y - 6.0],
                    [sc_l - ch_inset - 0.5, port_y + 6.0],
                    [sc_l - 3.0,            port_y + 2.2],
                    [sc_l - 3.0,            port_y - 2.2]
                ]);

        // Front-top OUT PC4-M10 threaded bore (in exterior boss) + 4.4 mm through-bore 100% into chamber at X = 8
        translate([-8.5, port_y, back_t + chamber_d/2])
            rotate([0, 90, 0])
                cylinder(d = pc4_bore_d, h = 9.0);
        translate([-2.0, port_y, back_t + chamber_d/2])
            rotate([0, 90, 0])
                cylinder(d = 4.4, h = ch_inset + 4.0);
        // Wide 18 mm -> 4.4 mm 2D auto-feed funnel inside chamber (catches straight filament from IN, stays within Z = back_t..total_z)
        translate([0, 0, back_t])
            linear_extrude(height = chamber_d + 1.0)
                polygon([
                    [3.0,            port_y - 2.2],
                    [3.0,            port_y + 2.2],
                    [ch_inset + 4.0, port_y + 9.0],
                    [ch_inset + 4.0, port_y - 9.0]
                ]);

        // Mounting interface on back face (Z = 0)
        if (mount_type == "dovetail") {
            for (rx = rail_x_positions) {
                sidecar_dovetail_slot(rx);
            }
        } else {
            keyhole_slot(50.0, 150.0);
            keyhole_slot(170.0, 150.0);
            keyhole_slot(110.0, 42.0);
        }
    }
}

// ============================================================================
// 2. SNAP-FIT POP-OFF SIDE COVER (Prints flat on Z = 0, zero supports)
// ============================================================================
module sidecar_lid() {
    skirt_h = 4.8;
    tol     = 0.30;
    lw      = sc_l + 2 * (1.8 + tol);
    lh      = sc_h + 2 * (1.8 + tol);

    union() {
        difference() {
            // Outer cover shell + perimeter snap skirt
            linear_extrude(height = lid_t + skirt_h)
                asym_rounded_rect_2d(lw, lh, sc_r_bot + 1.8 + tol, sc_r_top + 1.8 + tol);
            translate([1.8, 1.8, lid_t])
                linear_extrude(height = skirt_h + 1.0)
                    asym_rounded_rect_2d(sc_l + 2*tol, sc_h + 2*tol, sc_r_bot + tol, sc_r_top + tol);

            // Clearances around both collinear exterior PC4-M10 coupler bosses (X = 0 and X = sc_l, Y = 178)
            translate([sc_l + 1.8 - 1.0, port_y + 1.8 + tol - 8.0, lid_t - 0.5])
                cube([6.0, 16.0, skirt_h + 2.0]);
            translate([-2.0, port_y + 1.8 + tol - 8.0, lid_t - 0.5])
                cube([6.0, 16.0, skirt_h + 2.0]);

            // Subtle flush-debossed "SpoolCentral SIDECAR BUFFER" mark on Z = 0 exterior face
            translate([lw/2, lh/2 + 8.0, -0.1])
                mirror([0, 1, 0])
                    linear_extrude(height = 0.5)
                        text("SpoolCentral", size = 7.2, font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
            translate([lw/2, lh/2 - 6.0, -0.1])
                mirror([0, 1, 0])
                    linear_extrude(height = 0.5)
                        text("SIDECAR BUFFER", size = 4.2, halign = "center", valign = "center");
        }

        // 4 mating snap-catch beads inside top & bottom skirt
        for (sx = [48.0, 146.0]) {
            translate([sx + 1.8 + tol, 1.8 - eps, lid_t + skirt_h - 1.6])
                cube([18.0, 0.95 + eps, 1.1]);
            translate([sx + 1.8 + tol, lh - 1.8 - 0.95, lid_t + skirt_h - 1.6])
                cube([18.0, 0.95 + eps, 1.1]);
        }
    }
}

// ============================================================================
// RENDER SELECTION
// ============================================================================
if (part == "body") {
    sidecar_body();
} else if (part == "lid") {
    sidecar_lid();
} else {
    sidecar_body();
    translate([sc_l + 16.0, 0, 0])
        sidecar_lid();
}
