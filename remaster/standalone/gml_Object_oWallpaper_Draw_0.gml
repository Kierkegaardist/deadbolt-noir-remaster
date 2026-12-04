// DEADBOLT: Noir Remaster standalone oWallpaper Draw_0:
// Draws room interiors with live HLSL9 normal-mapped relief & subtle specular sheen toward the nearest lamp/gunshot!
if (surface_exists(surf))
{
    var tw_rs = 0;
    if (global.gfx_on && global.gfx_shade && global.gfx_shd_relief)
    {
        var tsw = max(1, surface_get_width(surf));
        var tsh = max(1, surface_get_height(surf));
        tw_rs = gfx_shd_relief_begin(1 / tsw, 1 / tsh, x + (tsw * 0.5), y + (tsh * 0.5), 0.35);
    }
    draw_surface_ext(surf, x, y, 1, 1, 0, c_white, 1);
    if (tw_rs)
        gfx_shd_relief_end();
}
