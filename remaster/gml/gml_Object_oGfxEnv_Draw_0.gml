if (!global.gfx_on || global.gfx_ext_active)
    exit;
gfx_lamps_scan();
gfx_arch_draw_bg();
gfx_atmo_draw_bg();
gfx_env_draw();
