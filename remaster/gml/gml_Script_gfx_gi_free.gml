// Frees shd_gi_relief's surfaces (on F9 off, resize, room end, destroy). They are remade on next use.
if (surface_exists(global.gfx_s_gi))
    surface_free(global.gfx_s_gi);
if (surface_exists(global.gfx_s_gi_b))
    surface_free(global.gfx_s_gi_b);
if (surface_exists(global.gfx_s_gi_src))
    surface_free(global.gfx_s_gi_src);
global.gfx_s_gi = -1;
global.gfx_s_gi_b = -1;
global.gfx_s_gi_src = -1;
