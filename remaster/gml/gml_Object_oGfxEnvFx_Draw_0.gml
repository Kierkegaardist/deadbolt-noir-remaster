// oGfxEnvFx Draw_0 (depth -9995): Foreground volumetrics, door-occluded cones, window shafts,
// dust motes, wet reflections, apartment hearth, and lit volumetric gunsmoke.
if (!global.gfx_on || global.gfx_ext_active)
    exit;
gfx_envfx_draw();
gfx_feel_draw_world();
gfx_decal_draw_fg();
gfx_dest_draw_fg();
gfx_comb_draw_fg();
gfx_trac_draw_fg();
gfx_life_draw_fg();
gfx_arch_draw_fg(1);
gfx_atmo_draw_fg();
