// oGfxMid Draw_0 (depth 9): In front of oWallpaper (15) & oB (11), behind doors (2), characters (-6/-7), and oLighting (-9994).
// Base game: interior AO, trim, cables, coat hem, persistent decals, and dynamic cast silhouette shadows.
// External renderer mode (when oP exists): persistent decals & dynamic cast silhouette shadows!
if (!global.gfx_on)
    exit;
if (!global.gfx_ext_active)
{
    gfx_arch_draw_fg(0);
    gfx_decal_draw_bg();
    gfx_dest_draw_mid();
    gfx_life_draw_mid();
    gfx_cshad_draw();
}
else if (instance_exists(oP))
{
    gfx_decal_draw_bg();
    gfx_dest_draw_mid();
    gfx_life_draw_mid();
    gfx_cshad_draw();
}
