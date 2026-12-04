// Directional rim-light silhouette highlight on any sprite using d3d_set_fog + additive 1px offset.
// argument0 = sprite, argument1 = subimg, argument2 = x, argument3 = y,
// argument4 = xscale, argument5 = yscale, argument6 = angle, argument7 = alpha.
if (!global.gfx_on || !global.gfx_shade)
    exit;
var tspr = argument0;
if (tspr < 0)
    exit;
var tsub = argument1;
var tx = argument2;
var ty = argument3;
var txs = argument4;
var tys = argument5;
var tang = argument6;
var talp = argument7;
var tl = gfx_shade_light(tx, ty - 16);
var tstr = tl[3];
if (tstr <= 0.04)
    exit;
var tox = clamp(round(tl[0] * 1.3), -1, 1);
var toy = clamp(round(tl[1] * 1.3), -1, 1);
if (tox == 0 && toy == 0)
    toy = -1;
var tcol = merge_colour(tl[2], c_white, 0.25);
draw_set_blend_mode(bm_add);
d3d_set_fog(true, tcol, 0, 0);
draw_sprite_ext(tspr, tsub, tx + tox, ty + toy, txs, tys, tang, c_white, talp * clamp(tstr * 0.46, 0.05, 0.48));
d3d_set_fog(false, c_white, 0, 0);
draw_set_blend_mode(bm_normal);
