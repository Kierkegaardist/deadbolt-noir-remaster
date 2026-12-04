// DEADBOLT: Noir Remaster - 2.5D room architecture, swinging lamps/cables, coat hem & skyline state.
// Call once from gfx_init (after the smoke/flash pools). Pure GMS 1.x
// Baked lists are (re)filled by gfx_arch_bake whenever the room or its oB count changes.
global.gfx_arch_room = -1;      // room the baked lists belong to
global.gfx_arch_nb = -1;        // instance_number(oB) at bake time (oLoadRoom builds .nc maps after room start)
global.gfx_arch_mt_prev = 0;    // last seen global.gfx_muzzle_t (rising edge = new shot)
global.gfx_arch_kick_prev = 0;  // last seen global.gfx_kick (rising edge = recoil/explosion)
// Baked interior AO strips: kind 0 ceiling joint, 1 floor/baseboard, 2 wall face open left, 3 wall face open right,
// 4 ceiling corner pocket, 5 floor corner pocket, 6 doorway frame. a1..a2 = span along the face, c = fixed coord.
global.gfx_ao_max = 600;
global.gfx_ao_n = 0;
global.gfx_ao_k[0] = 0;
global.gfx_ao_a1[0] = 0;
global.gfx_ao_a2[0] = 0;
global.gfx_ao_c[0] = 0;
// Baked architectural trim: kind 0 ceiling beam, 1 damp stain streak, 2 plaster crack. (x, y) on the ceiling line, s = seed.
global.gfx_trim_max = 200;
global.gfx_trim_n = 0;
global.gfx_trim_k[0] = 0;
global.gfx_trim_x[0] = 0;
global.gfx_trim_y[0] = 0;
global.gfx_trim_s[0] = 0;
// Pendulum lamps: anchor (ax, ay), rest bulb (bx, by), length, live angle (deg, 0 = straight down), angular vel,
// max amplitude, live bulb offset (gfx_sw_x/y) from the rest bulb position.
global.gfx_sw_max = 64;
global.gfx_sw_n = 0;
global.gfx_sw_id[0] = -4;
global.gfx_sw_ax[0] = 0;
global.gfx_sw_ay[0] = 0;
global.gfx_sw_bx[0] = 0;
global.gfx_sw_by[0] = 0;
global.gfx_sw_len[0] = 1;
global.gfx_sw_ang[0] = 0;
global.gfx_sw_vel[0] = 0;
global.gfx_sw_amax[0] = 0;
global.gfx_sw_x[0] = 0;
global.gfx_sw_y[0] = 0;
global.gfx_sw_qdx = 0;          // bulb offset of the lamp found by the last gfx_arch_lamp_swing call
global.gfx_sw_qdy = 0;
// Sagging Verlet ceiling cables: gfx_cab_nodes nodes each, flattened [cable * nodes + node], prev pos in ox/oy.
global.gfx_cab_max = 12;
global.gfx_cab_nodes = 8;
global.gfx_cab_n = 0;
global.gfx_cab_seg[0] = 1;
global.gfx_cab_px[0] = 0;
global.gfx_cab_py[0] = 0;
global.gfx_cab_ox[0] = 0;
global.gfx_cab_oy[0] = 0;
// Skyline seed (re-derived per mission in gfx_arch_bake), baked parallax skyline surfaces & foreground rain fade.
global.gfx_sky_seed = 1.37;
// (gfx_arch_draw_bg's baked strips: silhouette mask + lit windows per tier, their parallax origin,
// the live beacons / steam found in them; gfx_sky_key the mission + view they were baked for)
for (var ski = 0; ski < 3; ski++)
{
    global.gfx_sky_s[ski] = -1;
    global.gfx_sky_w[ski] = -1;
    global.gfx_sky_to[ski] = -999999;
    global.gfx_sky_bn[ski] = 0;
    global.gfx_sky_sn[ski] = 0;
}
global.gfx_sky_bx[0] = 0; global.gfx_sky_by[0] = 0; global.gfx_sky_sx[0] = 0; global.gfx_sky_sy[0] = 0; global.gfx_sky_sk[0] = 0;
global.gfx_sky_key = "";
global.gfx_sky_frame = 0;
global.gfx_rain_out = 0;
global.gfx_rain_chk = 0;
