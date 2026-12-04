// DEADBOLT: Noir Remaster - room-start reset (oGfxEnv Create_0).
// Drops every particle, arc and tracked instance; gfx_dest_step rescans the room on its next frame.
for (var tpi = 0; tpi < global.gfx_dst_p_max; tpi++)
    global.gfx_dst_p_t[tpi] = 0;
for (var tai = 0; tai < global.gfx_dst_arc_max; tai++)
    global.gfx_dst_arc_t[tai] = 0;
global.gfx_dst_p_i = 0;
global.gfx_dst_arc_i = 0;
global.gfx_dst_fx_n = 0;
global.gfx_dst_dr_n = 0;
global.gfx_dst_gl_n = 0;
global.gfx_dst_scan_t = 0;
