// DEADBOLT: Noir Remaster - bullet tracer / ricochet reset (room start: oGfxEnv Create_0, or a run / floor start).
global.gfx_trac_shot_prev = -1;
global.gfx_trac_rq_n = 0;
for (var tci = 0; tci < global.gfx_trac_max; tci++)
    global.gfx_trac_id[tci] = noone;
for (tci = 0; tci < global.gfx_trac_sg_max; tci++)
    global.gfx_trac_sg_t[tci] = 0;
for (tci = 0; tci < global.gfx_trac_sp_max; tci++)
    global.gfx_trac_spt[tci] = 0;
for (tci = 0; tci < global.gfx_trac_fl_max; tci++)
    global.gfx_trac_fl_t[tci] = 0;
