// Soft 3-layer ground contact shadow under a character.
// argument0 = x, argument1 = feet y, argument2 = half width, argument3 = alpha.
if (!global.gfx_on || !global.gfx_shade)
    exit;
var sx = argument0;
var sy = argument1;
var sw = argument2;
var sa = argument3;
draw_set_colour(c_black);
draw_set_alpha(sa * 0.22);
draw_ellipse(sx - (sw * 1.45), sy - 3, sx + (sw * 1.45), sy + 3, false);
draw_set_alpha(sa * 0.36);
draw_ellipse(sx - sw, sy - 2, sx + sw, sy + 2, false);
draw_set_alpha(sa * 0.45);
draw_ellipse(sx - (sw * 0.55), sy - 1, sx + (sw * 0.55), sy + 1, false);
draw_set_alpha(1);
draw_set_colour(c_white);
