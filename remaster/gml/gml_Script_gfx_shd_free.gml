// Frees the shader pipeline's surfaces (on F9 off, resize, room end, destroy). They are remade on next use.
if (surface_exists(global.gfx_s_refl))
    surface_free(global.gfx_s_refl);
if (surface_exists(global.gfx_s_grab))
    surface_free(global.gfx_s_grab);
global.gfx_s_refl = -1;
global.gfx_s_grab = -1;
