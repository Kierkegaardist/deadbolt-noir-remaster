// Noir cast shadow of one sprite: soft back-wall silhouette + skewed floor shadow, away from the strongest light.
// argument0 = spr, argument1 = subimg, argument2 = x, argument3 = y, argument4 = feet_y (bbox_bottom),
// argument5 = xscale, argument6 = yscale, argument7 = angle, argument8 = alpha.
// Lights: oGfxEnv lamps (live pendulum swing), gfx_cshad_light_push queue, muzzle flash; else faint moonlight.
var tspr = argument0;
if (tspr < 0)
    exit;
var tsub = argument1;
var tx = argument2;
var ty = argument3;
var tfy = argument4;
var txs = argument5;
var tys = argument6;
var tang = argument7;
var talp = argument8;
var tcy = tfy - 16;
var tbest = 0;
var tlx = tx;
var tly = tcy - 100;
// 1. Viewport lamps; swinging offsets are precomputed once per frame in gfx_lamps_scan!
var tenv = noone;
with (oGfxEnv)
    tenv = id;
if (tenv != noone)
{
    var tln = tenv.lamp_n;
    for (var i = 0; i < tln; i++)
    {
        var tqx = tenv.lamp_sx[i];
        var tqy = tenv.lamp_sy[i];
        if (abs(tx - tqx) < 260 && abs(tcy - tqy) < 260)
        {
            var td = point_distance(tx, tcy, tqx, tqy);
            if (td < 260)
            {
                var tw = tenv.lamp_br[i] * sqr(1 - (td / 260));
                if (tw > tbest)
                {
                    tbest = tw;
                    tlx = tqx;
                    tly = tqy;
                }
            }
        }
    }
}
// 2. Externally pushed lights
for (var j = 0; j < global.gfx_cs_n; j++)
{
    var tpd = point_distance(tx, tcy, global.gfx_cs_x[j], global.gfx_cs_y[j]);
    if (tpd < 260)
    {
        var tpw = global.gfx_cs_br[j] * sqr(1 - (tpd / 260));
        if (tpw > tbest)
        {
            tbest = tpw;
            tlx = global.gfx_cs_x[j];
            tly = global.gfx_cs_y[j];
        }
    }
}
// 3. Muzzle flash: brief stark shadow thrown straight away from the gun
if (global.gfx_muzzle_t > 0)
{
    var tmd = point_distance(tx, tcy, global.gfx_muzzle_x, global.gfx_muzzle_y);
    if (tmd < 260)
    {
        var tmw = (global.gfx_muzzle_t / 5) * 1.1 * (1 - (tmd / 260));
        if (tmw > tbest)
        {
            tbest = tmw;
            tlx = global.gfx_muzzle_x;
            tly = global.gfx_muzzle_y;
        }
    }
}
var ta;
if (tbest < 0.06)
{
    // Moonlight fallback: faint, high and to the left
    tlx = tx - 70;
    tly = tfy - 150;
    ta = talp * 0.14;
}
else
    ta = talp * clamp(0.2 + (tbest * 0.5), 0.2, 0.62);
var tdx = tx - tlx;
var tdir = sign(tdx);
if (tdir == 0)
    tdir = 1;
d3d_set_fog(true, c_black, 0, 0);
// A. Back-wall silhouette: 1.06x, nudged 3..12px away from light X and 1..5px away from light Y
if (collision_point(tx, tcy, oWallpaper, false, true) != noone)
{
    var twx = tdir * clamp(abs(tdx) * 0.06, 3, 12);
    var tvy = tcy - tly;
    var twy = sign(tvy) * clamp(abs(tvy) * 0.03, 1, 5);
    if (twy == 0)
        twy = 1;
    draw_sprite_ext(tspr, tsub, tx + twx, ty + twy, txs * 1.06, tys * 1.06, tang, c_white, ta * 0.28);
    draw_sprite_ext(tspr, tsub, tx + twx + tdir, ty + twy + 1, txs * 1.06, tys * 1.06, tang, c_white, ta * 0.12);
}
// B. Floor shadow: sprite flattened onto the floor line, top edge skewed away from the light
if (collision_point(tx, tfy + 3, pB, false, true) != noone)
{
    var tw2 = sprite_get_width(tspr);
    var th2 = sprite_get_height(tspr) * abs(tys);
    var txo = sprite_get_xoffset(tspr);
    // Light height above the feet sets the length; soft knee then hard cap at 42px
    var traw = (tdx * th2) / max(20, tfy - tly);
    var tsk = clamp(traw / (1 + (abs(traw) / 84)), -42, 42);
    // Stop the shadow at the floor edge so it never hangs over a ledge
    var tsd = sign(tsk);
    var tlim = abs(tsk);
    var tk = 4;
    while (tk < tlim)
    {
        if (collision_point(tx + (tsd * tk), tfy + 3, pB, false, true) == noone)
            tlim = max(0, tk - 4);
        else
            tk += 4;
    }
    tsk = tsd * tlim;
    // Texture columns map exactly as draw_sprite_ext would place them (origin and mirroring included)
    var tl = tx - (txo * txs);
    var tr = tx + ((tw2 - txo) * txs);
    // Texture rows: bottom (feet) on the floor line bbox_bottom + 1, top (head) raised a few px
    var tyb = tfy + 1;
    var tyt = tyb - clamp(th2 * 0.22, 4, 9);
    if (tys < 0)
    {
        var tsw = tyb;
        tyb = tyt;
        tyt = tsw;
    }
    draw_sprite_pos(tspr, tsub, tl + tsk, tyt, tr + tsk, tyt, tr, tyb, tl, tyb, ta * 0.48);
}
d3d_set_fog(false, c_white, 0, 0);
