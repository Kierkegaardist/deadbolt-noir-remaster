// Cast silhouette shadows for the player and every on-screen enemy, then clears the pushed-light queue.
// Call at depth 9: in front of walls/floors (oWallpaper 15, oB 11), behind characters (-6/-7).
if (global.gfx_on && global.gfx_shade && global.gfx_cshad_on)
{
    var vx1 = view_xview[0] - 48;
    var vy1 = view_yview[0] - 48;
    var vx2 = view_xview[0] + view_wview[0] + 48;
    var vy2 = view_yview[0] + view_hview[0] + 48;
    with (oP)
    {
        if (visible && image_alpha >= 0.15 && sprite_index >= 0 && x > vx1 && x < vx2 && y > vy1 && y < vy2)
            gfx_cshad_cast(sprite_index, image_index, floor(x), floor(y), bbox_bottom, image_xscale, image_yscale, body_angle, image_alpha);
    }
    with (pEnemy)
    {
        if (visible && image_alpha >= 0.15 && sprite_index >= 0 && x > vx1 && x < vx2 && y > vy1 && y < vy2)
            gfx_cshad_cast(sprite_index, image_index, floor(x), floor(y), bbox_bottom, image_xscale, image_yscale, body_angle, image_alpha);
    }
}
global.gfx_cs_n = 0;
