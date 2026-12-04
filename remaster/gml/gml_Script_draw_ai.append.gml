// DEADBOLT: Noir Remaster hook on draw_ai() (runs on every vanilla enemy!).
// Adds soft ground contact shadow, dynamic lamp/muzzle rim-lighting, and glowing cigarette embers on smoking guards (state == 3).
// Skipped automatically when external renderer (global.gfx_ext_active) is handling enemy shading.
if (global.gfx_on && !global.gfx_ext_active && image_alpha > 0.05)
{
    if (global.gfx_shade)
    {
        gfx_shade_shadow(floor(x), bbox_bottom, max(7, abs(bbox_right - bbox_left) * 0.42), 0.72 * image_alpha);
        gfx_shade_sprite(sprite_index, image_index, floor(x), floor(y), image_xscale, image_yscale, body_angle, image_alpha);
    }
    // Smoking undead (state == 3): glowing orange cigarette tip & curling wisp of smoke!
    if (global.gfx_vfx && state == 3)
    {
        var tcx = x + (8 * image_xscale);
        var tcy = bbox_top + 11;
        var tcp = 0.55 + (0.45 * sin((current_time / 180) + id));
        draw_set_blend_mode(bm_add);
        draw_set_alpha(0.35 * tcp);
        draw_circle_colour(tcx, tcy, 8, make_color_rgb(255, 110, 35), c_black, false);
        draw_set_alpha(0.95 * tcp);
        draw_set_colour(make_color_rgb(255, 190, 90));
        draw_rectangle(tcx - 1, tcy - 1, tcx, tcy, false);
        draw_set_blend_mode(bm_normal);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        if ((current_time mod 260) < 20 && random(1) < 0.25)
            gfx_fx_smoke(tcx, tcy - 2, random_range(-0.1, 0.1), -0.35, 2.5, 42);
    }
}
