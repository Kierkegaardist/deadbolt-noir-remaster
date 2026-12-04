// DEADBOLT: Noir Remaster standalone oP Draw_0:
// Vanilla draw_player() wrapped with soft 3-layer contact shadow, dynamic lamp/muzzle rim-lighting,
// and subtle cold eye-glint silhouette when stalking in dark rooms.
if (global.gfx_on && global.gfx_shade)
    gfx_shade_shadow(floor(x), bbox_bottom, 8, 0.78);
draw_player();
if (global.gfx_on && global.gfx_shade && image_alpha > 0.1)
{
    gfx_shade_sprite(sprite_index, image_index, floor(x), floor(y), image_xscale, image_yscale, body_angle, image_alpha);
    if (in_dark && state != 8)
    {
        draw_set_blend_mode(bm_add);
        draw_set_alpha(0.35 + (0.15 * sin(current_time / 240)));
        draw_circle_colour(floor(x) + (2 * image_xscale), bbox_top + 6, 5, make_color_rgb(165, 220, 255), c_black, false);
        draw_set_blend_mode(bm_normal);
        draw_set_alpha(1);
    }
}
if (global.debug_on)
{
    draw_text(x, y, in_dark);
}
